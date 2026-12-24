# core/camp/fellgang: Traveller, Kradz and Fellgang band rows (opt-in)

`52-camp-fellgang.js` registers three `KCAMP.CULTURES` rows at load (`WEST-RIFT-SCOPE.md` sections 3b and 3d; `kits/tungang/PLAN.md` section 3.3):

- **`traveller`**: surface road Travellers (`fg-wagon` dwelling vardos, `fg-bender` and `fg-halt` sleeping pitches, `fg-tinsmith` work pitch, `fg-pens` hurdle pony paddocks; `horseshoe` default). Used by `settlements/blakhed` (`The Winterings`) and West Rift road halts / Line portal gaps.
- **`traveller-kradz`**: the Kradz dark-clan (`fg-wagon`, `fg-halt`, `fg-ropehouse` shaft riggers, `fg-tinsmith`, `fg-store`, `fg-pens`).
- **`fellgang-band`**: Fellgang and Wildcat war-camp / raiding band row (`band: [25, 60]`, `idle: [['raider', 0.65], ['hunter', 0.35]]`), compatible with `50-camp-outlaw.js` (`KCAMP.outlawCamp`, `KCAMP.lookout`).

## The raider bands (`53`, `54`; `kits/tungang/PLAN-FELLBANDS.md`, built 2026-12-14)

- **`53-camp-fellband.js`** (`[G data]`): `KCAMP.FELLBANDS`, one record per raiding pueblo (`fb-wildcat` Wildcat's Pack BF-08,
  `fb-skalphorn` the Hornbairns, `fb-kraghoul` the Crag Drove): bigun, lieutenants, signature rule, token, mara and ffiwd,
  fell-fire site and sub-camps. `KCAMP.fellBand(rec, o)` draws the band's war-share, temper and ransom from the seed and calls
  `KCAMP.outlawHQ` (`52-camp-outlaw-hq.js`, PR 38's file) with the `fg-ff-*` fills; band words map to the contract's stages
  (lit, out, all out, settled, put out). Registers a sub-camp `KCAMP.CULTURES` row per band (from `fellgang-band`, band 12-30).
- **`54-camp-fellband-sim.js`**: `KCAMP.fellBandSim`: targets (ffiwd, never a mara), raid specs, the take, the autumn Share-out
  (days 255-345) into the pueblo's books, settled, put out and relit after 60 days, stance and the token.

**Why a subfolder.** Like `core/hamlet/fellgang/22-hamlet-fellgang.js`, keeping the West Rift rows opt-in leaves unrelated openworld and biome pages byte-identical unless a build lists `core/camp/fellgang/52-camp-fellgang.js`.

**Tests:** `node core/camp/test-camp.js`, `node core/camp/test-camp-outlaw.js` and `node core/camp/fellgang/test-fellband.js`.

Plain data, `[G data]`: no three.js, no DOM.
