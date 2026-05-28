# Sapkalflix White-Label Guide for Jellyfin Server

Reference document for re-applying the Sapkalflix branding after a Jellyfin (re)install on Windows.

Source icon pack: `D:\robot ico pack\` (Twemoji 🤖 favicon set — square icons only, no wide wordmark).
Server install root assumed: `A:\Program Files\Jellyfin\Server\`. Adjust paths if your install differs.

> Do NOT modify any `.dll`, `.exe`, or compiled webpack bundle (`*.bundle.js` / `*.chunk.js`). All changes below are limited to plain HTML/JSON/CSS/image files plus the server's admin Branding settings.

---

## Goals

1. Replace every Jellyfin logo/icon with the robot icon.
2. Change the browser tab title and PWA name from "Jellyfin" to "Sapkalflix".
3. Add a sidebar menu link "Request Media" → `https://req.rohansapkal.com` (Jellyseerr / Overseerr).
4. Overlay a "Sapkalflix" wordmark next to the small robot via Custom CSS, since the icon pack has no banner image.

---

## Step 0 — Backup

```powershell
Copy-Item "A:\Program Files\Jellyfin\Server\jellyfin-web" "A:\Program Files\Jellyfin\Server\jellyfin-web.bak" -Recurse
```

---

## Step 1 — Generate Missing Icon Sizes

The pack ships 16, 32, 180, 192, 512 — but Jellyfin needs 72, 114, 144 PNGs too. Generate them from the 512 PNG. With ImageMagick:

```powershell
$src = "D:\robot ico pack\android-chrome-512x512.png"
$dst = "D:\robot ico pack\generated"
New-Item -ItemType Directory -Force -Path $dst | Out-Null
magick $src -resize 72x72   "$dst\touchicon72.png"
magick $src -resize 114x114 "$dst\touchicon114.png"
magick $src -resize 144x144 "$dst\touchicon144.png"
```

Without ImageMagick, use this PowerShell-only fallback:

```powershell
Add-Type -AssemblyName System.Drawing
$src = "D:\robot ico pack\android-chrome-512x512.png"
$dst = "D:\robot ico pack\generated"
New-Item -ItemType Directory -Force -Path $dst | Out-Null
foreach ($size in 72,114,144) {
    $img = [System.Drawing.Image]::FromFile($src)
    $bmp = New-Object System.Drawing.Bitmap $size, $size
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.InterpolationMode = 'HighQualityBicubic'
    $g.DrawImage($img, 0, 0, $size, $size)
    $bmp.Save("$dst\touchicon$size.png", [System.Drawing.Imaging.ImageFormat]::Png)
    $g.Dispose(); $bmp.Dispose(); $img.Dispose()
}
```

---

## Step 2 — Replace Icon Files

