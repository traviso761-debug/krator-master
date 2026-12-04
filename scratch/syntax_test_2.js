
if (location.protocol === 'file:') { const w = $('file-protocol-warning'); if (w) w.style.display = 'block'; }


// ================================================================= BEAT GENERATOR (Polymetric & Polyrhythmic Lunar Engine v5 - Maximum Punch)
(function() {
  const COLOR_PALETTE = ['#e8a33d', '#7fd39b', '#8fb6e8', '#d39ad8', '#ef8a90', '#e3cf6a', '#52c77d', '#4fa8e8'];

  let beatTracks = [];
  let beatIsPlaying = false;
  let beatStartTime = 0;
  let beatBpm = 96;
  let beatBars = 2; // 2 bars = 8 quarter notes
  let beatMasterVol = 3.0; // Loud studio master volume (300%)
  let beatSwing = 0;

  // Shared clean bus topology for live playback and offline bakes.
  let beatMasterGainNode = null;
  let beatPreBusGain = null;

  function createBeatMasterBus(ac, destination) {
    const input = ac.createGain();
    input.gain.setValueAtTime(1.0, ac.currentTime);
    const masterGain = ac.createGain();
    masterGain.gain.setValueAtTime(beatMasterVol, ac.currentTime);
    input.connect(masterGain);
    masterGain.connect(destination);
    return { input, masterGain };
  }

  function getBeatMasterNodes(ac) {
    if (!beatPreBusGain || beatPreBusGain.context !== ac) {
      const bus = createBeatMasterBus(ac, ac.destination);
      beatPreBusGain = bus.input;
      beatMasterGainNode = bus.masterGain;
    } else {
      beatMasterGainNode.gain.setValueAtTime(beatMasterVol, ac.currentTime);
    }
    return { input: beatPreBusGain, masterGain: beatMasterGainNode };
  }

  // Active Environmental Ducking state
  let beatDuckActive = false;
  let savedLiveGain = null;
  let savedStkMasterGain = null;

  function applyAmbienceDucking() {
    const duckCheckbox = $('beat-duck-env');
    if (!duckCheckbox || !duckCheckbox.checked) return;

    const ac = audioCtx();
    const now = ac.currentTime;

    // 1. Duck Soundscape Scene master bus down to 15% (-16 dB)
    if (typeof live !== 'undefined' && live && live.out && live.out.gain) {
      if (savedLiveGain === null) savedLiveGain = live.out.gain.value;
      live.out.gain.setTargetAtTime(0.15, now, 0.05);
    }

    // 2. Duck Soundtrack master bus down to 15% (-16 dB)
    if (typeof stkLive !== 'undefined' && stkLive && stkLive.masterGain && stkLive.masterGain.gain) {
      if (savedStkMasterGain === null) savedStkMasterGain = stkLive.masterGain.gain.value;
      stkLive.masterGain.gain.setTargetAtTime(0.15, now, 0.05);
    }
    beatDuckActive = true;
  }

  function releaseAmbienceDucking() {
    if (!beatDuckActive) return;
    const ac = audioCtx();
    const now = ac.currentTime;

    if (typeof live !== 'undefined' && live && live.out && live.out.gain) {
      const orig = savedLiveGain != null ? savedLiveGain : 1.0;
      live.out.gain.setTargetAtTime(orig, now, 0.35);
      savedLiveGain = null;
    }

    if (typeof stkLive !== 'undefined' && stkLive && stkLive.masterGain && stkLive.masterGain.gain) {
      const orig = savedStkMasterGain != null ? savedStkMasterGain : ((typeof currentSoundtrack !== 'undefined' && currentSoundtrack.masterVol) ? currentSoundtrack.masterVol : 0.9);
      stkLive.masterGain.gain.setTargetAtTime(orig, now, 0.35);
      savedStkMasterGain = null;
    }
    beatDuckActive = false;
  }

  // In-memory pre-decoded buffer cache and non-Sonniss source level diagnostics.
  const beatBufferCache = new Map();
  const beatSourceLevels = new Map();

  function measureBeatBuffer(buffer) {
    let sumSquares = 0, sampleCount = 0, peak = 0;
    for (let channel = 0; channel < buffer.numberOfChannels; channel++) {
      const samples = buffer.getChannelData(channel);
      for (let i = 0; i < samples.length; i++) {
        const value = samples[i], magnitude = Math.abs(value);
        if (magnitude > peak) peak = magnitude;
        sumSquares += value * value; sampleCount++;
      }
    }
    const rms = sampleCount ? Math.sqrt(sumSquares / sampleCount) : 0;
    const toDb = value => value > 0 ? (20 * Math.log10(value)).toFixed(1) : '-∞';
    return { rmsDb: toDb(rms), peakDb: toDb(peak) };
  }

  function cacheBeatBuffer(id, buffer) {
    beatBufferCache.set(id, buffer);
    // Sonniss audio is deliberately excluded from automated level analysis.
    if (!String(id).toLowerCase().startsWith('sonniss-')) beatSourceLevels.set(id, measureBeatBuffer(buffer));
  }

  let schedulerTimer = null;
  let animFrameId = null;
  let scheduledEvents = []; // { time, trackId, stepIndex }

  // Active flash triggers for canvas visualizer
  const visualNodeFlashes = new Map(); // key: `${trackId}_${stepIndex}`, val: timestamp
  let last12OClockFlash = 0;

  function getMacroCycleDur() {
    return (60 / beatBpm) * 4 * beatBars;
  }

  // Pre-load and decode all track buffers into memory ahead of time
  async function preloadBeatBuffers() {
    const clipsToLoad = beatTracks.map(t => t.clip).filter(Boolean);
    const unique = [...new Set(clipsToLoad)];
    await Promise.all(unique.map(async id => {
      if (!beatBufferCache.has(id)) {
        try {
          const buf = await decode(id);
          cacheBeatBuffer(id, buf);
        } catch (e) {
          console.warn('Failed to pre-decode clip ' + id, e);
        }
      }
    }));
    if (typeof renderTrackRack === 'function') renderTrackRack();
  }

  // Bjorklund Euclidean Algorithm
  function generateEuclidean(k, n) {
    if (n <= 0) return [1];
    k = Math.max(1, Math.min(k, n));
    const pattern = [];
    for (let i = 0; i < n; i++) {
      pattern.push(((i * k) % n) < k ? 1 : 0);
    }
    return pattern;
  }

  function createTrack(cfg) {
    cfg = cfg || {};
    const pulses = Math.max(1, Math.min(32, parseInt(cfg.pulses || 4, 10)));
    let steps = cfg.steps;
    if (!Array.isArray(steps) || steps.length !== pulses) {
      steps = new Array(pulses).fill(1);
    }
    return {
      id: cfg.id || 'btrk_' + Math.random().toString(36).slice(2, 9),
      name: cfg.name || 'Orbit Track',
      color: cfg.color || COLOR_PALETTE[beatTracks.length % COLOR_PALETTE.length],
      clip: cfg.clip || 'pixabay-ancient-war-drums-thunder-groove',
      pulses: pulses,
      steps: steps, // 0 = rest, 1 = hit, 2 = accent
      vol: cfg.vol != null ? cfg.vol : 2.0,
      pan: cfg.pan != null ? cfg.pan : 0.0,
      pitch: cfg.pitch != null ? cfg.pitch : 0, // semitones (-12..+12)
      decay: cfg.decay != null ? cfg.decay : 1.5, // envelope decay in seconds
      offset: cfg.offset != null ? cfg.offset : 0.0, // 0..1 phase offset
      mute: !!cfg.mute,
      solo: !!cfg.solo,
      // Scheduler clockwork state
      nextStepIndex: 0,
      nextStepTime: 0,
      pulseInterval: 0
    };
  }

  // Load Presets
  function loadJimjamPreset() {
    beatBpm = 96;
    beatBars = 2;
    beatMasterVol = 3.0;
    beatTracks = [
      createTrack({
        name: 'Orbit 1 (Great Moon - Base Boom)',
        color: '#e8a33d',
        clip: 'sonniss-modern-cinematic-impact-sub-boom',
        pulses: 1,
        steps: [2],
        vol: 2.6,
        decay: 3.5,
        pitch: -2
      }),
      createTrack({
        name: 'Orbit 2 (Twin Moon - Binary War Drum)',
        color: '#7fd39b',
        clip: 'pixabay-ancient-war-drums-thunder-groove',
        pulses: 2,
        steps: [1, 1],
        vol: 2.2,
        decay: 2.0,
        pitch: 0
      }),
      createTrack({
        name: 'Orbit 3 (Quaternary Moon - Punch Kick)',
        color: '#8fb6e8',
        clip: 'pixabay-pressure-kick-beat-stem-125-bpm',
        pulses: 4,
        steps: [2, 1, 2, 1],
        vol: 2.4,
        decay: 1.5,
        pitch: 1
      }),
      createTrack({
        name: 'Orbit 4 (Septenary Moon - 7-Time Wooden Clack)',
        color: '#d39ad8',
        clip: 'freesound-col-legno-violin-percussive-hit-5',
        pulses: 7,
        steps: [2, 0, 1, 0, 1, 1, 0],
        vol: 2.0,
        decay: 0.8,
        pitch: 2
      }),
      createTrack({
        name: 'Orbit 5 (Tridecimal Moon - 13-Time Celestial Telemetry)',
        color: '#ef8a90',
        clip: 'sonniss-alien-interface-telemetry-chirp-46',
        pulses: 13,
        steps: [2, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1],
        vol: 1.9,
        decay: 0.6,
        pitch: 3
      })
    ];
    updateTransportUI();
    renderTrackRack();
    preloadBeatBuffers();
  }

  function loadStandardFourPreset() {
    beatBpm = 120;
    beatBars = 2;
    beatMasterVol = 3.0;
    beatTracks = [
      createTrack({ name: 'Kick Drum (Ratio 4)', color: '#e8a33d', clip: 'pixabay-pressure-kick-beat-stem-125-bpm', pulses: 4, steps: [2, 1, 2, 1], vol: 2.4, decay: 1.4 }),
      createTrack({ name: 'Snare / Clack (Ratio 2)', color: '#7fd39b', clip: 'freesound-col-legno-violin-percussive-hit-5', pulses: 2, steps: [0, 2], vol: 2.1, decay: 0.9 }),
      createTrack({ name: 'Hi-Hat / Shaker (Ratio 8)', color: '#8fb6e8', clip: 'pixabay-groovy-shaker-percussion-loop-125-bpm', pulses: 8, steps: [1, 1, 1, 1, 1, 1, 1, 1], vol: 1.8, decay: 0.5 }),
      createTrack({ name: 'Sub Impact (Ratio 1)', color: '#d39ad8', clip: 'sonniss-modern-cinematic-impact-sub-boom', pulses: 1, steps: [2], vol: 2.5, decay: 3.2 })
    ];
    updateTransportUI();
    renderTrackRack();
    preloadBeatBuffers();
  }

  function loadHemiolaPreset() {
    beatBpm = 104;
    beatBars = 2;
    beatMasterVol = 3.0;
    beatTracks = [
      createTrack({ name: 'African Ground (3 Pulses)', color: '#e8a33d', clip: 'pixabay-adinkra-tribal-war-drums', pulses: 3, steps: [2, 1, 1], vol: 2.3, decay: 1.8 }),
      createTrack({ name: 'Cross-Rhythm (4 Pulses)', color: '#7fd39b', clip: 'pixabay-west-african-djembe-polyrhythm', pulses: 4, steps: [1, 1, 1, 1], vol: 2.2, decay: 1.4 }),
      createTrack({ name: 'Bell Chime (6 Pulses)', color: '#8fb6e8', clip: 'freesound-prepared-piano-percussive-strike', pulses: 6, steps: [1, 0, 1, 1, 0, 1], vol: 1.9, decay: 1.0 })
    ];
    updateTransportUI();
    renderTrackRack();
    preloadBeatBuffers();
  }

  function loadGoldenPreset() {
    beatBpm = 90;
    beatBars = 2;
    beatMasterVol = 3.0;
    beatTracks = [
      createTrack({ name: 'Pentad Pulse (5 Pulses)', color: '#e8a33d', clip: 'pixabay-ancient-war-drums-thunder-groove', pulses: 5, steps: [2, 1, 1, 1, 1], vol: 2.3, decay: 1.6 }),
      createTrack({ name: 'Tetrad Anchor (4 Pulses)', color: '#7fd39b', clip: 'freesound-arabic-darbuka-riq-rhythm', pulses: 4, steps: [1, 1, 1, 1], vol: 2.1, decay: 1.4 }),
      createTrack({ name: 'Shaker Fill (10 Pulses)', color: '#8fb6e8', clip: 'pixabay-groovy-shaker-percussion-loop-125-bpm', pulses: 10, steps: generateEuclidean(7, 10), vol: 1.8, decay: 0.7 })
    ];
    updateTransportUI();
    renderTrackRack();
    preloadBeatBuffers();
  }

  function loadGreekPreset() {
    beatBpm = 112;
    beatBars = 2;
    beatMasterVol = 3.0;
    beatTracks = [
      createTrack({ name: 'Kalamatianos Base (7 Steps: 3+2+2)', color: '#e8a33d', clip: 'freesound-arabic-darbuka-riq-rhythm', pulses: 7, steps: [2, 0, 0, 1, 0, 1, 0], vol: 2.3, decay: 1.5 }),
      createTrack({ name: 'Riq Jingle Accents (7 Steps)', color: '#7fd39b', clip: 'freesound-col-legno-violin-percussive-tap', pulses: 7, steps: [1, 1, 1, 1, 1, 1, 1], vol: 1.9, decay: 0.9 }),
      createTrack({ name: 'Ground Drone Boom (1 Step)', color: '#8fb6e8', clip: 'sonniss-modern-cinematic-impact-sub-boom', pulses: 1, steps: [2], vol: 2.5, decay: 3.0 })
    ];
    updateTransportUI();
    renderTrackRack();
    preloadBeatBuffers();
  }

  function loadPrimePreset() {
    beatBpm = 84;
    beatBars = 2;
    beatMasterVol = 3.0;
    beatTracks = [
      createTrack({ name: 'Prime 11 (Arcology Relay)', color: '#d39ad8', clip: 'sonniss-arp2600-sawtooth-computer-telemetry', pulses: 11, steps: generateEuclidean(5, 11), vol: 2.0, decay: 1.0 }),
      createTrack({ name: 'Prime 7 (Subterranean Pulse)', color: '#e8a33d', clip: 'sonniss-geodrone-subterranean-bedrock', pulses: 7, steps: generateEuclidean(4, 7), vol: 2.4, decay: 2.2 }),
      createTrack({ name: 'Prime 3 (Quantum Clock)', color: '#8fb6e8', clip: 'sonniss-alien-interface-telemetry-texture-3', pulses: 3, steps: [2, 1, 1], vol: 2.0, decay: 1.2 })
    ];
    updateTransportUI();
    renderTrackRack();
    preloadBeatBuffers();
  }

  // Synchronous, Zero-Latency, Studio-Punch Trigger (Rock-Solid Clean Bus)
  function triggerTrackHit(track, velocity, scheduledTime) {
    if (!track.clip) return;
    const ac = audioCtx();
    const buf = beatBufferCache.get(track.clip);
    if (!buf) return;

    try {
      const src = ac.createBufferSource();
      src.buffer = buf;

      // Safe clamp: never schedule in the past
      const startTime = Math.max(scheduledTime, ac.currentTime);

      // Pitch calculation
      if (track.pitch !== 0) {
        src.playbackRate.setValueAtTime(Math.pow(2, track.pitch / 12), startTime);
      }

      // Gain calculation (velocity: 1 = normal x1.2, 2 = accent x1.65)
      const gainNode = ac.createGain();
      const velMult = velocity === 2 ? 1.65 : 1.2;
      const trackGain = Math.max(0.1, (track.vol != null ? track.vol : 2.0) * velMult);

      gainNode.gain.setValueAtTime(trackGain, startTime);

      // Acoustic envelope: if sample duration is longer than explicit decay, ramp cleanly to zero
      const decayTime = track.decay || 1.5;
      let stopAt = null;
      if (decayTime < buf.duration) {
        const fadeEnd = startTime + decayTime;
        gainNode.gain.linearRampToValueAtTime(0.0001, fadeEnd);
        stopAt = fadeEnd + 0.05;
      }

      // Pan calculation
      let panner = null;
      if (ac.createStereoPanner && track.pan !== 0) {
        panner = ac.createStereoPanner();
        panner.pan.setValueAtTime(track.pan, startTime);
      }

      const masterNodes = getBeatMasterNodes(ac);
      if (panner) {
        src.connect(gainNode);
        gainNode.connect(panner);
        panner.connect(masterNodes.input);
      } else {
        src.connect(gainNode);
        gainNode.connect(masterNodes.input);
      }

      src.start(startTime);
      if (stopAt != null) src.stop(stopAt);
    } catch (err) {
      console.warn('Beat trigger error for ' + track.clip, err);
    }
  }

  // Web Audio Scheduling Engine (Rock-Solid Clockwork Lookahead)
  async function startBeatPlayback() {
    const ac = audioCtx();
    if (ac.state === 'suspended') await ac.resume();

    const playBtn = $('beat-btn-play');
    if (playBtn) playBtn.textContent = '⏳ Loading...';

    // 1. Ensure all audio buffers are loaded in memory before scheduling
    await preloadBeatBuffers();

    beatIsPlaying = true;
    const cycleDur = getMacroCycleDur();

    // 2. Start precisely on upcoming clean boundary (12 o'clock unified hit)
    beatStartTime = ac.currentTime + 0.08;
    scheduledEvents = [];

    // Initialize every track's clockwork exactly at beatStartTime
    beatTracks.forEach(track => {
      track.pulseInterval = cycleDur / track.pulses;
      track.nextStepIndex = 0;
      // Step 0 scheduled exactly at beatStartTime + offset
      track.nextStepTime = beatStartTime + (track.offset || 0) * track.pulseInterval;
    });

    if (playBtn) {
      playBtn.textContent = '⏸ Pause';
      playBtn.classList.add('active');
    }

    // Apply ducking to background soundscapes and soundtracks
    applyAmbienceDucking();

    if (schedulerTimer) clearInterval(schedulerTimer);
    schedulerTimer = setInterval(scheduleAhead, 25);

    if (!animFrameId) {
      animFrameId = requestAnimationFrame(renderBeatLoop);
    }
  }

  function stopBeatPlayback() {
    beatIsPlaying = false;
    // Release ducking smoothly
    releaseAmbienceDucking();

    if (schedulerTimer) {
      clearInterval(schedulerTimer);
      schedulerTimer = null;
    }
    const playBtn = $('beat-btn-play');
    if (playBtn) {
      playBtn.textContent = '▶ Play Beat';
      playBtn.classList.remove('active');
    }
    document.querySelectorAll('.beat-step-node.playing').forEach(el => el.classList.remove('playing'));
    document.querySelectorAll('.beat-track-card.active-pulse').forEach(el => el.classList.remove('active-pulse'));
  }

  // Lookahead scheduler that advances nextStepTime per track
  function scheduleAhead() {
    if (!beatIsPlaying) return;
    const ac = audioCtx();
    const cycleDur = getMacroCycleDur();
    const lookaheadSec = 0.20;
    const horizon = ac.currentTime + lookaheadSec;

    // Enforce active ducking while beat is running
    if (beatDuckActive) applyAmbienceDucking();

    const anySolo = beatTracks.some(t => t.solo);

    beatTracks.forEach(track => {
      track.pulseInterval = cycleDur / track.pulses;

      // Schedule all hits that fall within the lookahead horizon
      while (track.nextStepTime < horizon) {
        const sIdx = track.nextStepIndex;
        const hitTime = track.nextStepTime;
        const hitType = track.steps[sIdx];

        if (hitType > 0 && !track.mute && (!anySolo || track.solo)) {
          triggerTrackHit(track, hitType, hitTime);
          scheduledEvents.push({
            time: hitTime,
            trackId: track.id,
            stepIndex: sIdx,
            color: track.color,
            is12OClock: (sIdx === 0)
          });
        }

        // Advance to next step
        track.nextStepIndex = (track.nextStepIndex + 1) % track.pulses;
        let swingOffset = 0;
        if (beatSwing > 0 && track.nextStepIndex % 2 === 1) {
          swingOffset = (track.pulseInterval * (beatSwing / 100)) * 0.33;
        }
        track.nextStepTime += track.pulseInterval + swingOffset;
      }
    });
  }

  // Animation and visualizer
  function renderBeatLoop() {
    if (beatIsPlaying) {
      const ac = audioCtx();
      const now = ac.currentTime;
      const cycleDur = getMacroCycleDur();

      // True cycle phase (strictly non-negative 0..1)
      let elapsed = now - beatStartTime;
      if (elapsed < 0) elapsed = 0;
      const phase = (elapsed % cycleDur) / cycleDur; // 0..1

      // Clean up past events & flash canvas nodes
      for (let i = scheduledEvents.length - 1; i >= 0; i--) {
        const ev = scheduledEvents[i];
        if (now >= ev.time) {
          visualNodeFlashes.set(`${ev.trackId}_${ev.stepIndex}`, Date.now());
          if (ev.is12OClock) {
            last12OClockFlash = Date.now();
          }

          // Flash DOM step
          const stepEl = document.getElementById(`bstep_${ev.trackId}_${ev.stepIndex}`);
          if (stepEl) {
            stepEl.classList.add('playing');
            setTimeout(() => stepEl.classList.remove('playing'), 140);
          }
          const trkCard = document.getElementById(`bcard_${ev.trackId}`);
          if (trkCard) {
            trkCard.classList.add('active-pulse');
            setTimeout(() => trkCard.classList.remove('active-pulse'), 140);
          }
          scheduledEvents.splice(i, 1);
        }
      }

      drawBeatOrbitCanvas(phase);
      animFrameId = requestAnimationFrame(renderBeatLoop);
    } else {
      drawBeatOrbitCanvas(0);
      animFrameId = null;
    }
  }

  function drawBeatOrbitCanvas(currentPhase) {
    const canvas = $('beat-orbit-canvas');
    if (!canvas) return;
    const ctx = canvas.getContext('2d');
    const width = canvas.width;
    const height = canvas.height;
    const cx = width / 2;
    const cy = height / 2;

    ctx.clearRect(0, 0, width, height);

    // Background cosmic space
    const bgGrad = ctx.createRadialGradient(cx, cy, 10, cx, cy, width * 0.6);
    bgGrad.addColorStop(0, '#1a1f1a');
    bgGrad.addColorStop(1, '#0e140f');
    ctx.fillStyle = bgGrad;
    ctx.fillRect(0, 0, width, height);

    // Outer boundary ring
    ctx.beginPath();
    ctx.arc(cx, cy, Math.min(cx, cy) - 15, 0, Math.PI * 2);
    ctx.strokeStyle = 'rgba(255, 255, 255, 0.05)';
    ctx.lineWidth = 1;
    ctx.stroke();

    // Central Star (Jimjam Primary Sun)
    const sunFlash = (Date.now() - last12OClockFlash < 200);
    ctx.beginPath();
    ctx.arc(cx, cy, sunFlash ? 14 : 10, 0, Math.PI * 2);
    ctx.fillStyle = sunFlash ? '#fff' : '#e8a33d';
    ctx.shadowColor = '#e8a33d';
    ctx.shadowBlur = sunFlash ? 24 : 12;
    ctx.fill();
    ctx.shadowBlur = 0;

    // Draw 12 o'clock unified downbeat radial line
    ctx.beginPath();
    ctx.moveTo(cx, cy - 10);
    ctx.lineTo(cx, 15);
    ctx.strokeStyle = sunFlash ? 'rgba(255, 255, 255, 0.9)' : 'rgba(232, 163, 61, 0.35)';
    ctx.lineWidth = sunFlash ? 2.5 : 1.5;
    ctx.setLineDash([4, 4]);
    ctx.stroke();
    ctx.setLineDash([]);

    // 12 o'clock celestial crown marker
    ctx.fillStyle = sunFlash ? '#fff' : 'var(--accent)';
    ctx.font = '700 11px var(--mono)';
    ctx.textAlign = 'center';
    ctx.fillText('12:00 UNIFIED DOWNBEAT', cx, 28);

    const nTracks = beatTracks.length;
    if (nTracks === 0) return;

    const maxR = Math.min(cx, cy) - 35;
    const minR = 38;
    const rStep = nTracks > 1 ? (maxR - minR) / (nTracks - 1) : 0;

    // Draw each orbit ring and its orbiting moon nodes
    beatTracks.forEach((track, tIdx) => {
      const r = (nTracks === 1) ? (maxR + minR) / 2 : (minR + tIdx * rStep);

      // Track orbit pathway
      ctx.beginPath();
      ctx.arc(cx, cy, r, 0, Math.PI * 2);
      ctx.strokeStyle = track.mute ? 'rgba(255,255,255,0.04)' : `${track.color}33`;
      ctx.lineWidth = 1.5;
      ctx.stroke();

      const pulses = track.pulses;
      for (let s = 0; s < pulses; s++) {
        // Step 0 is precisely at -PI/2 (12 o'clock)
        const angle = -Math.PI / 2 + (s / pulses) * Math.PI * 2;
        const nx = cx + r * Math.cos(angle);
        const ny = cy + r * Math.sin(angle);

        const hitType = track.steps[s];
        const flashKey = `${track.id}_${s}`;
        const flashTime = visualNodeFlashes.get(flashKey) || 0;
        const isFlashing = (Date.now() - flashTime < 180);

        ctx.beginPath();
        let nodeRadius = hitType === 2 ? 6.5 : (hitType === 1 ? 4.5 : 2.5);
        if (isFlashing) nodeRadius += 3.5;
        ctx.arc(nx, ny, nodeRadius, 0, Math.PI * 2);

        if (isFlashing) {
          ctx.fillStyle = '#ffffff';
          ctx.shadowColor = track.color;
          ctx.shadowBlur = 16;
          ctx.fill();
          ctx.shadowBlur = 0;
        } else if (hitType > 0) {
          ctx.fillStyle = track.color;
          ctx.fill();
        } else {
          ctx.strokeStyle = 'rgba(255,255,255,0.2)';
          ctx.lineWidth = 1;
          ctx.stroke();
        }

        // Highlight 12 o'clock root step
        if (s === 0) {
          ctx.beginPath();
          ctx.arc(nx, ny, nodeRadius + 3, 0, Math.PI * 2);
          ctx.strokeStyle = 'rgba(232, 163, 61, 0.6)';
          ctx.lineWidth = 1;
          ctx.stroke();
        }
      }
    });

    // Radar scanner line (rotates exactly 360 deg per macro-cycle)
    const scanAngle = -Math.PI / 2 + currentPhase * Math.PI * 2;
    const hx = cx + maxR * Math.cos(scanAngle);
    const hy = cy + maxR * Math.sin(scanAngle);

    ctx.beginPath();
    ctx.moveTo(cx, cy);
    ctx.lineTo(hx, hy);
    ctx.strokeStyle = 'rgba(232, 163, 61, 0.75)';
    ctx.lineWidth = 2;
    ctx.stroke();

    // Radar head marker
    ctx.beginPath();
    ctx.arc(hx, hy, 4.5, 0, Math.PI * 2);
    ctx.fillStyle = '#e8a33d';
    ctx.fill();
  }

  // UI Rendering: Track Sequencer Rack
  function renderTrackRack() {
    const rack = $('beat-track-rack');
    if (!rack) return;
    rack.innerHTML = '';

    const ratios = beatTracks.map(t => t.pulses).join(' : ');
    const sumEl = $('beat-orbit-summary');
    if (sumEl) sumEl.textContent = ratios;

    beatTracks.forEach((track, tIdx) => {
      const card = el('div', 'beat-track-card');
      card.id = `bcard_${track.id}`;

      // 1. Top Bar
      const top = el('div', 'beat-track-top');

      const idBox = el('div', 'beat-track-id');
      const dot = el('span', 'beat-ring-dot');
      dot.style.backgroundColor = track.color;
      dot.style.color = track.color;

      const title = el('span', 'beat-track-name', track.name);
      idBox.appendChild(dot);
      idBox.appendChild(title);

      const ctrlBox = el('div', 'row', '');
      ctrlBox.style.alignItems = 'center';
      ctrlBox.style.gap = '8px';

      // Clip pill & picker button
      const clipMeta = typeof getClipOrCutMeta === 'function' ? getClipOrCutMeta(track.clip) : null;
      const clipTitle = clipMeta ? (clipMeta.title || clipMeta.id) : (track.clip || 'Select Clip');
      const clipPill = el('button', 'beat-track-clip-pill', `🎵 ${esc(clipTitle.slice(0, 32))} ▾`);
      clipPill.type = 'button';
      clipPill.onclick = () => openBeatClipPicker(track);

      // Audition Clip preview button
      const auditBtn = el('button', 'btn mini primary', '▶ Test');
      auditBtn.type = 'button';
      auditBtn.title = 'Audition Hit';
      auditBtn.onclick = async () => {
        const ac = audioCtx();
        if (ac.state === 'suspended') await ac.resume();
        if (!beatBufferCache.has(track.clip)) {
          const buf = await decode(track.clip);
          cacheBeatBuffer(track.clip, buf);
        }
        triggerTrackHit(track, 2, ac.currentTime);
      };

      // Mute / Solo buttons
      const muteBtn = el('button', 'btn mini', 'M');
      muteBtn.type = 'button';
      if (track.mute) muteBtn.setAttribute('aria-pressed', 'true');
      muteBtn.onclick = () => {
        track.mute = !track.mute;
        muteBtn.setAttribute('aria-pressed', track.mute ? 'true' : 'false');
      };

      const soloBtn = el('button', 'btn mini', 'S');
      soloBtn.type = 'button';
      if (track.solo) soloBtn.setAttribute('aria-pressed', 'true');
      soloBtn.onclick = () => {
        track.solo = !track.solo;
        soloBtn.setAttribute('aria-pressed', track.solo ? 'true' : 'false');
        renderTrackRack();
      };

      const delBtn = el('button', 'btn mini', '✕');
      delBtn.type = 'button';
      delBtn.style.color = '#ef6464';
      delBtn.title = 'Remove Track';
      delBtn.onclick = () => {
        beatTracks.splice(tIdx, 1);
        renderTrackRack();
      };

      ctrlBox.appendChild(clipPill);
      ctrlBox.appendChild(auditBtn);
      ctrlBox.appendChild(muteBtn);
      ctrlBox.appendChild(soloBtn);
      ctrlBox.appendChild(delBtn);

      top.appendChild(idBox);
      top.appendChild(ctrlBox);
      card.appendChild(top);

      const levelNote = el('div', 'sub');
      levelNote.style.fontSize = '11px'; levelNote.style.marginTop = '-6px';
      const sourceLevel = beatSourceLevels.get(track.clip);
      if (String(track.clip || '').toLowerCase().startsWith('sonniss-')) {
        levelNote.textContent = 'Source level readout disabled for this Sonniss clip.';
      } else if (sourceLevel) {
        levelNote.textContent = `Source level: RMS ${sourceLevel.rmsDb} dBFS · peak ${sourceLevel.peakDb} dBFS (before track/master gain)`;
      } else { levelNote.textContent = 'Source level: load clip to measure.'; }
      card.appendChild(levelNote);

      // 2. Track Parameters Bar
      const params = el('div', 'beat-track-params');

      // Pulses input
      const pGroup = el('div', 'beat-param-group');
      pGroup.innerHTML = `<span style="font-weight:600; color:var(--fg);">Pulses:</span>`;
      const pInput = document.createElement('input');
      pInput.type = 'number';
      pInput.min = '1';
      pInput.max = '32';
      pInput.value = track.pulses;
      pInput.style.width = '55px';
      pInput.style.font = '600 13px var(--mono)';
      pInput.style.padding = '3px 6px';
      pInput.onchange = () => {
        const val = Math.max(1, Math.min(32, parseInt(pInput.value || 1, 10)));
        track.pulses = val;
        const newSteps = new Array(val).fill(1);
        for (let s = 0; s < Math.min(track.steps.length, val); s++) {
          newSteps[s] = track.steps[s] != null ? track.steps[s] : 1;
        }
        track.steps = newSteps;
        renderTrackRack();
      };
      pGroup.appendChild(pInput);
      params.appendChild(pGroup);

      // Euclidean pattern generator helper
      const euclidGroup = el('div', 'beat-param-group');
      euclidGroup.innerHTML = `<span>Euclidean:</span>`;
      const euclidBtn = el('button', 'btn mini', '⚡ E(k, n)');
      euclidBtn.type = 'button';
      euclidBtn.onclick = () => {
        const currentHits = track.steps.filter(x => x > 0).length;
        const targetHits = (currentHits % track.pulses) + 1;
        track.steps = generateEuclidean(targetHits, track.pulses);
        renderTrackRack();
      };
      euclidGroup.appendChild(euclidBtn);
      params.appendChild(euclidGroup);

      // Vol Slider (0% - 400%)
      const vGroup = el('div', 'beat-param-group');
      const vValSpan = el('span', '', `${Math.round((track.vol || 2.0) * 100)}%`);
      vGroup.innerHTML = `<span>Vol:</span>`;
      const vSlider = document.createElement('input');
      vSlider.type = 'range';
      vSlider.min = '0';
      vSlider.max = '4.0';
      vSlider.step = '0.05';
      vSlider.value = track.vol != null ? track.vol : 2.0;
      vSlider.style.width = '70px';
      vSlider.oninput = () => {
        track.vol = parseFloat(vSlider.value);
        vValSpan.textContent = `${Math.round(track.vol * 100)}%`;
      };
      vGroup.appendChild(vSlider);
      vGroup.appendChild(vValSpan);
      params.appendChild(vGroup);

      // Decay / Ring Slider (0.2s - 5.0s)
      const decayGroup = el('div', 'beat-param-group');
      const decayValSpan = el('span', '', `${(track.decay || 1.5).toFixed(2)}s`);
      decayGroup.innerHTML = `<span>Ring:</span>`;
      const decaySlider = document.createElement('input');
      decaySlider.type = 'range';
      decaySlider.min = '0.2';
      decaySlider.max = '5.0';
      decaySlider.step = '0.1';
      decaySlider.value = track.decay || 1.5;
      decaySlider.style.width = '65px';
      decaySlider.oninput = () => {
        track.decay = parseFloat(decaySlider.value);
        decayValSpan.textContent = `${track.decay.toFixed(2)}s`;
      };
      decayGroup.appendChild(decaySlider);
      decayGroup.appendChild(decayValSpan);
      params.appendChild(decayGroup);

      // Pitch Slider
      const ptGroup = el('div', 'beat-param-group');
      const ptValSpan = el('span', '', track.pitch > 0 ? `+${track.pitch}` : `${track.pitch}`);
      ptGroup.innerHTML = `<span>Pitch:</span>`;
      const ptSlider = document.createElement('input');
      ptSlider.type = 'range';
      ptSlider.min = '-12';
      ptSlider.max = '12';
      ptSlider.step = '1';
      ptSlider.value = track.pitch;
      ptSlider.style.width = '60px';
      ptSlider.oninput = () => {
        track.pitch = parseInt(ptSlider.value, 10);
        ptValSpan.textContent = track.pitch > 0 ? `+${track.pitch}` : `${track.pitch}`;
      };
      ptGroup.appendChild(ptSlider);
      ptGroup.appendChild(ptValSpan);
      params.appendChild(ptGroup);

      // Pan Slider
      const panGroup = el('div', 'beat-param-group');
      panGroup.innerHTML = `<span>Pan:</span>`;
      const panSlider = document.createElement('input');
      panSlider.type = 'range';
      panSlider.min = '-1';
      panSlider.max = '1';
      panSlider.step = '0.1';
      panSlider.value = track.pan;
      panSlider.style.width = '55px';
      panSlider.oninput = () => { track.pan = parseFloat(panSlider.value); };
      panGroup.appendChild(panSlider);
      params.appendChild(panGroup);

      card.appendChild(params);

      // 3. Step Sequencer Grid
      const stepGrid = el('div', 'beat-step-grid');
      for (let sIdx = 0; sIdx < track.pulses; sIdx++) {
        const val = track.steps[sIdx];
        const stepNode = el('div', 'beat-step-node' + (val === 2 ? ' accent' : val === 1 ? ' hit' : ''));
        stepNode.id = `bstep_${track.id}_${sIdx}`;
        stepNode.innerHTML = `<span style="font-size:10px; opacity:0.6;">${sIdx === 0 ? '12:00' : (sIdx + 1)}</span><span style="font-size:13px;">${val === 2 ? '★' : val === 1 ? '●' : '·'}</span>`;
        if (sIdx === 0) {
          stepNode.style.borderColor = 'var(--accent)';
          stepNode.title = 'Step 1 (12:00 Unified Downbeat)';
        }
        stepNode.onclick = () => {
          track.steps[sIdx] = (track.steps[sIdx] + 1) % 3;
          renderTrackRack();
        };
        stepGrid.appendChild(stepNode);
      }
      card.appendChild(stepGrid);

      rack.appendChild(card);
    });

    drawBeatOrbitCanvas(0);
  }

  function updateTransportUI() {
    const bpmInput = $('beat-bpm');
    if (bpmInput) bpmInput.value = beatBpm;
    const barsInput = $('beat-bars');
    if (barsInput) barsInput.value = beatBars;
    const timeDisplay = $('beat-cycle-time');
    if (timeDisplay) timeDisplay.value = getMacroCycleDur().toFixed(2) + 's';
    const volSlider = $('beat-master-vol');
    if (volSlider) volSlider.value = beatMasterVol;
    const volVal = $('beat-master-vol-val');
    if (volVal) volVal.textContent = Math.round(beatMasterVol * 100) + '%';
  }

  // Clip Picker Modal Integration
  let activePickingTrack = null;
  function openBeatClipPicker(track) {
    activePickingTrack = track;
    let modal = $('beat-picker-modal');
    if (!modal) {
      modal = el('div', 'stk-modal');
      modal.id = 'beat-picker-modal';
      modal.innerHTML = `
        <div class="stk-modal-box">
          <div class="stk-modal-head">
            <h3 style="margin:0; font-size:16px;">Select Sound Clip for Orbit Track</h3>
            <button class="btn mini" type="button" id="beat-picker-close">✕</button>
          </div>
          <div style="padding:10px 18px; border-bottom:1px solid var(--line); display:flex; gap:10px;">
            <input type="search" id="beat-picker-q" placeholder="Filter drum, percussion, oud, bell, synth, warp..." style="flex:1; font:400 13px var(--mono); background:var(--bg); border:1px solid var(--line); border-radius:6px; padding:6px 10px; color:var(--fg);">
            <select id="beat-picker-cat" style="font:400 13px var(--mono); background:var(--bg); border:1px solid var(--line); border-radius:6px; padding:6px; color:var(--fg);">
              <option value="">All Categories</option>
              <option value="music.combat">Combat Music</option>
              <option value="music.ambient">Ambient Music</option>
              <option value="sfx.combat">Combat SFX</option>
              <option value="amb.element">Ambience Element</option>
              <option value="amb.bed">Ambience Bed</option>
              <option value="raw">Raw / Stems</option>
            </select>
          </div>
          <div class="stk-modal-body" id="beat-picker-list"></div>
        </div>
      `;
      document.body.appendChild(modal);
      $('beat-picker-close').onclick = () => modal.remove();
      $('beat-picker-q').oninput = renderBeatPickerList;
      $('beat-picker-cat').onchange = renderBeatPickerList;
    }
    renderBeatPickerList();
  }

  function renderBeatPickerList() {
    const list = $('beat-picker-list');
    if (!list) return;
    list.innerHTML = '';

    const q = ($('beat-picker-q').value || '').toLowerCase().trim();
    const cat = $('beat-picker-cat').value;

    const allClips = [];
    const cuts = typeof getAvailableCuts === 'function' ? getAvailableCuts() : [];
    cuts.forEach(c => {
      allClips.push({
        id: c.id,
        title: c.name || c.id,
        category: 'cut',
        tags: ['saved-cut'],
        isCut: true
      });
    });

    if (typeof DATA !== 'undefined' && DATA.clips) {
      DATA.clips.forEach(c => allClips.push(c));
    }

    const filtered = allClips.filter(c => {
      if (cat && c.category !== cat && (cat !== 'raw' || !c.isCut)) return false;
      if (!q) return true;
      const hay = (c.id + ' ' + (c.title || '') + ' ' + (c.tags || []).join(' ') + ' ' + (c.category || '')).toLowerCase();
      return hay.includes(q);
    });

    if (!filtered.length) {
      list.innerHTML = `<div style="text-align:center; padding:20px; color:var(--muted);">No matching audio clips found.</div>`;
      return;
    }

    filtered.slice(0, 60).forEach(c => {
      const item = el('div', 'stk-clip-box');
      item.style.padding = '8px 12px';
      const info = el('div', 'stk-clip-info');
      const badge = el('span', 'stk-badge', c.category || 'sound');
      const name = el('span', 'stk-clip-name', c.title || c.id);
      info.appendChild(badge);
      info.appendChild(name);

      const acts = el('div', 'stk-clip-actions');

      const auditBtn = el('button', 'btn mini', '▶');
      auditBtn.type = 'button';
      auditBtn.title = 'Audition Clip';
      auditBtn.onclick = async () => {
        const ac = audioCtx();
        if (ac.state === 'suspended') await ac.resume();
        if (!beatBufferCache.has(c.id)) {
          const buf = await decode(c.id);
          cacheBeatBuffer(c.id, buf);
        }
        triggerTrackHit({ clip: c.id, pitch: 0, vol: 2.0, decay: 1.5 }, 1, ac.currentTime);
      };

      const selBtn = el('button', 'btn mini primary', 'Select');
      selBtn.type = 'button';
      selBtn.onclick = async () => {
        if (activePickingTrack) {
          activePickingTrack.clip = c.id;
          activePickingTrack.name = c.title || c.id;
          // Preload selected clip immediately
          const buf = await decode(c.id);
          cacheBeatBuffer(c.id, buf);
          renderTrackRack();
        }
        $('beat-picker-modal').remove();
      };

      acts.appendChild(auditBtn);
      acts.appendChild(selBtn);
      item.appendChild(info);
      item.appendChild(acts);
      list.appendChild(item);
    });
  }

  // Bake Seamless Polyrhythmic Loop to Saved Cut
  async function bakeBeatToSavedCut() {
    const bakeBtn = $('beat-btn-bake');
    if (bakeBtn) {
      bakeBtn.disabled = true;
      bakeBtn.textContent = 'Rendering...';
    }

    try {
      const cycleDur = getMacroCycleDur();
      const numCyclesToBake = 2; // Bake 2 seamless macro-cycles
      const totalDur = cycleDur * numCyclesToBake;
      const sr = 44100;
      const oc = new OfflineAudioContext(2, Math.ceil(totalDur * sr), sr);

      // Pre-decode all track buffers
      await preloadBeatBuffers();

      // Use the same clean input → master gain → destination topology as live playback.
      const offlineBus = createBeatMasterBus(oc, oc.destination);
      const ocPreBus = offlineBus.input;

      const anySolo = beatTracks.some(t => t.solo);

      // Schedule all hits on offline audio context
      for (let cycle = 0; cycle < numCyclesToBake; cycle++) {
        const cycleStart = cycle * cycleDur;

        beatTracks.forEach(track => {
          if (track.mute || (anySolo && !track.solo)) return;
          const buf = beatBufferCache.get(track.clip);
          if (!buf) return;

          const pulseInterval = cycleDur / track.pulses;
          for (let i = 0; i < track.pulses; i++) {
            const hitType = track.steps[i];
            if (!hitType) continue;

            let hitTime = cycleStart + i * pulseInterval + (track.offset || 0) * pulseInterval;
            if (beatSwing > 0 && i % 2 === 1) {
              hitTime += (pulseInterval * (beatSwing / 100)) * 0.33;
            }

            if (hitTime >= totalDur) continue;

            const src = oc.createBufferSource();
            src.buffer = buf;
            if (track.pitch !== 0) {
              src.playbackRate.setValueAtTime(Math.pow(2, track.pitch / 12), hitTime);
            }

            const gain = oc.createGain();
            const velMult = hitType === 2 ? 1.65 : 1.2;
            const trackGain = Math.max(0.1, (track.vol != null ? track.vol : 2.0) * velMult);
            gain.gain.setValueAtTime(trackGain, hitTime);

            const decayTime = track.decay || 1.5;
            let stopAt = null;
            if (decayTime < buf.duration) {
              const fadeEnd = hitTime + decayTime;
              gain.gain.linearRampToValueAtTime(0.0001, fadeEnd);
              stopAt = fadeEnd + 0.05;
            }

            let panner = null;
            if (oc.createStereoPanner && track.pan !== 0) {
              panner = oc.createStereoPanner();
              panner.pan.setValueAtTime(track.pan, hitTime);
            }

            if (panner) {
              src.connect(gain);
              gain.connect(panner);
              panner.connect(ocPreBus);
            } else {
              src.connect(gain);
              gain.connect(ocPreBus);
            }

            src.start(hitTime);
            if (stopAt != null) src.stop(stopAt);
          }
        });
      }

      const renderedBuffer = await oc.startRendering();
      const activeTracks = beatTracks.filter(t => !t.mute && (!anySolo || t.solo));
      const containsSonniss = activeTracks.some(t => String(t.clip || '').toLowerCase().startsWith('sonniss-'));
      const outputLevel = containsSonniss ? null : measureBeatBuffer(renderedBuffer);

      // Save into localCuts
      const cutId = 'cut-beat-' + Math.random().toString(36).slice(2, 9);
      const ratioStr = beatTracks.map(t => t.pulses).join(':');
      const cutName = `Jimjam Orbit Beat (${ratioStr} @ ${beatBpm} BPM)`;

      const newCut = {
        id: cutId,
        name: cutName,
        category: 'music.combat',
        tags: ['beat-generator', 'polyrhythm', 'lunar-orbit', 'jimjam'],
        notes: `Generated by Beat Generator with ratios ${ratioStr} at ${beatBpm} BPM (${totalDur.toFixed(2)}s loop).`,
        dur: totalDur,
        loopStart: 0,
        loopEnd: cycleDur, // seamlessly loop 1 macro-cycle
        renderedBuffer: renderedBuffer
      };

      if (typeof localCuts !== 'undefined') {
        localCuts.unshift(newCut);
      }
      if (typeof renderCutsInto === 'function' && $('cut-list')) {
        renderCutsInto($('cut-list'));
      }
      if (typeof syncSavedScenesDropdown === 'function') {
        syncSavedScenesDropdown();
      }

      const levelSummary = outputLevel
        ? `\nBaked output: RMS ${outputLevel.rmsDb} dBFS · peak ${outputLevel.peakDb} dBFS.`
        : '\nOutput level readout skipped because the active arrangement includes Sonniss audio.';
      alert(`Beat baked successfully!\n\nSaved as "${cutName}" in your Saved Cuts.\nIt is now immediately available in the Cut tab and for Major/Minor Bed, Danger, and Full Combat in the Regional Soundtrack tab.${levelSummary}`);
    } catch (err) {
      console.error('Failed to bake beat:', err);
      alert('Failed to bake beat: ' + err.message);
    } finally {
      if (bakeBtn) {
        bakeBtn.disabled = false;
        bakeBtn.textContent = '🎛️ Bake to Saved Cut';
      }
    }
  }

  // Setup Event Listeners
  function initBeatGenerator() {
    $('beat-btn-play').onclick = () => {
      if (beatIsPlaying) stopBeatPlayback();
      else startBeatPlayback();
    };

    $('beat-btn-stop').onclick = stopBeatPlayback;

    $('beat-bpm').onchange = (e) => {
      beatBpm = Math.max(30, Math.min(300, parseInt(e.target.value || 96, 10)));
      updateTransportUI();
    };

    $('beat-bars').onchange = (e) => {
      beatBars = Math.max(1, Math.min(8, parseInt(e.target.value || 2, 10)));
      updateTransportUI();
    };

    $('beat-master-vol').oninput = (e) => {
      beatMasterVol = parseFloat(e.target.value || 3.0);
      if ($('beat-master-vol-val')) $('beat-master-vol-val').textContent = Math.round(beatMasterVol * 100) + '%';
      if (beatMasterGainNode) {
        beatMasterGainNode.gain.setValueAtTime(beatMasterVol, audioCtx().currentTime);
      }
    };

    const duckCheckbox = $('beat-duck-env');
    if (duckCheckbox) {
      duckCheckbox.onchange = () => {
        if (beatIsPlaying) {
          if (duckCheckbox.checked) applyAmbienceDucking();
          else releaseAmbienceDucking();
        }
      };
    }

    $('beat-swing').oninput = (e) => {
      beatSwing = parseInt(e.target.value || 0, 10);
    };

    $('beat-btn-addtrack').onclick = () => {
      const nextPulse = beatTracks.length > 0 ? beatTracks[beatTracks.length - 1].pulses + 1 : 4;
      beatTracks.push(createTrack({
        name: `Orbit ${beatTracks.length + 1} (${nextPulse} Pulses)`,
        pulses: Math.min(32, nextPulse),
        steps: generateEuclidean(Math.min(4, nextPulse), Math.min(32, nextPulse))
      }));
      renderTrackRack();
      preloadBeatBuffers();
    };

    $('beat-btn-bake').onclick = bakeBeatToSavedCut;

    // Presets
    const presetPills = document.querySelectorAll('.beat-preset-pill');
    function selectPill(id) {
      presetPills.forEach(p => p.classList.remove('active'));
      const p = $(id);
      if (p) p.classList.add('active');
    }

    $('bp-jimjam').onclick = () => { selectPill('bp-jimjam'); loadJimjamPreset(); };
    $('bp-four').onclick = () => { selectPill('bp-four'); loadStandardFourPreset(); };
    $('bp-hemiola').onclick = () => { selectPill('bp-hemiola'); loadHemiolaPreset(); };
    $('bp-golden').onclick = () => { selectPill('bp-golden'); loadGoldenPreset(); };
    $('bp-greek').onclick = () => { selectPill('bp-greek'); loadGreekPreset(); };
    $('bp-prime').onclick = () => { selectPill('bp-prime'); loadPrimePreset(); };
    $('bp-clear').onclick = () => {
      selectPill('bp-clear');
      beatTracks = [];
      renderTrackRack();
    };

    // Canvas click interaction to toggle nodes
    const canvas = $('beat-orbit-canvas');
    if (canvas) {
      canvas.onclick = (e) => {
        const rect = canvas.getBoundingClientRect();
        const scaleX = canvas.width / rect.width;
        const scaleY = canvas.height / rect.height;
        const x = (e.clientX - rect.left) * scaleX;
        const y = (e.clientY - rect.top) * scaleY;

        const cx = canvas.width / 2;
        const cy = canvas.height / 2;
        const dx = x - cx;
        const dy = y - cy;
        const dist = Math.sqrt(dx * dx + dy * dy);

        const nTracks = beatTracks.length;
        if (nTracks === 0) return;

        const maxR = Math.min(cx, cy) - 35;
        const minR = 38;
        const rStep = nTracks > 1 ? (maxR - minR) / (nTracks - 1) : 0;

        let bestTrack = -1;
        let bestDist = 18;

        for (let t = 0; t < nTracks; t++) {
          const r = (nTracks === 1) ? (maxR + minR) / 2 : (minR + t * rStep);
          const dR = Math.abs(dist - r);
          if (dR < bestDist) {
            bestDist = dR;
            bestTrack = t;
          }
        }

        if (bestTrack >= 0) {
          const track = beatTracks[bestTrack];
          let clickAngle = Math.atan2(dy, dx);
          let normAngle = clickAngle - (-Math.PI / 2);
          while (normAngle < 0) normAngle += Math.PI * 2;
          while (normAngle >= Math.PI * 2) normAngle -= Math.PI * 2;

          const frac = normAngle / (Math.PI * 2);
          const stepIdx = Math.round(frac * track.pulses) % track.pulses;

          track.steps[stepIdx] = (track.steps[stepIdx] + 1) % 3;
          renderTrackRack();
        }
      };
    }

    // Default load Jimjam
    loadJimjamPreset();
  }

  // Hook into document lifecycle
  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', initBeatGenerator);
  } else {
    setTimeout(initBeatGenerator, 100);
  }

  window.initBeatGenerator = initBeatGenerator;
  window.drawBeatOrbitCanvas = drawBeatOrbitCanvas;
})();





