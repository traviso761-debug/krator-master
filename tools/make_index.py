#!/usr/bin/env python3
"""Write INDEX.md at the repo root and in every build folder.

A build's INDEX.md lists each src/ fragment with its size and section
headings, so an agent can find the part it needs without opening large
files. The root INDEX.md lists every build.

Usage:  python3 tools/make_index.py biomes/rift          one build's INDEX.md, nothing else
        python3 tools/make_index.py biomes/rift --root   the same, and the root INDEX.md
        python3 tools/make_index.py --all                every INDEX.md (and the root one)
With no argument it prints this and writes nothing (CORE-IMPROVEMENTS.md 5c: it used to rewrite about 80 files, and
sessions committed other builds' tables by accident).
"""
import ast, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
# core modules that are builds of their own (a build.py and src/): indexed and audited like a kit
CORE_BUILDS = ['core/charactermodels']
BIG = 30 * 1024          # CLAUDE.md: never read a fragment this size whole

ABOUT = {
    'biomes/catch': "**Superseded (2026-12-21) by Greater Xanadu's open world in Godot** (`godot/xanadu_open.gd --drawn`; `openworld/xanadu-sphere/PLAN-SE-EXPANSION.md`): the Catch's nine stations run there in place on the drawn ground (`godot/xanadu/xa_twins_sites.gd`), the Bowl's, the SE outer wall's and the Stalker Gate's seventeen beside them (`godot/xanadu/xa_bowl_se_sites.gd`). This HTML build is kept and still built (the owner: not deleted; `build.py` and the `test_all` steps unchanged); new work goes to the Godot region.",
    'biomes/greatchasm': "The Great Chasm: the 468 km trench between the Outlands and the Loom-Chasms, up to 12.6 km deep, its floor a furnace at -1,180 m and 1.86 atm. Five stations on scale model 5.1, each the model's own surface with its landforms and the model to 120 km as its far field: the Sill and the trade post (the Yuni half and the Coyote half as pending records), the Long Bench (the bench road among the dike fins), the Deep (salt hollows, gas, heat shimmer), the Headwall (the chaos's box channels), the East Rim (the 6.85 km horn). No species of its own: the Outlands' ground cover as named stand-ins, the eastern abyss's and the eastern badlands' trees read in place.",
    'biomes/loom-chasms': "The Loom-Chasms: a rift basin of basalt mesas split by a net of chasms a kilometre deep, Lake Nim's playa on the floor, Mount Caelum's shield in the middle, and the region's invention, the living cables (the cable spinner) across the slots. Built so far: station 3, the Loom (a slot on a Shuttle Mesa's rim, its canopy of grown cables in tiers and pioneer shoots on their bladders, KSPAN, anchors by rays at the drawn walls) and station 1, the Weavers' Cradle (Aina Bruk's spring, a Yuni farming village on core/hamlet, terraced fields of kits/crops' crops, a contour canal), station 2, the Weave-Step (basalt benches, box canyons, a Yuni waystation), station 4, Mount Caelum (the summit caldera's fumaroles, the parent colony across the rifts) and station 5, the White Loom (Lake Nim's playa, brine pools, halite sifters), on the Great Chasm's host and ground cover read in place; the cable-stryder and halite sifter in kits/fauna.",
    'biomes/riftrim': "The rift rim: the high country round the Rift, three biomes on one kit (RRIM.biome n | s | w): the glass rim (N: frost frills and bell firs over algal lakes, glass canes in the shallows), the black rim (S: sun rosettes, sailwort, cushion anemones, lantern lobelias, iris lichen, a frozen lake), the veiled rim (W: mist frills, veil thread and mist cups in the cloud belt, Dalab's planted lowland stands); the staircase of lakes from the great lake at 297 m to the tarns. Six stations on scale model 5.1 (Ledge and the great lake, the north rim's lakes, the cold lake, the gorge, the crossing, the black barrens); the Rift's, the SW lowlands' and the S highlands' species read in place.",
    'biomes/throne': "The Throne: the central volcano. Station 1, the plume's edge on the south-east shoulder: a rift of cones, an acid lake, lava flows of every age (the kit's flow model), the shoulder's familiar trees giving way under the plume to Krator's own glowing life.",
    'settlements/voth': "Voth: a Venice/Vivec-like Dunmer city on an enclosed brackish bay: the city plan on core/city with its citizen simulation (dist/voth-city.html) and the site editor (dist/voth-site.html). src/ is Voth's source library, the first Voth's fragments (its page is retired: archive/voth-first), which build.py runs whole or lifts by name; catalog/ is Voth's building catalog.",
    'settlements/yuni': 'Yuni: the city, plus its building-kit and plant sheets (its furniture is in kits/catalog).',
    'settlements/dalab': 'Dalab: the mound settlement of the southwestern lowlands, and its building set.',
    'settlements/highlands': 'Highlands: Republican, Rustic and Tribal building kits for the temperate highlands of the Inner Wall, and the town of Roketstad.',
    'settlements/iziz': 'Iziz: the city rebuilt on the Iziz Vernacular style and the Ancients kit.',
    'settlements/reedlake': 'Reed Lake: a floating reed-lake village and its kit.',
    'settlements/screamers': 'Hexahedron: the Screamers\' tribal village in and under a ruined arcology, forked from the Ancients kit.',
    'settlements/locus': 'Locus: a fork of the Yuni engine in the eastern abyss, with its own kit sheet and plant catalogue.',
    'settlements/dhelv': "Dhelv: the Zeijani's capital, carved into an old spur on the Throne's flank: the hall under its dome, the light wells' grassy floors, the braid of ways, the catacombs and the cistern, the outpost at the west foot; 650 ramblers on core/simulation; the Godot case (godot/: dhelv). Finished (kits/zeijani/PLAN.md P0 to P8).",
    'kits/zeijani': "The Zeijani building kit (finished, P0 to P8): carved and built dwellings, galleries, estates, shops, the temple, council, kiva, cistern, portal, works and the outpost, each carved by the cavern module (core/terrain/39-core-cavern.js) from the void plans in kits/interiors/sets/zeijani.js.",
    'settlements/verge': 'Verge: twin cities at the top and foot of an 860 m descent into the eastern abyss (Iziz Vernacular above, Yuni and Eastern Abyssal below), joined by a switchback trail; caravans, porters and nomads on a timetable; a Godot twin of its life layer.',
    'settlements/girder': 'Girder: an outlying Beast Rider village in the central-crater hyperjungle.',
    'settlements/longsong': "Longsong: the History Monks' monastery in the Oidong Valley, built in situ on the scale model (px 954,1296: the region cut in region/, the open world's fields read in place) on its own granite rock over the Longsong stream (PLAN.md): the plan as data (src/40-ls-plan.js: the rock, the ward, 30 buildings, the Vault, the sealed things, 162 people and their schedules), the Order's architecture in stone, lime and fired brick (Tibetan massing in the chapterhouses' neo-African forms: brick drums under terracotta cones, parabolic arcades, glyph panels, the mosaic course, the Archive's wavy roofs and louvre tower; no earth), the farms and gardens on the Crops kit (src/40b-ls-farms.js), the SCP-like register's dress, the forbidden depths with the Procrastinator, the Oidong kit read in place, the far land to 60 km. Verified: build.py, verify.py --assert. Read README.md",
    'settlements/pinnacle-rock': "Pinnacle Rock: the Beast Riders' roost town on a red sandstone mesa at the hyperjungle's north-eastern edge (PLAN.md). So far the rock and the site (P0-P1): the mesa, its ten fins, the Garden and spurs as KSTACKS records from the settled plan (src/40-pr-layout.js), the necanyons and hyperjungle kits read in place, the floor and the far land to 60 km from the scale model (region/: its cut; the open world's fields read in place); and the roosts (P2): deck rings fitted to the stacks, Girder's stalls and perches, climbs, rope bridges, the two lifts and the Stair as records (src/43-pr-roosts.js, PRR) drawn in the Beast Riders kit's maps, and Girder's flyers read in place on them (flyers/); and the town on the top (P3a): one core/city instance (src/54-pr-town.js, PRT) laid from the settled zones, about 600 of the Beast Riders kit's buildings and its ports, instanced; and the farms (P3b): six terraces of field cells inside the palisade (src/55-pr-farms.js, PRF), twelve farmhouses, the gates; and the bands' grounds (P3c): BR_CAMP's eighteen grounds on the top and the floor, hedged, with their tracks (src/56-pr-camps.js, PRC); and the Deep Root cavern (P3d) on core/terrain's KCAVERN: the court, the passage of the tribes, the hall, the light well, the kit's rock-cut dressing (src/57-pr-cavern.js, PRD); and the Garden (P3e): its stair and ramp and the stair up the Heart, its great-houses round the Heart (src/58-pr-garden.js, PRG); and the night (necanyons' 89n-host-night.js read in place, the fires and lamps on core/atmos: src/89y-host-night.js). Verified: build.py, verify.py --assert. Read README.md",
    'settlements/noahs-regret': "Noah's Regret: an Ancient floating harbour city of the Ring Sea, aground on the south shore, Bloody Ruephus's pirate base: a catamaran of two hulls joined at the bow, the harbour open astern (holds half full of the sea, four decks, rounded terraced sterns, scalloped balconies), the grand atrium, the bridge, the grand dining room, twin silent engine rooms, two crew messes, the greenhouse, fifteen ship's rooms, the bridge house with the bridge on top, a forecourt plaza over the forward third of the harbour with terraces and a grand stair, nine Ancient buildings (barracks, a mess hall, the HQ under his flag on the plaza), the liner mole and finger piers, every room furnished from the catalog through the interiors kit, a deck cut to see inside; no life layer yet.",
    'settlements/mavs-refuge': "Mav's Refuge: a refuge in the hypertropic jungle on the lee shore of the Ring Sea.",
    'kits/port': 'The Ancient Port kit: modular Ancient port segments and vessels tiling along a coast, a sibling of kits/ancients built the same way. It will build Hook (the ancient port city recently retaken from Voth, LORE.md) and may serve other coasts after. Read CONTRACT.md, then API.md.',
    'settlements/hook': "Hook: the Ancient port city of the Ring Sea's south-western shore, the Izani Empire's premier port, retaken from Voth a few months before game start (LORE.md 6.2; PLAN.md). Built on the Ancient Port kit (kits/port), read in place: P0 is the waterfront, every Port segment and vessel placed at least once in one coastal run with the Customs' and the Sun Canton's land blocks behind and the hooked L of sea platforms off the great pier.",
    'settlements/ys': 'Ys: the half-drowned Hykkousoi capital on the ruins of an Ancient city at the head of the north-west bay of the Ring Sea (phase 2: the Hykkousoi kit, 89 pieces on the kit sheet; phase 3 prep: the layout, shore and nav).',
    'settlements/xanadu': 'Xanadu: the building kit of the southern Sultanate (Tibetan massing, Indian, Turkish and Persian detail) and the city of Erewhon.',
    'settlements/mungo': "Mungo: a trade village at a river mouth on a salt lake in the Eastern Abyss: a floating reed village (the Reed Lake kit, run inside the page; Reed's Local), one pontoon to an Eastern Abyssal town, the Geomancers' chapterhouse among Yuni houses with their dune buggies. Shares the Locus engine and kits by name (build.py); the first world on core/simulation (SIM) and core/clock: a scheduled life layer whose data is world/*.json.",
    'settlements/shade': "Shade: the Eastern Nomads' sunken basin in the eastern high desert (falls, pool, carved face, switchback, slot canyon) on the sedesert biome kit: rock-cut and pueblo buildings, cliff dwellings round the rim, alcoves and an undercut behind the falls, the life layer's data and walkable grid.",
    'kits/metropolis': 'The metropolis test bed: sixteen Ancient towers designed for the range tiers (hero, KSHELL baked shell, impostor, district); two built, with audited interiors. Read PLAN.md.',
    'kits/arcoforte': "Arcoforte: a 1:1 procedural sea-cliff arcology inspired by Paolo Soleri's Arcoforte (300 m peak height, 576 m span, 576,644 m2 gross floor, ~19,291 peak / ~6,945 refurbished centerpiece capacity; PLAN.md): synthesizes all three Soleri cross-section/plan/elevation plates into one complex (multilevel boat-lift harbour platform, NW marina & cliff ramp, sub-cliff fishing works & sealed automated industry vaults, 7 H-plan sea-cliff skyscrapers & 300 m Sky-Crown with cantilevered heliport, fluted Domed Rotunda, 9 battered neocliff dwelling bastions, vaulted City Center with 13 oculus skylights & 6 mushroom-pier belvederes, sheltered Central Park & waterways, Southern Linear City); 12 cutaway interior zones across living, work, and recreation (8,002 furnished catalog pieces, 6 live culture sockets, ARCOFORTE.HULL concrete-face curves, opts.noTerrain PRNG isolation). Verified: build.py, tests/test-arcoforte.js, verify.py --assert. Read README.md, API.md",
    'kits/star-arcology': "Star Arcology: an Ancient arcology of terraced, layered star-plan halls in a twelve-point star fort (PLAN.md): the Grand Star (five tiers of folded faceted roofs on paved terraces, 200 m to its spire), three chevron spines of five overlapping stars, four satellite stars, sixteen garden kiosks, the Star Gate (a notched pointed gable in gold and cyan) with its wing stars, the processional's reflecting pools on core/water, diamond parterres kept clear on core/space; the plan, decks and audit as [G data] records (127 decks, about 970 households). Unplaced: placeholder biome and sky. Verified: build.py, tests/test-star-arcology.js, verify.py --assert. Read README.md, PLAN.md",
    'kits/forbidden-city': "The Forbidden City of Fulcrum (PLAN.md: a scope with a first drawn pass): the Heirs' walled court city at the foot of the Sanctum, a fork of the Star Arcology read in place. A hexagram on the Sanctum's own axes: six great hexagonal courts on the gate axes (Petitions, the Brush, Wardens for the State; the Household, Ancestors, the Call for the Heirs), twelve bureau yards under the Six Ministries, six Heirs' islands in the Mirror Moat; 51 six-pointed star halls in five strata of a thousand years, the style midway between the Star Arcology and the Sanctum. Plan, audit and sizing are `[G data]`; two plan sheets (`floors/`), `AREAS.md`. Verified: `build.py`, `tests/test-forbidden-city.js`, `verify.py --assert`.",
    'kits/cascade': "Cascade: the Iron Republic's hydropowered industrial-agricultural arcology at 568,841 on the Cascade River (Kaskejt Rivr), inspired by Paolo Soleri's Arcvillage I (220 m height, 372 x 372 m / 12.04 ha octagonal massing, ~8,259 refurbished capacity; PLAN.md): engineered around a failed Ancient Prime Toroidal Dynamo (iron-shored ruptured ceramic-and-bronze stator ring, unbolted stator arc on timber cribbing, blank-flanged inner stubs, 6 collar-strapped Ancient harmonic monoliths, and surviving Ancient consoles), with an arched 32 m Southern Elevated Headrace Aqueduct & headgate tower, 3 roaring 32.6 m central waterfall cataracts (WATER.fall + WATER.drawFall), 4 spinning overshot hydro-wheels, 4 bevel-gear drive-shaft towers, 5 overhead belt line-shafts routed clear of the Ancient core, twin riveted penstocks, 4 scroll-case hydro-dynamos spliced into the 4 severed Ancient column-tower power trunks, 2 reciprocating cam trip-hammers, 2 blast cupola furnaces, tailrace sluice locks, 4 moored cargo barges, and irrigated Twin Circular Gardens (CROPS.forBiome('nhighlands')); 14 planned interior decks across work, civic, living, and rec (1,090 audited rooms, 10,710 catalog pieces, live hatched cross-sections & cutaways, refurbished / intact / ruined states). Verified: build.py, tests/test-cascade.js, verify.py --assert. Read README.md, API.md",
    'kits/mechs': 'Mechs: animated walking machines any world takes as one bundle (KratorMechs: a skinned rig, leg IK with planted feet, idle, walk and attack clips with fire and impact events, swinging banners and feathers) on the catalog core; seventeen Iziz walkers, from a hound-sized drone to a walking siege tower (the Castra in two variants); a verified kit sheet with a z-fighting audit.',
    'kits/extraplanar': "The Extraplanar kit: the Ancient's Valley's extraplanar entities as one bundle (KratorExtraplanar): four hunters on the Mechs kit's machinery (the Stilter on three stilts, the Haloed with its halo of eyes, the Sun-headed giant, the Crawler on four long limbs; idle, a gait with planted feet, an attack that opens with the shared tell), the phenomena (a void with eyes that drifts, a solid with its own weather that hums, a haloed presence) and the portals (a door, a tear, the drowned-hall kind) as records on core/rand, core/space and core/tags first, drawn after, their weather on core/atmos; the shared far-tier silhouette set the robots' and mutants' far tiers can draw. Verified: build.py, tests/test-extraplanar.js, verify.py --assert. Read README.md, API.md",
    'kits/ancient-transit': "Ancient Transit: the Ancients' transport infrastructure in ruin for the Ancient's Valley and the other Ancient sites: street furniture (twenty-three kinds, each in its ruin states, catalog ASSETs of culture ancient in one bundle), the elevated highway with on and off ramps and an interchange, the grade-level cargo line with level crossings and a derailed freight train, the elevated passenger line with stations, a fallen train and overgrowth, the subway with stations and sinkholes, the war along the roads and its military positions, an earthquake's fault, graded roads and rails; path-following records on KRAND and KSPACE first (KTRANSIT, [G data]), drawn after; a verified demo page on the biome core.",
    'kits/motor-vehicles': 'Motor Vehicles: procedural motor vehicles any world takes as one bundle (KratorVehicles: wheels to spin and steer, switchable lamps, simulation data) on the catalog core; fifteen vehicles in six culture files (the Ancients\' ten for the Ancient\'s Valley\'s streets: pod car, saloon, watch car, van, six-wheeled utility, flatbed hauler with four loads, guideway tram-car, lance tank, helicopter, passenger jet; the Geomancer dune buggy, the Republic salvage crawler, the Izani six-wheeler, the Abyssal caravan truck, the Post-Apoc tracked hab); four ruin states for every vehicle (intact, weathered, burnt, wreck in seven forms: build(key, { state })); a verified kit sheet.',
    'kits/ringsea': 'Boats, Ships, and Vessels Kit: 41 procedural vessels (warships, cargo ships, dynastic palace-barges, pelagic ark-catamarans, baidarka whalers, canoes, outriggers, rafts) of the Ring Sea, river valleys and exterior coasts.',
    'kits/pylon': "Pylon: Iziz's vassal arcology city round the ruined Monolith, its post-Cataclysm buildings imitating the Ancients in white render and Iziz orange; built on the Iziz Vernacular contract (settlements/iziz/build.py --kit), so the Vernacular stands beside it on the sheet (the mixed street). PLAN.md is the design.",
    'kits/qiblai': "Qiblai: the Xanadu Sultanate's holy city of the Decree on the sacred river Alph, a vassal kit of the Xanadu kit: Tibetan cubes with gilt crowns (crisp battered white and red cubes, flat parapet roofs stacked in terraces, black windows in strict grids, gilt crowns and prayer wheels on the holy buildings), the colour showing the ring; houses, trades, guilds, monasteries, the kora, the Temple Mountain, the walls and three furnished interiors; built on Xanadu's page (settlements/xanadu/build.py --kit), so Xanadu houses stand beside it on the sheet (the mixed street). PLAN.md is the design.",
    'kits/talia': "Talia: Iziz's vassal university and caravan city at the foot of the eastern passes, Greek and Byzantine forms with baroque and Indian dress, white with Iziz orange; built on the Iziz Vernacular contract (settlements/iziz/build.py --kit), so the Vernacular stands beside it on the sheet (the mixed street). PLAN.md is the design.",
    'kits/fauna': "The Fauna kit: one kit for every animal (KratorFauna), data first: tags by biome and climate, diet, activity and temperament; traits (edible, milkable, tameable, rideable, draught, eggs), yields and life on every animal; drawn as parts that idle, graze, walk, fly and swim by gait. 51 species gathered from every biome kit and settlement (farm stock, mounts, desert, bay, abyss and hyperjungle fauna, giant flyers and crawlers, Voth's beasts) and drawn for the cultures (the Scyvoi's bison, the Ash Nomads' staghorn beetle and ash runner, the Beast Rider tribes' missing mounts: riding tiger, riding raptor, threehorn, hardshell, jungle mammoth), each listing the builds that draw it; a verified sheet with a check that every Beast Rider tribe has its mount.",
    'kits/scyvoi': "The Scyvoi kit: the salamander riders of the crater drylands, gers and Tibetan tents in polychrome and appliqué. Five small and five large tents (gers, a bell tent, goat-hair tents, a white appliqué tent and a gur, two Tibetan halls, an appliqué tent), the chief's great tent and carved vardo, the shaman's ger, the smithy, hidemaker, supply and cartwright's tents, all furnished from the catalog's Scyvoi culture (core/furnish) with a cut-away; salamanders (riding, war, draught), goats, bison and cattle from kits/fauna with life data and their pens, chariots and carts, tethering; and the Baelu, a fitted-stone fire redoubt. Its engine (the KIT record, materials, tent kit, scene) is vendored by the Desert and Ash Nomads kits; a verified kit sheet.",
    'kits/desert-nomads': "The Desert Nomads kit (catalog culture nomad, the Eastern Nomads): the camel nomads of the eastern high desert and the eastern abyss. Black goat-hair tents, khaimas, square hair-cloth tents, white caidal tents, a Tuareg leather tent, the Saharan pavilion (austere outside: brown or white with simple contrasting bands; Moroccan and Arabian inside, muted), the sheikh's tent and guest pavilion, the seer's tent, the hookah tent, smithy, hidemaker and supply tents; camels (riding, war, pack), horses, riding and pack lizards with tack, a camel cart and litter, goats, sheep, cattle and emus in zaribas and folds; forked from kits/scyvoi; a verified kit sheet.",
    'biomes/dambasins': "The dam basins, an overlay (biomes/dambasins/PLAN.md): the north basin's drained dam-lake beds, on the Ancient Port kit read in place (Hook's pattern) and core/terrain's KBASIN. Station 1 (targets/port): the old port on the 900 m line, ruined, dry, the bathtub ring under it and the fast-drain slope below, its moored hulks grounded, pitched and listed in their berths. Adapted copies of the kit's terrain and camera (the hooks belong upstream). Verified: build.py, verify.py --assert.",
    'biomes/godshearth': "Godshearth, the caldera in the Godthrone's south flank (PLAN.md): no engine of its own; a station is a geyser field on its ground, the geyser kit (src/ and its field stage) and the Hearths read in place. Station 1, the Hot Lake (stations/prismbasin, dist/godshearth.html): the hot lake's sinter shore at 842,1394 (3,642 m, 1.01 atm, the owner's climate), a still WATER.open lake, a geyser field, a vent line on KTHERM with the Hearths' grove along it (HEARTH.layout) and ghost rings round a dead spring. Verified: build.py, verify.py --assert.",
    'biomes/hearths': "The Hearths, a shared kit of life read in place by host kits (src/: the hearth trees, read by biomes/oidong), and its pages while its host (biomes/riftrim) has no build: the Hearth hold at 525,1400, one cave of two storeys on both: the Cave of Crystals (stations/crystals, dist/hearths-crystals.html; PLAN.md section 18), the drained storey, a Naica on core/terrain's KKARST (hypogene), KCAVERN, KSPELEO (selenite beams and the bladed floor, instanced), KTHERM and KGROUND, lethal heat on core/hazard; and the hold's active storey (stations/hold, dist/hearths-hold.html; section 19), warm water over every floor, scalding at the feeders, gypsum chandeliers, the fumarole; the hold's chambers, shelves, fields, galleries and approaches on both storeys massed and empty as plain records (CAVE.HOLD; ?massing=1). Verified: build.py, verify.py --assert.",
    'biomes/scablands': "The scablands, an overlay (biomes/scablands/PLAN.md): the ground the dam break's flood tore down, on the n semiarid kit read in place (its build(overlay=...)) and core/terrain's KSCOUR. Station 1 (dist/coulee.html): a coulee and dry falls on the west breach, its walls stepped by the basalt flows, a plunge-pool lake, potholes holding rain, bars with giant current ripples, streamlined loess islands.",
    'biomes/nsemiarid': "The northern semiarid country, the walking steppe (biomes/nsemiarid/PLAN.md): the north basin round the drained dam lakes, Central Asian in basis (pistachio parkland, crescent saxaul, spring planes, Judas trees and almonds, the feral fruit forest of apple, apricot, pear and walnut, golden poplar on the lake margins, dead on the salt behind) and Krator's own (the dandelion frill, the helicopter trumpet, the drift lantern); everything travels: tumblers and their drifts, crawlers, striders, bead chains, roll-eggs, seeds aloft downwind, and the owner's small and weird in dew gardens. The showcase: an old lake bed with KBASIN's strandlines and bathtub ring down to a salt lake, the steppe, the foothills, the rainy upland. Trees as variants. Verified: build.py, verify.py --assert.",
    'biomes/ringisles': "The Ring Sea isles biome kit (the isle demo, settlements/isle-demo/PLAN.md): one kit whose zones follow the scale model's climate classes (XA, Af, Am rainforest; Aw, XV tall-grass savanna in a burn mosaic; BSh hot steppe; XS salt steppe and pans), with the strand, a mangrove lagoon, a reef flat, tide pools, a geyser field and town gardens of the owner's crops (coconut, mango, banana, coffee, cloves, breadfruit; rice, taro, sweet potato, kava, herbs, greens, sugar cane). Borrows the Throne, swbay, eastabyss, sedesert and geyser kits' species in place; the showcase is one synthetic island. Verified: build.py, verify.py --assert.",
    'kits/yeti': "The Yeti kit (catalog and tags culture khaayken): the Khaayken of the High Country on the north-western Outer Wall, Inuit-derived catenary domes of pycrete or dry slab stone, half-sunk, joined by half-buried tunnels, austere outside and rich inside (PLAN.md; section 4 the heat, air and cold rules). So far Y1 to Y4 (the state, trades, stores, stock and war added): the Scyvoi engine vendored (10-core.js on core/rand); the toolkit (catenary and corbelled shells, spiral courses, ribs, the slump, the cold-trap entry, the wall layers and the frost rule); the mass heater; the pycrete dome, the travel dome and the stone house in three seasons; the family cluster; the tunnels in three sections and a covered-way network on core/city (KCITY.covered); the sheet's ground holed for sunk floors. Verified: build.py, verify.py --assert. Read PLAN.md",
    'kits/eternian': "The Eternian kit (catalog culture eternian): the Eternal State of the north-western lowlands, Gothic remixed with Art Deco, the Soviet monumental and the faceted head (PLAN.md). P0 to P7 done and closed out (2026-11-09): core/engine read in place; every tier of dwelling, the hexagonal houses and the court over water; the State, the wall and the frontier fort, the Clock and the machine layer, the ancestors; the works, every census trade (41 of 44, no gap), the land, hydraulics and harbour, Farside's coast works; the head generator and the closed-eye rule; the library with the owner's sets; the interiors set and the Godot export. The capital's arcology and the Heirs' Sanctum are kits/ancients/targets/sanctum. Verified: build.py, verify.py --assert. Read README.md",
    'biomes/outlandgate': "The Outland Gate (PLAN.md): the deep warm trough through the NE Outer Wall on map 5.1, Hau-Gel braided down it from the N Outlands' lake to Spider Lake between walls of 10-14 km. Station 1, the Narrows and the Gate (dist/outlandgate.html): the floor at 1.4 km, the Tierhounds' long wall, toll fort, water gate and the trickster's shrine as records, ebadlands' cottonwood, oak and maple read in place (BIO.kin), reed beds; the gap's wind (core/atmos's katabatic fx: the Outland Bore down the gap by night, the Silk-Draught up it by day, banners on the towers), the river's drowning, the outburst flood on its cycle and the heat as core/hazard records, the fauna on kits/fauna's FAUNALANDS (the Outlands' hexapods, ostriches, the runner bird on the god's road, the caravans' camels); the walls past the map on the scale model's own heights (tools/far_grid.py). Stations 2-4 on stations/_shared/'s host (build.py --station): the West Bench's warm seeps (spring alcoves, rimstone stairs on WATER.terraces, basalt dike ribs, the caravanserai), the Upper Gate Tarn (flood terraces, the outlet coulee's giant ripples, erratics, the Outlands' young colonies read in place) and the Spider Lake Threshold (Hau-Gel's delta into Spider Lake, warm coves, the orb spiders' silk, a silk landing). Station 5 is the Outlands kit's Nursery Bench. Verified: build.py, verify.py --assert (software GL only: the GPU verify is owed). Read BIOME-API.md",
    'biomes/outlands': "The Outlands (PLAN.md): the walled basin beyond the Outer Wall, its native flora colonial (the Outlands only: a buried mycelium raises three or four forms by role; colonies wall each other off along seams). Seven pages (PLAN.md section 9): station 1, the Fog Wall (dist/outlands.html: the fog belt to the gem shoulder, all nine colony types and three solitary decomposers); and on stations/_shared's host, each on the 5.1 model's ground for its site, 2 the River (mast and river colonies, the Valley tribe's fields, the 705 m lake), 3 the Gem Hills (copper, wadi, steppe; the emerald and turquoise workings, KSTACKS fins), 4 the Plains of Runners (the steppe's mosaic, inselbergs and tors, a salt pan's brine), 5 the Nursery Bench (nursery colonies on desert pavement, the yardangs), 7 Trickster's House (Arcoindian II read in place from kits/ancients, the aware House colony on it), 8 the Mires (string bog, flark pools, palsas on KFROST). The colony pass: src/48-outl-colony.js (OUTLCOL; tests/test-colony.js), the forms by role 60 and 62, every form on BIO.fung. Verified: build.py, verify.py --assert (stations 2-8 in software GL only: the GPU verify is owed). Read BIOME-API.md",
    'biomes/rheolith': "The Rheoliths (PLAN.md): a non-terran mineral-siloxane biosphere (Four-Day panspermia) confined to 180-550 degC dry-acid volcanic throats, leaving eight dead or dormant surface byproducts, fugitive cyclic siloxane and organoselenium vapours that set Ranj fruiting, and reagent choke control ([Gag / Salt / Dross / Reset]). Station 1, the Breached Throat (stations/throat, dist/rheolith.html): a collapsed fumarole skylight in a SE Throne rift graben (1,380 m, 1.18 atm), live chokecoral, wirevein, foamreef and fluxcreeper inside the glowing throat, bismuth hoppers (KGEODE), wild vs sterile Ranj (throne kin read in place). Verified: build.py, tests/test-rheolith.js, verify.py --assert. Read BIOME-API.md",
    'kits/beast-riders': "The Beast Riders kit (catalog culture beast-rider): the riders' buildings as a set of their own, on the catalog's engine: its own mounts' buildings (the raptor stable with its paddock, the great byre for threehorns and hardshells, the rookery tower for the flyers) and Girder's and Mav's Refuge's thirteen (kits/catalog, read in place); the library's detail maps at building scale with its three surfaces (straw, guano, stable yard); the catalog's inspector, hover and polygon tools. Verified: build.py, verify.py --assert. Read README.md",
    'settlements/isle-demo': "The isle demo (roadmap stage 6's example): PLAN.md, the assay and the plan for two Islander towns on the Ring Sea isles; the site planner (dist/isle-site.html, P4): Voth's site editor read in place on the open world's ground, one town at a time in its own frame, saving both towns to site/isle-site.json through serve.py; the city page (dist/isle-city.html, P6): Kautoa and Valapo on core/city from the owner's site file scaled to the town (tools/scale-site.js), on the Islanders kit, the Iziz Vernacular (Izanitown) and the catalog's Beast Rider buildings (Ridertown), with harbours, vessels, the wall and farmland; verify.py --assert and tests/test-isle-city.js",
    'openworld/xanadu-north-shore': "The north shore of Erewhon's lake: the fifth region of sites (settlements/pher/PLAN.md step P2): the lake's north shore from Phēr east to Ḍāiyar, the rim plain and the Qol Siṭrīm's valley up to Thalaba on map 5.1 at 1:1 (500 m cells) on core/world, the Xanadu kit on its overlay, Phēr's headland and point as landform records and its stream; Phēr's six farming villages on core/hamlet's xanadu row (XAK) and the Thalaba road up the Qol valley with its hans and bridges. Read README.md",
    'openworld/xanadu-oidong-highrift': "Xanadu, Oidong and the High Rift: the second region of sites (openworld/PLAN-SITES.md): the Xanadu Sultanate, the Oidong Valley and the High Rift on map 5.1 at 1:1 (1,780 x 582 km at 1 km cells) on core/world, the Xanadu and Oidong kits growing on their overlays, and three sites planned on that ground (core/world KSITES, baked to plan/sites.json): Erehwon's and Qiblai's farming and ranching villages and Longsong's three, on core/hamlet's xanadu row, drawn with the Xanadu building kit (XAK), with their roads; the links between the towns planned as records. Verified: build.py, verify.py --assert. Read README.md",
    'openworld/iziz-cluster': "The Iziz cluster: the third region of sites (openworld/PLAN-SITES.md): Girder, Mav's Refuge and Talia on map 5.1 at 1:1 (each town's square and a 10 km corridor between them, 500 m cells) on core/world, the hyperjungle and the abyssal savannah growing on their overlays, and three sites planned on that ground (core/world KSITES, baked to plan/sites.json): Beast Rider bands camped round Mav's Refuge and Girder (core/camp) with their tracks, Talia's farming villages and ranch on core/hamlet's iziz row drawn with the Iziz Vernacular (IZV), and the roads between the three towns, laid. Verified: build.py, verify.py --assert. Read README.md",
    'openworld/pinnacle': "Pinnacle: the first site cut off the scale model into the open world (openworld/PLAN-SITES.md): a 60 km square round Pinnacle Rock on map 5.1 (moved by the owner 2026-11-10 to the savage hyperjungle's north-east edge) and, since 2026-11-11, 10 km corridors along the roads to its bands' raid and trade partners (Port Goto, Talon, Fort Kreia, Mav's Refuge, Nusidi, Fort Ordo, Coyote Canyon, Shade: the Ancient network's routes or guides), at 1:1 on core/world, the hyperjungle and the NE and E rims' savannah kit growing on it, and the site planned on that ground as records (core/world KSITES, baked to plan/sites.json): the nine Beast Rider bands' camps on the floor round the rock (core/camp) and their tracks to it, and the eight links laid with their caravanserais, rest stops and bridges (the sim's S5 graph, core/world KTRAVEL). The town on the mesa is settlements/pinnacle-rock's own. Verified: build.py, verify.py --assert. Read README.md",
    'openworld/isle-demo': "Isle Demo: the scale model's Ring Sea isles at 1:1 (the isle demo, settlements/isle-demo/PLAN.md, P3): an archipelago of about 9,800 km2 of land in 128 x 250 km, Kautoa and Valapo marked, twelve geyser vents. The world's fragments are in core/world/ (moved from the deprecated openworld/little-demo); this build adds the isles' fields (the climate classes as weights, the coast), its config and its kit registry (empty until the flora step).",
    'kits/resources':"The Resources kit: world content that belongs to no culture. So far the resource nodes the building kits' works draw on: 26 kinds (the metals, coal, sulfur, saltpeter, oil, the evaporites, nickel, marble, and since 2026-11-16 the mined goods of Gemini's trade model: lodestone, peat, quartz sand, rock crystal, alabaster, bitumen, opal, diamond, jade, amber), each in a low, a medium and a high grade, placeable. A mine works the nearest node it can within 400 m (everything but oil); oil takes a derrick (Locus's pumpjack, ind_pumpjack); the grade sets the yield (x0.5, x1, x2); nodes do not run out. The rule (42r-res-ore.js) is plain data for core/simulation. Runs on the Scyvoi engine, read in place; kits/islanders reads its two fragments in place.",
    'kits/islanders': "The Islanders kit (catalog culture islander): the Ring Sea Islanders in two related styles. The WEST builds after the Indonesian rumah (long houses on piles under saddle roofs sagging into horns: gonjong spikes, Batak gables, Toraja prows; black palm thatch, red-black-white painted gables); KAUTOA, the old island kingdom of the EAST, after Sumba (spire towers over golden thatch skirts, woven facades, megalith tombs). Each: three poor (patched with scrap: corrugated iron, tin, tarps, tyres), three middle and three rich houses, a village hall, a ceremonial square, a school, farms, granaries, a turning windmill, a warehouse, a smithy, six shops, a fishing dock, a great dockyard, palisade or wall, gate, watch tower and barracks; Kautoa's palace of seven courts under a 44 m spire; carved posts, buffalo horns and the white island moon shared by both; farm stock from kits/fauna, placeholder crops, the shore and the Ring Sea; forked from the Scyvoi engine; a verified kit sheet.",
    'kits/ash-nomads': "The Ash Nomads kit (catalog culture ashnomad): the beetle riders of the ash plains. Peaked tents of every kind, black to grey under ornate yellow and red Nazca and Dunmer patterns: spire tents, hide domes, ridge and petal bell tents, the star tent, the chieftain's five-spired tent, the assembly and mess hall under its sun disc, the shaman's hut, smithy, chitin worker and supply tents; staghorn beetles (riding, war, pack), pack millipedes, herds of millipedes and six-legged runners in their pens; no wheels; forked from kits/scyvoi; a verified kit sheet.",
    'kits/post-apoc': 'The Post-Apoc set: reclaimed and recycled buildings (containers, silos, tanks, buses, bulkheads, tyre and bottle walls) with sockets for any culture\'s marks.',
    'kits/ancients': 'The Ancients kit: ruined megastructures of the ancient civilisation, 33 structure types, one target per site.',
    'kits/interiors': 'Interiors: ROOM() registration and an engine-neutral furniture placer (ported from Yuni) with a catalog adapter; building planner (storeys, partitions, stairs), walkers and a light budget; the building SETS (Highlands, Post-Apoc, Beast Rider, Locus, Abyss, Reed Lake, Yuni: every building\'s rooms as data, the residence rule checked); a verified demo, a sets sheet, and a walkable mockup of furnished rooms inside the real buildings.',
    'kits/ancients-interiors': 'Ancients interiors: the Ancients\' ship interiors backported from Noah\'s Regret, on kits/interiors: the ship\'s room kinds as programmes (sick bay, chart room, strongroom, armoury, brig, sail loft, laundry), ship\'s rooms and cabins as room shapes, and fourteen hall recipes (crew mess, dining hall, greenhouse, engine room, bridge, officers\' hall, chart deck, chain locker, store hall, drill hall, gallery, stern lounge, plaza, quay) in two dresses (as built, as the pirates hold them), each audited; a verified demo sheet.',
    'kits/tents': "The Tents kit: a generic tent set for camps and caravans of many peoples. 25 culture-neutral defs (tn-<form>-<size>: ridge, bell, yurt, cone, black, marquee, round-ended, wedge, fly, awning, wagon tilt, screen) on core/engine, the Scyvoi tent toolkit read in place; eleven dresses (Scyvoi, desert and ash nomads, Beast Riders, Iziz caravaners, the Republican army, Xanadu silk, Islanders, post-apoc scrap, Eternians, generic); the role (core/camp's) and the dress are placement options; interiors from kits/interiors/sets/tents.js, flap doors on core/door; core/camp's mapping (50-camp-tents.js: tentFor, tentProgram, halt) pitches a Scyvoi band's ring and an Iziz caravan's laager on the sheet. Verified: build.py, verify.py --assert, tests/test-tents.js. Read README.md",
    'kits/warden-cliff': "The Warden cliff-town kit: the Warden Tribe (the Hall of Heroes' offshoot) on the South Rim's risers. Seven pieces on core/engine: the eight-sided ochre-roofed platform (everyday shingles, civic glazed tile; one or two roofs), the rock-cut chaitya portal and its hall, the alcove pueblo (core/pueblo rooms under an overhang), the cliff kiva (the Hall's round_kiva, kits/kimr/src/45-km-kiva.js read in place), the stilt gallery, the suspension bridge, the counterweight hoist. Verified: build.py, verify.py --assert. Read PLAN.md, README.md",
    'kits/construction':"The Construction kit (KCONS): a building site generic to every culture (the cleared plot, the bill's materials piled and shrinking, the scaffold rising with the walls) round a settlement's own kit piece, which core/city's KCITY.constructMesh reveals in build order; the library's maps opt-in (KCONS.libMats). Read in place by the isle demo's lots. A verified sheet: three cultures' houses (Islanders, Iziz Vernacular, Xanadu) at six stages. Verified: build.py, verify.py --assert. Read README.md",
    'kits/catalog': 'The master catalog: asset engine, the parametric furniture kit and 1674 furniture pieces (kits/furniture SPEC shape, palette-keyed, tiered poor/common/court, plus trade and household pieces: forge, anvil, stall, vat, still, bunk, larder ..., and the furniture harvested from the Highlands, Post-Apoc, Beast Rider and Abyss kits) over 25 cultures, one file per culture, with generic goods (containers, food, drink, supplies), biome fruit and a jobs file (work items by trade); a verified contact sheet in five pages (indoor, outdoor, both, rugs, jobs).',
    'core/charactermodels': 'Characters: MakeHuman (MPFB2) bodies with morphing face, build and ancestry; library clothes, hair and beards that follow the morphs; skin and hair tint; peoples (data/peoples.json) that keep a culture\'s strangers in range; two pages: the Cosmetic Lab (one figure, every look; strangers in bulk for NPCs) and the Animation Lab (six bodies, every clip, a review mark per clip); a Godot twin (godot/krator/character/, behind).',
}
# Files that are generated or duplicated elsewhere: never edit or read them whole.
GENERATED = {
    'settlements/yuni/src/61a-ancients-kit.js': 'generated by tools/gen_ancients.py: a patched copy of the Ancients kit',
}
GENERATED.update({'settlements/yuni/src/61a%d-ancients-kit-%s.js' % (i + 1, n):
                  'generated by tools/gen_ancients.py: part %d of the patched Ancients kit (61a)' % (i + 1)
                  for i, n in enumerate(['helpers', 'civic', 'towers', 'towers2', 'houses', 'works', 'factory'])})
