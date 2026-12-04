import sys
sys.stdout.reconfigure(encoding='utf-8')

FILE_PATH = r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html'
with open(FILE_PATH, 'r', encoding='utf-8') as f:
    content = f.read()

# 1. Update HTML in #tab-cut for ed-layer-panel
old_layer_html = """      <!-- Parallel Layer 2 View -->
      <div id="ed-layer-panel" style="display: none; align-items: center; flex-wrap: wrap; gap: 8px; width: 100%;">
        <label class="field grow" style="margin: 0; min-width: 220px;">Layer 2 Clip
          <select id="ed-stack-clip" style="width: 100%"><option value="">None (Single layer)</option></select>
        </label>
        <label class="field" style="width: 85px; margin: 0;">L2 Vol
          <input type="range" id="ed-stack-vol" min="0" max="1.5" step="0.05" value="0.8" title="Layer 2 Volume">
        </label>
        <label class="field" style="width: 85px; margin: 0;">L2 Offset (s)
          <input type="number" id="ed-stack-offset" min="-10" max="30" step="0.05" value="0" title="Layer 2 Offset in seconds">
        </label>
        <button class="btn mini" id="ed-stack-snap" type="button" title="Snap Layer 2 to start at end of base clip">Snap to End</button>
        <button class="btn mini" id="ed-stack-rev" type="button" aria-pressed="false" title="Reverse Layer 2">Rev L2</button>
        <button class="btn mini" id="ed-stack-clear" type="button" title="Clear Stack Layer">Clear</button>
      </div>"""

new_layer_html = """      <!-- Multi-Clip Parallel Layers View -->
      <div id="ed-layer-panel" style="display: none; flex-direction: column; gap: 10px; width: 100%;">
        <div style="display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 8px; background: rgba(0,0,0,0.25); border: 1px solid var(--line); border-radius: 6px; padding: 8px 12px;">
          <div style="display: flex; align-items: flex-end; gap: 8px; flex-wrap: wrap; flex: 1;">
            <label class="field grow" style="margin: 0; min-width: 220px;">Select Clip to Stack
              <select id="ed-stack-clip-picker" style="width: 100%"><option value="">Choose a clip to layer...</option></select>
            </label>
            <button class="btn mini primary" id="ed-layer-add-btn" type="button" style="height: 28px;">+ Add Layer (at 0s)</button>
            <button class="btn mini" id="ed-layer-add-cursor-btn" type="button" style="height: 28px;" title="Stack clip starting at the current cursor position">+ Add at Cursor</button>
          </div>
          <div style="display: flex; align-items: center; gap: 6px;">
            <button class="btn mini" id="ed-layer-clear-all" type="button" style="color: var(--muted);">Clear All Layers</button>
          </div>
        </div>
        <div id="ed-layers-container" style="display: grid; gap: 6px; width: 100%;">
          <div id="ed-layers-empty-msg" style="font-size: 12px; color: var(--muted); font-style: italic; padding: 6px 0;">No parallel layers stacked yet. Choose a clip above or click "+ Stack -> Layer" on any clip in the Library.</div>
        </div>
      </div>"""

if old_layer_html not in content:
    print("ERROR: old_layer_html not found!")
    sys.exit(1)

content = content.replace(old_layer_html, new_layer_html, 1)
print("HTML for ed-layer-panel updated successfully.")

# 2. Update + Stack menus in Library (clipRow)
old_lib_stack = """    const items = [
      ['🔗 Append End-to-End (Make longer clip)', async () => { await appendClipToCutChain(c.id); }],
      ['Layer 2 (Parallel mix)', async () => {
        ed.stackClip = c.id;
        if ($('ed-stack-clip')) $('ed-stack-clip').value = c.id;
        try { ed.stackBuf = await decode(c.id); } catch(err) {}
        showTab('cut');
        if ($('ed-mode-layer')) $('ed-mode-layer').click();
        drawWave();
        edMsg('Stacked "' + c.title + '" on Cut (Layer 2).');
      }],
      ['Snap to End of Base Clip', async () => {
        ed.stackClip = c.id;
        if ($('ed-stack-clip')) $('ed-stack-clip').value = c.id;
        try { ed.stackBuf = await decode(c.id); } catch(err) {}
        showTab('cut');
        if ($('ed-mode-layer')) $('ed-mode-layer').click();
        if ($('ed-stack-snap')) $('ed-stack-snap').click();
      }]
    ];"""

