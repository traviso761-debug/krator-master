/* ======================================================================
   Voth: procedural modular Imperial Voth housing (voth-modular)
   culture: 'voth'   |   source: 'voth-modular'
   Draws pure [G data] records from VMOD (mod/voth-mod-record.js) through
   the catalog F API with library PBR detail-map surface families.
   ====================================================================== */
(function () {
  'use strict';

  /* ---- Voth ashen palette (from src/05-palette.js) ---- */
  const STONE_POOR = [0x8b8069, 0x7e7460, 0x968b73, 0x726851, 0x877d66];
  const STONE = [0x8c8579, 0x958e80, 0x87816f, 0x97907f, 0x9a9384, 0x8f8873, 0x928c7c];
  const PALE_ASH = [0xa8a192, 0xb2ab9b, 0x9f9889];
  const MARBLE = [0xe4ddd0, 0xdad2c2, 0xede6d8];
  const BASALT = [0x2b2a28, 0x322f2b, 0x242220];
  const MUD = [0x6b5c46, 0x76664d, 0x6f6149];
  const COPPER = [0x58735b, 0x4e6953, 0x647d58];
  const TERRA = [0xa85538, 0x994b30, 0xb56140];
  const REED = [0x6a6742, 0x767148, 0x5e5b3a];
  const JADE = [0x3f6b56, 0x35594a, 0x4a7d64];
  const PORPH = [0x5e1e2d, 0x6a2434, 0x521826];
  const ASH_BRONZE = [0x8d7b4a, 0x7e6e44, 0x968556];
  const GILT = [0xc59b38, 0xb58d34, 0xd0a53c];
  const SAIL = [0xcfc2a3, 0xc0b190, 0xb8a880, 0xa89878];
  const BANNER = [0x7a2028, 0x8a2f2a, 0x5c4028, 0xcbb08e, 0x8d7a5e, 0x6b5a48];
  const TIMBERS = [0x4a3a28, 0x5a4a34, 0x5d5140];
  const CHICHANI_RED = 0x8c2323;
  const DOOR = 0x1c1a16, TIMBER = 0x4a3a28, IRON = 0x342d26, BRONZE = 0x9a783a, GOLD = 0xd0a53c, GLOW = 0xffcf87, WATER = 0x385254;

  /* ---- library PBR detail-map surface families (materials.json) ---- */
  const FS = 'vsStone/stone', FB = 'vsBasalt/stone', FM = 'vsMud/stone';
  const FZ = 'vsBronze/bronze', FG = 'vsBronze/gold', FV = 'vsVerd/plastic';
  const FW = 'vsWood/wood', FC = 'vsCloth/cloth', FP = 'vsPanel/plastic', FT = 'vsSteel/metal';

  function walkRec(F, kind, ax, ay, az, bx, by, bz, w) {
    if (F.walk) { F.walk(kind, ax, ay, az, bx, by, bz, w); return; }
    const R = typeof window !== 'undefined' ? window.KWALK_REC : null;
    if (!R) return;
    const c = Math.cos(F.ry || 0), s = Math.sin(F.ry || 0), y = F.y || 0;
    R.push({
      kind: kind,
      a: [F.x + ax * c + az * s, F.z - ax * s + az * c, y + ay],
      b: [F.x + bx * c + bz * s, F.z - bx * s + bz * c, y + by],
      w: w
    });
  }

  function pickIdx(arr, seed, tag) {
    return arr[KMODHOUSE.irng(seed, tag, 0, arr.length - 1)];
  }

  function roofPrim(F, x, y, z, w, h, d, col, fam) {
    if (Math.abs(w - d) > 0.05) F.hipRoof(x, y, z, w, h, d, 0, col, fam);
    else F.pyrRoof(x, y, z, w, h, d, 0, col, fam);
  }

  function resolvePalette(H) {
    const sd = H.seed, st = H.style.stoneTone, rt = H.style.roofTone;
    let wall, wallFam = FS, base = pickIdx(BASALT, sd, 'bas');
    if (st === 'stone_poor') { wall = pickIdx(STONE_POOR, sd, 'wl'); wallFam = FS; }
    else if (st === 'mud_ash') { wall = pickIdx(MUD, sd, 'wl'); wallFam = FM; }
    else if (st === 'basalt_ash') { wall = shade(pickIdx(STONE, sd, 'wl'), -0.16); wallFam = FS; }
    else if (st === 'pale_ash') { wall = pickIdx(PALE_ASH, sd, 'wl'); wallFam = FS; }
    else if (st === 'marble_ash' || st === 'basalt_marble') { wall = pickIdx(MARBLE, sd, 'wl'); wallFam = FS; }
    else { wall = pickIdx(STONE, sd, 'wl'); wallFam = FS; }

    let roof, roofFam = FV;
    if (rt === 'reed_olive') { roof = pickIdx(REED, sd, 'rf'); roofFam = FW; }
    else if (rt === 'terracotta') { roof = pickIdx(TERRA, sd, 'rf'); roofFam = FM; }
    else if (rt === 'ash_bronze') { roof = pickIdx(ASH_BRONZE, sd, 'rf'); roofFam = FZ; }
    else if (rt === 'gilt_bronze') { roof = pickIdx(GILT, sd, 'rf'); roofFam = FG; }
    else { roof = pickIdx(COPPER, sd, 'rf'); roofFam = FV; }

    return {
      wall: wall,
      wallFam: wallFam,
      trim: st === 'basalt_marble' ? base : shade(wall, -0.18),
      base: base,
      marble: pickIdx(MARBLE, sd, 'mb'),
      roof: roof,
      roofFam: roofFam,
      timber: pickIdx(TIMBERS, sd, 'tm'),
      cloth: SAIL[H.style.clothIdx % SAIL.length],
      banner: BANNER[H.style.bannerIdx % BANNER.length],
      porph: H.style.porphyry ? pickIdx(PORPH, sd, 'pp') : null,
      jade: H.style.jadeBand ? pickIdx(JADE, sd, 'jd') : null,
      gold: H.style.goldTrim ? GOLD : BRONZE,
      goldFam: H.style.goldTrim ? FG : FZ,
      lit: !!H.style.lit
    };
  }

  /* ---- face-normal kit ---- */
  function makeKit(F, P, H) {
    const K = {}, N = [[0, 1], [0, -1], [1, 0], [-1, 0]];
    K.at = function (B, s, u, off) {
      const n = N[s];
      return s < 2 ? [B.x + u, B.z + n[1] * (B.d / 2 + off)] : [B.x + n[0] * (B.w / 2 + off), B.z + u];
    };
    K.fb = function (B, s, u, y, along, h, dep, off, col, fam) {
      const p = K.at(B, s, u, off);
      F.box(p[0], y, p[1], s < 2 ? along : dep, h, s < 2 ? dep : along, 0, col, fam || P.wallFam);
    };
    K.dia = function (B, s, u, y, k, off, col, fam, th) {
      const p = K.at(B, s, u, off), L = k * Math.SQRT2, t = th || 0.08;
      if (s < 2) F.beam(p[0] - k / 2, y - k / 2, p[1], p[0] + k / 2, y + k / 2, p[1], L, t, col, fam || FS);
      else F.beam(p[0], y - k / 2, p[1] - k / 2, p[0], y + k / 2, p[1] + k / 2, t, L, col, fam || FS);
    };
    K.crest = function (B, s, u, y, off) {
      const cid = H.slots.diamond_crest;
      const gTrim = H.grafts && H.grafts['G.door_trim'];
      if (gTrim === 'voth-scrap:panel_bronze_diamond') {
        K.dia(B, s, u, y, 0.42, off + 0.05, BRONZE, FZ, 0.08);
        K.dia(B, s, u, y, 0.28, off + 0.08, 0xc9c6bb, FP, 0.06);
        return;
      }
      if (cid === 'timber_lintel_mark') {
        K.dia(B, s, u, y, 0.28, off + 0.04, shade(P.timber, 0.15), FW, 0.06);
      } else if (cid === 'porphyry_gold_diamond' && P.porph) {
        K.dia(B, s, u, y, 0.48, off + 0.05, P.porph, FS, 0.08);
        K.dia(B, s, u, y, 0.30, off + 0.09, GOLD, FG, 0.07);
      } else if (cid === 'marble_gate_diamond') {
        K.dia(B, s, u, y, 0.42, off + 0.05, P.marble, FS, 0.08);
        K.dia(B, s, u, y, 0.22, off + 0.08, BRONZE, FZ, 0.06);
      } else {
        K.dia(B, s, u, y, 0.36, off + 0.05, P.marble, FS, 0.07);
      }
    };

    K.win = function (B, s, u, y, ww, wh, kind, o) {
      o = o || {};
      const off = o.off || 0, j = 0.14;
      const lit = o.lit != null ? o.lit : (P.lit && (s === 0 || s === 1));
      const pointed = kind === 'velothi_pointed_slit' || kind === 'mournhold_lancet';
      K.fb(B, s, u, y, ww, wh, 0.22, off - 0.04, lit ? GLOW : DOOR, lit ? 'glow' : FW);
      [-1, 1].forEach(function (k) {
        K.fb(B, s, u + k * (ww / 2 + j / 2), y, j, wh, 0.26, off + 0.06, kind === 'mournhold_lancet' ? P.marble : P.trim, FS);
      });
      let top = y + wh;
      if (pointed) {
        K.fb(B, s, u, top, ww * 0.58, 0.22, 0.22, off - 0.03, lit ? GLOW : DOOR, lit ? 'glow' : FW);
        K.fb(B, s, u, top + 0.22, ww * 0.28, 0.16, 0.24, off + 0.04, kind === 'mournhold_lancet' && P.porph ? P.porph : P.trim, FS);
        top += 0.36;
      }
      K.fb(B, s, u, top, ww + j * 2 + 0.14, 0.18, 0.3, off + 0.09, kind === 'mournhold_lancet' && P.porph ? P.porph : P.trim, FS);
      if (y > 0.22) K.fb(B, s, u, y - 0.14, ww + j * 2 + 0.18, 0.14, 0.34, off + 0.11, P.trim, FS);

      /* opt-in Chichani Hoysala rosette jali screen graft */
      if (H.grafts && H.grafts['G.window_grill'] === 'chichani:hoysala_jali_screen' && !lit) {
        K.fb(B, s, u, y + 0.04, ww - 0.04, wh - 0.08, 0.06, off + 0.05, 0x6f735e, FS);
        K.dia(B, s, u, y + wh * 0.5, Math.min(ww, wh) * 0.28, off + 0.08, P.marble, FS, 0.05);
      } else if (kind === 'barred_win') {
        [-0.25, 0, 0.25].forEach(function (f) {
          const p = K.at(B, s, u + ww * f, off + 0.08);
          F.rod(p[0], y, p[1], p[0], y + wh, p[1], 0.025, IRON, FT);
        });
      } else if (kind === 'shuttered_win' || (kind === 'hlaalu_sill_win' && s === 0)) {
        [-1, 1].forEach(function (k) {
          K.fb(B, s, u + k * (ww * 0.5 + j + 0.16), y, ww * 0.38, wh, 0.06, off + 0.1, shade(P.timber, 0.08), FW);
        });
      }
    };

    K.door = function (B, s, u, y, dw, dh, o) {
      o = o || {};
      const off = o.off || 0, ground = o.ground != null ? o.ground : 0, j = 0.24;
      /* record real door position at true elevation/facing (archway:true because Voth bakes its timber/porphyry leaf in mesh) */
      if (F) {
        if (!Array.isArray(F.doors)) F.doors = [];
        const dp = K.at(B, s, u, off + 0.05);
        const dyaw = s === 0 ? 0 : (s === 1 ? Math.PI : (s === 2 ? Math.PI / 2 : -Math.PI / 2));
        F.doors.push({
          id: (H.id || 'voth_mod') + '.d' + F.doors.length,
          at: [+(dp[0] + (F.x || 0)).toFixed(3), +(y + (F.y || 0)).toFixed(3), +(dp[1] + (F.z || 0)).toFixed(3)],
          w: +dw.toFixed(3),
          h: +dh.toFixed(3),
          yaw: dyaw,
          archway: true
        });
      }
      const pointed = H.slots['F.door'] === 'pointed_velothi_door' || H.slots['F.door'] === 'palazzo_pointed_loggia';
      const leafCol = P.porph && o.main ? P.porph : shade(P.timber, -0.08);
      K.fb(B, s, u, y, dw, dh, 0.24, off - 0.04, DOOR, FW);
      K.fb(B, s, u, y, dw - 0.1, dh - 0.05, 0.1, off + 0.05, leafCol, FW);
      [0.26, 0.68].forEach(function (f) { K.fb(B, s, u, y + dh * f, dw - 0.16, 0.08, 0.05, off + 0.11, IRON, FT); });
      [-1, 1].forEach(function (k) {
        K.fb(B, s, u + k * (dw / 2 + j / 2), y, j, dh + 0.08, 0.34, off + 0.09, P.trim, FS);
      });
      let top = y + dh;
      if (pointed) {
        K.fb(B, s, u, top, dw * 0.65, 0.24, 0.28, off + 0.06, P.trim, FS);
        top += 0.22;
      }
      K.fb(B, s, u, top, dw + j * 2 + 0.28, 0.28, 0.42, off + 0.12, P.porph && o.main ? P.porph : shade(P.trim, -0.06), FS);

      /* steps down to ground */
      const rise = y - ground;
      if (rise > 0.08) {
        const n = Math.max(1, Math.min(4, Math.round(rise / 0.22)));
        for (let i = 0; i < n; i++) {
          const dep = 0.26 * (i + 1);
          K.fb(B, s, u, ground, dw + 0.5 + 0.08 * i, rise * (n - i) / n, dep, off + dep / 2, P.base, FB);
        }
      } else {
        K.fb(B, s, u, ground, dw + 0.5, 0.12, 0.48, off + 0.22, P.base, FB);
      }

      if (o.crest) K.crest(B, s, u, top + 0.62, off + 0.1);

      /* opt-in Chichani door_trim grafts (kept clear of doorway opening) */
      const dt = o.main && H.grafts ? H.grafts['G.door_trim'] : null;
      if (dt === 'chichani:keyhole_fret_collar') {
        [-1, 1].forEach(function (k) {
          K.fb(B, s, u + k * (dw / 2 + j + 0.14), y, 0.22, dh * 0.72, 0.38, off + 0.12, P.base, FB);
          K.fb(B, s, u + k * (dw / 2 + j + 0.06), y + dh * 0.72, 0.34, dh * 0.32, 0.4, off + 0.13, P.base, FB);
        });
        K.fb(B, s, u, top + 0.28, dw + j * 2 + 0.6, 0.18, 0.44, off + 0.15, CHICHANI_RED, FM);
      } else if (dt === 'chichani:clan_tristrip_banner') {
        const bu = u + (u <= 0 ? (dw / 2 + 0.72) : -(dw / 2 + 0.72));
        const bp = K.at(B, s, bu, off + 0.22);
        const by = Math.max(y + 2.35, top + 0.15);
        F.rod(bp[0] - (s < 2 ? 0.38 : 0), by, bp[1] - (s < 2 ? 0 : 0.38),
          bp[0] + (s < 2 ? 0.38 : 0), by, bp[1] + (s < 2 ? 0 : 0.38), 0.03, BRONZE, FZ);
        [-0.22, 0, 0.22].forEach(function (du, idx) {
          K.fb(B, s, bu + du, by - 1.15, 0.15, 1.15, 0.04, off + 0.22, idx === 1 ? 0xd4b475 : CHICHANI_RED, FC);
        });
      }

      /* door hood / awning (bracketed, zero poles in doorway!) */
      if (o.hood) {
        const gAwn = H.grafts && H.grafts['G.awning'];
        const proj = gAwn === 'voth-scrap:hull_plate_hood' ? 1.05 : (VMOD.PARTS[o.hood] ? VMOD.PARTS[o.hood].proj : 1.0);
        if (proj > 0) {
          const hw = dw + 0.9, hy = top + 0.18;
          if (gAwn === 'voth-scrap:hull_plate_hood') {
            K.fb(B, s, u, hy, hw, 0.09, proj, off + proj / 2, pickIdx(COPPER, H.seed, 'gh'), FV);
          } else if (o.hood === 'timber_bracket_hood') {
            K.fb(B, s, u, hy, hw, 0.12, proj, off + proj / 2, P.roof, P.roofFam);
          } else {
            K.fb(B, s, u, hy, hw, 0.07, proj, off + proj / 2, P.cloth, FC);
            K.fb(B, s, u, hy - 0.1, hw, 0.1, 0.1, off + proj - 0.05, P.timber, FW);
          }
          [-1, 1].forEach(function (k) {
            const a = K.at(B, s, u + k * (hw / 2 - 0.12), off + 0.04);
            const b = K.at(B, s, u + k * (hw / 2 - 0.12), off + proj - 0.08);
            F.beam(a[0], hy - 0.5, a[1], b[0], hy - 0.04, b[1], 0.1, 0.1, P.timber, FW);
          });
        }
      }
    };

    /* ring parapet with clean stair/ladder opening gaps: [{s, u, len}] */
    K.parapet = function (B, y, h, t, gaps) {
      for (let s = 0; s < 4; s++) {
        const L = s < 2 ? B.w : B.d;
        let segs = [[-L / 2, L / 2]];
        (gaps || []).forEach(function (g) {
          if (g.s !== s) return;
          const nx = [], a = g.u - g.len / 2, b = g.u + g.len / 2;
          segs.forEach(function (sg) {
            if (b <= sg[0] || a >= sg[1]) { nx.push(sg); return; }
            if (a > sg[0]) nx.push([sg[0], a]);
            if (b < sg[1]) nx.push([b, sg[1]]);
          });
          segs = nx;
        });
        segs.forEach(function (sg) {
          const len = sg[1] - sg[0], mid = (sg[0] + sg[1]) / 2;
          if (len < 0.08) return;
          K.fb(B, s, mid, y, len, h, t, -t / 2, P.wall, P.wallFam);
          K.fb(B, s, mid, y + h, len + 0.04, 0.11, t + 0.1, -t / 2, P.trim, FS);
        });
      }
      /* opt-in Chichani amalaka Sun-wheel & brass trident finial on rich parapets */
      if (H.grafts && H.grafts['G.parapet_accent'] === 'chichani:amalaka_sun_finial') {
        [[-1, 1], [1, 1]].forEach(function (c) {
          const px = B.x + c[0] * (B.w / 2 - 0.22), pz = B.z + c[1] * (B.d / 2 - 0.22), py = y + h + 0.11;
          F.cyl(px, py, pz, 0.26, 0.16, 0, P.trim, FS);
          F.ell(px, py + 0.28, pz, 0.34, 0.14, 0.34, 0, P.marble, FS);
          F.rod(px, py + 0.38, pz, px, py + 0.92, pz, 0.03, BRONZE, FZ);
          [-0.12, 0.12].forEach(function (dx) { F.rod(px + dx, py + 0.62, pz, px + dx, py + 0.86, pz, 0.02, BRONZE, FZ); });
          F.rod(px - 0.14, py + 0.62, pz, px + 0.14, py + 0.62, pz, 0.02, BRONZE, FZ);
        });
      }
    };

    /* navigable exterior masonry stair */
    K.stair = function (x0, z0, x1, z1, y0, y1, wd) {
      const ax = Math.abs(x1 - x0) > Math.abs(z1 - z0);
      const L = ax ? (x1 - x0) : (z1 - z0);
      const n = Math.max(3, Math.round((y1 - y0) / 0.26));
      const run = L / n, rise = (y1 - y0) / n;
      walkRec(F, 'stair', x0, y0, z0, x1, y1, z1, wd);
      for (let i = 0; i < n; i++) {
        const c = run * (i + 0.5), top = y0 + rise * (i + 1);
        const cx = ax ? x0 + c : x0, cz = ax ? z0 : z0 + c;
        F.box(cx, y0, cz, ax ? Math.abs(run) + 0.02 : wd, top - y0, ax ? wd : Math.abs(run) + 0.02, 0,
          i % 2 ? shade(P.wall, -0.06) : shade(P.wall, -0.12), FS);
      }
      /* parapet stringer rail */
      const rx = ax ? 0 : (x0 >= 0 ? wd / 2 - 0.06 : -wd / 2 + 0.06);
      const rz = ax ? (z0 >= 0 ? wd / 2 - 0.06 : -wd / 2 + 0.06) : 0;
      F.beam(x0 + rx, y0 + 0.72, z0 + rz, x1 + rx, y1 + 0.72, z1 + rz, 0.1, 0.1, P.timber, FW);
      [0, 0.5, 1].forEach(function (t) {
        const px = x0 + (x1 - x0) * t + rx, pz = z0 + (z1 - z0) * t + rz, py = y0 + (y1 - y0) * t;
        F.rod(px, py, pz, px, py + 0.72, pz, 0.04, P.timber, FW);
      });
    };

    /* navigable exterior timber ladder (stiles grounded at y0, optional lean [lx,lz] at base, rungs stop cleanly at deck rim y1) */
    K.ladder = function (x, z, y0, y1, alongZ, lean) {
      const lx = lean ? (lean[0] || 0) : 0, lz = lean ? (lean[1] || 0) : 0;
      walkRec(F, 'ladder', x + lx, y0, z + lz, x, y1, z, 0.55);
      const sx = alongZ ? 0 : 0.24, sz = alongZ ? 0.24 : 0, grabH = 0.48, span = Math.max(0.4, y1 - y0);
      [-1, 1].forEach(function (k) {
        /* main stiles from ground (y0) cleanly to deck rim (y1) */
        F.rod(x + lx + k * sx, y0, z + lz + k * sz, x + k * sx, y1, z + k * sz, 0.042, P.timber, FW);
        /* short vertical grab-handles rising above deck rim */
        F.rod(x + k * sx, y1, z + k * sz, x + k * sx, y1 + grabH, z + k * sz, 0.038, P.timber, FW);
      });
      const n = Math.max(3, Math.round(span / 0.30));
      for (let i = 1; i <= n; i++) {
        const f = i / (n + 0.35);
        const yy = y0 + f * span;
        if (yy > y1 - 0.06) break;
        const rx = x + lx * (1 - f), rz = z + lz * (1 - f);
        F.rod(rx - sx, yy, rz - sz, rx + sx, yy, rz + sz, 0.026, P.timber, FW);
      }
    };

    /* flat-framed cloth canopy (never tilted boxes) */
    K.canopy = function (x, z, y, w, d, h) {
      const top = y + h;
      [[-1, -1], [1, -1], [-1, 1], [1, 1]].forEach(function (c) {
        F.rod(x + c[0] * (w / 2 - 0.08), y, z + c[1] * (d / 2 - 0.08),
          x + c[0] * (w / 2 - 0.08), top - 0.05, z + c[1] * (d / 2 - 0.08), 0.06, P.timber, FW);
      });
      [-1, 1].forEach(function (k) {
        F.box(x, top - 0.14, z + k * (d / 2 - 0.06), w, 0.1, 0.1, 0, P.timber, FW);
        F.box(x + k * (w / 2 - 0.06), top - 0.14, z, 0.1, 0.1, d, 0, P.timber, FW);
      });
      F.box(x, top - 0.04, z, w + 0.12, 0.06, d + 0.12, 0, P.cloth, FC);
      F.box(x, top - 0.32, z + d / 2 + 0.04, w + 0.08, 0.28, 0.03, 0, shade(P.cloth, -0.12), FC);
    };

    K.pergola = function (x, z, y, w, d, h) {
      [[-1, -1], [1, -1], [-1, 1], [1, 1]].forEach(function (c) {
        F.box(x + c[0] * (w / 2 - 0.1), y, z + c[1] * (d / 2 - 0.1), 0.18, h, 0.18, 0, P.timber, FW);
      });
      [-1, 1].forEach(function (k) { F.box(x, y + h, z + k * (d / 2 - 0.1), w + 0.24, 0.16, 0.16, 0, P.timber, FW); });
      const nj = Math.max(3, Math.round(w / 0.65));
      for (let i = 0; i <= nj; i++) {
        F.box(x - w / 2 + w * i / nj, y + h + 0.16, z, 0.09, 0.1, d + 0.28, 0, shade(P.timber, 0.12), FW);
      }
      F.box(x, y + h + 0.26, z, w - 0.1, 0.05, d - 0.1, 0, P.cloth, FC);
    };

    K.jar = function (x, z, y, s, col) {
      const c = col || 0x8a5a3a;
      F.blob(x, y + 0.38 * s, z, 0.28 * s, 0.76 * s, 0, c, FM);
      F.cyl(x, y + 0.72 * s, z, 0.14 * s, 0.14 * s, 0, shade(c, -0.14), FM);
    };
    K.crate = function (x, z, y, s) {
      F.box(x, y, z, 0.72 * s, 0.58 * s, 0.72 * s, 0.12, shade(P.timber, 0.14), FW);
      F.box(x, y + 0.26 * s, z, 0.76 * s, 0.06, 0.76 * s, 0.12, P.timber, FW);
    };
    K.cistern = function (x, z, y, r, h) {
      F.cyl(x, y, z, r, h, 0, shade(P.wall, -0.1), FS);
      F.cyl(x, y + h, z, r + 0.06, 0.1, 0, P.trim, FS);
      F.cyl(x, y + h + 0.1, z, r * 0.65, 0.08, 0, P.timber, FW);
    };

    /* lived-in roof life: loft room + flat-framed canopy/pergola + cistern/jars/crates */
    K.roofLife = function (B, y, loft, stairSide) {
      const rl = H.slots.roof_life, sgn = stairSide || 1;
      let freeZ0 = B.z - B.d / 2 + 0.45;
      if (loft) {
        const lx = B.x - sgn * (B.w / 2 - loft.w / 2 - 0.38);
        const lz = B.z - B.d / 2 + loft.d / 2 + 0.38;
        const LB = { x: lx, z: lz, w: loft.w, d: loft.d };
        F.box(lx, y, lz, loft.w, loft.h, loft.d, 0, shade(P.wall, 0.04), P.wallFam);
        F.box(lx, y + loft.h - 0.16, lz, loft.w + 0.22, 0.18, loft.d + 0.22, 0, P.trim, FS);
        K.door(LB, 0, 0, y, 0.92, Math.min(1.92, loft.h - 0.22), { ground: y });
        K.win(LB, sgn > 0 ? 2 : 3, 0, y + 0.85, 0.62, 0.78, H.slots['S.win']);
        K.win(LB, 1, 0, y + 0.85, 0.62, 0.78, H.slots['S.win']);
        /* flue */
        F.box(lx - sgn * (loft.w * 0.28), y + loft.h, lz - loft.d * 0.22, 0.44, 0.52, 0.44, 0, P.trim, FS);
        freeZ0 = lz + loft.d / 2 + 0.28;
      }
      const remD = (B.z + B.d / 2 - 0.42) - freeZ0;
      const cw = Math.min(B.w - 1.3, 3.4), cd = Math.max(1.5, Math.min(remD - 0.2, 2.6));
      const cx = B.x - sgn * Math.min(0.45, (B.w - cw) * 0.25), cz = freeZ0 + cd / 2;
      if (rl === 'pergola_terrace' || rl === 'rooftop_pavilion_court') {
        K.pergola(cx, cz, y, cw, cd, 2.25);
      } else {
        K.canopy(cx, cz, y, cw, cd, 2.2);
      }
      /* storage props tucked neatly inside parapet corners */
      const px = B.x + sgn * (B.w / 2 - 0.72), pz = B.z + B.d / 2 - 0.75;
      K.cistern(px, pz, y, 0.42, 0.88);
      K.jar(px, pz - 0.95, y, 0.85);
      K.crate(B.x - sgn * (B.w / 2 - 0.78), pz, y, 0.85);
      K.jar(B.x - sgn * (B.w / 2 - 0.78), pz - 0.82, y, 0.75, 0x765840);
    };

    /* threshold / yard dress & grafts (always outside doorZone!) */
    K.yardDress = function (xSide, zFront, y) {
      const yd = H.grafts && H.grafts['G.yard_dress'] ? H.grafts['G.yard_dress'] : H.slots['Y.dress'];
      if (yd === 'chichani:pithoi_bloodreed_urns') {
        K.jar(xSide, zFront, y, 1.15, CHICHANI_RED);
        K.jar(xSide + (xSide > 0 ? -0.58 : 0.58), zFront + 0.12, y, 0.92, 0x8a5a3a);
        for (let i = -1; i <= 1; i++) {
          F.rod(xSide + i * 0.08, y + 0.45, zFront, xSide + i * 0.14, y + 1.38, zFront + 0.06, 0.025, CHICHANI_RED, FW);
        }
      } else if (yd === 'voth-scrap:tank_cistern_stand') {
        F.cyl(xSide, y, zFront, 0.52, 0.25, 0, P.base, FB);
        F.cyl(xSide, y + 0.25, zFront, 0.44, 0.95, 0, 0xc9c6bb, FP);
        F.cyl(xSide, y + 0.72, zFront, 0.46, 0.07, 0, IRON, FT);
      } else if (yd === 'velothi_ancestor_shrine') {
        F.frustum(xSide, y, zFront, 0.46, 0.36, 1.45, 0, P.trim, FS, 4);
        F.box(xSide, y + 0.55, zFront + 0.34, 0.34, 0.52, 0.08, 0, DOOR, FW);
        F.ball(xSide, y + 0.72, zFront + 0.36, 0.09, GLOW, 'glow');
        F.cone(xSide, y + 1.45, zFront, 0.4, 0.48, Math.PI / 4, P.roof, P.roofFam);
      } else if (yd === 'courtyard_brazier_urns') {
        F.cyl(xSide, y, zFront, 0.32, 0.72, 0, P.marble, FS);
        F.cyl(xSide, y + 0.72, zFront, 0.42, 0.18, 0, BRONZE, FZ);
        F.blob(xSide, y + 0.94, zFront, 0.26, 0.18, 0, GLOW, 'glow');
      } else if (yd === 'quay_mooring_tie') {
        for (let i = 0; i < 4; i++) F.cyl(xSide, y + i * 0.36, zFront, 0.13, 0.36, 0, i % 2 ? P.marble : P.timber, FW);
        F.cone(xSide, y + 1.44, zFront, 0.18, 0.28, 0, BRONZE, FZ);
      } else {
        K.jar(xSide, zFront, y, 0.95);
        K.crate(xSide + (xSide > 0 ? -0.65 : 0.65), zFront, y, 0.85);
      }
    };

    /* ribbed dome helper */
    K.ribbedDome = function (x, z, y, r, h, ribs, finH) {
      F.cyl(x, y, z, r * 1.03, 0.22, 0, P.trim, FS);
      F.dome(x, y + 0.18, z, r, h, 0, P.roof, P.roofFam);
      for (let i = 0; i < ribs; i++) {
        const a = i / ribs * TAU;
        let px = null;
        for (let k = 0; k <= 4; k++) {
          const ph = k / 4 * Math.PI * 0.48;
          const q = [x + Math.sin(a) * Math.cos(ph) * r * 1.01, y + 0.18 + Math.sin(ph) * h * 1.01, z + Math.cos(a) * Math.cos(ph) * r * 1.01];
          if (px) F.rod(px[0], px[1], px[2], q[0], q[1], q[2], Math.max(0.03, r * 0.022), P.gold, P.goldFam);
          px = q;
        }
      }
      const top = y + 0.18 + h;
      F.cyl(x, top - 0.08, z, 0.16, 0.22, 0, P.gold, P.goldFam);
      F.rod(x, top + 0.1, z, x, top + finH - 0.16, z, 0.045, P.gold, P.goldFam);
      F.ball(x, top + finH - 0.12, z, 0.15, P.gold, P.goldFam);
    };

    /* capped Velothi pylon */
    K.pylon = function (x, z, y, r, h, capH) {
      F.frustum(x, y, z, r, r * 0.74, h, 0, shade(P.wall, -0.05), FS, 4);
      F.box(x, y + h, z, r * 1.62, 0.14, r * 1.62, 0, P.trim, FS);
      F.cone(x, y + h + 0.14, z, r * 0.95, capH, Math.PI / 4, P.roof, P.roofFam);
    };

    return K;
  }

  /* ================================================================ 10 MASSING BUILDERS */
  function drawHouse(F, H) {
    F.shift(-H.need.cx, -H.need.cz);
    const P = resolvePalette(H);
    const K = makeKit(F, P, H);
    const M = H.frame, sgn = M.stairSide;
    const w0 = H.slots['F.win.0'], w1 = H.slots['F.win.1'] || w0, ws = H.slots['S.win'];
    const hood = H.slots['F.awn'] !== 'awn_none' || (H.grafts && H.grafts['G.awning']) ? H.slots['F.awn'] : null;

    if (M.kind === 'shore_pile_shack') {
      const dZ0 = -M.D / 2 - 0.45, dZ1 = M.D / 2 + M.deckFront, dCz = (dZ0 + dZ1) / 2;
      /* brackish bay timber piles & cross braces */
      const xs = [-M.deckW / 2 + 0.22, 0, M.deckW / 2 - 0.22];
      const zs = [dZ0 + 0.22, 0, dZ1 - 0.22];
      xs.forEach(function (px) {
        zs.forEach(function (pz) { F.cyl(px, 0, pz, 0.14, M.deckY, 0, P.timber, FW); });
      });
      [-1, 1].forEach(function (k) {
        F.beam(k * (M.deckW / 2 - 0.22), 0.25, dZ0 + 0.25, k * (M.deckW / 2 - 0.22), M.deckY - 0.15, dZ1 - 0.25, 0.1, 0.1, P.timber, FW);
      });
      F.box(0, M.deckY - 0.18, dCz, M.deckW, 0.18, M.deckD, 0, shade(P.timber, 0.12), FW);
      /* deck rail (leaving wide landing gap for front ladder) */
      F.box(-M.deckW * 0.26, M.deckY + 0.78, dZ1 - 0.08, M.deckW * 0.44, 0.08, 0.08, 0, P.timber, FW);
      [-M.deckW / 2 + 0.1, -0.25].forEach(function (rx) { F.box(rx, M.deckY, dZ1 - 0.08, 0.08, 0.82, 0.08, 0, P.timber, FW); });
      /* quay ladder grounded cleanly at y=0, leaning flush onto front deck rim + iron clamping straps */
      const ladX = Math.min(M.deckW / 2 - 0.55, Math.max(0.72, M.W * 0.18));
      K.ladder(ladX, dZ1 + 0.02, 0, M.deckY, false, [0, 0.28]);
      [-0.24, 0.24].forEach(function (dx) {
        F.box(ladX + dx, M.deckY - 0.14, dZ1 - 0.01, 0.09, 0.10, 0.16, 0, IRON, FT);
      });
      K.yardDress(M.deckW / 2 - 0.18, dZ1 + 0.14, 0);

      /* reed/plank cabin */
      const B = { x: 0, z: 0, w: M.W, d: M.D };
      F.box(0, M.deckY, 0, M.W, M.H, M.D, 0, P.wall, P.wallFam);
      [[-1, -1], [1, -1], [-1, 1], [1, 1]].forEach(function (c) {
        F.box(c[0] * (M.W / 2 - 0.08), M.deckY, c[1] * (M.D / 2 - 0.08), 0.22, M.H, 0.22, 0, P.timber, FW);
      });
      K.door(B, 0, -0.85, M.deckY, 1.05, 2.1, { ground: M.deckY, crest: true, main: true, hood: hood });
      K.win(B, 0, 1.35, M.deckY + 0.95, 0.85, 1.05, w0);
      K.win(B, 1, -1.1, M.deckY + 0.95, 0.8, 1.0, ws);
      K.win(B, 1, 1.2, M.deckY + 0.95, 0.8, 1.0, ws);
      K.win(B, 2, 0, M.deckY + 0.95, 0.85, 1.0, ws);
      K.win(B, 3, 0, M.deckY + 0.95, 0.85, 1.0, ws);
      K.crate(-M.W / 2 + 0.55, M.D / 2 + 0.72, M.deckY, 0.75);
      K.jar(-M.W / 2 + 1.25, M.D / 2 + 0.72, M.deckY, 0.75);

      /* overhanging hip roof + smoke pipe */
      const rW = M.W + M.roofOver * 2, rD = M.D + M.roofOver * 2;
      F.box(0, M.deckY + M.H, 0, rW, 0.14, rD, 0, P.timber, FW);
      roofPrim(F, 0, M.deckY + M.H + 0.14, 0, rW, M.roofH, rD, P.roof, P.roofFam);
      F.cyl(-M.W * 0.25, M.deckY + M.H + M.roofH * 0.65, -M.D * 0.2, 0.12, 0.85, 0, IRON, FT);
      return;
    }

    if (M.kind === 'mudbrick_lean_to') {
      const B = { x: 0, z: 0, w: M.W, d: M.D };
      F.box(0, 0, 0, M.W + 0.4, M.plinth, M.D + 0.4, 0, P.base, FB);
      F.box(0, M.plinth, 0, M.W, M.H - M.plinth, M.D, 0, P.wall, FM);
      /* battered corner buttresses */
      [[-1, -1], [1, -1], [-1, 1], [1, 1]].forEach(function (c) {
        F.frustum(c[0] * (M.W / 2 - 0.15), 0, c[1] * (M.D / 2 - 0.15), 0.36, 0.22, M.H, 0, shade(P.wall, -0.08), FM, 4);
      });
      /* vigas beam ends */
      for (let i = -2; i <= 2; i++) {
        K.fb(B, 0, i * (M.W * 0.18), M.H - 0.36, 0.16, 0.16, 0.42, 0.16, P.timber, FW);
        K.fb(B, 1, i * (M.W * 0.18), M.H - 0.36, 0.16, 0.16, 0.42, 0.16, P.timber, FW);
      }
      /* side mudbrick lean-to */
      const lx = -sgn * (M.W / 2 + M.leanW / 2 - 0.05), LB = { x: lx, z: -0.2, w: M.leanW, d: M.leanD };
      F.box(lx, 0, -0.2, M.leanW + 0.2, 0.25, M.leanD + 0.2, 0, P.base, FB);
      F.box(lx, 0.25, -0.2, M.leanW, M.leanH - 0.25, M.leanD, 0, shade(P.wall, -0.05), FM);
      F.box(lx, M.leanH, -0.2, M.leanW + 0.24, 0.14, M.leanD + 0.24, 0, P.timber, FW);
      K.door(LB, 0, 0, 0.25, 0.88, 1.82, { ground: 0 });
      K.win(LB, sgn > 0 ? 3 : 2, 0, 0.95, 0.62, 0.72, ws);

      K.door(B, 0, -0.95, M.plinth, 1.12, 2.15, { ground: 0, crest: true, main: true, hood: hood });
      K.win(B, 0, 1.45, M.plinth + 0.95, 0.85, 1.05, w0);
      K.win(B, 1, -1.2, M.plinth + 1.0, 0.78, 0.95, ws);
      K.win(B, 1, 1.2, M.plinth + 1.0, 0.78, 0.95, ws);
      K.win(B, sgn > 0 ? 2 : 3, 1.1, M.plinth + 1.0, 0.78, 0.95, ws);

      /* parapet + walkRec ladder + inhabited roof terrace */
      const ladZ = -M.D * 0.22;
      K.parapet(B, M.H, M.parapetH, 0.26, [{ s: sgn > 0 ? 2 : 3, u: ladZ, len: 0.95 }]);
      K.ladder(sgn * (M.W / 2 + 0.34), ladZ, 0, M.H, true);
      K.roofLife(B, M.H, M.loft, sgn);
      K.yardDress(1.55, M.D / 2 + 0.52, 0);
      return;
    }

    if (M.kind === 'tenement_stack') {
      const B0 = { x: 0, z: 0, w: M.W, d: M.D };
      F.box(0, 0, 0, M.W + 0.36, M.plinth, M.D + 0.36, 0, P.base, FB);
      let y = M.plinth;
      for (let s = 0; s < M.storeys; s++) {
        const ins = s === M.storeys - 1 ? M.stepIn * 2 : 0;
        const sw = M.W - ins, sd = M.D - ins;
        const BS = { x: 0, z: 0, w: sw, d: sd };
        F.box(0, y, 0, sw, M.fh, sd, 0, s % 2 ? shade(P.wall, 0.03) : P.wall, P.wallFam);
        F.box(0, y + M.fh - 0.14, 0, sw + 0.2, 0.16, sd + 0.2, 0, P.trim, FS);
        if (s === 0) {
          K.door(BS, 0, -1.05, M.plinth, 1.15, 2.25, { ground: 0, crest: true, main: true, hood: hood });
          K.win(BS, 0, 1.35, y + 0.95, 0.85, 1.15, w0);
        } else {
          K.win(BS, 0, -1.15, y + 0.85, 0.82, 1.15, w1);
          K.win(BS, 0, 1.15, y + 0.85, 0.82, 1.15, w1);
        }
        K.win(BS, 1, -1.1, y + 0.9, 0.78, 1.05, ws);
        K.win(BS, 1, 1.1, y + 0.9, 0.78, 1.05, ws);
        K.win(BS, sgn > 0 ? 3 : 2, -1.4, y + 0.9, 0.76, 1.05, ws);
        K.win(BS, sgn > 0 ? 3 : 2, 1.4, y + 0.9, 0.76, 1.05, ws);
        y += M.fh;
      }
      /* laundry line across upper front */
      const fz = (M.D - M.stepIn * 2) / 2;
      [-1.8, 1.8].forEach(function (lx) { F.rod(lx, M.H - 1.1, fz, lx, M.H - 1.1, fz + 0.65, 0.035, IRON, FT); });
      F.rod(-1.8, M.H - 1.1, fz + 0.65, 1.8, M.H - 1.1, fz + 0.65, 0.02, P.timber, FW);
      [-1.0, 0, 1.0].forEach(function (lx, i) {
        F.box(lx, M.H - 1.75, fz + 0.65, 0.62, 0.62, 0.03, 0, i % 2 ? P.cloth : P.banner, FC);
      });

      /* external masonry walkRec stair up flank */
      const topW = M.W - M.stepIn * 2, topD = M.D - M.stepIn * 2;
      const BT = { x: 0, z: 0, w: topW, d: topD };
      const sx = sgn * (M.W / 2 + M.stairW / 2 + 0.04);
      K.stair(sx, M.D / 2 - 0.2, sx, -topD / 2 + 0.55, 0, M.H, M.stairW);
      if (M.stepIn > 0.05) {
        F.box(sgn * (topW / 2 + (M.W / 2 + M.stairW - topW / 2) / 2), M.H - 0.22, -topD / 2 + 0.55,
          M.W / 2 + M.stairW - topW / 2 + 0.08, 0.22, 1.1, 0, P.trim, FS);
      }
      K.parapet(BT, M.H, M.parapetH, 0.25, [{ s: sgn > 0 ? 2 : 3, u: -topD / 2 + 0.6, len: 1.15 }]);
      K.roofLife(BT, M.H, M.loft, sgn);
      K.yardDress(1.45, M.D / 2 + 0.52, 0);
      return;
    }

    if (M.kind === 'hlaalu_stepped_block') {
      const B = { x: 0, z: 0, w: M.W, d: M.D };
      F.box(0, 0, 0, M.W + 0.44, M.plinth, M.D + 0.44, 0, P.base, FB);
      F.box(0, M.plinth, 0, M.W, M.H - M.plinth, M.D, 0, P.wall, FS);
      for (let s = 1; s < M.storeys; s++) {
        F.box(0, M.plinth + s * M.fh - 0.1, 0, M.W + 0.22, 0.18, M.D + 0.22, 0, P.trim, FS);
      }
      F.box(0, M.H - 0.22, 0, M.W + 0.34, 0.24, M.D + 0.34, 0, P.trim, FS);

      /* asymmetric stepped side volume */
      const sx2 = -sgn * (M.W / 2 + M.secW / 2 - 0.05), sz2 = 0.2;
      const BS = { x: sx2, z: sz2, w: M.secW, d: M.secD };
      F.box(sx2, 0, sz2, M.secW + 0.32, M.plinth, M.secD + 0.32, 0, P.base, FB);
      F.box(sx2, M.plinth, sz2, M.secW, M.secH - M.plinth, M.secD, 0, shade(P.wall, -0.04), FS);
      F.box(sx2, M.secH - 0.18, sz2, M.secW + 0.26, 0.2, M.secD + 0.26, 0, P.trim, FS);
      K.parapet(BS, M.secH, 0.65, 0.24, []);
      K.jar(sx2 - sgn * 0.6, sz2 + 0.8, M.secH, 0.85);
      K.crate(sx2 + sgn * 0.5, sz2 - 0.8, M.secH, 0.8);
      K.win(BS, 0, 0, M.plinth + 1.0, 0.85, 1.2, w0);
      K.win(BS, 1, 0, M.plinth + 1.0, 0.82, 1.15, ws);
      K.win(BS, sgn > 0 ? 3 : 2, 0, M.plinth + 1.0, 0.82, 1.15, ws);

      /* main front: portal + ground windows + cantilevered timber balcony (cleanly offset from ground hood) */
      K.door(B, 0, -1.75, M.plinth, 1.28, 2.35, { ground: 0, crest: true, main: true, hood: hood });
      K.win(B, 0, 1.85, M.plinth + 0.95, 0.95, 1.3, w0);
      const by = M.plinth + M.fh;
      F.box(1.35, by - 0.16, M.D / 2 + M.balProj / 2, 2.8, 0.16, M.balProj, 0, P.timber, FW);
      [0.1, 2.6].forEach(function (bx) {
        F.beam(bx, by - 0.95, M.D / 2 + 0.06, bx, by - 0.16, M.D / 2 + M.balProj - 0.12, 0.16, 0.16, P.timber, FW);
      });
      F.box(1.35, by + 0.82, M.D / 2 + M.balProj - 0.06, 2.8, 0.1, 0.1, 0, P.timber, FW);
      [0.0, 0.9, 1.8, 2.7].forEach(function (bx) {
        F.box(bx, by, M.D / 2 + M.balProj - 0.06, 0.09, 0.82, 0.09, 0, P.timber, FW);
      });
      K.door(B, 0, 1.35, by, 1.02, 2.1, { ground: by });
      K.win(B, 0, -1.85, by + 0.85, 0.92, 1.25, w1);
      if (M.storeys > 2) {
        [-1.85, 1.85].forEach(function (ux) { K.win(B, 0, ux, by + M.fh + 0.85, 0.88, 1.18, w1); });
      }
      /* back & side windows */
      for (let s = 0; s < M.storeys; s++) {
        const wy = M.plinth + s * M.fh + 0.9;
        [-1.8, 1.8].forEach(function (ux) { K.win(B, 1, ux, wy, 0.88, 1.18, ws); });
      }

      /* flank walkRec stair & lived-in roof */
      const stX = sgn * (M.W / 2 + M.stairW / 2 + 0.05);
      K.stair(stX, M.D / 2 - 0.2, stX, -M.D / 2 + 0.65, 0, M.H, M.stairW);
      K.parapet(B, M.H, M.parapetH, 0.28, [{ s: sgn > 0 ? 2 : 3, u: -M.D / 2 + 0.68, len: 1.2 }]);
      K.roofLife(B, M.H, M.loft, sgn);
      K.yardDress(2.45, M.D / 2 + 0.48, 0);
      return;
    }

    if (M.kind === 'velothi_tower_house') {
      const tf = function (y) { return M.r0 - (M.r0 - M.r1) * (y / M.TH); };
      const TB = function (y) { const r = tf(y); return { x: 0, z: 0, w: r * 2, d: r * 2 }; };
      F.frustum(0, 0, 0, M.r0 + 0.28, M.r0 + 0.18, M.plinth, 0, P.base, FB, 4);
      F.frustum(0, M.plinth, 0, M.r0, M.r1, M.TH - M.plinth, 0, P.wall, FS, 4);
      F.frustum(0, M.TH * 0.55, 0, tf(M.TH * 0.55) + 0.12, tf(M.TH * 0.55) + 0.1, 0.18, 0, P.trim, FS, 4);
      F.frustum(0, M.TH, 0, M.r1 + 0.22, M.r1 + 0.22, 0.35, 0, P.trim, FS, 4);

      const yTop = M.TH + 0.35, TT = { x: 0, z: 0, w: M.r1 * 2 + 0.4, d: M.r1 * 2 + 0.4 };
      K.parapet(TT, yTop, 0.58, 0.24, []);
      [[-1, -1], [1, -1], [-1, 1], [1, 1]].forEach(function (c) {
        K.pylon(c[0] * (M.r1 - 0.05), c[1] * (M.r1 - 0.05), yTop, 0.42, M.pylonH, M.capH);
      });
      F.cyl(0, yTop, 0, M.domeR * 1.02, M.drumH, 0, shade(P.wall, 0.04), FS);
      for (let i = 0; i < 8; i++) {
        const a = i / 8 * TAU;
        F.box(Math.sin(a) * M.domeR, yTop + 0.2, Math.cos(a) * M.domeR, 0.3, 0.46, 0.1, a, GLOW, 'glow');
      }
      K.ribbedDome(0, 0, yTop + M.drumH, M.domeR, M.domeH, 8, M.finH);

      /* tower portal & slit windows */
      K.door(TB(1.4), 0, -0.55, M.plinth, 1.22, 2.38, { ground: 0, crest: true, main: true, hood: hood });
      [0, 1, 2, 3].forEach(function (s) {
        if (s !== (sgn > 0 ? 2 : 3)) K.win(TB(4.6), s, 0, 4.1, 0.55, 1.55, 'velothi_pointed_slit');
        K.win(TB(7.6), s, 0, 7.1, 0.52, 1.5, 'velothi_pointed_slit');
      });

      /* battered side wing with inhabited terrace & inset stone stair */
      const wx = sgn * (M.r0 + M.wingW / 2 - 0.35), wz = 0.2;
      const WB = { x: wx, z: wz, w: M.wingW, d: M.wingD };
      F.box(wx, 0, wz, M.wingW + 0.28, 0.38, M.wingD + 0.28, 0, P.base, FB);
      F.frustum(wx, 0.38, wz, M.wingW / 2, M.wingW / 2 - 0.2, M.wingH - 0.38, 0, shade(P.wall, 0.02), FS, 4);
      const WT = { x: wx, z: wz, w: M.wingW - 0.3, d: M.wingD - 0.3 };
      K.parapet(WT, M.wingH, 0.65, 0.24, [{ s: sgn > 0 ? 2 : 3, u: -M.wingD / 2 + 0.65, len: 1.1 }]);
      K.canopy(wx, wz + 0.2, M.wingH, Math.min(2.8, M.wingW - 0.8), Math.min(2.8, M.wingD - 1.1), 2.15);
      K.cistern(wx - sgn * 0.9, wz - M.wingD / 2 + 0.75, M.wingH, 0.36, 0.78);
      K.jar(wx + sgn * 0.9, wz + M.wingD / 2 - 0.75, M.wingH, 0.8);
      K.door(TB(M.wingH + 1.0), sgn > 0 ? 2 : 3, 0.2, M.wingH, 0.95, 2.05, { ground: M.wingH });
      K.win(WB, 0, 0, 1.35, 0.6, 1.35, 'velothi_pointed_slit', { off: -0.08 });
      const stX = wx + sgn * (M.wingW / 2 + M.stairW / 2 + 0.04);
      K.stair(stX, wz + M.wingD / 2 - 0.1, stX, wz - M.wingD / 2 + 0.55, 0, M.wingH, M.stairW);
      K.yardDress(-sgn * (M.r0 - 0.35), M.r0 + 0.52, 0);
      return;
    }

    if (M.kind === 'canal_bridge_house') {
      const B = { x: 0, z: 0, w: M.W, d: M.D };
      const pierW = (M.W - M.archW) / 2;
      /* dark basalt canal piers + arched boat bay */
      [-1, 1].forEach(function (k) {
        F.box(k * (M.archW / 2 + pierW / 2), 0, 0, pierW, M.quayH, M.D, 0, P.base, FB);
      });
      F.box(0, 0, 0, M.archW, 0.14, M.D, 0, WATER, 'glass');
      F.box(0, M.quayH - 0.42, 0, M.archW + 0.4, 0.42, M.D + 0.16, 0, P.trim, FS);
      /* stepped arch voussoirs seated firmly into pier & lintel (zero floating slab) + moored skiff */
      [-1, 1].forEach(function (kz) {
        [-1, 1].forEach(function (kx) {
          F.box(kx * (M.archW / 2 - 0.20), M.quayH - 0.78, kz * (M.D / 2 - 0.20), 0.48, 0.40, 0.42, 0, P.trim, FS);
        });
      });
      F.box(0, 0.14, 0.4, 1.15, 0.42, 3.4, 0, shade(P.timber, 0.1), FW);
      F.box(0, 0.14, 2.25, 0.75, 0.44, 0.75, Math.PI / 4, shade(P.timber, 0.1), FW);

      /* waterside quay landing & steps centered squarely on solid left basalt pier (never overhanging canal arch) */
      const qx = -(M.archW / 2 + pierW / 2);
      const qLandW = Math.min(1.9, pierW - 0.12);
      F.box(qx, 0, M.D / 2 + 0.42, qLandW, M.quayH, 0.84, 0, P.base, FB);
      K.stair(qx - qLandW * 0.5 - 0.65, M.D / 2 + 0.95, qx - 0.15, M.D / 2 + 0.95, 0, M.quayH, 1.0);
      K.yardDress(M.W * 0.34, M.D / 2 + 0.85, 0);

      /* upper Hlaalu living storey(s) */
      F.box(0, M.quayH, 0, M.W + 0.24, 0.22, M.D + 0.24, 0, P.trim, FS);
      F.box(0, M.quayH + 0.22, 0, M.W, M.H - M.quayH - 0.22, M.D, 0, P.wall, FS);
      F.box(0, M.H - 0.2, 0, M.W + 0.32, 0.22, M.D + 0.32, 0, P.trim, FS);
      K.door(B, 0, qx, M.quayH + 0.22, 1.18, 2.25, { ground: M.quayH, crest: true, main: true, hood: hood });
      /* canal-view timber balcony anchored strictly over the solid right basalt pier (both brackets seated in masonry) */
      const balW = Math.min(2.5, Math.max(1.6, pierW - 0.12));
      const balX = M.archW / 2 + pierW / 2;
      F.box(balX, M.quayH + 0.08, M.D / 2 + M.balProj / 2, balW, 0.16, M.balProj, 0, P.timber, FW);
      [-1, 1].forEach(function (bk) {
        const bx = balX + bk * (balW / 2 - 0.14);
        F.beam(bx, M.quayH - 0.65, M.D / 2 + 0.02, bx, M.quayH + 0.08, M.D / 2 + M.balProj - 0.1, 0.14, 0.14, P.timber, FW);
      });
      F.box(balX, M.quayH + 0.95, M.D / 2 + M.balProj - 0.06, balW, 0.09, 0.09, 0, P.timber, FW);
      [-0.46, -0.15, 0.15, 0.46].forEach(function (bf) { F.box(balX + bf * balW, M.quayH + 0.24, M.D / 2 + M.balProj - 0.06, 0.08, 0.72, 0.08, 0, P.timber, FW); });
      K.win(B, 0, balX, M.quayH + 0.95, 1.0, 1.3, w0);
      if (M.storeys > 2) {
        [-1.8, 1.8].forEach(function (ux) { K.win(B, 0, ux, M.quayH + M.fh + 0.95, 0.9, 1.2, w1); });
      }
      [-1.8, 1.8].forEach(function (ux) { K.win(B, 1, ux, M.quayH + 1.0, 0.9, 1.2, ws); });
      K.win(B, sgn > 0 ? 3 : 2, 0, M.quayH + 1.0, 0.9, 1.2, ws);

      /* exterior flank stair to inhabited roof terrace */
      const stX = sgn * (M.W / 2 + M.stairW / 2 + 0.04);
      K.stair(stX, M.D / 2 - 0.25, stX, -M.D / 2 + 0.65, 0, M.H, M.stairW);
      K.parapet(B, M.H, M.parapetH, 0.26, [{ s: sgn > 0 ? 2 : 3, u: -M.D / 2 + 0.68, len: 1.15 }]);
      K.roofLife(B, M.H, M.loft, sgn);
      return;
    }

    if (M.kind === 'canton_courtyard') {
      const mZ = -M.D / 2 + M.mainD / 2;
      const BM = { x: 0, z: mZ, w: M.W, d: M.mainD };
      F.box(0, 0, mZ, M.W + 0.38, M.plinth, M.mainD + 0.38, 0, P.base, FB);
      F.box(0, M.plinth, mZ, M.W, M.H - M.plinth, M.mainD, 0, P.wall, FS);
      F.box(0, M.plinth + M.fh - 0.1, mZ, M.W + 0.2, 0.18, M.mainD + 0.2, 0, P.trim, FS);
      F.box(0, M.H - 0.2, mZ, M.W + 0.3, 0.22, M.mainD + 0.3, 0, P.trim, FS);
      K.door(BM, 0, 0, M.plinth, 1.28, 2.35, { ground: 0, main: true, hood: hood });
      [-2.4, 2.4].forEach(function (ux) {
        K.win(BM, 0, ux, M.plinth + 0.95, 0.9, 1.25, w0);
        K.win(BM, 0, ux, M.plinth + M.fh + 0.85, 0.88, 1.18, w1);
        K.win(BM, 1, ux, M.plinth + 0.95, 0.85, 1.2, ws);
        K.win(BM, 1, ux, M.plinth + M.fh + 0.85, 0.85, 1.15, ws);
      });
      K.win(BM, 0, 0, M.plinth + M.fh + 0.85, 0.92, 1.2, w1);

      /* L or U side wings */
      const wingSides = M.uShape ? [-1, 1] : [-sgn];
      const wZ = mZ + M.mainD / 2 + M.yardD / 2;
      wingSides.forEach(function (si) {
        const wx = si * (M.W / 2 - M.wingW / 2);
        const BW = { x: wx, z: wZ, w: M.wingW, d: M.yardD };
        F.box(wx, 0, wZ, M.wingW + 0.24, M.plinth, M.yardD + 0.24, 0, P.base, FB);
        F.box(wx, M.plinth, wZ, M.wingW, M.wingH - M.plinth, M.yardD, 0, shade(P.wall, -0.03), FS);
        K.parapet(BW, M.wingH, 0.55, 0.22, []);
        K.door(BW, si < 0 ? 2 : 3, 0, M.plinth, 0.95, 2.05, { ground: 0 });
        K.win(BW, si < 0 ? 3 : 2, 0, M.plinth + 0.95, 0.82, 1.1, ws);
      });
      if (!M.uShape) {
        /* enclose open flank with ashlar courtyard wall */
        const wx = sgn * (M.W / 2 - 0.22);
        F.box(wx, 0, wZ, 0.44, M.wallH, M.yardD, 0, P.wall, FS);
        F.box(wx, M.wallH, wZ, 0.56, 0.16, M.yardD + 0.1, 0, P.trim, FS);
      }

      /* gated front ashlar wall with diamond gate crest */
      const gZ = M.D / 2 - 0.22, gateW = 2.0;
      const segW = (M.W - gateW) / 2;
      [-1, 1].forEach(function (k) {
        F.box(k * (gateW / 2 + segW / 2), 0, gZ, segW, M.wallH, 0.44, 0, P.wall, FS);
        F.box(k * (gateW / 2 + segW / 2), M.wallH, gZ, segW + 0.08, 0.16, 0.58, 0, P.trim, FS);
        F.box(k * (gateW / 2 + 0.26), 0, gZ, 0.56, M.wallH + 0.75, 0.64, 0, P.trim, FS);
      });
      F.box(0, M.wallH + 0.35, gZ, gateW + 1.1, 0.42, 0.68, 0, P.trim, FS);
      F.box(0, 0, gZ, gateW - 0.1, M.wallH + 0.28, 0.14, 0, shade(P.timber, -0.05), FW);
      K.crest({ x: 0, z: gZ, w: gateW, d: 0.68 }, 0, 0, M.wallH + 0.92, 0.04);

      /* yard shrine + courtyard stair to lived-in main roof */
      const shX = sgn * (M.W * 0.22), shZ = mZ + M.mainD / 2 + M.yardD * 0.52;
      K.yardDress(shX, shZ, 0);
      const stX = sgn * (M.W * 0.26);
      K.stair(stX, mZ + M.mainD / 2 + 2.85, stX, mZ + M.mainD / 2 + 0.05, 0, M.H, M.stairW);
      K.parapet(BM, M.H, M.parapetH, 0.26, [{ s: 0, u: stX, len: 1.2 }]);
      K.roofLife(BM, M.H, M.loft, -sgn);
      return;
    }

    if (M.kind === 'mournhold_domed_manor') {
      const B = { x: 0, z: 0, w: M.W, d: M.D };
      F.box(0, 0, 0, M.W + 0.6, M.plinth, M.D + 0.6, 0, P.base, FB);
      F.box(0, M.plinth, 0, M.W, M.H - M.plinth, M.D, 0, P.wall, FS);
      /* porphyry & jade mosaic frieze bands */
      F.box(0, M.plinth + 2.45, 0, M.W + 0.18, 0.32, M.D + 0.18, 0, P.porph || P.trim, FS);
      if (P.jade) F.box(0, M.H - 0.72, 0, M.W + 0.16, 0.22, M.D + 0.16, 0, P.jade, FS);
      F.box(0, M.H - 0.26, 0, M.W + 0.42, 0.28, M.D + 0.42, 0, P.trim, FS);

      /* curving/chamfered corner piers + parapet walk */
      [[-1, -1], [1, -1], [-1, 1], [1, 1]].forEach(function (c) {
        F.cyl(c[0] * (M.W / 2 - 0.15), M.plinth, c[1] * (M.D / 2 - 0.15), 0.58, M.H - M.plinth + M.parapetH, 0, P.marble, FS);
        F.dome(c[0] * (M.W / 2 - 0.15), M.H + M.parapetH, c[1] * (M.D / 2 - 0.15), 0.6, 0.52, 0, P.roof, P.roofFam);
      });
      K.parapet(B, M.H, M.parapetH, 0.32, [{ s: sgn > 0 ? 2 : 3, u: -M.D / 2 + 0.85, len: 1.35 }]);
      const stX = sgn * (M.W / 2 + M.stairW / 2 + 0.06);
      K.stair(stX, M.D / 2 - 0.4, stX, -M.D / 2 + 0.85, 0, M.H, M.stairW);

      /* stepped upper podium + windowed drum + quilted/ribbed gold-or-copper dome */
      const BP = { x: 0, z: 0, w: M.podW, d: M.podD };
      F.box(0, M.H, 0, M.podW, M.podH, M.podD, 0, shade(P.wall, 0.04), FS);
      F.box(0, M.H + M.podH - 0.22, 0, M.podW + 0.32, 0.24, M.podD + 0.32, 0, P.porph || P.trim, FS);
      K.door(BP, 0, 0, M.H, 1.05, 2.05, { ground: M.H });
      [1, 2, 3].forEach(function (s) { K.win(BP, s, 0, M.H + 0.72, 0.75, 1.25, 'mournhold_lancet'); });

      const yDrum = M.H + M.podH;
      F.cyl(0, yDrum, 0, M.drumR, M.drumH, 0, P.marble, FS);
      for (let i = 0; i < 12; i++) {
        const a = i / 12 * TAU;
        F.box(Math.sin(a) * (M.drumR - 0.02), yDrum + 0.32, Math.cos(a) * (M.drumR - 0.02), 0.36, 0.85, 0.12, a, GLOW, 'glow');
      }
      K.ribbedDome(0, 0, yDrum + M.drumH, M.domeR, M.domeH, 12, M.finH);

      /* grand arched portal + lancets all round */
      F.box(0, 0, M.D / 2 + M.stoopProj / 2, 3.6, M.plinth, M.stoopProj, 0, P.base, FB);
      K.door(B, 0, 0, M.plinth, 1.75, 2.95, { ground: M.plinth, crest: true, main: true });
      [-3.4, 3.4].forEach(function (ux) {
        K.win(B, 0, ux, M.plinth + 0.85, 0.95, 1.45, 'mournhold_lancet');
        K.win(B, 0, ux, M.plinth + 3.1, 0.88, 1.3, 'mournhold_lancet');
        K.win(B, 1, ux, M.plinth + 0.85, 0.92, 1.4, 'mournhold_lancet');
        K.win(B, 1, ux, M.plinth + 3.1, 0.88, 1.28, 'mournhold_lancet');
      });
      [-2.2, 2.2].forEach(function (uz) {
        K.win(B, sgn > 0 ? 3 : 2, uz, M.plinth + 0.85, 0.9, 1.4, 'mournhold_lancet');
        K.win(B, sgn > 0 ? 3 : 2, uz, M.plinth + 3.1, 0.86, 1.25, 'mournhold_lancet');
      });
      [-1.5, 1.5].forEach(function (bx) {
        F.box(bx, M.plinth + 1.15, M.D / 2 + 0.16, 0.65, 2.1, 0.05, 0, P.porph || P.banner, FC);
      });
      K.yardDress(2.4, M.D / 2 + 0.88, 0);
      K.yardDress(-2.4, M.D / 2 + 0.88, 0);
      return;
    }

    if (M.kind === 'hlaalu_pagoda_tower') {
      const t0 = M.tiers[0], t1 = M.tiers[1], t2 = M.tiers[2];
      F.box(0, 0, 0, t0.w + 0.6, M.plinth, t0.d + 0.6, 0, P.base, FB);
      let y = M.plinth;
      M.tiers.forEach(function (t, idx) {
        const BT = { x: 0, z: 0, w: t.w, d: t.d };
        F.box(0, y, 0, t.w, t.h, t.d, 0, idx % 2 ? shade(P.wall, 0.04) : P.wall, FS);
        if (P.porph && idx === 0) F.box(0, y + t.h - 0.52, 0, t.w + 0.16, 0.24, t.d + 0.16, 0, P.porph, FS);
        /* timber eave brackets */
        for (let s = 0; s < 4; s++) {
          const L = s < 2 ? t.w : t.d, nb = Math.max(2, Math.round(L / 2.6));
          for (let bi = 0; bi < nb; bi++) {
            const uu = -L / 2 + L * (bi + 0.5) / nb;
            const a = K.at(BT, s, uu, 0.04), b = K.at(BT, s, uu, t.over * 0.72);
            F.beam(a[0], y + t.h - 0.62, a[1], b[0], y + t.h - 0.04, b[1], 0.14, 0.14, P.timber, FW);
          }
        }
        /* flared green-copper hip roof skirt / crown */
        const copCol = pickIdx(COPPER, H.seed, 'pg' + idx);
        F.box(0, y + t.h - 0.14, 0, t.eaveW, 0.16, t.eaveD, 0, shade(copCol, -0.25), FV);
        if (idx < 2) {
          roofPrim(F, 0, y + t.h, 0, t.eaveW, t.roofH, t.eaveD, copCol, FV);
        } else {
          /* double-flared top crown with equal horizontal inset so crown eaves sit flush on skirt slopes */
          const skF = 0.34, skH = t.roofH * 0.42, ins = Math.min(t.eaveW, t.eaveD) * skF / 2;
          roofPrim(F, 0, y + t.h, 0, t.eaveW, skH, t.eaveD, copCol, FV);
          const yCr = y + t.h + skH * skF - 0.04, hCr = t.roofH - (skH * skF - 0.04);
          const crW = t.eaveW - 2 * ins, crD = t.eaveD - 2 * ins;
          roofPrim(F, 0, yCr, 0, crW, hCr, crD, shade(copCol, 0.06), FV);
          const ridgeTop = yCr + hCr;
          const amalaka = H.grafts && H.grafts['G.parapet_accent'] === 'chichani:amalaka_sun_finial';
          [-1, 1].forEach(function (k) {
            const rx = k * Math.max(0, (crW - crD) * 0.46);
            if (amalaka) {
              F.ell(rx, ridgeTop + 0.06, 0, 0.3, 0.12, 0.3, 0, P.marble, FS);
              F.rod(rx, ridgeTop + 0.16, 0, rx, ridgeTop + 0.88, 0, 0.035, BRONZE, FZ);
              [-0.13, 0.13].forEach(function (dx) { F.rod(rx + dx, ridgeTop + 0.56, 0, rx + dx, ridgeTop + 0.82, 0, 0.022, BRONZE, FZ); });
              F.rod(rx - 0.15, ridgeTop + 0.56, 0, rx + 0.15, ridgeTop + 0.56, 0, 0.022, BRONZE, FZ);
            } else {
              F.cyl(rx, ridgeTop - 0.18, 0, 0.12, 0.72, 0, GOLD, FG);
              F.ball(rx, ridgeTop + 0.62, 0, 0.18, GOLD, FG);
            }
          });
        }
        /* windows per tier */
        if (idx === 0) {
          F.box(0, 0, t.d / 2 + M.stoopProj / 2, 3.4, M.plinth, M.stoopProj, 0, P.base, FB);
          K.door(BT, 0, 0, y, 1.65, 2.75, { ground: M.plinth, crest: true, main: true });
          [-3.1, 3.1].forEach(function (ux) { K.win(BT, 0, ux, y + 0.95, 0.9, 1.45, 'mournhold_lancet'); K.win(BT, 1, ux, y + 0.95, 0.9, 1.45, 'mournhold_lancet'); });
          [-2.2, 2.2].forEach(function (uz) { K.win(BT, 2, uz, y + 0.95, 0.88, 1.4, 'mournhold_lancet'); K.win(BT, 3, uz, y + 0.95, 0.88, 1.4, 'mournhold_lancet'); });
        } else {
          [0, 1, 2, 3].forEach(function (s) {
            [-1.35, 1.35].forEach(function (uu) {
              if (Math.abs(uu) < (s < 2 ? t.w : t.d) * 0.36) K.win(BT, s, uu, y + 0.85, 0.78, 1.25, 'mournhold_lancet');
            });
          });
        }
        y += t.h;
      });
      /* flying stone buttresses between lower & middle tiers */
      const yB1 = M.plinth + t0.h;
      [-1, 1].forEach(function (kx) {
        [-1.9, 1.9].forEach(function (bz) {
          const px = kx * (t0.w / 2 - 0.28);
          F.frustum(px, yB1, bz, 0.36, 0.26, 2.05, 0, P.trim, FS, 4);
          F.cone(px, yB1 + 2.05, bz, 0.32, 0.48, Math.PI / 4, GOLD, FG);
          F.beam(px, yB1 + 1.75, bz, kx * (t1.w / 2 + 0.02), yB1 + 2.85, bz, 0.24, 0.24, P.marble, FS);
        });
      });
      /* navigable exterior flank stair up to middle tier terrace + access ladder to top tier */
      const pgStX = sgn * (t0.w / 2 + (M.stairW || 1.15) / 2 + 0.08);
      K.stair(pgStX, t0.d / 2 - 0.5, pgStX, -t0.d / 2 + 0.8, 0, yB1, M.stairW || 1.15);
      K.ladder(sgn * (t1.w / 2 + 0.12), 0, yB1, yB1 + t1.h, true);
      K.yardDress(2.25, t0.d / 2 + 0.78, 0);
      K.yardDress(-2.25, t0.d / 2 + 0.78, 0);
      return;
    }

    /* velothi_palazzo: twin capped pylons, pointed-arch loggia, rooftop pavilion, ash-white diamond gate crest */
    const B = { x: 0, z: 0, w: M.W, d: M.D };
    F.box(0, 0, 0, M.W + 0.6, M.plinth, M.D + 0.6, 0, P.base, FB);
    F.box(0, M.plinth, 0, M.W, M.H - M.plinth, M.D, 0, P.wall, FS);
    F.box(0, M.plinth + M.fh - 0.12, 0, M.W + 0.26, 0.24, M.D + 0.26, 0, P.porph || P.trim, FS);
    F.box(0, M.H - 0.26, 0, M.W + 0.42, 0.28, M.D + 0.42, 0, P.trim, FS);

    /* twin battered front pylons with copper/gilt caps */
    [-1, 1].forEach(function (kx) {
      const px = kx * (M.W / 2 - M.pylonR * 0.78), pz = M.D / 2 - M.pylonR * 0.35;
      F.frustum(px, 0, pz, M.pylonR, M.pylonR * 0.74, M.pylonH, 0, shade(P.wall, -0.06), FS, 4);
      F.box(px, M.pylonH, pz, M.pylonR * 1.62, 0.18, M.pylonR * 1.62, 0, P.trim, FS);
      F.cone(px, M.pylonH + 0.18, pz, M.pylonR * 0.96, M.capH, Math.PI / 4, P.roof, P.roofFam);
      F.ball(px, M.pylonH + 0.18 + M.capH + 0.12, pz, 0.16, GOLD, FG);
    });

    /* 3-bay pointed-arch loggia between the twin pylons */
    const logW = M.W - M.pylonR * 3.4;
    F.box(0, 0, M.D / 2 + M.stoopProj / 2, logW + 0.8, M.plinth, M.stoopProj, 0, P.base, FB);
    [-1, 0, 1].forEach(function (bi) {
      const ux = bi * (logW * 0.33);
      /* ground & upper pointed loggia arches */
      [M.plinth, M.plinth + M.fh].forEach(function (ly, si) {
        const aw = logW * 0.24, ah = M.fh - 0.85;
        if (si === 0 && bi === 0) {
          K.door(B, 0, 0, ly, 1.72, 2.85, { ground: M.plinth, main: true });
        } else {
          K.win(B, 0, ux, ly + 0.55, aw * 0.78, ah * 0.72, 'mournhold_lancet');
        }
      });
    });
    for (let ci = -1; ci <= 1; ci += 2) {
      F.cyl(ci * (logW * 0.17), M.plinth, M.D / 2 + 0.22, 0.2, M.fh - 0.12, 0, P.marble, FS);
      F.cyl(ci * (logW * 0.17), M.plinth + M.fh + 0.12, M.D / 2 + 0.22, 0.18, M.fh - 0.38, 0, P.marble, FS);
    }
    /* prominent ash-white marble & gold diamond crest centered on upper frieze */
    K.dia(B, 0, 0, M.H - 0.55, 0.62, 0.24, P.marble, FS, 0.09);
    K.dia(B, 0, 0, M.H - 0.55, 0.36, 0.28, P.porph || P.trim, FS, 0.08);
    K.dia(B, 0, 0, M.H - 0.55, 0.18, 0.31, GOLD, FG, 0.06);

    /* back & side elevations */
    for (let s = 0; s < 2; s++) {
      const wy = M.plinth + s * M.fh + 0.9;
      [-3.4, 0, 3.4].forEach(function (ux) { K.win(B, 1, ux, wy, 0.9, 1.4, 'mournhold_lancet'); });
      [-2.2, 2.2].forEach(function (uz) { K.win(B, sgn > 0 ? 3 : 2, uz, wy, 0.88, 1.38, 'mournhold_lancet'); });
    }

    /* grand exterior walkRec stair + parapet + rooftop pavilion & roof_life */
    const stX = sgn * (M.W / 2 + M.stairW / 2 + 0.06);
    K.stair(stX, M.D / 2 - 0.6, stX, -M.D / 2 + 0.85, 0, M.H, M.stairW);
    K.parapet(B, M.H, M.parapetH, 0.3, [{ s: sgn > 0 ? 2 : 3, u: -M.D / 2 + 0.88, len: 1.35 }]);

    /* open columned rooftop pavilion */
    const px = -sgn * (M.W / 2 - M.pavW / 2 - 0.65), pz = -M.D / 2 + M.pavD / 2 + 0.65;
    F.box(px, M.H, pz, M.pavW + 0.24, 0.2, M.pavD + 0.24, 0, P.marble, FS);
    [[-1, -1], [1, -1], [-1, 1], [1, 1]].forEach(function (c) {
      F.cyl(px + c[0] * (M.pavW / 2 - 0.22), M.H + 0.2, pz + c[1] * (M.pavD / 2 - 0.22), 0.17, M.pavH - 0.2, 0, P.marble, FS);
    });
    const prW = M.pavW + M.pavOver * 2, prD = M.pavD + M.pavOver * 2;
    F.box(px, M.H + M.pavH, pz, prW, 0.16, prD, 0, P.trim, FS);
    roofPrim(F, px, M.H + M.pavH + 0.16, pz, prW, M.pavRoofH, prD, pickIdx(COPPER, H.seed, 'pv'), FV);
    /* roof_life pergola, cistern, jars & lit braziers on front half of roof court */
    K.pergola(sgn * 1.4, M.D * 0.16, M.H, 3.4, 2.5, 2.3);
    K.cistern(sgn * (M.W / 2 - 0.85), M.D / 2 - 0.9, M.H, 0.45, 0.92);
    K.jar(sgn * (M.W / 2 - 0.85), M.D / 2 - 1.9, M.H, 0.9);
    K.crate(-sgn * (M.W / 2 - 0.9), M.D / 2 - 0.95, M.H, 0.88);
    K.yardDress(logW * 0.38, M.D / 2 + 0.88, M.plinth);
    K.yardDress(-logW * 0.38, M.D / 2 + 0.88, M.plinth);
  }

  /* ================================================================ ASSET REGISTRATION */
  function registerEntry(spec) {
    const key = spec.key, base = spec.base, wealths = spec.wealths, dm = spec.detailMix || null;
    function houseAt(v, extraSeed) {
      const seed = KMODHOUSE.seedFor(base, v | 0, extraSeed | 0);
      return VMOD.house({ id: key + '#' + (v | 0), wealth: wealths[v | 0], seed: seed, detailMix: dm });
    }
    const vDims = wealths.map(function (_, v) {
      return {
        get w() { return houseAt(v, 0).need.w; },
        get d() { return houseAt(v, 0).need.d; },
        get h() { return houseAt(v, 0).need.h; }
      };
    });
    function maxDim(axis) {
      let m = 0;
      for (let i = 0; i < vDims.length; i++) if (vDims[i][axis] > m) m = vDims[i][axis];
      return m;
    }
    ASSET({
      key: key,
      name: spec.name,
      culture: 'voth',
      family: 'housing',
      source: 'voth-modular',
      districts: spec.districts,
      wealth: spec.wealthBand,
      blurb: spec.blurb,
      w: maxDim('w'),
      d: maxDim('d'),
      h: maxDim('h'),
      variants: wealths.length,
      variantDims: vDims,
      build: function (F) {
        const v = (F.variant | 0) % wealths.length;
        const defA = 7, defB = 7 + v * 13;
        const extra = (F.seed != null && F.seed !== defA && F.seed !== defB && F.seed !== 1) ? (F.seed | 0) : 0;
        drawHouse(F, houseAt(v, extra));
      }
    });
  }

  registerEntry({
    key: 'voth_mod_poor',
    name: 'Modular Voth Poor House',
    base: 1018,
    wealths: ['poor', 'poor', 'poor', 'poor', 'poor', 'poor'],
    districts: ['poor', 'warren', 'shore'],
    wealthBand: [0, 0.32],
    blurb: 'Procedural poor Voth dwellings on VMOD: brackish shore pile shacks with quay ladders, battered mudbrick lean-to hovels under flat-framed cloth canopies, and narrow canton tenements with navigable flank stairs.'
  });

  registerEntry({
    key: 'voth_mod_middle',
    name: 'Modular Voth Middle House',
    base: 1012,
    wealths: ['middle', 'middle', 'middle', 'middle', 'middle', 'middle'],
    districts: ['common', 'canton', 'harbour'],
    wealthBand: [0.3, 0.7],
    blurb: 'Procedural middle Voth houses on VMOD: asymmetric Hlaalu ashlar stepped blocks, battered Velothi tower-houses with ribbed domes and capped pylons, waterside canal bridge houses, and gated canton courtyards.'
  });

  registerEntry({
    key: 'voth_mod_rich',
    name: 'Modular Voth Rich Manor',
    base: 1018,
    wealths: ['rich', 'rich', 'rich', 'rich', 'rich', 'rich'],
    districts: ['wealthy', 'manor', 'canton'],
    wealthBand: [0.68, 1.0],
    blurb: 'Procedural rich Imperial Voth manors on VMOD: Mournhold gilt-domed manors with porphyry and jade mosaic bands, flared green-copper Hlaalu pagoda towers with flying stone buttresses, and twin-pylon Velothi palazzos.'
  });

  registerEntry({
    key: 'voth_mod_ancestry_mix',
    name: 'Modular Voth — Chichani Ancestry Quarter',
    base: 2008,
    wealths: ['poor', 'middle', 'middle', 'rich'],
    detailMix: { rate: 0.85, donors: { chichani: 1.0 } },
    districts: ['canton', 'common', 'temple'],
    wealthBand: [0.2, 0.9],
    blurb: 'Opt-in Chichani homeland detailMix on VMOD: Voth\'s Hlaalu/Velothi body stays locked while grafting archaic basalt keyhole-fret collars, three-strip blood-reed banners, Hoysala jali screens, amalaka Sun finials, and threshold pithoi urns.'
  });
})();
