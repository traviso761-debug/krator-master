import sys

with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

# 1. Update knownAreaColors
old_kac = """const knownAreaColors = {
  'ancients-valley': '#f59e0b',
  'hyperjungle': 'var(--c1)',
  'savannah': 'var(--c0)',
  'swhighlands': '#8b5cf6',
  'wouterwall': '#ef4444',
  'ruins': '#ec4899',
  'canyon': '#10b981',
  'lake': '#06b6d4',
  'all': '#64748b'
};"""

new_kac = """const knownAreaColors = {
  'ancients-valley': '#f59e0b',
  'hyperjungle': '#10b981',
  'savannah': '#eab308',
  'nwlowlands': '#38bdf8',
  'swlowlands': '#34d399',
  'nhighlands': '#818cf8',
  'shighlands': '#a78bfa',
  'ehighlands': '#fb923c',
  'swhighlands': '#8b5cf6',
  'badlands': '#d97706',
  'sebasin': '#f59e0b',
  'outland': '#84cc16',
  'riftrim': '#f43f5e',
  'riftfloor': '#e11d48',
  'riftvalleys': '#be123c',
  'godthrone': '#dc2626',
  'airlessrim': '#94a3b8',
  'nwouterwall': '#60a5fa',
  'farside': '#2dd4bf',
  'wouterwall': '#ef4444',
  'korona': '#c084fc',
  'eastabyss': '#6366f1',
  'arcology': '#38bdf8',
  'underground': '#78716c',
  'floodlands': '#0284c7',
  'volcano': '#b91c1c',
  'caustic-catch': '#14b8a6',
  'the-cut': '#f97316',
  'ring-sea': '#06b6d4',
  'ruins': '#ec4899',
  'canyon': '#059669',
  'lake': '#0284c7',
  'all': '#64748b'
};"""

if old_kac not in text:
    print("ERROR: old_kac not found")
    sys.exit(1)
text = text.replace(old_kac, new_kac)

# 2. Update bSelect area preset list in Soundscape Blender
old_bselect = """    [
      ['', 'Preset area...'],
      ['ancients-valley', "Ancient's Valley"],
      ['hyperjungle', 'Hyperjungle'],
      ['savannah', 'Savannah'],
      ['swhighlands', 'SW Highlands'],
      ['wouterwall', 'W Outer Wall'],
      ['ruins', 'Ruins'],
      ['canyon', 'Canyon'],
      ['lake', 'Valley Lake'],
      ['all', 'Global / All']
    ]"""

new_bselect = """    [
      ['', 'Preset area...'],
      ['ancients-valley', "Ancient's Valley"],
      ['hyperjungle', 'Hyperjungle'],
      ['savannah', 'Savannah'],
      ['nwlowlands', 'NW Lowlands'],
      ['swlowlands', 'SW Lowlands'],
      ['nhighlands', 'N Highlands'],
      ['shighlands', 'S Highlands'],
      ['ehighlands', 'E Highlands'],
      ['swhighlands', 'SW Highlands'],
      ['badlands', 'Badlands'],
      ['sebasin', 'SE Basin'],
      ['outland', 'Outland'],
      ['riftrim', 'Rift Rim'],
      ['riftfloor', 'Rift Floor'],
      ['riftvalleys', 'Rift Valleys'],
      ['godthrone', 'Godthrone'],
      ['airlessrim', 'Airless Rim'],
      ['nwouterwall', 'NW Outer Wall'],
      ['farside', 'Farside'],
      ['wouterwall', 'W Outer Wall'],
      ['korona', 'Korona'],
      ['eastabyss', 'East Abyss'],
      ['the-cut', 'The Cut'],
      ['caustic-catch', 'Caustic Catch'],
      ['underground', 'Underground / Tungangs'],
      ['floodlands', 'Ruined Floodlands'],
      ['volcano', 'Throne Volcano'],
      ['ring-sea', 'Ring Sea'],
      ['ruins', 'Ruins'],
      ['canyon', 'Canyon'],
      ['lake', 'Valley Lake'],
      ['all', 'Global / All']
    ]"""

if old_bselect not in text:
    print("ERROR: old_bselect not found")
    sys.exit(1)
text = text.replace(old_bselect, new_bselect)

