with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

old_load = """function loadSelectedSoundtrackPreset() {
  const mode = getSoundtrackMode();
  const bKey = $('stk-biome-sel') ? $('stk-biome-sel').value : 'hyperjungle';
  const cKey = $('stk-culture-sel') ? $('stk-culture-sel').value : 'iziz';

  if (mode === 'combo') {
    currentSoundtrack = buildCompositeSoundtrack(bKey, cKey);
  } else if (mode === 'culture') {
    const c = CULTURE_PRESETS[cKey] || savedSoundtracks[cKey] || CULTURE_PRESETS['iziz'];
    currentSoundtrack = JSON.parse(JSON.stringify(c));
    if (!currentSoundtrack.env) currentSoundtrack.env = { duckVol: 0.4, tracks: [] };
  } else if (mode === 'biome') {
    const b = BIOME_PRESETS[bKey] || savedSoundtracks[bKey] || BIOME_PRESETS['hyperjungle'];
    currentSoundtrack = JSON.parse(JSON.stringify(b));
    if (!currentSoundtrack.bed) currentSoundtrack.bed = { bpm: 120, meter: 4, major: {}, minors: [] };
    if (!currentSoundtrack.combat) currentSoundtrack.combat = { dangerTracks: [], fullCombatTracks: [] };
  }

  ensureCombatTracks(currentSoundtrack.combat);
  renderSoundtrackEditor();
  if (stkLive) playSoundtrack();
  stkFeedback('Loaded soundtrack (' + mode.toUpperCase() + '): ' + currentSoundtrack.name);
}"""

new_load = """function loadSelectedSoundtrackPreset() {
  const mode = getSoundtrackMode();
  const bKey = $('stk-biome-sel') ? $('stk-biome-sel').value : 'ancients-valley';
  const cKey = $('stk-culture-sel') ? $('stk-culture-sel').value : 'ancients-valley';

  if (savedSoundtracks[bKey] && (mode === 'biome' || !savedSoundtracks[cKey])) {
    currentSoundtrack = JSON.parse(JSON.stringify(savedSoundtracks[bKey]));
  } else if (savedSoundtracks[cKey] && mode === 'culture') {
    currentSoundtrack = JSON.parse(JSON.stringify(savedSoundtracks[cKey]));
  } else if (mode === 'combo') {
    if (bKey === 'ancients-valley' && cKey === 'ancients-valley' && STK_PRESETS['ancients-valley']) {
      currentSoundtrack = JSON.parse(JSON.stringify(STK_PRESETS['ancients-valley']));
    } else {
      currentSoundtrack = buildCompositeSoundtrack(bKey, cKey);
    }
  } else if (mode === 'culture') {
    const c = CULTURE_PRESETS[cKey] || savedSoundtracks[cKey] || STK_PRESETS[cKey] || CULTURE_PRESETS['ancients-valley'];
    currentSoundtrack = JSON.parse(JSON.stringify(c));
    if (!currentSoundtrack.env) currentSoundtrack.env = { duckVol: 0.4, tracks: [] };
  } else if (mode === 'biome') {
    const b = BIOME_PRESETS[bKey] || savedSoundtracks[bKey] || STK_PRESETS[bKey] || BIOME_PRESETS['ancients-valley'];
    currentSoundtrack = JSON.parse(JSON.stringify(b));
    if (!currentSoundtrack.bed) currentSoundtrack.bed = { bpm: 120, meter: 4, major: {}, minors: [] };
    if (!currentSoundtrack.combat) currentSoundtrack.combat = { dangerTracks: [], fullCombatTracks: [] };
  }

  ensureCombatTracks(currentSoundtrack.combat);
  renderSoundtrackEditor();
  if (stkLive) playSoundtrack();
  stkFeedback('Loaded soundtrack (' + mode.toUpperCase() + '): ' + currentSoundtrack.name);
}"""

if old_load not in text:
    print("ERROR: old_load not found")
else:
    text = text.replace(old_load, new_load)
    with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'w', encoding='utf-8') as f:
        f.write(text)
    print("Updated loadSelectedSoundtrackPreset successfully!")
