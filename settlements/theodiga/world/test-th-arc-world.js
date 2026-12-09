/* node settlements/theodiga/world/test-th-arc-world.js: the arcology's inhabited levels at the WORLD's scale (the owner,
   2026-12-08: "full storeys, 0.7 shell"): the one plan (theodiga_blueprint.py --export --scale 0.7, world/43-th-arc-program-s0.7.js)
   planned on kits/ancients-interiors' plates through src/43-th-arc.js, and the bake Godot draws (godot/data/theodiga/theodiga-arc.json,
   bake_arc.py). Each check with a negative (tools/ktest.js): the frame is the world's; every unit is there with its band kept
   (n x pitch = the page's band x 0.7) and its storeys full size; every room inside its unit (the scaled outline); every room but a
   corridor or core has a door; in the bake, every core below a top storey has its flight and the floor above is opened over it
   alone. Run `python settlements/theodiga/world/bake_arc.py` first. */
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const ROOT = path.join(__dirname, '..', '..', '..');
const T = require('../../../tools/ktest.js')(__filename);
global.window = global;
const load = f => vm.runInThisContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), {filename: f});
/* the page's program first, kept aside (its bands), then the world's */
load('settlements/theodiga/src/43-th-arc-program.js');
const PAGE = {}; for (const u of TH_ARC_PROGRAM) PAGE[u.id] = u;
['kits/ancients-interiors/src/10-ai-core.js', 'kits/ancients-interiors/src/35-ai-plates.js',
  'settlements/theodiga/world/43-th-arc-program-s0.7.js', 'settlements/theodiga/src/43-th-arc.js'].forEach(load);
const AI = global.KratorAncientsInteriors;
const S = TH_ARC_FRAME.s;
const U = {}; for (const u of TH_ARC_PROGRAM) U[u.id] = u;
const B = TH_ARC.buildings(AI);
const clone = () => TH_ARC.buildings(AI);
const segD = (p, a, b) => { const dx = b[0] - a[0], dz = b[1] - a[1], l = dx * dx + dz * dz || 1, t = Math.max(0, Math.min(1, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dz) / l)); return Math.hypot(p[0] - a[0] - t * dx, p[1] - a[1] - t * dz); };
const edgeD = (p, P) => { let d = 1e9; for (let i = 0, j = P.length - 1; i < P.length; j = i++) d = Math.min(d, segD(p, P[j], P[i])); return d; };
const inPoly = (p, P) => { let c = false; for (let i = 0, j = P.length - 1; i < P.length; j = i++) { const a = P[i], b = P[j]; if ((a[1] > p[1]) !== (b[1] > p[1]) && p[0] < (b[0] - a[0]) * (p[1] - a[1]) / (b[1] - a[1]) + a[0]) c = !c; } return c; };

T.ok('the frame is the world\'s (0.7: bow 98, half-span 224)', S === 0.7 && Math.abs(TH_ARC_FRAME.bow - 98) < 1e-6 && Math.abs(TH_ARC_FRAME.half - 224) < 1e-6 && TH_ARC.frame().s === 0.7, JSON.stringify(TH_ARC_FRAME));
T.ok('the dam\'s curve is the frame\'s (zc(0) = -98)', Math.abs(TH_ARC.zc(0) + 98) < 1e-9, String(TH_ARC.zc(0)));

const CHECKS = {
  'every unit is there, its band kept (storeys x pitch = the page\'s band x 0.7)': X => {
    let n = 0; for (const b of X) { const u = U[b.id], p = PAGE[b.id]; if (!u || !p || b.storeys.length !== u.n) { n++; continue; }
      if (p.clear != null && Math.abs(u.n * u.h - p.n * p.h * S) > 0.01) n++;
      b.storeys.forEach((s, i) => { if (Math.abs(s.y - (u.y0 + i * u.h)) > .01) n++; }); }
    return [n === 0 && X.length === 70, n + ' off'];
  },
  'the storeys are full size (clear at least 3.3 m)': X => {
    let n = 0, lo = 99; for (const b of X) { if (b.area === 'dome') continue; for (const s of b.storeys) { const c = s.h; lo = Math.min(lo, c); if (c < 3.3) n++; } }
    return [n === 0, n + ' low, lowest ' + lo.toFixed(3)];
  },
  'every room stands inside its unit': X => {
    let n = 0; for (const b of X) { const O = TH_ARC.outline(U[b.id]);
      for (const st of b.storeys) for (const R of st.rooms) { if (!R.poly) continue; if (R.poly.some(p => !inPoly(p, O) && edgeD(p, O) > .3)) n++; } }
    return [n === 0, n + ' rooms outside'];
  },
  'every room but a corridor or core has a door': X => {
    let n = 0; for (const b of X) for (const st of b.storeys) for (const R of st.rooms) if (R.kind !== 'corridor' && R.kind !== 'core' && !(R.doors && R.doors.length)) n++;
    return [n === 0, n + ' without a door'];
  }};
