// ================================================================= 88y. DILIHAN FRONTIER SHEET MATERIAL LIBRARY
// [web]. Binds Dilihan's packed sets (kits/dilihan/materials.json: the fired brick, tile and mortar) and the north-basin
// families (kits/north-basin/materials.json, the 'northbasin' pack: adobe, clinker, plaster, reed, poplar, salvage, tarp, dung ...)
// onto MAT in place before 90-vsheet-scene.js builds the frontier rows (88u's MAT.nb* keys take their family by alias).

const DLF_MATLIB = KMAT.bindMat('dilihan', MAT, { tile: KMAT.ANCIENT_TILES });
const DLF_NB_ALIAS = (function () { const a = {}; for (const f in DLF_FAM) a[DLF_MAT[f]] = f; a.nbTimber = 'poplar'; return a; })();
const DLF_NBLIB = KMAT.bindMat('northbasin', MAT, { alias: DLF_NB_ALIAS });
function dlfMatHook(m, L) {
  const h = [];
  if (m.userData.uvK) h.push('world-uv');
  if (m.userData.lib && L && L.breakup) h.push('breakup');
  if (MAT.glass && (m === MAT.glass || m.onBeforeCompile === MAT.glass.onBeforeCompile)) h.push('glass');
  return h.length ? h.join('+') : null;
}
(function dlfMatRecords() {
  const recs = {};
  for (const k in MAT) {
    const m = MAT[k];
    if (!m || !m.isMeshStandardMaterial) continue;
    const nb = !!DLF_NBLIB[k];
    const L = m.userData.lib ? (nb ? KMAT.packed('northbasin', DLF_NB_ALIAS[k]) : KMAT.packed('dilihan', k)) : null;
    const K = m.userData.uvK || 0;
    recs[k] = {
      id: (nb ? 'northbasin.' : 'dilihan.') + k,
      family: k,
      colour: '#' + m.color.getHexString(),
      scale: L ? L.scale.slice() : (K ? [1 / K, 1 / K] : [1, 1]),
      tint: L ? (L.tint === 0) : true,
      roughness: Math.min(1, m.roughness),
      metal: Math.min(1, m.metalness),
      specular: L && L.specular != null ? L.specular : 0.5,
      emissive: m.emissive && m.emissiveIntensity > 0 && m.emissive.getHex() ? '#' + m.emissive.getHexString() : null,
      doubleSided: m.side === THREE.DoubleSide,
      breakup: L && L.breakup ? L.breakup : null,
      lib: L ? L.lib : null,
      bake: !L && !!m.map,
      hook: dlfMatHook(m, L),
      note: L ? 'library set ' + L.lib + ', tint keep ' + L.tint : (m.map ? 'procedural map' : 'untextured')
    };
  }
  KMAT.adapter('dilihan', recs);
  window._materials = KMAT.table('dilihan');
})();
