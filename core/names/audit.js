/* core/names/audit.js: find the special letters still written raw in the repo's text, and propose each word's typed form.

     node core/names/audit.js                       scan every tracked text file and print the counts
     node core/names/audit.js --out <dir>           write <dir>/names-audit.md (the report) and <dir>/names-audit.json (every hit)
     node core/names/audit.js --apply <hits.json>   rewrite the group (a) hits marked "apply" in that JSON, in place
                                                    (--allow <owner,...>: also in those owners' files, when the repo's owner says so)
     node core/names/audit.js <path>...             scan only these files or folders

   The rule (core/simulation/PROPOSAL-NAMES.md section 4.5, the owner 2026-11-30): what players see is the TYPED spelling. Every
   special consonant, and every vowel that is a letter of its own, is written as its culture's digraph; marks on vowels (length,
   accent, tone, nasal, diaeresis) stay, and so does Boruntun's ı. The digraphs come from the records themselves: KNAMES.typed with
   each culture's `typed` table (30-, 32-, 34-names-*.js). This tool keeps no second copy of them; a letter no record maps is listed
   for the owner, never guessed.

   Each hit (a word with a special letter) gets:
     culture   the record that spells it: the word on a record's list, else the file's path (KNAMES.forCulture on each folder name,
               the deepest first), else the one record whose table covers its letters; a record is taken only if its table covers
               every special letter of the word. Else the union of every record's table, if no two records map a letter apart.
     proposed  KNAMES.typed(word, record) (the record's whole table: a page spelling's plain d is dental in Xanadui, so it reads dh)
     group     a  player-facing: a string or data value in a source file (strings in .js/.gd/.py, values in .json/.tsv/.tscn...)
               b  docs and plans (.md, .txt, comments, Python docstrings)
               c  the canon spelling, which keeps its marks (core/names, tools/names, lore/, LORE*.md, the names proposal)
               g  generated output (godot/data exports, files that say "do not edit"): fix at the source and regenerate
     hold      why a group (a) hit is not applied: owner (a running session's file), ident (an id, key or object key: a rename
               moves lookups and seeds), linked (the same word is an id or key somewhere), code (outside a string), uncovered,
               notname (a real-world word: façade)

   Plain data and plain functions; the scanner reads files, the rest is pure. Test: node core/names/test-audit.js. */
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm'), cp = require('child_process');
const ROOT = path.join(__dirname, '..', '..');

let K = null;
function names() {
  if (K) return K;
  const load = f => vm.runInThisContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), { filename: f });
  if (typeof KRAND === 'undefined') load('core/rand/08-core-rand.js');
  if (typeof KNAMES === 'undefined' || !KNAMES.forCulture)
    fs.readdirSync(path.join(ROOT, 'core', 'names')).filter(f => /^\d\d-.*\.js$/.test(f)).sort().forEach(f => load('core/names/' + f));
  K = KNAMES;
  return K;
}

/* ---------- the letters ---------- */
const VOWEL = /^[aeiouyAEIOUY]$/;
/* a special letter: not ASCII, not a vowel carrying only marks, not Boruntun's ı (which stays: the owner, 2026-11-30) */
function special(ch) {
  if (ch.charCodeAt(0) < 128 || ch === 'ı' || ch === '’') return false;
  const d = ch.normalize('NFD');
  if (d.length > 1 && VOWEL.test(d[0]) && /^[̀-ͯ]+$/.test(d.slice(1))) return false;
  return true;
}
/* the special letters of a word; a mark left standing after NFC (ǫ́, x̱) belongs to the letter before it: on a vowel it stays,
   on a consonant the pair is a special letter */
function specials(w) {
  const cs = [...w.normalize('NFC')], out = new Set();
  cs.forEach((c, i) => {
    if (/[̀-ͯ]/.test(c)) { const b = cs[i - 1] || ''; if (b && !VOWEL.test(b.normalize('NFD')[0]) && b !== 'ı') out.add((b + c).toLowerCase()); return; }
    if (special(c)) out.add(c.toLowerCase());
  });
  return [...out];
}
/* phonetic notation (IPA, sub- and superscripts): a description of a sound, not a name */
const IPA = /[ʃʒɾɲɨðħθʰʱʲʷᵢₑɖ\u032aəɛɔʔɣχʁɟɕʑʂʐɻɭɳɽβɸʋɰɯɤʉɐɒœɶʏɪʊ]/;
function marked(w) { return /[^\x00-\x7f]/.test(w); }

