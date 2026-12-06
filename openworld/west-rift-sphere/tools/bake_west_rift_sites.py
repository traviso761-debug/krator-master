#!/usr/bin/env python3
"""The West & Central Rift sphere's [G data] town, pueblo, village & seam table (milestone WR-G0).

One deterministic record per settlement, cliff-town, pueblo, hamlet, expedition camp, and subterranean/ruin seam in the
West Rift & Central Rift Barrier (`docs/west-rift-godot/00-MASTER-WEST-RIFT-GODOT-PLAN.md`), reconciling:
  1. Scale Model 5.1e45 pins (`tools/scale-model/model/src/60-settlements.js` `defSetts` + `SETT_ADDED` / `SETT_MOVED`),
  2. Live `[G data]` simulation tunes (`core/region/data/wr-tune.js` `WR_TUNE` & `core/region/data/lz-tune.js` `LZ_TUNE`),
  3. Unpinned canon settlements queued for `60-settlements.js` (`Iguana`, `Skink`, `Caiman`, `Draco`, `K1..K8`,
     `Tawn Geid`, `Skalphorn`, `Barricade`, `Kouldmauf`, `Chimsfod`, `Silbabruk`, `Kopafol`, `Benchhold`, `Fowlers`,
     `Ice-Cutters`, `Drovers`, `Coppersmiths`, `Pass-Keepers`, `Hearth Hold`, `Dalab Grove Camp`).

Usage:
  python openworld/west-rift-sphere/tools/bake_west_rift_sites.py [--check]

Writes `godot/data/west-rift-sphere/west_rift_sites.json` (`allow_nan=False`, UTF-8 LF). `--check` runs all positive and
negative assertions without touching disk.
"""
from __future__ import annotations

import argparse
import copy
import json
import math
import os
import re
import subprocess
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
sys.path[:0] = [os.path.join(REPO, "tools", "scale-model")]
import smodel.page as P  # noqa: E402

OUT = os.path.join(REPO, "godot", "data", "west-rift-sphere", "west_rift_sites.json")
M_PER_PX = 2000.0
ORIGIN_PX = (520.0, 1450.0)       # West Rift local Godot frame (keeps all sites within |x|, |z| <= 720 km for float32 precision)
SIM_ORIGIN_PX = (1191.0, 1569.0)  # SOUTH_JOIN / WR_TUNE / LZ_TUNE metric frame

MOUNT_R = {
    "city": 9000.0,
    "arcology": 9000.0,
    "town": 6000.0,
    "cliff-town": 6000.0,
    "pueblo": 4500.0,
    "cavern": 4500.0,
    "village": 4000.0,
    "hamlet": 2800.0,
    "fort": 3500.0,
    "outpost": 2500.0,
    "camp": 2200.0,
    "ruin": 5000.0,
}
DROP_K = 16.0 / 9.0

# Stale pre-5.1 (4.2x) or submerged coordinates that must NEVER reappear in any record
STALE = {
    "slrodrkrls": [(493.0, 1266.0), (765.0, 1596.0)],
    "ssk1wsnjjd": [(439.0, 1340.0)],
    "sxyznayzgc": [(437.0, 1315.0), (160.0, 1007.0)],
    "sw96wqyc7j": [(356.0, 987.0)],
    "syz1ps04fa": [(427.0, 1433.0)],
    "sze26pgivd": [(381.0, 1155.0)],
    "slonhq0jgv": [(448.0, 1237.0)],
    "s3zzt8dujb": [(328.0, 1476.0)],
}

# Documented seat offsets where a station/blueprint sits ashore or at a canyon neck while 60-settlements.js holds the legacy pin
KNOWN_PIN_OFFSETS = {
    "slrodrkrls": {
        "model_px": [765.0, 1596.0],
        "seat_px": [766.6, 1597.25],
        "why": "Sauropolis -> Basilisk (settlements/basilisk/PLAN.md): 765,1596 stands in Eastern Terminal Sea water; 766.6,1597.25 is the dry sabkha seat.",
    },
    "s3zzt8dujb": {
        "model_px": [365.0, 1474.0],
        "seat_px": [376.5, 1473.5],
        "why": "Hall of Heroes (biomes/labyrinth/KIMR-SITES.md §0 & §4): 376.5,1473.5 is the built Station 1 neck ruin; 365,1474 is kept as the Causeway Vigil (`km.vigil`).",
    },
    "spbzmhdqqd": {
        "model_px": [457.0, 1269.0],
        "seat_px": [445.0, 1266.0],
        "why": "Loj Twenny (settlements/loj-twenny/PLAN.md §1): 445,1266 is Station 3 under the great shaft (bore km 218); 457,1269 is the eastern tube_rift_08 portal.",
    },
    "sw96wqyc7j": {
        "model_px": [461.0, 1161.0],
        "seat_px": [461.43, 1160.39],
        "why": "Shelf (settlements/shelf/PLAN.md §2): 461,1161 is the plateau head; 461.43,1160.39 is the 35 deg NE cliff-ziggurat face centre.",
    },
}

