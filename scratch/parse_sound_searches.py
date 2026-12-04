import json, sys

sys.stdout.reconfigure(encoding='utf-8')

for step in [7411, 7415, 7419, 7421, 7423]:
    path = rf"C:\Users\travi\.gemini\antigravity\brain\b9ab1eb0-3105-4308-899e-8fa987f739e3\.system_generated\steps\{step}\output.txt"
    try:
        with open(path, 'r', encoding='utf-8') as f:
            d = json.load(f)
            items = d.get('data', [])
            print(f"\n=== Step {step} ({len(items)} items) ===")
            for it in items[:6]:
                print(f"  [{it['id']}] {it['name']} ({it['duration']}s, {it['category']}) - {it['description'][:80]}")
    except Exception as e:
        print(f"Error {step}:", e)
