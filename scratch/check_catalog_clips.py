import json, sys

sys.stdout.reconfigure(encoding='utf-8')

with open(r'C:\Users\travi\Documents\krator-master\core\audio\data\clips.json', 'r', encoding='utf-8') as f:
    data = json.load(f)

clips = {c['id']: c for c in data['clips']}
print(f"Total catalog clips: {len(clips)}")

test_clips = [
    'pixabay-ambient-soundscapes-006-space-303245',
    'music-ancient-valley-toxic-relics-10min',
    'pixabay-alien-exoplanetary-vibration-f-290898',
    'adobe-drone-production-element-imaging-alien-bed-01',
    'adobe-drone-production-element-imaging-flange-low-tones-electrical-hum-01',
    'pixabay-space-alien-sci-fi-game-dark-ambient-soundtrack-289895',
    'pixabay-sci-fi-geiger-mono-222759',
    'adobe-ambience-nature-field-windy-02',
    'adobe-ambience-ocean-shore-01',
    'mixkit-calm-thunderstorm-jungle-2415',
    'adobe-industry-tool-air-compressor-blow-air-quick-01',
    'pixabay-alien-talking-312011',
    'pixabay-robo-alien-menace_cybernetic-alien-creature_fnx-sound-28',
    'pixabay-studio-deep-sea-alien-sound-487681',
    'sfxmint-war-horn-02',
    'oga-their-coming-horn',
    'adobe-horror-beast-screech-01',
    'pixabay-rhythmic-tribal-groove-by-alien-i-trust-125_bpm-275682',
    'mixkit-cinematic-ancient-drums-heartbeat-487',
    'pixabay-ancient-war-drums-thunder-groove',
    'dailysounds-ghost-ship-sonar',
    'pixabay-cosmic-signal-351588',
    'sfxmint-taiko-drum-02'
]

for cid in test_clips:
    if cid in clips:
        c = clips[cid]
        print(f"  ✓ {cid} -> {c['title']} ({c.get('duration', 0)}s)")
    else:
        print(f"  ✗ MISSING: {cid}")
