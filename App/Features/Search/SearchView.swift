import SwiftUI
import KokenKit

/// Arama sekmesi. iOS 26'da sistem, arama rolündeki sekmenin alanını alt
/// çubuğa yerleştirir (Müzik uygulamasındaki gibi); iOS 18'de alan üsttedir.
/// Alttaki alan yalnızca `NavigationStack` ile beliriyor — `NavigationSplitView`
/// alanı kenar sütununun üst çubuğuna alıyor — bu yüzden dar genişlikte yığın,
/// geniş genişlikte (iPad) liste + künye bölünmüş görünümdür. Seçim Sözlük'ten
/// bağımsız, yalnızca bu sekmeye özgüdür.
struct SearchView: View {

    @Environment(AppModel.self) private var model
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var suggestion: SuggestionRequest?

    var body: some View {
        Group {
            if horizontalSizeClass == .compact {
                stack
            } else {
                split
            }
        }
        .sheet(item: $suggestion) { SuggestWordSheet(word: $0.word) }
    }

    private var stack: some View {
        @Bindable var model = model
        return NavigationStack {
            pushContent
                .kokenBackground()
                .navigationTitle("tab.search")
                .navigationDestination(for: Word.self) { WordDetailView(word: $0) }
                // Alan alt çubuğa ancak gezinme kabının *içinde* uygulanınca yerleşir.
                .searchable(text: $model.searchText, prompt: Text("dictionary.search"))
                .kokenSearchToolbarMinimized()
        }
    }

    private var split: some View {
        @Bindable var model = model
        return NavigationSplitView {
            selectionContent
                .kokenBackground()
                .navigationTitle("tab.search")
        } detail: {
            detail
        }
        // Bölünmüş görünümde alan kenar sütununun içinde kayboluyor, dışarıda kalmalı.
        .searchable(text: $model.searchText, prompt: Text("dictionary.search"))
    }

    private var query: String {
        model.searchText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    @ViewBuilder
    private var placeholder: some View {
        if query.isEmpty {
            ContentUnavailableView("search.hint", systemImage: Symbols.searchHint)
        } else {
            // Sonuç yoksa aranan kelime tek dokunuşla önerilebilir; sorgu
            // öneri sayfasına hazır gelir.
            ContentUnavailableView {
                Label(String(format: String(localized: "search.noResults.title"), query),
                      systemImage: Symbols.searchHint)
            } description: {
                Text("search.noResults.body")
            } actions: {
                Button {
                    suggestion = SuggestionRequest(word: query)
                } label: {
                    Label("search.suggest", systemImage: Symbols.suggestWord)
                        .font(.headline)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .tint(Theme.accent)
            }
        }
    }

    @ViewBuilder
    private var pushContent: some View {
        let words = model.searchResults
        if words.isEmpty {
            placeholder
        } else {
            List(words) { word in
                NavigationLink(value: word) { WordRow(word: word) }
                    .listRowBackground(Theme.parchment)
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
    }

    @ViewBuilder
    private var selectionContent: some View {
        @Bindable var model = model
        let words = model.searchResults
        if words.isEmpty {
            placeholder
        } else {
            List(selection: $model.searchSelection) {
                ForEach(words) { word in
                    WordRow(word: word)
                        .tag(word)
                        .listRowBackground(word == model.searchSelection ? Theme.parchmentDeep : Theme.parchment)
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
    }

    @ViewBuilder
    private var detail: some View {
        if let word = model.searchSelection {
            NavigationStack {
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
}

private extension View {
    /// iOS 26'da arama alanı kaydırınca büyütece iner; iOS 18'de karşılığı yok.
    @ViewBuilder
    func kokenSearchToolbarMinimized() -> some View {
        if #available(iOS 26.0, *) {
            searchToolbarBehavior(.minimize)
        } else {
            self
        }
    }
}
