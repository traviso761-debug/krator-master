# kits/korona: index

| Path | Role |
|---|---|
| `PLAN.md` | Architectural design plan across `KT7`, `K7`, `K4`/`K5` & `KH6` `Silkhead` |
| `PORT.md` | Port-lint classification (`[G data]`, `[draw]`, `[web]`) |
| `KNOWN_ISSUES.md` | Tracked notes & future hooks |
| `materials.json` | 36 library texture family mappings (`tex/`, also valid in `kits/catalog/materials.json`) |
| `build.py` | Sheet builder (`dist/korona.html` + `dist/korona.tex.kftex.js`) |
| `verify.js` | Standalone Node + THREE 20-ASSET geometry, material, taboo & walk-envelope audit |
| `verify.py` | Headless Playwright browser verification (`tools/harness.py`) |
| `src/10-kor-data.js` | `[G data]` sub-traditions, 6-tone Hām parser (`korHamParse`), rows & `KOR_TRADES` |
| `src/20-kor-kit.js` | `[draw]` palette, trimmed walls, plinths, 3D Hām bands, liana, silk, turf & reed vaults |
| `src/30-kor-tepui.js` | `[draw]` 7 `KT7` Tepui Quartzite & Liana `ASSET` definitions |
| `src/40-kor-hoar.js` | `[draw]` 4 `K7` Hoar-Table Cold-Turf `ASSET` definitions |
| `src/50-kor-toad.js` | `[draw]` 4 `K4`/`K5` Toad-Men Stilt & Reed `ASSET` definitions |
| `src/60-sh-silkhead.js` | `[draw]` 5 `KH6` `Silkhead` Guild Entrepôt `ASSET` definitions |
| `src/90-kor-sheet.js` | `[web]` sheet row layout & `window._kit` telemetry |
