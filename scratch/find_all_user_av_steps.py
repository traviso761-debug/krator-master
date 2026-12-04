import sys, json, os

sys.stdout.reconfigure(encoding='utf-8')

app_data = r"C:\Users\travi\.gemini\antigravity"
conv_id = "b9ab1eb0-3105-4308-899e-8fa987f739e3"
log_path = os.path.join(app_data, "brain", conv_id, ".system_generated", "logs", "transcript.jsonl")

with open(log_path, "r", encoding="utf-8") as f:
    for idx, line in enumerate(f):
        data = json.loads(line)
        stype = data.get('type')
        source = data.get('source')
        content = data.get('content', '')
        if (source == 'USER_EXPLICIT' or stype == 'USER_INPUT') and ('ancient' in content.lower() or 'valley' in content.lower()):
            print(f"=== User Step {idx} ===")
            print(content)
