# The tech tree and production system (design)

Proposed, 2026-12-17, with the owner's answers of the same day. It builds on the owner's rulings in `RECONCILE.md` section 7 (decisions 5 to 14). Nothing here is
built: no sim, town or catalog file was changed. The same data is in `registry.json` (the sketch until 2026-12-21, when it became the registry the sim reads,
`krator/sim/town/ktown_registry.gd`), and the tables below were
made from it.

**In short**
- 70 general techs in 18 families, 16 cultural techs and 20 regional products.
- Start levels for 42 polities. Of 756 cells, 508 are my defaults, because the lore is silent. They are marked `?`.
- 180 recipes in one record shape, with the same inputs and time in every town.
- 134 kinds of station. 78 are drawn, 8 exist for one culture only, 15 are drawn in part, 9 exist only as a building, 23 are missing, and one is a place on the land with no piece to draw.
- **The owner answered all 33 questions on 2026-12-17.** The answers are in section 5.1, and the tables use them.

**Three findings to know first**
1. **The towns and the regional table are 10 to 200 times apart.** A Skywatch weaver makes 3.4 kg of cloth an hour. The regional
   table says .015. Neither can be the one shared recipe, so section 3 proposes real hand-craft times, which mostly fall between.
2. **Skill alone barely shows as speed.** On Skywatch's curve, a town where a quarter of the silversmiths are masters makes only
   7% more than an ordinary one. If masters are to be Voth's and Xanadu's edge, skill must also raise quality and price (question 3).
3. **The hand and water tiers have art; the engine and electronics tiers mostly do not.** There is no soldering, coil-winding, valve or
   garage bench anywhere in the catalog.

## 1. The tech tree

### How it works

- **A family has levels.** Level 1 is what nearly everyone has. The tech's id is the family and the level: `electronics_2`. This is the
  form the step 7a hooks already use.
- **A tech unlocks stations, and a station runs recipes.** A station's tier is the level of the tech that unlocks it. A recipe needs a
  station of at least its own tier.
- **A level needs the level below it,** and the techs listed beside it. One exception: the Seers' `electronics_4` (Flux Electronics) is a side branch, so
  `electronics_5` (Cyber-Electronics) needs `electronics_3` and not 4.
- **Cultural techs** unlock a unique workshop for the polities that hold them. **Regional products** are the same record, tied to the
  region that first exported the good.
- **A tech can be *kept*.** A polity may hold a level without its prerequisites because it keeps Ancient equipment or buys the parts. It
  can run and repair what it has, but cannot build another. This fits the lore: the Tungangs' Rift Line, Voth's arcology power.
- **Crops gate themselves.** `kits/crops` already ties some plants to a home region (the two lacquer trees, the Eternian wine grape).
  A recipe that needs such a crop needs no second gate.

Five families beyond the owner's thirteen were needed for the goods the towns trade: mining, paper, instruments, chemistry and building.

### General techs

#### Agriculture

| Tech | What it is | Needs, beside the level below | Workshops and stations it unlocks | Recipes it enables |
|---|---|---|---|---|
| `agriculture_1` | Hoe and sickle | - | Field, bed or terrace; Threshing floor; Fungus bed; Drying rack; Hives; Byre, pen and trough | grain field, rice field, taro field, potato field, orchard, grape field, cotton field, hemp field, cane field, agave field, tea field, cacao field, tobacco field, oilseed field, saffron field, coffee field, spice field, dye field, incense tap, herbs, poppy field, fungus bed, fodder field, hives, livestock, milk, wool, eggs |
| `agriculture_2` | Plough and irrigation | `metal_1`, `wood_2` | Plough and team; Irrigation lift | - |
| `agriculture_3` | Improved seed, glasshouse, fertiliser | `ceramics_3`, `chemistry_2` | Glasshouse bench; Ring terrace with grain lift; Seed drill and reaper | - |
| `agriculture_4` | Tractor and threshing machine | `vehicles_3`, `metal_4` | Tractor and threshing machine | - |

#### Food and drink

| Tech | What it is | Needs, beside the level below | Workshops and stations it unlocks | Recipes it enables |
|---|---|---|---|---|
| `food_1` | Hearth, quern, smoke and salt | - | Hand quern; Kitchen hearth; Tea and spice counter; Smoke and drying rack; Butcher's block; Fermenting vat | flour, flatbread, tsampa, butcher, salted fish, dried fruit, chai |
| `food_2` | Oven, geared mill, dairy, brewhouse | `ceramics_1`, `power_1` | Geared grain mill; Bread oven; Churn and cheese press; Mash tun and copper; Malting floor; Oil or cider press; Tea withering, rolling and firing; Cacao press | bread, cheese, butter, cookingoil, tea, malt, beer, wine |
| `food_3` | Still, sugar house | `metal_1`, `wood_2` | Pot still; Riddling rack and corking bench; Cane mill; Sugar boiling train | sugar, whiskey, rum, arrack |
| `food_4` | Cold plant, canning, bottling | `power_3`, `ceramics_3`, `metal_4` | Cold plant, cannery, bottling | - |

#### Textiles

| Tech | What it is | Needs, beside the level below | Workshops and stations it unlocks | Recipes it enables |
|---|---|---|---|---|
| `textiles_1` | Spindle and ground loom | - | Hand spinning; Loom (ground, upright, treadle); Qiviut comb stand; Silk reel; Fleshing beam and tan vats; Ropewalk | yarn, cloth, silk cloth, leather, cordage |
| `textiles_2` | Spinning wheel, treadle loom, dye house | `wood_2`, `chemistry_1` | Spinning wheel; Dye vat; Felting press; Tailor's bench; Cobbler's bench | dyed cloth, felt, clothes, footwear, tack |
| `textiles_3` | Silk rearing, drawloom, sewing machine | `metal_2` | Silkworm trays; Drawloom; Sewing machine | cocoons, silk |
| `textiles_4` | Power loom | `power_2`, `metal_4` | Power loom and spinning frame | - |

#### Metal and smithing

| Tech | What it is | Needs, beside the level below | Workshops and stations it unlocks | Recipes it enables |
|---|---|---|---|---|
| `metal_1` | Casting copper and bronze, cold forging | `chemistry_1` | Crucible furnace and casting; Great bronze casting pit; Paktong hearth; Forge and anvil | copper, bronze, brass, tools |
| `metal_2` | Bloomery and forge | - | Bloomery; Vice bench and grindstone | iron ore bloom, iron scrap |
| `metal_3` | Blast furnace, steel, trip-hammer | `power_2`, `ceramics_2` | Water trip-hammer; Blast furnace and steel hearth | coke, iron blast, steel |
| `metal_4` | Machine shop, welding | `instruments_3`, `power_2` | Lathe, mill and drill press; Welding bench | - |

#### Jewellery

| Tech | What it is | Needs, beside the level below | Workshops and stations it unlocks | Recipes it enables |
|---|---|---|---|---|
| `jewellery_1` | Beads, shell, knapping | - | Shell and bead bench | - |
| `jewellery_2` | Silver and gold smithing | `metal_1` | Silver and goldsmith's bench | goldwork, silverwork |
| `jewellery_3` | Refining, assay, mint, gem cutting | `instruments_1`, `chemistry_2` | Lapidary wheel; Parting still and assay furnace; Mint | gold refine, silver refine, coin, gems |

#### Ceramics and glass

| Tech | What it is | Needs, beside the level below | Workshops and stations it unlocks | Recipes it enables |
|---|---|---|---|---|
| `ceramics_1` | Clamp kiln, earthenware, brick | - | Potter's wheel; Pottery kiln; Brick mould and kiln | pottery, brick |
| `ceramics_2` | Glaze, stoneware, blown glass | `chemistry_1` | Glassblowing furnace; Moonglass kiln and gangsaw | glass |
| `ceramics_3` | Window glass, fine ceramics, firebrick | `extraction_2` | Porcelain kiln; Crown or sheet glass works | fine ceramics, firebrick, panes |
| `ceramics_4` | Optical and technical glass, insulators | `instruments_3`, `chemistry_3` | - | - |

#### Wood and lacquer

| Tech | What it is | Needs, beside the level below | Workshops and stations it unlocks | Recipes it enables |
|---|---|---|---|---|
| `wood_1` | Adze and carving | - | - | tanbark, timber, fuelwood |
| `wood_2` | Joinery, pit saw, cooper, wheelwright | `metal_1` | Pit saw; Joiner's bench; Cooper's bench and fire; Wheelwright's frame; Lacquer bench and damp cabinet | cigars, boards, furniture, casks |
| `wood_3` | Water sawmill, shipyard | `power_2`, `metal_1` | Sawmill; Slipway | hull |
| `wood_4` | Veneer and plywood | `metal_4` | - | - |

#### Arms

| Tech | What it is | Needs, beside the level below | Workshops and stations it unlocks | Recipes it enables |
|---|---|---|---|---|
| `arms_1` | Bow, spear, blade | - | Bowyer and fletcher | weapons, bows |
| `arms_2` | Crossbow, mail and plate | `metal_1` | Armourer's bench | armor |
| `arms_3` | Black powder, musket, cannon | `chemistry_2`, `metal_1` | Powder stamp and corning house; Gunsmith's bench | cannon, gunpowder, musket, ammunition |
| `arms_4` | Rifling, cartridges, rockets | `metal_4` | Gun works (boring, rifling, proofing); Rocket bench | rifle |

#### Vehicles and mechs

| Tech | What it is | Needs, beside the level below | Workshops and stations it unlocks | Recipes it enables |
|---|---|---|---|---|
| `vehicles_1` | Cart and tack | `wood_1` | - | mounts |
| `vehicles_2` | Wagon and hull | `wood_2` | - | cart |
| `vehicles_3` | Engine vehicles | `power_3`, `metal_4`, `chemistry_3` | Garage bay and engine stand | crawler |
| `vehicles_4` | Walker refit | `electronics_2` | Mech bay | - |

#### Electronics

| Tech | What it is | Needs, beside the level below | Workshops and stations it unlocks | Recipes it enables |
|---|---|---|---|---|
| `electronics_1` | Wiring and lamps | `metal_2`, `ceramics_2` | Wiring and lamp bench | electrics |
| `electronics_2` | Motors, relays, magnets | `power_4` | Coil winder | servomotors, power relays |
| `electronics_3` | Circuits, valves, radio, cell charging | `ceramics_3`, `chemistry_2` | Circuit etching and solder bench; Vacuum-valve bench; Cell charging and winding bench | circuits, cell charge |
| `electronics_4` | Flux Electronics: superconductors, flux instruments, cell rebuilding | `metal_1` | Flux atelier | cell rebuild |
| `electronics_5` | Cyber-Electronics: processor cores on salvaged chips | `electronics_3`, `instruments_3` | Processor-core bench | processor cores |

#### Power

| Tech | What it is | Needs, beside the level below | Workshops and stations it unlocks | Recipes it enables |
|---|---|---|---|---|
| `power_1` | Hand and beast | - | Hand crank, treadle or whim | - |
| `power_2` | Water and wind | `wood_2` | Waterwheel; Windmill | - |
| `power_3` | Steam and petrol engines | `metal_3` | Steam engine and boiler; Petrol engine on a line shaft | - |
| `power_4` | Dynamo and grid | `electronics_1` | Dynamo or turbine set | grid power |

#### Medicine and biomods

| Tech | What it is | Needs, beside the level below | Workshops and stations it unlocks | Recipes it enables |
|---|---|---|---|---|
| `medicine_1` | Herbs and poultices | - | Herb bench | poultice |
| `medicine_2` | Apothecary and sickroom | `ceramics_1` | Opium press | tonic, opium |
| `medicine_3` | Surgery and refined drugs | `chemistry_2` | Drug bench (pill press, microscope); Surgery table | refined drugs |
| `medicine_4` | Grafts and flesh-shaping | - | Flesh-shaper's table and vat; Gill-mist bath | - |

#### Cybernetics

| Tech | What it is | Needs, beside the level below | Workshops and stations it unlocks | Recipes it enables |
|---|---|---|---|---|
| `cybernetics_1` | Fitted prosthetics | `medicine_2`, `metal_2` | Prosthetic bench | - |
| `cybernetics_2` | Cyber clinic (fits bought implants) | `medicine_3`, `electronics_2` | Cyber clinic chair | - |
| `cybernetics_3` | Implant works | `electronics_5`, `ceramics_3` | Implant bench | - |

#### Mining, salt and oil (added)

| Tech | What it is | Needs, beside the level below | Workshops and stations it unlocks | Recipes it enables |
|---|---|---|---|---|
| `extraction_1` | Pick, pan and salt pan | - | Mine face and hoist; Sluice and cradle; Salt pan; Quarry block; Boat, net and landing; Dive stage | fish, pearls, salt, clay, silica sand, marble, coal, peat, iron ore, copper ore, sulfur, salvage |
| `extraction_2` | Shaft, whim, stamp mill | `metal_1`, `wood_2` | Stamp mill | - |
| `extraction_3` | Blasting, pumps, shallow wells | `chemistry_2`, `power_2` | Shallow pumpjack | oil shallow |
| `extraction_4` | Deep drilling, rare-earth separation | `power_3`, `metal_4`, `chemistry_3` | Deep drill; Rare-earth still | - |

#### Paper, print and books (added)

| Tech | What it is | Needs, beside the level below | Workshops and stations it unlocks | Recipes it enables |
|---|---|---|---|---|
| `paper_1` | Scribe | - | Scribe's desk | ink, books scribe |
| `paper_2` | Paper and woodblock | `wood_1` | Paper vat and drying boards; Block or screw press | paper, books print, almanacs |
| `paper_3` | Movable type and bindery | `metal_1` | Type case and bindery; Archive and drafting desk | - |
| `paper_4` | Rotary press | `power_3`, `metal_4` | - | - |

#### Optics and instruments (added)

| Tech | What it is | Needs, beside the level below | Workshops and stations it unlocks | Recipes it enables |
|---|---|---|---|---|
| `instruments_1` | Tally, balance, sundial | - | - | - |
| `instruments_2` | Astrolabe, simple lens | `metal_1`, `ceramics_1` | - | - |
| `instruments_3` | Clockwork, ground lenses, telescope | `metal_1`, `ceramics_2` | Lens grinding bench; Clock and instrument bench | lenses, instruments |
| `instruments_4` | Precision lathe work | `metal_4` | - | - |

#### Chemistry (added)

| Tech | What it is | Needs, beside the level below | Workshops and stations it unlocks | Recipes it enables |
|---|---|---|---|---|
| `chemistry_1` | Charcoal, lime, tar, ash | - | Hearth and stone anvil (scrap reforging); Charcoal clamp or coke oven; Lime kiln; Potash and alkali works; Lac refinery | charcoal, tools reforged, lime, potash, alkali, pitch tar |
| `chemistry_2` | Saltpeter, sulfur, soap, wax | `ceramics_1` | Saltpeter vat; Wax works; Soap copper | saltpeter, soap, candles |
| `chemistry_3` | Acid, refining, rubber | `ceramics_3`, `extraction_2` | Acid works; Oil refinery; Rubber press | sulfuric acid, refine oil, rubber |

#### Building and light (added)

| Tech | What it is | Needs, beside the level below | Workshops and stations it unlocks | Recipes it enables |
|---|---|---|---|---|
| `building_1` | Mud, thatch, shutter, oil lamp | - | Building site | - |
| `building_2` | Brick, lime, lantern, small panes | `ceramics_1`, `chemistry_1` | - | - |
| `building_3` | Glazed windows, kerosene lamp, cement | `metal_1` | - | - |
| `building_4` | Electric light | `power_4` | - | - |

### Cultural techs

| Tech | Name | Needs | Held at the start by | Workshop | Recipes | Basis |
|---|---|---|---|---|---|---|
| `gun_works` | Republican gun works | `arms_4` | Iron Republic | Gun works (boring, rifling, proofing) | rifle | decision 14 |
| `rocket_works` | Rocketeers' works | `arms_4` | Iron Republic | Rocket bench | rockets | `LORE.md`:358-367; trade model |
| `mech_works` | Izani mech works | `vehicles_4` | Empire of Iziz | Mech bay | mech parts, mech rebuild, mech new | decision 14 |
| `ring_farming` | Ring farming | `agriculture_3` | Torus | Ring terrace with grain lift | none yet | decision 9, as 14 refines it; `LORE.md`:528 |
| `deep_drilling` | Deep drilling | `extraction_4` | Yuni, Eternal State, Order of Historians | Deep drill | oil deep | the owner, `TRADE-SCOPE.md`:22 |
| `rare_earth_separation` | Rare-earth separation | `extraction_4` | Yuni, Eternal State, Order of Historians, Tungang Union | Rare-earth still | rare earth | the owner, `TRADE-SCOPE.md`:22 |
| `siphon_wax` | Siphon machine wax | `chemistry_3` | Yuni | Wax works | machine wax | `GEOMANCER-SCOPE.md`:23 |
| `flesh_shaping` | Flesh-shaping | `medicine_4` | Realm of Dalab | Flesh-shaper's table and vat | biogel, genecraft | `LORE.md`:222 |
| `grown_biotech` | Grown biotech | `medicine_4` | Hykkousoi | Gill-mist bath | none yet | `LORE.md`:764 |
| `implant_works` | Implant works | `cybernetics_3` | Yusar | Implant bench | implants | `LORE.md`:964; trade model |
| `flux_atelier` | Seer atelier | `electronics_4` | The Seers | Flux atelier | superconductors | `NORTHERN-CARTELS-SCOPE.md`:66-77 |
| `rift_windings` | Rift Line windings | `electronics_3` | Tungang Union | Cell charging and winding bench | none yet | `LORE.md`:250-271 |
| `great_bronze` | Great bronze casting | `metal_1`, `wood_2` | Free Clans of Ardent | Great bronze casting pit | great bronze | the owner, `LORE.md`:385 |
| `watered_steel` | Watered steel | `metal_2`, `ceramics_2` | Shumari | Crucible furnace and casting | watered steel | `PROPOSAL-SHUMAR.md`:277 |
| `paktong_smelting` | Paktong smelting | `metal_1` | Fleetborn | Paktong hearth | paktong | `CROOK-RIA-SCOPE.md`:92 |
| `open_schematics` | Open schematics | `paper_3` | Order of Historians | Archive and drafting desk | none yet | `RELICS-SCOPE.md`:74 |

