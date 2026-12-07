#!/usr/bin/env node
/* kits/xanadu/tools/temple.js: a modular temple as text (PLAN-MODULAR-TEMPLES.md, step T0), so a record can be read with no GPU.
   Prints the record's massing as a side elevation and a plan, its rooms, its parts and its sanctum's layers.
     node kits/xanadu/tools/temple.js [--seed 7] [--tier chapel|temple] [--order crimson|saffron|gold|green|turquoise|blue|violet|white]
                                      [--site town|qiblai] [--plan axial|tower|domed|stacked] [--json] [--orders] [--brief]
   --orders: the same seed for each of the eight Orders and for no Order. --brief: the elevation and the summary lines only.
   Elevation: seen from the side, the front on the left; 1 row a metre, 2 columns a metre. Plan: the front at the bottom.
     # sanctum   : nave   . porch   a b side rooms   t stair   , lower tier or terrace   = flight or steps   _ plinth
     A gilt roof   O dome   H lantern or lamp room   ^ spire, cone or chhatris   | minaret   D drum tower   n roof pavilion */
'use strict';
const path = require('path');
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
const X = require(path.join(__dirname, '..', 'extra', '88w-xt-temple-record.js'));
const XO = require(path.join(__dirname, '..', 'extra', '88v-xt-orders.js'));

const args = process.argv.slice(2), opt = {};
for (let i = 0; i < args.length; i++) {
  const a = args[i];
  if (a === '--json' || a === '--orders' || a === '--brief') opt[a.slice(2)] = true;
  else if (a.startsWith('--')) opt[a.slice(2)] = args[++i];
}
const GLYPH = { sanctum: '#', nave: ':', porch: '.', 'side.a': 'a', 'side.b': 'b', stair: 't', lower: ',' };
const CROWN_GLYPH = { gyaphib1: 'A', gyaphib2: 'A', gyaphib3: 'A', onion: 'O', tiledome: 'O', lantern: 'H', beacon: 'H', chhatri: '^', conical: '^', toron: '^' };
const FLANK_GLYPH = { minaret: '|', drum: 'D', fchhatri: 'n', pavilion: 'n' };

/* the crown's half-depth at t (0 its foot, 1 its tip), as a share of the sanctum's half-depth */
function crownHalf(id, t, over, half) {
  if (id === 'onion') return half * (t < .2 ? .8 : Math.sqrt(Math.max(0, 1 - Math.pow((t - .45) / .58, 2))) * .98);
  if (id === 'tiledome') return half * (t < .28 ? .86 : Math.sqrt(Math.max(0, 1 - Math.pow((t - .28) / .72, 2))) * .86);
  if (id === 'lantern' || id === 'beacon') return t < .5 ? half * .8 : t < .68 ? half + over : (half + over) * (1 - (t - .68) / .32) * .6;
  if (id === 'toron' || id === 'conical') return (half + over) * (1 - t) * (id === 'toron' ? .45 : 1);
  if (id === 'chhatri') return half * (t < .45 ? 1 : (1 - t) * 1.1);
  const dgt = +id.slice(-1), n = dgt >= 1 ? dgt : 1, k = Math.min(n - 1, Math.floor(t * n)), tt = t * n - k;   /* gilt roofs: a flared eave a tier */
  return (half + over) * (1 - k * .28) * (1 - tt * .55);
}

