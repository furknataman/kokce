import Foundation

/// Uygulamadaki tüm SF Symbol adları tek yerde. Widget hedefi bu dosyayı
/// görmez, kendi `leaf.fill` sabitini kullanır.
enum Symbols {

    // MARK: - Sekmeler

    static let tabToday = "sun.horizon"
    static let tabDictionary = "character.book.closed"
    static let tabSettings = "gearshape"
    static let tabSearch = "magnifyingglass"

    // MARK: - Boş durumlar

    static let todayEmpty = "book.closed"
    static let dictionaryEmpty = "character.book.closed"
    static let dictionaryFavoritesEmpty = "star"
    static let searchHint = "magnifyingglass"
    /// Bölünmüş görünümde henüz kelime seçilmemişken künye sütunu.
    static let selectWord = "character.book.closed"

    // MARK: - Kelime künyesi

    static let journey = "point.topleft.down.to.point.bottomright.curvepath"
    static let journeyStepArrow = "arrowtriangle.down.fill"
    static let currentMeaning = "character.book.closed"
    static let story = "book.pages"
    static let attestation = "text.book.closed"
    static let relatives = "point.3.connected.trianglepath.dotted"
    static let alternatives = "arrow.trianglehead.branch"
    static let funFact = "sparkles"
    static let sources = "text.quote"
    static let favorite = "star"
    static let favoriteFilled = "star.fill"
    static let share = "square.and.arrow.up"
    /// Künyedeki "yolları kesişenler" kartı.
    static let rootLinks = "arrow.triangle.merge"
    /// Bugün sekmesi araç çubuğundaki menü ve kök kümeleri listesi.
    static let rootFamilies = "point.3.filled.connected.trianglepath.dotted"

    // MARK: - Tanıtım ve tema

    /// Tanıtımın ilk sayfası ve widget maketi; widget'taki filizle aynı işaret.
    static let onboardingIntro = "leaf.fill"
    static let onboardingExplore = "point.3.filled.connected.trianglepath.dotted"
    static let onboardingTheme = "paintpalette"
    /// Tema seçicide seçili temanın işareti.
    static let themeSelected = "checkmark.circle.fill"

    // MARK: - Kelime öner

    /// Ayarlar'daki "Kelime öner" satırı ve Arama'daki öneri düğmesi.
    static let suggestWord = "text.badge.plus"
    /// Öneri sayfasındaki "E-postayı hazırla" düğmesi.
    static let suggestSend = "envelope"
}
