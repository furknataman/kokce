#!/bin/bash
# Sunucu çalıştırıcısı: main'den auto/ dalı açar, auto_kelime.py'yi çalıştırır,
# PR açar ve özeti stdout'a yazar. main'e asla push etmez; yayın PR birleşince olur.
#   KOKCE_REPO (vars. /opt/kokce-auto)  KOKCE_COUNT (vars. 10)  KOKCE_NO_PUSH=1 (deneme)
set -euo pipefail
cd "${KOKCE_REPO:-/opt/kokce-auto}"
REPO=furknataman/kokce

if gh pr list --repo $REPO --state open --json headRefName -q '.[].headRefName' | grep -q '^auto/'; then
  echo "Kökçe: bekleyen otomatik kelime PR'ı var, bu tur atlandı."
  exit 0
fi

BRANCH="auto/kelime-$(date +%Y%m%d)"
git fetch -q origin "${KOKCE_BASE:-main}"
git checkout -q -B "$BRANCH" FETCH_HEAD
git clean -fdq -e scripts/sources/

OUT=$(mktemp)
if ! python3 scripts/auto_kelime.py --count "${KOKCE_COUNT:-10}" >"$OUT" 2>"$OUT.err"; then
  echo "Kökçe otomatik kelime durdu:"; cat "$OUT"; tail -5 "$OUT.err"; exit 0
fi
git add scripts/batches scripts/review Resources/Content/words.json
if git diff --cached --quiet; then echo "Kökçe: değişiklik çıkmadı."; exit 0; fi
git commit -qm "İçerik: otomatik kelime partisi $(date +%F)"
[ -n "${KOKCE_NO_PUSH:-}" ] && { cat "$OUT"; exit 0; }

git push -q -u origin "$BRANCH"
URL=$(gh pr create --repo $REPO --base main --head "$BRANCH" \
  --title "İçerik: otomatik kelime partisi $(date +%F)" \
  --body "Hostinger'daki zamanlanmış görev üretti: Claude seçti ve denetledi, GPT yazdı. Birleştirmek yayınlar.

\`\`\`
$(cat "$OUT")
\`\`\`")
echo "Kökçe: yeni kelime PR'ı hazır, incele ve birleştir: $URL"
head -1 "$OUT"