/* a word: Latin letters with their marks, the glottal letters, and inner hyphens and apostrophes (Grēṭ-Āil, Tł'aai) */
const L = "\\p{Script=Latin}\\u0300-\\u036fʻʼʾ";
const WORD = new RegExp('[' + L + ']+(?:[\'’\\-][' + L + ']+)*', 'gu');

/* real-world words with a special letter that no record should touch */
const NOTNAME = new Set(['rauxšna' /* a reconstructed Sarmatian form in a river's gloss */, 'façade', 'facade','façades', 'jalapeño', 'piñata', 'cañon', 'cañons', 'señor', 'señora', 'mañana', 'niño', 'niña',
  'curaçao', 'garçon', 'français', 'française', 'provençal', 'œuvre', 'ﬁ', 'ﬂ', 'straße', 'ß', 'æsir', 'encyclopædia', 'smørrebrød', 'søren',
  'kierkegaard', 'nørrebro', 'łódź', 'chuño', 'vicuña', 'vicuñas', 'queñua', 'piñas', 'þingvellir', 'þríhnúkagígur', 'beksiński', 'ŋ', 'ł', 'ç', 'ş', 'š', 'ž', 'č', 'ñ', 'ø', 'æ', 'đ', 'ɓ', 'ɗ', 'ṭ', 'ḍ', 'ṣ', 'ḫ', 'ḥ', 'ṇ', 'ś', 'ṅ', 'ḷ']);

/* the tables: every record's, and their union where no two records disagree */
function tables() {
  const N = names(), cov = {}, union = {}, clash = {};
  Object.keys(N.CULTURES).forEach(id => {
    const T = N.CULTURES[id].typed || {};
    cov[id] = new Set();
    Object.keys(T).forEach(k => [...k].forEach(c => { if (special(c)) cov[id].add(c.toLowerCase()); }));
    Object.keys(T).forEach(k => {
      if (![...k].some(special)) return;   /* plain t > th, tz > tz: a page spelling's own rule, not a letter to map */
      if (union[k] == null) union[k] = T[k];
      else if (union[k] !== T[k]) (clash[k] = clash[k] || new Set([union[k]])).add(T[k]);
    });
  });
  Object.keys(clash).forEach(k => { delete union[k]; clash[k] = [...clash[k]]; });
  return { cov, union, clash };
}

/* every record's list forms, word by word: which cultures spell a word */
let INDEX = null;
function index() {
  if (INDEX) return INDEX;
  const N = names(); INDEX = new Map();
  const add = (w, c) => { w = w.toLowerCase(); if (!INDEX.has(w)) INDEX.set(w, new Set()); INDEX.get(w).add(c); };
  Object.keys(N.CULTURES).forEach(c => {
    const R = N.CULTURES[c];
    Object.values(R.lists || {}).forEach(Lst => (Lst || []).forEach(e => {
      const f = Array.isArray(e) ? e[0] : e;
      const forms = Array.isArray(f) ? f : [f];
      forms.forEach(s => { if (typeof s !== 'string') return; add(s, c); (s.match(WORD) || []).forEach(p => add(p, c)); });
    }));
  });
  return INDEX;
}

/* the cultures a file's path suggests, the deepest folder first */
function pathCultures(rel) {
  const N = names(), out = [];
  rel.split('/').slice(0, -1).reverse().forEach(seg => {
    const c = N.forCulture(seg.toLowerCase()); if (c && out.indexOf(c) < 0) out.push(c);
  });
  return out;
}

/* a record's typed form, part by part: a hyphen's plain-ASCII part is English (Veḷḷai-White), not a page spelling, so its t and d
   are not the dental ones and it stays as written */
function typedParts(word, rec) {
  return word.split('-').map(p => (/[^\x00-\x7f]/.test(p) ? names().typed(p, rec) : p)).join('-');
}

