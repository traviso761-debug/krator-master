# kits/archmen: plan

The proposal doc (https://claude.ai/artifact/AN1jBrGNNbHMmBmoHFKXcv) holds the full design. This file is the
as-built record. The owner said "commence build" on 2026-12-13.

## Differences from the doc

- Folder `kits/archmen`, culture `archmen`, prefix `am`, record `AMMOD` (the doc said `kits/arch-tribes`, `at_`,
  `ATMOD`; the people were named Archmen after the doc was written).

## The owner's answers (2026-12-13)

- Descendants of Arcoforte's original land-dwellers; the Fleet-born's ancestors also lived there and at other
  tsunami-coast arcologies. They live in the inland rainforest, river and lake country, safe from tsunami.
- One small town and several villages. A palisade on about one village in four.
- Ground and stone tools, with some traded metal. Trade with the Arc Head Republic.
- Herds where the land bears them (the laterite plateau).
- Name: Archmen in English, Ba-Aatzi in Ki-Aatzi.
- No black void doors or windows; not bundled into the biome pages.

## Core adoption

`core/engine` (the kit engine and its sheet), `core/modhouse` (`AMMOD`), `core/tags` (every house registered),
`core/ruins` (every abandoned house watched), `kits/interiors` (each record's rooms, furnished from the islander,
fleet-born and generic catalog cultures), `core/door` through the engine's leaves.

## Steps

- **A0** the record `AMMOD` and its test. Done.
- **A1** the drawer, nine defs, the sheet, `build.py`, `verify.py`. Done.
- **A2** interiors on the page and read back as built (`tools/asbuilt`, `ASBUILT_NIGHTLY`). Done: 54 rooms, 301 pieces, every gated count 0 (`asbuilt/REVIEW.md`).
- **A3** the fixed pieces: chief's great house and avenue, council shade, granary group, stepped platform shrine,
  flame shrine, canoe shed, greenstone workshop, refuge mound. Done: record `AMFIX` (88q, `[G data]`), drawn by 88s as
  defs `amf-<piece>`, the sheet's fifth row. The refuge mound stands for flash floods first (the Archmen live out of the
  tsunamis' reach), with a palisade ring and a lookout.
- **A4** the village rows `core/hamlet/ext/28-hamlet-archmen.js` and their test. Done: a row per ground and a `_seat` twin
  (the small town: the great house and the platform shrine, about twice a village's people, under 500, since core/hamlet caps
  a settlement at 500); `KHAMLET.archmen` gives each house its AMMOD options and about one village in four a palisade ring.
  No page draws a village yet, and the palisade ring is data only (no drawer yet).
