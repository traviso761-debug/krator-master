/* core/names/export.js: the records as data for Godot, and the golden vectors both engines are tested against.

     node core/names/export.js           write core/names/names.json and core/names/golden-names.json
     node core/names/export.js --check   exit 1 if either is behind the fragments (test-names.js runs this check)

   names.json: {cultures: KNAMES.CULTURES, keymap: {letter: its search-key form}, forCulture, forPeople (36-names-for.js)}. The keymap is KNAMES.key's mark stripping done here,
   letter by letter, because GDScript has no Unicode normalisation; knames.gd builds keys from it. */
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const ROOT = path.join(__dirname, '..', '..');
const ctx = {};
function load(f) { vm.runInThisContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), { filename: f }); }

function build() {
  load('core/rand/08-core-rand.js');
  fs.readdirSync(path.join(ROOT, 'core', 'names')).filter(f => /^\d\d-.*\.js$/.test(f)).sort().forEach(f => load('core/names/' + f));
  const C = KNAMES.CULTURES, chars = new Set();
  const walk = v => { if (typeof v === 'string') for (const c of v) chars.add(c); else if (Array.isArray(v)) v.forEach(walk); else if (v && typeof v === 'object') Object.values(v).forEach(walk); };
  walk(C);
  const keymap = {};
  [...chars].sort().forEach(c => {
    if (/[ -~]/.test(c) && c === c.toLowerCase()) return;   /* plain lower-case ASCII: itself */
    const k = c.normalize('NFD').replace(/[̀-ͯ]/g, '').replace(/ł/g, 'l').replace(/ŋ/g, 'ng').replace(/đ/g, 'd').replace(/ı/g, 'i')
      .replace(/[ɓ]/g, 'b').replace(/[ɗ]/g, 'd').replace(/ø/g, 'o').replace(/æ/g, 'ae').toLowerCase();
    keymap[c] = k;
  });
  const names = JSON.stringify({ about: 'core/names records (written by core/names/export.js: do not edit)', cultures: C, keymap, forCulture: KNAMES.FOR_CULTURE, forPeople: KNAMES.FOR_PEOPLE, mix: KNAMES.MIX }, null, 0);
  /* golden: every culture, ten ids, every rank its patterns know, and a case with a set sex and a kin name */
  const cases = [];
  Object.keys(C).sort().forEach(c => {
    const ranks = ['common'].concat([...new Set(C[c].patterns.filter(p => p.rank).map(p => p.rank))]);
    for (let i = 0; i < 10; i++) {
      const opt = { rank: ranks[i % ranks.length] };
      if (i === 7) opt.sex = 'f';
      if (i === 8) opt.kin = { father: 'Peter' };
      const p = KNAMES.person(c, 1 + (i % 3), c + ':' + i, opt);
      cases.push({ culture: c, world: 1 + (i % 3), id: c + ':' + i, opt, expect: { name: p.name, typed: p.typed, key: p.key, gloss: p.gloss, sex: p.sex, given: p.given } });
    }
  });
  /* the culture table: every id it maps, every record id, a suffixed id, a people id, and ids that map to nothing */
  const ids = [...new Set(Object.keys(KNAMES.FOR_CULTURE).concat(Object.keys(C), Object.keys(KNAMES.FOR_PEOPLE),
    ['yuni-court', 'xanadu-row', 'iziz-vernacular', 'highland-', 'post-apoc', 'generic', 'ancient']))].sort();
  const forCulture = ids.map(id => [id, KNAMES.forCulture(id) || '']);
  /* the mixes: each mixed id, twelve people (KNAMES.cultureFor; knames.gd culture_for) */
  const mix = [];
  Object.keys(KNAMES.MIX).sort().forEach(id => { for (let i = 0; i < 12; i++) mix.push([id, 'p' + i, KNAMES.cultureFor(id, 'p' + i)]); });
  const golden = JSON.stringify({ about: 'KNAMES.person vectors (core/names/export.js; knames_test.gd checks them)', cases, forCulture, mix }, null, 1);
  return { names, golden };
}

if (require.main === module) {
  const { names, golden } = build(), pn = path.join(__dirname, 'names.json'), pg = path.join(__dirname, 'golden-names.json');
  if (process.argv.includes('--check')) {
    const ok = fs.existsSync(pn) && fs.readFileSync(pn, 'utf8') === names + '\n' && fs.existsSync(pg) && fs.readFileSync(pg, 'utf8') === golden + '\n';
    console.log(ok ? 'names.json and golden-names.json are current' : 'names.json or golden-names.json is behind: run node core/names/export.js');
    process.exit(ok ? 0 : 1);
  }
  fs.writeFileSync(pn, names + '\n', 'utf8'); fs.writeFileSync(pg, golden + '\n', 'utf8');
  console.log('wrote core/names/names.json (' + names.length + ' bytes) and golden-names.json');
}
module.exports = { build };