function elevation(T) {
  const F = T.frame, H = X.heights(T), P = F.plinth, back = Math.min(...F.masses.map(m => m.cz - m.d / 2));
  const yard = T.need.front + 1, zmax = F.front + yard, depth = zmax - back + 1, rows = Math.ceil(H.crownTip) + 1, cols = Math.ceil(depth * 2);
  const g = []; for (let r = 0; r < rows; r++) g.push(new Array(cols).fill(' '));
  const put = (z, y, ch) => { const c = Math.round((zmax - z) * 2), r = rows - 1 - Math.floor(y); if (r >= 0 && r < rows && c >= 0 && c < cols) g[r][c] = ch; };
  const order = ['lower', 'side.a', 'side.b', 'stair', 'porch', 'nave', 'sanctum'];
  for (let y = .5; y < rows; y++) for (let z = back; z <= zmax; z += .5) {
    if (y < P) { if (z <= F.front + .01) put(z, y, '_'); else if (z <= F.front + F.stepsRun && y < P * (1 - (z - F.front) / Math.max(.3, F.stepsRun))) put(z, y, '='); continue; }
    for (const id of order) { const m = X.massOf(F, id); if (!m) continue; if (z >= m.cz - m.d / 2 && z <= m.cz + m.d / 2 && y - P >= m.y && y - P < m.y + m.h) put(z, y, GLYPH[id]); }
  }
  /* the flight up through the lower tier's front */
  if (F.flight) for (let z = F.front - F.flight.run; z <= F.front; z += .5) { const top = P + F.flight.rise * (F.front - z) / F.flight.run; for (let y = P + .5; y < top; y++) put(z, y, '='); }
  const san = X.massOf(F, 'sanctum'), cid = T.slots.crown, cp = X.PARTS[cid], rise = H.crownTip - H.sanctumTop;
  for (let y = Math.floor(H.sanctumTop) + .5; y < H.crownTip; y++) { const t = Math.min(.999, (y - H.sanctumTop) / rise), hw = Math.max(.25, crownHalf(cid, t, cp.over, san.d / 2));
    for (let z = san.cz - hw; z <= san.cz + hw; z += .5) put(z, y, CROWN_GLYPH[cid] || '^'); }
  put(san.cz, H.crownTip - .01, '*');
  const fl = T.slots['flank.L'], nave = X.massOf(F, 'nave');
  if (fl) { const fp = X.PARTS[fl], z = X.flankAt(T).z - (fp.roof ? .6 : 0); for (let y = fp.roof ? H.naveTop + .5 : P + .5; y < H.flankTop; y++) for (let dz = -fp.r / 2; dz <= fp.r / 2; dz += .5) put(z + dz, y, FLANK_GLYPH[fl]); }
  return g.map((r, i) => (String(rows - 1 - i).padStart(3) + ' ' + r.join('')).replace(/\s+$/, '')).filter((l, i, a) => l.length > 4 || a.slice(0, i).some(x => x.length > 4));
}

function plan(T) {
  const F = T.frame, xm = F.span / 2 + 1, back = Math.min(...F.masses.map(m => m.cz - m.d / 2)), zmax = F.front + T.need.front + .5;
  const cols = Math.ceil(xm * 4) + 1, rows = Math.ceil(zmax - back) + 1, g = [];
  for (let r = 0; r < rows; r++) g.push(new Array(cols).fill(' '));
  const put = (x, z, ch) => { const c = Math.round((x + xm) * 2), r = Math.floor(z - back); if (r >= 0 && r < rows && c >= 0 && c < cols) g[r][c] = ch; };
  const inR = (R, x, z) => x >= R.cx - R.w / 2 && x <= R.cx + R.w / 2 && z >= R.cz - R.d / 2 && z < R.cz + R.d / 2;
  const lo = X.massOf(F, 'lower');
  for (let z = back + .5; z < zmax; z++) for (let x = -xm; x <= xm; x += .5) {
    if (lo && inR(lo, x, z)) put(x, z, ',');
    for (const id of ['stair', 'porch', 'side.a', 'side.b', 'nave', 'sanctum']) { const m = X.massOf(F, id); if (m && inR(m, x, z)) put(x, z, GLYPH[id]); }
    for (const r of F.rooms) if (r.mass === 'lower' && inR(r.rect, x, z)) put(x, z, GLYPH[r.id]);
    if (F.flight && Math.abs(x) <= F.flight.w / 2 && z >= F.front - F.flight.run && z < F.front) put(x, z, '=');
    if (!F.flight && z >= F.front && z < F.front + F.stepsRun && Math.abs(x) <= 1.6) put(x, z, '=');
  }
  const fl = T.slots['flank.L'], nave = X.massOf(F, 'nave');
  if (fl) { const A = X.flankAt(T); for (const s of [-1, 1]) put(s * A.x, A.z - .5, FLANK_GLYPH[fl]); }
  return g.map(r => '    ' + r.join('').replace(/\s+$/, '')).filter(l => l.trim());
}

