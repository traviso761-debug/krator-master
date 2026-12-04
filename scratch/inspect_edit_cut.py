import sys
sys.stdout.reconfigure(encoding='utf-8')

with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    lines = f.read().splitlines()

for i in range(2565, 2615):
    if i < len(lines):
        print(f'{i+1}: {lines[i]}')
