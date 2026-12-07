# kits/resources: the Resources kit

World content that belongs to no culture (owner, 2026-10-15). So far it holds the **resource nodes** the building kits'
works draw on.
- **The kinds:** twenty-six since 2026-11-16 (the mined goods of Gemini's trade model, below); first twelve: iron, copper, gold, tin, silver, rare earth, coal, sulfur, saltpeter, potash, alkali salts and oil.
  Potash and alkali salts (soda and its kin, borates and lithium folded in: no finer than these two, the owner, 2026-10-23)
  are the Catch's salt field (`biomes/catch/PLAN.md` section 6a); elsewhere on Krator they are traces.
- **The grades:** each kind comes in a low, a medium and a high grade, visible and placeable.
- **Who works them:** a **mine** takes everything but oil; oil takes a **derrick**. The only derrick so far is Locus's
  Geomancer pumpjack (`ind_pumpjack`). The owner: no derrick for other cultures yet.
- **The rule:** a works takes its product from the nearest node it can work, within reach. The node's grade sets the
  workers' efficiency, which is the works' yield a worker-hour.
- **Nodes do not run out** (owner, for now).

```
cd kits/resources && python3 build.py                     # dist/resources.html
python3 verify.py dist/resources.html --assert            # invariants (headless Chromium)
python3 verify.py dist/resources.html --views "Oil seep, high grade - eye level"
python3 ../../tools/textures/pack.py kits/resources       # (from the repo root) after a change to materials.json
```

## What is in it

| Kind | Item | Worked by | Natural geological sources (`RES_SOURCES`, `v = 0, 1, 2`) |
|---|---|---|---|
| iron | `iron_ore` | mine | gossan-capped magnetite lode; tilted crimson/hematite banded iron formation (BIF); nodular bog-iron & laterite ferricrete pan |
| copper | `copper_ore` | mine | malachite-azurite oxidized porphyry gossan; native metallic copper in polygonal flood basalt; hydrothermal massive sulfide vent chimneys |
| gold | `gold_ore` | mine | auriferous milky-quartz hogback reef; braided alluvial river placer bar with magnetite pay-streak; hot-spring silica sinter breccia |
| tin | `tin_ore` | mine | exfoliated greisen granite cassiterite tor; stream-tin alluvial placer bar; coarse pegmatite dyke shedding cassiterite shoad |
| silver | `silver_ore` | mine | argentiferous cubic galena-quartz gneiss lode; wire-silver manganese-black vuggy gossan; epithermal rose rhodochrosite-silver reef |
| rare-earth | `rare_earth_ore` | mine | monazite-bastnaesite smoky-quartz pegmatite; rift ferrocarbonatite ring-ledge; botryoidal ferromanganese & regolith clay crust |
| coal | `coal` | mine | stream-eroded sandstone & cleated bituminous bluff; steeply dipping tectonic anthracite hogback; floodplain lignite & petrified-trunk bank |
| sulfur | `sulfur` | mine | steaming volcanic fumarole solfatara cone; boiling acid-sulfate brimstone sinter pool; fractured evaporite cap-rock sulfur dome |
| saltpeter | `saltpeter` | mine | blistered arid desert caliche nitratine hardpan; dry cliff-overhang nitrocalcite & guano crust; siltstone badland capillary needle-blooms |
| potash | `potash` | mine | buckled polygonal sylvite-carnallite salt-pan thrust plates; domed pink-orange carnallite diapir oozing crimson bittern brine |
| alkali | `alkali_salts` | mine | curled peach-white trona teepee plates round a pink-teal natron pool; alkaline borate tufa chimneys & white ulexite concretions |
| oil | `crude_oil` | derrick | bubbling asphaltic crude-oil seep pools; oil-gas mud-volcano gryphon cones weeping crude; bleeding tar-sandstone bluff |
| gypsum | `gypsum` | mine | tilted basin-rim bedded gypsum ledges with satin-spar; fractured hollow of giant selenite swords & desert-rose rosettes |
| halite | `salt` | mine | heaved polygonal rock-salt pressure ridges with hoppered cubes; rain-fluted crystalline salt-dome karst pinnacles |
| nickel | `nickel_ore` | mine | melt-sheet norite pentlandite under gossan; tropical brick-red limonite & green garnierite laterite; komatiite spinifex sulfide flow |
| marble | `marble` | mine | solution-fluted white Calacatta karst bluff; folded green skarn-contact cipollino marble; charcoal-black marble slashed by white calcite veins |
| zinc | `zinc_ore` | mine | resinous blackjack/honey sphalerite gossan lode; pearly blue-green botryoidal smithsonite karst; rift sulfide sphalerite-barite mound |
| emerald | `emerald` | mine | Muzo carbonaceous dark shale with white calcite & emerald prisms; biotite-gneiss pegmatite pocket with green beryl & smoky quartz |
| turquoise | `turquoise` | mine | bleached arid porphyry netted with sky-blue spiderweb veinlets; desert-varnished dark ironstone fracture with robin-egg nodules |

**The mined goods of Gemini's trade model** (2026-11-16; upgraded 2026-12-06 to purely natural unworked geological deposits): ten more kinds, in `42s-res-ore-mined.js` (`[G data]`) and three drawing fragments (`44s`, `44t`, `44u`). All are dug by a mine.

| Kind | Item | Gemini good | Natural geological sources (`RES_SOURCES`, `v = 0, 1, 2`) |
|---|---|---|---|
| lodestone | `lodestone` | `magnets` | lightning-struck fulgurite magnetite tor with iron-filing tufts; wind-rippled black titanomagnetite sand bar with bearded boulders |
| peat | `peat` | `peat` | wind-eroded blanket-bog sphagnum hag overhanging a dark humic pool with bog-oak roots; waterlogged lowland sedge-fen peat terrace |
| silica | `silica_sand` | `silica-sand` | wind-sculpted white silica-sand blowout crescent; disaggregating tepui orthoquartzite grus ledges; vitrified blast-rim trinitite silica glass |
| quartz | `quartz_crystal` | `gems` (optical quartz) | stepped milky-quartz druzy geode reef; diverging cathedral smoky & clear rock-crystal pegmatite; split flood-basalt amethyst geode pillows |
| alabaster | `alabaster` | `alabaster` | water-sculpted rounded honey-cream karstic gypsum-alabaster domes; cascading banded onyx-alabaster cave-rim flowstone |
| bitumen | `bitumen` | `pitch-tar` (its mineral leg) | viscous ropy pahoehoe-folded natural pitch-lake sheet with rainwater hollows; conchoidal jet-black gilsonite fault-dyke |
| opal | `opal` | `gems`, `photonic-opals` | rust ironstone concretions & basalt dyke split by precious fire/black opal; pearlescent opaline geothermal sinter; opalized ammolite fossil-shell bed |
| diamond | `diamond` | `gems` (Korona's diamonds, garnets) | eroded tepui quartzite puddingstone paleoplacer with pyrope garnets & octahedra; weathered kimberlite blue-ground pipe; scoured river-pothole trap |
| jade | `jade` | `frost-coral` (Verdigris Jade) | mountain cobble stream with water-polished pounamu nephrite boulders & russet cortex; sheared serpentinite-contact nephrite lens |
| amber | `amber` | `ria-amber`, `abyss-lac` (swamp amber) | undercut glauconitic blue-earth clay & lignite clifflet studded with golden resin nodules; tangled swamp-forest bog-wood & resin bank |

Their geology layers are baked into `data/geology.json` (2026-11-16; `tools/scale-model/geology.py` `mined()`, the `--mined`
pass), so the node field places them on a page that loads `42s` (`GEOLOGY.md`, "The mined goods' kinds"). Building kits that read `42r` and `44r` in place do not see them unless they also read `42s` and `44s`-`44u`.

Each kind has a def per grade:
- **Keys:** `node-<kind>-<grade>`, for example `node-coal-high` or `node-rare-earth-low` (87 defs across 29 kinds).
- **Natural deposit sources:** 2–3 unworked geological formations per kind (`42t-res-sources.js`, 75 total), selected automatically from world `{placer, province, ruin, x, z}` or explicitly via `{v: 0|1|2}` / `{source: '<id>'}`.
- **Yield:** x0.5, x1 or x2.
- **Size:** 3.2, 5.2 or 8 m.
- **Richness:** a richer node exposes richer mineral veins, larger crystal pockets, and denser talus or cobble fans.
- **Class:** `prop`, kind `res-node`, culture `generic`.
- **Tags:** `rock` (the kind), `level` (the grade) and `harvest` `{item, efficiency, works}`.

**The rule** (`42r-res-ore.js`, [G data]):
- **Which node:** a works takes from the nearest node of a kind it can work, within 400 m. A mine never takes oil, and a
  derrick takes only oil. A tie goes to the higher grade. With no node in reach, the works stands idle.
- **The rate:** Voth's mine producer's 0.05 lots a worker-hour, times the grade's yield.
- **Which works a building is:** `resWorksOf` reads a `works` field, then a `role` tag of `mine` or `derrick`, then the
  catalog keys listed in `RES_ORE.works` (`ind_pumpjack`). Locus's files are not changed.
- **The form:** plain data and pure functions, for core/simulation's producers and for Godot.

## Who uses it

- **kits/islanders**, **kits/construction**, **kits/dzagh-vardzi**, **kits/spider-lake** and six sibling Kuran/Rift kits, plus **settlements/isle-demo**, **settlements/lightwall**, **settlements/mirabilis** and **openworld/isle-demo** read `42r-res-ore.js` and `44r-res-nodes.js` in place (with `resK` falling back cleanly where a host build packs fewer mineral families).
- **Godot** imports `godot/data/vehicles/resources.glb` (`tools/vehicles_pack.py --export-glb resources --variants 5`).

## How it is made

The engine is `core/engine`, **read in place**, with the standard placeholder sky (`core/atmos/placeholder`).

The kit's own files:
- `26k-kit.js`, `27z-res-mat.js`: the identity, 63 packed PBR mineral/ore/evaporite/rock/ground sets (`materials.json`), and surface roughness/metalness calibration;
- `42r-res-ore.js`, `42s-res-ore-mined.js`: the 29 kinds and the works rule (`[G data]`);
- `42t-res-sources.js`: the 75 natural geological deposit sources and deterministic world-geology resolver (`[G data]`);
- `44r-res-nodes.js`, `44s-res-nodes-metal.js`, `44t-res-nodes-gem.js`, `44u-res-nodes-ground.js`: sculpted 3D geological node builders (`resTor`, `resStrataLedge`, `resColumn`, `resCrystalCluster`, `resBotryoid`, `resPlacerBar`, `resApron`, `resTalus`);
- `89-rows.js`: the showcase sheet, one row per kind showing `low`, `medium`, `high` (`v=0`) alongside the `high` alternative natural sources (`v=1`, `v=2`) — 133 placed sites.

All 63 mineral, ore, rock and ground families are packed from `core/materials/library` (`materials.json`, `tex/`), leaving 0 bare opaque meshes on the page. See `API.md` and `KNOWN_ISSUES.md`.

## Where the nodes are: the geology, the node field and the ledger (2026-10-26)

`GEOLOGY.md` has the format, the rules, adoption and the Godot notes. In short:
- **Two more kinds,** from the evaporite rings: **gypsum** (`node-gypsum-*`, a closed basin's rim: pale bedded crust, selenite
  blades) and **rock salt** (`node-halite-*`, item `salt`: a pit cut in the pan's white crust, the blocks stacked). Fourteen in all,
then two from the geology's new rocks (2026-11-03, `REBAKE-PLAN.md` R3): **nickel** (`node-nickel-*`, item `nickel_ore`: a dark norite outcrop
with brassy sulphide, at the crater's melt-sheet margin and on bare mantle) and **marble** (`node-marble-*`, item `marble`, a
quarry on the library's `rock.marble012`, where a pluton or a volcano cooked the limestone). Sixteen kinds, 48 defs; then the **gems** (2026-11-16, the owner: the Coyote Men's exports, `kits/coyote`): **emerald**
(`node-emerald-*`) and **turquoise** (`node-turquoise-*`), added to the bake in place (`geology.py --gems`): eighteen kinds, 54 defs; with the mined goods (2026-11-16, above), twenty-nine kinds and 87 defs.
- **The geology** (`tools/scale-model/geology.py` -> `data/geology.json`): a province per scale-model cell (sedimentary,
  crystalline, volcanic, evaporite, rift; ruin ground as a flag) and one prospectivity byte per family per cell.
- **The node field** (`45r-res-field.js`, `KRES.nodesIn(tile)`): one candidate per family per placement cell, by KRAND, kept
  under the cell's prospectivity; any tile alone, the same in Godot. Gold and tin **placers** are carried down the model's rivers
  from the lode nodes; **potash and alkali** (the Catch's) sit where its closed basins dry last, inside halite, inside gypsum.
- **The ledger** (`46r-res-ledger.js`, `data/ledger.json`): what each polity's towns reach within a day, what it must import,
  what it can sell (`RES_LEDGER.tradeGoods` is core/simulation's `SIM.trade` `goods`), and the fairness audit.
- **The page's geology map** (G, or the button at the bottom left): the provinces, one family's prospectivity, and a 120 km
  window's nodes by family (click the map to move it).
- `node kits/resources/tests/test-res.js` checks all of it (44 checks, each with a negative); `godot/kres_field_test.gd`
  checks the GDScript twin against it.
- **The re-bake after a region-polygon or pin change** (2026-12-03 sweep): `geology.py` takes positional arguments (the data
  dir, `51-region-store.js`, `60-settlements.js`, `geology.json`) plus `--cell 4`; a bare `--cell` prints usage. Then
  `--lodes`, `node kits/resources/tests/test-res.js --ledger`, and `godot/tools/sync_core.py`.

## Doors and glass (core/door, 2026-11-03)

The owner: "remove all dark voids and make all windows, doors and portals actual doors or windows that have transparency". The page loads `core/door` (KDOOR, KGLASS, KDOORHOST) and the engine draws it (`core/engine/36o-open.js`: `svLeaf`, `svDoorway`, `svPane`, `svRoom`). A door leaf is a KDOOR record with a stable id (`<def key>.<placement>.d<n>`), shut unless the builder drew it standing open; **E** opens or shuts the one within reach (walking or flying), and `KDOOR.open(id, {by: 'npc'})` does the same for a quest or an NPC. A door on a body with nothing behind it is locked. `_api.openings()`, `_api.doorExport()` and `_api.doorState()` are on the probe. The page has no `core/walk`, so the doors carry no walk blocks here.

What it changed here: nothing to change (the nodes are props: no doorway or window); the page loads `core/door` because the engine draws through it.
