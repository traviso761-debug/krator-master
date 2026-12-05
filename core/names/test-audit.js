/* core/names/test-audit.js: the audit's rules (core/names/audit.js). node core/names/test-audit.js */
'use strict';
const A = require('./audit.js');
const T = require('../../tools/ktest.js')(__filename);

/* known words map by their records' typed tables; vowel marks stay */
const mist = A.propose('Misṭ-Gārḍan', 'settlements/xanadu/src/x.js');
T.ok('a Xanadui name types its retroflex letters plain, its macrons kept', mist.form === 'Mist-Gārdan' && mist.culture === 'xanadu', JSON.stringify(mist));
const shr = A.propose('Šīru-Yāmu', null, { file: ['shumari'] });
T.ok('a Shumari name types š as sh', shr.form === 'Shīru-Yāmu', JSON.stringify(shr));
T.ok('Boruntun ı stays, ş is sh', A.propose('Şalvarı', null, { file: ['borunsa'] }).form === 'Shalvarı');
T.ok('a page spelling of Jamṭōkku reads its dental t as th (Thirteen)', A.propose('Tarṭīn', null, { file: ['jimjam'] }).form === 'Thartīn');
T.ok('Jamṭōkku ḷḷ is llh, and an English part of a compound keeps its t (the owner, 2026-12-04)',
  A.propose('Veḷḷai-White', null, { file: ['jimjam'] }).form === 'Vellhai-White', A.propose('Veḷḷai-White', null, { file: ['jimjam'] }).form);

/* a word already in digraphs (or with vowel marks only) is left alone; the raw one is not */
const changes = w => { const p = A.propose(w, 'settlements/xanadu/src/x.js'); return !!(p.form && p.form !== w); };
T.neg('a word already typed is left alone', w => !changes(w), 'Grēṭ-Āil', 'Grēt-Āil');
T.ok('vowel marks only: no change', !changes('Külaneva') && !changes('Āil'));

/* letters no record maps are listed for the owner, never guessed; real-world words and notation are not names */
T.neg('a lake town\'s notes are its subtitle, so a player sees them (group a); notes elsewhere are docs (b)',
  rel => (A.scanText(rel, "var S = { notes:'Gārḍan\\'s working cousin.' };").filter(h => h.word === 'Gārḍan')[0] || {}).group === 'a',
  'settlements/xanadu-lake/targets/town/89zl-xl-other.js', 'settlements/xanadu-lake/targets/town/89zl-xl-specs.js');
T.ok('an unmapped letter is listed, not guessed', (A.propose('Aȟota-rin').uncovered || []).indexOf('ȟ') >= 0);
T.ok('an approved letter takes its culture\'s digraph (the owner, 2026-12-05: ṟ > rr)',
  A.propose('Tāmarai-āṟu', null, { file: ['jimjam'] }).form === 'Thāmarai-ārru');
T.ok('a real-world word is not a name', A.propose('façade').notname === true && A.propose('tʃ').notname === true);

/* the groups: a string is player-facing, a comment is docs, the canon files keep their marks, a running session's file is held */
const src = "/* Misṭ-Gārḍan, the tea estate */\nconst S = { name: 'Misṭ-Gārḍan', id: 'Misṭ-Gārḍan' };\n";
const H = A.scanText('settlements/viridian/src/40-v.js', src);
const at = (line, i) => H.filter(h => h.line === line)[i];
T.ok('a comment is docs (b)', at(1, 0).group === 'b');
T.ok('a name value is player-facing and applied', at(2, 0).group === 'a' && at(2, 0).apply === true && at(2, 0).proposed === 'Mist-Gārdan');
T.ok('an id value is held', at(2, 1).hold === 'ident');
T.ok('the canon keeps its marks (c)', A.scanText('lore/LORE.md', 'Misṭ-Gārḍan\n')[0].group === 'c');
T.ok("a running session's file is held for it", /^owner:/.test(A.scanText('godot/xsphere/x.gd', 'var n = "Misṭ-Gārḍan"\n')[0].hold || ''));
const J = A.scanText('openworld/x/sites.json', '{"note": "near Misṭ-Gārḍan", "name": "Misṭ-Gārḍan"}\n');
T.ok('a JSON note is docs, a JSON name is applied', J[0].group === 'b' && J[1].apply === true);
/* a digraph apostrophe in a string quoted with ' is escaped on apply (Shumari ʾAmāru), so the string still parses */
const fs = require('fs'), os = require('os'), path = require('path');
const root = fs.mkdtempSync(path.join(os.tmpdir(), 'kaudit-')), tmpRel = 'settlements/shumar/src/x.js', tmp = path.join(root, tmpRel);
fs.mkdirSync(path.dirname(tmp), { recursive: true });
const quoted = "var n = 'Amaro (ʾAmāru)';\n";
fs.writeFileSync(tmp, quoted, 'utf8');
const Q = A.scanText('settlements/shumar/src/x.js', quoted).map(h => Object.assign(h, { file: tmpRel }));
const hitsFile = path.join(os.tmpdir(), 'audit-test-hits.json');
fs.writeFileSync(hitsFile, JSON.stringify({ hits: Q }), 'utf8');
const log = console.log; console.log = () => {}; A.apply(hitsFile, root); console.log = log;
const after = fs.readFileSync(tmp, 'utf8'); fs.rmSync(root, { recursive: true, force: true }); fs.unlinkSync(hitsFile);
let parses = true; try { new Function(after); } catch (e) { parses = false; }
T.ok("an apostrophe digraph in a '-quoted string is escaped and the line still parses", parses && after.indexOf("\\'Amāru") >= 0, after.trim());
T.done();
