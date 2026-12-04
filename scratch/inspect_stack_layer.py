import sys
sys.stdout.reconfigure(encoding='utf-8')

with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

lines = text.splitlines()
for i, line in enumerate(lines):
    if any(k in line for k in ['stackClip', 'stackBuf', 'ed-mode-layer', 'ed.stack', 'appendClipToCutChain', 'cutChain']):
        print(f'{i+1}: {line[:120]}')
