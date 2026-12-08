/* ======================================================================
   kits/korona 90-kor-sheet.js ([web] — Sheet layout, detail maps, inspector & window._kit probe)
   Builds all 20 Korona & Silkhead ASSET definitions across the 4 sub-tradition rows,
   applies packed library detail maps (KF_API.detailize), caps lamps, and exposes window._kit.
   ====================================================================== */
(function () {
  if (/[?&]tex=0/.test(location.search)) KF_API.setTextures(false);

  const korAll = ASSETS.filter(function (A) { return A.culture === 'korona'; });
  const rows = KOR_ROWS.map(function (R) {
    return {
      id: R.id,
      title: R.title,
      list: R.keys.map(function (k) { return ASSET_BY_KEY[k]; }).filter(Boolean)
    };
  });

  const out = {
    ready: false,
    keys: korAll.map(function (A) { return A.key; }),
    built: [],
    errors: [],
    rows: [],
    nanMeshes: 0,
    untextured: [],
    badMetals: []
  };

  let z = 0, tris = 0;
  rows.forEach(function (R) {
    let x = 0, depth = 0;
    R.list.forEach(function (A) {
      const nv = Math.min(3, (A.variants == null ? 1 : A.variants));
      for (let v = 0; v < nv; v++) {
        const dm = entryDims(A, v);
        const w = Math.max(dm.w, 4), d = Math.max(dm.d, 4);
        const cx = x + w / 2, cz = z + d / 2;
        let g = null;
        try {
          g = buildAsset(A.key, cx, cz, 0, { variant: v, seed: 101 + v, y: 0 });
        } catch (e) {
          out.errors.push(A.key + ': ' + (e && e.message || e));
        }
        if (g && g.userData.error) out.errors.push(A.key + ': ' + g.userData.error);
        if (g) {
          g.traverse(function (m) {
            if (!m.isMesh) return;
            m.userData.furniture = true;
            const pos = m.geometry && m.geometry.attributes && m.geometry.attributes.position;
            if (pos) {
              for (let i = 0; i < pos.array.length; i++) {
                if (!Number.isFinite(pos.array[i])) { out.nanMeshes++; break; }
              }
            }
            const mt = m.material;
            if (!mt || mt.isMeshLambertMaterial || !(mt.userData && (mt.userData.family || mt.userData.texFamily))) {
              out.untextured.push(A.key + '#v' + v);
            } else {
              const fam = mt.userData.family || '', tfam = mt.userData.texFamily || '';
              if (R.id === 'tepui' && (mt.metalness > 0 || /^(metal|bronze|gold|rust)$/.test(fam) || /^(bronze|bronzePatina|brass|gold|metal|rust)$/.test(tfam))) {
                out.badMetals.push(A.key + ':' + (tfam || fam));
              }
              if (A.key === 'sh_magnet_assay' && (/^(metal|rust)$/.test(fam) || /^(metal|rust|tgRust|tgPlate)$/.test(tfam))) {
                out.badMetals.push(A.key + ':' + (tfam || fam));
              }
            }
          });
          KF_API.detailize(g);
          const M = measureInstance(g);
          tris += M.tris;
          out.built.push({
            key: A.key,
            v: v,
            sub: R.id,
            w: +M.w.toFixed(2),
            d: +M.d.toFixed(2),
            h: +M.h.toFixed(2),
            decl: { w: dm.w, d: dm.d, h: dm.h },
            min: M.min ? [+(M.min.x - cx).toFixed(2), +M.min.y.toFixed(2), +(M.min.z - cz).toFixed(2)] : null,
            max: M.max ? [+(M.max.x - cx).toFixed(2), +M.max.y.toFixed(2), +(M.max.z - cz).toFixed(2)] : null,
            tris: M.tris,
            missing: g.userData.missingFurniture || []
          });
        }
        if (v === 0) groundLabel(A.name, cx, z + d + 4);
        x += w + 10;
        depth = Math.max(depth, d);
      }
    });
    out.rows.push({ id: R.id, title: R.title, z: z, x0: 0, x1: x });
    groundLabel(R.title, -16, z + depth / 2, true);
    z += depth + 26;
  });

  const LAMPS = furnLampCap(scene);
  let lightTick = 0;
  (window._frameHooks = window._frameHooks || []).push(function () {
    if (++lightTick % 30 === 0) LAMPS.pick(camera.position);
  });

  out.lights = { total: LAMPS.total, max: LAMPS.max };
  out.tris = tris;
  out.detail = KF_API.textureInfo();
  out.hamSample = korHamParse('Sōn ko, pí no ko, sâi kǒ pàì.');
  out.ready = true;
  window._kit = out;

  document.getElementById('count').textContent = out.keys.length + ' ASSETs · ' + out.built.length + ' variants built';
  const rs = document.getElementById('rowSel');
  out.rows.forEach(function (R, i) {
    const opt = document.createElement('option');
    opt.value = i;
    opt.textContent = R.title;
    rs.appendChild(opt);
  });
  const goto = function (i) {
    const R = out.rows[i];
    ctl.target.set((R.x0 + R.x1) / 2, 5, R.z + 10);
    ctl.dist = Math.max(65, (R.x1 - R.x0) * 0.55);
    updateCamera();
  };
  rs.onchange = function () { if (rs.value !== '') goto(+rs.value); };
  if (out.rows.length) goto(0);
})();
