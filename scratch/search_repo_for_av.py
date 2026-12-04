import os, sys

sys.stdout.reconfigure(encoding='utf-8')

for root_dir in [r'C:\Users\travi\Documents\krator-master', r'C:\Users\travi\Documents\krator-audio']:
    for dirpath, dirnames, filenames in os.walk(root_dir):
        # skip git and node_modules
        if '.git' in dirpath or 'node_modules' in dirpath or 'scratch' in dirpath:
            continue
        for f in filenames:
            if f.endswith(('.json', '.js', '.html', '.md')):
                fp = os.path.join(dirpath, f)
                try:
                    with open(fp, 'r', encoding='utf-8', errors='ignore') as fl:
                        content = fl.read()
                        if 'ancients-valley' in content or 'Ancient\'s Valley' in content:
                            cnt = content.count('clip')
                            print(f"{fp}: size={len(content)}, clip count={cnt}")
                except Exception as e:
                    pass