All targets live under `A:\Program Files\Jellyfin\Server\jellyfin-web\`. Keep filenames identical so the HTML/CSS references still resolve.

| Target file (inside jellyfin-web\) | Source |
| --- | --- |
| `favicon.ico` | `D:\robot ico pack\favicon.ico` |
| `favicon.bc8d51405ec040305a87.ico` ⚠️ hash may differ on newer builds | `favicon.ico` |
| `bc8d51405ec040305a87.ico` (root duplicate) | `favicon.ico` |
| `favicon.png` | `favicon-32x32.png` |
| `touchicon.png` | `apple-touch-icon.png` |
| `touchicon.f5bbb798cb2c65908633.png` ⚠️ hash may differ | `apple-touch-icon.png` |
| `touchicon72.png` | generated 72 |
| `touchicon114.png` | generated 114 |
| `touchicon144.png` | generated 144 |
| `touchicon144.39209dd2362c0db7c673.png` ⚠️ hash may differ | generated 144 |
| `touchicon512.png` | `android-chrome-512x512.png` |
| `favicons\touchicon72.png` | generated 72 |
| `favicons\touchicon114.png` | generated 114 |
| `favicons\touchicon144.png` | generated 144 |
| `favicons\touchicon512.png` | `android-chrome-512x512.png` |
| `notificationicon.d6ecf2254db85ff3b545.png` ⚠️ hash may differ | `favicon-32x32.png` |
| `assets\img\banner-light.png` | `android-chrome-512x512.png` |
| `assets\img\banner-dark.png` | `android-chrome-512x512.png` |
| `assets\img\icon-transparent.png` | `android-chrome-512x512.png` |
| `banner-light.b113d4d1c6c07fcb73f0.png` ⚠️ hash may differ | `android-chrome-512x512.png` |
| `banner-dark.31011bc0c5e6acb07879.png` ⚠️ hash may differ | `android-chrome-512x512.png` |
| `icon-transparent.baba78f2a106d9baee83.png` ⚠️ hash may differ | `android-chrome-512x512.png` |

> **Hashed filenames** (the ones marked ⚠️) are produced by Webpack at build time and **change with every Jellyfin web update**. After a reinstall or update, open `A:\Program Files\Jellyfin\Server\jellyfin-web\index.html` and the CSS file `A:\Program Files\Jellyfin\Server\jellyfin-web\main.jellyfin.*.css` to find the current hashes, then update the table above.

PowerShell helper (run after editing `$pkg` if hashes differ):

```powershell
$pack = "D:\robot ico pack"
$gen  = "D:\robot ico pack\generated"
$web  = "A:\Program Files\Jellyfin\Server\jellyfin-web"

# Update the hashed names if Jellyfin has been updated since this guide was written.
$faviconHashed     = "favicon.bc8d51405ec040305a87.ico"
$touchiconHashed   = "touchicon.f5bbb798cb2c65908633.png"
$touchicon144Hash  = "touchicon144.39209dd2362c0db7c673.png"
$bannerLightHashed = "banner-light.b113d4d1c6c07fcb73f0.png"
$bannerDarkHashed  = "banner-dark.31011bc0c5e6acb07879.png"
$iconTransHashed   = "icon-transparent.baba78f2a106d9baee83.png"
$notifIconHashed   = "notificationicon.d6ecf2254db85ff3b545.png"

