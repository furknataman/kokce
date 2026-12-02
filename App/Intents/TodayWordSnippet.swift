import SwiftUI
import KokenKit

/// `TodayWordIntent`in gösterdiği snippet. Süreç dışı render edildiği için
/// `@Environment(AppModel.self)` kullanılamaz — yalnızca `Theme` ve intent'in
/// hazırladığı veriyle kendi kendine yeterli.
struct TodayWordSnippet: View {
    let word: Word?
    /// Kronolojik köken yolu ("Eski Yunanca → Arapça → Türkçe"), `TodayWordIntent`
    /// içinde `AppModel.originPath` mantığının kopyasıyla kurulur.
    let originPath: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let word {
                Text(word.word)
                    .font(.kokenWord(.title2))
                    .foregroundStyle(Theme.ink)

                Text(word.shortMeaning)
                    .font(.body)
                    .foregroundStyle(Theme.ink)

                if !originPath.isEmpty {
                    Text(originPath.joined(separator: " → "))
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(Theme.inkSoft)
                }
            } else {
                Text("today.empty")
                    .font(.body)
                    .foregroundStyle(Theme.inkSoft)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.parchment)
    }
}
