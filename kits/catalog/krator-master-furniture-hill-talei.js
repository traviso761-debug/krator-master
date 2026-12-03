/* ======================================================================
   Hill Talei (Ausari, "the house-folk") masterwork furniture
   (kits/hill-talei/PLAN.md; tools/names/talei.py; godot/krator/kscript_plaques.gd):
   The sparse pre-Indo-European upland clans SSW of Tiguantin between the Guari
   and the Izani lowlands — the clans who never came down the passes to Talia
   and kept the old faith of the Sun and Meri (the storm Mother of the heights).
   Synthesis:
     - Etruscan: painted-timber kline tomb-banquet couches, curule Siarak seer
       stools, 16-house bronze Piacenza sheep-liver model, bronze lituus staff.
     - Tartessian / SW Iberian: Cancho Roano concave ox-hide-shaped recessed
       sanctuary altar, incised sandstone warrior stelae (notched round shield,
       spear, mirror, comb, warrior, right-to-left Talei script), ox-hide gold.
     - Basque (Ausari = etxe house-folk): heavy mortised baserri oak/chestnut
       tables, granite-end benches, high-backed ancestral hearth chair, kutxa
       chip-carved dowry chests, enclosed spiral/meander box-beds, dugout artesa
       kneading troughs, burdinola twin concertina ox-hide forge bellows & stump
       anvils, txabola lever-and-granite-weight ewe-cheese presses & smoky alder
       cheese racks, Sanflauara (eguzkilore) sun-thistle house-name lintels, and
       harrijasotzaile granite lifting-stones with aizkolari beech chopping logs.
   STRICT CULTURAL LAWS:
     - ZERO CLAY POTTERY: the Hill Talei have no clay; every vessel is coopered
       or lathe-turned wood, hollowed stone, wrought iron, bronze, hide or wicker.
     - ZERO ENGLISH TEXT: every inscription uses canonical right-to-left angular
       Hill Talei cut capitals with two-dot word dividers (kscript_plaques.gd).
   ====================================================================== */
/* PALETTE */
FURN_CULTURE('hill-talei', { name: 'Hill Talei', pack: null,
  influences: 'Etruscan, Tartessian (Cancho Roano & SW Iberian stelae), Basque (baserri, txabola, burdinola) and Old European',
  materials: 'dressed sandstone, granite, heavy mortised oak and chestnut, smoky alder, iron-red and charcoal painted timber (no clay), wrought iron, bronze, Tartessian gold, stitched ox-hide, boiled felt, sheep wool and wicker',
  palette: {
    oak: 0x7c5a3b, oakDark: 0x4f3824, oakPale: 0xa98b63, chestnut: 0x6b472c, alderSmoke: 0x594230, beech: 0x9c7b54, bark: 0x463527,
    paintRed: 0x9e3322, paintCharcoal: 0x272320, paintCream: 0xe7dec9, paintMoss: 0x476339,
    sandstone: 0xb59b78, sandstoneDark: 0x8c7558, sandstoneCut: 0xcbb391,
    granite: 0x7a7772, graniteDark: 0x54524e,
    plasterWarm: 0xded3be, plasterRed: 0x8f2d1e,
    ashCold: 0x85817b, coalBed: 0x201d1b, oreRed: 0x6e2c20, water: 0x364f54,
    iron: 0x3b3835, ironBloom: 0x2c2825, ironScale: 0x4d4641,
    bronze: 0xa67939, bronzeDark: 0x6d4f24, gold: 0xd9a938,
    woolCream: 0xe3dac6, woolDark: 0x332d29, woolDun: 0x7d6850,
    clothMoss: 0x4d6b3c, clothMadder: 0xa43828, sackingBurlap: 0x9b8361,
    felt: 0xd6ccb6, feltRed: 0x983021,
    oxhide: 0x7d5436, oxhideDark: 0x523622, fleece: 0xebe3d1,
    ropeHemp: 0xa68e63, wicker: 0xa88958, wickerDark: 0x785e3a,
    hornRoot: 0x483526, hornMid: 0x7a6145, hornTip: 0xc6b38e,
    cheeseRind: 0xd4a446, cheeseSmoky: 0x9e7434, cheesePaste: 0xefe6cc,
    bread: 0xc2904e, stew: 0xb87c3e,
    sanflauaraGold: 0xe2b43c, sanflauaraHeart: 0x966326, herbDry: 0x5c6e42,
    ember: 0xd96b26, flame: 0xffa43b
  }
});
/* END PALETTE */

const HTALEI_FX = {
  /* Canonical Hill Talei angular cut-capital glyphs (godot/krator/kscript_plaques.gd TALEI_GLYPHS):
     each 60x80 cell mirrored horizontally (60 - x) to face left, read right-to-left, words parted by two vertical dots */
  GLYPHS: {
    a: [[10, 70, 22, 10], [22, 10, 38, 10], [38, 10, 50, 70], [16, 44, 44, 44]],
    e: [[46, 10, 12, 10], [12, 10, 12, 70], [12, 70, 46, 70], [12, 40, 34, 40]],
    f: [[12, 70, 12, 10], [12, 10, 46, 10], [12, 36, 36, 36], [36, 36, 36, 48]],
    i: [[22, 10, 38, 10], [30, 10, 30, 70], [22, 70, 38, 70]],
    k: [[12, 10, 12, 70], [46, 10, 12, 44], [24, 34, 48, 70]],
    l: [[12, 10, 12, 70], [12, 70, 48, 70], [48, 70, 48, 60]],
    m: [[8, 70, 8, 10], [8, 10, 30, 40], [30, 40, 52, 10], [52, 10, 52, 70]],
    n: [[12, 70, 12, 10], [12, 10, 48, 70], [48, 70, 48, 10]],
    p: [[12, 70, 12, 10], [12, 10, 42, 10], [42, 10, 50, 18], [50, 18, 50, 34], [50, 34, 42, 42], [42, 42, 12, 42]],
    r: [[12, 70, 12, 10], [12, 10, 42, 10], [42, 10, 50, 18], [50, 18, 50, 32], [50, 32, 42, 40], [42, 40, 12, 40], [30, 40, 50, 70]],
    rr: [[12, 70, 12, 10], [12, 10, 42, 10], [42, 10, 50, 18], [50, 18, 50, 32], [50, 32, 42, 40], [42, 40, 12, 40], [30, 40, 50, 70], [22, 40, 22, 70]],
    s: [[48, 10, 18, 10], [18, 10, 10, 18], [10, 18, 10, 32], [10, 32, 18, 40], [18, 40, 42, 40], [42, 40, 50, 48], [50, 48, 50, 62], [50, 62, 42, 70], [42, 70, 10, 70]],
    t: [[8, 10, 52, 10], [30, 10, 30, 70], [22, 70, 38, 70]],
    u: [[12, 10, 12, 58], [12, 58, 24, 70], [24, 70, 36, 70], [36, 70, 48, 58], [48, 58, 48, 10]],
    x: [[10, 10, 50, 70], [50, 10, 10, 70], [18, 40, 42, 40]],
    z: [[10, 10, 50, 10], [50, 10, 10, 70], [10, 70, 50, 70], [20, 40, 40, 40]],
    tx: [[48, 10, 18, 10], [18, 10, 10, 18], [10, 18, 10, 62], [10, 62, 18, 70], [18, 70, 48, 70], [28, 26, 28, 54], [28, 54, 42, 54]]
  },
  parseTalei: function (text) {
    const words = [], rawWords = String(text || '').toLowerCase().split(/\s+/).filter(Boolean);
    for (const raw of rawWords) {
      const w = [];
      let i = 0;
      while (i < raw.length) {
        const two = raw.slice(i, i + 2);
        if (two === 'rr' || two === 'tx') { w.push(two); i += 2; continue; }
        const one = raw[i];
        if (HTALEI_FX.GLYPHS[one]) w.push(one);
        i += 1;
      }
      if (w.length) words.push(w);
    }
    return words;
  },
  /* Draw canonical right-to-left Hill Talei inscription centered at (cx, cy) with cap-height ch */
  taleiLine: function (g, text, cx, cy, ch, col) {
    const words = HTALEI_FX.parseTalei(text);
    if (!words.length) return;
    const sc = ch / 80, cw = 64 * sc, div = 24 * sc;
    let count = 0;
    for (const w of words) count += w.length;
    const totalW = count * cw + Math.max(0, words.length - 1) * div;
    let x = cx + totalW * 0.5;
    const y0 = cy - 40 * sc;
    g.save();
    g.strokeStyle = col;
    g.fillStyle = col;
    g.lineCap = 'round';
    g.lineJoin = 'round';
    g.lineWidth = Math.max(1.6, 5.2 * sc);
    for (let wi = 0; wi < words.length; wi++) {
      for (const gl of words[wi]) {
        x -= cw;
        const segs = HTALEI_FX.GLYPHS[gl] || [];
        g.beginPath();
        for (const s of segs) {
          g.moveTo(x + (60 - s[0]) * sc, y0 + s[1] * sc);
          g.lineTo(x + (60 - s[2]) * sc, y0 + s[3] * sc);
        }
        g.stroke();
      }
      if (wi < words.length - 1) {
        x -= div;
        const dx = x + div * 0.5, dr = Math.max(1.5, 3.6 * sc);
        for (const dy of [28, 52]) {
          g.beginPath();
          g.arc(dx, y0 + dy * sc, dr, 0, Math.PI * 2);
          g.fill();
        }
      }
    }
    g.restore();
  },
  /* Basque four-headed comma sun-swirl (lauburu) on 2D canvas */
  lauburu2D: function (g, cx, cy, R, col) {
    g.save();
    g.translate(cx, cy);
    g.fillStyle = col;
    for (let k = 0; k < 4; k++) {
      g.save();
      g.rotate(k * Math.PI * 0.5);
      g.beginPath();
      g.arc(R * 0.42, 0, R * 0.42, 0, Math.PI, false);
      g.arc(R * 0.21, 0, R * 0.21, Math.PI, 0, true);
      g.arc(R * 0.63, 0, R * 0.21, Math.PI, 0, false);
      g.closePath();
      g.fill();
      g.restore();
    }
    g.beginPath();
    g.arc(0, 0, R * 0.14, 0, Math.PI * 2);
    g.fill();
    g.restore();
  },
  /* Old European meander fret border along [x0..x1] at y0..y0+bh */
  meanderBand: function (g, x0, x1, y0, bh, col) {
    g.save();
    g.strokeStyle = col;
    g.lineWidth = Math.max(1.4, bh * 0.14);
    g.lineCap = 'square';
    const step = bh * 1.15;
    g.beginPath();
    g.moveTo(x0, y0); g.lineTo(x1, y0);
    g.moveTo(x0, y0 + bh); g.lineTo(x1, y0 + bh);
    for (let x = x0 + bh * 0.2; x + step <= x1; x += step) {
      g.moveTo(x, y0 + bh);
      g.lineTo(x, y0 + bh * 0.25);
      g.lineTo(x + step * 0.72, y0 + bh * 0.25);
      g.lineTo(x + step * 0.72, y0 + bh * 0.72);
      g.lineTo(x + step * 0.34, y0 + bh * 0.72);
    }
    g.stroke();
    g.restore();
  },
  /* Sculpted 3D Basque lauburu four-comma sun-swirl in F.tube */
  lauburu3D: function (F, cx, cy, cz, R, r, col, fam, axis) {
    for (let k = 0; k < 4; k++) {
      const a0 = k * F.TAU * 0.25, pts = [];
      for (let i = 0; i <= 10; i++) {
        const t = i / 10, ang = a0 + t * Math.PI * 1.15, rad = R * (0.12 + 0.82 * Math.sin(t * Math.PI * 0.65));
        if (axis === 'y') pts.push([cx + Math.cos(ang) * rad, cy, cz + Math.sin(ang) * rad]);
        else if (axis === 'x') pts.push([cx, cy + Math.sin(ang) * rad, cz + Math.cos(ang) * rad]);
        else pts.push([cx + Math.cos(ang) * rad, cy + Math.sin(ang) * rad, cz]);
      }
      F.tube(pts, function (t) { return r * (0.45 + 0.75 * t); }, col, fam, { seg: 6 });
    }
    F.ball(cx, cy, cz, r * 1.35, col, fam);
  },
  /* Sculpted 3D Old European spiral in F.tube */
  spiral3D: function (F, cx, cy, cz, R, turns, r, col, fam, axis) {
    const n = Math.max(14, Math.round(turns * 16)), pts = [];
    for (let i = 0; i <= n; i++) {
      const t = i / n, rad = R * (0.10 + 0.90 * t), an = t * turns * F.TAU;
      if (axis === 'y') pts.push([cx + Math.cos(an) * rad, cy, cz + Math.sin(an) * rad]);
      else if (axis === 'x') pts.push([cx, cy + Math.sin(-an) * rad, cz + Math.cos(-an) * rad]);
      else pts.push([cx + Math.cos(-an) * rad, cy + Math.sin(-an) * rad, cz]);
    }
    F.tube(pts, r, col, fam, { seg: 6 });
  },
  /* Sculpted 3D dried Sanflauara (eguzkilore sun-thistle) door/lintel flower facing +Z */
  sanflauara3D: function (F, cx, cy, cz, R) {
    const petals = 16;
    for (let i = 0; i < petals; i++) {
      const a = (i / petals) * F.TAU, rIn = R * 0.30, rOut = R * (i % 2 ? 0.92 : 1.04);
      const zOut = cz + (i % 2 ? 0.008 : 0.014);
      F.beam(
        cx + Math.cos(a) * rIn, cy + Math.sin(a) * rIn, cz + 0.004,
        cx + Math.cos(a) * rOut, cy + Math.sin(a) * rOut, zOut,
        R * 0.14, 0.010, F.col(i % 2 ? 'bread' : 'sanflauaraGold'), 'plant'
      );
    }
    F.ell(cx, cy, cz + 0.016, R * 0.34, R * 0.34, 0.022, 0, F.col('sanflauaraHeart'), 'plant');
    F.ball(cx, cy, cz + 0.032, R * 0.06, F.col('iron'), 'metal');
  },
  /* Tartessian Cancho Roano / El Carambolo concave-sided ox-hide course built of overlapping corner & waist blocks */
  oxhideSlab: function (F, y0, h, w, d, bodyCol, bodyFam, rimCol) {
    /* Central waisted body and four flared concave-neck ox-hide corner lugs */
    F.box(0, y0, 0, w * 0.68, h, d * 0.66, 0, bodyCol, bodyFam);
    F.box(0, y0, 0, w * 0.84, h * 0.96, d * 0.50, 0, bodyCol, bodyFam);
    F.box(0, y0, 0, w * 0.50, h * 0.96, d * 0.84, 0, bodyCol, bodyFam);
    for (const sx of [-1, 1]) for (const sz of [-1, 1]) {
      F.beam(sx * w * 0.24, y0 + h * 0.5, sz * d * 0.22, sx * w * 0.45, y0 + h * 0.5, sz * d * 0.43, w * 0.20, h * 0.98, bodyCol, bodyFam);
      F.cyl(sx * w * 0.45, y0, sz * d * 0.43, Math.min(w, d) * 0.075, h, 0, rimCol || bodyCol, bodyFam);
    }
    /* Concave side-arc mouldings accentuating the stretched ox-hide waist */
    for (const sz of [-1, 1]) {
      const pts = [];
      for (let i = 0; i <= 12; i++) {
        const u = -1 + 2 * (i / 12);
        pts.push([u * w * 0.45, y0 + h * 0.82, sz * (d * 0.31 + d * 0.13 * u * u)]);
      }
      F.tube(pts, h * 0.16, rimCol || bodyCol, bodyFam, { seg: 6 });
    }
    for (const sx of [-1, 1]) {
      const pts = [];
      for (let i = 0; i <= 10; i++) {
        const u = -1 + 2 * (i / 10);
        pts.push([sx * (w * 0.31 + w * 0.14 * u * u), y0 + h * 0.82, u * d * 0.43]);
      }
      F.tube(pts, h * 0.16, rimCol || bodyCol, bodyFam, { seg: 6 });
    }
  }
};

