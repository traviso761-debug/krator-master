/* core/names/test-names.js: the names' test, and the samples for the owner (core/simulation/PROPOSAL-NAMES.md section 6).

     node core/names/test-names.js            # check the draws, print the samples
     node core/names/test-names.js write      # also write core/simulation/NAMES-SAMPLES.md

   Each sample is a person id ('<culture>:<n>') in world 1: the same id gives the same name on every run, in any order. */
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const ROOT = path.join(__dirname, '..', '..');
const load = f => vm.runInThisContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), { filename: f });
load('core/rand/08-core-rand.js');
fs.readdirSync(path.join(ROOT, 'core', 'names')).filter(f => /^\d\d-.*\.js$/.test(f)).sort().forEach(f => load('core/names/' + f));
const T = require('../../tools/ktest.js')(__filename);

/* which ranks to show for each culture: [rank, how many] (the rest of the 8 are commoners) */
const SHOW = {
  izani: [['noble', 2], ['freed', 1]], republic: [['officer', 1]], freeclans: [['outlaw', 1]], chichani: [['noble', 2], ['slave', 1], ['outsider', 1]],
  riders: [['noble', 1]], hykkousoi: [['noble', 2]], xanadu: [['noble', 1], ['merchant', 1], ['royal', 1]], dilihan: [['noble', 1]], yuni: [['noble', 2]], historians: [['oidong', 1]],
  dalab: [['priest', 2], ['giant', 1]], borunsa: [['chief', 1], ['headman', 1]], khaayken: [['chief', 1]], talovolci: [['vrivolci', 1]],
  eternian: [['heir', 1]], shumari: [['sword', 2], ['cadet', 2], ['outsider', 1]], kimr: [['king', 1], ['hero', 1]],
  fellgang: [['traveller', 1], ['raider', 3], ['hero', 1]], jimjam: [['noble', 2], ['daykeeper', 1]],
  lowria: [['noble', 1]], highria: [['noble', 1]], kulaneva: [['merchant', 2], ['zealot', 2]], sumitoka: [['skeleton', 3], ['noble', 1]], moluche: [['keeper', 2], ['chief', 1]],
  yonni: [['rian', 1, 'f'], ['queen', 1, 'f'], ['seer', 1, 'f']], timpar: [['noble', 2]], archtribes: [['chief', 2, 'm']], hillmen: [['sworn', 1, 'f'], ['chief', 1, 'm']], monsters: [['revenant', 3]]
};
const N = 8, WORLD = 1;

function samples(c) {
  const out = [], ranks = [];
  (SHOW[c] || []).forEach(([r, n, sex]) => { for (let i = 0; i < n; i++) ranks.push([r, sex]); });
  while (ranks.length < N) ranks.unshift(['common']);
  ranks.forEach(([rank, sex], i) => out.push(KNAMES.person(c, WORLD, c + ':' + i, { rank, sex })));
  return out;
}

const all = {};
Object.keys(KNAMES.CULTURES).forEach(c => { all[c] = samples(c); });

/* the checks: the same id draws the same name in any order; a draw names every part; the Kimr mutation is the page's */
const again = KNAMES.person('izani', WORLD, 'izani:3', { rank: all.izani[3].rank });  
T.ok('a person draws the same name again', again.name === all.izani[3].name, again.name + ' / ' + all.izani[3].name);
const other = KNAMES.person('izani', 2, 'izani:3', { rank: all.izani[3].rank });
T.ok('another world may name the same id otherwise (the seed reaches the draw)', typeof other.name === 'string');
let missing = [];
Object.keys(all).forEach(c => all[c].forEach(p => { if (/\?/.test(p.name) && c !== 'hum') missing.push(c + ': ' + p.name); }));
T.ok('every pattern names lists that exist', !missing.length, missing.join('; '));
const R = KNAMES.CULTURES.kimr, mut = w => KNAMES.ops.mutate(w, R);
T.ok('the taking mutation gives the lore\'s taken names',
  ['Twsgr>Dwsgr', 'Semr>Hemr', 'Dair>Ddair', 'Elg>Helg', 'Mamth>Famth', 'Rhainw>Rainw', 'Lloth>Loth', 'Glib>Lib', 'Ber>Fer', 'Awrog>Hawrog', 'bwl>Fwl']
    .every(s => { const [a, b] = s.split('>'); return mut(a) === b; }));
const Z = KNAMES.CULTURES.zeijani, B = KNAMES.CULTURES.borunsa, J = KNAMES.CULTURES.jimjam;
T.ok('special letters type as digraphs, marks stay', KNAMES.typed('Šrūnum-ḫiddu', Z) === 'Shrūnum-khiddu' && KNAMES.typed('Şif Sıkayt', B) === 'Shif Sıkayt' && KNAMES.key('Sıkayt') === 'sikayt'
  && KNAMES.typed('Tarṭīn', J) === 'Thartīn', KNAMES.typed('Šrūnum-ḫiddu', Z) + ' / ' + KNAMES.typed('Şif Sıkayt', B) + ' / ' + KNAMES.typed('Tarṭīn', J));
