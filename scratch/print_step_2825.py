import sys, json, os

sys.stdout.reconfigure(encoding='utf-8')

app_data = r"C:\Users\travi\.gemini\antigravity"
conv_id = "b9ab1eb0-3105-4308-899e-8fa987f739e3"
log_path = os.path.join(app_data, "brain", conv_id, ".system_generated", "logs", "transcript_full.jsonl")

with open(log_path, "r", encoding="utf-8") as f:
    for idx, line in enumerate(f):
        if idx == 2825:
            data = json.loads(line)
            tc = data.get('tool_calls', [{}])[0]
            content = tc.get('args', {}).get('Content', '')
            print("Step 2825 Content:")
            print(content)
            break