RE_SECTION = [re.compile(r'^/\*\s*={3,}\s*(.+?)\s*=*\s*(?:\*/)?\s*$'),
              re.compile(r'^//\s*-{8,}\s*(\S.*?)\s*$')]



def fsize(p):
    """A file's size with CRLF counted as LF, so a Windows checkout (core.autocrlf) indexes the same sizes."""
    with open(p, 'rb') as fh:
        return len(fh.read().replace(b'\r\n', b'\n'))


def sections(path):
    out = []
    with open(path, encoding='utf-8', errors='replace') as fh:
        for n, line in enumerate(fh, 1):
            for rx in RE_SECTION:
                m = rx.match(line)
                if m:
                    t = re.sub(r'\s*={2,}.*$', '', m.group(1)).strip(' *')
                    if t:
                        out.append('%s (%d)' % (t[:48], n))
                    break
    return out


def kb(n):
    return '%d' % round(n / 1024) if n >= 1024 else '<1'


def core_files(build):
    """Files a build pulls from core/materials/ (see srcpath() in its build.py)."""
    bp = os.path.join(ROOT, build, 'build.py')
    text = open(bp, encoding='utf-8').read()
    if 'CORE_FILES' not in text:
        return []
    d = os.path.join(ROOT, 'core', 'materials')
    out = [f for f in os.listdir(d) if f[0].isdigit()]
    m = re.search(r'^CORE_OPT_FILES\s*=\s*(\[[^\]]*\])', text, re.M)   # opt-in files from core/materials/opt/
    if m:
        out += ['opt/' + f for f in ast.literal_eval(m.group(1))]
    return sorted(out, key=lambda f: f.split('/')[-1])


