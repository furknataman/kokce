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
@Suite("Uyarlanabilir gezinme")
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

    private func snapshot(_ window: UIWindow, _ name: String) async throws {
        try await Task.sleep(for: .seconds(2))
        let image = UIGraphicsImageRenderer(bounds: window.bounds).image { _ in
            window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
        }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("kokce-\(name).png")
        try #require(image.pngData()).write(to: url)
        print("SNAPSHOT \(url.path)")
    }
}
