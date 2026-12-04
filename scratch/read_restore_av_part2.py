with open(r'C:\Users\travi\Documents\krator-master\scratch\restore_av.py', 'r', encoding='utf-8') as f:
    text = f.read()

for i, line in enumerate(text.splitlines()[60:200]):
    print(line)
