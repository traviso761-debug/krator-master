with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

idx = text.find('stk-load-preset-btn')
while idx != -1:
    print('Found at', idx)
    print(repr(text[idx-30:idx+200]))
    idx = text.find('stk-load-preset-btn', idx+1)
