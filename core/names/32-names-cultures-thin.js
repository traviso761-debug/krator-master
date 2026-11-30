/* ==================== core/names 32: the scoped and thinner tongues (plain data, [G data]) ==================== */
/* Cultures whose tongue has no tab on lore/tongues-of-krator.html. The Ria, Külaneva, Yonni and Mōlü-che records follow the owner's
   scoping of 2026-11-30 (PROPOSAL-NAMES.md section 3.5); the rest are a line of rules in core/region/CROOK-RIA-SCOPE.md section 4 or a
   proposal. (Fleet-born, Shore-kin and Hueru-Kuran already have a generator, tools/names/crook_ria.py and
   settlements/fleetborn-cove/src/41-fcove-names.js: they are not redone here.) A part may carry a fourth field, [form, gloss], that a
   later @slot token says (the Mōlü-che's thump figure). */

/* ---------- The Rian dynasties: one river English, two dynastic tongues, as close as Castilian and Catalan ----------
   Low-Ria (Rīwa-Tōka) keeps p b m f and r, th > ł, a final n a nasal vowel. High-Ria (Līwa-Tōga) is the same words with regular
   differences: p b > kw gw, m > w, f v > hw w, r > l, th > hl, t > d between vowels, a final nasal > -na, -yi "place of". The clans are
   one set, named in both tongues, and pass from the mother (proposed: the Muskogean and Cherokee clans are matrilineal). */
KNAMES.def({ id: 'lowria', tongue: 'Rīwa-Tōka (Low-Ria)', peoples: [], givenSlot: 'given', typed: { 'ł': 'lh' },
  lists: {
    given: KNAMES.gen('lowria', 'given', [['Pīta', 'Peter (High Kwīda)', 'm'], ['Rōbata', 'Robert (High Lōgwada)', 'm'], ['Simą', 'Simon (High Siwona)', 'm'], ['Bili', 'Billy (High Gwili)', 'm'],
      ['Tōma', 'Tom (High Tōwa)', 'm'], ['Pōla', 'Paul (High Kwōla)', 'm'], ['Furąka', 'Frank (High Hwulanka)', 'm'],
      ['Māła', 'Martha, th > ł (High Wāhla)', 'f'], ['Rūła', 'Ruth (High Lūhla)', 'f'], ['Fulōra', 'Flora, fl- broken (High Hwalōla)', 'f'], ['Mēbala', 'Mabel (High Wēgwala)', 'f'],
      ['Bēła', 'Beth (High Gwēhla)', 'f'], ['Hāna', 'Hannah (High Khāna)', 'f'], ['Māri', 'Mary (High Wāli)', 'f'], ['Pēgi', 'Peggy (High Kwēgi)', 'f']]),
    kulana: [['Kulāną', 'clan (cl- broken, the n a nasal)']],
    clan: [['Wīną', 'Wind'], ['Bēra', 'Bear'], ['Dīra', 'Deer'], ['Bāda', 'Bird'], ['Sinēka', 'Serpent (the Uktena)'], ['Āmpala', 'Amber'], ['Suwāną', 'Swan']],
    miko: [['Mīko', 'high-king (canon)']]
  },
  patterns: [{ w: 5, p: 'given kulana clan', note: "given name and the mother's clan" },
    { w: 1, rank: 'noble', p: 'miko given kulana clan', note: 'the high-king' }] });
