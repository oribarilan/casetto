import CryptoKit
import Foundation

/// One copy of each followed show's art, by art address, in Application Support, where iOS doesn't delete files to
/// free space. Failures to read or write mean no kept copy, never an error.
public struct KeptArt: Sendable {
    let folder: URL

    public init(folder: URL = .applicationSupportDirectory.appending(path: "ShowArt")) {
        self.folder = folder
    }

    public func data(for url: URL) -> Data? {
        try? Data(contentsOf: file(url))
    }

    public func save(_ data: Data, for url: URL) {
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try? data.write(to: file(url), options: .atomic)
    }

    /// The addresses in `urls` with no kept copy, in order.
    public func missing(from urls: [URL]) -> [URL] {
        urls.filter { !FileManager.default.fileExists(atPath: file($0).path(percentEncoded: false)) }
    }

    /// Deletes every kept copy whose address isn't in `urls`.
    public func keepOnly(_ urls: Set<URL>) {
        let kept = Set(urls.map { file($0).lastPathComponent })
        let files = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? []
        for file in files where !kept.contains(file.lastPathComponent) {
            try? FileManager.default.removeItem(at: file)
        }
    }

    /// Bytes on disk.
    public var size: Int { FileManager.default.size(ofFolder: folder) }

    private func file(_ url: URL) -> URL {
        folder.appending(
            path: SHA256.hash(data: Data(url.absoluteString.utf8)).map { String(format: "%02x", $0) }.joined())
    }
}
