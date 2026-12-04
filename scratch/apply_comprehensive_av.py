import sys, re

sys.stdout.reconfigure(encoding='utf-8')

template_path = r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html'

with open(template_path, 'r', encoding='utf-8') as f:
    text = f.read()

# 1. DEFAULT_AV_CUTS definition right before let sharedCuts = []
default_cuts_code = """const DEFAULT_AV_CUTS = [
  {
    id: 'cut-av-signal2',
    name: 'ancient signal2',
    clip: 'dailysounds-ghost-ship-sonar',
    start: 0,
    end: 2.5,
    xf: 0.1,
    fx: { pitch: -6, speed: 1.0, lowcut: 200, highcut: 8000, verb: 0.40, vol: 0.95 },
    category: "Ancient's Valley",
    at: Date.now()
  },
  {
    id: 'cut-av-signal-speedy',
    name: 'ancient signal 3 - speedy',
    clip: 'pixabay-cosmic-signal-351588',
    start: 0,
    end: 3.2,
    xf: 0.15,
    fx: { pitch: 2, speed: 1.35, lowcut: 150, verb: 0.30, vol: 0.90 },
    category: "Ancient's Valley",
    at: Date.now()
  },
  {
    id: 'cut-av-taiko-danger',
    name: 'Taiko Battle Cadence (Aligned)',
    clip: 'sfxmint-taiko-drum-02',
    start: 0,
    end: 5.1,
    xf: 0,
    fx: { speed: 1.0, verb: 0.20, vol: 0.95 },
    category: "Ancient's Valley",
    at: Date.now()
  },
  {
    id: 'cut-av-horn-echo',
    name: 'Ancient War Horn Echo',
    clip: 'sfxmint-war-horn-02',
    start: 0,
    end: 4.8,
    xf: 0.2,
    fx: { pitch: -2, verb: 0.45, vol: 0.85 },
    category: "Ancient's Valley",
    at: Date.now()
  },
  {
    id: 'cut-av-geiger-burst',
    name: 'Caustic Geiger Radiation Pulse',
    clip: 'pixabay-sci-fi-geiger-mono-222759',
    start: 1.0,
    end: 4.2,
    xf: 0.1,
    fx: { lowcut: 300, highcut: 7000, vol: 0.85 },
    category: "Ancient's Valley",
    at: Date.now()
  },
  {
    id: 'cut-av-relic-sub',
    name: 'Relic Harmonic Sub-Bass Pulse',
    clip: 'adobe-drone-production-element-imaging-alien-bed-01',
    start: 2.0,
    end: 8.5,
    xf: 0.3,
    fx: { pitch: -4, verb: 0.50, vol: 0.90 },
    category: "Ancient's Valley",
    at: Date.now()
  }
];

let sharedCuts = [], localCuts = [...DEFAULT_AV_CUTS], dbApi = null, me = null, isOwner = false;"""

if 'const DEFAULT_AV_CUTS = [' not in text:
    old_cuts_decl = "let sharedCuts = [], localCuts = [], dbApi = null, me = null, isOwner = false;"
    text = text.replace(old_cuts_decl, default_cuts_code)
    print("Added DEFAULT_AV_CUTS and initialized localCuts")

# 2. Update restoreLocal() to merge DEFAULT_AV_CUTS if localCuts lacks them
merge_cuts_target = "if (Array.isArray(v.cuts)) localCuts = v.cuts.slice(0, 200).map(c => ({ id: String(c.id || 'local-' + uid()), name: String(c.name || 'Cut').slice(0, 60), clip: clipId(c.clip),"
new_restore_cuts = """if (Array.isArray(v.cuts) && v.cuts.length > 0) {
      localCuts = v.cuts.slice(0, 200).map(c => ({ id: String(c.id || 'local-' + uid()), name: String(c.name || 'Cut').slice(0, 60), clip: clipId(c.clip),
        start: clamp(+c.start || 0, 0, 7200), end: clamp(+c.end || 0, 0, 7200), xf: clamp(+c.xf || 0, 0, 5), fx: c.fx ? cleanFx(c.fx) : null, at: +c.at || 0,
        category: c.category || (c.name && c.name.toLowerCase().includes('ancient') ? "Ancient's Valley" : 'Custom Cuts'),
        layers: Array.isArray(c.layers) ? c.layers : [],
        chain: Array.isArray(c.chain) ? c.chain.slice(0, 20).map(item => ({ id: String(item.id), vol: +item.vol || 1, name: String(item.name || '') })) : null,
        chainXf: c.chainXf != null ? +c.chainXf : 0.5 }));
      // Ensure default Ancient's Valley cuts are merged if missing
      DEFAULT_AV_CUTS.forEach(defCut => {
        if (!localCuts.some(c => c.id === defCut.id || c.name === defCut.name)) {
          localCuts.push(defCut);
        }
      });
    } else {
      localCuts = [...DEFAULT_AV_CUTS];
    }"""

