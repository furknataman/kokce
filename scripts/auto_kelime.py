#!/usr/bin/env python3
"""Otomatik kelime partisi: Claude kelimeleri seçer, GPT maddeleri yazar,
Claude denetler; yalnızca onaylanan maddeler kataloğa girer.

    python3 scripts/auto_kelime.py --count 10
    python3 scripts/auto_kelime.py --count 10 --dry-run   # model çağırmaz

Çıktı: scripts/batches/auto-<tarih>.json, review/auto-<tarih>.json ve yeniden
üretilmiş Resources/Content/words.json. Git ve PR işi çağıranındır
(sunucuda scripts/auto_kelime.sh).

Model komutları ortamdan değiştirilebilir. Komutta "{prompt}" geçerse prompt
argüman olarak verilir, geçmezse stdin'den gönderilir:
    KOKCE_PICK_CMD    (varsayılan: claude -p)  seçim ve denetim
    KOKCE_GEN_CMD     (varsayılan: codex exec ...)  madde metinleri
"""

import argparse
import datetime
import json
import os
import shlex
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import build_words  # noqa: E402
import crosscheck  # noqa: E402
import fetch_sources  # noqa: E402
import fetch_wiktionary  # noqa: E402
import generate_batch as gb  # noqa: E402
from validate_words import MAX_BYTES, slugify_id  # noqa: E402

WORDS_JSON = os.path.join(gb.ROOT_DIR, "Resources", "Content", "words.json")
VERIFY_PROMPT = os.path.join(gb.SCRIPTS_DIR, "prompts", "verify_batch.md")
REVIEW_DIR = os.path.join(gb.SCRIPTS_DIR, "review")
SOURCES_DIR = os.path.join(gb.SCRIPTS_DIR, "sources")
# ponytail: yayımdaki madde ortalaması ~1460 bayt; pay bırakıldı.
BYTES_PER_WORD = 1700

PICK_PROMPT = """Kökçe adlı Türkçe etimoloji uygulamasına eklenecek yeni kelimeleri seçiyorsun.
{n} aday öner.

Ölçütler:
- En az yarısı Türkçe kökenli olsun (Eski Türkçe, Orta Türkçe ya da Türkçe içinde türemiş).
- Kökeni ya da anlam yolculuğu şaşırtıcı, anlatmaya değer olsun; sıradan, hikâyesiz kelime seçme.
- TDK Güncel Türkçe Sözlük'te madde başı olarak bulunsun; TDK yazımıyla, küçük harfle yaz.
- Özel ad, kısaltma, deyim ya da birden çok sözcüklü öbek olmasın.
- Aşağıdaki listede olanları ve onların çekimli ya da yazım varyantı biçimlerini önerme.
- Gündelik ve az bilinen kelimeleri yaklaşık yarı yarıya karıştır.

Her aday bir JSON nesnesi:
  "word": kelime,
  "originHint": kısa köken ipucu (ör. "otk", "trk", "ar", "fa<ar", "fr<la"),
  "rarity": "gündelik" ya da "az-bilinen",
  "note": birkaç sözcüklük anlam ipucu.

Yalnızca JSON dizisini döndür; açıklama yazma.

Uygulamada zaten olan kelimeler:
{existing}
"""


def llm(env_name, default, prompt, timeout):
    cmd = shlex.split(os.environ.get(env_name) or default)
    stdin = prompt
    if "{prompt}" in cmd:
        cmd = [prompt if part == "{prompt}" else part for part in cmd]
        stdin = None
    proc = subprocess.run(cmd, input=stdin, capture_output=True, text=True,
                          timeout=timeout)
    if proc.returncode != 0:
        raise SystemExit("%s çıkış kodu %d: %s"
                         % (cmd[0], proc.returncode, (proc.stderr or "")[-800:]))
    return proc.stdout


def claude(prompt):
    return llm("KOKCE_PICK_CMD", "claude -p", prompt, 900)


def gpt(prompt):
    default = "codex exec -s read-only --skip-git-repo-check -m %s --color never -" \
        % gb.DEFAULT_MODEL
    return llm("KOKCE_GEN_CMD", default, prompt, 1800)


