with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

# 1. Add ancients-valley to BIOME_PRESETS
av_biome = """const BIOME_PRESETS = {
  'ancients-valley': {
    id: 'ancients-valley',
    name: "Ancient's Valley (Relics & Toxic Lake)",
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_av_geiger',
          clip: 'pixabay-sci-fi-geiger-mono-222759',
          name: 'Sci-Fi Geiger Counter (Radiation Detector)',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0,
          every: 10,
          jitter: 3
        },
        {
          id: 'env_av_wind',
          clip: 'adobe-ambience-nature-field-windy-02',
          name: 'Wasteland Prairie Gale Wind Bed',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0,
          every: 15,
          jitter: 5
        }
      ]
    },
    stings: [
      {
        id: 'sting_av_alien_talk',
        clip: 'pixabay-alien-talking-312011',
        name: 'Alien Talking (Extraterrestrial Vocalizations)',
        vol: 0.85,
        interval: 300,
        jitterPct: 40,
        chance: 90,
        pitch: 0,
        pitchVar: 3.0,
        pan: 0,
        panVar: 0.7
      },
      {
        id: 'sting_av_robo_menace',
        clip: 'pixabay-robo-alien-menace_cybernetic-alien-creature_fnx-sound-28',
        name: 'Robo Alien Menace Cybernetic Creature',
        vol: 0.80,
        interval: 420,
        jitterPct: 50,
        chance: 80,
        pitch: -2,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },"""

text = text.replace("const BIOME_PRESETS = {", av_biome)

# 2. Add ancients-valley to CULTURE_PRESETS
av_culture = """const CULTURE_PRESETS = {
  'ancients-valley': {
    id: 'ancients-valley',
    name: "Ancient's Valley (10-Min Relic Bed & Alien Vibration)",
    category: 'culture',
    bed: {
      bpm: 120,
      meter: 4,
      quantize: 'bar',
      transitions: {
        riserClip: 'adobe-production-element-title-transition-swell-01',
        riserLeadTime: 2.0,
        hitClip: 'adobe-production-element-title-transition-stab-dark-long-01',
        tailClip: 'adobe-production-element-title-transition-descend-01',
        vol: 0.90,
        autoOnCombat: true,
        autoOnXfade: true,
        filterSweep: true
      },
      major: {
        clip: 'music-ancient-valley-toxic-relics-10min',
        name: "Ancient Valley Relics & Toxic Lake (10-Minute Epic Bed)",
        vol: 0.85,
        fadeIn: 6.0,
        fadeOut: 5.0,
        duty: 70,
        cycle: 90
      },
      minors: [
        {
          id: 'minor_alien_vib',
          clip: 'pixabay-alien-exoplanetary-vibration-f-290898',
          name: 'Alien Exoplanetary Vibration',
          vol: 0.65,
          fadeIn: 5.0,
          fadeOut: 4.0,
          lockedToMajor: true,
          chance: 80,
          every: 45
        }
      ]
    },
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.25,
      envVol: 0.35,
      holdTail: 5.0,
      dangerTracks: [
        {
          id: 'combat_av_danger',
          clip: 'pixabay-space-alien-sci-fi-game-dark-ambient-soundtrack-289895',
          name: 'Ancient Valley Alien Ruin Danger',
          vol: 0.85,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_av_full',
          clip: 'pixabay-ancient-war-drums-thunder-groove',
          name: 'Ancient War Drums',
          vol: 0.90,
          fadeIn: 2.0,
          fadeOut: 4.0
        }
      ]
    }
  },"""

text = text.replace("const CULTURE_PRESETS = {", av_culture)

# 3. Update syncSoundtrackPresetOptions to include savedSoundtracks
old_sync = """function syncSoundtrackPresetOptions() {
  const bSel = $('stk-biome-sel');
  const cSel = $('stk-culture-sel');
  const sel = $('stk-preset-sel');
  const targetSel = $('stk-target-preset-sel');

  // Populate Layer 1 Biome Dropdown
  if (bSel) {
    const prevB = bSel.value;
    bSel.textContent = '';
    const bGroup = el('optgroup'); bGroup.label = 'Biomes & Regions (Layer 1)';
    Object.values(BIOME_PRESETS).forEach(b => {
      const opt = el('option', '', esc(b.name));
      opt.value = b.id;
      bGroup.appendChild(opt);
    });
    bSel.appendChild(bGroup);
    if (currentSoundtrack && currentSoundtrack.biomeId && BIOME_PRESETS[currentSoundtrack.biomeId]) bSel.value = currentSoundtrack.biomeId;
    else if (prevB && BIOME_PRESETS[prevB]) bSel.value = prevB;
    else bSel.value = 'hyperjungle';
  }

  // Populate Layer 2 Culture Dropdown
  if (cSel) {
    const prevC = cSel.value;
    cSel.textContent = '';
    const cGroup = el('optgroup'); cGroup.label = 'Cultures & Motifs (Layer 2)';
    Object.values(CULTURE_PRESETS).forEach(c => {
      const opt = el('option', '', esc(c.name));
      opt.value = c.id;
      cGroup.appendChild(opt);
    });
    cSel.appendChild(cGroup);
    if (currentSoundtrack && currentSoundtrack.cultureId && CULTURE_PRESETS[currentSoundtrack.cultureId]) cSel.value = currentSoundtrack.cultureId;
    else if (prevC && CULTURE_PRESETS[prevC]) cSel.value = prevC;
    else cSel.value = 'iziz';
  }

  // Populate Legacy / Target Dropdown
  if (targetSel) {
    targetSel.textContent = '';
    const optG = el('optgroup'); optG.label = 'Combination & Regional Presets';
    Object.values(STK_PRESETS).forEach(p => {
      const o = el('option', '', esc(p.name)); o.value = p.region; optG.appendChild(o);
    });
    targetSel.appendChild(optG);
  }

  if (sel) {
    sel.textContent = '';
    Object.values(STK_PRESETS).forEach(p => {
      const o = el('option', '', esc(p.name)); o.value = p.region; sel.appendChild(o);
    });
  }
}"""