### Regional products

| Tech | Name | Needs | Held at the start by | Workshop | Recipes | Basis |
|---|---|---|---|---|---|---|
| `champagne` | Champagne | `food_3`, `ceramics_2` | Eternal State | Riddling rack and corking bench | champagne | decision 8; trade model |
| `scotch` | Scotch | `food_3` | Free Clans of Ardent | Pot still | scotch | decision 8; the owner, `LORE.md`:385 |
| `mezcal` | Mezcal | `food_3` | Dasri, Jabal Shiekdom | Pot still | mezcal | decision 8; `PROPOSAL-JABAL.md`:13 |
| `tequila` | Tequila | `food_3` | Realm of Dalab, Shumari | Pot still | tequila | `CONTINENTAL-SCOPE.md`:286 |
| `ranjrum` | Ranjrum | `food_3` | Port Mira and Marr, Hykkousoi, Vothic Kingdom | Pot still | ranjrum | decision 8; the owner, 12-17: any Throne polity with the Ranj plant, colonisers included |
| `sake` | Sake | `food_2` | Reed Lake, Eternal State, Xanadu Sultanate | Fermenting vat | sake | trade model |
| `alecap_beer` | Alecap beer | `food_1`, `ceramics_1` | Zeijani | Fermenting vat | alecap | `LORE.md`:766-780 |
| `melinbru` | Melon beer | `food_1`, `ceramics_1` | Kimr | Fermenting vat | melinbru | `LORE.md`:1193-1441 |
| `cacao_house` | Cacao fermentary | `food_2` | Xanadu Sultanate | Cacao press | cacao, cacaocake | `LORE.md`:636 |
| `lacquerware_vale` | Vale lacquerware | `wood_2` | Xanadu Sultanate | Lacquer bench and damp cabinet | lacquersap, lacquer, lacquerware | decision 8; the owner, `TRADE-SCOPE.md`:460 |
| `lacquerware_eternian` | Eternian lacquerware | `wood_2` | Eternal State | Lacquer bench and damp cabinet | lacquersap, lacquer, lacquerware | decision 8; the owner, `TRADE-SCOPE.md`:460 |
| `abyss_lac` | Abyss-lac | `chemistry_1` | Reed Lake | Lac refinery | lacquerware reed, abyss lac | `kits/tabisti/PLAN.md`:7 |
| `porcelain` | Porcelain | `ceramics_3` | Eternal State | Porcelain kiln | porcelain | `LORE.md`:969-971 |
| `moonglass` | Moonglass and photonic opal | `ceramics_2`, `jewellery_3` | Laitwal | Moonglass kiln and gangsaw | moonglass | `LORE.md`:678-686 |
| `qiviut` | Qiviut | `textiles_1` | Yeti Kingdom, Silkhead, Talia and Keepwell | Qiviut comb stand | qiviut | decision 8; the owner, 12-17: also Spider Lake and Tiguantin |
| `brocade` | Vale brocade | `textiles_3` | Xanadu Sultanate | Drawloom | brocade | `CONTINENTAL-SCOPE.md`:415 |
| `tartan` | Clan tartan | `textiles_2` | Free Clans of Ardent | Loom (ground, upright, treadle) | tartan | `LORE.md`:385 |
| `spider_silk` | Spider silk | `textiles_1` | Beast Riders and Girder, Silkhead | Silk reel | spider silk | `LORE.md`:411-429 |
| `murex_purple` | Murex purple | `textiles_2` | Vothic Kingdom, Hykkousoi | Dye vat | murex cloth | `PROPOSAL-VOTH.md`:144; `TRADE-SCOPE.md`:555 |
| `hashish` | Hashish | `agriculture_1` | Realm of Dalab | Drying rack | hashish | the owner, `TRADE-SCOPE.md`:26 |

Beer, wine, whiskey, rum, arrack and cheese are general recipes in this draft, because the lore gives each several homes (question 18).

## 2. Who holds what at the start

**Reading the tables.** **Bold**: from an owner's ruling. Plain: from the lore or a scope. `?`: my default. `°`: kept, not rebuildable.
The electronics column follows decision 10: Yusar 5, Seers 4, the Eternians, Yuni and the Order 3, Iziz and the Republic 2, other civilised
polities 1, tribal and Bronze Age polities 0. The source lines behind the lore cells are in `tech-tree-lore.md`, in this session group's notes folder (outside the repo).

