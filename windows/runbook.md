> **Old.** This is how it was done with Jellyfin on Windows, until August 2026. It is kept for people who still run it that way and isn't
> updated any more. With Docker, use the [README](../README.md): there it happens by itself. The icons are in `../icons/` now.

# Sapkalflix Runbook — Jellyfin White-Label Operations

> Operational reference for maintaining the Sapkalflix branding on the Jellyfin server.
> Use the **Quick Start** section after any Jellyfin update. Use **Routine Tasks** for ongoing edits. Use **Troubleshooting** when something looks wrong.

---

## 0. Environment Facts (read once, keep in mind)

| Fact | Value |
| --- | --- |
| Install path | `A:\Program Files\Jellyfin\Server\` |
| Web client root | `A:\Program Files\Jellyfin\Server\jellyfin-web\` |
| Server-side branding config | `%PROGRAMDATA%\Jellyfin\Server\config\branding.xml` |
| Run mode | **Manual** — user launches the .exe; **not** a Windows service. Never use `Restart-Service` |
| Public access | Public domain via a reverse proxy (Cloudflare / Nginx / Caddy / Traefik — set up by user) |
| Icon source | `D:\robot ico pack\` (Twemoji robot — square icons only) |
| Pre-generated sizes | `D:\robot ico pack\generated\touchicon{72,114,144}.png` |
| Brand name (tab + PWA) | **Sapkalflix** |
| External sidebar link | `https://requests.example.com` (Jellyseerr) |

**Constraint:** Do not modify `.dll`, `.exe`, or webpack bundles (`*.bundle.js`, `*.chunk.js`). All changes are limited to plain HTML/JSON/CSS/image files + admin Branding.

---

## 1. Quick Start — "I Just Updated Jellyfin, Restore Sapkalflix"

A Jellyfin MSI update **overwrites the entire `jellyfin-web\` folder** but preserves `branding.xml` (Custom CSS, Login Disclaimer, Splashscreen) outside it.

Do all of this in order:

### 1.1 Verify hashed filenames are unchanged (1 minute)

Open `A:\Program Files\Jellyfin\Server\jellyfin-web\index.html` and check that these strings still appear:
- `touchicon.f5bbb798cb2c65908633.png`
- `favicon.bc8d51405ec040305a87.ico`
- `touchicon144.39209dd2362c0db7c673.png`

And that this file exists: `banner-light.b113d4d1c6c07fcb73f0.png` in `jellyfin-web\`.

- If all present → hashes unchanged; **proceed to 1.2**.
- If any changed → see Section 7 ("Hashed filename drift") to discover new hashes and update the script in 1.2.

### 1.2 Run the re-apply script (PowerShell, as admin)

```powershell
# === Sapkalflix re-apply ===
$pack = "D:\robot ico pack"
$gen  = "D:\robot ico pack\generated"
$web  = "A:\Program Files\Jellyfin\Server\jellyfin-web"

# Regenerate 72/114/144 sizes if missing
if (-not (Test-Path "$gen\touchicon72.png")) {
    Add-Type -AssemblyName System.Drawing
    New-Item -ItemType Directory -Force -Path $gen | Out-Null
    foreach ($size in 72,114,144) {
        $img = [System.Drawing.Image]::FromFile("$pack\android-chrome-192x192.png")
        $bmp = New-Object System.Drawing.Bitmap $size, $size
        $g   = [System.Drawing.Graphics]::FromImage($bmp)
        $g.InterpolationMode = 'HighQualityBicubic'
        $g.DrawImage($img, 0, 0, $size, $size)
        $bmp.Save("$gen\touchicon$size.png", [System.Drawing.Imaging.ImageFormat]::Png)
        $g.Dispose(); $bmp.Dispose(); $img.Dispose()
    }
}

# === Hashed filenames (update if Section 1.1 showed drift) ===
$h = @{
    favicon       = "favicon.bc8d51405ec040305a87.ico"
    touchicon180  = "touchicon.f5bbb798cb2c65908633.png"
    touchicon144H = "touchicon144.39209dd2362c0db7c673.png"
    bannerLight   = "banner-light.b113d4d1c6c07fcb73f0.png"
    bannerDark    = "banner-dark.31011bc0c5e6acb07879.png"
    iconTrans     = "icon-transparent.baba78f2a106d9baee83.png"
    notifIcon     = "notificationicon.d6ecf2254db85ff3b545.png"
}

