import subprocess

fp = r'C:\Users\travi\Documents\krator-master\scratch\temp_script_1.js'
with open(fp, 'r', encoding='utf-8') as f:
    text = f.read()

text = text.replace('/*DATA*/', '{"clips":[],"categories":[],"statuses":[]}')
with open(fp, 'w', encoding='utf-8') as f:
    f.write(text)

res = subprocess.run(['node', '--check', fp], capture_output=True, text=True)
if res.returncode != 0:
    print('Syntax error:')
    print(res.stderr)
else:
    print('ALL SCRIPT BLOCKS HAVE ZERO SYNTAX ERRORS!')
