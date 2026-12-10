/* ==================== core/hamlet ext 25: the Iziz Vernacular's desert rows (plain data, [G data]; opt-in) ==================== */
/* The Empire's settlers in the Bowl and the eastern desert (kits/iziz-vernacular/PLAN-DESERT.md, step D4): three rows, one a site,
   on the desert tier's houses fixed to that site (kits/iziz-vernacular/extra/88u: vern_dz_<site>_<wealth>, the modular desert
   houses with the frame and occupant drawn from that site's menus), the village shrine and the Vernacular's services, and the
   desert tier's well house (88v) at the works. A host names the row for the ground it stands on:
     iziz_desert_oasis     date gardens and resin groves round a qanat (Mantis's estates, Kolli): `farming`, `incense`
     iziz_desert_salt      the Bowl's flats (kershef walls): `salt`
     iziz_desert_redrock   the eastern desert's red rock (ledge rooms, rubble walls): `ranch`, `farming`
   Every key is in kits/kits-manifest.json (the iziz-vernacular kit): a host answers dims(key) from it.
   Opt-in (an ext/ fragment): the pages that pool core/hamlet's own fragments, and 21-hamlet-iziz.js's iziz row, do not change.
   Listed after 20-hamlet-cultures.js. node core/hamlet/ext/test-hamlet-iziz-desert.js */
(function () {
  var C = KHAMLET.CULTURES = KHAMLET.CULTURES || {};
  var base = function (site) {
    return {
      kit: 'iziz', household: 5, workShare: 0.45, slopeMax: 0.2,
      religious: 'vern_shrine_small', civic: 'vern_watch_house', general: 'vern_shops', food: 'vern_provisioner', warehouse: 'vern_silos',
      services: {religious: 2, civic: 3, general: 3, food: 3, warehouse: 3},
      houses: {
        poor: [['vern_dz_' + site + '_poor', 1, 1]],
        middling: [['vern_dz_' + site + '_middle', 1, 2], ['vern_dz_' + site + '_middle', 2, 1]],
        head: [['vern_dz_' + site + '_rich', 1, 1]],
        middlingShare: 0.3
      },
      site: site
    };
  };
  var oasis = base('oasis'), salt = base('salt'), red = base('redrock');
  oasis.works = {
    farming: [{key: 'vern_dz_oasis_middle', jobs: 6, share: 0.55}, {key: 'vern_well_house', jobs: 4, share: 0.3}, {key: 'vern_silos', jobs: 5, share: 0.15}],
    incense: [{key: 'vern_dz_oasis_middle', jobs: 8, share: 0.6}, {key: 'vern_dz_oasis_poor', jobs: 3, share: 0.25}, {key: 'vern_well_house', jobs: 4, share: 0.15}]
  };
  oasis.focusJobs = {farming: 80, incense: 110};
  oasis.reach = {farming: 400, incense: 1400};
  salt.works = {
    salt: [{key: 'vern_dz_salt_poor', jobs: 4, share: 0.7}, {key: 'vern_silos', jobs: 5, share: 0.15}, {key: 'vern_well_house', jobs: 3, share: 0.15}]
  };
  salt.focusJobs = {salt: 60};
  salt.reach = {salt: 300};
  red.works = {
    ranch: [{key: 'vern_dz_redrock_middle', jobs: 6, share: 0.5}, {key: 'vern_pens', jobs: 3, share: 0.3}, {key: 'vern_well_house', jobs: 3, share: 0.2}],
    farming: [{key: 'vern_dz_redrock_middle', jobs: 6, share: 0.6}, {key: 'vern_well_house', jobs: 4, share: 0.4}]
  };
  red.focusJobs = {ranch: 45, farming: 60};
  red.reach = {ranch: 520, farming: 380};
  C.iziz_desert_oasis = oasis; C.iziz_desert_salt = salt; C.iziz_desert_redrock = red;
})();
