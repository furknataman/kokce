import SwiftUI
import KokenKit

/// Tema seçici: her tema kendi zemini, mürekkebi ve vurgusuyla küçük bir
/// örnek olarak gösterilir. Tanıtımın son sayfasında ve Ayarlar'da aynı
/// bileşen kullanılır.
struct ThemePicker: View {

    @Binding var selection: AppTheme
    /// Yazı büyüdükçe aralık da açılır; yoksa büyük boylarda yan yana
    /// adlar birbirine yapışık okunuyordu.
    @ScaledMetric(relativeTo: .caption) private var spacing: CGFloat = 8

    var body: some View {
        // Büyük yazı boylarında seçenekler kırpılmak yerine alt satıra iner.
        FlowLayout(spacing: spacing, centered: true) {
            ForEach(AppTheme.allCases, id: \.self) { theme in
                option(theme)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func option(_ theme: AppTheme) -> some View {
        let isSelected = theme == selection
        return Button {
            selection = theme
        } label: {
            VStack(spacing: 6) {
                swatch(Theme.palette(for: theme), isSelected: isSelected)
                Text(theme.title)
                    .font(.caption.weight(isSelected ? .semibold : .regular))
                    .foregroundStyle(isSelected ? Theme.ink : Theme.inkSoft)
                    .multilineTextAlignment(.center)
            }
            .frame(minWidth: 56)
            .contentShape(Rectangle())
        }
        // Form satırında varsayılan stil, satırın tamamını tek düğme yapar.
        .buttonStyle(.plain)
        .accessibilityLabel(Text(theme.title))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    /// Zemin rengi daire, içinde mürekkep renginde serif "Aa" ve vurgu
    /// noktası. Seçili olanın çevresinde vurgu halkası ve onay işareti durur;
    /// renk dışında bir işaret de olsun diye.
    private func swatch(_ palette: Theme.Palette, isSelected: Bool) -> some View {
        Circle()
            .fill(palette.parchment)
            .overlay { Circle().strokeBorder(palette.border, lineWidth: 1) }
            .overlay {
                Text(verbatim: "Aa")
                    .font(.system(size: 17, weight: .semibold, design: .serif))
                    .foregroundStyle(palette.ink)
            }
            .overlay(alignment: .bottomTrailing) {
                Circle()
                    .fill(palette.accent)
                    .frame(width: 11, height: 11)
                    .offset(x: -3, y: -3)
            }
            .frame(width: 44, height: 44)
            .padding(4)
            .overlay {
                if isSelected {
                    Circle().strokeBorder(Theme.accent, lineWidth: 2)
                }
            }
            .overlay(alignment: .topTrailing) {
                if isSelected {
                    Image(systemName: Symbols.themeSelected)
                        .font(.system(size: 16))
                        .foregroundStyle(Theme.parchment, Theme.accent)
                }
            }
            .accessibilityHidden(true)
    }
}

extension AppTheme {
    /// Tema adı. Anahtarlar tek tek yazılır ki katalog taraması onları bulsun.
    var title: LocalizedStringKey {
        switch self {
        case .parchment: "theme.parchment"
        case .aegean: "theme.aegean"
        case .olive: "theme.olive"
        case .lavender: "theme.lavender"
        case .charcoal: "theme.charcoal"
        }
    }
}
