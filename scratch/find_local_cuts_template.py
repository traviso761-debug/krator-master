import sys

sys.stdout.reconfigure(encoding='utf-8')

with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

pos = 0
while True:
    pos = text.find('localCuts', pos)
    if pos == -1: break
    print(f"=== pos {pos} ===")
    print(text[max(0, pos-40):min(len(text), pos+150)])
    pos += 9
