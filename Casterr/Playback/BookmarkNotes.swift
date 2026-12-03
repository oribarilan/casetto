import AVFoundation
import CasterrCore
import Foundation
import FoundationModels
import NaturalLanguage
import Speech
import os

/// Writes a bookmark's note on the device: transcribes what was said from 45 s before to 15 s after it, then asks
/// Apple's on-device model for one sentence. Bookmarks are written one at a time. Anything that fails leaves the
/// bookmark as it was saved: with Apple Intelligence off it keeps the transcript, otherwise it gets neither.
actor BookmarkNotes {
    struct Job: Sendable {
        let bookmark: UUID
        let episode: EpisodeInfo
        /// What the player loaded: the downloaded file or the stream.
        let audioURL: URL
        let position: TimeInterval
        let duration: TimeInterval
    }

    static let before: TimeInterval = 45
    static let after: TimeInterval = 15
    private static let prompt =
        "You get a passage from a podcast. Write its main claim as one plain headline sentence of at most 15 words, in your own words. Use only what the passage says. Reply with the sentence only."
    private static let log = Logger(subsystem: "sh.oribi.Casterr", category: "notes")
    static let uiTestTranscript = "So the economy is basically a story about trust."

    private var last: Task<Void, Never>?

    /// Queues `job` after any running one. `save` gets the transcript and the note, which may be empty.
    func write(_ job: Job, save: @escaping @Sendable (_ transcript: String, _ note: String) async -> Void) {
        let previous = last
        last = Task {
            await previous?.value
            let started = ContinuousClock.now
            guard let transcript = await Self.transcript(job), !transcript.isEmpty else { return }
            let transcribed = ContinuousClock.now
            let note = await Self.note(from: transcript)
            Self.log.info(
                "Transcript in \(transcribed - started, privacy: .public), note in \(ContinuousClock.now - transcribed, privacy: .public), note \(note.isEmpty ? "skipped" : "written", privacy: .public)"
            )
            await save(transcript, note)
        }
    }

    /// The transcript of the window, or nil when the episode isn't in English or the audio can't be had.
    private static func transcript(_ job: Job) async -> String? {
        guard isEnglish(job.episode) else {
            log.info("Not English: no transcript")
            return nil
        }
        let window = ClipWindow(position: job.position, duration: job.duration)
        let audio: ClipAudio
        do {
            audio = try await ClipFetcher.audio(of: job.audioURL, window: window)
        } catch {
            log.info("No audio for the transcript: \(String(describing: error), privacy: .public)")
            return nil
        }
        defer { if audio.isTemporary { try? FileManager.default.removeItem(at: audio.file) } }
        let start = max(job.position - before, 0)
        let end = min(job.position + after, job.duration)
        do {
            let samples = try await ClipFetcher.samples(of: audio.file, from: start - audio.start, length: end - start)
            return try await transcribe(samples)
        } catch {
            log.error("Transcribing failed: \(error.localizedDescription, privacy: .public)")
            return nil
        }
    }

    private static func isEnglish(_ episode: EpisodeInfo) -> Bool {
        let recognizer = NLLanguageRecognizer()
        recognizer.processString([episode.title, episode.plainSummary ?? ""].joined(separator: ". "))
        return recognizer.dominantLanguage == .english
    }

    /// Writes the samples to a temporary file and transcribes it with Apple's English speech model, downloading the
    /// model on first use.
    private static func transcribe(_ samples: [Float]) async throws -> String {
        // The simulator can't run Apple's speech model, so UI tests get a fixed transcript of the fetched audio.
        if ProcessInfo.processInfo.arguments.contains("-uiTesting") {
            return samples.isEmpty ? "" : uiTestTranscript
        }
        guard !samples.isEmpty,
            let format = AVAudioFormat(
                standardFormatWithSampleRate: ClipFetcher.sampleRate, channels: 1),
            let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(samples.count))
        else { return "" }
        buffer.frameLength = buffer.frameCapacity
        samples.withUnsafeBufferPointer { buffer.floatChannelData![0].update(from: $0.baseAddress!, count: $0.count) }
        let file = URL.temporaryDirectory.appending(path: "note-\(UUID().uuidString).caf")
        defer { try? FileManager.default.removeItem(at: file) }
        do {
            let output = try AVAudioFile(forWriting: file, settings: format.settings)
            try output.write(from: buffer)
        }

        let transcriber = SpeechTranscriber(locale: Locale(identifier: "en-US"), preset: .transcription)
        if let request = try await AssetInventory.assetInstallationRequest(supporting: [transcriber]) {
            try await request.downloadAndInstall()
        }
        let analyzer = SpeechAnalyzer(modules: [transcriber])
        let results = Task {
            var text = ""
            for try await result in transcriber.results { text += String(result.text.characters) }
            return text
        }
        if let end = try await analyzer.analyzeSequence(from: try AVAudioFile(forReading: file)) {
            try await analyzer.finalizeAndFinish(through: end)
        } else {
            await analyzer.cancelAndFinishNow()
        }
        return try await results.value.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// One sentence from the on-device model, or empty when it's unavailable or declines.
    private static func note(from transcript: String) async -> String {
        let model = SystemLanguageModel(useCase: .general, guardrails: .permissiveContentTransformations)
        guard model.isAvailable else {
            log.info("Model unavailable: \(String(describing: model.availability), privacy: .public)")
            return ""
        }
        do {
            let session = LanguageModelSession(model: model, instructions: prompt)
            let reply = try await session.respond(to: transcript, options: GenerationOptions(samplingMode: .greedy))
            return reply.content.trimmingCharacters(
                in: CharacterSet(charactersIn: "*\"“”").union(.whitespacesAndNewlines)
            )
            .replacingOccurrences(of: "*", with: "")
        } catch {
            log.error("Model failed: \(error.localizedDescription, privacy: .public)")
            return ""
        }
    }
}
