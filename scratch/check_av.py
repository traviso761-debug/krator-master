with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

print("ancients-valley in text:", 'ancients-valley' in text)
idx = text.find("'ancients-valley':")
if idx != -1:
    print(text[idx:idx+400])
else:
    print("Not found by exact key")
