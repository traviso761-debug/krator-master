# host/

The LAN site server for Krator. It serves the Krator Worlds gallery and nothing else. Nothing needs the internet:
three.js is served locally.

The gallery is the older three.js version of Krator. Godot is the only target since 2026-12-15 (`godot/`,
`GODOT-PLAN.md`); the owner keeps the gallery running as a reference while the port goes on
(2026-12-24).

**To set it up and run it (Windows, Linux or macOS), read [HOSTING.md](HOSTING.md).** This file is the maintainers'
reference.

## The rule

The dependency runs one way: `host/` reads Krator's **built** pages. Nothing a world is
built from (`settlements/`, `kits/`, `biomes/`, `core/`) may name `host/` or the Menagerie.
`python3 tools/check_insulation.py` enforces this. Krator code you want from the Menagerie (its controls or flight
model, say) is vendored into a build like any other shared fragment, converted to fragment form and listed for
`build.py --vendor-check`. It is never imported from `host/`.

## Site map

| URL | What |
|---|---|
| `/` | the Krator Worlds gallery (also `/krator-worlds`) |
| `/worlds/<slug>.html` | each gallery page; `/worlds/three.min.js` is the r128 build they all load |
| `/voth` | Krator's Voth (also `/voth.html`, `/cantons`). |
| `/share` | the address other devices use, with a QR code (also `/phone`; `?page=/worlds/<slug>.html` shares one world) |
| `/address.json` | that address, as `sitectl` found it on this computer (generated; read by `/share`) |
| `/healthz` | returns `ok` |

## Files

| File | Committed | What |
|---|---|---|
| `krator.toml` | yes | the hand-written config: server settings and Krator's routes |
| `sync.py` | yes | writes `site.toml` from `krator.toml` |
| `server.py` | yes | the web server. It began as the Menagerie's; the two copies are now independent |
| `sitectl` | yes | adapted from the Menagerie's: the systemd user service `krator` (Linux) |
| `sitectl.py` | yes | the same commands without systemd, for any system: `setup`, `serve`, `update`, … |
| `sitectl.bat` | yes | Windows: finds Python 3.11+ and runs `sitectl.py`. Kept CRLF by `.gitattributes` |
| `desktop/` | yes | the Krator Worlds desktop app: a window that keeps its own copy of `main` from GitHub, builds the gallery with `sitectl.py update` and serves it on this computer only (port 8011); see `desktop/README.md` |
| `HOSTING.md` | yes | the setup guide for every system (`START-HERE.md` at the top is the non-technical one) |
| `share.html` | yes | the `/share` page: reads `address.json`, draws the QR codes with `vendor/qrcode.js` |
| `vendor/` | yes | third-party code the site serves (`qrcode.js`, MIT); see its README |
| `address.json` | no | generated at every check and start by `sitectl.py address`: this computer's addresses on its network |
| `app/` | yes | `KratorGallery.exe`'s source: one window that downloads the latest `main` from GitHub, runs `sitectl.py setup` on its own copy and serves it, with no Python or git needed (`app/README.md`). The exe itself (`app/dist/`) is not committed |
| `lod.toml` | yes | each Krator world's level of detail, what each level does, and the bar's extra links; `gallery/krator-bar.js` draws the bar (Scenes, LOD, Home) and applies the level |
| `site.toml` | no | generated: a copy of `krator.toml` |
| `site/` | no | generated: the gallery built with local three.js, about 80 MB |

## Use

```
cd host
./sitectl sync          # write site.toml from krator.toml
./sitectl build         # rebuild every world, then the gallery into site/ (--no-build: reuse built pages)
./sitectl serve         # run in the foreground on port 8001; or, as a service:
./sitectl install && ./sitectl enable
./sitectl update        # later: sync, build, reload
./sitectl status        # running? and the address other devices use (./sitectl share: just the address)
./sitectl reload        # apply a krator.toml change (after ./sitectl sync) without dropping anyone
```

Day-to-day running, and how other devices find the site, are in `HOSTING.md` ("Running it day to day", "Sharing the
address with other devices"). Nothing committed names a computer or an address: `sitectl` discovers them where it
runs.

The biome builds need `node` for their syntax check. On a machine without it, `./sitectl build` stops at the
first biome; `./sitectl build --no-build` uses the pages already in each `dist/`.

To add a Krator page, add it to `ENTRIES` in `gallery/build_gallery.py`, as for the artifact.

The service listens on port 8001. Serve it on the LAN only; never port-forward it.

## The World Menagerie

A separate site: its own repository (`JAT117/WorldMenagerie`, private), its own service (`menagerie`) and its own port
(8000). Neither site serves, copies or needs the other. It was embedded at `host/WorldMenagerie/` from 2026-11-02 to
2026-12-23, and its pages were served here until 2026-12-24.
