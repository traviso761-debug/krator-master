import os
import sys

sys.stdout.reconfigure(encoding='utf-8')

FILE_PATH = r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html'
with open(FILE_PATH, 'r', encoding='utf-8') as f:
    content = f.read()

# 1. Update CSS: .strips, .strip, .play, .meta, .ctl, .track, .saved-subgroup
old_css = """.strips { display: grid; gap: 8px; }
.strip { background: var(--panel); border: 1px solid var(--line); border-radius: 8px; padding: 10px 12px;
  display: grid; grid-template-columns: 40px minmax(0, 1fr) auto; gap: 4px 12px; align-items: center; }
.strip.on { border-color: var(--lit); }
.play { width: 40px; height: 40px; border-radius: 50%; border: 0; background: var(--accent); color: var(--accent-ink);
  cursor: pointer; display: grid; place-items: center; grid-row: span 2; }
.play svg { width: 16px; height: 16px; fill: currentColor; }
.meta { min-width: 0; }
.name { font-weight: 500; overflow-wrap: anywhere; }
.sub { font-size: 13px; color: var(--muted); }
.sub a { color: inherit; }
.tag { font: 500 11px var(--mono); text-transform: uppercase; letter-spacing: 0.06em; color: var(--lit); margin-right: 6px; }
.lic { font: 500 11px var(--mono); text-transform: uppercase; letter-spacing: 0.04em; }
.note { font-size: 13px; color: var(--fg); font-style: italic; }
.ctl { display: flex; flex-wrap: wrap; align-items: center; justify-content: flex-end; gap: 8px; }"""

new_css = """.strips { display: grid; gap: 4px; }
.strip { background: var(--panel); border: 1px solid var(--line); border-radius: 6px; padding: 5px 8px;
  display: grid; grid-template-columns: 28px minmax(0, 1fr) auto; gap: 2px 8px; align-items: center; }
.strip.on { border-color: var(--lit); }
.play { width: 28px; height: 28px; border-radius: 50%; border: 0; background: var(--accent); color: var(--accent-ink);
  cursor: pointer; display: grid; place-items: center; grid-row: span 2; }
.play svg { width: 12px; height: 12px; fill: currentColor; }
.meta { min-width: 0; display: flex; flex-direction: column; gap: 1px; }
.meta-line1 { display: flex; align-items: center; gap: 6px; min-width: 0; overflow: hidden; }
.meta-line1 .name { font-weight: 600; font-size: 13px; color: var(--fg); overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.meta-line1 .cat-pill { font: 500 10px var(--mono); background: rgba(255,255,255,0.06); border: 1px solid var(--line); border-radius: 3px; padding: 1px 4px; color: var(--muted); white-space: nowrap; }
.meta-line1 .dur-pill { font: 500 11px var(--mono); color: var(--lit); white-space: nowrap; }
.meta-line2 { font-size: 11px; color: var(--muted); min-width: 0; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; line-height: 1.3; }
.meta-line2 a { color: inherit; text-decoration: underline; }
.meta-line2 .lic { font: 500 10px var(--mono); text-transform: uppercase; letter-spacing: 0.04em; color: #8ab4f8; }
.meta-line2 .tagline { color: var(--muted); }
.meta-line2 .note-snip { font-style: italic; color: #cbd5e1; }
.meta-line2 .usenote-snip { color: #f6ad55; }
.meta-line2 .origfile { color: #718096; font-size: 10px; }
.ctl { display: flex; flex-wrap: nowrap; align-items: center; justify-content: flex-end; gap: 4px; }
.ctl .btn.mini { font-size: 11px; padding: 2px 5px; height: 21px; line-height: 17px; }
.ctl .pill { font-size: 10px; padding: 1px 5px; height: 18px; line-height: 16px; }
.saved-subgroup { margin-bottom: 6px; border: 1px solid var(--line); border-radius: 6px; background: rgba(0,0,0,0.15); overflow: hidden; }
.saved-subgroup summary { cursor: pointer; padding: 5px 8px; font-weight: 600; color: var(--lit); display: flex; justify-content: space-between; align-items: center; background: rgba(255,255,255,0.03); user-select: none; font-size: 12px; }
.saved-subgroup summary:hover { background: rgba(255,255,255,0.06); }
.saved-subgroup ul { list-style: none; margin: 0; padding: 4px 8px 6px; display: grid; gap: 4px; }"""

