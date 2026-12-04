with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

# Update if (!currentSoundtrack)
old_init = """if (!currentSoundtrack) {
  currentSoundtrack = JSON.parse(JSON.stringify(STK_PRESETS['ancients-valley']));
}"""

new_init = """if (!currentSoundtrack) {
  currentSoundtrack = buildCompositeSoundtrack('hyperjungle', 'iziz');
}"""

text = text.replace(old_init, new_init)

# Update syncSoundtrackPresetOptions selection logic
old_b_sel = """    if (prevB && BIOME_PRESETS[prevB]) bSel.value = prevB;
    else bSel.value = 'hyperjungle';"""

new_b_sel = """    if (currentSoundtrack && currentSoundtrack.biomeId && BIOME_PRESETS[currentSoundtrack.biomeId]) bSel.value = currentSoundtrack.biomeId;
    else if (prevB && BIOME_PRESETS[prevB]) bSel.value = prevB;
    else bSel.value = 'hyperjungle';"""

text = text.replace(old_b_sel, new_b_sel)

old_c_sel = """    if (prevC && CULTURE_PRESETS[prevC]) cSel.value = prevC;
    else cSel.value = 'iziz';"""

new_c_sel = """    if (currentSoundtrack && currentSoundtrack.cultureId && CULTURE_PRESETS[currentSoundtrack.cultureId]) cSel.value = currentSoundtrack.cultureId;
    else if (prevC && CULTURE_PRESETS[prevC]) cSel.value = prevC;
    else cSel.value = 'iziz';"""

text = text.replace(old_c_sel, new_c_sel)

with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'w', encoding='utf-8') as f:
    f.write(text)

print("Updated init and dropdown sync!")
