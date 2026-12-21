/* ======================================================================
   Krator Fauna: the runtime (kits/fauna/krator-fauna-runtime.js), the only thing the bundle exposes:

     KratorFauna.list()                      every entry: { key, name, group, variants, variantNames, w, d, h, breeds }
     KratorFauna.entry(key)                  the entry (data: tags, traits, yields, life, data)
     KratorFauna.build(key, { variant, breed, pose, seed })   -> a THREE.Group: one child group per PART turned about its
                                             pivot (userData.parts: { body, head, tail, jaw, earL, earR, legs:[4] }),
                                             userData { key, name, variant, breed, tags, traits, yields, life, data,
                                             anchors, tris, w, d, h }. Origin under the body on the ground, +z the snout.
     KratorFauna.animate(group, t, mode, o)  mode 'idle' | 'graze' | 'walk' | 'rest'; t seconds; o.phase offsets the herd.
                                             It only turns the part groups (and bobs the body): the geometry never changes.
     KratorFauna.profile(key, breed, pose)   the body profile a host fits tack to (the salamander's: at(t) -> {z,y,hw,hh})
     KratorFauna.lifeOf(key)                 the life layer's record: faction-free data a world gives a faction and a job
     KratorFauna.setTextures(on), textures() the library detail maps (FA_TEX, packed by fauna_bundle.py): { pending, families }
     KratorFauna.warm()                      start every detail map decoding now
   Materials are shared per family across every animal on a page (one program each). A family with a packed map gets
   it as a triplanar DETAIL map in the part's own frame (the pattern rides on a moving leg); the vertex colour keeps
   the animal's colour and the set's mean brightness is divided back out. Colours are linear (the renderer's sRGB
   output converts them).
   ====================================================================== */