/* ================================================================ 1. SACRED, DIVINATION & LANDMARKS */

FURN({
  key: 'htalei_sacred_oxhide_altar', name: 'Tartessian ox-hide sanctuary altar', culture: 'hill-talei', tier: 'court',
  type: 'altar', setting: 'both', rooms: ['shrine', 'hall', 'audience'], anchor: 'floor',
  clearance: { front: 1.0, back: 0.5, left: 0.6, right: 0.6 },
  materials: ['stone', 'plaster', 'timber', 'bronze', 'gold'],
  w: 1.92, d: 1.44, h: 1.14, variants: 1,
  build: function (F) {
    /* Two-stepped dressed sandstone ashlar dais */
    F.box(0, 0, 0, 1.88, 0.22, 1.40, 0, F.col('sandstoneDark'), 'stone');
    F.box(0, 0.22, -0.03, 1.66, 0.22, 1.20, 0, F.col('sandstone'), 'stone');
    /* Front kneeling step on +Z */
    F.box(0, 0.22, 0.61, 0.92, 0.11, 0.16, 0, F.col('sandstoneCut'), 'stone');
    /* Iron-red and charcoal painted timber cornice necking under the altar table */
    F.box(0, 0.44, -0.03, 1.54, 0.08, 1.08, 0, F.col('paintCharcoal'), 'wood');
    F.box(0, 0.52, -0.03, 1.58, 0.06, 1.12, 0, F.col('paintRed'), 'wood');
    /* Sculpted Cancho Roano concave four-cornered ox-hide stone & lime-plaster altar */
    HTALEI_FX.oxhideSlab(F, 0.58, 0.28, 1.68, 1.18, F.col('plasterWarm'), 'plaster', F.col('plasterRed'));
    HTALEI_FX.oxhideSlab(F, 0.86, 0.07, 1.46, 0.98, F.col('sandstoneCut'), 'stone', F.col('paintCharcoal'));
    /* Central hollowed stone libation basin with spring-water offering & Tartessian gold ox-hide votive plaque */
    F.lathe(0, 0.93, -0.02, [[0.24, 0], [0.28, 0.06], [0.26, 0.13], [0.21, 0.13], [0.19, 0.05], [0, 0.05]], 0, F.col('granite'), 'stone', { nu: 20 });
    F.cyl(0, 0.98, -0.02, 0.18, 0.02, 0, F.col('water'), 'stone');
    HTALEI_FX.oxhideSlab(F, 0.93, 0.025, 0.26, 0.18, F.col('gold'), 'gold', F.col('gold'));
    /* Bronze ritual knife & coiled bronze torc on the right wing */
    F.rod(0.36, 0.945, 0.12, 0.52, 0.945, -0.04, 0.012, F.col('oakDark'), 'wood');
    F.beam(0.24, 0.945, 0.24, 0.36, 0.945, 0.12, 0.032, 0.008, F.col('bronze'), 'bronze');
    /* Incised Hill Talei sanctuary dedication on front ashlar riser (1.8 mm proud) */
    const stn = F.css(F.col('sandstone')), red = F.css(F.col('plasterRed')), chr = F.css(F.col('paintCharcoal'));
    F.decal(0, 0.24, 0.572, 1.18, 0.18, 0, 'htalei-oxhide-altar-script', function (g, W, H) {
      g.fillStyle = stn; g.fillRect(0, 0, W, H);
      HTALEI_FX.meanderBand(g, 8, W - 8, 4, 14, chr);
      HTALEI_FX.taleiLine(g, 'meri san ausari', W * 0.5, H * 0.62, H * 0.52, red);
    }, 'stone');
  }
});

