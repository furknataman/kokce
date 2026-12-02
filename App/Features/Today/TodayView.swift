import SwiftUI
import KokenKit

/// Bugün sekmesi: günün kelimesinin tam künyesi. Görünümün kendisi Sözlük ile
/// ortaktır; buradaki tek fark kartın üstündeki gün satırıdır.
struct TodayView: View {

    @Environment(AppModel.self) private var model

    var body: some View {
        // Akraba kelime çiplerinden açılan maddeler modeldeki yığına biner.
        @Bindable var model = model
        return NavigationStack(path: $model.todayPath) {
            Group {
                if let word = model.todayWord {
                    WordDetailView(word: word, day: .now)
                } else {
                    ContentUnavailableView("today.empty", systemImage: Symbols.todayEmpty)
                        .kokenBackground()
                        .navigationTitle("tab.today")
                }
            }
            .navigationDestination(for: Word.self) { WordDetailView(word: $0) }
            .toolbar {
                // Favori/paylaşım künyenin kendi araç çubuğunda (`WordDetailView`,
                // `.topBarTrailing`); bu menü çakışmasın diye karşı köşede.
                ToolbarItem(placement: .topBarLeading) {
                    // ponytail: tek giriş noktası, menü sarmalayıcısına gerek yok.
                    NavigationLink {
                        RootFamiliesView()
                    } label: {
                        Label("today.menu.rootFamilies", systemImage: Symbols.rootFamilies)
                    }
                    .tint(Theme.accent)
                }
            }
        }
    }
}
