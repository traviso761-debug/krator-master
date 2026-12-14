/* ==================== core/hamlet ext 29: the Free Dasri row (plain data, [G data]; opt-in) ==================== */
/* The Free Dasri's villages in the northern desert (Nomad Country, the Shade road; lore/PLAN-DASRI-SPLIT.md section 4, step V0):
   Starfall (W1, saltpeter), Horsewell (W2, horses) and Saltcross (W3, salt), each about 450 people. The Free Dasri are not
   urban: a village is a scatter of wickiups and black tents round a brush corral, a dance ground and an agave roasting pit,
   with the Bowl's mudbrick store-houses bought or copied for the grain and the salt. Keys are the Dust-Devils kit's defs
   (kits/dust-devils, `ddv-<id>`: the same people's camp pieces, drawn standing) and three of the Dasri kit's village pieces
   (kits/dasri `ds_vil_*`, in kits/kits-manifest.json). The Dust-Devils kit is not captured into the manifest yet (its Godot
   step is paused), so its boxes are `pending` here, at the footprints of DDVFIX.PIECES; KHAMLET.DSF.dims answers every key,
   so a host that passes it as spec.dims gets nothing pending.
   Foci: the shared `ranch` and `salt`, and the row's own `saltpeter`: the caliche and cave earth leached under brush shades
   (the ramadas), the liquor boiled down in the salt shed's pans, the smith's forge for the powder trade's tools.
   Opt-in (an ext/ fragment): the pages that pool core/hamlet's own fragments do not change. Listed after 20-hamlet-cultures.js.
   node core/hamlet/ext/test-hamlet-dasri-free.js */
KHAMLET.CULTURES.dasri_free = {
  kit: 'dust-devils', household: 5, workShare: 0.5, slopeMax: 0.25,
  religious: 'ddv-dance', civic: 'ddv-ramada', general: 'ddv-trade', food: 'ddv-roastpit', warehouse: 'ds_vil_granary',
  services: {religious: 1, civic: 2, general: 2, food: 3, warehouse: 2},
  houses: {
    poor: [['ddv-wickiup', 1, 1]],
    middling: [['ddv-blacktent', 1, 1]],
    head: [['ddv-blacktent', 1, 1]],
    middlingShare: 0.25
  },
  works: {
    ranch: [{key: 'ddv-remuda', jobs: 8, share: 0.75}, {key: 'ds_vil_saqiya_well', jobs: 3, share: 0.25}],
    salt: [{key: 'ds_vil_salt_shed', jobs: 10, share: 0.8}, {key: 'ddv-ramada', jobs: 5, share: 0.2}],
    saltpeter: [{key: 'ddv-ramada', jobs: 6, share: 0.5}, {key: 'ds_vil_salt_shed', jobs: 8, share: 0.35}, {key: 'ddv-forge', jobs: 4, share: 0.15}]
  },
  focusJobs: {ranch: 205, salt: 200, saltpeter: 205},
  reach: {ranch: 900, salt: 400, saltpeter: 600},
  /* the Dasri kit's pieces at the manifest's boxes (w, d, h), for a host without it */
  boxes: {
    ds_vil_granary: {w: 8.4, d: 7.6, h: 6.4}, ds_vil_saqiya_well: {w: 9.8, d: 9.8, h: 5.8}, ds_vil_salt_shed: {w: 12.4, d: 9.6, h: 5.6}
  },
  /* the Dust-Devils kit's defs at DDVFIX.PIECES' footprints: pending until the kit is in the manifest */
  pending: {
    'ddv-wickiup': {w: 6.4, d: 6.4, h: 3}, 'ddv-blacktent': {w: 11, d: 7.4, h: 3.2}, 'ddv-ramada': {w: 7, d: 5, h: 3},
    'ddv-trade': {w: 7, d: 6, h: 3.2}, 'ddv-roastpit': {w: 7, d: 7, h: 1.2}, 'ddv-dance': {w: 16, d: 16, h: 2.2},
    'ddv-remuda': {w: 26, d: 26, h: 2}, 'ddv-forge': {w: 7, d: 6, h: 3}
  }
};
KHAMLET.DSF = (function () {
  var row = KHAMLET.CULTURES.dasri_free;
  function dims(key) { var b = row.pending[key] || row.boxes[key]; return b ? {w: b.w, d: b.d, h: b.h} : null; }
  return {dims: dims};
})();
