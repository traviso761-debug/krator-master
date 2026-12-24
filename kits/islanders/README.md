# kits/islanders: the Islanders kit

The Ring Sea Islanders (catalog and core/tags culture `islander`, new on 2026-10-12): the denizens of the shores and islands
of the Ring Sea, a Polynesian and Austronesian people, skilled voyagers and lately pirates. The island kingdom of Kautoa once
rivalled the Hykkousoi for naval hegemony, before the Izani Empire; the Islanders are no longer one power, but they are
everywhere on the sea (LORE.md §6.17). Their sign is the **white island moon**; their colours bark, sand and sea teal.

Two related styles, one people (the owner's brief and reference folders, 2026-10-12):

- **The West** (`style:'west'`, the western Ring Sea): after the Indonesian *rumah*. Long houses on piles under saddle roofs
  whose ridges sag and sweep up into horns: Minangkabau gonjong spikes, Batak gables leaning out over the ends, Toraja prows
  carried on a post hung with buffalo horns. Black palm-fibre thatch, dark tarred timber, gables and boards painted red,
  black and white, carved red posts. The village assembly hall follows the owner's "hall" picture: seven horned roof tiers
  stacked into a spire over carved arcades and grand stairs.
- **The East, Kautoa** (`style:'east'`): after Sumba. Square houses on piles behind verandas, a wide skirt of golden grass
  thatch and a tower of thatch rising out of it to a ridge with carved finials, woven facades in nested diamonds, megalith
  tombs before the steps. Its village hall follows the owner's "plaza" picture (a hall on carved pillars and arches under
  horned roofs), its ceremonial square the "square" picture, and its **palace** the "palace" picture.
- **Shared:** carved ancestor posts, buffalo horns, carved figures, the white moon on discs and flags, the painted bands.
  **Scrap** on the poor in both: roofs patched or wholly of corrugated iron and tin (`roof.patch`), held down with tyres,
  walls of salvage, tarps and drums.

```
cd kits/islanders && python3 build.py                      # dist/islanders.html
python3 build.py --vendor-check                             # the engine against kits/scyvoi/src (must read OK)
python3 verify.py dist/islanders.html --assert             # invariants (headless Chromium, about two minutes)
python3 verify.py dist/islanders.html --cut --views "Rumah (West) - inside (cut-away)"
python3 ../../tools/textures/pack.py kits/islanders        # (from the repo root) after a change to materials.json
```

## What is in it