def core_lists(build):
    """The core/biome and core/terrain fragments a build lists (CORE_BIOME, CORE_TERRAIN in its build.py)."""
    import ast, re
    out = []
    for line in open(os.path.join(ROOT, build, 'build.py'), encoding='utf8'):
        m = re.match(r'\s*(CORE_BIOME|CORE_TERRAIN)\s*=\s*(\[.*\])', line)
        if m:
            files = ast.literal_eval(m.group(2))
            if files:
                out.append(('core/biome' if m.group(1) == 'CORE_BIOME' else 'core/terrain', files))
        # the host shell (core/host/host.py): CORE_HOST = khost.SHELL, khost.FULL, khost.SHELL+[...], a comprehension over them,
        # or a literal list: the expression is evaluated against host.py itself, nothing else in scope
        m = re.match(r'\s*CORE_HOST\s*=\s*([^#\n]+)', line)
        if m:
            import importlib.util
            spec = importlib.util.spec_from_file_location('khost', os.path.join(ROOT, 'core', 'host', 'host.py'))
            mod = importlib.util.module_from_spec(spec); spec.loader.exec_module(mod)
            env = {'khost': mod}
            if 'kengine' in m.group(1):   # the building-kit engine's host list (core/engine/engine.py HOST: kits/yeti, kits/scyvoi...)
                spec2 = importlib.util.spec_from_file_location('kengine', os.path.join(ROOT, 'core', 'engine', 'engine.py'))
                env['kengine'] = importlib.util.module_from_spec(spec2); spec2.loader.exec_module(env['kengine'])
            try:
                files = list(eval(m.group(1).strip(), {'__builtins__': {}}, env))
            except Exception:
                continue
            for where in sorted(set(mod.WHERE.get(f, 'host') for f in files)):
                fs = [f for f in files if mod.WHERE.get(f, 'host') == where]
                out.append(('core/' + where, fs))
    return out


