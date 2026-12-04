with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

old_btn = """if ($('stk-load-preset-btn')) $('stk-load-preset-btn').onclick = () => {
  const k = $('stk-preset-sel').value;
  const p = STK_PRESETS[k] || savedSoundtracks[k];
  if (p) {
    currentSoundtrack = JSON.parse(JSON.stringify(p));
    renderSoundtrackEditor();
    if (stkLive) playSoundtrack();
    stkFeedback('Loaded region soundtrack: ' + currentSoundtrack.name);
  }
};"""

new_btn = """if ($('stk-load-preset-btn')) $('stk-load-preset-btn').onclick = () => {
  loadSelectedSoundtrackPreset();
};

if ($('stk-biome-sel')) $('stk-biome-sel').onchange = () => {
  loadSelectedSoundtrackPreset();
};

if ($('stk-culture-sel')) $('stk-culture-sel').onchange = () => {
  loadSelectedSoundtrackPreset();
};

document.querySelectorAll('input[name="stk-mode"]').forEach(r => {
  r.onchange = () => loadSelectedSoundtrackPreset();
});"""

if old_btn not in text:
    print("ERROR: old_btn not found")
else:
    text = text.replace(old_btn, new_btn)
    with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'w', encoding='utf-8') as f:
        f.write(text)
    print("Replaced button listener successfully!")
