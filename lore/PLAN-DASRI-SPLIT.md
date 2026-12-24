# The Dasri split: Bowl Dasri and Free Dasri (plan, 2026-12-14)

**Status: a plan, nothing changed. Travis answered "good" on 2026-12-14: every default in the proposal doc is taken.** Travis, 2026-12-14: "the Bowl Dasri keep their Arab influence while the northern
desert Dasri take a bit more Apache influence including linguistically. the northern dasri are less urban and consider
the bowl dasri soft by comparison". The proposal doc (Part 1, and its open questions 1-8 and 20) is
https://claude.ai/artifact/ShsMEY349h7uXFwkhgxNSv . The first faction on the Free side is BF-12, the Dust-Devils
(`kits/dust-devils/PLAN.md`).

## 1. Who is who

- **Bowl Dasri:** the Jabal Sheikhdom (J1-J3), the Train of Jabal, Mantis's Dasri, Solta, Kolli, Arfwai, Ṣalṭ al-Bān,
  the Izani-Dasri oases W4-W8 and Esper, the Bowl's four bands (`openworld/catch-bowl/PLAN-BANDS.md`). Arab-leaning:
  what the repo already draws. Units from `core/simulation/PROPOSAL-JABAL-EAST-NOMADS.md` section 3.
- **Free Dasri:** Nomad Country (N1-N4): Shade, Furrow, Cline, W1-W3, the winter wadi camps and summer valleys.
  Apache-leaning: household camps under a war leader by reputation, brush wickiups and shades beside the black tent,
  horses, agave roasting, raid and pay-back, deed-names, the mother's group. Their speech's ejectives, nasals and ł came
  from contact with the Beast Riders' Tł'aai at Shade.
- Shared: the horn sign, the water-truce, the Shrine of the Deep Aquifer, the caravan hand.

## 2. Free Dasri speech: seven rules after the Bowl's (`tools/names/tongues/dasri.py`)

1. ṣ > ts', ṭ > t', q > k'. 2. ḥ > h; š written sh; dh > d. 3. Long vowels written double. 4. A vowel before a final n
is nasal (ṣan > ts'ą, ḥadmān > hadmąą). 5. l before a consonant or at the end > ł (qamal > k'amał). 6. A final t > t'.
7. The Bowl's vowel before a cluster dropped (istār > staar, iqrā > k'raa), kept before j (Ijrays). Names: no nasab and
no article; a given name and a deed-name (-í on a nickname); placed by the mother's group.

## 3. Steps

- **S0, lore (no page moves).** LORE.md 6.8 split into the two peoples; this file updated with Travis's answers.
- **S1, the tongue.** `dasri.py` gets a `free` variant (`VARIANTS`, as Dilihan's old Izani) and a TABLE of its forms;
  `python3 tools/names/tongue.py dasri`; the tongues page's Dasri tab gets Free Dasri (`lore/tongues-of-krator.html`:
  4 builds, 19 pages; rebuild and verify them).
