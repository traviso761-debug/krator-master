with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

start = text.find('const STK_PRESETS = {')
end = text.find('let currentSoundtrack =', start)
block = text[start:end]
print(f'STK_PRESETS block length: {len(block)}')
import re
print('Regions:', re.findall(r"'([a-z0-9_-]+)':\s*\{", block))
