import json

with open(r'C:\Users\travi\Documents\krator-audio\intake\2026-10-29-archives-culture\clips.json', 'r', encoding='utf-8') as f:
    c1 = json.load(f)
print('archives-culture clips:', len(c1))
for c in c1:
    print(' ', c['id'], '->', c['title'], f"({c.get('duration', 0)}s)")

with open(r'C:\Users\travi\Documents\krator-audio\intake\2026-10-29-external-repos\clips.json', 'r', encoding='utf-8') as f:
    c2 = json.load(f)
print('external-repos clips:', len(c2))
for c in c2:
    print(' ', c['id'], '->', c['title'], f"({c.get('duration', 0)}s)")
