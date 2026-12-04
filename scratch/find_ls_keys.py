import re

with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

keys = set(re.findall(r'LS_[A-Z_]+', text))
print('LocalStorage keys:', keys)
for k in keys:
    m = re.search(r'const\s+' + k + r'\s*=\s*[\'"]([^\'"]+)[\'"]', text)
    if m:
        print(f'{k} = {m.group(1)}')
