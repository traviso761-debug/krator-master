import sys
sys.stdout.reconfigure(encoding='utf-8')

with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

buttons = [
    'stk-audition-riser-btn',
    'stk-pick-riser-btn',
    'stk-audition-hit-btn',
    'stk-pick-hit-btn',
    'stk-audition-tail-btn',
    'stk-pick-tail-btn',
    'stk-riser-lead',
    'stk-trans-vol',
    'stk-trans-auto-combat',
    'stk-trans-auto-xfade',
    'stk-trans-spectral-lpf'
]

for b in buttons:
    matches = []
    idx = 0
    while True:
        idx = text.find(b, idx)
        if idx == -1: break
        matches.append(idx)
        idx += len(b)
    print(f"{b}: found {len(matches)} occurrences at indices {matches}")
