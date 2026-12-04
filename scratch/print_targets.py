import sys, json, os

sys.stdout.reconfigure(encoding='utf-8')

app_data = r"C:\Users\travi\.gemini\antigravity"
conv_id = "b9ab1eb0-3105-4308-899e-8fa987f739e3"
log_path = os.path.join(app_data, "brain", conv_id, ".system_generated", "logs", "transcript_full.jsonl")

for target in [4628, 5027, 5172]:
    with open(log_path, "r", encoding="utf-8") as f:
        for idx, line in enumerate(f):
            if idx == target:
                data = json.loads(line)
                print(f"==================== STEP {idx} ====================")
                if data.get('content'):
                    print(data['content'])
                if data.get('tool_calls'):
                    print(json.dumps(data['tool_calls'], indent=2))
                break
