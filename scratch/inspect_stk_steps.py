import sys, json, os

sys.stdout.reconfigure(encoding='utf-8')

app_data = r"C:\Users\travi\.gemini\antigravity"
conv_id = "b9ab1eb0-3105-4308-899e-8fa987f739e3"
log_path = os.path.join(app_data, "brain", conv_id, ".system_generated", "logs", "transcript_full.jsonl")

steps = [3763, 3712, 6309, 6345, 6867, 6086, 6459, 3653, 6126, 5873, 5799, 5849, 3775, 5034, 3587]

with open(log_path, "r", encoding="utf-8") as f:
    for idx, line in enumerate(f):
        if idx in steps:
            data = json.loads(line)
            tool_calls = data.get('tool_calls', [])
            for tc in tool_calls:
                content = tc.get('args', {}).get('Content', '')
                if any(w in content.lower() for w in ["ancient's valley", "ancients-valley"]):
                    print(f"Step {idx} has Ancient's Valley in tool {tc.get('name')}: length {len(content)}")
                    # search for presets or cuts
                    for sub in content.split('\n'):
                        if any(w in sub.lower() for w in ['preset', 'cut', 'stk_presets', 'localcuts', 'biome_presets']):
                            if any(w in sub.lower() for w in ['ancient', 'av', 'valley']):
                                print('  ', sub[:120])
