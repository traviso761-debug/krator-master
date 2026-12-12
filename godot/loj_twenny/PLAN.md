# Loj Twenny in Godot: the plan (2026-12-12)

The owner: "port it and update it". A Godot-native Loj Twenny (`res://loj_twenny.tscn`) whose sim passes the Skywatch-rules
audit (`.claude/skills/sim-integration`), keeping the hold's own features. The page (`settlements/loj-twenny`) stays the
source of the layout: the scene draws its plan, it does not lay a new one.

## 1. The data: exported from the page

`godot/tools/export_loj_twenny_godot.py` loads `settlements/loj-twenny/dist/loj-twenny.html` in headless Chromium and writes
`godot/data/loj_twenny/`:

| File | What |
|---|---|
| `hold.json` | `LT.ST`, the decks; the 64 sites (def key, front foot and turn, state, deck, doors, void plan, the furniture TG.tg.draw laid: 529 pieces of the catalog's Tungang set); the 23 ways; KCITY.cavern's nav (169 nodes); the ways' lamps and every KCAVELIGHT record (254); KWALK's floors and blocks; the vehicles' poses; the count wall's words |
| `rock.json`, `rock.bin` | the one KCAVERN the page carves (station 3's void and the hold's), the 224 chunks it draws, in the bake format `krator/kcavern.gd` reads |
| `station.glb` | the station as the Line's own code draws it (lining and way, the way's details, the station's works) and the hold's ways' paint bands and lamp housings (KSPIKE.gltf) |
| `vehicles.glb` | the kept train at the island, the branch shuttle at the stop (the segment's train), the trolley (the hauliers' cart) |

## 2. The scene (`godot/loj_twenny.gd`, `loj_twenny/lt_hold.gd`)

- The rock: `KCavern` (krator/kcavern.gd) from the bake; colliders from the walk floors and blocks (volumetric boxes).
- The station: `station.glb` loaded at run time; the kept train static; the shuttle moved by the sim's train (in at its stop on
  the timetable, gone south between); the trolley as each cart's drawn body.
- The defs: the Tungang kit pack (`data/kits/tungang.glb`, `KratorMultikitCity`), each site at its front foot.
- The furniture: the catalog's pieces (`data/vehicles/catalog-props.glb` through `krator/vehicles_loader.gd`), at 0.94; the
  beds, seats and containers the sim uses are these pieces.
- The light: the KCAVELIGHT records as lights (red on the quiet deck, green on the Line, amber at work, wax and glow-cap
  in the rooms), no sky; the count wall in the Tungang script.

## 3. The sim (`loj_twenny/lt_sim_layer.gd`, `lt_goods.gd`)

On Esper's model (`esper/es_sim_layer.gd`) and the shared modules (`krator/sim/town/`). What the JS audit found, fixed:

| JS audit | Godot |
|---|---|
| walks in motion seconds (a 238 m walk 61 game minutes; 30% of the time walking) | walks at the drawn speed under KGamePace's 1x (1.3 m/s, 3.25 m a game minute); the trips planned short: workers housed near their works, the bath taken on the work deck after the turn, the market errand every few days; the share of time walking reported |
| purchases land in the pantry at the market | the shopper carries them home in a bag (30 kg) and stows them in the home's mash bin |
| the market sells from the stores 171 m off | the market's stalls hold their own stock, carried to them by the porters |
| wax, ice melt and plate drawn hourly by nobody | the lamp-tender takes the wax at the stores and burns it on the round; the Fixers take the plate to the shop and spend it working; the ice is taken out of the cold store by the stores' keeper |
| goods are counts | kg with densities, in the drawn containers (`cargo_amounts.json`); the carts (trolleys), the train's van and the Travellers' backs bounded by kg and m3 |
| no money | the Union's scrip (`chit`): KMoney accounts for the loj's chest, each till, each household, the train's and the Travellers' road accounts, the player; a trade screen at the island market |

Kept: the three turns and the bell; the five need meters with traits (eat, sleep, company, wash, voice; and drink); unrest by
trade (grumbling, demands, strikes, a steward by show of hands); the Big Meeting and the weekly loj meeting; the train on its
timetable; the blight crisis. The shared parts go in `krator/sim/town/`: `ktown_needs.gd` (meters, traits, happiness, bands,
loyalty), `ktown_unrest.gd` (the pool by class, stages, demands, strikes), `ktown_meetings.gd` (the calendar of commanded
meetings, the hands).

**The census on the drawn berths.** The page's census (165) counts six a set and two a cut; the page draws two box beds a set
and one gallery bunk (two or three high) a cut, and none in the carriage houses. Every sleeper has a drawn berth: the hold
hot-bunks by turn (the three turns are why a berth serves three: a set's two beds sleep six), children and elders on the
night turn. The census is what the berths hold.

## 4. Stages (each committed)

1. Exporter and data.
2. The scene, its headless test (`tests/loj_twenny_test.gd`).
3. The sim, its audit (`tests/loj_twenny_sim_audit_test.gd`, copied from Esper's), 4 days.
4. The trade screen, the gallery row, GPU shots on the rtx lane, the skill's records.
