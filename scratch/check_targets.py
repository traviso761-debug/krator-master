with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

target1 = "const STK_PRESETS = {"
print("Target 1 found:", target1 in text)

target2 = """function syncSoundtrackPresetOptions() {
  const sel = $('stk-preset-sel');
  const targetSel = $('stk-target-preset-sel');
  if (!sel) return;
  sel.textContent = '';
  if (targetSel) targetSel.textContent = '';

  const optG1 = el('optgroup'); optG1.label = 'Built-in Regional Presets';
  const optG2 = el('optgroup'); optG2.label = 'Built-in Regional Presets';

  Object.values(STK_PRESETS).forEach(p => {
    const o1 = el('option', '', esc(p.name)); o1.value = p.region; optG1.appendChild(o1);
    const o2 = el('option', '', esc(p.name)); o2.value = p.region; optG2.appendChild(o2);
  });
  sel.appendChild(optG1);
  if (targetSel) targetSel.appendChild(optG2);

  const customKeys = Object.keys(savedSoundtracks);
  if (customKeys.length) {
    const optGC1 = el('optgroup'); optGC1.label = 'Saved Custom Soundtracks';
    const optGC2 = el('optgroup'); optGC2.label = 'Saved Custom Soundtracks';
    customKeys.forEach(k => {
      const p = savedSoundtracks[k];
      const o1 = el('option', '', esc(p.name || k)); o1.value = k; optGC1.appendChild(o1);
      const o2 = el('option', '', esc(p.name || k)); o2.value = k; optGC2.appendChild(o2);
    });
    sel.appendChild(optGC1);
    if (targetSel) targetSel.appendChild(optGC2);
  }
}"""
print("Target 2 found:", target2 in text)

target3 = """if ($('stk-load-preset-btn')) $('stk-load-preset-btn').onclick = () => {
  const k = $('stk-preset-sel').value;
  const p = STK_PRESETS[k] || savedSoundtracks[k];
  if (p) {
    currentSoundtrack = JSON.parse(JSON.stringify(p));
    renderSoundtrackEditor();
    if (stkLive) playSoundtrack();
    stkFeedback('Loaded region soundtrack: ' + currentSoundtrack.name);
  }
};"""
print("Target 3 found:", target3 in text)
