# CLAUDE.md

Kökçe — Kelimelerin hikâyesi. Türkçe etimoloji rehberi (iOS). Bu dosya, depoda çalışan Claude Code
oturumları için konvansiyonları tanımlar. Plan: `~/.claude/plans/yeni-bir-proje-yapman-wobbly-minsky.md`.

## Komutlar

```bash
xcodegen generate          # Kaynak dosya ekleyince/silince/yeniden adlandırınca HER ZAMAN. .xcodeproj üretilir, elle düzenlenmez.
xcodebuild build -scheme Koken -destination 'id=<simülatör UDID>' CODE_SIGNING_ALLOWED=NO -quiet
cd Packages/KokenKit && swift test          # alan mantığı testleri, macOS host'ta çalışır
python3 scripts/validate_words.py           # içerik doğrulaması
```

Zincir: Xcode 27.0 (iOS 27 SDK), Swift 6.4, XcodeGen 2.44. Simülatör artık Xcode içindeki Device Hub'dır;
`simctl` ekrana dokunamaz, görsel doğrulama `Tests/AdaptiveLayoutTests.swift` anlık görüntüsüyle yapılır. Simülatör adı için
`xcrun simctl list devices available`; ada göre `-destination` çözülmüyor, **UDID kullan**
(20 Eylül 2026: iPhone 16 Pro Max, 17 Pro Max, 18 Pro, 18 Pro Max).

Kullanıcıya görünen ad **Kökçe**'dir; klasör, şema ve hedef adları (`Koken`,
`KokenKit`, `KokenWidget`) ile Swift modül adları değişmeden kalır.

## Mimari

Yalnızca yerli yığın, **üçüncü parti bağımlılık yok**: SwiftUI + WidgetKit +
String Catalogs + App Intents. iOS 18+, iPhone (dikey + yatay), iPad ve iPhone Duo. Hesap yok, sunucu yok; içerik yerelden okunur.

- **`project.yml` tek doğruluk kaynağıdır** (XcodeGen). `.xcodeproj`/`.pbxproj`
  elle düzenlenmez.