def frag_table(build, folder, rel):
    rows = []
    for f in sorted(os.listdir(folder)):
        p = os.path.join(folder, f)
        if not os.path.isfile(p) or not f[0].isdigit():
            continue
        size = fsize(p)
        note = GENERATED.get('%s/%s/%s' % (build, rel, f))
        secs = '; '.join(sections(p)[:10]) if f.endswith('.js') else ''
        flag = ' **big**' if size >= BIG else ''
        rows.append('| `%s` | %s%s | %s |' % (f, kb(size), flag,
                                          ('*%s.* ' % note if note else '') + secs))
    return rows


def outputs(build):
    d = os.path.join(ROOT, build)
    out = [f for f in sorted(os.listdir(d)) if f.endswith('.html') and not f.startswith('.')]
    if os.path.isdir(os.path.join(d, 'dist')):
        out += ['dist/' + f for f in sorted(os.listdir(os.path.join(d, 'dist'))) if f.endswith('.html')]
    return out


def build_index(build, write=True):
    d = os.path.join(ROOT, build)
    src = os.path.join(d, 'src')
    lines = ['# %s: index' % build, '',
             '*Generated by `tools/make_index.py`. Do not edit; rerun it after adding or splitting fragments.*', '']
    if build in ABOUT:
        lines += [ABOUT[build], '']
    docs = [f for f in sorted(os.listdir(d)) if f.endswith('.md') and f != 'INDEX.md']
    if docs:
        lines += ['Docs: ' + ', '.join('`%s`' % f for f in docs), '']
    outs = outputs(build)
    if outs:
        lines += ['Built output (never open it; edit `src/` and rebuild): ' + ', '.join('`%s`' % f for f in outs), '']
    lines += ['Build: `cd %s && python3 build.py`. Fragments are concatenated in filename order.' % build]
    if 'def units(' in open(os.path.join(d, 'build.py'), encoding='utf-8').read():
        lines += ['Files that share a numeric prefix (`78a-`, `78b-`) are one fragment split into parts: '
                  'one `reseed(N)` stream, one unit for the build rules.']
    lines += ['Fragments marked **big** are over 30 KB: find the section below and read only that range.', '']
    cf = core_files(build)
    if cf:
        lines += ['From `core/materials/` (shared; see `core/README.md`): ' + ', '.join('`%s`' % f for f in cf), '']
    for where, files in core_lists(build):
        lines += ['From `%s/` (shared; see `core/README.md`): ' % where + ', '.join('`%s`' % f for f in files), '']
    top = [f for f in sorted(os.listdir(d)) if f.endswith('.js') and not f.startswith('.') and f != 'three.min.js']
    if top:
        lines += ['## Top-level sources', '',
                  'Read by `build.py` in its own order (`SOURCES`), and loaded by path by other builds, so they stay here.', '',
                  '| File | KB | Sections (line) |', '|---|---|---|']
        for f in top:
            p = os.path.join(d, f)
            size = fsize(p)
            lines.append('| `%s` | %s%s | %s |' % (f, kb(size), ' **big**' if size >= BIG else '',
                                                  '; '.join([t for t in sections(p) if not t.startswith('= (')][:10])))
        lines += ['']
    if os.path.isdir(src):
        lines += ['## src/', '', '| Fragment | KB | Sections (line) |', '|---|---|---|']
        lines += frag_table(build, src, 'src')
    tdir = os.path.join(d, 'targets')
    if os.path.isdir(tdir):
        lines += ['', '## targets/', '',
                  'Each target adds its own fragments to `src/` and builds one output.', '',
                  '| Target | Fragments | KB |', '|---|---|---|']
        for t in sorted(os.listdir(tdir)):
            td = os.path.join(tdir, t)
            if os.path.isdir(td):
                fs = [f for f in os.listdir(td) if f[0].isdigit()]
                lines.append('| `%s` | %s | %s |' % (t, ', '.join('`%s`' % f for f in sorted(fs)),
                                                    kb(sum(fsize(os.path.join(td, f)) for f in fs))))
    sdir = os.path.join(d, 'stations')
    if os.path.isdir(sdir):   # a station's fragments (python3 build.py --station <name>; biomes/hearths builds from them alone)
        lines += ['', '## stations/', '',
                  'Each station builds one page (`build.py --station <name>`) from its own fragments, with `src/` or its `base` station.', '',
                  '| Station | Fragments | KB |', '|---|---|---|']
        for t in sorted(os.listdir(sdir)):
            td = os.path.join(sdir, t)
            if os.path.isdir(td):
                fs = [f for f in os.listdir(td) if f[0].isdigit()]
                lines.append('| %s | %s | %s |' % (t, ', '.join('%s' % f for f in sorted(fs)),
                                                    kb(sum(fsize(os.path.join(td, f)) for f in fs))))
    if write:
        with open(os.path.join(d, 'INDEX.md'), 'w', encoding='utf-8', newline='\n') as fh:
            fh.write('\n'.join(lines) + '\n')
    if os.path.isdir(src):
        sizes = [fsize(os.path.join(src, f)) for f in os.listdir(src) if f[0].isdigit()]
    else:   # a build whose page is its stations' alone (no src/): their fragments count
        sizes = [fsize(os.path.join(sdir, t, f)) for t in sorted(os.listdir(sdir)) if os.path.isdir(os.path.join(sdir, t))
                 for f in os.listdir(os.path.join(sdir, t)) if f[0].isdigit()]
    sizes += [fsize(os.path.join(d, f)) for f in top]
    return len(sizes), sum(sizes), max(sizes) if sizes else 0, outs   # a build whose fragments all live elsewhere (Hook on the Port kit)


