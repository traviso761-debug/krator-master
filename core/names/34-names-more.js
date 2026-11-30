/* ==================== core/names 34: the Orders, the nameless, the unwritten tongues, the monsters (plain data, [G data]; a DEMO) ==================== */
/* The owner's answers of 2026-11-30 to PROPOSAL-NAMES.md questions 10-13. The unwritten tongues here are THIN and flagged: a few proposed
   rules each, to be redone when the tongue is written. */

/* ---------- Xanadu's colour Orders: names in religion from the Order's colour and teaching, in Xanadui ----------
   A part may carry a fourth field (its Order), which the @word token says. The History Monks are in 20-names-cultures.js (historians). */
KNAMES.def({ id: 'orders', tongue: 'Xanadui (the colour Orders)', peoples: ['xanadu'], givenSlot: 'bro',
  typed: { d: 'dh', 'ṭ': 't', 'ḍ': 'd', 'ś': 'sh' },
  lists: {
    bro: [['Barādar', 'brother (br- broken, th > d)', 'm'], ['Sisaṭar', 'sister (st broken)', 'f']],
    word: KNAMES.gen('orders', 'word', [
      ['Ḍarīm', 'dream', '', ['of the Azure Dream', 'the Order of sleep and water']], ['Salīp', 'sleep', '', ['of the Azure Dream', 'the Order of sleep and water']],
      ['Wew', 'wave (v > w)', '', ['of the Azure Dream', 'the Order of sleep and water']], ['Ṭāiḍ', 'tide', '', ['of the Azure Dream', 'the Order of sleep and water']],
      ['Saṭorm', 'storm', '', ['of the Violet Storm', 'the martial Order']], ['Thanḍar', 'thunder', '', ['of the Violet Storm', 'the martial Order']],
      ['Balēḍ', 'blade', '', ['of the Violet Storm', 'the martial Order']], ['Xel', 'hail (h > x)', '', ['of the Violet Storm', 'the martial Order']],
      ['Thoṭ', 'thought', '', ['of the Viridian Thought', 'the Order of the tea and the mind']], ['Līph', 'leaf (f > ph)', '', ['of the Viridian Thought', 'the Order of the tea and the mind']],
      ['Rūṭ', 'root', '', ['of the Viridian Thought', 'the Order of the tea and the mind']], ['Ṭī', 'tea', '', ['of the Viridian Thought', 'the Order of the tea and the mind']],
      ['Lilī', 'lily', '', ['of the White Lily', 'the Order of mercy']], ['Sanō', 'snow (sn- broken)', '', ['of the White Lily', 'the Order of mercy']],
      ['Marsī', 'mercy', '', ['of the White Lily', 'the Order of mercy']], ['Pīs', 'peace', '', ['of the White Lily', 'the Order of mercy']],
      ['Āi', 'eye', '', ['of the Flashing Eye', 'the Order of seeing']], ['Phalaś', 'flash (fl- broken, f > ph)', '', ['of the Flashing Eye', 'the Order of seeing']],
      ['Lāiṭ', 'light', '', ['of the Flashing Eye', 'the Order of seeing']], ['Galās', 'glass', '', ['of the Flashing Eye', 'the Order of seeing']],
      ['Phāyar', 'fire', '', ['of the Beacon', 'the Order of the signal fires']], ['Phalem', 'flame', '', ['of the Beacon', 'the Order of the signal fires']],
      ['Bīkã', 'beacon (the final n a nasal)', '', ['of the Beacon', 'the Order of the signal fires']], ['Lamp', 'lamp', '', ['of the Beacon', 'the Order of the signal fires']],
      ['Opāl', 'opal', '', ['of the Iridescent', 'the Order of colour']], ['Pirijam', 'prism (pr- broken, z > j)', '', ['of the Iridescent', 'the Order of colour']],
      ['Rẽbo', 'rainbow', '', ['of the Iridescent', 'the Order of colour']], ['Phethar', 'feather', '', ['of the Iridescent', 'the Order of colour']]])
  },
  patterns: [{ w: 1, p: "bro word +',' @word", note: "brother or sister, a name in religion from the Order's colour and teaching, and the Order" }] });

