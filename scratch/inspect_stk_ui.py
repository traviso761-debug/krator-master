with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    lines = f.readlines()

for i in range(7690, 8010):
    if i < len(lines):
        line = lines[i]
        if any(term in line for term in ['stk-preset-sel', 'loadSoundtrackPreset', 'currentSoundtrack', 'STK_PRESETS', 'savedSoundtracks']):
            print(f'{i+1}: {line.strip()[:100]}')
