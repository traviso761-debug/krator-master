import json

TP = r'C:\Users\travi\.gemini\antigravity\brain\b9ab1eb0-3105-4308-899e-8fa987f739e3\.system_generated\logs\transcript_full.jsonl'

user_steps = []
with open(TP, 'r', encoding='utf-8', errors='ignore') as f:
    for idx, line in enumerate(f):
        if '"type": "USER_INPUT"' in line:
            obj = json.loads(line)
            user_steps.append((idx, obj.get('content', '')))

for idx, c in user_steps[-15:]:
    print(f'Line {idx}: {c[:150]}...')
