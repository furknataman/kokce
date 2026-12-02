import SwiftUI
import KokenKit

/// Marka paleti ve tipografi. Beş tema, hepsinde **kırmızı yok**; varsayılan
/// Parşömen (mürekkep laciverti + parşömen). Uygulama ve widget aynı dosyayı
/// derler, bu yüzden buraya yalnızca uygulama uzantısında da derlenebilen
/// şeyler girer.
///
/// Kontrast oranları WCAG 2 bağıl parlaklık formülüyle ölçüldü: `ink`,
/// `inkSoft` ve `accent` her temada, açık ve koyu modda hem `parchment` hem
/// `parchmentDeep` üstünde en az 4.5:1 (küçük metin için AA). Oran simetrik
/// olduğundan `accent` zemin üstüne yazılan `parchment` metin (seçili çip,
/// zaman çizelgesi numarası) de aynı değeri verir.
enum Theme {

    /// Başlıklar ve ana metin.
    static var ink: Color { current.ink }
    /// İkincil metin, rozet yazısı.
    static var inkSoft: Color { current.inkSoft }
    /// Ekran zemini.
    static var parchment: Color { current.parchment }
    /// Kart ve rozet zemini.
    static var parchmentDeep: Color { current.parchmentDeep }
    /// Vurgu rengi; Parşömen'de eskitilmiş altın.
    static var accent: Color { current.accent }
    /// Kart kenarlığı, ayraç ve zaman çizelgesi rayı. Kartlar düz zemin +
    /// ince çizgiyle ayrılır; cam yalnızca kontrollerdedir.
    static var border: Color { current.border }

    // ponytail: her erişimde App Group'tan okunur. Saklanan bir `static var`
    // önbellek Swift 6 katı eşzamanlılıkta paylaşılan değişebilir durum olur;
    // okuma ucuz, önbellek eklenmez. Tema değişince uygulama ağacı `.id` ile,
    // widget `reloadAllTimelines` ile yeniden çizilir.
    private static var current: Palette { palette(for: AppTheme.current()) }

    struct Palette: Sendable {
        let ink: Color
        let inkSoft: Color
        let parchment: Color
        let parchmentDeep: Color
        let accent: Color
        let border: Color
    }

    /// Tema seçicideki örnekler seçili temadan bağımsız olarak her temanın
    /// kendi renklerini gösterir.
    static func palette(for theme: AppTheme) -> Palette {
        switch theme {
        case .parchment: parchmentPalette
        case .aegean: aegeanPalette
        case .olive: olivePalette
        case .lavender: lavenderPalette
        case .charcoal: charcoalPalette
        }
    }

    /// Parşömen: mürekkep laciverti, parşömen zemin, eskitilmiş altın vurgu.
    ///
    /// Açık moddaki vurgu, küçük puntoda okunabilirlik için koyulaştırıldı:
    /// önceki (0.58, 0.44, 0.18) parşömen kart üstünde 3.64:1 veriyordu, yani
    /// WCAG AA'nın küçük metin için istediği 4.5:1'in altında. Şimdiki değer
    /// kart üstünde 4.61:1, ekran zemininde 5.16:1. Koyu modda en düşük oran
    /// 7.28:1 (vurgu, kart üstünde).
    private static let parchmentPalette = Palette(
        ink: adaptive(light: (0.10, 0.15, 0.29), dark: (0.90, 0.91, 0.95)),
        inkSoft: adaptive(light: (0.32, 0.36, 0.48), dark: (0.68, 0.71, 0.80)),
        parchment: adaptive(light: (0.97, 0.95, 0.90), dark: (0.07, 0.08, 0.13)),
        parchmentDeep: adaptive(light: (0.93, 0.90, 0.83), dark: (0.12, 0.14, 0.21)),
        accent: adaptive(light: (0.50, 0.38, 0.16), dark: (0.82, 0.68, 0.38)),
        border: adaptive(light: (0.84, 0.79, 0.69), dark: (0.20, 0.23, 0.32)))

    /// Ege: koyu petrol mürekkep, sis mavisi zemin, deniz yeşili vurgu.
    /// En düşük oran açıkta 5.42:1, koyuda 7.72:1 (ikisi de vurgu, kart üstünde).
    private static let aegeanPalette = Palette(
        ink: adaptive(light: (0.05, 0.20, 0.25), dark: (0.88, 0.94, 0.96)),
        inkSoft: adaptive(light: (0.24, 0.35, 0.40), dark: (0.63, 0.74, 0.79)),
        parchment: adaptive(light: (0.94, 0.96, 0.97), dark: (0.04, 0.09, 0.12)),
        parchmentDeep: adaptive(light: (0.87, 0.92, 0.94), dark: (0.08, 0.15, 0.19)),
        accent: adaptive(light: (0.04, 0.40, 0.46), dark: (0.42, 0.77, 0.81)),
        border: adaptive(light: (0.76, 0.84, 0.87), dark: (0.14, 0.24, 0.29)))

