import json

with open(r'C:\Users\travi\Documents\krator-master\core\audio\data\clips.json', 'r', encoding='utf-8') as f:
    data = json.load(f)

clips = data.get('clips', [])
print('First clip keys:', clips[0].keys())
print('First clip example:', clips[0])
print('Sample tags across clips:')
all_tags = set()
for c in clips:
    all_tags.update(c.get('tags', []))
print('Sample tags:', list(all_tags)[:50])
