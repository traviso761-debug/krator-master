const PRESET_SCENES = [
  {
    id: 'preset_ancients_valley',
    name: "Ancient's Valley (Relics & Toxic Lake)",
    tracks: [
      { id: 'av1', src: { clip: 'adobe-drone-production-element-imaging-alien-bed-01', name: 'Ancient Relic Resonance Bed' }, mode: 'bed', vol: 0.75 },
      { id: 'av2', src: { clip: 'adobe-ambience-ocean-shore-01', name: 'Terminal Lake Wash & Surf' }, mode: 'bed', vol: 0.65 },
      { id: 'av3', src: { clip: 'adobe-ambience-nature-field-windy-02', name: 'Slump Canyon Wind Bed' }, mode: 'bed', vol: 0.70 },
      { id: 'av4', src: { clip: 'pixabay-sci-fi-geiger-mono-222759', name: 'Sci-Fi Geiger Counter' }, mode: 'events', every: 12, vol: 0.75 },
      { id: 'av5', src: { clip: 'sfxmint-war-horn-02', name: 'Ancient Horn Echo' }, mode: 'events', every: 25, vol: 0.78 }
    ]
  },
  {
    id: 'preset_hyperjungle_savannah',
    name: "Hyperjungle ⟷ Savannah Crossfade",
    tracks: [
      { id: 'hj1', src: { clip: 'pixabay-rainforest-33441', name: 'Rainforest Canopy Ambience Bed' }, mode: 'bed', vol: 0.85 },
      { id: 'hj2', src: { clip: 'fs-423711', name: 'Tropical Birds & Coqui Wildlife' }, mode: 'events', every: 7, vol: 0.75 },
      { id: 'sav1', src: { clip: 'fs-202876', name: 'African Savannah Gale Wind Bed' }, mode: 'bed', vol: 0.80 },
      { id: 'sav2', src: { clip: 'kenney-jingles-pizzi-01', name: 'Savannah Shrub Stalkers' }, mode: 'events', every: 9, vol: 0.70 }
    ]
  },
  {
    id: 'preset_iziz_arcology',
    name: "Iziz Arcology (High-Tech & Industrial Drones)",
    tracks: [
      { id: 'iz1', src: { clip: 'adobe-drone-production-element-imaging-flange-low-tones-electrical-hum-01', name: 'Arcology Reactor Hum' }, mode: 'bed', vol: 0.80 },
      { id: 'iz2', src: { clip: 'adobe-industry-tool-air-compressor-blow-air-quick-01', name: 'Pneumatic Vent Relief Valve' }, mode: 'events', every: 10, vol: 0.75 },
      { id: 'iz3', src: { clip: 'pixabay-alien-talking-312011', name: 'Extraterrestrial Transmission' }, mode: 'events', every: 18, vol: 0.70 }
    ]
  }
];