# Tuple schema:
# (id, name, domain, polity, kind, pin_src, px, py, pop, layer, kit, scene, scene_args, sim_id, tune_id, wave, note, extra_dict)
SITES = [
    # =========================================================================
    # 1. LIZARDMEN (rmufwmqdl9qjf — West/Central MR-3 & East MR-3b)
    # =========================================================================
    ("sze26pgivd", "Gila", "lizardmen", "Lizardmen", "town", "scale-model", 653.0, 1485.0, 3000, "surface",
     "lizardmen", "res://lizardman_town.tscn", "--preset=gila", "sze26pgivd", "gila", "WR-G1",
     "Hypersaline soda-lake evaporite & lakecake skimmer town on the West Coil", {"caste_spiral": True}),
    ("lz.reliquary.west", "West Reliquary", "lizardmen", "Lizardmen", "outpost", "canon-unpinned", 652.2, 1486.2, 0, "surface",
     "lizardmen", "", "", "reliquary-west", "reliquary-west", "WR-G1",
     "Helical bronze-and-basalt flute monolith (mg_gila_spit on LEY-5) on Gila's south spit",
     {"ley": "LEY-5", "megalith": "mg_gila_spit"}),
    ("lz.skink", "Skink", "lizardmen", "Lizardmen", "village", "canon-unpinned", 691.0, 1521.0, 1500, "surface",
     "lizardmen", "res://lizardman_town.tscn", "--preset=skink", "skink", "skink", "WR-G1",
     "Peak halite:254 salt-works town (300 t/yr) between Iguana and Gila", {"caste_spiral": True}),
    ("lz.iguana", "Iguana", "lizardmen", "Lizardmen", "town", "canon-unpinned", 713.0, 1569.0, 3000, "surface",
     "lizardmen", "res://lizardman_town.tscn", "--preset=iguana", "iguana", "iguana", "WR-G1",
     "Cube-plateau tropical granary (3,500 t/yr grain, 27-hall Great Granary spiral, Muckle Weyt Beck tin)", {"caste_spiral": True}),
    ("sa8xk6pimb", "The Tubes", "lizardmen", "Lizardmen", "town", "scale-model", 608.0, 1547.0, 6500, "cavern",
     "lizardmen", "res://the_tubes.tscn", "", "sa8xk6pimb", "tubes", "WR-G1",
     "Major 6,500-pop subterranean tube_rift_08 cavern-town: 3linked vaults under 38 m skylight, NE caste galleries, 12 lz-fungus tubes & ruined Station 8 subway",
     {"cavern_pop": 6500, "vaults": 3}),
    ("lz.caiman", "Caiman", "lizardmen", "Lizardmen", "village", "canon-unpinned", 506.0, 1431.0, 450, "surface",
     "lizardmen", "res://lizardman_town.tscn", "--preset=caiman", "lz.caiman", "warrens-w3", "WR-G1",
     "Western Rift Sea head bastion & Third Reliquary (mg_caiman_reliquary on LEY-5, senses Chimes Station-6 surges)",
     {"ley": "LEY-5", "megalith": "mg_caiman_reliquary"}),
    ("lz.draco", "Draco", "lizardmen", "Lizardmen", "village", "canon-unpinned", 584.0, 1523.0, 400, "surface",
     "lizardmen", "res://lizardman_town.tscn", "--preset=draco", "lz.draco", "warrens-w3", "WR-G1",
     "South-shore Western Sea muster warren probing Draco-Wall Bench toes below Warden High-Eave", {}),
    ("lz.narrows-ne", "Narrows NE Slip", "lizardmen", "Lizardmen", "outpost", "canon-unpinned", 645.0, 1518.0, 160, "surface",
     "lizardmen", "", "", "lz.v.narrows-ne", "warrens-w2", "WR-G1",
     "NE paddled lz-barge ferry landing for the 66 km Western Terminal Sea crossing", {"vessel_route": "narrows_ferry"}),
    ("lz.narrows-sw", "Narrows SW Slip", "lizardmen", "Lizardmen", "outpost", "canon-unpinned", 615.0, 1536.0, 160, "surface",
     "lizardmen", "", "", "lz.v.narrows-sw", "warrens-w3", "WR-G1",
     "SW paddled lz-barge ferry landing linking Gila/Skink to The Tubes", {"vessel_route": "narrows_ferry"}),
    ("slrodrkrls", "Basilisk", "lizardmen", "Lizardmen", "city", "scale-model-offset", 766.6, 1597.25, 30000, "surface",
     "lizardmen", "res://basilisk.tscn", "", "slrodrkrls", "basilisk", "WR-G2",
     "Densely packed green-stone capital (2,327 placements, 7 brick platforms, Mound, Dholavira reservoirs, Lothal dock, ley mole)",
     {"caste_spiral": True, "ley": "LEY-2"}),
    ("lz.reliquary.east", "East Reliquary", "lizardmen", "Lizardmen", "outpost", "canon-unpinned", 790.0, 1578.0, 0, "surface",
     "lizardmen", "", "", "reliquary-east", "reliquary-east", "WR-G2",
     "North-strand Eastern Sea reliquary reached by the 60.6 km straight ley barge run from Basilisk", {}),
    ("szv27b2reu", "Tuatara", "lizardmen", "Lizardmen", "town", "scale-model", 818.0, 1554.0, 3000, "surface",
     "lizardmen", "res://lizardman_town.tscn", "--preset=tuatara", "szv27b2reu", "tuatara", "WR-G2",
     "Volcanic-savanna copper town (98 t/yr copper, 7 cisterns) & 150-warrior Marches raider muster", {"caste_spiral": True}),
    ("spnqhezhiw", "Komodo", "lizardmen", "Lizardmen", "town", "scale-model", 865.0, 1617.0, 3000, "surface",
     "lizardmen", "res://lizardman_town.tscn", "--preset=komodo", "spnqhezhiw", "komodo", "WR-G2",
     "Hypertropic bluff tin-placer town (4,000 mm rain, Kruk Warra sluices) & Golden Tears raider muster", {"caste_spiral": True}),
    ("lz.cataract-foot", "Cataract-Foot", "lizardmen", "Lizardmen", "village", "canon-unpinned", 864.0, 1594.0, 520, "surface",
     "lizardmen", "res://lizardman_town.tscn", "--preset=cataract-foot", "lz.v.cataract-foot", "warrens-e3", "WR-G2",
     "Drift-timber & giant-weir village below Xanadu's 1,180 m3/s Nahr ash-Shalalat cataract", {}),

    # =========================================================================
    # 2. NEW DALAB (SD1-SD3 + ND3 Shelf + Chimes Shelf & Godshearth Grove Camp)
    # =========================================================================
    ("ssk1wsnjjd", "Nulab", "dalab", "Realm of Dalab", "city", "scale-model", 443.0, 1359.0, 10000, "surface",
     "dalab", "res://nulab.tscn", "", "wr.nulab", "wr.nulab", "WR-G3",
     "South-Rift Great Lake breadbasket, biogel-vat & clay:230 kiln hub, Copper Works, Loj Faiv stub & Xanadu Two Horns embassy",
     {"ley": "LEY-5", "eye_stone": "es_nulab_quay", "min_door_h": 4.5}),
    ("sxyznayzgc", "Ledge", "dalab", "Realm of Dalab", "arcology", "scale-model", 437.0, 1330.0, 10000, "hybrid-arcology",
     "dalab", "res://ledge.tscn", "", "dalab.ledge", "dalab.ledge", "WR-G3",
     "50/50 Dalab (5,000 SD1 surface/entrance vats & #1 bronze foundry) + Tungang Loj Fower (5,000 TU2 interior & multi-beast cliff lifts)",
     {"dual_kits": ["dalab", "tungang", "ancients"], "parts": ["tg.fower"], "ley": "LEY-5", "megalith": "mg_ledge_brink", "min_door_h": 4.5}),
    ("sw96wqyc7j", "Shelf", "dalab", "Realm of Dalab", "arcology", "scale-model-offset", 461.43, 1160.39, 7000, "hybrid-arcology",
     "dalab", "res://shelf.tscn", "", "dalab.shelf", "dalab.shelf", "WR-G3",
     "50/50 Dalab (3,500 ND3 +2,830 m shelf apron) + Tungang Loj Tuu (3,500 TU1 interior & spiral bores) on 35 deg NE breccia ziggurat",
     {"dual_kits": ["dalab", "tungang", "ancients"], "parts": ["tg.tuu"], "min_door_h": 4.5}),
    ("sd2.kouldmauf", "Kouldmauf", "dalab", "Realm of Dalab", "town", "canon-unpinned", 434.0, 1355.0, 3100, "surface",
     "dalab", "res://dalab_town.tscn", "--town=kouldmauf", "sd2.kouldmauf", "wr.basin", "WR-G3",
     "West-lake Kould Riba (96 m3/s) grain-barge & Drovers Changthang salt-receiving Mound-Hundred town", {"min_door_h": 4.2}),
    ("sd2.chimsfod", "Chimsfod", "dalab", "Realm of Dalab", "town", "canon-unpinned", 460.0, 1380.0, 2900, "surface",
     "dalab", "res://dalab_town.tscn", "--town=chimsfod", "sd2.chimsfod", "wr.basin", "WR-G3",
     "Chimes Riba (1,089 m3/s) gorge-head ford, copper:240 & gold:140 fireclay-crucible smelter town", {"min_door_h": 4.2}),
    ("sd2.silbabruk", "Silbabruk", "dalab", "Realm of Dalab", "town", "canon-unpinned", 462.0, 1366.0, 2400, "surface",
     "dalab", "res://dalab_town.tscn", "--town=silbabruk", "sd2.silbabruk", "wr.basin", "WR-G3",
     "Big Silba Bruk (+826 m) silver-lead cupellation, mist-tea & orchard terrace town", {"min_door_h": 4.2}),
    ("sd2.kopafol", "Kopafol", "dalab", "Realm of Dalab", "town", "canon-unpinned", 436.0, 1375.0, 2200, "surface",
     "dalab", "res://dalab_town.tscn", "--town=kopafol", "sd2.kopafol", "wr.basin", "WR-G3",
     "SW skarn-foot (+1,141 m) copper:240, sulfur & iron:210 roasting and smelting seat", {"min_door_h": 4.2}),
    ("sd2.benchhold", "Benchhold", "dalab", "Realm of Dalab", "town", "canon-unpinned", 476.0, 1389.0, 900, "surface",
     "dalab", "res://chimes_shelf.tscn", "--site=benchhold", "sd2.benchhold", "wr.basin", "WR-G3",
     "Warm +932 m Chimes Shelf frontier hub (with Ridhed, Scarpwatch & Brinkstead) overlooking the Rift drop",
     {"dual_kits": ["dalab", "tungang"], "min_door_h": 4.2}),
    ("s4fnuph33n", "Chimes", "dalab", "Realm of Dalab", "ruin", "scale-model", 468.0, 1392.0, 0, "surface",
     "ancients", "res://chimes_shelf.tscn", "--site=chimes-ruin", "s4fnuph33n", "s4fnuph33n", "WR-G3",
     "Ruined Station #6 arcology & mg_chimes_pinnacle LEY-5 amber flashpoint unlocking cryo-biogel vaults & alerting Caiman",
     {"ley": "LEY-5", "megalith": "mg_chimes_pinnacle"}),
    ("sd3.skarnpit", "Skarnpit", "dalab", "Realm of Dalab", "hamlet", "canon-unpinned", 416.0, 1377.0, 475, "surface",
     "dalab", "", "", "dalab.skarn", "dalab.skarn", "WR-G3",
     "High +3,583 m Dsb contact-skarn mining KHAMLET with 50 2A Patrol Giants & incline sledgeway", {"min_door_h": 4.2}),
    ("nd3.borgeit", "Borgeit", "dalab", "Realm of Dalab", "fort", "canon-unpinned", 457.0, 1165.0, 800, "surface",
     "dalab", "", "", "nd3.borgeit", "dalab.shelf", "WR-G3",
     "Rift-Line North Portal customs & Tungang rare-earth / fireclay-crucible transfer fort", {"min_door_h": 4.5}),
    ("nd3.salpita", "Salpita", "dalab", "Realm of Dalab", "fort", "canon-unpinned", 482.0, 1192.0, 700, "surface",
     "dalab", "", "", "nd3.salpita", "dalab.shelf", "WR-G3",
     "Crest Road Tunnel north approach saltpeter:158 & iron:180 fort", {"min_door_h": 4.5}),
    ("sd1.sautgeit", "Sautgeit", "dalab", "Realm of Dalab", "outpost", "canon-unpinned", 477.0, 1245.0, 100, "bore-portal",
     "dalab", "", "", "sd1.sautgeit", "dalab.ledge", "WR-G3",
     "Sealed avalanche-gallery guardhouse at the +5,580 m Crest Road Tunnel south mouth", {"min_door_h": 4.5}),
    ("exp.dalab.grove", "Dalab Grove Camp", "dalab", "Realm of Dalab", "camp", "canon-unpinned", 835.0, 1390.0, 40, "surface",
     "tents", "", "", "exp.dalab", "exp.dalab", "WR-G3",
     "Seasonal (yd 302..57) 6-Genepriest + 34-hire hearthseed camp pitched 4.5 km S of Godshearth Grove off hot discs",
     {"seasonal_window": [302, 57]}),

    # =========================================================================
    # 3. WARDEN TRIBE (5 South-Rim Cliff Towns — all pinned in 5.1e45)
    # =========================================================================
    ("swardheave01", "High-Eave", "warden", "Warden Tribe", "cliff-town", "scale-model", 568.0, 1572.0, 2200, "cliff-riser",
     "warden-cliff", "res://high_eave.tscn", "", "ward.high-eave", "ward.high-eave", "WR-G1",
     "Western Warden capital bridging Draco-Wall Bench (568,1564 +950 m) across +1,460 m spring bench to +1,750 m ledge",
     {"bench_px": [568.0, 1564.0], "bench_id": "bench_srim_west", "hoists": 3}),
    ("swardsunsh01", "Sun-Shelf", "warden", "Warden Tribe", "cliff-town", "scale-model", 674.0, 1602.0, 2600, "cliff-riser",
     "warden-cliff", "res://warden_cliff_town.tscn", "--site=sun_shelf", "ward.sun-shelf", "ward.sun-shelf", "WR-G1",
     "Eastern Warden capital bridging Gila-Wall Bench (672,1592 +920 m) across +1,440 m cistern bench; mist tea & saffron hub",
     {"bench_px": [672.0, 1592.0], "bench_id": "bench_srim_east", "hoists": 3}),
    ("swardcleft01", "Cleft-Town", "warden", "Warden Tribe", "cliff-town", "scale-model", 524.0, 1556.0, 1100, "cliff-riser",
     "warden-cliff", "res://warden_cliff_town.tscn", "--site=cleft_town", "ward.cleft-town", "ward.cleft-town", "WR-G1",
     "Western waterfall fissure-town facing Cthonos & trading across the chasm with Sunstep Bench", {"hoists": 2}),
    ("swardspire01", "Spire-Ledge", "warden", "Warden Tribe", "cliff-town", "scale-model", 708.0, 1598.0, 900, "cliff-riser",
     "warden-cliff", "res://warden_cliff_town.tscn", "--site=spire_ledge", "ward.spire-ledge", "ward.spire-ledge", "WR-G1",
     "Easternmost hoist-market trading Warden mist tea, figs & wallhemp rope to Loj Nahn (The Pile) for pulleys & bronze", {"hoists": 2}),
    ("swardvent001", "Vent-Gallery", "warden", "Warden Tribe", "cliff-town", "scale-model", 612.0, 1584.0, 750, "cliff-riser",
     "warden-cliff", "res://warden_cliff_town.tscn", "--site=vent_gallery", "ward.vent-gallery", "ward.vent-gallery", "WR-G1",
     "Two-bench stair-town & signal octagon perched above Lizardman The Tubes (LEY-5 bore-lip)", {"hoists": 1, "ley": "LEY-5"}),

    # =========================================================================
    # 4. KIMR LABYRINTH (rmwelrhij6khp — Hall of Heroes Ring + K1..K8 Pueblos)
    # =========================================================================
    ("s3zzt8dujb", "Hall of Heroes", "kimr", "Kimr", "ruin", "scale-model-offset", 376.5, 1473.5, 0, "surface",
     "kimr", "res://hall_of_heroes.tscn", "", "gate.kimr", "gate.kimr", "WR-G5",
     "Sacred flooded-neck arcology sanctuary (0 living inside pond; mg_kimr_hall 1.45x LEY-4 idol, bone-houses & Hawrog causeways)",
     {"ley": "LEY-4", "megalith": "mg_kimr_hall", "parts": ["km.tawn-geid", "km.vigil", "km.east-watch", "km.north-toe"], "metallic_cap": 0.0}),
    ("km.tawn-geid", "Tawn Geid", "kimr", "Kimr", "village", "canon-unpinned", 383.0, 1478.0, 500, "surface",
     "kimr", "res://hall_of_heroes.tscn", "--ward=tawn-geid", "km.tawn-geid", "gate.kimr", "WR-G5",
     "Gate village 8 km SE across Gowd Warra housing Pibl y Hol (Mask-keeper, Painters, Tellers & bone-house cutters)", {"metallic_cap": 0.0}),
    ("km.vigil", "Causeway Vigil", "kimr", "Kimr", "outpost", "canon-unpinned", 365.0, 1474.0, 250, "surface",
     "kimr", "res://hall_of_heroes.tscn", "--ward=vigil", "km.vigil", "gate.kimr", "WR-G5",
     "Nine vigil lodges at the Way Out head (8 Kimr houses + 1 Wildcat Kimr lodge + Warden civic-hero cortege hearth)", {"metallic_cap": 0.0}),
    ("km.east-watch", "East Watch", "kimr", "Kimr", "fort", "canon-unpinned", 386.0, 1473.0, 150, "surface",
     "kimr", "res://hall_of_heroes.tscn", "--ward=east-watch", "km.east-watch", "gate.kimr", "WR-G5",
     "Rotating 8-house warrior gorge lock & sole external barter ground with Wildcat (ivory/gold <-> Drovers salt)", {"metallic_cap": 0.0}),
    ("km.north-toe", "North Toe", "kimr", "Kimr", "hamlet", "canon-unpinned", 370.0, 1466.0, 100, "surface",
     "kimr", "res://hall_of_heroes.tscn", "--ward=north-toe", "km.north-toe", "gate.kimr", "WR-G5",
     "Hall hunters & spring Lookout herd-counters outside the neck pond", {"metallic_cap": 0.0}),
    ("km.k1", "K1 Tawn Leig Geid", "kimr", "Kimr", "pueblo", "canon-unpinned", 318.0, 1466.0, 1900, "surface",
     "kimr", "res://kimr_pueblo.tscn", "--house=k1", "km.k1", "km.k1", "WR-G5",
     "Gate-Lake Great House (850 greidhaws + 9 knob hamlets; mara K4 & Wildcat, ffiwd K2; es_leig_geid_neck LEY-4 eye-stone)",
     {"great_house": True, "seat_pop": 850, "hamlet_count": 9, "ley": "LEY-4", "eye_stone": "es_leig_geid_neck", "metallic_cap": 0.0}),
    ("km.k2", "K2 Tawn Shwfl", "kimr", "Kimr", "pueblo", "canon-unpinned", 308.0, 1514.0, 1600, "surface",
     "kimr", "res://kimr_pueblo.tscn", "--house=k2", "km.k2", "km.k2", "WR-G5",
     "Shovel-Tusker Great House on 303,1512 mesa SE bench (800 greidhaws + 7 hamlets; mara K3, ffiwd K1)",
     {"great_house": True, "seat_pop": 800, "hamlet_count": 7, "metallic_cap": 0.0}),
    ("km.k3", "K3 Tawn Padyg", "kimr", "Kimr", "pueblo", "canon-unpinned", 251.0, 1483.0, 1700, "surface",
     "kimr", "res://kimr_pueblo.tscn", "--house=k3", "km.k3", "km.k3", "WR-G5",
     "Paddock Great House & quadrennial Aurochs Rite keepers (850 greidhaws + 8 hamlets; mg_paddocks_plinth LEY-4 W anchor)",
     {"great_house": True, "seat_pop": 850, "hamlet_count": 8, "ley": "LEY-4", "megalith": "mg_paddocks_plinth", "metallic_cap": 0.0}),
    ("km.k4", "K4 Tawn Ffair", "kimr", "Kimr", "pueblo", "canon-unpinned", 279.0, 1415.0, 1400, "surface",
     "kimr", "res://kimr_pueblo.tscn", "--house=k4", "km.k4", "km.k4", "WR-G5",
     "Fire-Gorge Great House on 276,1409 mesa bench (800 greidhaws + 6 hamlets; summer Firebliss obsidian clashes w/ Wildcat)",
     {"great_house": True, "seat_pop": 800, "hamlet_count": 6, "metallic_cap": 0.0}),
    ("km.k5", "K5 Tawn Wo'r", "kimr", "Kimr", "pueblo", "canon-unpinned", 237.0, 1418.0, 1100, "surface",
     "kimr", "res://kimr_pueblo.tscn", "--house=k5", "km.k5", "km.k5", "WR-G5",
     "Northern Lake-N Lesser Pueblo following K4 (300 seat + 5 hamlets; mammoth/rhino bastions & 9-day funeral walk)",
     {"great_house": False, "seat_pop": 300, "hamlet_count": 5, "metallic_cap": 0.0}),
    ("km.k6", "K6 Tawn Rog", "kimr", "Kimr", "pueblo", "canon-unpinned", 292.0, 1478.0, 1100, "surface",
     "kimr", "res://kimr_pueblo.tscn", "--house=k6", "km.k6", "km.k6", "WR-G5",
     "Swing Lesser Pueblo on an artificial 11 m KmArch.knob_plinth (300 seat + 5 hamlets) along Shatter-Scarp Gill",
     {"great_house": False, "seat_pop": 300, "hamlet_count": 5, "built_plinth": True, "metallic_cap": 0.0}),
    ("km.k7", "K7 Tawn Nob", "kimr", "Kimr", "pueblo", "canon-unpinned", 338.0, 1495.0, 1200, "surface",
     "kimr", "res://kimr_pueblo.tscn", "--house=k7", "km.k7", "km.k7", "WR-G5",
     "Knob-Garden Lesser Pueblo following K1 (350 seat + 5 hamlets; supplies meat/fat/melon tithe to Hall of Heroes)",
     {"great_house": False, "seat_pop": 350, "hamlet_count": 5, "metallic_cap": 0.0}),
    ("km.k8", "K8 Tawn Sawt", "kimr", "Kimr", "pueblo", "canon-unpinned", 259.0, 1550.0, 1000, "surface",
     "kimr", "res://kimr_pueblo.tscn", "--house=k8", "km.k8", "km.k8", "WR-G5",
     "Southern Lake-S Lesser Pueblo following K2 (250 seat + 5 hamlets incl. seasonal Tawn Teibl)",
     {"great_house": False, "seat_pop": 250, "hamlet_count": 5, "metallic_cap": 0.0}),
    ("km.tawn-teibl", "Tawn Teibl", "kimr", "Kimr", "hamlet", "canon-unpinned", 257.5, 1590.0, 0, "surface",
     "kimr", "", "", "km.tawn-teibl", "km.k8", "WR-G5",
     "Built Station-3 Mesas pueblo on knob 7: seasonal dust-hunt hamlet counted inside K8's 1,000",
     {"seasonal_of": "km.k8", "metallic_cap": 0.0}),

    # =========================================================================
    # 5. FELLGANGS & TUNGANG SEAMS (Blakhed, 4 Pueblos, Warm Bench, Gangs & Holds)
    # =========================================================================
    ("sblakhed001", "Blakhed", "fellgang", "Fellgangs", "town", "scale-model", 441.0, 1400.0, 4850, "surface",
     "tungang", "res://blakhed.tscn", "", "wr.blakhed", "wr.blakhed", "WR-G4",
     "High-rim Market Truce capital (Double Meeting Halls, 240 m ropewalk, 6 Icegarth ponds, Fairfell & Golden Tears Xanadu mission)",
     {"dual_kits": ["tungang", "dalab", "xanadu"], "parts": ["wr.stairhead", "dalab.blakhed", "tears.blakhed"]}),
    ("fg.stairhead", "The Stairhead", "fellgang", "Fellgangs", "outpost", "canon-unpinned", 449.0, 1393.0, 150, "surface",
     "tungang", "res://blakhed.tscn", "--ward=stairhead", "wr.stairhead", "wr.stairhead", "WR-G4",
     "Falls-lip gin-wheel KratorCliffLift ward, mg_blakhed_overlook truce-cairn & Dalab Blaktol toll post",
     {"megalith": "mg_blakhed_overlook", "parts": ["dalab.blakhed"]}),
    ("syz1ps04fa", "Wildcat", "fellgang", "Fellgangs", "pueblo", "scale-model", 427.0, 1453.0, 400, "surface",
     "tungang", "res://fellgang_pueblo.tscn", "--pueblo=wildcat", "wr.wildcat", "wr.wildcat", "WR-G4",
     "Chaco-scale D-plan corrugated-salvage & drystone pueblo (~50% Kimr blood, Book of Boast & Deeds, Dalab/mpfb_giant refugees)",
     {"pueblo_shape": "D", "giant_refugees": True, "min_door_h": 4.0}),
    ("fg.skalphorn", "Skalphorn", "fellgang", "Fellgangs", "pueblo", "canon-unpinned", 405.0, 1471.0, 650, "surface",
     "tungang", "res://fellgang_pueblo.tscn", "--pueblo=skalphorn", "fg.skalphorn", "wr.fells", "WR-G4",
     "Central Kopa-Rim raider pueblo overlooking the Hall of Heroes neck; welcomes Dalab & Giant refugees",
     {"pueblo_shape": "U", "giant_refugees": True, "min_door_h": 4.0}),
    ("skraghoul001", "Kraghoul", "fellgang", "Fellgangs", "pueblo", "scale-model", 372.0, 1514.0, 500, "surface",
     "tungang", "res://fellgang_pueblo.tscn", "--pueblo=kraghoul", "fg.kraghoul", "wr.fells", "WR-G4",
     "SW Labyrinth-rim saddle hybrid pueblo (fg-wc-greathouse + KmArch basalt plinths) welcoming Dalab & mpfb_giant exiles",
     {"dual_kits": ["tungang", "kimr"], "pueblo_shape": "D", "giant_refugees": True, "min_door_h": 4.0}),
    ("fg.barricade", "Barricade", "fellgang", "Fellgangs", "pueblo", "canon-unpinned", 283.0, 1341.0, 150, "surface",
     "tungang", "res://barricade.tscn", "", "wr.barricade", "wr.barricade", "WR-G4",
     "Unique KPUEBLO shape:'bar' pass-wall pueblo across Eastern Firebliss pass with 4.2 m split-portcullis gate & live river culvert",
     {"pueblo_shape": "bar", "min_door_h": 4.2}),
    ("ssunstep0001", "Sunstep Bench", "fellgang", "Fellgangs", "village", "scale-model", 482.0, 1474.0, 450, "surface",
     "tungang", "res://sunstep_bench.tscn", "", "fg.sunstep", "wr.fells", "WR-G4",
     "Carved 5.1e45 warm SE-facing shelf (+960 m) overlooking Cthonos fjord; winter pasture, grain & melinbru terrace",
     {"bench_id": "bench_wildcat_east"}),
    ("fg.fowlers", "The Fowlers", "fellgang", "Fellgangs", "village", "canon-unpinned", 571.0, 1397.0, 150, "surface",
     "tungang", "", "", "wr.fowlers", "wr.fowlers", "WR-G4",
     "Warm cliff-cleft (+2,351 m) 600 m hemp-line egg/honey harvesters trading through hidden door into Tungang Hearth Hold",
     {"ley": "LEY-5", "eye_stone": "es_fowler_rim"}),
    ("fg.icecutters", "The Ice-Cutters", "fellgang", "Fellgangs", "village", "canon-unpinned", 470.0, 1521.0, 150, "surface",
     "tungang", "", "", "wr.icecutters", "wr.icecutters", "WR-G4",
     "Winter lake-ice harvesters sledding blocks to Blakhed & Hearth Hold and stacking ghost-tithe blocks at ruined Cthonos", {}),
    ("fg.drovers", "The Drovers", "fellgang", "Fellgangs", "village", "canon-unpinned", 393.0, 1338.0, 300, "surface",
     "tungang", "", "", "wr.drovers", "wr.drovers", "WR-G4",
     "Winter base launching summer yak/pack-trains to +5,856 m Changthang halite pans (basin:104 & basin:32, ~850 t/yr salt)", {}),
    ("fg.coppersmiths", "The Coppersmiths", "fellgang", "Fellgangs", "village", "canon-unpinned", 320.0, 1248.0, 200, "surface",
     "tungang", "", "", "wr.coppersmiths", "wr.coppersmiths", "WR-G4",
     "Copper Glacier malachite-skarn wire & bus-bar smiths supplying Tungang motor-rewinders", {}),
    ("fg.passkeepers", "The Pass-Keepers", "fellgang", "Fellgangs", "village", "canon-unpinned", 352.0, 1262.0, 150, "surface",
     "tungang", "", "", "wr.passkeepers", "wr.passkeepers", "WR-G4",
     "High river-pass halting-house guides, fishers & Gould Riba gold panners", {}),
    ("s08nld4zx3", "Fellgang Gold Camp", "fellgang", "Fellgangs", "camp", "scale-model", 438.0, 1448.0, 150, "surface",
     "tungang", "", "", "wr.goldcamp", "wr.goldcamp", "WR-G4",
     "Summer-only sluice & adit gold bullion camp 24 km E of Wildcat", {"seasonal_window": [302, 57]}),
    ("s5lwt460n0", "Cthonos", "fellgang", "Ruined", "ruin", "scale-model", 526.0, 1503.0, 0, "surface",
     "ancients", "", "", "s5lwt460n0", "s5lwt460n0", "WR-G4",
     "100%-ruined fjord arcology (0 pop) where Ice-Cutters leave ritual winter ice blocks ('the Cold is owed')", {}),
    ("slonhq0jgv", "The Pile (Cube / Loj Nahn)", "tungang-seam", "Tungang Union", "arcology", "scale-model", 720.0, 1567.0, 1000, "hybrid-arcology",
     "tungang", "res://the_pile.tscn", "", "tg.nahn", "tg.nahn", "WR-G1",
     "Ruined Station #9 Cube arcology (mg_pile_crag LEY-4/LEY-5 nexus): 1,000 Loj Nahn Tungangs above trading w/ Spire-Ledge; Iguana Lizardman gleaners below",
     {"dual_kits": ["ancients", "tungang", "lizardmen"], "ley": "LEY-4", "megalith": "mg_pile_crag"}),
    ("spbzmhdqqd", "Loj Twenny", "tungang-seam", "Tungang Union", "cavern", "scale-model-offset", 445.0, 1266.0, 2000, "subterranean",
     "tungang", "res://loj_twenny.tscn", "", "tg.twenny", "tg.twenny", "WR-G4",
     "Station #3 KCAVERN 3-deck hold under the great shaft (bore km 218; eastern tube_rift_08 portal at model pin 457,1269)", {}),
    ("tg.hearth", "The Hearth Hold", "tungang-seam", "Tungang Union", "cavern", "canon-unpinned", 525.0, 1400.0, 2000, "subterranean",
     "tungang", "res://hearth_hold.tscn", "", "tg.hearth", "tg.hearth", "WR-G4",
     "Geothermal hot-bore CAVE.HOLD under mg_w_mid_fells LEY-5 arch; fed winter ice by Ice-Cutters & eggs by Fowlers",
     {"ley": "LEY-5", "megalith": "mg_w_mid_fells"}),
    ("s4i2tk5zvf", "Tungang Saltpeter Works", "tungang-seam", "Tungang Union", "outpost", "scale-model", 492.0, 1255.0, 150, "subterranean",
     "tungang", "", "", "tg.saltpeter", "tg.saltpeter", "WR-G4",
     "Deep hypogene cave nitre works reached by eastern branch bore (0 surface structures under +9,585 m ice)", {}),
]


