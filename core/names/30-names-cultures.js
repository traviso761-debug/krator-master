/* ==================== core/names 30: the cultures' naming records (plain data, [G data]) ==================== */
/* core/simulation/PROPOSAL-NAMES.md section 3 gives each culture's rules and where each form comes from. These lists are
   demo-sized (a dozen or so parts each), written by hand from lore/tongues-of-krator.html's sound changes and LORE.md
   section 6; the page's own forms are used wherever it has one. When the owner has approved the rules, each list is
   regenerated long by its tongue's script in tools/names/ (izani.py and sikau.py exist; the rest are to write), checked
   against the page's examples as those two are.
   A part is [form, gloss] or [form, gloss, sex]. `givenSlot` names the list whose parts are drawn by sex. */

/* ---------- 1. Izani: the Empire of Iziz (and Dilihan, Shell, Nusidi; Talia's Talei) ---------- */
KNAMES.def({ id: 'izani', typed: { 'ñ': 'ny' }, tongue: 'Izani', peoples: ['izani'], givenSlot: 'given',
  lists: {
    given: KNAMES.gen('izani', 'given', [['Edguarda', 'Edward', 'm'], ['Gualtar', 'Walter', 'm'], ['Vinzenda', 'Vincent', 'm'],
      ['Rricharda', 'Richard', 'm'], ['Istivon', 'Stephen', 'm'], ['Pidar', 'Peter', 'm'], ['Artar', 'Arthur', 'm'], ['Viktar', 'Victor', 'm'],
      ['Jorja', 'George', 'm'], ['Markos', 'Marcus', 'm'], ['Tomas', 'Thomas', 'm'], ['Guiliam', 'William', 'm'],
      ['Mav', 'Maeve', 'f'], ['Rroza', 'Rose', 'f'], ['Margreda', 'Margaret', 'f'], ['Kadarin', 'Catherine', 'f'],
      ['Luzi', 'Lucy', 'f'], ['Viktoria', 'Victoria', 'f'], ['Izabel', 'Isabel', 'f'], ['Elen', 'Helen', 'f'], ['Opa', 'Hope', 'f'],
      ['Jen', 'Jane', 'f'], ['Gres', 'Grace (a final s stays s)', 'f'], ['Alis', 'Alice', 'f']]),
    house: [['Duxun', "the duke's son (Mav's house)"], ['Marxal', "the marshal's house "], ['Goldanda', 'gold hand'],
      ['Saltroda', 'salt road'], ['Silvarkron', 'silver crown'], ['Istarkibar', 'star keeper'], ['Aigeta', 'high gate'],
      ['Loñdraivar', 'long driver'], ['Farguil', 'far wheel'], ['Silkaus', 'silk house']],
    trade: [['Ismita', 'smith'], ['Farmar', 'farmer'], ['Milar', 'miller'], ['Ondar', 'hunter'], ['Salvajar', 'salvager'],
      ['Kartar', 'carter'], ['Fixar', 'fisher'], ['Soljar', 'soldier'], ['Botman', 'boatman (t not between vowels: unvoiced)'], ['Mazon', 'mason (s between vowels > z, uh > o)']],
    place: [['de Iziz', 'of Iziz'], ['de Talia', 'of Talia'], ['de Dilihan', 'of Dilihan'], ['de Porta Tobin', 'of Port Tobin'], ['de Uga', 'of Hook']],
    epithet: [['Dafal', 'the Fallen (Gualtar Dafal)'], ['Daguin', 'the one who has won (da- + win, w > gu)'], ['Dabild', 'the one who has built'],
      ['Dakonkar', 'the one who has conquered']]
  },
  patterns: [
    { w: 5, p: 'given trade', note: 'a commoner: given name and trade' },
    { w: 3, p: 'given place', note: 'a commoner: given name and home town' },
    { w: 4, rank: 'noble', p: 'given house', note: 'a house: given name and house (Edguarda Marxal)' },
    { w: 1, rank: 'noble', p: 'given house epithet', note: 'a house, with a chronicle byname in da-' },
    { w: 1, rank: 'freed', p: 'given house +ani', note: "a freedman: the patron's house with -ani, 'of'" }
  ] });
KNAMES.CULTURES.izani.lists.ani = [['ani', 'of (the people-suffix)']];

/* ---------- 2. The Iron Republic: Hajlandsk, with the Izani officer layer ---------- */
KNAMES.def({ id: 'republic', typed: { 'č': 'ch', 'š': 'sh', 'ž': 'zh' }, tongue: 'Hajlandsk (+ Izani)', peoples: ['iron_republic'], givenSlot: 'given',
  kin: { father: 'given', mother: 'given' },
  lists: {
    given: KNAMES.gen('republic', 'given', [['Jedvrt', 'Edward', 'm'], ['Robrt', 'Robert', 'm'], ['Harlt', 'Harold', 'm'], ['Viljm', 'William', 'm'], ['Toms', 'Thomas', 'm'],
      ['Pitr', 'Peter', 'm'], ['Čevn', 'Kevin', 'm'], ['Grjegr', 'Gregory', 'm'], ['Valtr', 'Walter', 'm'], ['Dvajt', 'Dwight', 'm'],
      ['Margrjet', 'Margaret', 'f'], ['Hjeln', 'Helen', 'f'], ['Katrn', 'Katherine', 'f'], ['Jelsbjet', 'Elizabeth', 'f'], ['Rut', 'Ruth', 'f'],
      ['Vjendi', 'Wendy', 'f'], ['Grjes', 'Grace', 'f'], ['Čim', 'Kim', 'f'], ['Bridžt', 'Bridget', 'f'], ['Ajvi', 'Ivy', 'f']]),
    sn: [['sn', 'son (-son)']], dotr: [['dotr', 'daughter']],
    cant: [["Jern'knekt", 'iron soldier: a twenty-year veteran (cant)'], ["Port'vač", 'gate-watch (cant)'], ["Guar'tjen", "a tour in the wars (cant)"],
      ["Knekt'hjem", 'barracks-born (cant)'], ["Rok'stad", 'the one from the capital (cant)']],
    izgiven: [['Gualtar', 'Walter (Izani)', 'm'], ['Edguarda', 'Edward (Izani)', 'm'], ['Rroza', 'Rose (Izani)', 'f'], ['Margreda', 'Margaret (Izani)', 'f']],
    izhouse: [['Marxal', "the marshal's house"], ['Terdan', 'of the Third (Legion)'], ['Aigeta', 'high gate']]
  },
  sexed: ['izgiven'],
  patterns: [
    { w: 6, sex: 'm', p: 'given =father+sn', note: "a citizen: given name and father's name + -sn" },
    { w: 6, sex: 'f', p: 'given =father+dotr', note: "a citizen: given name and father's name + -dotr" },
    { w: 2, sex: 'm', p: 'given =father+sn cant', note: 'a veteran: with a Legion-cant byname' },
    { w: 2, sex: 'f', p: 'given =father+dotr cant', note: 'a veteran: with a Legion-cant byname' },
    { w: 1, rank: 'officer', p: 'izgiven izhouse', note: 'an officer family: Izani given name and house, kept since the Mutiny' }
  ] });

/* ---------- 3. The Free Clans of Ardent: Hajlandsk without the Izani layer ---------- */
KNAMES.def({ id: 'freeclans', typed: { 'č': 'ch', 'š': 'sh', 'ž': 'zh', 'ø': 'oe' }, tongue: 'Hajlandsk (clans)', peoples: ['rustic_clansmen'], givenSlot: 'given',
  lists: {
    given: KNAMES.gen('freeclans', 'given', KNAMES.CULTURES.republic.lists.given.concat([['Vulf', 'wolf', 'm'], ['Hjart', 'heart', 'f'], ['Rjet', 'red', 'f']])),
    sn: [['sn', 'son']], dotr: [['dotr', 'daughter']],
    clan: [['Čin Bjelsmidt', 'kin of the bell-smith'], ['Čin Hjartstajn', 'kin of the hearth-stone'], ['Čin Torgo-Vulf', 'a clan of the nine'],
      ['Čin Sjelk-Vač', 'kin of the silk-watch'], ['Čin Kopardal', 'kin of copper dale'], ['Čin Klip-Čip', 'kin of the cliff-keep'],
      ['Čin Fajr-Vakt', 'kin of the fire-watch'], ['Čin Jern-Hors', 'kin of the iron horse'], ['Čin Rjet-Kling', 'kin of the red blade']],
    word: KNAMES.gen('freeclans', 'word', []),
    broken: [['Brøkn-Čin', 'Broken-Kin: an outlawed band the clan denies']]
  },
  patterns: [
    { w: 5, sex: 'm', p: 'given =father+sn clan', note: "given, father's name + -sn, the clan" },
    { w: 5, sex: 'f', p: 'given =father+dotr clan', note: "given, father's name + -dotr, the clan" },
    { w: 2, p: 'word =father+sn clan', note: "a clan word-name (Vulf, Hjart), the father's name and the clan" },
    { w: 1, rank: 'outlaw', p: 'given broken', note: 'an outlaw: the clan name dropped' }
  ] });

