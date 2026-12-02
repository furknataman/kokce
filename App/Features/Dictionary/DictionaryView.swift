import SwiftUI
import KokenKit

/// Sözlük sekmesi: köken dili çipleri ve madde listesi. `NavigationSplitView`
/// iPad'de liste + künyeyi yan yana gösterir, iPhone'da (ve dar iPad
/// pencerelerinde) kendiliğinden tek sütuna çöker. Deep link seçimi
/// doğrudan `AppModel` üzerinden doldurur.
struct DictionaryView: View {

    @Environment(AppModel.self) private var model

    var body: some View {
        NavigationSplitView {
            sidebar
        } detail: {
            detail
        }
    }

    private var sidebar: some View {
        VStack(spacing: 0) {
            DictionaryFilterBar()
            content
        }
        .kokenBackground()
        .navigationTitle("tab.dictionary")
    }

    @ViewBuilder
    private var content: some View {
        @Bindable var model = model
        let words = model.filteredWords
        if words.isEmpty {
            emptyState
        } else {
            List(selection: $model.dictionarySelection) {
                ForEach(words) { word in
                    WordRow(word: word)
                        .tag(word)
                        .listRowBackground(word == model.dictionarySelection ? Theme.parchmentDeep : Theme.parchment)
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
    }

    @ViewBuilder
    private var detail: some View {
        @Bindable var model = model
        if let word = model.dictionarySelection {
            NavigationStack(path: $model.dictionaryDetailPath) {
                WordDetailView(word: word)
                    .navigationDestination(for: Word.self) { WordDetailView(word: $0) }
            }
            .id(word.id)
        } else {
            NavigationStack {
                ContentUnavailableView("detail.selectWord", systemImage: Symbols.selectWord)
                    .kokenBackground()
            }
        }
    }

    @ViewBuilder
    private var emptyState: some View {
        if model.showFavoritesOnly {
            ContentUnavailableView("dictionary.favorites.empty", systemImage: Symbols.dictionaryFavoritesEmpty)
        } else {
            ContentUnavailableView("dictionary.empty", systemImage: Symbols.dictionaryEmpty)
        }
    }
}

/// Liste satırı: kelime, küçük köken rozeti ve kısa anlam. Yazı tipi
/// büyüdüğünde rozet kelimenin altına iner, satır taşmaz. Arama sekmesi de
/// kullanır.
struct WordRow: View {

    @Environment(AppModel.self) private var model
    let word: Word

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    title
                    badges
                }
                VStack(alignment: .leading, spacing: 4) {
                    title
                    badges
                }
            }
            Text(word.shortMeaning)
                .font(.footnote)
                .foregroundStyle(Theme.inkSoft)
        }
        .padding(.vertical, 3)
        .accessibilityElement(children: .combine)
    }

    private var title: some View {
        Text(word.word)
            .font(.kokenWord(.headline))
            .foregroundStyle(Theme.ink)
    }

    private var badges: some View {
        HStack(spacing: 6) {
            if let origin = model.originText(for: word) {
                Text(origin)
                    .font(.caption2)
                    .foregroundStyle(Theme.inkSoft)
                    // Büyük puntoda tek satır yolun sonunu ("→ Türkçe")
                    // kırpıyordu; iki satır bilgiyi geri getiriyor.
                    .lineLimit(2)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 2)
                    .background(Theme.parchmentDeep, in: Capsule())
            }
            RarityBadge(word: word, background: Theme.parchmentDeep)
        }
    }
}
