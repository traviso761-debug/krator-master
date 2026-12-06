/* ================================================================= TALLWALLS SURFACE PRECINCTS (T0, T1, T2, T3)
   [G data] Pure deterministic layout for Tallwalls' surface wards (no THREE, no DOM, zero numeric || defaults):
     - T3 `tallwalls.vrinemeton` (420 pop): Upper Kipuka Citadel, Hall of the Unchained, Captured Biogel & Genepriest
       Hormone Sanctuary, Council of Torcs, Great Clan Roundhall, and 42 m Undergate Skylight Rim.
     - T2 `stallwalls01` (1,720 pop with T1): Concentric basalt-murus rings I & II, 13.5 m clockwise (+1) spiral Giant
       avenues (`minDoorH >= 4.2 m`) + protected 4.6 m inner Freedmen's Courts (`minDoorH >= 2.0 m`, 58% human runaways).
     - T1 `stallwalls01` Brink: Collar-Cutting Gate, Clodosriba & Da-Holwey basalt arch bridges, Defaced-Eye Prow Monument,
       Neutral Caravan Truce Bazaar, and Halite Seep-Pans.
     - T0 `tallwalls.veilbasin` (500 pop): Terrace II plunge-pool wet-rice paddies, millipede barns, and rille barge quay. */

