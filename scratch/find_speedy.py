import sys, json, os

sys.stdout.reconfigure(encoding='utf-8')

app_data = r"C:\Users\travi\.gemini\antigravity"
conv_id = "b9ab1eb0-3105-4308-899e-8fa987f739e3"
log_path = os.path.join(app_data, "brain", conv_id, ".system_generated", "logs", "transcript_full.jsonl")

# Let's search all lines for "speedy" or "ancient signal"
with open(log_path, "r", encoding="utf-8") as f:
    for idx, line in enumerate(f):
        if "speedy" in line.lower() or "signal 3" in line.lower():
            print(f"=== Step {idx} ===")
            for l in line.split('\n'):
                if "speedy" in l.lower() or "signal 3" in l.lower():
                    print("  ", l[:150])
