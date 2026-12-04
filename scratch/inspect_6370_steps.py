import sys, json, os

sys.stdout.reconfigure(encoding='utf-8')

app_data = r"C:\Users\travi\.gemini\antigravity"
conv_id = "b9ab1eb0-3105-4308-899e-8fa987f739e3"
log_path = os.path.join(app_data, "brain", conv_id, ".system_generated", "logs", "transcript_full.jsonl")

steps_to_inspect = range(6370, 6408)

with open(log_path, "r", encoding="utf-8") as f:
    for idx, line in enumerate(f):
        if idx in steps_to_inspect:
            data = json.loads(line)
            tool_calls = data.get('tool_calls', [])
            content = data.get('content', '')
            stype = data.get('type')
            source = data.get('source')
            if content:
                print(f"=== Step {idx} ({stype}/{source}) ===")
                print(content[:500].replace('\n', ' '))
            for tc in tool_calls:
                name = tc.get('name')
                args = tc.get('args', {})
                print(f"=== Step {idx} Tool {name} ===")
                for k, v in args.items():
                    print(f"  {k}: {str(v)[:300].replace(chr(10), ' ')}")
