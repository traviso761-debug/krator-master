import sys

sys.stdout.reconfigure(encoding='utf-8')

with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

print("==================== 1. playSoundtrack (pos 351100) ====================")
print(text[351100:353000])

print("\n==================== 2. tickSoundtrackDirector (pos 368400) ====================")
print(text[368400:371000])
