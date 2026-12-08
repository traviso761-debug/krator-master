// ================================================================= FORBIDDEN CITY — materials, styles & the builder's frame  [draw]
// The Star Arcology's faceted builder (kits/star-arcology/src/50-sa-kit.js, read in place) fills buckets by the names
// its star and gate drawing ask for (hull, roof, gold, stone, glass, glassLit, gem). Here a bucket is finished in a
// STYLE (42-fc-style.js): the same star drawn in the Founding style comes out in dark stone under gunmetal scales, in
// the Paper State's in pale brick under bronze scales ribbed in green copper. The packed library families are this build's own
// (materials.json -> tex/); a family is brought to a style's colour by its material colour, the texture shared.
//   FC.mat(family, hex)            a family at a colour (cached)
//   FC.finish(B, prefix, label, style)   a builder's buckets as one mesh per material, in a style (null: the site's own names)
//   FC.xf(B, yaw, tx, ty, tz, fn)  run fn with B drawing in a frame turned by yaw about y and moved to (tx, ty, tz)
//   FC.setNight(k)
(function () {
  'use strict';

  // family: [the pack's albedo mean (materials.json tint.mean), metalness, roughness, own colour (the texture keeps its hue)]
  var FAM = {
    hull: { mean: 0.30, metal: 0.30, rough: 0.60, own: 0x8a909a, ref: 0x2f3338 },
    steel: { mean: 0.42, metal: 0.22, rough: 0.50, own: 0xe2e6ea, ref: 0x9aa0a6 },
    gold: { mean: 0.55, metal: 0.45, rough: 0.38, own: 0xffd890, ref: 0xffd890, glow: 0x3a2808 },
    basalt: { mean: 0.50, metal: 0, rough: 1 }, ashlar: { mean: 0.60, metal: 0, rough: 1 }, brick: { mean: 0.60, metal: 0, rough: 1 },
    concrete: { mean: 0.58, metal: 0, rough: 1 }, white: { mean: 0.70, metal: 0.05, rough: 0.8 },
    scale: { mean: 0.50, metal: 0.38, rough: 0.48 }, copper: { mean: 0.50, metal: 0.25, rough: 0.6 }, bronze: { mean: 0.50, metal: 0.4, rough: 0.5 },
    celadon: { mean: 0.55, metal: 0.05, rough: 0.35 },
    pave: { mean: 0.60, metal: 0, rough: 1 }, turf: { mean: 0.40, metal: 0, rough: 1, own: 0xffffff, ref: 0x5e7a42 }, ground: { mean: 0.55, metal: 0, rough: 1 }
  };
  function lin(v) { return Math.pow(v / 255, 2.2); }
  function rgb(hex) { return [lin((hex >> 16) & 255), lin((hex >> 8) & 255), lin(hex & 255)]; }
  function lum(c) { return 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2]; }

  var BASE = {}, CACHE = {};
  function base(fam) {
    if (BASE[fam]) return BASE[fam];
    var F = FAM[fam], P = (typeof KMAT !== 'undefined' && KMAT.mode === 'lib') ? KMAT.packed('forbidden-city', fam) : null;
    var T = P ? KMAT.textures(P, { aniso: 8 }) : {};
    var m = new THREE.MeshStandardMaterial({ map: T.map || null, normalMap: T.normalMap || null, roughnessMap: T.roughnessMap || null,
      vertexColors: true, metalness: F.metal, roughness: F.rough });
    if (F.glow) { m.emissive = new THREE.Color(F.glow); m.emissiveIntensity = 1.0; }
    m.userData.fam = fam;
    return (BASE[fam] = m);
  }
  FC.mat = function (fam, hex) {
    var key = fam + '@' + hex.toString(16);
    if (CACHE[key]) return CACHE[key];
    var F = FAM[fam], m = base(fam).clone(), c = rgb(hex);
    if (F.own != null) {
      var k = lum(c) / Math.max(1e-4, lum(rgb(F.ref))), o = new THREE.Color(F.own);
      m.color.setRGB(o.r * k, o.g * k, o.b * k);
    } else {
      var g = Math.pow(F.mean, 2.2);
      m.color.setRGB(c[0] / g, c[1] / g, c[2] / g);
    }
    m.name = 'fc.' + key;
    m.userData.fam = fam;
    return (CACHE[key] = m);
  };

  var M = null;
  FC.mats = function () {
    if (M) return M;
    var H = FC.STYLE.house, S = THREE.MeshStandardMaterial;
    function flat(o) { return new S(Object.assign({ vertexColors: true, roughness: 0.6, metalness: 0 }, o)); }
    M = {
      // the Ancients' glass and gems, as the Star Arcology draws them
      glass: flat({ color: 0x0b1418, roughness: 0.12, metalness: 0.6, emissive: 0x0a1c22, emissiveIntensity: 0.6 }),
      glassLit: flat({ color: 0x141a1c, roughness: 0.14, metalness: 0.5, emissive: 0xffc87a, emissiveIntensity: 0.10 }),
      gem: flat({ color: 0x4fd8e8, emissive: 0x0fb8d0, emissiveIntensity: 0.85, roughness: 0.25 }),
      'void': flat({ color: 0x07090b, roughness: 0.95, side: THREE.DoubleSide }),
      // the Heirs' windows: onyx by day, alabaster lit from behind; no one can make the Ancients' glass (LORE.md 6.19)
      onyx: flat({ color: 0x1d1b1f, roughness: 0.22, metalness: 0.15 }),
      onyxLit: flat({ color: 0x242024, roughness: 0.25, emissive: 0xffb060, emissiveIntensity: 0.04 }),
      alab: flat({ color: 0xd9cfba, roughness: 0.45, emissive: 0xffdca4, emissiveIntensity: 0.10 }),
      electric: flat({ color: 0xe4dcc8, roughness: 0.4, emissive: 0xfff0cc, emissiveIntensity: 0.16 }),
      bossBronze: flat({ color: 0x6b5126, roughness: 0.45, metalness: 0.5 }),
      bossAlab: flat({ color: 0xe6dcc6, roughness: 0.4, emissive: 0xffdca4, emissiveIntensity: 0.12 }),
      bossCeladon: flat({ color: 0x8fb8a0, roughness: 0.2, metalness: 0.05 }),
      lamp: flat({ color: 0xfff4d8, roughness: 0.4, emissive: 0xfff0c8, emissiveIntensity: 0.35 }),
      // the heads' metals (rank) and a subject's stone; the veil
      'head.gold': flat({ color: 0xd8b24a, roughness: 0.36, metalness: 0.5, emissive: 0x2a1c04, emissiveIntensity: 1 }),
      'head.silver': flat({ color: 0xc8ccd0, roughness: 0.34, metalness: 0.5 }),
      'head.bronze': flat({ color: 0x8c6a34, roughness: 0.42, metalness: 0.45 }),
      'head.gunmetal': flat({ color: 0x4a5058, roughness: 0.4, metalness: 0.5 }),
      'head.stone': flat({ color: 0xa39c8c, roughness: 0.95 }),
      veil: flat({ color: 0xcfc9bb, roughness: 0.95 }),
      timber: flat({ color: 0x6a4e30, roughness: 0.9 }),
      soil: flat({ color: 0x4a3626, roughness: 1 }),
      // the site's own surfaces, in the house (midway) palette
      pave: FC.mat('pave', H.pave), turf: FC.mat('turf', H.lawn), stone: FC.mat('basalt', H.stone), wall: FC.mat('ashlar', H.wall),
      trim: FC.mat('gold', H.trim), bronze: FC.mat('bronze', 0x8c6a34), ground: FC.mat('ground', 0xb9b2a0), concrete: FC.mat('concrete', FC.eraColor('e4', 'wall')),
      white: FC.mat('white', FC.SRC.sanctum.wall), whiteDeep: FC.mat('white', 0xbdb6a6)
    };
    for (var k in M) if (!M[k].name) M[k].name = 'fc.' + k;
    return M;
  };

  var LIT = { glass: 0.6, glassLit: 0.10, gem: 0.85, onyxLit: 0.04, alab: 0.10, electric: 0.16, bossAlab: 0.12, lamp: 0.35 };
  var NIGHT = { glass: 0.6, glassLit: 1.9, gem: 2.4, onyxLit: 0.55, alab: 1.5, electric: 2.6, bossAlab: 1.4, lamp: 3.2 };
  FC.setNight = function (k) {
    var nk = k == null ? 0 : k, m = FC.mats();
    for (var n in LIT) m[n].emissiveIntensity = LIT[n] + NIGHT[n] * nk;
    for (var c in CACHE) if (CACHE[c].userData.fam === 'gold') CACHE[c].emissiveIntensity = 1.0 + 1.2 * nk;
    return nk;
  };

  var ROLE = { hull: 1, roof: 1, gold: 1, stone: 1 }, PANE = { glass: 1, glassLit: 1, gem: 1 };
  function resolve(style, name) {
    var m = FC.mats(), st = style ? FC.STYLES[style] : null;
    if (st && ROLE[name]) return FC.mat(st[name][0], st[name][1]);
    if (st && PANE[name]) return m[st[name]];
    if (m[name]) return m[name];
    throw new Error('FC.finish: no material for the bucket "' + name + '"' + (style ? ' in style ' + style : ''));
  }
  FC.finish = function (B, prefix, label, style) {
    var G = new THREE.Group(), tris = 0, calls = 0;
    G.name = prefix;
    for (var name in B.b) {
      var q = B.b[name];
      if (!q.i.length) continue;
      var g = new THREE.BufferGeometry();
      g.setAttribute('position', new THREE.Float32BufferAttribute(q.p, 3));
      g.setAttribute('normal', new THREE.Float32BufferAttribute(q.n, 3));
      g.setAttribute('uv', new THREE.Float32BufferAttribute(q.u, 2));
      g.setAttribute('color', new THREE.Float32BufferAttribute(q.c, 3));
      g.setIndex(q.p.length / 3 > 65535 ? new THREE.Uint32BufferAttribute(q.i, 1) : new THREE.Uint16BufferAttribute(q.i, 1));
      g.computeBoundingSphere();
      g.computeBoundingBox();
      // a bucket named `<material>.<mark>` is that material in a mesh of its own, the mark set in its userData:
      // `ceiling` a face turned down by design (the underside of a raised solid: exempt from the inside-out audit, core/biome
      // BIO.insideOut), `door` a door's leaf (not structure), `up` and `cut` the interiors' (57-fc-interiors.js)
      var mark = /\.(ceiling|door|up|cut)$/.exec(name), mat = resolve(style, mark ? name.slice(0, mark.index) : name), mesh = new THREE.Mesh(g, mat);
      if (mark) mesh.userData[mark[1]] = true;
      mesh.name = prefix + '.' + name;
      mesh.userData.inspectLabel = (label || prefix) + ' (' + name + ')';
      if (mat.map) mesh.userData.cap = true;
      G.add(mesh);
      tris += q.i.length / 3;
      calls++;
    }
    G.userData = { tris: Math.round(tris), calls: calls };
    return G;
  };

  // Everything the builder draws funnels through B.face: wrap it, and B draws in a turned and moved frame. Local +z
  // goes to (-sin yaw, cos yaw): yaw = th - PI/2 points local +z down the axis th, as FC.W does.
  FC.xf = function (B, yaw, tx, ty, tz, fn) {
    var c = Math.cos(yaw), s = Math.sin(yaw), face = B.face;
    B.face = function (name, pts, N, opt) {
      var q = pts.map(function (p) { return [tx + p[0] * c - p[2] * s, ty + p[1], tz + p[0] * s + p[2] * c]; });
      var o = opt;
      if (opt && opt.colFn) { o = Object.assign({}, opt); delete o.colFn; }
      face(name, q, N ? [N[0] * c - N[2] * s, N[1], N[0] * s + N[2] * c] : null, o);
    };
    try { fn(); } finally { B.face = face; }
  };
  FC.yawTo = function (fx, fz) { return Math.atan2(fz, fx) - Math.PI / 2; };
})();
