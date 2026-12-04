import sys
sys.stdout.reconfigure(encoding='utf-8')

with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

lines = text.splitlines()
for i, line in enumerate(lines):
    if "$('cut-wav').onclick" in line or "id === 'cut-wav'" in line:
        for j in range(max(0, i-2), min(len(lines), i+30)):
            print(f'{j+1}: {lines[j]}')
        break