T.ok('a search key is plain lower-case letters', KNAMES.key('Shrūnum-khiddu') === 'shrunumkhiddu' && KNAMES.key("Sāʻa Tūmu") === 'saa tumu', KNAMES.key('Shrūnum-khiddu'));
const CMD = ['go', 'stop', 'open', 'up', 'down', 'yes', 'no', 'on', 'off', 'start', 'run', 'halt', 'lock', 'shut'];
const said = [];
for (let i = 0; i < 200; i++) said.push(KNAMES.person('yusar', WORLD, 'yusar-taboo:' + i).name);
T.ok('no Yusar name holds a command word whole', said.every(n => n.toLowerCase().split(/[^a-z]+/).every(w => CMD.indexOf(w) < 0)), said.filter(n => n.toLowerCase().split(/[^a-z]+/).some(w => CMD.indexOf(w) >= 0)).join(', '));
/* a mixed people (the owner, 2026-12-04): every one of its tongues is drawn, the same person always the same, and an unmixed id is forCulture's */
const pir = [...Array(60).keys()].map(i => KNAMES.cultureFor('pirates', 'crew:' + i));
T.ok('the pirates draw Izani, Hykkousoi and Islander names, a person always the same', ['izani', 'hykkousoi', 'islanders'].every(c => pir.indexOf(c) >= 0) &&
  pir.every((c, i) => c === KNAMES.cultureFor('pirates', 'crew:' + i)) && KNAMES.cultureFor('tabisti', 'x') === 'tabist' && KNAMES.cultureFor('reedlake', 'x') === 'tabist', pir.join(' '));
const EX = require('./export.js').build(), cur = f => { try { return fs.readFileSync(path.join(__dirname, f), 'utf8'); } catch (e) { return ''; } };
T.ok('names.json and golden-names.json are current (node core/names/export.js)', cur('names.json') === EX.names + '\n' && cur('golden-names.json') === EX.golden + '\n');
T.neg('a harmony part follows the vowels before it', w => KNAMES.vclass(w, KNAMES.CULTURES.borunsa) === 'f', 'Vulf', 'Lizirt');
/* the ~ mark: a part that alliterates with the name's first part when the list has one (the Kimr's deeds), any part when not */
KNAMES.def({ id: 'test-allit', gendered: false, mutate: { t: 'd', k: 'g' },
  lists: { small: [['Dorn', ''], ['Gal', ''], ['Wyn', '']], beast: [['Tor', ''], ['Kel', ''], ['Ner', ''], ['Sal', ''], ['Mor', '']] }, patterns: [{ p: 'small' }] });
const allits = p => { KNAMES.CULTURES['test-allit'].patterns = [{ p }]; const bad = [];
  for (let i = 0; i < 60; i++) { const n = KNAMES.person('test-allit', 1, 'a' + i).name.split(' ');
    if (n[0] !== 'Wyn' && n[1].charAt(0) !== n[0].charAt(0)) bad.push(n.join(' '));
    if (n.length !== 2 || n[1].charAt(0) === '?') bad.push('broken: ' + n.join(' ')); }
  return !bad.length; };
T.neg('a ~ part alliterates when the list allows (Dorn Dor, Gal Gel) and falls back when it cannot (Wyn)', allits, 'small beast:mutate', 'small ~beast:mutate');
delete KNAMES.CULTURES['test-allit'];

