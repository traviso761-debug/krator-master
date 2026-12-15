// node core/hazard/test-hazard-xp.js — the extraplanar sites' hazards (26-core-hazard-xp.js): held time on a wheel, the strike.
// Each check with a negative (tools/ktest.js).
'use strict';
const fs = require('fs'), path = require('path');
const T = require('../../tools/ktest.js')(__filename);
const C = p => path.join(__dirname, '..', p);
require(C('rand/08-core-rand.js'));
require(C('tags/50-core-tags.js')); require(C('tags/52-core-tags-vocab.js'));
for (const f of ['biome/37-core-traps.js', 'hazard/20-core-hazard.js', 'hazard/26-core-hazard-xp.js']) eval(fs.readFileSync(C(f), 'utf8'));
const H = globalThis.KHAZ;
const reg = h => { const R = KTAGS.create({ build: 'test-hazard-xp' }); R.rec = R.add({ 'class': 'feature', kind: 'hazard', key: 'h', at: [0, 0, 0], tags: { hazard: h } }); return R; };

// ---- held time: the wheel's rate sets the tear's time
const held = H.heldTime({ wheel: 'w', r: 40, scale: 1e-5 }), R = reg(held);
H.setWheel('w', 1);
T.ok('wound: the tear runs at about 1/100,000', Math.abs(H.timeScale(0, 0, 0, 0, R) - 1e-5) < 1e-9, H.timeScale(0, 0, 0, 0, R));
T.ok('the field eases to 1 at its edge', H.timeScale(39.9, 0, 0, 0, R) > .9 && H.timeScale(50, 0, 0, 0, R) === 1);
T.ok('it slows toward the tear (20 m slower than 30 m)', H.timeScale(20, 0, 0, 0, R) < H.timeScale(30, 0, 0, 0, R));
H.setWheel('w', .4); const slack = H.timeScale(0, 0, 0, 0, R);
T.ok('slack: the tear runs faster than wound but still slow', slack > 1e-5 && slack <= 1e-3, slack);
T.neg('a stopped wheel lets time run as ours', rate => { H.setWheel('w', rate); return H.timeScale(0, 0, 0, 0, R) === 1; }, 1, 0);
H.setWheel('w', 1);
T.ok('the wheel\'s states', ['wound', 'slack', 'stopped'].join() === [1, .3, 0].map(r => { H.setWheel('w', r); return H.state(R.rec, 0).state; }).join());
H.setWheel('w', 1);
T.neg('heldTime refuses a scale that is not slow', o => { try { H.heldTime(o); return true; } catch (e) { return false; } }, { wheel: 'w', scale: 2 }, { wheel: 'w', scale: 1e-4 });
T.neg('heldTime needs its wheel', o => { try { H.heldTime(o); return true; } catch (e) { return false; } }, {}, { wheel: 'w' });

// ---- the fast room: the same wheel, the other face
const fast = H.fastTime({ wheel: 'w', scale: 60 }), RF = reg(fast);
T.ok('the fast room runs 60 times ours while the wheel turns', Math.abs(H.timeScale(0, 0, 0, 2, RF) - 60) < 1e-9);
T.neg('a stopped wheel stops the fast room too', rate => { H.setWheel('w', rate); return H.timeScale(0, 0, 0, 2, RF) === 1; }, 1, 0);
H.setWheel('w', 1);
T.neg('fastTime refuses a slow scale', o => { try { H.fastTime(o); return true; } catch (e) { return false; } }, { wheel: 'w', scale: .5 }, { wheel: 'w', scale: 30 });

// ---- the strike: a schedule that is a pure function of (seed, t)
const S = H.strike({ seed: 'test', mood: 1 }).strike;
let t = 0, gaps = [];
for (let i = 0; i < 2000; i++) { const a = H.strikeAt(S, t); gaps.push(a.until + a.since); t = a.next + 1e-3; }
T.ok('at mood 1 strikes come 40 to 90 s apart', Math.min(...gaps) >= 40 - 1e-6 && Math.max(...gaps) <= 90 + 1e-6, [Math.min(...gaps), Math.max(...gaps)]);
T.ok('the schedule crosses a day\'s end', (() => { const a = H.strikeAt(S, 86400 + 1); return a.last <= 86401 && a.next > 86401 && a.until + a.since <= 90; })());
T.ok('the same time gives the same strike, asked in any order', JSON.stringify(H.strikeAt(S, 5000)) === JSON.stringify((H.strikeAt(S, 99999), H.strikeAt(S, 5000))));
T.neg('another seed is another storm', s => H.strikeAt(s, 5000).last !== H.strikeAt(S, 5000).last, S, Object.assign({}, S, { seed: 'other' }));
const st = H.strike({ seed: 'test', mood: 1 }), RS = reg(st), a0 = H.strikeAt(st.strike, 10000);
T.ok('the tell comes before the strike (warn 3 s ahead, k 0)', H.state(RS.rec, a0.next - 2).state === 'warn' && H.state(RS.rec, a0.next - 2).k === 0);
T.neg('the strike is on only just after it lands', dt => H.state(RS.rec, a0.next + dt).state === 'on', 5, .2);
let brought = 0; for (let n = 0; n < 1000; n++) if (H.strikeBrings(S, 3, n)) brought++;
T.ok('about one strike in fifty brings something through', brought > 5 && brought < 40, brought);
T.done();