var TW_CITY = (function () {
  'use strict';

  var cached = null;

  /* Exact footprints [w, d, h, giant, dualScale, minDoorH, popDefault] for pure Node [G data] tests even before DEFS loads */
  var DIMS = {
    vr_unchained_hall:           [24.8, 19.6, 15.8, 1, 1, 4.45, 24],
    vr_captured_biogel_sanctuary:[22.8, 19.8, 15.2, 1, 1, 4.45, 22],
    vr_council_of_torcs:         [25.4, 20.6, 15.8, 1, 1, 4.45, 26],
    vr_great_clan_roundhall:     [28.2, 29.2, 17.8, 1, 1, 4.45, 36],
    vr_chieftain_trilithon_dun:  [23.8, 24.8, 16.4, 1, 1, 4.45, 28],
    vr_torc_captain_hall:        [22.4, 18.8, 15.2, 1, 1, 4.45, 24],
    vr_spiral_trilithon_shrine:  [15.6, 15.6, 10.4, 1, 0, 4.45, 6],
    vr_defaced_eye_monument:     [9.6,  9.6,  11.8, 0, 0, 0.0,  0],
    vr_lore_stave_school:        [18.2, 18.8, 13.4, 1, 0, 4.45, 16],
    vr_envoy_truce_lodge:        [19.6, 18.4, 14.2, 1, 1, 4.45, 18],
    vr_citadel_trilithon_gate:   [26.4, 16.8, 17.4, 1, 1, 4.45, 14],
    vr_tallwalls_gate:           [24.8, 16.4, 16.2, 1, 1, 4.45, 14],
    vr_gorge_catapult_bastion:   [15.8, 16.4, 16.8, 1, 1, 4.45, 12],
    vr_four_arm_barracks:        [22.4, 17.8, 14.6, 1, 1, 4.45, 32],
    vr_gatestep_toll_fort:       [16.8, 16.2, 14.2, 1, 1, 4.45, 16],
    vr_rille_arch_bridge:        [14.8, 28.6, 11.4, 0, 0, 0.0,  0],
    vr_cataract_stair_flight:    [10.8, 16.4, 8.6,  0, 0, 0.0,  0],
    vr_caravan_truce_court:      [22.4, 19.4, 14.2, 1, 1, 4.45, 20],
    vr_truce_bazaar_hall:        [22.2, 18.2, 13.8, 1, 1, 4.45, 18],
    vr_salt_seep_pans:           [18.6, 15.8, 10.6, 1, 1, 4.45, 14],
    vr_rille_water_forge:        [21.4, 16.6, 13.8, 1, 1, 4.45, 18],
    vr_runaway_sanctuary_inn:    [21.2, 18.6, 14.2, 1, 1, 4.45, 28],
    vr_rille_plunge_bath:        [20.6, 18.4, 13.2, 1, 1, 4.45, 12],
    vr_madder_weld_dyeworks:     [18.4, 16.2, 12.8, 1, 1, 4.45, 16],
    vr_brewhouse_still:          [16.4, 15.2, 12.6, 1, 1, 4.45, 14],
    vr_basalt_quarry_yard:       [18.6, 15.8, 11.8, 1, 1, 4.45, 14],
    vr_cork_timber_mill:         [18.8, 15.8, 12.4, 1, 1, 4.45, 14],
    vr_bakery:                   [15.6, 14.8, 12.2, 1, 1, 4.45, 12],
    vr_butcher_smokehouse:       [15.8, 14.8, 11.8, 1, 1, 4.45, 12],
    vr_tannery:                  [16.8, 15.2, 11.8, 1, 1, 4.45, 12],
    vr_barrow_cairn:             [16.8, 17.4, 10.6, 1, 0, 4.45, 4],
    vr_mod_rich:                 [23.6, 22.8, 16.8, 1, 1, 4.45, 22],
    vr_mod_middle:               [20.4, 20.8, 15.2, 1, 1, 4.45, 16],
    vr_mod_poor:                 [16.2, 17.8, 13.8, 1, 0, 4.45, 11],
    vr_dual_terrace_house:       [19.2, 17.4, 13.8, 1, 1, 4.45, 16],
    vr_hollow_way_shop_house:    [17.8, 16.8, 13.4, 1, 1, 4.45, 15],
    vr_freedman_court:           [20.6, 15.4, 13.2, 1, 1, 4.45, 20],
    vr_giant_drum_roundhouse:    [16.4, 17.8, 13.6, 1, 0, 4.45, 11],
    vr_charcoal_terrace_hut:     [14.8, 14.4, 11.4, 1, 1, 4.45, 10],
    vr_herder_ishigaki_cot:      [15.2, 14.8, 11.4, 1, 1, 4.45, 10],
    vr_nazari_freedman_bayt:     [11.8, 12.2, 8.6,  0, 0, 2.20, 9],
    vr_wingman_aerie_loft:       [10.8, 11.6, 12.6, 0, 0, 2.20, 8],
    vr_unchained_dalabi_cot:     [11.4, 11.8, 8.6,  0, 0, 2.20, 9],
    vr_tungang_mason_cell:       [10.8, 11.2, 7.8,  0, 0, 2.20, 8],
    vr_runaway_freedman_cot:     [11.6, 12.0, 8.8,  0, 0, 2.20, 9],
    vr_paddy_watermill_granary:  [19.2, 16.4, 12.8, 1, 1, 4.45, 16],
    vr_tube_millipede_barn:      [21.4, 16.8, 13.2, 1, 1, 4.45, 16],
    vr_rille_barge_quay:         [18.4, 17.6, 11.6, 1, 1, 4.45, 12],
    vr_terrace_orchard_press:    [17.6, 15.8, 12.2, 1, 1, 4.45, 14],
    vr_boar_fern_fold:           [18.2, 16.2, 11.2, 1, 1, 4.45, 12]
  };

  function obbAxes(x, z, w, d, ry) {
    var c = Math.cos(ry), s = Math.sin(ry);
    return { x: x, z: z, hw: w * 0.5, hd: d * 0.5, ux: c, uz: -s, vx: s, vz: c };
  }

  function obbOverlap(A, B, pad) {
    var p = pad == null ? 0.8 : pad;
    var dx = B.x - A.x, dz = B.z - A.z;
    var axes = [[A.ux, A.uz], [A.vx, A.vz], [B.ux, B.uz], [B.vx, B.vz]];
    for (var i = 0; i < 4; i++) {
      var ax = axes[i][0], az = axes[i][1];
      var rA = A.hw * Math.abs(ax * A.ux + az * A.uz) + A.hd * Math.abs(ax * A.vx + az * A.vz);
      var rB = B.hw * Math.abs(ax * B.ux + az * B.uz) + B.hd * Math.abs(ax * B.vx + az * B.vz);
      if (Math.abs(dx * ax + dz * az) >= rA + rB + p) return false;
    }
    return true;
  }

  function lotFootprintY(x, z, w, d, ry) {
    var c = Math.cos(ry), s = Math.sin(ry);
    var hw = w * 0.46, hd = d * 0.46;
    var yc = tallwallsH(x, z);
    var y0 = tallwallsH(x - c * hw - s * hd, z + s * hw - c * hd);
    var y1 = tallwallsH(x + c * hw - s * hd, z - s * hw - c * hd);
    var y2 = tallwallsH(x - c * hw + s * hd, z + s * hw + c * hd);
    var y3 = tallwallsH(x + c * hw + s * hd, z - s * hw + c * hd);
    var hi = Math.max(yc, y0, y1, y2, y3);
    var lo = Math.min(yc, y0, y1, y2, y3);
    /* Seat at front/center ground with battered vrDropSkirt absorbing downhill drop */
    var yFront = (y2 + y3) * 0.5;
    var seatY = Math.max(yc, yFront) - 0.08;
    return { y: seatY, drop: Math.max(0, seatY - lo + 0.35), span: hi - lo };
  }

  function build() {
    if (cached) return cached;

    var lots = [];
    var ways = [];
    var space = KSPACE.create({ cell: 32 });
    var floraBlock = KSPACE.create({ cell: 24 });
    var seq = 1;

    function siteClear(x, z, w, d, ry, opts) {
      var o = opts || {};
      /* Never overlap Undergate Skylight Rim */
      var dSky = Math.hypot(x - TW.SKYLIGHT.x, z - TW.SKYLIGHT.z);
      if (dSky < TW.SKYLIGHT.rimR + Math.max(w, d) * 0.5 + 3.5) return false;
      /* Never cross cliff face unless explicitly on switchback/stair */
      if (!o.allowScarp && tallwallsSlope(x, z, 4.0) > 0.62) return false;
      /* Respect concentric rampart rings unless ring structure */
      if (!o.ringStruct && z > -390) {
        var rK = Math.hypot(x - TW.KIPUKA_CX, z - TW.KIPUKA_CZ);
        for (var ri = 0; ri < TW.RINGS.length; ri++) {
          if (Math.abs(rK - TW.RINGS[ri].r) < Math.max(w, d) * 0.45 + 4.2) return false;
        }
      }
      /* Respect water channels unless water/bridge structure */
      if (!o.allowWater) {
        var wt = tallwallsWater(x, z);
        if (wt.wet) return false;
        for (var vi = 0; vi < TW.RIVERS.length; vi++) {
          var q = TW.polyNear(x, z, TW.RIVERS[vi].pts);
          if (q.d < q.hw + Math.max(w, d) * 0.48 + 3.0) return false;
        }
      }
      var box = obbAxes(x, z, w, d, ry);
      var rad = Math.hypot(w, d) * 0.5 + 14.0;
      var near = space.query(x, z, rad);
      for (var ni = 0; ni < near.length; ni++) {
        if (obbOverlap(box, near[ni].obb, o.pad == null ? 1.4 : o.pad)) return false;
      }
      return true;
    }

    function addLot(spec) {
      var dm = DIMS[spec.key];
      if (!dm) return null;
      var w = dm[0], d = dm[1], h = dm[2];
      var ry = spec.ry == null ? 0 : spec.ry;
      if (!spec.force && !siteClear(spec.x, spec.z, w, d, ry, spec)) return null;
      var fp = spec.y != null ? { y: spec.y, drop: spec.drop == null ? 0 : spec.drop } : lotFootprintY(spec.x, spec.z, w, d, ry);
      var rec = {
        id: 'tw.' + (seq++),
        key: spec.key,
        v: spec.v == null ? 0 : (spec.v | 0),
        district: spec.district || 'middle',
        simId: spec.simId || 'stallwalls01',
        scaleClass: dm[3] ? (dm[4] ? 'dual' : 'giant') : 'freedman',
        minDoorH: dm[5],
        x: +spec.x.toFixed(2),
        y: +fp.y.toFixed(2),
        z: +spec.z.toFixed(2),
        ry: +ry.toFixed(4),
        w: w,
        d: d,
        h: h,
        drop: +fp.drop.toFixed(2),
        span: spec.span || null,
        deckY: spec.deckY || null,
        bw: spec.bw || null,
        hero: !!spec.hero,
        vacant: !!spec.vacant,
        progress: spec.progress == null ? 0.5 : spec.progress,
        people: spec.people == null ? dm[6] : spec.people,
        why: spec.why || null,
        obb: obbAxes(spec.x, spec.z, w, d, ry)
      };
      lots.push(rec);
      space.insert(rec, rec.x, rec.z, Math.hypot(w, d) * 0.5);
      floraBlock.insert(rec, rec.x, rec.z, Math.hypot(w, d) * 0.55 + 2.5);
      return rec;
    }

    /* ---- 1. WAYS (Clockwise +1 Spiral-Arc Giant Avenues, Freedmen's Lanes, Switchback & Brink) ---- */
    ways.push({ id: 'way.switchback', kind: 'highway', cls: 'highway', w: 7.6, district: 'brink', pts: TW.SWITCHBACK.map(function (p) { return [p[0], p[1]]; }) });
    ways.push({ id: 'way.brink-cross', kind: 'avenue', cls: 'avenue', w: 13.5, district: 'brink', pts: [[-235, -285], [-80, -285], [0, -285], [80, -285], [235, -285]] });
    ways.push({ id: 'way.north-spine', kind: 'avenue', cls: 'avenue', w: 14.0, district: 'vrinemeton', pts: [[0, -385], [0, -285], [0, -229], [0, -178], [0, -58]] });
    ways.push({ id: 'way.south-spine', kind: 'avenue', cls: 'avenue', w: 13.5, district: 'middle', pts: [[0, 141], [0, 225], [0, 319]] });

    /* Clockwise (+1) rounded spiral Giant avenue sweeping from Outer North Gate (r=248, a=PI) inward to Vrinemeton South Gate (r=118, a=0) */
    var spiralPts = [];
    for (var si = 0; si <= 28; si++) {
      var u = si / 28.0;
      var ang = Math.PI + u * Math.PI * 2.15; /* +ang = clockwise (+X -> +Z -> -X -> -Z) when sin/cos mapped as below */
      var rad = 248.0 - u * 122.0;
      var sx = TW.KIPUKA_CX + Math.sin(ang) * rad;
      var sz = TW.KIPUKA_CZ - Math.cos(ang) * rad;
      spiralPts.push([+sx.toFixed(1), +sz.toFixed(1)]);
    }
    ways.push({ id: 'way.giant-spiral', kind: 'avenue', cls: 'avenue', w: 13.5, district: 'middle', spiralHand: 1, pts: spiralPts });

    /* Veil Basin paddy road crossing Lower Clodosriba on a columnar-basalt bridge */
    ways.push({ id: 'way.veil-paddy', kind: 'main', cls: 'main', w: 7.5, district: 'veilbasin', pts: [[135, -725], [32, -738], [-18, -740], [-78, -756], [-165, -785]] });

    for (var wi = 0; wi < ways.length; wi++) {
      var wy = ways[wi];
      for (var pi = 1; pi < wy.pts.length; pi++) {
        var wa = wy.pts[pi - 1], wb = wy.pts[pi];
        var wl = Math.hypot(wb[0] - wa[0], wb[1] - wa[1]);
        var wn = Math.max(1, Math.ceil(wl / 10));
        for (var ws = 0; ws <= wn; ws++) {
          var wt = ws / wn;
          floraBlock.insert({ way: true }, wa[0] + (wb[0] - wa[0]) * wt, wa[1] + (wb[1] - wa[1]) * wt, wy.w * 0.6 + 2.5);
        }
      }
    }

    /* ---- 2. T3 VRINEMETON UPPER KIPUKA CITADEL (tallwalls.vrinemeton, target 420 pop) ---- */
    addLot({ key: 'vr_citadel_trilithon_gate', x: 0, z: -51, ry: Math.PI, district: 'vrinemeton', simId: 'tallwalls.vrinemeton', hero: true, ringStruct: true, why: 'North Vrinemeton Megalithic Trilithon Gate' });
    addLot({ key: 'vr_citadel_trilithon_gate', x: 0, z: 141, ry: 0, district: 'vrinemeton', simId: 'tallwalls.vrinemeton', hero: true, ringStruct: true, why: 'South Vrinemeton Megalithic Trilithon Gate' });
    addLot({ key: 'vr_unchained_hall', v: 0, x: 0, z: 46, ry: Math.PI, district: 'vrinemeton', simId: 'tallwalls.vrinemeton', hero: true, people: 38, why: 'Hall of the Unchained — 10,000 Struck Slave Collars & Eternal Torc Hearth' });
    addLot({ key: 'vr_captured_biogel_sanctuary', x: -46, z: 36, ry: Math.PI * 0.5, district: 'vrinemeton', simId: 'tallwalls.vrinemeton', hero: true, people: 34, why: 'Vrinemeton Captured Dalab Biogel Vats & Sanctuary Genepriest Hormone Hall' });
    addLot({ key: 'vr_council_of_torcs', x: 46, z: 36, ry: -Math.PI * 0.5, district: 'vrinemeton', simId: 'tallwalls.vrinemeton', hero: true, people: 36, why: 'Council of Torcs Dual-Scale Giant & Freedman Moot Hall' });
    addLot({ key: 'vr_great_clan_roundhall', x: 0, z: 96, ry: Math.PI, district: 'vrinemeton', simId: 'tallwalls.vrinemeton', hero: true, people: 54, why: 'Great Clan Feast Roundhall of the Vrivolci' });
    addLot({ key: 'vr_chieftain_trilithon_dun', x: -42, z: 86, ry: Math.PI * 0.72, district: 'vrinemeton', simId: 'tallwalls.vrinemeton', hero: true, people: 42, why: 'Torc-Chieftain Megalithic Trilithon Dun' });
    addLot({ key: 'vr_torc_captain_hall', v: 0, x: 42, z: 86, ry: -Math.PI * 0.72, district: 'vrinemeton', simId: 'tallwalls.vrinemeton', hero: true, people: 36, why: 'First Freedman Tribune & Torc-Captain Hall' });
    addLot({ key: 'vr_spiral_trilithon_shrine', x: 0, z: 12, ry: Math.PI, district: 'vrinemeton', simId: 'tallwalls.vrinemeton', hero: true, people: 10, why: 'Skylight Rim Clockwise-Spiral Trilithon Shrine' });
    addLot({ key: 'vr_lore_stave_school', x: -56, z: -2, ry: Math.PI * 0.35, district: 'vrinemeton', simId: 'tallwalls.vrinemeton', hero: true, people: 26, why: 'Ogham-Stave & Freedman Folk-Letter Lore Hall' });
    addLot({ key: 'vr_envoy_truce_lodge', x: 56, z: -2, ry: -Math.PI * 0.35, district: 'vrinemeton', simId: 'tallwalls.vrinemeton', hero: true, people: 28, why: 'Talovolci Highland Kin & Shumari Envoy Lodge' });
    addLot({ key: 'vr_mod_rich', v: 0, x: -64, z: 62, ry: Math.PI * 0.55, district: 'vrinemeton', simId: 'tallwalls.vrinemeton', hero: false, people: 32 });
    addLot({ key: 'vr_mod_rich', v: 1, x: 64, z: 62, ry: -Math.PI * 0.55, district: 'vrinemeton', simId: 'tallwalls.vrinemeton', hero: false, people: 32 });
    addLot({ key: 'vr_wingman_aerie_loft', x: -34, z: -12, ry: Math.PI * 0.15, district: 'vrinemeton', simId: 'tallwalls.vrinemeton', hero: true, people: 12, why: 'Skylight Watch Wingman Scarp-Scout Aerie' });
    addLot({ key: 'vr_wingman_aerie_loft', x: 34, z: -12, ry: -Math.PI * 0.15, district: 'vrinemeton', simId: 'tallwalls.vrinemeton', hero: false, people: 12 });

    /* ---- 3. T1 THE BRINK, RILLE BRIDGES & TRUCE BAZAAR (stallwalls01 front) ---- */
    addLot({ key: 'vr_defaced_eye_monument', x: 0, z: -392, ry: Math.PI, district: 'brink', simId: 'stallwalls01', hero: true, allowScarp: true, why: 'Great Veil Cliff-Prow Chiselled-Eye & Unchained Spiral Monolith' });
    addLot({ key: 'vr_rille_arch_bridge', x: 200, z: -285, y: 493.8, span: 36.0, deckY: 7.6, ry: 0, district: 'brink', simId: 'stallwalls01', hero: true, allowWater: true, allowScarp: true, force: true, why: 'Clodosriba Columnar-Basalt Gorge Bridge' });
    addLot({ key: 'vr_rille_arch_bridge', x: -196, z: -285, y: 493.6, span: 36.0, deckY: 7.6, ry: 0, district: 'brink', simId: 'stallwalls01', hero: true, allowWater: true, allowScarp: true, force: true, why: 'Da-Holwey Western Rille Gorge Bridge' });
    addLot({ key: 'vr_tallwalls_gate', x: 0, z: -229, ry: Math.PI, district: 'brink', simId: 'stallwalls01', hero: true, ringStruct: true, why: 'Collar-Cutting North Gate of Tallwalls (No Collar Crosses Uncut)' });
    addLot({ key: 'vr_tallwalls_gate', x: 0, z: 319, ry: 0, district: 'middle', simId: 'stallwalls01', hero: true, ringStruct: true, why: 'Loam-Step South Murus Gatehouse' });
    addLot({ key: 'vr_gorge_catapult_bastion', x: 185, z: -158, ry: Math.PI * 0.75, district: 'brink', simId: 'stallwalls01', hero: true, ringStruct: true, why: 'East Clodosriba Four-Arm Torsion Bastion' });
    addLot({ key: 'vr_gorge_catapult_bastion', x: -182, z: -158, ry: -Math.PI * 0.75, district: 'brink', simId: 'stallwalls01', hero: true, ringStruct: true, why: 'West Da-Holwey Four-Arm Torsion Bastion' });
    addLot({ key: 'vr_gatestep_toll_fort', x: 154, z: -312, ry: Math.PI, district: 'brink', simId: 'stallwalls01', hero: true, why: 'Switchback Head Capstan & Collar-Cutting Watch-Fort' });
    addLot({ key: 'vr_caravan_truce_court', x: 78, z: -312, ry: Math.PI, district: 'brink', simId: 'stallwalls01', hero: true, why: 'Neutral Saddle-Caravan Truce & Weigh Court' });
    addLot({ key: 'vr_truce_bazaar_hall', x: -78, z: -312, ry: Math.PI, district: 'brink', simId: 'stallwalls01', hero: true, why: 'Brink Breacan-Awning Truce Bazaar' });
    addLot({ key: 'vr_salt_seep_pans', x: 122, z: -256, ry: Math.PI, district: 'brink', simId: 'stallwalls01', hero: true, why: 'Terrace III Halite Brine Seep-Pans (Shumar Salt Trade)' });
    addLot({ key: 'vr_rille_water_forge', v: 0, x: 176, z: -222, ry: -Math.PI * 0.5, district: 'brink', simId: 'stallwalls01', hero: true, allowWater: true, why: 'Upper Clodosriba Four-Arm Overshot Trip-Hammer Forge' });
    addLot({ key: 'vr_rille_water_forge', v: 1, x: -174, z: -222, ry: Math.PI * 0.5, district: 'brink', simId: 'stallwalls01', hero: true, allowWater: true, why: 'Upper Da-Holwey Rille Blade-Grinding Mill' });

    /* ---- 4. T2 MIDDLE CRAFT & FREEDMENS COURTS HERO ANCHORS ---- */
    addLot({ key: 'vr_tallwalls_gate', x: 0, z: -133, ry: Math.PI, district: 'middle', simId: 'stallwalls01', hero: true, ringStruct: true, why: 'Middle Sanctuary Murus Gate' });
    addLot({ key: 'vr_runaway_sanctuary_inn', x: -34, z: -195, ry: Math.PI * 0.45, district: 'middle', simId: 'stallwalls01', hero: true, people: 32, why: 'First-Night Runaway Sanctuary Inn & Hearth' });
    addLot({ key: 'vr_rille_plunge_bath', x: 36, z: -195, ry: -Math.PI * 0.45, district: 'middle', simId: 'stallwalls01', hero: true, people: 18, why: 'Warm Volcanic Rille Plunge-Bath & Marker-Excision Infirmary' });
    addLot({ key: 'vr_four_arm_barracks', x: 118, z: -85, ry: -Math.PI * 0.4, district: 'middle', simId: 'stallwalls01', hero: true, people: 38, why: 'Four-Arm Champion & Freedman Scout Muster Barracks' });
    addLot({ key: 'vr_madder_weld_dyeworks', x: -124, z: -65, ry: Math.PI * 0.45, district: 'middle', simId: 'stallwalls01', hero: true, people: 20, why: 'Weld, Woad & Madder Breacan Plaid Dyeworks' });
    addLot({ key: 'vr_brewhouse_still', x: -132, z: 24, ry: Math.PI * 0.5, district: 'middle', simId: 'stallwalls01', hero: true, people: 18, why: 'Da-Talwal Charred-Oak Rice & Ashroot Whiskey Pot-Stills' });
    addLot({ key: 'vr_cork_timber_mill', x: 134, z: 28, ry: -Math.PI * 0.5, district: 'middle', simId: 'stallwalls01', hero: true, people: 18, why: 'Tier-Cedar & Sprawl-Oak Cork Sawmill' });
    addLot({ key: 'vr_basalt_quarry_yard', x: 128, z: 112, ry: -Math.PI * 0.65, district: 'middle', simId: 'stallwalls01', hero: true, people: 18, why: 'Columnar-Basalt & Chiselled-Lintel Masons Yard' });
    addLot({ key: 'vr_bakery', x: -116, z: 108, ry: Math.PI * 0.65, district: 'middle', simId: 'stallwalls01', hero: true, people: 14, why: 'Communal Paddy-Loaf & Ashroot Oven Hall' });
    addLot({ key: 'vr_butcher_smokehouse', x: -72, z: 146, ry: Math.PI * 0.85, district: 'middle', simId: 'stallwalls01', hero: true, people: 14, why: 'Fern-Boar & Mosshorn Cedar Smokehouse' });
    addLot({ key: 'vr_tannery', x: 76, z: 148, ry: -Math.PI * 0.85, district: 'middle', simId: 'stallwalls01', hero: true, people: 14, why: 'Millipede-Chitin & Oak-Bark Harness Tannery' });
    addLot({ key: 'vr_barrow_cairn', x: -152, z: -138, ry: Math.PI * 0.75, district: 'middle', simId: 'stallwalls01', hero: true, people: 4, why: 'Cairn of the Unchained Ancestors' });

    /* Hero Modular Vrivolci Houses + Hero Ethnic Freedmen Sanctuary Dwellings (for default-ON interior inspection!) */
    addLot({ key: 'vr_mod_poor', v: 0, x: -74, z: -156, ry: Math.PI * 0.85, district: 'middle', simId: 'stallwalls01', hero: true, why: 'Vrivolci Drum-and-Thatch Homestead' });
    addLot({ key: 'vr_mod_middle', v: 0, x: 74, z: -156, ry: -Math.PI * 0.85, district: 'middle', simId: 'stallwalls01', hero: true, why: 'Dual-Scale Giant & Freedman Terrace Steading' });
    addLot({ key: 'vr_mod_rich', v: 2, x: -138, z: -34, ry: Math.PI * 0.5, district: 'middle', simId: 'stallwalls01', hero: true, why: 'Torc-Council Clan Compound' });
    addLot({ key: 'vr_nazari_freedman_bayt', v: 0, x: -148, z: 58, ry: Math.PI * 0.25, district: 'freedmen-west', simId: 'stallwalls01', hero: true, why: 'Escaped Nazarite Freedman Courtyard Bayt' });
    addLot({ key: 'vr_unchained_dalabi_cot', v: 0, x: -142, z: 86, ry: -Math.PI * 0.25, district: 'freedmen-west', simId: 'stallwalls01', hero: true, why: 'Liberated Dalabi Runaway Cottage (Chiselled-Eye Lintel)' });
    addLot({ key: 'vr_tungang_mason_cell', x: 148, z: 58, ry: -Math.PI * 0.25, district: 'freedmen-east', simId: 'stallwalls01', hero: true, why: 'Escaped Tungang Tunnel-Mason Turf Lodge' });
    addLot({ key: 'vr_runaway_freedman_cot', v: 0, x: 142, z: 86, ry: Math.PI * 0.25, district: 'freedmen-east', simId: 'stallwalls01', hero: true, why: 'Sanctuary Freedman Breacan Cottage' });
    addLot({ key: 'vr_freedman_court', x: 138, z: -34, ry: -Math.PI * 0.5, district: 'freedmen-east', simId: 'stallwalls01', hero: true, why: 'Shared Sanctuary Freedman Court' });

    /* ---- 5. SPIRAL-ARC GIANT AVENUES & PROTECTED INNER FREEDMENS COURTS (T2 infill) ---- */
    var giantPool = [
      ['vr_mod_middle', 0], ['vr_mod_middle', 1], ['vr_mod_middle', 2],
      ['vr_mod_poor', 0], ['vr_mod_poor', 1], ['vr_mod_poor', 2],
      ['vr_dual_terrace_house', 0], ['vr_dual_terrace_house', 1],
      ['vr_giant_drum_roundhouse', 0], ['vr_giant_drum_roundhouse', 1],
      ['vr_hollow_way_shop_house', 0], ['vr_mod_rich', 1]
    ];
    var freedmanPool = [
      ['vr_nazari_freedman_bayt', 0], ['vr_nazari_freedman_bayt', 1],
      ['vr_wingman_aerie_loft', 0],
      ['vr_unchained_dalabi_cot', 0], ['vr_unchained_dalabi_cot', 1],
      ['vr_tungang_mason_cell', 0],
      ['vr_runaway_freedman_cot', 0], ['vr_runaway_freedman_cot', 1]
    ];

    /* Ring A (r = 122..156 m, inside Middle Murus Ring II): Giant avenues + inner Freedmen's court clusters */
    var radiiGiant = [132.0, 212.0, 246.0];
    for (var rg = 0; rg < radiiGiant.length; rg++) {
      var radG = radiiGiant[rg];
      var stepAng = 29.0 / radG;
      var nSlots = Math.floor((Math.PI * 2) / stepAng);
      for (var gi = 0; gi < nSlots; gi++) {
        var aG = gi * stepAng + rg * 0.23;
        var gx = TW.KIPUKA_CX + Math.sin(aG) * radG;
        var gz = TW.KIPUKA_CZ - Math.cos(aG) * radG;
        if (Math.abs(gx) < 22 && (gz < -35 || gz > 125)) continue; /* keep north/south gate spines open */
        var hHash = KRAND.hash(9701, rg, gi);
        var pickG = giantPool[hHash % giantPool.length];
        var isVac = (rg === 2 && (gi % 7 === 2));
        addLot({
          key: pickG[0],
          v: pickG[1],
          x: gx,
          z: gz,
          ry: aG + Math.PI,
          district: 'middle',
          simId: 'stallwalls01',
          hero: false,
          vacant: isVac,
          progress: 0.35 + (hHash % 5) * 0.12
        });
      }
    }

    /* Protected Human-Scale Freedmen's Courts (`minDoorH >= 2.0 m`, 4.6 m intimate lanes) in 12 sheltered terrace pockets */
    var courtCenters = [
      [-138, -12, 'freedmen-west'],
      [138, -12, 'freedmen-east'],
      [-136, 74, 'freedmen-west'],
      [136, 74, 'freedmen-east'],
      [-95, 198, 'freedmen-south'],
      [95, 198, 'freedmen-south'],
      [-158, 162, 'freedmen-south'],
      [158, 162, 'freedmen-south'],
      [-196, 108, 'freedmen-west'],
      [196, 108, 'freedmen-east'],
      [-194, -48, 'freedmen-west'],
      [194, -48, 'freedmen-east']
    ];
    for (var ci = 0; ci < courtCenters.length; ci++) {
      var cc = courtCenters[ci];
      for (var row = -1; row <= 1; row++) {
        for (var col = -1; col <= 1; col++) {
          if (row === 0 && col === 0) continue;
          var fx = cc[0] + col * 15.2 + (row % 2) * 2.2;
          var fz = cc[1] + row * 15.0;
          var fh = KRAND.hash(9741, ci, row + 2, col + 2);
          var pickF = freedmanPool[fh % freedmanPool.length];
          var faceAng = Math.atan2(cc[0] - fx, cc[1] - fz);
          addLot({
            key: pickF[0],
            v: pickF[1],
            x: fx,
            z: fz,
            ry: faceAng,
            district: cc[2],
            simId: 'stallwalls01',
            hero: false,
            pad: 0.9
          });
        }
      }
    }

    /* ---- 6. T0 VEIL BASIN TERRACE II PADDY & MILLIPEDE HAMLET (tallwalls.veilbasin, target 500 pop) ---- */
    addLot({ key: 'vr_rille_arch_bridge', x: 8, z: -740, y: 1.4, span: 46.0, deckY: 12.8, ry: -0.096, district: 'veilbasin', simId: 'tallwalls.veilbasin', hero: true, allowWater: true, allowScarp: true, force: true, people: 0, why: 'Lower Clodosriba Paddy-Causeway Basalt Bridge' });
    addLot({ key: 'vr_paddy_watermill_granary', x: -38, z: -692, ry: 0, district: 'veilbasin', simId: 'tallwalls.veilbasin', hero: true, allowWater: true, people: 26, why: 'Veil Basin Plunge-Outflow Rice Watermill & Granary' });
    addLot({ key: 'vr_rille_barge_quay', x: 26, z: -688, ry: -Math.PI * 0.5, district: 'veilbasin', simId: 'tallwalls.veilbasin', hero: true, allowWater: true, people: 20, why: 'Lower Clodosriba Smuggler & Paddy Barge Quay' });
    addLot({ key: 'vr_tube_millipede_barn', x: 96, z: -718, ry: Math.PI, district: 'veilbasin', simId: 'tallwalls.veilbasin', hero: true, people: 28, why: 'Switchback-Foot Draught Millipede Tack & Pack Barn' });
    addLot({ key: 'vr_tube_millipede_barn', x: -112, z: -742, ry: 0, district: 'veilbasin', simId: 'tallwalls.veilbasin', hero: false, people: 26 });
    addLot({ key: 'vr_terrace_orchard_press', x: -72, z: -748, ry: 0, district: 'veilbasin', simId: 'tallwalls.veilbasin', hero: true, people: 22, why: 'Spray-Mist Giant-Lotus & Tamarillo Press' });
    addLot({ key: 'vr_boar_fern_fold', x: 74, z: -772, ry: Math.PI, district: 'veilbasin', simId: 'tallwalls.veilbasin', hero: true, people: 20, why: 'Tree-Fern & Acorn-Mast Boar Fold' });

    var veilCoords = [
      [-158, -725, 'vr_unchained_dalabi_cot', 0], [-192, -738, 'vr_nazari_freedman_bayt', 0],
      [-224, -752, 'vr_unchained_dalabi_cot', 1], [-145, -782, 'vr_giant_drum_roundhouse', 0],
      [-185, -792, 'vr_runaway_freedman_cot', 0], [-95, -805, 'vr_unchained_dalabi_cot', 0],
      [-48, -812, 'vr_nazari_freedman_bayt', 1], [58, -825, 'vr_giant_drum_roundhouse', 1],
      [104, -818, 'vr_unchained_dalabi_cot', 1], [148, -806, 'vr_runaway_freedman_cot', 1],
      [186, -792, 'vr_herder_ishigaki_cot', 0], [-128, -842, 'vr_charcoal_terrace_hut', 0],
      [-76, -856, 'vr_unchained_dalabi_cot', 0], [82, -868, 'vr_nazari_freedman_bayt', 0],
      [126, -862, 'vr_unchained_dalabi_cot', 1], [-164, -852, 'vr_runaway_freedman_cot', 0],
      [-208, -815, 'vr_giant_drum_roundhouse', 0], [168, -848, 'vr_tungang_mason_cell', 0],
      [-110, -895, 'vr_terrace_orchard_press', 0], [112, -905, 'vr_paddy_watermill_granary', 0]
    ];
    for (var vi2 = 0; vi2 < veilCoords.length; vi2++) {
      var vc = veilCoords[vi2];
      addLot({
        key: vc[2],
        v: vc[3],
        x: vc[0],
        z: vc[1],
        ry: (vi2 % 2 === 0 ? 0 : Math.PI) + (vi2 % 3 - 1) * 0.18,
        district: 'veilbasin',
        simId: 'tallwalls.veilbasin',
        hero: false,
        people: 18
      });
    }

    /* ---- 7. RECONCILE PRECINCT POPULATIONS TO EXACT CANONICAL TARGETS (1720, 420, 500) ---- */
    var targets = {
      'stallwalls01': TW.CENSUS_TARGET['stallwalls01'],
      'tallwalls.vrinemeton': TW.CENSUS_TARGET['tallwalls.vrinemeton'],
      'tallwalls.veilbasin': TW.CENSUS_TARGET['tallwalls.veilbasin']
    };
    var sums = { 'stallwalls01': 0, 'tallwalls.vrinemeton': 0, 'tallwalls.veilbasin': 0 };
    for (var li = 0; li < lots.length; li++) {
      if (lots[li].vacant || lots[li].people <= 0) continue;
      sums[lots[li].simId] = (sums[lots[li].simId] == null ? 0 : sums[lots[li].simId]) + lots[li].people;
    }
    var simKeys = Object.keys(targets);
    for (var sk = 0; sk < simKeys.length; sk++) {
      var sid = simKeys[sk];
      var cur = sums[sid];
      if (cur <= 0) continue;
      var ratio = targets[sid] / cur;
      var runSum = 0, sidLots = [];
      for (var lj = 0; lj < lots.length; lj++) {
        var b = lots[lj];
        if (b.simId !== sid || b.vacant || b.people <= 0) continue;
        b.people = Math.max(1, Math.round(b.people * ratio));
        runSum += b.people;
        sidLots.push(b);
      }
      var diff = targets[sid] - runSum, idxD = 0;
      while (diff !== 0 && sidLots.length > 0 && idxD < 2000) {
        var cand = sidLots[idxD % sidLots.length];
        if (diff > 0) { cand.people++; diff--; }
        else if (cand.people > 2) { cand.people--; diff++; }
        idxD++;
      }
    }

    var giantLots = 0, freedmanLots = 0;
    for (var lk = 0; lk < lots.length; lk++) {
      if (lots[lk].vacant) continue;
      if (lots[lk].scaleClass === 'freedman') freedmanLots++;
      else if (lots[lk].minDoorH >= 4.2) giantLots++;
    }

    cached = {
      lots: lots,
      ways: ways,
      space: space,
      floraClear: function (x, z, r) {
        var rr = r == null ? 2.0 : r;
        if (Math.hypot(x - TW.SKYLIGHT.x, z - TW.SKYLIGHT.z) < TW.SKYLIGHT.r + 1.5) return false;
        if (tallwallsWater(x, z).wet) return false;
        return floraBlock.query(x, z, rr).length === 0;
      },
      summary: {
        surfaceLots: lots.length,
        giantOrDualLots: giantLots,
        freedmanOnlyLots: freedmanLots,
        bySim: targets
      }
    };
    return cached;
  }

  return { get: build, DIMS: DIMS, obbAxes: obbAxes, obbOverlap: obbOverlap };
})();

if (typeof globalThis !== 'undefined') {
  globalThis.TW_CITY = TW_CITY;
}
