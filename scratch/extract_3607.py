import sys, json, os

sys.stdout.reconfigure(encoding='utf-8')

with open(r'C:\Users\travi\Documents\krator-master\scratch\dump_step_3607.json', 'r', encoding='utf-8') as f:
    data = json.load(f)

content = data['tool_calls'][0]['args']['Content']

# Find STK_PRESETS
start = content.find("const STK_PRESETS = {")
end = content.find("let currentSoundtrack = JSON.parse(JSON.stringify(STK_PRESETS['ancients-valley']));", start)

stk_code = content[start:end]
with open(r'C:\Users\travi\Documents\krator-master\scratch\step_3607_stk_presets.js', 'w', encoding='utf-8') as out:
    out.write(stk_code)

print("Wrote STK_PRESETS from 3607, length:", len(stk_code))

# Also find PRESET_SCENES
p_start = content.find("const PRESET_SCENES = [")
p_end = content.find("let scenes = [];", p_start)
if p_end == -1:
    p_end = content.find("function getSceneTracks()", p_start)
if p_end == -1:
    p_end = p_start + 10000

scenes_code = content[p_start:p_end]
with open(r'C:\Users\travi\Documents\krator-master\scratch\step_3607_preset_scenes.js', 'w', encoding='utf-8') as out:
    out.write(scenes_code)

print("Wrote PRESET_SCENES from 3607, length:", len(scenes_code))