if old_css not in content:
    print("ERROR: old_css not found!")
    sys.exit(1)

content = content.replace(old_css, new_css, 1)
print("CSS updated successfully.")

# 2. Update .track CSS
old_track_css = """.track { grid-column: 2 / -1; display: flex; align-items: center; gap: 10px; }
.prog { flex: 1; height: 6px; background: var(--line); border-radius: 3px; cursor: pointer; position: relative; }
.prog i { position: absolute; inset: 0 auto 0 0; width: 0; background: var(--accent); border-radius: 3px; }
.time { font: 400 12px var(--mono); color: var(--muted); font-variant-numeric: tabular-nums; white-space: nowrap; }"""

new_track_css = """.track { grid-column: 2 / -1; display: flex; align-items: center; gap: 8px; height: 4px; margin-top: 1px; }
.prog { flex: 1; height: 3px; background: rgba(255,255,255,0.08); border-radius: 2px; cursor: pointer; position: relative; }
.strip.on .prog { height: 4px; }
.prog i { position: absolute; inset: 0 auto 0 0; width: 0; background: var(--accent); border-radius: 2px; }
.track .time { font: 400 10px var(--mono); color: var(--muted); font-variant-numeric: tabular-nums; white-space: nowrap; }"""

if old_track_css not in content:
    print("ERROR: old_track_css not found!")
    sys.exit(1)

content = content.replace(old_track_css, new_track_css, 1)
print(".track CSS updated successfully.")

# 3. Add lib-hide-multisamples checkbox to Library filters
old_filt_html = """        <label class="check"><input type="checkbox" id="lib-group" checked> Group by category</label>
      </div>"""

new_filt_html = """        <label class="check"><input type="checkbox" id="lib-group" checked> Group by category</label>
        <label class="check" title="Hide multi-sample instrument banks and round-robins unless category is chosen"><input type="checkbox" id="lib-hide-multisamples" checked> Hide round-robins/packs</label>
      </div>"""

if old_filt_html not in content:
    print("ERROR: old_filt_html not found!")
    sys.exit(1)

content = content.replace(old_filt_html, new_filt_html, 1)
print("Filter HTML updated successfully.")

# 4. Update Saved Work HTML to include Group by selector
old_saved_html = """        <div class="list"><h3>Cut clips</h3><ul id="lib-cuts"></ul></div>"""
new_saved_html = """        <div class="list">
          <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:6px;">
            <h3 style="margin:0;">Cut clips</h3>
            <label style="font-size:11px; color:var(--muted); display:inline-flex; align-items:center; gap:5px;">
              Group by:
              <select class="mini-select saved-cuts-groupby-select" onchange="setSavedCutsGroupBy(this.value)">
                <option value="biome">Biome</option>
                <option value="culture">Culture</option>
                <option value="category">Category</option>
                <option value="flat">Flat (Recent first)</option>
              </select>
            </label>
          </div>
          <div id="lib-cuts"></div>
        </div>"""

if old_saved_html not in content:
    print("ERROR: old_saved_html not found!")
    sys.exit(1)

content = content.replace(old_saved_html, new_saved_html, 1)
print("Saved work HTML in library updated successfully.")

# Also update Cut tab's cut-list
old_cut_tab_html = """    <div class="list">
      <h3>Cut clips</h3>
      <ul id="cut-list"></ul>
    </div>"""

new_cut_tab_html = """    <div class="list">
      <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:6px;">
        <h3 style="margin:0;">Cut clips</h3>
        <label style="font-size:11px; color:var(--muted); display:inline-flex; align-items:center; gap:5px;">
          Group by:
          <select class="mini-select saved-cuts-groupby-select" onchange="setSavedCutsGroupBy(this.value)">
            <option value="biome">Biome</option>
            <option value="culture">Culture</option>
            <option value="category">Category</option>
            <option value="flat">Flat (Recent first)</option>
          </select>
        </label>
      </div>
      <div id="cut-list"></div>
    </div>"""

