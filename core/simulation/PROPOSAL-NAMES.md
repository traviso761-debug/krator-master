# Names for the sim's people: a proposal (2026-11-29)

The owner: *"build a list of names and naming rules for the sim npcs, respecting the tongues of krator page and culture lore to
derive names from the rules of each language and its particular culture. ... write a proposal and demo me a few names from each
culture before we expand the lists."*

This is that proposal, with a demo. Nothing is wired into the sim, the crowds or any page. The demo generator is in
`tools/names/people/`, and its samples are in section 6 and in `core/simulation/NAMES-SAMPLES.md` (`node tools/names/people/demo.js write`
redraws both). **Every rule below marked *proposed* is mine, not lore, and waits on the owner.** The questions are in section 7.

**Revised 2026-11-30**: on the owner's answers to all twenty-one questions in section 7 (marked **settled** below), and before that on the owner's first notes: Jimjam a hair more Maya; the Eternian subjects' speech less worn (Latin to French, one or two
syllables); the Fellgangs' raiders with Kimr loans; the Yusar worn down and named by handles; the Rian dynasties, Külaneva and its Rian
mixed tongue, the Spear-Queens and the Mōlü-che scoped (section 3.5); a typing rule, special letters as digraphs and every mark ignored in
search (section 4.5). The rivers wait until the tongues are settled.

Sources: `lore/tongues-of-krator.html` (the sound changes, grammar and "names on the record" of 21 tongues), `lore/kimr-tongue.md`,
`LORE.md` section 6, `core/region/CROOK-RIA-SCOPE.md` section 4 (the Crook and Ria tongues), the kit lexicons and the existing name tools
(`tools/names/izani.py`, `sikau.py`, `crook_ria.py`; `core/hamlet/16-` and `18-hamlet-names.js`; `settlements/fleetborn-cove/src/41-fcove-names.js`).

---

## 1. The idea in one paragraph

Every tongue of the crater is English worn down, so **every personal name is an English name or an English word, worn by that
tongue's own sound changes**, the way the lore's few named people already are: *Edguarda* is Edward in Izani, *Gualtar* is Walter,
*Vinzenda IX* Vincent; *Mav* is Maeve; the Hykkousoi Archon *Jathroklēs* is Jethro with a learned *-klēs*; *Rishtowar VII* of Xanadu
is an English name too, though which is open. The names come from **two stocks**, and each culture takes from one or both:

- **The Ancients' given names** (Edward, Rose, Peter), worn by the tongue's rules. These are for the peoples who kept letters, an empire, or a record:
  Iziz, the Republic, the Hykkousoi, Xanadu, Yuni, Dalab, the Dasrī and Tabist, Jimjam, the Tungangs, the Shumari, the Eternians (subjects and Heirs),
  and the commoners of Voth and the Beast Riders' camps.
- **Words of the tongue** (claw, star, the Throne), put together by the tongue's own grammar. These are for the peoples who name by what a person is
  or did: the Kimr (deeds, in the taking mutation), Voth's warriors and houses (two roots, as *Tzintzun*), the Beast Riders' riders (two words, like their tribes), the Borunsa (Turkic word-names),
  the Islanders, the Khaayken, the Talovolci (Gaulish compounds), the Zeijani (Akkadian sentence names), the Painted Men, the Mōlü-che,
  Korona's Hum, and Xanadu's second name.

**The structure around the given name comes from the culture**: house, clan, patronym, caste, birth-day, loj number, title. Where the
lore says how a people is organised, its names follow that; where it says nothing, I have proposed a structure from the tongue's
grammar (its word for *son*, its genitive, its harmony) and marked it.

## 2. Every culture, its tongue and its people

