import sys
sys.stdout.reconfigure(encoding='utf-8')

with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

pos = text.find("'hyperjungle': {", text.find("const BIOME_PRESETS = {"))
print(text[pos+600:pos+1600])
