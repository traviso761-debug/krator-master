import sys

sys.stdout.reconfigure(encoding='utf-8')

with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

print("==================== Minor Beds in tickSoundtrackDirector (pos 370500) ====================")
print(text[370500:373000])
