#!/usr/bin/env python3
"""Bilimsel çevriyazıyı uygulamada temiz görünen Türkçe okur yazımına çevirir.

Kaynaklar (Nişanyan) Arapça/Farsça biçimleri bilimsel çevriyazıyla verir:
raˀā, ˁummān, ḳalam. Serif yazıda ˀ ve ˁ soru işaretine benziyor, alt
noktalı ünsüzler de okura yabancı. Bu modül words.json'a giden metni
sadeleştirir; parti dosyaları (kaynakla çapraz denetimin girdisi) ham kalır.

  ā ī ū → â î û        ō ē → o e (vurgu işareti korunur: ḗ → é)
  ḥ ḫ ḳ ṣ ṭ ẓ ḍ ẕ ḏ ż → alt/üst imi atılır      ġ → ğ
  ˀ (hemze) → ’   ˁ (ayın) → ‘   (sözcük başında/sonunda atılır)
  dönem: "<1250?" → "1250 öncesi (tahmini)", "1377'den önce" → "1377 öncesi"

Yıldızlı (yeniden kurulmuş) biçimlere ve reconstructed adımlara yalnızca
hemze/ayın kuralı uygulanır. Kural idempotenttir.

    python3 scripts/normalize_translit.py            # words.json'u yerinde düzeltir
    python3 scripts/normalize_translit.py --check    # yalnızca rapor, değişiklik varsa çıkış 1
"""

import argparse
import copy
import json
import os
import re
import sys
import unicodedata

HAMZA = "ˀʾ"
AYN = "ˁʿ"
MACRON, CIRCUMFLEX, DOT_ABOVE, BREVE = "̄", "̂", "̇", "̆"
BELOW = set("̣̱̮̥̯̤̰")
# Metin olmayan ya da dokunulmayacak alanlar.
SKIP_KEYS = {"id", "url", "language", "donorLanguage", "ultimateOrigin",
             "rarity", "partOfSpeech", "formationType", "confidence", "relation",
             "reconstructed", "sources", "period"}


def _marks(text):
    """ˀ/ˁ dışındaki bilimsel işaretleri sadeleştirir (NFD üzerinde)."""
    out = []
    for ch in unicodedata.normalize("NFD", text):
        base = out[-1] if out else ""
        if ch in BELOW:
            continue
        if ch == MACRON:
            if base in "aiuAIU":
                out.append(CIRCUMFLEX)
            continue
        if ch == DOT_ABOVE and base in "gG":
            out.append(BREVE)
            continue
        if ch == DOT_ABOVE and base in "zZnN":
            continue
        out.append(ch)
    return unicodedata.normalize("NFC", "".join(out))


def _glottals(text):
    def repl(m):
        before = m.string[m.start() - 1] if m.start() else ""
        after = m.string[m.end()] if m.end() < len(m.string) else ""
        if not (before.isalpha() and after.isalpha()):
            return ""
        return "’" if m.group(0) in HAMZA else "‘"
    return re.sub("[%s%s]" % (HAMZA, AYN), repl, text)


def normalize_text(text, reconstructed=False):
    if reconstructed:
        return _glottals(text)
    # Yıldızlı biçim düzyazının içinde geçebilir (*ḱolh₂mos): ona dokunma.
    parts = re.split(r"(\s+)", text)
    parts = [p if p.lstrip("(\"'“‘").startswith("*") else _marks(p) for p in parts]
    return _glottals("".join(parts))


_BEFORE = re.compile(r"^<\s*(\d{3,4})\s*(\?)?$")
_DEN_ONCE = re.compile(r"^(\d{3,4})\s*['’]?\s*(?:den|dan|ten|tan)\s+önce\s*(\?)?$")
_ONCESI = re.compile(r"^(\d{3,4})\s+öncesi\s*(\?)?$")


