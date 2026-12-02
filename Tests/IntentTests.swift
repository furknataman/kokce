import Testing
import AppIntents
@testable import Koken

/// Siri/Kestirmeler intent'i uygulama süreci dışında da çalışmak zorunda:
/// `AppModel` yüklenmemiş olabilir, bu yüzden katalog `WordIntentsCatalog`
/// üzerinden kendi başına okunur. Mağaza metninde "uygulamayı açmadan
/// cevaplar" sözü verildiği için bu yol kırılırsa test düşmeli.
@Suite("Günün kelimesi intent'i")
struct IntentTests {

    @Test("AppModel olmadan diyalog ve değer döner")
    @MainActor
    func returnsValueWithoutAppModel() async throws {
        let result = try await TodayWordIntent().perform()

        // ponytail: opaque dönüş tipi yalnızca `value`yi açıyor; diyalog ve
        // snippet'in varlığı zaten tip imzasının gereği, değerin dolu olması
        // katalogun AppModel olmadan okunabildiğini kanıtlar.
        #expect(result.value?.isEmpty == false)
        #expect(TodayWordIntent.openAppWhenRun == false)
    }
}