if old_cut_tab_html not in content:
    print("ERROR: old_cut_tab_html not found!")
    sys.exit(1)

content = content.replace(old_cut_tab_html, new_cut_tab_html, 1)
print("Cut tab cut-list updated successfully.")

# 5. Update filt object and fillFilters() in JS
old_filt_js = """let filt = { q: '', cat: '', lic: '', status: '', len: '', sort: 'category', group: true, tags: [] };"""
new_filt_js = """let filt = { q: '', cat: '', lic: '', status: '', len: '', sort: 'category', group: true, hideMulti: true, tags: [] };"""

if old_filt_js not in content:
    print("ERROR: old_filt_js not found!")
    sys.exit(1)

content = content.replace(old_filt_js, new_filt_js, 1)

old_fill_js = """  $('lib-len').value = filt.len; $('lib-sort').value = filt.sort; $('lib-group').checked = filt.group;
  let qt = null;
  $('lib-q').oninput = () => { clearTimeout(qt); qt = setTimeout(() => { filt.q = $('lib-q').value; renderLibrary(); }, 150); };
  [['lib-cat', 'cat'], ['lib-lic', 'lic'], ['lib-status', 'status'], ['lib-len', 'len'], ['lib-sort', 'sort']].forEach(([id, k]) => { $(id).onchange = () => { filt[k] = $(id).value; renderLibrary(); }; });
  $('lib-group').onchange = () => { filt.group = $('lib-group').checked; renderLibrary(); };"""

new_fill_js = """  $('lib-len').value = filt.len; $('lib-sort').value = filt.sort; $('lib-group').checked = filt.group;
  if ($('lib-hide-multisamples')) $('lib-hide-multisamples').checked = filt.hideMulti !== false;
  let qt = null;
  $('lib-q').oninput = () => { clearTimeout(qt); qt = setTimeout(() => { filt.q = $('lib-q').value; renderLibrary(); }, 150); };
  [['lib-cat', 'cat'], ['lib-lic', 'lic'], ['lib-status', 'status'], ['lib-len', 'len'], ['lib-sort', 'sort']].forEach(([id, k]) => { $(id).onchange = () => { filt[k] = $(id).value; renderLibrary(); }; });
  $('lib-group').onchange = () => { filt.group = $('lib-group').checked; renderLibrary(); };
  if ($('lib-hide-multisamples')) $('lib-hide-multisamples').onchange = () => { filt.hideMulti = $('lib-hide-multisamples').checked; renderLibrary(); };"""

if old_fill_js not in content:
    print("ERROR: old_fill_js not found!")
    sys.exit(1)

content = content.replace(old_fill_js, new_fill_js, 1)

# 6. Update matching() to hide multi-samples unless requested
old_matching_js = """function matching() {
  const rawQ = filt.q.toLowerCase().trim();
  const words = rawQ ? rawQ.split(/[\s_/-]+/).filter(Boolean) : [];
  const len = filt.len ? filt.len.split('-').map(Number) : null;
  return DATA.clips.filter(c => {"""

new_matching_js = """function matching() {
  const rawQ = filt.q.toLowerCase().trim();
  const words = rawQ ? rawQ.split(/[\s_/-]+/).filter(Boolean) : [];
  const len = filt.len ? filt.len.split('-').map(Number) : null;
  const hideMulti = filt.hideMulti !== false;
  const searchTargetsRR = words.some(w => ['tine', 'robin', 'stem', 'sample', 'pack'].includes(w));
  return DATA.clips.filter(c => {
    if (hideMulti && filt.cat !== 'inst.roundrobin' && !searchTargetsRR) {
      if (c.category === 'inst.roundrobin') return false;
    }"""

if old_matching_js not in content:
    print("ERROR: old_matching_js not found!")
    sys.exit(1)

content = content.replace(old_matching_js, new_matching_js, 1)
print("matching() updated successfully.")