Copy-Item "$pack\favicon.ico"                  "$web\favicon.ico" -Force
Copy-Item "$pack\favicon.ico"                  "$web\$faviconHashed" -Force
Copy-Item "$pack\favicon.ico"                  "$web\bc8d51405ec040305a87.ico" -Force
Copy-Item "$pack\favicon-32x32.png"            "$web\favicon.png" -Force
Copy-Item "$pack\apple-touch-icon.png"         "$web\touchicon.png" -Force
Copy-Item "$pack\apple-touch-icon.png"         "$web\$touchiconHashed" -Force
Copy-Item "$gen\touchicon72.png"               "$web\touchicon72.png" -Force
Copy-Item "$gen\touchicon114.png"              "$web\touchicon114.png" -Force
Copy-Item "$gen\touchicon144.png"              "$web\touchicon144.png" -Force
Copy-Item "$gen\touchicon144.png"              "$web\$touchicon144Hash" -Force
Copy-Item "$pack\android-chrome-512x512.png"   "$web\touchicon512.png" -Force
Copy-Item "$gen\touchicon72.png"               "$web\favicons\touchicon72.png" -Force
Copy-Item "$gen\touchicon114.png"              "$web\favicons\touchicon114.png" -Force
Copy-Item "$gen\touchicon144.png"              "$web\favicons\touchicon144.png" -Force
Copy-Item "$pack\android-chrome-512x512.png"   "$web\favicons\touchicon512.png" -Force
Copy-Item "$pack\favicon-32x32.png"            "$web\$notifIconHashed" -Force
Copy-Item "$pack\android-chrome-512x512.png"   "$web\assets\img\banner-light.png" -Force
Copy-Item "$pack\android-chrome-512x512.png"   "$web\assets\img\banner-dark.png" -Force
Copy-Item "$pack\android-chrome-512x512.png"   "$web\assets\img\icon-transparent.png" -Force
Copy-Item "$pack\android-chrome-512x512.png"   "$web\$bannerLightHashed" -Force
Copy-Item "$pack\android-chrome-512x512.png"   "$web\$bannerDarkHashed" -Force
Copy-Item "$pack\android-chrome-512x512.png"   "$web\$iconTransHashed" -Force
```

iOS PWA splashes under `assets\splash\` are intentionally **not** replaced.

---

## Step 3 — Edit `index.html`

File: `A:\Program Files\Jellyfin\Server\jellyfin-web\index.html` (single line, plain HTML)

- `<title>Jellyfin</title>` → `<title>Sapkalflix</title>`
- `<meta name="application-name" content="Jellyfin">` → `<meta name="application-name" content="Sapkalflix">`
- `<link rel="manifest" href="manifest.json">` → `<link rel="manifest" href="manifest.json?v=2">`
  - **Bump the `v=N` every time `manifest.json` is edited.** This forces CDNs and browsers to re-fetch the manifest so PWA installs pick up the new name/icons immediately. (See the **Cache busting / Versioning** section at the bottom.)

---

## Step 4 — Edit `manifest.json`

File: `A:\Program Files\Jellyfin\Server\jellyfin-web\manifest.json`

```json
{
    "name": "Sapkalflix",
    "description": "Sapkalflix",
    "lang": "en-US",
    "short_name": "Sapkalflix",
    "start_url": "index.html#/home",
    "theme_color": "#101010",
    "background_color": "#101010",
    "display": "standalone",
    "icons": [
        { "sizes": "72x72",   "src": "favicons/touchicon72.png",  "type": "image/png" },
        { "sizes": "114x114", "src": "favicons/touchicon114.png", "type": "image/png" },
        { "sizes": "144x144", "src": "favicons/touchicon144.png", "type": "image/png" },
        { "sizes": "512x512", "src": "favicons/touchicon512.png", "type": "image/png" }
    ]
}
```

---

## Step 5 — Edit `config.json` (sidebar Seerr link)

File: `A:\Program Files\Jellyfin\Server\jellyfin-web\config.json`

Locate the `"menuLinks": []` line and replace it with:

```json
"menuLinks": [
    {
        "name": "Request Media",
        "url": "https://req.rohansapkal.com",
        "icon": "movie"
    }
],
```

The AppDrawer component reads this at startup and renders an external link in the sidebar that opens in a new tab (`target="_blank" rel="noopener noreferrer"`). `icon` is any Material Icons name; `"link"` is the default fallback.

---

## Step 6 — Apply Custom CSS in the Admin Dashboard

1. Log in to the Jellyfin web UI as an admin.
2. Go to **Dashboard → General → Branding**.
3. Paste the following into **Custom CSS** and click **Save**:

```css
/* ── Login splash ── */
.splashLogo {
    background-size: contain !important;
    background-repeat: no-repeat !important;
    background-position: center center !important;
    min-height: 80px;
}

/* ── Header / page title ──
   The original Jellyfin banner was a wide wordmark (text+logo in one image).
   We replaced it with a square icon, so the background overlaps the native
   "Sapkalflix" title text the app already renders.
   Fix: remove the background from the header element, then append the robot
   as a small inline image via ::after — sits to the right of the text. */
.pageTitleWithDefaultLogo {
    background-image: none !important;
}