new_lib_stack = """    const curOffset = ed.sel ? Math.max(0, ed.cursor - ed.sel[0]) : (ed.cursor || 0);
    const snapOffset = ed.sel ? (ed.sel[1] - ed.sel[0]) : (ed.buf ? ed.buf.duration : 0);
    const items = [
      ['🔗 Append End-to-End (Sequence)', async () => { await appendClipToCutChain(c.id); }],
      ['Layer (Parallel mix at 0.00s)', async () => {
        await addLayerToCut(c.id, 0);
        showTab('cut');
        if ($('ed-mode-layer')) $('ed-mode-layer').click();
      }],
      ['Layer at Cursor (' + curOffset.toFixed(2) + 's)', async () => {
        await addLayerToCut(c.id, curOffset);
        showTab('cut');
        if ($('ed-mode-layer')) $('ed-mode-layer').click();
      }],
      ['Snap to End of Cut (' + snapOffset.toFixed(2) + 's)', async () => {
        await addLayerToCut(c.id, snapOffset);
        showTab('cut');
        if ($('ed-mode-layer')) $('ed-mode-layer').click();
      }]
    ];"""

if old_lib_stack not in content:
    print("ERROR: old_lib_stack not found!")
    sys.exit(1)

content = content.replace(old_lib_stack, new_lib_stack, 1)
print("Library + Stack menu updated successfully.")

# 3. Update + Stack menu in Saved Work (renderCutsInto)
old_saved_stack = """      const items = [
        ['🔗 Append End-to-End (Make longer clip)', async () => {
          await appendClipToCutChain(c.id, cutChain.length === 0);
        }],
        ['Layer 2 (Parallel mix)', async () => {
          ed.stackClip = c.id;
          if ($('ed-stack-clip')) $('ed-stack-clip').value = c.id;
          try { ed.stackBuf = await decode(c.id); } catch(err) {}
          showTab('cut');
          if ($('ed-mode-layer')) $('ed-mode-layer').click();
          drawWave();
          edMsg('Stacked "' + c.name + '" on Cut (Layer 2).');
        }],
        ['Snap to End of Base Clip', async () => {
          ed.stackClip = c.id;
          if ($('ed-stack-clip')) $('ed-stack-clip').value = c.id;
          try { ed.stackBuf = await decode(c.id); } catch(err) {}
          showTab('cut');
          if ($('ed-mode-layer')) $('ed-mode-layer').click();
          if ($('ed-stack-snap')) $('ed-stack-snap').click();
        }]
      ];"""

new_saved_stack = """      const curOffset = ed.sel ? Math.max(0, ed.cursor - ed.sel[0]) : (ed.cursor || 0);
      const snapOffset = ed.sel ? (ed.sel[1] - ed.sel[0]) : (ed.buf ? ed.buf.duration : 0);
      const items = [
        ['🔗 Append End-to-End (Sequence)', async () => {
          await appendClipToCutChain(c.id, cutChain.length === 0);
        }],
        ['Layer (Parallel mix at 0.00s)', async () => {
          await addLayerToCut(c.id, 0);
          showTab('cut');
          if ($('ed-mode-layer')) $('ed-mode-layer').click();
        }],
        ['Layer at Cursor (' + curOffset.toFixed(2) + 's)', async () => {
          await addLayerToCut(c.id, curOffset);
          showTab('cut');
          if ($('ed-mode-layer')) $('ed-mode-layer').click();
        }],
        ['Snap to End of Cut (' + snapOffset.toFixed(2) + 's)', async () => {
          await addLayerToCut(c.id, snapOffset);
          showTab('cut');
          if ($('ed-mode-layer')) $('ed-mode-layer').click();
        }]
      ];"""

if old_saved_stack not in content:
    print("ERROR: old_saved_stack not found!")
    sys.exit(1)

content = content.replace(old_saved_stack, new_saved_stack, 1)
print("Saved work + Stack menu updated successfully.")

# 4. Define edLayers and full Layer management methods right before fillClipSelect()
old_ed_def = """/* ---------- Cut: the waveform editor ---------- */
const ed = { clip: '', buf: null, view: [0, 1], sel: null, cursor: 0, editing: null, play: null, speed: 1, pitch: 0, drag: null, stackClip: '', stackBuf: null, stackVol: 0.8, stackOffset: 0, stackRev: false };
function edMsg(t) { $('ed-msg').textContent = t || ''; }
function fillClipSelect() {"""

