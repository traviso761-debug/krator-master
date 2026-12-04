with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    lines = f.readlines()

for i in [7728, 7729, 7730, 7731, 7732, 7733, 7734, 8080, 8081, 8082, 8083, 8084]:
    print(f'{i+1}: {lines[i].strip()}')
