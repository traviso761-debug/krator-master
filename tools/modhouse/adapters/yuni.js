/* tools/modhouse/adapters/yuni.js: the Yuni kit's modular houses (YMOD, kits/yuni/src/59m-59o) on the draw list
   (core/modhouse/70-modhouse-drawlist.js; P7). Loads the kit's record, its parts and its drawer as the pages do, with Yuni's
   real palette, and gives the pack what the drawer cannot say for itself:
     shell(H)   the hollow storey walls as RUNS with their openings by slot (the cut 59o's ymodShell makes), and the drawn
                walls stripped from the primitives, so Godot cuts the walls itself and two edits on one wall compose
     plan(H)    the record's interior planned by kits/interiors (the fit hook set to the planner, as the sheet sets it)
     styleAxes  the style choices an edit may change at run time: wall, dress, toron (form is a reroll)
   node tools/modhouse/export_drawlists.js --kit yuni */
'use strict';
const path = require('path'), fs = require('fs'), cp = require('child_process');
const ROOT = path.join(__dirname, '..', '..', '..');
const DL = require('../drawlist_env.js')(ROOT);

const ev = (f, tail) => (0, eval)(fs.readFileSync(path.join(ROOT, f), 'utf8') + (tail || ''));
ev('settlements/yuni/src/05-palette.js', ';globalThis.PAL=PAL;');
globalThis.FAMMAT = globalThis.FAMMAT || { iron: { tex: null } };
globalThis.ROOMC = globalThis.ROOMC == null ? 0x6e5a46 : globalThis.ROOMC;
if (typeof globalThis.ASSET !== 'function') globalThis.ASSET = () => {};
const YMOD = globalThis.YMOD = require(path.join(ROOT, 'kits/yuni/src/59m-yu-mod-record.js'));
ev('kits/yuni/src/59n-yu-mod-parts.js', ';globalThis.YMOD_DRAW=YMOD_DRAW;');
ev('kits/yuni/src/59o-yu-mod-houses.js');

let IX = null;
function interiors() {
  if (IX) return IX;
  const js = cp.execFileSync('python3', ['-c', 'import sys; sys.path.insert(0, sys.argv[1]); import kit_bundle; sys.stdout.buffer.write(kit_bundle.bundle(["yuni"]).encode("utf-8"))',
    path.join(ROOT, 'kits', 'interiors')], { encoding: 'utf8', maxBuffer: 64 << 20, stdio: ['ignore', 'pipe', 'inherit'] });
  (0, eval)(js + ';globalThis.KratorInteriors=KratorInteriors;');
  IX = globalThis.KratorInteriors.sets;
  return IX;
}
const inst = it => interiors().instantiate(it, 0, 0, 0, { baseY: 0, register: false, seed: 0, prefix: 'local.' });
const FIT = it => { const k = JSON.stringify(it); if (FITS.has(k)) return FITS.get(k);
  const v = inst(it).buildings.every(B => !((B.report || {}).warnings || []).length && !((B.report || {}).unreached || []).length); FITS.set(k, v); return v; };
const FITS = new Map();
let planner = false;
function useInteriors() { planner = true; YMOD.setFit(FIT); }
/* the rules never read the interior: the pack's clash check validates with no planner, then the planner comes back */
function withoutPlanner(f) { if (!planner) return f(); YMOD.setFit(() => true); try { return f(); } finally { YMOD.setFit(FIT); } }

