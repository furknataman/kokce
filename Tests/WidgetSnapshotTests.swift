import Foundation
import SwiftUI
import Testing
import WidgetKit
import KokenKit

/// Altı widget ailesinin görünümünü gerçek nokta boyutlarında, her temada
/// render eder ve PNG olarak yazar. Simülatörün widget galerisine widget eklemenin `simctl`
/// karşılığı yok; görsel doğrulama bu yüzden görünümlerin kendisinden alınır.
@Suite("Widget anlık görüntüleri")
@MainActor
struct WidgetSnapshotTests {

    /// Parşömen zeminli üç sistem ailesi her temada, kilit ekranı aileleri
    /// (sistem zemini, tema kullanmaz) bir kez render edilir.
    @Test("Altı aile açık ve koyu modda, sistem aileleri her temada render edilir")
    func rendersEveryFamily() throws {
        // Tema App Group'ta durur; sonraki testler varsayılanla başlasın.
        defer { AppTheme.save(.parchment) }

        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("kokce-widget-snapshots", isDirectory: true)
        try? FileManager.default.removeItem(at: directory)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)

        // Uzun metinli (kalem) ve kısa metinli (çay) kelime birlikte sınanır:
        // taşma da boş alan da ancak ikisiyle birden görülür.
        let cases = [("", KokcePreview.entry), ("-cay", KokcePreview.shortEntry)]

        for theme in AppTheme.allCases {
            AppTheme.save(theme)
            // Test sürecinin defaults'u yalıtılmışsa tema hiç değişmez; bu
            // durumda görüntüler sessizce aynı çıkmasın, test kalsın.
            #expect(AppTheme.current() == theme)
            for (name, entry) in cases {
                let word = try #require(entry.word)
                for scheme in [ColorScheme.light, .dark] {
                    let suffix = "-\(theme.rawValue)" + (scheme == .dark ? "-dark" : "") + name
                    try render(KokceSmallView(entry: entry, word: word), size: CGSize(width: 170, height: 170),
                               scheme: scheme, to: directory.appendingPathComponent("widget-small\(suffix).png"))
                    try render(KokceMediumView(entry: entry, word: word), size: CGSize(width: 364, height: 170),
                               scheme: scheme, to: directory.appendingPathComponent("widget-medium\(suffix).png"))
                    try render(KokceLargeView(entry: entry, word: word), size: CGSize(width: 364, height: 382),
                               scheme: scheme, to: directory.appendingPathComponent("widget-large\(suffix).png"))
                }
            }
        }

        AppTheme.save(.parchment)
        for (name, entry) in cases {
            let word = try #require(entry.word)
            for scheme in [ColorScheme.light, .dark] {
                let suffix = (scheme == .dark ? "-dark" : "") + name
                try render(KokceAccessoryView(word: word), size: CGSize(width: 172, height: 76),
                           scheme: scheme, accessory: true,
                           to: directory.appendingPathComponent("widget-lock\(suffix).png"))
                try render(KokceInlineAccessoryView(word: word), size: CGSize(width: 180, height: 20),
                           scheme: scheme, accessory: true,
                           to: directory.appendingPathComponent("widget-inline\(suffix).png"))
                try render(KokceCircularAccessoryView(word: word), size: CGSize(width: 76, height: 76),
                           scheme: scheme, accessory: true,
                           to: directory.appendingPathComponent("widget-circular\(suffix).png"))
            }
        }

        // Kayıt gidip dönse bile palet widget çizimine ulaşmıyorsa bütün
        // temalar aynı görüntüyü verirdi.
        let parchment = try Data(contentsOf: directory.appendingPathComponent("widget-small-parchment.png"))
        for theme in AppTheme.allCases where theme != .parchment {
            let themed = try Data(contentsOf: directory.appendingPathComponent("widget-small-\(theme.rawValue).png"))
            #expect(themed != parchment, "\(theme.rawValue) parşömenle aynı çizildi")
        }

        print("SNAPSHOT_DIR=\(directory.path)")
        // 5 tema × 3 sistem ailesi × 2 kip × 2 kelime + 3 kilit ekranı ailesi × 2 kip × 2 kelime.
        #expect(try FileManager.default.contentsOfDirectory(atPath: directory.path).count == 72)
    }

    /// Kilit ekranı ailesi sistemin zemininde beyaz çizilir; diğerleri parşömen
    /// zemin üstünde.
    private func render(_ view: some View,
                        size: CGSize,
                        scheme: ColorScheme,
                        accessory: Bool = false,
                        to url: URL) throws {
        let content = view
            .padding(accessory ? 4 : 14)
            .frame(width: size.width, height: size.height, alignment: .topLeading)
            .foregroundStyle(accessory ? Color.white : Color.primary)
            .background(accessory ? AnyShapeStyle(Color.black) : AnyShapeStyle(Theme.parchment))
            .clipShape(RoundedRectangle(cornerRadius: accessory ? 12 : 22))
            .environment(\.colorScheme, scheme)

        let renderer = ImageRenderer(content: content)
        renderer.scale = 3
        let image = try #require(renderer.uiImage)
        try #require(image.pngData()).write(to: url)
    }
}