/* ---------- 4. The Chichani: Voth (Vothic) ---------- */
KNAMES.def({ id: 'chichani', typed: { 'ğ': 'gh' }, /* the janissaries' Tuğ > Tugh: the owner, 2026-12-05 */ tongue: 'Vothic', peoples: ['chichani'], givenSlot: 'given', sexed: ['tzin'],
  /* both stocks : commoners mostly worn Ancient names, nobles and warriors two-root compounds as Tzintzun is */
  lists: {
    given: KNAMES.gen('chichani', 'given', [['Tzhivan', 'Stephen (st- > tzh)', 'm'], ['Edvart', 'Edward (w > v, final d > t)', 'm'], ['Voltarh', 'Walter (w > v, final r > rh)', 'm'], ['Chevorh', 'Trevor (tr > ch)', 'm'],
      ['Vredrik', 'Frederick (f > v)', 'm'], ['Tomïs', 'Thomas (uh > ï)', 'm'], ['Vilyam', 'William', 'm'], ['Sharl', 'Charles (ch > sh)', 'm'],
      ['Tzara', 'Sarah (s- > tz)', 'f'], ['Tzusïn', 'Susan', 'f'], ['Shudith', 'Judith (j > sh)', 'f'], ['Sarin', 'Sharon (sh > s)', 'f'], ['Tzhela', 'Stella', 'f'],
      ['Gres', 'Grace', 'f'], ['Hlori', 'Lori (an l- breathed, as Hlaalu)', 'f'], ['Rhosa', 'Rose (r- > the retroflex rh)', 'f']]),
    root: KNAMES.gen('chichani', 'root', [['Tzun', 'sun'], ['Tzhar', 'star'], ['Tzhon', 'stone'], ['Phir', 'spear'], ['Khai', 'sky'], ['Chi', 'tree'], ['Chu', 'true'],
      ['Chhong', 'strong'], ['Sil', 'shield'], ['Vairh', 'fire'], ['Vorh', 'war'], ['Thon', 'thorn'], ['Blït', 'blood'], ['Tzol', 'salt'],
      ['Gol', 'gold'], ['Mun', 'moon'], ['Vint', 'wind'], ['Tzhorm', 'storm'], ['Khul', 'skull'], ['Vlem', 'flame']]),
    clan: [['dha Khul', 'the Skull (clan)'], ['dha Thon', 'the Thorn (clan)'], ['dha Phir', 'the Spear (clan)'], ['dha Vlem', 'the Flame (clan)'],
      ['dha Tzhon', 'the Stone (clan)'], ['dha Mun', 'the Moon (clan)']],
    seat: [['Shimtzan', "Shim's realm: a house seated at Shim"], ['Almuatzan', "Almua's realm"], ['Temoratzan', "Temora's realm"]],
    hlev: [['hlev', 'slave (from slave)']],
    tzin: [['tzin', 'son of', 'm'], ['dotrh', 'daughter of', 'f']],
    thing: [['Tzol', 'Salt'], ['Ek', 'Egg'], ['Chi', 'Tree'], ['Irh', 'Ear'], ['Sip', 'Ship'], ['Hlip', 'Sleep']],
    out: [['Auhlandarh', 'outlander (said in full: a plain fact)']],
    father: [['Tzunphir', 'sun-spear'], ['Chhongsil', 'strong-shield'], ['Khaitzhar', 'sky-star'], ['Vorhthon', 'war-thorn'], ['Goltzin', 'gold-son']]
  },
  patterns: [
    { w: 5, p: 'given clan', note: 'a commoner: a worn Ancient name and the clan' },
    { w: 2, p: 'root +root:lower clan', note: 'a warrior or a priest: a compound of two worn roots, as Tzintzun is, and the clan' },
    { w: 3, rank: 'noble', p: 'root +root:lower tzin =father seat', note: 'a house: a two-root name, son/daughter of the father, the seat in -tzan' },
    { w: 1, rank: 'slave', p: 'thing hlev clan', note: "a slave: a thing-name, hlev, the owner's clan" },
    { w: 1, rank: 'outsider', p: 'thing out', note: 'an outlander, under a Vothic nickname' }
  ], kin: { father: 'father' } });

/* ---------- 5. The Beast Riders: Tł'aai (Council speech) ---------- */
KNAMES.def({ id: 'riders', typed: { 'ł': 'lh' }, tongue: "Tł'aai", peoples: ['beast_riders'], givenSlot: 'given',
  harmony: { back: 'aouąǫų', front: 'eöüę' },
  /* both stocks : worn Ancient names in the camps, two-word names for riders and warriors, as the tribes are named */
  lists: {
    given: KNAMES.gen('riders', 'given', [["Arobart'", 'Robert (r- > ar-, the final t ejective)', 'm'], ['Khenri', 'Henry (h > kh)', 'm'], ['Baltar', 'Walter (w > b)', 'm'], ['Prąk', 'Frank (f > p, -n a nasal vowel)', 'm'],
      ['Istibę', 'Steven (s + consonant > is-, v > b)', 'm'], ["Mak'", 'Mark (the final k ejective)', 'm'],
      ["Tł'aara", 'Clara (cl > tł\')', 'f'], ['Aruł', 'Ruth (r- > ar-, th > ł)', 'f'], ['Khełar', 'Heather', 'f'], ['Bęndi', 'Wendy (w > b, -n- a nasal)', 'f'],
      ["Keet'", 'Kate (the final t ejective)', 'f'], ['Aabi', 'Ivy (ai > aa, v > b)', 'f']]),
    word: KNAMES.gen('riders', 'word', [["Tł'aa", 'claw'], ['Łii', 'three'], ["Naat'", 'night'], ['Khon', 'horn'], ['Khaad', 'hard'], ['Bį', 'wing'], ['Lǫ', 'long'],
      ['Erę', 'rain'], ['Paar', 'fire'], ['Baar', 'war'], ['Bulp', 'wolf'], ['Ered', 'red'], ['Istǫ', 'stone'], ['Są', 'sun'],
      ['Istar', 'star'], ["Braat'", 'bright'], ['Khook', 'hawk'], ['Gol', 'gold'], ['Iskai', 'sky'], ['Eribar', 'river']]),
    tribe: [["K'etsaal", 'the Quetzal (reigning)'], ["Bįtł'aa", 'the Wingclaw'], ['Naatbį', 'the Nightwing'], ['Ispaadar', 'the Spider'],
      ['Araptar', 'the Raptor'], ['Istagkhon', 'the Staghorn'], ['Łiikhon', 'the Threehorn'], ['Khaadshel', 'the Hardshell'],
      ['Taagar', 'the Tiger'], ['Mamuł', 'the Mammoth'], ["Lǫtł'oolar", 'the Longcrawler']],
    of: [[['in', 'ün'], 'of (-in / -ün, by harmony)']],
    izgiven: [['Mav', 'Maeve (Izani)', 'f'], ['Rroza', 'Rose (Izani)', 'f'], ['Edguarda', 'Edward (Izani)', 'm'], ['Gualtar', 'Walter (Izani)', 'm']]
  },
  sexed: ['izgiven'],
  patterns: [
    { w: 4, p: 'given tribe +^of', note: 'in the camps: a worn Ancient name and the tribe with -in / -ün' },
    { w: 4, p: 'word +word:lower tribe +^of', note: 'a rider: two words, as the tribes are named' },
    { w: 2, rank: 'noble', p: "izgiven 'Maab' +^of", note: "the royal line: an Izani name, 'of Mav'" }
  ] });

/* ---------- 6. The Hykkousoi: Hykkousik (and the learned register) ---------- */
KNAMES.def({ id: 'hykkousoi', tongue: 'Hykkousik', peoples: ['hykkousoi'], givenSlot: 'given',
  /* city and deme , Athenian-fashion: the name, the father's in the genitive -is (-s after a vowel, from English 's),
     and the deme of the city; no houses. The learned register keeps j  and the canon -klēs */
  harmony: { back: 'bcdfghjklmnpqrstvwxz', front: 'aeiouyēō' },
  lists: {
    given: KNAMES.gen('hykkousoi', 'given', [['Mykkel', 'Michael', 'm'], ['Symon', 'Simon', 'm'], ['Bryan', 'Brian', 'm'], ['Zouseph', 'Joseph (common j > z)', 'm'], ['Philipp', 'Philip', 'm'],
      ['Pitar', 'Peter', 'm'], ['Klyv', 'Clive', 'm'], ['Myls', 'Miles', 'm'], ['Kyl', 'Kyle', 'm'], ['Timothi', 'Timothy', 'm'],
      ['Khlouē', 'Chloe (the learned kh)', 'f'], ['Phiouna', 'Fiona', 'f'], ['Dyanna', 'Diana', 'f'], ['Souphi', 'Sophie', 'f'], ['Yvi', 'Ivy', 'f'],
      ['Yris', 'Iris', 'f'], ['Dēsi', 'Daisy', 'f'], ['Phēth', 'Faith', 'f'], ['Zoi', 'Joy (common j > z)', 'f'], ['Rous', 'Rose', 'f']]),
    learned: KNAMES.gen('hykkousoi', 'learned', [['Jathroklēs', 'Jethro + -klēs, glory (the learned j kept)', 'm'], ['Jouseph', 'Joseph (learned: the j kept)', 'm'], ['Jōnathan', 'Jonathan (learned)', 'm'],
      ['Jōanna', 'Joanna (learned)', 'f'], ['Jouliē', 'Julie (learned)', 'f'], ['Symonoklēs', 'Simon + -klēs', 'm']]),
    gen: [[['is', 's'], "the father's: genitive -is, -s after a vowel (from 's)"]],
    deme: [['of Pēr, Ys', 'the Pier deme of Ys'], ['of Kous, Ys', 'the Coast deme of Ys'], ['of Tour, Ys', 'the Tower deme of Ys'], ['of Dokk, Tēthys', 'the Dock deme of Tethys'],
      ['of Hy, Tēthys', 'the High deme of Tethys'], ['of Phlatt, Trigōn', 'the Flats deme of Trigon'], ['of Mēr, Trigōn', 'the Mere deme of Trigon']]
  },
  kin: { father: 'given' }, sexed: ['learned'],
  patterns: [
    { w: 6, p: 'given =father+^gen deme', note: "the name, the father's in -is, and the deme of the city" },
    { w: 3, rank: 'noble', p: 'learned =father+^gen deme', note: 'the learned register of the elected and the rich: the j kept, -klēs' }
  ] });

/* ---------- 7. The Ring Sea Islanders: Sikau (east) and Hikau (west) ---------- */
KNAMES.def({ id: 'islanders', typed: { 'ʻ': "'", 'ñ': 'ng' }, tongue: 'Sikau (east)', peoples: ['islanders'], gendered: false,
  lists: {
    word: KNAMES.gen('islanders', 'word', [['Mūnu', 'moon'], ['Sana', 'sun'], ['Tā', 'star'], ['Tai', 'tide'], ['Nai', 'night'], ['Sei', 'sail'], ['Kolo', 'gold'],
      ['Vini', 'wind'], ['Lei', 'rain'], ['Pele', 'pearl'], ['Sāʻa', 'shark'], ['Līfi', 'reef'], ['Kolala', 'coral'], ['Tūmu', 'storm'],
      ['Tono', 'dawn'], ['Fomo', 'foam'], ['Faua', 'flower'], ['Osana', 'ocean'], ['Sīti', 'sweet'], ['Lai', 'light']]),
    o: [['o', 'of (what one belongs to: kin, island, ship)']],
    isle: [['Kautoa', 'Kautoa'], ['Te Tono', 'the Throne (east name)'], ['Ailana Tai', 'Tide Island']]
  },
  patterns: [
    { w: 3, p: '=grandparent o =father', note: "a grandparent's name, passed down (the ancestor shrines), o, the father's" },
    { w: 3, p: 'word o =father', note: "given name, o (belonging), the father's name" },
    { w: 3, p: 'word +word:lower o isle', note: 'a doubled name of two words, o, the home island' },
    { w: 2, p: 'word +word:lower', note: 'a two-word name alone' }
  ], kin: { father: 'word', grandparent: 'word' } });
