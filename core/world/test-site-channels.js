// node core/world/test-site-channels.js: the streams a site's design takes in (48s-world-sites.js channels(), channelAt, check;
// the owner, 2026-12-01: "we should be able to have streams on sites if they are integrated into the design"). A synthetic
// world: a brook runs north-south through a town's point. The plan takes it in as a channel walled in stone with a footbridge
// the point stands on; a road of the site crossing it needs its culvert; channelAt finds the point on the footbridge; check()
// fails a road crossing with no culvert, the point in the brook with no footbridge, and a building within the walls. Each
// check is paired with its negative (tools/ktest.js).
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const T = require('../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..');
global.window = global;
/* the world: flat ground at 100 m, a brook along x = 0 (half-width 1 m, its water 100.4 m within it) */
const BROOK = [[0, -800, 99], [0, -300, 98.8], [0, 0, 98.6], [0, 300, 98.4], [0, 800, 98.2]];
let streams = true;
global.WORLD_DATA = { meta: { sites: [{ id: 'stest', name: 'Test', type: 'town', x: 0, z: 0 }] } };
global.WORLD = {
  inside: () => true, H: () => 100, Hland: () => 100, townW: () => 0,
  water: x => (streams && Math.abs(x) < 1 ? 100.4 : -1e9),
  streamsNear: (x, z, r) => (streams && Math.abs(x) <= r ? [{ line: 7, wet: 1, pts: BROOK.map(p => p.slice()) }] : []),
  streamAt: x => (streams && Math.abs(x) < 3 ? { d: Math.abs(x), hw: 1, wet: 1 } : null)
};
for (const f of ['core/rand/08-core-rand.js', 'core/space/20-core-space.js', 'core/hamlet/10-hamlet-wood.js', 'core/hamlet/12-hamlet-gather.js',
  'core/hamlet/14-hamlet-farmland.js', 'core/hamlet/16-hamlet-names.js', 'core/hamlet/18-hamlet-names.js', 'core/hamlet/20-hamlet-cultures.js',
  'core/hamlet/30-hamlet-village.js', 'core/world/48s-world-sites.js'])   /* core/hamlet: its boxes (KHAMLET.rect), as the bake loads it */
  vm.runInThisContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), { filename: path.basename(f) });
const SPEC = { region: 'test', world: 1, sites: { stest: {} } }, KIT = { dims: () => null, programs: () => null };
const copy = Q => JSON.parse(JSON.stringify(Q));

T.ok('a town with no stream in its core is planned with no channels', (() => { streams = false; const Q = KSITES.plan(SPEC, KIT); streams = true; return !('channels' in Q.sites[0]); })(), 'no channels key');
const P = KSITES.plan(SPEC, KIT), C0 = P.sites[0].channels && P.sites[0].channels[0];
T.ok('the brook through the town\'s core is one of its channels, walled in stone, its point on a footbridge',
  !!C0 && P.sites[0].channels.length === 1 && C0.wall === 'stone' && C0.bank > C0.hw && C0.crossings.some(k => k.kind === 'footbridge' && k.at === 'pin'),
  JSON.stringify(P.sites[0].channels));

/* the site as a whole: a village west of the brook and its road across it, 200 m south of the point, on a culvert */
const village = x => ({ id: 'stest/hamlet/a', end: { x: -400, z: 200 }, census: { pop: 20, households: 4 }, lanes: [],
  records: [{ id: 'h1', key: 'k', x, z: -100, ry: 0, w: 6, d: 6, h: 4 }] });
const road = { id: 'stest/road/0', from: 'stest/hamlet/a', to: 'stest', hw: 3, pts: [[-400, 200, 100], [-100, 200, 100], [100, 200, 100], [400, 200, 100]] };
const whole = (o) => { const Q = copy(P), S = Q.sites[0]; S.hamlets = [village(o.house == null ? -60 : o.house)]; S.roads = [copy(road)];
  if (o.culvert !== false) S.channels[0].crossings.push({ kind: 'culvert', x: 0, z: 200, ry: 0, span: C0.crossings[0].span, road: road.id });
  if (o.footbridge === false) S.channels[0].crossings = S.channels[0].crossings.filter(k => k.at !== 'pin');
  return Q; };
const K = KSITES.check(whole({}));
T.ok('the site checks whole: its road crosses on its culvert, its point stands on its footbridge, nothing within the walls',
  K.ok && K.counts.channels === 1 && K.counts.crossings === 2, JSON.stringify(K));
T.neg('a road meeting the channel with no crossing is caught', Q => KSITES.check(Q).ok, whole({ culvert: false }), whole({}));
T.neg('the town\'s point in the brook with no footbridge is caught', Q => KSITES.check(Q).ok, whole({ footbridge: false }), whole({}));
T.neg('a building within the channel\'s walls is caught', Q => KSITES.check(Q).ok, whole({ house: 2.5 }), whole({}));
T.neg('channelAt finds the point on the footbridge only where the design takes the brook in',
  Q => { const c = KSITES.channelAt(Q, 0, 0); return !!(c && c.crossing && c.crossing.at === 'pin'); },
  (() => { const Q = copy(P); delete Q.sites[0].channels; return Q; })(), P);
T.done();
