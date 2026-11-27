#!/bin/bash
# Tai anh tu Etsy ve repo (chay tren GitHub Actions). Moi dong urls.txt: <ma listing> <hash.imgid.suffix> ...
set -u
: > fails.txt
UA='Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0 Safari/537.36'
while read -r id rest; do
  [ -z "$id" ] && continue
  n=0
  mkdir -p "$id"
  for t in $rest; do
    n=$((n+1))
    nn=$(printf '%02d' "$n")
    IFS=. read -r h iid s <<< "$t"
    url="https://i.etsystatic.com/64204053/r/il/$h/$iid/il_fullxfull.${iid}_${s}.jpg"
    f="$id/${id}_${nn}.jpg"
    ok=0
    for try in 1 2 3; do
      if curl -sSL -A "$UA" -e 'https://www.etsy.com/' -o "$f" "$url" && [ "$(head -c2 "$f" | od -An -tx1 | tr -d ' \n')" = "ffd8" ]; then ok=1; break; fi
      sleep 3
    done
    if [ "$ok" != 1 ]; then echo "FAIL $f $url" >> fails.txt; rm -f "$f"; fi
    sleep 1
  done
done < urls.txt
echo "--- fails ---"; cat fails.txt
echo "--- count ---"; find . -name '*.jpg' | wc -l
git config user.name "github-actions"
git config user.email "github-actions@users.noreply.github.com"
git add -A
git commit -m "add images" || true
git push