FURN({
  key: 'htalei_sacred_offering_table', name: 'Sanctuary offering table with bronze sheep-liver', culture: 'hill-talei', tier: 'common',
  wealth: [0.20, 0.95], type: 'altar', setting: 'both', rooms: ['shrine', 'hall', 'study'], anchor: 'floor',
  clearance: { front: 0.85, back: 0.4, left: 0.4, right: 0.4 },
  materials: ['timber', 'stone', 'metal', 'bronze', 'bone', 'food'],
  w: 1.48, d: 0.84, h: 0.96, variants: 1,
  build: function (F) {
    /* Sandstone foot-blocks & mortised iron-red / charcoal painted timber sanctuary frame (zero clay!) */
    for (const sx of [-0.56, 0.56]) {
      F.box(sx, 0, 0, 0.18, 0.10, 0.72, 0, F.col('sandstoneDark'), 'stone');
      for (const sz of [-0.26, 0.26]) {
        F.lathe(sx, 0.10, sz, [[0.055, 0], [0.042, 0.18], [0.058, 0.34], [0.040, 0.52], [0.056, 0.64]], 0, F.col('paintRed'), 'wood', { nu: 12 });
      }
      F.box(sx, 0.26, 0, 0.07, 0.06, 0.54, 0, F.col('paintCharcoal'), 'wood');
    }
    F.box(0, 0.26, 0, 1.12, 0.06, 0.08, 0, F.col('oakDark'), 'wood');
    F.box(0, 0.64, 0, 1.34, 0.10, 0.70, 0, F.col('paintCharcoal'), 'wood');
    F.box(0, 0.74, 0, 1.44, 0.06, 0.80, 0, F.col('sandstoneCut'), 'stone');
    /* Front apron decal with lightning forks of the 16 sky-houses & Hill Talei SIARAK inscription */
    const ch = F.css(F.col('paintCharcoal')), cr = F.css(F.col('paintCream')), rd = F.css(F.col('paintRed'));
    F.decal(0, 0.645, 0.352, 1.22, 0.09, 0, 'htalei-offering-apron', function (g, W, H) {
      g.fillStyle = ch; g.fillRect(0, 0, W, H);
      HTALEI_FX.lauburu2D(g, H * 0.7, H * 0.5, H * 0.36, rd);
      HTALEI_FX.lauburu2D(g, W - H * 0.7, H * 0.5, H * 0.36, rd);
      HTALEI_FX.taleiLine(g, 'siarak meri', W * 0.5, H * 0.52, H * 0.62, cr);
    }, 'wood');
    /* 1. Turned wooden platter bearing two spongy dark Furtxa iron blooms */
    F.lathe(-0.44, 0.80, -0.04, [[0.14, 0], [0.19, 0.035], [0.17, 0.045], [0.11, 0.02], [0, 0.02]], 0, F.col('oak'), 'wood', { nu: 16 });
    F.blob(-0.48, 0.855, -0.06, 0.085, 0.09, 0.3, F.col('ironBloom'), 'metal');
    F.blob(-0.37, 0.848, -0.01, 0.072, 0.08, 1.1, F.col('iron'), 'metal');
    /* 2. Golden-rind aged ewe-cheese wheel on carved wooden board */
    F.cyl(-0.04, 0.80, -0.10, 0.14, 0.022, 0, F.col('beech'), 'wood');
    F.lathe(-0.04, 0.822, -0.10, [[0.115, 0], [0.125, 0.045], [0.115, 0.09], [0, 0.092]], 0, F.col('cheeseRind'), 'food', { nu: 16 });
    /* 3. Curved ram-horn libation rhyton on a bronze tripod ring */
    F.cyl(0.44, 0.80, -0.08, 0.075, 0.035, 0, F.col('bronzeDark'), 'bronze');
    F.tube([[0.34, 0.94, -0.12], [0.42, 0.85, -0.08], [0.52, 0.84, -0.04], [0.58, 0.90, 0.04], [0.55, 0.96, 0.10]],
      function (t) { return 0.048 * (1 - 0.72 * t); }, F.col('hornMid'), 'bone', { seg: 8 });
    /* 4. Sculpted 16-house bronze Piacenza sheep-liver divination model! */
    F.ell(0.12, 0.825, 0.16, 0.14, 0.026, 0.095, -0.18, F.col('bronze'), 'bronze');
    F.cone(0.06, 0.845, 0.18, 0.032, 0.055, 0.4, F.col('bronze'), 'bronze');
    F.ell(0.19, 0.852, 0.13, 0.042, 0.028, 0.026, 0.3, F.col('bronzeDark'), 'bronze');
    const brz = F.css(F.col('bronze')), bdk = F.css(F.col('bronzeDark'));
    F.decal(0.12, 0.853, 0.255, 0.20, 0.022, 0, 'htalei-liver-rim', function (g, W, H) {
      g.fillStyle = brz; g.fillRect(0, 0, W, H);
      g.strokeStyle = bdk; g.lineWidth = 2;
      for (let i = 1; i < 16; i++) { g.beginPath(); g.moveTo(i * W / 16, 0); g.lineTo(i * W / 16, H); g.stroke(); }
    }, 'bronze');
  }
});

FURN({
  key: 'htalei_sacred_seer_stool', name: 'Curule Siarak seer stool and bronze lituus', culture: 'hill-talei', tier: 'common',
  wealth: [0.20, 0.95], type: 'chair', setting: 'both', rooms: ['shrine', 'study', 'hall', 'living', 'audience'], anchor: 'floor',
  clearance: { front: 0.65 },
  materials: ['timber', 'bronze', 'cloth'],
  w: 0.78, d: 0.60, h: 0.88, variants: 1,
  build: function (F) {
    /* Etruscan X-curved curule sella legs in charcoal and iron-red painted oak with bronze pivot bosses */
    for (const sz of [-0.21, 0.21]) {
      const legA = [[-0.27, 0.02, sz], [-0.19, 0.16, sz], [0.0, 0.26, sz], [0.19, 0.37, sz], [0.26, 0.46, sz]];
      const legB = [[0.27, 0.02, sz], [0.19, 0.16, sz], [0.0, 0.26, sz], [-0.19, 0.37, sz], [-0.26, 0.46, sz]];
      F.tube(legA, 0.024, F.col('paintCharcoal'), 'wood', { seg: 8 });
      F.tube(legB, 0.024, F.col('paintRed'), 'wood', { seg: 8 });
      F.ball(0, 0.26, sz + (sz > 0 ? 0.026 : -0.026), 0.032, F.col('bronze'), 'bronze');
      for (const sx of [-0.27, 0.27]) F.cyl(sx, 0, sz, 0.032, 0.025, 0, F.col('bronzeDark'), 'bronze');
    }
    /* Central turned bronze-collared stretcher & mortised seat rails */
    F.rod(-0.02, 0.26, -0.21, -0.02, 0.26, 0.21, 0.022, F.col('oakDark'), 'wood');
    F.cyl(0, 0.245, 0, 0.034, 0.03, 0, F.col('bronze'), 'bronze');
    for (const sx of [-0.26, 0.26]) F.box(sx, 0.45, 0, 0.055, 0.05, 0.50, 0, F.col('oak'), 'wood');
    F.box(0, 0.455, 0, 0.52, 0.03, 0.46, 0, F.col('oxhide'), 'cloth');
    /* Moss-green fulled sheep-wool cushion with cream border piping */
    F.pillow(0, 0.515, 0, 0.52, 0.09, 0.46, 0, F.col('clothMoss'), 'cloth', { side: 0.4, puff: 0.65, round: 4 });
    for (const sx of [-0.23, 0.23]) for (const sz of [-0.19, 0.19]) F.ball(sx, 0.52, sz, 0.02, F.col('woolCream'), 'cloth');
    /* Side peg-rack on +X holding the seer's spiral-crook bronze lituus lightning staff! */
    F.box(0.31, 0.34, 0, 0.04, 0.16, 0.22, 0, F.col('oakDark'), 'wood');
    F.rod(0.34, 0.08, -0.02, 0.34, 0.72, -0.02, 0.015, F.col('bronze'), 'bronze');
    const crook = [];
    for (let i = 0; i <= 16; i++) {
      const t = i / 16, a = -Math.PI * 0.5 + t * F.TAU * 1.35, r = 0.085 * (1 - 0.68 * t);
      crook.push([0.34, 0.79 + Math.sin(a) * r, 0.055 + Math.cos(a) * r]);
    }
    F.tube(crook, 0.014, F.col('bronze'), 'bronze', { seg: 8 });
  }
});

FURN({
  key: 'htalei_landmark_warrior_stele', name: 'Tartessian sandstone warrior stele', culture: 'hill-talei', tier: 'common',
  wealth: [0.15, 1.0], type: 'statue', setting: 'both',
  rooms: ['shrine', 'hall', 'antechamber', 'lobby', 'audience'], anchor: 'floor',
  clearance: { front: 0.7, back: 0.3, left: 0.3, right: 0.3 },
  materials: ['stone', 'bronze'],
  w: 0.88, d: 0.54, h: 1.86, variants: 1,
  build: function (F) {
    /* Wedged granite kerb plinth & battered dressed sandstone monolith (~1.86 m tall, rectangular slab) */
    F.box(0, 0, 0, 0.86, 0.16, 0.52, 0, F.col('granite'), 'stone');
    F.box(0, 0.16, 0, 0.74, 0.10, 0.40, 0, F.col('graniteDark'), 'stone');
    F.box(0, 0.26, 0, 0.64, 0.52, 0.30, 0, F.col('sandstone'), 'stone');
    F.box(0, 0.78, 0, 0.60, 0.48, 0.28, 0, F.col('sandstone'), 'stone');
    F.box(0, 1.26, 0, 0.56, 0.44, 0.26, 0, F.col('sandstone'), 'stone');
    for (const sx of [-1, 1]) {
      F.beam(sx * 0.31, 0.26, 0, sx * 0.27, 1.70, 0, 0.05, 0.26, F.col('sandstoneCut'), 'stone');
    }
    /* Rounded head-arch cresting of SW Iberian warrior stelae */
    F.ell(0, 1.70, 0, 0.27, 0.14, 0.13, 0, F.col('sandstoneCut'), 'stone');
    /* Low-relief 3D sandstone & bronze boss accents on the front face (z = +0.15..0.19) */
    F.ell(0, 0.94, 0.150, 0.14, 0.14, 0.016, 0, F.col('sandstoneCut'), 'stone');
    F.ball(0, 0.94, 0.168, 0.026, F.col('bronze'), 'bronze');
    /* Canonical incised Tartessian warrior stele engraving painted iron-red in the cuts (2 mm proud of front slab face) */
    const stn = F.css(F.col('sandstone')), red = F.css(F.col('plasterRed')), drk = F.css(F.col('paintCharcoal'));
    F.decal(0, 0.34, 0.168, 0.48, 1.32, 0, 'htalei-warrior-stele-face', function (g, W, H) {
      g.fillStyle = stn; g.fillRect(0, 0, W, H);
      g.strokeStyle = red; g.fillStyle = red; g.lineCap = 'round'; g.lineJoin = 'round';
      /* Top: right-to-left angular Hill Talei epitaph ("uorurstuna : airuna") */
      HTALEI_FX.taleiLine(g, 'uorurstuna', W * 0.5, H * 0.09, H * 0.065, red);
      HTALEI_FX.taleiLine(g, 'airuna ausari', W * 0.5, H * 0.17, H * 0.055, red);
      /* Upper left: leaf-headed spear; Upper right: Tartessian handled mirror & comb */
      g.lineWidth = 3.2;
      g.beginPath(); g.moveTo(W * 0.18, H * 0.24); g.lineTo(W * 0.18, H * 0.88); g.stroke();
      g.beginPath(); g.moveTo(W * 0.18, H * 0.20); g.lineTo(W * 0.22, H * 0.27); g.lineTo(W * 0.14, H * 0.27); g.closePath(); g.fill();
      /* Mirror */
      g.beginPath(); g.arc(W * 0.78, H * 0.29, W * 0.085, 0, Math.PI * 2); g.stroke();
      g.beginPath(); g.moveTo(W * 0.78, H * 0.33); g.lineTo(W * 0.78, H * 0.42); g.stroke();
      /* Comb */
      g.fillRect(W * 0.69, H * 0.46, W * 0.18, H * 0.022);
      g.lineWidth = 2.0;
      for (let t = 0; t < 6; t++) {
        const tx = W * (0.70 + t * 0.032);
        g.beginPath(); g.moveTo(tx, H * 0.482); g.lineTo(tx, H * 0.525); g.stroke();
      }
      /* Centre: concentric Tartessian round shield with sacred V-notch at top! */
      const cx = W * 0.5, cy = H * 0.54;
      g.lineWidth = 3.4;
      for (const rr of [W * 0.28, W * 0.20, W * 0.12]) {
        g.beginPath();
        g.arc(cx, cy, rr, -Math.PI * 0.36, Math.PI * 1.36, false);
        g.lineTo(cx, cy - rr * 0.42);
        g.closePath();
        g.stroke();
      }
      /* Lower register: horned Tartessian warrior silhouette with sword at belt + ox-hide sign */
      const wx = W * 0.46, wy = H * 0.78;
      g.strokeStyle = drk; g.fillStyle = drk; g.lineWidth = 3.2;
      g.beginPath(); g.arc(wx, wy - H * 0.055, W * 0.038, 0, Math.PI * 2); g.fill();
      g.beginPath();
      g.moveTo(wx - W * 0.03, wy - H * 0.075); g.quadraticCurveTo(wx - W * 0.09, wy - H * 0.12, wx - W * 0.06, wy - H * 0.14);
      g.moveTo(wx + W * 0.03, wy - H * 0.075); g.quadraticCurveTo(wx + W * 0.09, wy - H * 0.12, wx + W * 0.06, wy - H * 0.14);
      g.moveTo(wx, wy - H * 0.035); g.lineTo(wx, wy + H * 0.055);
      g.moveTo(wx - W * 0.08, wy + H * 0.005); g.lineTo(wx + W * 0.09, wy - H * 0.015);
      g.moveTo(wx, wy + H * 0.055); g.lineTo(wx - W * 0.05, wy + H * 0.13);
      g.moveTo(wx, wy + H * 0.055); g.lineTo(wx + W * 0.05, wy + H * 0.13);
      g.moveTo(wx - W * 0.06, wy + H * 0.035); g.lineTo(wx + W * 0.11, wy + H * 0.075);
      g.stroke();
      HTALEI_FX.lauburu2D(g, W * 0.78, H * 0.84, W * 0.08, red);
    }, 'stone');
  }
});

