# The Black Ninth's camp kit (XBMOD): the plan (2026-12-14)

**Status (2026-12-14): XB0-XB3 built, XB4 built but for the tower's halls, XB5 open.** Travis, 2026-12-14: "a new Xanadui bandit group living on the highlands
just south of the Twins", scoped as a camp kit; the proposal doc is https://claude.ai/artifact/PEtoCcU1dSsduNQKq7P7dg . Travis
took every default ("agree with defaults ... commence build"), then asked for "an imposing tower/temple HQ we can maybe build out of
the temple code": the HQ's centre is **the Tower of the Ninth Spoke** (`extra/88zgt`), a great-tier temple on the modular temples'
tower plan (XTEMPLE), of a kit-local ninth Order (XB_ORDER: proposed lore, the forbidden ninth spoke of the eight Prismatic Orders),
in black basalt with the Violet Storm's crenels and bastions; nine storeys (Travis, 2026-12-14), 44-50 m to its crown, its shaft widened to 18-19.5 m with no separate stair tower (Travis: "the main tower be wider and occupy more of the temple base"). It stands at the back of **the Monastery of the Ninth** (`extra/88zk`, Travis: "a proper ninja stronghold/monastery/dojo"): a 104 x 140 m battered basalt curtain with four bastions and the gate, the dojo (the Hall of the Withheld Storm) on the east, the ronin's range of eight cells on the west, the training court, wheel house, cistern, rope frame and hidden door inside. It holds the HQ's boss, vault and store; the
small hold stays as the lieutenants' keep. Built: `88xe` (kit-local materials), `88ze` (XBMOD), `88zf`/`88zg` (drawers and defs),
`88zgt` (the tower), `88zh` (the thirteen fixed pieces), `88zi` (XBCAMP: the HQ on `KCAMP.outlawHQ`, shell form, and the
`KCAMP.CULTURES.xb_outlaw` row), `88zj` (the Hold drawn whole), `88zk` (the monastery); `build.py --bandits` writes `dist/xanadu-bandits.html`, and
`verify.py --assert` passes on it (bandits-records, -drawn, -tower, -matlib, the shattered stage under core/ruins); tests
`tests/test-xb-mod.js` (56) and `tests/test-xb-camp.js` (8). XB4 (Travis, 2026-12-14: "ok work on interiors"): with the interiors on (`targets/bandits/89z-rows.js` sets `VERN.interiors`; the
Vernacular's hollow bodies `69e` read in place), every standing house is drawn round its record's rooms (`88ze` `XBMOD.interior`:
a built house's storeys as battered 69e bodies whose levels are each storey's head outline, its upper floors ringed out to the
wall; the caves' cells as bodies with the rock cut round them; the tent as cloth panels, the flap tied back; a hanging pulled
aside), and so are the dojo and the ronin's range, now defs of their own (`xa_xb_dojo`: the training hall, dormitories and the
master's study over it; `xa_xb_range`: a cottage and a dormitory a cell, one ronin a cell, the upper doors onto the gallery).
`targets/bandits/94b` furnishes them from the catalog (the xanadu chain) with the residence rule; every planned door is counted
in `KDOORCUT['xanadu-bandits']`; `verify.py` `bandits-interiors`; the as-built read-back is
`tools/asbuilt/adapters/xanadu-bandits.js`, its review `asbuilt/bandits/REVIEW.md`. A shattered house stays solid and unfurnished.
The tower is hollow too (Travis, 2026-12-14: "go ahead and build the hollowing code as an opt-in"): `extra/88xd`
(`xtDrawHollow`, the modular temples' opt-in hollow masses; only this page takes it, so the shared `88w`/`88xb`/`88xc` and every other
temple page are unchanged) draws the shaft a battered 69e body a stage round nine planned storeys (every pair sharing one wall
line in turn, west, back, east, so the planner runs a stair up each: the Turned Wheel's shrine and the vault's stores, the
armoury and powder magazine, the dormitories, the Abbot's library and study, the war room, the Abbot's hall and bedroom at the top), arrow slits on
the west and back, the nave as the drill floor between two rows of columns, the gate hall a shrine; `tests/test-xt-hollow.js` (12). The walls are
drawn round the plan made where the tower stands (`xtLocalPlan`), the one the furnisher reads: the planner's cuts on a near-square
storey move with the placement's float noise (the Hold's tower found a storey's doors 0.4 m off the drawn partitions).
The monastery's works (Travis, the same day: "storerooms and logistics / maintenance buildings (workshops for equipment forging
and repairs, a kitchen and mess hall, stables)"): `extra/88zl`, four hollow ranges in the back court either side of the tower,
`xa_xb_stores` (three stores and the powder magazine, a loading stage), `xa_xb_forge` (the smithy and its stack, two repair shops,
the iron store; the quench trough and grindstone), `xa_xb_kitchen` (the kitchen, two chimneys, the mess hall's two bays, the
pantry), `xa_xb_stables` (three stables and the tack store, a railed paddock, trough and hay). The curtain's join (Travis, 2026-12-21: "wall does not fully connect"): the runs are battered across their
thickness only (`xbWallZ`, plumb ends) and reach a quarter of a bastion into each corner, and the front runs bury into
`xb_mgate`, the monastery's own gatehouse (towers 10 m, 2.8 m over the curtain, deeper than it; a walk over the passage);
the camps' `xb_gate` is unchanged. Open: the `xanadu-drokpa` tent dress, the
`SIM.outlaws` record and the Godot pack (XB5). The
faction's row is `BF-11` in `core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md` section 2.