/* the proposal for one word: {form, culture, how} or {uncovered: [letters]}. near: cultures the words beside it resolved to
   ({line: [...], file: [...]}, most votes first). A word with vowel marks only changes only when a record's list spells it and
   that record maps plain letters (the dental t d of Xanadui, Jamṭōkku, Glazier: Tirī > Thirī), how 'dental'. */
function propose(word, rel, near) {
  const N = names(), TB = tables(), sp = specials(word);
  const byWord = [...(index().get(word.toLowerCase()) || [])];
  if (!sp.length) {
    for (const c of byWord) {
      const f = typedParts(word, N.CULTURES[c]);
      if (f !== word) return { form: f, culture: c, how: 'dental' };
    }
    return { form: word, culture: byWord[0] || null, how: 'plain' };
  }
  if (NOTNAME.has(word.toLowerCase().replace(/['’]s$|-(like|drying)$/, '')) || IPA.test(word) || [...word].length === 1) return { notname: true, form: word };
  const covers = c => sp.every(ch => TB.cov[c] && TB.cov[c].has(ch));
  const byPath = rel ? pathCultures(rel) : [];
  near = near || {};
  for (const [how, list] of [['list', byWord], ['line', near.line || []], ['file', near.file || []], ['path', byPath]]) {
    const c = list.find(covers);
    if (c) return { form: typedParts(word, N.CULTURES[c]), culture: c, how };
  }
  const only = Object.keys(TB.cov).filter(covers);
  if (only.length === 1) return { form: typedParts(word, N.CULTURES[only[0]]), culture: only[0], how: 'letters' };
  const miss = sp.filter(ch => !Object.keys(TB.union).some(k => k.indexOf(ch) >= 0));
  if (miss.length) return { uncovered: miss, culture: byWord[0] || byPath[0] || null };
  return { form: N.typed(word, { typed: TB.union }), culture: byWord[0] || byPath[0] || null, how: 'union' };
}

/* ---------- the files ---------- */
const SKIP_DIR = /(^|\/)(dist|archive|shots|node_modules|\.git)\//;
const SKIP = [/^host\/(\w*menagerie|site)\//i, /\.min\.js$/, /(^|\/)\.syntax[^/]*\.js$/, /\.origin\.html$/, /(^|\/)three(\.module)?\.js$/];
const TEXT = { '.js': 'c', '.mjs': 'c', '.gdshader': 'c', '.gdshaderinc': 'c', '.css': 'c', '.cs': 'c',
  '.gd': 'h', '.py': 'h', '.pyw': 'h', '.toml': 'h', '.yml': 'h', '.yaml': 'h', '.cfg': 'h', '.sh': 'h',
  '.json': 'j', '.tscn': 'j', '.tres': 'j', '.tsv': 'd', '.csv': 'd', '.html': 'd', '.svg': 'd', '.md': 'm', '.txt': 'm' };
/* files the running sessions own (2026-12-03): their hits are listed for them, never applied here */
const OWNERS = [
  [/^godot\/data\/xanadu-sphere\/towns\.json$/, 'xs01-terrain'], [/^openworld\/xanadu-sphere\//, 'xs01-terrain'],
  [/^settlements\/xanadu-lake\/tools\/export_godot_lake_towns\.js$/, 'xs01-terrain'],   /* it writes 01's towns.json */
  [/^godot\/xsphere\//, 'xs06-game-mode'], [/^godot\/krator\/game_mode\.gd$/, 'xs06-game-mode'],
  [/^core\/simulation\//, 'sim-master'], [/^core\/audio\//, 'audio-design'],
  /* not a session, but one shared build whose edits go through its own queue (the scale model's edit queue): listed, not applied */
  [/^tools\/scale-model\//, 'scale-model']];
const CANON = [/^core\/names\//, /^tools\/names\//, /^godot\/tests\/names\//, /(^|\/)knames[^/]*$/, /^lore\//, /(^|\/)LORE[^/]*\.md$/, /(^|\/)PROPOSAL-NAMES\.md$/, /(^|\/)NAMES-SAMPLES\.md$/,
  /(^|\/)[^/]*tongue[^/]*$/i];
/* tooling and logs that read as docs: a test fixture (an encoding lint's Hawaiian), texture prompts, the index, a measure log */
const DOCS = [/^tools\/(tests|textures)\//, /^tools\/make_index\.py$/, /MEASURE[^/]*\.json$/];
const GEN = [/^godot\/data\//, /^openworld\/[^/]+\/data\//, /(^|\/)golden[^/]*\.json$/, /\.report\.json$/, /^gallery\/krator-globe\/globe_data\.json$/];

function owner(rel) { const o = OWNERS.find(([re]) => re.test(rel)); return o ? o[1] : null; }

function listFiles(args) {
  let files;
  if (args.length) {
    files = [];
    const walk = p => { const st = fs.statSync(path.join(ROOT, p)); if (st.isDirectory()) fs.readdirSync(path.join(ROOT, p)).forEach(f => walk(p + '/' + f)); else files.push(p); };
    args.forEach(a => walk(path.relative(ROOT, path.resolve(a)).split(path.sep).join('/')));
  } else files = cp.execSync('git ls-files', { cwd: ROOT, maxBuffer: 1 << 28, encoding: 'utf8' }).split('\n').filter(Boolean);
  return files.filter(f => {
    const ext = path.extname(f).toLowerCase();
    if (!TEXT[ext] || SKIP_DIR.test(f) || SKIP.some(re => re.test(f))) return false;
    if (ext === '.html' && !/(^|\/)(src|targets|lore)\//.test(f)) return false;   /* built pages; a source's templates only */
    return true;
  });
}

/* a mask over the text: S string, D docstring, C comment, ' ' code (kind c: line and block comments; kind h: #; kind d, m: all text) */
function mask(text, kind) {
  if (kind === 'd') return null;
  if (kind === 'm') return null;
  const out = new Array(text.length); let i = 0, st = ' ', q = '';
  while (i < text.length) {
    const ch = text[i], two = text.substr(i, 2), three = text.substr(i, 3);
    if (st === ' ') {
      if (kind === 'c' && two === '//') { st = 'L'; }
      else if (kind === 'c' && two === '/*') { st = 'B'; out[i] = out[i + 1] = 'C'; i += 2; continue; }
      else if (kind === 'h' && ch === '#') { st = 'L'; }
      else if (kind === 'h' && (three === '"""' || three === "'''")) { st = 'T'; q = three; out[i] = out[i + 1] = out[i + 2] = 'D'; i += 3; continue; }
      else if (ch === '"' || (ch === "'" && kind !== 'j') || (kind === 'c' && ch === '`')) { st = 'Q'; q = ch; out[i++] = 'S'; continue; }
      out[i++] = st === 'L' ? 'C' : ' '; continue;
    }
    if (st === 'L') { out[i] = 'C'; if (ch === '\n') st = ' '; i++; continue; }
    if (st === 'B') { out[i] = 'C'; if (two === '*/') { out[i + 1] = 'C'; i += 2; st = ' '; continue; } i++; continue; }
    if (st === 'T') { out[i] = 'D'; if (three === q) { out[i + 1] = out[i + 2] = 'D'; i += 3; st = ' '; continue; } i++; continue; }
    if (st === 'Q') {
      out[i] = 'S';
      if (ch === '\\') { out[i + 1] = 'S'; i += 2; continue; }
      if (ch === q || (ch === '\n' && q !== '`')) st = ' ';
      i++; continue;
    }
  }
  return out;
}

/* the key a string value sits under, and whether the string is itself a key: col..end is the word; the string around it is
   found on the mask (M, at: the word's offset in the text, ls: the line's), its quotes taken as the edges */
function keyOf(line, col, end, M, at, ls) {
  let quote = null;
  if (M) {
    let a = col, b = end;
    while (a > 0 && M[ls + a - 1] === 'S') a--;
    while (b < line.length && M[ls + b] === 'S') b++;
    col = a; end = b; quote = line.charAt(a) || null;   /* the mask marks the opening quote S too */
  }
  const before = line.slice(0, col), after = line.slice(end);
  const m = /(["']?)([A-Za-z_$][\w$]*)\1\s*[:=]\s*\[?\s*["'`]?$/.exec(before);
  const isKey = /^["'`]?\s*:(?!:)/.test(after) && !/[?]\s*["'`]?$/.test(before);
  return { key: m ? m[2] : null, isKey, quote };
}
const IDENT_KEYS = /^(id|ids|key|keys|seed|slug|ref|refs|uid|tid|cid|sid|culture|tongue_id|file|path|src|url|res)$/i;
const DOC_KEYS = /^(note|notes|about|why|comment|_comment|todo|doc|docs|source|sources|desc_dev)$/i;
/* files whose notes a player sees: the lake towns' specs (export_godot_lake_towns.js makes a town's subtitle from the first
   sentence of its notes) */
const SHOWN_NOTES = [/^settlements\/xanadu-lake\/targets\/town\/89zl-xl-specs\.js$/];

function scanText(rel, text) {
  const ext = path.extname(rel).toLowerCase(), kind = TEXT[ext] || 'm', M = mask(text, kind);
  const head = text.slice(0, 600);
  const isCanon = CANON.some(re => re.test(rel)), isGen = !isCanon && (GEN.some(re => re.test(rel)) || /do not edit|DO NOT EDIT|auto-?generated/.test(head));
  const own = owner(rel), hits = [];
  /* pass 1: every marked word, and the cultures the words a record's list spells vote for, by line and by file */
  const lines = text.split('\n'), found = [], vLine = {}, vFile = {};
  let off = 0;
  lines.forEach((line, li) => {
    if (marked(line)) {
      let m; WORD.lastIndex = 0;
      while ((m = WORD.exec(line))) {
        if (!marked(m[0])) continue;
        found.push({ w: m[0], li, col: m.index, at: off + m.index, ls: off });
        if (!specials(m[0]).length) continue;
        (index().get(m[0].toLowerCase()) || []).forEach(c => {
          (vLine[li] = vLine[li] || {})[c] = (vLine[li][c] || 0) + 1; vFile[c] = (vFile[c] || 0) + 1;
        });
      }
    }
    off += line.length + 1;
  });
  const rank = v => Object.keys(v || {}).sort((a, b) => v[b] - v[a]);
  const fileRank = rank(vFile);
  /* pass 2: each word's proposal and group */
  found.forEach(({ w, li, col, at, ls }) => {
    const line = lines[li], sp = specials(w);
    const ctx = M ? (M[at] || ' ') : (kind === 'm' ? 'T' : 'S');
    let group;
    if (isCanon) group = 'c'; else if (isGen) group = 'g';
    else if (kind === 'm' || ctx === 'C' || ctx === 'D' || DOCS.some(re => re.test(rel))) group = 'b';
    else group = 'a';
    const h = { file: rel, line: li + 1, col: col + 1, word: w, group, ctx };
    const p = propose(w, rel, { line: rank(vLine[li]), file: fileRank });
    if (!sp.length && p.how !== 'dental') { h.marksOnly = true; hits.push(h); return; }
    if (p.notname) { h.hold = 'notname'; h.proposed = w; }
    else if (p.uncovered) { h.uncovered = p.uncovered; h.culture = p.culture; h.hold = 'uncovered'; }
    else { h.proposed = p.form; h.culture = p.culture; h.how = p.how; }
    if (own) h.owner = own;
    if (group === 'a') {
      const k = keyOf(line, col, col + w.length, M, at, ls);
      if (k.key && DOC_KEYS.test(k.key) && !SHOWN_NOTES.some(re => re.test(rel))) h.group = 'b';
      h.key = k.key || (k.isKey ? '(object key)' : null);
      if (k.quote && /['"]/.test(k.quote)) h.quote = k.quote;
      if (h.group === 'a' && !h.hold) {
        if (own) h.hold = 'owner:' + own;
        else if (ctx === ' ' && kind !== 'd') h.hold = 'code';
        else if (k.isKey || (k.key && IDENT_KEYS.test(k.key))) h.hold = 'ident';
        else h.apply = true;
      }
    }
    hits.push(h);
  });
  return hits;
}
function scan(args) {
  const files = listFiles(args || []), hits = [];
  files.forEach(rel => {
    const full = path.join(ROOT, rel);
    let st; try { st = fs.statSync(full); } catch (e) { return; }
    if (st.size > 4 << 20) return;
    const buf = fs.readFileSync(full);
    if (buf.slice(0, 40).toString('latin1').indexOf('version https://git-lfs') === 0) return;   /* an LFS pointer */
    if (buf.indexOf(0) >= 0) return;   /* binary */
    const text = buf.toString('utf8');
    if (!marked(text)) return;
    scanText(rel, text).forEach(h => hits.push(h));
  });
  /* linked: a word applied in one place that is an id or key, or in a generated or owned file, elsewhere */
  const lockedWords = new Set(hits.filter(h => h.hold === 'ident' || h.hold === 'code').map(h => h.word));
  hits.forEach(h => { if (h.apply && lockedWords.has(h.word)) { h.apply = false; h.hold = 'linked'; } });
  return { files: files.length, hits };
}

/* ---------- the report ---------- */
function report(R) {
  const H = R.hits.filter(h => !h.marksOnly), out = [];
  const count = f => H.filter(f).length;
  const G = { a: 'player-facing (a)', b: 'docs and plans (b)', c: 'canon spelling (c)', g: 'generated output (g)' };
  out.push('# core/names audit: special letters written raw (' + new Date().toISOString().slice(0, 10) + ')', '');
  out.push('`node core/names/audit.js --out <dir>`. Typed spelling: special consonants and letters as their culture\'s digraph, vowel marks kept',
    '(PROPOSAL-NAMES.md section 4.5). Scanned ' + R.files + ' text files.', '');
  out.push('| Group | Hits | Words | Files |', '|---|---|---|---|');
  Object.keys(G).forEach(g => {
    const X = H.filter(h => h.group === g);
    out.push('| ' + G[g] + ' | ' + X.length + ' | ' + new Set(X.map(h => h.word)).size + ' | ' + new Set(X.map(h => h.file)).size + ' |');
  });
  const mk = R.hits.filter(h => h.marksOnly);
  out.push('| vowel marks only (stay, not changed) | ' + mk.length + ' | ' + new Set(mk.map(h => h.word)).size + ' | ' + new Set(mk.map(h => h.file)).size + ' |', '');
  const A = H.filter(h => h.group === 'a');
  out.push('Group (a): ' + count(h => h.group === 'a' && h.apply) + ' to apply in ' + new Set(A.filter(h => h.apply).map(h => h.file)).size + ' files; held: ' +
    Object.entries(A.filter(h => h.hold).reduce((o, h) => { const k = h.hold.replace(/:.*/, ''); o[k] = (o[k] || 0) + 1; return o; }, {})).map(e => e[0] + ' ' + e[1]).join(', '), '');
  const tbl = (X, title) => {
    if (!X.length) return;
    out.push('## ' + title + ' (' + X.length + ')', '', '| File:line | Word | Culture | Proposed | How / hold |', '|---|---|---|---|---|');
    X.forEach(h => out.push('| ' + h.file + ':' + h.line + ' | ' + h.word + ' | ' + (h.culture || '?') + ' | ' + (h.proposed || '-') + ' | ' +
      [h.how, h.hold, h.key ? 'key ' + h.key : null, h.uncovered ? 'letters ' + h.uncovered.join(' ') : null].filter(Boolean).join(', ') + ' |'));
    out.push('');
  };
  tbl(A.filter(h => h.apply), 'Group (a), to apply');
  const owners = [...new Set(A.filter(h => /^owner/.test(h.hold || '')).map(h => h.hold.slice(6)))];
  owners.forEach(o => tbl(A.filter(h => h.hold === 'owner:' + o), 'Group (a), for ' + o + ' (its file: not applied here)'));
  tbl(A.filter(h => h.hold && !/^owner|uncovered/.test(h.hold)), 'Group (a), held');
  const un = H.filter(h => h.uncovered && h.group !== 'c');
  if (un.length) {
    out.push('## Words the rules do not cover (for the owner) (' + un.length + ' hits)', '', '| Word | Letters | Culture guess | Where (first) | Hits |', '|---|---|---|---|---|');
    const by = {}; un.forEach(h => { (by[h.word] = by[h.word] || []).push(h); });
    Object.keys(by).sort().forEach(w => out.push('| ' + w + ' | ' + by[w][0].uncovered.join(' ') + ' | ' + (by[w][0].culture || '?') + ' | ' + by[w][0].file + ':' + by[w][0].line + ' | ' + by[w].length + ' |'));
    out.push('');
  }
  const words = (g, title) => {
    const X = H.filter(h => h.group === g && !h.uncovered); if (!X.length) return;
    const by = {}; X.forEach(h => { (by[h.word] = by[h.word] || []).push(h); });
    out.push('## ' + title + ': by word (' + X.length + ' hits, ' + Object.keys(by).length + ' words)', '', '| Word | Proposed | Hits | Files |', '|---|---|---|---|');
    Object.keys(by).sort((a, b) => by[b].length - by[a].length || (a < b ? -1 : 1)).forEach(w =>
      out.push('| ' + w + ' | ' + (by[w][0].proposed || '-') + ' | ' + by[w].length + ' | ' + [...new Set(by[w].map(h => h.file))].slice(0, 4).join(', ') + (new Set(by[w].map(h => h.file)).size > 4 ? ' ...' : '') + ' |'));
    out.push('');
  };
  words('b', 'Docs and plans (b)'); words('g', 'Generated output (g)');
  const C = H.filter(h => h.group === 'c');
  out.push('## Canon spelling (c): kept', '', C.length + ' hits in ' + new Set(C.map(h => h.file)).size + ' files (core/names, tools/names, lore/, LORE*.md, the names proposal, tongue pages): never changed.', '');
  return out.join('\n');
}

/* ---------- applying ---------- */
/* allow: owners whose files the owner of the repo has cleared for this run (--allow scale-model); every other owner's file is skipped */
function apply(hitsFile, root, allow) {
  root = root || ROOT; allow = allow || [];
  const R = JSON.parse(fs.readFileSync(hitsFile, 'utf8')), by = {};
  R.hits.filter(h => h.apply && h.group === 'a' && h.proposed && h.proposed !== h.word && !CANON.some(re => re.test(h.file)) &&
      (!owner(h.file) || allow.indexOf(owner(h.file)) >= 0))
    .forEach(h => (by[h.file] = by[h.file] || []).push(h));
  let n = 0;
  Object.keys(by).forEach(rel => {
    const full = path.join(root, rel), lines = fs.readFileSync(full, 'utf8').split('\n');
    by[rel].sort((a, b) => b.line - a.line || b.col - a.col).forEach(h => {
      const s = lines[h.line - 1], i = h.col - 1;
      if (s.substr(i, h.word.length) !== h.word) { console.log('moved, skipped: ' + rel + ':' + h.line + ' ' + h.word); return; }
      /* a digraph apostrophe (Shumari ʾ, Kimr ʼ) inside a string quoted with ' is escaped, or it would close the string */
      const rep = h.quote && h.proposed.indexOf(h.quote) >= 0 ? h.proposed.split(h.quote).join('\\' + h.quote) : h.proposed;
      lines[h.line - 1] = s.slice(0, i) + rep + s.slice(i + h.word.length); n++;
    });
    fs.writeFileSync(full, lines.join('\n'), 'utf8');
  });
  console.log('applied ' + n + ' replacements in ' + Object.keys(by).length + ' files');
  return n;
}

if (require.main === module) {
  const argv = process.argv.slice(2);
  if (argv[0] === '--apply') {
    const ai = argv.indexOf('--allow');
    apply(argv[1], null, ai >= 0 ? argv[ai + 1].split(',') : []); process.exit(0);
  }
  let outDir = null; const oi = argv.indexOf('--out'); if (oi >= 0) { outDir = argv[oi + 1]; argv.splice(oi, 2); }
  const R = scan(argv), md = report(R);
  if (outDir) {
    fs.mkdirSync(outDir, { recursive: true });
    fs.writeFileSync(path.join(outDir, 'names-audit.md'), md + '\n', 'utf8');
    fs.writeFileSync(path.join(outDir, 'names-audit.json'), JSON.stringify(R, null, 0) + '\n', 'utf8');
    console.log('wrote ' + path.join(outDir, 'names-audit.md') + ' and names-audit.json');
  }
  console.log(md.split('\n').slice(0, 14).join('\n'));
}
module.exports = { special, specials, propose, tables, mask, scanText, scan, report, apply, pathCultures };
