with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

import re
matches = re.findall(r'biome[a-zA-Z0-9_]*', text)
print('Distinct biome words in template.html:', sorted(list(set(matches))))
