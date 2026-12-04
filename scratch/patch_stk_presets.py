import sys

with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

# Read the BIOME_PRESETS and CULTURE_PRESETS code
presets_code = """
const BIOME_PRESETS = {
  'hyperjungle': {
    id: 'hyperjungle',
    name: 'Hyperjungle (Canopy & Night Crickets)',
    category: 'biome',
    env: {
      duckVol: 0.35,
      tracks: [
        {
          id: 'env_hj_canopy',
          clip: 'pixabay-rainforest-canopy-atmosphere-456937',
          name: 'Rainforest Canopy Atmosphere',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        },
        {
          id: 'env_hj_frogs',
          clip: 'dailysounds-frogs-trilling',
          name: 'Wetland Frogs Trilling',
          vol: 0.60,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        },
        {
          id: 'env_hj_crickets',
          clip: 'pixabay-jungle-crickets-noise-408791',
          name: 'Jungle Night Crickets',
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
        id: 'sting_hj_birds',
        clip: 'pixabay-tropical-birds-chirping-canopy-74552',
        name: 'Tropical Birds Canopy Call',
        vol: 0.80,
        interval: 180,
        jitterPct: 40,
        chance: 85,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.6
      }
    ]
  },
  'desert-highlands': {
    id: 'desert-highlands',
    name: 'Desert Highlands (Arid Scrub & Gale Wind)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_dh_wind',
          clip: 'adobe-ambience-nature-field-windy-02',
          name: 'Arid Prairie Gale Wind Bed',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        },
        {
          id: 'env_dh_cicadas',
          clip: 'freesound-desert-night-cicadas-dune-crickets',
          name: 'Dune Night Crickets & Cicadas',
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
        id: 'sting_dh_rattle',
        clip: 'lotsofsounds-fs-268580',
        name: 'Desert Rattlesnake Rattle Buzz',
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
  'arcology': {
    id: 'arcology',
    name: 'Ancient Arcologies (Modular Synths & Telemetry)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_arc_modular',
          clip: 'lotsofsounds-fs-453199',
          name: 'Eurorack Modular Synth Pulse Loop',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        },
        {
          id: 'env_arc_static',
          clip: 'lotsofsounds-fs-326869',
          name: 'Modular Synth Static (Degraded Tape)',
          vol: 0.50,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        },
        {
          id: 'env_arc_geiger',
          clip: 'pixabay-sci-fi-geiger-mono-222759',
          name: 'Sci-Fi Geiger Radiation Detector',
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
        id: 'sting_arc_telemetry',
        clip: 'lotsofsounds-fs-414402',
        name: 'Beep Machine Telemetry & Chirps',
        vol: 0.80,
        interval: 180,
        jitterPct: 35,
        chance: 90,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.6
      },
      {
        id: 'sting_arc_ping',
        clip: 'lotsofsounds-fs-215415',
        name: 'Synthesized Sonar Ping',
        vol: 0.75,
        interval: 300,
        jitterPct: 40,
        chance: 85,
        pitch: 0,
        pitchVar: 1.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'underground': {
    id: 'underground',
    name: 'Underground / Tungangs (Sub-Bass Drones & Rail Resonance)',
    category: 'biome',
    env: {
      duckVol: 0.35,
      tracks: [
        {
          id: 'env_ug_tunnel',
          clip: 'lotsofsounds-fs-260999',
          name: 'Tunnel Sub-Bass Ambient Dark Drone',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        },
        {
          id: 'env_ug_vents',
          clip: 'lotsofsounds-fs-615447',
          name: 'Whistling Ventilation Ducts',
          vol: 0.60,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        },
        {
          id: 'env_ug_train',
          clip: 'lotsofsounds-fs-166086',
          name: 'Desert Train Passing Rail Vibration',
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
        id: 'sting_ug_anvil',
        clip: 'lotsofsounds-fs-703642',
        name: 'Medieval Blacksmith Anvil & Hammer',
        vol: 0.80,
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
  'floodlands': {
    id: 'floodlands',
    name: 'Ruined Floodlands & Dried Lakes (Bowed Aquaphone & Desolate Wind)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_fl_wind',
          clip: 'lotsofsounds-fs-69512',
          name: 'Winter Wind Whistling Desolate Expanse',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        },
        {
          id: 'env_fl_aquaphone',
          clip: 'lotsofsounds-fs-322990',
          name: 'Glass Aquaphone Drone (Ice & Water Memory)',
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
        id: 'sting_fl_bowl',
        clip: 'lotsofsounds-fs-204915',
        name: 'Tuned Singing Bowl Resonance',
        vol: 0.80,
        interval: 300,
        jitterPct: 40,
        chance: 85,
        pitch: 0,
        pitchVar: 1.5,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'volcano': {
    id: 'volcano',
    name: 'Throne Volcano (Boiling Acid & Log Fire Thermal Crackle)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_volc_rumble',
          clip: 'lotsofsounds-fs-366159',
          name: 'Underwater Boiling Acid / Low Earth Rumble',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        },
        {
          id: 'env_volc_fire',
          clip: 'lotsofsounds-fs-363092',
          name: 'Log Fire & Thermal Crackle',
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
        id: 'sting_volc_vent',
        clip: 'lotsofsounds-fs-222642',
        name: 'Hydrothermal Vent Eruption Roar',
        vol: 0.85,
        interval: 180,
        jitterPct: 40,
        chance: 85,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'caustic-catch': {
    id: 'caustic-catch',
    name: 'Caustic Catch (Chemical Soup & Submerged Fluid Pressure)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_cc_bubbling',
          clip: 'lotsofsounds-fs-366159',
          name: 'Bubbling Chemical Acid Soup',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        },
        {
          id: 'env_cc_pressure',
          clip: 'lotsofsounds-fs-213914',
          name: 'Submerged Bowed Cello Fluid Pressure',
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
        id: 'sting_cc_vent',
        clip: 'lotsofsounds-fs-222642',
        name: 'Chemical Geyser Burst',
        vol: 0.80,
        interval: 240,
        jitterPct: 40,
        chance: 80,
        pitch: -2,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'the-cut': {
    id: 'the-cut',
    name: 'The Cut (Cyclic Mechanical Clockwork & Precision Wood Clicks)',
    category: 'biome',
    env: {
      duckVol: 0.35,
      tracks: [
        {
          id: 'env_cut_clock',
          clip: 'lotsofsounds-fs-237210',
          name: 'Large Mechanical Clock (Cyclic Tick Loop)',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        },
        {
          id: 'env_cut_echo',
          clip: 'lotsofsounds-fs-450509',
          name: 'Clock Tick With Spatial Reverb',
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
        id: 'sting_cut_wood',
        clip: 'lotsofsounds-fs-103998',
        name: 'Precision Wood Knocks',
        vol: 0.80,
        interval: 120,
        jitterPct: 30,
        chance: 90,
        pitch: 0,
        pitchVar: 1.0,
        pan: 0,
        panVar: 0.5
      },
      {
        id: 'sting_cut_bell',
        clip: 'lotsofsounds-fs-173932',
        name: 'Small Celestial Chime Ding',
        vol: 0.75,
        interval: 200,
        jitterPct: 40,
        chance: 85,
        pitch: 0,
        pitchVar: 1.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'ring-sea': {
    id: 'ring-sea',
    name: 'Ring Sea (Warm Coastal Shoreline Surf)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_rs_surf',
          clip: 'adobe-ambience-ocean-shore-01',
          name: 'Ocean Shoreline Waves Surf',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 3.5,
          fadeOut: 3.5
        }
      ]
    },
    stings: [
      {
        id: 'sting_rs_pluck',
        clip: 'kenney-jingles-pizzi-01',
        name: 'Warm Shoreline String Pluck',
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
  'savannah': {
    id: 'savannah',
    name: 'Great Savannah (Wilds & Gale Winds)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_sav_wind',
          clip: 'adobe-ambience-nature-field-windy-02',
          name: 'Savannah Grassland Wind',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_sav_cricket',
        clip: 'kenney-jingles-pizzi-01',
        name: 'Savannah Shrub Stalkers',
        vol: 0.75,
        interval: 300,
        jitterPct: 40,
        chance: 85,
        pitch: 0,
        pitchVar: 3.0,
        pan: 0,
        panVar: 0.7
      }
    ]
  }
};

const CULTURE_PRESETS = {
  'iziz': {
    id: 'iziz',
    name: 'Iziz Arcology (Solo Violin Signature & Tension Ostinati)',
    category: 'culture',
    bed: {
      bpm: 110,
      meter: 4,
      quantize: 'bar',
      major: {
        clip: 'pixabay-mournful-violin1-77966',
        name: 'Iziz Mournful Solo Violin Theme',
        vol: 0.85,
        fadeIn: 5.0,
        fadeOut: 5.0,
        duty: 70,
        cycle: 90
      },
      minors: [
        {
          id: 'minor_iziz_flanger',
          clip: 'pixabay-el-violin-long-note-flanger-27946',
          name: 'Sustained Violin Air Flanger',
          vol: 0.65,
          fadeIn: 4.0,
          fadeOut: 4.0,
          lockedToMajor: true,
          chance: 80,
          every: 45
        }
      ]
    },
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.25,
      envVol: 0.35,
      holdTail: 5.0,
      dangerTracks: [
        {
          id: 'combat_iziz_danger',
          clip: 'lotsofsounds-fs-244417',
          name: 'Iziz Tense Violin Ostinato Loop',
          vol: 0.85,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_iziz_full',
          clip: 'pixabay-mournful-violin2-77967',
          name: 'Iziz Citadel Violin War Cadence',
          vol: 0.90,
          fadeIn: 2.0,
          fadeOut: 4.0
        }
      ]
    }
  },
  'voth': {
    id: 'voth',
    name: 'Voth (Traditional Wooden Flute & Low Bassoon Response)',
    category: 'culture',
    bed: {
      bpm: 104,
      meter: 4,
      quantize: 'bar',
      major: {
        clip: 'lotsofsounds-fs-401616',
        name: 'Thoughtful Wooden Flute Melody',
        vol: 0.85,
        fadeIn: 4.0,
        fadeOut: 4.0,
        duty: 65,
        cycle: 85
      },
      minors: [
        {
          id: 'minor_voth_bassoon',
          clip: 'lotsofsounds-fs-446613',
          name: 'B-Minor Bassoon & Clarinet Response Loop',
          vol: 0.70,
          fadeIn: 3.5,
          fadeOut: 3.5,
          lockedToMajor: false,
          chance: 85,
          every: 40
        }
      ]
    },
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.25,
      envVol: 0.35,
      holdTail: 5.0,
      dangerTracks: [
        {
          id: 'combat_voth_danger',
          clip: 'fs-498407',
          name: 'Voth Low Reed Drone',
          vol: 0.80,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_voth_full',
          clip: 'pixabay-pressure-kick-beat-stem-125-bpm',
          name: 'Voth War Pulse',
          vol: 0.85,
          fadeIn: 2.0,
          fadeOut: 4.0
        }
      ]
    }
  },
  'beast-riders': {
    id: 'beast-riders',
    name: 'Beast Riders (Twang Banjo, Resonator Guitar & Mandolin)',
    category: 'culture',
    bed: {
      bpm: 116,
      meter: 4,
      quantize: 'bar',
      major: {
        clip: 'lotsofsounds-fs-671464',
        name: 'D Minor Banjo Strum Loop',
        vol: 0.85,
        fadeIn: 4.0,
        fadeOut: 4.0,
        duty: 70,
        cycle: 90
      },
      minors: [
        {
          id: 'minor_br_mandolin',
          clip: 'lotsofsounds-fs-545744',
          name: 'Acoustic Mandolin Porch Pluck',
          vol: 0.70,
          fadeIn: 3.5,
          fadeOut: 3.5,
          lockedToMajor: true,
          chance: 80,
          every: 45
        }
      ]
    },
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.20,
      envVol: 0.30,
      holdTail: 5.0,
      dangerTracks: [
        {
          id: 'combat_br_danger',
          clip: 'lotsofsounds-fs-320642',
          name: 'Processed Banjo Arpeggio Combat Loop',
          vol: 0.90,
          fadeIn: 2.5,
          fadeOut: 2.5
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_br_full',
          clip: 'pixabay-pressure-kick-beat-stem-125-bpm',
          name: 'Beast Riders Gallop Kick Beat',
          vol: 0.85,
          fadeIn: 2.0,
          fadeOut: 4.0
        }
      ]
    }
  },
  'scyvoi': {
    id: 'scyvoi',
    name: 'Scyvoi & Xanadu (Layered Throat Singing & Singing Bowls)',
    category: 'culture',
    bed: {
      bpm: 88,
      meter: 4,
      quantize: 'bar',
      major: {
        clip: 'lotsofsounds-fs-318638',
        name: 'Layered Throat Singing Overtone Drone',
        vol: 0.85,
        fadeIn: 6.0,
        fadeOut: 6.0,
        duty: 70,
        cycle: 90
      },
      minors: [
        {
          id: 'minor_scy_bowl',
          clip: 'lotsofsounds-fs-204915',
          name: 'Tuned Singing Bowl Harmonic Shimmer',
          vol: 0.65,
          fadeIn: 5.0,
          fadeOut: 5.0,
          lockedToMajor: true,
          chance: 80,
          every: 50
        }
      ]
    },
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.30,
      envVol: 0.35,
      holdTail: 5.0,
      dangerTracks: [
        {
          id: 'combat_scy_danger',
          clip: 'sfxmint-instrument-singing-bowl-57',
          name: 'Resonant Tibetan Bell Clash',
          vol: 0.80,
          fadeIn: 2.0,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_scy_full',
          clip: 'pixabay-ancient-war-drums-thunder-groove',
          name: 'Thunder War Drums Cadence',
          vol: 0.85,
          fadeIn: 2.0,
          fadeOut: 4.0
        }
      ]
    }
  },
  'dalab': {
    id: 'dalab',
    name: 'Dalab (God Voice, Vocal Drone, Sacred Choir & Foot Stomps)',
    category: 'culture',
    bed: {
      bpm: 96,
      meter: 4,
      quantize: 'bar',
      major: {
        clip: 'lotsofsounds-fs-8067',
        name: 'Low Vocal Drone on D',
        vol: 0.85,
        fadeIn: 5.0,
        fadeOut: 5.0,
        duty: 70,
        cycle: 90
      },
      minors: [
        {
          id: 'minor_dalab_choir',
          clip: 'lotsofsounds-fs-679486',
          name: 'Congregation Choral Harmony',
          vol: 0.75,
          fadeIn: 4.0,
          fadeOut: 4.0,
          lockedToMajor: true,
          chance: 85,
          every: 45
        },
        {
          id: 'minor_dalab_god',
          clip: 'lotsofsounds-fs-476663',
          name: 'Autotuned Tonal God Voice Chops',
          vol: 0.70,
          fadeIn: 3.0,
          fadeOut: 3.0,
          lockedToMajor: false,
          chance: 70,
          every: 35
        }
      ]
    },
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.25,
      envVol: 0.30,
      holdTail: 5.0,
      dangerTracks: [
        {
          id: 'combat_dalab_danger',
          clip: 'lotsofsounds-fs-180015',
          name: 'Deep Foot Stomp Impact Pulse',
          vol: 0.85,
          fadeIn: 2.0,
          fadeOut: 2.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_dalab_full',
          clip: 'lotsofsounds-fs-57204',
          name: 'Men Shouting Hey (Choral Shout Response)',
          vol: 0.90,
          fadeIn: 1.5,
          fadeOut: 3.0
        }
      ]
    }
  },
  'hykkousoi': {
    id: 'hykkousoi',
    name: 'Hykkousoi (Greek Plucked Lyre / Mandolin & Uneven Dance Cadence)',
    category: 'culture',
    bed: {
      bpm: 112,
      meter: 7,
      quantize: 'bar',
      major: {
        clip: 'lotsofsounds-fs-545744',
        name: 'Acoustic Mandolin Pluck Motif',
        vol: 0.85,
        fadeIn: 4.0,
        fadeOut: 4.0,
        duty: 70,
        cycle: 85
      },
      minors: [
        {
          id: 'minor_hyk_detuned',
          clip: 'lotsofsounds-fs-566346',
          name: 'Detuned Mandolin Arpeggiated Chords',
          vol: 0.70,
          fadeIn: 3.5,
          fadeOut: 3.5,
          lockedToMajor: true,
          chance: 80,
          every: 40
        }
      ]
    },
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.25,
      envVol: 0.35,
      holdTail: 5.0,
      dangerTracks: [
        {
          id: 'combat_hyk_danger',
          clip: 'pixabay-pressure-kick-beat-stem-125-bpm',
          name: 'Measured Dance Kick Pulse',
          vol: 0.85,
          fadeIn: 2.0,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_hyk_full',
          clip: 'lotsofsounds-fs-459561',
          name: 'Driving Resonant Percussion Cadence',
          vol: 0.85,
          fadeIn: 2.0,
          fadeOut: 4.0
        }
      ]
    }
  },
  'republic': {
    id: 'republic',
    name: 'Republic (Slavic Folk Accordion & Disciplined Military March)',
    category: 'culture',
    bed: {
      bpm: 120,
      meter: 4,
      quantize: 'bar',
      major: {
        clip: 'lotsofsounds-fs-654167',
        name: 'Slavic Folk Accordion Loop',
        vol: 0.85,
        fadeIn: 4.5,
        fadeOut: 4.5,
        duty: 70,
        cycle: 90
      },
      minors: [
        {
          id: 'minor_rep_boots',
          clip: 'lotsofsounds-fs-240732',
          name: 'Marching Boots Concrete Cadence',
          vol: 0.65,
          fadeIn: 3.0,
          fadeOut: 3.0,
          lockedToMajor: false,
          chance: 85,
          every: 35
        }
      ]
    },
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.25,
      envVol: 0.30,
      holdTail: 5.0,
      dangerTracks: [
        {
          id: 'combat_rep_danger',
          clip: 'lotsofsounds-fs-240732',
          name: 'Disciplined Marching Advance',
          vol: 0.85,
          fadeIn: 2.0,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_rep_full',
          clip: 'lotsofsounds-fs-459561',
          name: 'Republic Taiko War March',
          vol: 0.90,
          fadeIn: 2.0,
          fadeOut: 4.0
        }
      ]
    }
  },
  'korona': {
    id: 'korona',
    name: 'Korona (Tonal Language Syllables & Luminous Synthesizers)',
    category: 'culture',
    bed: {
      bpm: 98,
      meter: 4,
      quantize: 'bar',
      major: {
        clip: 'lotsofsounds-fs-476663',
        name: 'Autotuned Tonal Language Vocal Chops',
        vol: 0.85,
        fadeIn: 4.0,
        fadeOut: 4.0,
        duty: 65,
        cycle: 80
      },
      minors: [
        {
          id: 'minor_kor_luminous',
          clip: 'lotsofsounds-fs-722399',
          name: 'Luminous Mystical Vocal Synth Pad',
          vol: 0.70,
          fadeIn: 4.5,
          fadeOut: 4.5,
          lockedToMajor: true,
          chance: 80,
          every: 45
        }
      ]
    },
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.30,
      envVol: 0.35,
      holdTail: 5.0,
      dangerTracks: [
        {
          id: 'combat_kor_danger',
          clip: 'adobe-drone-production-element-imaging-atonal-steady-constant-heavy-rumble-0',
          name: 'Atonal Sub Rumble Pulse',
          vol: 0.80,
          fadeIn: 2.5,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_kor_full',
          clip: 'pixabay-ancient-war-drums-thunder-groove',
          name: 'Korona War Rhythm',
          vol: 0.85,
          fadeIn: 2.0,
          fadeOut: 4.0
        }
      ]
    }
  },
  'eternal-state': {
    id: 'eternal-state',
    name: 'Eternal State (Relic Ceremonial Organ & Inhuman Choir)',
    category: 'culture',
    bed: {
      bpm: 84,
      meter: 4,
      quantize: 'bar',
      major: {
        clip: 'lotsofsounds-fs-243728',
        name: 'Artificial Ceremonial Organ Drone',
        vol: 0.85,
        fadeIn: 6.0,
        fadeOut: 6.0,
        duty: 70,
        cycle: 90
      },
      minors: [
        {
          id: 'minor_es_choir',
          clip: 'lotsofsounds-fs-278903',
          name: 'Ethereal Inhuman Choir Pad',
          vol: 0.70,
          fadeIn: 5.0,
          fadeOut: 5.0,
          lockedToMajor: true,
          chance: 85,
          every: 45
        }
      ]
    },
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.30,
      envVol: 0.35,
      holdTail: 5.0,
      dangerTracks: [
        {
          id: 'combat_es_danger',
          clip: 'soundopedia-gong-continuous-beating',
          name: 'Continuous Ceremonial Gong',
          vol: 0.80,
          fadeIn: 2.5,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_es_full',
          clip: 'pixabay-ancient-war-drums-thunder-groove',
          name: 'State Formal War Cadence',
          vol: 0.85,
          fadeIn: 2.0,
          fadeOut: 4.0
        }
      ]
    }
  },
  'coyoteman': {
    id: 'coyoteman',
    name: 'Coyoteman Lands (Canyon Pulse, Rattle Buzz & Distant Plucks)',
    category: 'culture',
    bed: {
      bpm: 100,
      meter: 4,
      quantize: 'bar',
      major: {
        clip: 'lotsofsounds-fs-260873',
        name: 'Desert Microtonal Pluck Motif',
        vol: 0.85,
        fadeIn: 4.0,
        fadeOut: 4.0,
        duty: 65,
        cycle: 85
      },
      minors: [
        {
          id: 'minor_coy_rattle',
          clip: 'lotsofsounds-fs-268580',
          name: 'Desert Rattle Buzz & Shaker',
          vol: 0.70,
          fadeIn: 3.5,
          fadeOut: 3.5,
          lockedToMajor: true,
          chance: 80,
          every: 40
        }
      ]
    },
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.25,
      envVol: 0.35,
      holdTail: 5.0,
      dangerTracks: [
        {
          id: 'combat_coy_danger',
          clip: 'pixabay-ancient-war-drums-thunder-groove',
          name: 'Canyon Distance War Drum',
          vol: 0.80,
          fadeIn: 2.0,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_coy_full',
          clip: 'pixabay-ancient-war-drums-thunder-groove',
          name: 'Coyoteman War Drums Cadence',
          vol: 0.85,
          fadeIn: 2.0,
          fadeOut: 4.0
        }
      ]
    }
  },
  'lizardmen': {
    id: 'lizardmen',
    name: 'Lizardmen / The Rift (Extradimensional Screech & Dissonance)',
    category: 'culture',
    bed: {
      bpm: 92,
      meter: 4,
      quantize: 'bar',
      major: {
        clip: 'lotsofsounds-fs-197302',
        name: 'Bowed Metal Dissonant Screech Drone',
        vol: 0.80,
        fadeIn: 5.0,
        fadeOut: 5.0,
        duty: 65,
        cycle: 85
      },
      minors: [
        {
          id: 'minor_liz_pressure',
          clip: 'lotsofsounds-fs-213914',
          name: 'Submerged Bowed Cello Pressure',
          vol: 0.65,
          fadeIn: 4.0,
          fadeOut: 4.0,
          lockedToMajor: true,
          chance: 80,
          every: 45
        }
      ]
    },
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.25,
      envVol: 0.35,
      holdTail: 5.0,
      dangerTracks: [
        {
          id: 'combat_liz_danger',
          clip: 'pixabay-robo-alien-menace_cybernetic-alien-creature_fnx-sound-28',
          name: 'Discordant Reptilian Menace',
          vol: 0.80,
          fadeIn: 2.0,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_liz_full',
          clip: 'pixabay-pressure-kick-beat-stem-125-bpm',
          name: 'Rift Extradimensional Pulse',
          vol: 0.85,
          fadeIn: 2.0,
          fadeOut: 4.0
        }
      ]
    }
  },
  'yuni': {
    id: 'yuni',
    name: 'Yuni Outback & Settlements (Didgeridoo & Western Porch Guitar)',
    category: 'culture',
    bed: {
      bpm: 100,
      meter: 4,
      quantize: 'bar',
      major: {
        clip: 'lotsofsounds-fs-56642',
        name: 'Acoustic Didgeridoo Ambient Drone',
        vol: 0.85,
        fadeIn: 5.0,
        fadeOut: 5.0,
        duty: 65,
        cycle: 90
      },
      minors: [
        {
          id: 'minor_yuni_guitar',
          clip: 'lotsofsounds-fs-754461',
          name: 'Western Acoustic Guitar Ambience',
          vol: 0.70,
          fadeIn: 4.0,
          fadeOut: 4.0,
          lockedToMajor: true,
          chance: 80,
          every: 45
        }
      ]
    },
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.25,
      envVol: 0.35,
      holdTail: 5.0,
      dangerTracks: [
        {
          id: 'combat_yuni_danger',
          clip: 'lotsofsounds-fs-361667',
          name: 'Stretched Unearthly Didgeridoo UFO',
          vol: 0.85,
          fadeIn: 2.5,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_yuni_full',
          clip: 'pixabay-ancient-war-drums-thunder-groove',
          name: 'Outback War Drum Pulse',
          vol: 0.85,
          fadeIn: 2.0,
          fadeOut: 4.0
        }
      ]
    }
  }
};

function buildCompositeSoundtrack(biomeKey, cultureKey) {
  const b = BIOME_PRESETS[biomeKey] || savedSoundtracks[biomeKey] || BIOME_PRESETS['hyperjungle'];
  const c = CULTURE_PRESETS[cultureKey] || savedSoundtracks[cultureKey] || CULTURE_PRESETS['iziz'];
  return {
    id: `combo-${b.id}-${c.id}`,
    region: `${b.id}__${c.id}`,
    name: `${c.name.split(' (')[0]} in ${b.name.split(' (')[0]}`,
    biomeId: b.id,
    cultureId: c.id,
    isCombo: true,
    masterVol: 0.9,
    bed: JSON.parse(JSON.stringify(c.bed || { bpm: 120, meter: 4, quantize: 'bar', minors: [] })),
    env: JSON.parse(JSON.stringify(b.env || { duckVol: 0.40, tracks: [] })),
    stings: [
      ...(c.stings || []),
      ...(b.stings || [])
    ],
    combat: JSON.parse(JSON.stringify(c.combat || { dangerTracks: [], fullCombatTracks: [] }))
  };
}
"""

