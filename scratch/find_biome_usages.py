with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

import re
print("Occurrences of 'knownAreaColors':")
for m in re.finditer(r'knownAreaColors\s*=\s*\{([^}]+)\}', text):
    print(m.group(0))

print("\nOccurrences of 'biomes' or 'biome' dropdowns/filters:")
for m in re.finditer(r'<select[^>]*biome[^>]*>([\s\S]*?)</select>', text, re.IGNORECASE):
    print(m.group(0)[:300])

for m in re.finditer(r'const\s+(BIOME[A-Z0-9_]*)\s*=', text):
    print(m.group(0))