| Row | West | Kautoa (East) |
|---|---|---|
| Poor houses | scrap hut, fisher's hut, shared longhut | scrap hut, garden hut, shared house |
| Houses | rumah, Batak house, tongkonan, peaked rumah | uma, twin-peaked house, clan house, long house, cross-roofed house |
| Rich houses | rumah gadang, chief's house, great tongkonan | wealthy house, great uma, noble compound, chief's house |
| Civic | assembly hall, ceremonial square, school | village hall, ceremonial square, school |
| Trade | rice farm, smallholding, rice barn, clan granaries, windmill, warehouse, smithy, market hall, kava house, trader's shophouse, weaver, potter, boat-chandler | farmstead, smallholding, granary, village granary, windmill, warehouse, smithy, market hall, palm-wine and kava house, trader's shop, ikat weaver, potter, chandler |
| Trades II (every Voth census trade) | spirit house (temple), bakehouse, butcher's and smokehouse, tannery and tapa house, healer's house, guest longhouse, harbourmaster's house, beacon tower, coral quarry, sulphur diggings, salt works, stock pens, buffalo byre | ancestor temple, bakehouse, butcher's and smokehouse, tannery and tapa house, healer's house, guest house, harbourmaster's house, beacon tower, coral quarry, sulphur diggings, salt works, stock pens, buffalo byre, envoys' compound |
| Defence | palisade, palisade gate, watch tower, barracks | coral wall, town gate, watch tower, barracks |
| Palace | | the palace of Kautoa: a walled compound of seven courts (gate court, ceremonial court, the great audience hall under a 44 m ribbed spire, the inner court with the king's, queen's and heir's houses, the kitchens and granaries, the ancestors' shrine, the treasury and garden) |
| Harbours (on the shore) | fishing dock, dockyard (two slipway sheds, hulls on the slips, ring piers), harbour warehouse, quay and cargo shed, war-canoe shed, ferry landing | fishing dock, dockyard (a double canoe half built, ring piers), quay and cargo shed, drua shed, ferry landing |
| Camp shelters (core/camp; the isle demo's farming camps) | | lean-to, round hut, A-frame (two households), long shelter (four), camp kitchen (earth oven), camp store: poles, palm mats and grass thatch |
| Mines and ore | mine (adit, windlass shaft, sorting shed) | mine |
| Resource nodes | from kits/resources (read in place): iron, copper, gold, tin, silver, rare earth, coal, sulfur, saltpeter and oil in three grades; a mine works the nearest it can (never oil: a derrick's) within 400 m, the grade setting its yield | |
| Gardens and stock | placeholder flora: coconut, banana, taro, breadfruit, rice paddy; the fauna kit's pig, hen, duck, water buffalo | |

Every building is tagged with culture, types, wealth, style (`west` | `east`) and role (and a job where one fits); every one
with an interior opens in the cut-away and is furnished from the catalog (`islander_common_*`, `islander_court_*`, the poor
and trade sets, scrap and the jobs file) through core/furnish. The windmills' sails turn. Both sets carry every trade the Voth city's census lists (`IS_TRADES`, checked by `verify.py --assert`), and the two sets overlap more (owner, 2026-10-14): Kautoa's long house, chief's house and public houses take its village hall's broad crossed saddles, the West's peaked rumah, spirit house and beacon take Kautoa's pointed peak. The larger Islander vessels (the
drua, the kora-kora, the pirates' lanong) are in `kits/ringsea`.

## How it is made

Forked from `kits/scyvoi`: the engine is `core/engine`, read in place (its README; MODULARITY-PLAN.md step 2), its alternative materials and gable takes `31-alt-takes.js`. The
kit's identity and palette are `src/26k-kit.js`; the shared toolkit `40-42` (piles, walls, the horned saddle roof and the
spire roof as thick shells with scrap patching, carved posts and finials, rooms); the West's houses `50`, its civic, trade,
harbour and defence buildings `52-55`; the East's `60`, `62-65`; the palace `66`; the shore and the sea `90h`. See `API.md`
for the fragments and the rules, `KNOWN_ISSUES.md` for what is open.

**Textures.** The library's thatch, bamboo, reed mat, corrugated iron, tin, carved wood, tarred timber, coral stone, sand and
the tapa sheet (`materials.json`). The painted motifs are canvas STAND-INS (`28-is-paint.js`) until the owner's sheets come;
the prompts are in `core/materials/PLAN.md` (Islanders).

## Doors and glass (core/door, 2026-11-03)

The owner: "remove all dark voids and make all windows, doors and portals actual doors or windows that have transparency". The page loads `core/door` (KDOOR, KGLASS, KDOORHOST) and the engine draws it (`core/engine/36o-open.js`: `svLeaf`, `svDoorway`, `svPane`, `svRoom`). A door leaf is a KDOOR record with a stable id (`<def key>.<placement>.d<n>`), shut unless the builder drew it standing open; **E** opens or shuts the one within reach (walking or flying), and `KDOOR.open(id, {by: 'npc'})` does the same for a quest or an NPC. A door on a body with nothing behind it is locked. `_api.openings()`, `_api.doorExport()` and `_api.doorState()` are on the probe. Where the page has `core/walk`, each door's doorway is blocked while it is shut and clear while open (`KDOOR.walk`), and any wall box standing in an unlocked doorway is switched off (`svOpenWalk`).

What it changed here: every door `isWall` cuts has its plank leaf (shut, it opens into the room); the Kautoa corner towers', the palace wall towers' doors and the granary's hatch are locked leaves (solid bodies); the windmill tower's dark window is the room card. Windows stay clear unglazed openings with their shutters: the Islanders glaze nothing. The isle demo's city page builds the kit dry (`bundles.py` ISK), so there the leaves are drawn shut into the buckets with no records.

## The Order of Historians at Kautoa (HM-12; core/hall, 2026-12-07)

`python3 tools/build.py kits/islanders --chapters` writes `dist/islanders-chapters.html` (manifest `build-manifest-chapters.json`;
the kit's sheet `dist/islanders.html` is unchanged): the Order's chapterhouse at Kautoa (`core/hall/PLAN-CHAPTERHOUSES.md`, the
row HM-12), core/hall's record (`KHALL.chapter`, node HM-12, seed 39211) drawn by `KHALL.drawChapter` through the core/engine
adapter (`core/hall/host/90-hall-engine-chapter.js`, `hceDraw`) in Kautoa's dress (`extra/71-is-hall-chapter.js`: `ISHALL`, the
kit's spec on core/hall; `isHcDress`; the def `ie-order-chapter`, seed 39201). The whole house stands on a plank deck on a grid
of piles (lift 1.8 m), a flight up to the gate between two carved posts with no ancestor on them (painted rings, lozenges, the
white moon: `isHcPost`); bamboo walls, golden thatch hips (`isHip`) on the ranges; the drum under a Sumba spire (`isSpire`: the
skirt dropping past the wall head, the tower of thatch, the short ridge) with the mast out of its ridge, which is the aerial; the
tower over the whisper cell a timber tower with a thatch skirt and a thatch cap over the Order's bell; woven panels (`patWeave`)
on the upper galleries. Variants: whole, ground cut, upper cut (the cut storey's rooms opened, the Order's Oidong pieces placed
with FURNISH: the page bundles the catalog's `oidong` culture). The page's one row is `extra/89-is-chapter-rows.js`, in place
of `src/89-rows.js`. `python3 verify.py dist/islanders-chapters.html --assert` runs the kit's checks less those that need the
whole sheet (every def placed, the mines on their nodes, the fauna) and the halls' own (`kits/iziz-vernacular/hall_verify.py`,
chapters mode: hall-records, hall-layouts, chapterhouses).

## The modular houses (ISMOD; core/modhouse, 2026-12-14)

`python3 tools/build.py kits/islanders --modular` writes `dist/islanders-modular.html` (manifest `build-manifest-modular.json`; the
sheet `dist/islanders.html` is unchanged): the Islanders' ordinary houses as records on core/modhouse (`PLAN-MODULAR-HOUSES.md`).
`extra/88p-is-mod-record.js` is the record (`ISMOD`, `[G data]`): style west, east or mixed; setting inland, shore or water
(Hook's Strand: the deck 1.8 m over the water); state new, kept, worn, patched or abandoned; trade; a Kautoan house's rank (1 to
3, the tower's height). The frames: West hut, longhut, rumah, Batak house, tongkonan, rumah gadang and hull house; Kautoan hut,
longhut, uma, hipped house, twin peaks, clan house and noble compound. A rumah, gadang or longhut grows by a bay (`ISMOD.grow`).
The rooms come from one plan (`roomPlan`) that the drawer's partitions and the interior item both read. No black voids: every
door a leaf, every window a blind, shutter or (the rich, two at most) a pane; an open hole is refused by the rules.
`extra/88r-is-mod-houses.js` draws a record through `iwHouse` and `ieHouse` (and its own hull house and ruin), cuts each planned
door and counts it in `KDOORCUT.islanders`; seven defs `is-mod-<style>-<wealth>` (seeds 9601-9607, the last over the water).
`extra/89m-is-mod-rows.js` is the page's rows, in place of `src/89-rows.js`; `extra/91z-is-mod-world.js` watches the abandoned
houses with core/ruins. `?interiors=1` furnishes the rooms (kits/interiors' `islanders` set).

```
node kits/islanders/tests/test-is-mod.js
python3 verify.py dist/islanders-modular.html --assert --interiors
python3 tools/asbuilt/asbuilt.py kits/islanders/dist/islanders-modular.html --adapter islanders-modular --out kits/islanders/asbuilt --no-snap --no-png --assert tools/asbuilt/budgets.json
```

The verify runs the kit's checks less those that need the whole sheet (every def placed, trades, mines, fauna) and adds
`islanders-modular` (every record keeps its rules, every planned door cut, every frame drawn, its negative) and, with
`--interiors`, `islanders-modular-interiors`. The as-built review is `asbuilt/REVIEW.md`.

## Tei Lete, the Red Tails' cove (KRMOD; PF-02, 2026-12-14)

`python3 tools/build.py kits/islanders --rovers` writes `dist/islanders-rovers.html` (manifest `build-manifest-rovers.json`; the
sheet and the modular page are unchanged): the Kautoan sea-rovers' mangrove cove (`PLAN-SEA-ROVERS.md`), the first kit on
`KCAMP.pirateCove` (`core/camp/53-camp-pirate-cove.js`, the cove form of the outlaw HQ contract). `extra/88s-kr-mod-record.js` is
`KRMOD` (`[G data]`), a preset over ISMOD: Kautoan houses over the water by standing (oar, hand, kapitan), the cove's stage
setting their state, the grafts (the White Moon and Red Tail jack, float racks, a patched tanja sail, carved jambs, a lantaka, a
prize capstan) from the modhouse donors, the prop-root skirt; `KRMOD.cove(o)` lays the cove record (the census's houses, then the
strand sized from their lots and the pieces' boxes) and `KRMOD.chart(seed)` a stick chart. `extra/88t-kr-pieces.js` draws ten
`kr-*` pieces (seeds 9701-9710: chart house, pile store, ransom cage, tar works, root berth, mast tree, pass boom, offering raft,
careening spit, ancestor shrine), the three rover houses (`kr-mod-oar|hand|kapitan`, 9711-9713) and the whole cove (`kr-cove`,
9714) from one record. `extra/89k-kr-rows.js` is the page's rows.

```
node kits/islanders/tests/test-kr-mod.js
node core/camp/test-camp-pirate-cove.js
python3 verify.py dist/islanders-rovers.html --assert --interiors
python3 tools/asbuilt/asbuilt.py kits/islanders/dist/islanders-rovers.html --adapter islanders-rovers --out /tmp/asb-rovers --no-snap --no-png --assert tools/asbuilt/budgets.json
```

The verify adds `rovers-cove` (every rover house keeps ISMOD's and KRMOD's rules, every planned door cut including the cove's own
houses, the cove keeps the contract with a berth for each hull; negatives: a hull without its berth, a door left an open hole).
The as-built read is in `asbuilt/REVIEW.md`, "The rovers' houses".