target = "const STK_PRESETS = {"
if target not in text:
    print("ERROR: target STK_PRESETS not found!")
    sys.exit(1)

text = text.replace(target, presets_code + "\n" + target)

# Now update syncSoundtrackPresetOptions and listeners
old_sync = """function syncSoundtrackPresetOptions() {
  const sel = $('stk-preset-sel');
  const targetSel = $('stk-target-preset-sel');
  if (!sel) return;
  sel.textContent = '';
  if (targetSel) targetSel.textContent = '';

  const optG1 = el('optgroup'); optG1.label = 'Built-in Regional Presets';
  const optG2 = el('optgroup'); optG2.label = 'Built-in Regional Presets';

  Object.values(STK_PRESETS).forEach(p => {
    const o1 = el('option', '', esc(p.name)); o1.value = p.region; optG1.appendChild(o1);
    const o2 = el('option', '', esc(p.name)); o2.value = p.region; optG2.appendChild(o2);
  });
  sel.appendChild(optG1);
  if (targetSel) targetSel.appendChild(optG2);

  const customKeys = Object.keys(savedSoundtracks);
  if (customKeys.length) {
    const optGC1 = el('optgroup'); optGC1.label = 'Saved Custom Soundtracks';
    const optGC2 = el('optgroup'); optGC2.label = 'Saved Custom Soundtracks';
    customKeys.forEach(k => {
      const p = savedSoundtracks[k];
      const o1 = el('option', '', esc(p.name || k)); o1.value = k; optGC1.appendChild(o1);
      const o2 = el('option', '', esc(p.name || k)); o2.value = k; optGC2.appendChild(o2);
    });
    sel.appendChild(optGC1);
    if (targetSel) targetSel.appendChild(optGC2);
  }
}"""