The sim's actors carry a `culture` (SCHEMA.md, `actors.json`) and factions a `culture` (`factions.json`); the crowd builder draws by people
(`core/charactermodels/data/peoples.json`, 52 peoples). The naming culture is a third key, because one people can name two ways (Dalab's
priests and peasants) and two peoples can name one way (Yuni and the Geomancers). **Rules** says how sure the tongue's rules are: *page*
(a tab on the tongues page), *kimr* (`lore/kimr-tongue.md`), *scoped* (the owner's brief of 2026-11-30, the rules proposed here, section 3.5),
*thin* (a line in CROOK-RIA-SCOPE.md or a kit lexicon), *none*.

| Naming culture (demo id) | People (`peoples.json` id) | Tongue | Rules | Given names from | Around them |
|---|---|---|---|---|---|
| `izani` | `izani` (and the Talei of Talia, the veterans' colonies) | Izani | page | Ancient names | trade, home town; houses (Duxun, Marxal); da- epithets; freedmen *-ani* |
| `dilihan` | `izani` (Dilihan) | old Izani + Jimjam's Count | page | Ancient names | trade, and the birth-day |
| `republic` | `iron_republic` | Hajlandsk + Izani layer | page | Ancient names | *-sn* / *-dotr* patronym; Legion-cant byname; officer families keep Izani names |
| `freeclans` | `rustic_clansmen` | Hajlandsk (no Izani layer) | page | Ancient names + clan words | patronym and *Čin X* clan (the nine are canon); *Brøkn-Čin* for outlaws |
| `chichani` | `chichani`, `voth_arcologies` (in part) | Vothic | page | both: Ancient names (commoners), two roots (warriors, houses) | *dha X* clan; houses: *tzin / dotrh* + father + seat in *-tzan*; slaves *hlev* |
| `riders` | `beast_riders` | Tł'aai (Council) | page | both: Ancient names (camps), two words (riders) | the tribe with *-in / -ün*; the royal line Izani names, *Maabin* |
| `hykkousoi` | `hykkousoi` | Hykkousik | page | Ancient names; the learned register keeps *j* | the father in *-is*; the deme of the city; *-klēs* |
| `islanders`, `islanders_w` | `islanders`, `ring_sea_mariners` (in part) | Sikau (east), Hikau (west) | page | words; a grandparent's name passed down | *o* (belonging) + father or home island |
| `xanadu` | `xanadu`, `xanadu_expats` (in part) | Xanadui | page | two names: an Ancient name and a word | no surname; *Sar-*; family names only for the Sultan's line and merchant houses |
| `yuni` | `yuni`, `geomancers` | Yuni speech | page | Ancient names, clipped *-o / -i* | a clipped Ancient surname; oligarchs keep their office-door families |
| `historians` | `historians` | the Historians' English | page | names in religion: Ancient chroniclers and near and far eastern sages | *Brother / Sister*, the house |
| `dalab` | `dalabites`, `giants` | high and low tongue | page | priests: a lab title + a given name; others: Ancient names, creole | *Da-* + trade; Giants by batch |
| `zeijani` | (none yet) | Zeijani | page | words: sentence names | *ṣinim / dāṭarum* + father |
| `ashnomads` | (none yet) | ash nomad (Andarū) | page | the same, softened | *sini / dātaru* + father |
| `dasri` | `dasri`, `catch_twins_caravaneers`, `northern_pass_caravaneers` (?) | Dasrī | page | Ancient names | *ṣan / dawṭar* + father; a laqab in *al-* |
| `tabist` | `tabisti` | Tabist | page | Ancient names, gender-wrapped | *aṣan / tadawṭt* + father; home |
| `borunsa` | (Scyvoi: none yet) | Boruntun | page | words | the clan's brand with *-nı / -ni*; *Kin*, *Şif* |
| `jimjam` | `jimjam` | Jamṭōkku (+ a Maya layer) | page | Ancient names, after *Ix* / *Ah* | the birth-day: Thirteen number + Week name; lords a calendar name |
| `hum` | (Korona's tepui tribes: none yet) | Hām | page | Hum syllables | none known: home names not on record |
| `coyote` | `coyote_men` | Hām (Coyote nations) | page | Hum syllables | the nation, *-Hau* |
| `tungang` | `tungang` | Tungang | page | Ancient names | a Northern family name; the loj away from home |
| `fellgang` | `fellgangs` | Fell speech; the Travellers' cant; Kimr loans | page | Ancient names, worn further; Kimr small names | *o' father's*; the family by its work; Travellers' families backwards; raiders' Kimr taken names, *Awrog* |
| `glaziers` | `glaziers` | Glazier speech | page | Tungang names said Xanadui | father in *-ab*; the job |
| `khaayken` | `khaayken` | Khaayken | page | words | the clan with *-ken*; *Khaay Chiip* |
| `talovolci` | `talovolci`, `free_giants` | Talovolci | page | words: Gaulish compounds | *-orix / -os* (men), *-a / -orixa* (women); *sunos / doxtera* + father |
| `eternian` | `eternian` | Mã-wè; the Heirs' English | page | subjects: Ancient names worn as Latin to French; Heirs: Ancient names whole | family name first; *Lumino* |
| `farside` | `eternian` (Farside) | Farside | page | the same, with clicks | |
| `yusar` | `yusar` | Yusar avoidance speech | page | handles and nicknames, swapped and worn | a family name swapped and worn; a kin name at home |
| `hayrant` | `hayrant`, `timpar_kuran` (?) | Utari-Kuran (Hayrant) | page | words | the clan in *-kuran* |
| `matok` | `bandits` (dam basins), traders | Matok | page | home names worn to Matok | a road name |
| `shumari` | (none yet) | Shumari | page | Ancient names | house first; **caste on every name**: *-šu*, *-ra*, *-ko*, *-no* |
| `paintedmen` | `painted_men` | Payntja-Tuka | page | words | the hold in *-ngka* |
| `kimr` | `kimr` | Kimr tog | kimr | small names (words) | taken names in the mutation; *Llan X*; *Hirw* for the dead |
| (existing) | `cflit_qbon`, `shore_kin`, `hueru_kuran` | Fleet-born clicks; Shore-kin creole; Hueru-Kuran | thin, with a generator | | `tools/names/crook_ria.py`, `41-fcove-names.js`: kept as they are |
| `lowria`, `highria` | (Ria: none yet) | Rīwa-Tōka, Līwa-Tōga | scoped | Ancient names, cognate across the two | the mother's clan, one set named in both; *Mīko* / *Wīko* |
| `kulaneva` | (Arc Head, the zealous Ikki: none yet) | Külaneva-keel | scoped | Ancient names worn Finnic; virtue names (Ikki) | a farmstead house in *-la / -lä* |
| `sumitoka` | (Mo-Veche, the Skeleton Ikki: none yet) | Sumi-Tōka (Low-Ria / Külaneva, name proposed) | scoped | Külaneva names said Rian, and Rian names | the house; the mother's Rian clan |
| `moluche` | (none yet) | Mōlu-Dungu; the ground-thump | scoped | words: quality + the father's lineage element; Rian names for vault keepers | a thump ground-name; *Lōdü* |
| `yonni` | `yonni` | Yonni-Zāg | scoped | Ancient names: twins share a root (*-a / -ē*) | an epic byname or the brand; men *-sōnna* after the mother; the Lone-Born |
| `dzagh` | (none yet) | Vardzi-Ena | thin | Ancient names | the house in *-tsoni* (*proposed*) |
| `frogmen` | `frogmen` | croak-roots | thin | croak-roots | none |
| `lizardmen` | `lizardmen` | thought-signs (rendered) | settled | one name per mind, kept across bodies | the caste as a time of day; the body count |
| `screamers` | `screamers` | (no speech) | settled | the captive's old name | the brood |
| `hushkin` | `hush_kin` | Handspeak | settled | a sign name, glossed | *Sutiru-Kuran* (exonym) |
| `sasquatch` | `sasquatch` | (no speech) | settled | the neighbours' names for them | |
| `orders` | `xanadu` (the colour Orders) | Xanadui | settled | names in religion from the Order's colour and teaching | *Barādar / Sisaṭar*, the Order |
| `tiguantin` | `tiguantin` | Tiguantin | THIN | Ancient names, Quechua-shaped | the home place |
| `drumtorus` | `voth_arcologies` | Vinvolk / Rinkvolk | THIN | Ancient names, German-shaped | a house in *-mann*; the people |
| `timpar` | `timpar_kuran` | Timpar-Kuran | THIN | words, with the mountain *k'* | the house; a crest title for house heads |
| `nazari` | `captives_and_arena` (Nazari) | Old Nazari | THIN | Ancient names, worn | *Nazāru* |
| by home culture | `captives_and_arena`, `hazmat_and_trades`, `ring_sea_mariners`, `bandits`, `xanadu_expats`, `northern_pass_caravaneers` | | | | cross-cutting: each person named by the culture they were born to (section 3.7) |
| `monsters` | `ancients_valley`, `valley_mutants`, `cyber_liches`, `cyberliches`, `extraplanar` | (titles) | settled | a title from what it is | liches and revenant Heirs keep their old Ancient name under it |

## 3. The rules, culture by culture

Each block gives what the tongue does that a name uses, and how a name is put together. Forms in *italics* are the tongues page's
own or the lore's; the rest are derived by the page's rules and glossed in the samples.

### 3.1 The peoples of the old Empire and its heirs

**Iziz (Izani).** English opened out, Romance-sounding: *h* lost, *w > gu*, *th > t / d*, *-ng > ñ*, *s* + consonant *> is-*, a final stop or
cluster takes *-a*, *-er > -ar*, initial *r* trilled (*rr*), *uh > o*, voicing between vowels. Canon names prove the rule runs on given
names: *Edguarda* (Edward), *Gualtar* (Walter), *Vinzenda* (Vincent). The final *-a* is not feminine (Edguarda is a man); the English name
carries the sex. **Structure:** a commoner is given name and trade (*Gualtar Ismita*, Walter Smith) or given name and town (*de Talia*); a
house is given name and house (*Edguarda Marxal*; houses are English phrases worn to one word, as *Duxun* is "duke's son", which `izani.py
houses` already makes); the chronicles add a *da-* epithet (*Gualtar Dafal*, "the Fallen"); rulers take regnal numbers (*Vinzenda IX*).
Descent is noted through the mother (Edguarda "a Duxun by his mother"). **Freedmen** (Hook's freed Nazarites and Wingmen) take their
patron's house with the people-suffix *-ani*, "of", as Roman freedmen took the patron's name (*proposed*). **Outsiders** keep their own
names, said in Izani sounds.

**The Iron Republic (Hajlandsk, with the Izani officer layer).** English gone Norse and Slavic: *w > v*, *th > t / d*, short *e > je*, *k > č*
before *i e*, unstressed vowels lost (syllabic *r*), final *b d g > p t k*. **Structure (*proposed*):** a Norse patronym from English *son*
and *daughter* worn by the same rules, *-sn* and *-dotr* (*Pitr Valtrsn*, *Katrn Robrtdotr*), fitting a state where service, not birth,
makes a citizen. Veterans carry a **Legion-cant byname**, the cant's apostrophe join (*Jern'knekt*, the twenty-year veteran). The officer
families descended from the Mutiny's Izani officers keep Izani given names and houses (*Gualtar Marxal*): the doublet system (highland
word for the village, Izani word for the Hall) applied to names.

**The Free Clans of Ardent.** Hajlandsk without the Izani layer. The nine clans are canon, each *Čin X* ("kin of"): a person is given
name, patronym and clan (*Čevn Robrtsn Čin Bjelsmidt*). An outlawed band that "turns the disc" is *Brøkn-Čin*, and its members drop the
clan from their names. Men and women alike pass the two foreign seasons (canon), so both carry the clan name the same way.

**Talia, Shell, Nusidi.** Izani names. **Dilihan** (**settled**, the owner 2026-11-30) keeps an old-fashioned Izani (the court's dropped first vowel never reached it:
*Komandar*, where the court says *kmandar*) and dates by Jimjam's Count, so its people carry **the birth-day after the Izani name**, as Jimjam's
do: *Gualtar Botman Ṭen Manḍē* (Walter Boatman, Ten Monday). Demo id `dilihan`.

**The Beast Riders (Tł'aai).** Mongol and Apache with a Star Wars edge: *cl, cr > tł'*, *th > ł*, a final *t* ejective, *r- > ar-, er-*,
*w v f > b b p*, *h > kh*, *-n* a nasal vowel, *s* + consonant *> is-*, endings in vowel harmony. **Both stocks** (**settled**, the owner 2026-11-30): in the camps a worn
Ancient name (*Arobart'*, Robert; *Tł'aara*, Clara; *Bęndi*, Wendy); a rider or warrior takes two words, as the tribes are named (*Sąbaar*,
sun-war). Then the tribe with *-in / -ün*, "of", by harmony (*Naatbįin*, of the Nightwing). The royal line keeps Izani names, as Queen *Mav*
did: *Edguarda Maabin*, Edward of Mav's line.

### 3.2 The south-west: Voth and its neighbours

**The Chichani of Voth (Vothic).** Purépecha meets Dunmer: *s- > tz*, *st- > tzh*, *sp > ph*, *sk > kh*, *sl > hl*, *tr > ch*, *str > chh*, *sh > s*,
*ch, j > sh*, *f, w > v*, final *r > rh*, unstressed syllables lost. **Both stocks** (**settled**, the owner 2026-11-30): a commoner takes a worn Ancient name (*Tzhivan*,
Stephen; *Tzara*, Sarah; *Shudith*, Judith; *Chevorh*, Trevor), and warriors, priests and the houses take the two-root compound that the one
canon name, *Tzintzun* (son + sun), shows (*Tzunphir* sun-spear, *Khaivairh* sky-fire). The Chichani have clans (LORE 6.12: clan compounds
at Shim, a kingsmoot, an Ancestry canton of family tombs). **Structure (*proposed*):** a commoner is name and *dha* + the clan's emblem
(*Tzhivan dha Thon*); a house adds *tzin* (son of) or *dotrh* (daughter of) and the father, then the seat in *-tzan*, "realm of" (*Vlemvorh
dotrh Chhongsil Shimtzan*). Word-names carry no gender (**settled**, the owner 2026-11-30); it shows in *tzin / dotrh*. **Slaves** (Nazarites, Wingmen, Agropolitans;
*Blïtrit* thralls in `peoples.json`) are given a one-word thing-name, *hlev* (slave), and the owner's clan: *Hlip hlev dha Khul* (*proposed*).
An **outsider** is *Auhlandarh* said in full, *au'hla* as an insult. Tzintzun himself is a title the priests gave; no one else may be named
for the sun and the son together (*proposed*).

**Drum and Torus (the Vinvolk and the Rinkvolk).** Each has its own dialect, an Izani name and a Vothic one (LORE 6.12). Their dialect is not
on the tongues page; until it is, they are named from thin rules read off their canon names (section 3.6).

**The Shumari.** Akkadian and Japanese: emphatics, *th > š*, *l > r*, clusters broken by *u*, geminate stops, mimation worn to *-n*. **Caste is
grammar and therefore in every name** (canon): Sword-Caste *-šu*, Hearth-Caste *-ra*, Ordeal-Cadet *-ko*, Outlander *-no*. **Structure:** house
first, Japanese order, then the given name with its caste (*Gurudun Mēri-šu*); a cadet has no house until the Ordeal, only *-ko*
(*Robātu-ko*), and the *-ko* is struck and *-šu* given on surviving it. **The Ordeal is open to daughters as to sons, and *-šu* is won only
through it** (**settled**, the owner 2026-11-30): a daughter of a Sword-Caste house who has not passed it is *-ra*. Escaped Nazari cadets are *Nazāru-ko*, Free Giants of
the Sword-Caste *Gēdu-šu* (canon).

**Dalab.** Two tongues, two ways of naming. **The priests** speak our English and descend from the lab's staff; they are known **by a lab title
and a given name in the high tongue** (**settled**, the owner 2026-11-30): *Doctor Margaret*, *Supervisor Thomas*, *Technician Priya*, *Intern Owen*; the High Priest's
office is *Director*, and the Halls of Reformation's priests are *Geneticists*. **Everyone else** speaks the low tongue: *th > t, d*, *s* lost
before a stop, final clusters cut, *h* lost, *v > b*, *-er > -a*, the article fused as *da-*. A peasant is a low-tongue given name and *Da-* +
trade (*Piita Dasmit*, Peter the Smith; the fused article is the surname, as *Dalab* is "the lab"). **The Giants**, made in the Halls, are named
by batch and number in the low tongue (*Batch Tri-Tu*) (**settled**, the owner 2026-11-30).

**The Frogmen** (Dalab's clients): croak-roots (*Jrrm-*, *Krrm-*, `PROPOSAL-NORTH-DALAB-FROGMEN.md`) with a tail and the gloss an outsider
gives them. Thin.

### 3.3 The Ring Sea, the Throne and the north

**The Hykkousoi (Hykkousik).** English gone Greek: *ai > y*, *oa, oo > ou*, *f > ph*, *ð > v*, *sh > s*, *ch > kh*, *j > z*, *w > ou*,
geminates, *-oi* for a people. Given names are the Ancients' names worn so (*Symon*, *Zouseph*, *Khlouē*). **Structure: city and deme**
(**settled**, the owner 2026-11-30), Athenian-fashion: the name, the father's name in the genitive *-is* (*-s* after a vowel, from English *'s*), and the deme of the
city: *Zouseph Pitaris of Tour, Ys* (Joseph, Peter's, of the Tower deme of Ys). No houses. **The learned register** of the elected and the rich
**keeps *j*** (**settled**, the owner 2026-11-30), which is why the canon Archon is *Jathroklēs*: *Jōanna*, *Jouseph*; it keeps the canon *-klēs* "glory" too. The gene-lab
suffixes of the first draft are dropped.

**The Ring Sea Islanders (Sikau east, Hikau west).** English gone Polynesian: every syllable open, voiced stops gone, clusters gone; the west
turns *s > h*, *l > r*. `tools/names/sikau.py` already wears English roots to Sikau for the hamlets; the demo's words are its output.
**Structure:** a given name is one or two words (*Pelelīfi*, pearl-reef); then *o*, the "of" of belonging (kin, island, the ship you crew;
canon grammar), and the father or the home island (*Līfi o Lei*, *Pelelīfi o Kautoa*). **Names pass down from the grandparents** (**settled**, the owner 2026-11-30), as
the ancestor shrines suggest: a child often takes a grandparent's name. **Borrowings:** the west shore lives among Hykkousoi and Zeijani and
borrows from both (canon: *akono*, *retu*); those loans may be names there too (*Retu o Rai*).

**The Zeijani of Dhelv.** Babylonian and Cappadocian: emphatics, *θ > š*, *ð > z*, *f, v > p, b*, *h > ḫ*, case endings in harmony, verb last.
**Structure (*proposed*):** Akkadian names are sentences ("Sin has given a brother"), and Zeijani has the pieces: a subject in *-um / -im*, a
past verb in *-d-*: *Šrūnum-ḫiddu*, "the Throne hid (her)". Then *ṣinim* (son, canon cognate) or *dāṭarum* (daughter) and the father.

**The ash nomads (Andarū).** The same names with the brothers' differences (canon): emphatics softened, *w > m*, the final *-m* lost
(*Māru-gēbdu sini Šrūnu*).

**The Throne's mixed towns.** Zey'danin is mostly Islander, with Chichani settlers and a Hykkousoi quarter (canon); Hook is a third Hukoa, a
quarter Chichani, with Hykkousoi, freed slaves and an Izani garrison. Each person is named by the culture of their household; a mixed
town adds a small chance of a neighbour's given name said in the household's own sounds (section 4.4).

**The Khaayken (the Yetis).** English gone Siberian: *h > kh*, long vowels, *k > q* by back vowels, harmony, *s-* clusters take *ï-*, *l- > lh*,
*f > p*, *w > b*, final *-n > ŋ*. **Structure (*proposed*):** a given name of one or two words (*Muuŋ-biiŋ*, moon-wind) and the clan in **-ken**,
"of", which stands **outside the harmony, after every vowel**, as the canon *Khaayken* has it (**settled**, the owner 2026-11-30). The High Chief is *Khaay Chiip*.

**The Eternal State.** Three speeches, three ways. **Subjects** (Mã-wè) wore English down **as Latin wore down to French** (the owner,
2026-11-30: a bit longer than the page's single syllables, one or two syllables a word). The rules (*proposed*): the stressed syllable stays and a
syllable before it is lost (Elizabeth > *Lise*); one syllable after it stays as a quiet *-e* (Margaret > *Marge*, water > *wòte*, paper > *pèpe*);
a final consonant goes, but one before the quiet *-e* stays (market > *marke*); *s* + consonant at the start becomes *è-*, as Latin *status* became
*état* (State > *Ète*, star > *èta*, Smith > *Èmi*); a final *l* > *u* (gold > *gou*, Hall > *Hòu*); *n m ng* after a vowel a nasal vowel (sun > *sõ*);
clusters with *l* and *r* stay (Brown > *Brã*); *th > t, d*, *sh, ch > s*, *j > z* as before. **Names:** the family name first, an Ancient surname so
worn (*Wu*, *Èmi*, *Tèle* Taylor, *Pake* Parker, *Wòke* Walker), then the given name, an Ancient name so worn (*Mò Lise*, *Kate Hèle*, *Wòke
Mère*). The halo counts lineage and intermarriage is forbidden, so the family name matters. With fewer homophones the paired words (*dè-sõ*)
are kept for words that still collide, not for names. This changes the tongues page's Mã-wè, whose words are all one syllable: its "Worn to
the bone" table would be redone (question 7.3). **The True Heirs** speak the Ancients' English and remember the Cataclysm: their names are
**Ancient names, unworn** (*Lumino Adrian Vance*), and their subjects never say them (no one asks an Heir a question). **Farside** names are the
capital's with the clicks (*Qace Robe*, Carter; *Hòu Ɗane*).

**The Yusar.** They never say a word whole near a Listener, and the swapped compound "stuck" (canon). **Names (*proposed*; the owner,
2026-11-30: worn down, with heavy use of nicknames and handles):** most go by a **handle**, an Ancient system word or a nickname, swapped where it
has two halves and then worn like any word: *Yusup* (superuser > usersuper: the users' word for one of their own), *Walfa* (firewall), *Dorbak*
(backdoor), *Fremen* (mainframe), *Bodki* (keyboard), and plain nicknames, *Glich*, *Spak*, *Ziro*, *Pach*. Behind it a family name swapped and
worn (*Smitblak*, Blacksmith; *Wudhol*, Hollywood), and at home a kin name, an Ancient name swapped and worn (*Betliz*, Elizabeth; *Sonjak*,
Jackson): *Kihot (Betliz Wudhol)*. **No name holds a command word whole** (*go, stop, open, on, off, yes, no...*), since a Listener might act on
it; the demo checks 200 names for it. They say *one*, never *I*.

**Hayrant (the Utari-Kuran chain).** Ainu-shaped: no voiced stops, *l > r*, clusters broken, the verb last. A given name of one or two words
and the clan in *-kuran* (*Hueru-sutar Timpar-kuran*). Hueru-Kuran whalers already have names in `41-fcove-names.js`; Timpar-Kuran houses
feud over **crest titles**, which a house head carries as a third part (section 3.6).

**Matok (the northern traders).** A sound survives if two of the three parent tongues have it, so a trader's home name is worn to Matok
(Izani *Rroberta* > *Robata*) and given a road name (*Viliamu Toku*, William the Talker).

**Jimjam (Jamṭōkku).** Dravidian sounds and Maya habits, the Maya now a hair stronger (the owner, 2026-11-30). The Dravidian side as
the page has it: retroflex *ṭ ḍ*, a final consonant takes *-u* and a stop doubles, clusters split by an echo vowel, *w > v*. Given names are the
Ancients' names so worn, and come out Tamil-sounding (*Robarṭṭu*, *Paṭirikku*, *Gerēsu*). **The Maya layer (*proposed*):** (1) a mark before
every name, as Maya names carried *Ix* and *Ah*: *Ix* for a woman (from *she*, said *ish*, written with the Maya *x*), *Ah* for a man (from *he*);
(2) the Maya ejective *tz'*: a *z* or *ts* closing a syllable is glottalised (Lizzie > *Litz'i*, Betsy > *Betz'i*), beside the glottal stop the
tongue already has (*va'ar*); (3) **every noble** (**settled**, the owner 2026-11-30) bears a **calendar name**, Mixtec and Maya fashion, the birth-day and a beast-name in place of a given
name (*Ah Siksu Sa'arḍē Sumōkku-Ṭūttu*, Lord Six Saturday Smoke-Tooth, as Mixtec *8 Deer Jaguar-Claw*). **Structure:** *Ix / Ah*, the given name,
and the **birth-day as a byname** (canon: Jimjam reads a person's fitness from it): the Thirteen's number and the Week's name (*Ix Mēri Siksu
Firaiḍē*, Mary Six Friday), with a birth-mark where one applies (*Hiḍḍanu*, the hidden child); a day-keeper adds *kaunṭavan*. In the sim the
birth-day would be the actor's real birth-day in the Count, not a draw (section 5). The marks and *tz'* are not on the tongues page yet.

### 3.4 The south-east, the deserts and the Rift

**Yuni.** Australian a thousand years on: clipped, *-o / -i*, *day > dai*, *r* gone after a vowel, *t > d* between vowels. Given names are the
Ancients' names clipped the Australian way (*Robbo*, *Shazza*, *Kaidi*). **Everyone has a clipped Ancient surname** (**settled**, the owner 2026-11-30) (*Smitho*, *Jonesy*,
*Thommo*, *Macca*), and a commoner may add a clipped trade as a byname (*Belli Davo Chippi*); **the oligarch families who choose the Emmo keep
the office doors their founders held**, as *Emmo* is "Emeritus" from the oldest office doors: *Kaidi of the Survo*, *Dommi of the Libbo*. The
Geomancers are culturally Yuni and name the same way.

**The Monks of History.** The most careful English in the crater. The one monk on record is *Lu-Tze*, which is Laozi as an Ancient book
spelled him. **Names in religion** (**settled**, the owner 2026-11-30): a monk takes the name of a chronicler or historian from the Ancient record, or of one of the **near
and far eastern sages** the Order favours (*Brother Bede*, *Sister Murasaki*, *Brother Laozi*, *Brother Zhuangzi*, *Brother Avicenna*, *Sister Ban
Zhao*, *Sister Rabia*), and the house (*of Longsong*). Oidong-born juniors address superiors with the Xanadui *Sar*.

**Xanadu's colour Orders** (**settled**, the owner 2026-11-30) take names in religion from their own colour and teaching, in Xanadui: *Barādar* (brother) or *Sisaṭar*
(sister), a word of the Order, and the Order: *Barādar Saṭorm, of the Violet Storm* (storm); *Sisaṭar Ḍarīm, of the Azure Dream* (dream);
*Barādar Rūṭ, of the Viridian Thought* (root); the White Lily's mercy and snow, the Flashing Eye's light and glass, the Beacon's flame, the
Iridescent's opal and prism. Demo id `orders`.

**The Sultanate of Xanadu (Xanadui).** Nepali and Persian: retroflex *ṭ ḍ*, *f > ph*, *v, w > w*, *h > x*, *k > q* before *o u*, *z > j*, *s-*
clusters broken, final *-n* a nasal vowel, case suffixes. **Two names, no surname** (**settled**, the owner 2026-11-30), Tibetan-fashion: an Ancient name so worn and a
word-name (*Roj Ghol*, Rose Gold; *Wikṭar Sitār*, Victor Star; *Ḍāyanā Ḍhom*). A courtier takes *Sar-*; only **the Sultan's line**
(*Sar-Wikṭoriyā Rishtowar-āl*) and **the merchant houses** (*the Golden Tears*, canon) have a family name. Sultans take regnal numbers
(*Rishtowar VII*, canon). The colour Orders' monks take names in religion (below, with the Monks of History).

**The Glaziers of Opal Valley.** Tungang words, Xanadui grammar (canon): a Tungang given name said in Xanadu's mouth (*Peera > Pīrā*) and
the father in *-ab* (*Arṭhā Pīrā-ab*).

**The desert nomads (Dasrī).** English gone Arabic: emphatics by back vowels, *h > ḥ*, *p > b*, *v > f*, *g > j*, the article *al-*, vowel-change
plurals. **Structure (*proposed*):** the Arab chain, nasab and laqab, from the English words: *ṣan* (son, which sounds like *ṣan*, the sun)
or *dawṭar* and the father, and a byname in *al-* whose *l* assimilates to the sun letters, as canon *aṭ-ṭant* does (*Ṣāra dawṭar Jarī
aš-Šaydī*, Sarah daughter of Gary, of Shade).

**The abyssal people (Tabist).** The same English gone Berber: *p > f*, *v > b*, *g* kept, masculine *a-* and feminine *t-...-t*. That gives a
gender rule for names that the lore already implies: **a woman's name is wrapped *t-...-t***, a man's takes *a-* (*Tagrayst*, Grace;
*Afiṭar*, Peter); then *aṣan* or *tadawṭt* and the father.

**The Scyvoi (the Borunsa, Boruntun).** Turkish with a Jurchen edge: harmony, broken clusters, *p- > f*, *k > h* before back vowels. Clans are
branded, never written (canon: eight clans on record). **Structure (*proposed*):** a given name of one or two words, Turkic-fashion
(*Goltvulf*, gold-wolf), and the clan's brand with *-nı / -ni* "own" by harmony (*Hopini*). A war leader is *Kin*; a headman Voth appoints
is *Şif*, which the free tribes say as an insult. They keep no slaves (canon).

**The Tungangs.** Northern English worn in the dark: *h* lost, *t > r* between vowels, *-ing > -in*, *ow > oo*, long *o > ua*, *-old > -owd*.
Given names come out Lancashire-and-pit-country (*Peera*, *Arowd*, *Ruaz*). **Structure: a family name and the loj** (**settled**, the owner 2026-11-30): Northern
family names worn by the same changes (*Burrawuth*, Butterworth; *Eeron*, Heaton; *Stuanz*, Stones; *Owden*, Holden), and the loj by its
number said only away from home (*Uan Eeron o Loj Thurty-Wun*). No one is named or numbered **Nahn** (9), the number no one says (canon).
"I and we" are one word: a Tungang introduces the loj before themself.

**The Fellgangs and the Travellers.** Fell speech wears further (final consonants fall: *Peer*, *Arow*). **Structure (*proposed*):** the old
Northern byname *o' father's* (*Nell o' Peer's*), or the family by its work (canon families: the Fowlers, the Ice-cutters; trades: drovers,
pass-keepers, coppersmiths). The **Travellers** are known by family names, and in front of outsiders the family is said in the cant,
backwards (canon *Kradz*, dark; *proposed* *Nart*, *Keb*). **Kimr influence (the owner, 2026-11-30), strongest among the raiding bands:** Wildcat
is about half Kimr by descent and the loans *awrog, nogo, tayg, irras* are canon (`lore/kimr-tongue.md` section 7). So a raider *taygs*, takes a
beast's strength by a kill, and carries a **taken name**; in fell mouths the mutation is only a form, kept as a byname and worn by fell speech:
*Hemma* (Kimr *Hemr*, the berserk), *Duska* (*Dwsgr*), *Thair* (*Ddair*, the *dd* said *th*), *Fam* (*Famth*, its end fallen), *Fer* (bold, and
greedy). A raider may carry two (*Fern Fam Rainu*); the band's leader who has earned it is *Awrog*, the aurochs-horn helm, never inherited
(canon). A child of a Kimr mother often has a Kimr small name (*Krag*, *Fern*, *Ros*); a dead raider kept in the Deeds is *Irra* (Kimr *Hirw*, the
*h* lost: canon *irras*).

**The Kimr.** The fullest system on record (`lore/kimr-tongue.md` section 5), followed exactly: the **small name** given at birth (*Krag*,
*Ffern*), then the **taken names**, each an animal in the taking mutation, added one deed at a time (*Ffern Lib Ddair*); the clan after
(*Llan Elg*); a dead hero is *Hirw* before the name, keeps every taken name and is always *ddei*, they. The mutation is a runtime operation
in the demo, checked against the lore's table (*Twsgr > Dwsgr*, *Semr > Hemr*, *Awrog > Hawrog*). *Hawrog* belongs to the war-king alone;
breaking a nogo cuts the taken name off (the sim can do that to a living record: section 5). Houses pass mother to daughter (canon), so the
clan is the mother's.

**The Talovolci (the Cloud Giants).** English gone Gaulish: *-os / -oi*, *f > v*, *w > u*, *gh > x*, *th > đ*, compounds in *Ver-* and *-rix*.
**Structure:** Gaulish compound names (*Lixtoclodorix*, light-cloud-king; *Spirlorix*), a woman's in *-a* or *-orixa* (*proposed*, as Gaulish
women's names end in *-a*), and the father after *sunos* (son) or *doxtera* (daughter, from *daughter* with *gh > x*), since their learned
order keeps the genealogies by heart (canon). **The Vrivolci** (Free Giants) grew up on Dalab's low tongue and take Talovolci words "with an
enthusiasm that is almost desperate" (canon): a low-tongue name and a Talovolci word (*Piita Starra*).

**Korona (Hām) and the Coyote Men.** The Hum is everybody's second tongue and nobody's first; a tribe's home names are "not yet on record"
(canon). So the demo gives the **Hum name** a stranger is called by: two syllables joined (*Sān-lǒ*, sun-road), with the tones. The Coyote
Men add their nation in *-Hau* (canon nations: *Lōk-Hau*, *Hām-Hau*...).

**The Painted Men (Payntja-Tuka).** No fricatives, three vowels, *tj, rr, rl*, nasal vowels, echo vowels. A given name of one or two words
(*Watjarra-payarra*, water-fire) and the hold in the locative *-ngka* (canon holds: *Rrita-Kulipa*...).

### 3.5 The north-east coast: the Rian dynasties, Külaneva, the Mōlü-che and the Spear-Queens (scoped 2026-11-30)

The owner's brief: the two Rian dynasties speak **related, mutually intelligible tongues, as Castilian and Catalan**, and both have marked their
neighbours; Külaneva is Finno-Estonian, strong among the zealous Ikki and the merchant republic of Arc Head, faded into a **Lower Ria /
Külaneva mixed tongue** in the Mo-Veche Republic and the Skeleton Ikki; the Spear-Queens are Sarmatian riders with a warrior-princess air; the
mole folk have a Mapuche-shaped tongue and a long-distance **ground-thumping** speech for their vibration sense. Everything below is *proposed*
on that brief and on the kits' canon words (`kits/ria/src/26k-kit.js` `RA_DYNASTIES.cognates`, `kits/kulanewa/src/26k-kit.js` `KL_LEXICON`).

**The Rian dynasties.** One river English, two dynastic tongues. **Low-Ria** (Rīwa-Tōka, the Western Dynasty) is the conservative one: it keeps
*p b m f* and *r*, turns *th > ł*, breaks clusters with an echo vowel, makes a final *n* a nasal vowel. **High-Ria** (Līwa-Tōga, the Eastern Dynasty)
is the same words with regular differences, read off the kit's canon pairs (Rīwa/Līwa, Wāta/Wāda, āmpala/ākwala, pālasi-bāča/kwālasi-gwātsa,
malewa/walewa, sampo/sakwo, loca/lotsa):

| Low-Ria | High-Ria | Canon pair | A name |
|---|---|---|---|
| *p, b*; *mp* | *kw, gw*; *kw* | āmpala / ākwala | Pīta / Kwīda (Peter) |
| *m* | *w* | malewa / walewa | Māri / Wāli (Mary) |
| *f, v* | *hw, w* | Fulōtį / Hwalōdi | Fulōra / Hwalōla (Flora) |
| *r* | *l* | Rīwa / Līwa | Rōbata / Lōgwada (Robert) |
| *t* between vowels | *d* | Wāta / Wāda, Tōka / Tōga | |
| *th > ł* | *th > hl* (proposed) | | Māła / Wāhla (Martha) |
| *č* | *ts* | bāča / gwātsa, loca / lotsa | |
| final nasal *-ą* | *-na* | kulūną / kwalūna | Simą / Siwona (Simon) |
| (none) | *-yi*, place of | Wipi-wali / Wikwi-waliyi | |

A Low-Rian hears High-Rian as a lisping, labial-less cousin, and reads it at once (they share the 64-sign Amber-Seal script, which writes the
syllable the same in both). **Names:** an Ancient given name in each tongue's form (the same person is *Pīta* downriver and *Kwīda* upriver), and
the **mother's clan**, one set of clans named in both (*Kulāną Wīną* / *Ani-Wīna*, the Wind; Bear, Deer, Bird, Serpent, Amber, Swan), as the
Muskogean and Cherokee clans are matrilineal. The high-king is *Mīko* downriver, *Wīko* upriver. **Their mark on the neighbours:** Shore-kin
names already use Low-Ria stems (`crook_ria.py`); Külaneva took *kuluuna, sitoona, ampala-kiri* and gave back *raha > laha, valge-vask >
walaga-wasa* (canon); Mo-Veche speaks a Low-Rian mixed tongue (below); **the Mōlü-che and the Spear-Queens carry Rian names too** (**settled**, the owner 2026-11-30): the
bond-vault keepers and the Yonni trade towns take Rian given names (*Pīta Ōrü*, *Khāna of the Sfīra-Tāmga*). The Hill People and the Arch Tribes do not.

**Külaneva** (Arc Head and the zealous Ikki). English worn **the way Finnish takes in loans**: a cluster at the start keeps its last consonant
(Grace > *Reesi*, Bridget > *Riitta*, Frank > *Ranki*), *b d g > p t k*, *f, w > v*, *th > t*, a stressed long vowel doubled and long *o > uo* (Thomas
> *Tuomas*), a final consonant takes *-i* and a stop doubles before it (Robert > *Roopertti*, Mark > *Markku*), suffixes in vowel harmony (*a o u*
back, *ä ö y* front, *i e* neutral). Several come out as real Finnish names (*Viljami*, *Taaveti*, *Riitta*), which is the point: the same road.
**Names:** given name and a **farmstead house in -la / -lä**, from English *land*, as Finnish farm surnames are (*Toonila*, stone-land; *Hillilä*);
an Arc Head syndicate house adds *of the Reet-Kilti* (great guild); the zealous Ikki give **virtue names** after the Uncrowned Bell (*Veeti* faith, *Hooppi*
hope, *Pelli* bell, *Truuti* truth). The kit's lexicon uses real Estonian words (*Suur-Neva*, *Musta-Jõgi*, *kivi-ait*, *Suurgild*); **they are to be re-derived
from English by these rules** (**settled**, the owner 2026-11-30). The names here already are (*Reet-Kilti* for *Suurgild*, *Toka-Eltari* for *tooka-vanemad*); the kit's
own words and sheets are a separate task (section 8).

**Sumi-Tōka** (the name **settled**, from *suudme* "mouth" said Rian + Rian *tōka* "talk"): the mixed tongue of Mo-Veche, spoken fully there; **the
Skeleton Ikki is bilingual** (**settled**, the owner 2026-11-30), Külaneva at home and Sumi-Tōka in trade, so its names mix both (*Viljami Pilila*, *Kēti Rukila Kulāną Bēra*).
Finnic words said the Low-Ria way, exactly as the kit's estuary terms already are (*tooka-vanemad > toka-wanema*, *saunakoda-sala > sawna-sala*):
long vowels shortened, doubled consonants single, *ä ö ü > a o u*, *v > w*, a final consonant dropped. **Names:** Külaneva names said Rian
(*Wilami*, *Ropeti*, *Rita*) and Rian names side by side; the Finnic house kept (*Tonila*, *Rukila*) with the mother's Rian clan beside it
(*Kēti Rukila Kulāną Bēra*); patricians are *Toka-Eltari* (talk-elder, re-derived from the kit's *tooka-vanemad*).

**The Mōlü-che** (the mole folk). **Spoken:** Mapuche-shaped (canon *-che* folk, *-mapu* land, *-we* yard): a final consonant takes *-ü* (deep >
*dīpü*), *st- > t*, *str- > tr* (strong > *trongü*). A Mapuche name pairs a quality with the lineage's own element (*Kallfükura*, blue + stone, the
*küga*), so a Mōlü-che name is **a quality and the lineage element, fused**: *Trongütōnü* (strong + the Stone lineage). **The ground-name:** their
vibration sense lets them call across the bench through the loess (canon: Talpathere teams are driven by foot-stamp codes). Every lineage has a
**thump figure** that opens its people's ground-names, and each person a tail of their own, as the talking drums of West Africa carry a
person's drum name: *pung* a heavy forefoot stamp, *tik* a claw-tap, *rrr* a claw-roll, *·* a beat held. *Trongütōnü [pung-tik · tik]* is felt,
not heard, by anyone of the bench standing on the ground. **The lineage is the father's** (**settled**, the owner 2026-11-30), as the Mapuche *küga* is. The kit's real
Mapudungun words are re-derived from English (**settled**, the owner 2026-11-30): *Gürētü* (great, for *fütra*), *Wātü* (water, for *kō*), *Lōdü* (lord, a clan head, for
*lonko*); the kit's own words are the same separate task.

**The Spear-Queens of Yonni** (Sfīra-Kandētæ). The rules on record (*sp, p > sf, f*; *w > v*; *h > kh*; *nn, dd*; plural *-tæ*) give the Sarmatian
edge; the names lean on the epic Ancient names (*Kassandra*, *Fenēlofa*, *Khelēna*, *Tāmara*, *Viktōra*) for the warrior-princess air. **Twins:**
nine births in ten are identical twins (canon), so a pair **shares one root**, the elder ending *-a* and the younger *-ē* (*Fenēlofa* and
*Fenēlofē*); the Lone-Born have a whole name of their own and are seers (*Venda Lōni-Bōrna*). **Women** carry the brand (*of the Sfīra-Tāmga*) or
an **epic byname, earned by a deed** (**settled**, the owner 2026-11-30): *Vāriya-Frinsa* (Warrior Princess), *Sfīra-Brēka* (Spear-Breaker), *Khorsa-Rāida* (Horse-Rider), *Ainan-Khāt* (Iron-Heart).
**Men**, smaller and lesser (canon), are named for their mother, *-sōnna* (son, the *n* doubled): *Vilam Selēna-sōnna*. The twin queens of the
dual throne are *Khārth-Kandē* and *Fīld-Kandē* (canon).

**Dzagh-Vardzi** stays thin (Kartvelian dress, *-i*: *Dzordzi Āirn-tsoni*, with my *-tsoni* "son of"). **Fleet-born, Shore-kin and Hueru-Kuran
already have generators** (`tools/names/crook_ria.py`, `settlements/fleetborn-cove/src/41-fcove-names.js`); the proposal keeps them and moves
their data into the same record shape when the module is built (their samples are in section 6).

### 3.6 Peoples with no spoken names, the unwritten tongues, and the monsters

**No spoken names** (**settled**, the owner 2026-11-30).
- **The Lizardmen** are reborn with their memories, nearly silent, speaking by tonal hissing and projected thought. **One name per mind**,
  kept across its bodies: a thought-sign, never spoken, which a label renders as its gloss in the viewer's tongue; then the **caste as a time of
  day**, and the body it wears now: *Slow-Ember, High-Noon caste, fifth body*. The castes: **Dawn** the Tenders (of the hatchlings), **Morning** the
  Makers, **High-Noon** the Line warriors, **Low-Sun** the Drovers, **Dusk** the Interpreters (between minds), **Midnight** the Bulwarks (the wall at
  the darkest hour). The sim keeps the mind's id across rebirths and only raises the body count.
- **The Screamers** keep the captive's old name, which others still use, and add the brood that took them: *Uan Eeron of the Howl-Culm brood*.
- **The Hush-Kin** have **sign names**, shown as a glossed description: *Taps-Twice*, *Bell-Under-Hand*; outsiders call them *Sutiru-Kuran*.
- **The Sasquatch** go by what the neighbours call them: *Ïsnoo-Beer* (snow-bear, Khaayken), *Owd Shaggy* (Fellgang), *Grey-Back* (the Silent Moot).

**The unwritten tongues** are named from **thin rules, flagged** (**settled**, the owner 2026-11-30), each list marked THIN and redone when the tongue is written:
- **Drum and Torus** (the Vinvolk, the Rinkvolk): rules read off the two canon names (*wind > vin*, *ring > rink*, *folk > volk*): *w, f > v*, a
  final voiced consonant unvoiced, *th > d*; German-shaped. *Valter Vintmann of the Vinvolk*, *Margret Rinkmann of the Rinkvolk*.
- **Tiguantin** (the Guari highlanders): Quechua-shaped, *b d g > p t k*, *e o > i u*, *f > p*, *v > w*, clusters broken: *Pitir of Qoripata*,
  *Kilara of Qoripata*.
- **The Timpar-Kuran**: Hayrant's chain with the mountain *k'*, and the **crest titles** their houses feud over: *Sutar-k'orut of Sida-K'uran,
  holder of the Repen-K'urest* (the Raven Crest).
- **The Nazari** (Nazar is a ruin; its people are slaves, escapees and freedmen): Old Nazari as the Shumari tab's cognate table has it,
  emphatics, *th > š*, a final *-u*: *Ṭūmasu Nazāru*. A Nazari in Voth or Shumar takes that culture's slave or cadet name on top.
- **Not yet possible:** Korona's home tongues, the Hill People and the Arch Tribes have no people or tongue on record yet (the owner: the Hill
  People's "people and aesthetic are still to be decided"). They stay unnamed, or in the Hum for Korona, until they are.

**Monsters and revenants** (**settled**, the owner 2026-11-30) carry a **title** from what they are (*a Spliced Harvester*, *a Crusher-Thrall*, *an Accretion-Ring Djinn*,
*the Seven-Mask Chorus*); **the liches and the revenant Heirs keep their old Ancient name under it**: *the Voltaic Arc-Lich, once Marcus Ilyin*.

### 3.7 Across cultures: slaves, captives, outsiders, borrowings

- **A person is named by the culture they were born to**, not the town they live in. A Hykkousos in Zey'danin is named in Hykkousik. Cross-cutting
  peoples in `peoples.json` (captives, mariners, bandits, expats) are named by their birth culture.
- **What the town calls them** is the same name said in the town's sounds, when the town's speech has a rule for it (an Izani in Voth hears *Duxun*
  as *Dusïn*). The record keeps both: `name` (their own) and `heard[culture]` (as said), drawn only when a page asks.
- **Slaves and captives** keep their own names, except where the lore says the master renames them: Voth (*hlev* + a thing-name), and Dalab's
  "collected peoples" may be given Halls names (*proposed*). Iziz's **freedmen** take the patron's house in *-ani*. **The Shumari** turn captivity
  into rank: a Nazari cadet is *Nazāru-ko* until the Ordeal makes him *-šu*.
- **Mixed households** (Wildcat's Kimr and Fellgangs; the Republic's officers and highlanders; Hook): a child takes the naming culture of the
  house (the mother's among the Kimr, whose houses pass mother to daughter) and a given name from either parent's culture, said in the house's
  sounds, by a per-town weight.

## 4. The data shape (plain records, `[G data]`)

### 4.1 What lives where (proposed)

| Where | What | Who writes it |
|---|---|---|
| `tools/names/<tongue>.py` | the tongue's sound changes as a function, checked against the tongues page's own examples (`TABLE`), and the English source lists (names and words, with glosses) | by hand; `izani.py` and `sikau.py` are the pattern |
| `core/names/2x-names-<culture>.js` | the culture record: finished parts with glosses, the patterns | **generated** by its tongue's script (do not edit), as `core/hamlet/16-hamlet-names.js` is |
| `core/names/10-names-core.js` | the drawing: `KNAMES.person` and the handful of string operations | by hand; engine-neutral |
| `core/names/knames.gd` | the GDScript twin, on `core/rand/krand.gd` | by hand |
| `core/names/golden.json` | vectors both engines are tested against: (culture, world, id, opts) to the name | written by the JS test, read by the Godot test |

`core/names/` is a **new core module** (**settled**, the owner 2026-11-30: question 7.1). The demo stays in `tools/names/people/` until the
rules are agreed and the full lists are generated; then it moves there.

### 4.2 A culture record

```js
KNAMES.def({
  id: 'izani', tongue: 'Izani', peoples: ['izani'],    // peoples.json ids this culture names
  givenSlot: 'given',                                   // the list drawn by sex
  harmony: null,                                        // or {back:'aıou', front:'eiöü'} for -nı / -ni parts
  mutate: null,                                         // or the Kimr table {p:'b', t:'d', ..., V:'h'}
  lists: {                                              // each part: [form, gloss] or [form, gloss, 'f' | 'm']
    given: [['Edguarda', 'Edward (canon)', 'm'], ['Rroza', 'Rose', 'f'] /* ... */],
    house: [['Duxun', "the duke's son (canon)"] /* ... */],
    trade: [['Ismita', 'smith'] /* ... */]
  },
  patterns: [                                           // weighted; a rank's own patterns replace the commoners'
    { w: 5, p: 'given trade' },
    { w: 4, rank: 'noble', p: 'given house' },
    { w: 1, rank: 'freed', p: 'given house +ani' }
  ]
});
```

A pattern is a short string: a word is a list to draw from, `'text'` is literal, `=father` is a kin's name (given by the caller, or drawn as a
stand-in), `+` glues to the token before, `-` joins with a hyphen, `:op` runs an operation (`mutate`, `lower`, `cap`), `^list` is a harmony part.
A part is never drawn twice into one name. Every part keeps its gloss, so a name always explains itself (the inspector can show *Ffern Lib
Ddair, Llan Elg: fern; glyptodont: guarding; dire wolf: loyalty; of the Elk clan*).

### 4.3 The draw

```js
KNAMES.person(culture, world, id, {sex, rank, kin})
  -> {name, given, gloss, parts: [{slot, form, gloss}], culture, sex, rank}
```

The stream is `KRAND.stream(KRAND.hash(KRAND.child(KRAND.child(world, 'names'), culture), idHash(id)))`: seeded by the world, the culture
and the person's **stable id**, never by how many people were named before, and never `Math.random`. The same person has the same name on
every page and in Godot; naming a new person moves nobody else's. The demo checks this (`demo.js`: the same id twice, any order).

**Names are not stored.** A name is a pure function of (world, culture, id, sex, rank, kin), so a save holds only **changes as deltas by id**
(a Kimr takes a new deed, a cadet survives the Ordeal, the player renames someone): `{id, name: {add: ['Helg']}}` or `{id, rank: 'sword'}`.
That is the same rule `core/city` keeps for its records.

### 4.4 Borrowing weights

A town record may carry `names: {borrow: {hykkousoi: 0.1, chichani: 0.05}}`: the chance that a household's child is given a neighbour
culture's given name, said in the household's sounds. The sounds come from the tongue scripts, so a borrowed name is precomputed per pair that
the map needs (Zey'danin: Sikau-west, Hykkousik, Vothic, Zeijani), not at run time.

### 4.5 Typing and searching (the owner, 2026-11-30)

A name keeps two spellings and a key, all made from the record, none stored:

- **The page spelling**, as the tongues page writes the tongue (*Šrūnum-ḫiddu*, *Fayırsıkayt*, *Robarṭṭu*): for the lore and the linguists.
- **The typed spelling**, the one players see on labels, inspectors and dialogue (**settled**, the owner 2026-11-30: question 7.2): every special consonant, and every vowel that is a letter of its own, is written
  as a digraph from plain letters; marks on vowels (length, accent, tone, nasal, diaeresis) stay, because they only decorate a letter.
- **The key** (`KNAMES.key`): the typed spelling with every mark stripped, apostrophes and hyphens dropped, lower case. It is what a player
  types to find a name, and the order names sort in: *Ṭū*, *Tū* and *tu* sort together, as the owner asked.

Each culture's `typed` table maps its letters; the digraph is one the tongue cannot make otherwise, and **where the mark is predictable, it is
simply dropped**. The emphatic consonants of Zeijani, Dasrī, Tabist and Shumari are all predictable from the vowels beside them (the page's own
rule: *t, s, k* turned emphatic next to back vowels), so *ṣ ṭ ḍ* are written plain and nothing is lost.

| Tongue | Page | Typed | Why it is safe |
|---|---|---|---|
| Jamṭōkku, Xanadui, Glazier | *ṭ ḍ* (retroflex), *t d* (dental) | *t d*, *th dh* | English *t d* became the retroflex ones and *th* the dental ones, so the typed spelling looks like the English it came from (*Thirī*, three; *Tyūsdē*) |
| Jamṭōkku | *ḷ ṅ* | *lh ng* | |
| Xanadui | *ś ñ ṅ ṇ* | *sh ny ng n* | |
| Zeijani, Shumari | *š ḫ ṣ ṭ* | *sh kh s t* | the emphatics are predictable |
| Dasrī, Tabist | *ṣ ṭ ḍ ḥ š* | *s t d h sh* | emphatics predictable; every native *h* is the throaty *ḥ* |
| Hajlandsk, the Free Clans | *č š ž ø* | *ch sh zh oe* | |
| Boruntun | *ç ş* | *ch sh* | ***ı* stays** in the typed spelling (*Fayırsıkayt*) and the search key reads it as *i* (**settled**, the owner 2026-11-30) |
| Tł'aai, Low-Ria | *ł* | *lh* | |
| Khaayken | *ŋ* | *ng* | |
| Talovolci | *đ* | *th* | Talovolci has no other *th* |
| Sikau | *ʻ ñ* | *' ng* | the page allows both already |
| Farside | *ɓ ɗ* | *b d* | the page writes the inward ones plain already |
| Kimr, Shumari | *ʼ ʾ* | *'* | |
| Yonni | *æ* | *ae* | |
| Vothic, Hykkousik, Eternian, Payntja-Tuka, Hām, Külaneva, Mōlü-che | (none) | | their special letters are already digraphs (*tzh, hl, kh*) or are vowel marks (*ï ē ã ǒ ü õ*), which stay |

The demo shows all three for every sample (section 6: the bold name is the typed spelling, "page:" the tongues page's, and "Search as" the
key) and checks the rule (`demo.js`: *Šrūnum-ḫiddu > Shrūnum-khiddu*, key *shrunumkhiddu*).

## 5. How the sim and the crowd builder would call it

- **The sim** (`SIM.populate`, `77-sim-6-population.js`) makes actors from roles. It would name each one after it is made:
  `a.name = KNAMES.person(namingCulture(a), world, a.id, {sex: a.sex, rank: role.nameRank, kin})`. Actors have no `sex` field yet
  (SCHEMA.md, `actors.json`): populate would draw one from the actor's id, and the crowd builder would read it, so a body and a name agree. A role gains an optional `nameRank`
  (`noble`, `slave`, `cadet`, `priest`...); `kin` comes from the household (the first adults placed in a home are the parents of the ones placed
  after), and the Kimr's clan from the mother. `namingCulture` maps the actor's `culture` (or its faction's) to a naming culture through one
  table, `KNAMES.FOR_CULTURE`, kept beside the records. Jimjam's birth-day byname would come from the actor's real birth-day in the Count
  (`SIM.weekday` and the Thirteen), not from a draw, so the day-keepers' reading and the name agree.
- **Events change names by deltas**: a deed adds a Kimr taken name; the Ordeal turns *-ko* into *-šu*; a Voth sale renames a captive; death
  makes a Kimr hero *Hirw*. Each is a small function on the record, no drawing.
- **The crowd builder** (`core/charactermodels`, the Cosmetic Lab's NPC crowds) draws a body by people and sex first, then calls
  `KNAMES.person(KNAMES.FOR_PEOPLE[peopleId], world, npcId, {sex: body.sex})`, so **the name's sex always matches the body drawn**. A crowd NPC
  with no sim record gets an id from its crowd and slot (`crowd:<id>:<i>`), stable across reloads.
- **Godot** reads the same records exported as JSON and draws with `knames.gd` on `krand.gd`; `golden.json` proves both engines give the same
  names, as `core/rand` does.

## 6. The samples

Eight people per culture from the demo, each with what it is built from. The same tables, with nothing else, are in
`core/simulation/NAMES-SAMPLES.md` for reading on a phone.

<!-- samples -->
#### The Empire of Iziz (Izani; `izani`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Rroza de Uga** | Rose + of Hook | woman | `rroza de uga` |
| **Istivon de Dilihan** | Stephen + of Dilihan | man | `istivon de dilihan` |
| **Edguarda Ondar** | Edward (canon) + hunter | man | `edguarda ondar` |
| **Viktoria Farmar** | Victoria + farmer | woman | `viktoria farmar` |
| **Rroza Fixar** | Rose + fisher | woman | `rroza fixar` |
| **Rricharda Duxun** | Richard + the duke's son (canon: Mav's house) | noble, man | `rricharda duxun` |
| **Rroza Aigeta** | Rose + high gate | noble, woman | `rroza aigeta` |
| **Jorja Lonydraivarani**<br>page: Jorja Loñdraivarani | George + long driver + of (the people-suffix) | freed, man | `jorja lonydraivarani` |

#### The Iron Republic (Hajlandsk (+ Izani); `republic`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Pitr Valtrsn** | Peter + father: Walter + son (-son) | man | `pitr valtrsn` |
| **Katrn Robrtdotr** | Katherine + father: Robert + daughter | woman | `katrn robrtdotr` |
| **Chim Pitrdotr**<br>page: Čim Pitrdotr | Kim + father: Peter + daughter | woman | `chim pitrdotr` |
| **Grjes Valtrdotr** | Grace + father: Walter + daughter | woman | `grjes valtrdotr` |
| **Harlt Grjegrsn** | Harold + father: Gregory + son (-son) | man | `harlt grjegrsn` |
| **Dvajt Jedvrtsn** | Dwight + father: Edward + son (-son) | man | `dvajt jedvrtsn` |
| **Vjendi Chevndotr**<br>page: Vjendi Čevndotr | Wendy + father: Kevin + daughter | woman | `vjendi chevndotr` |
| **Gualtar Aigeta** | Walter (Izani) + high gate | officer, man | `gualtar aigeta` |

#### The Free Clans of Ardent (Hajlandsk (clans); `freeclans`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Hjeln Valtrdotr Chin Torgo-Vulf**<br>page: Hjeln Valtrdotr Čin Torgo-Vulf | Helen + father: Walter + daughter + canon | woman | `hjeln valtrdotr chin torgovulf` |
| **Chevn Robrtsn Chin Bjelsmidt**<br>page: Čevn Robrtsn Čin Bjelsmidt | Kevin + father: Robert + son + kin of the bell-smith (canon) | man | `chevn robrtsn chin bjelsmidt` |
| **Robrt Valtrsn Chin Torgo-Vulf**<br>page: Robrt Valtrsn Čin Torgo-Vulf | Robert + father: Walter + son + canon | man | `robrt valtrsn chin torgovulf` |
| **Vulf Pitrsn Chin Jern-Hors**<br>page: Vulf Pitrsn Čin Jern-Hors | wolf + father: Peter + son + kin of the iron horse (canon) | man | `vulf pitrsn chin jernhors` |
| **Hjeln Valtrdotr Chin Bjelsmidt**<br>page: Hjeln Valtrdotr Čin Bjelsmidt | Helen + father: Walter + daughter + kin of the bell-smith (canon) | woman | `hjeln valtrdotr chin bjelsmidt` |
| **Viljm Grjegrsn Chin Torgo-Vulf**<br>page: Viljm Grjegrsn Čin Torgo-Vulf | William + father: Gregory + son + canon | man | `viljm grjegrsn chin torgovulf` |
| **Chevn Grjegrsn Chin Bjelsmidt**<br>page: Čevn Grjegrsn Čin Bjelsmidt | Kevin + father: Gregory + son + kin of the bell-smith (canon) | man | `chevn grjegrsn chin bjelsmidt` |
| **Toms Broekn-Chin**<br>page: Toms Brøkn-Čin | Thomas + Broken-Kin: an outlawed band the clan denies (canon) | outlaw, man | `toms broeknchin` |

#### The Chichani of Voth (Vothic; `chichani`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Vlemsil dha Thon** | flame + shield + the Thorn (clan) | man | `vlemsil dha thon` |
| **Phirsil dha Phir** | spear + shield + the Spear (clan) | woman | `phirsil dha phir` |
| **Tzhivan dha Thon** | Stephen (st- > tzh) + the Thorn (clan) | man | `tzhivan dha thon` |
| **Sarin dha Khul** | Sharon (sh > s) + the Skull (clan) | woman | `sarin dha khul` |
| **Vlemvorh dotrh Chhongsil Shimtzan** | flame + war + daughter of + father: strong-shield + Shim's realm: a house seated at Shim | noble, woman | `vlemvorh dotrh chhongsil shimtzan` |
| **Silvlem dotrh Vorhthon Shimtzan** | shield + flame + daughter of + father: war-thorn + Shim's realm: a house seated at Shim | noble, woman | `silvlem dotrh vorhthon shimtzan` |
| **Hlip hlev dha Khul** | Sleep + slave (from slave) + the Skull (clan) | slave, woman | `hlip hlev dha khul` |
| **Ek Auhlandarh** | Egg + outlander (said in full: a plain fact) | outsider, woman | `ek auhlandarh` |

#### The Beast Riders (Tł'aai; `riders`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Naat'bį K'etsaalin** | night + wing + the Quetzal (reigning) + of (-in / -ün, by harmony) | man | `naatbi ketsaalin` |
| **Sąbaar Naatbįin** | sun + war + the Nightwing + of (-in / -ün, by harmony) | man | `sabaar naatbiin` |
| **Mak' Taagarin** | Mark (the final k ejective) + the Tiger + of (-in / -ün, by harmony) | man | `mak taagarin` |
| **Arulh Naatbįin**<br>page: Aruł Naatbįin | Ruth (r- > ar-, th > ł) + the Nightwing + of (-in / -ün, by harmony) | woman | `arulh naatbiin` |
| **Golerę Khaadshelün** | gold + rain + the Hardshell + of (-in / -ün, by harmony) | woman | `golere khaadshelun` |
| **Khelhar Taagarin**<br>page: Khełar Taagarin | Heather + the Tiger + of (-in / -ün, by harmony) | woman | `khelhar taagarin` |
| **Aabi Taagarin** | Ivy (ai > aa, v > b) + the Tiger + of (-in / -ün, by harmony) | woman | `aabi taagarin` |
| **Edguarda Maabin** | Edward (Izani) + of (-in / -ün, by harmony) | noble, man | `edguarda maabin` |

#### The Hykkousoi (Hykkousik; `hykkousoi`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Timothi Zousephis of Kous, Ys** | Timothy + father: Joseph (common j > z) + the father's: genitive -is, -s after a vowel (from 's) + the Coast deme of Ys | man | `timothi zousephis of kous ys` |
| **Zoi Bryanis of Hy, Tēthys** | Joy (common j > z) + father: Brian + the father's: genitive -is, -s after a vowel (from 's) + the High deme of Tethys | woman | `zoi bryanis of hy tethys` |
| **Zouseph Pitaris of Tour, Ys** | Joseph (common j > z) + father: Peter + the father's: genitive -is, -s after a vowel (from 's) + the Tower deme of Ys | man | `zouseph pitaris of tour ys` |
| **Klyv Mylsis of Mēr, Trigōn** | Clive + father: Miles + the father's: genitive -is, -s after a vowel (from 's) + the Mere deme of Trigon | man | `klyv mylsis of mer trigon` |
| **Khlouē Bryanis of Hy, Tēthys** | Chloe (the learned kh) + father: Brian + the father's: genitive -is, -s after a vowel (from 's) + the High deme of Tethys | woman | `khloue bryanis of hy tethys` |
| **Phēth Timothis of Phlatt, Trigōn** | Faith + father: Timothy + the father's: genitive -is, -s after a vowel (from 's) + the Flats deme of Trigon | woman | `pheth timothis of phlatt trigon` |
| **Jōanna Kylis of Phlatt, Trigōn** | Joanna (learned) + father: Kyle + the father's: genitive -is, -s after a vowel (from 's) + the Flats deme of Trigon | noble, woman | `joanna kylis of phlatt trigon` |
| **Jōnathan Bryanis of Pēr, Ys** | Jonathan (learned) + father: Brian + the father's: genitive -is, -s after a vowel (from 's) + the Pier deme of Ys | noble, man | `jonathan bryanis of per ys` |

#### The Ring Sea Islanders, east shore (Sikau (east); `islanders`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Naikolala o Te Tono** | night + coral + of (what one belongs to: kin, island, ship) + the Throne (east name) |  | `naikolala o te tono` |
| **Līfi o Lei** | grandparent: reef + of (what one belongs to: kin, island, ship) + father: rain |  | `lifi o lei` |
| **Tūmutai o Ailana Tai** | storm + tide + of (what one belongs to: kin, island, ship) + Tide Island |  | `tumutai o ailana tai` |
| **Tono o Osana** | grandparent: dawn + of (what one belongs to: kin, island, ship) + father: ocean |  | `tono o osana` |
| **Sei o Lei** | grandparent: sail + of (what one belongs to: kin, island, ship) + father: rain |  | `sei o lei` |
| **Faua o Osana** | flower + of (what one belongs to: kin, island, ship) + father: ocean |  | `faua o osana` |
| **Leisei o Te Tono** | rain + sail + of (what one belongs to: kin, island, ship) + the Throne (east name) |  | `leisei o te tono` |
| **Pelelīfi o Kautoa** | pearl + reef + of (what one belongs to: kin, island, ship) + Kautoa |  | `pelelifi o kautoa` |

#### The Ring Sea Islanders, west shore (Hikau (west); `islanders_w`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Hana o Nai** | grandparent: sun + of + father: night |  | `hana o nai` |
| **Retu o Hīti** | grandparent: lamp (Zeijani lētum) + of + father: sweet |  | `retu o hiti` |
| **Tūmupere o Te Hī Rini** | storm + pearl + of + the Ring Sea |  | `tumupere o te hi rini` |
| **Ohana o Rīfi** | grandparent: ocean + of + father: reef |  | `ohana o rifi` |
| **Retu o Rai** | grandparent: lamp (Zeijani lētum) + of + father: light |  | `retu o rai` |
| **Akono o Hāka** | grandparent: harbour-master (Hykkousik arkhōn) + of + father: shark |  | `akono o haka` |
| **Tai o Pere** | grandparent: tide + of + father: pearl |  | `tai o pere` |
| **Tūmutono o Heitanini** | storm + dawn + of + Zey'danin |  | `tumutono o heitanini` |

#### The Sultanate of Xanadu (Xanadui; `xanadu`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Roj Ghol** | Rose + gold (breathy before a long vowel) | woman | `roj ghol` |
| **Dāyanā Dhom**<br>page: Ḍāyanā Ḍhom | Diana + dome | woman | `dayana dhom` |
| **Sherī Satõ**<br>page: Śerī Satõ | Sherry + stone | woman | `sheri sato` |
| **Wiktar Sitār**<br>page: Wikṭar Sitār | Victor + star (st- broken) | man | `wiktar sitar` |
| **Sārā Dhom**<br>page: Sārā Ḍhom | Sarah + dome | woman | `sara dhom` |
| **Sar-Gares Phāyar** | the honorific (from sir) + Grace + fire (f > ph) | noble, woman | `sargares phayar` |
| **Gares Lakkī Ghol Tiyar-āl**<br>page: Gares Lakkī Ghol Ṭiyar-āl | Grace + lucky + the Golden Tears (a merchant house, canon) | merchant, woman | `gares lakki ghol tiyaral` |
| **Sar-Wiktoriyā Rishtowar-āl**<br>page: Sar-Wikṭoriyā Rishtowar-āl | the honorific (from sir) + Victoria + of Rishtowar's line (canon: the Sultans) | royal, woman | `sarwiktoriya rishtowaral` |

#### Yuni (and the Geomancers) (Yuni speech; `yuni`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Gazza Thommo** | Gary + Thompson | man | `gazza thommo` |
| **Mikki Johnno** | Michael + Johnson | man | `mikki johnno` |
| **Shazza Robbo** | Sharon + Robertson | woman | `shazza robbo` |
| **Belli Smitho** | Belinda + Smith, clipped | woman | `belli smitho` |
| **Daivo Johnno** | Dave (day > dai) + Johnson | man | `daivo johnno` |
| **Belli Davo Chippi** | Belinda + Davies + chippie: a carpenter | woman | `belli davo chippi` |
| **Kaidi of the Survo** | Kate (t > d between vowels) + the Survey family | noble, woman | `kaidi of the survo` |
| **Dommi of the Libbo** | Dominique + the Library family | noble, woman | `dommi of the libbo` |

#### The Monks of History (the Historians' English; `historians`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Sister Pepys of Longsong** | a diarist + the mother house | woman | `sister pepys of longsong` |
| **Sister Rabia of Keepwell** | a near-eastern mystic (Rabia of Basra) + the field house | woman | `sister rabia of keepwell` |
| **Sister Murasaki of Keepwell** | a chronicler of a court + the field house | woman | `sister murasaki of keepwell` |
| **Brother Froissart of Longsong** | a chronicler + the mother house | man | `brother froissart of longsong` |
| **Brother Bede of Keepwell** | name in religion: a chronicler of the Ancient record + the field house | man | `brother bede of keepwell` |
| **Brother Khaldun of Longsong** | Ibn Khaldun + the mother house | man | `brother khaldun of longsong` |
| **Sister Murasaki of the Dalab chapter** | a chronicler of a court + a chapterhouse | woman | `sister murasaki of the dalab chapter` |
| **Sar Sister Ban Zhao of Keepwell** | a far-eastern historian + the field house | oidong, woman | `sar sister ban zhao of keepwell` |

#### Dalab (Dalab (high and low); `dalab`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Piita Damoundman** | Peter (-er > -a) + the mound-man | man | `piita damoundman` |
| **Mai Damoundman** | May + the mound-man | woman | `mai damoundman` |
| **Oliba Damoundman** | Oliver + the mound-man | man | `oliba damoundman` |
| **Grees Damoundman** | Grace + the mound-man | woman | `grees damoundman` |
| **Esta Dagaad** | Esther + the guard | woman | `esta dagaad` |
| **Supervisor Thomas** | a lab title + an Ancient name | priest, man | `supervisor thomas` |
| **Geneticist Ruth** | a lab title: of the Halls of Reformation + an Ancient name | priest, woman | `geneticist ruth` |
| **Batch Tri-Tu** | three + two | giant, man | `batch tritu` |

#### The Zeijani of Dhelv (Zeijani; `zeijani`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Tānum-mēddu sinim Shingim**<br>page: Ṭānum-mēddu ṣinim Šingim | the town + made + son (of) + father: the thing | man | `tanummeddu sinim shingim` |
| **Khūmum-gēbdu dātarum Lētum**<br>page: Ḫūmum-gēbdu dāṭarum Lētum | home + gave + daughter (of) + father: the light | woman | `khumumgebdu datarum letum` |
| **Dāqum-qīpdu dātarum Stārum**<br>page: Dāqum-qīpdu dāṭarum Ṣṭārum | the dark + kept + daughter (of) + father: the star | woman | `daqumqipdu datarum starum` |
| **Tānum-khiddu sinim Dāqum**<br>page: Ṭānum-ḫiddu ṣinim Dāqum | the town + hid (him / her) + son (of) + father: the dark | man | `tanumkhiddu sinim daqum` |
| **Dāqum-qīpdu dātarum Guldum**<br>page: Dāqum-qīpdu dāṭarum Guldum | the dark + kept + daughter (of) + father: gold | woman | `daqumqipdu datarum guldum` |
| **Sunum-sēbdu dātarum Pērum**<br>page: Ṣunum-ṣēbdu dāṭarum Pērum | the sun + saved + daughter (of) + father: the fire | woman | `sunumsebdu datarum perum` |
| **Shrūnum-khiddu dātarum Guldum**<br>page: Šrūnum-ḫiddu dāṭarum Guldum | the Throne + hid (him / her) + daughter (of) + father: gold | woman | `shrunumkhiddu datarum guldum` |
| **Shrūnum-qīpdu dātarum Shingim**<br>page: Šrūnum-qīpdu dāṭarum Šingim | the Throne + kept + daughter (of) + father: the thing | woman | `shrunumqipdu datarum shingim` |

#### The ash nomads (Andarū) (ash nomad; `ashnomads`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Andaru-sēbdu sini Tānu** | the wanderer + saved + son (of) + father: the town | man | `andarusebdu sini tanu` |
| **Dāku-māktu dātaru Tānu** | the dark + walked (w > m) + daughter (of) + father: the town | woman | `dakumaktu dataru tanu` |
| **Māru-gēbdu dātaru Sunu** | war (w > m) + gave + daughter (of) + father: the sun (Zeijani ṣunum, the -m lost) | woman | `marugebdu dataru sunu` |
| **Tānu-gēbdu sini Shrūnu**<br>page: Tānu-gēbdu sini Šrūnu | the town + gave + son (of) + father: the Throne | man | `tanugebdu sini shrunu` |
| **Pēru-kīpdu sini Sunu** | the fire + kept + son (of) + father: the sun (Zeijani ṣunum, the -m lost) | man | `perukipdu sini sunu` |
| **Pēru-māktu dātaru Dāku** | the fire + walked (w > m) + daughter (of) + father: the dark | woman | `perumaktu dataru daku` |
| **Khūmu-khiddu**<br>page: Ḫūmu-ḫiddu | home + hid | man | `khumukhiddu` |
| **Stāru-māktu** | the star + walked (w > m) | man | `starumaktu` |

#### The desert nomads (Dasrī; `dasri`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Rūth dawtar Saymūn**<br>page: Rūth dawṭar Ṣaymūn | Ruth + daughter of + father: Simon | woman | `ruth dawtar saymun` |
| **Jarī san Dāfid al-Kābtin**<br>page: Jarī ṣan Dāfid al-Kābtin | Gary (g > j) + son of (English son; it sounds like ṣan, the sun) + father: David (v > f) + the captain | man | `jari san dafid alkabtin` |
| **Harī san Dāfid**<br>page: Ḥarī ṣan Dāfid | Harry (h > ḥ) + son of (English son; it sounds like ṣan, the sun) + father: David (v > f) | man | `hari san dafid` |
| **Harī san Awin**<br>page: Ḥarī ṣan Awin | Harry (h > ḥ) + son of (English son; it sounds like ṣan, the sun) + father: Owen | man | `hari san awin` |
| **Dāfid san Thūmās al-Kābtin**<br>page: Dāfid ṣan Thūmās al-Kābtin | David (v > f) + son of (English son; it sounds like ṣan, the sun) + father: Thomas (th kept) + the captain | man | `dafid san thumas alkabtin` |
| **Fīra dawtar Jarī**<br>page: Fīra dawṭar Jarī | Vera + daughter of + father: Gary (g > j) | woman | `fira dawtar jari` |
| **Sāra dawtar Jarī ash-Shaydī**<br>page: Ṣāra dawṭar Jarī aš-Šaydī | Sarah + daughter of + father: Gary (g > j) + of Shade | woman | `sara dawtar jari ashshaydi` |
| **Ijrānt san Awin**<br>page: Ijrānṭ ṣan Awin | Grant (a vowel before the cluster) + son of (English son; it sounds like ṣan, the sun) + father: Owen | man | `ijrant san awin` |

#### The abyssal people (Ibisen) (Tabist; `tabist`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Tahelent tadawtt Adabid**<br>page: Tahelent tadawṭt Adabid | Helen + daughter of (feminine t-...-t) + father: David (v > b) | woman | `tahelent tadawtt adabid` |
| **Tagrayst tadawtt Afitar**<br>page: Tagrayst tadawṭt Afiṭar | Grace + daughter of (feminine t-...-t) + father: Peter (masculine a-, p > f) | woman | `tagrayst tadawtt afitar` |
| **Agari asan Atum**<br>page: Agari aṣan Aṭum | Gary (g kept) + son of (masculine a-) + father: Tom | man | `agari asan atum` |
| **Tafiyunt tadawtt Afawl**<br>page: Tafiyunt tadawṭt Afawl | Fiona + daughter of (feminine t-...-t) + father: Paul | woman | `tafiyunt tadawtt afawl` |
| **Tahelent tadawtt Adabid**<br>page: Tahelent tadawṭt Adabid | Helen + daughter of (feminine t-...-t) + father: David (v > b) | woman | `tahelent tadawtt adabid` |
| **Tahuft tadawtt Atum di Tashayt**<br>page: Tahuft tadawṭt Aṭum di Tašayt | Hope (p > f) + daughter of (feminine t-...-t) + father: Tom + at Shade | woman | `tahuft tadawtt atum di tashayt` |
| **Adabid asan Agari**<br>page: Adabid aṣan Agari | David (v > b) + son of (masculine a-) + father: Gary (g kept) | man | `adabid asan agari` |
| **Tamarit tadawtt Awin**<br>page: Tamarit tadawṭt Awin | Mary + daughter of (feminine t-...-t) + father: Owen | woman | `tamarit tadawtt awin` |

#### The Scyvoi (Borunsa) (Boruntun; `borunsa`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Fayırsıkayt Hopini** | fire + scythe + kopje + own, of (-nı / -ni, by harmony) |  | `fayirsikayt hopini` |
| **Sutonvilu Ashnı**<br>page: Sutonvilu Aşnı | stone + willow + ash + own, of (-nı / -ni, by harmony) |  | `sutonvilu ashni` |
| **Kip Fayırnı** | keep + fire + own, of (-nı / -ni, by harmony) |  | `kip fayirni` |
| **Goltvulf Hopini** | gold + wolf + kopje + own, of (-nı / -ni, by harmony) |  | `goltvulf hopini` |
| **Vilufilavır Sansunnı** | willow + flower + Sun (under Voth) + own, of (-nı / -ni, by harmony) |  | `vilufilavir sansunni` |
| **Ayırnsıtar Sansunnı** | iron + star + Sun (under Voth) + own, of (-nı / -ni, by harmony) |  | `ayirnsitar sansunni` |
| **Kin Sıkayt Ashnı**<br>page: Kin Sıkayt Aşnı | a war leader (king) + scythe + ash + own, of (-nı / -ni, by harmony) | chief,  | `kin sikayt ashni` |
| **Shif Suton Fayırnı**<br>page: Şif Suton Fayırnı | a headman Voth appoints (shiv) + stone + fire + own, of (-nı / -ni, by harmony) | headman,  | `shif suton fayirni` |

#### Jimjam (Jamṭōkku; `jimjam`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Ix Litz'i Faivu Firaidē**<br>page: Ix Litz'i Faivu Firaiḍē | she, said ish (written x, as the Maya wrote it): the woman's mark before her name (proposed) + Lizzie (z > tz') + 5 + Friday | woman | `ix litzi faivu firaide` |
| **Ix Mēri Siksu Firaidē**<br>page: Ix Mēri Siksu Firaiḍē | she, said ish (written x, as the Maya wrote it): the woman's mark before her name (proposed) + Mary + 6 + Friday | woman | `ix meri siksu firaide` |
| **Ah Biraiyan Thirī Sa'ardē**<br>page: Ah Biraiyan Tirī Sa'arḍē | he: the man's mark before his name (proposed) + Brian + 3 + Saturday | man | `ah biraiyan thiri saarde` |
| **Ah Robarttu Faivu Tyūsdē**<br>page: Ah Robarṭṭu Faivu Ṭyūsḍē | he: the man's mark before his name (proposed) + Robert (final stop doubled + u) + 5 + Tuesday | man | `ah robarttu faivu tyusde` |
| **Ix Litz'i Ten Mandē**<br>page: Ix Litz'i Ṭen Manḍē | she, said ish (written x, as the Maya wrote it): the woman's mark before her name (proposed) + Lizzie (z > tz') + 10 + Monday | woman | `ix litzi ten mande` |
| **Ah Thirī Mandē Filintu-Ai**<br>page: Ah Tirī Manḍē Filinṭu-Ai | he: the man's mark before his name (proposed) + 3 + Monday + flint + eye | noble, man | `ah thiri mande filintuai` |
| **Ah Siksu Sa'ardē Sumōkku-Tūtthu**<br>page: Ah Siksu Sa'arḍē Sumōkku-Ṭūttu | he: the man's mark before his name (proposed) + 6 + Saturday + smoke + tooth | noble, man | `ah siksu saarde sumokkututthu` |
| **Ah Robarttu Faivu Mandē kauntavan**<br>page: Ah Robarṭṭu Faivu Manḍē kaunṭavan | he: the man's mark before his name (proposed) + Robert (final stop doubled + u) + 5 + Monday + count-man: a day-keeper (canon) | daykeeper, man | `ah robarttu faivu mande kauntavan` |

