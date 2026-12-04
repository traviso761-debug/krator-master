const STK_PRESETS = {
  'ancients-valley': {
    id: 'soundtrack-ancients-valley',
    region: 'ancients-valley',
    name: "Ancient's Valley (Relics & Toxic Lake)",
    masterVol: 0.9,
    bed: {
      major: {
        clip: 'pixabay-ambient-soundscapes-006-space-303245',
        vol: 0.85,
        fadeIn: 6.0,
        fadeOut: 5.0,
        duty: 70,       // 70% of time audible
        cycle: 90       // 90s total cycle (63s play, 27s silence)
      },
      minors: [
        {
          id: 'minor_alien_vib',
          clip: 'pixabay-alien-exoplanetary-vibration-f-290898',
          name: 'Alien Exoplanetary Vibration',
          vol: 0.65,
          fadeIn: 5.0,
          fadeOut: 4.0,
          lockedToMajor: true,
          chance: 80,
          every: 45
        }
      ]
    },
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_geiger',
          clip: 'pixabay-sci-fi-geiger-mono-222759',
          name: 'Sci-Fi Geiger Counter (Radiation Detector)',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0,
          every: 10,
          jitter: 3
        },
        {
          id: 'env_wind',
          clip: 'adobe-ambience-nature-field-windy-02',
          name: 'Wasteland Prairie Gale Wind Bed',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0,
          every: 15,
          jitter: 5
        }
      ]
    },
    stings: [
      {
        id: 'sting_alien_talk',
        clip: 'pixabay-alien-talking-312011',
        name: 'Alien Talking (Extraterrestrial Vocalizations)',
        vol: 0.85,
        interval: 300,
        jitterPct: 40,
        chance: 90
      },
      {
        id: 'sting_robo_menace',
        clip: 'pixabay-robo-alien-menace_cybernetic-alien-creature_fnx-sound-28',
        name: 'Robo Alien Menace Cybernetic Creature',
        vol: 0.80,
        interval: 420,
        jitterPct: 50,
        chance: 80
      },
      {
        id: 'sting_deep_sea',
        clip: 'pixabay-studio-deep-sea-alien-sound-487681',
        name: 'Studio Deep Sea Alien Sound',
        vol: 0.75,
        interval: 270,
        jitterPct: 35,
        chance: 85
      }
    ],
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.25,
      envVol: 0.35,
      holdTail: 5.0,
      dangerTracks: [
        {
          id: 'danger_tribal',
          clip: 'pixabay-rhythmic-tribal-groove-by-alien-i-trust-125_bpm-275682',
          name: 'Rhythmic Tribal Groove (Danger)',
          vol: 0.85,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_drums',
          clip: 'mixkit-cinematic-ancient-drums-heartbeat-487',
          name: 'Cinematic Ancient Drums Heartbeat (Full Combat)',
          vol: 0.95,
          fadeIn: 2.0,
          fadeOut: 3.0
        }
      ]
    }
  },

  'iziz': {
    id: 'soundtrack-iziz',
    region: 'iziz',
    name: "Iziz Arcology (Citadel Ruins & Gale)",
    masterVol: 0.9,
    bed: {
      major: {
        clip: 'pixabay-4th-dimension-63571',
        vol: 0.80,
        fadeIn: 7.0,
        fadeOut: 5.0,
        duty: 65,
        cycle: 100
      },
      minors: [
        {
          id: 'minor_arc_hum',
          clip: 'adobe-drone-production-element-imaging-flange-low-tones-electrical-hum-01',
          name: 'Arcology Reactor Flange Low Hum',
          vol: 0.70,
          fadeIn: 4.0,
          fadeOut: 4.0,
          lockedToMajor: true,
          chance: 85,
          every: 40
        }
      ]
    },
    env: {
      duckVol: 0.45,
      tracks: [
        {
          id: 'env_iziz_wind',
          clip: 'adobe-ambience-nature-field-windy-02',
          name: 'High Altitude Arcology Gale Wind',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0,
          every: 10,
          jitter: 3
        }
      ]
    },
    stings: [
      {
        id: 'sting_iziz_horn',
        clip: 'sfxmint-war-horn-02',
        name: 'Distant Citadel Alarm Horn',
        vol: 0.85,
        interval: 320,
        jitterPct: 45,
        chance: 90
      }
    ],
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.25,
      envVol: 0.35,
      holdTail: 6.0,
      dangerTracks: [
        {
          id: 'danger_iziz',
          clip: 'pixabay-rhythmic-tribal-groove-by-alien-i-trust-125_bpm-275682',
          name: 'Arcology Intruder Alert Rhythms',
          vol: 0.85,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_iziz',
          clip: 'mixkit-cinematic-ancient-drums-heartbeat-487',
          name: 'Full Arcology Security Defense Drums',
          vol: 0.95,
          fadeIn: 2.0,
          fadeOut: 3.0
        }
      ]
    }
  },

  'hyperjungle': {
    id: 'soundtrack-hyperjungle',
    region: 'hyperjungle',
    name: 'Hyperjungle Canopy (Monsoon & Canopy Choir)',
    masterVol: 0.9,
    bed: {
      major: {
        clip: 'pixabay-rainforest-33441',
        vol: 0.85,
        fadeIn: 6.0,
        fadeOut: 5.0,
        duty: 75,
        cycle: 80
      },
      minors: []
    },
    env: {
      duckVol: 0.35,
      tracks: [
        {
          id: 'env_monsoon',
          clip: 'mixkit-calm-thunderstorm-jungle-2415',
          name: 'Canopy Monsoon & Thunder Roar',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0,
          every: 10,
          jitter: 2
        }
      ]
    },
    stings: [
      {
        id: 'sting_birds',
        clip: 'fs-423711',
        name: 'Tropical Birds & Coqui Frog Chorus',
        vol: 0.80,
        interval: 240,
        jitterPct: 30,
        chance: 95
      }
    ],
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.20,
      envVol: 0.30,
      holdTail: 5.0,
      dangerTracks: [
        {
          id: 'danger_hj',
          clip: 'pixabay-rhythmic-tribal-groove-by-alien-i-trust-125_bpm-275682',
          name: 'Jungle Stalker Skirmish',
          vol: 0.85,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_hj',
          clip: 'mixkit-cinematic-ancient-drums-heartbeat-487',
          name: 'Apex Predator Battle Drums',
          vol: 0.95,
          fadeIn: 2.0,
          fadeOut: 3.0
        }
      ]
    }
  },

  'savannah': {
    id: 'soundtrack-savannah',
    region: 'savannah',
    name: 'Great Savannah (Wilds & Gale Winds)',
    masterVol: 0.9,
    bed: {
      major: {
        clip: 'fs-202876',
        vol: 0.80,
        fadeIn: 5.0,
        fadeOut: 5.0,
        duty: 70,
        cycle: 85
      },
      minors: []
    },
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
          fadeOut: 3.0,
          every: 12,
          jitter: 4
        }
      ]
    },
    stings: [
      {
        id: 'sting_cricket',
        clip: 'kenney-jingles-pizzi-01',
        name: 'Savannah Shrub Stalkers',
        vol: 0.75,
        interval: 300,
        jitterPct: 40,
        chance: 85
      }
    ],
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.25,
      envVol: 0.35,
      holdTail: 5.0,
      dangerTracks: [
        {
          id: 'danger_sav',
          clip: 'pixabay-rhythmic-tribal-groove-by-alien-i-trust-125_bpm-275682',
          name: 'Savannah Outrider Skirmish',
          vol: 0.85,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_sav',
          clip: 'mixkit-cinematic-ancient-drums-heartbeat-487',
          name: 'Savannah Chariot Battle Drums',
          vol: 0.95,
          fadeIn: 2.0,
          fadeOut: 3.0
        }
      ]
    }
  }
};

let savedSoundtracks = {};
try { savedSoundtracks = JSON.parse(localStorage.getItem(LS_SOUNDTRACKS) || '{}'); } catch(e){}