    /// Zeytin: koyu zeytin mürekkep, krem zemin, zeytin yeşili vurgu.
    /// En düşük oran açıkta 5.06:1 (vurgu, kart üstünde), koyuda 8.18:1
    /// (ikincil metin, kart üstünde).
    private static let olivePalette = Palette(
        ink: adaptive(light: (0.16, 0.19, 0.09), dark: (0.91, 0.92, 0.84)),
        inkSoft: adaptive(light: (0.34, 0.37, 0.25), dark: (0.72, 0.74, 0.62)),
        parchment: adaptive(light: (0.95, 0.95, 0.89), dark: (0.07, 0.08, 0.05)),
        parchmentDeep: adaptive(light: (0.90, 0.91, 0.82), dark: (0.12, 0.14, 0.09)),
        accent: adaptive(light: (0.34, 0.40, 0.12), dark: (0.72, 0.78, 0.44)),
        border: adaptive(light: (0.80, 0.81, 0.68), dark: (0.21, 0.24, 0.15)))

    /// Lavanta: mürdüm mürekkep, açık leylak gri zemin, menekşe vurgu. Tonlar
    /// 255°–270° aralığında kalır; pembeye (300° üstü) kaymaz. En düşük oran
    /// açıkta 5.26:1, koyuda 7.62:1 (ikisi de vurgu, kart üstünde).
    private static let lavenderPalette = Palette(
        ink: adaptive(light: (0.22, 0.14, 0.32), dark: (0.93, 0.91, 0.96)),
        inkSoft: adaptive(light: (0.39, 0.33, 0.47), dark: (0.74, 0.70, 0.82)),
        parchment: adaptive(light: (0.96, 0.95, 0.97), dark: (0.08, 0.07, 0.11)),
        parchmentDeep: adaptive(light: (0.91, 0.89, 0.94), dark: (0.14, 0.12, 0.19)),
        accent: adaptive(light: (0.42, 0.30, 0.62), dark: (0.74, 0.66, 0.92)),
        border: adaptive(light: (0.82, 0.79, 0.88), dark: (0.24, 0.21, 0.31)))

    /// Kömür: grafit mürekkep, nötr gri zemin, çelik mavisi vurgu. En düşük
    /// oran açıkta 5.23:1, koyuda 7.81:1 (ikisi de ikincil metin, kart üstünde).
    private static let charcoalPalette = Palette(
        ink: adaptive(light: (0.13, 0.14, 0.15), dark: (0.92, 0.92, 0.93)),
        inkSoft: adaptive(light: (0.35, 0.36, 0.38), dark: (0.70, 0.71, 0.73)),
        parchment: adaptive(light: (0.95, 0.95, 0.94), dark: (0.07, 0.07, 0.08)),
        parchmentDeep: adaptive(light: (0.89, 0.89, 0.88), dark: (0.13, 0.13, 0.14)),
        accent: adaptive(light: (0.27, 0.33, 0.40), dark: (0.70, 0.77, 0.85)),
        border: adaptive(light: (0.80, 0.80, 0.79), dark: (0.23, 0.23, 0.25)))

    static let cardCornerRadius: CGFloat = 20
    /// iPad'de metin sütunu bu genişlikte durur; daha geniş satırlar okumayı
    /// zorlaştırır. iPhone'da zaten ekran bundan dar, etkisi yoktur.
    static let contentMaxWidth: CGFloat = 720
    /// Ekran kenarı boşluğu; kartlar ve başlıklar aynı hizada durur.
    static let screenPadding: CGFloat = 20

    private static func adaptive(light: (Double, Double, Double),
                                 dark: (Double, Double, Double)) -> Color {
        Color(uiColor: UIColor { traits in
            let channels = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: channels.0, green: channels.1, blue: channels.2, alpha: 1)
        })
    }
}

extension View {
    /// Ekranların parşömen zemini.
    func kokenBackground() -> some View {
        background(Theme.parchment.ignoresSafeArea())
    }

    /// İçerik kartı: düz zemin + ince kenarlık. Cam değil — Liquid Glass
    /// yalnızca gezinme ve kontrollerde kullanılır.
    func kokenCard() -> some View {
        padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.parchmentDeep, in: RoundedRectangle(cornerRadius: Theme.cardCornerRadius))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.cardCornerRadius)
                    .strokeBorder(Theme.border, lineWidth: 1)
            }
    }
}

extension View {
    /// Okunabilir genişlikte, ortalanmış içerik sütunu. Listeler tam
    /// genişlikte kalır; bu yalnızca metin kartları içindir. Genişlik
    /// verilmezse `Theme.contentMaxWidth` kullanılır — iki sütuna bölünen
    /// geniş düzenler daha geniş bir sütun ister.
    func kokenContentColumn(maxWidth: CGFloat = Theme.contentMaxWidth) -> some View {
        frame(maxWidth: maxWidth)
            .frame(maxWidth: .infinity)
    }
}

extension Font {
    /// Kelime başlıkları serif.
    static func kokenWord(_ style: Font.TextStyle = .largeTitle) -> Font {
        .system(style, design: .serif).weight(.semibold)
    }
}
