import json

TP = r'C:\Users\travi\.gemini\antigravity\brain\b9ab1eb0-3105-4308-899e-8fa987f739e3\.system_generated\logs\transcript_full.jsonl'

lines_to_check = [6309, 6345, 6459]

with open(TP, 'r', encoding='utf-8', errors='ignore') as f:
    for idx, line in enumerate(f):
        if idx in lines_to_check:
            obj = json.loads(line)
            print(f'=== STEP LINE {idx} ===')
            calls = obj.get('tool_calls', [])
            for c in calls:
                print('Tool call:', c.get('toolName') or c.get('name'))
                args = c.get('Arguments') or c.get('arguments') or c.get('args') or {}
                if isinstance(args, dict):
                    for k, v in args.items():
                        if isinstance(v, str):
                            print(f'  Arg {k} length: {len(v)}')
                            if 'ancient' in v.lower():
                                print('  Contains ancient! First 1000 chars:')
                                print(v[:1000])
                                print('---')
            content = obj.get('content', '')
            if content:
                print('Content length:', len(content))
                if 'ancient' in content.lower():
                    print('Content excerpt:', content[:800])
