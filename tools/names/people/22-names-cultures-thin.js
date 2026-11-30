/* ==================== tools/names/people 22: the thinner tongues (plain data, [G data]; a DEMO) ==================== */
/* Cultures whose tongue has no tab on lore/tongues-of-krator.html: a line of rules in core/region/CROOK-RIA-SCOPE.md section 4,
   a kit's lexicon, or a proposal. Their names here are the least certain of the demo: PROPOSAL-NAMES.md section 3.4 says what
   each is built on and what the owner would need to settle first. (Fleet-born, Shore-kin and Hueru-Kuran names already have a
   generator, tools/names/crook_ria.py and settlements/fleetborn-cove/src/41-fcove-names.js: they are not redone here.) */

/* Low-Ria, Rīwa-Tōka (the Western Dynasty): th > ł, open and long vowels, fl- broken by an echo vowel, -n > a nasal vowel */
KNAMES.def({ id: 'lowria', tongue: 'Rīwa-Tōka (Low-Ria)', peoples: [], givenSlot: 'given',
  lists: {
    given: [['Pīta', 'Peter', 'm'], ['Rōbata', 'Robert', 'm'], ['Furąka', 'Frank (fr- broken, the n a nasal)', 'm'], ['Bili', 'Billy', 'm'], ['Simą', 'Simon', 'm'],
      ['Māła', 'Martha (th > ł)', 'f'], ['Rūła', 'Ruth', 'f'], ['Fulōra', 'Flora (fl- broken)', 'f'], ['Mēbala', 'Mabel', 'f'], ['Bēła', 'Beth', 'f']],
    kulana: [['Kulāną', 'clan (cl- broken, the n a nasal)']],
    clan: [['Wīną', 'Wind'], ['Bēra', 'Bear'], ['Dīra', 'Deer'], ['Bāda', 'Bird'], ['Āmpala', 'Amber']],
    miko: [['Mīko', 'high-king (canon)']]
  },
  patterns: [{ w: 5, p: 'given kulana clan', note: 'given name and the clan (proposed: matrilineal, as the Muskogean clans are)' },
    { w: 1, rank: 'noble', p: 'miko given', note: 'the high-king' }] });

/* High-Ria, Līwa-Tōga (the Eastern Dynasty): no labials (p b > kw gw, f v > hw w), r > l, h > kh, t > d between vowels, Ani- for a people */
KNAMES.def({ id: 'highria', tongue: 'Līwa-Tōga (High-Ria)', peoples: [], givenSlot: 'given',
  lists: {
    given: [['Kwīda', 'Peter (p > kw, t > d, r > l)', 'm'], ['Lōgwada', 'Robert (r > l, b > gw)', 'm'], ['Dāniyel', 'Daniel', 'm'], ['Dōda', 'Todd', 'm'], ['Kwōl', 'Paul', 'm'],
      ['Khana', 'Hannah (h > kh)', 'f'], ['Hwalōla', 'Flora (f > hw, the cluster broken)', 'f'], ['Sala', 'Sarah', 'f'], ['Lūda', 'Ruth', 'f'], ['Gwedi', 'Betty', 'f']],
    clan: [['Ani-Wīnu', 'the Wind people'], ['Ani-Gwāda', 'the Bird people'], ['Ani-Dīla', 'the Deer people'], ['Ani-Ākwala', 'the Amber people']]
  },
  patterns: [{ w: 1, p: 'given clan', note: 'given name and the clan, Ani- (people)' }] });

/* Külaneva (the Arcflow free towns): Finnic, with Rian loans (kits/kulanewa/src/26k-kit.js) */
KNAMES.def({ id: 'kulaneva', tongue: 'Külaneva-keel', peoples: [], givenSlot: 'given',
  lists: {
    given: [['Peeter', 'Peter', 'm'], ['Tuumas', 'Thomas', 'm'], ['Viljo', 'William', 'm'], ['Roopert', 'Robert', 'm'], ['Hanno', 'Henry', 'm'],
      ['Maari', 'Mary', 'f'], ['Liisu', 'Lizzie', 'f'], ['Roosi', 'Rose', 'f'], ['Kaija', 'Kate', 'f'], ['Helmi', 'Helen', 'f']],
    sur: [['Mustajõgi', 'black river'], ['Helmekoski', 'bead rapids'], ['Suurneva', 'great neva'], ['Ujulinna', 'floating town'], ['Valgevask', 'white brass'], ['Sitoona', 'stone (Rian loan)']]
  },
  patterns: [{ w: 1, p: 'given sur', note: 'given name and a house name from the river towns' }] });

