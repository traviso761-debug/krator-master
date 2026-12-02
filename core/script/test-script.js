// node core/script/test-script.js: the Eternian signs as builds take them (core/script/30-script-eternian.js, lifted from the chart).
// The lifted fragment and the outline export are current; every sign has its brush strokes and both readings; every frame frames
// every sign; a board lays its items out in order (a banner down, a lintel across); a number writes its figures; sound-marks parse
// into drawing operations; the outlines are closed polygons inside the cell.
const fs = require('fs'), path = require('path'), cp = require('child_process');
const T = require('../../tools/ktest.js')(__filename);
const E = require('./30-script-eternian.js');
const py = process.env.PYTHON || (process.platform === 'win32' ? 'python' : 'python3');

let lifted = true;
try { cp.execFileSync(py, [path.join(__dirname, 'eternian.py'), '--check'], { stdio: 'pipe' }); } catch (e) { lifted = false; }
T.ok('the lifted fragment is current with the chart (python3 core/script/eternian.py --write)', lifted);
let exported = true;
try { cp.execFileSync(process.execPath, [path.join(__dirname, 'export.js'), '--check'], { stdio: 'pipe' }); } catch (e) { exported = false; }
T.ok('the outline export is current (node core/script/export.js)', exported);

const keys = Object.keys(E.SIGNS), bad = keys.filter(k => !E.BR[k] || !E.SIGNS[k].c || !E.SIGNS[k].k || !E.SIGNS[k].en || !E.SIGNS[k].d);
T.ok('every sign has its icon, its brush strokes and both readings', keys.length >= 80 && !bad.length, keys.length + ' signs' + (bad.length ? '; missing: ' + bad.join(', ') : ''));
const groups = keys.filter(k => !E.SIGNS[k].g);
T.ok('every sign has a group', !groups.length, groups.join(', '));
const fails = [];
Object.keys(E.FRAMES).forEach(f => keys.forEach(k => { const o = E.composeOps(f, k, ''); if (o.length < 2 || o.some(x => !x.d)) fails.push(f + ':' + k); }));
T.ok('every frame frames every sign', !fails.length, fails.slice(0, 5).join(', '));
T.ok('a framed sign reads as a pair', E.reading('house', 'bread')[0] === 'brè-sò' && E.reading('office', 'coin')[1] === 'koine-òfese' && E.reading('no', 'fire')[0] === 'nò fa');

const ban = E.board({ dir: 'v', items: ['house:bread', '~wòke'] }), lin = E.board({ dir: 'h', items: ['house:bed', 'house:bath'] });
T.ok('a banner reads down, a lintel across', ban.h > ban.w && lin.w > lin.h && lin.w > 80, 'banner ' + ban.w + 'x' + ban.h + ', lintel ' + lin.w + 'x' + lin.h);
const ys = ban.ops.map(o => o.tf[1]);
T.ok('a banner keeps its items in order, top to bottom', ys[ys.length - 1] > ys[0]);
const num = E.board({ dir: 'h', items: ['#12'] });
T.neg('a number writes one figure per digit', n => E.board({ dir: 'h', items: ['#' + n] }).ops.length === String(n).length, '1x2', '12');
T.ok('twelve is a one and a two', num.ops.length === 2 && num.w > 50);
const mk = E.marksOps('wòke', 'ink');
T.ok('sound-marks parse into drawing operations', mk.ops.length >= 3 && mk.ops.every(o => o.d && o.tf.length === 3));
const gold = E.board({ dir: 'h', items: ['!gold', 'power', 'home'] });
T.ok('!gold inks the next item only', gold.ops[0].ink === 'gold' && gold.ops[gold.ops.length - 1].ink === 'ink');

const J = JSON.parse(fs.readFileSync(path.join(__dirname, 'eternian-signs.json'), 'utf8'));
let outside = 0, open = 0;
Object.values(J.signs).forEach(s => s.polys.forEach(p => { if (p.length < 3) open++; p.forEach(([x, y]) => { if (x < -4 || x > 44 || y < -4 || y > 44) outside++; }); }));
T.ok('the outlines are polygons inside the cell', Object.keys(J.signs).length === keys.length && !outside && !open, outside + ' points outside, ' + open + ' degenerate');
T.done();
