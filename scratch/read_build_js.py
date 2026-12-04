with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\build.js', 'r', encoding='utf-8') as f:
    lines = f.readlines()

for i in range(0, 60):
    print(f'{i+1}: {lines[i]}', end='')