const KratorFaunaAPI = (function () {
  'use strict';
  /* per family: [roughness, metalness, detail strength (0 the vertex colour alone, 1 the full map)] */
  const LOOK = { coat: [0.95, 0, 0.6], hair: [0.9, 0, 0.8], skin: [0.45, 0, 0.75], horn: [0.5, 0, 0.8], hoof: [0.6, 0, 1], eye: [0.12, 0, 1], mouth: [0.6, 0, 1], plain: [0.8, 0, 1],
    chitin: [0.35, 0.05, 0.8], membrane: [0.88, 0, 0.7], glow: [1, 0, 0], scale: [0.55, 0, 0.85], sleek: [0.7, 0, 0.55], feather: [0.85, 0, 0.7], shag: [0.95, 0, 0.75],
    fleece: [0.95, 0, 0.75], flight: [0.85, 0, 0.7], salEmber: [0.45, 0, 1], salDun: [0.45, 0, 1] };
  /* FULL COLOUR families: the packed map is the surface's colour (triplanar, as the detail maps), not a grain under the vertex
     colour; the underside (the part frame's -y faces) keeps its vertex colour (a salamander's pale belly). Without a packed map
     the vertex colours (the procedural markings) show as before. */
  const FULL = { salEmber: 1, salDun: 1 };
  /* a wing part's feathers take the flight feathers (feather.flight), the body's the plumage (feather.plumage) */
  const famOf = (fam, part) => (fam === 'feather' && /^wing/.test(part) ? 'flight' : fam);
  const MATS = {}, TEXST = { on: typeof FA_TEX !== 'undefined' && !!FA_TEX, pending: 0, families: [] }, TEXC = {};
  function detail(fam) {
    if (!TEXST.on || typeof FA_TEX === 'undefined' || !FA_TEX || !FA_TEX[fam]) return null;
    if (TEXC[fam]) return TEXC[fam];
    const L = FA_TEX[fam], t = new THREE.Texture(), img = new Image();
    t.wrapS = t.wrapT = THREE.RepeatWrapping; t.encoding = THREE.sRGBEncoding; t.anisotropy = 4;
    TEXST.pending++; img.onload = function () { t.image = img; t.needsUpdate = true; TEXST.pending--; }; img.onerror = function () { TEXST.pending--; };
    img.src = L.map; TEXST.families.push(fam);
    return (TEXC[fam] = { map: t, tile: 1 / (L.scale == null ? 0.3 : L.scale), gain: 1 / Math.max(0.05, Math.pow(L.mean == null ? 0.5 : L.mean, 2.2)) });
  }
  function material(fam) {
    if (MATS[fam]) return MATS[fam];
    const lk = LOOK[fam] || LOOK.plain;
    /* glow: unlit, its vertex colour is its light (a glint's abdomen); membrane and hair: seen from both sides (wings, locks) */
    if (fam === 'glow') return (MATS[fam] = new THREE.MeshBasicMaterial({ vertexColors: true, toneMapped: false }));
    const m = new THREE.MeshStandardMaterial({ vertexColors: true, roughness: lk[0], metalness: lk[1], side: fam === 'hair' || fam === 'membrane' || fam === 'feather' || fam === 'flight' ? THREE.DoubleSide : THREE.FrontSide });
    if (fam === 'eye') m.emissive = new THREE.Color(0x050403);
    const D = detail(fam);
    if (D) {
      m.map = D.map;
      m.onBeforeCompile = function (sh) {
        sh.uniforms.uDetTile = { value: D.tile }; sh.uniforms.uDetGain = { value: D.gain }; sh.uniforms.uDetMix = { value: lk[2] == null ? 1 : lk[2] };
        sh.vertexShader = sh.vertexShader.replace('#include <common>', '#include <common>\nvarying vec3 vFaP;varying vec3 vFaN;')
          .replace('#include <uv_vertex>', '#include <uv_vertex>\nvFaP=position;vFaN=normal;');
        sh.fragmentShader = sh.fragmentShader.replace('#include <common>', '#include <common>\nvarying vec3 vFaP;varying vec3 vFaN;uniform float uDetTile;uniform float uDetGain;uniform float uDetMix;')
          .replace('#include <map_fragment>', ['#ifdef USE_MAP', 'vec3 fW=pow(abs(normalize(vFaN))+1e-4,vec3(4.0));fW/=(fW.x+fW.y+fW.z);vec3 fP=vFaP*uDetTile;',
            'vec4 texelColor=texture2D(map,fP.zy)*fW.x+texture2D(map,fP.xz)*fW.y+texture2D(map,fP.xy)*fW.z;texelColor=mapTexelToLinear(texelColor);',
            FULL[fam] ? 'vec3 faFull=texelColor.rgb;' : 'diffuseColor.rgb*=mix(vec3(1.0),texelColor.rgb*uDetGain,uDetMix);', '#endif'].join('\n'));
        if (FULL[fam]) sh.fragmentShader = sh.fragmentShader.replace('#include <color_fragment>', ['#include <color_fragment>', '#ifdef USE_MAP',
          'diffuseColor.rgb=mix(faFull,diffuseColor.rgb,1.0-smoothstep(-0.75,-0.45,normalize(vFaN).y));', '#endif'].join('\n'));
      };
      m.customProgramCacheKey = function () { return 'fauna-det-' + fam; };
    }
    return (MATS[fam] = m);
  }
  function mesh(b, fam) {
    const g = new THREE.BufferGeometry();
    g.setAttribute('position', new THREE.Float32BufferAttribute(b.pos, 3));
    g.setAttribute('color', new THREE.Float32BufferAttribute(b.col, 3));
    g.setIndex(b.pos.length / 3 > 65535 ? new THREE.Uint32BufferAttribute(b.idx, 1) : new THREE.Uint16BufferAttribute(b.idx, 1));
    g.computeVertexNormals(); g.computeBoundingSphere();
    const m = new THREE.Mesh(g, material(fam)); m.castShadow = fam !== 'eye'; m.receiveShadow = true; m.userData.family = fam;
    return m;
  }
  /* ---- model variants: a baked model (Meshy) packed by models_pack.py into FA_MODELS, one per entry variant (entry.models:
       { variant: modelKey }). A model is a tree of nodes (each a part with its own pivot), its clips and three baked maps;
       it is built into the same shape as any animal: a Group whose userData.parts names the kit's parts (head, tail,
       leg0..N, wingL/R, wing2L/R, segN), animated by animate() from its clips: idle and rest play 'perch', walk plays 'walk',
       graze plays 'graze' (a head down) where the model has one, fly plays 'flap' (or 'glide' when o.glide). Geometry and maps are decoded once per model and shared by every build. */
  const MODELC = {};
  function buf64(s) { const b = atob(s), u = new Uint8Array(b.length); for (let i = 0; i < b.length; i++) u[i] = b.charCodeAt(i); return u.buffer; }
  function modelTex(url, srgb) {
    const t = new THREE.Texture(), img = new Image(); t.flipY = false; t.wrapS = t.wrapT = THREE.RepeatWrapping; t.anisotropy = 4; if (srgb) t.encoding = THREE.sRGBEncoding;
    TEXST.pending++; img.onload = function () { t.image = img; t.needsUpdate = true; TEXST.pending--; }; img.onerror = function () { TEXST.pending--; };
    img.src = url; return t;
  }
  /* a family (models/<family>.json, rig/family.py): one file of parts, and a species is a pick of them. This takes a pick to the shape of an ordinary packed model */
  function pickModel(F, name) {
    const p = F.picks[name], B = F.bodies[p.body], meshes = {}, nodes = [];
    const scaled = (m, s) => (s === 1 ? m : Object.assign({}, m, { min: m.min.map(x => x * s), size: m.size.map(x => x * s) }));
    const add = (n, parent, t, mesh) => { nodes.push({ name: n, parent: parent, t: t }); if (mesh) meshes[n] = mesh; };
    B.nodes.forEach(nd => { add(nd.name, nd._parent, nd.t, F.meshes[nd.name + '~' + p.body]); });
    F.swap.forEach(n => add(n, B.par[n], B.at[n], scaled(F.meshes[n + '~' + p[n]], p[n + 'Scale'] == null ? 1 : p[n + 'Scale'])));
    if (p.eyes) { const E = F.meshes['eyes~' + p.eyes + '~' + p.body]; add('eyes', 'thorax', E.at, E); }
    const ix = {}; nodes.forEach((n, i) => { ix[n.name] = i; }); nodes.forEach(n => { n.parent = n.parent == null ? -1 : ix[n.parent]; });
    const anims = {}; for (const c in B.anims) anims[c] = B.anims[c];
    let tris = 0; for (const n in meshes) tris += (meshes[n].wide ? atob(meshes[n].idx).length / 4 : atob(meshes[n].idx).length / 2) / 3;
    const rest = Object.assign({}, B.rest, { w: B.rest.w * p.scale, d: B.rest.d * p.scale, h: B.rest.h * p.scale, extent: { w: B.rest.extent.w * p.scale, d: B.rest.extent.d * p.scale, h: B.rest.extent.h * p.scale } });
    return { format: 1, key: F.key + '#' + name, group: F.group, scale: p.scale, tris: Math.round(tris), rest: rest, nodes: nodes, meshes: meshes, anims: anims, tex: F.tex[p.body], texs: F.tex, tint: p.tint, anchors: p.anchors, source: F.source, family: F.key, share: Object.keys(F.picks).length, mats: F.mats, merge: F.merge };
  }
  const famKey = k => String(k).split('#')[0];
  const faMaps = {};      /* a family's maps, decoded once however many species draw them */
  function srcMaps(fam, src, T) { const k = fam + '/' + src; if (!faMaps[k]) { const mr = modelTex(T.mr, false); faMaps[k] = { map: modelTex(T.map, true), nrm: modelTex(T.nrm, false), mr: mr }; } return faMaps[k]; }
  function familyMats(M, geo) {
    const mats = {}, one = {}, group = n => (/^abd/.test(n) ? 'abd' : /^leg/.test(n) ? 'legs' : 'body');
    for (const n in M.meshes) { const src = M.meshes[n].src, g = group(n), key = src + '|' + g;
      if (src === 'eye') { mats[n] = one.eye || (one.eye = new THREE.MeshStandardMaterial({ color: 0x0a0806, roughness: 0.12, metalness: 0 })); continue; }
      if (!one[key]) { const T = srcMaps(M.family, src, M.texs[src]); one[key] = new THREE.MeshStandardMaterial({ map: T.map, normalMap: T.nrm, metalnessMap: T.mr, roughnessMap: T.mr, metalness: 1, roughness: 1, side: THREE.DoubleSide, color: new THREE.Color(parseInt(M.tint[g], 16)).convertSRGBToLinear() }); }
      mats[n] = one[key]; }
    return mats;
  }
  function modelOf(mkey) {
    if (MODELC[mkey]) return MODELC[mkey];
    const F = typeof FA_MODELS !== 'undefined' && FA_MODELS && FA_MODELS[famKey(mkey)]; if (!F) throw new Error('KratorFauna: model ' + mkey + ' is not in this bundle');
    const M = F.family ? pickModel(F, String(mkey).split('#')[1]) : F;
    const geo = {};
    for (const n in M.meshes) {
      const m = M.meshes[n], p16 = new Uint16Array(buf64(m.pos)), pos = new Float32Array(p16.length), n8 = new Int8Array(buf64(m.nrm)), nrm = new Float32Array(n8.length), u16 = new Uint16Array(buf64(m.uv)), uv = new Float32Array(u16.length);
      for (let i = 0; i < p16.length; i++) pos[i] = m.min[i % 3] + p16[i] / 65535 * m.size[i % 3];
      for (let i = 0; i < n8.length; i++) nrm[i] = n8[i] / 127;
      for (let i = 0; i < u16.length; i++) uv[i] = u16[i] / 65535;
      const g = new THREE.BufferGeometry();
      g.setAttribute('position', new THREE.BufferAttribute(pos, 3)); g.setAttribute('normal', new THREE.BufferAttribute(nrm, 3)); g.setAttribute('uv', new THREE.BufferAttribute(uv, 2));
      g.setIndex(new THREE.BufferAttribute(m.wide ? new Uint32Array(buf64(m.idx)) : new Uint16Array(buf64(m.idx)), 1)); g.computeBoundingSphere(); geo[n] = g;
    }
    const mr = M.family ? null : modelTex(M.tex.mr, false);
    const mat = M.family ? null : new THREE.MeshStandardMaterial({ map: modelTex(M.tex.map, true), normalMap: modelTex(M.tex.nrm, false), metalnessMap: mr, roughnessMap: mr, metalness: 1, roughness: 1, side: THREE.DoubleSide });
    const clips = {};
    for (const cn in M.anims) {
      const A = M.anims[cn], tr = [];
      for (const k of A.tracks) { const t = new Float32Array(buf64(k.t)), v = new Float32Array(buf64(k.v));
        tr.push(k.path === 'quaternion' ? new THREE.QuaternionKeyframeTrack(k.node + '.quaternion', t, v) : new THREE.VectorKeyframeTrack(k.node + (k.path === 'scale' ? '.scale' : '.position'), t, v)); }
      clips[cn] = new THREE.AnimationClip(cn, A.dur, tr);
    }
    let skin = null;      /* a skinned model (M.skin, rig/pack_skinned.py): one mesh, every vertex on up to four bones (j: node indices, w: weights out of 255), stored where the rest pose puts it */
    if (M.skin) { const m = M.skin.mesh, p16 = new Uint16Array(buf64(m.pos)), pos = new Float32Array(p16.length), n8 = new Int8Array(buf64(m.nrm)), nrm = new Float32Array(n8.length), u16 = new Uint16Array(buf64(m.uv)), uv = new Float32Array(u16.length), j8 = new Uint8Array(buf64(m.j)), w8 = new Uint8Array(buf64(m.w)), sw = new Float32Array(w8.length);
      for (let i = 0; i < p16.length; i++) pos[i] = m.min[i % 3] + p16[i] / 65535 * m.size[i % 3];
      for (let i = 0; i < n8.length; i++) nrm[i] = n8[i] / 127;
      for (let i = 0; i < u16.length; i++) uv[i] = u16[i] / 65535;
      for (let i = 0; i < w8.length; i++) sw[i] = w8[i] / 255;
      const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.BufferAttribute(pos, 3)); g.setAttribute('normal', new THREE.BufferAttribute(nrm, 3)); g.setAttribute('uv', new THREE.BufferAttribute(uv, 2));
      g.setAttribute('skinIndex', new THREE.BufferAttribute(new Uint16Array(j8), 4)); g.setAttribute('skinWeight', new THREE.BufferAttribute(sw, 4));
      g.setIndex(new THREE.BufferAttribute(m.wide ? new Uint32Array(buf64(m.idx)) : new Uint16Array(buf64(m.idx)), 1)); g.computeBoundingSphere();
      g.boundingSphere.radius = Math.max(g.boundingSphere.radius, Math.max(M.rest.extent.w, M.rest.extent.d, M.rest.extent.h) / M.scale);      /* bound for the widest pose, not the rest, or a spread wing is culled at the screen's edge */
      const sm = mat.clone(); sm.skinning = true; skin = { geo: g, mat: sm }; }
    const partMat = M.family ? familyMats(M, geo) : {};      /* a part with a material of its own (M.mats: a wing card, see-through); the rest share the baked maps */
    for (const mn in (M.mats || {})) { const q = M.mats[mn], m2 = new THREE.MeshStandardMaterial({ map: modelTex(q.map, true), transparent: true, alphaTest: 0.02, depthWrite: false, metalness: 0, roughness: q.roughness == null ? 0.5 : q.roughness, side: THREE.DoubleSide }); for (const p of q.parts) partMat[p] = m2; }
    return (MODELC[mkey] = { M: M, geo: geo, mat: mat, partMat: partMat, clips: clips, skin: skin });
  }
  /* a model of many parts as one draw call (M.merge, a millipede): every part a bone, every vertex wholly its part's. The file and the gate still see parts */
  function mergedGeo(mc) {
    if (mc.merged) return mc.merged;
    const M = mc.M, at = M.nodes.map(() => null), sum = i => at[i] || (at[i] = (p => [p[0] + M.nodes[i].t[0], p[1] + M.nodes[i].t[1], p[2] + M.nodes[i].t[2]])(M.nodes[i].parent < 0 ? [0, 0, 0] : sum(M.nodes[i].parent)));
    let nv = 0, ni = 0; M.nodes.forEach(nd => { const g = mc.geo[nd.name]; if (g) { nv += g.attributes.position.count; ni += g.index.count; } });
    const pos = new Float32Array(nv * 3), nrm = new Float32Array(nv * 3), uv = new Float32Array(nv * 2), sk = new Uint16Array(nv * 4), sw = new Float32Array(nv * 4), idx = new Uint32Array(ni); let v0 = 0, i0 = 0;
    M.nodes.forEach((nd, b) => { const g = mc.geo[nd.name]; if (!g) return; const p = g.attributes.position, c = sum(b);
      for (let i = 0; i < p.count; i++) { for (let k = 0; k < 3; k++) pos[(v0 + i) * 3 + k] = p.array[i * 3 + k] + c[k]; sk[(v0 + i) * 4] = b; sw[(v0 + i) * 4] = 1; }
      nrm.set(g.attributes.normal.array, v0 * 3); uv.set(g.attributes.uv.array, v0 * 2); for (let i = 0; i < g.index.count; i++) idx[i0 + i] = g.index.array[i] + v0; v0 += p.count; i0 += g.index.count; });
    const G = new THREE.BufferGeometry(); G.setAttribute('position', new THREE.BufferAttribute(pos, 3)); G.setAttribute('normal', new THREE.BufferAttribute(nrm, 3)); G.setAttribute('uv', new THREE.BufferAttribute(uv, 2));
    G.setAttribute('skinIndex', new THREE.BufferAttribute(sk, 4)); G.setAttribute('skinWeight', new THREE.BufferAttribute(sw, 4)); G.setIndex(new THREE.BufferAttribute(idx, 1)); G.computeBoundingSphere();
    const mat = mc.mat.clone(); mat.skinning = true; return (mc.merged = { geo: G, mat: mat, inv: M.nodes.map((_, i) => new THREE.Matrix4().makeTranslation(-sum(i)[0], -sum(i)[1], -sum(i)[2])) });
  }
  function buildModel(E, key, opt) {
    const v = opt.variant | 0, mc = modelOf(E.models[v]), M = mc.M, S = M.scale, root = new THREE.Group(); root.name = 'fauna:' + key;
    const top = new THREE.Group(); top.scale.setScalar(S); top.position.set(-M.rest.center[0] * S, -M.rest.ground * S, -M.rest.center[1] * S); root.add(top);
    const gs = M.nodes.map(nd => { const g = M.merge || M.skin ? new THREE.Bone() : new THREE.Group(); g.name = nd.name; g.position.set(nd.t[0], nd.t[1], nd.t[2]); g.userData.rest = { x: nd.t[0] * S, y: nd.t[1] * S, z: nd.t[2] * S };
      if (nd.r) g.quaternion.set(nd.r[0], nd.r[1], nd.r[2], nd.r[3]); if (nd.s) g.scale.set(nd.s[0], nd.s[1], nd.s[2]);      /* a skinned model's bones rest turned */
      const geo = M.merge ? null : mc.geo[nd.name], pm = mc.partMat[nd.name]; if (geo) { const m = new THREE.Mesh(geo, pm || mc.mat); m.castShadow = !pm; m.receiveShadow = true; m.userData.family = 'model'; g.add(m); } return g; });
    M.nodes.forEach((nd, i) => (nd.parent < 0 ? top : gs[nd.parent]).add(gs[i]));
    if (M.merge) { const q = mergedGeo(mc), sk = new THREE.SkinnedMesh(q.geo, q.mat); sk.castShadow = sk.receiveShadow = true; sk.userData.family = 'model'; top.add(sk); sk.bind(new THREE.Skeleton(gs, q.inv), new THREE.Matrix4()); }
    if (M.skin) {      /* the bones' inverses in top's frame, as the merged path's: the bind is then the same wherever the animal is first placed */
      top.updateMatrixWorld(true); const ti = new THREE.Matrix4().copy(top.matrixWorld).invert(), inv = gs.map(b => new THREE.Matrix4().multiplyMatrices(ti, b.matrixWorld).invert());
      const sk = new THREE.SkinnedMesh(mc.skin.geo, mc.skin.mat); sk.castShadow = sk.receiveShadow = true; sk.userData.family = 'model'; top.add(sk); sk.bind(new THREE.Skeleton(gs, inv), new THREE.Matrix4()); }
    const P = { legs: [] }, side = s => (s === 'R' ? 1 : 0);
    if (M.skin) { const q = M.skin.parts, at = n => gs[M.nodes.findIndex(nd => nd.name === n)];      /* a skinned model names its parts: bones, not meshes */
      for (const k of ['head', 'body', 'tail', 'wingL', 'wingR', 'wing2L', 'wing2R']) if (q[k]) P[k] = at(q[k]);
      (q.legs || []).forEach((n, i) => { P.legs[i] = at(n); }); }
    else M.nodes.forEach((nd, i) => { const g = gs[i], n = nd.name; let m;
      if ((m = /^leg(\d)([LR])$/.exec(n))) P.legs[2 * +m[1] + side(m[2])] = g;           /* hexapod: leg0L, leg0R, leg1L ... = the kit's order */
      else if ((m = /^leg([LR])$/.exec(n))) P.legs[side(m[1])] = g;                     /* biped */
      else if ((m = /^leg(\d+)$/.exec(n))) P.legs[+m[1]] = g;                           /* a chain: front to back, left then right */
      else if ((m = /^seg(\d+)$/.exec(n))) (P.segs || (P.segs = []))[+m[1]] = g;
      else if (n === 'head' || n === 'tail' || /^wing2?[LR]$/.test(n)) P[n] = g;
      else if (n === 'abd') P.tail = g;
      else if (n === 'jaw') P.head = g;                                                 /* a spider's head is its chest: the jaws are what turns */
      else if (!P.body && /^(torso|thorax|rig)$/.test(n)) P.body = g; });
    if (!P.body) P.body = top;
    const dm = (E.variantDims && E.variantDims[v]) || { w: E.w, d: E.d, h: E.h };
    let walk = M.anims.walk && M.anims.walk.extras;
    const anchors = {}, anchorOn = {};      /* fitted to this body (rig/fit_anchors.js): anchors in the animal frame at rest, as a procedural build's; anchorOn names the part that carries each and the point on it, for tack that should ride a body that moves */
    for (const a in (M.anchors || {})) { const q = M.anchors[a]; anchors[a] = q.p.slice(); const i = M.nodes.findIndex(nd => nd.name === q.node); if (i >= 0) anchorOn[a] = { part: gs[i], at: q.at.slice() }; }
    root.userData = { key: key, name: E.name, variant: v, variantName: E.variantNames[v] || '', breed: null, S: 1, model: E.models[v], tags: E.tags, traits: E.traits, yields: E.yields, life: E.life, data: E.data, size: E.size, source: E.source,
      anchors: anchors, anchorOn: anchorOn, parts: P, tris: M.tris, w: dm.w, d: dm.d, h: dm.h, fauna: true, walkSpeed: walk ? walk.speed * S : 0, walkStride: walk ? walk.stride * S : 0, modelTop: top };
    const mixer = new THREE.AnimationMixer(top), acts = {};
    for (const cn in mc.clips) { acts[cn] = mixer.clipAction(mc.clips[cn]); acts[cn].setLoop(THREE.LoopRepeat, Infinity); }
    root.userData._mx = { mixer: mixer, acts: acts, cur: null, clips: mc.clips };
    animate(root, 0, 'idle'); return root;
  }
  function animateModel(g, t, mode, o) {
    o = o || {}; const mx = g.userData._mx, has = n => !!mx.acts[n];
    const cn = mode === 'strike' && has('strike') ? 'strike' : mode === 'walk' && has('walk') ? 'walk' : mode === 'graze' && has('graze') ? 'graze' : mode === 'fly' ? (o.glide && has('glide') ? 'glide' : has('flap') ? 'flap' : has('hover') ? 'hover' : 'perch') : 'perch';
    if (mx.cur !== cn) { if (mx.cur) mx.acts[mx.cur].stop(); mx.acts[cn].reset().play(); mx.cur = cn; }
    const a = mx.acts[cn], dur = mx.clips[cn].duration, tm = t * (o.rate == null ? 1 : o.rate) + (o.phase || 0) / TAU * dur;
    a.time = ((tm % dur) + dur) % dur; mx.mixer.update(0);
  }
  function build(key, opt) {
    const E = ANIMAL_BY_KEY[key]; if (!E) throw new Error('KratorFauna.build: no animal ' + key);
    opt = opt || {};
    if (E.models && E.models[opt.variant | 0] && typeof FA_MODELS !== 'undefined' && FA_MODELS && FA_MODELS[famKey(E.models[opt.variant | 0])]) return buildModel(E, key, opt);   /* a bundle without the models draws the procedural build */
    const A = faunaFrame(E, opt);
    E.build(A);
    const root = new THREE.Group(); root.name = 'fauna:' + key;
    const P = { legs: [] }; let tris = 0;
    const order = Object.keys(A.parts).sort((a, b) => (a === 'body' ? -1 : b === 'body' ? 1 : 0));
    for (const name of order) {
      const part = A.parts[name], grp = new THREE.Group();
      grp.name = name; grp.position.set(part.pivot[0], part.pivot[1], part.pivot[2]); grp.userData.rest = { x: part.pivot[0], y: part.pivot[1], z: part.pivot[2] };
      for (const fam in part.buckets) { const b = part.buckets[fam]; if (!b.idx.length) continue; grp.add(mesh(b, famOf(fam, name))); tris += b.idx.length / 3; }
      root.add(grp);
      const m = /^leg(\d+)$/.exec(name), sg = /^seg(\d+)$/.exec(name);
      if (m) P.legs[+m[1]] = grp; else if (sg) (P.segs || (P.segs = []))[+sg[1]] = grp; else P[name] = grp;
    }
    /* parts that hang off the head (ears, the jaw, a flexible proboscis) turn with it: reparent them into the head, keeping their place */
    for (const n of ['earL', 'earR', 'jaw', 'beard', 'crest', 'prob']) if (P[n] && P.head) { const g = P[n]; g.position.sub(P.head.position); P.head.add(g); }
    if (P.probTip && P.prob) { const gt = P.probTip; gt.position.sub(P.head ? P.head.position : new THREE.Vector3()).sub(P.prob.position); P.prob.add(gt); }
    const vd = (E.variantDims && E.variantDims[A.variant]) || { w: E.w, d: E.d, h: E.h };
    root.userData = { key: key, name: E.name, variant: A.variant, variantName: E.variantNames[A.variant] || '', breed: A.breed, S: A.S,
      tags: E.tags, traits: E.traits, yields: E.yields, life: E.life, data: E.data, size: E.size, source: E.source, anchors: A.anchors, parts: P, tris: Math.round(tris),
      w: vd.w * A.S, d: vd.d * A.S, h: vd.h * A.S, fauna: true };
    animate(root, 0, 'idle');   /* a bare build stands in its rest pose (a flyer's wings folded) */
    return root;
  }
  /* ---- animation: turns only, by the animal's gait (data.gait.type):
       quadruped  diagonal pairs swing about x (front left with hind right)      biped   two legs alternate, the head bobs
       sprawl     legs swing about y, body and tail weave (salamanders, lizards)  hexapod tripods alternate (0,3,4 / 1,2,5)
       gait.walk  a flyer with six legs walks as gait.walk ('centaur' for an arboreal glider); in flight its limbs swing out level to the angles in its
                  'spread<i>' anchors (a bat-like web is drawn between them)
       climb      (a centaur's extra mode) the whole animal pitches nose-up, g.rotation.x = -o.climb (default 1.3 rad, order YXZ), and the limbs reach overhead in tripods
       centaur    six limbs: the front pair arms (held forward, swinging), the hind pair legs, the middle pair arms at a walk and legs at a run
                  (mode 'run', o.run, or o.speed between data.speed.walk and .run); the limbs swing about x (the ambiguous six-limbed beasts)
       octopod    alternating fours swing about y (spiders)                       multipede  a wave runs down the legs and segments
       flyer      wings flap about z (mode 'fly'; folded at 'idle'/'rest'), legs tucked in flight (flap.tuck); a flyer with legs
                  walks as a biped (2 legs), a quadruped (4) or a hexapod (6), and so does an insect
       insect     wings beat fast (any mode but 'rest')                            swimmer  tail and segments sweep side to side
       climber    hangs from a bough (a 'grip' anchor); walks hand over hand along it (limbs swing about z)
       none       nothing moves
     modes: idle, graze, walk, rest, fly, swim. The geometry never changes; only the part groups turn (and the body bobs).
     Opt-in data, read only when an animal sets it:
       flap.sweep  perched, the wings also turn back about y by this much (left +, right -): a fold along the flanks
       flap.foldScale  perched, the wing is shortened along its span to this fraction (a folded wing is about half its spread)
       flap.roll   perched, the wing turns about its own span first (radians; ~1.3 hangs it down the flank, not across the back)
       flap.tuck   in flight the legs swing back about x by this much
       flap.sync   the second wing pair beats with the first (a moth), not against it (a dragonfly)
       swim.axis   'x': the tail beats up and down (flukes), not side to side
       chain       { amp, wave } metres: the head, segments, legs and tail ride one travelling side-to-side wave (a body
                   that snakes) in 'walk' and 'swim', not each segment yawing in place
       idle        { headYaw, headPitch, tailYaw } radians: how far the head looks about and the tail sways at idle */
  function animate(g, t, mode, o) {
    if (g.userData._mx) return animateModel(g, t, mode, o);   /* a model variant plays its own clips */
    o = o || {}; if (mode === 'run') { o = Object.assign({}, o, { run: 1 }); mode = 'walk'; }   /* 'run' is a walk at the animal's run blend (terrestrial postures and centaurs read it) */
    const u = g.userData, P = u.parts, D = u.data || {}, gait = D.gait || { type: 'quadruped', freq: 1.5, stride: 0.4 };
    const ph = (o.phase || 0), f = gait.freq == null ? 1.5 : gait.freq, w = TAU * f * t + ph, type = gait.type || 'quadruped';
    const sp = D.speed || { walk: 1, run: 6 }, bl = o.run ? 1 : (o.speed != null ? Math.max(0, Math.min(1, (o.speed - sp.walk) / Math.max(0.01, (sp.run || sp.walk * 2) - sp.walk))) : 0);
    const S = u.S == null ? 1 : u.S;
    const set = (p, x, y, z) => { if (p) p.rotation.set(x || 0, y || 0, z || 0); };
    const legs = P.legs.filter(Boolean), body = P.body, segs = P.segs || [], bodyY0 = body && body.userData.rest ? body.userData.rest.y : 0;
    if (body) body.position.y = bodyY0;
    legs.forEach(L => set(L)); segs.forEach(Sg => set(Sg)); set(body); set(P.head); set(P.tail); set(P.jaw); set(P.prob); set(P.probTip);   /* every frame starts from rest (a mode leaves nothing behind) */
    const CH = D.chain, chained = CH ? [P.head, P.tail, P.jaw && P.jaw.parent === g ? P.jaw : null].concat(segs, legs).filter(Boolean) : null;
    if (chained) chained.forEach(q => { if (q.userData.rest) q.position.x = q.userData.rest.x; });
    const snake = (ph2, amp) => { const k = TAU / (CH.wave == null ? 3 : CH.wave);
      for (const q of chained) { const z0 = q.userData.rest ? q.userData.rest.z : 0, a = ph2 + k * z0;
        q.position.x = (q.userData.rest ? q.userData.rest.x : 0) + amp * Math.sin(a);
        if (legs.indexOf(q) < 0) q.rotation.y = Math.atan(amp * k * Math.cos(a)); } };
    /* wings: a flyer flaps in 'fly' (with glides), holds them folded otherwise; an insect beats them unless resting */
    const fl = D.flap || { freq: 2, amp: 0.7, glide: 0 }, wf = TAU * (fl.freq == null ? 2 : fl.freq) * t + ph;
    const flying = (type === 'flyer' && mode === 'fly') || (type === 'insect' && mode !== 'rest');
    const glide = fl.glide ? (Math.sin(TAU * 0.07 * t + ph) > 1 - 2 * fl.glide ? 0.15 : 1) : 1;
    const flapA = flying ? (fl.amp == null ? 0.7 : fl.amp) * glide * Math.sin(wf) : (type === 'flyer' ? -(fl.fold || 0) : 0);
    const sweep = flying || type !== 'flyer' ? 0 : (fl.sweep || 0), fsc = flying || type !== 'flyer' ? 1 : (fl.foldScale == null ? 1 : fl.foldScale);
    for (const n of ['wingL', 'wingR', 'wing2L', 'wing2R']) if (P[n]) P[n].scale.x = fsc;
    /* roll (perched): the wing turns about its own span first (rotation order YZX), so a folded wing hangs down the flank */
    const roll = flying || type !== 'flyer' ? 0 : (fl.roll || 0);
    for (const [n, s] of [['wingL', 1], ['wingR', -1], ['wing2L', 1], ['wing2R', -1]]) if (P[n]) {
      if (fl.roll && P[n].rotation.order !== 'YZX') P[n].rotation.order = 'YZX';
      set(P[n], -roll, s * sweep, s * (n.indexOf('2') > 0 && !fl.sync ? -flapA : flapA)); }
    if (flying && type === 'flyer' && fl.tuck) legs.forEach(L => set(L, fl.tuck, 0, 0));
    if (flying && type === 'flyer' && u.anchors && u.anchors.spread0) legs.forEach((L, i) => { const sp2 = u.anchors['spread' + i]; if (sp2) set(L, 0, 0, ((i & 1) ? -1 : 1) * sp2[0]); });   /* a glider's limbs swing out level: its builder gives the angles as 'spread<i>' anchors */
    if (type === 'flyer' && mode === 'fly' && body) body.position.y = bodyY0 + 0.04 * S * Math.sin(wf + 1);
    const wt = (type === 'flyer' || type === 'insect') ? (legs.length === 2 ? 'biped' : legs.length === 4 ? 'quadruped' : legs.length === 6 ? (gait.walk || 'hexapod') : type) : type;
    if (mode === 'walk' && !(flying && type === 'flyer')) {
      const ww = w * (1 + 0.42 * bl), stance = gait.stance || (wt === 'sprawl' ? 'sprawl' : wt === 'biped' ? 'digitigrade' : 'unguligrade');
      const pat = bl > 0.5 ? (gait.runPattern || gait.pattern || '') : (gait.pattern || '');
      if (wt === 'sprawl') {
        if (pat === 'hop') {                                                                                           /* saltatorial anuran hop */
          const hop = Math.max(0, Math.sin(ww));
          legs.forEach((L, i) => { const hind = i >> 1; set(L, hind ? 0.52 * Math.sin(ww) : -0.38 * Math.sin(ww + 0.45), 0, ((i & 1) ? -1 : 1) * 0.1 * hop); });
          if (body) { body.position.y = bodyY0 + (0.04 + 0.03 * bl) * S * hop; body.rotation.x = -0.12 * Math.cos(ww) * hop; }
          set(P.head, 0.08 * Math.sin(ww), 0, 0);
        } else {                                                                                                       /* sprawling reptile/amphibian lateral S-wave */
          const a = 0.44 + 0.03 * bl;
          legs.forEach((L, i) => { const s = (i === 0 || i === 3) ? 1 : -1; set(L, 0, s * a * Math.sin(ww), (i % 2 ? -1 : 1) * (0.18 + 0.04 * bl) * Math.max(0, s * Math.cos(ww))); });
          set(body, 0, 0.055 * Math.sin(ww), 0.02 * Math.sin(ww));
          set(P.tail, 0, -0.24 * Math.sin(ww - 0.8), 0); set(P.head, 0, -0.11 * Math.sin(ww + 0.4), 0);
        }
      } else if (wt === 'biped') {                                                                                     /* digitigrade avian / theropod biped */
        const sw = Math.sin(ww) + 0.16 * Math.sin(2 * ww), amp = 0.48 + 0.2 * bl, wad = pat === 'waddle';
        legs.forEach((L, i) => set(L, (i % 2 ? -1 : 1) * amp * sw, 0, wad ? 0.05 * Math.sin(ww) : 0));
        set(P.head, (0.08 + 0.04 * bl) * Math.sin(2 * ww), 0, 0); set(P.tail, (0.1 + 0.04 * bl) * Math.sin(2 * ww), wad ? 0.08 * Math.sin(ww) : 0, 0);
        if (body) { body.position.y = bodyY0 + (0.015 + 0.012 * bl) * Math.abs(Math.sin(ww)) * S; body.rotation.x = 0.07 * bl; body.rotation.z = wad ? 0.065 * Math.sin(ww) : 0.018 * Math.sin(ww); }
      } else if (wt === 'hexapod' || wt === 'octopod') {
        const group = i => wt === 'hexapod' ? ([0, 3, 4].indexOf(i) >= 0 ? 1 : -1) : ((Math.floor(i / 2) + i) % 2 ? -1 : 1);
        legs.forEach((L, i) => { const s = group(i); set(L, 0, s * 0.35 * Math.sin(ww), (i % 2 ? -1 : 1) * 0.15 * Math.max(0, s * Math.cos(ww))); });
      } else if (type === 'multipede') {
        legs.forEach((L, i) => { const k = Math.floor(i / 2); set(L, 0.45 * Math.sin(ww - k * 0.6 + (i % 2) * Math.PI), 0, 0); });
        if (chained) snake(ww * 0.5, CH.amp == null ? 0.15 : CH.amp); else segs.forEach((Sg, i) => set(Sg, 0, 0.08 * Math.sin(ww * 0.5 - i * 0.5), 0));
      } else if (wt === 'climber') {   /* hanging hand over hand along a bough (along x): diagonal pairs swing about z */
        legs.forEach((L, i) => { const s = (i === 0 || i === 3) ? 1 : -1; set(L, 0, 0, s * 0.35 * Math.sin(ww)); });
        set(P.head, 0, 0.1 * Math.sin(ww), 0);
      } else if (wt === 'quadruped') {
        if (pat === 'pace' || stance === 'tylopod') {                                                                  /* tylopod 2-beat lateral pacing gait */
          const phs = [0, Math.PI, 0, Math.PI], amp = 0.4 + 0.14 * bl;
          legs.forEach((L, i) => set(L, amp * Math.sin(ww + phs[i % 4]), 0, 0));
          if (body) { body.position.y = bodyY0 + (0.01 + 0.008 * bl) * Math.abs(Math.sin(ww)) * S; body.rotation.z = (0.03 + 0.012 * bl) * Math.sin(ww); }
          set(P.head, 0.05 * Math.sin(2 * ww), 0, 0); set(P.tail, 0.12 * Math.sin(2 * ww), 0.06 * Math.sin(ww), 0);
        } else if (pat === 'bound' || pat === 'hop') {                                                                 /* plantigrade saltatorial bound / hop */
          const phs = [0.16, -0.16, Math.PI * 0.86, Math.PI * 0.86], arc = Math.max(0, Math.sin(ww)), amp = 0.46 + 0.14 * bl;
          legs.forEach((L, i) => set(L, amp * Math.sin(ww + phs[i % 4]), 0, 0));
          if (body) { body.position.y = bodyY0 + (0.026 + 0.022 * bl) * arc * S; body.rotation.x = -0.095 * Math.sin(ww); }
          set(P.head, 0.09 * Math.sin(ww), 0, 0); set(P.tail, 0.15 * Math.sin(ww), 0, 0);
        } else if (pat === 'gallop') {                                                                                 /* asymmetric rotary (digitigrade) or transverse (unguligrade) gallop */
          const rot = stance === 'digitigrade', phs = rot ? [0, 0.55, Math.PI + 0.6, Math.PI + 0.05] : [0, 0.52, Math.PI + 0.05, Math.PI + 0.57];
          const amp = rot ? 0.56 : 0.52;
          legs.forEach((L, i) => { const p = ww + phs[i % 4]; set(L, amp * (Math.sin(p) + 0.14 * Math.sin(2 * p)), 0, 0); });
          if (body) { body.position.y = bodyY0 + (rot ? 0.025 : 0.021) * Math.max(0, Math.sin(ww)) * S; body.rotation.x = (rot ? 0.065 : 0.048) * Math.sin(ww - 0.38); }
          set(P.head, -0.08 * Math.sin(ww - 0.3), 0, 0); set(P.tail, 0.18 * Math.sin(ww + 0.5), 0, 0);
        } else if (stance === 'graviportal') {                                                                         /* columnar graviportal 4-beat lateral-sequence amble */
          const phs = [0, Math.PI, -0.45 * Math.PI, 0.55 * Math.PI], amp = 0.28 + 0.08 * bl;
          legs.forEach((L, i) => set(L, amp * Math.sin(ww + phs[i % 4]), 0, 0));
          if (body) { body.position.y = bodyY0 + 0.005 * Math.abs(Math.sin(ww)) * S; body.rotation.z = 0.018 * Math.sin(ww); }
          set(P.head, 0.035 * Math.sin(2 * ww), 0, 0); set(P.tail, 0.09 * Math.sin(ww), 0.07 * Math.sin(ww * 0.5), 0);
        } else if (stance === 'plantigrade') {                                                                         /* rolling plantigrade heel-to-toe 4-beat amble */
          const phs = [0, Math.PI, -0.35 * Math.PI, 0.65 * Math.PI], amp = 0.38 + 0.12 * bl;
          legs.forEach((L, i) => set(L, amp * Math.sin(ww + phs[i % 4]), 0, 0));
          if (body) { body.position.y = bodyY0 + 0.01 * Math.abs(Math.sin(ww)) * S; body.rotation.z = (0.04 + 0.014 * bl) * Math.sin(ww); }
          set(P.head, 0.045 * Math.sin(2 * ww), -0.04 * Math.sin(ww), 0); set(P.tail, 0.1 * Math.sin(2 * ww), 0.08 * Math.sin(ww), 0);
        } else if (stance === 'digitigrade') {                                                                         /* digitigrade crouched prowl/stalk or diagonal trot */
          const trot = pat === 'trot', phs = trot ? [0, Math.PI, Math.PI, 0] : [0, Math.PI, -0.42 * Math.PI, 0.58 * Math.PI], amp = trot ? 0.5 : 0.42 + 0.1 * bl;
          legs.forEach((L, i) => { const p = ww + phs[i % 4]; set(L, amp * (Math.sin(p) + 0.13 * Math.sin(2 * p)), 0, 0); });
          if (body) { body.position.y = bodyY0 - (pat === 'stalk' ? 0.007 : 0) * S + 0.011 * Math.abs(Math.sin(ww)) * S; body.rotation.z = 0.02 * Math.sin(ww); }
          set(P.head, 0.04 * Math.sin(2 * ww), 0, 0); set(P.tail, 0.08 * Math.sin(2 * ww), 0.12 * Math.sin(ww), 0);
        } else {                                                                                                       /* unguligrade 4-beat walk or 2-beat diagonal trot */
          const trot = pat === 'trot', phs = trot ? [0, Math.PI, Math.PI, 0] : [0, Math.PI, -0.48 * Math.PI, 0.52 * Math.PI], amp = 0.42 + 0.11 * bl;
          legs.forEach((L, i) => set(L, amp * Math.sin(ww + phs[i % 4]), 0, 0));
          if (body) body.position.y = bodyY0 + (0.012 + 0.006 * bl) * Math.abs(Math.sin(ww)) * S;
          set(P.head, (0.06 + 0.025 * bl) * Math.sin(2 * ww), 0, 0); set(P.tail, 0.15 * Math.sin(2 * ww), 0, 0);
        }
      }
      if (P.jaw) set(P.jaw, 0.055 * (0.5 - 0.5 * Math.cos(ww)), 0, 0);
      if (P.prob) set(P.prob, 0.09 * Math.sin(ww), 0.07 * Math.sin(ww * 0.5), 0);
      if (P.probTip) set(P.probTip, 0.15 * Math.sin(ww - 0.6) - (t === 0 && ph === 0 ? 0.15 * Math.sin(-0.6) : 0), 0.09 * Math.sin(ww * 0.5), 0);
    } else if (mode === 'swim' || type === 'swimmer') {
      const sw = D.swim || { freq: 0.6, amp: 0.25 }, s = TAU * (sw.freq == null ? 0.6 : sw.freq) * t + ph;
      if (sw.axis === 'x') { set(P.tail, (sw.amp == null ? 0.25 : sw.amp) * Math.sin(s), 0, 0); if (body) body.rotation.x = -0.03 * Math.sin(s - 1); set(P.head, 0.04 * Math.sin(s + 0.6), 0, 0); }
      else if (chained) snake(s, CH.amp == null ? 0.15 : CH.amp);
      else { set(P.tail, 0, (sw.amp == null ? 0.25 : sw.amp) * Math.sin(s), 0); segs.forEach((S, i) => set(S, 0, (sw.amp == null ? 0.25 : sw.amp) * 0.4 * Math.sin(s - i * 0.7), 0)); set(P.head, 0, -0.05 * Math.sin(s), 0); }
    } else if (mode === 'graze') {
      const nod = 0.06 * Math.sin(TAU * 0.7 * t + ph);
      set(P.head, (D.grazePitch == null ? 0.95 : D.grazePitch) + nod, 0.15 * Math.sin(TAU * 0.11 * t + ph), 0);
      set(P.tail, 0.25 * Math.max(0, Math.sin(TAU * 0.6 * t + ph * 2)), 0, 0);
      if (P.jaw) set(P.jaw, 0.18 * Math.max(0, Math.sin(TAU * 1.6 * t + ph)), 0, 0);
      if (P.prob) set(P.prob, 0.22 * Math.sin(TAU * 0.85 * t + ph), 0.18 * Math.sin(TAU * 0.5 * t + ph), 0);
      if (P.probTip) set(P.probTip, 0.28 * Math.sin(TAU * 0.85 * t + 0.8 + ph), 0.16 * Math.sin(TAU * 0.5 * t + 0.6 + ph), 0);
    } else if (mode !== 'fly') {   /* idle and rest: breathing, a slow look about, the tail */
      const k = mode === 'rest' ? 0.4 : 1, I = D.idle || {};
      if (type === 'sprawl' || type === 'octopod' || type === 'multipede') { set(P.tail, 0, (I.tailYaw == null ? 0.16 : I.tailYaw) * k * Math.sin(TAU * 0.11 * t + ph), 0); set(P.head, (I.headPitch == null ? 0.03 : I.headPitch) * Math.sin(TAU * 0.09 * t + ph), (I.headYaw == null ? 0.12 : I.headYaw) * k * Math.sin(TAU * 0.05 * t + ph * 1.7), 0); }
      else if (type !== 'none') { set(P.tail, 0.2 * k * Math.max(0, Math.sin(TAU * 0.5 * t + ph)), (I.tailYaw == null ? 0.1 : I.tailYaw) * Math.sin(TAU * 0.3 * t), 0); set(P.head, -0.05 + (I.headPitch == null ? 0.05 : I.headPitch) * Math.sin(TAU * 0.07 * t + ph), (I.headYaw == null ? 0.35 : I.headYaw) * k * Math.sin(TAU * 0.04 * t + ph * 1.3), 0); }
      if (P.jaw && (t !== 0 || ph !== 0)) set(P.jaw, 0.04 * k * (0.5 - 0.5 * Math.cos(TAU * 0.32 * t + ph)), 0, 0);
      if (P.prob && (t !== 0 || ph !== 0)) set(P.prob, 0.12 * k * Math.sin(TAU * 0.28 * t + ph), 0.10 * k * Math.sin(TAU * 0.19 * t + ph * 1.4), 0);
      if (P.probTip && (t !== 0 || ph !== 0)) set(P.probTip, 0.20 * k * Math.sin(TAU * 0.38 * t + ph), 0.12 * k * Math.sin(TAU * 0.24 * t + ph), 0);
    }
    /* centaur: six limbs, the front pair always arms (held forward, swinging), the hind pair always legs, the middle pair arms at a walk and legs at a run:
       the blend is o.run, or o.speed between the animal's walk and run speeds */
    const cent = (type === 'centaur' || gait.walk === 'centaur') && legs.length === 6 && !flying;
    if ((type === 'centaur' || gait.walk === 'centaur') && g.rotation.x !== 0 && mode !== 'climb') g.rotation.x = 0;       /* a climber levels out again off the trunk */
    if (cent && mode === 'climb') {      /* climbing: the animal pitches nose-up (about its own axis, after the yaw) and the limbs reach overhead in alternating tripods; the host presses it to the trunk */
      g.rotation.order = 'YXZ'; g.rotation.x = -(o.climb == null ? 1.3 : o.climb);
      legs.forEach((L, i) => { const pair = i >> 1, ph0 = (i & 1) ? Math.PI : 0, tri = (pair === 1 ? Math.PI : 0), ww = w * 0.8;
        set(L, [-2.1, -1.5, -0.7][pair] + [0.5, 0.4, 0.4][pair] * Math.sin(ww + ph0 + tri), 0, ((i & 1) ? 0.25 : -0.25)); });
    } else if (cent) {
      const sp = D.speed || { walk: 1, run: 6 }, bl = o.run ? 1 : (o.speed != null ? Math.max(0, Math.min(1, (o.speed - sp.walk) / Math.max(0.01, sp.run - sp.walk))) : 0), wk = mode === 'walk', hold = mode === 'graze' ? -0.2 : -0.85;
      legs.forEach((L, i) => { const pair = i >> 1, ph0 = (i & 1) ? Math.PI : 0, ww = w * (1 + 0.6 * bl);
        if (pair === 2) set(L, wk ? 0.5 * Math.sin(ww + ph0) : 0);
        else if (pair === 0) set(L, hold + (wk ? 0.35 * Math.sin(ww + ph0 + Math.PI * 0.5) : 0.07 * Math.sin(TAU * 0.35 * t + ph0)) + 0.1 * bl * Math.sin(ww + ph0), 0, (i & 1) ? 0.08 : -0.08);
        else { const armX = -0.7 + (wk ? 0.3 * Math.sin(ww + ph0 + Math.PI * 1.5) : 0.05 * Math.sin(TAU * 0.3 * t + ph0 + 1)), legX = wk ? 0.5 * Math.sin(ww + ph0 + Math.PI) : 0; set(L, armX * (1 - bl) + legX * bl, 0, ((i & 1) ? 0.08 : -0.08) * (1 - bl)); }
      });
      if (wk && body) body.position.y += 0.012 * (u.S == null ? 1 : u.S) * Math.abs(Math.sin(w));
    }
    for (const n of ['earL', 'earR']) if (P[n]) set(P[n], 0, 0, (n === 'earL' ? 1 : -1) * 0.18 * Math.max(0, Math.sin(TAU * 0.23 * t + ph * 3)) ** 8);
  }
  function profile(key, breed, pose) {
    const E = ANIMAL_BY_KEY[key]; if (!E) return null;
    const A = faunaFrame(E, { breed: breed, pose: pose }); E.build(A);
    return A.profileFn ? { at: A.profileFn, S: A.S, anchors: A.anchors } : null;
  }
  function lifeOf(key) {
    const E = ANIMAL_BY_KEY[key]; if (!E) return null;
    return { kind: key, name: E.name, habitat: E.tags.habitat, locomotion: E.tags.locomotion, diet: E.tags.diet, feeding: E.tags.feeding, activity: E.tags.activity, temperament: E.tags.temperament,
      fleeDistance: E.data.fleeDistance || 0, aggression: E.data.aggression || 0, herd: E.data.herd || null,
      speed: E.data.speed || null, schedule: (E.data.schedule || new Array(24).fill(E.tags.activity === 'nocturnal' ? 'REST' : 'GRAZE')).slice(),
      traits: Object.assign({}, E.traits), yields: Object.assign({}, E.yields), life: Object.assign({}, E.life) };
  }
  return {
    version: 1, FAMILIES: FAUNA_FAMILIES, VOCAB: FAUNA_VOCAB, YIELDS: FAUNA_YIELDS,
    list: function () { return ANIMALS.map(e => ({ key: e.key, name: e.name, group: e.group, variants: e.variants, variantNames: e.variantNames.slice(),
      w: e.w, d: e.d, h: e.h, breeds: e.breeds ? Object.keys(e.breeds) : null, variantDims: e.variantDims || null, poses: e.poses || null })); },
    entry: function (key) { return ANIMAL_BY_KEY[key] || null; },
    has: function (key) { return !!ANIMAL_BY_KEY[key]; },
    build: build, animate: animate, profile: profile, lifeOf: lifeOf, pickModel: pickModel,
    setTextures: function (on) { TEXST.on = !!on && typeof FA_TEX !== 'undefined' && !!FA_TEX; },
    textures: function () { return { pending: TEXST.pending, families: TEXST.families.slice(), on: TEXST.on }; },
    /* start every packed detail map decoding now (a host that will build later, or builds only a few animals) */
    warm: function () { if (TEXST.on && typeof FA_TEX !== 'undefined' && FA_TEX) for (const f in FA_TEX) detail(f); }
  };
})();