KNAMES.def({ id: 'islanders_w', tongue: 'Hikau (west)', peoples: ['islanders'], gendered: false,
  lists: {
    word: KNAMES.gen('islanders_w', 'word', [['Mūnu', 'moon'], ['Hana', 'sun'], ['Tā', 'star'], ['Tai', 'tide'], ['Nai', 'night'], ['Hei', 'sail'], ['Koro', 'gold'],
      ['Vini', 'wind'], ['Rei', 'rain'], ['Pere', 'pearl'], ['Hāka', 'shark'], ['Rīfi', 'reef'], ['Korara', 'coral'], ['Tūmu', 'storm'],
      ['Tono', 'dawn'], ['Fomo', 'foam'], ['Faua', 'flower'], ['Ohana', 'ocean'], ['Hīti', 'sweet'], ['Rai', 'light'],
      ['Akono', 'harbour-master (Hykkousik arkhōn)'], ['Retu', 'lamp (Zeijani lētum)']]),
    o: [['o', 'of']],
    isle: [['Huruna', 'the Throne (west name, from Zeijani)'], ['Heitanini', "Zey'danin"], ['Te Hī Rini', 'the Ring Sea']]
  },
  patterns: [
    { w: 3, p: '=grandparent o =father', note: "a grandparent's name, passed down, o, the father's" },
    { w: 3, p: 'word o =father', note: "given, o, the father's name" },
    { w: 3, p: 'word +word:lower o isle', note: 'a two-word name, o, the home' }
  ], kin: { father: 'word', grandparent: 'word' } });

/* ---------- 8. Xanadu: Xanadui ---------- */
KNAMES.def({ id: 'xanadu', typed: { d: 'dh', 'ṭ': 't', 'ḍ': 'd', 'ṇ': 'n', 'ś': 'sh', 'ñ': 'ny', 'ṅ': 'ng', 'ṛ': 'r', 'ṃ': 'm' },  /* ṛ ṃ: the owner, 2026-12-05 */ tongue: 'Xanadui', peoples: ['xanadu'], givenSlot: 'given',
  /* two names, no surname , Tibetan-fashion: an Ancient name and a word-name; a family name only for the
     Sultan's line and the merchant houses */
  lists: {
    given: KNAMES.gen('xanadu', 'given', [['Ḍāniyal', 'Daniel', 'm'], ['Ḍewiḍ', 'David', 'm'], ['Pīṭar', 'Peter', 'm'], ['Eḍwarḍ', 'Edward', 'm'], ['Siṭīwã', 'Stephen', 'm'],
      ['Xarolḍ', 'Harold', 'm'], ['Xenrī', 'Henry', 'm'], ['Ricarḍ', 'Richard', 'm'], ['Pharãk', 'Frank', 'm'], ['Wikṭar', 'Victor', 'm'],
      ['Ḍejī', 'Daisy', 'f'], ['Roj', 'Rose', 'f'], ['Ḍāyanā', 'Diana', 'f'], ['Sārā', 'Sarah', 'f'], ['Xannā', 'Hannah', 'f'],
      ['Gares', 'Grace', 'f'], ['Parl', 'Pearl', 'f'], ['Wikṭoriyā', 'Victoria', 'f'], ['Rubī', 'Ruby', 'f'], ['Śerī', 'Sherry', 'f']]),
    word: KNAMES.gen('xanadu', 'word', [['Sitār', 'star (st- broken)'], ['Sã', 'sun (the final n a nasal)'], ['Ghol', 'gold (breathy before a long vowel)'], ['Pīs', 'peace'], ['Lakkī', 'lucky'],
      ['Ḍhom', 'dome'], ['Satõ', 'stone'], ['Phāyar', 'fire (f > ph)'], ['Xāi', 'high (h > x)'], ['Qol', 'cold'], ['Mũ', 'moon'], ['Jīro', 'zero: the empty wheel']]),
    sar: [['Sar-', 'the honorific (from sir)']],
    house: [['Ghol Ṭiyar-āl', 'the Golden Tears (a merchant house)'], ['Ṭū Xorn-āl-ab', 'of the Two Horns (house; two > ṭū)'], ['Rer Ḍiwāijar-āl', 'the Rare Devisers']],
    line: [['Rishtowar-āl', "of Rishtowar's line (the Sultans)"]]
  },
  patterns: [
    { w: 6, p: 'given word', note: 'two names, no surname: an Ancient name and a word-name' },
    { w: 2, rank: 'noble', p: 'sar+given word', note: 'a courtier: the honorific sar-' },
    { w: 2, rank: 'merchant', p: 'given word house', note: 'a merchant: the house is the only family name outside the Sultan\'s line' },
    { w: 1, rank: 'royal', p: 'sar+given line', note: "the Sultan's line" }
  ] });

/* ---------- 9. Yuni ---------- */
KNAMES.def({ id: 'yuni', tongue: 'Yuni speech', peoples: ['yuni', 'geomancers'], givenSlot: 'given',
  /* the owner, 2026-11-30: the oligarchs keep their office-door families; everyone else takes a clipped Ancient surname */
  lists: {
    given: KNAMES.gen('yuni', 'given', [['Robbo', 'Robert, clipped', 'm'], ['Dazza', 'Darren', 'm'], ['Kevvo', 'Kevin', 'm'], ['Stivo', 'Steve', 'm'], ['Gazza', 'Gary', 'm'],
      ['Wainno', 'Wayne (ay > ai)', 'm'], ['Bruzzo', 'Bruce', 'm'], ['Mikki', 'Michael', 'm'], ['Daivo', 'Dave (day > dai)', 'm'],
      ['Shazza', 'Sharon', 'f'], ['Kazza', 'Karen', 'f'], ['Kaidi', 'Kate (t > d between vowels)', 'f'], ['Jaini', 'Jane', 'f'], ['Shelli', 'Michelle', 'f'],
      ['Shilo', 'Sheila', 'f'], ['Traici', 'Tracy', 'f'], ['Belli', 'Belinda', 'f'], ['Dommi', 'Dominique', 'f']]),
    sur: KNAMES.gen('yuni', 'sur', [['Smitho', 'Smith, clipped'], ['Jonesy', 'Jones'], ['Thommo', 'Thompson'], ['Wilko', 'Wilkinson'], ['Davo', 'Davies'], ['Macca', 'McKay'],
      ['Johnno', 'Johnson'], ['Brownie', 'Brown'], ['Kello', 'Kelly'], ['Hoggo', 'Hogan'], ['Robbo', 'Robertson']]),
    trade: [['Chippi', 'chippie: a carpenter'], ['Brikki', 'brickie: a bricklayer'], ['Sparki', 'sparky: a wire-man'], ['Truggi', 'truckie: a hauler'],
      ['Wofi', 'wharfie: a dock hand'], ['Aggi', 'Aggie: a valley farmer'], ['Servo', 'a Geomancer pump hand (servo)']],
    family: [['of the Regi', 'the Registrar family: an oligarch line named for its office door'], ['of the Libbo', 'the Library family'],
      ['of the Admo', 'the Administration family'], ['of the Vetti', 'the Veterinary family'], ['of the Survo', 'the Survey family']]
  },
  patterns: [
    { w: 5, p: 'given sur', note: 'a clipped name and a clipped Ancient surname' },
    { w: 2, p: 'given sur trade', note: 'with a clipped trade as a byname' },
    { w: 3, rank: 'noble', p: 'given family', note: 'an oligarch family, named for the office its founders held' }
  ] });

/* ---------- 10. The Monks of History ---------- */
KNAMES.def({ id: 'historians', tongue: "the Historians' English", peoples: ['historians'], givenSlot: 'brother',
  lists: {
    brother: [['Brother Bede', 'name in religion: a chronicler of the Ancient record', 'm'], ['Brother Froissart', 'a chronicler', 'm'],
      ['Brother Gibbon', 'a historian', 'm'], ['Brother Tacitus', 'a historian', 'm'], ['Brother Sima', 'Sima Qian', 'm'], ['Brother Khaldun', 'Ibn Khaldun', 'm'],
      ['Sister Herodotus', 'a historian', 'f'], ['Sister Anna', 'Anna Komnene', 'f'], ['Sister Pepys', 'a diarist', 'f'], ['Sister Murasaki', 'a chronicler of a court', 'f'],
      /* the near and far eastern sages the Order favours ; Lu-Tze is Laozi as an Ancient book spelled him */
      ['Brother Laozi', 'a far-eastern sage (Lu-Tze is the same name)', 'm'], ['Brother Zhuangzi', 'a far-eastern sage', 'm'], ['Brother Mencius', 'a far-eastern sage', 'm'],
      ['Brother Basho', 'a far-eastern poet and traveller', 'm'], ['Brother Avicenna', 'a near-eastern sage (Ibn Sina)', 'm'], ['Brother Rumi', 'a near-eastern sage', 'm'],
      ['Brother Biruni', 'a near-eastern scholar (al-Biruni)', 'm'], ['Sister Ban Zhao', 'a far-eastern historian', 'f'], ['Sister Hypatia', 'a near-eastern sage', 'f'],
      ['Sister Rabia', 'a near-eastern mystic (Rabia of Basra)', 'f']],
    house: [['of Longsong', 'the mother house'], ['of Keepwell', 'the field house'], ['of the Dalab chapter', 'a chapterhouse'], ['of Locus', 'a chapterhouse']],
    mark: [['◉', 'seen'], ['◌', 'said'], ['△', 'inferred']]
  },
  patterns: [
    { w: 5, p: 'brother house', note: 'a name in religion and the house' },
    { w: 1, rank: 'oidong', p: "'Sar' brother house", note: 'addressed by an Oidong-born junior: the Xanadui honorific' }
  ] });

