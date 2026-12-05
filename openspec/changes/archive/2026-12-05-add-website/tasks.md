# Tasks

## 1. The page

- [x] 1.1 Copy the app icon and the six README screenshots (Inbox, Queue and Now Playing, light and dark) from `.github/readme/` to `docs/images/`. Verify: `ls docs/images` shows seven files.
- [x] 1.2 Write `docs/index.html` with its CSS inline, as the `website` spec describes: the hero with the "Coming soon to the App Store" button, the three screenshots in `<picture>` elements that switch on `prefers-color-scheme`, the five README paragraphs, and the footer links. No `<script>`, and no address outside the page's own folder apart from the footer links. Verify: `grep -c "<script" docs/index.html` prints 0, and `grep -oE '(src|href)="https?://[^"]+"' docs/index.html` lists only the footer links.
- [x] 1.3 Check the page in light and dark, at phone and desktop width, in a local browser. Verify: screenshots of the four cases, shown to the listener. Nothing scrolls sideways at 375 points, and text contrast is at least 4.5:1.

## 2. Docs and hosting

- [x] 2.1 `AGENTS.md`: a short rule that `docs/` is the website, its "What it does" paragraphs and App Store link follow the README in the same commit, and it loads nothing from other sites. `CONTRIBUTING.md`: one line on where the site lives. Verify: both files read correctly and use no em dashes.
- [x] 2.2 After the listener asks, turn on GitHub Pages for main, `/docs`. Verify: `gh api repos/oribarilan/casterr/pages` shows the source, and `oribarilan.github.io/casterr` loads the page.

## Workflow follow-up

- After Apple approves 1.0, `app-store-release` task 4.2 also swaps the site's button for Apple's badge with the store link.
- Later, for `casterr.oribi.sh`: add `docs/CNAME`, a DNS CNAME record to `oribarilan.github.io`, and the custom domain in the Pages settings.