$copies = @(
    @{ Src="$pack\favicon.ico";                  Dst="$web\favicon.ico" },
    @{ Src="$pack\favicon.ico";                  Dst="$web\$($h.favicon)" },
    @{ Src="$pack\favicon.ico";                  Dst="$web\bc8d51405ec040305a87.ico" },
    @{ Src="$pack\favicon-32x32.png";            Dst="$web\favicon.png" },
    @{ Src="$pack\apple-touch-icon.png";         Dst="$web\touchicon.png" },
    @{ Src="$pack\apple-touch-icon.png";         Dst="$web\$($h.touchicon180)" },
    @{ Src="$gen\touchicon72.png";               Dst="$web\touchicon72.png" },
    @{ Src="$gen\touchicon114.png";              Dst="$web\touchicon114.png" },
    @{ Src="$gen\touchicon144.png";              Dst="$web\touchicon144.png" },
    @{ Src="$gen\touchicon144.png";              Dst="$web\$($h.touchicon144H)" },
    @{ Src="$pack\android-chrome-512x512.png";   Dst="$web\touchicon512.png" },
    @{ Src="$gen\touchicon72.png";               Dst="$web\favicons\touchicon72.png" },
    @{ Src="$gen\touchicon114.png";              Dst="$web\favicons\touchicon114.png" },
    @{ Src="$gen\touchicon144.png";              Dst="$web\favicons\touchicon144.png" },
    @{ Src="$pack\android-chrome-512x512.png";   Dst="$web\favicons\touchicon512.png" },
    @{ Src="$pack\favicon-32x32.png";            Dst="$web\$($h.notifIcon)" },
    @{ Src="$pack\android-chrome-512x512.png";   Dst="$web\assets\img\banner-light.png" },
    @{ Src="$pack\android-chrome-512x512.png";   Dst="$web\assets\img\banner-dark.png" },
    @{ Src="$pack\android-chrome-512x512.png";   Dst="$web\assets\img\icon-transparent.png" },
    @{ Src="$pack\android-chrome-512x512.png";   Dst="$web\$($h.bannerLight)" },
    @{ Src="$pack\android-chrome-512x512.png";   Dst="$web\$($h.bannerDark)" },
    @{ Src="$pack\android-chrome-512x512.png";   Dst="$web\$($h.iconTrans)" }
)
foreach ($c in $copies) { Copy-Item $c.Src $c.Dst -Force }

# === Text-file edits ===
# Use a version number that's higher than the last one applied (e.g. bump v=3 -> v=4).
$manifestVersion = 4

$idx = "$web\index.html"
(Get-Content $idx -Raw) `
    -replace '<title>Jellyfin</title>', '<title>Sapkalflix</title>' `
    -replace 'name="application-name" content="Jellyfin"', 'name="application-name" content="Sapkalflix"' `
    -replace 'href="manifest\.json(\?v=\d+)?"', "href=`"manifest.json?v=$manifestVersion`"" `
    | Set-Content $idx -NoNewline -Encoding utf8

$mf = "$web\manifest.json"
(Get-Content $mf -Raw) `
    -replace '"name": "Jellyfin"', '"name": "Sapkalflix"' `
    -replace '"short_name": "Jellyfin"', '"short_name": "Sapkalflix"' `
    -replace '"description": "The Free Software Media System"', '"description": "Sapkalflix"' `
    | Set-Content $mf -NoNewline -Encoding utf8

$cfg = "$web\config.json"
(Get-Content $cfg -Raw) -replace '"menuLinks":\s*\[\s*\]', @'
"menuLinks": [
    {
      "name": "Request Media",
      "url": "https://requests.example.com",
      "icon": "movie"
    }
  ]
'@ | Set-Content $cfg -NoNewline -Encoding utf8

Write-Host "Re-applied $($copies.Count) icons + 3 text files. Restart Jellyfin manually next."
```

### 1.3 Restart Jellyfin manually

Close the Jellyfin tray/console and re-launch the `.exe`. (Not a service — `Restart-Service` will fail.)

### 1.4 Purge reverse proxy cache

For these three URLs:
- `https://<your-jellyfin-domain>/web/index.html`
- `https://<your-jellyfin-domain>/web/manifest.json`
- `https://<your-jellyfin-domain>/web/config.json`

