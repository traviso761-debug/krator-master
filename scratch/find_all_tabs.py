with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    lines = f.readlines()

for i, line in enumerate(lines):
    if '<section id="tab-' in line:
        print(f'{i+1}: {line.strip()[:100]}')
