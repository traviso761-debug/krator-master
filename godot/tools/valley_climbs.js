#!/usr/bin/env node
/* node godot/tools/valley_climbs.js -- the Ancient's Valley's open towers (biomes/ancientsvalley/src/41c-av-lobbies.js,
   PLAN.md section 15) as the Godot port reads them: krator/hazard/kruin.gd's KRuin.from_climb. The same towers and lattice
   biomes/ancientsvalley/tests/test-av.js builds (the metropolis kit's families on a flat lattice, AV.lobbies), every open
   door with its tower, its approach, its climb (floors, the stair's landings and flights, the plates' pieces with their weak
   flags, the route) and the skin's half size at each floor, written to godot/data/valley/climbs.json. */
const fs = require('fs'), path = require('path'), vm = require('vm');
const ROOT = path.join(__dirname, '..', '..');
const ctx = { console, Math, JSON }; vm.createContext(ctx);
for (const f of ['core/rand/08-core-rand.js', 'biomes/ancientsvalley/src/41-av-field.js', 'biomes/ancientsvalley/src/41b-av-wrecks.js', 'biomes/ancientsvalley/src/41c-av-house.js',
  'core/walk/20-core-walk.js', 'kits/metropolis/src/40-mp-records.js', 'kits/metropolis/src/46-mp-designs.js', 'kits/metropolis/src/46c-mp-planned.js',
  'biomes/ancientsvalley/src/41c-av-lobbies.js']) {
  try { vm.runInContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), ctx, { filename: f }); } catch (e) { if (!/46c/.test(f)) throw e; }
}
vm.runInContext('this.__MP=MP;this.__AV=AV;', ctx);
const MP = ctx.__MP, AV = ctx.__AV;
const fams = ['spindle', 'ledger', 'telescope', 'reed', 'stalk', 'organ', 'cupola', 'terrace'].filter(k => MP.FAMILY[k]);
const states = ['stump', 'intact', 'broken', 'skeleton', 'crown', 'gutted', 'stump', 'fallen'];
const skin = (F, y) => { const fp = F.footprint || {}; if (y < .25 && fp.shape === 'rect') return { hw: fp.w / 2, hd: fp.d / 2 }; if (F.envR) return { r: F.envR(y) }; if (F.id === 'spindle') return { r: MP.spindleR(y) }; return fp.r ? { r: fp.r } : { hw: fp.w / 2, hd: fp.d / 2 }; };
const ext = F => { const fp = F.footprint || {}; return fp.r ? fp.r + 6 : fp.w / 2 + 6; };
const P = 165, dB = 13 + 3.5, TW = [];
for (let i = 0; i < 96; i++) {
  const fam = fams[i % fams.length], st = states[(i * 5 + Math.floor(i / 8)) % states.length], F = MP.FAMILY[fam], line = (i + 1.5) * P, D0 = dB + 3 + ext(F);
  TW.push({ id: 't' + i, family: fam, state: st, x: line - D0, z: (i % 3) * 400, y: 0, yaw: 0, kerb: { axis: 0, side: 1, avenue: true } });
}
const street = (a, k) => a === 0 ? { levelAt: () => -1.15, half: 13, pave: 3.5 } : null;
const LB = AV.lobbies({ towers: TW, family: k => MP.FAMILY[k], ruin: (F, s) => MP.ruin(F, s), skin, lattice: { c: 1, s: 0, pitch: P }, street, seed: 31,
  near: { x: TW[0].x, z: TW[0].z }, fallen: AV.fallenBlocks(TW, k => MP.FAMILY[k], (F, s) => MP.debrisPlan(F, s)) });
const out = [];
LB.doors.filter(d => d.mode === 'open' && !d.cut && d.climb).forEach(d => {
  const T = TW[d.ti], F = MP.FAMILY[T.family];
  out.push({ id: 'valley:' + T.id, family: T.family, state: d.state, tower: { x: T.x, z: T.z, y: T.y, yaw: T.yaw || 0 },
    door: { x: d.x, z: d.z, y: d.y, nx: d.nx, nz: d.nz, w: d.w }, approach: d.approach, climb: d.climb,
    skin: d.climb.floors.map(f => Object.assign({ y: f.y }, skin(F, f.y))) });
});
const dir = path.join(ROOT, 'godot', 'data', 'valley');
fs.mkdirSync(dir, { recursive: true });
fs.writeFileSync(path.join(dir, 'climbs.json'), JSON.stringify({ format: 'krator-valley-climbs', version: 1,
  source: 'biomes/ancientsvalley/src/41c-av-lobbies.js AV.lobbies on test-av.js\'s lattice', climbs: out }) + '\n');
console.log('climbs.json: ' + out.length + ' open towers, ' + out.filter(c => c.climb.weak).length + ' with weak floors: ' +
  out.map(c => c.family + '/' + c.state + ' ' + c.climb.floors.length + ' floors' + (c.climb.weak ? ' ' + c.climb.weak + ' weak' : '')).join('; '));