new_ed_def = """/* ---------- Cut: the waveform editor ---------- */
const ed = { clip: '', buf: null, view: [0, 1], sel: null, cursor: 0, editing: null, play: null, speed: 1, pitch: 0, drag: null, stackClip: '', stackBuf: null, stackVol: 0.8, stackOffset: 0, stackRev: false };
let edLayers = []; // Multi-clip parallel layer stack: Array of { id, clipId, name, buf, offset, vol, rev }
const LAYER_COLORS = ['#f59e0b', '#06b6d4', '#a855f7', '#10b981', '#ec4899', '#3b82f6', '#f97316', '#14b8a6'];

function edMsg(t) { $('ed-msg').textContent = t || ''; }

async function addLayerToCut(clipId, offsetSec = 0, vol = 0.8, rev = false) {
  if (!clipId) return;
  const clipMeta = CLIPS[clipId] || getClipOrCutMeta(clipId) || { title: clipId };
  edMsg('Loading stacked layer "' + clipMeta.title + '"...');
  try {
    const buf = await decode(clipId);
    const lyr = {
      id: 'lyr-' + uid(),
      clipId: clipId,
      name: clipMeta.title,
      buf: buf,
      offset: Math.round(Number(offsetSec || 0) * 100) / 100,
      vol: vol != null ? vol : 0.8,
      rev: !!rev
    };
    edLayers.push(lyr);
    renderLayersList();
    drawWave();
    if (ed.play) edPlay(ed.play.loop);
    edMsg('Stacked layer added: "' + clipMeta.title + '" at +' + lyr.offset.toFixed(2) + 's.');
  } catch(e) {
    edMsg('Could not load stacked layer: ' + (e.message || 'error'));
  }
}

async function loadLayersForCut(layersData) {
  edLayers = [];
  if (!layersData || !layersData.length) {
    renderLayersList();
    return;
  }
  for (const item of layersData) {
    try {
      const buf = await decode(item.id || item.clipId);
      const clipMeta = CLIPS[item.id || item.clipId] || getClipOrCutMeta(item.id || item.clipId) || { title: item.name || item.id };
      edLayers.push({
        id: 'lyr-' + uid(),
        clipId: item.id || item.clipId,
        name: item.name || clipMeta.title,
        buf: buf,
        offset: Math.round(Number(item.offset || 0) * 100) / 100,
        vol: item.vol != null ? item.vol : 0.8,
        rev: !!item.rev
      });
    } catch(e) {}
  }
  renderLayersList();
  drawWave();
}

function renderLayersList() {
  const container = $('ed-layers-container');
  if (!container) return;
  container.textContent = '';
  
  const sumEl = $('ed-chain-summary');
  if (sumEl) {
    if (cutChain && cutChain.length > 1) {
      sumEl.textContent = 'Sequence: ' + cutChain.length + ' clips (' + (ed.buf ? fmt(ed.buf.duration) : '--') + ')';
    } else if (edLayers.length > 0) {
      sumEl.textContent = 'Parallel: Base + ' + edLayers.length + ' stacked layers';
    } else {
      sumEl.textContent = 'Single clip';
    }
  }

  if (!edLayers.length) {
    container.innerHTML = '<div style="font-size: 12px; color: var(--muted); font-style: italic; padding: 6px 0;">No parallel layers stacked yet. Choose a clip above or click "+ Stack -> Layer" on any clip in the Library.</div>';
    return;
  }

  edLayers.forEach((lyr, idx) => {
    const col = LAYER_COLORS[idx % LAYER_COLORS.length];
    const card = el('div', 'layer-card');
    card.style.cssText = 'display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 8px 12px; background: rgba(0,0,0,0.22); border: 1px solid var(--line); border-left: 3px solid ' + col + '; border-radius: 4px; padding: 6px 10px;';

    const info = el('div');
    info.style.cssText = 'display: flex; align-items: center; gap: 8px; min-width: 200px; flex: 1;';
    info.innerHTML = '<span style="background:' + col + '; color:#000; font:700 10px var(--mono); padding:1px 5px; border-radius:3px;">L' + (idx+1) + '</span>' +
      '<strong style="font-size: 12px; color: var(--fg); overflow: hidden; text-overflow: ellipsis; white-space: nowrap; max-width: 260px;" title="' + esc(lyr.name) + '">' + esc(lyr.name) + '</strong>' +
      '<span style="font: 11px var(--mono); color: var(--muted);">' + fmt(lyr.buf ? lyr.buf.duration : 0) + '</span>';
    
    const ctls = el('div');
    ctls.style.cssText = 'display: flex; align-items: center; gap: 8px; flex-wrap: wrap;';

    // Start offset input
    const offLbl = el('label');
    offLbl.style.cssText = 'font-size: 11px; color: var(--muted); display: inline-flex; align-items: center; gap: 4px;';
    offLbl.textContent = 'Start at: ';
    const offInp = el('input');
    offInp.type = 'number';
    offInp.step = '0.05';
    offInp.value = (lyr.offset || 0).toFixed(2);
    offInp.style.cssText = 'width: 65px; padding: 2px 4px; font: 11px var(--mono); background: var(--bg); color: var(--fg); border: 1px solid var(--line); border-radius: 3px;';
    offInp.oninput = () => {
      lyr.offset = Math.round((parseFloat(offInp.value) || 0) * 100) / 100;
      drawWave();
      if (ed.play) edPlay(ed.play.loop);
    };
    offLbl.appendChild(offInp);
    offLbl.appendChild(document.createTextNode('s'));

    // Quick cursor button
    const curBtn = el('button', 'btn mini', '📍 Cursor');
    curBtn.type = 'button';
    curBtn.title = 'Set this layer to start at current cursor position in cut';
    curBtn.onclick = () => {
      const rel = ed.sel ? Math.max(0, ed.cursor - ed.sel[0]) : (ed.cursor || 0);
      lyr.offset = Math.round(rel * 100) / 100;
      offInp.value = lyr.offset.toFixed(2);
      drawWave();
      if (ed.play) edPlay(ed.play.loop);
      edMsg('Set L' + (idx+1) + ' start time to cursor (' + lyr.offset.toFixed(2) + 's).');
    };

    // Quick snap to end button
    const snapBtn = el('button', 'btn mini', 'Snap End');
    snapBtn.type = 'button';
    snapBtn.title = 'Snap this layer to start at end of base cut';
    snapBtn.onclick = () => {
      const endT = ed.sel ? (ed.sel[1] - ed.sel[0]) : (ed.buf ? ed.buf.duration : 0);
      lyr.offset = Math.round(endT * 100) / 100;
      offInp.value = lyr.offset.toFixed(2);
      drawWave();
      if (ed.play) edPlay(ed.play.loop);
      edMsg('Snapped L' + (idx+1) + ' to end of base cut (' + lyr.offset.toFixed(2) + 's).');
    };

    // Volume control
    const volLbl = el('label');
    volLbl.style.cssText = 'font-size: 11px; color: var(--muted); display: inline-flex; align-items: center; gap: 4px;';
    volLbl.textContent = 'Vol: ';
    const volInp = el('input');
    volInp.type = 'range';
    volInp.min = '0';
    volInp.max = '1.5';
    volInp.step = '0.05';
    volInp.value = lyr.vol != null ? lyr.vol : 0.8;
    volInp.style.width = '65px';
    const volVal = el('span', '', Math.round((lyr.vol != null ? lyr.vol : 0.8) * 100) + '%');
    volVal.style.cssText = 'font: 10px var(--mono); min-width: 28px;';
    volInp.oninput = () => {
      lyr.vol = parseFloat(volInp.value);
      volVal.textContent = Math.round(lyr.vol * 100) + '%';
      drawWave();
      if (ed.play) edPlay(ed.play.loop);
    };
    volLbl.append(volInp, volVal);

    // Reverse toggle
    const revBtn = el('button', 'btn mini' + (lyr.rev ? ' primary' : ''), lyr.rev ? 'Rev [ON]' : 'Rev');
    revBtn.type = 'button';
    revBtn.title = 'Reverse playback of this layer';
    revBtn.onclick = () => {
      lyr.rev = !lyr.rev;
      revBtn.className = 'btn mini' + (lyr.rev ? ' primary' : '');
      revBtn.textContent = lyr.rev ? 'Rev [ON]' : 'Rev';
      drawWave();
      if (ed.play) edPlay(ed.play.loop);
    };

    // Delete button
    const delBtn = el('button', 'btn mini', '✕');
    delBtn.type = 'button';
    delBtn.style.cssText = 'color: #f87171; border-color: rgba(248,113,113,0.3); font-weight: bold;';
    delBtn.title = 'Remove this layer';
    delBtn.onclick = () => {
      edLayers.splice(idx, 1);
      renderLayersList();
      drawWave();
      if (ed.play) edPlay(ed.play.loop);
    };

    ctls.append(offLbl, curBtn, snapBtn, volLbl, revBtn, delBtn);
    card.append(info, ctls);
    container.appendChild(card);
  });
}

function fillClipSelect() {"""

