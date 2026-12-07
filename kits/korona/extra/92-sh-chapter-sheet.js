/* ======================================================================
   kits/korona extra/92-sh-chapter-sheet.js ([web] — the chapters page's sheet: the Order's chapterhouse at Silkhead)
   build.py --chapters puts this in place of src/90-kor-sheet.js: sh_order_chapter (extra/61-sh-chapter.js) whole, cut at the
   ground and cut at the upper storey, side by side, each a row of the "go to" list; the detail maps, the lamp cap and
   window._kit in the sheet's shape (verify.py reads the same fields; _kit.expect says how many builds this page holds), plus
   each build's structure families (the furniture apart), which verify.py holds to Silkhead's no-iron rule.
   ====================================================================== */
(function () {
  if (/[?&]tex=0/.test(location.search)) KF_API.setTextures(false);
  const A = ASSET_BY_KEY.sh_order_chapter;
  const out = { ready: false, keys: A ? [A.key] : [], built: [], errors: [], rows: [], nanMeshes: 0, untextured: [], badMetals: [],
    expect: { keys: 1, built: 3, families: 12 } };
  let x = 0, tris = 0;
  for (let v = 0; A && v < A.variants; v++) {
    const dm = entryDims(A, v), cx = x + dm.w / 2, cz = dm.d / 2;
    let g = null;
    try { g = buildAsset(A.key, cx, cz, 0, { variant: v, seed: 101 + v, y: 0 }); } catch (e) { out.errors.push(A.key + ': ' + (e && e.message || e)); }
    if (g && g.userData.error) out.errors.push(A.key + ': ' + g.userData.error);
    if (g) {
      const nStruct = g._hallStructN == null ? g.children.length : g._hallStructN;
      g.children.forEach(function (ch, i) {
        ch.traverse(function (m) {
          if (!m.isMesh) return;
          m.userData.furniture = true;
          const pos = m.geometry && m.geometry.attributes && m.geometry.attributes.position;
          if (pos) for (let k = 0; k < pos.array.length; k++) if (!Number.isFinite(pos.array[k])) { out.nanMeshes++; break; }
          const mt = m.material;
          if (!mt || mt.isMeshLambertMaterial || !(mt.userData && (mt.userData.family || mt.userData.texFamily))) { out.untextured.push(A.key + '#v' + v); return; }
          const fam = mt.userData.family || '', tfam = mt.userData.texFamily || '';
          /* Silkhead is iron-poor: no ferrous family in the structure (the catalog pieces inside are the Order's own) */
          if (i < nStruct && (/^(metal|rust|iron|steel)$/.test(fam) || /^(metal|rust|tgRust|tgPlate|iron)$/.test(tfam))) out.badMetals.push(A.key + '#v' + v + ':' + (tfam || fam));
        });
      });
      KF_API.detailize(g);
      const M = measureInstance(g);
      tris += M.tris;
      out.built.push({ key: A.key, v: v, sub: 'chapter', w: +M.w.toFixed(2), d: +M.d.toFixed(2), h: +M.h.toFixed(2), decl: { w: dm.w, d: dm.d, h: dm.h },
        min: M.min ? [+(M.min.x - cx).toFixed(2), +M.min.y.toFixed(2), +(M.min.z - cz).toFixed(2)] : null,
        max: M.max ? [+(M.max.x - cx).toFixed(2), +M.max.y.toFixed(2), +(M.max.z - cz).toFixed(2)] : null,
        tris: M.tris, furniture: (g.userData.furniture || []).length, missing: g.userData.missingFurniture || [] });
    }
    const title = A.name + ' · ' + (A.variantNames[v] || 'v' + v);
    groundLabel(A.variantNames[v] || 'v' + v, cx, dm.d + 4);
    out.rows.push({ id: 'chapter-' + v, title: title, z: 0, d: dm.d, x0: x, x1: x + dm.w });
    x += dm.w + 14;
  }
  const LAMPS = furnLampCap(scene);
  let lightTick = 0;
  (window._frameHooks = window._frameHooks || []).push(function () { if (++lightTick % 30 === 0) LAMPS.pick(camera.position); });
  out.lights = { total: LAMPS.total, max: LAMPS.max };
  out.tris = tris;
  out.detail = KF_API.textureInfo();
  out.ready = true;
  window._kit = out;
  document.getElementById('count').textContent = 'the Order\'s chapterhouse at Silkhead (HM-14) · ' + out.built.length + ' views';
  const rs = document.getElementById('rowSel');
  out.rows.forEach(function (R, i) { const opt = document.createElement('option'); opt.value = i; opt.textContent = R.title; rs.appendChild(opt); });
  const goto = function (i) {
    const R = out.rows[i];
    ctl.target.set((R.x0 + R.x1) / 2, 4, R.d / 2);
    ctl.dist = Math.max(70, (R.x1 - R.x0) * 1.05);
    updateCamera();
  };
  rs.onchange = function () { if (rs.value !== '') goto(+rs.value); };
  if (out.rows.length) goto(0);
})();
