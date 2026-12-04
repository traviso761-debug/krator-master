import json, os, sys

sys.stdout.reconfigure(encoding='utf-8')

template_path = r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html'
with open(template_path, 'r', encoding='utf-8') as f:
    text = f.read()

# 1. Update VOTH culture preset with user-voth-hooks
old_voth = """    id: 'voth',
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
    },"""

new_voth = """    id: 'voth',
    name: 'Voth (Traditional Acoustic Woodwinds & Melodic Flute Hooks)',
    category: 'culture',
    bed: {
      bpm: 104,
      meter: 4,
      quantize: 'bar',
      major: {
        clip: 'user-voth-hooks',
        name: 'Voth Traditional Woodwind Melodic Hooks (2.5-Min Theme)',
        vol: 0.88,
        fadeIn: 5.0,
        fadeOut: 4.5,
        duty: 70,
        cycle: 90
      },
      minors: [
        {
          id: 'minor_voth_flute_response',
          clip: 'lotsofsounds-fs-401616',
          name: 'Thoughtful Wooden Flute Response',
          vol: 0.75,
          fadeIn: 4.0,
          fadeOut: 4.0,
          lockedToMajor: true,
          chance: 80,
          every: 45
        },
        {
          id: 'minor_voth_bassoon',
          clip: 'lotsofsounds-fs-446613',
          name: 'B-Minor Bassoon & Clarinet Counter-Melody',
          vol: 0.70,
          fadeIn: 3.5,
          fadeOut: 3.5,
          lockedToMajor: false,
          chance: 75,
          every: 50
        }
      ]
    },"""

if old_voth in text:
    text = text.replace(old_voth, new_voth)
    print("✓ Updated Voth culture preset with user-voth-hooks (LF)")
else:
    crlf_voth = old_voth.replace('\n', '\r\n')
    if crlf_voth in text:
        text = text.replace(crlf_voth, new_voth.replace('\n', '\r\n'))
        print("✓ Updated Voth culture preset with user-voth-hooks (CRLF)")
    else:
        print("✗ Could not match old_voth")

# 2. Update Lizardmen culture preset with discordant bowed metal & shimmering dissonant pad
old_liz = """    id: 'lizardmen',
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
    },"""

new_liz = """    id: 'lizardmen',
    name: 'Lizardmen / The Rift (Extradimensional Discordance & Shimmering Dissonance)',
    category: 'culture',
    bed: {
      bpm: 92,
      meter: 4,
      quantize: 'bar',
      major: {
        clip: 'lotsofsounds-bowed-metal-dissonant-drone-197302',
        name: 'Bowed Metal Dissonant Resonance Drone',
        vol: 0.82,
        fadeIn: 5.0,
        fadeOut: 5.0,
        duty: 70,
        cycle: 90
      },
      minors: [
        {
          id: 'minor_liz_shimmer_pad',
          clip: 'lotsofsounds-shimmering-dissonant-pad-702184',
          name: 'Shimmering Dissonant Filter-Bank Pad',
          vol: 0.72,
          fadeIn: 4.0,
          fadeOut: 4.0,
          lockedToMajor: false,
          chance: 85,
          every: 40
        },
        {
          id: 'minor_liz_pressure',
          clip: 'lotsofsounds-fs-213914',
          name: 'Submerged Bowed Cello Pressure',
          vol: 0.65,
          fadeIn: 4.0,
          fadeOut: 4.0,
          lockedToMajor: true,
          chance: 75,
          every: 45
        }
      ]
    },"""

if old_liz in text:
    text = text.replace(old_liz, new_liz)
    print("✓ Updated Lizardmen culture preset with discordant bowed metal & shimmer pad (LF)")
else:
    crlf_liz = old_liz.replace('\n', '\r\n')
    if crlf_liz in text:
        text = text.replace(crlf_liz, new_liz.replace('\n', '\r\n'))
        print("✓ Updated Lizardmen culture preset with discordant bowed metal & shimmer pad (CRLF)")
    else:
        print("✗ Could not match old_liz")

# 3. Update Ancient's Valley culture preset with user-ancient-bass-loop and space arp
old_av_cult = """      minors: [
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
      ]"""

new_av_cult = """      minors: [
        {
          id: 'minor_av_bass_loop',
          clip: 'user-ancient-bass-loop',
          name: 'Ancient Sub-Bass Synthesizer Rhythm Loop (8.0s)',
          vol: 0.85,
          fadeIn: 4.0,
          fadeOut: 4.0,
          lockedToMajor: true,
          chance: 85,
          every: 35
        },
        {
          id: 'minor_av_space_arp',
          clip: 'lotsofsounds-space-arp-f-chord-473996',
          name: 'Cosmic Space Arp (F Chord Atmosphere)',
          vol: 0.75,
          fadeIn: 5.0,
          fadeOut: 4.0,
          lockedToMajor: false,
          chance: 80,
          every: 50
        },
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
      ]"""

if old_av_cult in text:
    text = text.replace(old_av_cult, new_av_cult)
    print("✓ Updated Ancient's Valley culture preset with user bass loop and space arp (LF)")
else:
    crlf_av = old_av_cult.replace('\n', '\r\n')
    if crlf_av in text:
        text = text.replace(crlf_av, new_av_cult.replace('\n', '\r\n'))
        print("✓ Updated Ancient's Valley culture preset with user bass loop and space arp (CRLF)")
    else:
        print("✗ Could not match old_av_cult")

