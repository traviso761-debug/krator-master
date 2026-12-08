// ================================================================= FORBIDDEN CITY — the plan as records  [G data]
// The Forbidden City at the centre of Fulcrum, the Eternal State's capital (the owner, 2026-12-08: a fork of the Star
// Arcology, six-pointed stars and hexagons forming courts for the functions of the State and the Heirs' affairs, lived
// in for over a thousand years). The Sanctum (kits/ancients/targets/sanctum, its plan read in place) stands at its
// heart; this is the walled court city at its foot. Plain records keyed by stable ids, a pure function of (seed, edits).
//
// THE FRAME. x east, z south, y up, metres; th from +x toward +z, as the Sanctum's (its front gate is south, th = 90).
// The precinct is a HEXAGRAM of module A = 520 m: its six valleys stand out from the Sanctum's six corners (th = 60k,
// under the Six Ministries), its six points lie on the Sanctum's six gate axes (th = 30 + 60k). A hexagram is twelve
// equilateral triangles of side A: six make the inner hexagon (the Sanctum, its moat and the ring avenue), six are the
// POINTS. Each point is cut the same way: the regular hexagon inscribed in it (side A/3) is the GREAT COURT; the two
// corner triangles at its foot are the BUREAU YARDS of the two ministries on the valleys beside it; the corner triangle
// at its tip, cut off square for the gate, is the BARBICAN. Point k is laid out in its own frame (lx across, lz out
// along its axis; FC.W(k, lx, lz) -> world) and written to the plan in world metres.
//
//   FC.DIM, FC.PROGRAMME, FC.BUREAUS, FC.ISLANDS    the measures and the programme (which court serves what)
//   FC.sanctum()                    what this plan reads off the Sanctum's own records (gate axes, ministries, podium)
//   FC.SPECS(seed) / FC.plan({seed, edits})    the star specs; the whole plan
//   FC.groundH / FC.waterH / FC.recordAt / FC.portals / FC.offset
(function () {
  'use strict';
  var PI = Math.PI, r3 = SA.r3, C30 = Math.cos(PI / 6), T30 = Math.tan(PI / 6);
  var A = 520, PY = 4;
  var CODES = ['se', 's', 'sw', 'nw', 'n', 'ne'];

/* ==== measures and the frame (FC.DIM, FC.W, FC.sanctum) ==== */
  FC.DIM = {
    A: A, APO: A * C30, HEX_R: A / 3, HEX_APO: A / 3 * C30, HEX_C: A * C30 + A / 3 * C30, TIP: A * Math.sqrt(3), GATE_R: 850,
    Y: { ground: 0, plat: PY, moatOut: 1.2, dike: 2.0, moatIn: 2.6, moatInBed: 1.0 },
    WALL: { e0: { h: 12, t: 7 }, e1: { h: 10, t: 8 }, e2: { h: 12, t: 7 }, e3: { h: 13, t: 7 }, e4: { h: 12, t: 6 } },
    YARD_WALL: { h: 6, t: 2.4, door: 5 },
    MOAT_IN: { a0: 362, a1: 418 }, MOAT_OUT: { berm: 10, w: 36, dike: 10, skirt: 6 },
    ISLAND: { r: 450, R: 25 },
    RANGE: { depth: 12, h: 8.6, storeys: 2, inset: 18 },
    GATE: {
      outer: { w: 45, wall: 16, rise: 13, d: 16, archW: 12, archH: 15 },
      court: { w: 34, wall: 12, rise: 9, d: 14, archW: 10, archH: 12 },
      inner: { w: 30, wall: 11, rise: 8, d: 13, archW: 9, archH: 11 }
    },
    FLAT_R: 1500
  };

  FC.axis = function (k) { return PI / 6 + k * PI / 3; };
  // point k's frame to the world: lz out along the axis, lx across it (toward the valley at th - 30, ministry k)
  FC.W = function (k, lx, lz) {
    var th = FC.axis(k), c = Math.cos(th), s = Math.sin(th);
    return [r3(lz * c + lx * s), r3(lz * s - lx * c)];
  };
  FC.hexPts = function (cx, cz, R, a0) {
    var p = [];
    for (var i = 0; i < 6; i++) p.push([r3(cx + R * Math.cos(a0 + i * PI / 3)), r3(cz + R * Math.sin(a0 + i * PI / 3))]);
    return p;
  };
  // a simple polygon moved out by d (mitred), either winding
  FC.offset = function (pts, d) {
    var n = pts.length, out = [];
    for (var i = 0; i < n; i++) {
      var n1 = SA.edgeOut(pts, (i + n - 1) % n), n2 = SA.edgeOut(pts, i), k = 1 + n1[0] * n2[0] + n1[1] * n2[1];
      out.push([r3(pts[i][0] + d * (n1[0] + n2[0]) / k), r3(pts[i][1] + d * (n1[1] + n2[1]) / k)]);
    }
    return out;
  };

  // What is read off the Sanctum's own plan (never retyped): its gate axes, its ministries and its podium
  FC.sanctum = function () {
    if (typeof SANCTUM === 'undefined') throw new Error('FC: the Sanctum plan (kits/ancients/targets/sanctum/8ar0-sanctum-plan.js) is not loaded');
    var D = SANCTUM.DIM, g = [], m = [];
    for (var k = 0; k < 6; k++) {
      g.push({ id: 'sanctum.gate.' + k, th: SANCTUM.FACE_P(k), r: r3(D.RP * C30), front: k === 1 });
      m.push({ id: 'sanctum.ministry.' + k, th: k * PI / 3, r: D.MIN.r, office: SANCTUM.MINISTRIES[k], name: 'The Ministry of ' + SANCTUM.MINISTRIES[k] });
    }
    return { id: 'sanctum', RP: D.RP, YP: D.YP, apothem: r3(D.RP * C30), top: D.YS1 + D.TOWER.h + D.TOWER.roof, gates: g, ministries: m };
  };

  // ------------------------------------------------------------------------------------------- the programme
  // Six courts, one a point: three of the State, three of the Heirs' affairs, alternating round the star. side: whose
  // court it is. rank: its depth from the city by the doors a subject may use (FC.reach measures it). hall: the star
  // at its centre. more: the lesser stars, at [lx, dz] from the court's centre. range: the six ranges round the court
  // (sides 0..5: 0 and 4 back onto the bureau yards, 1 and 3 stand against the outer wall, 2 holds the court gate, 5 the
  // inner gate), with the sides rebuilt in another stratum. Every name and date below is PROPOSED unless LORE.md has it.
/* ==== the programme (FC.PROGRAMME, FC.BUREAUS, FC.ISLANDS, FC.FUNCTIONS) ==== */
  FC.PROGRAMME = [
    { code: 'se', court: 'The Court of the Household', fn: 'household', side: 'heirs', rank: 2, wall: 'e2',
      what: 'the Household Department, "a town under the court": kitchens, stores, wash houses, the bondservants, the physicians, the dynamos',
      gates: { outer: ['The Provision Gate', 'e3', 12, 12], court: ['The Tally Gate', 'e3'], inner: ['The Stewards Gate', 'e2'] }, traffic: 'both',
      hall: { key: 'hall', name: 'The Stewards Hall', fn: 'household', era: 'e3', R: 46, levels: 3 },
      more: [
        { key: 'kitchens', name: 'The Old Kitchens', fn: 'kitchens', era: 'e1', R: 24, levels: 2, at: [98, 0] },
        { key: 'stores', name: 'The Jar Stores', fn: 'stores', era: 'e2', R: 24, levels: 2, at: [49, 84.87] },
        { key: 'bond', name: 'The Bondservants Hall', fn: 'bondservants', era: 'e3', R: 26, levels: 2, at: [-49, 84.87] },
        { key: 'wash', name: 'The Wash Houses', fn: 'laundry', era: 'e3', R: 22, levels: 1, at: [-98, 0] },
        { key: 'physic', name: 'The Physicians House', fn: 'physic', era: 'e4', R: 24, levels: 2, at: [-49, -84.87] },
        { key: 'dynamo', name: 'The Dynamo House', fn: 'power', era: 'e4', R: 22, levels: 1, at: [49, -84.87] }
      ],
      range: { name: 'Household range', use: 'household', era: 'e3', sides: { 1: 'e1', 3: 'e4' } } },
    { code: 's', court: 'The Court of Petitions', fn: 'petition', side: 'state', rank: 2, wall: 'e2',
      what: 'the front of the State: the empty court ("emptiness is the display"), the Hall of Supreme Accord on its terrace, the Halls of Petition where the heads answer',
      gates: { outer: ['The Gate of Petitions', 'e3', 14, 18], court: ['The Gate of Proxies', 'e2'], inner: ['The Gate of the Closed Eye', 'e2'] }, traffic: 'both',
      hall: { key: 'hall', name: 'The Hall of Supreme Accord', fn: 'audience', era: 'e2', roof: 'gilt', R: 84, levels: 3, terrace: [112, 106, 100] },
      more: [
        { key: 'head', name: 'The Answering Head', fn: 'oracle', era: 'e2', R: 9, levels: 1, at: [136, 0] },
        { key: 'tube', name: 'The Tube Station of Petitions', fn: 'tube', era: 'e4', R: 9, levels: 1, at: [-136, 0] }
      ],
      range: { name: 'Hall of Petition', use: 'office', fn: 'petition', era: 'e2', sides: { 2: 'e3', 5: 'e3' } } },
    { code: 'sw', court: 'The Court of the Brush', fn: 'examination', side: 'state', rank: 2, wall: 'e2',
      what: 'the paper State: the Examination Hall in its ring of cells, the archive ranges, the printing house, the exchange of the pneumatic tubes',
      gates: { outer: ['The Gate of Candidates', 'e3', 10, 14], court: ['The Gate of the Brush', 'e3'], inner: ['The Gate of Seals', 'e2'] }, traffic: 'both',
      hall: { key: 'hall', name: 'The Examination Hall', fn: 'examination', era: 'e3', R: 62, levels: 2, ratio: 0.8 },
      more: [
        { key: 'print', name: 'The Printing House', fn: 'printing', era: 'e3', R: 10, levels: 1, at: [134, 0] },
        { key: 'tube', name: 'The Tube Exchange', fn: 'records', era: 'e4', R: 10, levels: 2, at: [-134, 0] }
      ],
      cells: { name: 'Examination cells', apothem: 104, depth: 8, h: 4.3, era: 'e3' },
      range: { name: 'Archive range', use: 'archive', era: 'e3', sides: { 3: 'e4' } } },
    { code: 'nw', court: 'The Court of Wardens', fn: 'censorate', side: 'state', rank: 2, wall: 'e1',
      what: 'the watch on the State: the Censorate in its blind keep, the Sanctum Wardens barracks and armoury, the Quiet House, the listening arches',
      gates: { outer: ['The Wardens Gate', 'e1', 8, 11], court: ['The Iron Gate', 'e1'], inner: ['The Gate of Dossiers', 'e2'] }, traffic: 'both',
      hall: { key: 'hall', name: 'The Keep of the Censorate', fn: 'censorate', era: 'e1', R: 58, levels: 2, blind: true },
      more: [
        { key: 'armoury', name: 'The Armoury', fn: 'armoury', era: 'e2', R: 18, levels: 1, at: [122, 0] },
        { key: 'quiet', name: 'The Quiet House', fn: 'gaol', era: 'e3', R: 18, levels: 1, at: [-122, 0], blind: true }
      ],
      masts: [[-62, 112], [62, 112]],
      range: { name: 'Wardens barracks', use: 'guard', era: 'e1', sides: { 0: 'e2', 5: 'e2' } } },
    { code: 'n', court: 'The Court of Ancestors', fn: 'ancestors', side: 'heirs', rank: 4, wall: 'e1',
      what: 'the Heirs and their dead: the Old Gallery of heads (the oldest thing the Heirs built), the Withdrawal House with no door out, the carvers, the veiled; the dead leave by this gate and no one enters by it',
      gates: { outer: ['The Gate of Last Light', 'e1', 6, 10], court: ['The Gate of Withdrawal', 'e1'], inner: ['The Gate of Ancestors', 'e1'] }, traffic: 'out',
      hall: { key: 'hall', name: 'The Old Gallery', fn: 'ancestors', era: 'e1', R: 64, levels: 2, at: [0, -36] },
      more: [
        { key: 'withdrawal', name: 'The Withdrawal House', fn: 'withdrawal', era: 'e2', R: 28, levels: 2, at: [0, 92], blind: true },
        { key: 'carvers', name: 'The Carvers Lodge', fn: 'carving', era: 'e3', R: 14, levels: 1, at: [128, 0] },
        { key: 'veiled', name: 'The House of the Veiled', fn: 'veiled', era: 'e2', R: 14, levels: 1, at: [-128, 0], blind: true }
      ],
      colossus: [84, 88],
      range: { name: 'Gallery of heads', use: 'shrine', era: 'e1', sides: { 1: 'e2', 3: 'e2' } } },
    { code: 'ne', court: 'The Court of the Call', fn: 'call', side: 'heirs', rank: 2, wall: 'e1',
      what: 'the caste and the machines: a kept Ancient star where the systems still listen to the blood, the Clock, the relic hall, the Restorers ranges and their quarantine',
      gates: { outer: ['The Gate of the Valley', 'e0', 12, 17], court: ['The Clock Gate', 'e0'], inner: ['The Gate of the Call', 'e2'] }, traffic: 'both',
      hall: { key: 'hall', name: 'The Star of the Call', fn: 'call', era: 'e0', R: 72, levels: 3 },
      more: [
        { key: 'relic', name: 'The Relic Hall', fn: 'relics', era: 'e3', R: 20, levels: 2, at: [124, 0] },
        { key: 'quarantine', name: 'The Quarantine House', fn: 'quarantine', era: 'e4', R: 20, levels: 2, at: [-124, 0] }
      ],
      clock: true,
      range: { name: 'Restorers range', use: 'works', era: 'e3', sides: {} } }
  ];

  // The Six Ministries stand over the valleys (the Sanctum's corners). Each keeps two bureau yards at its foot, one in
  // the point on either hand, and the bureau takes its work from the court it stands beside. [name, era, fn] by point.
  FC.BUREAUS = [
    { office: 'Works', a: ['The Bureau of Stores and Repairs', 'e3', 'works'], b: ['The Office of the Relic Censors', 'e3', 'relic-censors'] },
    { office: 'Revenue', a: ['The Census and Land Register', 'e3', 'census'], b: ['The Granary Tally and Canal Intendancy', 'e2', 'revenue'] },
    { office: 'Rites', a: ['The Bureau of Examinations', 'e3', 'rites'], b: ['The Bureau of Audience and Protocol', 'e2', 'protocol'] },
    { office: 'Justice', a: ['The New Dossier House', 'e4', 'dossiers'], b: ['The Bureau of the Code and of Measures', 'e3', 'law'] },
    { office: 'War', a: ['The Guard of the Spirit Way', 'e1', 'guard'], b: ['The Levy and Armoury Bureau', 'e2', 'levy'] },
    { office: 'Offices', a: ['The Bureau of Charters and Seals', 'e3', 'charters'], b: ['The Registry of Lineages', 'e2', 'lineages'] }
  ];
  // a: in the point of the same index (the ministry on its th - 30 valley); b: in the point before it

  // Six islands in the inner moat, one under each ministry's corner: the Heirs' own affairs, reached from the Sanctum
  // only, by no door a subject may use.
  FC.ISLANDS = [
    { fn: 'furrow', name: 'The Island of the First Furrow', era: 'e1', metal: 'bronze', what: 'the yearly first furrow (palace/BLUEPRINT.md): a field the size of a room, ploughed once a year by an Heir' },
    { fn: 'lineage', name: 'The Island of the Four Metals', era: 'e2', roof: 'gilt', metal: 'gold', what: 'the four lineages (gold, silver, bronze, gunmetal) meet here to settle descent and betrothal; no subject marries in' },
    { fn: 'regalia', name: 'The Island of the Mask', era: 'e2', metal: 'silver', what: 'the regalia: the white proxy masks, the haloes of ancestor discs, the visors in their cases' },
    { fn: 'abstinence', name: 'The Island of Abstinence', era: 'e3', metal: 'gunmetal', what: 'the retreat kept before the Call, and by elders "in retreat"' },
    { fn: 'tutors', name: 'The Island of the Tutors', era: 'e4', metal: 'bronze', what: 'where the young Heirs are taught the forbidden letters; burnt and rebuilt in the latter days' },
    { fn: 'names', name: 'The Island of Names', era: 'e1', metal: 'gunmetal', what: 'the roll of every Heir born, and the names struck from it' }
  ];

  // Every function the precinct must house, once (43-fc-audit.js): the State's and the Heirs'.
  FC.FUNCTIONS = {
    state: ['petition', 'audience', 'oracle', 'examination', 'records', 'printing', 'tube', 'censorate', 'armoury', 'gaol',
      'works', 'relic-censors', 'census', 'revenue', 'rites', 'protocol', 'dossiers', 'law', 'guard', 'levy', 'charters', 'lineages'],
    heirs: ['household', 'kitchens', 'stores', 'bondservants', 'laundry', 'physic', 'power', 'ancestors', 'withdrawal', 'carving', 'veiled',
      'call', 'relics', 'quarantine', 'clock', 'furrow', 'lineage', 'regalia', 'abstinence', 'tutors', 'names']
  };
  // what a deck is used as, by the function it serves (the sizing reads it)
  var USE = {
    audience: 'ceremony', oracle: 'ceremony', petition: 'ceremony', household: 'household', kitchens: 'works', stores: 'store', bondservants: 'household',
    laundry: 'works', physic: 'office', power: 'works', examination: 'office', records: 'archive', printing: 'works', tube: 'works', censorate: 'office',
    armoury: 'store', gaol: 'guard', ancestors: 'shrine', withdrawal: 'shrine', carving: 'works', veiled: 'shrine', call: 'shrine', relics: 'archive',
    quarantine: 'household', lodge: 'guard', furrow: 'ceremony', lineage: 'ceremony', regalia: 'store', abstinence: 'shrine', tutors: 'office', names: 'archive'
  };
  FC.useOf = function (fn) { return USE[fn] || 'office'; };
  // a court's keepers stand in the pose of its office (the cast statues' poses: kits/eternian/src/43b-et-statue-cast.js)
  FC.STATUE_POSE = { petition: 'offer', household: 'bless', examination: 'tablet', censorate: 'cross', ancestors: 'pray', call: 'orans' };
  FC.STATUE_POSES = ['bless', 'cross', 'fold', 'heart', 'offer', 'orans', 'pray', 'stand', 'tablet'];

  function tier(R, ratio, wall, ring, extra) { return Object.assign({ R: R, ratio: ratio, wall: wall, ring: ring || null }, extra || {}); }
  // a star hall of `levels` tiers in a stratum's proportions (FC.ERA[era].form)
/* ==== the star specs (FC.hallTiers, FC.SPECS) ==== */
  FC.hallTiers = function (era, R, levels, ratio) {
    var E = FC.ERA[era].form, t = [], r = R, q = ratio == null ? E.ratio : ratio;
    for (var i = 0; i < levels; i++) {
      var wall = r3(Math.max(4.3, Math.min(13, r * E.wall + 3)));
      if (i === levels - 1) t.push(tier(r3(r), q, wall, null, { crown: r3(Math.max(4, r * E.crown)) }));
      else { t.push(tier(r3(r), q, wall, { s: E.s, rise: r3(Math.max(3.5, r * E.rise)) })); r = r * E.s - 6; }
    }
    return t;
  };

  FC.SPECS = function (seed) {
    var s = seed == null ? 1206 : (seed | 0), D = FC.DIM, specs = [];
    function add(id, name, kind, k, lx, lz, d, base) {
      var w = FC.W(k, lx, lz), use = FC.useOf(d.fn), tiers = FC.hallTiers(d.era, d.R, d.levels, d.ratio), E = FC.ERA[d.era].form;
      specs.push({
        id: id, name: name, kind: kind, cx: w[0], cz: w[1], n: 6, rot: FC.axis(k) + PI / 6, base: base == null ? D.Y.plat : base,
        uses: tiers.map(function () { return [use]; }), tiers: tiers,
        spire: r3(Math.max(2.5, tiers[tiers.length - 1].R * E.spire + 3 * KRAND.unit(KRAND.hash(s, 31, specs.length)))),
        era: d.era, roof: d.roof || null, fn: d.fn, point: k, blind: !!d.blind, state: d.state || 'standing', local: [r3(lx), r3(lz)]
      });
    }
    FC.PROGRAMME.forEach(function (pg, k) {
      var h = pg.hall, at = h.at || [0, 0], base = D.Y.plat + (h.terrace ? h.terrace.length * 1.6 : 0);
      add('fc.' + pg.code + '.hall', h.name, 'hall', k, at[0], D.HEX_C + at[1], h, base);
      pg.more.forEach(function (m) { add('fc.' + pg.code + '.' + m.key, m.name, 'house', k, m.at[0], D.HEX_C + m.at[1], m); });
      // the two bureau yards: a = the ministry on this point's th - 30 valley (index k), b = the one on its th + 30 valley
      [[1, k, 'a'], [-1, (k + 1) % 6, 'b']].forEach(function (q) {
        var M = FC.BUREAUS[q[1]], b = M[q[2]];
        add('fc.' + pg.code + '.bureau.' + M.office.toLowerCase(), b[0], 'bureau', k, q[0] * D.HEX_R, D.APO + D.HEX_APO / 3,
          { era: b[1], fn: b[2], R: 36, levels: b[1] === 'e4' ? 1 : 2, roof: b[1] === 'e3' ? 'celadon' : null, state: b[1] === 'e4' ? 'building' : 'standing' });
      });
      // the gate lodges in the barbican (none at the Gate of Last Light: no one waits there)
      if (pg.traffic !== 'out') [1, -1].forEach(function (sd) {
        add('fc.' + pg.code + '.lodge.' + (sd > 0 ? 'a' : 'b'), pg.gates.outer[0].replace(/^The /, '') + ' lodge', 'lodge', k, sd * 31, 797,
          { era: pg.gates.outer[1], fn: 'lodge', R: 11, levels: 1 });
      });
    });
    FC.ISLANDS.forEach(function (is, j) {
      var th = j * PI / 3, x = D.ISLAND.r * Math.cos(th), z = D.ISLAND.r * Math.sin(th), use = FC.useOf(is.fn);
      var tiers = FC.hallTiers(is.era, 10, 1), E = FC.ERA[is.era].form;
      specs.push({ id: 'fc.island.' + is.fn + '.pavilion', name: is.name.replace('The Island', 'The Pavilion'), kind: 'pavilion', cx: r3(x), cz: r3(z), n: 6, rot: th,
        base: D.Y.plat + 0.6, uses: [[use]], tiers: tiers, spire: r3(3 + 10 * E.spire), era: is.era, roof: is.roof || null, fn: is.fn, point: null, blind: false, state: 'standing', local: null });
    });
    return specs;
  };

/* ==== the plan (FC.plan) ==== */
  FC.plan = function (opts) {
    var o = opts || {}, seed = o.seed == null ? 1206 : (o.seed | 0), D = FC.DIM, S = FC.sanctum(), Y = D.Y;
    var specs = FC.SPECS(seed), editRes = SA.applyEdits(specs, o.edits);
    var stars = specs.map(function (sp) {
      var st = SA.expand(sp);
      ['era', 'roof', 'fn', 'point', 'blind', 'state', 'local'].forEach(function (f) { st[f] = sp[f]; });
      st.style = FC.styleOf(st);
      return st;
    });
    var half = r3((D.TIP - D.GATE_R) * T30);
    var P = {
      id: 'fc', name: 'The Forbidden City of Fulcrum', seed: seed, culture: 'eternian', state: 'inhabited', edits: editRes, sanctum: S,
      stars: stars, points: [], ranges: [], gates: [], walls: [], turrets: [], bridges: [], islands: [], heads: [], statues: [], trees: [], lamps: [], masts: [],
      terraces: [], stairs: [], scaffolds: [], fields: [], floors: [], nodes: [], links: []
    };
    // 1. the outline: valley k, then point k's two gate corners, round through the south
    P.outline = [];
    for (var k = 0; k < 6; k++) {
      P.outline.push([r3(A * Math.cos(k * PI / 3)), r3(A * Math.sin(k * PI / 3))]);
      P.outline.push(FC.W(k, half, D.GATE_R));
      P.outline.push(FC.W(k, -half, D.GATE_R));
    }
    var MO = D.MOAT_OUT;
    P.berm = FC.offset(P.outline, MO.berm);
    P.moat = FC.offset(P.outline, MO.berm + MO.w);
    P.dike = FC.offset(P.outline, MO.berm + MO.w + MO.dike);
    P.skirt = FC.offset(P.outline, MO.berm + MO.w + MO.dike + MO.skirt);
    P.inner = { apron: FC.hexPts(0, 0, D.MOAT_IN.a0 / C30, 0), bank: FC.hexPts(0, 0, D.MOAT_IN.a1 / C30, 0), hex: FC.hexPts(0, 0, A, 0) };
    P.waters = [
      { id: 'fc.moat.inner', name: 'The Mirror Moat', level: Y.moatIn, outer: P.inner.bank, hole: P.inner.apron },
      { id: 'fc.moat.outer', name: 'The Outer Moat', level: Y.moatOut, outer: P.moat, hole: P.berm }
    ];

    function gate(id, name, kind, k, lz, era, face, extra) {
      var G = D.GATE[kind], w = FC.W(k, 0, lz);
      var g = Object.assign({ id: id, name: name, kind: kind, point: k, x: w[0], z: w[1], th: FC.axis(k) + (face < 0 ? PI : 0), y0: Y.plat,
        w: G.w, wall: G.wall, rise: G.rise, d: G.d, archW: G.archW, archH: G.archH, era: era, style: FC.styleOf({ era: era }), lz: lz }, extra || {});
      P.gates.push(g);
      return g;
    }
    function range(id, name, a, b, c, d) {
      // a range along the line a -> b, its back on the line (moved in by d.off), its depth toward c (the court's centre)
      var dx = b[0] - a[0], dz = b[1] - a[1], L = Math.hypot(dx, dz), ux = dx / L, uz = dz / L, nx = -uz, nz = ux;
      if ((c[0] - a[0]) * nx + (c[1] - a[1]) * nz < 0) { nx = -nx; nz = -nz; }
      var off = d.off == null ? 0 : d.off, t0 = d.t0, t1 = d.t1, dep = d.depth;
      var p = function (t, e) { return [r3(a[0] + ux * t + nx * (off + e)), r3(a[1] + uz * t + nz * (off + e))]; };
      var R = { id: id, name: name, rect: [p(t0, 0), p(t1, 0), p(t1, dep), p(t0, dep)], len: r3(t1 - t0), depth: dep, h: d.h, storeys: d.storeys,
        era: d.era, style: FC.styleOf({ era: d.era }), use: d.use, fn: d.fn || null, point: d.point, n: [r3(nx), r3(nz)], y0: Y.plat };
      P.ranges.push(R);
      return R;
    }

    FC.PROGRAMME.forEach(function (pg, k) {
      var code = pg.code, W = function (lx, lz) { return FC.W(k, lx, lz); };
      var cc = W(0, D.HEX_C), hx = D.HEX_R, ha = D.HEX_APO, RG = D.RANGE;
      // the great court's hexagon, sides 0..5 as the programme counts them
      var hex = [W(hx / 2, D.APO), W(hx, D.HEX_C), W(hx / 2, D.HEX_C + ha), W(-hx / 2, D.HEX_C + ha), W(-hx, D.HEX_C), W(-hx / 2, D.APO)];
      var wallD = D.WALL[pg.wall];
      var pt = {
        id: 'fc.' + code, k: k, code: code, th: FC.axis(k), name: pg.court, fn: pg.fn, side: pg.side, rank: pg.rank, what: pg.what, traffic: pg.traffic,
        court: { id: 'fc.' + code + '.court', name: pg.court, pts: hex, c: cc, R: r3(hx), fn: pg.fn },
        barbican: { id: 'fc.' + code + '.barbican', name: pg.gates.outer[0].replace(/^The /, '') + ' barbican', pts: [W(hx / 2, D.HEX_C + ha), W(half, D.GATE_R), W(-half, D.GATE_R), W(-hx / 2, D.HEX_C + ha)] },
        yards: []
      };
      [[1, k, 'a'], [-1, (k + 1) % 6, 'b']].forEach(function (q) {
        var M = FC.BUREAUS[q[1]], b = M[q[2]], sd = q[0];
        pt.yards.push({ id: 'fc.' + code + '.yard.' + M.office.toLowerCase(), name: b[0] + ' yard', ministry: q[1], office: M.office, fn: b[2], era: b[1],
          pts: [W(sd * A / 2, D.APO), W(sd * hx / 2, D.APO), W(sd * hx, D.HEX_C)], c: W(sd * hx, D.APO + ha / 3), star: 'fc.' + code + '.bureau.' + M.office.toLowerCase() });
        // the yard's wall on the ring avenue, a door in its middle
        P.walls.push({ id: 'fc.' + code + '.yardwall.' + q[2], name: b[0] + ' yard wall', kind: 'yard', a: W(sd * A / 2, D.APO), b: W(sd * hx / 2, D.APO),
          h: D.YARD_WALL.h, t: D.YARD_WALL.t, door: D.YARD_WALL.door, era: b[1] === 'e4' ? 'e3' : b[1], point: k });
        // the outer wall on this flank, valley to gate corner
        P.walls.push({ id: 'fc.' + code + '.wall.' + q[2], name: pg.court.replace(/^The /, '') + ' wall', kind: 'outer', a: W(sd * A / 2, D.APO), b: W(sd * half, D.GATE_R),
          h: wallD.h, t: wallD.t, door: 0, era: pg.wall, point: k });
        P.turrets.push({ id: 'fc.' + code + '.turret.' + q[2], name: pg.gates.outer[0].replace(/^The /, '') + ' tower', x: W(sd * half, D.GATE_R)[0], z: W(sd * half, D.GATE_R)[1], r: 6.5, h: wallD.h + 9, era: pg.gates.outer[1], point: k });
      });
      P.points.push(pt);

      // gates: the outer gate at the cut tip, the court gate between barbican and court, the inner gate onto the ring avenue
      var go = pg.gates.outer;
      gate('fc.' + code + '.gate', go[0], 'outer', k, D.GATE_R, go[1], 1, { archW: go[2], archH: go[3], traffic: pg.traffic });
      gate('fc.' + code + '.courtgate', pg.gates.court[0], 'court', k, D.HEX_C + ha, pg.gates.court[1], 1, pg.clock ? { clock: true, fn: 'clock' } : null);
      gate('fc.' + code + '.innergate', pg.gates.inner[0], 'inner', k, D.APO, pg.gates.inner[1], -1);

      // the six ranges round the court; sides 2 and 5 are split by their gate, 1 and 3 stand against the outer wall
      for (var s = 0; s < 6; s++) {
        var a = hex[s], b = hex[(s + 1) % 6], L = Math.hypot(b[0] - a[0], b[1] - a[1]);
        var era = pg.range.sides[s] || pg.range.era, base = { depth: RG.depth, h: RG.h, storeys: RG.storeys, era: era, use: pg.range.use, fn: pg.range.fn, point: k,
          off: (s === 1 || s === 3) ? wallD.t / 2 + 0.3 + (pg.wall === 'e1' ? 1.2 : 0) : 0 };     // clear of a Founding wall's battered foot
        var gw = s === 2 ? D.GATE.court.w : (s === 5 ? D.GATE.inner.w : 0);
        if (gw) {
          range('fc.' + code + '.range.' + s + 'a', pg.range.name + ' ' + (s + 1) + ' west', a, b, cc, Object.assign({ t0: RG.inset, t1: L / 2 - gw / 2 - 1 }, base));
          range('fc.' + code + '.range.' + s + 'b', pg.range.name + ' ' + (s + 1) + ' east', a, b, cc, Object.assign({ t0: L / 2 + gw / 2 + 1, t1: L - RG.inset }, base));
        } else range('fc.' + code + '.range.' + s, pg.range.name + ' ' + (s + 1), a, b, cc, Object.assign({ t0: RG.inset, t1: L - RG.inset }, base));
      }
      // the Examination Hall's ring of cells: six low ranges on a hexagon inside the court
      if (pg.cells) {
        var ch = FC.hexPts(0, 0, (pg.cells.apothem + pg.cells.depth) / C30, 0).map(function (q) { return W(q[0], D.HEX_C + q[1]); });
        for (var cs = 0; cs < 6; cs++) {
          var ca = ch[cs], cb = ch[(cs + 1) % 6], cl = Math.hypot(cb[0] - ca[0], cb[1] - ca[1]);
          range('fc.' + code + '.cells.' + cs, pg.cells.name + ' ' + (cs + 1), ca, cb, cc,
            { t0: 20, t1: cl - 20, depth: pg.cells.depth, h: pg.cells.h, storeys: 1, era: pg.cells.era, use: 'office', point: k, off: 0 });
        }
      }
      // the hall's stepped terrace: hexagons set as the court's is, a corner under each point of the star, a stair on the axis
      // up each step, on the gate's side and on the Sanctum's
      if (pg.hall.terrace) pg.hall.terrace.forEach(function (R, i) {
        P.terraces.push({ id: 'fc.' + code + '.terrace.' + i, name: pg.hall.name + ' terrace ' + (i + 1), pts: FC.hexPts(cc[0], cc[1], R, FC.axis(k) + PI / 6), c: cc, R: R,
          y0: r3(Y.plat + i * 1.6), y1: r3(Y.plat + (i + 1) * 1.6), point: k, era: pg.hall.era });
        var ap = R * C30, run = i === 0 ? 5.2 : (pg.hall.terrace[i - 1] - R) * C30;
        [1, -1].forEach(function (sd) {
          var a = W(0, D.HEX_C + sd * (ap + run)), b = W(0, D.HEX_C + sd * ap);
          P.stairs.push({ id: 'fc.' + code + '.terrace.' + i + '.stair.' + (sd > 0 ? 'out' : 'in'), name: pg.hall.name + ' stair', a: [a[0], a[1], r3(Y.plat + i * 1.6)], b: [b[0], b[1], r3(Y.plat + (i + 1) * 1.6)], w: 18, point: k });
        });
      });
      // the hall's keepers: four robed statues (the Eternian kit's cast statues, kits/eternian/heads/HEADS.md), a pair
      // either side of the axis before the hall on the gate's side and a pair on the Sanctum's, in the pose of the
      // court's office; never striding, never armed, the eyes closed (the carved are the dead)
      {
        var hs = null;
        stars.forEach(function (q) { if (q.id === 'fc.' + code + '.hall') hs = q; });
        var hz = hs && hs.local ? hs.local[1] : D.HEX_C, hR = hs ? hs.tiers[0].R : pg.hall.R;
        var reach = pg.hall.terrace ? Math.max(hR + 9, pg.hall.terrace[0] * C30 + 5.2 + 7) : hR + 9, pose = FC.STATUE_POSE[pg.fn] || 'stand';
        [1, -1].forEach(function (io) {
          [1, -1].forEach(function (sd) {
            var w = W(sd * 15, hz + io * reach), th = FC.axis(k), sid = 'fc.' + code + '.keeper.' + (io > 0 ? 'out' : 'in') + '.' + (sd > 0 ? 'a' : 'b');
            P.statues.push({ id: sid, at: [w[0], Y.plat, w[1]], face: [r3(io * Math.cos(th)), r3(io * Math.sin(th))], h: io > 0 ? 7.5 : 6, plinth: 1.8,
              pose: io > 0 ? pose : 'stand', sex: sd > 0 ? 'm' : 'w', metal: io > 0 ? (pg.side === 'heirs' ? 'gold' : 'bronze') : 'silver', eyes: 'closed',
              seed: KRAND.hash(seed, 47, k, (io > 0 ? 2 : 0) + (sd > 0 ? 1 : 0)), where: 'court', point: k });
          });
        });
      }
      if (pg.masts) {
        var m0 = W(pg.masts[0][0], D.HEX_C + pg.masts[0][1]), m1 = W(pg.masts[1][0], D.HEX_C + pg.masts[1][1]);
        P.masts.push({ id: 'fc.' + code + '.arches', name: 'The Listening Arches', a: m0, b: m1, h: 30, y0: Y.plat, era: 'e4', fn: 'censorate', point: k });
      }
      // bridges: the inner one over the Mirror Moat to the Sanctum's gate, the causeway over the outer moat
      var bw = code === 's' ? 26 : (code === 'n' ? 8 : 12), cw = code === 's' ? 22 : (code === 'n' ? 6 : 12);
      P.bridges.push({ id: 'fc.' + code + '.bridge', name: pg.court.replace('The Court', 'The Bridge'), kind: 'inner', a: W(0, D.MOAT_IN.a0 - 1), b: W(0, D.MOAT_IN.a1 + 1), w: bw, y0: Y.plat, y1: Y.plat, point: k,
        to: S.gates[k].id });
      P.bridges.push({ id: 'fc.' + code + '.causeway', name: go[0].replace('The Gate', 'The Causeway'), kind: 'outer', a: W(0, D.GATE_R + D.GATE.outer.d / 2), b: W(0, D.GATE_R + MO.berm + MO.w + 1), w: cw, y0: Y.plat, y1: Y.dike, point: k });
      P.bridges.push({ id: 'fc.' + code + '.ramp', name: go[0].replace('The Gate', 'The Ramp'), kind: 'ramp', a: W(0, D.GATE_R + MO.berm + MO.w + 1), b: W(0, D.GATE_R + MO.berm + MO.w + MO.dike + MO.skirt + 6), w: cw, y0: Y.dike, y1: Y.ground, point: k });

      // heads. Closed eyes, every one (the dead; the living are not carved). Metal is the ancestor's rank; stone is a subject.
      var mets = ['bronze', 'bronze', 'silver', 'gunmetal', 'bronze', 'gold'];
      [1, -1].forEach(function (sd, si) {
        var va = W(sd * A / 2, D.APO), vb = W(sd * half, D.GATE_R), L2 = Math.hypot(vb[0] - va[0], vb[1] - va[1]), nh = Math.floor((L2 - 40) / 26);
        var out = SA.edgeOut([va, vb, cc], 0);
        for (var i = 0; i <= nh; i++) {
          var t = (20 + i * 26) / L2;
          P.heads.push({ id: 'fc.' + code + '.wallhead.' + (si ? 'b' : 'a') + '.' + i, at: [r3(va[0] + (vb[0] - va[0]) * t), r3(Y.plat + wallD.h + 1.0), r3(va[1] + (vb[1] - va[1]) * t)],
            face: [r3(out[0]), r3(out[1])], h: 4.2, plinth: 0, metal: mets[KRAND.hash(seed, 41, k * 2 + si, i) % 5], eyes: 'closed', veiled: false, where: 'wall', point: k });
        }
      });
      pt.yards.forEach(function (yd) {
        var c = yd.c;
        var mid = [(yd.pts[0][0] + yd.pts[1][0]) / 2, (yd.pts[0][1] + yd.pts[1][1]) / 2], dir = [c[0] - mid[0], c[1] - mid[1]], dl = Math.hypot(dir[0], dir[1]);
        P.heads.push({ id: yd.id + '.head', at: [r3(mid[0] + dir[0] / dl * 9), Y.plat, r3(mid[1] + dir[1] / dl * 9)], face: [r3(-dir[0] / dl), r3(-dir[1] / dl)], h: 3.2, plinth: 1.2,
          metal: 'stone', eyes: 'closed', veiled: false, where: 'yard', point: k });
      });
      if (code === 'n') {
        // the Spirit Way: the ancestors line the last road, the Withdrawal House to the Gate of Last Light; some are veiled
        var ranks = ['gold', 'silver', 'bronze', 'gunmetal'];
        for (var lz = 728; lz <= 836; lz += 12) {
          if (Math.abs(lz - (D.HEX_C + ha)) < 11) continue;
          [1, -1].forEach(function (sd) {
            var w = W(sd * 13, lz), hsh = KRAND.hash(seed, 43, lz, sd + 2);
            P.heads.push({ id: 'fc.n.spirit.' + lz + (sd > 0 ? 'a' : 'b'), at: [w[0], Y.plat, w[1]], face: [r3(-sd * Math.sin(FC.axis(k))), r3(sd * Math.cos(FC.axis(k)))], h: 5.4, plinth: 1.6,
              metal: ranks[hsh % 4], eyes: 'closed', veiled: KRAND.unit(KRAND.hash(seed, 44, lz, sd + 2)) < 0.22, where: 'spirit-way', point: k });
          });
        }
      }
      if (pg.colossus) {
        var cw2 = W(pg.colossus[0], D.HEX_C + pg.colossus[1]);
        P.heads.push({ id: 'fc.' + code + '.colossus', at: [cw2[0], Y.plat, cw2[1]], face: [r3(-Math.cos(FC.axis(k))), r3(-Math.sin(FC.axis(k)))], h: 15, plinth: 2.4, metal: 'bronze', eyes: 'closed', veiled: false,
          where: 'carvers-yard', state: 'carving', point: k });
        P.scaffolds.push({ id: 'fc.' + code + '.colossus.scaffold', name: 'Carvers scaffold', c: cw2, r: 9.5, h: 19, y0: Y.plat, n: 6, point: k });
      }
      if (code === 's') {
        // two gold colossi keep the Gate of Petitions (the kit's et_gate: "two gold colossi hold the lintel"); electric standards down the way
        [1, -1].forEach(function (sd) {
          var w = W(sd * 33, D.GATE_R + 5);
          P.heads.push({ id: 'fc.s.gatehead.' + (sd > 0 ? 'a' : 'b'), at: [w[0], Y.plat, w[1]], face: [r3(Math.cos(FC.axis(k))), r3(Math.sin(FC.axis(k)))], h: 14, plinth: 2.5, metal: 'gold', eyes: 'closed', veiled: false, where: 'gate', point: k });
        });
        for (var ll = 464; ll <= 842; ll += 18) {
          if (Math.abs(ll - D.HEX_C) < 122 || Math.abs(ll - (D.HEX_C + ha)) < 12) continue;
          [1, -1].forEach(function (sd) { var w = W(sd * 15, ll); P.lamps.push({ id: 'fc.s.lamp.' + ll + (sd > 0 ? 'a' : 'b'), x: w[0], z: w[1], y: Y.plat, h: 7.5, era: 'e4', point: k }); });
        }
      }
      // trees: one row down the ring avenue's side of this point; three in each bureau yard
      var sp = [['needlecypress', 0.45], ['paperbark', 0.55], ['birch', 0.45]];
      for (var tx = -232; tx <= 232; tx += 16) {
        if (Math.abs(tx) < 30) continue;
        var tw = W(tx, 434), hh = KRAND.hash(seed, 51, k, tx + 400);
        P.trees.push({ id: 'fc.' + code + '.avenue.tree.' + (tx + 232) / 16, ref: 'nwlowlands.ginkgo', x: tw[0], y: Y.plat, z: tw[1], scale: r3(0.38 + 0.08 * KRAND.unit(hh)), seed: hh, where: 'avenue', point: k });
      }
      pt.yards.forEach(function (yd, yi) {
        yd.pts.forEach(function (v, vi) {
          var x = yd.c[0] + (v[0] - yd.c[0]) * 0.64, z = yd.c[1] + (v[1] - yd.c[1]) * 0.64, hh = KRAND.hash(seed, 52, k * 2 + yi, vi);
          P.trees.push({ id: yd.id + '.tree.' + vi, ref: 'nwlowlands.' + sp[hh % sp.length][0], x: r3(x), y: Y.plat, z: r3(z), scale: r3(sp[hh % sp.length][1] * (0.9 + 0.2 * KRAND.unit(hh))), seed: hh, where: 'yard', point: k });
        });
      });
    });

    // 2. the valleys: a corner pavilion on the wall under each ministry; an island in the moat before it
    FC.ISLANDS.forEach(function (is, j) {
      var th = j * PI / 3, c = Math.cos(th), s = Math.sin(th), M = S.ministries[j];
      var eraW = FC.PROGRAMME[j].wall;
      P.turrets.push({ id: 'fc.corner.' + M.office.toLowerCase(), name: 'The corner pavilion of ' + M.office, x: r3(A * c), z: r3(A * s), r: 10, h: D.WALL[eraW].h + 14, era: eraW === 'e1' ? 'e1' : 'e2', corner: true, ministry: j });
      var ic = [r3(D.ISLAND.r * c), r3(D.ISLAND.r * s)];
      P.islands.push({ id: 'fc.island.' + is.fn, name: is.name, fn: is.fn, era: is.era, what: is.what, ministry: j, c: ic, R: D.ISLAND.R, pts: FC.hexPts(ic[0], ic[1], D.ISLAND.R, th), y: Y.plat + 0.6,
        star: 'fc.island.' + is.fn + '.pavilion' });
      var r0 = D.MOAT_IN.a0 / C30;
      P.bridges.push({ id: 'fc.island.' + is.fn + '.bridge', name: is.name.replace('The Island', 'The Stepping Bridge'), kind: 'island', a: [r3((r0 - 1) * c), r3((r0 - 1) * s)], b: [r3((D.ISLAND.r - D.ISLAND.R + 1) * c), r3((D.ISLAND.r - D.ISLAND.R + 1) * s)],
        w: 3.2, y0: Y.plat, y1: Y.plat + 0.6, to: M.id });
      P.heads.push({ id: 'fc.island.' + is.fn + '.head', at: [r3(ic[0] + 16 * c), Y.plat + 0.6, r3(ic[1] + 16 * s)], face: [r3(-c), r3(-s)], h: 3.6, plinth: 1.2, metal: is.metal, eyes: 'closed', veiled: is.fn === 'names', where: 'island', point: null });
      for (var t = 0; t < 3; t++) {
        var a = th + PI / 3 + t * 2 * PI / 3 + PI, hh = KRAND.hash(seed, 53, j, t);
        if (is.fn === 'furrow') continue;
        P.trees.push({ id: 'fc.island.' + is.fn + '.tree.' + t, ref: 'nwlowlands.glowwillow', x: r3(ic[0] + 15 * Math.cos(a)), y: Y.plat + 0.6, z: r3(ic[1] + 15 * Math.sin(a)), scale: 0.6, seed: hh, where: 'island', point: null });
      }
      if (is.fn === 'furrow') P.fields.push({ id: 'fc.island.furrow.field', name: 'The First Furrow', c: ic, th: th, w: 22, d: 9, at: -13, rows: 7, y: Y.plat + 0.6 });
    });
    // 3. a star still being built stands in its scaffold
    stars.forEach(function (st) {
      if (st.state === 'building') P.scaffolds.push({ id: st.id + '.scaffold', name: st.name + ' scaffold', c: [st.cx, st.cz], r: st.tiers[0].R * 0.82, h: st.height - st.base + 3, y0: st.base, n: 12, point: st.point });
    });

    // 4. the floors (what a walker stands on, and what the sheet colours): every region of the platform, by kind
    P.floors.push({ id: 'fc.floor.apron', name: 'The Sanctum apron', kind: 'apron', pts: P.inner.apron, y: Y.plat });
    for (var e = 0; e < 6; e++) {
      var b0 = P.inner.bank[e], b1 = P.inner.bank[(e + 1) % 6], h0 = P.inner.hex[e], h1 = P.inner.hex[(e + 1) % 6];
      P.floors.push({ id: 'fc.floor.avenue.' + CODES[e], name: 'The Ring Avenue', kind: 'avenue', pts: [b0, b1, h1, h0], y: Y.plat });
    }
    P.points.forEach(function (pt) {
      P.floors.push({ id: pt.court.id + '.floor', name: pt.court.name, kind: 'court', pts: pt.court.pts, y: Y.plat, point: pt.k });
      P.floors.push({ id: pt.barbican.id + '.floor', name: pt.barbican.name, kind: 'barbican', pts: pt.barbican.pts, y: Y.plat, point: pt.k });
      pt.yards.forEach(function (yd) { P.floors.push({ id: yd.id + '.floor', name: yd.name, kind: 'yard', pts: yd.pts, y: Y.plat, point: pt.k }); });
    });

    // 5. who may go where: nodes and links (dir 'both' or 'out': a -> b only; who: 'all', 'heirs' or 'dead')
    function link(a, b, way, who, dir) { P.links.push({ id: 'fc.link.' + P.links.length, a: a, b: b, way: way, who: who || 'all', dir: dir || 'both' }); }
    P.nodes.push({ id: 'city', rank: 0 }, { id: 'ring', rank: 3 }, { id: 'sanctum', rank: 4 });
    P.points.forEach(function (pt) {
      var c = pt.code, out = pt.traffic === 'out';
      P.nodes.push({ id: pt.barbican.id, rank: out ? pt.rank + 1 : 1 }, { id: pt.court.id, rank: pt.rank });
      if (out) link(pt.barbican.id, 'city', 'fc.' + c + '.gate', 'dead', 'out'); else link('city', pt.barbican.id, 'fc.' + c + '.gate');
      link(pt.barbican.id, pt.court.id, 'fc.' + c + '.courtgate');
      link(pt.court.id, 'ring', 'fc.' + c + '.innergate');
      link('ring', 'sanctum', 'fc.' + c + '.bridge');
      pt.yards.forEach(function (yd) {
        P.nodes.push({ id: yd.id, rank: out ? 4 : 3 });
        link(pt.court.id, yd.id, yd.id + '.postern');
        link('ring', yd.id, yd.id + '.door');
      });
    });
    P.islands.forEach(function (is) { P.nodes.push({ id: is.id, rank: null }); link('sanctum', is.id, is.id + '.bridge', 'heirs'); });
    return P;
  };

  // The site's ground: the lowland Fulcrum stands on, level about the precinct; the moats' water
/* ==== ground, water, recordAt, portals ==== */
  FC.groundH = function (x, z) {
    var d = Math.hypot(x, z), R = FC.DIM.FLAT_R;
    if (d <= R) return 0;
    var t = Math.min(1, (d - R) / 1600);
    return t * t * 9 * (KRAND.gfbm(x * 0.0011, z * 0.0011, 3, 4207) - 0.35);
  };
  var WP = null;
  FC.waterH = function (x, z) {
    if (!WP) WP = FC.plan({});
    for (var i = 0; i < WP.waters.length; i++) {
      var w = WP.waters[i];
      if (!SA.inPoly(x, z, w.outer) || SA.inPoly(x, z, w.hole)) continue;
      for (var j = 0; j < WP.islands.length; j++) if (SA.inPoly(x, z, WP.islands[j].pts)) return -1e6;
      return w.level;
    }
    return -1e6;
  };
  FC.wet = function (x, z) { return FC.waterH(x, z) > -1e5; };

  // what stands at (x, z): a star's tier, a range, or the floor region
  FC.recordAt = function (plan, x, z) {
    for (var i = 0; i < plan.stars.length; i++) {
      var st = plan.stars[i];
      if (Math.hypot(x - st.cx, z - st.cz) > st.tiers[0].R) continue;
      for (var k = st.tiers.length - 1; k >= 0; k--) if (SA.inPoly(x, z, SA.outline(st, k, false))) return { kind: 'star', star: st, k: k };
    }
    for (var r = 0; r < plan.ranges.length; r++) if (SA.inPoly(x, z, plan.ranges[r].rect)) return { kind: 'range', range: plan.ranges[r] };
    for (var f = 0; f < plan.floors.length; f++) if (SA.inPoly(x, z, plan.floors[f].pts)) return { kind: 'floor', floor: plan.floors[f] };
    return null;
  };

  // the sockets a host city joins its streets to: the six causeways' feet
  FC.portals = function (plan) {
    return plan.bridges.filter(function (b) { return b.kind === 'ramp'; }).map(function (b) {
      var pt = plan.points[b.point];
      return { id: b.id + '.foot', name: b.name, at: [b.b[0], b.y1, b.b[1]], dir: [r3(Math.cos(pt.th)), r3(Math.sin(pt.th))], width: b.w, traffic: pt.traffic };
    });
  };
})();
