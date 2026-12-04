with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\build.js', 'r', encoding='utf-8') as f:
    text = f.read()

print('build.js categories:')
idx = text.find('categories')
if idx != -1:
    print(text[idx-50:idx+400])
