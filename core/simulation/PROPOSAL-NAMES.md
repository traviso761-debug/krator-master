# Names for the sim's people: a proposal (2026-11-29)

The owner: *"build a list of names and naming rules for the sim npcs, respecting the tongues of krator page and culture lore to
derive names from the rules of each language and its particular culture. ... write a proposal and demo me a few names from each
culture before we expand the lists."*

This is that proposal, with a demo. Nothing is wired into the sim, the crowds or any page. The demo generator is in
`tools/names/people/`, and its samples are in section 6 and in `core/simulation/NAMES-SAMPLES.md` (`node tools/names/people/demo.js write`
redraws both). **Every rule below marked *proposed* is mine, not lore, and waits on the owner.** The questions are in section 7.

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
  Iziz, the Republic, the Hykkousoi, Xanadu, Yuni, Dalab, the Dasrī and Tabist, Jimjam, the Tungangs, the Shumari, the Eternians' Heirs.
- **Words of the tongue** (claw, star, the Throne), put together by the tongue's own grammar. These are for the peoples who name by what a person is
  or did: the Kimr (deeds, in the taking mutation), the Beast Riders (two words, like their tribes), the Borunsa (Turkic word-names),
  the Islanders, the Khaayken, the Talovolci (Gaulish compounds), the Zeijani (Akkadian sentence names), the Painted Men, the Eternian
  subjects (Chinese-style paired syllables), Korona's Hum.

**The structure around the given name comes from the culture**: house, clan, patronym, caste, birth-day, loj number, title. Where the
lore says how a people is organised, its names follow that; where it says nothing, I have proposed a structure from the tongue's
grammar (its word for *son*, its genitive, its harmony) and marked it.

## 2. Every culture, its tongue and its people

The sim's actors carry a `culture` (SCHEMA.md, `actors.json`) and factions a `culture` (`factions.json`); the crowd builder draws by people
(`core/charactermodels/data/peoples.json`, 52 peoples). The naming culture is a third key, because one people can name two ways (Dalab's
priests and peasants) and two peoples can name one way (Yuni and the Geomancers). **Rules** says how sure the tongue's rules are: *page*
(a tab on the tongues page), *kimr* (`lore/kimr-tongue.md`), *thin* (a line in CROOK-RIA-SCOPE.md or a kit lexicon), *none*.

