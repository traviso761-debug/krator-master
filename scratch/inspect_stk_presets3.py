with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

start = text.find('const STK_PRESETS = {')
end = text.find('let currentSoundtrack =', start)
block = text[start:end]

for p in ['ancients-valley', 'iziz', 'hyperjungle', 'savannah']:
    idx = block.find(f"'{p}':")
    print(f'{p} starts at {idx}')