/* Mōlü-che (the mole tribe): Mapuche-shaped compounds, -che folk */
KNAMES.def({ id: 'moluche', tongue: 'Mōlu-Dungu', peoples: [], gendered: false,
  lists: {
    word: [['Fütra', 'great'], ['Dīpü', 'deep'], ['Mōlü', 'mole'], ['Bondu', 'bond, strong'], ['Yādu', 'yard'], ['Kō', 'water'], ['Trēlü', 'tunnel (?)'], ['Lüfü', 'river']],
    lonko: [['Lonko', 'a clan head (canon)']]
  },
  patterns: [{ w: 5, p: 'word +word:lower', note: 'a compound of two words, as Mapuche names are' }, { w: 1, rank: 'chief', p: 'lonko word +word:lower' }] });

/* Yonni-Zāg (the spear-queens): sp p > sf f, w > v, h > kh; twins, and the Lone-Born */
KNAMES.def({ id: 'yonni', tongue: 'Yonni-Zāg', peoples: [], givenSlot: 'given',
  lists: {
    given: [['Khōfa', 'Hope (h > kh, p > f)', 'f'], ['Fērla', 'Pearl', 'f'], ['Khanna', 'Hannah', 'f'], ['Vendē', 'Wendy (w > v)', 'f'], ['Rūbī', 'Ruby', 'f'], ['Sfīra', 'spear', 'f'],
      ['Tāvid', 'David', 'm'], ['Fītar', 'Peter', 'm']],
    brand: [['of the Sfīra-Tāmga', 'the spear brand'], ['of the Tvīn-Tāmga', 'the twin brand'], ['of the Khōra-Tāmga', 'the river brand']],
    lone: [['Lōni-Bōrna', 'Lone-Born: a seer, not born a twin (canon)']]
  },
  patterns: [{ w: 5, p: 'given brand', note: "given name and the clan's brand (proposed: a twin pair shares one root)" },
    { w: 1, rank: 'seer', p: 'given lone', note: 'one of the Lone-Born' }] });

/* Dzagh-Vardzi (the gorge kingdoms): Kartvelian dress, -i nominative, ejectives, j z > dz */
KNAMES.def({ id: 'dzagh', tongue: 'Vardzi-Ena', peoples: [], givenSlot: 'given',
  lists: {
    given: [['Dzordzi', 'George (j > dz, -i)', 'm'], ["P'īt'eri", 'Peter (ejectives)', 'm'], ['Rōbērti', 'Robert', 'm'], ["T'omasi", 'Thomas', 'm'], ['Dāvidi', 'David', 'm'],
      ['Khēti', 'Kate (k > kh)', 'f'], ['Rōzi', 'Rose', 'f'], ['Dzēni', 'Jane', 'f'], ['Grēsi', 'Grace', 'f'], ['Ēleni', 'Helen', 'f']],
    house: [['Āirn-tsoni', 'son of the Iron house (proposed -tsoni, from son)'], ['Khōpr-tsoni', 'of the Copper house'], ['Dzēd-tsoni', 'of the Jade house'], ['Rōz-tsoni', 'of the Rose house']],
    mepe: [["Dzagh-Mep'e", 'valley king (canon)']], ashugh: [['Ashugh-Gmiri', 'a hero-troubadour (canon)']]
  },
  patterns: [{ w: 5, p: 'given house', note: 'given name and the house, Georgian-fashion' },
    { w: 1, rank: 'noble', p: 'mepe given house' }, { w: 1, rank: 'bard', p: 'given house ashugh' }] });

/* The Frogmen: croak-roots (core/simulation/PROPOSAL-NORTH-DALAB-FROGMEN.md), with the gloss an outsider uses */
KNAMES.def({ id: 'frogmen', tongue: 'croak-roots', peoples: ['frogmen'], gendered: false,
  lists: {
    root: [['Jrrm', 'great chorus'], ['Krrm', 'east chorus'], ['Grrm', 'deep'], ['Brrm', 'low'], ['Trrm', 'pillar'], ['Vrrm', 'reed'], ['Srrm', 'fen'], ['Drrm', 'sleep']],
    tail: [['iah', 'the great one'], ['t', 'small'], ['p', 'sump'], ['l', 'silk'], ['k', 'wash']]
  },
  patterns: [{ w: 1, p: 'root +tail', note: 'a croak-root and its tail: said, not spelled (proposed)' }] });

/* The Coyote Men: names in the Hum, and the nation (core/simulation/PROPOSAL-COYOTE-OUTLANDS.md) */
KNAMES.def({ id: 'coyote', tongue: 'Hām (Coyote nations)', peoples: ['coyote_men'], gendered: false,
  lists: {
    syl: KNAMES.CULTURES.hum.lists.syl,
    nation: [['Lōk-Hau', 'a nation (canon)'], ['Hām-Hau', 'a nation (canon)'], ['Kām-Hau', 'a nation (canon)'], ['Tōng-Hau', 'a nation (canon)'], ['Sī-Hau', 'a nation (canon)']]
  },
  patterns: [{ w: 1, p: 'syl -syl:lower nation', note: 'a Hum name and the nation, -Hau (the howl)' }] });
