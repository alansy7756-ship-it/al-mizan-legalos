# ميزان القانوني — Netlify Deployment

This directory contains the configuration files for deploying the **ميزان القانوني** Flutter web app to [Netlify](https://netlify.com).

## Prerequisites

- The Flutter web build output must be generated under `yemen_legal_platform/build/web/`.
- Generate it with:
  ```bash
  cd yemen_legal_platform
  flutter build web
  ```

## Deploy Methods

### Method 1: Drag & Drop (Easiest)

1. Run `flutter build web` in the `yemen_legal_platform` directory.
2. Go to [app.netlify.com/drop](https://app.netlify.com/drop).
3. Drag the entire `website/` folder onto the browser.
4. Netlify automatically detects `netlify.toml` and publishes `build/web/`.

### Method 2: Netlify CLI

1. Install the Netlify CLI:
   ```bash
   npm install -g netlify-cli
   ```
2. Login to Netlify:
   ```bash
   netlify login
   ```
3. From the project root (`yemen_legal_platform`), run:
   ```bash
   netlify deploy --prod --dir ../website
   ```

### Method 3: Git + Continuous Deployment

1. Push the project to a Git provider (GitHub, GitLab, Bitbucket).
2. In Netlify Dashboard, click **Add new site** → **Import existing project**.
3. Connect your repository and set:
   - **Base directory:** `website`
   - **Publish directory:** `build/web`
   - **Build command:** `cd yemen_legal_platform && flutter build web`

## Files

| File              | Purpose                                              |
|-------------------|------------------------------------------------------|
| `netlify.toml`    | Netlify build config + SPA redirect rules            |
| `_redirects`      | Static redirects (fallback all routes to index.html) |
| `index.html`      | SEO-friendly Arabic landing page                     |
| `README.md`       | This file                                            |

## SPA Routing

Both `netlify.toml` and `_redirects` contain the same rule:
```
/* → /index.html (200)
```
This ensures that all routes (e.g. `/dashboard`, `/cases`) serve the Flutter app without 404 errors.

## Custom Domain (Optional)

1. Go to **Site settings** → **Domain management** → **Add custom domain**.
2. Follow Netlify's DNS instructions.
