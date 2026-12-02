import Foundation
import Testing
import KokenKit

@Suite("Kök ağı")
struct RootNetworkTests {

    @Test("Aynı (dil, biçim) paylaşan iki kelime tek RootLink'te, katalog sırasında")
    func groupsSharedRoot() {
        let hak = word(id: "hak", chain: [
            ChainStep(language: "ar", form: "ḥaḳḳ", meaning: "doğruluk", period: nil, reconstructed: false),
            ChainStep(language: "tr", form: "hak", meaning: "doğruluk", period: nil, reconstructed: false)
        ])
        let hukuk = word(id: "hukuk", chain: [
            ChainStep(language: "ar", form: "ḥaḳḳ", meaning: "doğruluk", period: nil, reconstructed: false),
            ChainStep(language: "tr", form: "hukuk", meaning: "haklar bütünü", period: nil, reconstructed: false)
        ])
        let links = RootNetwork.links(in: catalog([hak, hukuk]))
        #expect(links.count == 1)
        #expect(links.first?.language == "ar")
        #expect(links.first?.form == "ḥaḳḳ")
        #expect(links.first?.wordIDs == ["hak", "hukuk"])
    }

    /// En önemli test: aksan katlaması yapılsaydı `ḫāla` (خ) ile `ḥāla` (ح)
    /// tek kümeye düşer, "hayal ile durum aynı kökten" gibi uydurma bir iddia
    /// ortaya çıkardı. İkisi ayrı köktür ve ayrı link üretmelidir.
    @Test("Aksan katlanmaz: ḫāla ile ḥāla ayrı link üretir")
    func doesNotFoldDiacritics() {
        let hayal = word(id: "hayal", chain: [
            ChainStep(language: "ar", form: "ḫāla", meaning: "sanmak", period: nil, reconstructed: false)
        ])
        let muhayyile = word(id: "muhayyile", chain: [
            ChainStep(language: "ar", form: "ḫāla", meaning: "sanmak", period: nil, reconstructed: false)
        ])
        let hal = word(id: "hâl", chain: [
            ChainStep(language: "ar", form: "ḥāla", meaning: "durum", period: nil, reconstructed: false)
        ])
        let ahval = word(id: "ahval", chain: [
            ChainStep(language: "ar", form: "ḥāla", meaning: "durum", period: nil, reconstructed: false)
        ])
        let links = RootNetwork.links(in: catalog([hayal, muhayyile, hal, ahval]))
        #expect(links.count == 2)
        #expect(Set(links.map(\.form)) == ["ḫāla", "ḥāla"])
        let hayalLink = links.first { $0.form == "ḫāla" }
        let halLink = links.first { $0.form == "ḥāla" }
        #expect(hayalLink?.wordIDs == ["hayal", "muhayyile"])
        #expect(halLink?.wordIDs == ["hâl", "ahval"])
    }

    @Test("tr adımları gruplanmaz")
    func excludesTurkishSteps() {
        // İki kelime yalnızca tr biçiminde (eş seslilik) kesişiyor; ortak
        // köken adımı yok. Hiçbir link üretilmemeli.
        let yuz1 = word(id: "yüz-sayı", chain: [
            ChainStep(language: "tr", form: "yüz", meaning: "sayı", period: nil, reconstructed: false)
        ])
        let yuz2 = word(id: "yüz-organ", chain: [
            ChainStep(language: "tr", form: "yüz", meaning: "çehre", period: nil, reconstructed: false)
        ])
        #expect(RootNetwork.links(in: catalog([yuz1, yuz2])).isEmpty)
    }

    @Test("Tek üyeli küme dışarıda kalır")
    func excludesSingleMemberClusters() {
        let tek = word(id: "tek", chain: [
            ChainStep(language: "ar", form: "waḥīd", meaning: "bir", period: nil, reconstructed: false)
        ])
        #expect(RootNetwork.links(in: catalog([tek])).isEmpty)
    }

    @Test("Yeniden kurulmuş biçim işareti kırpılır: *bhrater ≡ bhrater")
    func stripsReconstructionMarker() {
        let kardes = word(id: "kardeş", chain: [
            ChainStep(language: "ine", form: "*bhrater", meaning: "kardeş", period: nil, reconstructed: true)
        ])
        let brother = word(id: "birader", chain: [
            ChainStep(language: "ine", form: "bhrater", meaning: "kardeş", period: nil, reconstructed: false)
        ])
        let links = RootNetwork.links(in: catalog([kardes, brother]))
        #expect(links.count == 1)
        #expect(links.first?.form == "bhrater")
        #expect(links.first?.wordIDs == ["kardeş", "birader"])
    }

    // MARK: - Yardımcılar

    private func word(id: String, chain: [ChainStep]) -> Word {
        Word(id: id, word: id, partOfSpeech: "isim", formationType: .borrowed,
             donorLanguage: chain.first?.language, ultimateOrigin: chain.first?.language,
             chain: chain, shortMeaning: "Kısa anlam.", currentMeaning: "Güncel anlam.",
             story: "Hikâye.", firstAttestation: nil, relatives: [], alternatives: nil,
             funFact: nil, sources: [Source(name: "Nişanyan Sözlük", ref: nil, url: nil)],
             confidence: .high, reviewed: true)
    }

    private func catalog(_ words: [Word]) -> WordCatalog {
        WordCatalog(schemaVersion: 1, contentVersion: 1,
                    schedule: Schedule(start: "2026-10-01", ids: words.map(\.id)),
                    languages: [:], words: words)
    }
}
