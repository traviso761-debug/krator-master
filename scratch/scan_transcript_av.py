import sys, json, os

sys.stdout.reconfigure(encoding='utf-8')

app_data = r"C:\Users\travi\.gemini\antigravity"
conv_id = "b9ab1eb0-3105-4308-899e-8fa987f739e3"
log_path = os.path.join(app_data, "brain", conv_id, ".system_generated", "logs", "transcript.jsonl")

print("Checking log path:", log_path)
if not os.path.exists(log_path):
    print("Does not exist!")
    sys.exit(1)

matches = []
with open(log_path, "r", encoding="utf-8") as f:
    for idx, line in enumerate(f):
        if any(w in line.lower() for w in ["ancient's valley", "ancients-valley", "ancients_valley", "preset_ancients"]):
            matches.append(idx)

print(f"Total matching steps in transcript.jsonl: {len(matches)}")
print("Step indices:", matches[:50])
if len(matches) > 50:
    print("... and more:", matches[-20:])
