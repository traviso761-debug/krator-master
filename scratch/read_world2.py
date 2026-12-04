with open(r'C:\Users\travi\Documents\krator-master\biomes\WORLD.md', 'r', encoding='utf-8') as f:
    lines = f.readlines()
for i in range(25, min(80, len(lines))):
    print(f'{i+1}: {lines[i]}', end='')
