// node core/hazard/test-hazard-ancient.js — the Ancient ruins' made traps (25-core-hazard-ancient.js); each check with a negative.
'use strict';
const fs = require('fs'), path = require('path');
const T = require('../../tools/ktest.js')(__filename);
const C = p => path.join(__dirname, '..', p);
require(C('rand/08-core-rand.js'));
const KT = require(C('tags/50-core-tags.js')); require(C('tags/52-core-tags-vocab.js'));
eval(fs.readFileSync(C('biome/37-core-traps.js'), 'utf8'));
eval(fs.readFileSync(path.join(__dirname, '20-core-hazard.js'), 'utf8'));
const H = globalThis.KHAZ;
const NAMES = ['sentry', 'blastDoor', 'fanDraught', 'fanBlades', 'beamWire', 'listenSpike', 'discharge', 'dust', 'cureLamp'];
const none = o => NAMES.every(n => !o[n]);
T.neg('without the opt-in fragment KHAZ has none of the presets', none, { sentry: () => 0 }, H);
const V0 = JSON.stringify(KT.VOCAB.hazardKinds);
eval(fs.readFileSync(path.join(__dirname, '25-core-hazard-ancient.js'), 'utf8'));
T.ok('with it KHAZ has every preset', NAMES.every(n => typeof H[n] === 'function'), NAMES.filter(n => typeof H[n] !== 'function'));
T.ok('the fragment edits no vocabulary', JSON.stringify(KT.VOCAB.hazardKinds) === V0);

const R = KT.create({ build: 'ancient-traps' });
const add = (name, hz, at) => R.add({ 'class': 'feature', kind: 'trap', name, at: at || [0, 0, 0], tags: { hazard: hz } });

// sentry: a near-triggered trap on a sweep cycle with a tell
const sg = add('Sentry', H.sentry({ reach: 30, period: 12, warn: 1.5, on: 2, offset: 0 }));
const hs = H.of(sg);
T.ok('a sentry is a trap with a near trigger and a red lamp tell', hs.kind === 'trap' && hs.trigger.by === 'near' && hs.tell.fx === 'lamp', hs);
const ss = [0, 0.5, 1.6, 2.5, 8].map(t => H.state(sg, t));
T.ok('it warns before it fires, and is idle later in its period', ss[1].state === 'warn' && ss.some(s => s.k === 1) && ss[4].k === 0, ss);
T.neg('a sentry with no warn is refused as a tell-less gun (the audit\'s rule: warn > 0)', h => h.cycle.warn > 0,
  H.sentry({ warn: 0 }), H.sentry({}));

// blast door: a crush on a cycle
const bd = add('Blast door', H.blastDoor({ period: 90, warn: 3, on: 2, offset: 0 }));
T.ok('a blast door is a crush with the klaxon', H.of(bd).kind === 'crush' && H.of(bd).tell.sound === 'klaxon');
T.neg('a blast door\'s cycle longer than its period is refused', o => { try { H.blastDoor(o); return true; } catch (e) { return false; } },
  { period: 3, warn: 3, on: 2 }, { period: 90 });

// fan: a grab that pulls on its cycle; the blades a crush
const fd = add('Fan draught', H.fanDraught({ pull: 3.5, period: 240, warn: 10, ramp: 15, on: 60, offset: 0 }));
const hf = H.of(fd);
T.ok('the draught pulls toward the fan', hf.kind === 'grab' && hf.move && hf.move.pull === 3.5, hf.move);
const sf = [5, 40, 200].map(t => H.state(fd, t));
T.ok('it warns, holds, and goes quiet', sf[0].state === 'warn' && sf[1].k === 1 && sf[2].k === 0, sf);
T.ok('the blades are a crush on the same cycle', H.fanBlades({}).kind === 'crush' && H.fanBlades({}).cycle.period === hf.cycle.period);

// beam: armed while whole, tripped when broken, the gate named
const bw = add('Beam', H.beamWire({ id: 'nowt.beam.1', gate: 'nowt.shutter.1', len: 5 }));
T.ok('a beam is a trap on the beam trigger that names its gate', H.of(bw).trigger.by === 'beam' && bw.tags.hazard.beam.gate === 'nowt.shutter.1');
T.ok('whole by default: armed, harmless', H.state(bw, 0).state === 'armed' && H.state(bw, 0).k === 0, H.state(bw, 0));
H.setBeam('nowt.beam.1', false);
T.ok('broken: tripped, k 1', H.state(bw, 0).state === 'tripped' && H.state(bw, 0).k === 1, H.state(bw, 0));
H.setBeam('nowt.beam.1', true);
T.neg('a beam without an id is refused', o => { try { H.beamWire(o); return true; } catch (e) { return false; } }, {}, { id: 'b' });

// listening spike: harms nobody, calls the guardians
const ls = H.listenSpike({ calls: ['kennels.st.1', 'kennels.st.2'] });
T.ok('a listening spike has danger 0 and a list of whom it calls', ls.danger === 0 && ls.calls.length === 2, ls);
T.neg('a spike calls someone (an empty calls list is a spike that does nothing)', h => h.calls.length > 0,
  H.listenSpike({}), ls);

// cradle discharge: weight-triggered at a person's mass
const dc = H.discharge({ mass: 40 });
T.ok('a cradle discharges on weight: a shock and a paralysis', dc.trigger.by === 'weight' && dc.trigger.mass === 40 && dc.effects.length === 2, dc);

// dust soaks; the lamp radiates
T.ok('dust soaks (harmless in passing)', H.dust({}).soak && H.dust({}).soak.full === 300);
T.ok('a curing lamp radiates heat', H.cureLamp({}).radiant && H.cureLamp({}).kind === 'heat');
T.done();
