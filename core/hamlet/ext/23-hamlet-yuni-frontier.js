/* ==================== core/hamlet ext 23: the Yuni frontier row (plain data, [G data]; opt-in) ==================== */
/* The Yuni settlers of the SE basin (Loom-Chasms, Slabfields, Siphon Pits): the frontier tier of the Yuni kit
   (kits/yuni/PLAN-FRONTIER.md; kits/yuni/src/59f-59h, YFMOD on core/modhouse; the owner, 2026-12-09). Keys are the frontier
   ASSETs (yu_fr_poor a claim, yu_fr_middle a homestead, yu_fr_rich a big house, yu_fr_civic a Gaudi civic building); their
   w and d are YFMOD.LOT, their h the ASSET's. The kit draws through the Yuni engine, which the biome pages do not carry (the
   owner: they do not bundle the kit), so there every key is a declared box (`pending`) and the host draws a stand-in; a page
   that reads the kit answers dims(key) and draws the variant `frontier` names. `frontier.occupant[focus]` is who works the
   focus, `frontier.variant` the ASSET variant that draws each occupant or civic building (59h: occupant OCC[v % 5], rich
   OCC[v % 4], civic CIVIC[v % 4]), `frontier.site` the ground's material (basalt sod roofs, loess flat roofs and dugouts,
   tuff). Opt-in (an ext/ fragment) beside ext/21's Yuni row, which stays the colonists' town row. Listed after
   20-hamlet-cultures.js. node core/hamlet/ext/test-hamlet-yuni-frontier.js */
KHAMLET.CULTURES.yuni_frontier = {
  kit: 'yuni', household: 6, workShare: 0.5, slopeMax: 0.25,
  religious: 'yu_fr_civic', civic: 'yu_fr_civic', general: 'yu_fr_civic', food: 'yu_fr_civic', warehouse: 'yu_fr_civic',
  services: {religious: 6, civic: 6, general: 8, food: 10, warehouse: 5},
  houses: {
    poor: [['yu_fr_poor', 1, 1]],
    middling: [['yu_fr_middle', 1, 1]],
    head: [['yu_fr_rich', 1, 1]],
    middlingShare: 0.3
  },
  works: {
    farming: [{key: 'yu_fr_middle', jobs: 6, share: 0.75}, {key: 'yu_fr_civic', jobs: 4, share: 0.25}],
    ranch: [{key: 'yu_fr_middle', jobs: 5, share: 0.8}, {key: 'yu_fr_poor', jobs: 3, share: 0.2}],
    salt: [{key: 'yu_fr_poor', jobs: 4, share: 0.85}, {key: 'yu_fr_civic', jobs: 3, share: 0.15}]
  },
  focusJobs: {farming: 60, ranch: 30, salt: 30},
  reach: {farming: 450, ranch: 520, salt: 600},
  pending: {
    'yu_fr_poor': {w: 14.4, d: 13.2, h: 5, what: 'a frontier claim: a dugout, corbel hut or one-cell claim (kits/yuni 59h)'},
    'yu_fr_middle': {w: 16.8, d: 15.6, h: 7, what: 'a frontier homestead: a longhouse or compound of cells (kits/yuni 59h)'},
    'yu_fr_rich': {w: 20.4, d: 18, h: 8, what: 'a frontier big house: a tower-house with wings, glass in its windows (kits/yuni 59h)'},
    'yu_fr_civic': {w: 21.6, d: 19.2, h: 8, what: 'a frontier civic building with Gaudi work: waypost, granary, hall or waystation (kits/yuni 59h)'}
  },
  frontier: {
    occupant: {farming: 'farmer', ranch: 'herder', salt: 'salt'},
    variant: {
      occupant: {farmer: 0, herder: 1, roper: 2, outlaw: 3, salt: 4},
      civic: {religious: 2, civic: 0, general: 3, food: 3, warehouse: 1, farming: 1, salt: 0}
    },
    site: {farming: 'loess', ranch: 'basalt', salt: 'basalt'}
  }
};