const n1 = x => (Math.round(x * 10) / 10).toFixed(1);
function describe(T, brief) {
  const out = [], F = T.frame, S = T.style, O = XO.get(S.order), H = X.heights(T), P = X.PARTS, nm = k => T.slots[k] ? P[T.slots[k]].name : 'none';
  out.push(T.id + '   ' + T.wealth + '   ' + (O ? O.order + ' (' + O.key + ')' : 'no Order') + '   plan ' + F.kind + ', ' + S.family + ' detail, ' + S.skin + ' skin' + (S.site !== 'town' ? ', in ' + S.site : ''));
  out.push('lot ' + T.lot.w + ' x ' + T.lot.d + ' m; footprint ' + n1(F.span) + ' x ' + n1(F.depth) + ' m on a ' + n1(F.plinth) + ' m plinth; tip ' + n1(H.crownTip) + ' m; ' + T.tris + ' triangles (est.); ' + X.seats(T) + ' seats');
  out.push('crown: ' + nm('crown') + '. front: ' + nm('front') + '. flankers: ' + nm('flank.L') + (T.slots['flank.L'] ? ' (' + n1(H.flankTop) + ' m)' : '') + '. nave roof: ' + nm('crown.nave') + '. band: ' + nm('sanctum.band') + '.');
  out.push('');
  for (const l of elevation(T)) out.push(l);
  if (brief) { const Sh = X.shrine(T); out.push('    on the throne: ' + Sh.focus.name + ' (' + Sh.throne + ' steps)'); out.push(''); return out; }
  out.push(''); for (const l of plan(T)) out.push(l); out.push('');
  out.push('rooms');
  for (const r of X.program(T)) out.push('  ' + (r.name + (r.level ? ' (level ' + r.level + ')' : '')).padEnd(28) + r.kind.padEnd(15) + (n1(r.rect.w) + ' x ' + n1(r.rect.d)).padEnd(12) + (n1(r.h) + ' m high').padEnd(12) + String(Math.round(r.area)).padStart(4) + ' m2   from the ' + r.access);
  const wins = {}, appr = [];
  for (const k in T.slots) { const kind = X.slotKind(k); if (kind === 'window' || kind === 'stack') wins[P[T.slots[k]].name] = (wins[P[T.slots[k]].name] || 0) + 1; if (kind === 'approach' || kind === 'stair') appr.push(P[T.slots[k]].name); }
  out.push('windows: ' + (Object.keys(wins).map(k => wins[k] + ' x ' + k).join(', ') || 'none') + '.');
  out.push('approach: ' + appr.join(', ') + '.');
  if (O) out.push('the Order\'s: ' + O.touches.join('; ') + '.');
  const Sh = X.shrine(T);
  out.push('');
  out.push('the sanctum (lavish ' + Sh.lavish + ')');
  out.push('  on the throne   ' + Sh.focus.name + (Sh.focus.what ? ': ' + Sh.focus.what : '') + (Sh.focus.piece ? '' : '   [piece owed]'));
  out.push('  throne          ' + Sh.throne + ' steps');
  out.push('  behind it       ' + Sh.back);
  out.push('  before it       ' + Sh.offer);
  if (Sh.flank) out.push('  either side     ' + Sh.flank);
  if (Sh.cols) out.push('  columns         ' + Sh.cols + ', ' + Sh.wrap + ' wrap');
  out.push('  overhead        ' + Sh.ceil);
  out.push('  light           ' + Sh.light);
  out.push('  floor           ' + Sh.floor);
  out.push('the nave: ' + Sh.nave.seats + ' seats (' + Sh.nave.seating + ')' + (Sh.nave.cols ? ', ' + Sh.nave.cols + ' columns' + (Sh.wrap ? ' in ' + Sh.wrap : '') : '') + (Sh.nave.walls ? ', ' + Sh.nave.walls : '') + ', ' + Sh.nave.light + '.');
  if (O) { const R = X.program(T).find(r => r.role === 'devotion'); out.push('the ' + O.room.name + (R ? ' (' + Math.round(R.area) + ' m2)' : '') + ': ' + O.room.what + '.'); }
  out.push('catalog pieces: ' + Sh.pieces.join(', ') + '.');
  const v = X.validate(T); out.push(v.length ? 'RULES BROKEN: ' + v.join('; ') : 'rules: all kept.');
  out.push('');
  return out;
}

/* a small seed is hashed first: core/rand's nearby seeds correlate, and people type 1, 2, 3 */
const base = { seed: KRAND.hash(0x7e3a, opt.seed == null ? 7 : +opt.seed), id: 'xtmp-' + (opt.seed == null ? 7 : +opt.seed), tier: opt.tier || 'temple', site: opt.site || 'town', plan: opt.plan };
const list = opt.orders ? [null].concat(XO.keys) : [opt.order || null];
for (const order of list) {
  if (order && !XO.get(order)) { console.error('no Order ' + order + ' (one of ' + XO.keys.join(', ') + ')'); process.exit(2); }
  const T = X.temple(Object.assign({}, base, { order }));
  if (opt.json) console.log(JSON.stringify(T, null, 1));
  else console.log(describe(T, opt.brief).join('\n'));
}