if old_ed_def not in content:
    print("ERROR: old_ed_def not found!")
    sys.exit(1)

content = content.replace(old_ed_def, new_ed_def, 1)
print("edLayers definition & management methods added successfully.")

# 5. Update fillClipSelect to populate ed-stack-clip-picker and hook up buttons
old_fill_clips = """    const og = el('optgroup'); og.label = cat.name;
    const og2 = stk ? el('optgroup') : null; if (og2) og2.label = cat.name;
    for (const c of list) {
      const o = el('option', '', esc(c.title) + ' (' + fmt(c.duration) + ')'); o.value = c.id; og.appendChild(o);
      if (og2) { const o2 = el('option', '', esc(c.title) + ' (' + fmt(c.duration) + ')'); o2.value = c.id; og2.appendChild(o2); }
    }
    s.appendChild(og);
    if (stk && og2) stk.appendChild(og2);
  }
  s.onchange = () => { if (s.value) openInEditor(s.value); };"""

new_fill_clips = """    const og = el('optgroup'); og.label = cat.name;
    const og2 = stk ? el('optgroup') : null; if (og2) og2.label = cat.name;
    const pkr = $('ed-stack-clip-picker');
    const ogPkr = pkr ? el('optgroup') : null; if (ogPkr) ogPkr.label = cat.name;
    for (const c of list) {
      const o = el('option', '', esc(c.title) + ' (' + fmt(c.duration) + ')'); o.value = c.id; og.appendChild(o);
      if (og2) { const o2 = el('option', '', esc(c.title) + ' (' + fmt(c.duration) + ')'); o2.value = c.id; og2.appendChild(o2); }
      if (ogPkr) { const oP = el('option', '', esc(c.title) + ' (' + fmt(c.duration) + ')'); oP.value = c.id; ogPkr.appendChild(oP); }
    }
    s.appendChild(og);
    if (stk && og2) stk.appendChild(og2);
    if (pkr && ogPkr) pkr.appendChild(ogPkr);
  }
  s.onchange = () => { if (s.value) openInEditor(s.value); };

  if ($('ed-layer-add-btn')) {
    $('ed-layer-add-btn').onclick = async () => {
      const pkr = $('ed-stack-clip-picker');
      if (pkr && pkr.value) {
        await addLayerToCut(pkr.value, 0);
      } else {
        edMsg('Please choose a clip to stack first.');
      }
    };
  }
  if ($('ed-layer-add-cursor-btn')) {
    $('ed-layer-add-cursor-btn').onclick = async () => {
      const pkr = $('ed-stack-clip-picker');
      if (pkr && pkr.value) {
        const curOffset = ed.sel ? Math.max(0, ed.cursor - ed.sel[0]) : (ed.cursor || 0);
        await addLayerToCut(pkr.value, curOffset);
      } else {
        edMsg('Please choose a clip to stack first.');
      }
    };
  }
  if ($('ed-layer-clear-all')) {
    $('ed-layer-clear-all').onclick = () => {
      edLayers = [];
      renderLayersList();
      drawWave();
      if (ed.play) edPlay(ed.play.loop);
      edMsg('Cleared all stacked layers.');
    };
  }"""

