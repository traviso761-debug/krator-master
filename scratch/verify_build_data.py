import json, sys

sys.stdout.reconfigure(encoding='utf-8')

with open(r'C:\Users\travi\Documents\krator-audio\lab\index.html', 'r', encoding='utf-8') as f:
    html = f.read()

# Extract DATA = { ... }
start = html.find('const DATA = {')
if start == -1:
    start = html.find('DATA = {')

for uid in ['user-ancient-bass-loop', 'user-voth-hooks', 'user-hexapod-gait-heavy']:
    if uid in html:
        print(f"✓ Found in index.html: {uid}")
    else:
        print(f"✗ MISSING in index.html: {uid}")