KNAMES.def({ id: 'highria', tongue: 'Līwa-Tōga (High-Ria)', peoples: [], givenSlot: 'given',
  lists: {
    given: KNAMES.gen('highria', 'given', [['Kwīda', 'Peter: p > kw, t > d (Low Pīta)', 'm'], ['Lōgwada', 'Robert: r > l, b > gw (Low Rōbata)', 'm'], ['Siwona', 'Simon: m > w, the nasal > -na (Low Simą)', 'm'],
      ['Gwili', 'Billy (Low Bili)', 'm'], ['Tōwa', 'Tom (Low Tōma)', 'm'], ['Kwōla', 'Paul (Low Pōla)', 'm'], ['Hwulanka', 'Frank: f > hw (Low Furąka)', 'm'],
      ['Wāhla', 'Martha: m > w, th > hl (Low Māła)', 'f'], ['Lūhla', 'Ruth (Low Rūła)', 'f'], ['Hwalōla', 'Flora (Low Fulōra)', 'f'], ['Wēgwala', 'Mabel (Low Mēbala)', 'f'],
      ['Gwēhla', 'Beth (Low Bēła)', 'f'], ['Khāna', 'Hannah: h > kh (Low Hāna)', 'f'], ['Wāli', 'Mary (Low Māri)', 'f'], ['Kwēgi', 'Peggy (Low Pēgi)', 'f']]),
    clan: [['Ani-Wīna', 'the Wind people (Low Kulāną Wīną)'], ['Ani-Gwēla', 'the Bear people (Low Bēra)'], ['Ani-Dīla', 'the Deer people (Low Dīra)'],
      ['Ani-Gwāda', 'the Bird people (Low Bāda)'], ['Ani-Sinēka', 'the Serpent people'], ['Ani-Ākwala', 'the Amber people (Low Āmpala)'], ['Ani-Suwāna', 'the Swan people (Low Suwāną)']],
    wiko: [['Wīko', 'high-king (Low Mīko, m > w)']]
  },
  patterns: [{ w: 5, p: 'given clan', note: "given name and the mother's clan, Ani- (people)" },
    { w: 1, rank: 'noble', p: 'wiko given clan', note: 'the high-king' }] });

/* ---------- Külaneva (Arc Head, the zealous Ikki): English worn the Finnic way ----------
   Proposed rules: a cluster at the start keeps its last consonant (Grace > Reesi, Bridget > Riitta); b d g > p t k; f > v; w > v; th > t;
   a stressed long vowel doubled, long o > uo; a final consonant takes -i, a stop doubled before it (Robert > Roopertti); suffixes in
   vowel harmony (back a o u, front ä ö y; i e neutral). House names are farmsteads in -la / -lä, from English land. */
KNAMES.def({ id: 'kulaneva', tongue: 'Külaneva-Tooki', peoples: [], givenSlot: 'given',
  harmony: { back: 'aou', front: 'äöy', none: 'f' },
  lists: {
    given: KNAMES.gen('kulaneva', 'given', [['Viljami', 'William (w > v, a final -i)', 'm'], ['Roopertti', 'Robert (b > p, the final t doubled + i)', 'm'], ['Tuomas', 'Thomas (long o > uo)', 'm'],
      ['Taaveti', 'David (d > t, v kept)', 'm'], ['Ranki', 'Frank (fr- > r)', 'm'], ['Markku', 'Mark (the final k doubled + u)', 'm'], ['Peeteri', 'Peter', 'm'], ['Raijan', 'Brian (br- > r)', 'm'],
      ['Meeri', 'Mary', 'f'], ['Reesi', 'Grace (gr- > r)', 'f'], ['Riitta', 'Bridget (br- > r, d > t)', 'f'], ['Keetti', 'Kate', 'f'], ['Heleena', 'Helena', 'f'],
      ['Roosi', 'Rose', 'f'], ['Liisu', 'Lizzie', 'f'], ['Laara', 'Clara (cl- > l)', 'f']]),
    pious: KNAMES.gen('kulaneva', 'pious', [['Veeti', 'Faith (f > v)', 'f'], ['Hooppi', 'Hope', 'f'], ['Reesi', 'Grace', 'f'], ['Pelli', 'Bell: for the Uncrowned Bell', 'm'], ['Mersi', 'Mercy', 'f'],
      ['Ruuna', 'Crown (cr- > r): for Ilma-Kuluuna, the Uncrowned', 'm'], ['Truuti', 'Truth (tr- > t, th > t, + i)', 'm']]),
    stead: KNAMES.gen('kulaneva', 'stead', [['Tooni', 'stone'], ['Hilli', 'hill'], ['Milli', 'mill'], ['Ruuki', 'brook (br- > r)'], ['Vuuti', 'wood (w > v)'], ['Rissi', 'bridge'], ['Vortti', 'ford (f > v)'], ['Piilti', 'field (f > p)']]),
    la: [[['la', 'lä'], 'land: a farmstead house name, -la / -lä by harmony']],
    gild: [['of the Reet-Kilti', 'great guild, worn Finnic (gr- > r, g > k, a final d > t + i): re-derived from the kit\'s Estonian Suurgild (the owner, 2026-11-30)']]
  },
  sexed: ['pious'],
  patterns: [{ w: 5, p: 'given stead +^la', note: 'given name and the farmstead house in -la / -lä' },
    { w: 2, rank: 'merchant', p: 'given stead +^la gild', note: 'an Arc Head syndicate house' },
    { w: 4, rank: 'zealot', p: 'pious stead +^la', note: 'a zealous Ikki: a virtue name, after the Uncrowned Bell' }] });

