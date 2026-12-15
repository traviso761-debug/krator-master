/* ======================== Interior set: outlaw bands (staged) ========================
   STAGED, NOT YET LIVE (2026-12-14, W5 of core/region/PLAN-BANDIT-OUTFITS-AND-PROPS.md). The interiors pages bundle
   kits/interiors/src/*.js, adapters/runtime-adapter.js and every kits/interiors/sets/*.js (about 125 build runs each, by
   tools/reach.py), and a room culture 'outlaw-*' needs the 'outlaw' furniture culture, which no live bundle has yet. So
   this waits for the all-builds rebuild (TODO.md, "Ride along") with krator-master-furniture-outlaw.js beside it.
   WHERE EACH PART GOES AT THE REBUILD:
     1. This file, unchanged, to kits/interiors/sets/outlaw.js (the sets loader picks it up; it installs the chains, the
        four HQ room kinds and IX.pieceAllowed, below).
     2. kits/interiors/adapters/runtime-adapter.js, in the list entry KF.FURNS.map builds (the `return { key: A.key, ...`
        line): add   band: A.band || null, materials: A.materials ? A.materials.slice() : [],
     3. kits/interiors/src/45-placer.js, "1. FILTER", in the `base` filter after the setting test, add
          if (IX.pieceAllowed && !IX.pieceAllowed(d, room)) return false;
        and, so a band's room does not read as thin, count the shared culture as its own:
          report.own = base.filter(function (d) { return d.culture === room.culture || d.culture === (IX.OUTLAW_BAND && IX.OUTLAW_BAND[room.culture] ? 'outlaw' : null); }).length;
     4. kits/interiors/src/00-head.html and src-sets/00-head.html: the script tag for
        ../../catalog/krator-master-furniture-outlaw.js beside the other culture files.
     5. kits/yuni/src/59i-yu-glasseater-record.js, interior(): I.culture = 'outlaw-bf06' (GEMOD.interior's culture).
   Then rebuild the interiors pages with the catalog (TODO.md has the full list).
   THE CHAINS: one room culture per band, 'outlaw-<band>', its family ['outlaw', <host>, 'scrap', 'generic']: the HQ's
   shared pieces and the band's own rows first, then what the band took from the people it lives among, then scrap.
   IX.pieceAllowed keeps every band row ('band: BF-xx') to its own band's rooms (and out of everyone else's, the '*'
   fallback included), and keeps the Goldclaws' (BF-13) rooms free of iron and woven cloth.
   ====================================================================== */
(function (IX) {
  'use strict';
  if (!IX || !IX.CULTURE_FAMILY || IX.OUTLAW_BAND) return;

  /* band -> its host furniture culture(s): core/region/PLAN-BANDIT-OUTFITS-AND-PROPS.md and each band's camp plan */
  const HOSTS = {
    'BF-04': ['rustic'],                    /* Red-Chalk Reivers: highland farm-stead loot (kits/highlands) */
    'BF-05': ['dasri'],                     /* Salt-Thirsters: the kit's room culture saltthirster chains dasri, nomad */
    'BF-06': ['yuni-poor', 'yuni-common'],  /* Glass-Eaters: what runaways from Locus and Yuni kept */
    'BF-07': ['post-apoc'],                 /* Tin-Skulls: the kit's tinskull chain is scrap, post-apoc, nomad */
    'BF-08': ['fellgang'],                  /* thin evidence: sets/fellgang.js chains tungang, post-apoc */
    'BF-11': ['xanadu'],
    'BF-12': ['nomad', 'dasri'],            /* Dust-Devils: the kit's dustdevil chain is nomad, dasri */
    'BF-13': ['lizardmen'],                 /* Goldclaws: thin evidence (the kit default); the taboo below */
    'BF-14': ['eastabyss'],                 /* Ifrilen */
    'BF-16': ['eternian'],                  /* not built: ETMOD's culture */
    'BF-17': ['iziz'],                      /* not built: a guess, open */
    'PF-02': ['islander'],
    'PF-07': ['rustic'],
    'PF-08': ['rustic']
  };
  IX.OUTLAW_BAND = {};
  for (const b in HOSTS) {
    const rc = 'outlaw-' + b.toLowerCase().replace('-', '');
    IX.OUTLAW_BAND[rc] = b;
    if (!IX.CULTURE_FAMILY[rc]) IX.CULTURE_FAMILY[rc] = ['outlaw'].concat(HOSTS[b], ['scrap', 'generic']);
  }
  /* materials a band will not have in its rooms (catalog `materials` names): the Goldclaws, bronze and bone only */
  IX.OUTLAW_TABOO = { 'BF-13': ['metal', 'rustSteel', 'cloth'] };
  IX.pieceAllowed = function (d, room) {
    const band = IX.OUTLAW_BAND[room && room.culture];
    if (d.band && d.band !== band) return false;
    const taboo = band && IX.OUTLAW_TABOO[band];
    if (taboo && (d.materials || []).some(function (m) { return taboo.indexOf(m) >= 0; })) return false;
    return true;
  };

  /* the HQ slots that need a room of their own (core/camp/52-camp-outlaw-hq.js: boss, vault, cages, fence) */
  const SEATS = IX.SEAT_TYPES, ITEM = IX.ITEM_ROLES, SURFACE = IX.SURFACE_GROUP;
  const olKind = function (k, spec, alias, w) {
    if (!IX.PROGRAMS[k]) { IX.PROGRAMS[k] = spec; IX.KIND_ALIAS[k] = alias; IX.KIND_WEIGHT[k] = w || 1.6; }
  };
  olKind('ol_boss', {
    require: [{ need: "the boss's seat", types: ['chair', 'seating'], roles: ['throne'], n: 1 },
              { need: 'raid table', types: ['table'], n: 1 }],
    optional: [{ types: ['rack', 'storage', 'banner'], max: 3 }, { types: SEATS, max: 3 }, { types: ['brazier', 'lamp'], max: 2 }, { types: ['screen', 'art'], max: 1 }, SURFACE],
    extra: 5.5
  }, ['hall', 'audience', 'war_room', 'court'], 1.8);
  olKind('ol_vault', {
    require: [{ need: 'loot chests and strongboxes', types: ['storage'], roles: ITEM, n: 2 }],
    optional: [{ types: ['storage', 'stack', 'vessel'], max: 3 }, { types: ['rack'], max: 1 }, { types: ['lamp'], max: 1 }, SURFACE],
    extra: 4.0
  }, ['store', 'vault', 'treasury', 'strongroom', 'magazine'], 1.5);
  olKind('ol_cages', {
    require: [{ need: 'ransom cage or stocks', types: ['pen'], n: 1 }],
    optional: [{ types: ['pen'], max: 2 }, { types: SEATS, max: 1 }, { types: ['brazier', 'lamp'], max: 1 }, { types: ['storage', 'vessel'], max: 1 }],
    extra: 4.5
  }, ['cell', 'guard', 'yard', 'store'], 1.4);
  olKind('ol_fence', {
    require: [{ need: "the fence's counter or booth", types: ['counter', 'stall'], n: 1 },
              { need: 'toll steelyard or scales', types: ['workstation'], n: 1 }],
    optional: [{ types: ['table'], max: 1 }, { types: ['storage', 'shelf', 'rack'], max: 3 }, { types: SEATS, max: 2 }, { types: ['lamp', 'brazier'], max: 1 }, SURFACE],
    extra: 5.0
  }, ['shop', 'market', 'store', 'tavern'], 1.6);
})(typeof KratorInteriors === 'undefined' ? null : KratorInteriors);
