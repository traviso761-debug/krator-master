# The Bowl's places on their ground: site blueprints and sim deployment plans (plan, 2026-11-29)

The brief (from the session that started this one, for the owner): *a site blueprint and a sim deployment plan for every
settlement and nomadic camp in the Bowl, each referring to the real open-world topography and terrain at its site.* So
this file takes the places `BOWL_TUNE` declares (`core/region/data/bowl-tune.js`) and puts each one on the ground the
scale model actually gives it: **Jabal and its hinterland, the four Dasri bands, Mantis and its hinterland, Solta,
Eidolon and its hinterland, Parabola and Esper**. The region's other ten sites are not the Bowl's; section 10 says where
each one's plan already lives.

Everything here is *proposed* unless it quotes the owner, a settled plan or a measurement. **Nothing in `bowl-tune.js`,
`core/simulation` or the scale model is changed by this file**; where the ground disagrees with the tune, the section
says so and the change is listed as owed (section 11), for a session that runs `test-bowl.js` after it.

## Native Godot, no HTML step (the owner, 2026-11-29)

The owner: *"i want to trial making these builds natively in godot and skipping the html steps."* That matches the
direction `GODOT-PLAN.md` and `HANDOFF-REBUILD.md` record on `claude/integration-4` (HTML viewers phased out for a single
Godot host; settlements ported **when placed onto a cut open-world slice with a running sim**, the sequence Oidong /
High Rift, then Xanadu, then **the Catch and the Bowl**). So every blueprint below targets a **Godot-native build**, and
none of them goes through a three.js page. What makes that possible already exists on `claude/integration-4` (this branch
starts from `claude/lore-1129`, so none of it is in this checkout yet):

