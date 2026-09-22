import Foundation
import Testing
import KokenKit

@Suite("Tema")
struct AppThemeTests {

    @Test("Tema App Group bölmesinde saklanır")
    func persistsTheme() throws {
        let suiteName = "koken.tests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { UserDefaults.standard.removeSuite(named: suiteName) }

        #expect(AppTheme.current(defaults: defaults) == .parchment)
        AppTheme.save(.lavender, defaults: defaults)
        #expect(defaults.string(forKey: "app.theme") == "lavender")
        #expect(AppTheme.current(defaults: defaults) == .lavender)

        defaults.set("tanınmayan", forKey: AppTheme.defaultsKey)
        #expect(AppTheme.current(defaults: defaults) == .parchment)
    }

    @Test("Her tema kendi adıyla gidip döner")
    func roundTripsEveryTheme() throws {
        let suiteName = "koken.tests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { UserDefaults.standard.removeSuite(named: suiteName) }

        for theme in AppTheme.allCases {
            AppTheme.save(theme, defaults: defaults)
            #expect(AppTheme.current(defaults: defaults) == theme)
        }
    }

    @Test("Bölme yoksa varsayılan tema")
    func missingDefaultsFallsBack() {
        #expect(AppTheme.current(defaults: nil) == .parchment)
    }
}
