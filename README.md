# Ticker Times

A daily stock-market game by Mini Quest. A real company's chart plays out in about 40 seconds with its name hidden, while real news from the time breaks. Hold to own it, let go to sell, and see whether you beat just holding on.

- `index.html` is the whole game (US prices, 1993 to 2018), plus the iPhone web app manifest, icons, offline service worker and link-preview image.
- `news.json`: the news dataset (date, company, headline in our own words, summary, type, source link, and the price move 1, 5, 21 and 63 trading days later, beside the S&P 500's).
- `wrangler.jsonc`: deploys this folder as the Cloudflare Worker `tickertest` (static assets, no build step).
- `counter-schema.sql`: the optional anonymous player counter. Not deployed (`.assetsignore` keeps it, this README, the notices and the config off the site).
- `THIRD_PARTY_NOTICES.md`: licences for the price data and the fonts.

Built from the Mini Quest source with `site/build_site.py`; edit there, not here.
