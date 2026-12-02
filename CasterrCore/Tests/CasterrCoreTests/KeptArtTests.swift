import Foundation
import Testing

@testable import CasterrCore

struct KeptArtTests {
    private let art = KeptArt(folder: .temporaryDirectory.appending(path: "art-\(UUID().uuidString)"))
    private let daily = URL(string: "https://example.com/daily.jpg?size=Large")!
    private let money = URL(string: "https://example.com/money.png")!
    private let bytes = Data("jpeg".utf8)

    @Test func savedArtReadsBackByAddress() {
        art.save(bytes, for: daily)
        #expect(art.data(for: daily) == bytes)
        #expect(art.data(for: money) == nil)
        #expect(art.size == bytes.count)
    }

    @Test func missingListsOnlyAddressesWithNoCopy() {
        art.save(bytes, for: daily)
        #expect(art.missing(from: [daily, money]) == [money])
    }

    @Test func keepOnlyDeletesTheRest() {
        art.save(bytes, for: daily)
        art.save(bytes, for: money)
        art.keepOnly([daily])
        #expect(art.data(for: daily) == bytes)
        #expect(art.data(for: money) == nil)
        #expect(art.size == bytes.count)
    }

    @Test func emptyFolderHasNothing() {
        art.keepOnly([daily])
        #expect(art.missing(from: [daily]) == [daily])
        #expect(art.size == 0)
    }
}
