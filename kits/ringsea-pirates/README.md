# Ring Sea Pirate Settlements Kit (`kits/ringsea-pirates`)

Procedural modular dwellings (`PIRMOD`, seeds `38001–38007`) and fixed enclave landmarks (seeds `38011–38014`) on `core/engine` for **Ring Sea pirate coves, careening ports, and beach shanty-towns** — such as the port spilling down Noah's Regret's timber stairs (`settlements/noahs-regret`), Boiling Bay's cliffside sulfur wreckers, and outlaw atoll anchorages.

## Architectural Synthesis

1. **Local Ring Sea Materials + Nautical Salvage & Old Boats:**
   - Porous **coral-rag limestone**, dark vesicular **basalt/tide-crust**, tarred **mangrove & ship-timber piles**, split **bamboo**, plaited **pandanus mats**, and **black palm-fibre (*ijuk*)** thatch patched with corrugated iron and canvas tarps.
   - **Inverted Clinker & Carvel Boat Hulls as Roofs:** Full parametric curved hull shells turned keel-upwards over dwellings and halls, with protruding stem/sternposts, strake wales, antifouling/barnacle bands, and **exposed bent ship-ribs inside** visible in cutaway mode (`X`).
   - **Sawn Ship Stern-Castles & Catamaran Halls:** Cut-off galleon aftcastles propped onto coral-rag storehouses or twin catamaran hulls bridged by cross-beams (*akas*), projecting raked **bowsprit booms** with pulley blocks and hooded yellow-sulfur lanterns, **ship's-wheel oculi**, propped red-lined **gunport shutters**, bronze sea-dragon ***lantaka* swivel guns**, shot-patched ***tanja*/lateen sailcloth awnings**, capstans, kedge anchors, and Gold-on-Black 8-ray **Hooked-Sun** corsair jacks (`0%` English prose).

2. **Three Interwoven Ring Sea Cultural Motifs (`o.motif`: `'balanced' | 'marr' | 'hykkousoi' | 'islander'`):**
   - **Marr (`kits/marr`):** Warm limewashed ochre/coral Spanish-Colonial smuggler bodega arcades (`cantera` voussoirs, barrel clay `marrTile` eaves), salvaged New Orleans wrought-iron lacework upper galleries, and looted *azulejo*/*zellige* tile dadoes.
   - **Hykkousoi (`settlements/ys`, `82-rs-hyk-galleon.js`):** Grown cream mollusc-shell vaults (`hkShell`), clustered barnacle cones (`hkBarn`), parabolic sea-beast bone-rib porch arches (`hkBone`), iridescent mother-of-pearl lipped portals (`hkNacre`, `hkAbalone`), and captured blue-and-gold galleon stern galleries & ring-emblem sails.
   - **Islanders (`kits/islanders`, `89b-rs-islander-lanong.js`):** Tidewater pile-decks with lashed bamboo outrigger-float rails, upswept horned *rumah*/*gonjong* saddle-roof prows, red-black-white carved ancestor posts (`carved`), woven diamond pandanus mats (`patMat`), and daubed **white island moon** discs (`medMoon`).

## Build, Test & Verify

```bash
python tools/build.py kits/ringsea-pirates
node kits/ringsea-pirates/tests/test-modular.js
node kits/ringsea-pirates/tests/test-modular-draw.js
node kits/ringsea-pirates/tests/test-modular-interiors.js
KRATOR_GL=gpu python kits/ringsea-pirates/verify.py kits/ringsea-pirates/dist/ringsea-pirates.html --assert --no-cache
```
