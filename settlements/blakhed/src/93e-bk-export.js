/* ================================================================= BLAKHED GODOT EXPORT ADAPTER
   [G data] Registers Blakhed's scale-model terrain, tri-kit KCITY / KHAMLET / KCAMP records, merged chunk buckets,
   and PBR material records onto EXPORT / EXPORT_QUEUE (core/export provides water, registry, atmos, and hazards). */

(function (R) {
  const reg = a => {
    if (typeof EXPORT !== 'undefined' && EXPORT && EXPORT.register) EXPORT.register.apply(null, a);
    else (R.EXPORT_QUEUE = R.EXPORT_QUEUE || []).push(a);
  };

  reg(['terrain', ctx => EXPORT.terrain(ctx.box || [-900, -900, 900, 900], { h: (x, z) => BK_GROUND.h(x, z), step: 10 }), { by: 'blakhed' }]);

  reg(['city', ctx => {
    const P = BK_PLAN || { records: [], pieces: [], ways: [], camps: [] };
    const inB = (x, z) => !ctx.box || ctx.inBox(x, z);
    return {
      settlement: 'wr.blakhed',
      name: 'Blakhed',
      pin: BK_MODEL.pin,
      census: BK_POP,
      lots: P.records.filter(b => inB(b.x, b.z)).map(b => ({
        id: b.id,
        key: b.key,
        set: b.set,
        quarter: b.quarter,
        kind: b.kind,
        x: b.x,
        y: BK_GROUND.h(b.x, b.z),
        z: b.z,
        ry: bkD(b.ry, 0),
        w: b.w,
        d: b.d,
        h: b.h,
        place: b.place || null,
        seed: b.seed == null ? null : b.seed,
        people: bkD(b.people, 0)
      })),
      pieces: P.pieces.filter(p => inB(p.x, p.z)).map(p => ({
        id: p.id,
        key: p.key,
        quarter: p.quarter,
        x: p.x,
        y: BK_GROUND.h(p.x, p.z),
        z: p.z,
        ry: bkD(p.ry, 0)
      })),
      villages: BK_VILLAGES.map(v => ({
        id: v.id,
        name: v.name,
        kind: v.kind,
        focus: v.focus,
        pop: v.census && v.census.pop != null ? v.census.pop : 0,
        records: (v.records || []).length
      })),
      toll: BK_TOLL.filter(t => inB(t.x, t.z)),
      ways: P.ways.map(w => ({ id: w.id, cls: w.cls, w: bkD(BK_TOWN.WIDTH[w.cls], 5), pts: w.pts }))
    };
  }, { by: 'city' }]);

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
      const n = seen[mk] = bkD(seen[mk], 0) + 1;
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
  }, { by: 'blakhed' }]);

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
        colour: '#' + (M && M.color ? M.color.getHexString() : 'ffffff'),
        roughness: M && M.roughness != null ? M.roughness : 0.85,
        metalness: M && M.metalness != null ? M.metalness : 0.0
      });
    });
    return out;
  }, { by: 'blakhed' }]);
})(globalThis);
