import SwiftUI

struct RootTabView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        TabView(selection: $model.selectedTab) {
            Tab("tab.today", systemImage: Symbols.tabToday, value: AppModel.Tab.today) {
                TodayView()
            }
            Tab("tab.dictionary", systemImage: Symbols.tabDictionary, value: AppModel.Tab.dictionary) {
                DictionaryView()
            }
            Tab("tab.settings", systemImage: Symbols.tabSettings, value: AppModel.Tab.settings) {
                SettingsView()
            }
            Tab("tab.search", systemImage: Symbols.tabSearch, value: AppModel.Tab.search, role: .search) {
                SearchView()
            }
        }
        .tint(Theme.accent)
        .kokenSearchTabActivation()
        // Renkler seçili temayı App Group'tan okur, gözlenmez: tema değişince
        // sekme ağacı yeni kimlikle yeniden kurulur. Sekme, gezinme yığınları
        // ve seçimler modelde durduğu için yerinde kalır; yalnızca kaydırma
        // konumu sıfırlanır.
        .id(model.theme)
    }
}

private extension View {
    /// iOS 26: arama sekmesi seçilince alt çubuk arama alanına dönüşür (Müzik gibi).
    @ViewBuilder
    func kokenSearchTabActivation() -> some View {
        if #available(iOS 26.0, *) {
            tabViewSearchActivation(.searchTabSelection)
        } else {
            self
        }
    }
}
