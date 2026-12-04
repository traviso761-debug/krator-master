import sys
sys.stdout.reconfigure(encoding='utf-8')
with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    lines = f.readlines()

for i, line in enumerate(lines):
    if 'saved' in line.lower() and ('cut' in line.lower() or 'work' in line.lower()):
        print(f'{i+1}: {line.strip()[:100]}')
