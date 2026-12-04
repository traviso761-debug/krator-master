import sys
sys.stdout.reconfigure(encoding='utf-8')

with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

for term in ['fmt', 'fmtDur', 'formatTime']:
    idx = 0
    while True:
        idx = text.find(term, idx)
        if idx == -1: break
        print(f"Match {term} at {idx}:")
        print(text[max(0, idx-40):min(len(text), idx+100)])
        print('-'*30)
        idx += len(term)
        if len(text) > 0 and idx > 100000: break
