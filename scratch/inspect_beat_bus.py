with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    lines = f.readlines()

for i in range(8855, 8915):
    print(f'{i+1}: {lines[i]}', end='')