- **Klasörler:** `App/` (`Navigation/`, `DesignSystem/`, `Features/<Sekme>/`) ·
  `Packages/KokenKit/` (modeller, `WordRepository`, `WordOfDay`, arama —
  uygulama **ve** widget'a bağlanır) · `Widget/` · `Resources/`
  (`Assets.xcassets`, `Localizable.xcstrings`, `Content/words.json`) ·
  `scripts/` (içerik hattı).
- **Uygulama ve widget App Group paylaşır** (`group.com.solvy.kokce`): önbellek
  dosyası ve favoriler. Uygulama tek yazıcıdır, widget yalnızca okur.
- **Yerel paketler:** `Packages/KokenKit` ve `../SolvyKit` (`SharedKit`,
  `ReviewKit`). KokenKit'in SolvyKit'e bağımlılığı **yoktur**; böylece
  `swift test` host'ta yalıtık çalışır.

## Veri

- Gömülü katalog: `Resources/Content/words.json`, her iki hedefin bundle'ında.
- Okuma önceliği: geçerli önbellek **ve** `contentVersion > bundle.contentVersion`
  → önbellek; aksi hâlde bundle. Bozuk önbellek silinir.
- Depo: https://github.com/furknataman/kokce — uzak katalog adresi
  `WordRepository.remoteURL` sabitindedir, tek yerde durur.
- Uzaktan güncelleme: günde bir kez `If-None-Match` (ETag) ile GET; tam decode +
  doğrulama geçerse App Group konteynerine atomik yazılır. Delta yok, tam dosya değişimi.
  - **Zaman aşımı (1.2):** boşta 15 sn (`idleTimeout`: istek + veri gelmeden geçen süre),
    tüm indirme 120 sn (`resourceTimeout`). 10 MiB ~1 Mbit/sn hızda ~85 sn sürer; tek
    10 sn sınır büyük katalogu yavaş bağlantıda hiç indiremezdi. 1.1'e kadar ikisi de 10 sn.
  - **Boyut iki sınırlı:** uygulama (1.2+) 10 MiB'a kadar kabul eder
    (`WordRepository.maximumBytes`); **1.0 ve 1.1 ise 2 MiB üstünü reddeder.** GitHub
    `main`'deki katalogu eski sürümler de indirdiği için yayımlanan dosya, 1.2 yeterince
    yaygınlaşana kadar **2 MiB yayın korumasının** (`WordRepository.publishedMaximumBytes`,
    scriptlerde `PUBLISHED_MAX_BYTES`) altında kalır. `build_words.py` korumayı aşan
    dosyayı yazmaz; `validate_words.py` ve `ShippedCatalogTests` her iki sınırı denetler.
    Koruma `--published-max-bytes BAYT` ya da `KOKCE_PUBLISHED_MAX_BYTES` ile yükseltilir
    (en çok 10 MiB); varsayılanı ve Swift sabitini değiştirmek ayrı bir karardır.
- Kelime kimliği, `word` alanının Türkçe küçük harfli biçimidir (`çay` → `çay`,
  boşluk → `-`); kuralın tek doğruluk kaynağı `scripts/validate_words.py`.
  Deep link'te kimlik yüzde kodlanır (`KokenKit/DeepLink`).
- Günün kelimesi: `schedule.start`'tan bugüne gregoryen gün farkı, sabit
  `Europe/Istanbul`, `% schedule.ids.count`. `ids` listesine **yalnızca sona
  eklenir**; başa ekleme/sıra değişimi geçmiş günleri kaydırır.

## Konvansiyonlar

- **Swift 6:** tüm hedeflerde `SWIFT_VERSION 6.0`, `SWIFT_STRICT_CONCURRENCY complete`.
  UI durumu `@MainActor @Observable`; dosya/ağ işi `actor WordRepository`;
  modeller `Sendable`.
- **Yerelleştirme iki ayrı kanal:** arayüz metinleri
  `Resources/Localizable.xcstrings` (açık anahtar: `tab.today`, düz metin
  değil; kaynak dil Türkçe) · sözlük içeriği yalnızca Türkçe, JSON'da.
- **Türkçe metinler kusursuz olmalı** (App Store kalitesi). İçerikte bilinmeyen
  alan `null` bırakılır, uydurulmaz.
- **Tasarım:** `App/DesignSystem/Theme.swift`. Mürekkep laciverti + parşömen
  tonları; **kırmızı kullanılmaz**. Kelime başlıkları `.fontDesign(.serif)`.
  Liquid Glass yalnızca gezinme/kontrollerde, `#available(iOS 26)` arkasında.
- **Tema:** beş palet (`KokenKit/AppTheme`, App Group anahtarı `app.theme`); `Theme` renkleri seçili
  paletten okur, widget dahil. Tema değişince `KokenApp` sekme ağacını `.id(model.theme)` ile yeniden
  kurar, bu yüzden korunması gereken görünüm durumu `@State`'te değil `AppModel`'de tutulur.
  Yeni palette `ink`/`inkSoft`/`accent` her iki zeminde ≥ 4.5:1 olmalı.
- **Tanıtım:** ilk açılışta `OnboardingView` (`@AppStorage("onboarding.done")`, standart defaults).
- **Deep link:** `kokce://word/<id>`; bilinmeyen id Bugün sekmesine düşer.
- **Uyarlanabilir düzen:** Sözlük `NavigationSplitView` (dar genişlikte kendiliğinden tek sütun;
  `horizontalSizeClass` dallanması yazılmaz), gezinme seçim tabanlıdır (`AppModel.dictionarySelection`).
- **Arama sekmesi tek istisnadır:** compact genişlikte `NavigationStack`, regular'da `NavigationSplitView`
  (`horizontalSizeClass` dallanması yalnızca burada serbest). `.searchable` gezinme kabının **içinde**
  uygulanır; `RootTabView`'daki `tabViewSearchActivation(.searchTabSelection)` (iOS 26+) sayesinde arama
  sekmesi seçilince alt çubuk arama alanına dönüşür (Müzik gibi), `searchToolbarBehavior(.minimize)` ile
  kaydırınca büyütece iner. `NavigationSplitView` alanı alt çubuğa taşımıyor, bu yüzden dal şart.
  `WordDetailView` ≥ 900 pt genişlikte iki sütun. Sekme stili `.sidebarAdaptable` yapılmaz (üç sütun olur).
- **SF Symbols:** tüm adlar `App/DesignSystem/Symbols.swift` içinde; görünümlerde string literal kullanılmaz.
- **App Intents:** `App/Intents/` — `WordEntity` Spotlight'a dizinlenir (`AppModel.apply` →
  `WordSpotlightIndex.reindex`; iOS 27'de ayrıca `IndexedEntityQuery`), intent'ler deep link yolunu kullanır.

## Proje durumu (22 Eylül 2026)

- **1.0 / build 6 yayında** (`READY_FOR_SALE`). **1.1 / build 7 incelemede** (22 Eylül 2026 `WAITING_FOR_REVIEW`,
  submission `423bace3-728a-4f1a-9992-9bdfdbcda550`, `AFTER_APPROVAL`): tanıtım, 5 tema, arama boş açılmıyor.
  Ekran görüntüleri 1.0'dan kopyalandı; temalar görsellerde yok. Widget'ın temayı okuması hâlâ gerçek cihazda denenmeli.
- **Sürüm 1.0 (build 1) Guideline 4.2 ile REDDEDİLDİ** (19 Eylül 2026, inceleme cihazı iPhone 17 Pro Max,
  submission `e2f25ed0-17b3-4c3f-9f6d-2dc6bf0b5a19`): "primarily offers content to view, not enough content".
  ASC'de yalnızca 1.0 sürümü açık (`REJECTED`), 1.1 açılmadı; TestFlight'ta build 1-5 duruyor.
  **Yeniden gönderildi: 1.0 / build 6, 20 Eylül 2026 `WAITING_FOR_REVIEW`** (`MARKETING_VERSION 1.0`,
  `CURRENT_PROJECT_VERSION 6`); 4.2 cevabı App Review notlarına da yazıldı, mağaza metinleri ve 8'er
  ekran görüntüsü (tr + en-US × iPhone 6,9" + iPad 13") güncellendi.
  ASC App ID `6811577378`, bundle `com.solvy.kokce`, takım `PY8XQ9L8AA`, ücretsiz, 175 ülke, 4+.
- **4.2'ye cevap olarak eklenen etkileşimli yetenekler:** "Yolları kesişenler" (`RootNetwork`, 58 kök
  kümesi / 120 kelime, künyede kart + ayrı liste), değer döndüren Siri intent'i (`TodayWordIntent` artık
  uygulamayı açmadan diyalog + snippet döner), yapılandırılabilir widget (havuz seçimi) + `accessoryInline`
  ve `accessoryCircular` aileleri. Resolution Center cevabı: `Design/store/review-reply-en.md`.
