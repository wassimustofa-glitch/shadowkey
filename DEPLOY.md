# ShadowKey — Public Deploy Guide

## Default passwords (CHANGE THESE before going public)

Open `auth.js` and replace the two SHA-256 hashes.

| Role | Default pass | Hash |
|------|-------------|------|
| admin | `admin123` | `240be518...c720a9` |
| user  | `user123`  | `e606e38b...b4446`  |

To generate a new hash, open DevTools in any browser on the site and run:

```js
await AuroraAuth.hash('MyNewPassword')
```

Paste the resulting hex string into `AUTH_CREDENTIALS` in `auth.js`.

## Deploy to GitHub Pages (free, public URL)

From `C:\Users\wassi\Desktop\AI\codex\keylogger_site`:

```bash
git init
git add index.html login.html style.css script.js auth.js
git commit -m "ShadowKey dashboard + login"
git branch -M main
git remote add origin https://github.com/<you>/shadowkey.git
git push -u origin main
```

Then on GitHub:

1. Repo → **Settings** → **Pages**
2. Source: `main` branch, folder `/ (root)`
3. Save. Live URL appears within 1–2 min: `https://<you>.github.io/shadowkey/`

## Alternatives (one-click drag-and-drop)

- **Netlify Drop** — https://app.netlify.com/drop (drag the folder)
- **Vercel** — `npx vercel` from the folder
- **Cloudflare Pages** — connect the repo

## Important caveat

The aurora agent streams over `ws://127.0.0.1:8765` — that is **your local machine only**.

- When **you** open the site in a browser **on your PC** → dashboard goes **LIVE** and shows real keystrokes.
- When **anyone else** opens the public URL → they see the dashboard in **DEMO / OFFLINE** mode. Their browser cannot reach your localhost, so no real data ever leaves your PC. This is by design.

If the public site is served over **https**, browsers block `ws://` (mixed-content). The dashboard then stays in demo mode even for you — use the local file (`file://` or a localhost server) for the live view, and keep the public GitHub Pages URL for the "showcase" view.

## Role behaviour

| Feature | admin | user |
|--------|:-----:|:----:|
| View feed / stats / analytics | ✔ | ✔ |
| Read docs / sessions / changelog | ✔ | ✔ |
| Settings modal | ✔ | — |
| Start / activate monitor | ✔ | — |
| Clear feed (button + Ctrl+K) | ✔ | — |
| Offline banner COPY / RETRY | ✔ | — |
| Export `.log` | ✔ | — |

## Security disclaimer

This is **client-side** authentication. Anyone can view-source the page and read the hashes. It is a **viewing gate**, not real security. If you need hard access control, put the site behind:

- Cloudflare Access (free tier exists)
- Netlify password-protected sites (paid)
- A tiny Node/Express auth server

For a personal dashboard that just keeps casual visitors out, the current setup is fine.
