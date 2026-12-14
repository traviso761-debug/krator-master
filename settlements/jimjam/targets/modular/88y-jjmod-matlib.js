// ================================================================= 88y. JIMJAM MODULAR SHEET MATERIAL LIBRARY
// [web]. Binds Jimjam's packed sets (settlements/jimjam/tex: the red, yellow, banded and over-fired brick, the ochre plaster, the
// marble and the terracotta tile) onto the modular drawer's MAT keys (88r's jjm*, by alias) before 90-vsheet-scene.js builds the rows.

const JJM_ALIAS = (function () { const a = {}; for (const f in JJM_MATK) a[JJM_MATK[f]] = f; return a; })();
const JJM_MATLIB = KMAT.bindMat('jimjam', MAT, { alias: JJM_ALIAS, tile: KMAT.ANCIENT_TILES });
// a bound set's colour is the map's own: the drawer's fallback colours (dark for the clinker) would multiply it to black
for (const k in JJM_MATLIB) if (JJM_ALIAS[k]) MAT[k].color.setRGB(1, 1, 1);
function jjmMatHook(m, L) {
  const h = [];
  if (m.userData.uvK) h.push('world-uv');
  if (m.userData.lib && L && L.breakup) h.push('breakup');
  if (MAT.glass && (m === MAT.glass || m.onBeforeCompile === MAT.glass.onBeforeCompile)) h.push('glass');
  return h.length ? h.join('+') : null;
}
(function jjmMatRecords() {
  const recs = {};
  for (const k in MAT) {
    const m = MAT[k];
    if (!m || !m.isMeshStandardMaterial) continue;
    const L = m.userData.lib ? KMAT.packed('jimjam', JJM_ALIAS[k] || k) : null;
    const K = m.userData.uvK || 0;
    recs[k] = {
      id: 'jimjam.' + k,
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
      hook: jjmMatHook(m, L),
      note: L ? 'library set ' + L.lib + ', tint keep ' + L.tint : (m.map ? 'procedural map' : 'untextured')
    };
  }
  KMAT.adapter('jimjam', recs);
  window._materials = KMAT.table('jimjam');
})();
