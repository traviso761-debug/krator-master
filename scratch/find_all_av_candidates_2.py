import json, re

TP = r'C:\Users\travi\.gemini\antigravity\brain\b9ab1eb0-3105-4308-899e-8fa987f739e3\.system_generated\logs\transcript_full.jsonl'

print('Searching for all soundtrack/biome JSON objects with ancient valley...')

candidates = []

with open(TP, 'r', encoding='utf-8', errors='ignore') as f:
    for idx, line in enumerate(f):
        if 'ancient' in line.lower() and ('preset' in line.lower() or 'soundtrack' in line.lower() or 'toxic' in line.lower() or 'valley' in line.lower()):
            try:
                obj = json.loads(line)
                txt = json.dumps(obj)
                # Count clips referenced
                if 'ancient' in txt.lower():
                    matches = re.findall(r'(\{[^{}]*ancients-valley[^{}]*\})', txt)
                    clip_matches = re.findall(r'clip["\']?\s*:\s*["\']([^"\']+)["\']', txt)
                    if len(clip_matches) > 3:
                        candidates.append((len(clip_matches), idx, obj))
            except:
                pass

print(f'Found {len(candidates)} candidate steps!')
candidates.sort(key=lambda x: x[0], reverse=True)

for cnt, idx, obj in candidates[:10]:
    print(f'Step line {idx}: {cnt} clips referenced. Type={obj.get("type")}, Source={obj.get("source")}')