/* ---------- 11. Dalab: the high tongue (priests) and the low tongue (everyone else) ---------- */
KNAMES.def({ id: 'dalab', tongue: 'Dalab (high and low)', peoples: ['dalabites', 'giants'], givenSlot: 'low', sexed: ['high', 'hgiven'],
  lists: {
    high: [['Margaret Holloway', "a staff name, kept whole: the priests' surnames are the lab staff's", 'f'], ['Samuel Okafor', 'a staff name', 'm'],
      ['Priya Lindqvist', 'a staff name', 'f'], ['Daniel Marsh', 'a staff name', 'm'], ['Helen Ashdown', 'a staff name', 'f'], ['Thomas Reyes', 'a staff name', 'm']],
    low: KNAMES.gen('dalab', 'low', [['Teben', 'Steven (s lost before a stop, v > b)', 'm'], ['Piita', 'Peter (-er > -a)', 'm'], ['Tamas', 'Thomas (th > t)', 'm'],
      ['Oliba', 'Oliver', 'm'], ['Arri', 'Harry (h lost)', 'm'], ['Vikta', 'Victor', 'm'],
      ['Esta', 'Esther', 'f'], ['Edda', 'Heather', 'f'], ['Rozi', 'Rosie', 'f'], ['Grees', 'Grace', 'f'], ['Mai', 'May', 'f'], ['Lili', 'Lily', 'f']]),
    da: [['Dasmit', 'the smith'], ['Dafisa', 'the fisher'], ['Dakaapenta', 'the carpenter'], ['Damoundman', 'the mound-man'],
      ['Dagaad', 'the guard'], ['Datrada', 'the trader']],
    title: [['Doctor', 'a lab title: the senior priests'], ['Supervisor', 'a lab title'], ['Director', 'a lab title: the High Priest\'s office'],
      ['Technician', 'a lab title: a junior priest'], ['Intern', 'a lab title: a novice'], ['Geneticist', 'a lab title: of the Halls of Reformation']],
    hgiven: KNAMES.gen('dalab', 'hgiven', [['Margaret', 'an Ancient name, said in the high tongue', 'f'], ['Samuel', 'an Ancient name', 'm'], ['Priya', 'an Ancient name', 'f'], ['Daniel', 'an Ancient name', 'm'],
      ['Helen', 'an Ancient name', 'f'], ['Thomas', 'an Ancient name', 'm'], ['Ruth', 'an Ancient name', 'f'], ['Owen', 'an Ancient name', 'm']]),
    batch: [['Seben', 'seven'], ['Tri', 'three'], ['Faib', 'five'], ['Nain', 'nine']],
    num: [['Wan', 'one'], ['Tu', 'two'], ['Fo', 'four'], ['Siks', 'six']]
  },
  patterns: [
    { w: 6, p: 'low da', note: 'a low-tongue name and da- + a trade' },
    { w: 2, rank: 'priest', p: 'title hgiven', note: 'a priest: a lab title and a given name in the high tongue' },
    { w: 1, rank: 'giant', p: "'Batch' batch -num", note: "a Giant: named by the Halls' batch and number, said in the low tongue " }
  ] });

/* ---------- 12. The Zeijani of Dhelv ---------- */
KNAMES.def({ id: 'zeijani', typed: { 'ṣ': 's', 'ṭ': 't', 'š': 'sh', 'ḫ': 'kh' }, tongue: 'Zeijani', peoples: [], givenSlot: 'subj',
  lists: {
    subj: KNAMES.gen('zeijani', 'subj', [['Ṣunum', 'the sun'], ['Šrūnum', 'the Throne'], ['Pērum', 'the fire'], ['Ṭānum', 'the town'], ['Ḫūmum', 'home'],
      ['Lētum', 'the light'], ['Dāqum', 'the dark'], ['Guldum', 'gold'], ['Ṣṭārum', 'the star'], ['Šingim', 'the thing']]),
    verb: [['ḫiddu', 'hid (him / her)'], ['qīpdu', 'kept'], ['gēbdu', 'gave'], ['ṣēbdu', 'saved'], ['lītdu', 'lit'], ['mēddu', 'made']],
    son: [['ṣinim', 'son (of)', 'm'], ['dāṭarum', 'daughter (of)', 'f']]
  },
  sexed: ['son'],
  patterns: [
    { w: 5, p: 'subj -verb son =father', note: "a sentence name, verb last (Akkadian-fashion), and son/daughter of the father" },
    { w: 2, p: 'subj -verb', note: 'the sentence name alone' }
  ], kin: { father: 'subj' } });

/* ---------- 13. The ash nomads: Andarū ---------- */
KNAMES.def({ id: 'ashnomads', typed: { 'š': 'sh', 'ḫ': 'kh' }, tongue: 'ash nomad', peoples: [], givenSlot: 'subj',
  lists: {
    subj: KNAMES.gen('ashnomads', 'subj', [['Sunu', 'the sun (Zeijani ṣunum, the -m lost)'], ['Šrūnu', 'the Throne'], ['Pēru', 'the fire'], ['Tānu', 'the town'],
      ['Ḫūmu', 'home'], ['Lētu', 'the light'], ['Dāku', 'the dark'], ['Māru', 'war (w > m)'], ['Stāru', 'the star'], ['Andaru', 'the wanderer']]),
    verb: [['ḫiddu', 'hid'], ['kīpdu', 'kept'], ['gēbdu', 'gave'], ['sēbdu', 'saved'], ['māktu', 'walked (w > m)']],
    son: [['sini', 'son (of)', 'm'], ['dātaru', 'daughter (of)', 'f']]
  },
  sexed: ['son'],
  patterns: [{ w: 5, p: 'subj -verb son =father', note: 'the Zeijani sentence name, the emphatics softened' }, { w: 2, p: 'subj -verb' }],
  kin: { father: 'subj' } });

/* ---------- 14. The desert nomads: Dasrī ---------- */
KNAMES.def({ id: 'dasri', typed: { 'ṣ': 's', 'ṭ': 't', 'ḍ': 'd', 'ḥ': 'h', 'š': 'sh', 'ǧ': 'j', 'ḏ': 'dh', 'ẓ': 'z', 'ġ': 'gh' },  /* ǧ ḏ ẓ ġ: the owner, 2026-12-05 */ tongue: 'Dasrī', peoples: ['dasri', 'catch_twins_caravaneers'], givenSlot: 'given',
  lists: {
    given: KNAMES.gen('dasri', 'given', [['Dāfid', 'David (v > f)', 'm'], ['Bīṭar', 'Peter (p > b, t emphatic by a)', 'm'], ['Jarī', 'Gary (g > j)', 'm'], ['Ṣaymūn', 'Simon', 'm'],
      ['Thūmās', 'Thomas (th kept)', 'm'], ['Ḥarī', 'Harry (h > ḥ)', 'm'], ['Awin', 'Owen', 'm'], ['Bawl', 'Paul', 'm'], ['Kifin', 'Kevin', 'm'], ['Ijrānṭ', 'Grant (a vowel before the cluster)', 'm'],
      ['Ṣāra', 'Sarah', 'f'], ['Ḥanna', 'Hannah', 'f'], ['Ijrays', 'Grace', 'f'], ['Kayṭ', 'Kate', 'f'], ['Bamīla', 'Pamela', 'f'],
      ['Fiyūna', 'Fiona', 'f'], ['Rūth', 'Ruth', 'f'], ['Fīra', 'Vera', 'f'], ['Jayl', 'Gail', 'f'], ['Ḥūb', 'Hope', 'f']]),
    son: [['ṣan', 'son of (English son; it sounds like ṣan, the sun)', 'm'], ['dawṭar', 'daughter of', 'f']],
    laqab: [['ar-Rāydar', 'the rider'], ['aṭ-Ṭawl', 'the tall'], ['al-Kābtin', 'the captain'], ['aš-Šaydī', 'of Shade'], ['al-Qamalī', 'the cameleer'],
      ['al-Ḥadmān', 'the headman']]
  },
  sexed: ['son'],
  patterns: [
    { w: 5, p: 'given son =father', note: "given, son/daughter of the father (Arabic nasab)" },
    { w: 3, p: 'given son =father laqab', note: 'with a byname in al- (the sun letters assimilate: ar-, aṭ-, aš-)' }
  ] });

/* ---------- 14b. The Free Dasri of Nomad Country (LORE.md 6.8; lore/PLAN-DASRI-SPLIT.md; Travis, 2026-12-14) ----------
   Dasrī worn by seven more rules (tools/names/tongues/dasri.py free()): ejectives for the emphatics, doubled long vowels,
   nasal vowels, ł. No "son of" and no article: a given name, an earned deed-name, and the mother's group. */
KNAMES.def({ id: 'dasri_free', typed: { 'ł': 'lh', 'ą': 'a', 'ę': 'e', 'į': 'i', 'ǫ': 'o', 'ų': 'u', 'š': 'sh' }, tongue: 'Free Dasrī', peoples: [], givenSlot: 'given',
  lists: {
    given: KNAMES.gen('dasri_free', 'given', [['Daafid', 'David', 'm'], ['Biit\'ar', 'Peter (p > b, the t ejective)', 'm'], ['Jarii', 'Gary', 'm'], ['Haarii', 'Harry', 'm'],
      ['Awin', 'Owen', 'm'], ['Bawł', 'Paul (l at the end > ł)', 'm'], ['Kifį', 'Kevin (a nasal before the final n)', 'm'], ['Kamaał', 'Kamal', 'm'],
      ['Ts\'aara', 'Sarah (ṣ > ts\')', 'f'], ['Hana', 'Hannah', 'f'], ['Ijrays', 'Grace', 'f'], ['Kayt\'', 'Kate (a final t ejective)', 'f'],
      ['Fiyuuna', 'Fiona', 'f'], ['Ruuth', 'Ruth', 'f'], ['Jayl', 'Gail', 'f'], ['Huub', 'Hope', 'f']]),
    deed: [['Ridarí', 'the one who rides'], ['K\'raa', 'Crow'], ['Thurn', 'Thorn'], ['Rad Hand', 'Red Hand'], ['Hus-T\'aak\'ar', 'Horse-Taker'],
      ['T\'uu Husaz', 'Two Horses'], ['Dast\'', 'Dust'], ['Kwaayat\'', 'Quiet'], ['Faarsiyarí', 'the one who sees far'], ['Naytwaak\'ar', 'Night-Walker'],
      ['Blak\' Hus', 'Black Horse'], ['Sawłt\'', 'Salt'], ['Huk\'', 'Hawk'], ['Snaak\'', 'Snake'], ['Lisnarí', 'the one who listens'],
      ['Ranarí', 'the one who runs'], ['Stuun Kluub', 'Stone Club'], ['Fuk\'s', 'Fox'], ['Swift\'', 'Swift'], ['Laafs-at\'-Wawłz', 'Laughs-at-Walls']],
    group: [['Thurn Biibał', 'the Thorn people'], ['Radruk\' Biibał', 'the Red Rock people'], ['K\'ut\'anwud Biibał', 'the Cottonwood people'],
      ['Sbrinj Biibał', 'the Spring people'], ['Juunibar Biibał', 'the Juniper people'], ['Hurn Biibał', 'the Horn people'],
      ['Wał Biibał', 'the Well people'], ['K\'anyą Biibał', 'the Canyon people']]
  },
  patterns: [
    { w: 5, p: 'given deed', note: 'an adult: the given name and the deed-name earned (a nickname takes -í)' },
    { w: 2, p: 'given', note: 'a young person: no deed-name yet' },
    { w: 3, p: "given 'af' group", note: "the given name and the mother's group (af, of)" }
  ] });

