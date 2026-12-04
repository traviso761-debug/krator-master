import json

PATH = r'C:\Users\travi\Documents\krator-master\core\audio\data\clips.json'
with open(PATH, 'r', encoding='utf-8') as f:
    d = json.load(f)

for c in d['clips']:
    if c['id'].startswith('loc-'):
        if c.get('license') == 'pd':
            c['license'] = 'pd-usgov'
    elif c['id'] in ['musopen-beethoven-cello', 'ia-78-halay-oud', 'ia-78-politikos-sirtos', 'ia-78-kalamatianos']:
        if c.get('license') == 'pd':
            c['license'] = 'pd-age'

with open(PATH, 'w', encoding='utf-8') as f:
    json.dump(d, f, indent=2)

print('Updated license keys for all 9 clips.')