- **Build yükleme:** `xcodebuild archive` **`-allowProvisioningUpdates` ile** (imza Xcode hesabından;
  ASC API anahtarı cloud signing yetkisi vermiyor), sonra `-exportArchive` **`destination: export`** ile
  yerel `.ipa`, en son `xcrun altool --upload-app --apiKey 8V625UMHKD --apiIssuer <issuer>`.
  `destination: upload` "Failed to Use Accounts" veriyor. Her yüklemede `CURRENT_PROJECT_VERSION` artırılır.
- **İçerik:** `words.json` contentVersion 7, 808 kelime (251 gündelik, 557 az bilinen; 563 yüksek /
  245 orta güven), 1,58 MB, `schedule.start` 14 Eylül 2026. Uzak katalog GitHub `main` dalından çekilir.
- **Mağaza varlıkları:** `Design/app-icon.svg` (ikon), `Design/store/screenshots.html` + `render.sh`
  (slayt numaralarını HTML'den okur, `out/` gitignore'da), `Design/store/metadata-tr.md` (808'e göre
  güncel, açıklama özellik odaklı), `Design/review/kelimeler.html` (insan incelemesi).
- **Çalışma modeli:** Claude orkestra şefi; kod alt ajanları; içerik üretimi ve kod incelemesi
  Codex (`codex exec -s read-only`). İş bitmeden simülatör açılmaz; son denetim tek simülatörde.

### Bilinen eksikler / sonraki adımlar
- **İkinci bir 4.2 reddi gelirse ilk eklenecek şey quiz** ("Kökünü bul": mevcut alanlardan üretilen çoktan
  seçmeli soru + skor/seri). Kullanıcı bu turda kapsam dışı bıraktı; "kullanıcı ne yapıyor" argümanının
  en güçlü kartı budur. Arşiv (geçmiş günler) de bekliyor ama `schedule.start` 14 Eylül olduğu için
  şimdilik yalnızca birkaç gün gösterir; `start` geri alınmadan anlamlı değil.
- ControlWidget (Kontrol Merkezi) yapılmadı — inceleme için gereksiz, istenirse eklenir.
- Slayt 07'deki kilit ekranı kartında sahte "9:41" duruyor. Apple'ın kendi pazarlama görsellerinde
  standart olduğu için bırakıldı; metadata reddi gelirse ilk bakılacak yer burası
  (`Design/store/screenshots.html`, `.lock-badge__time`).