FURN({
  key: 'htalei_wall_sanflauara_lintel', name: 'Carved house-name lintel with dried Sanflauara flower', culture: 'hill-talei', tier: 'common',
  wealth: [0.15, 1.0], type: 'art', setting: 'both',
  rooms: ['hall', 'living', 'cottage', 'bedroom', 'shrine', 'antechamber', 'tavern', 'shop'], anchor: 'wall',
  clearance: { front: 0.2 },
  materials: ['stone', 'foliage', 'metal', 'timber'],
  w: 1.36, d: 0.20, h: 0.48, variants: 1,
  build: function (F) {
    /* Dressed sandstone etxe house-name lintel flush to z = -d/2 (-0.10); eye-hung by furnAnchorY >= 1.36 m above floor! */
    F.box(0, 0.04, -0.03, 1.32, 0.38, 0.14, 0, F.col('sandstone'), 'stone');
    F.box(0, 0.42, -0.02, 1.36, 0.06, 0.16, 0, F.col('sandstoneDark'), 'stone');
    for (const sx of [-0.56, 0.56]) {
      F.box(sx, 0, -0.03, 0.16, 0.06, 0.14, 0, F.col('sandstoneDark'), 'stone');
      HTALEI_FX.lauburu3D(F, sx * 0.84, 0.23, 0.046, 0.085, 0.009, F.col('sandstoneCut'), 'stone', 'z');
    }
    /* Recessed carved inscription band (2 mm proud of z = +0.04) in Hill Talei cut capitals */
    const stn = F.css(F.col('sandstoneCut')), red = F.css(F.col('plasterRed')), drk = F.css(F.col('paintCharcoal'));
    F.decal(0, 0.30, 0.042, 0.72, 0.10, 0, 'htalei-lintel-script', function (g, W, H) {
      g.fillStyle = stn; g.fillRect(0, 0, W, H);
      g.strokeStyle = drk; g.lineWidth = 2; g.strokeRect(2, 2, W - 4, H - 4);
      HTALEI_FX.taleiLine(g, 'ausari etxe', W * 0.5, H * 0.52, H * 0.66, red);
    }, 'stone');
    /* Wooden mounting disc & sculpted golden dried Sanflauara (eguzkilore) sun-thistle nailed at centre */
    F.ell(0, 0.16, 0.046, 0.11, 0.11, 0.010, 0, F.col('oakDark'), 'wood');
    HTALEI_FX.sanflauara3D(F, 0, 0.16, 0.052, 0.130);
  }
});

/* ================================================================ 2. HOUSEHOLD, HEARTH & TOMB-FEAST SEATING */

FURN({
  key: 'htalei_common_long_table', name: 'Baserri mortised chestnut refectory table', culture: 'hill-talei', tier: 'common',
  wealth: [0.15, 0.95], type: 'table', setting: 'indoor',
  rooms: ['hall', 'living', 'tavern', 'kitchen', 'cottage', 'committee'], anchor: 'floor',
  clearance: { front: 0.75, back: 0.75, left: 0.55, right: 0.55 },
  materials: ['timber', 'stone', 'metal', 'food'],
  w: 2.14, d: 0.92, h: 0.96, variants: 1,
  build: function (F) {
    /* Twin splayed Basque trestle standards on sleigh-shoe feet with tusk-tenoned central stretcher */
    for (const sx of [-0.78, 0.78]) {
      F.box(sx, 0, 0, 0.14, 0.08, 0.80, 0, F.col('oakDark'), 'wood');
      for (const sz of [-0.34, 0.34]) F.cyl(sx, 0.04, sz, 0.05, 0.04, 0, F.col('oakDark'), 'wood');
      F.beam(sx, 0.08, -0.22, sx, 0.70, -0.14, 0.11, 0.09, F.col('chestnut'), 'wood');
      F.beam(sx, 0.08, 0.22, sx, 0.70, 0.14, 0.11, 0.09, F.col('chestnut'), 'wood');
      F.box(sx, 0.64, 0, 0.13, 0.08, 0.72, 0, F.col('oakDark'), 'wood');
      /* Protruding tusk-tenon & hardwood wedge on outer face */
      F.box(sx + (sx > 0 ? 0.09 : -0.09), 0.24, 0, 0.06, 0.07, 0.09, 0, F.col('oak'), 'wood');
      F.beam(sx + (sx > 0 ? 0.10 : -0.10), 0.18, 0, sx + (sx > 0 ? 0.10 : -0.10), 0.33, 0, 0.025, 0.03, F.col('oakPale'), 'wood');
    }
    F.box(0, 0.24, 0, 1.56, 0.07, 0.09, 0, F.col('oak'), 'wood');
    /* Carved front & back aprons with 3D lauburu sun-swirls */
    for (const sz of [-0.31, 0.31]) {
      F.box(0, 0.62, sz, 1.48, 0.10, 0.04, 0, F.col('oakDark'), 'wood');
      for (const lx of [-0.46, 0, 0.46]) {
        HTALEI_FX.lauburu3D(F, lx, 0.67, sz + (sz > 0 ? 0.023 : -0.023), 0.042, 0.005, F.col('oakPale'), 'wood', 'z');
      }
    }
    /* Thick 3-plank adzed chestnut tabletop with breadboard end cleats */
    for (const pz of [-0.29, 0, 0.29]) F.box(0, 0.72, pz, 1.96, 0.06, 0.285, 0, F.col(pz === 0 ? 'oak' : 'chestnut'), 'wood');
    for (const sx of [-1.02, 1.02]) F.box(sx, 0.718, 0, 0.09, 0.064, 0.90, 0, F.col('oakDark'), 'wood');
    /* Zero-clay table settings: coopered beechwood kaiku milk pitcher, hollowed stone salt bowl & crusty barley loaf */
    F.lathe(-0.42, 0.78, -0.06, [[0.075, 0], [0.092, 0.09], [0.078, 0.18], [0.068, 0.18], [0.068, 0.03], [0, 0.03]], 0, F.col('beech'), 'wood', { nu: 14 });
    F.cyl(-0.42, 0.82, -0.06, 0.094, 0.016, 0, F.col('iron'), 'metal');
    F.lathe(0.16, 0.78, 0.08, [[0.09, 0], [0.12, 0.055], [0.10, 0.06], [0, 0.025]], 0, F.col('granite'), 'stone', { nu: 14 });
    F.dome(0.46, 0.78, -0.05, 0.12, 0.075, 0, F.col('bread'), 'food');
  }
});

FURN({
  key: 'htalei_common_bench', name: 'Adzed plank and granite-end baserri bench', culture: 'hill-talei', tier: 'common',
  wealth: [0.10, 0.90], type: 'bench', setting: 'both',
  rooms: ['hall', 'living', 'cottage', 'tavern', 'kitchen', 'antechamber', 'shrine', 'dormitory', 'barracks'], anchor: 'floor',
  clearance: { front: 0.55 },
  materials: ['timber', 'stone', 'cloth'],
  w: 1.72, d: 0.46, h: 0.48, variants: 1,
  build: function (F) {
    /* Dressed granite slab-ends with battered profile & wedged oak stretcher */
    for (const sx of [-0.68, 0.68]) {
      F.frustum(sx, 0, 0, 0.09, 0.07, 0.42, 0, F.col('granite'), 'stone', 4);
      F.box(sx, 0, 0, 0.18, 0.07, 0.44, 0, F.col('graniteDark'), 'stone');
      F.box(sx + (sx > 0 ? 0.08 : -0.08), 0.19, 0, 0.05, 0.055, 0.08, 0, F.col('oakDark'), 'wood');
    }
    F.box(0, 0.19, 0, 1.36, 0.055, 0.08, 0, F.col('oakDark'), 'wood');
    /* Heavy adzed chestnut plank seat with chamfered edge cleats */
    F.box(0, 0.41, 0, 1.70, 0.065, 0.42, 0, F.col('chestnut'), 'wood');
    for (const sx of [-0.46, 0.46]) F.cyl(sx, 0.475, 0, 0.016, 0.006, 0, F.col('oakDark'), 'wood');
    /* Folded cream and iron-red striped sheep-wool seat throw on one end */
    F.pillow(0.38, 0.485, 0, 0.54, 0.032, 0.38, 0.03, F.col('woolCream'), 'cloth', { side: 0.35, puff: 0.45, round: 5 });
    for (const dx of [-0.16, 0.16]) F.box(0.38 + dx, 0.498, 0, 0.045, 0.008, 0.36, 0.03, F.col('clothMadder'), 'cloth');
  }
});

