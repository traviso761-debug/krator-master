import sys
sys.stdout.reconfigure(encoding='utf-8')

with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

for ckey in ['voth', 'lizardmen', 'coyoteman', 'airlessrim', 'eastabyss', 'godthrone', 'riftrim']:
    pos = text.find(f"'{ckey}': {{")
    print(f"\n==================== Preset: {ckey} (pos {pos}) ====================")
    if pos != -1:
        print(text[pos:pos+900])
