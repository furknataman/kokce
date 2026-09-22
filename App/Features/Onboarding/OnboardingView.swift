import SwiftUI
import KokenKit

/// İlk açılıştaki dört sayfalık tanıtım: uygulama, keşif, widget ve tema.
/// `KokenApp` bunu sekme ağacının `.id`'si dışından tam ekran açar; tema
/// değişince tanıtım kapanmaz.
struct OnboardingView: View {

    enum Page: Int, CaseIterable {
        case intro, explore, widget, theme
    }

    @Environment(AppModel.self) private var model
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    /// Sayfa indeksi burada durur: tema değişince yalnızca sayfaların içeriği
    /// yeniden kurulur, gösterilen sayfa yerinde kalır.
    @State private var page: Page
    private let finish: () -> Void

    /// `page`, anlık görüntü testinin belirli bir sayfadan başlayabilmesi için.
    init(page: Page = .intro, finish: @escaping () -> Void) {
        _page = State(initialValue: page)
        self.finish = finish
    }

    var body: some View {
        // Tema gövdede okunur: değişince zemin, noktalar ve düğme de yeni
        // renkleri alır. `ForEach` kapanışındaki okuma bu gövdeye bağlanmıyor.
        let theme = model.theme
        VStack(spacing: 0) {
            skipBar
            TabView(selection: $page) {
                ForEach(Page.allCases, id: \.self) { item in
                    ScrollView {
                        content(for: item)
                            .padding(.horizontal, Theme.screenPadding)
                            .padding(.vertical, 24)
                            .kokenContentColumn()
                            // Renkler çizim anında okunur; yeni tema ancak
                            // içerik yeniden kurulunca görünür.
                            .id(theme)
                    }
                    // Kısa içerik dikeyde ortalanır; büyük yazı boyunda ya da
                    // yatayda sığmayan içerik kaydırılır.
                    .defaultScrollAnchor(.center, for: .alignment)
                    .scrollBounceBehavior(.basedOnSize)
                    .tag(item)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            controls
        }
        .kokenBackground()
        .tint(Theme.accent)
    }

    // MARK: - Çubuklar

    /// Son sayfada "Geç" gizlenir ama yeri korunur; sayfalar arasında içerik
    /// dikeyde zıplamaz.
    private var skipBar: some View {
        HStack {
            Spacer()
            Button("onboarding.skip", action: finish)
                .font(.body.weight(.medium))
                .foregroundStyle(Theme.accent)
                .opacity(page == .theme ? 0 : 1)
                .disabled(page == .theme)
                .accessibilityHidden(page == .theme)
        }
        .frame(minHeight: 44)
        .padding(.horizontal, Theme.screenPadding)
    }

    private var controls: some View {
        VStack(spacing: 20) {
            pageIndicator
            Button(action: advance) {
                Text(page == .theme ? LocalizedStringKey("onboarding.start") : "onboarding.next")
                    .font(.headline)
                    .foregroundStyle(Theme.parchment)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Theme.accent, in: Capsule())
            }
            .buttonStyle(.plain)
            .frame(maxWidth: 420)
        }
        .padding(.horizontal, Theme.screenPadding)
        .padding(.top, 12)
        .padding(.bottom, 16)
    }

    /// Sistem sayfa noktaları parşömen zeminde beyaz kalıp kayboluyordu;
    /// yerine temanın renkleriyle çizilir. Sayfalar kaydırmayla ve "Devam"
    /// düğmesiyle geçildiği için noktalar yalnızca görseldir.
    private var pageIndicator: some View {
        // Renkler kapanışın dışında okunur: `ForEach` verisi değişmediği için
        // kapanış içindeki okuma tema değişiminde tazelenmiyordu.
        let active = Theme.accent
        let inactive = Theme.inkSoft.opacity(0.3)
        return HStack(spacing: 8) {
            ForEach(Page.allCases, id: \.self) { item in
                Capsule()
                    .fill(item == page ? active : inactive)
                    .frame(width: item == page ? 20 : 8, height: 8)
            }
        }
        .animation(.snappy, value: page)
        .accessibilityHidden(true)
    }

    private func advance() {
        if let next = Page(rawValue: page.rawValue + 1) {
            withAnimation { page = next }
        } else {
            finish()
        }
    }

    // MARK: - Sayfalar

    @ViewBuilder
    private func content(for page: Page) -> some View {
        @Bindable var model = model
        // Yatay iPhone'da maket ile metin alt alta sığmıyor; yan yana dizilir.
        let sideBySide = page == .widget && verticalSizeClass == .compact
        let layout = sideBySide ? AnyLayout(HStackLayout(spacing: 28)) : AnyLayout(VStackLayout(spacing: 28))
        layout {
            switch page {
            case .intro: emblem(Symbols.onboardingIntro)
            case .explore: emblem(Symbols.onboardingExplore)
            case .widget: widgetSample
            case .theme: emblem(Symbols.onboardingTheme)
            }
            VStack(alignment: sideBySide ? .leading : .center, spacing: 12) {
                Text(title(for: page))
                    .font(.kokenWord(.title))
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(message(for: page))
                    .font(.body)
                    .foregroundStyle(Theme.inkSoft)
            }
            .multilineTextAlignment(sideBySide ? .leading : .center)
            if page == .theme {
                ThemePicker(selection: $model.theme)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func title(for page: Page) -> LocalizedStringKey {
        switch page {
        case .intro: "onboarding.intro.title"
        case .explore: "onboarding.explore.title"
        case .widget: "onboarding.widget.title"
        case .theme: "onboarding.theme.title"
        }
    }

    private func message(for page: Page) -> LocalizedStringKey {
        switch page {
        case .intro: "onboarding.intro.body"
        case .explore: "onboarding.explore.body"
        case .widget: "onboarding.widget.body"
        case .theme: "onboarding.theme.body"
        }
    }

    /// Kart zemininde vurgu renginde simge; yalnızca süs. Yatay iPhone'da
    /// (dar yükseklik) metne ve tema seçiciye yer açmak için çizilmez.
    @ViewBuilder
    private func emblem(_ symbol: String) -> some View {
        if verticalSizeClass != .compact {
            emblemImage(symbol)
        }
    }

    private func emblemImage(_ symbol: String) -> some View {
        Image(systemName: symbol)
            .font(.system(size: 44))
            .foregroundStyle(Theme.accent)
            .frame(width: 112, height: 112)
            .background(Theme.parchmentDeep, in: Circle())
            .overlay { Circle().strokeBorder(Theme.border, lineWidth: 1) }
            .accessibilityHidden(true)
    }

    /// Küçük widget maketi. İlk açılışta günün kelimesi henüz yüklenmemiş
    /// olabilir, bu yüzden sabit bir örnek gösterilir. Gerçek widget
    /// görünümü uzantıda kalır, uygulamaya taşınmaz.
    private var widgetSample: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline) {
                Text(verbatim: WidgetSample.word)
                    .font(.kokenWord(.title2))
                    .foregroundStyle(Theme.ink)
                Spacer(minLength: 8)
                Image(systemName: Symbols.onboardingIntro)
                    .font(.caption)
                    .foregroundStyle(Theme.accent)
                    .accessibilityHidden(true)
            }
            Text(verbatim: WidgetSample.shortMeaning)
                .font(.caption)
                .foregroundStyle(Theme.inkSoft)
            Spacer(minLength: 16)
            Text(verbatim: WidgetSample.originName)
                .font(.caption2)
                .foregroundStyle(Theme.inkSoft)
        }
        .frame(minHeight: 132, alignment: .topLeading)
        .kokenCard()
        .frame(maxWidth: 220)
        .accessibilityElement(children: .combine)
    }
}

/// Maketteki örnek: `Resources/Content/words.json` içindeki "kalem"
/// maddesinden birebir (`word`, `shortMeaning`; köken dili `donorLanguage`
/// "ar" → katalogdaki `languages` sözlüğünde "Arapça"). Sözlük içeriği
/// yalnızca Türkçedir, İngilizce arayüzde de böyle kalır.
private enum WidgetSample {
    static let word = "kalem"
    static let shortMeaning = "Yazı yazmaya veya çizim yapmaya yarayan araç."
    static let originName = "Arapça"
}
