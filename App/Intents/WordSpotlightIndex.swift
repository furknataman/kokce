import AppIntents
import CoreSpotlight
import KokenKit

/// Kataloğu Spotlight'ın anlamsal dizinine yazar. iOS 18 temeli: sistemin
/// kendiliğinden çağırdığı bir yol yok; `AppModel.apply(_:)` katalog her
/// yüklendiğinde veya güncellendiğinde çağırır.
enum WordSpotlightIndex {
    static func reindex(words: [Word]) async {
        try? await CSSearchableIndex.default().indexAppEntities(words.map(WordEntity.init))
    }
}

/// iOS 27: sistem Spotlight'ın anlamsal dizinini tazelemek istediğinde bu
/// protokol üzerinden kendisi tetikler — uygulamanın `reindex(words:)`'i
/// kendi zamanlamasıyla çağırmasını beklemez. `AppIntents.framework`in iOS 27
/// arayüzünde doğrulandı (`IndexedEntityQuery`, iOS 27.0+); iOS 18-26 için
/// yukarıdaki temel dizinleme geçerliliğini korur.
@available(iOS 27.0, *)
extension WordEntityQuery: IndexedEntityQuery {
    func reindexEntities(for identifiers: [String], indexDescription: CSSearchableIndexDescription) async throws {
        let catalog = try await WordIntentsCatalog.catalog()
        await WordSpotlightIndex.reindex(words: identifiers.compactMap(catalog.word(id:)))
    }

    func reindexAllEntities(indexDescription: CSSearchableIndexDescription) async throws {
        let catalog = try await WordIntentsCatalog.catalog()
        await WordSpotlightIndex.reindex(words: catalog.words)
    }
}