def load_wr_hamlets():
    js = (
        "const fs=require('fs'),vm=require('vm');const c={};"
        "vm.runInNewContext(fs.readFileSync(process.argv[1],'utf8'),c);"
        "process.stdout.write(JSON.stringify(c.WR_TUNE.hamlets));"
    )
    out = subprocess.run(
        ["node", "-e", js, os.path.join(REPO, "core", "region", "data", "wr-tune.js")],
        capture_output=True, text=True, encoding="utf-8", check=True,
    ).stdout
    return json.loads(out)


def bilinear(A, px, py):
    h, w = A.shape
    x0, y0 = int(math.floor(px)), int(math.floor(py))
    fx, fy = px - x0, py - y0
    x0, y0 = max(0, min(w - 2, x0)), max(0, min(h - 2, y0))
    return float(
        (A[y0, x0] * (1 - fx) + A[y0, x0 + 1] * fx) * (1 - fy)
        + (A[y0 + 1, x0] * (1 - fx) + A[y0 + 1, x0 + 1] * fx) * fy
    )


def frame(px, py, orig=ORIGIN_PX):
    return round((px - orig[0]) * M_PER_PX, 1), round((py - orig[1]) * M_PER_PX, 1)


def build():
    D = P.load()
    E, _ = P.heights(D)
    whas, wlev = P.water_levels(D)
    E = np.asarray(E, float)
    sett = {s["id"]: s for s in P.settlements()}
    wr_hamlets = load_wr_hamlets()

    rows = []

    def add_row(sid, name, domain, polity, kind, pin_src, px, py, pop, layer, kit, scene, sargs, sim_id, tune_id, wave, note, extra=None):
        x, z = frame(px, py, ORIGIN_PX)
        sx, sz = frame(px, py, SIM_ORIGIN_PX)
        r = MOUNT_R[kind]
        seat_m = bilinear(E, px, py)
        rec = {
            "id": sid,
            "name": name,
            "domain": domain,
            "polity": polity,
            "kind": kind,
            "pin_src": pin_src,
            "pin_px": [float(px), float(py)],
            "x": x,
            "z": z,
            "sim_x": sx,
            "sim_z": sz,
            "seat_m": round(seat_m, 2),
            "seat_src": "scale model 5.1e45 2 km/px bilinear",
            "layer": layer,
            "people": int(pop),
            "mount_r": r,
            "drop_r": round(r * DROP_K),
            "kit": kit,
            "scene": scene,
            "scene_args": sargs,
            "sim_id": sim_id,
            "tune_id": tune_id,
            "wave": wave,
            "note": note,
        }
        if sid in KNOWN_PIN_OFFSETS:
            rec["model_pin_px"] = KNOWN_PIN_OFFSETS[sid]["model_px"]
        if extra:
            rec.update(extra)
        rows.append(rec)

    for tup in SITES:
        add_row(*tup)

    # Fold in all 12 Blakhed Rim Fellgang hamlets directly from WR_TUNE.hamlets
    for hrow in wr_hamlets:
        hid, hname, hpx, hpy, hfocus, hpop = hrow[0], hrow[1], float(hrow[2]), float(hrow[3]), hrow[4], int(hrow[5])
        add_row(
            hid, hname, "fellgang", "Fellgangs", "hamlet", "wr-tune-hamlet", hpx, hpy, hpop, "surface",
            "tungang", "", "", hid, hid, "WR-G4",
            f"Blakhed rim {hfocus} hamlet (stream_villages.gd, 22-hamlet-fellgang.js)",
            {"focus": hfocus, "parent": "sblakhed001"},
        )

    by_domain = {}
    for r in rows:
        by_domain[r["domain"]] = by_domain.get(r["domain"], 0) + 1

    doc = {
        "format": "krator-west-rift-town-table",
        "version": 1,
        "from": "openworld/west-rift-sphere/tools/bake_west_rift_sites.py",
        "scale_model": "5.1e45",
        "frame": {
            "origin_px": list(ORIGIN_PX),
            "sim_origin_px": list(SIM_ORIGIN_PX),
            "m_per_px": M_PER_PX,
            "note": "x,z are metres east/south of West-Rift sphere origin px 520,1450; sim_x,sim_z match WR_TUNE / LZ_TUNE / SOUTH_JOIN (px 1191,1569)",
        },
        "mount_r_by_kind": MOUNT_R,
        "known_pin_offsets": KNOWN_PIN_OFFSETS,
        "domain_counts": by_domain,
        "count": len(rows),
        "towns": rows,
    }
    return doc, (E, whas, wlev, sett)