FURN({
  key: 'htalei_sacred_ancestral_chair', name: 'High-backed etxe ancestral hearth chair', culture: 'hill-talei', tier: 'court',
  wealth: [0.40, 1.0], type: 'chair', setting: 'indoor',
  rooms: ['hall', 'living', 'shrine', 'audience', 'study', 'cottage'], anchor: 'floor',
  clearance: { front: 0.7 },
  materials: ['timber', 'cloth', 'bronze'],
  w: 0.78, d: 0.68, h: 1.38, variants: 1,
  build: function (F) {
    /* Boxed kutxa-style lower chest base of the house's dead with meander-carved front panel */
    for (const sx of [-0.33, 0.33]) {
      F.box(sx, 0, -0.27, 0.09, 1.24, 0.09, 0, F.col('oakDark'), 'wood');
      F.box(sx, 0, 0.25, 0.09, 0.68, 0.09, 0, F.col('oakDark'), 'wood');
      /* Curved armrests on turned spindles */
      F.lathe(sx, 0.46, 0.04, [[0.03, 0], [0.022, 0.09], [0.032, 0.16], [0.024, 0.22]], 0, F.col('oak'), 'wood', { nu: 10 });
      F.tube([[sx, 0.69, -0.25], [sx, 0.71, 0.02], [sx, 0.69, 0.26], [sx, 0.65, 0.30]], 0.032, F.col('chestnut'), 'wood', { seg: 8 });
    }
    F.box(0, 0.06, 0, 0.62, 0.38, 0.54, 0, F.col('oak'), 'wood');
    F.box(0, 0.44, 0.01, 0.68, 0.045, 0.58, 0, F.col('chestnut'), 'wood');
    F.pillow(0, 0.505, 0.03, 0.56, 0.075, 0.48, 0, F.col('clothMoss'), 'cloth', { side: 0.4, puff: 0.6, round: 4 });
    /* High panelled oak back with sculpted Old European twin spirals & pierced sun-disc cresting */
    F.box(0, 0.46, -0.27, 0.62, 0.74, 0.05, 0, F.col('chestnut'), 'wood');
    F.box(0, 1.18, -0.27, 0.74, 0.07, 0.07, 0, F.col('oakDark'), 'wood');
    HTALEI_FX.spiral3D(F, -0.15, 0.84, -0.24, 0.11, 2.2, 0.008, F.col('oakPale'), 'wood', 'z');
    HTALEI_FX.spiral3D(F, 0.15, 0.84, -0.24, 0.11, 2.2, 0.008, F.col('oakPale'), 'wood', 'z');
    /* Pierced sun-disc & bronze boss cresting at y = 1.20..1.38 */
    F.ell(0, 1.27, -0.27, 0.13, 0.10, 0.024, 0, F.col('oak'), 'wood');
    HTALEI_FX.lauburu3D(F, 0, 1.27, -0.242, 0.080, 0.007, F.col('bronze'), 'bronze', 'z');
    const ok = F.css(F.col('oak')), dk = F.css(F.col('oakDark')), rd = F.css(F.col('paintRed'));
    F.decal(0, 0.10, 0.272, 0.52, 0.28, 0, 'htalei-ancestral-base', function (g, W, H) {
      g.fillStyle = ok; g.fillRect(0, 0, W, H);
      HTALEI_FX.meanderBand(g, 8, W - 8, 8, 22, dk);
      HTALEI_FX.taleiLine(g, 'tumak aus', W * 0.5, H * 0.66, H * 0.36, rd);
    }, 'wood');
  }
});

FURN({
  key: 'htalei_court_banquet_couch', name: 'Etruscan painted tomb-feast kline couch', culture: 'hill-talei', tier: 'court',
  wealth: [0.50, 1.0], type: 'seating', setting: 'indoor',
  rooms: ['hall', 'living', 'bedroom', 'antechamber', 'audience', 'shrine'], anchor: 'floor',
  clearance: { front: 0.85, left: 0.35, right: 0.35 },
  materials: ['timber', 'cloth', 'bronze'],
  w: 1.96, d: 0.88, h: 0.92, variants: 1,
  build: function (F) {
    /* Four lathe-turned Etruscan spindle legs in iron-red & charcoal painted wood with bronze collars */
    for (const sx of [-0.86, 0.86]) for (const sz of [-0.32, 0.22]) {
      F.lathe(sx, 0, sz, [
        [0.055, 0], [0.036, 0.08], [0.062, 0.18], [0.032, 0.28], [0.058, 0.38], [0.048, 0.46]
      ], 0, F.col('paintCharcoal'), 'wood', { nu: 14 });
      F.cyl(sx, 0.17, sz, 0.066, 0.025, 0, F.col('bronze'), 'bronze');
    }
    /* Painted kline rail frame with meander & lightning-fork frieze */
    F.box(0, 0.42, -0.05, 1.84, 0.10, 0.64, 0, F.col('paintRed'), 'wood');
    const rd = F.css(F.col('paintRed')), cr = F.css(F.col('paintCream')), ch = F.css(F.col('paintCharcoal'));
    F.decal(0, 0.43, 0.272, 1.66, 0.08, 0, 'htalei-kline-frieze', function (g, W, H) {
      g.fillStyle = rd; g.fillRect(0, 0, W, H);
      HTALEI_FX.meanderBand(g, 6, W - 6, 6, H - 12, cr);
      HTALEI_FX.lauburu2D(g, W * 0.5, H * 0.5, H * 0.38, ch);
    }, 'wood');
    /* Sweeping S-curved Etruscan fulcrum headrest on +X and low foot-scroll on -X */
    for (const sz of [-0.32, 0.22]) {
      const ful = [[0.76, 0.52, sz], [0.85, 0.64, sz], [0.92, 0.78, sz], [0.88, 0.88, sz], [0.80, 0.86, sz]];
      F.tube(ful, function (t) { return 0.040 - 0.014 * t; }, F.col('paintCharcoal'), 'wood', { seg: 8 });
      F.ball(0.80, 0.86, sz, 0.034, F.col('bronze'), 'bronze');
      const ft = [[-0.78, 0.52, sz], [-0.88, 0.60, sz], [-0.90, 0.68, sz]];
      F.tube(ft, 0.030, F.col('paintCharcoal'), 'wood', { seg: 8 });
    }
    F.beam(0.85, 0.68, -0.32, 0.85, 0.68, 0.22, 0.04, 0.14, F.col('paintRed'), 'wood');
    /* Stuffed moss-green wool mattress with iron-red fringed overhang & twin striped bolsters */
    F.pillow(-0.02, 0.57, -0.05, 1.68, 0.13, 0.62, 0, F.col('clothMoss'), 'cloth', { side: 0.45, puff: 0.55, round: 4 });
    F.box(-0.02, 0.48, 0.265, 1.56, 0.06, 0.02, 0, F.col('clothMadder'), 'cloth');
    F.bolster(0.66, 0.69, -0.05, 0.56, 0.095, Math.PI * 0.5, F.col('clothMadder'), 'cloth');
    F.bolster(0.46, 0.66, -0.05, 0.54, 0.082, Math.PI * 0.5 + 0.08, F.col('woolCream'), 'cloth');
    /* Low mortised footstool (scabellum) tucked in front (+Z) */
    F.box(-0.18, 0.11, 0.33, 0.78, 0.045, 0.22, 0, F.col('oak'), 'wood');
    for (const sx of [-0.50, 0.14]) F.box(sx, 0, 0.33, 0.06, 0.11, 0.20, 0, F.col('oakDark'), 'wood');
  }
});

FURN({
  key: 'htalei_common_hearth_chain', name: 'Curb-stone hearth with trammel ratchet chain and iron cauldron', culture: 'hill-talei', tier: 'common',
  wealth: [0.10, 0.95], type: 'stove', role: 'hearth', setting: 'indoor',
  rooms: ['living', 'kitchen', 'cottage', 'hall', 'tavern'], anchor: 'floor',
  clearance: { front: 0.9, back: 0.6, left: 0.6, right: 0.6 },
  materials: ['stone', 'metal', 'timber', 'bark', 'emissive', 'food'],
  w: 1.48, d: 1.32, h: 1.28, variants: 1,
  build: function (F) {
    /* Dressed granite curb-stone hearth box & ash bed (sized <= 1.28 m high so herder tents & houses both fit) */
    for (const sz of [-0.56, 0.56]) F.box(0, 0, sz, 1.44, 0.16, 0.16, 0, F.col('granite'), 'stone');
    for (const sx of [-0.64, 0.64]) F.box(sx, 0, 0, 0.16, 0.16, 0.96, 0, F.col('graniteDark'), 'stone');
    F.box(0, 0, 0, 1.12, 0.05, 0.96, 0, F.col('ashCold'), 'stone');
    /* Split oak logs, glowing char bed & hearth flame on forged ram-head iron firedogs */
    for (const sx of [-0.32, 0.32]) {
      F.rod(sx, 0.12, -0.34, sx, 0.12, 0.34, 0.018, F.col('iron'), 'metal');
      F.rod(sx, 0.12, 0.34, sx, 0.38, 0.36, 0.020, F.col('iron'), 'metal');
    }
    for (let i = 0; i < 4; i++) {
      const a = i * 0.78 - 0.5;
      F.rod(Math.cos(a) * 0.34, 0.14 + (i % 2) * 0.05, Math.sin(a) * 0.28, -Math.cos(a) * 0.32, 0.16 + (i % 2) * 0.04, -Math.sin(a) * 0.26,
        0.046, F.col(i % 2 ? 'oakDark' : 'bark'), i % 2 ? 'wood' : 'bark');
    }
    F.ell(0, 0.12, 0, 0.28, 0.045, 0.24, 0, F.col('ember'), 'glow');
    F.cone(0, 0.14, 0, 0.19, 0.24, 0, F.col('flame'), 'glow');
    /* Wrought-iron A-frame gantry & sawtooth trammel ratchet chain */
    for (const sx of [-1, 1]) {
      for (const sz of [-0.46, 0.46]) {
        F.rod(sx * 0.58, 0.14, sz, sx * 0.44, 1.23, 0, 0.022, F.col('iron'), 'metal');
      }
    }
    F.rod(-0.50, 1.23, 0, 0.50, 1.23, 0, 0.026, F.col('iron'), 'metal');
    /* Sawtooth iron trammel bar + ratchet hook + chain links */
    F.box(-0.02, 0.80, 0, 0.045, 0.42, 0.014, 0, F.col('iron'), 'metal');
    F.rod(0.02, 0.78, 0, 0.02, 1.16, 0, 0.012, F.col('iron'), 'metal');
    for (let k = 0; k < 5; k++) F.box(0.02, 0.80 + k * 0.065, 0.016, 0.028, 0.022, 0.014, 0.4, F.col('iron'), 'metal');
    /* Suspended bellied wrought-iron cauldron of simmering ewe's-milk & root stew + wooden ladle */
    F.lathe(0, 0.38, 0, [[0.14, 0], [0.28, 0.09], [0.32, 0.24], [0.29, 0.36], [0.32, 0.40], [0.28, 0.40], [0.26, 0.34], [0, 0.34]],
      0, F.col('iron'), 'metal', { nu: 20 });
    const bail = [];
    for (let i = 0; i <= 12; i++) { const a = (i / 12) * Math.PI; bail.push([Math.cos(a) * 0.30, 0.77 + Math.sin(a) * 0.14, 0]); }
    F.tube(bail, 0.012, F.col('iron'), 'metal', { seg: 6 });
    F.cyl(0, 0.715, 0, 0.26, 0.02, 0, F.col('stew'), 'food');
    F.rod(-0.08, 0.72, -0.04, 0.28, 0.90, 0.18, 0.014, F.col('beech'), 'wood');
    F.lamp(0, 0.34, 0, 0.85, 6);
  }
});

