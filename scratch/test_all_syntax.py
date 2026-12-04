import subprocess
import re

with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

scripts = re.findall(r'<script(?:\s+[^>]*)?>(.*?)</script>', text, re.DOTALL)
all_ok = True
for i, s in enumerate(scripts):
    s_test = s.replace('const DATA = /*DATA*/;', 'const DATA = {"clips":[],"categories":[],"statuses":[]};')
    fp = fr'C:\Users\travi\Documents\krator-master\scratch\syntax_test_{i}.js'
    with open(fp, 'w', encoding='utf-8') as sf:
        sf.write(s_test)
    res = subprocess.run(['node', '--check', fp], capture_output=True, text=True)
    if res.returncode != 0:
        print(f'Error in block {i}:', res.stderr)
        all_ok = False
    else:
        print(f'Block {i}: SYNTAX OK')

if all_ok:
    print('ALL SCRIPTS COMPILED WITH ZERO SYNTAX ERRORS!')