#### Dilihan (Izani and the Count) (Izani (Dilihan) + the Count; `dilihan`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Jorja Mazon Ten Sandē**<br>page: Jorja Mazon Ṭen Sanḍē | George + mason (s between vowels > z, uh > o) + 10 + Sunday | man | `jorja mazon ten sande` |
| **Viktar Milar Ilevan Mandē**<br>page: Viktar Milar Ilevan Manḍē | Victor + miller + 11 + Monday | man | `viktar milar ilevan mande` |
| **Gualtar Botman Ten Mandē**<br>page: Gualtar Botman Ṭen Manḍē | Walter (canon) + boatman (t not between vowels: unvoiced) + 10 + Monday | man | `gualtar botman ten mande` |
| **Izabel Fixar Nain Vensdē**<br>page: Izabel Fixar Nain Vensḍē | Isabel + fisher + 9 + Wednesday | woman | `izabel fixar nain vensde` |
| **Viktoria Soljar Tū Firaidē**<br>page: Viktoria Soljar Ṭū Firaiḍē | Victoria + soldier + 2 + Friday | woman | `viktoria soljar tu firaide` |
| **Istivon Soljar Faivu Firaidē**<br>page: Istivon Soljar Faivu Firaiḍē | Stephen + soldier + 5 + Friday | man | `istivon soljar faivu firaide` |
| **Tomas Ondar Tartīn Tarsdē**<br>page: Tomas Ondar Tarṭīn Tarsḍē | Thomas + hunter + 13 + Thursday | man | `tomas ondar tartin tarsde` |
| **Komandar Viktoria Tartīn Vensdē**<br>page: Komandar Viktoria Tarṭīn Vensḍē | commander: the old form (the court says kmandar) + Victoria + 13 + Wednesday | noble, woman | `komandar viktoria tartin vensde` |

