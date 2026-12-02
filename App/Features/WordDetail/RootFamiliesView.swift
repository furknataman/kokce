import SwiftUI
import KokenKit

/// Katalogdaki tüm "yolları kesişenler" kümelerinin listesi. Bugün sekmesi
/// araç çubuğundaki menüden açılır. Kesişme köken zincirinde aynı (dil,
/// biçim) paylaşımı demektir, akrabalık iddiası taşımaz.
struct RootFamiliesView: View {

    @Environment(AppModel.self) private var model

    var body: some View {
        Group {
            if model.rootLinks.isEmpty {
                ContentUnavailableView("rootFamilies.empty", systemImage: Symbols.rootFamilies)
                    .kokenBackground()
            } else {
                List(model.rootLinks) { link in
                    RootFamilyRow(link: link)
                        .listRowBackground(Theme.parchment)
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .kokenBackground()
            }
        }
        .navigationTitle("rootFamilies.title")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct RootFamilyRow: View {

    @Environment(AppModel.self) private var model
    let link: RootLink

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                Text(link.form)
                    .font(.kokenWord(.headline))
                    .foregroundStyle(Theme.ink)
                Text(model.languageName(link.language) ?? link.language)
                    .font(.caption)
                    .foregroundStyle(Theme.inkSoft)
            }
            FlowLayout(spacing: 6) {
                ForEach(words) { word in
                    NavigationLink(value: word) { RootLinkChip(word: word) }
                        .buttonStyle(.plain)
                }
            }
        }
        .padding(.vertical, 6)
    }

    private var words: [Word] {
        link.wordIDs.compactMap { model.catalog?.word(id: $0) }
    }
}
