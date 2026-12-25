#!/usr/bin/env bash
# Checks the sitemap and robots.txt, live and local:
#  - live (the committed files GitHub Pages serves): sitemap.xml and the /sitemap/ page list exactly
#    the pages in scripts/build-sitemap.py's PAGES, with absolute URLs on the CNAME address; every page
#    links "Sitemap" next to "Boring Legal Stuff"; robots.txt allows all crawlers and names the
#    sitemap; and no page carries noindex.
#  - local (the dev server's router): /robots.txt allows crawling but names no sitemap, and every
#    response says noindex, nofollow (X-Robots-Tag header, plus a robots meta tag in each page).
# Needs python3, PHP and curl. Run with: bash tests/sitemap.sh
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PY="$(command -v python3 || command -v python)"
[ -n "$PY" ] || { echo "FAIL - python3 is needed to run these checks"; exit 1; }

"$PY" -I - "$ROOT" <<'PYEOF'
import importlib.util, re, sys
from pathlib import Path

root = Path(sys.argv[1])
sys.dont_write_bytecode = True
spec = importlib.util.spec_from_file_location("build_sitemap", root / "scripts" / "build-sitemap.py")
mod = importlib.util.module_from_spec(spec)
spec.loader.exec_module(mod)
base = "https://" + (root / "CNAME").read_text(encoding="utf-8").strip()
want = [base + p[0] for p in mod.PAGES]
passed = failed = 0


def check(name, ok):
    global passed, failed
    if ok:
        passed += 1; print("ok   - " + name)
    else:
        failed += 1; print("FAIL - " + name)


xml = (root / "sitemap.xml").read_text(encoding="utf-8")
check("sitemap.xml is a sitemaps.org 0.9 urlset", '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">' in xml)
check("sitemap.xml lists exactly the PAGES in scripts/build-sitemap.py", re.findall(r"<loc>([^<]+)</loc>", xml) == want)
page = (root / "sitemap" / "index.html").read_text(encoding="utf-8")
check("the /sitemap/ page lists exactly the same pages", re.findall(r'<span class="url">([^<]+)</span>', page) == want)
for loc, src, *_ in mod.PAGES:
    check(f"{loc}: {src} exists", (root / src).is_file())

for f in ["index.html", "changelog.html", "legal.html", "sitemap/index.html"] +[p[1] for p in mod.PAGES if p[1].startswith("legal/")]:
    text = (root / f).read_text(encoding="utf-8")
    check(f"{f} links Sitemap next to Boring Legal Stuff", re.search(r">\s*Sitemap\s*</a>", text) is not None and "Boring Legal Stuff" in text)

robots = (root / "robots.txt").read_text(encoding="utf-8")
check("robots.txt allows all crawlers", "User-agent: *" in robots and "Allow: /" in robots and "Disallow" not in robots)
check("robots.txt names the live sitemap", f"Sitemap: {base}/sitemap.xml" in robots)
noindex = [str(p.relative_to(root)) for p in root.rglob("*.html") if ".git" not in p.parts and "noindex" in p.read_text(encoding="utf-8", errors="replace")]
check("no committed page carries noindex (live must be indexable)" + (": " + ", ".join(noindex) if noindex else ""), not noindex)

print(f"{passed} passed, {failed} failed")
sys.exit(1 if failed else 0)
PYEOF
static=$?

# The local copy, through the dev server's router
if [ -n "${PHP_BIN:-}" ]; then PHP="$PHP_BIN"
elif [ -n "${WSL_DISTRO_NAME:-}" ]; then PHP=php
else PHP="$(command -v php74 || command -v php7.4 || command -v php)"; fi
command -v curl >/dev/null && [ -n "$PHP" ] || { echo "FAIL - PHP and curl are needed for the local checks"; exit 1; }
PORT="${TEST_PORT:-8941}"
"$PHP" -S "127.0.0.1:$PORT" -t "$ROOT" "$ROOT/.github/dev-router.php" >/dev/null 2>&1 &
SERVER=$!
trap 'kill $SERVER 2>/dev/null' EXIT
for _ in $(seq 1 30); do curl -s -o /dev/null "http://127.0.0.1:$PORT/robots.txt" && break; sleep 0.2; done

passed=0; failed=0
check() { if [ "$2" = 0 ]; then passed=$((passed+1)); echo "ok   - $1"; else failed=$((failed+1)); echo "FAIL - $1"; fi; }
robots="$(curl -s "http://127.0.0.1:$PORT/robots.txt")"
echo "$robots" | grep -q '^Allow: /' && ! echo "$robots" | grep -q 'Disallow'; check "local robots.txt allows crawling" $?
! echo "$robots" | grep -qi '^Sitemap:'; check "local robots.txt names no sitemap" $?
for p in / /changelog /legal /legal/privacy /sitemap/ /no-such-page; do
    curl -s -D - "http://127.0.0.1:$PORT$p" | tr -d '\r' > "$ROOT/.tests-sitemap.tmp"
    grep -qi '^X-Robots-Tag: noindex, nofollow' "$ROOT/.tests-sitemap.tmp"; check "local $p sends X-Robots-Tag: noindex, nofollow" $?
    grep -q '<meta name="robots" content="noindex, nofollow">' "$ROOT/.tests-sitemap.tmp"; check "local $p has the robots meta tag" $?
done
for p in /sitemap.xml /robots.txt /site.webmanifest; do
    curl -s -o /dev/null -D - "http://127.0.0.1:$PORT$p" | tr -d '\r' | grep -qi '^X-Robots-Tag: noindex, nofollow'; check "local $p sends X-Robots-Tag: noindex, nofollow" $?
done
[ "$(curl -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:$PORT/sitemap")" = 301 ]; check "local /sitemap redirects to /sitemap/, as GitHub Pages does" $?
[ "$(curl -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:$PORT/no-such-page")" = 404 ]; check "local missing pages are 404s" $?
rm -f "$ROOT/.tests-sitemap.tmp"
echo "$passed passed, $failed failed"
[ "$static" = 0 ] && [ "$failed" = 0 ]
