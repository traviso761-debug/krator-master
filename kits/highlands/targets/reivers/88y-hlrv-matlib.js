// ================================================================= 88y. HIGHLANDS REIVERS PAGE MATERIAL LIBRARY
// [web]. Binds the Highlands kit's packed sets (materials.json: logs, wood, woodV, shingle ...) and the north-basin families
// (kits/north-basin/materials.json, the 'northbasin' pack: basalt, rammed, adobe, plaster, turf, reed, poplar, salvage ...)
// onto MAT in place before 90-vsheet-scene.js builds the reivers rows (88r's MAT.rv* keys take their family by alias).
// A family with no packed set (diatomite, turfWall until PROMPTS-NEEDED sections 98 and 99 are delivered) keeps its colour.

const RV_MATLIB = KMAT.bindMat('highlands', MAT, { tile: KMAT.ANCIENT_TILES });
const RV_NB_ALIAS = (function () { const a = {}; for (const f in RV_FAM) a[RV_MAT[f]] = f; return a; })();
const RV_NBLIB = KMAT.bindMat('northbasin', MAT, { alias: RV_NB_ALIAS });
/* the bound basalt takes its colour from the set (kits/north-basin's tint, 3a13957fd): 88r's fallback colour 0x3c3a38 (near black
   in linear) would multiply the map and draw the stone black. The other families keep their colour as the set's tint */
if (RV_NBLIB.rvBasalt && MAT.rvBasalt) MAT.rvBasalt.color.setRGB(1, 1, 1);
(function rvMatRecords() {
  const recs = {};
  for (const k in MAT) {
    const m = MAT[k];
    if (!m || !m.isMeshStandardMaterial) continue;
    const nb = !!RV_NBLIB[k], bound = nb || !!RV_MATLIB[k];
    const L = bound ? (nb ? KMAT.packed('northbasin', RV_NB_ALIAS[k]) : KMAT.packed('highlands', k)) : null;
    const K = m.userData.uvK || 0;
    recs[k] = {
      id: (nb ? 'northbasin.' : 'highlands.') + k,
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