#### Korona: names in the Hum (Hām; `hum`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Len** | rain |  | `len` |
| **Té-tā** | tepui; table + star |  | `teta` |
| **Kǒ-káu** | gold + cloud |  | `kokau` |
| **Kāi-wǒ** | sky + water |  | `kaiwo` |
| **Sān-lǒ** | sun + road |  | `sanlo` |
| **Té-wǒ** | tepui; table + water |  | `tewo` |
| **Sān-sōn** | sun + song |  | `sanson` |
| **Sōn-sān** | song + sun |  | `sonsan` |

#### The Tungangs (Tungang; `tungang`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Uan Akroyd** | Owen (long o > ua) + Ackroyd | man | `uan akroyd` |
| **Ruaz Sutcliff o Loj Sicks** | Rose + Sutcliffe + of + Lodge Six | woman | `ruaz sutcliff o loj sicks` |
| **Ruaz Burrawuth o Loj Sicks** | Rose + Butterworth (t between vowels > r) + of + Lodge Six | woman | `ruaz burrawuth o loj sicks` |
| **Uan Eeron o Loj Thurty-Wun** | Owen (long o > ua) + Heaton (h lost, t > r) + of + Lodge Thirty-One | man | `uan eeron o loj thurtywun` |
| **Berry Ramzborrom o Loj Sicks** | Betty + Ramsbottom + of + Lodge Six | woman | `berry ramzborrom o loj sicks` |
| **Jua Aworth o Loj Sicks** | Joe + Haworth + of + Lodge Six | man | `jua aworth o loj sicks` |
| **Ruaz Burrawuth o Loj Sicks** | Rose + Butterworth (t between vowels > r) + of + Lodge Six | woman | `ruaz burrawuth o loj sicks` |
| **Arry Olroyd o Loj Thurty-Wun** | Harry (h lost) + Holroyd (h lost) + of + Lodge Thirty-One | man | `arry olroyd o loj thurtywun` |

