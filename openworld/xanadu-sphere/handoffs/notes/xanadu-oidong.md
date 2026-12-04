# xanadu ↔ oidong (pair 6), from the xanadu turn (claude/rebuild-xanadu-f540ac)

## xanadu's five shared species (cloudpine 3, topiary 4, hazeblossom 18, lotustrumpet 2, wisteria 9)
Keys and indices unchanged. What changed in xanadu's copies (src/55):
- every hero limb through `limb()` takes `BIO.flareJoin` (core/biome 31j): root sunk into the parent, a collar, 6 sides where r > .15 m.
- every tree reseeds from its own seed before it is built (`reseed(T.seed*7919+17)`; diversity-pass trees keep `T.seed`): every tree's shape
  re-rolled once; places, species and counts are unchanged.
- octahedral impostors for the far trees and the stand-ins (core/biome 34); `XANADU.make/grow` exported for `BIO.kin`.
- colours, habits and palettes: unchanged.
oidong keeps its own builders (no read-in-place), so nothing moves on oidong's page from this; mirroring flareJoin there keeps them matched.

## EXCHANGES.md rows taken by xanadu
- oidong→xanadu `tea`: read in place in station `cloud` (oidong's 50 and 55 on the page via station.json "kin"; `lobe` + `teabush` put under
  `BIO.kit('oidong')` as oidong's `teaBush` does).
- oidong→xanadu `cherry`: `BIO.kin('oidong.cherry', {key:'cloudcherry', deeper colour})` in station `cloud`'s gardens and terraces.
If oidong renames or re-indexes `cherry`, `teabush` or `lobe`, or drops `OIDONG.make/grow`, tell the xanadu session.
- xanadu→godthrone `frostwillow`: a prostrate cousin keyed `dwarfwillow` grown in station `ranges` (ET), for the Godthrone to read later.
