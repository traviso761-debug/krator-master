# Krator Master Botanical Survey & Ecological Architecture

This document synthesizes the comprehensive botanical surveys across all Krator JS and Godot biomes,
establishing the ecological, economic, alchemical, and craft baselines for the world.

### Catalogs in this Series:
- [BOTANY-MEDICINAL-REAGENT-FUEL.md](BOTANY-MEDICINAL-REAGENT-FUEL.md): Complete catalog of **874** medicinal (630), reagent (133), and fuel (364) plants across 77 biomes.
- [BOTANY-FOOD-CROPS.md](BOTANY-FOOD-CROPS.md): Complete catalog of **124** cultivated crops, **808** wild edibles across 74 biomes, and **72** 3D food pieces.
- [BOTANY-MISCELLANEOUS-PLANTS.md](BOTANY-MISCELLANEOUS-PLANTS.md): Complete catalog of **1035** utilitarian craft plants across 11 functional domains.
- [botany_census.json](botany_census.json) & [godot_native_flora.json](godot_native_flora.json): Machine-readable authoritative census of all **1836** botanical species across **78** biomes.
- Companion zoological & evolutionary catalogs: [FAUNA-CENSUS.md](FAUNA-CENSUS.md), [fauna_census.json](fauna_census.json), and [NATIVE-PHYLOGENY.md](NATIVE-PHYLOGENY.md).
- Harvest audit tool: `tools/check_botany.py` (enforces tag consistency across JS and Godot flora and auto-updates census during biome builds).

---

# Part I — Krator Biome Plant Survey: Full Census, Medicinal, Reagent & Fuel Overview

> [!NOTE]
> Across **78 biomes** equipped with procedural JS and/or Godot-native 5-stage flora systems (`1836` total species):
> - **Qualifying Medicinal / Reagent / Fuel Flora:** **874 species** across **77 biomes**
> - **Medicinal Plants:** **630 species**
> - **Reagent & Alchemical Plants / Photocatalysts / Siloxanes:** **133 species**
> - **Fuel Plants (Firewood, Charcoal, Tinder, Torch Resins, Wicks):** **364 species**
> - **Multi-Role Keystone Species (2+ of M/R/F):** **243 species**
>
> Full species-by-species listings are maintained in [BOTANY-MEDICINAL-REAGENT-FUEL.md](BOTANY-MEDICINAL-REAGENT-FUEL.md).

## 1. Tag Architecture & Methodology

In Krator's biome core (`core/biome/` and `biomes/godot_native_flora.json`), plant harvests and ecological traits are declared through the `HV(...)` helper:
```javascript
HV(wood, edible, medicinal, notes, fruit)
```
- **`wood` / `use`**: Declares timber grade, fiber properties, or combustion utility (`'fuel'`, `'firewood'`, `'fuel (charcoal)'`, `'tinder'`, `'torch resin'`).
- **`edible` / `food`**: Arrays of edible parts (`['fruit']`, `['roasted seed']`, `['sap']`, `[]`).
- **`medicinal`**: Boolean flag (`true` / `false`) signifying proven pharmacological, antiseptic, febrifugal, or wound-dressing value.
- **`notes`**: Detailed preparation methods (decoctions, salves, poultices, fever teas, tonics, arrow poisons, drying/roasting rules).
- **`reagent` / `gather` / `fruit`**: Fifth parameter or property indicating alchemical reagents (`'reagent'`), monastic ritual items, or 3D catalog fruit keys (`generic_fruit_*`).
- **Crops Kit Integration (`kits/crops/`)**: Utility crops (`reagent`, `fuel`, `medicine`, `dye`) are plain records (`[G data]`) mapped to their native home biomes (`home`, `src`).

## 2. Master Biome Botanical Census (All 78 Biomes)

