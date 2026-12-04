import sys
sys.stdout.reconfigure(encoding='utf-8')

with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

pos = text.find('id="stk-riser-name"')
if pos == -1:
    pos = text.find("id='stk-riser-name'")
print("HTML markup around stk-riser-name at pos:", pos)
print(text[pos-400:pos+2500])
