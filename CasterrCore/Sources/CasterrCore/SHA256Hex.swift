import CryptoKit
import Foundation

extension String {
    /// The SHA-256 of the UTF-8 bytes, as lowercase hex.
    var sha256Hex: String {
        SHA256.hash(data: Data(utf8)).map { String(format: "%02x", $0) }.joined()
    }
}
