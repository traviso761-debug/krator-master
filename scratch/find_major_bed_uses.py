import re, sys

sys.stdout.reconfigure(encoding='utf-8')

with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

for m in re.finditer(r'stk\.bed\.major', text):
    pos = m.start()
    print(f"\n=== Match at {pos} ===")
    print(text[max(0, pos-80):min(len(text), pos+200)])
