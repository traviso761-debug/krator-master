import sys
sys.stdout.reconfigure(encoding='utf-8')

with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

idx = text.find("stk-export-json-btn")
while idx != -1:
    print(f"Match at {idx}:")
    print(text[max(0, idx-100):min(len(text), idx+300)])
    print("-" * 40)
    idx = text.find("stk-export-json-btn", idx + 19)