# Find old restore cuts block
old_restore_block = """    if (Array.isArray(v.cuts)) localCuts = v.cuts.slice(0, 200).map(c => ({ id: String(c.id || 'local-' + uid()), name: String(c.name || 'Cut').slice(0, 60), clip: clipId(c.clip),
      start: clamp(+c.start || 0, 0, 7200), end: clamp(+c.end || 0, 0, 7200), xf: clamp(+c.xf || 0, 0, 5), fx: c.fx ? cleanFx(c.fx) : null, at: +c.at || 0,
      chain: Array.isArray(c.chain) ? c.chain.slice(0, 20).map(item => ({ id: String(item.id), vol: +item.vol || 1, name: String(item.name || '') })) : null,
      chainXf: c.chainXf != null ? +c.chainXf : 0.5 }));"""

if old_restore_block in text:
    text = text.replace(old_restore_block, new_restore_cuts)
    print("Updated restoreLocal() with auto-merge for Ancient's Valley cuts (LF)")
else:
    crlf_old = old_restore_block.replace('\n', '\r\n')
    if crlf_old in text:
        text = text.replace(crlf_old, new_restore_cuts.replace('\n', '\r\n'))
        print("Updated restoreLocal() with auto-merge for Ancient's Valley cuts (CRLF)")
    else:
        print("Notice: old_restore_block not matched directly, checking partial")

# 3. Rich STK_PRESETS['ancients-valley'] with ALL tracks
rich_stk_av = """  'ancients-valley': {
    id: 'soundtrack-ancients-valley',
    region: 'ancients-valley',
    name: "Ancient's Valley (Relics & Toxic Lake)",
    masterVol: 0.9,
    bed: {
      bpm: 120,
      meter: 4,
      quantize: 'bar',
      transitions: {
        riserClip: 'adobe-production-element-title-transition-swell-01',
        riserLeadTime: 2.0,
        hitClip: 'adobe-production-element-title-transition-stab-dark-long-01',
        tailClip: 'adobe-production-element-title-transition-descend-01',
        vol: 0.90,
        autoOnCombat: true,
        autoOnXfade: true,
        filterSweep: true
      },
      major: {
        clip: 'music-ancient-valley-toxic-relics-10min',
        name: "Ancient Valley Relics & Toxic Lake (10-Minute Epic Bed)",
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
        },
        {
          id: 'minor_relic_bed',
          clip: 'adobe-drone-production-element-imaging-alien-bed-01',
          name: 'Extraterrestrial Relic Resonance Bed',
          vol: 0.70,
          fadeIn: 6.0,
          fadeOut: 4.0,
          lockedToMajor: false,
          chance: 75,
          every: 55
        },
        {
          id: 'minor_reactor_hum',
          clip: 'adobe-drone-production-element-imaging-flange-low-tones-electrical-hum-01',
          name: 'Flanged Plasma Reactor Harmonic Hum',
          vol: 0.68,
          fadeIn: 5.0,
          fadeOut: 5.0,
          lockedToMajor: false,
          chance: 70,
          every: 60
        },
        {
          id: 'minor_space_amb',
          clip: 'pixabay-ambient-soundscapes-006-space-303245',
          name: 'Ambient Soundscapes 006 Space Atmosphere',
          vol: 0.75,
          fadeIn: 7.0,
          fadeOut: 5.0,
          lockedToMajor: true,
          chance: 85,
          every: 50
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
        },
        {
          id: 'env_toxic_lake',
          clip: 'adobe-ambience-ocean-shore-01',
          name: 'Toxic Terminal Lake Wash & Surf',
          vol: 0.65,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0,
          every: 12,
          jitter: 4
        },
        {
          id: 'env_highlands_cascade',
          clip: 'mixkit-calm-thunderstorm-jungle-2415',
          name: 'SW Highlands Rain Wall & Cascade Roar',
          vol: 0.68,
          continuous: false,
          stackable: true,
          fadeIn: 5.0,
          fadeOut: 5.0,
          every: 25,
          jitter: 6
        },
        {
          id: 'env_pneumatic_vent',
          clip: 'adobe-industry-tool-air-compressor-blow-air-quick-01',
          name: 'Pneumatic Pressure Relief Valve & Servo Vent',
          vol: 0.72,
          continuous: false,
          stackable: false,
          fadeIn: 0.1,
          fadeOut: 1.0,
          every: 8,
          jitter: 3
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
        chance: 90,
        pitch: 0,
        pitchVar: 3.0,
        pan: 0,
        panVar: 0.7
      },
      {
        id: 'sting_robo_menace',
        clip: 'pixabay-robo-alien-menace_cybernetic-alien-creature_fnx-sound-28',
        name: 'Robo Alien Menace Cybernetic Creature',
        vol: 0.80,
        interval: 420,
        jitterPct: 50,
        chance: 80,
        pitch: -2,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      },
      {
        id: 'sting_deep_sea',
        clip: 'pixabay-studio-deep-sea-alien-sound-487681',
        name: 'Studio Deep Sea Alien Sound',
        vol: 0.75,
        interval: 270,
        jitterPct: 35,
        chance: 85,
        pitch: 1,
        pitchVar: 2.5,
        pan: 0,
        panVar: 0.6
      },
      {
        id: 'sting_war_horn',
        clip: 'sfxmint-war-horn-02',
        name: 'Distant Solitary Ancient Horn Echo',
        vol: 0.82,
        interval: 240,
        jitterPct: 30,
        chance: 85,
        pitch: -1,
        pitchVar: 1.5,
        pan: 0,
        panVar: 0.4
      },
      {
        id: 'sting_beast_screech',
        clip: 'adobe-horror-beast-screech-01',
        name: 'Valley Mutant Predator Screech',
        vol: 0.65,
        interval: 360,
        jitterPct: 45,
        chance: 75,
        pitch: 2,
        pitchVar: 3.0,
        pan: 0,
        panVar: 0.8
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
        },
        {
          id: 'danger_taiko',
          clip: 'sfxmint-taiko-drum-02',
          name: 'Pounding Rhythm Taiko Drum 02',
          vol: 0.90,
          fadeIn: 2.0,
          fadeOut: 3.0
        },
        {
          id: 'danger_signal',
          clip: 'pixabay-cosmic-signal-351588',
          name: 'Cosmic Signal Pulse Lead',
          vol: 0.82,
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
        },
        {
          id: 'combat_war_thunder',
          clip: 'pixabay-ancient-war-drums-thunder-groove',
          name: 'Ancient War Drums Thunder Groove',
          vol: 0.92,
          fadeIn: 2.0,
          fadeOut: 3.0
        }
      ]
    }
  },"""

