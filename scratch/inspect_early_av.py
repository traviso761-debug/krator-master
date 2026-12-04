import sys, json, os

sys.stdout.reconfigure(encoding='utf-8')

app_data = r"C:\Users\travi\.gemini\antigravity"
conv_id = "b9ab1eb0-3105-4308-899e-8fa987f739e3"
log_path = os.path.join(app_data, "brain", conv_id, ".system_generated", "logs", "transcript_full.jsonl")

# Steps to inspect: 2763, 2765, 2767, 2772, 2775, 2777, 2779, 2785, 2787, 2795, 2797, 2807, 2809, 2811, 2825, 2853, 2879, 2901
steps_to_check = [2766, 2768, 2772, 2775, 2777, 2779, 2785, 2787, 2795, 2797, 2807, 2809, 2811, 2825, 2853, 2879, 2901]

with open(log_path, "r", encoding="utf-8") as f:
    for idx, line in enumerate(f):
        if idx in steps_to_check:
            data = json.loads(line)
            tool_calls = data.get('tool_calls', [])
            for tc in tool_calls:
                name = tc.get('name')
                args = tc.get('args', {})
                print(f"Step {idx} tool {name}:")
                for k, v in args.items():
                    val_str = str(v)
                    if any(w in val_str.lower() for w in ["ancient", "av1", "scene", "preset"]):
                        print(f"  arg {k} (len {len(val_str)}):")
                        for sub in val_str.split("\n"):
                            if any(w in sub.lower() for w in ["ancient", "av1", "preset_scene", "localcuts"]):
                                print(f"    {sub[:120]}")
