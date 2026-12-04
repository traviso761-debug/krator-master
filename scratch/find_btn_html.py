with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

pos = 0
while True:
    pos = text.find('stk-save-preset-btn', pos)
    if pos == -1: break
    print(f"Match at {pos}:")
    print(text[max(0, pos-150):min(len(text), pos+200)])
    print("-" * 40)
    pos += 19
