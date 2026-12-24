# kits/archmen: the Archmen kit

The Archmen (Ba-Aatzi in their own tongue, Ki-Aatzi; the owner, 2026-12-13) are the heirs of Arcoforte's first
land-dwellers. They live in the Arch peninsula's inland rainforest, river and lake country, out of the tsunamis' reach,
in one small town and several villages, and trade with the Arc Head Republic. Their building blends three real
traditions, one per ground:

| Ground | Look | Frames |
|---|---|---|
| strand (river mouths, lake shores) | Kanak: the round case under a tall cone of sedge thatch, a carved spire through the peak, carved door jambs | `cone`, `beehive` |
| laterite plateau | West African: red laterite compounds of round huts round a court, a two-storey tower house, ribbed shell-lime domes, painted bands | `compound`, `tower`, `dome`, `beehive` |
| rift lakes | Maya: oval *na* houses with hipped thatch on rubble platforms faced with travertine, round a patio, front stairs | `apse`, `beehive` |

The design, the owner's answers and the steps are in `PLAN.md`; the proposal doc is
https://claude.ai/artifact/AN1jBrGNNbHMmBmoHFKXcv.

## Build and verify

```
python3 tools/build.py kits/archmen          # dist/archmen.html
node kits/archmen/tests/test-modular.js       # the record (AMMOD)
python3 kits/archmen/verify.py kits/archmen/dist/archmen.html --assert              # add --interiors for the rooms
python3 tools/asbuilt/asbuilt.py kits/archmen/dist/archmen.html --adapter archmen --out kits/archmen/asbuilt --no-snap --no-png --assert tools/asbuilt/budgets.json
```

The interiors are read back as built (`asbuilt/REVIEW.md`; the page is in `ASBUILT_NIGHTLY`).

In the cloud container: `KRATOR_CHROME=/opt/pw-browsers/chromium-1243/chrome-linux64/chrome` (SwiftShader, no GPU lane).

## Files

- `src/88p-am-mod-record.js`: `AMMOD`, the modular-house record on `core/modhouse` (`[G data]`). Standings
  commoner, lineage, chief (poor, middle, rich); grounds; states thriving, struggling, abandoned; works (gardener,
  gatherer, fisher, carver, potter, canoe, herder). The rules refuse a door with no leaf, any glass, a lake house off
  its platform, a herd off the plateau and more than a little traded iron.
- `src/40-am-kit.js`: the drawing helpers (`am*`): round walls with door gaps, lathed thatch, leaves, vents, painted
  bands, spires, stadium walls, hipped thatch, pens. Every planned door is cut and counted in `KDOORCUT.archmen`.
- `src/88r-am-mod-houses.js`: the drawer and the nine defs `am-<ground>-<standing>`.
- `src/88q-am-fixed-record.js`, `src/88s-am-fixed.js`: `AMFIX`, the shared buildings (`[G data]`), and their drawer, defs
  `amf-<piece>`: the chief's great house and its avenue of column pines, the council shade, the granary group, the stepped
  platform shrine, the flame shrine at a hydrogen seep, the canoe shed, the greenstone workshop, the refuge mound.
- `src/89-rows.js`: the sheet's five rows (30 houses, 8 shared buildings).
- `src/39j-am-ix.js`, `src/91z-am-world.js` (the `archmen` culture is in `core/tags/52-core-tags-vocab.js` since 2026-12-14): the
  interiors' culture family (islander, fleet-born, generic furniture) and the ruins watched.

Villages and the small town: `core/hamlet/ext/28-hamlet-archmen.js` (rows `archmen_<ground>` and `archmen_<ground>_seat`).

The kit is standalone on `core/engine`. It is not bundled into the biome pages (the owner, for every frontier kit).