# 4. Update Airless Rim with Discordant Retro Space Drone & Space Station Ambience
old_airless = """    id: 'airlessrim',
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
    },"""

new_airless = """    id: 'airlessrim',
    name: 'Airless Rim (Class O Vacuum Wall & Cosmic Space Drones)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_ar_discord_drone',
          clip: 'lotsofsounds-discordant-space-drone-262357',
          name: 'Discordant Retro Space Drone (4.5-Min Void)',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 5.0,
          fadeOut: 5.0
        },
        {
          id: 'env_ar_station_drone',
          clip: 'lotsofsounds-space-station-ambience-174450',
          name: 'Space Station Subsurface Ambience',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        },
        {
          id: 'env_ar_breath',
          clip: 'adobe-human-breathe-through-tube-01',
          name: 'Suit Respiration & Vacuum Atmosphere Hum',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        },
        {
          id: 'env_ar_static',
          clip: 'lotsofsounds-fs-326869',
          name: 'Cosmic Static & Space Modular Noise',
          vol: 0.50,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },"""

if old_airless in text:
    text = text.replace(old_airless, new_airless)
    print("✓ Updated Airless Rim biome with Discordant Space Drone & Space Station Ambience (LF)")
else:
    crlf_air = old_airless.replace('\n', '\r\n')
    if crlf_air in text:
        text = text.replace(crlf_air, new_airless.replace('\n', '\r\n'))
        print("✓ Updated Airless Rim biome with Discordant Space Drone & Space Station Ambience (CRLF)")
    else:
        print("✗ Could not match old_airless")

# 5. Update East Abyss with Deep Space Infinite Ambiance
old_abyss = """    id: 'eastabyss',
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
    },"""

new_abyss = """    id: 'eastabyss',
    name: 'East Abyss (Yawning Bottomless Void & Deep Space Ambiance)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_ea_deep_space',
          clip: 'lotsofsounds-deep-space-ambiance-322325',
          name: 'Deep Space Infinite Ambiance (2.5-Min Void)',
          vol: 0.78,
          continuous: true,
          stackable: true,
          fadeIn: 5.0,
          fadeOut: 5.0
        },
        {
          id: 'env_ea_rumble',
          clip: 'adobe-drone-production-element-imaging-atonal-steady-constant-heavy-rumble-0',
          name: 'Abyssal Bottomless Void Low Frequency Rumble',
          vol: 0.72,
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
    },"""

if old_abyss in text:
    text = text.replace(old_abyss, new_abyss)
    print("✓ Updated East Abyss biome with Deep Space Infinite Ambiance (LF)")
else:
    crlf_abyss = old_abyss.replace('\n', '\r\n')
    if crlf_abyss in text:
        text = text.replace(crlf_abyss, new_abyss.replace('\n', '\r\n'))
        print("✓ Updated East Abyss biome with Deep Space Infinite Ambiance (CRLF)")
    else:
        print("✗ Could not match old_abyss")

# 6. Update Hyperjungle with user-hexapod-gait-heavy in stings
old_jungle = """    stings: [
      {
        id: 'sting_hj_frog',
        clip: 'kenney-rpg-frog',
        name: 'Toxic Canopy Tree Frog Chirp',
        vol: 0.70,
        interval: 180,
        jitterPct: 40,
        chance: 90,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.8
      },
      {
        id: 'sting_hj_cicada',
        clip: 'lotsofsounds-fs-413988',
        name: 'Hyperjungle Canopy Cicadas Surge',
        vol: 0.65,
        interval: 240,
        jitterPct: 35,
        chance: 85,
        pitch: 1,
        pitchVar: 1.5,
        pan: 0,
        panVar: 0.7
      }
    ]"""

new_jungle = """    stings: [
      {
        id: 'sting_hj_hexapod',
        clip: 'user-hexapod-gait-heavy',
        name: 'Heavy Hexapod Stride Impact (Colossal Fauna)',
        vol: 0.85,
        interval: 160,
        jitterPct: 30,
        chance: 85,
        pitch: -1,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.6
      },
      {
        id: 'sting_hj_frog',
        clip: 'kenney-rpg-frog',
        name: 'Toxic Canopy Tree Frog Chirp',
        vol: 0.70,
        interval: 180,
        jitterPct: 40,
        chance: 90,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.8
      },
      {
        id: 'sting_hj_cicada',
        clip: 'lotsofsounds-fs-413988',
        name: 'Hyperjungle Canopy Cicadas Surge',
        vol: 0.65,
        interval: 240,
        jitterPct: 35,
        chance: 85,
        pitch: 1,
        pitchVar: 1.5,
        pan: 0,
        panVar: 0.7
      }
    ]"""

if old_jungle in text:
    text = text.replace(old_jungle, new_jungle)
    print("✓ Updated Hyperjungle biome with Heavy Hexapod Stride Impact (LF)")
else:
    crlf_jg = old_jungle.replace('\n', '\r\n')
    if crlf_jg in text:
        text = text.replace(crlf_jg, new_jungle.replace('\n', '\r\n'))
        print("✓ Updated Hyperjungle biome with Heavy Hexapod Stride Impact (CRLF)")
    else:
        print("✗ Could not match old_jungle")

with open(template_path, 'w', encoding='utf-8') as f:
    f.write(text)

print("Saved template.html successfully!")
