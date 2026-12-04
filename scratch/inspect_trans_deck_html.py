import sys
sys.stdout.reconfigure(encoding='utf-8')

with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

pos = text.find('Tier 5 Transitions')
if pos == -1:
    pos = text.find('stk-riser-name')
print(text[pos-200:pos+2500])
