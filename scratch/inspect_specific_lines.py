import json

TP = r'C:\Users\travi\.gemini\antigravity\brain\b9ab1eb0-3105-4308-899e-8fa987f739e3\.system_generated\logs\transcript_full.jsonl'

lines_to_check = [3082, 3117, 3123, 3135, 3181, 3192, 3193, 3195, 3223, 3233, 3262, 3296, 3304, 3330, 3345, 3376, 3386, 3407, 3426, 3429, 3607]

with open(TP, 'r', encoding='utf-8', errors='ignore') as f:
    for idx, line in enumerate(f):
        if idx in lines_to_check:
            obj = json.loads(line)
            print(f'=== LINE {idx} (type={obj.get("type")}, src={obj.get("source")}) ===')
            # Check content
            c = obj.get('content', '')
            if c:
                for cl in c.splitlines()[:20]:
                    print('  C:', cl[:120])
            # Check tool_calls
            calls = obj.get('tool_calls', [])
            for tc in calls:
                print('  TC:', tc.get('toolName') or tc.get('name'))
                args = tc.get('Arguments') or tc.get('arguments') or {}
                for k, v in args.items():
                    if isinstance(v, str):
                        print(f'    Arg {k} (len {len(v)}):')
                        for vl in v.splitlines()[:15]:
                            print('     ', vl[:120])