/* ---------- The Lizardmen: one name per mind, kept across its bodies ----------
   The name is a thought-sign, never spoken; a label renders its gloss in the viewer's tongue (English here). The caste is a time of day
   (the owner, 2026-11-30); the sim counts the bodies, and a rebirth only raises the count. */
KNAMES.def({ id: 'lizardmen', tongue: 'thought-signs (rendered)', peoples: ['lizardmen'], gendered: false,
  lists: {
    sign: [['Still-Water', 'a thought-sign'], ['Coiled-Root', 'a thought-sign'], ['Slow-Ember', 'a thought-sign'], ['Inward-Spiral', 'a thought-sign, as their script reads'],
      ['Warm-Stone', 'a thought-sign'], ['First-Shed', 'a thought-sign'], ['Long-Hiss', 'a thought-sign'], ['Cold-Sun', 'a thought-sign'], ['Ash-Scale', 'a thought-sign'],
      ['Turning-Egg', 'a thought-sign'], ['Deep-Basking', 'a thought-sign']],
    caste: [['Dawn caste', 'the Tenders, of the hatchlings'], ['Morning caste', 'the Makers'], ['High-Noon caste', 'the Line warriors'],
      ['Low-Sun caste', 'the Drovers'], ['Dusk caste', 'the Interpreters, between minds'], ['Midnight caste', 'the Bulwarks, the wall at the darkest hour']],
    body: [['second body', 'reborn once'], ['third body', 'reborn twice'], ['fourth body', ''], ['fifth body', ''], ['seventh body', ''], ['eleventh body', 'an old mind']]
  },
  patterns: [{ w: 1, p: "sign +',' caste +',' body", note: "the mind's name, its caste (a time of day), and the body it wears now" }] });

/* ---------- The Screamers, the Hush-Kin, the Sasquatch: no spoken names ---------- */
KNAMES.def({ id: 'screamers', tongue: '(no speech)', peoples: ['screamers'], gendered: false,
  lists: {
    old: [['Gualtar Ismita', 'the captive\'s old name (Izani), which others still use'], ['Ḥarī ṣan Awin', 'the old name (Dasrī)'], ['Uan Eeron', 'the old name (Tungang)'],
      ['Kassandra', 'the old name (Yonni)'], ['Pitr Valtrsn', 'the old name (Republic)'], ['Ix Mēri', 'the old name (Jimjam)']],
    brood: [['of the Howl-Culm brood', 'a brood (canon)'], ['of the Rust-Skull brood', 'a brood (canon)'], ['of the Scald-Mist brood', 'a brood (canon)']]
  },
  patterns: [{ w: 1, p: 'old brood', note: "the captive's old name, which others still use, and the brood that took them" }] });
KNAMES.def({ id: 'hushkin', tongue: 'Handspeak (sign names, glossed)', peoples: ['hush_kin'], gendered: false,
  lists: {
    sign: [['Taps-Twice', 'a sign name: two taps of the fingers'], ['Thumb-Over-Heart', 'a sign name'], ['Bell-Under-Hand', 'a sign name: the 440 bell'],
      ['Two-Rising', 'a sign name: two fingers lifted'], ['Quiet-Palm', 'a sign name'], ['Fist-Opens', 'a sign name'], ['Brushes-Brow', 'a sign name']],
    ex: [['(Sutiru-Kuran)', 'the Still-Clan: what the Utari-Kuran call them (canon)']]
  },
  patterns: [{ w: 3, p: 'sign', note: 'a sign name, glossed in the viewer\'s tongue' }, { w: 1, p: 'sign ex' }] });