/* ================================================================ 3. SLEEP, STORAGE & HOUSEHOLD CRAFT */

FURN({
  key: 'htalei_common_box_bed', name: 'Baserri carved timber box-bed with wool fleeces', culture: 'hill-talei', tier: 'common',
  wealth: [0.10, 0.95], type: 'bed', setting: 'indoor',
  rooms: ['bedroom', 'cottage', 'living', 'dormitory', 'barracks'], anchor: 'floor',
  clearance: { front: 0.75, left: 0.45 },
  materials: ['timber', 'hide', 'cloth'],
  w: 1.34, d: 1.96, h: 1.32, variants: 1,
  build: function (F) {
    /* Four mortised corner posts & enclosed Old European carved oak box-bed frame (fits houses and tents) */
    for (const sx of [-0.61, 0.61]) for (const sz of [-0.92, 0.92]) {
      F.box(sx, 0, sz, 0.09, 1.24, 0.09, 0, F.col('oakDark'), 'wood');
      F.pyrRoof(sx, 1.24, sz, 0.11, 0.07, 0.11, 0, F.col('chestnut'), 'wood');
    }
    /* Back (-Z), head (-Z/+X) and foot (+Z) enclosed panels + arched entry portal on +X/+Z */
    F.box(0, 0.12, -0.92, 1.20, 1.08, 0.05, 0, F.col('oak'), 'wood');
    F.box(0, 0.12, 0.92, 1.20, 0.62, 0.05, 0, F.col('oak'), 'wood');
    F.box(-0.61, 0.12, 0, 0.05, 1.08, 1.80, 0, F.col('chestnut'), 'wood');
    /* Front (+X) half-enclosed panel & top carved frieze rail leaving an alcove entry opening */
    F.box(0.61, 0.12, -0.54, 0.05, 1.08, 0.72, 0, F.col('chestnut'), 'wood');
    F.box(0.61, 0.12, 0.20, 0.05, 0.30, 0.78, 0, F.col('oak'), 'wood');
    F.box(0.61, 1.02, 0.26, 0.05, 0.18, 1.12, 0, F.col('oakDark'), 'wood');
    F.box(0, 1.18, 0, 1.32, 0.06, 1.94, 0, F.col('oakDark'), 'wood');
    /* Carved spiral & meander frieze decal on the entry fascia & footboard */
    const ok = F.css(F.col('oak')), dk = F.css(F.col('oakDark')), rd = F.css(F.col('paintRed'));
    F.decal(0, 0.20, 0.948, 1.02, 0.42, 0, 'htalei-boxbed-foot', function (g, W, H) {
      g.fillStyle = ok; g.fillRect(0, 0, W, H);
      HTALEI_FX.meanderBand(g, 10, W - 10, 10, 24, dk);
      HTALEI_FX.lauburu2D(g, W * 0.26, H * 0.62, H * 0.24, rd);
      HTALEI_FX.lauburu2D(g, W * 0.74, H * 0.62, H * 0.24, rd);
      HTALEI_FX.taleiLine(g, 'aus', W * 0.5, H * 0.62, H * 0.28, dk);
    }, 'wood');
    HTALEI_FX.spiral3D(F, 0.638, 0.72, -0.54, 0.16, 2.2, 0.009, F.col('oakPale'), 'wood', 'x');
    /* Thick undyed cream & charcoal sheep-wool fleeces, madder blanket & bolster */
    F.box(0, 0.18, 0, 1.14, 0.18, 1.78, 0, F.col('oakPale'), 'wood');
    F.pillow(0, 0.42, 0, 1.12, 0.13, 1.74, 0, F.col('fleece'), 'fur', { side: 0.45, puff: 0.55, round: 4 });
    F.pillow(0.02, 0.50, 0.24, 1.10, 0.075, 1.16, 0, F.col('woolDark'), 'fur', { side: 0.3, puff: 0.6, round: 4 });
    F.box(0.02, 0.54, 0.18, 1.08, 0.022, 0.24, 0, F.col('clothMadder'), 'cloth');
    F.bolster(0, 0.55, -0.68, 0.98, 0.105, 0, F.col('woolCream'), 'cloth');
  }
});

FURN({
  key: 'htalei_common_dowry_chest', name: 'Kutxa chip-carved oak dowry chest', culture: 'hill-talei', tier: 'common',
  wealth: [0.10, 0.95], type: 'storage', role: 'chest', setting: 'indoor',
  rooms: ['bedroom', 'cottage', 'living', 'hall', 'store', 'dormitory', 'study'], anchor: 'floor',
  clearance: { front: 0.65 },
  materials: ['timber', 'metal'],
  w: 1.24, d: 0.58, h: 0.68, variants: 1,
  build: function (F) {
    /* Four stile legs continuing to the floor with scalloped Basque skirt rail */
    for (const sx of [-0.56, 0.56]) for (const sz of [-0.23, 0.23]) {
      F.box(sx, 0, sz, 0.08, 0.60, 0.08, 0, F.col('oakDark'), 'wood');
    }
    F.box(0, 0.10, 0, 1.14, 0.50, 0.50, 0, F.col('oak'), 'wood');
    F.box(0, 0.06, 0.22, 1.04, 0.05, 0.04, 0, F.col('oakDark'), 'wood');
    /* Overhanging moulded plank lid with forged iron strap hinges */
    F.box(0, 0.60, 0, 1.24, 0.075, 0.58, 0, F.col('chestnut'), 'wood');
    for (const sx of [-0.42, 0.42]) {
      F.box(sx, 0.675, -0.02, 0.05, 0.008, 0.48, 0, F.col('iron'), 'metal');
      F.box(sx, 0.12, 0.254, 0.045, 0.48, 0.010, 0, F.col('iron'), 'metal');
    }
    /* Central forged diamond wrought-iron lockplate & hasp */
    F.box(0, 0.46, 0.258, 0.13, 0.15, 0.014, 0, F.col('iron'), 'metal');
    F.rod(0, 0.50, 0.27, 0, 0.62, 0.27, 0.012, F.col('iron'), 'metal');
    /* Chip-carved kutxa front panel: six-petal sun-rosette & twin lauburu medallions (2 mm proud) */
    const ok = F.css(F.col('oak')), dk = F.css(F.col('oakDark')), pl = F.css(F.col('oakPale')), rd = F.css(F.col('paintRed'));
    F.decal(0, 0.14, 0.253, 0.76, 0.30, 0, 'htalei-kutxa-front', function (g, W, H) {
      g.fillStyle = ok; g.fillRect(0, 0, W, H);
      g.strokeStyle = dk; g.lineWidth = 3; g.strokeRect(4, 4, W - 8, H - 8);
      HTALEI_FX.lauburu2D(g, W * 0.22, H * 0.5, H * 0.34, dk);
      HTALEI_FX.lauburu2D(g, W * 0.78, H * 0.5, H * 0.34, dk);
      /* Chip-carved 6-petal Basque sun-rosette in the centre */
      const cx = W * 0.5, cy = H * 0.5, R = H * 0.34;
      g.strokeStyle = rd; g.lineWidth = 2.4;
      g.beginPath(); g.arc(cx, cy, R, 0, Math.PI * 2); g.stroke();
      g.fillStyle = pl;
      for (let k = 0; k < 6; k++) {
        const a = k * Math.PI / 3;
        g.beginPath();
        g.ellipse(cx + Math.cos(a) * R * 0.5, cy + Math.sin(a) * R * 0.5, R * 0.42, R * 0.16, a, 0, Math.PI * 2);
        g.fill(); g.stroke();
      }
    }, 'wood');
  }
});

FURN({
  key: 'htalei_common_kneading_trough', name: 'Artesa dugout bread-kneading trough on splayed legs', culture: 'hill-talei', tier: 'common',
  wealth: [0.15, 0.90], type: 'workstation', job: 'baking', setting: 'both',
  rooms: ['kitchen', 'cottage', 'living', 'workshop', 'tavern'], anchor: 'floor',
  clearance: { front: 0.8 },
  materials: ['timber', 'metal', 'food', 'cloth'],
  w: 1.26, d: 0.66, h: 0.84, variants: 1,
  build: function (F) {
    /* Four pegged splayed hardwood legs with H-stretcher & coopered wooden water piggin underneath (zero clay!) */
    for (const sx of [-1, 1]) for (const sz of [-1, 1]) {
      F.beam(sx * 0.50, 0, sz * 0.25, sx * 0.40, 0.54, sz * 0.19, 0.065, 0.065, F.col('oakDark'), 'wood');
    }
    for (const sx of [-0.45, 0.45]) F.rod(sx, 0.20, -0.22, sx, 0.20, 0.22, 0.024, F.col('oak'), 'wood');
    F.rod(-0.45, 0.20, 0, 0.45, 0.20, 0, 0.026, F.col('oak'), 'wood');
    /* Coopered ashwood water piggin with iron hoops on the stretcher */
    F.lathe(0.18, 0.0, 0.04, [[0.11, 0], [0.13, 0.12], [0.125, 0.22], [0.11, 0.22], [0.105, 0.03], [0, 0.03]], 0, F.col('beech'), 'wood', { nu: 14 });
    F.cyl(0.18, 0.06, 0.04, 0.132, 0.018, 0, F.col('iron'), 'metal');
    /* Hollowed trapezoidal hardwood artesa trough with lug handles */
    F.box(0, 0.52, 0, 1.02, 0.05, 0.44, 0, F.col('chestnut'), 'wood');
    for (const sz of [-1, 1]) F.box(0, 0.54, sz * 0.25, 1.08, 0.26, 0.055, 0, F.col('beech'), 'wood');
    for (const sx of [-1, 1]) {
      F.box(sx * 0.53, 0.54, 0, 0.06, 0.26, 0.54, 0, F.col('beech'), 'wood');
      F.box(sx * 0.59, 0.73, 0, 0.08, 0.05, 0.20, 0, F.col('oakDark'), 'wood');
    }
    /* Rising pale barley dough mound, flour cloth & carved beechwood dough-scraper on the rim */
    F.ell(-0.14, 0.62, 0, 0.24, 0.095, 0.15, 0.1, F.col('cheesePaste'), 'food');
    F.ell(0.22, 0.60, -0.04, 0.14, 0.065, 0.11, -0.2, F.col('cheesePaste'), 'food');
    F.box(-0.34, 0.79, 0.25, 0.28, 0.025, 0.14, 0.08, F.col('woolCream'), 'cloth');
    F.box(0.28, 0.805, 0.22, 0.15, 0.018, 0.10, -0.25, F.col('oakPale'), 'wood');
    F.rod(0.22, 0.818, 0.20, 0.34, 0.822, 0.24, 0.014, F.col('oakDark'), 'wood');
  }
});

