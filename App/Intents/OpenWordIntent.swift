import AppIntents
import KokenKit

/// "Kelimeyi aç" — `OpenIntent` olduğu için Spotlight sonucuna dokunmak da bu
/// intent'i çalıştırır. `OpenURLIntent` yalnızca universal link açar,
/// `kokce://` şemasını açmaz; bu yüzden uygulama öne getirilir ve bildirimle
/// aynı giriş noktası (`AppModel.openWord(id:)`) doğrudan çağrılır.
struct OpenWordIntent: OpenIntent {
    static let title: LocalizedStringResource = "intents.openWord.title"

    @Parameter(title: "intents.openWord.parameter")
    var target: WordEntity

    @Dependency private var model: AppModel

    init() {}

    @MainActor
    func perform() async throws -> some IntentResult {
        model.openWord(id: target.id)
        return .result()
    }
}
