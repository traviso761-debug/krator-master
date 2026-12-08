#!/usr/bin/env node
/* kits/forbidden-city/layout_dump.js: the plan as JSON for fc_blueprint.py (and anything else that wants it without a
   browser). Runs the [G data] fragments in a VM: FC.plan, FC.audit, FC.sizing, FC.housed, the reach depths, the styles.
       node layout_dump.js > plan.json */
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const ROOT = path.join(__dirname, '..', '..');
const ctx = vm.createContext({ Math, Object, Array, String, Number, JSON, Set, Map, Float64Array, Uint32Array, Infinity });
ctx.globalThis = ctx;
[
  path.join(ROOT, 'core', 'rand', '08-core-rand.js'),
  path.join(ROOT, 'core', 'space', '20-core-space.js'),
  path.join(ROOT, 'kits', 'star-arcology', 'src', '40-sa-geom.js'),
  path.join(ROOT, 'kits', 'star-arcology', 'src', '41-sa-plan.js'),
  path.join(ROOT, 'kits', 'ancients', 'targets', 'sanctum', '8ar0-sanctum-plan.js'),
  path.join(__dirname, 'src', '42-fc-style.js'),
  path.join(__dirname, 'src', '42b-fc-plan.js'),
  path.join(__dirname, 'src', '43-fc-audit.js')
].forEach(f => vm.runInContext(fs.readFileSync(f, 'utf8'), ctx, { filename: f }));
const FC = vm.runInContext('FC', ctx), SA = vm.runInContext('SA', ctx), SANCTUM = vm.runInContext('SANCTUM', ctx);
const P = FC.plan({ seed: 1206 }), A = FC.audit(P), SP = SANCTUM.plan({});
const hex = FC.hex;
const out = {
  seed: P.seed, dim: FC.DIM, audit: { ok: A.ok, fails: A.fails, stats: A.stats }, size: FC.sizing(P), housed: FC.housed(P),
  depth: { all: FC.reach(P, 'all'), heirs: FC.reach(P, 'heirs') },
  eras: FC.ERAS.map(e => ({ id: e.id, name: e.name, t: e.t, from: e.from, to: e.to, kept: !!e.kept, what: e.what,
    wall: hex(FC.eraColor(e.id, 'wall')), roof: hex(FC.eraColor(e.id, 'roof')), trim: hex(FC.eraColor(e.id, 'trim')) })),
  src: { star: Object.fromEntries(FC.ROLES.map(r => [r, hex(FC.SRC.star[r])])), sanctum: Object.fromEntries(FC.ROLES.map(r => [r, hex(FC.SRC.sanctum[r])])),
    house: Object.fromEntries(FC.ROLES.map(r => [r, hex(FC.STYLE.house[r])])) },
  styles: Object.keys(FC.STYLES), programme: FC.PROGRAMME, bureaus: FC.BUREAUS, functions: FC.FUNCTIONS, density: FC.DENSITY,
  sanctum: { RP: SANCTUM.DIM.RP, RS: SANCTUM.DIM.RS, YP: SANCTUM.DIM.YP, YS1: SANCTUM.DIM.YS1,
    gates: P.sanctum.gates, ministries: P.sanctum.ministries, solid: SANCTUM.outline(0), tiers: [0, 1, 2].map(i => SANCTUM.outline(i)),
    mins: SP.ministries.map(M => ({ id: M.id, c: M.c, R: M.tiers[0].R0, th: M.th, star: SANCTUM.star12(M.c[0], M.c[1], M.tiers[0].R0, M.th, M.q == null ? SANCTUM.DIM.STAR.tq : M.q) })) },
  stars: P.stars.map(s => ({ id: s.id, name: s.name, kind: s.kind, era: s.era, style: s.style, fn: s.fn, point: s.point, cx: s.cx, cz: s.cz,
    height: s.height, state: s.state, tiers: s.tiers.map((t, k) => SA.outline(s, k, false)), R: s.tiers[0].R })),
  points: P.points, ranges: P.ranges, gates: P.gates, walls: P.walls, turrets: P.turrets, bridges: P.bridges, islands: P.islands,
  heads: P.heads.map(h => ({ at: h.at, metal: h.metal, veiled: !!h.veiled, h: h.h, where: h.where })),
  trees: P.trees.map(t => ({ at: t.at || [t.x, t.z], ref: t.ref })), terraces: P.terraces, stairs: P.stairs, masts: P.masts, lamps: P.lamps,
  scaffolds: P.scaffolds, fields: P.fields, floors: P.floors, links: P.links, nodes: P.nodes,
  outline: P.outline, berm: P.berm, moat: P.moat, dike: P.dike, skirt: P.skirt, inner: P.inner, waters: P.waters
};
process.stdout.write(JSON.stringify(out));