def checks(tab, ctx):
    """Run every invariant with a paired negative check proving the detector catches violations."""
    E, whas, wlev, sett = ctx
    rows = tab["towns"]
    fails = []

    def c_ids(rs):
        ids = [r["id"] for r in rs]
        return len(ids) == len(set(ids)) and all(ids)

    def c_pins_and_stale(rs):
        bad = []
        for r in rs:
            rid = r["id"]
            if r["pin_src"] == "scale-model":
                if rid not in sett:
                    bad.append(rid + ":missing-on-model")
                elif [float(sett[rid]["px"]), float(sett[rid]["py"])] != r["pin_px"]:
                    bad.append(rid + ":mismatch")
            elif r["pin_src"] == "scale-model-offset":
                if rid not in sett or rid not in KNOWN_PIN_OFFSETS:
                    bad.append(rid + ":missing-offset-doc")
                elif [float(sett[rid]["px"]), float(sett[rid]["py"])] != KNOWN_PIN_OFFSETS[rid]["model_px"]:
                    bad.append(rid + ":model-pin-moved")
            for sp in STALE.get(rid, []):
                if abs(r["pin_px"][0] - sp[0]) < 0.01 and abs(r["pin_px"][1] - sp[1]) < 0.01:
                    bad.append(rid + ":stale")
        return bad

    def c_dry_surface(rs):
        """Every surface/cliff-riser/hybrid-arcology seat stands on dry land (not drowned under a scale-model lake/sea)."""
        bad = []
        for r in rs:
            if r["layer"] in ("subterranean", "bore-portal"):
                continue
            ix, iy = int(round(r["pin_px"][0])), int(round(r["pin_px"][1]))
            if whas[iy, ix] and not (E[iy, ix] > wlev[iy, ix]):
                bad.append(f"{r['id']}({r['pin_px'][0]},{r['pin_px'][1]})")
        return bad

    def c_valid_kits(rs):
        manifest_path = os.path.join(REPO, "kits", "kits-manifest.json")
        if not os.path.isfile(manifest_path):
            return ["kits-manifest.json missing"]
        mkits = set(json.load(open(manifest_path, encoding="utf-8")).get("kits", {}).keys())
        bad = []
        for r in rs:
            if r["kit"] not in mkits:
                bad.append(f"{r['id']}:{r['kit']}")
            for dk in r.get("dual_kits", []):
                if dk not in mkits:
                    bad.append(f"{r['id']}:dual:{dk}")
        return bad

    def c_domains_complete(rs):
        names = {r["name"] for r in rs}
        must = {
            "Basilisk", "Gila", "Skink", "Iguana", "The Tubes", "Caiman", "Draco", "Tuatara", "Komodo",
            "Nulab", "Ledge", "Shelf", "Kouldmauf", "Chimsfod", "Silbabruk", "Kopafol", "Benchhold", "Chimes", "Dalab Grove Camp",
            "High-Eave", "Sun-Shelf", "Cleft-Town", "Spire-Ledge", "Vent-Gallery",
            "Hall of Heroes", "Tawn Geid", "K1 Tawn Leig Geid", "K2 Tawn Shwfl", "K3 Tawn Padyg", "K4 Tawn Ffair",
            "K5 Tawn Wo'r", "K6 Tawn Rog", "K7 Tawn Nob", "K8 Tawn Sawt",
            "Blakhed", "Wildcat", "Skalphorn", "Kraghoul", "Barricade", "Sunstep Bench",
            "The Fowlers", "The Ice-Cutters", "The Drovers", "The Coppersmiths", "The Pass-Keepers",
            "Loj Twenny", "The Hearth Hold", "The Pile (Cube / Loj Nahn)",
        }
        miss = sorted(must - names)
        if sum(1 for r in rs if r["pin_src"] == "wr-tune-hamlet") != 12:
            miss.append("12-wr-tune-hamlets")
        return miss

    def c_finite_fields(rs):
        need = ("id", "name", "domain", "kind", "pin_px", "x", "z", "sim_x", "sim_z", "seat_m", "mount_r", "kit", "sim_id", "wave")
        bad = []
        for r in rs:
            if any(k not in r for k in need):
                bad.append(r.get("id", "?") + ":missing-field")
                continue
            for nk in ("x", "z", "sim_x", "sim_z", "seat_m", "mount_r"):
                if not math.isfinite(float(r[nk])):
                    bad.append(r["id"] + ":nonfinite:" + nk)
            if r["mount_r"] <= 0:
                bad.append(r["id"] + ":mount_r")
        return bad

    def check(name, ok, neg_ok):
        line = "%s %s (negative %s)" % (
            "PASS" if ok else "FAIL",
            name,
            "fails as it should" if not neg_ok else "PASSED: check is blind!",
        )
        print(line)
        if not ok or neg_ok:
            fails.append(name)

    check("ids unique", c_ids(rows), c_ids(rows + [copy.deepcopy(rows[0])]))

    neg_stale = copy.deepcopy(rows)
    for r in neg_stale:
        if r["id"] == "slrodrkrls":
            r["pin_px"] = [765.0, 1596.0]
            break
    bad_pins = c_pins_and_stale(rows)
    if bad_pins:
        print("  pin/stale issues:", bad_pins)
    check("model pins exact & zero stale coordinates", not bad_pins, not c_pins_and_stale(neg_stale))

    neg_wet = copy.deepcopy(rows)
    neg_wet[0]["pin_px"] = [653.0, 1488.0]  # Gila's soda lake (-1795 m under -1723 m water surface)
    bad_wet = c_dry_surface(rows)
    if bad_wet:
        print("  submerged surface seats:", bad_wet)
    check("every surface settlement seated on dry land", not bad_wet, not c_dry_surface(neg_wet))

    neg_kit = copy.deepcopy(rows)
    neg_kit[0]["kit"] = "nonexistent-kit-xyz"
    bad_kits = c_valid_kits(rows)
    if bad_kits:
        print("  invalid kits:", bad_kits)
    check("every kit & dual_kit registered in kits-manifest.json", not bad_kits, not c_valid_kits(neg_kit))

    neg_dom = [r for r in rows if r["name"] != "High-Eave"]
    bad_dom = c_domains_complete(rows)
    if bad_dom:
        print("  missing canon sites:", bad_dom)
    check("all 5 West-Rift settlement domains & 12 Blakhed hamlets present", not bad_dom, not c_domains_complete(neg_dom))

    neg_fin = copy.deepcopy(rows)
    neg_fin[0]["mount_r"] = 0.0
    check("all required numeric & mount fields finite", not c_finite_fields(rows), not c_finite_fields(neg_fin))

    return fails


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--check", action="store_true", help="run checks only without writing JSON")
    args = ap.parse_args()
    tab, ctx = build()
    fails = checks(tab, ctx)
    if fails:
        print("FAILED: " + ", ".join(fails))
        return 1
    if not args.check:
        os.makedirs(os.path.dirname(OUT), exist_ok=True)
        with open(OUT, "w", encoding="utf-8", newline="\n") as fh:
            json.dump(tab, fh, ensure_ascii=False, indent=2, allow_nan=False)
            fh.write("\n")
        print("wrote %s: %d sites across %s" % (
            os.path.relpath(OUT, REPO).replace(os.sep, "/"),
            tab["count"],
            tab["domain_counts"],
        ))
    print("ALL CHECKS PASS (%d West Rift sites verified)" % tab["count"])
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