/* ================================================================ 4. BURDINOLA IRONWORKS, TRADE & TXABOLA DAIRY */

FURN({
  key: 'htalei_work_forge_bellows', name: 'Burdinola twin ox-hide concertina forge bellows', culture: 'hill-talei', tier: 'common',
  wealth: [0.15, 0.95], type: 'workstation', role: 'forge', job: 'smithing', setting: 'both',
  rooms: ['smithy', 'workshop'], anchor: 'floor',
  clearance: { front: 0.9, back: 0.5 },
  materials: ['timber', 'hide', 'metal', 'stone', 'bronze', 'rope', 'emissive'],
  w: 1.58, d: 1.12, h: 1.24, variants: 1,
  build: function (F) {
    /* Mortised oak bellows trestle frame at -X..0 and dressed sandstone tuyere hearth-cheeks at +X */
    for (const sx of [-0.68, 0.12]) for (const sz of [-0.44, 0.44]) {
      F.box(sx, 0, sz, 0.09, 0.86, 0.09, 0, F.col('oakDark'), 'wood');
    }
    F.box(-0.28, 0.44, 0, 0.88, 0.07, 0.96, 0, F.col('oak'), 'wood');
    /* Overhead ashwood rocker standard & alternating bellows hand-levers with hemp pull-cords */
    for (const sz of [-0.44, 0.44]) F.box(-0.28, 0.86, sz, 0.08, 0.36, 0.08, 0, F.col('oakDark'), 'wood');
    F.rod(-0.28, 1.16, -0.48, -0.28, 1.16, 0.48, 0.028, F.col('iron'), 'metal');
    /* Twin tear-shaped concertina ox-hide bellows (left inflated, right compressed) */
    for (const side of [-1, 1]) {
      const bz = side * 0.24, lift = side < 0 ? 0.24 : 0.13;
      /* Bottom & slanted top ashwood boards + bronze air-valve boss */
      F.box(-0.28, 0.51, bz, 0.68, 0.035, 0.36, 0, F.col('beech'), 'wood');
      for (let rib = 0; rib < 3; rib++) {
        const ry = 0.55 + (rib + 0.5) * (lift / 3);
        F.ell(-0.26, ry, bz, 0.31 - rib * 0.015, lift * 0.22, 0.165 - rib * 0.008, 0, F.col(rib % 2 ? 'oxhideDark' : 'oxhide'), 'leather');
      }
      F.beam(-0.60, 0.54 + lift, bz, 0.06, 0.55, bz, 0.36, 0.035, F.col('oak'), 'wood');
      F.cyl(-0.42, 0.55 + lift * 0.85, bz, 0.042, 0.02, 0, F.col('bronze'), 'bronze');
      /* Overhead ashwood rocker lever & rope tie */
      F.beam(-0.72, 1.10 + (side < 0 ? -0.06 : 0.08), bz, -0.04, 1.20 + (side < 0 ? 0.04 : -0.04), bz, 0.045, 0.045, F.col('beech'), 'wood');
      F.rod(-0.48, 0.56 + lift, bz, -0.48, 1.12, bz, 0.010, F.col('ropeHemp'), 'rope');
      /* Converging forged iron blast-pipe into the tuyere */
      F.rod(0.06, 0.53, bz, 0.42, 0.48, side * 0.04, 0.030, F.col('iron'), 'metal');
    }
    /* Heavy tapered iron tuyere nozzle & sandstone bloomery breast-wall with glowing charcoal bed */
    F.rod(0.36, 0.48, 0, 0.56, 0.44, 0, 0.044, F.col('iron'), 'metal');
    F.box(0.56, 0, 0, 0.42, 0.68, 0.86, 0, F.col('sandstoneDark'), 'stone');
    F.box(0.66, 0.36, 0, 0.24, 0.08, 0.52, 0, F.col('coalBed'), 'stone');
    F.ell(0.66, 0.43, 0, 0.10, 0.045, 0.16, 0, F.col('ember'), 'glow');
    F.lamp(0.68, 0.52, 0, 0.7, 4.5);
  }
});

FURN({
  key: 'htalei_work_anvil_quench', name: 'Iron-hooped stump anvil and granite quench trough', culture: 'hill-talei', tier: 'common',
  wealth: [0.15, 0.95], type: 'workstation', role: 'anvil', job: 'smithing', setting: 'both',
  rooms: ['smithy', 'workshop'], anchor: 'floor',
  clearance: { front: 0.85, back: 0.5 },
  materials: ['timber', 'metal', 'rustSteel', 'stone', 'emissive'],
  w: 1.38, d: 0.84, h: 0.92, variants: 1,
  build: function (F) {
    /* Heavy peeled oak stump with root flare & twin forged iron shrink-hoops */
    F.lathe(-0.28, 0, 0, [[0.30, 0], [0.25, 0.14], [0.23, 0.42], [0.24, 0.62], [0, 0.62]], 0, F.col('oak'), 'wood', { nu: 16, lobes: { n: 5, amp: 0.05 } });
    for (const hy of [0.18, 0.52]) F.cyl(-0.28, hy, 0, 0.252, 0.035, 0, F.col('iron'), 'metal');
    /* Basque block-and-bick wrought-iron bloomery anvil */
    F.frustum(-0.28, 0.62, 0, 0.15, 0.11, 0.12, 0, F.col('iron'), 'metal', 4);
    F.box(-0.26, 0.74, 0, 0.34, 0.11, 0.16, 0, F.col('iron'), 'metal');
    F.rod(-0.43, 0.80, 0, -0.60, 0.81, 0, 0.045, F.col('iron'), 'metal');
    /* Glowing forged iron bar & cross-peen hammer on the anvil face + iron tongs hung on side staple */
    F.box(-0.22, 0.852, -0.02, 0.24, 0.022, 0.032, 0.18, F.col('flame'), 'glow');
    F.rod(-0.34, 0.865, 0.05, -0.14, 0.895, 0.14, 0.014, F.col('beech'), 'wood');
    F.box(-0.35, 0.852, 0.04, 0.05, 0.045, 0.09, 0.4, F.col('iron'), 'metal');
    F.rod(-0.04, 0.52, 0.14, -0.04, 0.14, 0.16, 0.012, F.col('ironScale'), 'rust');
    F.rod(-0.02, 0.52, 0.16, -0.06, 0.14, 0.14, 0.012, F.col('ironScale'), 'rust');
    /* Chiselled hollowed granite quench trough filled with dark water on +X */
    F.box(0.36, 0, 0, 0.58, 0.12, 0.72, 0, F.col('granite'), 'stone');
    for (const sx of [0.10, 0.62]) F.box(sx, 0.12, 0, 0.06, 0.32, 0.72, 0, F.col('granite'), 'stone');
    for (const sz of [-0.33, 0.33]) F.box(0.36, 0.12, sz, 0.46, 0.32, 0.06, 0, F.col('graniteDark'), 'stone');
    F.box(0.36, 0.36, 0, 0.45, 0.03, 0.59, 0, F.col('water'), 'stone');
  }
});

FURN({
  key: 'htalei_trade_iron_bloom_tally', name: 'Iziz-tribute wrought-iron tally bars, blooms and charcoal', culture: 'hill-talei', tier: 'common',
  wealth: [0.15, 0.95], type: 'stack', role: 'store', job: 'mining', setting: 'both',
  rooms: ['store', 'shop', 'smithy', 'workshop', 'barracks', 'armoury', 'antechamber'], anchor: 'floor',
  clearance: { front: 0.5 },
  materials: ['metal', 'timber', 'hide', 'wicker', 'stone', 'cloth', 'rope'],
  w: 1.32, d: 0.92, h: 0.76, variants: 1,
  build: function (F) {
    /* Heavy oak dunnage skids keeping the Empire's iron tally off damp stone */
    for (const sz of [-0.28, 0.18]) F.box(-0.16, 0, sz, 0.90, 0.07, 0.10, 0, F.col('oakDark'), 'wood');
    F.box(-0.16, 0.07, -0.05, 0.88, 0.035, 0.64, 0, F.col('chestnut'), 'wood');
    /* Pyramid of rawhide-strapped wrought-iron currency/tribute tally bars + wooden FURTXA tally plaque */
    for (let row = 0; row < 3; row++) {
      const n = 5 - row, y = 0.105 + row * 0.052;
      for (let i = 0; i < n; i++) {
        const z = -0.22 + row * 0.045 + i * 0.085;
        F.box(-0.22, y, z, 0.68, 0.046, 0.068, 0, F.col(i % 2 ? 'iron' : 'ironBloom'), 'metal');
      }
    }
    for (const sx of [-0.42, -0.02]) F.box(sx, 0.095, -0.04, 0.042, 0.175, 0.46, 0, F.col('oxhide'), 'leather');
    /* Two rough spongy Furtxa iron blooms beside the bar stack */
    F.blob(0.14, 0.18, 0.16, 0.12, 0.15, 0.4, F.col('ironBloom'), 'metal');
    F.blob(-0.04, 0.16, 0.22, 0.095, 0.12, 1.2, F.col('iron'), 'metal');
    /* Coiled wicker basket heaped with red-brown crest iron ore */
    F.lathe(0.42, 0, -0.18, [[0.16, 0], [0.21, 0.18], [0.22, 0.34], [0.19, 0.36]], 0, F.col('wicker'), 'wicker', { nu: 14 });
    F.dome(0.42, 0.30, -0.18, 0.18, 0.12, 0, F.col('oreRed'), 'stone');
    /* Two tied burlap sacks of mountain oak charcoal on +X/+Z */
    for (const [sx, sz, h0, tilt] of [[0.38, 0.20, 0.34, 0.12], [0.16, 0.26, 0.29, -0.18]]) {
      F.ell(sx, h0, sz, 0.16, h0 * 0.85, 0.15, tilt, F.col('sackingBurlap'), 'cloth');
      F.cyl(sx, h0 * 1.62, sz, 0.055, 0.035, 0, F.col('ropeHemp'), 'rope');
      F.dome(sx, h0 * 1.68, sz, 0.065, 0.05, 0, F.col('coalBed'), 'stone');
    }
    /* Carved beechwood tally tablet leaning on the front of the iron bars */
    const bc = F.css(F.col('beech')), rd = F.css(F.col('paintRed')), dk = F.css(F.col('oakDark'));
    F.box(-0.22, 0.10, 0.26, 0.34, 0.14, 0.025, 0, F.col('beech'), 'wood');
    F.decal(-0.22, 0.11, 0.275, 0.30, 0.12, 0, 'htalei-bloom-tally-tag', function (g, W, H) {
      g.fillStyle = bc; g.fillRect(0, 0, W, H);
      HTALEI_FX.taleiLine(g, 'furtxa', W * 0.5, H * 0.38, H * 0.44, rd);
      g.strokeStyle = dk; g.lineWidth = 2.5;
      for (let k = 0; k < 8; k++) { g.beginPath(); g.moveTo(12 + k * 12, H * 0.68); g.lineTo(12 + k * 12, H * 0.92); g.stroke(); }
    }, 'wood');
  }
});

