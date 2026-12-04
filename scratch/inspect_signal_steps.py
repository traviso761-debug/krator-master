import sys, json, os

sys.stdout.reconfigure(encoding='utf-8')

app_data = r"C:\Users\travi\.gemini\antigravity"
conv_id = "b9ab1eb0-3105-4308-899e-8fa987f739e3"
log_path = os.path.join(app_data, "brain", conv_id, ".system_generated", "logs", "transcript_full.jsonl")

steps_to_inspect = [4531, 4558, 4588, 4612, 4620, 4624, 4628, 4735, 4737, 5007, 5027, 5169, 5172, 5185, 5209]

with open(log_path, "r", encoding="utf-8") as f:
    for idx, line in enumerate(f):
        if idx in steps_to_inspect:
            data = json.loads(line)
            tool_calls = data.get('tool_calls', [])
            content = data.get('content', '')
            print(f"=== Step {idx}: type={data.get('type')}, tools={len(tool_calls)}, content_len={len(content)} ===")
            if content:
                print("  Content preview:", content[:200].replace('\n', ' '))
            for tc in tool_calls:
                name = tc.get('name')
                args = tc.get('args', {})
                print(f"  Tool {name}:")
                for k, v in args.items():
                    vstr = str(v)
                    if any(w in vstr.lower() for w in ['ancient signal', 'speedy', 'cut', 'preset', 'stk_presets', 'localcuts', 'ancients-valley']):
                        print(f"    arg {k} (len {len(vstr)}):")
                        for subline in vstr.split('\n'):
                            if any(w in subline.lower() for w in ['ancient signal', 'speedy', 'av_', 'ancients-valley', 'localcuts', 'cut']):
                                print(f"      {subline[:120]}")
