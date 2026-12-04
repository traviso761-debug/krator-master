import re

with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

# Find presets in STK_PRESETS
presets = re.findall(r"'(ancients-valley|iziz|hyperjungle|savannah|[a-z0-9_-]+)':\s*\{", text[text.find('const STK_PRESETS = {'):text.find('const savedSoundtracks')])
print('STK_PRESETS keys found:', set(presets))
