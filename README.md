# a-horde-o-bees.github.io

The developer site for A Horde O Bees, served by GitHub Pages at https://a-horde-o-bees.github.io and, from the same files, by Cloudflare at https://ahordeobees.com

It is one static page with no build step: `index.html` lists the apps and links to their privacy policies. The page opens with a black band of honeycomb and bees; the bee, the honeycomb tile and the simplified bee used as the tab icon are served from `icons/` (`bee.svg`, `honeycomb-tile.svg`, `favicon.svg`), copied from `brand/`, which is not served. The typeface is hosted here (`fonts/`, SIL Open Font License) so the page loads nothing from other sites.

To add an app, copy the `<a class="app">` block in `index.html`.

To prove ownership of this site to Google (Search Console, then Play Console), add the verification file Google provides to the top level of this repository and push to `main`.

Cloudflare builds the copy at ahordeobees.com on every push to `main` (`wrangler.toml`; `.assetsignore` lists the files that are not part of the site). The two addresses always show the same page.