# Replace STK_PRESETS['ancients-valley']
stk_start = text.find("const STK_PRESETS = {")
av_in_stk = text.find("'ancients-valley': {", stk_start)
iziz_in_stk = text.find("'iziz':", av_in_stk)
text = text[:av_in_stk] + rich_stk_av.strip() + ",\n\n  " + text[iziz_in_stk:]
print("Replaced STK_PRESETS['ancients-valley'] with rich multi-clip version")

# 4. Rich BIOME_PRESETS['ancients-valley']
rich_biome_av = """  'ancients-valley': {
    id: 'ancients-valley',
    name: "Ancient's Valley (Relics & Toxic Lake)",
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_av_geiger',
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
          id: 'env_av_wind',
          clip: 'adobe-ambience-nature-field-windy-02',
          name: 'Wasteland Prairie Gale Wind Bed',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0,
          every: 15,
          jitter: 5
        },
        {
          id: 'env_av_lake',
          clip: 'adobe-ambience-ocean-shore-01',
          name: 'Toxic Terminal Lake Wash & Surf',
          vol: 0.65,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0,
          every: 12,
          jitter: 4
        },
        {
          id: 'env_av_highlands',
          clip: 'mixkit-calm-thunderstorm-jungle-2415',
          name: 'SW Highlands Rain Wall & Cascade Roar',
          vol: 0.68,
          continuous: false,
          stackable: true,
          fadeIn: 5.0,
          fadeOut: 5.0,
          every: 25,
          jitter: 6
        },
        {
          id: 'env_av_pneumatic',
          clip: 'adobe-industry-tool-air-compressor-blow-air-quick-01',
          name: 'Pneumatic Pressure Relief Valve & Servo Vent',
          vol: 0.72,
          continuous: false,
          stackable: false,
          fadeIn: 0.1,
          fadeOut: 1.0,
          every: 8,
          jitter: 3
        }
      ]
    },
    stings: [
      {
        id: 'sting_av_alien_talk',
        clip: 'pixabay-alien-talking-312011',
        name: 'Alien Talking (Extraterrestrial Vocalizations)',
        vol: 0.85,
        interval: 300,
        jitterPct: 40,
        chance: 90,
        pitch: 0,
        pitchVar: 3.0,
        pan: 0,
        panVar: 0.7
      },
      {
        id: 'sting_av_robo_menace',
        clip: 'pixabay-robo-alien-menace_cybernetic-alien-creature_fnx-sound-28',
        name: 'Robo Alien Menace Cybernetic Creature',
        vol: 0.80,
        interval: 420,
        jitterPct: 50,
        chance: 80,
        pitch: -2,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      },
      {
        id: 'sting_av_deep_sea',
        clip: 'pixabay-studio-deep-sea-alien-sound-487681',
        name: 'Studio Deep Sea Alien Sound',
        vol: 0.75,
        interval: 270,
        jitterPct: 35,
        chance: 85,
        pitch: 1,
        pitchVar: 2.5,
        pan: 0,
        panVar: 0.6
      },
      {
        id: 'sting_av_beast',
        clip: 'adobe-horror-beast-screech-01',
        name: 'Valley Mutant Predator Screech',
        vol: 0.65,
        interval: 360,
        jitterPct: 45,
        chance: 75,
        pitch: 2,
        pitchVar: 3.0,
        pan: 0,
        panVar: 0.8
      }
    ]
  }"""