def normalize_period(value):
    if not isinstance(value, str):
        return value
    text = value.strip()
    for pattern in (_BEFORE, _DEN_ONCE, _ONCESI):
        m = pattern.match(text)
        if m:
            return "%s öncesi%s" % (m.group(1), " (tahmini)" if m.group(2) else "")
    if text.endswith("?"):
        return text.rstrip("? ").rstrip() + " (tahmini)"
    return text


def _walk(value, reconstructed=False):
    if isinstance(value, str):
        return normalize_text(value, reconstructed)
    if isinstance(value, list):
        return [_walk(v, reconstructed) for v in value]
    if isinstance(value, dict):
        recon = reconstructed or value.get("reconstructed") is True
        out = {}
        for key, v in value.items():
            if key == "period":
                out[key] = normalize_period(v)
            elif key in SKIP_KEYS:
                out[key] = v
            else:
                out[key] = _walk(v, recon)
        return out
    return value


def normalize_item(item):
    """Maddenin sadeleştirilmiş kopyasını döner; girdi değişmez."""
    out = _walk(copy.deepcopy(item))
    if isinstance(item, dict) and "word" in item:
        out["word"] = item["word"]  # madde başı id'nin kaynağıdır, dokunulmaz
    return out


def diff_fields(item):
    """Sadeleştirmeyle değişecek alan yollarını döner (doğrulayıcı için)."""
    found = []

    def cmp(a, b, path):
        if isinstance(a, dict) and isinstance(b, dict):
            for k in a:
                cmp(a[k], b.get(k), "%s.%s" % (path, k) if path else k)
        elif isinstance(a, list) and isinstance(b, list):
            for i, (x, y) in enumerate(zip(a, b)):
                cmp(x, y, "%s[%d]" % (path, i))
        elif a != b:
            found.append((path, a, b))
    cmp(item, normalize_item(item), "")
    return found


def main(argv=None):
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--words", default=os.path.join(root, "Resources", "Content", "words.json"))
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args(argv)
    with open(args.words, encoding="utf-8") as handle:
        data = json.load(handle)
    changed = [w["id"] for w in data["words"] if diff_fields(w)]
    print("%d maddede sadeleştirilecek alan var." % len(changed))
    if args.check:
        return 1 if changed else 0
    data["words"] = [normalize_item(w) for w in data["words"]]
    with open(args.words, "w", encoding="utf-8") as handle:
        json.dump(data, handle, ensure_ascii=False, indent=2)
        handle.write("\n")
    return 0


def _selftest():
    assert normalize_text("raˀā") == "ra’â"
    assert normalize_text("ruˀyā") == "ru’yâ"
    assert normalize_text("ˁummān") == "ummân"
    assert normalize_text("ḳalam ṣaḥīfa(t)") == "kalam sahîfa(t)"
    assert normalize_text("ġurūb") == "ğurûb"
    assert normalize_text("Pănteleḗmōn") == "Pănteleémon"
    assert normalize_text("kökü *ḱolh₂mos olan") == "kökü *ḱolh₂mos olan"
    assert normalize_text("*bʰréh₂tēr", reconstructed=True) == "*bʰréh₂tēr"
    assert normalize_text("İstanbul şeker") == "İstanbul şeker"
    assert normalize_period("<1250?") == "1250 öncesi (tahmini)"
    assert normalize_period("1377'den önce") == "1377 öncesi"
    assert normalize_period("1421 öncesi?") == "1421 öncesi (tahmini)"
    assert normalize_period("17. yy") == "17. yy"
    assert normalize_item({"word": "ḥ", "relatives": [{"word": "ḥay"}]}) == {"word": "ḥ", "relatives": [{"word": "hay"}]}
    item = {"id": "x", "chain": [{"form": "raˀā", "period": "<1451", "reconstructed": False}]}
    once = normalize_item(item)
    assert normalize_item(once) == once and not diff_fields(once)


if __name__ == "__main__":
    _selftest()
    sys.exit(main())
