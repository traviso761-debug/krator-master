/* core/names 36: which naming record a people or a culture id takes  [G data]

   KNAMES.FOR_PEOPLE[peopleId]  -> a naming record id (from each record's `peoples`, the first record that lists the people)
   KNAMES.FOR_CULTURE[id]       -> a naming record id, for the culture ids the sim, the kits and the factions use
                                   (SIM.faction's `culture`, an actor's `culture`, a building kit's catalog culture)
   KNAMES.forCulture(id)        -> the record id, or null: a record's own id, then FOR_CULTURE, then FOR_PEOPLE; an id with a
                                   suffix (`yuni-court`, `xanadu-row`) falls back to its stem (`yuni`, `xanadu`)

   A culture with no tongue on record (the Ancients' buildings, `generic`, `scrap`, `post-apoc`) maps to nothing: the caller
   picks the people's own culture, or leaves the person unnamed. The Fleet-born, the Shore-kin and Hueru-Kuran keep their own
   generators (tools/names/crook_ria.py, settlements/fleetborn-cove/src/41-fcove-names.js), so they map to nothing here. */
(function (root) {
  'use strict';
  var KNAMES = root.KNAMES;
  var F = {
    izani: 'izani', iziz: 'izani', 'iziz-old': 'izani', 'iziz-vernacular': 'izani', talia: 'izani', talei: 'izani', marr: 'izani',
    dilihan: 'dilihan', 'dilihan-handu': 'dilihan',
    republic: 'republic', republican: 'republic', iron_republic: 'republic',
    rustic: 'freeclans', rustic_clansmen: 'freeclans', freeclans: 'freeclans',
    voth: 'chichani', vothic: 'chichani', chichani: 'chichani',
    vinvolk: 'drumtorus', rinkvolk: 'drumtorus', voth_arcologies: 'drumtorus',
    'beast-rider': 'riders', beast_riders: 'riders', riders: 'riders',
    hykkousoi: 'hykkousoi',
    islander: 'islanders', islander_east: 'islanders', islanders: 'islanders', islander_west: 'islanders_w', islanders_w: 'islanders_w',
    xanadu: 'xanadu', qiblai: 'xanadu', 'qiblai-estate': 'xanadu', tears: 'xanadu', order: 'orders', orders: 'orders',
    yuni: 'yuni', geomancers: 'yuni', locus: 'yuni', historians: 'historians',
    dalab: 'dalab', dalabites: 'dalab', giants: 'dalab',
    zeijani: 'zeijani', ashnomad: 'ashnomads', ashnomads: 'ashnomads', dasri: 'dasri', tabist: 'tabist', tabisti: 'tabist',
    scyvoi: 'borunsa', borunsa: 'borunsa', jimjam: 'jimjam', hum: 'hum', coyote: 'coyote', coyote_men: 'coyote',
    tungang: 'tungang', fellgang: 'fellgang', fellgangs: 'fellgang', wildcat: 'fellgang', glazier: 'glaziers', glaziers: 'glaziers',
    khaayken: 'khaayken', yeti: 'khaayken', talovolci: 'talovolci', free_giants: 'talovolci',
    eternian: 'eternian', farside: 'farside', yusar: 'yusar', hayrant: 'hayrant', matok: 'matok', bandits: 'matok',
    shumari: 'shumari', painted: 'paintedmen', painted_men: 'paintedmen', paintedmen: 'paintedmen', kimr: 'kimr',
    ria: 'lowria', lowria: 'lowria', 'low-ria': 'lowria', highria: 'highria', 'high-ria': 'highria',
    kulaneva: 'kulaneva', kulanewa: 'kulaneva', ikki: 'kulaneva', sumitoka: 'sumitoka', 'mo-veche': 'sumitoka', moveche: 'sumitoka',
    molu: 'moluche', moluche: 'moluche', yonni: 'yonni', 'dzagh-vardzi': 'dzagh', dzagh: 'dzagh', frogmen: 'frogmen',
    lizardmen: 'lizardmen', screamer: 'screamers', screamers: 'screamers', hushkin: 'hushkin', hush_kin: 'hushkin',
    sasquatch: 'sasquatch', tiguantin: 'tiguantin', timpar: 'timpar', timpar_kuran: 'timpar', nazari: 'nazari',
    /* the names session, 2026-12-03: the catalog and kit culture ids that had no record (PROPOSAL-NAMES.md: the desert nomads are the Dasrī,
       Korona names in the Hum; Pylon is Iziz's vassal as Talia and Marr are; the SW arcologies' packs are the Vinvolk and Rinkvolk;
       the Beacon is a colour Order) */
    guari: 'tiguantin', qori: 'tiguantin', 'hill-talei': 'hilltalei', hill_talei: 'hilltalei', hilltalei: 'hilltalei', ausari: 'hilltalei',
    nomad: 'dasri_free', 'desert-nomads': 'dasri_free', desert_nomads: 'dasri_free', dasri_free: 'dasri_free', 'free-dasri': 'dasri_free', 'dust-devils': 'dasri_free', dustdevil: 'dasri_free',  /* the Free Dasri: Travis, 2026-12-14 (lore/PLAN-DASRI-SPLIT.md) */
    'ash-nomads': 'ashnomads', ash_nomads: 'ashnomads',
    korona: 'hum', pylon: 'izani', geomancer: 'yuni', 'sw-arcology': 'drumtorus', beacon: 'orders',
    /* the owner, 2026-12-04: the Arch Tribes and the Hill People (Hilmanisht); 2026-12-13: the Arch Tribes speak Ki-Aatzi, not Tok Asi */
    archtribes: 'archtribes', arch_tribes: 'archtribes', 'arch-tribes': 'archtribes', arch: 'archtribes', olasi: 'archtribes', 'ol-asi': 'archtribes', tokasi: 'archtribes', aatzi: 'archtribes', 'ba-aatzi': 'archtribes', baaatzi: 'archtribes', 'ki-aatzi': 'archtribes',
    hillmen: 'hillmen', hill_people: 'hillmen', 'hill-people': 'hillmen', hilmane: 'hillmen', 'hilmanë': 'hillmen', hilmanisht: 'hillmen',
    /* the owner, 2026-12-04: the Eastern Abyssal people and the Reed Lake people are Tabisti; Port Mira and the Hookfleet use Izani
       primarily; the pirates and Mantis are mixes (KNAMES.MIX below), Izani their first tongue where one id must stand for all */
    eastabyss: 'tabist', 'eastern-abyssal': 'tabist', eastern_abyssal: 'tabist', reedlake: 'tabist', 'reed-lake': 'tabist', reed_lake: 'tabist',
    'port-mira': 'izani', port_mira: 'izani', mira: 'izani', hookfleet: 'izani', pirates: 'izani', pirate: 'izani',
    mantis: 'izani', 'mantis-bowl': 'izani',
    /* the owner, 2026-12-04: Voth's vassals speak Komm (kits/sw-arcology's pack; Drum's vothic_sector builds in it) */
    'voth-vassal': 'vothvassal', voth_vassal: 'vothvassal', 'voth-vassals': 'vothvassal', voth_vassals: 'vothvassal',
    /* the owner, 2026-12-04: Korona speaks the Hum in three speeches. `korona` alone (the kit's buildings, a stranger) stays the base Hum */
    'korona-human': 'hum_human', korona_human: 'hum_human',
    'korona-toad': 'hum_toad', korona_toad: 'hum_toad', toadmen: 'hum_toad', 'toad-men': 'hum_toad', toadman: 'hum_toad',
    'korona-bird': 'hum_bird', korona_bird: 'hum_bird', birdpeople: 'hum_bird', 'bird-people': 'hum_bird', birdperson: 'hum_bird'
  };
  var P = {};
  Object.keys(KNAMES.CULTURES).forEach(function (id) {
    (KNAMES.CULTURES[id].peoples || []).forEach(function (p) { if (P[p] == null) P[p] = id; });
  });
  KNAMES.FOR_CULTURE = F;
  KNAMES.FOR_PEOPLE = P;
  /* mixed peoples (the owner, 2026-12-04): [record, weight]; KNAMES.cultureFor(id, personId) draws one per person, the same person
     always the same (a hash of the id and the person's stable id, so nothing else's draw moves). Port Mira's other peoples wait for
     the owner to name them. */
  KNAMES.MIX = {
    pirates: [['izani', 1], ['hykkousoi', 1], ['islanders', 1]], pirate: [['izani', 1], ['hykkousoi', 1], ['islanders', 1]],
    mantis: [['izani', 1], ['dasri', 1]], 'mantis-bowl': [['izani', 1], ['dasri', 1]]
  };
  KNAMES.cultureFor = function (id, personId) {
    var M = id != null && KNAMES.MIX[String(id).toLowerCase()];
    if (!M || personId == null) return KNAMES.forCulture(id);
    var tot = 0; M.forEach(function (m) { tot += m[1]; });
    var r = ((KNAMES.idHash('mix:' + String(id).toLowerCase() + ':' + personId) >>> 0) % 1000000) / 1000000 * tot;
    for (var i = 0; i < M.length; i++) { r -= M[i][1]; if (r < 0) return M[i][0]; }
    return M[M.length - 1][0];
  };
  KNAMES.forCulture = function (id) {
    if (id == null || id === '') return null;
    id = String(id).toLowerCase();
    var C = KNAMES.CULTURES;
    if (C[id]) return id;
    if (F[id] && C[F[id]]) return F[id];
    if (P[id]) return P[id];
    var stem = id.split(/[-_]/)[0];
    if (stem !== id) return KNAMES.forCulture(stem);
    return null;
  };
})(typeof window !== 'undefined' ? window : globalThis);