const r3 = v => Math.round(v * 1000) / 1000;
const T = 0.38;   /* 59o: ymodShell(F, st, cuts, .38, ...) */
/* the shell's boxes as 59o draws them (kit form, for stripping) and as runs (for Godot), storey by storey, face by face */
function shell(H) {
  const ST = YMOD.storeysOf(H.frame), ops = YMOD.openings(H), runs = [], kitBoxes = [];
  ST.forEach((st, i) => {
    const hw = st.w / 2, hd = st.d / 2, cuts = ops.filter(o => o.storey === i);
    const face = (id, len, offX, offZ) => {
      const fb = id === 'F' || id === 'B';
      const a = fb ? [st.cx - len / 2, st.cz + offZ] : [st.cx + offX, st.cz - len / 2];
      const b = fb ? [st.cx + len / 2, st.cz + offZ] : [st.cx + offX, st.cz + len / 2];
      const mine = cuts.filter(o => o.face === id).sort((p, q) => p.u - q.u);
      runs.push({ face: id, storey: i, a: a.map(r3), b: b.map(r3), y: r3(st.y), h: r3(st.h), t: T, c: 0, m: '',
        ops: mine.map(o => ({ slot: o.slot, u: r3(o.u + len / 2), w: r3(o.w), y0: r3(o.y0), y1: r3(o.y1) })) });
      let u = -len / 2;
      const seg = (u0, u1, ya, yb) => { const w = u1 - u0, hh = yb - ya; if (w < .06 || hh < .06) return; const um = (u0 + u1) / 2;
        const x = fb ? st.cx + um : st.cx + offX, z = fb ? st.cz + offZ : st.cz + um;
        kitBoxes.push({ run: runs.length - 1, k: 'box', p: [r3(x), r3(st.y + ya), r3(z)], s: [r3(fb ? w : T), r3(hh), r3(fb ? T : w)], r: 0 }); };
      for (const o of mine) { const s = Math.max(-len / 2, o.u - o.w / 2), e = Math.min(len / 2, o.u + o.w / 2);
        seg(u, s, 0, st.h); seg(s, e, 0, o.y0); seg(s, e, o.y1, st.h); u = Math.max(u, e); }
      seg(u, len / 2, 0, st.h);
    };
    face('F', st.w, 0, hd - T / 2); face('B', st.w, 0, -hd + T / 2); face('E', st.d, hw - T / 2, 0); face('W', st.d, -hw + T / 2, 0);
  });
  const near = (p, q) => p.k === q.k && p.r === q.r && [0, 1, 2].every(j => Math.abs(p.p[j] - q.p[j]) < .0021 && Math.abs(p.s[j] - q.s[j]) < .0021);
  return {
    runs,
    strip(prims) {
      const left = prims.slice(), miss = [];
      for (const kb of kitBoxes) {
        const i = left.findIndex(p => p && p.k === 'box' && near(p, kb));
        if (i < 0) { miss.push(kb); continue; }
        const R = runs[kb.run]; if (!R.m) { R.c = left[i].c; R.m = left[i].m; }
        left[i] = null;
      }
      if (miss.length) throw new Error('yuni shell: ' + miss.length + ' wall boxes not found in the drawing (59o moved?) ' + JSON.stringify(miss[0]));
      /* a face with no box drawn (every segment under the cut threshold) still takes the storey's colour */
      const any = runs.find(R => R.m); for (const R of runs) if (!R.m && any) { R.c = any.c; R.m = any.m; }
      return left.filter(p => p);
    }
  };
}

/* the planner is the slow part, and most edits leave the interior item as it was: plan each item once */
const PLANS = new Map();
function plan(H) { if (!H.interior) return null; const k = JSON.stringify(H.interior); if (PLANS.has(k)) return PLANS.get(k);
  const B = inst(H.interior).buildings[0] || null; if (PLANS.size > 4000) PLANS.clear(); PLANS.set(k, B); return B; }

module.exports = {
  kit: 'yuni', E: YMOD, DL, useInteriors, withoutPlanner, inst,
  draw: (F, H) => globalThis.ymodDraw(F, H),
  shell,
  plan,
  ixStyle: () => ({ col: 0xe6d8bc, fam: 'plaster', floorCol: 0x7a5a3c, floorFam: 'timber' }),   /* one inner colour: a wall style stays a recolour */
  styleAxes: (E, H) => { const M = E.WEALTH[H.wealth], vals = k => (M[k] || []).map(x => x[0]);
    return { wall: vals('wall'), dress: vals('dress'), toron: vals('toron') }; },   /* form re-dresses the parts themselves (a Gaudi balcony's iron): a reroll, not an edit */
  /* 59m's rule "one family a storey": a storey's plain windows change together (bays, blank walls and spans stay their own) */
  groups: (E, H) => { const by = {};
    for (const k of Object.keys(H.slots)) { if (!/^[FEW]\.\d+\.\d+$/.test(k) || k.indexOf('.awn.') > 0) continue; const id = H.slots[k], p = E.PARTS[id];
      if (!p || p.slot !== 'window' || p.bay || id === 'covered' || id === 'blank') continue; const s = k.split('.')[1]; (by[s] || (by[s] = [])).push(k); }
    return Object.keys(by).sort().map(s => ({ id: 'windows.' + s, slots: by[s], kind: 'window' })); },
  wealths: ['poor', 'middle', 'rich']
};
