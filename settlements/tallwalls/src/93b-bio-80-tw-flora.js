/* ================================================================= TALLWALLS FLORA BUILD & SACRED NEMETON SPECIMENS
   [web] Wires packed library detail maps onto SHIGH.MAT, runs SHIGH.build for Greenstep's right-handed spiral trees
   (trumpet, coilbark, volute, crozier, screwpine, ruffle), plants sacred nemeton specimens around the Vrinemeton
   Skylight Rim, and exposes window._flora (?flora=0 skips). */

window._flora = null;
if (TW_FLORA && new URLSearchParams(location.search).get('flora') !== '0') {
  const t0 = performance.now();
  try {
    const Lp = typeof KMAT !== 'undefined' && KMAT.mode === 'lib' ? KMAT.packed(KIT.pack, 'f_plant') : null;
    if (Lp && Lp.map && typeof KHOOK !== 'undefined' && SHIGH.MAT) {
      const Tp = KMAT.textures(Lp, { aniso: TEXANISO });
      const pgain = 1 / Math.max(0.05, Math.pow(Lp.mean == null ? 0.55 : Lp.mean, 2.2));
      const ptile = 1 / ((Lp.scale && Lp.scale[0]) == null ? 0.6 : Lp.scale[0]);
      for (const mk of ['vcol', 'vsway', 'vhang']) {
        const m = SHIGH.MAT[mk];
        if (!m || m.map) continue;
        m.map = Tp.map;
        KHOOK.add(m, 'tw-bio-vdet', {
          uniforms: { uTwBioTile: { value: ptile }, uTwBioGain: { value: pgain } },
          fragment: {
            head: 'uniform float uTwBioTile;\nuniform float uTwBioGain;\n',
            at: [{ at: 'map_fragment', replace: '#ifdef USE_MAP\nvec4 texelColor=texture2D(map,vFlWP.xz*uTwBioTile)*0.5+texture2D(map,(vFlWP.xy+vFlWP.zy)*0.5*uTwBioTile)*0.5;texelColor=mapTexelToLinear(texelColor);diffuseColor.rgb*=texelColor.rgb*uTwBioGain;\n#endif' }]
          }
        });
      }
      const shKit = typeof BIO !== 'undefined' && BIO.kits && BIO.kits.shigh;
      const farK = shKit && shKit.buckets && shKit.buckets.far;
      const farM = (farK && farK.mat) || (SHIGH.MAT && SHIGH.MAT.far) || null;
      if (farM && !farM.map) {
        farM.map = Tp.map;
        KHOOK.add(farM, 'tw-bio-fdet', {
          uniforms: { uTwFarTile: { value: ptile }, uTwFarGain: { value: pgain } },
          vertex: {
            head: 'varying vec3 vTwFarWP;\n',
            at: [{ at: 'begin_vertex', after: 'vec4 _twFarP=vec4(transformed,1.0);\n#ifdef USE_INSTANCING\n_twFarP=instanceMatrix*_twFarP;\n#endif\nvTwFarWP=(modelMatrix*_twFarP).xyz;' }]
          },
          fragment: {
            head: 'varying vec3 vTwFarWP;\nuniform float uTwFarTile;\nuniform float uTwFarGain;\n',
            at: [{ at: 'map_fragment', replace: '#ifdef USE_MAP\nvec4 texelColor=texture2D(map,vTwFarWP.xz*uTwFarTile)*0.5+texture2D(map,(vTwFarWP.xy+vTwFarWP.zy)*0.5*uTwFarTile)*0.5;texelColor=mapTexelToLinear(texelColor);diffuseColor.rgb*=texelColor.rgb*uTwBioGain;\n#endif' }]
          }
        });
      }
    }
    const Ls = typeof KMAT !== 'undefined' && KMAT.mode === 'lib' ? KMAT.packed(KIT.pack, 'f_fruitSkin') : null;
    if (Ls && Ls.map && typeof KHOOK !== 'undefined' && SHIGH.MAT && SHIGH.MAT.solid && !SHIGH.MAT.solid.map) {
      const Ts = KMAT.textures(Ls, { aniso: TEXANISO });
      const sgain = 1 / Math.max(0.05, Math.pow(Ls.mean == null ? 0.6 : Ls.mean, 2.2));
      const stile = 1 / ((Ls.scale && Ls.scale[0]) == null ? 0.15 : Ls.scale[0]);
      SHIGH.MAT.solid.map = Ts.map;
      KHOOK.add(SHIGH.MAT.solid, 'tw-bio-sdet', {
        uniforms: { uTwSolTile: { value: stile }, uTwSolGain: { value: sgain } },
        vertex: {
          head: 'varying vec3 vTwSolWP;\n',
          at: [{ at: 'begin_vertex', after: 'vec4 _twSolP=vec4(transformed,1.0);\n#ifdef USE_INSTANCING\n_twSolP=instanceMatrix*_twSolP;\n#endif\nvTwSolWP=(modelMatrix*_twSolP).xyz;' }]
        },
        fragment: {
          head: 'varying vec3 vTwSolWP;\nuniform float uTwSolTile;\nuniform float uTwSolGain;\n',
          at: [{ at: 'map_fragment', replace: '#ifdef USE_MAP\nvec4 texelColor=texture2D(map,vTwSolWP.xz*uTwSolTile)*0.5+texture2D(map,(vTwSolWP.xy+vTwSolWP.zy)*0.5*uTwSolTile)*0.5;texelColor=mapTexelToLinear(texelColor);diffuseColor.rgb*=texelColor.rgb*uTwSolGain;\n#endif' }]
        }
      });
    }

    SHIGH.IMPOSTORS = false;
    const out = SHIGH.build({ R: TW_FLORA.R, quality: 0.42 });
    const speciesCounts = {};
    if (out.bySpecies) {
      for (const part of out.bySpecies.split(' ')) {
        const kv = part.split(':');
        if (kv.length === 2) speciesCounts[kv[0]] = +kv[1];
      }
    }

    /* Sacred Vrinemeton Skylight Rim & Veil Basin right-handed spiral specimen trees */
    const anchors = [
      { key: 'trumpet', pts: [[-26, -12], [26, -12], [-25, -44], [25, -44], [-32, -28], [32, -28]], salt: 9811 },
      { key: 'coilbark', pts: [[-38, -8], [38, -8], [-68, 22], [68, 22]], salt: 9812 },
      { key: 'crozier', pts: [[-48, -685], [48, -685], [-135, -708], [135, -708]], salt: 9813 },
      { key: 'screwpine', pts: [[-92, -672], [92, -672], [-220, 180], [220, 180]], salt: 9814 }
    ];
    let addedHeroes = 0;
    for (let i = 0; i < anchors.length; i++) {
      const a = anchors[i];
      const kb = BIO.kitBuilder('shigh', a.key);
      if (!kb) continue;
      for (let j = 0; j < a.pts.length; j++) {
        const ax = a.pts[j][0], az = a.pts[j][1];
        if (Math.hypot(ax - TW.SKYLIGHT.x, az - TW.SKYLIGHT.z) < TW.SKYLIGHT.r + 3.0) continue;
        if (!TW_CITY.get().floraClear(ax, az, 2.5)) continue;
        if (TW_FLORA.space && TW_FLORA.space.query(ax, az, 2.8).length > 0) continue;
        BIO.fn.reseed(KRAND.hash(a.salt, j, 3));
        const tr = kb.make(ax, tallwallsH(ax, az), az);
        BIO.fn.reseed(tr.seed * 7919 + 17);
        kb.grow(tr, 2);
        speciesCounts[a.key] = (speciesCounts[a.key] == null ? 0 : speciesCounts[a.key]) + 1;
        addedHeroes++;
      }
    }

    const baked = BIO.bake();
    FRAME_HOOKS.push(() => {
      camera.updateMatrixWorld();
      BIO.lodTick(camera);
    });
    window._flora = {
      kit: 'shighlands',
      trees: (out.trees == null ? 0 : out.trees) + addedHeroes,
      species: speciesCounts,
      under: out.under || {},
      instances: baked ? baked.inst : 0,
      records: TW_FLORA.tags ? TW_FLORA.tags.records.length : 0,
      ms: Math.round(performance.now() - t0)
    };
  } catch (e) {
    reportErr('flora ' + (e.stack || e));
  }
}
