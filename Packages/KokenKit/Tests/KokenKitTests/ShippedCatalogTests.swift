import Foundation
import Testing
import KokenKit

/// Depodaki gerçek katalog, uygulamanın çözücüsünden ve uzak indirme sınırından geçmeli.
@Suite("Yayımlanan katalog")
struct ShippedCatalogTests {
    static let url = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent()   // KokenKitTests
        .deletingLastPathComponent()   // Tests
        .deletingLastPathComponent()   // KokenKit
        .deletingLastPathComponent()   // Packages
        .deletingLastPathComponent()   // koken
        .appendingPathComponent("Resources/Content/words.json")

    @Test("words.json çözülür ve 2 MB sınırının altında kalır")
    func decodesShippedCatalog() throws {
        let data = try Data(contentsOf: Self.url)
        #expect(data.count <= WordRepository.maximumBytes)
        let catalog = try CatalogLoader.decode(data)
        try CatalogLoader.validate(catalog)
        #expect(catalog.word(id: "şoför") != nil)
    }
}