- **S2, the names record.** `tools/names/build.py` writes `core/names/20-gen-dasri-free.js`; a `dasri_free` record in
  `30-names-cultures.js` (deed-name and mother's-group patterns); the `nomad` and `desert-nomads` aliases in
  `36-names-for.js` move to it; `test-names.js` and `golden-names.json`. Reaches isle-demo (2 builds, 22 pages): rebuild,
  verify, `port_baseline.py`.
- **S3, shared culture data (ride-along).** Parked in `TODO.md`'s all-builds list: a `dasri_free` people in
  `core/charactermodels/data/peoples.json` (102 pages) taking the raider, outrider, warden, oracle and herder tiers; the
  `nomad` label in `core/tags/52-core-tags-vocab.js` to "Free Dasri" (1,437 pages); the BF-12 sim template (208 pages);
  the Godot wardrobe manifests; the sacred-dancer tier renamed to an invented rite.
- **Not planned:** respelling the map's Nomad Country names (rivers, SITES.json, the proposals). They stay as the Train
  of Jabal's factors wrote them; docs give the Free form beside.

## 4. The desert villages (Travis, 2026-12-14: "let's also flesh out some of the scoped desert villages")

The unnamed pins of `openworld/TRADE-SCOPE.md` section 13 (Esper, W7, is built). People from
`core/simulation/PROPOSAL-JABAL-EAST-NOMADS.md` section 4.3; ground from the 2 km model. Names proposed (doc Part 3,
questions 22-25); the Train's Arabic-shaped names stay on the map beside them.

| Pin | Name | People | Ground | Lives on | Built from |
|---|---|---|---|---|---|
| W1 1270,745 | Starfall (Free *Staarfawł*; map *Qaṣr al-Kawkab*) | 450 Free | 204 m, 564 mm, East Abyss rim | saltpeter, horses, the cliff trail to the Tabisti; meteoric iron at the wadi head | new `dasri_free` row, focus `saltpeter` |
| W2 1190,671 | Horsewell (Free *Hurswał*; map *Bi'r al-Ṣafā*) | 450 Free | 502 m, 596 mm, cuesta spring line | the steppe horses; neutral ground, no raid within a day's ride | `dasri_free`, `ranch` |
| W3 1243,844 | Saltcross (Free *Sawłtk'raas*; map *Bi'r al-Malāḥa*) | 480 Free | 582 m, 486 mm, near the 48 km² playa | the salt trains' winter base for the Chakipunku fair | `dasri_free`, `salt` |
| W4 1184,935 | Riceford (Izani *Rraisforda*) | 950 Izani-Dasri | 324 m, 407 mm, Rrivar Blaca | irrigated rice, the Izani wagon post; raided from the Blaca crossing | `dasri` houses round an Izani post (`iziz_desert_oasis`) + paddies |
| W5 1172,1042 | Windrock (Dasri *Windruq*) | 450 Bowl Dasri | 465 m, 423 mm, Winda Riba | camels, goats, dates; pays the Dust-Devils and fences their plunder | `dasri`, `ranch`, walled |
| W6 1240,960 | Wagonhold (Izani *Guagonolda*) | 1,100 Izani-Dasri | 180 m, 423 mm, Bruk Loña | the last wagon stage before Upper Verge; escorts form here | `dasri` + Izani road town (toll gate, two serais) |
| W8 1172,974 | Mulberry (Izani *Malberi*) | 1,800 Izani-Dasri | 1,044 m, 1,019 mm, wet upland | rice, emmer, flax, silk, woad; the garrisons' granary and the horse fair | `dasri` + Izani granary and stud; silk shed and mulberry grove needed |

Steps (after S2 and the Dust-Devils' DD0-DD4): **V0** the `KHAMLET.CULTURES.dasri_free` row in `core/hamlet/ext/29`
with its test (wickiups, black tents, corrals, `ds_vil` store-houses; foci `ranch`, `salt`, `saltpeter`); **V1** the three
Free villages as rows with their sites; **V2** the four highway villages as Izani-Dasri rows (new pieces: paddies, silk
shed, mulberry grove, stud); **V3** names on the model (`tools/scale-model`, pins renamed, types kept) and each village's
raid state from the Dust-Devils' sim.

**Built 2026-12-14 (V0-V2; V3 paused with the sim).** `core/hamlet/ext/29-hamlet-dasri-free.js` (the `dasri_free` row on the
Dust-Devils kit's defs and the Dasri kit's stores, foci `ranch`, `salt` and its own `saltpeter`; the `ddv-*` boxes pending at
DDVFIX's footprints until that kit is captured, `KHAMLET.DSF.dims` answers them) and `core/hamlet/ext/29v-hamlet-desert-villages.js`
(the `izani_dasri` row with the foci `rice`, `silk`, `stud`, `road`, and `KHAMLET.DSV`: W1-W6 and W8 with pins, names, people and
quarters; `KHAMLET.DSV.lay(id)`). Tests `core/hamlet/ext/test-hamlet-dasri-free.js` (16) and `test-hamlet-desert-villages.js` (13).
Deviations: one hamlet's lanes hold fewer than 500 people of big houses, so a village is laid as **quarters** side by side
across its road: Horsewell two spring camps (250 + 200); Riceford the Izani post (300) and two rice quarters (325 each);
Wagonhold the wagon stage (400), an Izani quarter (300) and a herders' quarter (400); Mulberry silk, rice and stud quarters
(450 each), the granary town (300) and the emmer and flax fields (150). The paddy, the mulberry grove, the silk shed, the stud
and the toll gate are named pending boxes (`izd_*`): no kit draws them yet. Windrock is `walled` on its record; no hamlet
draws a wall yet.

### 4a. W9 Hullfall: the Station's crater (Travis, 2026-12-14: "a village that's built in an impact crater where a segment of the orbiting Station fell to earth; curved hull plates form overhangs under which a thriving scrap industry village works")

**Built 2026-12-14** as `kits/hullfall` (Travis: "work on hullfall"; the doc's defaults for questions 26-31 taken): see
`kits/hullfall/PLAN.md` section 0. The numbers below are the record's (`HLFIX`).

- **What fell.** The Station (LORE.md, "The station": a torus 24 km across, tube 1.4 km, a sector torn out and its wreckage
  trailing it) shed one piece of that trail: about 600 m of tube, its skin and frames. It came down about three centuries
  ago (the Dasri call it *the Tooth*, the piece the Broken Wheel lost) and dug a crater about 1.8 km across.
- **Where.** Pin **W9 px 1204,901** on the 5.1 model: a sharp pit already in the heightfield, floor about 1,261 m against
  1,400-1,460 m round it, 125 mm of rain, between Saltcross (W3, 1243,844) and Riceford (W4, 1184,935), about 75 km from each.
  The crater is cut into it as a `core/terrain` carve patch at build time; the pit's floor reaches the water table (one deep well and a seep).
- **The village.** Hullfall (English; Bowl Dasri *Ḥalfawl*, Free *Hałfawł*), about 700 people and mixed: Bowl Dasri smith
  families who own the cutting rights, Free Dasri haulers and plate-runners, an Izani buyers' house. The hull's plates, the
  tube's own curve (radius 700 m) bent harder by the impact, lean off the crater wall as overhangs 20-60 m deep; the shops,
  forges and houses stand in their shade, and the plate is the roof. The crater floor is the slag yard, the cutting ground
  and the market.
- **The trade.** Hull plate is hard and does not rust. It is cut with heat and saltpeter-fed charcoal (from Starfall, W1),
  split, beaten and drawn: roofing sheet sold across the desert, wire, blades and arrowheads, shield faces, rivets, the
  bracing of wells. Caravans come in empty and go out heavy (the cargo rule: every load is plate by mass on a real bed).
- **The Dust-Devils.** Hullfall sells them blades and arrowheads and is never raided: their arms come from here.
  The Bowl calls it a scandal; Hullfall calls it peace.
- **A hook.** One compartment of the segment lies sealed under the crater's north wall. The smiths have never opened it
  and say why in different ways.

Build (step **V4**, after PR 44, the Tin-Skulls, lands): no new engine. The curved plate, the vault and the wreckage field
come from `kits/tin-skulls` read in place (`40-ts-kit.js` plates and vaults, the crash record's way of placing every part
once, `TSMOD` shanties as the poorest houses) with the Station's numbers as data in a new record `HLFIX` (prefix `hlf_`;
`hf` is taken by the Hook fleet's furniture); a `KHAMLET` row `dasri_scrap` (focus `salvage`) for the village; every
wreck piece watched by `core/ruins`; the doors real leaves or hides, never voids.
