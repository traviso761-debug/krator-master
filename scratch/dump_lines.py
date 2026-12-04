import json

TP = r'C:\Users\travi\.gemini\antigravity\brain\b9ab1eb0-3105-4308-899e-8fa987f739e3\.system_generated\logs\transcript_full.jsonl'

lines_to_check = [4950, 4958, 4960, 5034, 5063]

with open(TP, 'r', encoding='utf-8', errors='ignore') as f:
    for idx, line in enumerate(f):
        if idx in lines_to_check:
            obj = json.loads(line)
            print(f'=== LINE {idx} ===')
            # search for tool calls or content
            calls = obj.get('tool_calls', [])
            for c in calls:
                print('Tool call:', c.get('toolName') or c.get('name'))
                args = c.get('Arguments') or c.get('arguments') or c.get('args') or {}
                if isinstance(args, dict):
                    for k, v in args.items():
                        if isinstance(v, str) and ('ancient' in v.lower() or 'preset' in v.lower() or 'track' in v.lower()):
                            print(f'  Arg {k}:')
                            print(v[:500])
                            print('---')
            content = obj.get('content', '')
            if content:
                print('Content excerpt:', content[:300])