if old_fill_clips not in content:
    print("ERROR: old_fill_clips not found!")
    sys.exit(1)

content = content.replace(old_fill_clips, new_fill_clips, 1)
print("fillClipSelect updated for ed-stack-clip-picker.")

# 6. Update drawWave() to overlay visual layer blocks and badges
old_draw_stack = """  if (ed.stackBuf && ed.stackClip) {
    g.fillStyle = '#f59e0b'; g.font = 'bold 11px ' + css('--mono');
    const stkTtl = CLIPS[ed.stackClip] ? CLIPS[ed.stackClip].title : ed.stackClip;
    g.fillText('[STACK: ' + stkTtl + ' (' + (ed.stackOffset >= 0 ? '+' : '') + Number(ed.stackOffset).toFixed(2) + 's, ' + Math.round((ed.stackVol || 0.8)*100) + '%)' + (ed.stackRev ? ' REV' : '') + ']', 12, badgeY);
  }"""

new_draw_stack = """  if (edLayers && edLayers.length) {
    edLayers.forEach((lyr, idx) => {
      if (!lyr.buf) return;
      const col = LAYER_COLORS[idx % LAYER_COLORS.length];
      const s0 = ed.sel ? ed.sel[0] : 0;
      const tStart = s0 + (lyr.offset || 0);
      const tEnd = tStart + lyr.buf.duration;
      
      const x0 = tx(tStart), x1 = tx(tEnd);
      if (x1 > 0 && x0 < w) {
        g.fillStyle = col + '20';
        g.fillRect(Math.max(0, x0), 0, Math.min(w, x1) - Math.max(0, x0), h - 18);
        g.strokeStyle = col;
        g.lineWidth = 1.5;
        g.beginPath();
        g.moveTo(x0, 0);
        g.lineTo(x0, h - 18);
        g.stroke();
        g.lineWidth = 1.0;
      }
      
      g.fillStyle = col;
      g.font = 'bold 10px ' + css('--mono');
      const offStr = (lyr.offset >= 0 ? '+' : '') + Number(lyr.offset || 0).toFixed(2) + 's';
      const volStr = Math.round((lyr.vol != null ? lyr.vol : 0.8) * 100) + '%';
      const lyrLabel = '[L' + (idx + 1) + ': ' + lyr.name + ' @ ' + offStr + ' (' + volStr + ')' + (lyr.rev ? ' REV' : '') + ']';
      g.fillText(lyrLabel, 12, badgeY);
      badgeY += 14;
    });
  } else if (ed.stackBuf && ed.stackClip) {
    g.fillStyle = '#f59e0b'; g.font = 'bold 11px ' + css('--mono');
    const stkTtl = CLIPS[ed.stackClip] ? CLIPS[ed.stackClip].title : ed.stackClip;
    g.fillText('[STACK: ' + stkTtl + ' (' + (ed.stackOffset >= 0 ? '+' : '') + Number(ed.stackOffset).toFixed(2) + 's, ' + Math.round((ed.stackVol || 0.8)*100) + '%)' + (ed.stackRev ? ' REV' : '') + ']', 12, badgeY);
  }"""