new_sync = """function getSoundtrackMode() {
  const r = document.querySelector('input[name="stk-mode"]:checked');
  return r ? r.value : 'combo';
}

function syncSoundtrackPresetOptions() {
  const bSel = $('stk-biome-sel');
  const cSel = $('stk-culture-sel');
  const sel = $('stk-preset-sel');
  const targetSel = $('stk-target-preset-sel');

  // Populate Layer 1 Biome Dropdown
  if (bSel) {
    const prevB = bSel.value;
    bSel.textContent = '';
    const bGroup = el('optgroup'); bGroup.label = 'Biomes & Regions (Layer 1)';
    Object.values(BIOME_PRESETS).forEach(b => {
      const opt = el('option', '', esc(b.name));
      opt.value = b.id;
      bGroup.appendChild(opt);
    });
    bSel.appendChild(bGroup);
    if (prevB && BIOME_PRESETS[prevB]) bSel.value = prevB;
    else bSel.value = 'hyperjungle';
  }

  // Populate Layer 2 Culture Dropdown
  if (cSel) {
    const prevC = cSel.value;
    cSel.textContent = '';
    const cGroup = el('optgroup'); cGroup.label = 'Cultures & Motifs (Layer 2)';
    Object.values(CULTURE_PRESETS).forEach(c => {
      const opt = el('option', '', esc(c.name));
      opt.value = c.id;
      cGroup.appendChild(opt);
    });
    cSel.appendChild(cGroup);
    if (prevC && CULTURE_PRESETS[prevC]) cSel.value = prevC;
    else cSel.value = 'iziz';
  }

  // Populate Legacy / Target Dropdown
  if (targetSel) {
    targetSel.textContent = '';
    const optG = el('optgroup'); optG.label = 'Combination & Regional Presets';
    Object.values(STK_PRESETS).forEach(p => {
      const o = el('option', '', esc(p.name)); o.value = p.region; optG.appendChild(o);
    });
    targetSel.appendChild(optG);
  }

  if (sel) {
    sel.textContent = '';
    Object.values(STK_PRESETS).forEach(p => {
      const o = el('option', '', esc(p.name)); o.value = p.region; sel.appendChild(o);
    });
  }
}

function loadSelectedSoundtrackPreset() {
  const mode = getSoundtrackMode();
  const bKey = $('stk-biome-sel') ? $('stk-biome-sel').value : 'hyperjungle';
  const cKey = $('stk-culture-sel') ? $('stk-culture-sel').value : 'iziz';

  if (mode === 'combo') {
    currentSoundtrack = buildCompositeSoundtrack(bKey, cKey);
  } else if (mode === 'culture') {
    const c = CULTURE_PRESETS[cKey] || savedSoundtracks[cKey] || CULTURE_PRESETS['iziz'];
    currentSoundtrack = JSON.parse(JSON.stringify(c));
    if (!currentSoundtrack.env) currentSoundtrack.env = { duckVol: 0.4, tracks: [] };
  } else if (mode === 'biome') {
    const b = BIOME_PRESETS[bKey] || savedSoundtracks[bKey] || BIOME_PRESETS['hyperjungle'];
    currentSoundtrack = JSON.parse(JSON.stringify(b));
    if (!currentSoundtrack.bed) currentSoundtrack.bed = { bpm: 120, meter: 4, major: {}, minors: [] };
    if (!currentSoundtrack.combat) currentSoundtrack.combat = { dangerTracks: [], fullCombatTracks: [] };
  }

  ensureCombatTracks(currentSoundtrack.combat);
  renderSoundtrackEditor();
  if (stkLive) playSoundtrack();
  stkFeedback('Loaded soundtrack (' + mode.toUpperCase() + '): ' + currentSoundtrack.name);
}"""

