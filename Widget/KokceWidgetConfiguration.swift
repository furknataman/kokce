import AppIntents
import WidgetKit
import KokenKit

/// Widget yapılandırmasındaki havuz seçimi. `followSettings` uygulamanın
/// Ayarlar sekmesindeki kipi kullanır (`WordOfDayMode.current()`); diğerleri
/// widget'ı Ayarlar'dan bağımsız, sabit bir havuza kilitler.
enum KokceWidgetPool: String, AppEnum {
    case followSettings
    case mixed
    case everyday
    case rare

    /// `nil` → çağıran taraf `WordOfDayMode.current()`'a düşer.
    var mode: WordOfDayMode? {
        switch self {
        case .followSettings: nil
        case .mixed: .mixed
        case .everyday: .everyday
        case .rare: .rare
        }
    }

    static var typeDisplayRepresentation: TypeDisplayRepresentation {
        TypeDisplayRepresentation(name: "widget.pool")
    }

    static var caseDisplayRepresentations: [KokceWidgetPool: DisplayRepresentation] { [
        .followSettings: DisplayRepresentation(title: "widget.pool.followSettings"),
        .mixed: DisplayRepresentation(title: "widget.pool.mixed"),
        .everyday: DisplayRepresentation(title: "widget.pool.everyday"),
        .rare: DisplayRepresentation(title: "widget.pool.rare")
    ] }
}

/// Widget'ın "Düzenle"deki tek ayarı: hangi kelime havuzundan seçim yapılacağı.
struct KokceWidgetIntent: WidgetConfigurationIntent {
    static let title: LocalizedStringResource = "widget.title"

    @Parameter(title: "widget.pool", default: .followSettings)
    var pool: KokceWidgetPool

    init() {}
}
