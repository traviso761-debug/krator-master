import sys, json, os

sys.stdout.reconfigure(encoding='utf-8')

app_data = r"C:\Users\travi\.gemini\antigravity"
conv_id = "b9ab1eb0-3105-4308-899e-8fa987f739e3"
log_path = os.path.join(app_data, "brain", conv_id, ".system_generated", "logs", "transcript.jsonl")

# Let's search all steps between 4500 and 5600 that mention "ancient signal"
matching = []
with open(log_path, "r", encoding="utf-8") as f:
    for idx, line in enumerate(f):
        if 4000 <= idx <= 6400:
            if "ancient signal" in line.lower() or "ancient's valley" in line.lower() or "ancient valley" in line.lower() or "speedy" in line.lower():
                matching.append(idx)

print("Matching steps between 4000 and 6400:", len(matching))
print(matching[:40])