#### The Fellgangs and the Travellers (Fell speech (+ Kimr loans); `fellgang`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Nell o' Peer's** | Nellie + of (the father's: Northern 'Ellen o' Jack's') + father: Peter (fell: the -a fallen too) + 's | woman | `nell o peers` |
| **Juan Drova** | Joan + the drovers | woman | `juan drova` |
| **Ros Fowla** | rose (Kimr) + the Fowlers (canon) | woman | `ros fowla` |
| **Arr Kradz** | Harry + the Kradz: dark said backwards (canon) | traveller, man | `arr kradz` |
| **Fern Fam Rainu** | fern (Kimr Ffern, the ff plain in fell mouths) + mammoth-long: Kimr Famth, the end fallen + the charge: Kimr Rainw | raider, man | `fern fam rainu` |
| **Jak Fer** | Jack + bold, and greedy: Kimr Fer | raider, man | `jak fer` |
| **Mag Thair** | Maggie + wolf-true: Kimr Ddair, dd as th | raider, woman | `mag thair` |
| **Irra Uan Rainu** | a hero of the Deeds: Kimr Hirw, the h lost (canon irras) + Owen + the charge: Kimr Rainw | hero, man | `irra uan rainu` |

#### The Glaziers of Opal Valley (Glazier speech; `glaziers`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Arthā Pīrā-ab**<br>page: Arṭhā Pīrā-ab | Arthur + father: Peter (Tungang Peera, said Xanadui) + of (the father) | man | `artha piraab` |
| **Ruāj Ārod-ab**<br>page: Ruāj Āroḍ-ab | Rose (Ruaz, z > j) + father: Harold (Arowd) + of (the father) | woman | `ruaj arodab` |
| **Uã Arthā-ab**<br>page: Uã Arṭhā-ab | Owen (Uan, the final n nasal) + father: Arthur + of (the father) | man | `ua arthaab` |
| **Ruāj Uã-ab Lampā** | Rose (Ruaz, z > j) + father: Owen (Uan, the final n nasal) + of (the father) + lamp-man | woman | `ruaj uaab lampa` |
| **Dijī Pīrā-ab**<br>page: Ḍijī Pīrā-ab | Edie + father: Peter (Tungang Peera, said Xanadui) + of (the father) | woman | `diji piraab` |
| **Nelī Arthā-ab**<br>page: Nelī Arṭhā-ab | Nellie + father: Arthur + of (the father) | woman | `neli arthaab` |
| **Ārod Pīrā-ab Lampā**<br>page: Āroḍ Pīrā-ab Lampā | Harold (Arowd) + father: Peter (Tungang Peera, said Xanadui) + of (the father) + lamp-man | man | `arod piraab lampa` |
| **Dijī Ārod-ab**<br>page: Ḍijī Āroḍ-ab | Edie + father: Harold (Arowd) + of (the father) | woman | `diji arodab` |