/* ================================================================= PROTECTED DISK STORAGE BRIDGE */
async function savePresetToProtectedFolder(type, name, data) {
  const cleanFilename = (slug(name) || 'preset') + '.json';
  let serverSaved = false;
  try {
    const res = await fetch('/api/save-preset', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ type, filename: cleanFilename, name, data })
    });
    if (res.ok) {
      const json = await res.json();
      if (json.ok) serverSaved = true;
    }
  } catch (err) {
    console.warn('Local API server not reached for disk save:', err);
  }

  // Always trigger browser download backup as secondary guarantee
  try {
    const blob = new Blob([JSON.stringify(data, null, 2)], { type: 'application/json' });
    const a = document.createElement('a');
    a.href = URL.createObjectURL(blob);
    a.download = cleanFilename;
    a.click();
    setTimeout(() => URL.revokeObjectURL(a.href), 15000);
  } catch (e) {}

  if (serverSaved) {
    return `Saved "${name}" directly to krator-audio/saved_presets/${type}/${cleanFilename} and downloaded backup file.`;
  } else {
    return `Downloaded "${cleanFilename}" to your computer. (Save to krator-audio/saved_presets/${type}/ to protect permanently).`;
  }
}

async function fetchDiskPresetsList(type) {
  try {
    const res = await fetch('/api/list-presets');
    if (!res.ok) return [];
    const json = await res.json();
    if (!json.ok || !Array.isArray(json.presets)) return [];
    return json.presets.filter(p => !type || p.type === type);
  } catch (e) {
    return [];
  }
}

