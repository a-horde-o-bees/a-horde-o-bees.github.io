#!/bin/sh
# Checks that the app text on index.html matches each app's Play store text.
#
# The page marks each block with <!-- store-text APP short|full --> ... <!-- /store-text -->.
# The store text comes from packaging/store/text/{short,full}-description.txt in each app's
# repository: a sibling checkout (../time-alive, ../hourglass-timer, or the directories named by
# TIME_ALIVE_DIR and HOURGLASS_TIMER_DIR), or failing that the main branch on GitHub.
# Whitespace is normalised and paragraphs are compared one per line.
# Exits 0 when everything matches, 1 with a diff when anything differs, 2 when text cannot be read.

set -u
here=$(cd "$(dirname "$0")" && pwd)
page="$here/index.html"
tmp=$(mktemp -d) || exit 2
trap 'rm -rf "$tmp"' EXIT INT TERM

# Paragraphs, one per line, with runs of whitespace collapsed and blank lines dropped.
paragraphs() {
  awk 'BEGIN{RS=""} {gsub(/[ \t\r\n]+/," "); sub(/^ /,""); sub(/ $/,""); if ($0!="") print}'
}

# The text between the page's markers for one app and kind, as plain paragraphs.
from_page() {
  grep -qF "<!-- store-text $1 $2 -->" "$page" || return 3
  awk -v open="<!-- store-text $1 $2 -->" '
    index($0, open) {on=1; next}
    on && index($0, "<!-- /store-text -->") {on=0; next}
    on {gsub(/<\/p>/, "\n\n"); print}' "$page" |
  sed -e 's/<[^>]*>//g' \
      -e 's/&nbsp;/ /g' -e "s/&#x27;/'/g" -e "s/&#39;/'/g" -e 's/&quot;/"/g' \
      -e 's/&lt;/</g' -e 's/&gt;/>/g' -e 's/&amp;/\&/g' |
  paragraphs
}

# The store file for one app, from the sibling checkout or from GitHub.
from_store() {
  dir=$1 repo=$2 file=$3
  if [ -f "$dir/packaging/store/text/$file" ]; then
    paragraphs < "$dir/packaging/store/text/$file"
  else
    url="https://raw.githubusercontent.com/a-horde-o-bees/$repo/main/packaging/store/text/$file"
    curl -fsSL "$url" > "$tmp/fetched" || { echo "Could not read $file for $repo from $dir or $url" >&2; return 2; }
    paragraphs < "$tmp/fetched"
  fi
}

status=0
for app in time-alive hourglass-timer; do
  case $app in
    time-alive) dir=${TIME_ALIVE_DIR:-$here/../time-alive} ;;
    hourglass-timer) dir=${HOURGLASS_TIMER_DIR:-$here/../hourglass-timer} ;;
  esac
  for kind in short full; do
    file="$kind-description.txt"
    if ! from_page "$app" "$kind" > "$tmp/page"; then
      echo "index.html has no <!-- store-text $app $kind --> block" >&2; status=2; continue
    fi
    if ! from_store "$dir" "$app" "$file" > "$tmp/store"; then status=2; continue; fi
    if [ ! -s "$tmp/page" ] || [ ! -s "$tmp/store" ]; then
      echo "Empty text for $app $kind" >&2; status=2; continue
    fi
    if diff -u --label "store: $app/$file" --label "index.html: $app $kind" "$tmp/store" "$tmp/page" > "$tmp/diff"; then
      echo "ok        $app $kind"
    else
      echo "MISMATCH  $app $kind"
      cat "$tmp/diff"
      [ "$status" -eq 0 ] && status=1
    fi
  done
done
exit "$status"