/* ---------- Sumi-Tōka (proposed name): the Lower Ria / Külaneva mixed tongue of Mo-Veche and the Skeleton Ikki ----------
   Finnic words said the Low-Ria way, as the kit's suudme terms already are (tooka-vanemad > toka-wanema): long vowels shortened, double
   consonants single, ä ö ü > a o u, v > w, a final consonant lost; Rian names alongside the Finnic; the Finnic house kept and the
   mother's Rian clan beside it. */
KNAMES.def({ id: 'sumitoka', tongue: 'Sumi-Tōka (Low-Ria / Külaneva)', peoples: [], givenSlot: 'given', typed: { 'ł': 'lh' },
  lists: {
    given: KNAMES.gen('sumitoka', 'given', [['Wilami', 'William (Külaneva Viljami, said Rian)', 'm'], ['Ropeti', 'Robert (Roopertti)', 'm'], ['Tuma', 'Thomas (Tuomas)', 'm'], ['Taweti', 'David (Taaveti)', 'm'],
      ['Pīta', 'Peter (Low-Ria)', 'm'], ['Rita', 'Bridget (Riitta)', 'f'], ['Lisu', 'Lizzie (Liisu)', 'f'], ['Kēti', 'Kate (Keetti)', 'f'], ['Māła', 'Martha (Low-Ria)', 'f'], ['Rosi', 'Rose (Roosi)', 'f']]),
    house: KNAMES.gen('sumitoka', 'house', [['Tonila', 'stone-land (Külaneva Toonila)'], ['Rukila', 'brook-land (Ruukila)'], ['Milila', 'mill-land (Millilä)'], ['Wutila', 'wood-land (Vuutila)'], ['Pilila', 'field-land (Piiltilä)']]),
    kulana: [['Kulāną', 'clan']], clan: [['Wīną', 'Wind'], ['Bēra', 'Bear'], ['Sinēka', 'Serpent'], ['Āmpala', 'Amber']],
    elder: [['Toka-Eltari', 'talk-elder: a bilingual patrician (Rian tōka + elder, Külaneva elteri said Rian; re-derived from the kit\'s tooka-vanemad)']],
    kgiven: KNAMES.gen('sumitoka', 'kgiven', [['Viljami', 'William (Külaneva, unshortened)', 'm'], ['Tuomas', 'Thomas (Külaneva)', 'm'], ['Markku', 'Mark (Külaneva)', 'm'],
      ['Riitta', 'Bridget (Külaneva)', 'f'], ['Liisu', 'Lizzie (Külaneva)', 'f'], ['Heleena', 'Helena (Külaneva)', 'f']])
  },
  sexed: ['kgiven'],
  patterns: [{ w: 4, p: 'given house', note: 'given name and the Finnic house, said Rian' },
    { w: 3, rank: 'skeleton', p: 'kgiven house', note: 'the Skeleton Ikki, bilingual: a Külaneva name at home with the house said Rian (the owner, 2026-11-30)' },
    { w: 2, rank: 'skeleton', p: 'given house kulana clan', note: 'the Skeleton Ikki: a Sumi-Tōka name in trade' },
    { w: 3, p: 'given house kulana clan', note: "with the mother's Rian clan beside it" },
    { w: 1, rank: 'noble', p: 'elder given house', note: 'a patrician of Mo-Veche' }] });

/* ---------- The Mōlü-che (the mole folk): Mapuche-shaped names, and a name for the ground ----------
   Proposed: as a Mapuche name pairs a quality with the lineage's element (Kallfükura, blue + stone), a Mōlü-che name is a quality and the
   lineage element, fused. Every lineage also has its thump figure, the stamp-pattern that opens its people's ground-names, and each
   person a tail of their own: pung a heavy forefoot stamp, tik a claw-tap, rrr a claw-roll, · a beat held. A name is called across the
   bench by its thump, felt through the loess, not heard. */