# 3. Add all 19 biome presets to BIOME_PRESETS
new_biomes_dict = """  'nwlowlands': {
    id: 'nwlowlands',
    name: 'NW Lowlands (Western Plains & Meadow Winds)',
    category: 'biome',
    env: {
      duckVol: 0.35,
      tracks: [
        {
          id: 'env_nwl_wind',
          clip: 'adobe-ambience-nature-field-windy-02',
          name: 'Lowland Grassland Wind Bed',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        },
        {
          id: 'env_nwl_frogs',
          clip: 'dailysounds-frogs-trilling',
          name: 'Riverbed Frogs Trilling',
          vol: 0.55,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        },
        {
          id: 'env_nwl_crickets',
          clip: 'nps-crickets',
          name: 'Prairie Crickets Choir',
          vol: 0.50,
          continuous: true,
          stackable: true,
          fadeIn: 2.5,
          fadeOut: 2.5
        }
      ]
    },
    stings: [
      {
        id: 'sting_nwl_pluck',
        clip: 'kenney-jingles-pizzi-01',
        name: 'Meadow Pluck Sting',
        vol: 0.75,
        interval: 240,
        jitterPct: 40,
        chance: 80,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.6
      }
    ]
  },
  'swlowlands': {
    id: 'swlowlands',
    name: 'SW Lowlands (Warm Humid Marsh & Wetland Edge)',
    category: 'biome',
    env: {
      duckVol: 0.35,
      tracks: [
        {
          id: 'env_swl_swamp',
          clip: 'adobe-weather-ambience-after-rain-drizzle-distant-thunder-insects-swamp-01',
          name: 'Humid Marsh Edge & Distant Thunder',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 3.5,
          fadeOut: 3.5
        },
        {
          id: 'env_swl_insects',
          clip: 'pixabay-jungle-crickets-noise-408791',
          name: 'Wetland Insects Chorus',
          vol: 0.55,
          continuous: true,
          stackable: true,
          fadeIn: 2.5,
          fadeOut: 2.5
        }
      ]
    },
    stings: [
      {
        id: 'sting_swl_frog',
        clip: 'dailysounds-frogs-trilling',
        name: 'Marsh Bullfrog Call',
        vol: 0.80,
        interval: 180,
        jitterPct: 35,
        chance: 85,
        pitch: -2,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'nhighlands': {
    id: 'nhighlands',
    name: 'N Highlands (Cold Dry Steppe & Mountain Winds)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_nh_wind',
          clip: 'lotsofsounds-fs-69512',
          name: 'High Steppe Winter Wind Whistling',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        },
        {
          id: 'env_nh_field',
          clip: 'adobe-ambience-nature-field-windy-02',
          name: 'Mountain Pass Draft',
          vol: 0.60,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_nh_cicada',
        clip: 'freesound-desert-night-cicadas-dune-crickets',
        name: 'Highland Dune Cicadas',
        vol: 0.75,
        interval: 260,
        jitterPct: 40,
        chance: 80,
        pitch: 1,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'shighlands': {
    id: 'shighlands',
    name: 'S Highlands (Torrential Rain Wall & Cascade Roar)',
    category: 'biome',
    env: {
      duckVol: 0.35,
      tracks: [
        {
          id: 'env_sh_cascade',
          clip: 'mixkit-calm-thunderstorm-jungle-2415',
          name: 'Rain Wall & Cascade Torrent Roar',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 3.5,
          fadeOut: 3.5
        },
        {
          id: 'env_sh_wind',
          clip: 'adobe-ambience-nature-field-windy-02',
          name: 'Crag Mountain Gust Bed',
          vol: 0.60,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_sh_splash',
        clip: 'adobe-liquid-mud-dropped-wet-splash-hard-03',
        name: 'Cliff Splash & Wet Landslide',
        vol: 0.80,
        interval: 200,
        jitterPct: 40,
        chance: 80,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.6
      }
    ]
  },
  'ehighlands': {
    id: 'ehighlands',
    name: 'E Highlands (Inner Wall Altiplano & Banded Rock)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_eh_wind',
          clip: 'adobe-ambience-nature-field-windy-02',
          name: 'Altiplano Dry East Wind Bed',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        },
        {
          id: 'env_eh_cicada',
          clip: 'ia-cicada-loud-song',
          name: 'Banded Rock Cicada Drone',
          vol: 0.55,
          continuous: true,
          stackable: true,
          fadeIn: 2.5,
          fadeOut: 2.5
        }
      ]
    },
    stings: [
      {
        id: 'sting_eh_pluck',
        clip: 'kenney-jingles-pizzi-01',
        name: 'High Altiplano Pluck',
        vol: 0.75,
        interval: 240,
        jitterPct: 40,
        chance: 80,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'badlands': {
    id: 'badlands',
    name: 'Badlands (Scablands, Coulees & Desolate Basalt)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_bl_wind',
          clip: 'adobe-ambience-nature-field-windy-02',
          name: 'Coulee Canyon Dry Gale Bed',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        },
        {
          id: 'env_bl_rattle',
          clip: 'lotsofsounds-fs-268580',
          name: 'Scabland Rattle Shaker Ambience',
          vol: 0.55,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_bl_pluck',
        clip: 'lotsofsounds-fs-260873',
        name: 'Badland Desolate Pluck Motif',
        vol: 0.80,
        interval: 220,
        jitterPct: 35,
        chance: 85,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'sebasin': {
    id: 'sebasin',
    name: 'SE Basin (Salt Flats, Ancient Dam Breach & Dry Lakes)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_seb_wind',
          clip: 'adobe-ambience-nature-field-windy-02',
          name: 'Salt Flat Basin Hollow Draft',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 3.5,
          fadeOut: 3.5
        },
        {
          id: 'env_seb_glass',
          clip: 'lotsofsounds-fs-322990',
          name: 'Dry Lakebed Glass Aquaphone Resonance',
          vol: 0.60,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_seb_bowl',
        clip: 'lotsofsounds-fs-204915',
        name: 'Salt Basin Singing Bowl Shimmer',
        vol: 0.80,
        interval: 280,
        jitterPct: 40,
        chance: 85,
        pitch: 0,
        pitchVar: 1.5,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'outland': {
    id: 'outland',
    name: 'Outland (Endless Frontier Savanna & Beast Herds)',
    category: 'biome',
    env: {
      duckVol: 0.35,
      tracks: [
        {
          id: 'env_out_wind',
          clip: 'adobe-ambience-nature-field-windy-02',
          name: 'Frontier Open Horizon Prairie Wind',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        },
        {
          id: 'env_out_herd',
          clip: 'adobe-aurochs-bison-herd',
          name: 'Wandering Aurochs Beast Herd Distant Shuffling',
          vol: 0.60,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_out_pluck',
        clip: 'kenney-jingles-pizzi-01',
        name: 'Outland Horizon Pluck',
        vol: 0.75,
        interval: 260,
        jitterPct: 40,
        chance: 80,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'riftrim': {
    id: 'riftrim',
    name: 'Rift Rim (Precipitous Cliff Edge & Thermal Updrafts)',
    category: 'biome',
    env: {
      duckVol: 0.35,
      tracks: [
        {
          id: 'env_rr_rumble',
          clip: 'adobe-drone-production-element-imaging-atonal-steady-constant-heavy-rumble-0',
          name: 'Yawning Tectonic Void Low Rumble',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        },
        {
          id: 'env_rr_wind',
          clip: 'adobe-ambience-nature-field-windy-02',
          name: 'Precipice Updraft Gale Bed',
          vol: 0.65,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_rr_clatter',
        clip: 'lotsofsounds-fs-103998',
        name: 'Gorge Rock Clatter',
        vol: 0.80,
        interval: 160,
        jitterPct: 35,
        chance: 85,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.6
      }
    ]
  },
  'riftfloor': {
    id: 'riftfloor',
    name: 'Rift Floor (Subterranean Depths & High Pressure Magma)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_rf_tunnel',
          clip: 'lotsofsounds-fs-260999',
          name: 'Rift Floor Deep Ambient Sub-Bass Drone',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        },
        {
          id: 'env_rf_boiling',
          clip: 'lotsofsounds-fs-366159',
          name: 'Atmospheric Heavy Pressure & Boiling Mud',
          vol: 0.65,
          continuous: true,
          stackable: true,
          fadeIn: 3.5,
          fadeOut: 3.5
        }
      ]
    },
    stings: [
      {
        id: 'sting_rf_vent',
        clip: 'lotsofsounds-fs-222642',
        name: 'Subterranean Sulfur Eruption Roar',
        vol: 0.85,
        interval: 180,
        jitterPct: 40,
        chance: 90,
        pitch: -2,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'riftvalleys': {
    id: 'riftvalleys',
    name: 'Rift Valleys (Extradimensional Screech & Unearthly Dissonance)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_rv_screech',
          clip: 'lotsofsounds-fs-197302',
          name: 'Bowed Metal Extradimensional Screech Drone',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        },
        {
          id: 'env_rv_pressure',
          clip: 'lotsofsounds-fs-213914',
          name: 'Submerged Distortion Cello Pressure',
          vol: 0.65,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_rv_alien',
        clip: 'pixabay-robo-alien-menace_cybernetic-alien-creature_fnx-sound-28',
        name: 'Extradimensional Reptilian Menace',
        vol: 0.85,
        interval: 180,
        jitterPct: 35,
        chance: 85,
        pitch: -1,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'godthrone': {
    id: 'godthrone',
    name: 'Godthrone (Titanium Shield Volcano Caldera & Thermal Roar)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_gt_boiling',
          clip: 'lotsofsounds-fs-366159',
          name: 'Titanium Shield Volcano Magma Rumble',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        },
        {
          id: 'env_gt_fire',
          clip: 'lotsofsounds-fs-363092',
          name: 'Thermal Caldera Heat & Log Fire Crackle',
          vol: 0.60,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_gt_vent',
        clip: 'lotsofsounds-fs-222642',
        name: 'Summit Vent Eruption Roar',
        vol: 0.85,
        interval: 160,
        jitterPct: 35,
        chance: 90,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      },
      {
        id: 'sting_gt_anvil',
        clip: 'lotsofsounds-fs-703642',
        name: 'Godthrone Anvil Hammer Strikes',
        vol: 0.80,
        interval: 220,
        jitterPct: 40,
        chance: 85,
        pitch: 0,
        pitchVar: 1.5,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'airlessrim': {
    id: 'airlessrim',
    name: 'Airless Rim (Class O Vacuum Wall & Suit Radio Hum)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_ar_breath',
          clip: 'adobe-human-breathe-through-tube-01',
          name: 'Suit Respiration & Vacuum Atmosphere Hum',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        },
        {
          id: 'env_ar_static',
          clip: 'lotsofsounds-fs-326869',
          name: 'Cosmic Static & Space Modular Noise',
          vol: 0.55,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_ar_ping',
        clip: 'lotsofsounds-fs-215415',
        name: 'Cosmic Sonar Telemetry Ping',
        vol: 0.80,
        interval: 220,
        jitterPct: 35,
        chance: 85,
        pitch: 0,
        pitchVar: 1.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'nwouterwall': {
    id: 'nwouterwall',
    name: 'NW Outer Wall (Yeti Kingdom Glacial Battlements & Ice Howl)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_nwo_wind',
          clip: 'lotsofsounds-fs-69512',
          name: 'Freezing Blizzard Mountain Howl',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        },
        {
          id: 'env_nwo_glass',
          clip: 'lotsofsounds-fs-322990',
          name: 'Glacial Ice Memory Aquaphone Drone',
          vol: 0.65,
          continuous: true,
          stackable: true,
          fadeIn: 3.5,
          fadeOut: 3.5
        }
      ]
    },
    stings: [
      {
        id: 'sting_nwo_yeti',
        clip: 'adobe-horror-water-creature-gurgling-01',
        name: 'Distant Yeti Frost Roar',
        vol: 0.80,
        interval: 200,
        jitterPct: 40,
        chance: 85,
        pitch: -2,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.6
      }
    ]
  },
  'farside': {
    id: 'farside',
    name: 'Farside (Farport Ocean Coast & Alien Marine Flora)',
    category: 'biome',
    env: {
      duckVol: 0.35,
      tracks: [
        {
          id: 'env_far_surf',
          clip: 'adobe-ambience-ocean-shore-01',
          name: 'Heavy Ocean Surf & Coastal Gale Bed',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 3.5,
          fadeOut: 3.5
        },
        {
          id: 'env_far_rain',
          clip: 'adobe-weather-ambience-after-rain-drizzle-distant-thunder-insects-swamp-01',
          name: 'Coastal Rain & Maritime Drizzle',
          vol: 0.60,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_far_pluck',
        clip: 'kenney-jingles-pizzi-01',
        name: 'Farport Harbor Pluck Sting',
        vol: 0.75,
        interval: 220,
        jitterPct: 40,
        chance: 80,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'wouterwall': {
    id: 'wouterwall',
    name: 'W Outer Wall (Loess Slump Terraces & Box Canyon Wind)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_wow_wind',
          clip: 'adobe-ambience-nature-field-windy-02',
          name: 'Slump Canyon Heavy Wind Bed',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        },
        {
          id: 'env_wow_hum',
          clip: 'adobe-drone-production-element-imaging-flange-low-tones-electrical-hum-01',
          name: 'Flanged Arcology Loess Harmonic Hum',
          vol: 0.60,
          continuous: true,
          stackable: true,
          fadeIn: 3.5,
          fadeOut: 3.5
        }
      ]
    },
    stings: [
      {
        id: 'sting_wow_rock',
        clip: 'adobe-weapon-broad-sword-drop-on-stone-01',
        name: 'Box Canyon Sturzstrom Rockfall',
        vol: 0.80,
        interval: 180,
        jitterPct: 35,
        chance: 85,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.6
      }
    ]
  },
  'swhighlands': {
    id: 'swhighlands',
    name: 'SW Highlands (Fungal Forest, Landslide Lake & Rain Wall)',
    category: 'biome',
    env: {
      duckVol: 0.35,
      tracks: [
        {
          id: 'env_swh_cascade',
          clip: 'mixkit-calm-thunderstorm-jungle-2415',
          name: 'SW Highlands Rain Wall & Cascade Roar',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 3.5,
          fadeOut: 3.5
        },
        {
          id: 'env_swh_frogs',
          clip: 'dailysounds-frogs-trilling',
          name: 'Wet Fungal Forest Frogs',
          vol: 0.60,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_swh_stomp',
        clip: 'lotsofsounds-fs-180015',
        name: 'Mycelial Underground Stomp Pulse',
        vol: 0.85,
        interval: 200,
        jitterPct: 35,
        chance: 85,
        pitch: -1,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'korona': {
    id: 'korona',
    name: 'Korona (Volcanic Corona Tepuis & Tonal Winds)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_kor_synth',
          clip: 'lotsofsounds-fs-722399',
          name: 'Luminous Mystical Corona Atmospheric Pad',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        },
        {
          id: 'env_kor_voice',
          clip: 'lotsofsounds-fs-476663',
          name: 'Tonal Syllable Wind Whispers',
          vol: 0.55,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_kor_telemetry',
        clip: 'lotsofsounds-fs-414402',
        name: 'Tepui Fissure Telemetry Whistle',
        vol: 0.80,
        interval: 180,
        jitterPct: 35,
        chance: 85,
        pitch: 1,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'eastabyss': {
    id: 'eastabyss',
    name: 'East Abyss (Yawning Bottomless Void & Abyss Wind)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_ea_rumble',
          clip: 'adobe-drone-production-element-imaging-atonal-steady-constant-heavy-rumble-0',
          name: 'Abyssal Bottomless Void Low Frequency Rumble',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 4.5,
          fadeOut: 4.5
        },
        {
          id: 'env_ea_tunnel',
          clip: 'lotsofsounds-fs-260999',
          name: 'Cavernous Sub-Bass Void Drone',
          vol: 0.65,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_ea_bowl',
        clip: 'lotsofsounds-fs-204915',
        name: 'Abyss Singing Bowl Chime',
        vol: 0.80,
        interval: 240,
        jitterPct: 40,
        chance: 85,
        pitch: -2,
        pitchVar: 1.5,
        pan: 0,
        panVar: 0.5
      }
    ]
  },"""

