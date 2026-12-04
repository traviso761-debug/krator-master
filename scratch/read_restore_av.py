with open(r'C:\Users\travi\Documents\krator-master\scratch\restore_av.py', 'r', encoding='utf-8') as f:
    text = f.read()

print('Length of restore_av.py:', len(text))
for line in text.splitlines()[:60]:
    print(line)