| Piece | On integration-4 | What the Bowl's places use it for |
|---|---|---|
| **The region host** | `godot/catch_bowl.tscn`, `godot/krator/catch_bowl.gd` (+ `_coast`, `_flora`, `_grass`, `_landforms`, `_rocks`, `_network`, `_arcologies`), `godot/data/catch-bowl/` | the ground every place stands on. It samples **the same 5.1 model at 2 km** (642 x 529 samples), so every number in this file holds on it as it is. Its POI system (`--at=jabal`) is where each place is entered |
| **Packed building kits** | `godot/data/kits/` (`tools/kit_pack.py`, 78 kits): **`dasri`, `iziz-vernacular`, `talia`, `pylon`, `yuni`, `ancients`, `tents`, `desert-nomads`** | the vernacular streets, houses, serais, tents, read as `.glb` instances (the skill's hybrid pattern) |
| **The arcologies** | `godot/data/catch-bowl/arcologies/` (`arckibuz.glb`, `parabola.glb`, `hill.glb`, `monolith.glb`), `catch_bowl_arcologies.gd` | Eidolon's Arckibuz and Parabola's ruin, already exported |
| **Hero rigs** | `godot/data/catch_bowl/dasri_saqiya_salt_rake_rig.glb` (and four more) | Solta's and Esper's working water and salt machinery |
| **The sim, exported from node** | `openworld/oidong-highrift/tools/export-sim.js` writes `sim.json` + `golden.json`; `godot/krator/valley_traffic.gd` replays every carrier on the region's roads; `godot/tests/sim/ksim.gd` is `core/simulation`'s motion in GDScript | `BOWL_TUNE.valley` / `.join` run **in node** (they are `[G data]`: no page is needed to run them), export the Bowl's year, and Godot replays its caravans and bands |
| **Embodied crowds** | `godot/skywatch/sw_sim_layer.gd`, `godot/krator/sim_crowd.gd` (720 citizens, rigged `KCharFigure` pools from `peoples.json`, zero box NPCs, a zero ledger residual) | the presented town's people when the player is inside Jabal, Mantis or Eidolon |
| **The rules** | `godot/CLAUDE.md`, `.claude/skills/godot-worldbuilding/` (20 pitfalls) | read before writing any of it; several bear on these sites directly (below) |

**The pipeline, per place**, replacing the "page, bake, `48s laidVillage`" route `PLAN-SITES.md` assumed:

1. **The data side runs in node, headless.** `core/city` (towns), `core/hamlet` (Solta, Esper, the rings' villages),
   `core/camp` (the bands) and `BOWL_TUNE` are all `[G data]`: a small `openworld/catch-bowl/tools/export-*.js` per kind
   lays each place on this file's blueprint and writes its records (lots, streets, walls, gates, fields, pitches, tagged
   ids) to `godot/data/catch-bowl/places/<id>.json`, as `export-sim.js` does for Oidong's week.
2. **Godot builds it natively** under `godot/catch_bowl/<place>/`: native GDScript for what meets the terrain and the
   heroes (Jabal's rise, levee and citadel; Eidolon's pit cut and curtain; Parabola's bench; Esper's canal; Solta's pans),
   kit `.glb` instances for the vernacular (the skill's hybrid pattern), placed from the exported records so the layout
   stays the one `core/city` decided.
3. **The sim is exported and replayed**: `openworld/catch-bowl/tools/export-sim.js` (new, on the Oidong pattern) runs the
   Bowl's year and writes `godot/data/catch-bowl/sim.json`; `valley_traffic.gd` lays the carriers on
   `catch_bowl_network.gd`'s roads and the bands on their tracks; a presented town gets `sim_crowd.gd`.
4. **Verified in Godot, not in a browser**: a headless test per place in `godot/tests/catchbowl/` (walker across every
   gate, `0` box NPCs, ledger residual `0.00000`, every lot on the ground), then **non-headless Vulkan Forward+ shots**,
   inspected, before anything is called done (`godot/CLAUDE.md` rule 1).

**The Godot rules that bear on these sites** (`godot/CLAUDE.md`):

- **Gravity-fed water** ("never place pumped waterfalls on high towers/terraces without an upslope catchment"): Esper's
  contour canal, Parabola's upslope cisterns and Jabal's *birka* at the foot of its own catchment already obey it. **Eidolon's
  rooftop head-tank does not on its own**: it is storage filled from the catchment and the wells, and must be drawn and
  described that way, not as a source.
- **Physical support and access** for every raised terrace and gate tower: Jabal's citadel on the rise, Mantis's merchant
  towers and Eidolon's curtain towers each need their stairs and supports drawn.
- **Zero English in-world**: the gates' names here (Bab al-Jabal, the Caravan Gate) are HUD and tooltip names; on the
  architecture they are plaques in Dasri, Izani and Yuni script from `lore/tongues-of-krator.html`.
- **The lake and Jabal**: the region host contours "the Great Bowl Salt Lake". Jabal's hollow is 48 m *below* that
  lake's level (section 2), so the host's water must stay inside its mask there and never fill by a level plane. A check
  in section 12.

## How the ground was measured, and what that ground is

`openworld/catch-bowl/tools/site_survey.py` (new, read-only) measures every number below and draws the figures:

```powershell
python openworld/catch-bowl/tools/site_survey.py
```

It reads the scale model's own data (`tools/scale-model/model/data`: `h.png` heights, `wl.png` water, `p.png` rain,
`tm`/`tw`/`tc`/`th` temperatures, `c.png` climate class, `rivers.json`, `basins.json`) through `survey.py`'s loader, and
the roads from `openworld/network-proposal/net51.json`. It writes only `openworld/catch-bowl/blueprints/`: one figure per
place, `fig-bands.png`, `fig-bowl.png`, and `sites.json` with every figure this plan quotes.

**The ground is the 2 km model, because there is no other yet.** The three.js region is not cut (`PLAN.md` B1), and
the Godot region host on integration-4 samples the same raster at the same 2 km; `core/world`'s `WORLD.H` at 1:1 is
this raster upsampled and relief-detailed at run time. So:

- every number is a 2 km cell's; **"relief within 5 km" is bicubic interpolation of 2-3 cells, not data**, and the
  figures' 500 m shading is the same interpolation. A town of 15,000 is about a square kilometre: half a cell. The
  blueprints place districts by *which side of the pin* the ground favours, never by a contour the model cannot hold.
- if the Godot host gains finer ground (a relief pass under its 2 km samples), rerun the tool against that ground. The
  5 km relief and the slopes will move most; the water, the rivers, the roads and the 20 km figures should hold.
- "the cut" below means the region's six polygons, which the Godot host covers exactly (its box is the region's); a
  place or band outside them is outside both.

**The measures**, so the tables read plainly:

| Measure | What it is |
|---|---|
| slope, aspect | the 2 km gradient at the pin, m/km, and the compass direction the ground falls toward |
| relief 5/10/20 km | highest minus lowest ground in a disc of that radius (5 km: interpolated) |
| enclosed | of 24 bearings, how many meet ground 100 m above the pin within 10 km: 0 is open plain, 24 a bowl |
| arable | 2 km cells under 40 m/km, dry, under 3,000 m, not sabkha, with 250 mm of rain **or** a perennial river within 4 km to lead a canal from. A cell where a ring's fields can be *searched for*, not a field |
| grazing | cells under 200 m/km with 80 mm of rain that are not arable; plus, in practice, the fallow and stubble of the arable |
| sabkha | Bowl floor under -1,100 m within 30 km of the salt lakes' water and more than 4 km from a perennial river |
| flood | the area (km²) that drains through the pin's cell, and the largest through any cell within 3 km (D8 on the 2 km grid) |
| tracks | least-cost ways on the 2 km grid: distance x (1 + (grade / 5 %)²), x8 over 12 %, water barred, net51 roads at 0.6. What the ground *allows*; B3 lays the roads |
| pressure | the model's own `1.6 * exp(-h / 8000)` atm (`model/src/33-hover.js`) |

![The Bowl, its six places and the five trade lanes on the ground](blueprints/fig-bowl.png)

## 0. What the ground says, in ten lines

1. **Three of the four Dasri bands' declared grounds are not grazing; they are the wall.** `T.nomads.at` puts the Bani
   Sabkha at 4,522 m, the Bani Rakhm at 4,526 m and the Bani Thalj at 3,991 m, all three in the `e badlands` polygon,
   **outside the region's cut**. Only the Bani Ghubar's point (-121 m, 298 mm) is on a fan. Section 3 re-sites all four
   on measured winter fans and summer pastures inside the cut; the census and the economy do not change, only `at`.
   **APPLIED 2026-11-29** (the owner: *"apply the re site coords"*): `T.nomads.at` and a new `T.nomads.summer`.
2. **Jabal's pin is on the Ḥmm's delta, 48 m below the level of the salt lake 17 km away**, with 3,388 km² of drainage
   through its cell (the Rvr Ḥmm, 120 m³/s, and the Brk Ǧbl, 21 m³/s, pass 4-6 km east). The city goes on the rise
   4.5 km SSW (+61 m) and the delta becomes its fields, behind levees.
3. **Jabal has no road within 12 km.** Yuni's highway passes 28 km NW and nothing else of the network reaches it. Its
   main gate faces NW, onto a spur to that highway, which is also the salt road west.
4. **Parabola has no gentle ground within 18 km and no water within 43 km.** It is a 181 m/km flank with 5,434 m of
   relief in 20 km. The arcology keeps its `bench`, its water is catchment cisterns (which the tune's 200,000 l a day
   fits), and **the north road's mustering ground goes to the foot of the flank, 18 km NNE at -662 m**.
5. **Eidolon's three roads leave NW, S and SE**, not N, S, E and W as `settlements/eidolon/PLAN.md` gates them; and 276
   km² of its 20 km disc lies outside the cut, to the north. Two gates turn; the ring's farms go S, W and E.
6. **Solta's pin is on the sabkha**, 7 km from the brine: right for the pans, wrong for the works yard, which goes 2 km
   north onto firm ground. It is open ground on every bearing (0 of 24 enclosed): no natural defence at all.
7. **Esper stood 231 m above its river**, at 895 m with the Bruk cedra 10 km SSW at 664 m. **MOVED 2026-11-29** (the
   owner: *"we can move esper by its river"*; scale model edit 41): now **px 1037,1085**, 763 m, 2 km from the river
   and 15 m above its bed, with a short leat in place of the 17 km canal (section 8).
8. **Mantis's ground is the kindest in the Bowl**: 1,553 mm, a fresh lake 2 km west, a 107 m rise 4.5 km ESE, and four
   highways meeting 2 km off. Nothing in its tune is forbidden by its ground.
9. **The five trade lanes are walkable as the tune times them**, and four are 5-19 % *shorter* on the ground than the
   tune's straight line x 1.25. The exception is `trade.solta.arcology`: 508 km on the ground with 4,751 m of climbing,
   against the tune's 446 km, so two days longer (section 9).
10. **The tune's `deadheat` window (year days 20-70) was declared and read by nothing.** **The outdoor heat turn is
   now in the tune** (the owner, 2026-11-29: *"add the outdoor heat turn"*; `T.heat`): section 1.

## The places at a glance

| Place | Px | Elev | Air | Climate, rain | Warm / cold month, record | Slope | Relief 5/10/20 km | Water | Roads within 12 km | Enclosed |
|---|---|---|---|---|---|---|---|---|---|---|
| **Jabal** | 1225,1149 | -1,206 m | 1.86 atm | BSh, 533 mm | 39 / 19, **47 °C** | 9 m/km, NE | 87 / 178 / 657 m | Brk Ǧbl 4 km, Rvr Ḥmm 6 km; salt lake 17 km | **none** (Yuni's highway 28 km NW) | 10/24 |
| **Mantis** | 1113,1164 | -978 m | 1.81 atm | **Am, 1,553 mm** | 34 / 22, 39 °C | 37 m/km, W | 258 / 333 / 470 m | fresh lake 2 km W | four: Yuni's (E), three Izani (SSE) | 9/24 |
| **Solta** | 1169,1150 | -1,115 m | 1.84 atm | BSh, 659 mm | 38 / 19, 46 °C | 12 m/km, SSW | 80 / 114 / 295 m | brine 7 km NW; Rvr Ḥdd 20 km, Brk Qmr 24 km | Yuni's highway, 2 km (E-W) | **0/24** |
| **Eidolon** | 1016,1058 | 2,119 m | 1.23 atm | Cfa, 847 mm | 22 / 2, 29 °C | 6 m/km, S | 65 / 152 / 718 m | **none**; Rrivar Loña's head 22 km N | five: to Iziz (NW), Parabola (S), Yuni and Mantis (SE), Iziz-Mantis (4 km) | 0/24 |
| **Parabola** | 970,1186 | 1,716 m | 1.29 atm | BSk, 314 mm | 26 / 4, 35 °C | **181 m/km, N** | 1,816 / 3,537 / 5,434 m | **none within 43 km** (dry wadis) | three, all leaving E/ENE | 12/24 |
| **Esper** (moved, edit 41) | **1037,1085** | 763 m | 1.45 atm | BWh, 204 mm (irrigated) | 29 / 11, 38 °C | 20 m/km, S | 228 / 510 / 1,085 m | **Bruk cedra 2 km, its bed 15 m below** | none (the Yuni road 28 km N) | 9/24 |

| Place | Arable / grazing in 20 km | in 30 km | Sabkha in 20 km | Outside the cut (20 km disc) | Flood: pin / within 3 km | Highest within 5 km |
|---|---|---|---|---|---|---|
| Jabal | 892 / 180 km² | 1,644 / 880 | 180 km² | 0 | **3,388 / 3,564 km²** | -1,145 m (+61), 4.5 km SSW |
| Mantis | 904 / 92 | 2,100 / 216 | 4 | 0 | 16 / 28 | -871 m (+107), 4.5 km ESE |
| Solta | 588 / 0 | 1,632 / 80 | **336** | 0 | 12 / 48 | -1,074 m (+41), 4.5 km ENE |
| Eidolon | 1,100 / 168 (892 in the cut) | 2,172 / 664 | 0 | **276 km²** | 16 / 24 | 2,145 m (+26), 4.5 km NNE |
| Parabola | **8** / 1,048 | 64 / 1,940 | 0 | 556 km² | 88 / 92 | 2,514 m (+798), 4.5 km SSW |
| Esper (moved) | 808 / 460 | 1,384 / 1,452 | 0 | 0 | 16 / 48 | 884 m (+121), 4.5 km NNE |

Every place is inside the `the bowl` polygon.

---

## 1. How a blueprint lands, and how the tune deploys (the common part)

**Laid in node, built in Godot** (the section above). **Jabal, Mantis and Eidolon** are `core/city` layouts exported
from node and built under `godot/catch_bowl/<place>/` (Eidolon's own plan, `settlements/eidolon/PLAN.md`, keeps its
`core/city` design; only its target changes from `dist/eidolon.html` to Godot). **Solta and Esper** are `core/hamlet`
rows (`dasri-salt` and `dasri`, `PLAN-SITES.md` section 1), exported and built the same way. **Parabola** is a native
`bench` cut in GDScript with `parabola.glb` on it. **The bands** are `core/camp` bands on `KCAMP.world`, their pitches
exported and drawn from the `tents` and `desert-nomads` packs. **The rings** are not drawn as towns: `core/hamlet`
villages, fields and herds on the arable and grazing cells this survey finds. Where `PLAN-SITES.md` and the sections
below still say "page" or `48s`, read "the node export and its Godot builder".

**How `BOWL_TUNE` deploys on `core/simulation`** (read off `T.valley`, unchanged):

- A place is a settlement at its `T.px` position, **one actor to 25 people** (`o.scale`): Jabal and Mantis 600 actors,
  Eidolon 400, Solta 16, Parabola 18, Esper 9. A ring is a settlement of its own at **200 people an actor**, placed 12 km
  east and 12 km south of its town (the position only times its lane, 600 minutes, whatever the ground); a band is a
  settlement at its `at`, 25 people an actor.
- Its **works** are generated: a market (crew a tenth of the people, at most 200), the wells (4 %), one works per good it
  makes (12 % each; divers 6 %), Solta's pans (35 % per pan good, the cool months only), the caravanserais' wells and
  fodder yards (2 % each) and the repairs (2 %, at least 10). A ring's works are farms, herders and woodcutters. **The
  deployment plan for each place below maps every one of these works to a district on its ground**, so a Godot build that
  presents the settlement puts each workplace where its blueprint says.
- Its **people** are `roles` with schedules (`core/simulation/SCHEMA.md`, `roles.json`: `sched` spans, `scheds` with a
  `week`), living in `places` (`places-*.json`: `activities`, `hours`, `posts`). The Bowl floor gets one schedule rule the
  rest of the repo has not needed: **the hot-floor day** (below).
- Its **caravans** are the tune's roads (`T.trade`, the ring `lane.*`, the bands' `home.*`): carriers with `minutes`
  measured off the straight line x 1.25 at 30 km a day. In Godot they are replayed by `valley_traffic.gd`, and a presented town receives them as `events` (`kind: 'caravan'`) through
  `ports` at the gates this survey measured.

**The hot-floor day** (*proposed*, for every role on the floor: Jabal, Mantis, Solta, the bands' winter grounds). The
floor's warm month is 34-39 °C with records of 39-47 °C under 1.8 atm. Work runs **04-11 and 16-20**, a long midday
indoors (`rest` in the house's coolest room, the wind-tower's foot), the market opening again at dusk (`hours:
{trade: [16, 23]}` beside its morning). Eidolon (22 °C warm month) and Parabola (26 °C) keep an ordinary day.

**The outdoor heat turn** (*built*, the owner, 2026-11-29: *"add the outdoor heat turn"*; `BOWL_TUNE.heat`). In the
`deadheat` window (year days 20-70) the outdoor works **on the floor's hottest ground** turn to the night and make
**0.4 of their rate**: at **Jabal** (record 47 °C) the brick-fields, at **Solta** (46 °C) the salt and gypsum pans,
and in **Jabal's countryside** every field, grove, herd and woodlot. It is `seasonRate: {deadheat: 0.4}` on those works,
which `core/simulation`'s season module already reads, so nothing in `core/` changed. Jabal's looms, smiths and coffee
roasters, the wells and the serais run on. **A year's make is kept**: each turned work's rate is raised by `1 / (1 - 0.6 x
the window's share of its working year)`, so the crews make up the dead heat in the cool months and every census and make
figure stands. Mantis (34 °C warm month: the hot-floor day without the turn), the uplands and the bands (on their summer
pastures in the window) do not turn. `test-bowl.js` checks it on the run's own clock, with a negative.
**Ruled** (the owner, 2026-11-29: *"Keep the overlap"*): the tune's `pans` window [300, 90] *contains* `deadheat`
[20, 70], and that stands, so Solta's pans are raked by night in their last weeks, as salt-workers in real heat do.

**Raids** (`PLAN-RAIDS.md`): *proposed* `orderliness` the Bowl 0.30, Jabal 0.70. BF-05 the Salt-Thirsters (HQ a
collapsed culvert east of Mantis, a sub-camp at Solta), BF-06 the Glass-Eaters (a sub-camp on the Jabal desert tracks).
Each blueprint names the ground a camp's `KCAMP.outlawCamp` search should be given; the camps are pitched once B3 lays
the roads, out of the road's line of sight.

---

## 2. Jabal: the Sheikhdom's seat on the Ḥmm delta

![Jabal on its ground](blueprints/fig-jabal.png)

### The ground

| | |
|---|---|
| Pin | px 1225,1149, **-1,206 m**, 1.86 atm. BSh, 533 mm; mean 29 °C, warm month 39 °C, cold 19 °C, record **47 °C** |
| Lie | 9 m/km falling NE toward the rivers; median 13 m/km in 10 km. Relief 87 m (5 km), 178 m (10 km), 657 m (20 km): a low delta under a long rise to the south |
| Water | **Brk Ǧbl** (perennial, 20.9 m³/s, bed -1,217 m) 4.4 km E, joining the **Rvr Ḥmm** (perennial, 120 m³/s, bed -1,223 m) 5.7 km ENE, which runs NW into the salt lake (-1,158 m) 17 km off. The Wādī al-Jabal (7.4 m³/s in flood) ends dry 26 km SE |
| The lake below and above | the pin is **48 m under the salt lake's level**. The model keeps the lake inside its mask, so Jabal stays dry in a host that respects the mask, but the ground is a closed delta hollow: groundwater near the surface, a sabkha of 180 km² within 20 km |
| Arable, grazing | 892 km² arable in 20 km (the delta and the south fan), 180 km² of grazing; 1,644 and 880 km² in 30 km. All inside the cut |
| Roads | **no net51 road within 12 km.** Yuni's highway to Mantis passes 28 km NW (px 1216,1138), kept and decayed in stretches |
| Floods | **3,388 km² drains through the pin's cell**: the Ḥmm's whole catchment. The worst flood exposure of any Bowl place |
| Defence | the rise SSW is the only high ground (+61 m in 4.5 km); 10 of 24 bearings meet ground 100 m up within 10 km (the south and east); the rivers E and NE are a moat, the sabkha N and NW a flank nobody attacks across |

### The blueprint

Jabal is `kits/dasri`'s urban `ds_jabal_*` register laid on `core/city` (`PLAN-SITES.md` section 3, unchanged), and the
ground decides three things that plan left open: **which way the city faces, where it stands off the flood, and where
its gates go.**

- **The city stands on the rise, not on the pin.** The citadel (the Sheikh's Rock-Palace / Mafraj Citadel, `o.cliff`
  massing) crowns the rise's flank about 3 km SSW of the pin; the upper quarter of rich tower-houses steps down its
  north face; the souq, the two *funduqs* and the *wakala* sit at its foot on the terrace; the poor and middling
  tower-house quarters run downhill toward the delta. Nothing permanent goes below about -1,215 m (the Brk Ǧbl's bed),
  and the lowest quarter stands on a raised platform (`core/city` lot plinths; the kit's battered retaining skirt).
- **The flood is the delta's, and the city answers it.** A **levee and a spillway** along the Brk Ǧbl's west bank; the
  *birka* cisterns at the foot of the city's own small catchment (the rise), not on the river; the date gardens on the
  levee's dry side. This is what Mesopotamian delta towns did, and it is why the city faces the rise.
- **Walls and gates.** A curtain round the upper city and the souq (`ds_jabal` wall pieces; about 1.4 km by 1 km),
  the citadel its own enclosure. **Bab al-Jabal faces NW**, onto the salt road and a 28 km spur to Yuni's highway:
  it is the Train's gate, the *funduqs* and the *wakala* just inside it and the Train's yards and pens outside. **Bab al-Nahr
  faces NE**, to the Ḥmm bridge (a causeway over the delta, `core/city` primitive) and the delta's fields. A postern
  south to the fan fields and the bands' summer track.
- **Fields and pens.** The delta fields between the Ḥmm and the Ǧbl and down toward the lake (dates, rice and millet on
  canals, `CROPS.forBiome('sedesert')` with the dense-air `bell-date`); the south fan's rain-fed fields above the town;
  the brick-fields and kilns on the delta clay outside Bab al-Nahr. The Train's beast pens and the **bands' market
  pitch** outside Bab al-Jabal, about 7 km WSW of the pin, downwind and off the levee.
- **No building on the sabkha** (N and NW, 180 km²): it is salt-crust (`core/hazard`'s crust, `PLAN-HAZARDS.md`) and
  the BF-06 sub-camp's approach.

**Built by**: in node, `core/city` (streets, lots, the levee and causeway as primitives), `core/hamlet` `dasri` for the
ring's villages, `kits/crops`, `core/camp` for the bands' market pitch and `core/tags` for every record, exported to
`godot/data/catch-bowl/places/sa5o6dvjdv.json`; in Godot (`godot/catch_bowl/jabal/`), the rise, the levee, the citadel
and the *birka* as native GDScript, the tower-houses, souq and *funduqs* from the packed **`dasri`** kit `.glb`, the
rivers and *birka* on the `core/water` shader rig (`water_still.gdshader`), the heat and the crust through the region
host's hazard telemetry.

### Census and districts (15,000, the tune's)

| District | Where on the ground | People | The tune's works there |
|---|---|---:|---|
| The citadel and the Rock-Palace | the rise's flank, ~3 km SSW of the pin | 800 | (the Sheikh's household and guard; no works) |
| The upper quarter | the rise's north face | 2,000 | `coffee` (the *samsarah*) |
| The souq, the *funduqs*, the *wakala* | the terrace at the rise's foot, inside Bab al-Jabal | 1,500 | `market`, `serai.well`, `serai.fodder`, `repairs` |
| The Train's yards | outside Bab al-Jabal, NW | 1,700 | the Train's carriers (`caravan.train`, `caravan.train.salt`), `tools` (the smiths) |
| The tower-house quarters | the slope down to the levee | 8,500 | `brick` (kilns outside Bab al-Nahr), `cloth` (weaver-dyers) |
| The river quarter | behind the levee by the Brk Ǧbl | 500 | `well` (the river intakes and the *birka*), tanners and dyers |
| **Total** | | **15,000** | |

### The ring (9,500, the tune's)

The **Ḥmm-Ǧbl delta** (between the rivers and down toward the lake, NE to NW of the town) and the **south fan** (rain
fields 5-15 km S). **The ground carries it easily.** The ring's grain, 5,700 t a year, wants about 29 km² of fields at 2
t/ha irrigated, and its dates (1,100 t) about 2 km² of groves: three per cent of the 892 km² of arable within 20 km. Its
meat, 995 t, is about 66,000 head of small stock at the bands' own 15 kg a head; at roughly a head a hectare on 533 mm
steppe that wants 660 km², which is the 880 km² of grazing within 30 km and the stubble of the fields. **Placement**:
`core/hamlet` `dasri` villages of 200-400 along the canals (about thirty), herders' folds on the south fan, timber
(tamarisk, poplar) on the levees. The tune places the ring 12 km SE (px 1231,1155), which lands on the south fan: right
enough for a lane that is timed, not walked.

### On the simulation

- **Places.** The citadel (`access: private`, the Sheikh's household), the souq (`trade` 06-11 and 16-23), the two
  *funduqs* (`sleep`, `eat`, `water`, open all day: caravans arrive at dusk), the *wakala* (`store`), the kilns
  (`work` 04-11, idle in `deadheat`), the river intakes and the *birka* (`work`), the mosque and the *hammam* (`pray`,
  `wash`).
- **Roles.** Train drivers and hands (`homes: ['train-yard']`, `work: {kinds: ['wakala', 'funduq']}`, `transient` when on
  a round), smiths, brick-makers, weavers, coffee merchants, the Sheikh's guard (a `cycle` patrol of the walls and the
  levee). All on the hot-floor day.
- **Caravans.** **The Train of Jabal's two rounds load here** (`BOWL_TUNE.join` re-homes `caravan.train` and
  `caravan.train.salt` from the pool `gate.dasri`, and Jabal takes its warehouse). `trade.solta.jabal` (salt in) and
  `trade.jabal.mantis` (salt out, dates and resin back) arrive through **a road port at Bab al-Jabal** (bearing 300-320,
  the spur's line); the four bands' `home.*` roads arrive at **a country port at the bands' market pitch**. Events
  `kind: 'caravan'`, `every` from the carriers' own stagger, `window: [16, 22]` (they come in at dusk, the hot-floor rule).
- **The bands at market.** A band's `home.<band>` road brings meat, dairy, hides, wool and **beasts** (the Train's
  remounts) and takes back grain, salt, tea, tools and cloth. In Godot the band pitches at the market ground in its
  `KCAMP.halt` line for the length of its stay.

### Where the ground disagrees with the tune

Nowhere on the numbers. Jabal's position (`px 1225,1149`) is the pin and stays; the blueprint moves the **built city**
3 km SSW of it, which the export's offset carries without a map edit. **Owed**: the levee and the
flood (a river with a flood stage the Godot water rig can show, and the export's check that nothing laid is below the
Ǧbl's bed).

---

## 3. The Dasri Bowl nomads: four bands, their camps and their circuits

![The bands' winter grounds, summer pastures and tracks](blueprints/fig-bands.png)

### The ground forbade the declared points (re-sited in the tune, 2026-11-29)

`T.nomads.at` says *"the wadi fans and grazing margins round Jabal, 40-120 km out"*. Measured:

| Band | Declared `at` | Elevation there | Rain, warm month | Polygon | Verdict |
|---|---|---:|---|---|---|
| the Bani Ghubar | 1198,1120 | -121 m | 298 mm, 34 °C | the bowl | a fan; fine |
| the Bani Sabkha | 1252,1176 | **4,522 m** | 173 mm, 12 °C | `e badlands`, **outside the cut** | the wall: no grazing (0 %) |
| the Bani Rakhm | 1210,1190 | **4,526 m** | 267 mm, 12 °C | `e badlands`, **outside the cut** | the wall: no grazing (0 %) |
| the Bani Thalj | 1268,1128 | **3,991 m** | 251 mm, 15 °C | `e badlands`, **outside the cut** | the high wall; 42 % grazing |

**This is the one place the ground forbids a tune figure**, and the figure is a coordinate, not a census: the band's
people, herds, offtake and beasts are unchanged. A band at 4,500 m on the SE outer wall's flank cannot be the Train's
remount yard, and outside the cut it cannot be drawn or handed over by this region at all (the no-split rule,
`PLAN.md` section 3).

### The re-sited grounds (measured, inside the cut)

`site_survey.py bands` searches the `the bowl` polygon for **winter grounds** (the cool months: fan or delta margin
-1,150 to +800 m, 30-130 km from Jabal, slope under 100 m/km, 150 mm of rain, at least half grazing within 10 km, not
sabkha; four of them at least 40 km apart, each band taking the one nearest its declared point) and, for each, a **summer
pasture** (the hot months: 900-2,800 m, warm month at least 6 °C cooler, 30 % grazing within 10 km, inside the cut,
within 90 km, preferring cooler and nearer):

| Band | Winter ground (*proposed* `at`) | Summer pasture | Up the track | Home to Jabal (ground / tune) |
|---|---|---|---|---|
| **the Bani Ghubar** | **1199,1122**, -360 m, 298 mm, warm month 35 °C; 75 km NNW of Jabal, the north fans above the lake | 1236,1121, 1,794 m, warm month 26 °C | 78 km, 2,256 m of climbing, grade p95 6.3 % | 81 km, 2.7 days (tune: 94 km, 3.1) |
| **the Bani Sabkha** | **1188,1155**, -980 m, 612 mm, water within 6 km; 75 km W of Jabal on the Rvr Ḥdd, at the edge of the salt flats the band is named for | 1196,1176, 1,516 m, 27 °C, 1,302 mm (the south rim's monsoon slope) | 68 km, 2,554 m, p95 7.1 % | 79 km, 2.6 days (94, 3.1) |
| **the Bani Rakhm** | **1172,1167**, -938 m, 863 mm, water within 6 km; 112 km WSW, 34 km south of Solta by the Brk Qmr's head | 1181,1178, 995 m, 29 °C, 1,427 mm | 43 km, 1,933 m, p95 6.9 % | 121 km, 4.0 days (140, 4.7) |
| **the Bani Thalj** | **1243,1146**, -846 m, 878 mm, water within 6 km; 36 km E of Jabal, the upper Ḥmm | 1246,1162, **2,364 m**, 24 °C (the highest: "Thalj", snow) | 70 km, 3,229 m, p95 8.0 % | 38.5 km, 1.3 days (46, 1.5) |

The Bani Rakhm's summer ground is the weakest (only 9 °C cooler, at 995 m): the south rim above Solta is steep, and the
better pastures there are the Bani Sabkha's. **A choice for the owner** (section 11): accept it, or send the Rakhm up to
the Thalj's side of the rim and let two bands share a summer valley, as the Free Dasri's compacts (*īlāf*) allow.

### The circuit, on the calendar

`BOWL_TUNE`'s year (day 0 is Xanadu's clock's 259): `pans` 300-90 (the cool months), `deadheat` 20-70, `monsoon`
150-240. The bands' round mirrors Pinnacle Rock's, with the seasons turned over: **home in the cool months, out in the
hot ones**.

| Days | Where | What |
|---|---|---|
| 90 - 5 (the long cool and the monsoon green) | **the winter ground** | handed over to its settlement (`KCAMP.world`'s `load`: the band's stock lands in its books); the herds on the fans; lambing; the smith and the tanner at work |
| ~270-295 | **Jabal, the market pitch** | the beasts sold to the Train before its salt season opens at day 300; grain, salt, tea bought for the year. The `home.<band>` road's carrier is this trip |
| 5 - 15 | **up the track** | the strike and the march (`workMove`'s op log), 43-78 km, two to five days with the herds |
| 15 - 85 (the dead heat) | **the summer pasture** | out (`unload`: off its settlement's books and living on its herd), grazing the rim |
| 85 - 90 | **down the track** | home before the cool months' work |

### The camp on the ground

Each band pitches with `KCAMP.pitch` on the Tents kit's `desert` dress through `KCAMP.tentProgram` (black goat-hair
tents, the chief's large, a council marquee, a smith's and a tanner's workshop; `T.nomads` `households: 7`): a `ring`
round the hearth, the chief's pavilion opposite the way in, **the pens downwind** (`wind` owed: the floor's prevailing
wind is not yet a field the region reads), the pasture beyond. The winter camp is on the fan's gentlest cells within 2 km
of its water; the summer camp on the pasture's bench. `KCAMP.check` proves no overlap, nothing off the ground, nothing
outside the hedge. **Owed** (already recorded in the tune): a Dasri herder row in `core/camp`, so `assign` stops dealing a
forager's role mix.

### On the simulation

Unchanged except the four `at` points: each band a settlement of 58-67 people (249 in all) at 25 people an actor, its
works `stores`, `herd` (meat, dairy, hides, wool off 14 head a person), `pasture` (fodder at 1.4 kg a head a day) and
`breed` (one beast in fifty a year for the Train, 67 a year in all), and its `home.<band>` road to Jabal. **With the new
`at`, the four home roads measure 75, 75, 112 and 37 km in a straight line where they measured 79, 76, 87 and 96**: the
Bani Rakhm's lengthens by a day and the Bani Thalj's shortens by two. `test-bowl.js`'s band check asserts beasts sold and
a road home, which the move does not touch. `KCAMP.world` needs each band's **range sites**: the
winter ground, the summer pasture and the market pitch, as above.

---

## 4. Mantis: the green pocket on the fresh lake

![Mantis on its ground](blueprints/fig-mantis.png)

### The ground

| | |
|---|---|
| Pin | px 1113,1164, **-978 m**, 1.81 atm. **Am, 1,553 mm**; mean 28 °C, warm month 34 °C, cold 22 °C, record 39 °C: the Bowl's one wet place, and its mildest heat |
| Lie | 37 m/km falling W to the lake; median 21 m/km in 10 km. Relief 258 / 333 / 470 m: a lakeshore terrace under a low rise |
| Water | **a fresh lake 2 km W** (-1,071 m, 176 km², `basins.json` kind `lake`, Aw) between the pin and the great salt lake to the north; the Rvr Bḥr (perennial, 26 m³/s there) 53 km E. Rain alone gives 1,553 mm |
| Arable, grazing | 904 km² arable in 20 km and 2,100 in 30 (nearly every gentle cell under that rain); grazing as such only 92 and 216 km², because the savanna counts as arable here |
| Roads | **four highways meet 2 km off**: Yuni's highway leaves **E** (bearing 90, toward Solta and Jabal); the Izani highways to Eidolon and to Iziz and the Izani road to Parabola all leave **SSE** (bearing 166) and part beyond |
| Floods | small: 16 km² through the pin, 28 within 3 km |
| Defence | the lake W, a rise of +107 m 4.5 km ESE; 9 of 24 bearings enclosed |

### The blueprint

`PLAN-SITES.md` section 4's three fabrics, placed by the ground:

- **The old Dasri town on the shore terrace** (`ds_vil_*`: battered mudbrick, *sablah* loggias, beehive granaries),
  between the pin and the lake, its springs and reed shore below it.
- **The lake margin**: the fishers' and shrimpers' quarter on the shore W and NW, drying frames and boats (`core/water`
  on the lake), the shrimp ponds where the fresh lake meets the salt flats to the north.
- **Yuni's layer at the east gate**: the **Caravan Gate** facing E onto Yuni's highway, its caravanserai and the older
  merchant houses along the road in (`kits/yuni` read in place).
- **The Izani merchant quarter on the ESE rise** (`IZV`): the merchant towers with their wind-catchers on the high
  ground, which is where the houses that took the town over would build, looking down on both the old town and the
  gate. The domed shrine at the rise's crown.
- **The walled date and fig gardens** on the terrace south of the old town, inside the wall; **the frankincense,
  dragon's-blood and fig woodland** on the south and south-east slopes (`biomes/sedesert` read in place, station 2b's
  species).
- **Walls and gates.** A wall round the old town, the gardens and the Izani quarter, open to the lake on the west (the
  lake is the wall there); the **Caravan Gate (E)** and the **Izani Gate (SSE)**, where the three Izani roads leave
  together.
- **Raids.** BF-05's HQ, the collapsed Ancient culvert *east of Mantis*, belongs in the silt NE and E of the rise, out of
  sight of Yuni's highway: give `KCAMP.outlawCamp` the cells 8-20 km E of the pin, north of the highway.

**Built by**: `core/city`, `kits/dasri` village register + `kits/yuni` + `IZV` on the `VASSAL-KITS.md` contract with its
overlap audit, laid in node and exported; built in `godot/catch_bowl/mantis/` from the packed **`dasri`**, **`yuni`**
and **`iziz-vernacular`** `.glb`s, the forest from the region host's `flora-mantis` set (`catch_bowl_flora.gd`, already
drawing Mantis's monsoon woodland), the lake on the host's water, `core/hamlet` villages for the ring.

### Census and districts (15,000, the tune's)

| District | Where | People | The tune's works there |
|---|---|---:|---|
| The old Dasri town | the shore terrace | 5,500 | `well`, `cloth`, `tools` |
| The lake margin | W and NW shore | 2,000 | `fish`, `shrimp` |
| Yuni's quarter and the Caravan Gate | E, on the highway | 2,500 | `market`, `serai.well`, `serai.fodder`, `repairs` |
| The Izani merchant quarter | the ESE rise | 3,000 | `frankincense`, `resin` (the houses' tappers go out to the groves), the counting houses |
| The walled gardens | S of the old town | 2,000 | `dates`, `figs` (in the monsoon window) |
| **Total** | | **15,000** | |

### The ring (9,000, the tune's)

The green pocket's gardens and savanna farms: 2,100 km² arable within 30 km, of which the ring's grain (5,400 t, ~27
km²), dates and figs (2,300 t, ~4 km²) take very little; its 942 t of meat (~63,000 head) graze the savanna and the
stubble. Villages (`core/hamlet` `dasri`, with `IZV` houses where the Izani houses own the land) on the slopes NE and S
of the town, kept off the lake shore. **Nothing in the ground forbids it.**

**Resinmonger Estates** (the owner, 2026-11-30: *"name will be Resinmonger Estates, major holding of the resinmonger new
izani merchant group. add a merchant factor and expand the pop to 500-700"*): the first of the ring's villages to be laid,
7.8 km south-east of the souq on the frankincense slopes. 620 people in an estate village and an upper hamlet, held by
**the Resinmongers**, a new Izani merchant group (`BOWL_TUNE.factions`, `mantishouses.houses`), under their factor; 22.8 t
of frankincense and 4.0 t of myrrh a year down the factor's lane to the merchant quarter. `settlements/mantis/PLAN.md`
section 6.

### On the simulation

- **Places**: the lakeshore fish market (`trade` 05-10: the catch sells at dawn), the souq at the Caravan Gate, the
  serai, the merchant towers (`access: org`, the houses' counting rooms), the shrine, the gardens (`work`, in season).
- **Roles**: fishers (`boat: true` at the shore's docks), tappers (`cycle` round the groves), gardeners, the houses'
  factors and clerks (the Izani houses' org, `wary` of the Train), Yuni's caravaneers at the serai.
- **Seasons**: `dates` and `figs` in the `monsoon` window (150-240), which the tune already sets; the tappers through the
  dry season. Mantis gets the hot-floor day less strictly (34 °C warm month): a midday rest without the `deadheat` hold.
- **Caravans**: `trade.jabal.mantis` comes in at the **Caravan Gate port** (bearing 90) with **the Train's salt**, the
  grievance in the books; the Izani roads' traffic (Eidolon, Parabola, Iziz) at the **Izani Gate port** (bearing 166).

---

## 5. Solta: the Train's salt works on the sabkha

![Solta on its ground](blueprints/fig-solta.png)

### The ground

| | |
|---|---|
| Pin | px 1169,1150, **-1,115 m**, 1.84 atm. BSh, 659 mm; warm month 38 °C, record 46 °C |
| Lie | 12 m/km falling SSW; median 9.5 m/km in 10 km. Relief 80 / 114 / 295 m: the flattest ground in the Bowl |
| Water | the brine 7 km NW (-1,158 m); **the Rvr Ḥdd** (perennial, 27.6 m³/s) 20 km E and **the Brk Qmr** (32 m³/s) 24 km SE. Rain, 659 mm, fills cisterns |
| The pin is sabkha | under -1,100 m, within 30 km of brine and 20 km from fresh water: the pin's cell is salt flat, **336 km² of sabkha within 20 km**. The nearest firm ground is 2 km N (-1,093 m) |
| Arable | 588 km² in 20 km, all of it toward the rivers E and SE; none at the works |
| Roads | **Yuni's highway passes 2 km off, E-W** (gates at bearings 90 and 270) |
| Defence | **none: 0 of 24 bearings enclosed.** The highest ground within 5 km is +41 m, 4.5 km ENE |

### The blueprint

The `dasri-salt` `core/hamlet` row (`PLAN-SITES.md` section 1), laid on this ground:

- **The pans on the sabkha**, between the pin and the brine to the NW, as `core/city` primitives: concentrating ponds
  nearest the lake, crystallising pans inland, the raked salt in ricks.
- **The works yard 2 km N on firm ground**: the halite sheds, the gypsum kilns, the Train's barracks for the seasonal
  rakers, the cistern, the factor's house as a small walled *qasr* with a *burj* (the only defence: the ground offers
  none, so the walls must).
- **The quarry face in the rock salt on the +41 m rise 4.5 km ENE** (rock salt 234 in the resources raster).
- **The loading yard on Yuni's highway**, 2 km S of the yard: the Train's carriers load here for Jabal (east) and for
  Eidolon and Mantis (west).
- **Water**: rain cisterns for the 60,000 l a day the tune gives (60 m³ a day needs about 0.1 km² of catchment at the
  floor's rain: the yard's roofs and a paved apron), and a cut from the Brk Qmr for the beasts in the dry months.
- **Raids**: BF-05's sub-camp, the salt-pan debtors who know the shifts: give `KCAMP.outlawCamp` the broken ground S
  and SW of the works, out of sight of the highway.

**Built by** (laid in node, built in `godot/catch_bowl/solta/`): `core/hamlet` (`dasri-salt`, *proposed*), the packed
**`dasri`** kit's pan sheds and kilns, integration-4's `dasri_saqiya_salt_rake_rig.glb` working the pans, the pans
themselves as native GDScript on the `salt_crust` ground layer (`godot/data/ground_layers/catch-bowl`), `kits/resources` (halite, gypsum), `core/hazard` (the crust: a walker on the pans breaks through, on the yard does
not).

### Census (400, the tune's)

| Who | Where | People |
|---|---|---:|
| The Train's seasonal rakers | the barracks; the pans | 150 (the pans season only, days 300-90) |
| The works' households: quarrymen, kiln men, carters, the cistern keepers | the yard | 220 |
| The Train's factor, clerks and guard | the *qasr* | 30 |

### On the simulation

- **Works**: `market`, `well`, `salt` and `gypsum` pans (crews of 140 each at the tune's 35 %, worked only in the `pans`
  window), all placed on the yard and the pans above. Off season the rakers go home to Jabal: a `transient` role made by
  the pans' opening, with the Train's carrier bringing them.
- **The hot-floor day**, strictly: the pans are raked 04-10 only.
- **Caravans**: `trade.solta.jabal` (salt and gypsum out, food back) at the **loading yard's road port, bearing 90**;
  `trade.solta.arcology` at the same yard, **bearing 270** (west on Yuni's highway, then north).

---

## 6. Eidolon: the Arckibuz garrison town on the upland

![Eidolon on its ground](blueprints/fig-eidolon.png)

### The ground

| | |
|---|---|
| Pin | px 1016,1058, **2,119 m**, 1.23 atm. **Cfa, 847 mm**; mean 12 °C, warm month 22 °C, cold 2 °C, record 29 °C |
| Lie | 6 m/km falling S; median 7 m/km in 10 km. Relief 65 / 152 / 718 m: an open plateau, `settlements/eidolon/PLAN.md` section 1.1's "flat upland bench" confirmed |
| Water | **none at the pin**. The Rrivar Loña's head 22 km N (bed 2,066 m, 53 m *below* the plateau); the Bruk cedra 43 km SE. Rain 847 mm |
| Arable, grazing | 1,100 km² arable in 20 km (892 inside the cut), 168 grazing; 2,172 and 664 in 30 km |
| **The cut's edge** | **276 km² of the 20 km disc (864 of the 30 km disc) is outside the region**, to the north: the pin is near the `the bowl` polygon's northern edge |
| Roads | **five**: to **Iziz leaving NW** (bearing 315), to **Parabola S** (180), to **Yuni and Mantis SE** (135), and the Iziz-Mantis highway 4 km off (297 and 153) |
| Defence | **open: 0 of 24 enclosed**; the highest ground within 5 km is 26 m up. Nothing but what is built |

### The blueprint: `settlements/eidolon/PLAN.md`, reconciled to this ground and to the tune

Eidolon's own plan stands (the Arckibuz citadel, the walled `core/city` town, the three-kit `VERN.def` mix, the mechs,
the camps). The ground and the tune change four things:

1. **The gates face the roads.** The plan's King's Trench runs N-S and leaves by the **Godsgate (S)** to Parabola: the
   ground agrees. But **the Iziz road leaves NW**, not N, and **the Yuni and Mantis roads leave SE**, not E. *Proposed*:
   the **Iziz Gate** at the curtain's NW corner (the trench's north end bends NW outside it), the **Yuni Gate** on the SE
   face, and the plan's East Highway Junction moved to the SE. The **Iron Gate** stays W: the mine (px 1012,1061) is 10
   km SW, as the plan has it.
2. **Water without a river.** The plan's NE head-tank and the Citadel's cisterns are right for a pin with no river. The
   tune's 1,500,000 l a day (1,500 m³) needs about 2 km² of catchment at 30 % capture on 847 mm, which the walled town,
   the glacis and a reservoir catchment on the plateau give; wells into the plateau's aquifer make the rest. A pumped
   main from the Rrivar Loña's head (22 km, 53 m of lift) is the drought reserve, not the supply.
3. **The ring goes S, W and E.** North of the pin the ring leaves the cut, so its farms are laid on the 892 km² of arable
   inside it: upland grain (Frostoat, emmer, helix-bean: the plan's `CROPS`) W and SW round the mine road, S along the
   Parabola road, and E toward the Iziz-Mantis highway; pasture on the 664 km² of grazing, mostly S and SW.
4. **The census is the tune's 10,000 and 6,000**, not the plan's 7,860 (the tune's comment already says so). *Proposed*
   split, keeping every number of the plan and adding what the tune asks for:

| District | Plan's figure | *Proposed* | How |
|---|---:|---:|---|
| Citadel (Arckibuz, active wings) | 1,660 | 1,660 | unchanged |
| The Sealed Wing | 0 (+840 capacity) | **840** | unsealed: `arckibuzSocket('iziz', {includeDormant: true})`, which the plan already offers as an expansion socket |
| Q1-Q6, the walled town | 6,200 | 6,200 | unchanged |
| **The Godsgate faubourg** | 350-500 transient | **1,300** | the plan's caravan camps outside the Godsgate and Yuni Gate made a permanent extramural suburb of drovers, teamsters and serai hands, with the transients on top |
| **Town** | 7,860 | **10,000** | |
| Iron-Crag mine, saltpeter bench, four farmsteads | 1,350 | 1,350 | unchanged |
| **Fifteen more upland farm hamlets** | 0 | **4,650** | `core/hamlet` `iziz` rows of ~300 on the arable S, W and E |
| **Ring** | 1,350 | **6,000** | |

**Built by**: `settlements/eidolon/PLAN.md`'s core adoption table for the data side (its `core/city` town, `KCAMP`,
`KHAMLET`, `SIM`), plus `core/hamlet` `iziz` for the fifteen hamlets, all laid in node; **built natively** in
`godot/catch_bowl/eidolon/` instead of the plan's `dist/eidolon.html`: integration-4's `arckibuz.glb` in its pit (the pit
and the sunken highway trench cut as GDScript ground), the walled town from the packed **`iziz-vernacular`**,
**`talia`** and **`pylon`** `.glb`s, the mechs and vehicles from `godot/data/mechs` and `godot/data/vehicles`. Its
phases E2-E6 become Godot steps; E0-E1 (pin, ground delta, `core/city` plan and its node test) stand as written.

### On the simulation

- **Works mapped to the plan's districts**: `alloy` and `cells` (divers, 6 %: the Forgemasters' salvagers in the Sealed
  Wing and the pit, Q3), `tools` (Q3's smithies and the crawler depot), `brick` (kilns on the plateau W of the Iron
  Gate), `cloth` (Q5's bazaar), `market` (Q5, the bourse), `well` (the head-tank and the cisterns), `serai.well` and
  `serai.fodder` (Q4's four caravanserais), `repairs` (Q3 and the faubourg's wheelwrights). Salvage is finite
  (`salvageYears: 80`), which is the Sealed Wing's own story.
- **Roles**: the Legion's cohorts (`cycle` patrols of the walls; the scouts' `cycle` outside the gates), artificers,
  clerks, caravan factors, drovers. An ordinary day (22 °C warm month): no hot-floor rule, but a winter one (2 °C cold
  month: the faubourg's camps thin in winter, `events` `every` lengthened).
- **Caravans**: the busiest gate traffic in the Bowl. `trade.esper.arcology` and `trade.solta.arcology` at the **Yuni
  Gate port (bearing 135)**; `trade.parabola.arcology` at the **Godsgate port (bearing 180)**; the off-tune traffic to
  Iziz at the **Iziz Gate port (bearing 315)**. `events` for the Yuni-Iziz convoys the plan describes, forming up under
  escort in the faubourg.

---

## 7. Parabola: the Bowl arcology on the wall's flank

![Parabola on its ground](blueprints/fig-parabola.png)

### The ground

| | |
|---|---|
| Pin | px 970,1186, **1,716 m**, 1.29 atm. BSk, 314 mm; warm month 26 °C, cold 4 °C |
| Lie | **181 m/km falling N** (median 184 in 10 km); relief **1,816 / 3,537 / 5,434 m**. The pin is on the SE outer wall's north flank, the floor 2,500 m below to the north |
| Water | **none within 43 km**: the nearest courses are dry wadis (Guli pina, Guli Caulda, Guli Stona) on the floor; the nearest water body 85 km NE |
| Gentle ground | **none within 18 km**: the nearest cell under 40 m/km is 18 km NNE at -662 m, on the floor |
| Arable, grazing | 8 km² arable in 20 km (64 in 30); 1,048 km² of grazing (the flank's steppe) |
| Roads | three, **all leaving E and ENE**: the possible Rift line to Stair (bearing 90), the road to Eidolon (63), the Izani road to Mantis (90). 556 km² of the 20 km disc is outside the cut, to the south and west |
| Defence | **the strongest site in the Bowl by position**: 12 of 24 bearings enclosed, the ground rising 798 m within 4.5 km SSW; approachable only from the east along the flank |
| Hazards | rockfall (`PLAN-HAZARDS.md` 3e) on the whole flank; an 88 km² gully drains through the pin's cell |

### The blueprint

`kits/ancients`'s **parabola** target on a **`bench`** (`41l-world-landforms.js`: a level terrace cut into the slope,
`WLAND.check()` proving the cut and fill), as `PLAN-SITES.md` section 7 says; the ground adds where everything *else*
goes, because none of it fits on the flank:

- **On the bench**: the arcology's inhabited ruin (`KRUINS.watch` on every wreck), the **north portal of the Parabola-
  Stair bore**, the divers' camp at the portal, the small Iziz post and the water: **catchment cisterns upslope**, on
  the flank above the bench. The tune's 200,000 l a day needs about 0.6 km² of catchment at 40 % capture on 314 mm,
  which the arcology's roofs and a terraced catchment above give. **The ground allows the figure; it is not a well.**
- **The rail head and the highway's start** 4-6 km E on the road's own graded line (the roads leave E), as setpieces.
- **The mustering ground is not here.** A caravan forming up for the Godsgate needs flat ground, water and fodder for
  hundreds of beasts, and the nearest gentle ground is **18 km NNE at -662 m**. *Proposed*: the muster as a `KWCAMPS`
  `halt` at the flank's foot on the Eidolon road, with a cistern of its own, and Parabola above it as the arcology, the
  bore and the water board the train reads before the pass. **This is a change to `PLAN-SIM.md`'s "the north road's
  mustering ground"** in where, not in what: the muster is Parabola's, at Parabola's foot.
- **Grazing for the muster's beasts** on the flank's steppe (1,048 km² within 20 km).

**Built by**: natively in `godot/catch_bowl/parabola/`: the bench cut into the host's ground in GDScript (the
`41l` `bench` record's numbers, with its cut-and-fill check ported), integration-4's `parabola.glb` on it (already placed
by `catch_bowl_arcologies.gd`; `core/ruins`' no-float rule on its wrecks), the muster's halt pitched from the
**`tents`** pack off a `KCAMP.halt` export, the cisterns on the water rig, rockfall through the host's hazards.

### Census (450, the tune's)

| Who | Where | People |
|---|---|---:|
| Divers and salvagers | the bench, the bore's portal | 180 |
| The Iziz post and the water board | the bench | 60 |
| Muster hands, cistern keepers, fodder sellers | the muster at the foot | 80 |
| Their families | the bench | 130 |

### On the simulation

- **Works**: `alloy` and `cells` (divers at the portal, `salvageYears: 60`), `well` (the cisterns), `market` and
  `repairs` (at the muster). Two places 18 km apart are one settlement on the tune; in Godot the muster is a
  **second place cluster** of the same settlement (its own `places` with `access: public`), which `core/simulation`
  already allows.
- **Caravans**: `trade.parabola.arcology` at the **muster's road port**, the Eidolon road (bearing 63 from the bench).
  The Godsgate trains (`CATCH_TUNE`'s rounds) halt at the muster, water, and read the board.

---

## 8. Esper: the farming village beside its river (moved, 2026-11-29)

![Esper on its ground](blueprints/fig-esper.png)

**Moved.** The first survey found the old pin (px 1042,1083, 895 m) **231 m above the Bruk cedra**, 10 km off, so its
only water would have been a 17 km contour canal, and a 164 km² wadi passed within 3 km. The owner, 2026-11-29: *"we
can move esper by its river."* `site_survey.py`'s search of every cell within 4 km of the river's upper reach (dry, 5-80
m above the bed, within 110 km of Eidolon by road) puts it at **px 1037,1085**: scale model edit 41
(`tools/scale-model/edit_541_esper.py`, `SETT_MOVED` 5.1e41), `BOWL_TUNE`'s `px`, and `SITES.json`'s note. Its census,
make and market are unchanged.

### The ground

| | |
|---|---|
| Pin | px 1037,1085, **763 m**, 1.45 atm. BWh, 204 mm (the village lives on the river, not the rain); warm month 29 °C, cold 11 °C, record 38 °C |
| Lie | 20 m/km falling S. Relief 228 / 510 / 1,085 m: a low terrace on the valley's side, the only cell within 4 km of the river this gentle at this height |
| Water | **the Bruk cedra 2 km off (perennial, 10 m³/s), its bed at 748 m: 15 m below the village.** Upstream the bed is at 805 m 5 km WNW (px 1034.6,1083.7), at 937 m at 1033.5,1081.2 |
| Arable, grazing | 808 km² arable in 20 km (the river's corridor), 460 km² of grazing; 1,384 and 1,452 in 30 km |
| Roads | **none within 12 km**: the Yuni road passes 28 km N. Its lane to Eidolon is 71 km on the ground |
| Floods | 16 km² through the pin, 48 within 3 km: the old pin's 164 km² wadi is 10 km away now |
| Defence | a +121 m rise 4.5 km NNE; 9 of 24 enclosed |

### The blueprint

The `dasri` `core/hamlet` row with `IZV` beside it (`PLAN-SITES.md` section 7), laid in node and built in
`godot/catch_bowl/esper/` from the packed **`dasri`** and **`iziz-vernacular`** `.glb`s, the leat and its weir native
GDScript on the water rig. The ground decides the water and the fields:

- **A short leat** from a weir on the Bruk cedra about 5 km upstream (bed 805 m), falling some 40 m along the valley
  side to the village's tanks: gravity water, as `godot/CLAUDE.md` asks, in place of the old pin's 17 km canal.
- **The village on the terrace** at the leat's end: ~40 houses, the *saqiya* shed lifting from the leat to the upper
  plots, the granary, a fodder yard (the tune's `fodder: 4000`), the Izani reeve's house in `IZV`.
- **Two field systems**: terraces under the leat round the village, and the river fields on the valley floor below it
  (bed 664 m, 4-6 km SE), worked from the village itself now, not from a seasonal hamlet.
- **The watch-tower** (a `burj`) on the NNE rise, seeing the track north.
- **A track 28 km north to the Yuni road**, and the 71 km lane to Eidolon.

### Census (220, the tune's)

About 40 households of five or six, all in the village: the move puts the river fields within a walk.

### On the simulation

**Works**: `market`, `well` (the leat), `fodder` (the yard), `dates`, `hides`, `timber`. **Caravans**: one carrier on
`trade.esper.arcology` (dates, hides and timber up to Eidolon; salt, tools, tea and cloth back), leaving by the **north
track's port**. From the new pin the tune measures 85.5 km (68 km straight x 1.25), 2.9 days; the ground's 71 km and
1,356 m of climbing make it **2.4 days**. `test-bowl.js`'s check (70-110 km) holds.

---

## 9. The trade lanes on the ground

`T.trade`'s five roads, each walked on the 2 km grid (yellow on the overview figure):

| Lane | Ground km | Tune km (straight x 1.25) | Ground / tune days | Climb | Grade p95 / max | On a net51 road | Verdict |
|---|---:|---:|---|---:|---|---:|---|
| `trade.solta.jabal` | 131 | 140 | 4.4 / 4.7 | 303 m | 1.2 / 1.6 % | 40 % | the shore track; holds |
| `trade.jabal.mantis` | 255 | 283 | 8.5 / 9.4 | 883 m | 1.9 / 2.6 % | 45 % | Yuni's highway most of the way; holds |
| `trade.esper.arcology` | 71 | 86 | 2.4 / 2.9 | 1,356 m | 2.6 / 3.1 % | 25 % | holds (from the moved pin; 73 km from the old one); the tune is generous |
| `trade.solta.arcology` | **508** | 446 | **16.9 / 14.9** | **4,751 m** | 4.3 / 7.0 % | 50 % | **the ground is 14 % longer**: round the lake's west end and up 3,370 m to the plateau |
| `trade.parabola.arcology` | 322 | 340 | 10.7 / 11.3 | 3,345 m | 4.9 / 6.8 % | 50 % | down the flank, across the floor, up again; holds |

*Proposed*, **not applied**: give `trade.solta.arcology` a measured `km` (508) or a winding of 1.42, so its carriers
take the 17 days the ground asks. Its three carriers and 30-day want carry the difference today, so this is a
correction, not a rescue. Every other lane holds at the tune's numbers.

---

## 10. The region's other sites (not the Bowl's)

Kolli, Arfwai, Stair, Bitta, Lasso and Ṣalṭ al-Bān are the Catch's (`CATCH_TUNE`, `PLAN-SITES.md` sections 2, 6 and 8);
Bāb al-Hawa is the Godsgate's (section 9); the White Gills Hermitage is the Catch's wall (section 5); Ranger HQ and Hub 01
are the Stalker Range's (`STALKER_TUNE`, section 10). None is in the `the bowl` polygon and none is in `BOWL_TUNE`, so
this file does not re-plan them. `site_survey.py`'s `PLACES` takes any of them by adding a row, if a later session wants
the same treatment for the Catch.

---

## 11. What is still owed to build each one

| Place | Page or row | Kits and core owed | Map edits | Tune edits (with `test-bowl.js`) | Owner's call |
|---|---|---|---|---|---|
| **Jabal** | `godot/catch_bowl/jabal/` (native), from a node export of its `core/city` layout | the packed `dasri` `.glb` (on integration-4); a `core/water` river **flood stage**; the levee and causeway as `core/city` primitives; the 28 km spur in B3 | none (the pin stays; the town sits 3 km SSW of it) | none | - |
| **The Dasri bands** | `KCAMP.world` range sites in the region's host | **a Dasri herder row in `core/camp`** (already owed); the floor's **prevailing wind** as a field the camp reads for its pens | none | **done 2026-11-29**: `T.nomads.at` re-sited, `T.nomads.summer` added; owed only the market pitch as a third range site, for a host that moves the bands | the Bani Rakhm's weak summer ground: accept, or share the Thalj's |
| **Mantis** | `godot/catch_bowl/mantis/` (native), from a node export | the three-kit mixed street on `VASSAL-KITS.md`'s contract; `biomes/sedesert` read in place; BF-05's camp on `KCAMP.outlawCamp` after B3 | none | none | - |
| **Solta** | `core/hamlet` `dasri-salt` row (new), exported; `godot/catch_bowl/solta/` | the pans as `core/city` primitives; the crust in `core/hazard`; BF-05's sub-camp | none: the pin is on the model (`SITES.json` `model: true`; `MAP-EDITS.md` edit 5 is done for it) | none | - |
| **Eidolon** | `settlements/eidolon/PLAN.md` E0-E1 in node, then `godot/catch_bowl/eidolon/` in place of `dist/eidolon.html` | its plan's list, plus fifteen `core/hamlet` `iziz` hamlets | none: the name landed in 5.1e40 | none | **the census split** (the Sealed Wing unsealed, the Godsgate faubourg) and **the two gates turned** to the roads |
| **Parabola** | `godot/catch_bowl/parabola/`: the native bench under `parabola.glb`; the muster as an exported `KCAMP.halt` | the bench cut and its cut-and-fill check in GDScript; the cisterns; rockfall in `core/hazard` | **edit 7's other half**: the model already types it an arcology; the Parabola-Stair bore is not yet in `net51.json` (only the "possible" Rift line) | none | **the muster at the flank's foot**, 18 km NNE, rather than on the bench |
| **Esper** | `core/hamlet` `dasri` row (new) with `IZV`, exported; `godot/catch_bowl/esper/` | the canal as a `core/water` channel and a `core/city` primitive; the culvert | **done 2026-11-29**: moved to 1037,1085 (edit 41, `edit_541_esper.py`; edit 6's rename was already in) | **done**: `px` 1037,1085 | - |
| **The lanes** | B3's roads | the `trail` way kind (B3) | none | **`trade.solta.arcology` measured at 508 km** (section 9) | - |
| **Every floor place** | - | the hot-floor schedule as a shared role variant for a presented town | - | **done 2026-11-29**: the outdoor heat turn, `T.heat` | ruled 2026-11-29: the `pans` window keeps overlapping `deadheat` (night raking) |

**Common to all of them, for the native trial**: merge this branch into `claude/integration-4` (it carries edit 40 and
this plan; integration-4 has edit 39 and the Godot region); **`openworld/catch-bowl/tools/export-sim.js`** (new, on
Oidong's `export-sim.js`) writing `godot/data/catch-bowl/sim.json` + `golden.json` from `BOWL_TUNE.join`; a
**places exporter** (`export-places.js`) writing each place's records; `catch_bowl_network.gd` carrying the Bowl's
tracks (section 9, the bands' tracks) for `valley_traffic.gd`; a headless test per place in `godot/tests/catchbowl/`.
`PLAN.md`'s three.js steps (B1's cut, B2's flora, B5's `48h` binding) are **not** prerequisites of the native trial:
the Godot host already has the ground, the flora and the weather. B3's roads are, in their Godot form. **Rerun `site_survey.py` if the model or the host's ground changes**: the
blueprints' sides and distances should hold, and every number it prints is the check.

## 12. Checks (*proposed*, each with a negative)

The data checks run in node on the exports (`tools/ktest.js`); the ground and build checks run in Godot, headless
(`godot/tests/catchbowl/`, beside integration-4's `catch_bowl_test.gd`), and every visual claim is then proved with
non-headless Forward+ shots (`godot/CLAUDE.md` rule 1).

- **Jabal stays dry in the host**: the host's water at Jabal's pin and over its laid lots is absent (its lake is masked,
  not a level plane at -1,158 m); *negative*: a plane at the lake's level covers the pin.
- **Every place on its ground in Godot**: each exported lot's corners within 0.5 m of the host's terrain after the
  place's cut-and-fill; *negative*: the same lots on the raw ground at Parabola.
- **A walker reaches every gate** (`CharacterBody3D.move_and_slide()` from each gate's road port to the place's centre);
  *negative*: a gate with its threshold left at plinth height.
- **The replayed caravans match the books**: every `valley_traffic.gd` trip pairs a departure with an arrival in
  `sim.json` and lies on the host's roads or the Bowl's tracks; ledger residual `0.00000`; *negative*: a trip routed off
  the network.

- **The bands are on the ground**: each band's `at` inside `the bowl`, under 800 m, with grazing within 10 km; *negative*:
  the `at` the tune carried until 2026-11-29 fails it for three bands.
- **Nothing laid below the flood**: no Jabal lot below the Brk Ǧbl's bed; *negative*: the pin's own cell fails.
- **Every gate on a road**: each town's gate ports within 15 degrees of a road's measured bearing; *negative*: Eidolon's
  plan's E gate against the SE road.
- **Solta's yard off the sabkha, its pans on it**; *negative*: a yard on the pin's cell.
- **Esper's leat runs downhill** from its weir to the village, every metre; *negative*: a leat taken at the river's
  bed beside the village (15 m below).
- **No lane's time more than 10 % short of the ground's** (`site_survey.py lanes`; a tune that is generous is fine, one
  that is fast is not); *negative*: `trade.solta.arcology` at the tune's 446 km today, 12 % short of the ground's 508.
