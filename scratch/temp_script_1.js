
const DATA = {"clips":[],"categories":[],"statuses":[]};
const $ = id => document.getElementById(id);
function el(tag, cls, html) { const e = document.createElement(tag); if (cls) e.className = cls; if (html != null) e.innerHTML = html; return e; }
function esc(s) { return String(s).replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c])); }
const fmt = s => { s = Math.max(0, Math.round(s)); return Math.floor(s / 60) + ':' + String(s % 60).padStart(2, '0'); };
const secs = v => (v < 10 ? v.toFixed(2) : v.toFixed(1)) + ' s';
const clamp = (v, lo, hi) => Math.min(hi, Math.max(lo, v));
const st2r = st => Math.pow(2, st / 12);
const uid = () => Math.random().toString(36).slice(2, 10);
function mulberry32(a) { return () => { a |= 0; a = a + 0x6D2B79F5 | 0; let t = Math.imul(a ^ a >>> 15, 1 | a); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296; }; }
function hashStr(s) { let h = 2166136261; for (let i = 0; i < s.length; i++) { h ^= s.charCodeAt(i); h = Math.imul(h, 16777619); } return h >>> 0; }
function css(name) { return getComputedStyle(document.documentElement).getPropertyValue(name).trim(); }
const PLAY = '<svg viewBox="0 0 16 16"><path d="M4 2l10 6-10 6z"/></svg>';
const PAUSE = '<svg viewBox="0 0 16 16"><path d="M3 2h4v12H3zM9 2h4v12H9z"/></svg>';
const CLIPS = {};
let commentsOn = false, downloadsApi = null;
window.openComments = () => {};

/* ---------- audio core: context, pitch shifter, decoding ---------- */
/* Pitch shift without changing speed: two read heads sweep a short delay line under Hann windows that sum to one. */
const WORKLET = `class PS extends AudioWorkletProcessor {
  static get parameterDescriptors() { return [{ name: 'ratio', defaultValue: 1, minValue: 0.25, maxValue: 4 }]; }
  constructor() { super(); this.N = 1 << 15; this.b = [new Float32Array(this.N), new Float32Array(this.N)]; this.w = 0; this.ph = 0; this.W = 2048; }
  read(b, pos) { const N = this.N; pos = (pos % N + N) % N; const i = Math.floor(pos), f = pos - i; return b[i] * (1 - f) + b[(i + 1) & (N - 1)] * f; }
  process(ins, outs, prm) {
    const inp = ins[0], out = outs[0], r = prm.ratio[0], n = out[0].length, W = this.W;
    for (let i = 0; i < n; i++) {
      for (let c = 0; c < 2; c++) { const ch = inp[c] || inp[0]; this.b[c][this.w] = ch ? ch[i] : 0; }
      if (Math.abs(r - 1) < 1e-4) { for (let c = 0; c < out.length; c++) out[c][i] = this.b[c & 1][this.w]; }
      else {
        this.ph += (1 - r) / W; this.ph -= Math.floor(this.ph);
        const p2 = (this.ph + 0.5) % 1, g1 = Math.sin(Math.PI * this.ph) ** 2, g2 = Math.sin(Math.PI * p2) ** 2;
        for (let c = 0; c < out.length; c++) { const b = this.b[c & 1]; out[c][i] = this.read(b, this.w - this.ph * W) * g1 + this.read(b, this.w - p2 * W) * g2; }
      }
      this.w = (this.w + 1) & (this.N - 1);
    }
    return true;
  }
}
registerProcessor('pitch-shift', PS);`;
let ctx = null;
function audioCtx() {
  if (!ctx) ctx = new (window.AudioContext || window.webkitAudioContext)();
  if (ctx.state === 'suspended') ctx.resume();
  return ctx;
}
const wk = new WeakMap(); let wkUrl = null;
function ensureWorklet(c) {
  if (!wk.has(c)) {
    if (!wkUrl) wkUrl = URL.createObjectURL(new Blob([WORKLET], { type: 'application/javascript' }));
    wk.set(c, (c.audioWorklet ? c.audioWorklet.addModule(wkUrl) : Promise.reject(new Error('no worklet')))
      .then(() => true).catch(() => { document.body.classList.add('no-pitch'); return false; }));
  }
  return wk.get(c);
}
function makeShifter(c, st) {
  const n = new AudioWorkletNode(c, 'pitch-shift', { numberOfInputs: 1, numberOfOutputs: 1, outputChannelCount: [2] });
  n.parameters.get('ratio').value = st2r(st || 0); return n;
}
/* Decoded clips, a few at a time. Long recordings decode at half rate to keep memory sane. */
const decoded = new Map();
function getClipOrCutMeta(id) {
  if (!id) return null;
  if (typeof CLIPS !== 'undefined' && CLIPS[id]) return CLIPS[id];
  const catalogMatch = (typeof DATA !== 'undefined' && DATA.clips) ? DATA.clips.find(x => x.id === id) : null;
  if (catalogMatch) return catalogMatch;
  const cuts = typeof localCuts !== 'undefined' ? [...(localCuts || []), ...(sharedCuts || [])] : [];
  const cut = cuts.find(x => x.id === id);
  if (cut) {
    const parent = (typeof CLIPS !== 'undefined' && CLIPS[cut.clip]) ? CLIPS[cut.clip] : {};
    return {
      id: cut.id,
      title: cut.name || 'Cut Clip',
      category: parent.category || 'cut',
      duration: Math.max(0.05, (cut.end || 0) - (cut.start || 0)),
      isCut: true,
      cut: cut,
      fx: (cut && cut.fx) ? cut.fx : {}
    };
  }
  return null;
}

function decode(id) {
  if (decoded.has(id)) { const p = decoded.get(id); decoded.delete(id); decoded.set(id, p); return p; }
  const cut = typeof localCuts !== 'undefined' ? [...(localCuts || []), ...(sharedCuts || [])].find(x => x.id === id) : null;
  if (cut) {
    const getBaseBuf = (cut.chain && cut.chain.length)
      ? Promise.all(cut.chain.map(item => decode(item.id))).then(bufs => concatBuffers(bufs, cut.chainXf != null ? cut.chainXf : 0.5, cut.chain.map(item => item.vol != null ? item.vol : 1.0)))
      : decode(cut.clip);
    const p = getBaseBuf.then(parentBuf => {
      const start = clamp(cut.start || 0, 0, parentBuf.duration);
      const end = clamp(cut.end || parentBuf.duration, start + 0.05, parentBuf.duration);
      let sliced = slice(parentBuf, start, end);
      if (cut.xf > 0) sliced = loopable(sliced, cut.xf);
      return sliced;
    });
    p.catch(() => decoded.delete(id));
    decoded.set(id, p);
    while (decoded.size > 8) decoded.delete(decoded.keys().next().value);
    return p;
  }
  const c = CLIPS[id];
  if (!c) return Promise.reject(new Error('That clip is not on this page.'));
  const rate = c.duration > 240 ? 22050 : 44100;
  const p = fetch(c.file).then(r => { if (!r.ok) throw new Error('Could not load ' + c.title + '.'); return r.arrayBuffer(); })
    .then(ab => new OfflineAudioContext(2, 1, rate).decodeAudioData(ab));
  p.catch(() => decoded.delete(id));
  decoded.set(id, p);
  while (decoded.size > 8) decoded.delete(decoded.keys().next().value);
  return p;
}
function mkBuf(ch, n, sr) { return new AudioBuffer({ numberOfChannels: ch, length: Math.max(1, n), sampleRate: sr }); }
function slice(b, s, e) {
  const sr = b.sampleRate, a = clamp(Math.round(s * sr), 0, b.length - 1), z = clamp(Math.round(e * sr), a + 1, b.length);
  const o = mkBuf(b.numberOfChannels, z - a, sr);
  for (let c = 0; c < b.numberOfChannels; c++) o.copyToChannel(b.getChannelData(c).subarray(a, z), c);
  return o;
}
/* Makes a buffer loop cleanly: its last xf seconds are crossfaded into its start, and the buffer gets that much shorter. */
function loopable(b, xf) {
  const X = Math.min(Math.round(xf * b.sampleRate), Math.floor(b.length / 2));
  if (X < 2) return b;
  const n = b.length - X, o = mkBuf(b.numberOfChannels, n, b.sampleRate);
  for (let c = 0; c < b.numberOfChannels; c++) {
    const d = b.getChannelData(c), od = new Float32Array(n); od.set(d.subarray(0, n));
    for (let i = 0; i < X; i++) { const t = i / X; od[i] = d[i] * Math.sin(t * Math.PI / 2) + d[n + i] * Math.cos(t * Math.PI / 2); }
    o.copyToChannel(od, c);
  }
  return o;
}
function reversed(b) {
  const o = mkBuf(b.numberOfChannels, b.length, b.sampleRate);
  for (let c = 0; c < b.numberOfChannels; c++) { const d = b.getChannelData(c).slice(); d.reverse(); o.copyToChannel(d, c); }
  return o;
}
const derived = new Map();
async function trackBuffer(src, opt) {
  const key = [src.clip, src.start, src.end, opt.xf || 0, opt.rev ? 1 : 0].join('|');
  if (derived.has(key)) return derived.get(key);
  const base = await decode(src.clip);
  let b = (src.start > 0 || (src.end > 0 && src.end < base.duration)) ? slice(base, src.start, src.end > 0 ? src.end : base.duration) : base;
  if (opt.xf > 0) b = loopable(b, opt.xf);
  if (opt.rev) b = reversed(b);
  derived.set(key, b);
  while (derived.size > 24) derived.delete(derived.keys().next().value);
  return b;
}
function srcLength(src) {
  const c = CLIPS[src.clip]; if (!c) return 0;
  const end = src.end > 0 ? Math.min(src.end, c.duration) : c.duration;
  return Math.max(0.01, end - src.start);
}

/* ---------- Library: the catalogue, filtered and sorted ---------- */
const players = new Map();
const board = $('board'), status = $('status');
DATA.clips.forEach(c => { CLIPS[c.id] = c; });
const CAT = {}; DATA.categories.forEach(c => { CAT[c.id] = c; });
const total = DATA.clips.length;
function updateStatus() {
  const n = [...players.values()].filter(p => p.a && !p.a.paused).length;
  status.innerHTML = total + ' clips &middot; scene: ' + scene.tracks.length + (scene.tracks.length === 1 ? ' track' : ' tracks') +
    (n ? ' &middot; <b>' + n + ' playing</b>' : '') + (live ? ' &middot; <b>scene playing</b>' : '');
}
/* Usage notes: per clip, {status, use, text, by, at}. Shared through the db ('notes', one document per clip id); kept in
   this browser when the db is out of reach. */
const LS_NOTES = 'krator-audio-lab-notes';
let notes = {}, localNotes = (() => { try { return JSON.parse(localStorage.getItem(LS_NOTES) || '{}'); } catch (e) { return {}; } })();
const noteOf = id => notes[id] || localNotes[id] || null;
const statusOf = id => (noteOf(id) || {}).status || 'candidate';
/* Which groups are folded, and the filters, per viewer. */
const LS_FOLD = 'krator-audio-lab-folded', LS_FILT = 'krator-audio-lab-filters';
const folded = new Set((() => { try { return JSON.parse(localStorage.getItem(LS_FOLD) || '[]'); } catch (e) { return []; } })());
function saveFolded() { try { localStorage.setItem(LS_FOLD, JSON.stringify([...folded])); } catch (e) {} }
function foldAll(open) { document.querySelectorAll('#board details.grp').forEach(d => { d.open = open; }); }
const LENS = [['', 'Any length'], ['0-5', 'Under 5 s'], ['5-30', '5 to 30 s'], ['30-120', '30 s to 2 min'], ['120-600', '2 to 10 min'], ['600-99999', 'Over 10 min']];
const SORTS = [['category', 'Category'], ['title', 'Title'], ['creator', 'Creator'], ['duration', 'Shortest first'], ['-duration', 'Longest first'], ['status', 'Status']];
const LICS = [['', 'Any license'], ['free', 'CC0 and public domain'], ['by', 'CC BY (credit)'], ['rf', 'Royalty-free (local only)']];
let filt = { q: '', cat: '', lic: '', status: '', len: '', sort: 'category', group: true, hideMulti: true, tags: [] };
try { Object.assign(filt, JSON.parse(localStorage.getItem(LS_FILT) || '{}')); } catch (e) {}
function saveFilt() { try { localStorage.setItem(LS_FILT, JSON.stringify(filt)); } catch (e) {} }
function fillFilters() {
  const opt = (s, v, l) => { const o = el('option', '', esc(l)); o.value = v; s.appendChild(o); };
  const counts = {}; DATA.clips.forEach(c => { counts[c.category] = (counts[c.category] || 0) + 1; });
  const cs = $('lib-cat'); opt(cs, '', 'All (' + total + ')');
  DATA.categories.forEach(c => { if (counts[c.id]) opt(cs, c.id, c.name + ' (' + counts[c.id] + ')'); });
  LICS.forEach(([v, l]) => opt($('lib-lic'), v, l));
  const ss = $('lib-status'); opt(ss, '', 'Any status'); DATA.statuses.forEach(s => opt(ss, s, s[0].toUpperCase() + s.slice(1))); opt(ss, 'noted', 'Has a note');
  LENS.forEach(([v, l]) => opt($('lib-len'), v, l));
  SORTS.forEach(([v, l]) => opt($('lib-sort'), v, l));
  $('lib-q').value = filt.q; $('lib-cat').value = filt.cat; $('lib-lic').value = filt.lic; $('lib-status').value = filt.status;
  $('lib-len').value = filt.len; $('lib-sort').value = filt.sort; $('lib-group').checked = filt.group;
  if ($('lib-hide-multisamples')) $('lib-hide-multisamples').checked = filt.hideMulti !== false;
  let qt = null;
  $('lib-q').oninput = () => { clearTimeout(qt); qt = setTimeout(() => { filt.q = $('lib-q').value; renderLibrary(); }, 150); };
  [['lib-cat', 'cat'], ['lib-lic', 'lic'], ['lib-status', 'status'], ['lib-len', 'len'], ['lib-sort', 'sort']].forEach(([id, k]) => { $(id).onchange = () => { filt[k] = $(id).value; renderLibrary(); }; });
  $('lib-group').onchange = () => { filt.group = $('lib-group').checked; renderLibrary(); };
  if ($('lib-hide-multisamples')) $('lib-hide-multisamples').onchange = () => { filt.hideMulti = $('lib-hide-multisamples').checked; renderLibrary(); };
  $('lib-clear').onclick = () => { filt = { q: '', cat: '', lic: '', status: '', len: '', sort: filt.sort, group: filt.group, tags: [] };
    $('lib-q').value = ''; ['lib-cat', 'lib-lic', 'lib-status', 'lib-len'].forEach(id => { $(id).value = ''; }); renderLibrary(); };
}
const SEARCH_ALIASES = {
  'alient': 'alien', 'taking': 'talking', 'geiger': 'geiger', 'rad': 'radiation', 'soundscape': 'soundscapes'
};
function normSearchToken(w) { return SEARCH_ALIASES[w] || w; }
function matching() {
  const rawQ = filt.q.toLowerCase().trim();
  const words = rawQ ? rawQ.split(/[\s_/-]+/).filter(Boolean) : [];
  const len = filt.len ? filt.len.split('-').map(Number) : null;
  const hideMulti = filt.hideMulti !== false;
  const searchTargetsRR = words.some(w => ['tine', 'robin', 'stem', 'sample', 'pack'].includes(w));
  return DATA.clips.filter(c => {
    if (hideMulti && filt.cat !== 'inst.roundrobin' && !searchTargetsRR) {
      if (c.category === 'inst.roundrobin') return false;
    }
    if (filt.cat && c.category !== filt.cat) return false;
    if (filt.lic === 'free' && !(c.license === 'cc0' || c.license.startsWith('pd-'))) return false;
    if (filt.lic === 'by' && !c.license.startsWith('cc-by')) return false;
    if (filt.lic === 'rf' && !c.license.startsWith('rf-')) return false;
    if (filt.status === 'noted') { const n = noteOf(c.id); if (!n || !(n.text || n.use)) return false; }
    else if (filt.status && statusOf(c.id) !== filt.status) return false;
    if (len && !(c.duration >= len[0] && c.duration < len[1])) return false;
    for (const t of filt.tags) if (!c.tags.includes(t)) return false;
    if (words.length) {
      const n = noteOf(c.id) || {};
      const hay = [
        c.id, c.title, c.user, c.note, c.tags.join(' '), c.category, c.src,
        c.page || '', c.origFile || '', c.file || '', n.use, n.text
      ].join(' ').toLowerCase();
      const hayNorm = hay.replace(/[-_./]/g, ' ');
      for (const rawW of words) {
        const w = normSearchToken(rawW);
        const match = hay.includes(rawW) || hay.includes(w) || hayNorm.includes(rawW) || hayNorm.includes(w);
        if (!match) {
          if (w.length >= 5) {
            const prefix = w.slice(0, 4);
            if (!hay.includes(prefix) && !hayNorm.includes(prefix)) return false;
          } else {
            return false;
          }
        }
      }
    }
    return true;
  });
}
function sorted(list) {
  const key = filt.sort.replace('-', ''), desc = filt.sort.startsWith('-'), ord = {};
  DATA.categories.forEach((c, i) => { ord[c.id] = i; });
  const v = c => key === 'category' ? ord[c.category] * 1e6 + 0 : key === 'creator' ? (c.user || '').toLowerCase() : key === 'status' ? DATA.statuses.indexOf(statusOf(c.id)) : key === 'duration' ? c.duration : c.title.toLowerCase();
  return list.slice().sort((a, b) => { let x = v(a), y = v(b), r = x < y ? -1 : x > y ? 1 : 0; if (!r) r = a.title.toLowerCase() < b.title.toLowerCase() ? -1 : 1; return desc ? -r : r; });
}
function renderTags(list) {
  const box = $('lib-tags'), count = {};
  list.forEach(c => c.tags.forEach(t => { count[t] = (count[t] || 0) + 1; }));
  filt.tags.forEach(t => { if (!count[t]) count[t] = 0; });
  const top = Object.keys(count).sort((a, b) => filt.tags.includes(b) - filt.tags.includes(a) || count[b] - count[a] || (a < b ? -1 : 1)).slice(0, 36);
  box.textContent = '';
  top.forEach(t => {
    const b = el('button', 'chip', esc(t) + ' <span>' + count[t] + '</span>'); b.type = 'button';
    b.setAttribute('aria-pressed', filt.tags.includes(t));
    b.onclick = () => { filt.tags = filt.tags.includes(t) ? filt.tags.filter(x => x !== t) : [...filt.tags, t]; renderLibrary(); };
    box.appendChild(b);
  });
}
const PAGE = 60, shownIn = {};
function renderLibrary() {
  saveFilt();
  const list = sorted(matching());
  renderTags(list);
  $('lib-count').textContent = list.length + ' of ' + DATA.clips.length + ' clips';
  board.textContent = '';
  if (!list.length) { board.appendChild(el('p', 'empty', 'No clip matches these filters.')); return; }
  const groups = [];
  if (filt.group) DATA.categories.forEach(cat => { const g = list.filter(c => c.category === cat.id); if (g.length) groups.push({ key: cat.id, name: cat.name, blurb: cat.blurb, clips: g }); });
  else groups.push({ key: 'all', name: 'All matching clips', blurb: '', clips: list });
  for (const g of groups) {
    const sec = el('details', 'grp'); sec.open = filt.q ? true : !folded.has(g.key);
    const sum = el('summary'); sum.append(el('h2', '', esc(g.name)), el('span', 'count', g.clips.length + (g.clips.length === 1 ? ' clip' : ' clips')));
    sec.appendChild(sum);
    sec.addEventListener('toggle', () => { if (!filt.q) { sec.open ? folded.delete(g.key) : folded.add(g.key); saveFolded(); } });
    if (g.blurb) sec.appendChild(el('p', '', esc(g.blurb)));
    const ul = el('div', 'strips'); sec.appendChild(ul);
    const n = Math.max(PAGE, shownIn[g.key] || 0);
    g.clips.slice(0, n).forEach(c => ul.appendChild(clipRow(c)));
    if (g.clips.length > n) {
      const more = el('button', 'btn more', 'Show ' + Math.min(PAGE, g.clips.length - n) + ' more of ' + (g.clips.length - n)); more.type = 'button';
      more.onclick = () => { shownIn[g.key] = n + PAGE; renderLibrary(); };
      sec.appendChild(more);
    }
    board.appendChild(sec);
  }
}
function playerFor(c) {
  if (players.has(c.id)) return players.get(c.id);
  const p = { a: null, rate: 1, pitch: 0, vol: 0.8, loop: false, shift: null, routed: false, view: null };
  p.audio = () => {
    if (p.a) return p.a;
    const a = new Audio(c.file); a.preload = 'auto'; a.volume = p.vol; a.loop = p.loop;
    a.preservesPitch = false; a.mozPreservesPitch = false; a.webkitPreservesPitch = false; a.playbackRate = p.rate;
    a.addEventListener('timeupdate', () => { if (p.view) p.view.time(a); });
    const sync = () => { if (p.view) p.view.sync(a); updateStatus(); };
    a.addEventListener('play', sync); a.addEventListener('pause', sync); a.addEventListener('ended', sync);
    a.addEventListener('error', () => { if (p.view) p.view.err(); });
    p.a = a; return a;
  };
  p.route = async () => {
    if (p.routed) return;
    if (location.protocol === 'file:' || p.pitch === 0) return;
    p.routed = true;
    const ac = audioCtx(), ok = await ensureWorklet(ac), src = ac.createMediaElementSource(p.a);
    if (ok) { p.shift = makeShifter(ac, p.pitch); src.connect(p.shift).connect(ac.destination); } else src.connect(ac.destination);
  };
  players.set(c.id, p); return p;
}
function clipRow(c) {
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
  const ctl = el('div', 'ctl');
  const pill = el('span', 'pill st-' + st, esc(st));
  const more = el('button', 'btn mini', 'More'); more.type = 'button'; more.setAttribute('aria-expanded', 'false');
  const note = el('button', 'btn mini', 'Note'); note.type = 'button';
  const cut = el('button', 'btn mini', 'Cut'); cut.type = 'button';
  const add = el('button', 'btn mini', '+ Scene'); add.type = 'button';
  const cmt = el('button', 'btn mini cmt', 'Comment'); cmt.type = 'button'; cmt.hidden = !commentsOn; cmt.onclick = () => openComments(s);
  const rev = el('button', 'btn mini', 'Rev'); rev.type = 'button'; rev.setAttribute('aria-pressed', 'false'); rev.title = 'Reverse clip playback';
  rev.onclick = async () => {
    p.reverse = !p.reverse;
    rev.setAttribute('aria-pressed', p.reverse);
    rev.textContent = p.reverse ? 'Rev [ON]' : 'Rev';
    if (p.reverse) {
      if (p.a && !p.a.paused) p.a.pause();
      await playClipReversed(c, p, btn, prog, time);
    } else {
      if (p.revSrc) { try { p.revSrc.stop(); } catch(e){} p.revSrc = null; }
      p.revPlaying = false;
      btn.innerHTML = PLAY;
    }
  };
  const stack = el('button', 'btn mini', '+ Stack'); stack.type = 'button'; stack.title = 'Stack or append end-to-end in Cut';
  stack.onclick = (e) => {
    e.stopPropagation();
    document.querySelectorAll('.stk-menu').forEach(m => m.remove());
    const menu = el('div', 'stk-menu');
    const rect = stack.getBoundingClientRect();
    menu.style.top = (window.scrollY + rect.bottom + 4) + 'px';
    menu.style.left = Math.max(10, window.scrollX + rect.left - 40) + 'px';

    const items = [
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
    ];

    items.forEach(([label, fn]) => {
      const b = el('button', '', esc(label));
      b.onclick = () => { fn(); menu.remove(); };
      menu.appendChild(b);
    });

    const closeHandler = ev => { if (!menu.contains(ev.target) && ev.target !== stack) { menu.remove(); window.removeEventListener('click', closeHandler); } };
    setTimeout(() => window.addEventListener('click', closeHandler), 10);
    document.body.appendChild(menu);
  };
  const toCue = el('button', 'btn mini', '+ Cue'); toCue.type = 'button';
  toCue.onclick = () => { cueAddVariant({ clip: c.id, start: 0, end: 0, name: c.title }); toCue.textContent = 'Added'; setTimeout(() => { toCue.textContent = '+ Cue'; }, 1200); };
  const toStk = el('button', 'btn mini primary', '+ Soundtrack');
  toStk.type = 'button';
  toStk.onclick = (e) => { e.stopPropagation(); openSoundtrackAddMenu(c, toStk); };
  ctl.append(pill, more, note, cut, rev, add, toStk, stack, toCue, cmt);
  const track = el('div', 'track');
  const prog = el('div', 'prog', '<i></i>'), time = el('span', 'time', '0:00 / ' + fmt(c.duration));
  track.append(prog, time);
  const extra = el('div', 'extra'); extra.hidden = true;
  const editor = el('div', 'noteed'); editor.hidden = true;
  s.append(btn, meta, ctl, track, extra, editor);
  p.view = {
    time: a => { const d = a.duration || c.duration; prog.firstChild.style.width = (100 * a.currentTime / d) + '%'; time.textContent = fmt(a.currentTime) + ' / ' + fmt(d); },
    sync: a => { btn.innerHTML = a.paused ? PLAY : PAUSE; s.classList.toggle('on', !a.paused); },
    err: () => { time.textContent = 'could not load'; }
  };
  if (p.a) { p.view.time(p.a); p.view.sync(p.a); }
  btn.onclick = async () => {
    if (p.reverse) {
      if (p.revPlaying) {
        if (p.revSrc) { try { p.revSrc.stop(); } catch(e){} p.revSrc = null; }
        p.revPlaying = false;
        btn.innerHTML = PLAY;
      } else {
        await playClipReversed(c, p, btn, prog, time);
      }
      return;
    }
    const a = p.audio(); if (a.paused) { await p.route(); a.play().catch(() => {}); } else a.pause();
  };
  prog.onclick = e => {
    const a = p.audio(), r = prog.getBoundingClientRect();
    const seek = () => { a.currentTime = (e.clientX - r.left) / r.width * (a.duration || c.duration); };
    a.readyState ? seek() : a.addEventListener('loadedmetadata', seek, { once: true });
  };
  more.onclick = () => {
    const open = extra.hidden; extra.hidden = !open; more.setAttribute('aria-expanded', open);
    if (open && !extra.firstChild) {
      const speed = el('div', 'speed'); speed.setAttribute('role', 'group'); speed.setAttribute('aria-label', 'Speed and pitch');
      [0.25, 0.5, 1, 2].forEach(r => { const b = el('button', '', r + 'x'); b.type = 'button'; b.dataset.r = r; b.setAttribute('aria-pressed', r === p.rate); speed.appendChild(b); });
      speed.onclick = e => { const b = e.target.closest('button'); if (!b) return; p.rate = +b.dataset.r; speed.querySelectorAll('button').forEach(x => x.setAttribute('aria-pressed', x === b)); if (p.a) p.a.playbackRate = p.rate; };
      const pitch = el('label', 'pitch pitchctl', '<span>' + (p.pitch > 0 ? '+' : '') + p.pitch + ' st</span>');
      const pv = el('input'); pv.type = 'range'; pv.min = -24; pv.max = 24; pv.step = 1; pv.value = p.pitch; pv.id = 'pitch-' + c.id; pv.setAttribute('aria-label', 'Pitch in semitones'); pitch.prepend(pv);
      pv.oninput = async () => { p.pitch = +pv.value; pitch.lastChild.textContent = (p.pitch > 0 ? '+' : '') + p.pitch + ' st'; if (p.pitch !== 0 && !p.routed && location.protocol !== 'file:') await p.route(); if (p.shift) p.shift.parameters.get('ratio').value = st2r(p.pitch); };
      const loop = el('button', 'btn mini', 'Loop'); loop.type = 'button'; loop.setAttribute('aria-pressed', p.loop);
      loop.onclick = () => { p.loop = !p.loop; loop.setAttribute('aria-pressed', p.loop); if (p.a) p.a.loop = p.loop; };
      const vol = el('input'); vol.type = 'range'; vol.min = 0; vol.max = 1; vol.step = 0.01; vol.value = p.vol; vol.id = 'vol-' + c.id; vol.setAttribute('aria-label', 'Volume');
      vol.oninput = () => { p.vol = +vol.value; if (p.a) p.a.volume = p.vol; };
      extra.append(speed, pitch, loop, el('span', 'msg', 'volume'), vol, el('span', 'msg', esc(c.id) + (c.origFile ? ' &middot; ' + esc(c.origFile) : '') + (c.credit ? ' &middot; credit: ' + esc(c.credit) : '')));
    }
  };
  note.onclick = () => {
    const open = editor.hidden; editor.hidden = !open; if (!open || editor.firstChild) return;
    const cur = noteOf(c.id) || {};
    const ss = el('select'); ss.id = 'note-st-' + c.id; DATA.statuses.forEach(x => { const o = el('option', '', esc(x)); o.value = x; ss.appendChild(o); }); ss.value = cur.status || 'candidate';
    const use = el('input'); use.type = 'text'; use.id = 'note-use-' + c.id; use.maxLength = 120; use.placeholder = 'what it is for: a cue, a biome, a scene'; use.value = cur.use || '';
    const txt = el('textarea'); txt.id = 'note-txt-' + c.id; txt.maxLength = 1000; txt.rows = 2; txt.placeholder = 'notes'; txt.value = cur.text || '';
    const save = el('button', 'btn primary mini', 'Save note'); save.type = 'button';
    const msg = el('span', 'msg');
    const lab = (t, x) => { const l = el('label', 'field', esc(t)); l.appendChild(x); return l; };
    editor.append(lab('Status', ss), lab('Use for', use), lab('Note', txt), save, msg);
    save.onclick = async () => { msg.textContent = 'Saving...'; msg.textContent = await saveNote(c.id, { status: ss.value, use: use.value.trim().slice(0, 120), text: txt.value.trim().slice(0, 1000) }); };
  };
  cut.onclick = () => { if (p.a) p.a.pause(); openInEditor(c.id, null, null, p.a ? p.a.currentTime : 0); };
  add.onclick = () => {
    const t = addTrack({ clip: c.id, start: 0, end: 0, name: c.title }, c.category === 'amb.bed' ? 'bed' : 'events');
    t.vol = p.vol; t.speed = p.rate; t.pitch = p.pitch; renderTracks(); changed();
    add.textContent = 'Added'; setTimeout(() => { add.textContent = '+ Scene'; }, 1200);
  };
  return s;
}
async function saveNote(id, n) {
  const body = { ...n, by: me, at: Date.now() };
  if (dbApi) {
    try { await dbApi.collection('notes').doc(id).set(body); return 'Saved for everyone on this page.'; }
    catch (e) { /* keep it here instead */ }
  }
  localNotes[id] = body; try { localStorage.setItem(LS_NOTES, JSON.stringify(localNotes)); } catch (e) {}
  renderLibrary();
  return dbApi ? 'Saved in this browser (only editors of the page can share notes).' : 'Saved in this browser.';
}
function buildLibrary() { fillFilters(); renderLibrary(); }

/* ---------- tabs ---------- */
const TABS = ['library', 'cut', 'cues', 'scene', 'music', 'beat'];
function showTab(name) {
  TABS.forEach(n => { $('tab-' + n).hidden = n !== name; $('tb-' + n).setAttribute('aria-selected', n === name); });
  if (name === 'cut') drawWave();
  if (name === 'scene') drawTimeline();
  if (name === 'music') {
    renderMusicSim();
    if (typeof syncSavedScenesDropdown === 'function') syncSavedScenesDropdown();
  }
  if (name === 'beat') {
    if (typeof drawBeatOrbitCanvas === 'function') drawBeatOrbitCanvas(0);
  }
}
TABS.forEach(n => { $('tb-' + n).onclick = () => showTab(n); });


function mixBuffers(b1, b2, offsetSec, vol2, rev2) {
  if (!b2) return b1;
  const sr = b1.sampleRate;
  const chs = Math.max(b1.numberOfChannels, b2.numberOfChannels);
  const offsetSamples = Math.round((offsetSec || 0) * sr);
  const totalSamples = Math.max(b1.length, Math.max(0, offsetSamples) + b2.length);
  const out = new AudioBuffer({ numberOfChannels: chs, length: totalSamples, sampleRate: sr });
  for (let c = 0; c < chs; c++) {
    const src1 = b1.getChannelData(Math.min(c, b1.numberOfChannels - 1));
    const dst = out.getChannelData(c);
    dst.set(src1, 0);
  }
  const b2Work = rev2 ? reversed(b2) : b2;
  const startDst = Math.max(0, offsetSamples);
  const startSrc = offsetSamples < 0 ? -offsetSamples : 0;
  const copyLen = Math.min(b2Work.length - startSrc, totalSamples - startDst);
  for (let c = 0; c < chs; c++) {
    const src2 = b2Work.getChannelData(Math.min(c, b2Work.numberOfChannels - 1));
    const dst = out.getChannelData(c);
    for (let i = 0; i < copyLen; i++) {
      dst[startDst + i] += src2[startSrc + i] * (vol2 != null ? vol2 : 0.8);
    }
  }
  return out;
}
async function playClipReversed(c, p, btn, prog, time) {
  const ac = audioCtx();
  const base = await decode(c.id);
  const revBuf = reversed(base);
  if (p.revSrc) { try { p.revSrc.stop(); } catch(e){} }
  const src = ac.createBufferSource();
  src.buffer = revBuf;
  src.playbackRate.value = p.rate || 1;
  const gain = ac.createGain();
  gain.gain.value = p.vol != null ? p.vol : 0.8;
  src.connect(gain).connect(ac.destination);
  p.revSrc = src;
  p.revPlaying = true;
  btn.innerHTML = PAUSE;
  const t0 = ac.currentTime;
  const dur = revBuf.duration / (p.rate || 1);
  src.start(0);
  const iv = setInterval(() => {
    if (!p.revPlaying || ac.currentTime >= t0 + dur) {
      clearInterval(iv);
      if (p.revPlaying) {
        p.revPlaying = false;
        btn.innerHTML = PLAY;
        prog.firstChild.style.width = '0%';
        time.textContent = '0:00 / ' + fmt(c.duration);
      }
      return;
    }
    const elap = ac.currentTime - t0;
    prog.firstChild.style.width = (100 * elap / dur) + '%';
    time.textContent = fmt(elap) + ' / ' + fmt(dur);
  }, 50);
  src.onended = () => {
    p.revPlaying = false;
    btn.innerHTML = PLAY;
    clearInterval(iv);
    prog.firstChild.style.width = '0%';
    time.textContent = '0:00 / ' + fmt(c.duration);
  };
}


/* ---------- END-TO-END BUFFER CONCATENATION & SPLICING ---------- */
function concatBuffers(buffers, spliceXfSec = 0.5, volumes = null) {
  if (!buffers || !buffers.length) return null;
  if (buffers.length === 1) return buffers[0];

  const sr = buffers[0].sampleRate;
  const chs = Math.max(...buffers.map(b => b.numberOfChannels));
  const xfSamples = Math.round(Math.max(0, spliceXfSec) * sr);

  let totalLength = 0;
  for (let i = 0; i < buffers.length; i++) {
    totalLength += buffers[i].length;
    if (i > 0) totalLength -= Math.min(xfSamples, Math.min(buffers[i-1].length, buffers[i].length) / 2);
  }

  const out = new AudioBuffer({ numberOfChannels: chs, length: Math.max(1, Math.round(totalLength)), sampleRate: sr });

  let writePos = 0;
  for (let bIdx = 0; bIdx < buffers.length; bIdx++) {
    const curBuf = buffers[bIdx];
    const curVol = (volumes && volumes[bIdx] != null) ? volumes[bIdx] : 1.0;
    const curLen = curBuf.length;

    if (bIdx === 0) {
      for (let c = 0; c < chs; c++) {
        const srcData = curBuf.getChannelData(Math.min(c, curBuf.numberOfChannels - 1));
        const dstData = out.getChannelData(c);
        for (let i = 0; i < curLen; i++) dstData[i] = srcData[i] * curVol;
      }
      writePos = curLen;
    } else {
      const prevLen = buffers[bIdx - 1].length;
      const actualXf = Math.min(xfSamples, Math.floor(curLen / 2), Math.floor(prevLen / 2));
      const overlapStart = writePos - actualXf;

      for (let c = 0; c < chs; c++) {
        const srcData = curBuf.getChannelData(Math.min(c, curBuf.numberOfChannels - 1));
        const dstData = out.getChannelData(c);

        for (let i = 0; i < actualXf; i++) {
          const t = actualXf > 1 ? (i / actualXf) : 0.5;
          const gainIn = Math.sin(t * Math.PI / 2);
          const gainOut = Math.cos(t * Math.PI / 2);
          dstData[overlapStart + i] = dstData[overlapStart + i] * gainOut + srcData[i] * curVol * gainIn;
        }

        for (let i = actualXf; i < curLen; i++) {
          dstData[overlapStart + i] = srcData[i] * curVol;
        }
      }
      writePos = overlapStart + curLen;
    }
  }

  return out;
}

let cutChain = [];
let cutChainXf = 0.5;

async function compileCutChain() {
  if (!cutChain.length) {
    if (ed.clip) {
      try { ed.buf = await decode(ed.clip); } catch(e){}
    } else {
      ed.buf = null;
    }
  } else if (cutChain.length === 1) {
    if (!cutChain[0].buf && cutChain[0].id) {
      try { cutChain[0].buf = await decode(cutChain[0].id); } catch(e){}
    }
    ed.buf = cutChain[0].buf;
    ed.clip = cutChain[0].id;
  } else {
    const bufs = [];
    const vols = [];
    for (const item of cutChain) {
      if (!item.buf && item.id) {
        try { item.buf = await decode(item.id); } catch(e){}
      }
      if (item.buf) {
        bufs.push(item.buf);
        vols.push(item.vol != null ? item.vol : 1.0);
      }
    }
    if (bufs.length) {
      ed.buf = concatBuffers(bufs, cutChainXf != null ? cutChainXf : 0.5, vols);
    }
  }

  if (ed.buf) {
    ed.view = [0, ed.buf.duration];
    ed.sel = [0, ed.buf.duration];
    ed.cursor = 0;
  }
  drawWave();
  syncSel();
  renderCutChainChips();
}

function renderCutChainChips() {
  const box = $('ed-chain-chips');
  const sumEl = $('ed-chain-summary');
  if (!box) return;
  box.textContent = '';

  if (!cutChain.length) {
    if (sumEl) sumEl.textContent = 'Single clip';
    return;
  }

  if (sumEl) sumEl.textContent = 'Sequence: ' + cutChain.length + ' clips (' + (ed.buf ? fmt(ed.buf.duration) : '--') + ')';

  cutChain.forEach((item, idx) => {
    const chip = el('div', 'chip', '<strong>' + (idx + 1) + '.</strong> ' + esc(item.name || item.id) + ' <button type="button" style="background:none; border:0; color:#ef4444; font-weight:bold; cursor:pointer; margin-left:4px;">&times;</button>');
    chip.querySelector('button').onclick = async (e) => {
      e.stopPropagation();
      cutChain.splice(idx, 1);
      await compileCutChain();
    };
    box.appendChild(chip);

    if (idx < cutChain.length - 1) {
      box.appendChild(el('span', '', '➔'));
    }
  });
}

async function appendClipToCutChain(clipId, startNewIfEmpty = false) {
  const meta = getClipOrCutMeta(clipId);
  const name = meta ? meta.title : clipId;

  if (!cutChain.length) {
    if (!startNewIfEmpty) {
      const curId = ed.editing || ed.clip;
      if (curId && ed.buf) {
        const curMeta = getClipOrCutMeta(curId);
        cutChain.push({
          id: curId,
          buf: ed.buf,
          vol: 1.0,
          name: curMeta ? curMeta.title : curId
        });
      }
    }
  }

  edMsg('Loading audio for "' + name + '"...');
  let buf = null;
  try {
    buf = await decode(clipId);
  } catch (err) {
    edMsg('Could not decode clip: ' + (err.message || err));
    return;
  }

  cutChain.push({
    id: clipId,
    buf: buf,
    vol: 1.0,
    name: name
  });

  showTab('cut');
  if ($('ed-mode-chain')) {
    $('ed-mode-chain').setAttribute('aria-pressed', 'true');
    $('ed-mode-layer').setAttribute('aria-pressed', 'false');
    if ($('ed-chain-panel')) $('ed-chain-panel').style.display = 'flex';
    if ($('ed-layer-panel')) $('ed-layer-panel').style.display = 'none';
  }

  await compileCutChain();
  edMsg('Appended "' + name + '" end-to-end (Total: ' + cutChain.length + ' clips, ' + (ed.buf ? fmt(ed.buf.duration) : '') + ').');
}

// Cut Chain panel event wiring
if ($('ed-chain-add-btn')) {
  $('ed-chain-add-btn').onclick = () => {
    openClipPicker(async (clipId) => {
      await appendClipToCutChain(clipId);
    }, 'all');
  };
}

if ($('ed-chain-clear-btn')) {
  $('ed-chain-clear-btn').onclick = async () => {
    cutChain = [];
    await compileCutChain();
    edMsg('Cleared end-to-end chain.');
  };
}

if ($('ed-chain-xf')) {
  $('ed-chain-xf').oninput = async (e) => {
    cutChainXf = clamp(parseFloat(e.target.value) || 0, 0, 5);
    if ($('ed-chain-xf-val')) $('ed-chain-xf-val').textContent = cutChainXf.toFixed(2) + 's';
    if (cutChain.length > 1) {
      await compileCutChain();
    }
  };
}

if ($('ed-mode-chain')) {
  $('ed-mode-chain').onclick = () => {
    $('ed-mode-chain').setAttribute('aria-pressed', 'true');
    $('ed-mode-layer').setAttribute('aria-pressed', 'false');
    if ($('ed-chain-panel')) $('ed-chain-panel').style.display = 'flex';
    if ($('ed-layer-panel')) $('ed-layer-panel').style.display = 'none';
  };
}

if ($('ed-mode-layer')) {
  $('ed-mode-layer').onclick = () => {
    $('ed-mode-chain').setAttribute('aria-pressed', 'false');
    $('ed-mode-layer').setAttribute('aria-pressed', 'true');
    if ($('ed-chain-panel')) $('ed-chain-panel').style.display = 'none';
    if ($('ed-layer-panel')) $('ed-layer-panel').style.display = 'flex';
  };
}

/* ---------- Cut: the waveform editor ---------- */
const ed = { clip: '', buf: null, view: [0, 1], sel: null, cursor: 0, editing: null, play: null, speed: 1, pitch: 0, drag: null, stackClip: '', stackBuf: null, stackVol: 0.8, stackOffset: 0, stackRev: false };
function edMsg(t) { $('ed-msg').textContent = t || ''; }
function fillClipSelect() {
  const s = $('ed-clip'), stk = $('ed-stack-clip');
  for (const cat of DATA.categories) {
    const list = DATA.clips.filter(c => c.category === cat.id).sort((a, b) => a.title.toLowerCase() < b.title.toLowerCase() ? -1 : 1);
    if (!list.length) continue;
    const og = el('optgroup'); og.label = cat.name;
    const og2 = stk ? el('optgroup') : null; if (og2) og2.label = cat.name;
    for (const c of list) {
      const o = el('option', '', esc(c.title) + ' (' + fmt(c.duration) + ')'); o.value = c.id; og.appendChild(o);
      if (og2) { const o2 = el('option', '', esc(c.title) + ' (' + fmt(c.duration) + ')'); o2.value = c.id; og2.appendChild(o2); }
    }
    s.appendChild(og);
    if (stk && og2) stk.appendChild(og2);
  }
  s.onchange = () => { if (s.value) openInEditor(s.value); };
  if (stk) {
    stk.onchange = async () => {
      const sid = stk.value;
      ed.stackClip = sid;
      if (!sid) {
        ed.stackBuf = null;
        drawWave();
        edMsg('Stack layer removed.');
        return;
      }
      edMsg('Loading stack layer ' + (CLIPS[sid] ? CLIPS[sid].title : sid) + '...');
      try {
        ed.stackBuf = await decode(sid);
        drawWave();
        edMsg('Stacked "' + (CLIPS[sid] ? CLIPS[sid].title : sid) + '" on current clip.');
      } catch(e) { edMsg('Could not load stack layer.'); }
    };
    if ($('ed-stack-vol')) $('ed-stack-vol').oninput = () => { ed.stackVol = parseFloat($('ed-stack-vol').value); drawWave(); if (ed.play) edPlay(ed.play.loop); };
    if ($('ed-stack-offset')) $('ed-stack-offset').oninput = () => { ed.stackOffset = parseFloat($('ed-stack-offset').value) || 0; drawWave(); if (ed.play) edPlay(ed.play.loop); };
    if ($('ed-stack-rev')) $('ed-stack-rev').onclick = () => {
      ed.stackRev = !ed.stackRev;
      $('ed-stack-rev').setAttribute('aria-pressed', ed.stackRev);
      drawWave();
      if (ed.play) edPlay(ed.play.loop);
    };
    if ($('ed-stack-clear')) $('ed-stack-clear').onclick = () => {
      ed.stackClip = '';
      ed.stackBuf = null;
      stk.value = '';
      drawWave();
      edMsg('Cleared stack layer.');
      if (ed.play) edPlay(ed.play.loop);
    };
  }
}
async function openInEditor(id, sel, cutId, cursor) {
  showTab('cut'); edStop();
  ed.clip = id; ed.editing = cutId || null; $('ed-clip').value = id;
  ed.buf = null; ed.sel = sel || null; ed.cursor = cursor || 0;
  $('cut-update').hidden = !ed.editing;
  edMsg('Loading ' + (CLIPS[id] ? CLIPS[id].title : id) + '...'); drawWave(); syncSel();
  try {
    const b = await decode(id);
    if (ed.clip !== id) return;
    ed.buf = b; ed.view = sel ? [Math.max(0, sel[0] - (sel[1] - sel[0]) * 0.25), Math.min(b.duration, sel[1] + (sel[1] - sel[0]) * 0.25)] : [0, b.duration];
    edMsg(CLIPS[id].duration > 240 ? 'Long recording: shown at half sample rate.' : '');
  } catch (e) { edMsg(e.message || 'Could not load that clip.'); }
  drawWave(); syncSel();
}
function syncSel() {
  const s = ed.sel;
  $('ed-start').value = s ? s[0].toFixed(2) : ''; $('ed-end').value = s ? s[1].toFixed(2) : '';
  $('ed-len').textContent = s ? 'Selection ' + secs(s[1] - s[0]) : (ed.buf ? 'Cursor ' + secs(ed.cursor) + ' of ' + fmt(ed.buf.duration) : 'No clip');
  const none = !ed.buf;
  ['ed-play', 'ed-zoomout', 'ed-all'].forEach(k => { $(k).disabled = none; });
  ['ed-loop', 'ed-zoomsel', 'ed-find', 'cut-save', 'cut-scene', 'cut-cue'].forEach(k => { $(k).disabled = none || !s; });
  $('cut-update').disabled = none || !s;
}
function waveSize() {
  const cv = $('wave'), dpr = window.devicePixelRatio || 1, w = cv.clientWidth || 600, h = cv.clientHeight || 170;
  if (cv.width !== Math.round(w * dpr) || cv.height !== Math.round(h * dpr)) { cv.width = Math.round(w * dpr); cv.height = Math.round(h * dpr); }
  const g = cv.getContext('2d'); g.setTransform(dpr, 0, 0, dpr, 0, 0); return [g, w, h];
}
function edPos() {
  const p = ed.play; if (!p) return null;
  const e = (audioCtx().currentTime - p.t0) * edT.speed;
  if (e < 0) return p.rev ? p.to : p.from;
  const pos = p.loop ? e % p.len : Math.min(e, p.len);
  return p.rev ? p.to - pos : p.from + pos;
}
function drawWave() {
  if ($('tab-cut').hidden) return;
  const [g, w, h] = waveSize();
  g.clearRect(0, 0, w, h);
  g.fillStyle = css('--panel'); g.fillRect(0, 0, w, h);
  g.font = '12px ' + css('--mono');
  if (!ed.buf) { g.fillStyle = css('--muted'); g.fillText(ed.clip ? 'Loading...' : 'Choose a clip above, or press Cut on any clip in the Library.', 12, h / 2); return; }
  const [v0, v1] = ed.view, b = ed.buf, sr = b.sampleRate, d0 = b.getChannelData(0), d1 = b.numberOfChannels > 1 ? b.getChannelData(1) : d0;
  const tx = t => (t - v0) / (v1 - v0) * w, mid = (h - 18) / 2, amp = mid - 4;
  if (ed.sel) {
    const s0 = ed.sel[0], s1 = ed.sel[1], selDur = Math.max(0.01, s1 - s0);
    const ls = parseFloat($('cut-loop-start') ? $('cut-loop-start').value : 0) || 0;
    const rawLe = parseFloat($('cut-loop-end') ? $('cut-loop-end').value : 0) || 0;
    const le = (rawLe > ls && rawLe <= selDur) ? rawLe : selDur;

    if (ls > 0.01) {
      // Intro shaded region (orange)
      g.fillStyle = 'rgba(240, 173, 78, 0.22)';
      g.fillRect(tx(s0), 0, tx(s0 + ls) - tx(s0), h - 18);

      // Loop start divider line
      g.strokeStyle = '#f0ad4e';
      g.lineWidth = 1.5;
      g.beginPath();
      g.moveTo(tx(s0 + ls), 0);
      g.lineTo(tx(s0 + ls), h - 18);
      g.stroke();
      g.lineWidth = 1.0;

      // Loop shaded region (green)
      g.fillStyle = 'rgba(82, 199, 125, 0.20)';
      g.fillRect(tx(s0 + ls), 0, tx(s0 + le) - tx(s0 + ls), h - 18);

      // Text markers
      g.fillStyle = '#f0ad4e';
      g.fillText('INTRO', tx(s0) + 4, 14);
      g.fillStyle = '#52c77d';
      g.fillText('🔁 LOOP', tx(s0 + ls) + 4, 14);
    } else {
      g.fillStyle = css('--sel');
      g.fillRect(tx(s0), 0, tx(s1) - tx(s0), h - 18);
    }
  }
  const s0 = v0 * sr, spp = (v1 - v0) * sr / w, stride = Math.max(1, Math.floor(spp / 96));
  const LO = new Float32Array(w), HI = new Float32Array(w); let peak = 0;
  for (let x = 0; x < w; x++) {
    const a = Math.max(0, Math.floor(s0 + x * spp)), z = Math.min(b.length, Math.floor(s0 + (x + 1) * spp) + 1);
    let lo = 0, hi = 0;
    for (let i = a; i < z; i += stride) { const v = (d0[i] + d1[i]) * 0.5; if (v < lo) lo = v; if (v > hi) hi = v; }
    LO[x] = lo; HI[x] = hi; peak = Math.max(peak, hi, -lo);
  }
  /* Quiet recordings are drawn taller (up to 20x) so their shape shows; the label says how much. */
  const zoomY = clamp(0.9 / Math.max(peak, 1e-4), 1, 20);
  g.strokeStyle = css('--fg'); g.globalAlpha = 0.85; g.beginPath();
  for (let x = 0; x < w; x++) { g.moveTo(x + 0.5, mid - HI[x] * amp * zoomY); g.lineTo(x + 0.5, mid - LO[x] * amp * zoomY + 0.5); }
  g.stroke(); g.globalAlpha = 1;
  if (zoomY > 1.2) { const lab = 'drawn ' + zoomY.toFixed(1) + 'x taller'; g.fillStyle = css('--muted'); g.fillText(lab, w - g.measureText(lab).width - 8, 14); }
  if (ed.sel) { g.strokeStyle = css('--accent'); g.lineWidth = 2; [ed.sel[0], ed.sel[1]].forEach(t => { g.beginPath(); g.moveTo(tx(t), 0); g.lineTo(tx(t), h - 18); g.stroke(); }); g.lineWidth = 1; }
  const steps = [0.01, 0.02, 0.05, 0.1, 0.2, 0.5, 1, 2, 5, 10, 15, 30, 60, 120, 300], span = v1 - v0;
  const st = steps.find(s => span / s <= 9) || 600;
  g.fillStyle = css('--muted'); g.strokeStyle = css('--line');
  g.beginPath(); g.moveTo(0, h - 18.5); g.lineTo(w, h - 18.5); g.stroke();
  for (let t = Math.ceil(v0 / st) * st; t <= v1; t += st) {
    const x = tx(t); g.beginPath(); g.moveTo(x + 0.5, h - 18); g.lineTo(x + 0.5, h - 13); g.stroke();
    g.fillText(st < 1 ? t.toFixed(st < 0.1 ? 2 : 1) : fmt(t), x + 3, h - 4);
  }
  const ph = ed.play ? edPos() : ed.cursor;
  if (ph != null && ph >= v0 && ph <= v1) { g.strokeStyle = css('--lit'); g.lineWidth = 2; g.beginPath(); g.moveTo(tx(ph), 0); g.lineTo(tx(ph), h - 18); g.stroke(); g.lineWidth = 1; }
  let badgeY = 16;
  if (edT && edT.reverse) {
    g.fillStyle = css('--accent'); g.font = 'bold 11px ' + css('--mono');
    g.fillText('[REVERSED]', 12, badgeY);
    badgeY += 16;
  }
  if (ed.stackBuf && ed.stackClip) {
    g.fillStyle = '#f59e0b'; g.font = 'bold 11px ' + css('--mono');
    const stkTtl = CLIPS[ed.stackClip] ? CLIPS[ed.stackClip].title : ed.stackClip;
    g.fillText('[STACK: ' + stkTtl + ' (' + (ed.stackOffset >= 0 ? '+' : '') + Number(ed.stackOffset).toFixed(2) + 's, ' + Math.round((ed.stackVol || 0.8)*100) + '%)' + (ed.stackRev ? ' REV' : '') + ']', 12, badgeY);
  }
}
function xToT(e) {
  const r = $('wave').getBoundingClientRect(), [v0, v1] = ed.view;
  return clamp(v0 + (e.clientX - r.left) / r.width * (v1 - v0), 0, ed.buf ? ed.buf.duration : 0);
}
(() => {
  const cv = $('wave');
  cv.addEventListener('pointerdown', e => {
    if (!ed.buf) return;
    cv.setPointerCapture(e.pointerId);
    const t = xToT(e), r = cv.getBoundingClientRect(), tol = 6 / r.width * (ed.view[1] - ed.view[0]);
    let edge = null;
    if (ed.sel) { if (Math.abs(t - ed.sel[0]) < tol) edge = 0; else if (Math.abs(t - ed.sel[1]) < tol) edge = 1; }
    ed.drag = { x: e.clientX, t, edge, moved: false };
  });
  cv.addEventListener('pointermove', e => {
    const d = ed.drag; if (!d) return;
    if (Math.abs(e.clientX - d.x) > 3) d.moved = true;
    if (!d.moved) return;
    const t = xToT(e);
    if (d.edge != null) { ed.sel[d.edge] = t; if (ed.sel[0] > ed.sel[1]) { ed.sel.reverse(); d.edge = 1 - d.edge; } }
    else ed.sel = [Math.min(t, d.t), Math.max(t, d.t)];
    syncSel(); drawWave();
  });
  cv.addEventListener('pointerup', () => {
    const d = ed.drag; ed.drag = null; if (!d) return;
    if (!d.moved) { ed.cursor = d.t; if (d.edge == null) ed.sel = null; }
    if (ed.sel && ed.sel[1] - ed.sel[0] < 0.01) ed.sel = null;
    syncSel(); drawWave();
  });
  cv.addEventListener('keydown', e => { if (e.key === ' ') { e.preventDefault(); ed.play ? edStop() : edPlay(false); } });
})();
['ed-start', 'ed-end'].forEach((k, i) => {
  $(k).onchange = () => {
    if (!ed.buf) return;
    const v = clamp(parseFloat($(k).value) || 0, 0, ed.buf.duration);
    const s = ed.sel ? ed.sel.slice() : [ed.cursor, Math.min(ed.buf.duration, ed.cursor + 2)];
    s[i] = v; if (s[1] - s[0] < 0.01) s[1 - i] = clamp(v + (i ? -0.5 : 0.5), 0, ed.buf.duration);
    ed.sel = [Math.min(s[0], s[1]), Math.max(s[0], s[1])]; syncSel(); drawWave();
  };
});
/* The cut's own sound: the same chain a scene track has, heard in Cut and saved with the clip. */
const FXKEYS = ['vol', 'pan', 'speed', 'pitch', 'lowcut', 'highcut', 'q', 'grit', 'verb', 'fadeIn', 'fadeOut'];
function cleanFx(x) {
  const t = newTrack({}, 'events'), o = {};
  x = x || {};
  FXKEYS.forEach(k => { o[k] = x[k] != null && isFinite(+x[k]) ? clamp(+x[k], TLIM[k][0], TLIM[k][1]) : t[k]; });
  o.reverse = !!x.reverse;
  return o;
}
const fxOf = t => { const o = {}; FXKEYS.forEach(k => { o[k] = t[k]; }); o.reverse = !!t.reverse; return o; };
let edT = null;
function resetEdT(fx) { edT = Object.assign(newTrack({}, 'events'), { id: 'ed', __ed: true }, cleanFx(fx)); renderEdFx(); }
function renderEdFx() {
  const box = $('ed-fx'); if (!box) return; box.textContent = '';
  box.append(fieldset('Level', ['vol', 'pan'], edT), fieldset('Speed and pitch', ['speed', 'pitch'], edT),
    fieldset('Timbre', ['lowcut', 'highcut', 'q', 'grit', 'verb'], edT), fieldset('Fades', ['fadeIn', 'fadeOut'], edT));
  $('ed-rev').setAttribute('aria-pressed', !!edT.reverse);
}
async function edGraph(c, isLive) {
  const ok = await ensureWorklet(c);
  const out = c.createGain(); out.connect(c.destination);
  const verb = c.createConvolver(); verb.buffer = impulse(c, scene.space, 7); verb.connect(out);
  const ch = makeChain(c, out, verb, ok && (isLive || edT.pitch !== 0), edT);
  setChain(ch, edT, c, false);
  return { out, ch };
}
/* The piece being heard: the selection, else from the cursor to the end. */
function edPiece(loop) {
  const sel = ed.sel, from = sel ? sel[0] : (ed.cursor >= ed.buf.duration - 0.05 ? 0 : ed.cursor), to = sel ? sel[1] : ed.buf.duration;
  let b = slice(ed.buf, from, to);
  if (ed.stackBuf) {
    b = mixBuffers(b, ed.stackBuf, parseFloat($('ed-stack-offset') ? $('ed-stack-offset').value : 0) || 0, parseFloat($('ed-stack-vol') ? $('ed-stack-vol').value : 0.8) || 0.8, !!ed.stackRev);
  }
  const ls = parseFloat($('cut-loop-start') ? $('cut-loop-start').value : 0) || 0;
  const le = parseFloat($('cut-loop-end') ? $('cut-loop-end').value : 0) || 0;
  const hasIntroLoop = loop && (ls > 0 || (le > 0 && le < b.duration));
  if (loop && !hasIntroLoop) b = loopable(b, parseFloat($('cut-xf').value) || 0);
  if (edT.reverse) b = reversed(b);
  return { b, from, to };
}
function envelope(g, T, len, t) {
  let fi = Math.max(0.004, t.fadeIn), fo = Math.max(0.004, t.fadeOut);
  if (fi + fo > len) { const k = len / (fi + fo); fi *= k; fo *= k; }
  g.gain.setValueAtTime(0, T); g.gain.linearRampToValueAtTime(1, T + fi);
  g.gain.setValueAtTime(1, T + len - fo); g.gain.linearRampToValueAtTime(0, T + len);
}
async function edPlay(loop) {
  edStop(); if (!ed.buf) return;
  loop = !!(loop && ed.sel);
  const c = audioCtx();
  if (c.state === 'suspended') await c.resume();
  const G = await edGraph(c, true), { b, from, to } = edPiece(loop);
  const s = c.createBufferSource(), env = c.createGain();
  s.buffer = b;
  const ls = parseFloat($('cut-loop-start') ? $('cut-loop-start').value : 0) || 0;
  const le = parseFloat($('cut-loop-end') ? $('cut-loop-end').value : 0) || 0;
  const hasIntroLoop = loop && (ls > 0 || (le > 0 && le < b.duration));
  if (hasIntroLoop) {
    s.loop = true;
    s.loopStart = ls;
    s.loopEnd = (le > ls && le <= b.duration) ? le : b.duration;
  } else {
    s.loop = loop;
  }
  s.playbackRate.value = edT.speed;
  s.connect(env).connect(G.ch.input);
  const t0 = c.currentTime + 0.03;
  if (!loop) envelope(env, t0, b.duration / edT.speed, edT);
  s.start(t0);
  const me = ed.play = { s, G, t0, from, to, loop, len: b.duration, rev: !!edT.reverse };
  s.onended = () => { if (ed.play === me) { ed.play = null; setTimeout(() => G.out.disconnect(), 4000); drawWave(); } };
  $('ed-loop').setAttribute('aria-pressed', loop); kick();
}
function edStop() {
  if (ed.play) {
    const p = ed.play; ed.play = null;
    try { p.s.stop(); } catch (e) {}
    p.G.out.gain.setTargetAtTime(0, p.G.out.context.currentTime, 0.03); setTimeout(() => p.G.out.disconnect(), 300);
  }
  $('ed-loop').setAttribute('aria-pressed', 'false'); drawWave();
}
function edApply(key) {
  if (!ed.play) return;
  if (key === 'speed') ed.play.s.playbackRate.setTargetAtTime(edT.speed, ed.play.s.context.currentTime, 0.03);
  setChain(ed.play.G.ch, edT, ed.play.s.context, true);
}
$('ed-rev').onclick = () => { edT.reverse = !edT.reverse; $('ed-rev').setAttribute('aria-pressed', edT.reverse); if (ed.play) edPlay(ed.play.loop); changed(); };
$('ed-reset').onclick = () => { resetEdT(null); if (ed.play) edApply(); changed(); };
/* Renders the selection through its sound settings, reverb tail included. */
async function renderCut() {
  const sr = 44100, { b } = edPiece(false), len = b.duration / edT.speed, tail = edT.verb > 0.01 ? scene.space : 0.02;
  const oc = new OfflineAudioContext(2, Math.ceil((len + tail) * sr), sr), G = await edGraph(oc, false);
  const s = oc.createBufferSource(), env = oc.createGain();
  s.buffer = b; s.playbackRate.value = edT.speed; s.connect(env).connect(G.ch.input);
  envelope(env, 0, len, edT); s.start(0);
  const res = await oc.startRendering(), chs = [res.getChannelData(0).slice(), res.getChannelData(1).slice()];
  let peak = 0; chs.forEach(o => { for (let i = 0; i < o.length; i++) peak = Math.max(peak, Math.abs(o[i])); });
  return { chs, sr, k: peak > 0.98 ? 0.98 / peak : 1 };
}
/* ---------- export formats: WAV, or MP3 through lamejs (loaded from cdnjs on first use) ---------- */
const FORMATS = [['wav', 'WAV (lossless, loops cleanly)'], ['mp3-320', 'MP3 320 kbps'], ['mp3-192', 'MP3 192 kbps'], ['mp3-128', 'MP3 128 kbps']];
const LS_FMT = 'hyperjungle-sound-board-format';
let fmtPref = 'wav';
try { const v = localStorage.getItem(LS_FMT); if (FORMATS.some(f => f[0] === v)) fmtPref = v; } catch (e) {}
['cut-fmt', 'sc-fmt'].forEach(id => {
  const s = $(id);
  FORMATS.forEach(([v, l]) => { const o = el('option', '', esc(l)); o.value = v; s.appendChild(o); });
  s.value = fmtPref;
  s.onchange = () => { fmtPref = s.value; ['cut-fmt', 'sc-fmt'].forEach(x => { $(x).value = fmtPref; }); try { localStorage.setItem(LS_FMT, fmtPref); } catch (e) {} };
});
let lamePromise = null;
function loadLame() {
  if (window.lamejs) return Promise.resolve(window.lamejs);
  if (!lamePromise) lamePromise = new Promise((res, rej) => {
    const s = document.createElement('script');
    s.src = 'https://cdnjs.cloudflare.com/ajax/libs/lamejs/1.2.1/lame.min.js';
    s.onload = () => window.lamejs ? res(window.lamejs) : rej(new Error('the MP3 encoder did not load'));
    s.onerror = () => { lamePromise = null; rej(new Error('the MP3 encoder could not be downloaded')); };
    document.head.appendChild(s);
  });
  return lamePromise;
}
async function mp3(chs, sr, k, kbps, onProgress) {
  const lame = await loadLame(), enc = new lame.Mp3Encoder(2, sr, kbps), n = chs[0].length, out = [], B = 1152;
  const toI16 = (src, a, z) => { const o = new Int16Array(z - a); for (let i = a; i < z; i++) { const s = Math.max(-1, Math.min(1, src[i] * k)); o[i - a] = s < 0 ? s * 0x8000 : s * 0x7fff; } return o; };
  for (let i = 0, f = 0; i < n; i += B, f++) {
    const z = Math.min(n, i + B), buf = enc.encodeBuffer(toI16(chs[0], i, z), toI16(chs[1], i, z));
    if (buf.length) out.push(new Uint8Array(buf.buffer, buf.byteOffset, buf.length).slice());
    if (f % 400 === 399) { if (onProgress) onProgress(i / n); await new Promise(r => setTimeout(r, 0)); }
  }
  const end = enc.flush(); if (end.length) out.push(new Uint8Array(end.buffer, end.byteOffset, end.length).slice());
  const data = new Uint8Array(out.reduce((a, b) => a + b.length, 0)); let o = 0; for (const b of out) { data.set(b, o); o += b.length; }
  return data;
}
/* One audio file in the chosen format: {data, ext, label}. */
async function encodeAs(fmt, chs, sr, k, onProgress) {
  if (fmt.startsWith('mp3')) return { data: await mp3(chs, sr, k, +fmt.split('-')[1], onProgress), ext: 'mp3', label: 'MP3 ' + fmt.split('-')[1] + ' kbps' };
  return { data: wav(chs, sr, k), ext: 'wav', label: 'WAV' };
}
const MP3_LOOP_NOTE = ' MP3 pads a few milliseconds of silence at each end, so it will not loop seamlessly: use WAV for loops.';
$('cut-wav').onclick = async () => {
  if (!ed.buf || !ed.sel) return;
  if (!downloadsApi) { edMsg('Saving files is not available in this view.'); return; }
  const cut = cutFromEditor(), name = slug(cut.name), fmt = $('cut-fmt').value;
  edMsg('Rendering the cut...');
  try {
    const { chs, sr, k } = await renderCut(), c = CLIPS[cut.clip];
    if (fmt !== 'wav') edMsg('Encoding MP3...');
    const f = await encodeAs(fmt, chs, sr, k, p => edMsg('Encoding MP3... ' + Math.round(p * 100) + '%'));
    const txt = 'Cut "' + cut.name + '" from "' + c.title + '" by ' + c.user + ' (' + c.lic + ') ' + c.page + ', ' + cut.start + ' to ' + cut.end + ' s\n' +
      'Sound: ' + JSON.stringify(cut.fx) + '\n' + (/BY/.test(c.lic) ? 'Credit the recordist wherever this sound is used.\n' : '') + (/NC/.test(c.lic) ? 'Non-commercial license: not for anything sold.\n' : '');
    await downloadsApi.save({ filename: name + '.zip', data: zip([{ name: name + '.' + f.ext, data: f.data }, { name: name + '-credits.txt', data: new TextEncoder().encode(txt) }]) });
    edMsg('Saved ' + name + '.zip (' + f.label + ' and a credits file).' + (f.ext === 'mp3' && cut.xf > 0 ? MP3_LOOP_NOTE : ''));
  } catch (e) { edMsg(e && e.code === 'declined' ? 'Not saved.' : 'Could not save the cut (' + ((e && (e.code || e.message)) || 'error') + ').'); }
};
$('ed-play').onclick = () => edPlay(false);
$('ed-loop').onclick = () => { if (ed.play && ed.play.loop) edStop(); else edPlay(true); };
$('ed-stop').onclick = edStop;
$('ed-zoomsel').onclick = () => { if (ed.sel) { const pad = (ed.sel[1] - ed.sel[0]) * 0.1; ed.view = [Math.max(0, ed.sel[0] - pad), Math.min(ed.buf.duration, ed.sel[1] + pad)]; drawWave(); } };
$('ed-zoomout').onclick = () => {
  if (!ed.buf) return; const [a, b] = ed.view, c = (a + b) / 2, half = Math.min(ed.buf.duration, (b - a) * 2) / 2;
  let v0 = c - half, v1 = c + half; if (v0 < 0) { v1 -= v0; v0 = 0; } if (v1 > ed.buf.duration) { v0 -= v1 - ed.buf.duration; v1 = ed.buf.duration; }
  ed.view = [Math.max(0, v0), v1]; drawWave();
};
$('ed-all').onclick = () => { if (ed.buf) { ed.view = [0, ed.buf.duration]; drawWave(); } };

/* Loop finder: slides the end of the selection to where the sound best matches its start, then snaps both edges to zero crossings. */
function zeroSnap(d, i) {
  const R = 400;
  for (let k = 0; k < R; k++) {
    for (const j of [i + k, i - k]) if (j > 0 && j < d.length && (d[j - 1] <= 0) !== (d[j] <= 0)) return j;
  }
  return i;
}
$('ed-find').onclick = () => {
  if (!ed.buf || !ed.sel) return;
  const b = ed.buf, sr = b.sampleRate, d0 = b.getChannelData(0), d1 = b.numberOfChannels > 1 ? b.getChannelData(1) : d0;
  const len = ed.sel[1] - ed.sel[0];
  if (len < 0.2) { edMsg('Select at least 0.2 s to find loop points.'); return; }
  const A = Math.round(ed.sel[0] * sr), B = Math.round(ed.sel[1] * sr);
  const W = Math.round(Math.min(0.08, len / 6) * sr), R = Math.round(Math.min(0.5, len / 4) * sr), step = Math.max(1, Math.round(sr / 6000));
  const mono = i => d0[i] + d1[i];
  let best = B, bs = -2;
  for (let e = Math.max(A + 2 * W, B - R); e <= Math.min(b.length - W - 1, B + R); e += step) {
    let s = 0, ea = 0, eb = 0;
    for (let i = 0; i < W; i += 2) { const x = mono(A + i), y = mono(e + i); s += x * y; ea += x * x; eb += y * y; }
    const c = s / Math.sqrt(ea * eb + 1e-12); if (c > bs) { bs = c; best = e; }
  }
  const a2 = zeroSnap(d0, A), b2 = zeroSnap(d0, best);
  ed.sel = [a2 / sr, b2 / sr];
  if (!(parseFloat($('cut-xf').value) > 0)) $('cut-xf').value = Math.min(1, Math.round((ed.sel[1] - ed.sel[0]) / 8 * 20) / 20).toFixed(2);
  syncSel(); drawWave();
  edMsg('Loop match ' + Math.round(Math.max(0, bs) * 100) + '%' + (bs > 0.8 ? ': should repeat cleanly.' : bs > 0.5 ? ': close; the crossfade will smooth it.' : ': weak; try a longer or steadier passage.') + ' Press Loop selection to hear it.');
  if (ed.play && ed.play.loop) edPlay(true);
};

/* Cut clips: the shared list (db) plus ones kept on this device. */
let sharedCuts = [], localCuts = [], dbApi = null, me = null, isOwner = false;
function cutFromEditor() {
  const isChain = cutChain && cutChain.length > 1;
  const clipMeta = getClipOrCutMeta(ed.clip);
  const defName = isChain
    ? ('Chain (' + cutChain.length + ' clips) ' + fmt(ed.sel[0]) + '-' + fmt(ed.sel[1]))
    : ((clipMeta ? clipMeta.title : (CLIPS[ed.clip] ? CLIPS[ed.clip].title : 'Cut')) + ' ' + fmt(ed.sel[0]) + '-' + fmt(ed.sel[1]));
  const name = $('cut-name').value.trim() || defName;
  const loopStartVal = parseFloat($('cut-loop-start') ? $('cut-loop-start').value : 0) || 0;
  const loopEndVal = parseFloat($('cut-loop-end') ? $('cut-loop-end').value : 0) || 0;
  return {
    name: name.slice(0, 60),
    clip: ed.clip || (cutChain && cutChain[0] ? cutChain[0].id : ''),
    start: Math.round(ed.sel[0] * 1000) / 1000,
    end: Math.round(ed.sel[1] * 1000) / 1000,
    xf: clamp(parseFloat($('cut-xf').value) || 0, 0, 5),
    loopStart: loopStartVal > 0 ? Math.round(loopStartVal * 1000) / 1000 : 0,
    loopEnd: loopEndVal > 0 ? Math.round(loopEndVal * 1000) / 1000 : 0,
    fx: fxOf(edT),
    chain: isChain ? cutChain.map(c => ({ id: c.id, vol: c.vol != null ? c.vol : 1.0, name: c.name || c.id })) : null,
    chainXf: isChain ? cutChainXf : null
  };
}
function trackFromCut(cut) {
  const t = addTrack({ clip: cut.clip, start: cut.start, end: cut.end, name: cut.name }, cut.end - cut.start > 20 ? 'bed' : 'events');
  if (cut.xf > 0) t.loopXf = cut.xf;
  if (cut.fx) Object.assign(t, cleanFx(cut.fx));
  return t;
}
async function saveCut(update) {
  if (!ed.buf || !ed.sel) return;
  const cut = cutFromEditor();
  if (update && ed.editing) {
    const loc = localCuts.find(x => x.id === ed.editing);
    if (loc) { Object.assign(loc, cut); persistLocal(); renderCuts(); edMsg('Updated "' + cut.name + '" on this device.'); return; }
    if (dbApi) {
      try { await dbApi.collection('cuts').doc(ed.editing).set({ ...cut, by: me, at: Date.now() }); edMsg('Updated "' + cut.name + '".'); return; }
      catch (e) { edMsg('Could not update the shared clip (' + ((e && e.code) || 'error') + '). Saved a copy on this device.'); }
    }
  }
  if (dbApi && !update) {
    try { const ref = await dbApi.collection('cuts').add({ ...cut, by: me, at: Date.now() }); ed.editing = ref.id; $('cut-update').hidden = false; edMsg('Saved "' + cut.name + '". Everyone on this page can use it.'); return; }
    catch (e) { /* falls through to a local copy */ }
  }
  const id = 'local-' + uid(); localCuts.unshift({ id, ...cut, at: Date.now() }); persistLocal(); renderCuts();
  ed.editing = id; $('cut-update').hidden = false;
  edMsg('Saved "' + cut.name + '" on this device' + (dbApi ? ' (only editors of this page can share clips).' : '.'));
}

function updateCutLoopSummary() {
  const sumEl = $('cut-loop-summary');
  if (!sumEl) return;
  const selDur = ed.sel ? Math.max(0.01, ed.sel[1] - ed.sel[0]) : (ed.buf ? ed.buf.duration : 0);
  const ls = parseFloat($('cut-loop-start') ? $('cut-loop-start').value : 0) || 0;
  const rawLe = parseFloat($('cut-loop-end') ? $('cut-loop-end').value : 0) || 0;
  const le = (rawLe > ls && rawLe <= selDur) ? rawLe : selDur;

  if (ls > 0.01) {
    const loopSpan = Math.max(0, le - ls);
    sumEl.innerHTML = '<span style="color:#f0ad4e;"><strong>Intro:</strong> 0.00s&ndash;' + ls.toFixed(2) + 's</span> &bull; <span style="color:#52c77d;"><strong>Loop:</strong> ' + ls.toFixed(2) + 's&ndash;' + le.toFixed(2) + 's (' + loopSpan.toFixed(2) + 's)</span>';
  } else if (rawLe > 0.01 && rawLe < selDur - 0.01) {
    sumEl.innerHTML = '<span style="color:#52c77d;"><strong>Loop:</strong> 0.00s&ndash;' + le.toFixed(2) + 's</span>';
  } else {
    sumEl.textContent = 'No intro (loops entire ' + (selDur ? selDur.toFixed(2) + 's' : 'cut') + ')';
  }
}

if ($('cut-loop-start')) $('cut-loop-start').oninput = () => { updateCutLoopSummary(); drawWave(); };
if ($('cut-loop-end')) $('cut-loop-end').oninput = () => { updateCutLoopSummary(); drawWave(); };

if ($('cut-set-loop-start-cursor')) $('cut-set-loop-start-cursor').onclick = () => {
  if (!ed.sel) return;
  const rel = Math.max(0, Math.min(ed.sel[1] - ed.sel[0] - 0.1, ed.cursor - ed.sel[0]));
  $('cut-loop-start').value = rel.toFixed(2);
  updateCutLoopSummary();
  drawWave();
};

if ($('cut-set-loop-end-cursor')) $('cut-set-loop-end-cursor').onclick = () => {
  if (!ed.sel) return;
  const ls = parseFloat($('cut-loop-start').value) || 0;
  const rel = Math.max(ls + 0.1, Math.min(ed.sel[1] - ed.sel[0], ed.cursor - ed.sel[0]));
  $('cut-loop-end').value = rel.toFixed(2);
  updateCutLoopSummary();
  drawWave();
};

if ($('cut-clear-loop-points')) $('cut-clear-loop-points').onclick = () => {
  $('cut-loop-start').value = '0';
  $('cut-loop-end').value = '';
  updateCutLoopSummary();
  drawWave();
};

$('cut-save').onclick = () => saveCut(false);
$('cut-update').onclick = () => saveCut(true);
$('cut-scene').onclick = () => {
  if (!ed.buf || !ed.sel) return;
  const cut = cutFromEditor();
  trackFromCut(cut);
  renderTracks(); changed(); edMsg('Added "' + cut.name + '" to the scene, with its sound settings.');
};
let savedNote = 'Loading saved work...';
function renderCuts() {
  ['cut-list', 'lib-cuts'].forEach(id => renderCutsInto($(id)));
  updateSavedCount();
  if (typeof registerAllCutsToClips === 'function') registerAllCutsToClips();
  try {
    if (typeof renderSoundtrackEditor === 'function' && typeof currentSoundtrack !== 'undefined' && currentSoundtrack) {
      renderSoundtrackEditor();
    }
  } catch(e) {}
}
let savedCutsGroupBy = localStorage.getItem('krator_saved_cuts_groupby') || 'biome';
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

  const makeCutLi = (c) => {
    const src = CLIPS[c.clip] || getClipOrCutMeta(c.clip) || (c.chain ? { title: c.name } : null), li = el('li');
    li.appendChild(el('strong', '', esc(c.name)));
    const loopLabel = c.loopStart > 0 ? (' &middot; 🔁 intro ' + c.loopStart + 's / loop') : '';
    li.appendChild(el('span', '', esc(src ? src.title : 'clip not on this page') + ' &middot; ' + secs(c.end - c.start) + (c.xf ? ' &middot; loop ' + c.xf + ' s' : '') + loopLabel + (c.local ? ' &middot; this device' : '')));
    if (!c.local && me && c.by === me) li.appendChild(el('span', 'mine', 'yours'));
    const bt = (label, fn) => { const b = el('button', 'btn mini', esc(label)); b.type = 'button'; b.onclick = fn; b.disabled = !src; li.appendChild(b); return b; };
    bt('Edit', () => {
      openInEditor(c.clip, [c.start, c.end], c.id);
      $('cut-name').value = c.name;
      $('cut-xf').value = c.xf || 0;
      if ($('cut-loop-start')) $('cut-loop-start').value = c.loopStart || 0;
      if ($('cut-loop-end')) $('cut-loop-end').value = c.loopEnd || '';
      if (typeof updateCutLoopSummary === 'function') updateCutLoopSummary();
      resetEdT(c.fx);
    });
    bt('+ Scene', () => { trackFromCut(c); renderTracks(); changed(); edMsg('Added "' + c.name + '" to the scene.'); });
    bt('+ Soundtrack', (e) => {
      e.stopPropagation();
      const parent = CLIPS[c.clip] || {};
      const cutMeta = {
        id: c.id,
        title: c.name || 'Saved Cut',
        category: parent.category || 'amb.bed',
        duration: Math.max(0.1, (c.end || 0) - (c.start || 0)),
        isCut: true
      };
      if (typeof openSoundtrackAddMenu === 'function') openSoundtrackAddMenu(cutMeta, e.currentTarget);
    });
    const stkBtn = el('button', 'btn mini', '+ Stack');
    stkBtn.type = 'button';
    stkBtn.title = 'Stack or append end-to-end in Cut';
    stkBtn.onclick = (e) => {
      e.stopPropagation();
      document.querySelectorAll('.stk-menu').forEach(m => m.remove());
      const menu = el('div', 'stk-menu');
      const rect = stkBtn.getBoundingClientRect();
      menu.style.top = (window.scrollY + rect.bottom + 4) + 'px';
      menu.style.left = Math.max(10, window.scrollX + rect.left - 40) + 'px';

      const items = [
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
      ];

      items.forEach(([label, fn]) => {
        const item = el('button', 'stk-menu-item', label);
        item.type = 'button';
        item.onclick = async () => {
          menu.remove();
          await fn();
        };
        menu.appendChild(item);
      });

      document.body.appendChild(menu);
      const closeMenu = (ev) => {
        if (!menu.contains(ev.target) && ev.target !== stkBtn) {
          menu.remove();
          document.removeEventListener('click', closeMenu);
        }
      };
      setTimeout(() => document.addEventListener('click', closeMenu), 10);
    };
    li.appendChild(stkBtn);
    if (c.local || (me && c.by === me) || isOwner) {
      const del = bt('Delete', async () => {
        if (del.dataset.armed !== '1') { del.dataset.armed = '1'; del.textContent = c.local ? 'Delete?' : 'Delete for everyone?'; return; }
        if (c.local) { localCuts = localCuts.filter(x => x.id !== c.id); persistLocal(); renderCuts(); }
        else { try { await dbApi.collection('cuts').doc(c.id).delete(); } catch (e) { edMsg('Could not delete that clip (' + ((e && e.code) || 'error') + ').'); } }
      });
      del.disabled = false;
    }
    return li;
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
}
/* Saved scenes, drawn in the Library and in Scene. */
let savedScenes = null, scenesError = null;
function renderScenes() {
  ['sc-list', 'lib-scenes'].forEach(id => renderScenesInto($(id)));
  updateSavedCount();
  if (typeof syncSavedScenesDropdown === 'function') syncSavedScenesDropdown();
}
function renderScenesInto(list) {
  list.textContent = '';
  if (scenesError) { list.appendChild(el('li', '', '<span>Saved scenes could not load (' + esc(scenesError) + ').</span>')); return; }
  if (!dbApi || !savedScenes) { list.appendChild(el('li', '', '<span>' + esc(savedNote) + '</span>')); return; }
  if (!savedScenes.length) { list.appendChild(el('li', '', '<span>No saved scenes yet. In Scene, name the scene and press Save scene.</span>')); return; }
  for (const { id, m } of savedScenes) {
    const li = el('li');
    li.appendChild(el('strong', '', esc(m.name || 'Untitled scene')));
    li.appendChild(el('span', '', m.tracks.length + ' tracks &middot; ' + (+m.length || 0) + ' s' + (m.seamless ? ' &middot; loop' : '')));
    if (me && m.by === me) li.appendChild(el('span', 'mine', 'yours'));
    const load = el('button', 'btn mini', 'Load'); load.type = 'button';
    load.onclick = () => { stopScene(); scene = cleanScene(m); sceneDoc = m.by === me || isOwner ? id : null; syncSceneFields(); renderTracks(); changed(); showTab('scene'); smsg('Loaded "' + (scene.name || 'Untitled scene') + '".'); };
    li.appendChild(load);
    if ((me && m.by === me) || isOwner) {
      const del = el('button', 'btn mini', 'Delete'); del.type = 'button';
      del.onclick = async () => {
        if (del.dataset.armed !== '1') { del.dataset.armed = '1'; del.textContent = 'Delete for everyone?'; return; }
        try { await dbApi.collection('scenes').doc(id).delete(); if (sceneDoc === id) sceneDoc = null; } catch (e) { smsg('Could not delete that scene (' + ((e && e.code) || 'error') + ').'); }
      };
      li.appendChild(del);
    }
    list.appendChild(li);
  }
}
function updateSavedCount() {
  const n = (savedScenes ? savedScenes.length : 0), k = localCuts.length + sharedCuts.length;
  $('saved-count').textContent = n + (n === 1 ? ' scene' : ' scenes') + ', ' + k + (k === 1 ? ' cut clip' : ' cut clips');
}

/* ---------- Scene: tracks, engine, render ---------- */
const TLIM = { vol: [0, 1.5], pan: [-1, 1], speed: [0.25, 2], pitch: [-24, 24], lowcut: [20, 5000], highcut: [200, 20000], q: [0, 20],
  grit: [0, 1], verb: [0, 1], start: [0, 300], dur: [0, 300], loopXf: [0, 5], first: [0, 300], every: [0.2, 300], jitter: [0, 120],
  chance: [0, 100], maxLen: [0, 120], fadeIn: [0, 30], fadeOut: [0, 30], rPitch: [0, 24], rVol: [0, 1], rPan: [0, 1] };
function newTrack(src, mode) {
  return { id: uid(), src, mode, mute: false, solo: false, reverse: false, biome: 'hyperjungle', hourCurve: null, weatherCurve: null, vol: 0.8, pan: 0, speed: 1, pitch: 0,
    lowcut: 20, highcut: 20000, q: 0, grit: 0, verb: 0.15, start: 0, dur: 0, loopXf: 1, first: 0, every: 8, jitter: 4, chance: 100,
    maxLen: 0, fadeIn: mode === 'bed' ? 2 : 0.02, fadeOut: mode === 'bed' ? 2 : 0.3, rPitch: 0, rVol: 0, rPan: 0 };
}
/* Saved work from the sound board names clips by their old ids (bare Freesound numbers): read them as the catalogue's. */
const clipId = id => { id = String(id || '').slice(0, 80); return CLIPS[id] ? id : (DATA.legacy[id] || id); };
function cleanSrc(s) { s = s || {}; return { clip: clipId(s.clip), start: clamp(+s.start || 0, 0, 7200), end: clamp(+s.end || 0, 0, 7200), name: String(s.name || '').slice(0, 80) }; }
function cleanTrack(x) {
  x = x || {};
  const t = newTrack(cleanSrc(x.src), x.mode === 'bed' ? 'bed' : 'events');
  for (const k in TLIM) if (x[k] != null && isFinite(+x[k])) t[k] = clamp(+x[k], TLIM[k][0], TLIM[k][1]);
  t.mute = !!x.mute; t.solo = !!x.solo; t.reverse = !!x.reverse;
  t.biome = String(x.biome || 'hyperjungle').toLowerCase().trim().replace(/[^a-z0-9_-]/g, '-').slice(0, 40) || 'hyperjungle';
  if (Array.isArray(x.hourCurve)) t.hourCurve = JSON.parse(JSON.stringify(x.hourCurve));
  if (x.weatherCurve && typeof x.weatherCurve === 'object') t.weatherCurve = JSON.parse(JSON.stringify(x.weatherCurve));
  if (typeof x.id === 'string' && /^[a-z0-9_-]{1,32}$/.test(x.id)) t.id = x.id;
  return t;
}
const SDEF = { name: '', length: 60, seamless: true, xf: 3, fadeIn: 2, fadeOut: 3, space: 2, master: 0.9, seed: 1, normalize: true, tracks: [] };
function cleanScene(x) {
  x = x || {};
  const s = { ...SDEF, tracks: [] };
  s.name = String(x.name || '').slice(0, 80);
  const num = (k, lo, hi) => { if (x[k] != null && isFinite(+x[k])) s[k] = clamp(+x[k], lo, hi); };
  num('length', 2, 300); num('xf', 0.2, 10); num('fadeIn', 0, 30); num('fadeOut', 0, 30); num('space', 0.2, 8); num('master', 0, 1.5); num('seed', 0, 999999);
  s.seed = Math.round(s.seed);
  if (x.seamless != null) s.seamless = !!x.seamless;
  if (x.normalize != null) s.normalize = !!x.normalize;
  if (Array.isArray(x.tracks)) s.tracks = x.tracks.slice(0, 24).map(cleanTrack);
  return s;
}
let scene = cleanScene({}), sceneDoc = null;
function addTrack(src, mode) { const t = newTrack(cleanSrc(src), mode); scene.tracks.push(t); return t; }
const isActive = t => t.__ed ? true : scene.tracks.some(x => x.solo) ? t.solo : !t.mute;
function smsg(t) { $('sc-msg').textContent = t || ''; }

/* scene settings fields */
const SFIELDS = [['sc-name', 'name', 'text'], ['sc-len', 'length', 2, 300], ['sc-xf', 'xf', 0.2, 10], ['sc-fin', 'fadeIn', 0, 30], ['sc-fout', 'fadeOut', 0, 30],
  ['sc-space', 'space', 0.2, 8], ['sc-master', 'master', 0, 1.5], ['sc-seed', 'seed', 0, 999999]];
function syncSceneFields() {
  SFIELDS.forEach(([id, k]) => { $(id).value = scene[k]; });
  $('sc-seamless').checked = scene.seamless; $('sc-norm').checked = scene.normalize;
  $('sc-fin').disabled = $('sc-fout').disabled = scene.seamless; $('sc-xf').disabled = !scene.seamless;
}
SFIELDS.forEach(([id, k, lo, hi]) => {
  $(id).onchange = () => {
    if (lo === 'text') scene[k] = $(id).value.slice(0, 80);
    else { scene[k] = clamp(parseFloat($(id).value) || 0, lo, hi); if (k === 'seed') scene[k] = Math.round(scene[k]); $(id).value = scene[k]; }
    if (live && k === 'master') live.master.gain.setTargetAtTime(scene.master, live.c.currentTime, 0.05);
    if (live && (k === 'space' || k === 'seed')) restartSoon();
    changed();
  };
});
$('sc-seamless').onchange = () => { scene.seamless = $('sc-seamless').checked; syncSceneFields(); changed(); };
$('sc-norm').onchange = () => { scene.normalize = $('sc-norm').checked; changed(); };
$('sc-reroll').onclick = () => { scene.seed = Math.floor(Math.random() * 999999); $('sc-seed').value = scene.seed; if (live) restartSoon(); changed(); };

/* Where each track's calls land: a fixed random sequence per seed and track, so the timeline, live play and the render agree. */
const planCache = new Map();
function planFor(t, horizon) {
  const key = [scene.seed, t.id, t.first, t.every, t.jitter, t.chance, t.rPitch, t.rVol, t.rPan, horizon].join('|');
  if (planCache.has(key)) return planCache.get(key);
  const r = mulberry32((scene.seed * 2654435761) ^ hashStr(t.id)), out = [];
  let at = t.first;
  while (at < horizon && out.length < 5000) {
    const c = r(), p = r() * 2 - 1, v = r(), pn = r() * 2 - 1, j = r() * 2 - 1;
    if (c * 100 < t.chance) out.push({ at, det: p * t.rPitch * 100, vol: 1 - v * t.rVol, pan: pn * t.rPan });
    at += Math.max(0.2, t.every + j * t.jitter);
  }
  planCache.set(key, out);
  if (planCache.size > 200) planCache.delete(planCache.keys().next().value);
  return out;
}
function impulse(c, secsLen, seed) {
  const sr = c.sampleRate, n = Math.max(64, Math.round(secsLen * sr)), b = c.createBuffer(2, n, sr), r = mulberry32(seed ^ 0x9e3779b9);
  for (let ch = 0; ch < 2; ch++) { const d = b.getChannelData(ch); for (let i = 0; i < n; i++) d[i] = (r() * 2 - 1) * Math.pow(1 - i / n, 3); }
  return b;
}
const gritCache = {};
function gritCurve(g) {
  if (g <= 0.001) return null;
  const k = Math.round(g * 100); if (gritCache[k]) return gritCache[k];
  const n = 2048, cv = new Float32Array(n), a = 1 + g * 40;
  for (let i = 0; i < n; i++) { const x = i / (n - 1) * 2 - 1; cv[i] = Math.tanh(a * x) / Math.tanh(a); }
  return (gritCache[k] = cv);
}
function makeChain(c, master, verb, withShift, t) {
  const input = c.createGain(), sh = withShift ? makeShifter(c, t.pitch) : null;
  const hp = c.createBiquadFilter(), lp = c.createBiquadFilter(), ws = c.createWaveShaper(), pan = c.createStereoPanner(), vol = c.createGain(), send = c.createGain();
  hp.type = 'highpass'; lp.type = 'lowpass'; ws.oversample = '2x';
  (sh ? input.connect(sh) : input).connect(hp).connect(lp).connect(ws).connect(pan).connect(vol).connect(master);
  vol.connect(send).connect(verb);
  return { input, sh, hp, lp, ws, pan, vol, send, bed: null };
}
function getAreaWeight(areaName) {
  areaName = (areaName || 'all').toLowerCase();
  if (areaName === 'all' || areaName === 'both') return 1.0;
  const s = $('sc-area-weight-' + areaName);
  if (s) return +s.value || 0;
  const blendEl = $('sc-biome-blend');
  if (blendEl) {
    const blend = +blendEl.value || 0;
    if (areaName === 'hyperjungle') return 1.0 - blend;
    if (areaName === 'savannah') return blend;
  }
  return 1.0;
}
function calcTrackGain(t) {
  if (!isActive(t)) return 0;
  let baseVol = t.vol / (1 + (t.grit || 0) * 1.5);
  if (t.__ed) return baseVol;
  const hour = +($('sc-hour') ? $('sc-hour').value : 12);
  const rain = +($('sc-rain') ? $('sc-rain').value : 0);
  const wind = +($('sc-wind') ? $('sc-wind').value : 0.5);
  const fog = +($('sc-fog') ? $('sc-fog').value : 0);

  let bWeight = 1.0;
  const b = (t.biome || 'all').toLowerCase();
  if (b !== 'all' && b !== 'both') {
    bWeight = getAreaWeight(b);
  }

  let hWeight = 1.0;
  if (t.hourCurve && window.KSOUNDSCAPE) {
    hWeight = window.KSOUNDSCAPE.evalHour(t.hourCurve, hour);
  }

  let wWeight = 1.0;
  if (t.weatherCurve && window.KSOUNDSCAPE) {
    wWeight = window.KSOUNDSCAPE.evalWeather(t.weatherCurve, { rain, wind, fog });
  }

  return baseVol * bWeight * hWeight * wWeight;
}
function setChain(ch, t, c, isLive) {
  const set = (p, v) => { if (isLive) p.setTargetAtTime(v, c.currentTime, 0.03); else p.value = v; };
  set(ch.vol.gain, calcTrackGain(t));
  set(ch.pan.pan, t.pan); set(ch.hp.frequency, t.lowcut); set(ch.lp.frequency, t.highcut);
  ch.hp.Q.value = t.q; ch.lp.Q.value = t.q; set(ch.send.gain, t.verb);
  ch.ws.curve = gritCurve(t.grit);
  if (ch.sh) ch.sh.parameters.get('ratio').value = st2r(t.pitch);
  if (ch.bed) set(ch.bed.playbackRate, t.speed);
}
async function buildGraph(c, isLive) {
  const ok = await ensureWorklet(c);
  const out = c.createGain(); out.connect(c.destination);
  const lim = c.createDynamicsCompressor();
  lim.threshold.value = -3; lim.knee.value = 6; lim.ratio.value = 12; lim.attack.value = 0.003; lim.release.value = 0.2;
  const master = c.createGain(); master.gain.value = scene.master; master.connect(lim).connect(out);
  const verb = c.createConvolver(); verb.buffer = impulse(c, scene.space, scene.seed); verb.connect(master);
  const G = { c, out, master, verb, tracks: [], isLive, seamless: !isLive && scene.seamless, errors: [], srcs: [] };
  for (const t of scene.tracks) {
    let buf;
    try { buf = await trackBuffer(t.src, { xf: t.mode === 'bed' ? t.loopXf : 0, rev: t.reverse }); }
    catch (e) { G.errors.push(t.src.name || t.src.clip); continue; }
    const ch = makeChain(c, master, verb, ok && (isLive || t.pitch !== 0), t);
    setChain(ch, t, c, false);
    G.tracks.push({ t, buf, ch, bedStarted: false });
  }
  return G;
}
function startBed(G, tr, t0, from) {
  const t = tr.t, b = tr.buf, c = G.c;
  const start = t.start, end = t.dur > 0 ? t.start + t.dur : Infinity;
  if (end <= from) { tr.bedStarted = true; return; }
  const begin = Math.max(start, from), s = c.createBufferSource(), g = c.createGain();
  s.buffer = b; s.loop = true; s.playbackRate.value = t.speed;
  s.connect(g).connect(tr.ch.input);
  const T = t0 + begin, offset = ((begin - start) * t.speed) % b.duration;
  let fi = (G.seamless && start === 0) ? 0 : (from <= start ? t.fadeIn : 0), fo = end < Infinity ? (t.fadeOut || 0.004) : 0;
  if (end < Infinity && fi + fo > t.dur) { const k = t.dur / (fi + fo); fi *= k; fo *= k; }
  if (fi > 0) { g.gain.setValueAtTime(0, T); g.gain.linearRampToValueAtTime(1, T + fi); }
  if (end < Infinity) { g.gain.setValueAtTime(1, t0 + end - fo); g.gain.linearRampToValueAtTime(0, t0 + end); s.stop(t0 + end + 0.05); }
  s.start(Math.max(T, c.currentTime), offset);
  tr.ch.bed = s; tr.bedStarted = true; G.srcs.push(s);
}
function playEvent(G, tr, ev, t0) {
  const t = tr.t, b = tr.buf, c = G.c;
  const eff = calcTrackGain(t);
  if (eff <= 0.001) return;
  const rate = t.speed * Math.pow(2, ev.det / 1200);
  const srcLen = t.maxLen > 0 ? Math.min(t.maxLen, b.duration) : b.duration, len = srcLen / rate, T = t0 + ev.at;
  if (G.isLive && T < c.currentTime) return;
  const s = c.createBufferSource(), g = c.createGain();
  s.buffer = b; s.playbackRate.value = rate;
  let fi = Math.max(0.004, t.fadeIn), fo = Math.max(0.004, t.fadeOut);
  if (fi + fo > len) { const k = len / (fi + fo); fi *= k; fo *= k; }
  g.gain.setValueAtTime(0, T); g.gain.linearRampToValueAtTime(ev.vol, T + fi);
  g.gain.setValueAtTime(ev.vol, T + len - fo); g.gain.linearRampToValueAtTime(0, T + len);
  s.connect(g);
  if (ev.pan) { const p = c.createStereoPanner(); p.pan.value = clamp(ev.pan, -1, 1); g.connect(p).connect(tr.ch.input); } else g.connect(tr.ch.input);
  s.start(T, 0, srcLen + 0.01);
  if (G.isLive) { G.srcs.push(s); s.onended = () => { const i = G.srcs.indexOf(s); if (i >= 0) G.srcs.splice(i, 1); }; }
}
function schedule(G, from, to, t0, horizon) {
  for (const tr of G.tracks) {
    const t = tr.t;
    if (t.mode === 'bed') { if (!tr.bedStarted && t.start < to) startBed(G, tr, t0, from); continue; }
    for (const ev of planFor(t, horizon)) { if (ev.at >= to) break; if (ev.at >= from) playEvent(G, tr, ev, t0); }
  }
}

/* live play */
let live = null, liveToken = 0, restartTimer = null;
async function playScene() {
  stopScene(true);
  if (!scene.tracks.length) { smsg('Add tracks first: press + Scene on a clip in the Library or Cut.'); return; }
  const token = ++liveToken, c = audioCtx();
  smsg('Loading ' + scene.tracks.length + ' tracks...');
  const G = await buildGraph(c, true);
  if (token !== liveToken) { G.out.disconnect(); return; }
  G.t0 = c.currentTime + 0.15; G.until = 0;
  const tick = () => {
    const now = c.currentTime - G.t0, to = now + 1.5;
    if (to > G.until) { schedule(G, G.until, to, G.t0, 3600); G.until = to; }
  };
  tick(); G.timer = setInterval(tick, 250);
  live = G; $('sc-play').textContent = 'Stop scene';
  smsg(G.errors.length ? 'Could not load: ' + G.errors.join(', ') : 'Playing. Changes to sliders apply as you move them.');
  updateStatus(); kick();
}
function stopScene(quiet) {
  liveToken++;
  if (restartTimer) { clearTimeout(restartTimer); restartTimer = null; }
  if (!live) return;
  clearInterval(live.timer);
  const G = live; live = null;
  const now = G.c.currentTime;
  G.out.gain.setTargetAtTime(0, now, 0.05);
  setTimeout(() => { G.srcs.forEach(s => { try { s.stop(); } catch (e) {} }); G.tracks.forEach(tr => { try { tr.ch.bed && tr.ch.bed.stop(); } catch (e) {} }); G.out.disconnect(); }, 300);
  $('sc-play').textContent = 'Play scene'; if (!quiet) smsg('');
  updateStatus(); drawTimeline();
}
function restartSoon() { if (!live) return; clearTimeout(restartTimer); restartTimer = setTimeout(() => { restartTimer = null; if (live) playScene(); }, 350); }
function applyLive(t) {
  if (!live) return;
  live.tracks.forEach(tr => { setChain(tr.ch, tr.t, live.c, true); });
}
$('sc-play').onclick = () => { if (live) stopScene(); else playScene(); };

/* render */
let baked = null;
$('sc-render').onclick = async () => {
  if (!scene.tracks.length) { smsg('Add tracks first.'); return; }
  stopScene(true);
  smsg('Rendering...'); $('sc-render').disabled = true;
  try {
    const sr = 44100, L = scene.length, X = scene.seamless ? Math.min(scene.xf, L / 2) : 0, total = L + X;
    const oc = new OfflineAudioContext(2, Math.ceil(total * sr), sr);
    const G = await buildGraph(oc, false);
    schedule(G, 0, total, 0, total);
    if (!scene.seamless) {
      const g = G.out.gain, fi = Math.min(scene.fadeIn, L / 2), fo = Math.min(scene.fadeOut, L / 2);
      if (fi > 0) { g.setValueAtTime(0, 0); g.linearRampToValueAtTime(1, fi); }
      if (fo > 0) { g.setValueAtTime(1, L - fo); g.linearRampToValueAtTime(0, L); }
    }
    const res = await oc.startRendering();
    const n = Math.round(L * sr), xn = Math.min(Math.round(X * sr), res.length - n);
    const chs = [0, 1].map(i => {
      const d = res.getChannelData(i), o = d.slice(0, n);
      for (let k = 0; k < xn; k++) { const u = k / xn; o[k] = o[k] * Math.sin(u * Math.PI / 2) + d[n + k] * Math.cos(u * Math.PI / 2); }
      return o;
    });
    let peak = 0; chs.forEach(o => { for (let i = 0; i < o.length; i++) peak = Math.max(peak, Math.abs(o[i])); });
    const k = peak < 1e-6 ? 1 : scene.normalize ? 0.89 / peak : peak > 0.98 ? 0.98 / peak : 1;
    const data = wav(chs, sr, k);
    if (baked) URL.revokeObjectURL(baked.url);
    const name = slug(scene.name);
    baked = { url: URL.createObjectURL(new Blob([data], { type: 'audio/wav' })), name, L, wav: data, chs, sr, k, credits: credits(), seamless: scene.seamless };
    $('sc-audio').src = baked.url; $('sc-baked').hidden = false; $('sc-wavmsg').textContent = '';
    smsg('Rendered ' + L + ' s' + (scene.seamless ? ' as a seamless loop' : '') + (peak < 1e-6 ? '; it came out silent: check mutes and start times' : '') +
      (G.errors.length ? '. Could not load: ' + G.errors.join(', ') : '') + '. The player below loops it.');
  } catch (e) { smsg('Render failed: ' + ((e && e.message) || e)); }
  $('sc-render').disabled = false;
};
$('sc-seam').onclick = () => { const a = $('sc-audio'); if (!baked) return; a.loop = true; a.currentTime = Math.max(0, baked.L - 3); a.play().catch(() => {}); };
function wav(chs, sr, k) {
  const n = chs[0].length, buf = new ArrayBuffer(44 + n * 4), v = new DataView(buf);
  const str = (o, s) => { for (let i = 0; i < s.length; i++) v.setUint8(o + i, s.charCodeAt(i)); };
  str(0, 'RIFF'); v.setUint32(4, 36 + n * 4, true); str(8, 'WAVEfmt '); v.setUint32(16, 16, true); v.setUint16(20, 1, true);
  v.setUint16(22, 2, true); v.setUint32(24, sr, true); v.setUint32(28, sr * 4, true); v.setUint16(32, 4, true); v.setUint16(34, 16, true);
  str(36, 'data'); v.setUint32(40, n * 4, true);
  for (let i = 0, o = 44; i < n; i++) for (let c = 0; c < 2; c++, o += 2) {
    const s = Math.max(-1, Math.min(1, chs[c][i] * k)); v.setInt16(o, s < 0 ? s * 0x8000 : s * 0x7fff, true);
  }
  return new Uint8Array(buf);
}
const CRC = (() => { const t = new Uint32Array(256); for (let n = 0; n < 256; n++) { let c = n; for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1; t[n] = c >>> 0; } return t; })();
function crc32(d) { let c = 0xffffffff; for (let i = 0; i < d.length; i++) c = CRC[(c ^ d[i]) & 255] ^ (c >>> 8); return (c ^ 0xffffffff) >>> 0; }
function zip(files) {
  const enc = new TextEncoder(), parts = [], central = []; let off = 0;
  for (const f of files) {
    const name = enc.encode(f.name), crc = crc32(f.data), sz = f.data.length;
    const h = new DataView(new ArrayBuffer(30));
    h.setUint32(0, 0x04034b50, true); h.setUint16(4, 20, true); h.setUint32(14, crc, true); h.setUint32(18, sz, true);
    h.setUint32(22, sz, true); h.setUint16(26, name.length, true);
    parts.push(new Uint8Array(h.buffer), name, f.data);
    const cd = new DataView(new ArrayBuffer(46));
    cd.setUint32(0, 0x02014b50, true); cd.setUint16(4, 20, true); cd.setUint16(6, 20, true); cd.setUint32(16, crc, true);
    cd.setUint32(20, sz, true); cd.setUint32(24, sz, true); cd.setUint16(28, name.length, true); cd.setUint32(42, off, true);
    central.push(new Uint8Array(cd.buffer), name);
    off += 30 + name.length + sz;
  }
  const csz = central.reduce((a, b) => a + b.length, 0), end = new DataView(new ArrayBuffer(22));
  end.setUint32(0, 0x06054b50, true); end.setUint16(8, files.length, true); end.setUint16(10, files.length, true);
  end.setUint32(12, csz, true); end.setUint32(16, off, true);
  return new Blob([...parts, ...central, new Uint8Array(end.buffer)], { type: 'application/zip' });
}
const slug = s => (s || 'hyperjungle-scene').toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '').slice(0, 60) || 'hyperjungle-scene';
function credits() {
  const L = ['Hyperjungle Sound Board scene: ' + (scene.name || 'untitled'), 'Length ' + scene.length + ' s' + (scene.seamless ? ', seamless loop' : '') + ', seed ' + scene.seed, '', 'Tracks:'];
  const lic = new Set();
  scene.tracks.forEach(t => {
    const c = CLIPS[t.src.clip]; if (!c) return; lic.add(c.lic);
    L.push('- ' + (t.src.name || c.title) + ' (' + t.mode + '): from "' + c.title + '" by ' + c.user + ', ' + c.lic + ', ' + c.page +
      (t.src.start || t.src.end ? ' [' + t.src.start + ' to ' + (t.src.end || 'end') + ' s]' : ''));
  });
  if ([...lic].some(x => /BY/.test(x))) L.push('', 'This scene uses CC BY material: credit those recordists wherever the sound is used.');
  if ([...lic].some(x => /NC/.test(x))) L.push('CC BY-NC material is in this scene: it may not go into anything sold.');
  return L.join('\n') + '\n';
}

/* track cards */
const SLIDERS = {
  vol: ['Volume', { min: 0, max: 1.5, step: 0.01, fmt: v => Math.round(v * 100) + '%' }],
  pan: ['Pan', { min: -1, max: 1, step: 0.01, fmt: v => Math.abs(v) < 0.02 ? 'centre' : (v < 0 ? 'L ' : 'R ') + Math.round(Math.abs(v) * 100) }],
  speed: ['Speed (pitch follows)', { min: 0.25, max: 2, step: 0.01, fmt: v => v.toFixed(2) + 'x' }],
  pitch: ['Pitch, speed kept', { min: -24, max: 24, step: 1, fmt: v => (v > 0 ? '+' : '') + v + ' st', cls: 'pitchctl' }],
  lowcut: ['Low cut', { min: 20, max: 5000, log: true, fmt: v => v < 25 ? 'off' : Math.round(v) + ' Hz' }],
  highcut: ['High cut', { min: 200, max: 20000, log: true, fmt: v => v > 19000 ? 'off' : v >= 1000 ? (v / 1000).toFixed(1) + ' kHz' : Math.round(v) + ' Hz' }],
  q: ['Resonance', { min: 0, max: 20, step: 0.5, fmt: v => v.toFixed(1) + ' dB' }],
  grit: ['Grit', { min: 0, max: 1, step: 0.01, fmt: v => Math.round(v * 100) + '%' }],
  verb: ['Space (reverb)', { min: 0, max: 1, step: 0.01, fmt: v => Math.round(v * 100) + '%' }],
  start: ['Starts at', { min: 0, max: 300, step: 0.5, fmt: secs, plan: true }],
  dur: ['Plays for', { min: 0, max: 300, step: 0.5, fmt: v => v === 0 ? 'to the end' : secs(v), plan: true }],
  loopXf: ['Loop smoothing', { min: 0, max: 5, step: 0.05, fmt: v => v === 0 ? 'off' : secs(v), rebuild: true }],
  first: ['First call at', { min: 0, max: 120, step: 0.1, fmt: secs, plan: true }],
  every: ['Every', { min: 0.2, max: 120, log: true, fmt: secs, plan: true }],
  jitter: ['Plus or minus', { min: 0, max: 60, step: 0.1, fmt: v => v === 0 ? 'exact' : secs(v), plan: true }],
  chance: ['Chance', { min: 0, max: 100, step: 1, fmt: v => Math.round(v) + '%', plan: true }],
  maxLen: ['Max length', { min: 0, max: 60, step: 0.1, fmt: v => v === 0 ? 'whole' : secs(v), plan: true }],
  fadeIn: ['Fade in', { min: 0, max: 20, step: 0.01, fmt: v => v < 0.03 ? 'sudden' : secs(v), plan: true }],
  fadeOut: ['Fade out', { min: 0, max: 20, step: 0.01, fmt: v => v < 0.03 ? 'sudden' : secs(v), plan: true }],
  rPitch: ['Pitch spread', { min: 0, max: 12, step: 0.5, fmt: v => v === 0 ? 'none' : '±' + v + ' st', plan: true }],
  rVol: ['Volume spread', { min: 0, max: 1, step: 0.01, fmt: v => v === 0 ? 'none' : '-' + Math.round(v * 100) + '%', plan: true }],
  rPan: ['Pan spread', { min: 0, max: 1, step: 0.01, fmt: v => v === 0 ? 'none' : '±' + Math.round(v * 100), plan: true }]
};
function slider(t, key) {
  const [label, o] = SLIDERS[key];
  const f = el('label', 'sl' + (o.cls ? ' ' + o.cls : ''));
  const top = el('span', 'sl-top'), val = el('output');
  top.append(el('span', '', esc(label)), val);
  const r = el('input'); r.type = 'range'; r.id = 'T' + t.id + '-' + key;
  const toS = v => o.log ? Math.log(v / o.min) / Math.log(o.max / o.min) * 1000 : v, fromS = s => o.log ? o.min * Math.pow(o.max / o.min, s / 1000) : +s;
  r.min = o.log ? 0 : o.min; r.max = o.log ? 1000 : o.max; r.step = o.log ? 1 : o.step; r.value = toS(t[key]);
  const show = () => { val.textContent = o.fmt(t[key]); };
  r.oninput = () => {
    let v = fromS(r.value); if (o.log) v = Math.round(v * 100) / 100;
    t[key] = clamp(v, TLIM[key][0], TLIM[key][1]); show();
    if (t.__ed) { edApply(key); changed(true); return; }
    if (o.rebuild || (key === 'speed' && t.mode === 'events')) { if (o.rebuild) restartSoon(); } else applyLive(t);
    if (o.plan || key === 'speed') drawTimeline();
    changed(true);
  };
  show(); f.append(top, r); return f;
}
function fieldset(name, keys, t) { const fs = el('fieldset'); fs.appendChild(el('legend', '', esc(name))); keys.forEach(k => fs.appendChild(slider(t, k))); return fs; }
function renderTracks() {
  const box = $('tracks'); box.textContent = '';
  updateStatus();
  if (!scene.tracks.length) { box.appendChild(el('p', 'empty', 'No tracks yet. Press + Scene on a clip in the Library, or on a cut in Cut.')); drawTimeline(); return; }
  scene.tracks.forEach((t, i) => {
    const c = CLIPS[t.src.clip];
    const card = el('div', 'tcard' + (isActive(t) ? '' : ' off')); card.style.setProperty('--tc', 'var(--c' + (i % 6) + ')');
    card.id = 'track-' + t.id; card.setAttribute('data-comment-target', '');
    const head = el('div', 'thead');
    const nm = el('input', 'tname'); nm.type = 'text'; nm.value = t.src.name || (c ? c.title : t.src.clip); nm.maxLength = 80; nm.id = 'T' + t.id + '-name';
    nm.setAttribute('aria-label', 'Track name'); nm.onchange = () => { t.src.name = nm.value.slice(0, 80); changed(); };
    const seg = el('div', 'seg'); seg.setAttribute('role', 'group'); seg.setAttribute('aria-label', 'How this track plays');
    [['bed', 'Bed'], ['events', 'Calls']].forEach(([m, l]) => {
      const b = el('button', '', l); b.type = 'button'; b.setAttribute('aria-pressed', t.mode === m);
      b.onclick = () => { if (t.mode === m) return; t.mode = m; renderTracks(); restartSoon(); changed(); }; seg.appendChild(b);
    });
    const bseg = el('div', 'field-inline');
    bseg.style.display = 'inline-flex'; bseg.style.alignItems = 'center'; bseg.style.gap = '5px';
    const blbl = el('span', '', 'Area:');
    blbl.style.font = '500 11px var(--mono)'; blbl.style.color = 'var(--muted)';
    const bInput = el('input', 'fmt');
    bInput.type = 'text'; bInput.value = t.biome || 'hyperjungle';
    bInput.style.width = '120px'; bInput.style.padding = '3px 6px'; bInput.style.font = '500 12px var(--mono)';
    bInput.title = 'Designate area or biome manually (e.g. ancients-valley, hyperjungle, savannah, swhighlands, wouterwall, ruins, all)';
    bInput.onchange = () => {
      t.biome = String(bInput.value || 'hyperjungle').toLowerCase().trim().replace(/[^a-z0-9_-]/g, '-').slice(0, 40) || 'hyperjungle';
      applyLive(t); updateAreaBlendSliders(); renderTracks(); drawTimeline(); changed();
    };
    const bSelect = el('select', 'fmt');
    bSelect.style.width = 'auto'; bSelect.style.padding = '3px 4px'; bSelect.style.font = '500 11px var(--mono)';
    bSelect.title = 'Choose an area preset';
    [
      ['', 'Preset area...'],
      ['ancients-valley', "Ancient's Valley"],
      ['hyperjungle', 'Hyperjungle'],
      ['savannah', 'Savannah'],
      ['nwlowlands', 'NW Lowlands'],
      ['swlowlands', 'SW Lowlands'],
      ['nhighlands', 'N Highlands'],
      ['shighlands', 'S Highlands'],
      ['ehighlands', 'E Highlands'],
      ['swhighlands', 'SW Highlands'],
      ['badlands', 'Badlands'],
      ['sebasin', 'SE Basin'],
      ['outland', 'Outland'],
      ['riftrim', 'Rift Rim'],
      ['riftfloor', 'Rift Floor'],
      ['riftvalleys', 'Rift Valleys'],
      ['godthrone', 'Godthrone'],
      ['airlessrim', 'Airless Rim'],
      ['nwouterwall', 'NW Outer Wall'],
      ['farside', 'Farside'],
      ['wouterwall', 'W Outer Wall'],
      ['korona', 'Korona'],
      ['eastabyss', 'East Abyss'],
      ['the-cut', 'The Cut'],
      ['caustic-catch', 'Caustic Catch'],
      ['underground', 'Underground / Tungangs'],
      ['floodlands', 'Ruined Floodlands'],
      ['volcano', 'Throne Volcano'],
      ['ring-sea', 'Ring Sea'],
      ['ruins', 'Ruins'],
      ['canyon', 'Canyon'],
      ['lake', 'Valley Lake'],
      ['all', 'Global / All']
    ].forEach(([val, lbl]) => {
      const o = el('option', '', lbl); o.value = val;
      bSelect.appendChild(o);
    });
    bSelect.onchange = () => {
      if (!bSelect.value) return;
      t.biome = bSelect.value; bInput.value = t.biome; bSelect.value = '';
      applyLive(t); updateAreaBlendSliders(); renderTracks(); drawTimeline(); changed();
    };
    bseg.append(blbl, bInput, bSelect);
    const tog = (label, key) => {
      const b = el('button', 'btn mini', label); b.type = 'button'; b.setAttribute('aria-pressed', !!t[key]);
      b.onclick = () => { t[key] = !t[key]; if (key === 'reverse') restartSoon(); else applyLive(t); renderTracks(); changed(); }; return b;
    };
    const act = (label, fn) => { const b = el('button', 'btn mini', label); b.type = 'button'; b.onclick = fn; return b; };
    const cmt = act('Comment', () => openComments(card)); cmt.classList.add('cmt'); cmt.hidden = !commentsOn;
    head.append(nm, seg, bseg, tog('Solo', 'solo'), tog('Mute', 'mute'), tog('Reverse', 'reverse'),
      act('+ Stack', () => {
        const picker = el('select', 'fmt'); picker.style.maxWidth = '180px'; picker.style.margin = '0 4px';
        const d0 = el('option', '', 'Choose clip to stack...'); d0.value = ''; picker.appendChild(d0);
        DATA.clips.forEach(cl => {
          const o = el('option', '', esc(cl.title)); o.value = cl.id; picker.appendChild(o);
        });
        picker.onchange = () => {
          if (!picker.value) return;
          const sT = cleanTrack(JSON.parse(JSON.stringify(t)));
          sT.id = uid();
          sT.src = { clip: picker.value, start: 0, end: 0, name: (CLIPS[picker.value] ? CLIPS[picker.value].title : picker.value) + ' (Stacked on ' + (t.src.name || t.src.clip) + ')' };
          sT.vol = t.vol * 0.8;
          scene.tracks.splice(i + 1, 0, sT);
          renderTracks(); restartSoon(); changed();
        };
        head.insertBefore(picker, cmt);
        picker.focus();
      }),
      act('Duplicate', () => { const d = cleanTrack(JSON.parse(JSON.stringify(t))); d.id = uid(); scene.tracks.splice(i + 1, 0, d); renderTracks(); restartSoon(); changed(); }),
      act('Cut', () => { resetEdT(fxOf(t)); openInEditor(t.src.clip, t.src.end > 0 ? [t.src.start, t.src.end] : null); $('cut-name').value = t.src.name || ''; }),
      act('Remove', () => { scene.tracks.splice(i, 1); renderTracks(); restartSoon(); changed(); }), cmt);
    let curveBadges = '';
    if (t.hourCurve) curveBadges += ' · [Hour Curve]';
    if (t.weatherCurve) { const wKeys = Object.keys(t.weatherCurve).join('/'); curveBadges += ' · [Weather: ' + wKeys + ']'; }
    head.appendChild(el('div', 'tsrc', esc(c ? c.title + ' · ' + c.user : 'clip not on this page') + ' · ' +
      (t.src.start || t.src.end ? secs(t.src.start) + ' to ' + (t.src.end ? secs(t.src.end) : 'end') : 'whole clip') + ' · ' + secs(srcLength(t.src)) +
      (c && /NC/.test(c.lic) ? ' · not for sale' : '') + curveBadges));
    const body = el('div', 'tbody');
    body.append(fieldset('Level', ['vol', 'pan'], t), fieldset('Speed and pitch', ['speed', 'pitch'], t), fieldset('Timbre', ['lowcut', 'highcut', 'q', 'grit', 'verb'], t));
    if (t.mode === 'bed') body.append(fieldset('Timing', ['start', 'dur', 'loopXf'], t), fieldset('Fades', ['fadeIn', 'fadeOut'], t));
    else body.append(fieldset('Timing', ['first', 'every', 'jitter', 'chance', 'maxLen'], t), fieldset('Fades, each call', ['fadeIn', 'fadeOut'], t),
      fieldset('Variation, each call', ['rPitch', 'rVol', 'rPan'], t));
    card.append(head, body); box.appendChild(card);
  });
  drawTimeline();
}
function drawTimeline() {
  if ($('tab-scene').hidden) return;
  const cv = $('timeline'), dpr = window.devicePixelRatio || 1, rows = Math.max(1, scene.tracks.length), rh = 16, h = 26 + rows * rh + 6, w = cv.clientWidth || 600;
  cv.style.height = h + 'px'; cv.width = Math.round(w * dpr); cv.height = Math.round(h * dpr);
  const g = cv.getContext('2d'); g.setTransform(dpr, 0, 0, dpr, 0, 0);
  const L = scene.length, X = scene.seamless ? Math.min(scene.xf, L / 2) : 0, span = L + X, tx = t => 8 + t / span * (w - 16);
  g.font = '11px ' + css('--mono'); g.fillStyle = css('--muted'); g.strokeStyle = css('--line');
  const steps = [1, 2, 5, 10, 15, 30, 60], st = steps.find(s => span / s <= 10) || 60;
  for (let t = 0; t <= span + 1e-6; t += st) { g.beginPath(); g.moveTo(tx(t) + 0.5, 18); g.lineTo(tx(t) + 0.5, h - 4); g.stroke(); g.fillText(fmt(t), tx(t) + 3, 12); }
  if (X > 0) { g.fillStyle = css('--sel'); g.fillRect(tx(L), 18, tx(span) - tx(L), h - 22); g.fillStyle = css('--muted'); g.fillText('crossfades into the start', Math.min(tx(L) + 3, w - 170), h - 6 > 30 ? 30 : 12); }
  if (!scene.tracks.length) { g.fillStyle = css('--muted'); g.fillText('Tracks appear here, one row each.', 12, 36); return; }
  scene.tracks.forEach((t, i) => {
    const y = 22 + i * rh, color = css('--c' + (i % 6)), dur = srcLength(t.src);
    const eff = calcTrackGain(t);
    const effFactor = t.vol > 0.001 ? Math.min(1, eff / t.vol) : 1;
    g.globalAlpha = isActive(t) ? (0.2 + 0.8 * effFactor) : 0.15; g.fillStyle = color;
    if (t.mode === 'bed') { const e = t.dur > 0 ? Math.min(span, t.start + t.dur) : span; if (t.start < span) g.fillRect(tx(t.start), y + 3, Math.max(2, tx(e) - tx(t.start)), rh - 6); }
    else {
      const len = (t.maxLen > 0 ? Math.min(t.maxLen, dur) : dur) / t.speed;
      for (const ev of planFor(t, span)) { g.globalAlpha = (isActive(t) ? 0.35 + 0.65 * ev.vol : 0.25); g.fillRect(tx(ev.at), y + 3, Math.max(2, tx(ev.at + len / Math.pow(2, ev.det / 1200)) - tx(ev.at)), rh - 6); }
    }
  });
  g.globalAlpha = 1;
  if (live) { const p = live.c.currentTime - live.t0; if (p >= 0 && p <= span) { g.strokeStyle = css('--fg'); g.lineWidth = 2; g.beginPath(); g.moveTo(tx(p), 16); g.lineTo(tx(p), h - 2); g.stroke(); g.lineWidth = 1; } }
}
let raf = 0;
function kick() { if (!raf) raf = requestAnimationFrame(frame); }
function frame() {
  raf = 0;
  if (ed.play) drawWave();
  if (live) { const p = Math.max(0, live.c.currentTime - live.t0); $('sc-clock').textContent = fmt(p) + (p > scene.length ? ' (past the loop length)' : ''); drawTimeline(); }
  if (ed.play || live) kick();
}
$('sc-clear').onclick = () => {
  const b = $('sc-clear');
  if (b.dataset.armed !== '1') { b.dataset.armed = '1'; b.textContent = 'Clear all tracks?'; setTimeout(() => { b.dataset.armed = ''; b.textContent = 'Clear'; }, 3000); return; }
  b.dataset.armed = ''; b.textContent = 'Clear';
  stopScene(); scene = cleanScene({}); sceneDoc = null; syncSceneFields(); renderTracks(); changed();
};
$('stopall').onclick = () => { players.forEach(p => { if (p.a) { p.a.pause(); p.a.currentTime = 0; } }); edStop(); stopScene(); const a = $('sc-audio'); if (a) a.pause(); };
window.addEventListener('resize', () => { drawWave(); drawTimeline(); });
window.matchMedia('(prefers-color-scheme: dark)').addEventListener('change', () => { drawWave(); drawTimeline(); });

/* this device: the scene in progress and cuts that are not shared */
/* ---------- Cues: named SFX with variants (KCUE, core/audio/22-core-audio-cues.js) ---------- */
let sharedCues = [], localCues = [], cue = null, cueDoc = null, cueSeed = Math.floor(Math.random() * 999999);
const cueStates = new Map();
function cueMsg(t) { $('cue-msg').textContent = t || ''; }
const clipsById = () => CLIPS;
function newCue() { return KCUE.clean({ id: '', category: 'sfx.combat', variants: [] }); }
function fillCueForm() {
  const cs = $('cue-cat'); cs.textContent = '';
  DATA.categories.filter(c => c.kind === 'sfx' || c.kind === 'amb').forEach(c => { const o = el('option', '', esc(c.name)); o.value = c.id; cs.appendChild(o); });
  KCUE.BUSES.forEach(b => { const o = el('option', '', b); o.value = b; $('cue-bus').appendChild(o); });
  const dl = $('cue-clips');
  DATA.clips.slice().sort((a, b) => a.title.toLowerCase() < b.title.toLowerCase() ? -1 : 1).forEach(c => { const o = el('option'); o.value = c.title + ' [' + c.id + ']'; dl.appendChild(o); });
  $('cue-seed').value = cueSeed;
  $('cue-seed').onchange = () => { cueSeed = Math.max(0, Math.round(+$('cue-seed').value || 0)); cueStates.clear(); };
  $('cue-dist').oninput = () => { $('cue-dist-v').textContent = $('cue-dist').value + ' m'; };
  const F = [['cue-id', v => { cue.id = String(v).toLowerCase().trim(); }], ['cue-cat', v => { cue.category = v; }], ['cue-bus', v => { cue.bus = v; }],
    ['cue-p0', v => { cue.pitch[0] = +v; }], ['cue-p1', v => { cue.pitch[1] = +v; }], ['cue-g0', v => { cue.gainDb[0] = +v; }], ['cue-g1', v => { cue.gainDb[1] = +v; }],
    ['cue-norep', v => { cue.noRepeat = +v; }], ['cue-cool', v => { cue.cooldown = +v; }], ['cue-voices', v => { cue.maxVoices = +v; }],
    ['cue-dmin', v => { cue.distance.min = +v; }], ['cue-dmax', v => { cue.distance.max = +v; }], ['cue-notes', v => { cue.notes = v; }]];
  F.forEach(([id, set]) => { $(id).onchange = () => { set($(id).value); cue = KCUE.clean(cue); syncCueForm(); cueStates.delete(cue.id); changed(); }; });
  $('cue-new').onclick = () => { cue = newCue(); cueDoc = null; syncCueForm(); renderCueVars(); cueMsg('A new cue: give it a dotted name, then add variants.'); $('cue-id').focus(); };
  $('cue-add-btn').onclick = () => {
    const v = $('cue-add').value, m = v.match(/\[([^\]]+)\]$/), id = m ? m[1] : (DATA.clips.find(c => c.title === v) || {}).id;
    if (!id || !CLIPS[id]) { cueMsg('Pick a clip from the list as you type.'); return; }
    cueAddVariant({ clip: id, start: 0, end: 0, name: CLIPS[id].title }); $('cue-add').value = '';
  };
  $('cue-fire').onclick = () => fireCue();
  $('cue-fire10').onclick = () => { for (let i = 0; i < 10; i++) setTimeout(fireCue, i * 450); };
  $('cue-save').onclick = saveCue;
  $('cue-del').onclick = deleteCue;
  $('cue-comment').onclick = () => openComments($('tab-cues'));
}
function syncCueForm() {
  const c = cue;
  $('cue-id').value = c.id; $('cue-cat').value = c.category; $('cue-bus').value = c.bus;
  $('cue-p0').value = c.pitch[0]; $('cue-p1').value = c.pitch[1]; $('cue-g0').value = c.gainDb[0]; $('cue-g1').value = c.gainDb[1];
  $('cue-norep').value = c.noRepeat; $('cue-cool').value = c.cooldown; $('cue-voices').value = c.maxVoices;
  $('cue-dmin').value = c.distance.min; $('cue-dmax').value = c.distance.max; $('cue-notes').value = c.notes;
  $('cue-dist').max = Math.max(10, Math.ceil(c.distance.max * 1.2));
}
function cueAddVariant(v) {
  if (!cue) cue = newCue();
  cue.variants.push({ clip: v.clip, start: v.start || 0, end: v.end || 0, weight: 1, fx: v.fx || {}, name: v.name || '' });
  cue = KCUE.clean(cue); syncCueForm(); renderCueVars(); changed();
  cueMsg('Added "' + (v.name || CLIPS[v.clip].title) + '" as variant ' + cue.variants.length + (cue.id ? ' of ' + cue.id : '') + '.');
}
function renderCueVars() {
  const box = $('cue-vars'); box.textContent = '';
  if (!cue.variants.length) { box.appendChild(el('p', 'empty', 'No variants yet. Use "+ Cue" on clips in the Library, "Add to cue" in Cut, or the box above.')); return; }
  cue.variants.forEach((v, i) => {
    const c = CLIPS[v.clip], row = el('div', 'layer');
    const fxs = Object.keys(v.fx).filter(k => k !== 'reverse').map(k => k + ' ' + (+v.fx[k]).toFixed(2)).join(', ') + (v.fx.reverse ? ', reversed' : '');
    row.appendChild(el('div', 'lname', (i + 1) + '. ' + esc(v.name || (c ? c.title : v.clip)) + '<small>' + (!c ? 'not on this page &middot; ' : v.name && v.name !== c.title ? esc(c.title) + ' &middot; ' : '') +
      (v.end ? secs(v.start) + ' to ' + secs(v.end) : 'whole clip') + (fxs ? ' &middot; ' + esc(fxs) : '') + '</small>'));
    const ctl = el('div', 'lctl');
    const w = el('input'); w.type = 'range'; w.min = 0.1; w.max = 10; w.step = 0.1; w.value = v.weight; w.id = 'cv' + i + '-w';
    const wl = el('label', 'field', 'Weight ' + v.weight.toFixed(1)); wl.appendChild(w);
    w.oninput = () => { v.weight = +w.value; wl.firstChild.textContent = 'Weight ' + v.weight.toFixed(1); changed(); };
    const play = el('button', 'btn mini', 'Play'); play.type = 'button'; play.onclick = () => playVariant(i);
    const rm = el('button', 'btn mini', 'Remove'); rm.type = 'button'; rm.onclick = () => { cue.variants.splice(i, 1); cueStates.delete(cue.id); renderCueVars(); changed(); };
    ctl.append(wl, play, rm); row.appendChild(ctl); box.appendChild(row);
  });
}
/* One play: the variant's own sound settings, then the cue's random pitch (as a speed change, like a real recording
   played faster or slower) and volume, the distance falloff, and a pan when scattering. */
async function playPick(f, label) {
  const c = audioCtx(), base = CLIPS[f.clip];
  if (!base) { cueMsg('Clip ' + f.clip + ' is not on this page.'); return false; }
  let buf;
  try { buf = await trackBuffer({ clip: f.clip, start: f.start, end: f.end }, { rev: !!f.fx.reverse }); } catch (e) { cueMsg(e.message); return false; }
  const t = Object.assign(newTrack({}, 'events'), { __ed: true }, f.fx, { vol: 1, pitch: 0 });
  const dist = +$('cue-dist').value, scatter = $('cue-scatter').checked;
  if (scatter) t.pan = clamp((t.pan || 0) + (Math.random() * 2 - 1) * 0.9, -1, 1);
  const out = c.createGain(); out.connect(c.destination);
  const verb = c.createConvolver(); verb.buffer = impulse(c, 1.5, 3); verb.connect(out);
  const ch = makeChain(c, out, verb, false, t); setChain(ch, t, c, false);
  const s = c.createBufferSource(), g = c.createGain();
  s.buffer = buf; s.playbackRate.value = (t.speed || 1) * st2r(f.pitch);
  const fall = KCUE.falloff(cue, dist);
  g.gain.value = f.gain * fall;
  if (dist > cue.distance.min) { const muffle = c.createBiquadFilter(); muffle.type = 'lowpass'; muffle.frequency.value = Math.max(800, 20000 * fall); s.connect(muffle).connect(g); } else s.connect(g);
  g.connect(ch.input);
  s.start();
  s.onended = () => { setTimeout(() => out.disconnect(), 2000); if (label) label(); };
  return true;
}
async function fireCue() {
  if (!cue || !cue.variants.length) { cueMsg('Add variants first.'); return; }
  const key = cue.id || '_draft';
  if (!cueStates.has(key)) cueStates.set(key, KCUE.state());
  const st = cueStates.get(key), f = KCUE.fire(cue, st, audioCtx().currentTime, cueSeed);
  if (!f) { logCue('refused: ' + (st.voices >= cue.maxVoices ? 'voice cap (' + cue.maxVoices + ')' : 'cooldown')); return; }
  const v = cue.variants[f.variant], n = st.n;
  logCue('#' + n + ' variant ' + (f.variant + 1) + ' (' + (v.name || (CLIPS[v.clip] || {}).title || v.clip) + '), pitch ' + (f.pitch >= 0 ? '+' : '') + f.pitch.toFixed(2) +
    ' st, ' + (20 * Math.log10(f.gain)).toFixed(1) + ' dB' + (+$('cue-dist').value ? ', ' + $('cue-dist').value + ' m away' : ''));
  const ok = await playPick(f, () => KCUE.done(st));
  if (!ok) KCUE.done(st);
}
async function playVariant(i) {
  const v = cue.variants[i];
  await playPick({ variant: i, clip: v.clip, start: v.start, end: v.end, fx: v.fx, pitch: v.fx.pitch || 0, gain: v.fx.vol != null ? v.fx.vol : 1 });
}
function logCue(t) { const ol = $('cue-log'), li = el('li', '', esc(t)); ol.prepend(li); while (ol.children.length > 30) ol.lastChild.remove(); }
function renderCueList() {
  const ul = $('cue-list'); ul.textContent = '';
  const all = [...localCues.map(c => ({ c, local: true, id: c.id })), ...sharedCues.map(x => ({ c: x.c, id: x.id, by: x.by }))];
  if (!all.length) { ul.appendChild(el('li', '', '<span>No cues yet. Press New cue.</span>')); return; }
  all.sort((a, b) => a.c.id < b.c.id ? -1 : 1).forEach(x => {
    const li = el('li'), b = el('button', 'btn mini', 'Open'); b.type = 'button';
    li.appendChild(el('strong', '', esc(x.c.id || '(unnamed)')));
    li.appendChild(el('span', '', x.c.variants.length + ' variants' + (x.local ? ' &middot; this device' : '')));
    b.onclick = () => { cue = KCUE.clean(JSON.parse(JSON.stringify(x.c))); cueDoc = x.local ? null : x.id; syncCueForm(); renderCueVars(); showTab('cues'); cueMsg('Opened ' + cue.id + '.'); };
    li.appendChild(b); ul.appendChild(li);
  });
}
async function saveCue() {
  cue = KCUE.clean(cue);
  const p = KCUE.validate(cue, clipsById());
  if (p.length) { cueMsg('Not saved: ' + p.join('; ') + '.'); return; }
  if (dbApi) {
    try { await dbApi.collection('cues').doc(cue.id).set({ ...JSON.parse(JSON.stringify(cue)), by: me, at: Date.now() }); cueDoc = cue.id;
      localCues = localCues.filter(c => c.id !== cue.id); persistLocal(); cueMsg('Saved ' + cue.id + ' for everyone on this page.'); return; }
    catch (e) { /* keep it here */ }
  }
  localCues = localCues.filter(c => c.id !== cue.id); localCues.push(JSON.parse(JSON.stringify(cue))); persistLocal(); renderCueList();
  cueMsg('Saved ' + cue.id + ' in this browser' + (dbApi ? ' (only editors of the page can share cues).' : '.'));
}
async function deleteCue() {
  const b = $('cue-del');
  if (b.dataset.armed !== '1') { b.dataset.armed = '1'; b.textContent = 'Delete ' + (cue.id || 'this cue') + '?'; setTimeout(() => { b.dataset.armed = ''; b.textContent = 'Delete'; }, 3000); return; }
  b.dataset.armed = ''; b.textContent = 'Delete';
  localCues = localCues.filter(c => c.id !== cue.id); persistLocal();
  if (cueDoc && dbApi) { try { await dbApi.collection('cues').doc(cueDoc).delete(); } catch (e) { cueMsg('Could not delete the shared cue (' + ((e && e.code) || 'error') + ').'); } }
  cue = newCue(); cueDoc = null; syncCueForm(); renderCueVars(); renderCueList();
}
$('cut-cue').onclick = () => {
  if (!ed.buf || !ed.sel) return;
  const k = cutFromEditor();
  cueAddVariant({ clip: k.clip, start: k.start, end: k.end, fx: k.fx, name: k.name });
  edMsg('Added to cue ' + (cue.id || '(unnamed)') + ' as variant ' + cue.variants.length + '. Open the Cues tab to fire it.');
};

/* Never rename this key or the db collections (scenes, cuts): saved work would vanish from the page. README, "Saved work survives updates". */
const LS = 'hyperjungle-sound-board-v2';
let saveTimer = null;
function persistLocal() { try { localStorage.setItem(LS, JSON.stringify({ scene, cuts: localCuts, edfx: edT ? fxOf(edT) : null, cues: localCues, cueDraft: cue })); } catch (e) {} }
function changed(quiet) { updateStatus(); clearTimeout(saveTimer); saveTimer = setTimeout(persistLocal, 600); }
function restoreLocal() {
  try {
    const v = JSON.parse(localStorage.getItem(LS) || 'null'); if (!v) return;
    if (v.scene) scene = cleanScene(v.scene);
    if (v.edfx) resetEdT(v.edfx);
    if (Array.isArray(v.cues)) localCues = v.cues.slice(0, 200).map(KCUE.clean);
    if (v.cueDraft) cue = KCUE.clean(v.cueDraft);
    if (Array.isArray(v.cuts)) localCuts = v.cuts.slice(0, 200).map(c => ({ id: String(c.id || 'local-' + uid()), name: String(c.name || 'Cut').slice(0, 60), clip: clipId(c.clip),
      start: clamp(+c.start || 0, 0, 7200), end: clamp(+c.end || 0, 0, 7200), xf: clamp(+c.xf || 0, 0, 5), fx: c.fx ? cleanFx(c.fx) : null, at: +c.at || 0,
      chain: Array.isArray(c.chain) ? c.chain.slice(0, 20).map(item => ({ id: String(item.id), vol: +item.vol || 1, name: String(item.name || '') })) : null,
      chainXf: c.chainXf != null ? +c.chainXf : 0.5 }));
  } catch (e) {}
}

/* ---------- start ---------- */
buildLibrary(); fillClipSelect(); resetEdT(null); cue = newCue(); restoreLocal(); fillCueForm(); syncCueForm(); renderCueVars(); renderCueList(); syncSceneFields(); renderTracks(); renderCuts(); syncSel(); updateStatus();
function updateSoundscapeSim() {
  const blendEl = $('sc-biome-blend');
  if (!blendEl) return;
  const blend = +blendEl.value;
  const hour = +($('sc-hour') ? $('sc-hour').value : 12);
  const rain = +($('sc-rain') ? $('sc-rain').value : 0);
  const wind = +($('sc-wind') ? $('sc-wind').value : 0.5);

  const jPct = Math.round((1 - blend) * 100);
  const sPct = Math.round(blend * 100);
  if ($('sc-blend-val')) {
    if (blend <= 0.02) $('sc-blend-val').textContent = '100% Hyperjungle';
    else if (blend >= 0.98) $('sc-blend-val').textContent = '100% Savannah';
    else $('sc-blend-val').textContent = jPct + '% Jungle / ' + sPct + '% Savannah';
  }
  if ($('sc-blend-sub')) {
    if (blend < 0.2) $('sc-blend-sub').textContent = 'Dense rainforest canopy, insects & damp earth';
    else if (blend > 0.8) $('sc-blend-sub').textContent = 'Arid plains, whistling wind & dry grass';
    else $('sc-blend-sub').textContent = 'Ecotone transition zone (Hyperjungle & Savannah blended)';
  }

  if ($('sc-hour-val')) {
    const hh = Math.floor(hour), mm = Math.round((hour - hh) * 60);
    const timestr = String(hh).padStart(2, '0') + ':' + String(mm).padStart(2, '0');
    let label = 'Day';
    if (hour >= 4.5 && hour < 7.5) label = 'Dawn Chorus';
    else if (hour >= 11 && hour < 14) label = 'Midday Sun';
    else if (hour >= 18 && hour < 21) label = 'Dusk Transition';
    else if (hour >= 21 || hour < 4.5) label = 'Night Ambience';
    $('sc-hour-val').textContent = timestr + ' (' + label + ')';
  }

  if ($('sc-rain-val')) {
    const rPct = Math.round(rain * 100);
    let rLbl = 'Dry';
    if (rain > 0.7) rLbl = 'Monsoon / Downpour';
    else if (rain > 0.3) rLbl = 'Steady Rain';
    else if (rain > 0.05) rLbl = 'Light Drizzle';
    $('sc-rain-val').textContent = rPct + '% (' + rLbl + ')';
  }

  if ($('sc-wind-val')) {
    let wLbl = 'Gentle Breeze';
    if (wind > 2.2) wLbl = 'Storm Gale';
    else if (wind > 1.2) wLbl = 'Stiff Wind';
    else if (wind < 0.2) wLbl = 'Dead Calm';
    $('sc-wind-val').textContent = wind.toFixed(1) + ' (' + wLbl + ')';
  }

  applyLive();
  drawTimeline();
}

function loadA4DemoScene() {
  stopScene();
  scene = cleanScene({
    name: 'Step A4: Hyperjungle ⟷ Savannah Crossfade',
    length: 60,
    seamless: true,
    xf: 3,
    fadeIn: 2,
    fadeOut: 2,
    master: 0.9,
    seed: 1337,
    tracks: [
      {
        id: 'hj-bed',
        src: { clip: 'pixabay-rainforest-33441', name: 'Rainforest Canopy Ambience Bed', start: 0, end: 0 },
        mode: 'bed',
        biome: 'hyperjungle',
        vol: 0.85,
        loopXf: 2,
        hourCurve: [[5, 0.6], [12, 1.0], [18, 0.7], [22, 0.2]],
        weatherCurve: { rain: [[0, 0.3], [1, 1.0]] }
      },
      {
        id: 'hj-calls',
        src: { clip: 'fs-423711', name: 'Tropical Birds & Coqui Wildlife Calls', start: 0, end: 0 },
        mode: 'events',
        biome: 'hyperjungle',
        vol: 0.75,
        every: 7,
        jitter: 3,
        chance: 90,
        rPitch: 2,
        rVol: 0.2,
        hourCurve: [[5, 1.0], [12, 0.85], [17, 1.0], [21, 0.1]],
        weatherCurve: { rain: [[0, 1.0], [0.8, 0.1]] }
      },
      {
        id: 'sav-bed',
        src: { clip: 'fs-202876', name: 'African Savannah Gale Wind Bed', start: 0, end: 0 },
        mode: 'bed',
        biome: 'savannah',
        vol: 0.8,
        loopXf: 2,
        hourCurve: [[6, 0.7], [13, 1.0], [19, 0.8], [23, 0.3]],
        weatherCurve: { wind: [[0, 0.5], [3, 1.0]] }
      },
      {
        id: 'sav-calls',
        src: { clip: 'kenney-jingles-pizzi-01', name: 'Savannah Shrub Crickets & Stalkers', start: 0, end: 0 },
        mode: 'events',
        biome: 'savannah',
        vol: 0.7,
        every: 9,
        jitter: 4,
        chance: 85,
        rPitch: 3,
        rVol: 0.3,
        hourCurve: [[11, 1.0], [17, 0.8], [22, 0.4]]
      }
    ]
  });
  syncSceneFields();
  renderTracks();
  updateSoundscapeSim();
  changed();
  smsg('Loaded Step A4 Demo Scene: Hyperjungle & Savannah crossfade ready. Press "Play scene" and drag the blend slider!');
}

if ($('sc-biome-blend')) $('sc-biome-blend').oninput = updateSoundscapeSim;
if ($('sc-hour')) $('sc-hour').oninput = updateSoundscapeSim;
if ($('sc-rain')) $('sc-rain').oninput = updateSoundscapeSim;
if ($('sc-wind')) $('sc-wind').oninput = updateSoundscapeSim;
if ($('sc-blend-jungle')) $('sc-blend-jungle').onclick = () => { $('sc-biome-blend').value = 0.0; updateSoundscapeSim(); };
if ($('sc-blend-mid')) $('sc-blend-mid').onclick = () => { $('sc-biome-blend').value = 0.5; updateSoundscapeSim(); };
if ($('sc-blend-savannah')) $('sc-blend-savannah').onclick = () => { $('sc-biome-blend').value = 1.0; updateSoundscapeSim(); };

/* ---------- multi-area & biome blender logic ---------- */
const knownAreaColors = {
  'ancients-valley': '#f59e0b',
  'hyperjungle': '#10b981',
  'savannah': '#eab308',
  'nwlowlands': '#38bdf8',
  'swlowlands': '#34d399',
  'nhighlands': '#818cf8',
  'shighlands': '#a78bfa',
  'ehighlands': '#fb923c',
  'swhighlands': '#8b5cf6',
  'badlands': '#d97706',
  'sebasin': '#f59e0b',
  'outland': '#84cc16',
  'riftrim': '#f43f5e',
  'riftfloor': '#e11d48',
  'riftvalleys': '#be123c',
  'godthrone': '#dc2626',
  'airlessrim': '#94a3b8',
  'nwouterwall': '#60a5fa',
  'farside': '#2dd4bf',
  'wouterwall': '#ef4444',
  'korona': '#c084fc',
  'eastabyss': '#6366f1',
  'arcology': '#38bdf8',
  'underground': '#78716c',
  'floodlands': '#0284c7',
  'volcano': '#b91c1c',
  'caustic-catch': '#14b8a6',
  'the-cut': '#f97316',
  'ring-sea': '#06b6d4',
  'ruins': '#ec4899',
  'canyon': '#059669',
  'lake': '#0284c7',
  'all': '#64748b'
};

function getActiveSceneAreas() {
  const areas = new Set();
  (scene.tracks || []).forEach(t => {
    const b = (t.biome || '').toLowerCase().trim();
    if (b && b !== 'all' && b !== 'both') areas.add(b);
  });
  if (!areas.size) {
    areas.add('hyperjungle');
    areas.add('savannah');
  }
  return Array.from(areas);
}

function updateAreaBlendSliders() {
  const box = $('sc-area-sliders-box');
  if (!box) return;
  const active = getActiveSceneAreas();
  // Preserve existing slider values if already present
  const currentValues = {};
  box.querySelectorAll('input[type=range]').forEach(inp => {
    currentValues[inp.dataset.area] = inp.value;
  });

  box.textContent = '';
  active.forEach(area => {
    const col = knownAreaColors[area] || 'var(--lit)';
    const val = currentValues[area] != null ? currentValues[area] : (area === 'ancients-valley' || area === 'hyperjungle' ? '1.0' : '0.5');

    const card = el('div', '', '');
    card.style.background = 'rgba(255,255,255,0.03)';
    card.style.border = '1px solid var(--line)';
    card.style.borderRadius = '6px';
    card.style.padding = '8px 10px';
    card.style.display = 'grid';
    card.style.gap = '4px';

    const top = el('div', '', '');
    top.style.display = 'flex';
    top.style.justifyContent = 'space-between';
    top.style.alignItems = 'center';

    const lbl = el('strong', '', '<span style="display:inline-block; width:8px; height:8px; border-radius:50%; background:' + col + '; margin-right:6px;"></span>' + esc(area));
    lbl.style.fontSize = '12px';
    lbl.style.fontFamily = 'var(--mono)';

    const read = el('span', '', Math.round(+val * 100) + '%');
    read.id = 'sc-area-readout-' + area;
    read.style.font = '600 12px var(--mono)';
    read.style.color = col;

    top.append(lbl, read);

    const row = el('div', '', '');
    row.style.display = 'flex';
    row.style.alignItems = 'center';
    row.style.gap = '6px';

    const rng = el('input');
    rng.type = 'range';
    rng.id = 'sc-area-weight-' + area;
    rng.dataset.area = area;
    rng.min = '0';
    rng.max = '1';
    rng.step = '0.05';
    rng.value = val;
    rng.style.flex = '1';
    rng.oninput = () => {
      read.textContent = Math.round(+rng.value * 100) + '%';
      updateSoundscapeSim();
    };

    const b100 = el('button', 'btn mini', '100%');
    b100.type = 'button';
    b100.onclick = () => { rng.value = 1.0; read.textContent = '100%'; updateSoundscapeSim(); };

    const b0 = el('button', 'btn mini', '0%');
    b0.type = 'button';
    b0.onclick = () => { rng.value = 0.0; read.textContent = '0%'; updateSoundscapeSim(); };

    row.append(rng, b100, b0);
    card.append(top, row);
    box.appendChild(card);
  });
}

function loadAncientsValleyDemoScene() {
  stopScene();
  scene = cleanScene({
    name: "Ancient's Valley Basin & Ruins Overlay",
    length: 75,
    seamless: true,
    xf: 3.5,
    fadeIn: 2.5,
    fadeOut: 2.5,
    master: 0.92,
    seed: 42007,
    tracks: [
      {
        id: 'av-relic-hum',
        src: { clip: 'adobe-drone-production-element-imaging-alien-bed-01', name: 'Ancient Relic Harmonic Resonance Bed', start: 0, end: 0 },
        mode: 'bed',
        biome: 'ancients-valley',
        vol: 0.75,
        loopXf: 2
      },
      {
        id: 'av-lake-wash',
        src: { clip: 'adobe-ambience-ocean-shore-01', name: '17m Terminal Lake Wash & Surf', start: 0, end: 0 },
        mode: 'bed',
        biome: 'ancients-valley',
        vol: 0.65,
        loopXf: 2
      },
      {
        id: 'av-canyon-wind',
        src: { clip: 'adobe-ambience-nature-field-windy-02', name: 'Outer Wall Slump Canyon Wind', start: 0, end: 0 },
        mode: 'bed',
        biome: 'ancients-valley',
        vol: 0.70,
        loopXf: 2,
        weatherCurve: { wind: [[0, 0.4], [2, 1.0]] }
      },
      {
        id: 'av-highlands-cascade',
        src: { clip: 'mixkit-calm-thunderstorm-jungle-2415', name: 'SW Highlands Rain Wall & Cascade Roar', start: 0, end: 0 },
        mode: 'bed',
        biome: 'swhighlands',
        vol: 0.68,
        loopXf: 2,
        weatherCurve: { rain: [[0, 0.5], [1, 1.0]] }
      },
      {
        id: 'av-reactor-surge',
        src: { clip: 'adobe-drone-production-element-imaging-flange-low-tones-electrical-hum-01', name: 'Flanged Arcology Reactor Harmonic Hum', start: 0, end: 0 },
        mode: 'events',
        biome: 'ancients-valley',
        first: 3,
        every: 14,
        jitter: 4,
        vol: 0.82,
        rPitch: 1.5,
        rVol: 0.2
      },
      {
        id: 'av-pneumatic-vent',
        src: { clip: 'adobe-industry-tool-air-compressor-blow-air-quick-01', name: 'Pneumatic Pressure Relief Valve & Servo Vent', start: 0, end: 0 },
        mode: 'events',
        biome: 'ancients-valley',
        first: 1,
        every: 8,
        jitter: 3,
        vol: 0.75,
        pitch: -3,
        rVol: 0.25
      },
      {
        id: 'av-ancient-horn',
        src: { clip: 'sfxmint-war-horn-02', name: 'Distant Solitary Ancient Horn Echo', start: 0, end: 0 },
        mode: 'events',
        biome: 'ancients-valley',
        first: 18,
        every: 24,
        jitter: 8,
        vol: 0.78,
        verb: 0.35
      },
      {
        id: 'av-mutant-screech',
        src: { clip: 'adobe-horror-beast-screech-01', name: 'Valley Mutant Predator Screech', start: 0, end: 0 },
        mode: 'events',
        biome: 'ancients-valley',
        first: 10,
        every: 20,
        jitter: 6,
        vol: 0.60,
        rPitch: 2.0
      }
    ]
  });

  syncSceneFields();
  updateAreaBlendSliders();
  renderTracks();
  updateSoundscapeSim();
  changed();
  smsg('Loaded Ancient\'s Valley Basin & Ruins Soundscape: Relic resonance, pneumatic vents, lake wash, and highland cascades ready!');
}

if ($('sc-load-a4-demo')) $('sc-load-a4-demo').onclick = loadA4DemoScene;
if ($('sc-load-ancients')) $('sc-load-ancients').onclick = loadAncientsValleyDemoScene;
if ($('sc-preset-ancients')) $('sc-preset-ancients').onclick = () => {
  const av = $('sc-area-weight-ancients-valley'), hl = $('sc-area-weight-swhighlands');
  if (av) { av.value = 1.0; const r = $('sc-area-readout-ancients-valley'); if (r) r.textContent = '100%'; }
  if (hl) { hl.value = 0.0; const r = $('sc-area-readout-swhighlands'); if (r) r.textContent = '0%'; }
  updateSoundscapeSim();
};
if ($('sc-preset-border')) $('sc-preset-border').onclick = () => {
  const av = $('sc-area-weight-ancients-valley'), hl = $('sc-area-weight-swhighlands');
  if (av) { av.value = 0.5; const r = $('sc-area-readout-ancients-valley'); if (r) r.textContent = '50%'; }
  if (hl) { hl.value = 0.5; const r = $('sc-area-readout-swhighlands'); if (r) r.textContent = '50%'; }
  updateSoundscapeSim();
};
if ($('sc-add-area-btn')) $('sc-add-area-btn').onclick = () => {
  const inp = $('sc-add-area-input');
  if (!inp || !inp.value.trim()) return;
  const tag = inp.value.trim().toLowerCase().replace(/[^a-z0-9_-]/g, '-');
  inp.value = '';
  // Append as a dummy or add to first track if not present
  if (scene.tracks.length > 0 && !scene.tracks.some(t => t.biome === tag)) {
    scene.tracks[0].biome = tag;
  }
  updateAreaBlendSliders();
  renderTracks();
  updateSoundscapeSim();
};
updateAreaBlendSliders();



/* ---------- step A5: music director & simulator ---------- */
let msState = null;
let msTimeline = [];
let msLiveAudioNodes = [];
let msAuditioning = false;

function initMusicState() {
  if (!window.KMUSIC) return;
  const seed = +$('ms-seed').value || 424242;
  msState = KMUSIC.createState(seed, { minSilence: 180, maxSilence: 600 });
  msTimeline = [];
  const logEl = $('ms-log');
  if (logEl) logEl.innerHTML = '<li>[00:00:00] Director initialized with seed ' + seed + '. Waiting for simulation step.</li>';
  updateMusicUI([]);
}

function updateMusicUI(commands) {
  if (!msState) return;
  const s = msState;
  const badge = $('ms-badge');
  const title = $('ms-title');
  const stemsList = $('ms-stems-list');
  const duckVal = $('ms-duck-val');
  const duckFill = $('ms-duck-fill');
  const clockEl = $('ms-clock');

  // Clock
  const hrs = Math.floor(s.time / 3600);
  const mins = Math.floor((s.time % 3600) / 60);
  const secs = Math.floor(s.time % 60);
  const gameHour = +$('ms-hour').value;
  clockEl.textContent = 'Sim Time: ' + String(hrs).padStart(2,'0') + ':' + String(mins).padStart(2,'0') + ':' + String(secs).padStart(2,'0') + ' (Hour ' + gameHour.toFixed(1) + ')';

  // Duck meter
  const pct = Math.round(s.busDuck * 100);
  const db = (20 * Math.log10(Math.max(0.01, s.busDuck))).toFixed(1);
  duckVal.textContent = pct + '% (' + (db >= 0 ? '0 dB' : db + ' dB') + ')';
  duckFill.style.width = pct + '%';
  duckFill.style.background = s.busDuck < 0.6 ? '#ef4444' : s.busDuck < 0.9 ? '#5eb4ef' : 'var(--accent)';

  // Badge & Title & Stems
  stemsList.textContent = '';
  if (s.combat.active) {
    if (s.combat.holdTimer > 0) {
      badge.className = 'music-badge hold';
      badge.textContent = 'COMBAT HOLD';
      title.textContent = 'Combat Tail (' + s.combat.holdTimer.toFixed(1) + 's hold remaining)';
    } else {
      badge.className = 'music-badge combat';
      badge.textContent = 'COMBAT ' + (s.combat.intensity === 2 ? 'BATTLE' : 'SKIRMISH');
      title.textContent = s.combat.currentBeatId + ' (Intensity ' + s.combat.intensity + ')';
    }
    s.combat.activeStems.forEach(stem => {
      const p = el('span', 'music-stem-pill active', esc(stem));
      stemsList.appendChild(p);
    });
  } else if (s.activeAmbient) {
    badge.className = 'music-badge ambient';
    badge.textContent = 'AMBIENT';
    const rem = Math.max(0, s.activeAmbient.dur - s.activeAmbient.elapsed).toFixed(0);
    title.textContent = s.activeAmbient.pieceId + ' (' + rem + 's left)';
    s.activeAmbient.stems.forEach(stem => {
      const p = el('span', 'music-stem-pill active', esc(stem.role + ': ' + stem.id));
      stemsList.appendChild(p);
    });
  } else {
    badge.className = 'music-badge silence';
    badge.textContent = 'SILENCE';
    const nextIn = Math.max(0, s.silenceTimer).toFixed(0);
    title.textContent = 'Sparse Silence (Next piece in ~' + Math.floor(nextIn / 60) + 'm ' + (nextIn % 60) + 's)';
    stemsList.appendChild(el('span', 'music-stem-pill', 'None (Natural ambience active)'));
  }

  // Append to decision log
  if (commands && commands.length > 0) {
    const logEl = $('ms-log');
    commands.forEach(cmd => {
      const li = el('li');
      const timeStr = '[' + String(hrs).padStart(2,'0') + ':' + String(mins).padStart(2,'0') + ':' + String(secs).padStart(2,'0') + '] ';
      if (cmd.type === 'start_ambient') {
        li.innerHTML = '<span style="color:#5eb4ef;">' + timeStr + 'START AMBIENT: ' + esc(cmd.pieceId) + '</span> (stems: ' + cmd.stems.map(s => s.role).join(', ') + ')';
      } else if (cmd.type === 'stop_ambient') {
        li.innerHTML = '<span style="color:#78a994;">' + timeStr + 'STOP AMBIENT: ' + esc(cmd.pieceId) + '</span>';
      } else if (cmd.type === 'start_combat_beat') {
        li.innerHTML = '<span style="color:#ef4444; font-weight:700;">' + timeStr + 'START COMBAT (Intensity ' + cmd.intensity + '): ' + esc(cmd.beatId) + '</span>';
      } else if (cmd.type === 'update_combat_stems') {
        li.innerHTML = '<span style="color:#f5b041;">' + timeStr + 'COMBAT INTENSITY -> ' + cmd.intensity + '</span> (added: ' + cmd.addStems.map(s => s.role).join(', ') + ')';
      } else if (cmd.type === 'stop_combat_beat') {
        li.innerHTML = '<span style="color:#f5b041;">' + timeStr + 'STOP COMBAT: Tail hit played, combat ended</span>';
      } else if (cmd.type === 'duck_bus') {
        li.innerHTML = '<span style="color:#a78bfa;">' + timeStr + 'DUCK BUS: ' + cmd.bus + ' -> ' + Math.round(cmd.targetGain * 100) + '% (' + cmd.fadeTime + 's fade)</span>';
      } else if (cmd.type === 'set_snapshot') {
        li.innerHTML = '<span style="color:#e2e8f0;">' + timeStr + 'SNAPSHOT -> ' + cmd.snapshot + '</span>';
      }
      if (logEl.firstChild) logEl.insertBefore(li, logEl.firstChild);
      else logEl.appendChild(li);
    });
    while (logEl.children.length > 80) logEl.removeChild(logEl.lastChild);
  }
}

function getMusicInputs() {
  const biome = $('ms-biome') ? $('ms-biome').value : 'hyperjungle';
  const hour = +($('ms-hour') ? $('ms-hour').value : 5.0);
  const rain = +($('ms-rain') ? $('ms-rain').value : 0);
  const wind = +($('ms-wind') ? $('ms-wind').value : 0.3);
  const indoors = $('ms-indoors') ? $('ms-indoors').checked : false;
  const frequency = +($('ms-freq') ? $('ms-freq').value : 1.0);
  const combatIntensity = +$('ms-combat-grp').dataset.intensity || 0;
  const pieces = DATA.music ? DATA.music.pieces : [];
  const combatBeats = DATA.music ? DATA.music.combatBeats : [];

  return {
    biomes: { [biome]: 1.0 },
    hour,
    weather: { rain, wind, fog: 0 },
    indoors,
    combatIntensity,
    region: biome + '.region_' + Math.floor(hour / 4),
    frequency,
    pieces,
    combatBeats
  };
}

function stepMusicDirector(dt) {
  if (!msState || !window.KMUSIC) initMusicState();
  const inputs = getMusicInputs();
  const res = KMUSIC.step(msState, inputs, dt);
  msState = res.state;
  updateMusicUI(res.commands);

  // Advance game hour slider slightly during stepped simulation
  const hEl = $('ms-hour');
  if (hEl) {
    const nextH = (parseFloat(hEl.value) + (dt / 3600)) % 24;
    hEl.value = Math.round(nextH * 100) / 100;
    syncMusicLabels();
  }
}

function syncMusicLabels() {
  if ($('ms-hour-lbl')) $('ms-hour-lbl').textContent = (+($('ms-hour').value)).toFixed(1) + ':00';
  if ($('ms-rain-lbl')) $('ms-rain-lbl').textContent = Math.round(+($('ms-rain').value) * 100) + '%';
  if ($('ms-wind-lbl')) $('ms-wind-lbl').textContent = (+($('ms-wind').value)).toFixed(1);
  if ($('ms-freq-lbl')) $('ms-freq-lbl').textContent = (+($('ms-freq').value)).toFixed(2) + 'x';
}

function drawMusicTimeline(timeline) {
  const cv = $('music-timeline');
  if (!cv) return;
  const dpr = window.devicePixelRatio || 1;
  const w = cv.clientWidth || 800, h = cv.clientHeight || 130;
  if (cv.width !== Math.round(w * dpr) || cv.height !== Math.round(h * dpr)) {
    cv.width = Math.round(w * dpr);
    cv.height = Math.round(h * dpr);
  }
  const ctx = cv.getContext('2d');
  ctx.save();
  ctx.scale(dpr, dpr);
  ctx.clearRect(0, 0, w, h);

  const totalSecs = 24 * 3600;
  const tx = t => (t / totalSecs) * w;

  // 1. Day / Night gradient sky band
  const skyH = 18;
  const grad = ctx.createLinearGradient(0, 0, w, 0);
  grad.addColorStop(0.00, '#0f172a'); // 00:00 Night
  grad.addColorStop(0.20, '#1e1b4b'); // 05:00 Pre-dawn
  grad.addColorStop(0.25, '#d97706'); // 06:00 Dawn
  grad.addColorStop(0.35, '#38bdf8'); // 08:00 Morning
  grad.addColorStop(0.50, '#60a5fa'); // 12:00 Midday
  grad.addColorStop(0.70, '#fb923c'); // 17:00 Sunset
  grad.addColorStop(0.80, '#4c1d95'); // 19:00 Dusk
  grad.addColorStop(1.00, '#0f172a'); // 24:00 Night
  ctx.fillStyle = grad;
  ctx.fillRect(0, 0, w, skyH);

  // Hour tick lines
  ctx.fillStyle = 'rgba(255, 255, 255, 0.4)';
  ctx.font = '10px var(--mono)';
  for (let hr = 0; hr <= 24; hr += 3) {
    const x = tx(hr * 3600);
    ctx.fillRect(x, skyH, 1, h - skyH);
    ctx.fillText(String(hr).padStart(2, '0') + ':00', x + 3, 13);
  }

  // Grid labels
  ctx.fillStyle = 'var(--muted)';
  ctx.fillText('Ambient Pieces', 8, 38);
  ctx.fillText('Combat Beats', 8, 70);
  ctx.fillText('Ambience Duck Curve (100% -> 50%)', 8, 102);

  if (!timeline || !timeline.length) {
    ctx.fillStyle = 'var(--muted)';
    ctx.font = '12px var(--mono)';
    ctx.textAlign = 'center';
    ctx.fillText('Click "Simulate 24-Hour Day" to compute and graph schedule', w / 2, h / 2 + 10);
    ctx.restore();
    return;
  }

  // Draw timeline events
  let activeAmbStart = null;
  let activeCombatStart = null;

  timeline.forEach(step => {
    step.commands.forEach(cmd => {
      if (cmd.type === 'start_ambient') activeAmbStart = step.t;
      if (cmd.type === 'stop_ambient' && activeAmbStart != null) {
        const x0 = tx(activeAmbStart), x1 = tx(step.t);
        ctx.fillStyle = 'rgba(56, 189, 248, 0.75)'; // Cyan
        ctx.fillRect(x0, 26, Math.max(3, x1 - x0), 16);
        ctx.strokeStyle = '#38bdf8';
        ctx.strokeRect(x0, 26, Math.max(3, x1 - x0), 16);
        activeAmbStart = null;
      }
      if (cmd.type === 'start_combat_beat') activeCombatStart = step.t;
      if (cmd.type === 'stop_combat_beat' && activeCombatStart != null) {
        const x0 = tx(activeCombatStart), x1 = tx(step.t);
        ctx.fillStyle = 'rgba(239, 68, 68, 0.85)'; // Crimson
        ctx.fillRect(x0, 56, Math.max(3, x1 - x0), 16);
        ctx.strokeStyle = '#ef4444';
        ctx.strokeRect(x0, 56, Math.max(3, x1 - x0), 16);
        activeCombatStart = null;
      }
    });
  });

  // Draw duck curve
  ctx.beginPath();
  ctx.strokeStyle = '#34d399'; // Emerald
  ctx.lineWidth = 1.5;
  timeline.forEach((step, idx) => {
    const x = tx(step.t);
    // duck 1.0 -> y=90, duck 0.5 -> y=118
    const y = 90 + (1.0 - step.busDuck) * 56;
    if (idx === 0) ctx.moveTo(x, y);
    else ctx.lineTo(x, y);
  });
  ctx.stroke();

  ctx.restore();
}

function runFullDaySim() {
  if (!window.KMUSIC || !DATA.music) return;
  const seed = +$('ms-seed').value || 424242;
  const pieces = DATA.music.pieces.map(KMUSIC.cleanPiece);
  const combatBeats = DATA.music.combatBeats.map(KMUSIC.cleanCombatBeat);
  const freq = +$('ms-freq').value || 1.0;

  const scenario = {
    dt: 5,
    startHour: 5.0,
    startBiomes: { [$('ms-biome').value]: 1.0 },
    frequency: freq,
    events: [
      { t: 7200, region: 'hyperjungle.canopy_lookout' },
      { t: 18000, biomes: { savannah: 1.0 }, region: 'savannah.scrub' },
      { t: 28800, combat: 1 },
      { t: 29100, combat: 2 },
      { t: 29700, combat: 0 },
      { t: 50400, weather: { rain: 0.8, wind: 1.5, fog: 0.2 } },
      { t: 72000, combat: 1 },
      { t: 72300, combat: 0 }
    ]
  };

  const sim = KMUSIC.simulateDay(seed, pieces, combatBeats, scenario);
  msTimeline = sim.timeline;
  msState = sim.finalState;

  $('ms-sim-stats').textContent = sim.stats.totalAmbientPieces + ' ambient pieces, ' +
    sim.stats.totalCombatEngagements + ' combat encounters, avg silence ' +
    sim.stats.avgSilenceSeconds + 's (' + (sim.stats.totalAmbienceDuckedSeconds / 60).toFixed(0) + ' min ducked)';

  drawMusicTimeline(sim.timeline);
  updateMusicUI(sim.timeline.slice(-8).flatMap(t => t.commands));
}

function renderMusicSim() {
  if (!msState) initMusicState();
  syncMusicLabels();
  drawMusicTimeline(msTimeline);
}

// Wire Music Tab Event Listeners
if ($('ms-hour')) $('ms-hour').oninput = () => { syncMusicLabels(); };
if ($('ms-rain')) $('ms-rain').oninput = () => { syncMusicLabels(); };
if ($('ms-wind')) $('ms-wind').oninput = () => { syncMusicLabels(); };
if ($('ms-freq')) $('ms-freq').oninput = () => { syncMusicLabels(); };

if ($('ms-h-dawn')) $('ms-h-dawn').onclick = () => { $('ms-hour').value = 6.0; syncMusicLabels(); };
if ($('ms-h-noon')) $('ms-h-noon').onclick = () => { $('ms-hour').value = 12.0; syncMusicLabels(); };
if ($('ms-h-dusk')) $('ms-h-dusk').onclick = () => { $('ms-hour').value = 19.0; syncMusicLabels(); };
if ($('ms-h-night')) $('ms-h-night').onclick = () => { $('ms-hour').value = 0.0; syncMusicLabels(); };

if ($('ms-c-0')) $('ms-c-0').onclick = () => setCombatIntensity(0);
if ($('ms-c-1')) $('ms-c-1').onclick = () => setCombatIntensity(1);
if ($('ms-c-2')) $('ms-c-2').onclick = () => setCombatIntensity(2);

function setCombatIntensity(val) {
  $('ms-combat-grp').dataset.intensity = val;
  ['ms-c-0', 'ms-c-1', 'ms-c-2'].forEach((id, i) => {
    $(id).setAttribute('aria-pressed', i === val);
  });
  stepMusicDirector(1.0);
}

if ($('ms-step-btn')) $('ms-step-btn').onclick = () => stepMusicDirector(10);
if ($('ms-hour-btn')) $('ms-hour-btn').onclick = () => { for (let i = 0; i < 72; i++) stepMusicDirector(50); };
if ($('ms-sim24-btn')) $('ms-sim24-btn').onclick = runFullDaySim;
if ($('ms-reset-btn')) $('ms-reset-btn').onclick = initMusicState;

if ($('ms-arrive-btn')) $('ms-arrive-btn').onclick = () => {
  if (!msState) initMusicState();
  const rId = 'region_' + Math.floor(Math.random() * 9999);
  const inputs = getMusicInputs();
  inputs.region = rId;
  const res = KMUSIC.step(msState, inputs, 1.0);
  msState = res.state;
  updateMusicUI(res.commands);
};

/* ================================================================= REGIONAL SOUNDTRACK & MUSIC DIRECTOR */

function ensureSoundtrackDefaults(stk) {
  if (!stk) return;
  if (!stk.bpm) stk.bpm = 120;
  if (!stk.meter) stk.meter = 4;
  if (!stk.quantize) stk.quantize = 'bar';
  if (!stk.transitions) {
    stk.transitions = {
      riserClip: 'adobe-production-element-title-transition-swell-01',
      riserLeadTime: 2.0,
      hitClip: 'adobe-production-element-title-transition-stab-dark-long-01',
      tailClip: 'adobe-production-element-title-transition-descend-01',
      vol: 0.90,
      autoOnCombat: true,
      autoOnXfade: true,
      filterSweep: true
    };
  } else {
    if (stk.transitions.vol == null) stk.transitions.vol = 0.90;
    if (stk.transitions.riserLeadTime == null) stk.transitions.riserLeadTime = 2.0;
    if (stk.transitions.autoOnCombat == null) stk.transitions.autoOnCombat = true;
    if (stk.transitions.autoOnXfade == null) stk.transitions.autoOnXfade = true;
    if (stk.transitions.filterSweep == null) stk.transitions.filterSweep = true;
  }
  if (!stk.bed) stk.bed = { major: {}, minors: [] };
  if (!stk.bed.major) stk.bed.major = {};
  if (stk.bed.major.speed == null) stk.bed.major.speed = 1.0;
  if (stk.bed.major.pitch == null) stk.bed.major.pitch = 0;
  if (!stk.bed.minors) stk.bed.minors = [];
  stk.bed.minors.forEach(m => {
    if (m.speed == null) m.speed = 1.0;
    if (m.pitch == null) m.pitch = 0;
  });
  ensureCombatTracks(stk.combat);
}

function ensureCombatTracks(combat) {
  if (!combat) return;
  if (!combat.dangerTracks) combat.dangerTracks = [];
  if (!combat.fullCombatTracks) combat.fullCombatTracks = [];
  if (combat.danger && combat.danger.clip && !combat.dangerTracks.some(t => t.clip === combat.danger.clip)) {
    combat.dangerTracks.push({
      id: uid(),
      clip: combat.danger.clip,
      name: 'Danger Skirmish Lead',
      vol: combat.danger.vol != null ? combat.danger.vol : 0.85,
      fadeIn: 3.0,
      fadeOut: 3.0
    });
  }
  if (combat.fullCombat && combat.fullCombat.clip && !combat.fullCombatTracks.some(t => t.clip === combat.fullCombat.clip)) {
    combat.fullCombatTracks.push({
      id: uid(),
      clip: combat.fullCombat.clip,
      name: 'Full Combat Battle Drums',
      vol: combat.fullCombat.vol != null ? combat.fullCombat.vol : 0.95,
      fadeIn: 2.0,
      fadeOut: 3.0
    });
  }
  if (combat.bedVol == null) combat.bedVol = 0.25;
  if (combat.envVol == null) combat.envVol = 0.35;
  if (combat.layerProgression == null) combat.layerProgression = true;
}


function registerAllCutsToClips() {
  const cuts = typeof localCuts !== 'undefined' ? [...(localCuts || []), ...(sharedCuts || [])] : [];
  cuts.forEach(cut => {
    if (!cut || !cut.id) return;
    const parent = (typeof CLIPS !== 'undefined' && CLIPS[cut.clip]) ? CLIPS[cut.clip] : ((typeof DATA !== 'undefined' && DATA.clips) ? DATA.clips.find(x => x.id === cut.clip) : null);
    const dur = Math.max(0.05, (cut.end || 0) - (cut.start || 0));
    CLIPS[cut.id] = {
      id: cut.id,
      title: cut.name || 'Saved Cut',
      name: cut.name || 'Saved Cut',
      category: (parent && parent.category) ? parent.category : 'cut',
      duration: dur,
      isCut: true,
      user: cut.by || (cut.local ? 'Saved locally' : 'Shared cut'),
      lic: parent ? (parent.lic || parent.license || 'CC') : 'Custom',
      license: parent ? (parent.lic || parent.license || 'CC') : 'Custom',
      origFile: parent ? parent.origFile : '',
      file: parent ? parent.file : '',
      cut: cut,
      loopStart: cut.loopStart || 0,
      loopEnd: cut.loopEnd || 0,
      fx: (cut && cut.fx) ? cut.fx : {}
    };
  });
}

function getClipOrCutMeta(id) {
  if (!id) return null;
  registerAllCutsToClips();
  if (typeof CLIPS !== 'undefined' && CLIPS[id]) return CLIPS[id];
  const catalogMatch = (typeof DATA !== 'undefined' && DATA.clips) ? DATA.clips.find(x => x.id === id) : null;
  if (catalogMatch) return catalogMatch;
  const cuts = typeof localCuts !== 'undefined' ? [...(localCuts || []), ...(sharedCuts || [])] : [];
  const cut = cuts.find(x => x.id === id);
  if (cut) {
    const parent = (typeof CLIPS !== 'undefined' && CLIPS[cut.clip]) ? CLIPS[cut.clip] : ((typeof DATA !== 'undefined' && DATA.clips) ? DATA.clips.find(x => x.id === cut.clip) : null);
    const dur = Math.max(0.05, (cut.end || 0) - (cut.start || 0));
    const meta = {
      id: cut.id,
      title: cut.name || 'Saved Cut',
      name: cut.name || 'Saved Cut',
      category: (parent && parent.category) ? parent.category : 'cut',
      duration: dur,
      isCut: true,
      user: cut.by || (cut.local ? 'Saved locally' : 'Shared cut'),
      lic: parent ? (parent.lic || parent.license || 'CC') : 'Custom',
      license: parent ? (parent.lic || parent.license || 'CC') : 'Custom',
      origFile: parent ? parent.origFile : '',
      file: parent ? parent.file : '',
      cut: cut,
      fx: (cut && cut.fx) ? cut.fx : {}
    };
    if (typeof CLIPS !== 'undefined') CLIPS[cut.id] = meta;
    return meta;
  }
  return null;
}

function getTrackEffectiveFx(item) {
  if (!item || !item.clip) return { speed: 1.0, pitch: 0, pitchVar: 0, pan: 0, panVar: 0, isRev: false, lowcut: 20, highcut: 20000, grit: 0, verb: 0.15 };
  const meta = getClipOrCutMeta(item.clip);
  const cut = meta ? (meta.cut || (meta.isCut ? meta : null)) : null;
  const cutFx = (cut && cut.fx) ? cut.fx : ((meta && meta.fx) ? meta.fx : {});

  // If item has an explicit user-adjusted pitch or non-zero pitch, use it;
  // otherwise inherit from cutFx (saved in the Cut tool)
  const pitch = (item.pitch != null && (item.__userPitch || item.pitch !== 0 || !cutFx.pitch))
    ? +item.pitch
    : (cutFx.pitch != null ? +cutFx.pitch : (item.pitch != null ? +item.pitch : 0));

  const speed = (item.speed != null && (item.__userSpeed || item.speed !== 1.0 || !cutFx.speed))
    ? +item.speed
    : (cutFx.speed != null ? +cutFx.speed : (item.speed != null ? +item.speed : 1.0));

  return {
    speed: speed,
    pitch: pitch,
    pitchVar: item.pitchVar != null ? +item.pitchVar : (cutFx.pitchVar != null ? +cutFx.pitchVar : 0),
    pan: item.pan != null ? +item.pan : (cutFx.pan != null ? +cutFx.pan : 0),
    panVar: item.panVar != null ? +item.panVar : (cutFx.panVar != null ? +cutFx.panVar : 0),
    isRev: item.reverse != null ? !!item.reverse : (cutFx.reverse != null ? !!cutFx.reverse : false),
    lowcut: item.lowcut != null ? +item.lowcut : (cutFx.lowcut != null ? +cutFx.lowcut : 20),
    highcut: item.highcut != null ? +item.highcut : (cutFx.highcut != null ? +cutFx.highcut : 20000),
    grit: item.grit != null ? +item.grit : (cutFx.grit != null ? +cutFx.grit : 0),
    verb: item.verb != null ? +item.verb : (cutFx.verb != null ? +cutFx.verb : 0.15),
  };
}

function fmtPan(v) {
  const n = +v || 0;
  if (Math.abs(n) < 0.03) return 'Center';
  if (n < 0) return Math.round(-n * 100) + '% L';
  return Math.round(n * 100) + '% R';
}

function fmtPanVar(v) {
  const n = +v || 0;
  if (n <= 0.01) return '0%';
  return '±' + Math.round(n * 100) + '%';
}

function fmtPitchVar(v) {
  const n = +v || 0;
  if (n <= 0.01) return '0 st';
  return '±' + n + ' st';
}



const LS_SOUNDTRACKS = 'krator_soundtracks';
const LS_SCENES_LOCAL = 'krator_audio_scenes';


const BIOME_PRESETS = {
  'nwlowlands': {
    id: 'nwlowlands',
    name: 'NW Lowlands (Western Plains & Meadow Winds)',
    category: 'biome',
    env: {
      duckVol: 0.35,
      tracks: [
        {
          id: 'env_nwl_wind',
          clip: 'adobe-ambience-nature-field-windy-02',
          name: 'Lowland Grassland Wind Bed',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        },
        {
          id: 'env_nwl_frogs',
          clip: 'dailysounds-frogs-trilling',
          name: 'Riverbed Frogs Trilling',
          vol: 0.55,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        },
        {
          id: 'env_nwl_crickets',
          clip: 'nps-crickets',
          name: 'Prairie Crickets Choir',
          vol: 0.50,
          continuous: true,
          stackable: true,
          fadeIn: 2.5,
          fadeOut: 2.5
        }
      ]
    },
    stings: [
      {
        id: 'sting_nwl_pluck',
        clip: 'kenney-jingles-pizzi-01',
        name: 'Meadow Pluck Sting',
        vol: 0.75,
        interval: 240,
        jitterPct: 40,
        chance: 80,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.6
      }
    ]
  },
  'swlowlands': {
    id: 'swlowlands',
    name: 'SW Lowlands (Warm Humid Marsh & Wetland Edge)',
    category: 'biome',
    env: {
      duckVol: 0.35,
      tracks: [
        {
          id: 'env_swl_swamp',
          clip: 'adobe-weather-ambience-after-rain-drizzle-distant-thunder-insects-swamp-01',
          name: 'Humid Marsh Edge & Distant Thunder',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 3.5,
          fadeOut: 3.5
        },
        {
          id: 'env_swl_insects',
          clip: 'pixabay-jungle-crickets-noise-408791',
          name: 'Wetland Insects Chorus',
          vol: 0.55,
          continuous: true,
          stackable: true,
          fadeIn: 2.5,
          fadeOut: 2.5
        }
      ]
    },
    stings: [
      {
        id: 'sting_swl_frog',
        clip: 'dailysounds-frogs-trilling',
        name: 'Marsh Bullfrog Call',
        vol: 0.80,
        interval: 180,
        jitterPct: 35,
        chance: 85,
        pitch: -2,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'nhighlands': {
    id: 'nhighlands',
    name: 'N Highlands (Cold Dry Steppe & Mountain Winds)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_nh_wind',
          clip: 'lotsofsounds-fs-69512',
          name: 'High Steppe Winter Wind Whistling',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        },
        {
          id: 'env_nh_field',
          clip: 'adobe-ambience-nature-field-windy-02',
          name: 'Mountain Pass Draft',
          vol: 0.60,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_nh_cicada',
        clip: 'freesound-desert-night-cicadas-dune-crickets',
        name: 'Highland Dune Cicadas',
        vol: 0.75,
        interval: 260,
        jitterPct: 40,
        chance: 80,
        pitch: 1,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'shighlands': {
    id: 'shighlands',
    name: 'S Highlands (Torrential Rain Wall & Cascade Roar)',
    category: 'biome',
    env: {
      duckVol: 0.35,
      tracks: [
        {
          id: 'env_sh_cascade',
          clip: 'mixkit-calm-thunderstorm-jungle-2415',
          name: 'Rain Wall & Cascade Torrent Roar',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 3.5,
          fadeOut: 3.5
        },
        {
          id: 'env_sh_wind',
          clip: 'adobe-ambience-nature-field-windy-02',
          name: 'Crag Mountain Gust Bed',
          vol: 0.60,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_sh_splash',
        clip: 'adobe-liquid-mud-dropped-wet-splash-hard-03',
        name: 'Cliff Splash & Wet Landslide',
        vol: 0.80,
        interval: 200,
        jitterPct: 40,
        chance: 80,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.6
      }
    ]
  },
  'ehighlands': {
    id: 'ehighlands',
    name: 'E Highlands (Inner Wall Altiplano & Banded Rock)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_eh_wind',
          clip: 'adobe-ambience-nature-field-windy-02',
          name: 'Altiplano Dry East Wind Bed',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        },
        {
          id: 'env_eh_cicada',
          clip: 'ia-cicada-loud-song',
          name: 'Banded Rock Cicada Drone',
          vol: 0.55,
          continuous: true,
          stackable: true,
          fadeIn: 2.5,
          fadeOut: 2.5
        }
      ]
    },
    stings: [
      {
        id: 'sting_eh_pluck',
        clip: 'kenney-jingles-pizzi-01',
        name: 'High Altiplano Pluck',
        vol: 0.75,
        interval: 240,
        jitterPct: 40,
        chance: 80,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'badlands': {
    id: 'badlands',
    name: 'Badlands (Scablands, Coulees & Desolate Basalt)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_bl_wind',
          clip: 'adobe-ambience-nature-field-windy-02',
          name: 'Coulee Canyon Dry Gale Bed',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        },
        {
          id: 'env_bl_rattle',
          clip: 'lotsofsounds-fs-268580',
          name: 'Scabland Rattle Shaker Ambience',
          vol: 0.55,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_bl_pluck',
        clip: 'lotsofsounds-fs-260873',
        name: 'Badland Desolate Pluck Motif',
        vol: 0.80,
        interval: 220,
        jitterPct: 35,
        chance: 85,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'sebasin': {
    id: 'sebasin',
    name: 'SE Basin (Salt Flats, Ancient Dam Breach & Dry Lakes)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_seb_wind',
          clip: 'adobe-ambience-nature-field-windy-02',
          name: 'Salt Flat Basin Hollow Draft',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 3.5,
          fadeOut: 3.5
        },
        {
          id: 'env_seb_glass',
          clip: 'lotsofsounds-fs-322990',
          name: 'Dry Lakebed Glass Aquaphone Resonance',
          vol: 0.60,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_seb_bowl',
        clip: 'lotsofsounds-fs-204915',
        name: 'Salt Basin Singing Bowl Shimmer',
        vol: 0.80,
        interval: 280,
        jitterPct: 40,
        chance: 85,
        pitch: 0,
        pitchVar: 1.5,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'outland': {
    id: 'outland',
    name: 'Outland (Endless Frontier Savanna & Beast Herds)',
    category: 'biome',
    env: {
      duckVol: 0.35,
      tracks: [
        {
          id: 'env_out_wind',
          clip: 'adobe-ambience-nature-field-windy-02',
          name: 'Frontier Open Horizon Prairie Wind',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        },
        {
          id: 'env_out_herd',
          clip: 'adobe-aurochs-bison-herd',
          name: 'Wandering Aurochs Beast Herd Distant Shuffling',
          vol: 0.60,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_out_pluck',
        clip: 'kenney-jingles-pizzi-01',
        name: 'Outland Horizon Pluck',
        vol: 0.75,
        interval: 260,
        jitterPct: 40,
        chance: 80,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'riftrim': {
    id: 'riftrim',
    name: 'Rift Rim (Precipitous Cliff Edge & Thermal Updrafts)',
    category: 'biome',
    env: {
      duckVol: 0.35,
      tracks: [
        {
          id: 'env_rr_rumble',
          clip: 'adobe-drone-production-element-imaging-atonal-steady-constant-heavy-rumble-0',
          name: 'Yawning Tectonic Void Low Rumble',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        },
        {
          id: 'env_rr_wind',
          clip: 'adobe-ambience-nature-field-windy-02',
          name: 'Precipice Updraft Gale Bed',
          vol: 0.65,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_rr_clatter',
        clip: 'lotsofsounds-fs-103998',
        name: 'Gorge Rock Clatter',
        vol: 0.80,
        interval: 160,
        jitterPct: 35,
        chance: 85,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.6
      }
    ]
  },
  'riftfloor': {
    id: 'riftfloor',
    name: 'Rift Floor (Subterranean Depths & High Pressure Magma)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_rf_tunnel',
          clip: 'lotsofsounds-fs-260999',
          name: 'Rift Floor Deep Ambient Sub-Bass Drone',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        },
        {
          id: 'env_rf_boiling',
          clip: 'lotsofsounds-fs-366159',
          name: 'Atmospheric Heavy Pressure & Boiling Mud',
          vol: 0.65,
          continuous: true,
          stackable: true,
          fadeIn: 3.5,
          fadeOut: 3.5
        }
      ]
    },
    stings: [
      {
        id: 'sting_rf_vent',
        clip: 'lotsofsounds-fs-222642',
        name: 'Subterranean Sulfur Eruption Roar',
        vol: 0.85,
        interval: 180,
        jitterPct: 40,
        chance: 90,
        pitch: -2,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'riftvalleys': {
    id: 'riftvalleys',
    name: 'Rift Valleys (Extradimensional Screech & Unearthly Dissonance)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_rv_screech',
          clip: 'lotsofsounds-fs-197302',
          name: 'Bowed Metal Extradimensional Screech Drone',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        },
        {
          id: 'env_rv_pressure',
          clip: 'lotsofsounds-fs-213914',
          name: 'Submerged Distortion Cello Pressure',
          vol: 0.65,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_rv_alien',
        clip: 'pixabay-robo-alien-menace_cybernetic-alien-creature_fnx-sound-28',
        name: 'Extradimensional Reptilian Menace',
        vol: 0.85,
        interval: 180,
        jitterPct: 35,
        chance: 85,
        pitch: -1,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'godthrone': {
    id: 'godthrone',
    name: 'Godthrone (Titanium Shield Volcano Caldera & Thermal Roar)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_gt_boiling',
          clip: 'lotsofsounds-fs-366159',
          name: 'Titanium Shield Volcano Magma Rumble',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        },
        {
          id: 'env_gt_fire',
          clip: 'lotsofsounds-fs-363092',
          name: 'Thermal Caldera Heat & Log Fire Crackle',
          vol: 0.60,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_gt_vent',
        clip: 'lotsofsounds-fs-222642',
        name: 'Summit Vent Eruption Roar',
        vol: 0.85,
        interval: 160,
        jitterPct: 35,
        chance: 90,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      },
      {
        id: 'sting_gt_anvil',
        clip: 'lotsofsounds-fs-703642',
        name: 'Godthrone Anvil Hammer Strikes',
        vol: 0.80,
        interval: 220,
        jitterPct: 40,
        chance: 85,
        pitch: 0,
        pitchVar: 1.5,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'airlessrim': {
    id: 'airlessrim',
    name: 'Airless Rim (Class O Vacuum Wall & Suit Radio Hum)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_ar_breath',
          clip: 'adobe-human-breathe-through-tube-01',
          name: 'Suit Respiration & Vacuum Atmosphere Hum',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        },
        {
          id: 'env_ar_static',
          clip: 'lotsofsounds-fs-326869',
          name: 'Cosmic Static & Space Modular Noise',
          vol: 0.55,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_ar_ping',
        clip: 'lotsofsounds-fs-215415',
        name: 'Cosmic Sonar Telemetry Ping',
        vol: 0.80,
        interval: 220,
        jitterPct: 35,
        chance: 85,
        pitch: 0,
        pitchVar: 1.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'nwouterwall': {
    id: 'nwouterwall',
    name: 'NW Outer Wall (Yeti Kingdom Glacial Battlements & Ice Howl)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_nwo_wind',
          clip: 'lotsofsounds-fs-69512',
          name: 'Freezing Blizzard Mountain Howl',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        },
        {
          id: 'env_nwo_glass',
          clip: 'lotsofsounds-fs-322990',
          name: 'Glacial Ice Memory Aquaphone Drone',
          vol: 0.65,
          continuous: true,
          stackable: true,
          fadeIn: 3.5,
          fadeOut: 3.5
        }
      ]
    },
    stings: [
      {
        id: 'sting_nwo_yeti',
        clip: 'adobe-horror-water-creature-gurgling-01',
        name: 'Distant Yeti Frost Roar',
        vol: 0.80,
        interval: 200,
        jitterPct: 40,
        chance: 85,
        pitch: -2,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.6
      }
    ]
  },
  'farside': {
    id: 'farside',
    name: 'Farside (Farport Ocean Coast & Alien Marine Flora)',
    category: 'biome',
    env: {
      duckVol: 0.35,
      tracks: [
        {
          id: 'env_far_surf',
          clip: 'adobe-ambience-ocean-shore-01',
          name: 'Heavy Ocean Surf & Coastal Gale Bed',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 3.5,
          fadeOut: 3.5
        },
        {
          id: 'env_far_rain',
          clip: 'adobe-weather-ambience-after-rain-drizzle-distant-thunder-insects-swamp-01',
          name: 'Coastal Rain & Maritime Drizzle',
          vol: 0.60,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_far_pluck',
        clip: 'kenney-jingles-pizzi-01',
        name: 'Farport Harbor Pluck Sting',
        vol: 0.75,
        interval: 220,
        jitterPct: 40,
        chance: 80,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'wouterwall': {
    id: 'wouterwall',
    name: 'W Outer Wall (Loess Slump Terraces & Box Canyon Wind)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_wow_wind',
          clip: 'adobe-ambience-nature-field-windy-02',
          name: 'Slump Canyon Heavy Wind Bed',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        },
        {
          id: 'env_wow_hum',
          clip: 'adobe-drone-production-element-imaging-flange-low-tones-electrical-hum-01',
          name: 'Flanged Arcology Loess Harmonic Hum',
          vol: 0.60,
          continuous: true,
          stackable: true,
          fadeIn: 3.5,
          fadeOut: 3.5
        }
      ]
    },
    stings: [
      {
        id: 'sting_wow_rock',
        clip: 'adobe-weapon-broad-sword-drop-on-stone-01',
        name: 'Box Canyon Sturzstrom Rockfall',
        vol: 0.80,
        interval: 180,
        jitterPct: 35,
        chance: 85,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.6
      }
    ]
  },
  'swhighlands': {
    id: 'swhighlands',
    name: 'SW Highlands (Fungal Forest, Landslide Lake & Rain Wall)',
    category: 'biome',
    env: {
      duckVol: 0.35,
      tracks: [
        {
          id: 'env_swh_cascade',
          clip: 'mixkit-calm-thunderstorm-jungle-2415',
          name: 'SW Highlands Rain Wall & Cascade Roar',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 3.5,
          fadeOut: 3.5
        },
        {
          id: 'env_swh_frogs',
          clip: 'dailysounds-frogs-trilling',
          name: 'Wet Fungal Forest Frogs',
          vol: 0.60,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_swh_stomp',
        clip: 'lotsofsounds-fs-180015',
        name: 'Mycelial Underground Stomp Pulse',
        vol: 0.85,
        interval: 200,
        jitterPct: 35,
        chance: 85,
        pitch: -1,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'korona': {
    id: 'korona',
    name: 'Korona (Volcanic Corona Tepuis & Tonal Winds)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_kor_synth',
          clip: 'lotsofsounds-fs-722399',
          name: 'Luminous Mystical Corona Atmospheric Pad',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        },
        {
          id: 'env_kor_voice',
          clip: 'lotsofsounds-fs-476663',
          name: 'Tonal Syllable Wind Whispers',
          vol: 0.55,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_kor_telemetry',
        clip: 'lotsofsounds-fs-414402',
        name: 'Tepui Fissure Telemetry Whistle',
        vol: 0.80,
        interval: 180,
        jitterPct: 35,
        chance: 85,
        pitch: 1,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'eastabyss': {
    id: 'eastabyss',
    name: 'East Abyss (Yawning Bottomless Void & Abyss Wind)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_ea_rumble',
          clip: 'adobe-drone-production-element-imaging-atonal-steady-constant-heavy-rumble-0',
          name: 'Abyssal Bottomless Void Low Frequency Rumble',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 4.5,
          fadeOut: 4.5
        },
        {
          id: 'env_ea_tunnel',
          clip: 'lotsofsounds-fs-260999',
          name: 'Cavernous Sub-Bass Void Drone',
          vol: 0.65,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_ea_bowl',
        clip: 'lotsofsounds-fs-204915',
        name: 'Abyss Singing Bowl Chime',
        vol: 0.80,
        interval: 240,
        jitterPct: 40,
        chance: 85,
        pitch: -2,
        pitchVar: 1.5,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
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
  },
  'hyperjungle': {
    id: 'hyperjungle',
    name: 'Hyperjungle (Canopy & Night Crickets)',
    category: 'biome',
    env: {
      duckVol: 0.35,
      tracks: [
        {
          id: 'env_hj_canopy',
          clip: 'pixabay-rainforest-canopy-atmosphere-456937',
          name: 'Rainforest Canopy Atmosphere',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        },
        {
          id: 'env_hj_frogs',
          clip: 'dailysounds-frogs-trilling',
          name: 'Wetland Frogs Trilling',
          vol: 0.60,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        },
        {
          id: 'env_hj_crickets',
          clip: 'pixabay-jungle-crickets-noise-408791',
          name: 'Jungle Night Crickets',
          vol: 0.50,
          continuous: true,
          stackable: true,
          fadeIn: 2.5,
          fadeOut: 2.5
        }
      ]
    },
    stings: [
      {
        id: 'sting_hj_birds',
        clip: 'pixabay-tropical-birds-chirping-canopy-74552',
        name: 'Tropical Birds Canopy Call',
        vol: 0.80,
        interval: 180,
        jitterPct: 40,
        chance: 85,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.6
      }
    ]
  },
  'desert-highlands': {
    id: 'desert-highlands',
    name: 'Desert Highlands (Arid Scrub & Gale Wind)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_dh_wind',
          clip: 'adobe-ambience-nature-field-windy-02',
          name: 'Arid Prairie Gale Wind Bed',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        },
        {
          id: 'env_dh_cicadas',
          clip: 'freesound-desert-night-cicadas-dune-crickets',
          name: 'Dune Night Crickets & Cicadas',
          vol: 0.55,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_dh_rattle',
        clip: 'lotsofsounds-fs-268580',
        name: 'Desert Rattlesnake Rattle Buzz',
        vol: 0.75,
        interval: 240,
        jitterPct: 40,
        chance: 80,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'arcology': {
    id: 'arcology',
    name: 'Ancient Arcologies (Modular Synths & Telemetry)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_arc_modular',
          clip: 'lotsofsounds-fs-453199',
          name: 'Eurorack Modular Synth Pulse Loop',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        },
        {
          id: 'env_arc_static',
          clip: 'lotsofsounds-fs-326869',
          name: 'Modular Synth Static (Degraded Tape)',
          vol: 0.50,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        },
        {
          id: 'env_arc_geiger',
          clip: 'pixabay-sci-fi-geiger-mono-222759',
          name: 'Sci-Fi Geiger Radiation Detector',
          vol: 0.55,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_arc_telemetry',
        clip: 'lotsofsounds-fs-414402',
        name: 'Beep Machine Telemetry & Chirps',
        vol: 0.80,
        interval: 180,
        jitterPct: 35,
        chance: 90,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.6
      },
      {
        id: 'sting_arc_ping',
        clip: 'lotsofsounds-fs-215415',
        name: 'Synthesized Sonar Ping',
        vol: 0.75,
        interval: 300,
        jitterPct: 40,
        chance: 85,
        pitch: 0,
        pitchVar: 1.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'underground': {
    id: 'underground',
    name: 'Underground / Tungangs (Sub-Bass Drones & Rail Resonance)',
    category: 'biome',
    env: {
      duckVol: 0.35,
      tracks: [
        {
          id: 'env_ug_tunnel',
          clip: 'lotsofsounds-fs-260999',
          name: 'Tunnel Sub-Bass Ambient Dark Drone',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        },
        {
          id: 'env_ug_vents',
          clip: 'lotsofsounds-fs-615447',
          name: 'Whistling Ventilation Ducts',
          vol: 0.60,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        },
        {
          id: 'env_ug_train',
          clip: 'lotsofsounds-fs-166086',
          name: 'Desert Train Passing Rail Vibration',
          vol: 0.55,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_ug_anvil',
        clip: 'lotsofsounds-fs-703642',
        name: 'Medieval Blacksmith Anvil & Hammer',
        vol: 0.80,
        interval: 240,
        jitterPct: 40,
        chance: 80,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'floodlands': {
    id: 'floodlands',
    name: 'Ruined Floodlands & Dried Lakes (Bowed Aquaphone & Desolate Wind)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_fl_wind',
          clip: 'lotsofsounds-fs-69512',
          name: 'Winter Wind Whistling Desolate Expanse',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        },
        {
          id: 'env_fl_aquaphone',
          clip: 'lotsofsounds-fs-322990',
          name: 'Glass Aquaphone Drone (Ice & Water Memory)',
          vol: 0.65,
          continuous: true,
          stackable: true,
          fadeIn: 3.5,
          fadeOut: 3.5
        }
      ]
    },
    stings: [
      {
        id: 'sting_fl_bowl',
        clip: 'lotsofsounds-fs-204915',
        name: 'Tuned Singing Bowl Resonance',
        vol: 0.80,
        interval: 300,
        jitterPct: 40,
        chance: 85,
        pitch: 0,
        pitchVar: 1.5,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'volcano': {
    id: 'volcano',
    name: 'Throne Volcano (Boiling Acid & Log Fire Thermal Crackle)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_volc_rumble',
          clip: 'lotsofsounds-fs-366159',
          name: 'Underwater Boiling Acid / Low Earth Rumble',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        },
        {
          id: 'env_volc_fire',
          clip: 'lotsofsounds-fs-363092',
          name: 'Log Fire & Thermal Crackle',
          vol: 0.60,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_volc_vent',
        clip: 'lotsofsounds-fs-222642',
        name: 'Hydrothermal Vent Eruption Roar',
        vol: 0.85,
        interval: 180,
        jitterPct: 40,
        chance: 85,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'caustic-catch': {
    id: 'caustic-catch',
    name: 'Caustic Catch (Chemical Soup & Submerged Fluid Pressure)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_cc_bubbling',
          clip: 'lotsofsounds-fs-366159',
          name: 'Bubbling Chemical Acid Soup',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        },
        {
          id: 'env_cc_pressure',
          clip: 'lotsofsounds-fs-213914',
          name: 'Submerged Bowed Cello Fluid Pressure',
          vol: 0.65,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_cc_vent',
        clip: 'lotsofsounds-fs-222642',
        name: 'Chemical Geyser Burst',
        vol: 0.80,
        interval: 240,
        jitterPct: 40,
        chance: 80,
        pitch: -2,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'the-cut': {
    id: 'the-cut',
    name: 'The Cut (Cyclic Mechanical Clockwork & Precision Wood Clicks)',
    category: 'biome',
    env: {
      duckVol: 0.35,
      tracks: [
        {
          id: 'env_cut_clock',
          clip: 'lotsofsounds-fs-237210',
          name: 'Large Mechanical Clock (Cyclic Tick Loop)',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        },
        {
          id: 'env_cut_echo',
          clip: 'lotsofsounds-fs-450509',
          name: 'Clock Tick With Spatial Reverb',
          vol: 0.60,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_cut_wood',
        clip: 'lotsofsounds-fs-103998',
        name: 'Precision Wood Knocks',
        vol: 0.80,
        interval: 120,
        jitterPct: 30,
        chance: 90,
        pitch: 0,
        pitchVar: 1.0,
        pan: 0,
        panVar: 0.5
      },
      {
        id: 'sting_cut_bell',
        clip: 'lotsofsounds-fs-173932',
        name: 'Small Celestial Chime Ding',
        vol: 0.75,
        interval: 200,
        jitterPct: 40,
        chance: 85,
        pitch: 0,
        pitchVar: 1.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'ring-sea': {
    id: 'ring-sea',
    name: 'Ring Sea (Warm Coastal Shoreline Surf)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_rs_surf',
          clip: 'adobe-ambience-ocean-shore-01',
          name: 'Ocean Shoreline Waves Surf',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 3.5,
          fadeOut: 3.5
        }
      ]
    },
    stings: [
      {
        id: 'sting_rs_pluck',
        clip: 'kenney-jingles-pizzi-01',
        name: 'Warm Shoreline String Pluck',
        vol: 0.75,
        interval: 240,
        jitterPct: 40,
        chance: 80,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'savannah': {
    id: 'savannah',
    name: 'Great Savannah (Wilds & Gale Winds)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_sav_wind',
          clip: 'adobe-ambience-nature-field-windy-02',
          name: 'Savannah Grassland Wind',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_sav_cricket',
        clip: 'kenney-jingles-pizzi-01',
        name: 'Savannah Shrub Stalkers',
        vol: 0.75,
        interval: 300,
        jitterPct: 40,
        chance: 85,
        pitch: 0,
        pitchVar: 3.0,
        pan: 0,
        panVar: 0.7
      }
    ]
  }
};

const CULTURE_PRESETS = {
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
  },
  'iziz': {
    id: 'iziz',
    name: 'Iziz Arcology (Solo Violin Signature & Tension Ostinati)',
    category: 'culture',
    bed: {
      bpm: 110,
      meter: 4,
      quantize: 'bar',
      major: {
        clip: 'pixabay-mournful-violin1-77966',
        name: 'Iziz Mournful Solo Violin Theme',
        vol: 0.85,
        fadeIn: 5.0,
        fadeOut: 5.0,
        duty: 70,
        cycle: 90
      },
      minors: [
        {
          id: 'minor_iziz_flanger',
          clip: 'pixabay-el-violin-long-note-flanger-27946',
          name: 'Sustained Violin Air Flanger',
          vol: 0.65,
          fadeIn: 4.0,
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
          id: 'combat_iziz_danger',
          clip: 'lotsofsounds-fs-244417',
          name: 'Iziz Tense Violin Ostinato Loop',
          vol: 0.85,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_iziz_full',
          clip: 'pixabay-mournful-violin2-77967',
          name: 'Iziz Citadel Violin War Cadence',
          vol: 0.90,
          fadeIn: 2.0,
          fadeOut: 4.0
        }
      ]
    }
  },
  'voth': {
    id: 'voth',
    name: 'Voth (Traditional Wooden Flute & Low Bassoon Response)',
    category: 'culture',
    bed: {
      bpm: 104,
      meter: 4,
      quantize: 'bar',
      major: {
        clip: 'lotsofsounds-fs-401616',
        name: 'Thoughtful Wooden Flute Melody',
        vol: 0.85,
        fadeIn: 4.0,
        fadeOut: 4.0,
        duty: 65,
        cycle: 85
      },
      minors: [
        {
          id: 'minor_voth_bassoon',
          clip: 'lotsofsounds-fs-446613',
          name: 'B-Minor Bassoon & Clarinet Response Loop',
          vol: 0.70,
          fadeIn: 3.5,
          fadeOut: 3.5,
          lockedToMajor: false,
          chance: 85,
          every: 40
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
          id: 'combat_voth_danger',
          clip: 'fs-498407',
          name: 'Voth Low Reed Drone',
          vol: 0.80,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_voth_full',
          clip: 'pixabay-pressure-kick-beat-stem-125-bpm',
          name: 'Voth War Pulse',
          vol: 0.85,
          fadeIn: 2.0,
          fadeOut: 4.0
        }
      ]
    }
  },
  'beast-riders': {
    id: 'beast-riders',
    name: 'Beast Riders (Twang Banjo, Resonator Guitar & Mandolin)',
    category: 'culture',
    bed: {
      bpm: 116,
      meter: 4,
      quantize: 'bar',
      major: {
        clip: 'lotsofsounds-fs-671464',
        name: 'D Minor Banjo Strum Loop',
        vol: 0.85,
        fadeIn: 4.0,
        fadeOut: 4.0,
        duty: 70,
        cycle: 90
      },
      minors: [
        {
          id: 'minor_br_mandolin',
          clip: 'lotsofsounds-fs-545744',
          name: 'Acoustic Mandolin Porch Pluck',
          vol: 0.70,
          fadeIn: 3.5,
          fadeOut: 3.5,
          lockedToMajor: true,
          chance: 80,
          every: 45
        }
      ]
    },
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.20,
      envVol: 0.30,
      holdTail: 5.0,
      dangerTracks: [
        {
          id: 'combat_br_danger',
          clip: 'lotsofsounds-fs-320642',
          name: 'Processed Banjo Arpeggio Combat Loop',
          vol: 0.90,
          fadeIn: 2.5,
          fadeOut: 2.5
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_br_full',
          clip: 'pixabay-pressure-kick-beat-stem-125-bpm',
          name: 'Beast Riders Gallop Kick Beat',
          vol: 0.85,
          fadeIn: 2.0,
          fadeOut: 4.0
        }
      ]
    }
  },
  'scyvoi': {
    id: 'scyvoi',
    name: 'Scyvoi & Xanadu (Layered Throat Singing & Singing Bowls)',
    category: 'culture',
    bed: {
      bpm: 88,
      meter: 4,
      quantize: 'bar',
      major: {
        clip: 'lotsofsounds-fs-318638',
        name: 'Layered Throat Singing Overtone Drone',
        vol: 0.85,
        fadeIn: 6.0,
        fadeOut: 6.0,
        duty: 70,
        cycle: 90
      },
      minors: [
        {
          id: 'minor_scy_bowl',
          clip: 'lotsofsounds-fs-204915',
          name: 'Tuned Singing Bowl Harmonic Shimmer',
          vol: 0.65,
          fadeIn: 5.0,
          fadeOut: 5.0,
          lockedToMajor: true,
          chance: 80,
          every: 50
        }
      ]
    },
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.30,
      envVol: 0.35,
      holdTail: 5.0,
      dangerTracks: [
        {
          id: 'combat_scy_danger',
          clip: 'sfxmint-instrument-singing-bowl-57',
          name: 'Resonant Tibetan Bell Clash',
          vol: 0.80,
          fadeIn: 2.0,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_scy_full',
          clip: 'pixabay-ancient-war-drums-thunder-groove',
          name: 'Thunder War Drums Cadence',
          vol: 0.85,
          fadeIn: 2.0,
          fadeOut: 4.0
        }
      ]
    }
  },
  'dalab': {
    id: 'dalab',
    name: 'Dalab (God Voice, Vocal Drone, Sacred Choir & Foot Stomps)',
    category: 'culture',
    bed: {
      bpm: 96,
      meter: 4,
      quantize: 'bar',
      major: {
        clip: 'lotsofsounds-fs-8067',
        name: 'Low Vocal Drone on D',
        vol: 0.85,
        fadeIn: 5.0,
        fadeOut: 5.0,
        duty: 70,
        cycle: 90
      },
      minors: [
        {
          id: 'minor_dalab_choir',
          clip: 'lotsofsounds-fs-679486',
          name: 'Congregation Choral Harmony',
          vol: 0.75,
          fadeIn: 4.0,
          fadeOut: 4.0,
          lockedToMajor: true,
          chance: 85,
          every: 45
        },
        {
          id: 'minor_dalab_god',
          clip: 'lotsofsounds-fs-476663',
          name: 'Autotuned Tonal God Voice Chops',
          vol: 0.70,
          fadeIn: 3.0,
          fadeOut: 3.0,
          lockedToMajor: false,
          chance: 70,
          every: 35
        }
      ]
    },
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.25,
      envVol: 0.30,
      holdTail: 5.0,
      dangerTracks: [
        {
          id: 'combat_dalab_danger',
          clip: 'lotsofsounds-fs-180015',
          name: 'Deep Foot Stomp Impact Pulse',
          vol: 0.85,
          fadeIn: 2.0,
          fadeOut: 2.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_dalab_full',
          clip: 'lotsofsounds-fs-57204',
          name: 'Men Shouting Hey (Choral Shout Response)',
          vol: 0.90,
          fadeIn: 1.5,
          fadeOut: 3.0
        }
      ]
    }
  },
  'hykkousoi': {
    id: 'hykkousoi',
    name: 'Hykkousoi (Greek Plucked Lyre / Mandolin & Uneven Dance Cadence)',
    category: 'culture',
    bed: {
      bpm: 112,
      meter: 7,
      quantize: 'bar',
      major: {
        clip: 'lotsofsounds-fs-545744',
        name: 'Acoustic Mandolin Pluck Motif',
        vol: 0.85,
        fadeIn: 4.0,
        fadeOut: 4.0,
        duty: 70,
        cycle: 85
      },
      minors: [
        {
          id: 'minor_hyk_detuned',
          clip: 'lotsofsounds-fs-566346',
          name: 'Detuned Mandolin Arpeggiated Chords',
          vol: 0.70,
          fadeIn: 3.5,
          fadeOut: 3.5,
          lockedToMajor: true,
          chance: 80,
          every: 40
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
          id: 'combat_hyk_danger',
          clip: 'pixabay-pressure-kick-beat-stem-125-bpm',
          name: 'Measured Dance Kick Pulse',
          vol: 0.85,
          fadeIn: 2.0,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_hyk_full',
          clip: 'lotsofsounds-fs-459561',
          name: 'Driving Resonant Percussion Cadence',
          vol: 0.85,
          fadeIn: 2.0,
          fadeOut: 4.0
        }
      ]
    }
  },
  'republic': {
    id: 'republic',
    name: 'Republic (Slavic Folk Accordion & Disciplined Military March)',
    category: 'culture',
    bed: {
      bpm: 120,
      meter: 4,
      quantize: 'bar',
      major: {
        clip: 'lotsofsounds-fs-654167',
        name: 'Slavic Folk Accordion Loop',
        vol: 0.85,
        fadeIn: 4.5,
        fadeOut: 4.5,
        duty: 70,
        cycle: 90
      },
      minors: [
        {
          id: 'minor_rep_boots',
          clip: 'lotsofsounds-fs-240732',
          name: 'Marching Boots Concrete Cadence',
          vol: 0.65,
          fadeIn: 3.0,
          fadeOut: 3.0,
          lockedToMajor: false,
          chance: 85,
          every: 35
        }
      ]
    },
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.25,
      envVol: 0.30,
      holdTail: 5.0,
      dangerTracks: [
        {
          id: 'combat_rep_danger',
          clip: 'lotsofsounds-fs-240732',
          name: 'Disciplined Marching Advance',
          vol: 0.85,
          fadeIn: 2.0,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_rep_full',
          clip: 'lotsofsounds-fs-459561',
          name: 'Republic Taiko War March',
          vol: 0.90,
          fadeIn: 2.0,
          fadeOut: 4.0
        }
      ]
    }
  },
  'korona': {
    id: 'korona',
    name: 'Korona (Tonal Language Syllables & Luminous Synthesizers)',
    category: 'culture',
    bed: {
      bpm: 98,
      meter: 4,
      quantize: 'bar',
      major: {
        clip: 'lotsofsounds-fs-476663',
        name: 'Autotuned Tonal Language Vocal Chops',
        vol: 0.85,
        fadeIn: 4.0,
        fadeOut: 4.0,
        duty: 65,
        cycle: 80
      },
      minors: [
        {
          id: 'minor_kor_luminous',
          clip: 'lotsofsounds-fs-722399',
          name: 'Luminous Mystical Vocal Synth Pad',
          vol: 0.70,
          fadeIn: 4.5,
          fadeOut: 4.5,
          lockedToMajor: true,
          chance: 80,
          every: 45
        }
      ]
    },
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.30,
      envVol: 0.35,
      holdTail: 5.0,
      dangerTracks: [
        {
          id: 'combat_kor_danger',
          clip: 'adobe-drone-production-element-imaging-atonal-steady-constant-heavy-rumble-0',
          name: 'Atonal Sub Rumble Pulse',
          vol: 0.80,
          fadeIn: 2.5,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_kor_full',
          clip: 'pixabay-ancient-war-drums-thunder-groove',
          name: 'Korona War Rhythm',
          vol: 0.85,
          fadeIn: 2.0,
          fadeOut: 4.0
        }
      ]
    }
  },
  'eternal-state': {
    id: 'eternal-state',
    name: 'Eternal State (Relic Ceremonial Organ & Inhuman Choir)',
    category: 'culture',
    bed: {
      bpm: 84,
      meter: 4,
      quantize: 'bar',
      major: {
        clip: 'lotsofsounds-fs-243728',
        name: 'Artificial Ceremonial Organ Drone',
        vol: 0.85,
        fadeIn: 6.0,
        fadeOut: 6.0,
        duty: 70,
        cycle: 90
      },
      minors: [
        {
          id: 'minor_es_choir',
          clip: 'lotsofsounds-fs-278903',
          name: 'Ethereal Inhuman Choir Pad',
          vol: 0.70,
          fadeIn: 5.0,
          fadeOut: 5.0,
          lockedToMajor: true,
          chance: 85,
          every: 45
        }
      ]
    },
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.30,
      envVol: 0.35,
      holdTail: 5.0,
      dangerTracks: [
        {
          id: 'combat_es_danger',
          clip: 'soundopedia-gong-continuous-beating',
          name: 'Continuous Ceremonial Gong',
          vol: 0.80,
          fadeIn: 2.5,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_es_full',
          clip: 'pixabay-ancient-war-drums-thunder-groove',
          name: 'State Formal War Cadence',
          vol: 0.85,
          fadeIn: 2.0,
          fadeOut: 4.0
        }
      ]
    }
  },
  'coyoteman': {
    id: 'coyoteman',
    name: 'Coyoteman Lands (Canyon Pulse, Rattle Buzz & Distant Plucks)',
    category: 'culture',
    bed: {
      bpm: 100,
      meter: 4,
      quantize: 'bar',
      major: {
        clip: 'lotsofsounds-fs-260873',
        name: 'Desert Microtonal Pluck Motif',
        vol: 0.85,
        fadeIn: 4.0,
        fadeOut: 4.0,
        duty: 65,
        cycle: 85
      },
      minors: [
        {
          id: 'minor_coy_rattle',
          clip: 'lotsofsounds-fs-268580',
          name: 'Desert Rattle Buzz & Shaker',
          vol: 0.70,
          fadeIn: 3.5,
          fadeOut: 3.5,
          lockedToMajor: true,
          chance: 80,
          every: 40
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
          id: 'combat_coy_danger',
          clip: 'pixabay-ancient-war-drums-thunder-groove',
          name: 'Canyon Distance War Drum',
          vol: 0.80,
          fadeIn: 2.0,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_coy_full',
          clip: 'pixabay-ancient-war-drums-thunder-groove',
          name: 'Coyoteman War Drums Cadence',
          vol: 0.85,
          fadeIn: 2.0,
          fadeOut: 4.0
        }
      ]
    }
  },
  'lizardmen': {
    id: 'lizardmen',
    name: 'Lizardmen / The Rift (Extradimensional Screech & Dissonance)',
    category: 'culture',
    bed: {
      bpm: 92,
      meter: 4,
      quantize: 'bar',
      major: {
        clip: 'lotsofsounds-fs-197302',
        name: 'Bowed Metal Dissonant Screech Drone',
        vol: 0.80,
        fadeIn: 5.0,
        fadeOut: 5.0,
        duty: 65,
        cycle: 85
      },
      minors: [
        {
          id: 'minor_liz_pressure',
          clip: 'lotsofsounds-fs-213914',
          name: 'Submerged Bowed Cello Pressure',
          vol: 0.65,
          fadeIn: 4.0,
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
          id: 'combat_liz_danger',
          clip: 'pixabay-robo-alien-menace_cybernetic-alien-creature_fnx-sound-28',
          name: 'Discordant Reptilian Menace',
          vol: 0.80,
          fadeIn: 2.0,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_liz_full',
          clip: 'pixabay-pressure-kick-beat-stem-125-bpm',
          name: 'Rift Extradimensional Pulse',
          vol: 0.85,
          fadeIn: 2.0,
          fadeOut: 4.0
        }
      ]
    }
  },
  'yuni': {
    id: 'yuni',
    name: 'Yuni Outback & Settlements (Didgeridoo & Western Porch Guitar)',
    category: 'culture',
    bed: {
      bpm: 100,
      meter: 4,
      quantize: 'bar',
      major: {
        clip: 'lotsofsounds-fs-56642',
        name: 'Acoustic Didgeridoo Ambient Drone',
        vol: 0.85,
        fadeIn: 5.0,
        fadeOut: 5.0,
        duty: 65,
        cycle: 90
      },
      minors: [
        {
          id: 'minor_yuni_guitar',
          clip: 'lotsofsounds-fs-754461',
          name: 'Western Acoustic Guitar Ambience',
          vol: 0.70,
          fadeIn: 4.0,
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
          id: 'combat_yuni_danger',
          clip: 'lotsofsounds-fs-361667',
          name: 'Stretched Unearthly Didgeridoo UFO',
          vol: 0.85,
          fadeIn: 2.5,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_yuni_full',
          clip: 'pixabay-ancient-war-drums-thunder-groove',
          name: 'Outback War Drum Pulse',
          vol: 0.85,
          fadeIn: 2.0,
          fadeOut: 4.0
        }
      ]
    }
  }
};

function buildCompositeSoundtrack(biomeKey, cultureKey) {
  const b = BIOME_PRESETS[biomeKey] || savedSoundtracks[biomeKey] || BIOME_PRESETS['hyperjungle'];
  const c = CULTURE_PRESETS[cultureKey] || savedSoundtracks[cultureKey] || CULTURE_PRESETS['iziz'];
  return {
    id: `combo-${b.id}-${c.id}`,
    region: `${b.id}__${c.id}`,
    name: `${c.name.split(' (')[0]} in ${b.name.split(' (')[0]}`,
    biomeId: b.id,
    cultureId: c.id,
    isCombo: true,
    masterVol: 0.9,
    bed: JSON.parse(JSON.stringify(c.bed || { bpm: 120, meter: 4, quantize: 'bar', minors: [] })),
    env: JSON.parse(JSON.stringify(b.env || { duckVol: 0.40, tracks: [] })),
    stings: [
      ...(c.stings || []),
      ...(b.stings || [])
    ],
    combat: JSON.parse(JSON.stringify(c.combat || { dangerTracks: [], fullCombatTracks: [] }))
  };
}

const STK_PRESETS = {
  'ancients-valley': {
    id: 'soundtrack-ancients-valley',
    region: 'ancients-valley',
    name: "Ancient's Valley (Relics & Toxic Lake)",
    masterVol: 0.9,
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
        duty: 70,       // 70% of time audible
        cycle: 90       // 90s total cycle (63s play, 27s silence)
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
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_geiger',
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
          id: 'env_wind',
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
        id: 'sting_alien_talk',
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
        id: 'sting_robo_menace',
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
      },
      {
        id: 'sting_deep_sea',
        clip: 'pixabay-studio-deep-sea-alien-sound-487681',
        name: 'Studio Deep Sea Alien Sound',
        vol: 0.75,
        interval: 270,
        jitterPct: 35,
        chance: 85,
        pitch: 1,
        pitchVar: 2.5,
        pan: 0,
        panVar: 0.6
      }
    ],
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.25,
      envVol: 0.35,
      holdTail: 5.0,
      dangerTracks: [
        {
          id: 'danger_tribal',
          clip: 'pixabay-rhythmic-tribal-groove-by-alien-i-trust-125_bpm-275682',
          name: 'Rhythmic Tribal Groove (Danger)',
          vol: 0.85,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_drums',
          clip: 'mixkit-cinematic-ancient-drums-heartbeat-487',
          name: 'Cinematic Ancient Drums Heartbeat (Full Combat)',
          vol: 0.95,
          fadeIn: 2.0,
          fadeOut: 3.0
        }
      ]
    }
  },

  'iziz': {
    id: 'soundtrack-iziz',
    region: 'iziz',
    name: "Iziz Arcology (Citadel Ruins & Gale)",
    masterVol: 0.9,
    bed: {
      major: {
        clip: 'pixabay-4th-dimension-63571',
        vol: 0.80,
        fadeIn: 7.0,
        fadeOut: 5.0,
        duty: 65,
        cycle: 100
      },
      minors: [
        {
          id: 'minor_arc_hum',
          clip: 'adobe-drone-production-element-imaging-flange-low-tones-electrical-hum-01',
          name: 'Arcology Reactor Flange Low Hum',
          vol: 0.70,
          fadeIn: 4.0,
          fadeOut: 4.0,
          lockedToMajor: true,
          chance: 85,
          every: 40
        }
      ]
    },
    env: {
      duckVol: 0.45,
      tracks: [
        {
          id: 'env_iziz_wind',
          clip: 'adobe-ambience-nature-field-windy-02',
          name: 'High Altitude Arcology Gale Wind',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0,
          every: 10,
          jitter: 3
        }
      ]
    },
    stings: [
      {
        id: 'sting_iziz_horn',
        clip: 'sfxmint-war-horn-02',
        name: 'Distant Citadel Alarm Horn',
        vol: 0.85,
        interval: 320,
        jitterPct: 45,
        chance: 90,
        pitch: 0,
        pitchVar: 1.5,
        pan: 0,
        panVar: 0.5
      }
    ],
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.25,
      envVol: 0.35,
      holdTail: 6.0,
      dangerTracks: [
        {
          id: 'danger_iziz',
          clip: 'pixabay-rhythmic-tribal-groove-by-alien-i-trust-125_bpm-275682',
          name: 'Arcology Intruder Alert Rhythms',
          vol: 0.85,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_iziz',
          clip: 'mixkit-cinematic-ancient-drums-heartbeat-487',
          name: 'Full Arcology Security Defense Drums',
          vol: 0.95,
          fadeIn: 2.0,
          fadeOut: 3.0
        }
      ]
    }
  },

  'hyperjungle': {
    id: 'soundtrack-hyperjungle',
    region: 'hyperjungle',
    name: 'Hyperjungle Canopy (60s Loop & Tribal Cadence)',
    masterVol: 0.9,
    bpm: 110,
    meter: 4,
    quantize: 'bar',
    transitions: {
      riserClip: 'adobe-production-element-title-transition-swell-02',
      riserLeadTime: 1.5,
      hitClip: 'adobe-production-element-title-transition-metallic-blast-01',
      tailClip: 'adobe-production-element-title-transition-spin-down-descend-01',
      vol: 0.90,
      autoOnCombat: true,
      autoOnXfade: true,
      filterSweep: true
    },
    bed: {
      major: {
        clip: 'music-hyperjungle-sound-board-loop-60s',
        name: 'Hyperjungle Biosphere Ambience Bed (60s Loop)',
        vol: 0.85,
        fadeIn: 6.0,
        fadeOut: 5.0,
        duty: 75,
        cycle: 80
      },
      minors: []
    },
    env: {
      duckVol: 0.35,
      tracks: [
        {
          id: 'env_monsoon',
          clip: 'mixkit-calm-thunderstorm-jungle-2415',
          name: 'Canopy Monsoon & Thunder Roar',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0,
          every: 10,
          jitter: 2
        }
      ]
    },
    stings: [
      {
        id: 'sting_birds',
        clip: 'fs-423711',
        name: 'Tropical Birds & Coqui Frog Chorus',
        vol: 0.80,
        interval: 240,
        jitterPct: 30,
        chance: 95,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.8
      }
    ],
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.20,
      envVol: 0.30,
      holdTail: 5.0,
      dangerTracks: [
        {
          id: 'danger_hj',
          clip: 'pixabay-rhythmic-tribal-groove-by-alien-i-trust-125_bpm-275682',
          name: 'Jungle Stalker Skirmish',
          vol: 0.85,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_hj',
          clip: 'mixkit-cinematic-ancient-drums-heartbeat-487',
          name: 'Apex Predator Battle Drums',
          vol: 0.95,
          fadeIn: 2.0,
          fadeOut: 3.0
        }
      ]
    }
  },

  'savannah': {
    id: 'soundtrack-savannah',
    region: 'savannah',
    name: 'Great Savannah (Wilds & Gale Winds)',
    masterVol: 0.9,
    bed: {
      major: {
        clip: 'fs-202876',
        vol: 0.80,
        fadeIn: 5.0,
        fadeOut: 5.0,
        duty: 70,
        cycle: 85
      },
      minors: []
    },
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_sav_wind',
          clip: 'adobe-ambience-nature-field-windy-02',
          name: 'Savannah Grassland Wind',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0,
          every: 12,
          jitter: 4
        }
      ]
    },
    stings: [
      {
        id: 'sting_cricket',
        clip: 'kenney-jingles-pizzi-01',
        name: 'Savannah Shrub Stalkers',
        vol: 0.75,
        interval: 300,
        jitterPct: 40,
        chance: 85,
        pitch: 0,
        pitchVar: 3.0,
        pan: 0,
        panVar: 0.7
      }
    ],
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.25,
      envVol: 0.35,
      holdTail: 5.0,
      dangerTracks: [
        {
          id: 'danger_sav',
          clip: 'pixabay-rhythmic-tribal-groove-by-alien-i-trust-125_bpm-275682',
          name: 'Savannah Outrider Skirmish',
          vol: 0.85,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_sav',
          clip: 'mixkit-cinematic-ancient-drums-heartbeat-487',
          name: 'Savannah Chariot Battle Drums',
          vol: 0.95,
          fadeIn: 2.0,
          fadeOut: 3.0
        }
      ]
    }
  }
};

const LS_ACTIVE_SOUNDTRACK = 'krator_active_soundtrack';

function persistActiveSoundtrack() {
  if (!currentSoundtrack) return;
  try {
    localStorage.setItem(LS_ACTIVE_SOUNDTRACK, JSON.stringify(currentSoundtrack));
  } catch(e) {}
}

let savedSoundtracks = {};
try { savedSoundtracks = JSON.parse(localStorage.getItem(LS_SOUNDTRACKS) || '{}'); } catch(e){}

var currentSoundtrack = null;
try {
  const activeSaved = localStorage.getItem(LS_ACTIVE_SOUNDTRACK);
  if (activeSaved) {
    currentSoundtrack = JSON.parse(activeSaved);
  }
} catch(e) {}
if (!currentSoundtrack) {
  currentSoundtrack = buildCompositeSoundtrack('hyperjungle', 'iziz');
}
ensureCombatTracks(currentSoundtrack.combat);

let stkLive = null;
let stkTimer = null;
let stkStartTime = 0;
let isCrossfading = false;

function stkFeedback(msg) {
  const elMsg = $('stk-dissect-msg');
  if (elMsg) { elMsg.textContent = msg; setTimeout(() => { if (elMsg.textContent === msg) elMsg.textContent = ''; }, 6000); }
  if (typeof smsg === 'function') {
    try { smsg(msg); } catch(e) {}
  }
}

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
  const userList = [...(typeof savedScenes !== 'undefined' && savedScenes ? savedScenes : []), ...(typeof localScenes !== 'undefined' && localScenes ? localScenes : [])];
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
  ensureSoundtrackDefaults(stk);

  const ac = audioCtx();
  const G = {
    c: ac,
    stk: stk,
    masterGain: ac.createGain(),
    crossfadeA: ac.createGain(),
    crossfadeAFilter: ac.createBiquadFilter(),
    crossfadeB: ac.createGain(),
    crossfadeBFilter: ac.createBiquadFilter(),
    busBed: ac.createGain(),
    busBedFilter: ac.createBiquadFilter(),
    busEnv: ac.createGain(),
    busEnvDuck: ac.createGain(),
    busStings: ac.createGain(),
    busCombat: ac.createGain(),
    busTransitions: ac.createGain(),
    busCombatDanger: null,
    busCombatFull: null,
    majorSource: null,
    majorGain: null,
    nodes: [],
    t0: ac.currentTime,
    bpm: stk.bpm || 120,
    meter: stk.meter || 4,
    quantize: stk.quantize || 'bar',
    beatDur: 60 / Math.max(20, stk.bpm || 120),
    barDur: (60 / Math.max(20, stk.bpm || 120)) * Math.max(1, stk.meter || 4),
    majorPhase: 'silence',
    majorPhaseStart: ac.currentTime,
    combatState: stk.combat.intensity || 0,
    combatHoldEnd: 0,
    stingsTimers: {},
    errors: []
  };

  G.masterGain.gain.setValueAtTime(stk.masterVol || 0.9, ac.currentTime);
  G.masterGain.connect(ac.destination);

  // Equal-Power Crossfade Filters
  G.crossfadeAFilter.type = 'lowpass';
  G.crossfadeAFilter.frequency.setValueAtTime(20000, ac.currentTime);
  G.crossfadeAFilter.Q.setValueAtTime(1.5, ac.currentTime);
  G.crossfadeA.gain.setValueAtTime(1.0, ac.currentTime);
  G.crossfadeA.connect(G.crossfadeAFilter);
  G.crossfadeAFilter.connect(G.masterGain);

  G.crossfadeBFilter.type = 'lowpass';
  G.crossfadeBFilter.frequency.setValueAtTime(20000, ac.currentTime);
  G.crossfadeBFilter.Q.setValueAtTime(1.5, ac.currentTime);
  G.crossfadeB.gain.setValueAtTime(0.0, ac.currentTime);
  G.crossfadeB.connect(G.crossfadeBFilter);
  G.crossfadeBFilter.connect(G.masterGain);

  // Bus Bed with spectral ducking filter (clears space for combat drums)
  G.busBedFilter.type = 'lowpass';
  G.busBedFilter.frequency.setValueAtTime(20000, ac.currentTime);
  G.busBedFilter.Q.setValueAtTime(1.8, ac.currentTime);
  G.busBed.connect(G.busBedFilter);
  G.busBedFilter.connect(G.crossfadeA);

  G.busEnvDuck.connect(G.busEnv);
  G.busEnv.connect(G.crossfadeA);
  G.busStings.connect(G.crossfadeA);
  G.busCombat.connect(G.crossfadeA);

  // Transitions bus wired directly to master
  G.busTransitions.gain.setValueAtTime((stk.transitions && stk.transitions.vol != null) ? stk.transitions.vol : 0.90, ac.currentTime);
  G.busTransitions.connect(G.masterGain);

  // Environmental and Stinger Reverb Convolver
  try {
    G.verbConvolver = ac.createConvolver();
    G.verbConvolver.buffer = impulse(ac, (typeof scene !== 'undefined' && scene.space) ? scene.space : 2.5, 7);
    G.verbConvolver.connect(G.crossfadeA);
    G.nodes.push(G.verbConvolver);
  } catch(e) {}

  // 1. Setup Major Bed loop
  if (stk.bed.major && stk.bed.major.clip) {
    try {
      const mb = stk.bed.major;
      const meta = getClipOrCutMeta(mb.clip);
      const fx = getTrackEffectiveFx(mb);
      let buf = await decode(mb.clip);
      if (fx.isRev && typeof reversed === 'function') buf = reversed(buf);

      let shifter = null;
      if (Math.abs(fx.pitch) > 0.01 && typeof ensureWorklet === 'function' && typeof makeShifter === 'function') {
        try {
          if (await ensureWorklet(ac)) shifter = makeShifter(ac, fx.pitch);
        } catch(e) {}
      }

      const g = ac.createGain();
      g.gain.setValueAtTime(0, ac.currentTime);

      let introBuf = null;
      if (mb.introClip) {
        try { introBuf = await decode(mb.introClip); } catch(e) {}
      }

      const hasInternalLoop = (mb.loopStart != null && mb.loopStart > 0) || (mb.loopEnd != null && mb.loopEnd > 0 && mb.loopEnd < buf.duration);
      const src = ac.createBufferSource();

      if (hasInternalLoop) {
        src.buffer = buf;
        src.loop = true;
        src.loopStart = mb.loopStart || 0;
        src.loopEnd = (mb.loopEnd && mb.loopEnd > (mb.loopStart || 0)) ? mb.loopEnd : buf.duration;
      } else {
        const isTight = (meta && meta.isCut) || (buf.duration < 15.0);
        const xfDur = isTight ? 0.02 : 2.0;
        src.buffer = loopable(buf, xfDur);
        src.loop = true;
      }

      if (shifter) {
        src.playbackRate.value = fx.speed;
      } else {
        src.playbackRate.value = fx.speed * Math.pow(2, fx.pitch / 12);
      }

      let lastNode = src;
      if (shifter) {
        lastNode.connect(shifter);
        lastNode = shifter;
        G.nodes.push(shifter);
      }
      lastNode.connect(g);
      g.connect(G.busBed);

      const now = ac.currentTime;
      if (introBuf) {
        const introSrc = ac.createBufferSource();
        introSrc.buffer = introBuf;
        introSrc.playbackRate.value = fx.speed;
        introSrc.connect(g);
        introSrc.start(now);
        const effIntroDur = introBuf.duration / Math.max(0.1, fx.speed);
        src.start(now + effIntroDur, mb.loopStart || 0);
        G.nodes.push(introSrc);
      } else {
        src.start(now, 0);
      }

      G.majorSource = src;
      G.majorGain = g;
      mb.__nodeSrc = src;
      mb.__nodeShifter = shifter;
      mb.__nodeGain = g;
      G.nodes.push(src, g);
    } catch(e) { G.errors.push('Major bed: ' + e.message); }
  }

  // 2. Setup Minor Beds loops
  if (stk.bed.minors && stk.bed.minors.length) {
    for (const m of stk.bed.minors) {
      if (!m.clip) continue;
      try {
        const meta = getClipOrCutMeta(m.clip);
        const fx = getTrackEffectiveFx(m);
        let buf = await decode(m.clip);
        if (fx.isRev && typeof reversed === 'function') buf = reversed(buf);

        let shifter = null;
        if (Math.abs(fx.pitch) > 0.01 && typeof ensureWorklet === 'function' && typeof makeShifter === 'function') {
          try {
            if (await ensureWorklet(ac)) shifter = makeShifter(ac, fx.pitch);
          } catch(e) {}
        }

        const g = ac.createGain();
        g.gain.setValueAtTime(0, ac.currentTime);

        let introBuf = null;
        if (m.introClip) {
          try { introBuf = await decode(m.introClip); } catch(e) {}
        }

        const hasInternalLoop = (m.loopStart != null && m.loopStart > 0) || (m.loopEnd != null && m.loopEnd > 0 && m.loopEnd < buf.duration);
        const src = ac.createBufferSource();

        if (hasInternalLoop) {
          src.buffer = buf;
          src.loop = true;
          src.loopStart = m.loopStart || 0;
          src.loopEnd = (m.loopEnd && m.loopEnd > (m.loopStart || 0)) ? m.loopEnd : buf.duration;
        } else {
          const isTight = (meta && meta.isCut) || (buf.duration < 15.0);
          const xfDur = isTight ? 0.02 : 2.0;
          src.buffer = loopable(buf, xfDur);
          src.loop = true;
        }

        if (shifter) {
          src.playbackRate.value = fx.speed;
        } else {
          src.playbackRate.value = fx.speed * Math.pow(2, fx.pitch / 12);
        }

        let lastNode = src;
        if (shifter) {
          lastNode.connect(shifter);
          lastNode = shifter;
          G.nodes.push(shifter);
        }
        lastNode.connect(g);
        g.connect(G.busBed);

        const now = ac.currentTime;
        if (introBuf) {
          const introSrc = ac.createBufferSource();
          introSrc.buffer = introBuf;
          introSrc.playbackRate.value = fx.speed;
          introSrc.connect(g);
          introSrc.start(now);
          const effIntroDur = introBuf.duration / Math.max(0.1, fx.speed);
          src.start(now + effIntroDur, m.loopStart || 0);
          G.nodes.push(introSrc);
        } else {
          src.start(now, 0);
        }

        m.__nodeGain = g;
        m.__nodeSrc = src;
        m.__nodeShifter = shifter;
        G.nodes.push(src, g);
      } catch(e) { G.errors.push('Minor bed: ' + e.message); }
    }
  }

  // 3. Setup Environmental Loops
  if (stk.env && stk.env.tracks && stk.env.tracks.length) {
    for (const ev of stk.env.tracks) {
      if (!ev.clip) continue;
      try {
        const fx = getTrackEffectiveFx(ev);
        let buf = await decode(ev.clip);
        if (fx.isRev && typeof reversed === 'function') buf = reversed(buf);
        const src = ac.createBufferSource();
        src.buffer = loopable(buf, 2.0);
        src.loop = true;

        let shifter = null;
        if (Math.abs(fx.pitch) > 0.01 && typeof ensureWorklet === 'function' && typeof makeShifter === 'function') {
          try {
            if (await ensureWorklet(ac)) shifter = makeShifter(ac, fx.pitch);
          } catch(e) {}
        }
        if (shifter) {
          src.playbackRate.value = fx.speed;
        } else {
          src.playbackRate.value = fx.speed * Math.pow(2, fx.pitch / 12);
        }

        const g = ac.createGain();
        const eFin = Math.max(0.1, ev.fadeIn != null ? ev.fadeIn : 3.0);
        g.gain.setValueAtTime(0, ac.currentTime);
        if (ev.continuous) {
          g.gain.linearRampToValueAtTime(ev.vol || 0.7, ac.currentTime + eFin);
        }

        let lastNode = src;
        if (shifter) {
          lastNode.connect(shifter);
          lastNode = shifter;
          G.nodes.push(shifter);
        }
        lastNode.connect(g);
        g.connect(G.busEnvDuck);
        src.start(0);
        ev.__nodeGain = g;
        G.nodes.push(src, g);
      } catch(e) { G.errors.push('Env track: ' + e.message); }
    }
  }

  // 4. Setup Combat Multi-Track Loops & Busses
  if (stk.combat) {
    G.busCombatDanger = ac.createGain();
    G.busCombatDanger.gain.setValueAtTime(0, ac.currentTime);
    G.busCombatDanger.connect(G.busCombat);

    G.busCombatFull = ac.createGain();
    G.busCombatFull.gain.setValueAtTime(0, ac.currentTime);
    G.busCombatFull.connect(G.busCombat);

    G.nodes.push(G.busCombatDanger, G.busCombatFull);

    // Setup Danger tracks
    for (const tr of stk.combat.dangerTracks) {
      if (!tr.clip) continue;
      try {
        const meta = getClipOrCutMeta(tr.clip);
        const fx = getTrackEffectiveFx(tr);
        let buf = await decode(tr.clip);
        if (fx.isRev && typeof reversed === 'function') buf = reversed(buf);

        let shifter = null;
        if (Math.abs(fx.pitch) > 0.01 && typeof ensureWorklet === 'function' && typeof makeShifter === 'function') {
          try {
            if (await ensureWorklet(ac)) shifter = makeShifter(ac, fx.pitch);
          } catch(e) {}
        }

        const g = ac.createGain();
        g.gain.setValueAtTime(tr.vol != null ? tr.vol : 0.85, ac.currentTime);

        let introBuf = null;
        if (tr.introClip) {
          try { introBuf = await decode(tr.introClip); } catch(e) {}
        }

        const hasInternalLoop = (tr.loopStart != null && tr.loopStart > 0) || (tr.loopEnd != null && tr.loopEnd > 0 && tr.loopEnd < buf.duration);
        const src = ac.createBufferSource();

        if (hasInternalLoop) {
          src.buffer = buf;
          src.loop = true;
          src.loopStart = tr.loopStart || 0;
          src.loopEnd = (tr.loopEnd && tr.loopEnd > (tr.loopStart || 0)) ? tr.loopEnd : buf.duration;
        } else {
          const isTight = (meta && meta.isCut) || (buf.duration < 15.0);
          const xfDur = tr.xf != null ? tr.xf : (isTight ? 0.02 : 2.0);
          src.buffer = (xfDur > 0.005) ? loopable(buf, xfDur) : buf;
          src.loop = true;
        }

        if (shifter) {
          src.playbackRate.value = fx.speed;
        } else {
          src.playbackRate.value = fx.speed * Math.pow(2, fx.pitch / 12);
        }

        let lastNode = src;
        if (shifter) {
          lastNode.connect(shifter);
          lastNode = shifter;
          G.nodes.push(shifter);
        }
        lastNode.connect(g);
        g.connect(G.busCombatDanger);

        const now = ac.currentTime;
        if (introBuf) {
          const introSrc = ac.createBufferSource();
          introSrc.buffer = introBuf;
          introSrc.playbackRate.value = fx.speed;
          introSrc.connect(g);
          introSrc.start(now);
          const effIntroDur = introBuf.duration / Math.max(0.1, fx.speed);
          src.start(now + effIntroDur, tr.loopStart || 0);
          G.nodes.push(introSrc);
        } else {
          src.start(now, 0);
        }

        tr.__nodeSrc = src;
        tr.__nodeGain = g;
        tr.__nodeShifter = shifter;
        G.nodes.push(src, g);
      } catch(e) { G.errors.push('Danger track (' + tr.clip + '): ' + e.message); }
    }

    // Setup Full Combat tracks
    for (const tr of stk.combat.fullCombatTracks) {
      if (!tr.clip) continue;
      try {
        const meta = getClipOrCutMeta(tr.clip);
        const fx = getTrackEffectiveFx(tr);
        let buf = await decode(tr.clip);
        if (fx.isRev && typeof reversed === 'function') buf = reversed(buf);

        let shifter = null;
        if (Math.abs(fx.pitch) > 0.01 && typeof ensureWorklet === 'function' && typeof makeShifter === 'function') {
          try {
            if (await ensureWorklet(ac)) shifter = makeShifter(ac, fx.pitch);
          } catch(e) {}
        }

        const g = ac.createGain();
        g.gain.setValueAtTime(tr.vol != null ? tr.vol : 0.95, ac.currentTime);

        let introBuf = null;
        if (tr.introClip) {
          try { introBuf = await decode(tr.introClip); } catch(e) {}
        }

        const hasInternalLoop = (tr.loopStart != null && tr.loopStart > 0) || (tr.loopEnd != null && tr.loopEnd > 0 && tr.loopEnd < buf.duration);
        const src = ac.createBufferSource();

        if (hasInternalLoop) {
          src.buffer = buf;
          src.loop = true;
          src.loopStart = tr.loopStart || 0;
          src.loopEnd = (tr.loopEnd && tr.loopEnd > (tr.loopStart || 0)) ? tr.loopEnd : buf.duration;
        } else {
          const isTight = (meta && meta.isCut) || (buf.duration < 15.0);
          const xfDur = tr.xf != null ? tr.xf : (isTight ? 0.02 : 2.0);
          src.buffer = (xfDur > 0.005) ? loopable(buf, xfDur) : buf;
          src.loop = true;
        }

        if (shifter) {
          src.playbackRate.value = fx.speed;
        } else {
          src.playbackRate.value = fx.speed * Math.pow(2, fx.pitch / 12);
        }

        let lastNode = src;
        if (shifter) {
          lastNode.connect(shifter);
          lastNode = shifter;
          G.nodes.push(shifter);
        }
        lastNode.connect(g);
        g.connect(G.busCombatFull);

        const now = ac.currentTime;
        if (introBuf) {
          const introSrc = ac.createBufferSource();
          introSrc.buffer = introBuf;
          introSrc.playbackRate.value = fx.speed;
          introSrc.connect(g);
          introSrc.start(now);
          const effIntroDur = introBuf.duration / Math.max(0.1, fx.speed);
          src.start(now + effIntroDur, tr.loopStart || 0);
          G.nodes.push(introSrc);
        } else {
          src.start(now, 0);
        }

        tr.__nodeSrc = src;
        tr.__nodeGain = g;
        tr.__nodeShifter = shifter;
        G.nodes.push(src, g);
      } catch(e) { G.errors.push('Combat full (' + tr.clip + '): ' + e.message); }
    }
  }

  // 5. Initialize Stings Timers
  if (stk.stings && stk.stings.length) {
    stk.stings.forEach(stg => {
      const intervalSec = Math.max(10, (stg.interval || 300));
      G.stingsTimers[stg.id] = ac.currentTime + (intervalSec * (0.3 + 0.7 * Math.random()));
    });
  }

  stkLive = G;
  stkStartTime = Date.now();
  $('stk-play-btn').textContent = '⏹ Stop Soundtrack';
  $('stk-hud-badge').className = 'music-badge ambient';
  $('stk-hud-badge').textContent = 'AUDITIONING';
  $('stk-hud-title').textContent = stk.name || 'Regional Soundtrack Active';

  if (stkTimer) clearInterval(stkTimer);
  stkTimer = setInterval(stkEngineTick, 100);
  stkEngineTick();

  if (G.errors.length) {
    console.warn('Soundtrack start warnings:', G.errors);
  }
}

function stopSoundtrack() {
  if (stkTimer) { clearInterval(stkTimer); stkTimer = null; }
  if (stkLive) {
    try {
      stkLive.nodes.forEach(n => {
        try { if (n.stop) n.stop(); } catch(e){}
        try { if (n.disconnect) n.disconnect(); } catch(e){}
      });
    } catch(e){}
    stkLive = null;
  }
  $('stk-play-btn').textContent = '▶ Audition Soundtrack';
  $('stk-hud-badge').className = 'music-badge silence';
  $('stk-hud-badge').textContent = 'IDLE';
  if ($('stk-clock')) $('stk-clock').textContent = 'Elapsed: 00:00 / Long-Play Loop';
  if ($('stk-bed-state-lbl')) $('stk-bed-state-lbl').textContent = 'Ready';
  if ($('stk-bed-meter')) $('stk-bed-meter').style.width = '0%';
}

function stkEngineTick() {
  if (!stkLive) return;
  const G = stkLive, c = G.c, now = c.currentTime;
  const stk = G.stk;

  // 1. Update Elapsed Timer & Visual Beat Metronome
  const elapsedSecs = Math.floor((Date.now() - stkStartTime) / 1000);
  const mm = String(Math.floor(elapsedSecs / 60)).padStart(2, '0');
  const ss = String(elapsedSecs % 60).padStart(2, '0');
  if ($('stk-clock')) $('stk-clock').textContent = 'Elapsed: ' + mm + ':' + ss + ' / Long-Play Loop';

  const beatDur = G.beatDur || 0.5;
  const meter = G.meter || 4;
  const totalBeats = Math.floor((now - G.t0) / beatDur);
  const curBeat = (totalBeats % meter) + 1;
  const curBar = Math.floor(totalBeats / meter) + 1;

  if ($('stk-beat-label')) $('stk-beat-label').textContent = curBar + '.' + curBeat;

  for (let b = 1; b <= 4; b++) {
    const led = $('stk-led-' + b);
    if (!led) continue;
    if (b > meter) {
      led.style.display = 'none';
    } else {
      led.style.display = 'inline-block';
      if (b === curBeat) {
        if (b === 1) {
          led.style.background = '#e6a23c';
          led.style.boxShadow = '0 0 8px #e6a23c';
        } else {
          led.style.background = '#4fa8e8';
          led.style.boxShadow = '0 0 6px #4fa8e8';
        }
      } else {
        led.style.background = '#222';
        led.style.boxShadow = 'none';
      }
    }
  }

  // 2. Combat State & Override Evaluation
  ensureCombatTracks(stk.combat);
  const combatIntensity = stk.combat.intensity || 0;
  if (combatIntensity !== G.combatState) {
    if (combatIntensity === 0 && G.combatState > 0) {
      if (!G.combatHoldEnd) G.combatHoldEnd = now + (stk.combat.holdTail || 5.0);
      if (now < G.combatHoldEnd) {
        if ($('stk-hud-badge')) { $('stk-hud-badge').className = 'music-badge hold'; $('stk-hud-badge').textContent = 'HOLD TAIL'; }
      } else {
        G.combatState = 0;
        G.combatHoldEnd = 0;
        if (G.busCombatDanger) G.busCombatDanger.gain.setTargetAtTime(0, now, 0.5);
        if (G.busCombatFull) G.busCombatFull.gain.setTargetAtTime(0, now, 0.5);
      }
    } else {
      G.combatState = combatIntensity;
      G.combatHoldEnd = 0;
    }
  }

  const inCombat = G.combatState > 0 || (G.combatHoldEnd && now < G.combatHoldEnd);

  if (inCombat) {
    const curLevel = G.combatState || (G.combatHoldEnd ? 1 : 0);
    const additive = stk.combat.layerProgression !== false;

    if (curLevel === 1) {
      if (G.busCombatDanger) G.busCombatDanger.gain.setTargetAtTime(1.0, now, 0.3);
      if (G.busCombatFull) G.busCombatFull.gain.setTargetAtTime(0.0, now, 0.3);
      if ($('stk-hud-badge')) { $('stk-hud-badge').className = 'music-badge combat'; $('stk-hud-badge').textContent = 'DANGER (SKIRMISH)'; }
    } else if (curLevel === 2) {
      if (G.busCombatFull) G.busCombatFull.gain.setTargetAtTime(1.0, now, 0.3);
      if (G.busCombatDanger) G.busCombatDanger.gain.setTargetAtTime(additive ? 1.0 : 0.0, now, 0.3);
      if ($('stk-hud-badge')) { $('stk-hud-badge').className = 'music-badge combat'; $('stk-hud-badge').textContent = additive ? 'FULL COMBAT + DANGER' : 'FULL COMBAT'; }
    }
  } else {
    if (G.busCombatDanger) G.busCombatDanger.gain.setTargetAtTime(0.0, now, 0.5);
    if (G.busCombatFull) G.busCombatFull.gain.setTargetAtTime(0.0, now, 0.5);
  }

  // Combat Ducking Multipliers for Bed & Environment
  const combatBedMult = inCombat ? (stk.combat.bedVol != null ? stk.combat.bedVol : 0.25) : 1.0;
  const combatEnvMult = inCombat ? (stk.combat.envVol != null ? stk.combat.envVol : 0.35) : 1.0;

  // 3. Major Bed Duty Cycle State Machine
  const mb = stk.bed.major;
  const cycle = Math.max(20, mb.cycle || 90);
  const duty = Math.max(10, Math.min(100, mb.duty != null ? mb.duty : 70)) / 100;
  const playDur = cycle * duty;
  const silenceDur = cycle * (1 - duty);
  const fin = Math.min(mb.fadeIn || 6.0, playDur / 2);
  const fout = Math.min(mb.fadeOut || 5.0, playDur / 2);

  const cycleTime = (now - G.t0) % cycle;
  let isMajorActive = false;
  let majorGainVal = 0;

  if (cycleTime < playDur) {
    isMajorActive = true;
    if (cycleTime < fin) {
      majorGainVal = (cycleTime / fin) * (mb.vol || 0.85);
      G.majorPhase = 'fade_in';
      if ($('stk-bed-state-lbl')) $('stk-bed-state-lbl').textContent = (inCombat ? '[Combat Ducked] ' : '') + 'Fading In (' + (fin - cycleTime).toFixed(0) + 's)';
    } else if (cycleTime > playDur - fout) {
      const rem = playDur - cycleTime;
      majorGainVal = (rem / fout) * (mb.vol || 0.85);
      G.majorPhase = 'fade_out';
      if ($('stk-bed-state-lbl')) $('stk-bed-state-lbl').textContent = (inCombat ? '[Combat Ducked] ' : '') + 'Fading Out (' + rem.toFixed(0) + 's)';
    } else {
      majorGainVal = mb.vol || 0.85;
      G.majorPhase = 'playing';
      if ($('stk-bed-state-lbl')) $('stk-bed-state-lbl').textContent = (inCombat ? '[Combat Ducked] ' : '') + 'Major Bed Active (' + (playDur - cycleTime).toFixed(0) + 's left)';
    }
    const duckTarget = (stk.env.duckVol != null ? stk.env.duckVol : 0.40) * combatEnvMult;
    if (G.busEnvDuck) G.busEnvDuck.gain.setTargetAtTime(duckTarget, now, 0.4);
    if ($('stk-env-duck-lbl')) $('stk-env-duck-lbl').textContent = Math.round(duckTarget * 100) + '% ' + (inCombat ? '(Combat Ducked)' : '(Ducked for Bed)');
    if ($('stk-env-meter')) $('stk-env-meter').style.width = Math.round(duckTarget * 100) + '%';
  } else {
    isMajorActive = false;
    majorGainVal = 0;
    const remSilence = cycle - cycleTime;
    const breakElapsed = cycleTime - playDur;
    const purePct = Math.max(0, Math.min(100, mb.silencePurePct != null ? mb.silencePurePct : 0)) / 100;
    const ambDur = silenceDur * (1 - purePct);

    let envTarget = 1.0;
    let phaseName = 'Ambience Breather';

    if (purePct >= 0.98) {
      envTarget = 0.0;
      phaseName = 'Total Silence';
      G.majorPhase = 'pure_silence';
    } else if (purePct <= 0.02) {
      envTarget = 1.0;
      phaseName = 'Ambience Breather';
      G.majorPhase = 'ambience_silence';
    } else {
      if (breakElapsed < ambDur) {
        envTarget = 1.0;
        phaseName = 'Ambience Breather';
        G.majorPhase = 'ambience_silence';
      } else {
        envTarget = 0.0;
        phaseName = 'Total Silence';
        G.majorPhase = 'pure_silence';
      }
    }

    const envSilenceLevel = envTarget * combatEnvMult;
    if (G.busEnvDuck) G.busEnvDuck.gain.setTargetAtTime(envSilenceLevel, now, 0.6);
    if ($('stk-bed-state-lbl')) $('stk-bed-state-lbl').textContent = (inCombat ? '[Combat Ducked] ' : '') + phaseName + ' (' + remSilence.toFixed(0) + 's left)';
    if ($('stk-env-duck-lbl')) $('stk-env-duck-lbl').textContent = Math.round(envSilenceLevel * 100) + '% (' + phaseName + ')';
    if ($('stk-env-meter')) $('stk-env-meter').style.width = Math.round(envSilenceLevel * 100) + '%';
  }

  const finalMajorGain = majorGainVal * combatBedMult;
  if (G.majorGain) G.majorGain.gain.setTargetAtTime(finalMajorGain, now, 0.1);
  if ($('stk-bed-meter')) $('stk-bed-meter').style.width = Math.min(100, Math.round((finalMajorGain / (mb.vol || 0.85)) * 100)) + '%';

  // 4b. Environmental Ambience: Stackable vs Non-Stackable with Fade In/Out
  let nonStackableActive = null;
  (stk.env.tracks || []).forEach(ev => {
    if (ev.stackable === false) {
      if (ev.continuous) {
        nonStackableActive = ev;
      } else {
        const evCycle = Math.max(10, ev.every || 45);
        const evDur = Math.max(3, ev.dur || 15);
        const evPhase = (now - G.t0) % evCycle;
        if (evPhase < evDur) nonStackableActive = ev;
      }
    }
  });

  (stk.env.tracks || []).forEach(ev => {
    if (!ev.__nodeGain) return;
    const eFin = Math.max(0.1, ev.fadeIn != null ? ev.fadeIn : 3.0);
    const eFout = Math.max(0.1, ev.fadeOut != null ? ev.fadeOut : 3.0);
    const targetVol = ev.vol != null ? ev.vol : 0.70;

    if (nonStackableActive) {
      if (ev === nonStackableActive) {
        if (ev.continuous) {
          ev.__nodeGain.gain.setTargetAtTime(targetVol, now, Math.max(0.05, eFin / 3));
        } else {
          const evCycle = Math.max(10, ev.every || 45);
          const evDur = Math.max(3, ev.dur || 15);
          const fin = Math.min(eFin, evDur / 2);
          const fout = Math.min(eFout, evDur / 2);
          const evPhase = (now - G.t0) % evCycle;
          let curGain = 0;
          if (evPhase < evDur) {
            if (evPhase < fin) curGain = (evPhase / fin) * targetVol;
            else if (evPhase > evDur - fout) curGain = ((evDur - evPhase) / fout) * targetVol;
            else curGain = targetVol;
          }
          ev.__nodeGain.gain.setTargetAtTime(curGain, now, 0.1);
        }
      } else {
        ev.__nodeGain.gain.setTargetAtTime(0, now, Math.max(0.05, eFout / 3));
      }
    } else {
      if (ev.continuous) {
        ev.__nodeGain.gain.setTargetAtTime(targetVol, now, Math.max(0.05, eFin / 3));
      } else {
        const evCycle = Math.max(10, ev.every || 45);
        const evDur = Math.max(3, ev.dur || 15);
        const fin = Math.min(eFin, evDur / 2);
        const fout = Math.min(eFout, evDur / 2);
        const evPhase = (now - G.t0) % evCycle;
        let curGain = 0;
        if (evPhase < evDur) {
          if (evPhase < fin) curGain = (evPhase / fin) * targetVol;
          else if (evPhase > evDur - fout) curGain = ((evDur - evPhase) / fout) * targetVol;
          else curGain = targetVol;
        }
        ev.__nodeGain.gain.setTargetAtTime(curGain, now, 0.1);
      }
    }
  });

  // 4. Minor Beds Activation (lockedToMajor & combat ducking check)
  if (stk.bed.minors && stk.bed.minors.length) {
    stk.bed.minors.forEach(m => {
      if (!m.__nodeGain) return;
      if (m.lockedToMajor && !isMajorActive) {
        m.__nodeGain.gain.setTargetAtTime(0, now, 0.5);
      } else {
        const mVol = (m.vol || 0.65) * combatBedMult;
        m.__nodeGain.gain.setTargetAtTime(mVol, now, 0.5);
      }
    });
  }

  // 5. Stings Scheduler (>5 min order)
  let nearestStingRemaining = 99999;
  if (stk.stings && stk.stings.length) {
    stk.stings.forEach(stg => {
      const nextTime = G.stingsTimers[stg.id] || 0;
      const diff = nextTime - now;
      if (diff > 0 && diff < nearestStingRemaining) nearestStingRemaining = diff;

      if (now >= nextTime) {
        const roll = Math.random() * 100;
        if (roll <= (stg.chance || 85)) {
          triggerStingOneShot(stg);
        }
        const base = Math.max(10, stg.interval || 300);
        const jitter = (stg.jitterPct || 40) / 100;
        const nextInterval = base * (1 + (Math.random() - 0.5) * 2 * jitter);
        G.stingsTimers[stg.id] = now + nextInterval;
      }
    });
  }

  if (nearestStingRemaining < 9999) {
    const sMin = Math.floor(nearestStingRemaining / 60);
    const sSec = Math.floor(nearestStingRemaining % 60);
    if ($('stk-next-sting-lbl')) $('stk-next-sting-lbl').textContent = '~' + sMin + 'm ' + String(sSec).padStart(2,'0') + 's';
  } else {
    if ($('stk-next-sting-lbl')) $('stk-next-sting-lbl').textContent = 'None pending';
  }
}

async function triggerStingOneShot(stg) {
  try {
    const ac = (stkLive && stkLive.c) ? stkLive.c : audioCtx();
    if (ac.state === 'suspended') await ac.resume();

    const fx = getTrackEffectiveFx(stg);
    const vol = stg.vol != null ? +stg.vol : 0.8;

    let buf = await decode(stg.clip);
    if (!buf) return;
    if (fx.isRev && typeof reversed === 'function') {
      buf = reversed(buf);
    }

    const src = ac.createBufferSource();
    src.buffer = buf;

    // Pitch calculation (semitones + random variation)
    const pitchOffset = fx.pitchVar > 0 ? (Math.random() * 2 - 1) * fx.pitchVar : 0;
    const finalPitch = fx.pitch + pitchOffset;

    let shifterNode = null;
    if (Math.abs(finalPitch) > 0.01 && typeof ensureWorklet === 'function' && typeof makeShifter === 'function') {
      try {
        const ok = await ensureWorklet(ac);
        if (ok) shifterNode = makeShifter(ac, finalPitch);
      } catch(e) {}
    }

    if (shifterNode) {
      // Speed affects playbackRate; pitch is handled cleanly by AudioWorklet without time-stretching/warping!
      src.playbackRate.value = Math.max(0.05, fx.speed * (0.98 + 0.04 * Math.random()));
    } else {
      // Resampling fallback if audio worklet is unavailable
      const pitchRatio = Math.pow(2, finalPitch / 12);
      src.playbackRate.value = Math.max(0.05, fx.speed * pitchRatio * (0.98 + 0.04 * Math.random()));
    }

    // Filters: lowcut (highpass) and highcut (lowpass)
    const hp = ac.createBiquadFilter();
    hp.type = 'highpass';
    hp.frequency.setValueAtTime(Math.max(20, fx.lowcut), ac.currentTime);

    const lp = ac.createBiquadFilter();
    lp.type = 'lowpass';
    lp.frequency.setValueAtTime(Math.min(20000, fx.highcut), ac.currentTime);

    const g = ac.createGain();
    g.gain.setValueAtTime(vol, ac.currentTime);

    let lastNode = src;
    if (shifterNode) {
      lastNode.connect(shifterNode);
      lastNode = shifterNode;
    }
    lastNode.connect(hp);
    hp.connect(lp);
    lastNode = lp;

    let ws = null;
    if (fx.grit > 0.01 && typeof gritCurve === 'function') {
      ws = ac.createWaveShaper();
      ws.curve = gritCurve(fx.grit);
      ws.oversample = '2x';
      lastNode.connect(ws);
      lastNode = ws;
    }

    lastNode.connect(g);
    lastNode = g;

    // Stereo Panning & Pan Variation
    let panner = null;
    let finalPan = fx.pan || 0;
    if (ac.createStereoPanner) {
      try {
        const panOffset = fx.panVar > 0 ? (Math.random() * 2 - 1) * fx.panVar : 0;
        finalPan = Math.max(-1, Math.min(1, (fx.pan || 0) + panOffset));
        panner = ac.createStereoPanner();
        panner.pan.setValueAtTime(finalPan, ac.currentTime);
        lastNode.connect(panner);
        lastNode = panner;
      } catch(e) {}
    }

    const dest = (stkLive && stkLive.busStings) ? stkLive.busStings : ac.destination;
    lastNode.connect(dest);

    // Reverb handling
    let send = null, localVerb = null;
    if (fx.verb > 0.01) {
      const verbTarget = (stkLive && stkLive.verbConvolver) ? stkLive.verbConvolver : null;
      if (verbTarget) {
        send = ac.createGain();
        send.gain.setValueAtTime(fx.verb, ac.currentTime);
        lastNode.connect(send);
        send.connect(verbTarget);
      } else if (typeof impulse === 'function') {
        try {
          localVerb = ac.createConvolver();
          localVerb.buffer = impulse(ac, 2.5, 7);
          localVerb.connect(dest);
          send = ac.createGain();
          send.gain.setValueAtTime(fx.verb, ac.currentTime);
          lastNode.connect(send);
          send.connect(localVerb);
        } catch(err){}
      }
    }

    src.start(0);

    const meta = getClipOrCutMeta(stg.clip);
    const title = (meta && meta.title) ? meta.title : (stg.name || stg.clip);
    stkFeedback('Triggered sting: ' + title + ' (' + (finalPitch >= 0 ? '+' : '') + finalPitch.toFixed(1) + ' st, ' + fmtPan(finalPan) + ')');

    const cleanNodes = [src, hp, lp, g, ws, panner, send, localVerb].filter(Boolean);
    if (stkLive) {
      stkLive.nodes.push(...cleanNodes);
    }

    src.onended = () => {
      if (stkLive) {
        cleanNodes.forEach(n => {
          const idx = stkLive.nodes.indexOf(n);
          if (idx >= 0) stkLive.nodes.splice(idx, 1);
        });
      }
      setTimeout(() => {
        cleanNodes.forEach(n => {
          try { n.disconnect(); } catch(e){}
        });
      }, 500);
    };
  } catch(e) {
    console.warn('Could not trigger sting ' + (stg ? stg.clip : ''), e);
  }
}



function getIntroLoopBadge(tr, totalDur) {
  if (!tr) return '';
  const d = totalDur || 30.0;
  const hasLoopPoints = (tr.loopStart != null && tr.loopStart > 0) || (tr.loopEnd != null && tr.loopEnd > 0 && tr.loopEnd < d);
  const hasIntroClip = !!tr.introClip;
  if (!hasLoopPoints && !hasIntroClip) return '';

  let label = '';
  if (hasIntroClip) {
    const im = getClipOrCutMeta(tr.introClip);
    label = 'Intro: ' + (im ? (im.title || tr.introClip) : tr.introClip);
  } else if (hasLoopPoints) {
    const startStr = (tr.loopStart || 0).toFixed(1) + 's';
    const endStr = (tr.loopEnd || d).toFixed(1) + 's';
    if (tr.loopStart > 0) {
      label = `Intro: 0-${startStr} &bull; Loop: ${startStr}-${endStr}`;
    } else {
      label = `Loop: 0-${endStr}`;
    }
  }
  return `<span class="stk-badge" style="background:#1d3b2b; color:#52c77d; border:1px solid #2a523b;" title="Custom Intro &amp; Loop Points">🔁 ${label}</span>`;
}

/* ---------- INTRO & LOOP POINTS MODAL ---------- */

function openIntroLoopModal(tr, groupName) {
  if (!tr || !tr.clip) {
    stkFeedback('Please select a clip for this track first.');
    return;
  }
  const meta = getClipOrCutMeta(tr.clip);
  const totalDur = (meta && meta.duration) ? meta.duration : 10.0;
  const title = (meta && meta.title) ? meta.title : tr.clip;
  const bpm = currentSoundtrack.bpm || 120;
  const meter = currentSoundtrack.meter || 4;
  const barDur = (60 / bpm) * meter;

  let loopStart = tr.loopStart != null ? Math.max(0, +tr.loopStart) : 0;
  let loopEnd = (tr.loopEnd != null && +tr.loopEnd > 0) ? Math.min(totalDur, +tr.loopEnd) : totalDur;
  let introClip = tr.introClip || '';

  let auditionCtx = null;
  let auditionSrc = null;
  let auditionGain = null;
  let auditionTimer = null;

  function stopAudition() {
    if (auditionTimer) { clearInterval(auditionTimer); auditionTimer = null; }
    if (auditionSrc) {
      try { auditionSrc.stop(); auditionSrc.disconnect(); } catch(e){}
      auditionSrc = null;
    }
    if (auditionCtx) {
      try { auditionCtx.close(); } catch(e){}
      auditionCtx = null;
    }
    const playStatus = modal.querySelector('#stk-intro-status');
    if (playStatus) playStatus.textContent = 'Audition stopped';
  }

  async function startAudition(offset, desc) {
    stopAudition();
    try {
      auditionCtx = new (window.AudioContext || window.webkitAudioContext)();
      const buf = await decode(tr.clip);
      auditionSrc = auditionCtx.createBufferSource();
      auditionSrc.buffer = buf;
      auditionSrc.loop = true;
      auditionSrc.loopStart = loopStart;
      auditionSrc.loopEnd = Math.min(buf.duration, Math.max(loopStart + 0.05, loopEnd));

      auditionGain = auditionCtx.createGain();
      auditionGain.gain.setValueAtTime(tr.vol != null ? tr.vol : 0.85, auditionCtx.currentTime);

      auditionSrc.connect(auditionGain);
      auditionGain.connect(auditionCtx.destination);

      const startPos = Math.max(0, Math.min(offset, buf.duration - 0.05));
      auditionSrc.start(0, startPos);

      const playStatus = modal.querySelector('#stk-intro-status');
      if (playStatus) playStatus.textContent = desc || 'Playing audition...';

      const t0 = auditionCtx.currentTime;
      auditionTimer = setInterval(() => {
        if (!auditionCtx || !auditionSrc) { clearInterval(auditionTimer); return; }
        const elapsed = auditionCtx.currentTime - t0;
        let curTime = startPos + elapsed;
        if (curTime > auditionSrc.loopEnd && auditionSrc.loop) {
          const span = auditionSrc.loopEnd - auditionSrc.loopStart;
          if (span > 0.05) {
            curTime = auditionSrc.loopStart + ((curTime - auditionSrc.loopEnd) % span);
          }
        }
        const cursor = modal.querySelector('#stk-intro-cursor');
        if (cursor) {
          const pct = Math.max(0, Math.min(100, (curTime / totalDur) * 100));
          cursor.style.left = pct + '%';
        }
        const timeReadout = modal.querySelector('#stk-intro-time-readout');
        if (timeReadout) timeReadout.textContent = curTime.toFixed(2) + 's / ' + totalDur.toFixed(2) + 's';
      }, 50);
    } catch(e) {
      console.warn('Audition error', e);
      const playStatus = modal.querySelector('#stk-intro-status');
      if (playStatus) playStatus.textContent = 'Audition error: ' + e.message;
    }
  }

  const modal = el('div', 'stk-modal');
  modal.style.position = 'fixed';
  modal.style.inset = '0';
  modal.style.background = 'rgba(0,0,0,0.75)';
  modal.style.zIndex = '9999';
  modal.style.display = 'flex';
  modal.style.alignItems = 'center';
  modal.style.justifyContent = 'center';

  modal.innerHTML = `
    <div style="background:var(--panel); border:1px solid var(--accent); border-radius:10px; width:540px; max-width:95vw; padding:18px 20px; box-shadow:0 8px 32px rgba(0,0,0,0.8);">
      <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:12px;">
        <strong style="font-size:15px; color:var(--fg);">🔁 Intro &amp; Loop Section Editor</strong>
        <button type="button" class="btn mini" id="stk-intro-close">&times;</button>
      </div>

      <div style="font-size:12px; color:var(--muted); margin-bottom:12px;">
        Track: <strong style="color:var(--fg);">${esc(title)}</strong> (${totalDur.toFixed(3)}s) &bull; Master Tempo: <strong>${bpm} BPM</strong> (${barDur.toFixed(2)}s/bar)
      </div>

      <!-- Visual Timeline Bar -->
      <div style="margin-bottom:14px;">
        <div style="display:flex; justify-content:space-between; font-size:11px; color:var(--muted); margin-bottom:4px;">
          <span>Timeline Preview</span>
          <span id="stk-intro-time-readout">0.00s / ${totalDur.toFixed(2)}s</span>
        </div>
        <div style="position:relative; height:34px; background:var(--bg); border:1px solid var(--line); border-radius:6px; overflow:hidden;">
          <div id="stk-intro-bar-intro" style="position:absolute; top:0; bottom:0; left:0; width:0%; background:rgba(240, 173, 78, 0.4); border-right:2px solid #f0ad4e; display:flex; align-items:center; justify-content:center; font-size:10px; font-weight:700; color:#f0ad4e; overflow:hidden; white-space:nowrap;">
            INTRO
          </div>
          <div id="stk-intro-bar-loop" style="position:absolute; top:0; bottom:0; left:0; width:100%; background:rgba(82, 199, 125, 0.35); border-right:2px solid #52c77d; display:flex; align-items:center; justify-content:center; font-size:10px; font-weight:700; color:#52c77d; overflow:hidden; white-space:nowrap;">
            🔁 REPEATING LOOP
          </div>
          <div id="stk-intro-cursor" style="position:absolute; top:0; bottom:0; left:0%; width:2px; background:#fff; box-shadow:0 0 6px #fff; pointer-events:none; transition:left 0.05s linear;"></div>
        </div>
        <div style="display:flex; justify-content:space-between; font-size:11px; margin-top:4px;" id="stk-intro-desc-readout">
          Calculating...
        </div>
      </div>

      <!-- Loop Points Configuration -->
      <div style="background:var(--bg); border:1px solid var(--line); border-radius:8px; padding:12px; margin-bottom:12px;">
        <!-- Intro End / Loop Start Point -->
        <div style="margin-bottom:12px;">
          <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:4px;">
            <label style="font-size:11px; font-weight:700; text-transform:uppercase; color:#f0ad4e;">
              1. Intro End / Loop Start (Plays once at start)
            </label>
            <span style="font-size:11px; font-family:var(--mono); color:var(--fg);" id="stk-intro-start-val">${loopStart.toFixed(2)}s</span>
          </div>
          <div style="display:flex; gap:8px; align-items:center;">
            <input type="range" id="stk-intro-start-range" min="0" max="${totalDur.toFixed(2)}" step="0.01" value="${loopStart}" style="flex:1;">
            <input type="number" id="stk-intro-start-num" min="0" max="${totalDur.toFixed(2)}" step="0.05" value="${loopStart.toFixed(2)}" style="width:70px; padding:3px 6px; font-size:12px;">
          </div>
          <div style="display:flex; gap:6px; flex-wrap:wrap; margin-top:6px;">
            <span style="font-size:10px; color:var(--muted); line-height:22px;">Snap Intro:</span>
            <button type="button" class="btn mini" id="stk-snap-in-0">0s (No Intro)</button>
            <button type="button" class="btn mini" id="stk-snap-in-1bar">1 Bar (${barDur.toFixed(2)}s)</button>
            <button type="button" class="btn mini" id="stk-snap-in-2bars">2 Bars (${(barDur*2).toFixed(2)}s)</button>
            <button type="button" class="btn mini" id="stk-snap-in-4bars">4 Bars (${(barDur*4).toFixed(2)}s)</button>
            <button type="button" class="btn mini" id="stk-snap-in-8bars">8 Bars (${(barDur*8).toFixed(2)}s)</button>
          </div>
        </div>

        <!-- Loop End Point -->
        <div>
          <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:4px;">
            <label style="font-size:11px; font-weight:700; text-transform:uppercase; color:#52c77d;">
              2. Loop End Point (Wraps back to Loop Start)
            </label>
            <span style="font-size:11px; font-family:var(--mono); color:var(--fg);" id="stk-intro-end-val">${loopEnd.toFixed(2)}s</span>
          </div>
          <div style="display:flex; gap:8px; align-items:center;">
            <input type="range" id="stk-intro-end-range" min="0.1" max="${totalDur.toFixed(2)}" step="0.01" value="${loopEnd}" style="flex:1;">
            <input type="number" id="stk-intro-end-num" min="0.1" max="${totalDur.toFixed(2)}" step="0.05" value="${loopEnd.toFixed(2)}" style="width:70px; padding:3px 6px; font-size:12px;">
          </div>
          <div style="display:flex; gap:6px; flex-wrap:wrap; margin-top:6px;">
            <span style="font-size:10px; color:var(--muted); line-height:22px;">Snap End:</span>
            <button type="button" class="btn mini" id="stk-snap-end-full">Track End (${totalDur.toFixed(2)}s)</button>
            <button type="button" class="btn mini" id="stk-snap-end-4bars">+4 Bars</button>
            <button type="button" class="btn mini" id="stk-snap-end-8bars">+8 Bars</button>
            <button type="button" class="btn mini" id="stk-snap-end-16bars">+16 Bars</button>
          </div>
        </div>
      </div>

      <!-- Separate Intro Clip Option -->
      <div style="background:var(--bg); border:1px solid var(--line); border-radius:8px; padding:10px 12px; margin-bottom:12px;">
        <div style="display:flex; justify-content:space-between; align-items:center;">
          <div>
            <label style="font-size:11px; font-weight:700; text-transform:uppercase; color:var(--accent); display:block;">
              Alternative: Separate Intro Clip
            </label>
            <span style="font-size:11px; color:var(--muted);" id="stk-intro-clip-name">
              ${introClip ? ('Intro: ' + esc((getClipOrCutMeta(introClip) || {}).title || introClip)) : 'None (using main track intro)'}
            </span>
          </div>
          <div style="display:flex; gap:6px;">
            <button type="button" class="btn mini" id="stk-intro-pick-btn">${introClip ? 'Change' : '+ Pick Intro Clip'}</button>
            ${introClip ? '<button type="button" class="btn mini" id="stk-intro-clear-clip-btn">&times; Clear</button>' : ''}
          </div>
        </div>
      </div>

      <!-- Interactive Audition Controls -->
      <div style="background:rgba(0,0,0,0.25); border:1px solid var(--line); border-radius:8px; padding:10px 12px; margin-bottom:14px;">
        <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:6px;">
          <span style="font-size:11px; font-weight:700; color:var(--fg);">Audition Preview</span>
          <span style="font-size:11px; color:var(--accent); font-style:italic;" id="stk-intro-status">Ready</span>
        </div>
        <div style="display:flex; gap:8px; flex-wrap:wrap;">
          <button type="button" class="btn mini" id="stk-aud-intro" title="Play from 2s before intro ends into the loop">▶ Intro &rarr; Loop</button>
          <button type="button" class="btn mini" id="stk-aud-seam" title="Play from 2.5s before loop ends to hear seam wrap">▶ Loop Seam Wrap</button>
          <button type="button" class="btn mini" id="stk-aud-start" title="Play from 0.0s">▶ From 0.0s</button>
          <button type="button" class="btn mini" id="stk-aud-stop">⏹ Stop</button>
        </div>
      </div>

      <!-- Modal Footer Actions -->
      <div style="display:flex; justify-content:space-between; align-items:center;">
        <button type="button" class="btn mini" id="stk-intro-reset">Reset to Full Loop</button>
        <div style="display:flex; gap:8px;">
          <button type="button" class="btn mini" id="stk-intro-cancel">Cancel</button>
          <button type="button" class="btn primary mini" id="stk-intro-apply">Apply Intro &amp; Loop</button>
        </div>
      </div>
    </div>
  `;

  document.body.appendChild(modal);

  function updateVisuals() {
    const introPct = Math.max(0, Math.min(100, (loopStart / totalDur) * 100));
    const loopSpan = Math.max(0.01, loopEnd - loopStart);
    const loopPct = Math.max(0, Math.min(100 - introPct, (loopSpan / totalDur) * 100));

    const barIntro = modal.querySelector('#stk-intro-bar-intro');
    const barLoop = modal.querySelector('#stk-intro-bar-loop');
    const startVal = modal.querySelector('#stk-intro-start-val');
    const endVal = modal.querySelector('#stk-intro-end-val');
    const descReadout = modal.querySelector('#stk-intro-desc-readout');

    if (barIntro) {
      barIntro.style.width = introPct + '%';
      barIntro.textContent = loopStart > 0.1 ? ('INTRO (' + loopStart.toFixed(1) + 's)') : '';
    }
    if (barLoop) {
      barLoop.style.left = introPct + '%';
      barLoop.style.width = loopPct + '%';
      barLoop.textContent = loopSpan > 0.5 ? ('🔁 LOOP (' + loopSpan.toFixed(1) + 's)') : 'LOOP';
    }
    if (startVal) startVal.textContent = loopStart.toFixed(2) + 's';
    if (endVal) endVal.textContent = loopEnd.toFixed(2) + 's';

    if (descReadout) {
      const barsInLoop = (loopSpan / barDur).toFixed(1);
      if (loopStart > 0) {
        descReadout.innerHTML = `
          <span style="color:#f0ad4e;"><strong>Intro:</strong> 0.00s &ndash; ${loopStart.toFixed(2)}s (${(loopStart / barDur).toFixed(1)} bars)</span>
          <span style="color:#52c77d;"><strong>Loop:</strong> ${loopStart.toFixed(2)}s &ndash; ${loopEnd.toFixed(2)}s (${loopSpan.toFixed(2)}s &bull; ${barsInLoop} bars)</span>
        `;
      } else {
        descReadout.innerHTML = `
          <span style="color:var(--muted);">No intro (loops immediately from 0.00s)</span>
          <span style="color:#52c77d;"><strong>Loop:</strong> 0.00s &ndash; ${loopEnd.toFixed(2)}s (${loopSpan.toFixed(2)}s &bull; ${barsInLoop} bars)</span>
        `;
      }
    }
  }

  const startRange = modal.querySelector('#stk-intro-start-range');
  const startNum = modal.querySelector('#stk-intro-start-num');
  const endRange = modal.querySelector('#stk-intro-end-range');
  const endNum = modal.querySelector('#stk-intro-end-num');

  function setLoopStart(val) {
    loopStart = Math.max(0, Math.min(+val, loopEnd - 0.05));
    startRange.value = loopStart;
    startNum.value = loopStart.toFixed(2);
    updateVisuals();
  }

  function setLoopEnd(val) {
    loopEnd = Math.max(loopStart + 0.05, Math.min(+val, totalDur));
    endRange.value = loopEnd;
    endNum.value = loopEnd.toFixed(2);
    updateVisuals();
  }

  startRange.oninput = e => setLoopStart(e.target.value);
  startNum.oninput = e => setLoopStart(e.target.value);
  endRange.oninput = e => setLoopEnd(e.target.value);
  endNum.oninput = e => setLoopEnd(e.target.value);

  // Snaps for Intro
  modal.querySelector('#stk-snap-in-0').onclick = () => setLoopStart(0);
  modal.querySelector('#stk-snap-in-1bar').onclick = () => setLoopStart(barDur);
  modal.querySelector('#stk-snap-in-2bars').onclick = () => setLoopStart(barDur * 2);
  modal.querySelector('#stk-snap-in-4bars').onclick = () => setLoopStart(barDur * 4);
  modal.querySelector('#stk-snap-in-8bars').onclick = () => setLoopStart(barDur * 8);

  // Snaps for Loop End
  modal.querySelector('#stk-snap-end-full').onclick = () => setLoopEnd(totalDur);
  modal.querySelector('#stk-snap-end-4bars').onclick = () => setLoopEnd(loopStart + barDur * 4);
  modal.querySelector('#stk-snap-end-8bars').onclick = () => setLoopEnd(loopStart + barDur * 8);
  modal.querySelector('#stk-snap-end-16bars').onclick = () => setLoopEnd(loopStart + barDur * 16);

  // Separate intro clip picker
  modal.querySelector('#stk-intro-pick-btn').onclick = () => {
    stopAudition();
    openClipPicker(cid => {
      introClip = cid;
      const im = getClipOrCutMeta(cid);
      modal.querySelector('#stk-intro-clip-name').textContent = 'Intro: ' + (im ? im.title : cid);
      updateVisuals();
    }, 'all');
  };

  const clearIntroBtn = modal.querySelector('#stk-intro-clear-clip-btn');
  if (clearIntroBtn) {
    clearIntroBtn.onclick = () => {
      introClip = '';
      modal.querySelector('#stk-intro-clip-name').textContent = 'None (using main track intro)';
      clearIntroBtn.remove();
    };
  }

  // Audition buttons
  modal.querySelector('#stk-aud-intro').onclick = () => {
    const startPos = Math.max(0, loopStart - 2.0);
    startAudition(startPos, 'Auditioning Intro &rarr; Loop boundary at ' + loopStart.toFixed(2) + 's...');
  };
  modal.querySelector('#stk-aud-seam').onclick = () => {
    const startPos = Math.max(loopStart, loopEnd - 2.5);
    startAudition(startPos, 'Auditioning Loop Seam wrap (' + loopEnd.toFixed(2) + 's &rarr; ' + loopStart.toFixed(2) + 's)...');
  };
  modal.querySelector('#stk-aud-start').onclick = () => {
    startAudition(0, 'Playing from beginning (0.00s)...');
  };
  modal.querySelector('#stk-aud-stop').onclick = stopAudition;

  // Close & Cancel
  modal.querySelector('#stk-intro-close').onclick = () => { stopAudition(); modal.remove(); };
  modal.querySelector('#stk-intro-cancel').onclick = () => { stopAudition(); modal.remove(); };

  // Reset to full loop
  modal.querySelector('#stk-intro-reset').onclick = () => {
    stopAudition();
    tr.loopStart = 0;
    tr.loopEnd = 0;
    tr.introClip = null;
    modal.remove();
    persistActiveSoundtrack();
    renderSoundtrackEditor();
    if (stkLive) playSoundtrack();
    stkFeedback('Reset "' + title + '" to normal continuous loop.');
  };

  // Apply
  modal.querySelector('#stk-intro-apply').onclick = () => {
    stopAudition();
    tr.loopStart = loopStart > 0.01 ? +loopStart.toFixed(4) : 0;
    tr.loopEnd = (loopEnd < totalDur - 0.01 && loopEnd > loopStart) ? +loopEnd.toFixed(4) : 0;
    tr.introClip = introClip || null;
    modal.remove();
    persistActiveSoundtrack();
    renderSoundtrackEditor();
    if (stkLive) playSoundtrack();
    const summary = tr.loopStart > 0
      ? `Intro: ${tr.loopStart.toFixed(2)}s | Loop: ${tr.loopStart.toFixed(2)}s - ${(tr.loopEnd || totalDur).toFixed(2)}s`
      : `Loop: 0.00s - ${(tr.loopEnd || totalDur).toFixed(2)}s`;
    stkFeedback(`Configured Intro &amp; Loop for "${title}" (${summary})`);
  };

  updateVisuals();
}

/* ---------- AUTO-ALIGN BEAT & TEMPO MODAL ---------- */

function openAutoAlignModal(tr, groupName) {
  const meta = getClipOrCutMeta(tr.clip);
  const myDur = meta ? (meta.duration || 5.0) : 5.0;
  const myName = meta ? (meta.title || tr.clip) : 'Selected Track';

  const otherTracks = [];
  if (currentSoundtrack.bed && currentSoundtrack.bed.major && currentSoundtrack.bed.major.clip && currentSoundtrack.bed.major !== tr) {
    otherTracks.push({ role: 'Major Bed', item: currentSoundtrack.bed.major });
  }
  (currentSoundtrack.bed && currentSoundtrack.bed.minors || []).forEach((m, i) => {
    if (m !== tr && m.clip) otherTracks.push({ role: 'Minor Bed #' + (i + 1), item: m });
  });
  (currentSoundtrack.combat && currentSoundtrack.combat.dangerTracks || []).forEach((t, i) => {
    if (t !== tr && t.clip) otherTracks.push({ role: 'Danger #' + (i + 1), item: t });
  });
  (currentSoundtrack.combat && currentSoundtrack.combat.fullCombatTracks || []).forEach((t, i) => {
    if (t !== tr && t.clip) otherTracks.push({ role: 'Combat #' + (i + 1), item: t });
  });

  const modal = el('div', 'stk-modal');
  modal.style.position = 'fixed';
  modal.style.inset = '0';
  modal.style.background = 'rgba(0,0,0,0.75)';
  modal.style.zIndex = '9999';
  modal.style.display = 'flex';
  modal.style.alignItems = 'center';
  modal.style.justifyContent = 'center';

  modal.innerHTML = `
    <div style="background:var(--panel); border:1px solid var(--accent); border-radius:10px; width:480px; max-width:95vw; padding:18px 20px; box-shadow:0 8px 32px rgba(0,0,0,0.8);">
      <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:12px;">
        <strong style="font-size:15px; color:var(--fg);">⚡ Auto-Align Beat &amp; Tempo Ratio</strong>
        <button type="button" class="btn mini" id="stk-align-close">&times;</button>
      </div>
      <div style="font-size:12px; color:var(--muted); margin-bottom:14px;">
        Align <strong>${esc(myName)}</strong> (${myDur.toFixed(3)}s) to match another track or snap to the Master BPM grid without pitch distortion.
      </div>

      <div style="margin-bottom:14px; background:var(--bg); border:1px solid var(--line); border-radius:8px; padding:12px;">
        <label style="font-size:11px; font-weight:700; text-transform:uppercase; color:var(--accent); display:block; margin-bottom:6px;">
          Option 1: Align to Another Track
        </label>
        <div style="margin-bottom:8px;">
          <select id="stk-align-ref-sel" style="width:100%; padding:6px 8px; border-radius:6px; font-size:12px;">
            ${otherTracks.length ? otherTracks.map((ot, i) => {
              const om = getClipOrCutMeta(ot.item.clip);
              const oTitle = om ? (om.title || ot.item.clip) : ot.item.clip;
              const oDur = om ? (om.duration || 5.0) : 5.0;
              const isSignal = /signal/i.test(oTitle);
              return `<option value="${i}" ${isSignal ? 'selected' : ''}>${esc(ot.role)}: ${esc(oTitle)} (${oDur.toFixed(3)}s)</option>`;
            }).join('') : '<option value="">No other tracks available</option>'}
          </select>
        </div>
        <div style="display:flex; align-items:center; justify-content:space-between; gap:10px;">
          <span style="font-size:11px; color:var(--muted);">Bar / Measure Ratio:</span>
          <select id="stk-align-ratio" style="padding:4px 8px; border-radius:6px; font-size:12px;">
            <option value="1">1 : 1 (Equal bar length)</option>
            <option value="2">2 : 1 (This track plays 2x faster)</option>
            <option value="0.5">1 : 2 (This track plays half as fast)</option>
            <option value="4">4 : 1 (Quarter bar)</option>
          </select>
        </div>
        <div style="margin-top:10px; padding:8px 10px; background:rgba(0,0,0,0.25); border-radius:6px; font-size:11px; font-family:var(--mono); color:var(--fg);" id="stk-align-calc-preview">
          Calculating...
        </div>
        <div style="text-align:right; margin-top:8px;">
          <button type="button" class="btn primary mini" id="stk-align-apply-track" ${!otherTracks.length ? 'disabled' : ''}>Apply Track Alignment</button>
        </div>
      </div>

      <div style="background:var(--bg); border:1px solid var(--line); border-radius:8px; padding:12px;">
        <label style="font-size:11px; font-weight:700; text-transform:uppercase; color:var(--accent); display:block; margin-bottom:6px;">
          Option 2: Snap to Master BPM (${currentSoundtrack.bpm || 120} BPM)
        </label>
        <div style="display:flex; align-items:center; justify-content:space-between; gap:10px; margin-bottom:8px;">
          <span style="font-size:11px; color:var(--muted);">Fit into Musical Bars:</span>
          <select id="stk-align-bpm-bars" style="padding:4px 8px; border-radius:6px; font-size:12px;">
            <option value="1">1 Bar (4 beats)</option>
            <option value="2" selected>2 Bars (8 beats)</option>
            <option value="4">4 Bars (16 beats)</option>
            <option value="8">8 Bars (32 beats)</option>
          </select>
        </div>
        <div style="text-align:right;">
          <button type="button" class="btn primary mini" id="stk-align-apply-bpm">Snap to BPM Grid</button>
        </div>
      </div>
    </div>
  `;

  document.body.appendChild(modal);

  const updatePreview = () => {
    if (!otherTracks.length) return;
    const refIdx = +modal.querySelector('#stk-align-ref-sel').value;
    const ref = otherTracks[refIdx];
    if (!ref) return;
    const refMeta = getClipOrCutMeta(ref.item.clip);
    const refEffectiveFx = getTrackEffectiveFx(ref.item);
    const refDur = (refMeta && refMeta.duration) ? refMeta.duration : 5.0;
    const refEffectiveDur = refDur / Math.max(0.1, refEffectiveFx.speed || 1.0);

    const ratio = +modal.querySelector('#stk-align-ratio').value || 1.0;
    const targetSpeed = (myDur / refEffectiveDur) * ratio;

    modal.querySelector('#stk-align-calc-preview').innerHTML = `
      Reference: ${refEffectiveDur.toFixed(3)}s &bull; This clip: ${myDur.toFixed(3)}s<br>
      <strong>Exact Speed Ratio: ${targetSpeed.toFixed(6)}x</strong>
    `;
  };

  if (otherTracks.length) {
    modal.querySelector('#stk-align-ref-sel').onchange = updatePreview;
    modal.querySelector('#stk-align-ratio').onchange = updatePreview;
    updatePreview();
  }

  modal.querySelector('#stk-align-close').onclick = () => modal.remove();

  modal.querySelector('#stk-align-apply-track').onclick = () => {
    const refIdx = +modal.querySelector('#stk-align-ref-sel').value;
    const ref = otherTracks[refIdx];
    if (!ref) return;
    const refMeta = getClipOrCutMeta(ref.item.clip);
    const refEffectiveFx = getTrackEffectiveFx(ref.item);
    const refDur = (refMeta && refMeta.duration) ? refMeta.duration : 5.0;
    const refEffectiveDur = refDur / Math.max(0.1, refEffectiveFx.speed || 1.0);
    const ratio = +modal.querySelector('#stk-align-ratio').value || 1.0;
    const targetSpeed = +((myDur / refEffectiveDur) * ratio).toFixed(6);

    tr.speed = targetSpeed;
    tr.__userSpeed = true;
    if (tr.__nodeSrc) {
      if (tr.__nodeShifter) {
        tr.__nodeSrc.playbackRate.value = tr.speed;
      } else {
        const p = tr.pitch || 0;
        tr.__nodeSrc.playbackRate.value = tr.speed * Math.pow(2, p / 12);
      }
    }
    persistActiveSoundtrack();
    renderSoundtrackEditor();
    modal.remove();
    stkFeedback('Auto-aligned to ' + (refMeta ? refMeta.title : 'track') + ' (Speed: ' + targetSpeed.toFixed(4) + 'x)');
  };

  modal.querySelector('#stk-align-apply-bpm').onclick = () => {
    const bars = +modal.querySelector('#stk-align-bpm-bars').value || 2;
    const bpm = currentSoundtrack.bpm || 120;
    const meter = currentSoundtrack.meter || 4;
    const barDur = (60 / bpm) * meter;
    const targetDur = barDur * bars;
    const targetSpeed = +(myDur / targetDur).toFixed(6);

    tr.speed = targetSpeed;
    tr.__userSpeed = true;
    if (tr.__nodeSrc) {
      if (tr.__nodeShifter) {
        tr.__nodeSrc.playbackRate.value = tr.speed;
      } else {
        const p = tr.pitch || 0;
        tr.__nodeSrc.playbackRate.value = tr.speed * Math.pow(2, p / 12);
      }
    }
    persistActiveSoundtrack();
    renderSoundtrackEditor();
    modal.remove();
    stkFeedback('Snapped to ' + bars + ' bars of ' + bpm + ' BPM (Speed: ' + targetSpeed.toFixed(4) + 'x)');
  };
}

/* ---------- BEAT QUANTIZATION & TRANSITIONS SCHEDULER ---------- */

function getNextQuantizedTime(ac, bpm = 120, meter = 4, quantize = 'bar', t0 = 0) {
  if (quantize === 'instant') return ac.currentTime;
  const bDur = 60 / Math.max(20, bpm);
  const qDur = (quantize === 'beat') ? bDur : (bDur * Math.max(1, meter));
  const elapsed = Math.max(0, ac.currentTime - (t0 || 0));
  const nextQ = Math.ceil((elapsed + 0.05) / qDur) * qDur;
  return (t0 || 0) + nextQ;
}

async function triggerTransitionFX(type, atTime = 0) {
  if (!stkLive) return;
  const stk = stkLive.stk;
  if (!stk.transitions) return;
  let clipId = null;
  if (type === 'riser') clipId = stk.transitions.riserClip;
  else if (type === 'hit') clipId = stk.transitions.hitClip;
  else if (type === 'tail') clipId = stk.transitions.tailClip;
  if (!clipId) return;

  try {
    const ac = stkLive.c;
    const buf = await decode(clipId);
    const src = ac.createBufferSource();
    src.buffer = buf;
    const g = ac.createGain();
    g.gain.setValueAtTime(stk.transitions.vol != null ? stk.transitions.vol : 0.90, ac.currentTime);
    src.connect(g);
    g.connect(stkLive.busTransitions);
    const startT = Math.max(ac.currentTime, atTime || ac.currentTime);
    src.start(startT);
    stkFeedback(`⚡ Transition ${type.toUpperCase()} fired (${clipId})`);
  } catch(e) {
    console.warn(`Transition ${type} trigger error:`, e);
  }
}

async function auditionTransitionClip(clipId, vol = 0.90) {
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
}

function setCombatIntensity(newLevel) {
  if (!currentSoundtrack) return;
  currentSoundtrack.combat.intensity = newLevel;
  ensureCombatTracks(currentSoundtrack.combat);

  if ($('stk-combat-off')) $('stk-combat-off').setAttribute('aria-pressed', newLevel === 0 ? 'true' : 'false');
  if ($('stk-combat-danger')) $('stk-combat-danger').setAttribute('aria-pressed', newLevel === 1 ? 'true' : 'false');
  if ($('stk-combat-full')) $('stk-combat-full').setAttribute('aria-pressed', newLevel === 2 ? 'true' : 'false');

  if (!stkLive) {
    renderSoundtrackEditor();
    return;
  }

  const G = stkLive, ac = G.c, now = ac.currentTime;
  const stk = G.stk;
  const oldLevel = G.combatState;

  if (newLevel > oldLevel) {
    const nextDownbeat = getNextQuantizedTime(ac, stk.bpm || 120, stk.meter || 4, stk.quantize || 'bar', G.t0);
    const delta = Math.max(0, nextDownbeat - now);

    if (stk.transitions && stk.transitions.autoOnCombat) {
      if (stk.transitions.riserClip) {
        triggerTransitionFX('riser', now);
      }
      if (stk.transitions.hitClip) {
        triggerTransitionFX('hit', nextDownbeat);
      }
    }

    const additive = stk.combat.layerProgression !== false;
    if (newLevel === 1) {
      if (G.busCombatDanger) {
        G.busCombatDanger.gain.setValueAtTime(0, nextDownbeat);
        G.busCombatDanger.gain.linearRampToValueAtTime(1.0, nextDownbeat + 0.1);
      }
      if (G.busCombatFull) G.busCombatFull.gain.setTargetAtTime(0.0, nextDownbeat, 0.2);
    } else if (newLevel === 2) {
      if (G.busCombatFull) {
        G.busCombatFull.gain.setValueAtTime(0, nextDownbeat);
        G.busCombatFull.gain.linearRampToValueAtTime(1.0, nextDownbeat + 0.1);
      }
      if (G.busCombatDanger) {
        if (additive) G.busCombatDanger.gain.setTargetAtTime(1.0, nextDownbeat, 0.2);
        else G.busCombatDanger.gain.setTargetAtTime(0.0, nextDownbeat, 0.2);
      }
    }

    if (stk.transitions && stk.transitions.filterSweep && G.busBedFilter) {
      G.busBedFilter.frequency.setValueAtTime(20000, nextDownbeat);
      G.busBedFilter.frequency.exponentialRampToValueAtTime(320, nextDownbeat + 0.35);
    }

    G.combatState = newLevel;
    G.combatHoldEnd = 0;
    stkFeedback(`Combat Level ${newLevel} scheduled for downbeat in ${delta.toFixed(2)}s`);
  } else if (newLevel < oldLevel) {
    if (newLevel === 0) {
      if (stk.transitions && stk.transitions.tailClip) {
        triggerTransitionFX('tail', now);
      }
      G.combatHoldEnd = now + (stk.combat.holdTail || 5.0);
      stkFeedback(`Leaving combat. Hold tail active for ${(stk.combat.holdTail || 5.0).toFixed(1)}s`);
    } else {
      G.combatState = newLevel;
      G.combatHoldEnd = 0;
      if (G.busCombatDanger) G.busCombatDanger.gain.setTargetAtTime(1.0, now, 0.3);
      if (G.busCombatFull) G.busCombatFull.gain.setTargetAtTime(0.0, now, 0.3);
    }

    if (stk.transitions && stk.transitions.filterSweep && G.busBedFilter && newLevel === 0) {
      G.busBedFilter.frequency.setTargetAtTime(20000, now, 0.8);
    }
  }

  renderSoundtrackEditor();
}

/* ---------- REGION TRANSITION CROSSFADE (AUDIO LAB) ---------- */

async function crossfadeToSoundtrack(targetStk, dur = 8.0) {
  if (!stkLive) {
    currentSoundtrack = targetStk;
    renderSoundtrackEditor();
    playSoundtrack(currentSoundtrack);
    return;
  }

  isCrossfading = true;
  const G = stkLive, ac = G.c, now = ac.currentTime;
  const progBox = $('stk-xfade-prog'), progBar = $('stk-xfade-bar');
  if (progBox) progBox.style.display = 'block';
  if (progBar) progBar.style.width = '0%';

  stkFeedback('Crossfading: ' + currentSoundtrack.name + ' ➔ ' + targetStk.name + ' (' + dur + 's)...');

  const newBusBed = ac.createGain(), newBusEnv = ac.createGain(), newBusEnvDuck = ac.createGain(), newBusStings = ac.createGain(), newBusCombat = ac.createGain();
  newBusBed.connect(G.crossfadeB);
  newBusEnvDuck.connect(newBusEnv);
  newBusEnv.connect(G.crossfadeB);
  newBusStings.connect(G.crossfadeB);
  newBusCombat.connect(G.crossfadeB);

  // Setup Major Bed of target
  if (targetStk.bed.major && targetStk.bed.major.clip) {
    try {
      const buf = await decode(targetStk.bed.major.clip);
      const src = ac.createBufferSource();
      src.buffer = loopable(buf, 2.0);
      src.loop = true;
      const g = ac.createGain();
      g.gain.setValueAtTime(targetStk.bed.major.vol || 0.85, ac.currentTime);
      src.connect(g);
      g.connect(newBusBed);
      src.start(0);
      G.nodes.push(src, g);
    } catch(e){}
  }

  // Setup Env loops of target
  if (targetStk.env && targetStk.env.tracks) {
    for (const ev of targetStk.env.tracks) {
      if (!ev.clip) continue;
      try {
        const buf = await decode(ev.clip);
        const src = ac.createBufferSource();
        src.buffer = loopable(buf, 2.0);
        src.loop = true;
        const g = ac.createGain();
        g.gain.setValueAtTime(ev.vol || 0.70, ac.currentTime);
        src.connect(g);
        g.connect(newBusEnvDuck);
        src.start(0);
        G.nodes.push(src, g);
      } catch(e){}
    }
  }

  // Equal-Power Cosine Gain Curves & Spectral LPF Filter Sweeps
  if (targetStk.transitions && targetStk.transitions.autoOnXfade && targetStk.transitions.riserClip) {
    triggerTransitionFX('riser', now);
  }

  const N = 64;
  const curveOut = new Float32Array(N);
  const curveIn = new Float32Array(N);
  for (let i = 0; i < N; i++) {
    const p = i / (N - 1);
    curveOut[i] = Math.cos((p * Math.PI) / 2);
    curveIn[i] = Math.sin((p * Math.PI) / 2);
  }

  G.crossfadeA.gain.setValueCurveAtTime(curveOut, now, dur);
  G.crossfadeB.gain.setValueCurveAtTime(curveIn, now, dur);

  if (G.crossfadeAFilter) {
    G.crossfadeAFilter.frequency.setValueAtTime(20000, now);
    G.crossfadeAFilter.frequency.exponentialRampToValueAtTime(220, now + dur * 0.65);
  }
  if (G.crossfadeBFilter) {
    G.crossfadeBFilter.frequency.setValueAtTime(220, now);
    G.crossfadeBFilter.frequency.exponentialRampToValueAtTime(20000, now + dur);
  }

  const startXf = Date.now();
  const xfTimer = setInterval(() => {
    const elapsed = (Date.now() - startXf) / 1000;
    const pct = Math.min(100, Math.round((elapsed / dur) * 100));
    if (progBar) progBar.style.width = pct + '%';
    if (elapsed >= dur) {
      clearInterval(xfTimer);
      if (progBox) progBox.style.display = 'none';
      currentSoundtrack = targetStk;
      isCrossfading = false;
      renderSoundtrackEditor();
      playSoundtrack(currentSoundtrack);
      stkFeedback('Crossfade complete. Active soundtrack: ' + currentSoundtrack.name);
    }
  }, 50);
}

/* ---------- CLIP PICKER MODAL (WITH SAVED CUT CLIPS & AUDITION PLAYBACK) ---------- */

function openClipPicker(onSelect, filterCat) {
  const modal = el('div', 'stk-modal');
  const box = el('div', 'stk-modal-box');
  box.style.maxWidth = '840px';
  box.style.width = '95vw';

  const head = el('div', 'stk-modal-head', '<h3>Select Clip for Soundtrack</h3><button type="button" class="btn mini">&times; Close</button>');
  const body = el('div', 'stk-modal-body');

  let currentCat = filterCat || 'all';
  let currentSort = 'cat';
  let isGrouped = true;
  let activePreviewAudio = null;
  let activePreviewBtn = null;
  let activePreviewItem = null;
  let activePreviewProg = null;
  let activePreviewTime = null;

  function stopActivePreview() {
    if (activePreviewAudio) {
      try {
        if (typeof activePreviewAudio.pause === 'function') activePreviewAudio.pause();
        if (activePreviewAudio.currentTime != null) activePreviewAudio.currentTime = 0;
      } catch(e){}
      activePreviewAudio = null;
    }
    if (activePreviewBtn) {
      activePreviewBtn.innerHTML = PLAY;
      activePreviewBtn = null;
    }
    if (activePreviewItem) {
      activePreviewItem.classList.remove('on');
      activePreviewItem = null;
    }
    if (activePreviewProg) {
      activePreviewProg.style.width = '0%';
      activePreviewProg = null;
    }
    if (activePreviewTime) {
      activePreviewTime.textContent = activePreviewTime.dataset.dur || '';
      activePreviewTime = null;
    }
  }

  // Gather all available clips: saved cuts + catalog clips!
  const savedCutList = typeof localCuts !== 'undefined' ? [...(localCuts || []).map(c => ({ ...c, local: true })), ...(sharedCuts || [])] : [];
  const cutClipItems = savedCutList.map(cut => {
    const parent = CLIPS[cut.clip] || DATA.clips.find(x => x.id === cut.clip) || {};
    const dur = Math.max(0.1, (cut.end || 0) - (cut.start || 0));
    return {
      id: cut.id,
      title: cut.name || 'Saved Cut Clip',
      category: 'cut',
      parentCategory: parent.category || 'amb.bed',
      user: cut.by || (cut.local ? 'Saved on this device' : 'Shared Cut'),
      duration: dur,
      isCut: true,
      parentClip: cut.clip,
      parentTitle: parent.title || cut.clip,
      start: cut.start,
      end: cut.end,
      xf: cut.xf || 0,
      tags: ['cut', 'saved cut', ...(parent.tags || [])],
      origFile: parent.origFile || '',
      file: parent.file
    };
  });

  // Ensure all cuts are registered in CLIPS
  cutClipItems.forEach(c => { CLIPS[c.id] = c; });

  const allAvailableClips = [...cutClipItems, ...DATA.clips];

  // 1. Search, Sort & Group Controls Bar
  const ctrlRow = el('div', 'row', `
    <input type="search" placeholder="Search title, category, tags, filename, saved cuts..." class="fmt stk-picker-q" style="flex:2; min-width:200px;">
    <label style="display:flex; align-items:center; gap:6px; font-size:12px; margin:0; white-space:nowrap;">
      <span>Sort by:</span>
      <select class="fmt stk-picker-sort" style="font-size:12px; padding:5px 8px; border-radius:6px; background:var(--bg); color:var(--fg); border:1px solid var(--line);">
        <option value="cat">Category (A ➔ Z)</option>
        <option value="title">Title (A ➔ Z)</option>
        <option value="dur_desc">Duration (Longest first)</option>
        <option value="dur_asc">Duration (Shortest first)</option>
      </select>
    </label>
    <label class="check" style="margin:0; font-size:12px; white-space:nowrap;" title="Group clips under category headers">
      <input type="checkbox" class="stk-picker-group" checked> Group
    </label>
  `);

  const qInput = ctrlRow.querySelector('.stk-picker-q');
  const sortSel = ctrlRow.querySelector('.stk-picker-sort');
  const groupChk = ctrlRow.querySelector('.stk-picker-group');

  // 2. Category Chips Bar (identical to Library page + Saved Cuts chip)
  const chipsBar = el('div', 'chips', '');
  chipsBar.style.marginTop = '4px';
  chipsBar.style.marginBottom = '6px';
  chipsBar.style.maxHeight = '90px';
  chipsBar.style.overflowY = 'auto';

  // Calculate category counts
  const catCounts = { cut: cutClipItems.length };
  DATA.clips.forEach(c => { catCounts[c.category] = (catCounts[c.category] || 0) + 1; });
  const catMap = { cut: 'Saved Cut Clips' };
  DATA.categories.forEach(c => { catMap[c.id] = c.name; });

  function renderCategoryChips() {
    chipsBar.textContent = '';

    // "All" chip
    const allChip = el('button', 'chip', 'All <span>' + allAvailableClips.length + '</span>');
    allChip.type = 'button';
    allChip.setAttribute('aria-pressed', currentCat === 'all' || !currentCat ? 'true' : 'false');
    allChip.onclick = () => {
      currentCat = 'all';
      renderCategoryChips();
      renderPickerList();
    };
    chipsBar.appendChild(allChip);

    // "Saved Cuts" chip (if any saved cuts exist)
    if (cutClipItems.length > 0) {
      const cutsChip = el('button', 'chip', '✂️ Saved Cuts <span>' + cutClipItems.length + '</span>');
      cutsChip.type = 'button';
      cutsChip.setAttribute('aria-pressed', currentCat === 'cut' ? 'true' : 'false');
      cutsChip.onclick = () => {
        currentCat = currentCat === 'cut' ? 'all' : 'cut';
        renderCategoryChips();
        renderPickerList();
      };
      chipsBar.appendChild(cutsChip);
    }

    // Individual category chips
    DATA.categories.forEach(cat => {
      const count = catCounts[cat.id] || 0;
      if (!count) return;
      const isPressed = currentCat === cat.id || (
        (currentCat === 'music' && cat.id.startsWith('music.')) ||
        (currentCat === 'amb' && cat.id.startsWith('amb.')) ||
        (currentCat === 'sfx' && cat.id.startsWith('sfx.'))
      );
      const chip = el('button', 'chip', esc(cat.name) + ' <span>' + count + '</span>');
      chip.type = 'button';
      chip.setAttribute('aria-pressed', isPressed ? 'true' : 'false');
      chip.onclick = () => {
        if (currentCat === cat.id) {
          currentCat = 'all';
        } else {
          currentCat = cat.id;
        }
        renderCategoryChips();
        renderPickerList();
      };
      chipsBar.appendChild(chip);
    });
  }

  // 3. Status readout row
  const statusRow = el('div', '', `
    <div style="display:flex; justify-content:space-between; align-items:center; font-size:12px; color:var(--muted); padding:2px 4px;">
      <span class="stk-picker-count">Showing clips...</span>
      <button type="button" class="btn mini stk-picker-clear" style="padding:2px 8px; font-size:11px;">Clear Filters</button>
    </div>
  `);
  const countSpan = statusRow.querySelector('.stk-picker-count');
  statusRow.querySelector('.stk-picker-clear').onclick = () => {
    qInput.value = '';
    currentCat = 'all';
    currentSort = 'cat';
    sortSel.value = 'cat';
    renderCategoryChips();
    renderPickerList();
  };

  // 4. Clips List Container
  const list = el('div', 'strips', '');
  list.style.maxHeight = '52vh';
  list.style.overflowY = 'auto';
  list.style.paddingRight = '4px';

  function clipMatchesCat(c, catTarget) {
    if (!catTarget || catTarget === 'all') return true;
    const cat = c.category || '';
    const pCat = c.parentCategory || '';
    if (catTarget === 'cut') return !!c.isCut;
    if (catTarget === 'music') return cat.startsWith('music.') || (c.isCut && pCat.startsWith('music.'));
    if (catTarget === 'amb') return cat.startsWith('amb.') || (c.isCut && pCat.startsWith('amb.'));
    if (catTarget === 'sfx') return cat.startsWith('sfx.') || (c.isCut && pCat.startsWith('sfx.'));
    return cat === catTarget || (c.isCut && pCat === catTarget);
  }

  function clipMatchesQuery(c, qStr) {
    if (!qStr) return true;
    const n = (typeof noteOf === 'function' && c.id ? noteOf(c.id) : null) || {};
    const hay = [
      c.id || '', c.title || '', c.user || '', c.category || '',
      c.isCut ? 'cut saved cut' : '',
      c.isCut ? (c.parentTitle || '') : '',
      (catMap[c.category] || ''),
      (c.tags || []).join(' '),
      c.origFile || '',
      c.file || '',
      n.text || '', n.use || ''
    ].join(' ').toLowerCase();
    const hayNorm = hay.replace(/[-_./]/g, ' ');
    return qStr.split(/\s+/).every(w => hay.includes(w) || hayNorm.includes(w));
  }

  function renderPickerList() {
    stopActivePreview();
    list.textContent = '';
    const q = (qInput && qInput.value ? qInput.value : '').toLowerCase().trim();

    let matches = allAvailableClips.filter(c => clipMatchesQuery(c, q));
    let crossCatFallback = false;

    if (currentCat && currentCat !== 'all') {
      const inCat = matches.filter(c => clipMatchesCat(c, currentCat));
      if (inCat.length > 0 || !q) {
        matches = inCat;
      } else {
        crossCatFallback = true;
      }
    }

    countSpan.textContent = 'Showing ' + matches.length + ' of ' + allAvailableClips.length + ' clips' + 
      (crossCatFallback ? ' (found across other categories)' : '') + 
      (cutClipItems.length ? ' (' + cutClipItems.length + ' saved cuts)' : '');

    if (!matches.length) {
      list.innerHTML = '<p class="empty" style="text-align:center; padding:24px; color:var(--muted);">No clips match the search query.</p>';
      return;
    }

    // Sort matches
    matches.sort((a, b) => {
      if (currentSort === 'cat') {
        if (a.isCut && !b.isCut) return -1;
        if (!a.isCut && b.isCut) return 1;
        const catA = (catMap[a.category] || a.category).toLowerCase();
        const catB = (catMap[b.category] || b.category).toLowerCase();
        if (catA !== catB) return catA.localeCompare(catB);
        return (a.title || '').localeCompare(b.title || '');
      } else if (currentSort === 'title') {
        return (a.title || '').localeCompare(b.title || '');
      } else if (currentSort === 'dur_desc') {
        return (b.duration || 0) - (a.duration || 0);
      } else if (currentSort === 'dur_asc') {
        return (a.duration || 0) - (b.duration || 0);
      }
      return 0;
    });

    let lastCat = null;
    const maxVisible = q ? 200 : (currentCat === 'all' ? 120 : 200);

    matches.slice(0, maxVisible).forEach(c => {
      if (isGrouped && c.category !== lastCat) {
        lastCat = c.category;
        const catHeader = el('div', '', `
          <div style="font-size:11px; font-weight:700; text-transform:uppercase; letter-spacing:0.06em; color:var(--accent); padding:10px 4px 4px 4px; border-bottom:1px solid var(--line); margin-top:8px; display:flex; justify-content:space-between;">
            <span>${c.isCut ? '✂️ SAVED CUT CLIPS' : '📁 ' + esc(catMap[c.category] || c.category)}</span>
            <span style="font-weight:400; color:var(--muted);">${c.isCut ? cutClipItems.length : (catCounts[c.category] || 0)} clips</span>
          </div>
        `);
        list.appendChild(catHeader);
      }

      const item = el('div', 'strip');
      if (c.isCut) {
        item.style.borderLeft = '3px solid #b5651d';
      }

      const pBtn = el('button', 'play', PLAY);
      pBtn.type = 'button';
      pBtn.setAttribute('aria-label', 'Play or pause ' + c.title);

      const meta = el('div', 'meta');
      meta.innerHTML = `
        <div class="name" style="font-weight:600; color:var(--fg); cursor:pointer;" title="Click to play or pause">${esc(c.title)}</div>
        <div class="sub" style="font-size:12px; color:var(--muted);">
          ${c.isCut ? '<span class="stk-badge" style="background:#2a1f4a; color:#c4a2ff; border:1px solid #5a3ba8; margin-right:4px;">✂️ Saved Cut</span>' : ''}
          <span style="display:inline-block; padding:1px 6px; border-radius:4px; background:var(--bg); border:1px solid var(--line); font-size:10px; font-weight:500; margin-right:4px;">${esc(catMap[c.category] || c.category)}</span>
          &middot; ${fmt(c.duration)}
          ${c.isCut ? ' &middot; <span style="color:var(--muted);">from ' + esc(c.parentTitle) + ' (' + (c.start||0).toFixed(1) + 's - ' + (c.end||0).toFixed(1) + 's' + (c.xf ? ' · loop xf ' + c.xf + 's' : '') + ')</span>' : ''}
          ${!c.isCut && c.tags && c.tags.length ? ' &middot; ' + esc(c.tags.slice(0, 3).join(', ')) : ''}
          ${c.origFile ? ' &middot; 📁 ' + esc(c.origFile) : ''}
        </div>
      `;

      const selBtn = el('button', 'btn mini primary', 'Select Clip');
      selBtn.style.padding = '6px 14px';
      selBtn.style.fontWeight = '600';
      selBtn.onclick = () => {
        stopActivePreview();
        onSelect(c.id);
        closeModal();
      };

      const track = el('div', 'track');
      const prog = el('div', 'prog', '<i style="width:0%"></i>');
      const progBar = prog.firstChild;
      const timeSpan = el('span', 'time', '0:00 / ' + fmt(c.duration));
      timeSpan.dataset.dur = '0:00 / ' + fmt(c.duration);
      track.append(prog, timeSpan);

      function togglePlay() {
        if (activePreviewAudio && activePreviewBtn === pBtn) {
          stopActivePreview();
          return;
        }
        stopActivePreview();

        if (c.isCut) {
          pBtn.innerHTML = PAUSE;
          item.classList.add('on');
          decode(c.id).then(buf => {
            const ac = (stkLive && stkLive.c) || audioCtx();
            const src = ac.createBufferSource();
            src.buffer = buf;
            src.loop = true;
            const g = ac.createGain();
            g.gain.setValueAtTime(0.85, ac.currentTime);
            src.connect(g);
            g.connect(ac.destination);
            src.start(0);

            const startTime = ac.currentTime;
            const dur = buf.duration;
            const timer = setInterval(() => {
              if (!activePreviewAudio) { clearInterval(timer); return; }
              const elapsed = (ac.currentTime - startTime) % dur;
              progBar.style.width = Math.min(100, (elapsed / dur) * 100) + '%';
              timeSpan.textContent = fmt(elapsed) + ' / ' + fmt(dur);
            }, 60);

            activePreviewAudio = {
              pause: () => {
                clearInterval(timer);
                try { src.stop(); } catch(e){}
              }
            };
            activePreviewBtn = pBtn;
            activePreviewItem = item;
            activePreviewProg = progBar;
            activePreviewTime = timeSpan;
          }).catch(err => {
            timeSpan.textContent = 'Cut decode error';
            stopActivePreview();
          });
          return;
        }

        const a = new Audio(c.file);
        a.volume = 0.85;

        a.ontimeupdate = () => {
          const d = a.duration || c.duration || 1;
          progBar.style.width = Math.min(100, (a.currentTime / d) * 100) + '%';
          timeSpan.textContent = fmt(a.currentTime) + ' / ' + fmt(d);
        };
        a.onended = () => {
          stopActivePreview();
        };
        a.onerror = () => {
          timeSpan.textContent = 'Preview error';
          stopActivePreview();
        };

        a.play().then(() => {
          activePreviewAudio = a;
          activePreviewBtn = pBtn;
          activePreviewItem = item;
          activePreviewProg = progBar;
          activePreviewTime = timeSpan;
          pBtn.innerHTML = PAUSE;
          item.classList.add('on');
        }).catch(err => {
          console.warn('HTMLAudioElement play failed, attempting WebAudio decode fallback...', err);
          decode(c.id).then(buf => {
            const ac = (stkLive && stkLive.c) || audioCtx();
            const src = ac.createBufferSource();
            src.buffer = buf;
            const g = ac.createGain();
            g.gain.setValueAtTime(0.85, ac.currentTime);
            src.connect(g);
            g.connect(ac.destination);
            src.start(0);
            activePreviewAudio = { pause: () => { try { src.stop(); } catch(e){} } };
            activePreviewBtn = pBtn;
            activePreviewItem = item;
            pBtn.innerHTML = PAUSE;
            item.classList.add('on');
            src.onended = stopActivePreview;
          }).catch(e => {
            timeSpan.textContent = 'Audio error';
            stopActivePreview();
          });
        });
      }

      pBtn.onclick = togglePlay;
      meta.querySelector('.name').onclick = togglePlay;

      prog.onclick = e => {
        if (!activePreviewAudio || activePreviewBtn !== pBtn) {
          togglePlay();
          return;
        }
        const rect = prog.getBoundingClientRect();
        const pct = Math.max(0, Math.min(1, (e.clientX - rect.left) / rect.width));
        const d = c.duration;
        if (activePreviewAudio.currentTime != null) {
          activePreviewAudio.currentTime = pct * (activePreviewAudio.duration || d);
        }
      };

      item.append(pBtn, meta, selBtn, track);
      list.appendChild(item);
    });

    if (matches.length > maxVisible) {
      const moreNote = el('div', '', '<p style="text-align:center; font-size:12px; color:var(--muted); padding:10px;">Showing top ' + maxVisible + ' of ' + matches.length + ' matching clips. Type in the search box to narrow down.</p>');
      list.appendChild(moreNote);
    }
  }

  qInput.oninput = renderPickerList;
  sortSel.onchange = e => { currentSort = e.target.value; renderPickerList(); };
  groupChk.onchange = e => { isGrouped = e.target.checked; renderPickerList(); };

  const closeModal = () => {
    stopActivePreview();
    if (modal.parentNode) document.body.removeChild(modal);
  };

  head.querySelector('button').onclick = closeModal;
  modal.onclick = e => { if (e.target === modal) closeModal(); };

  renderCategoryChips();
  renderPickerList();

  body.append(ctrlRow, chipsBar, statusRow, list);
  box.append(head, body);
  modal.appendChild(box);
  document.body.appendChild(modal);

  qInput.focus();
}

/* ---------- FLOATING MENU FOR LIBRARY & SAVED WORK CLIP ROWS ---------- */
function openSoundtrackAddMenu(c, targetBtn) {
  document.querySelectorAll('.stk-menu').forEach(m => m.remove());
  const menu = el('div', 'stk-menu');
  const rect = targetBtn.getBoundingClientRect();
  menu.style.top = (window.scrollY + rect.bottom + 4) + 'px';
  menu.style.left = Math.max(10, window.scrollX + rect.left - 40) + 'px';

  const meta = getClipOrCutMeta(c.id);
  const cut = meta ? (meta.cut || (meta.isCut ? meta : null)) : null;
  const cutFx = (cut && cut.fx) ? cut.fx : ((meta && meta.fx) ? meta.fx : {});

  const items = [
    ['+ Major Bed', () => {
      currentSoundtrack.bed.major.clip = c.id;
      currentSoundtrack.bed.major.name = c.title;
      if (cutFx.pitch != null) currentSoundtrack.bed.major.pitch = +cutFx.pitch;
      if (cutFx.speed != null) currentSoundtrack.bed.major.speed = +cutFx.speed;
      if (cut && cut.loopStart != null) currentSoundtrack.bed.major.loopStart = +cut.loopStart;
      if (cut && cut.loopEnd != null) currentSoundtrack.bed.major.loopEnd = +cut.loopEnd;
      stkFeedback('Set "' + c.title + '" as Major Bed.');
      renderSoundtrackEditor();
    }],
    ['+ Minor Bed', () => {
      currentSoundtrack.bed.minors.push({
        id: uid(),
        clip: c.id,
        name: c.title,
        vol: cutFx.vol != null ? +cutFx.vol : 0.65,
        pitch: cutFx.pitch != null ? +cutFx.pitch : 0,
        speed: cutFx.speed != null ? +cutFx.speed : 1.0,
        loopStart: (cut && cut.loopStart != null) ? +cut.loopStart : 0,
        loopEnd: (cut && cut.loopEnd != null) ? +cut.loopEnd : 0,
        fadeIn: 4,
        fadeOut: 3,
        lockedToMajor: true,
        chance: 80,
        every: 45
      });
      stkFeedback('Added "' + c.title + '" to Minor Beds.');
      renderSoundtrackEditor();
    }],
    ['+ Environmental Bed', () => {
      currentSoundtrack.env.tracks.push({
        id: uid(),
        clip: c.id,
        name: c.title,
        vol: cutFx.vol != null ? +cutFx.vol : 0.70,
        pitch: cutFx.pitch != null ? +cutFx.pitch : 0,
        speed: cutFx.speed != null ? +cutFx.speed : 1.0,
        fadeIn: 3.0,
        fadeOut: 3.0,
        continuous: true,
        stackable: true,
        every: 12,
        jitter: 4
      });
      stkFeedback('Added "' + c.title + '" to Environmental Ambience.');
      renderSoundtrackEditor();
    }],
    ['+ Episodic Sting (>5 min)', () => {
      currentSoundtrack.stings.push({
        id: uid(),
        clip: c.id,
        name: c.title,
        vol: cutFx.vol != null ? +cutFx.vol : 0.80,
        interval: 300,
        jitterPct: 40,
        chance: 85,
        pitch: cutFx.pitch != null ? +cutFx.pitch : 0,
        pitchVar: 0,
        pan: cutFx.pan != null ? +cutFx.pan : 0,
        panVar: 0,
        speed: cutFx.speed != null ? +cutFx.speed : 1.0,
        verb: cutFx.verb != null ? +cutFx.verb : 0.15,
        lowcut: cutFx.lowcut != null ? +cutFx.lowcut : 20,
        highcut: cutFx.highcut != null ? +cutFx.highcut : 20000,
        reverse: cutFx.reverse != null ? !!cutFx.reverse : false
      });
      stkFeedback('Added "' + c.title + '" as Sting.');
      renderSoundtrackEditor();
    }],
    ['+ Combat Danger Track', () => {
      ensureCombatTracks(currentSoundtrack.combat);
      currentSoundtrack.combat.dangerTracks.push({
        id: uid(),
        clip: c.id,
        name: c.title,
        vol: cutFx.vol != null ? +cutFx.vol : 0.85,
        pitch: cutFx.pitch != null ? +cutFx.pitch : 0,
        speed: cutFx.speed != null ? +cutFx.speed : 1.0,
        loopStart: (cut && cut.loopStart != null) ? +cut.loopStart : 0,
        loopEnd: (cut && cut.loopEnd != null) ? +cut.loopEnd : 0,
        fadeIn: 3,
        fadeOut: 3
      });
      stkFeedback('Added "' + c.title + '" to Danger Tracks.');
      renderSoundtrackEditor();
    }],
    ['+ Full Combat Track', () => {
      ensureCombatTracks(currentSoundtrack.combat);
      currentSoundtrack.combat.fullCombatTracks.push({
        id: uid(),
        clip: c.id,
        name: c.title,
        vol: cutFx.vol != null ? +cutFx.vol : 0.95,
        pitch: cutFx.pitch != null ? +cutFx.pitch : 0,
        speed: cutFx.speed != null ? +cutFx.speed : 1.0,
        loopStart: (cut && cut.loopStart != null) ? +cut.loopStart : 0,
        loopEnd: (cut && cut.loopEnd != null) ? +cut.loopEnd : 0,
        fadeIn: 2,
        fadeOut: 3
      });
      stkFeedback('Added "' + c.title + '" to Full Combat Tracks.');
      renderSoundtrackEditor();
    }]
  ];

  items.forEach(([label, fn]) => {
    const b = el('button', '', esc(label));
    b.onclick = () => { fn(); menu.remove(); };
    menu.appendChild(b);
  });

  const closeHandler = ev => { if (!menu.contains(ev.target) && ev.target !== targetBtn) { menu.remove(); window.removeEventListener('click', closeHandler); } };
  setTimeout(() => window.addEventListener('click', closeHandler), 10);
  document.body.appendChild(menu);
}

/* ---------- SOUNDTRACK EDITOR UI RENDERING ---------- */

function updatePacingDisplay() {
  const stk = currentSoundtrack;
  if (!stk || !stk.bed || !stk.bed.major) return;
  const mb = stk.bed.major;
  const cycle = Math.max(20, mb.cycle || 90);
  const duty = Math.max(10, Math.min(100, mb.duty != null ? mb.duty : 70));
  const purePct = Math.max(0, Math.min(100, mb.silencePurePct != null ? mb.silencePurePct : 0));

  const musicSec = Math.round(cycle * (duty / 100));
  const breakSec = cycle - musicSec;
  const pureSec = Math.round(breakSec * (purePct / 100));
  const ambSec = breakSec - pureSec;

  const musicPct = duty;
  const ambPct = Math.round((ambSec / cycle) * 100);
  const pureTotalPct = Math.max(0, 100 - musicPct - ambPct);

  if ($('stk-major-duty')) $('stk-major-duty').value = duty;
  if ($('stk-major-duty-val')) $('stk-major-duty-val').textContent = duty + '%';
  if ($('stk-major-cycle')) $('stk-major-cycle').value = cycle;
  if ($('stk-major-cycle-val')) $('stk-major-cycle-val').textContent = cycle + 's';

  if ($('stk-major-purepct')) $('stk-major-purepct').value = purePct;
  if ($('stk-major-purepct-val')) {
    if (purePct === 0) $('stk-major-purepct-val').textContent = '100% Amb';
    else if (purePct === 100) $('stk-major-purepct-val').textContent = '100% Silence';
    else $('stk-major-purepct-val').textContent = purePct + '% Pure';
  }

  // Update visual bar
  if ($('stk-bar-music')) $('stk-bar-music').style.width = musicPct + '%';
  if ($('stk-bar-amb')) $('stk-bar-amb').style.width = ambPct + '%';
  if ($('stk-bar-pure')) $('stk-bar-pure').style.width = pureTotalPct + '%';

  // Update labels
  if ($('stk-bar-music-lbl')) $('stk-bar-music-lbl').textContent = '🎵 Music: ' + musicSec + 's (' + musicPct + '%)';
  if ($('stk-bar-amb-lbl')) $('stk-bar-amb-lbl').textContent = '🍃 Ambience Breather: ' + ambSec + 's (' + ambPct + '%)';
  if ($('stk-bar-pure-lbl')) $('stk-bar-pure-lbl').textContent = '🤫 Total Silence: ' + pureSec + 's (' + pureTotalPct + '%)';

  // Highlight active break toggle button
  const btnAmb = $('stk-break-amb');
  const btnSplit = $('stk-break-split');
  const btnPure = $('stk-break-pure');
  if (btnAmb && btnSplit && btnPure) {
    btnAmb.classList.toggle('primary', purePct === 0);
    btnSplit.classList.toggle('primary', purePct > 0 && purePct < 100);
    btnPure.classList.toggle('primary', purePct === 100);
  }
}

function renderSoundtrackEditor() {
  if (typeof registerAllCutsToClips === 'function') registerAllCutsToClips();
  if (typeof currentSoundtrack === 'undefined' || !currentSoundtrack) return;
  const stk = currentSoundtrack;
  ensureCombatTracks(stk.combat);
  if (typeof persistActiveSoundtrack === 'function') persistActiveSoundtrack();

  // Master fields & Beat Quantization
  if ($('stk-master')) $('stk-master').value = stk.masterVol || 0.9;
  if ($('stk-master-val')) $('stk-master-val').textContent = Math.round((stk.masterVol || 0.9) * 100) + '%';

  ensureSoundtrackDefaults(stk);
  if ($('stk-master-bpm')) $('stk-master-bpm').value = stk.bpm || 120;
  if ($('stk-master-meter')) $('stk-master-meter').value = stk.meter || 4;
  if ($('stk-quantize-mode')) $('stk-quantize-mode').value = stk.quantize || 'bar';

  // Tier 5 Transitions Deck rendering
  const tr = stk.transitions || {};
  const rMeta = getClipOrCutMeta(tr.riserClip);
  const hMeta = getClipOrCutMeta(tr.hitClip);
  const tMeta = getClipOrCutMeta(tr.tailClip);

  if ($('stk-riser-name')) $('stk-riser-name').textContent = (rMeta && rMeta.title) ? rMeta.title : (tr.riserClip || 'None selected');
  if ($('stk-riser-sub')) $('stk-riser-sub').textContent = rMeta ? ((rMeta.category || 'sfx') + ' · ' + fmt(rMeta.duration)) : 'Select anticipation riser';
  if ($('stk-riser-lead')) $('stk-riser-lead').value = tr.riserLeadTime != null ? tr.riserLeadTime : 2.0;
  if ($('stk-riser-lead-val')) $('stk-riser-lead-val').textContent = (tr.riserLeadTime != null ? tr.riserLeadTime : 2.0).toFixed(2) + 's';

  if ($('stk-hit-name')) $('stk-hit-name').textContent = (hMeta && hMeta.title) ? hMeta.title : (tr.hitClip || 'None selected');
  if ($('stk-hit-sub')) $('stk-hit-sub').textContent = hMeta ? ((hMeta.category || 'sfx') + ' · ' + fmt(hMeta.duration)) : 'Select downbeat impact braam';

  if ($('stk-tail-name')) $('stk-tail-name').textContent = (tMeta && tMeta.title) ? tMeta.title : (tr.tailClip || 'None selected');
  if ($('stk-tail-sub')) $('stk-tail-sub').textContent = tMeta ? ((tMeta.category || 'sfx') + ' · ' + fmt(tMeta.duration)) : 'Select combat exit wind-down';

  if ($('stk-trans-vol')) $('stk-trans-vol').value = tr.vol != null ? tr.vol : 0.90;
  if ($('stk-trans-vol-val')) $('stk-trans-vol-val').textContent = Math.round((tr.vol != null ? tr.vol : 0.90) * 100) + '%';
  if ($('stk-trans-auto-combat')) $('stk-trans-auto-combat').checked = tr.autoOnCombat !== false;
  if ($('stk-trans-auto-xfade')) $('stk-trans-auto-xfade').checked = tr.autoOnXfade !== false;
  if ($('stk-trans-spectral-lpf')) $('stk-trans-spectral-lpf').checked = tr.filterSweep !== false;

  // Major Bed
  const mb = stk.bed.major || {};
  const mMeta = getClipOrCutMeta(mb.clip);
  const mTitle = (mMeta && mMeta.title) ? mMeta.title : (mb.name || mb.clip || 'None selected');
  const mDur = (mMeta && mMeta.duration) ? fmt(mMeta.duration) : '';
  if ($('stk-major-name')) $('stk-major-name').textContent = mTitle;
  if ($('stk-major-sub')) {
    const badge = getIntroLoopBadge(mb, mMeta ? mMeta.duration : 0);
    const baseInfo = mMeta ? ((mMeta.isCut ? 'Saved Cut' : mMeta.category) + (mDur ? ' · ' + mDur : '') + (mMeta.origFile ? ' · 📁 ' + mMeta.origFile : '')) : 'Select a musical bed clip';
    $('stk-major-sub').innerHTML = esc(baseInfo) + (badge ? (' ' + badge) : '');
  }
  if ($('stk-major-vol')) $('stk-major-vol').value = mb.vol || 0.85;
  if ($('stk-major-vol-val')) $('stk-major-vol-val').textContent = Math.round((mb.vol || 0.85) * 100) + '%';
  const mbSpd = mb.speed != null ? mb.speed : 1.0;
  const mbPitch = mb.pitch != null ? mb.pitch : 0.0;
  if ($('stk-major-spd')) $('stk-major-spd').value = mbSpd;
  if ($('stk-major-spd-val')) $('stk-major-spd-val').textContent = mbSpd.toFixed(4) + 'x';
  if ($('stk-major-pitch')) $('stk-major-pitch').value = mbPitch;
  if ($('stk-major-pitch-val')) $('stk-major-pitch-val').textContent = (mbPitch > 0 ? '+' : '') + mbPitch.toFixed(1) + ' st';
  if ($('stk-major-fin')) $('stk-major-fin').value = mb.fadeIn || 6.0;
  if ($('stk-major-fin-val')) $('stk-major-fin-val').textContent = (mb.fadeIn || 6.0).toFixed(1) + 's';
  if ($('stk-major-fout')) $('stk-major-fout').value = mb.fadeOut || 5.0;
  if ($('stk-major-fout-val')) $('stk-major-fout-val').textContent = (mb.fadeOut || 5.0).toFixed(1) + 's';
  updatePacingDisplay();

  // Minor Beds List
  const minorsList = $('stk-minors-list');
  if (minorsList) {
    minorsList.textContent = '';
    (stk.bed.minors || []).forEach((m, idx) => {
      const meta = getClipOrCutMeta(m.clip);
      const title = (meta && meta.title) ? meta.title : (m.name || m.clip);
      const durStr = (meta && meta.duration) ? fmt(meta.duration) : '';
      const card = el('div', 'stk-subitem');
      card.innerHTML = `
        <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:8px;">
          <div style="display:flex; align-items:center; gap:8px; flex-wrap:wrap;">
            <span class="stk-badge b-bed">Minor Bed #${idx+1}</span>
            <strong style="color:var(--fg);">${esc(title)}</strong>
            ${durStr ? `<span style="font-size:11px; color:var(--muted);">(${durStr})</span>` : ''}
            ${getIntroLoopBadge(m, meta ? meta.duration : 0)}
          </div>
          <div style="display:flex; align-items:center; gap:8px; flex-wrap:wrap;">
            <button type="button" class="btn mini stk-m-intro" title="Specify an intro section or separate intro clip before looping">🔁 Intro &amp; Loop</button>
            <button type="button" class="btn mini stk-m-align" title="Calculate exact mathematical ratio to align beat/tempo">⚡ Auto-Align Ratio</button>
            <label class="check" style="margin:0; font-size:12px;" title="When checked, fades in and out locked to the Major Bed active phase. When unchecked, plays independently.">
              <input type="checkbox" class="stk-m-lock" ${m.lockedToMajor ? 'checked' : ''}> Lock to Major Bed
            </label>
            <button type="button" class="btn mini stk-m-del">&times; Remove</button>
          </div>
        </div>
        <div class="stk-ctrl-grid" style="margin-top:4px;">
          <div class="sl">
            <div class="sl-top"><span>Track Volume</span><output>${Math.round((m.vol||0.65)*100)}%</output></div>
            <input type="range" class="stk-m-vol" min="0" max="1.5" step="0.05" value="${m.vol||0.65}">
          </div>
          <div class="sl">
            <div class="sl-top"><span>Speed Ratio</span><output>${(m.speed != null ? m.speed : 1.0).toFixed(4)}x</output></div>
            <input type="range" class="stk-m-spd" min="0.25" max="3.0" step="0.0001" value="${m.speed != null ? m.speed : 1.0}">
          </div>
          <div class="sl">
            <div class="sl-top"><span>Pitch Shift</span><output>${(m.pitch || 0) > 0 ? '+' : ''}${(m.pitch || 0).toFixed(1)} st</output></div>
            <input type="range" class="stk-m-pitch" min="-12" max="12" step="0.5" value="${m.pitch || 0}">
          </div>
          <div class="sl">
            <div class="sl-top"><span>Fade In</span><output>${(m.fadeIn||4).toFixed(1)}s</output></div>
            <input type="range" class="stk-m-fin" min="0.5" max="15" step="0.5" value="${m.fadeIn||4}">
          </div>
          <div class="sl">
            <div class="sl-top"><span>Fade Out</span><output>${(m.fadeOut||3).toFixed(1)}s</output></div>
            <input type="range" class="stk-m-fout" min="0.5" max="15" step="0.5" value="${m.fadeOut||3}">
          </div>
        </div>
      `;
      card.querySelector('.stk-m-intro').onclick = () => openIntroLoopModal(m, 'minorBed');
      card.querySelector('.stk-m-align').onclick = () => openAutoAlignModal(m, 'minorBed');
      card.querySelector('.stk-m-lock').onchange = e => { m.lockedToMajor = e.target.checked; renderSoundtrackEditor(); };
      card.querySelector('.stk-m-vol').oninput = e => {
        m.vol = +e.target.value;
        e.target.previousElementSibling.lastChild.textContent = Math.round(m.vol*100) + '%';
        if (m.__nodeGain) m.__nodeGain.gain.setValueAtTime(m.vol, (stkLive && stkLive.c) ? stkLive.c.currentTime : 0);
      };
      card.querySelector('.stk-m-spd').oninput = e => {
        m.speed = +e.target.value;
        m.__userSpeed = true;
        e.target.previousElementSibling.lastChild.textContent = m.speed.toFixed(4) + 'x';
        if (m.__nodeSrc) {
          if (m.__nodeShifter) {
            m.__nodeSrc.playbackRate.value = m.speed;
          } else {
            const p = m.pitch || 0;
            m.__nodeSrc.playbackRate.value = m.speed * Math.pow(2, p / 12);
          }
        }
      };
      card.querySelector('.stk-m-pitch').oninput = e => {
        m.pitch = +e.target.value;
        m.__userPitch = true;
        e.target.previousElementSibling.lastChild.textContent = (m.pitch > 0 ? '+' : '') + m.pitch.toFixed(1) + ' st';
        if (m.__nodeShifter && m.__nodeShifter.setPitch) {
          m.__nodeShifter.setPitch(m.pitch);
        } else if (m.__nodeSrc) {
          const s = m.speed || 1.0;
          m.__nodeSrc.playbackRate.value = s * Math.pow(2, m.pitch / 12);
        }
      };
      card.querySelector('.stk-m-fin').oninput = e => { m.fadeIn = +e.target.value; e.target.previousElementSibling.lastChild.textContent = m.fadeIn.toFixed(1) + 's'; };
      card.querySelector('.stk-m-fout').oninput = e => { m.fadeOut = +e.target.value; e.target.previousElementSibling.lastChild.textContent = m.fadeOut.toFixed(1) + 's'; };
      card.querySelector('.stk-m-del').onclick = () => { stk.bed.minors.splice(idx, 1); renderSoundtrackEditor(); if (stkLive) playSoundtrack(); };
      minorsList.appendChild(card);
    });
  }

  // Environmental Ambience
  if ($('stk-env-duckvol')) $('stk-env-duckvol').value = stk.env.duckVol != null ? stk.env.duckVol : 0.40;
  if ($('stk-env-duckvol-val')) $('stk-env-duckvol-val').textContent = Math.round((stk.env.duckVol != null ? stk.env.duckVol : 0.40) * 100) + '%';

  const envsList = $('stk-envs-list');
  if (envsList) {
    envsList.textContent = '';
    (stk.env.tracks || []).forEach((ev, idx) => {
      const meta = getClipOrCutMeta(ev.clip);
      const title = (meta && meta.title) ? meta.title : (ev.name || ev.clip);
      const durStr = (meta && meta.duration) ? fmt(meta.duration) : '';
      const card = el('div', 'stk-subitem');
      card.innerHTML = `
        <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:8px;">
          <div style="display:flex; align-items:center; gap:8px;">
            <span class="stk-badge b-env">Env Bed #${idx+1}</span>
            <strong style="color:var(--fg);">${esc(title)}</strong>
            ${durStr ? `<span style="font-size:11px; color:var(--muted);">(${durStr})</span>` : ''}
            ${ev.stackable === false ? '<span class="stk-badge" style="background:#3b2d18; color:#f0ad4e; border:1px solid #735123;">Non-Stackable (Exclusive)</span>' : '<span class="stk-badge" style="background:#182b22; color:#52c77d; border:1px solid #2a523b;">Stackable</span>'}
          </div>
          <div style="display:flex; align-items:center; gap:12px; flex-wrap:wrap;">
            <label class="check" style="margin:0; font-size:12px;" title="When checked, loops continuously. When unchecked, plays intermittently.">
              <input type="checkbox" class="stk-e-loop" ${ev.continuous ? 'checked' : ''}> Continuous Loop
            </label>
            <label class="check" style="margin:0; font-size:12px;" title="When unchecked (Non-stackable), no other environmental clip can start or play while this is playing.">
              <input type="checkbox" class="stk-e-stack" ${ev.stackable !== false ? 'checked' : ''}> Stackable
            </label>
            <button type="button" class="btn mini stk-e-del">&times; Remove</button>
          </div>
        </div>
        <div class="stk-ctrl-grid" style="margin-top:4px;">
          <div class="sl">
            <div class="sl-top"><span>Track Volume</span><output>${Math.round((ev.vol||0.7)*100)}%</output></div>
            <input type="range" class="stk-e-vol" min="0" max="1.5" step="0.05" value="${ev.vol||0.7}">
          </div>
          <div class="sl">
            <div class="sl-top"><span>Fade In</span><output>${(ev.fadeIn != null ? ev.fadeIn : 3.0).toFixed(1)}s</output></div>
            <input type="range" class="stk-e-fin" min="0.1" max="15" step="0.5" value="${ev.fadeIn != null ? ev.fadeIn : 3.0}">
          </div>
          <div class="sl">
            <div class="sl-top"><span>Fade Out</span><output>${(ev.fadeOut != null ? ev.fadeOut : 3.0).toFixed(1)}s</output></div>
            <input type="range" class="stk-e-fout" min="0.1" max="15" step="0.5" value="${ev.fadeOut != null ? ev.fadeOut : 3.0}">
          </div>
          ${!ev.continuous ? `
          <div class="sl">
            <div class="sl-top"><span>Active Duration</span><output>${ev.dur||15}s</output></div>
            <input type="range" class="stk-e-dur" min="3" max="60" step="1" value="${ev.dur||15}">
          </div>
          <div class="sl">
            <div class="sl-top"><span>Interval</span><output>${ev.every||45}s</output></div>
            <input type="range" class="stk-e-every" min="10" max="180" step="5" value="${ev.every||45}">
          </div>
          ` : ''}
        </div>
      `;
      card.querySelector('.stk-e-loop').onchange = e => { ev.continuous = e.target.checked; renderSoundtrackEditor(); };
      card.querySelector('.stk-e-stack').onchange = e => {
        ev.stackable = e.target.checked;
        renderSoundtrackEditor();
        stkFeedback(ev.stackable ? 'Track set to Stackable (overlapping allowed)' : 'Track set to Non-Stackable (Exclusive: blocks other environment clips)');
      };
      card.querySelector('.stk-e-vol').oninput = e => { ev.vol = +e.target.value; e.target.previousElementSibling.lastChild.textContent = Math.round(ev.vol*100) + '%'; };
      if (card.querySelector('.stk-e-fin')) {
        card.querySelector('.stk-e-fin').oninput = e => {
          ev.fadeIn = +e.target.value;
          e.target.previousElementSibling.lastChild.textContent = ev.fadeIn.toFixed(1) + 's';
        };
      }
      if (card.querySelector('.stk-e-fout')) {
        card.querySelector('.stk-e-fout').oninput = e => {
          ev.fadeOut = +e.target.value;
          e.target.previousElementSibling.lastChild.textContent = ev.fadeOut.toFixed(1) + 's';
        };
      }
      if (card.querySelector('.stk-e-dur')) {
        card.querySelector('.stk-e-dur').oninput = e => { ev.dur = +e.target.value; e.target.previousElementSibling.lastChild.textContent = ev.dur + 's'; };
      }
      if (card.querySelector('.stk-e-every')) {
        card.querySelector('.stk-e-every').oninput = e => { ev.every = +e.target.value; e.target.previousElementSibling.lastChild.textContent = ev.every + 's'; };
      }
      card.querySelector('.stk-e-del').onclick = () => { stk.env.tracks.splice(idx, 1); renderSoundtrackEditor(); };
      envsList.appendChild(card);
    });
  }

  // Episodic Stings List
  const stingsList = $('stk-stings-list');
  if (stingsList) {
    stingsList.textContent = '';
    (stk.stings || []).forEach((stg, idx) => {
      const meta = getClipOrCutMeta(stg.clip);
      const title = (meta && meta.title) ? meta.title : (stg.name || stg.clip);
      const sFx = getTrackEffectiveFx(stg);
      if (stg.pitch == null) stg.pitch = sFx.pitch;
      if (stg.speed == null) stg.speed = sFx.speed;
      const durStr = (meta && meta.duration) ? fmt(meta.duration / (sFx.speed || 1)) : '';
      const card = el('div', 'stk-subitem');
      card.innerHTML = `
        <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:8px;">
          <div style="display:flex; align-items:center; gap:8px;">
            <span class="stk-badge b-sting">Sting #${idx+1}</span>
            <strong style="color:var(--fg);">${esc(title)}</strong>
            ${durStr ? `<span style="font-size:11px; color:var(--muted);">(${durStr})</span>` : ''}
          </div>
          <div style="display:flex; align-items:center; gap:8px;">
            <button type="button" class="btn mini stk-s-test">▶ Test Trigger</button>
            <button type="button" class="btn mini stk-s-del">&times; Remove</button>
          </div>
        </div>
        <div class="stk-ctrl-grid" style="margin-top:4px;">
          <div class="sl">
            <div class="sl-top"><span>Volume</span><output>${Math.round((stg.vol||0.8)*100)}%</output></div>
            <input type="range" class="stk-s-vol" min="0" max="1.5" step="0.05" value="${stg.vol||0.8}">
          </div>
          <div class="sl">
            <div class="sl-top"><span>Interval (~min)</span><output>${Math.round((stg.interval||300)/60)}m (${stg.interval||300}s)</output></div>
            <input type="range" class="stk-s-int" min="30" max="900" step="15" value="${stg.interval||300}">
          </div>
          <div class="sl">
            <div class="sl-top"><span>Timing Jitter (&plusmn;%)</span><output>${stg.jitterPct||40}%</output></div>
            <input type="range" class="stk-s-jit" min="0" max="80" step="5" value="${stg.jitterPct||40}">
          </div>
          <div class="sl">
            <div class="sl-top"><span>Trigger Chance</span><output>${stg.chance||85}%</output></div>
            <input type="range" class="stk-s-chn" min="10" max="100" step="5" value="${stg.chance||85}">
          </div>
        </div>
        <div class="stk-ctrl-grid" style="margin-top:8px; padding-top:8px; border-top:1px dashed var(--line);">
          <div class="sl">
            <div class="sl-top"><span style="color:var(--accent); font-weight:600;">Speed / Slowing</span><output>${(+sFx.speed).toFixed(2)}x</output></div>
            <input type="range" class="stk-s-speed" min="0.25" max="2.0" step="0.05" value="${+sFx.speed}">
          </div>
          <div class="sl">
            <div class="sl-top"><span>Pitch Shift</span><output>${+sFx.pitch >= 0 ? '+' : ''}${+sFx.pitch} st</output></div>
            <input type="range" class="stk-s-pitch" min="-24" max="24" step="1" value="${+sFx.pitch}">
          </div>
          <div class="sl">
            <div class="sl-top"><span style="color:var(--accent); font-weight:600;">Pitch Var (&plusmn;st)</span><output>${fmtPitchVar(+sFx.pitchVar)}</output></div>
            <input type="range" class="stk-s-pitchvar" min="0" max="12" step="0.5" value="${+sFx.pitchVar}">
          </div>
          <div class="sl">
            <div class="sl-top"><span>Stereo Pan</span><output>${fmtPan(+sFx.pan)}</output></div>
            <input type="range" class="stk-s-pan" min="-1" max="1" step="0.05" value="${+sFx.pan}">
          </div>
          <div class="sl">
            <div class="sl-top"><span style="color:var(--accent); font-weight:600;">Pan Var (&plusmn;)</span><output>${fmtPanVar(+sFx.panVar)}</output></div>
            <input type="range" class="stk-s-panvar" min="0" max="1" step="0.05" value="${+sFx.panVar}">
          </div>
          <div class="sl">
            <div class="sl-top"><span>Reverb</span><output>${Math.round((+sFx.verb)*100)}%</output></div>
            <input type="range" class="stk-s-verb" min="0" max="1.0" step="0.05" value="${+sFx.verb}">
          </div>
          <div class="sl">
            <div class="sl-top"><span>Lowcut</span><output>${Math.round(+sFx.lowcut)} Hz</output></div>
            <input type="range" class="stk-s-lowcut" min="20" max="1000" step="10" value="${+sFx.lowcut}">
          </div>
          <div class="sl">
            <div class="sl-top"><span>Highcut</span><output>${Math.round(+sFx.highcut)} Hz</output></div>
            <input type="range" class="stk-s-highcut" min="1000" max="20000" step="200" value="${+sFx.highcut}">
          </div>
          <div style="display:flex; align-items:flex-end; padding-bottom:4px;">
            <button type="button" class="btn mini stk-s-rev" aria-pressed="${!!sFx.isRev}" style="font-weight:600; width:100%;">
              ${sFx.isRev ? '⏪ Reversed' : '▶ Forward'}
            </button>
          </div>
        </div>
      `;
      card.querySelector('.stk-s-test').onclick = () => triggerStingOneShot(stg);
      card.querySelector('.stk-s-vol').oninput = e => { stg.vol = +e.target.value; e.target.previousElementSibling.lastChild.textContent = Math.round(stg.vol*100) + '%'; persistActiveSoundtrack(); };
      card.querySelector('.stk-s-int').oninput = e => { stg.interval = +e.target.value; e.target.previousElementSibling.lastChild.textContent = Math.round(stg.interval/60) + 'm (' + stg.interval + 's)'; persistActiveSoundtrack(); };
      card.querySelector('.stk-s-jit').oninput = e => { stg.jitterPct = +e.target.value; e.target.previousElementSibling.lastChild.textContent = stg.jitterPct + '%'; persistActiveSoundtrack(); };
      card.querySelector('.stk-s-chn').oninput = e => { stg.chance = +e.target.value; e.target.previousElementSibling.lastChild.textContent = stg.chance + '%'; persistActiveSoundtrack(); };
      card.querySelector('.stk-s-speed').oninput = e => { stg.speed = +e.target.value; stg.__userSpeed = true; e.target.previousElementSibling.lastChild.textContent = (+e.target.value).toFixed(2) + 'x'; persistActiveSoundtrack(); };
      card.querySelector('.stk-s-pitch').oninput = e => { stg.pitch = +e.target.value; stg.__userPitch = true; e.target.previousElementSibling.lastChild.textContent = (+e.target.value >= 0 ? '+' : '') + e.target.value + ' st'; persistActiveSoundtrack(); };
      card.querySelector('.stk-s-pitchvar').oninput = e => { stg.pitchVar = +e.target.value; e.target.previousElementSibling.lastChild.textContent = fmtPitchVar(stg.pitchVar); persistActiveSoundtrack(); };
      card.querySelector('.stk-s-pan').oninput = e => { stg.pan = +e.target.value; e.target.previousElementSibling.lastChild.textContent = fmtPan(stg.pan); persistActiveSoundtrack(); };
      card.querySelector('.stk-s-panvar').oninput = e => { stg.panVar = +e.target.value; e.target.previousElementSibling.lastChild.textContent = fmtPanVar(stg.panVar); persistActiveSoundtrack(); };
      card.querySelector('.stk-s-verb').oninput = e => { stg.verb = +e.target.value; e.target.previousElementSibling.lastChild.textContent = Math.round(+e.target.value * 100) + '%'; persistActiveSoundtrack(); };
      card.querySelector('.stk-s-lowcut').oninput = e => { stg.lowcut = +e.target.value; e.target.previousElementSibling.lastChild.textContent = Math.round(+e.target.value) + ' Hz'; persistActiveSoundtrack(); };
      card.querySelector('.stk-s-highcut').oninput = e => { stg.highcut = +e.target.value; e.target.previousElementSibling.lastChild.textContent = Math.round(+e.target.value) + ' Hz'; persistActiveSoundtrack(); };
      card.querySelector('.stk-s-rev').onclick = e => {
        stg.reverse = !stg.reverse;
        e.target.setAttribute('aria-pressed', stg.reverse);
        e.target.textContent = stg.reverse ? '⏪ Reversed' : '▶ Forward';
        persistActiveSoundtrack();
      };
      card.querySelector('.stk-s-del').onclick = () => { stk.stings.splice(idx, 1); renderSoundtrackEditor(); };
      stingsList.appendChild(card);
    });
  }

  // Combat Section Rendering
  if ($('stk-combat-additive')) {
    $('stk-combat-additive').checked = stk.combat.layerProgression !== false;
    $('stk-combat-additive').onchange = e => {
      stk.combat.layerProgression = e.target.checked;
      stkFeedback(e.target.checked ? 'Additive progression: Full Combat layers over Danger.' : 'Exclusive: Full Combat plays alone.');
    };
  }

  if ($('stk-combat-bedvol')) {
    $('stk-combat-bedvol').value = stk.combat.bedVol != null ? stk.combat.bedVol : 0.25;
    if ($('stk-combat-bedvol-val')) $('stk-combat-bedvol-val').textContent = Math.round((stk.combat.bedVol != null ? stk.combat.bedVol : 0.25) * 100) + '%';
    $('stk-combat-bedvol').oninput = e => {
      stk.combat.bedVol = +e.target.value;
      if ($('stk-combat-bedvol-val')) $('stk-combat-bedvol-val').textContent = Math.round(stk.combat.bedVol * 100) + '%';
    };
  }

  if ($('stk-combat-envvol')) {
    $('stk-combat-envvol').value = stk.combat.envVol != null ? stk.combat.envVol : 0.35;
    if ($('stk-combat-envvol-val')) $('stk-combat-envvol-val').textContent = Math.round((stk.combat.envVol != null ? stk.combat.envVol : 0.35) * 100) + '%';
    $('stk-combat-envvol').oninput = e => {
      stk.combat.envVol = +e.target.value;
      if ($('stk-combat-envvol-val')) $('stk-combat-envvol-val').textContent = Math.round(stk.combat.envVol * 100) + '%';
    };
  }

  if ($('stk-combat-hold')) {
    $('stk-combat-hold').value = stk.combat.holdTail || 5.0;
    if ($('stk-combat-hold-val')) $('stk-combat-hold-val').textContent = (stk.combat.holdTail || 5.0).toFixed(1) + 's';
    $('stk-combat-hold').oninput = e => {
      stk.combat.holdTail = +e.target.value;
      if ($('stk-combat-hold-val')) $('stk-combat-hold-val').textContent = stk.combat.holdTail.toFixed(1) + 's';
    };
  }

  const curC = stk.combat.intensity || 0;
  ['stk-combat-off', 'stk-combat-danger', 'stk-combat-full'].forEach((id, i) => {
    if ($(id)) $(id).setAttribute('aria-pressed', i === curC ? 'true' : 'false');
  });

  // Render Danger Tracks
  const dList = $('stk-danger-tracks-list');
  if (dList) {
    dList.textContent = '';
    if (!stk.combat.dangerTracks.length) {
      dList.innerHTML = '<div style="font-size:12px; color:var(--muted); font-style:italic; padding:8px 4px;">No danger tracks. Click "+ Add Danger Clip".</div>';
    } else {
      stk.combat.dangerTracks.forEach((tr, idx) => {
        const meta = getClipOrCutMeta(tr.clip);
        const title = (meta && meta.title) ? meta.title : (tr.name || tr.clip);
        const durStr = (meta && meta.duration) ? fmt(meta.duration) : '';
        const trFx = getTrackEffectiveFx(tr);
        const card = el('div', 'stk-subitem');
        card.style.borderLeft = '3px solid #f0ad4e';
        card.innerHTML = `
          <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:6px;">
            <div style="display:flex; align-items:center; gap:6px;">
              <span class="stk-badge" style="background:#3b2d18; color:#f0ad4e; border:1px solid #735123;">Danger #${idx+1}</span>
              <strong style="color:var(--fg); font-size:13px;">${esc(title)}</strong>
              ${durStr ? `<span style="font-size:11px; color:var(--muted);">(${durStr})</span>` : ''}
              ${getIntroLoopBadge(tr, meta ? meta.duration : 0)}
            </div>
            <div style="display:flex; align-items:center; gap:6px; flex-wrap:wrap;">
              <button type="button" class="btn mini stk-c-intro" title="Specify an intro section or separate intro clip before looping">🔁 Intro &amp; Loop</button>
              <button type="button" class="btn mini primary stk-c-align" title="Auto-align time ratio to another track (e.g. ancient signal) or snap to Master BPM">⚡ Auto-Align Ratio</button>
              <button type="button" class="btn mini stk-c-del">&times; Remove</button>
            </div>
          </div>
          <div class="stk-ctrl-grid" style="margin-top:6px;">
            <div class="sl">
              <div class="sl-top"><span>Volume</span><output>${Math.round((tr.vol||0.85)*100)}%</output></div>
              <input type="range" class="stk-c-vol" min="0" max="1.5" step="0.05" value="${tr.vol||0.85}">
            </div>
            <div class="sl">
              <div class="sl-top"><span>Speed Ratio</span><output>${(trFx.speed||1.0).toFixed(4)}x</output></div>
              <input type="range" class="stk-c-spd" min="0.25" max="3.0" step="0.005" value="${trFx.speed||1.0}">
            </div>
            <div class="sl">
              <div class="sl-top"><span>Pitch Shift</span><output>${(trFx.pitch||0) > 0 ? '+' : ''}${(trFx.pitch||0).toFixed(1)} st</output></div>
              <input type="range" class="stk-c-pitch" min="-12" max="12" step="0.5" value="${trFx.pitch||0}">
            </div>
            <div class="sl">
              <div class="sl-top"><span>Fade In</span><output>${(tr.fadeIn!=null?tr.fadeIn:3).toFixed(1)}s</output></div>
              <input type="range" class="stk-c-fin" min="0.1" max="10" step="0.5" value="${tr.fadeIn!=null?tr.fadeIn:3}">
            </div>
            <div class="sl">
              <div class="sl-top"><span>Fade Out</span><output>${(tr.fadeOut!=null?tr.fadeOut:3).toFixed(1)}s</output></div>
              <input type="range" class="stk-c-fout" min="0.1" max="10" step="0.5" value="${tr.fadeOut!=null?tr.fadeOut:3}">
            </div>
          </div>
        `;
        card.querySelector('.stk-c-vol').oninput = e => {
          tr.vol = +e.target.value;
          e.target.previousElementSibling.lastChild.textContent = Math.round(tr.vol * 100) + '%';
          if (tr.__nodeGain) tr.__nodeGain.gain.setValueAtTime(tr.vol, (stkLive && stkLive.c) ? stkLive.c.currentTime : 0);
        };
        card.querySelector('.stk-c-spd').oninput = e => {
          tr.speed = +e.target.value;
          tr.__userSpeed = true;
          e.target.previousElementSibling.lastChild.textContent = tr.speed.toFixed(4) + 'x';
          if (tr.__nodeSrc) {
            if (tr.__nodeShifter) {
              tr.__nodeSrc.playbackRate.value = tr.speed;
            } else {
              const p = tr.pitch || 0;
              tr.__nodeSrc.playbackRate.value = tr.speed * Math.pow(2, p / 12);
            }
          }
        };
        card.querySelector('.stk-c-pitch').oninput = e => {
          tr.pitch = +e.target.value;
          tr.__userPitch = true;
          e.target.previousElementSibling.lastChild.textContent = (tr.pitch > 0 ? '+' : '') + tr.pitch.toFixed(1) + ' st';
          if (tr.__nodeShifter && tr.__nodeShifter.setPitch) {
            tr.__nodeShifter.setPitch(tr.pitch);
          } else if (tr.__nodeSrc) {
            const s = tr.speed || 1.0;
            tr.__nodeSrc.playbackRate.value = s * Math.pow(2, tr.pitch / 12);
          }
        };
        card.querySelector('.stk-c-intro').onclick = () => openIntroLoopModal(tr, 'danger');
        card.querySelector('.stk-c-align').onclick = () => openAutoAlignModal(tr, 'danger');
        card.querySelector('.stk-c-fin').oninput = e => {
          tr.fadeIn = +e.target.value;
          e.target.previousElementSibling.lastChild.textContent = tr.fadeIn.toFixed(1) + 's';
        };
        card.querySelector('.stk-c-fout').oninput = e => {
          tr.fadeOut = +e.target.value;
          e.target.previousElementSibling.lastChild.textContent = tr.fadeOut.toFixed(1) + 's';
        };
        card.querySelector('.stk-c-del').onclick = () => {
          stk.combat.dangerTracks.splice(idx, 1);
          renderSoundtrackEditor();
          if (stkLive) playSoundtrack();
        };
        dList.appendChild(card);
      });
    }
  }

  // Render Full Combat Tracks
  const fList = $('stk-full-tracks-list');
  if (fList) {
    fList.textContent = '';
    if (!stk.combat.fullCombatTracks.length) {
      fList.innerHTML = '<div style="font-size:12px; color:var(--muted); font-style:italic; padding:8px 4px;">No combat tracks. Click "+ Add Combat Clip".</div>';
    } else {
      stk.combat.fullCombatTracks.forEach((tr, idx) => {
        const meta = getClipOrCutMeta(tr.clip);
        const title = (meta && meta.title) ? meta.title : (tr.name || tr.clip);
        const durStr = (meta && meta.duration) ? fmt(meta.duration) : '';
        const trFx = getTrackEffectiveFx(tr);
        const card = el('div', 'stk-subitem');
        card.style.borderLeft = '3px solid #ef6464';
        card.innerHTML = `
          <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:6px;">
            <div style="display:flex; align-items:center; gap:6px;">
              <span class="stk-badge" style="background:#3a1818; color:#ef6464; border:1px solid #6b2828;">Combat #${idx+1}</span>
              <strong style="color:var(--fg); font-size:13px;">${esc(title)}</strong>
              ${durStr ? `<span style="font-size:11px; color:var(--muted);">(${durStr})</span>` : ''}
              ${getIntroLoopBadge(tr, meta ? meta.duration : 0)}
            </div>
            <div style="display:flex; align-items:center; gap:6px; flex-wrap:wrap;">
              <button type="button" class="btn mini stk-c-intro" title="Specify an intro section or separate intro clip before looping">🔁 Intro &amp; Loop</button>
              <button type="button" class="btn mini primary stk-c-align" title="Auto-align time ratio to another track (e.g. ancient signal) or snap to Master BPM">⚡ Auto-Align Ratio</button>
              <button type="button" class="btn mini stk-c-del">&times; Remove</button>
            </div>
          </div>
          <div class="stk-ctrl-grid" style="margin-top:6px;">
            <div class="sl">
              <div class="sl-top"><span>Volume</span><output>${Math.round((tr.vol||0.95)*100)}%</output></div>
              <input type="range" class="stk-c-vol" min="0" max="1.5" step="0.05" value="${tr.vol||0.95}">
            </div>
            <div class="sl">
              <div class="sl-top"><span>Speed Ratio</span><output>${(trFx.speed||1.0).toFixed(4)}x</output></div>
              <input type="range" class="stk-c-spd" min="0.25" max="3.0" step="0.005" value="${trFx.speed||1.0}">
            </div>
            <div class="sl">
              <div class="sl-top"><span>Pitch Shift</span><output>${(trFx.pitch||0) > 0 ? '+' : ''}${(trFx.pitch||0).toFixed(1)} st</output></div>
              <input type="range" class="stk-c-pitch" min="-12" max="12" step="0.5" value="${trFx.pitch||0}">
            </div>
            <div class="sl">
              <div class="sl-top"><span>Fade In</span><output>${(tr.fadeIn!=null?tr.fadeIn:2).toFixed(1)}s</output></div>
              <input type="range" class="stk-c-fin" min="0.1" max="10" step="0.5" value="${tr.fadeIn!=null?tr.fadeIn:2}">
            </div>
            <div class="sl">
              <div class="sl-top"><span>Fade Out</span><output>${(tr.fadeOut!=null?tr.fadeOut:3).toFixed(1)}s</output></div>
              <input type="range" class="stk-c-fout" min="0.1" max="10" step="0.5" value="${tr.fadeOut!=null?tr.fadeOut:3}">
            </div>
          </div>
        `;
        card.querySelector('.stk-c-vol').oninput = e => {
          tr.vol = +e.target.value;
          e.target.previousElementSibling.lastChild.textContent = Math.round(tr.vol * 100) + '%';
          if (tr.__nodeGain) tr.__nodeGain.gain.setValueAtTime(tr.vol, (stkLive && stkLive.c) ? stkLive.c.currentTime : 0);
        };
        card.querySelector('.stk-c-spd').oninput = e => {
          tr.speed = +e.target.value;
          tr.__userSpeed = true;
          e.target.previousElementSibling.lastChild.textContent = tr.speed.toFixed(4) + 'x';
          if (tr.__nodeSrc) {
            if (tr.__nodeShifter) {
              tr.__nodeSrc.playbackRate.value = tr.speed;
            } else {
              const p = tr.pitch || 0;
              tr.__nodeSrc.playbackRate.value = tr.speed * Math.pow(2, p / 12);
            }
          }
        };
        card.querySelector('.stk-c-pitch').oninput = e => {
          tr.pitch = +e.target.value;
          tr.__userPitch = true;
          e.target.previousElementSibling.lastChild.textContent = (tr.pitch > 0 ? '+' : '') + tr.pitch.toFixed(1) + ' st';
          if (tr.__nodeShifter && tr.__nodeShifter.setPitch) {
            tr.__nodeShifter.setPitch(tr.pitch);
          } else if (tr.__nodeSrc) {
            const s = tr.speed || 1.0;
            tr.__nodeSrc.playbackRate.value = s * Math.pow(2, tr.pitch / 12);
          }
        };
        card.querySelector('.stk-c-intro').onclick = () => openIntroLoopModal(tr, 'fullCombat');
        card.querySelector('.stk-c-align').onclick = () => openAutoAlignModal(tr, 'fullCombat');
        card.querySelector('.stk-c-fin').oninput = e => {
          tr.fadeIn = +e.target.value;
          e.target.previousElementSibling.lastChild.textContent = tr.fadeIn.toFixed(1) + 's';
        };
        card.querySelector('.stk-c-fout').oninput = e => {
          tr.fadeOut = +e.target.value;
          e.target.previousElementSibling.lastChild.textContent = tr.fadeOut.toFixed(1) + 's';
        };
        card.querySelector('.stk-c-del').onclick = () => {
          stk.combat.fullCombatTracks.splice(idx, 1);
          renderSoundtrackEditor();
          if (stkLive) playSoundtrack();
        };
        fList.appendChild(card);
      });
    }
  }
}

/* Wire Soundtrack Editor Listeners */
if ($('stk-play-btn')) $('stk-play-btn').onclick = () => { if (stkLive) stopSoundtrack(); else playSoundtrack(); };

if ($('stk-load-preset-btn')) $('stk-load-preset-btn').onclick = () => {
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
});

if ($('stk-save-preset-btn')) $('stk-save-preset-btn').onclick = () => {
  const name = prompt('Name this regional soundtrack:', currentSoundtrack.name || 'Custom Region Soundtrack');
  if (!name) return;
  currentSoundtrack.name = name;
  const id = 'custom-' + slug(name);
  currentSoundtrack.id = id;
  savedSoundtracks[id] = JSON.parse(JSON.stringify(currentSoundtrack));
  try { localStorage.setItem(LS_SOUNDTRACKS, JSON.stringify(savedSoundtracks)); } catch(e){}
  syncSoundtrackPresetOptions();
  $('stk-preset-sel').value = id;
  stkFeedback('Saved "' + name + '" to browser soundtracks.');
};

if ($('stk-export-json-btn')) $('stk-export-json-btn').onclick = () => {
  const blob = new Blob([JSON.stringify(currentSoundtrack, null, 2)], { type: 'application/json' });
  const a = document.createElement('a');
  a.href = URL.createObjectURL(blob);
  a.download = (slug(currentSoundtrack.name) || 'soundtrack') + '.json';
  a.click();
  stkFeedback('Exported soundtrack definition JSON.');
};

if ($('stk-master')) $('stk-master').oninput = e => {
  currentSoundtrack.masterVol = +e.target.value;
  $('stk-master-val').textContent = Math.round(+e.target.value * 100) + '%';
  if (stkLive && stkLive.masterGain) stkLive.masterGain.gain.setValueAtTime(+e.target.value, stkLive.c.currentTime);
  persistActiveSoundtrack();
};

if ($('stk-major-vol')) $('stk-major-vol').oninput = e => {
  currentSoundtrack.bed.major.vol = +e.target.value;
  $('stk-major-vol-val').textContent = Math.round(+e.target.value * 100) + '%';
  if (currentSoundtrack.bed.major.__nodeGain) currentSoundtrack.bed.major.__nodeGain.gain.setValueAtTime(currentSoundtrack.bed.major.vol, (stkLive && stkLive.c) ? stkLive.c.currentTime : 0);
  persistActiveSoundtrack();
};
if ($('stk-major-spd')) $('stk-major-spd').oninput = e => {
  currentSoundtrack.bed.major.speed = +e.target.value;
  currentSoundtrack.bed.major.__userSpeed = true;
  if ($('stk-major-spd-val')) $('stk-major-spd-val').textContent = currentSoundtrack.bed.major.speed.toFixed(4) + 'x';
  if (currentSoundtrack.bed.major.__nodeSrc) {
    if (currentSoundtrack.bed.major.__nodeShifter) {
      currentSoundtrack.bed.major.__nodeSrc.playbackRate.value = currentSoundtrack.bed.major.speed;
    } else {
      const p = currentSoundtrack.bed.major.pitch || 0;
      currentSoundtrack.bed.major.__nodeSrc.playbackRate.value = currentSoundtrack.bed.major.speed * Math.pow(2, p / 12);
    }
  }
  persistActiveSoundtrack();
};
if ($('stk-major-pitch')) $('stk-major-pitch').oninput = e => {
  currentSoundtrack.bed.major.pitch = +e.target.value;
  currentSoundtrack.bed.major.__userPitch = true;
  if ($('stk-major-pitch-val')) $('stk-major-pitch-val').textContent = (currentSoundtrack.bed.major.pitch > 0 ? '+' : '') + currentSoundtrack.bed.major.pitch.toFixed(1) + ' st';
  if (currentSoundtrack.bed.major.__nodeShifter && currentSoundtrack.bed.major.__nodeShifter.setPitch) {
    currentSoundtrack.bed.major.__nodeShifter.setPitch(currentSoundtrack.bed.major.pitch);
  } else if (currentSoundtrack.bed.major.__nodeSrc) {
    const s = currentSoundtrack.bed.major.speed || 1.0;
    currentSoundtrack.bed.major.__nodeSrc.playbackRate.value = s * Math.pow(2, currentSoundtrack.bed.major.pitch / 12);
  }
  persistActiveSoundtrack();
};
if ($('stk-major-intro-btn')) $('stk-major-intro-btn').onclick = () => {
  if (currentSoundtrack && currentSoundtrack.bed && currentSoundtrack.bed.major && currentSoundtrack.bed.major.clip) {
    openIntroLoopModal(currentSoundtrack.bed.major, 'majorBed');
  } else {
    stkFeedback('Please select a Major Bed clip first.');
  }
};
if ($('stk-major-align-btn')) $('stk-major-align-btn').onclick = () => {
  if (currentSoundtrack && currentSoundtrack.bed && currentSoundtrack.bed.major && currentSoundtrack.bed.major.clip) {
    openAutoAlignModal(currentSoundtrack.bed.major, 'majorBed');
  } else {
    stkFeedback('Please select a Major Bed clip first.');
  }
};
if ($('stk-major-fin')) $('stk-major-fin').oninput = e => { currentSoundtrack.bed.major.fadeIn = +e.target.value; $('stk-major-fin-val').textContent = (+e.target.value).toFixed(1) + 's'; persistActiveSoundtrack(); };
if ($('stk-major-fout')) $('stk-major-fout').oninput = e => { currentSoundtrack.bed.major.fadeOut = +e.target.value; $('stk-major-fout-val').textContent = (+e.target.value).toFixed(1) + 's'; persistActiveSoundtrack(); };
if ($('stk-major-duty')) $('stk-major-duty').oninput = e => { currentSoundtrack.bed.major.duty = +e.target.value; updatePacingDisplay(); persistActiveSoundtrack(); };
if ($('stk-major-cycle')) $('stk-major-cycle').oninput = e => { currentSoundtrack.bed.major.cycle = +e.target.value; updatePacingDisplay(); persistActiveSoundtrack(); };
if ($('stk-major-purepct')) $('stk-major-purepct').oninput = e => { currentSoundtrack.bed.major.silencePurePct = +e.target.value; updatePacingDisplay(); persistActiveSoundtrack(); };

function setPacingPreset(duty, purePct, feedbackMsg) {
  if (!currentSoundtrack || !currentSoundtrack.bed || !currentSoundtrack.bed.major) return;
  const mb = currentSoundtrack.bed.major;
  mb.duty = duty;
  mb.silencePurePct = purePct;
  updatePacingDisplay();
  persistActiveSoundtrack();
  stkFeedback(feedbackMsg);
}

if ($('stk-pace-wall')) $('stk-pace-wall').onclick = () => setPacingPreset(100, 0, 'Pacing: Continuous Music (100% Music, no silence breaks).');
if ($('stk-pace-amb')) $('stk-pace-amb').onclick = () => setPacingPreset(70, 0, 'Pacing: Music + Ambience Breathers (nature ambience fills the musical pauses).');
if ($('stk-pace-balanced')) $('stk-pace-balanced').onclick = () => setPacingPreset(55, 40, 'Pacing: Balanced (55% Music, 27% Ambience Breather, 18% Total Silence).');
if ($('stk-pace-sparse')) $('stk-pace-sparse').onclick = () => setPacingPreset(35, 50, 'Pacing: Atmospheric Sparse (35% Music, 32% Ambience Breather, 33% Total Silence).');
if ($('stk-pace-silence')) $('stk-pace-silence').onclick = () => setPacingPreset(50, 100, 'Pacing: Dead Silence Drops (50% Music, 50% Total Pure Silence).');

if ($('stk-break-amb')) $('stk-break-amb').onclick = () => {
  if (!currentSoundtrack || !currentSoundtrack.bed || !currentSoundtrack.bed.major) return;
  currentSoundtrack.bed.major.silencePurePct = 0;
  updatePacingDisplay();
  persistActiveSoundtrack();
  stkFeedback('Break style: Ambience Only (environmental sounds fill the break).');
};

if ($('stk-break-split')) $('stk-break-split').onclick = () => {
  if (!currentSoundtrack || !currentSoundtrack.bed || !currentSoundtrack.bed.major) return;
  currentSoundtrack.bed.major.silencePurePct = 50;
  updatePacingDisplay();
  persistActiveSoundtrack();
  stkFeedback('Break style: Split (half Ambience Breather, half Pure Silence).');
};

if ($('stk-break-pure')) $('stk-break-pure').onclick = () => {
  if (!currentSoundtrack || !currentSoundtrack.bed || !currentSoundtrack.bed.major) return;
  currentSoundtrack.bed.major.silencePurePct = 100;
  updatePacingDisplay();
  persistActiveSoundtrack();
  stkFeedback('Break style: Total Silence (both music and ambience drop out).');
};

if ($('stk-change-major-btn')) $('stk-change-major-btn').onclick = () => {
  openClipPicker(cid => {
    const meta = getClipOrCutMeta(cid);
    const cut = meta ? (meta.cut || (meta.isCut ? meta : null)) : null;
    const cutFx = (cut && cut.fx) ? cut.fx : ((meta && meta.fx) ? meta.fx : {});
    currentSoundtrack.bed.major.clip = cid;
    currentSoundtrack.bed.major.name = meta ? meta.title : cid;
    if (cutFx.pitch != null) currentSoundtrack.bed.major.pitch = +cutFx.pitch;
    if (cutFx.speed != null) currentSoundtrack.bed.major.speed = +cutFx.speed;
    if (cut && cut.loopStart != null) currentSoundtrack.bed.major.loopStart = +cut.loopStart;
    if (cut && cut.loopEnd != null) currentSoundtrack.bed.major.loopEnd = +cut.loopEnd;
    renderSoundtrackEditor();
    if (stkLive) playSoundtrack();
  }, 'music');
};

if ($('stk-add-minor-btn')) $('stk-add-minor-btn').onclick = () => {
  openClipPicker(cid => {
    const meta = getClipOrCutMeta(cid);
    currentSoundtrack.bed.minors.push({ id: uid(), clip: cid, name: meta ? meta.title : cid, vol: 0.65, fadeIn: 4, fadeOut: 3, lockedToMajor: true, chance: 80, every: 45 });
    renderSoundtrackEditor();
    if (stkLive) playSoundtrack();
  }, 'music');
};

if ($('stk-add-env-btn')) $('stk-add-env-btn').onclick = () => {
  openClipPicker(cid => {
    const meta = getClipOrCutMeta(cid);
    currentSoundtrack.env.tracks.push({ id: uid(), clip: cid, name: meta ? meta.title : cid, vol: 0.70, continuous: true, stackable: true, fadeIn: 3.0, fadeOut: 3.0, every: 12, jitter: 4 });
    renderSoundtrackEditor();
    if (stkLive) playSoundtrack();
  }, 'amb');
};

if ($('stk-env-duckvol')) $('stk-env-duckvol').oninput = e => {
  currentSoundtrack.env.duckVol = +e.target.value;
  $('stk-env-duckvol-val').textContent = Math.round(+e.target.value * 100) + '%';
};

if ($('stk-add-sting-btn')) $('stk-add-sting-btn').onclick = () => {
  openClipPicker(cid => {
    const meta = getClipOrCutMeta(cid);
    const cut = meta ? (meta.cut || (meta.isCut ? meta : null)) : null;
    const cutFx = (cut && cut.fx) ? cut.fx : ((meta && meta.fx) ? meta.fx : {});
    currentSoundtrack.stings.push({
      id: uid(),
      clip: cid,
      name: meta ? meta.title : cid,
      vol: cutFx.vol != null ? +cutFx.vol : 0.80,
      interval: 300,
      jitterPct: 40,
      chance: 85,
      pitch: cutFx.pitch != null ? +cutFx.pitch : 0,
      pitchVar: cutFx.pitchVar != null ? +cutFx.pitchVar : 0,
      pan: cutFx.pan != null ? +cutFx.pan : 0,
      panVar: cutFx.panVar != null ? +cutFx.panVar : 0,
      speed: cutFx.speed != null ? +cutFx.speed : 1.0,
      verb: cutFx.verb != null ? +cutFx.verb : 0.15,
      lowcut: cutFx.lowcut != null ? +cutFx.lowcut : 20,
      highcut: cutFx.highcut != null ? +cutFx.highcut : 20000,
      reverse: cutFx.reverse != null ? !!cutFx.reverse : false
    });
    renderSoundtrackEditor();
    stkFeedback('Added "' + (meta ? meta.title : cid) + '" as Sting.');
  }, 'all');
};

if ($('stk-combat-off')) $('stk-combat-off').onclick = () => setCombatIntensity(0);
if ($('stk-combat-danger')) $('stk-combat-danger').onclick = () => setCombatIntensity(1);
if ($('stk-combat-full')) $('stk-combat-full').onclick = () => setCombatIntensity(2);

if ($('stk-add-danger-btn')) $('stk-add-danger-btn').onclick = () => {
  openClipPicker(cid => {
    ensureCombatTracks(currentSoundtrack.combat);
    const meta = getClipOrCutMeta(cid);
    const cut = meta ? (meta.cut || (meta.isCut ? meta : null)) : null;
    const cutFx = (cut && cut.fx) ? cut.fx : ((meta && meta.fx) ? meta.fx : {});
    currentSoundtrack.combat.dangerTracks.push({
      id: uid(),
      clip: cid,
      name: meta ? meta.title : cid,
      vol: cutFx.vol != null ? +cutFx.vol : 0.85,
      speed: cutFx.speed != null ? +cutFx.speed : 1.0,
      pitch: cutFx.pitch != null ? +cutFx.pitch : 0,
      loopStart: (cut && cut.loopStart != null) ? +cut.loopStart : 0,
      loopEnd: (cut && cut.loopEnd != null) ? +cut.loopEnd : 0,
      fadeIn: 3.0,
      fadeOut: 3.0
    });
    renderSoundtrackEditor();
    if (stkLive) playSoundtrack();
    stkFeedback('Added "' + (meta ? meta.title : cid) + '" to Danger Layer.');
  }, 'all');
};

if ($('stk-add-full-btn')) $('stk-add-full-btn').onclick = () => {
  openClipPicker(cid => {
    ensureCombatTracks(currentSoundtrack.combat);
    const meta = getClipOrCutMeta(cid);
    const cut = meta ? (meta.cut || (meta.isCut ? meta : null)) : null;
    const cutFx = (cut && cut.fx) ? cut.fx : ((meta && meta.fx) ? meta.fx : {});
    currentSoundtrack.combat.fullCombatTracks.push({
      id: uid(),
      clip: cid,
      name: meta ? meta.title : cid,
      vol: cutFx.vol != null ? +cutFx.vol : 0.95,
      speed: cutFx.speed != null ? +cutFx.speed : 1.0,
      pitch: cutFx.pitch != null ? +cutFx.pitch : 0,
      loopStart: (cut && cut.loopStart != null) ? +cut.loopStart : 0,
      loopEnd: (cut && cut.loopEnd != null) ? +cut.loopEnd : 0,
      fadeIn: 2.0,
      fadeOut: 3.0
    });
    renderSoundtrackEditor();
    if (stkLive) playSoundtrack();
    stkFeedback('Added "' + (meta ? meta.title : cid) + '" to Full Combat Layer.');
  }, 'all');
};

// Region Transition crossfade button
if ($('stk-do-xfade-btn')) $('stk-do-xfade-btn').onclick = () => {
  const targetKey = $('stk-target-preset-sel').value;
  const dur = +$('stk-xfade-dur').value || 8.0;
  const targetStk = STK_PRESETS[targetKey] || savedSoundtracks[targetKey];
  if (!targetStk) { stkFeedback('Select a valid destination region.'); return; }
  crossfadeToSoundtrack(JSON.parse(JSON.stringify(targetStk)), dur);
};

if ($('stk-xfade-dur')) $('stk-xfade-dur').oninput = e => {
  $('stk-xfade-dur-val').textContent = (+e.target.value).toFixed(1) + 's';
};

function getSoundtrackMode() {
  const r = document.querySelector('input[name="stk-mode"]:checked');
  return r ? r.value : 'combo';
}

function syncSoundtrackPresetOptions() {
  const bSel = $('stk-biome-sel');
  const cSel = $('stk-culture-sel');
  const sel = $('stk-preset-sel');
  const targetSel = $('stk-target-preset-sel');

  const customKeys = Object.keys(savedSoundtracks);

  // Populate Layer 1 Biome Dropdown
  if (bSel) {
    const prevB = bSel.value;
    bSel.textContent = '';
    // Categorized optgroups for Layer 1 Biomes
    const groups = [
      { label: 'World Regions & Lowlands', ids: ['nwlowlands', 'swlowlands', 'sebasin', 'badlands', 'outland', 'eastabyss'] },
      { label: 'Highlands & Mesas', ids: ['nhighlands', 'shighlands', 'ehighlands', 'swhighlands', 'korona'] },
      { label: 'Walls, Rims & Volcanoes', ids: ['godthrone', 'airlessrim', 'nwouterwall', 'wouterwall', 'riftrim', 'riftfloor', 'riftvalleys', 'farside'] },
      { label: 'Flagship Ecosystems', ids: ['ancients-valley', 'hyperjungle', 'savannah', 'the-cut', 'caustic-catch', 'ring-sea', 'underground', 'floodlands'] }
    ];

    groups.forEach(g => {
      const optG = el('optgroup'); optG.label = g.label;
      g.ids.forEach(id => {
        const b = BIOME_PRESETS[id];
        if (b) {
          const opt = el('option', '', esc(b.name));
          opt.value = b.id;
          optG.appendChild(opt);
        }
      });
      if (optG.children.length) bSel.appendChild(optG);
    });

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
}

function loadSelectedSoundtrackPreset() {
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
}

// Dissection Buttons
if ($('stk-pull-active-btn')) $('stk-pull-active-btn').onclick = () => {
  if (!scene || !scene.tracks || !scene.tracks.length) {
    stkFeedback('The active scene has no tracks to dissect. Build a scene first in the Scene tab.');
    return;
  }
  const dissected = dissectSceneIntoSoundtrack(scene);
  if (dissected) {
    currentSoundtrack = dissected;
    renderSoundtrackEditor();
    if (stkLive) playSoundtrack();
    stkFeedback('Dissected Active Scene into 1 Major Bed, ' + dissected.bed.minors.length + ' Minor Beds, ' + dissected.env.tracks.length + ' Env Loops, ' + dissected.stings.length + ' Stings.');
  }
};

if ($('stk-pull-saved-btn')) $('stk-pull-saved-btn').onclick = () => {
  const sel = $('stk-saved-scenes-sel');
  const id = sel.value;
  if (!id) { stkFeedback('Please select a soundscape from the dropdown first.'); return; }
  let sc = null;
  if (id === '__active_scene__') {
    sc = scene;
  } else {
    const preset = PRESET_SCENES.find(x => x.id === id);
    if (preset) sc = preset;
    if (!sc && typeof savedScenes !== 'undefined' && savedScenes) { const found = savedScenes.find(x => x.id === id); if (found) sc = found.m; }
    if (!sc && typeof localScenes !== 'undefined' && localScenes) { const found = localScenes.find(x => x.id === id); if (found) sc = (found.m || found); }
  }

  if (sc) {
    const dissected = dissectSceneIntoSoundtrack(sc);
    if (dissected) {
      currentSoundtrack = dissected;
      renderSoundtrackEditor();
      if (stkLive) playSoundtrack();
      stkFeedback('Successfully dissected "' + (sc.name || 'Soundscape') + '" into soundtrack layers!');
    } else {
      stkFeedback('Could not dissect this soundscape (no valid tracks found).');
    }
  } else {
    stkFeedback('Could not load that soundscape.');
  }
};

if ($('stk-import-file-input')) $('stk-import-file-input').onchange = e => {
  const file = e.target.files && e.target.files[0];
  if (!file) return;
  const reader = new FileReader();
  reader.onload = ev => {
    try {
      const data = JSON.parse(ev.target.result);
      if (data.tracks) {
        const dissected = dissectSceneIntoSoundtrack(data);
        if (dissected) {
          currentSoundtrack = dissected;
          renderSoundtrackEditor();
          if (stkLive) playSoundtrack();
          stkFeedback('Successfully imported & dissected "' + file.name + '"!');
        }
      } else if (data.bed && data.env) {
        currentSoundtrack = data;
        renderSoundtrackEditor();
        if (stkLive) playSoundtrack();
        stkFeedback('Successfully loaded soundtrack file "' + file.name + '"!');
      } else {
        stkFeedback('Unrecognized JSON structure.');
      }
    } catch(err) {
      stkFeedback('JSON parse error: ' + err.message);
    }
  };
  reader.readAsText(file);
};

// Initial setup
syncSoundtrackPresetOptions();
renderSoundtrackEditor();
syncSavedScenesDropdown();
setTimeout(syncSavedScenesDropdown, 200);
setTimeout(syncSavedScenesDropdown, 1000);

/* ---------- BAKE SOUNDTRACK SAMPLE (10 MIN / 600S) ---------- */
let bakedStk = null;

async function bakeSoundtrackSample(stk = currentSoundtrack, dur = 600) {
  const statusEl = $('stk-bake-status');
  const btn = $('stk-bake-btn');
  const resultBox = $('stk-bake-result');
  const audioEl = $('stk-bake-audio');
  const infoEl = $('stk-bake-info');

  if (btn) {
    btn.disabled = true;
    btn.textContent = '⏳ Baking (' + Math.round(dur/60) + ' min)...';
  }
  if (statusEl) statusEl.textContent = 'Loading and decoding audio clips for ' + Math.round(dur/60) + '-minute render...';

  try {
    const sr = 44100;
    const oc = new OfflineAudioContext(2, Math.ceil(dur * sr), sr);

    // 1. Collect all clips needed
    const clipIds = [];
    if (stk.bed.major && stk.bed.major.clip) clipIds.push(stk.bed.major.clip);
    (stk.bed.minors || []).forEach(m => { if (m.clip) clipIds.push(m.clip); });
    (stk.env.tracks || []).forEach(ev => { if (ev.clip) clipIds.push(ev.clip); });
    (stk.stings || []).forEach(s => { if (s.clip) clipIds.push(s.clip); });
    if (stk.bed && stk.bed.major && stk.bed.major.introClip) clipIds.push(stk.bed.major.introClip);
    (stk.bed && stk.bed.minors || []).forEach(m => { if (m.introClip) clipIds.push(m.introClip); });
    if (stk.combat) {
      ensureCombatTracks(stk.combat);
      stk.combat.dangerTracks.forEach(tr => {
        if (tr.clip) clipIds.push(tr.clip);
        if (tr.introClip) clipIds.push(tr.introClip);
      });
      stk.combat.fullCombatTracks.forEach(tr => {
        if (tr.clip) clipIds.push(tr.clip);
        if (tr.introClip) clipIds.push(tr.introClip);
      });
    }

    const uniqueClipIds = [...new Set(clipIds)];
    const buffers = {};
    for (let i = 0; i < uniqueClipIds.length; i++) {
      const cid = uniqueClipIds[i];
      if (statusEl) statusEl.textContent = 'Decoding clip ' + (i + 1) + ' of ' + uniqueClipIds.length + ' (' + cid + ')...';
      try {
        buffers[cid] = await decode(cid);
      } catch(err) {
        console.warn('Could not decode clip ' + cid, err);
      }
    }

    if (statusEl) statusEl.textContent = 'Scheduling ' + Math.round(dur/60) + '-minute multi-track graph...';

    // Master bus
    const masterGain = oc.createGain();
    masterGain.gain.setValueAtTime(stk.masterVol || 0.9, 0);
    masterGain.connect(oc.destination);

    // Sub-buses
    const busBed = oc.createGain();
    const busEnv = oc.createGain();
    const busEnvDuck = oc.createGain();
    const busStings = oc.createGain();
    const busCombat = oc.createGain();

    busBed.connect(masterGain);
    busEnvDuck.connect(busEnv);
    busEnv.connect(masterGain);
    busStings.connect(masterGain);
    busCombat.connect(masterGain);

    // Reverb Convolver for Offline Bake
    let bakeVerbConvolver = null;
    if (typeof impulse === 'function') {
      try {
        bakeVerbConvolver = oc.createConvolver();
        bakeVerbConvolver.buffer = impulse(oc, (typeof scene !== 'undefined' && scene.space) ? scene.space : 2.5, 7);
        bakeVerbConvolver.connect(masterGain);
      } catch(e) {}
    }

    let bakeWorkletOk = false;
    if (typeof ensureWorklet === 'function') {
      try { bakeWorkletOk = await ensureWorklet(oc); } catch(e) {}
    }

    // Fade-in at start of render and fade-out at end
    const leadIn = 3.0, tailOut = 5.0;
    masterGain.gain.setValueAtTime(0, 0);
    masterGain.gain.linearRampToValueAtTime(stk.masterVol || 0.9, leadIn);
    masterGain.gain.setValueAtTime(stk.masterVol || 0.9, dur - tailOut);
    masterGain.gain.linearRampToValueAtTime(0, dur);

    const inCombat = stk.combat && stk.combat.intensity > 0;
    const combatBedMult = inCombat ? (stk.combat.bedVol != null ? stk.combat.bedVol : 0.25) : 1.0;
    const combatEnvMult = inCombat ? (stk.combat.envVol != null ? stk.combat.envVol : 0.35) : 1.0;

    // 1. Schedule Major Bed cycles
    const mb = stk.bed.major;
    const cycle = Math.max(20, mb.cycle || 90);
    const duty = Math.max(10, Math.min(100, mb.duty != null ? mb.duty : 70)) / 100;
    const playDur = cycle * duty;
    const silenceDur = cycle * (1 - duty);
    const fin = Math.min(mb.fadeIn || 6.0, playDur / 2);
    const fout = Math.min(mb.fadeOut || 5.0, playDur / 2);
    const majorTargetVol = (mb.vol || 0.85) * combatBedMult;

    if (mb.clip && buffers[mb.clip]) {
      const mbFx = getTrackEffectiveFx(mb);
      let mbBuf = buffers[mb.clip];
      if (mbFx.isRev && typeof reversed === 'function') mbBuf = reversed(mbBuf);
      const hasInternalLoop = (mb.loopStart != null && mb.loopStart > 0) || (mb.loopEnd != null && mb.loopEnd > 0 && mb.loopEnd < mbBuf.duration);
      const src = oc.createBufferSource();
      if (hasInternalLoop) {
        src.buffer = mbBuf;
        src.loop = true;
        src.loopStart = mb.loopStart || 0;
        src.loopEnd = (mb.loopEnd && mb.loopEnd > (mb.loopStart || 0)) ? mb.loopEnd : mbBuf.duration;
      } else {
        src.buffer = loopable(mbBuf, 2.0);
        src.loop = true;
      }

      let shifter = null;
      if (Math.abs(mbFx.pitch) > 0.01 && bakeWorkletOk && typeof makeShifter === 'function') {
        try { shifter = makeShifter(oc, mbFx.pitch); } catch(e) {}
      }
      if (shifter) {
        src.playbackRate.value = Math.max(0.05, mbFx.speed);
      } else {
        src.playbackRate.value = Math.max(0.05, mbFx.speed * Math.pow(2, mbFx.pitch / 12));
      }

      const g = oc.createGain();
      g.gain.setValueAtTime(0, 0);

      for (let t = 0; t < dur; t += cycle) {
        const tStart = t;
        const tPlayEnd = Math.min(dur, tStart + playDur);
        const tCycleEnd = Math.min(dur, tStart + cycle);

        g.gain.setValueAtTime(0, tStart);
        g.gain.linearRampToValueAtTime(majorTargetVol, Math.min(tPlayEnd, tStart + fin));
        if (tPlayEnd - fout > tStart + fin) {
          g.gain.setValueAtTime(majorTargetVol, tPlayEnd - fout);
        }
        g.gain.linearRampToValueAtTime(0, tPlayEnd);
        g.gain.setValueAtTime(0, tCycleEnd);

        // Automate Environmental Ducking, Ambience Breathers, and Pure Silence Drops
        const duckVal = (stk.env.duckVol != null ? stk.env.duckVol : 0.40) * combatEnvMult;
        const purePct = Math.max(0, Math.min(100, mb.silencePurePct != null ? mb.silencePurePct : 0)) / 100;
        const ambDur = (cycle - playDur) * (1 - purePct);
        const tAmbEnd = Math.min(dur, tPlayEnd + ambDur);

        // 1. Music playing: ducked
        busEnvDuck.gain.setValueAtTime(duckVal, tStart);
        busEnvDuck.gain.setValueAtTime(duckVal, Math.max(tStart, tPlayEnd - 0.5));

        // 2. Break behavior:
        if (purePct >= 0.98) {
          // Pure silence immediately after music fade
          busEnvDuck.gain.linearRampToValueAtTime(0, Math.min(dur, tPlayEnd + 1.0));
          busEnvDuck.gain.setValueAtTime(0, Math.max(tPlayEnd, tCycleEnd - 1.0));
          busEnvDuck.gain.linearRampToValueAtTime(duckVal, tCycleEnd);
        } else if (purePct <= 0.02) {
          // 100% ambience breather
          busEnvDuck.gain.linearRampToValueAtTime(1.0 * combatEnvMult, Math.min(dur, tPlayEnd + 1.5));
          busEnvDuck.gain.setValueAtTime(1.0 * combatEnvMult, Math.max(tPlayEnd, tCycleEnd - 0.5));
          busEnvDuck.gain.linearRampToValueAtTime(duckVal, tCycleEnd);
        } else {
          // Split: Ambience breather first, then ramp down into pure silence!
          busEnvDuck.gain.linearRampToValueAtTime(1.0 * combatEnvMult, Math.min(dur, tPlayEnd + 1.5));
          busEnvDuck.gain.setValueAtTime(1.0 * combatEnvMult, Math.max(tPlayEnd, tAmbEnd - 1.0));
          busEnvDuck.gain.linearRampToValueAtTime(0, Math.min(dur, tAmbEnd + 1.0));
          busEnvDuck.gain.setValueAtTime(0, Math.max(tAmbEnd, tCycleEnd - 1.0));
          busEnvDuck.gain.linearRampToValueAtTime(duckVal, tCycleEnd);
        }
      }

      let lastNode = src;
      if (shifter) {
        lastNode.connect(shifter);
        lastNode = shifter;
      }
      lastNode.connect(g);
      g.connect(busBed);
      src.start(0);
      src.stop(dur);
    }

    // 2. Schedule Minor Beds
    (stk.bed.minors || []).forEach(m => {
      if (!m.clip || !buffers[m.clip]) return;
      const mFx = getTrackEffectiveFx(m);
      let mBuf = buffers[m.clip];
      if (mFx.isRev && typeof reversed === 'function') mBuf = reversed(mBuf);
      const src = oc.createBufferSource();
      src.buffer = loopable(mBuf, 2.0);
      src.loop = true;

      let shifter = null;
      if (Math.abs(mFx.pitch) > 0.01 && bakeWorkletOk && typeof makeShifter === 'function') {
        try { shifter = makeShifter(oc, mFx.pitch); } catch(e) {}
      }
      if (shifter) {
        src.playbackRate.value = Math.max(0.05, mFx.speed);
      } else {
        src.playbackRate.value = Math.max(0.05, mFx.speed * Math.pow(2, mFx.pitch / 12));
      }

      const g = oc.createGain();
      g.gain.setValueAtTime(0, 0);

      const mTargetVol = (m.vol || 0.65) * combatBedMult;
      if (m.lockedToMajor) {
        for (let t = 0; t < dur; t += cycle) {
          const tStart = t;
          const tPlayEnd = Math.min(dur, tStart + playDur);
          const mFin = m.fadeIn || 4.0;
          const mFout = m.fadeOut || 3.0;

          g.gain.setValueAtTime(0, tStart);
          g.gain.linearRampToValueAtTime(mTargetVol, Math.min(tPlayEnd, tStart + mFin));
          if (tPlayEnd - mFout > tStart + mFin) {
            g.gain.setValueAtTime(mTargetVol, tPlayEnd - mFout);
          }
          g.gain.linearRampToValueAtTime(0, tPlayEnd);
          g.gain.setValueAtTime(0, Math.min(dur, tStart + cycle));
        }
      } else {
        g.gain.setValueAtTime(0, 0);
        g.gain.linearRampToValueAtTime(mTargetVol, m.fadeIn || 4.0);
        g.gain.setValueAtTime(mTargetVol, dur - (m.fadeOut || 3.0));
        g.gain.linearRampToValueAtTime(0, dur);
      }

      let lastNode = src;
      if (shifter) {
        lastNode.connect(shifter);
        lastNode = shifter;
      }
      lastNode.connect(g);
      g.connect(busBed);
      src.start(0);
      src.stop(dur);
    });

    // 3. Schedule Environmental Ambience (with Stackable vs Non-Stackable exclusivity & Fade In/Out)
    const nonStackableEv = (stk.env.tracks || []).find(ev => ev.stackable === false);

    (stk.env.tracks || []).forEach(ev => {
      if (!ev.clip || !buffers[ev.clip]) return;
      const evFx = getTrackEffectiveFx(ev);
      let evBuf = buffers[ev.clip];
      if (evFx.isRev && typeof reversed === 'function') evBuf = reversed(evBuf);
      const src = oc.createBufferSource();
      src.buffer = loopable(evBuf, 2.0);
      src.loop = true;

      let shifter = null;
      if (Math.abs(evFx.pitch) > 0.01 && bakeWorkletOk && typeof makeShifter === 'function') {
        try { shifter = makeShifter(oc, evFx.pitch); } catch(e) {}
      }
      if (shifter) {
        src.playbackRate.value = Math.max(0.05, evFx.speed);
      } else {
        src.playbackRate.value = Math.max(0.05, evFx.speed * Math.pow(2, evFx.pitch / 12));
      }

      const g = oc.createGain();
      g.gain.setValueAtTime(0, 0);

      const eFin = Math.max(0.1, ev.fadeIn != null ? ev.fadeIn : 3.0);
      const eFout = Math.max(0.1, ev.fadeOut != null ? ev.fadeOut : 3.0);
      const targetVol = ev.vol != null ? ev.vol : 0.70;

      if (ev.stackable === false) {
        if (ev.continuous) {
          g.gain.setValueAtTime(0, 0);
          g.gain.linearRampToValueAtTime(targetVol, Math.min(dur, eFin));
          g.gain.setValueAtTime(targetVol, Math.max(0, dur - eFout));
          g.gain.linearRampToValueAtTime(0, dur);
        } else {
          const evCycle = Math.max(10, ev.every || 45);
          const evDur = Math.max(3, ev.dur || 15);
          const fin = Math.min(eFin, evDur / 2);
          const fout = Math.min(eFout, evDur / 2);
          for (let t = 0; t < dur; t += evCycle) {
            const tEnd = Math.min(dur, t + evDur);
            g.gain.setValueAtTime(0, t);
            g.gain.linearRampToValueAtTime(targetVol, Math.min(tEnd, t + fin));
            if (tEnd - fout > t + fin) {
              g.gain.setValueAtTime(targetVol, tEnd - fout);
            }
            g.gain.linearRampToValueAtTime(0, tEnd);
          }
        }
      } else {
        if (!nonStackableEv) {
          if (ev.continuous) {
            g.gain.setValueAtTime(0, 0);
            g.gain.linearRampToValueAtTime(targetVol, Math.min(dur, eFin));
            g.gain.setValueAtTime(targetVol, Math.max(0, dur - eFout));
            g.gain.linearRampToValueAtTime(0, dur);
          } else {
            const evCycle = Math.max(10, ev.every || 45);
            const evDur = Math.max(3, ev.dur || 15);
            const fin = Math.min(eFin, evDur / 2);
            const fout = Math.min(eFout, evDur / 2);
            for (let t = 0; t < dur; t += evCycle) {
              const tEnd = Math.min(dur, t + evDur);
              g.gain.setValueAtTime(0, t);
              g.gain.linearRampToValueAtTime(targetVol, Math.min(tEnd, t + fin));
              if (tEnd - fout > t + fin) {
                g.gain.setValueAtTime(targetVol, tEnd - fout);
              }
              g.gain.linearRampToValueAtTime(0, tEnd);
            }
          }
        } else if (nonStackableEv.continuous) {
          g.gain.setValueAtTime(0, 0);
        } else {
          const nsCycle = Math.max(10, nonStackableEv.every || 45);
          const nsDur = Math.max(3, nonStackableEv.dur || 15);
          for (let t = 0; t < dur; t += nsCycle) {
            const tEnd = Math.min(dur, t + nsDur);
            g.gain.setValueAtTime(0, t);
            g.gain.setValueAtTime(0, tEnd);
            g.gain.linearRampToValueAtTime(targetVol, Math.min(dur, tEnd + eFin));
          }
        }
      }

      let lastNode = src;
      if (shifter) {
        lastNode.connect(shifter);
        lastNode = shifter;
      }
      lastNode.connect(g);
      g.connect(busEnvDuck);
      src.start(0);
      src.stop(dur);
    });

    // 4. Schedule Episodic Stings across the duration
    (stk.stings || []).forEach(stg => {
      if (!stg.clip || !buffers[stg.clip]) return;
      const baseInterval = Math.max(15, stg.interval || 300);
      const jitter = (stg.jitterPct || 40) / 100;
      let tSting = baseInterval * 0.4;

      while (tSting < dur - 5) {
        const roll = Math.random() * 100;
        if (roll <= (stg.chance || 85)) {
          const fx = getTrackEffectiveFx(stg);
          const rawBuf = buffers[stg.clip];
          const stgBuf = (fx.isRev && typeof reversed === 'function') ? reversed(rawBuf) : rawBuf;
          const src = oc.createBufferSource();
          src.buffer = stgBuf;
          const pitchOffset = fx.pitchVar > 0 ? (Math.random() * 2 - 1) * fx.pitchVar : 0;
          const finalPitch = fx.pitch + pitchOffset;

          let shifter = null;
          if (Math.abs(finalPitch) > 0.01 && bakeWorkletOk && typeof makeShifter === 'function') {
            try { shifter = makeShifter(oc, finalPitch); } catch(e) {}
          }
          if (shifter) {
            src.playbackRate.value = Math.max(0.05, fx.speed * (0.98 + 0.04 * Math.random()));
          } else {
            const pitchRatio = Math.pow(2, finalPitch / 12);
            src.playbackRate.value = Math.max(0.05, fx.speed * pitchRatio * (0.98 + 0.04 * Math.random()));
          }

          const hp = oc.createBiquadFilter();
          hp.type = 'highpass';
          hp.frequency.setValueAtTime(Math.max(20, fx.lowcut), tSting);

          const lp = oc.createBiquadFilter();
          lp.type = 'lowpass';
          lp.frequency.setValueAtTime(Math.min(20000, fx.highcut), tSting);

          const g = oc.createGain();
          g.gain.setValueAtTime(stg.vol || 0.8, tSting);

          let lastNode = src;
          if (shifter) {
            lastNode.connect(shifter);
            lastNode = shifter;
          }
          lastNode.connect(hp);
          hp.connect(lp);
          lastNode = lp;

          if (fx.grit > 0.01 && typeof gritCurve === 'function') {
            const ws = oc.createWaveShaper();
            ws.curve = gritCurve(fx.grit);
            lastNode.connect(ws);
            lastNode = ws;
          }

          lastNode.connect(g);
          lastNode = g;

          if (oc.createStereoPanner) {
            try {
              const panOffset = fx.panVar > 0 ? (Math.random() * 2 - 1) * fx.panVar : 0;
              const finalPan = Math.max(-1, Math.min(1, (fx.pan || 0) + panOffset));
              const panner = oc.createStereoPanner();
              panner.pan.setValueAtTime(finalPan, tSting);
              lastNode.connect(panner);
              lastNode = panner;
            } catch(e) {}
          }

          lastNode.connect(busStings);

          if (fx.verb > 0.01 && bakeVerbConvolver) {
            const send = oc.createGain();
            send.gain.setValueAtTime(fx.verb, tSting);
            g.connect(send);
            send.connect(bakeVerbConvolver);
          }

          src.start(tSting);
        }
        tSting += baseInterval * (1 + (Math.random() - 0.5) * 2 * jitter);
      }
    });

    // 5. Schedule Combat Multi-Track Layers & Progression
    ensureCombatTracks(stk.combat);
    const busCombatDanger = oc.createGain();
    const busCombatFull = oc.createGain();
    busCombatDanger.connect(busCombat);
    busCombatFull.connect(busCombat);

    if (stk.combat.intensity === 1) {
      busCombatDanger.gain.setValueAtTime(1.0, 0);
      busCombatFull.gain.setValueAtTime(0.0, 0);
    } else if (stk.combat.intensity === 2) {
      busCombatFull.gain.setValueAtTime(1.0, 0);
      busCombatDanger.gain.setValueAtTime(stk.combat.layerProgression !== false ? 1.0 : 0.0, 0);
    } else {
      busCombatDanger.gain.setValueAtTime(0.0, 0);
      busCombatFull.gain.setValueAtTime(0.0, 0);
    }

    // Schedule Danger tracks
    stk.combat.dangerTracks.forEach(tr => {
      if (!tr.clip || !buffers[tr.clip]) return;
      const trFx = getTrackEffectiveFx(tr);
      let trBuf = buffers[tr.clip];
      if (trFx.isRev && typeof reversed === 'function') trBuf = reversed(trBuf);
      const hasInternalLoop = (tr.loopStart != null && tr.loopStart > 0) || (tr.loopEnd != null && tr.loopEnd > 0 && tr.loopEnd < trBuf.duration);
      const src = oc.createBufferSource();
      if (hasInternalLoop) {
        src.buffer = trBuf;
        src.loop = true;
        src.loopStart = tr.loopStart || 0;
        src.loopEnd = (tr.loopEnd && tr.loopEnd > (tr.loopStart || 0)) ? tr.loopEnd : trBuf.duration;
      } else {
        src.buffer = loopable(trBuf, 1.5);
        src.loop = true;
      }

      let shifter = null;
      if (Math.abs(trFx.pitch) > 0.01 && bakeWorkletOk && typeof makeShifter === 'function') {
        try { shifter = makeShifter(oc, trFx.pitch); } catch(e) {}
      }
      if (shifter) {
        src.playbackRate.value = Math.max(0.05, trFx.speed);
      } else {
        src.playbackRate.value = Math.max(0.05, trFx.speed * Math.pow(2, trFx.pitch / 12));
      }

      const g = oc.createGain();
      g.gain.setValueAtTime(tr.vol != null ? tr.vol : 0.85, 0);

      let lastNode = src;
      if (shifter) {
        lastNode.connect(shifter);
        lastNode = shifter;
      }
      lastNode.connect(g);
      g.connect(busCombatDanger);
      src.start(0);
      src.stop(dur);
    });

    // Schedule Full Combat tracks
    stk.combat.fullCombatTracks.forEach(tr => {
      if (!tr.clip || !buffers[tr.clip]) return;
      const trFx = getTrackEffectiveFx(tr);
      let trBuf = buffers[tr.clip];
      if (trFx.isRev && typeof reversed === 'function') trBuf = reversed(trBuf);
      const hasInternalLoop = (tr.loopStart != null && tr.loopStart > 0) || (tr.loopEnd != null && tr.loopEnd > 0 && tr.loopEnd < trBuf.duration);
      const src = oc.createBufferSource();
      if (hasInternalLoop) {
        src.buffer = trBuf;
        src.loop = true;
        src.loopStart = tr.loopStart || 0;
        src.loopEnd = (tr.loopEnd && tr.loopEnd > (tr.loopStart || 0)) ? tr.loopEnd : trBuf.duration;
      } else {
        src.buffer = loopable(trBuf, 1.5);
        src.loop = true;
      }

      let shifter = null;
      if (Math.abs(trFx.pitch) > 0.01 && bakeWorkletOk && typeof makeShifter === 'function') {
        try { shifter = makeShifter(oc, trFx.pitch); } catch(e) {}
      }
      if (shifter) {
        src.playbackRate.value = Math.max(0.05, trFx.speed);
      } else {
        src.playbackRate.value = Math.max(0.05, trFx.speed * Math.pow(2, trFx.pitch / 12));
      }

      const g = oc.createGain();
      g.gain.setValueAtTime(tr.vol != null ? tr.vol : 0.95, 0);

      let lastNode = src;
      if (shifter) {
        lastNode.connect(shifter);
        lastNode = shifter;
      }
      lastNode.connect(g);
      g.connect(busCombatFull);
      src.start(0);
      src.stop(dur);
    });

    if (statusEl) statusEl.textContent = 'Rendering ' + Math.round(dur/60) + '-minute audio buffer (running fast offline)...';

    const rendered = await oc.startRendering();

    if (statusEl) statusEl.textContent = 'Encoding 16-bit PCM WAV file...';

    const n = rendered.length;
    const chs = [rendered.getChannelData(0), rendered.getChannelData(1)];
    let peak = 0;
    chs.forEach(d => { for (let i = 0; i < n; i++) if (Math.abs(d[i]) > peak) peak = Math.abs(d[i]); });
    const k = peak < 1e-6 ? 1 : 0.89 / peak;

    const wavData = wav(chs, sr, k);
    const wavBlob = new Blob([wavData], { type: 'audio/wav' });
    const wavUrl = URL.createObjectURL(wavBlob);

    const creditsText = generateSoundtrackCredits(stk, dur);
    const mbSize = (wavBlob.size / 1e6).toFixed(1);

    bakedStk = {
      name: slug(stk.name || 'soundtrack'),
      dur: dur,
      wavData: wavData,
      wavUrl: wavUrl,
      credits: creditsText
    };
    window.bakedStk = bakedStk;

    if (audioEl) {
      audioEl.src = wavUrl;
      if (typeof audioEl.load === 'function') audioEl.load();
    }

    if (infoEl) {
      infoEl.textContent = 'Render complete: ' + Math.round(dur/60) + ' min (' + mbSize + ' MB WAV) · 44.1kHz 16-bit stereo';
    }

    if (resultBox) resultBox.style.display = 'block';
    if (statusEl) statusEl.textContent = '✅ ' + Math.round(dur/60) + '-minute sample rendered successfully!';
    stkFeedback('Bake complete! You can audition below or download the WAV / ZIP bundle.');

  } catch(err) {
    console.error('Bake error:', err);
    if (statusEl) statusEl.textContent = '❌ Render failed: ' + err.message;
  } finally {
    if (btn) {
      btn.disabled = false;
      btn.textContent = '📦 Bake Sample';
    }
  }
}

function generateSoundtrackCredits(stk, dur) {
  const L = [];
  L.push('KRATOR: RECKONING OF THE GODS - REGIONAL SOUNDTRACK EXPORT');
  L.push('Region: ' + (stk.name || 'Custom Region'));
  L.push('Sample Duration: ' + Math.round(dur/60) + ' minutes (' + dur + ' seconds)');
  L.push('Render Date: ' + new Date().toISOString().slice(0, 10));
  L.push('Master Bus Volume: ' + Math.round((stk.masterVol || 0.9) * 100) + '%');

  const mb = (stk.bed && stk.bed.major) ? stk.bed.major : {};
  const cycle = Math.max(20, mb.cycle || 90);
  const duty = Math.max(10, Math.min(100, mb.duty != null ? mb.duty : 70));
  const purePct = Math.max(0, Math.min(100, mb.silencePurePct != null ? mb.silencePurePct : 0));
  const musicSec = Math.round(cycle * (duty / 100));
  const breakSec = cycle - musicSec;
  const pureSec = Math.round(breakSec * (purePct / 100));
  const ambSec = breakSec - pureSec;
  L.push('Pacing Cycle: ' + cycle + 's (Music: ' + musicSec + 's [' + duty + '%], Ambience Breather: ' + ambSec + 's, Total Silence: ' + pureSec + 's)');
  L.push('');
  L.push('ATTRIBUTIONS & CREDITS FOR INCLUDED RECORDINGS:');
  L.push('All audio recordings utilized in this regional soundtrack conform to commercial-grade CC0, Public Domain, or CC-BY licensing.');
  L.push('');

  if (stk.bed.major && stk.bed.major.clip) {
    const c = getClipOrCutMeta(stk.bed.major.clip) || {};
    L.push('• Major Bed: "' + (c.title || stk.bed.major.name || stk.bed.major.clip) + '" by ' + (c.user || 'Unknown') + ' [' + (c.lic || c.license || 'Custom') + ']');
    if (c.page) L.push('  Source: ' + c.page);
  }

  (stk.bed.minors || []).forEach((m, i) => {
    const c = getClipOrCutMeta(m.clip) || {};
    L.push('• Minor Bed #' + (i + 1) + ': "' + (c.title || m.name || m.clip) + '" by ' + (c.user || 'Unknown') + ' [' + (c.lic || c.license || 'Custom') + ']');
    if (c.page) L.push('  Source: ' + c.page);
  });

  (stk.env.tracks || []).forEach((ev, i) => {
    const c = getClipOrCutMeta(ev.clip) || {};
    L.push('• Environmental Loop #' + (i + 1) + ': "' + (c.title || ev.name || ev.clip) + '" by ' + (c.user || 'Unknown') + ' [' + (c.lic || c.license || 'Custom') + ']');
    if (c.page) L.push('  Source: ' + c.page);
  });

  (stk.stings || []).forEach((s, i) => {
    const c = getClipOrCutMeta(s.clip) || {};
    const sFx = getTrackEffectiveFx(s);
    L.push('• Episodic Sting #' + (i + 1) + ': "' + (c.title || s.name || s.clip) + '" by ' + (c.user || 'Unknown') + ' [' + (c.lic || c.license || 'Custom') + ']');
    L.push('  Pitch: ' + (sFx.pitch >= 0 ? '+' : '') + sFx.pitch + ' st (Var: ' + fmtPitchVar(sFx.pitchVar) + '), Pan: ' + fmtPan(sFx.pan) + ' (Var: ' + fmtPanVar(sFx.panVar) + ')');
    if (c.page) L.push('  Source: ' + c.page);
  });

  if (stk.combat) {
    ensureCombatTracks(stk.combat);
    (stk.combat.dangerTracks || []).forEach((tr, i) => {
      const c = getClipOrCutMeta(tr.clip) || {};
      L.push('• Danger Track #' + (i + 1) + ': "' + (c.title || tr.name || tr.clip) + '" by ' + (c.user || 'Unknown') + ' [' + (c.lic || c.license || 'Custom') + ']');
    });
    (stk.combat.fullCombatTracks || []).forEach((tr, i) => {
      const c = getClipOrCutMeta(tr.clip) || {};
      L.push('• Full Combat Track #' + (i + 1) + ': "' + (c.title || tr.name || tr.clip) + '" by ' + (c.user || 'Unknown') + ' [' + (c.lic || c.license || 'Custom') + ']');
    });
  }

  return L.join('\n');
}

// Trigger bake
if ($('stk-bake-btn')) $('stk-bake-btn').onclick = () => {
  const durEl = $('stk-bake-dur') || $('stk-bake-len');
  const dur = durEl ? (+durEl.value || 600) : 600;
  bakeSoundtrackSample(currentSoundtrack, dur);
};

if ($('stk-bake-dl-wav')) $('stk-bake-dl-wav').onclick = () => {
  if (!bakedStk) return;
  const a = document.createElement('a');
  a.href = bakedStk.wavUrl;
  a.download = bakedStk.name + '-' + Math.round(bakedStk.dur/60) + 'min.wav';
  a.click();
};

if ($('stk-bake-dl-zip')) $('stk-bake-dl-zip').onclick = () => {
  if (!bakedStk) return;
  const enc = new TextEncoder();
  const zipBlob = zip([
    { name: bakedStk.name + '-' + Math.round(bakedStk.dur/60) + 'min.wav', data: bakedStk.wavData },
    { name: bakedStk.name + '-credits.txt', data: enc.encode(bakedStk.credits) }
  ]);
  const a = document.createElement('a');
  a.href = URL.createObjectURL(zipBlob);
  a.download = bakedStk.name + '-' + Math.round(bakedStk.dur/60) + 'min-bundle.zip';
  a.click();
};









initMusicState();

updateSoundscapeSim();

{ const h = (location.hash || '').slice(1); if (TABS.includes(h)) showTab(h); }

/* ---------- capabilities: saving files, comments, shared cuts and scenes ---------- */
(async () => {
  if (!window.claude || !window.claude.use) {
    $('sc-wav').hidden = true; $('cut-wav').hidden = true;
    savedNote = 'Shared scenes and cut clips need this page opened in claude.ai. Work made here stays in this browser.';
    renderScenes(); renderCuts(); return;
  }
  const [downloads, comments, db, user] = await Promise.all(['downloads', 'comments', 'db', 'user'].map(n => window.claude.use(n).catch(() => null)));
  downloadsApi = downloads;
  if (!downloads) { $('cut-wav').hidden = true; $('sc-wav').hidden = true; $('sc-wavmsg').textContent = 'Saving files is not available in this view; you can still listen here.'; }
  else $('sc-wav').onclick = async () => {
    if (!baked) return;
    const fmt = $('sc-fmt').value, msgEl = $('sc-wavmsg');
    try {
      if (fmt !== 'wav') msgEl.textContent = 'Encoding MP3...';
      const f = fmt === 'wav' ? { data: baked.wav, ext: 'wav', label: 'WAV' } : await encodeAs(fmt, baked.chs, baked.sr, baked.k, p => { msgEl.textContent = 'Encoding MP3... ' + Math.round(p * 100) + '%'; });
      await downloads.save({ filename: baked.name + '.zip', data: zip([{ name: baked.name + '.' + f.ext, data: f.data }, { name: baked.name + '-credits.txt', data: new TextEncoder().encode(baked.credits) }]) });
      msgEl.textContent = 'Saved ' + baked.name + '.zip (' + f.label + ' and a credits file).' + (f.ext === 'mp3' && baked.seamless ? MP3_LOOP_NOTE : '');
    }
    catch (e) { msgEl.textContent = e && e.code === 'declined' ? 'Not saved.' : 'Could not save the file here (' + ((e && (e.code || e.message)) || 'error') + ').'; }
  };
  if (comments) {
    commentsOn = true;
    window.openComments = async target => {
      try { await comments.openComposer({ element: target }); }
      catch (e) { if (e && ['unavailable', 'not_granted', 'capability_disabled', 'capability_removed'].includes(e.code)) { commentsOn = false; document.querySelectorAll('.cmt').forEach(b => { b.hidden = true; }); } }
    };
    document.querySelectorAll('.cmt').forEach(b => { b.hidden = false; });
    $('ed-comment').onclick = () => openComments($('tab-cut'));
    $('sc-comment').onclick = () => openComments($('tab-scene'));
  }
  if (!db) {
    savedNote = 'Shared scenes and cut clips need this page opened in claude.ai while signed in. Work made here stays in this browser.';
    renderScenes(); renderCuts(); return;
  }
  dbApi = db;
  /* Usage notes, one document per clip id. Never rename this collection (README, "Saved work survives updates"). */
  let noteTimer = null;
  /* Cues, one document per cue id. Never rename this collection. */
  db.collection('cues').onSnapshot(snap => {
    sharedCues = snap.docs.map(d => { const x = d.data() || {}; return { id: d.id, c: KCUE.clean(x), by: x.by || null }; }).filter(x => x.c.id);
    renderCueList();
  }, () => {});
  db.collection('notes').onSnapshot(snap => {
    const next = {};
    snap.docs.forEach(d => { const n = d.data() || {}; next[d.id] = { status: DATA.statuses.includes(n.status) ? n.status : 'candidate',
      use: String(n.use || '').slice(0, 120), text: String(n.text || '').slice(0, 1000), by: n.by || null, at: +n.at || 0 }; });
    notes = next; clearTimeout(noteTimer); noteTimer = setTimeout(renderLibrary, 100);
  }, () => {});
  /* Subscribe first; who is viewing only decides the "yours" labels and Delete, so it fills in when it answers. */
  const within = (p, d) => Promise.race([p.catch(() => d), new Promise(r => setTimeout(() => r(d), 4000))]);
  if (user) Promise.all([within(user.id(), null), within(user.isOwner(), false)]).then(([id, own]) => { me = id; isOwner = !!own; renderScenes(); renderCuts(); });
  db.collection('cuts').orderBy('at', 'desc').limit(300).onSnapshot(snap => {
    sharedCuts = snap.docs.map(d => { const c = d.data() || {}; return { id: d.id, name: String(c.name || 'Cut').slice(0, 60), clip: clipId(c.clip),
      start: clamp(+c.start || 0, 0, 7200), end: clamp(+c.end || 0, 0, 7200), xf: clamp(+c.xf || 0, 0, 5), fx: c.fx ? cleanFx(c.fx) : null, by: c.by || null }; }).filter(c => c.end > c.start);
    renderCuts();
  }, e => { savedNote = 'Saved cut clips could not load (' + ((e && e.code) || 'error') + ').'; renderCuts(); });
  $('sc-save').hidden = false;
  const col = db.collection('scenes');
  col.orderBy('at', 'desc').limit(200).onSnapshot(snap => {
    scenesError = null;
    savedScenes = snap.docs.map(d => ({ id: d.id, m: d.data() })).filter(x => x.m && Array.isArray(x.m.tracks));
    renderScenes();
  }, e => { scenesError = (e && e.code) || 'error'; renderScenes(); });
  $('sc-save').onclick = async () => {
    if (!scene.name) { smsg('Give the scene a name first.'); $('sc-name').focus(); return; }
    const body = { ...JSON.parse(JSON.stringify(scene)), by: me, at: Date.now() };
    try {
      if (sceneDoc) await col.doc(sceneDoc).set(body); else sceneDoc = (await col.add(body)).id;
      smsg('Saved "' + scene.name + '". Everyone on this page can load it.');
    } catch (e) {
      smsg(e && (e.code === 'permission_denied' || e.code === 'not_granted') ? 'Only editors of this page can share scenes. Your scene stays on this device.' : 'Could not save the scene (' + ((e && e.code) || 'error') + ').');
    }
  };
})();
