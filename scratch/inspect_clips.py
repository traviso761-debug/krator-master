import json

with open(r'C:\Users\travi\Documents\krator-master\core\audio\data\clips.json', 'r', encoding='utf-8') as f:
    data = json.load(f)

clips = data.get('clips', [])
print(f'Total clips: {len(clips)}')

# Search clips for key culture themes
themes = {
    'violin': ['violin', 'fiddle'],
    'guitar_banjo': ['banjo', 'twang', 'resonator', 'guitar'],
    'flute_bassoon': ['flute', 'bassoon', 'woodwind', 'pan'],
    'throat_singing': ['throat', 'tuvan', 'overtone', 'mongolian'],
    'vocal_god': ['chant', 'choir', 'vocal', 'voice', 'spiritual'],
    'greek_lyre': ['lyre', 'mandolin', 'bouzouki', 'greek', 'kalamatianos'],
    'republic_slavic': ['accordion', 'bayan', 'slavic', 'march', 'brass'],
    'korona_tonal': ['whistle', 'tonal', 'humming', 'syllable'],
    'eternal_organ': ['organ', 'cathedral', 'procession', 'ceremonial'],
    'coyoteman': ['canyon', 'native', 'rattle', 'drum', 'pipe'],
    'arcology': ['telemetry', 'modular', 'synth', 'chirp', 'alien', 'pulse'],
    'jungle': ['jungle', 'cicada', 'frog', 'canopy', 'insect'],
    'desert': ['desert', 'oud', 'sand', 'dry'],
    'underground': ['mine', 'tunnel', 'stone', 'sub', 'underground', 'rail'],
    'floodlands': ['flood', 'lake', 'water', 'marsh', 'cold', 'reed'],
    'volcano': ['volcano', 'lava', 'magma', 'heat', 'rumble']
}

for theme, words in themes.items():
    matched = [c['id'] for c in clips if any(w in c['id'].lower() or w in c.get('title', '').lower() or any(w in t.lower() for t in c.get('tags', [])) for w in words)]
    print(f'{theme}: {len(matched)} clips (e.g. {matched[:3]})')
