import json

TP = r'C:\Users\travi\.gemini\antigravity\brain\b9ab1eb0-3105-4308-899e-8fa987f739e3\.system_generated\logs\transcript_full.jsonl'

lines_to_dump = [3123, 3135, 3193, 3195, 3607]

with open(TP, 'r', encoding='utf-8', errors='ignore') as f:
    for idx, line in enumerate(f):
        if idx in lines_to_dump:
            obj = json.loads(line)
            with open(fr'C:\Users\travi\Documents\krator-master\scratch\dump_step_{idx}.json', 'w', encoding='utf-8') as out:
                json.dump(obj, out, indent=2)
            print(f'Wrote dump_step_{idx}.json')
