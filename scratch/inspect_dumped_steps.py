import json, re

for step in [3123, 3135, 3193, 3195, 3607]:
    fp = fr'C:\Users\travi\Documents\krator-master\scratch\dump_step_{step}.json'
    with open(fp, 'r', encoding='utf-8') as f:
        data = json.load(f)
    txt = json.dumps(data)
    print(f'=== STEP {step} (size {len(txt)}) ===')
    # search for ancients-valley or STK_PRESETS
    matches = re.findall(r'(\{[^{}]*["\']ancients-valley["\'][\s\S]*?\n\s*\})', txt)
    print(f'Found {len(matches)} matches in step {step}')
    for m in matches:
        print(m[:400])
        print('---')
