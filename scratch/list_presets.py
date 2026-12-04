import re, sys

sys.stdout.reconfigure(encoding='utf-8')

with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

bp_match = re.search(r'const BIOME_PRESETS = \{([\s\S]*?)\n\};', text)
if bp_match:
    keys = re.findall(r"['\"]([a-zA-Z0-9_-]+)['\"]\s*:", bp_match.group(1))
    print('BIOME_PRESETS keys count:', len(keys))
    print('Sample keys:', keys[:30])

cp_match = re.search(r'const CULTURE_PRESETS = \{([\s\S]*?)\n\};', text)
if cp_match:
    keys = re.findall(r"['\"]([a-zA-Z0-9_-]+)['\"]\s*:", cp_match.group(1))
    print('\nCULTURE_PRESETS keys count:', len(keys))
    print('Sample keys:', keys[:30])
