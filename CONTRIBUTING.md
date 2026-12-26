<p align="center">
  <picture><source media="(prefers-color-scheme: dark)" srcset="https://global.media.stux.cloud/logo-light.png"><source media="(prefers-color-scheme: light)" srcset="https://global.media.stux.cloud/logo-dark.png"><img src="https://global.media.stux.cloud/logo-dark.png" height="80" alt="Stux.Cloud Logo"></picture>
</p>

# Contributing to regionpage

Thank you for your interest in contributing! This repository is a small, static region-landing-page template, so contributions are usually small too.

## Getting Started

1. **Fork the repository** and clone your fork locally.
2. **Run it locally** with `./dev-server.sh` (or `dev-server.bat` on Windows) and open the printed URL, for example `http://127.0.0.1:8000/?region=uk`. Add `--lan` to open it from a phone or another device on your network too.
3. **Make your changes** to `index.html` or, to add a region or server, `assets/regions.js` — no build step required.
4. **Submit a pull request** with a clear description of what you've changed and why.

## Reporting Bugs

- Check existing issues to avoid duplicates before opening a new one.
- Provide a clear title and description, steps to reproduce, and the expected vs. actual behaviour.
- Include your browser and OS where relevant — this is a purely client-side page, so most bugs are rendering issues.

## Suggesting Features

- Open an issue with the label `enhancement` and describe your idea clearly.
- Keep in mind this project is meant to stay lightweight and dependency-free.

## Style Guidelines

- Keep `index.html` a single static HTML file where possible — no build tooling, no frameworks. `changelog.html`, `404.html` and `assets/fonts/` are the deliberate exceptions: fonts need real files to self-host, and `changelog.html` fetches and renders `CHANGELOG.md` at runtime rather than duplicating it inline.
- Regions and servers live only in `assets/regions.js` (strict JSON inside, so `scripts/build-readme.py` can read it). After editing it, run `python scripts/build-readme.py` to refresh the README's region table.
- Match the existing CSS variable naming and light/dark theme structure.
- General contact uses `hello@stux.cloud`; legal-page contact uses `legal@stux.cloud`.
- Test both the light and dark themes, a region with servers (`?region=uk`), a region without (`?region=au`), the index (no `?region`), and the embedded (iframe) code path through `wrapper/index.html`, before submitting.
- `wrapper/index.html` is the same on every region's website, so don't add per-region settings to it. Merging a change to `main` deploys it to every region server (the **Deploy wrapper** workflow).
- The sitemap (`sitemap.xml`, `sitemap/index.html`, `robots.txt`) is generated: after adding or removing a page, edit the `PAGES` list in `scripts/build-sitemap.py` and run `python scripts/build-sitemap.py`, then commit the result

## Questions

If you have any questions, feel free to reach out at [hello@stux.cloud](mailto:hello@stux.cloud) or open a discussion in this repository.

## Checking in Safari's engine (WebKit)

Safari's engine, WebKit, can be checked on Windows through WSL: its Ubuntu (`wsl -d Ubuntu`) has PHP and
GNOME Web (`epiphany`), a Safari-like browser on the same engine. In Ubuntu, from this repo under `/mnt/<drive>/...`:

```bash
./dev-server.sh 8001 &        # another port than the Windows copy, so both can run
epiphany http://127.0.0.1:8001/
```

Ubuntu's PHP is newer than the 7.4 the Stux projects use, so the server warns about it; that's fine for
checking the pages. The window opens on the Windows desktop. It draws in software, so it is slower than a real browser. Close it
when you're done and stop the server (`kill %1`). It doesn't replace a real iPhone or Mac: check those for
touch and for anything that looks off.

## Branches and going live

- **`main` is what's live.** Nothing is pushed to it directly: it only changes when a pull request from `staging` is merged. Merging into `main` deploys the site to GitHub Pages and the wrapper to every region server.
- **`staging` is the last check before live.** It only changes when a pull request from `test` is merged. There's no staging deployment, so this is where CI and a final review happen.
- **Work happens on `test`**, or on a feature branch off `test` that's merged back into it. Releases are made on `test` too; `commit.sh` / `commit.bat` refuse to run on `staging` or `main`.
- **Going live:** push `test` with its tag (`git push origin test --tags`), open a pull request into staging (`gh pr create --base staging --head test`), then once it's merged open one from staging into main (`gh pr create --base main --head staging`). Each needs CI to pass and is reviewed and merged by Leo.

## Versioning

This project uses [Date Versioning](https://datevers.ing). To release:

1. Add a `## vYY.MM.DD` entry at the top of `CHANGELOG.md`, with its sections in this order: Added, Changed, Fixed, Removed, Security, Deprecated.
2. Set `VERSION.md` to the same bare version (no `v`): today's **UTC** date as `YY.MM.DD`, or `YY.MM.DD-1`, `-2`… for later releases the same UTC day. Never a future date. Use UTC, not local time: just after midnight in the UK it is still the previous day in UTC.
3. Run `bash tests/version.sh`, `bash tests/site.sh` and `bash tests/sitemap.sh` (the last needs PHP and curl too).
4. Run `./commit.sh` (or `commit.bat` on Windows). It checks the version, commits and tags `vYY.MM.DD`, and never pushes.
5. Push `test` with its tag (`git push origin test --tags`) and open a pull request into `staging` (`gh pr create --base staging --head test`). Once it is merged, open one from `staging` into `main` (`gh pr create --base main --head staging`).

---

*Stux.Cloud is a part of the [Stux.Group](https://github.com/StuxGroup) brand of businesses.*