FURN({
  key: 'htalei_work_cheese_press', name: 'Txabola timber-lever and granite-weight ewe-cheese press', culture: 'hill-talei', tier: 'common',
  wealth: [0.15, 0.95], type: 'workstation', job: 'dairy', setting: 'both',
  rooms: ['kitchen', 'workshop', 'store', 'cottage', 'living'], anchor: 'floor',
  clearance: { front: 0.85 },
  materials: ['timber', 'stone', 'metal', 'food', 'rope'],
  w: 1.44, d: 0.72, h: 1.22, variants: 1,
  build: function (F) {
    /* Heavy grooved chestnut press-bed on four splayed legs, draining toward +X into a coopered wooden pail */
    for (const sx of [-0.54, 0.26]) for (const sz of [-0.24, 0.24]) {
      F.box(sx, 0, sz, 0.075, 0.50, 0.075, 0, F.col('oakDark'), 'wood');
    }
    F.box(-0.14, 0.50, 0, 0.98, 0.07, 0.58, 0, F.col('chestnut'), 'wood');
    /* Carved wooden whey runnel spout projecting over a coopered beechwood whey pail (zero clay!) */
    F.box(0.40, 0.51, 0, 0.16, 0.035, 0.10, 0, F.col('oak'), 'wood');
    F.lathe(0.50, 0, 0, [[0.13, 0], [0.16, 0.16], [0.155, 0.30], [0.14, 0.30], [0.13, 0.04], [0, 0.04]], 0, F.col('beech'), 'wood', { nu: 14 });
    F.cyl(0.50, 0.08, 0, 0.162, 0.02, 0, F.col('iron'), 'metal');
    F.cyl(0.50, 0.24, 0, 0.135, 0.02, 0, F.col('cheesePaste'), 'food');
    /* Twin slotted oak standards on -X & guide frame */
    for (const sz of [-0.22, 0.22]) {
      F.box(-0.56, 0.57, sz, 0.08, 0.62, 0.08, 0, F.col('oakDark'), 'wood');
      F.box(0.14, 0.57, sz, 0.06, 0.54, 0.06, 0, F.col('oakDark'), 'wood');
    }
    F.rod(-0.56, 1.06, -0.26, -0.56, 1.06, 0.26, 0.022, F.col('iron'), 'metal');
    /* Carved beech hoop cheese-mould (gazta-ontzi) & pressing follower plunger + fresh cheese wheel beside it */
    F.lathe(-0.20, 0.57, 0, [[0.17, 0], [0.18, 0.16], [0.17, 0.18]], 0, F.col('beech'), 'wood', { nu: 16 });
    F.cyl(-0.20, 0.61, 0, 0.184, 0.018, 0, F.col('ropeHemp'), 'rope');
    F.cyl(-0.20, 0.74, 0, 0.155, 0.05, 0, F.col('oak'), 'wood');
    F.rod(-0.20, 0.79, 0, -0.20, 1.01, 0, 0.032, F.col('oakDark'), 'wood');
    F.lathe(0.14, 0.57, -0.06, [[0.10, 0], [0.11, 0.08], [0, 0.082]], 0, F.col('cheeseRind'), 'food', { nu: 14 });
    /* Long notched oak lever beam pinned at -X & suspended dressed granite counterweight stone at +X */
    F.beam(-0.62, 1.08, 0, 0.64, 0.94, 0, 0.075, 0.085, F.col('oak'), 'wood');
    F.rod(0.58, 0.93, 0, 0.58, 0.62, 0, 0.014, F.col('ropeHemp'), 'rope');
    F.cyl(0.58, 0.58, 0, 0.035, 0.04, Math.PI * 0.5, F.col('iron'), 'metal');
    F.frustum(0.58, 0.30, 0, 0.13, 0.11, 0.28, 0, F.col('granite'), 'stone', 8);
  }
});

FURN({
  key: 'htalei_common_cheese_rack', name: 'Smoky alder wall rack of aged ewe-cheese wheels', culture: 'hill-talei', tier: 'common',
  wealth: [0.10, 0.95], type: 'storage', role: 'larder', setting: 'indoor',
  rooms: ['kitchen', 'store', 'cottage', 'living', 'tavern', 'shop'], anchor: 'wall',
  clearance: { front: 0.55 },
  materials: ['timber', 'food', 'foliage', 'rope'],
  w: 1.04, d: 0.36, h: 1.32, variants: 1,
  build: function (F) {
    /* Soot-darkened alder backboard & side standards flush to z = -d/2 (-0.18), <= 1.32 m tall so tents & huts fit */
    F.box(0, 0.06, -0.155, 0.96, 1.22, 0.05, 0, F.col('alderSmoke'), 'wood');
    for (const sx of [-0.47, 0.47]) {
      F.box(sx, 0, -0.02, 0.07, 1.30, 0.32, 0, F.col('oakDark'), 'wood');
      HTALEI_FX.lauburu3D(F, sx + (sx > 0 ? 0.038 : -0.038), 1.12, 0.02, 0.055, 0.006, F.col('oakPale'), 'wood', 'x');
    }
    F.box(0, 1.26, -0.01, 1.04, 0.055, 0.34, 0, F.col('oak'), 'wood');
    /* Three slatted alder curing shelves stocked with golden-rind & smoky ash-rubbed ardi-gazta ewe-cheese wheels */
    const shelves = [0.22, 0.60, 0.96];
    for (let si = 0; si < shelves.length; si++) {
      const sy = shelves[si];
      F.box(0, sy, 0.0, 0.90, 0.038, 0.30, 0, F.col('oak'), 'wood');
      F.box(0, sy + 0.038, 0.135, 0.88, 0.024, 0.024, 0, F.col('oakDark'), 'wood');
      for (let ci = 0; ci < 3; ci++) {
        const cx = -0.28 + ci * 0.28, r = 0.105 - (ci === 1 ? 0.008 : 0), h = 0.088 + (si % 2) * 0.012;
        const rind = (si + ci) % 3 === 0 ? 'cheeseSmoky' : 'cheeseRind';
        F.lathe(cx, sy + 0.038, -0.01, [[r * 0.92, 0], [r, h * 0.5], [r * 0.92, h], [0, h + 0.004]], 0, F.col(rind), 'food', { nu: 14 });
      }
    }
    /* Coopered wooden salt tub on bottom floor rail & braided mountain herb bundle hung on side */
    F.box(0, 0, -0.02, 0.90, 0.05, 0.28, 0, F.col('oakDark'), 'wood');
    F.lathe(-0.22, 0.05, 0.0, [[0.08, 0], [0.09, 0.12], [0, 0.125]], 0, F.col('beech'), 'wood', { nu: 12 });
    F.rod(0.42, 1.24, 0.14, 0.42, 0.92, 0.14, 0.010, F.col('ropeHemp'), 'rope');
    F.cone(0.42, 0.78, 0.14, 0.055, 0.18, Math.PI, F.col('herbDry'), 'leafy');
  }
});

/* ================================================================ 5. BASQUE RURAL SPORTS (HERRI KIROLAK) */

FURN({
  key: 'htalei_sport_stones_and_log', name: 'Harrijasotzaile granite lifting-stones and competition chopping log', culture: 'hill-talei', tier: 'common',
  wealth: [0.20, 0.95], type: 'tool', setting: 'both',
  rooms: ['hall', 'tavern', 'barracks', 'guard', 'workshop', 'antechamber'], anchor: 'floor',
  clearance: { front: 0.85, back: 0.6 },
  materials: ['stone', 'timber', 'bark', 'metal', 'rope'],
  w: 1.64, d: 0.96, h: 0.86, variants: 1,
  build: function (F) {
    /* Braided hemp cushion pad under the three traditional Basque harrijasotzaile granite lifting-stones */
    F.box(-0.36, 0, 0.02, 0.84, 0.035, 0.78, 0, F.col('ropeHemp'), 'rope');
    /* 1. Zilindro zaharra — tall turned granite lifting-cylinder with twin chiselled hand-grip bands */
    F.lathe(-0.56, 0.035, -0.14, [
      [0.145, 0], [0.155, 0.16], [0.140, 0.20], [0.155, 0.24], [0.155, 0.42], [0.140, 0.46], [0.155, 0.50], [0.145, 0.64], [0, 0.66]
    ], 0, F.col('granite'), 'stone', { nu: 18 });
    /* 2. Kuboa — bevelled 150-kg granite cube with recessed side grip-notches & forged iron ring */
    F.box(-0.14, 0.035, -0.16, 0.34, 0.34, 0.34, 0.12, F.col('graniteDark'), 'stone');
    F.cyl(-0.14, 0.38, -0.16, 0.045, 0.025, Math.PI * 0.5, F.col('iron'), 'metal');
    /* 3. Arrautza — ovoid collared river-granite boulder */
    F.ell(-0.38, 0.20, 0.22, 0.17, 0.165, 0.145, 0.3, F.col('granite'), 'stone');
    F.cyl(-0.38, 0.185, 0.22, 0.152, 0.028, 0.3, F.col('iron'), 'metal');
    /* Aizkolari competition beech chopping log chocked on oak wedges with V-kerf & embedded felling axe */
    for (const sz of [-0.26, 0.26]) {
      F.box(0.24, 0, sz, 0.18, 0.10, 0.10, 0, F.col('oakDark'), 'wood');
      F.box(0.56, 0, sz, 0.18, 0.10, 0.10, 0, F.col('oakDark'), 'wood');
    }
    F.rod(0.40, 0.26, -0.42, 0.40, 0.26, 0.42, 0.21, F.col('bark'), 'bark');
    for (const sz of [-0.422, 0.422]) F.ell(0.40, 0.26, sz, 0.195, 0.195, 0.012, 0, F.col('beech'), 'wood');
    /* Pale exposed beech heartwood V-cut axe notch in the middle of the log + scattered wood chips */
    F.box(0.40, 0.34, 0.02, 0.30, 0.14, 0.20, 0, F.col('beech'), 'wood');
    F.box(0.40, 0.38, 0.02, 0.26, 0.11, 0.09, 0, F.col('oakPale'), 'wood');
    for (const [cx, cz, ry] of [[0.14, 0.34, 0.4], [0.64, 0.18, -0.5], [0.58, -0.28, 0.9]]) {
      F.box(cx, 0.01, cz, 0.08, 0.018, 0.045, ry, F.col('oakPale'), 'wood');
    }
    /* Competition Basque felling axe bitten into the V-kerf, ash haft rising to h = 0.85 m */
    F.beam(0.39, 0.43, 0.01, 0.44, 0.52, -0.02, 0.032, 0.15, F.col('iron'), 'metal');
    F.rod(0.43, 0.50, -0.01, 0.66, 0.85, 0.16, 0.020, F.col('beech'), 'wood');
  }
});