(If the one-time hardening from Section 6 is in place, only `/web/index.html` strictly needs a purge — the other two are already set to bypass cache.)

### 1.5 Verify Custom CSS survived

Open the site → log in as admin → **Dashboard → General → Branding** → confirm the Custom CSS block (Section 4) is still there. If empty for some reason, paste it back and Save.

### 1.6 Refresh clients

- **Desktop**: Ctrl+F5 on the Jellyfin page.
- **Android**: Section 8 (clear site data + reinstall PWA). Only needed if mobile still looks stale after the proxy purge.

---

## 2. Sapkalflix Target State (what "correctly applied" looks like)

### 2.1 `index.html` — three edited tokens

| Find | Replace with |
| --- | --- |
| `<title>Jellyfin</title>` | `<title>Sapkalflix</title>` |
| `name="application-name" content="Jellyfin"` | `name="application-name" content="Sapkalflix"` |
| `href="manifest.json"` (or `href="manifest.json?v=N"`) | `href="manifest.json?v=N+1"` — **bump N on every manifest edit** |

### 2.2 `manifest.json` — full target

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

### 2.3 `config.json` — menuLinks block

```json
"menuLinks": [
    {
      "name": "Request Media",
      "url": "https://requests.example.com",
      "icon": "movie"
    }
],
```

(Material Icons name; `"link"` is the default fallback. The drawer renders external links with `target="_blank" rel="noopener noreferrer"`.)

### 2.4 Admin Dashboard → Branding → Custom CSS