if old_draw_stack not in content:
    print("ERROR: old_draw_stack not found!")
    sys.exit(1)

content = content.replace(old_draw_stack, new_draw_stack, 1)
print("drawWave() multi-layer overlay updated successfully.")

# 7. Update edPiece() to mix in all edLayers
old_ed_piece = """  let b = slice(ed.buf, from, to);
  if (ed.stackBuf) {
    b = mixBuffers(b, ed.stackBuf, parseFloat($('ed-stack-offset') ? $('ed-stack-offset').value : 0) || 0, parseFloat($('ed-stack-vol') ? $('ed-stack-vol').value : 0.8) || 0.8, !!ed.stackRev);
  }"""

new_ed_piece = """  let b = slice(ed.buf, from, to);
  if (edLayers && edLayers.length) {
    for (const lyr of edLayers) {
      if (lyr.buf) {
        b = mixBuffers(b, lyr.buf, lyr.offset || 0, lyr.vol != null ? lyr.vol : 0.8, !!lyr.rev);
      }
    }
  } else if (ed.stackBuf) {
    b = mixBuffers(b, ed.stackBuf, parseFloat($('ed-stack-offset') ? $('ed-stack-offset').value : 0) || 0, parseFloat($('ed-stack-vol') ? $('ed-stack-vol').value : 0.8) || 0.8, !!ed.stackRev);
  }"""

if old_ed_piece not in content:
    print("ERROR: old_ed_piece not found!")
    sys.exit(1)

content = content.replace(old_ed_piece, new_ed_piece, 1)
print("edPiece() multi-layer mixing updated successfully.")

