#!/usr/bin/env bash
# Copies the shared look of the main site (alirezach.github.io) into this
# blog: the stylesheets, the web fonts, the portrait, the favicon and the
# script of the pixel landscape. Run it from the top folder of the blog:
#
#     bash scripts/sync-design.sh            # the published main site
#     bash scripts/sync-design.sh <commit>   # one exact version of it
#
# A file that cannot be fetched keeps its present copy. styles/fa.scss,
# filters/pixel.lua and filters/fa.lua belong to this blog and are not touched.
set -u
REF="${1:-gh-pages}"
BASE="https://raw.githubusercontent.com/alirezach/alirezach.github.io/${REF}"
FILES="
styles/fonts.scss
styles/site.scss
styles/quarto-shell.scss
styles/home.scss
styles/site-dark.scss
filters/pixel.js
fonts/roboto-mono-latin-ext.woff2
fonts/roboto-mono-latin.woff2
fonts/vazirmatn-arabic.woff2
fonts/vazirmatn-latin-ext.woff2
fonts/vazirmatn-latin.woff2
fonts/OFL-roboto-mono.txt
fonts/OFL-vazirmatn.txt
images/portrait.jpg
images/favicon.svg
"
failed=0
for file in $FILES; do
  mkdir -p "$(dirname "$file")"
  if curl -fsSL --retry 3 "${BASE}/${file}" -o "${file}.new" && [ -s "${file}.new" ]; then
    mv "${file}.new" "$file"
    echo "ok       $file"
  else
    rm -f "${file}.new"
    failed=1
    if [ -s "$file" ]; then echo "kept     $file"; else echo "MISSING  $file"; fi
  fi
done
exit "$failed"