/* ---------- 15. The abyssal people: Tabist ---------- */
KNAMES.def({ id: 'tabist', typed: { 'ṣ': 's', 'ṭ': 't', 'š': 'sh', 'ǧ': 'j', 'ḏ': 'dh', 'ẓ': 'z', 'ġ': 'gh' },  /* ǧ ḏ ẓ ġ: the owner, 2026-12-05 */ tongue: 'Tabist', peoples: ['tabisti'], givenSlot: 'given',
  lists: {
    given: KNAMES.gen('tabist', 'given', [['Afiṭar', 'Peter (masculine a-, p > f)', 'm'], ['Adabid', 'David (v > b)', 'm'], ['Agari', 'Gary (g kept)', 'm'], ['Aṭum', 'Tom', 'm'],
      ['Asaymun', 'Simon', 'm'], ['Awin', 'Owen', 'm'], ['Ahari', 'Harry (h kept)', 'm'], ['Afawl', 'Paul', 'm'],
      ['Taruzt', 'Rose (feminine t-...-t)', 'f'], ['Tamarit', 'Mary', 'f'], ['Tagrayst', 'Grace', 'f'], ['Takayt', 'Kate', 'f'],
      ['Tahelent', 'Helen', 'f'], ['Tafiyunt', 'Fiona', 'f'], ['Tarutt', 'Ruth', 'f'], ['Tahuft', 'Hope (p > f)', 'f']]),
    son: [['aṣan', 'son of (masculine a-)', 'm'], ['tadawṭt', 'daughter of (feminine t-...-t)', 'f']],
    place: [['di Tašayt', 'at Shade'], ['di Taxant', 'at the Khan'], ['di Aleṭṭar', 'at the Altar']]
  },
  sexed: ['son'],
  patterns: [{ w: 5, p: 'given son =father', note: 'given, son/daughter of the father: the gender in the wrapping' },
    { w: 2, p: 'given son =father place', note: 'with the home' }] });

/* ---------- 16. The Scyvoi: the Borunsa (Boruntun) ---------- */
KNAMES.def({ id: 'borunsa', typed: { 'ç': 'ch', 'ş': 'sh' },  /* ı stays: the search key reads it as i  */ tongue: 'Boruntun', peoples: [], gendered: false,
  harmony: { back: 'aıou', front: 'eiöü' },
  lists: {
    word: KNAMES.gen('borunsa', 'word', [['Vulf', 'wolf'], ['Fayır', 'fire'], ['Filem', 'flame'], ['Sıtar', 'star'], ['Suton', 'stone'], ['Mun', 'moon'], ['Hılav', 'claw'],
      ['Bitir', 'bitter'], ['Şadu', 'shadow'], ['Vilu', 'willow'], ['Yelu', 'yellow'], ['Ret', 'red'], ['Golt', 'gold'], ['Holt', 'cold'],
      ['San', 'sun'], ['Sandır', 'thunder'], ['Ayırn', 'iron'], ['Filavır', 'flower'], ['Sıkayt', 'scythe'], ['Kip', 'keep']]),
    clan: [['Borun', 'the burn (the oldest clan)'], ['Fayır', 'fire'], ['Sıkayt', 'scythe'], ['Hopi', 'kopje'], ['Gıras', 'grass'],
      ['Lizirt', 'lizard'], ['Sansun', 'Sun (under Voth)'], ['Aş', 'ash']],
    own: [[['nı', 'ni'], 'own, of (-nı / -ni, by harmony)']],
    kin: [['Kin', 'a war leader (king)']], sif: [['Şif', 'a headman Voth appoints (shiv)']]
  },
  patterns: [
    { w: 5, p: 'word +word:lower clan +^own', note: "two words (Turkic-fashion), and the clan's brand with -nı / -ni" },
    { w: 2, p: 'word clan +^own', note: 'one word and the clan' },
    { w: 1, rank: 'chief', p: 'kin word clan +^own', note: 'a war leader' },
    { w: 1, rank: 'headman', p: 'sif word clan +^own', note: "Voth's headman: said as an insult by the free tribes" }
  ] });

/* ---------- 17. Jimjam: Jamṭōkku, the birth-day, and the Maya layer  ---------- */
KNAMES.def({ id: 'jimjam', tongue: 'Jamṭōkku', peoples: ['jimjam'], givenSlot: 'given', sexed: ['ixah'],
  /* typed: the curled letters plain, the dental ones th / dh (page t d are dental, ṭ ḍ retroflex) */
  typed: { tz: 'tz', tt: 'tth', dd: 'ddh', 'ṭṭ': 'tt', 'ḍḍ': 'dd', 'ḷḷ': 'llh', t: 'th', d: 'dh', 'ṭ': 't', 'ḍ': 'd', 'ḷ': 'lh', 'ṅ': 'ng',
    'ṟ': 'rr', 'ṉ': 'n', 'ḻ': 'zh', 'ñ': 'ny', 'ĵ': 'j' },
  /* ḷḷ llh: the owner, 2026-12-04 (Veḷḷai > Vellhai). ṟ rr, ṉ n, ḻ zh, ñ ny, ĵ j: the owner, 2026-12-05 (the letters proposal:
     āṟu > ārru, Ciṉṉa > Cinna, Āḻa > Āzha, Viĵil > Vijil) */
  lists: {
    ixah: [['Ix', "she, said ish (written x, as the Maya wrote it): the woman's mark before her name ", 'f'],
      ['Ah', "he: the man's mark before his name ", 'm']],
    given: KNAMES.gen('jimjam', 'given', [['Robarṭṭu', 'Robert (final stop doubled + u)', 'm'], ['Paṭirikku', 'Patrick (cluster split by an echo vowel)', 'm'], ['Biraiyan', 'Brian', 'm'],
      ['Vikṭar', 'Victor', 'm'], ['Viliyam', 'William (w > v)', 'm'], ['Fereḍḍu', 'Fred', 'm'], ['Ḍēvu', 'Dave', 'm'], ['Jān', 'John', 'm'], ["Otz'i", "Ozzy (a final z > tz', the Maya ejective)", 'm'],
      ['Gerēsu', 'Grace', 'f'], ['Mēri', 'Mary', 'f'], ['Kēṭṭu', 'Kate', 'f'], ['Rōsu', 'Rose', 'f'], ['Lili', 'Lily', 'f'], ['Ḍēsi', 'Daisy', 'f'],
      ['Pōli', 'Polly', 'f'], ['Ānu', 'Ann', 'f'], ["Litz'i", "Lizzie (z > tz')", 'f'], ["Betz'i", "Betsy (ts > tz')", 'f']]),
    num: [['Van', '1'], ['Ṭū', '2'], ['Tirī', '3'], ['Fōr', '4'], ['Faivu', '5'], ['Siksu', '6'], ['Sevan', '7'], ['Ēṭṭu', '8'], ['Nain', '9'],
      ['Ṭen', '10'], ['Ilevan', '11'], ['Ṭuvelvu', '12'], ['Tarṭīn', '13']],
    day: [['Sanḍē', 'Sunday'], ['Manḍē', 'Monday'], ['Ṭyūsḍē', 'Tuesday'], ['Vensḍē', 'Wednesday'], ['Tarsḍē', 'Thursday'], ['Firaiḍē', 'Friday'], ["Sa'arḍē", 'Saturday']],
    beast: KNAMES.gen('jimjam', 'beast', [['Jāgvār', 'jaguar'], ['Īgal', 'eagle'], ['Sinēkku', 'snake'], ['Aul', 'owl'], ['Ḍīr', 'deer'], ['Bāṭṭu', 'bat'], ['Filinṭu', 'flint'], ['Sumōkku', 'smoke'], ['Rēnu', 'rain']]),
    part: KNAMES.gen('jimjam', 'part', [['Kilā', 'claw'], ['Ṭūttu', 'tooth'], ['Vingu', 'wing'], ['Haṭṭu', 'heart'], ['Ai', 'eye']]),
    mark: [['Hiḍḍanu', 'hidden child: born while Two-Day is behind the giant'], ['Kiḷnu-blesu', 'kiln-blessed: born while Day crosses the giant']],
    van: [['kaunṭavan', 'count-man: a day-keeper']]
  },
  patterns: [
    { w: 6, p: 'ixah given num day', note: "the mark (Ix / Ah), the given name, and the birth-day: the Thirteen's number and the Week's name" },
    { w: 1, p: 'ixah given num day mark', note: 'with a birth-mark' },
    { w: 3, rank: 'noble', p: 'ixah num day beast -part', note: 'a lord: the birth-day and a beast-name (Mixtec-fashion, 8 Deer Jaguar-Claw)' },
    { w: 2, rank: 'daykeeper', p: 'ixah given num day van', note: 'a day-keeper' }
  ] });

/* Dilihan : the veterans' colony keeps an old-fashioned Izani (the court's dropped first vowel never reached it)
   and dates by Jimjam's Count, so its people carry the birth-day after the Izani name */
KNAMES.def({ id: 'dilihan', typed: { 'ñ': 'ny', 'ṭ': 't', 'ḍ': 'd' }, tongue: 'Izani (Dilihan) + the Count', peoples: ['izani'], givenSlot: 'given',
  lists: {
    given: KNAMES.gen('dilihan', 'given', KNAMES.CULTURES.izani.lists.given), trade: KNAMES.CULTURES.izani.lists.trade,
    num: KNAMES.CULTURES.jimjam.lists.num, day: KNAMES.CULTURES.jimjam.lists.day,
    kom: [['Komandar', 'commander: the old form (the court says kmandar)']]
  },
  patterns: [{ w: 5, p: 'given trade num day', note: 'an Izani name and trade, and the birth-day by the Count' },
    { w: 1, rank: 'noble', p: 'kom given num day', note: "a veterans' council officer" }] });

