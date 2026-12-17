# ach4q.github.io

Personal blog of **Achaq Mohammed Amine** (`ACH4Q`).

Cybersecurity notes: Active Directory, Windows, web, labs, and project writeups.

**Live:** <https://ach4q.github.io>

## Stack

[Chirpy](https://github.com/cotes2020/jekyll-theme-chirpy) theme on GitHub Pages.

## Important: Pages source

Prefer **Settings → Pages → Source → GitHub Actions** (workflow: `.github/workflows/pages-deploy.yml`).

If source is still **Deploy from a branch**, the repo includes a built static snapshot so the site stays usable. After switching to Actions, restore the liquid home page:

```bash
cp index.liquid.html index.html
```

Then push; Actions will rebuild from `_posts/` / `_config.yml`.

## Local run

```bash
bundle install
bundle exec jekyll s
```

Posts live in `_posts/`. Site config is `_config.yml`.
