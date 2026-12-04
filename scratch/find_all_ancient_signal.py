import sys, json, os

sys.stdout.reconfigure(encoding='utf-8')

app_data = r"C:\Users\travi\.gemini\antigravity"
conv_id = "b9ab1eb0-3105-4308-899e-8fa987f739e3"
log_path = os.path.join(app_data, "brain", conv_id, ".system_generated", "logs", "transcript_full.jsonl")

with open(log_path, "r", encoding="utf-8") as f:
    for idx, line in enumerate(f):
        if "ancient signal" in line.lower():
            print(f"=== Step {idx} ===")
            # print up to 500 chars around ancient signal
            start = 0
            while True:
                pos = line.lower().find("ancient signal", start)
                if pos == -1: break
                print(line[max(0, pos-100):min(len(line), pos+200)])
                start = pos + 14
