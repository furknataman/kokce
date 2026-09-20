import AppIntents
import KokenKit

/// "Günün kelimesi" — parametresiz: uygulamayı açmadan günün kelimesini
/// diyalog + snippet olarak döndürür (Siri, Kestirmeler, Spotlight).
struct TodayWordIntent: AppIntent {
    static let title: LocalizedStringResource = "intents.todayWord.title"
    static let openAppWhenRun = false

    @MainActor
    func perform() async throws -> some IntentResult & ReturnsValue<String> & ProvidesDialog & ShowsSnippetView {
        let catalog = try await WordIntentsCatalog.catalog()
        let word = WordOfDay.word(for: .now, in: catalog, mode: WordOfDayMode.current())

        let dialog: IntentDialog
        if let word {
            dialog = IntentDialog(stringLiteral: String(format: String(localized: "intents.todayWord.dialog"), word.word, word.shortMeaning))
        } else {
            dialog = IntentDialog(stringLiteral: String(localized: "intents.todayWord.empty"))
        }

        return .result(value: word?.word ?? "",
                       dialog: dialog,
                       view: TodayWordSnippet(word: word, originPath: word.map { originPath(for: $0, in: catalog) } ?? []))
    }

    /// `AppModel.originPath`in bilinçli kopyası: snippet süreç dışı render
    /// edildiği için `AppModel`e bağlanamaz, bu yüzden yol burada kurulur.
    private func originPath(for word: Word, in catalog: WordCatalog) -> [String] {
        var codes: [String] = []
        if let ultimate = word.ultimateOrigin { codes.append(ultimate) }
        if let donor = word.donorLanguage { codes.append(donor) }
        if codes.isEmpty, let fallback = word.originLanguage { codes.append(fallback) }
        codes.append("tr")

        var path: [String] = []
        for code in codes where path.last != code {
            path.append(code)
        }
        return path.map(catalog.languageName)
    }
}