| Naming culture (demo id) | People (`peoples.json` id) | Tongue | Rules | Given names from | Around them |
|---|---|---|---|---|---|
| `izani` | `izani` (and the Talei of Talia, the veterans' colonies) | Izani | page | Ancient names | trade, home town; houses (Duxun, Marxal); da- epithets; freedmen *-ani* |
| `republic` | `iron_republic` | Hajlandsk + Izani layer | page | Ancient names | *-sn* / *-dotr* patronym; Legion-cant byname; officer families keep Izani names |
| `freeclans` | `rustic_clansmen` | Hajlandsk (no Izani layer) | page | Ancient names + clan words | patronym and *Čin X* clan (the nine are canon); *Brøkn-Čin* for outlaws |
| `chichani` | `chichani`, `voth_arcologies` (in part) | Vothic | page | words (two roots, as *Tzintzun*) | *dha X* clan; houses: *tzin / dotrh* + father + seat in *-tzan*; slaves *hlev* |
| `riders` | `beast_riders` | Tł'aai (Council) | page | words (two, as the tribes) | the tribe with *-in / -ün*; the royal line Izani names, *Maabin* |
| `hykkousoi` | `hykkousoi` | Hykkousik | page | Ancient names; learned register | house = founder + *-oi*; city; the learned *-klēs* |
| `islanders`, `islanders_w` | `islanders`, `ring_sea_mariners` (in part) | Sikau (east), Hikau (west) | page | words | *o* (belonging) + father or home island |
| `xanadu` | `xanadu`, `xanadu_expats` (in part) | Xanadui | page | Ancient names | father in *-ab*; *Sar-* honorific; merchant houses (canon) |
| `yuni` | `yuni`, `geomancers` | Yuni speech | page | Ancient names, clipped *-o / -i* | clipped trades; oligarch families named for an office door |
| `historians` | `historians` | the Historians' English | page | names in religion | *Brother / Sister*, the house |
| `dalab` | `dalabites`, `giants` | high and low tongue | page | priests: the staff's names whole; others: Ancient names, creole | *Da-* + trade; Giants by batch (*proposed*) |
| `zeijani` | (none yet) | Zeijani | page | words: sentence names | *ṣinim / dāṭarum* + father |
| `ashnomads` | (none yet) | ash nomad (Andarū) | page | the same, softened | *sini / dātaru* + father |
| `dasri` | `dasri`, `catch_twins_caravaneers`, `northern_pass_caravaneers` (?) | Dasrī | page | Ancient names | *ṣan / dawṭar* + father; a laqab in *al-* |
| `tabist` | `tabisti` | Tabist | page | Ancient names, gender-wrapped | *aṣan / tadawṭt* + father; home |
| `borunsa` | (Scyvoi: none yet) | Boruntun | page | words | the clan's brand with *-nı / -ni*; *Kin*, *Şif* |
| `jimjam` | `jimjam` | Jamṭōkku | page | Ancient names | the birth-day: Thirteen number + Week name |
| `hum` | (Korona's tepui tribes: none yet) | Hām | page | Hum syllables | none known: home names not on record |
| `coyote` | `coyote_men` | Hām (Coyote nations) | page | Hum syllables | the nation, *-Hau* |
| `tungang` | `tungang` | Tungang | page | Ancient names | the job; the loj by number |
| `fellgang` | `fellgangs` | Fell speech; the Travellers' cant | page | Ancient names, worn further | *o' father's*; the family by its work; Travellers' families backwards |
| `glaziers` | `glaziers` | Glazier speech | page | Tungang names said Xanadui | father in *-ab*; the job |
| `khaayken` | `khaayken` | Khaayken | page | words | the clan with *-kan / -ken*; *Khaay Chiip* |
| `talovolci` | `talovolci`, `free_giants` | Talovolci | page | words: Gaulish compounds | *-orix / -os* (men), *-a / -orixa* (women); *sunos / doxtera* + father |
| `eternian` | `eternian` | Mã-wè; the Heirs' English | page | subjects: paired syllables; Heirs: Ancient names whole | family syllable first; *Lumino* |
| `farside` | `eternian` (Farside) | Farside | page | the same, with clicks | |
| `yusar` | `yusar` | Yusar avoidance speech | page | Ancient names, halves swapped | a swapped surname; the segment |
| `hayrant` | `hayrant`, `timpar_kuran` (?) | Utari-Kuran (Hayrant) | page | words | the clan in *-kuran* |
| `matok` | `bandits` (dam basins), traders | Matok | page | home names worn to Matok | a road name |
| `shumari` | (none yet) | Shumari | page | Ancient names | house first; **caste on every name**: *-šu*, *-ra*, *-ko*, *-no* |
| `paintedmen` | `painted_men` | Payntja-Tuka | page | words | the hold in *-ngka* |
| `kimr` | `kimr` | Kimr tog | kimr | small names (words) | taken names in the mutation; *Llan X*; *Hirw* for the dead |
| (existing) | `cflit_qbon`, `shore_kin`, `hueru_kuran` | Fleet-born clicks; Shore-kin creole; Hueru-Kuran | thin, with a generator | | `tools/names/crook_ria.py`, `41-fcove-names.js`: kept as they are |
| `lowria`, `highria` | (Ria: none yet) | Rīwa-Tōka, Līwa-Tōga | thin | Ancient names | clan (*proposed*); *Mīko* |
| `kulaneva` | (none yet) | Külaneva-keel | thin | Ancient names, Finnic | a river-town house name |
| `moluche` | (none yet) | Mōlu-Dungu | thin | words | *Lonko* |
| `yonni` | `yonni` | Yonni-Zāg | thin | Ancient names + words | the brand; the Lone-Born |
| `dzagh` | (none yet) | Vardzi-Ena | thin | Ancient names | the house in *-tsoni* (*proposed*) |
| `frogmen` | `frogmen` | croak-roots | thin | croak-roots | none |
| none | `lizardmen`, `screamers`, `hush_kin`, `sasquatch` | no spoken names | none | | section 3.5 |
| none | `tiguantin` | (no tongue yet: Quechua-flavoured place names only) | none | | question 7.11 |
| by home culture | `captives_and_arena`, `hazmat_and_trades`, `ring_sea_mariners`, `bandits`, `xanadu_expats`, `northern_pass_caravaneers` | | | | cross-cutting: each person named by the culture they were born to (section 3.6) |
| none | `ancients_valley`, `valley_mutants`, `cyber_liches`, `cyberliches`, `extraplanar` | | | | monsters and revenants: a title, not a name (question 7.12) |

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

**Talia, Dilihan, Shell, Nusidi.** Izani names. Dilihan's old-fashioned Izani with Jimjam loans (LORE 6.2) suggests its people may also
carry a Jimjam birth-day (question 7.6).

### 3.2 The south-west: Voth and its neighbours

**The Chichani of Voth (Vothic).** Purépecha meets Dunmer: *s- > tz*, *st- > tzh*, *sp > ph*, *sk > kh*, *sl > hl*, *tr > ch*, *str > chh*, *sh > s*,
*ch, j > sh*, *f, w > v*, final *r > rh*, unstressed syllables lost. The one canon name, *Tzintzun*, is two worn roots, son + sun, so a
**given name is a compound of two roots** from the sacred and martial words (*Tzunphir* sun-spear, *Khaivairh* sky-fire). The Chichani have
clans (LORE 6.12: clan compounds at Shim, a kingsmoot, an Ancestry canton of family tombs). **Structure (*proposed*):** a commoner is name and
*dha* + the clan's emblem (*Thontzun dha Thon*); a house adds *tzin* (son of) or *dotrh* (daughter of, from *daughter*) and the father, then
the seat in *-tzan*, "realm of" (*Vlemvorh dotrh Chhongsil Shimtzan*). Vothic names are **not gendered** in the demo, as Purépecha names
are not; the gender shows only in *tzin / dotrh* (question 7.2). **Slaves** (Nazarites, Wingmen, Agropolitans; *Blïtrit* thralls in
`peoples.json`) are given a one-word thing-name, *hlev* (slave), and the owner's clan: *Hlip hlev dha Khul* (*proposed*). An **outsider** is
*Auhlandarh* said in full, *au'hla* as an insult: an outsider's Vothic nickname carries it. Tzintzun himself is a title the priests gave; no
one else may be named for the sun and the son together (*proposed*).

**Drum and Torus (the Vinvolk and the Rinkvolk).** Each has its own dialect, an Izani name and a Vothic one (LORE 6.12). Their dialect is not
on the tongues page; until it is, they name as Chichani clients (question 7.11).

**The Shumari.** Akkadian and Japanese: emphatics, *th > š*, *l > r*, clusters broken by *u*, geminate stops, mimation worn to *-n*. **Caste is
grammar and therefore in every name** (canon): Sword-Caste *-šu*, Hearth-Caste *-ra*, Ordeal-Cadet *-ko*, Outlander *-no*. **Structure:** house
first, Japanese order, then the given name with its caste (*Gurudun Mēri-šu*); a cadet has no house until the Ordeal, only *-ko*
(*Robātu-ko*), and the *-ko* is struck and *-šu* given when he survives it; escaped Nazari cadets are *Nazāru-ko*, Free Giants of the
Sword-Caste *Gēdu-šu* (canon). The Ordeal takes "sons": whether daughters are Hearth-Caste for life, or may be *-šu* by birth, is question 7.2.

**Dalab.** Two tongues, two ways of naming. **The priests** speak our English and descend from the lab's staff, so they keep **the staff's
full names, given name and surname, unchanged** (*Priest Daniel Marsh*), a lineage anyone can read (*proposed*). **Everyone else** speaks the
low tongue: *th > t, d*, *s* lost before a stop, final clusters cut, *h* lost, *v > b*, *-er > -a*, the article fused as *da-*. A peasant is
a low-tongue given name and *Da-* + trade (*Piita Dasmit*, Peter the Smith; the fused article is the surname, as *Dalab* is "the lab").
**The Giants**, made in the Halls, are named by batch and number in the low tongue (*Batch Tri-Tu*) (*proposed*; question 7.7).

**The Frogmen** (Dalab's clients): croak-roots (*Jrrm-*, *Krrm-*, `PROPOSAL-NORTH-DALAB-FROGMEN.md`) with a tail and the gloss an outsider
gives them. Thin.

### 3.3 The Ring Sea, the Throne and the north

**The Hykkousoi (Hykkousik).** English gone Greek: *ai > y*, *oa, oo > ou*, *f > ph*, *ð > v*, *sh > s*, *ch > kh*, *j > z*, *w > ou*,
geminates, *-oi* for a people. Given names are the Ancients' names worn so (*Symon*, *Zouseph*, *Khlouē*). **Structure (*proposed*):** a house is
its founder's name with *-oi*, "the Josephs" (*Khlouē ve Zousephoi*), on the model of *Hykkousoi* and *Scyvoi*; or the city (*of Tēthys*).
**The learned register**: as *Jathroklēs* lengthens Jethro with *-klēs* "glory", the elected and the rich lengthen theirs with forms taken
from the drowned gene-lab's records, which they took for a noble tongue: *-klēs*, and (*proposed*) *-gēn*, *-plast*, *-sōm*. Note the canon
keeps *J* in *Jathroklēs* where the common rule has *j > z* (question 7.4).

**The Ring Sea Islanders (Sikau east, Hikau west).** English gone Polynesian: every syllable open, voiced stops gone, clusters gone; the west
turns *s > h*, *l > r*. `tools/names/sikau.py` already wears English roots to Sikau for the hamlets; the demo's words are its output.
**Structure (*proposed*):** a given name is one or two words (*Pelelīfi*, pearl-reef); then *o*, the "of" of belonging (kin, island, the ship you
crew; canon grammar), and the father or the home island (*Līfi o Lei*, *Pelelīfi o Kautoa*). A sailor may be named *o* his ship. Ancestor
shrines (LORE 6.17) suggest names are passed from grandparents (question 7.8). **Borrowings:** the west shore lives among Hykkousoi and
Zeijani and borrows from both (canon: *akono*, *retu*); those loans may be names there too (*Retu o Rai*).

**The Zeijani of Dhelv.** Babylonian and Cappadocian: emphatics, *θ > š*, *ð > z*, *f, v > p, b*, *h > ḫ*, case endings in harmony, verb last.
**Structure (*proposed*):** Akkadian names are sentences ("Sin has given a brother"), and Zeijani has the pieces: a subject in *-um / -im*, a
past verb in *-d-*: *Šrūnum-ḫiddu*, "the Throne hid (her)". Then *ṣinim* (son, canon cognate) or *dāṭarum* (daughter) and the father.

**The ash nomads (Andarū).** The same names with the brothers' differences (canon): emphatics softened, *w > m*, the final *-m* lost
(*Māru-gēbdu sini Šrūnu*).

**The Throne's mixed towns.** Zey'danin is mostly Islander, with Chichani settlers and a Hykkousoi quarter (canon); Hook is a third Hukoa, a
quarter Chichani, with Hykkousoi, freed slaves and an Izani garrison. Each person is named by the culture of their household; a mixed
town adds a small chance of a neighbour's given name said in the household's own sounds (section 4.4).

**The Khaayken (the Yetis).** English gone Siberian: *h > kh*, long vowels, *k > q* by back vowels, harmony, *s-* clusters take *ï-*, *l- > lh*,
*f > p*, *w > b*, final *-n > ŋ*. **Structure (*proposed*):** a given name of one or two words (*Muuŋ-biiŋ*, moon-wind) and the clan in *-kan /
-ken*, "of", by harmony. Canon *Khaayken* has *-ken* after a back vowel, against the harmony: an old fixed form, or the rule is *-ken*
everywhere (question 7.4). The High Chief is *Khaay Chiip*.

**The Eternal State.** Three speeches, three ways. **Subjects** (Mã-wè) wore English to single syllables said in pairs, as spoken Chinese did,
so **their names are Chinese-shaped** (*proposed*): a one-syllable family name worn from an Ancient surname (Wood > *Wu*, Lee > *Li*, King > *Kĩ*,
Young > *Yõ*), first, and a paired given name of two syllables (*Wu Gou-wò*, gold-water). The halo counts lineage and intermarriage is
forbidden, so the family syllable matters. **The True Heirs** speak the Ancients' English and remember the Cataclysm: their names are
**Ancient names, unworn** (*Lumino Adrian Vance*), and their subjects never say them (no one asks an Heir a question). **Farside** names are the
capital's with the clicks (*Qĩ Cu-wè*). **The Yusar** never say a word whole near a Listener, and the swapped compound "stuck": their names are
**Ancient names with the halves swapped** (*Sonjack Smithblack*: Jackson Blacksmith), and they say *one*, never *I*.

**Hayrant (the Utari-Kuran chain).** Ainu-shaped: no voiced stops, *l > r*, clusters broken, the verb last. A given name of one or two words
and the clan in *-kuran* (*Hueru-sutar Timpar-kuran*). Hueru-Kuran whalers already have names in `41-fcove-names.js`; Timpar-Kuran houses
feud over **crest titles**, which would be their names' third part (question 7.11).

**Matok (the northern traders).** A sound survives if two of the three parent tongues have it, so a trader's home name is worn to Matok
(Izani *Rroberta* > *Robata*) and given a road name (*Viliamu Toku*, William the Talker).

**Jimjam (Jamṭōkku).** Dravidian sounds: retroflex *ṭ ḍ*, a final consonant takes *-u* and a stop doubles, clusters split by an echo vowel,
*w > v*. Given names are the Ancients' names so worn, and come out Tamil-sounding (*Robarṭṭu*, *Paṭirikku*, *Gerēsu*). **Structure
(*proposed*):** Jimjam reads a person's fitness from their birth-day (canon), so a person carries the **birth-day as a byname**: the Thirteen's
number and the Week's name (*Viliyam Fōr Manḍē*, William Four Monday), with a birth-mark where one applies (*Hiḍḍanu*, the hidden child).
In the sim the birth-day would be the actor's real birth-day in the Count, not a draw (section 5).

### 3.4 The south-east, the deserts and the Rift

**Yuni.** Australian a thousand years on: clipped, *-o / -i*, *day > dai*, *r* gone after a vowel, *t > d* between vowels. Given names are the
Ancients' names clipped the Australian way (*Robbo*, *Shazza*, *Kaidi*); a commoner adds a clipped trade (*Gazza Brikki*, *Belli Chippi*). The
oligarch families who choose the Emmo are named (*proposed*) for **the office doors their founders held**, as *Emmo* is "Emeritus" from the
oldest office doors: *of the Regi* (Registrar), *of the Libbo* (Library). The Geomancers are culturally Yuni and name the same way.

**The Monks of History.** The most careful English in the crater. The one monk on record is *Lu-Tze*, a monk's name from an Ancient book.
**Structure (*proposed*):** a monk takes a **name in religion from the Ancient record**: a chronicler or historian (*Brother Bede*, *Sister
Murasaki*) and the house (*of Longsong*). Oidong-born juniors address superiors with the Xanadui *Sar*.

**The Sultanate of Xanadu (Xanadui).** Nepali and Persian: retroflex *ṭ ḍ*, *f > ph*, *v, w > w*, *h > x*, *k > q* before *o u*, *z > j*, *s-*
clusters broken, final *-n* a nasal vowel, case suffixes. Given names are the Ancients' names so worn (*Ḍāniyal*, *Siṭīwã*, *Ḍejī*). **Structure
(*proposed*):** the father in the genitive suffix *-ab*, "of", where Persian has *-zāde* (*Wikṭar Ḍāniyal-ab*); a courtier takes *Sar-*; a
merchant gives the house (*the Golden Tears*, canon). Sultans take regnal numbers (*Rishtowar VII*, canon). The eight colour Orders' monks
would take names in religion (question 7.10).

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
Given names come out Lancashire-and-pit-country (*Peera*, *Arowd*, *Ruaz*). **Structure (*proposed*):** the job and the loj by its number
(*Uan Fiksa o Loj Fower*). No one is named or numbered **Nahn** (9), the number no one says (canon). "I and we" are one word: a Tungang
introduces the loj before themself.

**The Fellgangs and the Travellers.** Fell speech wears further (final consonants fall: *Peer*, *Arow*). **Structure (*proposed*):** the old
Northern byname *o' father's* (*Nell o' Peer's*), or the family by its work (canon families: the Fowlers, the Ice-cutters; trades: drovers,
pass-keepers, coppersmiths). The **Travellers** are known by family names, and in front of outsiders the family is said in the cant,
backwards (canon *Kradz*, dark; *proposed* *Nart*, *Keb*).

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

### 3.5 Thin tongues, and peoples with no spoken names

**The Crook and Ria coast.** `core/region/CROOK-RIA-SCOPE.md` gives one rule line each. The demo names them lightly, and they need rules
before full lists: **Low-Ria** (*th > ł*, open vowels, *-n* nasal: *Māła Kulāną Wīną*); **High-Ria** (no labials: *Kwīda Ani-Dīla*);
**Külaneva** (Finnic, with Rian loans: *Roosi Mustajõgi*); **Mōlü-che** (Mapuche-shaped compounds); **Yonni** (*sp, p > sf, f*, *h > kh*: twins and
the Lone-Born); **Dzagh-Vardzi** (Kartvelian dress, *-i*: *Dzordzi Āirn-tsoni*, with my *-tsoni* "son of"). **Fleet-born, Shore-kin and
Hueru-Kuran already have generators** (`tools/names/crook_ria.py`, `settlements/fleetborn-cove/src/41-fcove-names.js`); the proposal keeps
them and moves their data into the same record shape when the module is built (their samples are in section 6).

**No spoken names.** The **Lizardmen** are reborn with their memories, nearly silent, speaking by tonal hissing and projected thought; the
**Screamers** have no speech; the **Hush-Kin** sign; the **Sasquatch** have none. For these the record should hold what others call them, in
the speaker's own tongue (a Tungang says *Lizzad*), and, for the Lizardmen, one name per *mind*, kept across bodies, with the body's count
(*proposed*; question 7.9). The Hush-Kin's sign names would be glossed descriptions (*the one who taps twice*).

### 3.6 Across cultures: slaves, captives, outsiders, borrowings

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

`core/names/` would be a **new core module**; CLAUDE.md says to ask before writing one (question 7.1). The demo stands in
`tools/names/people/` until the owner says where.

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

| Name | Built from | Who |
|---|---|---|
| **Rroza de Uga** | Rose + of Hook | woman |
| **Istivon de Dilihan** | Stephen + of Dilihan | man |
| **Edguarda Ondar** | Edward (canon) + hunter | man |
| **Viktoria Farmar** | Victoria + farmer | woman |
| **Rroza Fixar** | Rose + fisher | woman |
| **Rricharda Duxun** | Richard + the duke's son (canon: Mav's house) | noble, man |
| **Rroza Aigeta** | Rose + high gate | noble, woman |
| **Jorja Loñdraivarani** | George + long driver + of (the people-suffix) | freed, man |

#### The Iron Republic (Hajlandsk (+ Izani); `republic`)

| Name | Built from | Who |
|---|---|---|
| **Pitr Valtrsn** | Peter + father: Walter + son (-son) | man |
| **Katrn Robrtdotr** | Katherine + father: Robert + daughter | woman |
| **Čim Pitrdotr** | Kim + father: Peter + daughter | woman |
| **Grjes Valtrdotr** | Grace + father: Walter + daughter | woman |
| **Harlt Grjegrsn** | Harold + father: Gregory + son (-son) | man |
| **Dvajt Jedvrtsn** | Dwight + father: Edward + son (-son) | man |
| **Vjendi Čevndotr** | Wendy + father: Kevin + daughter | woman |
| **Gualtar Aigeta** | Walter (Izani) + high gate | officer, man |

#### The Free Clans of Ardent (Hajlandsk (clans); `freeclans`)

| Name | Built from | Who |
|---|---|---|
| **Hjeln Valtrdotr Čin Torgo-Vulf** | Helen + father: Walter + daughter + canon | woman |
| **Čevn Robrtsn Čin Bjelsmidt** | Kevin + father: Robert + son + kin of the bell-smith (canon) | man |
| **Robrt Valtrsn Čin Torgo-Vulf** | Robert + father: Walter + son + canon | man |
| **Vulf Pitrsn Čin Jern-Hors** | wolf + father: Peter + son + kin of the iron horse (canon) | man |
| **Hjeln Valtrdotr Čin Bjelsmidt** | Helen + father: Walter + daughter + kin of the bell-smith (canon) | woman |
| **Viljm Grjegrsn Čin Torgo-Vulf** | William + father: Gregory + son + canon | man |
| **Čevn Grjegrsn Čin Bjelsmidt** | Kevin + father: Gregory + son + kin of the bell-smith (canon) | man |
| **Toms Brøkn-Čin** | Thomas + Broken-Kin: an outlawed band the clan denies (canon) | outlaw, man |

#### The Chichani of Voth (Vothic; `chichani`)

| Name | Built from | Who |
|---|---|---|
| **Vlem dha Phir** | flame + the Spear (clan) | man |
| **Phir dha Phir** | spear + the Spear (clan) | woman |
| **Tzunkhai dha Thon** | sun + sky + the Thorn (clan) | man |
| **Vairhtzun dha Tzhon** | fire + sun + the Stone (clan) | woman |
| **Vlemvorh dotrh Chhongsil Shimtzan** | flame + war + daughter of + father: strong-shield + Shim's realm: a house seated at Shim | noble, woman |
| **Silvlem dotrh Vorhthon Shimtzan** | shield + flame + daughter of + father: war-thorn + Shim's realm: a house seated at Shim | noble, woman |
| **Hlip hlev dha Khul** | Sleep + slave (from slave) + the Skull (clan) | slave, woman |
| **Ek Auhlandarh** | Egg + outlander (said in full: a plain fact) | outsider, woman |

#### The Beast Riders (Tł'aai; `riders`)

| Name | Built from | Who |
|---|---|---|
| **Istǫnaat' Ispaadarin** | stone + night + the Spider + of (-in / -ün, by harmony) |  |
| **Braat' Khaadshelün** | bright + the Hardshell + of (-in / -ün, by harmony) |  |
| **Tł'aaeribar Taagarin** | claw + river + the Tiger + of (-in / -ün, by harmony) |  |
| **Naat'khaad Naatbįin** | night + hard + the Nightwing + of (-in / -ün, by harmony) |  |
| **Eredgol Araptarin** | red + gold + the Raptor + of (-in / -ün, by harmony) |  |
| **Paarerę Taagarin** | fire + rain + the Tiger + of (-in / -ün, by harmony) |  |
| **Naat'gol Taagarin** | night + gold + the Tiger + of (-in / -ün, by harmony) |  |
| **Mav Maabin** | Maeve (Izani, canon) + of (-in / -ün, by harmony) | noble,  |

#### The Hykkousoi (Hykkousik; `hykkousoi`)

| Name | Built from | Who |
|---|---|---|
| **Timothi of Tēthys** | Timothy + of Tethys | man |
| **Zoi of Ys** | Joy + of Ys | woman |
| **Zouseph of Tēthys** | Joseph + of Tethys | man |
| **Klyv ve Pitaroi** | Clive + the Peters | man |
| **Khlouē ve Mykkeloi** | Chloe (the learned kh) + the Michaels | woman |
| **Phēth ve Klyvoi** | Faith + the Clives | woman |
| **Phiounasōm ve Mykkeloi** | Fiona + learned -some + the Michaels | noble, woman |
| **Pitarklēs ve Pitaroi** | Peter + learned -klēs, glory (canon: Jathroklēs) + the Peters | noble, man |

#### The Ring Sea Islanders, east shore (Sikau (east); `islanders`)

| Name | Built from | Who |
|---|---|---|
| **Naikolala o Te Tono** | night + coral + of (what one belongs to: kin, island, ship) + the Throne (east name) |  |
| **Līfi o Lei** | reef + of (what one belongs to: kin, island, ship) + father: rain |  |
| **Tūmutai o Ailana Tai** | storm + tide + of (what one belongs to: kin, island, ship) + Tide Island |  |
| **Tono o Osana** | dawn + of (what one belongs to: kin, island, ship) + father: ocean |  |
| **Sei o Lei** | sail + of (what one belongs to: kin, island, ship) + father: rain |  |
| **Faua o Osana** | flower + of (what one belongs to: kin, island, ship) + father: ocean |  |
| **Leisei o Te Tono** | rain + sail + of (what one belongs to: kin, island, ship) + the Throne (east name) |  |
| **Pelelīfi o Kautoa** | pearl + reef + of (what one belongs to: kin, island, ship) + Kautoa |  |

#### The Ring Sea Islanders, west shore (Hikau (west); `islanders_w`)

| Name | Built from | Who |
|---|---|---|
| **Hana o Nai** | sun + of + father: night |  |
| **Retu o Hīti** | lamp (Zeijani lētum) + of + father: sweet |  |
| **Tūmupere o Te Hī Rini** | storm + pearl + of + the Ring Sea |  |
| **Ohana o Rīfi** | ocean + of + father: reef |  |
| **Retu o Rai** | lamp (Zeijani lētum) + of + father: light |  |
| **Akono o Hāka** | harbour-master (Hykkousik arkhōn) + of + father: shark |  |
| **Tai o Pere** | tide + of + father: pearl |  |
| **Tūmutono o Heitanini** | storm + dawn + of + Zey'danin |  |

#### The Sultanate of Xanadu (Xanadui; `xanadu`)

| Name | Built from | Who |
|---|---|---|
| **Roj Ḍewiḍ-ab** | Rose + father: David + of (the father: a patronym in the case ending) | woman |
| **Ḍāyanā Siṭīwã-ab** | Diana + father: Stephen + of (the father: a patronym in the case ending) | woman |
| **Śerī Xarolḍ-ab** | Sherry + father: Harold + of (the father: a patronym in the case ending) | woman |
| **Wikṭar Ḍāniyal-ab** | Victor + father: Daniel + of (the father: a patronym in the case ending) | man |
| **Sārā Siṭīwã-ab** | Sarah + father: Stephen + of (the father: a patronym in the case ending) | woman |
| **Ḍejī Xarolḍ-ab** | Daisy + father: Harold + of (the father: a patronym in the case ending) | woman |
| **Sar-Xannā Ḍāniyal-ab** | the honorific (from sir) + Hannah + father: Daniel + of (the father: a patronym in the case ending) | noble, woman |
| **Wikṭoriyā Rer Ḍiwāijar-āl** | Victoria + the Rare Devisers (canon) | merchant, woman |

#### Yuni (and the Geomancers) (Yuni speech; `yuni`)

| Name | Built from | Who |
|---|---|---|
| **Gazza Brikki** | Gary + brickie: a bricklayer | man |
| **Mikki Wofi** | Michael + wharfie: a dock hand | man |
| **Shazza Servo** | Sharon + a Geomancer pump hand (canon servo) | woman |
| **Belli Chippi** | Belinda + chippie: a carpenter | woman |
| **Daivo Truggi** | Dave (day > dai) + truckie: a hauler | man |
| **Belli Sparki** | Belinda + sparky: a wire-man | woman |
| **Kaidi of the Survo** | Kate (t > d between vowels) + the Survey family | noble, woman |
| **Dommi of the Libbo** | Dominique + the Library family | noble, woman |

#### The Monks of History (the Historians' English; `historians`)

| Name | Built from | Who |
|---|---|---|
| **Sister Anna of Longsong** | Anna Komnene + the mother house | woman |
| **Sister Murasaki of Keepwell** | a chronicler of a court + the field house | woman |
| **Sister Anna of Keepwell** | Anna Komnene + the field house | woman |
| **Brother Bede of Longsong** | name in religion: a chronicler of the Ancient record + the mother house | man |
| **Brother Bede of Keepwell** | name in religion: a chronicler of the Ancient record + the field house | man |
| **Brother Gibbon of Longsong** | a historian + the mother house | man |
| **Sister Pepys of the Dalab chapter** | a diarist + a chapterhouse | woman |
| **Sar Sister Pepys of Keepwell** | a diarist + the field house | oidong, woman |

#### Dalab (Dalab (high and low); `dalab`)

| Name | Built from | Who |
|---|---|---|
| **Piita Damoundman** | Peter (-er > -a) + the mound-man | man |
| **Mai Damoundman** | May + the mound-man | woman |
| **Oliba Damoundman** | Oliver + the mound-man | man |
| **Grees Damoundman** | Grace + the mound-man | woman |
| **Esta Dagaad** | Esther + the guard | woman |
| **Priest Daniel Marsh** | of the priest caste + a staff name | priest, man |
| **Genepriest Helen Ashdown** | of the Halls of Reformation + a staff name | priest, woman |
| **Batch Tri-Tu** | three + two | giant, man |

#### The Zeijani of Dhelv (Zeijani; `zeijani`)

| Name | Built from | Who |
|---|---|---|
| **Ṭānum-mēddu ṣinim Šingim** | the town + made + son (of) + father: the thing | man |
| **Ḫūmum-gēbdu dāṭarum Lētum** | home + gave + daughter (of) + father: the light | woman |
| **Dāqum-qīpdu dāṭarum Ṣṭārum** | the dark + kept + daughter (of) + father: the star | woman |
| **Ṭānum-ḫiddu ṣinim Dāqum** | the town + hid (him / her) + son (of) + father: the dark | man |
| **Dāqum-qīpdu dāṭarum Guldum** | the dark + kept + daughter (of) + father: gold | woman |
| **Ṣunum-ṣēbdu dāṭarum Pērum** | the sun + saved + daughter (of) + father: the fire | woman |
| **Šrūnum-ḫiddu dāṭarum Guldum** | the Throne + hid (him / her) + daughter (of) + father: gold | woman |
| **Šrūnum-qīpdu dāṭarum Šingim** | the Throne + kept + daughter (of) + father: the thing | woman |

#### The ash nomads (Andarū) (ash nomad; `ashnomads`)

| Name | Built from | Who |
|---|---|---|
| **Andaru-sēbdu sini Tānu** | the wanderer + saved + son (of) + father: the town | man |
| **Dāku-māktu dātaru Tānu** | the dark + walked (w > m) + daughter (of) + father: the town | woman |
| **Māru-gēbdu dātaru Sunu** | war (w > m) + gave + daughter (of) + father: the sun (Zeijani ṣunum, the -m lost) | woman |
| **Tānu-gēbdu sini Šrūnu** | the town + gave + son (of) + father: the Throne | man |
| **Pēru-kīpdu sini Sunu** | the fire + kept + son (of) + father: the sun (Zeijani ṣunum, the -m lost) | man |
| **Pēru-māktu dātaru Dāku** | the fire + walked (w > m) + daughter (of) + father: the dark | woman |
| **Ḫūmu-ḫiddu** | home + hid | man |
| **Stāru-māktu** | the star + walked (w > m) | man |

#### The desert nomads (Dasrī; `dasri`)

| Name | Built from | Who |
|---|---|---|
| **Rūth dawṭar Ṣaymūn** | Ruth + daughter of + father: Simon | woman |
| **Jarī ṣan Dāfid al-Kābtin** | Gary (g > j) + son of (English son; it sounds like ṣan, the sun) + father: David (v > f) + the captain | man |
| **Ḥarī ṣan Dāfid** | Harry (h > ḥ) + son of (English son; it sounds like ṣan, the sun) + father: David (v > f) | man |
| **Ḥarī ṣan Awin** | Harry (h > ḥ) + son of (English son; it sounds like ṣan, the sun) + father: Owen | man |
| **Dāfid ṣan Thūmās al-Kābtin** | David (v > f) + son of (English son; it sounds like ṣan, the sun) + father: Thomas (th kept) + the captain | man |
| **Fīra dawṭar Jarī** | Vera + daughter of + father: Gary (g > j) | woman |
| **Ṣāra dawṭar Jarī aš-Šaydī** | Sarah + daughter of + father: Gary (g > j) + of Shade | woman |
| **Ijrānṭ ṣan Awin** | Grant (a vowel before the cluster) + son of (English son; it sounds like ṣan, the sun) + father: Owen | man |

#### The abyssal people (Ibisen) (Tabist; `tabist`)

| Name | Built from | Who |
|---|---|---|
| **Tahelent tadawṭt Adabid** | Helen + daughter of (feminine t-...-t) + father: David (v > b) | woman |
| **Tagrayst tadawṭt Afiṭar** | Grace + daughter of (feminine t-...-t) + father: Peter (masculine a-, p > f) | woman |
| **Agari aṣan Aṭum** | Gary (g kept) + son of (masculine a-) + father: Tom | man |
| **Tafiyunt tadawṭt Afawl** | Fiona + daughter of (feminine t-...-t) + father: Paul | woman |
| **Tahelent tadawṭt Adabid** | Helen + daughter of (feminine t-...-t) + father: David (v > b) | woman |
| **Tahuft tadawṭt Aṭum di Tašayt** | Hope (p > f) + daughter of (feminine t-...-t) + father: Tom + at Shade | woman |
| **Adabid aṣan Agari** | David (v > b) + son of (masculine a-) + father: Gary (g kept) | man |
| **Tamarit tadawṭt Awin** | Mary + daughter of (feminine t-...-t) + father: Owen | woman |

#### The Scyvoi (Borunsa) (Boruntun; `borunsa`)

| Name | Built from | Who |
|---|---|---|
| **Fayırsıkayt Hopini** | fire + scythe + kopje + own, of (-nı / -ni, by harmony) |  |
| **Sutonvilu Aşnı** | stone + willow + ash + own, of (-nı / -ni, by harmony) |  |
| **Kip Fayırnı** | keep + fire + own, of (-nı / -ni, by harmony) |  |
| **Goltvulf Hopini** | gold + wolf + kopje + own, of (-nı / -ni, by harmony) |  |
| **Vilufilavır Sansunnı** | willow + flower + Sun (under Voth) + own, of (-nı / -ni, by harmony) |  |
| **Ayırnsıtar Sansunnı** | iron + star + Sun (under Voth) + own, of (-nı / -ni, by harmony) |  |
| **Kin Sıkayt Aşnı** | a war leader (king) + scythe + ash + own, of (-nı / -ni, by harmony) | chief,  |
| **Şif Suton Fayırnı** | a headman Voth appoints (shiv) + stone + fire + own, of (-nı / -ni, by harmony) | headman,  |

#### Jimjam (Jamṭōkku; `jimjam`)

| Name | Built from | Who |
|---|---|---|
| **Kēṭṭu Ṭuvelvu Ṭyūsḍē** | Kate + 12 + Tuesday | woman |
| **Gerēsu Ṭū Ṭyūsḍē** | Grace + 2 + Tuesday | woman |
| **Viliyam Fōr Manḍē** | William (w > v) + 4 + Monday | man |
| **Jān Van Ṭyūsḍē** | John + 1 + Tuesday | man |
| **Ānu Ṭuvelvu Firaiḍē** | Ann + 12 + Friday | woman |
| **Jān Tirī Manḍē** | John + 3 + Monday | man |
| **Jān Siksu Sa'arḍē** | John + 6 + Saturday | man |
| **Robarṭṭu Ṭū Ṭyūsḍē** | Robert (final stop doubled + u) + 2 + Tuesday | man |

#### Korona: names in the Hum (Hām; `hum`)

| Name | Built from | Who |
|---|---|---|
| **Len** | rain |  |
| **Té-tā** | tepui; table + star |  |
| **Kǒ-káu** | gold + cloud |  |
| **Kāi-wǒ** | sky + water |  |
| **Sān-lǒ** | sun + road |  |
| **Té-wǒ** | tepui; table + water |  |
| **Sān-sōn** | sun + song |  |
| **Sōn-sān** | song + sun |  |

#### The Tungangs (Tungang; `tungang`)

| Name | Built from | Who |
|---|---|---|
| **Uan Fiksa o Loj Fower** | Owen (long o > ua) + fixer + of Lodge Four (Ledge) | man |
| **Ruaz o Loj Sicks** | Rose + of Lodge Six | woman |
| **Ruaz o Loj Fower** | Rose + of Lodge Four (Ledge) | woman |
| **Uan o Loj Sicks** | Owen (long o > ua) + of Lodge Six | man |
| **Berry o Loj Thurty-Wun** | Betty + of Lodge Thirty-One | woman |
| **Jua o Loj Thurty-Wun** | Joe + of Lodge Thirty-One | man |
| **Ruaz o Loj Twenny** | Rose + of Lodge Twenty | woman |
| **Arry o Loj Fower** | Harry (h lost) + of Lodge Four (Ledge) | man |

#### The Fellgangs and the Travellers (Fell speech; `fellgang`)

| Name | Built from | Who |
|---|---|---|
| **Nell o' Peer's** | Nellie + of (the father's: Northern 'Ellen o' Jack's') + father: Peter (fell: the -a fallen too) + 's | woman |
| **Juan Drova** | Joan + the drovers | woman |
| **Beth Fowla** | Beth + the Fowlers (canon) | woman |
| **Arr Fowla** | Harry + the Fowlers (canon) | man |
| **Arow Passkeepa** | Harold (gowd > gow) + the pass-keepers | man |
| **Jak o' Wil's** | Jack + of (the father's: Northern 'Ellen o' Jack's') + father: Will + 's | man |
| **Mag Nart** | Maggie + tarn, backwards | traveller, woman |
| **Wil Keb** | Will + beck, backwards | traveller, man |

#### The Glaziers of Opal Valley (Glazier speech; `glaziers`)

| Name | Built from | Who |
|---|---|---|
| **Arṭhā Pīrā-ab** | Arthur + father: Peter (Tungang Peera, said Xanadui) + of (the father) | man |
| **Ruāj Āroḍ-ab** | Rose (Ruaz, z > j) + father: Harold (Arowd) + of (the father) | woman |
| **Uã Arṭhā-ab** | Owen (Uan, the final n nasal) + father: Arthur + of (the father) | man |
| **Ruāj Uã-ab Lampā** | Rose (Ruaz, z > j) + father: Owen (Uan, the final n nasal) + of (the father) + lamp-man | woman |
| **Ḍijī Pīrā-ab** | Edie + father: Peter (Tungang Peera, said Xanadui) + of (the father) | woman |
| **Nelī Arṭhā-ab** | Nellie + father: Arthur + of (the father) | woman |
| **Āroḍ Pīrā-ab Lampā** | Harold (Arowd) + father: Peter (Tungang Peera, said Xanadui) + of (the father) + lamp-man | man |
| **Ḍijī Āroḍ-ab** | Edie + father: Harold (Arowd) + of (the father) | woman |

#### The Khaayken (the Yetis) (Khaayken; `khaayken`)

| Name | Built from | Who |
|---|---|---|
| **Aays Paayarkan** | ice + the Fire (clan) + of (-kan / -ken, by harmony) |  |
| **Boor-lheek Ïstoonkan** | war + lake + the Stone (clan) + of (-kan / -ken, by harmony) |  |
| **Ruut-aays Lheekken** | root + ice + the Lake (clan) + of (-kan / -ken, by harmony) |  |
| **Muuŋ-biiŋ Lheekken** | moon + wind + the Lake (clan) + of (-kan / -ken, by harmony) |  |
| **Muuŋ Beerken** | moon + the Bear (clan) + of (-kan / -ken, by harmony) |  |
| **Lheek Ïstoonkan** | lake + the Stone (clan) + of (-kan / -ken, by harmony) |  |
| **Ïstoon Lheekken** | stone + the Lake (clan) + of (-kan / -ken, by harmony) |  |
| **Khaay Chiip Ïstoon Lheekken** | High Chief (canon) + stone + the Lake (clan) + of (-kan / -ken, by harmony) | chief,  |

#### The Talovolci (and a Vrivolcos) (Talovolci; `talovolci`)

| Name | Built from | Who |
|---|---|---|
| **Cloda** | cloud + -a: a woman | woman |
| **Virorixa** | fire + queen | woman |
| **Spirlostarrorix sunos Starros** | spiral + star + king (from right): a man + son (of) + father: star | man |
| **Lixtorixa** | light + queen | woman |
| **Ixa** | high + -a: a woman | woman |
| **Lixtorix** | light + king (from right): a man | man |
| **Spirlorix** | spiral + king (from right): a man | man |
| **Piita Starra** | Peter (Dalab low) + star + -a: a woman | vrivolci, woman |

#### The Eternal State (Eternian (Mã-wè); `eternian`)

| Name | Built from | Who |
|---|---|---|
| **Gĩ Ta-sèu** | Green + star-sail |  |
| **Wu Gou-wò** | Wood + gold-water |  |
| **Mò Sĩ-sõ** | Moore + sing-song: a song |  |
| **Yõ Dè-sõ** | Young + day-sun |  |
| **Wa Wèu-dè** | White + well-day |  |
| **Mò Wèu-dè** | Moore + well-day |  |
| **Bã Bè-gu** | Brown + bread-good |  |
| **Lumino Adrian Vance** | the Luminous (the court title) + an Ancient name, unworn: the Heirs speak English | heir,  |

#### Farside (Farside; `farside`)

| Name | Built from | Who |
|---|---|---|
| **Qĩ Cu-wè** | King (k > the palatal click q) + true-way |  |
| **Li Sèu-qõ** | Lee + sail-comes |  |
| **Wu Ɗè-sõ** | Wood + day-sun |  |
| **Li Sèu-qõ** | Lee + sail-comes |  |
| **Li Sèu-qõ** | Lee + sail-comes |  |
| **Cè Gu-ca** | Taylor (t > the dental click c) + good-star |  |
| **Li Cu-wè** | Lee + true-way |  |
| **Qĩ Cu-wè** | King (k > the palatal click q) + true-way |  |

#### The Yusar (Yusar avoidance speech; `yusar`)

| Name | Built from | Who |
|---|---|---|
| **Sonjack Smithblack** | Jackson, the halves swapped + Blacksmith | man |
| **Linfrank Brookhol** | Franklin + Holbrook | man |
| **Rosemaria Hillgreen** | Mariarose + Greenhill | woman |
| **Bethliza Woodholly** | Elizabeth + Hollywood | woman |
| **Pherchristo Woodholly** | Christopher + Hollywood | man |
| **Annemary Brookhol** | Maryanne + Holbrook | woman |
| **Bethliza Woodholly of Henge** | Elizabeth + Hollywood + the segment that speaks through the nose | woman |
| **Pherchristo Woodholly** | Christopher + Hollywood | man |

#### The Hayrant (Hayrant (Utari-Kuran); `hayrant`)

| Name | Built from | Who |
|---|---|---|
| **Hay-timpar Kep-kuran** | high + timber + Kep-Kotan + clan |  |
| **Timpar-hueru Cink-kuran** | timber + whale + Cink-Kotan + clan |  |
| **Terenca-korut Cink-kuran** | stranger + gold + Cink-Kotan + clan |  |
| **Hueru-sutar Timpar-kuran** | whale + star + timber + clan |  |
| **Kanopi-hueru Sheritu-kuran** | canopy (the lost arcology) + whale + Sheritu + clan |  |
| **Paip Timpar-kuran** | five + timber + clan |  |
| **Terenca Kep-kuran** | stranger + Kep-Kotan + clan |  |
| **Sip-hom Timpar-kuran** | ship + home + timber + clan |  |

#### The northern traders (Matok) (Matok; `matok`)

| Name | Built from | Who |
|---|---|---|
| **Liman Roda** | Lee (capital Li + man) + Road | woman |
| **Gudu Golda** | good + Gold | woman |
| **Viliamu Machu** | William (Jamṭōkku, the length worn) + the Price | man |
| **Viliamu Toku** | William (Jamṭōkku, the length worn) + the Talker: a bargainer | man |
| **Wudu Toku** | Wood (capital Wu, a vowel after it) + the Talker: a bargainer | man |
| **Wudu Roda** | Wood (capital Wu, a vowel after it) + Road | man |
| **Viliamu Pepa** | William (Jamṭōkku, the length worn) + Paper: a permit-man | man |
| **Viliamu Raida** | William (Jamṭōkku, the length worn) + the Raider | man |

#### The Shumari (Shumari; `shumari`)

| Name | Built from | Who |
|---|---|---|
| **Suṭōnun Āšaru-ra** | stone (house) + Arthur (th > š) + Hearth-Caste (from lot / folk) | man |
| **Pāyaru Gurēsu-ra** | fire (house) + Grace + Hearth-Caste (from lot / folk) | woman |
| **Širubun Ṣaimon-ra** | silver (house) + Simon + Hearth-Caste (from lot / folk) | man |
| **Gēdu-šu Ṣaimon** | a Giant (Free Giant) + Sword-Caste (from sir) + Simon | sword, man |
| **Gurudun Mēri-šu** | gold (house) + Mary + Sword-Caste (from sir) | sword, woman |
| **Robātu-ko** | Robert + Ordeal-Cadet (from kid) | cadet, man |
| **Šomassu-ko** | Thomas (geminate ss) + Ordeal-Cadet (from kid) | cadet, man |
| **Āšaru-no** | Arthur (th > š) + Outlander (from none) | outsider, man |

#### The Painted Men (Payntja-Tuka; `paintedmen`)

| Name | Built from | Who |
|---|---|---|
| **Yanta-tuka Rrita-Kulipa-ngka** | hand + talk + at Red Cliff hold (canon) |  |
| **Kurlta Rrita-Kulipa-ngka** | gold + at Red Cliff hold (canon) |  |
| **Kulipa-tjarra Tjarlta-Liyka-ngka** | cliff + star + at Salt Lake (canon) |  |
| **Winta Tjũna-Rringka-ngka** | wind + at the Stone Ring (canon) |  |
| **Watjarra-payarra Tjarlta-Liyka-ngka** | water + fire + at Salt Lake (canon) |  |
| **Pulata-tjarra Tjũna-Rringka-ngka** | blood + star + at the Stone Ring (canon) |  |
| **Payarra-tuka Tjũna-Rringka-ngka** | fire + talk + at the Stone Ring (canon) |  |
| **Tuka-tjun Tjũna-Rringka-ngka** | talk + sun + at the Stone Ring (canon) |  |

#### The Kimr (Kimr tog; `kimr`)

| Name | Built from | Who |
|---|---|---|
| **Ffern Llan Mamth** | fern + clan + the Mammoth |  |
| **Byrn Fwl Llan Krag** | burn + bull: a bull's strength + clan + Krag (a founding hero) |  |
| **Ffern Lib Ddair Llan Krag** | fern + glyptodont: guarding + dire wolf: loyalty + clan + Krag (a founding hero) |  |
| **Sdorm Ddair Llan Krag** | storm + dire wolf: loyalty + clan + Krag (a founding hero) |  |
| **Darg Llan Mamth** | dark + clan + the Mammoth |  |
| **Hyrd Llan Dair** | herd + clan + the Wolf |  |
| **Ros Hawrog Rainw** | rose + the Aurochs: kingship + woolly rhino: the charge | king,  |
| **Hirw Darg Rainw Fer** | hero: the dead, carried + dark + woolly rhino: the charge + bear: boldness | hero,  |

#### Low-Ria (thin rules) (Rīwa-Tōka (Low-Ria); `lowria`)

| Name | Built from | Who |
|---|---|---|
| **Bēła Kulāną Wīną** | Beth + clan (cl- broken, the n a nasal) + Wind | woman |
| **Furąka Kulāną Wīną** | Frank (fr- broken, the n a nasal) + clan (cl- broken, the n a nasal) + Wind | man |
| **Rōbata Kulāną Āmpala** | Robert + clan (cl- broken, the n a nasal) + Amber | man |
| **Simą Kulāną Āmpala** | Simon + clan (cl- broken, the n a nasal) + Amber | man |
| **Simą Kulāną Wīną** | Simon + clan (cl- broken, the n a nasal) + Wind | man |
| **Fulōra Kulāną Bāda** | Flora (fl- broken) + clan (cl- broken, the n a nasal) + Bird | woman |
| **Rūła Kulāną Bāda** | Ruth + clan (cl- broken, the n a nasal) + Bird | woman |
| **Rūła Kulāną Wīną** | Ruth + clan (cl- broken, the n a nasal) + Wind | woman |

#### High-Ria (thin rules) (Līwa-Tōga (High-Ria); `highria`)

| Name | Built from | Who |
|---|---|---|
| **Kwīda Ani-Dīla** | Peter (p > kw, t > d, r > l) + the Deer people | man |
| **Kwīda Ani-Wīnu** | Peter (p > kw, t > d, r > l) + the Wind people | man |
| **Lōgwada Ani-Dīla** | Robert (r > l, b > gw) + the Deer people | man |
| **Lōgwada Ani-Gwāda** | Robert (r > l, b > gw) + the Bird people | man |
| **Gwedi Ani-Gwāda** | Betty + the Bird people | woman |
| **Dāniyel Ani-Dīla** | Daniel + the Deer people | man |
| **Dōda Ani-Gwāda** | Todd + the Bird people | man |
| **Kwōl Ani-Gwāda** | Paul + the Bird people | man |

#### Külaneva (thin rules) (Külaneva-keel; `kulaneva`)

| Name | Built from | Who |
|---|---|---|
| **Roosi Mustajõgi** | Rose + black river | woman |
| **Kaija Helmekoski** | Kate + bead rapids | woman |
| **Roopert Helmekoski** | Robert + bead rapids | man |
| **Maari Mustajõgi** | Mary + black river | woman |
| **Viljo Sitoona** | William + stone (Rian loan) | man |
| **Tuumas Ujulinna** | Thomas + floating town | man |
| **Helmi Sitoona** | Helen + stone (Rian loan) | woman |
| **Hanno Mustajõgi** | Henry + black river | man |

#### The Mōlü-che (thin rules) (Mōlu-Dungu; `moluche`)

| Name | Built from | Who |
|---|---|---|
| **Yādufütra** | yard + great |  |
| **Dīpümōlü** | deep + mole |  |
| **Dīpümōlü** | deep + mole |  |
| **Fütradīpü** | great + deep |  |
| **Yādukō** | yard + water |  |
| **Fütratrēlü** | great + tunnel (?) |  |
| **Yādudīpü** | yard + deep |  |
| **Trēlümōlü** | tunnel (?) + mole |  |

#### The Yonni spear-queens (thin rules) (Yonni-Zāg; `yonni`)

| Name | Built from | Who |
|---|---|---|
| **Fītar of the Tvīn-Tāmga** | Peter + the twin brand | man |
| **Fērla of the Tvīn-Tāmga** | Pearl + the twin brand | woman |
| **Rūbī of the Tvīn-Tāmga** | Ruby + the twin brand | woman |
| **Fītar of the Khōra-Tāmga** | Peter + the river brand | man |
| **Sfīra of the Tvīn-Tāmga** | spear + the twin brand | woman |
| **Fērla of the Sfīra-Tāmga** | Pearl + the spear brand | woman |
| **Fītar of the Sfīra-Tāmga** | Peter + the spear brand | man |
| **Fītar of the Khōra-Tāmga** | Peter + the river brand | man |

#### Dzagh-Vardzi (thin rules) (Vardzi-Ena; `dzagh`)

| Name | Built from | Who |
|---|---|---|
| **Dzēni Khōpr-tsoni** | Jane + of the Copper house | woman |
| **Dāvidi Khōpr-tsoni** | David + of the Copper house | man |
| **Rōbērti Khōpr-tsoni** | Robert + of the Copper house | man |
| **T'omasi Dzēd-tsoni** | Thomas + of the Jade house | man |
| **P'īt'eri Āirn-tsoni** | Peter (ejectives) + son of the Iron house (proposed -tsoni, from son) | man |
| **Rōzi Khōpr-tsoni** | Rose + of the Copper house | woman |
| **T'omasi Āirn-tsoni** | Thomas + son of the Iron house (proposed -tsoni, from son) | man |
| **Rōbērti Khōpr-tsoni** | Robert + of the Copper house | man |

#### The Frogmen (thin rules) (croak-roots; `frogmen`)

| Name | Built from | Who |
|---|---|---|
| **Trrmiah** | pillar + the great one |  |
| **Jrrmk** | great chorus + wash |  |
| **Srrmt** | fen + small |  |
| **Krrml** | east chorus + silk |  |
| **Vrrmt** | reed + small |  |
| **Srrmiah** | fen + the great one |  |
| **Grrmk** | deep + wash |  |
| **Drrmk** | sleep + wash |  |

#### The Coyote Men (Hām (Coyote nations); `coyote`)

| Name | Built from | Who |
|---|---|---|
| **Sōn-tā Kām-Hau** | song + star + a nation (canon) |  |
| **Sān-kāi Lōk-Hau** | sun + sky + a nation (canon) |  |
| **Sí-sai Sī-Hau** | ship + the giant + a nation (canon) |  |
| **Lǒ-win Hām-Hau** | road + wind + a nation (canon) |  |
| **Len-kāi Kām-Hau** | rain + sky + a nation (canon) |  |
| **Kǒ-sai Hām-Hau** | gold + the giant + a nation (canon) |  |
| **Sān-win Tōng-Hau** | sun + wind + a nation (canon) |  |
| **Té-lǒ Sī-Hau** | tepui; table + road + a nation (canon) |  |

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

1. **Where the module lives.** A new core module `core/names/` (`KNAMES`), generated from `tools/names/<tongue>.py`? Or inside `core/simulation`?
2. **Gender.** The demo keeps names gendered where the source is (the Ancients' given names carry their sex; Tabist wraps women's names *t-...-t*;
   Talovolci women end in *-a*), and **ungendered** for the word-name peoples: the Chichani, Beast Riders, Islanders, Borunsa, Khaayken, Kimr, Korona,
   Painted Men. Right? And may a Shumari daughter be *-šu* by birth, or only sons through the Ordeal?
3. **The two stocks.** Section 1 assigns each culture the Ancients' names, the tongue's words, or both. Any to move? (The Chichani and the
   Beast Riders could as well take worn Ancient names; I gave them words because their one canon name, *Tzintzun*, and their tribes are words.)
4. **Canon forms that break the rules.** *Jathroklēs* keeps *J* where Hykkousik has *j > z*; *Khaayken* has *-ken* after a back vowel. Fixed old
   forms, or are the rules wider than the page says?
5. **The structures I invented** (marked *proposed*): the Republic's *-sn / -dotr*; Voth's *dha* clan, *tzin / dotrh* and *-tzan* seat; the
   Hykkousoi's *-oi* houses and the gene-lab suffixes; Xanadu's *-ab* patronym; the Dasrī and Tabist son/daughter words; Yuni's office-door families;
   Jimjam's birth-day byname; the Tungangs' loj number; the Eternian family syllable. Keep, change or replace any?
6. **Dilihan** speaks old Izani with Jimjam loans and dates by the Count: do its people carry a Jimjam birth-day too?
7. **Dalab.** Do the priests keep the lab staff's full names? Are the Giants named by batch, or given low-tongue names by the Halls?
8. **The Islanders' ancestor shrines.** Are names passed down from grandparents (as Polynesian names often are)?
9. **The nameless.** Lizardmen (one name per mind, across rebirths?), Screamers (do the captives keep their old names, or are they nameless
   once screamed?), the Hush-Kin (sign names), the Sasquatch. What should an NPC label show for them?
10. **The Orders.** Do the History Monks take names in religion from the Ancient record (*Lu-Tze* is one from an Ancient book)? And Xanadu's
    eight colour Orders?
11. **Tongues not yet written**: Drum and Torus (the Vinvolk and the Rinkvolk), Tiguantin, the Timpar-Kuran's crest titles, the Ria and
    Crook tongues beyond one line, Korona's home tongues, Nazari. Settle these before their lists, or name them from the thin rules for now?
12. **Monsters and revenants** (`ancients_valley`, `valley_mutants`, the liches, `extraplanar`): names or titles?
13. **Real Ancient names.** The Ancient name stock is ordinary English names (and for Dalab's staff and the Heirs, full names with surnames
    from anywhere). Any names to keep out, or a list to draw from (say, a census of common names of the Ancients' time)?
14. **How long the lists.** I suggest about 150 given names per sex for the big cultures (Iziz, Voth, the Republic, Xanadu, Dalab, the Islanders,
    the Eternian State), 60-80 for the rest, and every structure list complete (all clans, all houses, all lojes on record).

## 8. Found on the way (not fixed here)

- `tools/scale-model/smodel/river_names.py`'s `TONGUE_LEXICON` does not follow the tongues page: its Vothic stems are German (*Shvarts*, *Vayt*),
  its Izani list has a katakana *クラウン* for crown, its Islander stems are real Māori words (*Moana*, *Rā*), and its Hykkousik spellings are
  not the page's (*Sthoun* for *astoun*). The river names on the scale model come from it. The tongue scripts proposed here could regenerate
  those stems.
- `godot/skywatch/sw_sim_layer.gd` (Skywatch's 720-citizen sim) has its own first names, real Tamil, Indian and Tibetan names, and Jamṭōkku-style
  surnames: a parallel list that does not follow Jamṭōkku's rules. It would take `KNAMES` when the module exists.
- `core/charactermodels/data/peoples.json` has an empty `named_characters` list: the canon individuals (Mav, Tzintzun, Jathroklēs, Vinzenda IX,
  Lu-Tze...) could go there.

## 9. Next, if the owner approves

1. Settle section 7.
2. Write the tongue scripts (`tools/names/<tongue>.py`), each with its `TABLE` of the page's examples, starting from `izani.py` and `sikau.py`.
3. Write the English source lists (given names by sex, words by meaning) once, shared by every script, so the same Ancient name is worn
   twenty-eight ways.
4. Generate the full records, review a sample of each with the owner, then build `core/names` with its Godot twin and golden vectors, and only
   then wire the sim and the crowds.