KNAMES.def({ id: 'sasquatch', tongue: "(no speech: the neighbours' names)", peoples: ['sasquatch'], gendered: false,
  lists: {
    by: [['Ïsnoo-Beer', 'snow-bear: what the Khaayken call one'], ['Owd Shaggy', 'old shaggy: what the Fellgangs call one'], ['Grey-Back', 'what traders at the Silent Moot call one'],
      ['Quartz-Hand', 'for the quartz tallies it brings to the Moot'], ['Long-Stride', ''], ['Biiŋ-Beer', 'wind-bear (Khaayken)']]
  },
  patterns: [{ w: 1, p: 'by', note: 'what the neighbours call it' }] });

/* ---------- Thin, flagged: tongues not yet written (the owner, 2026-11-30: name them from a few rules now, redo them later) ---------- */
/* Drum and Torus, the Vinvolk and the Rinkvolk: proposed from the two canon names (wind > vin, ring > rink, folk > volk): w, f > v; a final
   voiced consonant unvoiced (ng > nk, d > t); th > d. German-shaped. */
KNAMES.def({ id: 'drumtorus', tongue: 'Vinvolk / Rinkvolk (THIN)', peoples: ['voth_arcologies'], givenSlot: 'given',
  lists: {
    given: KNAMES.gen('drumtorus', 'given', [['Valter', 'Walter (w > v)', 'm'], ['Vredrik', 'Frederick (f > v)', 'm'], ['Edvart', 'Edward (final d > t)', 'm'], ['Robbert', 'Robert', 'm'], ['Hennrik', 'Henry', 'm'],
      ['Margret', 'Margaret', 'f'], ['Gert', 'Gertrude, the final d unvoiced', 'f'], ['Vreda', 'Freda', 'f'], ['Hilda', 'Hilda', 'f'], ['Vendi', 'Wendy', 'f']]),
    house: [['Rinkmann', 'ring-man: a house of the Torus'], ['Tendermann', 'tender-man: a house of the Tenders (canon niche)'], ['Vintmann', 'wind-man'], ['Dekmann', 'deck-man: a house of the Drum']],
    volk: [['of the Vinvolk', 'of Drum (canon)'], ['of the Rinkvolk', 'of Torus (canon)']]
  },
  patterns: [{ w: 1, p: 'given house volk', note: 'given name, house, and the people (thin rules)' }] });
/* Tiguantin (the Guari highlanders): proposed Quechua-shaped: b d g > p t k; e, o > i, u; f > p; v > w; th > t; clusters broken */
KNAMES.def({ id: 'tiguantin', tongue: 'Tiguantin (THIN)', peoples: ['tiguantin'], givenSlot: 'given',
  lists: {
    given: KNAMES.gen('tiguantin', 'given', [['Pitir', 'Peter (e > i)', 'm'], ['Rupirtu', 'Robert (b > p, o > u)', 'm'], ['Tawit', 'David (d > t, v > w)', 'm'], ['Inri', 'Henry', 'm'], ['Pirank', 'Frank (f > p, fr- broken)', 'm'],
      ['Mari', 'Mary', 'f'], ['Rusa', 'Rose (o > u)', 'f'], ['Kilara', 'Clara (cl- broken)', 'f'], ['Puli', 'Polly', 'f'], ['Kiti', 'Kate', 'f']]),
    place: [['of Qoripata', 'a highland place (proposal)'], ['of Umapampa', 'a highland place (proposal)'], ['of Kallpamarca', 'a highland place (proposal)'], ['of Chakipunku', 'a highland place (proposal)']]
  },
  patterns: [{ w: 1, p: 'given place', note: 'given name and the home (thin rules)' }] });
