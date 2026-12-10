#!/usr/bin/env python3
"""Headless WebGL check for the Dilihan vassal-city kit sheet (kits/dilihan/build.py; on kits/iziz-vernacular/sheet_verify.py
and tools/harness.py):

    python3 kits/dilihan/verify.py kits/dilihan/dist/dilihan.html --assert --size 960x600 --out kits/dilihan/shots
    python3 kits/dilihan/verify.py kits/dilihan/dist/dilihan-halls.html --assert   # the Order's chapterhouse (build.py --halls)
    python3 kits/dilihan/verify.py kits/dilihan/dist/dilihan-frontier.html --assert   # the north-basin homesteads (build.py --frontier)
"""
import os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'tools'))
import harness                                     # noqa: E402  (imported at top: watchdog + verify cache)
sys.path.insert(0, os.path.join(HERE, '..', 'iziz-vernacular'))
import sheet_verify                                # noqa: E402

DEFAULT_VIEWS = (
    'Opening|Overview|Dwellings|Markets and Monsoon Workshops|Civic, Garrison and Fortifications|'
    'Mixed Street - Dilihan and Iziz Vernacular|'
    'U-Plan Courtyard Brick House — eye level|Peristyle Impluvium Villa — eye level|Malqaf Brick Cooling Baths — eye level'
)

EXTRA_JS = r"""() => {
  const R = [];
  const isMod = typeof SHEET !== 'undefined' && SHEET.build === 'dilihan-modular';
  /* 1. All dil_* VERN.def buildings registered with culture: 'iziz', style: 'dilihan' */
  const dilKeys = Object.keys(VERN.defs).filter(k => /^dil_/.test(k));
  const badTag = dilKeys.filter(k => {
    const t = VERN.defs[k].tags || {};
    return t.culture !== 'iziz' || t.style !== 'dilihan' || !t.wealth || !t.type || !t.type.length;
  });
  const wantDefs = isMod ? 31 : 28;
  R.push({
    name: 'dilihan-defs',
    ok: dilKeys.length === wantDefs && badTag.length === 0,
    detail: dilKeys.length + '/' + wantDefs + ' dil_* defs registered, badTag=' + badTag.length
  });

  /* 2. Kiln-brick, mortar, laterite & terracotta tile PBR materials bound */
  const dlMats = ['dlBrick', 'dlBrickDeep', 'dlBrickBand', 'dlBrickOchre', 'dlLaterite', 'dlMortar', 'dlTile'];
  const unbound = KMAT.mode === 'lib' ? dlMats.filter(k => !MAT[k] || !MAT[k].userData || !MAT[k].userData.lib) : [];
  R.push({
    name: 'dilihan-brick-pbr-materials',
    ok: unbound.length === 0,
    detail: unbound.length ? 'unbound MAT: ' + unbound.join(', ') : dlMats.length + ' Jimjam-kin brick/terracotta/mortar sets active'
  });

  /* 3. Mixed Street overlap & footprint separation check across all 4 rows */
  const overlaps = [];
  for (let i = 0; i < SITES.length; i++) {
    const a = SITES[i], da = VERN.defs[a.key];
    for (let j = i + 1; j < SITES.length; j++) {
      const b = SITES[j], db = VERN.defs[b.key];
      const dx = Math.abs(a.x - b.x), dz = Math.abs(a.z - b.z);
      if (dx < (da.w + db.w) * 0.5 - 0.05 && dz < (da.d + db.d) * 0.5 - 0.05) {
        overlaps.push(a.key + '<>' + b.key);
      }
    }
  }
  const mixedRow = SHEET_ROWS.find(r => r.family.indexOf('Mixed Street') === 0);
  const rowKeys = mixedRow ? mixedRow.keys.map(k => typeof k === 'string' ? k : k.key) : [];
  const mixedDil = rowKeys.filter(k => /^dil_/.test(k)).length;
  const mixedVern = rowKeys.filter(k => /^vern_/.test(k)).length;
  const minDil = isMod ? 4 : 6, minVern = isMod ? 3 : 6;
  R.push({
    name: 'mixed-street-cohesion-and-zero-overlaps',
    ok: overlaps.length === 0 && mixedDil >= minDil && mixedVern >= minVern,
    detail: 'overlaps=' + overlaps.length + ', mixedStreet=(' + mixedDil + ' dil_* + ' + mixedVern + ' vern_*)'
  });

  /* 5. Boatmurder and the wreck camps (D5): the town passes DLFBM.check (rooms in their hulls, gangways on decks, every hulk
     reached from the gate, no house on another or on the pile), every settler house and camp house is a valid record, and the
     whole fits its def's footprint */
  const tb = [];
  for (const T of (typeof DLF_TOWNS !== 'undefined' ? DLF_TOWNS : [])) {
    if (T.check.length) tb.push(T.key + ': ' + T.check.slice(0, 2).join('; '));
    for (const h of T.rec.houses) { const H = h.house || DLFMOD.house(h.opts), v = DLFMOD.validate(H); if (v.length) tb.push(T.key + ' house: ' + v[0]); }
    const b = NBHULK.bounds(T.plan.prims), d = VERN.defs['dil_fr_' + T.kind];
    if (Math.max(-b.x0, b.x1) > d.w / 2 || Math.max(-b.z0, b.z1) > d.d / 2) tb.push(T.key + ': larger than its def');
  }
  const nt = typeof DLF_TOWNS !== 'undefined' ? DLF_TOWNS.length : 0;
  R.push({ name: 'boatmurder-town', ok: nt === 3 && tb.length === 0, detail: nt + ' towns and camps, ' + tb.length + ' faults' + (tb.length ? ': ' + tb.slice(0, 3).join(' | ') : '') });
  return R;
}"""

