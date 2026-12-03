import AVFoundation
import os

/// Cuts a clip and writes it as a square video of the art, whose waveform fills tangerine as the clip plays.
enum ClipVideo {
    static let side = 1080
    /// Enough frames a second for the fill to move smoothly; only the waveform changes, so frames stay small.
    static let framesPerSecond = 15
    static let barCount = 48
    /// Where the waveform sits, in the 1080 px frame, from the top left.
    static let waveformArea = CGRect(x: 60, y: 865, width: 960, height: 115)
    private static let log = Logger(subsystem: "sh.oribi.Casterr", category: "clips")

    /// A temporary `.mp4` of `frame`, revealing `played` over it left to right across the waveform as the clip plays,
    /// with the clip's audio at normal speed.
    static func make(_ clip: ClosedRange<TimeInterval>, of audio: ClipAudio, frame: CGImage, played: CGImage)
        async throws -> URL
    {
        try await Task.detached {
            let started = Date.now
            let temporary = FileManager.default.temporaryDirectory
            let cut = temporary.appending(path: "clip-\(UUID().uuidString).m4a")
            defer { try? FileManager.default.removeItem(at: cut) }
            try await cutAudio(clip, of: audio, to: cut)
            let video = temporary.appending(path: "Clip-\(UUID().uuidString.prefix(8)).mp4")
            do {
                try await write(frame: frame, played: played, audio: cut, to: video)
            } catch {
                try? FileManager.default.removeItem(at: video)
                throw error
            }
            let size = (try? video.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
            log.debug(
                "Made a \(clip.upperBound - clip.lowerBound, format: .fixed(precision: 1)) s clip video, \(size) bytes, in \(Date.now.timeIntervalSince(started), format: .fixed(precision: 2)) s"
            )
            return video
        }.value
    }

    /// The clip as AAC, cut straight from the file: no speed change.
    private static func cutAudio(_ clip: ClosedRange<TimeInterval>, of audio: ClipAudio, to url: URL) async throws {
        guard
            let session = AVAssetExportSession(
                asset: AVURLAsset(url: audio.file), presetName: AVAssetExportPresetAppleM4A)
        else { throw ClipProblem.needsDownload }
        session.timeRange = CMTimeRange(
            start: CMTime(seconds: clip.lowerBound - audio.start, preferredTimescale: 600),
            end: CMTime(seconds: clip.upperBound - audio.start, preferredTimescale: 600))
        try await session.export(to: url, as: .m4a)
    }

    /// `framesPerSecond` frames of the art with the waveform filling, plus the AAC audio passed through, into an
    /// H.264 `.mp4`.
    private static func write(frame: CGImage, played: CGImage, audio: URL, to url: URL) async throws {
        let asset = AVURLAsset(url: audio)
        guard let track = try await asset.loadTracks(withMediaType: .audio).first,
            let format = try await track.load(.formatDescriptions).first
        else { throw ClipProblem.needsDownload }
        let duration = try await asset.load(.duration)
        let reader = try AVAssetReader(asset: asset)
        let audioSamples = reader.outputProvider(for: AVAssetReaderTrackOutput(track: track, outputSettings: nil))

        let writer = try AVAssetWriter(outputURL: url, fileType: .mp4)
        let videoReceiver = writer.inputPixelBufferReceiver(
            for: AVAssetWriterInput(
                mediaType: .video,
                outputSettings: [
                    AVVideoCodecKey: AVVideoCodecType.h264, AVVideoWidthKey: side, AVVideoHeightKey: side,
                ]), pixelBufferAttributes: nil)
        let audioReceiver = writer.inputReceiver(
            for: AVAssetWriterInput(mediaType: .audio, outputSettings: nil, sourceFormatHint: format))
        try writer.start()
        try reader.start()
        writer.startSession(atSourceTime: .zero)

        let frames = max(Int((duration.seconds * Double(framesPerSecond)).rounded(.up)), 1)
        // The writer interleaves the tracks, so it takes from whichever one it's ready for.
        var index = 0
        var pixels = CVReadOnlyPixelBuffer(unsafeBuffer: try pixelBuffer(of: frame, played: played, progress: 0))
        var sample = try await audioSamples.next()
        if sample == nil { audioReceiver.finish() }
        while index < frames || sample != nil {
            var appended = false
            if index < frames,
                try videoReceiver.appendImmediately(
                    pixels, with: CMTime(value: CMTimeValue(index), timescale: CMTimeScale(framesPerSecond)))
            {
                index += 1
                if index == frames {
                    videoReceiver.finish()
                } else {
                    pixels = CVReadOnlyPixelBuffer(
                        unsafeBuffer: try pixelBuffer(
                            of: frame, played: played, progress: Double(index) / Double(frames)))
                }
                appended = true
            }
            if let next = sample, try audioReceiver.appendImmediately(next) {
                sample = try await audioSamples.next()
                if sample == nil { audioReceiver.finish() }
                appended = true
            }
            if !appended { try await Task.sleep(for: .milliseconds(5)) }
        }
        writer.endSession(atSourceTime: duration)
        await writer.finishWriting()
        guard writer.status == .completed else { throw writer.error ?? ClipProblem.needsDownload }
    }

    /// `image`, with `played` drawn over it up to `progress` of the way across the waveform.
    private static func pixelBuffer(of image: CGImage, played: CGImage, progress: Double) throws -> CVPixelBuffer {
        var buffer: CVPixelBuffer?
        CVPixelBufferCreate(
            nil, side, side, kCVPixelFormatType_32BGRA,
            [kCVPixelBufferCGImageCompatibilityKey: true, kCVPixelBufferCGBitmapContextCompatibilityKey: true]
                as CFDictionary,
            &buffer)
        guard let buffer else { throw ClipProblem.needsDownload }
        CVPixelBufferLockBaseAddress(buffer, [])
        defer { CVPixelBufferUnlockBaseAddress(buffer, []) }
        let context = CGContext(
            data: CVPixelBufferGetBaseAddress(buffer), width: side, height: side, bitsPerComponent: 8,
            bytesPerRow: CVPixelBufferGetBytesPerRow(buffer), space: CGColorSpace(name: CGColorSpace.sRGB)!,
            bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue)
        let all = CGRect(x: 0, y: 0, width: side, height: side)
        context?.draw(image, in: all)
        if progress > 0 {
            context?.clip(
                to: CGRect(x: 0, y: 0, width: waveformArea.minX + waveformArea.width * progress, height: CGFloat(side)))
            context?.draw(played, in: all)
        }
        return buffer
    }
}