function dissectSceneIntoSoundtrack(sc) {
  if (!sc || !Array.isArray(sc.tracks) || !sc.tracks.length) return null;
  const regId = slug(sc.name || 'custom_region');
  const stk = {
    id: 'soundtrack-' + regId,
    region: regId,
    name: (sc.name ? sc.name + ' (Soundtrack)' : 'Imported Region Soundtrack'),
    masterVol: sc.master != null ? sc.master : 0.9,
    bed: {
      major: { clip: null, vol: 0.85, fadeIn: 6.0, fadeOut: 5.0, duty: 70, cycle: 90 },
      minors: []
    },
    env: {
      duckVol: 0.40,
      tracks: []
    },
    stings: [],
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.25,
      envVol: 0.35,
      holdTail: 5.0,
      dangerTracks: [
        { id: uid(), clip: 'pixabay-rhythmic-tribal-groove-by-alien-i-trust-125_bpm-275682', name: 'Danger Skirmish Lead', vol: 0.85, fadeIn: 3.0, fadeOut: 3.0 }
      ],
      fullCombatTracks: [
        { id: uid(), clip: 'mixkit-cinematic-ancient-drums-heartbeat-487', name: 'Full Combat Battle Drums', vol: 0.95, fadeIn: 2.0, fadeOut: 3.0 }
      ]
    }
  };

  let assignedMajor = false;

  sc.tracks.forEach(tr => {
    const cid = tr.src && tr.src.clip;
    if (!cid) return;
    const meta = CLIPS[cid] || DATA.clips.find(c => c.id === cid) || {};
    const cat = meta.category || '';
    const tags = meta.tags || [];
    const isMusic = cat.startsWith('music.') || tags.some(t => ['music', 'melody', 'pad', 'flute', 'drone', 'chords', 'harp', 'theme'].includes(t));
    const isCombat = cat === 'music.combat' || tags.some(t => ['combat', 'battle', 'war', 'drums'].includes(t));
    const isEnv = cat === 'amb.bed' || cat === 'amb.element' || tags.some(t => ['rain', 'wind', 'jungle', 'ocean', 'water', 'cricket', 'swamp', 'river', 'atmosphere'].includes(t));

    if (isCombat) {
      if (!stk.combat.dangerTracks.length) {
        stk.combat.dangerTracks.push({ id: uid(), clip: cid, name: tr.src.name || meta.title || cid, vol: tr.vol || 0.85, fadeIn: 3, fadeOut: 3 });
      } else {
        stk.combat.fullCombatTracks.push({ id: uid(), clip: cid, name: tr.src.name || meta.title || cid, vol: tr.vol || 0.95, fadeIn: 2, fadeOut: 3 });
      }
      return;
    }

    if (tr.mode === 'bed' || isMusic) {
      if (!assignedMajor && (isMusic || cat.startsWith('music.'))) {
        stk.bed.major.clip = cid;
        stk.bed.major.vol = tr.vol || 0.85;
        assignedMajor = true;
      } else if (!assignedMajor) {
        stk.bed.major.clip = cid;
        stk.bed.major.vol = tr.vol || 0.85;
        assignedMajor = true;
      } else {
        stk.bed.minors.push({
          id: uid(),
          clip: cid,
          name: tr.src.name || meta.title || cid,
          vol: tr.vol || 0.65,
          fadeIn: tr.fadeIn || 4.0,
          fadeOut: tr.fadeOut || 3.0,
          lockedToMajor: true,
          chance: 80,
          every: 45
        });
      }
      return;
    }

    if (isEnv) {
      stk.env.tracks.push({
        id: uid(),
        clip: cid,
        name: tr.src.name || meta.title || cid,
        vol: tr.vol || 0.70,
        continuous: tr.mode === 'bed',
        stackable: true,
        fadeIn: 3.0,
        fadeOut: 3.0,
        dur: 15,
        every: tr.every || 45
      });
      return;
    }

    // Episodic Sting
    stk.stings.push({
      id: uid(),
      clip: cid,
      name: tr.src.name || meta.title || cid,
      vol: tr.vol || 0.80,
      interval: Math.max(120, (tr.every || 60) * 4),
      jitterPct: 40,
      chance: tr.chance || 85
    });
  });

  return stk;
}

function syncSavedScenesDropdown() {
  const sel = $('stk-saved-scenes-sel');
  if (!sel) return;
  sel.innerHTML = '';

  const defaultOpt = document.createElement('option');
  defaultOpt.value = '';
  defaultOpt.textContent = '-- Choose Soundscape to Dissect --';
  sel.appendChild(defaultOpt);

  // 1. Active Soundscape from Scene Tab (if available)
  if (typeof scene !== 'undefined' && scene && Array.isArray(scene.tracks) && scene.tracks.length) {
    const grpActive = document.createElement('optgroup');
    grpActive.label = 'Active Soundscape (Scene Tab)';
    const opt = document.createElement('option');
    opt.value = '__active_scene__';
    opt.textContent = 'Active: ' + (scene.name || 'Untitled Soundscape') + ' (' + scene.tracks.length + ' tracks)';
    grpActive.appendChild(opt);
    sel.appendChild(grpActive);
  }

  // 2. Built-in Demo Soundscapes
  const grpPresets = document.createElement('optgroup');
  grpPresets.label = 'Built-in Demo Soundscapes';
  PRESET_SCENES.forEach(ps => {
    const opt = document.createElement('option');
    opt.value = ps.id;
    opt.textContent = ps.name + ' (' + ps.tracks.length + ' tracks)';
    grpPresets.appendChild(opt);
  });
  sel.appendChild(grpPresets);

  // 3. User Saved Soundscapes (Cloud or LocalStorage)
  const userList = [...(savedScenes || []), ...(localScenes || [])];
  if (userList.length) {
    const grpUser = document.createElement('optgroup');
    grpUser.label = 'User Saved Soundscapes';
    userList.forEach(s => {
      const sc = s.m || s;
      const opt = document.createElement('option');
      opt.value = s.id || ('user_' + Math.random());
      opt.textContent = (sc.name || s.id || 'Untitled soundscape') + ' (' + (sc.tracks ? sc.tracks.length : 0) + ' tracks)';
      grpUser.appendChild(opt);
    });
    sel.appendChild(grpUser);
  }
}

