import sys

sys.stdout.reconfigure(encoding='utf-8')

with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

pos_b = text.find("'ancients-valley': {", text.find("const BIOME_PRESETS = {"))
if pos_b != -1:
    print("=== BIOME_PRESETS ancients-valley ===")
    print(text[pos_b:pos_b+1000])
else:
    print("ancients-valley NOT in BIOME_PRESETS!")

pos_c = text.find("'ancients-valley': {", text.find("const CULTURE_PRESETS = {"))
if pos_c != -1:
    print("=== CULTURE_PRESETS ancients-valley ===")
    print(text[pos_c:pos_c+1000])
else:
    print("ancients-valley NOT in CULTURE_PRESETS!")
