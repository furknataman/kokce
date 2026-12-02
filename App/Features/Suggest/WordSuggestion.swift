import Foundation

/// Kullanıcının önerdiği kelimenin e-posta karşılığı. Sunucu yok, hesap yok:
/// öneri kullanıcının kendi e-posta uygulamasından gider, uygulama hiçbir
/// şey saklamaz ve göndermez.
struct WordSuggestion: Equatable {

    /// Önerilerin gittiği adres; gizlilik bildirimindeki iletişim adresiyle aynı.
    static let recipient = "solvyy.app@gmail.com"

    let word: String
    let note: String

    /// Boşluklar kırpılır; kelime boşsa öneri yoktur.
    init?(word: String, note: String = "") {
        let word = word.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !word.isEmpty else { return nil }
        self.word = word
        self.note = note.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Konu satırı bilerek yerelleştirilmez: gelen kutusunda tek biçimle süzülür.
    var subject: String { "Kökçe kelime önerisi: \(word)" }

    var body: String {
        var lines = [String(format: String(localized: "suggest.mail.word"), word)]
        if !note.isEmpty {
            lines.append(String(format: String(localized: "suggest.mail.note"), note))
        }
        return lines.joined(separator: "\n\n")
    }

    /// Mail hesabı kurulu değilse kullanılan `mailto:` bağlantısı. Konu ve
    /// gövde yüzde kodlanır; `+`, `&`, `=` gibi karakterler de kodlanır ki
    /// sorgu parametresi olarak bölünmesin.
    var mailtoURL: URL? {
        var allowed = CharacterSet.urlQueryAllowed
        allowed.remove(charactersIn: "&=+?#")
        guard let subject = subject.addingPercentEncoding(withAllowedCharacters: allowed),
              let body = body.addingPercentEncoding(withAllowedCharacters: allowed) else { return nil }
        return URL(string: "mailto:\(Self.recipient)?subject=\(subject)&body=\(body)")
    }
}

/// Öneri sayfasını açan istek; Arama'dan gelirse sorgu ön doldurulur.
struct SuggestionRequest: Identifiable {
    let id = UUID()
    var word: String = ""
}
