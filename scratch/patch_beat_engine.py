import sys

with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

# 1. Replace getBeatMasterNodes and distortion curve
old_bus = """  // Master bus nodes for warm analog saturation and punch compressor
  let beatPreBusGain = null;
  let beatBusShaper = null;
  let beatBusComp = null;
  let beatMasterGainNode = null;

  function makeDistortionCurve(amount = 1.3) {
    const k = amount;
    const n_samples = 44100;
    const curve = new Float32Array(n_samples);
    for (let i = 0; i < n_samples; ++i) {
      const x = (i * 2) / n_samples - 1;
      // Warm analog saturation curve
      curve[i] = Math.tanh(k * x) / Math.tanh(k);
    }
    return curve;
  }

  function getBeatMasterNodes(ac) {
    if (!beatPreBusGain || beatPreBusGain.context !== ac) {
      // 1. Input pre-bus summing all tracks
      beatPreBusGain = ac.createGain();
      beatPreBusGain.gain.setValueAtTime(1.0, ac.currentTime);

      // 2. Soft-saturation waveshaper for rich analog body
      beatBusShaper = ac.createWaveShaper();
      beatBusShaper.curve = makeDistortionCurve(1.3);
      beatBusShaper.oversample = '2x';

      // 3. Studio bus glue compressor (5ms attack allows transient punch, 3:1 ratio glues body)
      beatBusComp = ac.createDynamicsCompressor();
      beatBusComp.threshold.setValueAtTime(-8.0, ac.currentTime);
      beatBusComp.knee.setValueAtTime(6.0, ac.currentTime);
      beatBusComp.ratio.setValueAtTime(3.0, ac.currentTime);
      beatBusComp.attack.setValueAtTime(0.005, ac.currentTime);
      beatBusComp.release.setValueAtTime(0.08, ac.currentTime);

      // 4. Master Output Gain Stage (boosts the glued, saturated sound)
      beatMasterGainNode = ac.createGain();
      beatMasterGainNode.gain.setValueAtTime(beatMasterVol, ac.currentTime);

      // Signal flow: Tracks -> PreBus -> Shaper -> Compressor -> MasterGain -> Destination
      beatPreBusGain.connect(beatBusShaper);
      beatBusShaper.connect(beatBusComp);
      beatBusComp.connect(beatMasterGainNode);
      beatMasterGainNode.connect(ac.destination);
    } else {
      beatMasterGainNode.gain.setValueAtTime(beatMasterVol, ac.currentTime);
    }
    return { input: beatPreBusGain, masterGain: beatMasterGainNode, comp: beatBusComp };
  }"""

new_bus = """  // Master bus node: clean, high-headroom direct gain stage (bypassing compress/waveshape to prevent Chromium WebAudio lockup)
  let beatMasterGainNode = null;

  function getBeatMasterNodes(ac) {
    if (!beatMasterGainNode || beatMasterGainNode.context !== ac) {
      beatMasterGainNode = ac.createGain();
      beatMasterGainNode.gain.setValueAtTime(beatMasterVol, ac.currentTime);
      beatMasterGainNode.connect(ac.destination);
    } else {
      beatMasterGainNode.gain.setValueAtTime(beatMasterVol, ac.currentTime);
    }
    return { input: beatMasterGainNode, masterGain: beatMasterGainNode };
  }"""

if old_bus not in text:
    print('ERROR: old_bus not found in template.html')
    sys.exit(1)

text = text.replace(old_bus, new_bus)

# 2. Replace triggerTrackHit
old_trigger = """  // Synchronous, Zero-Latency, Studio-Punch Trigger (Rock-Solid Envelope)
  function triggerTrackHit(track, velocity, scheduledTime) {
    if (!track.clip) return;
    const ac = audioCtx();
    const buf = beatBufferCache.get(track.clip);
    if (!buf) return;

    try {
      const src = ac.createBufferSource();
      src.buffer = buf;

      // Pitch calculation
      if (track.pitch !== 0) {
        src.playbackRate.setValueAtTime(Math.pow(2, track.pitch / 12), scheduledTime);
      }

      // Gain calculation (velocity: 1 = normal x1.2, 2 = accent x1.65)
      const gainNode = ac.createGain();
      const velMult = velocity === 2 ? 1.65 : 1.2;
      const trackGain = Math.max(0.1, (track.vol != null ? track.vol : 2.0) * velMult);

      gainNode.gain.setValueAtTime(trackGain, scheduledTime);

      // Acoustic envelope: if sample is longer than decay, cleanly ramp to zero; otherwise play natural body
      const decayTime = track.decay || 1.5;
      if (decayTime < buf.duration) {
        const holdTime = Math.min(0.2, decayTime * 0.4);
        const fadeEnd = scheduledTime + decayTime;
        gainNode.gain.setValueAtTime(trackGain, scheduledTime + holdTime);
        gainNode.gain.linearRampToValueAtTime(0.0001, fadeEnd);
        src.stop(fadeEnd + 0.05);
      }

      // Pan calculation
      let panner = null;
      if (ac.createStereoPanner && track.pan !== 0) {
        panner = ac.createStereoPanner();
        panner.pan.setValueAtTime(track.pan, scheduledTime);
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

      src.start(scheduledTime);
    } catch (err) {
      console.warn('Beat trigger error for ' + track.clip, err);
    }
  }"""

new_trigger = """  // Synchronous, Zero-Latency, Studio-Punch Trigger (Rock-Solid Clean Bus)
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
      if (decayTime < buf.duration) {
        const fadeEnd = startTime + decayTime;
        gainNode.gain.linearRampToValueAtTime(0.0001, fadeEnd);
        src.stop(fadeEnd + 0.05);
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
    } catch (err) {
      console.warn('Beat trigger error for ' + track.clip, err);
    }
  }"""

if old_trigger not in text:
    print('ERROR: old_trigger not found in template.html')
    sys.exit(1)

text = text.replace(old_trigger, new_trigger)

with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'w', encoding='utf-8') as f:
    f.write(text)

print('Successfully patched Beat Generator bus and trigger in template.html!')
