import json

with open(r'C:\Users\travi\Documents\krator-audio\intake\2026-10-29-archives-culture\clips.json', 'r', encoding='utf-8') as f:
    c1 = json.load(f)
print('c1 type:', type(c1))
if isinstance(c1, dict):
    print('c1 keys:', c1.keys())
    if 'clips' in c1:
        print('c1 clips count:', len(c1['clips']))
        for c in c1['clips']:
            print(' ', c['id'], '->', c['title'], f"({c.get('duration', 0)}s)")

with open(r'C:\Users\travi\Documents\krator-audio\intake\2026-10-29-external-repos\clips.json', 'r', encoding='utf-8') as f:
    c2 = json.load(f)
print('c2 type:', type(c2))
if isinstance(c2, dict):
    print('c2 keys:', c2.keys())
    if 'clips' in c2:
        print('c2 clips count:', len(c2['clips']))
        for c in c2['clips']:
            print(' ', c['id'], '->', c['title'], f"({c.get('duration', 0)}s)")
