"""Nişanyan'a erişilemeyen kelimeler için Vikisözlük (en + tr) köken bölümünü
kaynak kaydına `wiktionary` anahtarıyla ekler. İkincil kaynaktır: maddede
`sources` alanına yazılmaz, yalnızca üretim ve incelemede bağlam verir.

    python3 scripts/fetch_wiktionary.py kelime1 kelime2 ...
"""
import json, os, re, sys, time, urllib.parse, urllib.request

SOURCES = os.path.join(os.path.dirname(os.path.abspath(__file__)), "sources")
UA = "KokceEtimoloji/1.0 (icerik hatti; https://github.com/furknataman/kokce)"
SITES = {
    "en": ("https://en.wiktionary.org/w/api.php", "==Turkish==", r"===\s*Etymology[^=]*===\n(.*?)(?=\n===|\Z)"),
    "tr": ("https://tr.wiktionary.org/w/api.php", "==Türkçe==", r"===\s*Köken[^=]*===\n(.*?)(?=\n===|\Z)"),
}


def section(text, header, pattern):
    i = text.find(header)
    if i < 0:
        return None
    rest = text[i + len(header):]
    nxt = re.search(r"\n==[^=]", rest)
    rest = rest[:nxt.start()] if nxt else rest
    found = re.findall(pattern, rest, re.S)
    return "\n".join(s.strip() for s in found if s.strip())[:1500] or None


def fetch(word):
    out = {}
    for lang, (api, header, pattern) in SITES.items():
        url = api + "?" + urllib.parse.urlencode(
            {"action": "parse", "page": word, "prop": "wikitext", "format": "json"})
        try:
            with urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": UA}), timeout=20) as r:
                data = json.load(r)
            text = data.get("parse", {}).get("wikitext", {}).get("*", "")
            etym = section(text, header, pattern)
        except Exception as exc:  # ponytail: ağ hatası kaydı boş bırakır
            etym = None
            print(word, lang, exc, file=sys.stderr)
        if etym:
            out[lang] = {"etymology": etym,
                         "url": "https://%s.wiktionary.org/wiki/%s" % (lang, urllib.parse.quote(word))}
        time.sleep(1)
    return out


def add(word, path):
    rec = json.load(open(path, encoding="utf-8"))
    rec["wiktionary"] = fetch(word)
    json.dump(rec, open(path, "w", encoding="utf-8"), ensure_ascii=False, indent=2)
    return rec


if __name__ == "__main__":
    for word in sys.argv[1:]:
        rec = add(word, os.path.join(SOURCES, "%s.json" % word))
        print(word, sorted(rec["wiktionary"]))