# 7. Update clipRow(c)
old_clip_row = """function clipRow(c) {
  const p = playerFor(c), n = noteOf(c.id) || {}, st = statusOf(c.id);
  const s = el('div', 'strip'); s.id = 'clip-' + c.id; s.setAttribute('data-comment-target', '');
  const btn = el('button', 'play', PLAY); btn.type = 'button'; btn.setAttribute('aria-label', 'Play ' + c.title);
  const meta = el('div', 'meta',
    '<div class="name">' + esc(c.title) + '</div>' +
    '<div class="sub">' + esc(c.user) + ' &middot; <a href="' + esc(c.page) + '" target="_blank" rel="noopener">' + esc(c.src) + '</a>' +
    ' &middot; <span class="lic">' + esc(c.lic) + '</span>' + (c.tags.length ? ' &middot; <span class="tagline">' + c.tags.map(esc).join(', ') + '</span>' : '') +
    (c.origFile ? ' &middot; <span class="origfile" title="Downloaded file" style="color:#789; font-size:11px;">📁 ' + esc(c.origFile) + '</span>' : '') + '</div>' +
    (c.note ? '<div class="note">' + esc(c.note) + '</div>' : '') +
    ((n.use || n.text) ? '<div class="usenote">' + (n.use ? '<b>For:</b> ' + esc(n.use) + ' ' : '') + esc(n.text || '') + '</div>' : ''));
  const ctl = el('div', 'ctl');"""

new_clip_row = """function clipRow(c) {
  const p = playerFor(c), n = noteOf(c.id) || {}, st = statusOf(c.id);
  const s = el('div', 'strip'); s.id = 'clip-' + c.id; s.setAttribute('data-comment-target', '');
  const btn = el('button', 'play', PLAY); btn.type = 'button'; btn.setAttribute('aria-label', 'Play ' + c.title);
  const catName = (CAT[c.category] && CAT[c.category].name) || c.category;
  const noteSnippet = c.note ? '<span class="note-snip" title="' + esc(c.note) + '"> &middot; 📝 ' + esc(c.note) + '</span>' : '';
  const useSnippet = (n.use || n.text) ? '<span class="usenote-snip" title="' + esc(n.text || '') + '"> &middot; 💡 ' + (n.use ? '<b>' + esc(n.use) + ':</b> ' : '') + esc(n.text || '') + '</span>' : '';
  const origSnippet = c.origFile ? '<span class="origfile" title="Original: ' + esc(c.origFile) + '"> &middot; 📁 ' + esc(c.origFile) + '</span>' : '';
  const tagsSnippet = (c.tags && c.tags.length) ? ' &middot; <span class="tagline">' + c.tags.map(esc).join(', ') + '</span>' : '';

  const meta = el('div', 'meta',
    '<div class="meta-line1">' +
      '<strong class="name" title="' + esc(c.title) + '">' + esc(c.title) + '</strong>' +
      '<span class="dur-pill">' + fmt(c.duration) + '</span>' +
      '<span class="cat-pill">' + esc(catName) + '</span>' +
    '</div>' +
    '<div class="meta-line2">' +
      esc(c.user) + ' &middot; <a href="' + esc(c.page) + '" target="_blank" rel="noopener">' + esc(c.src) + '</a>' +
      ' &middot; <span class="lic">' + esc(c.lic) + '</span>' +
      tagsSnippet +
      noteSnippet +
      useSnippet +
      origSnippet +
    '</div>'
  );
  const ctl = el('div', 'ctl');"""

if old_clip_row not in content:
    print("ERROR: old_clip_row not found!")
    sys.exit(1)

content = content.replace(old_clip_row, new_clip_row, 1)

# In clipRow ctl.append: remove duplicate time dur since it is now in meta-line1
old_ctl_append = """ctl.append(pill, el('span', 'time dur', fmt(c.duration)), more, note, cut, rev, add, toStk, stack, toCue, cmt);"""
new_ctl_append = """ctl.append(pill, more, note, cut, rev, add, toStk, stack, toCue, cmt);"""

if old_ctl_append not in content:
    print("ERROR: old_ctl_append not found!")
    sys.exit(1)

content = content.replace(old_ctl_append, new_ctl_append, 1)
print("clipRow updated successfully.")

