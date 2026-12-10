# The Iziz Vernacular's desert tier as built (2026-12-10)

`tools/asbuilt/asbuilt.py --adapter iziz-desert` on `dist/iziz-vernacular-desert.html` (`build.py --desert`, PLAN-DESERT.md
step D3). The adapter keeps the tier's houses (`vern_dz_*`, each cell a body planned from its record by kits/interiors) and
the fixed pieces; the merchant tower and the shrines on the same sheet are the Vernacular's own (`src/72`) and are not kept.
19 houses, 75 rooms. Its budget is in `tools/asbuilt/budgets.json` and the page is in `ASBUILT_NIGHTLY` (`tools/test_all.py`).

| kind | first run | this run |
|---|---|---|
| D door (gated) | 24 | 0 gated (2 "onto unclaimed", below) |
| R reach (gated) | 19 rooms cut off | 0: every room reached from 71 entrances |
| H height | 55 | 54 (50 "taller", 4 "shell inside") |
| U unclaimed | 37 | 34 |
| P, O, F, S | 0 | 0 |

## Fixed

- **Curtained doors read as walls** (15 doors, 15 rooms cut off): the curtain hung across the doorway. It is tied back to
  one jamb now, under its rod (`88t door_curtain`).
- **The Dasri courses ran across the doors** (a 7 cm band every 0.9 m, over every opening on the face): each course now
  stops either side of a door or window below its head, and either side of an iwan (`88u`).
- **Wear patches and the salvage patch over the street door**: placed only on a cell's street face, clear of every
  opening (`88u`, `88t izdClearX`); the salvage patch is two sheets of a known size, not `vnPatch`'s up-to-2.8 m sheets.
- **A courtyard back room's door half in the iwan's wall**: the record placed openings on the free run between centre
  lines, which ran into the wall a cell stands inside its neighbour's (`cellOuter`). `cellEdges` (`88s`) now takes the run
  inside the cell's walls at the thickest wall a cell can have, and the court is wider (middle 8.2-8.8 m, rich 8.4-9.6 m)
  with the iwan at most the court less 5 m, so each back room keeps a door's width on the court. 6000 houses a tier keep
  every rule (`tests/test-iz-desert.js`).

## Left as they are (not gated)

- **H taller (50)**: a vaulted or domed room's record stops at the springing (its storey height); the vault or dome rises
  0.8-1.6 m over it. kits/interiors has no vaulted room; the space is the room's own.
- **H shell inside (4)**: the door leaf `vnDoor` draws ajar inside the doorway.
- **U unclaimed (34)**: the court under its portico (the ashlar arcade or reed shade across the court's front, 12), the
  rich hall's drum under its copper dome (8), the ledge houses' rock cut behind them (6), the front porch under the reed
  shade (4) and the wind-catcher's shaft on the tower (3).
- **D onto unclaimed (2)**: the iwan halls' way out comes out under the court's portico, which is the court.

The fixed pieces (`88v`: the road post, the well house) are hollow bodies with no planned rooms yet: their rooms are D3's
open item.
