with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

start = text.find('const STK_PRESETS = {')
end = text.find('let currentSoundtrack =', start)
block = text[start:end]

print(block[7991:9500])
print('=== END OF SAVANNAH ===')
sav_end = block.find('};', 7991)
print(f'sav_end: {sav_end}, block length: {len(block)}')
print(block[sav_end:sav_end+500])
