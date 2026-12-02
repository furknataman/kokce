import SwiftUI
import KokenKit

/// Bir kelimenin tam künyesi. Bugün sekmesi bunu günün kelimesiyle, Sözlük
/// listeden seçilen maddeyle gösterir; tek fark başlıktaki gün satırıdır.
struct WordDetailView: View {

    @Environment(AppModel.self) private var model

    let word: Word
    /// Bugün sekmesinde kartın üstünde yazan gün. Sözlükte `nil`.
    var day: Date?

    /// İki sütunlu düzene geçilen genişlik eşiği ve o düzendeki azami sütun
    /// genişliği. Yalnızca iPad'de (ve geniş iPhone yatay modunda) aşılır.
    private static let wideLayoutThreshold: CGFloat = 900
    private static let wideLayoutMaxWidth: CGFloat = 1100

    @State private var width: CGFloat = 0
    private var isWideLayout: Bool { width >= Self.wideLayoutThreshold }

    var body: some View {
        ScrollView {
            Group {
                if isWideLayout {
                    HStack(alignment: .top, spacing: 16) {
                        VStack(alignment: .leading, spacing: 16) { leadingCards }
                            .fixedSize(horizontal: false, vertical: true)
                        VStack(alignment: .leading, spacing: 16) { trailingCards }
                            .fixedSize(horizontal: false, vertical: true)
                    }
                } else {
                    VStack(alignment: .leading, spacing: 16) {
                        leadingCards
                        trailingCards
                    }
                }
            }
            .padding(Theme.screenPadding)
            .kokenContentColumn(maxWidth: isWideLayout ? Self.wideLayoutMaxWidth : Theme.contentMaxWidth)
        }
        .onGeometryChange(for: CGFloat.self, of: \.size.width) { width = $0 }
        .kokenBackground()
        .scrollIndicators(.hidden)
        // iOS 26'da sekme çubuğu içeriğin üzerinde yüzer. Güvenli alan son
        // kartı çubuğun altında bırakmıyor ama kart çubuğa yapışıyordu; bu
        // pay kartı çubuktan ayırır. iOS 18'de de fazladan alt boşluk olur.
        .contentMargins(.bottom, 16, for: .scrollContent)
        .navigationTitle(day == nil ? Text(word.word) : Text("tab.today"))
        .navigationBarTitleDisplayMode(day == nil ? .inline : .large)
        .toolbar { toolbar }
    }

    /// Geniş düzende sol sütun: başlık, yolculuk kartı, güncel anlam.
    @ViewBuilder
    private var leadingCards: some View {
        header
        SectionCard(title: "detail.journey", systemImage: Symbols.journey) {
            JourneyTimeline(steps: word.chain)
        }
        meaning
    }

    /// Geniş düzende sağ sütun: kalan kartlar. Dar düzende `leadingCards`'ın
    /// ardından aynı sırayla gelir, önceki tek sütun akışıyla birebir.
    @ViewBuilder
    private var trailingCards: some View {
        if let attestation = word.firstAttestation {
            AttestationCard(attestation: attestation)
        }
        if !word.relatives.isEmpty {
            RelativesCard(relatives: word.relatives)
        }
        let rootLinks = model.rootLinks(for: word)
        if !rootLinks.isEmpty {
            RootLinksCard(word: word, links: rootLinks)
        }
        if let alternatives = word.alternatives, !alternatives.isEmpty {
            AlternativesCard(alternatives: alternatives)
        }
        if let funFact = word.funFact {
            SectionCard(title: "detail.funFact", systemImage: Symbols.funFact) {
                Text(funFact)
                    .font(.subheadline)
                    .foregroundStyle(Theme.inkSoft)
            }
        }
        SourcesCard(sources: word.sources)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let day {
                Text(day.formatted(.dateTime.day().month(.wide)))
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Theme.accent)
            }
            FlowLayout(spacing: 8) {
                OriginBadge(word: word)
                RarityBadge(word: word)
            }
            Text(word.word)
                .font(.kokenWord())
                .foregroundStyle(Theme.ink)
            Text(word.partOfSpeech)
                .font(.caption)
                .italic()
                .foregroundStyle(Theme.inkSoft)
            Text(word.shortMeaning)
                .font(.body)
                .foregroundStyle(Theme.inkSoft)
        }
        .kokenCard()
    }

    private var meaning: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionCard(title: "detail.currentMeaning", systemImage: Symbols.currentMeaning) {
                Text(word.currentMeaning)
                    .font(.body)
                    .foregroundStyle(Theme.ink)
            }
            SectionCard(title: "detail.story", systemImage: Symbols.story) {
                Text(word.story)
                    .font(.body)
                    .foregroundStyle(Theme.ink)
            }
        }
    }

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        // Araç çubuğu öğelerine iOS 26 cam görünümü sistem tarafından zaten
        // verilir; `.buttonStyle(.glass)` eklenince kapsülün içine ikinci bir
        // kapsül biniyor. Cam, çubuğun dışındaki kontrollerde (filtre çipleri)
        // elle uygulanır.
        ToolbarItem(placement: .topBarTrailing) { favoriteButton }
        if #available(iOS 27.0, *) {
            // Dar araç çubuğunda paylaş, favoriden önce taşan/kaybolan öğe
            // olsun — künye önce favorilenir, paylaşım ikincil eylemdir.
            ToolbarItem(placement: .topBarTrailing) { shareButton }
                .visibilityPriority(.low)
        } else {
            ToolbarItem(placement: .topBarTrailing) { shareButton }
        }
    }

    private var isFavorite: Bool { model.isFavorite(word) }

    private var favoriteButton: some View {
        Button {
            model.toggleFavorite(word)
        } label: {
            Label(isFavorite ? "detail.favorite.remove" : "detail.favorite.add",
                  systemImage: isFavorite ? Symbols.favoriteFilled : Symbols.favorite)
                .contentTransition(.symbolEffect(.replace))
                .symbolEffect(.bounce, value: isFavorite)
        }
        .tint(Theme.accent)
    }

    private var shareButton: some View {
        ShareLink(item: model.shareText(for: word)) {
            Label("detail.share", systemImage: Symbols.share)
        }
        .tint(Theme.accent)
    }

}
