import Foundation

/// The freeze and crash reports iOS hands Casterr, kept allowlisted on this device for 30 days for Report a Bug.
public struct FreezeReports: Sendable {
    static let keptFor: TimeInterval = 30 * 86_400
    let folder: URL

    public init(folder: URL) {
        self.folder = folder
    }

    /// Application Support/Diagnostics.
    public static var standard: FreezeReports {
        FreezeReports(
            folder: URL.applicationSupportDirectory.appending(path: "Diagnostics", directoryHint: .isDirectory))
    }

    /// Keeps the allowlisted part of an iOS diagnostic payload. A payload with no diagnostics is dropped.
    public func save(_ payload: Data, at date: Date = .now) throws {
        guard let kept = BugReport.allowlisted(payload) else { return }
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let name = "\(Int(date.timeIntervalSince1970))-\(UUID().uuidString).json"
        try kept.write(to: folder.appending(path: name), options: .atomic)
    }

    /// The kept reports from the last 30 days, oldest first. Older ones are deleted.
    public func recent(now: Date = .now) -> [Data] {
        let files = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? []
        var kept: [(Int, URL)] = []
        for file in files {
            guard let saved = Int(file.lastPathComponent.prefix { $0.isNumber }) else { continue }
            if now.timeIntervalSince1970 - Double(saved) > Self.keptFor {
                try? FileManager.default.removeItem(at: file)
            } else {
                kept.append((saved, file))
            }
        }
        return kept.sorted { $0.0 < $1.0 }.compactMap { try? Data(contentsOf: $0.1) }
    }
}
