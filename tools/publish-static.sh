#!/usr/bin/env bash
# Rebuild Chirpy and refresh the static snapshot used by legacy GitHub Pages.
set -euo pipefail
cd "$(dirname "$0")/.."

# Liquid home must exist for Jekyll; published index.html is HTML.
cp -f index.liquid.html index.html

# Remove previous snapshot dirs so they aren't ingested as source pages,
# and so exclude never has to list "categories"/"tags"/"archives" (that
# breaks Chirpy theme layouts with the same names).
rm -rf _site about categories tags archives posts

JEKYLL_ENV=production bundle exec jekyll b -d _site --future

# Browsers only replace a service worker when sw.min.js changes.
# skipWaiting lets the new worker take over and drop the old offline cache.
printf '\n/* refresh-2026-12-24 */\nself.addEventListener("install",()=>self.skipWaiting());\nself.addEventListener("activate",e=>e.waitUntil(self.clients.claim()));\n' >> _site/sw.min.js

# Sanity: tab pages must be real HTML, not empty stubs
for page in categories tags archives about; do
  size=$(wc -c <"_site/${page}/index.html")
  if [ "$size" -lt 1000 ]; then
    echo "error: _site/${page}/index.html looks empty (${size} bytes)" >&2
    exit 1
  fi
done

cp -a _site/assets/. assets/
cp -f _site/index.html index.html
cp -f _site/{feed.xml,robots.txt,sitemap.xml,404.html,app.min.js,sw.min.js} .
cp -a _site/about about
cp -a _site/categories categories
cp -a _site/tags tags
cp -a _site/archives archives
cp -a _site/posts posts

printf '%s\n' '---' 'layout: home' '# Index page' '---' > index.liquid.html
echo "Static snapshot refreshed."
