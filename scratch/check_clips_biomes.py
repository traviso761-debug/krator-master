import json

with open(r'C:\Users\travi\Documents\krator-master\core\audio\data\clips.json', 'r', encoding='utf-8') as f:
    data = json.load(f)

clips = data.get('clips', [])
biomes = set()
for c in clips:
    if 'biome' in c:
        if isinstance(c['biome'], list):
            biomes.update(c['biome'])
        else:
            biomes.add(c['biome'])
    for tag in c.get('tags', []):
        if 'biome:' in tag:
            biomes.add(tag.split('biome:')[1])

print('Biomes found in clips.json:', sorted(list(biomes)))