.pageTitleWithDefaultLogo::after {
    content: "";
    display: inline-block;
    width: 1.4em;
    height: 1.4em;
    background-image: url("touchicon.png");
    background-size: contain;
    background-repeat: no-repeat;
    background-position: center;
    vertical-align: middle;
    margin-left: 0.4em;
    position: relative;
    top: -0.05em;
}
```

> **Why the original CSS overlapped:** `.pageTitleWithDefaultLogo` already renders the app name as text natively. The old approach kept the square robot as a CSS `background-image` (which sits behind/over that text) AND added `::after { content: "Sapkalflix" }` (a second copy of the text). The fix removes the background from the header element and uses `::after` only for the robot image.

4. (Optional) **Login Disclaimer**: `Welcome to **Sapkalflix**`
5. (Optional) Upload a custom splash via the **Splashscreen** field on the same page.

Branding settings persist server-side in `%PROGRAMDATA%\Jellyfin\Server\config\branding.xml` and survive Jellyfin web-client updates.

---

## Step 7 — Restart & Verify

> **Note:** Jellyfin on this machine is run manually (not as a Windows service). Start the executable directly — do not use `Restart-Service`.

Start Jellyfin, then open the site in a clean browser window (or Ctrl+F5) and confirm:

- [ ] Browser tab title says **Sapkalflix**.
- [ ] Tab favicon is the robot.
- [ ] Login page shows the robot with "Sapkalflix" beneath it.
- [ ] After login, the sidebar header shows the small robot + "Sapkalflix" wordmark.
- [ ] The sidebar contains a **Request Media** entry with a film-reel icon that opens `https://req.rohansapkal.com` in a new tab.
- [ ] Library browse and playback still work normally.
- [ ] (Optional) Installing the PWA shows "Sapkalflix" with the robot icon on the home screen / Start menu.

---

## PWA Customization Options

The Jellyfin web app can be installed as a PWA (Progressive Web App) on Android, iOS, and Windows. All PWA settings live in `jellyfin-web\manifest.json`.

### Re-installing the PWA after branding changes

The Android/iOS PWA caches icons and the manifest aggressively at install time. After updating icons or `manifest.json`, the old install still shows stale branding. To refresh:

1. **Uninstall** the old PWA from the Android home screen (long-press → Remove).
2. Open Chrome on Android → navigate to the Jellyfin URL → tap 3-dot menu → *Add to Home Screen* / *Install app*.
3. If icons still appear stale: Chrome → Settings → Site Settings → find the Jellyfin server → **Clear & Reset**, then reinstall.

### manifest.json options

| Field | Current value | What it controls |
| --- | --- | --- |
| `name` | `"Sapkalflix"` | Full app name shown on install dialog and Android app switcher |
| `short_name` | `"Sapkalflix"` | Short name shown under the home screen icon (keep under ~12 chars) |
| `theme_color` | `"#101010"` | Android toolbar / status bar color when the app is in the foreground |
| `background_color` | `"#101010"` | Splash screen background color behind the icon while the app loads |
| `display` | `"standalone"` | `standalone` = no browser chrome; `fullscreen` = full true fullscreen; `minimal-ui` = back/refresh buttons only |
| `shortcuts` | _(not set)_ | Long-press the home screen icon → quick-launch specific sections |
| `screenshots` | _(not set)_ | Shown in the Chrome "Install app" dialog on Android 12+ |

### Adding home-screen shortcuts (long-press menu)

Add a `"shortcuts"` array to `manifest.json` inside the top-level object:

```json
"shortcuts": [
    {
        "name": "Search",
        "url": "index.html#/search",
        "icons": [{ "src": "favicons/touchicon512.png", "sizes": "512x512" }]
    },
    {
        "name": "Movies",
        "url": "index.html#/movies",
        "icons": [{ "src": "favicons/touchicon512.png", "sizes": "512x512" }]
    },
    {
        "name": "Request Media",
        "url": "https://req.rohansapkal.com",
        "icons": [{ "src": "favicons/touchicon512.png", "sizes": "512x512" }]
    }
]
```

After editing, uninstall and reinstall the PWA on Android to pick up the change.

---

## Cache Busting / Versioning the References

The Jellyfin server is exposed publicly through a reverse proxy. When `manifest.json` or `config.json` are edited, the proxy and Android's Chrome can serve stale versions, causing symptoms like the PWA still installing as "Jellyfin" or the sidebar missing the Request Media link.

