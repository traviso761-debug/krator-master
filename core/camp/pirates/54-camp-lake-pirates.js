/* ==================== core/camp pirates 54: the lake pirates' rows (plain data, [G data]) ==================== */
/* PF-07 the Lake Reavers of Lake Serai and PF-08 the Bargewreckers of Jimjam's Lake (core/region/BANDITS-PIRATES-BOUNTIES-
   SCOPE.md section 3; core/camp/PLAN-PIRATE-COVE.md). Opt-in, loaded only by a page or test that wants the lake pirates
   (it sits outside core/camp's numbered fragments so no other camp page takes it):
     KCAMP.CULTURES.lake_reavers   a skiff post of the Reavers: band 8-16, a naust, felt tents of the Free Clans, a ward
                                   booth; KCAMP.outlawCamp places it out of sight of the shore road
     KCAMP.CULTURES.bargewreckers  a Bargewreckers' reed post: band 8-16, reed huts and a sunk skiff's berth
     KCAMP.lakePirates.LAKE_REAVERS, .BARGEWRECKERS   the factions' cove options (fills, kit slots, faces, hulls by stage,
                                   goods, hazards), merged into KCAMP.pirateCove by .cove(faction, o) */
(function () {
  'use strict';
  var row = function (p, chief, sleep, extra) {
    var kind = function (k) {
      if (k === p + 'post_chief') return 'chief';
      if (k === p + 'post_tent') return 'sleep';
      if (k === p + 'post_cache') return 'council';
      if (k === p + 'post_berth') return 'pen';
      return null;
    };
    var pending = {};
    pending[p + 'post_chief'] = {w: 6, d: 4, h: 3, what: chief};
    pending[p + 'post_tent'] = {w: 3.6, d: 3.2, h: 2.4, what: sleep};
    pending[p + 'post_cache'] = {w: 3, d: 3, h: 1.8, what: 'the post\'s cache'};
    pending[p + 'post_berth'] = {w: 18, d: 6, h: 1.2, what: 'a berth for the post\'s skiff'};
    var R = {
      kind: kind, households: {}, household: [3, 5], chiefHousehold: [2, 4], sleepers: [2, 3],
      work: {}, elderShare: 0, mountsPer: 0, wind: [0.7071, 0.7071], formation: 'ring',
      band: [8, 16], idle: [['rower', 0.8], ['scout', 0.2]],
      program: {tents: [{key: p + 'post_chief', n: 1}, {key: p + 'post_tent', n: 5}, {key: p + 'post_cache', n: 1}],
                pens: [{key: p + 'post_berth', n: 1}]},
      pending: pending
    };
    R.households[p + 'post_chief'] = 1;
    R.work[p + 'post_cache'] = {role: 'quartermaster', n: 1};
    R.work[p + 'post_berth'] = {role: 'boatkeeper', n: 1};
    Object.keys(extra || {}).forEach(function (k) { R[k] = extra[k]; });
    return R;
  };
  KCAMP.CULTURES.lake_reavers = row('lr_', 'the post-steersman\'s naust', 'a Free Clan felt tent');
  KCAMP.CULTURES.bargewreckers = row('bw_', 'the post-holder\'s reed hut', 'a reed hut');

  /* hulls by stage: [kind, len, beam] (PLAN-LAKE-REAVERS.md section 5; PLAN-BARGEWRECKERS.md section 5) */
  var LYE = ['lr_lyeboat', 16, 3.4], LIGHTER = ['lr_lighter', 24, 6.5], USKA = ['bw_uska', 11, 2.4], RAFT = ['bw_breakraft', 9, 4];
  var hulls = function (list) { return list.map(function (h, i) { return {id: h[0] + '.' + i, kind: h[0], len: h[1], beam: h[2]}; }); };
  var LAKE_REAVERS = {
    faction: 'PF-07', prefix: 'lr_', fenceAt: 'landing', lookouts: 2,
    fills: {boss: {fill: 'piece', key: 'lr_oarhall'}, vault: {fill: 'room', house: 'lr_oarhall', room: 'cellar'},
            store: {fill: 'piece', key: 'lr_tenthshed'}, cages: {fill: 'piece', key: 'lr_hostagehulk'},
            fence: {fill: 'piece', key: 'lr_wardbooth'}, forge: {fill: 'piece', key: 'lr_discfoundry'},
            beds: {fill: 'piece', key: 'lr_naust'}, mounts: {fill: 'piece', key: 'lr_naust'},
            lookouts: {fill: 'piece', key: 'lr_mastlook'}, gate: {fill: 'piece', key: 'lr_landing'},
            tribute: {fill: 'piece', key: 'lr_wardpost'}},
    hazards: {forge: {kind: 'fume', gap: 25}},
    kit: [{kind: 'lr_seasonstone', need: {area: 12}}, {kind: 'lr_steelyard', need: {area: 16}},
          {kind: 'lr_drowningstone', need: {area: 8}}, {kind: 'lr_sodapans', need: {area: 60}, hazard: {kind: 'lye', gap: 12}}],
    goods: {bronze: 400, tar: 300}, density: {bronze: 8800, tar: 1000},
    hulls: {foothold: hulls([LYE]), established: hulls([LYE, LYE, LIGHTER]), surge: hulls([LIGHTER]),
            shattered: hulls([]), unmasked: hulls([LYE, LYE, LIGHTER])}
  };
  var BARGEWRECKERS = {
    faction: 'PF-08', prefix: 'bw_', cagesAshore: false, fenceAt: 'landing', lookouts: 2,
    fills: {boss: {fill: 'room', house: 'bw_speakerhouse', room: 'warm'}, vault: {fill: 'piece', key: 'bw_cellarvault'},
            store: {fill: 'room', house: 'bw_fishhouse', room: 'store'}, cages: {fill: 'piece', key: 'bw_sinkpen'},
            fence: {fill: 'piece', key: 'bw_breakyard'}, forge: {fill: 'piece', key: 'bw_smokeforge'},
            beds: {fill: 'room', house: 'bw_fishhouse', room: 'sleep'}, mounts: {fill: 'piece', key: 'bw_reedberth'},
            lookouts: {fill: 'piece', key: 'bw_belfry'}, gate: {fill: 'piece', key: 'bw_jetty'},
            tribute: {fill: 'piece', key: 'bw_tells'}},
    /* the faces a masked hamlet wears: what the shore sees */
    faces: {vault: {fill: 'piece', key: 'bw_cellar_face'}, forge: {fill: 'piece', key: 'bw_smokehouse'},
            cages: {fill: 'piece', key: 'bw_fishpen'}, lookouts: {fill: 'piece', key: 'bw_chapelbell'},
            bw_armsloft: {fill: 'piece', key: 'bw_netloft'}},
    hazards: {forge: {kind: 'fire', gap: 18}},
    kit: [{kind: 'bw_armsloft', need: {area: 20}}, {kind: 'bw_thingring', need: {area: 40}}],
    goods: {fish: 900, salt: 300}, density: {fish: 600, salt: 1200},
    hulls: {foothold: hulls([USKA, USKA]), established: hulls([USKA, USKA, USKA, RAFT]), surge: hulls([USKA]),
            unmasked: hulls([USKA, USKA, USKA, RAFT]), shattered: hulls([])}
  };
  var cove = function (F, o) {
    var q = {}; Object.keys(F).forEach(function (k) { if (k !== 'hulls') q[k] = F[k]; });
    Object.keys(o || {}).forEach(function (k) { q[k] = o[k]; });
    var stage = q.stage || 'established';
    if (!q.hulls) q.hulls = (F.hulls[stage] || F.hulls.established);
    return KCAMP.pirateCove(q);
  };
  KCAMP.lakePirates = {LAKE_REAVERS: LAKE_REAVERS, BARGEWRECKERS: BARGEWRECKERS, cove: cove};
})();
