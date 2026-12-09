/* ================================================================= TALLWALLS GODOT EXPORT ADAPTER
   [G data] Registers Tallwalls' Greenstep terrain, surface + Undergate KCITY/KCAVERN records, merged hero/cavern
   buckets, and PBR material records onto EXPORT / EXPORT_QUEUE. */

(function (R) {
  const reg = a => {
    if (typeof EXPORT !== 'undefined' && EXPORT && EXPORT.register) EXPORT.register.apply(null, a);
    else (R.EXPORT_QUEUE = R.EXPORT_QUEUE || []).push(a);
  };

  reg(['terrain', ctx => EXPORT.terrain(ctx.box || [-650, -1050, 850, 450], { h: (x, z) => tallwallsH(x, z), step: 8 }), { by: 'tallwalls' }]);

  reg(['city', ctx => {
    const C = TW_CITY.get();
    const U = TW_CAVERN.get();
    const inB = (x, z) => !ctx.box || ctx.inBox(x, z);
    return {
      settlement: TW.ID,
      name: TW.NAME,
      datum: TW.DATUM,
      worldFrame: tallwallsWorldFrame(),
      census: TW.CENSUS_TARGET,
      cavernPlan: KCITY.cavern.exportPlan(U.plan),
      lots: C.lots.concat(U.lots).filter(b => inB(b.x, b.z)).map(b => ({
        id: b.id,
        key: b.key,
        v: b.v,
        district: b.district,
        simId: b.simId,
        scaleClass: b.scaleClass,
        minDoorH: b.minDoorH,
        x: b.x,
        y: b.y,
        z: b.z,
        ry: b.ry,
        w: b.w,
        d: b.d,
        h: b.h,
        drop: b.drop,
        hero: !!b.hero,
        vacant: !!b.vacant,
        underground: !!b.underground,
        people: b.people
      })),
      ways: C.ways.map(w => ({ id: w.id, kind: w.kind, w: w.w, district: w.district, pts: w.pts }))
    };
  }, { by: 'tallwalls' }]);

  reg(['buckets', ctx => {
    const out = [], seen = {};
    if (typeof WORLD === 'undefined' || !WORLD) return out;
    WORLD.traverse(m => {
      const mk = m.userData && m.userData.mk;
      if (!m.isMesh || m.isInstancedMesh || !mk || !m.geometry || !m.geometry.index) return;
      const g = m.geometry, P = g.attributes.position.array, I = g.index.array, k = [];
      for (let t = 0; t < I.length; t += 3) {
        const a = I[t] * 3, b = I[t + 1] * 3, c = I[t + 2] * 3;
        if (!ctx.box || ctx.inBox((P[a] + P[b] + P[c]) / 3, (P[a + 2] + P[b + 2] + P[c + 2]) / 3)) k.push(I[t], I[t + 1], I[t + 2]);
      }
      if (!k.length) return;
      const idx = Uint32Array.from(k), A = {};
      for (const n of ['position', 'normal', 'uv', 'color']) {
        const at = g.attributes[n];
        if (at) A[n] = [at.array, at.itemSize];
      }
      const c = EXPORT.compact(A, idx), geo = {};
      for (const n in c.arrays) geo[n] = EXPORT.pack(c.arrays[n]);
      geo.index = EXPORT.pack(c.index);
      const n = seen[mk] = (seen[mk] || 0) + 1;
      out.push({
        id: 'b:' + KIT.pack + ':' + mk + (n > 1 ? '~' + n : ''),
        name: mk,
        kit: KIT.pack,
        label: mk,
        material: KIT.pack + ':' + mk,
        lod: null,
        triangles: idx.length / 3,
        geometry: geo,
        compacted: { vertices: c.vertices, dropped: c.dropped }
      });
    });
    return out;
  }, { by: 'tallwalls' }]);

  reg(['materials', () => {
    const out = [], seen = {};
    if (typeof WORLD === 'undefined' || !WORLD) return out;
    WORLD.traverse(m => {
      const mk = m.userData && m.userData.mk;
      if (!m.isMesh || !mk || seen[mk]) return;
      seen[mk] = 1;
      const M = m.material;
      out.push({
        id: KIT.pack + ':' + mk,
        name: mk,
        family: mk,
        source: KIT.pack,
        kind: 'standard',
        kmat: 'kmat:' + KIT.pack + ':' + mk,
        colour: '#' + (M.color ? M.color.getHexString() : 'ffffff'),
        roughness: M.roughness == null ? 1 : M.roughness,
        metal: M.metalness == null ? 0 : M.metalness,
        vertexColours: !!M.vertexColors
      });
    });
    return out;
  }, { by: 'tallwalls' }]);
})(typeof window !== 'undefined' ? window : globalThis);
