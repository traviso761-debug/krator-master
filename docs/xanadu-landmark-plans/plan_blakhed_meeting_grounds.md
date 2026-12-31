# Blakhed Meeting Grounds — Revamp Plan
### *The Sixteen Truce Monoliths, the Peace Stone, the Double Meeting Hall & the Fairfell* (`godot/blakhed_meeting_grounds.tscn`)

A standalone, walkable Godot 4.7.2 grand highland civic precinct designed to revamp **Blakhed's Meeting Grounds** — the beating civic heart of the West Rift Rim's largest Fellgang town (`sblakhed001`, `wr.blakhed`, `3,653 m`, `1.01 atm`, `Dsb` `+3 °C`, pop `5,000`–`8,500` core / `16,740` Fellgangs total). Uniting Blakhed's three canonical interlocking civic arenas — the **Marketplace Truce Sanctuary** (bounded by **`16` `fg-truce-post` monoliths** where every blade is bound with peace cords and every visitor drinks water-and-salt), the battered drystone **Double Meeting Hall** (where Fowlers vote with **`72` cliff-rope coils** across four peat hearths from the Ice-Cutters' **`48` notched ice-tallies**), and the windswept **Cairn Hall & Fairfell Muster/Cob-Racing Terrace** (host to the **Autumn Travellers' Fair** and the **Annual Great Caravan**) — this landmark turns Fellgang *"punk Tungang"* rim democracy, fragile Market Peace (`WR_TUNE.marketPeace`), and fierce clan theatre into an unforgettable playable architectural centerpiece.

> **Canon Political Law:** Blakhed sits inside **both** the `Fellgangs` and `Realm of Dalab` polygons — yet unlike Wildcat's Pack, **Blakhed does NOT raid**. Its entire prosperity depends on keeping the **Market Peace** inviolate inside the 16 Truce Stones so that Fowlers, Ice-Cutters, Drovers, Kradz cavers, the 9 Traveller wagon clans of the Winterings, disarmed Wildcat envoys, Dalab factors, and Golden Tears merchants can all haggle, boast, and swear oaths around one perpetual hearth.
> **Cultural & Signage Law (Strict Zero-English-in-3D):** Canonical Fellgang architecture carries raw non-literate clan marks, white/ochre peace bands, and terse slogans (conceptually *"A ROPE IS A VOTE"*, *"THE COLD IS OWED"*, *"ALL HANDS"*, *"DUG ICE"*). In Godot 3D geometry we enforce **strict Zero-English-in-3D** by rendering ALL monolith bands, hall headers, and tally headers as **bold carved/painted non-literate Fellgang pictograms & notched tally marks** (crossed-blade-over-peace-ring on Truce Monoliths; coiled-hawser-on-peg glyph over the Fowlers' West Wall; ice-saw-over-notched-slat glyph over the Ice-Cutters' East Wall; raised-palms ring on the Fair Judges' Stand), keeping spoken Northern-English rim flavor cleanly inside tooltips and dialogue!
> **Fauna Naming Boundary:** Travellers breed/race **cobs & ponies**, Dalab runs `2.4 m` striped **pack-lizards**, and Fowlers trade cliff-flyer **eggs**; the Fellgangs' main rim herd beast remains explicitly **unnamed by owner** (`settlements/blakhed/PLAN.md:43, 61`) — always refer to *"rim herds"* / *"fell-beasts"* without inventing a permanent species name.

---

## 1. Existing Site Fit, Canon Coordinates & Gaps Resolved

### 1.1 Exact Coordinates & Climate (`settlements/blakhed/src/69bn-bk-town.js`, `58-fg-town.js`, `60-fg-road.js`)
- **Scale Model `5.1`:** Blakhed Town Pin `(441.0, 1400.0)` (`x = -158,000 m, z = -100,000 m` in West Rift Godot 1:1 metric frame, elev **`+3,653 m`**, slope `3.4%`).
- **Climate & Environment:** **`1.01 atm`**, **`Dsb`** (`+3 °C` mean, `+16 °C` summer / `-10 °C` winter; default **Autumn Fair Day `262`**, crisp `09:36` morning sun, wind `6.8 m/s`). Surrounded by `biomes/riftrim` Veiled Rim flora — most famously cold-blue glowing **`lanternlobelia`** hung as chill-lamps in lanes and inside the dugout ice-house, braided **`lobelarch`** hawser bark, **`bellfir`** timber, and **`moorsponge`** cut peat bricks.
- **Canonical Spatial Footprints (`69bn-bk-town.js:55-69, 212-225, 280-289`):**
  - **Market Square & Truce Sanctuary:** Centered at **`(0, 0)`** (`92 × 72 m` flagged square; inner Truce Sanctuary `80.4 × 60.4 m` edged by `0.62 m` stone kerb, `4` cardinal `9.2 m` dark-slate thresholds, **`16` `fg-truce-post` monoliths**, `7.4 m` radius Peace Ring, Peace Stone `W(-1.8, 0)`, Perpetual Hearth `W(3.4, 0)`, Truce Bell `W(-4.4, -2.6)`).
  - **Double Meeting Hall (`fg-doublehall`):** West edge at `W(-68, 4)` (`28 × 11 × 7.4 m`).
  - **Market Hall (`fg-markethall`):** East edge at `W(68, -4)` (`20 × 10.5 × 6.2 m`).
  - **Civic North/South Flanks:** Head's House (`W(0, -54)`), Salvage-Smithy & Ropewalk Annex, `2×` Halting Houses (`W(±20, 54)`), and **Dugout Ice-House (`fg-dugout-icehouse`, `11 × 13 × 3.8 m` earth-bermed pit at `W(0, 76)`)**.
  - **Connected South Fairfell & Cairn Terrace:** In the full town, the **Fairfell (`370 × 256 m`, oval ring `rx=88, rz=48 m`)**, **Winterings (`9` Traveller wagon circles)**, and **Cairn Hall (`7 × 7 × 6 m`)** sit south of the square; for a dense, seamlessly walkable standalone Godot landmark (`168 m E–W × 156 m N–S`), the **Market Peace Square** anchors the northern half, flanked west by the **Double Meeting Hall** & east by the **Market Hall + Ropewalk**, leading directly south past the **Dugout Ice-House & Halting Houses** onto the elevated **Cairn Hall & Fairfell Judges' Terrace / Cob-Trotting Oval**!

### 1.2 Gaps in Existing `settlements/blakhed/` Build Resolved by This Revamp
1. **Static Furniture Props Without Tactile Civic Gameplay:** Wires live interactive mechanics to the **16 Truce Stones** (weapon peace-cord binding + water-and-salt hospitality dipper), the **Bronze Truce Bell**, the **72-peg Fowlers' Rope Wall**, the **48-slat Ice-Cutters' Tally Board**, the **Market Hall Weigh-Beam**, the **Dugout Ice-House saw-block**, the **Cairn Hall dead-tallies**, and the **Fairfell Judges' Stand**!
2. **Missing Subterranean & Multi-Level Contrast:** Adds a genuinely recessed **`-3.2 m` Dugout Ice-Vault & Sawdust Pit** lit by cold-blue `lanternlobelia` lamps, an upper **Double Hall Gallery & Roof Cable-Tension Loft (`+4.2 m`)**, and a rock-stepped **Cairn Hall Crypt & Fairfell Overlook (`+2.4 m`)**.
3. **Live `WR_TUNE.marketPeace` Barometer:** Makes Blakhed's `0–100` peace score physically legible in the architecture and NPC behavior — showing food grain stock, Fowler-vs-Ice-Cutter ballot balance, Fair trade energy, and Dalab `10%` toll friction!

---

## 2. The Grand-Interiors Brief (10-Point Architectural Worksheet)

1. **One-Sentence Thesis:**
   > *Blakhed's Meeting Grounds are a gale-lashed stone parliament of rim folk and strangers — a ring of sixteen cable-bound Truce Monoliths where rivals tie their knives with hemp cord and share water, salt, and peat smoke before facing off across four hearths between seventy-two Fowlers' ropes and forty-eight Ice-Cutters' tallies.*

2. **Idea of Movement (One Line a Child Could Draw):**
   > **Bind your weapon at the North Truce Monolith and drink water-and-salt at the Peace Stone, step west into the fire-lit Double Meeting Hall where Fowlers and Ice-Cutters weigh their votes, cross east to the clanging Market Weigh-Hall and Ropewalk, descend into the cold-blue Dugout Ice-House, and emerge south onto the solemn Cairn Hall and roaring Fairfell Cob-Racing Ring.** Cross the dark-slate **North Truce Threshold (`0.0 m`)** between two brazier-crowned **`fg-truce-post` monoliths** onto the sunlit **Marketplace Truce Sanctuary** (orbiting the `7.4 m` **Peace Ring**, uncarved **Peace Stone**, steaming **Perpetual Hospitality Hearth**, and timber-hung **Bronze Truce Bell**), duck under the mine-rail lintel west into the smoky, dramatic **Double Meeting Hall** (`4` sunken peat hearths, Bigun's Seat & Chained Rulebook, West **72-Peg Rope Wall**, East **48-Slat Ice-Tally Wall**, upper tension gallery `+4.2 m`), cross east through bustling **Autumn Fair Stalls** into the timber-trussed **Market Weigh-Hall & Ropewalk Twister Yard**, descend the sawdust ramp (`-3.2 m`) into the frost-rimmed, `lanternlobelia`-lit **Dugout Ice-House**, inspect the warm **Halting House & Travellers' Coppersmith Hearth**, climb the stepped slate terrace south (`+1.8 m`) into the hushed **Cairn Hall of Dead-Tallies**, and step out onto the **Fairfell Judges' Stand (`+2.4 m`)** commanding the oval **Cob-Trotting & Muster Ring** and **Winterings Traveller Wagon Edge**!

3. **Served & Serving Networks:**
   - **Served (Civic, Ritual & Commercial):** Truce Sanctuary & Peace Ring, Double Meeting Hall floor, Market Weigh-Hall & 8 Autumn Fair Stalls, Halting House Common Hearth, Cairn Hall Shrine, Fairfell Cob-Racing Ring & Judges' Stand.
   - **Serving (Cold-Chain, Tension & Craft):** **Braided Ancient Steel Gale-Cables** anchored to buried rim-slate deadmen holding down every turf roof across the wind-swept bench; **Ropewalk Twister-Jack Track (`fg_blakhed_ropewalk_twister_jack_rig`)** spinning `lobelarch` cliff hawsers; **Dugout Ice-House (`-3.2 m`)** insulated with earth berms, pine sawdust, and cold-blue `lanternlobelia` lamps (zero heat!) storing pond ice for Nulab & Dalab; **Peat Fuel Bunkers** feeding the Double Hall's 4 hearths and Perpetual Kettle; and the **Kradz Cavers' Vent-Tripod Cartography Corner** (`fg_kradz_vent_shaft_tripod_rig`) tucked inside the Halting House yard!

4. **Three Layers of Time:**
   - **Salvaged Ancient-Line Spine:** Heavy riveted rail-plate lintels, corroded braided steel hawsers wrapped around the Peace Stone and Truce Monoliths, and iron tie-rods salvaged generations ago from the subterranean Tungang railway.
   - **Fellgang Rim-Slate & Turf Vernacular:** Battered dark slate drystone walls, thick emerald-brown turf roofs weighted with boulders, carved slate dead-tallies in the Cairn Hall, and weathered oak weigh-beams.
   - **Autumn Fair & Rising-8 Tension Present (Day `262`):** Freshly painted white/ochre peace rings, Traveller `vardo` wagons and bright hammered copper kettles along the Fairfell edge, stacked Nulab grain sacks beside Changthang rock-salt blocks, and an ominous handful of **empty Fowler rope pegs** + a **red-chalk Dalab `12%` toll rumour tally** on the Double Hall's Count Board!

5. **Visual & Cultural Laws:**
   - **Material & Colour Law:** Charcoal-blue rim slate, peat-smoked timber, rusted Ancient steel rail-plate, thick mossy-brown turf roofs, raw hemp/lobelarch coils, and white/ochre lime clan marks — punctuated sharply by **fiery orange peat hearths**, **translucent glacier-blue ice blocks under cold cyan `lanternlobelia` glow**, **bright Traveller burnished copper & woven wool blankets**, and **occasional crimson/turquoise Dalab and gold/slate Tears visitors**!
   - **Strict 3-Tier Lighting Law:**
     1. **Crisp High-Rim Autumn Morning Light (`Dsb`, `09:36`)** raking across the flagged Truce Square, turf gables, and Fairfell hurdle oval.
     2. **Roaring Amber-Orange Peat Firelight** slicing vertically through timber smoke-hoods inside the Double Meeting Hall, Perpetual Hearth, and Halting House (`<= 26/32` active lights).
     3. **Eerie Cold-Blue `Lanternlobelia` Bioluminescent Glow** inside the `-3.2 m` Dugout Ice-House and quiet slate-grey oculus light inside the Cairn Hall!

6. **One Object Met Three Times (plus Silent Storytelling Devices):**
   - **The Frayed Lobelarch Cliff-Rope Coil (`Empty Peg #19`):**
     1. **Peg #19 on the Double Hall's Fowlers' Rope Wall hangs conspicuously empty**, circled in fresh white chalk beside a black-notched dead-slate mark — a Fowler crew lost on the north cliff face!
     2. Inside the **Dugout Ice-House & Ropewalk Annex**, half a severed, ice-stiffened hawser coil lies under inspection beside the **`fg_blakhed_ropewalk_twister_jack_rig`** — showing its strands were deliberately nicked by a sharp bronze blade, not rock wear!
     3. In the **Cairn Hall of Dead-Tallies**, a freshly notched black slate tablet bears the exact **#19 coiled-rope emblem** resting beside a single shed **Wildcat's Feather** left in silent remorse (or challenge) on the stone ledge!
   - **Silent Storytelling Devices:**
     - **Weapon-Binding Peace Cords:** Every cardinal Truce Monolith iron rail holds a distinct silhouette of bound tools/weapons — a Dalab bronze spear, a Tears matchlock, a Wildcat hooked knife, and a Fowler cliff-pick — tied peacefully side by side in hemp cord.
     - **Shepherds' Score Tally Notches:** Livestock pens along the Fairfell use traditional 5-notch Traveller shepherds' score bundles (*yan, tyan, tethera, methera, pip*) incised on oak hurdle posts.

7. **Human Scale & Clearances:** Wide `9.2 m` cardinal Truce Thresholds; Double Hall twin plate doors `2.4 m × 2.8 m`; Ice-House stepped sawdust ramp `2.6 m` wide (`rise <= 0.18 m`); Fairfell hurdle gates `4.2 m` wide for cob trotting; zero stall posts or benches within `1.2 m` of doorways.

8. **Acoustics, Smell & Tactile Atmosphere:** Deep bronze ring of the Truce Bell carrying across the bench; roaring peat crackle and war-drum thump inside the Double Hall; rhythmic click-whirr of the Ropewalk Twister-Jack; crisp saw-rasp on blue ice blocks underground; Traveller coppersmith hammering and cob hooves drumming the Fairfell turf!

9. **Hero Orthographic Section Cuts (Shots 19–20):**
   - **Shot 19 (E–W Longitudinal Cut):** Slices straight through **Double Meeting Hall (Rope Wall + 4 Hearths + Ice-Tally Wall + Roof Cable Loft) -> Marketplace Truce Sanctuary (Peace Stone, Ring, Truce Bell & Perpetual Hearth) -> Market Weigh-Hall & Ropewalk**!
   - **Shot 20 (N–S Cross Cut):** Slices from **North Truce Monoliths -> Peace Ring -> Dugout Ice-House (`-3.2 m` cold-blue ice vault under earth berm!) -> Cairn Hall (`+1.8 m`) -> Fairfell Judges' Stand (`+2.4 m`) & Cob-Racing Oval**!

10. **Strict Canon & Safety Laws:** Zero English in 3D; zero code identifiers in UI prompts; zero invented species name for the unnamed Fellgang rim herd beast; `coplanar.py --min=0.50` = `0` pairs across all 8 zones; Dalab visitors have canonical **green skin** (`#9cae78..#4c6436`).

---

## 3. Master 8-Zone Spatial Plan & Step 1 Arithmetic Gates

| Zone # | Zone ID & Name | Local Footprint (`x, z` m) | Floor Elev (`y` m) | Ceiling / Height | Key Rooms (31 total) | Signature Lighting Law |
|---|---|---|---|---|---|---|
| **Z1** | `bm_truce_square` — Marketplace Truce Sanctuary & Peace Ring | `x ∈ [-44, +44], z ∈ [-36, +36]` | `0.0` | Open sky (`16` `3.5 m` monoliths) | 4 Cardinal Truce Thresholds, 16 Truce Monoliths, `7.4 m` Peace Ring & Peace Stone, Perpetual Hospitality Hearth, Bronze Truce Bell, 8 Fair Booths | Crisp highland autumn sun + warm perpetual hearth & cardinal braziers |
| **Z2** | `bm_double_hall` — The Double Meeting Hall | `x ∈ [-78, -44], z ∈ [-22, +22]` | `0.0` / `+4.2` | `7.4 m` cable-lashed turf roof | Twin-Door Vestibule, Central 4-Hearth Trench & Bigun's Seat/Rulebook, West Fowlers' 72-Peg Rope Wall, East Ice-Cutters' 48-Slat Tally Wall, Upper Cable-Tension & Drum Gallery (`+4.2 m`) | Dramatic orange 4-hearth upward firelight + high timber smoke-hood vents |
| **Z3** | `bm_market_hall` — Market Weigh-Hall & Ropewalk Annex | `x ∈ [+44, +82], z ∈ [-28, +22]` | `0.0` | `6.2 m` timber truss | Hung Iron Weigh-Beam Floor, 4 Salt/Cheese/Grain Counters, Ropewalk Twister-Jack Track (`fg_blakhed_ropewalk_twister_jack_rig`), Salvage-Smithy Forge | Warm daylight clerestories + smithy charcoal glow |
| **Z4** | `bm_heads_house` — Head's House & Compact Archive | `x ∈ [-28, +28], z ∈ [-68, -36]` | `0.0` / `+3.6` | `3.6 m` / `3.8 m` | Town Head's Hearth Parlor, Peace-Accord Tally Room, Deeds Wall & Horn-Helmet Rack, Upper Lookout Porch (`+3.6 m`) | Warm domestic peat firelight + cool window rakes |
| **Z5** | `bm_icehouse` — Earth-Bermed Dugout Ice-House | `x ∈ [-18, +18], z ∈ [+36, +64]` | `-3.2` / `0.0` | `3.8 m` earth-bermed vault | Double-Door Frost Airlock, Sawdust-Packed Blue-Ice Pit (`-3.2 m`), Ice-Sawing Block (`fellgang_common_icehouse_saw_block`), Nulab Ice-Sledge Loading Bay | **Zero flame** — eerie cold-blue `lanternlobelia` glow reflecting off translucent ice blocks! |
| **Z6** | `bm_halting` — Halting House, Traveller Forge & Kradz Corner | `x ∈ [-68, -18], z ∈ [+36, +68]` | `0.0` | `4.4 m` turf hall | Strangers' Common Hearth & Broth Cauldron, Bunk Alcoves, Traveller Coppersmith Anvil Shed, Kradz Cavers' Vent-Tripod Cartography Alcove (`fg_kradz_vent_shaft_tripod_rig`) | Warm hearth amber + Kradz pale fungus-lamp spot |
| **Z7** | `bm_cairn_hall` — The Cairn Hall of Dead-Tallies | `x ∈ [+22, +64], z ∈ [+36, +68]` | `+1.8` | `6.0 m` corbeled slate dome | Silent Slate Vestibule, Corbeled Dead-Tally Vault (notched ancestor tablets & Empty Peg #19 stone), Old-Compact Reading Stone, Rim Overlook Porch | Hushed zenith slate oculus beam + single tallow vigil dish |
| **Z8** | `bm_fairfell` — Fairfell Judges' Terrace, Cob Ring & Winterings Edge | `x ∈ [-76, +76], z ∈ [+68, +116]` | `+0.6` / `+2.4` | Open sky / `4.6 m` turf dais | Hurdle-Ringed Cob-Trotting Oval, Fair Judges' Stand (`+2.4 m`, Bigun seat, war drum, tally slate), Fair Judges' Cairn, Livestock Pens (cobs & rim herds), Winterings Traveller Vardo Wagon Edge | Open highland sunlight + judges' brazier & Traveller hearth fires |

---

## 4. Interactive Gameplay: 19 Physical-Verb Gadgets & 3 Cross-Zone Links

### 19 Physical-Verb Gadgets
1. **Cardinal Truce Monolith Weapon-Binding Rail** (`Z1`) — loop a hemp peace cord over your blade (sets `in_truce_bound` status; unlocks peaceful NPC reactions across the square!).
2. **Truce Monolith Water-and-Salt Basin & Tin Dipper** (`Z1`) — drink ritual hospitality water-and-salt to formally claim Market Peace guest-right.
3. **Uncarved Cable-Bound Peace Stone** (`Z1`) — place palm on the braided Ancient cable to witness/swear a truce oath.
4. **Perpetual Hospitality Hearth & Tripod Kettle** (`Z1`) — ladle hot mutton-and-frostoat broth (`KInventory` warm ration).
5. **Timber-Framed Bronze Truce Bell** (`Z1`) — pull rope to toll Market Peace across the square (**Cross-Zone Link #1**).
6. **Fowlers' 72-Peg Rope Wall (`Empty Peg #19`)** (`Z2`) — inspect coiled cliff-rope family votes, test Peg #19's chalk ring, or hang a proxy coil.
7. **Ice-Cutters' 48-Slat Tally Board** (`Z2`) — flip wooden winter-ice quota slats & check current Dalab toll drag on `marketPeace`.
8. **Bigun's Seat, Chained Rulebook & Count Board** (`Z2`) — read the compact tallies & inspect Blakhed's live `0–100` Market Peace index.
9. **Double Hall War-Drum & Four-Hearth Peat Bellows** (`Z2`) — strike the truce cadence to call the meeting to order (**Cross-Zone Link #2**).
10. **Market Hall Hung Iron Weigh-Beam** (`Z3`) — balance Changthang rock-salt blocks, highland cheese racks, and Nulab grain sacks (`KMoney` market broker!).
11. **Blakhed Ropewalk Twister-Jack (`fg_blakhed_ropewalk_twister_jack_rig`)** (`Z3`) — crank the geared hawser twister & examine the blade-nicked Peg #19 rope sample.
12. **Salvage-Smithy Mine-Rail Anvil** (`Z3`) — inspect salvaged Ancient plate hinges, ice-pitons, and Fellgang utility blades.
13. **Town Head's Peace-Accord Tally Box** (`Z4`) — inspect the town's official `10%` `Blaktol` toll ledger and Rising-8 discontent warnings.
14. **Dugout Ice-House Saw-Block & Lanternlobelia Hanging Lamp** (`Z5` `-3.2 m`) — saw a blue pond-ice slab for a Nulab sledge box; inspect frost preservation without fire.
15. **Traveller Coppersmith Hammering Block & Cant Tally** (`Z6`) — trade hammered tinware/copper kettles (`KMoney`) and hear shepherds'-score counting (*yan, tyan, tethera...*).
16. **Kradz Cavers' Vent-Tripod & Fungus-Lamp Map (`fg_kradz_vent_shaft_tripod_rig`)** (`Z6`) — examine deep western rim cave maps connecting `430,1388` toward ancient Tungang adits.
17. **Cairn Hall Dead-Tally Rack & Wildcat's Feather** (`Z7` `+1.8 m`) — inspect notched slate memorials of fallen rim folk and the solitary Wildcat's Feather beside Tablet #19.
18. **Fairfell Judges' Stand Tally Slate & Drum (`+2.4 m`)** (`Z8`) — start a cob-trotting heat around the hurdle oval and record the winning Traveller clan (**Cross-Zone Link #3**).
19. **Winterings Vardo Wagon Trade Board & Cob Rail** (`Z8`) — inspect Traveller horse-tack, wool fleeces, and Autumn Fair `Wildcat's Feather` curios (`KMoney` fair trade).

### 3 Cross-Zone Mechanical Links
1. **Bronze Truce Bell (`Z1`) -> Square-Wide Peace Call (`Z1` / `Z2` / `Z8`):** Tolling the bell causes armed Wildcat/Dalab/Tears visitors on the square fringe to pause and salute the Peace Stone, and alerts the Fairfell Judges' Stand to open the Truce Moot!
2. **Double Hall War-Drum & Count Board (`Z2`) -> Town Head's Accord Ledger (`Z4`) & Market Peace Index:** Casting or balancing a Fowler/Ice-Cutter tally visibly shifts the Count Board pegs and updates the town's live `marketPeace` status across the square stalls.
3. **Fairfell Judges' Drum (`Z8` `+2.4 m`) -> Cob-Trotting Heat & Market Crowd Surge (`Z1` / `Z8`):** Striking the Fair Judges' drum launches an animated cob-trotting circuit around the oval hurdles and draws spectators from the Truce Square stalls south to the Fairfell rail!

---

## 5. Real Character Models (`KratorSimCrowd` MPFB2), `KMover` & 7-Day Schedule

- **Population:** **70 embodied, named MPFB2 NPCs** (`KratorSimCrowd` verified 1K PBR tiers + sculpted `bm_folk.gd` cloud-VM fallback) driven by **`KMover`/`KTownWalk` at `KGamePace` (`0` catchups over 7.5-day sim)**:
  - **Settled Blakhed Fellgangs (`34`):** Town Head & Elders (`3`), **Fowlers** (`10`, `fowler_icecutter`, cliff-rope harnesses & egg baskets), **Ice-Cutters** (`10`, `fowler_icecutter` / `blakhed_stairman`, ice saws & frost boots), **Drovers & Slate-Masons** (`6`, `drover_slate`), **Ropewalk & Smithy Crew** (`5`, `blakhed_peat_burner`, `rift_cable_winchman`).
  - **Winterings Travellers (`14`):** `9` clan elders & drovers representing the canonical 9 clans (*Connors, Ward, Boswell, Joyce, Lovell, McDonagh, Cooper, Doran, Sheridan* — `traveller`, `coppersmith`) plus `5` cob-handlers & tinkers.
  - **Kradz Cavers (`4`):** `kradz_caver` & `kradz_deep_lamp_warden` trading maps and fungus lamps in `Z6`.
  - **Disarmed Wildcat's Pack Envoys (`6`):** `wildcat_boast_hero` & `roadsign_buckler_reiver` (Kimr taken beast-names: *Hemma, Duska, Thair, Helg*) obeying Market Peace inside the 16 Truce Stones, selling *Wildcat's Feather* & hides on Fairfell.
  - **Visiting Dalab, Golden Tears & Tungang Envoys (`12`):** `4` **Dalab factors** (`dalabites` `trade`, **canonical green skin `#9cae78..#4c6436`**!), `4` **Golden Tears merchants** (`xanadu` `house_golden_tears`), `2` **visiting Tungang Fixers** (`tungang` `fixer`, `0.94×` scale, pale skin, **clean-shaven, zero beards/braids**!), and `2` **Kimr western drovers** (`kimr` `keeper`).
- **7-Day Embodied Schedule:**
  - **Sanḍē (0 — DOUBLE MEETING DAY!):** Dawn hearth-lighting (`07:00`); **Weekly Double Meeting (`17:00–19:00`)** — Fowlers fill the West Rope Wall, Ice-Cutters fill the East Tally Wall, Travellers & Head debate across the 4 blazing hearths!
  - **Manḍē (1):** Ice-house cutting & Nulab sledge-packing (`08:00–14:00`); Ropewalk hawser-twisting in `Z3`.
  - **Tyusḍē (2):** Drover cheese/wool & Changthang salt weighing under the Market Hall iron weigh-beam (`09:00–16:00`).
  - **Vensḍē (3 — WEEKLY TRUCE MOOT!):** **Fair Truce Moot (`11:00–13:00`)** around the Peace Stone & Perpetual Hearth — Dalab factors, Golden Tears brokers, and disarmed Wildcat envoys arbitrate disputes before the Town Head!
  - **Tarsḍē (4):** Cairn Hall Dead-Tally reading (`09:00–11:00`) & Kradz caver map-exchange in the Halting House (`14:00–17:00`).
  - **Firaiḍē (5):** Fairfell hurdle inspection, Traveller coppersmith bazaar & cob-trotting qualifying trials (`10:00–17:00`).
  - **Sa'arḍē (6 — AUTUMN FAIR PEAK!):** Full **Fairfell Cob-Racing & Boast-Off (`11:00–16:00`)** judged from `+2.4 m` dais, followed by evening feast-boards & war-drum singing around the Truce Square!

---

## 6. Asset Reuse, Meshy Authorization, Open-World Fit & Verification Gates

- **Reused Canon Assets:** `fg_blakhed_ropewalk_twister_jack_rig.glb`, `fg_kradz_vent_shaft_tripod_rig.glb`, `fg_barricade_rail_portcullis_rig.glb`, `kits/catalog/krator-master-furniture-fellgang.js` (45 Fellgang pieces incl. `fellgang_common_rope_wall`, `fellgang_common_tally_board`, `fellgang_common_icehouse_saw_block`, `fellgang_court_bigun_seat`, `fellgang_court_rulebook`, `fellgang_court_deeds_wall`), `godot/data/props/trade/` (`salt_block`, `matted_salt_bale`, `waxed_highland_cheese_rack`, `highland_wool_fleece_bale`, `frostoat_sheaf`, `footfall_malting_peat_bale`, `copper_ingot_oxhide_stack`, `marsh_bird_egg_straw_crate`, `spider_silk_hawser_reel`).
- **Meshy Textures & Hero Props (Owner-Authorized):** Ideal Meshy hero slots: (1) cable-bound carved **Truce Monolith Relief & Water-Salt Basin**, (2) **Iron-Bound Double Hall Chained Rulebook & Bigun's Horned Seat**, (3) braided **Lanternlobelia Hanging Ice-Lamps**, and (4) **Wildcat's Feather Ritual Plume & Notched Dead-Tally Tablets**. Document slots in `README.md` with sculpted procedural/lathed fallbacks.
- **Open-World Integration:** Drops at Blakhed's origin `(0, 0)` inside planned Wave `WR-G4` `godot/blakhed.tscn`, linking north/east to the Gorge Stair & Caravan Road (`tears.blakhed`, `dalab.blakhed`) and south to the full Fairfell & Winterings.
- **Verification Gates (`grand-interiors` Steps 1–12):** `audit_plan.py` (`0` faults incl. Zero-English-in-3D & unnamed-herd-beast check), `blakhed_meeting_plan_test.gd` (`0` faults), `blakhed_meeting_sim_test.gd` (`70/70` MPFB2 outfits/clips, 7.5-day `KMover` `0` catchups, `0` `KMoney` residuals, Double Meeting Day 0 + Truce Moot Day 3 + `KQuestFlags` neg+pos PASS), `blakhed_meeting_walk_test.gd` (100% rooms flooded `-3.2 m` to `+4.2 m`, `leaks=0`, `LookAudit: holes=0, backs=0, insides=0`, 19 gadgets + 3 links PASS), `coplanar.py --min=0.50` (`0` pairs across all 8 zones), 20-shot suite incl. both cuts, and Fresh Blind Critic **`VERDICT: PASS`** (`>= 8.0`, `0` P0s).

---

## 7. Opt-In Role-Flag & Generic-Fallback Dialogue Contract (`core/quest/`)

Per [`spec_core_quest_role_flags.md`](spec_core_quest_role_flags.md), Blakhed's Meeting Grounds **default to generic stranger mode (`flags = {}`)**; any traveler may bind their weapon at the Truce Stones, share hearth broth, trade at Fair booths, and watch meetings from the gallery, while casting a floor vote, entering Kradz deep-tunnel councils, or mediating Wildcat/Glazier kinship exchanges requires opt-in flags registered in `core/quest/role_flags.json` & `core/quest/roles/blakhed-meeting-grounds.json`:

| Role / Event Gate (`core/quest/roles/blakhed-meeting-grounds.json`) | Required Opt-In Flag(s) | Conferred By | Role-Gated Dialogue / Activity | Default Generic Fallback (`flags = {}`) |
|---|---|---|---|---|
| `blakhed_meeting.double_hall_floor_voice` | `origin.fellgang_rimfolk` OR `event.blakhed_double_hall_voiced` OR `quest.blakhed_truce_sworn` | Fellgang origin, swearing Peace Stone compact, or earning floor voice | Town Head invites PC onto the 4-hearth floor to cast a Fowler/Ice-Cutter tie-breaking tally & investigate Empty Peg #19 | Hospitable rim-folk greeting; strangers watch the Double Meeting from the timber gallery rail |
| `blakhed_meeting.glazier_tungang_kinship` | `origin.glazier_apprentice` OR `quest.lightwall_kiln_envoy` | Glazier PC origin or Lightwall envoy quest | Visiting Tungang Fixers & Kradz cavers recognize distant eastern *Mārā* loj kinship & share subterranean rim-adit lore | Guarded caver small talk about fungus-lamps and wet boots |
| `blakhed_meeting.fairfell_caravan_arbitration` | `quest.pher_caravan_champion` OR `quest.two_horns_factor` OR `event.two_horns_vouched` | Pher fairground renown or Two Horns voucher | Fair Judges & Traveller clan elders invite PC to judge a high-stakes cob heat & broker Great Caravan terms | Boisterous public horse-fair banter from outside the judges' hurdle rail |

- **QA & Automated Test Gate:** `blakhed_meeting_sim_test.gd` MUST pass both **negative** (`flags = {}` -> gallery-only Double Hall visitor & generic Fair/Kradz banter) and **positive** (binding weapon + swearing at Peace Stone grants `quest.blakhed_truce_sworn` / `--role-flag=origin.glazier_apprentice` -> unlocks floor voice & Tungang/Kradz kinship dialogue!).
