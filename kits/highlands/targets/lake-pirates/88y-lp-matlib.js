// ================================================================= 88y. LAKE PIRATES PAGE MATERIAL LIBRARY
// [web]. As the frontier page's 88y (targets/frontier/88y-hlfr-matlib.js): binds the Highlands kit's packed sets, the
// north-basin families (the 'northbasin' pack) and the lake pirates' own (kits/highlands/lake-pirates/materials.json, the
// 'lakepirates' pack: bronze, tar, rope, oilskin, soda) onto MAT in place before 90-vsheet-scene.js builds the rows.
// Nets and the lake water keep their colours (no set: fibre.net is a cut-out card).

const LP_MATLIB = KMAT.bindMat('highlands', MAT, { tile: KMAT.ANCIENT_TILES });
const LP_NB_ALIAS = (function () { const a = {}; for (const f in HLF_FAM) a[HLF_MAT[f]] = f; return a; })();
const LP_NBLIB = KMAT.bindMat('northbasin', MAT, { alias: LP_NB_ALIAS });
const LP_OWN_ALIAS = (function () { const a = {}; for (const f of ['bronze', 'tar', 'rope', 'oilskin', 'soda']) a[HLF_MAT[f]] = f; return a; })();
const LP_OWNLIB = KMAT.bindMat('lakepirates', MAT, { alias: LP_OWN_ALIAS });
/* a bound set takes its colour from the set: a dark fallback colour would multiply the map and draw it black (88y frontier) */
if (LP_NBLIB.hfBasalt && MAT.hfBasalt) MAT.hfBasalt.color.setRGB(1, 1, 1);
for (const k in LP_OWNLIB) if (LP_OWNLIB[k] && MAT[k]) MAT[k].color.setRGB(1, 1, 1);
(function lpMatRecords() {
  const recs = {};
  for (const k in MAT) {
    const m = MAT[k];
    if (!m || !m.isMeshStandardMaterial) continue;
    const nb = !!LP_NBLIB[k], own = !!LP_OWNLIB[k], bound = nb || own || !!LP_MATLIB[k];
    const L = bound ? (nb ? KMAT.packed('northbasin', LP_NB_ALIAS[k]) : own ? KMAT.packed('lakepirates', LP_OWN_ALIAS[k]) : KMAT.packed('highlands', k)) : null;
    const K = m.userData.uvK || 0;
    recs[k] = {
      id: (nb ? 'northbasin.' : own ? 'lakepirates.' : 'highlands.') + k,
      family: k,
      colour: '#' + m.color.getHexString(),
      scale: L ? L.scale.slice() : (K ? [1 / K, 1 / K] : [1, 1]),
      tint: true,
      roughness: Math.min(1, m.roughness),
      metal: Math.min(1, m.metalness),
      lib: L ? L.lib : null,
      bake: !L && !!m.map,
      hook: K ? 'world-uv' : null,
      note: L ? 'library set ' + L.lib + ', tint keep ' + L.tint : (m.map ? 'procedural map' : 'untextured')
    };
  }
  KMAT.adapter('highlands', recs);
  window._materials = KMAT.table('highlands');
})();
