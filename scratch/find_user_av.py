import json

TP = r'C:\Users\travi\.gemini\antigravity\brain\b9ab1eb0-3105-4308-899e-8fa987f739e3\.system_generated\logs\transcript_full.jsonl'

user_steps = []
with open(TP, 'r', encoding='utf-8', errors='ignore') as f:
    for idx, line in enumerate(f):
        if 'ancient' in line.lower() and 'valley' in line.lower() and ('USER' in line or 'user' in line):
            try:
                obj = json.loads(line)
                if obj.get('source') == 'USER_EXPLICIT' or obj.get('type') == 'USER_INPUT':
                    user_steps.append((idx, obj.get('content', '')))
            except:
                pass

for idx, c in user_steps:
    print(f'Line {idx}: {c}')
