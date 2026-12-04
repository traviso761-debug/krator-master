import sys, json, os

sys.stdout.reconfigure(encoding='utf-8')

app_data = r"C:\Users\travi\.gemini\antigravity"
conv_id = "b9ab1eb0-3105-4308-899e-8fa987f739e3"
log_path = os.path.join(app_data, "brain", conv_id, ".system_generated", "logs", "transcript_full.jsonl")

with open(log_path, "r", encoding="utf-8") as f:
    for idx, line in enumerate(f):
        if idx == 5034:
            data = json.loads(line)
            content = data['tool_calls'][0]['args']['Content']
            start = content.find("ancients-valley")
            while start != -1:
                print(content[start-50:start+1200])
                print("-----------------------------------------")
                start = content.find("ancients-valley", start + 1)
            break
