#!/usr/bin/env bash
# Downloads every reference in references/index.tsv that is missing, and checks what it got.
#
# Copy this script to <topic>/artifacts/fetch-references.sh and run it from anywhere; paths are relative
# to the topic folder. references/index.tsv is tab-separated, with a header line:
#
#   file  source  title  url  accessed
#
# Files already present and valid are kept, so it is safe to re-run, and it rebuilds references/ from
# the index alone. It waits FETCH_DELAY seconds (default 4) after each download, as arXiv asks of
# scripts, and backs off on HTTP 429 and 5xx. A .pdf must start with %PDF, so an HTML error or
# bot-check page is never saved as a paper. Exits non-zero if any file could not be fetched.
set -euo pipefail
cd "$(dirname "$0")/.."

index=references/index.tsv
ua="${FETCH_UA:-leo-research/1.0 (private research archive)}"
delay="${FETCH_DELAY:-4}"
[[ -f $index ]] || { echo "no $index" >&2; exit 1; }

valid() {
  local path=$1
  [[ -s $path ]] || return 1
  case $path in
    *.pdf) head -c 4 "$path" | grep -q '%PDF' ;;
    *.html | *.htm) ! grep -qiE '<title>[^<]*(just a moment|not a bot|are you a robot|access denied|captcha)' "$path" ;;
    *) return 0 ;;
  esac
}

failed=()
while IFS=$'\t' read -r file source title url accessed; do
  [[ -z $file || $file == file ]] && continue
  out="references/$file"
  valid "$out" && continue
  ok=false
  for attempt in 1 2 3 4 5; do
    code=$(curl -sL -m 120 -A "$ua" -o "$out.part" -w '%{http_code}' "$url" || echo 000)
    if [[ $code == 200 ]] && valid "$out.part"; then
      mv "$out.part" "$out"
      echo "ok    $file"
      ok=true
      break
    fi
    rm -f "$out.part"
    case $code in
      429 | 5?? | 000) echo "retry $file ($code)" >&2; sleep $((attempt * 20)) ;;
      *) echo "fail  $file ($code, or not a valid ${file##*.})" >&2; break ;;
    esac
  done
  $ok || failed+=("$file")
  sleep "$delay"
done < "$index"

if ((${#failed[@]})); then
  printf 'not saved: %s\n' "${failed[@]}" >&2
  exit 1
fi
echo "references: $(($(wc -l < "$index") - 1)) listed, all present"