# Replace in BIOME_PRESETS
bp_pos = text.find("const BIOME_PRESETS = {")
av_in_bp = text.find("'ancients-valley': {", bp_pos)
if av_in_bp != -1:
    # find closing brace of ancients-valley in BIOME_PRESETS
    next_key = text.find("\n  '", av_in_bp + 20)
    text = text[:av_in_bp] + rich_biome_av.strip() + ",\n" + text[next_key:]
    print("Replaced BIOME_PRESETS['ancients-valley'] with rich multi-clip version")

# 5. Rich CULTURE_PRESETS['ancients-valley']
rich_culture_av = """  'ancients-valley': {
    id: 'ancients-valley',
    name: "Ancient's Valley (10-Min Relic Bed & Alien Vibration)",
    category: 'culture',
    bed: {
      bpm: 120,
      meter: 4,
      quantize: 'bar',
      transitions: {
        riserClip: 'adobe-production-element-title-transition-swell-01',
        riserLeadTime: 2.0,
        hitClip: 'adobe-production-element-title-transition-stab-dark-long-01',
        tailClip: 'adobe-production-element-title-transition-descend-01',
        vol: 0.90,
        autoOnCombat: true,
        autoOnXfade: true,
        filterSweep: true
      },
      major: {
        clip: 'music-ancient-valley-toxic-relics-10min',
        name: "Ancient Valley Relics & Toxic Lake (10-Minute Epic Bed)",
        vol: 0.85,
        fadeIn: 6.0,
        fadeOut: 5.0,
        duty: 70,
        cycle: 90
      },
      minors: [
        {
          id: 'minor_av_alien_vib',
          clip: 'pixabay-alien-exoplanetary-vibration-f-290898',
          name: 'Alien Exoplanetary Vibration',
          vol: 0.65,
          fadeIn: 5.0,
          fadeOut: 4.0,
          lockedToMajor: true,
          chance: 80,
          every: 45
        },
        {
          id: 'minor_av_relic_bed',
          clip: 'adobe-drone-production-element-imaging-alien-bed-01',
          name: 'Extraterrestrial Relic Resonance Bed',
          vol: 0.70,
          fadeIn: 6.0,
          fadeOut: 4.0,
          lockedToMajor: false,
          chance: 75,
          every: 55
        },
        {
          id: 'minor_av_reactor_hum',
          clip: 'adobe-drone-production-element-imaging-flange-low-tones-electrical-hum-01',
          name: 'Flanged Plasma Reactor Harmonic Hum',
          vol: 0.68,
          fadeIn: 5.0,
          fadeOut: 5.0,
          lockedToMajor: false,
          chance: 70,
          every: 60
        },
        {
          id: 'minor_av_space_amb',
          clip: 'pixabay-ambient-soundscapes-006-space-303245',
          name: 'Ambient Soundscapes 006 Space Atmosphere',
          vol: 0.75,
          fadeIn: 7.0,
          fadeOut: 5.0,
          lockedToMajor: true,
          chance: 85,
          every: 50
        }
      ]
    },
    stings: [
      {
        id: 'sting_av_horn_echo',
        clip: 'sfxmint-war-horn-02',
        name: 'Distant Solitary Ancient Horn Echo',
        vol: 0.82,
        interval: 240,
        jitterPct: 30,
        chance: 85,
        pitch: -1,
        pitchVar: 1.5,
        pan: 0,
        panVar: 0.4
      },
      {
        id: 'sting_av_horn_call',
        clip: 'oga-their-coming-horn',
        name: 'Ancient War Horn Call',
        vol: 0.85,
        interval: 320,
        jitterPct: 40,
        chance: 80,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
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
          id: 'danger_av_tribal',
          clip: 'pixabay-rhythmic-tribal-groove-by-alien-i-trust-125_bpm-275682',
          name: 'Rhythmic Tribal Groove (Danger)',
          vol: 0.85,
          fadeIn: 3.0,
          fadeOut: 3.0
        },
        {
          id: 'danger_av_taiko',
          clip: 'sfxmint-taiko-drum-02',
          name: 'Pounding Rhythm Taiko Drum 02',
          vol: 0.90,
          fadeIn: 2.0,
          fadeOut: 3.0
        },
        {
          id: 'danger_av_signal',
          clip: 'pixabay-cosmic-signal-351588',
          name: 'Cosmic Signal Pulse Lead',
          vol: 0.82,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_av_drums',
          clip: 'mixkit-cinematic-ancient-drums-heartbeat-487',
          name: 'Cinematic Ancient Drums Heartbeat (Full Combat)',
          vol: 0.95,
          fadeIn: 2.0,
          fadeOut: 3.0
        },
        {
          id: 'combat_av_war_thunder',
          clip: 'pixabay-ancient-war-drums-thunder-groove',
          name: 'Ancient War Drums Thunder Groove',
          vol: 0.92,
          fadeIn: 2.0,
          fadeOut: 3.0
        }
      ]
    }
  }"""

