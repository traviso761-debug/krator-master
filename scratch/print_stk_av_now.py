import sys

sys.stdout.reconfigure(encoding='utf-8')

with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

pos = text.find("const STK_PRESETS = {")
end = text.find("'iziz':", pos)
print("=== STK_PRESETS ancients-valley ===")
print(text[pos:end])