/* ---------- 18. Korona: names in the Hum ---------- */
KNAMES.def({ id: 'hum', tongue: 'Hām', peoples: [], gendered: false,
  lists: {
    syl: KNAMES.gen('hum', 'syl', [['Sān', 'sun'], ['Tā', 'star'], ['Wǒ', 'water'], ['Kǒ', 'gold'], ['Pāi', 'fire; fly'], ['Té', 'tepui; table'], ['Lǒ', 'road'],
      ['Sí', 'ship'], ['Mun', 'moon'], ['Len', 'rain'], ['Win', 'wind'], ['Káu', 'cloud'], ['Kāi', 'sky'], ['Sōn', 'song'], ['Sai', 'the giant']])
  },
  patterns: [{ w: 5, p: 'syl -syl:lower', note: 'two syllables joined, as pāi-tá is: the name a stranger is called in the Hum' },
    { w: 1, p: 'syl', note: 'one syllable' }] });

/* Korona's three speeches of the Hum (the owner, 2026-12-04; tools/names/tongues/ham.py, VARIANTS): every tone, register and vowel
   kept, as the tune carries the meaning (LORE.md 6.18); only the consonants a throat makes change. The human speech is the base Hum;
   the toadmen croak it from the throat (s > h, h > kh, a final nasal ng, a rising syllable ends -k, a falling one -h); the beaked
   people pipe and trill it (no lips: p > t, m > n; h and w whistled away; l > r, t > tr). */
KNAMES.def({ id: 'hum_human', tongue: 'Hām (human speech)', peoples: ['korona_human'], gendered: false,
  lists: { syl: KNAMES.gen('hum_human', 'syl', KNAMES.CULTURES.hum.lists.syl) },
  patterns: [{ w: 5, p: 'syl -syl:lower', note: 'two syllables joined: a Hum name as a human of the tepuis says it' },
    { w: 1, p: 'syl', note: 'one syllable' }] });
KNAMES.def({ id: 'hum_toad', tongue: 'Hām (toadman speech)', peoples: ['korona_toad'], gendered: false,
  lists: {
    syl: KNAMES.gen('hum_toad', 'syl', [['Hāng', 'sun'], ['Tā', 'star'], ['Wǒk', 'water'], ['Kǒk', 'gold'], ['Pāi', 'fire; fly'], ['Ték', 'tepui; table'],
      ['Lǒk', 'road'], ['Hík', 'ship'], ['Mung', 'moon'], ['Leng', 'rain'], ['Wing', 'wind'], ['Káuk', 'cloud'], ['Kāi', 'sky'], ['Hōng', 'song'], ['Hai', 'the giant']])
  },
  patterns: [{ w: 5, p: 'syl -syl:lower', note: 'two syllables joined, croaked from the throat-sac (sān-lǒ > hāng-lǒk)' },
    { w: 1, p: 'syl', note: 'one syllable' }] });
KNAMES.def({ id: 'hum_bird', tongue: 'Hām (birdperson speech)', peoples: ['korona_bird'], gendered: false,
  lists: {
    syl: KNAMES.gen('hum_bird', 'syl', [['Sān', 'sun'], ['Trā', 'star'], ['Ǒ', 'water'], ['Kǒ', 'gold'], ['Tāi', 'fire; fly'], ['Tré', 'tepui; table'],
      ['Rǒ', 'road'], ['Sí', 'ship'], ['Nun', 'moon'], ['Ren', 'rain'], ['In', 'wind'], ['Káu', 'cloud'], ['Kāi', 'sky'], ['Sōn', 'song'], ['Sai', 'the giant']])
  },
  patterns: [{ w: 5, p: 'syl -syl:lower', note: 'two syllables joined, piped through a bill (pāi-tá > tāi-trá)' },
    { w: 1, p: 'syl', note: 'one syllable' }] });

/* ---------- 19. The Tungangs of the Rift line ---------- */
KNAMES.def({ id: 'tungang', tongue: 'Tungang', peoples: ['tungang'], givenSlot: 'given',
  /* family name + loj : Northern family names worn by the Tungang changes; the loj is said only away from home */
  lists: {
    given: KNAMES.gen('tungang', 'given', [['Peera', 'Peter (t between vowels > r, -er > -a)', 'm'], ['Arry', 'Harry (h lost)', 'm'], ['Wolta', 'Walter', 'm'], ['Arowd', 'Harold (-old > -owd)', 'm'],
      ['Ronowd', 'Ronald', 'm'], ["Albe'", 'Albert (the final t a catch)', 'm'], ['Uan', 'Owen (long o > ua)', 'm'], ['Jua', 'Joe', 'm'], ['Artha', 'Arthur', 'm'],
      ['Berry', 'Betty', 'f'], ['Kirry', 'Kitty', 'f'], ['Ilda', 'Hilda', 'f'], ['Ruaz', 'Rose', 'f'], ['Juan', 'Joan', 'f'], ['Edie', 'Edith', 'f'],
      ['Nellie', 'Nellie', 'f'], ['Aggie', 'Agnes', 'f'], ['Ada', 'Ada', 'f']]),
    fam: KNAMES.gen('tungang', 'fam', [['Akroyd', 'Ackroyd'], ['Olroyd', 'Holroyd (h lost)'], ['Burrawuth', 'Butterworth (t between vowels > r)'], ['Argreevz', 'Hargreaves'], ['Sutcliff', 'Sutcliffe'],
      ['Eeron', 'Heaton (h lost, t > r)'], ['Wirraka', 'Whittaker'], ['Aworth', 'Haworth'], ['Ramzborrom', 'Ramsbottom'], ['Stuanz', 'Stones (long o > ua)'], ['Owden', 'Holden (-old > -owd)']]),
    o: [['o', 'of']],
    loj: [['Loj Fower', 'Lodge Four (Ledge)'], ['Loj Twenny', 'Lodge Twenty'], ['Loj Sicks', 'Lodge Six'], ['Loj Thurty-Wun', 'Lodge Thirty-One'], ['Loj Leven', 'Lodge Eleven']]
  },
  patterns: [
    { w: 5, p: 'given fam', note: 'at home: given name and the family name' },
    { w: 3, p: 'given fam o loj', note: 'away from home: the loj added (never Nahn)' }
  ] });

/* ---------- 20. The Fellgangs, and the Travellers' cant ---------- */
KNAMES.def({ id: 'fellgang', tongue: 'Fell speech (+ Kimr loans)', peoples: ['fellgangs'], givenSlot: 'given',
  lists: {
    given: KNAMES.gen('fellgang', 'given', [['Peer', 'Peter (fell: the -a fallen too)', 'm'], ['Arr', 'Harry', 'm'], ['Arow', 'Harold (gowd > gow)', 'm'], ['Uan', 'Owen', 'm'], ['Jak', 'Jack', 'm'], ['Wil', 'Will', 'm'],
      ['Ilda', 'Hilda', 'f'], ['Ruaz', 'Rose', 'f'], ['Nell', 'Nellie', 'f'], ['Beth', 'Beth', 'f'], ['Mag', 'Maggie', 'f'], ['Juan', 'Joan', 'f']]),
    kimrgiven: [['Krag', 'crag (a Kimr small name, from a Kimr mother)'], ['Darg', 'dark (Kimr)'], ['Fern', 'fern (Kimr Ffern, the ff plain in fell mouths)'],
      ['Ros', 'rose (Kimr)'], ['Kol', 'coal (Kimr)'], ['Sdorm', 'storm (Kimr)']],
    of: [["o'", "of (the father's: Northern 'Ellen o' Jack's')"]],
    s: [["'s", "'s"]],
    family: [['Fowla', 'the Fowlers'], ['Ahskutta', 'the Ice-cutters'], ['Drova', 'the drovers'], ['Passkeepa', 'the pass-keepers'], ['Koppasmith', 'the coppersmiths']],
    cant: [['Kradz', 'the Kradz: dark said backwards'], ['Nart', 'tarn, backwards'], ['Keb', 'beck, backwards'], ['Sarb', 'brass, backwards'], ['Lef', 'fell, backwards']],
    /* the Kimr's taken names, as the raiders took them up (kimr-tongue.md section 7: tayg, to take a beast's strength): the mutation's
       sense lost, the form kept as a byname, worn by fell speech */
    taken: [['Hemma', "berserk: Kimr Hemr, the sabre-tooth's ferocity"], ['Duska', 'tusker-tough: Kimr Dwsgr'], ['Thair', 'wolf-true: Kimr Ddair, dd as th'],
      ['Helg', 'elk-swift: Kimr Helg'], ['Fam', 'mammoth-long: Kimr Famth, the end fallen'], ['Rainu', 'the charge: Kimr Rainw'], ['Lib', 'the guard: Kimr Lib'],
      ['Fer', 'bold, and greedy: Kimr Fer']],
    awrog: [['Awrog', 'wears the aurochs-horn helm: earned, never inherited']],
    irra: [['Irra', 'a hero of the Deeds: Kimr Hirw, the h lost (irras)']]
  },
  patterns: [
    { w: 4, p: "given of =father+s", note: "given name and the father's: 'Nell o' Peer's'" },
    { w: 3, p: 'given family', note: 'given name and the family, known by its work' },
    { w: 1, p: 'kimrgiven family', note: 'a child of a Kimr mother: a Kimr small name' },
    { w: 2, rank: 'traveller', p: 'given cant', note: "a Traveller: the family's name in the cant, said backwards" },
    { w: 4, rank: 'raider', p: 'given taken', note: 'a raider: a taken name, as the Kimr take them, won by a kill' },
    { w: 2, rank: 'raider', p: 'kimrgiven taken taken', note: 'a Wildcat raider of Kimr blood: two deeds' },
    { w: 1, rank: 'raider', p: 'given taken awrog', note: 'the raid leader who has earned the aurochs-horn helm' },
    { w: 1, rank: 'hero', p: 'irra given taken', note: 'a dead raider in the Deeds: Irra before the name' }
  ], kin: { father: 'given' } });

