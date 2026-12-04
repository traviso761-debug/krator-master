import os

matches = []
for root, dirs, files in os.walk('C:/Users/travi/Documents/krator-master/core/audio'):
    for f in files:
        if f.endswith('.js') or f.endswith('.json') or f.endswith('.md'):
            p = os.path.join(root, f)
            with open(p, 'r', encoding='utf-8', errors='ignore') as fl:
                text = fl.read()
                if 'swhighlands' in text or 'nwlowlands' in text or 'wouterwall' in text:
                    matches.append((p, text.count('swhighlands'), text.count('nwlowlands'), text.count('wouterwall')))

for m in matches:
    print(m)
