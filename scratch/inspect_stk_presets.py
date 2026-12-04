with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

start = text.find('const STK_PRESETS = {')
end = text.find('let currentSoundtrack =', start)
print(text[start:start+1200])