KNAMES.def({ id: 'moluche', tongue: 'Mōlü-Tōkü (and the ground-thump)', peoples: [], gendered: false, sexed: ['rian'],
  lists: {
    quality: KNAMES.gen('moluche', 'quality', [['Dīpü', 'deep (a final consonant takes ü)'], ['Trongü', 'strong (str- > tr)'], ['Dakü', 'dark'], ['Rētü', 'red'], ['Ōldü', 'old'],
      ['Gürētü', 'great (gr- broken by ü, a final consonant + ü): re-derived from the kit\'s Mapudungun fütra'], ['Lōngü', 'long'], ['Sutilü', 'still']]),
    kuga: [['Mōlü', 'mole: the lineage', '', ['pung-pung', 'the Mole lineage figure']], ['Tōnü', 'stone (st- > t)', '', ['pung-tik', 'the Stone lineage figure']],
      ['Wātü', 'water: re-derived from the kit\'s Mapudungun kō', '', ['tik-tik', 'the Water lineage figure']], ['Rūtü', 'root', '', ['pung-rrr', 'the Root lineage figure']],
      ['Kalü', 'claw (cl- broken)', '', ['rrr-tik', 'the Claw lineage figure']], ['Ōrü', 'ore', '', ['pung-pung-pung', 'the Ore lineage figure']],
      ['Lūmü', 'loam', '', ['tik-pung', 'the Loam lineage figure']]],
    tail: [['tik', 'a tap'], ['pung', 'a stamp'], ['rrr', 'a roll'], ['tik-tik', 'two taps'], ['pung · tik', 'a stamp, a beat held, a tap'], ['rrr · pung', 'a roll, a beat, a stamp']],
    lonko: [['Lōdü', 'lord: a clan head, re-derived from the kit\'s Mapudungun lonko']],
    rian: KNAMES.gen('moluche', 'rian', [['Pīta', 'Peter (a Rian name, from the bond-vault trade)', 'm'], ['Rōbata', 'Robert (Rian)', 'm'], ['Māri', 'Mary (Rian)', 'f'], ['Fulōra', 'Flora (Rian)', 'f']])
  },
  patterns: [
    { w: 5, p: "quality +kuga:lower '[' +@kuga '·' tail +']'", note: 'the spoken name (quality + lineage), and in brackets the ground-name: the lineage figure and the own tail' },
    { w: 1, rank: 'chief', p: "lonko quality +kuga:lower '[' +@kuga '·' tail +']'", note: 'a clan head' },
    { w: 1, rank: 'keeper', p: "rian kuga '[' +@kuga '·' tail +']'", note: 'a bond-vault keeper: a Rian given name with the lineage (the owner, 2026-11-30: the Rian reach)' }
  ] });

/* ---------- The Yonni spear-queens (Sfīra-Kandētæ): Sarmatian riders, epic warrior princesses ----------
   Rules (CROOK-RIA-SCOPE.md): sp, p > sf, f; w > v; h > kh; nn, dd; plural -tæ. Nine births in ten are identical twins, so (proposed) a pair
   shares one name-root, the elder ending -a and the younger -ē; the Lone-Born have a whole name and are seers. Women carry the spear and an
   epic byname (Xena-fashion: Warrior Princess, Spear-Breaker); men are named after their mother. */
