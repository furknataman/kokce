import AppIntents
import SwiftUI
import KokenKit

@main
struct KokenApp: App {
    @State private var model: AppModel
    @Environment(\.scenePhase) private var scenePhase

    init() {
        // Intent'ler (Spotlight, Kestirmeler, Siri) aynı modele ulaşsın diye
        // model bağımlılık olarak kaydedilir.
        let model = AppModel()
        _model = State(initialValue: model)
        AppDependencyManager.shared.add(dependency: model)
    }

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environment(model)
                .task { await model.load() }
                .task { await model.watchDayChange() }
                .onOpenURL { model.open($0) }
                .onChange(of: scenePhase) { _, phase in
                    // Uygulama günlerce arka planda kalmış olabilir: öne
                    // gelince hem gün hem içerik yeniden yoklanır.
                    guard phase == .active else { return }
                    model.refreshDay()
                    Task {
                        await model.refreshContent()
                        await model.refreshNotifications()
                    }
                }
        }
    }
}
