import sys
sys.stdout.reconfigure(encoding='utf-8')
with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    lines = f.readlines()

for i, line in enumerate(lines):
    if 'renderBoard' in line or 'function drawBoard' in line or 'function renderLib' in line or 'drawClipRow' in line or 'clipRow' in line or 'board.append' in line:
        print(f'{i+1}: {line.strip()[:100]}')