```css
/* Login splash */
.splashLogo {
    background-size: contain !important;
    background-repeat: no-repeat !important;
    background-position: center center !important;
    min-height: 80px;
}

/* Header / page title — the original Jellyfin banner was a wide wordmark.
   We replaced it with a square icon, so we hide the background on the
   header element (which would overlap the native "Sapkalflix" title text)
   and append a small inline robot via ::after. */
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

(Optional) **Login Disclaimer**: `Welcome to **Sapkalflix**`

---

## 3. Architecture: How Each File Loads (the reason behind the rules)

| File | Loaded by | URL is in | Versionable URL? |
| --- | --- | --- | --- |
| `index.html` | direct (entry document) | n/a | No — purge proxy on edit |
| `manifest.json` | `<link rel="manifest" href="…">` in `index.html` | plain HTML | **Yes** — `?v=N`, bump on edit |
| `config.json` | `fetch("config.json")` inside `main.jellyfin.bundle.js` | minified webpack bundle | No — control via proxy cache headers |
| favicon / touchicon / banner PNGs | `<link>` in `index.html`, CSS `url()` in `main.jellyfin.*.css` | hashed filenames (webpack content-hash) | **Yes** — automatically; filenames change on Jellyfin update |
| Custom CSS / Login Disclaimer | injected by Jellyfin server from `branding.xml` | server-side | n/a — survives updates |
| `serviceworker.js` | registered by main bundle | minified, **notifications only** | n/a — does NOT cache assets, never the culprit |

---

## 4. File Replacements (Icon Pack → jellyfin-web)

All paths relative to `A:\Program Files\Jellyfin\Server\jellyfin-web\`:

| Target file | Source from `D:\robot ico pack\` |
| --- | --- |
| `favicon.ico` | `favicon.ico` |
| `favicon.<hash>.ico` (in index.html) | `favicon.ico` |
| `<hash>.ico` (root duplicate) | `favicon.ico` |
| `favicon.png` | `favicon-32x32.png` |
| `touchicon.png` | `apple-touch-icon.png` |
| `touchicon.<hash>.png` (apple-touch-icon ref in index.html) | `apple-touch-icon.png` |
| `touchicon72.png` | `generated\touchicon72.png` |
| `touchicon114.png` | `generated\touchicon114.png` |
| `touchicon144.png` | `generated\touchicon144.png` |
| `touchicon144.<hash>.png` (msapplication-TileImage ref) | `generated\touchicon144.png` |
| `touchicon512.png` | `android-chrome-512x512.png` |
| `favicons\touchicon{72,114,144,512}.png` (PWA manifest icons) | same as above |
| `notificationicon.<hash>.png` | `favicon-32x32.png` |
| `assets\img\banner-{light,dark}.png` | `android-chrome-512x512.png` |
| `assets\img\icon-transparent.png` | `android-chrome-512x512.png` |
| `banner-light.<hash>.png` (CSS-referenced) | `android-chrome-512x512.png` |
| `banner-dark.<hash>.png` | `android-chrome-512x512.png` |
| `icon-transparent.<hash>.png` | `android-chrome-512x512.png` |

iOS PWA splashes under `assets\splash\` are intentionally **not** replaced (only affects iOS PWA install).

---

## 5. Routine Tasks

### Task A — Edit `manifest.json` (PWA name, theme color, shortcuts)
1. Edit `A:\Program Files\Jellyfin\Server\jellyfin-web\manifest.json`.
2. **Bump `?v=N` in `index.html`** (find `<link rel="manifest" href="manifest.json?v=N">`, increment N).
3. If proxy hardening (Section 6) is not in place: purge proxy cache for `/web/manifest.json` and `/web/index.html`.
4. On Android: uninstall + reinstall the PWA (manifest snapshot is taken at install time).

### Task B — Edit sidebar links (`config.json` → `menuLinks`)
1. Edit `menuLinks` array. Keep JSON valid.
2. If proxy hardening (Section 6) is not in place: purge proxy cache for `/web/config.json`.
3. Restart Jellyfin manually (optional but a clean way to be sure the server isn't serving from any in-memory state — usually not needed).
4. Hard-refresh browser; on Android: clear site data if it lingers.

### Task C — Tweak cosmetics via Custom CSS
1. Dashboard → General → Branding → edit Custom CSS → Save.
2. Hard-refresh browser. No restart, no file edits, no proxy purge. Survives Jellyfin updates.

### Task D — Add a new icon variant or splash
1. Drop the source PNG into `D:\robot ico pack\` (or generate from the 512 with the snippet in 1.2).
2. Add a `Copy-Item` line to the re-apply script for the corresponding `jellyfin-web\` path.

### Task E — Change brand name from "Sapkalflix" to something else
1. Update Section 2.1 (the three `index.html` tokens), 2.2 (`manifest.json` name fields), 2.4 (Custom CSS `::after` no longer needed if you change the actual title element — but Sapkalflix's header text is rendered natively from the server, so the CSS only adds the robot icon).
2. In Section 1.2's script, search-replace the literal `"Sapkalflix"` strings to the new name.

---

## 6. One-Time Reverse Proxy Hardening

Set bypass-cache rules so the edge always fetches fresh from Jellyfin for the small JSON files. This eliminates the proxy-purge step from Tasks A and B.

### Cloudflare
Dashboard → domain → **Caching → Cache Rules → Create rule**:
- Match: `(http.request.uri.path eq "/web/config.json") or (http.request.uri.path eq "/web/manifest.json")`
- Cache eligibility: **Bypass cache**

### Nginx
Inside the Jellyfin `server { … }` block, above the catch-all `location /`:
```nginx
location = /web/config.json   { proxy_pass http://jellyfin-upstream; add_header Cache-Control "no-store, must-revalidate"; }
location = /web/manifest.json { proxy_pass http://jellyfin-upstream; add_header Cache-Control "no-store, must-revalidate"; }
```
Then `nginx -s reload`.

### Caddy
```caddy
@jellyfin-json path /web/config.json /web/manifest.json
header @jellyfin-json Cache-Control "no-store, must-revalidate"
```

### Why not /web/index.html too?
You can — same rule pattern. But `index.html` changes rarely and is small; purging once per edit is fine.

---

## 7. Hashed Filename Drift (when Jellyfin web is rebuilt)

Webpack content-hashes the asset filenames. Major Jellyfin updates may change these hashes; the runbook's script has them hard-coded. To detect and update:

### Detect

1. Open `A:\Program Files\Jellyfin\Server\jellyfin-web\index.html` — grep these `href`/`content` attributes:
   - `apple-touch-icon` sizes 180x180 → `touchicon.<HASH>.png`
   - `shortcut icon` → `favicon.<HASH>.ico`
   - `msapplication-TileImage` → `touchicon144.<HASH>.png`
2. Look at the main CSS filename: `<link href="main.jellyfin.<HASH>.css">`. Open that CSS and grep `background-image:url(banner-light.<HASH>.png)` and `(icon-transparent.<HASH>.png)`.
3. List the root of `jellyfin-web\` for `notificationicon.<HASH>.png`, `banner-dark.<HASH>.png`.

### Update

In Section 1.2's script, replace the values in the `$h` hashtable with the new hashes you discovered. Save the runbook so future-you starts from the latest known-good set.

---

## 8. Android PWA Refresh (after branding edits)

The Android PWA snapshots the manifest at install time. Branding/icon edits won't show up in an already-installed PWA without these steps:

1. **Sanity-check fresh content** — visit `https://<domain>/web/manifest.json?nocache=1` and `…/config.json?nocache=1` in Chrome on Android. Both must show updated content.
   - If they don't → proxy is stale → purge proxy cache (Section 1.4).
2. **Clear Chrome site data**: Chrome → 3-dot menu → Settings → Site settings → All sites → find the Jellyfin domain → **Clear & reset**.
3. **Uninstall the old PWA**: long-press the Jellyfin/Sapkalflix icon on the home screen → **Uninstall**.
4. **Reinstall**: open the URL in Chrome → 3-dot menu → **Install app**. Dialog should preview **Sapkalflix** + robot icon.

---

## 9. Troubleshooting Decision Tree

| Symptom | First check | Fix |
| --- | --- | --- |
| Tab still says "Jellyfin" | `<title>` token in `index.html` | Re-apply Section 2.1; hard-refresh; purge proxy `/web/index.html` |
| PWA installs as "Jellyfin" | `manifest.json` on disk + `?v=N` in `index.html` | Bump `?v=N`; clear Android site data; uninstall + reinstall PWA (Section 8) |
| Sidebar missing "Request Media" | `menuLinks` in `config.json` on disk | Re-apply Section 2.3; purge proxy `/web/config.json`; clear browser cache |
| Header has robot **overlapping** "Sapkalflix" text | Custom CSS in Dashboard → Branding | Re-apply Section 2.4 (look for the `background-image: none !important` line) |
| Banner shows old Jellyfin logo | Hashed banner PNG filenames in CSS | Section 7 — detect new hashes, update script, re-run |
| Android shows stale content after edits | Proxy + Chrome cache | Section 8 — both layers need flushing |
| `Restart-Service JellyfinServer` fails | Run mode (it's manual, not a service) | Just close + re-launch the .exe |
| Service worker holding old assets? | `serviceworker.js` content | Not the culprit — Jellyfin's SW only handles notification clicks |

---

## 10. What Survives What

| Change type | Survives Jellyfin update? | Where stored |
| --- | --- | --- |
| Icon file replacements | ❌ | `jellyfin-web\` — wiped by MSI |
| `index.html` edits | ❌ | `jellyfin-web\` |
| `manifest.json` edits | ❌ | `jellyfin-web\` |
| `config.json` menuLinks | ❌ | `jellyfin-web\` |
| Admin **Custom CSS** | ✅ | `%PROGRAMDATA%\Jellyfin\Server\config\branding.xml` |
| Admin **Login Disclaimer** | ✅ | same as above |
| Admin **Splashscreen** upload | ✅ | same as above |
| Reverse proxy cache rules | ✅ | external (your proxy config) |

---

## 11. Out of Scope (intentionally left as "Jellyfin")

Touching these requires editing minified bundles or compiled server code — explicitly off-limits.

- Admin dashboard "About" footer (in a chunk JS).
- Server-side names: API responses, RSS feeds, DLNA/UPnP advertisement.
- Startup error page (`ServerSetupApp\index.mstemplate.html`) — only visible on boot failure.
- Swagger / ReDoc API docs at `wwwroot\api-docs\`.
- iOS PWA splash screens (`assets\splash\*.png`) — have "Jellyfin" rendered into them; only affect iOS PWA installs.

---

## 12. File Locations Cheat Sheet

| What | Where |
| --- | --- |
| This runbook | `D:\robot ico pack\runbook.md` |
| Older verbose guide | `D:\robot ico pack\whitelabel.md` (superseded by this runbook; keep or delete) |
| Source icon pack | `D:\robot ico pack\` |
| Pre-generated 72/114/144 robot icons | `D:\robot ico pack\generated\` |
| Jellyfin install | `A:\Program Files\Jellyfin\Server\` |
| Jellyfin web client (gets wiped on update) | `A:\Program Files\Jellyfin\Server\jellyfin-web\` |
| Pre-edit backup (made once before first edit) | `A:\Program Files\Jellyfin\Server\jellyfin-web.bak\` |
| Branding settings (survives updates) | `%PROGRAMDATA%\Jellyfin\Server\config\branding.xml` |