if old_sync in text:
    text = text.replace(old_sync, new_sync)
    print("Replaced syncSoundtrackPresetOptions!")
else:
    print("ERROR: old_sync not found!")
    sys.exit(1)

# Update the load preset button click handler
old_btn = """if ($('stk-load-preset-btn')) $('stk-load-preset-btn').onclick = () => {
  const k = $('stk-preset-sel').value;
  const p = STK_PRESETS[k] || savedSoundtracks[k];
  if (!p) return;
  currentSoundtrack = JSON.parse(JSON.stringify(p));
  ensureCombatTracks(currentSoundtrack.combat);
  renderSoundtrackEditor();
  if (stkLive) playSoundtrack();
  stkFeedback('Loaded region soundtrack: ' + currentSoundtrack.name);
};"""

new_btn = """if ($('stk-load-preset-btn')) $('stk-load-preset-btn').onclick = () => {
  loadSelectedSoundtrackPreset();
};

if ($('stk-biome-sel')) $('stk-biome-sel').onchange = () => {
  loadSelectedSoundtrackPreset();
};

if ($('stk-culture-sel')) $('stk-culture-sel').onchange = () => {
  loadSelectedSoundtrackPreset();
};

document.querySelectorAll('input[name="stk-mode"]').forEach(r => {
  r.onchange = () => loadSelectedSoundtrackPreset();
});"""

if old_btn in text:
    text = text.replace(old_btn, new_btn)
    print("Replaced stk-load-preset-btn event handlers!")
else:
    print("ERROR: old_btn not found!")
    sys.exit(1)

with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'w', encoding='utf-8') as f:
    f.write(text)

print("Successfully installed Dual-Layer Soundtrack Architecture into template.html!")
