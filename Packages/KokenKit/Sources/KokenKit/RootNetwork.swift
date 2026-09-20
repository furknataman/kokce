import Foundation

/// Aynı kökten (Arapça/Farsça/Yunanca vb. dildeki tek bir biçimden) geçen
/// kelimeler arasındaki bağ. "Yolları kesişenler" özelliğinin modelidir.
public struct RootLink: Sendable, Equatable, Hashable, Identifiable {
    /// Kökün dili (`chain[].language`), örn. `"ar"`.
    public let language: String
    /// Kökün katalogdaki biçimi (`chain[].form`); normalize EDİLMEZ, yalnızca
    /// baştaki `*` ve baş/son boşluk kırpılır.
    public let form: String
    /// Bu kökte kesişen kelimelerin kimlikleri, katalog sırasında; en az 2.
    public let wordIDs: [String]

    public var id: String { "\(language)#\(form)" }

    public init(language: String, form: String, wordIDs: [String]) {
        self.language = language
        self.form = form
        self.wordIDs = wordIDs
    }
}

/// Kelimelerin köken zincirlerini tarayıp aynı kökte kesişenleri gruplar.
///
/// Eşleşme **harf harftir**; aksan katlaması (ör. `.diacriticInsensitive`
/// karşılaştırma ya da NFD açıp birleştirici işaretleri eleme) BİLEREK
/// yapılmaz. Katalogdaki Arapça harf çevirisinde aksan tek başına ayrım
/// taşır: `ḫāla` (خ, "hayal") ile `ḥāla` (ح, "durum/hâl") farklı köklerdir.
/// Aksan katlanırsa bu ikisi tek kümeye düşer ve "hayal ile muhal/hâl aynı
/// kökten" gibi dilbilimsel olarak yanlış, UYDURMA bir iddia yayımlanmış
/// olur. Bu yüzden yalnızca yeniden kurulmuş biçim işareti (`*`) ve baş/son
/// boşluk kırpılır; başka hiçbir normalizasyon uygulanmaz.
public enum RootNetwork {

    private struct Key: Hashable {
        let language: String
        let form: String
    }

    /// Katalogdaki tüm kelimeleri tarar, `chain`'de `language == "tr"` olan
    /// adımları (eş seslilik taşır, akrabalık değil) hariç tutup kalanları
    /// (dil, biçim) çiftine göre gruplar. Tek üyeli kümeler (kesişme yok)
    /// dışarıda bırakılır. Asgari uzunluk filtresi yoktur.
    public static func links(in catalog: WordCatalog) -> [RootLink] {
        var order: [Key] = []
        var wordIDsByKey: [Key: [String]] = [:]

        for word in catalog.words {
            // Aynı kelimenin zincirinde aynı kök iki kez geçse bile
            // `wordIDs`'e bir kez girer.
            var seenKeysForWord: Set<Key> = []
            for step in word.chain where step.language != "tr" {
                let key = Key(language: step.language, form: normalized(step.form))
                guard seenKeysForWord.insert(key).inserted else { continue }
                if wordIDsByKey[key] == nil {
                    order.append(key)
                    wordIDsByKey[key] = []
                }
                wordIDsByKey[key]?.append(word.id)
            }
        }

        return order.compactMap { key in
            guard let ids = wordIDsByKey[key], ids.count >= 2 else { return nil }
            return RootLink(language: key.language, form: key.form, wordIDs: ids)
        }
    }

    /// Yeniden kurulmuş biçim işaretini (`*`) ve baş/son boşluğu kırpar.
    /// Aksan veya harf katlaması YAPILMAZ (yukarıdaki gerekçeye bakınız).
    private static func normalized(_ form: String) -> String {
        var trimmed = form.trimmingCharacters(in: .whitespaces)
        if trimmed.hasPrefix("*") {
            trimmed.removeFirst()
        }
        return trimmed
    }
}
