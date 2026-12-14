/* The Fellgangs' (kits/tungang) adoption of core/modhouse P1-P11 (PROPOSALS.md; core/modhouse/kit-p.js reads this,
   tests/test-mod-p.js runs it). Node only: no page loads this file, and the record (opt/51m FGMOD) is unchanged.
   FGMOD is a massing delegate: range houses (hut, cell, house, long, double, burst, porched: whole-house slots, explicit rooms)
   and the Raider pueblos (Wildcat, Skalphorn, Kraghoul: frame.puebloSpec, the plan KPUEBLO.house makes in the drawer,
   opt/51p fgmodPuebloDraw by fgWcPlan, src/44). */
'use strict';
const path = require('path');
const ROOT = path.join(__dirname, '..', '..');
const KMH = () => globalThis.KMODHOUSE || require('../../core/modhouse/10-core-modhouse.js');
const K = () => globalThis.KRAND;
const CH = ['common', 'welloff'];

/* ---------------------------------------------------------------- P11: the pueblo's terraces as decks
   KPUEBLO in node (the drawer's fgWcPlan is KPUEBLO.house plus its furnishing, which no deck reads). */
function pueblo() {
  if (!globalThis.KSPACE) require(path.join(ROOT, 'core/space/20-core-space.js'));
  if (!globalThis.KPUEBLO || !globalThis.KPUEBLO.house) for (const f of ['10-pueblo-plan.js', '20-pueblo-access.js', '30-pueblo-court.js', '40-pueblo-rooms.js']) require(path.join(ROOT, 'core/pueblo', f));
  return globalThis.KPUEBLO;
}
const r3 = x => Math.round(x * 1000) / 1000;
const axisBox = c => { const xs = c.pts.map(p => p[0]), zs = c.pts.map(p => p[1]);
  const box = [Math.min(...xs), Math.min(...zs), Math.max(...xs), Math.max(...zs)];
  /* a convex quad that fills its box (a straight block's cell; an arc's is not a box) */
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
const plans = {};
const planOf = H => plans[H.id + '@' + H.seed] || (plans[H.id + '@' + H.seed] = pueblo().house(H.frame.puebloSpec));

module.exports = {
  id: 'tungang', global: 'FGMOD', record: 'kits/tungang/opt/51m-fg-mod-record.js',
  /* no opts: the test houses are the record's defaults (range houses in 'fowlers', the hero a Wildcat line pueblo). Cycling
     place (as tests/test-fg-modular-interiors.js does) breaks P2's replay check: kit-p.js replays from {wealth, seed, id, world}
     without d.opts (the report) */
  /* the range houses' explicit rooms plan in kits/interiors' fellgang set (tests/test-fg-modular-interiors.js); a pueblo's item has
     no bodies and no rooms (furnished by KPUEBLO.furnish in the drawer) and plans to nothing */
  ix: { sets: ['fellgang'] },
  menu: 'kits/tungang/mod-record.json',
  p1: { towns: [{ town: 'settlements/blakhed', status: 'not migrated', why: 'its ring lots take fg-mod-small/common/welloff with place: \'blakhed\' and its own seeds (src/69bn-bk-town.js); a town adopts lotPick in its own stage, its layout held equal' }] },
  states: {
    /* the ridge top falls with the roof (default roofy reads R0.roof, not R0.top) */
    roofy: s => /\.(roof|top)$/.test(s),
    /* worn: the hide awning is gone (a flush front), and a glazed or slit window of a house that has plate shutters is shuttered */
    worn: { shut: (p, s, H) => p === 'hideAwn' ? 'frontNone' : /^F\.win\./.test(s) && /^(salvageGlass|visorSlit|parchment)$/.test(p) && CH.indexOf(H.wealth) >= 0 ? 'plateShutter' : null }
  },
  p5: {},
  materials: {
    file: 'kits/tungang/materials.json',
    /* FGMOD's style has no palette: one. The families are the kit's MAT keys (src/26k-kit.js SV_LIB: stoneD -> stone) as the
       drawer (opt/51n FGMOD_DRAW, 51p, src/42 fgRange, src/46 fgWc*) draws each part kind. bone is not in KMODHOUSE.ROLES (the
       skull crest, trophies, bone vigas, rib and skull parapets, the ivory T-door): see the notes' p9-tungang.md. */
    palettes: { default: { wall: 'stone', stone: 'stone', roof: 'turf', timber: 'pole', trim: 'wood', metal: 'plate', cloth: 'hide', paint: 'paint', bone: 'skull' } },
    infer: (id, P) => ({
      hideCurtain: ['cloth', 'timber'], rustPlate: ['metal', 'timber'], whitePlate: ['metal', 'timber'], plankDoor: ['trim', 'timber'], doublePlate: ['metal', 'timber'],
      /* a pane is core/door's glass; its frame the kit's plank */
      winNone: ['trim'], parchment: ['trim'], visorSlit: ['trim'], salvageGlass: ['trim'], plateShutter: ['metal'],
      /* fgRange's roofs are turf; the copper roof too (51p draws roofForm 'gable' for it: a suspected defect, the report) */
      gable: ['roof'], halfhip: ['roof'], hip: ['roof'], black: ['roof', 'cloth'], bow: ['roof'], twin: ['roof'], copper: ['roof'], flatPueblo: ['stone'],
      hood: ['timber', 'metal'], louvre: ['trim'], stack: ['stone'], spiked: ['metal'], fanBlade: ['metal'], skull: ['bone'],
      drystone: ['stone'], paintedTimber: ['trim', 'paint'], plateFaced: ['metal'], spikedGable: ['stone', 'metal'],
      addNone: ['stone'], outshot: ['stone', 'roof'], beehive: ['stone'], lean: ['timber', 'metal'], container: ['metal', 'roof'], peat: ['stone'],
      frontNone: ['wall'], cab: ['metal', 'paint'], porch: ['timber', 'roof'], hideAwn: ['cloth'], plateHood: ['metal'],
      slogan: ['metal', 'paint'], mark: ['paint'], ropeCoil: ['cloth'], lobeliaCan: ['metal'], rustPatch: ['metal'], copperPatch: ['metal'], trophy: ['bone'],
      faceStone: ['wall', 'stone'], faceEarth: ['wall'], faceBasalt: ['wall', 'stone'], faceTin: ['wall', 'metal'], facePlate: ['wall', 'metal'], faceCar: ['wall', 'paint'],
      vigaFir: ['timber'], vigaRail: ['metal'], vigaBone: ['bone'], paraPlain: ['stone'], paraSheet: ['stone', 'metal'], paraRibs: ['stone', 'bone'], paraSkull: ['stone', 'bone'],
      tdoorPlank: ['trim', 'timber'], tdoorPlate: ['metal', 'timber'], tdoorIvory: ['bone', 'timber']
    })[id]
  },
  stack: {
    /* hosts: the three Raider pueblos the drawer defines (fg-mod-hero's line block, fg-mod-pueblo-ell, fg-mod-pueblo-court) */
    host: (E, i) => { const k = i % 3, w = k === 1 ? 'welloff' : 'hero', box = ['fg-wc-block', 'fg-mod-pueblo-ell', 'fg-mod-pueblo-court'][k];
      return E.house({ wealth: w, seed: K().hash(0x666773, i, 11), place: 'wildcat', pShape: k === 0 ? 'line' : undefined, box, id: 'tungang/host' + i, world: 7 }); },
    decks: H => puebloDecks(planOf(H)),
    item: H => reachItem(H, puebloDecks(planOf(H))),
    /* a small hut on the terrace: a viga-and-earth roof bears two storeys of it (load 1200 kg/m2 against 600 a storey) */
    child: 'small'
  },
  puebloDecks, reachItem,
  skip: {
    P4: 'no slot frames in the record: the pueblo\'s slots (P.facing, P.viga, P.parapet, P.tdoor) are drawn on every cell of a plan the drawer makes (fgWcPlan), not one place; the range houses\' slot points come from the drawer\'s fgRange body (51p fgmodDraw ctx). Impostors run',
    P5: 'the interiors are explicit rooms with no bodies (51m FGMOD.interior; a pueblo\'s item is empty, KPUEBLO.furnish fills it): KMODHOUSE.ix.check reads bodies; tests/test-fg-modular-interiors.js checks the rooms\' doors and reach',
    P10: 'not a facade grammar: whole-house slots (F.door, F.win.<i>, R0.roof, G.W ...), no <face>.<storey>.<bay>'
  }
};
