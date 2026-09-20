import AppIntents
import KokenKit

/// `AppModel`den bağımsız katalog erişimi. Spotlight, Kestirmeler ve Siri
/// süreçleri uygulama hiç açılmadan çalışabilir; bu yüzden entity/intent
/// katmanı kendi `WordRepository`'sini tutar (bkz. `Widget/KokceWidget.swift`
/// içindeki aynı desen).
enum WordIntentsCatalog {
    // ponytail: depo ilk okuduğu kataloğu süreç boyunca tutar; uzak katalog
    // güncellenirse sorgular yeni kelimeleri uygulama yeniden başlayınca
    // görür. Sorun olursa `AppModel.catalog` bağımlılık olarak okunur.
    static let repository = AppGroup.bundledCatalogURL().map { WordRepository(bundleURL: $0) }

    static func catalog() async throws -> WordCatalog {
        guard let repository else { throw WordIntentError.catalogUnavailable }
        return try await repository.catalog()
    }
}

enum WordIntentError: Error {
    /// Gömülü katalog bulunamadı (bozuk bundle).
    case catalogUnavailable
}

/// Sözlükteki bir kelimeyi Spotlight, Kestirmeler ve Siri'ye açan varlık.
struct WordEntity: IndexedEntity {
    let id: String
    let word: String
    let shortMeaning: String

    init(_ word: Word) {
        id = word.id
        self.word = word.word
        shortMeaning = word.shortMeaning
    }

    static var typeDisplayRepresentation: TypeDisplayRepresentation {
        TypeDisplayRepresentation(name: "intents.word.typeName")
    }

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(word)", subtitle: "\(shortMeaning)")
    }

    static var defaultQuery: WordEntityQuery { WordEntityQuery() }
}

/// `WordEntity` sorguları: Spotlight'ın metin girişi, Kestirmeler
/// düzenleyicideki seçim ve öneriler buradan geçer. Eşleşme, KokenKit'teki
/// mevcut Türkçe duyarlı `WordSearch`'tür — burada yeniden yazılmaz.
struct WordEntityQuery: EntityStringQuery {
    func entities(for identifiers: [String]) async throws -> [WordEntity] {
        let catalog = try await WordIntentsCatalog.catalog()
        return identifiers.compactMap(catalog.word(id:)).map(WordEntity.init)
    }

    func entities(matching string: String) async throws -> [WordEntity] {
        let catalog = try await WordIntentsCatalog.catalog()
        return WordSearch.filter(catalog.words, query: string).prefix(25).map(WordEntity.init)
    }

    /// Günün kelimesi + birkaç madde: kısayol düzenleyicide ilk gösterilen
    /// öneriler, widget'ın kullandığı aynı kip (`WordOfDayMode`) ile.
    func suggestedEntities() async throws -> [WordEntity] {
        let catalog = try await WordIntentsCatalog.catalog()
        let today = WordOfDay.word(for: .now, in: catalog, mode: WordOfDayMode.current())
        let others = catalog.words.filter { $0.id != today?.id }.prefix(4)
        return ([today].compactMap { $0 } + others).map(WordEntity.init)
    }
}
