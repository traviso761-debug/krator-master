/* The Kimr's (kits/kimr) adoption of core/modhouse P1-P11 (PROPOSALS.md; core/modhouse/kit-p.js reads this, tests/test-mod-p.js
   runs it). Node only: no page loads this file, and the record (extra/88p KMMOD) is unchanged. KMMOD is a massing delegate: every
   house is a whole KPUEBLO pueblo (lesser knob line/L, haws clan U/court/L, greidhaws Hawrog U/court/D), raised on a battered
   chaos-rock plinth or plinth-free on a mesa bench; its slots are whole-house finishes (W.body, W.viga, R.parapet, O.tdoor,
   C.crest, S.outwork, D.<i>). KMMOD.planOf(H) is the plan and site the drawer (extra/88r kmmodDraw) draws. */
'use strict';
const path = require('path');
const ROOT = path.join(__dirname, '..', '..');
const K = () => globalThis.KRAND;
const KM = () => globalThis.KMMOD || require(path.join(ROOT, 'kits/kimr/extra/88p-km-mod-record.js'));

/* ---------------------------------------------------------------- P11: the pueblo's terraces as decks (declared; see skip.P11)
   The same reading of a KPUEBLO plan as kits/tungang/mod-p.js (core/pueblo/README.md, "The rules"). */
const r3 = x => Math.round(x * 1000) / 1000;
const axisBox = c => { const xs = c.pts.map(p => p[0]), zs = c.pts.map(p => p[1]);
  const box = [Math.min(...xs), Math.min(...zs), Math.max(...xs), Math.max(...zs)];
  return c.pts.every(p => (Math.abs(p[0] - box[0]) < 1e-6 || Math.abs(p[0] - box[2]) < 1e-6) && (Math.abs(p[1] - box[1]) < 1e-6 || Math.abs(p[1] - box[3]) < 1e-6)) ? box : null; };
/* A terrace is the roof of a cell before a taller one: the rooms behind open onto it by doors and its ladders climb from it
   (core/pueblo/README.md, "The rules"). A deck is a run of terraces side by side in one row at one height (KPUEBLO joins
   neighbours of a height: K.graph), in the house's frame: the plan shifted as the drawer shifts it (o.shift [x, y, z]; default
   the plan's bounds' centre to the lot's centre, on the ground, as 51p fgmodPuebloDraw does).
   Access: the ladders that land on it (from the ground: the street; from another terrace: that deck) and the doors of the rooms
   behind that open onto it (kind 'hut': from inside the house; at the middle of the room's front wall). Only decks KPUEBLO.reach reaches; the biggest first. */
function puebloDecks(P, o) {
  o = o || {};
  const h = P.storey, by = P.byId, seen = globalThis.KPUEBLO.reach(P);
  const sh = o.shift || [-(P.bounds.x0 + P.bounds.x1) / 2, 0, -(P.bounds.z0 + P.bounds.z1) / 2], ox = sh[0], oy = sh[1], oz = sh[2];
  const behind = {};
  for (const b of P.cells) { const f = b.nb.front && by[b.nb.front]; if (f && b.storeys > f.storeys && !f.base) behind[f.id] = true; }
  const runs = [], runOf = {};
  for (const c of P.cells.filter(c => behind[c.id] && seen[c.id] && axisBox(c)).sort((a, b) => a.bi - b.bi || a.row - b.row || a.seg - b.seg)) {
    const L = runs[runs.length - 1], last = L && L.cells[L.cells.length - 1];
    if (last && last.bi === c.bi && last.row === c.row && last.storeys === c.storeys && (last.nb.right === c.id || last.nb.left === c.id)) L.cells.push(c);
    else runs.push({ cells: [c] });
  }
  const out = runs.map(R => {
    const bx = R.cells.map(axisBox), box = [Math.min(...bx.map(b => b[0])) + ox, Math.min(...bx.map(b => b[1])) + oz, Math.max(...bx.map(b => b[2])) + ox, Math.max(...bx.map(b => b[3])) + oz];
    const id = R.cells[0].id.replace(/:/g, '_') + '.roof';
    for (const c of R.cells) runOf[c.id] = id;
    return { id, cells: R.cells.map(c => c.id), box: box.map(r3), y: r3(oy + R.cells[0].storeys * h), load: o.load == null ? 1200 : o.load, access: [] };
  });
  const D = {}; for (const d of out) D[d.id] = d;
  const ground = id => id === 'out' || P.plazas.some(p => p.id === id);
  for (const L of P.ladders) { const d = D[runOf[L.to]]; if (!d) continue;
    d.access.push({ kind: 'ladder', at: [r3(L.x + ox), r3(L.z + oz)], from: ground(L.from) ? 'street' : (runOf[L.from] || 'street') }); }
  for (const r of P.rooms) { if (!r.entry || r.entry.by !== 'door') continue; const d = D[runOf[r.entry.from]]; if (!d) continue;
    const e = globalThis.KPUEBLO.edgeOf(by[r.cell], 'front'); d.access.push({ kind: 'hut', at: [r3((e[0][0] + e[1][0]) / 2 + ox), r3((e[0][1] + e[1][1]) / 2 + oz)], from: 'street', room: r.id }); }
  return out.filter(d => d.access.length).sort((a, b) => ((b.box[2] - b.box[0]) * (b.box[3] - b.box[1])) - ((a.box[2] - a.box[0]) * (a.box[3] - a.box[1])) || (a.id < b.id ? -1 : 1));
}
/* the reach item join reads (core/modhouse/90-modhouse-stack.js): the deck a child stands on (decks[0], the one kit-p.js
   places on) as one body, its `hut` the way up from inside the house (the door of a room behind that opens onto the terrace,
   else the ladder's foot). join builds its decks from an item's bodies and gives only bodies[0] the hut's access, so the item
   carries that one terrace: the other terraces' ladders (deck to deck) are in decks(H) and core/pueblo's own reach check. */