def main(argv=()):
    only = [a.rstrip('/').replace(os.sep, '/') for a in argv if not a.startswith('--')]
    if not only and '--all' not in argv:
        print(__doc__)
        return
    builds = []
    for top in ('settlements', 'kits', 'biomes', 'openworld'):
        for name in sorted(os.listdir(os.path.join(ROOT, top))):
            b = '%s/%s' % (top, name)
            if os.path.isfile(os.path.join(ROOT, b, 'build.py')) and (os.path.isdir(os.path.join(ROOT, b, 'src')) or os.path.isdir(os.path.join(ROOT, b, 'stations'))):
                builds.append(b)
    builds += CORE_BUILDS
    if only:
        bad = [b for b in only if b not in builds]
        if bad:
            sys.exit('make_index: not a build with src/ or stations/: ' + ', '.join(bad))
        for b in only:
            build_index(b)
        if '--root' not in argv:
            print('wrote %d build index(es)' % len(only))
            return
    rows = []
    for b in builds:
        n, total, biggest, outs = build_index(b) if not only or b in only else build_index(b, write=False)
        about = ABOUT.get(b, 'Biome kit: see `biomes/README.md`.' if b.startswith('biomes/') else '')
        rows.append('| [`%s`](%s/INDEX.md) | %d | %s | %s | %s |' % (b, b, n, kb(total), kb(biggest), about))
    lines = ['# Krator: index', '',
             '*Generated by `tools/make_index.py`. Do not edit; rerun it after adding a build or fragments.*', '',
             'Every build is a folder with `src/` fragments and a `build.py`. Open a build\'s `INDEX.md` '
             'before its source. Design rules for all builds are in `README.md`; working rules for agents '
             'are in `CLAUDE.md`.', '',
             '| Build | Fragments | src KB | Largest KB | What |', '|---|---|---|---|---|'] + rows + [
             '', '## Not builds', '',
             '| Path | What |', '|---|---|',
             '| `core/` | shared code (see `core/README.md`): `core/materials/`, `core/biome/` (the biome core every kit reads), `core/terrain/` (carve patches), `core/atmos/` (atmosphere), `core/sockets/` (cultural sockets, banners and awnings, with a runnable example), `core/furnish/` (the furniture placement pass six builds share), `core/rand/`, `core/clock/` (the world clock), `core/sched/` (motion as a function of time), `core/simulation/` (SIM: the data, resolver and stepper of the life layers; SCHEMA.md) |',
             '| `kits/furniture/` | spec only |',
             '| `godot/` | Krator itself: the Godot project, the only target since 2026-12-15 (`godot/README.md`, `GODOT-PLAN.md`) |',
             '| `gallery/` | the gallery of the three.js worlds, no longer republished |',
             '| `host/` | the LAN site server: Krator Worlds (`host/README.md`) |',
             '| `tools/` | repo-wide scripts: this index |',
             '| `archive/` | old scratch and screenshots; do not build from it |']
    with open(os.path.join(ROOT, 'INDEX.md'), 'w', encoding='utf-8', newline='\n') as fh:
        fh.write('\n'.join(lines) + '\n')
    print('wrote INDEX.md and %d build indexes' % len(builds))


if __name__ == '__main__':
    main(sys.argv[1:])