# 8. Update renderCutsInto to support collapsible sub-categories
old_render_cuts = """function renderCutsInto(ul) {
  ul.textContent = '';
  const all = [...localCuts.map(c => ({ ...c, local: true })), ...sharedCuts];
  if (!dbApi) ul.appendChild(el('li', '', '<span>' + esc(savedNote) + '</span>'));
  if (!all.length) { ul.appendChild(el('li', '', '<span>No cut clips yet. In Cut, select a passage and press Save as new clip.</span>')); return; }
  for (const c of all) {"""

new_render_cuts = """let savedCutsGroupBy = localStorage.getItem('krator_saved_cuts_groupby') || 'biome';
function setSavedCutsGroupBy(val) {
  savedCutsGroupBy = val;
  try { localStorage.setItem('krator_saved_cuts_groupby', val); } catch(e){}
  document.querySelectorAll('.saved-cuts-groupby-select').forEach(sel => { sel.value = val; });
  renderCuts();
}
function toggleSavedCutSubgroups(open) {
  document.querySelectorAll('.saved-subgroup').forEach(d => { d.open = open; });
}

function getCutBiomeGroup(c) {
  const src = CLIPS[c.clip] || getClipOrCutMeta(c.clip) || (c.chain ? { title: c.name } : null) || {};
  const hay = ((src.tags || []).join(' ') + ' ' + (src.notes || '') + ' ' + (src.title || '') + ' ' + (c.name || '')).toLowerCase();
  if (hay.includes('ancient') || hay.includes('lake') || hay.includes('relic')) return "Ancient's Valley";
  if (hay.includes('nw-lowlands') || hay.includes('nwlowlands') || hay.includes('nw lowlands')) return "NW Lowlands";
  if (hay.includes('sw-lowlands') || hay.includes('swlowlands') || hay.includes('sw lowlands')) return "SW Lowlands";
  if (hay.includes('n-highlands') || hay.includes('nhighlands') || hay.includes('n highlands')) return "N Highlands";
  if (hay.includes('s-highlands') || hay.includes('shighlands') || hay.includes('s highlands')) return "S Highlands";
  if (hay.includes('e-highlands') || hay.includes('ehighlands') || hay.includes('e highlands')) return "E Highlands";
  if (hay.includes('badland')) return "Badlands";
  if (hay.includes('se-basin') || hay.includes('sebasin') || hay.includes('se basin')) return "SE Basin";
  if (hay.includes('outland')) return "Outland";
  if (hay.includes('rift-rim') || hay.includes('riftrim') || hay.includes('rift rim')) return "Rift Rim";
  if (hay.includes('rift-floor') || hay.includes('riftfloor') || hay.includes('rift floor')) return "Rift Floor";
  if (hay.includes('rift-valleys') || hay.includes('riftvalleys') || hay.includes('rift valley')) return "Rift Valleys";
  if (hay.includes('godthrone') || hay.includes('god-throne')) return "Godthrone";
  if (hay.includes('airless-rim') || hay.includes('airlessrim') || hay.includes('airless rim')) return "Airless Rim";
  if (hay.includes('nw-outer-wall') || hay.includes('nwouterwall') || hay.includes('nw outer wall')) return "NW Outer Wall";
  if (hay.includes('farside') || hay.includes('far-side')) return "Farside";
  if (hay.includes('w-outer-wall') || hay.includes('wouterwall') || hay.includes('w outer wall')) return "W Outer Wall";
  if (hay.includes('sw-highlands') || hay.includes('swhighlands') || hay.includes('sw highlands')) return "SW Highlands";
  if (hay.includes('korona')) return "Korona";
  if (hay.includes('east-abyss') || hay.includes('eastabyss') || hay.includes('east abyss')) return "East Abyss";
  return "General / Unassigned Biome";
}

function getCutCultureGroup(c) {
  const src = CLIPS[c.clip] || getClipOrCutMeta(c.clip) || (c.chain ? { title: c.name } : null) || {};
  const hay = ((src.tags || []).join(' ') + ' ' + (src.notes || '') + ' ' + (src.title || '') + ' ' + (c.name || '')).toLowerCase();
  if (hay.includes('jimjam') || hay.includes('kalimba')) return "Jimjam Tribe";
  if (hay.includes('voth') || hay.includes('pan-flute') || hay.includes('panflute')) return "Voth Highland Aerophones";
  if (hay.includes('republic') || hay.includes('military') || hay.includes('fanfare')) return "Republic Guard & Military";
  if (hay.includes('iziz') || hay.includes('violin') || hay.includes('strings')) return "Iziz Freehold Strings";
  if (hay.includes('hykkousoi') || hay.includes('lute') || hay.includes('oud') || hay.includes('sirtos') || hay.includes('kalamatianos')) return "Hykkousoi Plucked & Modal";
  if (hay.includes('beast-riders') || hay.includes('yuni') || hay.includes('fiddle')) return "Beast-Riders & Nomads";
  if (hay.includes('tungangs') || hay.includes('bagpipe')) return "Tungangs Deep Dwellers";
  if (hay.includes('eternal-state') || hay.includes('organ')) return "Eternal State Ceremonial";
  if (hay.includes('coyoteman') || hay.includes('coyote-man') || hay.includes('coyote')) return "Coyote Men / Badland Clans";
  if (hay.includes('korona')) return "Korona Tech & Wreckage";
  if (hay.includes('godthrone')) return "Godthrone Monks";
  return "General / Unassigned Culture";
}

function getCutCategoryGroup(c) {
  const src = CLIPS[c.clip] || getClipOrCutMeta(c.clip) || (c.chain ? { title: c.name } : null) || {};
  const cat = src.category || 'amb.bed';
  return (CAT[cat] && CAT[cat].name) || cat;
}

function renderCutsInto(container) {
  container.textContent = '';
  document.querySelectorAll('.saved-cuts-groupby-select').forEach(sel => { sel.value = savedCutsGroupBy; });
  const all = [...localCuts.map(c => ({ ...c, local: true })), ...sharedCuts];
  if (!dbApi) container.appendChild(el('div', 'saved-status-msg', '<span>' + esc(savedNote) + '</span>'));
  if (!all.length) { container.appendChild(el('div', 'saved-status-msg', '<span>No cut clips yet. In Cut, select a passage and press Save as new clip.</span>')); return; }

  const makeCutLi = (c) => {"""

