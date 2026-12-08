// prefix: fu
// ================================================================= FULCRUM - host api: the page's own checks ([web])
KHOST.cam.maxR = 2600;
if (qs.get('night') === '1') nightSet(true);

/* what verify.py --assert reads: the plan, the fill against the kit's own footprints, the water and the works */
function fuChecks() {
  var H = KCITY.hex, R = [], F = FU.F, S = FU.S;
  /* a modular house's def declares its frames' whole lot, the yard with it (88r: 14.2 by 15.6 for a common house); what stands on
     Fulcrum's lot is the frame's plan, so a modular key is measured by the largest plan its drawn records hold (ETMOD's frame: the
     hex's corners and flats, a canal house's rect, a palace's podium; the approach stair and a Deco bay on top) */
  var modPlan = {};
  REG.forEach(function (r) {
    var F = r.etmod && r.etmod.frame; if (!F) return;
    var w = 0, d = 0, bay = F.decoBay ? F.decoBay.proj : 0;
    if (F.hex) { w = 2 * F.hex.R; d = 2 * F.hex.ap; }
    if (F.rect) { w = Math.max(w, F.rect.w); d = Math.max(d, F.rect.d); }
    if (F.podium) { w = Math.max(w, F.podium.w); d = Math.max(d, F.podium.d); }
    w += 2 * bay; d += 1.2 + 2 * bay;
    var m = modPlan[r.key] || (modPlan[r.key] = { w: 0, d: 0 });
    m.w = Math.max(m.w, w); m.d = Math.max(m.d, d);
  });
  var dims = function (k) { var m = modPlan[k], d = DEFS[k]; return m ? { w: m.w, d: m.d, h: d.h } : d ? { w: d.w, d: d.d, h: d.h } : null; };
  var bad = H.fillCheck(S, F, { dims: dims });
  R.push({ name: 'fill-rules', ok: bad.length === 0, detail: bad.length ? bad.slice(0, 6).join(' | ') : F.sites.length + ' sites on ' + F.combs.length + ' combs pass KCITY.hex.fillCheck against the kit’s declared footprints' });
  var placed = REG.filter(function (r) { return r.cls === 'building'; }).length;
  R.push({ name: 'every-site-drawn', ok: placed === F.sites.length, detail: placed + ' buildings drawn of ' + F.sites.length + ' sites' });
  var wetS = F.sites.filter(function (s) { var d = dims(s.key); return FU.edge(s.x, s.z) < Math.max(d.w, d.d) / 2 + (s.kind === 'lot' ? 0 : 1); });
  R.push({ name: 'no-site-on-water', ok: wetS.length === 0, detail: wetS.length ? wetS.slice(0, 5).map(function (s) { return s.id + ' ' + s.key; }).join(', ') : 'every building stands clear of the water’s edge; the nearest ' + Math.min.apply(null, F.sites.map(function (s) { return FU.edge(s.x, s.z); })).toFixed(1) + ' m from it' });
  var g = {}; F.combs.forEach(function (c) { g[c.grammar] = (g[c.grammar] || 0) + 1; });
  R.push({ name: 'ward-grammars', ok: g.store === 1 && g.market === 1 && g.tower === 1 && g.garden === 1 && g.dense === 2 && (g.comb || 0) >= 1, detail: Object.keys(g).sort().map(function (k) { return k + ' ' + g[k]; }).join(', ') });
  var rings = F.sites.filter(function (s) { return s.kind === 'block'; }), rr = REG.filter(function (r) { return r.key === 'et_mod_comb'; });
  var rbad = rr.filter(function (r) { return !r.etcomb || ETCOMB.validate(r.etcomb).length; }), hh = 0; rr.forEach(function (r) { if (r.etcomb) hh += r.etcomb.need.households; });
  var gs = REG.filter(function (r) { return r.key === 'et_mod_granary'; }), gt = 0, gbad = 0;
  gs.forEach(function (r) { if (!r.etgran || ETGRAN.validate(r.etgran).length) gbad++; else gt += r.etgran.need.grainT; });
  /* a head eats 165 kg of grain-equivalent a year (godot/krator/sim/params.json, the rural base): what the store is to the ward */
  R.push({ name: 'granary', ok: gs.length === 1 && !gbad && gt >= 1800, detail: gs.length + ' comb granary by the landing, ' + gt + ' t of grain in seven bins: ' +
    (gt * 1000 / 165 / Math.max(1, F.count.people)).toFixed(1) + ' years of the ward’s ' + F.count.people + ' at 165 kg a head a year' });
  R.push({ name: 'dense-combs', ok: rings.length === 6 && rr.length === 6 && !rbad.length, detail: rings.length + ' comb houses laid, ' + rr.length + ' drawn, each a valid ETCOMB record: ' + hh + ' households in their rings' });
  var towers = F.sites.filter(function (s) { return s.key === 'et_tower_suite'; }), tr = REG.filter(function (r) { return r.key === 'et_tower_suite'; });
  R.push({ name: 'suite-tower', ok: towers.length === 1 && tr.length === 1 && tr[0].bbox.mx[1] - tr[0].bbox.mn[1] > 30 && tr[0].bbox.mx[1] <= ETTOWER.CAP_H + 6,
    detail: tr.length ? 'one suite tower, ' + (tr[0].bbox.mx[1] - tr[0].bbox.mn[1]).toFixed(1) + ' m to its finial (the cap ' + ETTOWER.CAP_H + ' m to the roof)' : 'none drawn' });
  R.push({ name: 'waters-drawn', ok: FU_DRAWN.water.length === FU.reaches.length + FU.forks.length && FU.reaches.length >= 5 && FU.forks.length >= 4,
    detail: FU.reaches.length + ' reaches and ' + FU.forks.length + ' basins as still sheets at ' + FU.level.water + ' m; ' + FU_DRAWN.quayPieces + ' quay wall pieces' });
  R.push({ name: 'bridges-and-landing', ok: FU_DRAWN.bridges.length === FU.bridges.length && FU.bridges.length >= 4 && FU_DRAWN.vessels.length >= 2 && FU_DRAWN.vessels.every(function (v) { return v.edge < -0.5; }),
    detail: FU_DRAWN.bridges.length + ' bridges, ' + FU.landings.length + ' landing, ' + FU_DRAWN.vessels.map(function (v) { return v.key + ' ' + (-v.edge).toFixed(1) + ' m inside the water'; }).join(', ') });
  var far = 0; F.sites.forEach(function (s) { var d = 1e9; FU.landings.forEach(function (L) { d = Math.min(d, Math.hypot(s.x - L.x, s.z - L.z)); }); far = Math.max(far, d); });
  R.push({ name: 'landing-reach', ok: far <= 300, detail: 'the farthest building is ' + far.toFixed(0) + ' m from the landing (300 m: PLAN.md section 12)' });
  R.push({ name: 'people', ok: F.count.people > 1000 && F.count.people < 2600, detail: F.count.people + ' people and ' + F.count.jobs + ' jobs on ' + F.combs.length + ' combs and ' + (FU.ward.area / 1e4).toFixed(2) + ' ha: ' + Math.round(F.count.people / F.combs.length) + ' a comb (the belt needs 148 a comb to hold its 52,000: PLAN.md section 6)' });
  return R;
}
window._api = Object.assign(window._api || {}, { fu: FU, fuChecks: fuChecks, fuDrawn: FU_DRAWN, view: function (name) { return KHOST.go(name); } });