/* The Timpar-Kuran (the Veiled Mountains): Hayrant's chain with the mountain ejective k', and the crest titles their houses feud over */
KNAMES.def({ id: 'timpar', tongue: 'Timpar-Kuran (THIN)', peoples: ['timpar_kuran'], gendered: false,
  lists: {
    word: KNAMES.gen('timpar', 'word', [['Sutar', 'star'], ['Hay', 'high'], ['Timpar', 'timber'], ["K'anopi", 'canopy (canon, the mountain k\')'], ["K'orut", 'gold'], ['Terenca', 'stranger'], ['Sip', 'ship'], ['Repen', 'raven']]),
    house: [["of the Timpar-K'uran", 'the timber-clans (canon)'], ["of Sida-K'uran", 'the cedar clan'], ["of Repen-K'uran", 'the raven clan']],
    crest: [["holder of the Repen-K'urest", 'the Raven Crest (crest > k\'urest, the cluster broken)'], ["holder of the Pea-K'urest", 'the Bear Crest (b > p)'],
      ["holder of the Hueru-K'urest", 'the Whale Crest'], ["holder of the Urup-K'urest", 'the Wolf Crest']]
  },
  patterns: [{ w: 4, p: 'word -word:lower house', note: 'two words and the house (thin rules)' },
    { w: 1, rank: 'noble', p: 'word house crest', note: 'a house head: the crest title the houses feud over' }] });
/* The Nazari (Nazar is a ruin; its people are slaves, escapees and freedmen): Old Nazari as the Shumari page's cognate table has it,
   emphatics, th > š, f v > p b, a final -u */
KNAMES.def({ id: 'nazari', tongue: 'Old Nazari (THIN)', peoples: ['captives_and_arena'], givenSlot: 'given',
  typed: { 'ṣ': 's', 'ṭ': 't', 'š': 'sh' },
  lists: {
    given: KNAMES.gen('nazari', 'given', [['Pīṭaru', 'Peter', 'm'], ['Rubartu', 'Robert', 'm'], ['Dābidu', 'David (v > b, + u)', 'm'], ['Ṭūmasu', 'Thomas', 'm'],
      ['Ṣāra', 'Sarah', 'f'], ['Ṣūsanu', 'Susan', 'f'], ['Rūšu', 'Ruth (th > š)', 'f'], ['Kēṭu', 'Kate', 'f']]),
    naz: [['Nazāru', 'a Nazari (canon)']]
  },
  patterns: [{ w: 1, p: 'given naz', note: 'a worn Ancient name and Nazāru (thin rules)' }] });

/* ---------- Monsters and revenants: a title; the revenant Heirs and the liches keep their old Ancient name under it ---------- */
KNAMES.def({ id: 'monsters', tongue: '(titles)', peoples: ['ancients_valley', 'valley_mutants', 'cyber_liches', 'cyberliches', 'extraplanar'], gendered: false,
  lists: {
    title: [['a Spliced Harvester', 'what it is'], ['a Crusher-Thrall', 'what it is'], ['a Vat-Brute', 'what it is'], ['a Spore-Husk', 'what it is'],
      ['an Astral Archon', 'what it is'], ['a Smoke-Plume Revenant', 'what it is'], ['an Accretion-Ring Djinn', 'what it is'], ['the Seven-Mask Chorus', 'what it is']],
    lich: [['the Voltaic Arc-Lich', 'a lich'], ['the Pharaonic Reliquary-Lich', 'a lich'], ['the Alchemical Rebreather-Lich', 'a lich'], ['the Revenant Heir', 'a dead Heir walking']],
    once: [['once', '']],
    old: [['Marcus Ilyin', 'the Ancient name it bore'], ['Celeste Okonkwo-Hale', 'the Ancient name it bore'], ['Adrian Vance', 'the Ancient name it bore'], ['Evelyn Strand', 'the Ancient name it bore']]
  },
  patterns: [{ w: 3, p: 'title', note: 'a title from what it is' },
    { w: 1, rank: 'revenant', p: "lich +',' once old", note: 'a lich or a revenant Heir keeps its old name under the title' }] });
