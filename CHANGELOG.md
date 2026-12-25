# Changelog

All notable changes to regionpage are documented here.

Since v26.10.23 this project uses [Date Versioning](https://datevers.ing) (`YY.MM.DD`, the UTC release date, with `-1`, `-2`… for later releases the same day); earlier releases used Semantic Versioning.

## v26.12.25-1

### Added

- **`tests/sitemap.sh`**, which CI runs. It checks that `sitemap.xml` and the `/sitemap/` page list exactly the pages in `scripts/build-sitemap.py`, that every page's footer links "Boring Legal Stuff" and "Sitemap", that `robots.txt` allows all crawlers and names the sitemap, and that no live page says noindex. It also checks the local dev server keeps itself out of search results

### Fixed

- **"Boring Legal Stuff" and "Sitemap" in every footer.** Only the home page linked them; the changelog, the legal pages and the sitemap page now do too
- **The local dev server stays out of search results.** Every response now says `noindex, nofollow` (an `X-Robots-Tag` header and a robots meta tag in each page), and its `/robots.txt` allows crawling without naming the sitemap. The live site is unchanged. It also redirects `/sitemap` to `/sitemap/`, as GitHub Pages does

## v26.12.25

### Added

- **Checking in Safari's engine (WebKit)** in `CONTRIBUTING.md`: how to open the dev server in GNOME Web, a Safari-like browser on the same engine, under WSL on Windows

### Fixed

- **`dev-server.sh` under WSL.** It took the Windows `php74` from the Windows PATH, which can't serve a Linux folder, so every page failed. Under WSL it now skips Windows programs and uses Ubuntu's own PHP
- **Shell scripts keep LF line endings** in every checkout (a new `.gitattributes`), so `dev-server.sh` and `commit.sh` also run under WSL or Linux from a Windows checkout. A Windows checkout could turn them to CRLF, and bash then refuses to start them

## v26.11.17-1

### Fixed

- **WEB1 shows its live status.** WEB1 (UK), the Stuxedo web hosting server, was listed as "Not monitored" because it had no monitor when it was added. It now reads the `web1` monitor that Stuxedo Server Status has had since v26.11.17-1.

## v26.11.17

### Added

- **Germany (`de`) is a new region, served by RUNN1.** It sits under Europe with the German flag, and lists RUNN1 with its live status from the `runn1` monitor. The README table and sitemap include it. Its website is [de.stux.cloud](https://de.stux.cloud/).
- **The Deploy wrapper workflow also copies the wrapper to RUNN1** for `de.stux.cloud`, with its own deploy key (`DEPLOY_KEY_RUNN1`) that can only write into the region folder.

## v26.11.15-1

### Added

- **A `staging` branch.** Changes now go `test` → `staging` → `main`, each through a pull request. `commit.sh` and `commit.bat` refuse to run on `staging` as well as `main`, and after tagging they print the push and both `gh pr create` commands. CI also runs on pushes to `staging`. `CONTRIBUTING.md` has a new "Branches and going live" section, and the README's Versioning section describes the flow

### Changed

- The daily **Servers sync** opens its release's pull request into `staging` instead of `main`, and its fallback link compares `staging...test`

## v26.11.15

### Added

- **`--lan`** for `dev-server.sh` and `dev-server.bat`: the local server listens on every interface (`0.0.0.0`) instead of only `127.0.0.1`, so a phone or another device on the same network can open it, and it prints the address to open for each of this machine's IPv4 addresses (usually the `192.168.x.x` one). Without `--lan` it stays on `127.0.0.1` only. The README and `CONTRIBUTING.md` describe it

## v26.11.13-1

### Changed

- The registered office on the Imprint now ends in "England, United Kingdom": **124 City Road, London, EC1V 2NX, England, United Kingdom**

## v26.11.13

### Changed

- Stux Group Ltd's registered office is now **124 City Road, London, EC1V 2NX, England** on the Imprint page (`legal/imprint.html`), replacing the old Mildenhall address. The company number (13160574) and "registered in England and Wales" are unchanged

## v26.11.07

### Added

- `LICENSE`, stating the repository is not licensed for reuse or redistribution

### Changed

- **Servers sync** no longer pushes to `main`. When it finds a new server, it makes the release commit and tag on `test`, starts CI there, and opens a pull request from `test` into `main` (or adds to the one already open), so the new server goes live only when that's reviewed and merged, like any other change. CI can now also be started by hand (`workflow_dispatch`)
- The licence is now **All rights reserved**: the README's License section no longer says the project is open source and available for use and modification

## v26.11.06-2

### Added

- **The wrapper deploys itself.** The new **Deploy wrapper** workflow copies `wrapper/index.html` to every region server (uk, es, fi, fr, us, ca) once CI passes on a push to `main`, then checks each region's website serves it. It deploys only the commit CI tested, and only while that is still the tip of `main`. Each server has its own deploy key, restricted on the server to writing into the Stux.Cloud wrapper's folder, and its host key is pinned. Before, the wrapper was only copied by hand when a region was set up
- A `test` branch. Work happens there, and changes reach `main` only through a pull request from `test` that needs CI to pass and is reviewed and merged by Leo. Release commits and tags are made on `test`

### Changed

- The README's **Local preview** section moved up from below the footer, and the footer's Stux.Cloud and Stuxedo icons follow GitHub's light or dark theme (`icon-light`/`icon-dark` from each brand's media CDN) instead of using their GitHub avatars
- `CONTRIBUTING.md` gains the Stux.Cloud logo, and its closing note moved to the end
- CI runs on pushes to `test` as well as `main`
- The README's Versioning section and a new **Branches** section in `CONTRIBUTING.md` describe the `test` branch, and `commit.sh`/`commit.bat` suggest pushing to `test`

## v26.11.06-1

### Changed

- Every link to Stuxedo's status now goes to [status.stuxedo.com](https://status.stuxedo.com), Stuxedo's main status page (Stuxedo Status), instead of straight to Stuxedo Server Status (status.stuxedo.net). That covers the "Live status from" note under the server list, the server badges' "Live from" tooltip, the Discord embeds' **Server status** buttons and the README. The live server status is still read from Stuxedo Server Status's data, as before.

## v26.11.06

### Added

- A **Status** link in the footer, to [Stux.Cloud Status](https://status.stux.cloud), the new status page for Stux.Cloud's websites and pages. Server status still comes from Stuxedo Status.

## v26.11.05

### Added

- **France** (`fr`, in Europe), with its server **soci1** (`soci1.servers.fr.stuxedo.net`, status from the `soci1` monitor). Its region website, `fr.stuxedo.net` / `fr.stux.cloud`, is served by soci1 itself.

## v26.10.30-1

### Added

- **New servers are added on their own.** The daily **Servers sync** workflow reads Stuxedo's `*.servers.<cc>.stuxedo.net` DNS records from Cloudflare and adds any server that isn't listed to its region, monitored by its own slug, then releases and deploys the page. New countries and retired servers are still left to a person: the first fails the run, the second is a warning. It needs the `CLOUDFLARE_DNS_TOKEN` secret (Zone → DNS → Read on stuxedo.net).

## v26.10.30

### Added

- **Finland** (`fi`, in Europe), with its server **mixr2** (`mixr2.servers.fi.stux.cloud`, status from the `mixr2` monitor). Its region website, `fi.stux.cloud`, is served by mixr2 itself.

### Changed

- **Every region's website is served by that region's own server**, behind Cloudflare's proxy, with a Cloudflare origin certificate (valid to 2041; each server's daily certificate check watches it). Before, they were all on shared web hosting.
  - Spain: mixr1
  - Finland: mixr2
  - United Kingdom: tiny1
  - United States: down1
  - Canada: kitt1

  The `stux.cloud` sites serve this repo's `wrapper/index.html` unchanged.

### Removed

- **The note about the Eco region**: Eco is retired.

## v26.10.26

### Security

- CI uses Node.js 24 instead of the end-of-life Node.js 20, which has no fix for the Brotli decoder vulnerability CVE-2026-111497

## v26.10.23-1

### Added

- A Discord link preview: every page except the 404 page carries a `discord:component-embed` in its `<head>` (pre-built JSON, kept under Discord's 3,000-byte limit) showing the server regions with a link to their live status, in Stux.Cloud's colours with its icon. The Open Graph fallback is unchanged
- A full favicon set at the site root: `favicon.ico` (16, 32 and 48 px), `apple-touch-icon.png`, `icon-192.png`, `icon-512.png`, `icon-maskable-512.png` and `site.webmanifest`, all made from Stux.Cloud's own icon, and the matching tags in every page's `<head>` (the region wrapper's tags point at the full `https://regionpage.stux.cloud/` address, since it is hosted on each region's own site)
- `tests/site.sh`, which checks every embed is valid JSON under 3,000 bytes with no stray `$1`, that the 404 page has none, that the favicon files exist at the right sizes, and that every `<head>` carries the tag set
- `.htmlvalidate.json` relaxes `valid-id` so the validator accepts the embed's required `discord:component-embed` id
- The local dev server (`dev-server.sh` / `dev-server.bat`) serves `site.webmanifest` as `application/manifest+json`, as GitHub Pages does

## v26.10.23

### Added

- `tests/version.sh`, which checks that `VERSION.md` is a valid Date Version, a real calendar date not in the future, and the same as the newest entry in this changelog

### Changed

- Switched from Semantic Versioning to [Date Versioning](https://datevers.ing): releases are numbered by their UTC release date as `YY.MM.DD`, with `-1`, `-2`… for later releases the same day. This release follows v3.5.0
- `commit.sh` and `commit.bat` refuse a `VERSION.md` that isn't a valid Date Version or is dated in the future (UTC), and warn when it's dated before today
- `README.md` and `CONTRIBUTING.md` describe Date Versioning and the release steps

## v3.5.0

### Changed

- Live server status comes from Stuxedo's own status page, [status.stuxedo.net](https://status.stuxedo.net) (`Stuxedo/Status`), instead of Stux.Group's: the servers moved there on 9 October 2026 with their history and slugs, so every badge works as before. The "Live status from" link points there too
- The favicon follows the browser's light or dark theme (`icon-dark.png` on light, `icon-light.png` on dark), and the logos and icons in the Markdown docs follow GitHub's theme, using the brand's `-light`/`-dark` files

## v3.4.3

### Fixed

- The footer's copyright line had a second, hidden copy of the © icon inside its screen-reader text; it's gone, leaving the visible icon and a plain "©" for screen readers. Nothing changes on screen

## v3.4.2

### Changed

- The footer no longer says "Stux.Cloud is operated by Stux Group Ltd."; that belongs on the Imprint, which still says it. The copyright line names Stux.Cloud ("© 2026 Stux.Cloud. All rights reserved.") instead of Stux.Group

## v3.4.1

### Fixed

- Server addresses show their Stux.Cloud names again (`robo1.servers.uk.stux.cloud`). v3.1.0 switched them to `stuxedo.net`, which doesn't belong on Stux.Cloud's page; the `brand.serverDomain` setting is no longer used here
- The light/dark choice was saved in the browser under `stuxedo-theme`, a name left over from the Stuxedo page this one was built from; it's now `stuxcloud-theme` on every page, and the Cookies Policy names it correctly. A theme picked before this update resets to the system setting once

## v3.4.0

### Changed

- EMEA, AMER and APAC each have their own globe in place of a flag (no flags exist for them), turned to face the area it covers: Europe and Africa, the Americas, and Asia with Australia. They replace the single generic globe, are drawn slightly larger in the flag box so the continents stay readable, and follow the brand colour in both themes (`globe-emea`, `globe-amer` and `globe-apac` in `assets/regions.js`)

## v3.3.0

### Added

- Regions are grouped into **EMEA**, **AMER** and **APAC**: Europe sits inside EMEA, with the United Kingdom and Spain inside Europe; the United States and Canada are in AMER; Australia, Japan, Singapore and India are in APAC. Each region in `assets/regions.js` names the region it belongs to (`parent`), and EMEA, AMER and APAC have a globe icon and a full name (`longName`)
- The region list is a tree: each group spans the row with its regions indented beneath it, and every count adds up the servers of the regions inside it (EMEA and Europe show 4 servers, AMER 2)
- A group's page (EMEA, AMER, APAC, Europe) lists every server inside it, under a heading for each region, and says it covers e.g. "Europe, the Middle East and Africa"
- A region's page shows where it sits, with links: "· EMEA › Europe" above the United Kingdom
- The README's region table has a "Part of" column, and a group's row gives its server total

### Fixed

- Europe said "No servers yet" although the United Kingdom's and Spain's servers are European; it now counts and lists them

## v3.2.0

### Changed

- The overview's heading is "Server Regions" (it was the brand's name followed by "regions"); the brand name stays in the line above it, and the browser tab reads "Server Regions — " plus the brand

### Removed

- The Eco region, which isn't a region any more. The page now lists nine regions; an old `?region=eco` link shows the overview instead

## v3.1.0

### Added

- `brand.serverDomain` in `assets/regions.js`: the domain the servers' hostnames use, when it differs from the region domain. Stux.Cloud's servers now live under `stuxedo.net` (e.g. `robo1.servers.uk.stuxedo.net`), so the page and the README's region table show those hostnames, while the regions themselves stay at `https://<code>.stux.cloud/`

## v3.0.0

### Changed

- Rebranded from Stux.Cloud's two-tone green to the single teal `#07878e`, which reads at about 4.1:1 on both the dark and light themes. Every green accent, gradient stop, floating-particle shade and site-banner accent is now `#07878e`; the dark and light backgrounds and text shift from green-tinted to teal-tinted (`#031d1e`, `#e6feff`, `#eef2f2`); button hover is a slightly brighter `#0a9ea6`
- The logo, icon and favicon pick up the new teal Stux.Cloud assets automatically from `global.media.stux.cloud`
- README links the archived earlier designs: [regionpage-v2](https://github.com/StuxCloud/regionpage-v2) (the two-tone green design)

## v1.0.1

### Changed

- down1 (United States) shows its live status, now that it is monitored on status.stux.group

## v1.0.0

### Added

- The region page template: a Stux.Cloud region's name and flag, its servers with live Online / Degraded / Offline badges, and a switcher linking to every region (opening the region's own website, outside the frame)
- A "Stux.Cloud regions" index, shown when no region is known
- Region detection from `?region=` (which wins) or the first label of the framing site's host in `document.referrer`, plus a `page-title` `postMessage` mirroring the title to the wrapper
- `assets/regions.js`, the single list of regions and servers (10 regions; servers on uk, es, us and ca) shared by the page and the README's region table (`python scripts/build-readme.py`)
- `wrapper/index.html`, the small page each region's website serves to frame the template full-screen; the same file is uploaded unchanged to every region
- Live status from the Stux.Group status page's `summary.json`, with "Not monitored" for servers that have no monitor and no badge if the fetch fails
- Light and dark themes, flags from flag-icons, and a leaf icon for the Eco region
- The shared Stux page set: `changelog`, `404`, `legal` and its six sub-pages, `sitemap` and `sitemap.xml` (regenerated with `python scripts/build-sitemap.py`), the dev-mode banner, `dev-server.sh`/`.bat` (PHP 7.4, DEV_MODE on by default, `--no-dev-mode`), `commit.sh`/`.bat`, CI and the GitHub Pages workflow