if ($('stk-saved-scenes-sel')) {
  $('stk-saved-scenes-sel').onfocus = syncSavedScenesDropdown;
  $('stk-saved-scenes-sel').onmousedown = () => {
    if ($('stk-saved-scenes-sel').options.length <= 1) syncSavedScenesDropdown();
  };
}

/* ---------- REAL-TIME AUDIO PLAYBACK ENGINE ---------- */

async function playSoundtrack(stk = currentSoundtrack) {
  stopSoundtrack();
  ensureCombatTracks(stk.combat);

  const ac = audioCtx();
  const G = {
    c: ac,
    stk: stk,
    masterGain: ac.createGain(),
    crossfadeA: ac.createGain(),
    crossfadeB: ac.createGain(),
    busBed: ac.createGain(),
    busEnv: ac.createGain(),
    busEnvDuck: ac.createGain(),
    busStings: ac.createGain(),
    busCombat: ac.createGain(),
    busCombatDanger: null,
    busCombatFull: null,
    majorSource: null,
    majorGain: null,
    nodes: [],
    t0: ac.currentTime,
    majorPhase: 'silence',
    majorPhaseStart: ac.currentTime,
    combatState: stk.combat.intensity || 0,
    combatHoldEnd: 0,
    stingsTimers: {},
    errors: []
  };

  G.masterGain.gain.setValueAtTime(stk.masterVol || 0.9, ac.currentTime);
  G.masterGain.connect(ac.destination);

  G.crossfadeA.gain.setValueAtTime(1.0, ac.currentTime);
  G.crossfadeA.connect(G.masterGain);

  G.crossfadeB.gain.setValueAtTime(0.0, ac.currentTime);
  G.crossfadeB.connect(G.masterGain);

  // Wire buses under crossfadeA
  G.busBed.connect(G.crossfadeA);
  G.busEnvDuck.connect(G.busEnv);
  G.busEnv.connect(G.crossfadeA);
  G.busStings.connect(G.crossfadeA);
  G.busCombat.connect(G.crossfadeA);

  // 1. Setup Major Bed loop
  if (stk.bed.major && stk.bed.major.clip) {
    try {
      const buf = await decode(stk.bed.major.clip);
      const src = ac.createBufferSource();
      src.buffer = loopable(buf, 2.0);
      src.loop = true;
      const g = ac.createGain();
      g.gain.setValueAtTime(0, ac.currentTime);
      src.connect(g);
      g.connect(G.busBed);
      src.start(0);
      G.majorSource = src;
      G.majorGain = g;
      G.nodes.push(src, g);
    } catch(e) { G.errors.push('Major bed: ' + e.message); }
  }

  // 2. Setup Minor Beds loops
  if (stk.bed.minors && stk.bed.minors.length) {
    for (const m of stk.bed.minors) {
      if (!m.clip) continue;
      try {
        const buf = await decode(m.clip);
        const src = ac.createBufferSource();
        src.buffer = loopable(buf, 2.0);
        src.loop = true;
        const g = ac.createGain();
        g.gain.setValueAtTime(0, ac.currentTime);
        src.connect(g);
        g.connect(G.busBed);
        src.start(0);
        m.__nodeGain = g;
        G