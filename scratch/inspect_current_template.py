import sys

sys.stdout.reconfigure(encoding='utf-8')

with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

for term in ['const STK_PRESETS =', 'const BIOME_PRESETS =', 'const CULTURE_PRESETS =', 'const PRESET_SCENES =', 'localCuts']:
    pos = text.find(term)
    print(f"=== {term} (pos {pos}) ===")
    if pos != -1:
        print(text[pos:pos+600])
        print("-----------------------------------")