const NEG = {
  'every unit is there, its band kept (storeys x pitch = the page\'s band x 0.7)': X => { X[5].storeys.pop(); },
  'the storeys are full size (clear at least 3.3 m)': X => { for (const b of X) for (const s of b.storeys) s.h *= S; },
  'every room stands inside its unit': X => { const R = X[20].storeys[0].rooms[0]; R.poly = R.poly.map(p => [p[0] + 300, p[1]]); },
  'every room but a corridor or core has a door': X => { X[30].storeys[1].rooms.find(R => R.kind !== 'corridor' && R.kind !== 'core').doors = []; }};
for (const name of Object.keys(CHECKS)) {
  const [pass, detail] = CHECKS[name](B); T.ok(name + ' (' + detail + ')', pass, detail);
  const X = clone(); NEG[name](X); T.neg('negative: ' + name, Y => CHECKS[name](Y)[0], X, clone());
}

/* the bake */
const J = path.join(ROOT, 'godot', 'data', 'theodiga', 'theodiga-arc.json');
T.ok('the bake is there (python settlements/theodiga/world/bake_arc.py)', fs.existsSync(J), J);
if (fs.existsSync(J)) {
  const D = JSON.parse(fs.readFileSync(J, 'utf8'));
  const area = Q => Math.abs(Q.reduce((s, p, i) => { const q = Q[(i + 1) % Q.length]; return s + p[0] * q[1] - q[0] * p[1]; }, 0)) / 2;
  T.ok('the bake is the world plan (frame 0.7, 70 units)', D.frame.s === 0.7 && D.buildings.length === 70, JSON.stringify(D.counts));
  const flights = D2 => { let cores = 0, fl = 0; for (const b of D2.buildings) { b.storeys.forEach((s, i) => { if (i < b.storeys.length - 1) cores += s.rooms.filter(R => R.kind === 'core').length; }); fl += (b.stairs || []).length; } return [cores, fl]; };
  const [nc, nf] = flights(D);
  T.ok('every core below a top storey has its flight up (' + nf + ' of ' + nc + ')', nc > 100 && nf === nc && D.stair_skips.length === 0, D.stair_skips.slice(0, 3).join('; '));
  const flightsOk = D2 => { const [a, b] = flights(D2); return b === a; };
  const D2 = JSON.parse(JSON.stringify(D)); D2.buildings[40].stairs = [];
  T.neg('negative: a unit without its flights is caught', flightsOk, D2, D);
  /* each storey's floor: its outline less exactly its openings (a flight's strip, width x run), nothing else */
  const opened = D3 => { let bad = 0; for (const b of D3.buildings) for (const s of b.storeys) {
      const want = D3.buildings.flatMap(x => x.stairs || []).filter(f => f.to === s.id).reduce((t, f) => t + f.w * f.frame.run, 0);
      const got = area(s.outline) - (s.floors || [s.outline]).reduce((t, q) => t + area(q), 0);
      if (Math.abs(got - want) > 0.05) bad++; } return bad; };
  const nb = opened(D);
  T.ok('each floor is its outline less its openings over the flights, nothing more (' + nb + ' off)', nb === 0, nb + ' off');
  const D4 = JSON.parse(JSON.stringify(D)); const s4 = D4.buildings.find(b => (b.stairs || []).length).storeys[1]; s4.floors = [s4.outline];
  T.neg('negative: a floor left whole over its flight is caught', X => opened(X) === 0, D4, D);
  /* the stairs are walkable: a riser at most 0.19 m, a tread 0.26 m, 1.1 m wide */
  const walkable = D5 => D5.buildings.every(b => (b.stairs || []).every(f => f.rise <= 0.19 + 1e-9 && f.tread >= 0.25 && f.w >= 1.0 && Math.abs(f.rise * f.steps - (f.y1 - f.y0)) < 0.01));
  T.ok('every flight is walkable (riser at most 0.19 m, tread 0.26 m, 1.1 m wide, rising its storey)', walkable(D));
  const D6 = JSON.parse(JSON.stringify(D)); D6.buildings.find(b => (b.stairs || []).length).stairs[0].rise = 0.3;
  T.neg('negative: a 0.3 m riser is caught', walkable, D6, D);
}
T.done();
