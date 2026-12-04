import sys

sys.stdout.reconfigure(encoding='utf-8')

with open(r'C:\Users\travi\Documents\krator-master\scratch\step_3607_preset_scenes.js', 'r', encoding='utf-8') as f:
    text = f.read()

# print ancients-valley scene
av_end = text.find("id: 'preset_savannah'")
if av_end != -1:
    print(text[:av_end])
else:
    print(text[:3000])