async function loadDiskPreset(relativePath) {
  const res = await fetch('/api/load-preset?file=' + encodeURIComponent(relativePath));
  if (!res.ok) throw new Error('Could not load preset file: ' + relativePath);
  const json = await res.json();
  if (!json.ok) throw new Error(json.error || 'Failed to parse preset file');
  return json.data;
}

// Wire Soundtrack Save/Load Buttons
function wireProtectedDiskBridge() {
  const btnSave = $('stk-save-btn');
  if (btnSave) {
    btnSave.onclick = async () => {
      const defName = currentSoundtrack.name || 'Custom Soundtrack';
      const name = prompt('Name this regional/culture soundtrack:', defName);
      if (!name) return;
      currentSoundtrack.name = name;
      const id = 'custom-' + slug(name);
      currentSoundtrack.id = id;
      savedSoundtracks[id] = JSON.parse(JSON.stringify(currentSoundtrack));
      try { localStorage.setItem(LS_SOUNDTRACKS, JSON.stringify(savedSoundtracks)); } catch(e){}

      btnSave.disabled = true;
      btnSave.textContent = '💾 Saving...';
      const msg = await savePresetToProtectedFolder('soundtracks', name, currentSoundtrack);
      btnSave.disabled = false;
      btnSave.textContent = '💾 Save to Protected Folder';

      syncSoundtrackPresetOptions();
      if ($('stk-preset-sel')) $('stk-preset-sel').value = id;
      stkFeedback(msg);
    };
  }

  const btnLoadDisk = $('stk-load-disk-btn');
  if (btnLoadDisk) {
    btnLoadDisk.onclick = async () => {
      btnLoadDisk.textContent = '📂 Scanning...';
      const list = await fetchDiskPresetsList('soundtracks');
      btnLoadDisk.textContent = '📂 Load from Disk';
      if (!list.length) {
        alert('No saved presets found in krator-audio/saved_presets/soundtracks/. Save a preset first!');
        return;
      }
      const choices = list.map((p, idx) => `${idx + 1}: ${p.filename} (${(p.size/1024).toFixed(1)} KB)`).join('\n');
      const pick = prompt('Select a preset to load from protected folder:\n\n' + choices + '\n\nEnter number (1-' + list.length + '):', '1');
      if (!pick) return;
      const selected = list[parseInt(pick, 10) - 1];
      if (!selected) { alert('Invalid selection'); return; }
      try {
        const data = await loadDiskPreset(selected.relativePath);
        if (data) {
          currentSoundtrack = JSON.parse(JSON.stringify(data));
          renderSoundtrackEditor();
          if (stkLive) playSoundtrack();
          stkFeedback('Successfully loaded protected preset: ' + selected.filename);
        }
      } catch (err) {
        alert('Error loading preset: ' + err.message);
      }
    };
  }

  const btnImport = $('stk-import-json-btn');
  const fileInput = $('stk-import-file-input');
  if (btnImport && fileInput) {
    btnImport.onclick = () => fileInput.click();
    fileInput.onchange = (e) => {
      const file = e.target.files && e.target.files[0];
      if (!file) return;
      const reader = new FileReader();
      reader.onload = async (evt) => {
        try {
          const parsed = JSON.parse(evt.target.result);
          currentSoundtrack = JSON.parse(JSON.stringify(parsed));
          renderSoundtrackEditor();
          if (stkLive) playSoundtrack();
          // Also persist to disk folder immediately
          await savePresetToProtectedFolder('soundtracks', file.name.replace(/\.json$/i, ''), currentSoundtrack);
          stkFeedback('Imported and protected soundtrack preset: ' + file.name);
        } catch (err) {
          alert('Invalid JSON file: ' + err.message);
        }
      };
      reader.readAsText(file);
      fileInput.value = '';
    };
  }

  // Wire Saved Work Cuts Backup / Restore
  const btnBackupCuts = $('btn-backup-all-cuts');
  if (btnBackupCuts) {
    btnBackupCuts.onclick = async () => {
      const cutsToSave = [...(localCuts || [])];
      if (!cutsToSave.length) {
        alert('No cuts currently saved to back up.');
        return;
      }
      const backupName = 'cuts_backup_' + new Date().toISOString().replace(/[:.]/g, '-').slice(0, 19);
      const payload = {
        timestamp: Date.now(),
        date: new Date().toISOString(),
        cutsCount: cutsToSave.length,
        cuts: cutsToSave
      };
      btnBackupCuts.disabled = true;
      btnBackupCuts.textContent = '💾 Saving...';
      const msg = await savePresetToProtectedFolder('cuts', backupName, payload);
      btnBackupCuts.disabled = false;
      btnBackupCuts.textContent = '💾 Backup Cuts to Disk';
      smsg(msg);
      if (typeof edMsg === 'function') edMsg(msg);
    };
  }

  const btnRestoreCuts = $('btn-restore-all-cuts');
  if (btnRestoreCuts) {
    btnRestoreCuts.onclick = async () => {
      btnRestoreCuts.textContent = '📂 Scanning...';
      const list = await fetchDiskPresetsList('cuts');
      btnRestoreCuts.textContent = '📂 Restore from Disk';
      if (!list.length) {
        alert('No cuts backups found in krator-audio/saved_presets/cuts/. Click "Backup Cuts to Disk" first!');
        return;
      }
      const choices = list.map((p, idx) => `${idx + 1}: ${p.filename} (${(p.size/1024).toFixed(1)} KB)`).join('\n');
      const pick = prompt('Select a cuts backup to restore:\n\n' + choices + '\n\nEnter number (1-' + list.length + '):', '1');
      if (!pick) return;
      const selected = list[parseInt(pick, 10) - 1];
      if (!selected) { alert('Invalid selection'); return; }
      try {
        const data = await loadDiskPreset(selected.relativePath);
        const incomingCuts = Array.isArray(data) ? data : (data && Array.isArray(data.cuts) ? data.cuts : []);
        if (!incomingCuts.length) { alert('No cuts found in file.'); return; }
        let added = 0;
        incomingCuts.forEach(inc => {
          if (!localCuts.some(c => c.id === inc.id || c.name === inc.name)) {
            localCuts.unshift(inc);
            added++;
          }
        });
        persistLocal();
        renderCuts();
        smsg(`Restored ${added} cuts from ${selected.filename} (Total: ${localCuts.length} cuts).`);
      } catch (err) {
        alert('Error restoring cuts: ' + err.message);
      }
    };
  }

  const btnImportCuts = $('btn-import-cuts-file');
  const inputImportCuts = $('input-import-cuts-file');
  if (btnImportCuts && inputImportCuts) {
    btnImportCuts.onclick = () => inputImportCuts.click();
    inputImportCuts.onchange = (e) => {
      const file = e.target.files && e.target.files[0];
      if (!file) return;
      const reader = new FileReader();
      reader.onload = async (evt) => {
        try {
          const parsed = JSON.parse(evt.target.result);
          const incomingCuts = Array.isArray(parsed) ? parsed : (parsed && Array.isArray(parsed.cuts) ? parsed.cuts : []);
          if (!incomingCuts.length) { alert('No valid cuts found in JSON file.'); return; }
          let added = 0;
          incomingCuts.forEach(inc => {
            if (!localCuts.some(c => c.id === inc.id || c.name === inc.name)) {
              localCuts.unshift(inc);
              added++;
            }
          });
          persistLocal();
          renderCuts();
          // Also save backup to disk
          await savePresetToProtectedFolder('cuts', file.name.replace(/\.json$/i, ''), { cuts: localCuts });
          smsg(`Imported ${added} cuts from ${file.name}.`);
        } catch (err) {
          alert('Invalid JSON file: ' + err.message);
        }
      };
      reader.readAsText(file);
      inputImportCuts.value = '';
    };
  }
}

// Call on startup
if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', wireProtectedDiskBridge);
} else {
  wireProtectedDiskBridge();
}

