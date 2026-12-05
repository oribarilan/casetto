# Proposal

## Why

Casterr 1.0 is in App Review, and it has no home page. The listener wants one simple page that gets visitors to install the app, which `casterr.oribi.sh` can point to later. GitHub Pages hosts it free from the public repository.

This is a launch step after the App Store release, next to `app-store-release`. It changes nothing in the app.

## What Changes

- **A one-page site** in `docs/` on main, served by GitHub Pages at `oribarilan.github.io/casterr`. It has:
  - The app icon, the name, "Podcasts, not homework." and "Guilt-free, private, and open source."
  - An App Store button. It says "Coming soon to the App Store" until Apple approves 1.0. Then it becomes Apple's badge with the store link.
  - Inbox, Queue and Now Playing screenshots, in light or dark to match the visitor.
  - The README's five "What it does" paragraphs.
  - Links to GitHub, the privacy policy, support (GitHub issues) and the license.
- **Look:** Casterr's tangerine and cream, the system rounded font, light and dark.
- **Private like the app:** no JavaScript, no analytics, no web fonts, and nothing loaded from another site.
- **Turning on Pages** (main, `/docs`) is one repository settings change. The agent makes it only when the listener asks.

## Capabilities

### New Capabilities

- `website`: Casterr's public web page: what it shows, how it looks, where it is hosted, and what it must not load.

### Modified Capabilities

None.

## Out of scope

- The custom domain. Later, `casterr.oribi.sh` needs a `docs/CNAME` file and a DNS record at the domain host.
- More pages, a blog, a newsletter, analytics or a contact form.
- Hosting the privacy policy and support on the site. They stay on GitHub.
- An app version bump. The app doesn't change.

## Impact

- New: `docs/index.html` and `docs/images/` (the icon and six screenshots copied from `.github/readme/`).
- GitHub: Pages turned on for main, `/docs`.
- Later, with `app-store-release` task 4.2: the App Store button gets the store link at the same time as the README.