| Biome | Total Flora | Edible | Medicinal | Reagent | Fuel | Misc Craft | Key Flora Highlights |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| **`abyssal-savannah`** | **32** | 17 | 7 | 1 | 3 | 15 | Blind grass, Bolster, Fan palm (+29) |
| **`ancientsvalley`** | **14** | 5 | 4 | 1 | 3 | 11 | Perched ruin blue-gum, Feral buttress hypertree, Geodesic dome vine-blanket (+11) |
| **`arachnoids`** | **25** | 16 | 16 | 4 | 8 | 20 | Gorge Sword-Fern and Rim Cushion-Sedge, Ham-Tsek Amber-Bark Pistache, Ham-Tsek Mist-Slot Bamboo (+22) |
| **`arcflow`** | **25** | 11 | 19 | 6 | 7 | 20 | Chalcedony Window-Dome (Fenestraria carneliana), Auger-Disc Lime-Clover (Trifolium repens kulanevae), Pneumatophore Ruby Tether-Vine (Physophora rubra) (+22) |
| **`arch`** | **39** | 10 | 7 | 3 | 11 | 28 | Acid felt, Candelabra araucaria (Araucaria rulei / muelleri), Grey mangrove (Avicennia marina) (+36) |
| **`batteredisle`** | **25** | 11 | 11 | 1 | 8 | 16 | Palagonite Sea-Arch Spleenwort, Salt-Wedge Crater Laurel, Coastal Strand Ironwood (+22) |
| **`catch`** | **7** | 5 | 3 | 0 | 5 | 2 | Brine lamp, Dune shrub (sand juzgun), Fallen poplar wood (+4) |
| **`clivobredos`** | **24** | 7 | 5 | 3 | 1 | 14 | Intake bell (Andemouthos), Inner-bore spiral condenser-velum (Innabredos), Winter cold-breath trap-rosette (Nixtokrateros) (+21) |
| **`compasshills`** | **25** | 13 | 13 | 4 | 13 | 23 | Weeping-Amber Storax, Wild Ham-Tsek Canyon Grape, Labdanum Cistus Rock-Rose (+22) |
| **`copperglacier`** | **6** | 0 | 0 | 0 | 1 | 5 | Copper flower, Verdigris cushion, Frost coral (+3) |
| **`crater-drylands`** | **25** | 15 | 6 | 0 | 5 | 10 | Ash broom, Red buckwheat, Flame plume (+22) |
| **`crook`** | **35** | 14 | 14 | 3 | 9 | 25 | Lithistid Basalt Chimney-Sponge, Moss-Sleeved Bigleaf Maple, Cascade-Caldera Cabbage-Palm (Cordyline) (+32) |
| **`cut`** | **18** | 10 | 6 | 0 | 1 | 8 | Node-mist sundew, Notch-spore puffball, Culm-chamber bracket (+15) |
| **`dambasins`** | **16** | 4 | 3 | 0 | 5 | 9 | Playa alkali saltbush, Bilge-water rush, Dam-breach rubble thistle (+13) |
| **`doubledelta`** | **33** | 15 | 10 | 2 | 5 | 29 | Delta Bamboo-Rice (Bambusa oryzoides), Giant Delta Reed-Mace (Typha domingensis), Levee Palmetto Fan-Palm (Sabal deltaica) (+30) |
| **`drownlands`** | **29** | 10 | 6 | 6 | 8 | 24 | Refuge-Crown Candelabra Araucaria (Araucaria rulei), Intertidal Brucite-Aragonite Chimney, Golden Sea-Byssus Fan-Mussel (Pinna pectinata) (+26) |
| **`eastabyss`** | **21** | 12 | 3 | 0 | 2 | 10 | Rope araucaria, Beard oak, Bell-bark (+18) |
| **`ebadlands`** | **34** | 22 | 15 | 0 | 6 | 17 | Quaking aspen, Brimstone reeds, Bristlecone pine (+31) |
| **`ehighlands`** | **28** | 10 | 14 | 0 | 6 | 12 | Old man's beard, Combed beech, Bog cushion (+25) |
| **`farside`** | **24** | 14 | 3 | 1 | 3 | 8 | Beach morning-glory, Flute-stipe bladder-kelp, Boa kelp (+21) |
| **`firebliss`** | **21** | 7 | 5 | 0 | 2 | 8 | Ash tussock, Dwarf ash-willow, Dead birds (the gas) (+18) |
| **`galvanic`** | **18** | 0 | 3 | 12 | 4 | 11 | Brine shunt, Cathode tower, Compass vane (+15) |
| **`geyser`** | **16** | 8 | 3 | 0 | 4 | 8 | Nodding clubmoss, Glass cane, Ichu (bunch grass) (+13) |
| **`gills`** | **9** | 2 | 1 | 0 | 1 | 2 | Bellows pad, Lime collar, Dew mat (+6) |
| **`godshearth`** | **24** | 9 | 10 | 0 | 2 | 9 | Borax shore-samphire, Caldera-wall primrose, Opalized bobby-sock stalk (+21) |
| **`godstep`** | **17** | 7 | 11 | 2 | 7 | 17 | Basalt-joint sage, Basalt-lip stonecrop, Dune-foot black-sedge (+14) |
| **`godthrone`** | **1** | 0 | 0 | 0 | 0 | 0 | Cryptoendolith glass band |
| **`greatchasm`** | **18** | 8 | 6 | 2 | 4 | 13 | Basalt bottle-root, Wadi bunch-grass, Dike-rib silk-tuft (+15) |
| **`greenstep`** | **18** | 8 | 6 | 0 | 2 | 8 | Step elephant-ear, Escargot begonia, Cloud-deck rhododendron (+15) |
| **`guilin`** | **16** | 6 | 2 | 0 | 4 | 7 | Phoenix-tail bamboo, Banyan, Camphor (+13) |
| **`hearths`** | **12** | 3 | 3 | 0 | 1 | 4 | Coal moss, Ember mat, Hearth tree (+9) |
| **`highrift`** | **17** | 5 | 5 | 4 | 3 | 9 | Alkali spear, Amethyst crust, Aufeis rush (+14) |
| **`hyperjungle`** | **28** | 14 | 10 | 0 | 5 | 16 | Armour palm, Bai sedge, Gate baobab (+25) |
| **`k-guilin`** | **16** | 6 | 2 | 0 | 4 | 7 | Phoenix-tail bamboo, Banyan, Camphor (+13) |
| **`korona`** | **24** | 6 | 6 | 4 | 1 | 5 | Bear-trap plant, Sucking pool, Blood bulbs (+21) |
| **`labyrinth`** | **20** | 4 | 6 | 0 | 4 | 11 | Cottongrass, Cushion plants (Krator's cold lineage), Dung (+17) |
| **`leucoxene`** | **9** | 1 | 1 | 4 | 3 | 5 | Anatase sun-dish, Cloud-edge glass fern, Kipuka ash-pine (+6) |
| **`loom-chasms`** | **19** | 7 | 5 | 5 | 5 | 19 | Anchor-claw holdfast, Warm-ash felt cushion, Balloon-spore pod (+16) |
| **`matronscoast`** | **19** | 10 | 9 | 4 | 2 | 17 | Alkaloid Shield-Fern (Dryopteris saponaria), Lime-Buttress Strangler Fig (Ficus calcifuga), Skerry Mist-Yew (Podocarpus nubicola) (+16) |
| **`necanyons`** | **16** | 6 | 2 | 0 | 3 | 8 | Clapjaw, Ember plum, Gorge fan palm (+13) |
| **`neouterwall`** | **17** | 12 | 10 | 2 | 7 | 17 | Thermal bladderwort, Cauldron umbrella-liverwort, Rim cloudberry (+14) |
| **`nhighlands`** | **67** | 34 | 26 | 0 | 19 | 34 | Veil banyan, Beard lichen, Bell-bulb epiphyte (+64) |
| **`nsemiarid`** | **43** | 25 | 14 | 0 | 10 | 10 | Wild almond, Wild apple, Wild apricot (+40) |
| **`nwbay`** | **20** | 12 | 11 | 0 | 2 | 15 | Avenue baobab, Gate baobab, Cinder pine (+17) |
| **`nwlowlands`** | **23** | 12 | 7 | 0 | 4 | 15 | Candle banksia, Buddha-belly bamboo, Candle birch (+20) |
| **`nwouterwall`** | **22** | 12 | 3 | 0 | 3 | 10 | Larch beard, A vole's cache ("mouse nuts"), Cloudberry (+19) |
| **`oidong`** | **38** | 21 | 23 | 6 | 4 | 17 | Jade bamboo, Bell-pod willow, Sacred fig (+35) |
| **`opalvalley`** | **25** | 7 | 9 | 0 | 2 | 9 | Potch-shelf bracket, Spray-lace liverwort, Chalcedony heath (+22) |
| **`outland-gate`** | **7** | 5 | 0 | 0 | 1 | 5 | Outland-Bore river alder, Silkhead terrace fieldweed, Outland-Bore flagged larch (+4) |
| **`outlands`** | **35** | 7 | 1 | 2 | 3 | 23 | Bell pool, Bone bloom, Brine film (+32) |
| **`paintedhighlands`** | **12** | 0 | 2 | 0 | 1 | 2 | Stripe bunchgrass, Ember mallow, Guanaco foot (+9) |
| **`rheolith`** | **12** | 1 | 0 | 1 | 0 | 3 | Ringing Lava Blister, Bismuth Hair-Nest, Choke-Coral (+9) |
| **`ricochetpeaks`** | **19** | 10 | 11 | 2 | 4 | 14 | Shatter-Scree Rowan (Sorbus suevitica), Erebus Amber Thermophile (Cyanidium fumarolicum), Avalanche Flame-Weed (Chamaenerion impactum) (+16) |
| **`rift`** | **38** | 13 | 9 | 0 | 8 | 17 | Rift acacia, Tree aloe, Anemone stalk (+35) |
| **`riftrim`** | **23** | 8 | 2 | 0 | 2 | 11 | Algal domes, Bell fir, Reindeer lichen (+20) |
| **`ringisles`** | **31** | 17 | 10 | 1 | 6 | 9 | Elephant ears (aroids), Banana, Beach grass (+28) |
| **`scablands`** | **17** | 9 | 8 | 2 | 1 | 10 | Alkali glasswort, Coulee stonecrop, Caliche cup-fungus (+14) |
| **`sedesert`** | **38** | 25 | 14 | 0 | 10 | 22 | Mountain agave, Barrel cactus, Boojum (+35) |
| **`seouterwall`** | **17** | 7 | 9 | 0 | 8 | 11 | Bobby-sock sedge, Brimstone-lily, Waita copper-moss (+14) |
| **`shighlands`** | **36** | 18 | 13 | 0 | 9 | 15 | Corkscrew albuca, Spiral aloe, Escargot begonia (+33) |
| **`shroudhills`** | **23** | 9 | 6 | 9 | 5 | 18 | Weeping Rimu-Podocarp, Epiphytic Sky-Berry Heath, Drift-Sown Cove Coconut Palm (+20) |
| **`siphon-pits`** | **18** | 5 | 4 | 2 | 2 | 13 | Sulfur-wax vent collar (Thiocera crateris), Bellows-root bladder (Pneumatorhiza follis), Dwarf blue willow (+15) |
| **`slabfields`** | **16** | 4 | 4 | 0 | 2 | 8 | Block lichen, Bench bunchgrass, Block-shadow chalice (+13) |
| **`spiderlake`** | **27** | 9 | 15 | 8 | 5 | 25 | Chalcedony Window-Dome (Fenestraria carneliana), Nectar Amber-Mulberry (Morus chrysophaea), Pneumatophore Ruby Tether-Vine (Physophora rubra) (+24) |
| **`springhollows`** | **25** | 13 | 15 | 8 | 7 | 19 | Chalcedony Window-Dome (Fenestraria carneliana), Sapphire-Boil Watercress (Nasturtium fontanum), Bleach-Scar Vanguard Fireweed (Chamaenerion calicicola) (+22) |
| **`stalker-gate`** | **7** | 1 | 1 | 0 | 2 | 5 | Horst frost-lichen, Gate krummholz, Vapora rime-fern (+4) |
| **`steaming-seamounts`** | **8** | 5 | 1 | 2 | 0 | 1 | Brucite vent-cushion, Proton-gradient curtain wall, Surtseyan warm-scoria leaf (+5) |
| **`swbay`** | **26** | 18 | 16 | 1 | 5 | 19 | Gate baobab, Ring-Sea sea-grape, Bracket tree (+23) |
| **`swhighlands`** | **18** | 7 | 1 | 0 | 1 | 4 | Anemone tree, Banded coral, Bead coral (+15) |
| **`swlowlands`** | **30** | 16 | 17 | 0 | 13 | 21 | Bay laurel, Lacquer cane palm, Tier cedar (+27) |
| **`swouterwall`** | **18** | 9 | 13 | 4 | 6 | 9 | Aufeis Melt-Saxifrage (Saxifraga aufeis), Veil-Drift Bog Heath (Andromeda velata), Hypoxic Rim-Cushion Moss (Grimmia hypoxica) (+15) |
| **`thedome`** | **24** | 11 | 17 | 7 | 6 | 18 | Chalcedony Window-Dome (Agatocactus vitreus), Pneumatophore Ruby Tether-Vine (Pneumatocystis rubra), Kill-Line Vanguard Fireweed (Chamaenerion calciphilum) (+21) |
| **`throne`** | **89** | 32 | 18 | 0 | 6 | 37 | Acid pads, Angel trumpet, Arch palm (+86) |
| **`tiers`** | **25** | 17 | 13 | 2 | 9 | 18 | Band lichen, Bedding-line houseleek, Tier candelabra (+22) |
| **`twins`** | **18** | 18 | 0 | 0 | 3 | 6 | Copper agate-heath, Bobby-sock sedge, Brimstone-cup chalice (+15) |
| **`veiledmountains`** | **17** | 8 | 14 | 2 | 8 | 15 | Writhing Cloud-Oak (Quercus nubigena), Pendulous Veil-Moss (Selaginella pendula), Bolster Maple (Acer bryophorum) (+14) |
| **`wouterwall`** | **18** | 5 | 9 | 0 | 1 | 9 | Frost-bench gentian, Spiny cushion-tragacanth, Loess needle-fescue (+15) |
| **`xanadu`** | **66** | 28 | 23 | 0 | 8 | 31 | Desert rose, Agate pine, Agate tree (+63) |
| **TOTAL (78 biomes)** | **1836** | **808** | **630** | **133** | **364** | **1035** | *(Synchronized via `tools/check_botany.py`)* |

---

# Part II — Food Crops & Wild Edible Flora Overview

> [!NOTE]
> Krator's nutritional economy operates across three integrated layers (full tables in [BOTANY-FOOD-CROPS.md](BOTANY-FOOD-CROPS.md)):
> 1. **The Agricultural Simulation Kit (`kits/crops/`)**: **124 cultivated food crops** categorized across **17 functional food buckets** and **5 major food groups** (`Staples: 31`, `Protein & Fat: 16`, `Produce: 53`, `Flavor & Sweetener: 17`, `Beverages: 7`).
> 2. **Procedural 3D Biome Food Models (`FRUIT.md` / `kits/catalog/`)**: **72 unique 3D models** (`generic_fruit_*`) procedurally instantiated on wild plants and rendered on settlement shelves/stalls.
> 3. **Wild Edible Biome Flora (`biomes/*/src/` + `godot_native_flora.json`)**: **808 wild food-bearing species** distributed across **74 biomes**.

```mermaid
xychart-beta
    title "Top 10 Biomes by Wild Edible Species Count"
    x-axis ["nhighlands", "throne", "xanadu", "nsemiarid", "sedesert", "ebadlands", "oidong", "shighlands", "swbay", "twins"]
    y-axis "Number of Edible Species" 0 --> 39
    bar [34, 32, 28, 25, 25, 22, 21, 18, 18, 18]
```

---

# Part III — Miscellaneous Botanical Utility Domains Overview

> [!NOTE]
> Across Krator's **78 biomes**, **1035 distinct botanical species** provide specialized non-food/non-fuel material craft, industrial, lighting, and prospecting goods across **11 functional domains** (full domain tables in [BOTANY-MISCELLANEOUS-PLANTS.md](BOTANY-MISCELLANEOUS-PLANTS.md)):
> 1. **Textiles, Cordage & Bast**: **233 species** — *Fibers for textile weaving, rope-making, bast cords, rigging, coir, and soft insulation stuffing*
> 2. **Weaving, Thatch, Matting & Paper**: **251 species** — *Canes, withies, palm fronds, reed thatch, and pulped cellulose for mats, baskets, roofing, and writing sheets*
> 3. **Dyes, Inks & Natural Pigments**: **172 species** — *Colorants, mineral-chelating lichens, resin inks, and mordants for textiles, heraldry, and body art*
> 4. **Adhesives, Gums, Resins & Caulking**: **196 species** — *Tree pitches, tars, marine hull sealants, natural latexes, and instrument/lacquer varnishes*
> 5. **Tannins & Leatherworking**: **62 species** — *Polyphenol barks, galls, and net preservatives for curing hides, rigging, and heavy armor leather*
> 6. **Specialty Woodcraft, Weapons & Instruments**: **308 species** — *Structural and carving timbers, warbows, spear/arrow shafts, cooperage, dugouts, and luthier tonewoods*
> 7. **Bioluminescent & Optical Marker Flora**: **87 species** — *Living cold-light emitters, dusk beacons, and optical/reflective markers in caverns and dark understories*
> 8. **Prospecting & Ecological Indicators (Metallophytes)**: **59 species** — *Hyperaccumulators and mineral-crust indicators revealing subsurface nickel, copper, lodestone, or slag*
> 9. **Hygiene, Repellents, Sunscreens & Sponges**: **99 species** — *Insect-repelling woods, bark sunscreens, washing sponges, moss pykrete, insulation, and antiseptic washes*
> 10. **Natural Water Reservoirs & Canteens**: **18 species** — *Living trunk cisterns, bromeliad tanks, condensate chalices, and pitcher reservoirs holding potable water*
> 11. **Cultural Markers, Chronometers & Taboo**: **19 species** — *Botanical timekeepers measuring burn or vent intervals, monastic ritual regulators, and sacred landmarks*

### Representative Botanical Technologies Across Domains
- **Textiles, Cordage & Bast**: Oidong *Lotus Silk* (`giantlotus`), Clivobredos rot-proof *Cliff-Lung Rope / Scinropos* (`lung`), Loom-Chasms iron-silica *Cable Spinner* hawsers (`cablespinner`), Korona *Gallows-Vine* snare cord (`gallows_vine`), and *Cathedral Cedar* inner-bark cloth (`cathedralcedar`).
- **Weaving, Thatch, Matting & Papermaking**: Oidong archival *Chalice-Rim Grass* paper (`chalice`), Throne subterranean pressed *Mat* leather-sheets (`mat`), Farside marine *Strand Eelgrass* (`eelgrass`), and Siphon Pits waterproof *Wax-Sheathed Braid-Straw* (`braidstraw`).
- **Dyes, Inks & Pigments**: Screamer monopoly *Bloodwood* crimson (`bloodwood`), Oidong *Sky Poppy* blue (`poppy`), Leucoxene permanent *Anatase Titanium-White* (`paper`, `dish`), High Rift *Verdigris Wort* copper-green (`verdwort`), and Loom *Living Brine-Mat* carmine (`brinemat`).
- **Adhesives, Gums, Resins & Caulking**: *Prism-Gum* shipworm-proof hull resin (`prismgum`), *Birch Tar* (`snowbirch`), Siphon Pits rendered amber *Machine-Wax* (`woollysiphon`, `waxpot`), and Double Delta *Bitumen Reed* pitch.
- **Specialty Woodcraft, Weapons & Instruments**: *Norway Spruce* & Xanadu *Peacock-Fan* luthier tonewoods (`normanspruce`, `peacockfan`), *Elder Yew* warbows (`elderyew`), *Coilbark* spiral turnery (`coilbark`), Opal Valley *Photonic Opal-Bark* inlay veneer (`opalbark_hero`), and Korona cured *Man-Eater Pitcher-Chitin* shields (`maneater`).
- **Prospecting & Metallophytes (Agromining)**: Arch 25%-Ni *Sève Bleue* (`pycnandra`) & *Verdigris Cap* (`verdigris`), Copper Glacier *Copper Flower* (`copperflower`), Compass Hills isogauss *Flux-Lichen* (`fluxlichen`), and Ancient's Valley heavy-metal *Acid-Yard Slag Fern* (`av_foul_slag_fern`).
- **Living Lighting, Reservoirs & Chronometers**: Gills inhalation-coupled *Throat Lamp* (`lamp`), Throne *Glow Mushrooms* (`glowshroom`), N Highlands *Great Trumpet* 50 L rainwater funnels (`greattrumpet`), and Crater Drylands post-fire *Sword Spire* chronometers (`swordspire`).

---

# Part IV — Botanical Economic Roles, Physical Cargo Props & Production Chains

> [!IMPORTANT]
> Every one of the **1836 wild botanical species** in [botany_census.json](botany_census.json) (via `tools/check_botany.py`) and all **235 cultivated & wild-harvested crops** in `kits/crops/` (via `CROPS.economyOf(id)`) are wired directly to canonical/regional trade goods, physical `res://data/props/trade/*.glb` cargo containers (`godot/krator/item_catalog.gd` + `cargo_amounts.json`), and downstream settlement production chains.

- **Economically Harvestable Wild Flora**: **1836 / 1836 species** yield at least one trade good mapped to a physical `.glb` container (`71` distinct botanical trade-good keys across `57` physical `.glb` props).
- **Runtime Lookup APIs**:
  - **JS Crops Kit**: `CROPS.economyOf(cropOrId)` returns `{ roles, goods, props, chains }` across all **235** records (including Wave 1–11 botanical specialties `pycnandra-sap`, `hearth-wax`, `stone-honey`, `wormwick`, `gallows-cord`, `sundew-mucilage`, `smudge-myrtle`, and `mulberry-paper`).
  - **Godot Runtime**: `KratorItemCatalog.shared().good_prop_id(good)`, `instantiate_good(good)`, `instantiate_cargo(good, amount_kg)`, and `cargo_holds(good)` resolve both the 123 canonical macro trade goods and all **86** `REGIONAL_BIOLOGICAL_GOOD_MAP` plant, fungal, and animal goods.

### Botanical Economic Role Distribution (`biomes/botany_census.json`)

| Economic Role | Species Count | Representative Trade Goods & Physical Cargo `.glb` Containers |
| :--- | :---: | :--- |
| **`medicine-physic`** | **630** | Regional botanical craft & trade chain |
| **`staple-food`** | **432** | Regional botanical craft & trade chain |
| **`fuel-charcoal`** | **354** | Regional botanical craft & trade chain |
| **`timber`** | **350** | Regional botanical craft & trade chain |
| **`fruit-nut`** | **284** | Regional botanical craft & trade chain |
| **`beverage-brew`** | **247** | Regional botanical craft & trade chain |
| **`ecological-keystone`** | **235** | Regional botanical craft & trade chain |
| **`weaving-thatch`** | **233** | Regional botanical craft & trade chain |
| **`fiber-cordage`** | **207** | Regional botanical craft & trade chain |
| **`alchemical-reagent`** | **194** | Regional botanical craft & trade chain |
| **`dye-pigment`** | **174** | Regional botanical craft & trade chain |
| **`resin-lacquer-tar`** | **166** | Regional botanical craft & trade chain |
| **`fodder-browse`** | **128** | Regional botanical craft & trade chain |
| **`oil-crop`** | **114** | Regional botanical craft & trade chain |
| **`sugar-nectar`** | **102** | Regional botanical craft & trade chain |
| **`joinery`** | **88** | Regional botanical craft & trade chain |
| **`narcotic-incense`** | **62** | Regional botanical craft & trade chain |
| **`tannin-bark`** | **62** | Regional botanical craft & trade chain |
| **`phytomining-bio-ore`** | **59** | Regional botanical craft & trade chain |
| **`ship-timber`** | **59** | Regional botanical craft & trade chain |
| **`bowwood-shafts`** | **49** | Regional botanical craft & trade chain |
| **`cloth-spinning`** | **42** | Regional botanical craft & trade chain |
| **`kelp-potash-lime`** | **40** | Regional botanical craft & trade chain |
| **`paper-pulp`** | **18** | Regional botanical craft & trade chain |
| **`rubber-latex`** | **9** | Regional botanical craft & trade chain |
| **`peat-turf`** | **8** | Regional botanical craft & trade chain |
| **`wax-tallow`** | **7** | Regional botanical craft & trade chain |
| **`birch-tar`** | **2** | Regional botanical craft & trade chain |
