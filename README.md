# Ticker Test

A daily stock-market game by Mini Quest. A real company's chart plays out in 30 seconds with its name hidden. Hold to own it, let go to sell, and see whether you beat just holding on.

- `index.html` is the whole game (US prices, 1993 to 2018, Yahoo Finance via PyPortfolioOpt's test data), plus the iPhone web app manifest, icons, offline service worker and link-preview image.
- `wrangler.jsonc`: deploys this folder as the Cloudflare Worker `tickertest` (static assets, no build step).
- `counter-schema.sql`: the optional anonymous player counter. Not deployed (`.assetsignore` keeps it, this README and the config off the site).

Built from the Mini Quest source with `site/build_site.py`; edit there, not here.