# Insert new biomes right into BIOME_PRESETS
target_bp = "const BIOME_PRESETS = {\n  'ancients-valley': {"
if target_bp not in text:
    print("ERROR: target_bp not found")
    sys.exit(1)

text = text.replace(target_bp, "const BIOME_PRESETS = {\n" + new_biomes_dict + "\n  'ancients-valley': {")

# 4. Update syncSoundtrackPresetOptions to render optgroups cleanly
old_sync_b = """    const bGroup = el('optgroup'); bGroup.label = 'Biomes & Regions (Layer 1)';
    Object.values(BIOME_PRESETS).forEach(b => {
      const opt = el('option', '', esc(b.name));
      opt.value = b.id;
      bGroup.appendChild(opt);
    });
    bSel.appendChild(bGroup);"""

new_sync_b = """    // Categorized optgroups for Layer 1 Biomes
    const groups = [
      { label: 'World Regions & Lowlands', ids: ['nwlowlands', 'swlowlands', 'sebasin', 'badlands', 'outland', 'eastabyss'] },
      { label: 'Highlands & Mesas', ids: ['nhighlands', 'shighlands', 'ehighlands', 'swhighlands', 'korona'] },
      { label: 'Walls, Rims & Volcanoes', ids: ['godthrone', 'airlessrim', 'nwouterwall', 'wouterwall', 'riftrim', 'riftfloor', 'riftvalleys', 'farside'] },
      { label: 'Flagship Ecosystems', ids: ['ancients-valley', 'hyperjungle', 'savannah', 'the-cut', 'caustic-catch', 'ring-sea', 'underground', 'floodlands'] }
    ];

    groups.forEach(g => {
      const optG = el('optgroup'); optG.label = g.label;
      g.ids.forEach(id => {
        const b = BIOME_PRESETS[id];
        if (b) {
          const opt = el('option', '', esc(b.name));
          opt.value = b.id;
          optG.appendChild(opt);
        }
      });
      if (optG.children.length) bSel.appendChild(optG);
    });"""

if old_sync_b not in text:
    print("ERROR: old_sync_b not found")
    sys.exit(1)
text = text.replace(old_sync_b, new_sync_b)

with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'w', encoding='utf-8') as f:
    f.write(text)

print("Successfully added all 19 biome categories to template.html!")