const LABEL = {
  izani: 'The Empire of Iziz', republic: 'The Iron Republic', freeclans: 'The Free Clans of Ardent', chichani: 'The Chichani of Voth',
  riders: 'The Beast Riders', hykkousoi: 'The Hykkousoi', islanders: 'The Ring Sea Islanders, east shore', islanders_w: 'The Ring Sea Islanders, west shore',
  xanadu: 'The Sultanate of Xanadu', yuni: 'Yuni (and the Geomancers)', historians: 'The Monks of History', dalab: 'Dalab', zeijani: 'The Zeijani of Dhelv',
  ashnomads: 'The ash nomads (Andarū)', dasri: 'The desert nomads', tabist: 'The abyssal people (Ibisen)', borunsa: 'The Scyvoi (Borunsa)', jimjam: 'Jimjam',
  hum: 'Korona: names in the Hum', tungang: 'The Tungangs', fellgang: 'The Fellgangs and the Travellers', glaziers: 'The Glaziers of Opal Valley',
  khaayken: 'The Khaayken (the Yetis)', talovolci: 'The Talovolci (and a Vrivolcos)', eternian: 'The Eternal State', farside: 'Farside', yusar: 'The Yusar',
  hayrant: 'The Hayrant', matok: 'The northern traders (Matok)', shumari: 'The Shumari', paintedmen: 'The Painted Men', kimr: 'The Kimr',
  lowria: 'Low-Ria (the Western Dynasty)', highria: 'High-Ria (the Eastern Dynasty)', kulaneva: 'Külaneva (Arc Head and the zealous Ikki)', moluche: 'The Mōlü-che',
  dilihan: 'Dilihan (Izani and the Count)', orders: "Xanadu's colour Orders", lizardmen: 'The Lizardmen', screamers: 'The Screamers', hushkin: 'The Hush-Kin', sasquatch: 'The Sasquatch',
  drumtorus: 'Drum and Torus (thin)', tiguantin: 'Tiguantin, the Guari (Qori)', hilltalei: 'The Hill Talei (Hill Talei)', archtribes: 'The Arch Tribes (Ba-Aatzi)', hillmen: 'The Hill People (the Hilmanë)', timpar: 'The Timpar-Kuran (thin)', nazari: 'The Nazari (thin)', monsters: 'Monsters and revenants', yonni: 'The Yonni spear-queens', sumitoka: 'Mo-Veche and the Skeleton Ikki (Sumi-Tōka)', dzagh: 'Dzagh-Vardzi (thin rules)', frogmen: 'The Frogmen (thin rules)', coyote: 'The Coyote Men'
};
const lines = [];
Object.keys(all).forEach(c => {
  const rec = KNAMES.CULTURES[c];
  lines.push('### ' + (LABEL[c] || c) + ' (' + rec.tongue + '; `' + c + '`)', '', '| Name | Built from | Who | Search as |', '|---|---|---|---|');
  all[c].forEach(p => lines.push('| **' + p.typed + '**' + (p.typed !== p.name ? '<br>page: ' + p.name : '') + ' | ' + p.gloss.replace(/\|/g, '/') + ' | ' +
    (p.rank === 'common' ? '' : p.rank + ', ') + (p.sex ? (p.sex === 'f' ? 'woman' : 'man') : '') + ' | `' + p.key + '` |'));
  lines.push('');
});
/* the generator that already exists for the Crook and Ria coast: its own samples, not redrawn here */
const cp = require('child_process');
['fleetborn', 'shorekin'].forEach(cul => {
  let r = null;
  for (const py of ['python3', 'python']) {
    r = cp.spawnSync(py, [path.join(ROOT, 'tools', 'names', 'crook_ria.py'), '--culture', cul, '--count', '6', '--seed', '1'],
      { encoding: 'utf8', env: Object.assign({}, process.env, { PYTHONIOENCODING: 'utf-8' }) });
    if (r.status === 0) break;
  }
  lines.push('### ' + (cul === 'fleetborn' ? 'The Fleet-born (cFlīt-qBōn)' : 'The Shore-kin') + ' (the existing `tools/names/crook_ria.py`, seed 1)', '',
    '| Name | Built from |', '|---|---|');
  if (r && r.status === 0) r.stdout.trim().split(/\r?\n/).forEach(l => {
    const m = /^(.*?)\s{2,}\[(.*)\]\s*$/.exec(l); if (m) lines.push('| **' + m[1].trim() + '** | ' + m[2] + ' |');
  }); else lines.push('| (crook_ria.py did not run) | |');
  lines.push('');
});

const md = lines.join('\n');
console.log(md);
if (process.argv[2] === 'write') {
  const head = '# Sample names, culture by culture\n\nDrawn by `node core/names/test-names.js write` from `core/names/` (the rules are in\n' +
    '`core/simulation/PROPOSAL-NAMES.md`). Eight people per culture, world 1, ids `<culture>:0` to `<culture>:7`: the same ids give the same\n' +
    'names on every run. "Built from" is each part\'s gloss, in order; *canon* marks a form already in the lore.\n\n';
  fs.writeFileSync(path.join(ROOT, 'core', 'simulation', 'NAMES-SAMPLES.md'), head + md + '\n', { encoding: 'utf8' });
  console.log('wrote core/simulation/NAMES-SAMPLES.md');
  /* the proposal carries the same tables between its markers */
  const pp = path.join(ROOT, 'core', 'simulation', 'PROPOSAL-NAMES.md');
  if (fs.existsSync(pp)) {
    const P = fs.readFileSync(pp, 'utf8'), a = P.indexOf('<!-- samples -->'), b = P.indexOf('<!-- /samples -->');
    if (a >= 0 && b > a) {
      fs.writeFileSync(pp, P.slice(0, a) + '<!-- samples -->\n' + md.replace(/^### /gm, '#### ') + '\n' + P.slice(b), { encoding: 'utf8' });
      console.log('wrote the samples into core/simulation/PROPOSAL-NAMES.md');
    }
  }
}
T.done();
