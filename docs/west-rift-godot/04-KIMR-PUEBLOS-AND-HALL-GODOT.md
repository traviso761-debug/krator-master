# Kimr Labyrinth Pueblos, Knob Hamlets & `Hall of Heroes` — Godot-Native Build Plan

**Path:** `docs/west-rift-godot/04-KIMR-PUEBLOS-AND-HALL-GODOT.md`  
**Parent Plan:** [00-MASTER-WEST-RIFT-GODOT-PLAN.md](./00-MASTER-WEST-RIFT-GODOT-PLAN.md)  
**Polity & Census:** `Kimr` (`rmwelrhij6khp`), **`12,000` total** = **`1,000`** in the 4-site keeper ring outside `Hall of Heroes` (`376.5, 1473.5`) + **`11,000`** across **8 Pueblos (`K1`–`K8`: 4 Great Houses + 4 Lesser Houses)** and **`50` knob/mesa hamlets** (`160,000 km²` chaos/graben country, `86,000 km²` floor `< +3,000 m`)  
**Canonical Sources:** `biomes/labyrinth/KIMR-SITES.md` (with owner's `2026-11-16` rulings in §0), `biomes/labyrinth/KIMR.md`, `biomes/labyrinth/PLAN-GATE.md`, `kits/kimr/PLAN.md`, `godot/kimr/km_arch.gd`, `godot/kimr/km_materials.gd`, `core/pueblo/README.md`, `core/simulation/PROPOSAL-WEST-RIFT.md` (§3.6), `openworld/LEY-LINES-SCOPE.md`, `lore/kimr-tongue.md`

---

## 1. Strict Kimr Cultural, Architectural & Material Laws

1. **Absolute Zero-Metal Taboo (`metalness == 0.00` Everywhere)**:
   - Kimr architecture, furniture (`kits/catalog` culture `kimr`), tools, weapons, and regalia contain **zero iron, steel, bronze, or copper** (deep mining violates mesa-ancestor taboos; *Gowd Warra* gold is stream-panned solely for export at `East Watch` for `Drovers` salt!).
   - Every material in `godot/kimr/km_materials.gd` and `kimr.glb` enforces `metallic = 0.00`: sun-baked adobe/plaster, buff/red Labyrinth sandstone, peeled pine/larch vigas, woolly-mammoth ivory (`bone_ivory`), *Doedicurus* glyptodont carapace domes, aurochs horn (`bone_horn`), knapped Firebliss `obsidian`, kaolin/ochre/bone-black pigments, and sewn hide.
2. **Raised Defended Platforms, T-Doors & Night-Retracted Ladders**:
   - Because megafauna stampedes (*Kwm In*), sabre-tooths, dire wolves, and *ffiwd* raiders roam the chaos floors, **every Kimr seat and hamlet stands `6–15 m` above the floor** on a natural `KSTACKS` sandstone knob, a benched mesa toe (`K2`, `K3`, `K4`), or an artificial battered stone `KmArch.draw_knob_plinth` (`K6 Tawn Rog`).
   - **No door in a Kimr pueblo ever shuts with a wooden leaf**: all room entries use stepped **T-shaped masonry openings (`KmArch._add_t_wall`)** hung with wind-reactive sewn hide screens (`0` swinging `KDoor` leaves!).
   - Ground-to-plinth and lower-terrace access uses timber pole ladders (`KmArch._add_ladder`) whose ground stage **retracts upward onto the first terrace parapet at dusk (`GameClock` night state)** during active *ffiwd* alerts or megafauna stampedes.
3. **"The Living Stay Out" at `Hall of Heroes` (`376.5, 1473.5`, Owner Locked)**:
   - Zero residential pueblos or living quarters stand inside the flooded neck pond or on the ruined arcology's island causeways. All `1,000` Hall keepers, mourners, and guards inhabit **four distinct perimeter settlements outside the pond** (`Tawn Geid`, `Causeway Vigil`, `East Watch`, `North Toe`).
4. **Owner Great-House Sizing Ruling (`KIMR-SITES.md` §0, `2026-11-16`)**:
   - Because `core/hamlet` caps villages at `500`, the **4 Great Houses (`K1`–`K4` *greidhaws*)** are laid out on `core/city` + `KPUEBLO` (`800–1,000` seat pop, multi-clan stepped blocks & `KmArch.great_house` round a central kiva court on the mesa bench, with correspondingly sized knob hamlets keeping each house's total exact), while the **4 Lesser Pueblos (`K5`–`K8`)** keep seats of `250–350` on `core/hamlet`'s defended-platform placer (`32-hamlet-platform.js`).

---

## 2. Master Directory of Kimr Sites Scoped for Godot (`Stage R5` / `MR-4 West`)

### 2.1 The Confederate Sanctuary — `Hall of Heroes` & Its Four Keeper Settlements (`1,000` Pop)

Hosted in bespoke hero scene **`godot/hall_of_heroes.tscn`** (`px 376.5, 1473.5`, `+1,113 m`, `LEY-4` `amber` nexus):

| Sub-Site | `5.1 px` | Elev | Pop | Layout & Functional Role in Godot |
|---|---|---:|---:|---|
| **`Hall of Heroes` Sanctuary Island** | `376.5, 1473.5` | `+1,113 m` | **`0` living** | Ruined arcology colonnade in the neck pond (`WATER.still`), clan bone-houses cut into columns, elevated corpse-drying decks, *Hawrog* ancestor poles lining the stone causeways, Mask House vault, and **`mg_kimr_hall`** (`1.45×` amber-veined `cycladic_idol` monolith on `LEY-4`). Truce ground where all *ffiwd* combat is forbidden (`KPartyLaw` sanctuary zone). |
| **`Tawn Geid`** (*Gate Village*) | `383, 1478` | `+1,205 m` | **`500`** | `KHAMLET` defended bench village `8 km SE` across *Gowd Warra*: houses *Pibl y Hol* (Mask-keeper's household, ochre/kaolin/bone-black Painters' workshops, Tellers, and bone-house niche-cutters). |
| **`Causeway Vigil`** *(Old Pin Head)* | `365, 1474` | `+1,206 m` | **`250`** | `9` long vigil lodges at the head of the *Way Out* (`22 km W` of the neck): `1` lodge for each of the `8` Kimr houses + **`1` lodge for `Wildcat`'s Kimr half**, plus guest-hearth space for **Warden Tribe civic-hero funeral corteges** arriving from the South Rim (`03-WARDEN-CLIFF-TOWNS-GODOT.md`). |
| **`East Watch`** *(Gorge Lock & Barter Ground)* | `386, 1473` | `+1,140 m` | **`150`** | Fortified slot-gorge mouth (`15–20` warriors rotated from all `8` houses): blocks Fellgang tomb-robbers & bolting herds; hosts the **sole external barter ground** where `Wildcat` (`427, 1453`) trades `Drovers` slab-salt & salvage tools (kept strictly at the border!) for Kimr mammoth `ivory`, glyptodont shell, aurochs horn, mammoth-wool cloaks, and panned *Gowd Warra* `gold`. |
| **`North Toe`** *(Hunters & Counters)* | `370, 1466` | `+1,180 m` | **`100`** | Small knob hamlet west of the stacks; each spring its Counters climb the Lookout stack to tally returning *Go Awd* megafauna herds. |

### 2.2 The Eight Kimr Pueblos (`K1`–`K8`) & `50` Knob Hamlets (`11,000` Pop)

Hosted via parameterized scene **`godot/kimr_pueblo.tscn`** (`extends "res://esper.gd"`) + `stream_villages.gd` for the `50` surrounding knob/mesa hamlets:

| Code | Name (*Kimr Tongue*) | Kind & Allegiance | Seat `5.1 px` | Elev & Climate | Seat / Hamlet Split (`Total`) | Rock Foundation & Megalith | Signature Economy, Megafauna & Gameplay Hook |
|---|---|---|---|---|---:|---|---|
| **`K1`** | **`Tawn Leig Geid`** *(Gate-Lake Town)* | **Great House** (*mara*: `K4`, `Wildcat`; *ffiwd*: `K2`) | `318, 1466` | `+1,530 m` `Cfb` | `850` *greidhaws* + `1,050` across `9` hamlets (**`1,900`**) | Clustered `KSTACKS` chaos knobs + **`es_leig_geid_neck`** (`LEY-4` lichen eye-stone); lookout hamlet on `313, 1454` (`550 m` Beck knob) | Winter *Kwm In* herd convergence at Gate Lake (`14 km`), shovel-tuskers, sun-trap `ballmelon`s; easternmost Great House backing `Wildcat` trade. |
| **`K2`** | **`Tawn Shwfl`** *(Shovel-Tusker Town)* | **Great House** (*mara*: `K3`; *ffiwd*: `K1`) | `308, 1514` | `+1,815 m` `Cfb` | `800` *greidhaws* + `800` across `7` hamlets (**`1,600`**) | SE bench of flat `303, 1512` mesa (`+400 m` over Chaos Lake); near `mg_w_south_chaos` (`300, 1525`) | Shallow-lake *Platybelodon* shovel-tusker & *Doedicurus* carapace workshops; raided from the east by `Kraghoul` (`372, 1514`, `128 km E`). |
| **`K3`** | **`Tawn Padyg`** *(Paddock Town)* | **Great House** (*mara*: `K2`; *ffiwd*: `K4`) | `251, 1483` | `+1,973 m` `Cfb` | `850` *greidhaws* + `850` across `8` hamlets (**`1,700`**) | Lowest bench of `3.2 km` NE bastion over Paddocks Lake + **`mg_paddocks_plinth`** (`kerf_grid`, western anchor of `LEY-4`!) | **Sacred Aurochs Herd Keepers**: hosts the quadrennial pan-Kimr **Aurochs Rite** truce hunt in the Shatter-Scarp graben corridor; ground sloths & deinotheres. |
| **`K4`** | **`Tawn Ffair`** *(Fire Town)* | **Great House** (*mara*: `K1`; *ffiwd*: `K3`, `Wildcat`) | `279, 1415` | `+2,093 m` `Cfb` | `800` *greidhaws* + `600` across `6` hamlets (**`1,400`**) | SE bench of `276, 1409` mesa over Lake E & *Weyt Warra* mouth; `Fell-Block` knobs (`259–262, 1416`) | Controls northern gorge trail into **`Firebliss`** fumarolic calderas; summer obsidian-quarry clashes (`KPartyCombat`) against `Wildcat` & `Barricade` Fellgang bands! |
| **`K5`** | **`Tawn Woʼr`** *(Water Town)* | **Lesser Pueblo** (follows `K4`) | `237, 1418` | `+2,089 m` `Csb` | `300` seat + `800` across `5` hamlets (**`1,100`**) | NE shore of Lake N under bastion (`Tlahn Warra` `145 m³/s`); `248, 1393` gorge knob | Mammoth & woolly-rhino cold-foot hunts; summer treks up *Tlahn* gorge to `Great Firebliss Vale` (`184, 1318`); longest (`9-day`, `324 km`) funeral carry to the Hall. |
| **`K6`** | **`Tawn Rog`** *(Plinth Town)* | **Lesser Pueblo** (swing house courted by `K1` & `K3`) | `292, 1478` | `+1,681 m` `Cfb` | `300` seat + `800` across `5` hamlets (**`1,100`**) | **Artificial `KmArch.draw_knob_plinth`** (`11 m` battered drystone/adobe mound — zero natural mesa within `33 km`!) | Commands Shatter-Scarp Gill (`340 m³/s`) migration bottleneck between Paddocks (`K3`) and Gate Lake (`K1`); dire-wolf & glyptodont corridor. |
| **`K7`** | **`Tawn Nob`** *(Knob Town)* | **Lesser Pueblo** (follows `K1`) | `338, 1495` | `+1,328 m` `Cfb` | `350` seat + `850` across `5` hamlets (**`1,200`**) | Natural 3-knob garden (`335, 1502`, `342, 1498`, `350, 1492`) above *Gowd Warra* | Nearest pueblo to `Hall of Heroes` (`93 km` walk): delivers the **meat, rendered fat, and melon tithe** that feeds the Hall's `1,000` non-hunting keepers. |
| **`K8`** | **`Tawn Sawt`** *(South-Lake Town, `Q8` default)* | **Lesser Pueblo** (follows `K2`) | `259, 1550` | `+1,906 m` `Cfb` | `250` seat + `750` across `5` hamlets (**`1,000`**) | Bench/plinth on Lake S east shore (`Gowd Warra` headwaters) | Includes built Station-3 seasonal dust-hunt hamlet **`Tawn Teibl`** (`257.5, 1590`, `BSk` knob 7); gomphothere & mammoth hunts from SW pit tarns. |

*(Plus `3` uninhabited seasonal summer `KCAMP` obsidian/winter-kill hunting grounds in Far-West `Firebliss`: `East Bliss Vale` `284, 1318`, `Solfatara Glen` `238, 1322`, and `Great Firebliss Vale` `184, 1318`, active only during summer calendar windows.)*

---

## 3. Godot-Native Engineering Specification (`godot/kimr/`)

1. **Extending `KmArch` (`godot/kimr/km_arch.gd`) & `KPUEBLO` JSON Bridge**:
   - `KmArch` (`R0` done) already provides volumetric-collider `knob_plinth`, `clan_house` (`v = 0..2`), `round_kiva`, `tusk_pen`, `great_house`, `_add_t_wall`, `_add_viga_row`, `_add_rib_parapet`, and `_add_tusk_crest`.
   - Add **`bake_kimr_pueblos.js`** (`[G data]`, on `KPUEBLO` + `core/city` for `K1–K4` *greidhaws* and `32-hamlet-platform.js` for `K5–K8` + `50` hamlets) exporting `godot/data/kimr/kimr_pueblos.json` with room reach-graphs, kiva placements, hide-screen T-doors, catalog `FURN` records (masks, ancestor dolls, obsidian-knapping benches, carapace cradles, `layers = 3`), and ladder state tags.
2. **Walkable Ladders & Night Retraction (`godot/kimr/km_ladder_nav.gd`)**:
   - Pair visual `KmArch._add_ladder` geometry with an angled `StaticBody3D` climb ramp (`slope <= 48°` or interactive `[E]` ladder-climb spline for `CharacterBody3D` + `KratorSimCrowd` nav-links) so citizens and the player traverse all `3–4` stepped pueblo terraces and roof-hatch kivas seamlessly.
   - At night or during *ffiwd* raid alerts, ground-tier ladders rotate `75°` upward onto the `y1` rib-parapet (`Pivot_GroundLadder`), physically severing ground entry to the `6–15 m` plinth.
3. **Megafauna Herds & Funeral/Rite Schedules (`km_sim_layer.gd`)**:
   - Spawn rigged Pleistocene/Labyrinth megafauna (`woolly_mammoth`, `pack_glyptodont` / *Doedicurus*, `aurochs`, `shovel_tusker` via shared `_FaunaDraftTemplates` `.duplicate()`, `3D` glossy gaze eyes `rough = 0.04` per `krator-props-and-furniture §3B`) along the graben herd lanes (`K3 -> K6 -> K1`).
   - Drive seasonal *Kwm In* / *Go Awd* mask processions and *Ffiwn* funeral walks into `godot/hall_of_heroes.tscn`, keeping `0` sleeping beds inside the Hall island itself.

---

## 4. Verification & Acceptance Checklist (`04-Kimr`)

- [ ] **Zero-Metal & Sanctuary Invariant Gate (`kimr_test.gd`)**: Scan every `StandardMaterial3D` / `ShaderMaterial` in `kimr_pueblo.tscn` and `hall_of_heroes.tscn` asserting `metallic == 0.0`, `kdoor_swing_leaves == 0` (hide screens only), and `hall_island_beds == 0` (`1,000` keepers housed strictly in `Tawn Geid`, `Causeway Vigil`, `East Watch`, `North Toe`).
- [ ] **Plinth, Terrace & Kiva Reachability Gate**: `CharacterBody3D` climbs from chaos floor up `knob_plinth` ramp/ladder onto Terrace 1..3, enters T-door clan rooms, descends through `0.95 m` `round_kiva` roof hatch (`upward raycast` open through hatch), and verifies retracted night ladders block ground raiders.
- [ ] **Megafauna OOM & Vulkan Visual Gate**: Confirm `GLTFDocument` megafauna herds share `1` template instance (`0` texture duplication OOM), `p95 < 16.7 ms` on RTX, and inspect Vulkan Forward+ shots of `Hall of Heroes` (`mg_kimr_hall` causeway), `K1 Tawn Leig Geid` (`KSTACKS` amphitheatre), `K3 Tawn Padyg` (bastion bench + aurochs lane), and `K6 Tawn Rog` (artificial plinth).
