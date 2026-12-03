import Foundation

enum HTMLText {
    private static let namedEntities: [Substring: String] = [
        "amp": "&", "lt": "<", "gt": ">", "quot": "\"", "apos": "'", "nbsp": " ",
    ]

    /// The text of an HTML description on one line, or nil when nothing is left.
    static func plain(_ html: String?) -> String? {
        guard let html else { return nil }
        let text = decodingEntities(html.replacing(/<[^>]+>/, with: " "))
            .replacing(/\s+/, with: " ").trimmingCharacters(in: .whitespaces)
        return text.isEmpty ? nil : text
    }

    /// Decodes named entities and decimal and hex numbers in one pass, so `&amp;lt;` stays `&lt;`. An entity that
    /// is no character stays as text.
    static func decodingEntities(_ text: String) -> String {
        text.replacing(/&(?:#[xX]([0-9a-fA-F]+)|#([0-9]+)|([a-z]+));/) { match in
            if let name = match.3 { return namedEntities[name] ?? String(match.0) }
            let value = match.1.flatMap { UInt32($0, radix: 16) } ?? match.2.flatMap { UInt32($0) }
            return value.flatMap(Unicode.Scalar.init).map { String($0) } ?? String(match.0)
        }
    }
}