# 8. Update cutFromEditor() to save layers array
old_cut_from_ed = """  const isChain = cutChain && cutChain.length > 1;
  const clipMeta = getClipOrCutMeta(ed.clip);
  const defName = isChain
    ? ('Chain (' + cutChain.length + ' clips) ' + fmt(ed.sel[0]) + '-' + fmt(ed.sel[1]))
    : ((clipMeta ? clipMeta.title : (CLIPS[ed.clip] ? CLIPS[ed.clip].title : 'Cut')) + ' ' + fmt(ed.sel[0]) + '-' + fmt(ed.sel[1]));"""

new_cut_from_ed = """  const isChain = cutChain && cutChain.length > 1;
  const hasLayers = edLayers && edLayers.length > 0;
  const clipMeta = getClipOrCutMeta(ed.clip);
  let defName = (clipMeta ? clipMeta.title : (CLIPS[ed.clip] ? CLIPS[ed.clip].title : 'Cut')) + ' ' + fmt(ed.sel[0]) + '-' + fmt(ed.sel[1]);
  if (isChain) {
    defName = 'Chain (' + cutChain.length + ' clips) ' + fmt(ed.sel[0]) + '-' + fmt(ed.sel[1]);
  } else if (hasLayers) {
    defName = (clipMeta ? clipMeta.title : 'Cut') + ' + ' + edLayers.length + ' layers ' + fmt(ed.sel[0]) + '-' + fmt(ed.sel[1]);
  }"""

if old_cut_from_ed not in content:
    print("ERROR: old_cut_from_ed not found!")
    sys.exit(1)

content = content.replace(old_cut_from_ed, new_cut_from_ed, 1)

old_cut_from_ed_ret = """    chain: isChain ? cutChain.map(c => ({ id: c.id, vol: c.vol != null ? c.vol : 1.0, name: c.name || c.id })) : null,
    chainXf: isChain ? cutChainXf : null
  };"""

new_cut_from_ed_ret = """    chain: isChain ? cutChain.map(c => ({ id: c.id, vol: c.vol != null ? c.vol : 1.0, name: c.name || c.id })) : null,
    chainXf: isChain ? cutChainXf : null,
    layers: hasLayers ? edLayers.map(l => ({ id: l.clipId, offset: l.offset || 0, vol: l.vol != null ? l.vol : 0.8, rev: !!l.rev, name: l.name })) : null
  };"""

if old_cut_from_ed_ret not in content:
    print("ERROR: old_cut_from_ed_ret not found!")
    sys.exit(1)

content = content.replace(old_cut_from_ed_ret, new_cut_from_ed_ret, 1)
print("cutFromEditor() updated with layers support.")

# 9. Update Edit button in Saved Work to reload layers
old_edit_click = """    bt('Edit', () => {
      openInEditor(c.clip, [c.start, c.end], c.id);
      $('cut-name').value = c.name;
      $('cut-xf').value = c.xf || 0;
      if ($('cut-loop-start')) $('cut-loop-start').value = c.loopStart || 0;
      if ($('cut-loop-end')) $('cut-loop-end').value = c.loopEnd || '';
      if (typeof updateCutLoopSummary === 'function') updateCutLoopSummary();
      resetEdT(c.fx);
    });"""

new_edit_click = """    bt('Edit', async () => {
      await openInEditor(c.clip, [c.start, c.end], c.id);
      $('cut-name').value = c.name;
      $('cut-xf').value = c.xf || 0;
      if ($('cut-loop-start')) $('cut-loop-start').value = c.loopStart || 0;
      if ($('cut-loop-end')) $('cut-loop-end').value = c.loopEnd || '';
      if (typeof updateCutLoopSummary === 'function') updateCutLoopSummary();
      resetEdT(c.fx);
      if (c.layers && c.layers.length) {
        await loadLayersForCut(c.layers);
        if ($('ed-mode-layer')) $('ed-mode-layer').click();
      } else {
        edLayers = [];
        renderLayersList();
      }
    });"""

if old_edit_click not in content:
    print("ERROR: old_edit_click not found!")
    sys.exit(1)

content = content.replace(old_edit_click, new_edit_click, 1)
print("Edit button in Saved Work updated to reload layers.")

with open(FILE_PATH, 'w', encoding='utf-8') as f:
    f.write(content)

print("ALL MULTI-LAYER STACKING UPGRADES APPLIED SUCCESSFULLY!")