/* ---------- 21. The Glaziers of Opal Valley: Tungang words, Xanadui grammar ---------- */
KNAMES.def({ id: 'glaziers', typed: { d: 'dh', 'ṭ': 't', 'ḍ': 'd', 'ś': 'sh' }, tongue: 'Glazier speech', peoples: ['glaziers'], givenSlot: 'given',
  lists: {
    given: KNAMES.gen('glaziers', 'given', [['Pīrā', 'Peter (Tungang Peera, said Xanadui)', 'm'], ['Āroḍ', 'Harold (Arowd)', 'm'], ['Uã', 'Owen (Uan, the final n nasal)', 'm'], ['Arṭhā', 'Arthur', 'm'],
      ['Ilḍā', 'Hilda', 'f'], ['Ruāj', 'Rose (Ruaz, z > j)', 'f'], ['Ḍijī', 'Edie', 'f'], ['Nelī', 'Nellie', 'f']]),
    ab: [['-ab', 'of (the father)']],
    job: [['Kaṭṭar', 'cutter: a potch cutter'], ['Lampā', 'lamp-man'], ['Sitūrḍ', 'steward'], ['Bukman', 'book-man']]
  },
  patterns: [{ w: 5, p: 'given =father+ab', note: "given name, the father's in -ab" }, { w: 3, p: 'given =father+ab job', note: 'with the job' }],
  kin: { father: 'given' } });

/* ---------- 22. The Khaayken (the Yetis) ---------- */
KNAMES.def({ id: 'khaayken', typed: { 'ŋ': 'ng' }, tongue: 'Khaayken', peoples: ['khaayken'], gendered: false,
  harmony: { back: 'aouï', front: 'eöüi' },
  lists: {
    word: KNAMES.gen('khaayken', 'word', [['Khaay', 'high'], ['Qoold', 'cold'], ['Aays', 'ice'], ['Ïstaar', 'star'], ['Ïsnoo', 'snow'], ['Ïstoon', 'stone'], ['Ïskaay', 'sky'],
      ['Lheek', 'lake'], ['Paayar', 'fire'], ['Boor', 'war'], ['Suŋ', 'sun'], ['Goold', 'gold'], ['Beer', 'bear'], ['Ruut', 'root'],
      ['Pïroos', 'frost'], ['Muuŋ', 'moon'], ['Biiŋ', 'wind'], ['Khoold', 'hold']]),
    clan: [['Beer', 'the Bear (clan)'], ['Qaribuu', 'the Caribou (clan)'], ['Lheek', 'the Lake (clan)'], ['Ïstoon', 'the Stone (clan)'], ['Paayar', 'the Fire (clan)']],
    of: [['ken', 'of: -ken after every vowel, outside the harmony']],
    chief: [['Khaay Chiip', 'High Chief']]
  },
  patterns: [
    { w: 5, p: 'word -word:lower clan +of', note: 'two words, and the clan with -ken' },
    { w: 2, p: 'word clan +of', note: 'one word and the clan' },
    { w: 1, rank: 'chief', p: 'chief word clan +of', note: 'the High Chief' }
  ] });

/* ---------- 23. The Talovolci (the Cloud Giants), and the Vrivolci ---------- */
KNAMES.def({ id: 'talovolci', typed: { 'đ': 'th' }, tongue: 'Talovolci', peoples: ['talovolci'], givenSlot: 'end',
  lists: {
    pre: KNAMES.gen('talovolci', 'pre', [['Ver', 'over, great'], ['Ix', 'high'], ['Clod', 'cloud'], ['Starr', 'star'], ['Vir', 'fire'], ['Uar', 'war'], ['Lixt', 'light'],
      ['Nixt', 'night'], ['Stan', 'stone'], ['Spirl', 'spiral'], ['Tal', 'tall']]),
    mid: [['oclod', 'cloud'], ['ostarr', 'star'], ['ostan', 'stone'], ['ouar', 'war'], ['ospirl', 'spiral'], ['olixt', 'light'], ['ovir', 'fire']],
    end: [['orix', 'king (from right): a man', 'm'], ['os', '-os, one', 'm'], ['ovolcos', 'folk', 'm'], ['a', '-a: a woman', 'f'], ['orixa', 'queen', 'f'], ['ina', '-ina: a woman', 'f']],
    father: KNAMES.gen('talovolci', 'father', [['Clodorix', 'cloud-king'], ['Starros', 'star'], ['Lixtorix', 'light-king'], ['Verorix', 'great king'], ['Uaros', 'war'], ['Stanos', 'stone']]),
    sunos: [['sunos', 'son (of)', 'm'], ['doxtera', 'daughter (of) (gh > x)', 'f']]
  },
  sexed: ['sunos'],
  patterns: [
    { w: 4, p: 'pre +end', note: 'a compound and its ending (-rix, -os / -a)' },
    { w: 3, p: 'pre +mid +end sunos =father', note: "a long Gaulish compound, and the father's name (the genealogies are kept by heart)" },
    { w: 1, rank: 'vrivolci', p: 'low pre +end', note: 'a Free Giant: a Dalab low-tongue name and a Talovolci word taken up' }
  ], kin: { father: 'father' } });
KNAMES.CULTURES.talovolci.lists.low = [['Teben', 'Steven (Dalab low)'], ['Piita', 'Peter (Dalab low)'], ['Edda', 'Heather (Dalab low)'], ['Rozi', 'Rosie (Dalab low)']];

/* ---------- 24. The Eternal State: subjects (Mã-wè), the Heirs, Farside and the Yusar ---------- */
KNAMES.def({ id: 'eternian', tongue: 'Eternian (Mã-wè)', peoples: ['eternian'], givenSlot: 'given',
  lists: {
    /* worn as Latin wore to French : the stressed syllable and one after it, as a quiet -e; s + consonant > è-;
       final l > u; a final n, m, ng a nasal vowel. One or two syllables */
    fam: KNAMES.gen('eternian', 'fam', [['Wu', 'Wood'], ['Li', 'Lee'], ['Kĩ', 'King'], ['Yõ', 'Young'], ['Èmi', 'Smith (s + m > è-)'], ['Tèle', 'Taylor'], ['Brã', 'Brown'],
      ['Grĩ', 'Green'], ['Wa', 'White'], ['Hòu', 'Hall (l > u)'], ['Mò', 'Moore'], ['Pake', 'Parker'], ['Wòke', 'Walker'], ['Kate', 'Carter'], ['Bèke', 'Baker'], ['Fise', 'Fisher']]),
    given: KNAMES.gen('eternian', 'given', [['Robe', 'Robert', 'm'], ['Pite', 'Peter', 'm'], ['Ède', 'Edward', 'm'], ['Tòme', 'Thomas', 'm'], ['Dane', 'Daniel', 'm'], ['Rise', 'Richard (ch > s)', 'm'],
      ['Wiye', 'William', 'm'], ['Zòze', 'Joseph (j > z)', 'm'], ['Ètive', 'Stephen (st- > èt-)', 'm'],
      ['Marge', 'Margaret', 'f'], ['Lise', 'Elizabeth (the syllable before the stress lost)', 'f'], ['Katre', 'Catherine', 'f'], ['Hèle', 'Helen', 'f'],
      ['Mère', 'Mary', 'f'], ['Ròze', 'Rose', 'f'], ['Zõ', 'Joan', 'f'], ['Ane', 'Anne', 'f']]),
    heir: [['Lumino', 'the Luminous (the court title)']],
    heirname: [['Adrian Vance', 'an Ancient name, unworn: the Heirs speak English', 'm'], ['Celeste Okonkwo-Hale', 'an Ancient name', 'f'], ['Marcus Ilyin', 'an Ancient name', 'm'],
      ['Evelyn Strand', 'an Ancient name', 'f']],
    sev: [['sevã', 'servant: what one calls oneself before an Heir']]
  },
  sexed: ['heirname'],
  patterns: [
    { w: 6, p: 'fam given', note: 'the family name (an Ancient surname, worn) first, then the given name, each one or two syllables' },
    { w: 1, rank: 'heir', p: 'heir heirname', note: 'a True Heir: an Ancient name, unworn' }
  ] });
KNAMES.def({ id: 'farside', tongue: 'Farside', peoples: ['eternian'], givenSlot: 'given',
  typed: { 'ɓ': 'b', 'ɗ': 'd' },
  lists: {
    fam: KNAMES.gen('farside', 'fam', [['Wu', 'Wood'], ['Li', 'Lee'], ['Qĩ', 'King (k > the palatal click q)'], ['Yõ', 'Young'], ['Èmi', 'Smith'], ['Cèle', 'Taylor (t > the dental click c)'],
      ['Ɓrã', 'Brown (b drawn inward)'], ['Grĩ', 'Green'], ['Hòu', 'Hall'], ['Qace', 'Carter'], ['Wòqe', 'Walker']]),
    given: KNAMES.gen('farside', 'given', [['Robe', 'Robert', 'm'], ['Pice', 'Peter', 'm'], ['Ède', 'Edward', 'm'], ['Còme', 'Thomas', 'm'], ['Ɗane', 'Daniel (d drawn inward)', 'm'],
      ['Marge', 'Margaret', 'f'], ['Lise', 'Elizabeth', 'f'], ['Qacre', 'Catherine', 'f'], ['Hèle', 'Helen', 'f'], ['Ròze', 'Rose', 'f']])
  },
  patterns: [{ w: 1, p: 'fam given', note: "the capital's pattern, with the clicks" }] });