def load_catalog():
    with open(WORDS_JSON, encoding="utf-8") as handle:
        return json.load(handle)


def known_ids(catalog):
    ids = {w["id"] for w in catalog["words"]}
    wordlist = gb.find_wordlist()
    ids.update(slugify_id(e["word"]) for e in gb.load_wordlist(wordlist))
    return ids


def pick(count, catalog, ids):
    existing = ", ".join(sorted(w["word"] for w in catalog["words"]))
    raw = claude(PICK_PROMPT.format(n=count * 2, existing=existing))
    seen, out = set(), []
    for item in gb.extract_json_array(raw):
        if not isinstance(item, dict) or not isinstance(item.get("word"), str):
            continue
        word = item["word"].strip()
        wid = slugify_id(word)
        if not word or wid in ids or wid in seen:
            continue
        seen.add(wid)
        rarity = item.get("rarity") if item.get("rarity") in gb.RARITY else None
        out.append({"word": word, "hint": item.get("originHint") or None,
                    "rarity": rarity or "az-bilinen", "note": item.get("note") or None})
    return out


def with_sources(candidates, count):
    """Kaynağı bulunan ilk `count` adayı döner; TDK'de olmayan aday düşer."""
    os.makedirs(SOURCES_DIR, exist_ok=True)
    kept = []
    for entry in candidates:
        if len(kept) == count:
            break
        path = os.path.join(SOURCES_DIR, "%s.json" % slugify_id(entry["word"]))
        record = fetch_sources.fetch_one(entry["word"], path, entry["hint"])
        if not record["tdk"].get("found"):
            print("kaynak yok, atlandı: %s" % entry["word"], file=sys.stderr)
            continue
        if not record["nisanyan"].get("found"):
            fetch_wiktionary.add(slugify_id(entry["word"]), path)
        kept.append(entry)
    return kept


def generate(entries):
    template = open(gb.PROMPT_PATH, encoding="utf-8").read()
    items = gb.extract_json_array(gpt(gb.build_prompt(template, entries)))
    items = [i for i in items if isinstance(i, dict) and isinstance(i.get("word"), str)]
    for item in items:
        item["id"] = slugify_id(item["word"])
    gb.apply_rarity(items, entries)
    gb.fill_chain_meanings(items)
    gb.lowercase_chain_meanings(items)
    gb.normalize_relatives(items)
    return items


REPAIR_NOTE = """

## Düzeltme turu

Aşağıdaki maddeleri daha önce sen ürettin; bağımsız denetçi itiraz etti.
Her maddeyi itirazları gidererek yeniden yaz. Kaynakta dayanağı olmayan bir
şeyi ekleme; dayanağı yoksa iddiayı çıkar. Yalnızca düzeltilmiş maddelerin
JSON dizisini döndür.

{items}
"""


def repair(entries, items, verdicts):
    """`fix` alan maddeleri itirazlarla GPT'ye bir kez geri gönderir."""
    todo = [dict(i, _itirazlar=verdicts[i["id"]].get("objections") or []) for i in items]
    words = {i["id"] for i in items}
    chunk = [e for e in entries if slugify_id(e["word"]) in words]
    template = open(gb.PROMPT_PATH, encoding="utf-8").read()
    prompt = gb.build_prompt(template, chunk) + REPAIR_NOTE.format(
        items=json.dumps(todo, ensure_ascii=False, indent=2))
    fixed = gb.extract_json_array(gpt(prompt))
    fixed = [i for i in fixed if isinstance(i, dict) and isinstance(i.get("word"), str)
             and slugify_id(i["word"]) in words]
    for item in fixed:
        item.pop("_itirazlar", None)
        item["id"] = slugify_id(item["word"])
    gb.apply_rarity(fixed, chunk)
    gb.fill_chain_meanings(fixed)
    gb.lowercase_chain_meanings(fixed)
    gb.normalize_relatives(fixed)
    return fixed