#### The Khaayken (the Yetis) (Khaayken; `khaayken`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Aays Paayarken** | ice + the Fire (clan) + of: -ken after every vowel, outside the harmony (the owner, 2026-11-30, as canon Khaayken) |  | `aays paayarken` |
| **Boor-lheek Ïstoonken** | war + lake + the Stone (clan) + of: -ken after every vowel, outside the harmony (the owner, 2026-11-30, as canon Khaayken) |  | `boorlheek istoonken` |
| **Ruut-aays Lheekken** | root + ice + the Lake (clan) + of: -ken after every vowel, outside the harmony (the owner, 2026-11-30, as canon Khaayken) |  | `ruutaays lheekken` |
| **Muung-biing Lheekken**<br>page: Muuŋ-biiŋ Lheekken | moon + wind + the Lake (clan) + of: -ken after every vowel, outside the harmony (the owner, 2026-11-30, as canon Khaayken) |  | `muungbiing lheekken` |
| **Muung Beerken**<br>page: Muuŋ Beerken | moon + the Bear (clan) + of: -ken after every vowel, outside the harmony (the owner, 2026-11-30, as canon Khaayken) |  | `muung beerken` |
| **Lheek Ïstoonken** | lake + the Stone (clan) + of: -ken after every vowel, outside the harmony (the owner, 2026-11-30, as canon Khaayken) |  | `lheek istoonken` |
| **Ïstoon Lheekken** | stone + the Lake (clan) + of: -ken after every vowel, outside the harmony (the owner, 2026-11-30, as canon Khaayken) |  | `istoon lheekken` |
| **Khaay Chiip Ïstoon Lheekken** | High Chief (canon) + stone + the Lake (clan) + of: -ken after every vowel, outside the harmony (the owner, 2026-11-30, as canon Khaayken) | chief,  | `khaay chiip istoon lheekken` |

#### The Talovolci (and a Vrivolcos) (Talovolci; `talovolci`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Cloda** | cloud + -a: a woman | woman | `cloda` |
| **Virorixa** | fire + queen | woman | `virorixa` |
| **Spirlostarrorix sunos Starros** | spiral + star + king (from right): a man + son (of) + father: star | man | `spirlostarrorix sunos starros` |
| **Lixtorixa** | light + queen | woman | `lixtorixa` |
| **Ixa** | high + -a: a woman | woman | `ixa` |
| **Lixtorix** | light + king (from right): a man | man | `lixtorix` |
| **Spirlorix** | spiral + king (from right): a man | man | `spirlorix` |
| **Piita Starra** | Peter (Dalab low) + star + -a: a woman | vrivolci, woman | `piita starra` |

#### The Eternal State (Eternian (Mã-wè); `eternian`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Mò Lise** | Moore + Elizabeth (the syllable before the stress lost) | woman | `mo lise` |
| **Brã Zõ** | Brown + Joan | woman | `bra zo` |
| **Yõ Ròze** | Young + Rose | woman | `yo roze` |
| **Kĩ Lise** | King + Elizabeth (the syllable before the stress lost) | woman | `ki lise` |
| **Kate Hèle** | Carter + Helen | woman | `kate hele` |
| **Bèke Zõ** | Baker + Joan | woman | `beke zo` |
| **Wòke Mère** | Walker + Mary | woman | `woke mere` |
| **Lumino Adrian Vance** | the Luminous (the court title) + an Ancient name, unworn: the Heirs speak English | heir, man | `lumino adrian vance` |

#### Farside (Farside; `farside`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Grĩ Lise** | Green + Elizabeth | woman | `gri lise` |
| **Wòqe Lise** | Walker + Elizabeth | woman | `woqe lise` |
| **Li Ède** | Lee + Edward | man | `li ede` |
| **Wòqe Hèle** | Walker + Helen | woman | `woqe hele` |
| **Qace Robe** | Carter + Robert | man | `qace robe` |
| **Wu Hèle** | Wood + Helen | woman | `wu hele` |
| **Hòu Dane**<br>page: Hòu Ɗane | Hall + Daniel (d drawn inward) | man | `hou dane` |
| **Hòu Pice** | Hall + Peter | man | `hou pice` |

#### The Yusar (Yusar avoidance speech; `yusar`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Pach** | Patch, a nickname |  | `pach` |
| **Aulnai (Linkar Brukhol)** | night owl > owlnight, worn + Caroline > Linecaro, worn + Holbrook > Brookhol |  | `aulnai linkar brukhol` |
| **Walfa Watbrij** | firewall > wallfire, worn + Bridgewater > Waterbridge, worn |  | `walfa watbrij` |
| **Pach Filsum** | Patch, a nickname + Summerfield > Fieldsummer, worn |  | `pach filsum` |
| **Yusup (Anmer Wudhol)** | superuser > usersuper, worn: the name the Yusar took for themselves + Maryanne > Annemary, worn + Hollywood > Woodholly, worn |  | `yusup anmer wudhol` |
| **Bodki Smitblak** | keyboard > boardkey, worn + Blacksmith > Smithblack, worn |  | `bodki smitblak` |
| **Ziro Wudhol** | Zero, a nickname + Hollywood > Woodholly, worn |  | `ziro wudhol` |
| **Kihot (Betliz Wudhol)** | hotkey > keyhot + Elizabeth > Bethliza, worn + Hollywood > Woodholly, worn |  | `kihot betliz wudhol` |

#### The Hayrant (Hayrant (Utari-Kuran); `hayrant`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Hay-timpar Kep-kuran** | high + timber + Kep-Kotan + clan |  | `haytimpar kepkuran` |
| **Timpar-hueru Cink-kuran** | timber + whale + Cink-Kotan + clan |  | `timparhueru cinkkuran` |
| **Terenca-korut Cink-kuran** | stranger + gold + Cink-Kotan + clan |  | `terencakorut cinkkuran` |
| **Hueru-sutar Timpar-kuran** | whale + star + timber + clan |  | `huerusutar timparkuran` |
| **Kanopi-hueru Sheritu-kuran** | canopy (the lost arcology) + whale + Sheritu + clan |  | `kanopihueru sheritukuran` |
| **Paip Timpar-kuran** | five + timber + clan |  | `paip timparkuran` |
| **Terenca Kep-kuran** | stranger + Kep-Kotan + clan |  | `terenca kepkuran` |
| **Sip-hom Timpar-kuran** | ship + home + timber + clan |  | `siphom timparkuran` |

#### The northern traders (Matok) (Matok; `matok`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Liman Roda** | Lee (capital Li + man) + Road | woman | `liman roda` |
| **Gudu Golda** | good + Gold | woman | `gudu golda` |
| **Viliamu Machu** | William (Jamṭōkku, the length worn) + the Price | man | `viliamu machu` |
| **Viliamu Toku** | William (Jamṭōkku, the length worn) + the Talker: a bargainer | man | `viliamu toku` |
| **Wudu Toku** | Wood (capital Wu, a vowel after it) + the Talker: a bargainer | man | `wudu toku` |
| **Wudu Roda** | Wood (capital Wu, a vowel after it) + Road | man | `wudu roda` |
| **Viliamu Pepa** | William (Jamṭōkku, the length worn) + Paper: a permit-man | man | `viliamu pepa` |
| **Viliamu Raida** | William (Jamṭōkku, the length worn) + the Raider | man | `viliamu raida` |

#### The Shumari (Shumari; `shumari`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Sutōnun Āsharu-ra**<br>page: Suṭōnun Āšaru-ra | stone (house) + Arthur (th > š) + Hearth-Caste (from lot / folk) | man | `sutonun asharura` |
| **Pāyaru Gurēsu-ra** | fire (house) + Grace + Hearth-Caste (from lot / folk) | woman | `payaru guresura` |
| **Shirubun Saimon-ra**<br>page: Širubun Ṣaimon-ra | silver (house) + Simon + Hearth-Caste (from lot / folk) | man | `shirubun saimonra` |
| **Gēdu-shu Saimon**<br>page: Gēdu-šu Ṣaimon | a Giant (Free Giant) + Sword-Caste (from sir) + Simon | sword, man | `gedushu saimon` |
| **Gurudun Mēri-shu**<br>page: Gurudun Mēri-šu | gold (house) + Mary + Sword-Caste (from sir) | sword, woman | `gurudun merishu` |
| **Robātu-ko** | Robert + Ordeal-Cadet (from kid) | cadet, man | `robatuko` |
| **Shomassu-ko**<br>page: Šomassu-ko | Thomas (geminate ss) + Ordeal-Cadet (from kid) | cadet, man | `shomassuko` |
| **Āsharu-no**<br>page: Āšaru-no | Arthur (th > š) + Outlander (from none) | outsider, man | `asharuno` |

#### The Painted Men (Payntja-Tuka; `paintedmen`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Yanta-tuka Rrita-Kulipa-ngka** | hand + talk + at Red Cliff hold (canon) |  | `yantatuka rritakulipangka` |
| **Kurlta Rrita-Kulipa-ngka** | gold + at Red Cliff hold (canon) |  | `kurlta rritakulipangka` |
| **Kulipa-tjarra Tjarlta-Liyka-ngka** | cliff + star + at Salt Lake (canon) |  | `kulipatjarra tjarltaliykangka` |
| **Winta Tjũna-Rringka-ngka** | wind + at the Stone Ring (canon) |  | `winta tjunarringkangka` |
| **Watjarra-payarra Tjarlta-Liyka-ngka** | water + fire + at Salt Lake (canon) |  | `watjarrapayarra tjarltaliykangka` |
| **Pulata-tjarra Tjũna-Rringka-ngka** | blood + star + at the Stone Ring (canon) |  | `pulatatjarra tjunarringkangka` |
| **Payarra-tuka Tjũna-Rringka-ngka** | fire + talk + at the Stone Ring (canon) |  | `payarratuka tjunarringkangka` |
| **Tuka-tjun Tjũna-Rringka-ngka** | talk + sun + at the Stone Ring (canon) |  | `tukatjun tjunarringkangka` |

