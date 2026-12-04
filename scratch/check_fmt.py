import sys
sys.stdout.reconfigure(encoding='utf-8')

with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

pos = 0
while True:
    pos = text.find('function fmt(', pos)
    if pos == -1: break
    print(f"Match at {pos}:")
    print(text[pos:pos+300])
    print('-'*30)
    pos += 13