## 1. The faction in brief

- **The Black Ninth** (*Balāk Nāinth*; Travis, 2026-12-14: "black ninth is a cooler name for the faction. Leader the
  Shadow Abbot. they could be ninja/ronin flavored with xanadu flair"). About 110 at the HQ when established. Unpaid
  Strongbow road wardens (about 30 %), disowned cadets of the Brotherhood of the Two Horns (15 %), yak and mule herders
  squeezed by the Sultan's tithe (30 %), Gold March runaways (20 %), captives (5 %).
- **The boss: the Shadow Abbot** (*Śaḍḍox Abbaṭ*). Proposed: a sword master of the Order of the Violet Storm, expelled for
  taking a life, who runs the Hollow as a mock monastery; seldom seen, his lieutenants speak for him behind a black veil.
- **Ronin:** masterless wardens keeping sword, musket, seal and a code (the Sixth paid is not touched, a guide's tally is
  honoured, a captive is ransomed, never sold). **Ninja:** night and rime-fog raids out of the feeder tube's skylights and
  down the cliffs on ropes, caltrops of stolen iron, dung-smoke pots, scouts walking caravans as wheel-turning pilgrims.
  **Xanadu flair:** black-dyed silk and yak-hair veils over turbans, the eight-spoked wheel inverted and blacked, shrine gilt
  on sword fittings, Violet Storm horse archery, black prayer flags. The feel only: no Japanese blades or names.
- **The heresy:** they turn the prayer wheels backwards (*widdershins*, worn into Xanadui as *Widarśinj*) and fly a black
  ninth banner beside the Prismarchy's eight colours (LORE 6.13, the Decree).
- **Appetite:** iron, gunlocks and powder, tea bricks, salt, beasts, then gold. **Toll:** "the Sixth" (the Sultan takes a
  Fifth), a black yak-hair strip on the lead beast as the pass, paid half at the foot and half at the top on a black tally
  as the guides' Split Tally is (`biomes/twins/PLAN.md`).
- `orderliness` about 0.30 (no garrison south of the Twins: the Wardenry pin was dropped on 2026-11-16).

## 2. The ground (scale model 5.1, read off `h.png`, `c.png`, `p.png`)

| Place | Map px | Height | Notes |
|---|---|---|---|
| The Dry Hollow (*Ḍarāixolo*): HQ | about 1038, 1552 | floor 2,950-3,300 m | an enclosed hanging valley about 25 x 10 km, walls 4,000-5,200 m; Dsc, about 260 mm rain; in the `twins` polygon, outside the `Xanadu Sultanate` polygon |
| Outlet gorge | 1048,1566 > 1050,1590 | 3,000 > 1,770 m | drops into the Keb Riwā valley |
| Sub-camp 1, the Sinter saddle | about 1008, 1520 | about 2,970 m | Route B's south leg, Strongbow (1001,1596) to the Sinter-Gate (996,1504) |
| Sub-camp 2, the gorge mouth | about 1050, 1588 | about 1,800 m | the Keb Riwā valley road, Strongbow to Oidong and Longsong |
| Sub-camp 3, the feeder gasp | about 1028, 1508 | | where `tube_xanadu_se_10` (the Strongbow branch) surfaces onto Route B |
| Sub-camp 4, the east saddle (surge only) | about 1076, 1512 | 3,550-3,800 m | over to Wādī al-Raml al-Kabīr and the Catch descent |
| Nearest timber | about 1060, 1575 | 3,700 m | the Oidong rim, Dfc, about 690 mm |

The Twins sculpt (`biomes/twins/PLAN.md` section 7) is queued; the Hollow is 26 km south of the SE Twin, but its pins are
probed again after the sculpt lands (`tools/scale-model/README.md`: probe ground, Köppen and rain before writing pins).

## 3. Core adoption

| Need | Module |
|---|---|
| the houses as records | `core/modhouse` (`KMODHOUSE.create`): XBMOD, a fifth Xanadu spec beside XMOD, XATMOD, the scrap set and the halls |
| the HQ programme | `core/camp` `KCAMP.outlawHQ`, the shared contract `core/camp/PLAN-OUTLAW-HQ.md` (branch `claude/project-thread-z373z2`; whichever bandit kit builds first writes `52-camp-outlaw-hq.js`) |
| the sub-camps | `core/camp` `KCAMP.outlawCamp`, `KCAMP.lookout`, a `KCAMP.CULTURES.xb_outlaw` row (band 12-30) |
| the tents | `kits/tents` black tent, a new `xanadu-drokpa` dress |
| placement and draws | `core/rand` (`KRAND`), keyed by slot id; `core/tags` before anything is drawn; `core/space` for occupancy |
| doors | `core/door` leaves, counted in `globalThis.KDOORCUT` |
| ruins (the shattered stage) | `core/ruins` (`KRUINS.watch`) |
| cargo in the store and vault | `KratorItemCatalog.instantiate_cargo` and the CARGO rule (`godot/krator/CARGO.md`) |
| interiors | `kits/interiors` (a set `xbandit`), `tools/asbuilt` |
| textures | `core/materials` through `kits/xanadu/materials.json`, `tools/textures/pack.py` |
| Godot | `tools/modhouse/kit_capture.js` and `captured.json` |

No camera, probe, PRNG, noise, sky or harness is written for the kit (`tools/check_core_use.py`).

## 4. The kit

**Frames:** `windbreak` (black yak-hair tent in a 1.0-1.4 m dry-stone ring; 7 x 4.5 or 11 x 5.5 m), `hut` (one room,
4 x 3.6 to 6 x 4.8 m, earth-and-turf roof on juniper poles), `house` (two storeys battered, 7 x 6 to 10 x 8 m, byre below,
hall above), `caves` (2-6 sky-cave cells in 1-3 tiers on the Hollow's west cliff, masonry fronts, galleries, ladders),
`hold` (the Shadow Abbot's black monastery, a small keep, 3-4 storeys, limewash with a black band, vault sunk in the base, wheel gallery on top).

**Standings** (the wealth axis): `raider`, `sworn`, `ninth`. **Stages** (a second axis, from the scope's lifecycle):
`foothold`, `established`, `surge`, `shattered`.

**Fixed pieces** (`xb_` keys): `xb_gate`, `xb_wheelhouse`, `xb_cages`, `xb_forge` (hazard), `xb_corral`, `xb_lhato`,
`xb_bazaar`, `xb_cistern`, `xb_tally`, and for the ronin and ninja turn `xb_court` (practice court: cutting posts,
horse-archery butts, a night-drill sand pit), `xb_ropes` (rope galleries and grapnel posts on the cave cliff), `xb_hidden`
(a shut door set flush in a mani wall or cave front, dressed as stone: a real leaf, counted in `KDOORCUT`) and `xb_smoke`
(the smoke-pot store, a hazard slot). Kit slots on the HQ contract: `xb_wheels`, `xb_water`, `xb_training`. Camps burn
dung in pits so no fire shows on the skyline.

**HQ fills** on the contract's `shell` form: `boss` the hold's top hall, `vault` its sunken base, `store` house ground floors
and cave cells, `cages` the lower cave cells (overflow `xb_cages`), `fence` `xb_bazaar`, `forge` `xb_forge`, `beds` tents,
huts and house halls, `mounts` `xb_corral`, `lookouts` `xb_lhato`, `gate` `xb_gate`, `tribute` the gate's tally post.

**Openings (Travis, 2026-12-10: no black void doors or windows):** every door is a `core/door` leaf or a drawn hanging
(felt, yak hair, stolen brocade); every window has a shutter, a gut pane or a horn pane (one stolen glass pane in the
hold); a tent flap is shut or tied back on a lit, furnished room; every cave cell has a masonry front with a door. A plain
rule function fails a record with an opening that has no closer, and `verify.py --assert` checks it on the page.

**Materials:** Xanadu's `xRubble`, `xRock`, `xEarth`, `xWash`, `timber`, `wood`, `xatPangden`, `clothR`, `xBandC`, plus
kit-local families bound only on the bandit page (the Yuni frontier rule of 2026-12-10): `xbBasalt`
(`rock.basalt.frostshatter`), `xbFlag` (`stone.flag.basalt`), `xbTent` (`cloth.tent.black`), `xbFelt` (`cloth.felt.boiled`),
`xbDung` (`earth.dung.stack`), `xbGut` (`hide.gut`), `xbJuniper` (`bark.juniper`), `xbTurf` (`roof.turf`), `xbRug`
(`cloth.rug.wool`), `xbYak` (`fur.yak`), `xbLacq` (`wood.lacquer.crimson`). Every set is already in the library. One
optional gap: a mani stone carved with the Song's syllabary (its prompt goes in `core/materials/PROMPTS-NEEDED.md` at XB2).

## 5. Steps

Each step ends with its node test, its page rebuilt and `verify.py --assert` passing on what it reaches
(`tools/reach.py`), `check_port`, `check_insulation`, `check_encoding`, `check_core_use`, and `port_baseline.py`.

- **XB0, the record.** The shared step 0 is done by the Glass-Eaters' kit (`core/camp/52-camp-outlaw-hq.js` and its test,
  PR 38, branch `claude/project-thread-mycddp`; its defaults are TUNE values in `core/camp/PLAN-OUTLAW-HQ.md` section 7):
  take it, never write a second copy; override its TUNE values in the kit where the Black Ninth differ. Then `extra/88ze-xb-mod-record.js` (`[G data]`):
  XBMOD on `KMODHOUSE.create`, the frames, parts by slot and standing, the stage axis, the opening rule; `tests/test-xb-mod.js`
  on `tools/ktest.js` over 10,000 seeds (every slot filled, no opening without a closer, a `T.neg` fault and fix for each rule).
- **XB1, the drawer and page.** `extra/88zf-xb-mod-parts.js` and `88zg-xb-mod-houses.js` on the Xanadu helpers (`xnWall`
  battered, `xnTibWin`, `vnDoor`, `xnFlatRoof`); the kit-local families in `materials.json` and `tex/` (`pack.py`);
  `build.py --bandits` writing `dist/xanadu-bandits.html` (every frame by standing and stage), with `build_sources.report()`;
  `verify.py --assert` on it; the new page listed under each of `tools/checks_optin.json`'s checks.
- **XB2, the fixed pieces.** `extra/88zh-xb-fixed.js`: the thirteen pieces; the `xanadu-drokpa` dress in `kits/tents/src/41-tn-dress.js`
  (rebuild and verify the tents page and update its baseline entry: `kits/tents` reads all of `core/camp`, so a
  new `core/camp` fragment moves its page too); the shattered stage drawn and watched by `core/ruins`.
- **XB3, the HQ and sub-camps.** `extra/88zi-xb-camp.js`: the Hold laid by `KCAMP.outlawHQ` on the `shell` form; the
  `KCAMP.CULTURES.xb_outlaw` row; a Hollow target on the page (the HQ and one sub-camp on ground cut from the model).
- **XB4, interiors.** The `xbandit` set in `kits/interiors/sets/`, furnishing, every door cut (`KDOORCUT`), `tools/asbuilt` on
  the page, `kits/xanadu/asbuilt/bandits/REVIEW.md`, an `ASBUILT_NIGHTLY` row and its counts in `tools/asbuilt/budgets.json`.
- **XB5, scope and Godot.** The `BF-11` row confirmed in the scope file; the faction's `SIM.outlaws` record; a row in
  `tools/modhouse/captured.json` and `godot/data/modhouse/xbandit.json.gz`.

## 6. Open questions (answered in the doc; defaults taken if not)

1. Name: the Black Ninth (settled). 2. The heresy: kept. 3. Boss: the Shadow Abbot (settled), an expelled Violet Storm master. 4. The dropped Twins fort pin: stays
dropped; the Hold is in the Hollow. 5. Founding members: as in section 1. 6. Toll: the Sixth. 7. Glyptodont: one at most,
at the HQ. 8. Ancient salvage: none. 9. Sky caves: yes. 10. The hold: at established and surge; a great tent at foothold.
11. Sub-camps: three usual, the east saddle in a surge. 12. Home: `kits/xanadu/extra`, page `dist/xanadu-bandits.html`.
13. Families: kit-local. 14. Bundling into `XAK`: later, when a region places the HQ. 15. The region that places it: the one
that holds the `twins` polygon when it is cut. 16. The Violet Storm link: yes. 17. Pilgrim disguise: yes.
18. Weapons: warden swords and muskets, Violet Storm bows, caltrops, smoke pots.