#### The Kimr (Kimr tog; `kimr`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Ffern Llan Mamth** | fern + clan + the Mammoth |  | `ffern llan mamth` |
| **Byrn Fwl Llan Krag** | burn + bull: a bull's strength + clan + Krag (a founding hero) |  | `byrn fwl llan krag` |
| **Ffern Lib Ddair Llan Krag** | fern + glyptodont: guarding + dire wolf: loyalty + clan + Krag (a founding hero) |  | `ffern lib ddair llan krag` |
| **Sdorm Ddair Llan Krag** | storm + dire wolf: loyalty + clan + Krag (a founding hero) |  | `sdorm ddair llan krag` |
| **Darg Llan Mamth** | dark + clan + the Mammoth |  | `darg llan mamth` |
| **Hyrd Llan Dair** | herd + clan + the Wolf |  | `hyrd llan dair` |
| **Ros Hawrog Rainw** | rose + the Aurochs: kingship + woolly rhino: the charge | king,  | `ros hawrog rainw` |
| **Hirw Darg Rainw Fer** | hero: the dead, carried + dark + woolly rhino: the charge + bear: boldness | hero,  | `hirw darg rainw fer` |

#### Low-Ria (the Western Dynasty) (Rīwa-Tōka (Low-Ria); `lowria`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Pēgi Kulāną Wīną** | Peggy (High Kwēgi) + clan (cl- broken, the n a nasal) + Wind | woman | `pegi kulana wina` |
| **Bili Kulāną Wīną** | Billy (High Gwili) + clan (cl- broken, the n a nasal) + Wind | man | `bili kulana wina` |
| **Simą Kulāną Āmpala** | Simon (High Siwona) + clan (cl- broken, the n a nasal) + Amber | man | `sima kulana ampala` |
| **Pōla Kulāną Āmpala** | Paul (High Kwōla) + clan (cl- broken, the n a nasal) + Amber | man | `pola kulana ampala` |
| **Furąka Kulāną Wīną** | Frank (High Hwulanka) + clan (cl- broken, the n a nasal) + Wind | man | `furaka kulana wina` |
| **Mēbala Kulāną Āmpala** | Mabel (High Wēgwala) + clan (cl- broken, the n a nasal) + Amber | woman | `mebala kulana ampala` |
| **Rūlha Kulāną Sinēka**<br>page: Rūła Kulāną Sinēka | Ruth (High Lūhla) + clan (cl- broken, the n a nasal) + Serpent (the Uktena) | woman | `rulha kulana sineka` |
| **Mīko Fulōra Kulāną Wīną** | high-king (canon) + Flora, fl- broken (High Hwalōla) + clan (cl- broken, the n a nasal) + Wind | noble, woman | `miko fulora kulana wina` |

#### High-Ria (the Eastern Dynasty) (Līwa-Tōga (High-Ria); `highria`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Kwīda Ani-Sinēka** | Peter: p > kw, t > d (Low Pīta) + the Serpent people | man | `kwida anisineka` |
| **Lōgwada Ani-Gwēla** | Robert: r > l, b > gw (Low Rōbata) + the Bear people (Low Bēra) | man | `logwada anigwela` |
| **Lōgwada Ani-Gwāda** | Robert: r > l, b > gw (Low Rōbata) + the Bird people (Low Bāda) | man | `logwada anigwada` |
| **Lōgwada Ani-Gwāda** | Robert: r > l, b > gw (Low Rōbata) + the Bird people (Low Bāda) | man | `logwada anigwada` |
| **Kwēgi Ani-Dīla** | Peggy (Low Pēgi) + the Deer people (Low Dīra) | woman | `kwegi anidila` |
| **Tōwa Ani-Gwāda** | Tom (Low Tōma) + the Bird people (Low Bāda) | man | `towa anigwada` |
| **Kwōla Ani-Gwēla** | Paul (Low Pōla) + the Bear people (Low Bēra) | man | `kwola anigwela` |
| **Wīko Gwili Ani-Gwāda** | high-king (Low Mīko, m > w) + Billy (Low Bili) + the Bird people (Low Bāda) | noble, man | `wiko gwili anigwada` |

#### Külaneva (Arc Head and the zealous Ikki) (Külaneva-keel; `kulaneva`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Heleena Toonila** | Helena + stone + land: a farmstead house name, -la / -lä by harmony | woman | `heleena toonila` |
| **Liisu Hillilä** | Lizzie + hill + land: a farmstead house name, -la / -lä by harmony | woman | `liisu hillila` |
| **Markku Hillilä** | Mark (the final k doubled + u) + hill + land: a farmstead house name, -la / -lä by harmony | man | `markku hillila` |
| **Reesi Toonila** | Grace (gr- > r) + stone + land: a farmstead house name, -la / -lä by harmony | woman | `reesi toonila` |
| **Ranki Piiltilä of the Reet-Kilti** | Frank (fr- > r) + field (f > p) + land: a farmstead house name, -la / -lä by harmony + great guild, worn Finnic (gr- > r, g > k, a final d > t + i): re-derived from the kit's Estonian Suurgild (the owner, 2026-11-30) | merchant, man | `ranki piiltila of the reetkilti` |
| **Tuomas Rissilä of the Reet-Kilti** | Thomas (long o > uo) + bridge + land: a farmstead house name, -la / -lä by harmony + great guild, worn Finnic (gr- > r, g > k, a final d > t + i): re-derived from the kit's Estonian Suurgild (the owner, 2026-11-30) | merchant, man | `tuomas rissila of the reetkilti` |
| **Mersi Piiltilä** | Mercy + field (f > p) + land: a farmstead house name, -la / -lä by harmony | zealot, woman | `mersi piiltila` |
| **Truuti Toonila** | Truth (tr- > t, th > t, + i) + stone + land: a farmstead house name, -la / -lä by harmony | zealot, man | `truuti toonila` |