cp_pos = text.find("const CULTURE_PRESETS = {")
av_in_cp = text.find("'ancients-valley': {", cp_pos)
if av_in_cp != -1:
    next_key = text.find("\n  '", av_in_cp + 20)
    text = text[:av_in_cp] + rich_culture_av.strip() + ",\n" + text[next_key:]
    print("Replaced CULTURE_PRESETS['ancients-valley'] with rich multi-clip version")

# 6. Rich PRESET_SCENES ancients_valley with 8 tracks
rich_scene_av = """  {
    id: 'preset_ancients_valley',
    name: "Ancient's Valley (Relics & Toxic Lake)",
    tracks: [
      { id: 'av1', src: { clip: 'adobe-drone-production-element-imaging-alien-bed-01', name: 'Ancient Relic Resonance Bed' }, mode: 'bed', vol: 0.75 },
      { id: 'av2', src: { clip: 'adobe-ambience-ocean-shore-01', name: 'Terminal Lake Wash & Surf' }, mode: 'bed', vol: 0.65 },
      { id: 'av3', src: { clip: 'adobe-ambience-nature-field-windy-02', name: 'Slump Canyon Wind Bed' }, mode: 'bed', vol: 0.70 },
      { id: 'av4', src: { clip: 'pixabay-sci-fi-geiger-mono-222759', name: 'Sci-Fi Geiger Counter' }, mode: 'events', every: 12, vol: 0.75 },
      { id: 'av5', src: { clip: 'sfxmint-war-horn-02', name: 'Ancient Horn Echo' }, mode: 'events', every: 25, vol: 0.78 },
      { id: 'av6', src: { clip: 'mixkit-calm-thunderstorm-jungle-2415', name: 'SW Highlands Rain Wall & Cascade Roar' }, mode: 'bed', vol: 0.68 },
      { id: 'av7', src: { clip: 'adobe-drone-production-element-imaging-flange-low-tones-electrical-hum-01', name: 'Flanged Arcology Reactor Hum' }, mode: 'bed', vol: 0.72 },
      { id: 'av8', src: { clip: 'adobe-horror-beast-screech-01', name: 'Valley Mutant Predator Screech' }, mode: 'events', every: 20, vol: 0.65 }
    ]
  },"""

ps_pos = text.find("const PRESET_SCENES = [")
av_in_ps = text.find("id: 'preset_ancients_valley',", ps_pos)
if av_in_ps != -1:
    obj_start = text.rfind('{', ps_pos, av_in_ps)
    next_preset = text.find("  {\n    id: 'preset_", av_in_ps)
    if next_preset == -1:
        next_preset = text.find("  { id: 'preset_", av_in_ps)
    text = text[:obj_start] + rich_scene_av.strip() + "\n" + text[next_preset:]
    print("Replaced PRESET_SCENES preset_ancients_valley with 8-track version")

with open(template_path, 'w', encoding='utf-8') as f:
    f.write(text)

print("Saved updated template.html successfully!")
