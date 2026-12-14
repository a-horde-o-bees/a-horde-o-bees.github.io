# ahordeobees.com

The developer site for A Horde O Bees, at https://ahordeobees.com. Cloudflare publishes it from this repository on every push to `main`.

It is one static page with no build step: `index.html` lists the apps and links to their privacy policies. The page opens with a black band of honeycomb and bees; the bee, the honeycomb tile and the simplified bee used as the tab icon are served from `icons/` (`bee.svg`, `honeycomb-tile.svg`, `favicon.svg`), copied from `brand/`, which is not served. The typeface is hosted here (`fonts/`, SIL Open Font License) so the page loads nothing from other sites.

Each app has a card with its tagline, a link to its web app and a link to its Android testing group on Google Groups. To add an app, copy an `<article class="card">` block in `index.html`.

Each tagline appears once on the page, in its card's `<p class="short">`, and is a copy of `packaging/store/text/short-description.txt` in the app's repository, marked in `index.html` with `<!-- store-text ... -->` comments. `check-store-text.sh` compares the two, ignoring differences in spacing, and prints the difference when they disagree. It reads the app repositories from checkouts beside this one (`../time-alive`, `../hourglass-timer`, or the folders named in `TIME_ALIVE_DIR` and `HOURGLASS_TIMER_DIR`) or, without them, from their `main` branch on GitHub. Run it after changing a tagline in an app's store text or on this page; a new app also goes in its list. It is not served.

Google (Search Console, then Play Console) knows who owns the site from a record in the domain's DNS at Cloudflare, so nothing in this repository is needed for that. `googleeafc5c8cdebb3ee1.html` is the verification file from when the site was at a github.io address.

Cloudflare builds the copy at ahordeobees.com on every push to `main` (`wrangler.toml`; `.assetsignore` lists the files that are not part of the site). The two addresses always show the same page.
