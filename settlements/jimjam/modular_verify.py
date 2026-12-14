"""The checks of Jimjam's modular-house page (dist/jimjam-modular.html; modular.py, PLAN-MODULAR-HOUSES.md J1-J3), on the
Iziz Vernacular's sheet check (kits/iziz-vernacular/sheet_verify.py over tools/harness.py). verify.py hands a jimjam-modular
page here:

    python3 settlements/jimjam/verify.py settlements/jimjam/dist/jimjam-modular.html --assert [--interiors]
"""
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'kits', 'iziz-vernacular'))
import sheet_verify                                # noqa: E402

VIEWS = ('Overview|Poor - chawls of the lotus and avenue wards (galleries, an outside stair, 3 to 8 households)|'
         'Middle - shophouses (arcades, a glazed shop front) and towers|'
         'Rich - havelis (four ranges round a court, jharokhas, a marble podium) and villas (a lotus tank, chhatris)|'
         'The kiln ward - potters, brickmakers and glassmakers|The strand - net lofts, boat sheds and ghat steps by the cove|'
         'The hanḍu farm belt - farmsteads with byre, threshing floor and granary')

MOD_JS = r"""() => {
  const R = [];
  /* 1. the three defs, tagged as Jimjam's */
  const keys = Object.keys(VERN.defs).filter(k => /^jj_mod_/.test(k));
  const badTag = keys.filter(k => { const t = VERN.defs[k].tags || {}; return t.culture !== 'jimjam' || t.style !== 'jimjam-modular' || !t.wealth; });
  R.push({ name: 'jjmod-defs', ok: keys.length === 3 && badTag.length === 0, detail: keys.length + '/3 jj_mod_* defs, badTag=' + badTag.length });
  /* 2. every house drawn is a valid record, every room with a door, no bad instance */
  const bad = [];
  for (const P of JJM_PLACED) {
    const v = JJMOD.validate(P.house).concat(P.house.interior.bodies.some(b => !b.doors.length) ? ['a body with no door'] : []);
    if (v.length) bad.push(P.key + ': ' + v.slice(0, 2).join('; '));
  }
  const nbad = typeof TSTAT !== 'undefined' && TSTAT.bad ? TSTAT.bad.filter(b => /^jjm_/.test(b.item)).length : 0;
  R.push({ name: 'jjmod-houses-valid', ok: JJM_PLACED.length >= 43 && bad.length === 0 && nbad === 0,
    detail: JJM_PLACED.length + ' houses, ' + bad.length + ' invalid, ' + nbad + ' bad instances' + (bad.length ? ': ' + bad.slice(0, 3).join(' | ') : '') });
  /* 3. every frame, birth-reading and state on the page; a grown house of each kind */
  const fr = new Set(JJM_PLACED.map(P => P.house.frame.kind)), fi = new Set(JJM_PLACED.map(P => P.house.style.fired)), st = new Set(JJM_PLACED.map(P => P.house.style.state));
  const miss = Object.keys(JJMOD.FRAMES).filter(f => !fr.has(f)).concat(JJMOD.FIRED.filter(f => !fi.has(f))).concat(JJMOD.STATES.filter(s => !st.has(s)));
  const grown = JJM_PLACED.filter(P => P.house.frame.grown).map(P => P.house.frame.kind);
  R.push({ name: 'jjmod-axes', ok: miss.length === 0 && grown.indexOf('chawl') >= 0 && grown.indexOf('tower') >= 0,
    detail: fr.size + ' frames, ' + fi.size + ' readings, ' + st.size + ' states, grown ' + grown.join('+') + (miss.length ? '; missing ' + miss.join(', ') : '') });
  /* 4. no black voids: every window drawn has boards, a gut pane, glass or a jali; every door a leaf */
  const open = [];
  for (const P of JJM_PLACED) for (const w of P.plan.wins) if (['shutter', 'gut', 'glass', 'jali'].indexOf(w.cover) < 0) open.push(P.key + ' ' + w.body + '.' + w.face + '.' + w.s);
  const leaves = typeof KDOOR !== 'undefined' ? KDOOR.list.length : 0, want = JJM_PLACED.reduce((a, P) => a + P.plan.doors.length, 0);
  R.push({ name: 'jjmod-no-voids', ok: open.length === 0 && leaves >= want, detail: open.length + ' uncovered windows, ' + leaves + ' door leaves for ' + want + ' doors' + (open.length ? ': ' + open.slice(0, 3).join(', ') : '') });
  /* 5. Jimjam's own sets bound from the library */
  const fams = Object.keys(JJM_MATK);
  const unbound = KMAT.mode === 'lib' ? fams.filter(f => { const m = MAT[JJM_MATK[f]]; return !m || !m.userData || !m.userData.lib; }) : [];
  R.push({ name: 'jimjam-materials', ok: unbound.length === 0, detail: unbound.length ? 'unbound: ' + unbound.join(', ') : fams.length + ' Jimjam sets bound' });
  /* 6. no two houses overlap on the sheet, and every lot fits its def's footprint */
  const ov = [];
  for (let i = 0; i < SITES.length; i++) for (let j = i + 1; j < SITES.length; j++) {
    const a = SITES[i], b = SITES[j], da = VERN.defs[a.key], db = VERN.defs[b.key];
    if (Math.abs(a.x - b.x) < (da.w + db.w) * .5 - .05 && Math.abs(a.z - b.z) < (da.d + db.d) * .5 - .05) ov.push(a.key + '<>' + b.key);
  }
  const big = JJM_PLACED.filter(P => { const d = VERN.defs['jj_mod_' + P.house.wealth], L = P.plan.lot; return L.x1 - L.x0 > d.w + .01 || L.z1 - L.z0 > d.d + .01; });
  R.push({ name: 'jjmod-zero-overlaps', ok: ov.length === 0 && big.length === 0, detail: 'overlaps=' + ov.length + ', lots larger than the def=' + big.length + (big.length ? ' (' + big.slice(0, 3).map(P => P.key + ' ' + P.house.lot.w + 'x' + P.house.lot.d).join(', ') + ')' : '') });
  /* 7. hollow houses: every planned door cut */
  const K = (globalThis.KDOORCUT || {})['jimjam-modular'], nh = JJM_PLACED.filter(P => P.hollow).length;
  R.push({ name: 'jjmod-doors-cut', ok: !VERN.interiors || (nh === JJM_PLACED.length && K && K.planned > 0 && K.uncut === 0 && K.cut === K.planned),
    detail: VERN.interiors ? nh + ' hollow houses, ' + (K ? K.cut + '/' + K.planned + ' doors cut' + (K.first.length ? ': ' + JSON.stringify(K.first.slice(0, 2)) : '') : 'no KDOORCUT') : 'interiors off' });
  return R;
}"""


def main():
    if '--views' not in sys.argv and '--all-views' not in sys.argv and '--cam' not in sys.argv:
        sys.argv.extend(['--views', VIEWS])
    sheet_verify.run('jimjam', census=False, extra=MOD_JS)