### How each file is loaded

| File | Loaded by | URL is in… | Can we version the URL? |
| --- | --- | --- | --- |
| `manifest.json` | `<link rel="manifest" href="manifest.json">` in `index.html` | plain HTML | ✅ Yes — bump `?v=N` |
| `config.json` | `fetch("config.json")` in `main.jellyfin.bundle.js` | minified bundle | ❌ Must use proxy cache headers |
| `index.html` itself | entry document | n/a | ❌ Bust proxy on edit |

### One-time setup: bypass-cache rules on the reverse proxy

Configure the reverse proxy to never cache these two JSON paths. Pick the section matching your proxy:

**Cloudflare** — Dashboard → domain → **Caching → Cache Rules → Create rule**:
- Match: `(http.request.uri.path eq "/web/config.json") or (http.request.uri.path eq "/web/manifest.json")`
- Cache eligibility: **Bypass cache**

**Nginx** — inside the Jellyfin `server { … }` block, above the catch-all `location /`:
```nginx
location = /web/config.json   { proxy_pass http://jellyfin-upstream; add_header Cache-Control "no-store, must-revalidate"; }
location = /web/manifest.json { proxy_pass http://jellyfin-upstream; add_header Cache-Control "no-store, must-revalidate"; }
```
Then `nginx -s reload`.

**Caddy**:
```caddy
@jellyfin-json path /web/config.json /web/manifest.json
header @jellyfin-json Cache-Control "no-store, must-revalidate"
```

### Change-management workflow

| When you edit… | Do this… |
| --- | --- |
| `manifest.json` | Bump `?v=N` → `?v=N+1` in `index.html`'s `<link rel="manifest">` |
| `config.json` | Nothing extra — proxy bypass-cache rule handles it |
| `index.html` itself | Purge the proxy cache for `/web/` or `/web/index.html` |

### One-time recovery: when Android shows stale branding

1. Hit `https://<domain>/web/manifest.json?nocache=1` and `https://<domain>/web/config.json?nocache=1` in Chrome on Android. If those return the new content but the un-busted URLs don't → proxy is caching → purge the proxy cache for those URLs.
2. On Android: Chrome → 3-dot menu → Settings → Site settings → All sites → Jellyfin domain → **Clear & reset**.
3. Long-press the old "Jellyfin" PWA on the home screen → **Uninstall**.
4. Reopen the Jellyfin URL in Chrome → 3-dot menu → **Install app**. The install dialog should now show **Sapkalflix** with the robot icon.

### Bundle hashes handle the rest

Everything else under `jellyfin-web\` (CSS, JS bundles, PNGs/ICOs with hashed filenames) already has webpack content-hashes baked in. Those filenames change on each Jellyfin build, so caches invalidate naturally — no extra versioning needed.

---

## What Survives a Jellyfin Update

| Change | Survives web update? | Notes |
| --- | --- | --- |
| Icon file replacements | ❌ | Re-run Step 2. |
| `index.html` edits | ❌ | Re-run Step 3. |
| `manifest.json` edits | ❌ | Re-run Step 4. |
| `config.json` menuLinks | ❌ | Re-run Step 5. |
| Custom CSS / Login Disclaimer / Splashscreen | ✅ | Stored in `branding.xml` outside `jellyfin-web`. |

After every Jellyfin web-client update, redo Steps 0–5 and re-check hashed filenames in `index.html` and `main.jellyfin.*.css`.

---

## What's Out of Scope

- The admin-dashboard "About" footer (lives in a minified webpack chunk).
- Server-side names in API responses, RSS feeds, DLNA/UPnP advertisement.
- The startup-error page (`ServerSetupApp\index.mstemplate.html`).
- Swagger/ReDoc API docs at `wwwroot\api-docs\`.

These still say "Jellyfin" and are intentionally untouched to avoid breaking the install.
