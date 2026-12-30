# whitelabel-jellyfin

Gives a Jellyfin server in Docker your own name, icons and menu links, and puts them back by itself after every update.

Jellyfin's web client is part of the Docker image. Whatever you change in it is gone as soon as the container is recreated. Here a
small script runs after every start and does it again. Made for my own server "Sapkalflix" and tested with Jellyfin 12.4.

| Changed | Where it shows |
|---|---|
| Name | browser tab, and the app people install from the browser |
| Icons | tab, home screen, login page, header, notifications |
| Links in the menu | for example "Request Media" for Seerr. At the top on a wide screen, in the side menu on a phone |
| Menu always up to date | people see a new link the next time they open Jellyfin, without clearing their cache |

## Setting it up
You need the official `jellyfin/jellyfin` image and Docker Compose 2.30 or newer (`docker compose version`).

1. Put this repository next to your `compose.yaml`:
   ```
   git clone https://github.com/sapkalrohan/whitelabel-jellyfin.git
   ```
2. Add the volume and the `post_start` part from [`compose.example.yaml`](compose.example.yaml) to your Jellyfin service, with your name and links.
3. Recreate the container: `docker compose up -d`
4. In Jellyfin, set the **server name** (Dashboard → General) to the same name. After signing in, the header shows that one.
5. In Dashboard → Branding, paste [`custom.css`](custom.css) as **Custom CSS**. It makes room for a square icon.

Steps 4 and 5 are needed once. Jellyfin keeps them in its own settings.

To see whether it worked:
```
docker compose exec jellyfin grep -o '<title>[^<]*' /jellyfin/jellyfin-web/index.html
```
What the script itself says doesn't appear in `docker logs`.

## Settings
| Setting | What it is |
|---|---|
| `BRAND` | your name. Without it the script does nothing |
| `MENU_LINKS` | one link per line: `Name \| https://address \| icon`. The icon is a [Material Icons](https://fonts.google.com/icons) name, `link` if left out |
| `ICONS` | folder with the icons in the container. Default `/branding/icons` |
| `WEB` | folder of the web client. Default `/jellyfin/jellyfin-web` |

After changing a setting, `docker compose up -d` recreates the container and applies it. A plain restart doesn't.
Links you put into `config.json` yourself are left alone.

## Your own icons
Replace the files in `icons/` and keep their names, then recreate the container (`docker compose up -d --force-recreate jellyfin`).
From one square picture of at least 512 pixels, with ImageMagick:
```
cd icons
magick logo.png -resize 512x512 android-chrome-512x512.png
magick logo.png -resize 180x180 apple-touch-icon.png
magick logo.png -resize 32x32   favicon-32x32.png
for s in 72 114 144; do magick logo.png -resize ${s}x$s touchicon$s.png; done
magick logo.png -define icon:auto-resize=48,32,16 favicon.ico
```

## What stays "Jellyfin"
- The apps for phones and TVs keep their own name and icon.
- The dashboard's "About" text, the API, DLNA, and the start pictures for apps installed from Safari on an iPhone.
- An app that was installed from the browser before the change keeps the old name until it is installed again.

## Good to know
- **It can't stop Jellyfin from starting.** Files that aren't there are skipped. After a big Jellyfin update, have a look whether a logo is back.
- **It runs as root in the container,** because the web client's files belong to root. It only touches html, json, png and ico files.
- **Why the menu was old:** Jellyfin sends `config.json` without caching rules, so browsers keep it for hours or days. `index.html` is always
  fetched fresh, so the script adds one line there that asks for `config.json` under a new address on every load.
- **Behind a proxy that caches** (for example Cloudflare with a "cache everything" rule), leave out `/web/index.html`, `/web/manifest.json` and
  `/web/config.json`.
- **Jellyfin on Windows:** the old guide is in [`windows/`](windows/runbook.md). It isn't updated any more.

## License and credits
The script, the CSS and the texts are under the [MIT license](LICENSE). The icons aren't: the robot is from [Twemoji](https://github.com/twitter/twemoji) (`1f916.svg`), copyright 2020 Twitter, Inc and other contributors,
[CC-BY 4.0](https://creativecommons.org/licenses/by/4.0/), made into icons in several sizes.
If you use them, keep that credit. Details: [`icons/about.txt`](icons/about.txt).
This project isn't part of Jellyfin.