KNAMES.def({ id: 'yonni', tongue: 'Yonni-Zāg', peoples: ['yonni'], typed: { 'æ': 'ae' },
  lists: {
    root: KNAMES.gen('yonni', 'root', [['Kassandr', 'Cassandra'], ['Tāmar', 'Tamara (Sarmatian-sounding, as Tomyris)'], ['Fenēlof', 'Penelope (p > f)'], ['Dīyann', 'Diana (nn)'], ['Aleksandr', 'Alexandra'],
      ['Selēn', 'Selena'], ['Khelēn', 'Helena (h > kh)'], ['Filiff', 'Philippa (p > f)'], ['Vend', 'Wendy (w > v)'], ['Khōf', 'Hope (h > kh, p > f)'], ['Zār', 'Zara'], ['Viktōr', 'Victoria']]),
    twin: [['a', 'the elder twin (-a; her sister takes -ē)'], ['ē', 'the younger twin (-ē; her sister takes -a)']],
    epithet: [['Vāriya-Frinsa', 'Warrior Princess (w > v, p > f)'], ['Sfīra-Brēka', 'Spear-Breaker (sp > sf)'], ['Khorsa-Rāida', 'Horse-Rider (h > kh)'],
      ['Shrūda-Vōka', 'Shroud-Walker'], ['Tvīn-Sfīra', 'Twin-Spear'], ['Ainan-Khāt', 'Iron-Heart'], ['Stōrm-Bōrna', 'Storm-Born']],
    brand: [['of the Sfīra-Tāmga', 'the spear brand'], ['of the Tvīn-Tāmga', 'the twin brand'], ['of the Khōra-Tāmga', 'the river brand']],
    queen: [['Khārth-Kandē', 'Hearth-Queen (canon)'], ['Fīld-Kandē', 'Field-Queen (canon)']],
    lone: [['Lōni-Bōrna', 'Lone-Born: a seer, not born a twin (canon)']],
    men: KNAMES.gen('yonni', 'men', [['Fītar', 'Peter (p > f)', 'm'], ['Dāvid', 'David', 'm'], ['Kharold', 'Harold (h > kh)', 'm'], ['Vilam', 'William (w > v)', 'm'], ['Fīlip', 'Philip (ph > f)', 'm']]),
    sonna: [['sōnna', 'son (of): from son, the n doubled (nn)']],
    rian: KNAMES.gen('yonni', 'rian', [['Khāna', 'Hannah: a Rian name (Low-Ria Hāna) said Yonni, h > kh', 'f'], ['Fīta', 'Peter: Rian Pīta said Yonni, p > f', 'm'], ['Fulōra', 'Flora (Rian)', 'f'], ['Māri', 'Mary (Rian)', 'f']])
  },
  sexed: ['men', 'rian'],
  patterns: [
    { w: 4, sex: 'f', p: 'root +twin brand', note: 'a twin: the shared root, her own ending, and the brand' },
    { w: 3, sex: 'f', p: 'root +twin epithet', note: 'a spear-woman: an epic byname, earned by a deed (the owner, 2026-11-30)' },
    { w: 4, sex: 'm', p: "men root +'a' -sonna", note: "a man: named for his mother, -sōnna" },
    { w: 1, rank: 'queen', sex: 'f', p: 'queen root +twin epithet', note: 'one of the twin queens of the dual throne' },
    { w: 1, rank: 'seer', sex: 'f', p: "root +'a' lone", note: 'one of the Lone-Born: a whole name, no twin' },
    { w: 1, rank: 'rian', p: 'rian brand', note: 'a trade-town family with a Rian name (the owner, 2026-11-30: the Rian reach)' }
  ] });

/* Dzagh-Vardzi (the gorge kingdoms): Kartvelian dress, -i nominative, ejectives, j z > dz */
KNAMES.def({ id: 'dzagh', tongue: 'Vardzi-Ena', peoples: [], givenSlot: 'given',
  lists: {
    given: KNAMES.gen('dzagh', 'given', [['Dzordzi', 'George (j > dz, -i)', 'm'], ["P'īt'eri", 'Peter (ejectives)', 'm'], ['Rōbērti', 'Robert', 'm'], ["T'omasi", 'Thomas', 'm'], ['Dāvidi', 'David', 'm'],
      ['Khēti', 'Kate (k > kh)', 'f'], ['Rōzi', 'Rose', 'f'], ['Dzēni', 'Jane', 'f'], ['Grēsi', 'Grace', 'f'], ['Ēleni', 'Helen', 'f']]),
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
    syl: KNAMES.gen('coyote', 'syl', KNAMES.CULTURES.hum.lists.syl),
    nation: [['Lōk-Hau', 'a nation (canon)'], ['Hām-Hau', 'a nation (canon)'], ['Kām-Hau', 'a nation (canon)'], ['Tōng-Hau', 'a nation (canon)'], ['Sī-Hau', 'a nation (canon)']]
  },
  patterns: [{ w: 1, p: 'syl -syl:lower nation', note: 'a Hum name and the nation, -Hau (the howl)' }] });