| Polity | Farm | Food | Text. | Metal | Jewel. | Ceram. | Wood | Arms | Vehic. |
|---|---|---|---|---|---|---|---|---|---|
| Yusar | 2? | 2 | 1? | 3? | 1? | 4 | 2? | 2? | 3° |
| The Seers (Order of the Needle) | 1? | 1? | 2? | 1 | 2? | 2? | 2? | 1? | 1? |
| Eternal State | 2 | 3 | 3 | 4? | 3? | 4 | 2 | 3 | 3 |
| Yuni, Geomancers and Locus | 2? | 3? | 2 | 4 | 2? | 3 | 2? | 3 | 3 |
| Order of Historians | 2? | 2? | 2? | 2? | 2? | 2? | 2? | 1? | 1? |
| Empire of Iziz | 2? | 3? | 2? | 4 | 3? | 3 | 3 | **3** | **4** |
| Iron Republic | 2? | 3? | 2? | 4 | 3? | 4? | 3 | **4** | 3 |
| Tungang Union | 1 | 2? | 1? | 2 | 1? | 2? | 2? | 2? | 2 |
| Realm of Dalab | 2? | 3 | 2? | 2 | 2? | 2? | 2? | 2? | 2? |
| Vothic Kingdom (with Shim, Almua, Drum, Zey'danin) | 2? | 3 | 2 | 2? | **3** | 2 | 3 | 3 | 2 |
| Torus (Voth) | **3**° | **3** | 2? | 2? | 2? | 2? | 2? | 2? | 2? |
| Xanadu Sultanate | 2 | 3? | 3 | 3? | **3** | 3? | 3 | 3 | 2? |
| Qiblai | 2? | 2? | 3? | 3? | 3 | 3? | 2? | 2? | 2? |
| Laitwal, the Glaziers | 1? | 2? | 2? | 2? | 3 | 3 | 2? | 1? | 1? |
| Theodiga | 2? | 2? | 2? | 2? | 2? | 2? | 2? | 2? | 1? |
| Talia and Keepwell | 2? | 2? | 2? | 2? | 2? | 3? | 3 | 2? | 2? |
| Jimjam | 2? | 3 | 2 | 2? | 2? | 3 | 2? | 3? | 2? |
| Free Clans of Ardent | 2? | 3 | 2 | 1 | 1? | 1 | 2 | 3 | 2 |
| Hykkousoi (Ys, Tethis, Trigon, Pontus) | 1? | 3 | 2 | 1 | 2 | 2 | 3 | 1? | 2 |
| Kautoa and Valapo | 1? | 2 | 2 | 2 | 1 | 2 | 3 | 1? | 2 |
| Port Mira and Marr | 2? | 3 | 2? | 2? | 2 | 2? | 3 | 3? | 2 |
| Zeijani | 1 | 2? | 1? | 1? | 2 | 1? | 2? | 1? | 1? |
| Shumari | 2? | 3 | 2 | 2 | 2 | 2 | 2 | 2 | 2? |
| Dasri, Shade and the oases | 2? | 3 | 2? | 2? | 2? | 1? | 2? | 2? | 1? |
| Jabal Shiekdom | 2? | 3 | 2? | 2? | 2? | 1? | 2? | 2? | 1? |
| Reed Lake (Tabisti) | 2? | 2 | 1 | 1? | 2? | 2? | 2 | 1? | 2? |
| Dilihan and Aidol | 2? | 2 | 2? | 2? | 2? | 2 | 2? | 3? | 2? |
| Pylon and Hook | 2? | 2? | 2? | 4? | 2? | 3? | 3 | 3 | 3 |
| Guari and Qoripata | 2 | 2? | 2? | 2 | 3 | 2? | 2? | 2? | 1? |
| Oidong clans | 2 | 2 | 2 | 2? | 1? | 2? | 2? | 1? | 1? |
| Fellgangs | 1 | 1 | 2 | 2 | 1? | 1? | 2? | 2? | 2? |
| Talovolci and the Free Giants | 1? | 2? | 2 | 2 | 1? | 1? | 2 | 2? | 1? |
| Beast Riders and Girder | 1 | 1 | 1 | 2? | 1? | 1? | 1? | 1? | 1 |
| Lizardmen | 2? | 2? | 1? | 1 | 1? | 2 | 2 | 1? | 1? |
| Silkhead | 1? | 2? | 2 | 1? | 1? | 1? | 2? | 1? | 1? |
| Yeti Kingdom | 1 | 1 | 2 | 2? | 1? | 1? | 2 | 1? | 1 |
| Kimr | 1 | 1 | 1 | **0** | 1 | 1? | 1? | 1 | 1? |
| Scyvoi and nomads | 1 | 1 | 2 | 2? | 1? | 1? | 2 | 1 | 2 |
| Fleetborn (!Flit-!Bon) | 1? | 1? | 1 | 1 | 1? | 1? | 2 | 1? | 2 |
| Korona tribes | 1? | 1? | 1? | **0** | 1? | 1? | 1 | **1** | 1? |
| Outland Coyotes | 1? | 1? | 1? | **0** | 1? | 1? | 1? | 1? | 1? |
| Painted Men, Frogmen, Screamers | 1 | 1 | 1 | 0 | 1? | 0 | 1 | 1 | 1? |

| Polity | Elec. | Power | Med. | Cyber | Mine | Paper | Instr. | Chem. | Build |
|---|---|---|---|---|---|---|---|---|---|
| Yusar | **5** | 4 | 3? | 3 | 2? | 2? | 3? | 3? | 4 |
| The Seers (Order of the Needle) | **4** | 4? | 2? | 0? | 1? | 2? | 3 | 2? | 4? |
| Eternal State | **3** | 4 | 3? | 2 | 4 | 3 | 3? | 3 | 4 |
| Yuni, Geomancers and Locus | **3** | 4 | 2? | 1? | 4 | 2? | 3? | 3 | 4 |
| Order of Historians | **3**° | 4? | 3? | 1? | **4**° | 3 | 3 | 2? | 4? |
| Empire of Iziz | **2** | 4 | 2? | 1? | 3 | 3? | 3? | 3? | 4 |
| Iron Republic | **2** | 4 | 2? | 1? | 3? | 3? | 4 | 3? | 4 |
| Tungang Union | 3° | 4 | 2? | 1? | **4**° | 1? | 2? | 2? | 4 |
| Realm of Dalab | 1? | 4 | 4 | 1? | 2 | 2? | 2? | 2? | 4 |
| Vothic Kingdom (with Shim, Almua, Drum, Zey'danin) | 1 | 4 | 2? | 0? | 2 | 2? | 2? | 2 | 4 |
| Torus (Voth) | 1 | 4 | 2? | 0? | 1? | 1? | 1? | 1? | 4 |
| Xanadu Sultanate | **1** | 4 | 3 | 0? | 2 | 2 | 3? | 2? | 4 |
| Qiblai | 1? | 4? | 2? | 0? | 2? | 2 | 2? | 2? | 4? |
| Laitwal, the Glaziers | 1? | 2? | 2? | 0? | 2 | 1? | 3? | 2? | 3? |
| Theodiga | 1? | 2? | 2? | 0? | 2 | 2? | 2? | 2? | 2? |
| Talia and Keepwell | 1? | 2 | 2? | 0? | 2? | 3 | 2? | 2? | 3? |
| Jimjam | 1? | 2? | 2? | 0? | 2? | 2 | 2 | 2? | 3? |
| Free Clans of Ardent | 0 | 2 | 2 | 0? | 2 | 1? | 1? | 2 | 2 |
| Hykkousoi (Ys, Tethis, Trigon, Pontus) | 0 | 2 | 4 | 0? | 2 | 1? | 1? | 2 | 2 |
| Kautoa and Valapo | 0? | 2? | 1? | 0? | 1 | 1? | 1? | 1? | 1? |
| Port Mira and Marr | 1? | 2? | 2? | 0? | 1? | 2? | 2? | 2? | 2? |
| Zeijani | 0? | 1? | 2 | 0? | 2 | 1? | 1? | 1? | 1? |
| Shumari | 0? | 2 | 1? | 0? | 2? | 1? | 1? | 2? | 2? |
| Dasri, Shade and the oases | 0 | 1? | 1? | 0? | 1 | 1? | 1? | 1? | 2? |
| Jabal Shiekdom | 0 | 1? | 1? | 0? | 1 | 1? | 1? | 1? | 2? |
| Reed Lake (Tabisti) | 0 | 2? | 1? | 0? | 1? | 2? | 1? | 2 | 1 |
| Dilihan and Aidol | 1? | 2? | 2? | 0? | 2? | 2? | 2? | 2? | 3? |
| Pylon and Hook | 2? | 4? | 2? | 1? | 2? | 3? | 3 | 3? | 4? |
| Guari and Qoripata | 0? | 2? | 1? | 0? | 2? | 1? | 1? | 2? | 2? |
| Oidong clans | 0? | 2? | 2? | 0? | 1? | 2 | 1? | 1? | 2? |
| Fellgangs | 0? | 1? | 1? | 0? | 1 | 0? | 0? | 1? | 1? |
| Talovolci and the Free Giants | **0** | 2 | 1? | 0? | 1? | 0? | 0? | 2 | 1? |
| Beast Riders and Girder | 0 | 1 | 1? | 0? | 1? | 0? | 0? | 1? | 1? |
| Lizardmen | **0** | 2? | 1? | 0? | 1 | 1? | 1? | 1? | 1? |
| Silkhead | 0? | 1? | 1? | 0? | 1? | 1? | 1? | 1? | 1? |
| Yeti Kingdom | **0** | 1? | 1? | 0? | 1? | 0? | 0? | 1? | 1? |
| Kimr | **0** | 1? | 1? | 0? | 1 | 0? | 1? | 1? | 1? |
| Scyvoi and nomads | **0** | 1? | 1? | 0? | 1? | 0? | 0? | 1? | 1? |
| Fleetborn (!Flit-!Bon) | 0? | 1? | 1? | 0? | 1 | 0? | 1? | 1? | 1? |
| Korona tribes | **0** | 1? | 1? | 0? | 1? | 0? | 0? | 1? | 1? |
| Outland Coyotes | **0** | 1? | 1? | 0? | 1? | 0? | 0? | 1? | 1? |
| Painted Men, Frogmen, Screamers | **0** | 1? | 1? | 0? | 1? | 0? | 0? | 1? | 1? |

### Cultural techs, skilled trades and ids

| Polity | Cultural and regional techs | Skilled trades (proposed share of masters) | Id in `ksim_world_polities.gd` |
|---|---|---|---|
| Yusar | Implant works | electronics .25 | **none** |
| The Seers (Order of the Needle) | Seer atelier | electronics .20; crafting (instruments) .15 | **none** |
| Eternal State | Deep drilling, Rare-earth separation, Champagne, Sake, Eternian lacquerware, Porcelain | ceramics .20; cooking (wine) .15 | **none** |
| Yuni, Geomancers and Locus | Deep drilling, Rare-earth separation, Siphon machine wax | mining (oil) .20 | `yuni_geomancers` |
| Order of Historians | Deep drilling, Rare-earth separation, Open schematics | crafting (books) .20 | `order_history_monks` |
| Empire of Iziz | Izani mech works | smithing .12; electronics (mechs) .12 | `iziz_republic` |
| Iron Republic | Republican gun works, Rocketeers' works | smithing (guns) .15; crafting (clocks) .15 | **none** |
| Tungang Union | Rare-earth separation, Rift Line windings | electronics .10; mining .15 | **none** |
| Realm of Dalab | Flesh-shaping, Tequila, Hashish | cooking (medicine) .20 | **none** |
| Vothic Kingdom (with Shim, Almua, Drum, Zey'danin) | Ranjrum, Murex purple | crafting (silver) .25 | **none** |
| Torus (Voth) | Ring farming | harvesting .25; cooking .20 | **none** |
| Xanadu Sultanate | Sake, Cacao fermentary, Vale lacquerware, Vale brocade | crafting (gold) .25; harvesting (tea, cacao) .12 | `xanadu_sultanate` |
| Qiblai | - | crafting (gold) .15 | `qiblai_prismarchy` |
| Laitwal, the Glaziers | Moonglass and photonic opal | crafting (glass, opal) .20 | **none** |
| Theodiga | - | - | `theodiga` |
| Talia and Keepwell | Qiviut | - | `talia_keepwell` |
| Jimjam | - | crafting (almanacs, brick) .12 | **none** |
| Free Clans of Ardent | Great bronze casting, Scotch, Clan tartan | cooking (whisky) .20; smithing (bronze) .20 | **none** |
| Hykkousoi (Ys, Tethis, Trigon, Pontus) | Grown biotech, Ranjrum, Murex purple | fishing (pearls) .25 | **none** |
| Kautoa and Valapo | - | fishing .15 | `kautoa_isles` |
| Port Mira and Marr | Ranjrum | cooking (ranjrum) .15 | **none** |
| Zeijani | Alecap beer | mining (rock-cutting) .12 | **none** |
| Shumari | Watered steel, Tequila | smithing (watered steel) .15; tailoring (kilims) .12 | **none** |
| Dasri, Shade and the oases | Mezcal | mining (salt) .15 | `dasri_shade_oases` |
| Jabal Shiekdom | Mezcal | cooking (mezcal) .15 | **none** |
| Reed Lake (Tabisti) | Sake, Abyss-lac | - | **none** |
| Dilihan and Aidol | - | - | **none** |
| Pylon and Hook | - | - | **none** |
| Guari and Qoripata | - | crafting (silver) .15 | **none** |
| Oidong clans | - | harvesting (tea) .12 | `oidong_highland_clans` |
| Fellgangs | - | - | **none** |
| Talovolci and the Free Giants | - | - | **none** |
| Beast Riders and Girder | Spider silk | herding .25 | `beast_rider_confederacy` |
| Lizardmen | - | - | `lizardmen_depths` |
| Silkhead | Qiviut, Spider silk | tailoring (silk) .15 | **none** |
| Yeti Kingdom | Qiviut | herding (qiviut) .15 | **none** |
| Kimr | Melon beer | - | **none** |
| Scyvoi and nomads | - | herding .15 | **none** |
| Fleetborn (!Flit-!Bon) | Paktong smelting | fishing (diving) .25; smithing (paktong) .15 | **none** |
| Korona tribes | - | - | **none** |
| Outland Coyotes | - | - | `coyote_men` |
| Painted Men, Frogmen, Screamers | - | - | `painted_men_bands` |

**Kept techs:** Yusar (`vehicles_3`); The Seers (`electronics_1`, `electronics_3`, `power_3`); Order of Historians (`electronics_3`, `extraction_4`, `power_3`); Tungang Union (`electronics_3`, `extraction_4`, `power_3`); Realm of Dalab (`power_3`); Vothic Kingdom (`power_3`); Torus (`agriculture_3`, `power_3`).

**Below metal 1 (the owner, 12-17).** Most Korona tribes, the Kimr and the Outland Coyotes are at metal 0, as the Painted Men are. They
trade for the metal they have. They can reforge scrap at a hearth (`tools_reforged`), at twice the scrap and three times the work of a forge.
The two figures are my estimates.

**Mechs and robots (the owner, 12-17).** Iziz refits mechs and can build new ones, but only with critical salvaged parts (`mech_new`). In
practice it recycles broken mechs into working ones (`mech_rebuild`), and loses some each time. Refurbished robots are holdings, not techs:
the Eternians have some, the Rangers in Yuni have reprogrammed a couple of Stalkers, and single mechs and robots survive elsewhere as
curiosities. No recipe makes them.

Electronics above its neighbours is the clearest lore gap. The **Tungangs** run an electric railway, recharge power cells and keep a
geothermal plant, yet decision 10 does not rank them. I put them at 3, kept (question 13).

## 3. Recipes

### 3.1 The record

One batch, the same everywhere. This is `KTownWork.recipe` from step 7a, plus five fields it does not have yet (marked `+`).

| Field | Meaning |
|---|---|
| `id` | stable id, `cloth` |
| `in`, `out` | kg a batch. `a\|b` means either will do `+` |
| `min` | **worker-minutes** a batch, by an average worker with common tools, by hand, in good light |
| `hold_h` `+` | hours the batch then waits (dough, vat, kiln). It takes no hands, but it fills a vessel |
| `trade` | the work skill it uses |
| `tech`, `culture_tech`, `region` | the gate |
| `equipment`, `tier` | the station kind, and its least tier |
| `lit`, `fine` `+`, `outdoor` `+` | light needed: general or fine work, and whether it is done outdoors |
| `machine` `+` | the share of the work a machine can do, 0 to 1 |

**Time is per worker, not per crew.** Some towns state a rate for a full crew and others for one worker, so adding posts changes output
per head in Esper but not in Skywatch. Here posts only limit how many can work at once.

### 3.2 What changes the speed

`kg an hour = out / hours x hands x skill x tool x station x power x light x mods`

| Factor | Proposed | Source |
|---|---|---|
| Skill | `.6 + .8 x level / 100`, so 50 is 1 | Skywatch's curve; the player's differs (question 4) |
| Tool in hand | crude .85, common 1, fine 1.1 | proposed |
| Station | 1; a better station for the same recipe states its own, such as a spinning wheel at 3 | proposed |
| Power | `1 / ((1 - machine) + machine / gain)`; gain: hand 1, beast 3, wind 5, water 8, steam 12, petrol 12, electric 15 | proposed |
| Light | unlit room or night outdoors .7; fine work .4; night vision is exempt | decision 12; the figures are proposed |
| Body mods | by act: gills 2 for pearl diving | decision 13; the figure is proposed |

**Why `machine`.** One flat bonus for power would speed a goldsmith as much as a miller. With it, the same waterwheel makes flour 6 times
faster, guns 2.6 times and goldwork 1.1 times, and decision 11 holds without a special case.

What that gives, at average skill:

| Good | Kg an hour, by station and power |
|---|---|
| Flour | hand quern by hand: **2.5**; geared grain mill by wind: **10.4**; geared grain mill by water: **14.8**; geared grain mill by electric: **22.1** |
| Yarn | hand spinning by hand: **0.0833**; spinning wheel by hand: **0.25**; power loom and spinning frame by water: **0.784**; power loom and spinning frame by electric: **1.04** |
| Cloth, from yarn | loom (ground, upright, treadle) by hand: **0.167**; power loom and spinning frame by water: **0.86**; power loom and spinning frame by petrol: **0.93** |
| Boards | pit saw by hand: **16.7**; sawmill by water: **94.1**; sawmill by petrol: **114** |
| Tools | forge and anvil by hand: **0.167**; water trip-hammer by water: **0.33**; lathe, mill and drill press by petrol: **0.426** |
| Grain | field, bed or terrace by hand: **1**; plough and team by beast: **2.14**; tractor and threshing machine by petrol: **7.5** |
| Guns | gunsmith's bench by hand: **0.05** |
| Guns, rifled | gun works (boring, rifling, proofing) by water: **0.161** |
| Goldwork | silver and goldsmith's bench by hand: **0.0025** |

So a Republic gun works makes a rifle over 3 times faster than an Izani smith makes a musket, from tech and power alone. The Korona tribes,
at arms level 1, cannot make either.

### 3.3 The first table

**Basis** says where the figures come from: *town* (within what the Godot towns run), *tune* (a regional tune), *model* (the trade model),
*lore*, or *estimate*. **An estimate is my own general knowledge of hand craft. It has no source in the repo and has not been checked
against one.** Fields list no input: their mass comes from soil, air and rain, and yield should follow the land. Containers (bottles,
casks, jars) are not ingredients; they are `CARGO.md` containers and come back empty.

#### Fields, herds and woods

| Recipe | Out, kg | In, kg | Work, h | Wait, h | kg an hour | Station | Tech | Light | Machine share | Basis: inputs / time | Note |
|---|---|---|---|---|---|---|---|---|---|---|---|
| grain field | grain 1 | - | 1 | - | 1 | Field, bed or terrace | `agriculture_1` | outdoor | 0.8 | - / tune | all the season's work on the crop, by hoe; a plough team makes it 2.1 kg an hour |
| rice field | rice 1 | - | 0.8 | - | 1.25 | Field, bed or terrace | `agriculture_1` | outdoor | 0.7 | - / town |  |
| taro field | taro 1 | - | 0.4 | - | 2.5 | Field, bed or terrace | `agriculture_1` | outdoor | 0.4 | - / town |  |
| potato field | snowpotato 1 | - | 0.35 | - | 2.86 | Field, bed or terrace | `agriculture_1` | outdoor | 0.7 | - / town | any root crop |
| orchard | fruit 1 | - | 0.45 | - | 2.22 | Field, bed or terrace | `agriculture_1` | outdoor | 0.1 | - / town |  |
| grape field | grapes 1 | - | 0.35 | - | 2.86 | Field, bed or terrace | `agriculture_1` | outdoor | 0.3 | - / estimate |  |
| cotton field | cotton 1 | - | 3 | - | 0.333 | Field, bed or terrace | `agriculture_1` | outdoor | 0.6 | - / estimate | ginned |
| hemp field | hemp 1 | - | 1 | - | 1 | Field, bed or terrace | `agriculture_1` | outdoor | 0.5 | - / estimate | retted fibre |
| cane field | sugarcane 1 | - | 0.04 | - | 25 | Field, bed or terrace | `agriculture_1` | outdoor | 0.5 | - / estimate |  |
| agave field | agave 1 | - | 0.06 | - | 16.7 | Field, bed or terrace | `agriculture_1` | outdoor | 0.1 | - / estimate |  |
| tea field | tea-leaf 1 | - | 0.3 | - | 3.33 | Field, bed or terrace | `agriculture_1` | outdoor | 0.1 | - / estimate | fresh leaf |
| cacao field | cacao-pods 1 | - | 0.15 | - | 6.67 | Field, bed or terrace | `agriculture_1` | outdoor | 0.1 | - / estimate |  |
| tobacco field | tobacco 1 | - | 1.2 | - | 0.833 | Field, bed or terrace | `agriculture_1` | outdoor | 0.3 | - / estimate | cured leaf |
| oilseed field | oilseed 1 | - | 0.7 | - | 1.43 | Field, bed or terrace | `agriculture_1` | outdoor | 0.7 | - / estimate |  |
| saffron field | saffron 1 | - | 400 | - | 0.0025 | Field, bed or terrace | `agriculture_1` | outdoor | 0 | - / tune | the tunes say 80 to 500 h a kg |
| coffee field | coffee 1 | - | 2 | - | 0.5 | Field, bed or terrace | `agriculture_1` | outdoor | 0.1 | - / estimate | dried bean |
| spice field | isle-spice 1 | - | 3 | - | 0.333 | Field, bed or terrace | `agriculture_1` | outdoor | 0.1 | - / estimate | likewise the highland and tropical spices |
| dye field | dye-tropical 1 | - | 6 | - | 0.167 | Field, bed or terrace | `agriculture_1` | outdoor | 0.2 | - / estimate | likewise the temperate dyes |
| incense tap | incense 1 | - | 12 | - | 0.0833 | Field, bed or terrace | `agriculture_1` | outdoor | 0 | - / estimate |  |
| herbs | herbs 1 | - | 1 | - | 1 | Field, bed or terrace | `agriculture_1` | outdoor | 0 | - / estimate |  |
| tanbark | tanbark 1 | - | 0.3 | - | 3.33 | Field, bed or terrace | `wood_1` | outdoor | 0 | - / estimate |  |
| poppy field | latex 1 | - | 12 | - | 0.0833 | Field, bed or terrace | `agriculture_1` | outdoor | 0 | - / estimate | poppy latex, lanced by hand |
| fungus bed | fungal 1 | - | 0.7 | - | 1.43 | Fungus bed | `agriculture_1` | room | 0.2 | - / town | grows in the dark, worked by lamp |
| fodder field | fodder 1 | - | 0.05 | - | 20 | Field, bed or terrace | `agriculture_1` | outdoor | 0.8 | - / tune |  |
| hives | honey 1, beeswax 0.08 | - | 1 | - | 1 | Hives | `agriculture_1` | outdoor | 0 | - / town |  |
| livestock | livestock 1 | fodder 20, water 40 | 1 | - | 1 | Byre, pen and trough | `agriculture_1` | outdoor | 0.2 | estimate / estimate | live weight |
| milk | milk 1 | fodder 1.5, water 4 | 0.3 | - | 3.33 | Byre, pen and trough | `agriculture_1` | room | 0.4 | estimate / estimate |  |
| wool | wool 1 | fodder 30, water 60 | 2.5 | - | 0.4 | Byre, pen and trough | `agriculture_1` | outdoor | 0.2 | town / town | Esper's figure |
| mounts | mounts 1 | fodder 6000, water 20000 | 2500 | - | 0.0004 | Byre, pen and trough | `vehicles_1` | outdoor | 0.1 | estimate / tune | the unit is a head |
| eggs | eggs 1 | grain 3, water 5 | 0.5 | - | 2 | Byre, pen and trough | `agriculture_1` | room | 0.2 | estimate / estimate |  |
| timber | timber 1 | - | 0.1 | - | 10 | Field, bed or terrace | `wood_1` | outdoor | 0.5 | - / estimate | felled, limbed and hauled out |
| fuelwood | fuelwood 1 | - | 0.06 | - | 16.7 | Field, bed or terrace | `wood_1` | outdoor | 0.5 | - / estimate |  |
| lacquersap | lacquersap 1 | - | 200 | - | 0.005 | Field, bed or terrace | `lacquerware_vale` or `lacquerware_eternian` | outdoor | 0 | - / tune | tapped from the region's own tree |

#### Mines, pans and water

| Recipe | Out, kg | In, kg | Work, h | Wait, h | kg an hour | Station | Tech | Light | Machine share | Basis: inputs / time | Note |
|---|---|---|---|---|---|---|---|---|---|---|---|
| fish | fish 1 | - | 0.5 | - | 2 | Boat, net and landing | `extraction_1` | outdoor | 0.2 | - / town |  |
| pearls | pearls 1 | - | 400 | - | 0.0025 | Dive stage | `extraction_1` | outdoor | 0 | - / estimate | the act gills speed |
| salt | salt 1 | brine 12 | 0.4 | 72 | 2.5 | Salt pan | `extraction_1` | outdoor | 0.4 | estimate / town | sun-dried; boiling adds fuelwood |
| clay | clay 1 | - | 0.05 | - | 20 | Quarry block | `extraction_1` | outdoor | 0.6 | - / estimate |  |
| silica sand | silica-sand 1 | - | 0.03 | - | 33.3 | Quarry block | `extraction_1` | outdoor | 0.6 | - / estimate |  |
| marble | marble 1 | - | 0.15 | - | 6.67 | Quarry block | `extraction_1` | outdoor | 0.4 | - / estimate | any cut stone; limestone too |
| coal | coal 1 | - | 0.05 | - | 20 | Mine face and hoist | `extraction_1` | fine | 0.6 | - / estimate |  |
| peat | peat 1 | - | 0.05 | - | 20 | Quarry block | `extraction_1` | outdoor | 0.3 | - / estimate |  |
| iron ore | iron-ore 1 | - | 0.15 | - | 6.67 | Mine face and hoist | `extraction_1` | fine | 0.5 | - / estimate | x the node's grade |
| copper ore | copper-ore 1 | - | 0.15 | - | 6.67 | Mine face and hoist | `extraction_1` | fine | 0.5 | - / estimate | likewise tin, zinc, nickel and silver ore |
| sulfur | sulfur 1 | - | 0.5 | - | 2 | Quarry block | `extraction_1` | outdoor | 0.2 | - / tune |  |
| salvage | scrap 1 | - | 1 | - | 1 | Mine face and hoist | `extraction_1` | fine | 0.1 | - / estimate | Loj Twenny, Girder; Ancient parts are finds, not a rate |
| oil shallow | oil 1 | - | 0.05 | - | 20 | Shallow pumpjack | `extraction_3` | outdoor | 0.9 | - / estimate | seeps and shallow wells only |
| oil deep | oil 1 | - | 0.01 | - | 100 | Deep drill | `deep_drilling` | outdoor | 0.9 | - / estimate |  |
| rare earth | rare-earth 1 | rare-earth-ore 40, sulfuric-acid 3, fuelwood 4 | 6 | 48 | 0.167 | Rare-earth still | `rare_earth_separation` | room | 0.5 | estimate / estimate |  |

#### Food and drink

| Recipe | Out, kg | In, kg | Work, h | Wait, h | kg an hour | Station | Tech | Light | Machine share | Basis: inputs / time | Note |
|---|---|---|---|---|---|---|---|---|---|---|---|
| flour | flour 1 | grain/rice 1.1 | 0.4 | - | 2.5 | Hand quern | `food_1` | room | 0.95 | estimate / estimate | the same record at the geared mill |
| flatbread | bread 1.3 | flour 1, water 0.6, salt 0.015, fuelwood 0.4 | 0.25 | - | 5.2 | Kitchen hearth | `food_1` | room | 0.1 | town / town | hearth or tandoor |
| bread | bread 1.4 | flour 1, water 0.7, salt 0.015, fuelwood 0.4 | 0.2 | 3 | 7 | Bread oven | `food_2` | room | 0.3 | town / town | 7 kg an hour a baker |
| tsampa | tsampa 1 | grain 1.1, salt 0.01, fuelwood 0.2 | 0.15 | - | 6.67 | Kitchen hearth | `food_1` | room | 0.5 | town / estimate |  |
| butcher | meat 50, hides 7, tallow 4, bone 12 | livestock 100 | 2 | - | 25 | Butcher's block | `food_1` | room | 0.2 | estimate / estimate | one beast; the rest is waste |
| salted fish | salted-fish 1 | fish 2, salt 0.3 | 0.15 | 120 | 6.67 | Smoke and drying rack | `food_1` | room | 0 | estimate / estimate |  |
| dried fruit | dried-fruit 1 | fruit 5 | 0.3 | 96 | 3.33 | Drying rack | `food_1` | outdoor | 0 | estimate / estimate |  |
| cheese | cheese 1 | milk 10, salt 0.03 | 0.5 | 720 | 2 | Churn and cheese press | `food_2` | room | 0.2 | estimate / estimate | hard cheese |
| butter | butter 1 | milk 20 | 0.8 | 12 | 1.25 | Churn and cheese press | `food_2` | room | 0.6 | estimate / estimate | leaves buttermilk |
| cookingoil | cookingoil 1 | oilseed 3 | 0.4 | - | 2.5 | Oil or cider press | `food_2` | room | 0.7 | estimate / estimate |  |
| sugar | sugar 1 | sugarcane 10, fuelwood 1 | 0.5 | 24 | 2 | Sugar boiling train | `food_3` | room | 0.5 | estimate / estimate | the cane mill crushes, the train boils |
| chai | chai 1 | tea 0.015, milk 0.2, water 0.85, spice-highland 0.003, fuelwood 0.1 | 0.05 | - | 20 | Tea and spice counter | `food_1` | room | 0 | estimate / estimate | a served drink |
| tea | tea 1 | tea-leaf 4.5, fuelwood 1.5 | 1.5 | 20 | 0.667 | Tea withering, rolling and firing | `food_2` | room | 0.5 | estimate / town | with the picking, .35 kg an hour |
| cacao | cacao 1 | cacao-pods 12 | 1.2 | 144 | 0.833 | Cacao press | `cacao_house` | room | 0.1 | estimate / town | fermented and dried beans |
| cacaocake | cacaocake 1 | cacao 1.25, fuelwood 0.2 | 1 | 12 | 1 | Cacao press | `cacao_house` | room | 0.6 | tune / estimate |  |
| malt | malt 1 | grain 1.25, fuelwood 0.3 | 0.1 | 168 | 10 | Malting floor | `food_2` | room | 0.2 | estimate / estimate |  |
| beer | beer 10 | malt 2, water 12, fuelwood 1.5 | 0.5 | 168 | 20 | Mash tun and copper | `food_2` | room | 0.4 | estimate / estimate |  |
| wine | wine 1 | grapes 1.5 | 0.06 | 720 | 16.7 | Oil or cider press | `food_2` | room | 0.4 | estimate / estimate | where the grape is native |
| whiskey | whiskey 1 | malt/grain 1.4, water 4, fuelwood 1.5 | 0.5 | 720 | 2 | Pot still | `food_3` | room | 0.3 | estimate / estimate |  |
| rum | rum 1 | sugar 1.2, water 3, fuelwood 1 | 0.4 | 720 | 2.5 | Pot still | `food_3` | room | 0.3 | model / estimate |  |
| arrack | arrack 1 | rice/fruit/dates 2, water 3, fuelwood 1.2 | 0.5 | 240 | 2 | Pot still | `food_3` | room | 0.3 | estimate / estimate | plain spirit |
| scotch | scotch 1 | malt 1.3, peat 0.6, water 4 | 0.5 | 2160 | 2 | Pot still | `scotch` | room | 0.3 | tune / estimate | ages in casks |
| mezcal | mezcal 1 | agave 8, fuelwood 3 | 0.8 | 120 | 1.25 | Pot still | `mezcal` | room | 0.3 | estimate / estimate |  |
| tequila | tequila 1 | agave 7, fuelwood 2 | 0.8 | 240 | 1.25 | Pot still | `tequila` | room | 0.4 | estimate / estimate |  |
| ranjrum | ranjrum 1 | sugar 1.35, ranj 0.45, water 3, fuelwood 1 | 0.6 | 720 | 1.67 | Pot still | `ranjrum` | room | 0.3 | model / estimate |  |
| champagne | champagne 1 | grapes 1.4, sugar 0.03 | 0.3 | 2160 | 3.33 | Riddling rack and corking bench | `champagne` | room | 0.2 | estimate / estimate |  |
| sake | sake 1 | rice 0.5, water 0.9, fuelwood 0.3 | 0.15 | 600 | 6.67 | Fermenting vat | `sake` | room | 0.2 | estimate / estimate |  |
| alecap | alecap 1 | alecap-mushroom 0.6, water 1 | 0.1 | 168 | 10 | Fermenting vat | `alecap_beer` | room | 0.1 | estimate / estimate |  |
| melinbru | melinbru 1 | fruit 1.6 | 0.1 | 168 | 10 | Fermenting vat | `melinbru` | room | 0.3 | estimate / estimate | melon |

#### Textiles and leather

| Recipe | Out, kg | In, kg | Work, h | Wait, h | kg an hour | Station | Tech | Light | Machine share | Basis: inputs / time | Note |
|---|---|---|---|---|---|---|---|---|---|---|---|
| yarn | yarn 1 | wool/cotton/qiviut/hemp 1.4 | 12 | - | 0.0833 | Hand spinning | `textiles_1` | fine | 0.9 | estimate / estimate | a wheel is 3 times a spindle |
| qiviut | qiviut 1 | - | 12 | - | 0.0833 | Qiviut comb stand | `qiviut` | room | 0 | - / estimate | the Yeti, Spider Lake (Silkhead) and Tiguantin (Talia) |
| cocoons | cocoons 1 | mulberry-leaf 18 | 1.2 | - | 0.833 | Silkworm trays | `textiles_3` | room | 0 | estimate / estimate |  |
| silk | silk 1 | cocoons 8, fuelwood 4 | 8 | - | 0.125 | Silk reel | `textiles_3` | fine | 0.6 | estimate / tune | 20 h a kg with the rearing |
| spider silk | spider-silk 1 | - | 30 | - | 0.0333 | Silk reel | `spider_silk` | fine | 0.3 | - / estimate |  |
| cloth | cloth 1 | yarn 1.05 | 6 | - | 0.167 | Loom (ground, upright, treadle) | `textiles_1` | fine | 0.7 | estimate / estimate | 18.6 h a kg from wool by spindle, 10.2 by wheel |
| silk cloth | silk-cloth 1 | silk/spider-silk 1.05 | 25 | - | 0.04 | Loom (ground, upright, treadle) | `textiles_1` | fine | 0.5 | town / estimate |  |
| brocade | brocade 1 | silk 1.1, gold 0.002 | 80 | - | 0.0125 | Drawloom | `brocade` | fine | 0.2 | tune / tune |  |
| tartan | plaid 1 | yarn 1.05, dye-temperate 0.05 | 8 | - | 0.125 | Loom (ground, upright, treadle) | `tartan` | fine | 0.4 | estimate / estimate |  |
| dyed cloth | dyed-cloth 1 | cloth 1, dye-tropical/dye-temperate 0.05, water 20, fuelwood 1 | 0.5 | 24 | 2 | Dye vat | `textiles_2` | fine | 0.4 | estimate / estimate |  |
| murex cloth | murex-cloth 1 | silk-cloth/cloth 1, murex-purple 0.005, fuelwood 1 | 1 | 72 | 1 | Dye vat | `murex_purple` | fine | 0 | estimate / estimate |  |
| felt | felt 1 | wool 1.2, water 4 | 3 | - | 0.333 | Felting press | `textiles_2` | room | 0.6 | tune / estimate |  |
| clothes | clothes 1 | cloth/dyed-cloth 1.1 | 6 | - | 0.167 | Tailor's bench | `textiles_2` | fine | 0.6 | model / estimate |  |
| leather | leather 1 | hides 1.25, tanbark 0.5, water 2.5 | 3.6 | 720 | 0.278 | Fleshing beam and tan vats | `textiles_1` | room | 0.3 | town / town | Esper and the Isles agree |
| footwear | footwear 1 | leather 1.3, cordage 0.02 | 5 | - | 0.2 | Cobbler's bench | `textiles_2` | fine | 0.4 | estimate / estimate |  |
| tack | tack 1 | leather 1.2, iron 0.08, cordage 0.03 | 6 | - | 0.167 | Cobbler's bench | `textiles_2` | fine | 0.3 | town / estimate | harness and saddles; a saddler's bench is the same piece |
| cordage | cordage 1 | hemp 1.1 | 2 | - | 0.5 | Ropewalk | `textiles_1` | room | 0.6 | estimate / estimate |  |

#### Metal, arms and vehicles

| Recipe | Out, kg | In, kg | Work, h | Wait, h | kg an hour | Station | Tech | Light | Machine share | Basis: inputs / time | Note |
|---|---|---|---|---|---|---|---|---|---|---|---|
| charcoal | charcoal 1 | fuelwood 5 | 0.25 | 96 | 4 | Charcoal clamp or coke oven | `chemistry_1` | outdoor | 0.1 | estimate / town |  |
| coke | coke 1 | coal 1.5 | 0.1 | 48 | 10 | Charcoal clamp or coke oven | `metal_3` | outdoor | 0.4 | estimate / estimate |  |
| iron ore bloom | iron 1 | iron-ore 3, charcoal 3 | 2 | 8 | 0.5 | Bloomery | `metal_2` | room | 0.5 | estimate / estimate |  |
| iron scrap | iron 1 | scrap 1.15, charcoal 1 | 1 | - | 1 | Bloomery | `metal_2` | room | 0.5 | tune / tune |  |
| iron blast | iron 1 | iron-ore 2, coke/charcoal 1.2, marble 0.4 | 0.15 | - | 6.67 | Blast furnace and steel hearth | `metal_3` | room | 0.7 | estimate / estimate |  |
| steel | steel 1 | iron 1.1, charcoal/coke 0.9 | 1.8 | 6 | 0.556 | Blast furnace and steel hearth | `metal_3` | room | 0.5 | tune / tune |  |
| watered steel | steel 1 | iron 1.15, charcoal 1.2, nickel 0.04 | 2.5 | 12 | 0.4 | Crucible furnace and casting | `watered_steel` | room | 0.2 | tune / estimate | the same good, higher quality |
| copper | copper 1 | copper-ore 12, charcoal 3 | 2 | 8 | 0.5 | Crucible furnace and casting | `metal_1` | room | 0.4 | estimate / estimate | likewise tin, zinc, nickel |
| bronze | bronze 1 | copper 0.9, tin 0.12, charcoal 0.4 | 0.5 | - | 2 | Crucible furnace and casting | `metal_1` | room | 0.3 | tune / estimate |  |
| brass | brass 1 | copper 0.7, zinc 0.33, charcoal 0.3 | 0.5 | - | 2 | Crucible furnace and casting | `metal_1` | room | 0.3 | tune / estimate |  |
| paktong | paktong 1 | copper 0.55, nickel 0.2, zinc 0.28, charcoal 1 | 1 | - | 1 | Paktong hearth | `paktong_smelting` | room | 0.3 | estimate / estimate |  |
| tools | tools 1 | iron/steel/bronze 1.2, timber 0.15, charcoal 1 | 6 | - | 0.167 | Forge and anvil | `metal_1` | fine | 0.45 | tune / estimate | bronze from level 1, iron from 2, steel from 3 |
| tools reforged | tools 1 | scrap 2, charcoal 2 | 18 | - | 0.0556 | Hearth and stone anvil (scrap reforging) | `chemistry_1` | room | 0 | lore / estimate | the owner, 12-17: open below metal 1, at twice the scrap and three times the work; likewise spear and arrow heads |
| weapons | weapons 1 | steel/iron/bronze 1.3, timber 0.1, charcoal 1 | 20 | - | 0.05 | Forge and anvil | `arms_1` | fine | 0.4 | tune / estimate |  |
| bows | weapons 1 | timber 2, cordage 0.05 | 12 | - | 0.0833 | Bowyer and fletcher | `arms_1` | fine | 0.1 | estimate / estimate |  |
| armor | armor 1 | steel/iron/bronze 1.2, leather 0.1, charcoal 0.8 | 20 | - | 0.05 | Armourer's bench | `arms_2` | fine | 0.4 | tune / estimate |  |
| great bronze | cannon 100 | bronze 108, charcoal 60 | 160 | 48 | 0.625 | Great bronze casting pit | `great_bronze` | room | 0.3 | estimate / estimate | bells by the same record |
| cannon | cannon 100 | bronze/iron 110, charcoal 80 | 220 | 48 | 0.455 | Crucible furnace and casting | `arms_3` | room | 0.3 | estimate / estimate |  |
| gunpowder | gunpowder 1 | saltpeter 0.76, charcoal 0.15, sulfur 0.11 | 1 | 24 | 1 | Powder stamp and corning house | `arms_3` | room | 0.8 | tune / estimate | no flame in the room: daylight only |
| musket | firearms 1 | iron 1.3, timber 0.3, charcoal 1.2 | 20 | - | 0.05 | Gunsmith's bench | `arms_3` | fine | 0.4 | estimate / estimate |  |
| rifle | firearms 1 | steel 1.3, timber 0.3, charcoal 1 | 24 | - | 0.0417 | Gun works (boring, rifling, proofing) | `arms_4` and `gun_works` | fine | 0.7 | estimate / estimate | the same good, higher quality |
| ammunition | ammunition 1 | gunpowder 0.2, lead 0.75, paper 0.05, copper 0.05 | 2 | - | 0.5 | Gunsmith's bench | `arms_3` | room | 0.8 | estimate / estimate | there is no lead good today |
| rockets | rockets 1 | gunpowder 0.45, iron 0.5, paper 0.05, timber 0.1 | 3 | - | 0.333 | Rocket bench | `rocket_works` | room | 0.4 | model / estimate |  |
| crawler | crawler 100 | steel 85, timber 10, copper 5, rubber 10 | 260 | - | 0.385 | Garage bay and engine stand | `vehicles_3` | room | 0.4 | estimate / estimate |  |

#### Jewellery, ceramics and glass

| Recipe | Out, kg | In, kg | Work, h | Wait, h | kg an hour | Station | Tech | Light | Machine share | Basis: inputs / time | Note |
|---|---|---|---|---|---|---|---|---|---|---|---|
| goldwork | goldwork 1 | gold 1.02, charcoal 1 | 400 | - | 0.0025 | Silver and goldsmith's bench | `jewellery_2` | fine | 0.1 | estimate / estimate | a 100 g piece is 40 h |
| silverwork | silverwork 1 | silver 1.03, charcoal 1 | 200 | - | 0.005 | Silver and goldsmith's bench | `jewellery_2` | fine | 0.1 | estimate / estimate |  |
| gold refine | gold 1 | goldore 30, charcoal 5 | 20 | 12 | 0.05 | Parting still and assay furnace | `jewellery_3` | room | 0.3 | tune / tune | goldore as a washed concentrate |
| silver refine | silver 1 | silver-ore 30, charcoal 6 | 8 | 12 | 0.125 | Parting still and assay furnace | `jewellery_3` | room | 0.3 | estimate / estimate |  |
| coin | coin 1 | gold/silver/copper 1.01, charcoal 0.2 | 1 | - | 1 | Mint | `jewellery_3` | fine | 0.7 | estimate / estimate | kg of coin, not qud |
| gems | gems 1 | rough-gems 2.5 | 300 | - | 0.00333 | Lapidary wheel | `jewellery_3` | fine | 0.4 | estimate / estimate |  |
| pottery | pottery 1 | clay 1.3, water 0.3, fuelwood 1 | 1.35 | 48 | 0.741 | Potter's wheel | `ceramics_1` | room | 0.3 | town / town | fired in the kiln |
| brick | brick 1 | clay 1.25, water 0.2, fuelwood 0.25 | 0.05 | 168 | 20 | Brick mould and kiln | `ceramics_1` | outdoor | 0.6 | estimate / estimate |  |
| fine ceramics | fine-ceramics 1 | clay 1.4, fuelwood 1.5 | 3 | 72 | 0.333 | Pottery kiln | `ceramics_3` | fine | 0.3 | model / estimate |  |
| porcelain | porcelain 1 | clay 1.5, charcoal/coke 2 | 6 | 72 | 0.167 | Porcelain kiln | `porcelain` | fine | 0.2 | estimate / estimate |  |
| firebrick | fireclay 1 | clay 1.3, fuelwood 0.6 | 0.1 | 96 | 10 | Pottery kiln | `ceramics_3` | room | 0.5 | estimate / estimate | fired lining |
| glass | glass 1 | silica-sand 0.75, alkali 0.35, charcoal/coke 1.5 | 1.5 | 12 | 0.667 | Glassblowing furnace | `ceramics_2` | room | 0.2 | tune / estimate |  |
| panes | window-glass 1 | glass 1.25, charcoal 0.5 | 0.8 | 12 | 1.25 | Crown or sheet glass works | `ceramics_3` | room | 0.3 | estimate / estimate |  |
| moonglass | moonglass 1 | opal 0.2, glass 1, charcoal 1 | 40 | 24 | 0.025 | Moonglass kiln and gangsaw | `moonglass` | fine | 0.3 | estimate / estimate |  |
| lime | lime 1 | marble 1.8, fuelwood 0.8 | 0.1 | 72 | 10 | Lime kiln | `chemistry_1` | outdoor | 0.2 | estimate / estimate |  |

#### Wood, lacquer, paper and instruments

| Recipe | Out, kg | In, kg | Work, h | Wait, h | kg an hour | Station | Tech | Light | Machine share | Basis: inputs / time | Note |
|---|---|---|---|---|---|---|---|---|---|---|---|
| cigars | cigars 1 | tobacco 1.15 | 3 | - | 0.333 | Joiner's bench | `wood_2` | fine | 0.3 | model / estimate |  |
| lenses | lenses 1 | glass 2 | 40 | - | 0.025 | Lens grinding bench | `instruments_3` | fine | 0.5 | estimate / estimate |  |
| boards | ship-timber 1 | timber 1.6 | 0.06 | - | 16.7 | Pit saw | `wood_2` | room | 0.9 | estimate / estimate | sawn boards of any use |
| furniture | furniture 1 | ship-timber 1.3 | 0.5 | - | 2 | Joiner's bench | `wood_2` | fine | 0.4 | estimate / estimate |  |
| casks | casks 1 | ship-timber 1.3, iron/bronze 0.1 | 0.5 | - | 2 | Cooper's bench and fire | `wood_2` | room | 0.3 | tune / estimate |  |
| cart | cart 100 | ship-timber 120, iron 12 | 150 | - | 0.667 | Wheelwright's frame | `vehicles_2` | room | 0.3 | estimate / estimate |  |
| hull | ship-hulls 100 | ship-timber 120, iron 4, cordage 3, pitch-tar 4, cloth 2 | 60 | - | 1.67 | Slipway | `wood_3` | outdoor | 0.3 | estimate / estimate |  |
| lacquer | lacquer 1 | lacquersap 1.25 | 6 | 48 | 0.167 | Lacquer bench and damp cabinet | `lacquerware_vale` or `lacquerware_eternian` | room | 0.1 | tune / tune |  |
| lacquerware | lacquerware 1 | ship-timber 1.1, lacquer 0.12 | 32 | 480 | 0.0312 | Lacquer bench and damp cabinet | `lacquerware_vale` or `lacquerware_eternian` | fine | 0 | tune / tune |  |
| paper | paper 1 | hemp/cotton/mulberry-bark 1.6, potash 0.1, water 30 | 5 | 24 | 0.2 | Paper vat and drying boards | `paper_2` | room | 0.6 | estimate / estimate |  |
| ink | ink 1 | charcoal 0.3, cookingoil 0.9 | 2 | 24 | 0.5 | Scribe's desk | `paper_1` | room | 0.3 | estimate / estimate |  |
| books print | books 1 | paper 1.05, ink 0.03, cloth/leather 0.1 | 6 | 24 | 0.167 | Block or screw press | `paper_2` | fine | 0.6 | estimate / estimate |  |
| books scribe | books 1 | paper 1.05, ink 0.03, cloth/leather 0.1 | 80 | - | 0.0125 | Scribe's desk | `paper_1` | fine | 0 | estimate / estimate |  |
| almanacs | almanacs 1 | paper 1.05, ink 0.03 | 3 | 12 | 0.333 | Block or screw press | `paper_2` | fine | 0.6 | estimate / estimate |  |
| instruments | instruments 1 | brass 0.95, lenses 0.12, steel 0.05 | 50 | - | 0.02 | Clock and instrument bench | `instruments_3` | fine | 0.3 | estimate / estimate | Skywatch's brass optics |
| lacquerware reed | lacquerware 1 | ship-timber 1.1, abyss-lac 0.12 | 32 | 480 | 0.0312 | Lacquer bench and damp cabinet | `abyss_lac` | fine | 0 | lore / tune | the owner, 12-17: Reed Lake wares, exported |

#### Chemistry

| Recipe | Out, kg | In, kg | Work, h | Wait, h | kg an hour | Station | Tech | Light | Machine share | Basis: inputs / time | Note |
|---|---|---|---|---|---|---|---|---|---|---|---|
| saltpeter | saltpeter 1 | nitre-earth 10, potash 0.3, fuelwood 3 | 2 | 72 | 0.5 | Saltpeter vat | `chemistry_2` | room | 0.1 | estimate / tune |  |
| potash | potash 1 | wood-ash 10, water 20, fuelwood 2 | 1.5 | 24 | 0.667 | Potash and alkali works | `chemistry_1` | room | 0.1 | estimate / estimate |  |
| alkali | alkali 1 | kelp 25, fuelwood 2 | 1.5 | 48 | 0.667 | Potash and alkali works | `chemistry_1` | outdoor | 0.1 | estimate / estimate | or from a soda pan |
| soap | soap 1 | tallow/cookingoil 0.8, alkali 0.2, fuelwood 0.5 | 0.5 | 72 | 2 | Soap copper | `chemistry_2` | room | 0.2 | estimate / estimate |  |
| candles | candles 1 | beeswax/tallow 1.03, cordage 0.02 | 0.5 | - | 2 | Wax works | `chemistry_2` | room | 0.4 | estimate / estimate |  |
| pitch tar | pitch-tar 1 | fuelwood 8 | 0.6 | 96 | 1.67 | Charcoal clamp or coke oven | `chemistry_1` | outdoor | 0.1 | estimate / estimate | birch tar too |
| abyss lac | abyss-lac 1 | raw-lac 1.6, fuelwood 0.5 | 1.5 | 12 | 0.667 | Lac refinery | `abyss_lac` | room | 0.2 | estimate / estimate |  |
| sulfuric acid | sulfuric-acid 2.5 | sulfur 1, saltpeter 0.1 | 1 | 24 | 2.5 | Acid works | `chemistry_3` | room | 0.5 | estimate / estimate | takes water and air |
| refine oil | kerosene 0.45, petrol 0.25, bitumen 0.2, lubricant 0.1 | oil 1.05 | 0.01 | 12 | 45 | Oil refinery | `chemistry_3` | room | 0.9 | lore / estimate | the Geomancers' cut |
| machine wax | machine-wax 1 | siphon-wax 1.2, fuelwood 0.3 | 1 | 12 | 1 | Wax works | `siphon_wax` | room | 0.3 | estimate / estimate |  |
| rubber | rubber 1 | tree-latex 3, sulfur 0.05, fuelwood 0.5 | 1.5 | 12 | 0.667 | Rubber press | `chemistry_3` | room | 0.6 | estimate / estimate |  |

#### Electronics, power and implants

| Recipe | Out, kg | In, kg | Work, h | Wait, h | kg an hour | Station | Tech | Light | Machine share | Basis: inputs / time | Note |
|---|---|---|---|---|---|---|---|---|---|---|---|
| grid power | power-kwh 3 | petrol/oil 1 | 0.02 | - | 150 | Dynamo or turbine set | `power_4` | room | 1 | tune / estimate | .333 kg a kWh; water, wind and geothermal burn nothing |
| electrics | electrics 1 | copper 0.5, glass 0.15, rubber 0.15, iron 0.25 | 6 | - | 0.167 | Wiring and lamp bench | `electronics_1` | fine | 0.4 | estimate / estimate | lamps, wire and switches |
| servomotors | servomotors 1 | copper 0.4, iron 0.5, magnets 0.15 | 10 | - | 0.1 | Coil winder | `electronics_2` | fine | 0.5 | estimate / estimate |  |
| power relays | power-relays 1 | copper 0.45, iron 0.35, glass 0.2, silver 0.05 | 14 | - | 0.0714 | Coil winder | `electronics_2` | fine | 0.4 | estimate / estimate |  |
| circuits | circuits 1 | copper 0.4, abyss-lac 0.35, glass 0.25, silver 0.05 | 25 | - | 0.04 | Circuit etching and solder bench | `electronics_3` | fine | 0.4 | estimate / estimate |  |
| cell charge | energy-cells 1 | energy-cells-spent 1, power-kwh 2 | 0.1 | 8 | 10 | Cell charging and winding bench | `electronics_3` | room | 0.9 | estimate / estimate |  |
| cell rebuild | energy-cells 1 | energy-cells-spent 1.05, copper 0.05, alkali 0.2 | 5 | 24 | 0.2 | Cell charging and winding bench | `electronics_4` | room | 0.2 | estimate / estimate |  |
| superconductors | superconductors 1 | ancient-alloys 1.2 | 30 | - | 0.0333 | Flux atelier | `flux_atelier` | fine | 0.1 | estimate / estimate | salvage reworked |
| processor cores | processor-cores 1 | microchips 0.5, circuits 0.55, gold 0.01 | 60 | - | 0.0167 | Processor-core bench | `electronics_5` | fine | 0.2 | estimate / estimate | the chips are salvage |
| implants | cybernetics 1 | processor-cores 0.15, servomotors 0.35, ancient-sensors 0.1, energy-cells 0.1, fine-ceramics/porcelain 0.4 | 120 | - | 0.00833 | Implant bench | `implant_works` | fine | 0.1 | model / estimate |  |
| mech parts | mech-parts 1 | iron 0.5, ancient-alloys 0.2, servomotors 0.25, power-relays 0.07, energy-cells 0.05, machine-wax 0.03 | 15 | - | 0.0667 | Mech bay | `mech_works` | fine | 0.4 | model / estimate |  |
| mech rebuild | mech 1 | mech-wreck 1.25, mech-parts 0.15, machine-wax 0.01 | 2 | - | 0.5 | Mech bay | `mech_works` | fine | 0.4 | lore / estimate | the owner, 12-17: broken mechs recycled into working ones, a fifth lost each time |
| mech new | mech 1 | steel 0.8, mech-parts 0.3, ancient-alloys 0.1, ancient-sensors 0.01 | 6 | - | 0.167 | Mech bay | `mech_works` | fine | 0.4 | lore / estimate | the owner, 12-17: a new mech, only with critical salvaged parts |

#### Medicine

| Recipe | Out, kg | In, kg | Work, h | Wait, h | kg an hour | Station | Tech | Light | Machine share | Basis: inputs / time | Note |
|---|---|---|---|---|---|---|---|---|---|---|---|
| hashish | hashish 1 | hemp-flower 12 | 6 | 168 | 0.167 | Drying rack | `hashish` | room | 0.2 | estimate / estimate |  |
| poultice | medicine 1 | herbs 1.2, beeswax/tallow 0.3 | 1.5 | - | 0.667 | Herb bench | `medicine_1` | room | 0.2 | estimate / estimate |  |
| tonic | medicine 1 | herbs 0.6, arrack 0.8 | 1.2 | 72 | 0.833 | Herb bench | `medicine_2` | room | 0.2 | estimate / estimate |  |
| opium | opium 1 | latex 1.25 | 2 | 72 | 0.5 | Opium press | `medicine_2` | room | 0.2 | tune / tune |  |
| refined drugs | medicine 1 | opium 0.2, reagent 0.4, arrack 0.6 | 8 | 24 | 0.125 | Drug bench (pill press, microscope) | `medicine_3` | fine | 0.3 | estimate / estimate |  |
| biogel | inferior-biogel 1 | grain 2.8, salt 0.25, sulfur 0.12 | 2 | 72 | 0.5 | Flesh-shaper's table and vat | `flesh_shaping` | room | 0.4 | model / estimate |  |
| genecraft | genecraft 1 | ancient-biogel 0.2, inferior-biogel 0.8, reagent 0.25 | 40 | 120 | 0.025 | Flesh-shaper's table and vat | `flesh_shaping` | fine | 0.1 | model / estimate |  |

### 3.4 Where the towns disagree today

Figures are from the code, restated as kg a worker-hour. No sim was run. Girder, Mav's Refuge and Pinnacle state a rate per workshop and
read no worker, so theirs cannot be compared directly. Source shorthand: `es` Esper, `is` the Isles, `er` Erewhon, `sw` Skywatch.

| Product | What the towns run today, kg a worker-hour | Inputs a kg out today | Proposed, kg an hour |
|---|---|---|---|
| Bread | Esper 8.40 (`es_sim_layer.gd:61`); Skywatch shop_food 7.68 (`sw:1685`), inns 3.0-3.72 beside chai (`1572, 1582, 1869`), chai tavern 1.92 (`1604`), Rivet & Yak 1.8 (`1615`); Isles 6.07 (`is:116`) | grain .714 / rice .769 / flour .599 + salt + charcoal / flour .73-.75 / no flour / frostoat. Fuel only in Skywatch, water only in Esper and the Isles | `bread` 7 at an oven, `flatbread` 5.2 at a hearth |
| Tools | Esper .075 and .083 (`es:63, 62`); Isles .12 (`is:120`); Erewhon .20 (`er:61`); Skywatch 1.80 and 1.65 (`sw:1687, 1888`); regional table .034, as written .0055-.333 | timber 4.0 (wood only) / iron 1.667 / nothing / bronze 1.07 + salvage .80 + charcoal 1.0 / bronze .97 + tar .29 + charcoal .91 / region: iron 1.0-1.2 + charcoal .8, or copper, bronze, salvage | `tools` 0.167 at the forge, 0.33 under a water hammer |
| Cloth | Esper .60 (`es:64`); Skywatch 3.36 and 2.52 (`sw:1684, 1688`); regional table .0146 | wool .625 / cotton .917 / qiviut .387 (all three gain mass) / region none | `cloth` 0.167 at the loom; from raw wool 0.0538 by spindle, 0.098 by wheel |
| Silk cloth | Erewhon brocade .35 (`er:63`); Girder 2.94, Mav's 3.04 kg/h a workshop; region brocade .0091 | silk 1.143 / cordage .571 / raw_silk 1.053 / silk 1.2 + gold .002 | `silk_cloth` 0.04, `brocade` 0.0125 |
| Raw silk | Erewhon .45 (`er:64`); Mav's 4.50 a workshop; region .012-.111, table .051 or .0335 by the works' name | none / glow_fungus .32 / none | `silk` 0.125 at the reel |
| Leather | Esper .28 (`es:65`); Isles .267 (`is:123`) | hides 1.25, water 2.5 in both | `leather` 0.278, the towns' batch kept, tanbark added |
| Almanacs | Skywatch alone: 1.20, 1.44, 1.60, 1.92, 2.20, and .64 beside optics; region .0347 each from paper_cloth 1 | paper .31 to .50; charcoal .31-.42 or none; lens .11; precision .30 | `almanacs` 0.333 everywhere |
| Optics | Skywatch .84, 1.56, 2.04, 2.52 (`sw:1364, 1681, 1443, 1673`) | lens .41-.48; precision .43-.46; bronze .78-.89 or none; charcoal .59-.83 or none | `instruments` 0.02 |
| Chai | Skywatch 1.7-2.2 (inns), 4.5 (chai tavern), 1.8 (spice shop) | tea .24-.40 (ivanchai .29 at the serai); goldroot 0-.13; fuel absent at the spice shop | `chai` 20, as a served drink |
| Fish | Erewhon 8.40 (`er:52`); Valapo 9.0 (`is:2437`); Isles 4.50 (`is:129`); Battered Port .60; Mav's dried 9.46 a workshop; region fishing .027-.71 (median .18) | salt .056 (Erewhon), else none | `fish` 2 |
| Grain in the field | Esper 1.667; Longsong barley 5.625; Skywatch frostoat 2.64; Erewhon granary 12.0 (no field); region farmstead .12-24 (median 1.05) | water .5 Esper, else none | `grain_field` 1 by hoe, 2.14 with a plough team |
| Rice | Isles 2.167 (`is:171`); Jimjam 3.0 (`sw:241`) | water .4 / none | `rice_field` 1.25, 2.34 with a team |
| Taro | Isles 2.50; Valapo 6.0 (`is:2438`); Battered Port a share of 1.125 | water .4 / none | `taro_field` 2.5 |
| Cacao | Erewhon fermentary 1.20 (`er:67`); Isles field .25; region .083-.36 | none / water .4: a factory and a field, different acts under one good | two acts: `cacao_field` 6.67 of pods, `cacao` 0.833 of beans |
| Tea | Erewhon 1.05; Jimjam .36; Battered Port a share of 1.125; region .017-.31 | none | `tea_field` 3.33 of leaf, `tea` 0.667; .35 for both |
| Salt | Isles 1.333 (`is:126`); Jimjam .5; region .006-16 | water 5 / none | `salt` 2.5 |
| Charcoal, coke | Skywatch 4.2; Jimjam 4.5; Battered Port coke .633; regional table .19, as written .064-1.77 | no wood in any of them (the isle demo's kiln takes fuelwood 1) | `charcoal` 4, from fuelwood 5 |
| Meat | Isles 2.0; Girder 8.78 (cook), 6.60 (butcher), 3.42 (handler) and Mav's 11.6 a workshop; region .018-.85 | water only / grain / none / grain + fish | `butcher` 25 from a beast; with the raising, .5 |
| Hides | Esper .24 (`es:76`); Isles .267 (`is:143`); Girder 3.4 and 4.68 a workshop | fodder 50 / water only / none | with the meat, 7 kg a 100 kg beast |
| Wool | Esper .40; region .0057-.85, table .0316 | fodder 30 / none | `wool` 0.4, Esper's fodder |
| Timber | Longsong 4.8; Battered Port ship_timber .333; region lumber .058-.365 | none | `timber` 10 |
| Alecap, ale | Battered Port .45 and .30; Girder and Mav's 6.51 a workshop | none / glow_fungus .581 or .645 + grain .323 | `alecap` 10, `beer` 20 |
| Cordage, rope | Battered Port sail_hemp .35; Girder 5.61, Mav's 3.88 a workshop; region rope .055-.108 | none / none / raw_silk .40 | `cordage` 0.5, from hemp 1.1 |
| Tack | Girder 2.94, Mav's 2.73 a workshop | cured_hides 1.048 / 1.143 | `tack` 0.167 |
| Spears | Girder 4.25, Mav's 2.88 a workshop | scrap_iron .60 / iron_scrap .667 | `weapons` 0.05 |
| Books | Longsong sutras 1.75, chronicles .35; Battered Port .317; region: bindery .0067, scriptorium .0029 each | paper 1.667 + ink / paper 5 + ink + oil / nothing / paper 5 / paper 2 | `books_print` 0.167, `books_scribe` 0.0125 |
| Iron | Valapo .8 (bog iron, no input); regional table .059; Theodiga smelter .5 written, from scrap 1 + charcoal 1 | none / scrap + charcoal / isle demo ore 2 + charcoal 1 | `iron` from ore 0.5, from scrap 1, blast furnace 17.2 |
| Scotch (regional; decision 8) | four stills: .0685, .103, .163, .175; table .133 | grain 1.2 in all; peat .6 or charcoal .4; casks or wine_butts .2; botanicals .08, .1 or none | `scotch` 2, one recipe |
| Tequila | .5 and .625; table .5 | fruit 2, charcoal .24; glass or stoneware .16 | `tequila` 1.25 |

**Two rates inside one town.** Skywatch: almanacs, optics, flatbread, chai and tools. Battered Port: alecap. Esper: tools. The Isles: fish and
taro, against their own Valapo partner.

**Made from nothing.** Battered Port: coke, sail hemp, books, ship timber, alecap, steel without ore, celadon without clay. Erewhon: grain in
a granary, tools, silk, tea, saffron, cacao, salted fish without fish. Skywatch: charcoal, birch tar, the chai tavern's bread. Longsong:
finished bark paper, and butter from an orchard. Esper: tools from timber with no metal. The Isles: meat and hides with no feed, and Valapo's
iron. Girder: cordage, and meat and hides. Mav's: dried fish. Ys, Gihon and Lightwall: everything.

**Mass gained in the making.** Cloth in Esper (1 kg of wool makes 1.6) and Skywatch (1 kg of qiviut makes 2.6); Skywatch's flour and poultice;
Girder's silk cloth, spears and roast meat; Mav's spears, raw silk and cordage.

**Bonuses written by hand, against decision 7.** Torus site yields 1.25 to 1.45 and Drum 1.15 to 1.35 (the parameter ledger already refused
both); Loj Twenny's fungus beds raised from 1.0 to 1.4; Deep Ward's fleet bonuses; Theodiga re-sizing every rate to its population; the Isles
booking 60 hands a crop whatever the fields. Governors also run works at up to 1.5 times full rate with the same hands (question 2).

**Input ratios that disagree between the trade model and the rest**

| Good | Trade model, per unit | Elsewhere | Proposed |
|---|---|---|---|
| Scotch | grain 2.2, peat 2.35 | tunes: grain 1.2, peat .6, or charcoal .4 | malt 1.3, peat .6 |
| Cheese | milk 3 | Voth 4 | milk 10 (hard cheese) |
| Wine | grapes .55, which makes mass | - | grapes 1.5 |
| Dried fruit | fruit 2.4 | - | fruit 5 |
| Tequila | no agave listed | tunes: fruit 2 | agave 7 |
| Iron | - | isle demo: ore 2, charcoal 1; Theodiga: scrap 4 or 1 | ore 3, charcoal 3; or scrap 1.15, charcoal 1 |
| Gunpowder | saltpeter .72, sulfur .22, potash .1, coal .18 | tunes: .75, .1, charcoal .15 | the tunes', plus a small loss |
| Glass | sand 1.22, alkali .22, potash .16 | tune: sand .7, alkali .44; Jimjam: sand 1, alkali 1 | sand .75, alkali .35 |
| Mech parts, implants | 2.7 in for 1 out | - | scaled down to about 1.1 |

**The building recipes** (`kmod_builder.gd`, `kmod_furniture.gd`) already state labour. Furniture labour depends on the mesh's triangle count
(`tools/modhouse/export_furniture.js:55`), so a more detailed chair takes longer to make. It should go by kg and the recipe.

## 4. Stations, tools, power and light

Every id below exists in the catalog, the station rigs or the kits; a script checked them. I sorted them by name and code comment and opened
no images, so look at a piece before relying on it.

### 4.1 Stations

*Drawn*: a station piece exists. *One culture only*: it exists, in one dress. *Part only*: some of it, or something close. *Building only*: the
works is drawn as a building, with no station to place. *MISSING*: nothing that does the job; any piece listed is only a near miss.

| Station | Unlocked by | Power | Art | Pieces | Buildings | Note |
|---|---|---|---|---|---|---|
| Field, bed or terrace | `agriculture_1` | hand, beast, petrol | a place | - | - | a place, not furniture |
| Plough and team | `agriculture_2` | beast | one culture only | `hl_rep_plough` | - | one piece, no draught hitch |
| Irrigation lift | `agriculture_2` | hand, beast, water, wind | drawn | `jj_kulam_shaduf_screw_rig`, `dasri_saqiya_salt_rake_rig` | `abyss_windmill` | helper: lifts the water a field needs |
| Threshing floor | `agriculture_1` | hand, beast | **MISSING** | `job_winnowing_mat` | `cy_threshing` | helper: a field keeps its yield only if it is threshed; winnowing mat exists, no flail or sledge |
| Fungus bed | `agriculture_1` | hand | drawn | `tungang_common_fungus_trays`, `zeijani_spawn_rack`, `swa_drum_mushroom_rack` | - |  |
| Drying rack | `agriculture_1` | hand | drawn | `wd_saffron_drying_silk_frame`, `qiblai_works_poppy_latex_drying_rack` | - |  |
| Hives | `agriculture_1` | hand | drawn | `qiblai_common_apiary_skep_bench`, `xanadu_common_hive_wall` | `xa_apiary` |  |
| Byre, pen and trough | `agriculture_1` | hand | drawn | `ashnomad_trade_hayrack`, `voth_pen_coop` | - |  |
| Glasshouse bench | `agriculture_3` | hand | drawn | `swa_torus_grafting_table`, `pa_cold_frame` | `tal_glasshouse` |  |
| Ring terrace with grain lift | `agriculture_3` | water, electric | drawn | `torus_forest_ring_waterwheel_lift_rig`, `swa_torus_grafting_table` | - | Torus |
| Seed drill and reaper | `agriculture_3` | beast | **MISSING** | - | - |  |
| Tractor and threshing machine | `agriculture_4` | petrol | **MISSING** | - | - |  |
| Hand quern | `food_1` | hand | drawn | `nomad_quern`, `zeijani_mealing_bins`, `guari_common_stone_mortar` | - |  |
| Kitchen hearth | `food_1` | hand | drawn | `iziz_common_cauldron`, `war_camp_kazan_field_kitchen_rig` | - |  |
| Tea and spice counter | `food_1` | hand | drawn | `islander_ceremonial_kava_pounder_rig`, `xg_spice_quern_rig` | - |  |
| Smoke and drying rack | `food_1` | hand | drawn | `xanadu_common_smoke_rack`, `abyss_smoking_rack` | - |  |
| Butcher's block | `food_1` | hand | drawn | `nomad_works_butcher_block`, `dalab_works_butcher_block` | `dalab_butcher` |  |
| Fermenting vat | `food_1` | hand | drawn | `zeijani_ferment_crocks`, `talovolci_common_ale_vat` | - |  |
| Geared grain mill | `food_2` | beast, water, wind, petrol, electric | building only | - | `vern_mill`, `hl_rep_hydro_gristmill`, `xa_watermill`, `xa_windmill` | no millstone and hopper piece |
| Bread oven | `food_2` | hand | drawn | `voth_bread_oven`, `iziz_bread_oven`, `dasri_tannur_double_oven` | `dalab_bakehouse` |  |
| Churn and cheese press | `food_2` | hand | drawn | `generic_churn`, `htalei_work_cheese_press` | `dalab_dairy` |  |
| Mash tun and copper | `food_2` | hand | drawn | `zeijani_mash_tun`, `hl_rep_brew_copper` | `dalab_brewhouse` |  |
| Malting floor | `food_2` | hand | **MISSING** | `kulanewa_trade_bin` | - | a malt bin only |
| Oil or cider press | `food_2` | hand, beast, water | drawn | `voth_trade_reed_press`, `swa_torus_cider_press`, `dzagh_vardzi_trade_press` | - |  |
| Tea withering, rolling and firing | `food_2` | hand | drawn | `xanadu_works_tea_rolling_table`, `xanadu_works_withering_rack`, `xanadu_common_tea_copper` | `xa_tea_factory` |  |
| Cacao press | `food_2` | hand | one culture only | `xg_cacao_press_rig` | `xa_fermentary` | no conche or mould |
| Pot still | `food_3` | hand | drawn | `ard_swan_neck_pot_still_rig`, `port_mira_ranjrum_pot_still_rig`, `dasri_copper_mezcal_alembic_rig`, `shumari_copper_alembic` | `hl_rus_great_distillery` |  |
| Riddling rack and corking bench | `food_3` | hand | part only | `et_trade_tone_riddling_rack` | - | no disgorging or corking bench |
| Cane mill | `food_3` | hand, beast, water | one culture only | `marr_bodega_copper_rrom_alembic_mill_rig` | - | helper: crushes for the sugar house; half of a rum still |
| Sugar boiling train | `food_3` | hand | **MISSING** | - | - |  |
| Cold plant, cannery, bottling | `food_4` | petrol, electric | **MISSING** | `fellgang_common_icehouse_saw_block` | - | store: slows spoilage; ice houses only |
| Hand spinning | `textiles_1` | hand | part only | `sk_golden_byssus_carding_wheel_rig` | `br_tent_spinning_shed` | the rig cards sea-silk |
| Loom (ground, upright, treadle) | `textiles_1` | hand | drawn | `ashnomad_ground_loom`, `yuni_sahelian_loom`, `hayrant_plaid_loom`, `kulanewa_common_loom` | `dalab_weaver` |  |
| Qiviut comb stand | `textiles_1` | hand | drawn | `khaayken_common_comb_stand` | `yt_weaving_house` | Yeti |
| Silk reel | `textiles_1` | hand | drawn | `silkhead_common_silk_reeling_frame`, `br_silk_loft_giant_reel_rig` | - |  |
| Fleshing beam and tan vats | `textiles_1` | hand | drawn | `ashnomad_tanning_vat`, `scyvoi_tanning_vat`, `nomad_fleshing_beam` | `dalab_tannery` |  |
| Ropewalk | `textiles_1` | hand | drawn | `fellgang_common_ropewalk_frame`, `fg_blakhed_ropewalk_twister_jack_rig` | - |  |
| Spinning wheel | `textiles_2` | hand | **MISSING** | - | - |  |
| Dye vat | `textiles_2` | hand | drawn | `voth_trade_blitrit_vat`, `hykkousoi_murex_dye_vat`, `xg_dye_vat_rig` | `dalab_dyer` |  |
| Felting press | `textiles_2` | hand | drawn | `scv_kuren_felt_fulling_yurt_press_rig`, `fellgang_common_felt_loom` | - |  |
| Tailor's bench | `textiles_2` | hand | building only | `generic_sewing` | `vern_tailor` | sewing basket only |
| Cobbler's bench | `textiles_2` | hand | **MISSING** | - | - |  |
| Silkworm trays | `textiles_3` | hand | **MISSING** | - | - |  |
| Drawloom | `textiles_3` | hand | one culture only | `xg_drawloom_rig` | - |  |
| Sewing machine | `textiles_3` | hand, electric | **MISSING** | - | - |  |
| Power loom and spinning frame | `textiles_4` | water, petrol, electric | **MISSING** | - | - |  |
| Crucible furnace and casting | `metal_1` | hand | drawn | `tlv_godstep_tin_copper_bronze_tilt_rig`, `lizardmen_common_bronze_casting_moulds` | `kl_ikki_bell_foundry` |  |
| Great bronze casting pit | `metal_1` | hand, water | drawn | `ard_bronze_bell_gun_casting_pit` | `hl_rus_bronze_foundry` | Free Clans |
| Paktong hearth | `metal_1` | hand | drawn | `fb_paktong_bellows_smelt_hearth_rig`, `fb_paktong_assay_smelt_bench` | `sk_paktong_foundry` | Fleetborn |
| Forge and anvil | `metal_1` | hand | drawn | `iziz_trade_forge`, `generic_trade_forge`, `islander_trade_forge` | `dalab_smithy`, `hl_rep_guild_smith` | bronze at level 1, iron at 2, steel at 3 |
| Bloomery | `metal_2` | hand, water | drawn | `htalei_burdinola_forge_station`, `valapo_twin_bellows_iron_hearth_rig`, `scv_fort_ebon_scrap_bloomery_bellows_rig` | `tv_bloomery_smithy` |  |
| Vice bench and grindstone | `metal_2` | hand, water | drawn | `generic_trade_grindstone`, `hl_rep_grindstone`, `pa_vice_bench` | - | helper: keeps tools at their grade |
| Water trip-hammer | `metal_3` | water | drawn | `rep_hydro_helve_trip_hammer_rig`, `vrv_rilleforge_chainbreaker_anvil_helve_rig` | `hl_rep_hydro_forge` |  |
| Blast furnace and steel hearth | `metal_3` | water, petrol | building only | - | `shl_blast_furnace`, `hl_rep_smelter` |  |
| Lathe, mill and drill press | `metal_4` | water, petrol, electric | part only | `republican_trade_lathe`, `rep_roketstad_tube_boring_lathe_rig` | `hl_rep_guild_mech` | no milling machine or drill press |
| Welding bench | `metal_4` | electric, petrol | **MISSING** | - | - | helper |
| Shell and bead bench | `jewellery_1` | hand | drawn | `hykkousoi_pearl_table`, `kautoa_royal_shell_mint_drill_rig` | `hyk_shop_pearl` | works: shell money, nacre (no recipe yet) |
| Silver and goldsmith's bench | `jewellery_2` | hand | drawn | `xg_goldsmith_bench_rig`, `xau_goldbeaters_block`, `guari_work_anvil_stone` | - | none is Vothic |
| Lapidary wheel | `jewellery_3` | hand, water, electric | drawn | `lightwall_lapidary_wheel`, `lw_crystal_opal_lens_lapidary_rig` | - |  |
| Parting still and assay furnace | `jewellery_3` | hand | drawn | `xau_parting_still`, `xg_strongwall_assay_furnace_rig` | `sw_salvage_assay` |  |
| Mint | `jewellery_3` | hand, beast | drawn | `xau_mint_rolling_mill`, `xau_mint_blank_cutter`, `gihon_qud_coin_press` | `hl_rep_mint` | Xanadu dress only |
| Potter's wheel | `ceramics_1` | hand | drawn | `zeijani_potters_wheel`, `et_trade_lux_potters_wheel` | `dalab_potter` |  |
| Pottery kiln | `ceramics_1` | hand | drawn | `generic_trade_kiln`, `iziz_trade_kiln`, `islander_trade_kiln` | `xa_kiln_yard` | works: fires what the wheel throws |
| Brick mould and kiln | `ceramics_1` | hand | drawn | `jimjam_common_brick_mould`, `jj_updraft_clinker_kiln_rig` | `dl_brickkiln` |  |
| Glassblowing furnace | `ceramics_2` | hand | drawn | `lw_cullet_glassblowing_gloryhole_rig`, `zeijani_lampwright_bench` | `vern_glassworks` |  |
| Moonglass kiln and gangsaw | `ceramics_2` | hand, water | drawn | `lightwall_moonglass_kiln`, `lw_potch_moonglass_wet_gangsaw_rig` | - | Laitwal |
| Porcelain kiln | `ceramics_3` | hand | part only | `et_trade_lux_potters_wheel` | `kl_suudme_glaze_kilnworks` | the wheel is Eternian, the kiln is not drawn |
| Crown or sheet glass works | `ceramics_3` | hand | **MISSING** | - | - |  |
| Pit saw | `wood_2` | hand | drawn | `hl_rep_sawpit`, `tlv_spirladunon_ship_timber_pit_saw_rig` | `vern_sawpit` |  |
| Joiner's bench | `wood_2` | hand | drawn | `iziz_common_workbench`, `generic_trade_lathe` | `xa_workshop` |  |
| Cooper's bench and fire | `wood_2` | hand | drawn | `ard_cooper_shaving_horse_bench`, `hl_rep_cooper_fire` | - |  |
| Wheelwright's frame | `wood_2` | hand | drawn | `scyvoi_wheel_jig`, `hl_rep_wheel_stand` | - |  |
| Lacquer bench and damp cabinet | `wood_2` | hand | part only | `et_trade_urushi_drying_cabinet`, `xanadu_guild_lacquer_drying_cabinet` | `et_lacquer_works`, `xa_lacquer_works` | drying cabinets, no coating bench |
| Sawmill | `wood_3` | water, petrol, electric | building only | - | `hl_rep_hydro_sawmill`, `kl_ikki_timber_sawmill` |  |
| Slipway | `wood_3` | hand, beast | drawn | `almua_chitin_bireme_capstan_slip_rig`, `hyk_nephtos_trireme_ram_slipway_capstan_rig` | `hyk_shipwright` |  |
| Bowyer and fletcher | `arms_1` | hand | drawn | `br_h_bow_table`, `xanadu_arms_fletching_bench` | - |  |
| Armourer's bench | `arms_2` | hand | part only | `dzagh_vardzi_trade_forge`, `merc_company_forge_wain_rig` | `zj_shop_armour_built` | a forge, not an armourer's bench |
| Powder stamp and corning house | `arms_3` | hand, water | part only | `ard_saltpeter_bronze_stamp_mill` | `hl_rep_powder_works` | no corning or pressing |
| Gunsmith's bench | `arms_3` | hand | building only | - | `hl_rep_arsenal` |  |
| Gun works (boring, rifling, proofing) | `arms_4` | water | part only | `rep_roketstad_tube_boring_lathe_rig` | `hl_rep_arsenal` | no cartridge press |
| Rocket bench | `arms_4` | hand | **MISSING** | `rep_roketstad_tube_boring_lathe_rig` | - | a tube lathe only |
| Garage bay and engine stand | `vehicles_3` | petrol, electric | building only | `pylon_crawler_mechanic_tool_rack` | `hl_rep_garage` |  |
| Mech bay | `vehicles_4` | electric, petrol | drawn | `iziz_mech_cradle`, `iziz_mech_hoist`, `iziz_forgemaster_mech_gantry_winch_rig` | `vern_forgemasters_hall` | Iziz |
| Wiring and lamp bench | `electronics_1` | hand | part only | `tungang_common_fixers_bench` | `vern_tinker` | a general repair bench |
| Coil winder | `electronics_2` | hand, electric | **MISSING** | - | - |  |
| Circuit etching and solder bench | `electronics_3` | electric | **MISSING** | `tungang_common_fixers_bench` | - |  |
| Vacuum-valve bench | `electronics_3` | electric | **MISSING** | - | - | works: lamps, valves, radio (no recipe yet) |
| Cell charging and winding bench | `electronics_3` | electric | part only | `yw_alkali_cell_rebuilder`, `tungang_court_cell_rack` | - | the rebuilder is Yusar dress |
| Flux atelier | `electronics_4` | electric | drawn | `seer_nonferrous_alloy_flux_hearth_rig`, `seer_future_flux_receiver_array_rig` | - | Seers |
| Processor-core bench | `electronics_5` | electric | part only | `yw_neural_busbar_console`, `rep_lipp_quiet_copy_assay_bench_rig` | - | a console and an assay bench |
| Hand crank, treadle or whim | `power_1` | hand, beast | drawn | `xau_horse_whim_hoist`, `gihon_opal_barge_wharf_crane` | `dalab_capstan_yard` | power; power source |
| Waterwheel | `power_2` | water | drawn | `qiblai_water_great_wheel_rig`, `torus_forest_ring_waterwheel_lift_rig` | `hl_rep_hydro_forge` | power; power source; none in Republic dress |
| Windmill | `power_2` | wind | one culture only | `liz_panemone_reed_windmill_rig` | `xa_windmill`, `hl_rep_windmill` | power; power source |
| Steam engine and boiler | `power_3` | steam | building only | - | `hl_rep_generator`, `tb_power_steamhouse` | power; power source |
| Petrol engine on a line shaft | `power_3` | petrol | one culture only | `xanadu_generator_set` | `ind_generator_house`, `vern_generator` | power; power source; none in Yuni dress |
| Dynamo or turbine set | `power_4` | electric | drawn | `rep_snou_bruk_pelton_dynamo_rig`, `xanadu_generator_set`, `yuni_grand_vault_geothermal_governor` | `cascade_republican` | power source |
| Herb bench | `medicine_1` | hand | drawn | `nomad_works_herb_bench`, `dalab_works_herb_bench` | `dalab_healers` |  |
| Opium press | `medicine_2` | hand | drawn | `lily_opium_cake_press` | - |  |
| Drug bench (pill press, microscope) | `medicine_3` | hand, electric | **MISSING** | `xanadu_common_apothecary_chest` | - |  |
| Surgery table | `medicine_3` | hand | drawn | `war_chirurgeon_triage_tent_table_rig`, `vrivolci_hero_excision_table` | - | service: care |
| Flesh-shaper's table and vat | `medicine_4` | electric | drawn | `dalab_court_flesh_shaper_table`, `dalab_hall_of_reformation_vat_couch_rig` | `dalab_reformation_clinic` | Dalab |
| Gill-mist bath | `medicine_4` | hand | drawn | `hyk_ys_gill_mist_aerator_bath_rig`, `hyk_ys_drowned_genelab_lens_reader_rig` | - | service: grows gill mods; Hykkousoi |
| Prosthetic bench | `cybernetics_1` | hand | **MISSING** | `yw_porcelain_chassis_rack` | - | service: fits prosthetics |
| Cyber clinic chair | `cybernetics_2` | electric | one culture only | `yw_cyber_surgical_chair` | - | service: fits cyber mods; Yusar dress only |
| Implant bench | `cybernetics_3` | electric | **MISSING** | `yw_porcelain_chassis_rack` | - |  |
| Mine face and hoist | `extraction_1` | hand, beast, water, petrol | drawn | `xau_horse_whim_hoist`, `fg_kradz_vent_shaft_tripod_rig` | `dalab_minehead` |  |
| Sluice and cradle | `extraction_1` | hand | drawn | `xau_rocker_cradle`, `xau_long_tom` | `sm_placer_sluice` | helper: washes the concentrate |
| Salt pan | `extraction_1` | hand, wind | drawn | `dasri_saqiya_salt_rake_rig`, `solta_pond_sluice_gate` | `ds_vil_salt_shed` |  |
| Quarry block | `extraction_1` | hand | drawn | `xanadu_works_quarry_block`, `voth_mason_yard` | `vern_quarry` |  |
| Boat, net and landing | `extraction_1` | hand | drawn | `job_net_frame`, `voth_craft_fisher` | `dalab_fishdock` |  |
| Dive stage | `extraction_1` | hand | part only | `fb_moonpool_nephrite_dive_winch_rig` | - | no suit or air pump |
| Stamp mill | `extraction_2` | beast, water | drawn | `xau_stamp_battery_rig`, `dil_kotgeta_tin_stamp_mill` | `xa_stamp_mill` | helper: crushes the ore |
| Shallow pumpjack | `extraction_3` | petrol, electric | drawn | `locus_pumpjack_walking_beam_rig` | `ind_pumpjack` |  |
| Deep drill | `extraction_4` | petrol | drawn | `locus_starfish_rotary_kelly_rig`, `geo_works_blowout_valve_stand` | - | Geomancers |
| Rare-earth still | `extraction_4` | electric | one culture only | `tungang_court_batch_still` | `hy_rare_earth_smelter` | Tungang dress only |
| Scribe's desk | `paper_1` | hand | drawn | `oidong_scriptorium_bench`, `voth_craft_scribe` | `dalab_scribes` |  |
| Paper vat and drying boards | `paper_2` | hand, water | drawn | `xanadu_common_paper_vat`, `jimjam_common_paper_vat`, `oidong_paper_drying_boards` | `et_paper_mill` |  |
| Block or screw press | `paper_2` | hand | drawn | `longsong_woodblock_press`, `jimjam_common_almanac_press`, `republican_trade_press` | `et_printer` |  |
| Type case and bindery | `paper_3` | hand | building only | - | `et_printer`, `tal_press` |  |
| Archive and drafting desk | `paper_3` | hand | part only | `oidong_scriptorium_bench` | - | service: publishes schematics; a scribe's bench |
| Lens grinding bench | `instruments_3` | hand, water | drawn | `rep_urverkstad_lens_grinding_mill_rig`, `xanadu_lens_bench` | - |  |
| Clock and instrument bench | `instruments_3` | hand | drawn | `rep_urverkstad_master_escapement_rig`, `oidong_chrono_workbench` | - |  |
| Hearth and stone anvil (scrap reforging) | `chemistry_1` | hand | part only | `generic_trade_forge` | - | the owner, 12-17: for peoples below metal 1; needs a plain fire pit and anvil stone |
| Charcoal clamp or coke oven | `chemistry_1` | hand | building only | - | `hy_charcoal_tar_kiln`, `kl_ikki_coke_kiln` |  |
| Lime kiln | `chemistry_1` | hand | drawn | `rustic_trade_kiln`, `guari_work_lime_kiln_set` | `et_lime_kiln` |  |
| Potash and alkali works | `chemistry_1` | hand | drawn | `farside_kelp_potash_calciner_rig`, `catch_bitta_alkali_ash_leach_mill` | `tb_potash_evaporator` |  |
| Lac refinery | `chemistry_1` | hand | part only | `tabisti_work_abysslac_varnish_rack` | `tb_lac_refinery` | a varnish rack |
| Saltpeter vat | `chemistry_2` | hand | drawn | `vrv_tallwalls_nitre_saltpeter_leach_vat_rig`, `hayrant_saltpeter_vat` | `hl_rus_saltpeter_mill` |  |
| Wax works | `chemistry_2` | hand | drawn | `geo_works_siphon_wax_mould_table`, `tungang_common_wax_vat`, `siphon_sulfur_wax_cauldron_rig` | `hy_pu_chandlery` |  |
| Soap copper | `chemistry_2` | hand | **MISSING** | `generic_soap` | - |  |
| Acid works | `chemistry_3` | hand | **MISSING** | `geo_works_acid_carboy_cradle` | - |  |
| Oil refinery | `chemistry_3` | petrol | drawn | `locus_fractional_cracking_retort_rig`, `geo_works_fractional_test_still` | `ind_refinery` |  |
| Rubber press | `chemistry_3` | petrol, electric | **MISSING** | `pa_tyre_stack` | - |  |
| Building site | `building_1` | hand | drawn | `voth_mason_yard`, `xau_gilders_roof_scaffold` | - | works: building (its own labour table); `kits/construction` draws the site |

### 4.2 Hand tools

From `godot/data/items/items.json`: 147 of its 10,683 items are tools. Most are cultural hero pieces. I did not check each for a mesh.

| Trade | Have | MISSING |
|---|---|---|
| Field | `hoe`, `sickle`, `pruning_shears`, `goad` | scythe, flail, spade, pitchfork |
| Wood | `saw`; `axe` (filed as a weapon) | felling axe as a tool, adze, plane, chisel, drawknife, auger, mallet |
| Smith | `hammer`, `smith_tongs`, `fg_malachite_cold_planish_hammer` | file, punch, hand bellows |
| Mine and quarry | `pickaxe`, `quarry_maul`, `quarry_wedge`, `xan_batea_gold_pan` | shovel, mine lamp |
| Textile | `shuttle` | spindle, needle, shears, wool cards, awl |
| Potter and glass | `kiln_rake` | blowpipe, rib and wire |
| Jeweller | `jj_emerald_collimator_loupe`, `xan_mint_assay_balance` | graver, jeweller's saw, pliers |
| Printer and scribe | `quill`, `hist_ink_brayer`, `hist_woodblock_matrix` | composing stick |
| Fisher | `net`, `rod` | diver's knife and basket |
| Cook and apothecary | `ladle`, `mortar_pestle`, `chai_kettle` | cook's knife, peel |
| Surgeon | `white_lily_nushtar_lancet`, `dalab_gene_splicer_lancet` | scalpel, bone saw, syringe |
| Electrician and mechanic | `dil_aidol_caliper_lockplate` | wrench, screwdriver, soldering iron, pliers, meter |

### 4.3 Power

| Power | Drawn | Gap |
|---|---|---|
| Hand, treadle, beast | `gihon_opal_barge_wharf_crane`, `xau_horse_whim_hoist` | a plain horse whim for any culture |
| Water | `qiblai_water_great_wheel_rig`, `torus_forest_ring_waterwheel_lift_rig` | **the Republic's wheel and line shaft**, though its edge is water power |
| Wind | `liz_panemone_reed_windmill_rig`; buildings `xa_windmill`, `hl_rep_windmill` | a geared mill inside |
| Steam | buildings only: `hl_rep_generator`, `tb_power_steamhouse` | boiler and engine |
| Petrol | `xanadu_generator_set` | **Yuni's petrol engine on a line shaft**, though its edge is petrol power |
| Electric | `rep_snou_bruk_pelton_dynamo_rig`, `yuni_grand_vault_geothermal_governor`, `iziz_cell_rack` | a motor to fit to a machine |

### 4.4 Light and windows

**Lamps are covered.** Candles in 21 cultures, oil lamps in 12, lanterns in 10, electric lamps in 7, and living light for the Zeijani, Beast
Riders, Tungangs and Korona. Gas and carbide lamps are missing. A miner's safety lamp exists only for the Geomancers
(`geo_common_damped_hyperbaric_lamp`).

**Windows are parts of the modular houses,** not catalog pieces: 26 kit records list them by slot (`core/modhouse`). A room's light can be
read from those slots. Three things need care:
- Some window parts are blank walls or cellar grilles (`blank`, `win_none`, `cellar`), and must not count as light.
- Nine kits have no window slot I could find: archmen, islanders, iziz-ancient, kimr, lizardmen, talovolci, vrivolci, warden-cliff, zeijani.
- Nothing makes the panes. Window glass has no station.

## 5. Gaps

### 5.1 The owner's answers

All 33 are answered (the owner, 2026-12-17). Each keeps its number, because the rest of the document refers to them.

**The scale and the rules**
1. **Which time scale is right?** The towns' rates, the regional table's (10 to 200 times slower), or real hand-craft times, mostly between the two?
   *Decided (12-17), the default: real hand-craft times.* Towns would then need more hands, or trade, for cloth, tools and optics.
2. **May a governor run a works above its full rate with the same hands?** Today it can, up to 1.5 or 1.6 times. *Decided (12-17), the default: no. It may slow
   or close a works; more output needs more hands or longer shifts.*
3. **Should skill raise quality as well as speed?** Otherwise Voth's and Xanadu's masters are only about 7% faster. *Decided (12-17), the default: yes. Goods
   come as common, fine or master grade, at 1, 1.6 and 3 times the price, and only a master makes the top grade.*
4. **One skill curve for everyone?** The player's is `.4 + 1.2 x level / 100` and Skywatch's is `.6 + .8`. *Decided (12-17), the default: Skywatch's, for all.*
5. **How heavy is the dark?** *Decided (12-17), the default: work at .7 speed without light, and .4 for fine work such as weaving or engraving.*
6. **How long does drink age?** Real scotch takes 3 years. *Decided (12-17), the default: 90 days for scotch and champagne, 30 for other spirits and wine.*
7. **How does a polity gain a tech in play?** *Decided (12-17):* rarely, through salvage, espionage or the player's intervention. The
   rules in `CONTINENTAL-SCOPE.md` for migrant masters and bought blueprints are my proposal for the player's own route.

**Who holds what**

8. **Whose is scotch?** Your entry in `LORE.md` gives it to the Free Clans. The trade model gives about 71 of 86 units to the Iron
   Republic, and the cargo prop is named for the Republic's Footfall. *Decided (12-17), the default: the Free Clans only; the Republic makes whiskey.*
9. **Answered (the owner, 12-17).** Iziz refits mechs and can build new ones, but only with critical salvaged parts. In practice it
   recycles broken mechs into working ones, with some lost over time.
10. **May others make mech parts?** The trade model puts Fulcrum at 26, above Iziz at 24, with Roketstad at 20 and Voth at 18. *Decided (12-17), the default:
    others make servomotors and plate; only Iziz assembles and refits.*
11. **Should Voth's silver jewellery go into `LORE.md`?** I found no source for it. Voth has the silver, but the named silversmiths are at
    Qoripata and Porta Marr. *Decided (12-17), the default: yes, and all three have master silversmiths, Voth the most.*
12. **Is the Order's electronics level 3 a working industry, or a vault?** The lore has it holding and locking away high tech. *Decided (12-17), the default: it
    can run and repair level 3, and sells schematics, not goods.*
13. **Where do the Tungangs rank in electronics?** They run an electric railway and recharge cells. *Decided (12-17), the default: 3, but kept, with windings and
    cells only.*
14. **Where does Dalab rank?** It has the best biomods and an AI it no longer understands. *Decided (12-17), the default: electronics 1; its edge is medicine.*
15. **Who can make processor cores?** *Decided (12-17), the default:* only the Yusar, on salvaged chips. The rest repair and resell, and
    nobody makes new chips. The owner's note: the trade model may be counting salvage as making.
16. **What are the Korona tribes' levels?** The owner (12-17) put most of them a little below metal 1. For the rest: *Decided (12-17), the default: 1 in the basic crafts; no guns, electronics
    or paper.*
17. **Do Yuni and the Free Clans make guns?** Decision 9 does not name them. Scopes give Yuni long rifles and the Clans bronze field guns.
    *Decided (12-17), the default: both make black-powder arms (level 3); rifling and rockets stay the Republic's.*
18. **Which other drinks are regional?** *Decided (12-17), the default: sake (Reed Lake, the Eternians, Xanadu), tequila (Dalab, Shumari), alecap beer (Zeijani) and melon
    beer (Kimr) are. Beer, wine, whiskey, rum and arrack are general where the crop grows.*
19. **Whose is ranjrum?** *Decided (12-17):* any Throne polity with access to the Ranj plant, colonisers included. The sketch names Port
    Mira, Ybera (Hykkousoi) and Zey'danin (Voth); the sim step should gate on the plant's range and not on that list.
20. **Whose is mezcal?** *Decided (12-17), the default: Jabal and the Dasri oases.*
21. **Is qiviut the Yeti's alone?** *Decided (12-17):* no. Spider Lake and Tiguantin have it too.
22. **May other peoples make lacquerware?** *Decided (12-17):* the Lizardmen, Shumari and Spider Lake make local wares and export none.
    The Tabisti export theirs as well (`lacquerware_reed`, on abyss-lac).
23. **May Iziz pump its own shallow oil wells?** Your ruling limits oil to Yuni, the Eternians and the Order. Scopes give Iziz shallow
    Forgemaster wells. *Decided (12-17), the default: seeps and shallow wells are open at mining level 3; deep oil is only for those three.*
24. **Who makes paper?** `LORE.md` says only the Eternal State; scopes put mills in Xanadu, Longsong, Voth and Jimjam. *Decided (12-17), the default: a general
    tech, with the Eternians ahead, and the lore line corrected.*
25. **Can the Republic make telescope glass?** The lore says its lenses come from Ancient salvage. *Decided (12-17), the default: new glass makes ordinary
    lenses; telescopes need salvaged glass.*
26. **Who fits cyber mods outside the Yusar's two cities?** `mods.json` assumes clinics. *Decided (12-17), the default: clinics in the Eternal State buy and fit Yusar
    implants; elsewhere only prosthetics.*
27. **Is Torus's edge a tech as well as skill?** *Decided (12-17), the default: both. Ring farming is a cultural tech, and Torus has more master farmers and
    cooks.*
28. **Are the `?` cells in section 2 acceptable?** 508 of 756 are my guesses. *Decided (12-17), the default: yes, as a start; correct any that look wrong.*

**Goods**

29. **May each good have one id?** About 20 goods have several (`bread` and `flatbread`; `tools`, `fine_tools` and `irontools`). *Decided (12-17), the default: yes,
    with the trade list's hyphenated ids.*
30. **Is lead a good?** Bullets and type need it, and no list has it. *Decided (12-17), the default: add it.*
31. **What is gold ore?** The tunes use 30 kg of ore a kg of gold, which is far too rich for rock. *Decided (12-17), the default: `goldore` means washed concentrate.*
32. **What are these made from?** `reagent`, `magnets`, `lung-salt`, `cushion-wool`, `scrapgoods`. Each is traded with no chain. *Decided (12-17), the default: gathered or
    salvaged, with no recipe.*
33. **May the towns go short until they trade for inputs?** Removing goods made from nothing will leave Esper without iron, Erewhon without
    silk cocoons and Skywatch without bronze. *Decided (12-17), the default: yes, with caravans stocked for it first.*

### 5.2 Gaps in code and data, for the sim step

- **Polity ids.** 28 of the 42 polities here have no id of their own in `ksim_world_polities.gd`, among them the Yusar, the Seers, the Eternal
  State, the Iron Republic, Voth and Dalab. That file also calls Iziz a "Canal Republic" (the lore has an Empire), and Yuni exists only as a guild.
- **Body mods.** Gills and night vision are in the lore and in decisions 12 and 13, but not in `mods.json`. None of its 28 mods affects work.
- **New good ids.** The recipes use 66 goods that no map has: `ammunition`, `bitumen`, `brass`, `bread`, `brine`, `butter`, `cacao-pods`, `candles`, `cannon`, `cart`, `casks`, `chai`, `cocoons`, `coke`, `copper-ore`, `crawler`, `dyed-cloth`, `energy-cells-spent`, `felt`, `footwear`, `grapes`, `hemp`, `hemp-flower`, `herbs`, `ink`, `instruments`, `iron-ore`, `kelp`, `kerosene`, `lead`, `lime`, `livestock`, `lubricant`, `malt`, `mech`, `mech-wreck`, `melinbru`, `mulberry-bark`, `mulberry-leaf`, `murex-cloth`, `nitre-earth`, `oilseed`, `petrol`, `pottery`, `power-kwh`, `rare-earth-ore`, `raw-lac`, `rice`, `rough-gems`, `silk-cloth`, `silver-ore`, `silverwork`, `siphon-wax`, `soap`, `spider-silk`, `steel`, `sugarcane`, `sulfuric-acid`, `tack`, `taro`, `tea-leaf`, `tree-latex`, `tsampa`, `window-glass`, `wood-ash`, `yarn`.
- **Goods used with no recipe** (gathered, salvaged or still to write): `alecap-mushroom`, `ancient-alloys`, `ancient-biogel`, `ancient-sensors`, `dates`, `dye-temperate`, `energy-cells-spent`, `goldore`, `hemp-flower`, `kelp`, `lead`, `magnets`, `mech-wreck`, `microchips`, `mulberry-bark`, `mulberry-leaf`, `murex-purple`, `nickel`, `nitre-earth`, `opal`, `ranj`, `rare-earth-ore`, `raw-lac`, `reagent`, `rough-gems`, `silver-ore`, `siphon-wax`, `spice-highland`, `tin`, `tree-latex`, `wood-ash`, `zinc`.
- **Traded goods with no recipe:** `alabaster`, `ancient-alloys`, `ancient-biogel`, `ancient-sensors`, `archaeotech`, `cushion-wool`, `dye-temperate`, `food`, `frost-coral`, `ivory`, `lung-salt`, `magnets`, `microchips`, `nephrite-jade`, `nickel`, `oversea-luxuries`, `photonic-opals`, `reagent`, `relics`, `ria-amber`, `scrapgoods`, `spice-highland`, `spice-tropical`, `tin`, `wormwick`, `zinc`.
- **Crops.** Wheat, barley and maize are grown in the sims but missing from `kits/crops`. I found no agave or Ranj record. The kit gives yield as
  .5, 1 or 2, with no kg a hectare.
- **No Godot town makes** lens blanks, precision parts, bronze, glass, ink, incense, reagents, plate or wax, though several use them.

### 5.3 New props and furniture

**First: an edge or good at the start already depends on it**

| Piece | Culture | What it is |
|---|---|---|
| Water line shaft and wheel | Iron Republic | an iron-shod overshot wheel turning a belted shaft along a ceiling |
| Petrol engine on a line shaft | Yuni | a single-cylinder engine on a tiled plinth, its flywheel belted to machines |
| Gunsmith's bench | Iron Republic, Iziz | a long bench with barrel vice, lock parts, stocks and a rack of finished guns |
| Cartridge press | Iron Republic | a lever press with trays of brass and bullets |
| Rocket bench | Iron Republic | tubes in cradles, a packing rod and a fin jig |
| Silversmith's bench | Voth | a half-round bench with skin apron, raising stakes and a pickling pot |
| Geared grain mill | generic, Republic, Xanadu | millstones in a tub, hopper, crown wheel and flour chute |
| Spinning wheel | generic, Free Clans, Yuni | a treadle wheel with flyer and wool basket |
| Tailor's bench | generic | a low cutting table with chalk, shears, iron and a dress form |
| Cobbler's bench | generic | a low seat with lasts, hammer and hides |
| Lacquer coating bench | Xanadu, Eternian | a low dust-free table with bowls, brushes, filter cloth and half-coated wares |
| Porcelain kiln | Eternian | a tall white kiln with saggars stacked at its door |
| Disgorging and corking bench | Eternian | a neck-freezing tray, hand corker and wire cage tool |
| Coil-winding bench | Yuni, Eternian, Tungang | a hand-cranked winder with copper reels and half-wound motors |
| Solder and circuit bench | Yusar, Yuni, Eternian | irons in a stand, a magnifier on an arm, etching trays and board racks |
| Implant bench | Yusar | a porcelain limb on a clamp stand, with tool arms and a lit loupe |
| Sawmill | Republic, generic | a frame saw on a log carriage, driven by a shaft |
| Blast furnace tap | Republic, Shell | a tapping floor with sand moulds and a slag cart |

**Second: general stations many towns need**

| Piece | Culture | What it is |
|---|---|---|
| Threshing floor set | generic, Torus | a stone floor, flails, ox sledge and winnowing forks |
| Plough team | generic, Voth, Xanadu | a plough with yoke and traces for two beasts |
| Seed drill and reaper | Republic, Eternian | horse-drawn, with iron wheels and a seed box |
| Malting floor | Free Clans, generic | a raked bed of barley with wooden shovels and a steeping tank |
| Sugar boiling train | Islanders, Marr | a row of copper pans over one long hearth, with ladles |
| Silkworm trays | Xanadu, Silkhead | stacked wicker trays with mulberry leaf and straw cocoon frames |
| Charcoal clamp | generic | a turfed mound with a smoke hole, and a raked-out one beside it |
| Coke oven | Voth (Drum) | a brick beehive oven with an iron door |
| Window-glass works | generic, Republic | a crown-glass spinning table, annealing rack and cutting bench |
| Armourer's bench | generic, Iziz | a dishing stump, stakes, rivet trays and a half-made cuirass |
| Powder corning house | Republic, Free Clans | wooden sieves, drying trays and a copper-hooped press, with no iron |
| Type case and binder's bench | Eternian, Talia | slanted type cases, a composing stone, sewing frame and nipping press |
| Soap copper | generic | a boiling pan with a stirring paddle and cutting frame |
| Chocolate mould table | Xanadu | a stone slab, rollers and tin moulds |
| Drug bench | White Lily, Dalab | a pill press, brass microscope and drawer rack |
| Prosthetic bench | generic | wooden and steel limbs, straps and a fitting stool |

**Later: the engine and electronics tiers**

| Piece | Culture | What it is |
|---|---|---|
| Steam engine and boiler | generic | a horizontal boiler with a beam engine |
| Milling machine and drill press | Republic, Iziz | belt-driven, cast-iron, with chip trays |
| Welding bench | Iziz, Pylon | a steel table, generator set, masks and gas bottles |
| Garage lift and engine stand | Iziz, Yuni | a pit or hoist bay with an engine on a trestle |
| Vacuum-valve bench | Eternian, Yusar | a glass lathe, vacuum pump and rows of bulbs |
| Power loom | Eternian, Republic | an iron frame loom on a belt drive |
| Sewing machine | Eternian, Iziz | a treadle machine on an iron stand |
| Tractor | Yuni, Eternian | a small oil-engine tractor with a belt pulley |
| Cold plant and bottling line | Eternian | a compressor, insulated chest, and filler with bottle rack |
| Acid works | Geomancer | lead-lined chambers and stoneware carboys |
| Rubber press | Yuni | a heated platen press with tyre moulds |
| Diver's air pump and suit | Islander, Fleetborn | a two-man rocker pump, hose and brass helmet |
| Gas or carbide lamp | Republic | a wall bracket with glass mantle, and a miner's hand lamp |

**Hand tools:** the missing column of 4.2. The carpenter's, tailor's and electrician's sets come first.

## 6. The registry the sim step builds

All of it is plain data, `[G data]`, with stable string ids and no scene or DOM types. The step 7a hooks (`ktown_work.gd` at `2c2593bfe`,
branch `claude/recon-step7a-shared-4ff01d`) already fix the function shapes, and this fills them.

### 6.1 Record kinds

| Kind | Key | Holds |
|---|---|---|
| `family` | `metal` | name, level names |
| `tech` | `metal_3`, `gun_works` | family, level, kind (general, cultural, regional), `needs`, `holders`, `workshops` |
| `station` | `forge` | the tech that unlocks it, tier, powers it can take, hand speed, role, `culture_tech`, art ids by culture |
| `power` | `water` | gain, fuel kg a kWh, where it can stand |
| `recipe` | `cloth` | section 3.1 |
| `polity` | `iron_republic` | level by family, `kept`, `cultural`, share of masters by trade |
| `effects` | one record | the skill curve, tool grades, dark, mods |

A placed station in a town is town data: `{station, tier, power, culture, tools}`. A town's works lists only **which recipes it runs** and its
posts. It states no rate, input or output.

### 6.2 How `KTownWork` reads it

| Hook | Takes | Answers |
|---|---|---|
| `can_make(rc, place)` | `place.techs` from `techs(polity)`; `place.region`; `place.station` from `station(kind)` | "" or the reason: `region`, `tech`, `culture_tech`, `workshop`, `equipment`, `tier` |
| `rate(gov_k, pid, on, work, table)` | the governor's throttle, and `work` = recipe, worker, station, space | the multiplier on `per_hour(rc)` |
| `work_factor(work, table)` | section 3.2, with `table` = `effects` | skill x tool x station x power x light x mods |
| `lit(space)` | windows and lamps from the drawn room, and the hour | true or false |
| `inputs_limit(...)` | the recipe's `in` and the stock | the batches the goods allow |

In order, for each works and hour: **gate, hands, rate, inputs, room for the output, then book it.** The gate needs running only when a
works opens, or a tech, station or polity changes.

`techs(polity)` expands levels to ids: level 3 in metal gives `metal_1`, `metal_2`, `metal_3`, plus its cultural techs. The player's polity is the same
record, so nothing is special for it.

### 6.3 What the 7a hooks need changed

1. **`region` and `culture_tech` hold one string.** Mezcal, tequila, ranjrum, deep drilling and lacquerware have several holders. Both should take
   a list.
2. **`power` is a flat table.** It needs the recipe's `machine` share (section 3.2).
3. **`skill` looks up an exact level.** Skill is a number from 0 to 100, so it should be a curve.
4. **`lit` has one penalty.** Fine work needs a second, and outdoor work should ignore windows.
5. **`POWERS` has no steam.**
6. **Waiting time.** Nothing holds a vat or kiln for `hold_h`. Without it, a cooper's shop could age a year's scotch in a day.
7. **Either-or inputs.** `inputs_limit` needs to choose among `wool|cotton`.
8. **The crew.** `work_factor` reads one worker. A works with five needs the sum over the hands present, as Skywatch's loop does.
9. **`tier_step` should stay 0.** A better station already states its own speed and power, so a bonus per tier would count twice.

### 6.4 Checks the registry should ship with

- Every id a recipe, tech, station or polity names exists.
- No prerequisite loops, and every held tech is either earned or marked `kept`.
- No recipe makes mass, except where it takes in water or air and says so (`sulfuric_acid`).
- Every input is made by some recipe or listed as gathered.
- No town states a rate, an input or an output of its own (a ratchet, as `check_sim_drift.py` is planned).

`registry.json` passes the first four (`KTownRegistry.check`, `tests/sim/ktown_registry_test.gd`); the fifth is not built.
