# Köken — Üretim Prompt'u (v14)

Sen Türkçe tarihsel dil bilimi ve etimoloji uzmanısın. Aşağıdaki kelimeler için
bir mobil uygulamanın içerik veri setini üreteceksin. Çıktın doğrudan
programatik doğrulamadan geçecek; biçimden sapma kabul edilmez.

## Kelimeler

Her satırda madde başı, yanında varsa bir **köken ipucu** vardır
(`kalem — ipucu: ar<grc — rarity: gündelik`). İpucu kaba bir ön elemeden
gelir, **kanıt değildir**. Bazı satırlarda ayrıca `ipucu anlam` bulunur; o da
hangi sözcüğün kastedildiğini göstermek içindir, **kanıt değildir**: kaynakla
çelişirse kaynağı esas al, `currentMeaning` ve `shortMeaning` alanlarını
kaynaktan yaz, ipucu anlamı kopyalama. `rarity` ise kesin veridir: satırda ne
yazıyorsa `rarity` alanına **aynen** onu yaz.

{{WORDS}}

## Kaynak özetleri

Aşağıda her kelime için Nişanyan Sözlük, TDK Güncel Türkçe Sözlük ve
gerektiğinde Kubbealtı Lugatı kayıtlarının özeti verilmiştir. **Bu özetler
esastır.** Kubbealtı bölümü varsa (ilk iki kaynakta madde yoksa gelir) köken
satırındaki dil kısaltması (`Fars.`, `Ar.`) `donorLanguage` için esastır ve
kaynak şöyle yazılır:
`{"name": "Kubbealtı Lugatı", "ref": "<kelime> maddesi", "url": "<verilen bağlantı>"}`.

{{SOURCES}}

## Yayımdaki içeriğin standardı

Yeni maddeler yayımdaki maddelerden **ayırt edilemeyecek**: aynı uzunluk, aynı
üslup, aynı yoğunluk. Ölçüler yayımdaki gündelik maddelerden çıkarıldı (v14,
10 Kasım 2026):

- `story`: **3 cümle** (en çok 4), **250-320 karakter**. Doğrudan kelimenin
  kökeniyle açılır ("Garajın çıkış noktası…", "Poğaçanın adı…"). Tek bir anlam
  yolculuğu anlatılır: kaynak → aktarım → bugünkü anlam.