function reachItem(H, D) {
  const d = D[0], a = d.access.find(x => x.kind === 'hut') || d.access[0], b = d.box;
  return { key: H.interior.key, house: H.id, roofStair: true, hut: { door: a.at },
    bodies: [{ id: d.id.replace(/\.roof$/, ''), poly: [[b[0], b[1]], [b[2], b[1]], [b[2], b[3]], [b[0], b[3]]], y: 0, slab: 0, levels: [{ h: d.y }] }] };
}
/* the house's frame: 88r kmmodDraw draws the plan at W(site.off[0], rock.h, site.off[1]) */
const decksOf = (E, H) => { const B = E.planOf(H); return puebloDecks(B.plan, { shift: [B.site.off[0], B.site.rock.h, B.site.off[1]] }); };

module.exports = {
  id: 'kimr', global: 'KMMOD', record: 'kits/kimr/extra/88p-km-mod-record.js',
  /* no opts: the test houses are raised on the rock (the record's default). Mixing plinth-free ones (as tests/test-modular.js does)
     breaks P2's replay check: kit-p.js replays from {wealth, seed, id, world} without d.opts (the report); the menu's km-mod-bench
     entries are the plinth-free houses P3 checks */
  /* the item is hollow (bodies [], rooms []) with `skip`: KPUEBLO.furnish fills the plan's rooms with KM_FURN in KMMOD.planOf */
  ix: null,
  menu: 'kits/kimr/mod-record.json',
  p1: { towns: [{ town: 'biomes/labyrinth', status: 'not migrated', why: 'no town places km-mod-* yet (grep settlements/ and biomes/: none); the Labyrinth\'s raised pueblos adopt lotPick in their own stage, their layout held equal' }] },
  states: {
    /* the roof's parapet and its crest fall in a ruin (the default roofy reads R.parapet; C.crest stands on the roof) */
    roofy: s => s === 'R.parapet' || s === 'C.crest',
    /* the T-door is the opening (a hole keeps the part: its jambs stay, the leaf or screen goes) */
    opening: (p, s) => s === 'O.tdoor',
    /* worn: a hide-screened T-door loses its screen (the larch-lintel T-doorway, a lesser or haws part; a greidhaws keeps its own) */
    worn: { shut: (p, s, H) => p === 'tdoorHide' && H.wealth !== 'greidhaws' ? 'tdoorOpen' : null }
  },
  stack: {
    host: (E, i) => E.house({ wealth: ['lesser', 'haws', 'greidhaws'][i % 3], seed: K().hash(0x6b6d73, i, 11), plinth: i % 4 !== 3, id: 'kimr/host' + i, world: 7 }),
    decks: H => decksOf(KM(), H),
    item: H => reachItem(H, decksOf(KM(), H)),
    child: 'lesser'
  },
  puebloDecks, reachItem, decksOf,
  skip: {
    P4: 'no slot frames: the slots are whole-house finishes (W.body, W.viga, R.parapet, O.tdoor: every cell, door and roof of the plan) and site pieces placed by KMMOD.planOf (C.crest on the tallest cell, S.outwork the Rawnd, pen and dung walls, D.<i> racks and cisterns): no one frame a slot. Impostors run',
    P5: 'the item is hollow with skip (KPUEBLO.furnish fills the plan in KMMOD.planOf): no bodies for KMODHOUSE.ix.check; core/pueblo\'s K.check.reach and tests/test-modular-interiors.js check the rooms',
    P9: 'kits/kimr has no materials.json (src/26k-kit.js: "materials.json, none yet: the house draws on vertex colours"); its MAT keys (stone, adobe, kaolin, roofE, pole, hide, horn, ivory, skull, shell, dung, sinew) have no families to map roles to. Section 59\'s Kimr sets are in PROMPTS-archived.md: the gap is the kit\'s materials.json, not a prompt',
    P10: 'not a facade grammar: whole-house slots, no <face>.<storey>.<bay>',
    P11: 'no Kimr house fits a terrace: every KMMOD record is a whole pueblo (the smallest, a lesser knob line, needs ~15 x 17 m; a terrace run is one cell deep, 4.3-4.7 m), and kit-p.js stands only the kit\'s own record on a deck. decks(H) and item(H) are declared (the terraces of KMMOD.planOf in the drawer\'s frame, on the rock) for a child from another kit (the report)'
  }
};
