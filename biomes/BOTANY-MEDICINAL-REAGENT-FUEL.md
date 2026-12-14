# Krator Comprehensive Biome Survey: Medicinal, Reagent & Fuel Plants

> [!NOTE]
> This survey covers all procedural JS and Godot-elaborated biomes in Krator (`biomes/botany_census.json` + `biomes/godot_native_flora.json`). Across **78 biomes** (1836 total catalogued flora species), **77 biomes** yield **874 distinct species** qualifying as **Medicinal (630)**, **Reagent (133)**, or **Fuel (364)**, including **243 multi-role keystone species**.

## Executive Survey & Architecture

### 1. Tag Architecture
In Krator's biome core (`core/biome/` and `biomes/godot_native_flora.json`), plant harvests and ecological traits are declared through the `HV(...)` helper, typically shaped as:
```javascript
HV(wood, edible, medicinal, notes, fruit)
```
- **`wood`**: Defines structural yield (`'timber'`, `'fibre'`, `'none'`) or combustion properties (`'fuel'`, `'fuel (charcoal)'`, `'firewood'`, `'tinder'`, `'torch resin'`).
- **`edible`**: Array of edible parts (`['fruit']`, `['roasted seed']`, `['sap']`, `[]`).
- **`medicinal`**: Boolean flag (`true` / `false`). When `true`, the plant carries proven medicinal, pharmacological, or wound-dressing value.
- **`notes`**: Contextual lore detailing preparation methods (salves, decoctions, poultices, fever teas, tonics, arrow poisons, drying techniques).
- **`reagent` / `gather` / `fruit`**: Fifth parameter or property indicating alchemical reagents (`'reagent'`), monastic ritual items, or specific harvestables.
- **Crops Kit Integration (`kits/crops/`)**: Utility crops (`reagent`, `fuel`, `medicine`, `dye`) are plain records (`[G data]`) mapped to their native home biomes (`home`, `src`).

### 2. Biome Summary Statistics

| Biome | Total Flora | Qualifying (M/R/F) | Medicinal | Reagent | Fuel | Notable Species & Uses |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| **`abyssal-savannah`** | 32 | **7** | 7 | 1 | 3 | Glass wand (M), Incense tree (M), Rain dragon (F/M), +4 more |
| **`ancientsvalley`** | 14 | **6** | 4 | 1 | 3 | Perched ruin blue-gum (F/M), Acid-yard slag fern (R), Stilled-plaza avenue ginkgo (M), +3 more |
| **`arachnoids`** | 25 | **17** | 16 | 4 | 8 | Ham-Tsek Amber-Bark Pistache (F/M), Basalt-Claw Ledge Pine (F/M), Vitrophyre Glass-Wort Cushion (F/M), +14 more |
| **`arcflow`** | 25 | **23** | 19 | 6 | 7 | Chalcedony Window-Dome (Fenestraria carneliana) (M/R), Auger-Disc Lime-Clover (Trifolium repens kulanevae) (M), Pneumatophore Ruby Tether-Vine (Physophora rubra) (M), +20 more |
| **`arch`** | 39 | **18** | 7 | 3 | 11 | Candelabra araucaria (Araucaria rulei / muelleri) (F), Grey mangrove (Avicennia marina) (F), White-puff maquis shrub (Codia montana) (F), +15 more |
| **`batteredisle`** | 25 | **17** | 11 | 1 | 8 | Palagonite Sea-Arch Spleenwort (M), Salt-Wedge Crater Laurel (F), Coastal Strand Ironwood (F), +14 more |
| **`catch`** | 7 | **6** | 3 | 0 | 5 | Brine lamp (M), Dune shrub (sand juzgun) (F), Fallen poplar wood (F), +3 more |
| **`clivobredos`** | 24 | **8** | 5 | 3 | 1 | Winter cold-breath trap-rosette (Nixtokrateros) (M), Throat comb (M), Lithophagic rock-dissolution terrace skirt (Clivolicos) (R), +5 more |
| **`compasshills`** | 25 | **18** | 13 | 4 | 13 | Weeping-Amber Storax (F/M), Labdanum Cistus Rock-Rose (F/M), Flux-Leaf Compass-Shrub (F/M/R), +15 more |
| **`copperglacier`** | 6 | **1** | 0 | 0 | 1 | Verdigris cushion (F) |
| **`crater-drylands`** | 25 | **9** | 6 | 0 | 5 | Ash broom (F), Red buckwheat (M), Chaparral (F), +6 more |
| **`crook`** | 35 | **22** | 14 | 3 | 9 | Lithistid Basalt Chimney-Sponge (R), Celadon Canopy Cup-Sponge (M), Vardzieti Canyon Yew (Taxus) (M), +19 more |
| **`cut`** | 18 | **7** | 6 | 0 | 1 | Node-mist sundew (M), Notch-spore puffball (M), Culm-chamber bracket (F), +4 more |
| **`dambasins`** | 16 | **6** | 3 | 0 | 5 | Tufa-strand calcite bush (F), Silt-channel Euphrates poplar (F/M), Oxide rebar-moss (F), +3 more |
| **`doubledelta`** | 33 | **16** | 10 | 2 | 5 | Giant Delta Reed-Mace (Typha domingensis) (F), Levee White Spider-Lily (Crinum americanum) (M), Pneumatophore Bellows-Reed (Phragmites follis) (F), +13 more |
| **`drownlands`** | 29 | **14** | 6 | 6 | 8 | Refuge-Crown Candelabra Araucaria (Araucaria rulei) (F), Intertidal Brucite-Aragonite Chimney (M/R), Pneumatophore Grey-Mangrove (Avicennia marina) (F), +11 more |
| **`eastabyss`** | 21 | **3** | 3 | 0 | 2 | Beard oak (F/M), Bell-bark (M), Shelf umbrella-tree (F/M) |
| **`ebadlands`** | 34 | **15** | 15 | 0 | 6 | Quaking aspen (M), Red buckwheat (M), Fremont cottonwood (F/M), +12 more |
| **`ehighlands`** | 28 | **15** | 14 | 0 | 6 | Old man's beard (M), Combed beech (F), Poured cushion (F/M), +12 more |
| **`farside`** | 24 | **5** | 3 | 1 | 3 | Beach morning-glory (M), Spray-rock samphire (R), Wind-sheared strand she-oak (F), +2 more |
| **`firebliss`** | 21 | **7** | 5 | 0 | 2 | Ash tussock (F), Dwarf ash-willow (M), Ash-slope mountain sorrel (M), +4 more |
| **`galvanic`** | 18 | **13** | 3 | 12 | 4 | Brine shunt (F), Cathode tower (R), Compass vane (R), +10 more |
| **`geyser`** | 16 | **5** | 3 | 0 | 4 | Nodding clubmoss (M), Thermal kanuka (F/M), Lodgepole pine (F), +2 more |
| **`gills`** | 9 | **2** | 1 | 0 | 1 | Lime collar (M), Limewood (F) |
| **`godshearth`** | 24 | **11** | 10 | 0 | 2 | Caldera-wall primrose (M), Silica-socked dead hearth (F), Climax caldera hearth-tree (M), +8 more |
| **`godstep`** | 17 | **15** | 11 | 2 | 7 | Basalt-joint sage (F/M), Basalt-lip stonecrop (M), Cinder-slope ephedra (F/M), +12 more |
| **`greatchasm`** | 18 | **11** | 6 | 2 | 4 | Basalt bottle-root (M), Dike-rib silk-tuft (F), Furnace ember-scrub (F), +8 more |
| **`greenstep`** | 18 | **7** | 6 | 0 | 2 | Escargot begonia (M), Cloud-deck rhododendron (F/M), Hanging moss (F), +4 more |
| **`guilin`** | 16 | **6** | 2 | 0 | 4 | Camphor (M), Ring-cupped oak (F), Masson pine (F), +3 more |
| **`hearths`** | 12 | **4** | 3 | 0 | 1 | Hearth tree (M), Dead stalk (F), Still tree (M), +1 more |
| **`highrift`** | 17 | **11** | 5 | 4 | 3 | Amethyst crust (R), Cinnabar velvet (R), Coulee spindle (F), +8 more |
| **`hyperjungle`** | 28 | **12** | 10 | 0 | 5 | Gate baobab (M), Bloodwood (M), Comb tree (M), +9 more |
| **`k-guilin`** | 16 | **6** | 2 | 0 | 4 | Camphor (M), Ring-cupped oak (F), Masson pine (F), +3 more |
| **`korona`** | 24 | **9** | 6 | 4 | 1 | Blood bulbs (M), Butterworts (M), Coin tree (F), +6 more |
| **`labyrinth`** | 20 | **7** | 6 | 0 | 4 | Dung (F), Steppe flowers (M), Gallery willow (M), +4 more |
| **`leucoxene`** | 9 | **8** | 1 | 4 | 3 | Anatase sun-dish (R), Cloud-edge glass fern (M), Kipuka ash-pine (F), +5 more |
| **`loom-chasms`** | 19 | **13** | 5 | 5 | 5 | Anchor-claw holdfast (F), Warm-ash felt cushion (F), Balloon-spore pod (F), +10 more |
| **`matronscoast`** | 19 | **11** | 9 | 4 | 2 | Alkaloid Shield-Fern (Dryopteris saponaria) (M/R), Matrons Twin-Slipper Orchid (Cypripedium matronae) (M), Silver-Trail Velour Moss (Hypnum mucicola) (M), +8 more |
| **`necanyons`** | 16 | **5** | 2 | 0 | 3 | Ember plum (M), Flametip (F), Rimdew (M), +2 more |
| **`neouterwall`** | 17 | **14** | 10 | 2 | 7 | Thermal bladderwort (M), Cauldron umbrella-liverwort (M), Rim cloudberry (M), +11 more |
| **`nhighlands`** | 67 | **32** | 26 | 0 | 19 | Beard lichen (M), Birch (F/M), Black oak (F), +29 more |
| **`nsemiarid`** | 43 | **17** | 14 | 0 | 10 | Wild almond (F/M), Wild apple (F/M), Wild apricot (F/M), +14 more |
| **`nwbay`** | 20 | **11** | 11 | 0 | 2 | Avenue baobab (M), Gate baobab (M), Cinder pine (M), +8 more |
| **`nwlowlands`** | 23 | **8** | 7 | 0 | 4 | Ribbon blue gum (F/M), Crag pine (M), Ghost gum (F/M), +5 more |
| **`nwouterwall`** | 22 | **5** | 3 | 0 | 3 | Larch beard (M), Goldroot (gooldruut) (M), Creeping stone pine (F), +2 more |
| **`oidong`** | 38 | **25** | 23 | 6 | 4 | Bell-pod willow (M/R), Sacred fig (M), Rainbow brackets (M), +22 more |
| **`opalvalley`** | 25 | **11** | 9 | 0 | 2 | Potch-shelf bracket (F), Spray-lace liverwort (M), Prism-ice hyalite pagoda (M), +8 more |
| **`outland-gate`** | 7 | **1** | 0 | 0 | 1 | Outland-Bore river alder (F) |
| **`outlands`** | 35 | **6** | 1 | 2 | 3 | Bone bloom (R), Comb mast (F), Frost puff (F), +3 more |
| **`paintedhighlands`** | 12 | **2** | 2 | 0 | 1 | Painter's brush (M), Plateau sage (F/M) |
| **`rheolith`** | 12 | **1** | 0 | 1 | 0 | Etch-Halo & Selenium Rime (R) |
| **`ricochetpeaks`** | 19 | **15** | 11 | 2 | 4 | Shatter-Scree Rowan (Sorbus suevitica) (M), Erebus Amber Thermophile (Cyanidium fumarolicum) (R), Avalanche Flame-Weed (Chamaenerion impactum) (M), +12 more |
| **`rift`** | 38 | **13** | 9 | 0 | 8 | Rift acacia (F/M), Tree aloe (M), Baobab (M), +10 more |
| **`riftrim`** | 23 | **4** | 2 | 0 | 2 | Reindeer lichen (M), Moor sponge (F), Rimroot (M), +1 more |
| **`ringisles`** | 31 | **13** | 10 | 1 | 6 | Breadfruit (M), Clove (M), Corkwood (a commiphora) (F/M), +10 more |
| **`scablands`** | 17 | **11** | 8 | 2 | 1 | Alkali glasswort (R), Coulee stonecrop (M), Caliche cup-fungus (R), +8 more |
| **`sedesert`** | 38 | **19** | 14 | 0 | 10 | Mountain agave (M), Saltbush (F), Creosote bush (F/M), +16 more |
| **`seouterwall`** | 17 | **12** | 9 | 0 | 8 | Bobby-sock sedge (F), Moraine crowberry (F/M), Goldroot (M), +9 more |
| **`shighlands`** | 36 | **16** | 13 | 0 | 9 | Spiral aloe (M), Coilbark (F), Coil juniper (F/M), +13 more |
| **`shroudhills`** | 23 | **13** | 6 | 9 | 5 | Weeping Rimu-Podocarp (F/M/R), Epiphytic Sky-Berry Heath (F), Matron's Bast-Hibiscus (F), +10 more |
| **`siphon-pits`** | 18 | **7** | 4 | 2 | 2 | Sulfur-wax vent collar (Thiocera crateris) (R), Bellows-root bladder (Pneumatorhiza follis) (M/R), Dwarf blue willow (M), +4 more |
| **`slabfields`** | 16 | **6** | 4 | 0 | 2 | Block lichen (M), Gas-hollow bell (M), Fault-seep coral (M), +3 more |
| **`spiderlake`** | 27 | **17** | 15 | 8 | 5 | Chalcedony Window-Dome (Fenestraria carneliana) (M/R), Pneumatophore Ruby Tether-Vine (Physophora rubra) (M), Bleach-Scar Vanguard Fireweed (Chamaenerion calciphilum) (M), +14 more |
| **`springhollows`** | 25 | **19** | 15 | 8 | 7 | Chalcedony Window-Dome (Fenestraria carneliana) (M/R), Sapphire-Boil Watercress (Nasturtium fontanum) (M), Bleach-Scar Vanguard Fireweed (Chamaenerion calicicola) (M), +16 more |
| **`stalker-gate`** | 7 | **3** | 1 | 0 | 2 | Gate krummholz (F), Vapora rime-fern (M), Boulder shear-cushion (F) |
| **`steaming-seamounts`** | 8 | **3** | 1 | 2 | 0 | Brucite vent-cushion (M), Proton-gradient curtain wall (R), Laze-shoal subtidal kelp (R) |
| **`swbay`** | 26 | **17** | 16 | 1 | 5 | Gate baobab (M), Ring-Sea sea-grape (F/M), Bracket tree (F/M), +14 more |
| **`swhighlands`** | 18 | **2** | 1 | 0 | 1 | Bottle brush (F), Bulb heath (M) |
| **`swlowlands`** | 30 | **21** | 17 | 0 | 13 | Bay laurel (F/M), Tier cedar (M), Coast oak (F/M), +18 more |
| **`swouterwall`** | 18 | **16** | 13 | 4 | 6 | Aufeis Melt-Saxifrage (Saxifraga aufeis) (M), Veil-Drift Bog Heath (Andromeda velata) (M), Hypoxic Rim-Cushion Moss (Grimmia hypoxica) (M), +13 more |
| **`thedome`** | 24 | **22** | 17 | 7 | 6 | Chalcedony Window-Dome (Agatocactus vitreus) (M/R), Pneumatophore Ruby Tether-Vine (Pneumatocystis rubra) (R), Kill-Line Vanguard Fireweed (Chamaenerion calciphilum) (M), +19 more |
| **`throne`** | 89 | **24** | 18 | 0 | 6 | Angel trumpet (M), Withered ash shrub (F), Bone bell (M), +21 more |
| **`tiers`** | 25 | **17** | 13 | 2 | 9 | Bedding-line houseleek (M), Ledge heath (M), Spray-step fern (F/M), +14 more |
| **`twins`** | 18 | **3** | 0 | 0 | 3 | Cinder-cushion (F), Dwarf agate-pine (krummholz) (F), Pyroduct bladder-wort (F) |
| **`veiledmountains`** | 17 | **17** | 14 | 2 | 8 | Writhing Cloud-Oak (Quercus nubigena) (F), Pendulous Veil-Moss (Selaginella pendula) (M), Bolster Maple (Acer bryophorum) (F), +14 more |
| **`wouterwall`** | 18 | **9** | 9 | 0 | 1 | Frost-bench gentian (M), Spiny cushion-tragacanth (F/M), Hayrant ridge-thyme (M), +6 more |
| **`xanadu`** | 66 | **26** | 23 | 0 | 8 | Desert rose (M), Agate pine (F/M), Strawberry tree (F), +23 more |
| **TOTAL (77 biomes)** | **1836** | **874** | **630** | **133** | **364** | *(Full JS + Godot botanical census)* |

---

## Specialized Registries

### Alchemical & Reagent Plants (133 species)
Reagents comprise chemical precipitants, arrow & fish poisons, psychic and dream draughts, UVA-anatase & electrochemical catalysts, flux-reactive siloxanes, and industrial kiln ashes:

| Biome | Species | Key | Reagent Role & Ecological Context |
| :--- | :--- | :--- | :--- |
| **`abyssal-savannah`** | **Rain rose** | `rainrose` | Pink in flower at the end of the dry season. The sap is an arrow poison (a reagent). |
| **`ancientsvalley`** | **Acid-yard slag fern** | `av_foul_slag_fern` | Heavy-metal-accumulator fern colonizing toxic battery-acid pools in the industrial yards; indicator of buried alloy slag. |
| **`arachnoids`** | **Polygon-Rim Cladonia Lichen** | `rimcladonia` | Leached and boiled emergency famine starch for high-rim portage crews; yields warm lichen-gold wool and silk mordant dye. |
| **`arachnoids`** | **Steam-Mist Dendrobium Orchid** | `plumeorchid` | Mucilaginous pseudobulbs steeped into throat-soothing demulcent tonic against sulfur-fumarole mist; fragrant sizing extract for gossamer silk. |
| **`arachnoids`** | **Thermophilic Sinter-Cushion** | `sintermat` | Dried ochre-orange mineral crust ground for antiseptic poultices and warm saffron-ochre pottery slip. |
| **`arachnoids`** | **Tsek-Gompa Basalt-Terrace Saffron** | `gompasaffron` | Crimson stigmas plucked on sunny Tsek-Gompa basalt benches to dye top-grade Golden-Cable and Hum ceremonial silk sashes traded toward Silkhead and Ria. |
| **`arcflow`** | **Chalcedony Window-Dome (Fenestraria carneliana)** | `agate_window` | Clear biogenic chalcedony skylight lenses polished into assay loupes; cooling gel salve treats caustic tufa burns. |
| **`arcflow`** | **Kalju-Selka Serpentine Spleenwort (Asplenium cuneifolium)** | `serpentinespleenwort` | Obligate serpentine-edge crevice fern at Mg/Ca 5.0-7.8; Kulanewa prospectors read its fronds as an ore tell along garnierite contacts. |
| **`arcflow`** | **Musta-Neva Great Sundew (Drosera anglica)** | `nevasundew` | Dewy insectivorous bog rosette digesting midges on nitrogen-poor Sphagnum; mucilage tincture soothes foundry-smoke coughs. |
| **`arcflow`** | **Reactive Arterial Chitin-Web (Haematoplexus strangularis)** | `blood_strangler` | Calcified arterial-red chitin-silica cables harvested along Bleach-Swath and caustic seep seams for acid-proof crucible luting. |
| **`arcflow`** | **Sanguine Flute-Colony (Sanguinitubus ophioliticus)** | `carnelian_organpipe` | Calcined nickel-rich silica-chitin tubes ground into refractory crucible grog and nickel bio-ore indicator. |
| **`arcflow`** | **Valgekivi Kaarum Dyer-Woad (Isatis tinctoria)** | `kulanewawoad` | Fermented rosette leaves yield fast Kaarum-blue indigo dye for Kulanewa syndicate woollens and antiseptic wound-wash. |
| **`arch`** | **Curtain** | `curtain` | Nothing eats a curtain but the seam wader, which grazes its hem. Its black face, dried, is an iron-nickel sulphide reagent. |
| **`arch`** | **Shoal kombu kelp (Ecklonia / Macrocystis)** | `arkelp` | Stipes and blades burned in shore kilns for potash-soda kelp ash mortar, glass flux and marine soap. |
| **`arch`** | **Ultramafic sundew (Drosera neocaledonica)** | `ardrosera` | Mucilaginous sundew extract used as a soothing cough physic. |
| **`batteredisle`** | **Emerald-Sap Nickel Shrub** | `nickelphyllanthus` | Hyperaccumulates >12% nickel in vivid emerald phloem; calcined into bio-ore ash reagent for nickel-steel. |
| **`clivobredos`** | **Lithophagic rock-dissolution terrace skirt (Clivolicos)** | `etchskirt` | Acid-secreting basal holdfast skirt etching horizontal rimstone benches into limestone scarp faces; scraped for stone-etching acid paste. |
| **`clivobredos`** | **Noon-updraft spore-turret rosette (Anatlocoros)** | `sporerim` | Exhale-lip ballistic spore rosette firing dry flash-powder spore puffs into peak afternoon thermal updrafts. |
| **`clivobredos`** | **Plume-vane (Venosaglos)** | `sporesail` | Split chitinous vane ribs woven into windproof pack-baskets (Venosaglos); trapped spore-meal used as alchemical reagent flux. |
| **`compasshills`** | **Flux-Leaf Compass-Shrub** | `compassbush` | Aromatic mastic-like resin chewed by delvers; calcined iron-rich leaf ash ground into fine magnetic-ink pigment and reagent. |
| **`compasshills`** | **Magnetite-Crevice Spleenwort** | `magnetitespleenwort` | Calcined iron-chelating frond ash yields fine magnetic rouge reagent for polishing bronze mirrors and Pioneer compass jewel-bearings; high-field lodestone indicator. |
| **`compasshills`** | **Red-Berry Cuesta Juniper** | `cuestajuniper` | Fragrant rot-proof survey-stake wood and spiced berry extract. |
| **`compasshills`** | **Tor-Edge Ferro-Moss** | `ferrotuft` | Brushed with tin-bronze combs to harvest pure single-domain magnetite sand for hourglasses and compass fluid reagent. |
| **`crook`** | **Burnished Skarn-Cedar** | `rustcedar` | Iron-hard waterwheel-axle timber; shed metallic bark scales smelted as bio-ore indicator flux. |
| **`crook`** | **Lithistid Basalt Chimney-Sponge** | `basaltchimney` | Ground siliceous desma-grit used as abrasive paste for nephrite wire saws; alchemical reagent. |
| **`crook`** | **Porcelain-Margin Jade-Fern** | `skarnfern` | Prospector indicator for nephrite-jade lenses; calcined fronds yield white porcelain-glaze flux reagent. |
| **`doubledelta`** | **Great Chimney-Sponge (Oscularia turris)** | `chimneysponge` | Cut outer spongin-felt cured as surgical dressings, shock-absorbing brigandine padding, water filters, and reagent silica-ash. |
| **`doubledelta`** | **Venus-Lattice Tower (Euplectella riaensis)** | `glassbasket` | Calcined spicule-glass cullet reagent for optical lantern glassmaking and fine polishing powder. |
| **`drownlands`** | **Alkaliphile Brucite-Rim Shelf** | `limeshelf` | Calcined into pure slaked lime mortar and flux reagent. |
| **`drownlands`** | **Intertidal Brucite-Aragonite Chimney** | `brucitestack` | Natural pH-11 pool water used by Ark-Wards to saponify whale-oil soap and degrease Paktong castings; soft brucite chalk reagent. |
| **`drownlands`** | **Jade-Phloem Nickel Shrub (Phyllanthus balgooyi)** | `skerryphyllanthus` | Coppiced ultramafic hyperaccumulator calcined into 16% nickel-oxide bio-ore ash reagent for Paktong charges. |
| **`drownlands`** | **Libration Visor Rock-Oyster (Saccostrea librata)** | `skerryoyster` | Harvested at low libration water; shells calcined in shore clamps for hydraulic limewash and flux. |
| **`drownlands`** | **Ochre-Turquoise Shoal Bioherm (Spongocorallum aestuarium)** | `spongecoral` | Elastic hull-caulking sponge and calcined lime-silica flux reagent. |
| **`drownlands`** | **Tethered Buoy-Kelp (Macrocystis ancoratum)** | `shoalkelp` | Burned for potash-iodine ash reagent and boiled with alkaline spring water into salt-lathering marine soap. |
| **`farside`** | **Spray-rock samphire** | `rocksali` | crisp aromatic shoots pickled in brine; autumn stems burned for soda flux |
| **`galvanic`** | **Cathode tower** | `cathodetower` | Dense bronze-black magnetite and goethite chimney segments sawn into corrosion-proof electrolytic anodes and assaying touchstones. |
| **`galvanic`** | **Compass vane** | `compassvane` | Aligned single-domain greigite keel ribs prized by Rift surveyors as lodestone compass needles and magnetic prospecting indicators. |
| **`galvanic`** | **Copper plume** | `copperplume` | Peacock-tarnished bornite and chalcopyrite gill tufts calcined as a copper bio-ore indicator and iridescent green-violet glaze colorant. |
| **`galvanic`** | **Gossan seep collar** | `gossanseep` | Iridescent turgite and specular-hematite collars tracing the exact water-table sulfide contact for prospectors and ground into polishing rouge. |
| **`galvanic`** | **Greigite sponge** | `greigitesponge` | Knotted magnetic iron-sulfide skeletons dried as heavy-metal-sorbing filter sponges and catalytic reactor beds. |
| **`galvanic`** | **Ion bladder** | `ionbladder` | Selective proton-exchange bladder membranes cured as osmotic dialysis skins, battery separators, and caustic-burn poultice wraps. |
| **`galvanic`** | **Sphalerite web** | `sphaleriteweb` | Cross-linked sulfur-amber insulating resin melted into acid-proof caulking varnish and dielectric coil sealant. |
| **`galvanic`** | **Store jar** | `jar` | Mixed-valence magnetite-slurry bladders tapped for wet-cell capacitor electrolyte reagent; a cut sac bleeds rust and gives a 0.4 V tingle. |
| **`galvanic`** | **Sulfur chimney** | `sulfurchimney` | Sublimed flower-of-sulfur vent collars gathered for acid distillation reagent, vulcanising flux, and antiparasitic skin salve. |
| **`galvanic`** | **Sulfur runner** | `runner` | Dead elemental-sulfur sheaths stripped cleanly from the mud as battery-grade sulfur reagent and blue-burning tinder. |
| **`galvanic`** | **Vitriol mat** | `vitriolmat` | Excreted blue chalcanthite and white goslarite salt crust scraped as antiseptic wound wash, hide-currying mordant, and copper-blue pigment. |
| **`galvanic`** | **Wire crust** | `crust` | Scraped iron-zinc sulfide contact crust roasted as a smelting flux reagent and matte-black ceramic stain. |
| **`godstep`** | **Palagonite glass-crust** | `endolith` | Vivid tangerine-orange endolithic crust colonizing weathered palagonite rinds (PLAN.md section 3); harvested for permanent mineral paint and alchemical flux. |
| **`godstep`** | **Silt-pan glasswort** | `glasswort` | Jointed crimson-tipped fleshy stems along damp playa margins; crisp pickled shoots supply winter salt and its ash fluxes titanium glass. |
| **`greatchasm`** | **Abyssal salt-tuft** | `salttuft` | Jointed halophytic shoots thriving at 1.86 atm in the Deep's komatiite salt hollows; gathered for trail salt and potash flux. |
| **`greatchasm`** | **Furnace scale-crust** | `furnacescale` | Dark bronze overlapping heat-shielding plates hugging the blistering komatiite floor; dried as sun-visor scales and mineral flux. |
| **`highrift`** | **Amethyst crust** | `amethystcrust` | Violet-edged crust scraped for royal-purple dye and used by prospectors as an epithermal silver-vein indicator. |
| **`highrift`** | **Cinnabar velvet** | `cinnabarmoss` | Crimson mineral moss; dried mats give vermilion pigment and ore-vein prospecting indicators. |
| **`highrift`** | **Sinter cup** | `sintercup` | Dried chalices hold water as travel cups; their mineral crust yields white silica abrasive powder. |
| **`highrift`** | **Sulfur crown** | `sulfurcrown` | Sulfur-encrusted funnels harvested as alchemical flux and gunpowder reagent; caustic when fresh. |
| **`korona`** | **Canopy drop-noose gallows-vine** | `gallows_vine` | Tier 4 suspended Plant-Hell bell trailing six adhesive fishing drop-lines; reeled for high-tensile snare cord. |
| **`korona`** | **Lace fan tree** | `lacefan` | A fungus-tree of the dim wet gorge: a twisted dark bole and tiers of translucent peach lace fans that glow at dusk. The dried fan is a reagent (a stimulant; a tonic in small doses). |
| **`korona`** | **Mycotoxin blister-puff mortar** | `sporecannon` | Tier 3 pressurized puff-calyx trio firing blinding mycotoxin clouds; milked into blister_spore_powder alchemical reagent. |
| **`korona`** | **Rainbow fan** | `rainbowfan` | THE REAGENT: a pleated fan rosette in the pavement's soil pockets, each plant one colour family (crimson, lime, teal, blue, gold, mint, cream, navy, black-red) and no two alike. The dried blades are the apothecaries' dyes and reagents; a crimson one is worth a season's climb. Grows only where the summit holds a little silt, never on the bare rock. |
| **`leucoxene`** | **Anatase sun-dish** | `dish` | Dead-level zenith-facing fungoid bowl coated in nanocrystalline iron-doped TiO2 anatase; photoreduces N2 to NH3 under morning UVA frost-melt, scraped for titanium-white pigment and ammonium-nitrate saltpeter. |
| **`leucoxene`** | **Leucoxene paper-crust** | `paper` | Chalk-white pioneer TiO2 rind etching >30-year ilmenite/palagonite flows; scraped for permanent titanium-white paint pigment. |
| **`leucoxene`** | **Rille-wall anatase shelf** | `shelf` | Cantilevered horizontal anatase bracket projecting from steep basalt rille walls to catch zenith UVA. |
| **`leucoxene`** | **Veteran anatase sun-table** | `table` | 2-4 m centuries-old pedestal anatase table surrounded by a sterile black H2O2 peroxide collar and a 15 m downhill saltpeter-and-green tail. |
| **`loom-chasms`** | **Dew-comb** | `dewcomb` | Paired chitinous-fungoid mist-harvester combs perched upright on windward cables and canyon rims, condensing night katabatic fog into alchemical distillate. |
| **`loom-chasms`** | **Halophyte glass-reed** | `glassreed` | Jointed silica-and-halite-armoured translucent reeds along brine-pool seepage aprons and playa margins; burned for soda-ash glassmaking flux. |
| **`loom-chasms`** | **Living brine-mat** | `brinemat` | Rimmed stromatolitic sheets of halophilic archaea in fiery Danakil carmine, saffron and burnt orange ringing hypersaline brine pools; grazed by halite sifters and used as a salt-curing reagent. |
| **`loom-chasms`** | **Mirabilite rim-cushion** | `mirabilitecush` | Hemispherical frosted-ochre bitter-salt cushions studding raised brine-pool rims; yields Glauber's salt crystals for glass flux, dye mordant and physic. |
| **`loom-chasms`** | **Slot crypt-cup** | `cryptcup` | Pale violet bone-rimmed funnel cups carpeting sunless 100-300 m basalt slot bottoms and damp canyon heads; enzyme liquor serves as a hide-bating alchemical reagent. |
| **`matronscoast`** | **Alkaloid Shield-Fern (Dryopteris saponaria)** | `bitterfern` | Boiled saponin frond-wash repels leeches and Shroud-Ants along inland border trails. |
| **`matronscoast`** | **Intertidal Glass-Samphire (Salicornia radulivora)** | `wracksamphire` | Crisp pickled coastal greens; dried ash supplies soda flux for coastal glassmaking and soap. |
| **`matronscoast`** | **Pearl-Rim Shelf Fungus (Trametes margarita)** | `nacrebracket` | Dried punk layer carries slow-burning kiln embers in driving rain; powdered bracket yields pearlescent pigment. |
| **`matronscoast`** | **Rasped Landkelp Holdfast (Macrocystis abrasa)** | `velvetkelp_stub` | Cropped holdfasts burned for potash, soda, and iodine reagent along the southern kelp frontier. |
| **`neouterwall`** | **Cauldron bracken** | `steambracken` | Waist-high coarse bracken carpeting steam-warmed grove clearings; burned autumn fronds supply high-potash ash for soap and glass flux. |
| **`neouterwall`** | **Steam clubmoss** | `steamclubmoss` | Trailing golden-green clubmoss on warm mossy floor; resinous spores ignite cleanly as tinder or reagent and dust weeping wounds cleanly. |
| **`oidong`** | **Bell-pod willow** | `bellpod` | The beads are eaten fresh or dried like raisins; the coral bells, dried, are the monks' sleeping draught and a reagent of their stillness rites: never more than one. |
| **`oidong`** | **Camphor laurel** | `camphor` | Camphor: the wood is steamed for its crystals, the monks' liniment and a reagent that clears the head. |
| **`oidong`** | **Iridescent water lily** | `lily` | A lily of no fixed colour: violet, blue, rose and gold shift across it as the eye moves. Its root is a dream reagent, steeped. |
| **`oidong`** | **Peyote buttons** | `peyote` | Pale blue-green buttons flush with the gravel, a pink flower in the crown of each; dried, the monks' seeing reagent, taken on the flats at dawn. |
| **`oidong`** | **Sky poppy** | `poppy` | A powder-blue poppy on the slopes; its seed is a sleeping draught and a reagent of the stillness rites, and its leaves are the vat the Order's blue is dyed in. |
| **`oidong`** | **Valley ginseng** | `ginseng` | A whorl of five leaflets and a cluster of coral berries over a man-shaped root: the monks' tonic and reagent, dug after seven years. |
| **`outlands`** | **Bone bloom** | `bonebloom` | Solitary carrion-feeding pale cap of the dry plains; yields a bitter alchemical reagent. |
| **`outlands`** | **Salt fan** | `saltfan` | Desalinating pump-and-breeder fan scraped for clean table salt and curing reagent. |
| **`rheolith`** | **Etch-Halo & Selenium Rime** | `etchhalo` | Diagnostic surface tell of subsurface Flux-Creeper grazing and imminent blowout. |
| **`ricochetpeaks`** | **Erebus Amber Thermophile (Cyanidium fumarolicum)** | `chimney_alga` | Scraped thermophile crust yields heat-stable saffron pigment and sulfur-fixing alchemical reagent. |
| **`ricochetpeaks`** | **Meteoric Bell-Heath (Calluna meteoritica)** | `nickel_heather` | Calcined metallic-blue bells yield cobalt-nickel ceramic glaze flux and mark buried meteoric iron. |
| **`ringisles`** | **Mango** | `mango` | Eaten green with salt and ripe from the tree; the bark is a remedy for the flux. |
| **`scablands`** | **Alkali glasswort** | `alkalicrust` | Jointed crimson-tipped succulent ringing the plunge lake's white alkali rim; salty shoots eaten pickled, ash yields soda flux. |
| **`scablands`** | **Caliche cup-fungus** | `calichecup` | Chalk-rimmed earthen cups fruiting in damp silt cracks under erratic boulders; spore powder used as pale mineral paint binder. |
| **`shroudhills`** | **Bearded Mist-Usnea** | `shroudlichen` | silver-celadon antibiotic beard-lichen and cloud-moss skeins combing fog from Root-Hammock cables and emergent boughs |
| **`shroudhills`** | **Calming Smudge-Myrtle** | `shroud_myrtle_smudge` | medicinal balm and aromatic insect-calming smudge-resin burned in Yonni trail braziers |
| **`shroudhills`** | **Myrmecophyte Drum-Gall** | `shroud_drum_gall` | alchemical saltpeter reagent crust precipitated below ant-colony refuse vaults and tannin gall rind |
| **`shroudhills`** | **Ravine Giant Rain-Rhubarb** | `giantleaf` | umbrella-wide pleated rain-catching leaves along cobble torrents; rootstocks yield black-brown net tannin |
| **`shroudhills`** | **Saffron Spine-Puya** | `saffroncloak` | spiny golden-saffron lithophyte rosettes on sun-struck granite Cloak-Tor ribs yielding warm yellow dye lake |
| **`shroudhills`** | **Silver Mist-Sundew Curtain** | `shroud_dew_strand` | wound-sealing mucilage sizing and surgical glue |
| **`shroudhills`** | **Tor Midge-Butterwort** | `torbutterwort` | glistening chartreuse-and-violet mucilage rosettes on wet Cloak-Tor seepage cracks that soothe burns |
| **`shroudhills`** | **Weeping Amber-Kauri** | `shroud_amber_kauri` | spar timber and golden weeping amber resin stalactites for caulking and varnish |
| **`shroudhills`** | **Weeping Rimu-Podocarp** | `amberpodocarp` | pendulous bronze-green rimu cloud podocarp trailing weeping foliage curtains and antiseptic resin |
| **`siphon-pits`** | **Bellows-root bladder (Pneumatorhiza follis)** | `bellowsroot` | Cured pneumatic bladders stitched into smithy bellows and airtight reagent flasks; bitter root sap brewed as a chest physic. |
| **`siphon-pits`** | **Sulfur-wax vent collar (Thiocera crateris)** | `acidventcollar` | Scraped sulfur-wax rind refined as an alchemical reagent, vulcanizing flux and yellow ochre pigment. |
| **`spiderlake`** | **Calming Smudge Cliff-Fern (Polypodium porphyriticum)** | `porphyryfern` | Dried golden spore-fronds burned with smudge-myrtle in silk-wright smudge-pots to calm colonies peacefully into brood-domes; alchemical reagent. |
| **`spiderlake`** | **Chalcedony Window-Dome (Fenestraria carneliana)** | `agate_window` | Clear biogenic chalcedony skylight lenses polished into silk-thread inspection loupes; cooling sub-lens gel treats sinter burns. |
| **`spiderlake`** | **Hum-Ria Smudge Bog-Myrtle (Myrica sericifera)** | `silkbogmyrtle` | Canonical Hum-Ria smudge-myrtle burned with cliff-fern spores to calm Arachneapolita spiders during live 6-day silk harvest; anoints northern scouts against shroud-ants. |
| **`spiderlake`** | **Reactive Chitin-Web (Myceliophaga sanguinea)** | `blood_strangler` | Calcified arterial-red chitin-web cables boiled with alum into rot-proof piling wash and dielectric coil-varnish flux; alchemical reagent. |
| **`spiderlake`** | **Sanguine Flute-Colony (Sanguinitubus ejecticus)** | `carnelian_organpipe` | Calcined silica-chitin chimney tubes ground into refractory porcelain kiln grog and high-heat assay crucibles; alchemical reagent. |
| **`spiderlake`** | **Snare-Mouth Fen Pitcher (Sarracenia sericea)** | `silkfenpitcher` | Enzymatic pitcher fluid used as a mild spot-cleanser for raw gossamer bolts; alchemical reagent. |
| **`spiderlake`** | **Warm-Seep Great Sundew (Drosera thermarum)** | `fensundew` | Mucilaginous ruby dew-drops boiled into soothing cough-balm and luminous sizing glaze for fine gossamer warp threads; alchemical reagent. |
| **`spiderlake`** | **Weeping Ria-Amber Sweetgum (Liquidambar lacrymans)** | `weepingliquidambar` | Tapped golden ria-amber resin seals Cloud-Fleece palace roofs, varnishes Pioneer telegraph coils, and scents Court of the Amber Seal wax; alchemical reagent. |
| **`springhollows`** | **Bleach-Edge Strangler-Creeper (Liana & Retinol-Plum Front)** | `stranglervine` | Bitter alkaloid bark extract used as pest-repellent varnish and tough bast cordage. |
| **`springhollows`** | **Chalcedony Window-Dome (Fenestraria carneliana)** | `agate_window` | Clear biogenic chalcedony skylight lenses polished into Pioneer survey loupes; inner gel cools chemical burns. |
| **`springhollows`** | **Fenestre Phreatic Glow-Mushroom (Mycena cyanophreatica)** | `fenestreglowmush` | Cold-light subterranean lantern phosphor and soothing cave-damp poultice grown in tube_ozarks_15 dark beds. |
| **`springhollows`** | **High-Ria Terraced Whorl-Olive (Olea verticillata)** | `whorlolive` | Pressed golden culinary and lamp oil; dense burled heartwood turned for Pioneer flux-compass housings. |
| **`springhollows`** | **Reactive Chitin-Web (Haematoplexus calcificans)** | `blood_strangler` | Calcified arterial-red chitin cables harvested along Bleach-Scar seams as acid-resistant lashing. |
| **`springhollows`** | **Sanguine Flute-Colony (Sanguinitubus porphyriticus)** | `carnelian_organpipe` | Calcined fluted silica-chitin chimneys ground into refractory Calamine Brass crucible grog. |
| **`springhollows`** | **Twilight Calcifying Glow-Curtain (Bryofungus stalactiticus)** | `tufabryum` | Porous light tufa-stone sawn for acoustic vaulting; glowing mucilage salve and alchemical reagent. |
| **`springhollows`** | **Weeping-Amber Karst Storax (Liquidambar lachrymans)** | `weepingamberstorax` | Exudes electrostatic golden ria-amber resin prized by Pioneer Sap-Breakers for dielectric coil-varnish and Seal-Bank wax. |
| **`steaming-seamounts`** | **Laze-shoal subtidal kelp** | `shoalkelp` | Macrotidal kelp forest anchoring steaming seamount shoals; burned for potash and iodine. |
| **`steaming-seamounts`** | **Proton-gradient curtain wall** | `curtain_frond` | Chemolithotrophic living wall spanning pH 2.4 acid solfatara and pH 11.5 serpentinite confluences; black Fe-Ni sulfide crust on one face, white brucite on the other. |
| **`swbay`** | **Karst ribbon-weed** | `springstrap` | Emerald ribbon-tufts waving in clear carbonate spring runs and river riffles. Dried straps weave springy sleeping mats; calcified ash serves as lime flux. 0.4-1.1 m. |
| **`swouterwall`** | **Bellows Cushion / Air-Dome (Pulmonaria altissima)** | `lungcushion` | High-pass Dalab couriers press damp breathing cloths over sunlit domes to inhale warm ~28% O2 air; dried leaves brew high-altitude respiratory tea. |
| **`swouterwall`** | **Cobalt-Sky Frost Lichen (Rhizocarpon altissimum)** | `rime_crust` | Slow-growing lichenometry marker used by Dalab surveyors to gauge rockfall age; yields yellow-green mineral dye. |
| **`swouterwall`** | **Hyper-UV Hematite Lichen (Haematomma hyperboreum)** | `sunblood_crust` | Ground hematite-rich thallus mixed with ibex tallow into a crimson high-altitude UV-screen salve and fast rust dye. |
| **`swouterwall`** | **Pass-Scree Ice-Poppy (Papaver trigemini)** | `trigemini_poppy` | Mild sedative seed-capsule infusion eases altitude headache and frostbite pain at Trigemini way-cairns. |
| **`thedome`** | **Chalcedony Window-Dome (Agatocactus vitreus)** | `agate_window` | Biogenic clear chalcedony skylight caps polished by Upper Ria technicians into magnifier lenses; sub-lens Erythrophyll gel salves windburn. |
| **`thedome`** | **Pleated Carnelian Lattice-Fan (Erythraveila fenestrata)** | `erythra_veil` | Fenestrated carnelian Erythrophyll lattice ground into lightfast vermilion-crimson mineral lake pigment and optical filter plates. |
| **`thedome`** | **Pneumatophore Ruby Tether-Vine (Pneumatocystis rubra)** | `bladder_tether` | Sinewy rust-black chitinous tether tendons cured into high-tensile hoist cordage; ruby bladders varnished for survey floats. |
| **`thedome`** | **Reactive Chitin-Web (Myceliophaga sanguinea)** | `blood_strangler` | Calcifying arterial-red mycelial cables boiled with potash by Sap-Breakers for waterproof dielectric coil-varnish and sealant. |
| **`thedome`** | **Sanguine Flute-Colony (Sanguinitubus organum)** | `carnelian_organpipe` | Calcified crimson silica-chitin flute tubes sawn by Pioneer Sap-Breakers into acid-proof condensers; spore ash used as ceramic flux. |
| **`thedome`** | **Singing-Slab Staghorn Clubmoss (Lycopodium lithophonicum)** | `staghornclubmoss` | Golden flash-spores dusted across hollow A-tent lithophone slabs by Ria acousticians to trace Chladni resonance nodes, and used as waterproof powder. |
| **`thedome`** | **Weeping Ria-Amber Larch (Larix succinifera)** | `weepingamberlarch` | Exudes golden ria-amber resin prized by the Court of the Amber Seal for seal-lacquer, dielectric coil-varnish, and wound balsam. |
| **`tiers`** | **Rimstone butterwort** | `tufarosette` | A sticky chartreuse rosette of the step-moss tufa dams, stacked three crowns high in lime-rimmed cups that trap midges and curdle warm milk into junket. Wound-salve and rennet reagent. 0.12-0.3 m. |
| **`tiers`** | **Step moss** | `stepmoss` | Lays down lime as it grows, building rimstone dams and little pools down every wet line: the Tiers in miniature. Lime (a reagent, proposed). |
| **`veiledmountains`** | **Crimson Crown-Chalice (Vrieseomorpha purpurea)** | `crimsonchalice` | Prized Timpar-Kuran crimson-magenta structural dye, antiseptic tank-gel, and clean aerial rainwater high above valley mud. |
| **`veiledmountains`** | **Mire Spore-Column (Lycopodiella colossea)** | `sporespike` | Water-repellent golden flash-spore dust cast onto irori hearth coals by Timpar-Kuran shamans for raid-signals; silica stems scour wood. |

### Multi-Role Keystone Plants (243 species)
Species simultaneously providing multiple survival utilities (Medicinal, Fuel, and/or Reagent):

| Biome | Species | Key | Roles | Yield & Application Profile |
| :--- | :--- | :--- | :--- | :--- |
| **`abyssal-savannah`** | **Rain dragon** | `raindragon` | **Fuel, Medicinal** | Wood: `timber`. Dragon's blood: a red resin, dye and varnish (proposed: Talia's trade). |
| **`abyssal-savannah`** | **Rain rose** | `rainrose` | **Medicinal, Reagent** | Wood: `none`. Pink in flower at the end of the dry season. The sap is an arrow poison (a reagent). |
| **`abyssal-savannah`** | **Shelf umbrella-tree** | `umbrella` | **Fuel, Medicinal** | Wood: `light timber, fuel, thorn fencing`. A bark tea for the gut (as in the eastern abyss); the gum that weeps from the bark is a glue and a paint binder (kits/crops umbrella-gum). |
| **`abyssal-savannah`** | **Umbrella thorn** | `thorn` | **Fuel, Medicinal** | Wood: `fuel, fencing (the thorny boughs)`. The flat-topped thorn of the open savannah, at the dense air's size. The pods feed the herds; the gum is a sweet. |
| **`ancientsvalley`** | **Flooded-viaduct paperbark** | `av_viaduct_paperbark` | **Fuel, Medicinal** | Wood: `fuel, tinder bark`. Colonizes waterlogged guideway channels; papery bark strips serve as dry tinder and antiseptic wrap. |
| **`ancientsvalley`** | **Perched ruin blue-gum** | `av_bluegum_shelf` | **Fuel, Medicinal** | Wood: `timber, fuel`. Feral blue-gum rooted on ruined skyscraper setbacks; purple-tinted leaves yield antiseptic eucalyptus oil. |
| **`arachnoids`** | **Basalt-Claw Ledge Pine** | `columnarpine` | **Fuel, Medicinal** | Wood: `timber, resin`. Resinous rot-proof bridge-deck planking and pitch torches. |
| **`arachnoids`** | **Ham-Tsek Amber-Bark Pistache** | `amberpistache` | **Fuel, Medicinal** | Wood: `timber, resin`. Fissured golden-amber bark bleeds clear mastic-amber lacquer traded down Ham-Tsek to Silkhead and the Court of the Amber Seal in Ria Sound for sealing silk chests and Pioneer dielectric coils. |
| **`arachnoids`** | **Mist-Bench Canyon Tea** | `mistcanyontea` | **Fuel, Medicinal** | Wood: `fuel`. Shade-sweetened canyon-mist leaf flushes bricked into Hum caravan tea for the Ham-Tsek to Silkhead and Upper Ria silk road; astringent wash. |
| **`arachnoids`** | **Polygon-Rim Cladonia Lichen** | `rimcladonia` | **Medicinal, Reagent** | Wood: `none`. Leached and boiled emergency famine starch for high-rim portage crews; yields warm lichen-gold wool and silk mordant dye. |
| **`arachnoids`** | **Radial Spoke-Dike Juniper** | `spokedikejuniper` | **Fuel, Medicinal** | Wood: `carving, fuel`. Rot-proof aromatic heartwood carved into Hum cliff-stair pegs and cable cleats; resinous smudge-smoke calms Tsek-Ma bridge-spiders during hawser maintenance. |
| **`arachnoids`** | **Snowbed Prostrate Dwarf-Birch** | `snowbeddwarfbirch` | **Fuel, Medicinal** | Wood: `fuel, tannin`. Oil-rich papery bark curls ignite even in thin 0.88 atm sleet at high-rim cairn braziers; astringent twig decoction. |
| **`arachnoids`** | **Steam-Mist Dendrobium Orchid** | `plumeorchid` | **Medicinal, Reagent** | Wood: `none`. Mucilaginous pseudobulbs steeped into throat-soothing demulcent tonic against sulfur-fumarole mist; fragrant sizing extract for gossamer silk. |
| **`arachnoids`** | **Thermophilic Sinter-Cushion** | `sintermat` | **Medicinal, Reagent** | Wood: `none`. Dried ochre-orange mineral crust ground for antiseptic poultices and warm saffron-ochre pottery slip. |
| **`arachnoids`** | **Tsek-Gompa Basalt-Terrace Saffron** | `gompasaffron` | **Medicinal, Reagent** | Wood: `none`. Crimson stigmas plucked on sunny Tsek-Gompa basalt benches to dye top-grade Golden-Cable and Hum ceremonial silk sashes traded toward Silkhead and Ria. |
| **`arachnoids`** | **Updraft-Flagged Rim Pine-Juniper** | `rimkrummholz` | **Fuel, Medicinal** | Wood: `fuel`. Dense twisted root-wood burned in high-pass cairn braziers; aromatic juniper-like berries. |
| **`arachnoids`** | **Vitrophyre Glass-Wort Cushion** | `frostcushion` | **Fuel, Medicinal** | Wood: `fuel`. Dried resinous turf blocks burned on treeless alpine portages; febrifuge tea. |
| **`arcflow`** | **Bog-Iron Black Alder (Alnus ferrifera)** | `mustaalder` | **Fuel, Medicinal** | Wood: `timber, charcoal`. Rot-proof submerged wharf piling timber, tannin bark for fishnets, and clean low-sulfur charcoal for sampo nickel-steel smelting. |
| **`arcflow`** | **Chalcedony Window-Dome (Fenestraria carneliana)** | `agate_window` | **Medicinal, Reagent** | Wood: `none`. Clear biogenic chalcedony skylight lenses polished into assay loupes; cooling gel salve treats caustic tufa burns. |
| **`arcflow`** | **Helme-Koski Goat-Willow (Salix caprea borealis)** | `goatwillow` | **Fuel, Medicinal** | Wood: `wicker, charcoal`. Supple flood-bank withies woven into raha-maak ore-washing baskets and eel traps; bark tannin cures river-otter pelts. |
| **`arcflow`** | **Kalju-Selka Serpentine Spleenwort (Asplenium cuneifolium)** | `serpentinespleenwort` | **Medicinal, Reagent** | Wood: `none`. Obligate serpentine-edge crevice fern at Mg/Ca 5.0-7.8; Kulanewa prospectors read its fronds as an ore tell along garnierite contacts. |
| **`arcflow`** | **Kulaneva Silver-Birch (Betula kulanevensis)** | `nevabirch` | **Fuel, Medicinal** | Wood: `timber, fuel`. Peeling white bark yields Kulanewa tohu-kiri remittance-draft scroll paper and waterproof birch-tar caulk; spring sap tapped for tonic. |
| **`arcflow`** | **Musta-Neva Great Sundew (Drosera anglica)** | `nevasundew` | **Medicinal, Reagent** | Wood: `none`. Dewy insectivorous bog rosette digesting midges on nitrogen-poor Sphagnum; mucilage tincture soothes foundry-smoke coughs. |
| **`arcflow`** | **Musta-Neva Sweet-Gale (Myrica gale)** | `sweetgale` | **Fuel, Medicinal** | Wood: `fuel`. Aromatic resin-dotted leaves bitter Kulanewa gruit ale, repel bog midges, and yield golden-tan leather dye and tannin. |
| **`arcflow`** | **Valgekivi Alvar Juniper (Juniperus communis klintensis)** | `klintjuniper` | **Fuel, Medicinal** | Wood: `carving, fuel`. Fragrant rot-proof heartwood joined into Kulanewa butter-staves and tankards; resinous cones spice sahti ale and smoke fish. |
| **`arcflow`** | **Valgekivi Kaarum Dyer-Woad (Isatis tinctoria)** | `kulanewawoad` | **Medicinal, Reagent** | Wood: `none`. Fermented rosette leaves yield fast Kaarum-blue indigo dye for Kulanewa syndicate woollens and antiseptic wound-wash. |
| **`arch`** | **Niaouli paperbark (Melaleuca quinquenervia)** | `arpaperbark` | **Fuel, Medicinal** | Wood: `bark sheet (caulking and roof lining), fuel`. Layered waterproof paperbark stripped in sheets for hull seam caulking and under-thatch roof lining; aromatic leaf oil. |
| **`arch`** | **Shoal kombu kelp (Ecklonia / Macrocystis)** | `arkelp` | **Medicinal, Reagent** | Wood: `none`. Stipes and blades burned in shore kilns for potash-soda kelp ash mortar, glass flux and marine soap. |
| **`arch`** | **Ultramafic sundew (Drosera neocaledonica)** | `ardrosera` | **Medicinal, Reagent** | Wood: `none`. Mucilaginous sundew extract used as a soothing cough physic. |
| **`batteredisle`** | **Emerald-Sap Nickel Shrub** | `nickelphyllanthus` | **Fuel, Reagent** | Wood: `fuel`. Hyperaccumulates >12% nickel in vivid emerald phloem; calcined into bio-ore ash reagent for nickel-steel. |
| **`batteredisle`** | **Garnierite Cinder-Scrub** | `nickelmyrtle` | **Fuel, Medicinal** | Wood: `fuel`. Hyperaccumulates nickel on olivine-scoria; calcined ash enriches nickel-steel crucible charges. |
| **`batteredisle`** | **Leeward Sea-Tamanu** | `seatamanu` | **Fuel, Medicinal** | Wood: `timber (ship-ribs), knees, carving, resin`. Crooked interlocking-grain coastal hardwood prized for smuggler lugger ribs and knees; pressed nut oil caulks hull seams. |
| **`catch`** | **Euphrates poplar** | `poplar` | **Fuel, Medicinal** | Wood: `timber (twisted), fuel`. The tugai tree: it lives on groundwater ten metres down and dies standing when the water falls. Its dead stand a century. The resin (poplar "tears") is a salve. |
| **`catch`** | **Salt cedar** | `tamarisk` | **Fuel, Medicinal** | Wood: `fuel, poles`. Builds its own hill: the sand it traps piles into a cone under it (a nebkha), metres high. Salt crystals glitter on its twigs. |
| **`clivobredos`** | **Noon-updraft spore-turret rosette (Anatlocoros)** | `sporerim` | **Fuel, Reagent** | Wood: `tinder`. Exhale-lip ballistic spore rosette firing dry flash-powder spore puffs into peak afternoon thermal updrafts. |
| **`compasshills`** | **Cuesta Strawberry-Tree** | `cuestaarbutus` | **Fuel, Medicinal** | Wood: `carving, charcoal, tannin`. Close-grained madrone turnery wood for non-magnetic Pioneer instrument cases; fermented crimson fruit cordial and astringent bark tan. |
| **`compasshills`** | **Cuesta Terebinth Iron-Pistache** | `ironpistache` | **Fuel, Medicinal** | Wood: `timber, carving`. Hard non-sparking mallet and wedge handle timber prized inside Lodestone cryo-tunnels; turpentine resin. |
| **`compasshills`** | **Flux-Leaf Compass-Shrub** | `compassbush` | **Fuel, Medicinal, Reagent** | Wood: `fuel`. Aromatic mastic-like resin chewed by delvers; calcined iron-rich leaf ash ground into fine magnetic-ink pigment and reagent. |
| **`compasshills`** | **Labdanum Cistus Rock-Rose** | `cistusrockrose` | **Fuel, Medicinal** | Wood: `fuel, resin`. Sticky fragrant labdanum oleoresin combed from summer shoots with bronze rakes for waterproof leather sealant, incense, and tinder. |
| **`compasshills`** | **Magnetite-Crevice Spleenwort** | `magnetitespleenwort` | **Medicinal, Reagent** | Wood: `none`. Calcined iron-chelating frond ash yields fine magnetic rouge reagent for polishing bronze mirrors and Pioneer compass jewel-bearings; high-field lodestone indicator. |
| **`compasshills`** | **Red-Berry Cuesta Juniper** | `cuestajuniper` | **Fuel, Medicinal, Reagent** | Wood: `carving, fuel`. Fragrant rot-proof survey-stake wood and spiced berry extract. |
| **`compasshills`** | **Rosemary and Cuesta Bunchgrass Macchia** | `macchiasage` | **Fuel, Medicinal** | Wood: `fuel, thatch`. Distilled essential oil rub and dry kindling tinder. |
| **`compasshills`** | **Web-Cleaver Canyon Oleander** | `gorgeoleander` | **Fuel, Medicinal** | Wood: `fuel`. Bitter leaf decoction boiled as insect-repellent timber wash for Ham-Tsek ferry barges and silk-bale warehouses. |
| **`compasshills`** | **Weeping-Amber Storax** | `amberstorax` | **Fuel, Medicinal** | Wood: `timber, resin`. Weeping golden ria-amber balsam tapped along the northern Weeping Valley seam by Pioneers engineers and Sap-Breakers to boil dielectric coil-varnish for hydro-dynamos and silk-wrapped telegraph coils. |
| **`compasshills`** | **Wild Cuesta Whorl-Olive** | `whorlolive` | **Fuel, Medicinal** | Wood: `carving, fuel`. Pressed for golden culinary and lamp oil, soap, and tunnel-leather dressing. |
| **`crater-drylands`** | **Ghost gum** | `ghostgum` | **Fuel, Medicinal** | Wood: `timber, poles`. The white powder on the bark is a sunscreen; a gum crack yields a red resin for wounds. |
| **`crater-drylands`** | **Prism mallee** | `prismmallee` | **Fuel, Medicinal** | Wood: `fuel, tool handles`. The lignotuber burns slow and hot: the Scyvoi dig dead ones for charcoal. The leaf oil is a salve. |
| **`crook`** | **Crookshore Sitka Spruce** | `coastspruce` | **Fuel, Medicinal** | Wood: `timber`. High strength-to-weight mast and spar timber; antiscorbutic young shoots and pitch resin. |
| **`crook`** | **Nephrite-Bench Sword-Fern (Polystichum)** | `gorgeswordfern` | **Fuel, Medicinal** | Wood: `thatch, bedding`. Tough evergreen fronds layer Hueru-Kuran steam-pits; spore-poultice soothes nettle and burn stings. |
| **`crook`** | **Riparian Red Alder (Alnus rubra)** | `gorgealder` | **Fuel, Medicinal** | Wood: `fuel, carving, dye`. Sweet smokehouse wood for curing fish; inner bark steeped for red-orange net dye and astringent wash. |
| **`crook`** | **Vardzieti Silver Fir** | `silverfir` | **Fuel, Medicinal** | Wood: `timber, resin`. Straight flume-trestle timber and clear antiseptic blister resin. |
| **`dambasins`** | **High-water strand tamarisk** | `strand_tamarisk` | **Fuel, Medicinal** | Wood: `firewood, tool handles`. Salt-excreting shrub marking fossil shorelines above the breached dam floor. |
| **`dambasins`** | **Silt-channel Euphrates poplar** | `poplar` | **Fuel, Medicinal** | Wood: `timber, firewood`. Lines incised post-breach underfit channels across the dry reservoir floor; bark boiled for fevers. |
| **`doubledelta`** | **Great Chimney-Sponge (Oscularia turris)** | `chimneysponge` | **Medicinal, Reagent** | Wood: `none`. Cut outer spongin-felt cured as surgical dressings, shock-absorbing brigandine padding, water filters, and reagent silica-ash. |
| **`drownlands`** | **Intertidal Brucite-Aragonite Chimney** | `brucitestack` | **Medicinal, Reagent** | Wood: `none`. Natural pH-11 pool water used by Ark-Wards to saponify whale-oil soap and degrease Paktong castings; soft brucite chalk reagent. |
| **`drownlands`** | **Jade-Phloem Nickel Shrub (Phyllanthus balgooyi)** | `skerryphyllanthus` | **Fuel, Reagent** | Wood: `fuel`. Coppiced ultramafic hyperaccumulator calcined into 16% nickel-oxide bio-ore ash reagent for Paktong charges. |
| **`drownlands`** | **Ochre-Turquoise Shoal Bioherm (Spongocorallum aestuarium)** | `spongecoral` | **Medicinal, Reagent** | Wood: `none`. Elastic hull-caulking sponge and calcined lime-silica flux reagent. |
| **`drownlands`** | **Skerry Niaouli Paperbark (Melaleuca quinquenervia)** | `skerrypaperbark` | **Fuel, Medicinal** | Wood: `bark (waterproof caulking sheets), fuel`. Thick spongy paperbark stripped in sheets to caulk twin-hull seams; aromatic cajeput leaf oil. |
| **`drownlands`** | **Teal-Sap Prop-Wood (Rhizophora pycnandroides)** | `verdigrismangrove` | **Fuel, Medicinal** | Wood: `timber (worm-proof ship-knees), fuel`. Worm-proof boat knees; coppiced limbs burned by cFlit-qBon into 18-24% nickel bio-ore ash for Paktong smelting. |
| **`drownlands`** | **Tethered Buoy-Kelp (Macrocystis ancoratum)** | `shoalkelp` | **Medicinal, Reagent** | Wood: `none`. Burned for potash-iodine ash reagent and boiled with alkaline spring water into salt-lathering marine soap. |
| **`eastabyss`** | **Beard oak** | `beardoak` | **Fuel, Medicinal** | Wood: `fuel, boat ribs`. The beard moss stuffs mattresses and dresses wounds. |
| **`eastabyss`** | **Shelf umbrella-tree** | `umbrella` | **Fuel, Medicinal** | Wood: `light timber, fuel`. A bark tea for the gut. |
| **`ebadlands`** | **Big sagebrush** | `sage` | **Fuel, Medicinal** | Wood: `fuel`. Burned to smudge; a bitter tea for colds. |
| **`ebadlands`** | **Fremont cottonwood** | `cottonwood` | **Fuel, Medicinal** | Wood: `carving, fuel`. The roots are carved into dolls; canyon grape climbs its limbs. |
| **`ebadlands`** | **Gambel oak** | `oak` | **Fuel, Medicinal** | Wood: `fuel, tool handles`. Acorns leached of their tannin and ground for meal. |
| **`ebadlands`** | **Pinyon pine** | `pinyon` | **Fuel, Medicinal** | Wood: `fuel, posts`. The cones are roasted open for their nuts; the pitch seals baskets and dresses wounds. |
| **`ebadlands`** | **Subalpine fir** | `fir` | **Fuel, Medicinal** | Wood: `timber, poles`. The resin blisters on the bark are a salve. |
| **`ebadlands`** | **Utah juniper** | `juniper` | **Fuel, Medicinal** | Wood: `fence posts, fuel`. The dusty blue berries season meat and brew; the shredded bark is tinder and cradle-board padding. |
| **`ehighlands`** | **Combed fir** | `fir` | **Fuel, Medicinal** | Wood: `timber, fuel, pitch`. The treeline's tree: straight in the forest under the crest, flagged higher up with its branches only on the giant side, and at the top a mat a hand high stretched toward the giant. Its pitch seals the herders' boats on the tarns. |
| **`ehighlands`** | **Combed laurel** | `laurel` | **Fuel, Medicinal** | Wood: `timber, fuel`. The wet face's canopy tree: a laurel heavy with moss, its crown combed toward the giant and its epiphyte gardens thickest on that side. The leaves are a fever tea; the wood, hard and dark, goes down to Iziz. |
| **`ehighlands`** | **Poured cushion** | `cushion` | **Fuel, Medicinal** | Wood: `fuel (resin)`. Cut and dried it burns hot with a resin smoke; a cushion takes a lifetime to grow a hand's depth, so the clans that cut them are cursed by the ones that do not. The resin is a salve for frostbite. |
| **`ehighlands`** | **Ragbark** | `ragbark` | **Fuel, Medicinal** | Wood: `fuel, carving`. The bark peels in a hundred papery layers: a winter coat for the tree, kindling and writing paper for people. |
| **`ehighlands`** | **Tola** | `tola` | **Fuel, Medicinal** | Wood: `fuel`. Resinous scrub; it smells of tar in the sun. |
| **`farside`** | **Fog-catching coastal wax-myrtle** | `waxmyrtle` | **Fuel, Medicinal** | Wood: `['aromatic lantern wax','tanbark','fuel']`. waxy berry rinds boiled for smokeless ship candles and medicinal balm |
| **`farside`** | **Salt-cushion naupaka** | `strandnaupaka` | **Fuel, Medicinal** | Wood: `['salt-burn poultice','foredune binder']`. crushed succulent leaves medicinal poultice for salt-spray burns |
| **`galvanic`** | **Ion bladder** | `ionbladder` | **Medicinal, Reagent** | Wood: `none`. Selective proton-exchange bladder membranes cured as osmotic dialysis skins, battery separators, and caustic-burn poultice wraps. |
| **`galvanic`** | **Sphalerite web** | `sphaleriteweb` | **Fuel, Reagent** | Wood: `resin`. Cross-linked sulfur-amber insulating resin melted into acid-proof caulking varnish and dielectric coil sealant. |
| **`galvanic`** | **Sulfur chimney** | `sulfurchimney` | **Fuel, Medicinal, Reagent** | Wood: `fuel`. Sublimed flower-of-sulfur vent collars gathered for acid distillation reagent, vulcanising flux, and antiparasitic skin salve. |
| **`galvanic`** | **Sulfur runner** | `runner` | **Fuel, Reagent** | Wood: `fuel`. Dead elemental-sulfur sheaths stripped cleanly from the mud as battery-grade sulfur reagent and blue-burning tinder. |
| **`galvanic`** | **Vitriol mat** | `vitriolmat` | **Medicinal, Reagent** | Wood: `none`. Excreted blue chalcanthite and white goslarite salt crust scraped as antiseptic wound wash, hide-currying mordant, and copper-blue pigment. |
| **`geyser`** | **Thermal kanuka** | `kanuka` | **Fuel, Medicinal** | Wood: `firewood, tool handles`. A tea of the leaves for fevers; the wood burns hot and clean. |
| **`geyser`** | **Yareta (cushion plant)** | `yareta` | **Fuel, Medicinal** | Wood: `fuel (its resin)`. Burns hot; centuries old. |
| **`godshearth`** | **Godshearth wool-star** | `snowedelweiss` | **Fuel, Medicinal** | Wood: `tinder (fluff)`. Felted silver-white star-bracts on windswept high gravel ridges. |
| **`godstep`** | **Basalt-joint sage** | `basaltsage` | **Fuel, Medicinal** | Wood: `fragrant kindling fuel, insect repellent smudge`. Silvery-grey woody steppe wormwood rooting in basalt-joint soil; brewed as a bitter medicinal stomachic and burned to ward biting gnats at camp. |
| **`godstep`** | **Cinder-slope ephedra** | `cinderbroom` | **Fuel, Medicinal** | Wood: `light firewood fuel, tanbark tannin`. Leafless jointed green-russet broom-shrub on dry scoria and talus; steeped by couriers as a potent medicinal respiratory and stamina stimulant. |
| **`godstep`** | **Crusts and lichens** | `crust` | **Fuel, Medicinal** | Wood: `rust-ochre and grey-green textile dyes, tinder scrapings`. Black, grey-green and orange glass-loving lichens gripping weathered titanium-basalt flows; scraped for fast wool dyes and a styptic wound powder. |
| **`godstep`** | **Cushion plants** | `cushion` | **Fuel, Medicinal** | Wood: `resinous kindling fuel, wind-packing insulation`. Tight wind-hard lava-pioneer domes rooted in weathered basalt joints; dried cushions burn hot on the treeless stair and brew a bitter altitude tea. |
| **`godstep`** | **Ilmenite-cup lichen** | `ilmenitecup` | **Fuel, Medicinal** | Wood: `titanium-iron ore indicator, tinder`. Miniature stalked grey-silver goblet lichen accumulating titanium-iron dust on old benches; guides prospectors and yields an antibiotic wound wash. |
| **`greatchasm`** | **Headwall chaos-thorn** | `headwallthorn` | **Fuel, Medicinal** | Wood: `fuel (hot thorn-wood)`. Interlocking spine-domes on fractured mesa talus of the north headwall chaos; amber gum chewed for stamina and used as adhesive. |
| **`greenstep`** | **Cloud-deck rhododendron** | `cloudrhodo` | **Fuel, Medicinal** | Wood: `small gnarled firewood`. Wind-sheared flowering shrub of the upper mist benches; leaves used externally as a liniment. |
| **`highrift`** | **Wedge cushion** | `horstcushion` | **Fuel, Medicinal** | Wood: `fuel (peaty cushion turf)`. Resinous cushion hearts burn like peat in high-country camps; sap poultice seals frost-cracked skin. |
| **`hyperjungle`** | **Krator mahogany** | `mahogany` | **Fuel, Medicinal** | Wood: `timber (the finest red wood), fuel (the spent capsules)`. The woody capsules split for winged seeds, roasted and eaten wing and all; the bark is a fever tea. The spent capsules are hard, dry and burn long: the jungle's charcoal. |
| **`hyperjungle`** | **Pitch vine** | `pitchvine` | **Fuel, Medicinal** | Wood: `fuel (the resin-soaked vine, dried)`. A woody liana that hangs from the hero boles and bleeds a sticky resin from its cut stems. Dried on a rack, the vine burns hot and smoky even in the wet, so it is the jungle's torch and kindling; the resin dresses cuts and stings. |
| **`hyperjungle`** | **Prism gum** | `prismgum` | **Fuel, Medicinal** | Wood: `timber, torch resin`. The iridescent gum seals hulls and dresses cuts; boiled down and cooled it is a torch resin that burns bright and smoky. |
| **`korona`** | **Lace fan tree** | `lacefan` | **Medicinal, Reagent** | Wood: `none (a fungus)`. A fungus-tree of the dim wet gorge: a twisted dark bole and tiers of translucent peach lace fans that glow at dusk. The dried fan is a reagent (a stimulant; a tonic in small doses). |
| **`korona`** | **Rainbow fan** | `rainbowfan` | **Medicinal, Reagent** | Wood: `none`. THE REAGENT: a pleated fan rosette in the pavement's soil pockets, each plant one colour family (crimson, lime, teal, blue, gold, mint, cream, navy, black-red) and no two alike. The dried blades are the apothecaries' dyes and reagents; a crimson one is worth a season's climb. Grows only where the summit holds a little silt, never on the bare rock. |
| **`labyrinth`** | **Juniper** | `juniper` | **Fuel, Medicinal** | Wood: `fuel; the berries (flavour)`. Juniperus communis: dark prostrate mats and low cones on the dry rock and the bastions' feet. |
| **`labyrinth`** | **Silver birch** | `silverbirch` | **Fuel, Medicinal** | Wood: `firewood; bark for boxes and roofing; tar from the bark`. Betula pendula: white stems in clumps of two to four, pendant twigs. The parkland's stands; its bark tar glues the Kimr's spear hafts. |
| **`labyrinth`** | **Wormwood** | `wormwood` | **Fuel, Medicinal** | Wood: `fuel; a bitter`. Artemisia: grey aromatic tufts, the steppe's smell; the herds leave it. |
| **`loom-chasms`** | **Fracture seep-ribbon** | `seepribbon` | **Fuel, Medicinal** | Wood: `dye (deep indigo-violet fracture pigment)`. Iridescent burgundy-and-verdigris pleated thallus ribbons fed by perched groundwater weeping from flood-basalt colonnade joints; cooling burn balm. |
| **`loom-chasms`** | **Mirabilite rim-cushion** | `mirabilitecush` | **Medicinal, Reagent** | Wood: `soap; alchemical flux`. Hemispherical frosted-ochre bitter-salt cushions studding raised brine-pool rims; yields Glauber's salt crystals for glass flux, dye mordant and physic. |
| **`matronscoast`** | **Alkaloid Shield-Fern (Dryopteris saponaria)** | `bitterfern` | **Medicinal, Reagent** | Wood: `none`. Boiled saponin frond-wash repels leeches and Shroud-Ants along inland border trails. |
| **`matronscoast`** | **Pearl-Rim Shelf Fungus (Trametes margarita)** | `nacrebracket` | **Fuel, Medicinal, Reagent** | Wood: `tinder`. Dried punk layer carries slow-burning kiln embers in driving rain; powdered bracket yields pearlescent pigment. |
| **`matronscoast`** | **Skerry Spray-Myrtle (Metrosideros salina)** | `saltmyrtle` | **Fuel, Medicinal** | Wood: `fuel, carving`. Dense aromatic firewood burning clean in wet fog; distilled leaf oil scents Yonni sealime-kiln smudges. |
| **`neouterwall`** | **Cauldron cottongrass** | `cottongrass` | **Fuel, Medicinal** | Wood: `silky stuffing, lamp wicks, cordage fibre, tinder`. White silky-plumed sedge nodding over wet meadows, tarn shores and damp skarn gullies; plumes make warm quilting and steady oil-lamp wicks. |
| **`neouterwall`** | **Skarn curtain fern** | `wallfern` | **Fuel, Medicinal** | Wood: `weaving and packing fibre`. Glossy arching curtain fern draping damp marble-and-epidote seepage ledges and dike bases; crushed fronds yield a cooling medicinal burn poultice. |
| **`neouterwall`** | **Skarn dwarf-willow** | `skarnwillow` | **Fuel, Medicinal** | Wood: `flexible basketry withies, weaving rods, light kindling fuel`. Low wind-sculpted willow with silvery catkins along tarn shores and badland gullies; its bark supplies medicinal salicin for fever and aches. |
| **`neouterwall`** | **Steam clubmoss** | `steamclubmoss` | **Fuel, Medicinal, Reagent** | Wood: `flash-powder spores (tinder, alchemical reagent), yellow mordant dye`. Trailing golden-green clubmoss on warm mossy floor; resinous spores ignite cleanly as tinder or reagent and dust weeping wounds cleanly. |
| **`nhighlands`** | **Birch** | `birch` | **Fuel, Medicinal** | Wood: `fuel`. Sap in spring; the bark for boxes, canoes and tinder; chaga on the old trunks. |
| **`nhighlands`** | **Brook willow** | `brookwillow` | **Fuel, Medicinal** | Wood: `fuel`. Withies for baskets; the bark chewed for pain. |
| **`nhighlands`** | **Ember giant** | `embergiant` | **Fuel, Medicinal** | Wood: `timber`. The red giants of the moist draws: a fire scars them and they grow on. The bark is a hand thick and does not burn; the felled wood shatters. |
| **`nhighlands`** | **Fog laurel** | `foglaurel` | **Fuel, Medicinal** | Wood: `fuel`. Leaves for seasoning and for a steam against colds. |
| **`nhighlands`** | **Frost fir** | `frostfir` | **Fuel, Medicinal** | Wood: `fuel`. Balsam from the bark blisters. |
| **`nhighlands`** | **Ghost alder** | `ghostalder` | **Fuel, Medicinal** | Wood: `fuel`. Grows where nothing else will stand the wet; the lichen on it is a wound dressing. |
| **`nhighlands`** | **Gnarled oak** | `gnarloak` | **Fuel, Medicinal** | Wood: `fuel`. Acorns leached and ground into meal; galls for ink; the bark for tanning. |
| **`nhighlands`** | **Great spruce** | `greatspruce` | **Fuel, Medicinal** | Wood: `timber`. The tips make a tea against scurvy; the resin a salve. |
| **`nhighlands`** | **Grey alder** | `greyalder` | **Fuel, Medicinal** | Wood: `fuel`. Smoking wood; the bark dyes red and black. |
| **`nhighlands`** | **Rowan** | `rowan` | **Fuel, Medicinal** | Wood: `fuel`. Bitter raw; after a frost, cooked to an orange-red jelly, or wine. |
| **`nhighlands`** | **Serpentwood** | `serpentwood` | **Fuel, Medicinal** | Wood: `fuel`. The twisted wood is prized for bows and handles. |
| **`nhighlands`** | **Silver fir** | `silverfir` | **Fuel, Medicinal** | Wood: `timber`. Resin from the bark blisters, for wounds. |
| **`nhighlands`** | **Table cedar** | `tablecedar` | **Fuel, Medicinal** | Wood: `timber`. Fragrant rot-proof timber for halls; the resin burnt as incense. |
| **`nsemiarid`** | **Golden poplar** | `poplar` | **Fuel, Medicinal** | Wood: `timber, fuel`. Gold in its season; it sheds cotton in drifts like snow. |
| **`nsemiarid`** | **Sea buckthorn** | `buckthorn` | **Fuel, Medicinal** | Wood: `fuel, hedging`. Thorny thickets on the margins, orange with berries in autumn; the oil heals burns. The catalog owes the berry (KNOWN_ISSUES.md). |
| **`nsemiarid`** | **Steppe wormwood** | `wormwood` | **Fuel, Medicinal** | Wood: `fuel`. Bitter: a tea against worms and fevers. |
| **`nsemiarid`** | **Wild almond** | `almond` | **Fuel, Medicinal** | Wood: `fuel`. Most wild trees are bitter: the sweet strains are marked and guarded. |
| **`nsemiarid`** | **Wild apple** | `apple` | **Fuel, Medicinal** | Wood: `fuel, tool handles`. The Ancients' lakeside orchards gone wild: every tree a different apple. |
| **`nsemiarid`** | **Wild apricot** | `apricot` | **Fuel, Medicinal** | Wood: `fuel`. Dried on the roofs in late summer. |
| **`nsemiarid`** | **Wild pistachio** | `pistachio` | **Fuel, Medicinal** | Wood: `fuel, carving`. The nuts split when they ripen; the resin is a chewing gum and a varnish. |
| **`nwbay`** | **Lantern mangrove** | `mangrove` | **Fuel, Medicinal** | Wood: `poles, charcoal`. The bark tans the nets. |
| **`nwbay`** | **Umbrella thorn** | `thorn` | **Fuel, Medicinal** | Wood: `fuel`. The gum is chewed; the pods are fodder. |
| **`nwlowlands`** | **Ghost gum** | `ghostgum` | **Fuel, Medicinal** | Wood: `fuel, posts`. The leaf oil is a chest rub. |
| **`nwlowlands`** | **Ribbon blue gum** | `bluegum` | **Fuel, Medicinal** | Wood: `timber`. The leaf oil is a chest rub; the shed ribbons are tinder. |
| **`nwlowlands`** | **Tall wattle** | `wattle` | **Fuel, Medicinal** | Wood: `fuel, posts`. The pod seed is roasted and ground to flour; the gum is a sweet (a catalog piece, not drawn on the stage). |
| **`nwouterwall`** | **Silverthorn** | `silverthorn` | **Fuel, Medicinal** | Wood: `thorny firewood`. Sea buckthorn of the forest-steppe's gullies: silver-scaled willowy leaves, orange berries packed on the stems through the winter. A yellow dye. |
| **`oidong`** | **Bell-pod willow** | `bellpod` | **Medicinal, Reagent** | Wood: `withies`. The beads are eaten fresh or dried like raisins; the coral bells, dried, are the monks' sleeping draught and a reagent of their stillness rites: never more than one. |
| **`oidong`** | **Camphor laurel** | `camphor` | **Medicinal, Reagent** | Wood: `chests and boxes (the wood keeps the moth out)`. Camphor: the wood is steamed for its crystals, the monks' liniment and a reagent that clears the head. |
| **`oidong`** | **Cloud pine** | `cloudpine` | **Fuel, Medicinal** | Wood: `carving, fuel`. The resin is a salve (biomes/xanadu). |
| **`oidong`** | **Iridescent water lily** | `lily` | **Medicinal, Reagent** | Wood: `none`. A lily of no fixed colour: violet, blue, rose and gold shift across it as the eye moves. Its root is a dream reagent, steeped. |
| **`oidong`** | **Peyote buttons** | `peyote` | **Medicinal, Reagent** | Wood: `none`. Pale blue-green buttons flush with the gravel, a pink flower in the crown of each; dried, the monks' seeing reagent, taken on the flats at dawn. |
| **`oidong`** | **Sky poppy** | `poppy` | **Medicinal, Reagent** | Wood: `dye (the leaves: the Order's blue)`. A powder-blue poppy on the slopes; its seed is a sleeping draught and a reagent of the stillness rites, and its leaves are the vat the Order's blue is dyed in. |
| **`oidong`** | **Temple cedar** | `cedar` | **Fuel, Medicinal** | Wood: `timber (the temple beams), incense`. The heartwood is Longsong's timber; the shavings are burned as incense and the resin seals wounds. |
| **`oidong`** | **Valley ginseng** | `ginseng` | **Medicinal, Reagent** | Wood: `none`. A whorl of five leaflets and a cluster of coral berries over a man-shaped root: the monks' tonic and reagent, dug after seven years. |
| **`paintedhighlands`** | **Plateau sage** | `sage` | **Fuel, Medicinal** | Wood: `fuel (kindling); incense (a smudge)`. Burnt as a smudge in the shamans' stone circles. |
| **`ricochetpeaks`** | **Black-Cone Crater Spruce (Picea ricochetensis)** | `crater_spruce` | **Fuel, Medicinal** | Wood: `timber, resin`. Straight Yuni pioneer house-logs & bandit notch palisades; antiscorbutic spruce-beer tips. |
| **`ricochetpeaks`** | **Notch-Wind Creeping Juniper (Juniperus venturi)** | `rim_juniper` | **Fuel, Medicinal** | Wood: `fuel, carving`. Resinous wind-twisted wood burns hot in thin air; blue-black berries spice dried caribou and purify camp water. |
| **`rift`** | **Beard tree** | `beardtree` | **Fuel, Medicinal** | Wood: `fuel`. The beard moss is bedding, tinder and a wound pad. |
| **`rift`** | **Peak pine** | `pine` | **Fuel, Medicinal** | Wood: `timber, fuel`. The pitch seals pots and dresses cuts. |
| **`rift`** | **Rift acacia** | `acacia` | **Fuel, Medicinal** | Wood: `fuel, thorn fences`. The pods and the gum (the pods are a catalog piece, not drawn on the stage). |
| **`rift`** | **Silver scrub** | `silverscrub` | **Fuel, Medicinal** | Wood: `fuel`. A bitter aromatic tea. |
| **`ringisles`** | **Corkwood (a commiphora)** | `corkwood` | **Fuel, Medicinal** | Wood: `carving (light)`. The bark peels in paper; the resin is the islanders' myrrh, burnt at the ancestor stones. |
| **`ringisles`** | **Mango** | `mango` | **Medicinal, Reagent** | Wood: `timber`. Eaten green with salt and ripe from the tree; the bark is a remedy for the flux. |
| **`ringisles`** | **Salt cedar (a tamarisk)** | `tamarisk` | **Fuel, Medicinal** | Wood: `fuel, posts`. Grows where nothing else will on the salt; the salt workers burn it under the boiling pans. |
| **`ringisles`** | **Sea grape** | `seagrape` | **Fuel, Medicinal** | Wood: `fuel`. The purple grapes ripen in bunches through the dry season; the big leaves wrap food in the earth oven. |
| **`sedesert`** | **Creosote bush** | `creosote` | **Fuel, Medicinal** | Wood: `fuel`. A bitter tea for colds; it smells of rain. |
| **`sedesert`** | **Mesquite** | `mesquite` | **Fuel, Medicinal** | Wood: `fuel, posts, charcoal`. Sweet pods dried and ground for mesquite cakes; the gum is a salve. |
| **`sedesert`** | **Socotran pomegranate** | `pom` | **Fuel, Medicinal** | Wood: `fuel`. Punica protopunica: the sour fruit and the rind, a dye and a medicine for the gut. |
| **`sedesert`** | **Spinifex** | `spinifex` | **Fuel, Medicinal** | Wood: `thatch`. The resin is a glue for spear heads. |
| **`sedesert`** | **Umbrella thorn** | `thorn` | **Fuel, Medicinal** | Wood: `fuel, posts, fencing (the thorns)`. Vachellia tortilis: the browse of the steppe; the gum a sweet and a glue; the bark a tan. |
| **`seouterwall`** | **Cordillera yareta** | `yareta` | **Fuel, Medicinal** | Wood: `resinous cushion fuel, caulking adhesive resin`. Azorella compacta: rock-hard emerald cushion domes on high wind-blasted scree and fellfield; burns hot as fuel where no timber grows and yields a medicinal altitude-lung balm. |
| **`seouterwall`** | **God-Bore tola shrub** | `tola` | **Fuel, Medicinal** | Wood: `resinous firewood fuel, aromatic varnish resin, green-gold dye`. Parastrephia: low wind-clipped evergreen resinous shrub on dry sunny puna and col edges; burns fiercely in high wind and brews an altitude tea. |
| **`seouterwall`** | **Mirror-Scarp woolly willow** | `woollywillow` | **Fuel, Medicinal** | Wood: `flexible basketry withies, weaving rods, kindling fuel`. Salix lanata: silver-felted dwarf willow hugging tarn strands and moraine hollows (PLAN.md Oasis 3); salicin bark treats pass fever and aches. |
| **`seouterwall`** | **Moraine crowberry** | `crowberry` | **Fuel, Medicinal** | Wood: `purple-black berry dye, kindling fuel`. Empetrum: mat-forming alpine heath carpeting moraine till and krummholz lees; glossy berries quench pass thirst and stain leather deep plum. |
| **`seouterwall`** | **Oidong snow lotus** | `snowlotus` | **Fuel, Medicinal** | Wood: `woolly tinder and padding fibre`. Saussurea: pale woolly hooded alpine flower on frosty jade-karst talus and fellfield (PLAN.md Oasis 4); prized medicinal altitude-sickness tonic. |
| **`shighlands`** | **Coil juniper** | `coiljuniper` | **Fuel, Medicinal** | Wood: `fuel (dense, slow)`. The berries are steeped as a bitter; the wood is the herders' fire. |
| **`shighlands`** | **Helix poplar** | `helixpoplar` | **Fuel, Medicinal** | Wood: `straight canyon rafters, roof poles, fuel`. The tall riparian timber of Shumar: grown along every snowmelt gorge floor. |
| **`shighlands`** | **Rope pine** | `ropepine` | **Fuel, Medicinal** | Wood: `timber (it splits along its twist: turned and coopered work), resin`. The cones take three years on the tree; their nuts are the station's winter food. The resin is a wound pitch. |
| **`shighlands`** | **Thorn-whorl cushion** | `thornwhorl` | **Fuel, Medicinal** | Wood: `fuel (resinous winter hearth fuel)`. Spiny tragacanth cushion with pale straw-ivory thorns in Fibonacci spirals and crimson-violet calyxes. |
| **`shighlands`** | **Twist-apricot** | `whorlapricot` | **Fuel, Medicinal** | Wood: `hard carving wood, fuel`. Wild canyon ancestor of the Shumari terrace orchards; dried apricots and kernels keep through winter. |
| **`shighlands`** | **Whorl-wormwood** | `spiralsage` | **Fuel, Medicinal** | Wood: `tinder`. Aromatic silvery-grey steppe subshrub whose feathery shoots spiral at the golden angle; steeped as a bitter tonic. |
| **`shroudhills`** | **Bearded Mist-Usnea** | `shroudlichen` | **Medicinal, Reagent** | Wood: `none`. silver-celadon antibiotic beard-lichen and cloud-moss skeins combing fog from Root-Hammock cables and emergent boughs |
| **`shroudhills`** | **Calming Smudge-Myrtle** | `shroud_myrtle_smudge` | **Medicinal, Reagent** | Wood: `none`. medicinal balm and aromatic insect-calming smudge-resin burned in Yonni trail braziers |
| **`shroudhills`** | **Silver Mist-Sundew Curtain** | `shroud_dew_strand` | **Medicinal, Reagent** | Wood: `none`. wound-sealing mucilage sizing and surgical glue |
| **`shroudhills`** | **Tor Midge-Butterwort** | `torbutterwort` | **Medicinal, Reagent** | Wood: `none`. glistening chartreuse-and-violet mucilage rosettes on wet Cloak-Tor seepage cracks that soothe burns |
| **`shroudhills`** | **Weeping Amber-Kauri** | `shroud_amber_kauri` | **Fuel, Reagent** | Wood: `timber`. spar timber and golden weeping amber resin stalactites for caulking and varnish |
| **`shroudhills`** | **Weeping Rimu-Podocarp** | `amberpodocarp` | **Fuel, Medicinal, Reagent** | Wood: `timber, resin`. pendulous bronze-green rimu cloud podocarp trailing weeping foliage curtains and antiseptic resin |
| **`siphon-pits`** | **Bellows-root bladder (Pneumatorhiza follis)** | `bellowsroot` | **Medicinal, Reagent** | Wood: `none`. Cured pneumatic bladders stitched into smithy bellows and airtight reagent flasks; bitter root sap brewed as a chest physic. |
| **`spiderlake`** | **Calming Smudge Cliff-Fern (Polypodium porphyriticum)** | `porphyryfern` | **Medicinal, Reagent** | Wood: `none`. Dried golden spore-fronds burned with smudge-myrtle in silk-wright smudge-pots to calm colonies peacefully into brood-domes; alchemical reagent. |
| **`spiderlake`** | **Chalcedony Window-Dome (Fenestraria carneliana)** | `agate_window` | **Medicinal, Reagent** | Wood: `none`. Clear biogenic chalcedony skylight lenses polished into silk-thread inspection loupes; cooling sub-lens gel treats sinter burns. |
| **`spiderlake`** | **Dolomite Mist-Tea Bush (Camellia spelea)** | `grottocamellia` | **Fuel, Medicinal** | Wood: `fuel`. Steeped by silk-reelers and Pioneer surveyors into brisk focus-sharpening mist tea; cold-pressed seed oil lubricates bronze bobbin sheaves. |
| **`spiderlake`** | **Hum-Ria Smudge Bog-Myrtle (Myrica sericifera)** | `silkbogmyrtle` | **Fuel, Medicinal, Reagent** | Wood: `fuel`. Canonical Hum-Ria smudge-myrtle burned with cliff-fern spores to calm Arachneapolita spiders during live 6-day silk harvest; anoints northern scouts against shroud-ants. |
| **`spiderlake`** | **Reactive Chitin-Web (Myceliophaga sanguinea)** | `blood_strangler` | **Medicinal, Reagent** | Wood: `none`. Calcified arterial-red chitin-web cables boiled with alum into rot-proof piling wash and dielectric coil-varnish flux; alchemical reagent. |
| **`spiderlake`** | **Snare-Mouth Fen Pitcher (Sarracenia sericea)** | `silkfenpitcher` | **Medicinal, Reagent** | Wood: `none`. Enzymatic pitcher fluid used as a mild spot-cleanser for raw gossamer bolts; alchemical reagent. |
| **`spiderlake`** | **Spindle-Willow (Salix arachnophila)** | `spindlewillow` | **Fuel, Medicinal** | Wood: `weaving, cordage, fuel`. Salicin-rich bark tea; supple pollard wands framed into removable silk-weir reels. |
| **`spiderlake`** | **Warm-Seep Great Sundew (Drosera thermarum)** | `fensundew` | **Medicinal, Reagent** | Wood: `none`. Mucilaginous ruby dew-drops boiled into soothing cough-balm and luminous sizing glaze for fine gossamer warp threads; alchemical reagent. |
| **`spiderlake`** | **Weeping Ria-Amber Sweetgum (Liquidambar lacrymans)** | `weepingliquidambar` | **Fuel, Medicinal, Reagent** | Wood: `timber, resin`. Tapped golden ria-amber resin seals Cloud-Fleece palace roofs, varnishes Pioneer telegraph coils, and scents Court of the Amber Seal wax; alchemical reagent. |
| **`springhollows`** | **Bleach-Edge Strangler-Creeper (Liana & Retinol-Plum Front)** | `stranglervine` | **Medicinal, Reagent** | Wood: `cordage`. Bitter alkaloid bark extract used as pest-repellent varnish and tough bast cordage. |
| **`springhollows`** | **Chalcedony Window-Dome (Fenestraria carneliana)** | `agate_window` | **Medicinal, Reagent** | Wood: `none`. Clear biogenic chalcedony skylight lenses polished into Pioneer survey loupes; inner gel cools chemical burns. |
| **`springhollows`** | **Fenestre Phreatic Glow-Mushroom (Mycena cyanophreatica)** | `fenestreglowmush` | **Medicinal, Reagent** | Wood: `none`. Cold-light subterranean lantern phosphor and soothing cave-damp poultice grown in tube_ozarks_15 dark beds. |
| **`springhollows`** | **High-Ria Terraced Whorl-Olive (Olea verticillata)** | `whorlolive` | **Medicinal, Reagent** | Wood: `timber, carving`. Pressed golden culinary and lamp oil; dense burled heartwood turned for Pioneer flux-compass housings. |
| **`springhollows`** | **Hollow Rose-Cercis (Cercis calcicola)** | `redbudkarst` | **Fuel, Medicinal** | Wood: `fuel, weaving`. Astringent inner bark tea; flexible basket shoots. |
| **`springhollows`** | **Shut-In Red-Rock Pine (Pinus porphyritica)** | `porphyrypine` | **Fuel, Medicinal** | Wood: `timber, fuel`. Pitch-pine tar and resin for waterproofing High-Ria boat-lift caissons. |
| **`springhollows`** | **Sikwingi Terraced Wild-Tea (Camellia sikwingensis)** | `karstwildtea` | **Fuel, Medicinal** | Wood: `fuel`. Shade-sweetened spring leaf buds pan-fired in Calamine Brass woks for High-Ria court tea. |
| **`springhollows`** | **Sinkhole Karst Spicebush (Lindera fenestralis)** | `fenestrespicebush` | **Fuel, Medicinal** | Wood: `fuel`. Fragrant oil-rich red drupes dried as warming karst pepper; steeped bark eases chill fever. |
| **`springhollows`** | **Twilight Calcifying Glow-Curtain (Bryofungus stalactiticus)** | `tufabryum` | **Medicinal, Reagent** | Wood: `none`. Porous light tufa-stone sawn for acoustic vaulting; glowing mucilage salve and alchemical reagent. |
| **`springhollows`** | **Weeping-Amber Karst Storax (Liquidambar lachrymans)** | `weepingamberstorax` | **Fuel, Medicinal, Reagent** | Wood: `timber, resin`. Exudes electrostatic golden ria-amber resin prized by Pioneer Sap-Breakers for dielectric coil-varnish and Seal-Bank wax. |
| **`swbay`** | **Bay torch-ginger** | `torchginger` | **Fuel, Medicinal** | Wood: `beaten cane pulp (coarse wrapping paper)`. An aromatic zingiber of rainforest streams and damp cove hollows sending up two-metre leafy canes beside waxy crimson torch-inflorescences. Buds season fish curries; crushed rhizome repels leeches. 1.2-2.4 m. |
| **`swbay`** | **Bracket tree** | `brackettree` | **Fuel, Medicinal** | Wood: `fuel`. The dried brackets are tinder and a styptic. |
| **`swbay`** | **Drip-cap shelf-fungoid** | `dripcap` | **Fuel, Medicinal** | Wood: `dried bracket tinder (smoulders through monsoon squalls)`. The southwest bay's signature weeping shelf-fungoid: glazed amber-violet brackets fringed with mucilage threads on drowned masonry, hyperjungle logs and shaded cove rock. Yields waterproof caulk glue and monsoon fire-punk. 0.3-0.9 m. |
| **`swbay`** | **Ring-Sea sea-grape** | `bayseagrape` | **Fuel, Medicinal** | Wood: `crooked boat-knees, charcoal`. A wind-planed littoral shrub of Ring Sea beaches and raised fossil shore benches with round salt-glazed leaves and hanging clusters of purple sea-grapes. Bark tannin cures fishing nets. 1.0-2.6 m. |
| **`swbay`** | **Umbrella thorn** | `thorn` | **Fuel, Medicinal** | Wood: `fuel, fencing (the thorny boughs)`. The pods feed the herds; the gum is a sweet (the pods are a catalog piece, not drawn on the stage). |
| **`swlowlands`** | **Bay laurel** | `baylaurel` | **Fuel, Medicinal** | Wood: `turnery, fuel`. The leaves season stew; the oily berries (a catalog piece, not drawn on the stage) are roasted. |
| **`swlowlands`** | **Coast oak** | `coastoak` | **Fuel, Medicinal** | Wood: `fuel, tool handles`. Acorns leached and ground (a catalog piece, not drawn on the stage). |
| **`swlowlands`** | **Ember manzanita** | `manzanita` | **Fuel, Medicinal** | Wood: `carving, fuel`. Red berries pressed into a cider; the leaves a tea. |
| **`swlowlands`** | **Flame parasol** | `flame` | **Fuel, Medicinal** | Wood: `fuel`. Dark pods round sour-sweet pulp, pressed into cakes. |
| **`swlowlands`** | **Flayed madrone** | `madrone` | **Fuel, Medicinal** | Wood: `fuel, turnery`. Bumpy red berries, mealy and sweet; the bark a tea for sore throats. |
| **`swlowlands`** | **Lantern mangrove** | `mangrove` | **Fuel, Medicinal** | Wood: `poles, fuel`. The lacquered red bark tans hides and dyes nets. |
| **`swlowlands`** | **Sprawl oak** | `sprawloak` | **Fuel, Medicinal** | Wood: `ship knees, fuel`. Acorns leached and ground (a catalog piece, not drawn on the stage); the bark tans leather. |
| **`swlowlands`** | **Star gum** | `stargum` | **Fuel, Medicinal** | Wood: `timber`. The resin is a cough syrup. |
| **`swlowlands`** | **Sunburn tree** | `sunburn` | **Fuel, Medicinal** | Wood: `fuel`. The resin dresses sunburn, hence the name. |
| **`swouterwall`** | **Bellows Cushion / Air-Dome (Pulmonaria altissima)** | `lungcushion` | **Medicinal, Reagent** | Wood: `none`. High-pass Dalab couriers press damp breathing cloths over sunlit domes to inhale warm ~28% O2 air; dried leaves brew high-altitude respiratory tea. |
| **`swouterwall`** | **Floating Fen-Mat (Sphagnum natans)** | `quaking_sphagnum` | **Fuel, Medicinal** | Wood: `dried peat fuel`. Antiseptic absorbent wound-dressing moss and cut-and-dried summer peat fuel bricks along northern lakes. |
| **`swouterwall`** | **Hyper-UV Hematite Lichen (Haematomma hyperboreum)** | `sunblood_crust` | **Medicinal, Reagent** | Wood: `none`. Ground hematite-rich thallus mixed with ibex tallow into a crimson high-altitude UV-screen salve and fast rust dye. |
| **`swouterwall`** | **Pass-Scree Ice-Poppy (Papaver trigemini)** | `trigemini_poppy` | **Medicinal, Reagent** | Wood: `none`. Mild sedative seed-capsule infusion eases altitude headache and frostbite pain at Trigemini way-cairns. |
| **`swouterwall`** | **Polygon-Rim Mountain Avens (Dryas polygona)** | `frost_avens` | **Fuel, Medicinal** | Wood: `tinder`. Tannin-rich leaves brew a restorative mountain tea and tan small marmot pelts; dry seed-plumes catch flint sparks. |
| **`swouterwall`** | **Rock-Flour Felt Willow (Salix farinosa)** | `moraine_willow` | **Fuel, Medicinal** | Wood: `withes, fuel`. Flexible willow withes lash courier sledges; inner bark brews analgesic fever tea on cold marches. |
| **`swouterwall`** | **Tarn Spire-Spruce (Picea paternostris)** | `paternoster_spruce` | **Fuel, Medicinal** | Wood: `pole timber, resin pitch`. Straight resonant pole timber for portage skiffs and sleds; boiled resin waterproofs seams and antiscorbutic needle tea wards off winter scurvy. |
| **`thedome`** | **Chalcedony Window-Dome (Agatocactus vitreus)** | `agate_window` | **Medicinal, Reagent** | Wood: `none`. Biogenic clear chalcedony skylight caps polished by Upper Ria technicians into magnifier lenses; sub-lens Erythrophyll gel salves windburn. |
| **`thedome`** | **Crown-Mist Whorl Rhododendron (Rhododendron nebulosum)** | `cloudrhododendron` | **Fuel, Medicinal** | Wood: `firewood`. Leathery fog-combing leaves steeped in measured doses for mountain heart-tonic; dense root-burls turned into Upper Ria tea bowls. |
| **`thedome`** | **Gnamma-Island Twisted Pine (Pinus insularis)** | `panbonsai` | **Fuel, Medicinal** | Wood: `resin`. Fragrant slow-grown heartwood prized only from windfall branches for Upper Ria temple incense. |
| **`thedome`** | **Krummholz Prostrate Juniper (Juniperus prostrata)** | `summitdwarfjuniper` | **Fuel, Medicinal** | Wood: `fuel, resin`. Resinous twisted krummholz burned sparingly as aromatic smudge-fuel and distilled into warming joint liniment. |
| **`thedome`** | **Ring-Moat Twisted Red-Cedar (Juniperus annularis)** | `moatcedar` | **Fuel, Medicinal** | Wood: `timber, resin`. Rot-proof aromatic collar heartwood used for Upper Ria waystation posts, moth-repellent chests, and smudge-incense. |
| **`thedome`** | **Singing-Slab Staghorn Clubmoss (Lycopodium lithophonicum)** | `staghornclubmoss` | **Medicinal, Reagent** | Wood: `none`. Golden flash-spores dusted across hollow A-tent lithophone slabs by Ria acousticians to trace Chladni resonance nodes, and used as waterproof powder. |
| **`thedome`** | **Weeping Ria-Amber Larch (Larix succinifera)** | `weepingamberlarch` | **Fuel, Medicinal, Reagent** | Wood: `timber, resin`. Exudes golden ria-amber resin prized by the Court of the Amber Seal for seal-lacquer, dielectric coil-varnish, and wound balsam. |
| **`tiers`** | **Pagoda cornel** | `pagodacornel` | **Fuel, Medicinal** | Wood: `turnery, loom shuttles, tool hafts; fuel`. A slender plum-barked wedding-cake tree of seep margins and moist woodland edges: four to six horizontal branch tables lit above by flat ivory flower-bracts. Hard close-grained wood; astringent bark tea. 6-12 m. |
| **`tiers`** | **Rimstone butterwort** | `tufarosette` | **Medicinal, Reagent** | Wood: `none`. A sticky chartreuse rosette of the step-moss tufa dams, stacked three crowns high in lime-rimmed cups that trap midges and curdle warm milk into junket. Wound-salve and rennet reagent. 0.12-0.3 m. |
| **`tiers`** | **Spiny tier-milkvetch** | `stepastragalus` | **Fuel, Medicinal** | Wood: `fuel (resinous spiny crown burns hot in wind)`. A thorny dome of the Great Tread and dry shoulders built of three to four flat spiny tables. Slit stems weep ribbons of white tragacanth gum used to stiffen felt, bind pigments and glaze leather; winter browse. 0.3-0.75 m. |
| **`tiers`** | **Spray-step fern** | `miststepfern` | **Fuel, Medicinal** | Wood: `thatch bedding`. A shuttlecock fern of waterfall spray and spring-heads that keeps last season's russet frond ring beneath two stepped green crowns. Cooling burn poultice. 0.5-1.4 m. |
| **`tiers`** | **Step-bark juniper** | `stepjuniper` | **Fuel, Medicinal** | Wood: `rot-proof posts, bow-staves, aromatic chests; fuel`. A wind-planed juniper of riser rims and canyon shoulders whose branches flatten into three to six cloud-pruned green tables up a twisted red-bronze bole. Pitch tar and incense. 4-9 m. |
| **`tiers`** | **Terrace sumac** | `terracesumac` | **Fuel, Medicinal** | Wood: `fuel; yellow heartwood dye`. A flat-topped shrub of talus aprons and gully toes that spreads in three to five horizontal tables of pinnate leaves, lit in late summer by upright cones of sour crimson berries. Tannin-rich galls and bark for currying leather. 1.2-2.8 m. |
| **`tiers`** | **Wheel-umbel** | `whorlferula` | **Fuel, Medicinal** | Wood: `dry pith stalks (tinder-boxes, splints)`. A stout hollow stalk of the lake meadows ringed at three to five nodes by flat wheel-spoked plates of sulphur-yellow umbels. Yields pungent gum-resin and spice seed; dry pith holds an ember all day. 1.0-2.0 m. |
| **`veiledmountains`** | **Avalanche Slide-Alder (Alnus viridis ssp. sinuata)** | `slidealder` | **Fuel, Medicinal** | Wood: `fuel`. Sweet smokehouse salmon-curing wood, orange-red inner-bark dye, and astringent bark wash. |
| **`veiledmountains`** | **Crimson Crown-Chalice (Vrieseomorpha purpurea)** | `crimsonchalice` | **Medicinal, Reagent** | Wood: `none`. Prized Timpar-Kuran crimson-magenta structural dye, antiseptic tank-gel, and clean aerial rainwater high above valley mud. |
| **`veiledmountains`** | **Giant Veil Tree-Fern (Cyathea titanica)** | `veilfern` | **Fuel, Medicinal** | Wood: `fencing, fuel`. Steamed trunk pith starch & young croziers, rot-resistant trunk-core fencing & ember-punk, soothing burn-poultice. |
| **`veiledmountains`** | **Megabreccia Krummholz Pine (Pinus pumila)** | `krumm` | **Fuel, Medicinal** | Wood: `fuel`. High Veilpass bivouac resin firewood and scurvy-preventing pine-needle infusion. |
| **`veiledmountains`** | **Nurse-Stilt Spruce (Picea sitchensis var. velata)** | `sitkaspruce` | **Fuel, Medicinal** | Wood: `timber, resin`. Resonant mast/beam wood, spruce-root lashing for kerfed chests & canoes, vitamin-rich tip tea & pitch torch resin. |
| **`veiledmountains`** | **Opalescent Mist-Gill (Pleurotus nebulae)** | `veilcomb` | **Fuel, Medicinal** | Wood: `fuel`. Dried spore-sponge tinder and numbing wound-pack gathered along cataract spray walls. |
| **`veiledmountains`** | **Subalpine Fur-Larch (Larix velata)** | `furlarch` | **Fuel, Medicinal** | Wood: `fuel, timber`. High-camp resinous firewood, red-brown bark tannin, and antiscorbutic needle tea. |
| **`wouterwall`** | **Spiny cushion-tragacanth** | `coldastragalus` | **Fuel, Medicinal** | Wood: `gum (tragacanth); fuel`. Dome-shaped spiny gum-yielding shrub of the dry steppe. |
| **`xanadu`** | **Agate pine** | `agatepine` | **Fuel, Medicinal** | Wood: `timber, resin`. The banded heartwood is the Vale's finest carving wood; the resin is a salve. |
| **`xanadu`** | **Cloud pine** | `cloudpine` | **Fuel, Medicinal** | Wood: `carving, fuel`. The resin is a salve. |
| **`xanadu`** | **Ice-lotus alpine frost-cushion** | `xa_frostcushion` | **Fuel, Medicinal** | Wood: `fuel (dried turf)`. Subnival star-cupped cushion grazed by golden takin and frost-trunkers. |
| **`xanadu`** | **Maquis (lavender, broom, cistus, rosemary, thyme)** | `maquis` | **Fuel, Medicinal** | Wood: `fuel`. Pot herbs, and cistus resin for incense. |
| **`xanadu`** | **Silver scrub** | `silverscrub` | **Fuel, Medicinal** | Wood: `fuel`. A bitter wormwood tea. |

---

## Comprehensive Master Catalog by Biome

### Biome: `abyssal-savannah`
*Total qualifying species: **7** (Medicinal: 7, Reagent: 1, Fuel: 3)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Ember rosette** | `rosette` | `Medicinal` | **Wood/Yield:** none | The sap soothes burns. |
| **Glass wand** | `glasswand` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** wormwick (proposed: the pallidine tonic of the moth larvae at its roots) | A small translucent-stemmed cousin of the glass tower on the pavements, carrying the same moth and the same pallidine: the source of Fridon's wormwick trade (proposed). |
| **Incense tree** | `incense` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** frankincense (a resin; burnt) | Crooked, its papery bark peeling, on the dry rocky slopes. Frankincense: Talia's caravan trade (proposed). |
| **Rain dragon** | `raindragon` | `Fuel` `Medicinal` | **Wood/Yield:** timber<br>**Edible:** none | Dragon's blood: a red resin, dye and varnish (proposed: Talia's trade). |
| **Rain rose** | `rainrose` | `Medicinal` `Reagent` | **Wood/Yield:** none | Pink in flower at the end of the dry season. The sap is an arrow poison (a reagent). |
| **Shelf umbrella-tree** | `umbrella` | `Fuel` `Medicinal` | **Wood/Yield:** light timber, fuel, thorn fencing<br>**Edible:** gum | A bark tea for the gut (as in the eastern abyss); the gum that weeps from the bark is a glue and a paint binder (kits/crops umbrella-gum). |
| **Umbrella thorn** | `thorn` | `Fuel` `Medicinal` | **Wood/Yield:** fuel, fencing (the thorny boughs)<br>**Edible:** pods (fodder, famine) | The flat-topped thorn of the open savannah, at the dense air's size. The pods feed the herds; the gum is a sweet. |

### Biome: `ancientsvalley`
*Total qualifying species: **6** (Medicinal: 4, Reagent: 1, Fuel: 3)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Acid-yard slag fern** | `av_foul_slag_fern` | `Reagent` | **Wood/Yield:** none | Heavy-metal-accumulator fern colonizing toxic battery-acid pools in the industrial yards; indicator of buried alloy slag. |
| **Anomaly-vitrified snag** | `av_rad_glass_snag` | `Medicinal` | **Wood/Yield:** none | Bleached, partially silicified tree skeleton marking a physics-anomaly boundary. |
| **Feral terrace orchard-fig** | `av_terrace_orchard_fig` | `Fuel` | **Wood/Yield:** fuel<br>**Edible:** sweet figs | Descended from Ancient hanging-garden cultivars on stepped arcology terraces. |
| **Flooded-viaduct paperbark** | `av_viaduct_paperbark` | `Fuel` `Medicinal` | **Wood/Yield:** fuel, tinder bark | Colonizes waterlogged guideway channels; papery bark strips serve as dry tinder and antiseptic wrap. |
| **Perched ruin blue-gum** | `av_bluegum_shelf` | `Fuel` `Medicinal` | **Wood/Yield:** timber, fuel | Feral blue-gum rooted on ruined skyscraper setbacks; purple-tinted leaves yield antiseptic eucalyptus oil. |
| **Stilled-plaza avenue ginkgo** | `av_plaza_ginkgo` | `Medicinal` | **Wood/Yield:** carving timber<br>**Edible:** roasted ginkgo nuts | Pre-Cataclysm avenue ginkgos surviving over a millennium; those inside the Stilled Hold stand frozen mid-leaf-fall. |

### Biome: `arachnoids`
*Total qualifying species: **17** (Medicinal: 16, Reagent: 4, Fuel: 8)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Basalt-Claw Ledge Pine** | `columnarpine` | `Fuel` `Medicinal` | **Wood/Yield:** timber, resin<br>**Edible:** ledge pinyon nut | Resinous rot-proof bridge-deck planking and pitch torches. |
| **Chasm-Lip Alpine Wool-Star** | `rimedelweiss` | `Medicinal` | **Wood/Yield:** none | UV-shielding white-felted bracts infused into alpine windburn balm and worn as a high-pass token by Hum gorge guides. |
| **Colonnade Evergreen Canyon Oak** | `ledgeoak` | `Fuel` | **Wood/Yield:** timber, fuel<br>**Edible:** canyon acorn | Hard pulley-block and capstan-pawls heartwood; leached sweet acorns. |
| **Dripping Slot-Seep Curtain-Moss** | `seepcurtainmoss` | `Medicinal` | **Wood/Yield:** padding, weaving | Absorbent antiseptic seep-moss wrung clean for wound dressings, live-spider transport humidifiers, and cushioned silk-bale packing. |
| **Ham-Tsek Amber-Bark Pistache** | `amberpistache` | `Fuel` `Medicinal` | **Wood/Yield:** timber, resin<br>**Edible:** pistache kernel | Fissured golden-amber bark bleeds clear mastic-amber lacquer traded down Ham-Tsek to Silkhead and the Court of the Amber Seal in Ria Sound for sealing silk chests and Pioneer dielectric coils. |
| **Mist-Bench Canyon Tea** | `mistcanyontea` | `Fuel` `Medicinal` | **Wood/Yield:** fuel<br>**Edible:** tea flush | Shade-sweetened canyon-mist leaf flushes bricked into Hum caravan tea for the Ham-Tsek to Silkhead and Upper Ria silk road; astringent wash. |
| **Polygon-Crack Wild Frostroot** | `wildfrostroot` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** frostroot taproot | Antifreeze-sweetened taproot dug from frost-polygon seams as high-calorie trail rations; wild progenitor of Krator alpine frostroot. |
| **Polygon-Rim Cladonia Lichen** | `rimcladonia` | `Medicinal` `Reagent` | **Wood/Yield:** none<br>**Edible:** boiled lichen jelly | Leached and boiled emergency famine starch for high-rim portage crews; yields warm lichen-gold wool and silk mordant dye. |
| **Radial Spoke-Dike Juniper** | `spokedikejuniper` | `Fuel` `Medicinal` | **Wood/Yield:** carving, fuel<br>**Edible:** juniper cone | Rot-proof aromatic heartwood carved into Hum cliff-stair pegs and cable cleats; resinous smudge-smoke calms Tsek-Ma bridge-spiders during hawser maintenance. |
| **Snowbed Prostrate Dwarf-Birch** | `snowbeddwarfbirch` | `Fuel` `Medicinal` | **Wood/Yield:** fuel, tannin | Oil-rich papery bark curls ignite even in thin 0.88 atm sleet at high-rim cairn braziers; astringent twig decoction. |
| **Steam-Mist Dendrobium Orchid** | `plumeorchid` | `Medicinal` `Reagent` | **Wood/Yield:** none | Mucilaginous pseudobulbs steeped into throat-soothing demulcent tonic against sulfur-fumarole mist; fragrant sizing extract for gossamer silk. |
| **Steam-Plume Tree-Fern** | `fumarolefern` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** steamed crosier pith | Silica-rich trunk fibre braided into heat-proof tongs by Hum sulfur and placer crews; mucilage salve for steam burns. |
| **Thermophilic Sinter-Cushion** | `sintermat` | `Medicinal` `Reagent` | **Wood/Yield:** none | Dried ochre-orange mineral crust ground for antiseptic poultices and warm saffron-ochre pottery slip. |
| **Tsek-Gompa Basalt-Terrace Saffron** | `gompasaffron` | `Medicinal` `Reagent` | **Wood/Yield:** none<br>**Edible:** saffron stigma | Crimson stigmas plucked on sunny Tsek-Gompa basalt benches to dye top-grade Golden-Cable and Hum ceremonial silk sashes traded toward Silkhead and Ria. |
| **Updraft-Flagged Rim Pine-Juniper** | `rimkrummholz` | `Fuel` `Medicinal` | **Wood/Yield:** fuel<br>**Edible:** rime-berry | Dense twisted root-wood burned in high-pass cairn braziers; aromatic juniper-like berries. |
| **Vitrophyre Glass-Dike Lip-Fern** | `vitrophyrelipfern` | `Medicinal` | **Wood/Yield:** none | Poikilohydric glass-dike resurrection fronds brewed by cliff-stair crews for altitude headache tea; crisp silica ash polishes nephrite and bronze sheaves. |
| **Vitrophyre Glass-Wort Cushion** | `frostcushion` | `Fuel` `Medicinal` | **Wood/Yield:** fuel | Dried resinous turf blocks burned on treeless alpine portages; febrifuge tea. |

### Biome: `arcflow`
*Total qualifying species: **23** (Medicinal: 19, Reagent: 6, Fuel: 7)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Amber-Cloudberry Sphagnum Hummock (Rubus chamaemorus)** | `cloudberryfen` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** amber cloudberry | Antiscorbutic golden berry; dry sphagnum moss harvested as antiseptic surgical dressing and cabin chinking. |
| **Auger-Disc Lime-Clover (Trifolium repens kulanevae)** | `augerclover` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** clover blossoms, clover greens | Symbiotic root nodules fix nitrogen across 45 m ecof_soil_auger dolomite discs; sweet blossoms feed Kulanewa apiaries and stock. |
| **Bog-Iron Black Alder (Alnus ferrifera)** | `mustaalder` | `Fuel` `Medicinal` | **Wood/Yield:** timber, charcoal | Rot-proof submerged wharf piling timber, tannin bark for fishnets, and clean low-sulfur charcoal for sampo nickel-steel smelting. |
| **Chalcedony Window-Dome (Fenestraria carneliana)** | `agate_window` | `Medicinal` `Reagent` | **Wood/Yield:** none | Clear biogenic chalcedony skylight lenses polished into assay loupes; cooling gel salve treats caustic tufa burns. |
| **Escarpment Honey-Linden (Tilia baltica)** | `klintlinden` | `Medicinal` | **Wood/Yield:** timber, carving<br>**Edible:** blossom honey | Strong inner bast fiber plaited into lotja tow-cordage; fragrant blossoms feed Kulanewa mead-apiaries. |
| **Helme-Koski Goat-Willow (Salix caprea borealis)** | `goatwillow` | `Fuel` `Medicinal` | **Wood/Yield:** wicker, charcoal | Supple flood-bank withies woven into raha-maak ore-washing baskets and eel traps; bark tannin cures river-otter pelts. |
| **Kalju-Selka Serpentine Spleenwort (Asplenium cuneifolium)** | `serpentinespleenwort` | `Medicinal` `Reagent` | **Wood/Yield:** none | Obligate serpentine-edge crevice fern at Mg/Ca 5.0-7.8; Kulanewa prospectors read its fronds as an ore tell along garnierite contacts. |
| **Klint Gorge Spire-Spruce (Picea klintensis)** | `klintspruce` | `Fuel` | **Wood/Yield:** timber, resin | Straight resonant mast, mill-bridge trestle, and nail-less shingle timber; pitch resin waterproofs lotja barges. |
| **Koski Waterfall-Mist Polypody (Polypodium vulgare)** | `spraycliffpolypody` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** sweet rhizome | Creeping licorice-sweet rhizome anchored in waterfall-spray crevices; chewed by lotja rivermen to ease throat irritation. |
| **Kulaneva Silver-Birch (Betula kulanevensis)** | `nevabirch` | `Fuel` `Medicinal` | **Wood/Yield:** timber, fuel<br>**Edible:** birch sap | Peeling white bark yields Kulanewa tohu-kiri remittance-draft scroll paper and waterproof birch-tar caulk; spring sap tapped for tonic. |
| **Kulaneva Trembling Aspen (Populus tremula kulanevae)** | `tremblingaspen` | `Medicinal` | **Wood/Yield:** timber, carving | Light splinter-free timber hollowed into Kulanewa haabjas dugout skiffs and sauna benches; bitter salicin inner bark relieves fever. |
| **Musta-Neva Great Sundew (Drosera anglica)** | `nevasundew` | `Medicinal` `Reagent` | **Wood/Yield:** none | Dewy insectivorous bog rosette digesting midges on nitrogen-poor Sphagnum; mucilage tincture soothes foundry-smoke coughs. |
| **Musta-Neva Hare-Tail Cottongrass (Eriophorum vaginatum)** | `fencottongrass` | `Fuel` | **Wood/Yield:** cordage | Silky white seed-plumes spun with flax into warm Kulanewa winter quilt batting, lamp wicks, and tinder. |
| **Musta-Neva Peat-String Cranberry (Vaccinium oxycoccos)** | `bogcranberry` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** bog cranberries | Tart crimson berries rich in benzoic acid keep under water all winter; prized antiscorbutic ration for lotja barge crews. |
| **Musta-Neva Sweet-Gale (Myrica gale)** | `sweetgale` | `Fuel` `Medicinal` | **Wood/Yield:** fuel<br>**Edible:** gale catkins | Aromatic resin-dotted leaves bitter Kulanewa gruit ale, repel bog midges, and yield golden-tan leather dye and tannin. |
| **Pneumatophore Ruby Tether-Vine (Physophora rubra)** | `bladder_tether` | `Medicinal` | **Wood/Yield:** cordage | Cured ruby float-bladders serve as waterproof net-buoys and lantern shades; sinewy tendons make bowstrings. |
| **Reactive Arterial Chitin-Web (Haematoplexus strangularis)** | `blood_strangler` | `Reagent` | **Wood/Yield:** cordage | Calcified arterial-red chitin-silica cables harvested along Bleach-Swath and caustic seep seams for acid-proof crucible luting. |
| **Sanguine Flute-Colony (Sanguinitubus ophioliticus)** | `carnelian_organpipe` | `Reagent` | **Wood/Yield:** none | Calcined nickel-rich silica-chitin tubes ground into refractory crucible grog and nickel bio-ore indicator. |
| **Valgekivi Alvar Juniper (Juniperus communis klintensis)** | `klintjuniper` | `Fuel` `Medicinal` | **Wood/Yield:** carving, fuel<br>**Edible:** juniper cones | Fragrant rot-proof heartwood joined into Kulanewa butter-staves and tankards; resinous cones spice sahti ale and smoke fish. |
| **Valgekivi Cliff-Rowan (Sorbus valgekivensis)** | `klintrowan` | `Medicinal` | **Wood/Yield:** carving, hafting<br>**Edible:** rowanberries | Tough close-grained wood turned into sampo gear-cogs and tool hafts; frost-sweetened scarlet berries brewed into tart winter cordial. |
| **Valgekivi Kaarum Dyer-Woad (Isatis tinctoria)** | `kulanewawoad` | `Medicinal` `Reagent` | **Wood/Yield:** none | Fermented rosette leaves yield fast Kaarum-blue indigo dye for Kulanewa syndicate woollens and antiseptic wound-wash. |
| **Valgekivi Noble-Hepatica (Hepatica nobilis)** | `klinthepatica` | `Medicinal` | **Wood/Yield:** none | Three-lobed evergreen wildflower of shaded calcareous linden-mull talus; traditional Kulanewa herbalists steep mild astringent infusions. |
| **Vanguard Bleach-Fireweed (Chamaenerion angustifolium)** | `bleachfireweed` | `Medicinal` | **Wood/Yield:** cordage<br>**Edible:** young shoots, fermented leaf tea | Pioneer herb stabilizing neutralized Bleach-Swath vanguard soils; fermented leaves brew Kulaneva tea and stalk bast twists into twine. |

### Biome: `arch`
*Total qualifying species: **18** (Medicinal: 7, Reagent: 3, Fuel: 11)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Beach morning glory (Ipomoea pes-caprae)** | `ipomoea` | `Medicinal` | **Wood/Yield:** none | Sand-binding runner; leaves used externally on sores. |
| **Beach naupaka (Scaevola taccada)** | `naupaka` | `Medicinal` | **Wood/Yield:** none | Fleshy coastal leaves crushed as a salt-burn poultice. |
| **Beach she-oak (Casuarina equisetifolia)** | `casuarina` | `Fuel` | **Wood/Yield:** fuel (hot, slow charcoal) | Premier smelter and lime-kiln fuelwood; nitrogen-fixing shelterbelt. |
| **Candelabra araucaria (Araucaria rulei / muelleri)** | `araucaria` | `Fuel` | **Wood/Yield:** timber (straight spars), pitch, resin | Yard spar timber for masts and yards; houses take the offcuts and resin. |
| **Curtain** | `curtain` | `Reagent` | **Wood/Yield:** none | Nothing eats a curtain but the seam wader, which grazes its hem. Its black face, dried, is an iron-nickel sulphide reagent. |
| **Dragon-heath (Dracophyllum ramosum)** | `ardracophyllum` | `Fuel` | **Wood/Yield:** fuel, torch resin | Resinous dry twigs catch fire in wet sea air for kindling and night torches. |
| **Green-sap hyperaccumulator (Phyllanthus balgooyi)** | `arphyllanthus` | `Fuel` | **Wood/Yield:** fuel | Coppiced hyperaccumulator burned into green nickel-rich ash for paktong smelting. |
| **Grey mangrove (Avicennia marina)** | `aravicennia` | `Fuel` | **Wood/Yield:** knees, fuel, tannin<br>**Edible:** leached mangrove propagules | Curved boat-rib knees and smokehouse fuel; bark yields astringent net tannin. |
| **Maquis she-oak (Gymnostoma deplancheanum)** | `gymnostoma` | `Fuel` | **Wood/Yield:** fuel (hard, hot) | Hot-burning ironwood fuel; Frankia root nodules feed nitrogen into the laterite. |
| **Niaouli paperbark (Melaleuca quinquenervia)** | `arpaperbark` | `Fuel` `Medicinal` | **Wood/Yield:** bark sheet (caulking and roof lining), fuel | Layered waterproof paperbark stripped in sheets for hull seam caulking and under-thatch roof lining; aromatic leaf oil. |
| **Ohia lehua (Metrosideros polymorpha)** | `ohia` | `Fuel` | **Wood/Yield:** fuel, carving, knees | Hard close-grained wood carved into Rian-strand ridge finials and boat cleats. |
| **Serpentine grevillea (Grevillea exul)** | `argrevillea` | `Fuel` | **Wood/Yield:** fuel, carving | Silky-grained red heartwood turned for toggles, pins and shrine pegs. |
| **Shoal kombu kelp (Ecklonia / Macrocystis)** | `arkelp` | `Medicinal` `Reagent` | **Wood/Yield:** none<br>**Edible:** dried kombu kelp | Stipes and blades burned in shore kilns for potash-soda kelp ash mortar, glass flux and marine soap. |
| **Sword fern (Nephrolepis exaltata)** | `arnephrolepis` | `Medicinal` | **Wood/Yield:** mulch | Pioneer fern rhizomes pounded as a cooling poultice. |
| **Tamanu (Calophyllum inophyllum)** | `artamanu` | `Medicinal` | **Wood/Yield:** timber (coastal spars), knees, carving | Tough interlocking-grain coastal hardwood for keels, knees and spars; pressed nut oil caulks seams. |
| **Teal-sap prop-wood (Rhizophora pycnandroides)** | `arverdigrismangrove` | `Fuel` | **Wood/Yield:** knees (worm-proof ship knees), timber, tannin, fuel | Worm-proof ship knees; coppiced limbs burned into 18-24% nickel bio-ore ash for paktong. |
| **Ultramafic sundew (Drosera neocaledonica)** | `ardrosera` | `Medicinal` `Reagent` | **Wood/Yield:** none | Mucilaginous sundew extract used as a soothing cough physic. |
| **White-puff maquis shrub (Codia montana)** | `arcodia` | `Fuel` | **Wood/Yield:** fuel, tanbark | Astringent bark steeped for tanning hides and fishing lines. |

### Biome: `batteredisle`
*Total qualifying species: **17** (Medicinal: 11, Reagent: 1, Fuel: 8)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Basal-Spring Carnivorous Sundew** | `springsundew` | `Medicinal` | **Wood/Yield:** dye (crimson) | Mucilaginous ruby sundew rosettes glistening on nitrogen-poor palagonite springs; steeped as cough physic and crimson ink. |
| **Blowhole Basalt-Cushion** | `scoriathrift` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** scoria-samphire shoot | Pickled antiscorbutic sea-greens for blockade-runner crews. |
| **Cinder Beach-Glory** | `cinderglory` | `Medicinal` | **Wood/Yield:** cordage (rough binding) | Creeping sand-binding runners arrest loose scoria beach berms; leaves steeped externally for sea-sores. |
| **Cloud-Moss Summit Ohia** | `plugohia` | `Fuel` | **Wood/Yield:** fuel, carving, knees | Gnarled cloud-crest hardwood on +868 m basalt neck bowls carved into storm-cleats, sheaves and shrine finials. |
| **Coastal Strand Ironwood** | `beachsheoak` | `Fuel` | **Wood/Yield:** fuel (smokeless charcoal), timber | Burns nearly smokeless for veiled night forging at Bare-Stone Port; Frankia root nodules fix nitrogen in sterile scoria. |
| **Emerald-Sap Nickel Shrub** | `nickelphyllanthus` | `Fuel` `Reagent` | **Wood/Yield:** fuel | Hyperaccumulates >12% nickel in vivid emerald phloem; calcined into bio-ore ash reagent for nickel-steel. |
| **Garnierite Cinder-Scrub** | `nickelmyrtle` | `Fuel` `Medicinal` | **Wood/Yield:** fuel | Hyperaccumulates nickel on olivine-scoria; calcined ash enriches nickel-steel crucible charges. |
| **Leeward Salt-Naupaka** | `saltnaupaka` | `Medicinal` | **Wood/Yield:** none | Fleshy coastal leaves crushed as a soothing salt-burn poultice and anti-fogging spyglass wipe. |
| **Leeward Sea-Tamanu** | `seatamanu` | `Fuel` `Medicinal` | **Wood/Yield:** timber (ship-ribs), knees, carving, resin | Crooked interlocking-grain coastal hardwood prized for smuggler lugger ribs and knees; pressed nut oil caulks hull seams. |
| **Olivine Maquis She-Oak** | `olivinesheoak` | `Fuel` | **Wood/Yield:** fuel (dense ironwood), hafts | Hot-burning ultramafic ironwood fuel and tool hafts; nitrogen-fixing root nodules enrich barren olivine lapilli. |
| **Palagonite Sea-Arch Spleenwort** | `archfern` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** spleenwort frond | Salt-tolerant tuff-ledge fern chewed by sea-arch lookouts as an antiscorbutic green. |
| **Palagonite Spring-Fern and Cress Mat** | `tuffcress` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** spring cress, fiddlehead | Marks potable freshwater palagonite-contact aquitard springs on a riverless island. |
| **Salt-Wedge Crater Laurel** | `batteredlaurel` | `Fuel` | **Wood/Yield:** timber, fuel<br>**Edible:** laurel drupe | Dense salt-cured framing timber and charcoal wood (wood = 255). |
| **Smuggler-Sound Canopy Kelp** | `soundkelp` | `Medicinal` | **Wood/Yield:** fertiliser<br>**Edible:** kelp frond | Submarine canopy kelp manuring walled cinder-terraces and burning to potash-soda ash. |
| **Spray-Cliff Sea-Fennel** | `cliffsamphire` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** pickled sea-fennel | Aromatic blue-glaucous spray-cliff umbel pickled in vinegar casks against sea-scurvy. |
| **Summit Cloud-Cistern Cushion** | `plugcushion` | `Fuel` | **Wood/Yield:** fibre (leaf-down), water reservoir | Silvery rosette bases trap potable cloud-mist cistern water on the riverless +868 m plug; leaf-wool spun as dry tinder. |
| **Upturned Collar Scour-Horsetail** | `coalhorsetail` | `Medicinal` | **Wood/Yield:** none | Silica-armoured jointed stems on upturned coal=201 collar seeps bundled to sand hull planking and polish brass. |

### Biome: `catch`
*Total qualifying species: **6** (Medicinal: 3, Reagent: 0, Fuel: 5)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Brine lamp** | `brinelamp` | `Medicinal` | **Wood/Yield:** none | Krator's: a succulent whose salt glands crust its leaves in crystal, so a stand glitters at low sun. THE MEDICINE: the crusted leaf, steeped, is a salt-and-bitters remedy for heat sickness. |
| **Dune shrub (sand juzgun)** | `broom` | `Fuel` | **Wood/Yield:** fuel (the best on the sand)<br>**Edible:** young shoots (fodder) | A leafless broom of green jointed twigs; its fruit are bristly red balls the wind rolls over the sand. |
| **Euphrates poplar** | `poplar` | `Fuel` `Medicinal` | **Wood/Yield:** timber (twisted), fuel | The tugai tree: it lives on groundwater ten metres down and dies standing when the water falls. Its dead stand a century. The resin (poplar "tears") is a salve. |
| **Fallen poplar wood** | `deadwood` | `Fuel` | **Wood/Yield:** fuel | Bleached, iron-hard: the caravans burn it at the oases. |
| **Salt cedar** | `tamarisk` | `Fuel` `Medicinal` | **Wood/Yield:** fuel, poles<br>**Edible:** manna (the sweet crust its scale insects leave on the twigs) | Builds its own hill: the sand it traps piles into a cone under it (a nebkha), metres high. Salt crystals glitter on its twigs. |
| **Saltbush** | `saltbush` | `Fuel` | **Wood/Yield:** fuel<br>**Edible:** leaves (salty greens) | Silver-grey mounds on the salt's edge; the caravans' beasts browse it. |

### Biome: `clivobredos`
*Total qualifying species: **8** (Medicinal: 5, Reagent: 3, Fuel: 1)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Husk-velvet (Marvosamos)** | `huskmoss` | `Medicinal` | **Wood/Yield:** none | Dried felt is sure flint-tinder, styptic wound powder, and boiled for warm ochre wool dye (Marvosamos). |
| **Lithophagic rock-dissolution terrace skirt (Clivolicos)** | `etchskirt` | `Reagent` | **Wood/Yield:** none | Acid-secreting basal holdfast skirt etching horizontal rimstone benches into limestone scarp faces; scraped for stone-etching acid paste. |
| **Noon-updraft spore-turret rosette (Anatlocoros)** | `sporerim` | `Fuel` `Reagent` | **Wood/Yield:** tinder | Exhale-lip ballistic spore rosette firing dry flash-powder spore puffs into peak afternoon thermal updrafts. |
| **Plume-chalice (Tepekrateros)** | `warmcup` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** fleshy sweet chalice rim, stewed or roasted (Tepekrateros) | Steeped cup broth drunk by Talovolci climbers as a warming physic remedy against high-pass chill. |
| **Plume-vane (Venosaglos)** | `sporesail` | `Reagent` | **Wood/Yield:** none | Split chitinous vane ribs woven into windproof pack-baskets (Venosaglos); trapped spore-meal used as alchemical reagent flux. |
| **Sump-sieve mat (Lutosagros)** | `sumpfilter` | `Medicinal` | **Wood/Yield:** none | Pressed mat mucilage yields a cooling poultice balm and sponge cleanser (Lutosagros) for straining turbid sump water. |
| **Throat comb** | `comb` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** comb cake (Combocacos): the catch pressed; a different poison each month | Every poison the jungle's spores carry: a Talovolci knows which month's cake is safe. |
| **Winter cold-breath trap-rosette (Nixtokrateros)** | `coldcup` | `Medicinal` | **Wood/Yield:** none | Dense-air scarp-foot rosette opening during winter reverse-stack cold down-drafts; mucilage salve numbs frost-burn. |

### Biome: `compasshills`
*Total qualifying species: **18** (Medicinal: 13, Reagent: 4, Fuel: 13)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Cuesta Autumn Saffron** | `saffroncrocus` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** saffron stigma | Hand-plucked crimson stigmas traded down Ham-Tsek as high-value golden dye and spice. |
| **Cuesta Golden Broom** | `goldenbroom` | `Fuel` | **Wood/Yield:** fiber, weaving, fuel | Retted green whip-shoots spun into rot-resistant non-ferrous haulage cordage, quarry baskets, and golden-yellow dye. |
| **Cuesta Strawberry-Tree** | `cuestaarbutus` | `Fuel` `Medicinal` | **Wood/Yield:** carving, charcoal, tannin<br>**Edible:** arbutus berry | Close-grained madrone turnery wood for non-magnetic Pioneer instrument cases; fermented crimson fruit cordial and astringent bark tan. |
| **Cuesta Terebinth Iron-Pistache** | `ironpistache` | `Fuel` `Medicinal` | **Wood/Yield:** timber, carving<br>**Edible:** pistache nut | Hard non-sparking mallet and wedge handle timber prized inside Lodestone cryo-tunnels; turpentine resin. |
| **Dip-Slope Carob** | `sunnycarob` | `Fuel` | **Wood/Yield:** timber, carving, fuel<br>**Edible:** carob pod | Sweet drought-hardy pods ground into trail flour for Lodestone delver cantons; uniform seeds used by Court of the Amber Seal factors as carat bullion weights. |
| **Flux-Leaf Compass-Shrub** | `compassbush` | `Fuel` `Medicinal` `Reagent` | **Wood/Yield:** fuel | Aromatic mastic-like resin chewed by delvers; calcined iron-rich leaf ash ground into fine magnetic-ink pigment and reagent. |
| **Gossan Copper-Magnetite Whorl-Heath** | `gossanwhorlheath` | `Fuel` | **Wood/Yield:** fuel | Metallophyte ore indicator whose rust-violet bell whorls mark oxidized copper-magnetite gossan veins and quench-slag pockets; dense root-burl turnery. |
| **Iron-Seep Maidenhair Fern** | `seepmaidenhair` | `Medicinal` | **Wood/Yield:** none | Demulcent pectoral frond syrup brewed by delvers and river boatmen against fine magnetite-sand dust cough. |
| **Labdanum Cistus Rock-Rose** | `cistusrockrose` | `Fuel` `Medicinal` | **Wood/Yield:** fuel, resin | Sticky fragrant labdanum oleoresin combed from summer shoots with bronze rakes for waterproof leather sealant, incense, and tinder. |
| **Limestone Hollow-Stem Asphodel** | `cuestaasphodel` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** roasted asphodel tuber | Dried root-tubers ground into cobbler and bookbinder paste glue for Pioneer geodetic ledgers; soothing skin balm. |
| **Magnetite-Crevice Spleenwort** | `magnetitespleenwort` | `Medicinal` `Reagent` | **Wood/Yield:** none | Calcined iron-chelating frond ash yields fine magnetic rouge reagent for polishing bronze mirrors and Pioneer compass jewel-bearings; high-field lodestone indicator. |
| **Red-Berry Cuesta Juniper** | `cuestajuniper` | `Fuel` `Medicinal` `Reagent` | **Wood/Yield:** carving, fuel<br>**Edible:** juniper berry | Fragrant rot-proof survey-stake wood and spiced berry extract. |
| **Rosemary and Cuesta Bunchgrass Macchia** | `macchiasage` | `Fuel` `Medicinal` | **Wood/Yield:** fuel, thatch<br>**Edible:** rosemary herb | Distilled essential oil rub and dry kindling tinder. |
| **Tor-Edge Ferro-Moss** | `ferrotuft` | `Reagent` | **Wood/Yield:** none | Brushed with tin-bronze combs to harvest pure single-domain magnetite sand for hourglasses and compass fluid reagent. |
| **Umbrella Cuesta Stone Pine** | `stonepine` | `Fuel` | **Wood/Yield:** timber, resin<br>**Edible:** pine nut | Straight structural timber for river barges and oil-rich edible pine kernels. |
| **Web-Cleaver Canyon Oleander** | `gorgeoleander` | `Fuel` `Medicinal` | **Wood/Yield:** fuel | Bitter leaf decoction boiled as insect-repellent timber wash for Ham-Tsek ferry barges and silk-bale warehouses. |
| **Weeping-Amber Storax** | `amberstorax` | `Fuel` `Medicinal` | **Wood/Yield:** timber, resin | Weeping golden ria-amber balsam tapped along the northern Weeping Valley seam by Pioneers engineers and Sap-Breakers to boil dielectric coil-varnish for hydro-dynamos and silk-wrapped telegraph coils. |
| **Wild Cuesta Whorl-Olive** | `whorlolive` | `Fuel` `Medicinal` | **Wood/Yield:** carving, fuel<br>**Edible:** whorl-olive | Pressed for golden culinary and lamp oil, soap, and tunnel-leather dressing. |

### Biome: `copperglacier`
*Total qualifying species: **1** (Medicinal: 0, Reagent: 0, Fuel: 1)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Verdigris cushion** | `cushion` | `Fuel` | **Wood/Yield:** fuel (dried) | A hard dome of tiny leaves packed against the wind. It takes up copper: on the copper ground it is verdigris, elsewhere sage. |

### Biome: `crater-drylands`
*Total qualifying species: **9** (Medicinal: 6, Reagent: 0, Fuel: 5)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Ash broom** | `broom` | `Fuel` | **Wood/Yield:** fuel | Yellow in the regrowth; burns like paper. |
| **Chaparral** | `chaparral` | `Fuel` | **Wood/Yield:** fuel | The fuel of the next fire. |
| **Fire lily** | `firelily` | `Medicinal` | **Wood/Yield:** none | Flowers in the char within weeks of a fire, before anything is green. |
| **Frill-tree** | `frill` | `Fuel` | **Wood/Yield:** fuel<br>**Edible:** roasted seed | The seed is gathered from the ash after a fire, roasted and ground: the first harvest of a burn. |
| **Ghost gum** | `ghostgum` | `Fuel` `Medicinal` | **Wood/Yield:** timber, poles | The white powder on the bark is a sunscreen; a gum crack yields a red resin for wounds. |
| **Prism mallee** | `prismmallee` | `Fuel` `Medicinal` | **Wood/Yield:** fuel, tool handles<br>**Edible:** nectar | The lignotuber burns slow and hot: the Scyvoi dig dead ones for charcoal. The leaf oil is a salve. |
| **Propeller crassula** | `crassula` | `Medicinal` | **Wood/Yield:** none | — |
| **Red buckwheat** | `buckwheat` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** seed | — |
| **Tree aloe** | `treealoe` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** nectar | The leaf gel dresses burns; riders carry a cut leaf for their mounts' scorched feet. |

### Biome: `crook`
*Total qualifying species: **22** (Medicinal: 14, Reagent: 3, Fuel: 9)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Alpine Cobalt Snow-Gentian (Gentiana)** | `cobaltgentian` | `Medicinal` | **Wood/Yield:** none | Intensely bitter alpine root steeped by pass drovers as a digestive tonic and fever physic. |
| **Benihi Cloud Red-Cypress** | `redcypress` | `Medicinal` | **Wood/Yield:** timber | Aromatic rot-proof benihi heartwood shot down mountain flumes for Hueru-Kuran and Ark-Fleet hulls; distilled leaf incense. |
| **Bone-White Wind-Fluted Seed-Chimney** | `seedchimney` | `Fuel` | **Wood/Yield:** fuel, instrument<br>**Edible:** parched oily seed | Hollow bone-white stalks set on pass cairns as wind-flutes and Silent Vales hush boundary markers. |
| **Burnished Skarn-Cedar** | `rustcedar` | `Reagent` | **Wood/Yield:** timber | Iron-hard waterwheel-axle timber; shed metallic bark scales smelted as bio-ore indicator flux. |
| **Cascade Salmonberry (Rubus spectabilis)** | `salmonberry` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** salmonberries, peeled spring-sprout | Early-summer ruby-and-gold berries eaten fresh or dried into berry-cakes; astringent leaf tea. |
| **Celadon Canopy Cup-Sponge** | `canopycup` | `Medicinal` | **Wood/Yield:** none | Soft sterile rainwater sponge harvested from windfall limbs for surgical dressing. |
| **Chasm Rhododendron** | `gorgerhodo` | `Fuel` | **Wood/Yield:** fuel, carving | Dense tool-handle wood; spring blossoms yield cliff-honey. |
| **Crookshore Sitka Spruce** | `coastspruce` | `Fuel` `Medicinal` | **Wood/Yield:** timber<br>**Edible:** spruce tip | High strength-to-weight mast and spar timber; antiscorbutic young shoots and pitch resin. |
| **Golden Swamp-Lantern (Lysichiton)** | `swamplantern` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** roasted rootstock | Waxy broad leaves wrap fish in earth-ovens; dried rootstock ground in famine and used as a poultice. |
| **Iron-Seep Golden Saxifrage (Chrysosplenium)** | `ironsaxifrage` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** peppery greens | Crisp iron-rich spring greens gathered along rimstone seeps as an antiscorbutic salad. |
| **Lithistid Basalt Chimney-Sponge** | `basaltchimney` | `Reagent` | **Wood/Yield:** none | Ground siliceous desma-grit used as abrasive paste for nephrite wire saws; alchemical reagent. |
| **Malachite-Rind Cushion-Heath** | `malachitecushion` | `Fuel` | **Wood/Yield:** fuel | Dried copper-crusted domes burn with a bright emerald-green flame in high-pass cairn beacons; copper indicator. |
| **Moraine Plume-Cottongrass (Eriophorum)** | `tarncottongrass` | `Fuel` | **Wood/Yield:** weaving, tinder | Silky white seed-plumes twisted into slow-burning stone-lamp wicks and warm parka down. |
| **Nephrite-Bench Sword-Fern (Polystichum)** | `gorgeswordfern` | `Fuel` `Medicinal` | **Wood/Yield:** thatch, bedding<br>**Edible:** baked rhizome | Tough evergreen fronds layer Hueru-Kuran steam-pits; spore-poultice soothes nettle and burn stings. |
| **Porcelain-Margin Jade-Fern** | `skarnfern` | `Reagent` | **Wood/Yield:** none | Prospector indicator for nephrite-jade lenses; calcined fronds yield white porcelain-glaze flux reagent. |
| **Riparian Red Alder (Alnus rubra)** | `gorgealder` | `Fuel` `Medicinal` | **Wood/Yield:** fuel, carving, dye | Sweet smokehouse wood for curing fish; inner bark steeped for red-orange net dye and astringent wash. |
| **Spun Frost-Glass Silica Sedge** | `frostsedge` | `Fuel` | **Wood/Yield:** thatch, fuel | Silica-stiffened tussocks gathered as dry spark-tinder and pot-scourers. |
| **Surf-Bench Cushion-Sponge** | `spraycushion` | `Medicinal` | **Wood/Yield:** none | Boiled elastic spongin core used for boat-bailing pads and wound sponges. |
| **Thermogenic Hearth-Ring Rosette** | `hearthring` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** roasted starch-taproot | Autumn-dug starch taproot dried by mountain drovers; warm bracts bound over frostbitten fingers. |
| **Thorny Gorge-Panax** | `devilsclub` | `Medicinal` | **Wood/Yield:** none | Peeled root-bark prized by Hueru-Kuran and Dzagh-Vardzi healers as a wound poultice and fever remedy. |
| **Vardzieti Canyon Yew (Taxus)** | `canyonyew` | `Medicinal` | **Wood/Yield:** carving, bowwood<br>**Edible:** sweet red-arils | Dense elastic heartwood prized by Vardzieti bowyers for composite canyon bows and instrument pegs. |
| **Vardzieti Silver Fir** | `silverfir` | `Fuel` `Medicinal` | **Wood/Yield:** timber, resin | Straight flume-trestle timber and clear antiseptic blister resin. |

### Biome: `cut`
*Total qualifying species: **7** (Medicinal: 6, Reagent: 0, Fuel: 1)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Circle lichen** | `circlelichen` | `Medicinal` | **Wood/Yield:** none | Scraped and steeped as an antiseptic wash (as Usnea). |
| **Culm-chamber bracket** | `chamberfungus` | `Fuel` | **Wood/Yield:** tinder (punk) | Tough ochre brackets fruiting inside bitten-open hyperbamboo chambers. |
| **Dusk-echo marsh-lily** | `echolily` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** bulbs (roasted) | Pale blue-white marsh-lilies blooming in the open water lanes between ring-reed bands. |
| **Face-crack thyme** | `prismthyme` | `Medicinal` | **Wood/Yield:** seasoning<br>**Edible:** leaves | Aromatic mat-thyme colonising horizontal bedding cracks on the mid cut-walls. |
| **Lip-ledge saxifrage** | `rimsaxifrage` | `Medicinal` | **Wood/Yield:** none | White-starred cushion saxifrage gripping the windswept 5 km cut lip. |
| **Node-mist sundew** | `bamboodew` | `Medicinal` | **Wood/Yield:** none | Sticky crimson sundew rosettes around hyperbamboo shoot beds; steeped for coughs. |
| **Notch-spore puffball** | `bittenpuff` | `Medicinal` | **Wood/Yield:** styptic spores<br>**Edible:** young fruiting body | Dark-banded puffball fruiting on decaying hyperbamboo litter. |

### Biome: `dambasins`
*Total qualifying species: **6** (Medicinal: 3, Reagent: 0, Fuel: 5)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Bilge rust-fern** | `rustfern` | `Medicinal` | **Wood/Yield:** none | Fronds growing in shaded iron-oxide hull interiors; ash used as styptic wound powder. |
| **High-water strand tamarisk** | `strand_tamarisk` | `Fuel` `Medicinal` | **Wood/Yield:** firewood, tool handles | Salt-excreting shrub marking fossil shorelines above the breached dam floor. |
| **Lakebed saxaul** | `saxaul` | `Fuel` | **Wood/Yield:** fuel (dense metalworking charcoal) | Deep-rooted dry-basin shrub prized by Boatmurder rivet-cutters for forge charcoal. |
| **Oxide rebar-moss** | `rebar_moss` | `Fuel` | **Wood/Yield:** tinder | Rust-tolerant bryophyte felting sheared dam rebar and iron hull seams. |
| **Silt-channel Euphrates poplar** | `poplar` | `Fuel` `Medicinal` | **Wood/Yield:** timber, firewood | Lines incised post-breach underfit channels across the dry reservoir floor; bark boiled for fevers. |
| **Tufa-strand calcite bush** | `calcitebush` | `Fuel` | **Wood/Yield:** fuel | Woody calciphile tracing the 900 m and 1,050 m pre-breach palaeolake bathtub rings. |

### Biome: `doubledelta`
*Total qualifying species: **16** (Medicinal: 10, Reagent: 2, Fuel: 5)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Bitumen-Reed (Juncus bituminosus)** | `brimreed` | `Fuel` | **Wood/Yield:** fuel (resin-wicks) | Pith dipped in seep-bitumen makes waterproof storm-torches. |
| **Cable-Lotus (Nelumbo funis)** | `tetherpad` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** lotus-root, lotus-seed | Starchy rhizome dug in dry-season lows; astringent medicinal seed-head tea. |
| **Clap-Plume Hydroid (Aglaophenia mordax)** | `snaphydroid` | `Medicinal` | **Wood/Yield:** none | Diluted nematocyst vinegar-wash used by Ria boatmen as a counter-irritant liniment. |
| **Distributary Silica Scour-Rush (Equisetum giganteum)** | `silicarush` | `Medicinal` | **Wood/Yield:** none | High-opal jointed stems bundled to polish Ria-amber cabochons, horn lantern panes and skiff oars. |
| **Giant Delta Reed-Mace (Typha domingensis)** | `bayoucattail` | `Fuel` | **Wood/Yield:** thatch, weaving, tinder, insulation<br>**Edible:** cattail pollen, rhizome | Split leaves caulk barrel staves and weave mats; seed-down stuffs waterproof life-floats and catches sparks. |
| **Great Chimney-Sponge (Oscularia turris)** | `chimneysponge` | `Medicinal` `Reagent` | **Wood/Yield:** none | Cut outer spongin-felt cured as surgical dressings, shock-absorbing brigandine padding, water filters, and reagent silica-ash. |
| **Headland Sea-Cypress (Cupressus litoralis)** | `bluffcypress` | `Medicinal` | **Wood/Yield:** timber (slipway piles, chests) | Resinous water-resistant timber for lower bench slipway rails. |
| **Levee White Spider-Lily (Crinum americanum)** | `bayoulily` | `Medicinal` | **Wood/Yield:** weaving | Mucilaginous bulbs sliced by delta skiff-crews as an antiseptic wound poultice. |
| **Maritime Bluff Oak (Quercus maritima)** | `bluffoak` | `Fuel` | **Wood/Yield:** timber (ship frames, heavy joinery), firewood<br>**Edible:** acorn | Dense bluff timber safely above the tsunami trimline; tanbark cures fishing nets. |
| **Maritime Stone-Pine (Pinus maritima)** | `bluffpine` | `Fuel` | **Wood/Yield:** timber (masts, spars), resin<br>**Edible:** pine nut | Tapped for turpentine pitch blended with delta bitumen. |
| **Pneumatophore Bellows-Reed (Phragmites follis)** | `bellowsreed` | `Fuel` | **Wood/Yield:** thatch, weaving, fuel (dried reed)<br>**Edible:** young shoot | Split culms woven into duck-blinds, skiff fenders, and floating mat-rafts. |
| **Rainbow Seep-Mat (Bituminaria iridescens)** | `tarfelt` | `Medicinal` | **Wood/Yield:** none | Scraped with bitumen pitch as antiseptic marine hull-caulking and waterproof boot salve. |
| **Sacred Pink Delta-Lotus (Nelumbo nucifera)** | `deltalotus` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** sacred lotus seed, lotus rhizome | Crisp starchy rhizomes and protein-rich nuts harvested from slackwater ponds; petals dried for calming tea. |
| **Scoured Blue-Clay Ria-Amber Nodule (Succinum riaense)** | `riaamber` | `Medicinal` | **Wood/Yield:** none | Golden and cherry fossil resin prized for electrostatic insulators, liquid-amber compasses, succinic varnish, and medicinal incense. |
| **Shell-Ridge Morning-Glory (Ipomoea pes-caprae)** | `chenierglory` | `Medicinal` | **Wood/Yield:** cordage (rough binding) | Trailing runners arrest wind-blown shell sand on chenier ridges; leaves steeped as a poultice. |
| **Venus-Lattice Tower (Euplectella riaensis)** | `glassbasket` | `Reagent` | **Wood/Yield:** none | Calcined spicule-glass cullet reagent for optical lantern glassmaking and fine polishing powder. |

### Biome: `drownlands`
*Total qualifying species: **14** (Medicinal: 6, Reagent: 6, Fuel: 8)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Alkaliphile Brucite-Rim Shelf** | `limeshelf` | `Reagent` | **Wood/Yield:** none | Calcined into pure slaked lime mortar and flux reagent. |
| **Blue-Bleed Skerry Scrub (Pycnandra thalassia)** | `tealcoppice` | `Fuel` | **Wood/Yield:** fuel | Harvested on 3-year coppice rotation and calcined with local coal into rich green nickel-oxide bio-ore ash. |
| **Intertidal Brucite-Aragonite Chimney** | `brucitestack` | `Medicinal` `Reagent` | **Wood/Yield:** none | Natural pH-11 pool water used by Ark-Wards to saponify whale-oil soap and degrease Paktong castings; soft brucite chalk reagent. |
| **Jade-Phloem Nickel Shrub (Phyllanthus balgooyi)** | `skerryphyllanthus` | `Fuel` `Reagent` | **Wood/Yield:** fuel | Coppiced ultramafic hyperaccumulator calcined into 16% nickel-oxide bio-ore ash reagent for Paktong charges. |
| **Laterite Maquis She-Oak (Gymnostoma deplancheanum)** | `gymnostoma` | `Fuel` | **Wood/Yield:** fuel (dense, hot) | Hot-burning ironwood fuel; Frankia root nodules enrich laterite. |
| **Leeward Strand Ironwood (Casuarina equisetifolia)** | `skerrycasuarina` | `Fuel` | **Wood/Yield:** fuel (smelter charcoal), timber | Dense slow-burning charcoal wood prized for Paktong crucible furnaces; nitrogen-fixing strand roots. |
| **Libration Visor Rock-Oyster (Saccostrea librata)** | `skerryoyster` | `Reagent` | **Wood/Yield:** none<br>**Edible:** rock oyster | Harvested at low libration water; shells calcined in shore clamps for hydraulic limewash and flux. |
| **Ochre-Turquoise Shoal Bioherm (Spongocorallum aestuarium)** | `spongecoral` | `Medicinal` `Reagent` | **Wood/Yield:** none | Elastic hull-caulking sponge and calcined lime-silica flux reagent. |
| **Pneumatophore Grey-Mangrove (Avicennia marina)** | `greymangrove` | `Fuel` | **Wood/Yield:** knees, fuel, tannin<br>**Edible:** leached propagule | Elastoplastic intertidal boat-rib knees and smokehouse fuel; bark yields astringent net preservative. |
| **Refuge-Crown Candelabra Araucaria (Araucaria rulei)** | `araucaria` | `Fuel` | **Wood/Yield:** timber (straight mastwood), resin | Storm-safe refuge crown spar timber strictly above +48 m megatsunami trimline. |
| **Skerry Niaouli Paperbark (Melaleuca quinquenervia)** | `skerrypaperbark` | `Fuel` `Medicinal` | **Wood/Yield:** bark (waterproof caulking sheets), fuel | Thick spongy paperbark stripped in sheets to caulk twin-hull seams; aromatic cajeput leaf oil. |
| **Strand Salt-Naupaka (Scaevola taccada)** | `skerrynaupaka` | `Medicinal` | **Wood/Yield:** none | Salt-succulent leaves crushed as a soothing poultice for alkali-sinter and salt burns. |
| **Teal-Sap Prop-Wood (Rhizophora pycnandroides)** | `verdigrismangrove` | `Fuel` `Medicinal` | **Wood/Yield:** timber (worm-proof ship-knees), fuel | Worm-proof boat knees; coppiced limbs burned by cFlit-qBon into 18-24% nickel bio-ore ash for Paktong smelting. |
| **Tethered Buoy-Kelp (Macrocystis ancoratum)** | `shoalkelp` | `Medicinal` `Reagent` | **Wood/Yield:** none<br>**Edible:** kelp blade | Burned for potash-iodine ash reagent and boiled with alkaline spring water into salt-lathering marine soap. |

### Biome: `eastabyss`
*Total qualifying species: **3** (Medicinal: 3, Reagent: 0, Fuel: 2)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Beard oak** | `beardoak` | `Fuel` `Medicinal` | **Wood/Yield:** fuel, boat ribs | The beard moss stuffs mattresses and dresses wounds. |
| **Bell-bark** | `bellbark` | `Medicinal` | **Wood/Yield:** timber<br>**Edible:** scalefruit | Pods on the trunk and the boughs; the pale bark is a fever tea. |
| **Shelf umbrella-tree** | `umbrella` | `Fuel` `Medicinal` | **Wood/Yield:** light timber, fuel | A bark tea for the gut. |

### Biome: `ebadlands`
*Total qualifying species: **15** (Medicinal: 15, Reagent: 0, Fuel: 6)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Big sagebrush** | `sage` | `Fuel` `Medicinal` | **Wood/Yield:** fuel | Burned to smudge; a bitter tea for colds. |
| **Ember crown** | `embercrown` | `Medicinal` | **Wood/Yield:** none | The pods hold a burning sap: a blistering plaster, never food. |
| **Engelmann spruce** | `spruce` | `Medicinal` | **Wood/Yield:** timber<br>**Edible:** young tips | Tips steeped against scurvy; resonant wood for instruments. |
| **Fremont cottonwood** | `cottonwood` | `Fuel` `Medicinal` | **Wood/Yield:** carving, fuel<br>**Edible:** catkins | The roots are carved into dolls; canyon grape climbs its limbs. |
| **Gambel oak** | `oak` | `Fuel` `Medicinal` | **Wood/Yield:** fuel, tool handles<br>**Edible:** acorns (leached) | Acorns leached of their tannin and ground for meal. |
| **Giant umbel** | `umbel` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** seed (as a spice) | The dried seed is a sharp, caraway-like spice; the sap burns skin in the sun. |
| **Maidenhair fern** | `fern` | `Medicinal` | **Wood/Yield:** none | The hanging gardens of the canyon seeps. |
| **Moss and lichen** | `moss` | `Medicinal` | **Wood/Yield:** none | — |
| **Pinyon pine** | `pinyon` | `Fuel` `Medicinal` | **Wood/Yield:** fuel, posts<br>**Edible:** pine nuts | The cones are roasted open for their nuts; the pitch seals baskets and dresses wounds. |
| **Prickly pear** | `pear` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** tunas, young pads | Red tunas, peeled; young pads fried. |
| **Quaking aspen** | `aspen` | `Medicinal` | **Wood/Yield:** poles, light timber<br>**Edible:** inner bark (famine) | The powdery bloom on the bark is a sunscreen; the bark a fever tea. |
| **Red buckwheat** | `buckwheat` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** seed | — |
| **Rubber rabbitbrush** | `rabbitbrush` | `Medicinal` | **Wood/Yield:** none | A yellow dye from the flowers. |
| **Subalpine fir** | `fir` | `Fuel` `Medicinal` | **Wood/Yield:** timber, poles<br>**Edible:** young tips | The resin blisters on the bark are a salve. |
| **Utah juniper** | `juniper` | `Fuel` `Medicinal` | **Wood/Yield:** fence posts, fuel<br>**Edible:** berries (as a spice) | The dusty blue berries season meat and brew; the shredded bark is tinder and cradle-board padding. |

### Biome: `ehighlands`
*Total qualifying species: **15** (Medicinal: 14, Reagent: 0, Fuel: 6)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Combed beech** | `beech` | `Fuel` | **Wood/Yield:** timber (the best on the wall: ships' knees, the monks' book boards), fuel<br>**Edible:** beechmast (roasted) | The cool rainforest's tree on the wet face between the cloud and the firs: its tiers of small leaves thrown out toward the giant, its grey bark blotched with lichen. |
| **Combed fir** | `fir` | `Fuel` `Medicinal` | **Wood/Yield:** timber, fuel, pitch | The treeline's tree: straight in the forest under the crest, flagged higher up with its branches only on the giant side, and at the top a mat a hand high stretched toward the giant. Its pitch seals the herders' boats on the tarns. |
| **Combed laurel** | `laurel` | `Fuel` `Medicinal` | **Wood/Yield:** timber, fuel | The wet face's canopy tree: a laurel heavy with moss, its crown combed toward the giant and its epiphyte gardens thickest on that side. The leaves are a fever tea; the wood, hard and dark, goes down to Iziz. |
| **Epiphyte gardens** | `epi` | `Medicinal` | **Wood/Yield:** none | Orchids, ferns and mosses on every limb, thickest on the side that faces the giant. |
| **Gentian** | `gentian` | `Medicinal` | **Wood/Yield:** none | — |
| **Glass tower** | `glasstower` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** young stalk (peeled, bitter) | Makes pallidine in its bracts and roots. Moth larvae that feed on the roots store it; a fungus that infects them works most of it into a milder tonic (wormwick). The wild bees that work its hidden flowers carry it into their honey whole: tower honey, the dangerous version. |
| **High-Puna Ochre Bolster-Fungoid** | `eh_highland_fungoid` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** dried bolster slices | Non-emissive pleated high-altitude native bolster fungoid growing around bofedal margins and warm fumarole aprons; dried for altitude-sickness broth. |
| **Old man's beard** | `beard` | `Medicinal` | **Wood/Yield:** none | Hangs from every limb in the cloud: an antiseptic dressing. |
| **Paramo Giant-Rosette Frailejon (Espeletia)** | `eh_paramo_frailejon` | `Medicinal` | **Wood/Yield:** none | NE-leaning wool-skirted high-puna and treeline giant rosette; resinous leaves steep into chest-warming cough physic and stuff frost-proof mattresses. |
| **Poured cushion** | `cushion` | `Fuel` `Medicinal` | **Wood/Yield:** fuel (resin) | Cut and dried it burns hot with a resin smoke; a cushion takes a lifetime to grow a hand's depth, so the clans that cut them are cursed by the ones that do not. The resin is a salve for frostbite. |
| **Ragbark** | `ragbark` | `Fuel` `Medicinal` | **Wood/Yield:** fuel, carving | The bark peels in a hundred papery layers: a winter coat for the tree, kindling and writing paper for people. |
| **Snow wool** | `snowwool` | `Medicinal` | **Wood/Yield:** none | Fist-sized cones of white wool, the last plant below the snow. Moths sleep in the wool at night. |
| **Thorn cushion** | `thorn` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** flowers (in tea) | Tapped for its gum: a cut at the root crown weeps a white resin that sets hard. Traded down to the lowlands as a binder for paint and medicine. |
| **Tola** | `tola` | `Fuel` `Medicinal` | **Wood/Yield:** fuel | Resinous scrub; it smells of tar in the sun. |
| **Wormwick** | `wormwick` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** the stalk and the larva (dried) | A fungus's stalk out of a moth larva's head, in the turf near the glass towers. The fungus has worked the towers' pallidine into a mild tonic: worth its weight in silver in the lowland cities. Clans fight over the slopes in the spring. |

### Biome: `farside`
*Total qualifying species: **5** (Medicinal: 3, Reagent: 1, Fuel: 3)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Beach morning-glory** | `beachglory` | `Medicinal` | **Wood/Yield:** ['sand binder','poultice'] | steamed leaves medicinal remedy for strand-anemone stings |
| **Fog-catching coastal wax-myrtle** | `waxmyrtle` | `Fuel` `Medicinal` | **Wood/Yield:** ['aromatic lantern wax','tanbark','fuel'] | waxy berry rinds boiled for smokeless ship candles and medicinal balm |
| **Salt-cushion naupaka** | `strandnaupaka` | `Fuel` `Medicinal` | **Wood/Yield:** ['salt-burn poultice','foredune binder'] | crushed succulent leaves medicinal poultice for salt-spray burns |
| **Spray-rock samphire** | `rocksali` | `Reagent` | **Wood/Yield:** ['soda ash for glass']<br>**Edible:** pickled shoots | crisp aromatic shoots pickled in brine; autumn stems burned for soda flux |
| **Wind-sheared strand she-oak** | `strandcasuarina` | `Fuel` | **Wood/Yield:** ['kelp-kiln fuelwood','charcoal','windbreak'] | hot slow-burning ironwood charcoal for the lime and kelp kilns |

### Biome: `firebliss`
*Total qualifying species: **7** (Medicinal: 5, Reagent: 0, Fuel: 2)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Ash tussock** | `ashgrass` | `Fuel` | **Wood/Yield:** fuel (dried) | Hard tussocks that hold the ash slopes. |
| **Ash-slope mountain sorrel** | `calderasorrel` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** greens | Tart reddish-green leaf rosettes tucked beside pumice boulders; chewed by hunters for scurvy. |
| **Brimstone velvet-moss** | `fumarolemoss` | `Fuel` | **Wood/Yield:** packing; tinder (dried) | Bright chartreuse acid-tolerant moss mats on warm damp fumarole collars. |
| **Dwarf ash-willow** | `ashwillow` | `Medicinal` | **Wood/Yield:** kindling; wicker | Prostrate silvery-grey woody scrub anchoring scree and warm-rim banks; bark steeped for fever. |
| **Fireweed** | `fireweed` | `Medicinal` | **Wood/Yield:** food<br>**Edible:** shoots | Magenta spikes on new ash and burnt ground: the first plant back after a fall of ash. |
| **Highland flowers** | `flower` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** blossoms | Alpine saxifrage, gentians and golden aster carpeting the warm meadow floors; dried petals brewed as a calming tea. |
| **Hunter's wild thyme** | `kimrthyme` | `Medicinal` | **Wood/Yield:** seasoning<br>**Edible:** leaves | Aromatic purple-pink mats on sunny meadow benches; dried by Kimr and Fellgang hunters to cure meat. |

### Biome: `galvanic`
*Total qualifying species: **13** (Medicinal: 3, Reagent: 12, Fuel: 4)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Brine shunt** | `brineshunt` | `Fuel` | **Wood/Yield:** cordage, resin | Segmented sulfur-elastomer cable sheaths split lengthwise into waterproof conduit sleeves and acid-proof gasket rings. |
| **Cathode tower** | `cathodetower` | `Reagent` | **Wood/Yield:** none | Dense bronze-black magnetite and goethite chimney segments sawn into corrosion-proof electrolytic anodes and assaying touchstones. |
| **Compass vane** | `compassvane` | `Reagent` | **Wood/Yield:** none | Aligned single-domain greigite keel ribs prized by Rift surveyors as lodestone compass needles and magnetic prospecting indicators. |
| **Copper plume** | `copperplume` | `Reagent` | **Wood/Yield:** none | Peacock-tarnished bornite and chalcopyrite gill tufts calcined as a copper bio-ore indicator and iridescent green-violet glaze colorant. |
| **Gossan seep collar** | `gossanseep` | `Reagent` | **Wood/Yield:** none | Iridescent turgite and specular-hematite collars tracing the exact water-table sulfide contact for prospectors and ground into polishing rouge. |
| **Greigite sponge** | `greigitesponge` | `Reagent` | **Wood/Yield:** none | Knotted magnetic iron-sulfide skeletons dried as heavy-metal-sorbing filter sponges and catalytic reactor beds. |
| **Ion bladder** | `ionbladder` | `Medicinal` `Reagent` | **Wood/Yield:** none | Selective proton-exchange bladder membranes cured as osmotic dialysis skins, battery separators, and caustic-burn poultice wraps. |
| **Sphalerite web** | `sphaleriteweb` | `Fuel` `Reagent` | **Wood/Yield:** resin | Cross-linked sulfur-amber insulating resin melted into acid-proof caulking varnish and dielectric coil sealant. |
| **Store jar** | `jar` | `Reagent` | **Wood/Yield:** none | Mixed-valence magnetite-slurry bladders tapped for wet-cell capacitor electrolyte reagent; a cut sac bleeds rust and gives a 0.4 V tingle. |
| **Sulfur chimney** | `sulfurchimney` | `Fuel` `Medicinal` `Reagent` | **Wood/Yield:** fuel | Sublimed flower-of-sulfur vent collars gathered for acid distillation reagent, vulcanising flux, and antiparasitic skin salve. |
| **Sulfur runner** | `runner` | `Fuel` `Reagent` | **Wood/Yield:** fuel | Dead elemental-sulfur sheaths stripped cleanly from the mud as battery-grade sulfur reagent and blue-burning tinder. |
| **Vitriol mat** | `vitriolmat` | `Medicinal` `Reagent` | **Wood/Yield:** none | Excreted blue chalcanthite and white goslarite salt crust scraped as antiseptic wound wash, hide-currying mordant, and copper-blue pigment. |
| **Wire crust** | `crust` | `Reagent` | **Wood/Yield:** none | Scraped iron-zinc sulfide contact crust roasted as a smelting flux reagent and matte-black ceramic stain. |

### Biome: `geyser`
*Total qualifying species: **5** (Medicinal: 3, Reagent: 0, Fuel: 4)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Lodgepole pine** | `lodgepole` | `Fuel` | **Wood/Yield:** lumber, poles, fuel | The poles of a lodge. |
| **Nodding clubmoss** | `clubmoss` | `Medicinal` | **Wood/Yield:** none | Little upright trees of a clubmoss on the warm crust; the spores are a powder for burns. |
| **Thermal kanuka** | `kanuka` | `Fuel` `Medicinal` | **Wood/Yield:** firewood, tool handles<br>**Edible:** leaf tea | A tea of the leaves for fevers; the wood burns hot and clean. |
| **Warm reed** | `reed` | `Fuel` | **Wood/Yield:** thatch, fuel (dried) | Along the warm creek; cut and dried in the steam it is a quick, hot fuel. |
| **Yareta (cushion plant)** | `yareta` | `Fuel` `Medicinal` | **Wood/Yield:** fuel (its resin) | Burns hot; centuries old. |

### Biome: `gills`
*Total qualifying species: **2** (Medicinal: 1, Reagent: 0, Fuel: 1)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Lime collar** | `collar` | `Medicinal` | **Wood/Yield:** none | Lung salt (Lãg Solt), scraped from a charged collar at the end of the in-breath; cut at the out-breath it is the sulphide, Bhlo-Solt. |
| **Limewood** | `whitewood` | `Fuel` | **Wood/Yield:** fuel (poor) | Caps crusted with the mist's minerals. |

### Biome: `godshearth`
*Total qualifying species: **11** (Medicinal: 10, Reagent: 0, Fuel: 2)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Caldera climax hearth** | `calderahearth` | `Medicinal` | **Wood/Yield:** heat-pipe tubes (fallen)<br>**Edible:** hearth wax | The climax caldera form Dalab genepriests cross the rim to study. |
| **Caldera-wall primrose** | `basaltprimrose` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** blossoms | Rosy-magenta alpine primrose tucked into damp basalt talus crevices. |
| **Cathedral organ-hearth** | `siphonorgan` | `Medicinal` | **Wood/Yield:** great siphon pipes (fallen)<br>**Edible:** amber hearth wax | Multi-pipe veteran elders over deep ring-fracture heat junctions. |
| **Cathedral steam-siphon** | `cathedral_siphon` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** siphon wax crust | Fluted hydrothermal chimney-fungoid venting warm caldera vapour; waxy outer rind rendered into waterproof salve. |
| **Climax caldera hearth-tree** | `caldera_hearth` | `Medicinal` | **Wood/Yield:** pipes (fallen stalks only)<br>**Edible:** hearth tallow wax | Climax thermosynthetic heat-pipe giant with quicksilver-jade day spindle and black night/eclipse radiator fans. |
| **Dwarf caldera-willow** | `calderawillow` | `Medicinal` | **Wood/Yield:** kindling | Ankle-high prostrate willow creeping across sheltered cold swales; bark brewed for aches. |
| **Godshearth wool-star** | `snowedelweiss` | `Fuel` `Medicinal` | **Wood/Yield:** tinder (fluff) | Felted silver-white star-bracts on windswept high gravel ridges. |
| **Herders' frost-thyme** | `frostthyme` | `Medicinal` | **Wood/Yield:** seasoning<br>**Edible:** leaves | Aromatic purple-green mats grazed by Xanadui beasts on dry caldera benches. |
| **Pasture sinter-puffball** | `calderapuffball` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** young fruiting body | Pale ochre-cream meadow fungoid fruiting in late-summer frost turf; dry spores used as a styptic. |
| **Prism gentian** | `calderagentian` | `Medicinal` | **Wood/Yield:** none | Intense cobalt-blue frost-hardy trumpets dotting the Kobresia turf; roots steeped as a bitter digestive. |
| **Silica-socked dead hearth** | `bobbysock_ghost` | `Fuel` | **Wood/Yield:** pipes, fuel | Standing white geyserite-encrusted dead hearth stalk ('bobby-sock' silica collar) ringing migrated caldera vents. |

### Biome: `godstep`
*Total qualifying species: **15** (Medicinal: 11, Reagent: 2, Fuel: 7)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Basalt-joint sage** | `basaltsage` | `Fuel` `Medicinal` | **Wood/Yield:** fragrant kindling fuel, insect repellent smudge | Silvery-grey woody steppe wormwood rooting in basalt-joint soil; brewed as a bitter medicinal stomachic and burned to ward biting gnats at camp. |
| **Basalt-lip stonecrop** | `basaltstonecrop` | `Medicinal` | **Wood/Yield:** water-reservoir trail quencher<br>**Edible:** crisp succulent leaves | Plump bronze-green star rosettes storing meltwater in shallow basalt pockets; chewed raw as a thirst quencher or crushed as a cooling balm. |
| **Cinder-slope ephedra** | `cinderbroom` | `Fuel` `Medicinal` | **Wood/Yield:** light firewood fuel, tanbark tannin | Leafless jointed green-russet broom-shrub on dry scoria and talus; steeped by couriers as a potent medicinal respiratory and stamina stimulant. |
| **Crusts and lichens** | `crust` | `Fuel` `Medicinal` | **Wood/Yield:** rust-ochre and grey-green textile dyes, tinder scrapings | Black, grey-green and orange glass-loving lichens gripping weathered titanium-basalt flows; scraped for fast wool dyes and a styptic wound powder. |
| **Cushion plants** | `cushion` | `Fuel` `Medicinal` | **Wood/Yield:** resinous kindling fuel, wind-packing insulation | Tight wind-hard lava-pioneer domes rooted in weathered basalt joints; dried cushions burn hot on the treeless stair and brew a bitter altitude tea. |
| **Godostera trail-thyme** | `stairthyme` | `Medicinal` | **Wood/Yield:** antiseptic hygiene wash<br>**Edible:** aromatic trail spice, warming tea | Prostrate aromatic thyme cushions edging the cairned procession way; crushed leaves scent trail broth and yield an antiseptic oil. |
| **Hearth-rim bristle-moss** | `hearthbristle` | `Medicinal` | **Wood/Yield:** thermal-seep indicator, soft wound sponge | Velvety olive-gold moss thriving beside warm fault joints and fumarole margins; cools thermal burns as a medicinal poultice. |
| **Ilmenite-cup lichen** | `ilmenitecup` | `Fuel` `Medicinal` | **Wood/Yield:** titanium-iron ore indicator, tinder | Miniature stalked grey-silver goblet lichen accumulating titanium-iron dust on old benches; guides prospectors and yields an antibiotic wound wash. |
| **Moss skins** | `mossmat` | `Medicinal` | **Wood/Yield:** absorbent wound dressing, hygiene padding, pale green dye | Bright green moss carpets clinging to the shaded north faces of old scoria cones in step 2's black sand; prized as absorbent sphagnum-like dressing. |
| **Palagonite glass-crust** | `endolith` | `Reagent` | **Wood/Yield:** titanium-orange mineral pigment dye, glass-etching alchemical reagent | Vivid tangerine-orange endolithic crust colonizing weathered palagonite rinds (PLAN.md section 3); harvested for permanent mineral paint and alchemical flux. |
| **Playa alkali-bush** | `playasaltbush` | `Fuel` | **Wood/Yield:** soda-ash soap reagent and glass flux, dry twig fuel<br>**Edible:** salty leaves, parched seeds | Silvery succulent-leaved halophyte ringing storm-flooded playas; burned to white soda-ash for soap and glassmaking, with edible salty greens. |
| **Rille-wall lip-fern** | `rillefern` | `Medicinal` | **Wood/Yield:** dark brown-black ink and dye | Dark curled drought-resilient fern tucked inside shaded basalt column crevices; fronds steep into a warming medicinal chest-tea. |
| **Scoria-cinder cushion-pink** | `scoriapink` | `Medicinal` | **Wood/Yield:** saponin cleansing soap root, pale-pink dye | Tight grey-green rosette with pale rose blossoms on cinder cones; its crushed roots lather in cold water for trail hygiene and soothe skin chafing. |
| **Silt-pan glasswort** | `glasswort` | `Reagent` | **Wood/Yield:** alkali glassmaking flux reagent, crimson dye<br>**Edible:** crisp salty shoots | Jointed crimson-tipped fleshy stems along damp playa margins; crisp pickled shoots supply winter salt and its ash fluxes titanium glass. |
| **Step-crest frost-heather** | `frostheather` | `Fuel` | **Wood/Yield:** smoky resinous camp fuel, dark leather tannin<br>**Edible:** tart frost berries | Gnarled dark-evergreen dwarf heath with waxy bell-flowers on cold high-step benches; burns even damp and tans hide dark brown. |

### Biome: `greatchasm`
*Total qualifying species: **11** (Medicinal: 6, Reagent: 2, Fuel: 4)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Abyssal salt-tuft** | `salttuft` | `Reagent` | **Wood/Yield:** none<br>**Edible:** shoot | Jointed halophytic shoots thriving at 1.86 atm in the Deep's komatiite salt hollows; gathered for trail salt and potash flux. |
| **Basalt bottle-root** | `basaltbottle` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** tuber | Swollen cork-barked caudex bulbs wedged in colonnade scree; roasted as caravan staple, bitter outer bark used as antiseptic poultice. |
| **Bench grey-cushion** | `greycush` | `Fuel` | **Wood/Yield:** fuel (resin-rich dry kindling) | Dense ash-grey dome of fused stems with a rust heart; grazed by goats and burned as smokeless watch-fire fuel. |
| **Chasm crust-rosette** | `rosette` | `Medicinal` | **Wood/Yield:** none | Flat spiral grey-teal resurrection crust that uncurls after rare cloudbursts; steeped for heat-exhaustion tonic. |
| **Dike pleat-column** | `pleatcolumn` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** pulp | Fluted accordion-ribbed water-reservoir column in basalt dike shade; tapped by Coyote and Yuni caravans for sweet drinking water. |
| **Dike-rib silk-tuft** | `dikesilk` | `Fuel` | **Wood/Yield:** fibre (fine tinder and cordage) | Plumed pale-gold wind-catching seed tufts wedged into vertical dike-rib fissures; gathered as instant flint-tinder and snare twine. |
| **Furnace ember-scrub** | `ember` | `Fuel` | **Wood/Yield:** fuel (charcoal twigs) | Hard red-brown tubular scrub that flushes scarlet above 35 C; boiled for scarlet textile dye and burned for hot charcoal. |
| **Furnace scale-crust** | `furnacescale` | `Reagent` | **Wood/Yield:** none | Dark bronze overlapping heat-shielding plates hugging the blistering komatiite floor; dried as sun-visor scales and mineral flux. |
| **Headwall chaos-thorn** | `headwallthorn` | `Fuel` `Medicinal` | **Wood/Yield:** fuel (hot thorn-wood)<br>**Edible:** gum | Interlocking spine-domes on fractured mesa talus of the north headwall chaos; amber gum chewed for stamina and used as adhesive. |
| **Obsidian glass-moss** | `obsidianmoss` | `Medicinal` | **Wood/Yield:** none | Desiccation-tolerant dark velvet mats in micro-cracks of floor obsidian reviving on night dew; used to pack trade glass and as respiratory balm. |
| **Trench sac-brush** | `sacbrush` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** sac | Wax-sealed water sacs on wiry stems chewed by bench-road travellers and riding birds; sap cools heat blisters. |

### Biome: `greenstep`
*Total qualifying species: **7** (Medicinal: 6, Reagent: 0, Fuel: 2)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Basalt brook-cress** | `rillecress` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** greens | Peppery bright-green mats lining cold rilles and plunge outflows; eaten raw as winter greens. |
| **Cloud-deck rhododendron** | `cloudrhodo` | `Fuel` `Medicinal` | **Wood/Yield:** small gnarled firewood | Wind-sheared flowering shrub of the upper mist benches; leaves used externally as a liniment. |
| **Crozier wild ginger** | `spiralginger` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** rhizome | Right-handed spiral-sheathed understorey ginger with crimson bract torches; rhizomes steeped for joint warmth. |
| **Escargot begonia** | `begonia` | `Medicinal` | **Wood/Yield:** none | Spiral-leaved begonias in the wet shade (the S highlands' habit, PLAN.md section 3); a poultice for burns. |
| **Hanging moss** | `hangMoss` | `Fuel` | **Wood/Yield:** stuffing; fuel (tinder) | Long green-gold tresses off the boulders and fallen columns in the wet. |
| **Spiral-lip basalt orchid** | `voluteorchid` | `Medicinal` | **Wood/Yield:** none | Right-handed spiral-petalled lithophyte orchid perched on mossy boulders; dried tubers used as salep. |
| **Step staghorn clubmoss** | `mistclubmoss` | `Medicinal` | **Wood/Yield:** spores (flash-powder; wound dusting) | Forked velvet-green carpets on cool high benches and mist-swept rims. |

### Biome: `guilin`
*Total qualifying species: **6** (Medicinal: 2, Reagent: 0, Fuel: 4)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Camphor** | `camphor` | `Medicinal` | **Wood/Yield:** camphorwood (chests, carving: moths will not touch it) | The plain's great tree, its spring flush pale green to bronze. Camphor is distilled from the chipped wood: rubbed on for aches and itch, burnt against insects. |
| **Cliff scrub** | `scrub` | `Fuel` | **Wood/Yield:** firewood | The evergreen shrubs that clothe a tower's faces wherever a crack holds soil: loropetalum, sageretia, box-leaved holly. They are why the towers are green to their feet. |
| **Masson pine** | `massonpine` | `Fuel` | **Wood/Yield:** timber, resin (turpentine, torches) | Crooked pines on the towers' crests, leaning out over the cliffs with their needles in flat pads: the pine of every ink painting of this country. |
| **Ring-cupped oak** | `cliffoak` | `Fuel` | **Wood/Yield:** firewood, charcoal<br>**Edible:** acorns (leached, ground: acorn jelly) | The towers' scrub forest: small, dense, evergreen, gripping the soil pockets of every ledge and the dome. The acorns sit in cups ringed like a whorl; leached of their tannin they are ground into a jelly. |
| **Stone orchid** | `orchid` | `Medicinal` | **Wood/Yield:** none | Dendrobium on the bare rock: jointed yellow-green canes and sprays of white and pink flowers. The canes, dried and twisted into coils, are a tonic for the stomach and the throat; gatherers climb the towers on ropes for it. |
| **Yunnan pine** | `yunnanpine` | `Fuel` | **Wood/Yield:** timber, resin | The pine of the stone forest's floor: straighter than the Masson pine, its needles in threes, rooted in the soil between the blades. |

### Biome: `hearths`
*Total qualifying species: **4** (Medicinal: 3, Reagent: 0, Fuel: 1)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Dead stalk** | `stalkdead` | `Fuel` | **Wood/Yield:** pipes, fuel | A fallen stalk is a pipe ready-made. |
| **Hearth tree** | `hearth` | `Medicinal` | **Wood/Yield:** pipes (a fallen stalk, cut: the Tungangs')<br>**Edible:** wax (the tallow beads) | The hearth wax is food and light; nobody fells a living hearth. |
| **Still tree** | `still` | `Medicinal` | **Wood/Yield:** pipes (a glass still, cut: a horn)<br>**Edible:** wax (runs in the heat, pooled at the foot) | Proposed: the isles' lamp oil. |
| **Tallow bead** | `tallow` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** wax (eaten, burned) | Sets hard on cold nights; gathered at dawn. |

### Biome: `highrift`
*Total qualifying species: **11** (Medicinal: 5, Reagent: 4, Fuel: 3)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Amethyst crust** | `amethystcrust` | `Reagent` | **Wood/Yield:** none | Violet-edged crust scraped for royal-purple dye and used by prospectors as an epithermal silver-vein indicator. |
| **Cinnabar velvet** | `cinnabarmoss` | `Reagent` | **Wood/Yield:** none | Crimson mineral moss; dried mats give vermilion pigment and ore-vein prospecting indicators. |
| **Coulee spindle** | `couleespindle` | `Fuel` | **Wood/Yield:** firewood (dense knotty kindling)<br>**Edible:** nut | Oily dwarf-spindle nuts are roasted by Fellgang herders; its iron-hard wood burns slow and hot. |
| **Geyser plume** | `geyserplume` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** shoot | Tender inner shoots are chewed for throat-soothing mucilage; dried plumes serve as fine hygrometer markers. |
| **Gjar chime-bell** | `gjarbell` | `Medicinal` | **Wood/Yield:** none | Dried silicate bells hung as wind-warning markers by Fellgangs; root infusion eases altitude headache. |
| **Sinter cup** | `sintercup` | `Reagent` | **Wood/Yield:** none | Dried chalices hold water as travel cups; their mineral crust yields white silica abrasive powder. |
| **Steam heath** | `steamheath` | `Fuel` | **Wood/Yield:** fuel (kindling) | Resinous twigs burn even damp from the cataract spray; Fellgang camp kindling. |
| **Sulfur crown** | `sulfurcrown` | `Reagent` | **Wood/Yield:** none | Sulfur-encrusted funnels harvested as alchemical flux and gunpowder reagent; caustic when fresh. |
| **Verdigris wort** | `verdwort` | `Medicinal` | **Wood/Yield:** none | Poisonous; burnt, its ash is a copper green pigment and ore indicator. |
| **Vitreous fern** | `vitreousfern` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** fiddlehead | Young fiddleheads boiled twice are edible greens; mature silica-veined fronds scour metal and horn. |
| **Wedge cushion** | `horstcushion` | `Fuel` `Medicinal` | **Wood/Yield:** fuel (peaty cushion turf) | Resinous cushion hearts burn like peat in high-country camps; sap poultice seals frost-cracked skin. |

### Biome: `hyperjungle`
*Total qualifying species: **12** (Medicinal: 10, Reagent: 0, Fuel: 5)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Bloodwood** | `bloodwood` | `Medicinal` | **Wood/Yield:** timber | Bleeds thick red sap wherever it is cut or browsed: red dye and body paint, the Screamers' painted dots. |
| **Comb tree** | `combtree` | `Medicinal` | **Wood/Yield:** timber (pale, rarely felled)<br>**Edible:** giant-bee honey, wax | The giant bees hang combs 3-6 m long under its limbs: a flyer's job, and a dangerous one. The wax seals and lights. |
| **Crimson kapok** | `kapok` | `Fuel` | **Wood/Yield:** light timber, dugouts, fuel (the floss: tinder and wicks)<br>**Edible:** young pods (cooked), seed oil | Ripe pods burst into cream floss for stuffing, and the dry floss is the jungle's tinder and lamp wick; the black seeds are pressed for oil. |
| **Elephant ear** | `elephantear` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** taro corm (a staple; mildly toxic until cooked) | Leaves 6-12 m on stalks taller than a rider; the broken, browsed clumps line the beasts' trails. |
| **Gate baobab** | `baobab` | `Medicinal` | **Wood/Yield:** none (the hollow boles are lived in)<br>**Edible:** gatepod pulp, seeds (roasted), leaves (cooked) | The orange velvet pods are sawn into rounds; the chalky pulp dries into gatepod chalk that keeps a year. |
| **Ghost pipe** | `ghostpipe` | `Medicinal` | **Wood/Yield:** none | Waxy white, no chlorophyll; it turns black when touched. A sedative (proposed medicine). |
| **Ghostwood** | `ghostwood` | `Medicinal` | **Wood/Yield:** light timber, carving | The pale bark is scraped for a fever tea; the violet racemes feed the sky rays. |
| **Heliconia and ginger** | `ginger` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** ginger rhizome | The rhizome spices food and settles the stomach; the bracts hold rain water. |
| **Krator mahogany** | `mahogany` | `Fuel` `Medicinal` | **Wood/Yield:** timber (the finest red wood), fuel (the spent capsules)<br>**Edible:** seeds (roasted) | The woody capsules split for winged seeds, roasted and eaten wing and all; the bark is a fever tea. The spent capsules are hard, dry and burn long: the jungle's charcoal. |
| **Pitch vine** | `pitchvine` | `Fuel` `Medicinal` | **Wood/Yield:** fuel (the resin-soaked vine, dried) | A woody liana that hangs from the hero boles and bleeds a sticky resin from its cut stems. Dried on a rack, the vine burns hot and smoky even in the wet, so it is the jungle's torch and kindling; the resin dresses cuts and stings. |
| **Prism gum** | `prismgum` | `Fuel` `Medicinal` | **Wood/Yield:** timber, torch resin | The iridescent gum seals hulls and dresses cuts; boiled down and cooled it is a torch resin that burns bright and smoky. |
| **Widow\** | `widowhair` | `Fuel` | **Wood/Yield:** stuffing; fuel (tinder) | Grey hanging curtains on the bone giants and the dead limbs. |

### Biome: `k-guilin`
*Total qualifying species: **6** (Medicinal: 2, Reagent: 0, Fuel: 4)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Camphor** | `camphor` | `Medicinal` | **Wood/Yield:** camphorwood (chests, carving: moths will not touch it) | The plain's great tree, its spring flush pale green to bronze. Camphor is distilled from the chipped wood: rubbed on for aches and itch, burnt against insects. |
| **Cliff scrub** | `scrub` | `Fuel` | **Wood/Yield:** firewood | The evergreen shrubs that clothe a tower's faces wherever a crack holds soil: loropetalum, sageretia, box-leaved holly. They are why the towers are green to their feet. |
| **Masson pine** | `massonpine` | `Fuel` | **Wood/Yield:** timber, resin (turpentine, torches) | Crooked pines on the towers' crests, leaning out over the cliffs with their needles in flat pads: the pine of every ink painting of this country. |
| **Ring-cupped oak** | `cliffoak` | `Fuel` | **Wood/Yield:** firewood, charcoal<br>**Edible:** acorns (leached, ground: acorn jelly) | The towers' scrub forest: small, dense, evergreen, gripping the soil pockets of every ledge and the dome. The acorns sit in cups ringed like a whorl; leached of their tannin they are ground into a jelly. |
| **Stone orchid** | `orchid` | `Medicinal` | **Wood/Yield:** none | Dendrobium on the bare rock: jointed yellow-green canes and sprays of white and pink flowers. The canes, dried and twisted into coils, are a tonic for the stomach and the throat; gatherers climb the towers on ropes for it. |
| **Yunnan pine** | `yunnanpine` | `Fuel` | **Wood/Yield:** timber, resin | The pine of the stone forest's floor: straighter than the Masson pine, its needles in threes, rooted in the soil between the blades. |

### Biome: `korona`
*Total qualifying species: **9** (Medicinal: 6, Reagent: 4, Fuel: 1)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Blood bulbs** | `bloodbulb` | `Medicinal` | **Wood/Yield:** none | Fist-sized sticky red heads on thin dark stalks standing in thousands across the open flats of a hollow: the moor. Each holds what brushes it; a person walks through and comes out bleeding and sticky. The heads are a styptic. |
| **Butterworts** | `butterwort` | `Medicinal` | **Wood/Yield:** none | Sticky pale rosettes flat on the melt pools' margins, the ice tables' flypaper for the summer's flies. Their leaves curdle milk and heal a cut. |
| **Canopy drop-noose gallows-vine** | `gallows_vine` | `Reagent` | **Wood/Yield:** snare cordage (gallows_silk_cord) | Tier 4 suspended Plant-Hell bell trailing six adhesive fishing drop-lines; reeled for high-tensile snare cord. |
| **Coin tree** | `cointree` | `Fuel` | **Wood/Yield:** firewood (gnarled, slow) | A dwarf tree wind-pruned to a bonsai in the pavement's cracks: round coin leaves frosted silver-blue, a coral or amber flush at the edge. The summit's one tree. |
| **Great sundew** | `greatsundew` | `Medicinal` | **Wood/Yield:** none | A sundew the size of a tree fern: a fountain of arching fronds beaded with dew that holds a frog, a bird, a child's arm, and curls over it in an hour. The first trap in Korona that holds more than an insect; its dew is the rimdew's syrup, stronger. |
| **Lace fan tree** | `lacefan` | `Medicinal` `Reagent` | **Wood/Yield:** none (a fungus)<br>**Edible:** lace fan flesh (dried; bitter, a reagent) | A fungus-tree of the dim wet gorge: a twisted dark bole and tiers of translucent peach lace fans that glow at dusk. The dried fan is a reagent (a stimulant; a tonic in small doses). |
| **Lash flower (the numb thorn)** | `numbthorn` | `Medicinal` | **Wood/Yield:** none | A thick segmented stalk out of a rosette of leaves, and on it a flower of four big pleated orange petals round a hot-pink throat, a long tongue hanging from it. The tongue lashes at what comes near and its touch numbs a limb in a minute, the whole body in ten; the petals fold over the throat on what it holds, and the floor's other traps finish the rest. The tribes milk the tongue for a hunting poison and a surgeon's numbing. Danger 0.7. |
| **Mycotoxin blister-puff mortar** | `sporecannon` | `Reagent` | **Wood/Yield:** none | Tier 3 pressurized puff-calyx trio firing blinding mycotoxin clouds; milked into blister_spore_powder alchemical reagent. |
| **Rainbow fan** | `rainbowfan` | `Medicinal` `Reagent` | **Wood/Yield:** none | THE REAGENT: a pleated fan rosette in the pavement's soil pockets, each plant one colour family (crimson, lime, teal, blue, gold, mint, cream, navy, black-red) and no two alike. The dried blades are the apothecaries' dyes and reagents; a crimson one is worth a season's climb. Grows only where the summit holds a little silt, never on the bare rock. |

### Biome: `labyrinth`
*Total qualifying species: **7** (Medicinal: 6, Reagent: 0, Fuel: 4)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Dung** | `dung` | `Fuel` | **Wood/Yield:** fuel (the Kimr's dung-cake walls) | The herds' pats in the grass: the people stack them for fuel (PLAN.md section 3). |
| **Gallery willow** | `gallerywillow` | `Medicinal` | **Wood/Yield:** withies (baskets, fish traps, the hide boats' frames) | Salix alba and S. viminalis: many stems from one foot, arching, grey-green; on every bank. Its bark is the Kimr's fever remedy. |
| **Juniper** | `juniper` | `Fuel` `Medicinal` | **Wood/Yield:** fuel; the berries (flavour)<br>**Edible:** juniper berries | Juniperus communis: dark prostrate mats and low cones on the dry rock and the bastions' feet. |
| **Scrub willow** | `scrubwillow` | `Medicinal` | **Wood/Yield:** withies | Salix lanata and S. glauca: grey-felted, knee to waist high on the wet ground of the cold west. |
| **Silver birch** | `silverbirch` | `Fuel` `Medicinal` | **Wood/Yield:** firewood; bark for boxes and roofing; tar from the bark<br>**Edible:** sap (spring) | Betula pendula: white stems in clumps of two to four, pendant twigs. The parkland's stands; its bark tar glues the Kimr's spear hafts. |
| **Steppe flowers** | `forbs` | `Medicinal` | **Wood/Yield:** none | The summer's colour, cropped round the herds: sage and larkspur in violet spikes, yellow composites, saxifrage and pinks. |
| **Wormwood** | `wormwood` | `Fuel` `Medicinal` | **Wood/Yield:** fuel; a bitter | Artemisia: grey aromatic tufts, the steppe's smell; the herds leave it. |

### Biome: `leucoxene`
*Total qualifying species: **8** (Medicinal: 1, Reagent: 4, Fuel: 3)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Ammonia-tail green cushion** | `tail_cushion` | `Fuel` | **Wood/Yield:** fuel (dried) | Photosynthetic cushion thriving in the fixed-nitrogen runoff plume downhill of an anatase dish and returning sugars via fungal cords. |
| **Anatase sun-dish** | `dish` | `Reagent` | **Wood/Yield:** none | Dead-level zenith-facing fungoid bowl coated in nanocrystalline iron-doped TiO2 anatase; photoreduces N2 to NH3 under morning UVA frost-melt, scraped for titanium-white pigment and ammonium-nitrate saltpeter. |
| **Cloud-edge glass fern** | `glassfern` | `Medicinal` | **Wood/Yield:** none | Silica-stiffened translucent kipuka fern below +4,495 m; boiled as a cooling burn wash. |
| **Kipuka ash-pine** | `kipuka_ash_pine` | `Fuel` | **Wood/Yield:** timber, fuel<br>**Edible:** pine nuts | High-lee volcanic kipuka conifer whose canopy shade excludes UVA-obligate anatase dishes below +4,495 m. |
| **Leucoxene paper-crust** | `paper` | `Reagent` | **Wood/Yield:** none | Chalk-white pioneer TiO2 rind etching >30-year ilmenite/palagonite flows; scraped for permanent titanium-white paint pigment. |
| **Rille-wall anatase shelf** | `shelf` | `Reagent` | **Wood/Yield:** none | Cantilevered horizontal anatase bracket projecting from steep basalt rille walls to catch zenith UVA. |
| **Titanium-flow lehua scrub** | `lehua_scrub` | `Fuel` | **Wood/Yield:** firewood | Stunted pioneer shrub on weathered cloud-edge basalt flows. |
| **Veteran anatase sun-table** | `table` | `Reagent` | **Wood/Yield:** none | 2-4 m centuries-old pedestal anatase table surrounded by a sterile black H2O2 peroxide collar and a 15 m downhill saltpeter-and-green tail. |

### Biome: `loom-chasms`
*Total qualifying species: **13** (Medicinal: 5, Reagent: 5, Fuel: 5)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Anchor-claw holdfast** | `anchorclaw` | `Fuel` | **Wood/Yield:** resin; tannin (oxalic rock-etching cement and rust-brown hide tannin) | Claw-ribbed basalt rim holdfast rosettes whose oxalic hyphae etch and fuse directly into fractured flood-basalt lips and wadi shoulders. |
| **Balloon-spore pod** | `balloonspore` | `Fuel` | **Wood/Yield:** silk cordage; fuel (hydrogen-rich pioneer bladders burn with a hot pale flame) | Buoyant teal-ochre dispersal pods inflated by hydrogenogenic partner archaea on rim rocks and vent aprons before snapping free on afternoon updrafts. |
| **Basalt shade-shelf** | `slotshelf` | `Medicinal` | **Wood/Yield:** marker<br>**Edible:** young shelf-margins | Tiered violet-and-ochre fungoid brackets on dark slot risers and shaded wadi cut-banks; faintly glowing pore-rims mark ledges at dusk and steep into febrifuge tea. |
| **Cable beard** | `beardmoss` | `Fuel` | **Wood/Yield:** stuffing; fuel (tinder and mist-wicking padding) | Grey-green fungoid-archaeal mist strands hung beneath grown cables, forming the aerial mat where the cable-stryder hunts. |
| **Dew-comb** | `dewcomb` | `Reagent` | **Wood/Yield:** sponge; water reservoir | Paired chitinous-fungoid mist-harvester combs perched upright on windward cables and canyon rims, condensing night katabatic fog into alchemical distillate. |
| **Fracture seep-ribbon** | `seepribbon` | `Fuel` `Medicinal` | **Wood/Yield:** dye (deep indigo-violet fracture pigment) | Iridescent burgundy-and-verdigris pleated thallus ribbons fed by perched groundwater weeping from flood-basalt colonnade joints; cooling burn balm. |
| **Gall-bladder bulb** | `gallbladder` | `Medicinal` | **Wood/Yield:** water reservoir<br>**Edible:** gall-jelly | Swollen amber-rust nutrient and water-hoarding galls clustered on grown cables; inner mucilage seals wounds and sustains canopy expeditions. |
| **Gypsum bladder-wart** | `bladderwart` | `Medicinal` | **Wood/Yield:** water reservoir<br>**Edible:** pickled bladder-rind | Squat brine-excreting rose-amber vacuoles wedged in salt-polygon cracks, crusted in white halite rime while hoarding sweet distilled dew inside. |
| **Halophyte glass-reed** | `glassreed` | `Reagent` | **Wood/Yield:** basketry (brine sieves and salt-mats); potash flux | Jointed silica-and-halite-armoured translucent reeds along brine-pool seepage aprons and playa margins; burned for soda-ash glassmaking flux. |
| **Living brine-mat** | `brinemat` | `Reagent` | **Wood/Yield:** pigment (carmine-orange carotenoid dye) | Rimmed stromatolitic sheets of halophilic archaea in fiery Danakil carmine, saffron and burnt orange ringing hypersaline brine pools; grazed by halite sifters and used as a salt-curing reagent. |
| **Mirabilite rim-cushion** | `mirabilitecush` | `Medicinal` `Reagent` | **Wood/Yield:** soap; alchemical flux | Hemispherical frosted-ochre bitter-salt cushions studding raised brine-pool rims; yields Glauber's salt crystals for glass flux, dye mordant and physic. |
| **Slot crypt-cup** | `cryptcup` | `Reagent` | **Wood/Yield:** none<br>**Edible:** crypt-cups | Pale violet bone-rimmed funnel cups carpeting sunless 100-300 m basalt slot bottoms and damp canyon heads; enzyme liquor serves as a hide-bating alchemical reagent. |
| **Warm-ash felt cushion** | `ashcushion` | `Fuel` | **Wood/Yield:** insulation felt; tinder fuel | Dense charcoal-russet and saffron-hearted fungoid cushions colonising snow-free geothermal scoria aprons on Mount Caelum, trapping ground warmth against -15 degC nights. |

### Biome: `matronscoast`
*Total qualifying species: **11** (Medicinal: 9, Reagent: 4, Fuel: 2)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Alkaloid Shield-Fern (Dryopteris saponaria)** | `bitterfern` | `Medicinal` `Reagent` | **Wood/Yield:** none | Boiled saponin frond-wash repels leeches and Shroud-Ants along inland border trails. |
| **Cataract Tufa-Lily (Crinum tufacola)** | `tufalily` | `Medicinal` | **Wood/Yield:** fibre | Silky leaf fibres weave fine ceremonial sashes; roasted bulb poultice draws sea-urchin and harpoon-snail venom. |
| **Coquina Shell-Ginger (Alpinia conchicola)** | `shellginger` | `Medicinal` | **Wood/Yield:** weaving<br>**Edible:** ginger rhizome | Aromatic rhizome seasons boiled snail stew and wards off chill; broad waxy leaves wrap steamed fish and weave rain-mats. |
| **Intertidal Glass-Samphire (Salicornia radulivora)** | `wracksamphire` | `Reagent` | **Wood/Yield:** none<br>**Edible:** salty samphire stems | Crisp pickled coastal greens; dried ash supplies soda flux for coastal glassmaking and soap. |
| **Matrons Twin-Slipper Orchid (Cypripedium matronae)** | `conchorchid` | `Medicinal` | **Wood/Yield:** none | Mucilaginous twin-pouch salve cools salt-spray chafing and harpoon-snail stings; sacred to Yonni Twin-Queens. |
| **Mucus-Trap Calcareous Pitcher (Nepenthes mucivora)** | `slimecup` | `Medicinal` | **Wood/Yield:** none | Sterile viscoelastic pitcher mucilage sets clean waterproof wound dressings and feather-fletching glue. |
| **Pearl-Rim Shelf Fungus (Trametes margarita)** | `nacrebracket` | `Fuel` `Medicinal` `Reagent` | **Wood/Yield:** tinder | Dried punk layer carries slow-burning kiln embers in driving rain; powdered bracket yields pearlescent pigment. |
| **Radula-Bane Glass Briar (Smilax opalescens)** | `opalthorn_briar` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** young briar shoots | Tender spring shoots boiled as crisp greens; thorny canes hedge Yonni taro plots against giant Tower-Snails. |
| **Rasped Landkelp Holdfast (Macrocystis abrasa)** | `velvetkelp_stub` | `Reagent` | **Wood/Yield:** none<br>**Edible:** kombu rind | Cropped holdfasts burned for potash, soda, and iodine reagent along the southern kelp frontier. |
| **Silver-Trail Velour Moss (Hypnum mucicola)** | `mucusmoss` | `Medicinal` | **Wood/Yield:** none | Antiseptic mucin-fed caulking moss used to pack skerry skiff seams and dress wet coastal blisters. |
| **Skerry Spray-Myrtle (Metrosideros salina)** | `saltmyrtle` | `Fuel` `Medicinal` | **Wood/Yield:** fuel, carving<br>**Edible:** myrtle berry | Dense aromatic firewood burning clean in wet fog; distilled leaf oil scents Yonni sealime-kiln smudges. |

### Biome: `necanyons`
*Total qualifying species: **5** (Medicinal: 2, Reagent: 0, Fuel: 3)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Ember plum** | `emberplum` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** ember plums (fresh, dried and pounded) | Small, green-gold and very sour, with more vitamin C than any other fruit: dried and pounded to a powder the Wings carry against scurvy. |
| **Flametip** | `flametip` | `Fuel` | **Wood/Yield:** firewood (dense, burns long), tanbark | Every new flush scarlet, so a bench in leaf looks lit; the bark tans hides. |
| **Rimdew** | `rimdew` | `Medicinal` | **Wood/Yield:** none | The sundews: red rosettes and forked strap-leaved plants beaded with sticky dew. Steeped in honey or spirit the leaves make a cough and chest syrup that eases cramps; the fresh dew is dabbed on warts. |
| **Ringgrass** | `ringgrass` | `Fuel` | **Wood/Yield:** fuel (dry hummocks) | Spinifex: blue-grey spiky hummocks that die out in the middle and grow outward as rings. The resin, melted from threshed leaves, is a glue: hafting points, sealing. |
| **Stilt lily** | `treelily` | `Fuel` | **Wood/Yield:** fuel (the resinous trunk fibre: torches that burn wet) | Forked black trunks shaggy with old leaf bases, a fountain of grey-green leaves at each tip, lilac flowers after rain. |

### Biome: `neouterwall`
*Total qualifying species: **14** (Medicinal: 10, Reagent: 2, Fuel: 7)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Cauldron bracken** | `steambracken` | `Reagent` | **Wood/Yield:** thatch, bedding, potash soap ash reagent<br>**Edible:** roasted rhizome starch (leached) | Waist-high coarse bracken carpeting steam-warmed grove clearings; burned autumn fronds supply high-potash ash for soap and glass flux. |
| **Cauldron cottongrass** | `cottongrass` | `Fuel` `Medicinal` | **Wood/Yield:** silky stuffing, lamp wicks, cordage fibre, tinder<br>**Edible:** sweet stem bases | White silky-plumed sedge nodding over wet meadows, tarn shores and damp skarn gullies; plumes make warm quilting and steady oil-lamp wicks. |
| **Cauldron podocarp** | `skarnpodo` | `Fuel` | **Wood/Yield:** fine joinery timber, planking, carving wood, pitch resin<br>**Edible:** sweet red aril-cones | Evergreen podocarp of the sheltered cauldron floors: fluted cinnamon-brown bark, feathery sprays and fleshy red aril-cones under the dike walls. |
| **Cauldron umbrella-liverwort** | `cauldronliverwort` | `Medicinal` | **Wood/Yield:** hygiene wound dressing and cooling poultice | Emerald leathery thallus mats with umbrella sporophytes on wet warm-spring aprons; prized as a medicinal cooling dressing for steam scalds. |
| **Dike-ledge plum-pine** | `dikeplum` | `Fuel` | **Wood/Yield:** dense carving wood, tanbark tannin, resinous firewood<br>**Edible:** purple drupe-cones (cooked) | Gnarled dwarf mountain podocarp anchoring basalt dike shoulders and skarn talus benches; tough springy wood prized for tool hafts and bows. |
| **Epidote skarn-cushion** | `epidotecushion` | `Medicinal` | **Wood/Yield:** bio-ore ash reagent (copper-iron hyperaccumulator) | Tight blue-green metallophyte cushion colonizing epidote and magnetite skarn gravel; a reliable ore-indicator whose ash concentrates trace metals. |
| **Garnet-crust lichen** | `garnetlichen` | `Medicinal` | **Wood/Yield:** vivid rust-orange textile dye and pigment | Flame-orange and chartreuse crustose lichen painting garnet-skarn talus and gneiss blocks; scraped for fast rust-orange wool dye and styptic powder. |
| **Marble-band thyme** | `marblethyme` | `Medicinal` | **Wood/Yield:** aromatic antiseptic wash, insect repellent hygiene oil<br>**Edible:** aromatic herb, warming tea | Woody creeping mats with violet blooms on dry white-marble skarn ledges and talus; distilled for antiseptic thyme oil and trail seasoning. |
| **Rim cloudberry** | `cloudberry` | `Medicinal` | **Wood/Yield:** pale gold dye<br>**Edible:** amber cloudberries, vitamin-rich leaf tea | Low leafy bramble of the rain-soaked cauldron meadows; amber berries preserve in their own benzoic acid and ward off winter scurvy. |
| **Rim frost-coral** | `frostcoral` | `Fuel` | **Wood/Yield:** tinder, boot insulation, pale grey dye<br>**Edible:** leached famine starch | Pale branching fruticose lichen tufts clinging to wind-scoured rim fellfield and high tundra; boiled with ash for emergency trail starch. |
| **Skarn curtain fern** | `wallfern` | `Fuel` `Medicinal` | **Wood/Yield:** weaving and packing fibre<br>**Edible:** young fiddleheads (boiled) | Glossy arching curtain fern draping damp marble-and-epidote seepage ledges and dike bases; crushed fronds yield a cooling medicinal burn poultice. |
| **Skarn dwarf-willow** | `skarnwillow` | `Fuel` `Medicinal` | **Wood/Yield:** flexible basketry withies, weaving rods, light kindling fuel<br>**Edible:** young spring shoots | Low wind-sculpted willow with silvery catkins along tarn shores and badland gullies; its bark supplies medicinal salicin for fever and aches. |
| **Steam clubmoss** | `steamclubmoss` | `Fuel` `Medicinal` `Reagent` | **Wood/Yield:** flash-powder spores (tinder, alchemical reagent), yellow mordant dye | Trailing golden-green clubmoss on warm mossy floor; resinous spores ignite cleanly as tinder or reagent and dust weeping wounds cleanly. |
| **Thermal bladderwort** | `bladderpool` | `Medicinal` | **Wood/Yield:** none | Delicate yellow-hooded marsh herb rooting along warm run-off channels and cooling mat edges; yields a gentle medicinal diuretic salve and yellow dye. |

### Biome: `nhighlands`
*Total qualifying species: **32** (Medicinal: 26, Reagent: 0, Fuel: 19)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Beard lichen** | `beard_lichen` | `Medicinal` | **Wood/Yield:** none | An old wound dressing. |
| **Birch** | `birch` | `Fuel` `Medicinal` | **Wood/Yield:** fuel<br>**Edible:** sap | Sap in spring; the bark for boxes, canoes and tinder; chaga on the old trunks. |
| **Black oak** | `blackoak` | `Fuel` | **Wood/Yield:** fuel<br>**Edible:** acorns | Acorns leached and ground into meal: the staple of the dry side's people. |
| **Brook willow** | `brookwillow` | `Fuel` `Medicinal` | **Wood/Yield:** fuel | Withies for baskets; the bark chewed for pain. |
| **Burn snag** | `burnsnag` | `Fuel` | **Wood/Yield:** fuel | Standing dead wood: the best firewood on the mountain. |
| **Cathedral cedar** | `cathedralcedar` | `Medicinal` | **Wood/Yield:** timber | Rot-proof wood for canoes, roofs and poles; the inner bark makes cord and cloth. |
| **Copper pine** | `copperpine` | `Medicinal` | **Wood/Yield:** timber<br>**Edible:** seeds (in good years) | The bark plates smell of vanilla in the sun; pitch for torches and boats; the big timber of the dry side. |
| **Crag pine** | `cragpine` | `Medicinal` | **Wood/Yield:** timber<br>**Edible:** inner bark | Pitch from the stumps; pine-bark bread in hard winters. |
| **Elder yew** | `elderyew` | `Medicinal` | **Wood/Yield:** timber<br>**Edible:** arils (not the seed) | Every part poisonous but the red aril: eat the cup, spit the stone. Bows from the heartwood. |
| **Ember giant** | `embergiant` | `Fuel` `Medicinal` | **Wood/Yield:** timber | The red giants of the moist draws: a fire scars them and they grow on. The bark is a hand thick and does not burn; the felled wood shatters. |
| **Fan-leaf** | `fanleaf` | `Medicinal` | **Wood/Yield:** timber<br>**Edible:** nuts (roasted) | The fruit stinks; the roasted nut inside is eaten in small numbers. The leaves for the memory. |
| **Fog laurel** | `foglaurel` | `Fuel` `Medicinal` | **Wood/Yield:** fuel | Leaves for seasoning and for a steam against colds. |
| **Forest lime** | `forestlime` | `Medicinal` | **Wood/Yield:** timber<br>**Edible:** young leaves, flowers (tea) | Lime-blossom tea for fevers; bast for rope and shoes; soft wood for carving; the bees' best tree. |
| **Frost fir** | `frostfir` | `Fuel` `Medicinal` | **Wood/Yield:** fuel | Balsam from the bark blisters. |
| **Ghost alder** | `ghostalder` | `Fuel` `Medicinal` | **Wood/Yield:** fuel | Grows where nothing else will stand the wet; the lichen on it is a wound dressing. |
| **Gnarled oak** | `gnarloak` | `Fuel` `Medicinal` | **Wood/Yield:** fuel<br>**Edible:** acorns | Acorns leached and ground into meal; galls for ink; the bark for tanning. |
| **Great spruce** | `greatspruce` | `Fuel` `Medicinal` | **Wood/Yield:** timber<br>**Edible:** young tips | The tips make a tea against scurvy; the resin a salve. |
| **Grey alder** | `greyalder` | `Fuel` `Medicinal` | **Wood/Yield:** fuel | Smoking wood; the bark dyes red and black. |
| **Heath and bilberry** | `heath_and_bilberry` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** bilberries | Blue berries in late summer, gathered in birch-bark punnets. |
| **Lace fern** | `lace_ferns` | `Medicinal` | **Wood/Yield:** none | Alien: a recursive frond, brighter than any terrestrial green. |
| **Moss** | `moss` | `Medicinal` | **Wood/Yield:** none | Wound dressing, bedding, caulking. |
| **Mountain cane** | `mountain_cane` | `Fuel` | **Wood/Yield:** fuel<br>**Edible:** shoots | Canes for arrows and frames. |
| **Norway spruce** | `normanspruce` | `Medicinal` | **Wood/Yield:** timber<br>**Edible:** young tips | Tonewood; the tips for syrup. |
| **Rowan** | `rowan` | `Fuel` `Medicinal` | **Wood/Yield:** fuel<br>**Edible:** berries (cooked) | Bitter raw; after a frost, cooked to an orange-red jelly, or wine. |
| **Serpentwood** | `serpentwood` | `Fuel` `Medicinal` | **Wood/Yield:** fuel | The twisted wood is prized for bows and handles. |
| **Shadow hemlock** | `shadowhemlock` | `Medicinal` | **Wood/Yield:** timber<br>**Edible:** inner bark | Inner bark eaten in famine; tannin for hides. |
| **Shag maple** | `shagmaple` | `Fuel` | **Wood/Yield:** fuel | The moss is gathered for bedding and caulking; it grows back in a season. |
| **Silver fir** | `silverfir` | `Fuel` `Medicinal` | **Wood/Yield:** timber | Resin from the bark blisters, for wounds. |
| **Table cedar** | `tablecedar` | `Fuel` `Medicinal` | **Wood/Yield:** timber | Fragrant rot-proof timber for halls; the resin burnt as incense. |
| **White fir** | `whitefir` | `Medicinal` | **Wood/Yield:** timber | Balsam from the blisters for cuts; soft white boards. |
| **Whitebark pine** | `whitebark` | `Fuel` | **Wood/Yield:** fuel<br>**Edible:** pine nuts | The nuts are cached by the nutcrackers and dug up by bears and people alike. |
| **Wind spruce** | `windspruce` | `Fuel` | **Wood/Yield:** fuel | Krummholz: centuries old at knee height. |

### Biome: `nsemiarid`
*Total qualifying species: **17** (Medicinal: 14, Reagent: 0, Fuel: 10)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Balloon pod** | `balloon` | `Medicinal` | **Wood/Yield:** none | The pods inflate and burst into silk; the silk stuffs pillows. The sap is poison. |
| **Crescent saxaul** | `saxaul` | `Fuel` | **Wood/Yield:** fuel (the hardest in the steppe), charcoal | Burns like coal; the caravans carry it. |
| **Drift lantern** | `lantern` | `Medicinal` | **Wood/Yield:** none | The bulbs lift away at dusk; a crushed bulb is a cooling salve. |
| **Giant dandelion** | `dandelion` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** leaves, root (roasted) | The clock sheds its seeds downwind first. |
| **Golden poplar** | `poplar` | `Fuel` `Medicinal` | **Wood/Yield:** timber, fuel<br>**Edible:** catkins | Gold in its season; it sheds cotton in drifts like snow. |
| **Resurrection ball** | `resurrect` | `Medicinal` | **Wood/Yield:** none | Curled brown and blowing about; it unfurls green after rain. |
| **Saltbush** | `saltbush` | `Fuel` | **Wood/Yield:** fuel, fodder<br>**Edible:** leaves (salty, cooked) | Silver-grey with the salt it sweats out of its leaves; it rings the pans where nothing else will grow. |
| **Sea buckthorn** | `buckthorn` | `Fuel` `Medicinal` | **Wood/Yield:** fuel, hedging<br>**Edible:** berries (sour) | Thorny thickets on the margins, orange with berries in autumn; the oil heals burns. The catalog owes the berry (KNOWN_ISSUES.md). |
| **Spring plane** | `plane` | `Medicinal` | **Wood/Yield:** timber, carving | The great tree of the springs: a village gathers under it. |
| **Steppe wormwood** | `wormwood` | `Fuel` `Medicinal` | **Wood/Yield:** fuel | Bitter: a tea against worms and fevers. |
| **Tumbler** | `tumbler` | `Fuel` | **Wood/Yield:** fuel<br>**Edible:** young shoots | A ripe plant breaks at the root and rolls, seeding as it goes; drifts pile on the windward side of anything standing. |
| **Wild almond** | `almond` | `Fuel` `Medicinal` | **Wood/Yield:** fuel<br>**Edible:** kernels (sweet strains) | Most wild trees are bitter: the sweet strains are marked and guarded. |
| **Wild apple** | `apple` | `Fuel` `Medicinal` | **Wood/Yield:** fuel, tool handles<br>**Edible:** apples | The Ancients' lakeside orchards gone wild: every tree a different apple. |
| **Wild apricot** | `apricot` | `Fuel` `Medicinal` | **Wood/Yield:** fuel<br>**Edible:** apricots, kernels | Dried on the roofs in late summer. |
| **Wild pistachio** | `pistachio` | `Fuel` `Medicinal` | **Wood/Yield:** fuel, carving<br>**Edible:** nuts | The nuts split when they ripen; the resin is a chewing gum and a varnish. |
| **Wild pomegranate** | `pomegranate` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** pomegranates | Sour wild fruit; the rind tans leather and dyes it yellow. |
| **Wild walnut** | `walnut` | `Medicinal` | **Wood/Yield:** timber (fine)<br>**Edible:** walnuts | The husk dyes brown; the wood is the cabinetmaker's. |

### Biome: `nwbay`
*Total qualifying species: **11** (Medicinal: 11, Reagent: 0, Fuel: 2)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Avenue baobab** | `avenuebaobab` | `Medicinal` | **Wood/Yield:** fibre (the inner bark)<br>**Edible:** fruit pulp, seed oil | The velvet fruit is cracked for its dry cream pulp; the seeds are pressed for oil. |
| **Cinder pine** | `cinderpine` | `Medicinal` | **Wood/Yield:** timber, pitch | The pitch caulks the boats; the smoke of the needles keeps flies off. |
| **Cliff fig** | `clifffig` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** figs | Small figs in the leaf axils the year round, orange-red going purple; the latex is a glue. |
| **Dragon tree** | `dragon` | `Medicinal` | **Wood/Yield:** none | The red resin (dragon's blood) is a dye, a varnish and a wound balm. |
| **Gate baobab** | `baobab` | `Medicinal` | **Wood/Yield:** fibre (the inner bark)<br>**Edible:** pod pulp, seeds, young leaves | The hanging pods are sawn into rounds; the dry pulp is a sour chalk. |
| **Ironbark** | `ironbark` | `Medicinal` | **Wood/Yield:** timber | The hardest wood of the bay: the jetties stand on it; the bark is a tannin dye. |
| **Lantern mangrove** | `mangrove` | `Fuel` `Medicinal` | **Wood/Yield:** poles, charcoal<br>**Edible:** propagules (leached, famine) | The bark tans the nets. |
| **Pipe reed** | `pipereed` | `Medicinal` | **Wood/Yield:** none | The silica-rough stems scour pots. |
| **Prism gum** | `prismgum` | `Medicinal` | **Wood/Yield:** timber<br>**Edible:** nectar | The bark sheds in rainbow strips; a red gum from its cracks dresses wounds. |
| **Rock bottle** | `rockbottle` | `Medicinal` | **Wood/Yield:** none | The sap poisons fish and arrows: never eaten. |
| **Umbrella thorn** | `thorn` | `Fuel` `Medicinal` | **Wood/Yield:** fuel<br>**Edible:** gum | The gum is chewed; the pods are fodder. |

### Biome: `nwlowlands`
*Total qualifying species: **8** (Medicinal: 7, Reagent: 0, Fuel: 4)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Column ginkgo** | `ginkgo` | `Medicinal` | **Wood/Yield:** timber<br>**Edible:** seeds (roasted) | The seeds are roasted and shelled; the flesh round them stinks (a catalog piece, not drawn on the stage). |
| **Crag pine** | `cragpine` | `Medicinal` | **Wood/Yield:** timber, pitch | The pitch is a salve. |
| **Drape she-oak** | `sheoak` | `Fuel` | **Wood/Yield:** fuel | The hardest burning wood in the hills. |
| **Ghost gum** | `ghostgum` | `Fuel` `Medicinal` | **Wood/Yield:** fuel, posts | The leaf oil is a chest rub. |
| **Glow-willow** | `glowwillow` | `Medicinal` | **Wood/Yield:** basketry | A bark tea for pain. |
| **Pale paperbark** | `paperbark` | `Medicinal` | **Wood/Yield:** bark sheets (roofs, wrapping) | The bark wraps food for the earth oven; the leaf oil is an antiseptic. |
| **Ribbon blue gum** | `bluegum` | `Fuel` `Medicinal` | **Wood/Yield:** timber | The leaf oil is a chest rub; the shed ribbons are tinder. |
| **Tall wattle** | `wattle` | `Fuel` `Medicinal` | **Wood/Yield:** fuel, posts<br>**Edible:** seed (ground) | The pod seed is roasted and ground to flour; the gum is a sweet (a catalog piece, not drawn on the stage). |

### Biome: `nwouterwall`
*Total qualifying species: **5** (Medicinal: 3, Reagent: 0, Fuel: 3)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Creeping stone pine** | `pinemat` | `Fuel` | **Wood/Yield:** firewood<br>**Edible:** pine nuts | The stone pine's mountain form (Pinus pumila): a mat a man's height, its branches lying on the slope under the snow all winter. |
| **Goldroot (gooldruut)** | `goldroot` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** the root (dried: smells of roses) | Roseroot (Rhodiola rosea) in the cracks of the tors and the cliffs: the remedy for fatigue and thin air, 4-5 years to harvest; the Yeti's trade good. |
| **Larch beard** | `beardlichen` | `Medicinal` | **Wood/Yield:** winter fodder | Beard lichens (Bryoria, Usnea) hanging in grey-green and black hanks from the shaded larches' branches: winter fodder and a wound dressing. |
| **Silverthorn** | `silverthorn` | `Fuel` `Medicinal` | **Wood/Yield:** thorny firewood<br>**Edible:** silverthorn berries (vitamin C against the winter: dried, frozen or kept in fat) | Sea buckthorn of the forest-steppe's gullies: silver-scaled willowy leaves, orange berries packed on the stems through the winter. A yellow dye. |
| **Stone pine** | `stonepine` | `Fuel` | **Wood/Yield:** timber, resin<br>**Edible:** pine nuts (the fat crop: stored for winter) | A dark, dense crown of five-needled bunches; its cones ripen in their second autumn, and the nuts are the High Country's fat. Above the tree line it creeps as a mat. |

### Biome: `oidong`
*Total qualifying species: **25** (Medicinal: 23, Reagent: 6, Fuel: 4)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Bell-pod willow** | `bellpod` | `Medicinal` `Reagent` | **Wood/Yield:** withies<br>**Edible:** beads (sweet, fresh) | The beads are eaten fresh or dried like raisins; the coral bells, dried, are the monks' sleeping draught and a reagent of their stillness rites: never more than one. |
| **Camphor laurel** | `camphor` | `Medicinal` `Reagent` | **Wood/Yield:** chests and boxes (the wood keeps the moth out) | Camphor: the wood is steamed for its crystals, the monks' liniment and a reagent that clears the head. |
| **Chalice tree** | `chalice` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** cap water (sweet) | The water a cap holds is sweet and faintly bitter; a cup of it settles the stomach and the mind. The rim grass is cut for the finest paper. |
| **Cherry blossom** | `cherry` | `Medicinal` | **Wood/Yield:** turnery, carving<br>**Edible:** cherries | Cherries in early summer; the bark is a cough tea. The petals are gathered for the spring cakes. |
| **Cloud pine** | `cloudpine` | `Fuel` `Medicinal` | **Wood/Yield:** carving, fuel | The resin is a salve (biomes/xanadu). |
| **Cloud-pad tree** | `cloudpad` | `Medicinal` | **Wood/Yield:** carving (the patterned bark is kept on: boxes, bowls) | The burls are turned into bowls with the rings and diamonds left on; a tea of the pads is a bitter for the stomach. |
| **Cushion plants** | `cushionplant` | `Fuel` | **Wood/Yield:** fuel (dried) | Domes of tiny leaves packed hard against the wind on the gravel of the passes, silver-green, a century old at a metre across; the pilgrims burn the dead ones. |
| **Giant lotus** | `giantlotus` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** seeds (fresh, dried), root (a staple starch), lotus silk (the stem fibre, spun) | The seed heads are the size of a basin; the roots are dug from the mud in autumn and the stem fibre is drawn out and spun into the monks' lotus silk. The seed heart is a sedative tea. |
| **Iridescent water lily** | `lily` | `Medicinal` `Reagent` | **Wood/Yield:** none | A lily of no fixed colour: violet, blue, rose and gold shift across it as the eye moves. Its root is a dream reagent, steeped. |
| **Lattice tree** | `lattice` | `Medicinal` | **Wood/Yield:** none (never cut)<br>**Edible:** saucer water (sweet) | Each tree has a name and a keeper; the rain its saucers hold is drunk at the end of a fast, and the violet flowers are a calming tea. |
| **Lotus** | `lotus` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** seeds (fresh), root | The ordinary lotus among the giants: pads and flowers on the pools, green seed heads after the flowers. |
| **Marble birch** | `marblebirch` | `Medicinal` | **Wood/Yield:** none (it will not take an edge) | The bark peels in painted sheets the monks use for the covers of books; the sap, tapped in spring, is a tonic. |
| **Mist tea** | `tea` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** leaves (dried, steeped) | Xanadu's mist tea, wild on the terraces; the valley's drink. |
| **Monk's sage** | `sage` | `Medicinal` | **Wood/Yield:** incense | A silver wormwood on the flats, burned for incense and brewed bitter for the stomach. |
| **Moon caps** | `mooncap` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** caps (cooked) | Pink pleated parasols on dark stems, in rings under the cherries; a mild dream mushroom, eaten dried in the winter rites. |
| **Moss** | `moss` | `Medicinal` | **Wood/Yield:** none | The moss garden: over the floor, the stones, the fallen wood and the roots, bright in the shade. |
| **Moss-ball tree** | `mossball` | `Medicinal` | **Wood/Yield:** none | The moss of the balls dresses wounds; the dead balls stuff cushions. |
| **Pagoda fir** | `pagodafir` | `Fuel` | **Wood/Yield:** poles, resin<br>**Edible:** nuts (roasted) | Its tiers hold the snow like roofs; the cones of the top tier drop oily nuts. |
| **Peyote buttons** | `peyote` | `Medicinal` `Reagent` | **Wood/Yield:** none | Pale blue-green buttons flush with the gravel, a pink flower in the crown of each; dried, the monks' seeing reagent, taken on the flats at dawn. |
| **Rainbow brackets** | `bracket` | `Medicinal` | **Wood/Yield:** none | Shelf fungi banded in rings of teal, gold and blue on the old trunks; a tea of them is the monks' long-life tonic. |
| **Sacred fig** | `bodhi` | `Medicinal` | **Wood/Yield:** none (never cut)<br>**Edible:** figs (small, purple) | The latex closes wounds; the bark is a fever tea. The tree is never felled: a bodhi's shade is a place to sit. |
| **Sky poppy** | `poppy` | `Medicinal` `Reagent` | **Wood/Yield:** dye (the leaves: the Order's blue) | A powder-blue poppy on the slopes; its seed is a sleeping draught and a reagent of the stillness rites, and its leaves are the vat the Order's blue is dyed in. |
| **Snow lotus** | `snowlotus` | `Medicinal` | **Wood/Yield:** none | A pale woolly rosette high on the cold slopes; the whole plant, dried, is the valley's strongest medicine, for the heart and the breath. |
| **Temple cedar** | `cedar` | `Fuel` `Medicinal` | **Wood/Yield:** timber (the temple beams), incense | The heartwood is Longsong's timber; the shavings are burned as incense and the resin seals wounds. |
| **Valley ginseng** | `ginseng` | `Medicinal` `Reagent` | **Wood/Yield:** none<br>**Edible:** root | A whorl of five leaflets and a cluster of coral berries over a man-shaped root: the monks' tonic and reagent, dug after seven years. |

### Biome: `opalvalley`
*Total qualifying species: **11** (Medicinal: 9, Reagent: 0, Fuel: 2)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Cataract nacre-fan canopy tree** | `nacrepagoda` | `Medicinal` | **Wood/Yield:** nacre timber<br>**Edible:** nectar | Iridescent parasol plates split by Xanadui cabinetmakers for mother-of-pearl veneer. |
| **Fire-opal sundew** | `opalsundew` | `Medicinal` | **Wood/Yield:** none | Resinous dew-glands tinctured by Oidong apothecaries for cough syrups. |
| **Glacial opal-bell** | `icebell` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** young shoots | Chilled petals steeped as a mild fever tisane by upper-bed diggers. |
| **Nacre mist-begonia** | `mistbegonia` | `Medicinal` | **Wood/Yield:** none | Crisp sour leaves chewed for thirst or crushed as a cooling skin poultice. |
| **Opal-tarn nacre lily** | `ov_nacrelily` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** starchy rhizome | Iridescent rimstone-pool lily whose root mucilage clarifies colloidal silica water. |
| **Potch-shelf bracket** | `aditfungus` | `Fuel` | **Wood/Yield:** tinder | Tough banded brackets dried as slow-burning miner's punk for lantern wicks. |
| **Prism fern** | `prismfern` | `Medicinal` | **Wood/Yield:** none | The fronds keep their colour pressed: dried, a dye mordant. |
| **Prism-bark krummholz** | `prismkrummholz` | `Fuel` | **Wood/Yield:** fuel, aromatic resin | Wind-twisted subalpine opal-pass scrub. |
| **Prism-ice hyalite pagoda** | `cryospire` | `Medicinal` | **Wood/Yield:** optical silica bracts<br>**Edible:** pith | Translucent hyalite bracts harvested by Glaziers as lantern panes; warm sweet pith. |
| **Spray-lace liverwort** | `cataractcurtain` | `Medicinal` | **Wood/Yield:** none | Wet-ledge liverwort dried as a styptic dressing for silica-cut hands. |
| **Threshold prism-ginger** | `riftginger` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** rhizome | Pungent aromatic rhizomes traded up from the Rift threshold as a warming spice. |

### Biome: `outland-gate`
*Total qualifying species: **1** (Medicinal: 0, Reagent: 0, Fuel: 1)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Outland-Bore river alder** | `bore_alder` | `Fuel` | **Wood/Yield:** timber, charcoal | Wind-buttressed riparian alder lining the Hau-Gel river south of the Tierhounds' Narrows toll wall. |

### Biome: `outlands`
*Total qualifying species: **6** (Medicinal: 1, Reagent: 2, Fuel: 3)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Bone bloom** | `bonebloom` | `Reagent` | **Wood/Yield:** reagent alkaloid extract | Solitary carrion-feeding pale cap of the dry plains; yields a bitter alchemical reagent. |
| **Comb mast** | `combmast` | `Fuel` | **Wood/Yield:** gum (incense and resin sealant) | The gum is cut on the seam side only for caravan incense, caulking resin and boundary markers. |
| **Frost puff** | `frostpuff` | `Fuel` | **Wood/Yield:** insulation stuffing and tinder | Fleecy white fellfield spheres gathered on the rim for boot insulation padding and dry tinder. |
| **Grey cushion** | `greycush` | `Fuel` | **Wood/Yield:** fodder, tinder | Moisture-trapping grey cushion dome grazed by goats and ostriches; dry cores burned as tinder. |
| **Log crust** | `logcrust` | `Medicinal` | **Wood/Yield:** medicinal styptic powder | Solitary golden saprophyte on fallen veil-cap trunks; dried spore-plates ground as a wound-staunching physic balm. |
| **Salt fan** | `saltfan` | `Reagent` | **Wood/Yield:** reagent salt crust<br>**Edible:** scraped culinary salt | Desalinating pump-and-breeder fan scraped for clean table salt and curing reagent. |

### Biome: `paintedhighlands`
*Total qualifying species: **2** (Medicinal: 2, Reagent: 0, Fuel: 1)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Painter's brush** | `paintbrush` | `Medicinal` | **Wood/Yield:** none | The Painted Men's medicine (spring bloom flower: Indian paintbrush (the Painted Men's medicine)). |
| **Plateau sage** | `sage` | `Fuel` `Medicinal` | **Wood/Yield:** fuel (kindling); incense (a smudge) | Burnt as a smudge in the shamans' stone circles. |

### Biome: `rheolith`
*Total qualifying species: **1** (Medicinal: 0, Reagent: 1, Fuel: 0)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Etch-Halo & Selenium Rime** | `etchhalo` | `Reagent` | **Wood/Yield:** none | Diagnostic surface tell of subsurface Flux-Creeper grazing and imminent blowout. |

### Biome: `ricochetpeaks`
*Total qualifying species: **15** (Medicinal: 11, Reagent: 2, Fuel: 4)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Avalanche Flame-Weed (Chamaenerion impactum)** | `crater_fireweed` | `Medicinal` | **Wood/Yield:** fibre<br>**Edible:** fireweed shoots, fireweed tea | Fermented leaves brew sweet frontier tea; silky seed-down stuffs winter boots and parkas. |
| **Black-Cone Crater Spruce (Picea ricochetensis)** | `crater_spruce` | `Fuel` `Medicinal` | **Wood/Yield:** timber, resin<br>**Edible:** spruce tips | Straight Yuni pioneer house-logs & bandit notch palisades; antiscorbutic spruce-beer tips. |
| **Chalk-Bark Pioneer Birch (Betula suevitica)** | `ejecta_birch` | `Medicinal` | **Wood/Yield:** timber, bark<br>**Edible:** birch syrup | Tapped by Yuni homesteaders for sweet spring birch-syrup; waterproof betulin bark tar. |
| **Cryofumarole Ice-Moss (Bryum erebus)** | `steam_moss` | `Medicinal` | **Wood/Yield:** none | Warm mineral-rich bryophyte poultice used on frostbite and scalds around fumarole refuges. |
| **Erebus Amber Thermophile (Cyanidium fumarolicum)** | `chimney_alga` | `Reagent` | **Wood/Yield:** none | Scraped thermophile crust yields heat-stable saffron pigment and sulfur-fixing alchemical reagent. |
| **Frost-Pool Black Crowberry (Empetrum katabaticum)** | `katabatic_crowberry` | `Fuel` | **Wood/Yield:** tinder<br>**Edible:** black crowberry | Juicy winter-holding berries quench thirst on dry marches; resinous mats make instant wet-snow fire-starter. |
| **Fumarole Plume-Willow (Salix fumarolica)** | `vent_willow` | `Medicinal` | **Wood/Yield:** withes | Salicin fever-bark steeped at East Hearth bath-claims; flexible basket & snowshoe withes. |
| **Hearth-Steam Maidenhair (Adiantum thermale)** | `sinter_fern` | `Medicinal` | **Wood/Yield:** none | Steamed fronds yield soothing respiratory syrup for winter coughs and sulfurous vent irritation. |
| **Meteoric Bell-Heath (Calluna meteoritica)** | `nickel_heather` | `Reagent` | **Wood/Yield:** none | Calcined metallic-blue bells yield cobalt-nickel ceramic glaze flux and mark buried meteoric iron. |
| **Meteoric Cloud-Bilberry (Vaccinium ferrum)** | `iron_bilberry` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** crater bilberry | Antioxidant indigo berries dried for outlaw trail pemmican and boiled into fast blue-violet wool dye. |
| **Moat-Shore Speckled Alder (Alnus reboundi)** | `rebound_alder` | `Fuel` | **Wood/Yield:** fuel, charcoal | Burns to fine high-heat smithing charcoal for forging meteoric iron; inner bark yields rich russet-brown leather tannin. |
| **Notch-Wind Creeping Juniper (Juniperus venturi)** | `rim_juniper` | `Fuel` `Medicinal` | **Wood/Yield:** fuel, carving<br>**Edible:** juniper berry | Resinous wind-twisted wood burns hot in thin air; blue-black berries spice dried caribou and purify camp water. |
| **Ring-Lake Bogbean (Menyanthes annularis)** | `moat_buckbean` | `Medicinal` | **Wood/Yield:** none | Bitter rhizome steeped by Yuni settlers as a warming stomach tonic and fever-breaker. |
| **Shatter-Scree Rowan (Sorbus suevitica)** | `breccia_rowan` | `Medicinal` | **Wood/Yield:** carving, bow-stave<br>**Edible:** rowan berry | Springy tough wood for snowshoe frames and bow-staves; frost-sweetened berries ferment into tart pioneer cider. |
| **Tagamite Glass-Saxifrage (Saxifraga vitrea)** | `melt_saxifrage` | `Medicinal` | **Wood/Yield:** none | Astringent mineral-rich leaf poultice slows bleeding and dissolves kidney grit. |

### Biome: `rift`
*Total qualifying species: **13** (Medicinal: 9, Reagent: 0, Fuel: 8)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Baobab** | `baobab` | `Medicinal` | **Wood/Yield:** cord (the bark)<br>**Edible:** fruit pulp, leaves | The pale pods hold a dry, tart pulp (a catalog piece, not drawn on the stage); the bark is stripped for cord without killing the tree. |
| **Beard tree** | `beardtree` | `Fuel` `Medicinal` | **Wood/Yield:** fuel | The beard moss is bedding, tinder and a wound pad. |
| **Cloud lobe tree** | `cloudlobe` | `Fuel` | **Wood/Yield:** fuel | — |
| **Curl succulent** | `curly` | `Medicinal` | **Wood/Yield:** none | The sap soothes burns. |
| **Dragon tree** | `dragon` | `Medicinal` | **Wood/Yield:** none | The red resin is a dye, a varnish and a wound dressing. |
| **Giant groundsel** | `groundsel` | `Fuel` | **Wood/Yield:** fuel (the dead leaves) | The dead leaves cloak the stem and burn hot. |
| **Lobe tree** | `lobetree` | `Fuel` | **Wood/Yield:** fuel | The hanging pods are bitter: left to the bats. |
| **Peak pine** | `pine` | `Fuel` `Medicinal` | **Wood/Yield:** timber, fuel | The pitch seals pots and dresses cuts. |
| **Rift acacia** | `acacia` | `Fuel` `Medicinal` | **Wood/Yield:** fuel, thorn fences<br>**Edible:** pods (famine), gum | The pods and the gum (the pods are a catalog piece, not drawn on the stage). |
| **Rift stone pine** | `stonepine` | `Fuel` | **Wood/Yield:** timber, fuel<br>**Edible:** pine nuts | Nuts from the cones (a catalog piece, not drawn on the stage). |
| **Silver scrub** | `silverscrub` | `Fuel` `Medicinal` | **Wood/Yield:** fuel | A bitter aromatic tea. |
| **Thornwhip** | `thornwhip` | `Medicinal` | **Wood/Yield:** none | The thorns numb where they sting; healers milk the red heads for a salve, gloved. |
| **Tree aloe** | `aloetree` | `Medicinal` | **Wood/Yield:** none | The gel dresses burns. |

### Biome: `riftrim`
*Total qualifying species: **4** (Medicinal: 2, Reagent: 0, Fuel: 2)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Moor sponge** | `moorsponge` | `Fuel` | **Wood/Yield:** fuel (peat) | A copper-green moss bog that holds the fog's water. |
| **Reindeer lichen** | `cladonia` | `Medicinal` | **Wood/Yield:** none | — |
| **Rimroot** | `rimroot` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** root (dried, as medicine) | The medicine: the dried root is a purgative and a fever remedy. |
| **Veil thread** | `veilthread` | `Fuel` | **Wood/Yield:** fuel (tinder), stuffing | Copper-gold filaments metres long, combing the fog for water. |

### Biome: `ringisles`
*Total qualifying species: **13** (Medicinal: 10, Reagent: 1, Fuel: 6)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Beach morning glory (a creeper)** | `creeper` | `Medicinal` | **Wood/Yield:** none | Its runners bind the sand; a leaf poultice for stings. |
| **Breadfruit** | `breadfruit` | `Medicinal` | **Wood/Yield:** timber, canoes<br>**Edible:** fruit (roasted, baked, fermented) | The staple of the windward villages: roasted whole in the fire or pit-fermented for the lean months; the latex caulks canoes. |
| **Clove** | `clove` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** flower buds (dried: cloves) | The buds are picked pink before they open and dried in the sun: the dearest trade crop of the isles. |
| **Corkwood (a commiphora)** | `corkwood` | `Fuel` `Medicinal` | **Wood/Yield:** carving (light)<br>**Edible:** young leaves, resin | The bark peels in paper; the resin is the islanders' myrrh, burnt at the ancestor stones. |
| **Mango** | `mango` | `Medicinal` `Reagent` | **Wood/Yield:** timber<br>**Edible:** fruit | Eaten green with salt and ripe from the tree; the bark is a remedy for the flux. |
| **Naupaka (beach shrub)** | `naupaka` | `Medicinal` | **Wood/Yield:** none | — |
| **Rainforest ferns** | `fern` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** fiddleheads | — |
| **Red ginger** | `ginger` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** rhizome | — |
| **Salt cedar (a tamarisk)** | `tamarisk` | `Fuel` `Medicinal` | **Wood/Yield:** fuel, posts<br>**Edible:** manna (sweet exudate) | Grows where nothing else will on the salt; the salt workers burn it under the boiling pans. |
| **Scrub thorn (a low flat-topped acacia)** | `scrubthorn` | `Fuel` | **Wood/Yield:** fuel, fence thorn<br>**Edible:** gum, pods (fodder) | Cut and laid in rings for the pens: the goats' and the pigs' thorn fences. |
| **Sea grape** | `seagrape` | `Fuel` `Medicinal` | **Wood/Yield:** fuel<br>**Edible:** grapes | The purple grapes ripen in bunches through the dry season; the big leaves wrap food in the earth oven. |
| **Thorn scrub (low acacia and commiphora)** | `thornbush` | `Fuel` | **Wood/Yield:** fuel | The scrub layer the browsers keep low. |
| **Wrack and drift** | `wrack` | `Fuel` | **Wood/Yield:** fuel | Dried wrack mulches the taro; driftwood for the fires. |

### Biome: `scablands`
*Total qualifying species: **11** (Medicinal: 8, Reagent: 2, Fuel: 1)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Alkali glasswort** | `alkalicrust` | `Reagent` | **Wood/Yield:** none<br>**Edible:** shoot | Jointed crimson-tipped succulent ringing the plunge lake's white alkali rim; salty shoots eaten pickled, ash yields soda flux. |
| **Caliche cup-fungus** | `calichecup` | `Reagent` | **Wood/Yield:** none | Chalk-rimmed earthen cups fruiting in damp silt cracks under erratic boulders; spore powder used as pale mineral paint binder. |
| **Cataract liverwort** | `cataractliver` | `Medicinal` | **Wood/Yield:** none | Dark emerald scalloped ribbons on dripping basalt shelves below the dry falls; steeped as a bitter fever-tea and green dye. |
| **Cliff-ledge harebell** | `ledgebell` | `Medicinal` | **Wood/Yield:** none | Nodding violet bells on wiry stems tucked into red-interbed benches along stepped coulee walls; petals yield pale blue ink. |
| **Coulee stonecrop** | `basaltstonecrop` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** leaf | Fleshy bronze-green rosettes wedged in columnar basalt joints; juicy acid leaves quench thirst and soothe scrapes. |
| **Erratic shade-moss** | `erraticshade` | `Medicinal` | **Wood/Yield:** none | Velvet moisture-trapping cushions tucked into the north shadow of dam-concrete and basalt erratics; absorbent wound dressing. |
| **Kolk pennyroyal** | `kolkmint` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** leaf | Aromatic creeping herb carpeting damp mud collars of receding potholes; brewed as tea and rubbed on skin as a gnat repellent. |
| **Red-bed thyme** | `interbedthyme` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** leaf | Woody mats of fragrant grey-green leaves spilling over ochre-red volcanic interbeds; culinary herb and antiseptic wash. |
| **Scour thistle** | `scourthistle` | `Medicinal` | **Wood/Yield:** fibre (bast cordage)<br>**Edible:** root | Spiny silver-veined rosettes on flood-gravel bars; taproots roasted for winter fare and stems retted for tough cordage. |
| **Spray fern** | `sprayfern` | `Medicinal` | **Wood/Yield:** none | In the seeps at the foot of the dry falls, where its spray once fell: the only fern for a hundred kilometres; frond poultice cools burns. |
| **Talus broom** | `screebroom` | `Fuel` | **Wood/Yield:** fuel (hot brushwood) | Low green-twigged shrubs gripping basalt talus under coulee rims; burns clean and hot as campfire fuel and binds into stiff brooms. |

### Biome: `sedesert`
*Total qualifying species: **19** (Medicinal: 14, Reagent: 0, Fuel: 10)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Creosote bush** | `creosote` | `Fuel` `Medicinal` | **Wood/Yield:** fuel | A bitter tea for colds; it smells of rain. |
| **Desert rose** | `rose` | `Medicinal` | **Wood/Yield:** none | The sap is an arrow poison; a little of it a heart medicine. |
| **Dragon tree** | `dragon` | `Medicinal` | **Wood/Yield:** none | The red resin (dragon's blood) is a dye, a varnish and a wound powder. |
| **Hoodia** | `hoodia` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** stems | Chewed against hunger and thirst on a long walk. |
| **Joshua tree** | `yucca` | `Fuel` | **Wood/Yield:** fuel<br>**Edible:** flower buds (roasted), seeds | The buds are roasted in spring; the leaf fibre makes sandals. |
| **Lichen** | `lichen` | `Medicinal` | **Wood/Yield:** none | A dye. |
| **Mantis fig** | `figv` | `Medicinal` | **Wood/Yield:** none (one tree is a grove)<br>**Edible:** figs | Ficus vasta of Socotra's wadis: a fig tree is the village's shade and meeting place; the figs eaten fresh and dried, the latex a wart salve. |
| **Mesquite** | `mesquite` | `Fuel` `Medicinal` | **Wood/Yield:** fuel, posts, charcoal<br>**Edible:** pods (ground into flour) | Sweet pods dried and ground for mesquite cakes; the gum is a salve. |
| **Mountain agave** | `agave` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** heart (pit-roasted), flower stalk | The heart is pit-roasted sweet; the leaves give fibre (not in the catalog yet). |
| **Myrrh** | `myrrh` | `Medicinal` | **Wood/Yield:** none (thorny) | Commiphora: the resin bled from the peeling bark is myrrh, the merchant houses' second trade; a wound wash and an incense. |
| **Prickly pear** | `pear` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** tunas, young pads | Orange-red tunas along the pad rims, peeled; young pads fried. |
| **Saltbush** | `bowlsaltbush` | `Fuel` | **Wood/Yield:** fuel<br>**Edible:** leaves (salty greens) | Grazing; the leaves eaten as salty greens. |
| **Saltbush** | `saltbush` | `Fuel` | **Wood/Yield:** fuel<br>**Edible:** leaves (salty greens) | — |
| **Saxaul** | `saxaul` | `Fuel` | **Wood/Yield:** the densest firewood there is; charcoal | Haloxylon of the salt deserts: a fire of it burns all night. |
| **Socotran frankincense** | `incense` | `Medicinal` | **Wood/Yield:** none | Boswellia: the resin tapped from the papery bark is the incense the Izani merchant houses came for; a medicine for the lungs. |
| **Socotran pomegranate** | `pom` | `Fuel` `Medicinal` | **Wood/Yield:** fuel<br>**Edible:** fruit (sour) | Punica protopunica: the sour fruit and the rind, a dye and a medicine for the gut. |
| **Spinifex** | `spinifex` | `Fuel` `Medicinal` | **Wood/Yield:** thatch | The resin is a glue for spear heads. |
| **Tamarisk** | `tamarisk` | `Fuel` | **Wood/Yield:** timber, fuel<br>**Edible:** manna (the scale insects' sweet secretion on the twigs) | Salt crystals on the leaves; the manna is a sweetener. |
| **Umbrella thorn** | `thorn` | `Fuel` `Medicinal` | **Wood/Yield:** fuel, posts, fencing (the thorns)<br>**Edible:** pods (fodder) | Vachellia tortilis: the browse of the steppe; the gum a sweet and a glue; the bark a tan. |

### Biome: `seouterwall`
*Total qualifying species: **12** (Medicinal: 9, Reagent: 0, Fuel: 8)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Bobby-sock sedge** | `bobbysocksedge` | `Fuel` | **Wood/Yield:** woven thatch, insulation mats, tough cordage fibre, peat fuel | Tall peat-skirted tussock sedge lining warm seep shores and cirque meadows (PLAN.md Oasis 2); provides roof thatch and dry winter bedding. |
| **Cordillera sweetroot** | `sweetroot` | `Medicinal` | **Wood/Yield:** soil-binding fodder<br>**Edible:** sweet woody taproot | Hedysarum: fern-leaved alpine legume with rose-purple spikes on moraine turf and larch lees (PLAN.md Oasis 3); sweet root chewed for stamina and throat soothing. |
| **Cordillera yareta** | `yareta` | `Fuel` `Medicinal` | **Wood/Yield:** resinous cushion fuel, caulking adhesive resin | Azorella compacta: rock-hard emerald cushion domes on high wind-blasted scree and fellfield; burns hot as fuel where no timber grows and yields a medicinal altitude-lung balm. |
| **Gate-Bell mountain sorrel** | `mtnsorrel` | `Medicinal` | **Wood/Yield:** red-brown root dye<br>**Edible:** tart vitamin-C leaves (salad) | Oxyria digyna: fleshy kidney-shaped crimson-rimmed leaves in wet snowmelt gravel and cirque ledges (PLAN.md Oasis 1); antiscorbutic trail greens. |
| **God-Bore tola shrub** | `tola` | `Fuel` `Medicinal` | **Wood/Yield:** resinous firewood fuel, aromatic varnish resin, green-gold dye | Parastrephia: low wind-clipped evergreen resinous shrub on dry sunny puna and col edges; burns fiercely in high wind and brews an altitude tea. |
| **Godsgate ichu bunchgrass** | `punagrass` | `Fuel` | **Wood/Yield:** roofing thatch, twisted rope cordage, quick kindling fuel | Stipa ichu: golden-straw wiry tussock grass dominating the outwash col and sunny puna slopes; twisted into pack-rope and adobe binder. |
| **Goldroot** | `goldroot` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** the root (dried: smells of roses) | Roseroot (Rhodiola rosea), the thin-air stamina herb (PLAN.md section 4): fleshy rosettes in the scree under the crags. |
| **Mirror-Scarp woolly willow** | `woollywillow` | `Fuel` `Medicinal` | **Wood/Yield:** flexible basketry withies, weaving rods, kindling fuel | Salix lanata: silver-felted dwarf willow hugging tarn strands and moraine hollows (PLAN.md Oasis 3); salicin bark treats pass fever and aches. |
| **Moraine crowberry** | `crowberry` | `Fuel` `Medicinal` | **Wood/Yield:** purple-black berry dye, kindling fuel<br>**Edible:** thirst-quenching black berries | Empetrum: mat-forming alpine heath carpeting moraine till and krummholz lees; glossy berries quench pass thirst and stain leather deep plum. |
| **Oidong snow lotus** | `snowlotus` | `Fuel` `Medicinal` | **Wood/Yield:** woolly tinder and padding fibre | Saussurea: pale woolly hooded alpine flower on frosty jade-karst talus and fellfield (PLAN.md Oasis 4); prized medicinal altitude-sickness tonic. |
| **Pass fireweed (Ivan-chai)** | `ivanchai` | `Medicinal` | **Wood/Yield:** silky seed-fluff stuffing and cordage fibre<br>**Edible:** young spring shoots, fermented leaf tea | Chamaenerion angustifolium: tall magenta-spiked pioneer colonizing meltwater fans and gravel bars (PLAN.md Oasis 5); brewed as a soothing caravan tea. |
| **Puya (the cordillera's giant bromeliad)** | `puya` | `Fuel` | **Wood/Yield:** the dead spike (firewood where nothing else burns) | Puya raimondii of the puna: a rosette of saw-edged silver-blue leaves a man's height across; after decades a spike of 4-9 m and thousands of flowers, then it dies and the spike stands for years. A few to a hillside, on the sunny slopes and the scree. |

### Biome: `shighlands`
*Total qualifying species: **16** (Medicinal: 13, Reagent: 0, Fuel: 9)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Coil juniper** | `coiljuniper` | `Fuel` `Medicinal` | **Wood/Yield:** fuel (dense, slow)<br>**Edible:** berries (flavouring) | The berries are steeped as a bitter; the wood is the herders' fire. |
| **Coilbark** | `coilbark` | `Fuel` | **Wood/Yield:** timber (it splits along its twist: turned work only), fuel (the split offcuts) | Bowls and spindles are turned from it so the grain's spiral runs round them; the splits and offcuts are the winter firewood. |
| **Crozier tree fern** | `crozier` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** croziers (boiled), trunk starch (famine) | The croziers are the season's first green food; the hairs are a wound packing. |
| **Fallen spiral cones** | `cone` | `Fuel` | **Wood/Yield:** fuel<br>**Edible:** seeds | Gathered for their nuts, then burned: they flare in a spiral. |
| **Giant groundsel** | `groundsel` | `Medicinal` | **Wood/Yield:** none | The dead-leaf skirts stuff bedding; the pith is a fever bitter. |
| **Helix poplar** | `helixpoplar` | `Fuel` `Medicinal` | **Wood/Yield:** straight canyon rafters, roof poles, fuel | The tall riparian timber of Shumar: grown along every snowmelt gorge floor. |
| **Rope pine** | `ropepine` | `Fuel` `Medicinal` | **Wood/Yield:** timber (it splits along its twist: turned and coopered work), resin<br>**Edible:** seeds (the cones' pine nuts) | The cones take three years on the tree; their nuts are the station's winter food. The resin is a wound pitch. |
| **Ruffle-crown** | `ruffle` | `Fuel` | **Wood/Yield:** fuel<br>**Edible:** leaf hearts | The ruffled leaves hold water like a sponge. |
| **Spiral aloe** | `aloe` | `Medicinal` | **Wood/Yield:** none | The gel dresses burns and cracked hands; it is never cut against its spiral. |
| **Spiral frill tree** | `frill` | `Medicinal` | **Wood/Yield:** poles<br>**Edible:** bud (boiled) | Kin to the Rift's frill tree. The fins are cut for their sap, a bitter tonic; the pale bud is eaten. |
| **Spiral ginger** | `ginger` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** rhizome | Its leaves climb the stem in one spiral, like a stair (Costus, refs/01). |
| **Spiral lobelia** | `lobelia` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** nectar | The column stands for years before it flowers once and dies. |
| **Spiral-eye daisies** | `daisy` | `Medicinal` | **Wood/Yield:** none | The florets of each eye are packed in crossing spirals, as a sunflower's are. |
| **Thorn-whorl cushion** | `thornwhorl` | `Fuel` `Medicinal` | **Wood/Yield:** fuel (resinous winter hearth fuel) | Spiny tragacanth cushion with pale straw-ivory thorns in Fibonacci spirals and crimson-violet calyxes. |
| **Twist-apricot** | `whorlapricot` | `Fuel` `Medicinal` | **Wood/Yield:** hard carving wood, fuel<br>**Edible:** apricots, sweet kernels | Wild canyon ancestor of the Shumari terrace orchards; dried apricots and kernels keep through winter. |
| **Whorl-wormwood** | `spiralsage` | `Fuel` `Medicinal` | **Wood/Yield:** tinder | Aromatic silvery-grey steppe subshrub whose feathery shoots spiral at the golden angle; steeped as a bitter tonic. |

### Biome: `shroudhills`
*Total qualifying species: **13** (Medicinal: 6, Reagent: 9, Fuel: 5)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Bearded Mist-Usnea** | `shroudlichen` | `Medicinal` `Reagent` | **Wood/Yield:** none | silver-celadon antibiotic beard-lichen and cloud-moss skeins combing fog from Root-Hammock cables and emergent boughs |
| **Calming Smudge-Myrtle** | `shroud_myrtle_smudge` | `Medicinal` `Reagent` | **Wood/Yield:** none | medicinal balm and aromatic insect-calming smudge-resin burned in Yonni trail braziers |
| **Crimson Cloud-Orchid Spray** | `crimsonorchid` | `Medicinal` | **Wood/Yield:** weaving | arching epiphytic crimson-and-gold orchid sprays on Root-Hammock turf and mossy bough forks; golden cane fiber woven into Spear-Queen armbands |
| **Epiphytic Sky-Berry Heath** | `canopyberry` | `Fuel` | **Wood/Yield:** fuel<br>**Edible:** snow-berries | leathery berry-heath shrubs rooted in suspended 50 cm Root-Hammock peat decks |
| **Matron's Bast-Hibiscus** | `covehibiscus` | `Fuel` | **Wood/Yield:** bast, knees, fuel | multi-stemmed coastal hibiscus stripped and retted by Spear-Queen riggers into rot-proof mooring cordage and outrigger knees |
| **Myrmecophyte Drum-Gall** | `shroud_drum_gall` | `Reagent` | **Wood/Yield:** none | alchemical saltpeter reagent crust precipitated below ant-colony refuse vaults and tannin gall rind |
| **Ravine Giant Rain-Rhubarb** | `giantleaf` | `Reagent` | **Wood/Yield:** none<br>**Edible:** peeled acid-stalk | umbrella-wide pleated rain-catching leaves along cobble torrents; rootstocks yield black-brown net tannin |
| **Saffron Spine-Puya** | `saffroncloak` | `Reagent` | **Wood/Yield:** none | spiny golden-saffron lithophyte rosettes on sun-struck granite Cloak-Tor ribs yielding warm yellow dye lake |
| **Silver Cushion-Celmisia** | `torcushion` | `Fuel` | **Wood/Yield:** fuel | dense silver-velvet alpine daisy cushions hugging storm-scoured Cloak-Tor domes; dry leaf-tomentum prized as spark-tinder |
| **Silver Mist-Sundew Curtain** | `shroud_dew_strand` | `Medicinal` `Reagent` | **Wood/Yield:** none | wound-sealing mucilage sizing and surgical glue |
| **Tor Midge-Butterwort** | `torbutterwort` | `Medicinal` `Reagent` | **Wood/Yield:** none | glistening chartreuse-and-violet mucilage rosettes on wet Cloak-Tor seepage cracks that soothe burns |
| **Weeping Amber-Kauri** | `shroud_amber_kauri` | `Fuel` `Reagent` | **Wood/Yield:** timber | spar timber and golden weeping amber resin stalactites for caulking and varnish |
| **Weeping Rimu-Podocarp** | `amberpodocarp` | `Fuel` `Medicinal` `Reagent` | **Wood/Yield:** timber, resin<br>**Edible:** rimu-berry | pendulous bronze-green rimu cloud podocarp trailing weeping foliage curtains and antiseptic resin |

### Biome: `siphon-pits`
*Total qualifying species: **7** (Medicinal: 4, Reagent: 2, Fuel: 2)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Bellows-root bladder (Pneumatorhiza follis)** | `bellowsroot` | `Medicinal` `Reagent` | **Wood/Yield:** none | Cured pneumatic bladders stitched into smithy bellows and airtight reagent flasks; bitter root sap brewed as a chest physic. |
| **Chimney-spore candle (Ceratubea procera)** | `chimneyspore` | `Fuel` | **Wood/Yield:** waxy stalk fuel | Hollow wax-sheathed stalks harvested whole as slow-burning caravan torches and tinder fuel. |
| **Dwarf blue willow** | `bluewillow` | `Medicinal` | **Wood/Yield:** withies (baskets) | Supple basket withies; willow bark steeped as a fever tea. |
| **Dwarf frost-siphon (Siphonostoma nanum)** | `frostsiphon` | `Medicinal` | **Wood/Yield:** none | Dense winter-cured wax fleece prized for insulated roper mittens and frostbite balm. |
| **Orange rock lichen** | `rocklichen` | `Medicinal` | **Wood/Yield:** none | Boiled with alum for a fast orange wool dye and wound wash. |
| **Rime-feather wirebush (Pterocera rigida)** | `rimefeatherbush` | `Fuel` | **Wood/Yield:** brushwood fuel | Wax-impregnated wire twigs that catch a spark in sleet; bundled by caravan drovers as storm fuel and stiff brooms. |
| **Sulfur-wax vent collar (Thiocera crateris)** | `acidventcollar` | `Reagent` | **Wood/Yield:** none | Scraped sulfur-wax rind refined as an alchemical reagent, vulcanizing flux and yellow ochre pigment. |

### Biome: `slabfields`
*Total qualifying species: **6** (Medicinal: 4, Reagent: 0, Fuel: 2)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Apron void-bladder** | `voidlung` | `Medicinal` | **Wood/Yield:** none | Spongy CO2-void bladder dried as respiratory poultice and tinder. |
| **Bench rattle-pod** | `shalebract` | `Fuel` | **Wood/Yield:** tinder (dry papery pods)<br>**Edible:** parched spore-meal (famine food) | Papery dry-bench spore pods harvested for dry tinder. |
| **Block lichen** | `blocklichen` | `Medicinal` | **Wood/Yield:** none | Boiled, an orange dye; its rings tell how long a block has lain. |
| **Fault-seep coral** | `pateracoral` | `Medicinal` | **Wood/Yield:** none | Branched silica-fungoid tuft ground as fine abrasive and astringent powder. |
| **Gas-hollow bell** | `co2bell` | `Medicinal` | **Wood/Yield:** none | Leathery gas-hollow dome; its presence warns travellers of night CO2 pools. |
| **Tilted-slab cushion** | `tiltcush` | `Fuel` | **Wood/Yield:** fuel (dried resinous cushion) | Wind-hardened slab cushion burned as slow high-altitude camp fuel. |

### Biome: `spiderlake`
*Total qualifying species: **17** (Medicinal: 15, Reagent: 8, Fuel: 5)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Bleach-Scar Vanguard Fireweed (Chamaenerion calciphilum)** | `bleachfireweed` | `Medicinal` | **Wood/Yield:** fiber<br>**Edible:** fireweed shoot | Spring shoots steamed as greens; silky seed-down twisted into lantern wicks and blossoms steeped as soothing anti-inflammatory tea. |
| **Calming Smudge Cliff-Fern (Polypodium porphyriticum)** | `porphyryfern` | `Medicinal` `Reagent` | **Wood/Yield:** none | Dried golden spore-fronds burned with smudge-myrtle in silk-wright smudge-pots to calm colonies peacefully into brood-domes; alchemical reagent. |
| **Chalcedony Window-Dome (Fenestraria carneliana)** | `agate_window` | `Medicinal` `Reagent` | **Wood/Yield:** none | Clear biogenic chalcedony skylight lenses polished into silk-thread inspection loupes; cooling sub-lens gel treats sinter burns. |
| **Communal Silk Brood-Pavilion and Fen Air-Bell (Arachneapolita nest dome)** | `broodpavilion` | `Medicinal` | **Wood/Yield:** fiber, padding | Shed seasonal outer weather-shells carded into waterproof Cloud-Fleece parkas and sterile surgical dressings. |
| **Dolomite Mist-Tea Bush (Camellia spelea)** | `grottocamellia` | `Fuel` `Medicinal` | **Wood/Yield:** fuel<br>**Edible:** mist-tea leaf | Steeped by silk-reelers and Pioneer surveyors into brisk focus-sharpening mist tea; cold-pressed seed oil lubricates bronze bobbin sheaves. |
| **Golden-Filament Shore Spider-Lily (Lycoris arachnoides)** | `shorespiderlily` | `Medicinal` | **Wood/Yield:** none | Alkaloid-rich bulbs yield insect-proof starch paste for binding Amber-Seal silk-parchment ledgers and treaty scrolls. |
| **Hum-Ria Smudge Bog-Myrtle (Myrica sericifera)** | `silkbogmyrtle` | `Fuel` `Medicinal` `Reagent` | **Wood/Yield:** fuel | Canonical Hum-Ria smudge-myrtle burned with cliff-fern spores to calm Arachneapolita spiders during live 6-day silk harvest; anoints northern scouts against shroud-ants. |
| **Liwa-Toga Canal Indigo (Indigofera liwatoga)** | `dyersindigo` | `Medicinal` | **Wood/Yield:** none | Fermented in warm alkaline spring water to yield fast royal-indigo dye for SL4 19.2 m Lake-Sheen Gossamer canal bolts. |
| **Pneumatophore Ruby Tether-Vine (Physophora rubra)** | `bladder_tether` | `Medicinal` | **Wood/Yield:** cordage | Cured ruby float-bladders serve as waterproof net-buoys and warm lantern shades; sinewy chitinous tendons twisted into bowstrings. |
| **Porphyry Rim-Pine (Pinus porphyritica)** | `porphyrypine` | `Fuel` | **Wood/Yield:** timber, resin<br>**Edible:** pine nut | Straight rampart spar timber and aromatic waterproof caulking pitch. |
| **Reactive Chitin-Web (Myceliophaga sanguinea)** | `blood_strangler` | `Medicinal` `Reagent` | **Wood/Yield:** none | Calcified arterial-red chitin-web cables boiled with alum into rot-proof piling wash and dielectric coil-varnish flux; alchemical reagent. |
| **Sanguine Flute-Colony (Sanguinitubus ejecticus)** | `carnelian_organpipe` | `Reagent` | **Wood/Yield:** none | Calcined silica-chitin chimney tubes ground into refractory porcelain kiln grog and high-heat assay crucibles; alchemical reagent. |
| **Snare-Mouth Fen Pitcher (Sarracenia sericea)** | `silkfenpitcher` | `Medicinal` `Reagent` | **Wood/Yield:** none | Enzymatic pitcher fluid used as a mild spot-cleanser for raw gossamer bolts; alchemical reagent. |
| **Spindle-Willow (Salix arachnophila)** | `spindlewillow` | `Fuel` `Medicinal` | **Wood/Yield:** weaving, cordage, fuel | Salicin-rich bark tea; supple pollard wands framed into removable silk-weir reels. |
| **Warm-Seep Great Sundew (Drosera thermarum)** | `fensundew` | `Medicinal` `Reagent` | **Wood/Yield:** none | Mucilaginous ruby dew-drops boiled into soothing cough-balm and luminous sizing glaze for fine gossamer warp threads; alchemical reagent. |
| **Warm-Seep Sacred Lotus (Nelumbo thermophila)** | `lakelotus` | `Medicinal` | **Wood/Yield:** fiber<br>**Edible:** lotus rhizome, lotus seed | Crisp starchy rhizomes and seeds simmered in Silk Principality banquets; stem fibers spun into sacred lamp-wicks. |
| **Weeping Ria-Amber Sweetgum (Liquidambar lacrymans)** | `weepingliquidambar` | `Fuel` `Medicinal` `Reagent` | **Wood/Yield:** timber, resin | Tapped golden ria-amber resin seals Cloud-Fleece palace roofs, varnishes Pioneer telegraph coils, and scents Court of the Amber Seal wax; alchemical reagent. |

### Biome: `springhollows`
*Total qualifying species: **19** (Medicinal: 15, Reagent: 8, Fuel: 7)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Bleach-Edge Strangler-Creeper (Liana & Retinol-Plum Front)** | `stranglervine` | `Medicinal` `Reagent` | **Wood/Yield:** cordage | Bitter alkaloid bark extract used as pest-repellent varnish and tough bast cordage. |
| **Bleach-Scar Vanguard Fireweed (Chamaenerion calicicola)** | `bleachfireweed` | `Medicinal` | **Wood/Yield:** cordage<br>**Edible:** young shoot, blossom tea | Pioneer herb colonizing neutralized Ancient defoliant hardpans; silky seed-down stuffs waterproofed vests. |
| **Chalcedony Window-Dome (Fenestraria carneliana)** | `agate_window` | `Medicinal` `Reagent` | **Wood/Yield:** none | Clear biogenic chalcedony skylight lenses polished into Pioneer survey loupes; inner gel cools chemical burns. |
| **Fenestre Phreatic Glow-Mushroom (Mycena cyanophreatica)** | `fenestreglowmush` | `Medicinal` `Reagent` | **Wood/Yield:** none<br>**Edible:** glow mushroom | Cold-light subterranean lantern phosphor and soothing cave-damp poultice grown in tube_ozarks_15 dark beds. |
| **Gossan Calamine-Violet (Viola calaminaria)** | `zincviolet` | `Medicinal` | **Wood/Yield:** none | Obligate zinc-lead gossan hyperaccumulator whose violet-gold cushions pinpoint shallow sphalerite-galena lodes. |
| **High-Ria Terraced Whorl-Olive (Olea verticillata)** | `whorlolive` | `Medicinal` `Reagent` | **Wood/Yield:** timber, carving<br>**Edible:** whorl olive | Pressed golden culinary and lamp oil; dense burled heartwood turned for Pioneer flux-compass housings. |
| **Hollow Rose-Cercis (Cercis calcicola)** | `redbudkarst` | `Fuel` `Medicinal` | **Wood/Yield:** fuel, weaving<br>**Edible:** edible flower | Astringent inner bark tea; flexible basket shoots. |
| **Karst Chinkapin Oak (Quercus muehlenbergii)** | `chinkapinoak` | `Fuel` | **Wood/Yield:** timber, fuel<br>**Edible:** sweet acorn | Sweet low-tannin acorns roasted for flour and mast-fed pork; dense white-oak cooperage timber. |
| **Karst Fluted Hornbeam (Carpinus dolomitica)** | `dolomitehornbeam` | `Fuel` | **Wood/Yield:** timber, fuel<br>**Edible:** hornbeam nutlet | Iron-hard sinewy white timber carved into boat-lift gear teeth, windlass cogs, and lock levers. |
| **Reactive Chitin-Web (Haematoplexus calcificans)** | `blood_strangler` | `Reagent` | **Wood/Yield:** cordage | Calcified arterial-red chitin cables harvested along Bleach-Scar seams as acid-resistant lashing. |
| **Sanguine Flute-Colony (Sanguinitubus porphyriticus)** | `carnelian_organpipe` | `Reagent` | **Wood/Yield:** none | Calcined fluted silica-chitin chimneys ground into refractory Calamine Brass crucible grog. |
| **Sapphire-Boil Watercress (Nasturtium fontanum)** | `artesianwatercress` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** peppery greens | Crisp antiscorbutic spring greens harvested year-round from ice-free +18 C calcium-rich resurgence boils. |
| **Shut-In Red-Rock Pine (Pinus porphyritica)** | `porphyrypine` | `Fuel` `Medicinal` | **Wood/Yield:** timber, fuel<br>**Edible:** pine nut | Pitch-pine tar and resin for waterproofing High-Ria boat-lift caissons. |
| **Sikwingi Karst Saffron Crocus (Crocus sikwingensis)** | `karstsaffron` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** saffron stigma | Luxury High-Ria crimson-gold spice and ceremonial textile dye grown on dry-stone dolomite terraces. |
| **Sikwingi Terraced Wild-Tea (Camellia sikwingensis)** | `karstwildtea` | `Fuel` `Medicinal` | **Wood/Yield:** fuel<br>**Edible:** karst mist-tea | Shade-sweetened spring leaf buds pan-fired in Calamine Brass woks for High-Ria court tea. |
| **Sinkhole Karst Spicebush (Lindera fenestralis)** | `fenestrespicebush` | `Fuel` `Medicinal` | **Wood/Yield:** fuel<br>**Edible:** allspice berry, aromatic twig | Fragrant oil-rich red drupes dried as warming karst pepper; steeped bark eases chill fever. |
| **Travertine Drip-Wall Maidenhair (Adiantum tuficola)** | `travertinemaidenhair` | `Medicinal` | **Wood/Yield:** weaving | Glossy black wire-rachis woven into fine High-Ria hat-braid; soothing demulcent frond syrup. |
| **Twilight Calcifying Glow-Curtain (Bryofungus stalactiticus)** | `tufabryum` | `Medicinal` `Reagent` | **Wood/Yield:** none | Porous light tufa-stone sawn for acoustic vaulting; glowing mucilage salve and alchemical reagent. |
| **Weeping-Amber Karst Storax (Liquidambar lachrymans)** | `weepingamberstorax` | `Fuel` `Medicinal` `Reagent` | **Wood/Yield:** timber, resin | Exudes electrostatic golden ria-amber resin prized by Pioneer Sap-Breakers for dielectric coil-varnish and Seal-Bank wax. |

### Biome: `stalker-gate`
*Total qualifying species: **3** (Medicinal: 1, Reagent: 0, Fuel: 2)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Boulder shear-cushion** | `shearmoss` | `Fuel` | **Wood/Yield:** tinder, insulation | Hard siliceous cushion restricted to aerodynamic wind-shadows behind defile boulders. |
| **Gate krummholz** | `krumm` | `Fuel` | **Wood/Yield:** fuel (wayhouse hearth firewood) | Downwind-flagged woody scrub hugging headwall lee pockets to +2,900 m; sole firewood of the Kept Wayhouses. |
| **Vapora rime-fern** | `rimefern` | `Medicinal` | **Wood/Yield:** none | Grows strictly on Lake Vapora's steam-freeze condensate line; steeped fronds relieve altitude cough. |

### Biome: `steaming-seamounts`
*Total qualifying species: **3** (Medicinal: 1, Reagent: 2, Fuel: 0)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Brucite vent-cushion** | `brucitecushion` | `Medicinal` | **Wood/Yield:** none | Alkaline-tolerant pH 11.5 Lost-City seep cushion; crushed paste neutralizes acid burns. |
| **Laze-shoal subtidal kelp** | `shoalkelp` | `Reagent` | **Wood/Yield:** potash kiln-ash<br>**Edible:** dried kombu blades | Macrotidal kelp forest anchoring steaming seamount shoals; burned for potash and iodine. |
| **Proton-gradient curtain wall** | `curtain_frond` | `Reagent` | **Wood/Yield:** none | Chemolithotrophic living wall spanning pH 2.4 acid solfatara and pH 11.5 serpentinite confluences; black Fe-Ni sulfide crust on one face, white brucite on the other. |

### Biome: `swbay`
*Total qualifying species: **17** (Medicinal: 16, Reagent: 1, Fuel: 5)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Ash cherry** | `cherry` | `Medicinal` | **Wood/Yield:** fine timber (small)<br>**Edible:** cherries | Planted for its blossom by the bay's tombs and gardens; the sour fruit is dried, the bark steeped for coughs (the fruit is a catalog piece, not drawn on the stage). |
| **Bay torch-ginger** | `torchginger` | `Fuel` `Medicinal` | **Wood/Yield:** beaten cane pulp (coarse wrapping paper)<br>**Edible:** flower torch bud (aromatic sour-spicy stew relish), seed-pod (cardamom-like spice) | An aromatic zingiber of rainforest streams and damp cove hollows sending up two-metre leafy canes beside waxy crimson torch-inflorescences. Buds season fish curries; crushed rhizome repels leeches. 1.2-2.4 m. |
| **Bracket tree** | `brackettree` | `Fuel` `Medicinal` | **Wood/Yield:** fuel | The dried brackets are tinder and a styptic. |
| **Copper-seam rock-samphire** | `chalcosamphire` | `Medicinal` | **Wood/Yield:** burnt plant ash (soda-alkali flux for glass and soap)<br>**Edible:** fleshy shoot (brined aromatic sea-pickle) | A fleshy blue-verdigris succulent of spray-washed rock and epidote-magnetite skarn selvages whose copper-tinted stems betray chalcopyrite and iron seams along the Almua-Voth coast. Brined shoots keep a year in amphorae. 0.25-0.6 m. |
| **Coquina beach-bean** | `coquinavine` | `Medicinal` | **Wood/Yield:** tough stem runners (crab-pot lashings)<br>**Edible:** young pod (sliced and boiled), bean (leached and roasted) | A vigorous creeping legume binding Ring Sea beach berms and carbonate-shelf visors with glossy paired leaflets and magenta-violet pea blossoms. Binds shifting sand. 0.15-0.4 m. |
| **Dragon tree** | `dragon` | `Medicinal` | **Wood/Yield:** none | The red resin is a dye and a wound dressing. |
| **Drip-cap shelf-fungoid** | `dripcap` | `Fuel` `Medicinal` | **Wood/Yield:** dried bracket tinder (smoulders through monsoon squalls)<br>**Edible:** young margin (parboiled) | The southwest bay's signature weeping shelf-fungoid: glazed amber-violet brackets fringed with mucilage threads on drowned masonry, hyperjungle logs and shaded cove rock. Yields waterproof caulk glue and monsoon fire-punk. 0.3-0.9 m. |
| **Gate baobab** | `baobab` | `Medicinal` | **Wood/Yield:** none (bark fibre for rope)<br>**Edible:** gatepod pulp, seeds | The orange pods hang metres long and are sawn into rounds; the pulp dries into gatepod chalk. |
| **Ironbark** | `ironbark` | `Medicinal` | **Wood/Yield:** timber (the hardest) | The bark is a tanning dye. |
| **Karst ribbon-weed** | `springstrap` | `Reagent` | **Wood/Yield:** woven eel-traps and fish-basket linings<br>**Edible:** tender white stolon base | Emerald ribbon-tufts waving in clear carbonate spring runs and river riffles. Dried straps weave springy sleeping mats; calcified ash serves as lime flux. 0.4-1.1 m. |
| **Prism gum** | `prismgum` | `Medicinal` | **Wood/Yield:** timber (the shed strips for kindling) | The leaf oil is a chest rub. |
| **Ring-Sea sea-grape** | `bayseagrape` | `Fuel` `Medicinal` | **Wood/Yield:** crooked boat-knees, charcoal<br>**Edible:** grape-cluster (tart-sweet coastal fruit, fermented into bay wine) | A wind-planed littoral shrub of Ring Sea beaches and raised fossil shore benches with round salt-glazed leaves and hanging clusters of purple sea-grapes. Bark tannin cures fishing nets. 1.0-2.6 m. |
| **Skarn cliff-caper** | `epidotecaper` | `Medicinal` | **Wood/Yield:** tough root-bark<br>**Edible:** flower bud (pickled in sea-salt as capers), berry (peppery caperberry) | A deep-rooted cliff shrub wedged into Almua's contact-marble quarry steps and volcanic bluffs, cascading grey-green coin leaves and white-whiskered blooms. Pickled buds travel on Ring Sea ships against scurvy. 0.6-1.5 m. |
| **Surf spider-lily** | `spraycrinum` | `Medicinal` | **Wood/Yield:** none | A salt-spray amaryllis of beach ridges and karst-spring lips bearing fountains of glossy strap leaves and fragrant white spider-lily umbels. Mucilaginous bulb poultice draws sea-spine venom; lure wrap. 0.6-1.3 m. |
| **Termite star-aloe** | `savaloe` | `Medicinal` | **Wood/Yield:** dried flower-stalks (arrow foreshafts)<br>**Edible:** nectar (drawn from tubular coral blooms) | A copper-green succulent rosette of the parasol savannah and dry coastal crowns raising branched torches of coral-orange star blooms. Bitter yellow sap dresses burns and keeps boring beetles out of timber. 0.5-1.3 m. |
| **Umbrella thorn** | `thorn` | `Fuel` `Medicinal` | **Wood/Yield:** fuel, fencing (the thorny boughs)<br>**Edible:** pods (fodder, famine) | The pods feed the herds; the gum is a sweet (the pods are a catalog piece, not drawn on the stage). |
| **Violet cane-orchid** | `prismorchid` | `Medicinal` | **Wood/Yield:** split golden cane-skin (decorative basket plaiting) | A cane-forming orchid of mossy boulders and rainforest glades bearing sprays of violet-and-gold blooms that echo the prism gums' iridescence. Pseudobulb tea soothes fever; boiled mucilage sets instrument inlays. 0.4-0.95 m. |

### Biome: `swhighlands`
*Total qualifying species: **2** (Medicinal: 1, Reagent: 0, Fuel: 1)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Bottle brush** | `bottlebrush` | `Fuel` | **Wood/Yield:** fuel<br>**Edible:** trunk water (cut) | a swollen water-storing trunk under a blue-green bristle crown, on the dry-summer sunny spurs |
| **Bulb heath** | `bulb_heath` | `Medicinal` | **Wood/Yield:** none | the bulbs store water; their eyespot pores read the light |

### Biome: `swlowlands`
*Total qualifying species: **21** (Medicinal: 17, Reagent: 0, Fuel: 13)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Bay laurel** | `baylaurel` | `Fuel` `Medicinal` | **Wood/Yield:** turnery, fuel<br>**Edible:** leaves (as a spice), berries | The leaves season stew; the oily berries (a catalog piece, not drawn on the stage) are roasted. |
| **Coast oak** | `coastoak` | `Fuel` `Medicinal` | **Wood/Yield:** fuel, tool handles<br>**Edible:** acorns (leached) | Acorns leached and ground (a catalog piece, not drawn on the stage). |
| **Copper ringbark** | `ringbark` | `Fuel` | **Wood/Yield:** tool handles | The copper bark peels in rings for tinder. |
| **Cork oak** | `corkoak` | `Fuel` | **Wood/Yield:** cork, fuel<br>**Edible:** acorns (leached) | Stripped for cork every ninth year; the acorns are a catalog piece, not drawn on the stage. |
| **Ember manzanita** | `manzanita` | `Fuel` `Medicinal` | **Wood/Yield:** carving, fuel<br>**Edible:** berries, cider | Red berries pressed into a cider; the leaves a tea. |
| **Flame parasol** | `flame` | `Fuel` `Medicinal` | **Wood/Yield:** fuel<br>**Edible:** pod pulp | Dark pods round sour-sweet pulp, pressed into cakes. |
| **Flatwood pine** | `pine` | `Medicinal` | **Wood/Yield:** timber, pitch<br>**Edible:** pine nuts (small) | The pitch is tapped for tar and salve. |
| **Flayed madrone** | `madrone` | `Fuel` `Medicinal` | **Wood/Yield:** fuel, turnery<br>**Edible:** berries | Bumpy red berries, mealy and sweet; the bark a tea for sore throats. |
| **Ghost sycamore** | `sycamore` | `Fuel` | **Wood/Yield:** furniture, fuel | The pale mottled timber turns well. |
| **Lantern magnolia** | `magnolia` | `Medicinal` | **Wood/Yield:** light timber | The bark is a bitter tonic. |
| **Lantern mangrove** | `mangrove` | `Fuel` `Medicinal` | **Wood/Yield:** poles, fuel | The lacquered red bark tans hides and dyes nets. |
| **Pillar fig** | `pillarfig` | `Medicinal` | **Wood/Yield:** none (one tree is a grove)<br>**Edible:** figs | Purple figs on the limbs and the fused bole, pink inside; the latex is a wart salve. |
| **Rattle-pod** | `rattlepod` | `Fuel` | **Wood/Yield:** fuel<br>**Edible:** seeds (roasted) | The pods rattle when ripe; the seeds are roasted dark for "rattle coffee". |
| **Ribbon gum** | `gum` | `Medicinal` | **Wood/Yield:** timber | The leaves are steamed against chest colds. |
| **Ribbon-root tree** | `ribbonroot` | `Medicinal` | **Wood/Yield:** timber | The plank roots are cut for canoe boards; the red sap stanches wounds. |
| **Sprawl oak** | `sprawloak` | `Fuel` `Medicinal` | **Wood/Yield:** ship knees, fuel<br>**Edible:** acorns (leached) | Acorns leached and ground (a catalog piece, not drawn on the stage); the bark tans leather. |
| **Star gum** | `stargum` | `Fuel` `Medicinal` | **Wood/Yield:** timber | The resin is a cough syrup. |
| **Sunburn tree** | `sunburn` | `Fuel` `Medicinal` | **Wood/Yield:** fuel | The resin dresses sunburn, hence the name. |
| **Tier cedar** | `cedar` | `Medicinal` | **Wood/Yield:** timber, chests | The scented wood keeps moths from cloth. |
| **Toyon** | `toyon` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** berries (cooked) | Red berries at the tips, as the madrone has them. |
| **Veil willow** | `willow` | `Medicinal` | **Wood/Yield:** basketry, withies | The bark is a fever and pain tea. |

### Biome: `swouterwall`
*Total qualifying species: **16** (Medicinal: 13, Reagent: 4, Fuel: 6)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Aufeis Melt-Saxifrage (Saxifraga aufeis)** | `aufeis_saxifrage` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** tart saxifrage leaves | Crisp spring greens rich in minerals; crushed leaves soothe frost-cracked hands. |
| **Bellows Cushion / Air-Dome (Pulmonaria altissima)** | `lungcushion` | `Medicinal` `Reagent` | **Wood/Yield:** none | High-pass Dalab couriers press damp breathing cloths over sunlit domes to inhale warm ~28% O2 air; dried leaves brew high-altitude respiratory tea. |
| **Cobalt-Sky Frost Lichen (Rhizocarpon altissimum)** | `rime_crust` | `Reagent` | **Wood/Yield:** none | Slow-growing lichenometry marker used by Dalab surveyors to gauge rockfall age; yields yellow-green mineral dye. |
| **Floating Fen-Mat (Sphagnum natans)** | `quaking_sphagnum` | `Fuel` `Medicinal` | **Wood/Yield:** dried peat fuel | Antiseptic absorbent wound-dressing moss and cut-and-dried summer peat fuel bricks along northern lakes. |
| **Hyper-UV Hematite Lichen (Haematomma hyperboreum)** | `sunblood_crust` | `Medicinal` `Reagent` | **Wood/Yield:** none | Ground hematite-rich thallus mixed with ibex tallow into a crimson high-altitude UV-screen salve and fast rust dye. |
| **Hypoxic Rim-Cushion Moss (Grimmia hypoxica)** | `breath_moss` | `Medicinal` | **Wood/Yield:** none | Compressed pillow moss insulates courier ear-flaps and holds clean meltwater like a sponge. |
| **Pass-Scree Ice-Poppy (Papaver trigemini)** | `trigemini_poppy` | `Medicinal` `Reagent` | **Wood/Yield:** none | Mild sedative seed-capsule infusion eases altitude headache and frostbite pain at Trigemini way-cairns. |
| **Paternoster Cloudberry (Rubus paternostris)** | `fen_cloudberry` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** amber cloudberry | Vitamin-rich amber berries preserved in cold tarn-water casks to prevent winter scurvy among mountain drovers. |
| **Polygon-Rim Mountain Avens (Dryas polygona)** | `frost_avens` | `Fuel` `Medicinal` | **Wood/Yield:** tinder<br>**Edible:** avens leaf tea | Tannin-rich leaves brew a restorative mountain tea and tan small marmot pelts; dry seed-plumes catch flint sparks. |
| **Quaking-Bog Ruby Cranberry (Vaccinium palustris)** | `tarn_cranberry` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** ruby bog cranberry | Tart berries dry light for high-pass courier rations and acidify boiled tarn-char stew. |
| **Rime-Lantern Gentian (Gentiana vitrea)** | `glassbell` | `Medicinal` | **Wood/Yield:** none | Bitter gentian taproot harvested after seed-set as a potent alpine febrifuge and digestive tonic. |
| **Rock-Flour Felt Willow (Salix farinosa)** | `moraine_willow` | `Fuel` `Medicinal` | **Wood/Yield:** withes, fuel | Flexible willow withes lash courier sledges; inner bark brews analgesic fever tea on cold marches. |
| **Silver-Peel Dwarf Birch (Betula morainica)** | `moraine_birch` | `Fuel` | **Wood/Yield:** bark tinder, fuel | Oily peeling copper-silver outer bark ignites even in freezing Veil-mist rain; crooked stems fuel drover campfires. |
| **Tarn Spire-Spruce (Picea paternostris)** | `paternoster_spruce` | `Fuel` `Medicinal` | **Wood/Yield:** pole timber, resin pitch<br>**Edible:** spruce needle tea | Straight resonant pole timber for portage skiffs and sleds; boiled resin waterproofs seams and antiscorbutic needle tea wards off winter scurvy. |
| **Veil-Drift Bog Heath (Andromeda velata)** | `bog_rosemary_sw` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** aromatic tea | Fragrant preserving herb packed with salted Trigemini tarn-char in courier panniers. |
| **Veil-Spill Tarn Larch (Larix velata)** | `veil_larch` | `Fuel` | **Wood/Yield:** timber, shingle | Dense water-resistant timber for lake-raft keels and Dalab trail bridges; boiled resin waterproofs leather boots. |

### Biome: `thedome`
*Total qualifying species: **22** (Medicinal: 17, Reagent: 7, Fuel: 6)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Apex Frost-Bell Pasqueflower (Pulsatilla coronata)** | `crownpasque` | `Medicinal` | **Wood/Yield:** none | Silky plumed seed-heads mark frost-heave grus pockets; dried violet petals yield soft lilac ink and mild sedative tea. |
| **Barometric Breath-Fern (Hymenophyllum pneumaticum)** | `cleftfilmyfern` | `Medicinal` | **Wood/Yield:** none | Delicate cooling poultice leaf gathered sparingly by crystal prospectors. |
| **Chalcedony Window-Dome (Agatocactus vitreus)** | `agate_window` | `Medicinal` `Reagent` | **Wood/Yield:** none | Biogenic clear chalcedony skylight caps polished by Upper Ria technicians into magnifier lenses; sub-lens Erythrophyll gel salves windburn. |
| **Contour-Riser Cloud Pine (Pinus coronaria)** | `cloudgarlandpine` | `Fuel` | **Wood/Yield:** timber, resin<br>**Edible:** garland pinyon | Close-grained resonant soundboard wood used by Ria luthiers and wind-harp makers. |
| **Crown-Mist Whorl Rhododendron (Rhododendron nebulosum)** | `cloudrhododendron` | `Fuel` `Medicinal` | **Wood/Yield:** firewood | Leathery fog-combing leaves steeped in measured doses for mountain heart-tonic; dense root-burls turned into Upper Ria tea bowls. |
| **Gnamma-Island Twisted Pine (Pinus insularis)** | `panbonsai` | `Fuel` `Medicinal` | **Wood/Yield:** resin<br>**Edible:** dwarf pine nut | Fragrant slow-grown heartwood prized only from windfall branches for Upper Ria temple incense. |
| **Great Gnamma-Rim Sundew (Drosera pelta-magna)** | `pansundew` | `Medicinal` | **Wood/Yield:** none | Mucilaginous ruby dew-glands harvested for soothing antispasmodic cough tincture and bright gold-crimson silk dye. |
| **Kill-Line Vanguard Fireweed (Chamaenerion calciphilum)** | `bleachfireweed` | `Medicinal` | **Wood/Yield:** fibre<br>**Edible:** fireweed shoot, fireweed honey-tea | Pioneer herb colonizing neutralized Bleach-Scars; fermented leaves yield Ria willow-herb tea, stem bast twists into cordage, and down stuffs quilts. |
| **Kluft Starberry Rowan (Sorbus chasmatica)** | `cleftrowan` | `Medicinal` | **Wood/Yield:** woodcraft<br>**Edible:** rowan starberry | Tough cherry-red wood carved into survey instrument tripods and tool hafts; tart scarlet berries cooked into antiscorbutic jelly. |
| **Krummholz Prostrate Juniper (Juniperus prostrata)** | `summitdwarfjuniper` | `Fuel` `Medicinal` | **Wood/Yield:** fuel, resin<br>**Edible:** mountain juniper cone | Resinous twisted krummholz burned sparingly as aromatic smudge-fuel and distilled into warming joint liniment. |
| **Moat Lichen-Paper Birch (Betula papyrifera var. riana)** | `moatpaperbirch` | `Medicinal` | **Wood/Yield:** timber, bark<br>**Edible:** birch sap | Waterproof lichen-silvered bark peeled in scroll sheets and tar-distilled for leather currying; spring sap fermented into Upper Ria tonic. |
| **Pleated Carnelian Lattice-Fan (Erythraveila fenestrata)** | `erythra_veil` | `Reagent` | **Wood/Yield:** none | Fenestrated carnelian Erythrophyll lattice ground into lightfast vermilion-crimson mineral lake pigment and optical filter plates. |
| **Pneumatophore Ruby Tether-Vine (Pneumatocystis rubra)** | `bladder_tether` | `Reagent` | **Wood/Yield:** cordage | Sinewy rust-black chitinous tether tendons cured into high-tensile hoist cordage; ruby bladders varnished for survey floats. |
| **Reactive Chitin-Web (Myceliophaga sanguinea)** | `blood_strangler` | `Reagent` | **Wood/Yield:** fibre | Calcifying arterial-red mycelial cables boiled with potash by Sap-Breakers for waterproof dielectric coil-varnish and sealant. |
| **Resurrection Mirror-Mat (Selaginella rediviva)** | `gnammamoss` | `Medicinal` | **Wood/Yield:** none | Dried resurrection fronds steeped by Upper Ria travellers as a restorative rehydration and fever tea. |
| **Ring-Moat Amber Pitcher (Sarracenia annularis)** | `moatpitcher` | `Medicinal` | **Wood/Yield:** none | Digestive pitcher nectar fermented into a sharp tonic; ruby hoods yield amber-rose linen dye. |
| **Ring-Moat Twisted Red-Cedar (Juniperus annularis)** | `moatcedar` | `Fuel` `Medicinal` | **Wood/Yield:** timber, resin<br>**Edible:** juniper cone | Rot-proof aromatic collar heartwood used for Upper Ria waystation posts, moth-repellent chests, and smudge-incense. |
| **Sanguine Flute-Colony (Sanguinitubus organum)** | `carnelian_organpipe` | `Reagent` | **Wood/Yield:** none | Calcified crimson silica-chitin flute tubes sawn by Pioneer Sap-Breakers into acid-proof condensers; spore ash used as ceramic flux. |
| **Silver Crown-Chalice (Argyroxiphium tholiformis)** | `crownrosette` | `Medicinal` | **Wood/Yield:** fibre | Silvery leaf-wool spun into warm, mist-repellent cloaks by dome watchers; soothing throat balm. |
| **Singing-Slab Staghorn Clubmoss (Lycopodium lithophonicum)** | `staghornclubmoss` | `Medicinal` `Reagent` | **Wood/Yield:** none | Golden flash-spores dusted across hollow A-tent lithophone slabs by Ria acousticians to trace Chladni resonance nodes, and used as waterproof powder. |
| **Smoky-Kluft Ghost-Pipe (Monotropa pneumatica)** | `cleftghostpipe` | `Medicinal` | **Wood/Yield:** none | Chlorophyll-free porcelain stalks tinctured by Ria physicians as a potent nerve-calming analgesic for quarry and delve injuries. |
| **Weeping Ria-Amber Larch (Larix succinifera)** | `weepingamberlarch` | `Fuel` `Medicinal` `Reagent` | **Wood/Yield:** timber, resin | Exudes golden ria-amber resin prized by the Court of the Amber Seal for seal-lacquer, dielectric coil-varnish, and wound balsam. |

### Biome: `throne`
*Total qualifying species: **24** (Medicinal: 18, Reagent: 0, Fuel: 6)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Angel trumpet** | `angeltrumpet` | `Medicinal` | **Wood/Yield:** none | Earth's brugmansia gone feral at the forest's edge, tended there by the natives: the leaves and the hanging trumpets are a poison. One of the arrow poisons (NOTES.md). |
| **Ash broom** | `broom` | `Fuel` | **Wood/Yield:** fuel | — |
| **Bone bell** | `bonebell` | `Medicinal` | **Wood/Yield:** none | Grows only in vent steam. The natives cut its flesh for poultices; colonists call it poisonous. |
| **Brimstone candelabra** | `brimstone` | `Medicinal` | **Wood/Yield:** none | Krator's own sulphur life, of the vents' acid marshes: it lives on the vents' gas, oxidising it to the sulphur that crusts it in yellow bands. It stands on stilt roots in the acid shallows and on the sulphur ground, its arms curving up like a candelabrum to fluted orange cups that breathe a little of the gas back out (and glow faintly at night). The natives scrape the crust as a salve for skin rot. |
| **Burnt scrub** | `charscrub` | `Fuel` | **Wood/Yield:** fuel | The understorey the blast's heat killed where it did not flatten it: black forking skeletons with an ash coat, a few scorched leaves still hanging. |
| **Coconut palm** | `coconut` | `Medicinal` | **Wood/Yield:** poles, thatch, coir (the husk's fibre)<br>**Edible:** coconut (water and meat), palm heart | Earth's coconut, on every shore of the Ring Sea. The nuts float: the isle's palms came on the current. |
| **Elfin tree** | `elfin` | `Fuel` | **Wood/Yield:** fuel (wet: it smokes)<br>**Edible:** bilberries in its moss | The cloud belt's gnarled dwarf: crooked stems a man's height or two, every limb cushioned in moss and hung with moss curtains, bromeliads in its forks, a flat crown shorn by the wind. |
| **Fire flowers** | `fireflowers` | `Medicinal` | **Wood/Yield:** none | Spikes of pale flowers that come up through the ash a fortnight after a fire. |
| **Gas bladders** | `gasbladder` | `Medicinal` | **Wood/Yield:** none | Krator's own: clusters of translucent yellow bladders on short stalks round the vents, swollen with the gas they live on; they glow faintly at night. Burst one and the stink of rotten eggs carries a hundred metres. The natives use the gas to drive vermin from their stores. |
| **Hyper-mangrove** | `mangrove` | `Medicinal` | **Wood/Yield:** timber (dense, rot-proof: piles and hulls)<br>**Edible:** propagules (boiled) | A hypertree's mangrove: stands in the warm lagoon on arching prop roots taller than a man, drops roots from its limbs, a broad flat crown of glossy leaves. The bark tans hides and stops bleeding. |
| **Lehua** | `lehua` | `Medicinal` | **Wood/Yield:** timber (hard)<br>**Edible:** nectar | Earth's pioneer of new lava (the ohia lehua's descendant): the first tree on a young flow, red with pompom flowers. |
| **Medusa cap** | `medusa` | `Medicinal` | **Wood/Yield:** none | The tendrils sting like nettles; the natives dry them for a fever remedy. |
| **Pyre thistle** | `pyre` | `Medicinal` | **Wood/Yield:** none | The lure's sap is an anaesthetic the ash nomads trade; too much stops the heart. |
| **Ranj tree** | `spice` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** bark (chewed: a stimulant) | RANJ, THE SPICE (NOTES.md): symbiotic with a fungus that thrives only in limited and enigmatic conditions; where the fungus has got into a wound the tree bleeds a red resin that seals and regrows it. In people it closes wounds and knits bone in days; too much and the body heals too much. The Throne's vent country is its surest ground; the Spice Coast farther away is another. |
| **Ruff tree** | `ruff` | `Fuel` | **Wood/Yield:** fuel<br>**Edible:** roasted seed | Its collars of spiked fronds burst in the heat of a flow and throw their seed over the fresh lava. |
| **Snare flowers** | `snare` | `Medicinal` | **Wood/Yield:** none | Carnivorous: they close on the insects the plume drives down. Their sap is part of the arrow poison (NOTES.md). |
| **Snare plants** | `snareplant` | `Medicinal` | **Wood/Yield:** none | Pitchers, sticky discs and toothed traps: the plume drives the insects down to them. Part of the arrow poison (NOTES.md). |
| **Snare raft** | `snareraft` | `Medicinal` | **Wood/Yield:** none | Carnivorous: the runners' discs hold what lands on the water. Part of the arrow poison (NOTES.md). |
| **Spider lily** | `spiderlily` | `Medicinal` | **Wood/Yield:** none | Red lilies along the trails and round the stumps of the cleared forest. The bulb is poison. |
| **Star aloe** | `staraloe` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** nectar | The leaf gel dresses burns. |
| **Sulphur rosette** | `sulphurrosette` | `Medicinal` | **Wood/Yield:** none | Grows in acid water. A source of the arrow poison (NOTES.md). |
| **Trumpet tree** | `trumpet` | `Fuel` | **Wood/Yield:** fuel<br>**Edible:** funnel water | The funnels hold rain; the plume's drizzle makes it sour. |
| **Veil tree** | `veil` | `Medicinal` | **Wood/Yield:** none | Krator's own, in the cloud: a pale slender tree whose arching limbs hang veils of fine pink filaments that comb the water out of the passing cloud and drip it to its roots. The veils glow faintly at night. Its sap stops nosebleeds (the natives say). |
| **Withered ash shrub** | `ashshrub` | `Fuel` | **Wood/Yield:** fuel | Earth's shrubs where the plume's acid reaches: alive, but barely. |

### Biome: `tiers`
*Total qualifying species: **17** (Medicinal: 13, Reagent: 2, Fuel: 9)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Bedding-line houseleek** | `beddinghouseleek` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** leaf (sour thirst-quencher on climbs) | Tight bronze-and-sage succulent rosettes that bud concentric stepped rings of daughter offsets along horizontal rock cracks from the Black Step to the Grey Steps. Crushed juice cools sun-scald. 0.1-0.25 m. |
| **Ledge heath** | `ledgeheath` | `Medicinal` | **Wood/Yield:** none | A low shrub that grows only along the risers' ledges, so each riser is striped with level lines of green. A yellow dye (proposed). 0.5-1.5 m. |
| **Pagoda bract-rhubarb** | `pagodarhubarb` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** stalk (tart crimson petiole, stewed or dried) | A thermal pagoda of the Grey Steps' cold treads: five to eight overlapping cream-and-rose bract hoods stacked over a ring of broad basal leaves to warm the flowers inside against night frost. Tart stalks prevent scurvy; yellow root dyes wool. 0.7-1.5 m. |
| **Pagoda cornel** | `pagodacornel` | `Fuel` `Medicinal` | **Wood/Yield:** turnery, loom shuttles, tool hafts; fuel<br>**Edible:** drupe (tart red berry, simmered into syrup) | A slender plum-barked wedding-cake tree of seep margins and moist woodland edges: four to six horizontal branch tables lit above by flat ivory flower-bracts. Hard close-grained wood; astringent bark tea. 6-12 m. |
| **Rimstone butterwort** | `tufarosette` | `Medicinal` `Reagent` | **Wood/Yield:** none | A sticky chartreuse rosette of the step-moss tufa dams, stacked three crowns high in lime-rimmed cups that trap midges and curdle warm milk into junket. Wound-salve and rennet reagent. 0.12-0.3 m. |
| **Riser tier-iris** | `saffroniris` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** stigma (golden saffron spice) | An equitant sword-leaved iris of sunny riser benches whose scape opens three stepped whorls of royal-violet and saffron-gold falls. Dried rhizome yields violet-scented orris fixative; stigmas dye festival rice. 0.35-0.75 m. |
| **Shelf oak** | `shelfoak` | `Fuel` | **Wood/Yield:** timber (straight grey boles); fuel<br>**Edible:** nut (an acorn-like mast, leached and ground) | The lake tread's woodland tree: a straight grey bole with four to seven flat tiers of branches, each a level plate of small leathery leaves, sky between them. 12-20 m. |
| **Spiny tier-milkvetch** | `stepastragalus` | `Fuel` `Medicinal` | **Wood/Yield:** fuel (resinous spiny crown burns hot in wind) | A thorny dome of the Great Tread and dry shoulders built of three to four flat spiny tables. Slit stems weep ribbons of white tragacanth gum used to stiffen felt, bind pigments and glaze leather; winter browse. 0.3-0.75 m. |
| **Spray-step fern** | `miststepfern` | `Fuel` `Medicinal` | **Wood/Yield:** thatch bedding<br>**Edible:** fiddlehead (steamed spring crosiers) | A shuttlecock fern of waterfall spray and spring-heads that keeps last season's russet frond ring beneath two stepped green crowns. Cooling burn poultice. 0.5-1.4 m. |
| **Stack cushion** | `stackcushion` | `Fuel` | **Wood/Yield:** fuel (dried) | A cushion that grows in terraced mounds, a step a decade. Winter fodder. 0.2-1 m (station 4). |
| **Step moss** | `stepmoss` | `Reagent` | **Wood/Yield:** none | Lays down lime as it grows, building rimstone dams and little pools down every wet line: the Tiers in miniature. Lime (a reagent, proposed). |
| **Step-bark juniper** | `stepjuniper` | `Fuel` `Medicinal` | **Wood/Yield:** rot-proof posts, bow-staves, aromatic chests; fuel<br>**Edible:** cone-berry (resinous blue spice for game) | A wind-planed juniper of riser rims and canyon shoulders whose branches flatten into three to six cloud-pruned green tables up a twisted red-bronze bole. Pitch tar and incense. 4-9 m. |
| **Terrace sumac** | `terracesumac` | `Fuel` `Medicinal` | **Wood/Yield:** fuel; yellow heartwood dye<br>**Edible:** berry (sour crimson spice, ground over flatbread) | A flat-topped shrub of talus aprons and gully toes that spreads in three to five horizontal tables of pinnate leaves, lit in late summer by upright cones of sour crimson berries. Tannin-rich galls and bark for currying leather. 1.2-2.8 m. |
| **Terracette whorl-bistort** | `treadbistort` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** seed (nutty three-sided achene, parched), rhizome (soaked and roasted) | A hardy knotweed of the Great Tread's hollows and terracette toes whose jointed red stems wear three to five spaced cuffs of pale pink bloom. Starchy twisted rootstock and parched seed feed summer camps; tannin astringent. 0.2-0.5 m. |
| **Tier sage** | `tiersage` | `Medicinal` | **Wood/Yield:** none | A felted grey sage whose flowers ring the stem in whorls, one above another, five or six to a stem: the dry slopes' summer yellow, a lilac on the canyon's benches. Medicinal (a tea); bees. 0.4-1 m. |
| **Wheel-umbel** | `whorlferula` | `Fuel` `Medicinal` | **Wood/Yield:** dry pith stalks (tinder-boxes, splints)<br>**Edible:** young shoot (charred), seed (bitter-fennel spice) | A stout hollow stalk of the lake meadows ringed at three to five nodes by flat wheel-spoked plates of sulphur-yellow umbels. Yields pungent gum-resin and spice seed; dry pith holds an ember all day. 1.0-2.0 m. |
| **Whorl pine** | `whorlpine` | `Fuel` | **Wood/Yield:** timber, resin<br>**Edible:** pine nut | A conifer with widely spaced level whorls and bare trunk between: the tiers' silhouette on the skyline. 10-25 m (station 2). |

### Biome: `twins`
*Total qualifying species: **3** (Medicinal: 0, Reagent: 0, Fuel: 3)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Cinder-cushion** | `cinder-cushion` | `Fuel` | **Wood/Yield:** dead woody taproot core dried as slow tinder<br>**Edible:** none: resinous, gritty cushion | packs tight windproof domes in warm scoria fissures; dry dead domes burn like peat |
| **Dwarf agate-pine (krummholz)** | `dwarf-agate-pine` | `Fuel` | **Wood/Yield:** dense silica-banded krummholz heartwood, prized for knife hafts and tally-sticks; Guild taboo forbids felling for fuel<br>**Edible:** roasted seeds from small serotinous cones in lean crossings | creeping wind-sheared cousin of Xanadu's agate trees on warm fault benches |
| **Pyroduct bladder-wort** | `pyroduct-bladder` | `Fuel` | **Wood/Yield:** dried parchment bladders oiled for windproof tinder pouches<br>**Edible:** mucilaginous inner gel sucked raw against high-altitude dry-throat | inflated double-walled sacs buffer sudden katabatic downdrafts at tube mouths |

### Biome: `veiledmountains`
*Total qualifying species: **17** (Medicinal: 14, Reagent: 2, Fuel: 8)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Avalanche Slide-Alder (Alnus viridis ssp. sinuata)** | `slidealder` | `Fuel` `Medicinal` | **Wood/Yield:** fuel | Sweet smokehouse salmon-curing wood, orange-red inner-bark dye, and astringent bark wash. |
| **Bolster Maple (Acer bryophorum)** | `clubmaple` | `Fuel` | **Wood/Yield:** carving, fuel<br>**Edible:** early-spring sap | Tough carved war-visor, paddle & bowl wood; sweet boiled early-spring maple sap. |
| **Boulder Cushion-Moss (Leucobryum pulvillus)** | `pillowmoss` | `Medicinal` | **Wood/Yield:** none | Thick peat-turf chinking for Jomon pit-roofs and antiseptic sphagnum surgical dressing. |
| **Crimson Crown-Chalice (Vrieseomorpha purpurea)** | `crimsonchalice` | `Medicinal` `Reagent` | **Wood/Yield:** none | Prized Timpar-Kuran crimson-magenta structural dye, antiseptic tank-gel, and clean aerial rainwater high above valley mud. |
| **Emerald Cistern-Strap (Guzmania velata)** | `tankstrap` | `Medicinal` | **Wood/Yield:** cordage | Tough leaf-base fibre cordage and cooling febrifuge leaf-sap. |
| **Giant Veil Tree-Fern (Cyathea titanica)** | `veilfern` | `Fuel` `Medicinal` | **Wood/Yield:** fencing, fuel<br>**Edible:** steamed pith starch, fiddlehead croziers | Steamed trunk pith starch & young croziers, rot-resistant trunk-core fencing & ember-punk, soothing burn-poultice. |
| **Gorge Shelf-Elm (Ulmus cataractae)** | `umbrellaelm` | `Medicinal` | **Wood/Yield:** cordage, timber | Woven inner-bark attus cloth staple shared by Timpar-Kuran & Hayrant; mucilaginous wound-poultice. |
| **Hoh Sword-Fern & Oxalis Sward (Polystichum munitum)** | `swordfern` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** roasted fern rhizomes, sour oxalis greens | Roasted fern rhizomes, sour oxalis greens, and cooling spore rub for nettle stings. |
| **Megabreccia Krummholz Pine (Pinus pumila)** | `krumm` | `Fuel` `Medicinal` | **Wood/Yield:** fuel | High Veilpass bivouac resin firewood and scurvy-preventing pine-needle infusion. |
| **Mire Spore-Column (Lycopodiella colossea)** | `sporespike` | `Reagent` | **Wood/Yield:** none | Water-repellent golden flash-spore dust cast onto irori hearth coals by Timpar-Kuran shamans for raid-signals; silica stems scour wood. |
| **Nurse-Stilt Spruce (Picea sitchensis var. velata)** | `sitkaspruce` | `Fuel` `Medicinal` | **Wood/Yield:** timber, resin | Resonant mast/beam wood, spruce-root lashing for kerfed chests & canoes, vitamin-rich tip tea & pitch torch resin. |
| **Opalescent Mist-Gill (Pleurotus nebulae)** | `veilcomb` | `Fuel` `Medicinal` | **Wood/Yield:** fuel | Dried spore-sponge tinder and numbing wound-pack gathered along cataract spray walls. |
| **Pendulous Veil-Moss (Selaginella pendula)** | `clubdrape` | `Medicinal` | **Wood/Yield:** none | Antiseptic Selaginella & Usnea wound-packing moss, dry bedding, and Timpar-Kuran slat-armour padding. |
| **Spined Gorge-Palm (Oplopanax horridus)** | `devilsclub` | `Medicinal` | **Wood/Yield:** none | Sacred Timpar-Kuran shamanic protection ward, rheumatism root-bark tonic, and charcoal face-paint. |
| **Subalpine Fur-Larch (Larix velata)** | `furlarch` | `Fuel` `Medicinal` | **Wood/Yield:** fuel, timber | High-camp resinous firewood, red-brown bark tannin, and antiscorbutic needle tea. |
| **Veil Red-Cypress (Thuja velata)** | `veilcedar` | `Medicinal` | **Wood/Yield:** timber, fibre | Primary Timpar-Kuran split-plank & totem timber, rot-proof roof shakes, inner-bark attus fibre & antiseptic steam-tea. |
| **Writhing Cloud-Oak (Quercus nubigena)** | `cloudoak` | `Fuel` | **Wood/Yield:** charcoal, fuel<br>**Edible:** leached acorn meal | Dense smokeless irori hearth charcoal, leached acorn meal, and dark tannin bark dye. |

### Biome: `wouterwall`
*Total qualifying species: **9** (Medicinal: 9, Reagent: 0, Fuel: 1)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Frost-bench gentian** | `benchgentian` | `Medicinal` | **Wood/Yield:** none | Deep azure trumpets opening in high steppe meadows; bitter tonic root. |
| **Hayrant ridge-thyme** | `hayrantthyme` | `Medicinal` | **Wood/Yield:** seasoning<br>**Edible:** leaves | Purple-flowered culinary thyme carpeting sunny dry bench slopes. |
| **Prostrate edge-juniper** | `rimjuniper` | `Medicinal` | **Wood/Yield:** incense; kindling<br>**Edible:** berries | Dark resinous mat-juniper hugging the 5 km outer wall edge. |
| **Silver yuan-wormwood** | `tablewormwood` | `Medicinal` | **Wood/Yield:** smudge; kindling | Bitter silvery steppe sub-shrub burned by Hayrant herders as insect smudge. |
| **Slump-hollow dwarf willow** | `slumpwillow` | `Medicinal` | **Wood/Yield:** kindling; wicker | Gnarled ankle-high willow catching snowmelt in loess slump bowls. |
| **Spiny cushion-tragacanth** | `coldastragalus` | `Fuel` `Medicinal` | **Wood/Yield:** gum (tragacanth); fuel | Dome-shaped spiny gum-yielding shrub of the dry steppe. |
| **Steppe dust-puffball** | `loesspuffball` | `Medicinal` | **Wood/Yield:** styptic spores<br>**Edible:** young fruiting body | Tan papery steppe fungoid fruiting after autumn rains on the yuan. |
| **Yellow loess-poppy** | `siltpoppy` | `Medicinal` | **Wood/Yield:** none | Papery saffron-yellow pioneer poppy blooming on fresh slump scars. |
| **Yuan silver-sage** | `loesssage` | `Medicinal` | **Wood/Yield:** kindling | Aromatic grey-white steppe shrub anchoring loess tableland rims; leaves steeped for colds. |

### Biome: `xanadu`
*Total qualifying species: **26** (Medicinal: 23, Reagent: 0, Fuel: 8)*

| Common Name | Key | Utility Roles | Harvest Details | Notes & Applications |
| :--- | :--- | :--- | :--- | :--- |
| **Agate pine** | `agatepine` | `Fuel` `Medicinal` | **Wood/Yield:** timber, resin<br>**Edible:** pine nuts | The banded heartwood is the Vale's finest carving wood; the resin is a salve. |
| **Beard tree** | `beardtree` | `Medicinal` | **Wood/Yield:** none | The beard moss dresses wounds. |
| **Braided-jade flame chrysanthemum-tree** | `chrysanthemum` | `Medicinal` | **Wood/Yield:** cabinetry timber<br>**Edible:** petal tea | Orientalist candelabra tree whose saffron-cinnabar petal whorls are dried for Erewhon court cooling teas. |
| **Cacao** | `cacao` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** pulp, beans (a dark drink) | Pods straight off the trunk; the white pulp is eaten fresh and the beans brewed dark. |
| **Chestnut-leaved oak** | `hyrcanoak` | `Medicinal` | **Wood/Yield:** timber<br>**Edible:** acorns (leached) | Acorns leached and ground for meal; the bark tans hides. |
| **Cloud pine** | `cloudpine` | `Fuel` `Medicinal` | **Wood/Yield:** carving, fuel | The resin is a salve. |
| **Desert rose** | `adenium` | `Medicinal` | **Wood/Yield:** none | The sap is a poison: arrow tips, never food. |
| **Dwarf frost willow** | `dwarfwillow` | `Medicinal` | **Wood/Yield:** none | The bark is chewed for pain, as the frost willow's. |
| **Flame cypress** | `flamecypress` | `Medicinal` | **Wood/Yield:** timber, incense | The wood is burned as incense. |
| **Frost willow** | `frostwillow` | `Medicinal` | **Wood/Yield:** basketry, withies | The bark is a pain tea. |
| **Ginkgo** | `ginkgo` | `Medicinal` | **Wood/Yield:** carving boards<br>**Edible:** seed kernels (roasted, a few) | The fleshy seed coats stink; the kernels are roasted a handful at a time. The leaves make a memory tea. |
| **Hive lily** | `hivelily` | `Medicinal` | **Wood/Yield:** none | The ribbed orange buds are dried and burned against midges. |
| **Ice-lotus alpine frost-cushion** | `xa_frostcushion` | `Fuel` `Medicinal` | **Wood/Yield:** fuel (dried turf) | Subnival star-cupped cushion grazed by golden takin and frost-trunkers. |
| **Iridescent peacock-fern** | `xa_rainbowfern` | `Medicinal` | **Wood/Yield:** none | Selaginella-like metallic blue-emerald-violet understory fern used in fever decoctions. |
| **Lacquer pagoda-bell tree** | `pagodabell` | `Fuel` | **Wood/Yield:** turnery timber, resin<br>**Edible:** nectar bells | Tiered bell-canopy tree frequented by silken cloud-gibbons and imperial peafowl. |
| **Maquis (lavender, broom, cistus, rosemary, thyme)** | `maquis` | `Fuel` `Medicinal` | **Wood/Yield:** fuel<br>**Edible:** herbs (lavender, thyme, rosemary) | Pot herbs, and cistus resin for incense. |
| **Moss** | `moss` | `Medicinal` | **Wood/Yield:** none | — |
| **Petrified-agate cliff wind-bonsai** | `windbonsai` | `Medicinal` | **Wood/Yield:** incense heartwood, carving | Contorted Huangshan-style treeline krummholz on karst crags and White Gills breath-shelves. |
| **Prickly pear** | `opuntia` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** tunas, young pads | Orange-red tunas along the pad edges, peeled; young pads fried. |
| **Ring beech** | `ringbeech` | `Fuel` | **Wood/Yield:** timber, fuel<br>**Edible:** beechnuts | The nuts are roasted; they fall inside the rings. |
| **Shore bottle-caudex saline chalice** | `salinechalice` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** filtered caudex water | Dichotomous halophyte candelabra on Xanadu's arid rain-shadow benches. |
| **Silver scrub** | `silverscrub` | `Fuel` `Medicinal` | **Wood/Yield:** fuel | A bitter wormwood tea. |
| **Strawberry tree** | `arbutus` | `Fuel` | **Wood/Yield:** fuel, turnery<br>**Edible:** berries (jam) | Bumpy berries ripening red through orange; cooked into jam, heady when overripe. |
| **Subnival glasshouse frost-lantern** | `frostlantern` | `Medicinal` | **Wood/Yield:** none<br>**Edible:** tart stem pith | Translucent pagoda-bract alpine giant (Rheum nobile analogue) on Xanadu's ET/EF ranges; root tonic warms frostbite. |
| **Turquoise-cinnabar organ chalice** | `xa_chalicebloom` | `Medicinal` | **Wood/Yield:** none | Fluted psychedelic floor chalice whose dew-cup essence is steeped in court incense. |
| **Whorl olive** | `whorlolive` | `Medicinal` | **Wood/Yield:** carving (the striped wood)<br>**Edible:** olives (cured), oil | Olives banded like the bole, cured in brine or pressed for oil; the leaf tea lowers a fever. |
