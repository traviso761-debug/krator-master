import sys

sys.stdout.reconfigure(encoding='utf-8')

with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

pos = text.find('function loadSelectedSoundtrackPreset()')
print(text[pos:pos+2500])
