import sys

sys.stdout.reconfigure(encoding='utf-8')

with open(r'C:\Users\travi\Documents\krator-master\scratch\step_3607_stk_presets.js', 'r', encoding='utf-8') as f:
    text = f.read()

# print ancients-valley preset
av_end = text.find("'iziz':")
print(text[:av_end])
