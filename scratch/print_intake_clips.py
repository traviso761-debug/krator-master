import json

with open(r'C:\Users\travi\Documents\krator-audio\intake\2026-10-29-archives-culture\clips.json', 'r', encoding='utf-8') as f:
    d1 = json.load(f)

print('--- archives-culture clips.json ---')
for c in d1['clips']:
    print(c['id'], c['title'], c['file'])

with open(r'C:\Users\travi\Documents\krator-audio\intake\2026-10-29-external-repos\clips.json', 'r', encoding='utf-8') as f:
    d2 = json.load(f)

print('\n--- external-repos clips.json ---')
for c in d2['clips']:
    print(c['id'], c['title'], c['file'])
