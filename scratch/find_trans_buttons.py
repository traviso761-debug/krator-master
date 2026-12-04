import sys
sys.stdout.reconfigure(encoding='utf-8')

with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

# Search for stk-riser or stk-hit or stk-tail in HTML
for term in ['stk-riser', 'stk-hit', 'stk-tail', 'triggerTransitionFX']:
    pos = 0
    while True:
        pos = text.find(term, pos)
        if pos == -1: break
        print(f"Match {term} at {pos}:")
        print(text[max(0, pos-100):min(len(text), pos+200)])
        print('-'*40)
        pos += len(term)
