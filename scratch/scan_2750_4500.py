import json, re

TP = r'C:\Users\travi\.gemini\antigravity\brain\b9ab1eb0-3105-4308-899e-8fa987f739e3\.system_generated\logs\transcript_full.jsonl'

print('Scanning lines 2762 to 4000 for Ancient Valley JSON and presets...')

candidates = []
with open(TP, 'r', encoding='utf-8', errors='ignore') as f:
    for idx, line in enumerate(f):
        if 2750 <= idx <= 4500:
            if 'ancient' in line.lower():
                try:
                    obj = json.loads(line)
                    txt = json.dumps(obj)
                    if any(k in txt.lower() for k in ['ancient', 'toxic', 'relic']):
                        # Look for tracks or clips lists
                        calls = obj.get('tool_calls', [])
                        for c in calls:
                            args = c.get('Arguments') or c.get('arguments') or {}
                            for k, v in args.items():
                                if isinstance(v, str) and ('ancient' in v.lower() or 'tracks' in v.lower() or 'cuts' in v.lower()):
                                    candidates.append((idx, len(v), v))
                except:
                    pass

print(f'Found {len(candidates)} candidate blocks!')
candidates.sort(key=lambda x: x[1], reverse=True)

for idx, l, v in candidates[:10]:
    print(f'=== Line {idx} (length {l}) ===')
    for line in v.splitlines()[:30]:
        print('  ', line[:120])
    print('---')
