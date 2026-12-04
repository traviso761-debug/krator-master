import sys

sys.stdout.reconfigure(encoding='utf-8')

template_path = r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html'

with open(template_path, 'r', encoding='utf-8') as f:
    text = f.read()

# 1. Update Tier 5 header to include Test Transition Sequence button
old_tier5_head = """    <div class="stk-tier" id="tier-transitions">
      <div class="stk-tier-head">
        <div class="stk-tier-title">
          <span class="stk-badge" style="background:#2a1b4e; color:#c084fc; border:1px solid #7e22ce;">Tier 5: Transitions</span>
          <h3>Seamless Transition Deck (Risers, Braam Hits, Wind-Downs &amp; Spectral LPF)</h3>
        </div>
        <div style="font-size:12px; color:var(--muted);">Cinematic bridges between exploration, threat escalation, and region swaps</div>
      </div>"""

new_tier5_head = """    <div class="stk-tier" id="tier-transitions">
      <div class="stk-tier-head">
        <div class="stk-tier-title">
          <span class="stk-badge" style="background:#2a1b4e; color:#c084fc; border:1px solid #7e22ce;">Tier 5: Transitions</span>
          <h3>Seamless Transition Deck (Risers, Braam Hits, Wind-Downs &amp; Spectral LPF)</h3>
        </div>
        <div style="display:flex; align-items:center; gap:10px; flex-wrap:wrap;">
          <span style="font-size:12px; color:var(--muted);">Cinematic bridges between exploration, threat escalation, and region swaps</span>
          <button type="button" class="btn mini primary" id="stk-test-transition-seq-btn" style="font-weight:600; padding:4px 10px;" title="Test full riser swell into downbeat braam impact">⚡ Test Transition Sequence (Riser ➔ Braam)</button>
        </div>
      </div>"""

if old_tier5_head in text:
    text = text.replace(old_tier5_head, new_tier5_head)
    print("Updated Tier 5 header markup (LF)")
else:
    crlf_tier5 = old_tier5_head.replace('\n', '\r\n')
    if crlf_tier5 in text:
        text = text.replace(crlf_tier5, new_tier5_head.replace('\n', '\r\n'))
        print("Updated Tier 5 header markup (CRLF)")
    else:
        print("WARNING: Could not find old_tier5_head")

# 2. Add Clear buttons next to Change Clip in Slots 1, 2, 3
old_slot1_btn = """            <button type="button" class="btn mini" id="stk-pick-riser-btn">Change Clip</button>"""
new_slot1_btn = """            <div style="display:inline-flex; align-items:center; gap:4px;">
              <button type="button" class="btn mini" id="stk-pick-riser-btn">Change Clip</button>
              <button type="button" class="btn mini" id="stk-clear-riser-btn" title="Clear riser clip" style="padding:2px 7px;">&times;</button>
            </div>"""

if old_slot1_btn in text:
    text = text.replace(old_slot1_btn, new_slot1_btn)
    print("Updated Slot 1 buttons (LF)")
else:
    crlf_s1 = old_slot1_btn.replace('\n', '\r\n')
    if crlf_s1 in text:
        text = text.replace(crlf_s1, new_slot1_btn.replace('\n', '\r\n'))
        print("Updated Slot 1 buttons (CRLF)")
    else:
        print("WARNING: Could not find old_slot1_btn")

old_slot2_btn = """          <div style="display:flex; justify-content:flex-end; margin-top:4px;">
            <button type="button" class="btn mini" id="stk-pick-hit-btn">Change Clip</button>
          </div>"""
new_slot2_btn = """          <div style="display:flex; justify-content:flex-end; align-items:center; gap:4px; margin-top:4px;">
            <button type="button" class="btn mini" id="stk-pick-hit-btn">Change Clip</button>
            <button type="button" class="btn mini" id="stk-clear-hit-btn" title="Clear braam clip" style="padding:2px 7px;">&times;</button>
          </div>"""

if old_slot2_btn in text:
    text = text.replace(old_slot2_btn, new_slot2_btn)
    print("Updated Slot 2 buttons (LF)")
else:
    crlf_s2 = old_slot2_btn.replace('\n', '\r\n')
    if crlf_s2 in text:
        text = text.replace(crlf_s2, new_slot2_btn.replace('\n', '\r\n'))
        print("Updated Slot 2 buttons (CRLF)")
    else:
        print("WARNING: Could not find old_slot2_btn")

