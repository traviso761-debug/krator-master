import sys
sys.stdout.reconfigure(encoding='utf-8')

with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

pos = 0
for term in ['stopAudition', 'auditioning', 'auditionNode']:
    idx = 0
    while True:
        idx = text.find(term, idx)
        if idx == -1: break
        print(f"Match {term} at {idx}:")
        print(text[max(0, idx-50):min(len(text), idx+150)])
        print('-'*30)
        idx += len(term)
