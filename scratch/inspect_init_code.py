with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

idx = text.find('var currentSoundtrack = null;')
print(text[idx-50:idx+400])
