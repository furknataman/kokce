import Foundation
import Testing
@testable import Koken

@Suite("Kelime önerisi e-postası")
struct WordSuggestionTests {

    @Test("Boş ya da yalnız boşluktan oluşan kelime öneri sayılmaz")
    func rejectsBlankWord() {
        #expect(WordSuggestion(word: "") == nil)
        #expect(WordSuggestion(word: "  \n\t ") == nil)
    }

    @Test("Kelime ve not kırpılır, konu sabit biçimdedir")
    func trimsAndBuildsSubject() throws {
        let suggestion = try #require(WordSuggestion(word: "  muşamba \n", note: "  annem derdi  "))
        #expect(suggestion.word == "muşamba")
        #expect(suggestion.note == "annem derdi")
        #expect(suggestion.subject == "Kökçe kelime önerisi: muşamba")
        #expect(suggestion.body.contains("muşamba"))
        #expect(suggestion.body.contains("annem derdi"))
    }

    @Test("Not boşsa gövdede not satırı yoktur")
    func omitsEmptyNote() throws {
        let suggestion = try #require(WordSuggestion(word: "çay"))
        #expect(!suggestion.body.contains("\n"))
    }

    @Test("mailto bağlantısı alıcıyı taşır, konu ve gövde yüzde kodludur")
    func buildsPercentEncodedMailto() throws {
        let suggestion = try #require(WordSuggestion(word: "a&b=c+d", note: "satır 1\nsatır 2 #?"))
        let url = try #require(suggestion.mailtoURL)
        #expect(url.scheme == "mailto")
        #expect(url.absoluteString.hasPrefix("mailto:solvyy.app@gmail.com?subject="))

        let components = try #require(URLComponents(url: url, resolvingAgainstBaseURL: false))
        let items = Dictionary(uniqueKeysWithValues: (components.queryItems ?? []).map { ($0.name, $0.value ?? "") })
        #expect(items.count == 2)
        #expect(items["subject"] == suggestion.subject)
        #expect(items["body"] == suggestion.body)
        #expect(!url.absoluteString.contains(" "))
    }
}
