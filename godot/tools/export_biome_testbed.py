#!/usr/bin/env python3
"""Export all 18 required Krator Biome Testbed biomes and their stations into godot/data/biome-testbed/.

Usage:
  python godot/tools/export_biome_testbed.py [--workers 3] [--only xanadu,oidong] [--skip-existing] [--stations lesser,face]

Produces:
  godot/data/biome-testbed/manifest.json
  godot/data/biome-testbed/meta.json
  godot/data/biome-testbed/<biome_id>/<station_id>/{world.json, world.glb, far_terrain.json, tex/*}
"""
from __future__ import annotations

import argparse
import asyncio
import base64
import json
import math
import os
import shutil
import struct
import sys
import time
from typing import Any

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
if os.path.join(ROOT, "tools") not in sys.path:
    sys.path.insert(0, os.path.join(ROOT, "tools"))

os.environ.setdefault("KRATOR_GL", "gpu")
import harness  # noqa: E402

OUT_ROOT = os.path.join(ROOT, "godot", "data", "biome-testbed")

# Strictly canonical multi-biome catalog. Both biomes and stations are sorted A->Z when writing manifest.json.
BIOME_CATALOG: list[dict[str, Any]] = [
    {
        "id": "arachnoids",
        "name": "Arachnoid Canyons",
        "source": "biomes/arachnoids",
        "default_station": "nexus",
        "region_note": "111,952 km2 volcano-tectonic radial Fe-Ti basalt dike boxwork & concentric ring-graben network (+660 to +4,784 m, 1.47 to 0.88 atm): warm humid hydrothermal slot shut-ins breached by the 1,295 m3/s Ham-Tsek river, 0.75 g multi-tier catenary Tsek-Ma bridge-webs, 6-tier horizontal-hex colonnade & smoky-quartz Kluft benches, sub-zero ET vitrophyre dike hogbacks, 25 inverted-microclimate flora species, 6 endemic fauna, and Hum gorge-warden silk toll-piers & placer sluices.",
        "sky_preset": {"turbidity": 2.75, "mie": 0.0095, "hour": 13.4, "fog_density": 0.00018, "grass_tint": [0.34, 0.48, 0.25]},
        "stations": [
            {
                "id": "ledges",
                "name": "Colonnade Benches — 6-Tier Hex Basalt Stair, Smoky-Quartz Kluft & Belay Post",
                "synthetic": "arachnoids_ledges",
                "summary": "Mid-wall +1,629 m (1.31 atm, Csa) 6-tier horizontal-hex arch-rift-basalt colonnade & cream outland-tuff benches towering 970 m above the mist-filled Ham-Tsek slot abyss: walkable smoky-quartz tension Kluft cleft, columnar pine & amber pistache groves, gliding 6-limbed dike-geckos, cliff gorals, and a Hum belay bollard landing.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.24,
                "understory_density": 0.14,
                "landform": "mesa",
                "outcrop_density": 0.18,
            },
            {
                "id": "frostrim",
                "name": "Frost-Rim Lip — Periglacial Polygons, Obsidian Vitrophyre Dikes & 2 km Drop",
                "synthetic": "arachnoids_frostrim",
                "summary": "Treeless +4,784 m (0.88 atm, ET, -2 C) periglacial sorted-polygon granite felsenmeer pierced by three jet-black standing obsidian-vitrophyre dike hogbacks above a sheer 2,000 m radial chasm drop: zero webs, zero standing water, radially wind-sheared rim-krummholz banners, frost-cushions, whistling vitrophyre marmots, and Hum high-rim portage cairns.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.08,
                "understory_density": 0.10,
                "landform": "tor",
                "outcrop_density": 0.24,
            },
            {
                "id": "fumarole",
                "name": "Fumarole Cauldron — 9 Turquoise Basalt-Weir Step-Pools, Sinter Cones & Tin Sluice",
                "synthetic": "arachnoids_fumarole",
                "summary": "Inverted +913 m (1.43 atm, Cfa, +28 C) ring-fault hydrothermal trough beside the 995 m3/s Ham-Tsek torrent: nine monotone-descending turquoise basalt-weir step-pools (+36.5 to +29.7 C) stocked with vent-loaches, steaming +68 C white-sinter & sulfur-crust fumaroles (strictly bare >= 62 C), fumarole tree-ferns, and a Hum cassiterite-tin & gold placer riffle-sluice bar.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.26,
                "understory_density": 0.16,
                "landform": "karst",
                "outcrop_density": 0.18,
            },
            {
                "id": "nexus",
                "name": "Star-Junction Nexus — 3-Spoke Basalt Dike Shut-In, 0.75 g Bridge-Webs & Hum Toll-Pier",
                "synthetic": "arachnoids_nexus",
                "summary": "Deep +661 m (1.47 atm, Cfa, +24 C) 3-spoke radial basalt-dike star-junction breached by the 1,295 m3/s Ham-Tsek whitewater shut-in: brick-red bole contacts, glassy vitrophyre margins, five multi-tier 0.75 g Tsek-Ma catenary suspension bridge-webs, a hypogene saltpeter overhang with nitre-swifts, and the Hum Webgate silk-capstan toll-pier & notched basalt wind-flute.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.28,
                "understory_density": 0.16,
                "landform": "karst",
                "outcrop_density": 0.16,
            },
        ],
    },
    {
        "id": "arch",
        "name": "The Arch",
        "source": "biomes/arch",
        "default_station": "cove",
        "region_note": "Magma-starved NW tidal dilational ultramafic band (+0 to +948 m, 1.62 to 1.44 atm, strictly zero bioluminescence): exhumed green-black serpentinite megamullion domes, brick-red nickel-laterite plateaus incised by apple-green garnierite lavaka amphitheatres, pH 11.5 Lost-City brucite chimneys & abiotic H2/CH4 Chimaera rock-flames, ~540 mV Nernst proton-gradient confluences divided by two-faced native curtain membranes, Segment-9 flooded gjar basalt fissures, 14.3 m macrotidal Fleet-Born Sanctuary Cove under +76 m Arcoforte, and stepped Pamukkale Rift Lakes feeding Arcflow's Mere-Upe river.",
        "sky_preset": {"turbidity": 2.75, "mie": 0.0102, "hour": 14.3, "fog_density": 0.00018, "grass_tint": [0.24, 0.48, 0.34]},
        "stations": [
            {
                "id": "confluence",
                "name": "Proton-Gradient Confluence — pH 11.5 vs pH 2.5 Streams, Nernst Curtain & Acid Mud Pots",
                "synthetic": "arch_confluence",
                "summary": "Hydrochemical +185 m (1.60 atm, Cfb) junction where a milky-cerulean pH 11.5 serpentinite stream meets a rust-orange pH 2.5 gossan-laterite stream: 88 m side-by-side Nernst proton-gradient tongue (~540 mV) divided down its midline by living two-faced native curtain membranes, steaming >=62 C bare acid mud pots, abiotic H2/CH4 Chimaera rock-flames, electric-teal-sap pycnandra & verdigris metallophytes, and 6-limbed seam-wader hexapods.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.24,
                "understory_density": 0.16,
                "landform": "hydrothermal",
                "outcrop_density": 0.18,
            },
            {
                "id": "dome",
                "name": "Serpentinite Core-Complex Dome — Megamullion Whaleback, Chrysotile Trench & Chimaera Flames",
                "synthetic": "arch_dome",
                "summary": "Exhumed +863 m (1.44 atm, Csb) mantle detachment dome corrugated with polished green-black serpentinite megamullions: 12 m-wide chrysotile-veined tectonic shear trench venting pH 11.5 alkaline springs down a 9-step chalk-white travertine gour staircase, four eternal abiotic H2/CH4 Chimaera rock-flames, brucite cushions, tealcoppice, and 6-limbed verdigris-browser hexapods.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.18,
                "understory_density": 0.14,
                "landform": "tor",
                "outcrop_density": 0.20,
            },
            {
                "id": "barrens",
                "name": "Nickel-Laterite Lavaka Barrens — Garnierite Gullies, Pycnandra Teal-Sap & Araucaria Spurs",
                "synthetic": "arch_barrens",
                "summary": "Brick-red +410 m (1.53 atm, Cwa, Ni=180) limonite-goethite laterite plateau incised by six Madagascarene amphitheatre-headed lavaka erosion gullies exposing vivid apple-green garnierite saprolite walls: uncollapsed New Caledonian refuge spurs crowned by columnar araucaria, kauri, gymnostoma, nepenthes pitchers, and 25%-Ni electric-teal-sap pycnandra trees.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.20,
                "understory_density": 0.16,
                "landform": "hoodoo",
                "outcrop_density": 0.18,
            },
            {
                "id": "sound",
                "name": "Segment-9 Basalt Sound — Flooded Gjar Slots, Ropy Pahoehoe, CO2 Hollow & Lost-City Stacks",
                "synthetic": "arch_sound",
                "summary": "Magma-rich Segment-9 tidal threshold (0 to +64 m, 1.62 atm, Cfb) where fresh black ropy pahoehoe basalt and seven rootless littoral pseudocraters meet three flooded NE-trending gjar tension-fissure slots: eleven chalk-white Lost-City brucitestack chimneys in the sound, an inland CO2 mofette bone-drift hollow stalked by 6-limbed hollow-waiters, and verdigrismangrove margins.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.22,
                "understory_density": 0.15,
                "landform": "basalt",
                "outcrop_density": 0.18,
            },
            {
                "id": "cove",
                "name": "Fleet-Born Sanctuary Cove — +76 m Arcoforte Spur, 14.3 m Macrotide & Travertine Draperies",
                "synthetic": "arch_cove",
                "summary": "Horseshoe ultramafic harbour (1.62 atm, Cfb, interactive 14.3 m macrotide from -7.2 m Great Ebb to +7.1 m Great Flood): tsunami-safe +76 m eastern ophiolite cliff-prow crowning Arcoforte, five overhanging white travertine waterfall draperies & Chimaera H2/CH4 cliff-flames, fourteen tidal Lost-City brucite stacks, Shore-Kin paktong-foundry & byssus-court bench village, and moored Fleet-Born twin-hull arks.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.24,
                "understory_density": 0.16,
                "landform": "karst",
                "outcrop_density": 0.16,
            },
            {
                "id": "lakes",
                "name": "Stepped Rift Lakes — +14.5 m & +6.0 m Alkaline Basins, 16 Pamukkale Gours & Mere-Upe Head",
                "synthetic": "arch_lakes",
                "summary": "Eastern Arch tectonic relay (+6 to +96 m, 1.61 atm, Cfb) linking The Arch directly to Arcflow: milky-cerulean Upper (+14.5 m) and Lower (+6.0 m) alkaline rift lakes bridged by a 56 m bright-white Pamukkale travertine sill of sixteen cascading turquoise rimstone gour pools, Chimaera rock-flames, araucaria & verdigrismangrove shores, and the Mere-Upe river outlet.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.26,
                "understory_density": 0.18,
                "landform": "hydrothermal",
                "outcrop_density": 0.16,
            },
        ],
    },
    {
        "id": "steaming-seamounts",
        "name": "Steaming Seamounts",
        "source": "biomes/arch",
        "default_station": "coast",
        "region_note": "Active Surtseyan & Krakatoan phreatomagmatic seamount swarm off the SW tip of The Arch (0 to +148 m emergent cones over -680 m submarine throats, 1.63 atm, strictly zero bioluminescence): jet-black tephra-sand shores, perched pillow-lava tide pools, +70 m golden palagonite tuff-ring tsunami refuges, 55-62 C warm geothermal ash-brooder nesting grounds, breached sulphur-turquoise caldera rings, billowing white HCl laze lava-deltas, and 14-55 min near-field tsunami wave-trains.",
        "sky_preset": {"turbidity": 3.15, "mie": 0.0128, "hour": 15.1, "fog_density": 0.00024, "grass_tint": [0.28, 0.46, 0.26]},
        "stations": [
            {
                "id": "coast",
                "name": "Surtseyan Black-Sand Coast — Pillow-Lava Tide Pools, +70 m Tuff-Ring Refuge & Warm Brooders",
                "synthetic": "ss_coast",
                "summary": "Jet-black tephra-sand beach & perched pillow-lava tide-pool reef (1.63 atm, interactive -5.8 m tsunami drawdown to +8.5 m surge) backed by a +70 m bedded golden palagonite tuff-ring tsunami refuge spur & Shore-Kin hydrophone gong post: 55-62 C warm geothermal black-sand apron of steamfan rosettes & nesting 6-limbed ash-brooder hexapods facing an erupting offshore Surtseyan steam plume.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.18,
                "understory_density": 0.14,
                "landform": "basalt",
                "outcrop_density": 0.18,
            },
            {
                "id": "caldera",
                "name": "Breached Krakatoan Caldera — +142 m Palagonite Ring, Sulphur-Turquoise Throat & Blister Islet",
                "synthetic": "ss_caldera",
                "summary": "Main breached phreatomagmatic seamount caldera (px 176,322; 0 to +142 m, 1.62 atm): jagged golden-brown bedded palagonite & hyaloclastite ring walls breached open on the south to the sea, enclosing a steaming milky sulphur-turquoise flooded throat around an emergent resurgent hyaloclastite blister islet, >=62 C bare yellow native-sulphur fumaroles, steamfans, and outer araucaria-pandanus spurs.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.16,
                "understory_density": 0.14,
                "landform": "hydrothermal",
                "outcrop_density": 0.20,
            },
            {
                "id": "laze-shoal",
                "name": "Laze Lava-Delta Shoal — Quenching Basalt Front, HCl Laze Plumes, Spatter Cones & Brucite Vents",
                "synthetic": "ss_laze_shoal",
                "summary": "Active emergent vesicular-basalt lava delta (px 188,336; 1.63 atm) quenching directly into seawater along a 140 m boiling bench: billowing white corrosive HCl + glass-shard laze plumes, five rootless littoral spatter cones, eight shallow serpentinite-shoal Lost-City brucitestack chimneys, and pioneer lavaleaf & scoriafern kipukas.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.12,
                "understory_density": 0.12,
                "landform": "basalt",
                "outcrop_density": 0.20,
            },
        ],
    },
    {
        "id": "drownlands",
        "name": "The Drownlands",
        "source": "biomes/drownlands",
        "default_station": "shoal",
        "region_note": "4:1 sea-to-skerry macrotidal tsunami-sieve archipelago south of The Arch & Steaming Seamounts (-84 to +196 m, 1.63 atm, strictly zero bioluminescence): dark waxy serpentinite skerries & Lost-City brucite chimneys beside -84 m Ark-Ward submarine escape trenches, razor-sharp +48.0 m megatsunami trimlines guarding New Caledonian araucaria/pycnandra cloud-forest caps, +24.5 m V-chevron megaboulder bars with Prou-Torre refuge keeps & 22%-Ni sacrificial ash retorts, subsiding coal-measure mineralized snaggrove lagoons, and maritime Fleet-Born twin-hull arks (zero land cottages).",
        "sky_preset": {"turbidity": 2.95, "mie": 0.0118, "hour": 14.6, "fog_density": 0.00022, "grass_tint": [0.22, 0.48, 0.36]},
        "stations": [
            {
                "id": "shoal",
                "name": "Ark-Ward Trench Shoal — 7 Serpentinite Skerries, -84 m Trench, Brucite Vents & Fleet-Born Arks",
                "synthetic": "dw_shoal",
                "summary": "4:1 sea-to-skerry serpentinite archipelago (1.63 atm, interactive -9.5 m ghost-tsunami drawdown to +11.0 m runup) flanking the -84 m Ark-Ward submarine fault trench: nine Lost-City brucitestack chimneys, three perched >=+0.36 m pH 11.4 sinter pools, subtidal shoalkelp forests, electric-teal-sap verdigrismangrove & tealcoppice rims, cyclopean nephrite mooring rings, 260 Hz hydrophone buoy, and moored Fleet-Born twin-hull vessels.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.16,
                "understory_density": 0.14,
                "landform": "karst",
                "outcrop_density": 0.16,
            },
            {
                "id": "bar",
                "name": "Megaboulder Chevron Bar — +24.5 m Tsunami Block Ridge, Prou-Torre Keep & Nickel-Ash Retort",
                "synthetic": "dw_bar",
                "summary": "V-chevron imbricated megatsunami boulder bar (+24.5 m crest, 1.63 atm) of 4-11 m angular serpentinite & basalt megablocks sheltering an inner tealcoppice & seagrass lagoon: knife-prowed Hueru-Kuran Prou-Torre tsunami inundation refuge keep, wave-splitter beacon, and a brick Fleet-Born sacrificial nickel-ash calcining retort smelting 22%-Ni phytomined coppice wood.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.16,
                "understory_density": 0.14,
                "landform": "breccia",
                "outcrop_density": 0.22,
            },
            {
                "id": "drowned",
                "name": "Coal-Measure Snaggrove Lagoon — Mineralized White Trunks, Visor-Oysters & Zero Land Cottages",
                "synthetic": "dw_drowned",
                "summary": "Subsiding SE sedimentary drown-coal-measure lagoon (1.63 atm, ultramafic=0 so strictly zero Ni-hyperaccumulators & zero land cottages): stepped buff-sandstone, grey-shale & jet-black 1.2 m coal-seam shore benches framing 140+ bone-white mineralized drowned snaggrove trunks collared <=+1.8 m by nacreous visoroyster reefs, driftwood harvest booms, snag-boobies, and moored Fleet-Born barter lighters.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.20,
                "understory_density": 0.15,
                "landform": "karst",
                "outcrop_density": 0.14,
            },
            {
                "id": "skerry",
                "name": "Horst Trimline Skerry — +196 m Serpentinite Island, Razor +48.0 m Trimline & Cloud-Forest Refuge",
                "synthetic": "dw_skerry",
                "summary": "Uplifted +196 m ultramafic horst island (1.61 atm) Sliced at +48.0 m by a razor-sharp megatsunami trimline: wave-scoured serpentinite rock, brucite cushions & flexible tealcoppice below +48.0 m (strictly zero tall rigid trees), Fleet-Born +48.0 m trimline cairn & double-dark tide gauge overlooking a moored whaler cove, and virgin araucaria, kauri & teal-sap pycnandra cloud-forest sanctuary above +48.0 m.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.22,
                "understory_density": 0.16,
                "landform": "tor",
                "outcrop_density": 0.18,
            },
        ],
    },
    {
        "id": "arcflow",
        "name": "Arcflow",
        "source": "biomes/arcflow",
        "default_station": "klint",
        "region_note": "Foredeep obduction front ENE of The Arch (*Kulaneva*, +3 to +208 m, 1.62 to 1.59 atm, strictly zero ecological bioluminescence) where the Arch ophiolite/serpentinite/zebra-cumulate slab overrides golden kukersite oil-shale, merevaik amber, and blue glauconite clay along the Mere-Upe river: 55 m undercut Klint horseshoe waterfall, Bushveld zebra-cumulate Koski rapids & Hiidenkirnu amber potholes, pH 11.5 cerulean travertine seeps with abiotic Jumala-Tuli H2/CH4 cold-flames, raha-maak Fe-Ni penny-ore bogs dotted with Mg/Ca>8 ruby-crimson Carnelian Erythrophyll islands, a 68 m Orbital Bleach-Swath remediated by a rotating 3-legged Ancient ecof_soil_auger Terra-Doser Rig, and Kulaneva Karum/Ikki Free-Towns.",
        "sky_preset": {"turbidity": 2.55, "mie": 0.0092, "hour": 14.5, "fog_density": 0.00017, "grass_tint": [0.28, 0.50, 0.26]},
        "stations": [
            {
                "id": "klint",
                "name": "Kukersite Klint Cataract — 55 m Undercut Horseshoe Falls, Glauconite Alcove & Karum Mill-Bridge",
                "synthetic": "af_klint",
                "summary": "Foredeep Baltic-style Klint escarpment (+3.5 to +68 m, 1.62 atm, Dfb) where the Mere-Upe river plunges 55.0 m in three whitewater curtains over resistant dolostone & golden kukersite oil-shale past a recessed blue-green glauconite-clay & amber undercut cave: alvar juniper/birch/hepatica rim, emerald plunge basin, Kulaneva Karum mill-bridge, crane quay, kura granary, and moored river cog.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.28,
                "understory_density": 0.18,
                "landform": "mesa",
                "outcrop_density": 0.16,
            },
            {
                "id": "koski",
                "name": "Zebra-Cumulate Koski Rapids — 3-Step Chromitite Cataract, Hiidenkirnu Amber Pots & Sampo Forge",
                "synthetic": "af_koski",
                "summary": "Obducted ophiolite-root rapids (+91 to +138 m, 1.60 atm, Dfb) slicing tilted Bushveld-style black-chromitite, bronze-pyroxenite & white-anorthosite zebra cumulates in a 3-step whitewater koski cataract: four wave-drilled Hiidenkirnu giant's-kettle potholes trapping golden merevaik amber nodules, Kulaneva Sampo hydro-forge, bell foundry & amber press, koski-otters, and Mg/Ca>8 crimson Carnelian outcrops.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.24,
                "understory_density": 0.16,
                "landform": "breccia",
                "outcrop_density": 0.18,
            },
            {
                "id": "seep",
                "name": "Jumala-Tuli Alkaline Seep — 6-Tread Cerulean Travertine Cascade, H2/CH4 Cold-Flames & Ikki Citadel",
                "synthetic": "af_seep",
                "summary": "Basal serpentinite obduction thrust (+144 to +206 m, 1.59 atm, interactive day vs dusk flame view) venting pH 11.5 Ca-OH water down a 6-tread chalk-white travertine gour cascade beside four eternal pale-blue abiotic Jumala-Tuli H2/CH4 cold-flames: sharp Mg/Ca>8 crimson Carnelian Erythrophyll upper scarp vs green Earth birch/linden lower bench, guarded by the Kulaneva Ikki Covenant Citadel & covered weir.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.24,
                "understory_density": 0.16,
                "landform": "hydrothermal",
                "outcrop_density": 0.18,
            },
            {
                "id": "neva",
                "name": "Raha-Maak Penny-Ore Neva — Humic Fe-Ni Bog, 6 Serpentinite Carnelian Islands & Ore-Rake Landing",
                "synthetic": "af_neva",
                "summary": "Patterned humic sedge-and-sundew fen (+48 to +68 m, 1.62 atm) precipitating rust-metallic raha-maak Fe-Ni penny-ore discs around dark tea-amber bog pools: pierced by six waxy green-black serpentinite kalju-selka basement islands (Mg/Ca>8) bursting with ruby-crimson Carnelian organ-pipes, erythra-veils, buoyant belldrifters & 6-limbed silicagrazers beside a Kulaneva sawmill, trestle cottage, treaty barge & ore-rakes.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.28,
                "understory_density": 0.18,
                "landform": "evaporite",
                "outcrop_density": 0.14,
            },
            {
                "id": "auger",
                "name": "Ancient Soil-Auger & Bleach-Swath — 68 m Sterile Swath, Rotating Terra-Doser Rig & 45 m Earth Oasis",
                "synthetic": "af_auger",
                "summary": "High Mg/Ca=14 crimson Carnelian serpentinite plateau (+164 to +196 m, 1.59 atm) scarred across N62E by a sterile 68 m-wide bone-white Orbital Eigenweapon Bleach-Swath of petrified chitin skeletons: at (64,-28) stands a 28 m 3-legged Ancient ecof_soil_auger Terra-Doser Rig with a rotating helical lime-injection drill sustaining a circular 45.0 m green Earth birch-clover-woad oasis, watched from a Kulaneva frustum tower.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.20,
                "understory_density": 0.15,
                "landform": "tor",
                "outcrop_density": 0.18,
            },
        ],
    },
    {
        "id": "paintedhighlands",
        "name": "Painted Highlands",
        "source": "biomes/paintedhighlands",
        "default_station": "stripes",
        "region_note": "NNW-folded Danxia red-sandstone hogbacks over 10-bed polychrome bentonite-clay badlands (+1,320 to +3,393 m, 1.24 to 1.06 atm): seasonal spring-melt superbloom playas echoed by bed-keyed wildflower drifts, 560 m Painted Canyon ledge villages, 4-tier Mesa-Verde-style seep-alcove cliff towns with Yanta-Rringka blown ochre hand-stencils, standing-stone circles, celadonite-teal pigment quarries, and swift pronghorn & bighorn herds.",
        "sky_preset": {"turbidity": 2.55, "mie": 0.0088, "hour": 14.4, "fog_density": 0.00013, "grass_tint": [0.54, 0.56, 0.28]},
        "stations": [
            {
                "id": "cliff",
                "name": "Canyon-Mouth Cliff Town — 4-Tier Seep Alcoves, Hand-Stencils & Hanging Gardens",
                "synthetic": "painted_cliff",
                "summary": "North-facing +2,061 m (1.24 atm, Cfa) 4-tier interfingered Danxia-over-badland escarpment above Korona's western moat lake: 16 KCARVE sandstone-clay contact seep-alcoves with perennial spring pools, hanging gardens, Yanta-Rringka blown ochre hand-stencil murals, notched Dogon log ladders, and Painted Men alcove & ledge dwellings.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.26,
                "understory_density": 0.16,
                "landform": "mesa",
                "outcrop_density": 0.18,
            },
            {
                "id": "canyon",
                "name": "Painted Canyon — 560 m Polychrome Gorge, Contact Ledges & Flash-Flood Stream",
                "synthetic": "painted_canyon",
                "summary": "560 m-deep gorge (+2,900 m floor to +3,290 m rims, 1.12 atm, BSk) slicing perpendicular across the folded Danxia-over-badland strata: 7 m clay-brown snowmelt stream with +2.4 m flash-flood high-water mark, 38-deg rilled polychrome clay lower walls, walkable sandstone-clay contact ledge villages, and soaring carrion condors & badland bighorns.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.20,
                "understory_density": 0.14,
                "landform": "hoodoo",
                "outcrop_density": 0.20,
            },
            {
                "id": "stripes",
                "name": "Polychrome Stripes — Danxia Hogback Scarp, 10-Bed Clay Hills, Fins & Strike Wadi",
                "synthetic": "painted_stripes",
                "summary": "Type-section +2,926 m (1.11 atm, BSk) folded plateau: east-facing Danxia red-sandstone hogback scarp and 15 weathered sandstone fins standing out over rilled 10-bed polychrome bentonite badlands (pink, cream, gold, maroon, mauve, lignite, celadonite-teal), SSE dry cobble strike-wadi with melt pools, bed-keyed wildflower drifts, and swift pronghorns.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.24,
                "understory_density": 0.16,
                "landform": "hoodoo",
                "outcrop_density": 0.18,
            },
            {
                "id": "bloom",
                "name": "Superbloom Playa — Syncline Melt Pan, 3 Stone Circles & Teal Pigment Quarry",
                "synthetic": "painted_bloom",
                "summary": "High +3,393 m (1.06 atm, Dsb) syncline basin floored with spring-melt playa sheen and 9 bed-keyed superbloom wildflower drifts (sky-lupin, painter's-brush, scarlet-beard, stripe-daisy, guanaco-foot): three sacred Painted Men standing-stone circles (13, 9 & 11 monoliths), a stepped 26x7 m celadonite-teal pigment quarry pit, and ochre-press camp.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.30,
                "understory_density": 0.18,
                "landform": "evaporite",
                "outcrop_density": 0.14,
            },
        ],
    },
    {
        "id": "necanyons",
        "name": "NE Canyons",
        "source": "biomes/necanyons",
        "default_station": "canyons",
        "region_note": "1.88-to-1.40 atm red cross-bedded sandstone canyon-and-mesa rim & first-tepui orthoquartzite unconformity benches between the Northern Hyperjungle, Korona, and the Outlands: 300 m spring waterfalls, freestanding sandstone arches & natural bridges, 17 native dense-air species including 7 sub-lethal KTRAPS carnivores (nocturnal cold blue-green glowing monkeycup lures, 35 cm clapjaw snap-traps, ontogenetic turncoat lianas, rimdew, sunpitcher, yellowtube, potholewort), hollow clonal ring-grass spinifex savannas, Beast Rider Pinnacle Rock cliff-cut rookeries, and breached Fort Kreia at the 1.40 atm flyer ceiling.",
        "sky_preset": {"turbidity": 2.65, "mie": 0.0098, "hour": 15.1, "fog_density": 0.00016, "grass_tint": [0.46, 0.54, 0.24]},
        "stations": [
            {
                "id": "savanna",
                "name": "Abyssal Spinifex Savanna — Ring-Grass, Twin Salt Pans, Wadi Bridge & Creek",
                "synthetic": "necanyons_savanna",
                "summary": "Low -1,150 m (1.86 atm, XV/BSh/Aw, +32 C) mottled golden-red abyssal sandplain north of Korona's 900 m ring ridge: hollow clonal ring-grass spinifex rings, cream-barked emberplum & poisoned rockbottle caudices, dry braided cobble wadi spanned by a 34 m sandstone natural bridge, two polygonal white-crust salt pans, and a monkeycup-draped gallery creek (strictly zero potholewort).",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.24,
                "understory_density": 0.14,
                "landform": "evaporite",
                "outcrop_density": 0.14,
            },
            {
                "id": "fort-kreia",
                "name": "Fort Kreia — 1.40 atm Flyer-Ceiling Rim Ruin, Beast-Rider Camp & Pumpjack",
                "synthetic": "necanyons_fort_kreia",
                "summary": "High +1,059 m (1.40 atm, Csa, +21 C) red-sandstone rim promontory at the upper atmospheric ceiling of giant flyers overlooking a 1.7 km canyon drop: breached Imperial Izani border fort masonry re-occupied by a seasonal Beast Rider tent & sky-ray perch camp alongside a fenced Yuni Geomancer oil-seep pumpjack concession.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.22,
                "understory_density": 0.14,
                "landform": "mesa",
                "outcrop_density": 0.18,
            },
            {
                "id": "benches",
                "name": "Orthoquartzite Tepui Benches — Grey-over-Red Unconformity, Flametip & Rarrk",
                "synthetic": "necanyons_benches",
                "summary": "Mid-elevation +350 m (1.52 atm, Am/Cfa + BSh caps, +24 C) two-formation unconformity where sheer silver-grey orthoquartzite tepui table-caps rest on crimson cross-bedded canyon sandstone: spring-fed karst bench stream, 30 m sandstone arch, rain-filled caprock potholes stocked with potholewort, sunpitchers & clapjaws, scarlet-flushing flametip scrub, and a Painted Men rarrk barter overhang.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.24,
                "understory_density": 0.16,
                "landform": "mesa",
                "outcrop_density": 0.18,
            },
            {
                "id": "canyons",
                "name": "Pinnacle Rock — Red Sandstone Mesas, 285 m Waterfall, 38 m Arch & Rookery",
                "synthetic": "necanyons_canyons",
                "summary": "Abyssal -950 m (1.88 atm, Aw/Am, +31 C) cross-bedded red-sandstone canyon floor beneath two-tier Bench & High Cap mesas: 285 m free-falling spring waterfall & turquoise plunge pool, 38 m freestanding sandstone arch, -z parting-seep fern alcoves, 160 m emergent floor hypertrees, night-glowing blue-green monkeycup peristome lures, and Beast Rider Pinnacle Rock cliff-cut chambers & flyer rookery.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.26,
                "understory_density": 0.18,
                "landform": "mesa",
                "outcrop_density": 0.16,
            },
        ],
    },
    {
        "id": "neouterwall",
        "name": "NE Outer Wall",
        "source": "biomes/neouterwall",
        "default_station": "vitreous",
        "region_note": "Glass-Skarn Bastion of the northeastern impact rim (+2,670 to +5,900 m surface & subterranean +5,750 m Marble Hall, 1.15 to 0.77 atm, strictly zero bioluminescence): airless-sealed hydrothermal skarn cauldrons cut by basalt dike swarms, stepped white silica sinter terraces, pistachio-green epidote badlands, polished black pseudotachylite fault-mirror slump scarps, Coyote Hounds' Road & Long-Wall posts, and hypogene giant-selenite caves.",
        "sky_preset": {"turbidity": 2.35, "mie": 0.0080, "hour": 13.2, "fog_density": 0.00014, "grass_tint": [0.36, 0.48, 0.26]},
        "stations": [
            {
                "id": "badlands",
                "name": "Epidote Badlands — Pistachio Skarn Gullies, Magnetite Knobs & Dike Boxwork",
                "synthetic": "neow_badlands",
                "summary": "Treeless +4,784 m (0.88 atm, ET, +4 C) pistachio-green epidote-skarn alpine bench incised by two 42 m-deep meandering badland gullies, studded with 12 resistant black-rust magnetite ore knobs, skarn metallophyte epidote-cushions, Coyote ore-sorting bench & tipi camp, and cross-cutting ENE Arachnoid vitrophyre dike boxwork (zero webs).",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.08,
                "understory_density": 0.10,
                "landform": "hoodoo",
                "outcrop_density": 0.20,
            },
            {
                "id": "garnet",
                "name": "Garnet Hollow — Red Grossular-Skarn Tarn, 5-Tread Sinter Stair & Adit Camp",
                "synthetic": "neow_garnet",
                "summary": "Hydrothermal +2,810 m (1.13 atm, WH, +10 C) red grossular-garnet-skarn cauldron tarn sliced by three N05W polygonal basalt dike rows and lobe islets: Garnet Spring feeding a 5-tread 22 m white-rose silica sinter terrace stair, magnetite-rust & hot sinter pools, flame-orange garnet-lichen walls, and a Coyote garnet prospector adit & sorting shed.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.22,
                "understory_density": 0.14,
                "landform": "hydrothermal",
                "outcrop_density": 0.18,
            },
            {
                "id": "cave",
                "name": "Marble Hall — Subterranean Giant-Selenite Vault, Druses & Hypogene Well",
                "synthetic": "neow_cave",
                "summary": "Enclosed subterranean +5,750 m (0.78 atm) banded-marble & epidote-skarn hypogene cavern with five overhead dissolution cupolas (zero exterior sky, zero biological glow): 2-11 m angled translucent replacement selenite/gypsum crystal beams, shark-tooth druses & ceiling chandeliers lit by warm Coyote pilgrim braziers beside a steaming -79 m H2S/CO2 fault-feeder well and pale 6-limbed cavern-leapers.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.0,
                "landform": "karst",
                "outcrop_density": 0.0,
            },
            {
                "id": "shoulder",
                "name": "Outland Gate Shoulder — Pseudotachylite Fault-Mirrors & Long-Wall Bastion",
                "synthetic": "neow_shoulder",
                "summary": "East-falling +2,874 m (1.12 atm, Csa, +18 C) rain-shadow flank overlooking the Outland Gate Narrows: three back-tilted rotational megabreccia slump blocks exposing specular black pseudotachylite frictional-melt fault mirrors, 14 landslip spires, fur-larch & plumegrass steppe, and a Coyote Long-Wall watch-bastion & ostrich pen.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.26,
                "understory_density": 0.14,
                "landform": "tor",
                "outcrop_density": 0.20,
            },
            {
                "id": "steam",
                "name": "Steam Cauldron — 90 m Hypogene Cave Mouth, Sulfur Spring & Dike Islets",
                "synthetic": "neow_steam",
                "summary": "Airless-sealed +2,670 m (1.15 atm, WH, +11 C) hydrothermal cauldron tarn dotted with 12 basalt dike islets beneath a banded marble-skarn cliff: monumental 90x30 m inner Epidote Cave mouth discharging a steaming yellow-sulfur hypogene outlet spring, copper-green pool & 6-tread sinter stair, warm-ring tree-ferns, and a Coyote/Hum pilgrim shrine.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.22,
                "understory_density": 0.16,
                "landform": "hydrothermal",
                "outcrop_density": 0.16,
            },
            {
                "id": "portal",
                "name": "Upper Epidote Portal — Glaciated 5.9 km Scarp, Firn Apron & Seven Cairns",
                "synthetic": "neow_portal",
                "summary": "High +5,900 m (0.77 atm, EF, -8 C) glaciated marble-megabreccia headwall scarp above perennial firn snowfields: wind-scoured approach ridge marked by seven carved Coyote pilgrim cairns leading directly into the 60x22 m outer Epidote Cave portal, frost-coral crusts, woolly frost-trunkers, and pale cavern-leapers.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.06,
                "landform": "glacier_cirque",
                "outcrop_density": 0.18,
            },
            {
                "id": "vitreous",
                "name": "Vitreous Hollow — Cauldron Tarn, 7-Tread Sinter Stair & Hounds' Road Post",
                "synthetic": "neow_vitreous",
                "summary": "Type-section +2,950 m (1.11 atm, WH, +9 C) Glass-Skarn cauldron tarn & 350 m hydrothermal apron ringed by 11.5 km impact walls: three N25E polygonal basalt dike rows & islets, five colored mineral springs (boiling vitreous blue, warm clear, magnetite-rust, hot white sinter, copper-green), a 7-tread 26 m silica sinter terrace stair, warm-ring tree-ferns, and the Coyote Hounds' Road (NE3) halfway stage post.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.24,
                "understory_density": 0.16,
                "landform": "hydrothermal",
                "outcrop_density": 0.16,
            },
        ],
    },
    {
        "id": "bowl-sedesert",
        "name": "Bowl / SE Desert",
        "source": "biomes/sedesert",
        "default_station": "bowl",
        "region_note": "Abyssal -1,206 m hypersaline salt basin under dense 1.86 atm air, wind-carved Kalut yardangs, Train of Jabal salt pans, Mantis's Socotran monsoon forest pocket, Parabola's mustering bench, and Dasri rim thorn-steppe.",
        "sky_preset": {"turbidity": 3.05, "mie": 0.011, "hour": 15.6, "fog_density": 0.00012, "grass_tint": [0.56, 0.54, 0.32]},
        "stations": [
            {
                "id": "abyss-cataract",
                "name": "Abyss Cataract — 730 m Promontory Lip & Undercut Cave",
                "page": "biomes/sedesert/dist/sedesert.html",
                "summary": "Eastern terminus of the High Desert plateau: two-bench red-sandstone river gorge shooting off an overhanging promontory as a 730 m parabolic cataract into the East Abyss, backed by a 68 m undercut cave, desert-varnish rim pavement, boojum/cardon cliff succulents, and wadi swifts.",
                "stand_mode": "sparse_margin",
                "tree_guild": "acacia",
                "grass_density": 0.14,
                "understory_density": 0.44,
                "landform": "mesa",
                "host_export": "all",
                "box_center": [3050, 125],
                "box_half": 260,
                "target_hint": [3162, 125],
            },
            {
                "id": "erg-kaluts",
                "name": "Kalut Yardang Corridors & Barchan Dune Erg",
                "page": "biomes/sedesert/dist/sedesert-bowl.html",
                "summary": "NNW-fluted 30 m Pleistocene lake-silt Kalut yardang corridors, asymmetric 32-deg leeward barchan and star dune slipfaces, wind-rippled sand sheets, tamarisk nebkha cones, ventifact reg, swirling afternoon sand devils, heat shimmer, and a Dasri dromedary salt train.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.16,
                "landform": "hoodoo",
                "host_export": "all",
                "box_center": [-1880, 1180],
                "box_half": 280,
                "target_hint": [-1940, 1120],
            },
            {
                "id": "mantis",
                "name": "Mantis — Socotran Monsoon Pocket & Three-Fabric Edge",
                "page": "biomes/sedesert/dist/sedesert-mantis.html",
                "summary": "Lush -978 m spring-fed monsoon pocket (1,553 mm rain, 1.83 atm): dense-air Socotran dragon's-blood, bottle and cucumber trees, 36 m aerial-root gallery figs, Mantis's Dasri/Yuni/Izani walled date-garden edge, oasis terrapins, and Bowl praying mantises.",
                "stand_mode": "climax",
                "tree_guild": "broadleaf",
                "grass_density": 0.56,
                "understory_density": 0.86,
                "landform": "pedestal",
                "host_export": "all",
                "box_center": [-1120, 680],
                "box_half": 280,
                "target_hint": [-1150, 700],
            },
            {
                "id": "oasis",
                "name": "Rain-Shadow Oasis & Wind-Tower Gorge",
                "page": "biomes/sedesert/dist/sedesert.html",
                "summary": "Spring-fed red-sandstone desert gorge beneath 135 m South Butte: wadi date-palm, Fremont cottonwood and tamarisk recruitment rings, desert-varnish clast pavement, giant oasis terrapins, desert oryx, and resting Dasri resin caravans.",
                "stand_mode": "open",
                "tree_guild": "palm",
                "grass_density": 0.38,
                "understory_density": 0.72,
                "landform": "hoodoo",
                "host_export": "all",
            },
            {
                "id": "parabola-apron",
                "name": "Parabola — North Bore Portal & Mustering Apron",
                "page": "biomes/sedesert/dist/sedesert-steppe.html",
                "summary": "Elevated +1,716 m western Bowl escarpment bench below Parabola Arcology: north mouth of the ruined Parabola-Stair bore, sheared 30 m Ancient highway kerbstones, Four-Tongue water-stage board, and Izani caravans forming up for the Godsgate climb.",
                "stand_mode": "sparse_margin",
                "tree_guild": "acacia",
                "grass_density": 0.28,
                "understory_density": 0.52,
                "landform": "tor",
                "host_export": "all",
                "box_center": [-560, -210],
                "box_half": 260,
                "target_hint": [-575, -220],
            },
            {
                "id": "steppe",
                "name": "SE Rim Steppe, Kopjes & Dasri Nomad Camp",
                "page": "biomes/sedesert/dist/sedesert-steppe.html",
                "summary": "Semi-arid +670 m rim steppe (1.50 atm, 330 mm rain): golden bunchgrass, fairy circles, frankincense and flat-top thorn acacia, tafoni granite kopjes, seasonal pan water, and a pitched Dasri black goat-hair bayt & thorn-zariba camp.",
                "stand_mode": "sparse_margin",
                "tree_guild": "acacia",
                "grass_density": 0.34,
                "understory_density": 0.56,
                "landform": "tor",
                "host_export": "all",
                "box_center": [560, -760],
                "box_half": 280,
                "target_hint": [620, -820],
            },
            {
                "id": "jabal-solta",
                "name": "Solta & Train of Jabal — Salt-Pan Wakala",
                "page": "biomes/sedesert/dist/sedesert-bowl.html",
                "summary": "Bunded pink-halite evaporite pans, saqiya salt-rake rig, tamarisk-log sabkha plankways, and Dasri zabur salt-wakala sheds beneath 30 m wind-fluted Kalut yardangs where the Train of Jabal loads salt dromedaries.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.18,
                "landform": "evaporite",
                "host_export": "all",
                "box_center": [-680, 360],
                "box_half": 260,
                "target_hint": [-650, 345],
            },
            {
                "id": "bowl",
                "name": "The Bowl — Salt Flat, Kaluts & Delta",
                "page": "biomes/sedesert/dist/sedesert-bowl.html",
                "summary": "Abyssal -990 m hypersaline lake shore (1.83 atm): polygonal halite pressure crusts, ochre/pink/teal brine shallows, braided delta levees with saxaul, brine-lamps and crimson glasswort, and marching Dasri salt caravans.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.04,
                "understory_density": 0.20,
                "landform": "evaporite",
                "host_export": "all",
                "box_center": [160, 320],
                "box_half": 280,
                "target_hint": [220, 380],
            },
        ],
    },
    {
        "id": "catch",
        "name": "Catch",
        "source": "biomes/catch",
        "default_station": "stair",
        "region_note": "Krator's most sealed hyperarid interior basin (18 mm floor rain, 1.55 atm): the five Four-Tongue caravan oases (Kolli, Arfwai, Stair, Bitta, Lasso), Salt al-Ban potash & alkali pans, Lop-Nur White Dragon yardangs, Taklamakan star-dune erg, and the lowest White Gills pipe field.",
        "sky_preset": {"turbidity": 2.85, "mie": 0.010, "hour": 15.2, "fog_density": 0.00012, "grass_tint": [0.46, 0.54, 0.30]},
        "stations": [
            {
                "id": "kolli",
                "name": "Oasis 1: Kolli — North Fan Seep & Rival Truce Well",
                "page": "biomes/catch/dist/catch-fan.html",
                "summary": "First water south of the Godsgate (+1,446 m): cold snowmelt surfacing at the braided gravel fan's toe, tugai Euphrates poplars and reed pool, Four-Tongue truce kerb between two rival Iziz merchant compounds sharing one well, and arriving camel trains.",
                "stand_mode": "open",
                "tree_guild": "broadleaf",
                "grass_density": 0.36,
                "understory_density": 0.62,
                "landform": "pedestal",
                "outcrop_density": 0.25,
                "host_export": "all",
                "box_center": [350, 2050],
                "box_half": 260,
                "target_hint": [350, 2050],
            },
            {
                "id": "arfwai",
                "name": "Oasis 2: Arfwai — Gravel-Reg Deep Well & Palm Sablah",
                "page": "biomes/catch/dist/catch.html",
                "summary": "Halfway to Stair (+1,074 m, 31 mm rain), kept by the Train of Jabal: stone-curbed deep gravel-reg well, breezy date-palm arish sablah pavilion, wind-baffle manzil court, three living Euphrates poplars amid century-old dead snags, and resting salt strings.",
                "stand_mode": "sparse_margin",
                "tree_guild": "broadleaf",
                "grass_density": 0.08,
                "understory_density": 0.28,
                "landform": "pedestal",
                "outcrop_density": 0.16,
                "host_export": "all",
                "box_center": [-642, -1400],
                "box_half": 260,
                "target_hint": [-642, -1400],
            },
            {
                "id": "stair",
                "name": "Oasis 3: Stair — Hill-Foot Campground, Guildhouse & Theodiga Bore",
                "page": "biomes/catch/dist/catch-oasis.html",
                "summary": "The Catch's one inhabited oasis (~750 people, +1,000-1,379 m): Turpan-style spring hollow beneath the dead 111-terrace Hill arcology slope, Brotherhood of the Two Horns Guildhouse, Four-Tongue caravan lines, and the open Stair mouth of the sealed Theodiga bore with arcology divers' winch camp.",
                "stand_mode": "open",
                "tree_guild": "broadleaf",
                "grass_density": 0.44,
                "understory_density": 0.70,
                "landform": "mesa",
                "outcrop_density": 0.24,
                "host_export": "all",
                "box_center": [90, -340],
                "box_half": 560,
                "target_hint": [-35, 55],
            },
            {
                "id": "bitta",
                "name": "Oasis 4: Bitta — Bitter Alkali Seep, Ash Hearths & Soap Works",
                "page": "biomes/catch/dist/catch-oasis.html",
                "summary": "Brackish southern seep (+1,576 m, ~40 hands): alkaline water drinkable by beasts directly and boiled with tamarisk ash for people, qadad alkali-ash leach mill & olive-soap works, sunken boiling hearths, corduroy salt plankway, and potash keg stacks.",
                "stand_mode": "sparse_margin",
                "tree_guild": "acacia",
                "grass_density": 0.12,
                "understory_density": 0.34,
                "landform": "evaporite",
                "outcrop_density": 0.18,
                "host_export": "all",
                "box_center": [60, 740],
                "box_half": 260,
                "target_hint": [35, 680],
            },
            {
                "id": "lasso",
                "name": "Oasis 5: Lasso — Twins-Foot Perennial Braids & Freight Transfer Yard",
                "page": "biomes/catch/dist/catch-fan.html",
                "summary": "The last and sweetest water before the Twins (+1,509 m, ~100 people), kept jointly by Yuni's Merchants' Guild and Geomancers: cold mountain-foot spring channel, heavy juniper shear-legs crane yard where wide-footed Catch camels transfer freight onto Xanadui yaks and basalt-mules.",
                "stand_mode": "open",
                "tree_guild": "broadleaf",
                "grass_density": 0.32,
                "understory_density": 0.58,
                "landform": "pedestal",
                "outcrop_density": 0.28,
                "host_export": "all",
                "box_center": [-360, -1950],
                "box_half": 280,
                "target_hint": [-360, -1950],
            },
            {
                "id": "salt-al-ban",
                "name": "Salt al-Ban — Soda-Lake Strand & Pink Halite Pans",
                "page": "biomes/catch/dist/catch-lake.html",
                "summary": "Krator's great potash & alkali-salt field (+318-458 m): pink archaeal, teal and ochre terminal soda-lake shallows, concentric aragonite/trona strandlines, bunded rose-halite evaporite pans, saqiya salt-rake rig, brine-lamps, and Train of Jabal potash strings.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.02,
                "understory_density": 0.20,
                "landform": "evaporite",
                "outcrop_density": 0.14,
                "host_export": "all",
                "box_center": [720, 560],
                "box_half": 300,
                "target_hint": [760, 580],
            },
            {
                "id": "sand-sea",
                "name": "Sand Sea — Star Dunes, Seif Erg & Nebkha Channel",
                "page": "biomes/catch/dist/catch.html",
                "summary": "Heart of the Catch floor (~350-448 m, 16 mm rain): 110-160 m multi-arm star dunes and wind-aligned linear seif ridges, salt-cedar nebkha sand cones along a dead river channel, and a marching Four-Tongue Silk-Road camel caravan.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.16,
                "landform": "evaporite",
                "outcrop_density": 0.08,
                "host_export": "all",
                "box_center": [-280, 520],
                "box_half": 300,
                "target_hint": [-290, 560],
            },
            {
                "id": "white-dragon",
                "name": "White Dragon Mounds — Wind-Carved Yardangs & Storm Slot Refuge",
                "page": "biomes/catch/dist/catch-lake.html",
                "summary": "Lop-Nur wind-fluted lacustrine yardangs and castellated evaporite-strand mesas: tarred-canvas slot storm refuge with a century of caravan fire-scars, dry-stone windbreaks, and a stage out on the salt flat, the sheared wagon & taut harpoon cable aftermath of a sand ambush.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.16,
                "landform": "mesa",
                "outcrop_density": 0.22,
                "host_export": "all",
                "box_center": [-1150, -1250],
                "box_half": 300,
                "target_hint": [-1120, -1220],
            },
            {
                "id": "gills-candles",
                "name": "White Gills Hermitage — Brucite Pipe Field & Blue Candles",
                "page": "biomes/catch/dist/catch-gills-candles.html",
                "summary": "Lowest White Gills (+3,746 m, 1.00 atm) above the Catch floor: hundreds of bone-white brucite breath-pipes (Phlu), dry throats burning blue Qadal candle flames, History Monks' two cells cut into a fallen pipe & drill-core ring archive, Yuni Geomancers' capped gas-house, and caravans halting for lung salt.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.14,
                "landform": "gills",
                "outcrop_density": 0.18,
                "host_export": "all",
                "box_center": [0, -120],
                "box_half": 400,
                "target_hint": [-60, -180],
            },
            {
                "id": "gills",
                "name": "The White Gill — Live Brucite Ring Fissure & Limewood",
                "page": "biomes/catch/dist/catch-gills-candles.html",
                "summary": "Active White Gill ring fissure (+4,670 m, 0.89 atm) above Bitta's road: squat branching white brucite breath-pipes steaming on the libration out-breath, charging lime collars, bulging bellows pads, streaming breath-fringes, rolling tide beads, milky travertine salt-cup pools, and stubby lime-crusted Limewood trees along the caravan road.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.04,
                "understory_density": 0.18,
                "landform": "gills",
                "outcrop_density": 0.16,
                "host_export": "all",
                "box_center": [0, 620],
                "box_half": 360,
                "target_hint": [0, 680],
            },
            {
                "id": "gills-pass",
                "name": "The White Ladder — Twins Saddle Ice Pipes & Frost Jets",
                "page": "biomes/xanadu/dist/xanadu-gills.html",
                "view_name": "Ice pipes at the glacier's edge",
                "summary": "High White Ladder saddle crossing (+6,600-7,300 m, 0.70-0.64 atm) from Lasso toward Strongbow: Lasso's last condensate water in salt cups, caravan road with iron chains & stone cairns threading between Erebus-style fumarolic ice-cased pipes where the ring cracks of both Twins cones meet, and flashing frost jets with leeward rime fans above.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.08,
                "landform": "gills",
                "outcrop_density": 0.14,
                "host_export": "all",
                "box_half": 340,
            },
        ],
    },
    {
        "id": "clivobredos",
        "name": "Clivobredos",
        "source": "biomes/clivobredos",
        "default_station": "mouths",
        "region_note": "The Cliff Lungs (+529 to +3,120 m, 1.50 to 1.08 atm across the 3 km north-facing Southern Inner Wall scarp): coral-like right-handed clonal breathing flues banded by birth pressure (violet/teal -> sage -> ochre/rust/bone), driven by moist-adiabatic condensation (4-20 m3/day distilled Clivodeuos water & 290-1,160 kW dawn latent heat) and north-facing solar-chimney draw (standing noon cap-clouds & winter night cold-breath reversal), 24 strictly zero-glow breath-guild fungoids, 6-limbed flue-riders/ring-crawlers/mouth-maws, taboo left-handed Levtobredos mirror lungs, and Talovolci Cloud-Giant bredoladra lung-stairs, ropewalks & crest-well terraces.",
        "sky_preset": {"turbidity": 2.65, "mie": 0.0095, "hour": 11.8, "fog_density": 0.00016, "grass_tint": [0.36, 0.50, 0.24]},
        "stations": [
            {
                "id": "tin-flume",
                "name": "Gowld Bruk — Cassiterite Tin Sluice, Viaduct Pier & Lower Bells",
                "synthetic": "clivobredos_tin_flume",
                "summary": "The +740 m (1.46 atm, Af/Cfa) Talovolci-Voth border bench where the cassiterite-rich torrent Gowld Bruk braids past massive violet-teal Andemouthos intake bells and a moss-swallowed Ancient viaduct pier, with Talovolci placer-tin sluices, ship-timber flume mill, stamped tin pigs & Scinropos hawser reels.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.34,
                "understory_density": 0.16,
                "landform": "karst",
                "outcrop_density": 0.16,
            },
            {
                "id": "mariobredos",
                "name": "Mariobredos — Great-Mouth Crest Hamlet, Ropewalk & Fog-Fed Terraces",
                "synthetic": "clivobredos_mariobredos",
                "summary": "Talovolci Cloud-Giant crest-well hamlet (+3,120 m, 1.08 atm, Dfb/Dsb) clustered round Marios Bredos (a veteran 6.2 m-bore great mouth weeping 18.8 m3/day of warm distilled water): lung-stair watch-guardhouse, stone uelos aqueduct cistern, Scinropos lung-skin ropewalk, Combocacos comb-press house, stepped drystone Rinolinos-guttered crop terraces, and highland goats.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.38,
                "understory_density": 0.14,
                "landform": "karst",
                "outcrop_density": 0.14,
            },
            {
                "id": "bells",
                "name": "The Bells — Hyperjungle Scarp Foot & Intake Fringes",
                "synthetic": "clivobredos_bells",
                "summary": "Foot of the 3 km Wall inside the +529 m (1.50 atm, Af, 2,039 mm) hyperjungle canopy: 8-16 m violet-teal Andemouthos intake bells gaping north on lithophagic prop-holdfasts & crag-claw talons, 28 Siltovilos strainer fringes streaming inward on noon draw and outward with freezing mist on winter cold-breath nights, draft-horns, sump-sieve mats, and banking 6-limbed fang-gliders.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.42,
                "understory_density": 0.18,
                "landform": "karst",
                "outcrop_density": 0.16,
            },
            {
                "id": "husks",
                "name": "The Husks — Landslide Husk-Road, Regenerating Lungs & Levtonemetos Mirror Shrine",
                "synthetic": "clivobredos_husks",
                "summary": "Eastern megabreccia rock-avalanche chute (+2,380 m, 1.19 atm, Cfb/Dfb): dozens of split, pressure-banded dead huscos ring-drums digested by ochre Marvosamos felt and grazed by pale 6-limbed ring-crawlers, Stage 1-3 young pioneer lungs regrowing from the lower talus, and a taboo left-handed Levtobredos mirror lung crowned by a Talovolci Levtonemetos omen shrine and lurking mouth-maw.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.16,
                "understory_density": 0.12,
                "landform": "karst",
                "outcrop_density": 0.24,
            },
            {
                "id": "mouths",
                "name": "The Mouths — +3,001 m Paramo Lip, Cap-Clouds & Fall-Out Lawns",
                "synthetic": "clivobredos_mouths",
                "summary": "Rain-shadowed +3,001 m (1.10 atm, Dfb) E-W paramo lip plunging 1,850 m north into the diurnal cloud sea: rust-and-bone Uxomouthos mouths leaning SE downwind with wet black weeping collars, dug uelos karst-spring wells, standing noon cap-clouds, vivid green Gunglomagos hyperjungle-seedling fall-out lawns ringed by dew-coils, plume-chalices, plume-vanes & rime-scrolls, soaring 6-limbed flue-riders, and ambushing mouth-maws.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.30,
                "understory_density": 0.14,
                "landform": "karst",
                "outcrop_density": 0.16,
            },
            {
                "id": "stair",
                "name": "The Stair — Cloud-Belt Ravines, Bredoladra Lung-Stair & Husk Bridge",
                "synthetic": "clivobredos_stair",
                "summary": "Mid-face cloud-belt rain maximum (+2,023 m, 1.24 atm, Cfa, 3,529 mm) where all 24 native Lung species co-occur: right-handed spiral cloud forest climbing lower lung rings, walkable Talovolci bredoladra timber-and-Scinropos lung-stair with sphincter rest shelves, a fallen 8 m huscos dead-lung ravine bridge, and a walkable live bore lined with condenser-vela and 6-limbed ring-crawlers.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.36,
                "understory_density": 0.16,
                "landform": "karst",
                "outcrop_density": 0.16,
            },
        ],
    },
    {
        "id": "copperglacier",
        "name": "Copper Glacier",
        "source": "biomes/copperglacier",
        "default_station": "snout",
        "region_note": "High-altitude valley glacier grinding through porphyry-skarn copper ore bodies: blue seracs and malachite-azurite moraines.",
        "sky_preset": {"turbidity": 1.9, "mie": 0.004, "hour": 14.3, "fog_density": 0.00014, "grass_tint": [0.34, 0.44, 0.38]},
        "stations": [
            {
                "id": "azurite",
                "name": "Azurite & Malachite Skarn Outcrop",
                "page": "biomes/copperglacier/dist/copperglacier-azurite.html",
                "summary": "Glaciated copper-skarn bedrock polished into green malachite and deep-blue azurite mineral ribs.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.22,
                "landform": "copper_glacier",
            },
            {
                "id": "snout",
                "name": "Glacier Snout & Cuprite Moraine",
                "page": "biomes/copperglacier/dist/copperglacier.html",
                "summary": "Calving blue-ice glacier terminus, meltwater braided outwash, and copper-stained erratic boulders.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.26,
                "landform": "copper_glacier",
            },
            {
                "id": "pass",
                "name": "High Glacial Col & Trimline",
                "page": "biomes/copperglacier/dist/copperglacier-pass.html",
                "summary": "Frost-shattered arête and glacial trimline saddle with wind-scoured boulders and ice cornices.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.16,
                "landform": "copper_glacier",
            },
            {
                "id": "icefield",
                "name": "Upper Blue Icefield & Seracs",
                "page": "biomes/copperglacier/dist/copperglacier-icefield.html",
                "summary": "Crevassed accumulation zone of translucent blue ice seracs and wind-packed névé.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.08,
                "landform": "copper_glacier",
            },
        ],
    },
    {
        "id": "ebadlands",
        "name": "E Badlands",
        "source": "biomes/ebadlands",
        "default_station": "hoodoos",
        "region_note": "4.4 km vertical continent-edge staircase: Danakil acid-sulfur vents, polychrome Chinle badland gullies & toadstool hoodoos, cross-bedded Navajo slot escarpments, 5-step Grand Staircase Zion canyons with rock-cut Yuni cliff arcades, granite montane ponderosa/burn forests, and proglacial bristlecone tundra.",
        "sky_preset": {"turbidity": 3.1, "mie": 0.010, "hour": 15.8, "fog_density": 0.00014, "grass_tint": [0.54, 0.50, 0.30]},
        "stations": [
            {
                "id": "waste",
                "name": "Danakil Sulphur Vents & Polychrome Badland Margin",
                "page": "biomes/ebadlands/dist/ebadlands-waste.html",
                "summary": "Hydrothermal Danakil acid-emerald/sulfur pools and 3-7 m sulfur chimneys colliding directly against 62 m dissected polychrome Chinle badland gullies, heat shimmer, sulfur-cutter barrows, and Geomancer survey lizards.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.04,
                "understory_density": 0.24,
                "landform": "evaporite",
                "host_export": "all",
                "box_center": [-1440, -1440],
                "box_half": 280,
                "target_hint": [-1565, -1580],
            },
            {
                "id": "hoodoos",
                "name": "Painted Chinle Badlands & Caprock Toadstool Hoodoos",
                "page": "biomes/ebadlands/dist/ebadlands.html",
                "summary": "68 m polychrome bentonite-and-marl badland mounds (cream, ochre, rose, maroon, lavender, sage) scored by fall-line erosion rills, crowned by waisted caprock toadstool hoodoos, sand devils, cliff pronghorn, and desert coyotes.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.08,
                "understory_density": 0.32,
                "landform": "hoodoo",
                "host_export": "all",
                "box_center": [-1460, 720],
                "box_half": 280,
                "target_hint": [-1410, 675],
            },
            {
                "id": "slot-escarpment",
                "name": "First Step Escarpment, Slickrock Domes & Dry Slot Canyon",
                "page": "biomes/ebadlands/dist/ebadlands-waste.html",
                "summary": "230 m cross-bedded First Step sandstone escarpment incised by a 120 m-deep shaded dry slot canyon, flanked by Navajo slickrock domes, dark desert-varnish ventifact reg, Yuni qanat shafts, vaulted sabil cistern, and Bactrian camel wagons.",
                "stand_mode": "sparse_margin",
                "tree_guild": "subalpine_gnarled",
                "grass_density": 0.14,
                "understory_density": 0.42,
                "landform": "mesa",
                "host_export": "all",
                "box_center": [1520, -640],
                "box_half": 280,
                "target_hint": [1610, -658],
            },
            {
                "id": "canyons",
                "name": "Grand Staircase Zion Narrows, Cliff Arcade & Hanging Gardens",
                "page": "biomes/ebadlands/dist/ebadlands-canyons.html",
                "summary": "110 m 3rd-Step Grand Staircase sandstone canyon walls streaked with dark desert varnish, rock-cut 8-bay Yuni pointed-arch cliff colonnade, seep-line maidenhair-fern hanging gardens, Fremont cottonwoods, canyon maples, bighorn sheep, and carrion condors.",
                "stand_mode": "open",
                "tree_guild": "broadleaf",
                "grass_density": 0.34,
                "understory_density": 0.68,
                "landform": "hoodoo",
                "host_export": "all",
                "box_center": [420, 165],
                "box_half": 280,
                "target_hint": [320, 155],
            },
            {
                "id": "montane",
                "name": "Granite Montane Ponderosa, Quaking Aspen & Burn-Scar Ecotone",
                "page": "biomes/ebadlands/dist/ebadlands-montane.html",
                "summary": "3,630 m jointed granite batholith stream bench where orange-bark ponderosa pines and white-bark quaking aspen clones meet a silver-snag wildfire burn scar flushed with magenta fireweed, mule deer, badland cougars, and a Yuni Ranger stone watch-post.",
                "stand_mode": "open",
                "tree_guild": "subalpine_gnarled",
                "grass_density": 0.48,
                "understory_density": 0.72,
                "landform": "tor",
                "host_export": "all",
                "box_center": [-80, -680],
                "box_half": 280,
                "target_hint": [40, -760],
            },
            {
                "id": "tundra",
                "name": "Bristlecone Treeline, Sorted-Stone Tundra & Valley Glacier Snout",
                "page": "biomes/ebadlands/dist/ebadlands-tundra.html",
                "summary": "4,850 m periglacial U-valley straddling the crevassed valley glacier snout with scalloped blue-ice cave portal, 18 m granite terminal moraine, milky turquoise rock-flour proglacial lake, sorted-stone polygons, and 5,000-yr strip-bark bristlecone pines.",
                "stand_mode": "sparse_margin",
                "tree_guild": "subalpine_gnarled",
                "grass_density": 0.28,
                "understory_density": 0.56,
                "landform": "tor",
                "host_export": "all",
                "box_center": [740, 120],
                "box_half": 280,
                "target_hint": [885, 122],
            },
        ],
    },
    {
        # The eastern highlands (biomes/ehighlands, PLAN-STATIONS.md): the Inner Wall's dry lee (station 1), the wet face's
        # climb from cloud forest to krummholz (stations 2, 5, 6, 4), the Lesser Throne's caldera (3) and the Tiguantin
        # cloud-terraces at Tiguantin Viejo's pin (7). Ported for the plateau's Godot builds (Guari, Tiguantin Viejo).
        # A faithful port: "host_export": "all" carries the stations' own rock columns, terraces and ruins (PRE_EXPORT_PATCH_JS),
        # and a low "outcrop_density" and sward keep the testbed's crags and grass from overdrawing what the pages draw.
        "id": "ehighlands",
        "name": "E Highlands",
        "source": "biomes/ehighlands",
        "default_station": "plateau",
        "region_note": "The eastern Inner Wall: a cold dry puna on the crest's lee, a wet face climbing from cloud forest to krummholz, the Lesser Throne's caldera, and the Tiguantin cloud-terraces; every plant leans toward the giant.",
        "sky_preset": {"turbidity": 2.0, "mie": 0.007, "hour": 14.6, "fog_density": 0.00022, "grass_tint": [0.52, 0.52, 0.30]},
        "stations": [
            {
                "id": "plateau",
                "name": "Dry Puna Plateau & Glass Towers",
                "page": "biomes/ehighlands/dist/ehighlands.html",
                "summary": "The crest's lee at 4.97 km and 0.86 atm: tussock puna, poured cushions over boulders, woolbacks, hoar cereus and glass towers leaning to the giant; a bog and a gully cliff hung with tower honey.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.34,
                "understory_density": 0.46,
                "landform": "breccia",
                "outcrop_density": 0.15,
                "host_export": "all",
            },
            {
                "id": "face",
                "name": "Cloud-Forest Foot & Slump Benches",
                "page": "biomes/ehighlands/dist/ehighlands-face.html",
                "summary": "The wet face's foot at 1.05-1.95 km: combed laurels heavy with moss and epiphyte gardens, the giant's tree ferns, sag ponds and three falls in slot gorges under the standing cloud bank.",
                "stand_mode": "climax",
                "tree_guild": "broadleaf",
                "grass_density": 0.18,
                "understory_density": 0.96,
                "landform": "breccia",
                "outcrop_density": 0.30,
                "host_export": "all",
            },
            {
                "id": "mixed",
                "name": "Combed Beech Belt & Cloud-Bank Top",
                "page": "biomes/ehighlands/dist/ehighlands-mixed.html",
                "summary": "The face at 2.35-2.85 km: combed southern beeches in flat tiers, the last laurels and tree ferns at the foot and the first firs at the top, two slump benches.",
                "stand_mode": "climax",
                "tree_guild": "broadleaf",
                "grass_density": 0.18,
                "understory_density": 0.88,
                "landform": "breccia",
                "outcrop_density": 0.30,
                "host_export": "all",
            },
            {
                "id": "montane",
                "name": "Montane Fir & Beech Patchwork",
                "page": "biomes/ehighlands/dist/ehighlands-montane.html",
                "summary": "The face at 3.1-3.6 km: combed fir and beech stands in a patchwork, the firs gaining with height, rocky ribs and the stream falling at its scarp.",
                "stand_mode": "climax",
                "tree_guild": "conifer",
                "grass_density": 0.22,
                "understory_density": 0.78,
                "landform": "breccia",
                "outcrop_density": 0.30,
                "host_export": "all",
            },
            {
                "id": "treeline",
                "name": "Treeline Krummholz & Crest Tarn",
                "page": "biomes/ehighlands/dist/ehighlands-treeline.html",
                "summary": "The face at 4.56-5.12 km: combed firs upright, then flagged, then krummholz mats stretched toward the giant; ragbark gullies, an avalanche-chute meadow, a tarn under the crest.",
                "stand_mode": "sparse_margin",
                "tree_guild": "subalpine_gnarled",
                "grass_density": 0.40,
                "understory_density": 0.56,
                "landform": "breccia",
                "outcrop_density": 0.40,
                "host_export": "all",
            },
            {
                "id": "lesser",
                "name": "Lesser Throne Caldera & Fumarole Oases",
                "page": "biomes/ehighlands/dist/ehighlands-lesser.html",
                "summary": "The summit caldera at 6.1-6.9 km: ash, pumice and young lava, a cinder cone, steaming fumaroles ringed by the kit's hardiest plants, a frozen acid lake and the skylight of the buried archive's tube.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.10,
                "landform": "basalt",
                "outcrop_density": 0.30,
                "host_export": "all",
                # the young cone (stations/lesser/46-host-land.js CONE): its throat and fumaroles with their oases; unhinted, the
                # box fell on the high rim's bare ash (0 items)
                "target_hint": [260.0, 140.0],
            },
            {
                "id": "tiguantin",
                "name": "Tiguantin Cloud-Terraces & Archive Tube",
                "page": "biomes/ehighlands/dist/ehighlands-tiguantin.html",
                "summary": "Tiguantin Viejo's pin at ~2.48 km: the History Monks' ruined terraces on the gully's flank, the Lesser Throne's burial sheet, cloud forest and beeches, the tube's skylight over the First Monastery's vault.",
                "stand_mode": "climax",
                "tree_guild": "broadleaf",
                "grass_density": 0.20,
                "understory_density": 0.86,
                "landform": "breccia",
                "outcrop_density": 0.40,
                "host_export": "all",
            },
        ],
    },
    {
        "id": "eastabyss",
        "name": "East Abyss",
        "source": "biomes/eastabyss",
        "default_station": "chasm",
        "region_note": "Deep -1,600 to -2,474 m fault-trough graben under dense 1.96-2.18 atm air: 100 m Palaeozoic lycopsid coal-swamps, crimson archaeal brine lakes & aragonite/halite sabkhas, braided terminal deltas & hot-brine naphtha seeps, clay-ant spire abyssal savannas, 360 m step-fault benches, and a 50/50 terrestrial + dense-air xeno-fauna guild.",
        "sky_preset": {"turbidity": 3.5, "mie": 0.013, "hour": 15.6, "fog_density": 0.00017, "grass_tint": [0.54, 0.50, 0.28]},
        "stations": [
            {
                "id": "chasm",
                "name": "Coal-Swamp Shelf Foot, 100 m Scale-Trees & Girder Ruin",
                "page": "biomes/eastabyss/dist/eastabyss.html",
                "summary": "Dense 1.96 atm coal-swamp shelf foot: 100 m iridescent-bark sky scale-trees, seal-trees, prop-rooted cordaites, giant Calamites pipe-reeds, 3-colour clubmoss cushions, ruined Ancient Girder test-tower, marsh striders, Meganeura dragonflies, and abyssal monitor saurians.",
                "stand_mode": "climax",
                "tree_guild": "broadleaf",
                "grass_density": 0.44,
                "understory_density": 0.86,
                "landform": "breccia",
                "host_export": "all",
                "box_center": [2360, -240],
                "box_half": 280,
                "target_hint": [2540, -390],
            },
            {
                "id": "delta-sabkha",
                "name": "Braided Terminal Delta, Red Brine Plume & Hot Naphtha Seeps",
                "page": "biomes/eastabyss/dist/eastabyss.html",
                "summary": "Three-channel terminal river delta projecting grey-green silt plumes into crimson archaeal brine (-1,920 m, 2.04 atm), flanked by white aragonite tufa steps, rose-halite sabkha polygons, steaming 78 degC hot-brine & Geomancer naphtha seeps, Calamophyton palms, totora reed-cutters, water-buffalo, flamingos, and giant brine crabs.",
                "stand_mode": "open",
                "tree_guild": "palm",
                "grass_density": 0.24,
                "understory_density": 0.54,
                "landform": "evaporite",
                "host_export": "all",
                "box_center": [920, 390],
                "box_half": 280,
                "target_hint": [810, 310],
            },
            {
                "id": "lakes",
                "name": "Crimson Archaeal Brine Lakes & Rose-Halite Evaporite Strand",
                "page": "biomes/eastabyss/dist/eastabyss-lakes.html",
                "summary": "Hypersaline -2,350 m red archaeal brine shore (2.15 atm, +38 degC): concentric aragonite-trona strand benches, blistered rose-halite thrust polygons, heat shimmer, inferior mirage, pale halite sand devils, shoreline lycopsids & water-palms, wading flamingo colonies, frilled salt-lizards, giant brine crabs, and 6-limbed dune-runners.",
                "stand_mode": "sparse_margin",
                "tree_guild": "palm",
                "grass_density": 0.08,
                "understory_density": 0.30,
                "landform": "evaporite",
                "host_export": "all",
                "box_center": [-160, -180],
                "box_half": 280,
                "target_hint": [-40, -120],
            },
            {
                "id": "savanna-belt",
                "name": "Dense-Air Floor Savanna, Clay-Ant Spires & Purple Vain Burns",
                "page": "biomes/abyssal-savannah/dist/abyssal-savannah-belt.html",
                "summary": "2.03 atm XV floor savanna (-1,880 m): tiered fire-charred cork-bark umbrella trees, rope araucarias, 3 m golden thatch grass, 5-14 m fluted clay-ant spire mounds, high-pO2 burn scars flushed with purple vain fronds & scarlet emberlilies, and a 50/50 guild of abyssal saiga, marsh emus, hyenas, towering 6-limbed dunewalkers, and rim gliders.",
                "stand_mode": "open",
                "tree_guild": "acacia",
                "grass_density": 0.68,
                "understory_density": 0.74,
                "landform": "hoodoo",
                "host_export": "all",
                "box_center": [560, -280],
                "box_half": 280,
                "target_hint": [620, -240],
            },
            {
                "id": "bench",
                "name": "360 m Step-Fault Caprock Scarp, Ravine & Stub-Lycopsid Bench",
                "page": "biomes/abyssal-savannah/dist/abyssal-savannah-bench.html",
                "summary": "Hanging -280 m BSh fault terrace (1.66 atm) beneath a 360 m two-tier stratified redbed caprock escarpment & ravine fan: unbranched Pleuromeia stub-lycopsid colonies, fire-blackened salt cycads, umbrella acacias, exfoliated granite kopjes, 6-limbed rim gliders, brine-flat onagers, and an Outlands lizard-pack trail.",
                "stand_mode": "sparse_margin",
                "tree_guild": "acacia",
                "grass_density": 0.32,
                "understory_density": 0.56,
                "landform": "mesa",
                "host_export": "all",
                "box_center": [-940, -140],
                "box_half": 280,
                "target_hint": [-880, -100],
            },
        ],
    },
    {
        "id": "batteredisle",
        "name": "Battered Isle",
        "source": "biomes/batteredisle",
        "default_station": "cove",
        "region_note": "Worn skeletal core of an extinct cinder cone off the Tsunami Coast: WNW megatsunami rampart, radial feeder-dike ribs, palagonite sea-arches, leeward kelp coves and an exhumed olivine-basalt neck.",
        "sky_preset": {"turbidity": 3.0, "mie": 0.016, "hour": 15.2, "fog_density": 0.00026, "grass_tint": [0.40, 0.54, 0.30]},
        "stations": [
            {
                "id": "cove",
                "name": "Breached Scoria Cove & Palagonite Arches",
                "page": "biomes/batteredisle/dist/batteredisle.html",
                "summary": "Leeward breached crater cove (portcove) under the port rim: palagonite sea-arches, the upturned coal collar, tuff-contact springs and a kelp anchorage.",
                "stand_mode": "open",
                "tree_guild": "broadleaf",
                "grass_density": 0.58,
                "understory_density": 0.74,
                "landform": "breccia",
            },
            {
                "id": "plug",
                "name": "Exhumed Olivine-Basalt Neck & Dike Hogbacks",
                "page": "biomes/batteredisle/dist/batteredisle-plug.html",
                "summary": "The +868.8 m columnar basalt volcanic neck, radial feeder-dike hogbacks, garnierite seams and nickel-hyperaccumulator scrub.",
                "stand_mode": "sparse_margin",
                "tree_guild": "subalpine_gnarled",
                "grass_density": 0.30,
                "understory_density": 0.46,
                "landform": "basalt",
            },
            {
                "id": "rampart",
                "name": "WNW Megatsunami Rampart & Blowhole Sea-Caves",
                "page": "biomes/batteredisle/dist/batteredisle-rampart.html",
                "summary": "Wave-planed scoria and basalt bench below a +56 m trimline, offshore dike sea-stacks and pneumatic blowhole caves; salt-sheared scrub.",
                "stand_mode": "sparse_margin",
                "tree_guild": "subalpine_gnarled",
                "grass_density": 0.36,
                "understory_density": 0.40,
                "landform": "basalt",
            },
            {
                "id": "strait",
                "name": "Leeward Shroudhills Strait & Wrack Rookeries",
                "page": "biomes/batteredisle/dist/batteredisle-strait.html",
                "summary": "Sheltered tidal sound toward Shroudhills: shingle pocket coves, intertidal stormwrack beds, coconut strands and rookery cliffs on the coal collar.",
                "stand_mode": "open",
                "tree_guild": "palm",
                "grass_density": 0.52,
                "understory_density": 0.66,
                "landform": "mesa",
            },
        ],
    },
    {
        "id": "firebliss",
        "name": "Firebliss Range",
        "source": "biomes/firebliss",
        "default_station": "vale",
        "region_note": "Geothermal alpine range with obsidian glassfields, fumarolic glens, volcanic mons, and warm eastern valley passes.",
        "sky_preset": {"turbidity": 3.1, "mie": 0.012, "hour": 14.8, "fog_density": 0.00024, "grass_tint": [0.42, 0.56, 0.28]},
        "stations": [
            {
                "id": "east",
                "name": "Eastern Geothermal Valleys & Sinter Passes",
                "page": "biomes/firebliss/dist/firebliss-east.html",
                "summary": "Connected warm geothermal eastern valleys ringed by volcanic rims and birch-alder meadows.",
                "stand_mode": "open",
                "tree_guild": "broadleaf",
                "grass_density": 0.74,
                "understory_density": 0.80,
                "landform": "hydrothermal",
            },
            {
                "id": "glen",
                "name": "Fumarolic Glen & Climax Grove",
                "page": "biomes/firebliss/dist/firebliss-glen.html",
                "summary": "Sheltered steam-warmed glen with lush closed-canopy gallery woods and hot-spring sedge swards.",
                "stand_mode": "climax",
                "tree_guild": "broadleaf",
                "grass_density": 0.84,
                "understory_density": 0.90,
                "landform": "hydrothermal",
            },
            {
                "id": "mons",
                "name": "Firebliss Mons & Alpine Caldera",
                "page": "biomes/firebliss/dist/firebliss-mons.html",
                "summary": "High volcanic mons flank of jagged basalt crags, windswept ash saddles, and sparse krummholz.",
                "stand_mode": "sparse_margin",
                "tree_guild": "subalpine_gnarled",
                "grass_density": 0.16,
                "understory_density": 0.34,
                "landform": "basalt",
            },
            {
                "id": "vale",
                "name": "Firebliss Vale & Hot-Spring Steppe",
                "page": "biomes/firebliss/dist/firebliss.html",
                "summary": "Main warm montane valley with conifer stands, travertine terraces, and steaming meltwater streams.",
                "stand_mode": "open",
                "tree_guild": "conifer",
                "grass_density": 0.64,
                "understory_density": 0.72,
                "landform": "hydrothermal",
            },
            {
                "id": "glass",
                "name": "South Glass — Obsidian Pancake Dome & Basal Hot Springs",
                "page": "biomes/firebliss/dist/firebliss-glass.html",
                "view_name": "South Glass (an obsidian pancake dome)",
                "box_half": 280,
                "host_export": "all",
                "summary": "Vitreous rhyolite-obsidian pancake dome extruded onto the southern Firebliss floor: fractured volcanic glass coulee margins, steaming pressure-ridge cracks, and warm mat-banded springs along the basal contact.",
                "stand_mode": "sparse_margin",
                "tree_guild": "subalpine_gnarled",
                "grass_density": 0.24,
                "understory_density": 0.42,
                "landform": "hydrothermal",
            },
        ],
    },
    {
        "id": "galvanic",
        "name": "Galvanic",
        "source": "biomes/galvanic",
        "default_station": "strand",
        "region_note": "The Rift Battery (-2,599 m, 2.21 atm, +36 degC): terminal-sea sulfide muds oxidising into pH 2 wine-red acid streams, orange schwertmannite terraces, hot metal brine craters, and 18 zero-emissive electro-trophic native species living on the pyrite-sphalerite galvanic couple.",
        "sky_preset": {"turbidity": 3.6, "mie": 0.016, "hour": 14.6, "fog_density": 0.00024, "grass_tint": [0.46, 0.34, 0.18]},
        "stations": [
            {
                "id": "deep",
                "name": "The Deep — Hot Brine Crater & Relict Black-Smoker Chimneys",
                "page": "biomes/galvanic/dist/galvanic-deep.html",
                "summary": "Submarine-relict 60 degC anoxic metal-brine crater ringed by a 4-band mineral bathtub shelf, 16 dead galvanic sulfide chimneys, cathode towers, and terraced acid inflow streams. Strictly zero glow.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.0,
                "landform": "gills",
                "outcrop_density": 0.22,
                "host_export": "all",
            },
            {
                "id": "gossan",
                "name": "The Gossan Hills — Iron-Hat Rib & Water-Table Seeps",
                "page": "biomes/galvanic/dist/galvanic-gossan.html",
                "target_hint": [10.0, 410.0],
                "summary": "Sato-and-Mooney geobattery hillside (-2,173 m, 2.10 atm): barren leached rust-red iron-hat gossan rib above the seasonal water table, pH 2 turgite seep collars at the redox toe, store-jar flood flats, and Rift savanna trees past the zinc-toxicity line.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.0,
                "landform": "mesa",
                "outcrop_density": 0.28,
                "host_export": "all",
            },
            {
                "id": "strand",
                "name": "The Gossan Strand & Ochre Terraces",
                "page": "biomes/galvanic/dist/galvanic.html",
                "target_hint": [-120.0, -180.0],
                "summary": "Terminal-sea sulfide strand cut by wine-red pH 2 acid streams laying orange iron rimstone terraces: yellow sulfur runners, printed-circuit wire crusts, brass masts, millennial peacock-tarnished cell reefs, and mixed-valence store jars.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.0,
                "landform": "hydrothermal",
                "outcrop_density": 0.24,
                "host_export": "all",
            },
        ],
    },
    {
        "id": "geyser",
        "name": "Geyser",
        "source": "biomes/geyser",
        "default_station": "steampits",
        "region_note": "Planetary geothermal geyser fields spanning Krator's full barometric boiling curve (88 degC at 0.64 atm glacier flank to 121 degC at 2.03 atm Korona trench): the 1.90 atm Steampits hyperjungle geyser basin & travertine Stair, Boiling Bay phreatic cove & Hykkousoi galleys, wind-turning black-sail Still-Tree rings, Korona's multi-chemistry ring-fault trench, lodgepole & bobby-sock mountain geyser basin, El Tatio high-puna borate geysers, and Xanadu Wall Erebus fumarolic ice towers & blue-ice caves.",
        "sky_preset": {"turbidity": 3.05, "mie": 0.0125, "hour": 15.25, "fog_density": 0.00022, "grass_tint": [0.28, 0.52, 0.24]},
        "stations": [
            {
                "id": "cove",
                "name": "Boiling Bay Phreatic Cove, Lime Stair & Hykkousoi Galleys",
                "page": "biomes/geyser/dist/geyser-cove.html",
                "view_name": "The Kettle Horn",
                "box_half": 300,
                "host_export": "all",
                "summary": "Breached 1.93 atm phreatic explosion crater on the northern Ring Sea shore (119.4 degC boiling): littoral Kettle Horn & Bay Fountain geysers, submarine boiling-bay vents & turquoise silica plumes, 30-pool CaCO3 Lime Stair travertine cascades, black tibasalt dike crusted with yellow native sulphur chimneys, and moored Hykkousoi Scroll-Sail Galleys.",
                "stand_mode": "open",
                "tree_guild": "palm",
                "grass_density": 0.52,
                "understory_density": 0.78,
                "landform": "hydrothermal",
            },
            {
                "id": "puna",
                "name": "El Tatio High-Altiplano Geyser Field, Borate Crust & Yareta",
                "page": "biomes/geyser/dist/geyser-puna.html",
                "view_name": "The Kettle of Dawn",
                "box_half": 260,
                "host_export": "all",
                "summary": "High-desert +3,896 m altiplano geyser basin (0.98 atm, ET, 0 degC mean, 99.4 degC boiling): billowing cold-air steam columns over spouting geyserite cones, orange-and-black cyanobacterial run-off crusts, white borate & salt flats, golden ichu bunchgrass & emerald yareta cushions on warm margins, and hardy highland terrestrial fauna.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.20,
                "understory_density": 0.34,
                "landform": "hydrothermal",
            },
            {
                "id": "corona",
                "name": "Korona Ring-Fault Trench Geysers & Chemical Quilt",
                "page": "biomes/geyser/dist/geyser-corona.html",
                "view_name": "The Plume's Throat",
                "box_half": 300,
                "host_export": "all",
                "summary": "Active mantle-plume ring-fault trench inside 2.03 atm hypertropic jungle (-1,892 m, +36 degC, 121 degC superheated boiling): 24 m fault scarp, violent 25-75 m cone & fountain geysers, multi-chemistry spring quilt (sulphur-gold, ferric-iron, copper-verdigris, opaline-silica), silica-drowned snags, giant colony spiders, and dense-air arthropods.",
                "stand_mode": "climax",
                "tree_guild": "rainforest",
                "grass_density": 0.68,
                "understory_density": 0.88,
                "landform": "hydrothermal",
            },
            {
                "id": "basin",
                "name": "Mountain Forest Geyser Basin, Lodgepoles & Bobby-Sock Pines",
                "page": "biomes/geyser/dist/geyser-basin.html",
                "view_name": "The Lodge Geyser",
                "box_half": 280,
                "host_export": "all",
                "summary": "Yellowstone-and-Kamchatka montane shelf geyser basin (+3,249 m, 1.07 atm, Dwc, 101.9 degC boiling): 5-stage lodgepole pine forest framing an erupting sinter geyser shelf, white silica-mineralized bobby-sock ghost pine stands, 30 m prismatic spring, steaming panic-grass meadows, and montane wildlife.",
                "stand_mode": "open",
                "tree_guild": "conifer",
                "grass_density": 0.58,
                "understory_density": 0.68,
                "landform": "hydrothermal",
            },
            {
                "id": "steampits",
                "name": "Steampits Geyser Basin, Prismatic Springs & Travertine Stair",
                "page": "biomes/geyser/dist/geyser.html",
                "view_name": "The Old Kettle erupting",
                "box_half": 300,
                "host_export": "all",
                "summary": "1.90 atm Steampits showcase basin walled in by 400 m hyperjungle (-1,440 m, 118.9 degC boiling): erupting Old Kettle & Grandmother geyser cones, Grand Prismatic sapphire-to-orange bacterial-mat hot springs, Pamukkale-style white travertine Stair pools stepping to the Ring Sea, stilt pandans, thermal kanuka, opaline Glass Cane, and Steam Combs.",
                "stand_mode": "open",
                "tree_guild": "rainforest",
                "grass_density": 0.66,
                "understory_density": 0.86,
                "landform": "hydrothermal",
            },
            {
                "id": "stills",
                "name": "Steampits Still-Tree Rings, Black Sails & Glass Stills",
                "page": "biomes/geyser/dist/geyser-stills.html",
                "view_name": "The Old Kettle's ring",
                "box_half": 280,
                "host_export": "all",
                "summary": "Hearths Station 6 in the 1.90 atm Steampits geyser basin: 15-30 m heat-pipe Still Trees with 4-6 tiers of wind-and-sun-turning charcoal-black three-fan sails ringing every boiling spring & geyser spray-line, white silicified Glass Stills by cooled vents, scald spray-mats, and run-off Sail Cups.",
                "stand_mode": "open",
                "tree_guild": "rainforest",
                "grass_density": 0.62,
                "understory_density": 0.84,
                "landform": "hydrothermal",
            },
            {
                "id": "ice",
                "name": "Xanadu Wall Erebus Fumarolic Ice Towers & Meltwater Caves",
                "page": "biomes/geyser/dist/geyser-ice.html",
                "view_name": "Ice towers",
                "box_half": 280,
                "host_export": "all",
                "summary": "Glaciated +7,385 m flank vent on Xanadu's SE Wall (0.64 atm, HF, -21 degC, 88.0 degC boiling): warm volcanic-ash hollow melted 14 m into the glacier icefield beneath a blue-white ice cliff, hollow 6-11 m Mount Erebus fumarolic rime-ice chimneys venting steam, glowing internal-blue meltwater ice-cave portals, and steaming 88 degC pools.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.0,
                "landform": "opal_glacier",
            },
        ],
    },
    {
        "id": "godshearth",
        "name": "God's Hearth",
        "source": "biomes/godshearth",
        "default_station": "prismbasin",
        "region_note": "Climax Alien-Yellowstone super-caldera: Grand Prismatic boiling sapphire springs, Pele's-Amber glass-bead shores & stratified ring-fault walls, Mammoth travertine rimstone terraces, obsidian-pancake coulees, and 5-stage 10-22 m Climax Caldera & Cathedral Organ-Hearth forests.",
        "sky_preset": {"turbidity": 2.4, "mie": 0.009, "hour": 15.2, "fog_density": 0.00018, "grass_tint": [0.46, 0.50, 0.26]},
        "stations": [
            {
                "id": "prismbasin",
                "name": "Grand Prismatic Spring & Hot Lake",
                "page": "biomes/godshearth/dist/godshearth.html",
                "target_hint": [-72.0, 156.0],
                "summary": "Steaming Grand Prismatic boiling sapphire spring ringed by dendritic orange-gold bacterial mats, Boil Cups, Brimstone-Lilies, Pele's-Amber shore, and Climax Hearths.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.28,
                "landform": "hydrothermal",
            },
            {
                "id": "ventgrove",
                "name": "Climax Cathedral Hearth Forest & Solfatara",
                "page": "biomes/godshearth/dist/godshearth-climaxgrove.html",
                "target_hint": [72.0, 64.0],
                "summary": "Merged 25-60 degC solfatara fissures supporting a continuous 5-stage Climax Caldera & Multi-Pipe Cathedral Organ-Hearth forest, obsidian-pancake coulees, and Bobby-Sock ghost rings.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.28,
                "understory_density": 0.36,
                "landform": "hydrothermal",
            },
            {
                "id": "amberheadwall",
                "name": "Pele's-Amber Ring-Fault Headwall & Plunge Pools",
                "page": "biomes/godshearth/dist/godshearth-amberheadwall.html",
                "target_hint": [0.0, -144.0],
                "summary": "Towering black titanium-basalt collapse scarp striped with blazing Pele's-Amber volcanic glass-bead strata, glacial meltwater waterfall, steaming cliff-foot pools, and ring-fault Climax Hearths.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.24,
                "understory_density": 0.34,
                "landform": "hydrothermal",
            },
            {
                "id": "terraces",
                "name": "Mammoth Sinter & Jade-Iron Rimstone Terraces",
                "page": "biomes/godshearth/dist/godshearth.html",
                "target_hint": [-156.0, 556.0],
                "summary": "Eighteen scalloped multi-lobed travertine & opaline geyserite rimstone basins cascading into the steaming turquoise hot lake, colonized by Boil-Cup reef chalices.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.22,
                "landform": "hydrothermal",
            },
            {
                "id": "xanaduspill",
                "name": "Spillway Breach Gorge & Mud-Cauldron Cataract",
                "page": "biomes/godshearth/dist/godshearth-xanaduspill.html",
                "target_hint": [24.0, -32.0],
                "summary": "Incised outlet gorge cut through tibasalt & Pele's-Amber strata toward the Vale of Xanadu, with 6 stepped emerald hydrothermal pools, bubbling acid mud-cauldrons, and gorge-bench Climax Hearths.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.26,
                "understory_density": 0.34,
                "landform": "hydrothermal",
            },
        ],
    },
    {
        "id": "godstep",
        "name": "Godstep",
        "source": "biomes/godstep",
        "default_station": "bench",
        "region_note": "Monumental flood-basalt stair-step plateau: columnar palisades, tussock steppe terraces, incised lava rilles, and warm hearths.",
        "sky_preset": {"turbidity": 2.4, "mie": 0.007, "hour": 15.1, "fog_density": 0.00016, "grass_tint": [0.42, 0.54, 0.28]},
        "stations": [
            {
                "id": "wall",
                "name": "Great Step Scarp & Talus Apron",
                "page": "biomes/godstep/dist/godstep-wall.html",
                "summary": "Columnar flood-basalt cliff face, coarse block-talus apron, and wind-bent cliff-foot trees.",
                "stand_mode": "sparse_margin",
                "tree_guild": "subalpine_gnarled",
                "grass_density": 0.46,
                "understory_density": 0.62,
                "landform": "basalt",
            },
            {
                "id": "rille",
                "name": "Incised Lava Rille & Gallery Woods",
                "page": "biomes/godstep/dist/godstep-rille.html",
                "summary": "Collapsed basaltic rille channel sheltering multi-stage riparian broadleaf woods and lush turf.",
                "stand_mode": "open",
                "tree_guild": "broadleaf",
                "grass_density": 0.74,
                "understory_density": 0.80,
                "landform": "basalt",
            },
            {
                "id": "redlands",
                "name": "Laterite Redlands & Escarpment",
                "page": "biomes/godstep/dist/godstep-redlands.html",
                "summary": "Weathered iron-rich red bole paleosols between basalt flows with open savanna woodland.",
                "stand_mode": "open",
                "tree_guild": "acacia",
                "grass_density": 0.56,
                "understory_density": 0.66,
                "landform": "mesa",
            },
            {
                "id": "bench",
                "name": "Stepped Basalt Terrace & Steppe",
                "page": "biomes/godstep/dist/godstep.html",
                "summary": "Wind-swept flood-basalt terrace carpeted in golden-green tussock sward and scattered multi-age groves.",
                "stand_mode": "open",
                "tree_guild": "subalpine_gnarled",
                "grass_density": 0.86,
                "understory_density": 0.74,
                "landform": "basalt",
            },
            {
                "id": "hearths",
                "name": "Warm Hearth Vents & Sedge Oasis",
                "page": "biomes/godstep/dist/godstep-hearths.html",
                "summary": "Geothermal spring hollow on the basalt step supporting dense sedges, ferns, and multi-age trees.",
                "stand_mode": "open",
                "tree_guild": "broadleaf",
                "grass_density": 0.78,
                "understory_density": 0.82,
                "landform": "hydrothermal",
            },
        ],
    },
    {
        "id": "godthrone",
        "name": "Godthrone",
        "source": "biomes/godthrone",
        "default_station": "summit",
        "region_note": "Planetary shield-stratovolcano towering into the tropopause: black basalt palisades, fumarole crusts, lava tubes, and pioneer flanks.",
        "sky_preset": {"turbidity": 2.1, "mie": 0.008, "hour": 15.4, "fog_density": 0.00018, "grass_tint": [0.42, 0.46, 0.28]},
        "stations": [
            {
                "id": "blood",
                "name": "Blood-Iron Fumaroles & Oxide Crust",
                "page": "biomes/godthrone/dist/godthrone-blood.html",
                "summary": "Hematite-and-jarosite stained fumarole field with steaming vents and jagged scoria crags.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.16,
                "landform": "basalt",
            },
            {
                "id": "summit",
                "name": "Caldera Summit & Ash Cone",
                "page": "biomes/godthrone/dist/godthrone.html",
                "summary": "Barren high-altitude volcanic ash cone, ropy pahoehoe ribs, and hexagonal basalt colonnades.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.10,
                "landform": "basalt",
            },
            {
                "id": "tube",
                "name": "Collapsed Skylight Lava Tube",
                "page": "biomes/godthrone/dist/godthrone-tube.html",
                "summary": "Roof-collapsed basalt lava tube trench with sheltered fern/moss micro-pockets in cool shade.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.24,
                "landform": "basalt",
            },
            {
                "id": "rim",
                "name": "Crater Rim & Basalt Palisade",
                "page": "biomes/godthrone/dist/godthrone-rim.html",
                "summary": "Knife-edge caldera rim wall of vertical basalt columns plunging into the summit crater.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.12,
                "landform": "basalt",
            },
            {
                "id": "flank",
                "name": "High Pumice Flank & Pioneer Krummholz",
                "page": "biomes/godthrone/dist/godthrone-flank.html",
                "summary": "Lower sheltered pumice slope where stunted krummholz seedlings, saplings, and gnarled elders colonize ash gullies.",
                "stand_mode": "sparse_margin",
                "tree_guild": "subalpine_gnarled",
                "grass_density": 0.20,
                "understory_density": 0.46,
                "landform": "basalt",
            },
            {
                "id": "gills",
                "name": "The Red Gill — Ferromanganese Breath-Pipes",
                "page": "biomes/godthrone/dist/godthrone-gills.html",
                "summary": "Great 1.6 km radial gill on Godthrone's south flank (+5,441 m, 0.81 atm): colonnade rows of tall flared red-brown ferromanganese daily-lamina breath-pipes steaming on the sidereal out-breath, charging rust collars, bulging bellows pads, in-breath blue throat lamps, rust-stained ice meadow, and gliding hexapod breath-riders.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.15,
                "landform": "gills",
            },
            {
                "id": "gills-ladder",
                "name": "The Red Ladder — Iced Breath-Pipes & Frost Jets",
                "page": "biomes/godthrone/dist/godthrone-gills-ladder.html",
                "view_name": "The ice towers",
                "box_half": 360,
                "host_export": "all",
                "summary": "Upper Red Gill altitudinal transect (+7,200-8,900 m, 0.65-0.54 atm) climbing across the dry-cold line: living collars retreated underground, Erebus-style fumarolic ice towers encasing dead pipes, and bare-ground vapor-flash frost jets laying rime fans to leeward beneath the Godthrone's orange palagonite belt.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.06,
                "landform": "gills",
            },
            {
                "id": "orange",
                "name": "The Orange Belt — +8,347 m Pyroclastic Glass-Bead Halo",
                "page": "biomes/godthrone/dist/godthrone-orange.html",
                "box_half": 300,
                "host_export": "all",
                "summary": "High stratospheric shield slope (+8,347 m, 0.56 atm): Apollo-style orange titanium-picrite fire-fountain glass-bead drifts, dark palagonite ridges, and thin-air wind ripples near the dry-cold limit.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.04,
                "landform": "basalt",
            },
            {
                "id": "scarp",
                "name": "Basal Escarpment — +7,066 m Shield Fault-Cliff & Talus",
                "page": "biomes/godthrone/dist/godthrone-scarp.html",
                "box_half": 300,
                "host_export": "all",
                "summary": "Towering outer basal fault escarpment (+7,066 m, 0.66 atm) where the Godthrone's stacked flood-basalt flows break off in multi-tiered columnar colonnades and block-talus aprons.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.08,
                "landform": "basalt",
            },
            {
                "id": "wall",
                "name": "North-East Caldera Wall — Six-Step Collapse Amphitheatre",
                "page": "biomes/godthrone/dist/godthrone-wall.html",
                "box_half": 300,
                "host_export": "all",
                "summary": "Main north-eastern summit caldera wall: six giant stepped collapse benches exposing hundreds of lava-flow units, radial feeder dikes, and fumarole-stained breccia chutes.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.04,
                "landform": "basalt",
            },
        ],
    },
    {
        "id": "highrift",
        "name": "High Rift",
        "source": "biomes/highrift",
        "default_station": "valley",
        "region_note": "Elevated axial rift relay (+2,580-4,200 m) descending westward toward Oidong: the 4-tier Opaline Cataract & steaming Caldron, Lake Verdigris beneath its specular Hematitic Fault-Mirror & Golden Rift Larch parkland, the +4,200 m Dorsal Wedge horst, Fire-and-Ice Andesite Coulee, and the 310 m Singing Gjar crystal fissures.",
        "sky_preset": {"turbidity": 2.15, "mie": 0.006, "hour": 14.9, "fog_density": 0.00013, "grass_tint": [0.38, 0.50, 0.28]},
        "stations": [
            {
                "id": "valley",
                "name": "The Caldron & Four-Tier Opaline Cataract",
                "page": "biomes/highrift/dist/highrift.html",
                "summary": "Steaming +2,580 m hydrothermal Caldron Pool fed by Verdigris Beck's 4-tier Opaline Sinter Cataract, rimstone outlet steps, Opal Cane stands, Bead-Cap geyserite, and wading Shangri-La cranes.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.22,
                "understory_density": 0.34,
                "landform": "hydrothermal",
                "host_export": "all",
                "box_center": [160, 20],
                "box_half": 340,
                "target_hint": [120, -40],
            },
            {
                "id": "wedge",
                "name": "The Dorsal Wedge — +4,200 m Median Horst & Periglacial Tarn",
                "page": "biomes/highrift/dist/highrift-wedge.html",
                "summary": "Cold +4,200 m ET median horst crest dividing the Mirror Graben and Coulee: frost-riven granite-basalt tors, sorted stone polygons, snow-lotus cushions, frozen ridge tarn, pilgrim cairns, and Golden Cloud-Takin.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.12,
                "understory_density": 0.26,
                "landform": "tor",
                "host_export": "all",
                "box_center": [120, 220],
                "box_half": 320,
                "target_hint": [180, 360],
            },
            {
                "id": "mirror",
                "name": "Lake Verdigris, Hematitic Fault-Mirror & Rift Larch Parkland",
                "page": "biomes/highrift/dist/highrift-mirror.html",
                "summary": "North Mirror Graben (+2,880 m): specular steel-black Hematitic Fault-Mirror escarpment rising above turquoise Lake Verdigris, steaming shore sinter springs, 5-stage Golden Rift Larch parkland, cranes, and tufted musk-deer.",
                "stand_mode": "open",
                "tree_guild": "conifer",
                "grass_density": 0.64,
                "understory_density": 0.68,
                "landform": "tor",
                "host_export": "all",
                "box_center": [-180, 120],
                "box_half": 340,
                "target_hint": [-140, 180],
            },
            {
                "id": "coulee",
                "name": "Fire-and-Ice Andesite Coulee & Brant-Fell Outburst Gill",
                "page": "biomes/highrift/dist/highrift-coulee.html",
                "summary": "Blocky +3,240 m aa-andesite lava lobes incised by Brant-Fell Gill's braided jokulhlaup cobble bars, laminated blue aufeis ice sheets, steaming hydrothermal vents, pioneer Rift Larch krummholz, and foraging takin.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.16,
                "understory_density": 0.30,
                "landform": "basalt",
                "host_export": "all",
                "box_center": [-320, 120],
                "box_half": 300,
                "target_hint": [-260, 180],
            },
            {
                "id": "gjar",
                "name": "The Singing Gjar — 310 m Master Fissure & Amethyst-Quartz Slots",
                "page": "biomes/highrift/dist/highrift-gjar.html",
                "summary": "Dilational +3,700 m axial rift chasm (310 m deep) and en-echelon singing crystal fissures lined with bladed-quartz aeolian combs, violet amethyst geode druzes, Silfra-clear floor pools, Wind-Harp Pipes, and Fellgang Vug Shrine.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.14,
                "understory_density": 0.24,
                "landform": "basalt",
                "host_export": "all",
                "box_center": [160, 20],
                "box_half": 320,
                "target_hint": [80, 40],
            },
        ],
    },
    {
        "id": "k-guilin",
        "name": "Karst Guilin",
        "source": "biomes/k-guilin",
        "default_station": "lakeshore-fenglin",
        "region_note": "Submerged & tower-karst amphitheatre above the NW Ring Sea (1.89-1.90 atm, 0.75 g): 120-260 m fluted limestone fenglin towers & fengcong peak-clusters crowned by emerald cliff-figs, Shilin karren stone-forest lotus ponds, braided gravel wadis, bunded mirror rice paddies, and Hykkousoi/Izani sampan coves.",
        "sky_preset": {"turbidity": 3.25, "mie": 0.0135, "hour": 15.35, "fog_density": 0.00024, "grass_tint": [0.26, 0.54, 0.24]},
        "stations": [
            {
                "id": "fengcong-peaks",
                "name": "Fengcong Peak-Cluster & Cliff Figs",
                "page": "biomes/k-guilin/dist/k-guilin.html",
                "view_name": "The fengcong",
                "box_half": 280,
                "host_export": "all",
                "summary": "Conical limestone peak-cluster depression (1.89 atm): sheer fluted white-and-charcoal dissolution walls, saddle mist, cliff-clinging strangler banyans and camphor-laurels, golden osmanthus ledges, and soaring dense-air dragonflies & pterosaurs.",
                "stand_mode": "climax",
                "tree_guild": "rainforest",
                "grass_density": 0.76,
                "understory_density": 0.94,
                "landform": "karst",
            },
            {
                "id": "lakeshore-fenglin",
                "name": "Lakeshore Fenglin Towers & Sampan Cove",
                "page": "biomes/k-guilin/dist/k-guilin.html",
                "view_name": "The lakeshore",
                "box_half": 280,
                "host_export": "all",
                "summary": "Isolated 180 m Li-River fenglin limestone towers rising straight out of jade-turquoise karst lake waters (1.90 atm): solution-notched waterlines, bamboo-raft & sampan landing jetty, giant lotus coves, water-buffalo shallows, and 6 m Meganeura dragonflies.",
                "stand_mode": "open",
                "tree_guild": "rainforest",
                "grass_density": 0.84,
                "understory_density": 0.90,
                "landform": "karst",
            },
            {
                "id": "stone-forest",
                "name": "Shilin Stone Forest & Sacred Lotus Pond",
                "page": "biomes/k-guilin/dist/k-guilin.html",
                "view_name": "The pond in the stone forest",
                "box_half": 260,
                "host_export": "all",
                "summary": "Labyrinth of 12-28 m razor-fluted Shilin limestone karren pinnacles surrounding an emerald spring-fed sacred lotus pond: mossy root bridges, golden osmanthus & clumping bamboo, orchid mantises, giant eurypterids, and carved stone lantern steles.",
                "stand_mode": "open",
                "tree_guild": "rainforest",
                "grass_density": 0.72,
                "understory_density": 0.88,
                "landform": "karst",
            },
            {
                "id": "wadi-paddies",
                "name": "Wadi Bars, Bunded Rice Paddies & Banyan Hamlet",
                "page": "biomes/k-guilin/dist/k-guilin.html",
                "view_name": "The paddies",
                "box_half": 280,
                "host_export": "all",
                "summary": "Alluvial polje floor between fenglin karst towers (1.90 atm): stepped mirror-flooded bunded rice paddies, cobble wadi bars, a veteran strangler-banyan stilt hamlet, draught millipedes, water buffalo, and dense-air flyer flocks.",
                "stand_mode": "open",
                "tree_guild": "rainforest",
                "grass_density": 0.88,
                "understory_density": 0.86,
                "landform": "karst",
            },
        ],
    },
    {
        "id": "hyperjungle",
        "name": "Hyperjungle",
        "source": "biomes/hyperjungle",
        "default_station": "belt",
        "region_note": "Perhumid 1.9 atm equatorial-basin hyperjungle: 400 m buttressed ironbark, ghostwood, prism-gum, and hollow baobab emergents over multi-bough banyan/cecropia sub-canopy, bamboo, fan-bananas, and river cataracts.",
        "sky_preset": {"turbidity": 3.6, "mie": 0.016, "hour": 15.6, "fog_density": 0.00034, "grass_tint": [0.24, 0.48, 0.20]},
        "stations": [
            {
                "id": "belt",
                "name": "Hyperjungle Belt & Emergent Boles",
                "page": "biomes/hyperjungle/dist/hyperjungle.html",
                "summary": "Closed 400 m hypertree canopy over multi-bough mahogany, strangler banyan, candelabra cecropia, tree ferns, and mossy fallen trunks.",
                "stand_mode": "climax",
                "tree_guild": "rainforest",
                "grass_density": 0.78,
                "understory_density": 0.98,
                "landform": "karst",
            },
            {
                "id": "lake",
                "name": "Flooded Forest & Oxbow Confluence",
                "page": "biomes/hyperjungle/dist/hyperjungle-lake.html",
                "summary": "Flooded varzea forest, stilt-rooted kapoks and screwpines, floating sedge meadows, and blackwater confluence.",
                "stand_mode": "climax",
                "tree_guild": "rainforest",
                "grass_density": 0.84,
                "understory_density": 0.95,
                "landform": "karst",
            },
            {
                "id": "savage",
                "name": "Savage Old-Growth & Carnivorous Understory",
                "page": "biomes/hyperjungle/dist/hyperjungle-savage.html",
                "summary": "Ancient old-growth hyperjungle with giant sky-pitchers, carrion arums, snare lianas, and dense epiphyte gardens.",
                "stand_mode": "climax",
                "tree_guild": "rainforest",
                "grass_density": 0.72,
                "understory_density": 1.0,
                "landform": "karst",
            },
            {
                "id": "savanna",
                "name": "Hyperjungle — Termite Savanna Edge",
                "page": "biomes/hyperjungle/dist/hyperjungle-savanna.html",
                "summary": "Burn-mosaic gallery forest margin meeting red-earth termite cathedrals, umbrella acacias, and tall savanna grass.",
                "stand_mode": "open",
                "tree_guild": "acacia",
                "grass_density": 0.92,
                "understory_density": 0.74,
                "landform": "hoodoo",
            },
        ],
    },
    {
        "id": "korona",
        "name": "Korona",
        "source": "biomes/korona",
        "default_station": "summit",
        "region_note": "Active Venusian-type mantle-plume corona (-2,526 to +8,182 m, 0.58-2.21 atm): three concentric Precambrian-analog black orthoquartzite tepui rings, 4.8 km vertical walls, collapse sinkholes (simas), 5 deep-trench viscous obsidian pancake domes, extreme 40 km windward/leeward rain shadows, 6-tone Ham rock-cut pitch-contour script, Golden-Cable spider-silk spans, and a 4-tier carnivorous flora spectrum culminating in abyssal sub-canopy Plant Hell.",
        "sky_preset": {"turbidity": 3.15, "mie": 0.0115, "hour": 15.3, "fog_density": 0.00018, "grass_tint": [0.24, 0.38, 0.20]},
        "stations": [
            {
                "id": "basin",
                "name": "Fertile Tiers' Lake — Rainbow-Fan Meadows & Toad-Men Reed Stage",
                "synthetic": "korona_basin",
                "summary": "Fertile alluvial lake bench (+379 m, 1.52 atm, Af): vibrant multi-hue rainbow-fan reagent meadows on rich silt, Toad-Men stilt hall & reed landing stage with amphibious riding toads, glow-willow shore, and one leached SW sphagnum bog corner holding mid-tier pitcher & snap traps.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.58,
                "understory_density": 0.22,
                "landform": "mesa",
                "outcrop_density": 0.14,
            },
            {
                "id": "gorge",
                "name": "Lee Gorge — Socotran Dragon-Tree Scree & Lethal Oasis Spring",
                "synthetic": "korona_gorge",
                "summary": "Rain-shadow ring-trough corridor (-380 m, 1.68 atm, BWh/BSh, 240 mm) between 420 m orthoquartzite cliffs: bone-dry red arkose wadi with dragon-blood & bottle trees converging on a single 24 m spring oasis whose nutrient-leached wet rim concentrates numbthorns, bear-traps, ground-stars, coil-tendrils, and man-eaters around the only water.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.12,
                "understory_density": 0.10,
                "landform": "mesa",
                "outcrop_density": 0.28,
            },
            {
                "id": "hoar",
                "name": "Hoar Table — Frozen Seep Icefalls & Cryo-Carnivore Melt Tarns",
                "synthetic": "korona_hoar",
                "summary": "High outer cold tepui plateau (+3,760 m, 0.80 atm, ET, +2/-24 degC): frost-shattered quartzite pavement under giantshine, frozen blue seep-line icefalls, lee snowdrifts, poured alpine velvet cushions, hoar-clan peat smokehouse, and summer meltwater tarns ringed by ankle-freezing frost-tank cryo-urns and glistening butterwort rosettes.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.08,
                "understory_density": 0.08,
                "landform": "mesa",
                "outcrop_density": 0.24,
            },
            {
                "id": "hollow",
                "name": "Pitcher Hollow — Acid Black-Peat Moor, Sucking Bladder-Pools & Safe-Cairn Causeway",
                "synthetic": "korona_hollow",
                "summary": "Closed acid black-peat depression (-668 m, 1.74 atm, Af, 3,100 mm): seep-fed cobra-lily ring, sticky blood-bulb styptic moor, 7 tannin-black bladderwort sucking pools covered by giant folding Victoria trap-pads, bear-traps, and camouflaged punji-pit false floors threaded by a Toad-Men Ham-cairn safe path.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.34,
                "understory_density": 0.16,
                "landform": "karst",
                "outcrop_density": 0.12,
            },
            {
                "id": "planthell",
                "name": "Plant Hell — Abyssal Obsidian-Dome Apron & Sub-Canopy Carnivore Death-Garden",
                "synthetic": "korona_planthell",
                "summary": "Maximum Tier-4 carnivorous danger (-1,490 m, 1.93 atm, XA, 38 degC) at the foot of NW Trench Obsidian Pancake Dome #1: dim 35 m plank-buttressed rainforest & dusk-glowing lacefan canopy, canopy gallows-vines, steaming tannin sloughs, razor volcanic-glass talus, overlapping man-eater mega-pitchers, punji-pit minefields, lashing coil-tendrils, venomous numbthorns, ground-stars, spore-cannons, and a staked KT7 carnivore-milking compound.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.28,
                "understory_density": 0.20,
                "landform": "basalt",
                "outcrop_density": 0.20,
            },
            {
                "id": "silkhead",
                "name": "Silkhead Gorge — +3,620 m Rim, Golden-Cable Spider-Silk Spans & Ham Alcove",
                "synthetic": "korona_silkhead",
                "summary": "Carved +3,620 m orthoquartzite lip (0.99 atm) cloven by the 180 m-wide Silkhead cleft plunging toward cloud-veiled trench depths: rock-cut 6-tone Ham contour-script alcove, twin Golden-Cable wild-silk suspension bridges & gorge winch hoist, Silkhead smudge arbors with live colonial silk-spiders, and hawser/reagent cargo.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.14,
                "understory_density": 0.12,
                "landform": "mesa",
                "outcrop_density": 0.26,
            },
            {
                "id": "sima",
                "name": "Sima Sinkhole — Collapse Shaft, Hanging Dew-Curtains & Lost Refugium Bog",
                "synthetic": "korona_sima",
                "summary": "Sarisarinama-style circular collapse shaft (+1,860 m black summit table plunging 145 m into a sheltered +1,715 m vertical refugium, 1.31 atm): twin blackwater tannin rim waterfalls, weeping walls hung with sticky dew-curtains, staghorn wall-ferns & blue-rimmed monkey-cups, and an isolated shaft-floor bog of tree-fern great sundews, cobra-lilies, snare-flowers, and mycotoxin spore-cannons.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.22,
                "understory_density": 0.16,
                "landform": "karst",
                "outcrop_density": 0.22,
            },
            {
                "id": "summit",
                "name": "Tepui Summit — Black-Quartzite Labyrinth, Crystal Rock-Pools & Tannin Cataract Lip",
                "synthetic": "korona_summit",
                "summary": "Roraima-scale cloud-swept orthoquartzite table (+1,960 m, 1.25 atm, Cwa, 3,800 mm): dark cyanobacteria-crusted sandstone pavement, joint slot crevasses, pedestal rock mushrooms, quartz-crystal pockets, tea-dark tannin pools spilling off a 1,400 m cliff lip into cloud sea, 5-stage gnarled coin-trees, tepui bonnets, storm-pods, crimson rainbow-fan silt pockets, and Tier-1 small-prey bog pitchers & sundews.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.18,
                "understory_density": 0.14,
                "landform": "mesa",
                "outcrop_density": 0.30,
            },
            {
                "id": "trench",
                "name": "The Trenches — Orographic Ring-Ridge Knife-Crest & -2,100 m Salt-Lake Overlook",
                "synthetic": "korona_trench",
                "summary": "Razor-sharp rain-shadow divide along an inner ring-fault spine (+1,620 m crest plunging toward below-datum trenches, 1.30-2.05 atm): lush windward west gullies of great sundews, blood-bulbs, and glowing lacefans separated by 30 m of quartzite prow crest from dry leeward dragon-tree scree and white evaporite salt-crust flats below.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.20,
                "understory_density": 0.14,
                "landform": "mesa",
                "outcrop_density": 0.26,
            },
        ],
    },
    {
        "id": "labyrinth",
        "name": "Labyrinth",
        "source": "biomes/labyrinth",
        "default_station": "gate",
        "region_note": "Jökulhlaup chaos maze of 2-4 km diamond grabens, tilted basalt-capped mesas, Ice Age mammoth-steppe parkland, the ruined Hall of Heroes arcology, Kimr knob-pueblos, and cold pit-chain tarns.",
        "sky_preset": {"turbidity": 2.65, "mie": 0.0085, "hour": 15.1, "fog_density": 0.00011, "grass_tint": [0.46, 0.52, 0.28]},
        "stations": [
            {
                "id": "gate",
                "name": "Labyrinth Gate & Hall of Heroes Arcology",
                "page": "biomes/labyrinth/dist/labyrinth.html",
                "summary": "Ruined Paolo Soleri hexagonal Hall of Heroes necropolis in its 900x650 m Gowd Warra reflecting pond, five bridged carved rock stacks, skull-pole funeral causeways, and browsed birch-larch parkland.",
                "stand_mode": "open",
                "tree_guild": "broadleaf",
                "grass_density": 0.64,
                "understory_density": 0.68,
                "landform": "basalt",
                "outcrop_density": 0.35,
                "host_export": "all",
                "box_center": [0, -80],
                "box_half": 580,
                "target_hint": [-200, 360],
            },
            {
                "id": "mesas",
                "name": "Butte Mesas, Chaos Knobs & Kimr Pueblo",
                "page": "biomes/labyrinth/dist/labyrinth-mesas.html",
                "summary": "Dry BSk feather-grass and wormwood chaos floor beneath 4 km flood-basalt mesa walls, featuring the Kimr stepped knob-pueblo with horn-capped ladders, glyptodont-shell kiva, and mammoth-bone pen.",
                "stand_mode": "sparse_margin",
                "tree_guild": "conifer",
                "grass_density": 0.42,
                "understory_density": 0.52,
                "landform": "mesa",
                "outcrop_density": 0.45,
                "host_export": "all",
                "box_center": [-680, 250],
                "box_half": 300,
                "target_hint": [-636, 286],
            },
            {
                "id": "paddocks",
                "name": "Diamond Graben Lake & Mammoth-Steppe Paddocks",
                "page": "biomes/labyrinth/dist/labyrinth-paddocks.html",
                "summary": "Sheltered 1,820 m diamond graben lake shore and ravine beck lined with browse-trimmed gallery poplars and willows, tall mammoth-steppe sward, wild melon vines, and 3.2 km benched bastion walls.",
                "stand_mode": "open",
                "tree_guild": "broadleaf",
                "grass_density": 0.82,
                "understory_density": 0.78,
                "landform": "basalt",
                "outcrop_density": 0.40,
                "host_export": "all",
                "box_center": [340, 20],
                "box_half": 300,
                "target_hint": [280, 110],
            },
            {
                "id": "pits",
                "name": "Breached Pit Chain & Iridescent Cold Tarn",
                "page": "biomes/labyrinth/dist/labyrinth-pits.html",
                "summary": "Cold 2,920 m western collapse-pit chain under the glaciated dome wall, holding a three-stepped crater tarn of native iridescent lily pads and glass reeds ringed by Siberian larch and dwarf scrub.",
                "stand_mode": "sparse_margin",
                "tree_guild": "subalpine_gnarled",
                "grass_density": 0.34,
                "understory_density": 0.54,
                "landform": "karst",
                "outcrop_density": 0.50,
                "host_export": "all",
                "box_center": [-1660, -1000],
                "box_half": 300,
                "target_hint": [-1510, -810],
            },
        ],
    },
    {
        "id": "loom-chasms",
        "name": "Loom Chasms",
        "source": "biomes/loom-chasms",
        "default_station": "loom",
        "region_note": "Extensional flood-basalt rift basin in SE Krator (+240-4,431 m): 1 km-deep conjugate graben chasms and Shuttle Mesas spanned by tensile iron-silica living cables (Chordephytum ferreum) and Cable-Stryders, Mount Caelum's fumarolic shield caldera, Lake Nim's hypersaline White Loom playa, and Yuni terraced loess farms & Spindle Fan homesteads.",
        "sky_preset": {"turbidity": 2.45, "mie": 0.0085, "hour": 15.2, "fog_density": 0.00011, "grass_tint": [0.46, 0.54, 0.30]},
        "stations": [
            {
                "id": "caelum",
                "name": "Mount Caelum — Summit Caldera Fumaroles & Parent Cable Colony",
                "page": "biomes/loom-chasms/dist/loom-chasms-caelum.html",
                "summary": "Rift-intersection basaltic shield summit (+4,431 m, 0.92 atm, ET, -2 degC): 110 m stepped summit caldera & NE/SW rift fissures, 115 degC sulfur-crusted fumaroles, ancient 20 cm parent cable-spinner spans & H2 pioneer shoots, and brood-cone / silica-crust xeno guild.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.14,
                "landform": "basalt",
                "outcrop_density": 0.22,
                "host_export": "all",
                "box_center": [340, -280],
                "box_half": 380,
                "target_hint": [260, -180],
            },
            {
                "id": "spindle-fan",
                "name": "Spindle Fan — Yuni Expedition Homestead & Chasm-Rim Relay",
                "synthetic": "loom_spindle_fan",
                "summary": "Piedmont-to-chasm transition homestead (+2,150 to +1,860 m, Cwb/BSk, sloomspindle01): loess bajada fan & contour irrigation canal breaking over a flood-basalt monocline rim into an incipient living-cable slot canyon, Yuni Musgum homesteads, spinner-cord cableway hoist, terraced grain/flax/saffron/woad fields, poplar windbreaks, Ghaunt-Ox plough teams, and Yuni camel wagons.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.42,
                "understory_density": 0.36,
                "landform": "basalt",
                "outcrop_density": 0.16,
            },
            {
                "id": "loom",
                "name": "The Loom — Shuttle Mesa Slot & Living Cable Canopy",
                "page": "biomes/loom-chasms/dist/loom-chasms.html",
                "summary": "Columnar flood-basalt Shuttle Mesa rim (+1,488 m, 1.33 atm, BWk) cleaved by a 230 m-wide, 180 m-deep dilational tension slot spanned by four tiers of taut iron-silica living cables & buoyant H2 bladder shoots, chasm-wall shade curtains, Yuni spinner-cord bollard winch, and 6-hooked Cable-Stryder hexapod predators.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.12,
                "understory_density": 0.22,
                "landform": "basalt",
                "outcrop_density": 0.20,
                "host_export": "all",
                "box_center": [1120, -40],
                "box_half": 340,
                "target_hint": [1125, -45],
            },
            {
                "id": "cradle",
                "name": "The Weavers' Cradle — Aina Bruk Spring, Canal & Yuni Terraces",
                "page": "biomes/loom-chasms/dist/loom-chasms-cradle.html",
                "summary": "Loess bajada fan off the Stalker Range (+2,168 m, 1.22 atm, Cwb, 439 mm): fault-line spring of Aina Bruk, 3.6 km stone-kerbed contour irrigation canal, terraced Yuni crop fields (emmer, frostoat, helix-bean, flax, saffron, woad), golden poplar & apricot windbreaks, embodied Yuni Musgum & banco homesteads, and domestic livestock.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.48,
                "understory_density": 0.38,
                "landform": "pedestal",
                "outcrop_density": 0.10,
                "host_export": "all",
                "box_center": [-560, 600],
                "box_half": 420,
                "target_hint": [-760, 740],
            },
            {
                "id": "monocline",
                "name": "The Weave-Step — Flood-Basalt Monocline & Yuni Waystation",
                "page": "biomes/loom-chasms/dist/loom-chasms-monocline.html",
                "summary": "East-dipping flood-basalt monocline (+1,740 to +1,236 m, 1.33 atm, BSk) eroded into sheer 22 m flow-top cliff risers & yuan box canyons spanned by living cables: notched caravan road, vesicular basalt amethyst geodes, fortified Yuni courtyard waystation, and resting Bactrian camel trains.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.18,
                "understory_density": 0.24,
                "landform": "basalt",
                "outcrop_density": 0.20,
                "host_export": "all",
                "box_center": [-340, -60],
                "box_half": 360,
                "target_hint": [-420, -115],
            },
            {
                "id": "whiteloom",
                "name": "The White Loom — Lake Nim Halite Playa & Danakil Brine Pools",
                "page": "biomes/loom-chasms/dist/loom-chasms-whiteloom.html",
                "summary": "1 km-deep terminal chasm floor (+243 m, Lake Nim +240 m, 1.55 atm, XS, +24 degC): polygonal pressure-ridged halite crust, ochre & carmine archaeal-rimmed Danakil brine pools, silica glass-reeds & mirabilite cushions, 2.2-tonne armored Halite-Sifter hexapods, and a seasonal Yuni salt-cutters' camp.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.10,
                "landform": "evaporite",
                "outcrop_density": 0.08,
                "host_export": "all",
                "box_center": [-520, -480],
                "box_half": 380,
                "target_hint": [-680, -630],
            },
        ],
    },
    {
        "id": "northern-hyperjungle",
        "name": "Northern Hyperjungle",
        "source": "biomes/hyperjungle",
        "default_station": "howl-bamboo-stream",
        "region_note": "Haunted northern hyperjungle & Screamer frontier (1.88 atm, 0.75 g): wind-fluted resonant Howl-Bamboo river gorges, bleached Bone-Giant emergents hung with Widow's-Hair curtains, eye-spotted Watcher trunks & crimson Hand-Flower trees, and razor-edged Blind-Grass raider lanes.",
        "sky_preset": {"turbidity": 3.55, "mie": 0.0155, "hour": 15.45, "fog_density": 0.00028, "grass_tint": [0.23, 0.48, 0.20]},
        "stations": [
            {
                "id": "blind-grass-lanes",
                "name": "Blind-Grass Savanna, Bone Giants & Raider Lanes",
                "page": "biomes/abyssal-savannah/dist/abyssal-savannah-north.html",
                "view_name": "The blind grass",
                "box_half": 300,
                "host_export": "all",
                "summary": "Northern hyperjungle burn-ecotone (1.88 atm): 3.5 m silica-serrated Blind-Grass corridors parted by megafauna & Screamer paths, skeletal white Bone-Giant trees draped in Widow's-Hair moss, giant staghorn beetles, Arthropleura millipedes, and six-limbed hookstalkers.",
                "stand_mode": "open",
                "tree_guild": "acacia",
                "grass_density": 0.94,
                "understory_density": 0.82,
                "landform": "hoodoo",
            },
            {
                "id": "howl-bamboo-stream",
                "name": "Howl-Bamboo Stream Valley & Ghost Pipes",
                "page": "biomes/hyperjungle/dist/hyperjungle-north.html",
                "box_center": [-180, -120],
                "target_hint": [-140, -80],
                "box_half": 300,
                "host_export": "all",
                "summary": "Dense 1.88 atm northern river valley lined with 35 m emerald Howl-Bamboo culms pierced by borer-beetle wind apertures, buttressed ghostwood & ironbark giants, translucent waxy Ghost-Pipe clusters on nurse logs, giant whip-scorpions, and wingclaw gliders.",
                "stand_mode": "climax",
                "tree_guild": "rainforest",
                "grass_density": 0.80,
                "understory_density": 0.98,
                "landform": "karst",
            },
            {
                "id": "screamer-wood-edge",
                "name": "Screamer Wood Edge, Watchers & Hand-Flower Trees",
                "page": "biomes/hyperjungle/dist/hyperjungle-north.html",
                "box_center": [520, 380],
                "target_hint": [580, 420],
                "box_half": 300,
                "host_export": "all",
                "summary": "Old-growth Screamer borderland under 360 m Bone-Giants and Ghostwoods: pale ocellus-scarred Watcher boles, five-fingered scarlet Hand-Flower trees, glistening 8 m canopy spider-web spans, giant colony spiders, nightwing bats, and bone warning totems.",
                "stand_mode": "climax",
                "tree_guild": "rainforest",
                "grass_density": 0.74,
                "understory_density": 1.0,
                "landform": "karst",
            },
            {
                "id": "savanna-edge",
                "name": "Monsoon Savanna Edge & Gallery River Ecotone",
                "page": "biomes/hyperjungle/dist/hyperjungle-savanna.html",
                "box_half": 280,
                "host_export": "all",
                "summary": "Northern monsoon ecotone (1.88 atm) where towering hyperjungle gallery river woods break out onto tallgrass termite-mound savanna, Gate-Baobab groves, and seasonal flood benches.",
                "stand_mode": "open",
                "tree_guild": "acacia",
                "grass_density": 0.88,
                "understory_density": 0.84,
                "landform": "karst",
            },
        ],
    },
    {
        "id": "nwbay",
        "name": "NW Bay",
        "source": "biomes/nwbay",
        "default_station": "travertine-falls",
        "region_note": "Drowned tropical carbonate-karst embayment of the NW Ring Sea (1.88-1.93 atm, 0.75 g): Semuc-style turquoise travertine rimstone cascades under hyperjungle emergents, Phang-Nga notched sea stacks & Hykkousoi pearl jetty, razor-fluted Tsingy massif around a 220 m Tiankeng collapse sinkhole, and glowing karst spring sumps.",
        "sky_preset": {"turbidity": 3.35, "mie": 0.014, "hour": 15.3, "fog_density": 0.00025, "grass_tint": [0.24, 0.52, 0.22]},
        "stations": [
            {
                "id": "caverns",
                "name": "Cavern Sumps & Karst Spring Resurgence",
                "page": "biomes/nwbay/dist/nwbay-caverns.html",
                "view_name": "The shore spring",
                "box_half": 260,
                "host_export": "all",
                "summary": "Subterranean limestone resurgence opening onto NW Bay (1.93 atm): sapphire travertine sump pools, stalactite curtain arches, cyan-teal bioluminescent cave fungi, giant cave-olm salamanders, whip-scorpions, and eurypterids.",
                "stand_mode": "open",
                "tree_guild": "rainforest",
                "grass_density": 0.56,
                "understory_density": 0.88,
                "landform": "karst",
            },
            {
                "id": "stacks-jetty",
                "name": "Drowned Karst Sea Stacks & Ruined Stone Jetty",
                "page": "biomes/nwbay/dist/nwbay.html",
                "view_name": "The jetty",
                "box_half": 300,
                "host_export": "all",
                "summary": "1.93 atm emerald-turquoise bay dotted with libration-notched Phang-Nga limestone sea stacks crowned by figs & pandanus: cyclopean ruined stone pearl-divers' jetty, moored Hykkousoi pearl boat & Beast-Rider waa, giant coconut crabs, and soaring Quetzalcoatlus.",
                "stand_mode": "open",
                "tree_guild": "palm",
                "grass_density": 0.68,
                "understory_density": 0.86,
                "landform": "karst",
            },
            {
                "id": "travertine-falls",
                "name": "Semuc Travertine Terraces & Turquoise Cascades",
                "page": "biomes/nwbay/dist/nwbay.html",
                "view_name": "A terrace pool",
                "box_half": 280,
                "host_export": "all",
                "summary": "Stepped cream-and-amber Semuc Champey travertine rimstone dams holding glowing milky-turquoise pools beneath 380 m Prism-Gum and Ghostwood emergents: white-ribbon cascades, fan-bananas, scarlet bromeliads, giant Meganeura dragonflies, and wading eurypterids.",
                "stand_mode": "climax",
                "tree_guild": "rainforest",
                "grass_density": 0.78,
                "understory_density": 0.96,
                "landform": "hydrothermal",
            },
            {
                "id": "tsingy-tiankeng",
                "name": "Tsingy Blade Massif & Great Tiankeng Sinkhole",
                "page": "biomes/nwbay/dist/nwbay.html",
                "view_name": "In the tiankeng",
                "box_half": 300,
                "host_export": "all",
                "summary": "Madagascarene Tsingy labyrinth of razor-sharp grey-white limestone dissolution blades surrounding a 220 m collapsed Tiankeng doline harbouring a virgin primeval hyperjungle refugium, bottle-trunk Pachypodium spinewands, draco gliders, and canopy sky-rays.",
                "stand_mode": "climax",
                "tree_guild": "rainforest",
                "grass_density": 0.66,
                "understory_density": 0.94,
                "landform": "karst",
            },
        ],
    },
    {
        "id": "oidong",
        "name": "Oidong",
        "source": "biomes/oidong",
        "default_station": "lotus-mirror",
        "region_note": "Sacred Shangri-La stepped lake valley of the History Monks east of Xanadu (+1,890-5,050 m): four giant-lotus mirror pools below Longsong's Rock, haze-blossom & jade-bamboo shores, 300 m eastern headwall cataract, +4,330 m Cold Hearth thermal oasis, and +5,050 m Tibetan granite pilgrim passes.",
        "sky_preset": {"turbidity": 2.45, "mie": 0.0075, "hour": 14.8, "fog_density": 0.00014, "grass_tint": [0.30, 0.54, 0.26]},
        "stations": [
            {
                "id": "lotus-mirror",
                "name": "Stepped Mirror & Giant-Lotus Pools below Longsong's Rock",
                "page": "biomes/oidong/dist/oidong.html",
                "summary": "Mid-valley Lotus Pool (+1,909 m) and raked pale-gravel shore beneath the 62 m granite cliff knoll of Longsong's Rock: blooming giant lotus pads, pink haze-blossom cherry & jade bamboo groves, whitewashed Chortens with prayer flags, red pandas, Shangri-La cranes, and tufted musk-deer.",
                "stand_mode": "open",
                "tree_guild": "broadleaf",
                "grass_density": 0.68,
                "understory_density": 0.78,
                "landform": "karst",
                "host_export": "all",
                "box_center": [430, 30],
                "box_half": 340,
                "target_hint": [380, 140],
            },
            {
                "id": "valley",
                "name": "Eastern 300 m Headwall Cataract, Plunge Pool & Climax Moss Woods",
                "page": "biomes/oidong/dist/oidong.html",
                "summary": "Upper Oidong gorge head (+1,922-2,220 m) where High Rift waters plunge 300 m into the mist-drenched Plunge Pool: mossy giant evergreens, blossom & bamboo banks, Zen Granite Triad & Courier Relay Stele, eared pheasants, and red pandas.",
                "stand_mode": "climax",
                "tree_guild": "broadleaf",
                "grass_density": 0.76,
                "understory_density": 0.86,
                "landform": "karst",
                "host_export": "all",
                "box_center": [1880, 60],
                "box_half": 300,
                "target_hint": [1925, 85],
            },
            {
                "id": "passes",
                "name": "High Oidong Pilgrim Saddle (+5,050 m), Mani Walls & Snow Lotuses",
                "page": "biomes/oidong/dist/oidong-passes.html",
                "summary": "Wind-scoured +5,050 m Tibetan granite & white-marble pilgrim saddle on the high cordilleran divide: frost-riven granite tors, carved mani walls, saffron Chortens & catenary 5-color prayer-flag lines, glass-bract snow lotuses, and Golden Cloud-Takin.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.08,
                "understory_density": 0.24,
                "landform": "tor",
                "host_export": "all",
            },
            {
                "id": "hearths",
                "name": "The Cold Hearths — +4,330 m Boiling Sinter Disc & Thermal Oasis",
                "page": "biomes/oidong/dist/oidong-hearths.html",
                "summary": "Isolated +4,330 m geothermal vent disc in the high cold desert: 96 degC steaming sapphire-turquoise spring, scalloped white geyserite rimstone apron, concentric thermal hearth-spindle & sedge rings, pilgrim prayer wheel shrine, yaks, and wading Shangri-La cranes.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.12,
                "understory_density": 0.28,
                "landform": "hydrothermal",
                "host_export": "all",
            },
        ],
    },
    {
        "id": "opalvalley",
        "name": "Opal Valley",
        "source": "biomes/opalvalley",
        "default_station": "middlebed",
        "region_note": "Glaciated three-terraced rift-relay valley: Prism Glacier ice-caves, milky silica-flour tarns, harlequin opaline-sinter lakes & black-opal adits, fire-opal tuff pools, and the 220 m Opal Cataract.",
        "sky_preset": {"turbidity": 2.35, "mie": 0.0085, "hour": 15.1, "fog_density": 0.00018, "grass_tint": [0.34, 0.56, 0.44]},
        "stations": [
            {
                "id": "lowerbed",
                "name": "Fire-Opal Canyon Pools & Tuff Galleries",
                "page": "biomes/opalvalley/dist/opalvalley-lowerbed.html",
                "summary": "Warm mist-veiled canyon-bench lakes behind cherry-orange fire-opal tuff sills with nacre lotus trumpets, floating opal pads, and cliffside galleries.",
                "stand_mode": "open",
                "tree_guild": "broadleaf",
                "grass_density": 0.78,
                "understory_density": 0.90,
                "landform": "hydrothermal",
            },
            {
                "id": "middlebed",
                "name": "Harlequin Sinter Lakes & Black-Opal Adits",
                "page": "biomes/opalvalley/dist/opalvalley.html",
                "summary": "Four stepped rift lakes dammed behind iridescent opaline-sinter rimstone terraces, steaming vents, titanium-basalt black-opal adits, and photonic opal-bark groves.",
                "stand_mode": "open",
                "tree_guild": "broadleaf",
                "grass_density": 0.82,
                "understory_density": 0.92,
                "landform": "hydrothermal",
            },
            {
                "id": "upperbed",
                "name": "Milk-Opal Subalpine Tarns & Placer Bars",
                "page": "biomes/opalvalley/dist/opalvalley-upperbed.html",
                "summary": "Three subalpine rift tarns shining milky-turquoise with colloidal silica rock-flour, framed by prism cloud pines, glass-plume frost willows, and placer sluices.",
                "stand_mode": "open",
                "tree_guild": "conifer",
                "grass_density": 0.72,
                "understory_density": 0.82,
                "landform": "tor",
            },
            {
                "id": "riftmouth",
                "name": "Opal Cataract Gorge & Xanadu Threshold",
                "page": "biomes/opalvalley/dist/opalvalley-riftmouth.html",
                "summary": "Two-drop 220 m iridescent sinter cataract plunging into a mist-drenched gorge of nacre pagodas, fire-opal breaker crowns, and Xanadu threshold palms.",
                "stand_mode": "climax",
                "tree_guild": "broadleaf",
                "grass_density": 0.84,
                "understory_density": 0.94,
                "landform": "breccia",
            },
            {
                "id": "glacier",
                "name": "Prism Glacier Snout & Opaline Ice-Caves",
                "page": "biomes/opalvalley/dist/opalvalley-glacier.html",
                "summary": "Crevassed eastern glacier tongue ending in glowing blue meltwater ice-caves, terminal moraine bars, hyalite glasshouse spires, and frosted silica cushions.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.14,
                "understory_density": 0.36,
                "landform": "opal_glacier",
            },
        ],
    },
    {
        "id": "outland-gate",
        "name": "Outland Gate",
        "source": "biomes/outlandgate",
        "default_station": "narrows",
        "region_note": "846 km pull-apart & outburst-flood trough through the NE Outer Wall (+1,396-2,100 m floor beneath 10-14 km airless walls, 1.23-1.35 atm, Cfa): the braided Hau-Gel ('Coyote-Gate River'), the Tierhounds' Derbent-style Long Wall, Toll Fort, Water-Gate & Seed-Law fodder pit at the Narrows, warm travertine skarn seeps & Arachnoid singing basalt dikes on the West Bench, jokulhlaup giant current ripples & one-way northward-leaking Outlands fungoid stragglers at Upper Gate Tarn, and golden silk-spanned estuary woods at the Spider Lake Threshold.",
        "sky_preset": {"turbidity": 2.65, "mie": 0.0095, "hour": 15.15, "fog_density": 0.00016, "grass_tint": [0.30, 0.50, 0.24]},
        "stations": [
            {
                "id": "threshold",
                "name": "Spider Lake Threshold — Hau-Gel Estuary Mouth, Silkhead Quay & Golden Web Woods",
                "synthetic": "og_threshold",
                "summary": "Humid Cfa mouth (+1,396 m, 1.35 atm, 1,929 mm) where the 640 m3/s Hau-Gel river opens into Spider Lake's eastern bay: hydrated Spider-Lake barge quay & Silkhead caravanserai, riparian gallery woods draped in golden Arachneapolita silk webs, Izani emerald/turquoise/feather trade cargo, and soaring raptors.",
                "stand_mode": "climax",
                "tree_guild": "broadleaf",
                "grass_density": 0.72,
                "understory_density": 0.68,
                "landform": "karst",
                "outcrop_density": 0.18,
            },
            {
                "id": "narrows",
                "name": "The Narrows & The Gate — Derbent Long Wall, Toll Fort & Hau-Gel Water-Gate",
                "synthetic": "og_narrows",
                "summary": "Narrowest pull-apart valley floor (+1,423 m, 1.34 atm, Cfa, px 1438,326) beneath 10-14 km Outer Wall scarps: braided Hau-Gel gravel bars spanned by the Tierhounds' wall-to-wall Derbent Long Wall, Toll Gate, arched Water-Gate & Gate-Shoulder Citadel, smoking Seed-Law fodder-burning pit, Runner-Bird Trickster Shrine on the God's Road, and Izani toll caravans.",
                "stand_mode": "open",
                "tree_guild": "broadleaf",
                "grass_density": 0.58,
                "understory_density": 0.48,
                "landform": "basalt",
                "outcrop_density": 0.24,
            },
            {
                "id": "tarn",
                "name": "Upper Gate Tarn — Jokulhlaup Giant Current Ripples, Erratics & Leaking Fungoids",
                "synthetic": "og_tarn",
                "summary": "Southern outburst-flood floor (+1,521 m, 1.33 atm, WH/Cfa, px 1544,474) beneath the 2.2 km Nursery Bench headwall scarp: clear Upper Gate Tarn waters, Channeled-Scablands giant current ripple gravel waves & balanced flood erratics, and one-way northward-leaking Outlands fungoid stragglers (pleat columns, cap-shrubs, deck caps) mingling with wind-flagged riparian woods.",
                "stand_mode": "open",
                "tree_guild": "broadleaf",
                "grass_density": 0.52,
                "understory_density": 0.46,
                "landform": "tor",
                "outcrop_density": 0.26,
            },
            {
                "id": "west-bench",
                "name": "West Bench — Warm Travertine Skarn Seeps, Singing Basalt Organ-Buttress & Caravanserai",
                "synthetic": "og_west_bench",
                "summary": "Hanging +2,100 m west fault bench (1.23 atm, Cfa/Csa, px 1441,306): five-stepped steaming cream-and-ochre travertine rimstone seep terraces, wind-sounding Arachnoid columnar basalt dike ribs ('Singing Organ-Buttress'), wind-flagged banner woods, and the Skarn-Seep Hanging Caravanserai where caravans await the Gate toll.",
                "stand_mode": "open",
                "tree_guild": "conifer",
                "grass_density": 0.44,
                "understory_density": 0.42,
                "landform": "hydrothermal",
                "outcrop_density": 0.28,
            },
        ],
    },
    {
        "id": "outlands",
        "name": "Outlands",
        "source": "biomes/outlands",
        "default_station": "fog-wall",
        "region_note": "Krator's isolated Socotran basin east of the Outer Wall (+705-4,450 m, 0.96-1.46 atm), home of the Coyote Men (Sunset, Sunrise, Valley & Peak tribes) and the one place on Krator where the native fungoid lineage became colonial: nine weighted Power-Voronoi mycelial colony types (32 role-specialized forms + 3 solitary decomposers) separated by bare dark 2-8 m zone-line seams guarded by comb-mast and scarlet ember wardens, co-evolved vertebrate-grade hexapods & ostriches, Muzo emerald / Persian turquoise / feather trade, and the aware House Colony haunting ruined Arcoindian II Trickster's House.",
        "sky_preset": {"turbidity": 2.45, "mie": 0.0085, "hour": 15.1, "fog_density": 0.00014, "grass_tint": [0.46, 0.38, 0.28]},
        "stations": [
            {
                "id": "fog-wall",
                "name": "The Fog Wall — 9-Colony Mycelial Mosaic, Veil-Cap Cloud Belt & Copper Open-Cast Pit",
                "synthetic": "ol_fog_wall",
                "summary": "South-facing windward escarpment transect (+4,080 m Dfb fog belt down to +3,180 m BWk copper shoulder): live ATMOS.fogBelt cloud band feeding 10-16 m Veil Caps, silver drip threads, gold night-lit Lantern Stalks & Pleat-Column cistern runners, Mast-colony Deck Caps & seam-lining Comb-Mast wardens, and Peak-tribe copper/turquoise open-cast pit benches crusted in Lace-Crust miners.",
                "stand_mode": "open",
                "tree_guild": "none",
                "grass_density": 0.32,
                "understory_density": 0.44,
                "landform": "mesa",
                "outcrop_density": 0.24,
            },
            {
                "id": "gems",
                "name": "The Gem Hills — Malachite-Banded Mesas, Muzo Emerald Benches & Peak-Tribe Adits",
                "synthetic": "ol_gems",
                "summary": "Arid S4 gem shoulder (+2,274 m, 1.20 atm, BWk): red-basalt-over-tuff mesas and structural fins banded vivid malachite & chrysocolla, five-bench open-cast Muzo emerald & Persian turquoise quarry with spoil fans, Peak-tribe adit portals & sorting sheds, Copper colonies (lacecrust miners strictly on ore/spoil, turquoise shelves, green fans, water drums), and rock-grazer hexapods.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.10,
                "understory_density": 0.28,
                "landform": "mesa",
                "outcrop_density": 0.30,
            },
            {
                "id": "mires",
                "name": "The Mires — Boreal String-Bog Muskeg, Ice-Cored Palsas & Coyote Winter Trapping Camp",
                "synthetic": "ol_mires",
                "summary": "Coldest wet flat boreal plateau (+3,885 m, 0.98 atm, Dfb, 1,160 mm): arcuate aapa string-bog sphagnum ridges and dark iron-tannin flark pools, frost-heaved ice-cored palsas & cut peat faces, dwarf bog-pine Comb Masts, Mire Pads, white woolly Frost Puffs, Coyote winter trapping camp with stacked peat fuel & bog-iron ore, and quaking sink + cold hazards.",
                "stand_mode": "sparse_margin",
                "tree_guild": "none",
                "grass_density": 0.42,
                "understory_density": 0.38,
                "landform": "hydrothermal",
                "outcrop_density": 0.14,
            },
            {
                "id": "nursery",
                "name": "The Nursery Bench — Outland-Bore Yardangs, Pod-Tower Hexapod Nests & 2.2 km Gap Scarp",
                "synthetic": "ol_nursery",
                "summary": "Dry BWk desert-pavement tableland (+3,963 m, 0.98 atm, 94 mm, px 1558,516) at the Outland Gate's head breaking off down a 2.2 km northern scarp: NNW-SSE streamlined yardangs cut by the night katabatic Outland Bore, spongy ochre Pod Towers, egg-studded orange Brood Pads, bone-violet Gall Stacks & Crust Rosettes tended by 6-limbed Nurser hexapods.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.08,
                "understory_density": 0.26,
                "landform": "pedestal",
                "outcrop_density": 0.22,
            },
            {
                "id": "plains",
                "name": "The Plains of Runners — Cold-Steppe Voronoi Mosaic, Scarlet Ember Seams & Rose Salt-Pan",
                "synthetic": "ol_plains",
                "summary": "High N1 cold steppe (+3,685 m, 1.01 atm, BSk) shelving SE into a polygonal rose-pink Brine-Film salt pan: cracked Power-Voronoi colonial territories of rust Needle-Fur & Grey Cushions bounded by bare dark 2-8 m zone-line seams, scarlet Ember warden hedges & contour-carved Coyote boundary stones, granite-basalt tors, Sunrise/Sunset herders' ostrich camp, and roaming ostrich & plaingrazer herds.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.48,
                "understory_density": 0.34,
                "landform": "tor",
                "outcrop_density": 0.20,
            },
            {
                "id": "river",
                "name": "The River — Valley-Tribe Bronze-Age Terraces, Mast Slopes & 705 m Mire-Pad Lake",
                "synthetic": "ol_river",
                "summary": "Perennial Outlands River (+712 to +705 m warm lake, 1.46 atm, BSh/Cfa): stone-kerbed irrigated bronze-age terraces and mud-brick homesteads of the Valley Tribe growing the only three ancestral Earth-like plants inside the basin (spring palm, withy willow, field weeds), alongside Mast-colony Deck Caps & Comb-Mast seams, hollow orange Pipe Reeds, Mire Pads, and night-cyan Glow Bells.",
                "stand_mode": "open",
                "tree_guild": "none",
                "grass_density": 0.56,
                "understory_density": 0.48,
                "landform": "karst",
                "outcrop_density": 0.16,
            },
            {
                "id": "house",
                "name": "Trickster's House — Half-Cave Ruined Arcoindian II Arcology, Aware Colony & Shun-Ring",
                "synthetic": "ol_house",
                "summary": "Cursed west-wall half-cave alcove over a +2,132 m mountain lake quay (1.20 atm, Cfa, px 1240,330) at the terminus of the God's Road: ruined Arcoindian II terraced arcology colonized by the inchoately aware House Colony (copper Lace-Crust tracing live circuit conduits, pulsing ember-orange Glow Tubes, Turquoise Shelves, night-cyan Glow Bells), encircled by canted turned-away Coyote shun stones, escalating misfortune luck hazard, and darting sacred Runner-Birds.",
                "stand_mode": "open",
                "tree_guild": "none",
                "grass_density": 0.28,
                "understory_density": 0.36,
                "landform": "mesa",
                "outcrop_density": 0.26,
            },
        ],
    },
    {
        "id": "rift",
        "name": "Rift",
        "source": "biomes/rift",
        "default_station": "savannah",
        "region_note": "Deep equatorial continental rift: tallgrass acacia savannas, closed-canopy gallery jungles, horst plateaus, and montane shoulders.",
        "sky_preset": {"turbidity": 2.9, "mie": 0.010, "hour": 15.3, "fog_density": 0.00018, "grass_tint": [0.38, 0.56, 0.24]},
        "stations": [
            {
                "id": "savannah",
                "name": "Acacia Rift Savanna & Tallgrass",
                "page": "biomes/rift/dist/rift-savannah.html",
                "summary": "Sun-drenched rift-floor tallgrass savanna with multi-age flat-top acacias and weathered rocky kopjes.",
                "stand_mode": "open",
                "tree_guild": "acacia",
                "grass_density": 0.95,
                "understory_density": 0.78,
                "landform": "breccia",
            },
            {
                "id": "jungle",
                "name": "Closed-Canopy Rift Floor Jungle",
                "page": "biomes/rift/dist/rift-jungle.html",
                "summary": "Climax equatorial rift rainforest dominated by buttressed veterans, dense ferns/palms, and shaded floor.",
                "stand_mode": "climax",
                "tree_guild": "broadleaf",
                "grass_density": 0.62,
                "understory_density": 0.98,
                "landform": "karst",
            },
            {
                "id": "floor",
                "name": "Great Rift Floor & Gallery River",
                "page": "biomes/rift/dist/rift.html",
                "summary": "Meandering rift river plain with riparian gallery trees at all growth stages and lush floodplain grass.",
                "stand_mode": "open",
                "tree_guild": "broadleaf",
                "grass_density": 0.88,
                "understory_density": 0.86,
                "landform": "breccia",
            },
            {
                "id": "plateau",
                "name": "Horst Plateau & Open Woodland",
                "page": "biomes/rift/dist/rift-plateau.html",
                "summary": "Intrarift fault-block tableland with open multi-age woodland, grass glades, and sandstone outcrops.",
                "stand_mode": "open",
                "tree_guild": "acacia",
                "grass_density": 0.80,
                "understory_density": 0.74,
                "landform": "mesa",
            },
            {
                "id": "highland",
                "name": "Rift Shoulder & Montane Forest",
                "page": "biomes/rift/dist/rift-highland.html",
                "summary": "Cooler uplifted rift-wall shoulder with dense mature montane forest and mossy granite tors.",
                "stand_mode": "climax",
                "tree_guild": "conifer",
                "grass_density": 0.72,
                "understory_density": 0.88,
                "landform": "tor",
            },
            {
                "id": "maze",
                "name": "Cube Plateau — Subterranean Gypsum Maze & Dolines",
                "page": "biomes/rift/dist/rift-maze.html",
                "view_name": "The gypsum maze",
                "box_half": 220,
                "host_export": "all",
                "summary": "Joint-controlled hypogene evaporite gypsum maze cave beneath Cube's horst plateau: intersecting phreatic galleries, collapse doline skylights, selenite wall crusts, and a rumoured old Tungang drystone chamber.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.10,
                "landform": "karst",
            },
        ],
    },
    {
        "id": "riftrim",
        "name": "Rift Rim",
        "source": "biomes/riftrim",
        "default_station": "escarpment",
        "region_note": "2,000 m uplifted escarpment crowning the Rift: hanging lakes, spray gorges, meadow benches, geothermal birch groves, and tors.",
        "sky_preset": {"turbidity": 2.3, "mie": 0.007, "hour": 15.0, "fog_density": 0.00016, "grass_tint": [0.36, 0.54, 0.27]},
        "stations": [
            {
                "id": "lakes",
                "name": "Hanging Rim Paternoster Lakes",
                "page": "biomes/riftrim/dist/riftrim-lakes.html",
                "summary": "Chain of clear rock-basin rim tarns bordered by sedge meadows and multi-age conifer stands.",
                "stand_mode": "open",
                "tree_guild": "conifer",
                "grass_density": 0.86,
                "understory_density": 0.82,
                "landform": "tor",
            },
            {
                "id": "pass",
                "name": "High Rim Wind-Gap Pass",
                "page": "biomes/riftrim/dist/riftrim-pass.html",
                "summary": "Breezy escarpment notch with wind-flagged saplings/elders, alpine tussocks, and fault-scarp boulders.",
                "stand_mode": "open",
                "tree_guild": "subalpine_gnarled",
                "grass_density": 0.68,
                "understory_density": 0.70,
                "landform": "breccia",
            },
            {
                "id": "gorge",
                "name": "Rim Cataract Gorge & Spray Woods",
                "page": "biomes/riftrim/dist/riftrim-gorge.html",
                "summary": "Deep waterfall gorge incising the rim wall with lush spray-zone climax canopy and fern banks.",
                "stand_mode": "climax",
                "tree_guild": "broadleaf",
                "grass_density": 0.74,
                "understory_density": 0.92,
                "landform": "breccia",
            },
            {
                "id": "hearths",
                "name": "Rim Geothermal Hearths & Thermosynthetic Discs",
                "page": "biomes/riftrim/dist/riftrim-hearths.html",
                "summary": "Steaming rim-fault thermal discs (+3,500-3,700 m): thermosynthetic hearth trees with silvered day spindles & black zenith-opening night/eclipse radiator fans, concentric white dead-stalk migration rings, boil cups, ember mats, coal moss, stokers, noon-tilting shade caps, and nocturnal hearth hexapods.",
                "stand_mode": "open",
                "tree_guild": "broadleaf",
                "grass_density": 0.72,
                "understory_density": 0.84,
                "landform": "hydrothermal",
            },
            {
                "id": "ledge",
                "name": "Ledge — Dalab Genepriest Hearth-Study Outpost",
                "page": "biomes/riftrim/dist/riftrim.html",
                "box_center": [320, -2640],
                "box_half": 260,
                "target_hint": [380, -2600],
                "host_export": "all",
                "summary": "Ledge escarpment bench above the Rift where Dalab genepriests maintain a cold-chain field laboratory studying the thermosynthetic partner genes, brine enzymes, and tallow wax of the Rim's hearth trees alongside light-piping glass forest specimens.",
                "stand_mode": "open",
                "tree_guild": "conifer",
                "grass_density": 0.78,
                "understory_density": 0.80,
                "landform": "breccia",
            },
            {
                "id": "escarpment",
                "name": "Rift Rim Overlook & Meadow Bench",
                "page": "biomes/riftrim/dist/riftrim.html",
                "summary": "Dramatic rim precipice with lush subalpine grass sward, multi-age conifers, and cliff-edge tors.",
                "stand_mode": "open",
                "tree_guild": "conifer",
                "grass_density": 0.90,
                "understory_density": 0.80,
                "landform": "breccia",
            },
            {
                "id": "barrens",
                "name": "Wind-Scoured Rim Barrens & Tors",
                "page": "biomes/riftrim/dist/riftrim-barrens.html",
                "summary": "Exposed granite-gneiss rim summit with frost-riven tors, heath cushions, and stunted leeward saplings.",
                "stand_mode": "sparse_margin",
                "tree_guild": "subalpine_gnarled",
                "grass_density": 0.36,
                "understory_density": 0.52,
                "landform": "tor",
            },
            {
                "id": "fowlers",
                "name": "The Fowlers — North Rim Cliff-Ledge Village & Tarn",
                "page": "biomes/riftrim/dist/riftrim-fowlers.html",
                "view_name": "The lake under the wall",
                "box_half": 280,
                "host_export": "all",
                "summary": "North Glass-Rim cliff-foot tarn & Fellgang cliff-fowlers' hamlet: sheer bird-nesting fault wall, rope-crane fowler stances, light-piping glass-column trees, and subalpine conifer benches.",
                "stand_mode": "open",
                "tree_guild": "conifer",
                "grass_density": 0.72,
                "understory_density": 0.78,
                "landform": "breccia",
            },
            {
                "id": "ice",
                "name": "South Black-Rim Frozen Lake & Giant Groundsel Hollows",
                "page": "biomes/riftrim/dist/riftrim-ice.html",
                "view_name": "The cold lake",
                "box_half": 280,
                "host_export": "all",
                "summary": "South Black-Rim high periglacial lake (+4,477 m, ET): dark basalt frost-shattered shore, seasonal lake-ice plates, and sheltered thermal hollows of giant rosette groundsels.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.18,
                "understory_density": 0.32,
                "landform": "tor",
            },
            {
                "id": "icecut",
                "name": "The Ice-Cutters — South Rim Quarry Tarn & Ice Sleds",
                "page": "biomes/riftrim/dist/riftrim-icecut.html",
                "view_name": "The Ice-cutters (station 9)",
                "box_half": 280,
                "host_export": "all",
                "summary": "Fellgang ice-harvesters' settlement on the South Rim's high frozen lake: sawed clear-ice quarry channels, insulated sawdust ice-houses, hauling sledges, and frost-hardy alpine rosettes.",
                "stand_mode": "sparse_margin",
                "tree_guild": "subalpine_gnarled",
                "grass_density": 0.24,
                "understory_density": 0.38,
                "landform": "tor",
            },
        ],
    },
    {
        "id": "ringisles",
        "name": "Ring Sea Isles",
        "source": "biomes/ringisles",
        "default_station": "atoll-pass-motu",
        "region_note": "Oceanic volcanic shields, makatea coral atolls, and geothermal spice islands scattered across the 1.93 atm Ring Sea: turquoise coral-head lagoons & Islander drua fish-camps, steaming leeward geyser salt-works, 400 m basalt amphitheatre headwall waterfalls, and lush breadfruit-clove-pandanus spice bays.",
        "sky_preset": {"turbidity": 3.05, "mie": 0.013, "hour": 15.25, "fog_density": 0.00020, "grass_tint": [0.25, 0.56, 0.24]},
        "stations": [
            {
                "id": "atoll-pass-motu",
                "name": "Atoll Reef Pass, Coral Motu & Patch Reefs",
                "page": "biomes/ringisles/dist/ringisles-lagoon.html",
                "view_name": "The north-east motu",
                "box_half": 300,
                "host_export": "all",
                "summary": "1.93 atm Ring Sea coral atoll pass: blinding white coral-sand motu, coconut & stilt-rooted pandanus groves, turquoise lagoon patch reefs, Islander double-hulled drua & Kautoa royal shell-mint drill rig, giant 1 m coconut crabs, sea lions, and stack petrels.",
                "stand_mode": "open",
                "tree_guild": "palm",
                "grass_density": 0.64,
                "understory_density": 0.84,
                "landform": "karst",
            },
            {
                "id": "geyser-salt-isle",
                "name": "Geyser Vent, Leeward Salt Pan & Brine Works",
                "page": "biomes/ringisles/dist/ringisles.html",
                "view_name": "The geyser field",
                "box_half": 280,
                "host_export": "all",
                "summary": "Rain-shadow leeward volcanic coast (1.92 atm): steaming silica geyserite cones, pink-and-white solar evaporation salt pans, Islander brine-boiling racks, geothermal maleo birds incubating eggs in hot volcanic sand, land crabs, and isle tortoises.",
                "stand_mode": "sparse_margin",
                "tree_guild": "palm",
                "grass_density": 0.34,
                "understory_density": 0.52,
                "landform": "hydrothermal",
            },
            {
                "id": "high-valley-falls",
                "name": "High Shield Amphitheatre & 400 m Headwall Falls",
                "page": "biomes/ringisles/dist/ringisles-high.html",
                "view_name": "The falls off the headwall",
                "box_half": 320,
                "host_export": "all",
                "summary": "Kauai-like fluted basalt shield amphitheatre (1.78 atm): twin 400 m silver waterfalls plunging into a fern-and-taro plunge basin beneath buttressed rainforest giants, traveler's fan-bananas, scarlet bromeliads, Meganeura dragonflies, and manta sky-rays.",
                "stand_mode": "climax",
                "tree_guild": "rainforest",
                "grass_density": 0.84,
                "understory_density": 0.96,
                "landform": "basalt",
            },
            {
                "id": "windward-spice-bay",
                "name": "Windward Mangal Lagoon, Tide Pools & Spice Gardens",
                "page": "biomes/ringisles/dist/ringisles.html",
                "view_name": "The mangrove lagoon",
                "box_half": 280,
                "host_export": "all",
                "summary": "Trade-wind drenched spice cove (1.93 atm): stilt-rooted Rhizophora mangrove lagoon, solution-notched makatea coral mushroom stacks, terraced breadfruit, clove & wild ranj spice gardens, Islander stilt-houses & oruwa outriggers, taro pigs, and giant coconut crabs.",
                "stand_mode": "climax",
                "tree_guild": "rainforest",
                "grass_density": 0.78,
                "understory_density": 0.94,
                "landform": "karst",
            },
        ],
    },
    {
        "id": "savage-hyperjungle",
        "name": "Savage Hyperjungle",
        "source": "biomes/hyperjungle",
        "default_station": "cathedral-canopy",
        "region_note": "Mav's-Refuge-standard climax equatorial-basin hyperjungle along the 1.90-1.93 atm Ring Sea coast (pO2 ~ 0.40 atm, 0.75 g): 380-480 m Ironbark, Ghostwood, rainbow Prism-Gum, Gate-Baobab, and Cathedral Comb-Fig emergents over flooded varzea blackwater, elephant-trampled megafauna bais, Beast-Rider coquina-bluff lagoon roosts, and Hook's Cataclysm-drowned mangrove ship graveyard.",
        "sky_preset": {"turbidity": 3.5, "mie": 0.015, "hour": 15.5, "fog_density": 0.00028, "grass_tint": [0.22, 0.50, 0.19]},
        "stations": [
            {
                "id": "cathedral-canopy",
                "name": "Cathedral Figs, 480 m Comb Trees & Girder Ruin",
                "page": "biomes/hyperjungle/dist/hyperjungle-savage.html",
                "box_center": [-220, 220],
                "target_hint": [-220, 260],
                "box_half": 300,
                "host_export": "all",
                "summary": "Deep 1.91 atm climax hyperjungle floor under 480 m buttressed Ironbarks, rainbow Prism-Gums, violet-raceme Ghostwoods, and golden-comb Cathedral Figs engulfing a moss-shrouded Ancient girder truss: sky-pitchers, carrion arums, glowing nurse-log fungi, giant emperor hornets, Arthropleura millipedes, and Beast-Rider baobab capstan rig.",
                "stand_mode": "climax",
                "tree_guild": "rainforest",
                "grass_density": 0.76,
                "understory_density": 1.0,
                "landform": "karst",
            },
            {
                "id": "flooded-varzea",
                "name": "Flooded Varzea Forest & Blackwater Oxbow",
                "page": "biomes/hyperjungle/dist/hyperjungle-lake.html",
                "box_half": 280,
                "host_export": "all",
                "summary": "Tannin-rich mirror blackwater oxbow & flooded varzea gallery (1.92 atm): stilt-rooted kapoks, descending banyan prop-root colonnades, candelabra cecropias, giant floating lily pads, rain-rippled shallows, 2.4 m eurypterids, forest tapirs, Meganeura dragonflies, and Beast-Rider river canoes.",
                "stand_mode": "climax",
                "tree_guild": "rainforest",
                "grass_density": 0.82,
                "understory_density": 0.96,
                "landform": "karst",
            },
            {
                "id": "great-bai",
                "name": "Great Megafauna Bai, Mud Wallows & Salt Licks",
                "page": "biomes/hyperjungle/dist/hyperjungle-savage.html",
                "view_name": "The bai",
                "box_half": 300,
                "host_export": "all",
                "summary": "Sun-shafted mineral-spring clearing (bai) kept open inside the 450 m hyperjungle wall by congregating megafauna (1.91 atm): red-laterite salt licks, rain-dimpled mud wallows, Gate-Baobabs with gourd pods, jungle mammoths, threehorn tricorns, armoured glyptodonts, staghorn beetles, and canopy pterosaurs.",
                "stand_mode": "open",
                "tree_guild": "rainforest",
                "grass_density": 0.88,
                "understory_density": 0.90,
                "landform": "karst",
            },
            {
                "id": "hook-ship-graveyard",
                "name": "Hook Mangrove Ship Graveyard — Drowned Cataclysm Lagoon, Rusted Ancient Hulks & Hukoa Salvage",
                "synthetic": "savage_hook_ship_graveyard",
                "summary": "Cataclysm-drowned brackish mangrove swamp behind Hook's southern Ring Sea spit (px 537,596; -1,495 m, 1.92 atm): seven rusted Ancient steel freighters, split coasters, rolled bilge hulks, and scavenged 11-rib skeletons grounded across tidal blackwater mudbars, strangled by arching stilt-root mangroves, descending banyan & cathedral-fig root curtains, and scarlet bromeliads, worked by a Hukoa plate-cutters' salvage landing & moored Ring Sea boats.",
                "stand_mode": "climax",
                "tree_guild": "rainforest",
                "grass_density": 0.62,
                "understory_density": 0.92,
                "landform": "karst",
                "outcrop_density": 0.14,
            },
            {
                "id": "talon-bluff",
                "name": "Talon Coquina-Bluff & Beast-Rider Lagoon Roost",
                "synthetic": "savage_talon_bluff",
                "summary": "Coastal Savage Hyperjungle headland (1.93 atm) where 400 m Prism-Gum and Ironbark canopy breaks directly onto a 16 m cream coquina-limestone sea-cliff & libration-notched Talon sea stacks above a turquoise coral-reef lagoon: spring cascade notch, Beast-Rider Quetzalcoatlus sky-roost platforms, beached waa outriggers, and Tl'aai glyph totems.",
                "stand_mode": "climax",
                "tree_guild": "rainforest",
                "grass_density": 0.80,
                "understory_density": 0.96,
                "landform": "karst",
            },
            {
                "id": "central-canopy",
                "name": "Central Hyperjungle — Overall Multi-Strata Canopy & Floor",
                "page": "biomes/hyperjungle/dist/hyperjungle.html",
                "box_half": 280,
                "host_export": "all",
                "summary": "Type-section central equatorial hyperjungle (1.90 atm, 0.75 g): full five-tier emergent Ironbark, Prism-Gum and Ghostwood vault, liana catenaries, buttress-root clearings, and dense giant-arthropod understory.",
                "stand_mode": "climax",
                "tree_guild": "rainforest",
                "grass_density": 0.78,
                "understory_density": 0.98,
                "landform": "karst",
            },
        ],
    },
    {
        "id": "seouterwall",
        "name": "SE Outer Wall",
        "source": "biomes/seouterwall",
        "default_station": "gatetarn",
        "region_note": "Crystalline ring-fault cordillera (+3,590-5,200 m) dividing the Bowl and the Catch: the Godsgate & Bab al-Hawa Vent-Shaft, five Highland Tarn Oases (Gate-Bell, Amber-Sinter, Mirror-Slump, Jade-Karst Polje, Copper-Vein), and rime-swept megabreccia ramparts.",
        "sky_preset": {"turbidity": 2.35, "mie": 0.007, "hour": 15.15, "fog_density": 0.00013, "grass_tint": [0.44, 0.52, 0.30]},
        "stations": [
            {
                "id": "ambertarn",
                "name": "Oasis 2: Amber-Sinter Tarn & Steaming Rimstone Steps",
                "page": "biomes/seouterwall/dist/seouterwall-ambertarn.html",
                "summary": "Geothermal cordilleran tarn (+3,940 m) fed by 92 degC amber and ochre fault springs spilling west down 12 scalloped opaline-iron rimstone terraces, rim-form Hearth trees, puya rosettes, and caravan halt.",
                "stand_mode": "open",
                "tree_guild": "subalpine_gnarled",
                "grass_density": 0.46,
                "understory_density": 0.62,
                "landform": "hydrothermal",
                "host_export": "all",
                "box_center": [120, -280],
                "box_half": 320,
                "target_hint": [180, -310],
            },
            {
                "id": "coppertarn",
                "name": "Oasis 5: Copper-Vein Tarn & Malachite Skarn Waterfall",
                "page": "biomes/seouterwall/dist/seouterwall-coppertarn.html",
                "summary": "Peacock-blue mineral cirque tarn (+3,820 m, headwaters of Waita Guli) beneath a 150 m megabreccia headwall veined with malachite, azurite, and chalcopyrite, verdigris waterfall, terminal moraine dam, and stone-pine krummholz.",
                "stand_mode": "sparse_margin",
                "tree_guild": "subalpine_gnarled",
                "grass_density": 0.32,
                "understory_density": 0.50,
                "landform": "breccia",
                "host_export": "all",
                "box_center": [-60, -320],
                "box_half": 340,
                "target_hint": [-140, -280],
            },
            {
                "id": "gatetarn",
                "name": "Oasis 1: Tarn of the Gate-Bell & Titanium-Basalt Cirque",
                "page": "biomes/seouterwall/dist/seouterwall-gatetarn.html",
                "summary": "Glacial cirque tarn (+3,680 m) dammed by black basalt till beneath a 140 m bowed titanium-basalt & orange palagonite headwall, Gate-Bell waterfall & meltwater brook, feather-grass steppe, and leeward larch stands.",
                "stand_mode": "open",
                "tree_guild": "conifer",
                "grass_density": 0.58,
                "understory_density": 0.70,
                "landform": "basalt",
                "host_export": "all",
                "box_center": [-360, -320],
                "box_half": 320,
                "target_hint": [-340, -260],
            },
            {
                "id": "jadecrest",
                "name": "Oasis 4: Jade-Karst Polje, Limestone Cliffs & Resurgence Cave",
                "page": "biomes/seouterwall/dist/seouterwall-jadecrest.html",
                "summary": "Sunken +4,380 m ET reef-limestone karst amphitheatre rafted into the crater rim: fluted 110 m pale karst cliffs, +9 degC cave resurgence brook, milky-emerald Jade Tarn, felsenmeer limestone blocks, and hardy alpine cushions.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.18,
                "understory_density": 0.34,
                "landform": "karst",
                "host_export": "all",
                "box_center": [-20, -420],
                "box_half": 340,
                "target_hint": [-110, -360],
            },
            {
                "id": "mirrorscarp",
                "name": "Oasis 3: Mirror-Slump Tarn & 150 m Pseudotachylite Fault-Mirror",
                "page": "biomes/seouterwall/dist/seouterwall-mirrorscarp.html",
                "summary": "Back-tilted slump-trench tarn (+4,120 m) beneath a 150 m uphill-facing fault mirror of polished black friction-melt pseudotachylite glass throwing noon light onto sunny puya talus, spall heaps, and willow strand.",
                "stand_mode": "sparse_margin",
                "tree_guild": "subalpine_gnarled",
                "grass_density": 0.24,
                "understory_density": 0.48,
                "landform": "breccia",
                "host_export": "all",
                "box_center": [120, 480],
                "box_half": 340,
                "target_hint": [80, 620],
            },
            {
                "id": "crest",
                "name": "SE Outer Wall High Divide, Rime Crags & Cloud Scrub",
                "page": "biomes/seouterwall/dist/seouterwall.html",
                "summary": "Main SE Outer Wall cordilleran crest (+4,450 m) where rime-feathered megabreccia buttresses, scree chutes, wind-flagged krummholz, and bunchgrass ledges command the divide.",
                "stand_mode": "sparse_margin",
                "tree_guild": "subalpine_gnarled",
                "grass_density": 0.36,
                "understory_density": 0.56,
                "landform": "breccia",
                "host_export": "all",
            },
            {
                "id": "babalhawa",
                "name": "The Godsgate & Bab al-Hawa Vent-Shaft Sanctuary",
                "page": "biomes/seouterwall/dist/seouterwall.html",
                "summary": "Trans-cordilleran Godsgate saddle (+3,590 m, 1.02 atm) between the Bowl and the Catch: broken 30 m Ancient cyclopean highway & parabolic wind-baffles, 40 m warm-drafting Bab al-Hawa bore shaft collar, Four-Tongue rime stele, and sheltering caravans.",
                "stand_mode": "sparse_margin",
                "tree_guild": "subalpine_gnarled",
                "grass_density": 0.30,
                "understory_density": 0.50,
                "landform": "breccia",
                "host_export": "all",
                "box_center": [0, 0],
                "box_half": 280,
                "target_hint": [0, 0],
            },
        ],
    },
    {
        "id": "siphon-pits",
        "name": "Siphon Pits",
        "source": "biomes/siphon-pits",
        "default_station": "pitfloor",
        "region_note": "Bipartite volcano-tectonic province (+1,850-4,642 m) divided by the 1,850 m Ostrukh Fault Wall: down-dropped NW loess terraces & Lake Ostrukh's steaming winter polynya farmed by Yuni colonists and Ghaunt-Oxen, and the subpolar SE flood-basalt plateau perforated by 420 m-deep cryomagmatic/piston-collapse maars capped by warm amber inversion fog and 30 m machine-wax Woolly Siphon chimney trees.",
        "sky_preset": {"turbidity": 2.55, "mie": 0.0095, "hour": 14.9, "fog_density": 0.00015, "grass_tint": [0.42, 0.52, 0.30]},
        "stations": [
            {
                "id": "terraces",
                "name": "Ostrukh Terraces — Meltwater Braids & Yuni Loess Farmsteads",
                "page": "biomes/siphon-pits/dist/siphon-pits-terraces.html",
                "summary": "Down-dropped NW loess graben (+2,157 m, 1.22 atm, Cwb, +15 degC): braided Stalker-glacier meltwater channels, 2.4 m contour loess terraces of frostoat, emmer, helix-bean & maar-yam, wax-sheathed braid-straw & dwarf blue willow, yoked Woolly Ghaunt-Ox plough teams, and embodied Yuni Musgum & basalt farmsteads.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.52,
                "understory_density": 0.38,
                "landform": "pedestal",
                "outcrop_density": 0.10,
                "host_export": "all",
                "box_center": [180, 110],
                "box_half": 340,
                "target_hint": [160, 40],
            },
            {
                "id": "polynya",
                "name": "Ostrukh-on-Water — Geothermal Polynya Shore, Qanats & Wax Quay",
                "page": "biomes/siphon-pits/dist/siphon-pits-polynya.html",
                "summary": "Terraced loess bluffs (+1,925 m) descending 75 m to Lake Ostrukh (+1,850 m, 1.26 atm, Cwb): winter-dawn frost smoke over steaming fault-spring polynya leads, 0.9 m shore-ice fringe melted by daylighting 12 degC qanat outfalls, steam-lead wax bladders, and embodied Yuni + Geomancer lakefront granaries, stone quay, and machine-wax caravan yard.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.46,
                "understory_density": 0.36,
                "landform": "pedestal",
                "outcrop_density": 0.10,
                "host_export": "all",
                "box_half": 340,
            },
            {
                "id": "gjar-siphon-hinge",
                "name": "Singing Gjar to Siphon Rim — Cryomagmatic Pit-Chain & Roper Homestead",
                "synthetic": "siphon_gjar_hinge",
                "summary": "SW plateau rift-to-maar transition (+3,480 to +3,920 m, Dfc/ET): boiling-quartz dilational gjar tension fissure propagating onto permafrost flood-basalt and detonating into twin cryomagmatic pit-chain craters, frost-wedge polygons, sheltered leeward Yuni Roper Relay Homestead with fumarole hypocaust & cold-frame maar-yam beds, Ghaunt-Ox corral, and Flenser-Hounds.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.14,
                "understory_density": 0.24,
                "landform": "basalt",
                "outcrop_density": 0.22,
            },
            {
                "id": "pitfloor",
                "name": "Siphon Maar Floor — Thermal Inversion Hothouse, Woolly Siphons & Wax Works",
                "page": "biomes/siphon-pits/dist/siphon-pits.html",
                "summary": "420 m-deep, 3 km-wide stepped columnar-basalt maar (+2,277 m floor beneath +2,580 m warm amber inversion lid, 1.20 atm, Cfa, +18 degC): 96 degC boiling sinter-cone geyser & mud pots, 5-stage 30 m Woolly Siphon chimney trees & wax-pot/bellows-root guild, walk-in split Amethyst Geode block, Pipe-Borer warrens, and Pit-Head 04 Sulfur-Wax Cauldron Works.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.08,
                "understory_density": 0.28,
                "landform": "hydrothermal",
                "outcrop_density": 0.18,
                "host_export": "all",
                "box_center": [210, -190],
                "box_half": 340,
                "target_hint": [290, -240],
            },
            {
                "id": "arete",
                "name": "The Arete Way — Knife-Edge Inter-Maar Bridge & Rim Windlass",
                "page": "biomes/siphon-pits/dist/siphon-pits-arete.html",
                "summary": "Subpolar flood-basalt plateau (+4,269 m, 0.94 atm, ET, -5 degC) where two 420 m-deep coalescing maars leave a razor-thin 6.0 m columnar-basalt septum bridge: black-rime iron safety stanchions & catenary chains, Rim Windlass Gantry lowering roper cradles, rim-wax xeno crusts, and stalking Flenser-Hound ambush pairs.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.10,
                "landform": "basalt",
                "outcrop_density": 0.16,
                "host_export": "all",
                "box_center": [-250, 0],
                "box_half": 320,
                "target_hint": [-380, 0],
            },
            {
                "id": "scarp",
                "name": "The Scarp Pass — Ostrukh Fault Wall, Frost Polygons & Tollhouse",
                "page": "biomes/siphon-pits/dist/siphon-pits-scarp.html",
                "summary": "1,850 m hexagonal columnar-basalt Ostrukh dividing fault (+3,289 m, 1.06 atm, Dsc, +4 degC): 16-switchback dry-stone parapet caravan road climbing the notched ravine scree fan, periglacial Voronoi frost polygons & solifluction lobes, rime-feather wirebush, wild Woolly Ghaunt-Ox herds, and rock-cut Yuni/Geomancer toll caravansary.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.12,
                "understory_density": 0.22,
                "landform": "basalt",
                "outcrop_density": 0.24,
                "host_export": "all",
                "box_half": 340,
            },
        ],
    },
    {
        "id": "slabfields",
        "name": "Slab Fields",
        "source": "biomes/slabfields",
        "default_station": "foot",
        "region_note": "Lithospheric flexural stress hinge uniting Siphon Pits and Loom Chasms (+1,350-5,370 m): heat-pipe burial shortening shoves up Io-style asymmetric 2 km tilted flood-basalt crustal slabs (The Anvil, The Leaner, The Halves, The Backstop) with long-runout sturzstrom megablock aprons, bradyseismic paterae, fault-cleaved Siphon-Breach maars, pinching Loom warp heads, and Yuni outlaw fortresses & relay homesteads.",
        "sky_preset": {"turbidity": 2.25, "mie": 0.0072, "hour": 15.1, "fog_density": 0.00011, "grass_tint": [0.46, 0.52, 0.28]},
        "stations": [
            {
                "id": "relay-corridor",
                "name": "Ostrukh-Weave Relay — En-Echelon Basalt Ramp & Yuni Qanat Homestead",
                "synthetic": "slab_relay_corridor",
                "summary": "Western corridor-to-bench structural transition (+2,020 to +2,480 m, BSk/Cwb) where Siphon Pits' fault scarp transforms via overlapping en-echelon tilted basalt relay ramps into Loom Chasms' monocline: daylighting Yuni qanat & windcatcher, terraced emmer/flax/saffron/woad fields, Musgum & dyer-yard homestead, poplar windbreaks, Ghaunt-Oxen, and camel wagons.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.44,
                "understory_density": 0.34,
                "landform": "basalt",
                "outcrop_density": 0.18,
            },
            {
                "id": "foot",
                "name": "The Anvil's Foot — 2 km Tilted Flood-Basalt Slab & Sturzstrom Megablocks",
                "page": "biomes/slabfields/dist/slabfields.html",
                "summary": "Middle Bench (+3,290 m, 1.07 atm, Dsc) beneath The Anvil's 1,990 m N-facing KSlab thrust cliff (+5,356 m crest, 7 deg S dip, wandering ledges & fresh collapse scar): 3.6 km sturzstrom rockslide apron with 68-116 m megablocks & walk-in cold talus caves, 9 toe springs, CO2-void lung/chimney xeno guild, and Ghaunt-Ox & Scree-Runner wildlife.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.22,
                "understory_density": 0.28,
                "landform": "basalt",
                "outcrop_density": 0.26,
                "host_export": "all",
                "box_center": [150, 420],
                "box_half": 360,
                "target_hint": [150, 580],
            },
            {
                "id": "halves",
                "name": "The Halves — Strike-Slip Split Slabs, Pull-Apart Patera & Ranjos Outlaw Seat",
                "page": "biomes/slabfields/dist/slabfields-halves.html",
                "summary": "Hi'iaka-style strike-slip split flood-basalt slab (+4,674 m NW & +4,875 m SE crests, 9.1 deg S ramps) framing +3,102 m pull-apart Halves' Patera and CO2 pit-chain hollows: sturzstrom collapse apron, fault-seep xeno corals & CO2 bells, and the fortified Yuni Ranjos/Bushis Outlaws' Seat, choke guardhouse, and signal-mirror crow's-nest.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.16,
                "understory_density": 0.24,
                "landform": "basalt",
                "outcrop_density": 0.26,
                "host_export": "all",
                "box_center": [320, 420],
                "box_half": 360,
                "target_hint": [460, 560],
            },
            {
                "id": "leaner",
                "name": "The Leaner — Bradyseismic Tilting Slab, Tilted Strandlines & Leaning Watch-Ruin",
                "page": "biomes/slabfields/dist/slabfields-leaner.html",
                "summary": "Actively tilting 30 deg ENE slab (+2,110 m corridor to +3,355 m crest, 1.23 atm, BSk) lifted 25 cm/yr over an inflating magmatic sill: open crest tension cracks, SSE-sloshed ramp ponds, Leaner's Patera (+1,997 m) with 3 ENE-tilted strandline berms & H2S/CO2 springs, visibly leaning Ancient/Yuni masonry watch-station ruins, and passing Spindle-Ostrukh caravans.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.24,
                "understory_density": 0.28,
                "landform": "basalt",
                "outcrop_density": 0.22,
                "host_export": "all",
                "box_half": 340,
            },
            {
                "id": "siphon-breach",
                "name": "The Siphon-Breach — Fault-Cleaved Maar, Travertine Dam & Yuni Oasis Homestead",
                "synthetic": "slab_siphon_breach",
                "summary": "Slabfields Planned Station 4 (+2,040 m warm maar lake, 1.24 atm, Cwb oasis) where pit volcanism and chasm faulting collide: horseshoe phreatomagmatic maar-diatreme cleaved open on the north by a Loom normal fault, dammed by a +2,050 m terraced white travertine sill, spilling south as Ostrukh Riba, northernmost 5-stage Woolly Siphon refuge grove, and Yuni oasis homestead & bathhouse ford.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.48,
                "understory_density": 0.38,
                "landform": "hydrothermal",
                "outcrop_density": 0.18,
            },
            {
                "id": "warp-head",
                "name": "The Warp Head — Pinching Chasm Amphitheatre, Living Cables & Silicified Needles",
                "synthetic": "slab_warp_head",
                "summary": "Slabfields Planned Station 5 (+1,460 m chasm floor beneath +2,080 m Lower Basalt Bench, 1.33 atm, BWk): southernmost Loom extensional warp graben pinching out southward into a sheer spring-sapped box-canyon amphitheatre, cold red-bole aquifer spring fading into evaporite crust, southernmost living-cable canopy & Cable-Stryders, and 35 m hydrothermal silicified loess/tuff needles.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.14,
                "understory_density": 0.24,
                "landform": "basalt",
                "outcrop_density": 0.24,
            },
        ],
    },
    {
        "id": "stalker-gate",
        "name": "Stalker Range / Gate",
        "source": "biomes/stalker-gate",
        "default_station": "defiles",
        "region_note": "Strike-slip fault corridor slicing the 10 km Stalker Range between Catch and Bowl: Snaky Defiles, Gatehouse junction, and Lake Vapora.",
        "sky_preset": {"turbidity": 2.5, "mie": 0.0085, "hour": 15.1, "fog_density": 0.00013, "grass_tint": [0.40, 0.52, 0.29]},
        "stations": [
            {
                "id": "vapora",
                "name": "Lake Vapora Geothermal Caldera",
                "synthetic": "vapora",
                "summary": "Warm volcanic pull-apart caldera lake (+1,910 m) ringed by steaming sinter benches, sedges, and multi-age conifers.",
                "stand_mode": "open",
                "tree_guild": "conifer",
                "grass_density": 0.78,
                "understory_density": 0.84,
                "landform": "hydrothermal",
            },
            {
                "id": "north-col",
                "name": "North Col & Rangers' Last Cairn Overlook",
                "synthetic": "north-col",
                "summary": "High fault saddle and Gate Tarn (+2,460 m) beneath sheer Stalker Range breccia ramparts: Rangers' Last Cairn sill-stones, unmanned day-march stone bothy, stunted krummholz, and Yuni Ranger scouts.",
                "stand_mode": "sparse_margin",
                "tree_guild": "subalpine_gnarled",
                "grass_density": 0.44,
                "understory_density": 0.58,
                "landform": "breccia",
            },
            {
                "id": "gatehouse",
                "name": "The Gatehouse Four-Way Pass & Kept Wayhouse",
                "synthetic": "gatehouse",
                "summary": "Tectonic X-junction (+1,520 m) where main W-E and NE-SW strike-slip faults cross around spring pools: fortified Kept Wayhouse & riveted cistern, pneumatic gate-gun turret, and converging Yuni/Dasri caravans.",
                "stand_mode": "open",
                "tree_guild": "conifer",
                "grass_density": 0.68,
                "understory_density": 0.76,
                "landform": "breccia",
            },
            {
                "id": "defiles",
                "name": "The Snaky Defiles & Wayhouse Floor",
                "synthetic": "defiles",
                "summary": "85 m wide strike-slip canyon floor (+1,480 m) winding between sheer stepped breccia walls, brook braids, Kept Wayhouse refuge, and heavily escorted caravan trains.",
                "stand_mode": "open",
                "tree_guild": "subalpine_gnarled",
                "grass_density": 0.58,
                "understory_density": 0.72,
                "landform": "breccia",
            },
        ],
    },
    {
        "id": "swbay",
        "name": "SW Bay",
        "source": "biomes/swbay",
        "default_station": "fungoid-shore",
        "region_note": "Humid carbonate-and-skarn embayment of the SW Ring Sea (1.87-1.93 atm, 0.75 g) ruled by Voth chitin-wrights: giant tiered bioluminescent Cap-Trees & Weeping-Wisps along the fungoid shore, Meghalaya-style living-root bridges across travertine cataracts, 12 m red-clay termite cathedrals on parasol savanna, and uplifted epidote-garnet skarn-marble quarries.",
        "sky_preset": {"turbidity": 3.4, "mie": 0.0145, "hour": 15.4, "fog_density": 0.00026, "grass_tint": [0.25, 0.50, 0.22]},
        "stations": [
            {
                "id": "cataract-springs",
                "name": "Cataract River, Karst Springs & Living Root Bridge",
                "page": "biomes/swbay/dist/swbay.html",
                "view_name": "A cataract, close",
                "box_half": 280,
                "host_export": "all",
                "summary": "Whitewater limestone cataract & sapphire karst resurgence gorge (1.90 atm) spanned by a woven Strangler-Banyan living root bridge beneath 350 m hyperjungle emergents, tiered shelf-fungi, Voth silt-strider elephant-bugs, giant dragonflies, and eurypterids.",
                "stand_mode": "climax",
                "tree_guild": "rainforest",
                "grass_density": 0.80,
                "understory_density": 0.96,
                "landform": "hydrothermal",
            },
            {
                "id": "fungoid-shore",
                "name": "Fungoid Bay Hyperjungle, Cap-Trees & Ruined Jetty",
                "page": "biomes/swbay/dist/swbay.html",
                "view_name": "Cap-trees",
                "box_half": 300,
                "host_export": "all",
                "summary": "1.93 atm SW Bay shoreline where hyperjungle banyans intermix with 28 m tiered turquoise-gilled Cap-Trees, glowing Weeping-Wisp tendrils, and coral-shelf brackets: Voth chitin ship moored off the ruined limestone jetty, giant beetles, elephant-bugs, and spore-drifters.",
                "stand_mode": "climax",
                "tree_guild": "rainforest",
                "grass_density": 0.74,
                "understory_density": 0.98,
                "landform": "karst",
            },
            {
                "id": "parasol-savanna",
                "name": "Parasol Savanna & Giant Termite Cathedrals",
                "page": "biomes/swbay/dist/swbay.html",
                "view_name": "Giant termite cathedrals",
                "box_half": 280,
                "host_export": "all",
                "summary": "Seasonally dry 1.88 atm clay bench inland of SW Bay: 8-15 m fluted red-laterite Giant Termite Cathedral mounds, flat-topped parasol trees &fungoid spires, Voth giant-beetle & elephant-bug caravans, mound-termites, cliff-racers, and marsh deer.",
                "stand_mode": "open",
                "tree_guild": "acacia",
                "grass_density": 0.88,
                "understory_density": 0.78,
                "landform": "hoodoo",
            },
            {
                "id": "skarn-quarry",
                "name": "Uplifted Skarn-Marble Cliffs & Voth Stone Quarry",
                "page": "biomes/swbay/dist/swbay-skarn.html",
                "view_name": "Cut blocks on the raised bench",
                "box_half": 280,
                "host_export": "all",
                "summary": "Contact-metamorphosed white-and-rose marble bluff veined with pistachio epidote, red andradite garnet & specular magnetite (1.87 atm): stepped Voth stone-quarry benches, dressed marble ashlar blocks, chitin crane & beetle haul-teams, pit lizards, and giant whip-scorpions.",
                "stand_mode": "open",
                "tree_guild": "rainforest",
                "grass_density": 0.52,
                "understory_density": 0.72,
                "landform": "mesa",
            },
        ],
    },
    {
        "id": "tiers",
        "name": "The Tiers",
        "source": "biomes/tiers",
        "default_station": "lake",
        "region_note": "Grand 5-step sedimentary and flood-basalt staircase of the Coyote Kingdom (+238 m to +4,637 m): Lake of the Tiers & stepmoss travertine rimstone terraces beneath the 64 m Black Step scarp, 9-tread Coyote Canyon capital with tufa spring & seasonal flash flood, the 911 m Great Lip cataract plunging into Korona's rainforest (crossed by Arachnoid radial dike boxwork), and the +4.64 km White/Grey Step outlier buttes.",
        "sky_preset": {"turbidity": 2.15, "mie": 0.0068, "hour": 14.4, "fog_density": 0.00014, "grass_tint": [0.36, 0.50, 0.24]},
        "stations": [
            {
                "id": "canyon",
                "name": "Coyote Canyon — Nine Stepcut Treads, Tufa Spring & Coyote Capital",
                "synthetic": "tiers_canyon",
                "summary": "Stepped box-canyon capital of the Coyote Kingdom (+1,603 m, 1.31 atm, BSh): 9 horizontal stepcut basalt-and-redbed ledges, perennial King's tufa spring feeding a clear canyon creek with cyclic flash-flood stage, horizontally-tiered whorl-pine & shelf-oak groves, rock-cut Coyote treasury/council/spring-hall tiers, riser ibex, and sacred taboo goldbirds.",
                "stand_mode": "open",
                "tree_guild": "broadleaf",
                "grass_density": 0.64,
                "understory_density": 0.76,
                "landform": "mesa",
            },
            {
                "id": "lake",
                "name": "Lake of the Tiers, 64 m Black Step Scarp & Travertine Rimstone Pools",
                "synthetic": "tiers_lake",
                "summary": "Sapphire bench-lake (+1,150 m, 1.38 atm, Csa) impounded behind the Tier Floor lip beneath the sheer 64 m Black Step columnar-basalt scarp and 5 shore stacks: cream stepmoss travertine rimstone terrace pools, tiered shelf-oak, pagoda-cornel & saffron-iris benches, Coyote lake-house fishing village, fish weirs & reed boats, ostriches, and sacred goldbirds.",
                "stand_mode": "open",
                "tree_guild": "broadleaf",
                "grass_density": 0.78,
                "understory_density": 0.84,
                "landform": "karst",
            },
            {
                "id": "lip",
                "name": "The Lip — 911 m Basalt Sill Cataract Into Rainforest & Arachnoid Dike Boxwork",
                "synthetic": "tiers_lip",
                "summary": "Dramatic escarpment brink where the +1,180 m Csa Black-Step basalt sill plunges 911 m over a free-falling curtain waterfall into a +269 m Am tree-fern & step-palm spray plunge basin on Korona's border, crossed by Arachnoid radial basalt dike ribs & golden silk bridge-webs and guarded by a Coyote runner shrine.",
                "stand_mode": "climax",
                "tree_guild": "rainforest",
                "grass_density": 0.76,
                "understory_density": 0.90,
                "landform": "basalt",
            },
            {
                "id": "tread",
                "name": "High White-and-Grey Step Outlier Buttes & Summer Tierhound Fold",
                "synthetic": "tiers_tread",
                "summary": "High cold-desert upper staircase (+4,637 m, 0.90 atm, Dsc): 4 cross-bedded white-sandstone and grey-tuff outlier table buttes incised by a 70 m stepcut dry gorge, grazed 0.5 m slope terracettes, stack-cushions, pagoda-rhubarb & south-leaning whorl-juniper, Coyote summer tipi & ostrich-fold camp, tread marmots, and fat-tailed sheep.",
                "stand_mode": "sparse_margin",
                "tree_guild": "subalpine_gnarled",
                "grass_density": 0.34,
                "understory_density": 0.48,
                "landform": "mesa",
            },
        ],
    },
    {
        "id": "throne",
        "name": "Throne",
        "source": "biomes/throne",
        "default_station": "kipuka-frontier",
        "region_note": "Colossal +10.9 km oceanic hot-spot shield volcano rising directly out of the 1.93 atm Ring Sea into the 0.41 atm stratospheric Death Zone: boiling lava-delta sea cliffs, geothermal Ranj spice islets & windward hyperjungle kipukas, sulfur-and-bismuth rift fissures, Pink-Veil cloud-belt ravines, Pagoda-Cap ash deserts, and the unbreathable summit lava-lake caldera.",
        "sky_preset": {"turbidity": 2.95, "mie": 0.012, "hour": 15.3, "fog_density": 0.00020, "grass_tint": [0.26, 0.50, 0.22]},
        "stations": [
            {
                "id": "ash-plume",
                "name": "Ash Desert, Pagoda Caps & CO2 Slime-Mat Hollow",
                "page": "biomes/throne/dist/throne-ash.html",
                "box_center": [-200, 200],
                "box_half": 240,
                "host_export": "all",
                "summary": "Upper leeward acid-plume ash slope (+4,800 m, 0.88 atm): black-and-ochre tephra ripples, dense-air boundary transition to tiered xeno Pagoda-Caps, Lace-Fans & CO2-pooled slime-mat hollows, armoured fire salamanders, boring beetles, and cinder-crawlers.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.06,
                "understory_density": 0.26,
                "landform": "basalt",
            },
            {
                "id": "caldera-rim",
                "name": "Caldera Rim Death Zone (0.41 atm) & Lava Lake",
                "page": "biomes/throne/dist/throne-caldera.html",
                "box_center": [150, -1350],
                "box_half": 260,
                "host_export": "all",
                "summary": "Stratospheric +10,900 m summit caldera rim (0.41 atm hypoxic Death Zone): sheer columnar titanium-basalt precipice overlooking a churning incandescent lava lake, sulfur-encrusted spatter cones, and stark deep-indigo low-pressure sky — zero terrestrial flora or fauna survive.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.0,
                "landform": "basalt",
            },
            {
                "id": "elfin-cloud",
                "name": "Elfin Cloud Belt, Pink Veil Trees & Ravine Falls",
                "page": "biomes/throne/dist/throne-cloud.html",
                "box_center": [-1570, 720],
                "box_half": 260,
                "host_export": "all",
                "summary": "Orographic trade-wind condensation belt (+2,350 m, 1.28 atm): mossy ravine cataract draped in gnarled magenta-rose Pink-Veil cloud trees, giant tree-ferns, glowing epiphytes, orchid mantises, steam-kites, veil-gliders, and Zeijani rolling tuff-gate sanctuary.",
                "stand_mode": "climax",
                "tree_guild": "subalpine_gnarled",
                "grass_density": 0.72,
                "understory_density": 0.94,
                "landform": "basalt",
            },
            {
                "id": "geyser-spice-isle",
                "name": "Geyser Spice Isle (1.93 atm), Wild Ranj & Lagoon",
                "page": "biomes/throne/dist/throne-isle.html",
                "box_center": [-150, -150],
                "box_half": 240,
                "host_export": "all",
                "summary": "Offshore parasitic tuff-cone islet in the 1.93 atm Ring Sea: boiling turquoise geyser terrace, crimson-barked Wild Ranj spice groves with golden resin tears, Throne fumarole Ranj steam-kiln rig, fardel bales, maleo geothermal birds, giant coconut crabs, and Islander drua.",
                "stand_mode": "open",
                "tree_guild": "rainforest",
                "grass_density": 0.70,
                "understory_density": 0.88,
                "landform": "hydrothermal",
            },
            {
                "id": "lava-delta",
                "name": "Lava Delta Sea-Cliff Fall & Floating Pumice Rafts",
                "page": "biomes/throne/dist/throne-delta.html",
                "box_center": [-150, -150],
                "box_half": 240,
                "host_export": "all",
                "summary": "Active sea-level tibasalt lava bench (1.93 atm) where incandescent pahoehoe tubes spill down black littoral sea-cliffs into boiling Ring Sea surf: drifting grey pumice rafts, pioneer screwpines, stack petrels, land crabs, fire salamanders, and sea lions.",
                "stand_mode": "sparse_margin",
                "tree_guild": "palm",
                "grass_density": 0.16,
                "understory_density": 0.34,
                "landform": "basalt",
            },
            {
                "id": "rift-vents",
                "name": "Rift Fissure, Brimstone Candelabras & Bismuth Geodes",
                "page": "biomes/throne/dist/throne-vents.html",
                "box_center": [430, -450],
                "box_half": 240,
                "host_export": "all",
                "summary": "Flank rift-zone solfatara (+1,650 m, 1.44 atm): dilational basalt fissure lined with 4 m lemon-yellow crystalline Brimstone Candelabra chimneys, iridescent hopper-crystal Bismuth Geode vugs, heat-loving fire salamanders, giant staghorn beetles, and vent-hunters.",
                "stand_mode": "sparse_margin",
                "tree_guild": "subalpine_gnarled",
                "grass_density": 0.18,
                "understory_density": 0.38,
                "landform": "gills",
            },
            {
                "id": "kipuka-frontier",
                "name": "Windward Hyperjungle Kipuka & Ranj Spice Stream",
                "page": "biomes/throne/dist/throne-kipuka.html",
                "box_center": [-570, -2150],
                "box_half": 240,
                "host_export": "all",
                "summary": "Ancient high-pressure hyperjungle island (+420 m, 1.80 atm) encircled by young ropy black pahoehoe lava flows: 340 m Ironbark & Prism-Gum emergents, aromatic Wild Ranj spice trees overhanging a warm travertine stream, kipuka tortoises, Arthropleura millipedes, and Zeijani spice harvesters.",
                "stand_mode": "climax",
                "tree_guild": "rainforest",
                "grass_density": 0.82,
                "understory_density": 0.96,
                "landform": "basalt",
            },
            {
                "id": "shoulder-flows",
                "name": "South-East Shield Shoulder — Lava Tongues & Plume Edge",
                "page": "biomes/throne/dist/throne.html",
                "box_half": 260,
                "host_export": "all",
                "summary": "Overall Throne type-stage (+1,900 m, 1.26 atm) 95 km down-flank on the SE shield shoulder: multi-age ropy pahoehoe and a'a lava flows dividing clear windward scrub from the acid volcanic plume's edge.",
                "stand_mode": "open",
                "tree_guild": "subalpine_gnarled",
                "grass_density": 0.36,
                "understory_density": 0.58,
                "landform": "basalt",
            },
            {
                "id": "blast",
                "name": "North-East Lateral Blast Zone & Scorched Pumice Plain",
                "page": "biomes/throne/dist/throne-blast.html",
                "view_name": "The blast zone",
                "box_half": 260,
                "host_export": "all",
                "summary": "Directed lateral-blast amphitheatre & pyroclastic surge plain on the Throne's NNE flank: radially toppled scorched timber, steaming pumice-flow hummocks, and pioneer fumarole resprouts.",
                "stand_mode": "sparse_margin",
                "tree_guild": "subalpine_gnarled",
                "grass_density": 0.12,
                "understory_density": 0.28,
                "landform": "basalt",
            },
            {
                "id": "spice-frontier",
                "name": "Zey'danin Spice Frontier — Terraced Ranj & Lava Coast",
                "page": "biomes/throne/dist/throne-frontier.html",
                "view_name": "An old Ranj terrace",
                "box_half": 260,
                "host_export": "all",
                "summary": "South-west shore frontier at Zey'danin (1.90 atm): drystone basalt Ranj spice terraces built across weathered lava benches, aromatic crimson-barked groves, and Zeijani curing yards.",
                "stand_mode": "climax",
                "tree_guild": "rainforest",
                "grass_density": 0.78,
                "understory_density": 0.92,
                "landform": "basalt",
            },
            {
                "id": "glacier",
                "name": "High Windward Glacier, Fumarolic Ice Towers & Steam Caves",
                "page": "biomes/throne/dist/throne-glacier.html",
                "view_name": "The geothermal shelf (fumaroles, ice towers, ice caves)",
                "box_half": 260,
                "host_export": "all",
                "summary": "High windward Throne ice cap over active volcanic heat: steam-melted subglacial ice caves, fumarolic rime chimneys, ash-banded seracs, and a milky rock-flour proglacial tarn.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.10,
                "landform": "hydrothermal",
            },
            {
                "id": "penitentes",
                "name": "East-Flank Lee Penitentes — Thin-Air Sublimation Blades",
                "page": "biomes/throne/dist/throne-penitentes.html",
                "view_name": "The east flank under the summit",
                "box_half": 260,
                "host_export": "all",
                "summary": "Arid stratospheric lee below the Throne's summit (+8,200 m, 0.56 atm): regimented 3-5 m sun-tilted ice penitente blades sublimating directly into thin indigo air over black tephra.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.0,
                "landform": "basalt",
            },
            {
                "id": "savanna",
                "name": "South-Shoulder Volcanic Savanna, Basalt Kopjes & Lahar Fan",
                "page": "biomes/throne/dist/throne-savanna.html",
                "view_name": "A kopje (old basalt boulders)",
                "box_half": 260,
                "host_export": "all",
                "summary": "Seasonal rain-shadow south shoulder between windward jungle and leeward ash: weathered basalt boulder kopjes, braided dry lahar fans, donga gullies, and golden acacia-tallgrass parkland.",
                "stand_mode": "open",
                "tree_guild": "acacia",
                "grass_density": 0.82,
                "understory_density": 0.70,
                "landform": "basalt",
            },
            {
                "id": "lava-tube",
                "name": "Subterranean Throne Pyroduct — Skylight & Active Hot Reach",
                "page": "biomes/throne/dist/throne-tube.html",
                "view_name": "A skylight (the roof fell in)",
                "box_half": 220,
                "host_export": "all",
                "summary": "Master basalt lava-tube conduit beneath the Throne's flank: fern-draped collapse skylight, glazed lavacicle benches, blind bioluminescent tube fauna, and an incandescent active lower reach.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.16,
                "landform": "basalt",
            },
        ],
    },
    {
        "id": "twins",
        "name": "Twins / Two Horns",
        "source": "biomes/twins",
        "default_station": "route-b-brazier",
        "region_note": "Active twin-stratovolcano cordillera (Al-Qaranan, +3,690-5,880 m) dividing Xanadu and The Catch, crossed only with sworn Brotherhood of the Two Horns (Dalil al-Qaranayn) guides via Route A (the Dark-Tube Road), Route B (the Five Steaming Stones), or betrayed into frozen box-vales and 1,150 degC lava sumps.",
        "sky_preset": {"turbidity": 2.15, "mie": 0.0065, "hour": 15.0, "fog_density": 0.00011, "grass_tint": [0.38, 0.50, 0.28]},
        "stations": [
            {
                "id": "trap-shroud-vale",
                "name": "Guide Trap F1: Valley of the Iron Shroud & Guide's Needle",
                "page": "biomes/twins/dist/twins-shroudvale.html",
                "summary": "Dead-end glaciated box-canyon (+4,720 m, -34 degC nocturnal cold-air sink behind a 38 m reverse moraine): rime-locked wagon wrecks of forty betrayed caravans under hanging blue seracs, and the hidden 0.7 m Guide's Needle escape chimney on the east cliff.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.08,
                "landform": "basalt",
                "outcrop_density": 0.22,
                "host_export": "all",
                "box_center": [-740, -1860],
                "box_half": 380,
                "target_hint": [-690, -1840],
            },
            {
                "id": "trap-red-cistern",
                "name": "Guide Trap L1: The Red Cistern — Active Lava-Sump Pond",
                "page": "biomes/twins/dist/twins-lavasump.html",
                "summary": "Decoy pyroduct trap (+4,890 m) descending into a blind collapse amphitheatre over a churning 1,150 degC basaltic-andesite lava lake: paper-thin pahoehoe blister crust cracking red underfoot, counterweighted drop-portcullis, abandoned strongboxes, and the guide's escape ledge.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.06,
                "landform": "basalt",
                "outcrop_density": 0.20,
                "host_export": "all",
                "box_center": [-20, -20],
                "box_half": 260,
                "target_hint": [-32, -28],
            },
            {
                "id": "route-a-choke-portal",
                "name": "Route A Stop 1: Vale Portal & 3.5 m Choke-Gauge",
                "page": "biomes/twins/dist/twins.html",
                "summary": "Dark-Tube Road entrance (+4,240 m): 190 m collapsed basalt trench ramping down into Tube A2, suspended bronze 3.50x3.20 m pack-clearance choke gauge, juniper rockfall timber gallery, cliff-cut passing bay, and Strongbow basalt-mule trains entering the warm +13 degC bore.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.18,
                "landform": "basalt",
                "outcrop_density": 0.18,
                "host_export": "all",
                "box_center": [1480, -740],
                "box_half": 260,
                "target_hint": [1535, -768],
            },
            {
                "id": "route-a-first-breath",
                "name": "Route A Stop 2: First Skylight Break & Three-Breaths Sprint",
                "page": "biomes/twins/dist/twins.html",
                "summary": "Collapsed lava-tube skylight shaft (+4,240 m): bolted juniper cribbing & iron breakdown ladder climbing out of warm +13 degC Tube A1 into the howling obsidian boulder-field sprint, low corbelled Three-Breaths windbreak bothy, fumarole-fern rim wreath, and sprinting yak trains.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.20,
                "landform": "basalt",
                "outcrop_density": 0.20,
                "host_export": "all",
                "box_center": [-1510, 755],
                "box_half": 280,
                "target_hint": [-1560, 780],
            },
            {
                "id": "route-a-tally-hall",
                "name": "Route A Stop 3: Hall of the Tally-Marks & Drip Cistern",
                "page": "biomes/twins/dist/twins.html",
                "summary": "Overnight subterranean vault inside Tube A1 (+13 degC) and Route A's Split-Tally pay point: 18 m titanium-basalt pyroduct with glazed lavacicles, golden/teal cave-lichens, drip-fed basalt cistern etched with 1,000 years of caravan tallies, torch brackets, and resting Two-Horns bivouacs.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.12,
                "landform": "basalt",
                "outcrop_density": 0.12,
                "host_export": "all",
                "box_center": [-1680, 910],
                "box_half": 260,
                "target_hint": [-1635, 847],
            },
            {
                "id": "route-a-north-arch",
                "name": "Route A Stop 4: 18 m North Basalt Arch & Stair Fan Exit",
                "page": "biomes/twins/dist/twins-catchlookout.html",
                "summary": "Northern daylight mouth of the Dark-Tube Road (+3,690 m) bursting through a 45 m columnar titanium-basalt scarp onto the Catch-facing talus ramp: 18 m hexagonal organ-pipe arch, cantilevered passing-bay gong, rockfall shed, and pack-yaks emerging toward Stair.",
                "stand_mode": "sparse_margin",
                "tree_guild": "subalpine_gnarled",
                "grass_density": 0.14,
                "understory_density": 0.26,
                "landform": "basalt",
                "outcrop_density": 0.22,
                "host_export": "all",
                "box_center": [435, 33],
                "box_half": 260,
                "target_hint": [455, 33],
            },
            {
                "id": "route-b-sinter-gate",
                "name": "Route B Stop 1: Sinter-Gate Toll Compound & Heated Corrals",
                "page": "biomes/twins/dist/twins-catchlookout.html",
                "summary": "South-west gateway of the Steaming-Stone Dash (+3,777 m, 1.00 atm, +15 degC oasis) where the first 4% half of the Split Tally falls due: travertine toll arch & drop-boom, sinter-block weighbridge rig, geothermally heated stone corrals, 4 m dwarf Xanadu agate-pines, and high-frame wagons.",
                "stand_mode": "sparse_margin",
                "tree_guild": "conifer",
                "grass_density": 0.34,
                "understory_density": 0.48,
                "landform": "hydrothermal",
                "outcrop_density": 0.16,
                "host_export": "all",
                "box_center": [-173, -24],
                "box_half": 260,
                "target_hint": [-173, -24],
            },
            {
                "id": "route-b-mud-kettle",
                "name": "Route B Stop 2: Mud-Kettle Hollow & Scald-Plank Laundry",
                "page": "biomes/twins/dist/twins-brazier.html",
                "summary": "First night's thermal maar hollow (+4,327 m, 0.93 atm, +12 degC oasis): plopping 78 degC grey-rose kaolinite mud pots, driven-post timber duckboards over fragile scald crust, stacked-slab laundry bathhouse, half-swallowed wagon bones, warm sand-rolling beds, and 2 m dwarf pocket-hearths.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.22,
                "understory_density": 0.38,
                "landform": "hydrothermal",
                "outcrop_density": 0.16,
                "host_export": "all",
                "box_center": [225, 216],
                "box_half": 260,
                "target_hint": [225, 216],
            },
            {
                "id": "route-b-brazier",
                "name": "Route B Stop 3: The Brazier & Shrine of the Split Horn",
                "page": "biomes/twins/dist/twins-brazier.html",
                "summary": "Highest mid-pass geothermal crossroads (+4,680 m, 0.89 atm, +14 degC in -7 degC freeze) where the guide's second coin falls due: steaming El Tatio geyser cones, orange/black cyanobacterial mats, bobby-sock sedge turf, velvet-black pocket-hearth parasols over felt yurts, and the split-horn basalt shrine.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.32,
                "understory_density": 0.44,
                "landform": "hydrothermal",
                "outcrop_density": 0.18,
                "host_export": "all",
                "box_center": [-15, 15],
                "box_half": 280,
                "target_hint": [45, -20],
            },
            {
                "id": "route-b-brimstone-tarn",
                "name": "Route B Stop 4: Brimstone-Tarn & Crystalline Sulfur Stage",
                "page": "biomes/twins/dist/twins-brazier.html",
                "summary": "North-east shoulder thermal tarn (+4,418 m, 0.92 atm, +13 degC oasis): 38 degC milky-turquoise colloidal-sulfur tarn rimmed by bright yellow brimstone needles and borate crusts, stilted clean-water drawing stage, cut sulfur block stacks & barrows, and Fissure-Ibex licking salts.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.20,
                "understory_density": 0.34,
                "landform": "hydrothermal",
                "outcrop_density": 0.18,
                "host_export": "all",
                "box_center": [-218, -175],
                "box_half": 260,
                "target_hint": [-216, -176],
            },
            {
                "id": "route-b-catch-lookout",
                "name": "Route B Stop 5: Catch-Lookout Spring & Eye-Wash Terraces",
                "page": "biomes/twins/dist/twins-catchlookout.html",
                "summary": "North-east descent ledge above Stair (+3,690 m, 1.01 atm, +17 degC oasis): eight cascading 70 degC alkaline-travertine soaking & eye-wash basins with stone troughs and fluttering rag-lines, wind-flagged dwarf agate-pines, sulfur-capped lip cairn, and outbound alkali-goggled caravans.",
                "stand_mode": "sparse_margin",
                "tree_guild": "conifer",
                "grass_density": 0.30,
                "understory_density": 0.46,
                "landform": "hydrothermal",
                "outcrop_density": 0.20,
                "host_export": "all",
                "box_center": [120, -65],
                "box_half": 320,
                "target_hint": [45, 10],
            },
            {
                "id": "erebus-rime-twin",
                "name": "The Rime Twin — Erebus Fumarolic Ice Towers & Steam Caves",
                "page": "biomes/twins/dist/twins-erebustwin.html",
                "summary": "Glaciated SE Twin summit caldera (+5,420-5,880 m, 0.81 atm, -18 degC): 6-12 m hollow Mount Erebus fumarolic rime-ice chimneys venting volcanic steam, blue-lit subglacial steam caves at the upper mouth of Tube 10, and 86 degC boiling snow-slush cauldrons.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.06,
                "landform": "basalt",
                "outcrop_density": 0.20,
                "host_export": "all",
                "box_center": [220, -150],
                "box_half": 380,
                "target_hint": [120, -90],
            },
        ],
    },
    {
        "id": "xanadu",
        "name": "Xanadu",
        "source": "biomes/xanadu",
        "default_station": "steppe",
        "region_note": "Karst-pinned paradise valleys: lush orchard steppes, climax valley-floor forests, cloud-belt pinnacles, and White Gills chimneys.",
        "sky_preset": {"turbidity": 2.4, "mie": 0.008, "hour": 14.8, "fog_density": 0.00017, "grass_tint": [0.30, 0.58, 0.26]},
        "stations": [
            {
                "id": "floor",
                "name": "Climax Valley Floor Canopy & Streams",
                "page": "biomes/xanadu/dist/xanadu-floor.html",
                "summary": "Old-growth valley floor dominated by tall mature/veteran broadleaf crowns, shaded ferns, and clear streams.",
                "stand_mode": "climax",
                "tree_guild": "broadleaf",
                "grass_density": 0.86,
                "understory_density": 0.96,
                "landform": "karst",
            },
            {
                "id": "cloud",
                "name": "Cloud-Belt Karst & Moss Forest",
                "page": "biomes/xanadu/dist/xanadu-cloud.html",
                "summary": "Mist-wreathed limestone towers draped in mossy climax cloud forest and hanging fern gardens.",
                "stand_mode": "climax",
                "tree_guild": "broadleaf",
                "grass_density": 0.78,
                "understory_density": 0.95,
                "landform": "karst",
            },
            {
                "id": "ranges",
                "name": "High Limestone Pinnacles & Subalpine",
                "page": "biomes/xanadu/dist/xanadu-ranges.html",
                "summary": "Soaring fluted karst spires above subalpine meadows with full seedling-to-veteran conifer cohorts.",
                "stand_mode": "open",
                "tree_guild": "conifer",
                "grass_density": 0.74,
                "understory_density": 0.78,
                "landform": "karst",
            },
            {
                "id": "gills",
                "name": "Twins Glacier Edge — White Gills & Breath-Pipes",
                "page": "biomes/xanadu/dist/xanadu-gills.html",
                "target_hint": [300.0, -1275.0],
                "summary": "Upper Xanadu flank of the Twins (+6,300 m): bone-white brucite breath-pipe chimneys emerging from the glacier's edge and steaming across lime-crusted alpine shelves on the daily libration out-breath.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.06,
                "understory_density": 0.16,
                "landform": "gills",
            },
            {
                "id": "alph-head",
                "name": "Alph's Head — Subglacial Chasm & Breath-Forced Fountain",
                "page": "biomes/xanadu/dist/xanadu-gills.html",
                "view_name": "Alph's breath, the fountain forced at the Bhlo",
                "box_center": [-404, -58],
                "box_half": 340,
                "target_hint": [-404, -58],
                "host_export": "all",
                "summary": "Headwaters of the Sacred River Alph beneath the Twins glacier (+6,100 m): white brucite breath-pipes crowning the amphitheatre rim above the subglacial reservoir chasm where Alph's 90 m fountain (Alph-bi Bhlo) bursts out once a day on the libration out-breath toward Xanadu's wildwood.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.08,
                "understory_density": 0.20,
                "landform": "gills",
            },
            {
                "id": "descent",
                "name": "Terraced River Descent & Gorges",
                "page": "biomes/xanadu/dist/xanadu-descent.html",
                "summary": "Stepped travertine cascades and river terraces with multi-age riparian trees and lush turf.",
                "stand_mode": "open",
                "tree_guild": "broadleaf",
                "grass_density": 0.88,
                "understory_density": 0.88,
                "landform": "karst",
            },
            {
                "id": "steppe",
                "name": "Xanadu Valley Meadows & Orchard Woods",
                "page": "biomes/xanadu/dist/xanadu.html",
                "summary": "Rolling emerald meadow sward punctuated by multi-stage orchard groves, wildflowers, and karst ribs.",
                "stand_mode": "open",
                "tree_guild": "broadleaf",
                "grass_density": 0.96,
                "understory_density": 0.90,
                "landform": "karst",
            },
        ],
    },
    {
        "id": "nhighlands",
        "name": "N Highlands",
        "source": "biomes/nhighlands",
        "default_station": "oldgrowth",
        "region_note": "198,000 km2 outer NW/N flank of the Inner Wall (1.35 -> 0.82 atm): towering temperate/boreal old-growth conifers & iridescent xeno Trumpet Trees, dry-summer Sierra sequoia/ponderosa parks, Mediterranean oak foothills, Ingram raised-bog domes near Footfall, and megabreccia alpine cirques.",
        "sky_preset": {"turbidity": 2.35, "mie": 0.008, "hour": 15.0, "fog_density": 0.00020, "grass_tint": [0.26, 0.50, 0.24]},
        "stations": [
            {
                "id": "alpine",
                "name": "Alpine Megabreccia Cirque, Tarn & Krummholz",
                "page": "biomes/nhighlands/dist/nhighlands-alpine.html",
                "view_name": "The cirque tarn",
                "box_half": 260,
                "summary": "High Inner Wall glacial cirque (+4,700-5,600 m, 0.82 atm): shattered impact megabreccia headwall, proglacial tarn & rock-step outflow waterfall, talus cones, whitebark & foxtail strip-bark pines, wind-flagged krummholz, ridge-ibex, and woolly frost-trunkers.",
                "stand_mode": "sparse_margin",
                "tree_guild": "subalpine_gnarled",
                "grass_density": 0.22,
                "understory_density": 0.38,
                "landform": "breccia",
                "host_export": "all",
            },
            {
                "id": "bogs",
                "name": "Footfall Plateau — Ingram Raised Bogs & String Fen",
                "page": "biomes/nhighlands/dist/nhighlands-bogs.html",
                "view_name": "The dubh lochan",
                "box_half": 280,
                "summary": "3,300 m raised-mire plateau (1.06 atm) near ruined Footfall: three ombrotrophic sphagnum domes, contoured string-fen flarks, ~390 black dubh-lochan peat pools, cut-peat hags, stunted mire larch/spruce, boreal frost-trumpets, and Free Clans peat cruachs.",
                "stand_mode": "sparse_margin",
                "tree_guild": "conifer",
                "grass_density": 0.54,
                "understory_density": 0.78,
                "landform": "peat",
                "host_export": "all",
            },
            {
                "id": "foothills",
                "name": "Mediterranean Golden-Grass Oak Foothills & Creek",
                "page": "biomes/nhighlands/dist/nhighlands-foothills.html",
                "view_name": "A sprawl oak on the golden grass",
                "box_half": 260,
                "summary": "Sun-baked ~1,900 m Csa foothill ridges (1.18 atm): golden summer grass, sprawling live-oak & cork-oak savanna, north-slope manzanita/madrone chaparral, sycamore-alder creek & stock pond, upland elk, and Iron Republic stone boundary crofts.",
                "stand_mode": "open",
                "tree_guild": "broadleaf",
                "grass_density": 0.76,
                "understory_density": 0.62,
                "landform": "sandstone",
                "host_export": "all",
            },
            {
                "id": "montane",
                "name": "Dry-Summer Ember-Giant & Copper-Pine Montane Park",
                "page": "biomes/nhighlands/dist/nhighlands-montane.html",
                "view_name": "Ember giants in a draw",
                "box_half": 280,
                "summary": "Open fire-sculpted Dsb/Csb Sierra park (~3,350 m, 1.02 atm) near Roketstad: 80 m red-barked ember-giant sequoias and copper-pines over jointed sandstone slickrock domes, creek step-fall, meadow pond, sun-wheels, and Iron Republic salvage outposts.",
                "stand_mode": "open",
                "tree_guild": "conifer",
                "grass_density": 0.48,
                "understory_density": 0.64,
                "landform": "sandstone",
                "host_export": "all",
            },
            {
                "id": "oldgrowth",
                "name": "Old-Growth Great-Spruce Ramp, Crag Falls & Trumpet Trees",
                "page": "biomes/nhighlands/dist/nhighlands.html",
                "view_name": "The waterfall",
                "box_half": 300,
                "summary": "Lush Cfa/Dfb temperate-to-boreal ramp (+2.3-3.0 km, 1.35 atm): 85 m great-spruces, cathedral cedars, Hoh moss-maples, writhing iridescent Great Trumpet funnel trees, night-glowing bell-bulbs & lantern-pods, 6 megabreccia crag pillars, 47 m & 57 m waterfalls, and a mossy Girder tower.",
                "stand_mode": "climax",
                "tree_guild": "conifer",
                "grass_density": 0.68,
                "understory_density": 0.94,
                "landform": "breccia",
                "host_export": "all",
            },
        ],
    },
    {
        "id": "nwlowlands",
        "name": "NW Lowlands",
        "source": "biomes/nwlowlands",
        "default_station": "lowlands",
        "region_note": "212,016 km2 northern inter-wall lake basin (1.42-1.54 atm) scoured by Ancient megafloods: 100 m pale/blue tower-ash & blue-gum emergents, incised blue-grey marl slot gorges, sky-bamboo groves, nocturnal violet glow-willows, Ediacaran sea-pen floors, and 339-mound seasonal floodplains between Jimjam and the Eternal State.",
        "sky_preset": {"turbidity": 2.55, "mie": 0.010, "hour": 15.3, "fog_density": 0.00020, "grass_tint": [0.28, 0.54, 0.34]},
        "stations": [
            {
                "id": "lowlands",
                "name": "Blue-Grey Marl Gorge, Jade Lake & Ghost-Gum Plain",
                "page": "biomes/nwlowlands/dist/nwlowlands.html",
                "summary": "Jade-green freshwater lake over white sand, paperbark/lotus shore, turquoise river emerging from a 36 m incised blue-grey marl slot gorge with fern ledges, 90 m tower-ash & blue-gum emergents, sky-bamboo groves, violet night-lit glow-willows, Ediacaran sea-pens, and Eternal State / Jimjam canal milestones.",
                "stand_mode": "climax",
                "tree_guild": "broadleaf",
                "grass_density": 0.78,
                "understory_density": 0.88,
                "landform": "marl_gorge",
                "host_export": "all",
            },
            {
                "id": "margins",
                "name": "Termite-Mound Seasonal Várzea & Savanna Burn Mosaic",
                "page": "biomes/nwlowlands/dist/nwlowlands-margins.html",
                "summary": "Low <500 m Pantanal/Llanos seasonal floodplain (1.54 atm): 339 fluted clay termite-mound islands crowned by caranda flood-palms, buttressed gallery figs, floating meadow mats, fire-mosaic golden tallgrass, lowland aurochs, capstilts, and Jimjam kiln-brick boundary shrines.",
                "stand_mode": "open",
                "tree_guild": "palm",
                "grass_density": 0.86,
                "understory_density": 0.76,
                "landform": "termite_savanna",
                "host_export": "all",
            },
        ],
    },
    {
        "id": "shighlands",
        "name": "S Highlands",
        "source": "biomes/shighlands",
        "default_station": "cloud",
        "region_note": "Southern Inner Wall & Shumar rain-shadow tableland (1.15 -> 0.83 atm): 100% right-handed spiral guild (volute, spiral-frill & spiral-trumpet xeno trees, giant groundsels, rope-pines & helix-firs) above a 1,250 m billowing cloud-sea, right-spiralling granite tors, curving-crevasse cirque glacier, stepped basalt-limestone ablaq gorges, and the Ordeal Ramp beneath Godthrone.",
        "sky_preset": {"turbidity": 2.15, "mie": 0.006, "hour": 15.1, "fog_density": 0.00016, "grass_tint": [0.34, 0.50, 0.28]},
        "stations": [
            {
                "id": "cloud",
                "name": "Cloud-Sea Rim, Whorl Stone & Spiral Cloud Forest",
                "page": "biomes/shighlands/dist/shighlands.html",
                "summary": "3.5 km southern scarp rim overlooking a permanent 1,250 m white hyperjungle cloud-sea: right-spiralling Whorl Stone granite tor, iridescent spiral-frill, spiral-trumpet & logarithmic volute trees, giant groundsels, spiral lobelias, paramo dish-bogs, spiral-horned argali, and Talovolci drystone cairns.",
                "stand_mode": "climax",
                "tree_guild": "broadleaf",
                "grass_density": 0.64,
                "understory_density": 0.90,
                "landform": "spiral_tor",
                "host_export": "all",
            },
            {
                "id": "conifers",
                "name": "Subalpine Rope-Pine & Helix-Fir Coil-Stone Park",
                "page": "biomes/shighlands/dist/shighlands-conifers.html",
                "summary": "+3,786 m Dsc subalpine rim (1.00 atm): 3-strand twisted red rope-pines, helical branch-stair helix-firs, wind-shorn corkscrew junipers, right-handed Coil Stone granite tor, snowmelt tarns, chamois, mountain condors, and Talovolci roundhouse pastures.",
                "stand_mode": "open",
                "tree_guild": "conifer",
                "grass_density": 0.46,
                "understory_density": 0.62,
                "landform": "spiral_tor",
                "host_export": "all",
            },
            {
                "id": "fellfield",
                "name": "Curving-Crevasse Cirque Icefall & Periglacial Stone Spirals",
                "page": "biomes/shighlands/dist/shighlands-fellfield.html",
                "summary": "+5,208-6,050 m ET glaciated divide (0.83 atm): 38 m-thick cirque glacier & right-skewed curving-crevasse icefall calving into a proglacial tarn, Whorl Crown granite horn, frost-sorted right-handed stone spirals, Fibonacci cushion domes, and snail rosettes.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.16,
                "landform": "glacier_cirque",
                "host_export": "all",
            },
            {
                "id": "ordeal",
                "name": "The Ordeal Ramp — Freeze-Thaw Pavement Beneath Godthrone",
                "page": "biomes/shighlands/dist/shighlands-ordeal.html",
                "summary": "+4,426 m bleak freeze-thaw basalt & impactite slab ramp (0.92 atm) climbing SE under Godthrone's 9.5 km dark wall: frost-sorted stone spirals, spiny Fibonacci thorn-whorl tragacanth cushions, lee snowbeds, dry snowmelt boulder gulch, and Shumari pilgrim ordeal cairns.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.08,
                "understory_density": 0.24,
                "landform": "basalt",
                "host_export": "all",
            },
            {
                "id": "shumar",
                "name": "Shumar Tableland — Stepped Basalt-Limestone Ablaq Gorge",
                "page": "biomes/shighlands/dist/shighlands-shumar.html",
                "summary": "+3,308 m Armenian-style Dsb rain-shadow plateau (1.06 atm): 240 m stepped natural ablaq canyon alternating dark polygonal basalt risers and pale iron-stained limestone ledges above perennial Qappu-Narun, right-twisted helix-poplars, twist-apricot orchards, spiral-sage steppe, and Shumari ablaq watch-shrines.",
                "stand_mode": "sparse_margin",
                "tree_guild": "broadleaf",
                "grass_density": 0.44,
                "understory_density": 0.56,
                "landform": "ablaq_gorge",
                "host_export": "all",
            },
        ],
    },
    {
        "id": "swhighlands",
        "name": "SW Highlands",
        "source": "biomes/swhighlands",
        "default_station": "folds",
        "region_note": "Tilted Inner Wall block (0.93-1.35 atm, 0.75 g) dominated by a ~100% native xeno-fungoid lichen-tree & coral-decomposer guild: ammolite-limestone wrinkle-fold ridges & natural stone bridges, Sarez-scale rain-wall landslide lake, 270 m Liesegang sandstone pillars, meteoric branchwork karst caverns, megabreccia treeline, and dry flysch Ring Sea fan-deltas.",
        "sky_preset": {"turbidity": 2.65, "mie": 0.012, "hour": 15.2, "fog_density": 0.00024, "grass_tint": [0.24, 0.48, 0.36]},
        "stations": [
            {
                "id": "caverns",
                "name": "Meteoric Branchwork Karst Caverns & Collapse Dolines",
                "page": "biomes/swhighlands/dist/swhighlands-caverns.html",
                "view_name": "The skylight from the rim",
                "box_half": 260,
                "summary": "Multi-level meteoric limestone cave system beneath the wrinkle-fold ridge: skylit collapse doline shafts, keyhole underground streamways, +55 m dry speleothem gallery, sump resurgence spring, lattice-oak & pillar-cap rim forest, and glow-tube cave mouths.",
                "stand_mode": "open",
                "tree_guild": "xeno_fungoid",
                "grass_density": 0.42,
                "understory_density": 0.74,
                "landform": "karst",
                "host_export": "all",
            },
            {
                "id": "coast",
                "name": "Rain-Shadow Scarp, Flysch Platforms & Ring Sea Fan-Deltas",
                "page": "biomes/swhighlands/dist/swhighlands-coast.html",
                "summary": "Steep 1.7 km dry eastern rain-shadow scarp dropping into the -1,326 m Ring Sea (1.35 atm): Gilbert wadi gravel fan-deltas, wave-cut flysch platforms, two sea arches & four stacks, swollen star-fruit caudex & red-armed coral-melon xeno xerophytes, sail-wing pterosaurs, and Drum coastal watch-markers.",
                "stand_mode": "sparse_margin",
                "tree_guild": "xeno_xerophyte",
                "grass_density": 0.18,
                "understory_density": 0.48,
                "landform": "coastal_scarp",
                "host_export": "all",
            },
            {
                "id": "folds",
                "name": "Wrinkle-Fold Ridges, Natural Stone Bridges & Fungoid Balds",
                "page": "biomes/swhighlands/dist/swhighlands.html",
                "summary": "Tightly folded sandstone & iridescent ammolite-limestone ridges (+2,000-3,000 m, 1.17 atm): three natural stone gorge bridges over a 4-step sinkhole waterfall, chevron-hooded river-cave spring, braided-cord lattice-oaks, magenta-gilled pillar-caps, gold-egg bead-cones, 6-limbed bald-browsers, and northern Iron Republic drystone pasture walls.",
                "stand_mode": "climax",
                "tree_guild": "xeno_fungoid",
                "grass_density": 0.58,
                "understory_density": 0.88,
                "landform": "fold_ridge",
                "host_export": "all",
            },
            {
                "id": "pillars",
                "name": "270 m Liesegang Sandstone Towers & Anemone-Tree Pinnacles",
                "page": "biomes/swhighlands/dist/swhighlands-pillars.html",
                "summary": "Low-gravity (0.75 g) Zhangjiajie-scale quartz-sandstone tower forest (+2,300-2,600 m, 0.96 atm): 270 m diagonal Liesegang iron-banded cliff, 40 freestanding sandstone pillars + bare flat-topped Watch Pillar, twin rim waterfalls, slot potholes, stone-clasping teal-tentacled anemone-trees, and yellow cell-lamp seep pools.",
                "stand_mode": "open",
                "tree_guild": "xeno_fungoid",
                "grass_density": 0.36,
                "understory_density": 0.72,
                "landform": "liesegang_pillar",
                "host_export": "all",
            },
            {
                "id": "rainwall",
                "name": "Rain-Wall Landslide Dam, Drowned-Snag Lake & Weeping Wisps",
                "page": "biomes/swhighlands/dist/swhighlands-rainwall.html",
                "summary": "4,000 mm cloud rain-wall (+2,780-2,890 m, 1.12 atm): 55 m hummocky rock-avalanche dam impounding a deep hanging lake of drowned snags, 170 m dam-toe seep waterfall, 9 rain-fluted limestone pinnacles, stilt-pod pioneers, stream-spanning fishing-bridge arches, orange-tipped glow-tubes, and night-violet weeping-wisps.",
                "stand_mode": "climax",
                "tree_guild": "xeno_fungoid",
                "grass_density": 0.52,
                "understory_density": 0.94,
                "landform": "karst",
                "host_export": "all",
            },
            {
                "id": "span",
                "name": "Span Approach — Liesegang Rim Falls, Seep Pools & Dalab Watch",
                "page": "biomes/swhighlands/dist/swhighlands-span.html",
                "summary": "Southern pillar-rim saddle (+2,534-2,650 m, 1.05 atm) overlooking Ancient's Valley: Liesegang banded sandstone bastions, Pan Riba meanders, carnivorous purple bulb-trumpets, anemone-trees mingled with lowland flayed madrones & tier cedars, and Frogman/Dalab boundary trail markers.",
                "stand_mode": "open",
                "tree_guild": "xeno_fungoid",
                "grass_density": 0.44,
                "understory_density": 0.78,
                "landform": "liesegang_pillar",
                "host_export": "all",
            },
            {
                "id": "treeline",
                "name": "Dry-Summer Whorl-Column Treeline & Waterless Megabreccia Cirque",
                "page": "biomes/swhighlands/dist/swhighlands-treeline.html",
                "summary": "+3,400-4,900 m high Inner Wall ramp (0.93 atm, zero running water): teal-bristled whorl-columns dwarfing into wind-krummholz, swollen water-storing bottle-brush trunks on sunny north spurs, frost-proof translucent glass-leaf & glass-tower scree xerophytes, and shaded megabreccia cirque snowbeds.",
                "stand_mode": "sparse_margin",
                "tree_guild": "xeno_fungoid",
                "grass_density": 0.20,
                "understory_density": 0.46,
                "landform": "breccia",
                "host_export": "all",
            },
        ],
    },
    {
        "id": "swlowlands",
        "name": "SW Lowlands",
        "source": "biomes/swlowlands",
        "default_station": "plain",
        "region_note": "209,000 km2 mildly hyperbaric inter-wall basin (1.60-1.90 atm) drained by the 5,744 m3/s green river klir Rivrh: ultra-wide 80 m ground-resting sprawl-oaks, 15 two-tone crimson/lacquer/flayed barks, karst-spring cypress bayous, 620 m carbonate-shelf river gorges, and winter-flooded Gilbert fan-deltas between Dalab and Voth.",
        "sky_preset": {"turbidity": 2.75, "mie": 0.012, "hour": 15.5, "fog_density": 0.00020, "grass_tint": [0.34, 0.54, 0.26]},
        "stations": [
            {
                "id": "delta",
                "name": "Klir Rivrh Cataracts, Wing Flood-Bench & Ring Sea Gilbert Delta",
                "page": "biomes/swlowlands/dist/swlowlands-delta.html",
                "summary": "Lower 25 km of klir Rivrh plunging from Wing's -20 m seasonal floodplain bench over 5 stepped cataracts into a braided Gilbert gravel/silt fan-delta, oxbow lagoons & barrier sand spit on the -1,326 m Ring Sea (1.90 atm): lacquer-red lantern mangroves, parasol kapoks, 6-limbed reednecks, gharials, and Vothic Blitrit mooring markers.",
                "stand_mode": "open",
                "tree_guild": "broadleaf",
                "grass_density": 0.68,
                "understory_density": 0.84,
                "landform": "delta_bench",
                "host_export": "all",
            },
            {
                "id": "gorge",
                "name": "620 m Terraced Carbonate-Shelf Gorge of the Klir Rivrh",
                "page": "biomes/swlowlands/dist/swlowlands-gorge.html",
                "summary": "620 m-deep terraced oolitic-limestone & terra-rossa box canyon carrying 110 m-wide green klir Rivrh rapids over hard-bed ledges and boulder bars (Shim's river ground): tufa spring alcoves, flayed madrones, ember manzanitas, ribbon-root trees, sail-wing pterosaurs, and Vothic river milestones.",
                "stand_mode": "open",
                "tree_guild": "broadleaf",
                "grass_density": 0.52,
                "understory_density": 0.74,
                "landform": "carbonate_gorge",
                "host_export": "all",
            },
            {
                "id": "plain",
                "name": "Cypress Bayou, Sprawl-Oak Avenue, Karst Springs & Chaparral Hills",
                "page": "biomes/swlowlands/dist/swlowlands.html",
                "summary": "1.75 atm basin transect from tea-dark knee-cypress bayou sloughs & crystal karst springs up across an 80 m-wide vaulting sprawl-oak avenue (past a mossy Ancient Girder tower & crimson-ghost / eyed-beech groves) into golden Csa cork-oak & manzanita hills, Dalab mound-shrines, tricorn grazers, and striped Dalab lizards.",
                "stand_mode": "climax",
                "tree_guild": "broadleaf",
                "grass_density": 0.82,
                "understory_density": 0.88,
                "landform": "karst_spring_plain",
                "host_export": "all",
            },
        ],
    },
    {
        "id": "greatchasm",
        "name": "Great Chasm",
        "source": "biomes/greatchasm",
        "default_station": "sill",
        "region_note": "Colossal 12.8 km-deep bone-dry failed rift graben (-1,180 m XW komatiite furnace floor to +6,850 m HT flood-basalt horn peaks) with ZERO natural surface rivers, lakes, or springs: dual-culture Yuni/Coyote Sill Trade Post ('The Deppo') fed solely by a qanat shaft chain & stone cistern, dike-ribbed East Bench caravan road, CO2-pooled salt hollows & 5.7 m 6-limbed halite-sifters in the Deep, Northern Headwall Chaos gem mesas, and amethyst-geode East Rim crags.",
        "sky_preset": {"turbidity": 1.95, "mie": 0.0062, "hour": 14.0, "fog_density": 0.00011, "grass_tint": [0.44, 0.42, 0.24]},
        "stations": [
            {
                "id": "bench",
                "name": "East Bench Caravan Road, Basalt Feeder-Dike Fins & 2.9 km Abyss Drop",
                "synthetic": "greatchasm_bench",
                "summary": "Arid +1,750 m (1.29 atm, BWk) graben fault-terrace traversed by the Yuni caravan road and ribbed by towering NNW-SSE black basalt feeder-dike fins above a sheer 2.9 km drop into the Deep: dike-shade 12-pleat water-bladder columns, sun-aligned thermal-spears, Yuni caravan night-halt tents, draught beasts, and 6-limbed cable-stryders.",
                "stand_mode": "sparse_margin",
                "tree_guild": "xeric_scrub",
                "grass_density": 0.20,
                "understory_density": 0.38,
                "landform": "basalt",
            },
            {
                "id": "deep",
                "name": "The Deep — -1,180 m Komatiite Furnace Floor, CO2 Salt Hollows & Halite-Sifters",
                "synthetic": "greatchasm_deep",
                "summary": "Bone-dry -1,180 m (1.86 atm, XW, +38..52 degC) failed-rift floor of dark komatiite and pancake-flaked obsidian pavement with 3 white halite-crusted CO2 suffocation hollows (0 liquid water!): scarlet-flushing ember mats, furnace-scales, obsidian-moss, and lumbering 5.7 m 6-limbed armoured halite-sifters.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.08,
                "understory_density": 0.26,
                "landform": "lava_field",
            },
            {
                "id": "eastrim",
                "name": "East Rim +6,850 m Flood-Basalt Horn Peak, Amethyst Geodes & 7.9 km Trench Drop",
                "synthetic": "greatchasm_eastrim",
                "summary": "Hypoxic freezing +6,850 m (0.68 atm, HT, -16 degC, 0 mm) eastern graben crest overlooking a 7.9 km precipice into the Great Chasm: frost-shattered flood-basalt horn crags, split amethyst-lined volcanic geode clusters, frost-puff & grey-cushion lithophytes, and 6-limbed cliff cable-stryders.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.04,
                "understory_density": 0.18,
                "landform": "tor",
            },
            {
                "id": "headwall",
                "name": "Northern Headwall Chaos — Tilted Ochre Mesas, Box Channels & Gem-Miners' Adits",
                "synthetic": "greatchasm_headwall",
                "summary": "Collapsed graben transfer zone (+1,628 m, 1.30 atm, BWk): chaotic back-tilted ochre-capped sandstone/basalt fault blocks incised by dry 350 m stepcut box channels, emerald & turquoise pegmatite veins, Coyote gem-miners' adit & tipi camp, basalt-bottle trees, and stalker hexapods.",
                "stand_mode": "sparse_margin",
                "tree_guild": "xeric_scrub",
                "grass_density": 0.18,
                "understory_density": 0.36,
                "landform": "breccia",
            },
            {
                "id": "sill",
                "name": "The Sill ('The Deppo') — Dual Yuni/Coyote Trade Post, Qanat Chain & Sole Cistern",
                "synthetic": "greatchasm_sill",
                "summary": "Trans-chasm horst saddle (+1,695 m, 1.29 atm, BWk) divided by 7 carved Coyote boundary stones between the Yuni West Caravanserai (fed by a 6-shaft qanat spoil-ring chain emptying into the Great Chasm's ONLY open water — a dressed stone cistern) and the Coyote East Runner-Shrine & Ostrich Compound.",
                "stand_mode": "sparse_margin",
                "tree_guild": "xeric_scrub",
                "grass_density": 0.24,
                "understory_density": 0.44,
                "landform": "basalt",
            },
        ],
    },
    {
        "id": "hearths",
        "name": "Hearth Holds",
        "source": "biomes/hearths",
        "default_station": "crystals",
        "region_note": "Hypogene geothermal caverns and Tungang underground holds 40-70 m directly beneath the Rift Rim's thermosynthetic Hearth vents: Naica-scale 12 m selenite megacrystal chambers over 55 degC feeder wells, gypsum chandeliers, fumaroles, and vent-warmed active shelves where the Tungangs cultivate dark crops and render hearth wax.",
        "sky_preset": {"turbidity": 2.3, "mie": 0.007, "hour": 14.5, "fog_density": 0.00022, "grass_tint": [0.34, 0.48, 0.26]},
        "stations": [
            {
                "id": "crystals",
                "name": "Cave of Crystals — Selenite Megabeams & Feeder Well",
                "page": "biomes/hearths/dist/hearths-crystals.html",
                "view_name": "The Cave of Crystals",
                "box_half": 160,
                "host_export": "all",
                "summary": "Drained hypogene chamber 40 m under the Rift Rim Hearth shelf: 10-14 m translucent selenite megacrystal beams crisscrossing 50 degC humid air above a 55 degC feeder well, bladed gypsum floors, daylight vent shafts from the hearth disc above, and Tungang hearth-wax lamps.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.0,
                "landform": "hydrothermal",
            },
            {
                "id": "hold",
                "name": "Tungang Hearth Hold — Active Geothermal Storey & Chandeliers",
                "page": "biomes/hearths/dist/hearths-hold.html",
                "view_name": "The landing pool",
                "box_half": 160,
                "host_export": "all",
                "summary": "Active lower storey 70 m under the Hearth vents: warm & scalding hydrothermal pools, hypogene gypsum chandeliers, steaming fumarole throat, and dry rock shelves above the water table where the Tungangs tend dark crops, cure hearth wax, and bottle stalk brine.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.0,
                "landform": "hydrothermal",
            },
        ],
    },
    {
        "id": "crater-drylands",
        "name": "Crater Drylands",
        "source": "biomes/crater-drylands",
        "default_station": "burn-mosaic",
        "region_note": "Rain-shadow kiln-and-bloom steppe (BSh/Aw/XS, -1,290 to +1,400 m, 1.54-1.88 atm) across the Crater Drylands N & S polygons: 4-stage pyrophytic burn mosaics, stepped impact-melt granophyre kopjes crowned by Scyvoi clan camps & tamga rock brands, Aw termite-mound savannah edges, abyssal Steampits-margin salt pans, and titanium-basalt lava tongues.",
        "sky_preset": {"turbidity": 3.10, "mie": 0.012, "hour": 15.3, "fog_density": 0.00018, "grass_tint": [0.58, 0.50, 0.26]},
        "stations": [
            {
                "id": "burn-mosaic",
                "name": "Scyvoi Rock, Seep & Four-Stage Pyrophytic Burn Mosaic",
                "page": "biomes/crater-drylands/dist/crater-drylands-n.html",
                "box_center": [-480, -130],
                "box_half": 280,
                "target_hint": [-620, -210],
                "host_export": "all",
                "summary": "Heart of Crater Drylands N (-580 m, 1.72 atm): stepped granophyre tors of the Scyvoi Rock & spring-fed green seep pool amid a 4-stage foehn-driven burn mosaic (fresh char with fire-lilies, magenta/gold superblooms, resprouting prism-mallee lignotubers & pyre-pillars), Scyvoi kopje camp with carved tamga brands, fire-salamanders, steppe bison, and 6-limbed ash-runners.",
                "stand_mode": "open",
                "tree_guild": "acacia",
                "grass_density": 0.46,
                "understory_density": 0.76,
                "landform": "tor",
            },
            {
                "id": "edge",
                "name": "SW Savannah Edge — Termite Cathedrals, Baobabs & Frequent Burns",
                "page": "biomes/crater-drylands/dist/crater-drylands-edge.html",
                "box_half": 280,
                "host_export": "all",
                "summary": "Moister Aw transition belt toward SW Bay (-750 m, 1.76 atm, 770 mm): annual grass-fire bloom mosaic, 5-7 m fluted red-clay termite cathedrals, SW Bay cousin umbrella-thorns & bottle baobabs, waterhole kopje ringed by flame-crowns, mound-termites, burn-hawks, and Scyvoi scouts.",
                "stand_mode": "open",
                "tree_guild": "acacia",
                "grass_density": 0.66,
                "understory_density": 0.80,
                "landform": "tor",
            },
            {
                "id": "salt",
                "name": "Abyssal Salt Pans, Brine Pools & XV Savannah Islands",
                "page": "biomes/crater-drylands/dist/crater-drylands-salt.html",
                "box_half": 280,
                "host_export": "all",
                "summary": "Lowest, hottest Crater Drylands N floor beside the Steampits (-1,290 m, 1.88 atm, +32 degC): polygonal cracked halite pans, crimson-to-turquoise brine pools, chenopod salt-steppe & raised XV abyssal-savannah islands with giant dense-air mallee scrub, salt-raking cargo, and plains-hoppers.",
                "stand_mode": "sparse_margin",
                "tree_guild": "acacia",
                "grass_density": 0.22,
                "understory_density": 0.48,
                "landform": "evaporite",
            },
            {
                "id": "south",
                "name": "Crater Drylands S — Titanium-Basalt Lava Tongues & Cool Kiln",
                "page": "biomes/crater-drylands/dist/crater-drylands-s.html",
                "box_half": 280,
                "host_export": "all",
                "summary": "Southern climb toward Godstep & the SE Rim (+290-1,100 m, 1.54 atm): four dark lobed titanium-basalt lava tongues colonized by violet-bronze black mallee & pincushion gem-pods, granophyre kopjes, Af gully galleries, and cool-kiln copper-flushing scrub.",
                "stand_mode": "open",
                "tree_guild": "acacia",
                "grass_density": 0.42,
                "understory_density": 0.68,
                "landform": "basalt",
            },
        ],
    },
    {
        "id": "savannah-rim",
        "name": "Savannah Rim",
        "source": "biomes/abyssal-savannah",
        "default_station": "serim",
        "region_note": "Ferricrete ironstone pavements, kaolin breakaways, granite kopjes, and monsoon parkland crowning the SE, E, and N Savannah Rims (1.42-1.76 atm): Boswellia incense & copper-flushing rust-miombo in the SE Incense Country, Palaeozoic Sigillaria fire-scales, wormwick glasswands & giant-bee combtrees on the E Old Lines, 7 m Screamer blind-grass & 220 m standing-dead bone-giants on the N Rim, and caprock slope galleries descending into the East Abyss.",
        "sky_preset": {"turbidity": 2.75, "mie": 0.010, "hour": 15.2, "fog_density": 0.00016, "grass_tint": [0.56, 0.52, 0.25]},
        "stations": [
            {
                "id": "serim",
                "name": "SE Savannah Rim — The Incense Country & Rust-Miombo Kopjes",
                "page": "biomes/abyssal-savannah/dist/abyssal-savannah-serim.html",
                "view_name": "The savannah",
                "box_half": 280,
                "host_export": "all",
                "summary": "Pisolitic ironstone & granite-kopje monsoon savannah of the SE Rim: peeling-paperbark Boswellia incense trees, swollen Adenium rain-roses, Dracaena rain-dragons, rain-bottles, copper-red flushing rust-miombo, cloud-avocados & Giant-leaning (az 66 deg) tree-ferns, and Izani/Talei frankincense & dragon's-blood trade posts.",
                "stand_mode": "open",
                "tree_guild": "acacia",
                "grass_density": 0.68,
                "understory_density": 0.82,
                "landform": "tor",
            },
            {
                "id": "erim",
                "name": "E Savannah Rim — The Old Lines, Glasswands & Combtrees",
                "page": "biomes/abyssal-savannah/dist/abyssal-savannah-erim.html",
                "view_name": "The savannah",
                "box_half": 280,
                "host_export": "all",
                "summary": "Ancient Palaeozoic-relict ferricrete plateau above the East Abyss: windward-charred Sigillaria fire-scale poles, synchronous post-burn monsoon cycads, Calamites dambo-tails, az-66-deg Giant-combed Xanthorrhoea emberspikes, fire-orange resurrection bolsters, wormwick-lacquer silica glasswands, giant-bee combtrees, and Fort Ordo Beast-Rider boundary markers.",
                "stand_mode": "open",
                "tree_guild": "acacia",
                "grass_density": 0.62,
                "understory_density": 0.80,
                "landform": "mesa",
            },
            {
                "id": "north",
                "name": "N Savannah Rim — Seven-Metre Blind-Grass & Standing Bone-Giants",
                "page": "biomes/abyssal-savannah/dist/abyssal-savannah-north.html",
                "view_name": "The savannah",
                "box_half": 280,
                "host_export": "all",
                "summary": "Northern frontier between the Hyperjungle and the outer wall: 5-8 m claustrophobic blind-grass sliced by 3 m Screamer ambush lanes, 180-240 m bleached standing-dead bone-giant emergent skeletons draped in widow's-hair, bloodwood gallery creeks, fluted termite cathedrals, and non-literate Screamer skull-and-ochre territory poles.",
                "stand_mode": "open",
                "tree_guild": "broadleaf",
                "grass_density": 0.90,
                "understory_density": 0.88,
                "landform": "tor",
            },
            {
                "id": "rim-slope",
                "name": "Abyssal Savannah Rim Slope — Redbed Caprock Scarp & Shelf-Umbrellas",
                "page": "biomes/abyssal-savannah/dist/abyssal-savannah.html",
                "view_name": "The savannah",
                "box_half": 280,
                "host_export": "all",
                "summary": "Gentle redbed caprock descent into the East Abyss (50/50 terrestrial & Palaeozoic-xeno transition): 240 m terraced sandstone scarp, seasonal bench pan, tiered shelf-umbrella trees, purple pyrophytic vain fronds, Pleuromeia lycopsid stubs, Glossopteris tongue-trees, kopje figs, and Talei wayside milestones.",
                "stand_mode": "open",
                "tree_guild": "acacia",
                "grass_density": 0.64,
                "understory_density": 0.78,
                "landform": "mesa",
            },
        ],
    },
    {
        "id": "rheolith",
        "name": "Rheolith",
        "source": "biomes/rheolith",
        "default_station": "throat",
        "region_note": "Four-Day panspermia mineral-and-polysiloxane biosphere (180-550 C, concentrated H2SO4 & volcanic vapour solvent, zero bioluminescence) inhabiting Krator's volcanic throats, caldera ring-faults, geyser constrictions, and floating lava-lake crusts: Choke-Coral zeolite baffles, Seebeck Wire-Vein telluride needles, Foam-Reef crust-buoyancy keels, HF/SiF4 Flux-Creeper grazers, and all 8 diagnostic surface byproducts (5-fold GeSe Star-Eggs, hexagonal Throat-Collars, Bismuth Hair-Nests, Scar-Plugs, Ringing Lava Blisters, Comb-Plates, steam-fluttering Throat-Skins, and white SiF4/selenium Etch-Halos) linked to wild Ranj siloxane fruiting.",
        "sky_preset": {"turbidity": 3.40, "mie": 0.016, "hour": 15.1, "fog_density": 0.00024, "grass_tint": [0.34, 0.31, 0.24]},
        "stations": [
            {
                "id": "throat",
                "name": "The Breached Throat — SE Throne Rift Graben & Mineral-Siloxane Conduit",
                "page": "biomes/rheolith/dist/rheolith.html",
                "view_name": "Graben overlook",
                "box_half": 240,
                "host_export": "all",
                "summary": "Collapsed SE Throne rift graben at +1,380 m (1.18 atm) peering down into a live 340-540 C vitriolic conduit lined with Choke-Coral, Wire-Vein, Foam-Reef & Flux-Creepers; ringed by all 8 surface byproducts, native bismuth hopper pockets, fruiting wild Ranj on the warm siloxane halo vs stunted rim Ranj, and Andaru/Geomancer reagent craft.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.0,
                "landform": "basalt",
            },
            {
                "id": "blister-bench",
                "name": "Foam-Reef Lava-Sill Blister Bench, Wild Ranj Halo & Star-Egg Apron",
                "page": "biomes/rheolith/dist/rheolith.html",
                "view_name": "Ringing lava blisters",
                "box_center": [56, -8],
                "box_half": 220,
                "target_hint": [76, -22],
                "host_export": "all",
                "summary": "Buoyed pahoehoe lava-sill bench east of the Breached Throat (+1,380 m): blue-sheened Ringing Lava Blisters (160-180 Hz shod-staff pitch over basal Foam-Reef gas keels), flipped hexagonal Comb-Plate raft-slag, fruiting wild Ranj bathed in volatile siloxane-selenium vapour, and split 5-fold GeSe Star-Egg bombs across the SE ballistic apron.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.0,
                "understory_density": 0.0,
                "landform": "basalt",
            },
        ],
    },
    {
        "id": "ricochetpeaks",
        "name": "Ricochet Peaks",
        "source": "biomes/ricochetpeaks",
        "default_station": "ringlake",
        "region_note": "12-crater secondary-impact boreal archipelago (+3,180 to +5,100 m, 1.08 to 0.82 atm, Dfb/Dfc/ET, 100% terrestrial flora & fauna, zero bioluminescence): annular sapphire moat-lakes around central rebound peak islands with radial shatter-cone suevite tors and inverted cold-air frost-hollow treelines, Skipper's Notch V-pass bandit toll-gate & spruce abatis, boiling hydrothermal sinter pools, glazed black tagamite impact-melt glass veined with meteoritic Fe-Ni-Au, 5 hollow Erebus fumarolic rime-ice chimneys, and Boreal-Yuni 62 deg snow-shingle over-roof homesteads.",
        "sky_preset": {"turbidity": 2.35, "mie": 0.008, "hour": 14.4, "fog_density": 0.00010, "grass_tint": [0.22, 0.36, 0.18]},
        "stations": [
            {
                "id": "ringlake",
                "name": "Annular Moat-Lake, Shatter-Cone Rebound Island & Boreal-Yuni Homestead",
                "synthetic": "rp_ringlake",
                "summary": "Canonical secondary-impact crater (+3,250 m, 1.07 atm, Dfb): sapphire annular moat-lake ringing a central suevite rebound peak with radial shatter-cone tors, inverted cold-air frost-hollow sedge treeline (<+5.8 m) below a spruce-larch thermal belt, and a Boreal-Yuni shore homestead retrofitted with 62 deg larch snow-shingle over-roofs.",
                "stand_mode": "climax",
                "tree_guild": "conifer",
                "grass_density": 0.56,
                "understory_density": 0.55,
                "landform": "tor",
            },
            {
                "id": "notch",
                "name": "Skipper's Notch — Twin-Crater V-Pass, Bandit Toll-Gate & Spruce Abatis",
                "synthetic": "rp_notch",
                "summary": "Venturi-swept septum V-pass (+3,820 m, 0.99 atm, Dfc) dividing twin sapphire crater lakes: wind-flagged rim junipers, The Skippers' timber watchtower, palisade toll-gate, and sharpened spruce chevaux-de-frise abatis.",
                "stand_mode": "open",
                "tree_guild": "conifer",
                "grass_density": 0.42,
                "understory_density": 0.45,
                "landform": "tor",
            },
            {
                "id": "vents",
                "name": "Hydrothermal Crater Basin — Boiling Sinter Pools & Soaking Macaques",
                "synthetic": "rp_vents",
                "summary": "Impact-fractured hydrothermal floor (+3,180 m, 1.08 atm, Dfb): six 62-74 C silica/sulfur/copper sinter fumarole pools ringed by bare >60 C scald aprons, warm emerald lake, soaking thermal macaques, and rival Boreal-Yuni bath-claim vs Skipper bandit camp.",
                "stand_mode": "open",
                "tree_guild": "conifer",
                "grass_density": 0.48,
                "understory_density": 0.50,
                "landform": "geyser",
            },
            {
                "id": "glasssheet",
                "name": "Glazed Tagamite Impact-Melt Pavement, Fe-Ni-Au Veins & Assay Post",
                "synthetic": "rp_glasssheet",
                "summary": "Frost-cracked black tagamite impact-melt glass sheet (+3,580 m, 1.02 atm, Dfc) cut by four meteoritic taenite Fe-Ni-Au ore veins colonized by cobalt-blue nickel heather and three-clawed bonsai glass pines, beside a Yuni Geomancer flux assay post.",
                "stand_mode": "sparse_margin",
                "tree_guild": "conifer",
                "grass_density": 0.22,
                "understory_density": 0.35,
                "landform": "basalt",
            },
            {
                "id": "highbowl",
                "name": "High Frozen Bowl (+5,100 m) — Rime Tarn & Erebus Fumarolic Ice Chimneys",
                "synthetic": "rp_highbowl",
                "summary": "Periglacial summit impact crater (+5,100 m, 0.82 atm, ET, -12.5 C): frozen rime-crusted crater bowl where five 7.4-13.2 m hollow Erebus fumarolic rime-ice chimneys exhale warm steam lined with thermophilic steam moss and chimney algae.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.04,
                "understory_density": 0.15,
                "landform": "glacier",
            },
        ],
    },
    {
        "id": "greenstep",
        "name": "Greenstep",
        "source": "biomes/greenstep",
        "default_station": "tallwalls",
        "region_note": "Five ponded windward Ti-basalt flood-lava terraces & collapsed/roofed lava-tube rilles (+920 to +3,280 m, zero bioluminescence): twin 430 m Great Veil & 600 m Gate curtain waterfalls, right-handed chiral cloud forest, roofed Da-Holwey lava-tube smithy gallery lit solely by a 90 m collapse skylight, three natural basalt rille bridges, and the Vrivolci four-armed Free-Giant sanctuary.",
        "sky_preset": {"turbidity": 2.95, "mie": 0.012, "hour": 14.5, "fog_density": 0.00016, "grass_tint": [0.18, 0.40, 0.16]},
        "stations": [
            {
                "id": "tallwalls",
                "name": "Citadel of Tallwalls & Twin 430 m Great Veil Curtain Waterfalls",
                "synthetic": "gs_tallwalls",
                "summary": "Terrace III Citadel promontory (+1,980 m): Vrivolci trilithon gate, ishigaki walls, Unchained Hall, Council of Torcs, and Defaced Eye Monument perched between twin 430 m Great Veil curtain waterfalls and right-handed chiral coilbark groves.",
                "stand_mode": "climax",
                "tree_guild": "broadleaf",
                "grass_density": 0.64,
                "understory_density": 0.65,
                "landform": "basalt",
            },
            {
                "id": "gatestep",
                "name": "Terrace I Gate Mere, 600 m Gate Falls & Vrivolci Toll Bastions",
                "synthetic": "gs_gatestep",
                "summary": "Lowest Ti-basalt threshold (+920 m): monumental 600 m Gate Falls thundering into Gate Mere between twin Vrivolci toll and gorge-catapult bastions, barge quay, and spray-drenched crozier tree-ferns.",
                "stand_mode": "climax",
                "tree_guild": "broadleaf",
                "grass_density": 0.68,
                "understory_density": 0.65,
                "landform": "basalt",
            },
            {
                "id": "loamstep",
                "name": "Terrace II Loamstep — Bunded Free-Giant Paddy Pools & Cork-Timber Mill",
                "synthetic": "gs_loamstep",
                "summary": "Fertile volcanic-loam second terrace (+1,465 m) below the Great Veil spray: five bunded wet rice and taro paddy pools, Vrivolci paddy watermill granary, cork-oak timber mill, and Freedman's Court.",
                "stand_mode": "open",
                "tree_guild": "broadleaf",
                "grass_density": 0.72,
                "understory_density": 0.65,
                "landform": "basalt",
            },
            {
                "id": "rilleforge",
                "name": "Da-Holwey Roofed Lava-Tube Rille Forge & 90 m Collapse Skylight",
                "synthetic": "gs_rilleforge",
                "summary": "Roofed 35 m-wide columnar-basalt lava-tube gallery (+1,930 m) lit solely by a 90 m circular collapse skylight and warm smithy charcoal hearths (zero biological cave glow!), where a 14 m rille waterfall drives Vrivolci four-arm waterwheel trip-hammer forges.",
                "stand_mode": "sparse_margin",
                "tree_guild": "broadleaf",
                "grass_density": 0.26,
                "understory_density": 0.35,
                "landform": "basalt",
            },
            {
                "id": "cloudstep",
                "name": "Terrace IV Cloudstep — Three Natural Basalt Rille Bridges & Chiral Forest",
                "synthetic": "gs_cloudstep",
                "summary": "Upper cloud-forest terrace (+2,595 m): unroofed Clodosriba lava-tube rille spanned by three 45-75 m natural columnar-basalt roof bridges, Vrivolci spiral trilithon shrine, right-handed chiral spiral-trumpets, and boulder-mimicking 6-limbed mosshorns.",
                "stand_mode": "climax",
                "tree_guild": "broadleaf",
                "grass_density": 0.58,
                "understory_density": 0.60,
                "landform": "basalt",
            },
            {
                "id": "headvent",
                "name": "Terrace V Headvent — Fissure Spatter Cones & Steaming Paramo Crater-Bog",
                "synthetic": "gs_headvent",
                "summary": "Highest shield source terrace (+3,280 m): three black-red basaltic spatter cones, warm steaming fumarole crater-bog, giant groundsel paramo rosettes, Vrivolci herder ishigaki cot, and spiral-horned argali.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.46,
                "understory_density": 0.45,
                "landform": "basalt",
            },
        ],
    },
    {
        "id": "nsemiarid",
        "name": "N Semiarid (The Walking Steppe)",
        "source": "biomes/nsemiarid/PLAN.md",
        "default_station": "steppe",
        "region_note": "Northern wind-swept loess steppe (+485 to +3,180 m): wind-spinning 8-vane trumpet rotor bells, nocturnal amber-gold floating lantern bulbs on the low steppe, 13 wind-travelling & dew-condensing weirds, south-aspect snowbed exclusion on the high steppe, and concentric aragonite/borate recession strandlines.",
        "sky_preset": {"turbidity": 2.15, "mie": 0.006, "hour": 14.5, "fog_density": 0.00014, "grass_tint": [0.54, 0.48, 0.30]},
        "stations": [
            {
                "id": "steppe",
                "name": "The Walking Steppe — Spinning Wind-Trumpets, Night Lanterns & Barchan Nomad Halt",
                "synthetic": "ns_steppe",
                "summary": "Rolling northern loess steppe (+1,120 m) with crescentic barchan saxaul dunes, 14 wind-spinning 8-vane trumpet rotor bells, 16 nocturnal detaching amber-gold lantern bulbs, feral Ancient orchard groves, and Sadu nomad tents.",
                "stand_mode": "sparse_margin",
                "tree_guild": "steppe_scrub",
                "grass_density": 0.44,
                "understory_density": 0.42,
                "landform": "loess",
            },
            {
                "id": "high",
                "name": "High Montane Steppe — Bristlecone Wind-Scarp & Bare South-Aspect Snowbeds",
                "synthetic": "ns_high",
                "summary": "Cold wind-scoured upper steppe bench (+3,180 m): twisted bristlecone, pinyon, drypine and juniper stands, lingering south-aspect snowbed hollows with strictly zero rooted flora, and high-pass pastoralist tents (`0` glow).",
                "stand_mode": "sparse_margin",
                "tree_guild": "subalpine_gnarled",
                "grass_density": 0.34,
                "understory_density": 0.36,
                "landform": "breccia",
            },
            {
                "id": "strandlines",
                "name": "Recession Strandlines — Concentric Aragonite Steps, Selenite Slabs & Rose Borate Pan",
                "synthetic": "ns_strandlines",
                "summary": "Eighteen concentric white aragonite and borate recession terraces (+485 m) stepping down to a rose-potash terminal pan, `yearsDry`-tiered stepcones, translucent non-glowing window plants, selenite crystal slabs, and salt-cutter camp (`0` glow).",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.16,
                "understory_density": 0.28,
                "landform": "evaporite",
            },
        ],
    },
    {
        "id": "dambasins",
        "name": "Dam Basins",
        "source": "biomes/dambasins/PLAN.md",
        "default_station": "port",
        "region_note": "Catastrophically drained pre-breach reservoir basins (+582 to +1,050 m) + cross-biome `DbOverlayPass`: bone-dry mudcracked harbor beds (`0` water on `port` & `graveyard`!), +640 m white calcite bathtub rings, high-and-dry concrete quays on exposed pilings, twin 26 m sheared rebar-bristling dam abutments, and 1K-PBR rusted steel vessel hulks.",
        "sky_preset": {"turbidity": 2.15, "mie": 0.006, "hour": 14.5, "fog_density": 0.00014, "grass_tint": [0.46, 0.42, 0.28]},
        "stations": [
            {
                "id": "port",
                "name": "High-and-Dry Port — Exposed-Piling Quays, Gantry Cranes & Stranded Harbor Hulks",
                "synthetic": "db_port",
                "summary": "Bone-dry mudcracked harbor basin (+598 m, strictly `0` water!) beneath the +640 m white calcite bathtub-ring scarp: two concrete pier quays on 11 m exposed pilings with lattice gantry cranes, three heeled rusted steel working vessels, and 6-limbed rust-crabs.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.14,
                "understory_density": 0.25,
                "landform": "loess",
            },
            {
                "id": "graveyard",
                "name": "West Notch Breach Graveyard — Sheared Rebar Dam Monoliths & 13-Ship Jam",
                "synthetic": "db_graveyard",
                "summary": "Drained breach throat (+582 m, strictly `0` water!) flanked by twin 26 m sheared concrete gravity-dam abutments bristling with bent rebar, choked with 13 jammed rusted steel vessel hulks and post-breach salvage scaffolds.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.12,
                "understory_density": 0.22,
                "landform": "breccia",
            },
            {
                "id": "east",
                "name": "East Moat Rust Gardens — Hypertree-Swallowed Hulks & Laterite Strandlines",
                "synthetic": "db_east",
                "summary": "Humid +1,050 m Korona-margin recession benches where six pre-breach rusted steel ship hulks are half-swallowed by buttressed hypertrees, ferrophile `hulkvine` rust gardens, and rust-fern colonies.",
                "stand_mode": "climax",
                "tree_guild": "broadleaf",
                "grass_density": 0.42,
                "understory_density": 0.56,
                "landform": "laterite",
            },
        ],
    },
    {
        "id": "scablands",
        "name": "Channeled Scablands & Floodlands",
        "source": "biomes/scablands/PLAN.md",
        "default_station": "coulee",
        "region_note": "Catastrophic dam-breach megaflood scablands (`floodzone`, +540 to +864 m) + cross-biome `ScOverlayPass`: 107 m horseshoe Dry Falls plucked columnar Ti-basalt fossil cataract, teardrop Palouse-loess islands, rebar-studded concrete erratics, walkable 9x8x7 m amethyst-druse geode cavern, +834 m stranded ship wrack line, and nocturnal violet `glowwillow` strait.",
        "sky_preset": {"turbidity": 2.10, "mie": 0.0055, "hour": 14.5, "fog_density": 0.00012, "grass_tint": [0.34, 0.44, 0.24]},
        "stations": [
            {
                "id": "coulee",
                "name": "Grand Coulee & 107 m Dry Falls Fossil Cataract, Teardrop Loess Islands & Walkable Geode",
                "synthetic": "sc_coulee",
                "summary": "107 m horseshoe Dry Falls plucked columnar Ti-basalt fossil cataract (`0` waterfall!) plunging to an emerald plunge tarn, streamlined teardrop loess islands, vortex kolk potholes, rebar-concrete erratics, and a walkable 9x8x7 m split amethyst-druse geode cavern.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.24,
                "understory_density": 0.30,
                "landform": "basalt",
            },
            {
                "id": "highline",
                "name": "+834 m Megaflood High-Water Wrack Line, Touchet Rhythmites & Stranded Working Craft",
                "synthetic": "sc_highline",
                "summary": "Touchet graded silt-sand rhythmite benches and giant-current-ripple (`GCR`) flood-gravel waves crowned along the +834 m high-water mark by five stranded 28-66 m rusted steel working vessels, rebar erratics, and salvager yurts.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.32,
                "understory_density": 0.34,
                "landform": "loess",
            },
            {
                "id": "highline-nw",
                "name": "NW Flood Strait (+834 m Trimline) — Even-Aged Pioneer Forest & Nocturnal Violet Glowwillows",
                "synthetic": "sc_highline_nw",
                "summary": "100 m flood-stripped Ti-basalt strait below the +834 m trimline colonized by an even-aged post-flood pioneer birch, alder, and nocturnal-violet `glowwillow` cohort (`0` stage-4 snags below +834 m, untouched climax forest above!).",
                "stand_mode": "climax",
                "tree_guild": "broadleaf",
                "grass_density": 0.46,
                "understory_density": 0.52,
                "landform": "basalt",
            },
        ],
    },
    {
        "id": "nwouterwall",
        "name": "NW Outer Wall (Yeti High Country)",
        "source": "biomes/nwouterwall/PLAN.md",
        "default_station": "steppe",
        "region_note": "Subarctic Outer Wall high country (*Khaay Qantïr*, +4,597 to +5,716 m, 0.90 -> 0.78 atm hypoxic moat): aspect-split Leng golden-larch forest-steppe & layered valley `aufeis`, Leng solar thermal `snowpotato` pockets (+ poisonous `bearroot`!), permafrost `taiga` with a 38 m split-ice-core `pingo` & thermokarst `alases`, and permanent wood-fiber pycrete capital *Qoold Lheek* (`0` glow, `0` hexapods!).",
        "sky_preset": {"turbidity": 2.05, "mie": 0.005, "hour": 14.6, "fog_density": 0.00012, "grass_tint": [0.56, 0.48, 0.24]},
        "stations": [
            {
                "id": "steppe",
                "name": "Leng Forest-Steppe (+4,597 m) — Aspect-Split Golden Furlarch, Aufeis & Solar Thermal Pockets",
                "synthetic": "no_steppe",
                "summary": "Aspect-split Leng valley (+4,597 m, 0.90 atm): shaded south-facing slope in golden `furlarch` & `stonepine`, sunny north-facing slope in silver `plumegrass` & `furflower`, valley-floor layered blue-white `aufeis`, 14 drystone `snowpotato` solar thermal pockets, and Yeti-reoccupied Leng ruin.",
                "stand_mode": "open",
                "tree_guild": "conifer",
                "grass_density": 0.36,
                "understory_density": 0.40,
                "landform": "granite",
            },
            {
                "id": "taiga",
                "name": "Permafrost Furlarch Taiga (+5,068 m) — 38 m Split-Ice-Core Pingo, Sorted Polygons & Thaw-Lake Alases",
                "synthetic": "no_taiga",
                "summary": "Continuous permafrost tableland (+5,068 m, 0.85 atm, -2 degC): open `furlarch` & white `deerlichen` taiga, 16 m sorted stone polygons, four thermokarst `alases` ringed by `cottongrass` & `sphagnum`, a 38 m hydro-laccolith `pingo` ruptured at its summit exposing massive blue-white core ice, and Khaayken reindeer camp.",
                "stand_mode": "open",
                "tree_guild": "conifer",
                "grass_density": 0.28,
                "understory_density": 0.44,
                "landform": "peat",
            },
            {
                "id": "yeti",
                "name": "Qoold Lheek (+5,716 m, 0.78 atm) — Permanent Pycrete Capital, Frozen High Lake & Woolly Snowballs",
                "synthetic": "no_yeti",
                "summary": "Hypoxic thin-air Yeti capital *Qoold Lheek* (+5,716 m, 0.78 atm, -4 degC) overlooking the frozen +5,680 m High Lake & ice quarry: permanent wood-fiber blue-white pycrete halls, domes, byres & corrals, lobate rock-glacier ridges, woolly `snowball` rosettes, `edelweiss`, and cliff `goldroot`.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.14,
                "understory_density": 0.28,
                "landform": "granite",
            },
        ],
    },
    {
        "id": "cut",
        "name": "The Cut (The Eigenweapon Bowl)",
        "source": "biomes/cut/PLAN.md",
        "default_station": "floor",
        "region_note": "Ancient spherical Eigenweapon excision bowl (-1,456 m / 1.92 atm floor to +4,936 m / 0.88 atm razor lip): mirror-smooth zero-noise cut surfaces, `CUT.field(x, z)` radial/tangential combed `hyperbamboo` & `rankgrass`, strict `{0.7, 1.0, 1.4}` discrete size quantisation, clean mathematical spherical void bites, crepuscular ice-blue `hecho` dusk/dawn ghost echoes (`floor` ONLY!), `contact-marble` skarn & 3-size `measuremelon` terraces (`14%` `stuck`), and nested `circlelichen` rings on the unweathered `28°` sawn megabreccia face.",
        "sky_preset": {"turbidity": 2.10, "mie": 0.0055, "hour": 14.5, "fog_density": 0.00011, "grass_tint": [0.32, 0.50, 0.26]},
        "stations": [
            {
                "id": "floor",
                "name": "Bowl Floor (-1,456 m, 1.92 atm) — Combed & Bitten Hyperbamboo, Twilight Echoes & Ranked Salt Steppe",
                "synthetic": "ct_floor",
                "summary": "Mirror-smooth concave Eigenweapon bowl floor (-1,456 m, 1.92 atm, warp `s = 0.80`, `0` terrain noise!) meeting calm Upper Salt Lake: 20-deg `CUT.field`-combed jade `hyperbamboo` groves quantised strictly to `{0.7, 1.0, 1.4}` with clean spherical bites exposing hollow node septa, crepuscular ice-blue `hecho` dusk/dawn ghost echoes, ruler-ranked salt-steppe `rankgrass`, and Dilihan camp.",
                "stand_mode": "climax",
                "tree_guild": "broadleaf",
                "grass_density": 0.0,
                "understory_density": 0.0,
                "landform": "evaporite",
            },
            {
                "id": "wall",
                "name": "Dilihan 11-Deg Cut Wall (-140 m, 1.64 atm) — Contact-Marble Skarn, 3-Size Measuremelon Terraces & Ravine",
                "synthetic": "ct_wall",
                "summary": "11-deg mirror-smooth cut wall (-140 m, 1.64 atm, warp `s = 0.25`) incised by a wet mountain ravine with nocturnal `greattrumpet` trees, white/blue-veined `contact-marble` & epidote-garnet skarn quarry adit, stone-retained `measuremelon` terraces (`{0.7, 1.0, 1.4}` sizes with `14%` permanently `stuck` green!), and Dilihan courtyard villa.",
                "stand_mode": "open",
                "tree_guild": "broadleaf",
                "grass_density": 0.0,
                "understory_density": 0.0,
                "landform": "marble",
            },
            {
                "id": "face",
                "name": "Razor Cut Lip (+4,936 m, 0.88 atm) — Unweathered 28-Deg Sawn Megabreccia, Circle-Lichen & Crest Observatory",
                "synthetic": "ct_face",
                "summary": "Razor-sharp +4,936 m geometric boundary (`s = 0.0`, strictly `0` glow & `0` echoes!) where the unweathered 28-deg mirror-smooth `rock.cut.polished` sawn megabreccia plane (`0` caves, `0` stacks, dotted ONLY with nested non-touching `circlelichen` rings) slices into the jagged Outer Wall mountain crest and Republican astro-watch observatory.",
                "stand_mode": "sparse_margin",
                "tree_guild": "conifer",
                "grass_density": 0.0,
                "understory_density": 0.0,
                "landform": "breccia",
            },
        ],
    },
    {
        "id": "wouterwall",
        "name": "W Outer Wall",
        "source": "biomes/wouterwall/PLAN.md",
        "default_station": "tablelands",
        "region_note": "Western impact-wall bench (+3,664 to +4,989 m, 1.01 -> 0.86 atm): 100-200 m wind-draped buff `loess` *yuan* plateaus & *mao* terraced knolls over Voronoi `megabreccia`, Hayrant *yaodong* cave-dwellings & *sutar-pira* cyber-totems (`hayrant.glb`), 5-crop rotated loess terraces, black wind-cemented `dusttower` mounds, rotational `megabreccia` landslip pinnacles & `puya` century spikes, paired old-soliflucted vs fresh-angular `sturzstrom` lobes, and Dalab southern escarpment spring-line box canyons (`0` glow, `0` hexapods!).",
        "sky_preset": {"turbidity": 2.25, "mie": 0.0062, "hour": 14.5, "fog_density": 0.00013, "grass_tint": [0.54, 0.48, 0.26]},
        "stations": [
            {
                "id": "tablelands",
                "name": "Loess Yuan Tablelands (+3,664 m) — 145 m Trunk Gully, Yaodong Cave-Houses, Earth Pillars, Dust Towers & 5-Crop Terraces",
                "synthetic": "wow_tablelands",
                "summary": "125 m buff loess *yuan* plateau & terraced *mao* knolls (+3,664 m, 1.01 atm, Dsb) incised by a 145 m trunk gully to basal `megabreccia` & contact spring brook: 5 rotated Hayrant terrace crops (`dustmillet`, `dust-lentil`, `redstem`, `bench-garlic`, `wallhemp`), *yaodong* cave-houses, *sutar-pira* cyber-totems, boulder-capped earth pillars, and plateau `dusttower` mounds.",
                "stand_mode": "open",
                "tree_guild": "conifer",
                "grass_density": 0.34,
                "understory_density": 0.38,
                "landform": "loess",
            },
            {
                "id": "slumps",
                "name": "Rotational Megabreccia Slumps (+4,688 m) — Antithetic Scarps, Landslip Pinnacles, Puya Spikes & +4,430 m Trench Lake",
                "synthetic": "wow_slumps",
                "summary": "Loess-free +4,688 m (0.89 atm, Dfc, -1 degC) rotational `megabreccia` landslip bench above the +4,430 m sag-trench lake: three back-tilted slump blocks with uphill-facing antithetic scarps & sag ponds, 16-42 m Storr-like landslip pinnacles, giant `puya` spear rosettes with century bloom spikes, and Hayrant trench-fishery camp.",
                "stand_mode": "sparse_margin",
                "tree_guild": "conifer",
                "grass_density": 0.22,
                "understory_density": 0.30,
                "landform": "breccia",
            },
            {
                "id": "sturzstrom",
                "name": "Paired Sturzstrom Runout Lobes (+4,989 m) — Soliflucted Old Lobe vs Angular Fresh Megablocks & Rim-Dammed Lake",
                "synthetic": "wow_sturzstrom",
                "summary": "Paired high-wall rock-avalanche runout lobes (+4,989 m, 0.86 atm, Dfc/ET, -2 degC): weathered lichened old lobe ribbed with periglacial solifluction terraces beside an angular grooved fresh `megabreccia` lobe (`0` solifluction!) carrying 12-34 m rafted megablocks and damming a +4,978.5 m meltwater lake.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.12,
                "understory_density": 0.22,
                "landform": "breccia",
            },
            {
                "id": "edge",
                "name": "Eastern Escarpment Box Canyon (+3,680 m) — Mid-Wall Loess-Contact Spring Waterfall, Dust Towers & Dalab Ecotone",
                "synthetic": "wow_edge",
                "summary": "Southern escarpment edge (+3,680 m, 1.01 atm, Dfb/Dsb) overlooking Waywater & Ancient's Valley: 140 m amphitheatre-head box canyon slicing through buff loess into basal `megabreccia`, contact spring-line waterfall emerging halfway down the headwall (`0` water on dry plateau above!), plateau `dusttower` mounds, and Dalab road-station.",
                "stand_mode": "open",
                "tree_guild": "conifer",
                "grass_density": 0.30,
                "understory_density": 0.36,
                "landform": "loess",
            },
        ],
    },
    {
        "id": "farside",
        "name": "Farside",
        "source": "biomes/farside/PLAN.md",
        "default_station": "farport",
        "region_note": "Storm-lashed NW Ocean coast & pelagic-invaded littoral highlands (0 to +1,725 m, 1.58 -> 1.00 atm, 3,500 mm/yr): 20-40 m lime-stiffened terrestrial `landkelp` forests (`60%` trimline height below +100 m tsunami warning stelae), <+65 m V-chevron megatsunami scour benches, emergent terrestrial `spraycoral` limestone reefs, steady-state `front` dead-kauri snag belt draped in crimson `wineweed`, Yith's fog-belt `fogsponge` wet forest (`0` `landkelp`!), `kelpgoat`s + 6 air-breathing pelagic-to-land fauna, and Mã-wè Eternian kelp/lime works & Farport *ma-gè* overseas factory (`0` glow, `0` hexapods!).",
        "sky_preset": {"turbidity": 2.85, "mie": 0.011, "hour": 14.2, "fog_density": 0.00024, "grass_tint": [0.28, 0.46, 0.22]},
        "stations": [
            {
                "id": "farport",
                "name": "Farport Kelp Coast & Drowned Ling-Ma Harbour — 40 m Land Kelp, <+65 m Scour Chevrons, Spray-Coral Steps & +100 m Stelae",
                "synthetic": "fs_farport",
                "summary": "Drowned `Ling-Ma` estuary harbour (`0` breakers) & NW Ocean surf coast (0..+212 m, 1.56 atm): <+65 m salt-bleached megatsunami scour bench with +38 m boulder chevrons, +9 m perched saline plunge lagoon, 2.6 m-stepped `spraycoral` lime risers, +100 m tsunami warning stelae, downwind-streaming 20-40 m `landkelp` forest, smoking kelp/lime kilns, and Farport *ma-gè* factory quays.",
                "stand_mode": "climax",
                "tree_guild": "broadleaf",
                "grass_density": 0.20,
                "understory_density": 0.44,
                "landform": "karst",
            },
            {
                "id": "front",
                "name": "Steady-State Kelp Invasion Front (+1,450 m) — Silvered Drowned-Kauri Dead Belt, Wineweed Snags, Burned Strips & Goat Line",
                "synthetic": "fs_front",
                "summary": "Inland +1,450 m (1.15 atm, Cfa/Cfb) invasion front where western `landkelp` stands meet the central dead belt — silvered 24-46 m salt-killed kauri/meranti snags draped in crimson `wineweed`, burned ash strips, and `kelpgoat`-browsed turf — holding back Farside's kelp advance from the living eastern `nwlowlands` wet rainforest.",
                "stand_mode": "open",
                "tree_guild": "broadleaf",
                "grass_density": 0.34,
                "understory_density": 0.46,
                "landform": "laterite",
            },
            {
                "id": "strand",
                "name": "Low-Tide Spray-Coral Strand — Emergent Terrestrial Coral Reefs, Sea-Palm Point, Combed Eelgrass Dunes & Kelp Kilns",
                "synthetic": "fs_strand",
                "summary": "Full-spray NW Ocean beach (0..+24 m, 1.58 atm, Af): emergent white, pink & lilac terrestrial `spraycoral` reefs growing out of dry sand above waterline, `seapalm` basalt surf-rock point, 3-14 m transverse dunes combed downwind in `eelgrass`, drift-sown `coconut` & `farsidepandan`, wrack heaps, and smouldering kelp-ash kilns.",
                "stand_mode": "sparse_margin",
                "tree_guild": "broadleaf",
                "grass_density": 0.24,
                "understory_density": 0.38,
                "landform": "evaporite",
            },
            {
                "id": "cloud",
                "name": "Yith Orographic Fog-Belt Ridge (+1,695 m) — Fog-Sponge Bark Collars, Wineweed Crown Outriders & Walled Terraces",
                "synthetic": "fs_cloud",
                "summary": "Yith's high ridge (+1,695 m, 1.00 atm, Cfb, 2,900 mm/yr) wrapped in perpetual orographic fog (`0` `landkelp`!): living `nwlowlands` kauri, meranti & cloud tree-fern rainforest whose trunks wear ochre/orange `fogsponge` collars and crimson `wineweed` crown outriders beside Yith's walled wrack-fertilized terraces & goat fold.",
                "stand_mode": "climax",
                "tree_guild": "broadleaf",
                "grass_density": 0.32,
                "understory_density": 0.52,
                "landform": "granite",
            },
        ],
    },
    {
        "id": "crook",
        "name": "The Crook",
        "source": "biomes/crook/PLAN.md",
        "default_station": "shore",
        "region_note": "Western sea-to-hush mountain hook (0 to +4,390 m, 1.60 -> 0.88 atm, Krator's #1 Nephrite Jade Province): <+65 m tsunami-scoured hexagonal basalt benches encrusted with mist-puffing `basaltchimney` lithistid sponges, sharp +65 m trimline into `canopycup`-hung Sitka spruce & *benihi* red-cypress rainforest + Hueru-Kuran *nuraghi* & tsunami-drawdown float-well, Vardzieti V-gorge with 16 monotone-descending terracotta/celadon `rimstone` pools, metallic-bark `rustcedar`, porcelain-margin `skarnfern`, `chamberbamboo` Helmholtz brakes & Dzagh-Vardzi *koshki* needle-towers, and +15 degC thermogenic `hearthring` snow-melt wells climbing into Hush-Kin's Silent Vales (*Great Hush*) (`0` glow!).",
        "sky_preset": {"turbidity": 2.45, "mie": 0.0085, "hour": 14.3, "fog_density": 0.00020, "grass_tint": [0.30, 0.48, 0.26]},
        "stations": [
            {
                "id": "shore",
                "name": "Crookshore (+65 m Megatsunami Trimline) — Lithistid Sponge Basalt Benches, Caldera Lagoon & Hueru-Kuran Drawdown Stepwell",
                "synthetic": "ck_shore",
                "summary": "1.60 atm WNW coast (0..+128 m): <+65 m wave-planed hexagonal `arch-rift-basalt` benches encrusted with mist-puffing `basaltchimney` & `spraycushion` sponges (`0` trees <+65 m!), drowned Cascade-Caldera lagoon, sharp +65 m trimline into 50 m spruce/red-cypress rainforest hung with celadon/amber `canopycup` sponges & +65..+116 m `coconut`s, and +84 m Hueru-Kuran *nuraghe* & nephrite tsunami-drawdown float-well.",
                "stand_mode": "climax",
                "tree_guild": "conifer",
                "grass_density": 0.22,
                "understory_density": 0.46,
                "landform": "basalt",
            },
            {
                "id": "wash",
                "name": "Crookwash / Vardzieti Nephrite-Skarn Gorge (+1,480 m) — 16 Stepped Rimstone Pools, Metallic Rust-Cedars & Dzagh-Vardzi Koshki",
                "synthetic": "ck_wash",
                "summary": "Incised +1,480 m (1.20 atm) gneiss-and-nephrite-skarn V-gorge: Khopri-Tskhali whitewater torrent, 16 strictly monotone-descending terracotta/celadon/ochre `rimstonemoss` pools with giant `skarnsalamander`s, shaded metallic-bark `rustcedar` & milk-jade porcelain-margin `skarnfern` vs sunny rain-shadow aspect split, 145-290 Hz `chamberbamboo` brakes, and Dzagh-Vardzi *vovnashki* towers & chasm duel-bridge.",
                "stand_mode": "open",
                "tree_guild": "conifer",
                "grass_density": 0.28,
                "understory_density": 0.48,
                "landform": "marble",
            },
            {
                "id": "head",
                "name": "Crookhead & Silent Vales Threshold (+3,830 -> +4,320 m) — 48 Thermogenic Hearth-Ring Snow Wells & Great Hush Seed-Chimneys",
                "synthetic": "ck_head",
                "summary": "Western subalpine `furlarch` moraine tarn (+3,832 m) climbing across snow-blanketed `malachitecushion` tundra pierced by 48 +15 degC thermogenic `hearthring` rosettes melting crisp circular wells ringed by teal `cryosnow` algae, crossing `x = +95 m` into Silent Vales (*The Great Hush*) where Hush-Kin milky-quartz heliograph spires & nephrite belfries stand amid silent-swaying bone-white `seedchimney` stalks.",
                "stand_mode": "sparse_margin",
                "tree_guild": "conifer",
                "grass_density": 0.16,
                "understory_density": 0.34,
                "landform": "granite",
            },
        ],
    },
    {
        "id": "veiledmountains",
        "name": "Veiled Mountains",
        "source": "biomes/veiledmountains/PLAN.md",
        "default_station": "hall",
        "region_note": "Perpetually mist-veiled 0.75 g cool montane rainforest & subalpine megabreccia fastness (+2,380 to +3,790 m, 1.21 -> 0.79 atm, 3,420 mm/yr): Hoh-scale fallen nurse-log colonnades, 60 m stilt-rooted `veilcedar` & `sitkaspruce`, 14 m paleobotanical `veilfern` giants, 5 m bronze `sporespike` mire columns, aerial `crimsonchalice` water-tanks, nocturnal celadon-glimmering `veilcomb` mist-gills, the colossal 95 m tilted Ancient Weeping Oculus of `Kanopi`, boulder-burying `pillowmoss` labyrinths, and unconquered Timpar-Kuran formline plank-halls & *chasi-noow* ridge forts.",
        "sky_preset": {"turbidity": 3.10, "mie": 0.014, "hour": 13.8, "fog_density": 0.00034, "grass_tint": [0.22, 0.44, 0.24]},
        "stations": [
            {
                "id": "hall",
                "name": "Nurse-Log Cathedral Valley (+2,380 m) — 60 m Stilt-Rooted Veil-Cedars, 14 m Giant Veil-Ferns, Mire Spore-Spikes & Timpar Hall",
                "synthetic": "vm_hall",
                "summary": "Hoh-scale glaciated U-valley (+2,380 m, 1.21 atm, 3,420 mm/yr): clear salmon cobble stream & boggy mire backwater, 5 fallen-giant nurse-log colonnades bearing stilt-rooted `veilcedar` & `sitkaspruce`, moss-bolstered `clubmaple` arches with branch-tip `clubdrape` curtains, 8-14 m `veilfern` groves, 2.5-5 m bronze `sporespike` columns, and Timpar-Kuran formline chieftain hall & salmon smokehouse.",
                "stand_mode": "climax",
                "tree_guild": "conifer",
                "grass_density": 0.34,
                "understory_density": 0.58,
                "landform": "breccia",
            },
            {
                "id": "gorge",
                "name": "Sol-Cleft Mossy Slot Chasm (+2,560 m) — Two-Tier Jade Cataract, Wedged Chasm Nurse-Logs, Veil-Combs & Chasi-Noow Fort",
                "synthetic": "vm_gorge",
                "summary": "Two-tier mossy `megabreccia` slot-canyon (+2,560 m, 1.18 atm) plunging into an emerald-jade plunge pool: two giant wedged `KSPAN` chasm nurse-logs & split-cedar Timpar-Kuran footbridge, sunken dark-red peat root trail, cloud-belt boles packed with `crimsonchalice`, `tankstrap` & nocturnal celadon-glimmering `veilcomb` brackets, and *chasi-noow* fort spur.",
                "stand_mode": "climax",
                "tree_guild": "conifer",
                "grass_density": 0.26,
                "understory_density": 0.54,
                "landform": "breccia",
            },
            {
                "id": "kanopi",
                "name": "The Weeping Oculus of Kanopi (+2,650 m) — 95 m Tilted Ancient Intake Ring, 65 m Cataract, Stator-Rib Tarn & Clan Sanctuary",
                "synthetic": "vm_kanopi",
                "summary": "Sacred neutral Utari-Kuran amphitheatre cove (+2,650 m, 1.17 atm): colossal 95 m-diameter tilted circular Ancient arcology intake-oculus & verdigris-bronze/concrete stator ribs emerging from the forested `megabreccia` headwall, disgorging a roaring 65 m waterfall into a lily-and-moss tarn strewn with sunken stator ribs beside the neutral Kanopi shrine.",
                "stand_mode": "climax",
                "tree_guild": "conifer",
                "grass_density": 0.30,
                "understory_density": 0.54,
                "landform": "breccia",
            },
            {
                "id": "veilpass",
                "name": "Veilpass & White Col (+3,520 -> +3,710 m) — Slide-Alder Avalanche Chutes, 65 m Megabreccia Spires & Frost-Scree Hypoxia Col",
                "synthetic": "vm_veilpass",
                "summary": "Glaciated parabolic U-trough (+3,520 m, 1.05 -> 0.79 atm) climbing east to the treeless White Col frost scree: braided boulder meltwater torrent, four vivid lime-green `slidealder` avalanche-chute aprons dividing dark `furlarch` & `sitkaspruce` wedges, four 52-74 m `megabreccia` crag spires, `stonepine_krumm` mats (`>= +3,400 m`), and Timpar-Kuran ambush crib & *inau* posts.",
                "stand_mode": "open",
                "tree_guild": "conifer",
                "grass_density": 0.20,
                "understory_density": 0.38,
                "landform": "breccia",
            },
            {
                "id": "southvale",
                "name": "Southvale Pillow-Moss Labyrinth (+2,865 m) — Boulder-Burying Bryophyte Waves, Serpentine Cloud-Oaks & Sunken Red-Peat Trail",
                "synthetic": "vm_southvale",
                "summary": "Perpetual-fog moraine boulder hollow (+2,865 m, 1.14 atm, Dfb) near the Silent Vales border: 1.0-2.4 m hemispherical `pillowmoss` waves burying glacial talus beneath writhing moss-velvet `cloudoak` vaults, cleft by a winding sunken dark-red peat raider trail, quiet mossy bog tarn, and Hush-border watch lodge.",
                "stand_mode": "climax",
                "tree_guild": "broadleaf",
                "grass_density": 0.24,
                "understory_density": 0.56,
                "landform": "peat",
            },
        ],
    },
    {
        "id": "leucoxene",
        "name": "Leucoxene",
        "source": "biomes/leucoxene",
        "default_station": "upper-lee",
        "region_note": "High-altitude UVA-photocatalytic anatase (TiO2) band (+4,480 to +5,950 m, 0.91 to 0.76 atm, ET/Dsc, strictly zero bioluminescence & zero iridescence) across the dry lee flanks of the Throne and the titanium-rich shield of the Godthrone above Godstep: native fungoid dishes, wall-bracket shelves, and centuries-old 2-4 m level tables armored in chalk-white nanocrystalline anatase rinds that fix N2 -> NH3 under morning UVA + melted hoar-frost (LEUCO.wet), shedding cytotoxic bare black H2O2 peroxide collars above fall-line green partner tails ending in strategic saltpeter hollows, browsed by goat-sized 6-limbed salt-licker hexapods.",
        "sky_preset": {"turbidity": 1.85, "mie": 0.0048, "hour": 9.2, "fog_density": 0.00009, "grass_tint": [0.24, 0.50, 0.34]},
        "stations": [
            {
                "id": "upper-lee",
                "name": "The Upper Lee (+5,630 m) — 5-Age Throne Basalt Flows, Level Anatase Dishes, H2O2 Collars & Fall-Line Tails",
                "synthetic": "lx_upper_lee",
                "summary": "North-east upper lee of the Throne (+5,630 m, 0.79 atm, 141 mm, ET, ~15 deg slope, px 862.6,825.2): five side-by-side basalt flow lobes spanning <30 yr bare glassy black pahoehoe/aa (strictly zero life), 85 yr white crack-paper pioneers, 220 yr young level anatase dishes, 850 yr multi-tier flow-front shelves & joining green partner tails, and 4,500 yr 2-4 m tables with saltpeter hollows and grazing 6-limbed salt-licker hexapods.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.04,
                "understory_density": 0.06,
                "landform": "basalt",
                "outcrop_density": 0.16,
            },
            {
                "id": "heartland",
                "name": "Titanium Heartland (+5,180 m) — High-Ti Godthrone Basalt, 4 m Anatase Tables, Red Iron-Eaters & Saltpeter Scrape",
                "synthetic": "lx_heartland",
                "summary": "High-titanium basalt shield of the Godthrone above Godstep (+5,180 m, 0.84 atm, ET/Dsc): leucoxene-speckled weathered tibasalt benches & rille walls where rust-red iron-eater crusts meet dense chalk-white anatase dish & 4 m table fields, bare black H2O2 peroxide collars, lush fall-line partner meadow strips, white saltpeter accumulation hollows, and a gatherers' titanium-white pigment & saltpeter scrape camp.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.06,
                "understory_density": 0.08,
                "landform": "basalt",
                "outcrop_density": 0.18,
            },
            {
                "id": "cloud-edge",
                "name": "Cloud-Belt Edge (+4,480 m) — Lower Photocatalytic Limit Where Glassfern & Kipuka Ash-Pines Shade Out White Dishes",
                "synthetic": "lx_cloud_edge",
                "summary": "Lower photocatalytic ecotone (+4,440 to +4,580 m, 0.91 atm, ~300 mm) at the top of the volcanic cloud belt: sun-drenched bare basalt above +4,500 m holds level white anatase dishes & shelves, while downslope cloud-fed kipuka groves of glassfern, lehua, and ash-pine cast canopy shade that shuts off UVA photocatalysis and replaces the white dishes.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.18,
                "understory_density": 0.20,
                "landform": "basalt",
                "outcrop_density": 0.16,
            },
        ],
    },
    {
        "id": "deeps",
        "name": "Deeps",
        "source": "biomes/deeps",
        "default_station": "ys_shelf",
        "region_note": "Planetary 3D underwater & bathymetric biome spanning all 7 Scale-Model-5.1 hydro-provinces and all 6 depth zones (0 m to 2,448 m / 184.3 atm at 0.75 g): the two-storey meromictic Ring Sea (drowned Ys shelf, Hykkousoi nacre sanctuary on the pink-milky H2S Still at 180 m, storm Black-Tide upwelling, Hook Basin's anoxic preserved Cataclysm carrier/submarine fleet at 800 m, and 275 degC Biosphere I black smokers), the oxygenated tidal Western Outer Ocean (60 m giant proto-landkelp & glass-sponge walls, pH 11.5 Lost-City brucite towers in the Drownlands trench, and 1,080 m Tsunami Trench leviathan whale-falls with sighted bathypelagic bioluminescence), Continental Great Lakes & Alpine Fjords (Dorado drowned arcology megablocks & Lake of Shim / Glasklar-Sjo clockwork fjords), Silkhead's 960 m Soda Sea & 420 m underwater brine-lake shoreline, the 2,448 m ultra-clear Rift-Rim Baikal fault-mirror abyss & 1,153 m Cthonos limnic gas trench, Spider Lake's breathable underwater silk air-bell towns, Galvanic copper-dendrite maars, Xanadu's subterranean Sunless Sea, 495 nm phreatic karst & 55 degC flooded Naica selenite halls, and +6,116 m subglacial blue-ice brinicle cathedrals.",
        "sky_preset": {"turbidity": 2.35, "mie": 0.0085, "hour": 13.4, "fog_density": 0.00018, "grass_tint": [0.14, 0.44, 0.42]},
        "stations": [
            {
                "id": "ys_shelf",
                "name": "01 · Ring Sea (Zone I-II, 0-80 m) — Drowned Lower Ys Streets, Pearl Beds & Karst Cenote Shelf",
                "synthetic": "dp_ys_shelf",
                "summary": "Upper oxygenated hyperoxic storey of the Ring Sea (-1,500 m datum, 1.93 atm air -> 7.9 atm at 80 m, +34 degC, px 789,738): sunlit Snell's-window caustics dancing across Ys's drowned Hykkousoi marble colonnades, amphora middens, giant-oyster aquaculture pens, drowned fenglin karst arches, manta rays, ring dolphins, and water-breathing gill-divers.",
                "stand_mode": "submerged_photic",
                "tree_guild": "kelp_nacre",
                "grass_density": 0.0,
                "understory_density": 0.35,
                "landform": "karst",
            },
            {
                "id": "still_edge",
                "name": "02 · Ring Sea (Zone III, 140-230 m) — Hykkousoi Nacre Sanctuary on the Lip of The Still",
                "synthetic": "dp_still_edge",
                "summary": "Sacred deepest floor of Hykkousoi civilization (180 m depth, 15.4 atm, px 785,755): grown nacreous cantilevers and the drowned Temple of Amphitriton perched on a limestone drop-off directly over the billowing pink-milky purple-sulphur bacterial cloud deck of The Still, where breath-holding ring whales plunge through the toxic H2S veil to hunt boat-sized split-jaw veilriders.",
                "stand_mode": "chemocline_twilight",
                "tree_guild": "nacre_redox",
                "grass_density": 0.0,
                "understory_density": 0.28,
                "landform": "karst",
            },
            {
                "id": "black_tide",
                "name": "03 · Ring Sea (Zone I-III, 5-160 m) — Cyclone Seiche Black-Tide H2S Upwelling Reef",
                "synthetic": "dp_black_tide",
                "summary": "Storm-tilted internal seiche sloshing the Ring Sea's milky H2S chemocline up into a 15-50 m coral-and-makatea channel (px 812,742): half-bleached coral pinnacles washed by rolling pink-white sulphur clouds, fleeing pelagic schools, daytime veilrider ambush packs, and salvage bell scows riding out the black tide.",
                "stand_mode": "upwelling_shoal",
                "tree_guild": "coral_redox",
                "grass_density": 0.0,
                "understory_density": 0.30,
                "landform": "karst",
            },
            {
                "id": "hook_fleet",
                "name": "04 · Ring Sea (Zone IV, 700-888 m) — Hook Basin Anoxic Preserved Cataclysm Naval Task-Force",
                "synthetic": "dp_hook_fleet",
                "summary": "Pitch-black, warm (+30 degC), oxygen-free and borer-free H2S abyssal mud floor of the Ring Sea (54-68.4 atm, px 977,793): an uncorroded Ancient Carrier Strike Group (328 m slCarrier drone carrier, 150 m slSub teardrop submarine, and container freighters) draped in Biosphere I blackweed and hullgardens, patrolled by blind 6-limbed mudwalkers with strictly zero bioluminescence.",
                "stand_mode": "euxinic_abyss",
                "tree_guild": "biosphere1_sulphur",
                "grass_density": 0.0,
                "understory_density": 0.26,
                "landform": "basalt",
            },
            {
                "id": "ring_smokers",
                "name": "05 · Ring Sea (Zone V, 620-917 m) — 275 C Acidic Sulphide Black-Smoker Chimney Forest",
                "synthetic": "dp_ring_smokers",
                "summary": "Submarine volcanic rift floor off the Throne & Iziz Deep (48-70.6 atm, px 925,845): 20-42 m (0.75 g) chalcopyrite-anhydrite chimneys jetting superheated 275 degC black sulphide plumes across an all-native Biosphere I sulphur forest of tiered smokerreef cup-candelabras, veilmat bacterial carpets, bismuth-brimstone crusts, and cyclic scald hazards (strictly zero biological glow).",
                "stand_mode": "hydrothermal_vent",
                "tree_guild": "biosphere1_sulphur",
                "grass_density": 0.0,
                "understory_density": 0.34,
                "landform": "basalt",
            },
            {
                "id": "farside_kelp",
                "name": "06 · Outer Ocean (Zone I-II, 0-95 m) — Farside Giant Kelp Cathedral & Glass-Sponge Bioherm Wall",
                "synthetic": "dp_farside_kelp",
                "summary": "Open tidal Western Ocean shelf off Farside & Matron's Coast (WL 0 m, 1.60-8.7 atm, 2.3 m/s tidal surge, px 268,575): 45-65 m (0.75 g) ancestral Biosphere III marine giant-kelp forests lit by volumetric sun god-rays, stepping off at -55 m onto a vertical siliceous glass-sponge, golden-byssus, and harpoon-conesnail bioherm wall beneath Hueru-Kuran whaling catamarans.",
                "stand_mode": "kelp_cathedral",
                "tree_guild": "biosphere3_kelp",
                "grass_density": 0.0,
                "understory_density": 0.44,
                "landform": "basalt",
            },
            {
                "id": "arch_lostcity",
                "name": "07 · Outer Ocean (Zone III-IV, 85-340 m) — Drownlands Trench & pH 11.5 Lost-City Brucite Towers",
                "synthetic": "dp_arch_lostcity",
                "summary": "Magma-starved ultramafic graben trench in the Drownlands / Arch (8.0-27.0 atm, px 152,488): 50-75 m chalk-white alkaline pH 11.5 serpentinite-brucite carbonate towers venting warm H2/CH4 fluids (geochemical foil to the Ring Sea's acidic black smokers), hung with Fleetborn Ark-Ward tsunami mooring chains and 260 Hz nephrite hydrophone jars.",
                "stand_mode": "alkaline_vent_trench",
                "tree_guild": "lostcity_brucite",
                "grass_density": 0.0,
                "understory_density": 0.30,
                "landform": "serpentinite",
            },
            {
                "id": "tsunami_hadal",
                "name": "08 · Outer Ocean (Zone V, 750-1,080 m) — Oxygenated Tsunami Trench & Leviathan Whale-Fall",
                "synthetic": "dp_tsunami_hadal",
                "summary": "Deepest point of the Western Outer Ocean (+4.5 degC cold oxygenated thermohaline trench, 58-82.4 atm, px 205,561): megatsunami serpentinite-and-nephrite turbidite boulder fans framing a 30 m Leviathan whale-fall skeleton grazed by Biosphere III armoured osteochitons and sighted bioluminescent counter-illuminating vampire octopods.",
                "stand_mode": "hadal_whalefall",
                "tree_guild": "biosphere3_hadal",
                "grass_density": 0.0,
                "understory_density": 0.22,
                "landform": "serpentinite",
            },
            {
                "id": "dorado_sunken",
                "name": "09 · Great Lakes (Zone I-IV, 0-484 m) — Dorado Drowned Metropolis & Breached Reactor Crater",
                "synthetic": "dp_dorado_sunken",
                "summary": "Ancient's Valley & Carcosa jade-marl inland sea (18,860 km2, WL +17.4 m, 1.6-37.8 atm, px 483,964): vertical urban dive down Dorado's wave-awash skyscraper roofs (-4 m), intact glass transit skybridges (-42 m), silt-draped civic plazas patrolled by giant catfish and lake sturgeons (-95 m), and the breached -484 m arcology reactor crater probed by cybernetic Yusar salvage bells.",
                "stand_mode": "drowned_metropolis",
                "tree_guild": "freshwater_biofilm",
                "grass_density": 0.0,
                "understory_density": 0.26,
                "landform": "ruin",
            },
            {
                "id": "shim_fjord_deep",
                "name": "10 · Great Lakes & Fjords (Zone II-IV, 40-771 m) — Lake of Shim & Clockwork Alpine Fjord Wall",
                "synthetic": "dp_shim_fjord_deep",
                "summary": "Krator's largest freshwater sea (Lake of Shim, 39,720 km2, 771 m / 59.3 atm, px 643,1125) paired with Iron Republic glaciated alpine fjords (Glasklar-Sjo, 689 m, +4.2 degC deep): stepped granite U-trough cliffs, drowned pre-Cataclysm hydro-lock intake towers & riveted penstocks, Scablands megaflood boulder erratics, clockwork paktong diving bells, lake plesiosaurs, and 2.3 m eurypterids.",
                "stand_mode": "freshwater_fjord",
                "tree_guild": "sponge_charophyte",
                "grass_density": 0.0,
                "understory_density": 0.25,
                "landform": "granite",
            },
            {
                "id": "silkhead_brine",
                "name": "11 · Relic Dam & Soda Seas (Zone II-V, 30-960 m) — Drowned Megadam & 420 m Abyssal Brine Shoreline",
                "synthetic": "dp_silkhead_brine",
                "summary": "Endorheic evaporative Soda Sea of the breached East Megadam (15,028 km2, WL -59.8 m, pH 10.1, 960 m / 73.5 atm, px 915,444): trona- and halite-crystal-encrusted pre-Cataclysm megadam intake towers and sunken industrial barges descending onto a mirror-rippling 420 m underwater hypersaline brine-lake shoreline (1.28 g/cm3 pickled brine pool).",
                "stand_mode": "halocline_brine_sea",
                "tree_guild": "evaporite_stromatolite",
                "grass_density": 0.0,
                "understory_density": 0.24,
                "landform": "evaporite",
            },
            {
                "id": "baikal_glass_abyss",
                "name": "12 · Rift-Rim Graben (Zone I-VI, 0-2,448 m) — Ultra-Clear Fault-Mirror Abyss & 184 atm Bathysphere",
                "synthetic": "dp_baikal_glass_abyss",
                "summary": "Deepest water column on Krator (North Rift-Rim Great Fault-Trough Lake, 1,120 km2, WL +3,272 m, 2,448.0 m deep / 184.3 atm, 65 m Secchi clarity, px 534,1390): oxygenated cold sapphire graben plunging down a corrugated 58-deg KSTRATA.rift fault mirror past drowned glass-forest trunks, siliceous sponge trees, and 184 atm floor thermal seeps explored by Dalab's tethered rock-crystal bathysphere.",
                "stand_mode": "ultra_abyssal_graben",
                "tree_guild": "sponge_glasstree",
                "grass_density": 0.0,
                "understory_density": 0.28,
                "landform": "fault_mirror",
            },
            {
                "id": "cthonos_limnic",
                "name": "13 · Rift Trough (Zone III-V, 180-1,153 m) — Cthonos Hyperbaric Gas-Charged Limnic Trench",
                "synthetic": "dp_cthonos_limnic",
                "summary": "Lake-Kivu-class CO2/CH4-supersaturated meromictic graben sea on the -1,443 m (1.92 atm) Rift floor beneath ruined Cthonos (5,888 km2, 1,153.1 m / 88.2 atm, px 508,1516): geothermally heated clathrate pockmarks erupting in buoyancy-killing limnic bubble curtains, dark violet-teal gas-seep feather fans, and giant split-jaw gapemaw predators.",
                "stand_mode": "limnic_gas_trench",
                "tree_guild": "rift_clathrate",
                "grass_density": 0.0,
                "understory_density": 0.26,
                "landform": "basalt",
            },
            {
                "id": "spider_airbells",
                "name": "14 · Hydrothermal Crater (Zone I-II, 0-63 m) — Spider Lake Breathable Silk Air-Bell Towns",
                "synthetic": "dp_spider_airbells",
                "summary": "Warm (+28-38 degC) polymictic hydrothermal crater floor of Spider Lake (6,240 km2, WL +1,460 m, 63.2 m / 6.1 atm, px 1328,228): steaming alkaline travertine vents, drifting midge-larva marine snow, Hum weighted silk-harvest baskets, and 1.2-4.5 m silvery breathable underwater spider-silk air-bell domes anchored by radial cables across basalt pillars.",
                "stand_mode": "airbell_crater",
                "tree_guild": "travertine_macrophyte",
                "grass_density": 0.0,
                "understory_density": 0.36,
                "landform": "travertine",
            },
            {
                "id": "sunless_alph",
                "name": "15 · Xanadu & Sunless Sea (Zone II-IV, 20-924 m) — Submerged Alph Cataract & Marble Pleasure-Vaults",
                "synthetic": "dp_sunless_alph",
                "summary": "Subterranean cavern sea linking Erewhon's 924 m jade caldera lake (WL -520 m, 70.9 atm, px 862,1502) via the Sacred River Alph to Qiblai's Lower Lake: enclosed dark-marble cavern vaults, drowned fluted Xanadui pleasure-dome colonnades, roaring underwater cataract plunge-jets, blind white cave-olms, and alabastercraws.",
                "stand_mode": "subterranean_sea",
                "tree_guild": "cavern_fungoid",
                "grass_density": 0.0,
                "understory_density": 0.20,
                "landform": "marble",
            },
            {
                "id": "phreatic_karst",
                "name": "16 · Flooded Karst & Naica Sump (Zone I-III, 15-160 m) — 495 nm Cenote Road & 55 C Selenite Hall",
                "synthetic": "dp_phreatic_karst",
                "summary": "Roofed phreatic conduit uniting Krator's flooded karst highways (Ys/K-Guilin & Springhollows 495 nm sapphire limestone resurgences, px 745,728, with Hykkousoi carved KScript way-steles and drowned Trigon arcology cellar grates) with the Hearth Hold's active 55 degC flooded Naica chamber of growing 14 m (0.75 g) translucent selenite megacrystal beams.",
                "stand_mode": "phreatic_crystal_sump",
                "tree_guild": "karst_chemolitho",
                "grass_density": 0.0,
                "understory_density": 0.18,
                "landform": "selenite",
            },
            {
                "id": "galvanic_maar",
                "name": "17 · Chemical Maars (Zone I-II, 0-90 m) — Ferric Electrolyte Copper-Dendrite Sump & CO2 Patera",
                "synthetic": "dp_galvanic_maar",
                "summary": "Volcanic battery maar uniting The Leaner's Patera (90 m deep CO2 maar, px 1601.5,1388.6) with Galvanic pH 2.1 ferric-sulphate electrolyte sumps: blue-absorbing amber-crimson Beer-Lambert optics, 3-8 m subaqueous electro-precipitated native-copper & magnetite cathode dendrite trees, acid-pool eels, and floor-pooling CO2 vents.",
                "stand_mode": "electrolyte_maar",
                "tree_guild": "galvanic_dendrite",
                "grass_density": 0.0,
                "understory_density": 0.24,
                "landform": "gossan",
            },
            {
                "id": "outlands_subglacial",
                "name": "18 · High Cryosphere (Zone I-IV, 15-379 m) — +6,116 m Subglacial Blue-Ice Cathedral & Brinicles",
                "synthetic": "dp_outlands_subglacial",
                "summary": "Europa-like ice-roofed alpine sea in South Outlands (3,600 km2, WL +6,115.8 m, 0.74 atm surface -> 29.1 atm floor, px 1754,687): roofed under a 35 m translucent sapphire glacier ceiling with inverted pressure-ridge keels, descending frost brinicles ('icicles of death') freezing the seabed around a warm 379 m subglacial volcanic oasis of colonial Outlands fungoid mats.",
                "stand_mode": "subglacial_ocean",
                "tree_guild": "cryo_colonial",
                "grass_density": 0.0,
                "understory_density": 0.26,
                "landform": "glacier",
            },
        ],
    },
    {
        "id": "ancientsvalley",
        "name": "Ancient's Valley",
        "source": "biomes/ancientsvalley",
        "default_station": "overlook",
        "region_note": "Cataclysm-scarred megalopolis & eigenweapon-wounded basin overlay across the NW/SW Lowlands (-26 to +415 m, 1.54 to 1.61 atm, Af/Cfa/Csa): ~800-1,056 ruined Metropolis towers across 16 architectural families & 7 ruin states preserved via multi-tier T0 Hero / T1 KSHELL raymarched relief / T2 Impostor / T3 Horizon LOD, cyclopean Ancient Engines (Gyre, Strider, Hive, Star, Iris), elevated transit viaducts, industrial rail yards, Soleri farm-pod honeycombs & aqueducts, non-Euclidean & time-stasis anomalies (The Stilled Ground, Radiation Domes, Spatial Bend), 5-stage feral rooftop/rebar/stilled-ring flora, rigged Keeper automatons, Extraplanar entities, and Yusar/Carcosa/Henge salvage cordons.",
        "sky_preset": {"turbidity": 3.25, "mie": 0.0124, "hour": 14.8, "fog_density": 0.00022, "grass_tint": [0.24, 0.46, 0.24]},
        "stations": [
            {
                "id": "overlook",
                "name": "The Overlook (+84 m) — Ruined Megalopolis Skyline, Drowned Lake Inlet, Transit Viaducts, Gyre & Dead Lobe",
                "synthetic": "av_overlook",
                "summary": "East shelf ridge (+83.8 m, 1.58 atm, Af, px 457,907) overlooking city1 (Babel) & the drowned Valley Lake (+17.4 m): multi-tier T0/T1/T2 ruined skyscrapers on a 17-deg street grid, twin elevated transit viaducts, cargo rail & street vehicle wrecks, cyclopean Gyre & Strider Engines, vitrified Dead Lobe radiation scar, non-Euclidean House threshold, 5-stage feral rooftop banyans & rebar lianas, Keeper walkers, Extraplanars, and salvage cordons.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.22,
                "understory_density": 0.16,
                "landform": "karst",
                "outcrop_density": 0.08,
            },
            {
                "id": "stilled",
                "name": "The Stilled Ground (-26 m) — Concentric Time-Stasis Basin, Intact Held Core & Outward Rings of Decay",
                "synthetic": "av_stilled",
                "summary": "Dry vitrified time-weapon blast basin (-25.9 m, 1.61 atm, Csa, px 398,965, strictly zero lake water): concentric KANOM time-stasis field ramping from an untouched frozen Held Core (rate 1e-4, 100% intact towers, clean Ancient pavement, frozen mid-air birds & keepers, zero wind sway) outward through slow-time sapling/gutted rings to 45 m veteran feral hypertrees, fallen stumps, and melt-glass craters on the outer rim.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.12,
                "understory_density": 0.10,
                "landform": "basalt",
                "outcrop_density": 0.06,
            },
            {
                "id": "terraces",
                "name": "The Terraces (+330 m) — Soleri Farm Belt, 3-Arch Aqueduct, Overgrown Hex Pod Honeycombs & Far City Below",
                "synthetic": "av_terraces",
                "summary": "South-facing Soleri planned farm belt (+330.4 m, 1.54 atm, Cfa, px 455,899) 18 km north of city1: 25-module 3-arch contour aqueduct, watertower & pumphouse, four 19-pod hexagonal glass growing-dome honeycombs smothered under 3D faceted vine blankets, Civic Hub ring town, lattice power-pylon lines, 2.5 m contour-stepped escaped crop & orchard thickets, and rusted far-city skyscraper prisms across the hazy valley floor below.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.26,
                "understory_density": 0.20,
                "landform": "mesa",
                "outcrop_density": 0.08,
            },
            {
                "id": "yards",
                "name": "The Yards (+210 m) — Industrial Superblocks, 8-Siding Rail Bench, Roundhouse Turntable, Engines & Oily Smog",
                "synthetic": "av_yards",
                "summary": "Heavy industrial district (+209.8 m, 1.56 atm, Af, px 470,921, amber industrial smog & pH 2.5 oily acid rain): 495 m superblocks housing all 12 Ancient industrial hall classes plus the Hive, Star & Iris Engines, 8-siding graded freight rail yard with 12-stall roundhouse & 13 m turntable, tank farms, pipe racks, slag heaps, 5 sunken corrosive spill pools, industrial Keeper patrols, and Yusar salvage teams.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.10,
                "understory_density": 0.10,
                "landform": "breccia",
                "outcrop_density": 0.08,
            },
        ],
    },
    {
        "id": "doubledelta",
        "name": "Double Delta",
        "source": "biomes/doubledelta",
        "default_station": "bioherm",
        "region_note": "Flat, island-less 95.3% sedimentary <+25 m dual-lobe 5-river convergence (8,170 m3/s, 1.60 atm, Am 2,243-2,557 mm/yr, strictly zero bioluminescence & zero permanent buildings <+45 m): golden calcareous/siliceous Riwa-Wata silt plumes feeding hydro-elastic chimney/brain/glass-basket sponge bioherms, flexible sea-pens & golden Sea-Byssus pen-shells vs slate-blue Mere-Upe glauconite-clay tsunami backwash scours exposing ria-amber lags, black lignite ledges, glossy liquid bitumen tar-seeps & thixotropic mires, bounded on the east by Ria Sound's +38 m tsunami trimline, +41.3 m slipway bench & +65..+140 m safe carbonate-loess bluff, and on the west by The Arch's waxy green serpentinite / red nickel-laterite fault lip.",
        "sky_preset": {"turbidity": 2.95, "mie": 0.0118, "hour": 14.4, "fog_density": 0.00018, "grass_tint": [0.34, 0.49, 0.24]},
        "stations": [
            {
                "id": "bar",
                "name": "Outer Surf-Bar & Sea-Byssus Shell-Lag Mouth — Plume Front, Pen-Shell Beds & Coconut Spit",
                "synthetic": "dd_bar",
                "summary": "Exposed WNW ocean surf-bar & Riwa-Wata golden silt-plume inlet mouth (px 516,172; -6.5 to +4.8 m, 1.60 atm, Am, interactive calm/drawdown/surge Ghost-Tsunami bore): crescentic cobble-and-shell barrier bars anchored by 80 cm golden-keratin Sea-Byssus pen-shells & visor-oysters, emerald surf vs ochre river-silt mixing front hunted by shell-cracker plume rays, sheltered mesohaline sea-pen tidal lagoon, and a drift-sown coconut/pandan chenier spit (zero rock islands, zero permanent buildings).",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.10,
                "understory_density": 0.10,
                "landform": "evaporite",
                "outcrop_density": 0.04,
            },
            {
                "id": "bioherm",
                "name": "Outer-Mid Sponge-Bioherm & Sea-Pen Delta Flats — Braided Silt Channels, Tethered Peat Rafts & Ephemeral Racks",
                "synthetic": "dd_bioherm",
                "summary": "Signature <+12 m hydro-elastic alluvial delta plain (px 556,160; alias braid; 1.60 atm, Am 2,557 mm/yr, interactive calm/drawdown/surge Ghost-Tsunami bore): golden-ochre Riwa-Wata braided channels & shell levees flanking 1-5 m spicule-bound sponge bioherm hummocks crowned with mist-puffing fluted chimney-sponges, brain-sponges & glass-baskets, mudflat sea-pens & whip-pens that bend 85 deg flat in bores, slackwater ponds with uncoiling floating peat-mat bamboo-rice rafts, stilt amber-skimmers, and ephemeral bamboo sponge-drying racks & acoustic drawdown float-chimes (zero permanent buildings).",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.14,
                "understory_density": 0.12,
                "landform": "evaporite",
                "outcrop_density": 0.04,
            },
            {
                "id": "bitumen",
                "name": "Bitumen Tar-Seeps & Blue-Clay Ria-Amber Scour-Channels — Glauconite Gullies, Lignite Ledges & Quicksand Mires",
                "synthetic": "dd_bitumen",
                "summary": "Northern Mere-Upe / Helme-Koski backwash-incised peat & lignite marsh plain (px 572,130; alias scour; -3.5 to +7.5 m, 1.60 atm, Am): V-cut tsunami backwash scour-gullies exposing slate-blue glauconitic clay & black coal=228 lignite ledges, hydraulic eddy bars gleaming with non-glowing golden ria-amber nodules, raised-collar glossy liquid bitumen=118 asphalt seeps patrolled by 6-limbed tar-striders & rimmed by rust-orange tar-felt mats, thixotropic blue-clay quicksand mires, and portable bamboo amber-sluices (zero permanent buildings).",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.16,
                "understory_density": 0.12,
                "landform": "peat",
                "outcrop_density": 0.05,
            },
            {
                "id": "lip",
                "name": "Western Serpentinite Fault-Lip Contact Cove — Green/Red Arch Scarp vs Sedimentary Sponge Spit",
                "synthetic": "dd_lip",
                "summary": "Sharp geological & biological fault-line contact (px 512,160; 0 to +53 m, 1.60 atm, Am) across an NNE tidal channel: western uplifted waxy dark-green serpentinite & brick-red Ni=180 laterite scarp bearing electric-teal-sap pycnandra, verdigris scrub, nephrite-jade cobbles, >=+25 m araucaria & a +52.5 m tsunami-safe Shore-Kin byssus-court bench facing an island-less <+4.8 m eastern Double Delta silt spit of chimney-sponge bioherms, sea-pens & bellows-reeds.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.14,
                "understory_density": 0.12,
                "landform": "tor",
                "outcrop_density": 0.08,
            },
            {
                "id": "throat",
                "name": "Ria Sound Inner Bluff Gate & Delta Throat Overlook — +38 m Trimline, +41.3 m Slipway & Safe Carbonate Bluff",
                "synthetic": "dd_throat",
                "summary": "Eastern inner delta convergence against Ria Sound's loess-capped carbonate bluff (px 626,140; 0 to +118 m, 1.58 atm, Am): golden Riwa-Wata & Pakma channels undercutting a 0 m visor-oyster limestone tidal notch below sponge-and-reed delta flats, razor-sharp +38.0 m tsunami trimline (zero rigid trees below +38 m), +41.3 m dressed-stone slipway & Sea-Byssus workyard bench (zero permanent dwellings <+45 m), and +76..+114 m safe bluff plateau crowned with Ria West Water-Gate, Spiral Beacon, tea & citrus terraces, and a moored Palace Barge.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.22,
                "understory_density": 0.16,
                "landform": "mesa",
                "outcrop_density": 0.08,
            },
        ],
    },
    {
        "id": "matronscoast",
        "name": "Matron's Coast",
        "source": "biomes/matronscoast",
        "default_station": "skerry",
        "region_note": "62,964 km2 hyper-humid WNW oceanic rainforest & 16-island drowned skerry sound (*Kande-Sakhil* / Snail Coast, 0 to +2,350 m, 1.59 to 1.22 atm, 0.75 g, Af/Cfb 3,480-4,000 mm/yr, 100% terrestrial flora & fauna, zero bioluminescence, zero hexapods): 0.70-1.12 m (18-35 kg) giant pulmonate Matron Tower-Snails (98% dextral vs 2% sacred Lone-Born sinistral Queen-Shells) carving sunken opalescent Mucus Silver-Highways, pruning a razor-sharp 2.20 m radula browse-line cathedral, cementing alkaline Coquina Conch-Middens (pH 7.8-8.35, Yonni hydraulic sealime & harpoon cone-snail hollows), rasping back Farside's landkelp invasion to 0.35-1.05 m stubs, and excluding Shrouded Hills' cat-sized Shroud-Ants below +1,400 m via saponin-bitter pedal mucus.",
        "sky_preset": {"turbidity": 2.85, "mie": 0.0115, "hour": 14.1, "fog_density": 0.00022, "grass_tint": [0.24, 0.46, 0.26]},
        "stations": [
            {
                "id": "browsewood",
                "name": "The 2.20 m Browse-Line Snail Cathedral — Sunken Opalescent Mucus Silver-Highways, Nacre-Plums & Queen-Shells",
                "synthetic": "mc_browsewood",
                "summary": "Vaulted mainland Yonni rainforest basin (+210 m ASL, 1.56 atm, Af 3,920 mm/yr, interactive day vs sea-mist mode): razor-sharp 2.20 m radula-pruned understorey cathedral over three intersecting 0.24-0.34 m sunken opalescent Mucus Silver-Highways, cauliflorous nacre-plum trees dangling calcium-bribe cords at 1.35-1.88 m, opaline-spined glass-collar palms, slime-cup highway pitchers, a mucus-sealed emerald vernal pool, coquina conch-middens, 98% dextral + 2% sinistral Queen-Shell tower-snails, shell-cracker anvil storks, and a Yonni Twin-Queen trail plinth (zero Shroud-Ant galls).",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.18,
                "understory_density": 0.14,
                "landform": "karst",
                "outcrop_density": 0.06,
            },
            {
                "id": "cloudslope",
                "name": "Upper +2,150 m Cfb Cloud-Rainforest — 6-Tread Shell-Tufa Cataract, Granite Tors & Shag-Shell Mountain Snails",
                "synthetic": "mc_cloudslope",
                "summary": "High White-Pass cloud-rainforest gorge (+2,150 m ASL, 1.22 atm, Cfb 3,480 mm/yr): 6-tread shell-cemented travertine tufa cataract (+26.2 down to +4.6 m) plunging into a calm +2.85 m emerald tarn between two mossy granite tors, cloud-podocarps & tree-ferns with a tapered upper browse skirt, periostracum-furred Shag-Shell mountain snails, tufa-lilies, and the Yonni White-Pass Queen-Shell Way-Shrine.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.22,
                "understory_density": 0.16,
                "landform": "tor",
                "outcrop_density": 0.08,
            },
            {
                "id": "kelpfront",
                "name": "Southern Kelp-Grazing Front Toward Farside — Radula-Rasped Land-Kelp Stubs, Wrack Rampart & Watch Plinth",
                "synthetic": "mc_kelpfront",
                "summary": "Wave-sprayed southern frontier coast (px 298,476; 0 to +48 m, 1.58 atm, Af 3,850 mm/yr) facing Farside: giant Matron Tower-Snail herds & velvet keel-slugs grazing along a littoral coquina bench to rasp invading 28 m Farside land-kelp down to 0.35-1.05 m holdfast stubs alongside storm-wrack, wineweed & spray-coral, backed by a 2.20 m browse-pruned coastal bluff and the Yonni Southern Wrack-Watch plinth.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.18,
                "understory_density": 0.14,
                "landform": "karst",
                "outcrop_density": 0.06,
            },
            {
                "id": "skerry",
                "name": "Drowned Skerry Sound — Coquina Conch-Middens, Skerry Megachitons, Harpoon Hollows & Yonni Sealime Kiln",
                "synthetic": "mc_skerry",
                "summary": "Drowned granite-and-coquina skerry archipelago (px 312,392; -22 to +28 m, 1.59 atm, Af 4,000 mm/yr): West & East Matron Skerries separated by a 22 m jade sound, three biogenic pH 8.2 Coquina Conch-Midden banks studded with calcichole conch-orchids & hunted by venomous Terraconus harpoon cone-snails, wave-swept outer granite stacks grazed by 8-valve Skerry Megachitons, perched emerald shell pool, Sister-Cup sky-ponds, and the Yonni Spear-Queen Sealime Kiln plinth & canoe quay.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.18,
                "understory_density": 0.14,
                "landform": "karst",
                "outcrop_density": 0.08,
            },
        ],
    },
    {
        "id": "shroudhills",
        "name": "Shrouded Hills",
        "source": "biomes/shroudhills",
        "default_station": "cove",
        "region_note": "Temperate-subtropical NW cloud-rainforest & storm-washed granite tor highlands (*Shruda-Khiltae*, 0 to +2,200 m, 1.59 to 1.21 atm, 0.75 g -> 3.4x epiphyte load, Am/Cfa 1,710-3,561 mm/yr, strictly zero bioluminescence): Buttressed Shroud-Mahogany & weeping Amber-Kauri boughs bridged by 0.75 g catenary Root-Hammock suspended peat-turf spans & 90-320 L Paired Sister-Cup Cistern Sky-Ponds, guarded by cat-sized (28-44 cm) eusocial Shroud-Ants (*Khroma-Mira*) nesting in bole Drum-Galls (6 Hz mandible warning rattle, pacified along Yonni aromatic Smudge-Myrtle granite trails), rising above +1,050 m into treeless scarlet-and-saffron Lithophyte Cloak granite tors.",
        "sky_preset": {"turbidity": 2.90, "mie": 0.0122, "hour": 14.0, "fog_density": 0.00026, "grass_tint": [0.22, 0.45, 0.25]},
        "stations": [
            {
                "id": "canopy",
                "name": "Grafted Canopy Glen & Shroud-Ant Ravine — Root-Hammock Sky-Turf, Bole Drum-Galls, Coal Seams & Smudge Trail",
                "synthetic": "sh_canopy",
                "summary": "Two-storey +686 m cloud-forest ravine (px 531,252; 1.47 atm, 0.31 atm O2, Cfa, interactive peaceful/drum_rattle/phalanx Shroud-Ant state): ironstone-and-coal=219 boulder gorge overhung by parabolic 0.75 g Root-Hammock catenary bridges bearing 50 cm suspended peat sky-turf & marching 32 cm Shroud-Ant worker columns, saltpeter-crusted bole Drum-Galls guarded by 42 cm soldiers, elevated Sister-Cup sky-ponds, and a safe Yonni dressed-granite footpath flanked by aromatic Smudge-Myrtle & burning smudge-braziers (dose=0 on trail).",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.20,
                "understory_density": 0.16,
                "landform": "mesa",
                "outcrop_density": 0.08,
            },
            {
                "id": "cloaktor",
                "name": "Storm-Washed Cloak-Tor & Yonni Watch-Plinth — Scarlet/Saffron Lithophyte Cloaks, +204 m Gnamma Tarn & Cloud Sea",
                "synthetic": "sh_cloaktor",
                "summary": "Wind-scoured +1,284 m pale granite dome piercing a +156 m sea-mist cloud belt (px 505,302; 1.36 atm, Cfa 3,561 mm/yr): treeless summit tor (zero host trees & zero Shroud-Ant Drum-Galls where tor>0.45) draped in FBM-banded scarlet cloak-bromeliad, saffron-cloak, silver-cushion & dew-strand lithophyte tapestries, storm-fed +204.2 m granite gnamma tarn & cascade rill, crag-goats, and the round telescoping zero-podium Yonni YC1 Watch-Drum Plinth & signal smudge-brazier.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.14,
                "understory_density": 0.12,
                "landform": "tor",
                "outcrop_density": 0.10,
            },
            {
                "id": "cove",
                "name": "Cove of the Sister-Cups — Emerald Sound Facing Battered Isle, Littoral Palms, Sky-Ponds & Yonni Canoe Landing",
                "synthetic": "sh_cove",
                "summary": "Sheltered NW Am coastal cove (px 497,302; 0 to +145 m, 1.59 atm, 2,698 mm/yr) looking 16 km across the sound to Battered Isle's dark volcanic plug: black-shingle beach & cobble glen torrent framed by granite headlands, cove-only drift coconut, pandan & hibiscus strand below Shroud-Mahogany & weeping Amber-Kauri bluffs laden with Paired Sister-Cup Cistern Sky-Ponds, Battered-Sound seals & petrels, and a Yonni Spear-Queen fish-quay, canoe-shed & landing smudge-brazier.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.22,
                "understory_density": 0.16,
                "landform": "tor",
                "outcrop_density": 0.08,
            },
        ],
    },
    {
        "id": "springhollows",
        "name": "Springhollows",
        "source": "biomes/springhollows",
        "default_station": "spring",
        "region_note": "56,684 km2 cherty-dolomite & purple-red St. Francois rhyolite-porphyry karst plateau (*Sikwingi-Khaloyi*, +996 to +2,570 m, 1.41 to 1.16 atm, 0.75 g, Cfa 1,255-1,510 mm/yr): first-magnitude 26 m3/s cobalt-sapphire artesian mammoth-springs boiling from 24 m dolomite cave arches into bald-cypress & water-tupelo gallery hollows, supercritical Tlila-Wada red-porphyry whitewater shut-ins bypassed by High-Ria counterweight boat-lifts, 18 m collapsed sinkhole fenestre skylights opening into 0.75 g MVT 11-14 m sky-blue celestine megabeam & 23.5 m banded cave-onyx cathedrals, dusk-only 495 nm cyan-jade calcifying tufabryum cave brows & dark-zone fenestreglowmush (strictly zero glow on sunlit glades/knobs), dry-stone saffron/whorl-olive/tea benches, geometric 412-year Ancient defoliant Bleach-Scars, and +2,570 m purple-red porphyry Carnelian Erythrophyll sky-islands.",
        "sky_preset": {"turbidity": 2.65, "mie": 0.0098, "hour": 14.2, "fog_density": 0.00020, "grass_tint": [0.25, 0.44, 0.24]},
        "stations": [
            {
                "id": "fenestre",
                "name": "Cathedral of the Red Porphyry Vein — 18 m Sinkhole Skylight, 14 m Celestine Megabeams & Cave-Onyx Hall",
                "synthetic": "sp_fenestre",
                "summary": "Collapsed 18 m cherty-dolomite sinkhole fenestre (+1,257 m, 1.37 atm, Cfa, interactive day vs dusk 495 nm tufabryum throat glow) pierced by a daylight sunbeam cone into a -26 m walk-in MVT cavern along a purple-red rhyolite porphyry dike: crisscrossing 11-14.3 m sky-blue celestine megacrystal beams, 23.5 m fluted banded cave-onyx columns, honey dogtooth calcite druse, zinc=90 galena seams, a -24.85 m sapphire sump stalked by eyeless 6-limbed alabaster-craws, and a High-Ria calamine-zinc foundry & lapidary assay post.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.24,
                "understory_density": 0.18,
                "landform": "karst",
                "outcrop_density": 0.10,
            },
            {
                "id": "glade",
                "name": "Cherty-Dolomite & Porphyry Glade — Arched Chert Natural Bridge, Saffron Terraces & 412-Yr Bleach-Scar",
                "synthetic": "sp_glade",
                "summary": "Upland Sikwingi-Khaloyi mosaic (+1,107 m, 1.39 atm, Cfa, alias labyrinth): sunny purple-red porphyry & white-chert pine-oak glade, stepped High-Ria dry-stone saffron, whorl-olive & tea terraces with a saffron press & depot, a 14 m karst kipuka spanned by a 15.5 m arched chert-breccia natural bridge over a -14.5 m cave-onyx sump, a geometric 412-year caliche Ancient defoliant Bleach-Scar edged by an active stranglervine & blood-strangler pioneer front, and the ruined Karst-Spring Hydro-Arcology approach.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.22,
                "understory_density": 0.16,
                "landform": "karst",
                "outcrop_density": 0.10,
            },
            {
                "id": "porphyryrelict",
                "name": "High Red-Porphyry Carnelian Sky-Island (+2,570 m) — Erythrophyll Crown, Inert Mist-Pylon & Stone Atelier",
                "synthetic": "sp_porphyryrelict",
                "summary": "NE Ozark purple-red rhyolite porphyry bornhardt knob (+2,570 m, 1.16 atm, Cfa, strictly zero bioluminescence day or night) rising +35 m above chinkapin-oak dolomite hollows: spheroidal red-porphyry tors crowned above +15.5 m by a relict ruby-crimson Carnelian Erythrophyll enclave (carnelian_organpipe, erythra_veil, agate_window, blood_strangler), an inert zero-glow Ancient ecof_mist_pylon in the lower hollow beside a clear contact spring tarn, and a High-Ria imperial porphyry stone atelier & quarry shack.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.18,
                "understory_density": 0.15,
                "landform": "tor",
                "outcrop_density": 0.12,
            },
            {
                "id": "shutin",
                "name": "Tlila-Wada Red-Porphyry Shut-In Gorge — Supercritical Whitewater Chute, Spheroidal Tors & Boat-Lift Hall",
                "synthetic": "sp_shutin",
                "summary": "Strike-aligned purple-red St. Francois rhyolite porphyry dike (+1,480 m, 1.33 atm, Cfa, strictly zero bioluminescence) pinching the 84 m calm dolomite Tlila-Wada reach (+6.25 m) into an 18 m polished red-porphyry supercritical whitewater chute (195 m3/s, Froude >= 1.15) plunging to a +0.20 m emerald pool: 20 spheroidally weathered red-porphyry tors colonized strictly by edaphic porphyry-pines, collared porphyry lizards, stepped saffron/olive benches, and the High-Ria counterweight boat-lift hall & wharf.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.20,
                "understory_density": 0.16,
                "landform": "tor",
                "outcrop_density": 0.12,
            },
            {
                "id": "spring",
                "name": "Cav Ozarks Mammoth-Spring Resurgence — 24 m Dolomite Cave Arch, Sapphire Boil & Bald-Cypress Hollow",
                "synthetic": "sp_spring",
                "summary": "First-magnitude 26 m3/s artesian karst resurgence (+996 m, 1.41 atm, Cfa, interactive day vs dusk 495 nm cyan-jade tufabryum arch glow): 95 m tiered cream cherty-dolomite palisade pierced by a 24 m cave mouth & dark hall, cobalt-sapphire artesian boil pool (+0.14 m) stepping over a tufa lip into a meandering bald-cypress & water-tupelo knee-lined spring-run, weeping amber-storax slopes, a purple-red porphyry riffle sill, and the High-Ria spring castellum, karst thermae & skiff boathouse.",
                "stand_mode": "treeless",
                "tree_guild": "none",
                "grass_density": 0.26,
                "understory_density": 0.18,
                "landform": "karst",
                "outcrop_density": 0.08,
            },
        ],
    },
]


INSPECT_PAGE_JS = r"""(arg) => {
  const T = window.THREE;
  const scenes = (window.__kstage && window.__kstage.last && window.__kstage.last.scenes)
    ? window.__kstage.last.scenes
    : (typeof scene !== 'undefined' ? [scene] : []);
  // Find primary opaque ground mesh & its world bounding box
  let groundMesh = null, bestArea = 0, groundBB = { minX: -600, minZ: -600, maxX: 600, maxZ: 600 };
  const isFarOrSkip = o => {
    const ud = o.userData || {};
    if (ud.farField || ud.water) return true;
    const lbl = String(ud.inspectLabel || o.name || '');
    return /sky|far|wall.*km|caldera.*wall/i.test(lbl);
  };
  const matGroundRef = (typeof MAT_GROUND !== 'undefined' && MAT_GROUND) ? MAT_GROUND : null;
  const globalGroundRef = (typeof GROUND !== 'undefined' && GROUND && GROUND.isMesh && GROUND.geometry) ? GROUND : null;
  let bestMatArea = 0;
  if (globalGroundRef) {
    if (!globalGroundRef.geometry.boundingBox) globalGroundRef.geometry.computeBoundingBox();
    globalGroundRef.updateMatrixWorld(true);
    const gbb = globalGroundRef.geometry.boundingBox.clone().applyMatrix4(globalGroundRef.matrixWorld);
    groundMesh = globalGroundRef;
    groundBB = { minX: gbb.min.x, minZ: gbb.min.z, maxX: gbb.max.x, maxZ: gbb.max.z };
    bestMatArea = (gbb.max.x - gbb.min.x) * (gbb.max.z - gbb.min.z);
  }
  for (const s of scenes) {
    s.traverse(o => {
      if (!o.isMesh || o.isInstancedMesh || o.visible === false || !o.geometry || !o.geometry.attributes.position) return;
      const m = Array.isArray(o.material) ? o.material[0] : o.material;
      if (!m || m.transparent) return;
      const isMG = !!(matGroundRef && m === matGroundRef);
      if (!isMG && isFarOrSkip(o)) return;
      if (!o.geometry.boundingBox) o.geometry.computeBoundingBox();
      o.updateMatrixWorld(true);
      const bb = o.geometry.boundingBox.clone().applyMatrix4(o.matrixWorld);
      const sx = bb.max.x - bb.min.x, sz = bb.max.z - bb.min.z;
      if (sx < 200 || sz < 200) return;
      const area = sx * sz;
      if (isMG) {
        if (area > bestMatArea) {
          bestMatArea = area;
          groundMesh = o;
          groundBB = { minX: bb.min.x, minZ: bb.min.z, maxX: bb.max.x, maxZ: bb.max.z };
        }
        return;
      }
      if (bestMatArea > 0 || sx > 28000 || sz > 28000) return;
      if (area > bestArea) {
        bestArea = area;
        groundMesh = o;
        groundBB = { minX: bb.min.x, minZ: bb.min.z, maxX: bb.max.x, maxZ: bb.max.z };
      }
    });
  }
  const rc = T ? new T.Raycaster() : null;
  const down = T ? new T.Vector3(0, -1, 0) : null;
  function getH(x, z) {
    if (typeof BIO !== 'undefined' && BIO && typeof BIO.terrainH === 'function') {
      const y = BIO.terrainH(x, z);
      if (Number.isFinite(y)) return y;
    }
    if (typeof terrainH === 'function') {
      const y = terrainH(x, z);
      if (Number.isFinite(y)) return y;
    }
    if (typeof H === 'function') {
      try { const y = H(x, z); if (Number.isFinite(y)) return y; } catch (e) {}
    }
    if (rc && groundMesh) {
      rc.set(new T.Vector3(x, 12000, z), down);
      rc.far = 24000;
      const hit = rc.intersectObject(groundMesh, false)[0];
      if (hit) return hit.point.y;
    }
    return 0;
  }
  function getW(x, z) {
    if (typeof BIO !== 'undefined' && BIO && typeof BIO.waterH === 'function') {
      const w = BIO.waterH(x, z);
      if (Number.isFinite(w)) return w;
    }
    if (typeof waterH === 'function') {
      const w = waterH(x, z);
      if (Number.isFinite(w)) return w;
    }
    return -1e9;
  }
  window.__btGetH = getH;
  window.__btGetW = getW;
  window.__btGroundMesh = groundMesh;

  // Gather candidate views
  const rawViews = [];
  function pushView(name, arr) {
    if (!arr) return;
    if (Array.isArray(arr) && arr.length >= 6 && arr.every(v => typeof v === 'number' && Number.isFinite(v))) {
      rawViews.push({ name: String(name || 'view'), pos: [arr[0], arr[1], arr[2]], target: [arr[3], arr[4], arr[5]] });
    } else if (arr.pos && arr.tgt) {
      rawViews.push({ name: String(name || arr.name || 'view'), pos: [...arr.pos], target: [...arr.tgt] });
    } else if (arr.pos && arr.target) {
      rawViews.push({ name: String(name || arr.name || 'view'), pos: [...arr.pos], target: [...arr.target] });
    } else if (Array.isArray(arr.v) && arr.v.length >= 6) {
      rawViews.push({ name: String(name || arr.name || 'view'), pos: [arr.v[0], arr.v[1], arr.v[2]], target: [arr.v[3], arr.v[4], arr.v[5]] });
    }
  }
  const srcList = [
    typeof HOST_VIEWS !== 'undefined' ? HOST_VIEWS : null,
    typeof VIEWS !== 'undefined' ? VIEWS : null,
    (typeof STATION_SITE !== 'undefined' && STATION_SITE && STATION_SITE.take && typeof STATION_SITE.take.views === 'function') ? STATION_SITE.take.views() : null
  ];
  for (const sv of srcList) {
    if (!sv) continue;
    if (Array.isArray(sv)) {
      sv.forEach((it, idx) => pushView(it && (it.name || it.label || ('view_' + idx)), it));
    } else if (typeof sv === 'object') {
      for (const [k, v] of Object.entries(sv)) pushView(k, v);
    }
    if (rawViews.length) break;
  }
  if (!rawViews.length && window.__cams && window.__cams.length) {
    const c = window.__cams[0];
    const dir = new T.Vector3(0, 0, -1).applyQuaternion(c.quaternion);
    rawViews.push({
      name: 'default',
      pos: [c.position.x, c.position.y, c.position.z],
      target: [c.position.x + dir.x * 60, c.position.y + dir.y * 60, c.position.z + dir.z * 60]
    });
  }

  const views = rawViews.map(v => {
    const gh = getH(v.pos[0], v.pos[2]);
    const wh = getW(v.pos[0], v.pos[2]);
    const surf = Math.max(gh, wh);
    return {
      name: v.name,
      pos: v.pos.map(n => Math.round(n * 100) / 100),
      target: v.target.map(n => Math.round(n * 100) / 100),
      agl: Math.round((v.pos[1] - surf) * 100) / 100,
      wet: wh > gh + 0.05
    };
  });

  const argObj = (arg && !Array.isArray(arg) && typeof arg === 'object') ? arg : { hint: arg };
  const hint = argObj.hint || null;
  const viewName = argObj.viewName ? String(argObj.viewName).toLowerCase().trim() : '';
  const boxCenter = (Array.isArray(argObj.boxCenter) && argObj.boxCenter.length === 2) ? argObj.boxCenter : null;
  const half = (typeof argObj.boxHalf === 'number' && argObj.boxHalf >= 120) ? argObj.boxHalf : 240;
  const margin = 16;
  const clampBoxCenter = (cx, cz) => {
    const minCx = groundBB.minX + half + margin, maxCx = groundBB.maxX - half - margin;
    const minCz = groundBB.minZ + half + margin, maxCz = groundBB.maxZ - half - margin;
    const x = minCx <= maxCx ? Math.max(minCx, Math.min(maxCx, cx)) : 0.5 * (groundBB.minX + groundBB.maxX);
    const z = minCz <= maxCz ? Math.max(minCz, Math.min(maxCz, cz)) : 0.5 * (groundBB.minZ + groundBB.maxZ);
    return [Math.round(x / 8) * 8, Math.round(z / 8) * 8];
  };

  let matchedView = null;
  if (viewName) {
    matchedView = views.find(v => String(v.name || '').toLowerCase() === viewName)
      || views.find(v => String(v.name || '').toLowerCase().includes(viewName));
  }

  const isUndergroundCave = (typeof CAVE !== 'undefined' && CAVE && CAVE.chambers);
  let hero = null;
  if (matchedView) {
    if (!isUndergroundCave && matchedView.agl > 68.0) {
      const dx = matchedView.target[0] - matchedView.pos[0], dz = matchedView.target[2] - matchedView.pos[2];
      const len = Math.hypot(dx, dz) || 1;
      const ux = dx / len, uz = dz / len;
      const tx = Math.max(groundBB.minX + 80, Math.min(groundBB.maxX - 80, matchedView.target[0]));
      const tz = Math.max(groundBB.minZ + 80, Math.min(groundBB.maxZ - 80, matchedView.target[2]));
      const ex = tx - ux * 64, ez = tz - uz * 64;
      const eg = Math.max(getH(ex, ez), getW(ex, ez));
      const tg = Math.max(getH(tx, tz), getW(tx, tz));
      hero = {
        name: matchedView.name,
        pos: [Math.round(ex * 10) / 10, Math.round((eg + 11.5) * 10) / 10, Math.round(ez * 10) / 10],
        target: [Math.round(tx * 10) / 10, Math.round((tg + 2.5) * 10) / 10, Math.round(tz * 10) / 10],
        agl: 11.5,
        wet: false
      };
    } else {
      const eg = Math.max(getH(matchedView.pos[0], matchedView.pos[2]), getW(matchedView.pos[0], matchedView.pos[2]));
      const py = isUndergroundCave ? matchedView.pos[1] : Math.max(matchedView.pos[1], eg + 2.6);
      hero = {
        name: matchedView.name,
        pos: [matchedView.pos[0], Math.round(py * 100) / 100, matchedView.pos[2]],
        target: [...matchedView.target],
        agl: isUndergroundCave ? 1.8 : Math.round((py - eg) * 100) / 100,
        wet: matchedView.wet
      };
    }
    const span = Math.hypot(hero.target[0] - hero.pos[0], hero.target[2] - hero.pos[2]);
    if (span > half * 1.35) {
      const ux = (hero.target[0] - hero.pos[0]) / span, uz = (hero.target[2] - hero.pos[2]) / span;
      hero.target[0] = Math.round((hero.pos[0] + ux * half * 0.95) * 10) / 10;
      hero.target[2] = Math.round((hero.pos[2] + uz * half * 0.95) * 10) / 10;
    }
  } else if (Array.isArray(hint) && hint.length === 2) {
    const [hx, hz] = clampBoxCenter(hint[0], hint[1]);
    // Check if an existing close view lies within 220 m of hint
    let best = null, bestScore = -1e9;
    for (const v of views) {
      const d = Math.hypot(v.pos[0] - hx, v.pos[2] - hz);
      if (d > 240) continue;
      let sc = -d * 0.25;
      if (v.agl >= 2.2 && v.agl <= 48) sc += 80;
      if (!/overview|aerial|map|top|plan/i.test(v.name)) sc += 35;
      if (!v.wet) sc += 25;
      if (sc > bestScore) { bestScore = sc; best = v; }
    }
    if (best && best.agl >= 2.0 && best.agl <= 65.0) {
      hero = best;
    } else {
      // Find a dry vantage near (hx, hz) looking across the feature
      let ex = hx - 38, ez = hz + 44;
      for (let a = 0; a < 12; a++) {
        const ang = a * (Math.PI * 2 / 12) + 0.65;
        const tx0 = hx + Math.cos(ang) * 48, tz0 = hz + Math.sin(ang) * 48;
        if (getW(tx0, tz0) <= getH(tx0, tz0) + 0.05) { ex = tx0; ez = tz0; break; }
      }
      const eg = Math.max(getH(ex, ez), getW(ex, ez));
      const tg = Math.max(getH(hx, hz), getW(hx, hz));
      hero = {
        name: 'station_hero',
        pos: [Math.round(ex * 10) / 10, Math.round((eg + 8.5) * 10) / 10, Math.round(ez * 10) / 10],
        target: [Math.round(hx * 10) / 10, Math.round((tg + 2.2) * 10) / 10, Math.round(hz * 10) / 10],
        agl: 8.5,
        wet: false
      };
    }
  } else {
    let best = null, bestScore = -1e9;
    for (let i = 0; i < views.length; i++) {
      const v = views[i];
      let sc = 0;
      const isOv = /overview|aerial|map|top|plan|wide|whole/i.test(v.name);
      if (!isOv) sc += 55;
      if (v.agl >= 2.5 && v.agl <= 42.0) sc += 90 - Math.abs(v.agl - 12.0) * 1.1;
      else if (v.agl > 42.0 && v.agl <= 85.0) sc += 35 - (v.agl - 42.0) * 0.6;
      else if (v.agl > 85.0) sc -= (v.agl - 85.0) * 0.5;
      else sc -= 120;
      if (!v.wet) sc += 22;
      if (v.pos[0] > groundBB.minX + 60 && v.pos[0] < groundBB.maxX - 60 &&
          v.pos[2] > groundBB.minZ + 60 && v.pos[2] < groundBB.maxZ - 60) sc += 30;
      if (i === 0 && !isOv) sc += 12;
      if (sc > bestScore) { bestScore = sc; best = v; }
    }
    if (!best) {
      const gh = Math.max(getH(0, 0), getW(0, 0));
      best = { name: 'hero', pos: [0, gh + 9.0, 48], target: [0, gh + 2.5, -36], agl: 9.0, wet: false };
    }
    // If best view is still too high (> 68 m AGL), lower along its look vector to a rich ground-proximate hero height
    if (best.agl > 68.0) {
      const dx = best.target[0] - best.pos[0], dz = best.target[2] - best.pos[2];
      const len = Math.hypot(dx, dz) || 1;
      const ux = dx / len, uz = dz / len;
      const tx = Math.max(groundBB.minX + 120, Math.min(groundBB.maxX - 120, best.target[0]));
      const tz = Math.max(groundBB.minZ + 120, Math.min(groundBB.maxZ - 120, best.target[2]));
      const ex = tx - ux * 64, ez = tz - uz * 64;
      const eg = Math.max(getH(ex, ez), getW(ex, ez));
      const tg = Math.max(getH(tx, tz), getW(tx, tz));
      hero = {
        name: best.name + '_ground',
        pos: [Math.round(ex * 10) / 10, Math.round((eg + 11.5) * 10) / 10, Math.round(ez * 10) / 10],
        target: [Math.round(tx * 10) / 10, Math.round((tg + 2.5) * 10) / 10, Math.round(tz * 10) / 10],
        agl: 11.5,
        wet: false
      };
    } else {
      hero = best;
    }
  }

  const [cx, cz] = boxCenter
    ? clampBoxCenter(boxCenter[0], boxCenter[1])
    : clampBoxCenter(
        (matchedView ? 0.55 : 0.62) * hero.pos[0] + (matchedView ? 0.45 : 0.38) * hero.target[0],
        (matchedView ? 0.55 : 0.62) * hero.pos[2] + (matchedView ? 0.45 : 0.38) * hero.target[2]
      );
  const box = [cx - half, cz - half, cx + half, cz + half];
  // Ensure hero.pos is comfortably inside box
  const pad = 28;
  const hx = Math.max(box[0] + pad, Math.min(box[2] - pad, hero.pos[0]));
  const hz = Math.max(box[1] + pad, Math.min(box[3] - pad, hero.pos[2]));
  if (hx !== hero.pos[0] || hz !== hero.pos[2]) {
    const surf = Math.max(getH(hx, hz), getW(hx, hz));
    hero = {
      ...hero,
      pos: [hx, Math.round((surf + Math.max(4.0, Math.min(28.0, hero.agl))) * 10) / 10, hz]
    };
  }
  const insideViews = views.filter(v =>
    v.pos[0] >= box[0] + 12 && v.pos[0] <= box[2] - 12 &&
    v.pos[2] >= box[1] + 12 && v.pos[2] <= box[3] - 12 &&
    v.agl >= 1.6 && v.agl <= 140.0
  );
  if (!insideViews.some(v => Math.hypot(v.pos[0] - hero.pos[0], v.pos[2] - hero.pos[2]) < 4.0)) {
    insideViews.unshift(hero);
  }
  return { groundBB, box, hero, views: insideViews.slice(0, 6) };
}"""


PRE_EXPORT_PATCH_JS = r"""(opts) => {
  opts = opts || {};
  const T = window.THREE;
  if (!T) return { hostMeshes: 0, groundBaked: null };
  const scenes = (window.__kstage && window.__kstage.last && window.__kstage.last.scenes)
    ? window.__kstage.last.scenes
    : (typeof scene !== 'undefined' ? [scene] : []);

  // 1. Find primary ground mesh (prefer MAT_GROUND or window.__btGroundMesh; never pick 180 km farField caldera walls!)
  let gm = window.__btGroundMesh || ((typeof GROUND !== 'undefined' && GROUND && GROUND.isMesh && GROUND.geometry) ? GROUND : null), bestArea = 0;
  const matGroundRef = (typeof MAT_GROUND !== 'undefined' && MAT_GROUND) ? MAT_GROUND : null;
  if (!gm || (matGroundRef && (Array.isArray(gm.material) ? gm.material[0] : gm.material) !== matGroundRef)) {
    gm = null;
    let bestMatArea = 0;
    for (const s of scenes) {
      s.traverse(o => {
        if (!o.isMesh || o.isInstancedMesh || o.visible === false || !o.geometry || !o.geometry.attributes.position) return;
        const m = Array.isArray(o.material) ? o.material[0] : o.material;
        if (!m || m.transparent) return;
        const isMG = !!(matGroundRef && m === matGroundRef);
        const ud = o.userData || {};
        if (!isMG && (ud.farField || ud.water)) return;
        if (!o.geometry.boundingBox) o.geometry.computeBoundingBox();
        o.updateMatrixWorld(true);
        const bb = o.geometry.boundingBox.clone().applyMatrix4(o.matrixWorld);
        const sx = bb.max.x - bb.min.x, sz = bb.max.z - bb.min.z;
        if (sx < 200 || sz < 200) return;
        const area = sx * sz;
        if (isMG) {
          if (area > bestMatArea) { bestMatArea = area; gm = o; }
          return;
        }
        if (bestMatArea > 0 || sx > 28000 || sz > 28000) return;
        if (area > bestArea) { bestArea = area; gm = o; }
      });
    }
    if (gm) window.__btGroundMesh = gm;
  }

  // 2. Register host-drawn 3D geological/architectural meshes (White Gills Phlu breath-pipes, gypsum candles,
  //    E Badlands hanging-garden sandstone alcoves, slickrock domes, granite tors) into BIO.baked so EXPORT_JS
  //    packs them into world.json + world.glb!
  //    opts.hostAll (a station's "host_export": "all"; ehighlands): also the host meshes a page hides from its probe
  //    (probeSkip: KSTRATA's rock columns, the cavern's rock) and its instanced host meshes, flattened with their
  //    instance colours (terrace walls, ruins, racks, winches)
  let hostMeshes = 0;
  const boxProjectUV = (g) => {
    const P = g.attributes.position, N = g.attributes.normal;
    if (!P) return;
    const nv = P.count, uv = new Float32Array(nv * 2), sc = 0.22;
    for (let i = 0; i < nv; i++) {
      const px = P.getX(i), py = P.getY(i), pz = P.getZ(i);
      const ax = N ? Math.abs(N.getX(i)) : 0, ay = N ? Math.abs(N.getY(i)) : 1, az = N ? Math.abs(N.getZ(i)) : 0;
      if (ay >= ax && ay >= az) { uv[i * 2] = px * sc; uv[i * 2 + 1] = pz * sc; }
      else if (ax >= az) { uv[i * 2] = pz * sc; uv[i * 2 + 1] = py * sc; }
      else { uv[i * 2] = px * sc; uv[i * 2 + 1] = py * sc; }
    }
    g.setAttribute('uv', new T.BufferAttribute(uv, 2));
  };
  const flattenInstanced = (o) => {
    const src = o.geometry.index ? o.geometry.toNonIndexed() : o.geometry;
    const P = src.attributes.position, N = src.attributes.normal, C = src.attributes.color, U = src.attributes.uv;
    const n = P.count, cnt = o.count;
    const pos = new Float32Array(n * cnt * 3), nor = new Float32Array(n * cnt * 3), col = new Float32Array(n * cnt * 3);
    const uv = U ? new Float32Array(n * cnt * 2) : null;
    const mi = new T.Matrix4(), mw = new T.Matrix4(), nm = new T.Matrix3(), v = new T.Vector3(), ic = new T.Color(1, 1, 1);
    for (let i = 0; i < cnt; i++) {
      o.getMatrixAt(i, mi);
      mw.multiplyMatrices(o.matrixWorld, mi);
      nm.getNormalMatrix(mw);
      if (o.instanceColor) o.getColorAt(i, ic); else ic.setRGB(1, 1, 1);
      for (let k = 0; k < n; k++) {
        const q = (i * n + k) * 3;
        v.fromBufferAttribute(P, k).applyMatrix4(mw);
        pos[q] = v.x; pos[q + 1] = v.y; pos[q + 2] = v.z;
        if (N) {
          v.fromBufferAttribute(N, k).applyMatrix3(nm).normalize();
          nor[q] = v.x; nor[q + 1] = v.y; nor[q + 2] = v.z;
        }
        const cr = C ? C.getX(k) : 1, cg = C ? C.getY(k) : 1, cb = C ? C.getZ(k) : 1;
        col[q] = cr * ic.r; col[q + 1] = cg * ic.g; col[q + 2] = cb * ic.b;
        if (uv) {
          const uq = (i * n + k) * 2;
          uv[uq] = U.getX(k); uv[uq + 1] = U.getY(k);
        }
      }
    }
    const g = new T.BufferGeometry();
    g.setAttribute('position', new T.BufferAttribute(pos, 3));
    if (N) g.setAttribute('normal', new T.BufferAttribute(nor, 3));
    g.setAttribute('color', new T.BufferAttribute(col, 3));
    if (uv) g.setAttribute('uv', new T.BufferAttribute(uv, 2));
    return g;
  };
  if (typeof BIO !== 'undefined' && BIO && Array.isArray(BIO.baked) && !window.__btHostPatched) {
    window.__btHostPatched = true;
    const bakedSet = new Set(BIO.baked);
    const idMat = new T.Matrix4();
    for (const s of scenes) {
      const found = [];
      s.traverse(o => {
        if (!o.isMesh || o.visible === false || o === gm || bakedSet.has(o)) return;
        if (o.isInstancedMesh && (!opts.hostAll || !(o.count > 0))) return;
        const ud = o.userData || {};
        if (!ud.host && !ud.arcadeShell) return;
        const lbl = String(ud.inspectLabel || o.name || '');
        if (/glacier|water|anchor|sky|far/i.test(lbl) || ud.farField || (ud.probeSkip && !opts.hostAll)) return;
        // Skip HTML geometric stand-in / placeholder boxes so Godot hydrates real 1K-PBR Yuni kits & hero rigs instead
        if (/stand-in|placeholder/i.test(lbl)) return;
        if ((typeof window._farms !== 'undefined' || typeof window._nim !== 'undefined' || typeof window._step !== 'undefined') &&
            /^(Thatch|Poles and frames|Poles|Woven brush \(a windbreak\)|The cistern's kerb|Cut salt slabs|The hearth's stones)$/i.test(lbl)) return;
        const m = Array.isArray(o.material) ? o.material[0] : o.material;
        if (!m || m.transparent || m.visible === false) return;
        found.push(o);
      });
      found.forEach((o, idx) => {
        const srcG = o.geometry;
        if (!srcG || !srcG.attributes || !srcG.attributes.position) return;
        o.updateMatrixWorld(true);
        let g;
        if (o.isInstancedMesh) {
          g = flattenInstanced(o);
        } else {
          g = srcG.clone();
          if (!o.matrixWorld.equals(idMat)) g.applyMatrix4(o.matrixWorld);
        }
        const nv = g.attributes.position.count;
        if (!g.attributes.normal) g.computeVertexNormals();
        if (!g.attributes.uv) boxProjectUV(g);
        if (!g.index) {
          const ia = nv > 65535 ? new Uint32Array(nv) : new Uint16Array(nv);
          for (let k = 0; k < nv; k++) ia[k] = k;
          g.setIndex(new T.BufferAttribute(ia, 1));
        }
        const srcM = Array.isArray(o.material) ? o.material[0] : o.material;
        const hasVC = !!g.attributes.color;
        // a rock mesh with no vertex colours is coloured by its map or a shader hook (KSTRATA's columns, the cavern's rock)
        // and would come out white: a neutral stone grey instead (opts.hostAll only; the strata banding is not carried)
        const mapOnlyRock = !!(opts.hostAll && (o.userData || {}).rock && !hasVC);
        const cleanM = new T.MeshLambertMaterial({
          color: mapOnlyRock ? new T.Color(0x8c8478) : ((srcM && srcM.color) ? srcM.color.clone() : new T.Color(0xffffff)),
          vertexColors: hasVC,
          side: T.DoubleSide
        });
        const rawMatNm = String((srcM && (srcM.name || (srcM.userData && srcM.userData.kmatId))) || (o.name || '')).replace(/[^A-Za-z0-9_.-]+/g, '_');
        const lbl = String((o.userData && o.userData.inspectLabel) || o.name || ('host_mesh_' + idx));
        const wrap = new T.Mesh(g, cleanM);
        wrap.name = rawMatNm ? ('host_solid_' + idx + '__' + rawMatNm) : ('host_solid_' + idx);
        wrap.userData = { kit: 'host', inspectLabel: lbl };
        BIO.baked.push(wrap);
        hostMeshes++;
      });
    }
    // Also tag E Badlands buildArcade() sandstone overhang meshes if they didn't set userData.host
    if (hostMeshes === 0 && typeof ARCADE !== 'undefined') {
      for (const s of scenes) {
        s.traverse(o => {
          if (!o.isMesh || o.isInstancedMesh || o === gm || bakedSet.has(o) || o.visible === false) return;
          const lbl = String((o.userData && o.userData.inspectLabel) || o.name || '');
          if (/alcove|arcade|overhang|wall|dome|tor/i.test(lbl)) {
            const srcG = o.geometry;
            if (!srcG || !srcG.attributes.position) return;
            o.updateMatrixWorld(true);
            const g = srcG.clone();
            g.applyMatrix4(o.matrixWorld);
            const nv = g.attributes.position.count;
            if (!g.attributes.normal) g.computeVertexNormals();
            if (!g.attributes.uv) g.setAttribute('uv', new T.BufferAttribute(new Float32Array(nv * 2), 2));
            if (!g.index) {
              const ia = nv > 65535 ? new Uint32Array(nv) : new Uint16Array(nv);
              for (let k = 0; k < nv; k++) ia[k] = k;
              g.setIndex(new T.BufferAttribute(ia, 1));
            }
            const srcM = Array.isArray(o.material) ? o.material[0] : o.material;
            const wrap = new T.Mesh(g, new T.MeshLambertMaterial({
              color: (srcM && srcM.color) ? srcM.color.clone() : new T.Color(0xc88868),
              vertexColors: !!g.attributes.color,
              side: T.DoubleSide
            }));
            wrap.name = 'host_arcade_' + hostMeshes;
            wrap.userData = { kit: 'host', inspectLabel: lbl || 'Sandstone alcove' };
            BIO.baked.push(wrap);
            hostMeshes++;
          }
        });
      }
    }
  }

  // 3. Bake procedural KGROUND shader paint onto gm.material.map when ground has neither vertex colors nor a map
  //    (God's Hearth hydrothermal/prismatic mats + sinter + Kobresia turf, and SE Outer Wall alpine puna/tundra/breccia!)
  let groundBaked = null;
  if (gm && gm.geometry && !window.__btGroundBaked) {
    const m = Array.isArray(gm.material) ? gm.material[0] : gm.material;
    const hasVC = !!gm.geometry.attributes.color;
    const hasMap = !!(m && m.map);
    const clamp01 = v => v < 0 ? 0 : (v > 1 ? 1 : v);
    const smstep = (e0, e1, x) => { const t = clamp01((x - e0) / ((e1 - e0) || 1e-6)); return t * t * (3 - 2 * t); };
    const mix3 = (a, b, t) => [a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t];
    const getH0 = (x, z) => (typeof BIO !== 'undefined' && BIO && BIO.terrainH) ? BIO.terrainH(x, z) : (typeof terrainH === 'function' ? terrainH(x, z) : 0);

    if (!hasVC && !hasMap && typeof paintAt === 'function' && typeof GEYSER !== 'undefined') {
      // GOD'S HEARTH / GEYSER KIT: evaluate exact 84-host-ground.js paintAt + Grand Prismatic thermophile bacterial mats!
      const springs = (typeof LAYOUT !== 'undefined' && LAYOUT && Array.isArray(LAYOUT.springs)) ? LAYOUT.springs : [];
      const evalGHLinear = (wx, wz) => {
        const y = getH0(wx, wz);
        const hx = getH0(wx + 2, wz) - getH0(wx - 2, wz), hz = getH0(wx, wz + 2) - getH0(wx, wz - 2);
        const sl = clamp01(Math.hypot(hx, hz) * 0.25);
        const A = paintAt(wx, wz, y, sl);
        // sRGB base -> linear
        let c = [Math.pow(clamp01(A.r), 2.2), Math.pow(clamp01(A.g), 2.2), Math.pow(clamp01(A.b), 2.2)];
        const n1 = typeof fbm === 'function' ? fbm(wx * 0.035, wz * 0.035, 913, 2) : 0.5;
        const n2 = typeof fbm === 'function' ? fbm(wx * 0.14, wz * 0.14, 917, 2) : 0.5;
        // Kobresia alpine frost-turf, volcanic tibasalt rock, Pele's amber + black bead sand, weathered & active sinter, travertine terraces
        const turfCol = mix3([0.105, 0.122, 0.045], [0.155, 0.148, 0.064], clamp01(0.3 + 0.7 * n1));
        c = mix3(c, turfCol, clamp01(A.grass * 0.86));
        c = mix3(c, [0.105, 0.098, 0.088], clamp01(A.rock));
        const beadCol = mix3([0.036, 0.032, 0.028], [0.135, 0.082, 0.036], clamp01(0.25 + 0.75 * n2));
        c = mix3(c, beadCol, clamp01(A.sand * 0.88));
        // Hearth vent-line coal moss & ember ground (25-95 degC)
        const ghHeat = (typeof GH_HEAT === 'function') ? GH_HEAT(wx, wz) : 7;
        if (ghHeat > 15) {
          c = mix3(c, [0.024, 0.021, 0.019], smstep(15, 28, ghHeat) * 0.85);
          if (ghHeat > 55) c = mix3(c, [0.28, 0.075, 0.018], smstep(55, 82, ghHeat) * 0.65);
        }
        // Active opaline geyserite sinter (warm cream-buff, weathering to tan-grey at apron margins — never snow-white!)
        const sinWarm = mix3([0.34, 0.31, 0.25], [0.56, 0.52, 0.43], clamp01(0.25 + 0.75 * n1) * smstep(0.15, 0.85, A.sinter || 0));
        c = mix3(c, [0.30, 0.28, 0.23], clamp01((A.dead || 0) * 0.78));
        c = mix3(c, sinWarm, clamp01((A.sinter || 0) * 0.90));
        // Rimstone travertine terraces: warm cream-ochre & iron-buff daily couplets + bright rimstone dam crests
        let tufaCol = mix3([0.40, 0.31, 0.19], [0.64, 0.56, 0.43], clamp01(0.5 + 0.5 * Math.sin(y * 6.5 + n1 * 3.4)));
        if (typeof GH_TER !== 'undefined' && GH_TER.sorted) {
          const tq = GH_TER.at(wx, wz);
          if (tq.s > -30 && tq.s < GH_TER.L + 25 && Math.abs(tq.a) < 42) {
            for (let bi = 0; bi < GH_TER.sorted.length; bi++) {
              const bb = GH_TER.sorted[bi], bd = GH_TER.basinDist(bb, tq.s, tq.a);
              if (bd >= -0.6 && bd <= 4.8) {
                // Golden-orange thermophile trickle on outer dam face + pale cream-travertine crest lip
                const crest = smstep(-0.4, 2.5, bd) * (1 - smstep(3.4, 4.6, bd));
                const apron = smstep(2.8, 3.8, bd) * (1 - smstep(4.0, 4.8, bd));
                tufaCol = mix3(tufaCol, [0.68, 0.62, 0.49], crest * 0.85);
                tufaCol = mix3(tufaCol, [0.58, 0.28, 0.06], apron * 0.65);
                break;
              }
            }
          }
        }
        c = mix3(c, tufaCol, clamp01((A.terr || 0) * 0.96));
        c = mix3(c, [0.48, 0.38, 0.24], clamp01((A.acid || 0) * 0.86));
        c = mix3(c, [0.13, 0.11, 0.09], clamp01((A.mud || 0) * 0.92));
        // Sulphur fumarole vents: vivid native sulphur yellow + ferric rust halo
        if ((A.vent || 0) > 0.05) {
          const vc = mix3([0.32, 0.08, 0.02], [0.68, 0.54, 0.05], smstep(0.45, 0.88, A.vent));
          c = mix3(c, vc, smstep(0.06, 0.42, A.vent) * 0.82);
        }
        // Thermophilic bacterial runoff streamers along (dx, dz)
        const fdX = A.dx || 0, fdZ = A.dz || 0, fl = Math.hypot(fdX, fdZ);
        const ux = fl > 0.03 ? fdX / fl : 1, uz = fl > 0.03 ? fdZ / fl : 0;
        const sCoord = wx * ux + wz * uz, tCoord = -wx * uz + wz * ux;
        const streak = typeof fbm === 'function' ? (fbm(tCoord * 0.22, sCoord * 0.018, 929, 2) - 0.48) : 0;
        const hEff = (A.heat || 0) + streak * 0.11;
        const matW = Math.max(A.film || 0, (A.terr || 0) * 0.38) * (1 - smstep(0.58, 0.68, hEff)) * smstep(0.015, 0.065, hEff);
        if (matW > 0.01) {
          // Olive-brown -> burnt sienna -> vivid fiery orange -> golden yellow -> chartreuse-emerald
          let mc = [0.09, 0.08, 0.025];
          mc = mix3(mc, [0.34, 0.09, 0.018], smstep(0.08, 0.17, hEff));
          mc = mix3(mc, [0.68, 0.19, 0.022], smstep(0.20, 0.31, hEff));
          mc = mix3(mc, [0.76, 0.48, 0.035], smstep(0.36, 0.45, hEff));
          mc = mix3(mc, [0.34, 0.52, 0.095], smstep(0.48, 0.56, hEff));
          c = mix3(c, mc, clamp01(matW * 1.45) * 0.94);
        }
        // Vivid concentric Grand Prismatic bacterial apron around hot springs (LAYOUT.springs)
        for (let si = 0; si < springs.length; si++) {
          const sp = springs[si];
          const sr = sp.r || 6;
          const dx = wx - sp.x, dz = wz - sp.z;
          const ang = Math.atan2(dz, dx);
          const wob = 1 + 0.09 * Math.sin(ang * 5 + si * 1.7) + 0.06 * Math.cos(ang * 9 - si * 2.3) + (n2 - 0.5) * 0.14;
          const rn = (Math.hypot(dx, dz) / sr) * wob;
          if (rn < 2.25) {
            const isPrism = (sr >= 14 || sp.kind === 'prismatic');
            const reach = isPrism ? 2.15 : 1.55;
            if (rn >= 0.72 && rn <= reach) {
              // Radial temperature gradient from boiling turquoise-emerald lip -> gold -> vivid orange -> rust-crimson outer mat
              const u = clamp01((rn - 0.92) / (reach - 0.92));
              let rc = [0.06, 0.42, 0.36];
              rc = mix3(rc, [0.68, 0.56, 0.05], smstep(0.0, 0.20, u));
              rc = mix3(rc, [0.80, 0.24, 0.022], smstep(0.18, 0.48, u));
              rc = mix3(rc, [0.46, 0.085, 0.018], smstep(0.48, 0.78, u));
              rc = mix3(rc, sinWarm, smstep(0.76, 1.0, u));
              const ringW = smstep(0.70, 0.95, rn) * (1 - smstep(reach - 0.32, reach, rn)) * (isPrism ? 0.96 : 0.78);
              c = mix3(c, rc, ringW);
            } else if (rn < 0.92) {
              // Submerged sinter shelf under pool edge
              c = mix3(c, [0.02, 0.22, 0.32], 0.85);
            }
          }
        }
        const grain = 0.92 + 0.16 * n2;
        return [clamp01(c[0] * grain), clamp01(c[1] * grain), clamp01(c[2] * grain)];
      };

      const B0 = -1250, B1 = 1250, SPAN = B1 - B0, TEX_N = 2048;
      const cvs = document.createElement('canvas');
      cvs.width = TEX_N; cvs.height = TEX_N;
      const ctx = cvs.getContext('2d');
      const img = ctx.createImageData(TEX_N, TEX_N);
      const d = img.data;
      for (let py = 0; py < TEX_N; py++) {
        const wz = B0 + (py + 0.5) / TEX_N * SPAN;
        for (let px = 0; px < TEX_N; px++) {
          const wx = B0 + (px + 0.5) / TEX_N * SPAN;
          const lin = evalGHLinear(wx, wz);
          const o = (py * TEX_N + px) * 4;
          d[o] = Math.round(Math.pow(lin[0], 1 / 2.2) * 255);
          d[o + 1] = Math.round(Math.pow(lin[1], 1 / 2.2) * 255);
          d[o + 2] = Math.round(Math.pow(lin[2], 1 / 2.2) * 255);
          d[o + 3] = 255;
        }
      }
      ctx.putImageData(img, 0, 0);
      const tex = new T.CanvasTexture(cvs);
      tex.flipY = true;
      tex.needsUpdate = true;
      // Assign world-fitted UVs to all ground meshes sharing MAT_GROUND so stage.ground uvFit works across every station!
      for (const s of scenes) {
        s.traverse(o => {
          if (!o.isMesh || !o.geometry || !o.geometry.attributes.position) return;
          const om = Array.isArray(o.material) ? o.material[0] : o.material;
          if (om !== m) return;
          o.updateMatrixWorld(true);
          const P = o.geometry.attributes.position;
          const uvArr = new Float32Array(P.count * 2);
          const v3 = new T.Vector3();
          for (let i = 0; i < P.count; i++) {
            v3.fromBufferAttribute(P, i).applyMatrix4(o.matrixWorld);
            uvArr[i * 2] = (v3.x - B0) / SPAN;
            uvArr[i * 2 + 1] = 1 - (v3.z - B0) / SPAN;
          }
          o.geometry.setAttribute('uv', new T.BufferAttribute(uvArr, 2));
        });
      }
      m.map = tex;
      m.color.setHex(0xffffff);
      m.needsUpdate = true;
      window.__btSampleCol = (wx, wz) => {
        if (wx >= B0 && wx <= B1 && wz >= B0 && wz <= B1) return evalGHLinear(wx, wz);
        if (typeof STATION_SITE !== 'undefined' && STATION_SITE.far && typeof STATION_SITE.far.color === 'function') {
          const fc = STATION_SITE.far.color(wx, wz, getH0(wx, wz), 0);
          if (Array.isArray(fc) && fc.length >= 3) return [clamp01(fc[0]), clamp01(fc[1]), clamp01(fc[2])];
        }
        return evalGHLinear(Math.max(B0, Math.min(B1, wx)), Math.max(B0, Math.min(B1, wz)));
      };
      window.__btGroundBaked = 'godshearth';
      groundBaked = 'godshearth';
    } else if (!hasVC && !hasMap && typeof fieldsAt === 'function' && typeof groundW === 'function' && typeof TINT !== 'undefined') {
      // SE OUTER WALL: evaluate exact 47-host-land.js fieldsAt + groundW + seasonal puna/needles/sinter/cobble/rock/gravel/tundra/lichen!
      const hexLin = hx => {
        const c = new T.Color(hx).convertSRGBToLinear();
        return [c.r, c.g, c.b];
      };
      const tPuna = hexLin(TINT.puna || 0xc4b088) .map(v => v * 0.52);
      const tNeed = hexLin(TINT.needles || 0x947a58).map(v => v * 0.48);
      const tCob  = hexLin(TINT.cobble || 0xa8a298) .map(v => v * 0.50);
      const tRock = hexLin(TINT.rock || 0xc8c4bc)   .map(v => v * 0.38);
      const tGrav = hexLin(TINT.gravel || 0xa49e94) .map(v => v * 0.48);
      const tTund = hexLin(TINT.tundra || 0x8a8268) .map(v => v * 0.44);
      const tLich = hexLin(TINT.lichen || 0xa8a494) .map(v => v * 0.48);
      const isSinter = (typeof LAYER1 !== 'undefined' && LAYER1 === 'ground.sinter');
      const tLay1 = isSinter ? [0.54, 0.51, 0.45] : tNeed;

      const evalSEOWLinear = (wx, wz) => {
        const F = fieldsAt(wx, wz);
        let wRes = null;
        try { wRes = groundW(F, wx, wz); } catch (e) {}
        const w0 = (wRes && wRes[0]) ? wRes[0] : [0, 0, F.rock || 0, F.moraine || 0];
        const w1 = (wRes && wRes[1]) ? wRes[1] : [0, 0, 1, 0];
        let c = tPuna.slice();
        c = mix3(c, tGrav, clamp01(w0[3]));
        c = mix3(c, tLay1, clamp01(w0[0]));
        c = mix3(c, tTund, clamp01(w1[0]));
        c = mix3(c, tLich, clamp01(w1[1]));
        c = mix3(c, tCob,  clamp01(w0[1]));
        c = mix3(c, tRock, clamp01(w0[2]));
        const nM = (typeof KRAND !== 'undefined' && KRAND.fbm) ? KRAND.fbm(wx * 0.018, wz * 0.018, 0, 2, 711) : 0.5;
        const br = (0.82 + 0.36 * nM) * (w1[2] == null ? 1.0 : w1[2]);
        return [clamp01(c[0] * br), clamp01(c[1] * br), clamp01(c[2] * br)];
      };

      if (!gm.geometry.boundingBox) gm.geometry.computeBoundingBox();
      const bb = gm.geometry.boundingBox.clone().applyMatrix4(gm.matrixWorld);
      const x0 = bb.min.x, z0 = bb.min.z, sx = Math.max(1, bb.max.x - bb.min.x), sz = Math.max(1, bb.max.z - bb.min.z);
      const TEX_N = 1024;
      const cvs = document.createElement('canvas');
      cvs.width = TEX_N; cvs.height = TEX_N;
      const ctx = cvs.getContext('2d');
      const img = ctx.createImageData(TEX_N, TEX_N);
      const d = img.data;
      for (let py = 0; py < TEX_N; py++) {
        const wz = z0 + (py + 0.5) / TEX_N * sz;
        for (let px = 0; px < TEX_N; px++) {
          const wx = x0 + (px + 0.5) / TEX_N * sx;
          const lin = evalSEOWLinear(wx, wz);
          const o = (py * TEX_N + px) * 4;
          d[o] = Math.round(Math.pow(lin[0], 1 / 2.2) * 255);
          d[o + 1] = Math.round(Math.pow(lin[1], 1 / 2.2) * 255);
          d[o + 2] = Math.round(Math.pow(lin[2], 1 / 2.2) * 255);
          d[o + 3] = 255;
        }
      }
      ctx.putImageData(img, 0, 0);
      const tex = new T.CanvasTexture(cvs);
      tex.flipY = true;
      tex.needsUpdate = true;
      for (const s of scenes) {
        s.traverse(o => {
          if (!o.isMesh || !o.geometry || !o.geometry.attributes.position) return;
          const om = Array.isArray(o.material) ? o.material[0] : o.material;
          if (om !== m) return;
          o.updateMatrixWorld(true);
          const P = o.geometry.attributes.position;
          const uvArr = new Float32Array(P.count * 2);
          const v3 = new T.Vector3();
          for (let i = 0; i < P.count; i++) {
            v3.fromBufferAttribute(P, i).applyMatrix4(o.matrixWorld);
            uvArr[i * 2] = (v3.x - x0) / sx;
            uvArr[i * 2 + 1] = 1 - (v3.z - z0) / sz;
          }
          o.geometry.setAttribute('uv', new T.BufferAttribute(uvArr, 2));
        });
      }
      m.map = tex;
      m.color.setHex(0xffffff);
      m.needsUpdate = true;
      window.__btSampleCol = evalSEOWLinear;
      window.__btGroundBaked = 'seouterwall';
      groundBaked = 'seouterwall';
    }
  }
  return { hostMeshes, groundBaked };
}"""


FAR_TERRAIN_JS = r"""(box) => {
  const getH = window.__btGetH;
  const getW = window.__btGetW;
  const gm = window.__btGroundMesh;
  const cx = 0.5 * (box[0] + box[2]);
  const cz = 0.5 * (box[1] + box[3]);
  const step = 16;
  const half = 1920;
  const x0 = cx - half, z0 = cz - half;
  const nx = Math.floor((half * 2) / step) + 1;
  const nz = nx;
  const H = new Float32Array(nx * nz);
  const W = new Float32Array(nx * nz);
  const C = new Uint8Array(nx * nz * 3);
  let wetCount = 0;

  // Build spatial hash of ground mesh vertex colours OR 2D canvas sampler of gm.material.map!
  let vMap = null, vPos = null, vCol = null, baseCol = [0.36, 0.34, 0.28];
  let mapData = null, mapW = 0, mapH = 0, mapFlipY = true;
  let uvAx = 0, uvBx = 0.5, uvAz = 0, uvBz = 0.5, hasMapSampler = false;
  let gMinX = -1e9, gMaxX = 1e9, gMinZ = -1e9, gMaxZ = 1e9;
  if (gm && gm.geometry) {
    const m = Array.isArray(gm.material) ? gm.material[0] : gm.material;
    if (m && m.color) baseCol = [m.color.r, m.color.g, m.color.b];
    const P = gm.geometry.attributes.position;
    const Cc = gm.geometry.attributes.color;
    const Uv = gm.geometry.attributes.uv;
    if (P) {
      const T = window.THREE;
      const v = new T.Vector3();
      vPos = new Float32Array(P.count * 3);
      gMinX = 1e9; gMaxX = -1e9; gMinZ = 1e9; gMaxZ = -1e9;
      let minU = 1e9, maxU = -1e9, minV = 1e9, maxV = -1e9;
      let xAtMinU = 0, xAtMaxU = 1, zAtMinV = 0, zAtMaxV = 1;
      for (let i = 0; i < P.count; i++) {
        v.fromBufferAttribute(P, i).applyMatrix4(gm.matrixWorld);
        vPos[i * 3] = v.x; vPos[i * 3 + 1] = v.y; vPos[i * 3 + 2] = v.z;
        if (v.x < gMinX) gMinX = v.x; if (v.x > gMaxX) gMaxX = v.x;
        if (v.z < gMinZ) gMinZ = v.z; if (v.z > gMaxZ) gMaxZ = v.z;
        if (Uv) {
          const u0 = Uv.getX(i), v0 = Uv.getY(i);
          if (u0 < minU) { minU = u0; xAtMinU = v.x; }
          if (u0 > maxU) { maxU = u0; xAtMaxU = v.x; }
          if (v0 < minV) { minV = v0; zAtMinV = v.z; }
          if (v0 > maxV) { maxV = v0; zAtMaxV = v.z; }
        }
      }
      if (m && m.map && m.map.image && Uv && Math.abs(xAtMaxU - xAtMinU) > 10 && Math.abs(zAtMaxV - zAtMinV) > 10) {
        try {
          const img = m.map.image;
          mapW = img.width || 0; mapH = img.height || 0;
          if (mapW > 0 && mapH > 0) {
            const c2d = document.createElement('canvas');
            c2d.width = mapW; c2d.height = mapH;
            const g2d = c2d.getContext('2d');
            g2d.drawImage(img, 0, 0);
            mapData = g2d.getImageData(0, 0, mapW, mapH).data;
            mapFlipY = !!m.map.flipY;
            uvAx = (maxU - minU) / (xAtMaxU - xAtMinU);
            uvBx = minU - uvAx * xAtMinU;
            uvAz = (maxV - minV) / (zAtMaxV - zAtMinV);
            uvBz = minV - uvAz * zAtMinV;
            hasMapSampler = true;
          }
        } catch (e) {}
      }
      if (Cc) {
        vCol = Cc;
        vMap = new Map();
        const cell = 32;
        const stride = Math.max(1, Math.floor(P.count / 18000));
        for (let i = 0; i < P.count; i += stride) {
          const k = Math.floor(vPos[i * 3] / cell) + ',' + Math.floor(vPos[i * 3 + 2] / cell);
          let a = vMap.get(k);
          if (!a) vMap.set(k, a = []);
          if (a.length < 6) a.push(i);
        }
      }
    }
  }

  function sampleCol(x, z) {
    if (typeof window.__btSampleCol === 'function') {
      const c = window.__btSampleCol(x, z);
      if (Array.isArray(c) && c.length >= 3) return c;
    }
    if (hasMapSampler && mapData) {
      let u = uvAx * x + uvBx;
      let v = uvAz * z + uvBz;
      u = Math.max(0, Math.min(1, u));
      v = Math.max(0, Math.min(1, mapFlipY ? (1 - v) : v));
      const fx = u * (mapW - 1), fy = v * (mapH - 1);
      const ix = Math.min(mapW - 2, Math.max(0, Math.floor(fx))), iy = Math.min(mapH - 2, Math.max(0, Math.floor(fy)));
      const tx = fx - ix, ty = fy - iy;
      const o00 = (iy * mapW + ix) * 4, o10 = o00 + 4, o01 = o00 + mapW * 4, o11 = o01 + 4;
      const out = [0, 0, 0];
      for (let ch = 0; ch < 3; ch++) {
        const s00 = mapData[o00 + ch] / 255, s10 = mapData[o10 + ch] / 255;
        const s01 = mapData[o01 + ch] / 255, s11 = mapData[o11 + ch] / 255;
        const srgb = (s00 * (1 - tx) + s10 * tx) * (1 - ty) + (s01 * (1 - tx) + s11 * tx) * ty;
        out[ch] = Math.max(0.015, Math.min(1.0, Math.pow(srgb, 2.2) * baseCol[ch]));
      }
      return out;
    }
    if (!vMap || !vCol) return baseCol;
    const qx = Math.max(gMinX + 8, Math.min(gMaxX - 8, x));
    const qz = Math.max(gMinZ + 8, Math.min(gMaxZ - 8, z));
    const cell = 32;
    const ix = Math.floor(qx / cell), iz = Math.floor(qz / cell);
    let bestI = -1, bestD = 1e18;
    for (let r = 0; r <= 3 && bestI < 0; r++) {
      for (let dx = -r; dx <= r; dx++) {
        for (let dz = -r; dz <= r; dz++) {
          const arr = vMap.get((ix + dx) + ',' + (iz + dz));
          if (!arr) continue;
          for (const idx of arr) {
            const ex = vPos[idx * 3] - qx, ez = vPos[idx * 3 + 2] - qz;
            const d = ex * ex + ez * ez;
            if (d < bestD) { bestD = d; bestI = idx; }
          }
        }
      }
    }
    if (bestI >= 0) {
      return [
        Math.max(0.02, Math.min(1.0, vCol.getX(bestI) * baseCol[0])),
        Math.max(0.02, Math.min(1.0, vCol.getY(bestI) * baseCol[1])),
        Math.max(0.02, Math.min(1.0, vCol.getZ(bestI) * baseCol[2]))
      ];
    }
    return baseCol;
  }

  const fastH = (typeof BIO !== 'undefined' && BIO && typeof BIO.terrainH === 'function')
    || (typeof terrainH === 'function')
    || (typeof H === 'function');
  // Exact partition-of-unity 3x3 binomial kernel [-8, 0, +8] on the 16 m grid (uniform 8 m effective sampling!)
  const kOff = [-8.0, 0.0, 8.0];
  const kWt = [1, 2, 1];
  function evalHClamped(px, pz) {
    let hv = getH(px, pz);
    if (!Number.isFinite(hv)) {
      const qx = Math.max(gMinX + 4, Math.min(gMaxX - 4, px));
      const qz = Math.max(gMinZ + 4, Math.min(gMaxZ - 4, pz));
      hv = getH(qx, qz);
    }
    return Number.isFinite(hv) ? hv : 0;
  }

  for (let j = 0; j < nz; j++) {
    const z = z0 + j * step;
    for (let i = 0; i < nx; i++) {
      const x = x0 + i * step;
      const s = j * nx + i;
      let h = 0;
      if (fastH) {
        let hSum = 0, wSum = 0;
        for (let kz = 0; kz < 3; kz++) {
          const wz = kWt[kz], zz = z + kOff[kz];
          for (let kx = 0; kx < 3; kx++) {
            const ww = wz * kWt[kx];
            hSum += evalHClamped(x + kOff[kx], zz) * ww;
            wSum += ww;
          }
        }
        h = hSum / wSum;
      } else {
        h = evalHClamped(x, z);
      }
      H[s] = h;
      const w = getW(x, z);
      const hPoint = fastH ? evalHClamped(x, z) : h;
      if (Number.isFinite(w) && w > Math.min(h, hPoint) + 0.05) {
        W[s] = w;
        wetCount++;
      } else {
        W[s] = -1e9;
      }
      const c0 = sampleCol(x, z);
      const c1 = sampleCol(x - 9, z - 9), c2 = sampleCol(x + 9, z - 9), c3 = sampleCol(x - 9, z + 9), c4 = sampleCol(x + 9, z + 9);
      const cr = 0.4 * c0[0] + 0.15 * (c1[0] + c2[0] + c3[0] + c4[0]);
      const cg = 0.4 * c0[1] + 0.15 * (c1[1] + c2[1] + c3[1] + c4[1]);
      const cb = 0.4 * c0[2] + 0.15 * (c1[2] + c2[2] + c3[2] + c4[2]);
      C[s * 3] = Math.round(Math.max(0, Math.min(1, cr)) * 255);
      C[s * 3 + 1] = Math.round(Math.max(0, Math.min(1, cg)) * 255);
      C[s * 3 + 2] = Math.round(Math.max(0, Math.min(1, cb)) * 255);
    }
  }

  const encBytes = u8 => {
    let s = '';
    for (let i = 0; i < u8.length; i += 0x8000) {
      s += String.fromCharCode.apply(null, u8.subarray(i, i + 0x8000));
    }
    return btoa(s);
  };
  return {
    format: 'krator-far-terrain',
    x0, z0, step, nx, nz,
    hole_box: box,
    heights: { type: 'Float32Array', n: H.length, b64: encBytes(new Uint8Array(H.buffer)) },
    water: wetCount > 0 ? { type: 'Float32Array', n: W.length, b64: encBytes(new Uint8Array(W.buffer)) } : null,
    colour_rgb8: { type: 'Uint8Array', n: C.length, b64: encBytes(C) },
    wet_cells: wetCount
  };
}"""


def _find_pack_dir(pname: str, html_abs: str, families: set[str]) -> str | None:
    src = harness._pack_dir(pname, html_abs, families)
    if src:
        return src
    import glob
    pack_aliases = {
        "savannarim": "abyssal-savannah",
        "kguilin": "k-guilin",
    }
    pname_alt = pack_aliases.get(pname, pname)
    pname_norm = pname.replace("-", "")
    pname_alt_norm = pname_alt.replace("-", "")
    candidate_pjs = sorted(
        set(
            glob.glob(os.path.join(ROOT, "biomes", "**", "tex", "pack.json"), recursive=True)
            + glob.glob(os.path.join(ROOT, "kits", "**", "tex", "pack.json"), recursive=True)
        )
    )
    for pj in candidate_pjs:
        parent_folder = os.path.basename(os.path.dirname(os.path.dirname(pj)))
        parent_norm = parent_folder.replace("-", "")
        with open(pj, encoding="utf-8") as fh:
            doc = json.load(fh)
        b_val = str(doc.get("build", ""))
        b_norm = b_val.replace("-", "")
        name_match = (
            b_val in (pname, pname_alt)
            or b_val.endswith("-" + pname)
            or b_norm in (pname_norm, pname_alt_norm)
            or parent_folder in (pname, pname_alt)
            or parent_norm in (pname_norm, pname_alt_norm)
            or parent_folder.startswith(pname + "-")
            or parent_folder.startswith(pname_alt + "-")
        )
        if name_match and (not families or families <= set(doc.get("families", {}))):
            return os.path.dirname(pj)
    return None


def _link_or_copy(src: str, dst: str) -> None:
    if os.path.exists(dst):
        os.remove(dst)
    try:
        os.link(src, dst)
    except OSError:
        shutil.copyfile(src, dst)


def _pack_float32(vals: list[float]) -> dict[str, Any]:
    raw = struct.pack("<%df" % len(vals), *vals)
    return {"type": "Float32Array", "n": len(vals), "b64": base64.b64encode(raw).decode("ascii")}


def _pack_u8(vals: bytes) -> dict[str, Any]:
    return {"type": "Uint8Array", "n": len(vals), "b64": base64.b64encode(vals).decode("ascii")}


def _fbm2(x: float, z: float, seed: int) -> float:
    """Deterministic multi-octave value-gradient noise in [-1, 1] for Stalker Gate synthesis."""
    def h2(ix: int, iz: int, s: int) -> float:
        n = (ix * 374761393 + iz * 668265263 + s * 1442695041) & 0xFFFFFFFF
        n = ((n ^ (n >> 13)) * 1274126177) & 0xFFFFFFFF
        return ((n ^ (n >> 16)) & 0xFFFFFF) / float(0x800000) - 1.0

    def vnoise(px: float, pz: float, s: int) -> float:
        ix = math.floor(px)
        iz = math.floor(pz)
        fx = px - ix
        fz = pz - iz
        ux = fx * fx * (3.0 - 2.0 * fx)
        uz = fz * fz * (3.0 - 2.0 * fz)
        a = h2(ix, iz, s)
        b = h2(ix + 1, iz, s)
        c = h2(ix, iz + 1, s)
        d = h2(ix + 1, iz + 1, s)
        return a + (b - a) * ux + (c - a) * uz + (a - b - c + d) * ux * uz

    amp = 0.52
    freq = 1.0
    acc = 0.0
    norm = 0.0
    for octv in range(5):
        acc += amp * vnoise(x * freq, z * freq, seed + octv * 97)
        norm += amp
        amp *= 0.5
        freq *= 2.07
    return acc / norm


def _build_stalker_gate_station(station: dict[str, Any], out_dir: str) -> dict[str, Any]:
    """Synthesize a compliant krator-world + far_terrain.json for Stalker Range / Gate's 4 stations
    from biomes/stalker-gate/PLAN.md tectonic profiles (Snaky Defiles, Gatehouse X-pass, Lake Vapora, North Col)."""
    os.makedirs(out_dir, exist_ok=True)
    kind = str(station["synthetic"])
    half = 240.0
    step = 4.0
    box = [-half, -half, half, half]

    def eval_hw_col(x: float, z: float) -> tuple[float, float, tuple[float, float, float]]:
        n_macro = _fbm2(x * 0.0014, z * 0.0014, 411)
        n_med = _fbm2(x * 0.0065, z * 0.0065, 823)
        n_fine = _fbm2(x * 0.028, z * 0.028, 1297)
        # Ridged mountain crag & couloir terms for sharp Stalker Horst buttresses
        ridge_a = 1.0 - abs(_fbm2(x * 0.0052 + 1.7, z * 0.0052 - 2.3, 1777))
        ridge_b = 1.0 - abs(_fbm2(x * 0.0145 - 3.1, z * 0.0145 + 0.9, 2311))
        crag_rib = (ridge_a ** 2.2) * 34.0 + (ridge_b ** 2.6) * 13.0 - 11.0
        couloir = max(0.0, 1.0 - abs(_fbm2(x * 0.0085 + z * 0.0022, z * 0.0085 - x * 0.0022, 2903)) * 3.2)

        if kind == "defiles":
            # 85 m wide strike-slip canyon floor at +1480 m meandering E-W between sheer stepped fault breccia walls
            meander = 52.0 * math.sin(x * 0.0055) + 22.0 * math.cos(x * 0.013 + 0.8)
            dist = abs(z - meander)
            floor_h = 1480.0 + x * 0.012 + n_fine * 0.85
            wall_t = max(0.0, dist - 42.0)
            rise = 0.0
            if wall_t > 0.0:
                u = min(1.0, wall_t / 130.0)
                talus_toe = min(18.0, wall_t * 0.42) * (0.65 + 0.35 * couloir)
                steep = (u * u * (3.0 - 2.0 * u)) * 305.0 + max(0.0, wall_t - 130.0) * 0.64
                bench = -12.0 * math.sin(steep * 0.072)
                crag_w = min(1.0, wall_t / 55.0)
                rise = steep + bench + talus_toe + crag_rib * crag_w - couloir * 16.0 * crag_w + n_med * 11.0 + n_fine * 2.8
            h = floor_h + rise
            brook_d = abs(z - (meander - 8.0 * math.sin(x * 0.019)))
            if brook_d < 8.5 and wall_t <= 0.0:
                h -= (1.0 - (brook_d / 8.5) ** 2) * 1.45
            w = 1480.0 + x * 0.012 - 0.35 if brook_d < 12.0 and wall_t <= 0.0 else -1e9
            if w > h:
                col = (0.12, 0.17, 0.16)
            elif rise < 6.0:
                grass_k = max(0.0, min(1.0, 0.55 + 0.35 * n_med))
                col = (0.20 * (1 - grass_k) + 0.11 * grass_k, 0.18 * (1 - grass_k) + 0.21 * grass_k, 0.14 * (1 - grass_k) + 0.09 * grass_k)
            elif rise > 360.0 + 35.0 * n_med:
                col = (0.58 + 0.08 * n_fine, 0.60 + 0.08 * n_fine, 0.64 + 0.07 * n_fine)
            else:
                strata = 0.5 + 0.5 * math.sin(h * 0.14 + n_med * 1.6)
                col = (0.18 + 0.06 * strata, 0.16 + 0.05 * strata, 0.15 + 0.04 * strata)
            return h, w, col

        if kind == "gatehouse":
            # Tectonic four-way fault intersection (+1520 m): W-E main fault crossed by NE-SW conjugate corridor
            d_we = abs(z - 24.0 * math.sin(x * 0.004))
            d_nesw = abs((x * 0.68 - z * 0.73) - 18.0 * math.cos((x + z) * 0.004))
            corridor = min(d_we, d_nesw * 1.08)
            junction_bowl = math.hypot(x * 0.85, z * 0.95)
            open_r = max(0.0, min(corridor - 58.0, junction_bowl - 155.0))
            base_h = 1520.0 + n_med * 3.0 + n_fine * 0.85
            pond_d = math.hypot(x + 28.0, z + 22.0)
            if pond_d < 46.0:
                base_h -= (1.0 - (pond_d / 46.0) ** 2) * 3.4
            crag_w = min(1.0, open_r / 70.0)
            scarp = (min(1.0, open_r / 145.0) ** 1.42) * 285.0 + max(0.0, open_r - 145.0) * 0.60
            h = base_h + scarp + crag_rib * crag_w - couloir * 18.0 * crag_w + (n_macro * 22.0 if open_r > 20.0 else 0.0)
            w = 1519.1 if pond_d < 50.0 else -1e9
            if w > h:
                col = (0.10, 0.18, 0.19)
            elif scarp < 12.0:
                gk = max(0.0, min(1.0, 0.62 + 0.30 * n_med))
                col = (0.18 * (1 - gk) + 0.10 * gk, 0.17 * (1 - gk) + 0.22 * gk, 0.13 * (1 - gk) + 0.08 * gk)
            elif scarp > 360.0 + 35.0 * n_med:
                col = (0.58 + 0.08 * n_fine, 0.60 + 0.08 * n_fine, 0.64 + 0.07 * n_fine)
            else:
                st = 0.5 + 0.5 * math.sin(h * 0.11 + n_fine * 1.4)
                col = (0.19 + 0.06 * st, 0.17 + 0.05 * st, 0.16 + 0.04 * st)
            return h, w, col

        if kind == "vapora":
            # Lake Vapora (+1910 m): warm geothermal pull-apart caldera basin ringed by craggy Stalker Range walls
            rx = x + 22.0 * n_med
            rz = z * 1.12 - 18.0 * n_macro
            r = math.hypot(rx, rz)
            lake_lvl = 1910.0
            if r < 118.0:
                u = r / 118.0
                h = lake_lvl - 6.5 * (1.0 - u * u) + n_fine * 0.35
            elif r < 235.0:
                u = (r - 118.0) / 117.0
                terrace = 0.85 * math.floor(u * 5.0) + 14.5 * (u ** 1.35)
                h = lake_lvl + 0.45 + terrace + n_med * 2.2 + n_fine * 0.6
            else:
                u = r - 235.0
                crag_w = min(1.0, u / 85.0)
                h = (
                    lake_lvl
                    + 16.0
                    + (min(1.0, u / 245.0) ** 1.35) * 275.0
                    + max(0.0, u - 245.0) * 0.56
                    + crag_rib * 1.15 * crag_w
                    - couloir * 20.0 * crag_w
                    + n_macro * 26.0
                    + n_med * 6.0
                )
            w = lake_lvl if r < 145.0 else -1e9
            if w > h:
                col = (0.07, 0.22, 0.24)
            elif r < 144.0:
                col = (0.40 + 0.06 * n_fine, 0.36 + 0.05 * n_fine, 0.28 + 0.04 * n_fine)
            elif r < 255.0:
                col = (0.11, 0.23 + 0.04 * n_med, 0.10)
            elif h > lake_lvl + 285.0 + 30.0 * n_med:
                col = (0.60 + 0.08 * n_fine, 0.62 + 0.08 * n_fine, 0.66 + 0.07 * n_fine)
            else:
                st = 0.5 + 0.5 * math.sin(h * 0.10 + n_med * 1.5)
                col = (0.18 + 0.06 * st, 0.16 + 0.05 * st, 0.15 + 0.04 * st)
            return h, w, col

        # north-col: +2460 m high saddle & Gate Tarn beneath sheer rime-capped Stalker Horst ramparts
        tarn_d = math.hypot((x - 36.0) * 0.9, (z + 18.0) * 1.15)
        wall_east = max(0.0, x - 115.0)
        wall_west = max(0.0, -x - 135.0)
        wall_north = max(0.0, -z - 125.0)
        rampart = (
            (min(1.0, wall_east / 210.0) ** 1.38) * 310.0
            + max(0.0, wall_east - 210.0) * 0.62
            + (min(1.0, wall_west / 230.0) ** 1.42) * 265.0
            + max(0.0, wall_west - 230.0) * 0.54
            + (min(1.0, wall_north / 260.0) ** 1.5) * 190.0
        )
        crag_w = min(1.0, max(wall_east, wall_west, wall_north) / 70.0)
        h = 2462.0 + rampart + crag_rib * 1.25 * crag_w - couloir * 22.0 * crag_w + n_macro * 24.0 + n_med * 5.5 + n_fine * 1.2
        if tarn_d < 62.0:
            h = min(h, 2460.0 - 4.4 * (1.0 - (tarn_d / 62.0) ** 2) + n_fine * 0.3)
        elif tarn_d < 115.0:
            u = (tarn_d - 62.0) / 53.0
            h = (2460.5 + 4.2 * u) * (1.0 - u) + h * u
        w = 2460.0 if tarn_d < 68.0 else -1e9
        if w > h:
            col = (0.08, 0.17, 0.23)
        elif h < 2476.0:
            col = (0.15 + 0.04 * n_med, 0.20 + 0.04 * n_med, 0.11)
        elif h > 2665.0 + 28.0 * n_med:
            col = (0.62 + 0.08 * n_fine, 0.64 + 0.08 * n_fine, 0.68 + 0.07 * n_fine)
        else:
            st = 0.5 + 0.5 * math.sin(h * 0.11 + n_med * 1.5)
            col = (0.19 + 0.05 * st, 0.17 + 0.05 * st, 0.16 + 0.04 * st)
        return h, w, col

    # Core grid ([-240..240], step 4 m -> 121 x 121)
    nx = int(round((box[2] - box[0]) / step)) + 1
    nz = nx
    heights: list[float] = []
    waters: list[float] = []
    uvs: list[float] = []
    cols: list[float] = []
    wet_any = False
    for j in range(nz):
        z = box[1] + j * step
        for i in range(nx):
            x = box[0] + i * step
            h, w, c = eval_hw_col(x, z)
            heights.append(h)
            waters.append(w)
            if w > h + 0.02:
                wet_any = True
            uvs.extend([i / float(nx - 1), j / float(nz - 1)])
            cols.extend([c[0], c[1], c[2]])

    # Choose scenic hero camera & views
    hero_specs = {
        "defiles": [(-92.0, 26.0, 48.0, -2.0, "Defile Floor & Sheer Walls"), (64.0, -18.0, -70.0, 12.0, "East Bend & Brook")],
        "gatehouse": [(-84.0, 58.0, -18.0, -16.0, "Four-Way Pass & Spring Tarn"), (76.0, -64.0, -12.0, 10.0, "Conjugate Fault Scarp")],
        "vapora": [(-148.0, 74.0, -18.0, -12.0, "Lake Vapora Sinter Shore"), (136.0, -82.0, 0.0, 0.0, "East Caldera Grove")],
        "north-col": [(-54.0, 72.0, 34.0, -16.0, "Gate Tarn & Stalker Rampart"), (92.0, -68.0, -20.0, 24.0, "North Col Crest")],
    }[kind]
    views: list[dict[str, Any]] = []
    for ex, ez, tx, tz, vname in hero_specs:
        eh, ew, _ = eval_hw_col(ex, ez)
        th, tw, _ = eval_hw_col(tx, tz)
        es = max(eh, ew)
        ts = max(th, tw)
        views.append({
            "name": vname,
            "pos": [round(ex, 1), round(es + 8.5, 1), round(ez, 1)],
            "target": [round(tx, 1), round(ts + 2.5, 1), round(tz, 1)],
            "agl": 8.5,
            "wet": False,
        })
    hero = views[0]

    world_doc: dict[str, Any] = {
        "format": "krator-world",
        "version": 1,
        "build": "stalker-gate-" + kind,
        "box": box,
        "origin": [0.0, 0.0, 0.0],
        "convention": {
            "units": "m",
            "up": "+Y",
            "lod": {"cell": 1200},
            "colours": {"materials": "linear", "stage": "linear"},
        },
        "sections": {
            "terrain": {"status": "ok"},
            "stage": {"status": "ok"},
            "items": {"status": "empty"},
            "buckets": {"status": "empty"},
        },
        "errors": [],
        "stats": {"items": 0, "instances": 0, "buckets": 0, "triangles": 0, "materials": 0, "textures": 0, "records": 0},
        "textures": [],
        "materials": [],
        "items": [],
        "buckets": [],
        "terrain": {
            "grid": {
                "x0": box[0],
                "z0": box[1],
                "step": step,
                "nx": nx,
                "nz": nz,
                "heights": _pack_float32(heights),
                "water": _pack_float32(waters) if wet_any else None,
            }
        },
        "stage": {
            "format": "krator-stage",
            "version": 1,
            "renderer": {"toneMapping": "ACESFilmic", "exposure": 1.0, "output": "sRGB"},
            "lights": {
                "directional": [{"dir": [-0.52, -0.68, -0.51], "colour": "#fff3dc", "intensity": 2.4, "shadow": True}],
                "hemisphere": [{"sky": "#8db7e8", "ground": "#4b4134", "intensity": 0.65}],
                "ambient": [],
                "points": 0,
            },
            "fog": {"type": "exp2", "colour": "#b8cadc", "density": 0.00018},
            "background": "#8cb4de",
            "environment": None,
            "scenes": 1,
            "sky": None,
            "ground": {
                "x0": box[0],
                "z0": box[1],
                "step": step,
                "nx": nx,
                "nz": nz,
                "uv": _pack_float32(uvs),
                "colour": _pack_float32(cols),
                "rays": "9/9",
                "mesh": "stalker_gate_terrain",
                "material": {
                    "type": "MeshStandardMaterial",
                    "colour": "#ffffff",
                    "map": None,
                    "repeat": [1, 1],
                    "offset": [0, 0],
                    "flipY": True,
                    "vertexColours": True,
                    "roughness": 0.92,
                    "hooked": False,
                },
            },
        },
    }

    # Far terrain ([-2240..2240], step 32 m -> 141 x 141)
    f_step = 32.0
    f_half = 2240.0
    f_nx = int(round((f_half * 2.0) / f_step)) + 1
    f_nz = f_nx
    f_h: list[float] = []
    f_w: list[float] = []
    f_c = bytearray(f_nx * f_nz * 3)
    f_wet = 0
    for j in range(f_nz):
        z = -f_half + j * f_step
        for i in range(f_nx):
            x = -f_half + i * f_step
            h, w, c = eval_hw_col(x, z)
            f_h.append(h)
            if w > h + 0.05:
                f_w.append(w)
                f_wet += 1
            else:
                f_w.append(-1e9)
            o = (j * f_nx + i) * 3
            f_c[o] = int(max(0.0, min(1.0, c[0])) * 255.0)
            f_c[o + 1] = int(max(0.0, min(1.0, c[1])) * 255.0)
            f_c[o + 2] = int(max(0.0, min(1.0, c[2])) * 255.0)

    far_doc = {
        "format": "krator-far-terrain",
        "x0": -f_half,
        "z0": -f_half,
        "step": f_step,
        "nx": f_nx,
        "nz": f_nz,
        "hole_box": box,
        "heights": _pack_float32(f_h),
        "water": _pack_float32(f_w) if f_wet > 0 else None,
        "colour_rgb8": _pack_u8(bytes(f_c)),
        "wet_cells": f_wet,
    }

    with open(os.path.join(out_dir, "world.json"), "w", encoding="utf-8", newline="\n") as fh:
        json.dump(world_doc, fh, separators=(",", ":"))
    with open(os.path.join(out_dir, "far_terrain.json"), "w", encoding="utf-8", newline="\n") as fh:
        json.dump(far_doc, fh, separators=(",", ":"))
    meta_doc = {
        "station": station["id"],
        "source": "biomes/stalker-gate/PLAN.md (synthesized tectonic station)",
        "box": box,
        "hero_view": hero,
        "views": views,
        "exported": time.strftime("%Y-%m-%d"),
    }
    with open(os.path.join(out_dir, "station_meta.json"), "w", encoding="utf-8", newline="\n") as fh:
        json.dump(meta_doc, fh, indent=2)
    return {"box": box, "hero_view": hero, "views": views, "stats": world_doc["stats"]}



def _sm01(e0: float, e1: float, x: float) -> float:
    if abs(e1 - e0) < 1e-9:
        return 1.0 if x >= e1 else 0.0
    t = max(0.0, min(1.0, (x - e0) / (e1 - e0)))
    return t * t * (3.0 - 2.0 * t)


def _lerp3(a: tuple[float, float, float], b: tuple[float, float, float], t: float) -> tuple[float, float, float]:
    k = max(0.0, min(1.0, t))
    return (a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k, a[2] + (b[2] - a[2]) * k)


def _terrace_step(g: float, base_y: float, rise: float, riser_frac: float, bund: float, wob: float) -> tuple[float, float]:
    """Exact KRELIEF.terraces contour stepper returning (height, tread_weight)."""
    u = (g - base_y - wob) / rise
    k = math.floor(u)
    f = u - k
    y_ter = base_y + wob + rise * (k + _sm01(1.0 - riser_frac, 1.0, f) + 0.5 * (1.0 - riser_frac))
    lip = math.exp(-(((f - (1.0 - riser_frac * 0.85)) / 0.065) ** 2))
    y_ter += bund * lip
    tread_w = _sm01(0.04, 0.14, f) * (1.0 - _sm01(1.0 - riser_frac - 0.10, 1.0 - riser_frac, f))
    return y_ter, tread_w


def _quilez_amphitheatre_sd(u: float, perp: float, w_outer: float, r_bowl: float, head_len: float) -> float:
    """Quilez uneven-capsule distance (`38c-core-landforms.js` `scHead`) for pinching chasm & spring-sapped box-canyon heads."""
    b = max(-0.98, min(0.98, (w_outer - r_bowl) / max(head_len, 1.0)))
    c = math.sqrt(max(1e-6, 1.0 - b * b))
    py = head_len - u
    kk = -b * perp + c * py
    if kk < 0.0:
        return math.hypot(perp, py) - w_outer
    if kk > c * head_len:
        return math.hypot(perp, py - head_len) - r_bowl
    return perp * c + py * b - w_outer


def _build_tectonic_basin_station(biome: dict[str, Any], station: dict[str, Any], out_dir: str) -> dict[str, Any]:
    """Synthesize high-resolution (2.0 m core + 32 m FarTerrain) krator-world stations for the 5 native Godot
    Tectonic Basin stations:
      - slabfields/siphon-breach (`slab_siphon_breach`, Planned Station 4: fault-cleaved maar + travertine dam + Ostrukh Riba)
      - slabfields/warp-head (`slab_warp_head`, Planned Station 5: pinching Loom warp amphitheatre + living cables + silicified needles)
      - slabfields/relay-corridor (`slab_relay_corridor`: en-echelon KRELIEF.relay tilted basalt ramps + Yuni qanat homestead)
      - loom-chasms/spindle-fan (`loom_spindle_fan`: piedmont loess bajada + contour canal + monocline living-cable slot head)
      - siphon-pits/gjar-siphon-hinge (`siphon_gjar_hinge`: Singing Gjar tension fissure -> cryomagmatic maar pit-chain + roper homestead)"""
    os.makedirs(out_dir, exist_ok=True)
    kind = str(station["synthetic"])
    half = 320.0
    step = 2.0
    box = [-half, -half, half, half]

    def eval_hw_col(x: float, z: float) -> tuple[float, float, tuple[float, float, float]]:
        n_mac = _fbm2(x * 0.0012, z * 0.0012, 5101)
        n_med = _fbm2(x * 0.0062, z * 0.0062, 5209)
        n_fin = _fbm2(x * 0.026, z * 0.026, 5303)
        n_mic = _fbm2(x * 0.075, z * 0.075, 5407)

        if kind == "slab_siphon_breach":
            # SLABFIELDS STATION 4 — THE SIPHON-BREACH (5.1 px 1584,1340; lake +2,040 m; travertine sill +2,050.5 m; Ostrukh Riba south)
            plain = 2058.0 - 0.006 * z + 7.5 * n_mac + 2.4 * n_med + 0.6 * n_fin
            # SSE horizon: The Leaner's 1,250 m NNW-facing tilted flood-basalt slab rising beyond z > +1080 m!
            lean_d = (0.50 * x + 0.866 * z) - 1180.0 - 140.0 * ((0.866 * x - 0.50 * z) / 1400.0) ** 2
            if lean_d > -120.0:
                if lean_d < 360.0:
                    sh = _sm01(-120.0, 360.0, lean_d) ** 1.35
                    spur = 28.0 * math.sin((0.866 * x - 0.50 * z) * 0.014 + n_med)
                    plain += (760.0 + spur) * sh
                else:
                    plain += 760.0 - 0.1175 * (lean_d - 360.0) + 18.0 * n_med

            # Horseshoe phreatomagmatic maar-diatreme centered at (18, 12), r_bowl = 152 m, tuff rampart crest ~ +2,185 m
            dx = x - 18.0 + 16.0 * n_med
            dz = z - 12.0 + 16.0 * _fbm2(x * 0.007 + 3.1, z * 0.007, 5501)
            r = math.hypot(dx, dz)
            r_maar = 195.0
            rn = r / r_maar

            # Northern Loom normal-fault breach corridor (z < -60, strike x ~ -0.14 * z)
            f_perp = abs(x - (-0.14 * z + 14.0) + 11.0 * n_med)
            n_breach = _sm01(-40.0, -145.0, z) * (1.0 - _sm01(48.0, 108.0, f_perp))
            # Southern Ostrukh Riba spillway notch (z > +115, channel winding around x ~ -26)
            sp_perp = abs(x - (-26.0 + 18.0 * math.sin(max(0.0, z - 120.0) * 0.011)))
            s_spill = _sm01(95.0, 165.0, z) * (1.0 - _sm01(11.0, 38.0, sp_perp))

            # Crescentic bedded tuff ring around W / S / E (cleaved on N by Loom fault & notched S by spillway)
            ring_env = math.exp(-(((rn - 1.18) / 0.34) ** 2)) * (1.0 - 0.92 * n_breach) * (1.0 - 0.84 * s_spill)
            h = plain + 118.0 * ring_env

            # Stepped maar crater bowl dropping to +2,026 m subaqueous diatreme floor (water at +2,040.0 m)
            if rn < 1.24:
                wall_k = _sm01(0.56, 1.18, rn) ** 1.45
                bench_step = -5.5 * math.sin(wall_k * math.pi * 3.0) * _sm01(0.62, 0.85, rn) * (1.0 - _sm01(1.02, 1.16, rn))
                y_bowl = 2027.0 + (h - 2027.0) * wall_k + bench_step
                h = y_bowl * (1.0 - _sm01(1.12, 1.24, rn)) + h * _sm01(1.12, 1.24, rn)

            # Relict dry northern fault gorge dropping north of the travertine sill toward Loom Chasms
            if z < -155.0 and n_breach > 0.02:
                gorge_drop = (42.0 + 0.085 * min(1600.0, -155.0 - z)) * n_breach
                h -= gorge_drop

            # +2,050.5 m White Travertine Sill Dam sealing the northern breach throat (z in [-205..-120])!
            sill_along = math.exp(-(((z + 156.0) / 34.0) ** 2))
            sill_across = 1.0 - _sm01(54.0, 96.0, f_perp)
            sill_w = sill_along * sill_across
            trav_mask = 0.0
            if sill_w > 0.02:
                sill_raw = 2036.0 + 15.2 * sill_w + 0.9 * n_fin
                sill_ter, _ = _terrace_step(sill_raw, 2036.0, 0.85, 0.22, 0.16, 0.12 * n_fin)
                if sill_ter > h - 1.0:
                    trav_mask = _sm01(0.15, 0.55, sill_w)
                    h = h * (1.0 - _sm01(0.05, 0.35, sill_w)) + max(h, sill_ter) * _sm01(0.05, 0.35, sill_w)

            # Warm SW Yuni Oasis Homestead & maar-yam/grain terraced bench (x in [-235..-88], z in [-55..+165])
            bench_w = (1.0 - _sm01(95.0, 145.0, math.hypot((x + 156.0) * 0.95, (z - 48.0) * 0.72)))
            crop_tread = 0.0
            if bench_w > 0.04:
                target_b = 2045.5 + 0.085 * max(0.0, -98.0 - x) + 0.025 * abs(z - 42.0)
                ter_b, tw_b = _terrace_step(target_b, 2044.0, 1.35, 0.20, 0.20, 0.18 * n_med)
                # Level homestead courtyard pad at (-152, +32)
                pad_d = math.hypot(x + 152.0, z - 32.0)
                pad_k = 1.0 - _sm01(24.0, 38.0, pad_d)
                ter_b = ter_b * (1.0 - pad_k) + 2049.2 * pad_k
                crop_tread = tw_b * (1.0 - pad_k) * bench_w
                h = h * (1.0 - bench_w * 0.88) + ter_b * (bench_w * 0.88)

            # Southern Ostrukh Riba spillway channel bed (+2,038.3 m falling gently south)
            w = -1e9
            if z > 110.0 and sp_perp < 28.0:
                sp_bed = 2038.4 - 0.008 * max(0.0, z - 140.0) + 1.8 * ((sp_perp / 14.0) ** 2)
                ch_k = (1.0 - _sm01(9.0, 24.0, sp_perp)) * _sm01(110.0, 145.0, z)
                h = h * (1.0 - ch_k) + min(h, sp_bed) * ch_k
                if sp_perp < 13.5:
                    w = 2039.6 - 0.008 * max(0.0, z - 140.0)

            # Maar warm oasis lake water at +2,040.0 m inside crater bowl south of travertine sill
            if rn < 1.05 and z > -152.0:
                w = max(w, 2040.0)

            # Linear ground colours: white-cream travertine sill, warm golden-olive oasis turf/crops, bedded maar tuff, basalt Leaner
            c_loess = _lerp3((0.22, 0.19, 0.13), (0.14, 0.21, 0.09), _sm01(2068.0, 2043.0, h))
            if crop_tread > 0.35:
                fid = int(math.floor((h - 2044.0) / 1.35)) % 4
                c_crop = [(0.30, 0.24, 0.09), (0.13, 0.24, 0.09), (0.20, 0.16, 0.24), (0.16, 0.23, 0.11)][fid]
                c_loess = _lerp3(c_loess, c_crop, crop_tread * 0.78)
            if ring_env > 0.18:
                tuff_band = 0.5 + 0.5 * math.sin(h * 0.32 + n_med * 2.4)
                c_tuff = _lerp3((0.16, 0.14, 0.12), (0.31, 0.27, 0.20), tuff_band)
                c_loess = _lerp3(c_loess, c_tuff, _sm01(0.18, 0.65, ring_env) * 0.82)
            if trav_mask > 0.05:
                c_trav = _lerp3((0.46, 0.41, 0.31), (0.64, 0.60, 0.50), 0.5 + 0.5 * math.sin(h * 2.8))
                c_loess = _lerp3(c_loess, c_trav, trav_mask * 0.92)
            if h > 2260.0:
                c_loess = _lerp3(c_loess, (0.09, 0.085, 0.082), _sm01(2260.0, 2380.0, h))
            return h, w, c_loess

        if kind == "slab_warp_head":
            # SLABFIELDS STATION 5 — THE WARP HEAD (5.1 px 1702,1340; +2,080 m Lower Basalt Bench; +1,870 m chasm amphitheatre)
            bench = 2080.0 + 0.008 * z + 5.5 * n_mac + 2.0 * n_med + 0.55 * n_fin
            # Far south horizon (z > +1320 m): The Anvil's towering +2,000 m N-facing flood-basalt thrust wall!
            anv_d = z - (1340.0 + 160.0 * (x / 1600.0) ** 2)
            if anv_d > -110.0:
                if anv_d < 420.0:
                    bench += 980.0 * (_sm01(-110.0, 420.0, anv_d) ** 1.32)
                else:
                    bench += 980.0 - 0.123 * (anv_d - 420.0) + 16.0 * n_med

            # Western silicified loess-and-tuff fault terrace (x < -118 m) hosting Kasha-Katuwe tent-rock needles
            w_fault = _sm01(-105.0, -165.0, x + 18.0 * n_med)
            bench += 18.0 * w_fault

            # Southernmost Loom warp chasm along NNE-SSW strike x_c(z) = -0.16 * z, pinching at amphitheatre head z_tip = +148 m!
            z_tip = 148.0
            x_axis = -0.16 * z + 14.0 * n_med
            perp = abs(x - x_axis)
            u_from_tip = z_tip - z  # u > 0 north into chasm, u < 0 south behind headwall
            w_outer = 116.0
            r_bowl = 82.0           # amph = 0.71 * w_outer -> broad spring-sapped semicircular box-canyon amphitheatre!
            head_len = 280.0
            if u_from_tip <= head_len:
                sd = _quilez_amphitheatre_sd(u_from_tip, perp, w_outer, r_bowl, head_len)
                e_in = -sd
            else:
                e_in = w_outer - perp

            # Deepens northward from 208 m at amphitheatre head toward 460 m in northern FarTerrain
            chasm_depth = 208.0 + 0.14 * max(0.0, -z - 220.0)
            f_head = 0.48 + 0.52 * _sm01(-r_bowl, head_len * 0.85, u_from_tip)
            h = bench
            in_floor = 0.0
            if e_in > -4.0:
                # 3 sheer columnar flood-basalt risers with two 14 m structural flow-top benches
                sh1 = 0.42 * _sm01(0.0, 7.0, e_in)
                sh2 = 0.34 * _sm01(21.0, 28.0, e_in)
                sh3 = 0.24 * _sm01(42.0, 49.0, e_in)
                sh = min(1.0, (sh1 + sh2 + sh3) * f_head)
                lip = 1.4 * _sm01(-4.0, 0.0, e_in) * (1.0 - _sm01(0.0, 4.0, e_in))
                h = bench - chasm_depth * sh + lip
                in_floor = _sm01(47.0, 54.0, e_in)

            # Cold confined-aquifer spring pool at amphitheatre headwall foot (x_axis, z ~ +108) & brook fading north into evaporite
            w = -1e9
            sp_d = math.hypot(x - (-0.16 * 108.0), z - 108.0)
            evap_mask = 0.0
            if in_floor > 0.4:
                brook_perp = abs(x - x_axis - 7.0 * math.sin(z * 0.025))
                floor_grade = (bench - chasm_depth * f_head)
                if sp_d < 22.0:
                    h -= 1.8 * (1.0 - (sp_d / 22.0) ** 2)
                    w = floor_grade - 0.25
                elif z < 112.0 and z > -135.0 and brook_perp < 6.5:
                    h -= 0.95 * (1.0 - (brook_perp / 6.5) ** 2)
                    if z > -95.0:
                        w = h + 0.42 * (1.0 - _sm01(-45.0, -95.0, z))
                if z < -70.0 and brook_perp < 36.0:
                    evap_mask = _sm01(-70.0, -145.0, z) * (1.0 - _sm01(14.0, 36.0, brook_perp))

            # Colours: dark flood-basalt bench, red-bole/colonnade wall, silicified buff tuff-loess west terrace, white evaporite pan
            c = _lerp3((0.14, 0.13, 0.115), (0.20, 0.18, 0.14), 0.5 + 0.4 * n_med)
            if w_fault > 0.15:
                c = _lerp3(c, (0.34, 0.30, 0.22), w_fault * 0.82)
            if 0.02 < in_floor < 0.96:
                bole = max(0.0, 1.0 - abs(math.sin(h * 0.19)) * 4.0)
                c_wall = _lerp3((0.085, 0.082, 0.084), (0.26, 0.095, 0.062), bole * 0.75)
                c = _lerp3(c, c_wall, 0.86)
            elif in_floor >= 0.96:
                c = _lerp3((0.18, 0.16, 0.13), (0.12, 0.19, 0.09), _sm01(28.0, 4.0, sp_d))
                if evap_mask > 0.02:
                    c = _lerp3(c, (0.56, 0.54, 0.50), evap_mask * 0.88)
            return h, w, c

        if kind == "slab_relay_corridor":
            # OSTRUKH-WEAVE RELAY — En-echelon KRELIEF.relay tilted flood-basalt ramps transforming fault scarp -> monocline + Yuni qanat homestead
            corridor = 2036.0 + 0.032 * x - 0.008 * z + 4.5 * n_mac + 1.6 * n_med + 0.45 * n_fin
            # Three overlapping NNE-SSW en-echelon normal/monocline fault segments stepping east up to +2,390 m basalt bench:
            # Segment A (south): s in [-1800..+110], fault trace x_A(z) = 42 + 0.22*z
            # Segment B (middle overlap -> builds smooth tilted relay ramp between z=-140 and z=+130!): s in [-150..+1600], trace x_B(z) = 138 + 0.22*z
            # Segment C (upper eastern step): trace x_C(z) = 248 + 0.20*z
            segs = [
                (42.0, 0.22, -1900.0, 125.0, 320.0, 118.0, 52.0),
                (142.0, 0.22, -145.0, 1900.0, 340.0, 124.0, 56.0),
                (256.0, 0.20, -1900.0, 1900.0, 400.0, 112.0, 48.0),
            ]
            relay_lift = 0.0
            basalt_mask = 0.0
            for x0_f, sl_z, z_lo, z_hi, tip_l, throw_m, w_face in segs:
                tp = _sm01(z_lo, z_lo + tip_l, z) * _sm01(z_hi, z_hi - tip_l, z)
                dd = x - (x0_f + sl_z * z + 12.0 * n_med)
                face_sh = _sm01(-8.0, w_face, dd) ** 0.62
                back_tilt = -0.045 * max(0.0, dd - w_face) * math.exp(-max(0.0, dd - w_face) / 260.0)
                lip_up = 4.5 * math.exp(-(((dd - w_face) / 22.0) ** 2))
                lift_i = tp * (throw_m * face_sh + back_tilt + lip_up)
                relay_lift += lift_i
                basalt_mask = max(basalt_mask, tp * _sm01(-12.0, 26.0, dd))

            h = corridor + relay_lift
            # Western loess agricultural terraces & Yuni homestead compound (x < +34 m)
            loess_zone = (1.0 - _sm01(12.0, 54.0, x - 0.20 * z)) * (1.0 - _sm01(230.0, 310.0, abs(z)))
            crop_w = 0.0
            if loess_zone > 0.04:
                y_ter, tw = _terrace_step(h, 2028.0, 1.45, 0.20, 0.20, 0.16 * n_med)
                # Homestead compound pad at (-84, +28)
                pad_k = 1.0 - _sm01(28.0, 44.0, math.hypot(x + 84.0, z - 28.0))
                y_ter = y_ter * (1.0 - pad_k) + 2036.8 * pad_k
                crop_w = tw * (1.0 - pad_k) * loess_zone
                h = h * (1.0 - loess_zone * 0.90) + y_ter * (loess_zone * 0.90)

            # Daylighting Yuni qanat canal emerging at relay-ramp toe (+28, -72) and curving SW across the terraces
            w = -1e9
            qx_line = 28.0 - 0.58 * max(0.0, z + 72.0) + 12.0 * math.sin((z + 72.0) * 0.022)
            qd = abs(x - qx_line)
            if -76.0 <= z <= 220.0 and qd < 9.0:
                q_water = 2041.2 - 0.022 * (z + 72.0)
                cut_k = 1.0 - _sm01(2.2, 7.5, qd)
                h = h * (1.0 - cut_k) + min(h, q_water - 0.65) * cut_k
                if qd < 2.4:
                    w = q_water

            c = _lerp3((0.23, 0.20, 0.14), (0.12, 0.115, 0.11), basalt_mask * 0.84)
            if crop_w > 0.35:
                fid = int(math.floor((h - 2028.0) / 1.45)) % 5
                c_crop = [(0.31, 0.25, 0.09), (0.14, 0.24, 0.10), (0.15, 0.21, 0.26), (0.24, 0.16, 0.25), (0.25, 0.23, 0.08)][fid]
                c = _lerp3(c, c_crop, crop_w * 0.78)
            return h, w, c

        if kind == "loom_spindle_fan":
            # LOOM CHASMS — SPINDLE FAN (5.1 px 1561,1140; +2,150 m Yuni fan breaking east over monocline basalt steps into living-cable slot)
            bajada = 2148.0 - 0.042 * x - 0.009 * z + 5.0 * n_mac + 1.8 * n_med + 0.45 * n_fin
            # East of x = +25 m: loess thins onto Weave-Step flood-basalt monocline steps (20 m sheer risers!)
            mono_w = _sm01(10.0, 68.0, x + 16.0 * n_med)
            y_mono, _ = _terrace_step(bajada - 0.095 * max(0.0, x - 15.0), 1920.0, 19.5, 0.08, 0.0, 2.6 * n_med)
            # Pack road notch descending from Spindle Fan (-25, +35) across the monocline risers toward (+260, +75)
            rd_z = 35.0 + 0.14 * max(0.0, x + 25.0) + 14.0 * math.sin(x * 0.014)
            rd_d = abs(z - rd_z)
            rd_notch = 1.0 - _sm01(8.0, 28.0, rd_d)
            h = bajada * (1.0 - mono_w) + (y_mono * (1.0 - rd_notch * 0.85) + (bajada - 0.095 * max(0.0, x - 15.0)) * (rd_notch * 0.85)) * mono_w

            # Western Yuni contour crop terraces & Spindle Fan settlement pad (x < +18 m)
            fan_w = (1.0 - _sm01(-6.0, 32.0, x)) * (1.0 - _sm01(240.0, 310.0, abs(z)))
            crop_w = 0.0
            if fan_w > 0.04 and rd_d > 10.0:
                y_ter, tw = _terrace_step(h, 2120.0, 1.25, 0.20, 0.18, 0.14 * n_med)
                pad_k = 1.0 - _sm01(34.0, 52.0, math.hypot(x + 56.0, z + 18.0))
                y_ter = y_ter * (1.0 - pad_k) + 2150.4 * pad_k
                crop_w = tw * (1.0 - pad_k) * fan_w
                h = h * (1.0 - fan_w * 0.90) + y_ter * (fan_w * 0.90)

            # Incipient NNE-SSW living-cable tension slot canyon on the eastern basalt rim (centered around x ~ +168, z < +95)!
            slot_x = 168.0 - 0.15 * z + 10.0 * n_med
            s_perp = abs(x - slot_x)
            u_slot = 105.0 - z  # pinches out southward at z = +105 m right beside the caravan road!
            in_slot = 0.0
            if u_slot > -65.0:
                sd = _quilez_amphitheatre_sd(min(u_slot, 220.0), s_perp, 76.0, 44.0, 220.0) if u_slot <= 220.0 else (s_perp - 76.0)
                e_in = -sd
                if e_in > -3.0:
                    f_dp = 0.35 + 0.65 * _sm01(-44.0, 180.0, u_slot)
                    sh = (0.56 * _sm01(0.0, 6.0, e_in) + 0.44 * _sm01(18.0, 24.0, e_in)) * f_dp
                    h -= 154.0 * sh
                    in_slot = _sm01(2.0, 24.0, e_in)

            # Stone-kerbed contour irrigation canal along x ~ -118 m feeding Spindle Fan fields
            w = -1e9
            can_x = -118.0 + 16.0 * math.sin(z * 0.012)
            can_d = abs(x - can_x)
            if -260.0 <= z <= 260.0 and can_d < 7.5:
                can_y = 2153.2 - 0.002 * (z + 260.0)
                ck = 1.0 - _sm01(2.0, 6.5, can_d)
                h = h * (1.0 - ck) + min(h, can_y - 0.60) * ck
                if can_d < 2.2:
                    w = can_y

            c = _lerp3((0.24, 0.20, 0.14), (0.12, 0.11, 0.105), mono_w * 0.82)
            if crop_w > 0.35:
                fid = int(math.floor((h - 2120.0) / 1.25)) % 5
                c_crop = [(0.32, 0.25, 0.09), (0.14, 0.25, 0.09), (0.14, 0.20, 0.27), (0.24, 0.15, 0.25), (0.26, 0.23, 0.08)][fid]
                c = _lerp3(c, c_crop, crop_w * 0.80)
            if in_slot > 0.1:
                c = _lerp3(c, (0.075, 0.072, 0.074), in_slot * 0.88)
            if rd_d < 5.5:
                c = _lerp3(c, (0.28, 0.24, 0.18), 1.0 - _sm01(3.0, 5.5, rd_d))
            return h, w, c

        # kind == "siphon_gjar_hinge":
        # SIPHON PITS — SINGING GJAR TO SIPHON RIM TRANSITION (+3,680 m permafrost flood-basalt plateau: dilational gjar -> twin cryomagmatic maars!)
        plat = 3682.0 + 0.035 * x - 0.028 * z + 9.0 * n_mac + 2.6 * n_med + 0.65 * n_fin
        # Voronoi-like periglacial frost-polygon micro-relief on gentle plateau ground
        poly_g = abs(math.sin((x + 4.0 * n_med) * 0.26)) + abs(math.sin((z + 4.0 * n_med) * 0.26))
        plat -= 0.38 * _sm01(1.55, 1.92, poly_g)

        # 1. SW Dilational Boiling-Quartz Gjar tension fissure propagating from (-420, +360) NE to (-18, +18)!
        # Project (x, z) onto segment A=(-420, 360) -> B=(-18, 18)
        ax, az, bx, bz = -420.0, 360.0, -18.0, 18.0
        vx, vz = bx - ax, bz - az
        seg_l2 = vx * vx + vz * vz
        t_seg = max(0.0, min(1.0, ((x - ax) * vx + (z - az) * vz) / seg_l2))
        px_s = ax + t_seg * vx
        pz_s = az + t_seg * vz
        gjar_d = math.hypot(x - px_s + 8.0 * n_med, z - pz_s - 8.0 * n_med)
        w_gjar = 38.0 * (1.0 - 0.42 * _sm01(0.72, 1.0, t_seg))
        h = plat
        in_gjar = 0.0
        if gjar_d < w_gjar + 6.0:
            e_g = w_gjar - gjar_d
            sh_g = 0.58 * _sm01(0.0, 4.5, e_g) + 0.42 * _sm01(11.0, 15.5, e_g)
            h -= 86.0 * sh_g * (1.0 - 0.25 * _sm01(0.82, 1.0, t_seg))
            in_gjar = _sm01(0.0, 14.0, e_g)

        # 2. Twin Coalescing Cryomagmatic Maar Pit-Chain Craters erupting along the NE extension of the gjar!
        # Maar 1 (walkable warm fumarolic hothouse pocket): center (+102, -68), r = 132 m, depth = 138 m (floor ~ +3,550 m)
        # Maar 2 (deep outer-rim pit separated by a narrow 14 m columnar-basalt septum!): center (+356, -246), r = 166 m, depth = 215 m
        w = -1e9
        in_maar = 0.0
        hot_floor = 0.0
        for mx, mz, mr, mdepth, has_pool in [(102.0, -68.0, 132.0, 138.0, True), (356.0, -246.0, 166.0, 215.0, False)]:
            md = math.hypot(x - mx + 6.0 * n_med, z - mz - 6.0 * n_med)
            # Tuff-breccia ejecta collar outside rim
            tuff_c = 11.0 * math.exp(-(((md - mr * 1.10) / 24.0) ** 2))
            h += tuff_c
            e_m = mr - md
            if e_m > -3.0:
                sh_m = 0.44 * _sm01(0.0, 5.5, e_m) + 0.34 * _sm01(18.0, 23.5, e_m) + 0.22 * _sm01(36.0, 41.5, e_m)
                h -= (mdepth + tuff_c) * sh_m
                in_maar = max(in_maar, _sm01(1.0, 24.0, e_m))
                if has_pool and e_m > 42.0:
                    hot_floor = _sm01(42.0, 62.0, e_m)
                    pool_d = math.hypot(x - (mx + 14.0), z - (mz - 10.0))
                    if pool_d < 24.0:
                        y_fl = 3550.5
                        h = min(h, y_fl - 2.2 * (1.0 - (pool_d / 24.0) ** 2))
                        w = y_fl - 0.35

        # 3. Sheltered Leeward Yuni Roper Relay Homestead & geothermal cold-frame terrace bench at (-96, -82)
        home_d = math.hypot((x + 96.0) * 0.9, (z + 82.0) * 1.0)
        home_w = 1.0 - _sm01(34.0, 56.0, home_d)
        crop_w = 0.0
        if home_w > 0.04:
            y_ter, tw = _terrace_step(plat - 4.0, 3668.0, 1.15, 0.22, 0.16, 0.12 * n_fin)
            pad_k = 1.0 - _sm01(18.0, 28.0, math.hypot(x + 96.0, z + 82.0))
            y_ter = y_ter * (1.0 - pad_k) + 3675.4 * pad_k
            crop_w = tw * (1.0 - pad_k) * home_w
            h = h * (1.0 - home_w * 0.90) + y_ter * (home_w * 0.90)

        c = _lerp3((0.12, 0.115, 0.12), (0.20, 0.18, 0.14), 0.35 + 0.4 * n_med)
        # Rime snow drifts on high subpolar plateau (> +3,695 m, away from warm maar & homestead)
        snow_k = _sm01(3692.0, 3728.0, h) * _sm01(0.15, 0.55, n_fin + 0.35) * (1.0 - max(hot_floor, home_w))
        c = _lerp3(c, (0.62, 0.65, 0.70), snow_k * 0.72)
        if in_gjar > 0.1 or in_maar > 0.1:
            c = _lerp3(c, (0.072, 0.070, 0.076), max(in_gjar, in_maar) * 0.82)
        if hot_floor > 0.1:
            sinter_k = _sm01(42.0, 14.0, math.hypot(x - 116.0, z + 78.0))
            c_fl = _lerp3((0.15, 0.19, 0.08), (0.48, 0.42, 0.26), sinter_k)
            c = _lerp3(c, c_fl, hot_floor * 0.90)
        if crop_w > 0.35:
            c = _lerp3(c, (0.18, 0.23, 0.10), crop_w * 0.76)
        return h, w, c

    nx = int(round((box[2] - box[0]) / step)) + 1
    nz = int(round((box[3] - box[1]) / step)) + 1
    heights: list[float] = []
    waters: list[float] = []
    uvs: list[float] = []
    cols: list[float] = []
    wet_any = False
    for j in range(nz):
        z = box[1] + j * step
        for i in range(nx):
            x = box[0] + i * step
            h, w, c = eval_hw_col(x, z)
            heights.append(h)
            waters.append(w)
            if w > h + 0.02:
                wet_any = True
            uvs.extend([i / float(nx - 1), j / float(nz - 1)])
            cols.extend([c[0], c[1], c[2]])

    hero_specs = {
        "slab_siphon_breach": [
            (-118.0, -78.0, 8.0, -142.0, "Travertine Dam, Warm Maar Lake & Woolly Siphons"),
            (-188.0, 68.0, -142.0, 24.0, "Yuni Siphon-Breach Oasis Homestead & Terraces"),
            (-62.0, 178.0, -24.0, 128.0, "Ostrukh Riba Southern Spillway & Leaner Horizon"),
        ],
        "slab_warp_head": [
            (-104.0, 48.0, -6.0, 96.0, "Pinching Warp-Head Amphitheatre & Living Cables"),
            (-188.0, -24.0, -146.0, -92.0, "Silicified Loess Needles & Chasm Rim"),
            (-18.0, 56.0, -4.0, 108.0, "Amphitheatre Red-Bole Aquifer Spring Floor"),
        ],
        "slab_relay_corridor": [
            (-136.0, 64.0, 28.0, -24.0, "En-Echelon Basalt Relay Ramp & Yuni Qanat Homestead"),
            (-42.0, -88.0, 26.0, -68.0, "Daylighting Qanat Windcatcher & Canal Terraces"),
        ],
        "loom_spindle_fan": [
            (-112.0, 24.0, 68.0, -18.0, "Spindle Fan Yuni Homesteads to Monocline Slot"),
            (84.0, 22.0, 168.0, -28.0, "Spindle Rim Cableway Hoist & Living-Cable Slot"),
        ],
        "siphon_gjar_hinge": [
            (-64.0, -42.0, 96.0, -66.0, "Gjar Fissure Tip Erupting into Steaming Siphon Maar"),
            (-144.0, -112.0, -92.0, -78.0, "Yuni Roper Relay Homestead & Cold-Frame Terraces"),
        ],
    }[kind]

    views: list[dict[str, Any]] = []
    for ex, ez, tx, tz, vname in hero_specs:
        eh, ew, _ = eval_hw_col(ex, ez)
        th, tw, _ = eval_hw_col(tx, tz)
        es = max(eh, ew)
        ts = max(th, tw)
        views.append({
            "name": vname,
            "pos": [round(ex, 1), round(es + 9.5, 1), round(ez, 1)],
            "target": [round(tx, 1), round(ts + 2.8, 1), round(tz, 1)],
            "agl": 9.5,
            "wet": False,
        })
    hero = views[0]

    world_doc: dict[str, Any] = {
        "format": "krator-world",
        "version": 1,
        "build": f"{biome['id']}-{station['id']}",
        "box": box,
        "origin": [0.0, 0.0, 0.0],
        "convention": {
            "units": "m",
            "up": "+Y",
            "lod": {"cell": 1200},
            "colours": {"materials": "linear", "stage": "linear"},
        },
        "sections": {
            "terrain": {"status": "ok"},
            "stage": {"status": "ok"},
            "items": {"status": "empty"},
            "buckets": {"status": "empty"},
        },
        "errors": [],
        "stats": {"items": 0, "instances": 0, "buckets": 0, "triangles": 0, "materials": 0, "textures": 0, "records": 0},
        "textures": [],
        "materials": [],
        "items": [],
        "buckets": [],
        "terrain": {
            "grid": {
                "x0": box[0],
                "z0": box[1],
                "step": step,
                "nx": nx,
                "nz": nz,
                "heights": _pack_float32(heights),
                "water": _pack_float32(waters) if wet_any else None,
            }
        },
        "stage": {
            "format": "krator-stage",
            "version": 1,
            "renderer": {"toneMapping": "ACESFilmic", "exposure": 1.0, "output": "sRGB"},
            "lights": {
                "directional": [{"dir": [-0.52, -0.68, -0.51], "colour": "#fff3dc", "intensity": 2.4, "shadow": True}],
                "hemisphere": [{"sky": "#8db7e8", "ground": "#4b4134", "intensity": 0.65}],
                "ambient": [],
                "points": 0,
            },
            "fog": {"type": "exp2", "colour": "#c8c2b6", "density": 0.00014},
            "background": "#8cb4de",
            "environment": None,
            "scenes": 1,
            "sky": None,
            "ground": {
                "x0": box[0],
                "z0": box[1],
                "step": step,
                "nx": nx,
                "nz": nz,
                "uv": _pack_float32(uvs),
                "colour": _pack_float32(cols),
                "rays": "9/9",
                "mesh": f"{biome['id']}_{station['id']}_terrain",
                "material": {
                    "type": "MeshStandardMaterial",
                    "colour": "#ffffff",
                    "map": None,
                    "repeat": [1, 1],
                    "offset": [0, 0],
                    "flipY": True,
                    "vertexColours": True,
                    "roughness": 0.92,
                    "hooked": False,
                },
            },
        },
    }

    f_step = 32.0
    f_half = 2240.0
    f_nx = int(round((f_half * 2.0) / f_step)) + 1
    f_nz = f_nx
    f_h: list[float] = []
    f_w: list[float] = []
    f_c = bytearray(f_nx * f_nz * 3)
    f_wet = 0
    for j in range(f_nz):
        z = -f_half + j * f_step
        for i in range(f_nx):
            x = -f_half + i * f_step
            h, w, c = eval_hw_col(x, z)
            f_h.append(h)
            if w > h + 0.05:
                f_w.append(w)
                f_wet += 1
            else:
                f_w.append(-1e9)
            o = (j * f_nx + i) * 3
            f_c[o] = int(max(0.0, min(1.0, c[0])) * 255.0)
            f_c[o + 1] = int(max(0.0, min(1.0, c[1])) * 255.0)
            f_c[o + 2] = int(max(0.0, min(1.0, c[2])) * 255.0)

    far_doc = {
        "format": "krator-far-terrain",
        "x0": -f_half,
        "z0": -f_half,
        "step": f_step,
        "nx": f_nx,
        "nz": f_nz,
        "hole_box": box,
        "heights": _pack_float32(f_h),
        "water": _pack_float32(f_w) if f_wet > 0 else None,
        "colour_rgb8": _pack_u8(bytes(f_c)),
        "wet_cells": f_wet,
    }

    with open(os.path.join(out_dir, "world.json"), "w", encoding="utf-8", newline="\n") as fh:
        json.dump(world_doc, fh, separators=(",", ":"))
    with open(os.path.join(out_dir, "far_terrain.json"), "w", encoding="utf-8", newline="\n") as fh:
        json.dump(far_doc, fh, separators=(",", ":"))
    meta_doc = {
        "biome": biome["id"],
        "station": station["id"],
        "source": f"{biome['source']}/PLAN.md (Godot-native geological & Yuni station)",
        "synthetic": kind,
        "box": box,
        "hero_view": hero,
        "views": views,
        "exported": time.strftime("%Y-%m-%d"),
    }
    with open(os.path.join(out_dir, "station_meta.json"), "w", encoding="utf-8", newline="\n") as fh:
        json.dump(meta_doc, fh, indent=2)
    return {"box": box, "hero_view": hero, "views": views, "stats": world_doc["stats"]}



def _build_talon_coquina_bluff_station(biome: dict[str, Any], station: dict[str, Any], out_dir: str) -> dict[str, Any]:
    """Synthesize `savage-hyperjungle/talon-bluff` (PLAN-LANDS.md §9):
    1.93 atm coastal Savage Hyperjungle red-laterite plateau (+14..+23 m) breaking over a 16 m cream oolitic/coquina
    sea-cliff with libration-tide undercut bench, freshwater travertine spring notch, pocket coral-sand canoe landing,
    and detached Talon sea stacks onto a turquoise Ring Sea coral-reef lagoon (`w = 0.0`)."""
    os.makedirs(out_dir, exist_ok=True)
    box = [-320.0, -320.0, 320.0, 320.0]
    step = 2.0

    def _sm(a: float, b: float, v: float) -> float:
        if abs(b - a) < 1e-6:
            return 1.0 if v >= b else 0.0
        t = max(0.0, min(1.0, (v - a) / (b - a)))
        return t * t * (3.0 - 2.0 * t)

    def _l3(a: tuple[float, float, float], b: tuple[float, float, float], t: float) -> tuple[float, float, float]:
        t = max(0.0, min(1.0, t))
        return (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t)

    def _noise2(px: float, pz: float, freq: float) -> float:
        u, v = px * freq, pz * freq
        return (
            0.52 * math.sin(u * 1.13 + math.cos(v * 0.91) * 1.4)
            + 0.31 * math.cos(v * 1.37 - math.sin(u * 0.83) * 1.2)
            + 0.17 * math.sin((u + v) * 1.91 + 0.7)
        )

    def eval_hw_col(x: float, z: float) -> tuple[float, float, tuple[float, float, float]]:
        n_mac = _noise2(x, z, 0.0045)
        n_med = _noise2(x + 93.0, z - 47.0, 0.019)
        n_fin = _noise2(x - 31.0, z + 71.0, 0.075)

        # Sinuous E-W Talon Bluff coastline around z_cliff(x) ~ +18 m with promontory headlands at x = +48 and x = -142
        z_cliff = (
            18.0
            + 34.0 * math.exp(-(((x - 48.0) / 54.0) ** 2))
            + 26.0 * math.exp(-(((x + 142.0) / 48.0) ** 2))
            - 24.0 * math.exp(-(((x + 36.0) / 42.0) ** 2))
            + 11.0 * math.sin(x * 0.013)
            + 4.5 * n_med
        )
        d_sea = z - z_cliff  # < 0 on upland hyperjungle plateau, > 0 in turquoise Ring Sea lagoon

        # Upland plateau (+15.5..+23.5 m, rising gently inland toward -Z)
        h_plat = 16.2 + 0.018 * max(0.0, -d_sea) + 2.8 * n_mac + 0.95 * n_med + 0.24 * n_fin
        # Lagoon seabed (-1.1..-4.6 m inner reef lagoon, dropping past outer reef crest d_sea > 185 m to -12.5 m)
        h_lag = -1.35 - 0.015 * min(max(0.0, d_sea), 180.0) + 0.75 * n_med + 0.28 * n_fin
        # Patch-reef coral heads inside lagoon (d_sea in 28..165 m)
        reef_band = _sm(22.0, 44.0, d_sea) * (1.0 - _sm(145.0, 178.0, d_sea))
        coral_knobs = max(0.0, _noise2(x * 1.4, z * 1.4, 0.045) - 0.18) * 3.1 * reef_band
        h_lag = min(-0.35, h_lag + coral_knobs)
        # Outer reef drop-off
        h_lag -= 8.5 * _sm(175.0, 245.0, d_sea)

        # Steep 16 m tabular coquina sea-cliff with +0.9 m wave-cut libration-tide ledge
        cliff_t = _sm(-7.5, 4.5, d_sea)
        notch_t = _sm(3.5, 13.5, d_sea)
        h = h_plat * (1.0 - cliff_t) + (1.05 + 0.35 * n_fin) * (cliff_t * (1.0 - notch_t)) + h_lag * notch_t

        # Pocket white-coral sand canoe landing ramp & freshwater spring cascade notch around x = -36 m!
        cove_dx = abs(x + 36.0 + 7.0 * math.sin(z * 0.03))
        cove_w = 1.0 - _sm(13.0, 32.0, cove_dx)
        if cove_w > 0.01 and -85.0 < d_sea < 48.0:
            ramp_t = _sm(-68.0, 26.0, d_sea)
            h_ramp = h_plat * (1.0 - ramp_t) + (-0.9 + 0.25 * n_fin) * ramp_t
            # Incised spring stream channel along center of notch
            stream_k = (1.0 - _sm(2.4, 6.5, cove_dx)) * (1.0 - _sm(4.0, 18.0, d_sea))
            h_ramp -= 1.45 * stream_k
            h = h * (1.0 - cove_w * 0.88) + h_ramp * (cove_w * 0.88)

        # Two detached offshore libration-notched Talon Coquina Sea-Stack islands in the lagoon!
        stack_mask = 0.0
        for sx, sz, sr, sh_top in [(112.0, 96.0, 19.0, 17.4), (-118.0, 108.0, 16.5, 15.6), (34.0, 118.0, 11.5, 11.8)]:
            sd = math.hypot((x - sx) * 1.05, (z - sz) * 0.92) + 2.2 * n_med
            if sd < sr + 8.0:
                st_k = 1.0 - _sm(sr - 4.2, sr + 3.2, sd)
                h_st = sh_top + 1.1 * n_fin - 0.12 * max(0.0, sd - 4.0)
                h = max(h, h_lag * (1.0 - st_k) + h_st * st_k)
                stack_mask = max(stack_mask, st_k)

        w = 0.0 if h < 0.35 else -1e9
        # Freshwater upland stream pool feeding the cascade notch
        if cove_dx < 3.6 and -190.0 <= d_sea <= -6.0:
            w = max(w, h + 0.35)

        # Linear vertex colours: Tharnish red-laterite forest humus -> cream coquina cliff -> white coral sand -> turquoise reef bed
        c_soil = _l3((0.11, 0.16, 0.07), (0.20, 0.11, 0.06), 0.38 + 0.35 * n_med)
        c_coquina = _l3((0.52, 0.48, 0.39), (0.64, 0.60, 0.50), 0.5 + 0.4 * n_fin)
        c_sand = (0.66, 0.63, 0.53)
        c_reef = _l3((0.12, 0.34, 0.32), (0.28, 0.46, 0.38), min(1.0, coral_knobs * 0.55 + 0.25))

        is_cliff_face = _sm(-8.0, -2.0, d_sea) * (1.0 - _sm(5.0, 12.0, d_sea)) * (1.0 - cove_w * 0.7)
        c = c_soil
        c = _l3(c, c_coquina, max(is_cliff_face, stack_mask * (1.0 - _sm(11.0, 15.0, h))))
        beach_k = _sm(-1.8, 0.2, -abs(h - 0.55)) + cove_w * _sm(-14.0, 8.0, d_sea) * (1.0 - _sm(16.0, 32.0, d_sea))
        c = _l3(c, c_sand, min(1.0, beach_k * 0.85))
        if h < -0.15:
            c = _l3(c_sand, c_reef, _sm(-0.3, -2.4, h))
        return h, w, c

    nx = int(round((box[2] - box[0]) / step)) + 1
    nz = int(round((box[3] - box[1]) / step)) + 1
    heights: list[float] = []
    waters: list[float] = []
    uvs: list[float] = []
    cols: list[float] = []
    for j in range(nz):
        z = box[1] + j * step
        for i in range(nx):
            x = box[0] + i * step
            h, w, c = eval_hw_col(x, z)
            heights.append(h)
            waters.append(w)
            uvs.extend([i / float(nx - 1), j / float(nz - 1)])
            cols.extend([c[0], c[1], c[2]])

    hero_specs = [
        (46.0, 40.0, -34.0, 16.0, "Talon Coquina Promontory, Hyperjungle Cliff & Turquoise Lagoon"),
        (-62.0, 32.0, 56.0, 58.0, "Coral-Sand Canoe Landing, Coquina Sea-Cliff & Talon Sea Stacks"),
        (-136.0, 34.0, -26.0, 22.0, "West Headland Beast-Rider Sky-Roost & Reef Pass"),
    ]
    views: list[dict[str, Any]] = []
    for ex, ez, tx, tz, vname in hero_specs:
        eh, ew, _ = eval_hw_col(ex, ez)
        th, tw, _ = eval_hw_col(tx, tz)
        es = max(eh, ew)
        ts = max(th, tw)
        views.append({
            "name": vname,
            "pos": [round(ex, 1), round(es + 7.5, 1), round(ez, 1)],
            "target": [round(tx, 1), round(ts + 4.0, 1), round(tz, 1)],
            "agl": 7.5,
            "wet": False,
        })
    hero = views[0]

    world_doc: dict[str, Any] = {
        "format": "krator-world",
        "version": 1,
        "build": f"{biome['id']}-{station['id']}",
        "box": box,
        "origin": [0.0, 0.0, 0.0],
        "convention": {
            "units": "m",
            "up": "+Y",
            "lod": {"cell": 1200},
            "colours": {"materials": "linear", "stage": "linear"},
        },
        "sections": {
            "terrain": {"status": "ok"},
            "stage": {"status": "ok"},
            "items": {"status": "empty"},
            "buckets": {"status": "empty"},
        },
        "errors": [],
        "stats": {"items": 0, "instances": 0, "buckets": 0, "triangles": 0, "materials": 0, "textures": 0, "records": 0},
        "textures": [],
        "materials": [],
        "items": [],
        "buckets": [],
        "terrain": {
            "grid": {
                "x0": box[0],
                "z0": box[1],
                "step": step,
                "nx": nx,
                "nz": nz,
                "heights": _pack_float32(heights),
                "water": _pack_float32(waters),
            }
        },
        "stage": {
            "format": "krator-stage",
            "version": 1,
            "renderer": {"toneMapping": "ACESFilmic", "exposure": 1.0, "output": "sRGB"},
            "lights": {
                "directional": [{"dir": [-0.48, -0.71, -0.51], "colour": "#fff3dc", "intensity": 2.4, "shadow": True}],
                "hemisphere": [{"sky": "#88c2e8", "ground": "#3e4a2c", "intensity": 0.65}],
                "ambient": [],
                "points": 0,
            },
            "fog": {"type": "exp2", "colour": "#bdd6d8", "density": 0.00022},
            "background": "#86bddf",
            "environment": None,
            "scenes": 1,
            "sky": None,
            "ground": {
                "x0": box[0],
                "z0": box[1],
                "step": step,
                "nx": nx,
                "nz": nz,
                "uv": _pack_float32(uvs),
                "colour": _pack_float32(cols),
                "rays": "9/9",
                "mesh": f"{biome['id']}_{station['id']}_terrain",
                "material": {
                    "type": "MeshStandardMaterial",
                    "colour": "#ffffff",
                    "map": None,
                    "repeat": [1, 1],
                    "offset": [0, 0],
                    "flipY": True,
                    "vertexColours": True,
                    "roughness": 0.90,
                    "hooked": False,
                },
            },
        },
    }

    f_step = 32.0
    f_half = 2240.0
    f_nx = int(round((f_half * 2.0) / f_step)) + 1
    f_nz = f_nx
    f_h: list[float] = []
    f_w: list[float] = []
    f_c = bytearray(f_nx * f_nz * 3)
    f_wet = 0
    for j in range(f_nz):
        z = -f_half + j * f_step
        for i in range(f_nx):
            x = -f_half + i * f_step
            h, w, c = eval_hw_col(x, z)
            f_h.append(h)
            if w > h + 0.05:
                f_w.append(w)
                f_wet += 1
            else:
                f_w.append(-1e9)
            o = (j * f_nx + i) * 3
            f_c[o] = int(max(0.0, min(1.0, c[0])) * 255.0)
            f_c[o + 1] = int(max(0.0, min(1.0, c[1])) * 255.0)
            f_c[o + 2] = int(max(0.0, min(1.0, c[2])) * 255.0)

    far_doc = {
        "format": "krator-far-terrain",
        "x0": -f_half,
        "z0": -f_half,
        "step": f_step,
        "nx": f_nx,
        "nz": f_nz,
        "hole_box": box,
        "heights": _pack_float32(f_h),
        "water": _pack_float32(f_w) if f_wet > 0 else None,
        "colour_rgb8": _pack_u8(bytes(f_c)),
        "wet_cells": f_wet,
    }

    with open(os.path.join(out_dir, "world.json"), "w", encoding="utf-8", newline="\n") as fh:
        json.dump(world_doc, fh, separators=(",", ":"))
    with open(os.path.join(out_dir, "far_terrain.json"), "w", encoding="utf-8", newline="\n") as fh:
        json.dump(far_doc, fh, separators=(",", ":"))
    meta_doc = {
        "biome": biome["id"],
        "station": station["id"],
        "source": "biomes/hyperjungle/PLAN-LANDS.md §9 (Talon Coquina-Bluff coastal hyperjungle station)",
        "synthetic": "savage_talon_bluff",
        "box": box,
        "hero_view": hero,
        "views": views,
        "exported": time.strftime("%Y-%m-%d"),
    }
    with open(os.path.join(out_dir, "station_meta.json"), "w", encoding="utf-8", newline="\n") as fh:
        json.dump(meta_doc, fh, indent=2)
    return {"box": box, "hero_view": hero, "views": views, "stats": world_doc["stats"]}


def _build_hook_ship_graveyard_station(biome: dict[str, Any], station: dict[str, Any], out_dir: str) -> dict[str, Any]:
    """Synthesize `savage-hyperjungle/hook-ship-graveyard` (LORE.md §6 Hook px 537,596; -1,495 m, 1.92 atm):
    Cataclysm-drowned brackish mangrove lagoon & tidal mudbars behind Port Hook's spit, cradling 7 grounded
    Ancient steel vessel hulks (states 0..4), sinuous navigable blackwater-meets-brackish tidal creeks (`w = 0.0`),
    Hukoa / Salvagers' Guild western shell-and-laterite landing spit, and Hook's jungle-draped inland scarp."""
    os.makedirs(out_dir, exist_ok=True)
    box = [-320.0, -320.0, 320.0, 320.0]
    step = 2.0

    def _sm(a: float, b: float, v: float) -> float:
        if abs(b - a) < 1e-6:
            return 1.0 if v >= b else 0.0
        t = max(0.0, min(1.0, (v - a) / (b - a)))
        return t * t * (3.0 - 2.0 * t)

    def _l3(a: tuple[float, float, float], b: tuple[float, float, float], t: float) -> tuple[float, float, float]:
        t = max(0.0, min(1.0, t))
        return (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t)

    def _noise2(px: float, pz: float, freq: float) -> float:
        u, v = px * freq, pz * freq
        return (
            0.52 * math.sin(u * 1.13 + math.cos(v * 0.91) * 1.4)
            + 0.31 * math.cos(v * 1.37 - math.sin(u * 0.83) * 1.2)
            + 0.17 * math.sin((u + v) * 1.91 + 0.7)
        )

    # Mudbars & mangrove islets cradling the 7 grounded ship hulks + surrounding stilt-root thickets:
    # (cx, cz, rx, rz, yaw_rad, top_h)
    mudbars = [
        # 1. Central 48 m Freighter Mudbar (state 1, gutted & holed)
        (6.0, -14.0, 18.0, 32.0, 0.36, 0.44),
        # 2a & 2b. Flanking shoals across the tidal creek straddled by the 34 m Split-in-Two Coaster (state 2 at -44, -32)
        (-51.0, -39.0, 14.0, 16.0, -0.52, 0.38),
        (-36.0, -24.0, 14.0, 16.0, -0.52, 0.34),
        # 3. East Bilge-Roll Mudflat (38 m heavy-list rolled vessel, state 4)
        (58.0, -24.0, 17.0, 26.0, -0.28, 0.36),
        # 4. North Thicket Coaster Spit (32 m upright intact coaster, state 0)
        (-16.0, -68.0, 16.0, 24.0, 0.18, 0.62),
        # 5. Hukoa Salvage Rib-Skeleton Flat (29 m 11-rib skeleton hulk, state 3 — half-awash)
        (-52.0, 16.0, 13.0, 20.0, 0.68, 0.12),
        # 6. South-East Auxiliary Barge Shoal (26 m holed coaster, state 1)
        (42.0, 34.0, 14.0, 21.0, 0.85, 0.38),
        # 7. Far North Mist-Channel Split Wreck Bar (36 m split wreck, state 2)
        (28.0, -108.0, 16.0, 25.0, -0.40, 0.32),
        # Surrounding braided mangrove root-islands & dry hyperjungle hammocks for 5-stage trees & fauna:
        (-92.0, -18.0, 26.0, 34.0, 0.2, 1.95),
        (-82.0, -84.0, 30.0, 34.0, -0.3, 2.65),
        (98.0, -68.0, 28.0, 36.0, 0.4, 2.35),
        (106.0, 12.0, 26.0, 32.0, -0.2, 1.85),
        (-12.0, 74.0, 24.0, 20.0, 0.5, 1.35),
        (78.0, 78.0, 26.0, 24.0, -0.4, 1.45),
        (-112.0, 96.0, 30.0, 28.0, 0.3, 2.40),
        (34.0, -58.0, 13.0, 15.0, 0.1, 0.72),
    ]

    def eval_hw_col(x: float, z: float) -> tuple[float, float, tuple[float, float, float]]:
        n_mac = _noise2(x, z, 0.0048)
        n_med = _noise2(x + 81.0, z - 53.0, 0.021)
        n_fin = _noise2(x - 29.0, z + 67.0, 0.082)

        # Base drowned lagoon bed (-1.55..-0.85 m) deepening toward SE Ring Sea opening (+X, +Z)
        h = -1.28 - 0.0022 * max(0.0, x + z) + 0.42 * n_mac + 0.24 * n_med + 0.09 * n_fin

        # Raise the 7 wreck mudbars & braided mangrove hammocks
        mud_k = 0.0
        for bx_m, bz_m, rx_m, rz_m, yaw_m, top_m in mudbars:
            dx = x - bx_m
            dz = z - bz_m
            ca, sa = math.cos(-yaw_m), math.sin(-yaw_m)
            lx = dx * ca - dz * sa
            lz = dx * sa + dz * ca
            ed = math.hypot(lx / rx_m, lz / rz_m) + 0.11 * n_med
            if ed < 1.35:
                mk = 1.0 - _sm(0.58, 1.28, ed)
                bar_h = top_m + 0.18 * n_fin
                h = max(h, h * (1.0 - mk) + bar_h * mk)
                mud_k = max(mud_k, mk)

        # Carve two sinuous navigable tidal blackwater creeks (depth -2.35..-1.85 m) winding between the wrecks!
        # Channel A: SE lagoon entrance -> past Hukoa salvage mooring (-38, 36) -> central pass (-18, -10) -> north creek (4, -88)
        ch_x_a = -22.0 + 34.0 * math.sin(z * 0.017 + 0.55) + 0.24 * max(0.0, z - 10.0)
        d_ch_a = abs(x - ch_x_a) + 2.4 * n_med
        if d_ch_a < 22.0:
            ck_a = 1.0 - _sm(7.5, 20.5, d_ch_a)
            h = h * (1.0 - ck_a * 0.88) + (-2.25 + 0.14 * n_fin) * (ck_a * 0.88)

        # Channel B: E-W cross-creek cutting directly under the broken-backed split coaster at (-44, -32) -> (26, 8) -> (110, 48)
        ch_z_b = -12.0 + 0.38 * x + 16.0 * math.sin(x * 0.024)
        d_ch_b = abs(z - ch_z_b) + 2.0 * n_med
        if d_ch_b < 16.0 and x < 145.0:
            ck_b = 1.0 - _sm(4.8, 14.5, d_ch_b)
            h = h * (1.0 - ck_b * 0.82) + (-1.85 + 0.12 * n_fin) * (ck_b * 0.82)

        # Hukoa / Salvagers' Guild western shell-and-laterite landing spit around (-76, 44) (h = +2.35..+3.30 m, dry & walkable!)
        spit_d = math.hypot((x + 76.0) / 34.0, (z - 44.0) / 28.0) + 0.08 * n_med
        spit_k = 0.0
        if spit_d < 1.35:
            spit_k = 1.0 - _sm(0.62, 1.28, spit_d)
            h_spit = 2.55 + 0.45 * (1.0 - min(1.0, spit_d)) + 0.12 * n_fin
            h = h * (1.0 - spit_k) + h_spit * spit_k

        # Inland Hook red-laterite & coquina jungle scarp along NW/N/W margin (rising to +18..+34 m, open to Ring Sea on SE!)
        z_scarp = -138.0 + 22.0 * math.sin(x * 0.014) + 8.0 * n_mac
        x_scarp = -148.0 + 20.0 * math.cos(z * 0.015) + 8.0 * n_mac
        d_inland_n = z_scarp - z
        d_inland_w = x_scarp - x
        d_inland = max(d_inland_n, d_inland_w * 0.85)
        scarp_face = 0.0
        if d_inland > -18.0:
            sk = _sm(-16.0, 28.0, d_inland)
            h_bluff = 15.5 + 0.042 * min(420.0, max(0.0, d_inland)) + 3.2 * n_mac + 1.1 * n_med + 0.25 * n_fin
            h = max(h, h * (1.0 - sk) + h_bluff * sk)
            scarp_face = _sm(-10.0, 2.0, d_inland) * (1.0 - _sm(14.0, 28.0, d_inland))

        # Far horizon: open Ring Sea water to SE (x + z > 240), gently undulating coastal hyperjungle plateau to NW
        if x + z > 360.0 and d_inland < -20.0:
            sea_k = _sm(360.0, 680.0, x + z)
            h = h * (1.0 - sea_k) + (-3.4 + 0.5 * n_mac) * sea_k

        w = 0.0 if h < 0.22 else -1e9

        # Linear vertex colours: anoxic mangrove peat-silt -> rust-stained shell mudbar -> Hook red-laterite humus -> coquina scarp
        c_lagoon_bed = _l3((0.05, 0.07, 0.05), (0.09, 0.10, 0.07), 0.5 + 0.4 * n_med)
        c_mudbar = _l3((0.14, 0.12, 0.08), (0.22, 0.15, 0.09), 0.45 + 0.4 * n_fin)
        c_spit = _l3((0.36, 0.31, 0.23), (0.28, 0.20, 0.13), 0.4 + 0.35 * n_fin)
        c_jungle = _l3((0.10, 0.16, 0.07), (0.18, 0.12, 0.06), 0.38 + 0.35 * n_med)
        c_coquina = _l3((0.13, 0.17, 0.08), (0.23, 0.16, 0.09), 0.5 + 0.4 * n_fin)

        if h < -0.15:
            c = _l3(c_mudbar, c_lagoon_bed, _sm(-0.15, -1.2, h))
        elif h < 1.65:
            c = _l3(c_mudbar, c_jungle, _sm(0.35, 1.55, h))
        else:
            c = c_jungle
        if spit_k > 0.15:
            c = _l3(c, c_spit, spit_k * 0.82)
        if scarp_face > 0.05:
            c = _l3(c, c_coquina, scarp_face * 0.78)
        return h, w, c

    nx = int(round((box[2] - box[0]) / step)) + 1
    nz = int(round((box[3] - box[1]) / step)) + 1
    heights: list[float] = []
    waters: list[float] = []
    uvs: list[float] = []
    cols: list[float] = []
    for j in range(nz):
        z = box[1] + j * step
        for i in range(nx):
            x = box[0] + i * step
            h, w, c = eval_hw_col(x, z)
            heights.append(h)
            waters.append(w)
            uvs.extend([i / float(nx - 1), j / float(nz - 1)])
            cols.extend([c[0], c[1], c[2]])

    hero_specs = [
        (-28.0, 48.0, 8.0, -22.0, "Hook Mangrove Ship Graveyard — Strangled 48 m Ancient Freighter, Split Coaster & Stilt-Root Lagoon"),
        (-68.0, 38.0, -48.0, 8.0, "Hukoa Plate-Cutters' Salvage Spit, Moored Ring Sea Galley & 11-Rib Skeleton Hulk"),
        (26.0, 24.0, 56.0, -24.0, "Rolled Starboard-Bilge Freighter, Arching Mangrove Prop-Root Cages & Hook Jungle Scarp"),
        (-18.0, -8.0, -44.0, -34.0, "Broken-Backed Ancient Coaster Split Across the Blackwater Mangrove Creek"),
    ]
    views: list[dict[str, Any]] = []
    for ex, ez, tx, tz, vname in hero_specs:
        eh, ew, _ = eval_hw_col(ex, ez)
        th, tw, _ = eval_hw_col(tx, tz)
        es = max(eh, ew)
        ts = max(th, tw)
        views.append({
            "name": vname,
            "pos": [round(ex, 1), round(es + 7.2, 1), round(ez, 1)],
            "target": [round(tx, 1), round(ts + 3.8, 1), round(tz, 1)],
            "agl": 7.2,
            "wet": False,
        })
    hero = views[0]

    world_doc: dict[str, Any] = {
        "format": "krator-world",
        "version": 1,
        "build": f"{biome['id']}-{station['id']}",
        "box": box,
        "origin": [0.0, 0.0, 0.0],
        "convention": {
            "units": "m",
            "up": "+Y",
            "lod": {"cell": 1200},
            "colours": {"materials": "linear", "stage": "linear"},
        },
        "sections": {
            "terrain": {"status": "ok"},
            "stage": {"status": "ok"},
            "items": {"status": "empty"},
            "buckets": {"status": "empty"},
        },
        "errors": [],
        "stats": {"items": 0, "instances": 0, "buckets": 0, "triangles": 0, "materials": 0, "textures": 0, "records": 0},
        "textures": [],
        "materials": [],
        "items": [],
        "buckets": [],
        "terrain": {
            "grid": {
                "x0": box[0],
                "z0": box[1],
                "step": step,
                "nx": nx,
                "nz": nz,
                "heights": _pack_float32(heights),
                "water": _pack_float32(waters),
            }
        },
        "stage": {
            "format": "krator-stage",
            "version": 1,
            "renderer": {"toneMapping": "ACESFilmic", "exposure": 1.0, "output": "sRGB"},
            "lights": {
                "directional": [{"dir": [-0.48, -0.71, -0.51], "colour": "#fff3dc", "intensity": 2.4, "shadow": True}],
                "hemisphere": [{"sky": "#88c2e8", "ground": "#364628", "intensity": 0.65}],
                "ambient": [],
                "points": 0,
            },
            "fog": {"type": "exp2", "colour": "#b8d2cb", "density": 0.00026},
            "background": "#84b9d9",
            "environment": None,
            "scenes": 1,
            "sky": None,
            "ground": {
                "x0": box[0],
                "z0": box[1],
                "step": step,
                "nx": nx,
                "nz": nz,
                "uv": _pack_float32(uvs),
                "colour": _pack_float32(cols),
                "rays": "9/9",
                "mesh": f"{biome['id']}_{station['id']}_terrain",
                "material": {
                    "type": "MeshStandardMaterial",
                    "colour": "#ffffff",
                    "map": None,
                    "repeat": [1, 1],
                    "offset": [0, 0],
                    "flipY": True,
                    "vertexColours": True,
                    "roughness": 0.90,
                    "hooked": False,
                },
            },
        },
    }

    f_step = 32.0
    f_half = 2240.0
    f_nx = int(round((f_half * 2.0) / f_step)) + 1
    f_nz = f_nx
    f_h: list[float] = []
    f_w: list[float] = []
    f_c = bytearray(f_nx * f_nz * 3)
    f_wet = 0
    for j in range(f_nz):
        z = -f_half + j * f_step
        for i in range(f_nx):
            x = -f_half + i * f_step
            h, w, c = eval_hw_col(x, z)
            f_h.append(h)
            if w > h + 0.05:
                f_w.append(w)
                f_wet += 1
            else:
                f_w.append(-1e9)
            o = (j * f_nx + i) * 3
            f_c[o] = int(max(0.0, min(1.0, c[0])) * 255.0)
            f_c[o + 1] = int(max(0.0, min(1.0, c[1])) * 255.0)
            f_c[o + 2] = int(max(0.0, min(1.0, c[2])) * 255.0)

    far_doc = {
        "format": "krator-far-terrain",
        "x0": -f_half,
        "z0": -f_half,
        "step": f_step,
        "nx": f_nx,
        "nz": f_nz,
        "hole_box": box,
        "heights": _pack_float32(f_h),
        "water": _pack_float32(f_w) if f_wet > 0 else None,
        "colour_rgb8": _pack_u8(bytes(f_c)),
        "wet_cells": f_wet,
    }

    with open(os.path.join(out_dir, "world.json"), "w", encoding="utf-8", newline="\n") as fh:
        json.dump(world_doc, fh, separators=(",", ":"))
    with open(os.path.join(out_dir, "far_terrain.json"), "w", encoding="utf-8", newline="\n") as fh:
        json.dump(far_doc, fh, separators=(",", ":"))
    meta_doc = {
        "biome": biome["id"],
        "station": station["id"],
        "source": "LORE.md §6 Hook (px 537,596) & settlements/hook/PROPOSAL-METROPOLIS.md (Cataclysm-drowned mangrove ship graveyard & Hukoa salvage station)",
        "synthetic": "savage_hook_ship_graveyard",
        "box": box,
        "hero_view": hero,
        "views": views,
        "exported": time.strftime("%Y-%m-%d"),
    }
    with open(os.path.join(out_dir, "station_meta.json"), "w", encoding="utf-8", newline="\n") as fh:
        json.dump(meta_doc, fh, indent=2)
    return {"box": box, "hero_view": hero, "views": views, "stats": world_doc["stats"]}


def _build_korona_station(biome: dict[str, Any], station: dict[str, Any], out_dir: str) -> dict[str, Any]:
    """Synthesize high-resolution (2.0 m core + 32 m FarTerrain) krator-world stations for all 9 Korona
    tepui, sima, bog, microclimate & Plant-Hell stations."""
    os.makedirs(out_dir, exist_ok=True)
    kind = str(station["synthetic"])
    half = 320.0
    step = 2.0
    box = [-half, -half, half, half]

    def eval_hw_col(x: float, z: float) -> tuple[float, float, tuple[float, float, float]]:
        n_mac = _fbm2(x * 0.0013, z * 0.0013, 8101)
        n_med = _fbm2(x * 0.0065, z * 0.0065, 8209)
        n_fin = _fbm2(x * 0.028, z * 0.028, 8317)

        if kind == "korona_summit":
            table = 1960.0 + 2.2 * n_mac + 0.95 * n_med + 0.32 * n_fin
            jx = abs(((x + 9.0 * n_med + 28.0) % 56.0) - 28.0)
            jz = abs(((z + 9.0 * n_med + 31.0) % 62.0) - 31.0)
            crev = max(1.0 - _sm01(1.8, 4.4, jx), 1.0 - _sm01(1.8, 4.4, jz)) * (1.0 - _sm01(95.0, 132.0, z))
            table -= 1.65 * crev

            st_x = 16.0 * math.sin(z * 0.017) + 5.0 * n_med
            st_d = abs(x - st_x)
            st_cut = (1.0 - _sm01(4.5, 13.5, st_d)) * (1.0 - _sm01(135.0, 152.0, z))
            table -= 1.55 * st_cut

            pool_k = 0.0
            for px, pz, pr in [(-48.0, -34.0, 22.0), (44.0, -18.0, 19.0), (-16.0, 56.0, 24.0), (58.0, 62.0, 18.0)]:
                pd = math.hypot(x - px + 3.5 * n_fin, z - pz + 3.5 * n_med)
                pk = 1.0 - _sm01(pr * 0.68, pr, pd)
                pool_k = max(pool_k, pk)
            table -= 1.35 * pool_k

            z_lip = 142.0 + 18.0 * math.sin(x * 0.011) + 9.0 * n_med - 14.0 * math.exp(-((x - st_x) / 22.0) ** 2)
            over = z - z_lip
            gorge_flr = 815.0 + 18.0 * n_mac + 6.0 * n_med - 0.04 * min(1200.0, max(0.0, over))
            if over <= 0.0:
                h = table
            else:
                drop_u = _sm01(0.0, 110.0, over)
                ledge_wob = -14.0 * math.sin(drop_u * math.pi * 3.0) * (1.0 - drop_u)
                h = table - (table - gorge_flr) * (drop_u ** 0.72) + ledge_wob

            if z > 1120.0:
                sib_k = _sm01(1120.0, 1340.0, z + 24.0 * n_med) ** 0.75
                h = h * (1.0 - sib_k) + (1920.0 + 14.0 * n_mac) * sib_k

            w = -1e9
            if over <= 2.0 and (pool_k > 0.35 or st_d < 7.2):
                w = 1958.85
            elif over > 115.0 and z < 1100.0 and st_d < 24.0:
                w = gorge_flr + 1.4

            silt_k = max(
                1.0 - _sm01(14.0, 28.0, math.hypot(x + 68.0, z + 12.0)),
                1.0 - _sm01(12.0, 25.0, math.hypot(x - 74.0, z - 44.0)),
            ) * (1.0 if over < -8.0 else 0.0)
            bog_k = max(pool_k, 1.0 - _sm01(18.0, 36.0, math.hypot(x + 22.0, z - 54.0))) * (1.0 if over < -6.0 else 0.0)
            c = _lerp3((0.055, 0.058, 0.062), (0.125, 0.118, 0.112), 0.45 + 0.45 * n_fin)
            if bog_k > 0.12:
                c = _lerp3(c, (0.095, 0.145, 0.055), bog_k * 0.85)
            if silt_k > 0.10:
                c = _lerp3(c, (0.16, 0.13, 0.075), silt_k * 0.82)
            if over > 1.0 and over < 118.0:
                bed = 0.5 + 0.5 * math.sin(h * 0.14 + n_med * 1.5)
                c_cliff = _lerp3((0.18, 0.15, 0.13), (0.34, 0.24, 0.17), bed)
                c = _lerp3(c, c_cliff, 0.90)
            elif over >= 118.0 and z < 1120.0:
                c = (0.05, 0.09, 0.04)
            return h, w, c

        if kind == "korona_sima":
            summit = 1860.0 + 2.0 * n_mac + 0.85 * n_med + 0.28 * n_fin
            dx = x - 6.0 + 5.5 * n_med
            dz = z + 8.0 + 5.5 * _fbm2(x * 0.008 + 2.3, z * 0.008, 8513)
            r = math.hypot(dx, dz)
            r_sima = 92.0

            n_st = abs(x - (8.0 + 10.0 * math.sin(z * 0.02)))
            if z < -r_sima + 4.0:
                summit -= 1.4 * (1.0 - _sm01(4.0, 11.0, n_st))

            if r >= r_sima + 16.0:
                h = summit
                r_far = math.hypot(x, z)
                if r_far > 980.0:
                    fk = _sm01(980.0, 1220.0, r_far) ** 0.78
                    h = h * (1.0 - fk) + (740.0 + 22.0 * n_mac) * fk
            else:
                wall_u = _sm01(r_sima - 14.0, r_sima + 12.0, r)
                flr_base = 1728.0 + 1.1 * n_med + 0.35 * n_fin
                isl_k = 1.0 - _sm01(22.0, 38.0, r)
                tal_k = _sm01(54.0, 74.0, r) * (1.0 - _sm01(76.0, 84.0, r))
                flr = flr_base + 3.1 * isl_k + 4.2 * tal_k
                step_ledge = -5.0 * math.sin(wall_u * math.pi * 2.0) * _sm01(0.15, 0.85, wall_u)
                h = flr + (summit - flr) * (wall_u ** 1.65) + step_ledge

            w = -1e9
            if r < r_sima - 14.0:
                w = 1729.45
            elif z < -r_sima + 2.0 and n_st < 6.5 and math.hypot(x, z) < 960.0:
                w = 1859.0

            c = _lerp3((0.055, 0.058, 0.064), (0.12, 0.115, 0.11), 0.45 + 0.45 * n_fin)
            if r < r_sima + 10.0 and r > r_sima - 16.0:
                bed = 0.5 + 0.5 * math.sin(h * 0.18 + n_fin)
                c = _lerp3((0.10, 0.14, 0.08), (0.28, 0.21, 0.16), bed)
            elif r <= r_sima - 16.0:
                c = _lerp3((0.035, 0.045, 0.028), (0.09, 0.16, 0.055), _sm01(1728.6, 1731.2, h))
            return h, w, c

        if kind == "korona_hollow":
            r_bowl = math.hypot(x * 0.92 + 12.0 * n_med, z * 1.04 + 12.0 * n_mac)
            flr = -668.0 + 0.55 * n_med + 0.22 * n_fin
            if r_bowl > 215.0:
                rk = _sm01(215.0, 390.0, r_bowl)
                wall_k = _sm01(390.0, 560.0, r_bowl) ** 0.80
                flr = flr + 36.0 * rk + 410.0 * wall_k

            p_axis = z - (-0.72 * x + 16.0 * math.sin(x * 0.022))
            path_k = (1.0 - _sm01(3.2, 8.5, abs(p_axis))) * (1.0 - _sm01(185.0, 230.0, r_bowl))

            pool_dep = 0.0
            for px, pz, pr in [
                (-38.0, -34.0, 23.0), (46.0, 28.0, 24.0), (-78.0, 22.0, 20.0),
                (76.0, -32.0, 21.0), (-12.0, 76.0, 22.0), (14.0, -82.0, 19.0), (-92.0, -74.0, 18.0)
            ]:
                pd = math.hypot(x - px + 3.0 * n_fin, z - pz + 3.0 * n_med)
                pk = (1.0 - _sm01(pr * 0.62, pr, pd)) * (1.0 - path_k * 0.95)
                pool_dep = max(pool_dep, pk)

            h = flr - 2.35 * pool_dep + 1.15 * path_k
            w = -668.15 if (pool_dep > 0.24 and r_bowl < 205.0) else -1e9

            c = _lerp3((0.032, 0.026, 0.024), (0.075, 0.095, 0.042), 0.4 + 0.5 * n_fin)
            if pool_dep > 0.08:
                c = _lerp3(c, (0.020, 0.018, 0.016), _sm01(0.08, 0.45, pool_dep))
            if path_k > 0.20:
                c = _lerp3(c, (0.22, 0.20, 0.17), path_k * 0.85)
            if r_bowl > 360.0:
                bed = 0.5 + 0.5 * math.sin(h * 0.12)
                c = _lerp3(c, _lerp3((0.16, 0.14, 0.13), (0.30, 0.22, 0.16), bed), _sm01(360.0, 440.0, r_bowl))
            return h, w, c

        if kind == "korona_planthell":
            flr = -1490.0 + 0.85 * n_med + 0.30 * n_fin
            d_dome = math.hypot(x + 255.0 + 12.0 * n_med, z + 245.0 + 12.0 * n_mac)
            dome_k = 1.0 - _sm01(135.0, 215.0, d_dome)
            apron_k = _sm01(175.0, 210.0, d_dome) * (1.0 - _sm01(215.0, 268.0, d_dome))
            dome_h = 138.0 * (dome_k ** 0.65) + 4.5 * math.sin(d_dome * 0.16) * dome_k

            sl_wave = math.sin(x * 0.032 + 1.4 * n_med) * math.cos(z * 0.029 - 1.2 * n_med)
            slough_k = _sm01(0.22, 0.52, sl_wave) * (1.0 - _sm01(255.0, 185.0, d_dome))

            pad_d = math.hypot(x + 56.0, z - 62.0)
            pad_k = 1.0 - _sm01(22.0, 36.0, pad_d)
            slough_k *= (1.0 - pad_k)

            h = flr + dome_h - 1.95 * slough_k
            h = h * (1.0 - pad_k) + (-1487.4) * pad_k

            wall_d = (0.65 * x + 0.76 * z) - 960.0 + 28.0 * n_mac
            if wall_d > 0.0:
                wk = _sm01(0.0, 480.0, wall_d) ** 0.76
                h += 2150.0 * wk

            w = -1490.25 if (slough_k > 0.30 and wall_d <= 0.0) else -1e9

            c = _lerp3((0.028, 0.036, 0.022), (0.065, 0.105, 0.038), 0.45 + 0.45 * n_fin)
            if dome_k > 0.04 or apron_k > 0.04:
                ob_band = 0.5 + 0.5 * math.sin(d_dome * 0.24 + h * 0.22)
                c_obs = _lerp3((0.035, 0.036, 0.044), (0.28, 0.27, 0.26), _sm01(0.72, 0.95, ob_band))
                c = _lerp3(c, c_obs, max(dome_k, apron_k * 0.85))
            if pad_k > 0.15:
                c = _lerp3(c, (0.14, 0.11, 0.075), pad_k * 0.82)
            if wall_d > 20.0:
                c = _lerp3(c, (0.22, 0.17, 0.14), _sm01(20.0, 220.0, wall_d))
            return h, w, c

        if kind == "korona_basin":
            shore_z = -18.0 + 22.0 * math.sin(x * 0.013) + 8.0 * n_med
            pen_k = 1.0 - _sm01(20.0, 38.0, math.hypot(x + 28.0, z + 26.0))
            inland = z - shore_z
            if inland < 0.0:
                h = 379.0 + max(-6.5, 0.08 * inland) + 0.4 * n_fin
            else:
                h = 379.2 + 0.032 * min(380.0, inland) + 1.4 * n_med + 0.35 * n_fin
            h = h * (1.0 - pen_k) + 380.15 * pen_k

            bog_d = math.hypot(x + 96.0 + 4.0 * n_fin, z - 78.0 + 4.0 * n_med)
            bog_k = 1.0 - _sm01(34.0, 56.0, bog_d)
            h = h * (1.0 - bog_k) + (378.75 + 0.35 * n_fin) * bog_k

            mesa_d = math.hypot(x + 310.0, z + 285.0)
            if mesa_d < 175.0:
                mk = (1.0 - _sm01(95.0, 175.0, mesa_d)) ** 0.72
                h += 245.0 * mk
            if z > 840.0:
                h += 920.0 * (_sm01(840.0, 1280.0, z) ** 0.78)

            w = 379.0 if (h < 378.95) else -1e9
            c = _lerp3((0.085, 0.165, 0.058), (0.14, 0.21, 0.085), 0.45 + 0.45 * n_fin)
            if bog_k > 0.15:
                c = _lerp3(c, (0.042, 0.048, 0.028), bog_k * 0.88)
            if mesa_d < 170.0 or z > 860.0:
                c = _lerp3(c, (0.20, 0.16, 0.13), 0.82)
            return h, w, c

        if kind == "korona_gorge":
            wadi_x = 22.0 * math.sin(z * 0.009) + 9.0 * n_med
            ax = abs(x - wadi_x)
            flr = -380.0 + 0.018 * ax + 1.8 * n_med + 0.45 * n_fin
            if ax > 195.0:
                wk = _sm01(195.0, 325.0, ax) ** 0.72
                ledge = -11.0 * math.sin(wk * math.pi * 3.0) * (1.0 - wk)
                h = flr + 445.0 * wk + ledge
            else:
                h = flr

            sp_d = math.hypot(x - 10.0 + 2.5 * n_fin, z + 12.0 + 2.5 * n_med)
            sp_pool = 1.0 - _sm01(16.0, 24.5, sp_d)
            sp_collar = (1.0 - _sm01(24.0, 44.0, sp_d)) * (1.0 - sp_pool)
            h = h - 2.4 * sp_pool - 0.55 * sp_collar
            w = -380.35 if sp_d < 23.0 else -1e9

            c = _lerp3((0.36, 0.21, 0.12), (0.46, 0.30, 0.18), 0.45 + 0.45 * n_fin)
            if sp_collar > 0.08 or sp_pool > 0.05:
                c = _lerp3(c, (0.038, 0.055, 0.028), min(1.0, (sp_collar + sp_pool) * 1.15))
            if ax > 198.0:
                bed = 0.5 + 0.5 * math.sin(h * 0.15 + n_med)
                c = _lerp3((0.20, 0.15, 0.13), (0.38, 0.25, 0.17), bed)
            return h, w, c

        if kind == "korona_trench":
            ridge_x = 18.0 * math.sin(z * 0.011) + 7.0 * n_med
            dx = x - ridge_x
            ax = abs(dx)
            crest = 1620.0 + 3.5 * n_mac + 1.2 * n_med + 26.0 * math.exp(-(((z + 68.0) / 42.0) ** 2)) * (1.0 - _sm01(18.0, 46.0, ax))
            if ax <= 36.0:
                h = crest - 0.08 * (ax ** 1.3)
            elif dx < -36.0:
                wu = _sm01(36.0, 420.0, -dx)
                bench = 34.0 * math.exp(-(((-dx - 108.0) / 36.0) ** 2))
                h = crest - 780.0 * (wu ** 0.85) + bench + 8.0 * math.sin(z * 0.045) * wu
            else:
                eu = _sm01(36.0, 390.0, dx)
                h = crest - 940.0 * (eu ** 0.82)

            seep_d = math.hypot(x - (ridge_x - 108.0), z - 16.0)
            if seep_d < 22.0:
                h -= 1.8 * (1.0 - _sm01(13.0, 22.0, seep_d))
            w = -1e9
            if seep_d < 17.5:
                w = h + 1.15
            elif dx > 420.0:
                w = 681.0

            if ax <= 38.0:
                c = _lerp3((0.09, 0.09, 0.095), (0.19, 0.17, 0.15), 0.5 + 0.4 * n_fin)
            elif dx < -38.0:
                c = _lerp3((0.048, 0.115, 0.042), (0.095, 0.165, 0.062), 0.45 + 0.45 * n_fin)
            elif dx > 385.0:
                c = _lerp3((0.68, 0.66, 0.62), (0.82, 0.80, 0.77), 0.5 + 0.4 * n_fin)
            else:
                c = _lerp3((0.34, 0.22, 0.14), (0.24, 0.17, 0.13), _sm01(40.0, 340.0, dx))
            return h, w, c

        if kind == "korona_hoar":
            plat = 3760.0 + 3.2 * n_mac + 1.15 * n_med + 0.35 * n_fin
            tarn_k = 0.0
            for px, pz, pr in [(22.0, -16.0, 42.0), (-58.0, 34.0, 18.0), (76.0, 44.0, 17.0), (-44.0, -72.0, 19.0), (82.0, -66.0, 16.0)]:
                pd = math.hypot(x - px + 3.0 * n_fin, z - pz + 3.0 * n_med)
                tarn_k = max(tarn_k, 1.0 - _sm01(pr * 0.65, pr, pd))
            h = plat - 2.1 * tarn_k

            z_lip = 178.0 + 16.0 * math.sin(x * 0.012) + 8.0 * n_med
            over = z - z_lip
            if over > 0.0:
                du = _sm01(0.0, 125.0, over)
                h = h - 680.0 * (du ** 0.74)

            w = 3758.95 if (tarn_k > 0.28 and over <= 0.0) else -1e9
            snow_k = _sm01(0.08, 0.52, n_med + 0.28) * (1.0 - tarn_k) * (1.0 if over <= 2.0 else 0.0)
            c = _lerp3((0.11, 0.115, 0.125), (0.20, 0.205, 0.215), 0.45 + 0.45 * n_fin)
            c = _lerp3(c, (0.72, 0.76, 0.82), snow_k * 0.78)
            if over > 2.0:
                ice_seep = math.exp(-(((x - 22.0) / 18.0) ** 2)) + math.exp(-(((x + 58.0) / 14.0) ** 2))
                c_cl = _lerp3((0.16, 0.16, 0.18), (0.48, 0.66, 0.82), min(1.0, ice_seep))
                c = _lerp3(c, c_cl, 0.90)
            return h, w, c

        cleft_cx = 14.0 * math.sin(z * 0.011) + 6.0 * n_med
        cleft_d = abs(x - cleft_cx)
        half_w = 82.0 + 14.0 * _sm01(140.0, 420.0, z)
        rim_y = 3620.0 + (2.0 if x > cleft_cx else 0.0) + 2.8 * n_mac + 1.0 * n_med + 0.32 * n_fin
        if cleft_d >= half_w + 22.0:
            h = rim_y
        else:
            cu = _sm01(half_w - 14.0, half_w + 18.0, cleft_d)
            flr_y = 3100.0 - 0.18 * max(0.0, z) + 3.5 * n_med
            ledge = -9.5 * math.sin(cu * math.pi * 3.0) * _sm01(0.15, 0.85, cu)
            h = flr_y + (rim_y - flr_y) * (cu ** 1.55) + ledge

        if z > 920.0:
            tk = _sm01(920.0, 1480.0, z) ** 0.78
            h = h * (1.0 - tk) + (-420.0 + 24.0 * n_mac) * tk

        w = (3103.5 - 0.18 * max(0.0, z)) if (cleft_d < half_w - 18.0 and z <= 920.0) else -1e9
        c = _lerp3((0.08, 0.082, 0.09), (0.17, 0.165, 0.155), 0.45 + 0.45 * n_fin)
        if cleft_d < half_w + 16.0 and cleft_d > half_w - 16.0:
            bed = 0.5 + 0.5 * math.sin(h * 0.13 + n_med)
            c = _lerp3((0.17, 0.14, 0.13), (0.34, 0.24, 0.17), bed)
        elif cleft_d <= half_w - 16.0:
            c = (0.04, 0.075, 0.038)
        return h, w, c

    nx = int(round((box[2] - box[0]) / step)) + 1
    nz = int(round((box[3] - box[1]) / step)) + 1
    heights: list[float] = []
    waters: list[float] = []
    uvs: list[float] = []
    cols: list[float] = []
    wet_any = False
    for j in range(nz):
        z = box[1] + j * step
        for i in range(nx):
            x = box[0] + i * step
            h, w, c = eval_hw_col(x, z)
            heights.append(h)
            waters.append(w)
            if w > h + 0.02:
                wet_any = True
            uvs.extend([i / float(nx - 1), j / float(nz - 1)])
            cols.extend([c[0], c[1], c[2]])

    hero_specs = {
        "korona_summit": [
            (-52.0, 82.0, 14.0, 142.0, "Black-Quartzite Summit Labyrinth & Tannin Cataract Lip"),
            (-86.0, -4.0, -64.0, -16.0, "Crimson Rainbow-Fan Silt Pocket & Gnarled Coin-Trees"),
            (-36.0, 38.0, -18.0, 54.0, "Tier-1 Summit Bog Lace-Pitchers & Sun-Pitchers"),
        ],
        "korona_sima": [
            (-18.0, -108.0, 8.0, -12.0, "Sima Collapse Rim & Plunging Tannin Waterfalls"),
            (-26.0, 14.0, 6.0, -8.0, "Inside the Sima Refugium Bog — Great Sundews & Dew-Curtains"),
        ],
        "korona_hollow": [
            (-54.0, 44.0, -18.0, -12.0, "Ham-Cairn Safe Causeway Through Sucking Bladder-Pools & Trap-Pads"),
            (18.0, 22.0, 44.0, 28.0, "Victoria Trap-Pad Jaws & Camouflaged Punji-Pit Moor"),
        ],
        "korona_planthell": [
            (-24.0, 26.0, -68.0, -34.0, "Sub-Canopy Plant Hell — Man-Eaters, Coil-Tendrils & Obsidian Dome"),
            (-86.0, 82.0, -56.0, 62.0, "Staked KT7 Carnivore-Milking Compound & Reagent Dryers"),
        ],
        "korona_basin": [
            (-64.0, 12.0, -18.0, -24.0, "Fertile Tiers' Lake, Toad-Men Reed Stage & Rainbow-Fan Shore"),
            (-118.0, 96.0, -94.0, 76.0, "Leached SW Sphagnum Bog Corner & Mid-Tier Traps"),
        ],
        "korona_gorge": [
            (-48.0, 32.0, 10.0, -12.0, "Dry Lee Gorge Dragon-Trees Converging on Carnivore Oasis Spring"),
            (-18.0, -42.0, 8.0, -14.0, "Oasis Spring Ambush Ring — Numbthorns, Bear-Traps & Bone Stakes"),
        ],
        "korona_trench": [
            (-24.0, 28.0, 2.0, -64.0, "Orographic Knife-Crest — Wet Windward Cloud Gullies vs Dry Salt Lee"),
            (-132.0, 36.0, -106.0, 16.0, "Windward Cloud-Seep Bench — Great Sundews & Glowing Lacefans"),
        ],
        "korona_hoar": [
            (-36.0, 32.0, 22.0, -16.0, "Hoar-Table Frozen Tarn, Frost-Tank Cryo-Urns & Velvet Cushions"),
            (-28.0, 152.0, 18.0, 182.0, "Hoar-Table Cliff Lip & Frozen Blue Seep-Line Icefalls"),
        ],
        "korona_silkhead": [
            (-104.0, 44.0, 62.0, -8.0, "Silkhead +3,620 m Rim, Golden-Cable Spider-Silk Spans & Gorge Winch"),
            (-112.0, -24.0, -86.0, -8.0, "Ham Pitch-Contour Rock-Cut Alcove & Colonial Silk-Spider Arbor"),
        ],
    }[kind]

    views: list[dict[str, Any]] = []
    for ex, ez, tx, tz, vname in hero_specs:
        eh, ew, _ = eval_hw_col(ex, ez)
        th, tw, _ = eval_hw_col(tx, tz)
        es = max(eh, ew)
        ts = max(th, tw)
        views.append({
            "name": vname,
            "pos": [round(ex, 1), round(es + 5.8, 1), round(ez, 1)],
            "target": [round(tx, 1), round(ts + 2.2, 1), round(tz, 1)],
            "agl": 5.8,
            "wet": False,
        })
    hero = views[0]

    world_doc: dict[str, Any] = {
        "format": "krator-world",
        "version": 1,
        "build": f"{biome['id']}-{station['id']}",
        "box": box,
        "origin": [0.0, 0.0, 0.0],
        "convention": {
            "units": "m",
            "up": "+Y",
            "lod": {"cell": 1200},
            "colours": {"materials": "linear", "stage": "linear"},
        },
        "sections": {
            "terrain": {"status": "ok"},
            "stage": {"status": "ok"},
            "items": {"status": "empty"},
            "buckets": {"status": "empty"},
        },
        "errors": [],
        "stats": {"items": 0, "instances": 0, "buckets": 0, "triangles": 0, "materials": 0, "textures": 0, "records": 0},
        "textures": [],
        "materials": [],
        "items": [],
        "buckets": [],
        "terrain": {
            "grid": {
                "x0": box[0],
                "z0": box[1],
                "step": step,
                "nx": nx,
                "nz": nz,
                "heights": _pack_float32(heights),
                "water": _pack_float32(waters) if wet_any else None,
            }
        },
        "stage": {
            "format": "krator-stage",
            "version": 1,
            "renderer": {"toneMapping": "ACESFilmic", "exposure": 1.0, "output": "sRGB"},
            "lights": {
                "directional": [{"dir": [-0.52, -0.68, -0.51], "colour": "#fff3dc", "intensity": 2.4, "shadow": True}],
                "hemisphere": [{"sky": "#8db7e8", "ground": "#34322c", "intensity": 0.65}],
                "ambient": [],
                "points": 0,
            },
            "fog": {"type": "exp2", "colour": "#b8c4cc", "density": 0.00018},
            "background": "#84accf",
            "environment": None,
            "scenes": 1,
            "sky": None,
            "ground": {
                "x0": box[0],
                "z0": box[1],
                "step": step,
                "nx": nx,
                "nz": nz,
                "uv": _pack_float32(uvs),
                "colour": _pack_float32(cols),
                "rays": "9/9",
                "mesh": f"{biome['id']}_{station['id']}_terrain",
                "material": {
                    "type": "MeshStandardMaterial",
                    "colour": "#ffffff",
                    "map": None,
                    "repeat": [1, 1],
                    "offset": [0, 0],
                    "flipY": True,
                    "vertexColours": True,
                    "roughness": 0.92,
                    "hooked": False,
                },
            },
        },
    }

    f_step = 32.0
    f_half = 2240.0
    f_nx = int(round((f_half * 2.0) / f_step)) + 1
    f_nz = f_nx
    f_h: list[float] = []
    f_w: list[float] = []
    f_c = bytearray(f_nx * f_nz * 3)
    f_wet = 0
    for j in range(f_nz):
        z = -f_half + j * f_step
        for i in range(f_nx):
            x = -f_half + i * f_step
            h, w, c = eval_hw_col(x, z)
            f_h.append(h)
            if w > h + 0.05:
                f_w.append(w)
                f_wet += 1
            else:
                f_w.append(-1e9)
            o = (j * f_nx + i) * 3
            f_c[o] = int(max(0.0, min(1.0, c[0])) * 255.0)
            f_c[o + 1] = int(max(0.0, min(1.0, c[1])) * 255.0)
            f_c[o + 2] = int(max(0.0, min(1.0, c[2])) * 255.0)

    far_doc = {
        "format": "krator-far-terrain",
        "x0": -f_half,
        "z0": -f_half,
        "step": f_step,
        "nx": f_nx,
        "nz": f_nz,
        "hole_box": box,
        "heights": _pack_float32(f_h),
        "water": _pack_float32(f_w) if f_wet > 0 else None,
        "colour_rgb8": _pack_u8(bytes(f_c)),
        "wet_cells": f_wet,
    }

    with open(os.path.join(out_dir, "world.json"), "w", encoding="utf-8", newline="\n") as fh:
        json.dump(world_doc, fh, separators=(",", ":"))
    with open(os.path.join(out_dir, "far_terrain.json"), "w", encoding="utf-8", newline="\n") as fh:
        json.dump(far_doc, fh, separators=(",", ":"))
    meta_doc_kr = {
        "biome": biome["id"],
        "station": station["id"],
        "source": f"{biome['source']}/PLAN.md (Godot-native tepui, microclimate & carnivore-spectrum station)",
        "synthetic": kind,
        "box": box,
        "hero_view": hero,
        "views": views,
        "exported": time.strftime("%Y-%m-%d"),
    }
    with open(os.path.join(out_dir, "station_meta.json"), "w", encoding="utf-8", newline="\n") as fh:
        json.dump(meta_doc_kr, fh, indent=2)
    return {"box": box, "hero_view": hero, "views": views, "stats": world_doc["stats"]}


def _build_clivobredos_station(biome: dict[str, Any], station: dict[str, Any], out_dir: str) -> dict[str, Any]:
    """Synthesize high-resolution (2.0 m core + 32 m FarTerrain) krator-world stations for all 6 Clivobredos
    ('The Cliff Lungs') scarp-foot, cloud-stair, paramo-mouth, husk-landslide, crest-hamlet & tin-flume stations."""
    os.makedirs(out_dir, exist_ok=True)
    kind = str(station["synthetic"])
    half = 320.0
    step = 2.0
    box = [-half, -half, half, half]

    def _lawn_mask(x: float, z: float, ox: float, oz: float, length: float, width: float) -> tuple[float, float]:
        # SE downwind plume along NW->SE wind vector (0.622, 0.783)
        wx, wz = 0.622, 0.783
        cx = ox + wx * (length * 0.5 + 8.0)
        cz = oz + wz * (length * 0.5 + 8.0)
        dx, dz = x - cx, z - cz
        u_par = (dx * wx + dz * wz) / max(length * 0.5, 1.0)
        u_perp = (-dx * wz + dz * wx) / max(width * 0.5, 1.0)
        qq = math.hypot(u_par, u_perp)
        return (1.0 - _sm01(0.70, 1.08, qq)), qq

    def eval_hw_col(x: float, z: float) -> tuple[float, float, tuple[float, float, float]]:
        n_mac = _fbm2(x * 0.0012, z * 0.0012, 9101)
        n_med = _fbm2(x * 0.0062, z * 0.0062, 9209)
        n_fin = _fbm2(x * 0.026, z * 0.026, 9317)

        if kind == "clivobredos_mouths":
            # +3,001 m E-W paramo lip (`z_rim ~ -56 m`) plunging 1,850 m north (`-Z`) into +1,250 m cloud sea!
            z_rim = -56.0 + 16.0 * math.sin(x * 0.011) + 7.5 * n_med
            for rx in (-128.0, -8.0, 118.0):
                z_rim += 14.0 * math.exp(-((x - rx) / 24.0) ** 2)
            over = z_rim - z  # > 0 north of lip (down the 3 km scarp face)

            plat = 3001.0 + max(0.0, z - z_rim) * 0.028 + 3.2 * n_mac + 1.15 * n_med + 0.32 * n_fin
            # Paramo sphagnum bog hollow in SW plateau
            bog_d = math.hypot(x + 142.0 + 4.0 * n_med, z - 138.0 + 4.0 * n_fin)
            bog_k = (1.0 - _sm01(24.0, 42.0, bog_d)) * (1.0 if over < -12.0 else 0.0)
            plat -= 1.85 * bog_k

            # Dug `uelos` karst-spring wells SE of Live Mouth #0 (-8, -42) and Live Mouth #1 (118, -40)
            w0_d = math.hypot(x - 4.5, z + 26.5)
            w1_d = math.hypot(x - 129.0, z + 24.5)
            well_k = max(1.0 - _sm01(3.8, 7.2, w0_d), 1.0 - _sm01(3.2, 6.2, w1_d)) * (1.0 if over < 2.0 else 0.0)
            plat -= 1.65 * well_k

            if over <= 0.0:
                h = plat
            else:
                drop_u = _sm01(0.0, 1850.0, over)
                bench = -22.0 * math.sin(drop_u * math.pi * 6.0) * _sm01(0.03, 0.18, drop_u) * (1.0 - drop_u)
                rav = 0.0
                for rx in (-128.0, -8.0, 118.0):
                    rav = max(rav, math.exp(-((x - rx - 9.0 * math.sin(over * 0.012)) / 26.0) ** 2))
                scarp_flr = 1140.0 + 20.0 * n_mac + 6.0 * n_med
                h = plat - (plat - scarp_flr) * (drop_u ** 0.74) + bench - 34.0 * rav * _sm01(6.0, 120.0, over)

            w = -1e9
            if over <= 1.0 and (w0_d < 5.4 or w1_d < 4.6):
                w = 2999.95
            elif bog_k > 0.42:
                w = 2999.85

            # SE Gunglomagos emerald breath-meadow plumes downwind of live mouths #0 & #1 (0 lawn at dead husk #-128!)
            l0_w, q0 = _lawn_mask(x, z, -8.0, -42.0, 168.0, 54.0)
            l1_w, q1 = _lawn_mask(x, z, 118.0, -40.0, 136.0, 44.0)
            lawn_w = max(l0_w, l1_w) * (1.0 if over < 2.0 else 0.0)
            frost_rim = max(
                _sm01(0.75, 1.0, q0) * (1.0 - _sm01(1.0, 1.16, q0)),
                _sm01(0.75, 1.0, q1) * (1.0 - _sm01(1.0, 1.16, q1)),
            ) * (1.0 if over < 2.0 else 0.0)

            c = _lerp3((0.18, 0.16, 0.10), (0.26, 0.22, 0.13), 0.45 + 0.45 * n_fin)  # golden-olive paramo tussock
            if bog_k > 0.10:
                c = _lerp3(c, (0.14, 0.18, 0.07), bog_k * 0.88)
            if lawn_w > 0.04:
                c = _lerp3(c, (0.09, 0.24, 0.065), lawn_w * 0.92)  # vivid jungle-green Gunglomagos lawn!
            if frost_rim > 0.05:
                c = _lerp3(c, (0.28, 0.22, 0.12), frost_rim * 0.65)
            for mx, mz in ((-8.0, -42.0), (118.0, -40.0)):
                cd = math.hypot(x - mx, z - mz)
                if cd < 14.0:
                    c = _lerp3(c, (0.045, 0.052, 0.042), 1.0 - _sm01(6.0, 14.0, cd))  # dark wet condensate mat
            if over > 4.0:
                c = _lerp3((0.14, 0.13, 0.12), (0.24, 0.22, 0.20), 0.5 + 0.4 * n_med)
            return h, w, c

        if kind == "clivobredos_bells":
            # +529 m hyperjungle scarp foot (`z < 24 m` canopy floor; `z > 24 m` steep 2,800 m megabreccia scarp rising south!)
            up = z - (24.0 + 12.0 * math.sin(x * 0.013) + 6.5 * n_med)
            flr = 529.0 + 2.4 * n_mac + 0.95 * n_med + 0.28 * n_fin - max(0.0, -up) * 0.018
            for px, pz, pr in ((-12.0, -6.0, 10.5), (86.0, -2.0, 9.5)):
                pd = math.hypot(x - px + 2.0 * n_fin, z - pz + 2.0 * n_med)
                flr -= 1.35 * (1.0 - _sm01(pr * 0.55, pr, pd))

            if up <= 0.0:
                h = flr
            else:
                talus = 38.0 * _sm01(0.0, 68.0, up)
                wall_u = _sm01(34.0, 2100.0, up)
                bench = -24.0 * math.sin(wall_u * math.pi * 7.0) * _sm01(0.04, 0.25, wall_u)
                rav = 0.0
                for rx in (-105.0, -12.0, 86.0):
                    rav = max(rav, math.exp(-((x - rx - 8.0 * math.sin(up * 0.014)) / 25.0) ** 2))
                h = flr + talus + 2650.0 * (wall_u ** 0.82) + bench - 30.0 * rav * _sm01(12.0, 95.0, up)

            w = -1e9
            for px, pz, pr in ((-12.0, -6.0, 8.2), (86.0, -2.0, 7.4)):
                if math.hypot(x - px, z - pz) < pr and up < 4.0:
                    w = 528.25

            c = _lerp3((0.045, 0.085, 0.038), (0.095, 0.145, 0.058), 0.45 + 0.45 * n_fin)
            if up > 28.0:
                moss_k = 1.0 - _sm01(60.0, 380.0, up)
                c_rock = _lerp3((0.13, 0.125, 0.12), (0.22, 0.20, 0.18), 0.5 + 0.4 * n_med)
                c = _lerp3(c_rock, (0.07, 0.13, 0.05), moss_k * 0.55)
            return h, w, c

        if kind == "clivobredos_stair":
            # +2,023 m mid-face cloud-belt benches & twin ravines (`x ~ -16` live stair lung; `x ~ +48` husk bridge ravine!)
            # Continuous north-facing scarp rising from +1,050 m (`-Z`) up to +3,260 m (`+Z`), centered at +2,023 m at `z = 0`!
            u_sc = clamp_u = max(0.0, min(1.0, (z + 1850.0) / 3700.0))
            base_sc = 1040.0 + 2220.0 * (clamp_u ** 0.92) + 8.0 * n_mac + 2.2 * n_med + 0.45 * n_fin
            # 3 broad slump benches inside core view (`z ~ -118, 0, +122`) so spiral cloud forest & stair landings stand proudly
            for bz in (-118.0, 0.0, 122.0):
                bk = math.exp(-((z - bz) / 36.0) ** 2)
                base_sc -= (z - bz) * 0.48 * bk

            rav1_x = -16.0 + 9.0 * math.sin(z * 0.013)
            rav2_x = 48.0 + 7.0 * math.cos(z * 0.015)
            r1 = math.exp(-((x - rav1_x) / 21.0) ** 2)
            r2 = math.exp(-((x - rav2_x) / 16.5) ** 2)
            h = base_sc - 18.0 * r1 - 22.0 * r2

            w = -1e9
            c = _lerp3((0.065, 0.125, 0.048), (0.12, 0.175, 0.072), 0.45 + 0.45 * n_fin)
            if r1 > 0.35 or r2 > 0.35 or abs(z) > 165.0:
                c = _lerp3(c, (0.14, 0.135, 0.128), 0.68)
            return h, w, c

        if kind == "clivobredos_husks":
            # +2,380 m landslide husk-chute & intact eastern buttress (`(64, 78)` +2,464 m) bearing taboo Levtobredos mirror lung + Levtonemetos shrine!
            z_rim = 92.0 + 12.0 * math.sin(x * 0.012) + 6.0 * n_med
            over = z_rim - z
            plat = 2464.0 + max(0.0, z - z_rim) * 0.025 + 2.8 * n_mac + 1.0 * n_med + 0.32 * n_fin

            # Untouched Levtonemetos mirror-mouth `uelos` pool at (75.5, 93.5)
            mw_d = math.hypot(x - 75.5, z - 93.5)
            plat -= 1.55 * (1.0 - _sm01(3.4, 6.4, mw_d)) * (1.0 if over < 4.0 else 0.0)

            chute_w = math.exp(-((x + 12.0 - 10.0 * math.sin(z * 0.01)) / 64.0) ** 2)
            if over <= 0.0:
                h = plat - 14.0 * chute_w * _sm01(-28.0, 0.0, -over)
            else:
                # Gently sloping 22 deg sturzstrom talus fan inside core (`over = 0..240 m`) before plunging down scarp!
                talus_drop = 155.0 * _sm01(0.0, 240.0, over) + 1150.0 * (_sm01(220.0, 1750.0, over) ** 0.78)
                buttress_lift = 34.0 * math.exp(-((x - 64.0) / 36.0) ** 2) * (1.0 - _sm01(0.0, 260.0, over))
                rumble = 2.4 * n_fin * chute_w * _sm01(5.0, 80.0, over)
                h = plat - talus_drop + buttress_lift - 18.0 * chute_w * _sm01(0.0, 140.0, over) + rumble

            w = 2462.95 if (mw_d < 4.8 and over < 3.0) else -1e9
            l_mir, _ = _lawn_mask(x, z, 64.0, 82.0, 118.0, 38.0)
            c = _lerp3((0.16, 0.15, 0.13), (0.24, 0.22, 0.19), 0.45 + 0.45 * n_fin)  # pale megabreccia sturzstrom talus
            if over <= 0.0:
                c = _lerp3((0.16, 0.15, 0.10), (0.22, 0.19, 0.12), 0.5 + 0.4 * n_fin)
            if l_mir > 0.05 and over < 4.0:
                c = _lerp3(c, (0.09, 0.22, 0.065), l_mir * 0.88)
            return h, w, c

        if kind == "clivobredos_mariobredos":
            # +3,120 m Talovolci crest-well hamlet round Marios Bredos (`(-14, -76)`), stone uelos cistern `(-1.5, -55)` & 4 stepped drystone breath-terraces!
            z_rim = -86.0 + 14.0 * math.sin(x * 0.011) + 6.0 * n_med + 12.0 * math.exp(-((x + 14.0) / 24.0) ** 2)
            over = z_rim - z
            plat = 3120.0 + max(0.0, z - z_rim) * 0.022 + 2.4 * n_mac + 0.85 * n_med + 0.25 * n_fin

            # Stepped fog-irrigated drystone crop terraces (`x in [-6..+66], z in [-38..+26]`)
            in_terr = (1.0 - _sm01(30.0, 38.0, abs(x - 30.0))) * (1.0 - _sm01(28.0, 35.0, abs(z + 6.0)))
            if in_terr > 0.02 and over < -4.0:
                t_step = math.floor((z + 38.0) / 15.0) * 1.15 + 3120.4
                plat = plat * (1.0 - in_terr * 0.88) + t_step * (in_terr * 0.88)

            # Stone-lined `uelos` reservoir SE of Marios Bredos at (-1.5, -55.0)
            res_d = math.hypot(x + 1.5, z + 55.0)
            plat -= 1.85 * (1.0 - _sm01(5.2, 8.6, res_d)) * (1.0 if over < 2.0 else 0.0)

            if over <= 0.0:
                h = plat
            else:
                drop_u = _sm01(0.0, 1880.0, over)
                rav = math.exp(-((x + 14.0 - 8.0 * math.sin(over * 0.012)) / 26.0) ** 2)
                h = plat - 1960.0 * (drop_u ** 0.74) - 32.0 * rav * _sm01(6.0, 120.0, over)

            w = 3119.05 if (res_d < 6.6 and over < 1.0) else -1e9
            lm_w, _ = _lawn_mask(x, z, -14.0, -76.0, 195.0, 66.0)
            c = _lerp3((0.18, 0.16, 0.10), (0.25, 0.21, 0.13), 0.45 + 0.45 * n_fin)
            if lm_w > 0.04 and over < 2.0:
                c = _lerp3(c, (0.09, 0.23, 0.068), lm_w * 0.86)
            if in_terr > 0.25 and over < -4.0:
                c = _lerp3(c, (0.12, 0.18, 0.075), in_terr * 0.75)  # cultivated woad/weld/frostoat terrace loam
            if math.hypot(x + 36.0, z + 34.0) < 28.0 and over < -4.0:
                c = _lerp3(c, (0.17, 0.15, 0.13), 0.72)  # compacted hamlet flagstone & cobble yard
            if over > 4.0:
                c = _lerp3((0.14, 0.13, 0.12), (0.24, 0.22, 0.20), 0.5 + 0.4 * n_med)
            return h, w, c

        # `clivobredos_tin_flume` (+740 m Gowld Bruk cassiterite placer bar, viaduct pier & lower intake bells!)
        up_tf = z - (42.0 + 10.0 * math.sin(x * 0.014) + 5.5 * n_med)
        bench_h = 740.0 + 1.8 * n_mac + 0.75 * n_med + 0.24 * n_fin - max(0.0, -up_tf) * 0.016
        st_x = -22.0 + 16.0 * math.sin(z * 0.015) + 3.5 * n_med
        st_d = abs(x - st_x)
        st_cut = 1.0 - _sm01(6.5, 16.5, st_d)
        bench_h -= 2.15 * st_cut * (1.0 - _sm01(45.0, 90.0, up_tf))

        if up_tf <= 0.0:
            h = bench_h
        else:
            talus_tf = 34.0 * _sm01(0.0, 62.0, up_tf)
            wall_tf = _sm01(32.0, 2050.0, up_tf)
            rav_tf = max(
                math.exp(-((x - 34.0) / 24.0) ** 2),
                math.exp(-((x + 78.0) / 24.0) ** 2),
                math.exp(-((x - st_x) / 20.0) ** 2),
            )
            h = bench_h + talus_tf + 2480.0 * (wall_tf ** 0.82) - 28.0 * rav_tf * _sm01(10.0, 95.0, up_tf)

        w = (bench_h + 2.15 * st_cut - 0.85) if (st_d < 9.2 and up_tf < 18.0) else -1e9
        c = _lerp3((0.055, 0.105, 0.044), (0.105, 0.155, 0.064), 0.45 + 0.45 * n_fin)
        if st_d < 19.0 and up_tf < 24.0:
            c = _lerp3(c, (0.18, 0.16, 0.14), 1.0 - _sm01(8.0, 19.0, st_d))  # cassiterite gravel bar
        if up_tf > 26.0:
            c = _lerp3((0.13, 0.125, 0.12), (0.22, 0.20, 0.18), 0.5 + 0.4 * n_med)
        return h, w, c

    nx = int(round((box[2] - box[0]) / step)) + 1
    nz = int(round((box[3] - box[1]) / step)) + 1
    heights: list[float] = []
    waters: list[float] = []
    uvs: list[float] = []
    cols: list[float] = []
    wet_any = False
    for j in range(nz):
        z = box[1] + j * step
        for i in range(nx):
            x = box[0] + i * step
            h, w, c = eval_hw_col(x, z)
            heights.append(h)
            waters.append(w)
            if w > h + 0.02:
                wet_any = True
            uvs.extend([i / float(nx - 1), j / float(nz - 1)])
            cols.extend([c[0], c[1], c[2]])

    hero_specs = {
        "clivobredos_mouths": [
            (-36.0, -14.0, -4.0, -44.0, "Paramo Lip — Steaming Uxomouthos Mouth, Uelos Well & Cloud Sea"),
            (28.0, 22.0, 42.0, 38.0, "Gunglomagos Fall-Out Lawn, Dew-Coils, Plume-Chalices & Rime-Scrolls"),
        ],
        "clivobredos_bells": [
            (-34.0, -24.0, -12.0, 26.0, "Andemouthos Intake Bells & Violet Strainer Fringes Among Hyperjungle Crowns"),
            (58.0, -22.0, 86.0, 24.0, "East Bell Drip-Apron, Draft-Horns & Sump-Sieve Mats"),
        ],
        "clivobredos_stair": [
            (-42.0, -34.0, -14.0, 22.0, "Cloud-Belt Ravine — Bredoladra Lung-Stair & Spiral Cloud Forest"),
            (22.0, -36.0, 48.0, -8.0, "Fallen 8 m Huscos Dead-Lung Ravine Bridge & Husk-Velvet"),
        ],
        "clivobredos_husks": [
            (-38.0, -56.0, -8.0, 12.0, "Sturzstrom Husk-Talus Chute & Regenerating Young Pioneer Lungs"),
            (38.0, 108.0, 64.0, 82.0, "Taboo Left-Handed Levtobredos Mirror Lung & Levtonemetos Omen Shrine"),
        ],
        "clivobredos_mariobredos": [
            (-46.0, -42.0, -10.0, -68.0, "Marios Bredos Great Mouth, Lung-Stair Guardhouse & Uelos Cistern"),
            (-8.0, 28.0, 28.0, -8.0, "Fog-Irrigated Rinolinos Terraces, Ropewalk & Comb-Press House"),
        ],
        "clivobredos_tin_flume": [
            (-48.0, -44.0, 16.0, 28.0, "Gowld Bruk Cassiterite Sluice, Ancient Viaduct Pier & Lower Bells"),
            (8.0, 6.0, 34.0, 42.0, "Lower 1.46 atm Violet-Teal Intake Bell & Timber-Flume Mill"),
        ],
    }[kind]

    views: list[dict[str, Any]] = []
    for ex, ez, tx, tz, vname in hero_specs:
        eh, ew, _ = eval_hw_col(ex, ez)
        th, tw, _ = eval_hw_col(tx, tz)
        es = max(eh, ew)
        ts = max(th, tw)
        views.append({
            "name": vname,
            "pos": [round(ex, 1), round(es + 5.4, 1), round(ez, 1)],
            "target": [round(tx, 1), round(ts + 2.4, 1), round(tz, 1)],
            "agl": 5.4,
            "wet": False,
        })
    hero = views[0]

    world_doc: dict[str, Any] = {
        "format": "krator-world",
        "version": 1,
        "build": f"{biome['id']}-{station['id']}",
        "box": box,
        "origin": [0.0, 0.0, 0.0],
        "convention": {
            "units": "m",
            "up": "+Y",
            "lod": {"cell": 1200},
            "colours": {"materials": "linear", "stage": "linear"},
        },
        "sections": {
            "terrain": {"status": "ok"},
            "stage": {"status": "ok"},
            "items": {"status": "empty"},
            "buckets": {"status": "empty"},
        },
        "errors": [],
        "stats": {"items": 0, "instances": 0, "buckets": 0, "triangles": 0, "materials": 0, "textures": 0, "records": 0},
        "textures": [],
        "materials": [],
        "items": [],
        "buckets": [],
        "terrain": {
            "grid": {
                "x0": box[0],
                "z0": box[1],
                "step": step,
                "nx": nx,
                "nz": nz,
                "heights": _pack_float32(heights),
                "water": _pack_float32(waters) if wet_any else None,
            }
        },
        "stage": {
            "format": "krator-stage",
            "version": 1,
            "renderer": {"toneMapping": "ACESFilmic", "exposure": 1.0, "output": "sRGB"},
            "lights": {
                "directional": [{"dir": [-0.42, -0.70, 0.58], "colour": "#fff4de", "intensity": 2.4, "shadow": True}],
                "hemisphere": [{"sky": "#8db7e8", "ground": "#34322c", "intensity": 0.65}],
                "ambient": [],
                "points": 0,
            },
            "fog": {"type": "exp2", "colour": "#b8c6d0", "density": 0.00016},
            "background": "#84accf",
            "environment": None,
            "scenes": 1,
            "sky": None,
            "ground": {
                "x0": box[0],
                "z0": box[1],
                "step": step,
                "nx": nx,
                "nz": nz,
                "uv": _pack_float32(uvs),
                "colour": _pack_float32(cols),
                "rays": "9/9",
                "mesh": f"{biome['id']}_{station['id']}_terrain",
                "material": {
                    "type": "MeshStandardMaterial",
                    "colour": "#ffffff",
                    "map": None,
                    "repeat": [1, 1],
                    "offset": [0, 0],
                    "flipY": True,
                    "vertexColours": True,
                    "roughness": 0.92,
                    "hooked": False,
                },
            },
        },
    }

    f_step = 32.0
    f_half = 2240.0
    f_nx = int(round((f_half * 2.0) / f_step)) + 1
    f_nz = f_nx
    f_h: list[float] = []
    f_w: list[float] = []
    f_c = bytearray(f_nx * f_nz * 3)
    f_wet = 0
    for j in range(f_nz):
        z = -f_half + j * f_step
        for i in range(f_nx):
            x = -f_half + i * f_step
            h, w, c = eval_hw_col(x, z)
            f_h.append(h)
            if w > h + 0.05:
                f_w.append(w)
                f_wet += 1
            else:
                f_w.append(-1e9)
            o = (j * f_nx + i) * 3
            f_c[o] = int(max(0.0, min(1.0, c[0])) * 255.0)
            f_c[o + 1] = int(max(0.0, min(1.0, c[1])) * 255.0)
            f_c[o + 2] = int(max(0.0, min(1.0, c[2])) * 255.0)

    far_doc = {
        "format": "krator-far-terrain",
        "x0": -f_half,
        "z0": -f_half,
        "step": f_step,
        "nx": f_nx,
        "nz": f_nz,
        "hole_box": box,
        "heights": _pack_float32(f_h),
        "water": _pack_float32(f_w) if f_wet > 0 else None,
        "colour_rgb8": _pack_u8(bytes(f_c)),
        "wet_cells": f_wet,
    }

    with open(os.path.join(out_dir, "world.json"), "w", encoding="utf-8", newline="\n") as fh:
        json.dump(world_doc, fh, separators=(",", ":"))
    with open(os.path.join(out_dir, "far_terrain.json"), "w", encoding="utf-8", newline="\n") as fh:
        json.dump(far_doc, fh, separators=(",", ":"))
    meta_doc_cb = {
        "biome": biome["id"],
        "station": station["id"],
        "source": f"{biome['source']}/PLAN.md (Godot-native Cliff-Lungs scarp, breath-guild & Talovolci station)",
        "synthetic": kind,
        "box": box,
        "hero_view": hero,
        "views": views,
        "exported": time.strftime("%Y-%m-%d"),
    }
    with open(os.path.join(out_dir, "station_meta.json"), "w", encoding="utf-8", newline="\n") as fh:
        json.dump(meta_doc_cb, fh, indent=2)
    return {"box": box, "hero_view": hero, "views": views, "stats": world_doc["stats"]}


def _write_synth_world_bundle(
    biome: dict[str, Any],
    station: dict[str, Any],
    out_dir: str,
    eval_hw_col: Any,
    hero_specs: list[tuple[float, float, float, float, str]],
    source_note: str,
    half: float = 320.0,
    step: float = 2.0,
    agl: float = 5.6,
    far_half: float = 2240.0,
    far_step: float = 32.0,
) -> dict[str, Any]:
    """Shared 2.0 m core + 32.0 m FarTerrain synthetic station bundle writer."""
    os.makedirs(out_dir, exist_ok=True)
    kind = str(station["synthetic"])
    box = [-half, -half, half, half]
    nx = int(round((box[2] - box[0]) / step)) + 1
    nz = int(round((box[3] - box[1]) / step)) + 1
    heights: list[float] = []
    waters: list[float] = []
    uvs: list[float] = []
    cols: list[float] = []
    wet_any = False
    for j in range(nz):
        z = box[1] + j * step
        for i in range(nx):
            x = box[0] + i * step
            h, w, c = eval_hw_col(x, z)
            heights.append(h)
            waters.append(w)
            if w > h + 0.02:
                wet_any = True
            uvs.extend([i / float(nx - 1), j / float(nz - 1)])
            cols.extend([c[0], c[1], c[2]])

    views: list[dict[str, Any]] = []
    for ex, ez, tx, tz, vname in hero_specs:
        eh, ew, _ = eval_hw_col(ex, ez)
        th, tw, _ = eval_hw_col(tx, tz)
        es = max(eh, ew)
        ts = max(th, tw)
        views.append({
            "name": vname,
            "pos": [round(ex, 1), round(es + agl, 1), round(ez, 1)],
            "target": [round(tx, 1), round(ts + 2.4, 1), round(tz, 1)],
            "agl": agl,
            "wet": False,
        })
    hero = views[0]

    world_doc: dict[str, Any] = {
        "format": "krator-world",
        "version": 1,
        "build": f"{biome['id']}-{station['id']}",
        "box": box,
        "origin": [0.0, 0.0, 0.0],
        "convention": {
            "units": "m",
            "up": "+Y",
            "lod": {"cell": 1200},
            "colours": {"materials": "linear", "stage": "linear"},
        },
        "sections": {
            "terrain": {"status": "ok"},
            "stage": {"status": "ok"},
            "items": {"status": "empty"},
            "buckets": {"status": "empty"},
        },
        "errors": [],
        "stats": {"items": 0, "instances": 0, "buckets": 0, "triangles": 0, "materials": 0, "textures": 0, "records": 0},
        "textures": [],
        "materials": [],
        "items": [],
        "buckets": [],
        "terrain": {
            "grid": {
                "x0": box[0],
                "z0": box[1],
                "step": step,
                "nx": nx,
                "nz": nz,
                "heights": _pack_float32(heights),
                "water": _pack_float32(waters) if wet_any else None,
            }
        },
        "stage": {
            "format": "krator-stage",
            "version": 1,
            "renderer": {"toneMapping": "ACESFilmic", "exposure": 1.0, "output": "sRGB"},
            "lights": {
                "directional": [{"dir": [-0.48, -0.71, -0.51], "colour": "#fff3de", "intensity": 2.35, "shadow": True}],
                "hemisphere": [{"sky": "#8ab5e6", "ground": "#36312a", "intensity": 0.64}],
                "ambient": [],
                "points": 0,
            },
            "fog": {"type": "exp2", "colour": "#b8c3cc", "density": 0.00016},
            "background": "#84accf",
            "environment": None,
            "scenes": 1,
            "sky": None,
            "ground": {
                "x0": box[0],
                "z0": box[1],
                "step": step,
                "nx": nx,
                "nz": nz,
                "uv": _pack_float32(uvs),
                "colour": _pack_float32(cols),
                "rays": "9/9",
                "mesh": f"{biome['id']}_{station['id']}_terrain",
                "material": {
                    "type": "MeshStandardMaterial",
                    "colour": "#ffffff",
                    "map": None,
                    "repeat": [1, 1],
                    "offset": [0, 0],
                    "flipY": True,
                    "vertexColours": True,
                    "roughness": 0.92,
                    "hooked": False,
                },
            },
        },
    }

    f_step = far_step
    f_half = far_half
    f_nx = int(round((f_half * 2.0) / f_step)) + 1
    f_nz = f_nx
    f_h: list[float] = []
    f_w: list[float] = []
    f_c = bytearray(f_nx * f_nz * 3)
    f_wet = 0
    for j in range(f_nz):
        z = -f_half + j * f_step
        for i in range(f_nx):
            x = -f_half + i * f_step
            h, w, c = eval_hw_col(x, z)
            f_h.append(h)
            if w > h + 0.05:
                f_w.append(w)
                f_wet += 1
            else:
                f_w.append(-1e9)
            o = (j * f_nx + i) * 3
            f_c[o] = int(max(0.0, min(1.0, c[0])) * 255.0)
            f_c[o + 1] = int(max(0.0, min(1.0, c[1])) * 255.0)
            f_c[o + 2] = int(max(0.0, min(1.0, c[2])) * 255.0)

    far_doc = {
        "format": "krator-far-terrain",
        "x0": -f_half,
        "z0": -f_half,
        "step": f_step,
        "nx": f_nx,
        "nz": f_nz,
        "hole_box": box,
        "heights": _pack_float32(f_h),
        "water": _pack_float32(f_w) if f_wet > 0 else None,
        "colour_rgb8": _pack_u8(bytes(f_c)),
        "wet_cells": f_wet,
    }

    with open(os.path.join(out_dir, "world.json"), "w", encoding="utf-8", newline="\n") as fh:
        json.dump(world_doc, fh, separators=(",", ":"))
    with open(os.path.join(out_dir, "far_terrain.json"), "w", encoding="utf-8", newline="\n") as fh:
        json.dump(far_doc, fh, separators=(",", ":"))
    meta_doc = {
        "biome": biome["id"],
        "station": station["id"],
        "source": source_note,
        "synthetic": kind,
        "box": box,
        "hero_view": hero,
        "views": views,
        "exported": time.strftime("%Y-%m-%d"),
    }
    with open(os.path.join(out_dir, "station_meta.json"), "w", encoding="utf-8", newline="\n") as fh:
        json.dump(meta_doc, fh, indent=2)
    return {"box": box, "hero_view": hero, "views": views, "stats": world_doc["stats"]}



def _painted_bed_rgb(strat_y: float) -> tuple[float, float, float]:
    """10-bed polychrome badland bentonite-clay palette from `paintedhighlands` KSTRATA."""
    beds = [
        (0.36, 0.21, 0.19),  # pink-rose clay
        (0.33, 0.31, 0.29),  # dove-grey clay
        (0.44, 0.38, 0.29),  # cream ash-marl
        (0.26, 0.12, 0.13),  # deep maroon mudstone
        (0.42, 0.31, 0.15),  # ochre-gold siltstone
        (0.27, 0.20, 0.26),  # mauve bentonite
        (0.25, 0.29, 0.26),  # green-grey clay
        (0.48, 0.45, 0.40),  # white volcanic ash
        (0.11, 0.10, 0.09),  # black lignite coal seam
        (0.14, 0.32, 0.28),  # rare celadonite-teal pigment bed
    ]
    pos = (strat_y * 0.16) % len(beds)
    i0 = int(math.floor(pos)) % len(beds)
    i1 = (i0 + 1) % len(beds)
    f = pos - math.floor(pos)
    t = _sm01(0.68, 0.96, f)
    return _lerp3(beds[i0], beds[i1], t)


def _build_paintedhighlands_station(biome: dict[str, Any], station: dict[str, Any], out_dir: str) -> dict[str, Any]:
    """Synthesize 2.0 m core + 32 m FarTerrain stations for Painted Highlands (`stripes`, `bloom`, `canyon`, `cliff`)."""
    kind = str(station["synthetic"])
    # NNW fold strike [-0.3827, -0.9239] & normal [0.9239, -0.3827] (`45-host-stage.js`)
    sx, sz = -0.3827, -0.9239
    nx_v, nz_v = 0.9239, -0.3827

    def eval_hw_col(x: float, z: float) -> tuple[float, float, tuple[float, float, float]]:
        u = x * nx_v + z * nz_v
        v = x * sx + z * sz
        n_mac = _fbm2(x * 0.0014, z * 0.0014, 4401)
        n_med = _fbm2(x * 0.0068, z * 0.0068, 4417)
        n_fin = _fbm2(x * 0.028, z * 0.028, 4433)
        rill = math.sin(u * 0.18 + 2.4 * n_med) * math.cos(v * 0.11 + 1.8 * n_fin)

        if kind == "painted_stripes":
            # +2,926 m folded Danxia hogback scarp (west `u < -36`), 10-bed polychrome clay hills (`u > -30`), & SSE strike wadi (`u ~ +74`)
            fold_dip = -u * 0.19 + 18.0 * math.sin(u * 0.0032)
            hog_u = u + 58.0 + 10.0 * math.sin(v * 0.009) + 5.5 * n_med
            if hog_u < 0.0:
                # West gentle 14-deg Danxia red-sandstone dip-slope rising toward hogback crest at `hog_u = 0`
                hog_lift = 68.0 * math.exp(-((hog_u + 18.0) / 145.0) ** 2) - hog_u * 0.14
            else:
                # Steep east-facing Danxia scarp face dropping onto badland bentonite clay hills
                scarp_k = 1.0 - _sm01(0.0, 34.0, hog_u)
                clay_hills = (16.0 * (0.5 + 0.5 * math.sin(u * 0.042 + 1.3 * n_mac)) + 7.5 * n_med + 1.6 * rill) * _sm01(12.0, 58.0, hog_u)
                hog_lift = 68.0 * scarp_k + clay_hills

            # SSE dry strike-valley wadi along `u_w ~ 78` with spring-melt pools
            wadi_u = u - (78.0 + 14.0 * math.sin(v * 0.011) + 5.0 * n_med)
            wadi_k = 1.0 - _sm01(8.0, 24.0, abs(wadi_u))
            h = 2926.0 + 5.5 * n_mac + hog_lift - 7.8 * wadi_k

            # Seasonal residual meltwater pools in deepest wadi scours
            pool_osc = math.sin(v * 0.036 + 1.2)
            w = 2919.65 if (abs(wadi_u) < 9.5 and pool_osc > 0.32 and abs(v) < 280.0) else -1e9

            strat_y = h - fold_dip
            if hog_u < 14.0:
                c = _lerp3((0.40, 0.17, 0.11), (0.52, 0.25, 0.15), 0.5 + 0.45 * math.sin(strat_y * 0.22 + n_fin))
            else:
                c = _painted_bed_rgb(strat_y + 2.2 * n_med)
            if wadi_k > 0.35:
                c = _lerp3(c, (0.34, 0.30, 0.24), wadi_k * 0.72)
            return h, w, c

        if kind == "painted_bloom":
            # +3,393 m syncline superbloom playa pan, west Danxia hogback scarp (`u < -135`), 3 stone-circle flats, & 26x7 m stepped teal quarry pit `(-14, 54)`
            rad_u = abs(u + 8.0)
            syn_lift = 0.0011 * (u * u) + 18.0 * _sm01(118.0, 260.0, rad_u) + 54.0 * _sm01(-115.0, -210.0, -u)
            playa_k = (1.0 - _sm01(88.0, 148.0, math.hypot(u * 0.92, v * 0.68)))
            rough_hills = (4.8 * n_mac + 2.2 * n_med + 0.55 * rill) * (1.0 - 0.86 * playa_k)
            h = 3393.0 + syn_lift + rough_hills

            # Stepped 26 m x 7 m celadonite-teal pigment quarry pit at (-14, 54), aligned with strike
            dx_p, dz_p = x + 14.0, z - 54.0
            pu = abs(dx_p * nx_v + dz_p * nz_v)
            pv = abs(dx_p * sx + dz_p * sz)
            pit_box = max(pu / 6.5, pv / 15.5)
            if pit_box < 1.35:
                # 4 crisp 0.9 m quarry benches down to -3.6 m
                raw_d = (1.0 - _sm01(0.35, 1.32, pit_box)) * 3.6
                stepped_d = math.floor(raw_d / 0.9 + 0.15) * 0.9
                h -= stepped_d

            # Thin 4 cm seasonal spring-melt water mirror in two shallow playa depressions (kept clear of stone circles & pit)
            m1 = math.hypot(x - 16.0, z + 10.0)
            m2 = math.hypot(x + 62.0, z - 14.0)
            w = -1e9
            if (m1 < 22.0 or m2 < 17.0) and pit_box > 1.5:
                h = min(h, 3392.84)
                w = 3392.92

            strat_y = h + 0.14 * u + 12.0 * math.sin(v * 0.008)
            c = _painted_bed_rgb(strat_y + 1.8 * n_med)
            if playa_k > 0.25:
                c = _lerp3(c, (0.28, 0.34, 0.18), playa_k * 0.45)  # spring flush across syncline clay pan
            if pit_box < 1.28:
                c = _lerp3((0.12, 0.36, 0.31), (0.20, 0.46, 0.40), 0.5 + 0.4 * n_fin)  # exposed celadonite-teal bed!
            elif u < -138.0:
                c = _lerp3((0.42, 0.18, 0.12), (0.54, 0.26, 0.16), 0.5 + 0.4 * n_fin)
            return h, w, c

        if kind == "painted_canyon":
            # +2,900 m floor -> +3,275 m rims: W-to-E Painted Canyon with 7 m clay-brown melt stream, 38-deg rilled clay lower slopes, +2,968 m contact benches & stepped Danxia upper cliffs
            cz = 18.0 * math.sin(x * 0.0085) + 6.5 * n_med
            dz = abs(z - cz)
            flr_y = 2900.0 - 0.006 * x + 0.35 * n_fin

            if dz < 13.0:
                # 26 m canyon floor with 7 m incised stream channel
                ch_k = 1.0 - _sm01(2.8, 5.8, dz)
                h = flr_y + 0.8 * _sm01(5.5, 13.0, dz) - 1.35 * ch_k
            elif dz < 96.0:
                # 38-deg rilled polychrome badland clay slope rising to sandstone-clay contact at +2,968 m
                t_cl = (dz - 13.0) / 83.0
                h = flr_y + 0.8 + 67.2 * (t_cl ** 0.94) + 2.4 * rill * math.sin(t_cl * math.pi)
            elif dz < 122.0:
                # 26 m-wide walkable contact bench (`+2,968..+2,972 m`) for Painted Men ledge villages!
                t_bn = (dz - 96.0) / 26.0
                h = flr_y + 68.0 + 4.2 * t_bn + 0.65 * n_fin
            else:
                # Stepped vertical Danxia red-sandstone upper canyon cliffs climbing to +3,275 m plateau rim
                t_up = _sm01(122.0, 295.0, dz)
                steps = -9.5 * math.sin(t_up * math.pi * 5.0) * (1.0 - t_up)
                h = flr_y + 72.2 + 302.0 * (t_up ** 0.76) + steps + 5.5 * n_mac

            w = (flr_y - 0.35) if dz < 4.6 else -1e9
            contact_y = flr_y + 69.0 + 3.0 * math.sin(x * 0.012)
            if dz < 7.5:
                c = (0.32, 0.25, 0.19)  # clay-silt bank
            elif h < contact_y:
                c = _painted_bed_rgb(h - 0.08 * u + 1.8 * n_med)
            else:
                c = _lerp3((0.40, 0.17, 0.11), (0.53, 0.26, 0.16), 0.5 + 0.45 * math.sin(h * 0.18 + n_fin))
            return h, w, c

        # `painted_cliff`: North-facing (`-Z`) 4-tier interfingered Danxia-over-badland canyon-mouth cliff wall (+1,950..+2,210 m in core; +516 m lake in -Z FarTerrain, +3,380 m rim in +Z FarTerrain)
        z_warp = z + 14.0 * math.sin(x * 0.011) + 5.5 * n_med
        # Continuous 4-step staircase climbing from north (-Z) to south (+Z)
        # Contacts / alcove benches at z ~ -165 (+1,962 m), z ~ -52 (+2,026 m), z ~ +58 (+2,094 m), z ~ +168 (+2,168 m)
        base_slope = 2062.0 + z_warp * 0.62 + 3.5 * n_mac
        stair_mod = 0.0
        for tz_c in (-165.0, -52.0, 58.0, 168.0):
            du = z_warp - tz_c
            # Flatten a 28 m contact bench & alcove apron at `tz_c`, then jump sharply up a 34 m Danxia cliff wall at `du in [12..36]`!
            bench_flat = math.exp(-((du) / 22.0) ** 2)
            stair_mod -= du * 0.54 * bench_flat
            cliff_jump = 24.0 * (_sm01(10.0, 34.0, du) - 0.5) * math.exp(-((du - 22.0) / 56.0) ** 2)
            stair_mod += cliff_jump

        h = base_slope + stair_mod + 0.85 * rill
        # Carve recessed KCARVE seep-alcove pockets & shallow spring basins along Tiers 2 & 3 inside core view
        w = -1e9
        for ax, az, ar, fl_y in ((-82.0, -48.0, 22.0, 2025.5), (14.0, -46.0, 25.0, 2026.0), (106.0, -50.0, 20.0, 2025.2), (-36.0, 62.0, 24.0, 2094.0), (68.0, 60.0, 22.0, 2093.6)):
            ad = math.hypot((x - ax) * 0.85, z - az)
            if ad < ar:
                ak = 1.0 - _sm01(ar * 0.52, ar, ad)
                h = h * (1.0 - ak * 0.88) + fl_y * (ak * 0.88)
                if math.hypot(x - ax, z - (az + 4.5)) < 4.4:
                    h -= 0.75
                    w = fl_y - 0.18

        if z < -340.0:
            # Plunge north into Korona's +516 m western canyon-mouth moat lake in FarTerrain!
            lk_t = _sm01(-340.0, -1450.0, z)
            h = h * (1.0 - lk_t) + (512.0 + 14.0 * n_mac) * lk_t
            if z < -1180.0 and h < 516.0:
                w = 516.0
        elif z > 340.0:
            rm_t = _sm01(340.0, 1850.0, z)
            h = h + 980.0 * (rm_t ** 0.85)

        # Interfingered Danxia red-sandstone cliff bands over 10-bed badland clay slopes
        band_phase = ((h - 1960.0) % 68.0) / 68.0
        if band_phase < 0.44:
            c = _painted_bed_rgb(h + 1.6 * n_med)
        else:
            c = _lerp3((0.41, 0.18, 0.12), (0.54, 0.26, 0.16), 0.5 + 0.45 * math.sin(h * 0.22 + n_fin))
        return h, w, c

    hero_specs = {
        "painted_stripes": [
            (46.0, -58.0, -34.0, 12.0, "Folded Danxia Hogback Scarp, Sandstone Fins & 10-Bed Polychrome Badlands"),
            (88.0, -18.0, 62.0, 48.0, "Strike-Valley Cobble Wadi, Spring-Melt Pool & Bed-Keyed Bloom Drifts"),
        ],
        "painted_bloom": [
            (-82.0, -64.0, -26.0, 8.0, "Syncline Superbloom Playa, Melt Sheen & Sacred Standing-Stone Circles"),
            (-48.0, 22.0, -14.0, 54.0, "Stepped 26x7 m Celadonite-Teal Pigment Quarry Pit & Ochre-Press Camp"),
        ],
        "painted_canyon": [
            (-112.0, -24.0, 28.0, 12.0, "560 m Painted Canyon Floor, Melt Stream, Polychrome Slopes & Contact Ledges"),
            (-56.0, -108.0, 18.0, -92.0, "North Contact-Bench Ledge Dwellings & Stepped Danxia Upper Cliffs"),
        ],
        "painted_cliff": [
            (-18.0, -78.0, 14.0, -44.0, "4-Tier Interfingered Canyon-Mouth Wall, Seep-Alcove Houses & Dogon Ladders"),
            (-64.0, -108.0, 8.0, -38.0, "Wide Canyon-Mouth Escarpment, Seep Alcoves & Hanging Gardens"),
        ],
    }[kind]

    return _write_synth_world_bundle(
        biome, station, out_dir, eval_hw_col, hero_specs,
        "biomes/paintedhighlands/PLAN.md (Godot-native folded Danxia/badland strata, superbloom & Painted Men station)",
    )


def _seg_dist_2d(ax: float, az: float, bx: float, bz: float, x: float, z: float) -> float:
    dx, dz = bx - ax, bz - az
    l2 = dx * dx + dz * dz
    t = max(0.0, min(1.0, ((x - ax) * dx + (z - az) * dz) / l2)) if l2 > 1e-9 else 0.0
    return math.hypot(x - (ax + dx * t), z - (az + dz * t))


def _build_arachnoids_station(biome: dict[str, Any], station: dict[str, Any], out_dir: str) -> dict[str, Any]:
    """Synthesize 2.0 m core + 32 m FarTerrain stations for Arachnoid Canyons (`nexus`, `fumarole`, `ledges`, `frostrim`)."""
    kind = str(station["synthetic"])

    def eval_hw_col(x: float, z: float) -> tuple[float, float, tuple[float, float, float]]:
        n_mac = _fbm2(x * 0.0014, z * 0.0014, 7701)
        n_med = _fbm2(x * 0.0068, z * 0.0068, 7717)
        n_fin = _fbm2(x * 0.028, z * 0.028, 7733)

        if kind == "arachnoids_nexus":
            # +660.6 m 3-spoke radial basalt-dike star-junction breached by 1,295 m3/s Ham-Tsek whitewater river (`x ~ 16*sin(z*0.01)`)
            # with 3 towering radial Fe-Ti basalt dike fins & (-95, 60) Hum Webgate toll-pier shelf!
            riv_x = 14.0 * math.sin(z * 0.011) + 4.0 * n_med
            riv_d = abs(x - riv_x)
            # Secondary cross-spoke slot canyon cutting ENE-WSW through `(0, 6)`
            slot2_d = abs(z - (6.0 + 0.42 * x + 8.0 * math.sin(x * 0.014)))
            gorge_d = min(riv_d, slot2_d * 1.15)

            bed_y = 659.2 - 0.004 * z + 0.35 * n_fin
            if gorge_d < 16.0:
                h = bed_y + 1.4 * _sm01(9.0, 16.0, gorge_d)
            else:
                wall_u = _sm01(16.0, 118.0, gorge_d)
                col_steps = -5.5 * math.sin(wall_u * math.pi * 6.0) * (1.0 - wall_u)
                h = bed_y + 1.4 + 128.0 * (wall_u ** 0.72) + col_steps + 9.0 * n_mac + 2.2 * n_med

            # 3 towering radial arch-rift-basalt dike ribs converging toward the central nexus shut-in (breached across the river channel!)
            dikes = [
                (-280.0, -165.0, -26.0, -14.0, 118.0),
                (26.0, 14.0, 285.0, 172.0, 124.0),
                (-255.0, 195.0, -30.0, 22.0, 112.0),
                (28.0, -20.0, 270.0, -190.0, 116.0),
                (-18.0, 34.0, -24.0, 290.0, 108.0),
            ]
            dike_k = 0.0
            bole_k = 0.0
            for ax, az, bx, bz, dh in dikes:
                dd = _seg_dist_2d(ax, az, bx, bz, x, z)
                dk = (1.0 - _sm01(4.5, 13.5, dd)) * _sm01(15.0, 28.0, riv_d)
                bk = _sm01(7.0, 13.0, dd) * (1.0 - _sm01(13.0, 21.0, dd)) * _sm01(16.0, 28.0, riv_d)
                if dk > 0.01:
                    h = max(h, bed_y + 24.0 + dh * (0.45 + 0.55 * dk) + 1.8 * n_fin)
                dike_k = max(dike_k, dk)
                bole_k = max(bole_k, bk)

            # Flatten Hum Webgate toll-pier rock shelf at (-95, 60) (`+694 m`, clear overlook of central bridge-webs!)
            pier_d = math.hypot(x + 95.0, z - 60.0)
            if pier_d < 26.0:
                pk = 1.0 - _sm01(14.0, 26.0, pier_d)
                h = h * (1.0 - pk * 0.90) + 694.0 * (pk * 0.90)

            w = (661.6 - 0.004 * z) if riv_d < 13.5 else -1e9
            c = _lerp3((0.12, 0.13, 0.14), (0.21, 0.22, 0.23), 0.45 + 0.45 * n_fin)  # dark Fe-Ti flood basalt
            if dike_k > 0.25:
                c = _lerp3(c, (0.06, 0.065, 0.075), dike_k * 0.85)  # glassy black vitrophyre selvage
            elif bole_k > 0.15:
                c = _lerp3(c, (0.36, 0.14, 0.10), bole_k * 0.82)  # baked brick-red contact bole!
            if gorge_d > 20.0 and h < 725.0 and dike_k < 0.2:
                c = _lerp3(c, (0.08, 0.19, 0.07), 0.48)  # warm slot moss & fern bench
            return h, w, c

        if kind == "arachnoids_fumarole":
            # +912.6 m inverted hydrothermal cauldron trough: 9102 torrent along `z ~ -116`, 9 monotone-descending turquoise step-pools,
            # 4 steaming sinter/sulfur fumarole mounds, and (112, -36) Hum cassiterite/gold placer bar!
            caul_r = math.hypot(x * 0.78, z * 0.92)
            rim_lift = 145.0 * (_sm01(148.0, 295.0, caul_r) ** 1.15)
            h = 916.5 + rim_lift + 3.6 * n_mac + 1.2 * n_med + 0.3 * n_fin

            # 9102 river channel along southern cauldron floor (`z ~ -116`)
            riv_z = -116.0 + 10.0 * math.sin(x * 0.011) + 3.5 * n_med
            riv_dz = abs(z - riv_z)
            if riv_dz < 22.0:
                h -= 6.2 * (1.0 - _sm01(9.0, 22.0, riv_dz))

            w = (913.4 - 0.004 * x) if riv_dz < 12.5 else -1e9
            c = _lerp3((0.14, 0.15, 0.15), (0.22, 0.21, 0.19), 0.45 + 0.45 * n_fin)

            # 9 monotone-descending basalt-weir turquoise step-pools (`+925.6 -> +916.0 m`) from NW `(-64, 24)` to SE `(64, -48)`!
            for idx_p in range(9):
                t_p = idx_p / 8.0
                px = -64.0 + t_p * 128.0 + 6.0 * math.sin(idx_p * 1.3)
                pz = 24.0 - t_p * 72.0 + 5.0 * math.cos(idx_p * 1.1)
                pr = 11.5 - 1.5 * (idx_p % 2)
                lvl = 925.6 - idx_p * 1.20
                pd = math.hypot((x - px) * 0.92, z - pz)
                if pd < pr + 3.2:
                    weir_lip = _sm01(pr - 1.4, pr + 0.4, pd) * (1.0 - _sm01(pr + 0.4, pr + 3.0, pd))
                    basin_k = 1.0 - _sm01(pr - 2.2, pr, pd)
                    p_flr = lvl - 0.92 * basin_k + 0.48 * weir_lip
                    h = h * (1.0 - _sm01(pr + 3.0, pr - 0.5, pd)) + p_flr * _sm01(pr + 3.0, pr - 0.5, pd)
                    if pd < pr - 0.45:
                        w = max(w, lvl)
                        c = (0.24, 0.42, 0.38)  # white-teal silica travertine pool bed
                    elif weir_lip > 0.15:
                        c = (0.34, 0.33, 0.30)  # basalt & sinter weir rim

            # 4 point fumarole sinter cones (`54..68.5 C`) along northern ring-fault bench
            for fx, fz, fh_m, tc in ((-18.0, 48.0, 3.8, 68.5), (-54.0, 62.0, 3.1, 64.0), (24.0, 56.0, 3.4, 61.5), (58.0, 34.0, 2.8, 56.0)):
                fd = math.hypot(x - fx, z - fz)
                if fd < 18.0:
                    cone = fh_m * math.exp(-((fd / 6.5) ** 2)) - 1.1 * math.exp(-((fd / 1.8) ** 2))
                    h += cone
                    sk = 1.0 - _sm01(3.0, 16.0, fd)
                    sinter_col = (0.64, 0.62, 0.56) if fd > 3.2 else (0.68, 0.58, 0.16)  # white silica apron + sulfur throat!
                    c = _lerp3(c, sinter_col, sk * 0.88)

            # Flatten Hum placer sluice gravel bar at (112, -36)
            bar_d = math.hypot(x - 112.0, z + 36.0)
            if bar_d < 22.0:
                bk2 = 1.0 - _sm01(12.0, 22.0, bar_d)
                h = h * (1.0 - bk2 * 0.85) + 916.2 * (bk2 * 0.85)
                c = _lerp3(c, (0.26, 0.24, 0.21), bk2 * 0.72)
            return h, w, c

        if kind == "arachnoids_ledges":
            # +1,629.0 m 6-tier horizontal-hex basalt colonnade & cream outland-tuff benches above a 970 m slot abyss (`z > 68` drops to +660 m in FarTerrain!)
            z_w = z + 12.0 * math.sin(x * 0.012) + 5.0 * n_med
            if z_w <= 68.0:
                # 6 stepped colonnade & cream-tuff stair benches rising from +1,612 m (`z_w = 68`) up to +1,775 m (`z_w = -260`)
                up_d = 68.0 - z_w
                tier_f = up_d / 52.0
                tier_i = math.floor(tier_f)
                in_t = tier_f - tier_i
                riser = _sm01(0.62, 0.94, in_t)
                h = 1612.0 + (tier_i + riser) * 26.0 + in_t * 3.2 + 2.4 * n_mac + 0.6 * n_fin
                is_tuff = (int(tier_i) % 2 == 1) and (in_t < 0.66)
            else:
                # Sheer 970 m chasm drop into the mist-filled Ham-Tsek slot abyss!
                drop_d = z_w - 68.0
                ab_u = _sm01(0.0, 920.0, drop_d)
                ledge_steps = -16.0 * math.sin(ab_u * math.pi * 6.0) * (1.0 - ab_u)
                h = 1612.0 - 952.0 * (ab_u ** 0.72) + ledge_steps + 7.5 * n_mac
                is_tuff = False

            # Cross-cutting radial basalt dike wall on east flank (`x ~ 118`)
            dk_e = abs(x - (118.0 - 0.14 * z))
            if dk_e < 14.0:
                dk_k = 1.0 - _sm01(4.5, 14.0, dk_e)
                h += 32.0 * dk_k

            # Recessed walkable smoky-quartz tension Kluft cleft at `(28, -18)` on main +1,629 m bench!
            kl_d = math.hypot((x - 28.0) * 1.4, (z + 18.0) * 0.55)
            if kl_d < 13.0:
                h -= 3.4 * (1.0 - _sm01(5.5, 13.0, kl_d))

            # Silver 9102 river ribbon 970 m below in FarTerrain (`z_w in [960..1040]`)
            w = 662.0 if (z_w > 940.0 and z_w < 1020.0 and h < 662.0) else -1e9
            if is_tuff:
                c = _lerp3((0.46, 0.41, 0.32), (0.56, 0.50, 0.39), 0.5 + 0.4 * n_fin)  # cream outland-tuff bench
            else:
                c = _lerp3((0.12, 0.13, 0.14), (0.21, 0.22, 0.24), 0.5 + 0.45 * n_fin)  # dark hex basalt colonnade
            if dk_e < 14.0:
                c = _lerp3(c, (0.06, 0.065, 0.075), 0.8)
            return h, w, c

        # `arachnoids_frostrim`: +4,784.3 m (0.88 atm, ET, -2 C) sorted-polygon granite felsenmeer pierced by 3 standing black
        # obsidian-vitrophyre dike hogbacks (15-22 m tall) above a sheer 2,000 m radial chasm drop (`z > 132 m`); ZERO standing water!
        lip_z = 132.0 + 14.0 * math.sin(x * 0.011) + 5.5 * n_med
        if z <= lip_z:
            # Gently rolling periglacial granite plateau (`+4,780..+4,805 m`)
            h = 4784.3 + (lip_z - z) * 0.032 + 4.8 * n_mac + 1.5 * n_med + 0.35 * n_fin
        else:
            # Sheer 2,000 m radial chasm drop into the southern graben!
            over = z - lip_z
            dr_u = _sm01(0.0, 1650.0, over)
            h = 4784.3 - 1980.0 * (dr_u ** 0.74) - 18.0 * math.sin(dr_u * math.pi * 5.0) * (1.0 - dr_u) + 11.0 * n_mac

        # 3 jet-black standing obsidian-vitrophyre dike hogbacks (15-22 m tall) piercing the granite plateau radially toward the chasm!
        hogbacks = [
            (-96.0, -240.0, -78.0, 155.0, 18.5),
            (12.0, -250.0, 24.0, 162.0, 21.5),
            (108.0, -235.0, 92.0, 148.0, 16.5),
        ]
        vitro_k = 0.0
        bole_f = 0.0
        for ax, az, bx, bz, hh in hogbacks:
            dd = _seg_dist_2d(ax, az, bx, bz, x, z)
            vk = (1.0 - _sm01(2.8, 8.8, dd)) * (1.0 - _sm01(145.0, 210.0, z))
            bf = _sm01(5.2, 9.0, dd) * (1.0 - _sm01(9.0, 15.0, dd)) * (1.0 - _sm01(145.0, 210.0, z))
            if vk > 0.01:
                jag = 1.0 + 0.16 * math.sin(z * 0.14 + ax) + 0.12 * n_fin
                h += hh * vk * jag
            vitro_k = max(vitro_k, vk)
            bole_f = max(bole_f, bf)

        w = -1e9  # Strictly zero standing liquid water on sub-zero ET frost-rim!
        c = _lerp3((0.36, 0.35, 0.33), (0.48, 0.46, 0.43), 0.45 + 0.45 * n_fin)  # frost-sorted granite felsenmeer
        if vitro_k > 0.20:
            c = _lerp3(c, (0.045, 0.05, 0.06), vitro_k * 0.92)  # specular jet-black obsidian-vitrophyre hogback!
        elif bole_f > 0.15:
            c = _lerp3(c, (0.34, 0.15, 0.11), bole_f * 0.72)  # baked contact margin
        return h, w, c

    hero_specs = {
        "arachnoids_nexus": [
            (-22.0, -74.0, 4.0, 8.0, "Ham-Tsek 3-Spoke Basalt Shut-In, Red Bole Contacts & 0.75 g Bridge-Webs"),
            (-92.0, 44.0, -96.0, 62.0, "Hum Webgate Toll-Pier, Silk Capstan Anchor & Notched Basalt Wind-Flute"),
        ],
        "arachnoids_fumarole": [
            (-74.0, 34.0, 18.0, -16.0, "9 Turquoise Basalt-Weir Step-Pools, Steaming Sinter Fumaroles & Tree-Ferns"),
            (76.0, -56.0, 112.0, -36.0, "Hum Cassiterite-Tin & Gold Placer Riffle-Sluice Bar Beside Ham-Tsek"),
        ],
        "arachnoids_ledges": [
            (-68.0, 16.0, 22.0, 42.0, "6-Tier Horizontal-Hex Colonnade Benches, Outland-Tuff Ledges & 970 m Slot Drop"),
            (4.0, -36.0, 28.0, -18.0, "Smoky-Quartz Tension Kluft Cleft, Columnar Pines & Dike-Claw Lithophytes"),
        ],
        "arachnoids_frostrim": [
            (-52.0, -28.0, 18.0, 96.0, "Periglacial Polygons, 21 m Obsidian-Vitrophyre Dike Hogbacks & 2 km Chasm Lip"),
            (-64.0, -48.0, -38.0, -32.0, "Hum High-Rim Obsidian Cairn, Portage Shelter & Wind-Sheared Rim-Krummholz"),
        ],
    }[kind]

    return _write_synth_world_bundle(
        biome, station, out_dir, eval_hw_col, hero_specs,
        "biomes/arachnoids/PLAN.md (Godot-native radial dike boxwork, 0.75 g bridge-webs & vertical-inversion station)",
        agl=8.2 if kind == "arachnoids_fumarole" else 5.6,
    )


_NEOW_GRID_CACHE: dict[str, dict[str, Any]] = {}


def _load_neow_region_grid(site_id: str) -> dict[str, Any] | None:
    if site_id in _NEOW_GRID_CACHE:
        return _NEOW_GRID_CACHE[site_id]
    p = os.path.join(ROOT, "biomes", "neouterwall", "region", f"station-{site_id}.json")
    if not os.path.isfile(p):
        return None
    with open(p, encoding="utf-8") as fh:
        doc = json.load(fh)
    _NEOW_GRID_CACHE[site_id] = doc
    return doc


def _sample_neow_grid_h(doc: dict[str, Any] | None, x: float, z: float, fallback: float) -> float:
    if not doc or "grid" not in doc:
        return fallback
    g = doc["grid"]
    x0, z0 = float(g["x0"]), float(g["z0"])
    dx, dz = float(g["dx"]), float(g["dz"])
    nx, nz = int(g["nx"]), int(g["nz"])
    rows = g["h"]
    fx = max(0.0, min(float(nx - 1) - 1e-4, (x - x0) / dx))
    fz = max(0.0, min(float(nz - 1) - 1e-4, (z - z0) / dz))
    ix, iz = int(fx), int(fz)
    tx, tz = fx - ix, fz - iz
    h00 = float(rows[iz][ix])
    h10 = float(rows[iz][ix + 1])
    h01 = float(rows[iz + 1][ix])
    h11 = float(rows[iz + 1][ix + 1])
    return (h00 * (1.0 - tx) + h10 * tx) * (1.0 - tz) + (h01 * (1.0 - tx) + h11 * tx) * tz


def _build_neouterwall_station(biome: dict[str, Any], station: dict[str, Any], out_dir: str) -> dict[str, Any]:
    """Synthesize 2.0 m core + Scale-Model-blended 32 m FarTerrain stations for NE Outer Wall (7 stations incl. subterranean Marble Hall)."""
    kind = str(station["synthetic"])
    site_map = {
        "neow_vitreous": ("vitreous", 2950.1),
        "neow_garnet": ("garnet", 2810.0),
        "neow_badlands": ("badlands", 4784.0),
        "neow_shoulder": ("shoulder", 2874.0),
        "neow_steam": ("steam", 2670.0),
        "neow_portal": ("portal", 5900.0),
        "neow_cave": ("portal", 5750.0),
    }
    site_id, base_y = site_map[kind]
    reg_doc = _load_neow_region_grid(site_id) if kind != "neow_cave" else None

    def eval_hw_col(x: float, z: float) -> tuple[float, float, tuple[float, float, float]]:
        n_mac = _fbm2(x * 0.0016, z * 0.0016, 6101)
        n_med = _fbm2(x * 0.0075, z * 0.0075, 6119)
        n_fin = _fbm2(x * 0.032, z * 0.032, 6133)
        rad = math.hypot(x, z)
        reg_h = _sample_neow_grid_h(reg_doc, x, z, base_y + 180.0 * _sm01(320.0, 2100.0, rad))

        if kind in ("neow_vitreous", "neow_garnet"):
            is_garnet = (kind == "neow_garnet")
            t_cx, t_cz, t_r = (-36.0, -68.0, 114.0) if not is_garnet else (-32.0, -62.0, 106.0)
            w_lvl = base_y
            td = math.hypot((x - t_cx) * 0.94, (z - t_cz) * 1.06) + 8.5 * n_med
            # Cauldron floor apron around tarn (`+1.5..+24 m`) rising to surrounding banded-skarn amphitheater walls
            if td < t_r:
                # 60 m-deep hydrothermal cauldron tarn basin
                depth_u = 1.0 - _sm01(18.0, t_r, td)
                h_loc = w_lvl - 2.2 - 48.0 * (depth_u ** 1.15) + 1.2 * n_fin
            else:
                apron_u = _sm01(t_r, 275.0, td)
                wall_u = _sm01(235.0, 680.0, rad)
                h_loc = w_lvl + 1.2 + 19.5 * (apron_u ** 1.12) + 215.0 * (wall_u ** 1.25) + 4.5 * n_mac + 1.1 * n_med

            # Basalt dike rows (`N25E` on vitreous, `N05W` on garnet) cropping out across apron & as rocky tarn islets!
            ang = math.radians(25.0 if not is_garnet else -5.0)
            ca, sa = math.cos(ang), math.sin(ang)
            u_dk = x * ca - z * sa
            v_dk = x * sa + z * ca
            dike_k = 0.0
            for d_off, d_h in ((-86.0, 9.5), (-14.0, 11.5), (58.0, 8.5)):
                dd = abs(u_dk - (d_off + 4.5 * math.sin(v_dk * 0.015)))
                if dd < 6.8:
                    dk = 1.0 - _sm01(2.2, 6.8, dd)
                    # Break dike inside tarn into picturesque rocky islets (`pinch` oscillation)
                    pinch = 0.35 + 0.65 * (0.5 + 0.5 * math.sin(v_dk * 0.052 + d_off))
                    lift = (d_h if td >= t_r else (w_lvl + 4.8 - h_loc) * pinch)
                    if lift > 0.0:
                        h_loc += lift * dk
                    dike_k = max(dike_k, dk)

            # Stepped white silica sinter terrace stair (`7` treads on vitreous, `5` treads on garnet) from main boiling spring down to tarn!
            sp_x, sp_z = (28.0, 54.0) if not is_garnet else (24.0, 48.0)
            n_treads = 7 if not is_garnet else 5
            st_dx, st_dz = t_cx - sp_x, t_cz - sp_z
            st_len = math.hypot(st_dx, st_dz)
            ux_s, uz_s = st_dx / st_len, st_dz / st_len
            px_s, pz_s = x - sp_x, z - sp_z
            along = px_s * ux_s + pz_s * uz_s
            perp = abs(-px_s * uz_s + pz_s * ux_s)
            sinter_k = 0.0
            stair_span = 84.0 if not is_garnet else 74.0
            half_w = 14.0 if not is_garnet else 12.0
            if -12.0 <= along <= stair_span and perp < half_w + 8.0:
                lat_k = 1.0 - _sm01(half_w * 0.68, half_w + 7.5, perp)
                t_prog = max(0.0, min(0.999, (along + 8.0) / (stair_span + 8.0)))
                step_idx = math.floor(t_prog * n_treads)
                frac = t_prog * n_treads - step_idx
                lip_bump = 0.32 * math.exp(-((frac - 0.88) / 0.09) ** 2)
                top_y = w_lvl + (13.6 if not is_garnet else 10.8)
                tread_y = top_y - (step_idx / float(n_treads)) * (top_y - (w_lvl + 0.8)) + lip_bump
                h_loc = h_loc * (1.0 - lat_k * 0.90) + tread_y * (lat_k * 0.90)
                sinter_k = lat_k

            # Flatten dry bench at `(-82, 74)` / `(-76, 68)` for Coyote stage post / garnet adit camp
            bx_c, bz_c = (-82.0, 74.0) if not is_garnet else (-76.0, 68.0)
            bd = math.hypot(x - bx_c, z - bz_c)
            if bd < 32.0:
                bk = 1.0 - _sm01(18.0, 32.0, bd)
                h_loc = h_loc * (1.0 - bk * 0.86) + (w_lvl + 9.2) * (bk * 0.86)

            far_blend = _sm01(215.0, 314.0, max(abs(x), abs(z)))
            h = h_loc * (1.0 - far_blend) + (reg_h + 14.0 * n_mac) * far_blend
            w = w_lvl if (rad < 310.0 and h < w_lvl - 0.04) else -1e9

            if is_garnet:
                c = _lerp3((0.36, 0.17, 0.14), (0.48, 0.25, 0.20), 0.5 + 0.45 * n_fin)  # red-brown grossular garnet skarn
            else:
                c = _lerp3((0.25, 0.30, 0.24), (0.38, 0.43, 0.35), 0.5 + 0.45 * n_fin)  # banded marble & epidote skarn
            if sinter_k > 0.22:
                c = _lerp3(c, (0.68, 0.66, 0.61) if not is_garnet else (0.68, 0.58, 0.55), sinter_k * 0.88)
            if dike_k > 0.25:
                c = _lerp3(c, (0.10, 0.11, 0.13), dike_k * 0.85)
            return h, w, c

        if kind == "neow_badlands":
            # +4,784 m treeless pistachio-green epidote-skarn bench incised by 2 meandering 42 m-deep badland gullies & 12 magnetite knobs
            rill = math.sin(x * 0.14 + 2.2 * n_med) * math.cos(z * 0.14 + 1.9 * n_fin)
            h_loc = base_y + 12.0 + 7.5 * n_mac + 2.8 * n_med + 1.4 * rill
            # Main meandering badland gully A & tributary B
            gz_a = -16.0 + 28.0 * math.sin(x * 0.013) + 6.0 * n_med
            da = abs(z - gz_a)
            gx_b = 42.0 + 24.0 * math.sin(z * 0.015) + 5.0 * n_med
            db = abs(x - gx_b) if z > gz_a - 12.0 else 999.0
            dg = min(da, db * 1.12)
            gully_k = 1.0 - _sm01(5.0, 38.0, dg)
            h_loc -= 39.0 * (gully_k ** 1.25)

            # 12 resistant black-rust magnetite ore knobs along interfluve ridges
            mag_k = 0.0
            knobs = [
                (-118.0, -74.0, 14.0, 9.5), (-52.0, -64.0, 16.0, 11.0), (14.0, -78.0, 15.0, 10.2),
                (92.0, -68.0, 17.0, 11.8), (-124.0, 42.0, 15.0, 9.0), (-18.0, 56.0, 16.0, 10.5),
                (86.0, 38.0, 18.0, 12.2), (128.0, 92.0, 15.0, 9.4), (-96.0, 118.0, 16.0, 10.0),
                (8.0, 124.0, 14.0, 8.8), (116.0, -124.0, 16.0, 10.6), (-36.0, -128.0, 15.0, 9.6),
            ]
            for kx, kz, kr, kh in knobs:
                kd = math.hypot(x - kx, z - kz)
                if kd < kr:
                    kk = 1.0 - _sm01(kr * 0.28, kr, kd)
                    h_loc += kh * kk
                    mag_k = max(mag_k, kk)

            # Dry prospector camp flat at `(-68, 64)`
            cd = math.hypot(x + 68.0, z - 64.0)
            if cd < 26.0:
                ck = 1.0 - _sm01(14.0, 26.0, cd)
                h_loc = h_loc * (1.0 - ck * 0.85) + (base_y + 13.5) * (ck * 0.85)

            far_blend = _sm01(215.0, 314.0, max(abs(x), abs(z)))
            h = h_loc * (1.0 - far_blend) + (reg_h + 16.0 * n_mac) * far_blend
            w = -1e9
            c = _lerp3((0.28, 0.38, 0.20), (0.40, 0.49, 0.28), 0.5 + 0.45 * n_fin)  # pistachio-green epidote skarn!
            if gully_k > 0.35:
                c = _lerp3(c, (0.24, 0.27, 0.22), gully_k * 0.65)
            if mag_k > 0.22:
                c = _lerp3(c, (0.12, 0.09, 0.08), mag_k * 0.90)  # black-rust magnetite ore knob
            return h, w, c

        if kind == "neow_shoulder":
            # +2,874 m east-falling rain-shadow flank with 3 back-tilted rotational slump blocks & polished black pseudotachylite fault-mirror scarps!
            xw = x + 14.0 * math.sin(z * 0.011) + 5.5 * n_med
            # General eastward descent toward Outland Gate Narrows (`+X`), interrupted by 3 rotational back-tilted slump scarps
            h_loc = base_y + 24.0 - xw * 0.22 + 5.2 * n_mac + 1.4 * n_med
            mirror_k = 0.0
            for sx_c, drop_h in ((-92.0, 28.0), (8.0, 34.0), (108.0, 30.0)):
                du = xw - sx_c
                # Steep east-facing (`du in [-10..+12]`) polished pseudotachylite fault-mirror scarp + gentle back-tilted bench (`du in [12..72]`)
                scarp_step = -drop_h * _sm01(-10.0, 12.0, du)
                back_tilt = 0.14 * max(0.0, min(64.0, du - 12.0)) * math.exp(-((du - 40.0) / 46.0) ** 2)
                h_loc += scarp_step + back_tilt
                mk = math.exp(-((du - 1.0) / 8.5) ** 2)
                mirror_k = max(mirror_k, mk)

            # Flatten Coyote Long-Wall watch-bastion bench around `(-24, 46)`
            bd = math.hypot(x + 24.0, z - 46.0)
            if bd < 28.0:
                bk = 1.0 - _sm01(15.0, 28.0, bd)
                h_loc = h_loc * (1.0 - bk * 0.85) + (base_y + 1.5) * (bk * 0.85)

            far_blend = _sm01(215.0, 314.0, max(abs(x), abs(z)))
            h = h_loc * (1.0 - far_blend) + (reg_h + 14.0 * n_mac) * far_blend
            w = -1e9
            c = _lerp3((0.35, 0.32, 0.27), (0.47, 0.43, 0.35), 0.5 + 0.45 * n_fin)  # impact megabreccia & golden steppe
            if mirror_k > 0.25:
                c = _lerp3(c, (0.05, 0.055, 0.065), mirror_k * 0.92)  # glassy black pseudotachylite fault mirror!
            return h, w, c

        if kind == "neow_steam":
            # +2,670 m Steam Cauldron: south/center tarn (`(10, 56)`, r=110 m, 12 dike islets), north banded-marble cliff (`z < -76 m`)
            # housing the 90x30 m `cav_epidote_inner_mouth` (`(0, -84)`, floor +2,683 m), sulfur outlet spring & 6-tread sinter stair!
            w_lvl = base_y
            td = math.hypot((x - 10.0) * 0.95, (z - 56.0) * 1.05) + 7.5 * n_med
            if z < -74.0:
                cliff_u = _sm01(-74.0, -245.0, z)
                h_loc = w_lvl + 14.0 + 195.0 * (cliff_u ** 0.82) + 5.5 * n_mac + 1.4 * n_med
            elif td < 108.0:
                depth_u = 1.0 - _sm01(16.0, 108.0, td)
                h_loc = w_lvl - 2.0 - 42.0 * (depth_u ** 1.15) + 1.0 * n_fin
            else:
                ap_u = _sm01(108.0, 270.0, td)
                h_loc = w_lvl + 1.2 + 22.0 * (ap_u ** 1.15) + 3.8 * n_mac + 0.9 * n_med

            # Carve recessed `90x30 m` inner Epidote Cave portal threshold pocket at `(0, -84)` at `+2,683 m`!
            pm_d = math.hypot(x * 0.48, (z + 84.0) * 1.15)
            if pm_d < 28.0:
                pk = 1.0 - _sm01(15.0, 28.0, pm_d)
                h_loc = h_loc * (1.0 - pk * 0.92) + (w_lvl + 13.0) * (pk * 0.92)

            # 6-tread sinter stair descending from sulfur outlet spring `(0, -56)` (`+2,681.5 m`) down to tarn edge `(4, -2)`
            if -64.0 <= z <= 4.0 and abs(x - 2.0) < 18.0:
                lat_k = 1.0 - _sm01(11.0, 18.0, abs(x - 2.0))
                tp = max(0.0, min(0.999, (z + 64.0) / 68.0))
                si = math.floor(tp * 6.0)
                tread_y = (w_lvl + 11.8) - (si / 6.0) * 10.8
                h_loc = h_loc * (1.0 - lat_k * 0.88) + tread_y * (lat_k * 0.88)
                sinter_k = lat_k
            else:
                sinter_k = 0.0

            # 12 basalt dike islets emerging inside cauldron tarn
            dike_k = 0.0
            for ix_i in range(12):
                ang_i = ix_i * 0.52 + 0.3
                rad_i = 28.0 + (ix_i % 4) * 19.0
                cx_i = 10.0 + math.cos(ang_i) * rad_i
                cz_i = 56.0 + math.sin(ang_i) * rad_i * 0.82
                id_d = math.hypot((x - cx_i) * 1.3, (z - cz_i) * 0.75)
                if id_d < 10.5:
                    ik = 1.0 - _sm01(3.2, 10.5, id_d)
                    h_loc = max(h_loc, w_lvl - 3.0 + 7.4 * ik)
                    dike_k = max(dike_k, ik)

            # Dry east shrine bench `(78, -22)`
            sd = math.hypot(x - 78.0, z + 22.0)
            if sd < 26.0:
                sk = 1.0 - _sm01(14.0, 26.0, sd)
                h_loc = h_loc * (1.0 - sk * 0.86) + (w_lvl + 7.5) * (sk * 0.86)

            far_blend = _sm01(215.0, 314.0, max(abs(x), abs(z)))
            h = h_loc * (1.0 - far_blend) + (reg_h + 14.0 * n_mac) * far_blend
            w = w_lvl if (rad < 305.0 and h < w_lvl - 0.04) else -1e9
            c = _lerp3((0.32, 0.36, 0.30), (0.48, 0.50, 0.44), 0.5 + 0.45 * n_fin)  # banded marble-skarn
            if sinter_k > 0.20:
                c = _lerp3(c, (0.72, 0.68, 0.42), sinter_k * 0.88)  # sulfur-tinted white sinter apron
            if dike_k > 0.25:
                c = _lerp3(c, (0.09, 0.10, 0.12), dike_k * 0.88)
            return h, w, c

        if kind == "neow_portal":
            # +5,900 m (`EF`, -8 C) glaciated upper headwall (`z < -48 m`) rising smoothly (`C1`-continuous!) from firn ridge into `60x22 m` `cav_epidote_portal` mouth at `(0, -64)`
            ridge_taper = 1.0 - _sm01(-38.0, -72.0, z)
            ridge_crest = 5.2 * math.exp(-((x + 8.0 - 12.0 * math.sin(z * 0.014)) / 36.0) ** 2) * ridge_taper
            hw_u = _sm01(-48.0, -250.0, z)
            apron_slope = -max(z + 48.0, 0.0) * 0.032
            h_loc = base_y + 4.8 + apron_slope + ridge_crest + 212.0 * (hw_u ** 1.15) + 4.2 * n_mac + 1.1 * n_med

            # Carve recessed `60x22 m` outer Epidote Cave portal threshold at `(0, -64)` (`+5,904.6 m`)
            pd = math.hypot(x * 0.62, (z + 64.0) * 1.2)
            if pd < 22.0:
                pk = 1.0 - _sm01(11.0, 22.0, pd)
                h_loc = h_loc * (1.0 - pk * 0.90) + (base_y + 4.6) * (pk * 0.90)

            far_blend = _sm01(215.0, 314.0, max(abs(x), abs(z)))
            h = h_loc * (1.0 - far_blend) + (reg_h + 18.0 * n_mac) * far_blend
            w = -1e9  # Perennial -8 C EF snow/ice — zero open liquid water!
            if z < -60.0 and pd > 16.0:
                c = _lerp3((0.36, 0.38, 0.37), (0.54, 0.56, 0.55), 0.5 + 0.45 * n_fin)  # rimed marble-megabreccia headwall
            else:
                c = _lerp3((0.72, 0.76, 0.82), (0.86, 0.89, 0.94), 0.5 + 0.4 * n_fin)  # perennial firn snow & blue ice
            return h, w, c

        # `neow_cave`: Subterranean +5,750 m Marble Hall (`240x150 m` floor + `-79 m` steaming hypogene fault-feeder well at `(44, -8)`)
        hall_ell = math.hypot(x / 128.0, z / 84.0) + 0.06 * n_med
        flr_h = base_y + 2.2 * n_mac + 1.1 * n_med + 0.35 * n_fin
        if hall_ell > 0.92:
            # Solid perimeter cavern walls rising +58 m to seal seamlessly into the overhead dark marble-skarn vault dome!
            wall_k = _sm01(0.92, 1.24, hall_ell)
            h = flr_h + 58.0 * (wall_k ** 0.85)
        else:
            h = flr_h

        # Vertical 30 m-wide hypogene fault-feeder well shaft at `(44, -8)` plunging -79 m to the +48 C H2S/CO2 lower water table!
        wd = math.hypot((x - 44.0) * 0.92, (z + 8.0) * 1.12)
        w = -1e9
        if wd < 18.5:
            wk = 1.0 - _sm01(11.5, 18.5, wd)
            h -= 81.0 * (wk ** 1.35)
            if wd < 13.5:
                w = base_y - 77.5  # Steaming +5,672.5 m hypogene brine water table at shaft bottom!

        c = _lerp3((0.56, 0.55, 0.52), (0.74, 0.72, 0.68), 0.5 + 0.45 * n_fin)  # white gypsum & banded cave marble
        if wd < 19.0:
            c = _lerp3(c, (0.24, 0.30, 0.22), 1.0 - _sm01(12.0, 19.0, wd))  # epidote-skarn hydrothermal throat
        return h, w, c

    hero_specs = {
        "neow_vitreous": [
            (76.0, 74.0, -12.0, -24.0, "Vitreous Hollow Tarn, 7-Tread White Silica Sinter Stair, Springs & N25E Dike Islets"),
            (-42.0, 114.0, -82.0, 74.0, "Hounds' Road (NE3) Coyote Halfway Stage Post, Runner Station & Milestones"),
        ],
        "neow_garnet": [
            (68.0, 66.0, -14.0, -22.0, "Red Grossular-Garnet Cauldron Tarn, Garnet Spring, 5-Tread Sinter Stair & N05W Dikes"),
            (-36.0, 108.0, -76.0, 68.0, "Coyote Garnet Prospector Adit, Ore-Sorting Shed & Flame-Orange Lichen Scarp"),
        ],
        "neow_badlands": [
            (-58.0, 26.0, 22.0, -16.0, "Pistachio-Green Epidote-Skarn Badland Gullies, Magnetite Knobs & Vitrophyre Dikes"),
            (-34.0, 96.0, -68.0, 64.0, "High-Alpine Skarn Prospectors' Ore-Sorting Bench & Tipi Camp"),
        ],
        "neow_shoulder": [
            (-68.0, -44.0, 24.0, 18.0, "Back-Tilted Slump Blocks, Polished Black Pseudotachylite Fault-Mirrors & Spires"),
            (-62.0, 78.0, -24.0, 46.0, "Outland Gate Coyote Long-Wall Watch-Bastion, Wall Run & Ostrich Pen"),
        ],
        "neow_steam": [
            (66.0, 14.0, -4.0, -72.0, "90x30 m Inner Epidote Cave Mouth, Steaming Sulfur Spring, Sinter Stair & Dike Islets"),
            (42.0, -48.0, 78.0, -22.0, "Coyote Phoenix Altar & Hum Pilgrim Shrine Above Steam Cauldron"),
        ],
        "neow_portal": [
            (-36.0, 56.0, 0.0, -58.0, "Glaciated 5.9 km Headwall, Seven Carved Pilgrim Cairns & 60x22 m Epidote Cave Portal"),
            (46.0, 22.0, -8.0, -42.0, "Perennial Firn Snow Apron, Ice-Rimmed Megabreccia Blocks & Portal Threshold"),
        ],
        "neow_cave": [
            (-68.0, 26.0, 16.0, -8.0, "Subterranean Marble Hall — Giant Angled Selenite Crystal Beams, Druses & Lanterns"),
            (12.0, 44.0, 44.0, -8.0, "Steaming -79 m Hypogene H2S/CO2 Fault-Feeder Well & Pale Cavern-Leapers"),
        ],
    }[kind]

    return _write_synth_world_bundle(
        biome, station, out_dir, eval_hw_col, hero_specs,
        "biomes/neouterwall/PLAN.md + region/station-*.json (Godot-native Glass-Skarn Bastion & subterranean Marble Hall)",
        half=220.0 if kind == "neow_cave" else 320.0,
        agl=4.2 if kind == "neow_cave" else 6.4,
    )


def _build_necanyons_station(biome: dict[str, Any], station: dict[str, Any], out_dir: str) -> dict[str, Any]:
    """Synthesize 2.0 m core + 32 m FarTerrain stations for NE Canyons (`canyons`, `benches`, `savanna`, `fort-kreia`)."""
    kind = str(station["synthetic"])

    def eval_hw_col(x: float, z: float) -> tuple[float, float, tuple[float, float, float]]:
        n_mac = _fbm2(x * 0.0015, z * 0.0015, 6203)
        n_med = _fbm2(x * 0.0072, z * 0.0072, 6221)
        n_fin = _fbm2(x * 0.030, z * 0.030, 6247)

        if kind == "necanyons_canyons":
            # -950 m canyon floor (1.88 atm): two-tier north/east Navajo red-sandstone mesas (`The Bench` +215 m, `High Cap` +295 m),
            # 285 m free-falling spring waterfall into plunge pool `(-52, -112)`, clear gallery creek, & Pinnacle Rock east cliff (`x > 112`)
            flr_y = -950.0 + 2.2 * n_mac + 0.55 * n_fin
            # North High Cap cliff (`z < -126 m`) & middle Bench (`z in [-126..-86]`) + East Pinnacle Rock mesa (`x > 114 m`)
            zw = z + 10.0 * math.sin(x * 0.013) + 4.5 * n_med
            xw = x + 9.0 * math.sin(z * 0.014) + 4.0 * n_med

            n_bench = 185.0 * _sm01(-84.0, -108.0, zw)
            n_cap = 105.0 * _sm01(-132.0, -158.0, zw)
            e_mesa = 195.0 * _sm01(112.0, 142.0, xw) + 85.0 * _sm01(172.0, 205.0, xw)
            w_butte = 170.0 * _sm01(-168.0, -204.0, xw)
            mesa_lift = max(n_bench + n_cap, max(e_mesa, w_butte))
            h = flr_y + mesa_lift

            # Gallery creek meandering N-to-S from plunge pool `(-52, -104)` across canyon floor
            crk_x = -22.0 + 20.0 * math.sin((z + 40.0) * 0.013) + 4.0 * n_med
            dc = abs(x - crk_x) if z > -106.0 else 999.0
            pp_d = math.hypot(x + 52.0, z + 104.0)
            w = -1e9
            if pp_d < 25.0 and mesa_lift < 15.0:
                pk = 1.0 - _sm01(14.0, 25.0, pp_d)
                h = min(h, -950.5 - 3.6 * pk)
                if pp_d < 21.5:
                    w = -951.0
            if dc < 11.5 and mesa_lift < 10.0:
                ck = 1.0 - _sm01(5.2, 11.5, dc)
                h = min(h, -950.4 - 2.1 * ck)
                if dc < 6.8:
                    w = max(w, -951.3)

            # Dry slickrock pedestal bench at `(68, -28)` for freestanding 38 m natural red-sandstone arch
            ad = math.hypot(x - 68.0, z + 28.0)
            if ad < 30.0 and mesa_lift < 20.0:
                ak = 1.0 - _sm01(16.0, 30.0, ad)
                h = h * (1.0 - ak * 0.80) + (-946.5) * (ak * 0.80)

            if mesa_lift > 12.0:
                # Cross-bedded Navajo red sandstone with desert-varnish vertical streaks & dark cryptobiotic cap
                c = _lerp3((0.46, 0.19, 0.11), (0.60, 0.28, 0.16), 0.5 + 0.45 * math.sin(h * 0.16 + n_fin))
                if mesa_lift > 275.0:
                    c = _lerp3(c, (0.18, 0.15, 0.13), 0.55)  # cryptobiotic crust cap
            elif dc < 18.0 or pp_d < 32.0:
                c = _lerp3((0.16, 0.24, 0.13), (0.24, 0.33, 0.17), 0.5 + 0.4 * n_fin)  # lush hyperjungle creek humus
            else:
                c = _lerp3((0.38, 0.22, 0.13), (0.50, 0.30, 0.18), 0.5 + 0.4 * n_fin)
            return h, w, c

        if kind == "necanyons_benches":
            # +350 m two-formation unconformity: silver-grey orthoquartzite `tepui` table-caps (`> +408 m`) resting on red `canyon` sandstone!
            zw = z + 11.0 * math.sin(x * 0.012) + 4.5 * n_med
            flr_y = 348.0 + 1.8 * n_mac + 0.45 * n_fin
            # Walkable red-sandstone middle bench (`zw in [-76..-28]`, `+366 m`), then sheer red cliff -> +408 m unconformity -> grey tepui cap (`+464 m`)!
            bench_n = 18.0 * _sm01(-24.0, -36.0, zw)
            red_cliff_n = 42.0 * _sm01(-74.0, -90.0, zw)
            grey_cap_n = 56.0 * _sm01(-92.0, -106.0, zw)
            south_mesa = 60.0 * _sm01(86.0, 104.0, zw) + 52.0 * _sm01(106.0, 120.0, zw)
            h = flr_y + max(bench_n + red_cliff_n + grey_cap_n, south_mesa)

            # Karst bench stream along `zw ~ +16`
            ds = abs(zw - 16.0)
            w = -1e9
            if ds < 9.5 and h < 354.0:
                sk = 1.0 - _sm01(4.2, 9.5, ds)
                h -= 2.2 * sk
                if ds < 5.4:
                    w = 346.9

            # 4 rain-filled sandstone caprock potholes (`WATER.pan`) on walkable +366 m bench (`z ~ -52`) for `potholewort` & `sunpitcher`!
            for px_p, pz_p, pr_p in ((-22.0, -52.0, 5.2), (-6.0, -48.0, 4.4), (18.0, -54.0, 5.6), (38.0, -50.0, 4.6)):
                pd = math.hypot(x - px_p, z - pz_p)
                if pd < pr_p + 1.8 and 360.0 < h < 374.0:
                    pk = 1.0 - _sm01(pr_p * 0.55, pr_p + 1.6, pd)
                    h = min(h, 366.0 - 0.95 * pk)
                    if pd < pr_p:
                        w = 365.65

            if h >= 408.0:
                # Sheer pale silver-grey jointed orthoquartzite `tepui` caprock above the unconformity!
                c = _lerp3((0.46, 0.47, 0.49), (0.60, 0.61, 0.63), 0.5 + 0.45 * math.sin(h * 0.25 + n_fin))
            elif h > 353.0:
                c = _lerp3((0.46, 0.18, 0.11), (0.58, 0.26, 0.15), 0.5 + 0.45 * math.sin(h * 0.18 + n_fin))
            else:
                c = _lerp3((0.22, 0.30, 0.16), (0.34, 0.40, 0.20), 0.5 + 0.4 * n_fin)
            return h, w, c

        if kind == "necanyons_savanna":
            # -1,150 m mottled golden-red spinifex savanna: braided dry cobble wadi, 2 white polygonal `WATER.pan` salt pans,
            # eastern perennial gallery creek (`x ~ +136`), & Korona's +900 m northern ring ridge rising in +Z FarTerrain!
            h = -1150.0 + 3.4 * n_mac + 1.2 * n_med + 0.3 * n_fin

            # Braided dry cobble wadi cutting W-to-E (`zw ~ -16`)
            zw = -16.0 + 18.0 * math.sin(x * 0.011) + 4.5 * n_med
            dw = abs(z - zw)
            wadi_k = 1.0 - _sm01(7.0, 18.0, dw)
            h -= 2.4 * wadi_k

            # Eastern perennial gallery creek (`xc ~ 136`) with monkeycups (strictly 0 potholewort on savanna!)
            xc = 136.0 + 14.0 * math.sin(z * 0.013) + 3.5 * n_med
            dc = abs(x - xc)
            w = -1e9
            if dc < 10.5 and abs(z) < 310.0:
                ck = 1.0 - _sm01(4.5, 10.5, dc)
                h -= 2.3 * ck
                if dc < 5.8:
                    w = -1151.4

            # 2 flat white polygonal `WATER.pan` evaporite salt pans at `(-62, 46)` (r=36 m) and `(52, -72)` (r=30 m)
            pan_k = 0.0
            for px_s, pz_s, pr_s, fl_s in ((-62.0, 46.0, 36.0, -1151.2), (52.0, -72.0, 30.0, -1151.1)):
                sd = math.hypot((x - px_s) * 0.92, (z - pz_s) * 1.08) + 2.5 * n_fin
                if sd < pr_s + 8.0:
                    sk = 1.0 - _sm01(pr_s - 2.0, pr_s + 8.0, sd)
                    h = h * (1.0 - sk * 0.94) + fl_s * (sk * 0.94)
                    pan_k = max(pan_k, sk)
                    if sd < pr_s * 0.44:
                        w = max(w, fl_s + 0.06)  # Shallow reflective center brine film

            # Korona's 900 m northern ring ridge rising steeply in southern (`+Z`) FarTerrain (`z > 420 m`)
            if z > 420.0:
                kr_u = _sm01(420.0, 1950.0, z)
                h += 880.0 * (kr_u ** 1.15) + 16.0 * n_mac

            c = _lerp3((0.46, 0.25, 0.13), (0.58, 0.42, 0.20), 0.5 + 0.45 * n_med)  # mottled red-sand & golden spinifex savanna
            if wadi_k > 0.30:
                c = _lerp3(c, (0.42, 0.36, 0.28), wadi_k * 0.78)
            if dc < 16.0:
                c = _lerp3(c, (0.18, 0.28, 0.14), 1.0 - _sm01(6.0, 16.0, dc))
            if pan_k > 0.25:
                c = _lerp3(c, (0.76, 0.75, 0.72), pan_k * 0.92)  # crisp white polygonal halite/gypsum pan crust!
            return h, w, c

        # `necanyons_fort_kreia`: +1,059 m (1.40 atm flyer ceiling) red-sandstone rim promontory (`z <= 64 m`) above a 1.7 km canyon drop (`z > 64 m`)!
        lip_z = 64.0 + 18.0 * math.sin(x * 0.012) - 0.12 * abs(x) + 5.0 * n_med
        if z <= lip_z:
            # Stepped slickrock rim plateau (`+1,057..+1,076 m`) with level benches for Fort Kreia, Beast-Rider camp & pumpjack
            h = 1059.0 + (lip_z - z) * 0.038 + 3.2 * n_mac + 0.9 * n_med
            for fx, fz, fr, fy in ((-26.0, 22.0, 26.0, 1060.2), (30.0, 16.0, 28.0, 1060.0), (-78.0, -32.0, 24.0, 1062.4)):
                fd = math.hypot(x - fx, z - fz)
                if fd < fr:
                    fk = 1.0 - _sm01(fr * 0.55, fr, fd)
                    h = h * (1.0 - fk * 0.88) + fy * (fk * 0.88)
        else:
            # Sheer cross-bedded red-sandstone canyon drop (`+1,059 m` -> `+640 m` in core -> `-620 m` abyssal canyon floor in FarTerrain!)
            over = z - lip_z
            dr_u = _sm01(0.0, 1680.0, over)
            benches = -18.0 * math.sin(dr_u * math.pi * 6.0) * (1.0 - dr_u)
            h = 1059.0 - 1680.0 * (dr_u ** 0.70) + benches + 9.5 * n_mac

        w = -618.0 if (z > 1420.0 and h < -618.0) else -1e9
        if z <= lip_z + 6.0:
            c = _lerp3((0.44, 0.25, 0.15), (0.56, 0.36, 0.21), 0.5 + 0.45 * n_fin)  # warm sandstone plateau & Csa grass
        else:
            c = _lerp3((0.46, 0.18, 0.11), (0.60, 0.27, 0.15), 0.5 + 0.45 * math.sin(h * 0.16 + n_fin))
        return h, w, c

    hero_specs = {
        "necanyons_canyons": [
            (12.0, 26.0, -38.0, -76.0, "Pinnacle Rock Canyon — 285 m Spring Waterfall, Plunge Pool, Monkeycups & High Cap Mesas"),
            (22.0, 14.0, 88.0, -22.0, "38 m Natural Red-Sandstone Arch & Beast Rider Pinnacle Rock Cliff-Cut Rookery"),
        ],
        "necanyons_benches": [
            (-18.0, 44.0, 18.0, -68.0, "Grey Orthoquartzite Tepui Caprock Over Red Canyon Sandstone Unconformity & 30 m Arch"),
            (-78.0, -12.0, -44.0, -44.0, "Painted Men Rarrk Barter Gallery & Caprock Pothole Carnivore Garden"),
        ],
        "necanyons_savanna": [
            (-98.0, 8.0, -22.0, 32.0, "Abyssal Spinifex Ring-Grass Savanna, Polygonal White Salt Pan & 34 m Wadi Bridge"),
            (86.0, -18.0, 134.0, 12.0, "Eastern Perennial Gallery Creek, Monkeycup Vines & Beast-Rider Watering Ford"),
        ],
        "necanyons_fort_kreia": [
            (-8.0, -36.0, 12.0, 48.0, "Breached Fort Kreia Masonry, Beast-Rider Flyer Camp & 1.7 km Canyon Escarpment"),
            (-42.0, -56.0, -78.0, -32.0, "Yuni Geomancer Rim Oil-Seep Pumpjack Concession & Storage Tanks"),
        ],
    }[kind]

    return _write_synth_world_bundle(
        biome, station, out_dir, eval_hw_col, hero_specs,
        "biomes/necanyons/PLAN.md (Godot-native red sandstone canyon rim, tepui unconformity, 1.9 atm carnivores & Fort Kreia)",
        agl=6.6,
    )


def _tiers_bed_rgb(elev_y: float, n_fin: float) -> tuple[float, float, float]:
    """5-formation horizontal `KSTRATA` staircase of The Tiers (`tiers-floor`, `tiers-black`, `tiers-red`, `tiers-white`, `tiers-grey`)."""
    if elev_y < 1162.0:
        return _lerp3((0.36, 0.34, 0.26), (0.48, 0.44, 0.34), 0.5 + 0.4 * n_fin)  # tiers-floor marl/travertine
    if elev_y < 1540.0:
        return _lerp3((0.13, 0.14, 0.16), (0.22, 0.23, 0.26), 0.5 + 0.4 * n_fin)  # tiers-black columnar basalt
    if elev_y < 2650.0:
        return _lerp3((0.46, 0.20, 0.13), (0.58, 0.28, 0.18), 0.5 + 0.4 * n_fin)  # tiers-red copper redbeds
    if elev_y < 4655.0:
        return _lerp3((0.58, 0.54, 0.45), (0.72, 0.68, 0.58), 0.5 + 0.4 * n_fin)  # tiers-white cross-bedded sandstone
    return _lerp3((0.44, 0.46, 0.48), (0.56, 0.58, 0.60), 0.5 + 0.4 * n_fin)  # tiers-grey high welded tuff & limestone


def _build_tiers_station(biome: dict[str, Any], station: dict[str, Any], out_dir: str) -> dict[str, Any]:
    """Synthesize 2.0 m core + 32 m FarTerrain stations for The Tiers (`lake`, `canyon`, `lip`, `tread`)."""
    kind = str(station["synthetic"])

    def eval_hw_col(x: float, z: float) -> tuple[float, float, tuple[float, float, float]]:
        n_mac = _fbm2(x * 0.0015, z * 0.0015, 7103)
        n_med = _fbm2(x * 0.0070, z * 0.0070, 7127)
        n_fin = _fbm2(x * 0.028, z * 0.028, 7151)

        if kind == "tiers_lake":
            # +1,150 m Lake of the Tiers (`z > -18 m`), cream travertine rimstone terrace bench (`z in [-68..-14]`),
            # sheer +64 m Black Step basalt scarp (`z < -86 m` rising to `+1,218 m`), & 5 basalt shore stacks!
            zw = z + 14.0 * math.sin(x * 0.011) + 5.5 * n_med
            lake_lvl = 1150.0
            if zw < -86.0:
                sc_u = _sm01(-86.0, -114.0, zw)
                red_u = _sm01(-210.0, -340.0, zw)
                h = 1154.0 + 64.0 * (sc_u ** 0.78) + 92.0 * (red_u ** 0.85) + 3.2 * n_mac + 0.7 * n_fin
            elif zw < -16.0:
                # Gently stepped Coyote village & travertine terrace shore bench (`+1,151.0..+1,154.5 m`)
                sh_u = _sm01(-16.0, -86.0, zw)
                terrace_steps = math.floor(sh_u * 5.0) * 0.45 + (sh_u * 5.0 - math.floor(sh_u * 5.0)) * 0.25
                h = 1150.7 + 2.2 * sh_u + terrace_steps + 0.85 * n_mac + 0.25 * n_fin
            else:
                # Sapphire Lake of the Tiers basin (`-7.5 m` deep) + eastern peninsula spit `(x > 78)` for village weir!
                lk_u = _sm01(-16.0, 46.0, zw)
                h = 1150.7 - 8.2 * lk_u + 1.2 * n_mac
                spit_d = math.hypot((x - 86.0) * 0.7, (z - 14.0) * 1.1)
                if spit_d < 46.0:
                    spk = 1.0 - _sm01(22.0, 46.0, spit_d)
                    h = h * (1.0 - spk * 0.92) + 1151.6 * (spk * 0.92)

            w = lake_lvl if (h < lake_lvl - 0.05 and abs(x) < 2100.0 and z < 2100.0) else -1e9
            c = _tiers_bed_rgb(h, n_fin)
            if -64.0 < zw < -14.0 and abs(x + 18.0) < 48.0:
                c = _lerp3(c, (0.76, 0.73, 0.65), 0.78)  # cream travertine rimstone apron!
            elif h > 1150.4 and h < 1158.0:
                c = _lerp3(c, (0.28, 0.38, 0.19), 0.55)  # lush Csa lakeshore meadow
            return h, w, c

        if kind == "tiers_canyon":
            # +1,603 m Coyote Canyon: 9 crisp horizontal `stepcut` ledges climbing both N & S walls from Black Step floor (`+1,588 m`)
            # through Red Step copper redbeds (`+1,604..+1,676 m`) + perennial tufa spring stream along `cz`!
            cz = 14.0 * math.sin(x * 0.010) + 4.0 * n_med
            dz = abs(z - cz)
            flr_y = 1590.0 - x * 0.008 + 0.35 * n_fin
            if dz < 16.0:
                ch_k = 1.0 - _sm01(3.8, 8.2, dz)
                h = flr_y + 1.2 * _sm01(7.5, 16.0, dz) - 1.9 * ch_k
            else:
                # 9 horizontal `stepcut` rock treads (`9.5 m` riser each, flat walkable `14 m` benches for Coyote capital tiers!)
                raw_s = min(9.0, (dz - 16.0) / 22.0)
                idx_s = math.floor(raw_s)
                frc_s = raw_s - idx_s
                riser_k = _sm01(0.0, 0.34, frc_s)
                h = flr_y + 1.2 + (idx_s + riser_k) * 9.6 + 0.45 * n_fin + 1.4 * n_mac

            w = (flr_y - 0.55) if dz < 6.4 else -1e9
            if h < 1602.0:
                c = _lerp3((0.15, 0.16, 0.18), (0.24, 0.25, 0.28), 0.5 + 0.4 * n_fin)  # Black Step basalt canyon floor
            else:
                c = _lerp3((0.46, 0.20, 0.13), (0.60, 0.30, 0.19), 0.5 + 0.45 * math.sin(h * 0.32 + n_fin))  # Red Step copper redbeds
            if dz < 14.0:
                c = _lerp3(c, (0.66, 0.64, 0.56), 0.48)  # tufa-crusted spring channel
            return h, w, c

        if kind == "tiers_lip":
            # +1,180 m Black Step basalt sill (`z <= -22 m`) plunging 911 m (`+1,180 m` -> `+269 m` rainforest plunge basin in `z > -22 m`)!
            # Auto-receives `ArOverlayPass` (`tiers/lip`) radial basalt dikes & golden silk bridge-webs across the upper sill gorge!
            lip_z = -22.0 + 16.0 * math.sin(x * 0.013) + 4.5 * n_med
            ch_d = abs(x + 8.0 - 10.0 * math.sin(z * 0.015))
            if z <= lip_z:
                # Upper +1,180 m Csa basalt sill incised by the 14 m approach river gorge leading to the Great Lip brink!
                gorge_cut = 7.5 * (1.0 - _sm01(7.0, 18.0, ch_d))
                h = 1180.0 + (-z - 22.0) * 0.025 - gorge_cut + 2.2 * n_mac + 0.5 * n_fin
                w = 1174.4 if ch_d < 8.5 else -1e9
            else:
                # Monumental 911 m stepped columnar-basalt escarpment plunging down to `+269 m` `Am` rainforest plunge basin!
                over = z - lip_z
                drop_u = _sm01(0.0, 215.0, over)
                step_r = -14.0 * math.sin(drop_u * math.pi * 4.0) * (1.0 - drop_u)
                flr_low = 269.0 + 2.4 * n_mac + 0.6 * n_fin
                h = 1180.0 - 911.0 * (drop_u ** 0.72) + step_r
                h = max(h, flr_low)
                # +269 m turquoise plunge pool (`(x=-8, z=198)`, `r=34 m`) & lower rainforest river!
                pp_d = math.hypot(x + 8.0, z - 198.0)
                w = -1e9
                if over > 175.0:
                    if pp_d < 36.0:
                        h = min(h, 265.2)
                        w = 268.2
                    elif ch_d < 13.5 and z > 195.0:
                        h = min(h, 266.4)
                        w = 268.1

            if h > 1140.0:
                c = _lerp3((0.18, 0.22, 0.17), (0.28, 0.34, 0.22), 0.5 + 0.4 * n_fin)  # Csa basalt sill & oak turf
            elif h > 305.0:
                c = _lerp3((0.13, 0.14, 0.16), (0.23, 0.24, 0.27), 0.5 + 0.45 * math.sin(h * 0.12 + n_fin))  # wet columnar basalt riser
            else:
                c = _lerp3((0.12, 0.26, 0.12), (0.20, 0.36, 0.16), 0.5 + 0.4 * n_fin)  # lush +269 m Am spray rainforest floor!
            return h, w, c

        # `tiers_tread`: +4,637 m (`0.90 atm`, `Dsc`) high White-Sandstone tread with 4 Grey-Step welded-tuff outlier table buttes & 70 m dry stepcut gorge!
        h = 4637.0 + 3.2 * n_mac + 0.9 * n_med + 0.25 * n_fin
        # 70 m deep dry `stepcut` gorge slicing SW-to-NE (`gd` along `z - 0.35*x - 68`)
        gd = abs(z - 0.32 * x - 74.0 - 11.0 * math.sin(x * 0.014))
        if gd < 52.0:
            raw_g = (52.0 - gd) / 13.0
            st_g = math.floor(raw_g) + _sm01(0.0, 0.38, raw_g - math.floor(raw_g))
            h -= st_g * 16.5

        # 4 flat-topped White/Grey Step outlier table buttes (`+42..+58 m` tall)
        for bx_t, bz_t, br_t, bh_t in ((-96.0, -82.0, 44.0, 54.0), (88.0, -96.0, 52.0, 58.0), (-128.0, 92.0, 38.0, 46.0), (124.0, 42.0, 42.0, 48.0)):
            bd = math.hypot((x - bx_t) * 0.92, (z - bz_t) * 1.08) + 3.2 * n_med
            if bd < br_t + 18.0:
                bk = 1.0 - _sm01(br_t - 6.0, br_t + 16.0, bd)
                # Stepped mesa wall (`2` horizontal bedding ledges up to flat grey-tuff cap!)
                st_b = (math.floor(bk * 3.0) + _sm01(0.0, 0.42, bk * 3.0 - math.floor(bk * 3.0))) / 3.0
                h = max(h, 4638.0 + bh_t * st_b + 0.4 * n_fin)

        w = -1e9  # Dry Dsc high tread!
        c = _tiers_bed_rgb(h, n_fin)
        return h, w, c

    hero_specs = {
        "tiers_lake": [
            (-54.0, 26.0, -4.0, -48.0, "Lake of the Tiers, Cream Travertine Rimstone Terraces & 64 m Black Step Basalt Scarp"),
            (46.0, -22.0, 86.0, 12.0, "Coyote Lake-House Fishing Village, Reed Boats, Fish Weirs & Shore Basalt Stacks"),
        ],
        "tiers_canyon": [
            (-82.0, -34.0, 18.0, 6.0, "Coyote Canyon — Nine Stepcut Redbed & Basalt Treads, Tufa Stream & Ledge Capital"),
            (26.0, -42.0, -14.0, 18.0, "King's Tufa Spring Hall, Carved Treasury Ledges & Whorl-Pine Groves"),
        ],
        "tiers_lip": [
            (54.0, -56.0, -8.0, -24.0, "The Great Lip — +1,180 m Basalt Sill Cataract, Arachnoid Dike Boxwork & Silk Bridge-Webs"),
            (56.0, 256.0, -8.0, 162.0, "Foot of the 911 m Waterfall — +269 m Spray Tree-Fern Rainforest & Plunge Basin"),
        ],
        "tiers_tread": [
            (-24.0, -6.0, 46.0, -56.0, "High White-and-Grey Step Outlier Table Buttes, Terracettes & Coyote Summer Fold"),
            (-54.0, 44.0, 12.0, 78.0, "70 m Dry Stepcut Sandstone Gorge, Stack-Cushions & Riser Ibex"),
        ],
    }[kind]

    return _write_synth_world_bundle(
        biome, station, out_dir, eval_hw_col, hero_specs,
        "biomes/tiers/PLAN.md (Godot-native 5-step Coyote Kingdom staircase, travertine pools, 911 m lip cataract & tiered flora)",
        agl=6.6,
    )


def _build_greatchasm_station(biome: dict[str, Any], station: dict[str, Any], out_dir: str) -> dict[str, Any]:
    """Synthesize 2.0 m core + 32 m FarTerrain stations for Great Chasm (`sill`, `bench`, `deep`, `headwall`, `eastrim`).
    STRICT LORE CONTRACT: `w = -1e9` EVERYWHERE (`0` natural surface water in the entire 12.8 km-deep failed rift graben!)."""
    kind = str(station["synthetic"])

    def eval_hw_col(x: float, z: float) -> tuple[float, float, tuple[float, float, float]]:
        n_mac = _fbm2(x * 0.0014, z * 0.0014, 7307)
        n_med = _fbm2(x * 0.0068, z * 0.0068, 7331)
        n_fin = _fbm2(x * 0.028, z * 0.028, 7351)

        if kind == "greatchasm_sill":
            # +1,695 m (`1.29 atm`, `BWk`) trans-chasm horst saddle ("The Deppo"):
            # Bone-dry cobble wadi + NNW basalt feeder-dike spine + Yuni West Half (`x < 0`) vs Coyote East Half (`x > 0`),
            # dropping steeply off both north (`z < -128 m`) and south (`z > 136 m`) graben scarps!
            h = 1695.0 + 2.4 * n_mac + 0.8 * n_med + 0.25 * n_fin
            # Dry braided wadi swale along `z ~ -24` (strictly dry: `w = -1e9`!)
            wd = abs(z + 24.0 - 10.0 * math.sin(x * 0.014))
            wadi_k = 1.0 - _sm01(6.0, 18.0, wd)
            h -= 1.8 * wadi_k

            # Level trade compounds: Yuni West (`(-46, 16)`) & Coyote East (`(46, 16)`) separated by boundary line `x = 0`
            for cx_s, cz_s, cr_s, cy_s in ((-46.0, 16.0, 36.0, 1695.6), (46.0, 16.0, 34.0, 1695.6)):
                cd = math.hypot(x - cx_s, z - cz_s)
                if cd < cr_s:
                    ck = 1.0 - _sm01(cr_s * 0.60, cr_s, cd)
                    h = h * (1.0 - ck * 0.88) + cy_s * (ck * 0.88)

            # Graben chasm drops north & south into the abyssal rift!
            if z < -128.0:
                du = _sm01(-128.0, -1850.0, z)
                h -= 1650.0 * (du ** 0.78)
            elif z > 138.0:
                du2 = _sm01(138.0, 1850.0, z)
                h -= 1820.0 * (du2 ** 0.78)

            c = _lerp3((0.30, 0.24, 0.19), (0.42, 0.34, 0.26), 0.5 + 0.45 * n_fin)  # arid basalt-regolith & loess saddle
            if wadi_k > 0.35:
                c = _lerp3(c, (0.22, 0.21, 0.22), wadi_k * 0.72)  # dark dry basalt cobble wash
            return h, -1e9, c

        if kind == "greatchasm_bench":
            # +1,750 m (`1.29 atm`, `BWk`) East Bench caravan road (`x in [-45..85]`) backed by +900 m eastern flood-basalt wall (`x > 96 m`)
            # and dropping 2,900 m off the western graben fault scarp (`x < -64 m`) into the Deep!
            xw = x + 12.0 * math.sin(z * 0.011) + 4.5 * n_med
            h = 1750.0 + 2.6 * n_mac + 0.8 * n_med + 0.25 * n_fin
            if xw > 92.0:
                wu = _sm01(92.0, 1650.0, xw)
                steps = -16.0 * math.sin(wu * math.pi * 7.0) * (1.0 - wu)
                h += 1420.0 * (wu ** 0.80) + steps
            elif xw < -64.0:
                du = _sm01(-64.0, -1950.0, xw)
                steps_d = -22.0 * math.sin(du * math.pi * 8.0) * (1.0 - du)
                h -= 2880.0 * (du ** 0.74) + steps_d

            # NNW-SSE protruding black basalt feeder-dike ridges ribbing the bench
            dike_u = math.sin((x * 0.92 + z * 0.38) * 0.085 + 1.2 * n_med)
            dike_k = _sm01(0.82, 0.97, dike_u) * (1.0 - _sm01(65.0, 110.0, abs(xw - 14.0)))
            h += 6.5 * dike_k

            c = _lerp3((0.28, 0.23, 0.18), (0.40, 0.32, 0.25), 0.5 + 0.45 * n_fin)
            if dike_k > 0.25 or xw < -68.0 or xw > 98.0:
                c = _lerp3((0.12, 0.12, 0.14), (0.21, 0.20, 0.22), 0.5 + 0.45 * math.sin(h * 0.14 + n_fin))
            return h, -1e9, c

        if kind == "greatchasm_deep":
            # -1,180 m (`1.86 atm`, `XW`, +38..52 C) dark komatiite & pancake-flaked obsidian furnace floor
            # with 3 bone-dry white salt-crusted `CO2` suffocation hollows (`w = -1e9`, ZERO liquid water!)
            # flanked by colossal 2.4 km graben fault walls in E/W FarTerrain!
            h = -1180.0 + 3.4 * n_mac + 1.3 * n_med + 0.35 * n_fin
            # Pressure-ridge ropy lava swells
            swell = 2.6 * math.sin(x * 0.045 + 2.2 * n_med) * math.cos(z * 0.038 + 1.8 * n_fin)
            h += swell

            # 3 bone-dry white halite/evaporite `CO2` suffocation hollows!
            salt_k = 0.0
            for hx_d, hz_d, hr_d, hd_d in ((-16.0, -28.0, 34.0, 4.6), (68.0, 36.0, 28.0, 4.2), (-84.0, 56.0, 26.0, 3.8)):
                dd = math.hypot((x - hx_d) * 0.94, (z - hz_d) * 1.06) + 2.2 * n_fin
                if dd < hr_d + 10.0:
                    sk = 1.0 - _sm01(hr_d - 4.0, hr_d + 10.0, dd)
                    h = h * (1.0 - sk * 0.92) + (-1180.0 - hd_d) * (sk * 0.92)
                    salt_k = max(salt_k, 1.0 - _sm01(hr_d - 6.0, hr_d + 2.0, dd))

            # Towering E/W rift walls outside `|x| > 185 m`
            ax = abs(x) + 12.0 * n_med
            if ax > 185.0:
                wu = _sm01(185.0, 2050.0, ax)
                h += 2450.0 * (wu ** 0.78)

            c = _lerp3((0.08, 0.085, 0.10), (0.15, 0.14, 0.16), 0.5 + 0.45 * n_fin)  # dark komatiite/obsidian furnace crust
            if salt_k > 0.20:
                c = _lerp3(c, (0.78, 0.76, 0.72), salt_k * 0.94)  # bone-dry white halite CO2-hollow crust!
            return h, -1e9, c

        if kind == "greatchasm_headwall":
            # +1,628 m (`1.30 atm`, `BWk`) Northern Headwall Chaos: back-tilted ochre-capped fault blocks incised by dry stepcut box channels!
            h = 1628.0 + 3.0 * n_mac + 1.1 * n_med + 0.3 * n_fin
            # Two intersecting dry `stepcut` box channels (`0` water!)
            c1 = abs(x + 14.0 - 16.0 * math.sin(z * 0.014))
            c2 = abs(z - 18.0 + 14.0 * math.sin(x * 0.015))
            ch_d = min(c1, c2)
            if ch_d < 22.0:
                ck = 1.0 - _sm01(8.0, 22.0, ch_d)
                h -= 7.5 * ck
            else:
                # 5 chaotic back-tilted ochre-sandstone-over-basalt mesa blocks (`+32..+62 m`)
                for mx, mz, mr, mh, tilt_x in (
                    (-78.0, -68.0, 42.0, 48.0, 0.14),
                    (74.0, -72.0, 46.0, 56.0, -0.16),
                    (82.0, 76.0, 44.0, 52.0, -0.12),
                    (-86.0, 78.0, 40.0, 44.0, 0.15),
                    (6.0, -124.0, 52.0, 64.0, 0.08),
                ):
                    md = math.hypot(x - mx, z - mz) + 3.8 * n_med
                    if md < mr + 16.0:
                        mk = 1.0 - _sm01(mr - 6.0, mr + 16.0, md)
                        st_m = (math.floor(mk * 3.0) + _sm01(0.0, 0.40, mk * 3.0 - math.floor(mk * 3.0))) / 3.0
                        tilt = (x - mx) * tilt_x * mk
                        h = max(h, 1628.0 + mh * st_m + tilt)

            if h > 1656.0:
                c = _lerp3((0.52, 0.34, 0.16), (0.66, 0.44, 0.22), 0.5 + 0.45 * n_fin)  # tilted ochre sandstone cap!
            elif ch_d < 14.0:
                c = _lerp3((0.24, 0.22, 0.21), (0.34, 0.30, 0.27), 0.5 + 0.4 * n_fin)
            else:
                c = _lerp3((0.16, 0.15, 0.17), (0.28, 0.23, 0.21), 0.5 + 0.45 * n_fin)
            return h, -1e9, c

        # `greatchasm_eastrim`: +6,850 m (`0.68 atm`, `HT`, `-16 C`, `0 mm`) frost-shattered flood-basalt horn peak above a 7.9 km west precipice!
        lip_x = -34.0 + 18.0 * math.sin(z * 0.013) + 5.0 * n_med
        if x >= lip_x:
            # High rim horn ridge rising eastward to `+6,945 m` summit crag at `(135, -36)` with rime frost
            pk_d = math.hypot((x - 135.0) * 0.85, (z + 36.0) * 1.1)
            pk_lift = 96.0 * math.exp(-((pk_d / 95.0) ** 2))
            h = 6850.0 + (x - lip_x) * 0.08 + pk_lift + 4.2 * n_mac + 1.4 * n_med
        else:
            # Sheer 7.9 km flood-basalt precipice dropping westward into the Great Chasm (`+6,850 m` -> `+2,400 m` in FarTerrain)!
            over = lip_x - x
            du = _sm01(0.0, 1980.0, over)
            steps_r = -24.0 * math.sin(du * math.pi * 8.0) * (1.0 - du)
            h = 6850.0 - 4450.0 * (du ** 0.72) + steps_r + 11.0 * n_mac

        rime_k = _sm01(6865.0, 6915.0, h) * (0.4 + 0.6 * (0.5 + 0.5 * n_fin))
        c = _lerp3((0.14, 0.14, 0.16), (0.24, 0.24, 0.27), 0.5 + 0.45 * math.sin(h * 0.15 + n_fin))
        if rime_k > 0.15:
            c = _lerp3(c, (0.68, 0.72, 0.78), rime_k * 0.65)  # dry HT hoarfrost rime (0 liquid water!)
        return h, -1e9, c

    hero_specs = {
        "greatchasm_sill": [
            (8.0, -34.0, -28.0, 10.0, "The Sill ('The Deppo') — Yuni Qanat Cistern, Spoil Shafts, West Compound & Seven Boundary Stones"),
            (-14.0, -26.0, 38.0, 18.0, "Coyote East Trade Half, Runner Shrine, Ostrich Fold & Seven Carved Boundary Stones"),
        ],
        "greatchasm_bench": [
            (30.0, -36.0, -24.0, 12.0, "East Bench Caravan Road, Towering Basalt Feeder-Dike Fins & 2.9 km Abyss Drop"),
            (22.0, -46.0, 12.0, 12.0, "Yuni Caravan Night-Halt Tents, Pleat-Columns & Thermal-Spear Blades"),
        ],
        "greatchasm_deep": [
            (-64.0, 24.0, 4.0, -24.0, "The Deep (-1,180 m) — Komatiite Furnace Pavement, White CO2 Salt Hollows & 5.7 m Halite-Sifters"),
            (22.0, -18.0, 68.0, 36.0, "Scarlet-Flushing Ember Mats, Pancake-Flaked Obsidian & Rift Fault Walls"),
        ],
        "greatchasm_headwall": [
            (-18.0, 44.0, 24.0, -42.0, "Northern Headwall Chaos — Back-Tilted Ochre Mesas, Dry Box Channels & Gem-Miners' Adit"),
            (-54.0, -12.0, -78.0, -68.0, "Emerald-Vein Pegmatite Bench, Basalt-Bottle Trees & Stalker Hexapods"),
        ],
        "greatchasm_eastrim": [
            (24.0, 22.0, -16.0, -12.0, "East Rim (+6,850 m) — Rimed Flood-Basalt Crags, Split Amethyst Geodes & 7.9 km Precipice"),
            (46.0, 18.0, 128.0, -34.0, "Flood-Basalt Horn Peak, Frost-Puff Cushions & Cliff Cable-Stryders"),
        ],
    }[kind]

    return _write_synth_world_bundle(
        biome, station, out_dir, eval_hw_col, hero_specs,
        "biomes/greatchasm/PLAN.md (Godot-native 12.8 km bone-dry failed rift graben, dual Sill post, CO2 hollows & halite-sifters)",
        agl=6.6,
    )


def _build_ricochetpeaks_station(biome: dict[str, Any], station: dict[str, Any], out_dir: str) -> dict[str, Any]:
    """Synthesize 2.0 m core + 32 m FarTerrain stations for Ricochet Peaks (`ringlake`, `notch`, `vents`, `glasssheet`, `highbowl`)."""
    kind = str(station["synthetic"])

    def eval_hw_col(x: float, z: float) -> tuple[float, float, tuple[float, float, float]]:
        n_mac = _fbm2(x * 0.0016, z * 0.0016, 7507)
        n_med = _fbm2(x * 0.0072, z * 0.0072, 7529)
        n_fin = _fbm2(x * 0.028, z * 0.028, 7547)
        r = math.hypot(x, z) + 5.5 * n_med

        if kind == "rp_ringlake":
            # +3,250 m (`1.07 atm`, `Dfb`): central rebound peak island (`r < 54 m`), sapphire annular moat-lake (`54..110 m`, `w = 3250.0`),
            # frost-hollow shore bench (`110..146 m`, `< +5.8 m` sedge belt + Boreal-Yuni homestead at `(-124, -32)`), and steep crater wall (`r > 148 m`)!
            lake_w = 3250.0
            if r < 54.0:
                u = 1.0 - (r / 54.0)
                h = lake_w + 2.2 + 24.0 * (u ** 1.35) + 2.4 * n_med + 0.35 * n_fin
            elif r < 110.0:
                u2 = math.sin(((r - 54.0) / 56.0) * math.pi)
                h = lake_w - 6.2 * u2 + 0.4 * n_fin
            elif r < 146.0:
                u3 = (r - 110.0) / 36.0
                h = lake_w + 0.55 + 4.4 * u3 + 0.5 * n_fin
            else:
                wu = _sm01(146.0, 1250.0, r)
                rim_drop = _sm01(1150.0, 2100.0, r)
                h = lake_w + 5.0 + 340.0 * (wu ** 0.80) - 180.0 * rim_drop + 14.0 * n_mac + 2.8 * n_med
            w = lake_w if 50.0 < r < 114.0 and h < lake_w + 0.1 else -1e9
            c = _lerp3((0.16, 0.25, 0.14), (0.28, 0.32, 0.20), 0.5 + 0.45 * n_fin)
            if h > lake_w + 55.0:
                c = _lerp3((0.24, 0.24, 0.26), (0.36, 0.34, 0.32), 0.5 + 0.4 * n_fin)
            return h, w, c

        if kind == "rp_notch":
            # +3,820 m (`0.99 atm`, `Dfc`) Skipper's Notch V-septum pass (`|z| < 36 m`, `|x| < 58 m`) between twin crater lakes (`|x| > 64 m`, `w = 3816.0`)!
            lake_n = 3816.0
            h = 3821.5 + 1.4 * n_med + 0.3 * n_fin
            # Steep N/S shatter-cone septum ridge horns flanking the V-notch
            zd = abs(z - 4.0) + 4.0 * n_med
            if zd > 34.0:
                zu = _sm01(34.0, 980.0, zd)
                h += 285.0 * (zu ** 0.76) + 12.0 * n_mac
            # Twin crater lakes opening West (`x < -64`) & East (`x > 64`)
            xd = abs(x) - 58.0
            w = -1e9
            if xd > 0.0 and zd < 135.0:
                lu = _sm01(0.0, 62.0, xd) * (1.0 - _sm01(95.0, 135.0, zd))
                h = h * (1.0 - lu) + (lake_n - 5.5 + 0.4 * n_fin) * lu
                if h < lake_n + 0.1:
                    w = lake_n
            c = _lerp3((0.18, 0.26, 0.16), (0.30, 0.30, 0.26), _sm01(3825.0, 3890.0, h))
            return h, w, c

        if kind == "rp_vents":
            # +3,180 m (`1.08 atm`, `Dfb`) hydrothermal crater floor (`h ~ 3181.6`) + 6 boiling sinter aprons + warm emerald lake (`z > 68 m`)
            lake_v = 3179.5
            h = 3181.6 + 1.1 * n_med + 0.25 * n_fin
            if z > 66.0 and abs(x) < 165.0:
                lu_v = _sm01(66.0, 108.0, z) * (1.0 - _sm01(125.0, 165.0, abs(x)))
                h = h * (1.0 - lu_v) + (lake_v - 4.2) * lu_v
            if r > 155.0:
                wu_v = _sm01(155.0, 1300.0, r)
                h += 310.0 * (wu_v ** 0.80) + 12.0 * n_mac
            w = lake_v if (z > 64.0 and h < lake_v + 0.1) else -1e9

            c = _lerp3((0.16, 0.26, 0.15), (0.26, 0.32, 0.18), 0.5 + 0.4 * n_fin)
            sinter_k = 0.0
            for px_v, pz_v, sr_v in ((-26.0, -14.0, 12.5), (18.0, -24.0, 11.5), (34.0, 14.0, 13.5), (-12.0, 28.0, 10.5), (-48.0, 20.0, 9.5), (8.0, 46.0, 11.0)):
                d_p = math.hypot(x - px_v, z - pz_v)
                if d_p < sr_v:
                    sinter_k = max(sinter_k, 1.0 - _sm01(sr_v * 0.45, sr_v, d_p))
            if sinter_k > 0.02:
                c = _lerp3(c, (0.78, 0.74, 0.44), sinter_k * 0.95)
            return h, w, c

        if kind == "rp_glasssheet":
            # +3,580 m (`1.02 atm`, `Dfc`) glazed black `tagamite` impact-melt glass pavement (`r < 138 m`) + pocket tarn `(68, -54)`
            h = 3581.5 + 0.85 * n_med + 0.22 * n_fin
            td = math.hypot(x - 68.0, z + 54.0)
            w = -1e9
            if td < 36.0:
                tk = 1.0 - _sm01(18.0, 36.0, td)
                h -= 3.2 * tk
                if h < 3580.3:
                    w = 3580.2
            if r > 142.0:
                wu_g = _sm01(142.0, 1300.0, r)
                h += 295.0 * (wu_g ** 0.80) + 12.0 * n_mac
            glass_k = 1.0 - _sm01(118.0, 146.0, r)
            c_bor = _lerp3((0.18, 0.26, 0.16), (0.30, 0.30, 0.28), 0.5 + 0.4 * n_fin)
            c = _lerp3(c_bor, (0.06, 0.07, 0.09), glass_k * 0.96)
            return h, w, c

        # `rp_highbowl`: +5,100 m (`0.82 atm`, `ET`, -12.5 C) frozen rime-ice crater bowl (`w = -1e9` frozen solid!)
        h = 5101.2 + 0.75 * n_med + 0.20 * n_fin
        if r > 124.0:
            wu_h = _sm01(124.0, 1350.0, r)
            h += 320.0 * (wu_h ** 0.78) + 14.0 * n_mac
        snow_k = 1.0 - _sm01(112.0, 142.0, r)
        c = _lerp3((0.24, 0.26, 0.30), (0.76, 0.82, 0.90), snow_k)
        return h, -1e9, c

    hero_specs = {
        "rp_ringlake": [
            (-118.0, 22.0, -4.0, -8.0, "Annular Sapphire Moat-Lake, Central Shatter-Cone Rebound Island & Thermal Spruce-Larch Belt"),
            (-92.0, -56.0, -124.0, -28.0, "Boreal-Yuni Homestead with 62 deg Split-Larch Snow-Shingle Over-Roofs & Frost-Hollow Sedge"),
        ],
        "rp_notch": [
            (38.0, -18.0, -16.0, 10.0, "Skipper's Notch V-Pass — Bandit Watchtower, Palisade Toll-Gate & Spruce Chevaux-de-Frise Abatis"),
            (-14.0, -16.0, -110.0, -6.0, "West Sapphire Crater Lake & Wind-Flagged Venturi Rim Junipers"),
        ],
        "rp_vents": [
            (-56.0, -44.0, 8.0, 12.0, "Hydrothermal Crater Basin — Six Boiling Sinter Fumarole Pools, Bare Scald Rings & Soaking Macaques"),
            (48.0, -46.0, -18.0, 42.0, "Steaming Emerald Crater Lake, Sulfur Microbial Mats & Rival Bath-Claims"),
        ],
        "rp_glasssheet": [
            (-52.0, -34.0, 12.0, 8.0, "Glazed Black Tagamite Impact-Melt Pavement, Taenite Fe-Ni-Au Veins, Cobalt Nickel-Heather & Bonsai Glass Pines"),
            (-12.0, 46.0, -36.0, 16.0, "Yuni Geomancer Assay Forge & Tagamite Blade-Knapping Post"),
        ],
        "rp_highbowl": [
            (-48.0, -42.0, 6.0, 8.0, "High Frozen Bowl (+5,100 m) — Five Hollow Erebus Fumarolic Rime-Ice Chimneys & Frozen Crater Tarn"),
            (46.0, -32.0, -14.0, 16.0, "Steaming Ice-Chimney Throats, Thermophilic Steam-Moss & Frost-Shattered Suevite Rim"),
        ],
    }[kind]

    return _write_synth_world_bundle(
        biome, station, out_dir, eval_hw_col, hero_specs,
        "biomes/ricochetpeaks/PLAN.md (Godot-native 12-crater secondary-impact boreal archipelago, inverted treeline & Erebus ice chimneys)",
        agl=6.6,
    )


def _build_greenstep_station(biome: dict[str, Any], station: dict[str, Any], out_dir: str) -> dict[str, Any]:
    """Synthesize 2.0 m core + 32 m FarTerrain stations for Greenstep (`tallwalls`, `gatestep`, `loamstep`, `rilleforge`, `cloudstep`, `headvent`)."""
    kind = str(station["synthetic"])

    def eval_hw_col(x: float, z: float) -> tuple[float, float, tuple[float, float, float]]:
        n_mac = _fbm2(x * 0.0015, z * 0.0015, 7703)
        n_med = _fbm2(x * 0.0070, z * 0.0070, 7727)
        n_fin = _fbm2(x * 0.028, z * 0.028, 7753)

        if kind == "gs_tallwalls":
            # +1,980 m Citadel of Tallwalls Ti-basalt promontory (`z < 26 m`) flanked by twin river intakes (`x = -54, +56`)
            # plunging 430 m over the Great Veil escarpment (`26..182 m`) into the `+1,548 m` lower basin (`z > 182 m`),
            # PLUS an eastern watch-bastion overlook spur around `(104, 88)` for panoramic views!
            z_lip = 26.0 - 10.0 * _sm01(34.0, 78.0, abs(x)) + 3.0 * n_med
            dz = z - z_lip
            w = -1e9
            if dz <= 0.0:
                h = 1981.4 + 0.015 * (-dz) + 1.2 * n_med + 0.25 * n_fin
                # Twin river channels feeding Great Veil West (`x = -54`) & Great Veil East (`x = +56`)
                for rx_c in (-54.0, 56.0):
                    rd = abs(x - rx_c - 4.0 * math.sin(z * 0.02))
                    if rd < 18.0:
                        rk = 1.0 - _sm01(9.0, 18.0, rd)
                        h -= 3.2 * rk
                        if h < 1980.3:
                            w = 1980.2
            else:
                du = _sm01(0.0, 158.0, dz)
                steps = -11.0 * math.sin(du * math.pi * 4.0) * (1.0 - du)
                h = 1981.4 - 434.8 * (du ** 0.72) + steps + 1.4 * n_med
                if dz > 152.0:
                    pd = math.hypot(x * 0.55, z - 204.0)
                    if pd < 64.0:
                        pk = 1.0 - _sm01(42.0, 64.0, pd)
                        h = min(h, 1548.0 - 3.6 * pk)
                        if h < 1548.1:
                            w = 1548.0

            # Eastern basalt overlook spur `(104, 88)` so hero view 0 frames Tallwalls fortress + both 430 m Great Veil waterfalls!
            spur_d = math.hypot((x - 112.0) * 0.78, (z - 92.0) * 1.05)
            if spur_d < 46.0:
                sk = 1.0 - _sm01(22.0, 46.0, spur_d)
                h = max(h, 1550.0 + 426.0 * sk)
                if sk > 0.45:
                    w = -1e9

            c = _lerp3((0.15, 0.34, 0.14), (0.24, 0.44, 0.18), 0.5 + 0.4 * n_fin)
            if abs(x) < 32.0 and z < 16.0 and z > -76.0:
                c = (0.16, 0.13, 0.16)  # Citadel cobble promontory (`rock_pave`)
            elif dz > 2.0 and dz < 152.0:
                c = _lerp3((0.14, 0.15, 0.18), (0.22, 0.24, 0.27), 0.5 + 0.45 * math.sin(h * 0.12 + n_fin))
            return h, w, c

        if kind == "gs_gatestep":
            # +920 m Gate Mere (`-34 < z < 14`, `|x| < 62`, `w = 920.2`) fed by 600 m Gate Falls plunging from `+1,520 m` headwall (`z < -142 m`)!
            w = -1e9
            if z < -142.0:
                h = 1521.5 + 0.015 * (-142.0 - z) + 2.4 * n_mac + 0.8 * n_med
                rd_g = abs(x - 5.0 * math.sin(z * 0.02))
                if rd_g < 22.0:
                    h -= 3.2 * (1.0 - _sm01(11.0, 22.0, rd_g))
                    if h < 1520.3:
                        w = 1520.2
            elif z < -28.0:
                du_g = _sm01(-142.0, -28.0, z)
                steps_g = -14.0 * math.sin(du_g * math.pi * 5.0) * (1.0 - du_g)
                h = 1521.5 - 601.5 * (du_g ** 0.74) + steps_g + 1.5 * n_med
            else:
                h = 922.4 + 1.2 * n_med + 0.25 * n_fin
                md = math.hypot(x * 0.72, z + 10.0)
                if md < 54.0:
                    mk = 1.0 - _sm01(34.0, 54.0, md)
                    h = 922.4 - 6.2 * mk
                    if h < 920.3:
                        w = 920.2
                elif abs(x) < 12.0 and z > 14.0:
                    ok = 1.0 - _sm01(6.0, 12.0, abs(x))
                    h -= 3.0 * ok
                    if h < 920.3:
                        w = 920.2
            c = _lerp3((0.15, 0.36, 0.14), (0.24, 0.44, 0.18), 0.5 + 0.4 * n_fin)
            if h > 945.0 and z > -145.0:
                c = _lerp3((0.14, 0.15, 0.18), (0.22, 0.23, 0.26), 0.5 + 0.4 * n_fin)
            return h, w, c

        if kind == "gs_loamstep":
            # +1,465 m Terrace II volcanic-loam paddy bench (`z > -68 m`) below `+1,595 m` feeder cascade (`z < -168 m`)
            w = -1e9
            if z < -168.0:
                h = 1596.2 + 2.0 * n_mac + 0.8 * n_med
                if abs(x + 8.0) < 16.0:
                    h -= 2.6 * (1.0 - _sm01(8.0, 16.0, abs(x + 8.0)))
                    if h < 1595.1:
                        w = 1595.0
            elif z < -76.0:
                du_l = _sm01(-168.0, -76.0, z)
                h = 1596.2 - 125.0 * (du_l ** 0.76) + 1.2 * n_med
            else:
                # Gently stepped paddy bench (`+1,465..1,471 m`)
                raw_p = max(0.0, (120.0 - z) / 48.0)
                st_p = math.floor(raw_p) + _sm01(0.0, 0.25, raw_p - math.floor(raw_p))
                h = 1465.0 + st_p * 1.4 + 0.35 * n_fin
                pd_l = math.hypot(x + 8.0, z + 74.0)
                if pd_l < 24.0:
                    h -= 3.2 * (1.0 - _sm01(14.0, 24.0, pd_l))
                    if h < 1471.1:
                        w = 1471.0
            c = _lerp3((0.18, 0.38, 0.15), (0.48, 0.31, 0.14), _sm01(-55.0, 45.0, z) * 0.75)
            return h, w, c

        if kind == "gs_rilleforge":
            # +1,930 m roofed 35 m-wide Da-Holwey lava-tube gallery (`|x| < 18.5 m`) with central rille stream (`|x| < 5.8 m`),
            # 14 m rille waterfall (`z = -56..-34`, dropping from `1938.0` to `1923.6`), stone forge quays (`6..18 m`, `h = 1930.5`),
            # and 24 m basalt tube side walls (`|x| > 18.5 m`, `h = 1954 m`)!
            ax = abs(x)
            w = -1e9
            if ax > 19.5:
                wu_r = _sm01(19.5, 28.0, ax)
                h = 1930.5 + 24.0 * wu_r + 0.8 * n_med
            elif ax > 5.8:
                h = 1930.5 + 0.18 * n_fin
            else:
                fall_u = _sm01(-56.0, -34.0, z)
                bed_y = 1937.0 * (1.0 - fall_u) + 1922.2 * fall_u
                h = bed_y + 0.2 * n_fin
                w = (1938.0 if z < -55.0 else (1923.8 if z > -35.0 else -1e9))
                if w > -5000.0 and h >= w:
                    w = -1e9
            sky_r = math.hypot(x, z)
            moss_k = 1.0 - _sm01(24.0, 46.0, sky_r)
            c = _lerp3((0.15, 0.15, 0.18), (0.14, 0.46, 0.16), moss_k * 0.85)
            return h, w, c

        if kind == "gs_cloudstep":
            # +2,595 m Terrace IV unroofed Clodosriba lava-tube rille (`|x| < 26 m`, floor `2566 m`, stream `w = 2567.4`)
            # flanked by right-handed chiral cloud-forest plateau (`|x| > 30 m`, `h = 2595.5 m`) spanned by 3 natural basalt bridges!
            ax_c = abs(x - 6.0 * math.sin(z * 0.015))
            w = -1e9
            if ax_c < 28.0:
                ru = _sm01(28.0, 14.0, ax_c)
                h = 2595.5 - 29.5 * ru + 0.6 * n_fin
                if ax_c < 8.5:
                    h -= 2.4 * (1.0 - _sm01(4.0, 8.5, ax_c))
                    if h < 2567.5:
                        w = 2567.4
            else:
                h = 2595.5 + 2.4 * n_mac + 0.9 * n_med + 0.25 * n_fin
            c = _lerp3((0.14, 0.36, 0.15), (0.22, 0.44, 0.18), 0.5 + 0.4 * n_fin)
            if ax_c > 12.0 and ax_c < 29.0:
                c = (0.15, 0.16, 0.19)
            return h, w, c

        # `gs_headvent`: +3,280 m Terrace V fissure shield spatter cones & warm fumarole crater-bog
        h = 3280.4 + 2.6 * n_mac + 0.85 * n_med + 0.25 * n_fin
        bog_d = math.hypot((x - 4.0) * 0.9, (z + 6.0) * 1.1)
        w = -1e9
        if bog_d < 42.0:
            bk = 1.0 - _sm01(24.0, 42.0, bog_d)
            h -= 1.6 * bk
            if h < 3279.6:
                w = 3279.55
        c = _lerp3((0.18, 0.34, 0.15), (0.48, 0.35, 0.18), 1.0 - _sm01(22.0, 52.0, bog_d))
        for sx_h, sz_h, sr_h in ((-44.0, -38.0, 22.0), (38.0, -52.0, 25.0), (56.0, 28.0, 19.0)):
            if math.hypot(x - sx_h, z - sz_h) < sr_h:
                c = (0.14, 0.11, 0.12)  # dark basaltic spatter scoria apron
        return h, w, c

    hero_specs = {
        "gs_tallwalls": [
            (102.0, 84.0, -8.0, 22.0, "Citadel of Tallwalls Promontory & Twin 430 m Great Veil Curtain Waterfalls"),
            (-22.0, -76.0, 2.0, -24.0, "Vrivolci Trilithon Gate, Unchained Hall, Defaced Eye Monument & Chiral Coilbark Grove"),
        ],
        "gs_gatestep": [
            (28.0, 68.0, -12.0, 2.0, "Terrace I Gate Mere, Monumental 600 m Gate Falls & Vrivolci Toll Bastions"),
            (52.0, 42.0, -28.0, 14.0, "Gorge-Catapult Bastion, Rille Barge Quay & Crozier Tree-Fern Spray Groves"),
        ],
        "gs_loamstep": [
            (48.0, 38.0, -14.0, -24.0, "Terrace II Loamstep — Five Bunded Free-Giant Paddy Pools, Watermill Granary & Feeder Cascade"),
            (-52.0, 22.0, 36.0, -18.0, "Vrivolci Cork-Oak Timber Mill, Freedman's Court & Taro Terraces"),
        ],
        "gs_rilleforge": [
            (-13.5, 34.0, 2.0, -26.0, "Da-Holwey Roofed Lava-Tube Rille Forge, 90 m Collapse Skylight & 14 m Waterwheel Fall"),
            (13.0, -6.0, -8.0, 12.0, "Four-Arm Trip-Hammer Smithies, Hollow-Way Shop House & Draught-Millipede Barn"),
        ],
        "gs_cloudstep": [
            (46.0, -42.0, -4.0, 14.0, "Terrace IV Cloudstep — Three Natural Columnar-Basalt Roof Bridges & Chiral Cloud Forest"),
            (-48.0, 28.0, 24.0, -16.0, "Vrivolci Spiral Trilithon Shrine, Right-Handed Spiral-Trumpets & 6-Limbed Mosshorns"),
        ],
        "gs_headvent": [
            (-36.0, 48.0, 14.0, -26.0, "Terrace V Headvent — Fissure Spatter Cones, Warm Steaming Crater-Bog & Giant Groundsels"),
            (28.0, 46.0, -26.0, -18.0, "Vrivolci Herder Ishigaki Cot, Paramo Rosettes & Spiral-Horned Argali"),
        ],
    }[kind]

    return _write_synth_world_bundle(
        biome, station, out_dir, eval_hw_col, hero_specs,
        "biomes/greenstep/PLAN.md (Godot-native 5-terrace Ti-basalt waterfalls, lava-tube rille skylight forge & Vrivolci sanctuary)",
        agl=6.6,
    )


def _build_nsemiarid_station(biome: dict[str, Any], station: dict[str, Any], out_dir: str) -> dict[str, Any]:
    """Synthesize 2.0 m core + 32 m FarTerrain stations for N Semiarid (`steppe`, `high`, `strandlines`)."""
    kind = str(station["synthetic"])

    def eval_hw_col(x: float, z: float) -> tuple[float, float, tuple[float, float, float]]:
        n_mac = _fbm2(x * 0.0014, z * 0.0014, 8101)
        n_med = _fbm2(x * 0.0068, z * 0.0068, 8123)
        n_fin = _fbm2(x * 0.026, z * 0.026, 8147)

        if kind == "ns_steppe":
            # +1,120 m rolling northern loess steppe + 3 crescentic barchan saxaul dunes + west spring runnel (`x < -126 m`)
            h = 1120.5 + 2.8 * n_mac + 0.75 * n_med + 0.18 * n_fin
            dune_k = 0.0
            for dx_c, dz_c, dr_c in ((-88.0, -64.0, 26.0), (86.0, 58.0, 28.0), (-96.0, 76.0, 24.0)):
                lx = (x - dx_c) / dr_c
                lz = (z - dz_c) / dr_c
                # Crescentic barchan horn profile opening downwind (+X)
                b_d = math.hypot(lx + 0.35 * (lz * lz), lz * 0.82)
                if b_d < 1.15:
                    bk = (1.0 - _sm01(0.25, 1.15, b_d)) * _sm01(-0.85, 0.25, lx + 0.55)
                    h += 4.6 * bk
                    dune_k = max(dune_k, bk)
            w = -1e9
            if x < -122.0:
                sd = abs(x + 148.0 - 10.0 * math.sin(z * 0.022))
                if sd < 18.0:
                    sk = 1.0 - _sm01(7.0, 18.0, sd)
                    h -= 3.2 * sk
                    if h < 1118.4:
                        w = 1118.3
            c = _lerp3((0.36, 0.34, 0.22), (0.50, 0.43, 0.28), 0.45 + 0.45 * n_med)
            if dune_k > 0.05:
                c = _lerp3(c, (0.64, 0.53, 0.36), min(1.0, dune_k * 1.15))
            return h, w, c

        if kind == "ns_high":
            # +3,180 m cold montane wind-steppe bench + 4 south-aspect snowbed hollows (`HIGH_SNOWBEDS` — `0` plants on snow!)
            r = math.hypot(x, z)
            h = 3181.0 + 4.8 * n_mac + 1.3 * n_med + 0.25 * n_fin
            if r > 175.0:
                wu = _sm01(175.0, 1400.0, r)
                h += 280.0 * (wu ** 0.82) + 12.0 * n_mac
            snow_k = 0.0
            for sx_b, sz_b, sr_b in ((-48.0, 36.0, 26.0), (42.0, 48.0, 30.0), (-12.0, 88.0, 24.0), (86.0, 22.0, 22.0)):
                sd_b = math.hypot(x - sx_b, z - sz_b)
                if sd_b < sr_b + 3.0:
                    sk_b = 1.0 - _sm01(sr_b * 0.58, sr_b + 1.5, sd_b)
                    h -= 0.85 * sk_b
                    snow_k = max(snow_k, sk_b)
            c = _lerp3((0.30, 0.32, 0.24), (0.42, 0.40, 0.32), 0.5 + 0.4 * n_fin)
            if snow_k > 0.04:
                c = _lerp3(c, (0.82, 0.86, 0.92), min(1.0, snow_k * 1.12))
            return h, -1e9, c

        # `ns_strandlines`: +485 m 18+ concentric white aragonite/borate recession steps toward rose-potash terminal pan (`z > 106 m`)
        rb = math.hypot(x * 0.72, z - 165.0)
        raw_st = max(0.0, (rb - 58.0) / 14.5)
        st_idx = math.floor(raw_st)
        st_f = raw_st - st_idx
        terr = min(22.0, st_idx + _sm01(0.0, 0.24, st_f))
        h = 480.8 + terr * 0.92 + 0.25 * n_med + 0.08 * n_fin
        w = 481.2 if (rb < 58.0 and h < 481.25) else -1e9
        band = 0.5 + 0.5 * math.cos(raw_st * math.tau)
        c_ar = _lerp3((0.58, 0.54, 0.44), (0.82, 0.80, 0.75), band * 0.85)
        if rb < 72.0:
            c_ar = _lerp3((0.72, 0.52, 0.54), c_ar, _sm01(48.0, 72.0, rb))
        return h, w, c_ar

    hero_specs = {
        "ns_steppe": [
            (-18.0, 44.0, 12.0, -14.0, "The Walking Steppe — Spinning 8-Vane Wind-Trumpets, Night Lantern Bulbs & Sadu Nomad Halt"),
            (54.0, -34.0, 18.0, -14.0, "Sadu Weaver Tent, Camel-Line Camp, Saxaul Barchan Dunes & Steppe Weirds"),
        ],
        "ns_high": [
            (-54.0, -48.0, -6.0, 22.0, "High Montane Steppe — Twisted Bristlecones, Pastoralist Camp & Bare South-Aspect Snowbeds"),
            (14.0, 2.0, 42.0, 48.0, "Flora-Excluded South-Aspect Snowbed Hollow & Wind-Scoured Pinyon Bench"),
        ],
        "ns_strandlines": [
            (-26.0, -78.0, -18.0, 28.0, "Eighteen Concentric Aragonite Recession Steps, Selenite Gypsum Slabs & Rose Borate Pan"),
            (-86.0, -66.0, -56.0, -38.0, "Salt-Cutter Camp, Borate Crystal Blocks & `yearsDry`-Tiered Stepcones"),
        ],
    }[kind]

    return _write_synth_world_bundle(
        biome, station, out_dir, eval_hw_col, hero_specs,
        "biomes/nsemiarid/PLAN.md (Godot-native Walking Steppe, wind-spinning trumpet rotors, night lanterns & aragonite strandlines)",
        agl=6.2,
    )


def _build_dambasins_station(biome: dict[str, Any], station: dict[str, Any], out_dir: str) -> dict[str, Any]:
    """Synthesize 2.0 m core + 32 m FarTerrain stations for Dam Basins (`port`, `graveyard` [strictly `0` water!], `east`)."""
    kind = str(station["synthetic"])

    def eval_hw_col(x: float, z: float) -> tuple[float, float, tuple[float, float, float]]:
        n_mac = _fbm2(x * 0.0016, z * 0.0016, 8311)
        n_med = _fbm2(x * 0.0072, z * 0.0072, 8329)
        n_fin = _fbm2(x * 0.028, z * 0.028, 8353)

        if kind == "db_port":
            # Bone-dry drained harbor floor (`+598 m`, STRICTLY `w = -1e9` -> `0` water!) rising at `z < -92 m` / `|x| > 138 m`
            # through the `+640 m` white calcite pre-breach bathtub-ring cliff!
            wall_u = max(_sm01(-86.0, -165.0, z), _sm01(135.0, 225.0, abs(x)))
            h = 598.2 + 54.0 * (wall_u ** 0.78) + 0.65 * n_med + 0.18 * n_fin
            c = _lerp3((0.46, 0.41, 0.33), (0.56, 0.51, 0.42), 0.5 + 0.4 * n_fin)
            # +640 m pre-breach white calcite bathtub ring (`634..643 m`)
            ring_k = (1.0 - _sm01(1.5, 5.5, abs(h - 639.0)))
            if ring_k > 0.02:
                c = _lerp3(c, (0.86, 0.84, 0.79), ring_k * 0.94)
            return h, -1e9, c

        if kind == "db_graveyard":
            # West Notch dry breach gorge (`+582 m`, STRICTLY `w = -1e9` -> `0` water!): twin canyon walls (`|x| > 78 m`)
            # framing the twin 26 m sheared concrete dam abutments at `(+-68, -34)` & 13 jammed ship hulks!
            ax = abs(x)
            wall_g = _sm01(74.0, 185.0, ax)
            scour = -2.4 * (1.0 - _sm01(18.0, 58.0, math.hypot(x * 0.8, z + 10.0)))
            h = 582.5 + scour + 76.0 * (wall_g ** 0.76) + 0.9 * n_med + 0.22 * n_fin
            c = _lerp3((0.44, 0.39, 0.32), (0.36, 0.34, 0.32), wall_g)
            ring_g = 1.0 - _sm01(1.8, 6.0, abs(h - 640.0))
            if ring_g > 0.02:
                c = _lerp3(c, (0.85, 0.83, 0.78), ring_g * 0.92)
            return h, -1e9, c

        # `db_east`: +1,050 m humid Korona-moat laterite recession terraces (`z < 82 m` dry!) + residual emerald moat (`z > 86 m`)
        w = -1e9
        if z > 84.0:
            mu = _sm01(84.0, 128.0, z)
            h = 1050.6 - 5.2 * mu + 0.4 * n_fin
            if h < 1047.6:
                w = 1047.5
        else:
            raw_e = max(0.0, (82.0 - z) / 38.0)
            st_e = math.floor(raw_e) + _sm01(0.0, 0.28, raw_e - math.floor(raw_e))
            h = 1050.6 + st_e * 2.2 + 0.85 * n_med + 0.22 * n_fin
        c = _lerp3((0.42, 0.26, 0.16), (0.18, 0.38, 0.16), 0.48 + 0.42 * n_med)
        return h, w, c

    hero_specs = {
        "db_port": [
            (-64.0, 56.0, -4.0, -12.0, "High-and-Dry Port — Bone-Dry Mudcracked Harbor, Stranded Steel Hulks, Exposed-Piling Quays & +640 m Calcite Ring"),
            (18.0, -56.0, -18.0, 6.0, "Concrete Quay Pilings, Lattice Gantry Cranes & Salvage Watchtower"),
        ],
        "db_graveyard": [
            (0.0, 94.0, 0.0, -24.0, "West Notch Breach Graveyard — 13 Jammed Steel Vessel Hulks & Twin 26 m Sheared Rebar Dam Monoliths"),
            (-36.0, -88.0, 6.0, -12.0, "Sheared Rebar-Bristling Dam Abutment & Salvagers' Camp"),
        ],
        "db_east": [
            (-6.0, 66.0, -2.0, -8.0, "East Moat Rust Gardens — Six Pre-Breach Steel Hulks Half-Swallowed by Buttressed Hypertrees & Hulkvine"),
            (-56.0, -56.0, -14.0, 4.0, "Korona-Margin Salvage Longhouse, Rust-Crabs & Laterite Recession Benches"),
        ],
    }[kind]

    return _write_synth_world_bundle(
        biome, station, out_dir, eval_hw_col, hero_specs,
        "biomes/dambasins/PLAN.md (Godot-native catastrophically drained pre-breach harbor quays, sheared rebar dam monoliths & 1K-PBR vessel hulks)",
        agl=6.6,
    )


def _build_scablands_station(biome: dict[str, Any], station: dict[str, Any], out_dir: str) -> dict[str, Any]:
    """Synthesize 2.0 m core + 32 m FarTerrain stations for Channeled Scablands & Floodlands (`coulee`, `highline`, `highline-nw`)."""
    kind = str(station["synthetic"])

    def eval_hw_col(x: float, z: float) -> tuple[float, float, tuple[float, float, float]]:
        n_mac = _fbm2(x * 0.0015, z * 0.0015, 8501)
        n_med = _fbm2(x * 0.0070, z * 0.0070, 8527)
        n_fin = _fbm2(x * 0.028, z * 0.028, 8543)

        if kind == "sc_coulee":
            # +540..+647 m Grand Coulee: 107 m-tall horseshoe Dry Falls plucked columnar Ti-basalt fossil cataract (`0` waterfall!),
            # emerald plunge tarn (`(0, -24)`, `r < 34 m`, `w = 540.2`), and 2 streamlined teardrop Palouse-loess islands (`+-108, 48`)!
            z_lip = -94.0 + 0.0034 * (x * x) + 2.5 * n_med
            dz = z - z_lip
            w = -1e9
            loess_k = 0.0
            if dz <= 0.0:
                h = 647.4 + 0.012 * (-dz) + 1.1 * n_med + 0.25 * n_fin
            elif dz < 22.0:
                cu = _sm01(0.0, 22.0, dz)
                h = 647.4 - 106.2 * (cu ** 0.72) + 0.8 * n_fin
            else:
                h = 541.2 + 0.65 * n_med + 0.20 * n_fin
                # Emerald Dry Falls plunge tarn at cataract foot (`(0, -24)`, `r < 32 m`)
                pd = math.hypot(x * 0.68, z + 24.0)
                if pd < 34.0:
                    pk = 1.0 - _sm01(20.0, 34.0, pd)
                    h -= 4.2 * pk
                    if h < 540.25:
                        w = 540.2
                # 2 Streamlined Teardrop Palouse-Loess Islands untouched above the flood-stripped basalt floor!
                for ix_c, iz_c in ((-108.0, 44.0), (108.0, 52.0)):
                    lx = (x - ix_c) / 28.0
                    lz = (z - iz_c) / 48.0
                    taper = 1.0 + 0.45 * max(-1.0, min(1.0, lz))
                    td = math.hypot(lx * taper, lz)
                    if td < 1.05:
                        lk = 1.0 - _sm01(0.48, 1.05, td)
                        h += 24.0 * lk
                        loess_k = max(loess_k, lk)

            c = _lerp3((0.15, 0.16, 0.19), (0.24, 0.25, 0.28), 0.5 + 0.4 * n_fin)
            if loess_k > 0.15:
                c = _lerp3(c, (0.48, 0.43, 0.28), min(1.0, loess_k * 1.15))
            return h, w, c

        if kind == "sc_highline":
            # +834 m megaflood high-water wrack slope (`z ~ -18 m` = `+834.0 m`), Touchet rhythmite steps (`z < -26 m`),
            # and Giant Current Ripple (`GCR`) flood-gravel waves (`z > -6 m`)!
            slope_h = 834.0 - (z + 18.0) * 0.055
            gcr_amp = 1.15 * math.sin(z * 0.34 + 2.2 * n_mac) * _sm01(-12.0, 24.0, z)
            touchet = 0.85 * math.floor(max(0.0, (-22.0 - z) / 22.0)) if z < -22.0 else 0.0
            h = slope_h + gcr_amp + touchet + 0.55 * n_med + 0.15 * n_fin
            c = _lerp3((0.46, 0.41, 0.30), (0.34, 0.33, 0.32), _sm01(-18.0, 48.0, z))
            return h, -1e9, c

        # `sc_highline_nw`: +834 m trimline wrack over 100 m scoured NW Ti-basalt strait (`|z| < 48 m`, floor `822 m`,
        # central emerald strait stream `|z| < 9.5 m`, `w = 820.2`), untouched climax rims above `+834 m` (`|z| > 50 m`)!
        az = abs(z - 5.0 * math.sin(x * 0.014))
        w = -1e9
        if az < 9.5:
            su = 1.0 - _sm01(4.5, 9.5, az)
            h = 821.6 - 3.4 * su + 0.2 * n_fin
            if h < 820.25:
                w = 820.2
        elif az < 52.0:
            gu = _sm01(10.0, 52.0, az)
            h = 821.8 + 14.2 * (gu ** 1.15) + 0.55 * n_med + 0.18 * n_fin
        else:
            ru_nw = _sm01(52.0, 145.0, az)
            h = 836.0 + 26.0 * ru_nw + 1.8 * n_mac + 0.65 * n_med
        c = _lerp3((0.18, 0.20, 0.22), (0.16, 0.36, 0.16), _sm01(824.0, 840.0, h))
        return h, w, c

    hero_specs = {
        "sc_coulee": [
            (-18.0, 92.0, 4.0, -32.0, "Grand Coulee — 107 m Horseshoe Dry Falls Fossil Cataract, Plunge Tarn, Rebar Erratics & Walkable Geode"),
            (20.5, 65.5, 26.0, 52.0, "Walkable 9x8x7 m Split Hollow Amethyst-Druse Geode Cavern Boulder & Teardrop Loess Island"),
        ],
        "sc_highline": [
            (-16.0, 62.0, 8.0, -18.0, "+834 m Megaflood Wrack Line — Five Stranded 28-66 m Rusted Steel Working Craft & Giant Current Ripples"),
            (-72.0, 64.0, -44.0, 42.0, "Steppe Salvager Yurt Camp, Rebar-Studded Concrete Erratics & Touchet Rhythmites"),
        ],
        "sc_highline_nw": [
            (-42.0, 28.0, 24.0, -10.0, "NW Flood Strait (+834 m Trimline) — Even-Aged Pioneer Birch/Alder Forest & Nocturnal Violet Glowwillows"),
            (-26.0, -58.0, -56.0, -36.0, "Stranded +834 m Trimline Vessel Hulk & Climax Forest Above Flood Scour"),
        ],
    }[kind]

    return _write_synth_world_bundle(
        biome, station, out_dir, eval_hw_col, hero_specs,
        "biomes/scablands/PLAN.md (Godot-native 107 m Dry Falls fossil cataract, walkable amethyst geode cavern, +834 m ship wrack & glowwillow strait)",
        agl=6.6,
    )


def _build_nwouterwall_station(biome: dict[str, Any], station: dict[str, Any], out_dir: str) -> dict[str, Any]:
    """Synthesize 2.0 m core + 32 m FarTerrain stations for NW Outer Wall (`steppe`, `taiga`, `yeti`)."""
    kind = str(station["synthetic"])

    def eval_hw_col(x: float, z: float) -> tuple[float, float, tuple[float, float, float]]:
        n_mac = _fbm2(x * 0.0014, z * 0.0014, 8601)
        n_med = _fbm2(x * 0.0068, z * 0.0068, 8623)
        n_fin = _fbm2(x * 0.026, z * 0.026, 8647)

        if kind == "no_steppe":
            # +4,597 m aspect-split Leng valley: valley floor (`|z| < 18 m`) carries layered blue-white `aufeis` sheet (`vc.b` high!)
            # + central meltwater lead (`|z| < 3.6 m`, `w = 4595.4`); south-facing shaded slope (`z < -18 m`, green moss/larch);
            # north-facing sunny slope (`z > +18 m`, golden-tan plumegrass steppe)!
            az = abs(z - 5.0 * math.sin(x * 0.013))
            w = -1e9
            if az < 3.6:
                h = 4594.5 + 0.25 * (az / 3.6) + 0.12 * n_fin
                w = 4595.35
                c = (0.36, 0.44, 0.52)
            elif az < 16.5:
                # Layered blue-white valley-floor `aufeis` river-icing sheet (`vc.b > 0.72` triggers shader `ice_vc`!)
                au = _sm01(3.6, 16.5, az)
                h = 4595.55 + 0.65 * au + 0.14 * math.sin(az * 1.4 + n_med * 3.0)
                c = _lerp3((0.66, 0.80, 0.92), (0.56, 0.70, 0.84), au * 0.6)
            elif z < 0.0:
                # Shaded south-facing (`+Z` looking) slope (`z < -16.5`): moist moss & golden `furlarch` forest
                su = _sm01(16.5, 195.0, az)
                h = 4596.2 + 58.0 * (su ** 0.86) + 3.2 * n_mac + 0.95 * n_med + 0.22 * n_fin
                c = _lerp3((0.24, 0.38, 0.22), (0.32, 0.44, 0.24), 0.5 + 0.4 * n_med)
            else:
                # Sunny north-facing (`-Z` looking) slope (`z > +16.5`): dry golden `plumegrass` steppe & solar pockets
                nu_s = _sm01(16.5, 195.0, az)
                h = 4596.2 + 54.0 * (nu_s ** 0.88) + 2.8 * n_mac + 0.85 * n_med + 0.20 * n_fin
                c = _lerp3((0.48, 0.42, 0.28), (0.56, 0.48, 0.32), 0.5 + 0.4 * n_med)
            return h, w, c

        if kind == "no_taiga":
            # +5,068 m continuous permafrost tableland: 4 thermokarst `alases` (2 water-filled thaw lakes, 2 drained sedge basins)
            h = 5068.2 + 3.4 * n_mac + 0.85 * n_med + 0.20 * n_fin
            w = -1e9
            c = _lerp3((0.30, 0.38, 0.22), (0.42, 0.44, 0.30), 0.5 + 0.4 * n_med)
            for ax_c, az_c, ar_c, wet_alas in ((-62.0, -28.0, 28.0, True), (76.0, 46.0, 24.0, True), (-58.0, 82.0, 26.0, False), (84.0, -78.0, 25.0, False)):
                ad = math.hypot((x - ax_c) * 0.88, z - az_c)
                if ad < ar_c + 8.0:
                    ak = 1.0 - _sm01(ar_c * 0.55, ar_c + 8.0, ad)
                    h -= (3.6 if wet_alas else 2.2) * ak
                    c = _lerp3(c, (0.20, 0.40, 0.20), ak * 0.85)
                    if wet_alas and h < 5066.4:
                        w = 5066.45
            return h, w, c

        # `no_yeti`: +5,716 m *Qoold Lheek* fellfield bench (`z > -32 m`) overlooking the frozen +5,680 m High Lake (`z < -42 m`)
        # and lobate boulder-armored `rockglacier` tongue (`x > 74 m`)!
        if z < -38.0:
            lu = _sm01(-38.0, -56.0, z)
            h = 5714.0 * (1.0 - lu) + (5680.2 + 0.12 * n_fin) * lu
            # Solid blue-white frozen High Lake ice sheet (`vc.b > 0.76` -> shader `ice_vc`, `w = -1e9` frozen solid!)
            c = _lerp3((0.46, 0.45, 0.43), (0.68, 0.82, 0.93), lu)
            return h, -1e9, c

        rg_k = _sm01(72.0, 110.0, x) * (1.0 - _sm01(165.0, 215.0, x))
        rg_lobes = 2.6 * math.sin(z * 0.16 + 2.0 * n_mac) * rg_k
        spur_u = _sm01(55.0, 210.0, z)
        h = 5714.4 + 42.0 * (spur_u ** 0.88) + rg_lobes + 2.6 * n_mac + 0.85 * n_med + 0.22 * n_fin
        c = _lerp3((0.44, 0.42, 0.38), (0.32, 0.38, 0.26), 0.35 + 0.45 * (1.0 - spur_u))
        return h, -1e9, c

    hero_specs = {
        "no_steppe": [
            (28.0, 56.0, -18.0, -32.0, "Leng Aspect-Split Forest-Steppe (+4,597 m) — Golden Furlarch, Valley Aufeis, Solar Pockets & Yeti-Occupied Leng Ruin"),
            (-36.0, 52.0, -30.0, 34.0, "Drystone Leng Solar Thermal Snowpotato Pockets & Poisonous Purple Bearroot"),
        ],
        "no_taiga": [
            (-42.0, 34.0, 14.0, -36.0, "Permafrost Furlarch Taiga (+5,068 m) — 38 m Split-Ice-Core Pingo, Sorted Polygons & Thaw-Lake Alas"),
            (-82.0, 56.0, -48.0, 40.0, "Khaayken Permafrost Travel Dome, Raised Cache & Reindeer Herd"),
        ],
        "no_yeti": [
            (-54.0, -18.0, 6.0, 26.0, "Qoold Lheek (+5,716 m, 0.78 atm) — Permanent Wood-Fiber Pycrete Halls & Domes Above the Frozen High Lake"),
            (54.0, -28.0, 10.0, 14.0, "Frozen High Lake Ice Quarry, Pycrete Works, Musk-Oxen & Woolly Snowball Fellfield"),
        ],
    }[kind]

    return _write_synth_world_bundle(
        biome, station, out_dir, eval_hw_col, hero_specs,
        "biomes/nwouterwall/PLAN.md (Godot-native Khaay Qantir aspect-split steppe, 38 m split-ice pingo & Qoold Lheek pycrete capital)",
        agl=6.4,
    )


def _build_cut_station(biome: dict[str, Any], station: dict[str, Any], out_dir: str) -> dict[str, Any]:
    """Synthesize mirror-smooth Eigenweapon sphere geometry for The Cut (`floor`, `wall`, `face`)."""
    kind = str(station["synthetic"])

    def eval_hw_col(x: float, z: float) -> tuple[float, float, tuple[float, float, float]]:
        if kind == "ct_floor":
            # STRICT ZERO-NOISE MIRROR-SMOOTH CONCAVE SPHERICAL BOWL FLOOR (`-1,456 m`, `1.92 atm`, `s = 0.80`!):
            # Exact spherical cap centered on `BOWL_FOCUS = (0, -420)` — `0.0` fBm noise anywhere on the cut surface!
            r2 = (x * x) + ((z + 420.0) ** 2)
            h = -1460.2 + 0.000024 * r2
            w = -1456.0 if h < -1456.02 else -1e9
            # Lush jade bamboo shore belt (`h < -1451.5`) transitioning to bright white evaporite salt-steppe flats!
            salt_t = _sm01(-1453.5, -1447.5, h)
            c = _lerp3((0.20, 0.42, 0.20), (0.72, 0.70, 0.65), salt_t)
            return h, w, c

        n_mac = _fbm2(x * 0.0016, z * 0.0016, 8701)
        n_med = _fbm2(x * 0.0075, z * 0.0075, 8729)
        n_fin = _fbm2(x * 0.028, z * 0.028, 8753)

        if kind == "ct_wall":
            # `-140 m`, `1.64 atm`, `s = 0.25`: `11 deg` (`tan 11 deg = 0.1944`) mirror-smooth Eigenweapon cut plane
            # (`0` noise on the cut surface!) incised along `|x| < 24 m` by a natural wet mountain ravine!
            h_cut = -140.0 + z * 0.1944
            ax = abs(x - 4.0 * math.sin(z * 0.015))
            w = -1e9
            if ax < 24.0:
                rk = 1.0 - _sm01(5.0, 24.0, ax)
                h = h_cut - 7.8 * rk + 0.55 * n_med * rk
                if ax < 3.2:
                    w = h + 0.42
                c = (0.20, 0.42, 0.22)
            else:
                h = h_cut
                # West side (`x < -24 m`): white/blue-veined `contact-marble` & epidote-garnet skarn (`vc.b` high!);
                # East side (`x > +24 m`): terraced Dilihan `measuremelon` wall!
                marb_w = _sm01(-24.0, -44.0, x)
                c = _lerp3((0.46, 0.43, 0.39), (0.64, 0.68, 0.78), marb_w)
            return h, w, c

        # `ct_face`: `+4,936 m`, `0.88 atm`, `s = 0.0`:
        # Razor-sharp geometric intersection at `z_lip = +16.0 m` between:
        #   - `z < +16.0 m`: Unweathered `28 deg` (`tan 28 deg = 0.5317`) mirror-smooth sawn `rock.cut.polished` megabreccia
        #     (`0.0` noise! `vc.b > vc.g + 0.10` triggers shader `cut_k = 1.0` & nested `circlelichen` rings!)
        #   - `z >= +16.0 m`: Jagged uncut Outer Wall mountain crest (`rock.megabreccia` + alpine turf + crest tarn)!
        z_lip = 16.0
        if z < z_lip:
            h = 4936.0 + (z - z_lip) * 0.5317
            return h, -1e9, (0.48, 0.48, 0.64)

        dz = z - z_lip
        h = 4936.0 + 26.0 * _sm01(0.0, 68.0, dz) + 11.5 * n_mac + 3.6 * n_med + 0.95 * n_fin
        w = -1e9
        td = math.hypot((x - 68.0) * 0.85, z - 112.0)
        if td < 26.0:
            tk = 1.0 - _sm01(14.0, 26.0, td)
            h = h * (1.0 - tk) + (4954.0 - 2.6 * tk) * tk
            if h < 4953.2:
                w = 4953.25
        c = _lerp3((0.44, 0.42, 0.38), (0.28, 0.42, 0.24), _sm01(4.0, 36.0, dz) * 0.65)
        return h, w, c

    hero_specs = {
        "ct_floor": [
            (-16.0, 74.0, 8.0, 12.0, "Eigenweapon Bowl Floor (-1,456 m, 1.92 atm) — 20-Deg Combed & Spherical-Bitten Hyperbamboo, Ranked Salt Steppe & Upper Salt Lake"),
            (-52.0, 84.0, -44.0, 52.0, "Dilihan Bamboo-Cutters' Courtyard, Evaporite Salt Pans & Spherical-Bitten Megabreccia Boulders"),
        ],
        "ct_wall": [
            (-18.0, 78.0, 6.0, 16.0, "Dilihan 11-Deg Mirror-Smooth Cut Wall (-140 m) — Contact-Marble Skarn, 3-Size Measuremelon Terraces, Ravine Aqueduct & Villa"),
            (48.0, 8.0, 52.0, 38.0, "Calibrated Measuremelon Terraces (`{0.7, 1.0, 1.4}` Discrete Sizes & 14% Permanently Stuck Green Melons)"),
        ],
        "ct_face": [
            (-64.0, 14.0, 16.0, 12.0, "Razor Cut Lip (+4,936 m) — Unweathered 28-Deg Mirror-Smooth Sawn Megabreccia & Circle-Lichen Meeting Broken Mountain Crest"),
            (18.0, 68.0, -16.0, 38.0, "Highlands Republican Cut-Lip Stone Astro-Watch & Brass Armillary Observatory"),
        ],
    }[kind]

    return _write_synth_world_bundle(
        biome, station, out_dir, eval_hw_col, hero_specs,
        "biomes/cut/PLAN.md (Godot-native mirror-smooth Eigenweapon bowl floor, 11-deg Dilihan wall & 28-deg sawn razor lip)",
        agl=6.4,
    )


def _build_wouterwall_station(biome: dict[str, Any], station: dict[str, Any], out_dir: str) -> dict[str, Any]:
    """Synthesize 2.0 m core + 32 m FarTerrain stations for W Outer Wall (`tablelands`, `slumps`, `sturzstrom`, `edge`)."""
    kind = str(station["synthetic"])

    def eval_hw_col(x: float, z: float) -> tuple[float, float, tuple[float, float, float]]:
        n_mac = _fbm2(x * 0.0014, z * 0.0014, 8801)
        n_med = _fbm2(x * 0.0068, z * 0.0068, 8823)
        n_fin = _fbm2(x * 0.025, z * 0.025, 8847)

        if kind == "wow_tablelands":
            # +3,664 m buff loess *yuan* plateau & terraced *mao* knolls dissected by a trunk gully along `z ~ 6*sin(x*0.011)`
            # exposing basal `megabreccia` below +3,590 m and a narrow contact spring brook (`w = 3573.2 m`)!
            gz = z - 7.0 * math.sin(x * 0.011)
            agz = abs(gz)
            w = -1e9
            if agz < 48.0:
                gu = _sm01(4.2, 48.0, agz)
                h = 3572.0 + 92.0 * (gu ** 1.35) + 1.8 * n_med * gu + 0.18 * n_fin
                if agz < 4.2:
                    w = 3573.2
                    c = (0.34, 0.42, 0.48)
                elif h < 3592.0:
                    # Exposed basal `megabreccia` at gully foot (`vc.b` elevated slightly vs warm buff loess)
                    c = _lerp3((0.40, 0.39, 0.41), (0.48, 0.45, 0.43), 0.5 + 0.4 * n_med)
                else:
                    # Shaded south-facing (`+Z` looking, i.e. `gz < 0`) vs sunny north-facing (`gz > 0`) loess gully walls
                    c = (0.46, 0.48, 0.30) if gz < 0.0 else (0.72, 0.61, 0.42)
                return h, w, c
            # Yuan flat (`gz < -48`, shaded aspect) vs terraced *mao* knolls (`gz > +48`, 3.2 m terrace risers!)
            if gz > 48.0:
                knoll = 22.0 * _sm01(52.0, 145.0, agz) + 4.0 * n_mac
                terr = math.floor(knoll / 3.2) * 3.2 + 0.25 * (knoll % 3.2)
                h = 3664.0 + terr + 0.22 * n_fin
                c = _lerp3((0.68, 0.58, 0.38), (0.44, 0.52, 0.26), 0.45 + 0.45 * math.sin(terr * 0.9))
            else:
                h = 3664.2 + 3.2 * n_mac + 0.75 * n_med + 0.16 * n_fin
                c = _lerp3((0.64, 0.56, 0.38), (0.42, 0.48, 0.28), 0.35 + 0.35 * n_med)
            return h, w, c

        if kind == "wow_slumps":
            # Loess-free +4,688 m western `megabreccia` headwall stepping across 3 back-tilted rotational slump blocks
            # (`x` blocks with uphill-facing antithetic scarps & sag ponds) into the +4,430 m eastern sag-trench lake!
            w = -1e9
            if x > 82.0:
                lk = _sm01(82.0, 118.0, x)
                h = 4436.0 * (1.0 - lk) + (4426.0 + 0.6 * n_med) * lk
                if h < 4430.0:
                    w = 4430.05
                c = _lerp3((0.44, 0.43, 0.42), (0.30, 0.40, 0.46), lk)
                return h, w, c
            # 3 rotational back-tilted blocks across `x in [-170, +82]`
            base_slope = 4688.0 - 252.0 * _sm01(-190.0, 82.0, x)
            antithetic = 0.0
            for bx_c in (-112.0, -34.0, 38.0):
                dx_b = x - (bx_c + 8.0 * math.sin(z * 0.015))
                if abs(dx_b) < 26.0:
                    # Back-tilt down toward west (`dx_b < 0`) + sharp uphill-facing scarp (`dx_b ~ -12`)
                    antithetic += 9.5 * _sm01(-18.0, 4.0, dx_b) * (1.0 - _sm01(8.0, 26.0, dx_b)) - 4.2 * (1.0 - _sm01(-22.0, -6.0, dx_b))
            h = base_slope + antithetic + 4.2 * n_mac + 1.3 * n_med + 0.28 * n_fin
            # Small elliptical sag pond at `(-44, 24)`
            sp_d = math.hypot((x + 44.0) * 1.2, (z - 24.0) * 0.75)
            if sp_d < 18.0:
                sk = 1.0 - _sm01(8.0, 18.0, sp_d)
                h -= 3.8 * sk
                if sp_d < 12.0:
                    w = h + 1.2
            c = _lerp3((0.42, 0.40, 0.39), (0.50, 0.46, 0.40), 0.5 + 0.4 * n_med)
            return h, w, c

        if kind == "wow_sturzstrom":
            # Paired rock-avalanche lobes (+4,989 m): weathered soliflucted old lobe (`z < -6 m`) beside angular grooved
            # fresh lobe (`z > -6 m`, `0` solifluction!) + distal rampart rim (`x in [68, 104]`) damming +4,978.5 m lake (`x > 106`)!
            w = -1e9
            if x > 104.0 and abs(z) < 135.0:
                lu = _sm01(104.0, 128.0, x) * (1.0 - _sm01(195.0, 235.0, x)) * (1.0 - _sm01(95.0, 135.0, abs(z)))
                h = 4983.5 - 8.2 * lu + 1.2 * n_med
                if h < 4978.5:
                    w = 4978.55
                c = _lerp3((0.44, 0.43, 0.42), (0.30, 0.42, 0.50), lu)
                return h, w, c
            scar_rise = 85.0 * (_sm01(-95.0, -240.0, x) ** 1.15)
            rampart = 9.5 * math.exp(-(((x - 84.0) / 22.0) ** 2)) * (1.0 - _sm01(110.0, 155.0, abs(z)))
            is_fresh = _sm01(-12.0, 8.0, z)
            # Old lobe (`z < 0`): smooth periglacial solifluction step lobes; Fresh lobe (`z > 0`): sharp longitudinal shear grooves!
            solifluct = (1.0 - is_fresh) * 1.45 * math.sin(x * 0.22 + 1.8 * n_mac)
            grooves = is_fresh * (2.4 * math.sin(z * 0.28 + 1.2 * n_med) + 0.85 * abs(n_fin))
            h = 4985.0 + scar_rise + rampart + solifluct + grooves + 3.4 * n_mac + 0.9 * n_med
            c_old = _lerp3((0.42, 0.44, 0.32), (0.50, 0.48, 0.36), 0.5 + 0.4 * n_med)
            c_fr = _lerp3((0.46, 0.45, 0.47), (0.36, 0.36, 0.39), 0.5 + 0.4 * n_fin)
            c = _lerp3(c_old, c_fr, is_fresh)
            return h, w, c

        # `wow_edge`: +3,680 m buff-loess plateau incised on the east (`x > -34, |z| < 62`) by a 138 m amphitheatre box canyon
        # into basal `megabreccia`, with water ONLY below the +3,608 m mid-wall loess/megabreccia contact!
        w = -1e9
        amph_d = math.hypot(max(0.0, -28.0 - x), z * 0.92)
        in_canyon = (1.0 - _sm01(48.0, 68.0, amph_d)) if x < -28.0 else (1.0 - _sm01(48.0, 68.0, abs(z) * 0.92))
        in_canyon *= _sm01(-82.0, -24.0, x)
        h = 3680.0 - 138.0 * (in_canyon ** 1.45) + 2.8 * n_mac + 0.85 * n_med + 0.20 * n_fin
        if in_canyon > 0.86 and abs(z) < 6.5 and x > -32.0:
            w = h + 0.85
            c = (0.32, 0.42, 0.46)
        elif h < 3610.0:
            c = _lerp3((0.40, 0.39, 0.41), (0.48, 0.44, 0.40), 0.5 + 0.4 * n_med)
        else:
            c = _lerp3((0.70, 0.60, 0.41), (0.52, 0.48, 0.32), 0.35 + 0.35 * n_med)
        return h, w, c

    hero_specs = {
        "wow_tablelands": [
            (-58.0, -64.0, 12.0, 18.0, "Loess Yuan Tablelands (+3,664 m) — 145 m Trunk Gully, Yaodong Cave-Houses, Earth Pillars, Dust Towers & 5-Crop Terraces"),
            (46.0, 84.0, -14.0, 12.0, "Terraced Mao Knolls, Rotated Hayrant Millet/Buckwheat Strips & Sutar-Pira Cyber-Totem"),
        ],
        "wow_slumps": [
            (-26.0, -58.0, 42.0, 14.0, "Rotational Megabreccia Slumps (+4,688 m) — Antithetic Scarps, Landslip Pinnacles, Puya Spikes & +4,430 m Trench Lake"),
            (54.0, 48.0, -24.0, -12.0, "Trench-Lake East Shore, Hayrant Fishery Lodge & Storr Landslip Pinnacles"),
        ],
        "wow_sturzstrom": [
            (62.0, -54.0, -18.0, 16.0, "Paired Sturzstrom Runout Lobes (+4,989 m) — Soliflucted Old Lobe vs Angular Fresh Megablocks"),
            (74.0, 42.0, 136.0, 4.0, "Distal Sturzstrom Rampart Damming the +4,978 m Meltwater Lake & Rafted Megablocks"),
        ],
        "wow_edge": [
            (48.0, -68.0, -28.0, 0.0, "Eastern Escarpment Amphitheatre Box Canyon (+3,680 m) — Mid-Wall Loess-Contact Spring Waterfall"),
            (-86.0, 44.0, -34.0, -18.0, "Yuan Plateau Dust-Tower Mounds & Southern Dalab Escarpment Road-Station"),
        ],
    }[kind]

    return _write_synth_world_bundle(
        biome, station, out_dir, eval_hw_col, hero_specs,
        "biomes/wouterwall/PLAN.md (Godot-native buff loess yuan tablelands, yaodong caves, rotational megabreccia slumps & paired sturzstrom lobes)",
        agl=6.6,
    )


def _build_farside_station(biome: dict[str, Any], station: dict[str, Any], out_dir: str) -> dict[str, Any]:
    """Synthesize 2.0 m core + 32 m FarTerrain stations for Farside (`farport`, `front`, `strand`, `cloud`)."""
    kind = str(station["synthetic"])

    def eval_hw_col(x: float, z: float) -> tuple[float, float, tuple[float, float, float]]:
        n_mac = _fbm2(x * 0.0015, z * 0.0015, 8901)
        n_med = _fbm2(x * 0.0072, z * 0.0072, 8923)
        n_fin = _fbm2(x * 0.028, z * 0.028, 8947)

        if kind == "fs_farport":
            # Open NW Ocean (`z < -102`, `w = 0.0`) + sheltered drowned `Ling-Ma` estuary harbour (`x in [-92, -24], z in [-102, +38]`, `w = 0.0`),
            # <+65 m salt-bleached megatsunami scour bench (`z in [-102, +32]`) with +9 m perched saline lagoon (`(52, -42)`),
            # 2.6 m-stepped `spraycoral` risers, +100 m trimline (`z ~ +62`), rising to +155 m Farport kelp headlands!
            in_harbour = (1.0 - _sm01(28.0, 38.0, abs(x + 58.0))) * (1.0 - _sm01(28.0, 42.0, z))
            coast_u = _sm01(-104.0, 175.0, z)
            h_raw = -6.5 + 168.0 * (coast_u ** 1.42) + 4.2 * n_mac + 1.1 * n_med + 0.20 * n_fin
            # Stepped 2.6 m `spraycoral` limestone terraces across `h_raw in [4.0, 34.0]`
            if 3.0 < h_raw < 36.0 and in_harbour < 0.25:
                step_k = _sm01(3.0, 8.0, h_raw) * (1.0 - _sm01(28.0, 36.0, h_raw))
                h_step = math.floor(h_raw / 2.6) * 2.6 + 0.30 * (h_raw % 2.6)
                h_raw = h_raw * (1.0 - step_k * 0.72) + h_step * (step_k * 0.72)
            # Carve sheltered drowned harbour basin
            h = h_raw * (1.0 - in_harbour) + (-3.8 + 0.3 * n_fin) * in_harbour
            w = 0.0 if h < 0.02 else -1e9
            # Perched +9.0 m saline plunge lagoon on the <+65 m scour bench at `(52, -42)`
            lag_d = math.hypot(x - 52.0, z + 42.0)
            if lag_d < 25.0:
                lk = 1.0 - _sm01(14.0, 25.0, lag_d)
                h = h * (1.0 - lk) + (6.6 + 0.2 * n_fin) * lk
                if h < 9.0:
                    w = 9.02
            if h < 3.0:
                c = (0.52, 0.50, 0.44)
            elif h < 65.0:
                # Salt-bleached scour bench & pale pink-white `spraycoral` lime risers
                c = _lerp3((0.72, 0.70, 0.66), (0.80, 0.74, 0.72), 0.45 + 0.4 * n_med)
            else:
                c = _lerp3((0.28, 0.38, 0.18), (0.36, 0.44, 0.22), 0.5 + 0.4 * n_med)
            return h, w, c

        if kind == "fs_front":
            # Steady-state +1,440 m invasion front: W `landkelp` ridge (`x < -46`), central burned/goat-cropped dead belt (`|x| <= 46`)
            # with valley stream (`x ~ 16`), E living `nwlowlands` wet rainforest (`x > +46`)!
            sx = x - (16.0 + 7.0 * math.sin(z * 0.014))
            asx = abs(sx)
            valley_dip = 16.0 * (1.0 - _sm01(4.0, 58.0, asx))
            west_rise = 54.0 * (_sm01(-38.0, -185.0, x) ** 1.1)
            east_rise = 62.0 * (_sm01(38.0, 190.0, x) ** 1.1)
            h = 1448.0 - valley_dip + west_rise + east_rise + 3.6 * n_mac + 0.95 * n_med + 0.22 * n_fin
            w = 1433.6 if asx < 3.8 else -1e9
            if abs(x) < 46.0:
                # Dead belt: charcoal-ash burn strips alternating with goat-cropped emerald turf!
                ash_k = _sm01(0.15, 0.65, math.sin(z * 0.085 + 1.8 * n_mac))
                c = _lerp3((0.34, 0.44, 0.24), (0.18, 0.17, 0.16), ash_k * 0.78)
            elif x < -46.0:
                c = _lerp3((0.34, 0.38, 0.18), (0.42, 0.42, 0.20), 0.5 + 0.4 * n_med)
            else:
                c = _lerp3((0.18, 0.38, 0.20), (0.24, 0.46, 0.24), 0.5 + 0.4 * n_med)
            return h, w, c

        if kind == "fs_strand":
            # Open NW Ocean (`z < -76`, `w = 0.0`), 60 m damp low-tide sand beach (`z in [-76, -16]`) with basalt surf-rock point
            # (`x < -72, z in [-86, -38]`), 3-14 m transverse foredunes (`z in [-16, +74]`), back-dune kelp slope (`z > +74`)!
            if z < -16.0:
                su = _sm01(-82.0, -16.0, z)
                h = -2.2 + 5.2 * su + 0.28 * n_med + 0.08 * n_fin
                # Basalt surf-rock point on the west (`x < -72`)
                pt_d = math.hypot((x + 96.0) * 0.75, (z + 62.0))
                if pt_d < 28.0:
                    pk = 1.0 - _sm01(10.0, 28.0, pt_d)
                    h += 5.4 * pk + 0.8 * abs(n_fin) * pk
                w = 0.0 if h < 0.02 else -1e9
                c = (0.26, 0.27, 0.30) if pt_d < 22.0 else _lerp3((0.58, 0.54, 0.44), (0.76, 0.72, 0.60), su)
                return h, w, c
            du = _sm01(-16.0, 76.0, z)
            dunes = (1.0 - _sm01(68.0, 115.0, z)) * (4.8 + 4.2 * math.sin(z * 0.14 + x * 0.025 + 1.6 * n_mac))
            inland = 38.0 * (_sm01(72.0, 210.0, z) ** 1.2)
            h = 3.0 + dunes * du + inland + 1.4 * n_med + 0.18 * n_fin
            c = _lerp3((0.74, 0.70, 0.56), (0.32, 0.40, 0.20), _sm01(12.0, 92.0, z))
            return h, -1e9, c

        # `fs_cloud`: Yith's +1,695 m fog-belt ridge (`z ~ +16 m`) flanked by cloud valleys & mossy stream ravine (`z ~ -68 m`)!
        rz = abs(z - 16.0 - 10.0 * math.sin(x * 0.012))
        ridge = 68.0 * (1.0 - _sm01(12.0, 145.0, rz))
        rav_d = abs(z + 68.0 - 6.0 * math.cos(x * 0.015))
        rav_dip = 14.0 * (1.0 - _sm01(3.5, 28.0, rav_d))
        h = 1626.0 + ridge - rav_dip + 4.2 * n_mac + 1.1 * n_med + 0.22 * n_fin
        w = 1615.0 if rav_d < 3.6 and h < 1615.2 else -1e9
        c = _lerp3((0.20, 0.40, 0.22), (0.34, 0.46, 0.24), 0.5 + 0.4 * n_med)
        return h, w, c

    hero_specs = {
        "fs_farport": [
            (-16.0, -72.0, -32.0, 34.0, "Farport Kelp Coast & Drowned Ling-Ma Harbour — 40 m Land Kelp, Spray-Coral Steps & +100 m Warning Stelae"),
            (18.0, -82.0, 52.0, -18.0, "Megatsunami <+65 m Scour Bench, +38 m Boulder Chevrons, Perched +9 m Lagoon & Kelp Kilns"),
        ],
        "fs_front": [
            (-14.0, 74.0, 4.0, -28.0, "Steady-State Kelp Invasion Front (+1,450 m) — Land Kelp vs Silvered Drowned-Kauri Dead Belt & Living Rainforest"),
            (28.0, -56.0, -26.0, 12.0, "Wineweed-Draped Kauri Snags, Burned Ash Strips & Kelp-Goat Line"),
        ],
        "fs_strand": [
            (26.0, -64.0, -28.0, -24.0, "Low-Tide Spray-Coral Strand — Emergent Terrestrial Coral Reefs Out of Dry Sand & Sea-Palm Surf Point"),
            (-18.0, 32.0, 24.0, -36.0, "Downwind-Combed Eelgrass Dunes, Drift Coconuts, Wrack Heaps & Smouldering Kelp Kilns"),
        ],
        "fs_cloud": [
            (-58.0, -14.0, 16.0, 22.0, "Yith Orographic Fog-Belt Ridge (+1,695 m) — Fog-Sponge Bark Collars, Wineweed Outriders & Walled Terraces"),
            (46.0, 38.0, -24.0, 14.0, "Yith Walled Wrack-Terraces, Goat Fold & Sponge-Encrusted Kauri Cloud Forest"),
        ],
    }[kind]

    return _write_synth_world_bundle(
        biome, station, out_dir, eval_hw_col, hero_specs,
        "biomes/farside/PLAN.md (Godot-native 40 m terrestrial land-kelp coast, emergent spray-coral strand, dead-kauri invasion front & Yith fog-sponge ridge)",
        agl=6.6,
    )


def _build_crook_station(biome: dict[str, Any], station: dict[str, Any], out_dir: str) -> dict[str, Any]:
    """Synthesize 2.0 m core + 32 m FarTerrain stations for The Crook (`shore`, `wash`, `head`)."""
    kind = str(station["synthetic"])

    def eval_hw_col(x: float, z: float) -> tuple[float, float, tuple[float, float, float]]:
        n_mac = _fbm2(x * 0.0015, z * 0.0015, 9001)
        n_med = _fbm2(x * 0.0070, z * 0.0070, 9023)
        n_fin = _fbm2(x * 0.026, z * 0.026, 9047)

        if kind == "ck_shore":
            # 1.60 atm WNW coast: ocean (`z < -82`, `w = 0.0`), <+65 m hexagonal `arch-rift-basalt` benches (`z in [-82, +14]`, `h = 2..42 m`),
            # drowned Cascade-Caldera lagoon (`(112, -36), r = 42 m, w = 0.2 m`), Kopa-Kawa glacial-flour river mouth (`x in [-32, -12], z < +14`),
            # sharp +65.0 m megatsunami trimline bluff (`z in [+14, +34]`) rising onto +72..+126 m rainforest & Hueru-Kuran terrace (`z > +34`)!
            if z < 14.0:
                bu = _sm01(-84.0, 14.0, z)
                # Wave-planed stepped hexagonal basalt benches strictly < +44 m below the +65 m trimline!
                raw_b = -3.2 + 41.0 * (bu ** 1.08) + 1.8 * n_mac + 0.55 * n_med
                h = math.floor(raw_b / 4.2) * 4.2 + 0.35 * (raw_b % 4.2) if raw_b > 1.2 else raw_b
                # Kopa-Kawa river channel on `x in [-32, -12]`
                riv_d = abs(x + 22.0 - 4.0 * math.sin(z * 0.03))
                if riv_d < 14.0:
                    rk = 1.0 - _sm01(5.0, 14.0, riv_d)
                    h = h * (1.0 - rk) + (-1.8 + 0.2 * n_fin) * rk
                # Drowned Cascade-Caldera nursery lagoon at `(112, -36)` with ejecta rim collar!
                cal_d = math.hypot(x - 112.0, z + 36.0)
                if cal_d < 56.0:
                    rim_k = math.exp(-(((cal_d - 42.0) / 8.5) ** 2)) * (1.0 if z > -64.0 else 0.25)
                    bowl_k = 1.0 - _sm01(24.0, 39.0, cal_d)
                    h = h * (1.0 - bowl_k) + (-6.5 + 0.3 * n_fin) * bowl_k + 15.0 * rim_k
                w = 0.0 if (z < -78.0 and cal_d >= 40.0) else (0.2 if h < 0.18 else -1e9)
                c = _lerp3((0.22, 0.24, 0.28), (0.32, 0.35, 0.38), 0.5 + 0.4 * n_med)
                return h, w, c
            # Sharp +65 m trimline scarp (`z = 14 -> 34`: climbs from ~+38 m to +72 m, then forested terrace +72..+128 m!)
            bluff_u = _sm01(14.0, 34.0, z)
            terr_u = _sm01(34.0, 210.0, z)
            h = 38.0 + 34.0 * bluff_u + 54.0 * (terr_u ** 0.92) + 3.2 * n_mac + 0.85 * n_med + 0.20 * n_fin
            c = _lerp3((0.20, 0.38, 0.22), (0.28, 0.46, 0.26), 0.5 + 0.4 * n_med) if bluff_u > 0.75 else (0.34, 0.36, 0.38)
            return h, -1e9, c

        if kind == "ck_wash":
            # Incised +1,472 m Vardzieti V-gorge: whitewater torrent along `|z - 5*sin(x*0.015)| < 11 m` (`w = 1472.2 m`),
            # shaded moist nephrite-skarn & 16-pool travertine wall (`z < -11 m`), sunny dry `Csa` Dzagh-Vardzi koshki spur (`z > +11 m`)!
            gz = z - 5.0 * math.sin(x * 0.015)
            agz = abs(gz)
            if agz < 11.5:
                gu = _sm01(4.5, 11.5, agz)
                h = 1469.6 + 4.2 * gu + 0.25 * n_fin
                w = 1472.2 if agz < 8.8 else -1e9
                c = (0.26, 0.44, 0.42)
                return h, w, c
            wu = _sm01(11.5, 195.0, agz)
            # Gentle stepped bench at `gz in [-58, -16]` for the 16 monotone-descending `rimstone` pools, steeper walls beyond!
            bench_flatten = 0.48 if (-62.0 < gz < -14.0 and -125.0 < x < 35.0) else 1.0
            h = 1473.8 + 168.0 * (wu ** 0.92) * bench_flatten + 4.4 * n_mac + 1.2 * n_med + 0.25 * n_fin
            if gz < 0.0:
                # Shaded moist nephrite-skarn & iron-stained travertine wall
                c = _lerp3((0.24, 0.44, 0.34), (0.58, 0.42, 0.28), 0.35 + 0.4 * n_med)
            else:
                # Sunny `Csa` rain-shadow gneiss & apricot-tuff spur
                c = _lerp3((0.56, 0.48, 0.34), (0.66, 0.52, 0.38), 0.5 + 0.4 * n_med)
            return h, -1e9, c

        # `ck_head`: Western subalpine `furlarch` cirque & moraine tarn (`(-112, 18), r = 40 m, w = 3832.5 m`) climbing east across
        # snow-blanketed `hearthring` & `malachitecushion` tundra (`x in [-52, +95]`) into `x > +95 m` Silent Vales (*Great Hush*) col!
        col_u = _sm01(-185.0, 205.0, x)
        valley_u = _sm01(18.0, 185.0, abs(z))
        h = 3836.0 + 395.0 * (col_u ** 1.08) + 64.0 * (valley_u ** 1.2) + 3.6 * n_mac + 0.95 * n_med + 0.20 * n_fin
        w = -1e9
        tarn_d = math.hypot(x + 112.0, z - 18.0)
        if tarn_d < 44.0:
            tk = 1.0 - _sm01(24.0, 44.0, tarn_d)
            h = h * (1.0 - tk) + (3827.5 + 0.3 * n_fin) * tk
            if h < 3832.5:
                w = 3832.55
        # Snowfield tint across `x in [-48, +95]` (`vc.b > 0.78`), verdigris-granite & milky-quartz col east of `x = +95`!
        snow_k = _sm01(-56.0, -18.0, x) * (1.0 - _sm01(88.0, 118.0, x))
        if tarn_d < 38.0:
            c = (0.28, 0.44, 0.48)
        elif x >= 95.0:
            c = _lerp3((0.62, 0.63, 0.66), (0.76, 0.78, 0.80), 0.5 + 0.4 * n_med)
        else:
            c_tundra = _lerp3((0.30, 0.44, 0.34), (0.48, 0.44, 0.32), 0.5 + 0.4 * n_med)
            c = _lerp3(c_tundra, (0.84, 0.88, 0.92), snow_k * 0.85)
        return h, w, c

    hero_specs = {
        "ck_shore": [
            (-54.0, -56.0, 18.0, 38.0, "Crookshore (+65 m Megatsunami Trimline) — Lithistid Sponge Hex-Basalt Benches, Rainforest Bluff & Hueru-Kuran Nuraghe"),
            (58.0, 52.0, 96.0, -28.0, "Hueru-Kuran Drawdown Stepwell Terrace (+84 m) Overlooking the Drowned Cascade-Caldera Lagoon"),
        ],
        "ck_wash": [
            (-104.0, 34.0, -32.0, -24.0, "Crookwash / Vardzieti Nephrite-Skarn Gorge (+1,480 m) — 16 Monotone Stepped Rimstone Pools, Rust-Cedars & Koshki Towers"),
            (58.0, -38.0, 14.0, 36.0, "Dzagh-Vardzi Vovnashki Needle-Towers, Chasm Duel-Bridge & Sunny vs Shaded Skarn Aspect Split"),
        ],
        "ck_head": [
            (-26.0, -48.0, 28.0, 6.0, "Crookhead Snowfield (+4,020 m) — +15 DegC Thermogenic Hearth-Ring Melt-Wells, Cryosnow Rings & Malachite Cushions"),
            (64.0, -32.0, 132.0, 8.0, "Silent Vales (*The Great Hush*, x >= +95 m) — Hush-Kin Milky-Quartz Heliograph, Palm Gate & Silent Seed-Chimneys"),
        ],
    }[kind]

    return _write_synth_world_bundle(
        biome, station, out_dir, eval_hw_col, hero_specs,
        "biomes/crook/PLAN.md (Godot-native +65 m tsunami-trimline sponge shore, 16-pool nephrite-skarn Vardzieti gorge & thermogenic hearth-ring Great Hush col)",
        agl=6.6,
    )


def _build_veiledmountains_station(biome: dict[str, Any], station: dict[str, Any], out_dir: str) -> dict[str, Any]:
    """Synthesize 2.0 m core + 32 m FarTerrain stations for Veiled Mountains (`hall`, `gorge`, `kanopi`, `veilpass`, `southvale`)."""
    kind = str(station["synthetic"])

    def eval_hw_col(x: float, z: float) -> tuple[float, float, tuple[float, float, float]]:
        n_mac = _fbm2(x * 0.0015, z * 0.0015, 9101)
        n_med = _fbm2(x * 0.0072, z * 0.0072, 9123)
        n_fin = _fbm2(x * 0.026, z * 0.026, 9147)

        if kind == "vm_hall":
            # Broad Hoh-scale glaciated U-valley (+2,380 m) flanked by 160 m `megabreccia` walls (`|z| > 98 m`),
            # meandering clear salmon cobble stream (`z ~ 12*sin(x*0.018)`, `w = 2378.6 m`), & mire backwater (`(-28, -42)`).
            sz = z - 12.0 * math.sin(x * 0.018)
            asz = abs(sz)
            wall_u = _sm01(92.0, 220.0, abs(z))
            h = 2380.4 + 156.0 * (wall_u ** 1.45) + 2.4 * n_mac + 0.75 * n_med + 0.18 * n_fin
            w = -1e9
            if asz < 10.5:
                sk = 1.0 - _sm01(4.2, 10.5, asz)
                h -= 3.2 * sk
                if h < 2378.6:
                    w = 2378.62
            mire_d = math.hypot((x + 28.0) * 0.85, z + 42.0)
            if mire_d < 28.0:
                mk = 1.0 - _sm01(14.0, 28.0, mire_d)
                h -= 2.6 * mk
                if h < 2378.5:
                    w = 2378.52
            c = _lerp3((0.18, 0.38, 0.20), (0.28, 0.44, 0.24), 0.5 + 0.4 * n_med) if wall_u < 0.35 else (0.34, 0.38, 0.36)
            return h, w, c

        if kind == "vm_gorge":
            # Two-tier mossy `megabreccia` slot-chasm (+2,560 m): upper shelf (`x < -42`, +2,576 m) -> middle step (`x in [-42, -12]`, +2,563 m)
            # -> undercut lip (`x = -12`) plunging into +2,550.5 m jade pool at `(20, 0)` + mossy walls (`|z| > 32`) spanned by wedged logs!
            step1 = 13.0 * (1.0 - _sm01(-46.0, -38.0, x))
            step2 = 12.5 * (1.0 - _sm01(-16.0, -8.0, x))
            slot_wall = 74.0 * (_sm01(28.0, 145.0, abs(z)) ** 1.25)
            h = 2551.2 + step1 + step2 + slot_wall + 2.8 * n_mac + 0.9 * n_med + 0.22 * n_fin
            w = -1e9
            pool_d = math.hypot((x - 20.0) * 0.85, z * 1.15)
            if pool_d < 26.0 and x > -10.0:
                pk = 1.0 - _sm01(13.0, 26.0, pool_d)
                h -= 3.8 * pk
                if h < 2550.5:
                    w = 2550.55
            elif x > 20.0 and abs(z) < 7.5:
                rk = 1.0 - _sm01(3.2, 7.5, abs(z))
                h -= 2.4 * rk
                if h < 2550.4:
                    w = 2550.45
            elif x < -12.0 and abs(z) < 6.5:
                uk = 1.0 - _sm01(2.8, 6.5, abs(z))
                h -= 1.6 * uk
                w = h + 0.55
            c = _lerp3((0.20, 0.40, 0.22), (0.36, 0.38, 0.36), _sm01(18.0, 75.0, abs(z)))
            return h, w, c

        if kind == "vm_kanopi":
            # Sacred amphitheatre cove (+2,650 m): curved `megabreccia` headwall around `x < -38` (`+2,720..+2,785 m`) cradling
            # the 95 m tilted Ancient Weeping Oculus, pouring a 65 m waterfall into the +2,648.6 m lily-and-stator-rib tarn (`(14, 0)`)!
            amph_r = math.hypot(max(0.0, -18.0 - x) * 1.35, z * 0.78)
            wall_u = _sm01(52.0, 165.0, amph_r) if x < 18.0 else _sm01(88.0, 210.0, abs(z))
            head_boost = 76.0 * _sm01(-26.0, -88.0, x) * (1.0 - _sm01(75.0, 155.0, abs(z)))
            h = 2650.8 + 112.0 * (wall_u ** 1.3) + head_boost + 2.8 * n_mac + 0.85 * n_med + 0.20 * n_fin
            w = -1e9
            tarn_d = math.hypot((x - 14.0) / 50.0, z / 38.0)
            if tarn_d < 1.12:
                tk = 1.0 - _sm01(0.68, 1.12, tarn_d)
                h = h * (1.0 - tk) + (2644.5 + 0.35 * n_fin) * tk
                if h < 2648.6:
                    w = 2648.62
            c = _lerp3((0.20, 0.42, 0.24), (0.38, 0.40, 0.39), _sm01(2656.0, 2715.0, h))
            return h, w, c

        if kind == "vm_veilpass":
            # Glaciated parabolic U-trough (+3,518 -> +3,655 m White Col frost scree on `x > +95`), braided boulder torrent (`|z| < 10`),
            # and steep `megabreccia` walls (`|z| > 64`) grooved by 4 `slidealder` avalanche chutes!
            col_climb = 136.0 * (_sm01(-185.0, 205.0, x) ** 1.12)
            u_wall = 175.0 * (_sm01(58.0, 210.0, abs(z)) ** 1.38)
            chute_dip = 0.0
            for cx_c in (-84.0, -24.0, 36.0, 92.0):
                chute_dip += 14.0 * math.exp(-(((x - cx_c) / 14.0) ** 2)) * _sm01(42.0, 125.0, abs(z))
            h = 3518.0 + col_climb + u_wall - chute_dip + 3.4 * n_mac + 1.0 * n_med + 0.24 * n_fin
            w = -1e9
            bz = abs(z - 4.5 * math.sin(x * 0.024))
            if bz < 10.5 and x < 125.0:
                bk = 1.0 - _sm01(4.0, 10.5, bz)
                h -= 2.6 * bk
                w = h + 0.45 if bz < 6.2 else -1e9
            scree_k = _sm01(85.0, 135.0, x)
            c_low = _lerp3((0.24, 0.44, 0.22), (0.38, 0.40, 0.38), _sm01(38.0, 110.0, abs(z)))
            c = _lerp3(c_low, (0.74, 0.78, 0.82), scree_k * 0.78)
            return h, w, c

        # `vm_southvale`: Perpetual-fog moraine boulder hollow (+2,865 m), pillow-moss hummocks, sunken dark-red peat trail, & bog tarn!
        hum = 3.2 * math.sin(x * 0.075 + 1.5 * n_mac) * math.cos(z * 0.072 + 1.4 * n_med)
        rim = 58.0 * (_sm01(105.0, 220.0, math.hypot(x * 0.8, z)) ** 1.3)
        tr_d = abs(z - 14.0 * math.sin(x * 0.022))
        tr_cut = 1.65 * (1.0 - _sm01(1.8, 5.2, tr_d))
        h = 2866.4 + hum + rim - tr_cut + 2.2 * n_mac + 0.65 * n_med + 0.16 * n_fin
        w = -1e9
        tarn_d = math.hypot(x + 28.0, z + 44.0)
        if tarn_d < 26.0:
            tk = 1.0 - _sm01(13.0, 26.0, tarn_d)
            h = h * (1.0 - tk) + (2861.8 + 0.2 * n_fin) * tk
            if h < 2864.5:
                w = 2864.52
        c = (0.38, 0.18, 0.14) if tr_d < 2.8 else _lerp3((0.22, 0.46, 0.22), (0.30, 0.50, 0.26), 0.5 + 0.4 * n_med)
        return h, w, c

    hero_specs = {
        "vm_hall": [
            (-64.0, 38.0, 14.0, -12.0, "Nurse-Log Cathedral Valley (+2,380 m) — 60 m Stilt-Rooted Veil-Cedars, 14 m Giant Veil-Ferns & Mire Spore-Spikes"),
            (54.0, -76.0, 92.0, -48.0, "Timpar-Kuran Formline Chieftain Totem-Hall, Salmon Smokehouse & Carved Inau Cairns"),
        ],
        "vm_gorge": [
            (62.0, -24.0, -12.0, 2.0, "Sol-Cleft Mossy Slot Chasm (+2,560 m) — Two-Tier Jade Cataract, Wedged Chasm Nurse-Logs & Split-Cedar Bridge"),
            (46.0, -64.0, 82.0, -72.0, "Cloud-Belt Crimson-Chalice & Veil-Comb Boles Beside the Timpar-Kuran Chasi-Noow Fort Spur"),
        ],
        "vm_kanopi": [
            (72.0, 36.0, -44.0, 0.0, "The Weeping Oculus of Kanopi (+2,650 m) — Colossal 95 m Tilted Ancient Intake Ring, 65 m Waterfall & Stator-Rib Tarn"),
            (48.0, -68.0, 84.0, -46.0, "Sacred Neutral Utari-Kuran Kanopi Sanctuary Shrine & Salvaged Bronze Stator Ribs"),
        ],
        "vm_veilpass": [
            (-76.0, -34.0, 28.0, 12.0, "Veilpass Parabolic U-Trough (+3,520 m) — Vivid Slide-Alder Avalanche Chutes, 65 m Megabreccia Spires & Boulder Torrent"),
            (56.0, -28.0, 132.0, 14.0, "White Col Frost-Scree Hypoxia Threshold (+3,655 m), Krummholz Stone-Pines & Timpar Ambush Crib"),
        ],
        "vm_southvale": [
            (-58.0, 28.0, 16.0, -14.0, "Southvale Pillow-Moss Labyrinth (+2,865 m) — Boulder-Burying Bryophyte Waves, Serpentine Cloud-Oaks & Red-Peat Trail"),
            (-54.0, 74.0, -92.0, 52.0, "Hush-Border Timpar-Kuran Watch Lodge & Perpetual-Fog Moraine Tarn"),
        ],
    }[kind]

    return _write_synth_world_bundle(
        biome, station, out_dir, eval_hw_col, hero_specs,
        "biomes/veiledmountains/PLAN.md (Godot-native Hoh-scale nurse-log rainforest, 95 m Kanopi Weeping Oculus, Sol-Cleft chasm logs & pillow-moss labyrinth)",
        agl=6.6,
    )


def _build_arch_station(biome: dict[str, Any], station: dict[str, Any], out_dir: str) -> dict[str, Any]:
    """Synthesize 2.0 m core + 32 m FarTerrain stations for The Arch (`confluence`, `dome`, `barrens`, `sound`, `cove`, `lakes`)."""
    kind = str(station["synthetic"])

    def eval_hw_col(x: float, z: float) -> tuple[float, float, tuple[float, float, float]]:
        n_mac = _fbm2(x * 0.0016, z * 0.0016, 9203)
        n_med = _fbm2(x * 0.0074, z * 0.0074, 9227)
        n_fin = _fbm2(x * 0.028, z * 0.028, 9251)

        if kind == "arch_confluence":
            # Two tributary valleys (`x < 6`: N `pH 11.5` serpentinite arm `z < 0`, S `pH 2.5` laterite-gossan arm `z > 0`)
            # merging at `x = 6` into an 88 m side-by-side Nernst proton-gradient tongue (`x in [6, 96]`, divided at `z = 0` by `curtain`)!
            fork_sep = 25.0 * (1.0 - _sm01(-92.0, 8.0, x))
            d_alk = abs(z + fork_sep) if x < 8.0 else abs(z + 3.2)
            d_acd = abs(z - fork_sep) if x < 8.0 else abs(z - 3.2)
            d_chan = min(d_alk, d_acd) if x < 8.0 else abs(z)
            chan_hw = 7.2 if x < 8.0 else 9.6
            grad_x = -0.042 * x
            wall_u = _sm01(18.0, 185.0, abs(z) - (fork_sep * 0.65 if x < 8.0 else 0.0))
            ridge_mid = 14.0 * (1.0 - _sm01(-75.0, 4.0, x)) * (1.0 - _sm01(3.0, 20.0, abs(z))) if x < 6.0 else 0.0
            h = 186.6 + grad_x + 74.0 * (wall_u ** 1.35) + ridge_mid + 2.6 * n_mac + 0.8 * n_med + 0.20 * n_fin
            # Flatten acid mud-pot hydrothermal bench at `(-42, 46)`, `r = 22 m`
            mud_d = math.hypot(x + 42.0, z - 46.0)
            if mud_d < 24.0:
                mk = 1.0 - _sm01(12.0, 24.0, mud_d)
                h = h * (1.0 - mk) + (192.4 + 0.35 * n_fin) * mk
            w_lvl = 184.6 + grad_x
            w = -1e9
            if d_chan < chan_hw + 3.5:
                ck = 1.0 - _sm01(chan_hw * 0.55, chan_hw + 3.5, d_chan)
                h -= 4.2 * ck
                if h < w_lvl:
                    w = w_lvl
            if mud_d < 15.0:
                c = _lerp3((0.74, 0.68, 0.22), (0.64, 0.44, 0.18), 0.5 + 0.4 * n_med)
            elif z < -1.5:
                # North alkaline green-black serpentinite & white brucite-travertine rim
                bruc_k = 1.0 - _sm01(5.0, 14.0, d_alk)
                c = _lerp3((0.16, 0.28, 0.22), (0.82, 0.85, 0.86), bruc_k * 0.65)
            else:
                # South acid brick-red gossan-laterite
                c = _lerp3((0.58, 0.22, 0.14), (0.68, 0.34, 0.16), 0.5 + 0.4 * n_med)
            return h, w, c

        if kind == "arch_dome":
            # Exhumed +863 m serpentinite detachment dome with ENE megamullion corrugations,
            # `12 m`-wide chrysotile shear trench (`z ~ -6, x in [-115, 95]`), & 9-step white travertine gour stair (`x in [-48, 36], z in [-2, 34]`).
            dome_r = math.hypot(x * 0.72, (z + 18.0) * 0.92)
            dome_arch = 56.0 * (1.0 - _sm01(18.0, 210.0, dome_r) ** 1.18)
            z_rot = -0.34 * x + 0.94 * z
            mullion = 5.4 * math.sin(z_rot * (2.0 * math.pi / 32.0) + 0.8 * n_mac)
            h = 842.0 + dome_arch + mullion + 2.8 * n_mac + 0.85 * n_med + 0.20 * n_fin
            tr_d = abs(z + 6.0 - 3.5 * math.sin(x * 0.025))
            if tr_d < 11.0 and -125.0 < x < 105.0:
                tk = 1.0 - _sm01(4.2, 11.0, tr_d)
                h -= 9.5 * tk
            # Travertine staircase bench (`x in [-48, 34], z in [-2, 36]`)
            in_stair = (-50.0 < x < 36.0 and -2.0 < z < 38.0)
            w = -1e9
            if in_stair:
                su = _sm01(-2.0, 38.0, z)
                step_y = 888.5 - 16.0 * (math.floor(su * 9.0) / 9.0)
                sk = (1.0 - _sm01(28.0, 46.0, abs(x + 7.0))) * (1.0 - _sm01(30.0, 38.0, z))
                h = h * (1.0 - 0.78 * sk) + step_y * (0.78 * sk)
                if sk > 0.55:
                    w = h + 0.18
                c = _lerp3((0.18, 0.28, 0.23), (0.86, 0.88, 0.90), sk * 0.88)
                return h, w, c
            c = _lerp3((0.14, 0.25, 0.20), (0.24, 0.36, 0.28), 0.5 + 0.4 * n_med)
            if tr_d < 6.5 and -120.0 < x < 100.0:
                c = _lerp3(c, (0.76, 0.82, 0.78), 0.55)
            return h, w, c

        if kind == "arch_barrens":
            # Brick-red nickel-laterite plateau (+418..+448 m) bitten by 6 Madagascarene `lavaka` amphitheatre gullies
            # exposing vivid apple-green garnierite saprolite walls, draining into central wash `z ~ 0` (+392 m).
            wash_d = abs(z - 8.0 * math.sin(x * 0.018))
            plat_u = _sm01(10.0, 38.0, wash_d)
            h = 393.0 + 34.0 * (plat_u ** 0.82) + 14.0 * _sm01(95.0, 215.0, abs(z)) + 2.4 * n_mac + 0.75 * n_med + 0.18 * n_fin
            lavakas = [(-58.0, -42.0, 28.0), (12.0, -52.0, 31.0), (68.0, -36.0, 26.0), (-36.0, 48.0, 29.0), (34.0, 46.0, 27.0), (-96.0, 38.0, 24.0)]
            garn_k = 0.0
            for lx, lz, lr in lavakas:
                ld = math.hypot((x - lx) * 0.92, (z - lz) * 0.82)
                # Throat connecting amphitheatre to central wash
                throat_w = abs(x - lx)
                in_throat = (lz < 0.0 and lz < z < 0.0) or (lz > 0.0 and 0.0 < z < lz)
                td = throat_w / 9.5 if in_throat else 9.0
                ed = min(ld / lr, max(td, 0.35))
                if ed < 1.18:
                    cut = 1.0 - _sm01(0.58, 1.18, ed)
                    h -= 22.5 * cut
                    wall_band = _sm01(0.42, 0.82, ed) * (1.0 - _sm01(0.95, 1.18, ed))
                    garn_k = max(garn_k, wall_band * 0.95 + cut * 0.45)
            w = 392.4 if (wash_d < 4.8 and h < 392.4) else -1e9
            c_lat = _lerp3((0.58, 0.21, 0.13), (0.68, 0.28, 0.16), 0.5 + 0.4 * n_med)
            c_gar = _lerp3((0.22, 0.62, 0.36), (0.34, 0.72, 0.46), 0.5 + 0.35 * n_fin)
            # Refuge forest spurs get dark rich humus-ultramafic tint where `plat_u > 0.85` and `garn_k < 0.05`
            refuge_k = _sm01(58.0, 92.0, wash_d) * (1.0 - min(1.0, garn_k * 3.0))
            c = _lerp3(c_lat, c_gar, min(1.0, garn_k))
            c = _lerp3(c, (0.20, 0.38, 0.22), refuge_k * 0.72)
            return h, w, c

        if kind == "arch_sound":
            # Segment-9 tidal sound (`z < -18`, `w = 0.0 m`) + 3 NE-trending flooded `gjar` fissure slots slicing onshore to `z = +54 m`,
            # western black ropy pahoehoe basalt bench (`x < -8`), and eastern `CO2` mofette hollow at `(56, 38)`.
            shore_u = _sm01(-34.0, 26.0, z)
            h = -11.5 + 26.0 * shore_u + 34.0 * (_sm01(56.0, 205.0, z) ** 1.25) + 2.4 * n_mac + 0.75 * n_med + 0.20 * n_fin
            # Carve 3 parallel NE-trending `gjar` fissure slots (`u_gja = (x - 0.38*z)`)
            for gx0 in (-44.0, 4.0, 48.0):
                gd = abs((x - 0.36 * z) - gx0)
                if gd < 9.5 and z < 56.0:
                    gk = (1.0 - _sm01(4.2, 9.5, gd)) * (1.0 - _sm01(42.0, 56.0, z))
                    h -= 19.5 * gk
            # Sunken `CO2` mofette bone-drift hollow at `(56, 38)` (`r = 18 m`)
            co2_d = math.hypot(x - 56.0, z - 38.0)
            if co2_d < 20.0:
                ck = 1.0 - _sm01(9.0, 20.0, co2_d)
                h -= 5.8 * ck
            w = 0.0 if h < 0.0 and co2_d >= 16.0 else -1e9
            if co2_d < 13.0:
                c = (0.48, 0.46, 0.40)
            elif x < -6.0:
                c = _lerp3((0.12, 0.12, 0.14), (0.20, 0.19, 0.21), 0.5 + 0.4 * n_med)
            else:
                c = _lerp3((0.16, 0.28, 0.22), (0.24, 0.40, 0.26), 0.5 + 0.4 * n_med)
            return h, w, c

        if kind == "arch_cove":
            # Horseshoe Fleet-Born Sanctuary Cove (`center (0, 14)`, `rx = 94 m, rz = 78 m`, floor `-11.5 m`, mean sea `w = 0.0 m`):
            #   - East `+76..+88 m` tsunami-safe ophiolite cliff-prow spur (`x > 52, z in [-76, 32]`) for `arcoforte_complex`
            #   - North `+64 m` travertine-drapery & Chimaera-flame headwall (`z < -56`)
            #   - West `+11..+22 m` Shore-Kin harbour bench (`x in [-126, -54], z in [-52, 52]`)
            #   - South sea entrance (`z > 54, |x| < 64`)
            basin_r = math.hypot(x / 88.0, (z - 12.0) / 74.0)
            mouth_open = (1.0 - _sm01(34.0, 68.0, abs(x))) * _sm01(24.0, 76.0, z)
            rim_u = _sm01(0.62, 1.24, basin_r) * (1.0 - 0.92 * mouth_open)
            h = -10.8 + 32.0 * (rim_u ** 0.92) + 2.2 * n_mac + 0.68 * n_med + 0.16 * n_fin
            # East `+76 m` Arcoforte cliff-prow spur (`center (84, -18)`)
            spur_k = _sm01(42.0, 74.0, x) * (1.0 - _sm01(48.0, 96.0, abs(z + 18.0)))
            h += 60.0 * (spur_k ** 0.85)
            # Flat Arcoforte summit pad around `(82, -18)` (`r = 24 m` at `+77.5 m`)
            pad_d = math.hypot(x - 82.0, z + 18.0)
            if pad_d < 26.0:
                pk = 1.0 - _sm01(15.0, 26.0, pad_d)
                h = h * (1.0 - pk) + 77.5 * pk
            # North travertine waterfall headwall (`z < -52`)
            n_wall = _sm01(-46.0, -86.0, z) * (1.0 - 0.4 * spur_k)
            h += 48.0 * (n_wall ** 0.95)
            # West Shore-Kin village terrace bench (`x in [-118, -58], z in [-42, 42]` flattened around `+13.5..+17.5 m`)
            if -124.0 < x < -54.0 and -48.0 < z < 48.0:
                bk = (1.0 - _sm01(24.0, 36.0, abs(x + 86.0))) * (1.0 - _sm01(32.0, 48.0, abs(z)))
                h = h * (1.0 - 0.65 * bk) + (14.8 + 0.08 * (-x - 58.0)) * (0.65 * bk)
            w = 0.0 if h < 0.0 else -1e9
            if z < -50.0 and abs(x) < 42.0:
                c = _lerp3((0.20, 0.30, 0.25), (0.84, 0.86, 0.88), 0.65)
            elif h < 7.2:
                c = _lerp3((0.14, 0.24, 0.21), (0.76, 0.80, 0.82), 0.28 + 0.25 * n_med)
            else:
                c = _lerp3((0.16, 0.30, 0.22), (0.24, 0.44, 0.26), 0.5 + 0.4 * n_med)
            return h, w, c

        # `arch_lakes`: Upper Rift Lake (`x < -28`, `w = +14.5 m`) + 56 m Pamukkale travertine sill (`x in [-28, 28]`)
        # + Lower Rift Lake (`x > 28`, `w = +6.0 m`, exiting ENE as `Mere-Upe` river)!
        sill_u = _sm01(-32.0, 32.0, x)
        base_y = 17.2 - 8.5 * sill_u
        valley_wall = 68.0 * (_sm01(48.0, 195.0, abs(z)) ** 1.32)
        h = base_y + valley_wall + 2.4 * n_mac + 0.72 * n_med + 0.18 * n_fin
        w = -1e9
        up_d = math.hypot((x + 86.0) / 62.0, (z + 4.0) / 44.0)
        lo_d = math.hypot((x - 86.0) / 64.0, (z - 6.0) / 46.0)
        if up_d < 1.12:
            uk = 1.0 - _sm01(0.68, 1.12, up_d)
            h = h * (1.0 - uk) + (9.2 + 0.3 * n_fin) * uk
            if h < 14.5:
                w = 14.5
        elif lo_d < 1.12 or (x > 135.0 and abs(z - 10.0) < 12.0):
            lk = (1.0 - _sm01(0.68, 1.12, lo_d)) if lo_d < 1.12 else (1.0 - _sm01(5.0, 12.0, abs(z - 10.0)))
            h = h * (1.0 - lk) + (1.4 + 0.3 * n_fin) * lk
            if h < 6.0:
                w = 6.0
        elif -30.0 <= x <= 30.0 and abs(z) < 34.0:
            # Bright-white Pamukkale travertine gour sill descending `+14.5 -> +6.0 m`
            sk = 1.0 - _sm01(20.0, 34.0, abs(z))
            step_h = 14.4 - 8.2 * (math.floor(_sm01(-28.0, 28.0, x) * 8.0) / 8.0)
            h = h * (1.0 - 0.82 * sk) + step_h * (0.82 * sk)
            if sk > 0.45:
                w = h + 0.16
            c = _lerp3((0.18, 0.32, 0.24), (0.88, 0.90, 0.92), sk * 0.92)
            return h, w, c
        c = _lerp3((0.16, 0.30, 0.22), (0.26, 0.46, 0.28), 0.5 + 0.4 * n_med)
        return h, w, c

    hero_specs = {
        "arch_confluence": [
            (64.0, -26.0, -8.0, 2.0, "Proton-Gradient Confluence (+185 m) — pH 11.5 Cerulean vs pH 2.5 Rust Streams, Nernst Curtain & Chimaera Flames"),
            (-18.0, 14.0, -44.0, 46.0, "Boiling Gossan Acid Mud Pots (>=62 C Bare Sulfur Bench), Electric-Teal Pycnandra & Seam-Wader Hexapods"),
        ],
        "arch_dome": [
            (46.0, 48.0, -14.0, 8.0, "Exhumed Serpentinite Core-Complex Dome (+863 m) — Megamullions, 9-Step Travertine Stair & Chimaera Rock-Flames"),
            (-64.0, 18.0, -12.0, -6.0, "Chrysotile-Veined Tectonic Shear Trench, pH 11.5 Alkaline Vent & Verdigris-Browser Hexapods"),
        ],
        "arch_barrens": [
            (-18.0, 8.0, -56.0, -40.0, "Nickel-Laterite Barrens (+410 m, Ni=180) — Garnierite Lavaka Amphitheatres, Araucaria Spurs & Teal-Sap Pycnandra"),
            (22.0, -12.0, 66.0, -34.0, "Apple-Green Garnierite Saprolite Gully Walls & New Caledonian Ultramafic Refuge Canopy"),
        ],
        "arch_sound": [
            (-52.0, 28.0, 4.0, -24.0, "Segment-9 Flooded Gjar Basalt Sound — Ropy Pahoehoe Pseudocraters & 11 Lost-City Brucite White Stacks"),
            (28.0, 24.0, 56.0, 38.0, "Sunken CO2 Mofette Bone-Drift Hollow & Stalking 6-Limbed Hollow-Waiter Hexapods"),
        ],
        "arch_cove": [
            (-58.0, 38.0, 34.0, -16.0, "Fleet-Born Sanctuary Cove — +76 m Arcoforte Spur, 14.3 m Macrotide, Lost-City Stacks & Travertine Draperies"),
            (-36.0, 22.0, -82.0, -6.0, "Shore-Kin Paktong-Foundry & Byssus-Court Harbour Bench Village Above Moored Twin-Hull Arks"),
        ],
        "arch_lakes": [
            (52.0, -38.0, -4.0, 0.0, "Stepped Rift Paternoster Lakes (+14.5 m & +6.0 m) — 16 Pamukkale Travertine Gours & Mere-Upe Headwaters"),
            (-42.0, 34.0, -84.0, -4.0, "Upper Milky-Cerulean Alkaline Rift Basin, Chimaera Flames, Araucaria & Verdigris-Mangrove Shore"),
        ],
    }[kind]

    return _write_synth_world_bundle(
        biome, station, out_dir, eval_hw_col, hero_specs,
        "biomes/arch/PLAN.md (Godot-native NW ultramafic serpentinite dome, lavaka nickel-laterite barrens, Nernst proton-gradient curtain & 14.3 m macrotidal Arcoforte Cove)",
        agl=6.6,
    )


def _build_steaming_seamounts_station(biome: dict[str, Any], station: dict[str, Any], out_dir: str) -> dict[str, Any]:
    """Synthesize 2.0 m core + 32 m FarTerrain stations for Steaming Seamounts (`coast`, `caldera`, `laze-shoal`)."""
    kind = str(station["synthetic"])

    def eval_hw_col(x: float, z: float) -> tuple[float, float, tuple[float, float, float]]:
        n_mac = _fbm2(x * 0.0017, z * 0.0017, 9311)
        n_med = _fbm2(x * 0.0078, z * 0.0078, 9337)
        n_fin = _fbm2(x * 0.029, z * 0.029, 9371)

        if kind == "ss_coast":
            # Black-sand beach & perched pillow-lava tide-pool reef (`z < 14`, `w = 0.0 m`) backed by `+74 m` golden palagonite
            # tuff-ring tsunami refuge (`center (42, 82)`) and `55-62 C` warm `ash_brooder` geothermal sand apron (`(-46, 28)`).
            beach_u = _sm01(-64.0, 26.0, z)
            h = -9.2 + 17.5 * beach_u + 26.0 * (_sm01(38.0, 195.0, z) ** 1.18) + 2.0 * n_mac + 0.65 * n_med + 0.16 * n_fin
            # Pillow-lava intertidal reef terrace (`x in [-34, 48], z in [-28, 6]` around `+0.6..+1.8 m`)
            reef_k = (1.0 - _sm01(28.0, 46.0, abs(x - 6.0))) * (1.0 - _sm01(12.0, 24.0, abs(z + 11.0)))
            h = h * (1.0 - 0.72 * reef_k) + (1.15 + 0.35 * n_med) * (0.72 * reef_k)
            # `+74 m` golden palagonite tuff-ring tsunami refuge spur (`center (44, 82)`)
            tuff_d = math.hypot((x - 44.0) * 0.78, (z - 82.0) * 0.92)
            tuff_k = 1.0 - _sm01(20.0, 74.0, tuff_d)
            h += 54.0 * (tuff_k ** 0.88)
            w = 0.0 if h < 0.0 else -1e9
            warm_d = math.hypot(x + 46.0, z - 28.0)
            if tuff_k > 0.18:
                c = _lerp3((0.58, 0.44, 0.22), (0.70, 0.54, 0.28), 0.5 + 0.4 * n_med)
            elif warm_d < 24.0:
                c = _lerp3((0.15, 0.14, 0.15), (0.48, 0.38, 0.20), (1.0 - warm_d / 24.0) * 0.65)
            elif z < 18.0:
                c = _lerp3((0.11, 0.11, 0.13), (0.17, 0.17, 0.19), 0.5 + 0.4 * n_med)
            else:
                c = _lerp3((0.18, 0.32, 0.20), (0.28, 0.44, 0.24), 0.5 + 0.4 * n_med)
            return h, w, c

        if kind == "ss_caldera":
            # Main breached Krakatoan palagonite caldera (`r_ring = 114 m`, `+64..+138 m` crest), south sea breach (`z > 55, |x| < 42`),
            # steaming sulphur-turquoise flooded throat (`w = 0.2 m`, inner crater `-28 m`), & resurgent blister islet at `(0, -8)` (`+9.8 m`).
            cr = math.hypot(x, z)
            ring_prof = math.exp(-(((cr - 112.0) / 36.0) ** 2))
            breach_k = (1.0 - _sm01(24.0, 52.0, abs(x))) * _sm01(34.0, 78.0, z)
            throat_dep = 29.0 * (1.0 - _sm01(48.0, 86.0, cr))
            outer_sea = 14.0 * _sm01(142.0, 215.0, cr)
            azimuth_jag = 16.0 * math.sin(math.atan2(z, x) * 5.0 + 1.4 * n_mac) * ring_prof
            h = 2.0 + (122.0 * ring_prof + azimuth_jag) * (1.0 - 0.94 * breach_k) - throat_dep - outer_sea + 2.8 * n_mac + 0.85 * n_med + 0.22 * n_fin
            # Resurgent hyaloclastite blister islet at `(0, -8)` (`r = 22 m`, peak `+10.4 m`)
            blist_d = math.hypot(x, z + 8.0)
            if blist_d < 26.0:
                bk = 1.0 - _sm01(10.0, 26.0, blist_d)
                h = h * (1.0 - bk) + (10.2 + 0.5 * n_fin) * bk
            w = 0.2 if (cr < 95.0 and h < 0.2) else (0.0 if h < 0.0 else -1e9)
            if blist_d < 19.0 or (72.0 < cr < 92.0 and z < 10.0 and abs(n_med) > 0.16):
                # Native yellow-sulphur fumarole aprons
                c = _lerp3((0.72, 0.66, 0.20), (0.56, 0.44, 0.22), 0.45 + 0.4 * n_fin)
            elif cr < 126.0:
                c = _lerp3((0.58, 0.43, 0.22), (0.36, 0.28, 0.18), 0.4 + 0.4 * n_med)
            else:
                c = _lerp3((0.18, 0.34, 0.22), (0.44, 0.36, 0.22), 0.5 + 0.35 * n_med)
            return h, w, c

        # `ss_laze_shoal`: Active vesicular-basalt lava delta advancing from `z < -16` into sea (`z > -16`, `w = 0.0 m`)
        # with undulating lobe front `z_front`, 5 littoral spatter cones, & east serpentinite brucite-vent shoal (`x > 46, z > -8`).
        z_front = -14.0 + 11.0 * math.sin(x * 0.042 + 0.9 * n_mac)
        delta_k = 1.0 - _sm01(z_front - 6.0, z_front + 10.0, z)
        kipuka_rise = 28.0 * (_sm01(-24.0, -185.0, z) ** 1.12)
        h = -8.6 + 14.5 * delta_k + kipuka_rise + 2.2 * n_mac + 0.72 * n_med + 0.20 * n_fin
        # East serpentinite brucite shoal (`(72, 24)`, peaking around `-1.5..+3.2 m`)
        shoal_d = math.hypot((x - 72.0) * 0.8, (z - 24.0) * 0.9)
        if shoal_d < 42.0:
            sk = 1.0 - _sm01(18.0, 42.0, shoal_d)
            h = max(h, -2.2 + 5.2 * sk + 0.4 * n_fin)
        w = 0.0 if h < 0.0 else -1e9
        if shoal_d < 36.0:
            c = _lerp3((0.16, 0.28, 0.23), (0.82, 0.85, 0.86), 0.45)
        elif abs(z - z_front) < 11.0 and abs(x) < 82.0:
            # White chloride sublimate & quenched glass-rind sea-entry bench
            c = _lerp3((0.14, 0.14, 0.16), (0.74, 0.74, 0.70), 0.45 + 0.35 * n_fin)
        elif z < -72.0:
            c = _lerp3((0.16, 0.26, 0.18), (0.22, 0.36, 0.22), 0.5 + 0.4 * n_med)
        else:
            c = _lerp3((0.11, 0.11, 0.12), (0.18, 0.17, 0.18), 0.5 + 0.4 * n_med)
        return h, w, c

    hero_specs = {
        "ss_coast": [
            (-54.0, 16.0, 16.0, -8.0, "Surtseyan Black-Sand Shore — Perched Pillow-Lava Tide Pools, +70 m Palagonite Tuff-Ring Refuge & Offshore Plume"),
            (-18.0, 44.0, -48.0, 26.0, "55-62 C Geothermal Black-Sand Apron — Thermotropic Steam-Fans & Nesting 6-Limbed Ash-Brooder Hexapods"),
        ],
        "ss_caldera": [
            (-68.0, -64.0, 6.0, 8.0, "Breached Krakatoan Palagonite Caldera (+142 m) — Steaming Sulphur-Turquoise Throat, Blister Islet & Sea Breach"),
            (54.0, -48.0, 2.0, -8.0, "Resurgent Hyaloclastite Blister Islet & >=62 C Bare Yellow Native-Sulphur Fumarole Aprons"),
        ],
        "ss_laze_shoal": [
            (62.0, 26.0, -14.0, -14.0, "Quenching Basalt Lava-Delta Shoal — Billowing White HCl Laze Plumes, Spatter Cones & Brucite Chimneys"),
            (-58.0, -52.0, -8.0, -16.0, "Vesicular Pahoehoe Lobe Front, Chloride Sublimates & Pioneer Lava-Leaf Kipukas"),
        ],
    }[kind]

    return _write_synth_world_bundle(
        biome, station, out_dir, eval_hw_col, hero_specs,
        "biomes/arch/PLAN.md rmvseamounts (Godot-native Surtseyan black-sand tuff-ring shore, breached Krakatoan sulphur caldera & HCl laze lava-delta)",
        agl=6.6,
    )


def _build_drownlands_station(biome: dict[str, Any], station: dict[str, Any], out_dir: str) -> dict[str, Any]:
    """Synthesize 2.0 m core + 32 m FarTerrain stations for The Drownlands (`shoal`, `bar`, `drowned`, `skerry`)."""
    kind = str(station["synthetic"])

    def eval_hw_col(x: float, z: float) -> tuple[float, float, tuple[float, float, float]]:
        n_mac = _fbm2(x * 0.0016, z * 0.0016, 9413)
        n_med = _fbm2(x * 0.0075, z * 0.0075, 9439)
        n_fin = _fbm2(x * 0.028, z * 0.028, 9467)

        if kind == "dw_shoal":
            # 4:1 sea-to-skerry serpentinite archipelago (`w = 0.0 m`) cut E-W along `z ~ 0` by the `-84 m` Ark-Ward trench,
            # flanked by 7 dark waxy serpentinite skerries (`+19..+34 m`, all `< +48 m` trimline)!
            h = -7.8 + 2.2 * n_mac + 0.65 * n_med + 0.18 * n_fin
            trench_d = abs(z - 5.0 * math.sin(x * 0.019))
            if trench_d < 22.0:
                tk = 1.0 - _sm01(6.5, 22.0, trench_d)
                h -= 76.0 * (tk ** 1.15)
            skerries = [
                (-68.0, -36.0, 34.0, 29.5), (52.0, -40.0, 38.0, 34.0), (-22.0, 46.0, 32.0, 24.5),
                (76.0, 42.0, 34.0, 27.0), (-106.0, 38.0, 28.0, 21.0), (12.0, -86.0, 30.0, 26.0), (96.0, -82.0, 26.0, 19.5),
            ]
            bruc_rim = 0.0
            for sx, sz, sr, sh_pk in skerries:
                sd = math.hypot((x - sx) * 0.92, (z - sz) * 1.06)
                if sd < sr * 1.35:
                    sk = 1.0 - _sm01(sr * 0.22, sr * 1.35, sd)
                    h = max(h, -6.0 + (sh_pk + 6.0) * (sk ** 0.90) + 0.7 * n_med)
                    if 0.0 <= h <= 3.6:
                        bruc_rim = max(bruc_rim, 1.0 - abs(h - 1.5) / 2.2)
            w = 0.0 if h < 0.0 else -1e9
            c = _lerp3((0.14, 0.25, 0.21), (0.20, 0.36, 0.28), 0.5 + 0.4 * n_med)
            c = _lerp3(c, (0.84, 0.87, 0.88), bruc_rim * 0.60)
            return h, w, c

        if kind == "dw_bar":
            # V-chevron imbricated megatsunami boulder bar (`apex (-14, -6)` at `+24.5 m`, arms to `(96, 58)` and `(88, -68)`)
            # sheltering inner lagoon (`x > 12`, `w = 0.0 m`) from open western surf (`x < -20`, `w = 0.0 m`)!
            # Distance to two chevron segments:
            def seg_d(px: float, pz: float, ax: float, az: float, bx: float, bz: float) -> tuple[float, float]:
                vx, vz = bx - ax, bz - az
                t = max(0.0, min(1.0, ((px - ax) * vx + (pz - az) * vz) / max(1e-5, vx * vx + vz * vz)))
                return math.hypot(px - (ax + t * vx), pz - (az + t * vz)), t

            d1, t1 = seg_d(x, z, -16.0, -4.0, 102.0, 62.0)
            d2, t2 = seg_d(x, z, -16.0, -4.0, 96.0, -72.0)
            if d1 <= d2:
                bd, bt = d1, t1
            else:
                bd, bt = d2, t2
            bar_hw = 28.0 - 8.0 * bt
            bar_pk = 24.8 - 9.5 * bt
            h = -6.4 + 1.8 * n_mac + 0.65 * n_med + 0.20 * n_fin
            if bd < bar_hw * 1.45:
                bk = 1.0 - _sm01(bar_hw * 0.25, bar_hw * 1.45, bd)
                h = max(h, -5.5 + (bar_pk + 5.5) * (bk ** 0.86) + 0.9 * n_med)
            w = 0.0 if h < 0.0 else -1e9
            c = _lerp3((0.16, 0.24, 0.21), (0.28, 0.30, 0.29), 0.5 + 0.4 * n_med)
            return h, w, c

        if kind == "dw_drowned":
            # Subsiding SE sedimentary `drown-coal-measure` lagoon (`ultramafic = 0`, `w = 0.0 m`, bed `-1.2..-4.4 m` for 140+ `snaggrove` trunks),
            # framed on NE (`x > 54, z < -22`) & SW (`x < -64, z > 28`) by stepped buff-sandstone, grey-shale & jet-black coal-seam benches!
            lag_r = math.hypot((x + 4.0) / 96.0, (z - 2.0) / 82.0)
            bench_ne = _sm01(44.0, 88.0, x - 0.55 * z)
            bench_sw = _sm01(52.0, 98.0, -x + 0.52 * z)
            bench_u = max(bench_ne, bench_sw, _sm01(1.08, 1.85, lag_r) * 0.85)
            # Stepped coal-measure bedding terraces (`+1.5 -> +16.5 m`)
            stepped = 16.5 * (math.floor(bench_u * 6.0) / 6.0) * 0.55 + 16.5 * bench_u * 0.45
            h = -3.2 + stepped + 1.4 * n_mac + 0.48 * n_med + 0.14 * n_fin
            w = 0.0 if h < 0.0 else -1e9
            # Jet-black 1.2 m coal seam exposed around `h in [2.6, 4.0]` & `[8.2, 9.4]`!
            if (2.5 <= h <= 3.9) or (8.2 <= h <= 9.4):
                c = (0.12, 0.12, 0.13)
            elif h > 0.4:
                c = _lerp3((0.54, 0.47, 0.36), (0.42, 0.41, 0.39), 0.5 + 0.4 * n_med)
            else:
                c = (0.28, 0.30, 0.27)
            return h, w, c

        # `dw_skerry`: Uplifted `+196 m` ultramafic horst island (`center (16, -12)`) surrounded by sea (`w = 0.0 m`)
        # with razor-sharp `+48.0 m` megatsunami trimline separating bare/coppice serpentinite from virgin cloud-forest!
        ir = math.hypot((x - 16.0) * 0.84, (z + 12.0) * 0.96)
        az = math.atan2(z + 12.0, x - 16.0)
        rib = 1.0 + 0.11 * math.sin(az * 4.0 + 0.8 * n_mac)
        isl_u = 1.0 - _sm01(14.0, 146.0, ir / rib)
        h = -11.0 + 207.0 * (isl_u ** 1.12) + 3.2 * n_mac + 0.9 * n_med + 0.22 * n_fin
        # Carve sheltered whaler mooring cove at `(-82, 36)`
        cove_d = math.hypot(x + 82.0, z - 36.0)
        if cove_d < 34.0:
            ck = 1.0 - _sm01(14.0, 34.0, cove_d)
            h = min(h, -4.8 * ck + h * (1.0 - ck))
        w = 0.0 if h < 0.0 else -1e9
        if h < 48.0:
            # Wave-scoured green-black serpentinite below `+48.0 m` trimline
            c = _lerp3((0.14, 0.24, 0.20), (0.22, 0.32, 0.26), 0.5 + 0.4 * n_med)
        else:
            # Intact ultramafic refuge cloud-forest humus above `+48.0 m`
            c = _lerp3((0.18, 0.40, 0.22), (0.26, 0.48, 0.26), 0.5 + 0.4 * n_med)
        return h, w, c

    hero_specs = {
        "dw_shoal": [
            (-14.0, 34.0, 18.0, -18.0, "Ark-Ward Trench Shoal (-84 m Trench) — 7 Serpentinite Skerries, Brucite Chimneys & Moored Fleet-Born Arks"),
            (36.0, -26.0, -52.0, -28.0, "Interactive -9.5 m Ghost-Tsunami Drawdown Shelf, Subtidal Shoal-Kelp & 260 Hz Hydrophone Buoy"),
        ],
        "dw_bar": [
            (-54.0, 34.0, 6.0, -4.0, "Megatsunami Megaboulder Chevron Bar (+24.5 m) — Prou-Torre Wave-Splitter Keep & Inner Teal-Coppice Lagoon"),
            (38.0, -18.0, 18.0, 16.0, "Fleet-Born Sacrificial 22%-Ni Phytomined Nickel-Ash Calcining Retort & Sheltered Seagrass Basin"),
        ],
        "dw_drowned": [
            (-48.0, -42.0, 8.0, 6.0, "Coal-Measure Snaggrove Lagoon (Ultramafic=0) — 140+ Mineralized White Trunks, Visor-Oysters & Moored Arks"),
            (24.0, 18.0, 72.0, -34.0, "Stepped Jet-Black Coal-Seam & Sandstone Shore Bench (Zero Ni-Hyperaccumulators, Zero Land Cottages)"),
        ],
        "dw_skerry": [
            (-86.0, 56.0, 12.0, -10.0, "Horst Trimline Skerry (+196 m) — Razor-Sharp +48.0 m Megatsunami Trimline Below Virgin Araucaria Cloud-Forest"),
            (-52.0, 24.0, -78.0, 36.0, "Fleet-Born +48.0 m Trimline Cairn, Double-Dark Tide Gauge & Sheltered Whaler Mooring Cove"),
        ],
    }[kind]

    return _write_synth_world_bundle(
        biome, station, out_dir, eval_hw_col, hero_specs,
        "biomes/drownlands/PLAN.md (Godot-native 4:1 serpentinite skerry archipelago, -84 m Ark-Ward trench, +48.0 m trimline & coal-measure snaggrove lagoon)",
        agl=6.6,
    )


def _build_arcflow_station(biome: dict[str, Any], station: dict[str, Any], out_dir: str) -> dict[str, Any]:
    """Synthesize 2.0 m core + 32 m FarTerrain stations for Arcflow / Kulaneva (`klint`, `koski`, `seep`, `neva`, `auger`)."""
    kind = str(station["synthetic"])

    def eval_hw_col(x: float, z: float) -> tuple[float, float, tuple[float, float, float]]:
        n_mac = _fbm2(x * 0.0016, z * 0.0016, 9511)
        n_med = _fbm2(x * 0.0074, z * 0.0074, 9539)
        n_fin = _fbm2(x * 0.028, z * 0.028, 9587)

        if kind == "af_klint":
            # Baltic-style `55.0 m` Klint horseshoe waterfall escarpment:
            #   - Upper alvar limestone & kukersite plateau (`z < z_lip(x)`, `+60..+66 m`, upper river `|x| < 16`, `w = 58.6 m`)
            #   - Horseshoe cliff arc around `(0, -24)` (`z_lip = -24 - 16*exp(-(x/26)^2)`) dropping `55.0 m` to `+3.6 m` plunge pool!
            z_lip = -22.0 - 16.0 * math.exp(-((x / 26.0) ** 2))
            scarp_u = 1.0 - _sm01(z_lip - 4.5, z_lip + 7.5, z)
            h = 6.2 + 54.5 * scarp_u + 14.0 * _sm01(86.0, 215.0, abs(x)) + 1.8 * n_mac + 0.55 * n_med + 0.14 * n_fin
            w = -1e9
            pool_d = math.hypot(x / 32.0, (z - 2.0) / 28.0)
            if z < z_lip - 2.0 and abs(x) < 17.5:
                # Upper Mere-Upe river channel approaching lip (`w = 58.6 m`)
                uk = 1.0 - _sm01(9.0, 17.5, abs(x))
                h -= 3.8 * uk
                if h < 58.6:
                    w = 58.6
            elif pool_d < 1.15 and z > z_lip + 3.0:
                pk = 1.0 - _sm01(0.68, 1.15, pool_d)
                h = h * (1.0 - pk) + (-1.2 + 0.25 * n_fin) * pk
                if h < 3.6:
                    w = 3.6
            elif z >= 22.0 and abs(x - 6.0 * math.sin((z - 22.0) * 0.022)) < 16.5:
                rd = abs(x - 6.0 * math.sin((z - 22.0) * 0.022))
                rk = 1.0 - _sm01(8.5, 16.5, rd)
                h -= 4.4 * rk
                if h < 3.55:
                    w = 3.55
            if abs(z - z_lip) < 6.5:
                # Golden kukersite oil-shale over blue-green glauconite clay cliff band
                c = (0.64, 0.54, 0.34) if h > 24.0 else (0.24, 0.42, 0.42)
            else:
                c = _lerp3((0.24, 0.46, 0.22), (0.34, 0.52, 0.26), 0.5 + 0.4 * n_med)
            return h, w, c

        if kind == "af_koski":
            # 3-step Bushveld zebra-cumulate *koski* rapids (`x = -56` +112 m -> `x = -8` +104 m -> `x = 40` +96 m -> +90.5 m)
            # along `|z| < 16`, with Earth spruce/birch north bank (`z < -16`) & Mg/Ca>8 crimson Carnelian ultramafic south ridge (`z > 32`)!
            s1 = 7.8 * (1.0 - _sm01(-60.0, -50.0, x))
            s2 = 7.8 * (1.0 - _sm01(-13.0, -3.0, x))
            s3 = 6.2 * (1.0 - _sm01(35.0, 45.0, x))
            base_r = 92.0 + s1 + s2 + s3 - 0.02 * x
            bank_u = _sm01(14.0, 175.0, abs(z))
            h = base_r + 44.0 * (bank_u ** 1.18) + 2.2 * n_mac + 0.72 * n_med + 0.18 * n_fin
            rz = abs(z - 4.0 * math.sin(x * 0.026))
            w = -1e9
            if rz < 15.5:
                rk = 1.0 - _sm01(8.0, 15.5, rz)
                h -= 3.6 * rk
                w = base_r - 0.85 if rz < 11.5 else -1e9
            if rz < 24.0:
                # Zebra-layered black chromitite / bronze pyroxenite / white anorthosite cumulate rock bench
                band = math.sin((x * 0.42 + z * 0.24) * 1.35)
                c = (0.14, 0.14, 0.16) if band < -0.35 else ((0.78, 0.78, 0.80) if band > 0.42 else (0.46, 0.36, 0.24))
            elif z > 34.0:
                # High Mg/Ca > 8 ultramafic Carnelian *Erythrophyll* south ridge
                c = _lerp3((0.46, 0.16, 0.20), (0.34, 0.18, 0.20), 0.5 + 0.4 * n_med)
            else:
                c = _lerp3((0.24, 0.46, 0.22), (0.32, 0.50, 0.26), 0.5 + 0.4 * n_med)
            return h, w, c

        if kind == "af_seep":
            # Basal serpentinite obduction thrust (`z < -18`, `+168..+206 m` Mg/Ca>8 crimson Carnelian scarp) venting `pH 11.5` water
            # down a 6-tread white travertine gour cascade (`x in [-28, 30], z in [-20, 38]`) + 4 *Jumala-Tuli* H2/CH4 cold-flames!
            thrust_u = 1.0 - _sm01(-48.0, -8.0, z)
            h = 146.5 + 48.0 * (thrust_u ** 1.08) + 18.0 * _sm01(92.0, 210.0, abs(x)) + 2.4 * n_mac + 0.75 * n_med + 0.18 * n_fin
            w = -1e9
            in_tufa = (-30.0 < x < 32.0 and -22.0 < z < 42.0)
            if in_tufa:
                tu = _sm01(-22.0, 42.0, z)
                tk = (1.0 - _sm01(18.0, 30.0, abs(x - 1.0))) * (1.0 - _sm01(34.0, 42.0, z))
                tread_y = 168.0 - 20.5 * (math.floor(tu * 6.0) / 6.0)
                h = h * (1.0 - 0.82 * tk) + tread_y * (0.82 * tk)
                if tk > 0.52:
                    w = h + 0.18
                c = _lerp3((0.24, 0.44, 0.24), (0.86, 0.89, 0.92), tk * 0.90)
                return h, w, c
            if z < -18.0:
                # Mg/Ca > 8 serpentinite obduction scarp -> crimson Carnelian Erythrophyll cover!
                c = _lerp3((0.46, 0.15, 0.19), (0.20, 0.28, 0.23), 0.35 + 0.3 * n_med)
            else:
                # Foredeep Ca-buffered carbonate bench -> green Earth broadleaf/spruce cover!
                c = _lerp3((0.24, 0.48, 0.24), (0.34, 0.54, 0.26), 0.5 + 0.4 * n_med)
            return h, w, c

        if kind == "af_neva":
            # Patterned humic `raha-maak` Fe-Ni penny-ore fen (`+48.4..+50.2 m`, tea-amber pools & channel `w = +48.2 m`)
            # pierced by 6 waxy serpentinite *kalju-selka* basement islands (`Mg/Ca > 8` crimson Carnelian flora)!
            h = 48.8 + 0.9 * math.sin(x * 0.055 + n_mac) * math.cos(z * 0.052 + n_med) + 12.0 * (_sm01(135.0, 225.0, math.hypot(x, z)) ** 1.3) + 0.45 * n_med + 0.12 * n_fin
            islands = [(-56.0, -26.0, 26.0, 14.5), (38.0, -34.0, 28.0, 16.5), (-10.0, 34.0, 24.0, 12.5), (74.0, 24.0, 26.0, 15.0), (-92.0, 40.0, 22.0, 11.5), (86.0, -56.0, 24.0, 13.5)]
            carn_k = 0.0
            for ix, iz, ir, ih in islands:
                idist = math.hypot((x - ix) * 0.88, (z - iz) * 1.08)
                if idist < ir * 1.25:
                    ik = 1.0 - _sm01(ir * 0.25, ir * 1.25, idist)
                    h += ih * (ik ** 0.90)
                    carn_k = max(carn_k, _sm01(50.2, 52.0, h))
            # Bog pools & sluggish fen stream (`z ~ -2 + 10*sin(x*0.02)`)
            chan_d = abs(z + 2.0 - 10.0 * math.sin(x * 0.020))
            pool1 = math.hypot(x + 22.0, z + 4.0)
            pool2 = math.hypot(x - 24.0, z + 6.0)
            pool3 = math.hypot(x + 34.0, z - 48.0)
            w = -1e9
            if carn_k < 0.05 and (chan_d < 7.5 or pool1 < 18.0 or pool2 < 17.0 or pool3 < 16.0):
                pk = max(
                    1.0 - _sm01(3.5, 7.5, chan_d),
                    1.0 - _sm01(9.0, 18.0, pool1),
                    1.0 - _sm01(8.5, 17.0, pool2),
                    1.0 - _sm01(8.0, 16.0, pool3),
                )
                h -= 2.2 * pk
                if h < 48.25:
                    w = 48.25
            if carn_k > 0.15:
                c = _lerp3((0.46, 0.15, 0.19), (0.18, 0.26, 0.22), 0.32 + 0.3 * n_med)
            elif h < 48.7:
                # Rust-metallic `raha-maak` Fe-Ni penny-ore bog-pool apron
                c = _lerp3((0.38, 0.22, 0.12), (0.28, 0.34, 0.18), 0.45 + 0.4 * n_fin)
            else:
                c = _lerp3((0.26, 0.46, 0.20), (0.38, 0.44, 0.22), 0.5 + 0.4 * n_med)
            return h, w, c

        # `af_auger`: High `Mg/Ca = 14` crimson Carnelian serpentinite plateau (+168..+194 m) sliced across N62E by a
        # sterile `68.0 m`-wide (`|d_swath| <= 34.0 m`) bone-white Orbital Bleach-Swath, with the Ancient `ecof_soil_auger`
        # Terra-Doser Rig at `(64.0, -28.0)` punching a circular `45.0 m` green Earth oasis disc!
        h = 171.0 + 18.0 * _sm01(88.0, 215.0, math.hypot(x * 0.85, z)) + 2.6 * n_mac + 0.8 * n_med + 0.18 * n_fin
        # N62E swath normal: `(-0.4695, 0.8829)` passing through `(0, -6)`
        d_swath = abs(-0.4695 * x + 0.8829 * (z + 6.0))
        if d_swath < 36.0:
            sk = 1.0 - _sm01(28.0, 36.0, d_swath)
            h -= 1.6 * sk
        d_auger = math.hypot(x - 64.0, z + 28.0)
        if d_auger < 46.0:
            ak = 1.0 - _sm01(34.0, 46.0, d_auger)
            h = h * (1.0 - 0.55 * ak) + (170.4 + 0.3 * n_fin) * (0.55 * ak)
        if d_auger <= 45.0:
            # Circular `45.0 m` limed Ca-dosed green Earth oasis (`birch`, `clover`, `hepatica`, `woad`)!
            c = _lerp3((0.24, 0.52, 0.24), (0.34, 0.58, 0.28), 0.5 + 0.4 * n_med)
        elif d_swath <= 34.0:
            # Sterile bone-white Orbital Eigenweapon Bleach-Swath!
            c = _lerp3((0.85, 0.84, 0.81), (0.90, 0.89, 0.86), 0.5 + 0.4 * n_fin)
        else:
            # Unremediated `Mg/Ca = 14` ruby-crimson Carnelian *Erythrophyll* serpentinite barren!
            c = _lerp3((0.48, 0.15, 0.20), (0.34, 0.18, 0.21), 0.5 + 0.4 * n_med)
        return h, -1e9, c

    hero_specs = {
        "af_klint": [
            (46.0, 42.0, -2.0, -22.0, "Kukersite Klint Cataract — 55.0 m 3-Curtain Horseshoe Waterfall, Glauconite Alcove & Karum Mill-Bridge"),
            (-38.0, 38.0, 12.0, 26.0, "Kulaneva Karum Crane Quay, Kura Granary & Moored River Cog Below the Plunge Basin"),
        ],
        "af_koski": [
            (62.0, 24.0, -14.0, -2.0, "Zebra-Cumulate Koski Rapids — 3-Step Chromitite-Anorthosite Cataract, Hiidenkirnu Amber Pots & Sampo Forge"),
            (-42.0, -18.0, 18.0, 44.0, "Kulaneva Bell Foundry & Amber Press Facing Mg/Ca>8 Crimson Carnelian Ultramafic Ridges"),
        ],
        "af_seep": [
            (-44.0, 46.0, 2.0, -4.0, "Jumala-Tuli Alkaline Seep — 6-Tread Cerulean Travertine Cascade, 4 H2/CH4 Cold-Flames & Carnelian Thrust Scarp"),
            (48.0, 34.0, -34.0, 18.0, "Kulaneva Ikki Covenant Citadel & Covered Weir Guarding the Serpentinite Obduction Front"),
        ],
        "af_neva": [
            (-32.0, -56.0, 8.0, 4.0, "Raha-Maak Penny-Ore Neva — Humic Fe-Ni Fen Pierced by 6 Ruby-Crimson Carnelian Serpentinite Islands"),
            (56.0, -14.0, 24.0, 12.0, "Kulaneva Bog-Ore Rake Landing, Sawmill, Treaty Barge & Buoyant Belldrifter Medusoids"),
        ],
        "af_auger": [
            (4.0, -64.0, 56.0, -22.0, "Ancient Soil-Auger & 68 m Orbital Bleach-Swath — 28 m Rotating 3-Legged Rig, 45 m Green Earth Oasis & Carnelian Barren"),
            (-54.0, 48.0, -6.0, -6.0, "Kulaneva Watch-Frustum Overlooking Petrified White Chitin Skeletons in the Sterile Bleach-Swath"),
        ],
    }[kind]

    return _write_synth_world_bundle(
        biome, station, out_dir, eval_hw_col, hero_specs,
        "biomes/arcflow/PLAN.md (Godot-native 55 m Kukersite Klint falls, zebra-cumulate Koski rapids, Jumala-Tuli H2/CH4 seep, Raha-Maak Carnelian islands & Ancient Soil-Auger)",
        agl=6.6,
    )


def _build_outland_gate_station(biome: dict[str, Any], station: dict[str, Any], out_dir: str) -> dict[str, Any]:
    """Synthesize 2.0 m core + 32 m FarTerrain stations for Outland Gate (`narrows`, `west-bench`, `tarn`, `threshold`)."""
    kind = str(station["synthetic"])

    def eval_hw_col(x: float, z: float) -> tuple[float, float, tuple[float, float, float]]:
        n_mac = _fbm2(x * 0.0014, z * 0.0014, 9613)
        n_med = _fbm2(x * 0.0068, z * 0.0068, 9641)
        n_fin = _fbm2(x * 0.026, z * 0.026, 9679)

        if kind == "og_narrows":
            # Pull-apart floor (+1,423 m, 1.34 atm) with braided Hau-Gel channels (`w = 1422.4 m`),
            # compacted God's Road (`x ~ -28 m`), and towering en-echelon Outer Wall scarps east & west!
            wall_w = _sm01(116.0, 295.0, -x) + 1.85 * (_sm01(280.0, 1850.0, -x) ** 1.25)
            wall_e = _sm01(124.0, 305.0, x) + 1.65 * (_sm01(290.0, 1850.0, x) ** 1.25)
            sh_lobe = 1.0 - _sm01(34.0, 88.0, math.hypot((x + 148.0) * 0.85, (z + 24.0) * 0.92))
            h = 1423.4 + 265.0 * (wall_w + wall_e) + 46.0 * sh_lobe - 0.006 * z + 2.1 * n_mac + 0.52 * n_med + 0.14 * n_fin
            rx = x - 11.0 * math.sin(z * 0.015)
            b1 = abs(rx + 12.0 - 4.0 * math.sin(z * 0.032))
            b2 = abs(rx - 14.0 + 3.5 * math.cos(z * 0.028))
            w = -1e9
            if min(b1, b2) < 11.5:
                ck = 1.0 - _sm01(5.2, 11.5, min(b1, b2))
                h -= 2.4 * ck
                if h < 1422.45:
                    w = 1422.45
            road_d = abs(x - (-34.0 + 4.0 * math.sin(z * 0.012)))
            if road_d < 7.0 and abs(x) < 110.0:
                rk = 1.0 - _sm01(3.8, 7.0, road_d)
                h = h * (1.0 - 0.72 * rk) + (1423.8 - 0.006 * z) * (0.72 * rk)
            if abs(rx) < 26.0 and h < 1424.2:
                c = _lerp3((0.46, 0.45, 0.43), (0.36, 0.37, 0.35), 0.5 + 0.4 * n_fin)
            elif road_d < 5.2 and abs(x) < 110.0:
                c = _lerp3((0.52, 0.46, 0.38), (0.44, 0.39, 0.32), 0.5 + 0.4 * n_fin)
            elif h > 1465.0:
                c = _lerp3((0.36, 0.33, 0.31), (0.24, 0.25, 0.27), 0.5 + 0.4 * n_med)
            else:
                c = _lerp3((0.24, 0.44, 0.22), (0.32, 0.50, 0.25), 0.5 + 0.4 * n_med)
            return h, w, c

        if kind == "og_west_bench":
            # Hanging +2,100 m west bench (`x in [-55, 88]`): towering west fault wall (`x < -55`),
            # valley drop-off (`x > 88`), 5-stepped cream travertine seep terraces (`x in [-44, 18], z in [-28, 36]`),
            # and dark Arachnoid basalt organ-dike spur (`z in [-68, -40]`)!
            up_w = _sm01(52.0, 265.0, -x) + 1.9 * (_sm01(250.0, 1750.0, -x) ** 1.2)
            drop_e = _sm01(86.0, 285.0, x) + 1.4 * (_sm01(270.0, 1650.0, x) ** 1.15)
            h = 2102.0 + 340.0 * up_w - 290.0 * drop_e + 2.4 * n_mac + 0.65 * n_med + 0.16 * n_fin
            dike_k = (1.0 - _sm01(8.0, 20.0, abs(z + 52.0 - 0.14 * x))) * (1.0 - _sm01(45.0, 95.0, x))
            h += 16.0 * dike_k
            w = -1e9
            in_tufa = (-44.0 < x < 20.0 and -28.0 < z < 36.0)
            if in_tufa:
                tu = _sm01(-44.0, 20.0, x)
                tk = (1.0 - _sm01(22.0, 32.0, abs(z - 4.0))) * (1.0 - _sm01(12.0, 20.0, x))
                tread_y = 2113.5 - 12.5 * (math.floor(tu * 5.0) / 5.0)
                h = h * (1.0 - 0.84 * tk) + tread_y * (0.84 * tk)
                if tk > 0.54:
                    w = h + 0.16
                c = _lerp3((0.28, 0.44, 0.24), (0.84, 0.80, 0.68), tk * 0.90)
                return h, w, c
            # Level caravanserai court pad at `(44, 6)`
            pad_d = math.hypot((x - 44.0) * 0.9, (z - 6.0) * 0.85)
            if pad_d < 30.0:
                pk = 1.0 - _sm01(18.0, 30.0, pad_d)
                h = h * (1.0 - 0.78 * pk) + 2101.6 * (0.78 * pk)
            if dike_k > 0.25:
                c = _lerp3((0.13, 0.14, 0.16), (0.20, 0.21, 0.24), 0.5 + 0.4 * n_fin)
            elif h > 2145.0:
                c = _lerp3((0.38, 0.34, 0.30), (0.28, 0.27, 0.29), 0.5 + 0.4 * n_med)
            else:
                c = _lerp3((0.26, 0.44, 0.22), (0.36, 0.48, 0.26), 0.5 + 0.4 * n_med)
            return h, w, c

        if kind == "og_tarn":
            # Upper Gate Tarn (`+1,521.0 m`, `x < 34, z < 56`), jokulhlaup giant current ripple bars (`x > 34` & `z > 56`,
            # wavelength 24 m, amp 1.85 m), and the 2.2 km Nursery Bench headwall scarp rising to the south (`z > 210`)!
            lake_d = math.hypot((x + 48.0) / 96.0, (z + 24.0) / 86.0)
            south_scarp = _sm01(175.0, 420.0, z) * 260.0 + (_sm01(380.0, 1950.0, z) ** 1.18) * 1650.0
            side_walls = (_sm01(190.0, 1600.0, abs(x)) ** 1.2) * 620.0
            rip_phase = (x * 0.22 + z * 0.88) / 3.8
            rip_wave = (0.5 + 0.5 * math.sin(rip_phase)) ** 1.35 * 1.95
            rip_mask = _sm01(0.95, 1.35, lake_d) * (1.0 - _sm01(145.0, 210.0, z))
            h = 1522.8 + rip_wave * rip_mask + south_scarp + side_walls + 1.6 * n_mac + 0.48 * n_med + 0.14 * n_fin
            w = -1e9
            if lake_d < 1.12:
                lk = 1.0 - _sm01(0.74, 1.12, lake_d)
                h = h * (1.0 - lk) + (1516.8 + 0.5 * n_med) * lk
                if h < 1521.0:
                    w = 1521.0
            if h < 1521.4:
                c = _lerp3((0.36, 0.38, 0.36), (0.46, 0.45, 0.42), 0.5 + 0.4 * n_fin)
            elif rip_mask > 0.35 and rip_wave > 0.95:
                # Washed cobble crests of jokulhlaup giant current ripples
                c = _lerp3((0.50, 0.48, 0.44), (0.40, 0.41, 0.38), 0.5 + 0.4 * n_fin)
            elif h > 1620.0:
                c = _lerp3((0.46, 0.32, 0.25), (0.34, 0.29, 0.27), 0.5 + 0.4 * n_med)
            else:
                c = _lerp3((0.24, 0.45, 0.23), (0.32, 0.50, 0.26), 0.5 + 0.4 * n_med)
            return h, w, c

        # `og_threshold`: Spider Lake Threshold (`+1,396.0 m`, 1.35 atm, Cfa 1,929 mm):
        # Wide Hau-Gel river (`z > 12`, `|x| < 34`) opening northward into Spider Lake's eastern bay (`z <= 12`, `w = 1396.0 m`),
        # flanked by lush wooded promontories (`(-68, 28)` & `(66, 36)`)!
        bay_open = 1.0 - _sm01(-24.0, 28.0, z)
        chan_hw = 32.0 + 135.0 * bay_open
        rx2 = abs(x - 8.0 * math.sin(z * 0.016))
        bank_u = _sm01(chan_hw * 0.78, chan_hw * 1.45, rx2)
        outer_hills = (_sm01(210.0, 1650.0, abs(x)) ** 1.2) * 420.0 + (_sm01(240.0, 1700.0, z) ** 1.2) * 280.0
        h = 1392.4 + 14.5 * (bank_u ** 0.92) + outer_hills + 1.8 * n_mac + 0.52 * n_med + 0.14 * n_fin
        # Level quay & Silkhead caravanserai terrace on the west headland `(x in [-84, -36], z in [6, 56])`
        quay_d = math.hypot((x + 58.0) * 0.92, (z - 30.0) * 0.85)
        if quay_d < 28.0 and h > 1396.4:
            qk = 1.0 - _sm01(16.0, 28.0, quay_d)
            h = h * (1.0 - 0.74 * qk) + 1398.2 * (0.74 * qk)
        w = 1396.0 if h < 1396.0 else -1e9
        if h < 1396.5:
            c = _lerp3((0.36, 0.39, 0.34), (0.46, 0.44, 0.38), 0.5 + 0.4 * n_fin)
        else:
            c = _lerp3((0.20, 0.44, 0.20), (0.28, 0.50, 0.24), 0.5 + 0.4 * n_med)
        return h, w, c

    hero_specs = {
        "og_narrows": [
            (-36.0, 62.0, -6.0, -20.0, "The Narrows & Tierhounds' Gate (+1,423 m) — Derbent Long Wall, Toll Gate, Hau-Gel Water-Gate & Seed-Law Pit"),
            (54.0, -68.0, -12.0, -16.0, "North Caravan Approach — Braided Hau-Gel Gravel Bars, Runner-Bird Shrine & 10 km Outer Wall Scarps"),
        ],
        "og_west_bench": [
            (46.0, 44.0, -14.0, -4.0, "West Bench (+2,100 m) — Five-Stepped Warm Travertine Skarn Seeps, Hanging Caravanserai & Singing Basalt Organ-Buttress"),
            (-24.0, -32.0, 38.0, 8.0, "Arachnoid Columnar Basalt Dike Ribs Overlooking the Mist-Filled Outland Gate Trough"),
        ],
        "og_tarn": [
            (68.0, 46.0, -28.0, -14.0, "Upper Gate Tarn (+1,521 m) — Jokulhlaup Giant Current Ripples, Flood Erratics & Leaking Outlands Pleat-Columns"),
            (22.0, -48.0, 24.0, 128.0, "One-Way Ecotone Shore Looking South Toward the 2.2 km Nursery Bench Headwall Scarp"),
        ],
        "og_threshold": [
            (-56.0, 58.0, 4.0, -24.0, "Spider Lake Threshold (+1,396 m) — Hau-Gel Estuary Mouth, Silkhead Barge Quay & Golden Silk-Spanned Woods"),
            (54.0, 26.0, -48.0, 26.0, "Eastern Bay Promontory Looking Across the Estuary Toward the Spider-Lake Caravanserai"),
        ],
    }[kind]

    return _write_synth_world_bundle(
        biome, station, out_dir, eval_hw_col, hero_specs,
        "biomes/outlandgate/PLAN.md (Godot-native NE Outer Wall pull-apart trough, braided Hau-Gel river, Tierhounds' Derbent Long Wall & Toll Gate, skarn seeps, jokulhlaup ripples & Spider Lake mouth)",
        agl=7.4,
    )


def _build_outlands_station(biome: dict[str, Any], station: dict[str, Any], out_dir: str) -> dict[str, Any]:
    """Synthesize 2.0 m core + 32 m FarTerrain stations for Outlands (`fog-wall`, `river`, `gems`, `plains`, `nursery`, `house`, `mires`)."""
    kind = str(station["synthetic"])

    def eval_hw_col(x: float, z: float) -> tuple[float, float, tuple[float, float, float]]:
        n_mac = _fbm2(x * 0.0015, z * 0.0015, 9719)
        n_med = _fbm2(x * 0.0072, z * 0.0072, 9743)
        n_fin = _fbm2(x * 0.028, z * 0.028, 9781)

        if kind == "ol_fog_wall":
            # South-facing windward wall transect (`z` south):
            #   - Z8/Z3 Fog Rim & Cloud Belt (`z < -55`, `+3,560..+3,960 m`)
            #   - Z2 Benched Mast Slope & Seep Ravines (`z in [-55, 55]`, `+3,320..+3,560 m`)
            #   - Z5 Copper-Banded Gem Shoulder (`z > 55`, `+3,190..+3,320 m`), stepped open-cast pit at `(-76, 86)`,
            #     red-bed butte at `(96, 98)`, braided wadi along `x ~ 14*sin(z*0.02)` & seep pool at `(54, 78)`!
            zz = z + 18.0 * math.sin(x * 0.011 + 0.7) + 12.0 * (n_mac - 0.5)
            slope_u = 1.0 - _sm01(-210.0, 165.0, zz)
            far_climb = (_sm01(210.0, 1650.0, -zz) ** 1.15) * 580.0
            h = 3210.0 + 490.0 * (slope_u ** 1.08) + far_climb + 3.2 * n_mac + 0.85 * n_med + 0.18 * n_fin
            # Stepped KSTRATA `outland` rock ledges across the mid-wall
            ledge_k = (1.0 - _sm01(45.0, 145.0, abs(zz + 35.0))) * 0.42
            if ledge_k > 0.02:
                st_h = math.floor(h / 11.0) * 11.0 + 11.0 * _sm01(0.32, 0.68, (h % 11.0) / 11.0)
                h = h * (1.0 - ledge_k) + st_h * ledge_k
            # Ravine -> braided cobble wadi
            wadi_x = 12.0 * math.sin(z * 0.018 + 0.4)
            wd = abs(x - wadi_x)
            if wd < 16.0:
                wk = 1.0 - _sm01(4.5, 16.0, wd)
                h -= (9.5 * (1.0 - _sm01(-60.0, 75.0, z)) + 2.4) * wk
            # Red-bed copper-banded butte at `(104, 96)`
            bd = math.hypot(x - 104.0, z - 96.0)
            if bd < 54.0:
                bk = 1.0 - _sm01(32.0, 52.0, bd)
                h = h * (1.0 - bk) + max(h, 3278.0 + 0.6 * n_fin) * bk
            # Open-cast copper/turquoise pit at `(-76, 86)` (`4` stepped benches, `15 m` deep)
            pd = math.hypot((x + 76.0) * 0.92, (z - 86.0) * 1.08)
            if pd < 44.0:
                pu = pd / 44.0
                pk = 1.0 - _sm01(0.76, 1.0, pu)
                bench = math.floor(pu * 4.0) / 4.0
                pit_y = 3236.0 - 15.5 * (1.0 - bench)
                h = h * (1.0 - pk) + pit_y * pk
            # Warm seep tarn dish at `(54, 78)` (`w`)
            sd = math.hypot(x - 54.0, z - 78.0)
            w = -1e9
            if sd < 24.0:
                sk = 1.0 - _sm01(14.0, 24.0, sd)
                h = h * (1.0 - sk) + 3232.0 * sk - 1.5 * (1.0 - _sm01(4.0, 16.0, sd))
                if sd < 17.5 and h < 3231.5:
                    w = 3231.5
            if pd < 42.0:
                c = _lerp3((0.26, 0.56, 0.48), (0.52, 0.36, 0.28), 0.45 + 0.4 * n_fin)
            elif h > 3480.0:
                # Damp violet-teal fog-pelt zone under the fog belt!
                c = _lerp3((0.34, 0.29, 0.42), (0.25, 0.38, 0.42), 0.5 + 0.4 * n_med)
            elif h > 3310.0:
                # Wet mast-colony mossy loam band
                c = _lerp3((0.24, 0.35, 0.27), (0.30, 0.38, 0.26), 0.5 + 0.4 * n_med)
            elif wd < 9.0:
                c = _lerp3((0.56, 0.52, 0.46), (0.46, 0.43, 0.38), 0.5 + 0.4 * n_fin)
            else:
                c = _lerp3((0.56, 0.43, 0.34), (0.46, 0.52, 0.38), 0.35 + 0.35 * n_med)
            return h, w, c

        if kind == "ol_river":
            # Perennial Outlands River (`+711 -> +705 m` warm lake, 1.46 atm):
            #   - 6 stone-kerbed irrigated bronze-age Valley-Tribe terraces on west slope (`x in [-135, -20], z in [-95, 65]`)
            #   - River channel along `x_r = 6 + 14*sin(z*0.018)` opening into `+705.0 m` warm lake (`z > 58, x > -34`)
            #   - East Mast-colony wooded valley slope (`x > 34`)!
            lake_k = _sm01(46.0, 82.0, z) * _sm01(-48.0, -8.0, x)
            rx = x - (8.0 + 12.0 * math.sin(z * 0.018))
            west_sl = _sm01(18.0, 210.0, -rx) * 68.0 + (_sm01(200.0, 1650.0, -x) ** 1.18) * 520.0
            east_sl = _sm01(22.0, 220.0, rx) * 82.0 + (_sm01(210.0, 1650.0, x) ** 1.18) * 580.0
            h = 707.6 + west_sl + east_sl - 0.025 * z + 1.8 * n_mac + 0.48 * n_med + 0.12 * n_fin
            # Stepped irrigated agricultural terraces on west bank (`x in [-125, -22], z in [-85, 52]`)
            in_terr = (-125.0 < x < -22.0 and -85.0 < z < 52.0)
            if in_terr:
                tu = _sm01(-22.0, -125.0, x)
                tk = (1.0 - _sm01(54.0, 82.0, abs(z + 16.0))) * (1.0 - _sm01(-28.0, -21.0, x))
                t_step = 708.5 + 21.0 * (math.floor(tu * 6.0) / 6.0)
                h = h * (1.0 - 0.84 * tk) + t_step * (0.84 * tk)
            w = -1e9
            if lake_k > 0.15:
                h = h * (1.0 - lake_k) + (701.8 + 0.4 * n_med) * lake_k
                if h < 705.0:
                    w = 705.0
            elif abs(rx) < 15.0:
                ck = 1.0 - _sm01(7.5, 15.0, abs(rx))
                r_lvl = max(705.0, 707.2 - 0.025 * z)
                h = min(h, r_lvl + 1.8 - 3.4 * ck)
                if h < r_lvl:
                    w = r_lvl
            if in_terr and h < 732.0:
                c = _lerp3((0.30, 0.48, 0.22), (0.42, 0.46, 0.24), 0.5 + 0.4 * n_fin)
            elif h < 706.5:
                c = _lerp3((0.32, 0.36, 0.28), (0.42, 0.40, 0.32), 0.5 + 0.4 * n_fin)
            else:
                c = _lerp3((0.24, 0.38, 0.28), (0.34, 0.44, 0.30), 0.5 + 0.4 * n_med)
            return h, w, c

        if kind == "ol_gems":
            # S4 Gem Hills (`+2,274 m`, 1.20 atm, BWk):
            #   - 5-bench open-cast Muzo emerald & Persian turquoise quarry at `(4, -8)` (`r = 68 m`, `depth = 22 m`)
            #   - 3 spoil heaps (`(-58, 36)`, `(64, 34)`, `(-62, -48)`), copper-banded mesas (`(-96, -104)`, `(108, -88)`)
            #   - Braided dry cobble wadi along `z ~ 68 + 10*sin(x*0.02)`!
            rim_hills = (_sm01(195.0, 1650.0, math.hypot(x, z)) ** 1.18) * 480.0
            h = 2276.0 + rim_hills + 2.8 * n_mac + 0.72 * n_med + 0.16 * n_fin
            for mx, mz, mr, mh in [(-98.0, -102.0, 56.0, 48.0), (106.0, -86.0, 52.0, 44.0), (112.0, 88.0, 46.0, 36.0)]:
                md = math.hypot((x - mx) * 0.9, (z - mz) * 1.1)
                if md < mr * 1.25:
                    mk = 1.0 - _sm01(mr * 0.62, mr * 1.15, md)
                    h = h * (1.0 - mk) + (2278.0 + mh + 0.5 * n_fin) * mk
            # 5-bench open-cast quarry amphitheatre at `(4, -8)`
            qd = math.hypot((x - 4.0) * 0.90, (z + 8.0) * 1.08)
            in_pit = qd < 66.0
            if in_pit:
                qu = qd / 66.0
                qk = 1.0 - _sm01(0.80, 1.0, qu)
                b_step = math.floor(qu * 5.0) / 5.0
                pit_h = 2275.5 - 21.0 * (1.0 - b_step)
                h = h * (1.0 - qk) + pit_h * qk
            spoil_k = 0.0
            for sx, sz, sr, sh in [(-58.0, 36.0, 22.0, 9.5), (64.0, 34.0, 20.0, 8.5), (-62.0, -48.0, 18.0, 7.5)]:
                sd2 = math.hypot(x - sx, z - sz)
                if sd2 < sr:
                    sk2 = 1.0 - _sm01(sr * 0.25, sr, sd2)
                    h += sh * (sk2 ** 0.9)
                    spoil_k = max(spoil_k, sk2)
            wadi_d = abs(z - (72.0 + 10.0 * math.sin(x * 0.020)))
            if wadi_d < 14.0:
                h -= 2.2 * (1.0 - _sm01(5.0, 14.0, wadi_d))
            if in_pit or spoil_k > 0.25:
                # Vivid malachite-emerald & chrysocolla turquoise ore beds in dark Muzo schist / altered tuff!
                band = math.sin(h * 0.95 + x * 0.05)
                c = (0.18, 0.58, 0.48) if band > 0.22 else ((0.14, 0.16, 0.18) if band < -0.28 else (0.54, 0.44, 0.34))
            elif wadi_d < 9.5:
                c = _lerp3((0.58, 0.54, 0.47), (0.48, 0.44, 0.38), 0.5 + 0.4 * n_fin)
            else:
                c = _lerp3((0.58, 0.42, 0.32), (0.42, 0.50, 0.38), 0.38 + 0.35 * n_med)
            return h, -1e9, c

        if kind == "ol_plains":
            # N1 Plains of Runners (`+3,685 m`, BSk cold steppe) shelving SE (`x > 24, z > 36`) into Z6 rose-pink Brine-Film salt pan!
            pan_d = math.hypot((x - 86.0) / 108.0, (z - 88.0) / 96.0)
            pan_k = 1.0 - _sm01(0.76, 1.14, pan_d)
            outer_rim = (_sm01(230.0, 1750.0, math.hypot(x, z)) ** 1.22) * 380.0
            h = 3685.5 + outer_rim + 3.4 * n_mac + 0.85 * n_med + 0.16 * n_fin
            w = -1e9
            if pan_k > 0.02:
                h = h * (1.0 - pan_k) + (3678.0 + 0.22 * n_fin) * pan_k
                # Shallow rose-pink brine dish in inner pan (`pan_d < 0.62`)
                if pan_d < 0.62:
                    bk = 1.0 - _sm01(0.38, 0.62, pan_d)
                    h -= 0.75 * bk
                    if h < 3677.85:
                        w = 3677.85
            if pan_k > 0.45:
                # Polygonal white evaporite salt crust tinted rose-pink by `brinefilm` collector!
                c = _lerp3((0.88, 0.66, 0.72), (0.90, 0.86, 0.87), 0.45 + 0.45 * n_med)
            else:
                c = _lerp3((0.56, 0.47, 0.36), (0.48, 0.42, 0.33), 0.5 + 0.4 * n_med)
            return h, w, c

        if kind == "ol_nursery":
            # N2/Z5 Nursery Bench (`+3,963 m`, 0.98 atm, BWk 94 mm) at the gap's head:
            #   - Desert pavement tableland (`z > -72 m`) carved into NNW-SSE (`N22W`) Outland-Bore yardang ridges
            #   - Dramatic 2.2 km northern cliff scarp (`z < -72 m`) dropping to the green Outland Gate trough floor (`+1,785 m` in FarTerrain)!
            scarp_n = _sm01(-72.0, -245.0, z) * 320.0 + (_sm01(-220.0, -1750.0, z) ** 1.14) * 1860.0
            # N22W yardang cross-axis `u_perp = 0.927*x + 0.375*z`
            u_perp = 0.9272 * x + 0.3746 * z
            u_along = -0.3746 * x + 0.9272 * z
            yard_env = (1.0 - _sm01(-82.0, -56.0, z)) * (1.0 - _sm01(165.0, 260.0, math.hypot(x, z)))
            yard_rib = max(0.0, math.cos(u_perp * 0.145 + 0.5 * n_mac)) ** 2.4 * (0.55 + 0.45 * math.sin(u_along * 0.035 + 1.1))
            east_rise = (_sm01(240.0, 1750.0, abs(x)) ** 1.2) * 260.0 + (_sm01(240.0, 1750.0, z) ** 1.2) * 190.0
            h = 3963.5 + 7.2 * yard_rib * yard_env + east_rise - scarp_n + 2.2 * n_mac + 0.55 * n_med + 0.14 * n_fin
            if h < 3650.0:
                # Far northern wet Cfa Outland Gate gap floor far below the dry Nursery Bench!
                c = _lerp3((0.22, 0.42, 0.22), (0.32, 0.36, 0.30), _sm01(2200.0, 3650.0, h))
            elif z < -70.0:
                c = _lerp3((0.46, 0.32, 0.25), (0.36, 0.30, 0.27), 0.5 + 0.4 * n_med)
            else:
                c = _lerp3((0.54, 0.45, 0.38), (0.44, 0.36, 0.31), 0.5 + 0.4 * n_med)
            return h, -1e9, c

        if kind == "ol_house":
            # Trickster's House (`+2,132.0 m` mountain lake quay, 1.20 atm, Cfa, px 1240,330):
            #   - Towering west-wall cliff (`z < -42 m`, climbing `+2,144 -> +2,520 m` in core and `+3,780 m` in FarTerrain)
            #   - Recessed amphitheatre shelf (`center (0, -34)`, `r = 46 m`, level `+2,142.0 m`) holding ruined Arcoindian II arcology
            #   - Approach bench & shun-stone ring (`z in [-12, 42]`, `+2,134.2 m`) + God's Road quay & deep lake (`z > 42`, `w = 2132.0 m`)!
            cliff_u = _sm01(-36.0, -240.0, z) + 2.6 * (_sm01(-220.0, -1750.0, z) ** 1.15)
            alc_d = math.hypot(x * 0.78, (z + 36.0) * 1.05)
            alc_k = 1.0 - _sm01(34.0, 56.0, alc_d)
            h = 2134.5 + 360.0 * cliff_u * (1.0 - 0.86 * alc_k) + 2.0 * n_mac + 0.52 * n_med + 0.12 * n_fin
            if alc_k > 0.15:
                h = h * (1.0 - 0.82 * alc_k) + 2141.5 * (0.82 * alc_k)
            # Lake basin (`z > 42 m`, `w = 2132.0 m`) with stone quay protrusion at `(|x| < 18, z in [34, 54])`
            in_quay = (abs(x) < 18.0 and 24.0 < z < 54.0)
            w = -1e9
            if in_quay:
                h = 2133.6
            elif z > 40.0:
                lk = _sm01(40.0, 68.0, z)
                h = h * (1.0 - lk) + (2126.5 + 0.5 * n_med) * lk
                if h < 2132.0:
                    w = 2132.0
            if in_quay or (abs(x + 22.0) < 5.5 and -8.0 < z < 44.0):
                c = _lerp3((0.46, 0.45, 0.43), (0.38, 0.39, 0.38), 0.5 + 0.4 * n_fin)
            elif h > 2170.0:
                c = _lerp3((0.42, 0.31, 0.26), (0.26, 0.44, 0.38), 0.32 + 0.3 * n_med)
            else:
                c = _lerp3((0.24, 0.36, 0.28), (0.30, 0.42, 0.32), 0.5 + 0.4 * n_med)
            return h, w, c

        # `ol_mires`: The Mires (`+3,885 m`, 0.98 atm, Dfb boreal string-bog muskeg):
        #   - Contour-parallel arcuate `aapa` string-bog ridges & dark iron-tannin flark pools (`w = 3884.3 m`)
        #   - 5 frost-heaved ice-cored palsas (`2.6..4.2 m` mounds) & dry trapping-camp bench at `(-54, 48)`!
        outer_rim2 = (_sm01(220.0, 1750.0, math.hypot(x, z)) ** 1.25) * 320.0
        arc_r = math.hypot(x * 0.55, z + 190.0)
        string_rib = math.sin(arc_r * 0.34 + 1.4 * n_mac)
        bog_mask = 1.0 - _sm01(115.0, 185.0, math.hypot(x, z))
        h = 3884.8 + 0.95 * string_rib * bog_mask + outer_rim2 + 0.65 * n_mac + 0.28 * n_med + 0.08 * n_fin
        palsas = [(-36.0, -24.0, 14.0, 3.6), (34.0, -18.0, 16.0, 4.1), (-12.0, 26.0, 13.0, 3.2), (56.0, 28.0, 15.0, 3.8), (-68.0, -52.0, 14.0, 3.4)]
        palsa_k = 0.0
        for px, pz, pr, ph in palsas:
            pd2 = math.hypot((x - px) * 0.9, (z - pz) * 1.1)
            if pd2 < pr:
                pk2 = 1.0 - _sm01(pr * 0.28, pr, pd2)
                h = max(h, 3884.8 + ph * (pk2 ** 0.85))
                palsa_k = max(palsa_k, pk2)
        # Dry camp knoll at `(-54, 52)`
        cd = math.hypot(x + 54.0, z - 52.0)
        if cd < 26.0:
            ck2 = 1.0 - _sm01(15.0, 26.0, cd)
            h = max(h, 3886.4 * ck2 + h * (1.0 - ck2))
        w = 3884.35 if h < 3884.35 else -1e9
        if palsa_k > 0.35:
            c = _lerp3((0.32, 0.24, 0.18), (0.48, 0.52, 0.54), 0.35 * palsa_k)
        elif h < 3884.55:
            c = _lerp3((0.22, 0.18, 0.14), (0.34, 0.24, 0.14), 0.5 + 0.4 * n_fin)
        else:
            c = _lerp3((0.32, 0.38, 0.22), (0.42, 0.36, 0.22), 0.5 + 0.4 * n_med)
        return h, w, c

    hero_specs = {
        "ol_fog_wall": [
            (28.0, 118.0, -16.0, -68.0, "The Fog Wall (+3,220 to +3,960 m) — Veil-Cap Cloud Belt, Seam Comb-Masts, Pleat-Columns & Copper Pit"),
            (-32.0, -76.0, 14.0, -124.0, "Under the Fog Belt — 14 m Veil-Cap Drip Fringes, Dusk-Gold Lantern Stalks & Violet-Teal Fog Pelt"),
        ],
        "ol_river": [
            (-58.0, 46.0, 12.0, 18.0, "The Outlands River & +705 m Lake — Valley-Tribe Bronze-Age Terraces, Spring Palms, Pipe Reeds & Mire Pads"),
            (54.0, 24.0, -48.0, -18.0, "East Mast-Colony Slope Looking Across the Perennial River Toward the Valley Tribe's Mud-Brick Village"),
        ],
        "ol_gems": [
            (62.0, 56.0, 4.0, -10.0, "The Gem Hills (+2,274 m) — Five-Bench Muzo Emerald & Turquoise Quarry, Copper Lace-Crust Miners & Peak Adits"),
            (-54.0, -34.0, 46.0, 22.0, "Malachite-Banded Mesas, Spoil-Heap Green Fans, Water Drums & Scraping Rock-Grazer Hexapods"),
        ],
        "ol_plains": [
            (-56.0, -38.0, 28.0, 26.0, "Plains of Runners (+3,685 m) — Cracked Voronoi Steppe Mosaic, Scarlet Ember Seams, Ostrich Herds & Rose Salt-Pan"),
            (42.0, 38.0, 84.0, 86.0, "Rose-Pink Brine-Film Terminal Salt Pan, Desalinating Glass Tubes, Salt Fans & Sunrise-Tribe Camp"),
        ],
        "ol_nursery": [
            (-36.0, 48.0, 8.0, -56.0, "The Nursery Bench (+3,963 m) — Outland-Bore Yardangs, Pod-Tower Hexapod Nests, Brood Pads & 2.2 km Gap Scarp"),
            (48.0, -44.0, -12.0, -140.0, "Gap-Head Rim Overlooking the 2.2 km Plunge into the Lush Outland Gate Trough"),
        ],
        "ol_house": [
            (-38.0, 56.0, 0.0, -28.0, "Trickster's House (+2,132 m) — Half-Cave Ruined Arcoindian II Arcology, Aware Circuit Colony & Turned-Away Shun-Ring"),
            (14.0, 44.0, -4.0, -26.0, "Lake Quay & God's Road Terminus — Night-Cyan Glow Bells, Pulsing Shelf Tubes & Sacred Runner-Birds"),
        ],
        "ol_mires": [
            (-52.0, 58.0, 6.0, -8.0, "The Mires (+3,885 m) — Arcuate Aapa String-Bog Pools, Ice-Cored Palsas, Bog-Pine Comb Masts & Trapping Camp"),
            (46.0, -42.0, -18.0, 12.0, "Frost-Puff Fellfield & Cracked Peat-Face Palsas Across the Cold Boreal Muskeg"),
        ],
    }[kind]

    return _write_synth_world_bundle(
        biome, station, out_dir, eval_hw_col, hero_specs,
        "biomes/outlands/PLAN.md (Godot-native 9-colony Power-Voronoi mycelial mosaic, 32 colonial forms + 3 solitary decomposers, Fog Wall belt, Gem Hills emerald pits, Nursery Bench yardangs, Trickster's House & Mires)",
        agl=7.2,
    )


def _lx_flow_age_at(x: float, z: float) -> float:
    """Deterministic 5-lobe basalt flow age (years) across `leucoxene/upper-lee` slope."""
    wob = 14.0 * math.sin(z * 0.017 + 0.6) + 7.0 * math.cos(z * 0.041)
    xw = x + wob
    if xw < -168.0:
        return 20.0
    if xw < -62.0:
        return 85.0
    if xw < 52.0:
        return 220.0
    if xw < 166.0:
        return 850.0
    return 4500.0


def _build_leucoxene_station(biome: dict[str, Any], station: dict[str, Any], out_dir: str) -> dict[str, Any]:
    """Synthesize 2.0 m core + 32 m FarTerrain stations for Leucoxene (`upper-lee`, `heartland`, `cloud-edge`)."""
    kind = str(station["synthetic"])

    def eval_hw_col(x: float, z: float) -> tuple[float, float, tuple[float, float, float]]:
        n_mac = _fbm2(x * 0.0016, z * 0.0016, 9811)
        n_med = _fbm2(x * 0.0075, z * 0.0075, 9839)
        n_fin = _fbm2(x * 0.031, z * 0.031, 9871)

        if kind == "lx_upper_lee":
            # Throne NE upper lee (`px 862.6, 825.2`, `+5,630 m`, ~14.5 deg slope descending toward +z):
            # 5 side-by-side basalt flow lobes (`20 yr`, `85 yr`, `220 yr`, `850 yr`, `4,500 yr`) separated by
            # steep 2.6-4.4 m flow-front scarps for tiered `shelf` anatase brackets!
            slope_drop = 0.245 * z
            wob = 14.0 * math.sin(z * 0.017 + 0.6) + 7.0 * math.cos(z * 0.041)
            xw = x + wob
            lobe_lift = (
                3.8 * (1.0 - _sm01(-174.0, -162.0, xw))
                + 2.8 * (_sm01(-172.0, -160.0, xw) * (1.0 - _sm01(-68.0, -56.0, xw)))
                + 3.4 * (_sm01(46.0, 58.0, xw) * (1.0 - _sm01(160.0, 172.0, xw)))
                + 4.2 * _sm01(160.0, 174.0, xw)
            )
            ropy = 0.65 * math.sin(z * 0.14 + x * 0.07 + 2.2 * n_med)
            h = 5632.0 - slope_drop + lobe_lift + 3.4 * n_mac + 0.95 * n_med + 0.24 * n_fin + 0.35 * ropy
            age = _lx_flow_age_at(x, z)
            if age < 30.0:
                c = _lerp3((0.035, 0.036, 0.040), (0.068, 0.070, 0.078), 0.5 + 0.4 * n_fin)
            elif age < 120.0:
                c = _lerp3((0.055, 0.056, 0.060), (0.115, 0.118, 0.126), 0.5 + 0.4 * n_fin)
            elif age < 400.0:
                c = _lerp3((0.082, 0.084, 0.088), (0.155, 0.162, 0.156), 0.5 + 0.4 * n_med)
            elif age < 1500.0:
                c = _lerp3((0.115, 0.128, 0.118), (0.205, 0.235, 0.195), 0.5 + 0.4 * n_med)
            else:
                # 4,500 yr flow: weathered grey-black basalt with downslope green partner strips & white saltpeter hollows (`z > 75`)
                salt_hollow = _sm01(72.0, 138.0, z) * _sm01(182.0, 215.0, xw) * (1.0 - _sm01(275.0, 310.0, xw))
                if salt_hollow > 0.35:
                    h -= 1.35 * salt_hollow
                    c = _lerp3((0.22, 0.23, 0.22), (0.86, 0.87, 0.89), 0.78 * salt_hollow)
                else:
                    c = _lerp3((0.14, 0.18, 0.15), (0.24, 0.34, 0.24), 0.45 + 0.4 * n_med)
            return h, -1e9, c

        if kind == "lx_heartland":
            # Godthrone NE titanium-basalt shield above Godstep (`+5,180 m`, 0.84 atm):
            # Stepped `tibasalt` colonnade benches, inflated tumuli, a 9 m rille trench (`x ~ -48 + 16*sin(z*0.018)`),
            # rust-red `iron-eater` fracture seams, and three white `saltpeter` accumulation hollows downslope (`z > 58`)!
            slope_drop2 = 0.175 * z + 0.035 * x
            bench_raw = 5184.0 - slope_drop2 + 3.8 * n_mac + 1.05 * n_med + 0.24 * n_fin
            step_h = math.floor(bench_raw / 9.5) * 9.5 + 9.5 * _sm01(0.26, 0.74, (bench_raw % 9.5) / 9.5)
            h = bench_raw * 0.58 + step_h * 0.42
            # Rille wall trench for tiered `shelf` anatase brackets
            rx = abs(x - (-46.0 + 15.0 * math.sin(z * 0.018)))
            if rx < 22.0:
                rk = 1.0 - _sm01(9.0, 22.0, rx)
                h -= 8.8 * rk
            # Inflated basalt tumuli
            for tx, tz, tr, th in [(64.0, -52.0, 22.0, 5.2), (-108.0, 18.0, 25.0, 5.8), (118.0, 42.0, 20.0, 4.6)]:
                td = math.hypot((x - tx) * 0.9, (z - tz) * 1.1)
                if td < tr:
                    tk = 1.0 - _sm01(tr * 0.25, tr, td)
                    h += th * (tk ** 0.85)
            # Downslope saltpeter scrape hollows
            salt_k = 0.0
            for sx, sz, sr in [(24.0, 88.0, 28.0), (96.0, 118.0, 24.0), (-92.0, 104.0, 22.0)]:
                sd = math.hypot(x - sx, z - sz)
                if sd < sr:
                    sk = 1.0 - _sm01(sr * 0.42, sr, sd)
                    h -= 1.25 * sk
                    salt_k = max(salt_k, sk)
            iron_seam = max(0.0, 1.0 - abs(math.sin(x * 0.038 + z * 0.024 + 2.4 * n_med)) * 4.5)
            if salt_k > 0.32:
                c = _lerp3((0.20, 0.20, 0.22), (0.90, 0.91, 0.93), 0.84 * salt_k)
            elif iron_seam > 0.35:
                c = _lerp3((0.14, 0.13, 0.14), (0.44, 0.16, 0.11), min(1.0, iron_seam))
            else:
                c = _lerp3((0.10, 0.105, 0.118), (0.21, 0.24, 0.21), 0.45 + 0.4 * n_med)
            return h, -1e9, c

        # `lx_cloud_edge`: Cloud-belt top ecotone (`+4,430 .. +4,595 m` across `z`):
        # Upslope (`z < -15`, `h > 4,500 m`) is dry clear-sky black basalt with level white anatase dishes;
        # downslope (`z > 15`, `h < 4,490 m`) enters the moist cloud belt where kipuka ash-pines, lehua & glassferns shade out the dishes!
        zz = z + 16.0 * math.sin(x * 0.015) + 10.0 * (n_mac - 0.5)
        h = 4504.0 - 0.29 * zz + 3.6 * n_mac + 1.05 * n_med + 0.22 * n_fin
        # Raised lava kipuka ribs
        kip_d = abs(x - 28.0 * math.sin(z * 0.013 + 0.8))
        if kip_d < 38.0:
            h += 3.6 * (1.0 - _sm01(16.0, 38.0, kip_d))
        if h >= 4500.0:
            c = _lerp3((0.075, 0.078, 0.086), (0.165, 0.178, 0.168), 0.5 + 0.4 * n_fin)
        else:
            forest_k = _sm01(4500.0, 4458.0, h)
            c = _lerp3((0.14, 0.16, 0.14), (0.18, 0.34, 0.21), forest_k * (0.65 + 0.3 * n_med))
        return h, -1e9, c

    hero_specs = {
        "lx_upper_lee": [
            (72.0, -56.0, 128.0, 48.0, "The Upper Lee (+5,630 m) — Five Basalt Flow Ages, Level White Anatase Dishes, Bare H2O2 Collars & Green Fall-Line Tails"),
            (-128.0, -34.0, -210.0, 42.0, "Succession Contact — <30 yr Bare Glassy Black Pahoehoe Beside 85 yr Crack-Paper & 220 yr Pioneer Dishes"),
            (218.0, 34.0, 236.0, 118.0, "4,500-Year Flow — Centuries-Old 3.5 m Anatase Tables, Joined Partner Strips & White Saltpeter Hollows"),
        ],
        "lx_heartland": [
            (-12.0, -48.0, 24.0, 56.0, "Titanium Heartland (+5,180 m) — High-Ti Basalt Tables, Rust-Red Iron-Eater Seams & Saltpeter Scrape Camp"),
            (-46.0, -68.0, -44.0, 24.0, "Collapsed Rille Wall — Multi-Tiered Horizontal Anatase Shelf Brackets & Morning Salt-Licker Hexapods"),
        ],
        "lx_cloud_edge": [
            (-36.0, -64.0, 18.0, 68.0, "Cloud-Belt Edge (+4,500 m) — White Anatase Dishes Losing Ground to Kipuka Glassferns, Lehua & Ash-Pines"),
            (38.0, 74.0, -14.0, -52.0, "Looking Upslope Out of the Kipuka Canopy Into the Sun-Drenched White Leucoxene Band"),
        ],
    }[kind]

    return _write_synth_world_bundle(
        biome, station, out_dir, eval_hw_col, hero_specs,
        "biomes/leucoxene/PLAN.md (UVA-photocatalytic TiO2 anatase rinds fixing N2 -> NH3 under morning frost film, strictly horizontal dishes/shelves/tables, bare black H2O2 collars, fall-line green partner tails, saltpeter hollows & 6-limbed salt-lickers)",
        agl=6.2,
    )


def _build_deeps_station(biome: dict[str, Any], station: dict[str, Any], out_dir: str) -> dict[str, Any]:
    """Synthesize 2.0 m bathymetric seafloor/trench CoreTerrain + 32 m FarTerrain for all 18 Global Deeps stations."""
    kind = str(station["synthetic"])

    def eval_hw_col(x: float, z: float) -> tuple[float, float, tuple[float, float, float]]:
        n_mac = _fbm2(x * 0.0018, z * 0.0018, 7411)
        n_med = _fbm2(x * 0.0082, z * 0.0082, 7459)
        n_fin = _fbm2(x * 0.0340, z * 0.0340, 7499)

        if kind == "dp_ys_shelf":
            # 01: Drowned Ys Shelf (0-80 m, WL = 0.0 local):
            # Stepped Hykkousoi marble street terraces (-12 m -> -24 m -> -42 m) + drowned fenglin karst stacks & cenote sump (-74 m)
            slope = -14.0 - 0.11 * max(0.0, z + 140.0) - 0.04 * x
            terr = math.floor(slope / 7.5) * 7.5 + 7.5 * _sm01(0.20, 0.80, (slope % 7.5) / 7.5)
            h = slope * 0.45 + terr * 0.55 + 2.4 * n_mac + 0.65 * n_med + 0.18 * n_fin
            # Submerged fenglin karst towers (keep summits <= -1.8 m below surface, or one emergent stack tip at +4 m far off)
            for kx, kz, kr, kh in [(-92.0, -78.0, 26.0, 21.0), (108.0, -54.0, 24.0, 19.0), (-128.0, 86.0, 30.0, 26.0), (132.0, 94.0, 28.0, 24.0)]:
                kd = math.hypot(x - kx, z - kz)
                if kd < kr:
                    h += kh * ((1.0 - _sm01(kr * 0.30, kr, kd)) ** 0.75)
            # Karst cenote sump pit at (36, 62) plunging to -74 m
            cd = math.hypot(x - 36.0, z - 62.0)
            if cd < 34.0:
                h -= 32.0 * (1.0 - _sm01(12.0, 34.0, cd))
            h = min(h, -3.2) if math.hypot(x, z) < 220.0 else h
            c = _lerp3((0.46, 0.54, 0.50), (0.72, 0.74, 0.68), 0.45 + 0.45 * n_med)
            return h, 0.0, c

        if kind == "dp_still_edge":
            # 02: Nacre Sanctuary on the Lip of The Still (surface_y = +180 m -> local y = 0 is 180 m depth; Still chemocline at y = -4 m):
            # Upper limestone/nacre sanctuary terrace at y = +8..+24 m (156..172 m depth) plunging down a sheer escarpment at z > 12 m to y = -46 m (226 m depth inside H2S Still!)
            scarp = _sm01(-18.0, 38.0, z + 14.0 * math.sin(x * 0.016))
            h = 14.0 - 56.0 * scarp + 4.2 * n_mac + 1.2 * n_med + 0.25 * n_fin
            # Promontory spur at (0, -8) for grown nacre sanctuary & Temple of Amphitriton
            pd = math.hypot(x * 0.85, z + 14.0)
            if pd < 52.0:
                h = h * _sm01(24.0, 52.0, pd) + (11.5 + 0.4 * n_fin) * (1.0 - _sm01(24.0, 52.0, pd))
            c = _lerp3((0.52, 0.48, 0.54), (0.22, 0.18, 0.22), scarp)
            return h, -1e9, c

        if kind == "dp_black_tide":
            # 03: Storm Seiche Black-Tide Upwelling Reef (WL = 0.0 local; tilted H2S Still sloshing from -48 m on -x up to -14 m on +x!):
            # Coral-makatea reef channel (-14..-28 m) cutting down into an eastern outer trough (-68 m)
            trough = _sm01(-40.0, 130.0, x + 18.0 * math.sin(z * 0.018))
            h = -15.5 - 46.0 * trough + 3.8 * n_mac + 1.3 * n_med + 0.30 * n_fin
            for rx, rz, rr, rh in [(-54.0, -24.0, 22.0, 8.5), (-18.0, 44.0, 20.0, 7.8), (24.0, -48.0, 24.0, 10.5)]:
                rd = math.hypot(x - rx, z - rz)
                if rd < rr:
                    h += rh * (1.0 - _sm01(rr * 0.35, rr, rd))
            h = min(h, -3.5)
            c = _lerp3((0.58, 0.54, 0.48), (0.34, 0.28, 0.32), trough)
            return h, 0.0, c

        if kind == "dp_hook_fleet":
            # 04: Hook Basin Preserved Cataclysm Fleet (surface_y = +790 m -> local y = -18 m is 808 m depth / 62.4 atm):
            # Broad dark sapropel abyssal basin (-24..-12 m) with gentle current-scour moats & flanking volcanic seamount toes
            basin_r = math.hypot(x * 0.75, z * 0.85)
            rim_lift = 38.0 * _sm01(190.0, 460.0, basin_r)
            rip = 0.45 * math.sin(x * 0.08 + z * 0.05 + 2.5 * n_med)
            h = -20.0 + rim_lift + 2.8 * (n_mac - 0.5) + 0.75 * (n_med - 0.5) + rip
            c = _lerp3((0.08, 0.09, 0.10), (0.16, 0.17, 0.16), 0.4 + 0.5 * n_med)
            return h, -1e9, c

        if kind == "dp_ring_smokers":
            # 05: Ring Sea Acidic Sulphide Black Smokers (surface_y = +760 m -> local y = 0 is 760 m depth / 58.8 atm):
            # Axial volcanic spreading fissure along x ~ 12*sin(z*0.015) flanked by stepped pillow-basalt & yellow-rust sulphide mounds
            ax_d = abs(x - 16.0 * math.sin(z * 0.016))
            fissure = -14.0 * (1.0 - _sm01(12.0, 36.0, ax_d))
            flank = 26.0 * _sm01(75.0, 240.0, ax_d)
            h = -8.0 + fissure + flank + 4.6 * n_mac + 1.45 * n_med + 0.35 * n_fin
            for mx, mz, mr, mh in [(0.0, 12.0, 24.0, 9.5), (-22.0, -46.0, 20.0, 7.8), (26.0, 64.0, 22.0, 8.4)]:
                md = math.hypot(x - mx, z - mz)
                if md < mr:
                    h += mh * (1.0 - _sm01(mr * 0.28, mr, md))
            sulp = max(0.0, 1.0 - ax_d / 68.0)
            c = _lerp3((0.09, 0.09, 0.10), (0.42, 0.24, 0.09), sulp * (0.45 + 0.5 * n_fin))
            return h, -1e9, c

        if kind == "dp_farside_kelp":
            # 06: Farside Giant Kelp Cathedral & Sponge Bioherm Wall (WL = 0.0 local):
            # Sunlit basalt kelp bench (-16..-26 m on x < 16 m) dropping steeply down a sponge-encrusted cliff to -86 m on x > 68 m!
            drop = _sm01(8.0, 74.0, x + 14.0 * math.sin(z * 0.019))
            h = -18.5 - 66.0 * drop + 3.4 * n_mac + 1.15 * n_med + 0.28 * n_fin
            # Submerged kelp-anchor sea stack ribs
            for sx, sz, sr, sh in [(-56.0, -32.0, 20.0, 8.0), (-34.0, 52.0, 18.0, 7.2)]:
                sd = math.hypot(x - sx, z - sz)
                if sd < sr:
                    h += sh * (1.0 - _sm01(sr * 0.3, sr, sd))
            h = min(h, -4.0)
            c = _lerp3((0.24, 0.30, 0.26), (0.14, 0.18, 0.22), drop)
            return h, 0.0, c

        if kind == "dp_arch_lostcity":
            # 07: Drownlands Serpentinite Trench & pH 11.5 Lost-City Brucite Towers (surface_y = +210 m -> local y = 0 is 210 m depth):
            # V-walled detachment fault graben: floor at y = -58 m (268 m depth), fault ledges at y = -18..+35 m for 60 m white brucite towers!
            td = abs(x - 18.0 * math.sin(z * 0.014))
            wall = 92.0 * (_sm01(22.0, 155.0, td) ** 0.85)
            step_w = math.floor(wall / 16.0) * 16.0 + 16.0 * _sm01(0.22, 0.78, (wall % 16.0) / 16.0)
            h = -54.0 + (wall * 0.55 + step_w * 0.45) + 4.0 * n_mac + 1.2 * n_med + 0.25 * n_fin
            bruc = (1.0 - _sm01(18.0, 85.0, td)) * (0.4 + 0.6 * n_fin)
            c = _lerp3((0.12, 0.20, 0.17), (0.76, 0.84, 0.82), bruc * 0.65)
            return h, -1e9, c

        if kind == "dp_tsunami_hadal":
            # 08: Western Ocean 1,080 m Oxygenated Hadal Trench & Whale-Fall (surface_y = +960 m -> local y = -80 m is 1,040 m / 80 atm!):
            # Deep narrow hadal axis along z-trending trench (-84 m) with imbricated megatsunami turbidite debris aprons rising on +-x
            ax = abs(x + 12.0 * math.cos(z * 0.012))
            h = -82.0 + 78.0 * (_sm01(34.0, 220.0, ax) ** 1.1) + 4.4 * n_mac + 1.3 * n_med + 0.32 * n_fin
            c = _lerp3((0.14, 0.17, 0.18), (0.24, 0.32, 0.28), 0.35 + 0.5 * n_med)
            return h, -1e9, c

        if kind == "dp_dorado_sunken":
            # 09: Dorado Drowned Metropolis & Breached Reactor Crater (WL = 0.0 local):
            # Civic megablock plaza terrace (-36..-44 m) surrounding a central breached arcology reactor crater at (18, 24) plunging to -156 m!
            cr_d = math.hypot(x - 18.0, z - 24.0)
            h = -38.0 + 14.0 * _sm01(140.0, 320.0, cr_d) + 2.2 * (n_mac - 0.5) + 0.55 * (n_med - 0.5)
            if cr_d < 84.0:
                u = cr_d / 84.0
                h -= 114.0 * (max(0.0, 1.0 - u * u) ** 1.15)
                h += 7.5 * math.exp(-(((u - 0.96) / 0.14) ** 2))
            h = min(h, -6.0)
            c = _lerp3((0.26, 0.32, 0.30), (0.14, 0.16, 0.18), 1.0 - _sm01(20.0, 84.0, cr_d))
            return h, 0.0, c

        if kind == "dp_shim_fjord_deep":
            # 10: Lake of Shim & Iron Republic Clockwork Alpine Fjord Wall (surface_y = +320 m -> local y = +40..-120 m is 280..440 m depth):
            # Glaciated granite U-trough step-wall rising on -z/+x, hydro-lock intake bench at (0, -28, y = +12 m), plunging to -118 m basin on +z
            cliff = _sm01(-52.0, 96.0, z - 0.25 * x)
            raw = 28.0 - 142.0 * cliff + 5.2 * n_mac + 1.4 * n_med + 0.28 * n_fin
            step_g = math.floor(raw / 18.0) * 18.0 + 18.0 * _sm01(0.18, 0.82, (raw % 18.0) / 18.0)
            h = raw * 0.62 + step_g * 0.38
            c = _lerp3((0.34, 0.36, 0.38), (0.20, 0.24, 0.26), cliff)
            return h, -1e9, c

        if kind == "dp_silkhead_brine":
            # 11: Silkhead 960 m Soda Sea & 420 m Underwater Brine-Lake Shoreline (surface_y = +425 m -> local y = +5.0 m is the 420 m Brine Shoreline!):
            # Upper megadam intake bench at y = +18..+42 m (z < -12 m) sloping across the y = +5.0 m halocline beach into a -52 m hypersaline brine pool (z > 24 m)!
            drop_b = _sm01(-44.0, 68.0, z + 14.0 * math.sin(x * 0.017))
            h = 28.0 - 76.0 * drop_b + 3.6 * n_mac + 1.05 * n_med + 0.24 * n_fin
            shore_band = math.exp(-(((h - 5.0) / 5.5) ** 2))
            c = _lerp3((0.44, 0.42, 0.38), (0.88, 0.89, 0.85), max(shore_band, drop_b * 0.65))
            return h, -1e9, c

        if kind == "dp_baikal_glass_abyss":
            # 12: 2,448 m Ultra-Clear Rift-Rim Baikal Fault-Mirror Abyss (surface_y = +2,380 m -> floor at y = -68.0 m is EXACTLY 2,448.0 m / 184.3 atm!):
            # Planar 58-deg corrugated fault-mirror cliff rising on z < -18 m (`slope ~ 1.60 * (-z - 18)`), meeting the -68 m ultra-abyssal graben floor on z >= -18 m!
            fault_z = -(z + 18.0 + 6.0 * math.sin(x * 0.012))
            if fault_z > 0.0:
                mull = 1.8 * math.sin(x * 0.14 + fault_z * 0.06)
                h = -68.0 + min(260.0, fault_z * 1.48) + mull + 1.2 * n_med
            else:
                h = -68.0 + 18.0 * _sm01(85.0, 260.0, z) + 2.4 * (n_mac - 0.5) + 0.65 * (n_med - 0.5)
            c = _lerp3((0.18, 0.22, 0.28), (0.32, 0.36, 0.42), _sm01(-65.0, 40.0, h))
            return h, -1e9, c

        if kind == "dp_cthonos_limnic":
            # 13: Cthonos 1,153 m Hyperbaric Gas-Charged Rift Graben (surface_y = +1,060 m -> floor at y = -93.1 m is 1,153.1 m / 88.2 atm!):
            # Dark volcanic rift graben floor (-93..-68 m) pitted with gas-clathrate pockmark craters & flanked by basalt horst walls
            horst = 84.0 * _sm01(95.0, 250.0, abs(x))
            h = -82.0 + horst + 3.6 * n_mac + 1.1 * n_med + 0.25 * n_fin
            for px, pz, pr, pd in [(0.0, 8.0, 26.0, 11.5), (-38.0, -44.0, 20.0, 9.0), (42.0, 52.0, 22.0, 9.8)]:
                dd = math.hypot(x - px, z - pz)
                if dd < pr:
                    u = dd / pr
                    h -= pd * max(0.0, 1.0 - u * u)
            c = _lerp3((0.10, 0.12, 0.16), (0.24, 0.18, 0.30), 0.4 + 0.5 * n_fin)
            return h, -1e9, c

        if kind == "dp_spider_airbells":
            # 14: Spider Lake Submerged Silk Air-Bell Towns (0-63 m, WL = 0.0 local):
            # Warm crater floor (-22..-44 m) studded with flat-topped submerged basalt pillar pedestals & white travertine vent mounds
            r0 = math.hypot(x, z)
            h = -30.0 - 12.0 * (1.0 - _sm01(30.0, 180.0, r0)) + 2.8 * n_mac + 0.85 * n_med + 0.20 * n_fin
            for bx, bz, br, bh in [(-24.0, 6.0, 14.0, 11.0), (26.0, 14.0, 15.0, 12.0), (2.0, -28.0, 13.0, 10.5), (-48.0, -34.0, 12.0, 9.5), (52.0, -24.0, 13.0, 10.0)]:
                bd = math.hypot(x - bx, z - bz)
                if bd < br:
                    h += bh * (1.0 - _sm01(br * 0.48, br, bd))
            h = min(h, -5.5)
            c = _lerp3((0.36, 0.38, 0.30), (0.76, 0.74, 0.66), 0.35 + 0.55 * n_med)
            return h, 0.0, c

        if kind == "dp_sunless_alph":
            # 15: Xanadu Submerged Alph Cataract & Vaulted Marble Sunless Sea (surface_y = +380 m, enclosed cavern roof at y = +58 m):
            # Submerged white-and-jade marble gorge (-34..-12 m) with a deep cataract plunge pool (-48 m) at (0, -32) and drowned palace terraces
            gorge_x = abs(x - 12.0 * math.sin(z * 0.016))
            h = -28.0 + 26.0 * _sm01(56.0, 145.0, gorge_x) + 2.4 * n_mac + 0.75 * n_med
            pl_d = math.hypot(x, z + 34.0)
            if pl_d < 36.0:
                h -= 18.0 * (1.0 - _sm01(10.0, 36.0, pl_d))
            c = _lerp3((0.28, 0.38, 0.36), (0.68, 0.72, 0.70), 0.45 + 0.45 * n_med)
            return h, -1e9, c

        if kind == "dp_phreatic_karst":
            # 16: 495 nm Phreatic Karst Road & 55 C Active Flooded Naica Selenite Chamber (surface_y = +75 m, enclosed conduit roof at y = +32 m):
            # Winding phreatic tube floor (-18..-8 m) widening at z > 10 m into a spacious hypogene Naica crystal hall (-24 m)!
            hall_k = _sm01(-18.0, 36.0, z)
            half_w = 34.0 + 38.0 * hall_k
            wall_d = abs(x - 10.0 * math.sin(z * 0.02))
            h = (-14.0 - 9.0 * hall_k) + 28.0 * _sm01(half_w * 0.65, half_w * 1.35, wall_d) + 1.8 * n_med + 0.3 * n_fin
            c = _lerp3((0.42, 0.48, 0.52), (0.64, 0.58, 0.50), hall_k)
            return h, -1e9, c

        if kind == "dp_galvanic_maar":
            # 17: Ferric Electrolyte Copper-Dendrite Maar & CO2 Patera (0-90 m, WL = 0.0 local):
            # Concentric phreatomagmatic maar benches descending from -12 m rim shelves to -78 m central electrolyte cathode sump
            mr_r = math.hypot(x, z)
            raw_m = -76.0 + 62.0 * (_sm01(24.0, 210.0, mr_r) ** 0.85) + 2.6 * n_mac + 0.8 * n_med
            step_m = math.floor(raw_m / 11.0) * 11.0 + 11.0 * _sm01(0.24, 0.76, (raw_m % 11.0) / 11.0)
            h = min(-4.0, raw_m * 0.52 + step_m * 0.48)
            c = _lerp3((0.42, 0.16, 0.08), (0.18, 0.38, 0.28), _sm01(90.0, 18.0, mr_r) * n_med)
            return h, 0.0, c

        # 18: `dp_outlands_subglacial`: +6,116 m Subglacial Blue-Ice Cathedral & Brinicle Oasis (surface_y = +240 m, glacier ceiling at y = +36 m):
        # Cold glacial till floor (-32..-18 m) surrounding a warm subglacial volcanic oasis mound at (0, 22, y = -16 m)
        oasis_d = math.hypot(x, z - 22.0)
        h = -28.0 + 9.5 * (1.0 - _sm01(14.0, 48.0, oasis_d)) + 16.0 * _sm01(120.0, 250.0, math.hypot(x, z)) + 2.5 * n_mac + 0.75 * n_med
        oasis_k = 1.0 - _sm01(18.0, 56.0, oasis_d)
        c = _lerp3((0.26, 0.32, 0.38), (0.22, 0.38, 0.32), oasis_k)
        return h, -1e9, c

    hero_specs_map: dict[str, list[tuple[float, float, float, float, float, float, str]]] = {
        # (eye_x, eye_z, eye_above_bed, tgt_x, tgt_z, tgt_above_bed, view_name)
        "dp_ys_shelf": [
            (-18.0, -62.0, 7.5, 6.0, 14.0, 4.2, "Drowned Lower Ys — Marble Colonnades, Pearl Pens & Sunlit Caustics"),
            (18.0, 24.0, 8.0, 36.0, 62.0, -4.0, "Flooded Fenglin Karst Cenote Sump & Hykkousoi Gill-Road"),
        ],
        "dp_still_edge": [
            (-26.0, -34.0, 9.5, 4.0, 22.0, -6.0, "The Edge (180 m) — Grown Nacre Sanctuary Over the Pink-Milky Still"),
            (18.0, 42.0, 11.0, -6.0, -8.0, 14.0, "Below The Still — Looking Up Through the H2S Veil Toward Amphitriton"),
        ],
        "dp_black_tide": [
            (-36.0, -32.0, 6.8, 22.0, 18.0, 4.0, "Storm Black Tide — Tilted H2S Chemocline Washing Across Photic Coral Pinnacles"),
        ],
        "dp_hook_fleet": [
            (-58.0, -76.0, 18.0, 12.0, 22.0, 12.0, "Hook Abyss (810 m) — Intact Ancient Drone Carrier & Teardrop Submarine in Anoxic H2S"),
            (44.0, -24.0, 7.5, -8.0, 8.0, 9.0, "Flight-Deck Blackweed, Hullgardens & Blind Six-Limbed Mudwalkers"),
        ],
        "dp_ring_smokers": [
            (-32.0, -48.0, 11.0, 4.0, 14.0, 14.0, "Ring Sea Black Smokers (760 m) — 35 m Sulphide Chimneys & Biosphere I Smokerreefs"),
        ],
        "dp_farside_kelp": [
            (-34.0, -42.0, 8.5, 16.0, 14.0, 9.0, "Farside Giant Kelp Cathedral — 55 m Buoy-Bladder Canopy & Volumetric Sun Rays"),
            (46.0, -28.0, 14.0, 18.0, 16.0, 18.0, "Glass-Sponge & Golden-Byssus Bioherm Drop-Off Wall (-75 m)"),
        ],
        "dp_arch_lostcity": [
            (-28.0, -54.0, 18.0, 4.0, 16.0, 24.0, "Drownlands Trench — 60 m Chalk-White pH 11.5 Lost-City Brucite Towers & Ark Chains"),
        ],
        "dp_tsunami_hadal": [
            (-26.0, -44.0, 9.5, 4.0, 12.0, 4.5, "Tsunami Trench (1,040 m) — 30 m Leviathan Whale-Fall & Bioluminescent Vampire Octopods"),
        ],
        "dp_dorado_sunken": [
            (-42.0, -46.0, 14.0, 14.0, 18.0, 8.0, "Dorado Drowned Metropolis — Flooded Skybridges, Arcology Towers & Breached Crater"),
            (12.0, -22.0, 8.0, 18.0, 24.0, -28.0, "The Lake That Falls — Looking Down Into the Breached Arcology Reactor Throat"),
        ],
        "dp_shim_fjord_deep": [
            (-34.0, -56.0, 12.0, 8.0, 16.0, 4.0, "Lake of Shim & Clockwork Fjord — Drowned Hydro-Lock Tower, Penstocks & Plesiosaurs"),
        ],
        "dp_silkhead_brine": [
            (-32.0, -42.0, 12.0, 8.0, 26.0, -4.0, "Silkhead Soda Sea — Trona-Encrusted Megadam Towers & 420 m Brine-Lake Shoreline"),
        ],
        "dp_baikal_glass_abyss": [
            (-34.0, 42.0, 13.0, 4.0, -24.0, 26.0, "Rift-Rim Baikal Abyss (2,448 m | 184.3 atm) — 58-Deg Fault Mirror & Dalab Bathysphere"),
        ],
        "dp_cthonos_limnic": [
            (-32.0, -44.0, 11.0, 4.0, 12.0, 8.0, "Cthonos Limnic Trench (1,153 m | 88.2 atm) — Ascending CO2/CH4 Bubble Curtains & Gapemaws"),
        ],
        "dp_spider_airbells": [
            (-38.0, -36.0, 7.5, 6.0, 8.0, 6.5, "Spider Lake Crater — Silvery Breathable Underwater Silk Air-Bell Domes & Travertine Vents"),
        ],
        "dp_sunless_alph": [
            (-28.0, 34.0, 10.5, 2.0, -28.0, 8.0, "The Sunless Sea — Vaulted Marble Cavern, Drowned Xanadui Colonnades & Alph Plunge-Jet"),
        ],
        "dp_phreatic_karst": [
            (-16.0, -48.0, 6.5, 2.0, 24.0, 6.5, "Flooded Phreatic Conduit & Active 55 C Naica Chamber of 14 m Selenite Megacrystals"),
        ],
        "dp_galvanic_maar": [
            (-34.0, -38.0, 9.0, 4.0, 10.0, 6.0, "Galvanic Battery Maar — Amber-Crimson pH 2.1 Ferric Optics & Native-Copper Dendrite Trees"),
        ],
        "dp_outlands_subglacial": [
            (-34.0, -36.0, 11.0, 4.0, 18.0, 9.0, "Outlands Subglacial Sea (+6,116 m) — Sapphire Glacier Ceiling, Brinicles & Vent Oasis"),
        ],
    }

    rows = hero_specs_map[kind]
    dummy_specs = [(r[0], r[1], r[3], r[4], r[6]) for r in rows]
    res = _write_synth_world_bundle(
        biome, station, out_dir, eval_hw_col, dummy_specs,
        "biomes/deeps/PLAN.md + Global Scale-Model-5.1 Underwater Bathymetric Suite (7 Hydro-Provinces, 6 Depth Tiers 0-2,448 m / 184.3 atm at 0.75 g)",
        agl=8.0,
    )

    # Rewrite `station_meta.json` views so every preset camera spawns UNDERWATER relative to seafloor `eh` (never clamped above `ew`!)
    uw_views: list[dict[str, Any]] = []
    for ex, ez, e_agl, tx, tz, t_agl, vname in rows:
        eh, ew, _ = eval_hw_col(ex, ez)
        th, tw, _ = eval_hw_col(tx, tz)
        ey = eh + e_agl
        ty = th + t_agl
        if ew > -1e5:
            ey = min(ey, ew - 2.4)
            ty = min(ty, ew - 1.2)
        uw_views.append({
            "name": vname,
            "pos": [round(ex, 1), round(ey, 1), round(ez, 1)],
            "target": [round(tx, 1), round(ty, 1), round(tz, 1)],
            "agl": round(ey - eh, 2),
            "wet": True,
        })
    meta_path = os.path.join(out_dir, "station_meta.json")
    with open(meta_path, encoding="utf-8") as fh:
        meta_doc = json.load(fh)
    meta_doc["hero_view"] = uw_views[0]
    meta_doc["views"] = uw_views
    with open(meta_path, "w", encoding="utf-8", newline="\n") as fh:
        json.dump(meta_doc, fh, indent=2)
    res["hero_view"] = uw_views[0]
    res["views"] = uw_views
    return res


def _build_ancientsvalley_station(biome: dict[str, Any], station: dict[str, Any], out_dir: str) -> dict[str, Any]:
    """Synthesize 4.0 m CoreTerrain (±640 m) + 24.0 m FarTerrain (±3,456 m) for all 4 Ancient's Valley stations."""
    kind = str(station["synthetic"])

    def eval_hw_col(x: float, z: float) -> tuple[float, float, tuple[float, float, float]]:
        n_mac = _fbm2(x * 0.00075, z * 0.00075, 9901)
        n_med = _fbm2(x * 0.0034, z * 0.0034, 9929)
        n_fin = _fbm2(x * 0.016, z * 0.016, 9967)

        if kind == "av_overlook":
            # Station 0: THE OVERLOOK (`px 457,907`, `BASE = +83.8 m`, Valley Lake `+17.4 m`):
            #   - East shelf ridge (`x > -180, |z| < 520`, `+80..+116 m`) overlooking SW city1 floor (`+24..+54 m`)
            #   - Open SW Valley Lake (`x - z < -620`) & NW drowned river inlet trench (`z < -430, x < 540`, floor `+6..+14 m < +17.4 m`)
            #   - Dead Lobe vitrified melt-glass scar around `(540, -140, rx=280, rz=190)` & war blast craters!
            ridge_k = (1.0 - _sm01(340.0, 920.0, abs(z + 40.0))) * _sm01(-420.0, 220.0, x)
            sw_drop = _sm01(-120.0, 1450.0, -x + 0.85 * z)
            inlet_d = abs(z - (-540.0 - 0.22 * x + 55.0 * math.sin(x * 0.0022)))
            inlet_k = (1.0 - _sm01(85.0, 230.0, inlet_d)) * (1.0 - _sm01(420.0, 880.0, x))
            lake_sw_k = _sm01(680.0, 1320.0, -x + 0.92 * z)
            h = 54.0 + 42.0 * ridge_k - 28.0 * sw_drop + 7.5 * n_mac + 1.8 * n_med + 0.35 * n_fin
            # Outer east hills
            h += 140.0 * (_sm01(1150.0, 3200.0, x) ** 1.18)
            if inlet_k > 0.01:
                h = h * (1.0 - inlet_k) + (8.5 + 1.2 * n_med) * inlet_k
            if lake_sw_k > 0.01:
                h = h * (1.0 - lake_sw_k) + (7.0 + 1.4 * n_med) * lake_sw_k
            # War blast craters (bowls with raised ejecta rims & vitrified glass centres)
            crater_glass = 0.0
            for cx, cz, cr, cd in [
                (195.0, -95.0, 56.0, 8.5), (-220.0, 185.0, 68.0, 10.2), (520.0, -145.0, 96.0, 12.5),
                (-640.0, 420.0, 88.0, 11.0), (88.0, 380.0, 52.0, 7.8), (-980.0, -140.0, 110.0, 13.5),
            ]:
                dd = math.hypot(x - cx, z - cz)
                if dd < cr * 1.45 and h > 20.5:
                    u = dd / cr
                    bowl = -cd * max(0.0, 1.0 - u * u) if u < 1.0 else 0.0
                    rim = (cd * 0.34) * math.exp(-(((u - 1.04) / 0.18) ** 2))
                    h = max(18.6, h + bowl + rim)
                    if u < 0.92:
                        crater_glass = max(crater_glass, 1.0 - u)
            # Dead Lobe scar (`(540, -140)`)
            dl = math.hypot((x - 540.0) / 290.0, (z + 140.0) / 195.0)
            dead_k = 1.0 - _sm01(0.68, 1.08, dl)
            w = 17.4 if h < 17.4 else -1e9
            if h < 17.8:
                c = _lerp3((0.20, 0.23, 0.20), (0.30, 0.31, 0.27), 0.5 + 0.4 * n_fin)
            elif crater_glass > 0.22 or dead_k > 0.35:
                gk = max(crater_glass, dead_k)
                c = _lerp3((0.18, 0.19, 0.18), (0.07, 0.085, 0.08), min(1.0, gk))
            else:
                feral_w = _sm01(-0.1, 0.55, math.sin(x * 0.0024 + 1.2) * math.cos(z * 0.0021 - 0.5) + 0.25 * n_mac)
                c = _lerp3((0.32, 0.31, 0.29), (0.16, 0.32, 0.17), feral_w * 0.82)
            return h, w, c

        if kind == "av_stilled":
            # Station 1: THE STILLED GROUND (`px 398,965`, `BASE = -25.9 m`, STRICTLY DRY `w = -1e9`!):
            #   - Held Core centered at `(0.0, 420.0)` (`r_core = 220 m` untouched flat Ancient plaza at `-25.5 m`)
            #   - Concentric blast-basin inner slope rising gently outward to `+18..+64 m` at `r = 2,400..3,400 m`
            #   - Zero craters inside `r < 420 m`; outer vitrified melt-glass & war craters beyond `r > 850 m`!
            dx_c = x
            dz_c = z - 420.0
            r_c = math.hypot(dx_c, dz_c)
            core_flat = 1.0 - _sm01(190.0, 320.0, r_c)
            basin_rise = 58.0 * (_sm01(260.0, 2650.0, r_c) ** 1.32) + 74.0 * (_sm01(2400.0, 3600.0, r_c) ** 1.2)
            relief_scale = _sm01(220.0, 680.0, r_c)
            h = -25.5 + basin_rise + relief_scale * (4.8 * n_mac + 1.3 * n_med + 0.28 * n_fin)
            h = h * (1.0 - core_flat) + (-25.5) * core_flat
            crater_g = 0.0
            if r_c > 620.0:
                for cx, cz, cr, cd in [(-320.0, -340.0, 64.0, 9.0), (360.0, -290.0, 58.0, 8.2), (-95.0, -520.0, 72.0, 10.4), (520.0, 980.0, 82.0, 11.2)]:
                    dd = math.hypot(x - cx, z - cz)
                    if dd < cr * 1.4:
                        u = dd / cr
                        bowl = -cd * max(0.0, 1.0 - u * u) if u < 1.0 else 0.0
                        rim = (cd * 0.32) * math.exp(-(((u - 1.04) / 0.18) ** 2))
                        h += bowl + rim
                        if u < 0.9:
                            crater_g = max(crater_g, 1.0 - u)
            elapsed = _sm01(220.0, 2400.0, r_c)
            if r_c <= 235.0:
                # Pristine pale Ancient plaza slabs inside the Held Core!
                c = _lerp3((0.50, 0.49, 0.47), (0.44, 0.44, 0.43), 0.5 + 0.3 * n_fin)
            elif crater_g > 0.2 or elapsed > 0.78:
                # Outer vitrified obsidian melt-glass & ash rim
                gk2 = max(crater_g, _sm01(0.75, 0.96, elapsed))
                c = _lerp3((0.26, 0.28, 0.23), (0.08, 0.09, 0.095), gk2 * 0.85)
            else:
                # Mid decay rings: pavement -> feral rainforest litter
                c = _lerp3((0.42, 0.40, 0.37), (0.18, 0.33, 0.18), _sm01(0.08, 0.65, elapsed))
            return h, -1e9, c

        if kind == "av_yards":
            # Station 2a: THE YARDS (`px 470,921`, `BASE = +209.8 m`, E-W industrial freight corridor):
            #   - Level rail yard & roundhouse bench (`z in [-260, +160]` at `+210.0 m`), superblock pads north & south (`+212.5 m`)
            #   - 4 dark slag heaps (`+14..+19 m`) and 5 sunken `-0.95 m` corrosive oily-acid pools (`w = +209.45 m` ONLY inside pools)!
            corridor_k = 1.0 - _sm01(220.0, 420.0, abs(z + 30.0))
            flank_hills = 95.0 * (_sm01(980.0, 3200.0, abs(z)) ** 1.25)
            h = 212.4 - 2.4 * corridor_k + flank_hills + (1.0 - 0.82 * corridor_k) * (3.6 * n_mac + 0.95 * n_med) + 0.16 * n_fin
            slag_k = 0.0
            for sx, sz, sr, sh in [(-310.0, 260.0, 58.0, 16.5), (340.0, -320.0, 64.0, 18.0), (-520.0, -310.0, 52.0, 14.5), (490.0, 290.0, 56.0, 15.5)]:
                sd = math.hypot((x - sx) * 0.88, (z - sz) * 1.12)
                if sd < sr:
                    sk = 1.0 - _sm01(sr * 0.24, sr, sd)
                    h += sh * (sk ** 0.88)
                    slag_k = max(slag_k, sk)
            w = -1e9
            pool_k = 0.0
            for px, pz, pr in [(-145.0, 88.0, 26.0), (190.0, 104.0, 28.0), (-360.0, 96.0, 24.0), (390.0, -185.0, 25.0), (-45.0, -198.0, 22.0)]:
                pd = math.hypot((x - px) * 0.85, (z - pz) * 1.15)
                if pd < pr * 1.25:
                    pk = 1.0 - _sm01(pr * 0.58, pr * 1.15, pd)
                    h = h * (1.0 - pk) + 208.75 * pk
                    pool_k = max(pool_k, pk)
                    if pd < pr * 0.98 and h < 209.45:
                        w = 209.45
            if pool_k > 0.35:
                c = _lerp3((0.08, 0.075, 0.06), (0.18, 0.14, 0.08), 0.5 + 0.4 * n_fin)
            elif slag_k > 0.28:
                c = _lerp3((0.10, 0.095, 0.09), (0.20, 0.15, 0.11), 0.5 + 0.4 * n_fin)
            elif abs(z + 30.0) < 155.0:
                c = _lerp3((0.24, 0.22, 0.20), (0.32, 0.28, 0.24), 0.5 + 0.4 * n_fin)
            else:
                c = _lerp3((0.28, 0.27, 0.25), (0.22, 0.27, 0.18), 0.45 + 0.4 * n_med)
            return h, w, c

        # `av_terraces`: Station 2b: THE TERRACES (`px 455,899`, `BASE = +330.4 m`, dry Soleri farm ridge above distant city):
        #   - South-facing slope (`z` south): +392 m north aqueduct ridge (`z < -260`) -> 2.5 m contour-stepped Soleri agricultural terraces ->
        #     Civic Hub pad `(0, -36)` & 4 hexagonal 19-pod honeycomb benches -> south escarpment dropping to `+42 m` valley floor (`z > 1550`)!
        north_climb = 72.0 * _sm01(-120.0, -780.0, z) + 185.0 * (_sm01(-750.0, -3200.0, z) ** 1.18)
        south_drop = 286.0 * (_sm01(380.0, 1750.0, z) ** 1.12)
        raw_h = 336.0 + north_climb - south_drop + 4.4 * n_mac + 1.15 * n_med + 0.22 * n_fin
        # 2.5 m Soleri agricultural contour terraces across the mid-belt (`z in [-220, 520]`)
        terr_mask = (1.0 - _sm01(240.0, 520.0, abs(z - 120.0))) * (1.0 - _sm01(520.0, 920.0, abs(x)))
        if terr_mask > 0.02:
            step_y = math.floor(raw_h / 2.5) * 2.5 + 2.5 * _sm01(0.36, 0.68, (raw_h % 2.5) / 2.5)
            h = raw_h * (1.0 - 0.72 * terr_mask) + step_y * (0.72 * terr_mask)
        else:
            h = raw_h
        # Level Civic Hub pad `(0, -36)` & 4 Honeycomb pads
        for px, pz, pr, py in [
            (0.0, -36.0, 96.0, 338.5),
            (-235.0, 115.0, 108.0, 326.0),
            (240.0, 105.0, 108.0, 327.0),
            (-255.0, -295.0, 96.0, 354.0),
            (260.0, -285.0, 96.0, 353.0),
        ]:
            pd2 = math.hypot(x - px, z - pz)
            if pd2 < pr * 1.22:
                pk2 = 1.0 - _sm01(pr * 0.76, pr * 1.20, pd2)
                h = h * (1.0 - pk2) + py * pk2
        if h < 95.0:
            # Distant lower metropolis floor south of the farm belt!
            c = _lerp3((0.26, 0.27, 0.26), (0.18, 0.28, 0.19), 0.5 + 0.4 * n_med)
        elif math.hypot(x, z + 36.0) < 92.0:
            c = _lerp3((0.40, 0.39, 0.36), (0.30, 0.36, 0.25), 0.45 + 0.4 * n_fin)
        else:
            c = _lerp3((0.20, 0.36, 0.18), (0.31, 0.38, 0.21), 0.5 + 0.4 * n_med)
        return h, -1e9, c

    hero_specs = {
        "av_overlook": [
            (260.0, -190.0, -480.0, 420.0, "The Overlook — Ruined Megalopolis Skyline, Babel Lakefront, Elevated Transit Viaducts & Gyre Engine"),
            (46.0, -52.0, -180.0, 120.0, "Residential Street Canyon — T0 Ruined Skyscrapers, Rebar Lianas, Street Wrecks & Patrolling Keeper"),
            (370.0, -110.0, 540.0, -140.0, "The Dead Lobe — Vitrified Melt-Glass Scar, Cherenkov Shimmer, Bleached Snags & Salvage Cordon"),
            (-80.0, -290.0, -320.0, -540.0, "The Viaduct Over the Drowned NW Inlet — Extraplanar Shore Portal & Sunken Piers"),
        ],
        "av_stilled": [
            (0.0, -480.0, 0.0, 420.0, "The Rim Looking In — Concentric Rings of Decay Across the Dry Vitrified Basin Into the Intact Held Core"),
            (0.0, 165.0, 0.0, 420.0, "The Edge of the Hold — Abrupt Stasis Boundary Between Overgrown Ruins and Frozen Intact Towers"),
            (-24.0, 385.0, 18.0, 465.0, "Inside the Held Core — Untouched Ancient Plaza, Frozen Mid-Stride Keeper & Motionless Flyers"),
            (0.0, 435.0, 0.0, -360.0, "The Core Looking Out — Pristine Foreground Towers Against Outward Bands of Feral Ruin"),
        ],
        "av_yards": [
            (-220.0, -380.0, 60.0, -20.0, "The Yards From the North Flank — 8-Siding Freight Bench, Roundhouse, Ancient Halls, Engines & Amber Smog"),
            (-24.0, -88.0, 60.0, -24.0, "The Turntable & 12-Stall Roundhouse — Rusted Freight Consists, Gantry Cranes & Industrial Keepers"),
            (-92.0, 44.0, -145.0, 88.0, "Corrosive Spill Ground — Sunken Oily-Acid Pool, Slag Heaps, Pipe Racks & Yusar Salvage Team"),
        ],
        "av_terraces": [
            (-185.0, -210.0, 40.0, 260.0, "The Terraces — Soleri Civic Hub, Overgrown Hex Growing-Pod Honeycombs & Rusted Metropolis Skyline Below"),
            (-145.0, 42.0, -235.0, 115.0, "Honeycomb of Growing Pods — Geodesic Glass Domes Smothered Under 3D Vine Blankets & Escaped Crops"),
            (-120.0, -165.0, 20.0, -238.0, "The 3-Arch Contour Aqueduct, Pumphouse, Watertower & Lattice Pylon Line"),
        ],
    }[kind]

    return _write_synth_world_bundle(
        biome, station, out_dir, eval_hw_col, hero_specs,
        "biomes/ancientsvalley/PLAN.md & PLAN-ANOMALIES.md (Godot-native T0/T1-KSHELL/T2-Impostor/T3-Horizon multi-tier metropolis port, 5-stage feral rooftop/rebar/stilled-ring flora, Ancient Engines, transit, keepers, extraplanars & physics anomalies)",
        half=640.0,
        step=4.0,
        agl=16.5,
        far_half=3456.0,
        far_step=24.0,
    )


def _poly_dist2(px: float, pz: float, pts: list[tuple[float, float]]) -> float:
    best = 1e9
    for idx in range(len(pts) - 1):
        ax, az = pts[idx]
        bx, bz = pts[idx + 1]
        dx, dz = bx - ax, bz - az
        l2 = dx * dx + dz * dz
        u = max(0.0, min(1.0, ((px - ax) * dx + (pz - az) * dz) / l2)) if l2 > 1e-6 else 0.0
        d = math.hypot(ax + dx * u - px, az + dz * u - pz)
        if d < best:
            best = d
    return best


def _build_matronscoast_station(biome: dict[str, Any], station: dict[str, Any], out_dir: str) -> dict[str, Any]:
    """Synthesize 2.0 m CoreTerrain (±320 m) + 32.0 m FarTerrain (±2,240 m) for Matron's Coast (`skerry`, `browsewood`, `kelpfront`, `cloudslope`)."""
    kind = str(station["synthetic"])

    highways_by_kind: dict[str, list[tuple[float, float, list[tuple[float, float]]]]] = {
        "mc_skerry": [
            (2.8, 0.26, [(-138.0, -36.0), (-98.0, -24.0), (-58.0, -16.0), (-26.0, -10.0)]),
            (2.5, 0.22, [(66.0, -44.0), (96.0, -18.0), (128.0, 14.0), (156.0, 46.0)]),
        ],
        "mc_browsewood": [
            (3.4, 0.34, [(-195.0, -92.0), (-120.0, -54.0), (-48.0, -18.0), (0.0, 0.0), (56.0, 22.0), (128.0, 58.0), (196.0, 94.0)]),
            (3.0, 0.30, [(-96.0, 142.0), (-46.0, 74.0), (-8.0, 18.0), (0.0, 0.0), (34.0, -46.0), (84.0, -118.0)]),
            (2.4, 0.24, [(-142.0, 28.0), (-68.0, 14.0), (0.0, 0.0), (74.0, -8.0), (146.0, -22.0)]),
        ],
        "mc_kelpfront": [
            (3.1, 0.28, [(12.0, 135.0), (18.0, 68.0), (14.0, 0.0), (22.0, -68.0), (34.0, -138.0)]),
            (2.6, 0.24, [(96.0, 92.0), (52.0, 36.0), (14.0, 0.0), (-18.0, -28.0)]),
        ],
        "mc_cloudslope": [
            (2.2, 0.18, [(-88.0, -42.0), (-34.0, -30.0), (22.0, -26.0), (78.0, -32.0)]),
            (2.0, 0.16, [(-64.0, 44.0), (-12.0, 32.0), (46.0, 28.0), (98.0, 38.0)]),
        ],
    }

    reserves_by_kind: dict[str, tuple[float, float, float, float]] = {
        "mc_skerry": (-118.0, 78.0, 24.0, 11.5),
        "mc_browsewood": (116.0, -78.0, 24.0, 9.8),
        "mc_kelpfront": (126.0, -92.0, 24.0, 14.2),
        "mc_cloudslope": (112.0, -68.0, 22.0, 10.4),
    }

    middens_by_kind: dict[str, list[tuple[float, float, float, float, float]]] = {
        "mc_skerry": [(-72.0, -22.0, 28.0, 19.0, 0.28), (88.0, -12.0, 25.0, 17.0, -0.34), (-108.0, 54.0, 20.0, 15.0, 0.52)],
        "mc_browsewood": [(28.0, 34.0, 26.0, 18.0, 0.42), (-64.0, -38.0, 21.0, 15.0, -0.25)],
        "mc_kelpfront": [(44.0, -48.0, 26.0, 18.0, 0.18), (68.0, 64.0, 20.0, 14.0, -0.32)],
        "mc_cloudslope": [(18.0, -36.0, 20.0, 14.0, 0.22)],
    }

    brook_skerry = [(164.0, 46.0), (138.0, 32.0), (112.0, 18.0), (88.0, 6.0), (66.0, -4.0), (46.0, -10.0)]
    brook_kelpfront = [(152.0, 24.0), (118.0, 20.0), (82.0, 16.0), (46.0, 14.0), (12.0, 12.0), (-18.0, 10.0), (-46.0, 8.0)]

    def eval_hw_col(x: float, z: float) -> tuple[float, float, tuple[float, float, float]]:
        n_mac = _fbm2(x * 0.0024, z * 0.0024, 9210) - 0.5
        n_med = _fbm2(x * 0.0080, z * 0.0080, 9211) - 0.5
        n_fin = _fbm2(x * 0.028, z * 0.028, 9217) - 0.5
        macro = 10.5 * n_mac + 3.4 * n_med

        # Mucus Silver-Highway groove & opalescent trail mask
        wob = (_fbm2(x * 0.035, z * 0.035, 9101) - 0.5) * 0.56
        best_grv = 0.0
        best_trail = 0.0
        for hw, grv_m, pts in highways_by_kind[kind]:
            dd = max(0.0, _poly_dist2(x, z, pts) + wob)
            tr = 1.0 - _sm01(hw * 0.35, hw * 1.65, dd)
            if tr > best_trail:
                best_trail = tr
            grv = grv_m * (1.0 - _sm01(0.0, hw * 1.15, dd))
            if grv > best_grv:
                best_grv = grv

        # Coquina midden tint mask (3D midden mound bodies are also added as landforms, ground wears shell-white apron)
        midden_k = 0.0
        for mx, mz, mrx, mrz, myaw in middens_by_kind[kind]:
            ca, sa = math.cos(myaw), math.sin(myaw)
            dx, dz = x - mx, z - mz
            lx = (dx * ca + dz * sa) / mrx
            lz = (-dx * sa + dz * ca) / mrz
            re = math.hypot(lx, lz)
            if re < 1.35:
                midden_k = max(midden_k, 1.0 - _sm01(0.45, 1.30, re))

        rx, rz, rr, rty = reserves_by_kind[kind]
        res_d = math.hypot(x - rx, z - rz)
        res_k = 1.0 - _sm01(rr * 0.72, rr * 1.38, res_d) if res_d < rr * 1.40 else 0.0

        if kind == "mc_skerry":
            d_west = math.hypot((x + 88.0) / 118.0, (z - 22.0) / 128.0) + 0.10 * n_med
            d_east = math.hypot((x - 106.0) / 112.0, (z + 4.0) / 122.0) + 0.10 * n_med
            d_south = math.hypot((x + 24.0) / 95.0, (z - 168.0) / 82.0)
            w_lift = 32.5 * (max(0.0, min(1.16, 1.16 - d_west)) ** 1.35)
            e_lift = 30.0 * (max(0.0, min(1.14, 1.14 - d_east)) ** 1.35)
            s_lift = 24.0 * (max(0.0, min(1.10, 1.10 - d_south)) ** 1.40)
            # Outer SE mainland cordillera rise in FarTerrain (`x + z > 480`) + outer NW skerries
            se_mainland = 285.0 * (_sm01(480.0, 2100.0, (x + z) * 0.7071) ** 1.22) * (0.68 + 0.55 * (n_mac + 0.5))
            outer_sk = 0.0
            for osx, osz, osr, osh in [(-520.0, -340.0, 140.0, 34.0), (420.0, -480.0, 155.0, 38.0), (-680.0, 410.0, 165.0, 36.0)]:
                osd = math.hypot(x - osx, z - osz)
                if osd < osr:
                    outer_sk = max(outer_sk, (osh + 18.0) * ((1.0 - _sm01(osr * 0.25, osr, osd)) ** 1.15))
            h = -22.5 + max(w_lift, e_lift, s_lift, outer_sk) + se_mainland + macro * 0.42 + 0.22 * n_fin
            w = -1e9
            # Perched shell-dammed emerald coquina pool basin on West Matron Skerry at `(-68, 26)` (smooth disc mesh rendered in Godot!)
            d_pool = math.hypot(x + 68.0, z - 26.0)
            if d_pool < 14.5:
                pk = 1.0 - _sm01(6.5, 13.8, d_pool)
                h = h * (1.0 - pk) + 5.75 * pk
            # East Skerry rain-brook depression
            sd = _poly_dist2(x, z, brook_skerry)
            if sd < 11.0 and h > 0.35:
                bk = 1.0 - _sm01(2.6, 11.0, sd)
                h -= 1.55 * bk * _sm01(0.4, 7.5, h)
            h -= best_grv
            if res_k > 0.01:
                h = h * (1.0 - res_k) + (rty + 0.15 * n_fin) * res_k
            if h < 0.0:
                w = 0.0
            if best_trail > 0.38 and h > 0.5:
                c = _lerp3((0.28, 0.38, 0.30), (0.74, 0.72, 0.82), best_trail * 0.72)
            elif midden_k > 0.25 and h > 0.4:
                c = _lerp3((0.30, 0.40, 0.28), (0.82, 0.80, 0.74), midden_k * 0.78)
            elif h < 1.6:
                c = _lerp3((0.36, 0.38, 0.36), (0.64, 0.62, 0.56), _sm01(-2.0, 1.6, h) * 0.65)
            else:
                c = _lerp3((0.18, 0.36, 0.22), (0.26, 0.44, 0.27), 0.5 + 0.4 * n_med)
            return h, w, c

        if kind == "mc_browsewood":
            r_c = math.hypot(x, z)
            far_climb = 195.0 * (_sm01(340.0, 2100.0, r_c) ** 1.18) * (0.65 + 0.55 * (n_mac + 0.5))
            h = 7.4 + 18.5 * _sm01(55.0, 340.0, r_c) + 8.5 * _sm01(180.0, 520.0, z + 120.0) + far_climb + macro * 0.52 + 1.1 * n_fin
            w = -1e9
            # Central mucus-sealed emerald vernal lime-pool basin at `(-8, 22)` (smooth rimmed disc mesh rendered in Godot!)
            d_vernal = math.hypot((x + 8.0) * 0.92, (z - 22.0) * 1.08)
            if d_vernal < 16.5:
                vk = 1.0 - _sm01(8.2, 16.0, d_vernal)
                bowl_v = 4.65 if d_vernal < 11.5 else 5.85
                h = h * (1.0 - vk) + bowl_v * vk
            h -= best_grv
            if res_k > 0.01:
                h = h * (1.0 - res_k) + (rty + 0.14 * n_fin) * res_k
            if best_trail > 0.35:
                c = _lerp3((0.20, 0.34, 0.22), (0.76, 0.73, 0.84), best_trail * 0.78)
            elif midden_k > 0.25:
                c = _lerp3((0.22, 0.36, 0.23), (0.82, 0.80, 0.74), midden_k * 0.76)
            else:
                c = _lerp3((0.16, 0.32, 0.19), (0.24, 0.40, 0.23), 0.5 + 0.4 * n_med)
            return h, w, c

        if kind == "mc_kelpfront":
            shore_x = -42.0 + 22.0 * math.sin(z * 0.014) + 15.0 * (_fbm2(0.0, z * 0.006, 9231) - 0.5)
            u = x - shore_x
            if u < 0.0:
                h = -24.0 * _sm01(0.0, -240.0, u) - 1.35 * _sm01(0.0, -16.0, u)
            else:
                h = 1.6 + 12.0 * _sm01(0.0, 145.0, u) + 32.0 * _sm01(135.0, 420.0, u) + 185.0 * (_sm01(420.0, 2050.0, u) ** 1.18) + 0.75 * n_fin
            h += macro * 0.38
            w = -1e9
            # Perched coquina tide-basin at `(18, -62)` & coastal brook channel (smooth ribbon/disc water rendered in Godot!)
            d_tide = math.hypot(x - 18.0, z + 62.0)
            if d_tide < 12.5:
                tk = 1.0 - _sm01(5.5, 11.8, d_tide)
                h = h * (1.0 - tk) + 4.15 * tk
            sd2 = _poly_dist2(x, z, brook_kelpfront)
            if sd2 < 12.0 and h > 0.35:
                bk2 = 1.0 - _sm01(2.8, 12.0, sd2)
                h -= 1.85 * bk2 * _sm01(0.4, 8.5, h)
            h -= best_grv
            if res_k > 0.01:
                h = h * (1.0 - res_k) + (rty + 0.15 * n_fin) * res_k
            if h < 0.0:
                w = 0.0
            if best_trail > 0.36 and h > 0.5:
                c = _lerp3((0.24, 0.36, 0.24), (0.75, 0.72, 0.83), best_trail * 0.74)
            elif midden_k > 0.25 and h > 0.4:
                c = _lerp3((0.28, 0.38, 0.26), (0.82, 0.80, 0.74), midden_k * 0.78)
            elif 0.0 <= u <= 115.0:
                # Wave-sprayed coquina & wrack kelp-grazing littoral bench
                c = _lerp3((0.52, 0.50, 0.43), (0.28, 0.40, 0.24), _sm01(12.0, 115.0, u))
            else:
                c = _lerp3((0.18, 0.35, 0.21), (0.26, 0.44, 0.26), 0.5 + 0.4 * n_med)
            return h, w, c

        # `mc_cloudslope`: Upper `+2,150 m` Cfb cloud-rainforest gorge & staggered shell-tufa rimstone terrace cataract!
        cat_z = 6.5 * math.sin((x + 40.0) * 0.024)
        dz = abs(z - cat_z)
        slope_rise = _sm01(92.0, -72.0, x)
        headwall_rise = 16.5 * (_sm01(-58.0, -96.0, x) ** 0.85)
        gorge_wall = 15.5 * (_sm01(11.0, 42.0, dz) ** 0.86) + 22.0 * _sm01(40.0, 195.0, dz)
        far_gorge = 240.0 * (_sm01(-210.0, -1850.0, x) ** 1.15) + 185.0 * (_sm01(195.0, 1850.0, dz) ** 1.18)
        h = 3.2 + 25.5 * (slope_rise ** 0.94) + headwall_rise + gorge_wall + far_gorge + macro * 0.58 + 0.75 * n_fin
        w = -1e9
        in_tufa_vis = (1.0 - _sm01(10.0, 22.0, dz)) * _sm01(-62.0, -48.0, x) * (1.0 - _sm01(64.0, 82.0, x))
        # Lower plunge tarn basin around `(72, 0, rx=18, rz=14)` (smooth travertine-rimmed tarn rendered in Godot!)
        d_plunge = math.hypot((x - 72.0) / 18.0, z / 14.0)
        if d_plunge < 1.25:
            pk2 = 1.0 - _sm01(0.68, 1.22, d_plunge)
            h = h * (1.0 - pk2) + 1.85 * pk2
        h -= best_grv
        if res_k > 0.01:
            h = h * (1.0 - res_k) + (rty + 0.14 * n_fin) * res_k
        if in_tufa_vis > 0.35:
            c = _lerp3((0.26, 0.38, 0.28), (0.84, 0.85, 0.82), in_tufa_vis * 0.84)
        elif best_trail > 0.36:
            c = _lerp3((0.22, 0.36, 0.24), (0.74, 0.72, 0.82), best_trail * 0.68)
        else:
            c = _lerp3((0.18, 0.36, 0.23), (0.28, 0.44, 0.30), 0.5 + 0.4 * n_med)
        return h, w, c

    hero_specs = {
        "mc_skerry": [
            (-18.0, -64.0, -72.0, -18.0, "Drowned Skerry Sound — Coquina Conch-Middens, Skerry Megachitons, Sister-Cup Sky-Ponds & Matron Tower-Snails"),
            (-82.0, 44.0, -118.0, 78.0, "Yonni Spear-Queen Sealime Kiln Plinth, Harpoon Cone-Snail Crevices & Perched Emerald Coquina Pool"),
        ],
        "mc_browsewood": [
            (-54.0, -36.0, 14.0, 12.0, "The 2.20 m Radula Browse-Line Snail Cathedral — Sunken Opalescent Mucus Silver-Highways, Nacre-Plums & Queen-Shell"),
            (72.0, -42.0, 116.0, -78.0, "Yonni Twin-Queen Rainforest Plinth, Slime-Cup Pitchers & Shell-Cracker Anvil Storks"),
        ],
        "mc_kelpfront": [
            (46.0, 32.0, -14.0, -16.0, "Southern Kelp-Grazing Front — Matron Tower-Snails Rasping Farside Land-Kelp Down to 0.5 m Holdfast Stubs"),
            (84.0, -56.0, 126.0, -92.0, "Southern Frontier Wrack-Watch Plinth, Coquina Wrack Rampart & 2.20 m Browse-Pruned Coastal Bluff"),
        ],
        "mc_cloudslope": [
            (92.0, -32.0, -6.0, 0.0, "Upper +2,150 m Cloud-Rainforest — 6-Tread Shell-Cemented Tufa Cataract, Plunge Tarn & Shag-Shell Mountain Snails"),
            (74.0, -44.0, 112.0, -68.0, "White-Pass Queen-Shell Way-Shrine, Cloud-Podocarps & Mossy Granite Tors"),
        ],
    }[kind]

    return _write_synth_world_bundle(
        biome, station, out_dir, eval_hw_col, hero_specs,
        "biomes/matronscoast/PLAN.md (Godot-native 1.59-1.22 atm giant pulmonate tower-snail coast, 98%/2% Queen-Shell chirality, 2.20 m radula browse-line cathedral, sunken opalescent Mucus Silver-Highways, Coquina Conch-Middens, kelp-grazing front & 6-tread shell-tufa cataract)",
        half=320.0,
        step=2.0,
        agl=6.2,
        far_half=2240.0,
        far_step=32.0,
    )


def _build_shroudhills_station(biome: dict[str, Any], station: dict[str, Any], out_dir: str) -> dict[str, Any]:
    """Synthesize 2.0 m CoreTerrain (±340 m) + 32.0 m FarTerrain (±2,304 m) for Shrouded Hills (`cove`, `canopy`, `cloaktor`)."""
    kind = str(station["synthetic"])

    cove_stream_pts: list[tuple[float, float]] = []
    for idx in range(37):
        t = idx / 36.0
        s = 620.0 + (-65.0 - 620.0) * t
        bend = 42.0 * math.sin(t * 4.2 + 0.3)
        cove_stream_pts.append((s * 0.58 + bend + 45.0, s * 0.82 - bend * 0.4 - 12.0))
    cove_path_pts = [(76.0, -38.0), (98.0, 10.0), (126.0, 68.0), (162.0, 134.0), (208.0, 205.0), (262.0, 282.0), (320.0, 355.0)]

    tor_stream_pts: list[tuple[float, float]] = []
    for idx in range(29):
        t = idx / 28.0
        r_st = 16.0 + (480.0 - 16.0) * t
        ang = 0.28 + 0.16 * math.sin(t * 3.5)
        tor_stream_pts.append((58.0 + math.cos(ang) * r_st, 18.0 + math.sin(ang) * r_st))
    tor_path_pts = [(-240.0, 165.0), (-175.0, 118.0), (-118.0, 76.0), (-68.0, 42.0), (-26.0, 16.0), (0.0, 0.0)]

    def eval_hw_col(x: float, z: float) -> tuple[float, float, tuple[float, float, float]]:
        if kind == "sh_cove":
            # Cove of the Sister-Cups (`+50 m` ASL ref, local sea `0.0 m` opening NW toward Battered Isle):
            dx_b, dz_b = x + 160.0, z + 260.0
            bay = math.hypot(dx_b * 0.92, dz_b * 1.05) - 340.0
            nw_open = (x + z) * 0.7071 + 260.0
            wander = 28.0 * math.sin(x * 0.0045 + 0.6) + 16.0 * math.cos(z * 0.007 - 0.4)
            d = min(nw_open + wander, bay + wander * 0.6)
            n1 = _fbm2(x * 0.0022 + 3.1, z * 0.0022 - 1.7, 501) - 0.5
            n2 = _fbm2(x * 0.0075 - 2.4, z * 0.0075 + 4.2, 502) - 0.5
            hk = max(1.0 - _sm01(55.0, 210.0, math.hypot(x - 190.0, z + 270.0)), 1.0 - _sm01(55.0, 210.0, math.hypot(x + 310.0, z - 95.0)))
            w = -1e9
            if d < 0.0:
                h = -0.35 + 0.042 * d - 10.5 * _sm01(0.0, -340.0, d) - 14.0 * _sm01(-340.0, -2100.0, d) + 1.4 * n2 * _sm01(-8.0, -90.0, d)
                w = 0.0
            else:
                sd = _poly_dist2(x, z, cove_stream_pts)
                glen_cut = 1.0 - _sm01(8.0, 85.0, sd)
                far_se = 380.0 * (_sm01(480.0, 2200.0, d) ** 1.18) * (0.68 + 0.52 * (n1 + 0.5))
                h = 0.35 + 3.2 * _sm01(0.0, 38.0, d) + 54.0 * (_sm01(22.0, 460.0, d) ** 0.92) + far_se
                h += (32.0 * n1 + 7.5 * n2) * _sm01(25.0, 220.0, d)
                h += hk * (26.0 + 10.0 * n2) * _sm01(4.0, 48.0, d)
                h *= (1.0 - 0.42 * glen_cut * _sm01(0.0, 120.0, d))
                h -= 4.2 * (1.0 - _sm01(2.5, 14.0, sd)) * _sm01(4.0, 32.0, d)
                pd = _poly_dist2(x, z, cove_path_pts)
                if pd < 8.0:
                    pk = (1.0 - _sm01(2.0, 8.0, pd)) * 0.45
                    h = h * (1.0 - pk) + max(2.2, h) * pk
                # Level Yonni canoe-shed / smudge landing pad near `(72, -38)`
                ld = math.hypot(x - 72.0, z + 38.0)
                if ld < 18.0:
                    lk = 1.0 - _sm01(9.5, 18.0, ld)
                    h = h * (1.0 - lk) + 2.4 * lk
                if h < 0.0:
                    w = 0.0
            pd_c = _poly_dist2(x, z, cove_path_pts)
            sd_c = _poly_dist2(x, z, cove_stream_pts)
            if pd_c < 2.8 and h > 0.5:
                c = _lerp3((0.56, 0.56, 0.58), (0.48, 0.49, 0.50), 0.5 + 0.4 * n2)
            elif (0.0 <= d <= 18.0 and hk < 0.35) or (sd_c < 5.5 and d > 0.0):
                # Black-cobble shingle mouth & stream bed
                c = _lerp3((0.18, 0.19, 0.21), (0.28, 0.29, 0.31), 0.5 + 0.4 * n2)
            elif hk > 0.45 and h > 16.0:
                c = _lerp3((0.56, 0.55, 0.54), (0.34, 0.44, 0.32), 0.35 + 0.3 * n2)
            else:
                c = _lerp3((0.18, 0.36, 0.21), (0.26, 0.44, 0.26), 0.5 + 0.4 * n2)
            return h, w, c

        if kind == "sh_canopy":
            # Grafted Canopy Glen & Shroud-Ant Ravine (`+686 m` ASL ref, ironstone-and-coal ravine + safe Smudge-Myrtle trail):
            ax = 28.0 * math.sin(z * 0.0036 + 0.4) + 12.0 * math.cos(z * 0.0085 - 0.7)
            adx = abs(x - ax)
            n1 = _fbm2(x * 0.0024 + 1.9, z * 0.0024 - 3.3, 601) - 0.5
            n2 = _fbm2(x * 0.0090 - 4.1, z * 0.0090 + 2.2, 602) - 0.5
            base_bed = 20.0 + 0.0165 * z
            far_wall = 280.0 * (_sm01(320.0, 2100.0, adx) ** 1.16) * (0.68 + 0.52 * (n1 + 0.5))
            wall = 19.0 * _sm01(4.5, 22.0, adx) + 34.0 * (_sm01(18.0, 185.0, adx) ** 0.88) + 46.0 * _sm01(160.0, 820.0, adx) + far_wall
            wall += (26.0 * n1 + 6.0 * n2) * _sm01(14.0, 95.0, adx)
            h = base_bed + wall
            path_x = ax + 23.0 + 3.5 * math.sin(z * 0.009)
            pd = abs(x - path_x)
            if pd < 8.5 and abs(z) < 560.0:
                pk = (1.0 - _sm01(2.4, 8.5, pd)) * 0.90
                h = h * (1.0 - pk) + (base_bed + 9.5 + 0.35 * n2) * pk
            w = -1e9
            if pd < 2.6 and abs(z) < 540.0:
                # Dressed granite safe Smudge-Myrtle scout footpath
                c = _lerp3((0.58, 0.58, 0.60), (0.48, 0.49, 0.51), 0.5 + 0.4 * n2)
            elif adx < 6.5:
                c = _lerp3((0.20, 0.21, 0.22), (0.34, 0.28, 0.22), 0.5 + 0.4 * n2)
            elif adx < 22.0 and (23.5 <= (h - base_bed) <= 27.0 or 8.0 <= (h - base_bed) <= 11.5):
                # Ironstone & black coal=219 ravine wall bands
                c = _lerp3((0.14, 0.14, 0.15), (0.42, 0.28, 0.18), 0.45 + 0.4 * n2)
            else:
                c = _lerp3((0.16, 0.34, 0.19), (0.24, 0.42, 0.24), 0.5 + 0.4 * n2)
            return h, w, c

        # `sh_cloaktor`: Storm-Washed Cloak-Tor & Yonni Watch-Plinth (`+1,284 m` ASL, gnamma tarn at `(58, 18)` `w = 204.2 m`)!
        d0 = math.hypot(x * 0.92, z * 1.08)
        d1 = math.hypot((x - 185.0) * 1.05, (z + 115.0) * 0.95)
        d2 = math.hypot((x + 210.0) * 0.95, (z - 140.0) * 1.05)
        dome = max(
            198.0 * math.exp(-((d0 / 265.0) ** 1.75)),
            121.4 * math.exp(-((d1 / 195.0) ** 1.85)),
            106.2 * math.exp(-((d2 / 185.0) ** 1.85)),
        ) + 28.0 * math.exp(-((d0 / 620.0) ** 2))
        n1 = _fbm2(x * 0.0021 + 4.4, z * 0.0021 - 2.6, 701) - 0.5
        n2 = _fbm2(x * 0.0085 - 1.8, z * 0.0085 + 3.7, 702) - 0.5
        n_rib = abs(_fbm2(x * 0.009 + 7.1, z * 0.009 - 5.2, 703) - 0.5)
        se_cordillera = 420.0 * (_sm01(620.0, 2250.0, (x + z) * 0.7071) ** 1.2) * (0.65 + 0.55 * (n1 + 0.5))
        h = 28.0 + dome + se_cordillera + 28.0 * n1 + 5.5 * n2
        h += _sm01(115.0, 175.0, h) * (9.5 * _sm01(0.08, 0.35, n_rib))
        # Level summit granite crown at `(0, 0)` (`r = 9.5 m`, `y = 232.2 m`) for zero-podium `yc1_plinth`!
        d_sum = math.hypot(x, z)
        if d_sum < 22.0:
            sk = 1.0 - _sm01(8.0, 22.0, d_sum)
            h = h * (1.0 - sk) + 232.2 * sk
        # Storm-fed granite gnamma tarn depression at `(58, 18, rx=14, rz=11, level=204.2)` (smooth elliptical water disc in Godot!)
        tr = math.hypot((x - 58.0) / 14.0, (z - 18.0) / 11.0)
        w = -1e9
        if tr < 1.85:
            bowl = (204.2 - 2.4 * (1.0 - tr * tr)) if tr < 1.02 else (204.95 + (tr - 1.02) * 5.8)
            tk = 1.0 - _sm01(1.08, 1.85, tr)
            h = h * (1.0 - tk) + bowl * tk
        sd_t = _poly_dist2(x, z, tor_stream_pts)
        if sd_t < 12.0 and tr > 1.06 and d_sum > 14.0:
            h -= 1.65 * (1.0 - _sm01(2.0, 12.0, sd_t))
        pd_t = _poly_dist2(x, z, tor_path_pts)
        tor_k = _sm01(118.0, 146.0, h)
        if pd_t < 2.4:
            c = _lerp3((0.62, 0.61, 0.62), (0.52, 0.52, 0.54), 0.5 + 0.4 * n2)
        elif tor_k > 0.45:
            # Pale storm-washed granite dome marbled with scarlet & saffron lithophyte cloak bands!
            cloak_band = _fbm2(x * 0.022 + 2.1, z * 0.022 - 1.4, 733)
            if cloak_band > 0.62 and d_sum > 10.5 and tr > 1.12:
                c = _lerp3((0.66, 0.20, 0.16), (0.78, 0.48, 0.14), _sm01(0.62, 0.84, cloak_band))
            else:
                c = _lerp3((0.64, 0.63, 0.61), (0.52, 0.51, 0.50), 0.5 + 0.4 * n2)
        else:
            c = _lerp3((0.18, 0.36, 0.21), (0.28, 0.44, 0.26), 0.5 + 0.4 * n2)
        return h, w, c

    hero_specs = {
        "sh_cove": [
            (92.0, -18.0, -36.0, -96.0, "Cove of the Sister-Cups — Black-Shingle Mouth, Littoral Coconut Strand, Sky-Pond Bluffs & 16 km Battered Isle Horizon"),
            (108.0, 14.0, 66.0, -42.0, "Yonni Spear-Queen Fish-Quay, Canoe-Shed & Myrtle-Smudge Brazier Trailhead"),
        ],
        "sh_canopy": [
            (2.0, -76.0, 12.0, 18.0, "Grafted Canopy Glen — 0.75 g Catenary Root-Hammock Sky-Turf, Bole Drum-Galls, Shroud-Ants & Coal-Seam Ravine"),
            (26.0, -104.0, 24.0, -48.0, "Safe Smudge-Myrtle Dressed-Granite Scout Footpath & Burning Pacification Brazier"),
        ],
        "sh_cloaktor": [
            (-52.0, 42.0, 4.0, 2.0, "Storm-Washed Cloak-Tor (+1,284 m) — Scarlet & Saffron Lithophyte Cloaks, Round Yonni Watch-Plinth & Cloud-Sea Belt"),
            (26.0, -24.0, 58.0, 18.0, "Summit Granite Gnamma Storm-Tarn (+204.2 m) & Cascade Rill Above the Cloud Forest"),
        ],
    }[kind]

    return _write_synth_world_bundle(
        biome, station, out_dir, eval_hw_col, hero_specs,
        "biomes/shroudhills/PLAN.md (Godot-native 0.75 g 3.4x super-epiphyte cloud rainforest, catenary Root-Hammocks, Paired Sister-Cup Cistern Sky-Ponds, cat-sized Shroud-Ant Drum-Galls, Smudge-Myrtle safe trails & treeless Lithophyte Cloak granite tors)",
        half=340.0,
        step=2.0,
        agl=6.0,
        far_half=2304.0,
        far_step=32.0,
    )


def _build_doubledelta_station(biome: dict[str, Any], station: dict[str, Any], out_dir: str) -> dict[str, Any]:
    """Synthesize 2.0 m CoreTerrain (±360 m) + 32.0 m FarTerrain (±2,304 m) for all 5 Double Delta stations (`bioherm`, `bitumen`, `throat`, `bar`, `lip`)."""
    kind = str(station["synthetic"])

    def eval_hw_col(x: float, z: float) -> tuple[float, float, tuple[float, float, float]]:
        n_mac = _fbm2(x * 0.0016, z * 0.0016, 9711) - 0.5
        n_med = _fbm2(x * 0.0075, z * 0.0075, 9739) - 0.5
        n_fin = _fbm2(x * 0.028, z * 0.028, 9767) - 0.5

        if kind == "dd_bioherm":
            # Flat, island-less <+14 m alluvial delta plain: western bay (`x < bay_x`, `w = 0.0 m`, ZERO rock islands),
            # 3 spicule-bound sponge bioherm mounds, 2 braided Riwa-Wata channels with shell/sand levees, & 2 tethered peat-raft ponds!
            bay_x = -168.0 + 28.0 * math.sin(z * 0.012 + 0.5) + 18.0 * n_mac
            bay_d = x - bay_x
            if bay_d < 0.0:
                h = -0.38 - 5.4 * _sm01(0.0, -680.0, bay_d) + 0.35 * n_med
            else:
                h = 0.38 + 4.4 * _sm01(0.0, 520.0, bay_d) + 7.5 * _sm01(520.0, 2250.0, bay_d) + 1.15 * n_mac + 0.38 * n_med + 0.10 * n_fin
            bioherm_k = 0.0
            for mx, mz, mr, mlift in [(-48.0, -62.0, 62.0, 4.6), (112.0, 74.0, 58.0, 4.3), (78.0, -148.0, 50.0, 3.9)]:
                md = math.hypot(x - mx, z - mz)
                if md < mr * 1.55:
                    dome = 1.0 - _sm01(mr * 0.22, mr * 1.55, md)
                    terr = 0.20 * math.sin(md * 0.22) * dome
                    h += mlift * dome + terr + 0.25 * dome * n_fin
                    bioherm_k = max(bioherm_k, dome)
            # 2 meandering golden-silt distributary channels terminating at `bay_x`
            on_land = _sm01(-24.0, 56.0, bay_d)
            w = 0.0 if h < 0.0 else -1e9
            levee_k = 0.0
            for cz0, amp, freq, hw, c_dep in [(-8.0, 32.0, 0.011, 24.0, 3.6), (158.0, 22.0, 0.013, 16.0, 2.9)]:
                cz = cz0 + amp * math.sin(x * freq + 0.4)
                aa = abs(z - cz)
                if aa < hw + 44.0 and bay_d > -36.0:
                    lv = 0.95 * _sm01(0.0, 340.0, max(0.0, bay_d))
                    lev = 1.42 * (1.0 - _sm01(hw + 12.0, hw + 44.0, aa)) * _sm01(hw - 3.0, hw + 11.0, aa)
                    h += lev * on_land
                    if lev > 0.35:
                        levee_k = max(levee_k, lev / 1.42)
                    cut = 1.0 - _sm01(hw - 5.0, hw + 10.0, aa)
                    bed = lv - c_dep * (0.35 + 0.65 * (1.0 - _sm01(hw * 0.2, hw, aa)))
                    h = h * (1.0 - cut) + min(h, bed) * cut
                    if aa < hw + 3.0 and h < lv:
                        w = max(w, lv)
            # 2 slackwater peat-mat ponds (smooth submerged beds so 3D FloatingPeatMatDisc rafts float without 2 m grid teeth!)
            peat_k = 0.0
            for px, pz, pr, plvl in [(168.0, -42.0, 48.0, 1.35), (-22.0, 118.0, 44.0, 1.18)]:
                pd = math.hypot(x - px, z - pz)
                if pd < pr * 1.25:
                    basin = plvl - 1.65 * (1.0 - _sm01(pr * 0.68, pr * 1.12, pd))
                    pk = 1.0 - _sm01(pr * 0.88, pr * 1.25, pd)
                    h = h * (1.0 - pk) + basin * pk
                    if pd < pr * 1.02 and h < plvl:
                        w = max(w, plvl)
            if peat_k > 0.4:
                c = _lerp3((0.22, 0.28, 0.16), (0.32, 0.36, 0.20), 0.5 + 0.4 * n_fin)
            elif bioherm_k > 0.32:
                c = _lerp3((0.62, 0.56, 0.42), (0.74, 0.68, 0.52), bioherm_k * 0.82)
            elif levee_k > 0.35:
                c = _lerp3((0.68, 0.62, 0.48), (0.58, 0.54, 0.42), 0.5 + 0.4 * n_fin)
            else:
                c = _lerp3((0.46, 0.43, 0.32), (0.32, 0.44, 0.26), _sm01(0.4, 3.4, h))
            return h, w, c

        if kind == "dd_bitumen":
            # Compaction-faulted peat & lignite marsh plain (`+2.8..+6.2 m`) incised by 2 V-cut tsunami backwash scour-gullies
            # exposing slate-blue glauconitic clay & black lignite ledges, 3 ria-amber eddy bars, 3 liquid bitumen tar seeps & 2 mires!
            h = 3.6 + 1.8 * _sm01(-650.0, 650.0, x) + 1.45 * n_mac + 0.48 * n_med + 0.12 * n_fin
            w = -1e9
            blue_clay_k = 0.0
            lignite_k = 0.0
            for slp_z, z0_c, amp_c, hw_c, dep_c in [(-0.30, -8.0, 24.0, 22.0, 4.2), (-0.20, -172.0, 18.0, 16.0, 3.5)]:
                cz = slp_z * x + z0_c + amp_c * math.sin(x * 0.014 + 0.7)
                aa = abs(z - cz)
                if aa < hw_c + 36.0:
                    lv = 0.35 * _sm01(-360.0, 360.0, x)
                    if hw_c <= aa < hw_c + 16.0:
                        lk = 1.0 - _sm01(hw_c, hw_c + 16.0, aa)
                        h -= 1.15 * lk
                        lignite_k = max(lignite_k, lk)
                    cut = 1.0 - _sm01(hw_c - 4.0, hw_c + 7.0, aa)
                    bed = lv - dep_c * (0.28 + 0.72 * (1.0 - _sm01(hw_c * 0.18, hw_c, aa))) + 0.22 * n_fin
                    h = h * (1.0 - cut) + bed * cut
                    blue_clay_k = max(blue_clay_k, 1.0 - _sm01(hw_c * 0.35, hw_c * 1.15, aa))
                    if aa < hw_c * 0.42 and h < lv:
                        w = max(w, lv)
            # 3 emergent blue-clay `ria-amber` eddy bars (`+0.48..+0.94 m`)
            amber_k = 0.0
            for ax_p, az_p, ar_p in [(-92.0, 20.0, 32.0), (118.0, -42.0, 30.0), (-196.0, 82.0, 28.0)]:
                ad = math.hypot(x - ax_p, z - az_p)
                if ad < ar_p * 1.25:
                    ak = 1.0 - _sm01(ar_p * 0.32, ar_p * 1.25, ad)
                    bar_h = 0.52 + 0.42 * (1.0 - _sm01(0.0, ar_p, ad)) + 0.12 * n_fin
                    h = h * (1.0 - 0.80 * ak) + bar_h * (0.80 * ak)
                    amber_k = max(amber_k, ak)
                    blue_clay_k = max(blue_clay_k, ak)
                    if w > h - 0.05 and ad < ar_p * 0.88:
                        w = -1e9
            # 2 thixotropic blue-clay quicksand `mires`
            mire_k = 0.0
            for mx_m, mz_m, mr_m in [(-182.0, -28.0, 26.0), (196.0, -128.0, 24.0)]:
                md2 = math.hypot(x - mx_m, z - mz_m)
                if md2 < mr_m * 1.25:
                    mk2 = 1.0 - _sm01(mr_m * 0.35, mr_m * 1.25, md2)
                    h = h * (1.0 - mk2) + (0.28 + 0.06 * n_fin) * mk2
                    mire_k = max(mire_k, mk2)
                    blue_clay_k = max(blue_clay_k, mk2)
            # 3 raised-collar glossy liquid `bitumen` tar-seep pools
            tar_k = 0.0
            for tx, tz, tr_s, rim_h in [(-46.0, -96.0, 22.0, 0.65), (134.0, 82.0, 20.0, 0.55), (-168.0, 152.0, 24.0, 0.68)]:
                td = math.hypot(x - tx, z - tz)
                if td < tr_s * 1.85:
                    base_t = 3.6 + 1.8 * _sm01(-650.0, 650.0, tx)
                    collar = rim_h * math.exp(-(((td - tr_s * 1.08) / (tr_s * 0.28)) ** 2))
                    prof_h = (base_t - 0.55) if td < tr_s * 0.96 else (base_t + collar)
                    tk = 1.0 - _sm01(tr_s * 1.12, tr_s * 1.85, td)
                    h = h * (1.0 - tk) + prof_h * tk
                    tar_k = max(tar_k, 1.0 - _sm01(tr_s * 0.92, tr_s * 1.75, td))
                    if td < tr_s * 0.98 and h < base_t + 0.08:
                        w = base_t + 0.08
            if tar_k > 0.38:
                c = _lerp3((0.12, 0.11, 0.10), (0.06, 0.06, 0.07), min(1.0, tar_k))
            elif lignite_k > 0.42:
                c = _lerp3((0.12, 0.12, 0.13), (0.20, 0.18, 0.16), 0.5 + 0.4 * n_fin)
            elif blue_clay_k > 0.35 or mire_k > 0.35:
                c = _lerp3((0.30, 0.38, 0.46), (0.38, 0.46, 0.52), 0.5 + 0.4 * n_fin)
            else:
                c = _lerp3((0.24, 0.32, 0.19), (0.32, 0.40, 0.23), 0.5 + 0.4 * n_med)
            return h, w, c

        if kind == "dd_throat":
            # Full inner-throat transect inside ±360 m:
            #   - Western delta flats (`x < bluff_x`), tidal sound (`x < -198`, `w = 0.0 m`), Riwa-Wata & Pakma golden rivers
            #   - Organic carbonate bluff foot `bluff_x(z) ~ +28 m` (indented at `z > 145` for Riwa-Wata water-gap!)
            #   - Razor `+38.0 m` trimline -> flattened `+41.3 m` stone slipway bench `(118, -48, r=44)` ->
            #     `+76..+114 m` loess-capped safe `Ria Sound` permanent settlement plateau (`x >= +220 m`)!
            gap_indent = 220.0 * _sm01(120.0, 240.0, z) * (1.0 - _sm01(340.0, 520.0, z))
            bluff_x = 28.0 + 18.0 * math.sin(z * 0.013 - 0.4) + 12.0 * n_mac + gap_indent
            bx_d = x - bluff_x
            sound_x = -198.0 + 24.0 * math.sin(z * 0.011) + 14.0 * n_mac
            w = -1e9
            if bx_d <= 0.0:
                sd_bay = x - sound_x
                if sd_bay < 0.0:
                    h = -0.45 - 5.8 * _sm01(0.0, -520.0, sd_bay) + 0.35 * n_med
                else:
                    h = 0.55 + 3.8 * _sm01(0.0, 230.0, sd_bay) + 1.0 * n_mac + 0.35 * n_med + 0.10 * n_fin
                # 2 sponge bioherm hummocks on the western delta flat
                for mx2, mz2, mr2, ml2 in [(-86.0, -34.0, 46.0, 3.8), (-112.0, 118.0, 44.0, 3.5)]:
                    md3 = math.hypot(x - mx2, z - mz2)
                    if md3 < mr2 * 1.4:
                        h += ml2 * (1.0 - _sm01(mr2 * 0.2, mr2 * 1.4, md3))
            else:
                # Steep bedded limestone bluff rising to `+41.3 m` bench tier (`bx_d ~ 45..135`), then up to `+78..+138 m` loess plateau!
                lower_step = 41.5 * (_sm01(0.0, 52.0, bx_d) ** 0.82)
                upper_step = 42.0 * (_sm01(128.0, 196.0, bx_d) ** 0.88) + 52.0 * (_sm01(220.0, 1850.0, bx_d) ** 1.15)
                h = 1.2 + lower_step + upper_step + 2.4 * n_mac + 0.72 * n_med + 0.16 * n_fin
            # Broad structural `+41.3 m` stone slipway & Sea-Byssus workyard bench (smoothly integrated, zero sharp cliff box!)
            sl_d = math.hypot((x - 118.0) * 0.85, (z + 48.0) * 0.65)
            if sl_d < 86.0 and bx_d > 14.0:
                sl_k = (1.0 - _sm01(28.0, 86.0, sl_d)) * _sm01(14.0, 44.0, bx_d)
                h = h * (1.0 - sl_k) + 41.3 * sl_k
            # Level Ria Sound safe-bluff landmark pads (`>= +78 m`, well above `+65 m`!)
            for px_r, pz_r, pr_r, py_r in [(258.0, -52.0, 58.0, 78.5), (286.0, 48.0, 54.0, 86.0)]:
                rd_r = math.hypot(x - px_r, z - pz_r)
                if rd_r < pr_r * 1.35:
                    rk_r = 1.0 - _sm01(pr_r * 0.55, pr_r * 1.35, rd_r)
                    h = h * (1.0 - rk_r) + py_r * rk_r
            # Riwa-Wata southern throat channel (`z ~ 188 + 22*sin(x*0.009)`) & Pakma channel (`z ~ -132 + 0.24*x` for `x < 22`)
            rw_aa = abs(z - (188.0 + 22.0 * math.sin(x * 0.009)))
            if rw_aa < 42.0:
                rw_lv = 0.85 * _sm01(-198.0, 340.0, x)
                rw_cut = 1.0 - _sm01(24.0, 38.0, rw_aa)
                rw_bed = rw_lv - 4.8 * (0.35 + 0.65 * (1.0 - _sm01(6.0, 26.0, rw_aa)))
                h = h * (1.0 - rw_cut) + min(h, rw_bed) * rw_cut
                if rw_aa < 28.0 and h < rw_lv:
                    w = max(w, rw_lv)
            if x < 26.0:
                pk_aa = abs(z - (-132.0 + 0.22 * x + 16.0 * math.sin(x * 0.015)))
                if pk_aa < 28.0:
                    pk_lv = 0.65 * _sm01(-198.0, 20.0, x)
                    pk_cut = 1.0 - _sm01(14.0, 26.0, pk_aa) * (1.0 - _sm01(8.0, 24.0, x))
                    h = h * (1.0 - pk_cut) + min(h, pk_lv - 3.6) * pk_cut
                    if pk_aa < 17.0 and h < pk_lv:
                        w = max(w, pk_lv)
            if h < 0.0:
                w = max(w, 0.0)
            if sl_d < 38.0:
                c = _lerp3((0.62, 0.59, 0.52), (0.52, 0.50, 0.45), 0.5 + 0.4 * n_fin)
            elif h >= 68.0:
                # Golden-buff loess cap & green Ria Sound tea/citrus safe-bluff plateau
                c = _lerp3((0.28, 0.44, 0.22), (0.64, 0.54, 0.34), 0.35 + 0.3 * n_med)
            elif bx_d > 0.0 and h > 3.5:
                # Cream-white bedded `ria-carbonate-bluff` limestone cliff
                c = _lerp3((0.76, 0.73, 0.65), (0.60, 0.57, 0.50), 0.5 + 0.4 * n_fin)
            else:
                c = _lerp3((0.50, 0.46, 0.34), (0.34, 0.44, 0.26), _sm01(0.4, 4.2, h))
            return h, w, c

        if kind == "dd_bar":
            # Station 4 (`bar`): Outer Surf-Bar & Sea-Byssus Shell-Lag Mouth (`-6.8..+4.6 m`, ZERO rock islands!):
            #   - Open WNW surf (`x < -64`, `w = 0.0 m`)
            #   - Crescentic cobble-and-shell barrier surf-bar (`x in [-56, +64]`, `+1.8..+4.4 m`) breached by Riwa-Wata plume throat (`z ~ -12`)
            #   - Sheltered eastern sea-pen & low-mound sponge lagoon (`x > 68`, `-0.9..+2.8 m`) & `+3.7 m` coconut chenier spit `(168, 92)`!
            bar_cx = 4.0 + 22.0 * math.cos(z * 0.0085)
            bar_u = abs(x - bar_cx)
            ocean_drop = -7.2 * _sm01(-48.0, -420.0, x - bar_cx)
            east_flat = 1.45 * _sm01(48.0, 260.0, x - bar_cx) + 4.5 * _sm01(420.0, 2100.0, x)
            bar_ridge = 4.15 * math.exp(-((bar_u / 46.0) ** 1.8))
            h = -0.35 + ocean_drop + bar_ridge + east_flat + 0.65 * n_mac + 0.28 * n_med + 0.08 * n_fin
            # Riwa-Wata golden silt-plume inlet breach through the surf-bar (`z ~ -12 + 16*sin(x*0.015)`)
            inlet_aa = abs(z - (-12.0 + 16.0 * math.sin(x * 0.015)))
            if inlet_aa < 52.0:
                ik = 1.0 - _sm01(24.0, 52.0, inlet_aa)
                inlet_bed = -3.6 * (0.4 + 0.6 * (1.0 - _sm01(6.0, 26.0, inlet_aa)))
                h = h * (1.0 - ik) + inlet_bed * ik
            # Sheltered eastern sea-pen tidal gut (`(124, -84, rx=68, rz=46)`)
            gut_d = math.hypot((x - 124.0) / 68.0, (z + 84.0) / 46.0)
            if gut_d < 1.25:
                gk = 1.0 - _sm01(0.65, 1.25, gut_d)
                h = h * (1.0 - gk) + (-1.15 + 0.15 * n_fin) * gk
            # Drift-sown coconut & pandan shell-chenier spit at `(168, 92, rx=62, rz=34)` (`+3.75 m`)
            spit_d = math.hypot((x - 168.0) / 62.0, (z - 92.0) / 34.0)
            if spit_d < 1.30:
                sk = 1.0 - _sm01(0.45, 1.30, spit_d)
                h = max(h, 0.5 + 3.35 * sk + 0.12 * n_fin)
            w = 0.0 if h < 0.0 else -1e9
            if spit_d < 0.95 or (bar_u < 42.0 and h > 0.6):
                # Sun-bleached shell-and-cobble Sea-Byssus lag crest
                c = _lerp3((0.72, 0.67, 0.54), (0.58, 0.54, 0.44), 0.5 + 0.4 * n_fin)
            else:
                c = _lerp3((0.48, 0.45, 0.34), (0.34, 0.44, 0.28), _sm01(-0.5, 2.6, h))
            return h, w, c

        # Station 5 (`dd_lip`): Western Serpentinite Fault-Lip Contact Cove (`px 512, 160`):
        #   - NNE fault-line tidal channel `x_chan(z) = -18 + 0.12*z + 14*sin(z*0.014)` (`hw = 52 m`, bed `-5.4 m`, `w = 0.0 m`)
        #   - West Bank (`x < x_chan - 52`): Waxy dark-green `serpentinite` & brick-red `Ni=180` laterite fault scarp (`+2..+36 m`,
        #     climbing to `+52.5 m` Shore-Kin `sk_byssus_court` safe bench at `(-258, -74, r=32)` and `+98 m` in west FarTerrain)
        #   - East Bank (`x > x_chan + 52`): Flat `< +4.8 m` island-less Double Delta sponge/sea-pen silt spit (`ultramafic = 0`)!
        x_chan = -18.0 + 0.12 * z + 14.0 * math.sin(z * 0.014)
        dx_c = x - x_chan
        w = -1e9
        if abs(dx_c) <= 56.0:
            u_ch = abs(dx_c) / 56.0
            h = -5.4 * (1.0 - u_ch * u_ch) + 0.35 * n_med
        elif dx_c < -56.0:
            # West Arch ultramafic serpentinite & nickel-laterite fault lip (broad natural +50..+64 m cuesta ridge, zero cupcake mound!)
            uw = -(dx_c + 56.0)
            h = 0.4 + 32.0 * (_sm01(0.0, 125.0, uw) ** 0.86) + 24.0 * (_sm01(105.0, 225.0, uw) ** 0.92) + 62.0 * (_sm01(240.0, 2100.0, uw) ** 1.15)
            h += 2.6 * n_mac + 0.82 * n_med + 0.18 * n_fin
            # Gently graded `+52.5 m` Shore-Kin `sk_byssus_court` ridge saddle at `(-258, -74)`
            sb_d = math.hypot((x + 258.0) * 0.75, (z + 74.0) * 0.55)
            if sb_d < 85.0:
                sb_k = 1.0 - _sm01(26.0, 85.0, sb_d)
                h = h * (1.0 - sb_k) + 52.5 * sb_k
        else:
            # East Double Delta flat sedimentary sponge-and-sea-pen spit (`< +4.8 m` in core, ZERO rock islands!)
            ue = dx_c - 56.0
            h = 0.25 + 2.4 * _sm01(0.0, 185.0, ue) + 5.5 * _sm01(340.0, 2100.0, ue) + 0.75 * n_mac + 0.28 * n_med + 0.08 * n_fin
            for mx3, mz3, mr3, ml3 in [(108.0, -42.0, 52.0, 3.4), (146.0, 96.0, 48.0, 3.1)]:
                md4 = math.hypot(x - mx3, z - mz3)
                if md4 < mr3 * 1.45:
                    h += ml3 * (1.0 - _sm01(mr3 * 0.22, mr3 * 1.45, md4))
            # Shallow tidal sea-pen embayment on east spit (`(92, 28, r=38)`)
            emb_d = math.hypot(x - 92.0, z - 28.0)
            if emb_d < 42.0:
                ek = 1.0 - _sm01(18.0, 42.0, emb_d)
                h = h * (1.0 - ek) + (-0.85 + 0.12 * n_fin) * ek
        if h < 0.0:
            w = 0.0
        if dx_c < -52.0:
            # Waxy green-black serpentinite coast rising into brick-red Ni=180 laterite cap!
            lat_k = _sm01(12.0, 28.0, h)
            c = _lerp3((0.14, 0.27, 0.22), (0.50, 0.22, 0.16), lat_k * (0.65 + 0.3 * (n_med + 0.5)))
        else:
            c = _lerp3((0.46, 0.44, 0.34), (0.64, 0.58, 0.44), _sm01(0.2, 3.8, h))
        return h, w, c

    hero_specs = {
        "dd_bioherm": [
            (-116.0, -18.0, -34.0, -54.0, "Outer-Mid Sponge-Bioherm Flats — Fluted Chimney-Sponges, Golden Riwa-Wata Braids, Sea-Pens & Ephemeral Racks"),
            (108.0, -68.0, 168.0, -42.0, "Tethered Floating Peat-Mat Pond — Helical-Rhizome Bamboo-Rice Rafts, Tether-Pads & Stilt Amber-Skimmers"),
        ],
        "dd_bitumen": [
            (-136.0, -24.0, -54.0, -48.0, "Blue-Clay Ria-Amber Scour-Gully & Glossy Bitumen Tar-Seep — Glauconite Bars, Lignite Ledges & Tar-Striders"),
            (-132.0, 24.0, -182.0, -28.0, "Thixotropic Glauconite Quicksand Mire & Portable Bamboo Amber-Sluice"),
        ],
        "dd_throat": [
            (-54.0, -58.0, 138.0, -48.0, "Ria Sound Inner Bluff Gate — Golden Delta Convergence, Razor +38.0 m Trimline, +41.3 m Slipway & Safe Bluff"),
            (196.0, -86.0, 266.0, -18.0, "Safe +78..+86 m Loess-Capped Ria Sound Bluff — Water-Gate, Spiral Beacon & Tea/Citrus Terraces"),
        ],
        "dd_bar": [
            (-32.0, 48.0, 18.0, -12.0, "Outer Surf-Bar & Plume Mouth — Golden Riwa-Wata Silt Front Meeting Emerald Surf Over Sea-Byssus Shell Bars"),
            (106.0, 46.0, 164.0, 88.0, "Drift-Sown Coconut & Pandan Shell-Chenier Spit Above Sheltered Sea-Pen Lagoon"),
        ],
        "dd_lip": [
            (62.0, -96.0, -42.0, -18.0, "Western Serpentinite Fault-Lip Contact — Green/Red Ultramafic Scarp Facing Flat Sedimentary Sponge Spit"),
            (-192.0, -42.0, -258.0, -74.0, "West Ultramafic Scarp (+25 m Araucaria, Teal-Sap Pycnandra & +52.5 m Tsunami-Safe Shore-Kin Byssus-Court)"),
        ],
    }[kind]

    return _write_synth_world_bundle(
        biome, station, out_dir, eval_hw_col, hero_specs,
        "biomes/doubledelta/PLAN.md & CROOK-RIA-DECISIONS.md §2.1 (Godot-native flat <+25 m hydro-elastic sponge-bioherm & sea-pen delta, blue-clay ria-amber scours & bitumen seeps, +38 m Ria Sound trimline/bluff, outer surf-bar & western serpentinite fault-lip contact)",
        half=360.0,
        step=2.0,
        agl=6.5,
        far_half=2304.0,
        far_step=32.0,
    )


def _sp_dike_sd(x: float, z: float, cx: float, cz: float, strike: float, hw: float) -> float:
    """Strike-aligned purple-red rhyolite porphyry dike signed distance matching `HOLLOW_PHYS.porphyryDikeAt`."""
    wob = (_fbm2(x * 0.008, z * 0.008, 7411) - 0.5) * 7.5
    dx, dz = x - cx, z - cz
    perp = -dx * math.sin(strike) + dz * math.cos(strike) + wob
    return abs(perp) - max(4.0, hw)


def _sp_ecocide_scar(x: float, z: float, cx: float, cz: float, ang: float, hw: float, hl: float = 220.0) -> tuple[float, float]:
    """412-year Ancient defoliant Bleach-Scar caliche hardpan & strangler-front masks matching `HOLLOW_PHYS.ecocideScarAt`."""
    dx, dz = x - cx, z - cz
    along = dx * math.cos(ang) + dz * math.sin(ang)
    perp = -dx * math.sin(ang) + dz * math.cos(ang)
    abs_d, abs_l = abs(perp), abs(along)
    len_mask = _sm01(hl * 1.08, hl * 0.78, abs_l)
    hardpan = max(0.0, min(1.0, _sm01(hw * 1.04, hw * 0.58, abs_d) * len_mask))
    edge_dist = abs(abs_d - hw * 0.88) if abs_l <= hl * 0.96 else math.hypot(max(0.0, abs_d - hw * 0.88), abs_l - hl * 0.92)
    front = max(0.0, min(1.0, (1.0 - _sm01(0.0, hw * 0.32, edge_dist)) * _sm01(hl * 1.18, hl * 0.82, abs_l)))
    return hardpan, front


def _build_springhollows_station(biome: dict[str, Any], station: dict[str, Any], out_dir: str) -> dict[str, Any]:
    """Synthesize 2.0 m CoreTerrain (±360 m) + 32.0 m FarTerrain (±2,304 m) for all 5 Springhollows stations
    (`spring`, `shutin`, `fenestre`, `glade`, `porphyryrelict`) matching `45-host-stage.js` & `89w-host-water.js`."""
    kind = str(station["synthetic"])

    def _flatten_res(h: float, x: float, z: float, rx: float, rz: float, rr: float, target_y: float, n_s: float) -> float:
        d = math.hypot(x - rx, z - rz)
        if d < rr * 1.36:
            k = _sm01(rr * 1.34, rr * 0.72, d)
            return h * (1.0 - k) + (target_y + 0.30 * n_s) * k
        return h

    def eval_hw_col(x: float, z: float) -> tuple[float, float, tuple[float, float, float]]:
        n_mac = _fbm2(x * 0.0016, z * 0.0016, 7490) - 0.5
        n_med = _fbm2(x * 0.0085, z * 0.0085, 7419) - 0.5
        n_fin = _fbm2(x * 0.028, z * 0.028, 7433) - 0.5
        d_rad = math.hypot(x, z)
        far_lift = 38.0 * _sm01(760.0, 2300.0, d_rad) + 22.0 * n_mac * _sm01(480.0, 1400.0, d_rad)

        if kind == "sp_spring":
            # Station 1: Cav Ozarks Mammoth-Spring Resurgence (`+996.2 m`, 1.41 atm):
            #   - West (`x < -88`): +26..+95 m tiered cherty-dolomite palisade, recessed at `(-148, 0, rx=42, rz=28)`
            #     so the 3D Dolomite Resurgence Arch & Palisade Roof Vault spans cleanly over a true walk-in `-5.8 m` dark hall!
            #   - `(-36, 0, rx=52, rz=26)`: `-6.2 m` artesian boil basin (`w = +0.14 m`) stepping `+0.10 m` into meandering
            #     bald-cypress & water-tupelo gallery hollow (`x = -18..+2304`, `w = +0.04 -> -2.81 m`)
            #   - Red-porphyry riffle sill at `(195, 18, strike=1.12, hw=26)` & High-Ria Springworks reserve `(88, -78, r=42, y=8.8)`!
            u_run = max(0.0, min(1.0, (x - 16.0) / 430.0))
            z_meander = 18.0 * math.sin(u_run * 4.6) + (34.0 * math.sin(max(0.0, x - 446.0) * 0.0045) if x > 446.0 else 0.0)
            dz = abs(z - (z_meander if x > 16.0 else 0.0) + 5.0 * n_med * _sm01(6.0, 36.0, abs(x - 14.0)))
            sd_dike = _sp_dike_sd(x, z, 195.0, 18.0, 1.12, 26.0)
            porph_k = _sm01(14.0, -10.0, sd_dike)
            w = -1e9

            if x < -88.0:
                rise = _sm01(-86.0, -220.0, x)
                steps = 3.2 * math.sin(rise * 14.0) * _sm01(0.05, 0.25, rise)
                h = 26.0 + 68.0 * (rise ** 0.82) + steps + 14.0 * _sm01(32.0, 160.0, dz) + 3.6 * n_med + far_lift
                # Recess the walk-in resurgence throat & dark hall `(-186..-86, |z| < 28)` under the 3D Dolomite Arch Roof!
                d_hall = math.hypot((x + 136.0) / 52.0, z / 27.0)
                if d_hall < 1.18:
                    hk = 1.0 - _sm01(0.76, 1.16, d_hall)
                    # Subterranean stream/sump center (`|z| < 14 -> -5.8 m`) flanked by walkable `+0.6..+1.8 m` cave-onyx ledges (`|z| ~ 16..24`)
                    ledge_y = -5.9 + 7.2 * _sm01(11.0, 19.0, abs(z)) + 0.35 * n_fin
                    h = h * (1.0 - hk) + ledge_y * hk
            else:
                d_boil = math.hypot((x + 36.0) / 54.0, z / 27.0)
                in_boil = _sm01(1.22, 0.68, d_boil)
                boil_bed = -6.2 + 1.1 * n_fin
                u_ch = max(0.0, (x - 10.0) / 436.0)
                run_wy = 0.135 - 2.95 * min(1.0, u_ch) - max(0.0, x - 446.0) * 0.0028
                in_run = _sm01(31.0, 15.0, dz) if x > -24.0 else 0.0
                bench_y = run_wy + 0.65 + 14.5 * _sm01(26.0, 115.0, dz) + 36.0 * _sm01(110.0, 360.0, dz) + 2.8 * n_med + far_lift
                chan_bed = run_wy - 1.48 + 0.22 * n_fin
                h = bench_y * (1.0 - in_run) + chan_bed * in_run
                h = h * (1.0 - in_boil) + boil_bed * in_boil
                if sd_dike < 18.0:
                    sill = _sm01(18.0, -12.0, sd_dike) * (1.0 - in_run * 0.86)
                    h += 6.8 * sill + 1.3 * sill * n_fin

            h = _flatten_res(h, x, z, 88.0, -78.0, 42.0, 8.8, n_fin)
            h += 0.48 * n_fin * (1.0 - _sm01(26.0, 12.0, dz) * 0.8)

            # Water level: +0.14 m sapphire boil & resurgence sump (`x in [-186..+16]`) stepping to cypress run
            # (extend `w` slightly under rising banks `h < wy + 0.22` so shoreline intersects terrain smoothly with 0 grid steps!)
            if x >= -186.0 and x <= 16.0 and (math.hypot((x + 36.0) / 52.0, z / 26.0) < 1.32 or (x < -80.0 and abs(z) < 21.0)):
                if h < 0.36:
                    w = 0.14
            elif x > 8.0 and dz < 35.0:
                u_w = max(0.0, (x - 16.0) / 430.0)
                wy = 0.04 - 2.85 * min(1.0, u_w) - max(0.0, x - 446.0) * 0.0028
                if h < wy + 0.22:
                    w = wy

            if porph_k > 0.38:
                c = _lerp3((0.46, 0.22, 0.26), (0.56, 0.28, 0.32), 0.5 + 0.4 * n_fin)
            elif x < -86.0 and h > 16.0:
                bed_b = 0.5 + 0.5 * math.sin(h * 0.42 + n_med * 1.4)
                c = _lerp3((0.72, 0.69, 0.61), (0.82, 0.79, 0.70), bed_b)
            elif w > h - 0.35:
                c = _lerp3((0.18, 0.28, 0.24), (0.28, 0.38, 0.28), 0.5 + 0.4 * n_fin)
            else:
                c = _lerp3((0.20, 0.36, 0.19), (0.30, 0.44, 0.24), 0.5 + 0.4 * n_med)
            return h, w, c

        if kind == "sp_shutin":
            # Station 2: Tlila-Wada Purple-Red Rhyolite Porphyry Shut-In Gorge (`+1,480.0 m`, 1.33 atm, strictly zero glow):
            #   - Strike-aligned red-porphyry dike `(0, 0, strike=1.18, hw=64)` pinching 84 m upper calm dolomite reach (`+6.25 m`)
            #     into 18.4 m supercritical whitewater chute (`+6.24 -> +0.20 m`) and lower plunge pool (`+0.20 m`)!
            sd_dike = _sp_dike_sd(x, z, 0.0, 0.0, 1.18, 64.0)
            dike_lift = _sm01(24.0, -22.0, sd_dike)
            if x < -66.0:
                z_riv = 6.0 * math.sin((x + 66.0) * 0.012)
            elif x <= 76.0:
                z_riv = 7.2 * math.sin(max(0.0, min(1.0, (x + 66.0) / 142.0)) * math.tau)
            else:
                z_riv = 5.0 * math.sin((x - 76.0) * 0.012)
            dz = abs(z - z_riv)
            half_chan = 42.0 + (9.2 - 42.0) * dike_lift
            wall_start = half_chan + 2.0
            wall_top = 135.0 + (56.0 - 135.0) * dike_lift
            u_chute = max(0.0, min(1.0, (x + 56.0) / 118.0))
            if x < -56.0:
                water_ref = 6.25
            elif x <= 62.0:
                water_ref = 6.24 - 6.03 * (u_chute * u_chute * (3.0 - 2.0 * u_chute))
            else:
                water_ref = 0.20
            bed_depth = 2.9 + (1.85 - 2.9) * dike_lift
            bed_y = water_ref - bed_depth + 0.30 * dike_lift * math.sin(x * 0.22 + z * 0.18)
            shoulder = (
                water_ref + 2.2
                + (18.0 + 30.0 * dike_lift) * _sm01(wall_start, wall_top, dz)
                + 28.0 * _sm01(wall_top, 360.0, dz)
                + far_lift
            )
            in_chan = _sm01(half_chan + 7.5, half_chan - 2.0, dz)
            h = shoulder * (1.0 - in_chan) + bed_y * in_chan
            if dike_lift > 0.20 and dz > wall_start + 8.0:
                h += 5.2 * dike_lift * max(0.0, n_med) + 1.6 * dike_lift * n_fin
            terr_k = 0.0
            for tx, tz, tr in [(-155.0, 112.0, 56.0), (-145.0, -118.0, 52.0)]:
                td = math.hypot(x - tx, z - tz)
                if td < tr * 1.25:
                    step_b = 18.5 + math.floor(max(0.0, min(2.0, (td / tr) * 3.0))) * 3.2
                    tk = _sm01(tr * 1.20, tr * 0.75, td) * 0.82
                    h = h * (1.0 - tk) + step_b * tk
                    terr_k = max(terr_k, tk)
            h = _flatten_res(h, x, z, 8.0, -108.0, 48.0, 17.5, n_fin)
            h += 0.62 * n_fin
            w = water_ref if (dz < half_chan + 14.0 and h < water_ref + 0.25) else -1e9

            if dike_lift > 0.35:
                c = _lerp3((0.46, 0.21, 0.26), (0.58, 0.29, 0.33), 0.5 + 0.4 * n_fin)
            elif terr_k > 0.35:
                c = _lerp3((0.46, 0.40, 0.28), (0.36, 0.46, 0.24), 0.5 + 0.4 * n_fin)
            else:
                c = _lerp3((0.22, 0.38, 0.21), (0.64, 0.62, 0.55), _sm01(22.0, 48.0, h) * 0.45)
            return h, w, c

        if kind == "sp_fenestre":
            # Station 3: Sinkhole Fern-Fenestre & Cathedral of the Red Porphyry Vein (`+1,257.2 m`, 1.37 atm):
            #   - Rolling `+5.5..+26 m` chinkapin-oak dolomite plateau + east red-porphyry dike `(54, 8, strike=0.46, hw=28)`
            #   - Walk-in `-26.0 m` MVT crystal hall centered at `(18, 16, rx=54, rz=42)` + `-24.85 m` sapphire sump `(30, 22, rx=21, rz=16)`
            #     + SW walk-in breccia approach ramp `(-46, -38) -> (0, 0)` recessed into `CoreTerrain`, while a walkable 3D
            #     Dolomite Plateau Roof Cap closes the plateau surface everywhere EXCEPT the 18 m skylight hole at `(0, 0)` & SW stair throat!
            sd_dike = _sp_dike_sd(x, z, 54.0, 8.0, 0.46, 28.0)
            dike_rib = _sm01(20.0, -14.0, sd_dike)
            plat_h = 6.2 + 9.5 * _sm01(45.0, 260.0, d_rad) + 11.0 * dike_rib + 3.6 * n_med + far_lift
            r_sink = math.hypot(x, z)
            if r_sink < 46.0:
                plat_h = plat_h * (1.0 - _sm01(46.0, 16.0, r_sink)) + 2.6 * _sm01(46.0, 16.0, r_sink)

            # Carve underground MVT Cathedral basin `(18, 16, rx=54, rz=42)` & SW walk-in breccia ramp `(-48, -40) -> (4, 4)`
            d_hall = math.hypot((x - 18.0) / 54.0, (z - 16.0) / 42.0)
            d_sky = r_sink / 11.5
            cav_k = max(1.0 - _sm01(0.76, 1.06, d_hall), 1.0 - _sm01(0.75, 1.15, d_sky))
            hall_flr = -25.4 + 1.4 * n_med + 0.35 * n_fin
            # Deepen sapphire sump bowl around `(30, 22, rx=21, rz=16)` to `-27.2 m` (water at `-24.85 m`)
            d_sump = math.hypot((x - 30.0) / 21.0, (z - 22.0) / 16.0)
            if d_sump < 1.15:
                sk = 1.0 - _sm01(0.68, 1.12, d_sump)
                hall_flr = hall_flr * (1.0 - sk) + (-27.2 + 0.25 * n_fin) * sk
            # Walk-in SW breccia collapse ramp descending from `(-52, -44)` (`+4.2 m`) down into `(-4, -4)` (`-24.2 m`)
            ramp_pts = [(-54.0, -46.0), (-26.0, -22.0), (-2.0, -2.0)]
            rd = _poly_dist2(x, z, ramp_pts)
            ramp_u = max(0.0, min(1.0, ((x + 54.0) * 52.0 + (z + 46.0) * 44.0) / (52.0 * 52.0 + 44.0 * 44.0)))
            ramp_k = (1.0 - _sm01(6.5, 13.5, rd)) * _sm01(-0.05, 0.08, ramp_u) * (1.0 - _sm01(0.95, 1.12, ramp_u))
            ramp_y = 4.2 + (-24.6 - 4.2) * (ramp_u ** 1.08) + 0.35 * math.sin(ramp_u * 26.0)

            h = plat_h
            if cav_k > 0.01:
                h = h * (1.0 - cav_k) + hall_flr * cav_k
            if ramp_k > 0.02:
                h = min(h, plat_h * (1.0 - ramp_k) + ramp_y * ramp_k)

            h = _flatten_res(h, x, z, -118.0, -96.0, 38.0, 11.5, n_fin)
            h += 0.45 * n_fin
            w = -24.85 if (d_sump < 1.28 and h < -24.62) else -1e9

            if h < -6.0:
                if dike_rib > 0.32:
                    c = _lerp3((0.44, 0.20, 0.26), (0.58, 0.68, 0.78), 0.35 + 0.3 * n_fin)
                else:
                    c = _lerp3((0.58, 0.54, 0.46), (0.76, 0.72, 0.62), 0.5 + 0.4 * n_fin)
            elif dike_rib > 0.38:
                c = _lerp3((0.48, 0.22, 0.27), (0.58, 0.30, 0.34), 0.5 + 0.4 * n_fin)
            else:
                c = _lerp3((0.22, 0.38, 0.20), (0.32, 0.46, 0.25), 0.5 + 0.4 * n_med)
            return h, w, c

        if kind == "sp_glade":
            # Station 4: Cherty-Dolomite & Red-Porphyry Glade, Saffron Terraces, Onyx Kipuka Bridge & Bleach-Scar (`+1,106.8 m`, 1.39 atm):
            sd_dike = _sp_dike_sd(x, z, 68.0, -42.0, 0.54, 48.0)
            dike_dome = _sm01(28.0, -24.0, sd_dike) * _sm01(260.0, 60.0, math.hypot(x - 68.0, z + 42.0))
            h = 7.0 + 18.5 * dike_dome + 14.0 * _sm01(90.0, 340.0, d_rad) + 3.4 * n_med + far_lift
            terr_k = 0.0
            for tx, tz, tr in [(18.0, 96.0, 62.0), (92.0, 78.0, 54.0)]:
                td = math.hypot(x - tx, z - tz)
                if td < tr * 1.25:
                    step_y = 10.5 + math.floor(max(0.0, min(2.0, (1.0 - td / tr) * 3.0))) * 2.6
                    tk = _sm01(tr * 1.22, tr * 0.76, td) * 0.86
                    h = h * (1.0 - tk) + step_y * tk
                    terr_k = max(terr_k, tk)
            hardpan, strangler_front = _sp_ecocide_scar(x, z, -148.0, 112.0, -0.52, 58.0, 220.0)
            if hardpan > 0.05:
                hk2 = hardpan * 0.78
                h = h * (1.0 - hk2) + (11.2 + 0.22 * n_fin) * hk2
            # Recess Onyx Kipuka hollow & cavern `(-38, -36)` -> `(-38, -8, rx=34, rz=30)` to `-14.5 m` (sump at `-13.85 m`)!
            r_kip = math.hypot(x + 38.0, z + 36.0)
            if r_kip < 38.0:
                fk = _sm01(38.0, 15.0, r_kip)
                h = h * (1.0 - fk) + 3.4 * fk
            d_onyx = max(
                1.0 - _sm01(0.74, 1.06, math.hypot((x + 38.0) / 34.0, (z + 12.0) / 30.0)),
                1.0 - _sm01(8.0, 13.5, r_kip),
            )
            onyx_flr = -14.4 + 0.9 * n_med + 0.25 * n_fin
            d_sump_g = math.hypot((x + 38.0) / 14.5, (z + 6.0) / 12.5)
            if d_sump_g < 1.15:
                sgk = 1.0 - _sm01(0.68, 1.12, d_sump_g)
                onyx_flr = onyx_flr * (1.0 - sgk) + (-15.6 + 0.20 * n_fin) * sgk
            if d_onyx > 0.01:
                h = h * (1.0 - d_onyx) + onyx_flr * d_onyx

            h = _flatten_res(h, x, z, 156.0, -138.0, 56.0, 14.0, n_fin)
            h += 0.48 * n_fin
            w = -13.85 if (d_sump_g < 1.28 and h < -13.62) else -1e9

            if hardpan > 0.36:
                # Chemically stripped bone-white caliche Bleach-Scar hardpan!
                c = _lerp3((0.76, 0.75, 0.70), (0.86, 0.85, 0.80), 0.5 + 0.4 * n_fin)
            elif strangler_front > 0.38:
                c = _lerp3((0.46, 0.28, 0.24), (0.32, 0.42, 0.22), 0.5 + 0.4 * n_fin)
            elif h < -3.5:
                c = _lerp3((0.64, 0.58, 0.46), (0.78, 0.72, 0.60), 0.5 + 0.4 * n_fin)
            elif dike_dome > 0.30:
                c = _lerp3((0.48, 0.22, 0.27), (0.64, 0.48, 0.46), 0.35 + 0.35 * n_fin)
            elif terr_k > 0.35:
                c = _lerp3((0.46, 0.40, 0.27), (0.36, 0.46, 0.24), 0.5 + 0.4 * n_fin)
            else:
                c = _lerp3((0.23, 0.39, 0.21), (0.68, 0.66, 0.58), _sm01(0.35, 0.85, n_med + 0.5) * 0.28)
            return h, w, c

        # `sp_porphyryrelict`: Station 5: High Red-Porphyry Carnelian Sky-Island (`+2,570.2 m`, 1.16 atm, zero glow):
        sd_dike = _sp_dike_sd(x, z, 12.0, 8.0, 0.62, 66.0)
        r_knob = math.hypot((x - 12.0) * 0.82, (z - 8.0) * 0.95)
        knob_dome = _sm01(28.0, -26.0, sd_dike) * (_sm01(148.0, 18.0, r_knob) ** 1.15)
        h = 4.2 + 31.5 * knob_dome + 12.5 * _sm01(125.0, 360.0, d_rad) + 2.8 * n_med + far_lift
        if knob_dome > 0.25:
            h += 3.6 * knob_dome * max(0.0, n_fin + 0.15)
        # Inert `ecof_mist_pylon` hollow bench around `(-62, 24)`
        d_pylon = math.hypot(x + 62.0, z - 24.0)
        if d_pylon < 32.0:
            pk = _sm01(32.0, 12.0, d_pylon) * 0.84
            h = h * (1.0 - pk) + (4.4 + 0.18 * n_fin) * pk
        # Dolomite-contact spring tarn at `(-88, -24, rx=15.5, rz=14.5, w=+1.85 m)`
        d_tarn = math.hypot((x + 88.0) / 15.5, (z + 24.0) / 14.5)
        if d_tarn < 1.30:
            tk2 = _sm01(1.26, 0.62, d_tarn)
            h = h * (1.0 - tk2) + (0.35 + 0.15 * n_fin) * tk2
        terr_k2 = 0.0
        for tx, tz, tr in [(-132.0, 98.0, 52.0)]:
            td = math.hypot(x - tx, z - tz)
            if td < tr * 1.25:
                step_y2 = 9.5 + math.floor(max(0.0, min(2.0, (1.0 - td / tr) * 3.0))) * 2.4
                tk3 = _sm01(tr * 1.22, tr * 0.76, td) * 0.84
                h = h * (1.0 - tk3) + step_y2 * tk3
                terr_k2 = max(terr_k2, tk3)
        h = _flatten_res(h, x, z, -124.0, -104.0, 42.0, 8.6, n_fin)
        h += 0.48 * n_fin
        w = 1.85 if (d_tarn < 1.28 and h < 2.08) else -1e9

        if knob_dome > 0.35 and h > 15.5:
            # Ruby-crimson Carnelian Erythrophyll crown over purple-red rhyolite porphyry!
            c = _lerp3((0.48, 0.20, 0.25), (0.66, 0.18, 0.24), _sm01(15.5, 26.0, h) * 0.72)
        elif _sm01(18.0, -12.0, sd_dike) > 0.35:
            c = _lerp3((0.45, 0.22, 0.27), (0.55, 0.29, 0.33), 0.5 + 0.4 * n_fin)
        elif terr_k2 > 0.35:
            c = _lerp3((0.46, 0.40, 0.28), (0.34, 0.44, 0.24), 0.5 + 0.4 * n_fin)
        else:
            c = _lerp3((0.20, 0.36, 0.19), (0.30, 0.45, 0.24), 0.5 + 0.4 * n_med)
        return h, w, c

    hero_specs = {
        "sp_spring": [
            (28.0, -34.0, -68.0, 0.0, "Cav Ozarks Resurgence — 24 m Dolomite Cave Arch, Cobalt-Sapphire Boil, Bald-Cypress Hollow & Gauge Stela"),
            (54.0, -48.0, 88.0, -78.0, "High-Ria Spring Castellum, Karst Thermae & Bald-Cypress Skiff Landing"),
        ],
        "sp_shutin": [
            (-52.0, -42.0, 12.0, 2.0, "Tlila-Wada Purple-Red Porphyry Shut-In — Supercritical Whitewater Chute, Spheroidal Tors & Porphyry Pines"),
            (-26.0, -68.0, 8.0, -108.0, "High-Ria Counterweight Boat-Lift Bypass Hall, Wharf & Dry-Stone Saffron Benches"),
        ],
        "sp_fenestre": [
            (-26.0, -24.0, 14.0, 12.0, "18 m Sinkhole Fern-Fenestre Skylight — Sunbeam Cone Piercing Into the -26 m Celestine & Cave-Onyx Cathedral"),
            (-82.0, -64.0, -118.0, -96.0, "High-Ria Calamine-Zinc Foundry & Optical Celestine Lapidary Shophouse"),
        ],
        "sp_glade": [
            (-16.0, -54.0, -38.0, -28.0, "Onyx Kipuka & 15.5 m Arched Chert-Breccia Natural Bridge Below the Red-Porphyry Pine Glade"),
            (-88.0, 62.0, -148.0, 112.0, "412-Year Ancient Defoliant Caliche Bleach-Scar & Active Stranglervine Pioneer Front"),
        ],
        "sp_porphyryrelict": [
            (-48.0, -36.0, 12.0, 8.0, "High Red-Porphyry Sky-Island (+2,570 m) — Crimson Carnelian Erythrophyll Crown Above Dolomite Oak Hollows"),
            (-36.0, -8.0, -68.0, 14.0, "Inert Ancient Defoliant Mist-Pylon & Dolomite-Contact Sapphire Spring Tarn"),
        ],
    }[kind]

    return _write_synth_world_bundle(
        biome, station, out_dir, eval_hw_col, hero_specs,
        "biomes/springhollows/PLAN.md (Godot-native cherty-dolomite & purple-red rhyolite-porphyry karst plateau: 26 m3/s mammoth-spring resurgence arch & cypress hollow, Tlila-Wada whitewater shut-in & boat-lift, 18 m sinkhole skylight & 14 m MVT celestine cathedral, saffron terraces, 412-yr Bleach-Scar & +2,570 m Carnelian porphyry sky-island)",
        half=360.0,
        step=2.0,
        agl=7.0,
        far_half=2304.0,
        far_step=32.0,
    )


async def _export_page_group(
    browser: Any,
    port: int,
    page_rel: str,
    jobs: list[tuple[dict[str, Any], dict[str, Any], str]],
) -> list[tuple[str, str, dict[str, Any]]]:
    """Open `page_rel` once and export one or more station boxes from it."""
    t0 = time.time()
    html_abs = os.path.join(ROOT, page_rel)
    pg, errs, ready = await harness.open_page(
        browser, html_abs, port, size="960x600", root=ROOT, init=[harness.STAGE_HOOK]
    )
    results: list[tuple[str, str, dict[str, Any]]] = []
    try:
        if not ready:
            raise RuntimeError(f"{page_rel}: page never set window._ready (errs={errs[:2]})")
        try:
            await pg.wait_for_function("!window._texPending", timeout=180000)
        except Exception as exc:
            raise RuntimeError(f"{page_rel}: _texPending timeout ({exc})") from exc
        await harness.inject_export(pg)
        await pg.wait_for_timeout(900)
        host_all = any(str(st.get("host_export", "")) == "all" for _b, st, _o in jobs)
        patch_info = await pg.evaluate(PRE_EXPORT_PATCH_JS, {"hostAll": host_all})
        if patch_info and (patch_info.get("hostMeshes") or patch_info.get("groundBaked")):
            print(f"  [PATCH] {page_rel}: hostMeshes={patch_info.get('hostMeshes')} groundBaked={patch_info.get('groundBaked')}", flush=True)

        for biome, st, out_dir in jobs:
            t_st = time.time()
            os.makedirs(out_dir, exist_ok=True)
            info = await pg.evaluate(
                INSPECT_PAGE_JS,
                {
                    "hint": st.get("target_hint", None),
                    "viewName": st.get("view_name", None),
                    "boxCenter": st.get("box_center", None),
                    "boxHalf": st.get("box_half", 240),
                },
            )
            box = info["box"]
            hero = info["hero"]
            views = info["views"]

            # When a page uses VARIANTS instancing (ebadlands, riftrim), bake hero-level (lv=2) unique trees inside box!
            grown_n = await pg.evaluate(
                """(box) => {
                  if (!window._variants || typeof BIO === 'undefined' || !BIO || typeof BIO.bake !== 'function') return 0;
                  const kits = [];
                  if (typeof EBADLANDS !== 'undefined' && EBADLANDS) kits.push(EBADLANDS);
                  if (typeof RRIM !== 'undefined' && RRIM) kits.push(RRIM);
                  if (typeof ABSAV !== 'undefined' && ABSAV) kits.push(ABSAV);
                  if (typeof EASTABYSS !== 'undefined' && EASTABYSS) kits.push(EASTABYSS);
                  if (typeof SEDESERT !== 'undefined' && SEDESERT) kits.push(SEDESERT);
                  if (typeof NWBAY !== 'undefined' && NWBAY) kits.push(NWBAY);
                  if (typeof KGUILIN !== 'undefined' && KGUILIN) kits.push(KGUILIN);
                  if (typeof SWBAY !== 'undefined' && SWBAY) kits.push(SWBAY);
                  if (typeof HYPERJUNGLE !== 'undefined' && HYPERJUNGLE) kits.push(HYPERJUNGLE);
                  if (typeof SAVRIM !== 'undefined' && SAVRIM) kits.push(SAVRIM);
                  if (typeof THRONE !== 'undefined' && THRONE) kits.push(THRONE);
                  if (typeof RINGISLES !== 'undefined' && RINGISLES) kits.push(RINGISLES);
                  if (typeof GEYSER !== 'undefined' && GEYSER) kits.push(GEYSER);
                  if (typeof FIELDFLORA !== 'undefined' && FIELDFLORA) kits.push(FIELDFLORA);
                  if (typeof HEARTH !== 'undefined' && HEARTH) kits.push(HEARTH);
                  let n = 0;
                  for (const K of kits) {
                    if (!Array.isArray(K.TREES) || typeof K.grow !== 'function') continue;
                    for (const T of K.TREES) {
                      if (T.__btGrown) continue;
                      if (T.x >= box[0] - 28 && T.x <= box[2] + 28 && T.z >= box[1] - 28 && T.z <= box[3] + 28) {
                        T.__btGrown = 1;
                        if (BIO.fn && typeof BIO.fn.reseed === 'function' && T.seed != null) BIO.fn.reseed((T.seed >>> 0) || 1);
                        K.grow(T, 2);
                        n++;
                      }
                    }
                  }
                  if (n > 0) {
                    BIO.bake();
                    if (typeof BIO.setA2C === 'function' && typeof renderer !== 'undefined') BIO.setA2C(renderer);
                  }
                  return n;
                }""",
                box,
            )
            if grown_n:
                print(f"  [VARIANTS->BAKED] {biome['id']}/{st['id']}: grew {grown_n} hero trees in box", flush=True)

            # Move camera to hero view and render two frames so LOD/stage sky reflect the station hero vantage
            await pg.evaluate(
                """([pos, tgt]) => {
                  if (window.__cams && window.__cams[0]) {
                    const c = window.__cams[0];
                    c.position.set(pos[0], pos[1], pos[2]);
                    c.lookAt(tgt[0], tgt[1], tgt[2]);
                    c.updateMatrixWorld(true);
                  }
                }""",
                [hero["pos"], hero["target"]],
            )
            await pg.wait_for_timeout(350)

            g_step = 2.0 if biome["id"] in (
                "bowl-sedesert", "eastabyss", "ebadlands", "geyser", "godshearth",
                "k-guilin", "loom-chasms", "nhighlands", "northern-hyperjungle",
                "nwbay", "nwlowlands", "ringisles", "savage-hyperjungle",
                "shighlands", "siphon-pits", "slabfields", "swbay",
                "swhighlands", "swlowlands", "throne",
            ) else 4.0
            opt = {"box": box, "ground": g_step, "sky": 512}
            res = await harness.evaluate_big(pg, harness.EXPORT_JS, [opt, True])
            far_doc = await pg.evaluate(FAR_TERRAIN_JS, box)
            extra_recs = await pg.evaluate(
                """(box) => {
                  const sites = [], fauna = [];
                  const getH = window.__btGetH || (() => 0);
                  const pad = 260;
                  const inBox = (x, z) => Number.isFinite(x) && Number.isFinite(z)
                    && x >= box[0] - pad && x <= box[2] + pad && z >= box[1] - pad && z <= box[3] + pad;
                  if (typeof STATION !== 'undefined' && STATION && STATION.VILLAGE && Array.isArray(STATION.VILLAGE.records)) {
                    for (const r of STATION.VILLAGE.records) {
                      if (!inBox(r.x, r.z)) continue;
                      sites.push({ id: String(r.id || ''), key: String(r.key || ''), role: String(r.role || ''), culture: 'yuni',
                        x: +r.x.toFixed(2), y: +(r.y0 != null ? r.y0 : getH(r.x, r.z)).toFixed(2), z: +r.z.toFixed(2),
                        ry: +(r.ry || 0).toFixed(4), w: +(r.w || 8).toFixed(2), d: +(r.d || 8).toFixed(2), h: +(r.h || 5).toFixed(2) });
                    }
                  }
                  if (typeof NIM !== 'undefined' && NIM) {
                    if (Array.isArray(NIM.R)) {
                      for (const r of NIM.R) {
                        if (!inBox(r.x, r.z)) continue;
                        sites.push({ id: String(r.id || ''), key: String(r.key || r.kind || ''), role: String(r.role || ''), culture: 'yuni',
                          x: +r.x.toFixed(2), y: +(r.y != null ? r.y : getH(r.x, r.z)).toFixed(2), z: +r.z.toFixed(2),
                          ry: +(r.ry || 0).toFixed(4), w: +(r.w || 5).toFixed(2), d: +(r.d || 4).toFixed(2), h: +(r.h || 2.5).toFixed(2) });
                      }
                    }
                    if (Array.isArray(NIM.SIFT)) {
                      for (const s of NIM.SIFT) {
                        if (!inBox(s.x, s.z)) continue;
                        fauna.push({ species: 'halite-sifter', x: +s.x.toFixed(2), y: +(s.y != null ? s.y : getH(s.x, s.z)).toFixed(2),
                          z: +s.z.toFixed(2), yaw: +(s.yaw || 0).toFixed(4) });
                      }
                    }
                  }
                  if (typeof REG !== 'undefined' && Array.isArray(REG)) {
                    for (const r of REG) {
                      if (!r || !inBox(r.x, r.z)) continue;
                      const tg = r.tags || {};
                      if ((tg.pending || tg.placeholder) && !sites.some(q => Math.hypot(q.x - r.x, q.z - r.z) < 2.0)) {
                        sites.push({ id: String(r.key || r.name || ''), key: String(tg.kit || tg.kind || ''), role: String(tg.role || tg.kind || ''),
                          culture: String(tg.culture || 'yuni'), x: +r.x.toFixed(2), y: +getH(r.x, r.z).toFixed(2), z: +r.z.toFixed(2),
                          ry: 0, r: +(r.r || 8).toFixed(2), h: +(r.h || 6).toFixed(2) });
                      }
                      const sp = tg.fauna || (tg.life && tg.life.species) || '';
                      if (sp && !fauna.some(q => q.species === sp && Math.hypot(q.x - r.x, q.z - r.z) < 2.0)) {
                        fauna.push({ species: String(sp), x: +r.x.toFixed(2), y: +(r.y != null ? r.y : getH(r.x, r.z)).toFixed(2),
                          z: +r.z.toFixed(2), yaw: 0 });
                      }
                    }
                  }
                  let geyser = null;
                  if (typeof GEYSER !== 'undefined' && GEYSER && GEYSER.R) {
                    const GR = GEYSER.R;
                    const geysers = (GR.geysers || []).filter(g => inBox(g.x, g.z)).map(g => ({
                      key: String(g.key || ''), name: String(g.name || ''), kind: String(g.kind || 'cone'),
                      x: +g.x.toFixed(2), z: +g.z.toFixed(2), y: +(g.top != null ? g.top : (g.level != null ? g.level : getH(g.x, g.z))).toFixed(2),
                      H: +(g.H || 18).toFixed(2), r: +((g.mound && g.mound.r) || g.pool || 3.5).toFixed(2)
                    }));
                    const springs = (GR.springs || []).filter(s => inBox(s.x, s.z)).map(s => ({
                      key: String(s.key || ''), name: String(s.name || ''), mineral: String(s.mineral || (s.milky ? 'carbonate' : 'sinter')),
                      x: +s.x.toFixed(2), z: +s.z.toFixed(2), level: +(s.level != null ? s.level : getH(s.x, s.z)).toFixed(2),
                      r: +(s.r || 4.0).toFixed(2), temp: +(s.temp != null ? s.temp : 0.85).toFixed(3)
                    }));
                    const mud = (GR.mud || []).filter(m => inBox(m.x, m.z)).map(m => ({
                      x: +m.x.toFixed(2), z: +m.z.toFixed(2), level: +(m.level != null ? m.level : getH(m.x, m.z)).toFixed(2),
                      r: +(m.r || 2.2).toFixed(2)
                    }));
                    const fumaroles = (GR.fumaroles || []).filter(f => inBox(f.x, f.z)).slice(0, 28).map(f => ({
                      x: +f.x.toFixed(2), z: +f.z.toFixed(2), y: +getH(f.x, f.z).toFixed(2), s: +(f.s || 0.6).toFixed(2)
                    }));
                    const ice_towers = (window._ice && Array.isArray(window._ice.towers))
                      ? window._ice.towers.filter(t => inBox(t.x, t.z)).map(t => ({
                          x: +t.x.toFixed(2), z: +t.z.toFixed(2), y: +getH(t.x, t.z).toFixed(2),
                          h: +(t.H || t.h || 7.5).toFixed(2), r: +(t.R || t.r || 2.2).toFixed(2)
                        })) : [];
                    const ice_caves = (window._ice && Array.isArray(window._ice.caves))
                      ? window._ice.caves.filter(c => inBox(c.x, c.z)).map(c => ({
                          x: +c.x.toFixed(2), z: +c.z.toFixed(2), y: +getH(c.x, c.z).toFixed(2),
                          face: +(c.face || 0).toFixed(4), r: +(c.R || c.r || 10.0).toFixed(2)
                        })) : [];
                    const bay_vents = (typeof BAY_VENTS !== 'undefined' && Array.isArray(BAY_VENTS))
                      ? BAY_VENTS.filter(v => inBox(v.x, v.z)).map(v => ({
                          x: +v.x.toFixed(2), z: +v.z.toFixed(2), h: +(v.H || 24.0).toFixed(2)
                        })) : [];
                    geyser = { geysers, springs, mud, fumaroles, ice_towers, ice_caves, bay_vents };
                  }
                  return { sites, fauna, geyser };
                }""",
                box,
            )

            w = res["world"]
            if res.get("glb"):
                with open(os.path.join(out_dir, "world.glb"), "wb") as fh:
                    fh.write(base64.b64decode(res["glb"]))
            with open(os.path.join(out_dir, "far_terrain.json"), "w", encoding="utf-8", newline="\n") as fh:
                json.dump(far_doc, fh, separators=(",", ":"))

            # Link/copy library texture packs into <out_dir>/tex/, then externalize inline images
            dst_tex = os.path.join(out_dir, "tex")
            shutil.rmtree(dst_tex, ignore_errors=True)
            packs = sorted({t["pack"] for t in w.get("textures", []) if t.get("from") == "library"})
            if packs:
                os.makedirs(dst_tex, exist_ok=True)
                copied: dict[str, str] = {}
                for pname in packs:
                    fams_needed = {t["family"] for t in w["textures"] if t.get("pack") == pname}
                    src_tex = _find_pack_dir(pname, html_abs, fams_needed)
                    if not src_tex:
                        raise RuntimeError(f"{page_rel}: missing library pack {pname}")
                    with open(os.path.join(src_tex, "pack.json"), encoding="utf-8") as fh:
                        pj = json.load(fh)
                    rename: dict[str, str] = {}
                    for fam in sorted(fams_needed):
                        for fn in sorted(set(pj["families"].get(fam, {}).get("files", {}).values())):
                            to = fn
                            if fn in copied and copied[fn] != pname:
                                to = rename[fn] = f"{pname}.{fn}"
                            copied[to] = pname
                            _link_or_copy(os.path.join(src_tex, fn), os.path.join(dst_tex, to))
                    pjo = os.path.join(dst_tex, "pack.json" if len(packs) == 1 else f"{pname}.pack.json")
                    if rename:
                        for entry in pj["families"].values():
                            entry["files"] = {k: rename.get(v, v) for k, v in entry.get("files", {}).items()}
                        with open(pjo, "w", encoding="utf-8", newline="\n") as fh:
                            json.dump(pj, fh, indent=1, sort_keys=True)
                    else:
                        _link_or_copy(os.path.join(src_tex, "pack.json"), pjo)

            sys.path.insert(0, os.path.join(REPO_ROOT, "tools"))
            import world_images
            world_images.extract_world_images(w, out_dir)
            with open(os.path.join(out_dir, "world.json"), "w", encoding="utf-8", newline="\n") as fh:
                json.dump(w, fh, separators=(",", ":"))

            smeta = {
                "biome": biome["id"],
                "station": st["id"],
                "page": page_rel,
                "box": box,
                "hero_view": hero,
                "views": views,
                "stats": w.get("stats", {}),
                "page_errors": errs[:5],
                "exported": time.strftime("%Y-%m-%d"),
            }
            if extra_recs and extra_recs.get("sites"):
                smeta["site_records"] = extra_recs["sites"]
            if extra_recs and extra_recs.get("fauna"):
                smeta["fauna_records"] = extra_recs["fauna"]
            if extra_recs and extra_recs.get("geyser"):
                smeta["geyser_records"] = extra_recs["geyser"]
            with open(os.path.join(out_dir, "station_meta.json"), "w", encoding="utf-8", newline="\n") as fh:
                json.dump(smeta, fh, indent=2)
            glb_mb = os.path.getsize(os.path.join(out_dir, "world.glb")) / 1e6 if os.path.isfile(os.path.join(out_dir, "world.glb")) else 0.0
            print(
                f"  [OK] {biome['id']}/{st['id']} ({page_rel}) box={box} "
                f"items={w.get('stats', {}).get('items', 0)} glb={glb_mb:.1f}MB in {time.time() - t_st:.1f}s "
                f"(page +{time.time() - t0:.1f}s)",
                flush=True,
            )
            results.append((biome["id"], st["id"], smeta))
    finally:
        await pg.close()
    return results


def _write_manifests() -> tuple[int, int]:
    """Assemble godot/data/biome-testbed/manifest.json and meta.json in strict alphabetical order."""
    biomes_sorted = sorted(BIOME_CATALOG, key=lambda b: str(b["name"]).lower())
    # Verify strict alphabetical sort in both case-insensitive and ASCII order
    for idx in range(len(biomes_sorted) - 1):
        a_nm = str(biomes_sorted[idx]["name"])
        b_nm = str(biomes_sorted[idx + 1]["name"])
        assert a_nm.lower() < b_nm.lower(), f"Biome sort violation: {a_nm} vs {b_nm}"

    out_biomes: list[dict[str, Any]] = []
    total_stations = 0
    total_tris = 0
    for b in biomes_sorted:
        bid = str(b["id"])
        stations_sorted = sorted(b["stations"], key=lambda s: str(s["name"]).lower())
        out_stations: list[dict[str, Any]] = []
        for st in stations_sorted:
            sid = str(st["id"])
            sdir = os.path.join(OUT_ROOT, bid, sid)
            smeta_path = os.path.join(sdir, "station_meta.json")
            w_path = os.path.join(sdir, "world.json")
            smeta: dict[str, Any] = {}
            if os.path.isfile(smeta_path):
                with open(smeta_path, encoding="utf-8") as fh:
                    smeta = json.load(fh)
            stats = smeta.get("stats", {})
            total_tris += int(stats.get("triangles", 0))
            out_stations.append({
                "id": sid,
                "name": st["name"],
                "summary": st["summary"],
                "source_page": st.get("page", b["source"]),
                "world_path": f"res://data/biome-testbed/{bid}/{sid}/world.json",
                "far_terrain_path": f"res://data/biome-testbed/{bid}/{sid}/far_terrain.json",
                "ready": os.path.isfile(w_path),
                "box": smeta.get("box", [-240, -240, 240, 240]),
                "hero_view": smeta.get("hero_view", {"name": "hero", "pos": [0, 25, 48], "target": [0, 12, -32], "agl": 10.0}),
                "views": smeta.get("views", []),
                "stand_mode": st["stand_mode"],
                "tree_guild": st["tree_guild"],
                "grass_density": float(st["grass_density"]),
                "understory_density": float(st["understory_density"]),
                "landform": st["landform"],
                "stats": stats,
            })
            if "outcrop_density" in st:
                out_stations[-1]["outcrop_density"] = float(st["outcrop_density"])
            total_stations += 1

        out_biomes.append({
            "id": bid,
            "name": b["name"],
            "source": b["source"],
            "default_station": b["default_station"],
            "region_note": b["region_note"],
            "sky_preset": b["sky_preset"],
            "stations": out_stations,
        })

    manifest = {
        "format": "krator-biome-testbed",
        "version": 1,
        "generated": time.strftime("%Y-%m-%dT%H:%M:%S"),
        "biome_count": len(out_biomes),
        "station_count": total_stations,
        "biomes": out_biomes,
    }
    os.makedirs(OUT_ROOT, exist_ok=True)
    with open(os.path.join(OUT_ROOT, "manifest.json"), "w", encoding="utf-8", newline="\n") as fh:
        json.dump(manifest, fh, indent=2)

    gallery_meta = {
        "case": "biome-testbed",
        "kind": "biome-testbed",
        "route": "godot/tools/export_biome_testbed.py",
        "stats": {"biomes": len(out_biomes), "stations": total_stations, "triangles": total_tris, "records": total_stations},
        "exported": time.strftime("%Y-%m-%d"),
    }
    with open(os.path.join(OUT_ROOT, "meta.json"), "w", encoding="utf-8", newline="\n") as fh:
        json.dump(gallery_meta, fh, indent=2)
    return len(out_biomes), total_stations


async def run_export(workers: int, only: set[str] | None, skip_existing: bool, stations: set[str] | None = None) -> int:
    from playwright.async_api import async_playwright

    os.makedirs(OUT_ROOT, exist_ok=True)
    t_start = time.time()

    # 1. Group HTML-backed jobs by page so multi-station pages (eastabyss.html, godshearth.html) load once
    page_groups: dict[str, list[tuple[dict[str, Any], dict[str, Any], str]]] = {}
    synth_jobs: list[tuple[dict[str, Any], dict[str, Any], str]] = []

    for b in BIOME_CATALOG:
        bid = str(b["id"])
        if only and bid not in only:
            continue
        for st in b["stations"]:
            sid = str(st["id"])
            if stations and sid not in stations:
                continue
            out_dir = os.path.join(OUT_ROOT, bid, sid)
            if skip_existing and os.path.isfile(os.path.join(out_dir, "world.json")) and os.path.isfile(os.path.join(out_dir, "far_terrain.json")):
                print(f"  [SKIP] {bid}/{sid} already exists", flush=True)
                continue
            if st.get("synthetic"):
                synth_jobs.append((b, st, out_dir))
            else:
                pg_rel = str(st["page"])
                page_groups.setdefault(pg_rel, []).append((b, st, out_dir))

    # 2. Run synthetic geological & tectonic station builds
    for b, st, out_dir in synth_jobs:
        t0 = time.time()
        if str(st.get("synthetic")) == "savage_talon_bluff":
            _build_talon_coquina_bluff_station(b, st, out_dir)
        elif str(st.get("synthetic")) == "savage_hook_ship_graveyard":
            _build_hook_ship_graveyard_station(b, st, out_dir)
        elif str(b["id"]) in ("loom-chasms", "siphon-pits", "slabfields"):
            _build_tectonic_basin_station(b, st, out_dir)
        elif str(b["id"]) == "korona":
            _build_korona_station(b, st, out_dir)
        elif str(b["id"]) == "clivobredos":
            _build_clivobredos_station(b, st, out_dir)
        elif str(b["id"]) == "paintedhighlands":
            _build_paintedhighlands_station(b, st, out_dir)
        elif str(b["id"]) == "arachnoids":
            _build_arachnoids_station(b, st, out_dir)
        elif str(b["id"]) == "neouterwall":
            _build_neouterwall_station(b, st, out_dir)
        elif str(b["id"]) == "necanyons":
            _build_necanyons_station(b, st, out_dir)
        elif str(b["id"]) == "tiers":
            _build_tiers_station(b, st, out_dir)
        elif str(b["id"]) == "greatchasm":
            _build_greatchasm_station(b, st, out_dir)
        elif str(b["id"]) == "ricochetpeaks":
            _build_ricochetpeaks_station(b, st, out_dir)
        elif str(b["id"]) == "greenstep":
            _build_greenstep_station(b, st, out_dir)
        elif str(b["id"]) == "nsemiarid":
            _build_nsemiarid_station(b, st, out_dir)
        elif str(b["id"]) == "dambasins":
            _build_dambasins_station(b, st, out_dir)
        elif str(b["id"]) == "scablands":
            _build_scablands_station(b, st, out_dir)
        elif str(b["id"]) == "nwouterwall":
            _build_nwouterwall_station(b, st, out_dir)
        elif str(b["id"]) == "cut":
            _build_cut_station(b, st, out_dir)
        elif str(b["id"]) == "wouterwall":
            _build_wouterwall_station(b, st, out_dir)
        elif str(b["id"]) == "farside":
            _build_farside_station(b, st, out_dir)
        elif str(b["id"]) == "crook":
            _build_crook_station(b, st, out_dir)
        elif str(b["id"]) == "veiledmountains":
            _build_veiledmountains_station(b, st, out_dir)
        elif str(b["id"]) == "arch":
            _build_arch_station(b, st, out_dir)
        elif str(b["id"]) == "steaming-seamounts":
            _build_steaming_seamounts_station(b, st, out_dir)
        elif str(b["id"]) == "drownlands":
            _build_drownlands_station(b, st, out_dir)
        elif str(b["id"]) == "arcflow":
            _build_arcflow_station(b, st, out_dir)
        elif str(b["id"]) == "outland-gate":
            _build_outland_gate_station(b, st, out_dir)
        elif str(b["id"]) == "outlands":
            _build_outlands_station(b, st, out_dir)
        elif str(b["id"]) == "leucoxene":
            _build_leucoxene_station(b, st, out_dir)
        elif str(b["id"]) == "ancientsvalley":
            _build_ancientsvalley_station(b, st, out_dir)
        elif str(b["id"]) == "matronscoast":
            _build_matronscoast_station(b, st, out_dir)
        elif str(b["id"]) == "shroudhills":
            _build_shroudhills_station(b, st, out_dir)
        elif str(b["id"]) == "doubledelta":
            _build_doubledelta_station(b, st, out_dir)
        elif str(b["id"]) == "springhollows":
            _build_springhollows_station(b, st, out_dir)
        elif str(b["id"]) == "deeps":
            _build_deeps_station(b, st, out_dir)
        else:
            _build_stalker_gate_station(st, out_dir)
        print(f"  [OK] {b['id']}/{st['id']} (synthetic station) in {time.time() - t0:.1f}s", flush=True)

    # 3. Export HTML-backed station groups across `workers` independent GPU Chromium browser instances
    if page_groups:
        queue: asyncio.Queue[tuple[str, list[tuple[dict[str, Any], dict[str, Any], str]]]] = asyncio.Queue()
        for pg_rel, jobs in page_groups.items():
            queue.put_nowait((pg_rel, jobs))

        errors: list[str] = []
        n_workers = max(1, min(workers, queue.qsize()))
        print(f"Exporting {queue.qsize()} HTML page(s) across {n_workers} GPU Chromium worker(s)...", flush=True)

        async with async_playwright() as pw:
            with harness.serve(ROOT) as port:
                browser_args = list(harness.GL_ARGS) + [
                    "--disable-background-timer-throttling",
                    "--disable-renderer-backgrounding",
                    "--disable-backgrounding-occluded-windows",
                ]

                async def worker_loop(wid: int) -> None:
                    browser = await harness.launch_chromium(pw, args=browser_args)
                    try:
                        while not queue.empty():
                            try:
                                pg_rel, jobs = queue.get_nowait()
                            except asyncio.QueueEmpty:
                                break
                            try:
                                await _export_page_group(browser, port, pg_rel, jobs)
                            except Exception as exc:
                                print(f"  [WARN] worker {wid} retry {pg_rel}: {exc}", flush=True)
                                try:
                                    await browser.close()
                                except Exception:
                                    pass
                                browser = await harness.launch_chromium(pw, args=browser_args)
                                try:
                                    await _export_page_group(browser, port, pg_rel, jobs)
                                except Exception as exc2:
                                    msg = f"{pg_rel}: {exc2}"
                                    print(f"  [FAIL] {msg}", flush=True)
                                    errors.append(msg)
                            finally:
                                queue.task_done()
                    finally:
                        try:
                            await browser.close()
                        except Exception:
                            pass

                await asyncio.gather(*(worker_loop(w) for w in range(n_workers)))

        if errors:
            print("EXPORT ERRORS:\n  " + "\n  ".join(errors), flush=True)
            _write_manifests()
            return 1

    nb, ns = _write_manifests()
    print(f"DONE: exported/indexed {nb} biomes, {ns} stations in {time.time() - t_start:.1f}s -> {OUT_ROOT}", flush=True)
    return 0


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--workers", type=int, default=3)
    ap.add_argument("--only", default="", help="Comma-separated biome IDs to export")
    ap.add_argument("--skip-existing", action="store_true")
    ap.add_argument("--stations", default="", help="Comma-separated station IDs to export (with --only)")
    ap.add_argument("--manifest-only", action="store_true")
    ap.add_argument("--src-root", default="", help="read the built pages from another checkout (the integration line's); write here")
    args = ap.parse_args()
    if args.src_root:
        global ROOT
        ROOT = os.path.abspath(args.src_root)
        print(f"pages from {ROOT} -> {OUT_ROOT}", flush=True)
    if args.manifest_only:
        nb, ns = _write_manifests()
        print(f"Wrote manifest for {nb} biomes, {ns} stations.", flush=True)
        return 0
    only_set = {s.strip() for s in args.only.split(",") if s.strip()} if args.only else None
    st_set = {s.strip() for s in args.stations.split(",") if s.strip()} if args.stations else None
    return asyncio.run(run_export(args.workers, only_set, args.skip_existing, st_set))


if __name__ == "__main__":
    sys.exit(main())
