import Foundation
import SwiftUI
import Testing
import UIKit
import KokenKit
@testable import Koken

/// Deep link'in seçim tabanlı gezinmeyi doldurduğunu ve kök görünümün
/// cihazın gerçek penceresinde render edildiğini doğrular. `simctl` ekrana
/// dokunamadığı için Sözlük sekmesinin görüntüsü buradan alınır: iPad'de
/// bölünmüş, iPhone'da tek sütun çıkar.
// Testler aynı sahneyi döndürüp kendi penceresini öne alıyor; paralel
// koşarsa birinin dikey görüntüsü ötekinin yatayında çekilir.
@Suite("Uyarlanabilir gezinme", .serialized)
@MainActor
struct AdaptiveLayoutTests {

    @Test("Deep link Sözlük seçimini doldurur, bilinmeyen kimlik Bugün'e düşer")
    func deepLinkSelectsWord() async throws {
        let model = AppModel()
        await model.load()
        let word = try #require(model.catalog?.words.first)

        model.open(try #require(DeepLink.url(wordID: word.id)))
        #expect(model.dictionarySelection == word)
        #expect(model.selectedTab == .dictionary)

        // Akraba kelimeye ilerlenmişken aynı bağlantı yeniden gelirse yığın sıfırlanır.
        model.dictionaryDetailPath = [word]
        model.open(try #require(DeepLink.url(wordID: word.id)))
        #expect(model.dictionaryDetailPath.isEmpty)

        model.open(try #require(URL(string: "kokce://word/boyle-bir-kelime-yok")))
        #expect(model.dictionarySelection == nil)
        #expect(model.selectedTab == .today)
    }

    @Test("Sekmeler gerçek pencerede dikey ve yatay render edilir")
    func rendersTabsInWindow() async throws {
        let model = AppModel()
        await model.load()
        model.show(id: try #require(model.catalog?.words.first).id)

        let scene = try #require(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        let window = UIWindow(windowScene: scene)
        window.rootViewController = UIHostingController(rootView: RootTabView().environment(model))
        window.makeKeyAndVisible()
        defer { window.isHidden = true }

        try await snapshot(window, "dictionary")
        model.selectedTab = .settings
        try await snapshot(window, "settings")
        model.selectedTab = .search
        model.searchText = "ka"
        try await snapshot(window, "search")

        scene.requestGeometryUpdate(.iOS(interfaceOrientations: .landscapeRight))
        try await snapshot(window, "search-landscape")
        model.selectedTab = .dictionary
        try await snapshot(window, "dictionary-landscape")
        model.selectedTab = .today
        try await snapshot(window, "today-landscape")
        scene.requestGeometryUpdate(.iOS(interfaceOrientations: .portrait))
    }

    @Test("Tanıtım gerçek pencerede render edilir, tema değişince sayfa yerinde kalır")
    func rendersOnboardingInWindow() async throws {
        let model = AppModel()
        // Tema App Group'ta durur; sonraki testler varsayılanla başlasın.
        defer { AppTheme.save(.parchment) }

        let scene = try #require(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        let window = UIWindow(windowScene: scene)
        window.makeKeyAndVisible()
        defer { window.isHidden = true }

        for page in [OnboardingView.Page.intro, .widget, .theme] {
            window.rootViewController = UIHostingController(
                rootView: OnboardingView(page: page) {}.environment(model))
            try await snapshot(window, "onboarding-\(page)")
        }

        // Son sayfa açıkken tema değişir: zemin yeni renge geçmeli, sayfa
        // başa dönmemeli (görüntüde tema seçici görünür kalır).
        model.theme = .lavender
        #expect(AppTheme.current() == .lavender)
        try await snapshot(window, "onboarding-theme-lavender")

        scene.requestGeometryUpdate(.iOS(interfaceOrientations: .landscapeRight))
        try await snapshot(window, "onboarding-theme-lavender-landscape")
        window.rootViewController = UIHostingController(
            rootView: OnboardingView(page: .widget) {}.environment(model))
        try await snapshot(window, "onboarding-widget-lavender-landscape")
        scene.requestGeometryUpdate(.iOS(interfaceOrientations: .portrait))
    }

    /// Renkler gözlenmeyen bir kaynaktan (App Group) okunur; yeniden çizimi
    /// `RootTabView`'daki `.id(model.theme)` tetikler. Uygulama açıkken tema
    /// değişince zemin pikseli değişmeli, geri alınınca eski rengine dönmeli ve
    /// seçili sekme yerinde kalmalı. Bugün sekmesi seçildi çünkü temayı hiç
    /// okumuyor: Ayarlar tema seçiciyi gözlediği için `.id` olmadan da tazelenirdi.
    @Test("Uygulama açıkken tema değişince sekme ağacı yeni renklerle çizilir")
    func themeChangeRedrawsTabs() async throws {
        let model = AppModel()
        await model.load()
        defer { AppTheme.save(.parchment) }
        model.theme = .parchment
        model.selectedTab = .today

        let scene = try #require(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        let window = UIWindow(windowScene: scene)
        window.rootViewController = UIHostingController(rootView: RootTabView().environment(model))
        window.makeKeyAndVisible()
        defer { window.isHidden = true }

        // Durum çubuğu hizası: zemin güvenli alanı yok sayar, burada yalnızca zemin var.
        let probe = CGPoint(x: 8, y: 8)
        let parchment = pixel(try await snapshot(window, "theme-live-parchment"), at: probe)
        model.theme = .lavender
        let lavender = pixel(try await snapshot(window, "theme-live-lavender"), at: probe)
        #expect(lavender != parchment)
        #expect(model.selectedTab == .today)
        model.theme = .parchment
        #expect(pixel(try await snapshot(window, "theme-live-back"), at: probe) == parchment)
    }

    /// Tema seçici hem tanıtımda hem Ayarlar'da; en büyük erişilebilirlik
    /// boylarından birinde seçenekler kırpılmadan alt satıra inmeli.
    @Test("Tema seçici büyük yazı boyunda render edilir")
    func rendersThemePickerWithLargeType() async throws {
        let model = AppModel()
        let scene = try #require(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        let window = UIWindow(windowScene: scene)
        window.makeKeyAndVisible()
        defer { window.isHidden = true }

        window.rootViewController = UIHostingController(
            rootView: OnboardingView(page: .theme) {}
                .environment(model)
                .environment(\.dynamicTypeSize, .accessibility3))
        try await snapshot(window, "onboarding-theme-ax3")

        window.rootViewController = UIHostingController(
            rootView: SettingsView()
                .environment(model)
                .environment(\.dynamicTypeSize, .accessibility3))
        try await snapshot(window, "settings-ax3")
    }

    /// "Kelime öner" sayfası boş (düğme soluk), ön doldurulmuş ve en büyük
    /// erişilebilirlik boylarından birinde; ayrıca Arama'nın sonuçsuz hâli
    /// (öneri düğmesi görünür olmalı).
    @Test("Kelime öner sayfası ve sonuçsuz arama gerçek pencerede render edilir")
    func rendersSuggestWordSheet() async throws {
        let model = AppModel()
        await model.load()
        let scene = try #require(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        let window = UIWindow(windowScene: scene)
        window.makeKeyAndVisible()
        defer { window.isHidden = true }

        window.rootViewController = UIHostingController(
            rootView: SuggestWordSheet(focusesOnAppear: false)
                .environment(\.locale, Locale(identifier: "tr")))
        try await snapshot(window, "suggest-empty")

        window.rootViewController = UIHostingController(
            rootView: SuggestWordSheet(word: "  muşamba ", focusesOnAppear: false)
                .environment(\.locale, Locale(identifier: "tr")))
        try await snapshot(window, "suggest-filled")

        window.rootViewController = UIHostingController(
            rootView: SuggestWordSheet(word: "muşamba", focusesOnAppear: false)
                .environment(\.dynamicTypeSize, .accessibility3))
        try await snapshot(window, "suggest-ax3")

        model.selectedTab = .search
        model.searchText = "zğzğ"
        #expect(model.searchResults.isEmpty)
        window.rootViewController = UIHostingController(rootView: RootTabView().environment(model))
        try await snapshot(window, "search-no-results")
        model.searchText = ""
    }

    @discardableResult
    private func snapshot(_ window: UIWindow, _ name: String) async throws -> UIImage {
        try await Task.sleep(for: .seconds(2))
        let image = UIGraphicsImageRenderer(bounds: window.bounds).image { _ in
            window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
        }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("kokce-\(name).png")
        try #require(image.pngData()).write(to: url)
        print("SNAPSHOT \(url.path)")
        return image
    }

    /// Görüntüdeki bir noktanın ham bayt değerleri (bayt sırası önemsiz; yalnızca karşılaştırılır).
    private func pixel(_ image: UIImage, at point: CGPoint) -> [UInt8] {
        guard let cg = image.cgImage, let data = cg.dataProvider?.data,
              let bytes = CFDataGetBytePtr(data) else { return [] }
        let offset = Int(point.y * image.scale) * cg.bytesPerRow + Int(point.x * image.scale) * cg.bitsPerPixel / 8
        return Array(UnsafeBufferPointer(start: bytes + offset, count: cg.bitsPerPixel / 8))
    }
}
