import SwiftUI
import KokenKit

/// "Yolları kesişenler" kartı. Akrabalık değil, yalnızca köken zincirinde aynı
/// (dil, biçim) çiftini paylaşma iddiası taşır — bu yüzden altyazı "aynı
/// kökten" demez, "yolları kesişiyor" der.
struct RootLinksCard: View {

    @Environment(AppModel.self) private var model
    let word: Word
    let links: [RootLink]

    var body: some View {
        SectionCard(title: "detail.rootLinks", systemImage: Symbols.rootLinks) {
            VStack(alignment: .leading, spacing: 14) {
                ForEach(links) { link in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(caption(for: link))
                            .font(.caption)
                            .foregroundStyle(Theme.inkSoft)
                        FlowLayout(spacing: 8) {
                            ForEach(otherWords(in: link)) { other in
                                NavigationLink(value: other) { RootLinkChip(word: other) }
                                    .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
        }
    }

    private func caption(for link: RootLink) -> String {
        String(format: String(localized: "detail.rootLinks.caption"),
              model.languageName(link.language) ?? link.language, link.form)
    }

    /// Kümedeki kendisi dışındaki kelimeler. Kimlikler doğrudan katalogdan
    /// geldiği için (akraba çiplerinin aksine) her zaman bir maddeye karşılık
    /// gelir.
    private func otherWords(in link: RootLink) -> [Word] {
        link.wordIDs.filter { $0 != word.id }.compactMap { model.catalog?.word(id: $0) }
    }
}

/// Kesişen kelime çipi. `RootFamiliesView` de aynı çipi kullanır.
struct RootLinkChip: View {

    let word: Word

    var body: some View {
        Text(word.word)
            .font(.subheadline.weight(.medium))
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(Theme.parchment, in: RoundedRectangle(cornerRadius: 12))
            .overlay { RoundedRectangle(cornerRadius: 12).strokeBorder(Theme.border, lineWidth: 1) }
    }
}
