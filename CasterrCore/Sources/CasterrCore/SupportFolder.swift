import Foundation

extension FileManager {
    /// `Application Support/<name>`, created if needed and excluded from iCloud backup.
    func supportFolderWithoutBackup(named name: String) throws -> URL {
        var folder = try url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
            .appending(path: name, directoryHint: .isDirectory)
        try createDirectory(at: folder, withIntermediateDirectories: true)
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        try folder.setResourceValues(values)
        return folder
    }
}
