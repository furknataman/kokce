import Foundation

/// Uygulamanın ve widget'ların renk paleti. Uygulama yazar, widget okur; ikisi
/// de App Group `UserDefaults`'taki aynı anahtara bakar. Renklerin kendisi
/// arayüz katmanında (`Theme.swift`) durur, burada yalnızca seçim saklanır.
public enum AppTheme: String, Sendable, CaseIterable {
    /// Mürekkep laciverti + parşömen (varsayılan).
    case parchment
    case aegean
    case olive
    case lavender
    case charcoal

    public static let defaultsKey = "app.theme"

    /// Kayıtlı tema; yazılmamışsa veya tanınmayan bir değerse `.parchment`.
    public static func current(defaults: UserDefaults? = AppGroup.defaults) -> AppTheme {
        guard let raw = defaults?.string(forKey: defaultsKey),
              let theme = AppTheme(rawValue: raw) else { return .parchment }
        return theme
    }

    public static func save(_ theme: AppTheme, defaults: UserDefaults? = AppGroup.defaults) {
        defaults?.set(theme.rawValue, forKey: defaultsKey)
    }
}
