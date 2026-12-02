import AppIntents

/// Spotlight, Kestirmeler ve Siri'nin teklif ettiği ifadeler. Her ifade
/// `\(.applicationName)` içermek zorunda; sistem bunu uygulamanın görünen
/// adıyla (Kökçe) değiştirir.
/// Sembol adları burada literal kalır: App Intents meta veri çıkarımı
/// derleme zamanı sabiti ister, `Symbols.*` kabul edilmez.
struct KokceShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: TodayWordIntent(),
            phrases: [
                "\(.applicationName)'de günün kelimesi ne",
                "\(.applicationName)'de bugünün kelimesi",
                "What's the word of the day in \(.applicationName)",
                "Word of the day in \(.applicationName)"
            ],
            shortTitle: "intents.todayWord.title",
            systemImageName: "sun.horizon"
        )
        AppShortcut(
            intent: OpenWordIntent(),
            phrases: [
                "\(.applicationName)'de kelime aç",
                "\(.applicationName)'de bir kelime ara",
                "Open a word in \(.applicationName)",
                "Look up a word in \(.applicationName)"
            ],
            shortTitle: "intents.openWord.title",
            systemImageName: "character.book.closed"
        )
    }
}