KNAMES.def({ id: 'yusar', tongue: 'Yusar avoidance speech', peoples: ['yusar'], gendered: false,
  /* worn down : a swapped compound wears like any word, its second half cut short; and most people go by a handle:
     an Ancient system word or nickname, swapped where it has two halves. No name holds a command word whole (go, stop, open, on...) */
  lists: {
    handle: [['Yusup', 'superuser > usersuper, worn: the name the Yusar took for themselves'], ['Opsis', 'sysop (system operator) > opsys, worn'],
      ['Wapas', 'password > wordpass, worn'], ['Walfa', 'firewall > wallfire, worn'], ['Dorbak', 'backdoor > doorback'], ['Kihot', 'hotkey > keyhot'],
      ['Fremen', 'mainframe > framemain, worn'], ['Bodki', 'keyboard > boardkey, worn'], ['Aulnai', 'night owl > owlnight, worn'], ['Ruta', 'router, worn'],
      ['Spak', 'Sparks, a nickname, worn'], ['Pach', 'Patch, a nickname'], ['Glich', 'Glitch, a nickname'], ['Nul', 'Null, a nickname'], ['Fyuz', 'Fuse, a nickname'],
      ['Wair', 'Wire, a nickname'], ['Rut', 'Root, a nickname'], ['Ziro', 'Zero, a nickname'], ['Lagi', 'Laggy, a nickname']],
    kin: KNAMES.gen('yusar', 'kin', [['Sonjak', 'Jackson > Sonjack, worn'], ['Sunrob', 'Robinson > Sonrobin, worn'], ['Ferkris', 'Christopher > Pherchristo, worn'], ['Betliz', 'Elizabeth > Bethliza, worn'],
      ['Anmer', 'Maryanne > Annemary, worn'], ['Linfran', 'Franklin > Linfrank, worn'], ['Linkar', 'Caroline > Linecaro, worn'], ['Sonar', 'Harrison > Sonharri, worn']]),
    sur: KNAMES.gen('yusar', 'sur', [['Smitblak', 'Blacksmith > Smithblack, worn'], ['Filsum', 'Summerfield > Fieldsummer, worn'], ['Wudhol', 'Hollywood > Woodholly, worn'], ['Brukhol', 'Holbrook > Brookhol'],
      ['Hilgrin', 'Greenhill > Hillgreen, worn'], ['Watbrij', 'Bridgewater > Waterbridge, worn']]),
    seg: [['of Carcosa', 'the core'], ['of Henge', 'the segment that speaks through the nose']]
  },
  patterns: [
    { w: 5, p: 'handle sur', note: 'the handle, and the family name swapped and worn' },
    { w: 3, p: 'handle', note: 'the handle alone: what everyone calls them' },
    { w: 2, p: "handle '(' +kin sur +')'", note: 'the handle, and the kin name (the swapped Ancient name) used only at home' },
    { w: 1, p: 'handle sur seg' }
  ] });

KNAMES.def({ id: 'hayrant', tongue: 'Hayrant (Utari-Kuran)', peoples: [], gendered: false,
  lists: {
    word: KNAMES.gen('hayrant', 'word', [['Sutar', 'star'], ['Hay', 'high'], ['Hom', 'home'], ['Timpar', 'timber'], ['Hueru', 'whale'], ['Kanopi', 'canopy (the lost arcology)'], ['Terenca', 'stranger'],
      ['Sip', 'ship'], ['Paip', 'five'], ['Maket', 'market'], ['San', 'sun'], ['Korut', 'gold']]),
    kuran: [['Kuran', 'clan']], clan: [['Kep', 'Kep-Kotan'], ['Cink', 'Cink-Kotan'], ['Sheritu', 'Sheritu'], ['Timpar', 'timber']]
  },
  patterns: [{ w: 5, p: 'word -word:lower clan -kuran:lower', note: 'two words and the clan (-kuran)' }, { w: 2, p: 'word clan -kuran:lower' }] });

/* ---------- 25. The northern traders: Matok ---------- */
KNAMES.def({ id: 'matok', tongue: 'Matok', peoples: [], givenSlot: 'given',
  lists: {
    given: KNAMES.gen('matok', 'given', [['Robata', 'Robert (Izani Rroberta, the trill worn)', 'm'], ['Gualata', 'Walter (Izani, the cluster broken)', 'm'], ['Viliamu', 'William (Jamṭōkku, the length worn)', 'm'],
      ['Wudu', 'Wood (capital Wu, a vowel after it)', 'm'], ['Meri', 'Mary', 'f'], ['Roza', 'Rose', 'f'], ['Liman', 'Lee (capital Li + man)', 'f'], ['Gudu', 'good', 'f']]),
    by: [['Toku', 'the Talker: a bargainer'], ['Machu', 'the Price'], ['Golda', 'Gold'], ['Pepa', 'Paper: a permit-man'], ['Roda', 'Road'], ['Raida', 'the Raider'], ['Kamandar', 'the caravan master']]
  },
  patterns: [{ w: 1, p: 'given by', note: 'a home name worn to Matok and a road name' }] });

/* ---------- 26. The Shumari: caste in every name ---------- */
KNAMES.def({ id: 'shumari', typed: { 'ṣ': 's', 'ṭ': 't', 'š': 'sh', 'ḫ': 'kh', 'ʾ': "'", 'ẓ': 'z' }, tongue: 'Shumari', peoples: [], givenSlot: 'given',
  lists: {
    house: KNAMES.gen('shumari', 'house', [['Gurudun', 'gold (house)'], ['Širubun', 'silver (house)'], ['Suṭōnun', 'stone (house)'], ['Qōrudu', 'cold (house)'], ['Wārun', 'war (house)'],
      ['Ṣunun', 'sun (house)'], ['Pāyaru', 'fire (house)'], ['Nārun', 'river (house)'], ['Ṭāru', 'tall (house)']]),
    given: KNAMES.gen('shumari', 'given', [['Robātu', 'Robert', 'm'], ['Pīṭaru', 'Peter', 'm'], ['Āšaru', 'Arthur (th > š)', 'm'], ['Šomassu', 'Thomas (geminate ss)', 'm'], ['Kennessu', 'Kenneth', 'm'],
      ['Ṣaimon', 'Simon', 'm'], ['Girēgu', 'Greg', 'm'], ['Ṣāra', 'Sarah', 'f'], ['Rūsu', 'Rose', 'f'], ['Mēri', 'Mary', 'f'], ['Kēttu', 'Kate (geminate)', 'f'], ['Gurēsu', 'Grace', 'f']]),
    su: [['-šu', 'Sword-Caste (from sir)']], ra: [['-ra', 'Hearth-Caste (from lot / folk)']], ko: [['-ko', 'Ordeal-Cadet (from kid)']], no: [['-no', 'Outlander (from none)']],
    nazari: [['Nazāru', 'a Nazari']], gedu: [['Gēdu', 'a Giant (Free Giant)']]
  },
  patterns: [
    { w: 6, p: 'house given+ra', note: 'house first, then the given name with the Hearth-Caste mark -ra' },
    { w: 4, rank: 'sword', p: 'house given+su', note: 'a Sword-Caste lord: -šu, won only through the Ordeal, by sons and daughters alike ' },
    { w: 3, rank: 'cadet', p: 'given+ko', note: 'an Ordeal-Cadet, son or daughter: no house, -ko until the Ordeal is survived' },
    { w: 1, rank: 'cadet', p: 'nazari+ko given', note: 'an escaped Nazari cadet' },
    { w: 1, rank: 'sword', p: 'gedu+su given', note: 'a Free Giant of the Sword-Caste (Gēdu-šu)' },
    { w: 1, rank: 'outsider', p: 'given+no', note: 'an Outlander: -no' }
  ] });

/* ---------- 27. The Painted Men: Payntja-Tuka ---------- */
KNAMES.def({ id: 'paintedmen', typed: { 'x̱': 'xh' }, /* the uvular x: the owner, 2026-12-05 */ tongue: 'Payntja-Tuka', peoples: ['painted_men'], gendered: false,
  lists: {
    word: KNAMES.gen('paintedmen', 'word', [['Tjarra', 'star'], ['Payarra', 'fire'], ['Kurlta', 'gold'], ['Tjũna', 'stone'], ['Warra', 'war'], ['Rrita', 'red'], ['Yanta', 'hand'],
      ['Kulipa', 'cliff'], ['Liyka', 'lake'], ['Winta', 'wind'], ['Rrĩna', 'rain'], ['Tjun', 'sun'], ['Watjarra', 'water'], ['Pulata', 'blood'], ['Tuka', 'talk']]),
    hold: [['Rrita-Kulipa-ngka', 'at Red Cliff hold'], ['Tjarlta-Liyka-ngka', 'at Salt Lake'], ['Tjũna-Rringka-ngka', 'at the Stone Ring']]
  },
  patterns: [{ w: 4, p: 'word -word:lower hold', note: 'two words joined, as the holds are, and the hold in -ngka, at' },
    { w: 2, p: 'word hold' }] });

/* ---------- 28. The Kimr: names as deeds (lore/kimr-tongue.md section 5) ---------- */
KNAMES.def({ id: 'kimr', typed: { 'ʼ': "'" }, tongue: 'Kimr tog', peoples: ['kimr'], gendered: false,
  mutate: { p: 'b', t: 'd', k: 'g', b: 'f', d: 'dd', g: '', m: 'f', ll: 'l', rh: 'r', s: 'h', V: 'h' },
  lists: {
    small: KNAMES.gen('kimr', 'small', [['Krag', 'crag'], ['Darg', 'dark'], ['Sdorm', 'storm'], ['Llint', 'flint'], ['Ffern', 'fern'], ['Byrn', 'burn'], ['Kol', 'coal'],
      ['Ros', 'rose'], ['Wynd', 'wind'], ['Ais', 'ice'], ['Grim', 'grim'], ['Bold', 'bold'], ['Hyrd', 'herd'], ['Sdil', 'still']]),
    beast: [['Twsgr', 'tusker: toughness'], ['Semr', 'sabre-tooth: ferocity'], ['Dair', 'dire wolf: loyalty'], ['Elg', 'elk: swiftness'], ['Mamth', 'mammoth: endurance'],
      ['Rhainw', 'woolly rhino: the charge'], ['Lloth', 'ground sloth: patience'], ['Glib', 'glyptodont: guarding'], ['Ber', 'bear: boldness'], ['bwl', "bull: a bull's strength"]],
    llan: [['Llan', 'clan']], clan: [['Elg', 'the Elk'], ['Krag', 'Krag (a founding hero)'], ['Lloth', 'the Sloth'], ['Dair', 'the Wolf'], ['Mamth', 'the Mammoth']],
    hirw: [['Hirw', 'hero: the dead, carried']], king: [['Awrog', 'the Aurochs: kingship']]
  },
  patterns: [
    { w: 2, p: 'small llan clan', note: 'a child: the small name and the clan' },
    { w: 2, p: 'small beast:mutate llan clan', note: 'one taken name, in the taking mutation' },
    { w: 3, p: 'small ~beast:mutate llan clan', note: 'one taken name, alliterating with the small name where a deed allows' },
    { w: 1, p: 'small beast:mutate beast:mutate llan clan', note: 'two deeds' },
    { w: 2, p: 'small ~beast:mutate ~beast:mutate llan clan', note: 'two deeds, alliterating where they can (Darg Dwsgr Ddair)' },
    { w: 1, rank: 'king', p: 'small king:mutate beast:mutate', note: 'a war-king: the Aurochs taken (Hawrog)' },
    { w: 1, rank: 'hero', p: 'hirw small ~beast:mutate ~beast:mutate', note: 'a dead hero: Hirw before the name, every taken name kept' }
  ] });