#### Mo-Veche and the Skeleton Ikki (Sumi-Tōka) (Sumi-Tōka (Low-Ria / Külaneva); `sumitoka`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Taweti Milila** | David (Taaveti) + mill-land (Millilä) | man | `taweti milila` |
| **Rosi Pilila** | Rose (Roosi) + field-land (Piiltilä) | woman | `rosi pilila` |
| **Wilami Wutila** | William (Külaneva Viljami, said Rian) + wood-land (Vuutila) | man | `wilami wutila` |
| **Taweti Milila** | David (Taaveti) + mill-land (Millilä) | man | `taweti milila` |
| **Viljami Pilila** | William (Külaneva, unshortened) + field-land (Piiltilä) | skeleton, man | `viljami pilila` |
| **Kēti Rukila Kulāną Bēra** | Kate (Keetti) + brook-land (Ruukila) + clan + Bear | skeleton, woman | `keti rukila kulana bera` |
| **Tuomas Rukila** | Thomas (Külaneva) + brook-land (Ruukila) | skeleton, man | `tuomas rukila` |
| **Toka-Eltari Mālha Wutila**<br>page: Toka-Eltari Māła Wutila | talk-elder: a bilingual patrician (Rian tōka + elder, Külaneva elteri said Rian; re-derived from the kit's tooka-vanemad) + Martha (Low-Ria) + wood-land (Vuutila) | noble, woman | `tokaeltari malha wutila` |

#### The Mōlü-che (Mōlu-Dungu (and the ground-thump); `moluche`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Ōldümōlü [pung-pung · tik]** | old + mole: the lineage + the Mole lineage figure + a tap |  | `oldumolu pungpung tik` |
| **Trongütōnü [pung-tik · pung]** | strong (str- > tr) + stone (st- > t) + the Stone lineage figure + a stamp |  | `trongutonu pungtik pung` |
| **Trongütōnü [pung-tik · tik]** | strong (str- > tr) + stone (st- > t) + the Stone lineage figure + a tap |  | `trongutonu pungtik tik` |
| **Dīpütōnü [pung-tik · rrr · pung]** | deep (a final consonant takes ü) + stone (st- > t) + the Stone lineage figure + a roll, a beat, a stamp |  | `diputonu pungtik rrr pung` |
| **Ōldüōrü [pung-pung-pung · pung]** | old + ore + the Ore lineage figure + a stamp |  | `olduoru pungpungpung pung` |
| **Pīta Ōrü [pung-pung-pung · tik]** | Peter (a Rian name, from the bond-vault trade) + ore + the Ore lineage figure + a tap | keeper,  | `pita oru pungpungpung tik` |
| **Māri Tōnü [pung-tik · rrr · pung]** | Mary (Rian) + stone (st- > t) + the Stone lineage figure + a roll, a beat, a stamp | keeper,  | `mari tonu pungtik rrr pung` |
| **Lōdü Dakürūtü [pung-rrr · tik]** | lord: a clan head, re-derived from the kit's Mapudungun lonko + dark + root + the Root lineage figure + a tap | chief,  | `lodu dakurutu pungrrr tik` |

#### The Yonni spear-queens (Yonni-Zāg; `yonni`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Vilam Selēna-sōnna** | William (w > v) + Selena + son (of): from son, the n doubled (nn) | man | `vilam selenasonna` |
| **Fenēlofa of the Sfīra-Tāmga** | Penelope (p > f) + the elder twin (-a; her sister takes -ē) + the spear brand | woman | `fenelofa of the sfiratamga` |
| **Khōfa of the Khōra-Tāmga** | Hope (h > kh, p > f) + the elder twin (-a; her sister takes -ē) + the river brand | woman | `khofa of the khoratamga` |
| **Vilam Zāra-sōnna** | William (w > v) + Zara + son (of): from son, the n doubled (nn) | man | `vilam zarasonna` |
| **Viktōra Sfīra-Brēka** | Victoria + the elder twin (-a; her sister takes -ē) + Spear-Breaker (sp > sf) | woman | `viktora sfirabreka` |
| **Khāna of the Sfīra-Tāmga** | Hannah: a Rian name (Low-Ria Hāna) said Yonni, h > kh + the spear brand | rian, woman | `khana of the sfiratamga` |
| **Khārth-Kandē Venda Sfīra-Brēka** | Hearth-Queen (canon) + Wendy (w > v) + the elder twin (-a; her sister takes -ē) + Spear-Breaker (sp > sf) | queen, woman | `kharthkande venda sfirabreka` |
| **Venda Lōni-Bōrna** | Wendy (w > v) + Lone-Born: a seer, not born a twin (canon) | seer, woman | `venda loniborna` |

#### Dzagh-Vardzi (thin rules) (Vardzi-Ena; `dzagh`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Dzēni Khōpr-tsoni** | Jane + of the Copper house | woman | `dzeni khoprtsoni` |
| **Dāvidi Khōpr-tsoni** | David + of the Copper house | man | `davidi khoprtsoni` |
| **Rōbērti Khōpr-tsoni** | Robert + of the Copper house | man | `roberti khoprtsoni` |
| **T'omasi Dzēd-tsoni** | Thomas + of the Jade house | man | `tomasi dzedtsoni` |
| **P'īt'eri Āirn-tsoni** | Peter (ejectives) + son of the Iron house (proposed -tsoni, from son) | man | `piteri airntsoni` |
| **Rōzi Khōpr-tsoni** | Rose + of the Copper house | woman | `rozi khoprtsoni` |
| **T'omasi Āirn-tsoni** | Thomas + son of the Iron house (proposed -tsoni, from son) | man | `tomasi airntsoni` |
| **Rōbērti Khōpr-tsoni** | Robert + of the Copper house | man | `roberti khoprtsoni` |

#### The Frogmen (thin rules) (croak-roots; `frogmen`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Trrmiah** | pillar + the great one |  | `trrmiah` |
| **Jrrmk** | great chorus + wash |  | `jrrmk` |
| **Srrmt** | fen + small |  | `srrmt` |
| **Krrml** | east chorus + silk |  | `krrml` |
| **Vrrmt** | reed + small |  | `vrrmt` |
| **Srrmiah** | fen + the great one |  | `srrmiah` |
| **Grrmk** | deep + wash |  | `grrmk` |
| **Drrmk** | sleep + wash |  | `drrmk` |

#### The Coyote Men (Hām (Coyote nations); `coyote`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Sōn-tā Kām-Hau** | song + star + a nation (canon) |  | `sonta kamhau` |
| **Sān-kāi Lōk-Hau** | sun + sky + a nation (canon) |  | `sankai lokhau` |
| **Sí-sai Sī-Hau** | ship + the giant + a nation (canon) |  | `sisai sihau` |
| **Lǒ-win Hām-Hau** | road + wind + a nation (canon) |  | `lowin hamhau` |
| **Len-kāi Kām-Hau** | rain + sky + a nation (canon) |  | `lenkai kamhau` |
| **Kǒ-sai Hām-Hau** | gold + the giant + a nation (canon) |  | `kosai hamhau` |
| **Sān-win Tōng-Hau** | sun + wind + a nation (canon) |  | `sanwin tonghau` |
| **Té-lǒ Sī-Hau** | tepui; table + road + a nation (canon) |  | `telo sihau` |

#### Xanadu's colour Orders (Xanadui (the colour Orders); `orders`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Barādhar Phalem, of the Beacon**<br>page: Barādar Phalem, of the Beacon | brother (br- broken, th > d) + flame + the Order of the signal fires | man | `baradhar phalem of the beacon` |
| **Barādhar Satorm, of the Violet Storm**<br>page: Barādar Saṭorm, of the Violet Storm | brother (br- broken, th > d) + storm + the martial Order | man | `baradhar satorm of the violet storm` |
| **Barādhar Rūt, of the Viridian Thought**<br>page: Barādar Rūṭ, of the Viridian Thought | brother (br- broken, th > d) + root + the Order of the tea and the mind | man | `baradhar rut of the viridian thought` |
| **Barādhar Āi, of the Flashing Eye**<br>page: Barādar Āi, of the Flashing Eye | brother (br- broken, th > d) + eye + the Order of seeing | man | `baradhar ai of the flashing eye` |
| **Sisatar Lāit, of the Flashing Eye**<br>page: Sisaṭar Lāiṭ, of the Flashing Eye | sister (st broken) + light + the Order of seeing | woman | `sisatar lait of the flashing eye` |
| **Barādhar Rūt, of the Viridian Thought**<br>page: Barādar Rūṭ, of the Viridian Thought | brother (br- broken, th > d) + root + the Order of the tea and the mind | man | `baradhar rut of the viridian thought` |
| **Sisatar Āi, of the Flashing Eye**<br>page: Sisaṭar Āi, of the Flashing Eye | sister (st broken) + eye + the Order of seeing | woman | `sisatar ai of the flashing eye` |
| **Sisatar Phalem, of the Beacon**<br>page: Sisaṭar Phalem, of the Beacon | sister (st broken) + flame + the Order of the signal fires | woman | `sisatar phalem of the beacon` |

#### The Lizardmen (thought-signs (rendered); `lizardmen`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Cold-Sun, Morning caste, eleventh body** | a thought-sign + the Makers + an old mind |  | `coldsun morning caste eleventh body` |
| **Slow-Ember, High-Noon caste, fifth body** | a thought-sign + the Line warriors |  | `slowember highnoon caste fifth body` |
| **Inward-Spiral, Dusk caste, fourth body** | a thought-sign, as their script reads + the Interpreters, between minds |  | `inwardspiral dusk caste fourth body` |
| **Cold-Sun, Low-Sun caste, fourth body** | a thought-sign + the Drovers |  | `coldsun lowsun caste fourth body` |
| **Slow-Ember, High-Noon caste, eleventh body** | a thought-sign + the Line warriors + an old mind |  | `slowember highnoon caste eleventh body` |
| **Long-Hiss, Low-Sun caste, fifth body** | a thought-sign + the Drovers |  | `longhiss lowsun caste fifth body` |
| **Coiled-Root, Dusk caste, third body** | a thought-sign + the Interpreters, between minds + reborn twice |  | `coiledroot dusk caste third body` |
| **Coiled-Root, Dawn caste, fifth body** | a thought-sign + the Tenders, of the hatchlings |  | `coiledroot dawn caste fifth body` |

#### The Screamers ((no speech); `screamers`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Kassandra of the Howl-Culm brood** | the old name (Yonni) + a brood (canon) |  | `kassandra of the howlculm brood` |
| **Pitr Valtrsn of the Howl-Culm brood** | the old name (Republic) + a brood (canon) |  | `pitr valtrsn of the howlculm brood` |
| **Uan Eeron of the Howl-Culm brood** | the old name (Tungang) + a brood (canon) |  | `uan eeron of the howlculm brood` |
| **Kassandra of the Rust-Skull brood** | the old name (Yonni) + a brood (canon) |  | `kassandra of the rustskull brood` |
| **Pitr Valtrsn of the Scald-Mist brood** | the old name (Republic) + a brood (canon) |  | `pitr valtrsn of the scaldmist brood` |
| **Ix Mēri of the Scald-Mist brood** | the old name (Jimjam) + a brood (canon) |  | `ix meri of the scaldmist brood` |
| **Ḥarī ṣan Awin of the Scald-Mist brood** | the old name (Dasrī) + a brood (canon) |  | `hari san awin of the scaldmist brood` |
| **Ḥarī ṣan Awin of the Rust-Skull brood** | the old name (Dasrī) + a brood (canon) |  | `hari san awin of the rustskull brood` |

#### The Hush-Kin (Handspeak (sign names, glossed); `hushkin`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Brushes-Brow** | a sign name |  | `brushesbrow` |
| **Fist-Opens** | a sign name |  | `fistopens` |
| **Two-Rising** | a sign name: two fingers lifted |  | `tworising` |
| **Bell-Under-Hand (Sutiru-Kuran)** | a sign name: the 440 bell + the Still-Clan: what the Utari-Kuran call them (canon) |  | `bellunderhand sutirukuran` |
| **Two-Rising (Sutiru-Kuran)** | a sign name: two fingers lifted + the Still-Clan: what the Utari-Kuran call them (canon) |  | `tworising sutirukuran` |
| **Fist-Opens** | a sign name |  | `fistopens` |
| **Thumb-Over-Heart** | a sign name |  | `thumboverheart` |
| **Fist-Opens** | a sign name |  | `fistopens` |

#### The Sasquatch ((no speech: the neighbours' names); `sasquatch`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Long-Stride** |  |  | `longstride` |
| **Owd Shaggy** | old shaggy: what the Fellgangs call one |  | `owd shaggy` |
| **Long-Stride** |  |  | `longstride` |
| **Grey-Back** | what traders at the Silent Moot call one |  | `greyback` |
| **Grey-Back** | what traders at the Silent Moot call one |  | `greyback` |
| **Biiŋ-Beer** | wind-bear (Khaayken) |  | `biingbeer` |
| **Quartz-Hand** | for the quartz tallies it brings to the Moot |  | `quartzhand` |
| **Ïsnoo-Beer** | snow-bear: what the Khaayken call one |  | `isnoobeer` |

#### Drum and Torus (thin) (Vinvolk / Rinkvolk (THIN); `drumtorus`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Margret Dekmann of the Vinvolk** | Margaret + deck-man: a house of the Drum + of Drum (canon) | woman | `margret dekmann of the vinvolk` |
| **Vendi Vintmann of the Rinkvolk** | Wendy + wind-man + of Torus (canon) | woman | `vendi vintmann of the rinkvolk` |
| **Margret Rinkmann of the Rinkvolk** | Margaret + ring-man: a house of the Torus + of Torus (canon) | woman | `margret rinkmann of the rinkvolk` |
| **Valter Vintmann of the Vinvolk** | Walter (w > v) + wind-man + of Drum (canon) | man | `valter vintmann of the vinvolk` |
| **Vendi Rinkmann of the Rinkvolk** | Wendy + ring-man: a house of the Torus + of Torus (canon) | woman | `vendi rinkmann of the rinkvolk` |
| **Vreda Rinkmann of the Vinvolk** | Freda + ring-man: a house of the Torus + of Drum (canon) | woman | `vreda rinkmann of the vinvolk` |
| **Vredrik Tendermann of the Rinkvolk** | Frederick (f > v) + tender-man: a house of the Tenders (canon niche) + of Torus (canon) | man | `vredrik tendermann of the rinkvolk` |
| **Hennrik Tendermann of the Rinkvolk** | Henry + tender-man: a house of the Tenders (canon niche) + of Torus (canon) | man | `hennrik tendermann of the rinkvolk` |

#### Tiguantin (thin) (Tiguantin (THIN); `tiguantin`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Puli of Chakipunku** | Polly + a highland place (proposal) | woman | `puli of chakipunku` |
| **Kilara of Qoripata** | Clara (cl- broken) + a highland place (proposal) | woman | `kilara of qoripata` |
| **Pitir of Qoripata** | Peter (e > i) + a highland place (proposal) | man | `pitir of qoripata` |
| **Pirank of Qoripata** | Frank (f > p, fr- broken) + a highland place (proposal) | man | `pirank of qoripata` |
| **Kilara of Qoripata** | Clara (cl- broken) + a highland place (proposal) | woman | `kilara of qoripata` |
| **Pirank of Umapampa** | Frank (f > p, fr- broken) + a highland place (proposal) | man | `pirank of umapampa` |
| **Rupirtu of Umapampa** | Robert (b > p, o > u) + a highland place (proposal) | man | `rupirtu of umapampa` |
| **Rupirtu of Qoripata** | Robert (b > p, o > u) + a highland place (proposal) | man | `rupirtu of qoripata` |

#### The Timpar-Kuran (thin) (Timpar-Kuran (THIN); `timpar`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Hay-timpar of Repen-K'uran** | high + timber + the raven clan |  | `haytimpar of repenkuran` |
| **Sip-hay of the Timpar-K'uran** | ship + high + the timber-clans (canon) |  | `siphay of the timparkuran` |
| **Sip-hay of Sida-K'uran** | ship + high + the cedar clan |  | `siphay of sidakuran` |
| **Sutar-k'orut of Sida-K'uran** | star + gold + the cedar clan |  | `sutarkorut of sidakuran` |
| **Hay-timpar of the Timpar-K'uran** | high + timber + the timber-clans (canon) |  | `haytimpar of the timparkuran` |
| **Sutar-hay of Sida-K'uran** | star + high + the cedar clan |  | `sutarhay of sidakuran` |
| **Terenca of Sida-K'uran holder of the Repen-K'urest** | stranger + the cedar clan + the Raven Crest (crest > k'urest, the cluster broken) | noble,  | `terenca of sidakuran holder of the repenkurest` |
| **K'orut of Repen-K'uran holder of the Hueru-K'urest** | gold + the raven clan + the Whale Crest | noble,  | `korut of repenkuran holder of the huerukurest` |

#### The Nazari (thin) (Old Nazari (THIN); `nazari`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **Sūsanu Nazāru**<br>page: Ṣūsanu Nazāru | Susan + a Nazari (canon) | woman | `susanu nazaru` |
| **Tūmasu Nazāru**<br>page: Ṭūmasu Nazāru | Thomas + a Nazari (canon) | man | `tumasu nazaru` |
| **Dābidu Nazāru** | David (v > b, + u) + a Nazari (canon) | man | `dabidu nazaru` |
| **Sūsanu Nazāru**<br>page: Ṣūsanu Nazāru | Susan + a Nazari (canon) | woman | `susanu nazaru` |
| **Pītaru Nazāru**<br>page: Pīṭaru Nazāru | Peter + a Nazari (canon) | man | `pitaru nazaru` |
| **Sāra Nazāru**<br>page: Ṣāra Nazāru | Sarah + a Nazari (canon) | woman | `sara nazaru` |
| **Rubartu Nazāru** | Robert + a Nazari (canon) | man | `rubartu nazaru` |
| **Tūmasu Nazāru**<br>page: Ṭūmasu Nazāru | Thomas + a Nazari (canon) | man | `tumasu nazaru` |

#### Monsters and revenants ((titles); `monsters`)

| Name | Built from | Who | Search as |
|---|---|---|---|
| **the Seven-Mask Chorus** | what it is |  | `the sevenmask chorus` |
| **an Accretion-Ring Djinn** | what it is |  | `an accretionring djinn` |
| **a Crusher-Thrall** | what it is |  | `a crusherthrall` |
| **a Spliced Harvester** | what it is |  | `a spliced harvester` |
| **the Seven-Mask Chorus** | what it is |  | `the sevenmask chorus` |
| **the Pharaonic Reliquary-Lich, once Celeste Okonkwo-Hale** | a lich + the Ancient name it bore | revenant,  | `the pharaonic reliquarylich once celeste okonkwohale` |
| **the Alchemical Rebreather-Lich, once Celeste Okonkwo-Hale** | a lich + the Ancient name it bore | revenant,  | `the alchemical rebreatherlich once celeste okonkwohale` |
| **the Revenant Heir, once Evelyn Strand** | a dead Heir walking + the Ancient name it bore | revenant,  | `the revenant heir once evelyn strand` |

#### The Fleet-born (cFlīt-qBōn) (the existing `tools/names/crook_ria.py`, seed 1)

| Name | Built from |
|---|---|
| **xDrift xBrōd-qDaiv** | Drift of Broad-Dive |
| **ɓKīl-qBrain ɗTaid-ɗRīf** | Keel-Brine of Tide-Reef |
| **xKant-ɓKēbl qTrens-xWots** | Current-Cable of Trench-Watch |
| **ɓKant-qTrens cFlīt-ɗRīf** | Current-Trench of Fleet-Reef |
| **cTaid-cSwel qSmelt-cHōld** | Tide-Swell of Smelt-Hold |
| **cWēk-xFōm ɓKīl-ɗMāk** | Wake-Foam of Keel-Mark |

#### The Shore-kin (the existing `tools/names/crook_ria.py`, seed 1)

| Name | Built from |
|---|---|
| **Jīn-Sīla Byssus-Hand** | eternian+fleetborn_creole; metal-sill (golden sea-silk spinner) |
| **Kōpa-Flīt Sill-Salt** | hueru+fleetborn_creole; copper-fleet (intertidal solar salt-panner) |
| **Rība Paktong-Tally** | fleetborn_creole; river (white-copper customs weigher) |
| **Pāla Clamp-Watcher** | ria; palisade (ash-clamp & kelp-kiln tender) |
| **Sēk-Kāskē Kauri-Saw** | eternian+hueru; stone-cascade (Agathis/Araucaria spar sawyer) |
| **Sōra-Āmpala Half-Diver** | hueru+ria; salt-shore-amber (intertidal pearl & pinna free-diver) |

<!-- /samples -->

## 7. Questions for the owner

*Revised 2026-11-30. Settled since the first draft: Jimjam's Maya layer, the subjects' Latin-to-French wear, the Fellgangs' Kimr loans, the
Yusar's handles, the Rian, Külaneva, Yonni and Mōlü-che briefs (all now drafted in section 3, each detail still a proposal), and the rivers held.*

**Where and how** (settled 2026-11-30)
1. ~~Where the module lives~~ **`core/names/` (`KNAMES`)**, a new core module: the drawing code and its Godot twin by hand, each culture's
   record generated from `tools/names/<tongue>.py`.
2. ~~Which spelling players see~~ **The typed spelling** (digraphs, vowel marks kept) on labels, inspectors and dialogue; the tongues page keeps
   its own spelling for the lore; search and sort use the key.
3. ~~The tongues page~~ **Yes, once agreed**: each new rule set (Jimjam's Maya layer, the longer Mã-wè, the Rian correspondences, Külaneva,
   Sumi-Tōka, the Mōlü-che thump) gets its tab or table on `lore/tongues-of-krator.html`, which stays the one source the name scripts check
   against.

**Each culture's structure** (settled 2026-11-30)
4. ~~Gender~~ **As drafted**: the word-name peoples' names carry no gender; the rest are gendered by their source. **A Shumari daughter may win
   *-šu* only through the Ordeal**, which is open to daughters as to sons.
5. ~~The two stocks~~ **Both stocks for the Chichani and the Beast Riders**: worn Ancient names for commoners and the camps, word-compounds for
   warriors, riders, priests and the houses.
6. ~~The invented structures~~ **Changed:** the Hykkousoi to **city and deme** (the father in *-is*, no houses, the gene-lab suffixes dropped);
   Xanadu to **two names, no surname** (family names only for the Sultan's line and the merchant houses); Yuni **keeps the office-door families
   for the oligarchs and gives everyone else a clipped Ancient surname**; the Tungangs to **a Northern family name, the loj only away from
   home**. **Kept as drafted:** the Republic's *-sn / -dotr*, the Eternian family name first, Voth's clans and houses, the Dasrī and Tabist son and
   daughter words.
7. ~~Canon forms~~ **The rules widened**: learned Hykkousik keeps *j* (the common speech has *z*); Khaayken *-ken* follows every vowel.
8. ~~Dalab~~ **Priests take lab titles** (*Doctor Margaret*, *Supervisor Thomas*); the Giants are named by batch.
9. ~~Dilihan and the Islanders~~ **Both yes**: Dilihan's people carry the birth-day; Islander names pass down from the grandparents.

**Peoples still without rules** (settled 2026-11-30)
10. ~~The nameless~~ **Lizardmen**: one name per mind, its caste as a time of day (Dawn to Midnight), its body count. **Screamers** keep the
    captive's old name; **Hush-Kin** sign names, glossed; **Sasquatch** the neighbours' names.
11. ~~The Orders~~ **Both**: the Monks of History take chroniclers' names and the near and far eastern sages'; the colour Orders take names
    from their colour and teaching, in Xanadui.
12. ~~Tongues not yet written~~ **Thin rules, flagged**, redone when each tongue is written (Drum and Torus, Tiguantin, the Timpar-Kuran, the
    Nazari drafted; Korona's home tongues, the Hill People and the Arch Tribes wait for their people to be decided).
13. ~~Monsters~~ **Titles**, with the old Ancient name kept by the liches and revenant Heirs.

**New with the first revision** (settled 2026-11-30)
14. ~~Boruntun's typed spelling~~ ***ı* stays** in the typed spelling; the search key reads it as *i*.
15. ~~The kits' real-world words~~ **Re-derive them from English.** Done for the words the names use (*Reet-Kilti*, *Toka-Eltari*, *Gürētü*,
    *Wātü*, *Lōdü*); the kits' own lexicons and sheets (`kits/kulanewa`, `kits/molu-che`) are a separate task (section 8).
16. ~~The Rian reach~~ **The Mōlü-che and the Spear-Queens** carry Rian names too; the Hill People and the Arch Tribes do not.
17. ~~Sumi-Tōka~~ **The name stands**; Mo-Veche speaks it fully, the Skeleton Ikki is bilingual.
18. ~~The Yonni~~ **As drafted**, and the epic bynames are **earned by a deed**.
19. ~~The Mōlü-che~~ **The lineage figure is the father's.**
20. ~~Jimjam's lords~~ **Every noble** bears a calendar name.
21. ~~How long the lists~~ **About 150 given names per sex** for Iziz, Voth, the Republic, Xanadu, Dalab, the Islanders and the Eternian State,
    **60-80** for the rest, and every clan, house and loj on record.

**All twenty-one questions are settled.** New questions will come up as the tongue scripts are written (section 9).

## 8. Found on the way (not fixed here)

- `tools/scale-model/smodel/river_names.py`'s `TONGUE_LEXICON` does not follow the tongues page: its Vothic stems are German (*Shvarts*, *Vayt*),
  its Izani list has a katakana *クラウン* for crown, its Islander stems are real Māori words (*Moana*, *Rā*), and its Hykkousik spellings are
  not the page's (*Sthoun* for *astoun*). The river names on the scale model come from it. The tongue scripts proposed here could regenerate
  those stems. **On hold** (the owner, 2026-11-30) until the tongues are settled.
- `godot/skywatch/sw_sim_layer.gd` (Skywatch's 720-citizen sim) has its own first names, real Tamil, Indian and Tibetan names, and Jamṭōkku-style
  surnames: a parallel list that does not follow Jamṭōkku's rules. It would take `KNAMES` when the module exists.
- **The kits' real-world words** (the owner, 2026-11-30: re-derive them from English): `kits/kulanewa/src/26k-kit.js` `KL_LEXICON`
  (real Estonian: *Suur-Neva*, *Musta-Jõgi*, *Helme-Koski*, *kivi-ait*, *Suurgild*, *Vanemad*, *Maleva*...) and `kits/molu-che` (real Mapudungun:
  *fütra*, *kō*, *lonko*, *ülmen*, *-che*, *-mapu*, *-we*, *Mōlu-Dungu* itself). Each change reaches those kits' sheets and every build that
  bundles them, so it waits until the machine has room for the rebuilds.
- `core/charactermodels/data/peoples.json` has an empty `named_characters` list: the canon individuals (Mav, Tzintzun, Jathroklēs, Vinzenda IX,
  Lu-Tze...) could go there.

## 9. Next

The questions are settled. To make the full lists:
1. Write the English source lists once, shared by every script: about 150 Ancient given names per sex with their respellings, and the words
   by meaning (sun, stone, claw...), so the same name is worn every tongue's way and can be compared across them.
2. Write the tongue scripts (`tools/names/<tongue>.py`), each with its `TABLE` of the tongues page's own examples, starting from `izani.py` and
   `sikau.py`; the demo's hand-written forms become each script's checked examples.
3. Generate the full records into `core/names/` (settled: question 1), with `10-names-core.js` moved there from the demo, its GDScript twin
   `knames.gd` on `krand.gd`, and `golden.json` vectors for both engines.
4. Add the agreed rules to `lore/tongues-of-krator.html` (settled: question 3), so the scripts check against the page.
5. Review a sample of each full list with the owner, then wire the sim (`SIM.populate`) and the crowds (section 5).
