// core/region/data/south-join.js — SOUTH_JOIN [G data]: composes all 6 Southern & Rift tunes into one live
// region valley (Xanadu + Longsong EAST_RIFT -> Catch -> Bowl -> Stalker -> West Rift WR_TUNE -> Lizardmen LZ_TUNE)
// and exports a compact JSON summary for Godot (`godot/data/sim/south_integration_sim.json`).
var SOUTH_JOIN = (function () {
  'use strict';
  const J = {};

  function cloneJson(x) {
    return x == null ? x : JSON.parse(JSON.stringify(x));
  }

  /**
   * Composes the 6 Southern tunes in canonical chain order and merges LZ_TUNE autarkic settlements,
   * Allotment logistics, hostile diplomatic relations, and Marches/Golden Tears raids.
   */
  J.valley = function (Px, Pl, o) {
    o = o || {};
    if (typeof EAST_RIFT === 'undefined' || typeof CATCH_TUNE === 'undefined' ||
        typeof BOWL_TUNE === 'undefined' || typeof STALKER_TUNE === 'undefined' ||
        typeof WR_TUNE === 'undefined' || typeof LZ_TUNE === 'undefined') {
      throw new Error('SOUTH_JOIN: all 6 tune globals (EAST_RIFT, CATCH_TUNE, BOWL_TUNE, STALKER_TUNE, WR_TUNE, LZ_TUNE) must be loaded');
    }

    const V1 = EAST_RIFT.valley(Px, Pl, { scale: (o.scale == null ? 200 : o.scale), lsScale: (o.lsScale == null ? 50 : o.lsScale) });
    const V2 = CATCH_TUNE.join(V1, {});
    const V3 = BOWL_TUNE.join(V2, { gxPlaced: !!o.gxPlaced, scale: o.bowlScale });
    const V4 = STALKER_TUNE.join(V3, {});
    const V5 = WR_TUNE.join(V4, {
      slice: o.wrSlice || 'full',
      cityScale: (o.cityScale == null ? 250 : o.cityScale),
      townScale: (o.townScale == null ? 100 : o.townScale),
      villageScale: (o.villageScale == null ? 50 : o.villageScale),
      bulkScale: (o.bulkScale == null ? 500 : o.bulkScale)
    });

    const lzOpts = {
      allot: o.allot !== false,
      raids: o.raids === false ? false : { offMap: false },
      plannedSites: !!o.plannedSites
    };
    if (o.lzScale != null) lzOpts.scale = o.lzScale;
    if (o.lzBulk != null) lzOpts.bulk = o.lzBulk;
    const L = LZ_TUNE.valley(lzOpts);

    const ids = new Set(V5.settlements.map(function (s) { return s.id; }));
    const clash = L.settlements.filter(function (s) { return ids.has(s.id); }).map(function (s) { return s.id; });
    if (clash.length) {
      throw new Error('SOUTH_JOIN: settlement IDs collide with LZ_TUNE: ' + clash.join(', '));
    }

    const unitEquiv = function (u) { return (u === 'ea' || u === 'piece') ? 'piece' : u; };
    const goods = Object.assign({}, V5.goods);
    Object.keys(L.goods).forEach(function (g) {
      if (goods[g] && unitEquiv(goods[g].unit) !== unitEquiv(L.goods[g].unit)) {
        throw new Error('SOUTH_JOIN: good ' + g + ' unit mismatch: ' + goods[g].unit + ' vs ' + L.goods[g].unit);
      }
      goods[g] = goods[g] || L.goods[g];
    });

    const factions = V5.factions.concat(L.factions.filter(function (f) {
      return !V5.factions.some(function (x) { return x.id === f.id; });
    }));
    const lzId = LZ_TUNE.faction.id;
    const relations = V5.relations.concat(
      V5.factions
        .filter(function (f) { return f.id !== lzId; })
        .map(function (f) { return { a: lzId, b: f.id, stance: 'hostile' }; })
    );

    const V = Object.assign({}, V5, {
      goods: goods,
      factions: factions,
      relations: relations,
      settlements: V5.settlements.concat(L.settlements),
      metallurgy: { lizardmen: cloneJson(LZ_TUNE.metallurgy || {}) },
      tunes: ['EAST_RIFT', 'CATCH_TUNE', 'BOWL_TUNE', 'STALKER_TUNE', 'WR_TUNE', 'LZ_TUNE']
    });

    if (L.allot) {
      V.allot = L.allot;
    }
    if (L.raids) {
      const miss = L.raids.targets.filter(function (t) { return !ids.has(t.id); }).map(function (t) { return t.id; });
      if (miss.length) {
        throw new Error('SOUTH_JOIN: raid targets missing from base valley: ' + miss.join(', '));
      }
      V.raids = L.raids;
    }

    const lzIds = new Set(L.settlements.map(function (s) { return s.id; }));
    const badRoad = V.roads.find(function (r) {
      if (lzIds.has(r.from) || lzIds.has(r.to)) return true;
      return Array.isArray(r.stops) && r.stops.some(function (st) { return lzIds.has(st); });
    });
    if (badRoad) {
      throw new Error('SOUTH_JOIN: commercial road touches autarkic Lizardman settlement: ' + badRoad.id);
    }

    return V;
  };

  /**
   * Produces a clean JSON summary for Godot (`godot/data/sim/south_integration_sim.json`).
   */
  J.exportGodot = function (V, runRes) {
    runRes = runRes || {};
    const S = runRes.S || {};
    const trade = runRes.trade || {};
    const ledger = runRes.ledger || { ok: false, problems: [] };
    const cgRoad = (V.roads || []).find(function (r) { return r.id === 'caravan.great'; }) || {};
    const cgRep = trade['caravan.great'] || {};
    const lzIds = new Set(
      LZ_TUNE.places.map(function (p) { return p.key; }).concat(
        (V.settlements || []).filter(function (s) { return s && s.faction === 'lizardmen'; }).map(function (s) { return s.id; })
      )
    );
    const raidsDone = ((S.raiding || {}).raids || []).filter(function (r) { return !!r.band; });
    const allotLoads = ((S.allot || {}).loads || []).length;

    const cleanNum = function (v) {
      const n = Number(v);
      return Number.isFinite(n) ? Math.round(n * 1000) / 1000 : 0;
    };

    const settlements = (V.settlements || []).map(function (s) {
      return {
        id: s.id,
        name: s.name || s.id,
        faction: s.faction || 'unknown',
        pop: Math.round(Number(s.people) || 0),
        x: cleanNum(s.x),
        z: cleanNum(s.z)
      };
    });

    const roads = (V.roads || []).map(function (r) {
      return {
        id: r.id || '',
        from: r.from || ((r.stops && r.stops[0]) || ''),
        to: r.to || ((r.stops && r.stops[r.stops.length - 1]) || ''),
        stops: Array.isArray(r.stops) ? r.stops.slice() : [],
        kind: r.kind || (r.stops ? 'caravan' : 'road')
      };
    });

    return {
      format: 'krator-south-sim',
      version: 1,
      days: runRes.days || 0,
      tunes: (V.tunes || []).slice(),
      metallurgy: cloneJson(V.metallurgy || {}),
      counts: {
        settlements: settlements.length,
        roads: roads.length,
        caravans: roads.filter(function (r) { return r.stops.length > 1; }).length,
        factions: (V.factions || []).length,
        lizardmen_settlements: settlements.filter(function (s) { return lzIds.has(s.id); }).length,
        allot_loads: allotLoads,
        raids_completed: raidsDone.length,
        problems: (S.problems || []).length
      },
      factions: (V.factions || []).map(function (f) { return { id: f.id, name: f.name || f.id }; }),
      great_caravan: {
        id: cgRoad.id || 'caravan.great',
        stops: Array.isArray(cgRoad.stops) ? cgRoad.stops.slice() : [],
        leg_count: Array.isArray(cgRoad.stops) && cgRoad.stops.length > 1 ? cgRoad.stops.length - 1 : 0,
        landed: cloneJson(cgRep.landed || {})
      },
      lizardmen: {
        settlement_ids: settlements.filter(function (s) { return lzIds.has(s.id); }).map(function (s) { return s.id; }),
        allot_loads: allotLoads,
        raids_completed: raidsDone.length,
        raid_targets: Array.from(new Set(raidsDone.map(function (r) { return r.target; })))
      },
      ledger_balance: {
        balanced: !!ledger.ok,
        problem_count: Array.isArray(ledger.problems) ? ledger.problems.length : 0
      },
      settlements: settlements,
      roads: roads
    };
  };

  if (typeof module !== 'undefined' && module.exports) {
    module.exports = J;
  }
  return J;
})();
