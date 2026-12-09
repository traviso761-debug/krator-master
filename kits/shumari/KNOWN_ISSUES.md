# Shumari Kit — Known Issues & Deferred All-Builds Items

- [ ] **`--modular --inline-packs` builds at 22.2 MB** (found by the 2026-12-07 integration round): the command e7a8464c2 recorded
  inlines 20 MB of packs. Left stale; raising the cap or changing the command is the owner's call. Any `--inline-packs`
  command can do the same.

## Queued for Next All-Builds Rebuild (`TODO.md`)

To avoid invalidating ~300 committed HTML pages outside Wave 0 scope, three shared-file registrations are intentionally held out of high-reach core files until the next repo-wide rebuild:

1. **`core/tags/52-core-tags-vocab.js` (`culture: 'shumari'`):**
   - `'shumari'` is not yet listed in `KTAGS_VOCAB.culture`, so `SVTAGS.summary().unknownValues` reports `['culture:shumari']` on `kits/shumari` (`kits/shumari/verify.py` asserts `u == [] or u == ['culture:shumari']`). Add `'shumari'` to `52-core-tags-vocab.js` on the next all-builds rebuild.
2. **`core/sockets/38-symbols.js`:**
   - Shumari catalog furniture (`kits/catalog/krator-master-furniture-shumari.js`) uses inline helper primitives (`SMF_FX`) rather than adding a new global symbol helper to `38-symbols.js`.
3. **`core/hamlet/20-hamlet-cultures.js`:**
   - The `'shumari'` culture row lives as an opt-in fragment at `core/hamlet/shumari/25-hamlet-shumari.js` (`KHAMLET.shumariRow`, tested by `core/hamlet/test-hamlet-shumari-row.js`) so open-world and settlement builds load it in place without touching `20-hamlet-cultures.js`. Fold into `20-hamlet-cultures.js` on the next all-builds rebuild.

## Queued Texture Library Prompts (`core/materials/PROMPTS-NEEDED.md` §59)

Three architectural stone sheets use packed library stand-ins plus 3D course/rib relief until the owner bakes §59:

1. **`stone.dome.mamluk`** (stand-in: `stone.stucco.yeseria` + 3D star/interlace rib rings in `src/41-sm-dome.js`).
2. **`masonry.ablaq.basalt`** (stand-in: per-course 3D `stone.basalt.polished` + `stone.travertine` + `rock.limestone.ironstained` geometry in `src/40-sm-kit.js`).
3. **`stone.jali.blade`** (stand-in: `patterns/common/jali-diamond` with `alphaTest: 0.48` in `src/28-sm-mat.js`).
