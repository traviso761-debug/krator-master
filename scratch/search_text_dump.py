import json

for step in [3123, 3135, 3193, 3195, 3607]:
    fp = fr'C:\Users\travi\Documents\krator-master\scratch\dump_step_{step}.json'
    with open(fp, 'r', encoding='utf-8') as f:
        txt = f.read()
    print(f'=== STEP {step} ===')
    idx = 0
    while True:
        pos = txt.lower().find('ancient', idx)
        if pos == -1:
            break
        print(f'  Match at {pos}:')
        start = max(0, pos - 100)
        end = min(len(txt), pos + 400)
        print(txt[start:end].replace('\\n', '\n').replace('\\"', '"'))
        print('  ------------------')
        idx = pos + 400
