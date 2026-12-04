with open(r'C:\Users\travi\Documents\krator-master\scratch\patch_stk_presets.py', 'r', encoding='utf-8') as f:
    text = f.read()

print('Length of patch_stk_presets.py:', len(text))
for line in text.splitlines()[:50]:
    print(line)
