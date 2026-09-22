import AppIntents
import SwiftUI
import KokenKit

@main
struct KokenApp: App {
    @State private var model: AppModel
    @Environment(\.scenePhase) private var scenePhase
    /// Tanıtım yalnızca ilk açılışta gösterilir.
    @AppStorage("onboarding.done") private var onboardingDone = false

    init() {
        // Intent'ler (Spotlight, Kestirmeler, Siri) aynı modele ulaşsın diye
        // model bağımlılık olarak kaydedilir.
        let model = AppModel()
        _model = State(initialValue: model)
        AppDependencyManager.shared.add(dependency: model)
    }

    var body: some Scene {
        WindowGroup {
            // Tema değişince sekme ağacı `RootTabView` içinde yeniden kurulur;
            // aşağıdaki görevler ve tanıtım onun dışında kalır, yeniden başlamaz.
            RootTabView()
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
                // Tanıtım sekme ağacının dışında: son sayfada tema seçilince
                // kapanmaz, gösterilen sayfa yerinde kalır.
                .fullScreenCover(isPresented: showsOnboarding) {
                    OnboardingView { onboardingDone = true }
                        .environment(model)
                }
                .environment(model)
        }
    }

    private var showsOnboarding: Binding<Bool> {
        Binding {
            !onboardingDone
        } set: {
            onboardingDone = !$0
        }
    }
}