FRONTIER_VIEWS = ('Overview|Poor - vault rows on the steppe|Poor - claims of one cell in mud, reed or plate|'
                  'Middle - vault rows on the bench above the bed|Middle and rich - dome courts|Hulk steads on the strandline|Reed houses by the lake|'
                  'Wind towers on the east bed and muster towers on the bench|Civic - fire house, muster hall, granary yard, hulk hall|'
                  'Hull-Breaker wreck camps|Boatmurder - the pile and its settlers')
FRONTIER_JS = r"""() => {
  const R = [];
  /* 1. the three frontier defs, tagged */
  const keys = Object.keys(VERN.defs).filter(k => /^dil_fr_/.test(k));
  const badTag = keys.filter(k => { const t = VERN.defs[k].tags || {}; return t.culture !== 'iziz' || t.style !== 'dilihan-frontier' || !t.wealth; });
  R.push({ name: 'frontier-defs', ok: keys.length === 6 && badTag.length === 0, detail: keys.length + '/6 dil_fr_* defs, badTag=' + badTag.length });
  /* 2. every house drawn is a valid record, planned and drawn with no bad instance */
  const bad = [];
  for (const P of DLF_PLACED) {
    const v = DLFMOD.validate(P.house).concat(P.house.interior && P.house.interior.bodies.some(b => !b.doors.length) ? ['a room with no door'] : []);
    if (v.length) bad.push(P.key + ': ' + v.slice(0, 2).join('; '));
    if (!P.plan.prims.length) bad.push(P.key + ': no primitives');
  }
  const nbad = typeof TSTAT !== 'undefined' && TSTAT.bad ? TSTAT.bad.filter(b => /^dlf_/.test(b.item)).length : 0;
  R.push({ name: 'frontier-houses-valid', ok: DLF_PLACED.length >= 46 && bad.length === 0 && nbad === 0,
    detail: DLF_PLACED.length + ' houses, ' + bad.length + ' invalid, ' + nbad + ' bad instances' + (bad.length ? ': ' + bad.slice(0, 3).join(' | ') : '') });
  /* 3. the north-basin families bound from the library (the two Meshy sets are not delivered yet) */
  const fams = ['adobe', 'clinker', 'plaster', 'reed', 'poplar', 'salvage', 'tarp', 'dung'];
  const unbound = KMAT.mode === 'lib' ? fams.filter(f => { const m = MAT[DLF_MAT[f]]; return !m || !m.userData || !m.userData.lib; }) : [];
  R.push({ name: 'northbasin-materials', ok: unbound.length === 0, detail: unbound.length ? 'unbound: ' + unbound.join(', ') : fams.length + ' north-basin sets bound' });
  /* 4. no two houses overlap on the sheet */
  const ov = [];
  for (let i = 0; i < SITES.length; i++) for (let j = i + 1; j < SITES.length; j++) {
    const a = SITES[i], b = SITES[j], da = VERN.defs[a.key], db = VERN.defs[b.key];
    if (Math.abs(a.x - b.x) < (da.w + db.w) * .5 - .05 && Math.abs(a.z - b.z) < (da.d + db.d) * .5 - .05) ov.push(a.key + '<>' + b.key);
  }
  /* and every house's lot fits its def's footprint */
  const big = DLF_PLACED.filter(P => { const d = VERN.defs['dil_fr_' + (P.house.civic ? 'civic' : P.house.wealth)], L = P.plan.lot; return L.x1 - L.x0 > d.w + .01 || L.z1 - L.z0 > d.d + .01; });
  R.push({ name: 'frontier-zero-overlaps', ok: ov.length === 0 && big.length === 0, detail: 'overlaps=' + ov.length + ', lots larger than the def=' + big.length + (big.length ? ' (' + big.slice(0, 3).map(P => P.key).join(', ') + ')' : '') });
  /* 5. Boatmurder and the wreck camps (D5): the town passes DLFBM.check (rooms in their hulls, gangways on decks, every hulk
     reached from the gate, no house on another or on the pile), every settler house and camp house is a valid record, and the
     whole fits its def's footprint */
  const tb = [];
  for (const T of (typeof DLF_TOWNS !== 'undefined' ? DLF_TOWNS : [])) {
    if (T.check.length) tb.push(T.key + ': ' + T.check.slice(0, 2).join('; '));
    for (const h of T.rec.houses) { const H = h.house || DLFMOD.house(h.opts), v = DLFMOD.validate(H); if (v.length) tb.push(T.key + ' house: ' + v[0]); }
    const b = NBHULK.bounds(T.plan.prims), d = VERN.defs['dil_fr_' + T.kind];
    if (Math.max(-b.x0, b.x1) > d.w / 2 || Math.max(-b.z0, b.z1) > d.d / 2) tb.push(T.key + ': larger than its def');
  }
  const nt = typeof DLF_TOWNS !== 'undefined' ? DLF_TOWNS.length : 0;
  R.push({ name: 'boatmurder-town', ok: nt === 3 && tb.length === 0, detail: nt + ' towns and camps, ' + tb.length + ' faults' + (tb.length ? ': ' + tb.slice(0, 3).join(' | ') : '') });
  return R;
}"""