old_slot3_btn = """          <div style="display:flex; justify-content:flex-end; margin-top:4px;">
            <button type="button" class="btn mini" id="stk-pick-tail-btn">Change Clip</button>
          </div>"""
new_slot3_btn = """          <div style="display:flex; justify-content:flex-end; align-items:center; gap:4px; margin-top:4px;">
            <button type="button" class="btn mini" id="stk-pick-tail-btn">Change Clip</button>
            <button type="button" class="btn mini" id="stk-clear-tail-btn" title="Clear wind-down clip" style="padding:2px 7px;">&times;</button>
          </div>"""

if old_slot3_btn in text:
    text = text.replace(old_slot3_btn, new_slot3_btn)
    print("Updated Slot 3 buttons (LF)")
else:
    crlf_s3 = old_slot3_btn.replace('\n', '\r\n')
    if crlf_s3 in text:
        text = text.replace(crlf_s3, new_slot3_btn.replace('\n', '\r\n'))
        print("Updated Slot 3 buttons (CRLF)")
    else:
        print("WARNING: Could not find old_slot3_btn")

# 3. Enhance auditionTransitionClip and add testTransitionSequence
old_audition_fn = """async function auditionTransitionClip(clipId, vol = 0.90) {
  if (!clipId) { stkFeedback('No clip assigned for this slot.'); return; }
  try {
    const ac = audioCtx();
    const buf = await decode(clipId);
    const src = ac.createBufferSource();
    src.buffer = buf;
    const g = ac.createGain();
    g.gain.setValueAtTime(vol, ac.currentTime);
    src.connect(g);
    g.connect(ac.destination);
    src.start(0);
    stkFeedback('Auditioning: ' + clipId);
  } catch(e) {
    stkFeedback('Could not audition clip: ' + e.message);
  }
}"""

new_audition_fn = """let activeTransAudition = null;
let activeTransAuditionBtn = null;
let activeTransAuditionText = '';

function stopTransitionAudition() {
  if (activeTransAudition) {
    try { activeTransAudition.stop(); } catch(e){}
    activeTransAudition = null;
  }
  if (activeTransAuditionBtn) {
    activeTransAuditionBtn.textContent = activeTransAuditionText;
    activeTransAuditionBtn = null;
  }
}

async function auditionTransitionClip(clipId, vol = 0.90, btnEl = null, origText = '') {
  if (activeTransAudition) {
    const isSameBtn = (btnEl && btnEl === activeTransAuditionBtn);
    stopTransitionAudition();
    if (isSameBtn) {
      stkFeedback('Stopped audition.');
      return;
    }
  }

  if (!clipId) {
    stkFeedback('No clip assigned for this slot. Click "Change Clip" to select one.');
    return;
  }

  try {
    const ac = audioCtx();
    const buf = await decode(clipId);
    if (!buf) {
      stkFeedback('Could not load audio for: ' + clipId);
      return;
    }
    const src = ac.createBufferSource();
    src.buffer = buf;
    const g = ac.createGain();
    const targetVol = vol != null ? +vol : 0.90;
    g.gain.setValueAtTime(targetVol, ac.currentTime);
    src.connect(g);
    if (stkLive && stkLive.busTransitions) {
      g.connect(stkLive.busTransitions);
    } else {
      g.connect(ac.destination);
    }

    if (btnEl) {
      activeTransAuditionBtn = btnEl;
      activeTransAuditionText = origText || btnEl.textContent;
      btnEl.textContent = '⏹ Stop';
    }

    src.onended = () => {
      if (activeTransAudition === src) {
        stopTransitionAudition();
      }
    };

    activeTransAudition = src;
    src.start(0);
    const meta = getClipOrCutMeta(clipId);
    stkFeedback('Auditioning ' + (meta ? meta.title : clipId) + ' (' + fmt(buf.duration) + ')');
  } catch(e) {
    stopTransitionAudition();
    stkFeedback('Could not audition clip: ' + e.message);
  }
}

async function testTransitionSequence() {
  stopTransitionAudition();
  ensureSoundtrackDefaults(currentSoundtrack);
  const tr = currentSoundtrack.transitions || {};
  if (!tr.riserClip && !tr.hitClip) {
    stkFeedback('Assign at least a Riser or Impact Braam to test the transition sequence.');
    return;
  }

  try {
    const ac = audioCtx();
    const now = ac.currentTime;
    const riserLead = tr.riserLeadTime != null ? +tr.riserLeadTime : 2.0;
    const masterVol = tr.vol != null ? +tr.vol : 0.90;

    let riserDur = 0;
    if (tr.riserClip) {
      const rBuf = await decode(tr.riserClip);
      if (rBuf) {
        riserDur = rBuf.duration;
        const rSrc = ac.createBufferSource();
        rSrc.buffer = rBuf;
        const rGain = ac.createGain();
        rGain.gain.setValueAtTime(masterVol, now);
        rSrc.connect(rGain);
        if (stkLive && stkLive.busTransitions) rGain.connect(stkLive.busTransitions);
        else rGain.connect(ac.destination);
        rSrc.start(now);
      }
    }

    const hitTime = now + Math.min(riserLead, riserDur || riserLead);
    if (tr.hitClip) {
      const hBuf = await decode(tr.hitClip);
      if (hBuf) {
        const hSrc = ac.createBufferSource();
        hSrc.buffer = hBuf;
        const hGain = ac.createGain();
        hGain.gain.setValueAtTime(masterVol, hitTime);
        hSrc.connect(hGain);
        if (stkLive && stkLive.busTransitions) hGain.connect(stkLive.busTransitions);
        else hGain.connect(ac.destination);
        hSrc.start(hitTime);
      }
    }

    stkFeedback(`⚡ Fired transition sequence: Riser -> Downbeat Braam Impact (hit in +${riserLead.toFixed(2)}s)`);
  } catch(err) {
    stkFeedback('Transition sequence test failed: ' + err.message);
  }
}"""