- **ASC ekran görüntüsü yüklerken** commit adımı (`PATCH /appScreenshots/{id}`) ara sıra sebepsiz
  `401 NOT_AUTHORIZED` dönüyor; anahtar/token sorunu değil, aynı dosyayı silip yeniden yüklemek çözüyor.
- Widget'ın kip (`wordOfDay.mode`) okuması imzasız simülatörde doğrulanamadı; gerçek cihazda test et.
- **iPhone Duo'ya özel uyum bekliyor:** tam kenar + menteşe (`reservedRegions(.division)`) iOS 27.1 SDK ister;
  Xcode 27.1 kararlı çıkınca yapılır. İç ekran regular×regular olduğundan mevcut bölünmüş düzen zaten çalışır.
- Elenen kelimeler doğru yazımla yeniden çekilebilir: `siluet`→`silüet`, `iskarmoz`→`ıskarmoz`,
  `nekahat`→`nekahet`, `ağu`→`ağı`, `stakato`→`staccato`; Kubbealtı kaynak olarak hatta yok.
- İçerik kuyruğunda 25 işlenmemiş kelime (`scripts/wordlist.json`) + ham listelerde ~35 başlık.
- EN arayüzde köken dili adları Türkçe (`languages` sözlüğü tek dilli).
- ASC "Uygulama Gizliliği" beyanı yalnızca web'den girilir (veri toplanmıyor).

### Sonraki sürüm için fikirler
- **Akraba kelimeler tıklanabilir:** yapıldı; ayrıca `relatives` hedeflerinin 422'si hâlâ sözlükte madde
  değil, içerik hattıyla üretilirse ağ belirgin şekilde zenginleşir.
- **İki kelime arası yol bulma:** "Yolları kesişenler" tek halkayı yakalıyor; iki kelime seçip aradaki
  zinciri göstermek için şemaya `root` alanı (Arapça üçlü kök `k-t-b`, Farsça/Yunanca kök biçimi)
  eklenmeli. `RootNetwork` bu alan gelince genişletilir — **aksan katlaması yapılmaz**, gerekçesi
  `RootNetwork.links(in:)` doc yorumunda.
- İçerik genişletme: edebî/Osmanlıca ağırlıklı ~300 kelime (`scripts/edebilist.raw.json`),
  mevcut `schedule.ids` sonuna eklenir; mağaza sürümü beklemeden GitHub'dan dağıtılır.
- **Uzak katalog boyut sınırı:** 1.2 sınırı 10 MiB'a çıkardı (bkz. Veri); yayın koruması 2 MiB'da
  kalıyor. v10'dan beri `build_words.py` sıkışık yazar (satır başına bir kelime). v11 = 2,06 MB
  (2.064.543 bayt, 1438 kelime, ~1,44 KB/kelime): koruma kalkmadan ~20 kelime daha sığar. v9 ile çevriyazı okur
  yazımına çevrildi (`scripts/normalize_translit.py`; `build_words.py` uygular, `validate_words.py` denetler).
- **Nişanyan erişimi (Aralık 2026):** eski `api/words` ucu kapandı, yeni site bot korumalı; aşılmaz. v11'in 110 temel
  kelimesi (68-73. partiler) TDK + Vikisözlük (`scripts/fetch_wiktionary.py`, kaynak kaydında `wiktionary`, yalnızca
  ikincil bağlam, `sources`'a yazılmaz) ile üretildi: `firstAttestation: null`, `confidence: "orta"`. Kaynakla
  kurulamayan 7 kelime elendi (mor, salı, enişte, limon, kartal, sol, yağ); Nişanyan'a erişim dönerse bunlar ve tanıklıklar tamamlanır.
- **Kelime öner (1.2):** `App/Features/Suggest/`. Ayarlar'da "Katkıda bulunun" bölümü ve Arama'da
  sonuç yokken "Bu kelimeyi öner" düğmesi (sorgu ön doldurulur). Sayfa: kelime + isteğe bağlı not,
  `MFMailComposeViewController`; e-posta hesabı yoksa `mailto:` (yüzde kodlu), o da açılmazsa adresi
  kopyalatan uyarı. Alıcı `solvyy.app@gmail.com`, konu `Kökçe kelime önerisi: <kelime>` (bilerek
  yerelleştirilmez). Sunucu yok, uygulama hiçbir şey toplamaz (`PRIVACY.md`).
