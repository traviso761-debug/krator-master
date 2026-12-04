import sys, json, os

sys.stdout.reconfigure(encoding='utf-8')

app_data = r"C:\Users\travi\.gemini\antigravity"
conv_id = "b9ab1eb0-3105-4308-899e-8fa987f739e3"
log_path = os.path.join(app_data, "brain", conv_id, ".system_generated", "logs", "transcript_full.jsonl")

# Let's search all occurrences of "localCuts" or "cuts" or "Ancient's Valley" or "ancients-valley" in any tool calls or content
results = []
with open(log_path, "r", encoding="utf-8") as f:
    for idx, line in enumerate(f):
        if any(w in line for w in ["localCuts", "cut_", "cut-", "ancients-valley", "ancients_valley"]):
            # Count clips in this line
            cnt = line.count("clip")
            results.append((idx, cnt, len(line)))

print("Top 30 steps with highest count of 'clip' among matching steps:")
results.sort(key=lambda x: x[1], reverse=True)
for idx, cnt, l in results[:30]:
    print(f"Step {idx}: clip count = {cnt}, line length = {l}")