if __name__ == '__main__':
    if any(os.path.basename(a).startswith('dilihan-frontier') for a in sys.argv[1:]):   # build.py --frontier (PLAN-FRONTIER.md D1)
        if '--views' not in sys.argv and '--all-views' not in sys.argv and '--cam' not in sys.argv:
            sys.argv.extend(['--views', FRONTIER_VIEWS])
        sheet_verify.run('dilihan', census=False, extra=FRONTIER_JS)
        sys.exit(0)
    if any(os.path.basename(a).startswith('dilihan-halls') for a in sys.argv[1:]):   # build.py --halls (kits/iziz-vernacular/hall_verify.py)
        import hall_verify
        sheet_verify.run('dilihan', extra=hall_verify.hall_js('DLHALL', chapters=True))
        sys.exit(0)
    is_mod_arg = any('dilihan-modular' in a for a in sys.argv[1:])
    mod_views = (
        'Overview|Poor — Dogtrot Cottages & Jali Pergola Workyards|'
        'Middle — Impluvium Courtyards, Sleeping Verandas & Wind-Wells|'
        'Rich — Peristyle Impluvium Villas & Malqaf Factor Manors|'
        'Mixed Street — Dilihan & Iziz Vernacular (detailMix)'
    )
    if '--views' not in sys.argv and '--all-views' not in sys.argv and '--cam' not in sys.argv:
        sys.argv.extend(['--views', mod_views if is_mod_arg else DEFAULT_VIEWS])
    sheet_verify.run('dilihan', census=not is_mod_arg, extra=EXTRA_JS)