if old_render_cuts not in content:
    print("ERROR: old_render_cuts not found!")
    sys.exit(1)

content = content.replace(old_render_cuts, new_render_cuts, 1)

# Now we need to close makeCutLi and render the groups in renderCutsInto
old_render_cuts_tail = """    ul.appendChild(li);
  }
}"""

new_render_cuts_tail = """    return li;
  };

  if (savedCutsGroupBy === 'flat') {
    const ul = el('ul');
    for (const c of all) ul.appendChild(makeCutLi(c));
    container.appendChild(ul);
  } else {
    const groups = {};
    for (const c of all) {
      let g = 'General';
      if (savedCutsGroupBy === 'biome') g = getCutBiomeGroup(c);
      else if (savedCutsGroupBy === 'culture') g = getCutCultureGroup(c);
      else if (savedCutsGroupBy === 'category') g = getCutCategoryGroup(c);
      if (!groups[g]) groups[g] = [];
      groups[g].push(c);
    }
    const sortedKeys = Object.keys(groups).sort((a,b) => a.localeCompare(b));
    for (const gk of sortedKeys) {
      const gCuts = groups[gk];
      const det = el('details', 'saved-subgroup');
      det.open = true;
      const sum = el('summary');
      sum.innerHTML = '<span>📁 ' + esc(gk) + '</span><span class="count">' + gCuts.length + (gCuts.length === 1 ? ' cut' : ' cuts') + '</span>';
      det.appendChild(sum);
      const ul = el('ul');
      for (const c of gCuts) ul.appendChild(makeCutLi(c));
      det.appendChild(ul);
      container.appendChild(det);
    }
  }
}"""

if old_render_cuts_tail not in content:
    print("ERROR: old_render_cuts_tail not found!")
    sys.exit(1)

content = content.replace(old_render_cuts_tail, new_render_cuts_tail, 1)
print("renderCutsInto updated with collapsible sub-categories successfully.")

with open(FILE_PATH, 'w', encoding='utf-8') as f:
    f.write(content)

print("ALL UI UPGRADES APPLIED TO TEMPLATE.HTML SUCCESSFULLY!")