def verify(items, auto):
    template = open(VERIFY_PROMPT, encoding="utf-8").read()
    block = json.dumps(items, ensure_ascii=False, indent=2)
    block += "\n\n### Programatik çapraz denetim\n\n"
    block += json.dumps(auto, ensure_ascii=False, indent=2)
    block += "\n\n### Kaynak kayıtları\n\n"
    block += gb.build_sources_block([i["word"] for i in items])
    verdicts = gb.extract_json_array(claude(template.replace("{{ITEMS}}", block)))
    return {slugify_id(v.get("id", "")): v for v in verdicts if isinstance(v, dict)}


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--count", type=int, default=10)
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args(argv)

    size = os.path.getsize(WORDS_JSON)
    room = (MAX_BYTES - size) // BYTES_PER_WORD
    if room < 3:
        print("DURDU: words.json %d bayt, sınır %d bayt. Uygulama güncellemesiyle "
              "sınır büyümeden yeni kelime eklenemez." % (size, MAX_BYTES))
        return 2
    count = min(args.count, room)

    catalog = load_catalog()
    ids = known_ids(catalog)
    if args.dry_run:
        print("Yer: ~%d kelime. Bu çalıştırma: %d. Bilinen id: %d"
              % (room, count, len(ids)))
        return 0

    entries = with_sources(pick(count, catalog, ids), count)
    if not entries:
        print("DURDU: kaynağı bulunan aday çıkmadı.")
        return 1

    tag = "auto-" + datetime.date.today().strftime("%Y%m%d")
    batch_path = os.path.join(gb.BATCHES_DIR, "%s.json" % tag)
    items = generate(entries)
    with open(batch_path, "w", encoding="utf-8") as handle:
        json.dump(items, handle, ensure_ascii=False, indent=2)
        handle.write("\n")
    auto = crosscheck.crosscheck_batch(tag, gb.BATCHES_DIR, REVIEW_DIR, autofix=True)
    items = json.load(open(batch_path, encoding="utf-8"))  # autofix yerinde düzeltir

    verdicts = verify(items, auto)
    to_fix = [i for i in items if verdicts.get(i["id"], {}).get("verdict") == "fix"]
    if to_fix:
        # ponytail: tek düzeltme turu; ikinci kez itiraz alan madde elenir.
        fixed = repair(entries, to_fix, verdicts)
        if fixed:
            again = verify(fixed, [crosscheck.crosscheck_item(i) for i in fixed])
            by_id = {i["id"]: i for i in fixed}
            for n, item in enumerate(items):
                if item["id"] in by_id:
                    items[n] = by_id[item["id"]]
                    verdicts[item["id"]] = again.get(item["id"], {})
    kept = [i for i in items if verdicts.get(i["id"], {}).get("verdict") == "ok"]
    rejected = [(i["word"], verdicts.get(i["id"], {})) for i in items if i not in kept]
    if not kept:
        os.remove(batch_path)
        os.remove(os.path.join(REVIEW_DIR, "%s.auto.json" % tag))
        print("DURDU: denetimden geçen madde yok.")
        for word, v in rejected:
            print("- %s: %s" % (word, "; ".join(v.get("objections") or ["karar yok"])))
        return 1

    with open(batch_path, "w", encoding="utf-8") as handle:
        json.dump(kept, handle, ensure_ascii=False, indent=2)
        handle.write("\n")
    with open(os.path.join(REVIEW_DIR, "%s.json" % tag), "w", encoding="utf-8") as handle:
        json.dump([{"id": i["id"], "verdict": "ok", "objections": []} for i in kept],
                  handle, ensure_ascii=False, indent=2)
        handle.write("\n")

    build_words.main([])
    if os.path.getsize(WORDS_JSON) > MAX_BYTES:
        raise SystemExit("words.json sınırı aştı; değişiklik gönderilmemeli.")

    print("%d yeni kelime: %s" % (len(kept), ", ".join(i["word"] for i in kept)))
    for word, v in rejected:
        print("- elendi %s (%s): %s" % (word, v.get("verdict", "karar yok"),
                                       "; ".join(v.get("objections") or [])))
    return 0


if __name__ == "__main__":
    sys.exit(main())