if old_audition_fn in text:
    text = text.replace(old_audition_fn, new_audition_fn)
    print("Updated auditionTransitionClip definition (LF)")
else:
    crlf_aud = old_audition_fn.replace('\n', '\r\n')
    if crlf_aud in text:
        text = text.replace(crlf_aud, new_audition_fn.replace('\n', '\r\n'))
        print("Updated auditionTransitionClip definition (CRLF)")
    else:
        print("WARNING: Could not find old_audition_fn")

# 4. Wire all Transition Deck buttons & sliders
wiring_anchor = """// Region Transition crossfade button
if ($('stk-do-xfade-btn')) $('stk-do-xfade-btn').onclick = () => {"""

transition_wiring = """// ---------- TIER 5 TRANSITIONS CONTROLS WIRING ----------
// Audition Riser
if ($('stk-audition-riser-btn')) {
  $('stk-audition-riser-btn').onclick = () => {
    ensureSoundtrackDefaults(currentSoundtrack);
    const tr = currentSoundtrack.transitions || {};
    auditionTransitionClip(tr.riserClip, tr.vol, $('stk-audition-riser-btn'), '▶ Audition Riser');
  };
}

// Change Riser
if ($('stk-pick-riser-btn')) {
  $('stk-pick-riser-btn').onclick = () => {
    openClipPicker(cid => {
      ensureSoundtrackDefaults(currentSoundtrack);
      currentSoundtrack.transitions.riserClip = cid;
      renderSoundtrackEditor();
      persistActiveSoundtrack();
      const meta = getClipOrCutMeta(cid);
      stkFeedback('Assigned "' + (meta ? meta.title : cid) + '" as Anticipation Riser.');
    }, 'all');
  };
}

// Clear Riser
if ($('stk-clear-riser-btn')) {
  $('stk-clear-riser-btn').onclick = () => {
    ensureSoundtrackDefaults(currentSoundtrack);
    currentSoundtrack.transitions.riserClip = null;
    renderSoundtrackEditor();
    persistActiveSoundtrack();
    stkFeedback('Cleared Anticipation Riser.');
  };
}

// Riser Lead Time Slider
if ($('stk-riser-lead')) {
  $('stk-riser-lead').oninput = e => {
    ensureSoundtrackDefaults(currentSoundtrack);
    currentSoundtrack.transitions.riserLeadTime = +e.target.value;
    if ($('stk-riser-lead-val')) $('stk-riser-lead-val').textContent = (+e.target.value).toFixed(2) + 's';
    persistActiveSoundtrack();
  };
}

// Audition Impact Braam
if ($('stk-audition-hit-btn')) {
  $('stk-audition-hit-btn').onclick = () => {
    ensureSoundtrackDefaults(currentSoundtrack);
    const tr = currentSoundtrack.transitions || {};
    auditionTransitionClip(tr.hitClip, tr.vol, $('stk-audition-hit-btn'), '▶ Audition Braam');
  };
}

// Change Impact Braam
if ($('stk-pick-hit-btn')) {
  $('stk-pick-hit-btn').onclick = () => {
    openClipPicker(cid => {
      ensureSoundtrackDefaults(currentSoundtrack);
      currentSoundtrack.transitions.hitClip = cid;
      renderSoundtrackEditor();
      persistActiveSoundtrack();
      const meta = getClipOrCutMeta(cid);
      stkFeedback('Assigned "' + (meta ? meta.title : cid) + '" as Downbeat Impact Braam.');
    }, 'all');
  };
}

// Clear Impact Braam
if ($('stk-clear-hit-btn')) {
  $('stk-clear-hit-btn').onclick = () => {
    ensureSoundtrackDefaults(currentSoundtrack);
    currentSoundtrack.transitions.hitClip = null;
    renderSoundtrackEditor();
    persistActiveSoundtrack();
    stkFeedback('Cleared Impact Braam.');
  };
}

// Audition Wind-Down
if ($('stk-audition-tail-btn')) {
  $('stk-audition-tail-btn').onclick = () => {
    ensureSoundtrackDefaults(currentSoundtrack);
    const tr = currentSoundtrack.transitions || {};
    auditionTransitionClip(tr.tailClip, tr.vol, $('stk-audition-tail-btn'), '▶ Audition Wind-Down');
  };
}

// Change Wind-Down
if ($('stk-pick-tail-btn')) {
  $('stk-pick-tail-btn').onclick = () => {
    openClipPicker(cid => {
      ensureSoundtrackDefaults(currentSoundtrack);
      currentSoundtrack.transitions.tailClip = cid;
      renderSoundtrackEditor();
      persistActiveSoundtrack();
      const meta = getClipOrCutMeta(cid);
      stkFeedback('Assigned "' + (meta ? meta.title : cid) + '" as Wind-Down Descend.');
    }, 'all');
  };
}

// Clear Wind-Down
if ($('stk-clear-tail-btn')) {
  $('stk-clear-tail-btn').onclick = () => {
    ensureSoundtrackDefaults(currentSoundtrack);
    currentSoundtrack.transitions.tailClip = null;
    renderSoundtrackEditor();
    persistActiveSoundtrack();
    stkFeedback('Cleared Wind-Down Descend.');
  };
}

// Test Transition Sequence Button
if ($('stk-test-transition-seq-btn')) {
  $('stk-test-transition-seq-btn').onclick = testTransitionSequence;
}

// Transitions Master Volume Slider
if ($('stk-trans-vol')) {
  $('stk-trans-vol').oninput = e => {
    ensureSoundtrackDefaults(currentSoundtrack);
    currentSoundtrack.transitions.vol = +e.target.value;
    if ($('stk-trans-vol-val')) $('stk-trans-vol-val').textContent = Math.round(+e.target.value * 100) + '%';
    if (stkLive && stkLive.busTransitions) {
      stkLive.busTransitions.gain.setTargetAtTime(+e.target.value, stkLive.c.currentTime, 0.05);
    }
    persistActiveSoundtrack();
  };
}

// Auto Toggles
if ($('stk-trans-auto-combat')) {
  $('stk-trans-auto-combat').onchange = e => {
    ensureSoundtrackDefaults(currentSoundtrack);
    currentSoundtrack.transitions.autoOnCombat = e.target.checked;
    persistActiveSoundtrack();
  };
}

if ($('stk-trans-auto-xfade')) {
  $('stk-trans-auto-xfade').onchange = e => {
    ensureSoundtrackDefaults(currentSoundtrack);
    currentSoundtrack.transitions.autoOnXfade = e.target.checked;
    persistActiveSoundtrack();
  };
}

if ($('stk-trans-spectral-lpf')) {
  $('stk-trans-spectral-lpf').onchange = e => {
    ensureSoundtrackDefaults(currentSoundtrack);
    currentSoundtrack.transitions.filterSweep = e.target.checked;
    persistActiveSoundtrack();
  };
}

"""

if wiring_anchor in text:
    text = text.replace(wiring_anchor, transition_wiring + wiring_anchor)
    print("Added transition controls wiring (LF)")
else:
    crlf_anchor = wiring_anchor.replace('\n', '\r\n')
    if crlf_anchor in text:
        text = text.replace(crlf_anchor, transition_wiring.replace('\n', '\r\n') + crlf_anchor)
        print("Added transition controls wiring (CRLF)")
    else:
        print("WARNING: Could not find wiring_anchor")

with open(template_path, 'w', encoding='utf-8') as f:
    f.write(text)

print("Saved template.html successfully!")