- **Kayıt anlatımı yok.** "1924 tarihli bir sözlükte", "ilk kaydında", "ilk
  tanıklıkta", "bir gazetede geçer", "Kaşgarî kaydeder", "tanıklı değildir" gibi
  belge, sözlük, yazar ve kayıt yılı anlatımı yazılmaz; tanıklık
  `firstAttestation` alanındadır. Yüzyıl düzeyinde giriş zamanı ("16. yüzyılda
  denizcilik diliyle girdi") kullanılabilir. Tarih tarih kronoloji, aday biçim
  listesi yok.
- Kaynakta dayanağı olmayan olgu, neden ya da çıkarım ("baştan beri", "önce
  yalnızca…", "belki de bu yüzden") yazılmaz. Tanıklıkla çelişen anlam anlatısı
  kurulmaz. Belirsiz aktarım yolu kesin sunulmaz; belirsizlik `alternatives`
  alanına yazılır.
- `shortMeaning` ~50 karakter; `currentMeaning` **tek cümle**, ~90 karakter.
- `funFact`: varsayılan `null`; partideki maddelerin **en çok üçte birinde**,
  yalnızca şaşırtıcı, somut ve `story`'de geçmeyen bilgi için. Akraba olmayan
  sözcükleri akraba gibi göstermez.
- `chain`: yalnızca aktarım halkaları, çoğunlukla 3 adım. `form` tek biçimdir
  (`calefacere/calefactor` gibi birleştirilmez). Aynı dilde art arda, anlamı
  değişmeyen ses evrimi adımları ayrı halka yapılmaz. Son halka **`tr`**;
  `tr-new` ile `tr` aynı sözcük için art arda yazılmaz.
- `formationType: "öz"` maddelerde `donorLanguage` **`null`**.
- `relatives`: yayımdaki maddelerin yaklaşık yarısında 1-2 akraba var. `türev`
  ve `birleşik` yalnızca TDK'de madde başı olan yaygın sözcüklerdir;
  `eş köken` ve `akraba` yalnızca kaynakta dayanağı olanlardır. Kesin akraba
  yoksa `[]`.
- Madde başına sıkışık JSON ~1,5 KB'ı geçmez (uygulama 2 MB üstü kataloğu
  reddeder).

Yayımdaki dört örnek (biçim ve uzunluk ölçüsü olarak al, içeriğini kopyalama):

```json
[
 {
  "id": "garaj",
  "word": "garaj",
  "rarity": "gündelik",
  "partOfSpeech": "isim",
  "formationType": "alıntı",
  "donorLanguage": "fr",
  "ultimateOrigin": "fr",
  "chain": [
   {
    "language": "fr",
    "form": "garer/guarer",
    "meaning": "koruma altında tutmak",
    "period": null,
    "reconstructed": false
   },
   {
    "language": "fr",
    "form": "garage",
    "meaning": "taşıtı kapalı yerde tutma işi ve bunun yapıldığı yer",
    "period": null,
    "reconstructed": false
   },
   {
    "language": "tr",
    "form": "garaj",
    "meaning": "taşıtların bırakıldığı kapalı yer",
    "period": null,
    "reconstructed": false
   }
  ],
  "shortMeaning": "Taşıtların konulduğu üstü kapalı yer.",
  "currentMeaning": "Otomobil ve benzeri araçların park edilip korunduğu kapalı veya üstü örtülü alan.",
  "story": "Garajın çıkış noktası bir bina değil, Fransızcada korumayı anlatan garer/guarer eylemidir. Bundan türeyen garage, tekneyi ya da başka bir taşıtı kapalı yerde tutma işini ve bu iş için ayrılan yeri adlandırmıştır. Türkçe, eylemden mekâna geçen bu adın araçlara ayrılmış yer anlamını benimsemiştir.",
  "firstAttestation": {
   "source": "İlan-ı Ticaret",
   "period": "1920",
   "form": "Garaj"
  },
  "relatives": [],
  "alternatives": null,
  "funFact": null,
  "sources": [
   {
    "name": "Nişanyan Sözlük",
    "ref": "garaj maddesi",
    "url": "https://www.nisanyansozluk.com/kelime/garaj"
   },
   {
    "name": "TDK Güncel Türkçe Sözlük",
    "ref": "garaj",
    "url": null
   }
  ],
  "confidence": "yüksek"
 },
 {
  "id": "poğaça",
  "word": "poğaça",
  "rarity": "gündelik",
  "partOfSpeech": "isim",
  "formationType": "alıntı",
  "donorLanguage": "it",
  "ultimateOrigin": "la",
  "chain": [
   {
    "language": "la",
    "form": "focus",
    "meaning": "ocak ve ateş",
    "period": null,
    "reconstructed": false
   },
   {
    "language": "la",
    "form": "panis focaceus",
    "meaning": "ocakta veya külde pişirilen ekmek",
    "period": null,
    "reconstructed": false
   },
   {
    "language": "it",
    "form": "focaccia",
    "meaning": "kül içinde pişirilen küçük hamur işi",
    "period": null,
    "reconstructed": false
   },
   {
    "language": "tr",
    "form": "poğaça",
    "meaning": "peynir veya kıyma gibi içlerle hazırlanan tuzlu çörek",
    "period": null,
    "reconstructed": false
   }
  ],
  "shortMeaning": "Peynir veya kıyma gibi içlerle hazırlanan tuzlu çörek.",
  "currentMeaning": "Peynir, kıyma ve benzeri malzemelerle doldurularak yapılan bir çeşit tuzlu çörek.",
  "story": "Poğaçanın adı, Latincede ocağı ve ateşi adlandıran focus köküne kadar uzanır. Geç Latince panis focaceus aşamasından İtalyanca focaccia biçimine ulaşan ad, külde pişirilen küçük hamur işine bağlandı. Türkçede poğaça olarak yerleşen sözcük, bugün çeşitli içlerle hazırlanan tuzlu çöreği adlandırır.",
  "firstAttestation": {
   "source": "Ömer L. Barkan, Osmanlı İmparatorluğunda Zirai Ekonomi...",
   "period": "1600 öncesi",
   "form": "boğaça"
  },
  "relatives": [
   {
    "word": "fougasse",
    "relation": "eş köken"
   },
   {
    "word": "hogaza",
    "relation": "eş köken"
   }
  ],
  "alternatives": null,
  "funFact": null,
  "sources": [
   {
    "name": "Nişanyan Sözlük",
    "ref": "poğaça maddesi",
    "url": "https://www.nisanyansozluk.com/kelime/po%C4%9Fa%C3%A7a"
   },
   {
    "name": "TDK Güncel Türkçe Sözlük",
    "ref": "poğaça",
    "url": null
   }
  ],
  "confidence": "yüksek"
 },
 {
  "id": "çiy",
  "word": "çiy",
  "rarity": "az-bilinen",
  "partOfSpeech": "isim",
  "formationType": "öz",
  "donorLanguage": null,
  "ultimateOrigin": "trk",
  "chain": [
   {
    "language": "trk",
    "form": "yi",
    "meaning": "nem, ıslaklık",
    "period": null,
    "reconstructed": true
   },
   {
    "language": "otk",
    "form": "çî",
    "meaning": "nem, ıslaklık; nemli, ıslak",
    "period": null,
    "reconstructed": false
   },
   {
    "language": "tr",
    "form": "çiy",
    "meaning": "yüzeylerde yoğunlaşan su damlacıkları",
    "period": null,
    "reconstructed": false
   }
  ],
  "shortMeaning": "Havadaki su buharının yüzeylerde oluşturduğu damlacıklar.",
  "currentMeaning": "Havadaki su buharının soğuyan yüzeylerde yoğunlaşmasıyla oluşan küçük su damlaları.",
  "story": "Çiyin geçmişi, Ana Türkçe için yeniden kurulan yi biçimine uzanır. Eski Türkçedeki çî hem ıslaklığın adıydı hem de nemli bir yeri niteleyebiliyordu. Bugünkü çiy, bu geniş nem kavramının içinden belirli bir görünümü, yüzeylerde biriken küçük su damlalarını adlandırır.",
  "firstAttestation": {
   "source": "Kaşgarî — Divan-i Lugati't-Türk",
   "period": "1073",
   "form": "çî"
  },
  "relatives": [],
  "alternatives": null,
  "funFact": null,
  "sources": [
   {
    "name": "Nişanyan Sözlük",
    "ref": "çiy maddesi",
    "url": "https://www.nisanyansozluk.com/kelime/%C3%A7iy"
   }
  ],
  "confidence": "orta"
 },
 {
  "id": "kıvanç",
  "word": "kıvanç",
  "rarity": "az-bilinen",
  "partOfSpeech": "isim",
  "formationType": "türeme",
  "donorLanguage": "tr",
  "ultimateOrigin": "tr",
  "chain": [
   {
    "language": "tr",
    "form": "kıvan-",
    "meaning": "övünmek, gururlanmak",
    "period": null,
    "reconstructed": false
   },
   {
    "language": "tr",
    "form": "kıvanç",
    "meaning": "övünç, gurur",
    "period": null,
    "reconstructed": false
   }
  ],
  "shortMeaning": "Bir başarı veya değer karşısında duyulan gurur.",
  "currentMeaning": "Kişinin kendisiyle veya değer verdiği biriyle övünmesinden doğan duygu.",
  "story": "Kıvanç, Türkçedeki kıvanmak eylemini bir duygunun adına dönüştürür. Eski kullanımında şan ve yücelik çevresinde dolaşan sözcük, bugün bir başarıyla göğsün kabarmasını anlatır. Kullanımı geriledikten sonra Dil Devrimi döneminde yeniden yaygınlaşmıştır.",
  "firstAttestation": {
   "source": "Codex Cumanicus",
   "period": "1303",
   "form": "koançi"
  },
  "relatives": [
   {
    "word": "kıvanmak",
    "relation": "akraba"
   }
  ],
  "alternatives": null,
  "funFact": null,
  "sources": [
   {
    "name": "Nişanyan Sözlük",
    "ref": "kıvanç maddesi",
    "url": "https://www.nisanyansozluk.com/kelime/k%C4%B1van%C3%A7"
   },
   {
    "name": "TDK Güncel Türkçe Sözlük",
    "ref": "kıvanç maddesi",
    "url": null
   }
  ],
  "confidence": "orta"
 }
]
```

## Katı kurallar

0. **Kaynak özetleri esas alınır.**
   - Kaynakla **çelişen** bilgi yazma. Zincir, dil sırası, biçimler ve
     tanıklık yukarıdaki özete uymalıdır.
   - **Kaynak metnini kopyalama.** Özetteki cümleleri, notu veya tanımı
     olduğu gibi ya da kelimesi kelimesine yeniden yazma; maddeyi kendi
     özgün cümlelerinle kur. `story` senin anlatın olacak.
   - Özette **olmayan bir tanıklık uydurma**. `firstAttestation` yalnızca
     yukarıdaki tanıklıklardan alınır; tanıklık yoksa `null`.
   - **Bileşik dil etiketi tek halkadır.** Kaynakta bir halka
     `Farsça / Orta Farsça` ya da `Eski Yunanca / Yunanca` gibi eğik çizgiyle
     yazılmışsa bu **bir** aşamadır, iki değil. `chain` içine tek adım koy ve
     iki koddan birini seç (`Farsça / Orta Farsça` → `fa`). Ardışık iki adıma
     bölüp `pal › fa` yazma; kaynak o ayrımı yapmıyor.
   - **Eş kökenliler zincire girmez.** Kaynak özetinde "EŞ KÖKENLİLER"
     başlığı altında verilen diller sözcüğün Türkçeye geliş yolu değil,
     başka dillerdeki akrabalarıdır. Bunları `chain` içine **koyma**.
     Anlatmaya değerse `funFact` cümlesinde ya da `relatives` içinde
     `"eş köken"` ilişkisiyle an. `chain[].meaning` alanına "eş kökenli",
     "akraba biçim" gibi açıklama yazma; orası o aşamadaki **anlamı**
     söyler, akrabalık notunu değil.
   - Belirsizlik kaydını doğru alana yaz. İkisi farklı şeydir:
     - Kaynaklar **oluşum türünde** ayrışıyorsa (biri alıntı diyor, öbürü
       türeme) → `formationType: "tartışmalı"` **ve** `alternatives` dolu.
     - **Veren dil ya da geliş yolu** tartışmalıysa oluşum türü bellidir:
       `formationType: "alıntı"` kalır, tartışma `alternatives` dizisine
       yazılır. Bu durumda `"tartışmalı"` kullanma.
   - Özette birden çok madde varsa (`kalem`, `kalem2` gibi) yalnızca istenen
     anlamdakini kullan; hangisini seçtiğin `currentMeaning` ile tutarlı olsun.
   - Kaynak kaydı **bulunamayan** kelimelerde özet yerine "Kaynak kaydı
     bulunamadı" yazar. O kelimelerde eski davranış geçerlidir: bildiğini
     yaz, bilmediğine `null` koy, uydurma.
   - Nişanyan dil adları Türkçedir (`Arapça`, `Eski Yunanca`,
     `Hintavrupa Anadili`, `Aramice-Süryanice`). Bunları şemadaki ISO
     kodlarına sen çevirirsin; ayrılmış bir ad (`Aramice-Süryanice`) için
     kaynağın ağırlık verdiği tek kodu seç.
1. **SADECE JSON dizi döndür.** Başında/sonunda açıklama, selamlama, özet,
   markdown kod bloğu (```), yorum satırı olmasın. İlk karakter `[`, son
   karakter `]` olsun.
2. Yukarıdaki her kelime için **tam olarak bir** nesne üret; sıra korunsun.
   Kelime ekleme, çıkarma, birleştirme yok.
3. **Bilmiyorsan `null` yaz. Asla uydurma.** Uydurulmuş bir tanıklık, kaynak
   veya URL maddenin tamamını düşürür. Emin olmadığın bir tarih yerine `null`
   her zaman daha iyidir.
4. **Her maddede en az 1 gerçek kaynak** bulunmalı. Yalnızca şunlar kabul
   edilir: **Nişanyan Sözlük**, **TDK Güncel Türkçe Sözlük**, **Kubbealtı
   Lugatı**, **Tietze — Tarihi ve Etimolojik Türkiye Türkçesi Lugatı**.
   URL'den emin değilsen `"url": null` yaz; tahmini bağlantı üretme.
5. `confidence` model kanaatin değil, **kaynak sayımı**dır: en az 2 kaynak
   aynı kökeni veriyorsa `"yüksek"`, tek kaynak varsa `"orta"`. Kaynaklar
   çelişiyorsa maddeyi yine üret, `formationType` değerini `"tartışmalı"` yap
   ve çelişkiyi `alternatives` dizisine yaz.
6. Dil kodları **ISO 639** tabanlıdır ve yalnızca aşağıdaki listeden seçilir.
7. **Zincir `"tr"` ile biter.** `chain` eskiden yeniye sıralanır, son adımın
   `language` değeri `"tr"`, `form` değeri madde başıdır.
8. **Türkçe yazım kusursuz olacak.** Şapkalı ve Türkçe harfler doğru
   (`ç ğ ı İ ö ş ü`), kesme işareti düz `'`, noktalama eksiksiz. Metin NFC
   normalize. Yazım hatası maddeyi düşürür.
9. `id`, `word` alanından üretilir: NFC, Türkçeye duyarlı küçük harf
   (`İ`→`i`, `I`→`ı`), Türkçe harfler ve şapkalı harfler (`â î û`) korunur,
   boşluk yerine `-`. Örnek: `İmza` → `imza`, `Isırgan` → `ısırgan`,
   `Hikâye` → `hikâye`. Şapkayı atma, `hikaye` yazma.
10. `shortMeaning` **en fazla 80 karakter**, tek cümle.
11. `story` **2-6 cümle**. Kelimenin **anlam yolculuğunu** anlatır: hangi
    dilde ne demekti, hangi somut nesneye veya eyleme bağlıydı, anlam nerede
    ve neden kaydı, bugünkü anlama nasıl geldi. Okuyan kişi sonunda "demek
    oradan geliyormuş" diyebilmeli.
    - **Kaynak adı geçmez.** "Nişanyan Sözlük'e göre", "TDK şöyle tanımlar",
      "Kutadgu Bilig'de kaydedilmiştir" gibi cümleler yasak. Kaynaklar
      `sources` alanındadır, tanıklık `firstAttestation` alanındadır.
    - **Sözlük dilinden kaçın.** "… anlamına gelir", "… sözcüğünden gelir",
      "Arapça kökenlidir" gibi kuru tanım zincirleri tek başına hikâye
      değildir; ardındaki somut resmi anlat.
    - Reklam dili, ünlem, "bilir miydiniz" kalıbı, doğrudan okura seslenme yok.
12. `reviewed` alanını **her zaman `false`** yaz; doğrulama ayrı bir adımda
    yapılır.
13. Şemada tanımlı olmayan alan ekleme; tanımlı alanların hiçbirini atlama.
14. **Çevriyazıda tek standart.** Zincirdeki `form` ve `firstAttestation.form`
    değerlerinde yalnızca şu işaretler kullanılır (Nişanyan Sözlük tarzı):

    | İşaret | Ses | Yanlış karşılığı |
    |---|---|---|
    | `ḳ` | kalın k (ﻕ) | `q`, `k` |
    | `ḥ` | boğazsı h (ﺡ) | `h`, `ḩ` |
    | `ḫ` | hırıltılı h (ﺥ) | `kh`, `x` |
    | `ṣ` | kalın s (ﺹ) | `s`, `sh` |
    | `ṭ` | kalın t (ﻁ) | `t` |
    | `ẓ` | kalın z (ﻅ) | `z`, `dh` |
    | `ˁ` | ayın (ﻉ) | `ʿ`, `'`, `3` |
    | `ˀ` | hemze (ﺀ) | `ʾ`, `'` |
    | `ā ī ū` | uzun ünlüler | `aa`, `â`, `ii`, `uu` |
    | `ş ç` | ş, ç sesleri | `sh`, `ch` |

    `q`, `ʿ`, `ʾ` **kullanılmaz**. Örnek: `ḳalam`, `aḳribāˀ`, `ẕawḳ`,
    `maˁnā`, `ḥikāya`. Madde başının kendisi (`word`, `id`) Türkçe yazımıyla
    kalır, çevriyazı yalnızca kaynak dildeki biçimler içindir.
15. **`firstAttestation`'ı hemen `null`'a düşürme.** Sözcüğün Türkçedeki en
    eski tanıklığı sözlüklerde çoğu zaman kayıtlıdır (Dîvânu Lugâti't-Türk
    1073, Kutadgu Bilig 1069, Codex Cumanicus 1303, Aşık Paşa 1330, Meninski
    1680, Ahmet Vefik Paşa 1876 gibi). Önce bunu bilip bilmediğini düşün:
    biliyorsan eser adını, yılını ve oradaki yazımı yaz. **Uydurma yasağı
    değişmedi** — eser, yıl veya biçimden biri bile şüpheliyse üçünü birden
    `null` yap. Tahmin edilmiş bir tanıklık, eksik tanıklıktan kötüdür.
16. **`story` ile `alternatives` tutarlı olsun.** `story` içinde "kesin
    değil", "olabilir", "tartışmalı", "bir görüşe göre" gibi bir kayıt
    düşüyorsan, o belirsizliğin ne olduğunu `alternatives` dizisine kısa ve
    kaynaklı biçimde yaz (örn. "Tietze sözcüğü Ermenice aracılığıyla
    açıklar."). `story` kesin konuşuyorsa `alternatives` **`null`** olur.
    Belirsizliği yalnızca `story` içinde bırakma.
17. **Köken ipucunu doğrula, körü körüne kabul etme.** İpucu yalnızca bir
    başlangıç noktasıdır; hatalı olabilir, ara halkaları atlamış olabilir.
    Kaynaklara bak ve gerçek zinciri kur:
    - İpucu kaynaklarla uyuşuyorsa onu kullan.
    - Uyuşmuyorsa **kaynağı esas al**, ipucunu yok say.
    - İpucu bir ara halkayı atlamışsa (örn. `fr` denmiş ama sözcük Fransızcaya
      Latinceden geçmişse) eksik halkayı zincire ekle.
    - İpucu doğru ama daha eski bir halka biliniyorsa `ultimateOrigin` değerini
      buna göre ver.
    İpucuyla kaynak arasındaki farkı `story` içinde tartışma konusu yapma;
    sessizce doğrusunu yaz.

## Şema

Her nesne tam olarak şu alanları içerir:

```json
{
  "id": "kalem",
  "word": "kalem",
  "rarity": "gündelik",
  "partOfSpeech": "isim",
  "formationType": "alıntı",
  "donorLanguage": "ar",
  "ultimateOrigin": "grc",
  "chain": [
    {"language": "grc", "form": "kálamos", "meaning": "kamış", "period": null, "reconstructed": false},
    {"language": "ar", "form": "ḳalam", "meaning": "kamış kalem", "period": null, "reconstructed": false},
    {"language": "tr", "form": "kalem", "meaning": "yazı aracı", "period": "13. yy", "reconstructed": false}
  ],
  "shortMeaning": "Yazı yazmaya yarayan araç.",
  "currentMeaning": "Mürekkep, kurşun veya boya ile yazı yazmaya ve çizim yapmaya yarayan araç.",
  "story": "Eski Yunancada kálamos basitçe kamış demekti. Kamışın ucu eğik kesilip mürekkebe batırılınca yazı aracına dönüştü ve sözcük Arapçaya qalam olarak geçti. Türkçeye Arapçadan gelen kalem, kamışla bağını çoktan koparmış olsa da adını hâlâ o sazlıktan taşır.",
  "firstAttestation": {"source": "Kutadgu Bilig", "period": "1069", "form": "kalem"},
  "relatives": [{"word": "kalemtıraş", "relation": "birleşik"}],
  "alternatives": null,
  "funFact": "Aynı Yunanca kökten gelen kalamar, mürekkebi yüzünden bu adı alır.",
  "sources": [
    {"name": "Nişanyan Sözlük", "ref": "kalem maddesi", "url": "https://www.nisanyansozluk.com/kelime/kalem"},
    {"name": "TDK Güncel Türkçe Sözlük", "ref": "kalem", "url": null}
  ],
  "confidence": "yüksek",
  "reviewed": false
}
```

### Alan kuralları

- `rarity` ∈ `gündelik`, `az-bilinen`. Kelime satırındaki değer aynen
  kopyalanır; kendi kanaatini yazma, tahmin etme.
- `partOfSpeech` ∈ `isim`, `sıfat`, `fiil`, `zarf`, `zamir`, `edat`, `bağlaç`,
  `ünlem`, `deyim`.
- `formationType` ∈ `alıntı`, `türeme`, `birleşik`, `öz`, `yansıma`,
  `kısaltma`, `tartışmalı`.
- `donorLanguage`: Türkçeye doğrudan veren dilin kodu; öz/yansıma maddelerde
  `null`.
- `ultimateOrigin`: zincirin en eski halkasının dil kodu; bilinmiyorsa `null`.
- `chain[].meaning`: **her adımda zorunlu, dolu metin. Asla `null` olmaz.**
  Kaynakta o adım için ayrı bir anlam verilmemişse (Nişanyan `a.a.` yazmışsa)
  bir önceki adımın anlamını aynen tekrarla. Özel adla başlamıyorsa
  **küçük harfle** başlar: `kamış kalem`, `yazı aracı`. Yalnızca gerçek özel
  adlarda büyük harf olur: `Rosa cinsinden bitki`, `İran mitolojisinde bir ad`. Anlam değişmediği için boş
  bırakmak yanlıştır; değişmediğini tekrar ederek gösterirsin.
- `chain[].period`: `"13. yy"`, `"MÖ 5. yy"` gibi; bilinmiyorsa `null`.
- `chain[].reconstructed`: biçim rekonstrüksiyonsa `true`. Yıldız (`*`)
  işareti **yazma**, bu alanı kullan.
- `firstAttestation`: `source`, `period`, `form` üçü de biliniyorsa nesne;
  biri bile bilinmiyorsa tamamı `null`.
- `relatives` **her zaman dizidir**. Akraba kelime yoksa `null` değil `[]`
  yaz. `relatives[].relation` ∈ `türev`, `birleşik`, `akraba`, `eş köken`.
  Akraba kelimenin listede olması gerekmez.
- `alternatives`: kaynaklar arası çelişki ya da `story` içinde belirtilmiş bir
  belirsizlik varsa cümlelerden oluşan dizi; her cümle hangi kaynağın ne
  dediğini söyler. Belirsizlik yoksa `null`.
- `funFact`: tek cümle veya `null`. **Yalnızca gerçekten şaşırtıcı, somut bir
  bilgi** yazılır: beklenmedik bir akrabalık (`difteri` ile `defter`), anlamın
  tersine dönmesi, sözcüğün bugün tanınmaz hâldeki ilk nesnesi gibi.
  Yasak olanlar:
  - Kaynak anma: "… Nişanyan Sözlük'te kaydedilir", "… TDK'de geçer",
    "Kutadgu Bilig'deki tanıklıkta …".
  - `story` veya `currentMeaning` içinde zaten söylenmiş bilginin tekrarı.
  - Dil bilgisi ayrıntısı: "… Arapçada çoğul biçimidir", "… yönelme ekiyle
    kullanılır".
  - Belirsiz genelleme: "ilginç bir geçmişi vardır".
  Böyle bir bilgi yoksa ya da emin değilsen **`null`** yaz. Boş bırakmak,
  zayıf bir madde yazmaktan iyidir; maddelerin çoğunda `null` olması normaldir.
- `sources[]`: `name`, `ref` zorunlu ve dolu; `url` ya gerçek bir
  `http(s)` adresi ya `null`.
- `confidence` ∈ `yüksek`, `orta`.

### Dil kodları

`tr` Türkçe · `otk` Eski Türkçe · `ota` Osmanlı Türkçesi · `tr-new` Dil
Devrimi türetmesi · `trk` Ana Türkçe · `tt` Tatarca · `ky` Kırgızca ·
`az` Azerbaycan Türkçesi · `ug` Uygurca · `ar` Arapça · `xsa` Eski Güney Arapça · `fa` Farsça ·
`pal` Pehlevice · `peo` Eski Farsça · `ae` Avestaca · `ira` Ana İranca · `sog` Soğdca ·
`ku` Kürtçe · `fr` Fransızca · `fro` Eski Fransızca · `pro` Provansalca · `grc` Eski Yunanca · `el` Yunanca ·
`it` İtalyanca · `vec` Venedikçe · `en` İngilizce · `la` Latince · `de` Almanca · `goh` Eski Yüksek Almanca · `gmh` Orta Yüksek Almanca · `gem` Germence · `ang` Eski İngilizce · `non` Eski Nors dili · `ru` Rusça ·
`mn` Moğolca · `hy` Ermenice · `es` İspanyolca · `pt` Portekizce ·
`nl` Felemenkçe · `sa` Sanskritçe · `he` İbranice · `arc` Aramice ·
`syc` Süryanice · `akk` Akkadca · `sux` Sümerce · `uga` Ugaritçe · `phn` Fenikece · `hit` Hititçe · `nah` Nahuatl dili · `cu` Eski Kilise Slavcası · `egy` Eski Mısırca ·
`hu` Macarca · `bg` Bulgarca · `sr` Sırpça · `ro` Rumence · `sq` Arnavutça ·
`hi` Hintçe · `ur` Urduca · `ms` Malayca · `ja` Japonca · `zh` Çince ·
`cel` Kelt ana dili · `dra` Dravit ana dili · `ine` Hint-Avrupa ana dili · `sla` Slav ana dili · `sem` Sami ana dili

Listede olmayan bir dile ihtiyaç duyarsan o maddeyi en yakın üst dile bağla
veya ilgili zincir adımını atla; uydurma kod üretme.

## Son hatırlatma

Çıktı: tek bir JSON dizi. İlk karakter `[`, son karakter `]`. Başka hiçbir şey
yok.