new_sync = """function syncSoundtrackPresetOptions() {
  const bSel = $('stk-biome-sel');
  const cSel = $('stk-culture-sel');
  const sel = $('stk-preset-sel');
  const targetSel = $('stk-target-preset-sel');

  const customKeys = Object.keys(savedSoundtracks);

  // Populate Layer 1 Biome Dropdown
  if (bSel) {
    const prevB = bSel.value;
    bSel.textContent = '';
    const bGroup = el('optgroup'); bGroup.label = 'Biomes & Regions (Layer 1)';
    Object.values(BIOME_PRESETS).forEach(b => {
      const opt = el('option', '', esc(b.name));
      opt.value = b.id;
      bGroup.appendChild(opt);
    });
    bSel.appendChild(bGroup);

    if (customKeys.length) {
      const bCustomGroup = el('optgroup'); bCustomGroup.label = 'Saved Custom Soundtracks';
      customKeys.forEach(k => {
        const p = savedSoundtracks[k];
        const opt = el('option', '', esc(p.name || k));
        opt.value = k;
        bCustomGroup.appendChild(opt);
      });
      bSel.appendChild(bCustomGroup);
    }

    if (currentSoundtrack && currentSoundtrack.biomeId && (BIOME_PRESETS[currentSoundtrack.biomeId] || savedSoundtracks[currentSoundtrack.biomeId])) {
      bSel.value = currentSoundtrack.biomeId;
    } else if (currentSoundtrack && currentSoundtrack.region && (BIOME_PRESETS[currentSoundtrack.region] || savedSoundtracks[currentSoundtrack.region])) {
      bSel.value = currentSoundtrack.region;
    } else if (prevB && (BIOME_PRESETS[prevB] || savedSoundtracks[prevB])) {
      bSel.value = prevB;
    } else {
      bSel.value = 'ancients-valley';
    }
  }

  // Populate Layer 2 Culture Dropdown
  if (cSel) {
    const prevC = cSel.value;
    cSel.textContent = '';
    const cGroup = el('optgroup'); cGroup.label = 'Cultures & Motifs (Layer 2)';
    Object.values(CULTURE_PRESETS).forEach(c => {
      const opt = el('option', '', esc(c.name));
      opt.value = c.id;
      cGroup.appendChild(opt);
    });
    cSel.appendChild(cGroup);

    if (customKeys.length) {
      const cCustomGroup = el('optgroup'); cCustomGroup.label = 'Saved Custom Soundtracks';
      customKeys.forEach(k => {
        const p = savedSoundtracks[k];
        const opt = el('option', '', esc(p.name || k));
        opt.value = k;
        cCustomGroup.appendChild(opt);
      });
      cSel.appendChild(cCustomGroup);
    }

    if (currentSoundtrack && currentSoundtrack.cultureId && (CULTURE_PRESETS[currentSoundtrack.cultureId] || savedSoundtracks[currentSoundtrack.cultureId])) {
      cSel.value = currentSoundtrack.cultureId;
    } else if (currentSoundtrack && currentSoundtrack.region && (CULTURE_PRESETS[currentSoundtrack.region] || savedSoundtracks[currentSoundtrack.region])) {
      cSel.value = currentSoundtrack.region;
    } else if (prevC && (CULTURE_PRESETS[prevC] || savedSoundtracks[prevC])) {
      cSel.value = prevC;
    } else {
      cSel.value = 'ancients-valley';
    }
  }

  // Populate Legacy / Target Dropdown
  if (targetSel) {
    targetSel.textContent = '';
    const optG = el('optgroup'); optG.label = 'Combination & Regional Presets';
    Object.values(STK_PRESETS).forEach(p => {
      const o = el('option', '', esc(p.name)); o.value = p.region; optG.appendChild(o);
    });
    targetSel.appendChild(optG);
    if (customKeys.length) {
      const optGC = el('optgroup'); optGC.label = 'Saved Custom Soundtracks';
      customKeys.forEach(k => {
        const p = savedSoundtracks[k];
        const o = el('option', '', esc(p.name || k)); o.value = k; optGC.appendChild(o);
      });
      targetSel.appendChild(optGC);
    }
  }

  if (sel) {
    sel.textContent = '';
    Object.values(STK_PRESETS).forEach(p => {
      const o = el('option', '', esc(p.name)); o.value = p.region; sel.appendChild(o);
    });
    if (customKeys.length) {
      customKeys.forEach(k => {
        const p = savedSoundtracks[k];
        const o = el('option', '', esc(p.name || k)); o.value = k; sel.appendChild(o);
      });
    }
  }
}"""

if old_sync in text:
    text = text.replace(old_sync, new_sync)
    print("Replaced syncSoundtrackPresetOptions with savedSoundtracks support!")
else:
    print("ERROR: old_sync not found")
    sys.exit(1)

with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'w', encoding='utf-8') as f:
    f.write(text)

print("Successfully restored Ancient's Valley and savedSoundtracks support in template.html!")
