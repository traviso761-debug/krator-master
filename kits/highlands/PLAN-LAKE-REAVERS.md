# The Lake Reavers' cove: the plan (2026-12-14)

The camp kit for pirate faction `PF-07`, the **Lake Reavers** (*Sjø-Rajvrar*, "the Lye-Hands"), on Lake Serai
(`core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md` section 3; `LORE.md` section 6.4; the owner's map pin "Lake Reavers",
875, 417, "Free Clan lake pirates", 2026-11-29). A sixth spec on `core/modhouse` in the Highlands kit (`LRMOD`) beside
`HLREP_MOD`, `HLRUS_MOD`, `HLFR_MOD` and the Reivers' `RVMOD`, a set of fixed pieces, one new hull, and a skiff-post row
on `core/camp`. Built 2026-12-14: section 8 says what was built and where it differs.
The owner's working copy is the doc "The Lake Reavers of Lake Serai: pirate cove kit proposal"
(https://claude.ai/artifact/5MVs4Vf7ZywtFk5ycofQ3G), which holds the 16 questions and their answers.

Everything not quoted from the repo was a proposal; the owner took every default on 2026-12-14.

## 1. The idea

**Free-Clan youths who say a season rowed counts as a season ridden.** No youth may speak at the Clanthing, wear the
bronze shoulder-disc or raise a *čip* until they have ridden two foreign seasons (`LORE.md` 6.4). The landless and
horse-poor took to the soda lake instead. The Clanthing has never ruled on the claim, so the Reavers are neither outlaws
nor a chartered company: an open case, and the quest hook.

- **Not BF-04.** The Red-Chalk Reivers turn their discs down and hide in a gorge; the Lake Reavers wear theirs face-up,
  in the open, and argue that the lake is "no man's hearth", outside the Peace of the Nine Stones.
- **The lake bites.** Lake Serai's caustic spray scars hands white (the "lye-hands"). It eats Iziz iron and Shell's
  riveted barges but not Ardent bronze: their boats are bronze-sheathed.
- **Ward or wreck.** A barge flying a season's cast-bronze ward-disc passes; any other pays the oar-tenth, weighed on a
  bronze steelyard. Castaways on the soda flats always get a skin of fresh water (the water-skin rule).
- **The leader.** Torva Lut-Hand, the Oar-King (*Ror-Kung*), a Kopardal daughter of eleven seasons whose bronze oar-blade
  is nailed to the Law-Hall door. Flag: a white fir over a bronze oar on lye-grey.

## 2. Where

| Site | Map px | Height, air | Role |
|---|---|---|---|
| Lake Serai (Soda Lake, `lbl=54`) | x 818-947, y 414-531 | -60 m, ~1.6 atm | 14,900 km2; the Northern Lifeline trough Port Koron (912, 532) to Silkhead (934, 424) |
| The cove | 875, 417 (the owner's pin) | +122 m, 1.58 atm | HQ; no town within 25 km |
| Skiff post A | ~907, 482 | shore | the Lifeline narrows |
| Skiff post B | ~817, 459 | shore | off Serai's delta (the Mēkam-āṟu mouth) |

Read off the scale model with `tools/scale-model/smodel/page.py` (`heights`, `water_levels`). BF-03's Chain-Snappers
already hold sub-camps on the "Soda Lake narrows": a wary truce (open question 10).

## 3. Where it sits in the repo

| File (new) | What | Tag |
|---|---|---|
| `core/camp/53-camp-pirate-cove.js` | `KCAMP.pirateCove(o)`, shared with PF-08 (`core/camp/PLAN-PIRATE-COVE.md`) | `[G data]` |
| `kits/highlands/extra/88p-hl-lr-mod-record.js` | `LRMOD`: parts, frames, rules, record, interior item | `[G data]` |
| `kits/highlands/extra/88q-hl-lr-mod-plan.js` | the planner, record to plain primitives (as `88q-hl-fr-mod-plan.js`) | `[G data]` |
| `kits/highlands/extra/88r-hl-lr-houses.js` | the drawer, defs `lr_naust`, `lr_bothy`, `lr_sodahouse`, `lr_stubtower`, `lr_oarhall` | draw |
| `kits/highlands/extra/88s-hl-lr-pieces.js` | the fixed pieces of section 5 as records | `[G data]` |
| `kits/highlands/extra/88t-hl-lr-pieces-draw.js` | their drawer | draw |
| `kits/highlands/extra/88u-hl-lr-cove.js` | `LRCOVE.cove(o)`: `KCAMP.pirateCove` filled with Reaver pieces, the stages | `[G data]` |
| `kits/ringsea/src/89x-rs-freeclan-lyeboat.js` | the lye-boat (fragment number to be taken free at L2) | draw |
| `kits/highlands/tests/test-hl-lake-reavers.js` | the record's rules | test |

It reads `HLFR_MOD`'s walls (`w_rubble`, `w_sod`, `w_column`) and `PIRMOD`'s hull roofs (`hull_clinker_skiff`,
`catamaran_twin_hull_roof` as a single hull; `kits/ringsea-pirates/src/88p-88r`) in place. Neither is edited.

## 4. The modular part: `LRMOD`

| Frame | Wealth | What |
|---|---|---|
| `naust` | poor, middle | boat-shed up the strand: dry-stone side walls, turf or upturned-hull roof, the boat below, a sleeping loft |
| `bothy` | poor | a rowers' one-cell turf hut with a hearth |
| `sodahouse` | middle | open-sided shed over soda pans, a stone flue |
| `stubtower` | middle, rich | a crownless *koshki* stub, a lookout on its roof |
| `oarhall` | rich | the Oar-King's longhouse: turf walls on basalt, an upturned hull for a roof, the high seat |

About 20 new parts: bronze sheathing on doors and sills, ward-disc strings, oar racks, net lofts, the season-notch post,
lye-bleached plank, soda stains up the walls. Axes `stage` (foothold, established, surge, shattered), `rank` (rower,
steersman, Oar-King), `seasons` (0 to 11). Every opening is a real door or shutter (plank, bronze-studded, oilskin, gut):
no black voids (the owner, 2026-12-10).

Materials, all in the library: `rock.basalt.vesicular`, `roof.turf`, `ground.turf.native`, `wood.tarred`,
`metal.bronze.verdigris`, `metal.bronze.cast`, `ground.soda.crust`, `fibre.net`, `fibre.rope`,
`cloth.oilskin.tarred_seams`. Gap: a dry-stone (unmortared) wall set, already owed by BF-04.

## 5. The cove on `KCAMP.pirateCove`

| Slot | Fill |
|---|---|
| `boss` | `lr_oarhall` |
| `vault` | a rock-cut cellar under the oar-hall (room) |
| `store` | `lr_tenthshed`, a naust of oar-tenth goods in their own containers (CARGO rule) |
| `cages` | `lr_hostagehulk`, a `kits/north-basin` `NBHULK` `hullSection` moored 80 m off; a lamp behind every grating |
| `fence` | `lr_wardbooth` |
| `forge` | `lr_discfoundry` (hazard: bronze fume) |
| `beds` | naust lofts, overflow in `kits/tents` `freeclans` felt tents |
| `mounts` (berths) | `lr_naust` a boat, the careening strand, the lighter's mooring |
| `lookouts` | `lr_mastlook` (`NBHULK` `crowsNest` on a lighter's mast) and a `stubtower` |
| `gate` | the landing stair and slipway |
| `tribute` | `lr_wardpost` on a skerry; one at each skiff post |

Optional: `lr_seasonstone`, `lr_steelyard`, `lr_drowningstone`, `lr_sodapans`. Skiff posts: `KCAMP.CULTURES` row
`lake_reavers`, band 8 to 16. Hulls: the captured Iziz lighter (`kits/ringsea/src/80-rs-iziz-lighter.js`, a grey
dress) as the floating hall, and 1 to 2 lye-boats (16 m, clinker hemlock, 14 oars, square sail, bronze-sheathed, a
bronze swivel gun). Foothold: one lye-boat; established: two and the lighter; surge: all three out.

## 6. Open questions

All sixteen take their defaults (the owner, 2026-12-14: "otherwise agree with defaults"), in the doc.

## 7. Steps

| Step | What | Done when |
|---|---|---|
| C0 (shared) | `core/camp/53-camp-pirate-cove.js` and `test-camp-pirate-cove.js` (`core/camp/PLAN-PIRATE-COVE.md`), after `52` lands | its test passes over 10,000 seeds with its `T.neg` cases |
| L0 | `88p` record and rules; `tests/test-hl-lake-reavers.js` with `T.neg` (a naust with no boat, an oar-hall at the waterline, a void opening) | every rule holds over 10,000 seeds a frame |
| L1 | `88q`, `88r`; the page `tools/build.py kits/highlands --lake-reavers` (`tools/new_build/` pattern, listed in `tools/checks_optin.json`) | 24 seeds a frame draw under the caps; `verify.py --assert` passes; the other Highlands pages' hashes unchanged |
| L2 | `88s`, `88t` fixed pieces; the lye-boat fragment; the lighter's dress | each piece draws; ward-post, hulk and mast read from 100 m |
| L3 | interiors (naust, oar-hall, stubtower); `tools/asbuilt`, `ASBUILT_NIGHTLY`, `KDOORCUT` | every room reached, every planned door cut |
| L4 | `88u` `LRCOVE.cove(o)` at the pin, four stages, the skiff-post row; `KRUINS.watch` on the shattered state | each stage draws; the owner looks at one shot a stage |

## 8. As built (2026-12-14, the owner: "build lake reavers & bargewreckers")

Built on one page with the Bargewreckers, `dist/highlands-lake-pirates.html` (`python3 tools/build.py kits/highlands
--lake-pirates`; `verify.py dist/highlands-lake-pirates.html --assert`; as-built review `asbuilt/lake-pirates/REVIEW.md`,
in `ASBUILT_NIGHTLY`). Where it differs from sections 3 to 5:

- **The record wraps `HLFR_MOD` instead of new frames.** `LRMOD` (`extra/88p-hl-lr-mod-record.js`) takes a frontier house
  of the frame's kind (bothy = burdei, sodahouse = soddy, stubtower = koshki, oarhall = a three-cell khata), re-dressed
  (no felt, hide or hatch doors, no slits: every door a plank door under bronze) and adds the Reaver layer (bronze
  sheaths, a ward-disc string for every two seasons, the season post, oar racks, nets, the soda flue, the hull roof, the
  lookout deck, the Oar-King's flag and blade). So the rooms, doors, furnishing and as-built read come from the frontier
  kit unedited. The naust is a fixed piece (a boat in each), not a frame.
- **Files.** One planner for both factions, `extra/88q-hl-lp-plan.js` (`LPPLAN`: the layers, `stripRoof`, the boats);
  the pieces `extra/88s-hl-lp-pieces.js` (`LPPIECE`, 29 pieces of both factions); the coves `extra/88u-hl-lp-cove.js`
  (`LPCOVE`); the drawer `extra/88r-hl-lp-draw.js`; targets `targets/lake-pirates/`. The faction rows and options are
  `core/camp/pirates/54-camp-lake-pirates.js`.
- **The boats are records here, not `kits/ringsea` fragments**: `LPPLAN.boat` draws the lye-boat, the grey lighter,
  the uska and the break-raft from primitives, so `kits/ringsea` and every page it reaches are untouched.
- **Materials**: a third pack, `kits/highlands/lake-pirates/materials.json` (bronze, tar, rope, oilskin, soda); nets and
  water are colours. Still owed: the dry-stone set (basalt rubble stands in, as BF-04 notes).
- **Beds** are bothies (4) and soda houses (6), the vault a room under the oar-hall, the cove's houses fenced lots.
- Skiff posts: drawn (2026-12-14, `LPCOVE.post`, defs `lr_post` / `bw_post`, the sheet's row "Lake pirates - the skiff posts"): the row's band camped by `KCAMP.outlawCamp` behind a shingle spit, out of sight of a barge lane 160 m out, with old lake terraces stepping up behind; two lookouts on the ground the core sited them on; the skiff berthed at the water before the camp; the cache's goods in their own containers. The spit and terraces are the post's own frame until the open world's ground (`WORLD.H`) sites it at the map pin. `tests/test-hl-lp-posts.js`; `verify.py` asserts `lake-posts`. A Reaver post is a steersman's felt tent, five Free Clan felt tents, the cache, a lye-boat on the shingle and a ward-post on its skerry.
- The shattered cove is drawn burned (roofs off, charred beams, burned boats) and watched by `core/ruins`.
