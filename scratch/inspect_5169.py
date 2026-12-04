import sys, json, os

sys.stdout.reconfigure(encoding='utf-8')

app_data = r"C:\Users\travi\.gemini\antigravity"
conv_id = "b9ab1eb0-3105-4308-899e-8fa987f739e3"
log_path = os.path.join(app_data, "brain", conv_id, ".system_generated", "logs", "transcript_full.jsonl")

for s in [5169, 5173, 5185, 5209]:
    with open(log_path, "r", encoding="utf-8") as f:
        for idx, line in enumerate(f):
            if idx == s:
                data = json.loads(line)
                print(f"==================== STEP {idx} ====================")
                if data.get('content'):
                    print(data['content'][:1500])
                if data.get('tool_calls'):
                    for tc in data['tool_calls']:
                        print("TOOL CALL:", tc.get('name'))
                        print(json.dumps(tc.get('args'), indent=2)[:1500])
                break
