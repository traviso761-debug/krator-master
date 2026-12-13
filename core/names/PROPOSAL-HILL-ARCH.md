# The Hill People and the Arch Tribes (approved by the owner, 2026-12-04)

`core/simulation/PROPOSAL-NAMES.md` section 3.6 left both peoples undecided: no people, look or tongue on record. The owner gave one direction
(2026-12-04): **the Arch Tribes go towards Papua New Guinea.** The Hill People are open. **Approved as written** (2026-12-04); for the
questions in section 3 the proposal's own choices stand: Albanian highlanders, one tongue for the river and crest clans, Earth pigs, the four
names, the -pela epithets. Built: `tools/names/tongues/tokasi.py` and `hilmanisht.py`, records `archtribes` and `hillmen`
(`core/names/34-names-more.js`).

Every name in the crater is English worn down, so each tongue is a set of sound changes run on the shared lists (`tools/names/source/`). The
sample names below come from a prototype of those rules run on `given.tsv` and `words.tsv`, not from hand-picked examples.

---

## 1. The Arch Tribes: *Ol Asi*

> **Superseded in part (the owner, 2026-12-13).** The tongue below, Tok Asi, is replaced by **Ki-Aatzi** (Kanak, Xhosa and Maya sounds, clicks
> shared with the Fleet-born; `tools/names/tongues/aatzi.py`, the tongues page's Arch Tribes tab), and the people are the *Ba-Aatzi*, heirs of
> Arcoforte's first land-dwellers in the peninsula's rainforest, river and lake country, protected from the tsunamis, with a small town and
> several villages, trading with Arc Head. The names below (*Ol Rimba*, *-lain*, *Bikman*) are Tok Asi's and no longer generated. The dress,
> buildings and sound sections are kept until the owner settles them with the Arch Tribes settlement kit.

### Who and where
The Arch (`rmvthearch`, political `rmx1o1nufnrdj`) is a chain of long fault-block islands on two horst ridges, with a drowned axial graben
between them. The ground is green-black serpentinite under red laterite, with white travertine at the springs. The air is hot, wet and dense,
and the sea steams off the seamounts (`biomes/arch/PLAN.md`). The tribes call themselves **Ol Asi**, "all of the Arch", and their tongue
**Tok Asi**. They are many small clans with no king. Each clan is held together by a **big-man**, who rises by giving more than he gets, never
by birth. That is New Guinea's big-man politics, as among the Enga, the Melpa and the Huli. There are two kinds of clan, as the Sepik river
peoples differ from the Highlanders:

- **Ol Rimba** (the river people: worn from *river*). They live in the graben on the axial lakes and the Arch Axial River, the route Arc Head's
  traders come down. Their houses stand on stilts above the flood. They live on sago and fish and travel in long dugouts with carved prows. They
  are the middlemen of the river trade.
- **Ol Ontop** (the top people: worn from *on top*). They live on the horst crests and farm mounded, ditched gardens in a grid on the laterite.
  They keep pig herds and **agromine nickel**: they burn the nickel-hoarding plants and trade the blue-green ash down the river (`biomes/arch/PLAN.md`
  2.2). Their jade adzes come from the serpentinite contacts.

**Arc Head buys** nickel ash, jade, plumes and timber, and pays in metal, cloth and salt. **The exchange festival** is where a big-man is made:
a clan hands over whole lines of pigs, nickel cakes and jade to a rival clan, which must repay more at the next one. It is like the Enga *tee*
and the Melpa *moka*.

### Dress
The body is the canvas. The colours come from the island's own rock:
- **red** laterite ochre;
- **white** travertine lime;
- **black** serpentinite soot;
- **blue-green** latex of the nickel hoarders (*Pycnandra*'s sap is about 25% nickel). This colour is the Arch's own and is seen nowhere else.

The Ontop men wear tall **wigs grown from their own hair**, crowned with plumes, as Huli wigmen do. Everyone wears woven bark-fibre aprons and
string net-bags carried from the forehead (as the *bilum* is), shell and jade breastplates, boar-tusk and bone through the nose, and armbands of
plaited cane. The Rimba wear crocodile-scale scarring on the back and shoulders, the mark of their initiation, as some Sepik peoples do.

### Buildings
- **The paua-haus** (from *power house*: the spirit house). A men's house with a huge **forward-leaning gable**, 15-25 m high, painted from top to
  bottom with ancestral faces in the four colours above. Ancestral boards and the sacred flutes are kept inside, and the slit drums lie beneath it.
  It is the Sepik *haus tambaran* in form. The name is worn from the Ancients' *power house*: the clans keep Ancient fragments in it as ancestor
  relics.
- **Rimba villages**: long houses on stilts, with sago-thatch roofs that sweep down like saddles, canoe landings, and fish weirs.
- **Ontop hamlets**: low round houses under thick grass thatch, with the men's and women's houses apart. They have pig fences, the grid of
  mounded gardens with ditches between, and a stamped **dance ground** for the exchange.

### Sound
- Log **slit drums** under the paua-haus, which carry signals for miles;
- **hourglass hand drums** with lizard skin;
- **sacred flutes** blown in pairs inside the paua-haus, which women may not see;
- bullroarers and jaw harps;
- the **festival**: massed chanting and stamping, and rattling seed-pod and shell ornaments;
- long **yodelled calls** from ridge to ridge;
- under it all, rain on thatch and the steaming sea.

### The tongue: Tok Asi
English worn the way **Tok Pisin** wore it, then said with a Highland mouth (the general sound of Enga and Huli: open syllables, few
clusters, voiced stops with a nasal before them). In order:
1. *f > p*, *v > b*, *th > t, d*, *sh, ch, z > s*, *ng* kept: fire > **paia**, faith > **pet**, ship > **sip**.
2. Vowels fall to five: *cup* and schwa > *a*, *ei > e*, *ou > o*, *ur > e*, the unstressed *-er > -a*: Peter > **Pita**, hunter > **hanta**.
3. An *r* before a consonant or at the end is lost: dark > **dak**, war > **wo**.
4. At the end of a word, *b d g > p t k*, *nd > n*, *ld > l*, *j > s*: hand > **han**, gold > **gol**, bridge > **biris**, red > **ret**.
5. Between vowels, voiced stops take the Highland nasal: *b > mb*, *d > nd*, *g > ngg*: river > **rimba**, eagle > **inggal**, raven > **remban**.
6. Clusters break with an echo vowel, and *s* before a consonant at the start takes *i*: stone > **siton**, black > **balak**, strong >
   **sitorong**, spring > **sipiring**.

Some forms come out as real Tok Pisin words (**pik**, **han**, **gol**, **bris**-like **biris**, **sip**). That is expected: the same road
gives the same results, as Külaneva yields real Finnish names. No real clan, place or person's name is copied.

**Given names**: Tomas, Pita, Jon, Mak, Paransis (Francis), Banambi (Barnaby), Tirisatan (Tristan), Kwentin, Wilyam, Dilan, Donal, Osaka (Oscar),
Pamala, Esata (Esther), Nansi, Koloi (Chloe), Bikotoria (Victoria), Balinda, Ailin, Membal (Mabel).

**Name pattern**: **given name + father's given name + the clan**, as Huli names a person by the father. The clan is **a word + *-lain***
(from *line*; Tok Pisin's *lain* means a kin group). Clans take beast, earth and water words: *Rimba-lain*, *Siton-lain* (stone), *Inggal-lain*
(eagle), *Sinek-lain* (snake), *Remban-lain* (raven), *Paia-lain* (fire), *Kopa-lain* (copper).
- *Tomas Pita of the Siton-lain*; *Meari Jon of the Rimba-lain* (a woman keeps her birth clan after she marries).
- A big-man adds the title **Bikman**, earned at the festival: *Bikman Paransis Mak of the Inggal-lain*.
- An **epithet in *-pela*** (from *fellow*, Tok Pisin's adjective ending), given by others: *Sitorong-pela* (strong), *Long-pela*,
  *Balak-pela* (black), *Rimba-pela* (river-born, said of a Rimba among the Ontop).

**Culture ids and slots** (proposed): `archtribes`: `given`, `clan`, `epithet`. The Rimba and Ontop share one tongue, with
`VARIANTS['rimba']` only if the owner wants them to sound different.

---

## 2. The Hill People: *the Hilmanë*

### Who and where
The Hill People (political `rmx1noz1z2bio`) hold the hills along the Ria Valley's south side. Their country runs from the Lower Ria Dynasty's
heartland up towards the crater's outer wall, with the Sasquatch tribes beyond. A Rian king's writ ends at the first tower. **Independent and
standoffish** (the owner, 2026-11-29). The proposal: **the highlanders of northern Albania** (the Malësia; *malësorë* means "highlanders",
literally "hill people"). They are the classic mountain people who refused every lowland empire and lived by their own law. They differ from
every people already in Krator. They also set a **Balkan hill folk** against the Ria's Mississippian river kingdoms, which keeps the coast
from reading as one culture.

They call themselves **Hilmanë** (one is a *hilman*) and their tongue **Hilmanisht**. Society:
- **The qin** (from *kin*, *k > q* before *i*): the clan of the father's line, and the unit of honour, land and feud.
- **The banner** (*banër*): a group of clans that turn out under one hereditary **Banër-qipër** (banner-keeper). It is the Albanian *bajrak*
  and its *bajraktar*.
- **The Kanën** (from *canon*): their unwritten law, kept by elders' councils.
  - **Hospitality** is absolute: a guest is sacred, even an enemy.
  - **The given word** (*Vërdi*) cannot be broken.
  - **Blood feud**: a killing is answered by a man of the killer's qin, so the feuding men live shut in their towers.
  - **Sworn maidens** (*Shvorna*, from *sworn*): women who vow never to marry and take a man's place and rights at the head of a house, as the
    *burrnesha* do.
- **The economy**: sheep and goats moved between summer and winter pastures, chestnut and walnut terraces, and maize and rye. Wool and felt go
  to the Ria markets; they buy only salt, iron and powder.

### Dress
- **Women**: a heavy **bell-shaped skirt of felted black wool strips** (the *xhubleta*'s silhouette), a red or white apron, **silver filigree**
  coin and chain ornaments, and **tattooed hands and wrists**.
- **Men**: tight **white felt trousers trimmed with black braid**, a short sleeveless black jacket, a **white felt skullcap**, and a wide sash
  holding a long knife and the gun.
- **Sworn maidens** wear men's dress.

The whole look is white felt and black wool, with silver and a little red.

### Buildings
- **The qip** (from *keep*): the **tower house**, like the Albanian *kulla*. It is 2-3 storeys of rough stone with loopholes instead of windows,
  the byre on the ground floor and the family above. On top is the **guest room**, where men sit, the law is spoken and guests are lodged.
  Feuding men live in it for years.
- **Villages** are strung along ridges, each tower out of rifle shot of the next qin's. Roofs are of stone slabs.
- In the high pastures there are **stone sheepfolds and summer huts**. A **council oak** or stone ring serves as the banner's meeting ground,
  with small shrines on the peaks.

### Sound
- A **single-string bowed lute** for the long frontier epics, sung by one man (the *lahuta*);
- a **two-string plucked lute** for dances (the *çifteli*);
- men's choirs singing **over a held drone** (Albanian *iso*-polyphony);
- **calling-songs** sung with a hand cupped to the ear, from ridge to ridge;
- the **shepherd's double pipe** and sheep bells;
- **gunshots** at weddings;
- in a feud, silence.

### The tongue: Hilmanisht
English worn the way Albanian wore Latin, in Gheg (northern) form. Spelled in Albanian's own letters: *ë* (schwa), *q* and *gj* (palatal), *xh*
(j), *ç* (ch), *sh*, *zh*, *th*, *dh*, *rr* (trilled), *ll* (dark l).
1. *th* and *dh* are kept, *sh ch j zh* > **sh ç xh zh**, and *w > v*, *y > j*: William > **Viljëm**, John > **Xhon**, George > **Xhorxh**.
2. *k, g* before *i* and *e* become **q, gj**: keeper > **qipër**, gate > **gjet**, Kevin > **Qevin**.
3. **s before a consonant > sh** (Latin *s > sh* in Albanian): stone > **shton**, star > **shtar**, storm > **shtorm**, spring > **shpring**,
   Scott > **Shkot**, Steven > **Shtivën**.
4. Unstressed vowels > **ë**. A stressed short *e* breaks to **je** after a consonant: red > **rrjed**, Terence > **Tjerëns**. *oo > y*: moon >
   **myn**, true > **try**. *ai > aj*: night > **najt**.
5. An initial *r* is trilled (**rr**), and *l* after a back vowel is dark (**ll**): river > **rrivër**, gold > **golld**, wolf > **vullf**.
6. A woman's name ends in **-a** (or *-ija*): Julia > **Xhylija**, Esther > **Eshtëra**, Victoria > **Viktorija**.

Some come out as real Albanian names (**Mark**, **Xhorxh**, **Viktorija**, **Elsija**). As with Külaneva, that is the point.

**Given names**: Xhon, Mark, Viljëm, Xhorxh, Pitër, Tomës, Majkël, Shtivën, Shkot, Oshkër, Donëld, Dilën, Fransis, Trishtën, Rrollënd; Xhylija,
Eshtëra, Viktorija, Elsija, Moda (Maud), Pamëla, Bëlinda, Ajlina, Qeta (Kate), Merija.

**Name pattern**: **given name + the father's name in the definite** (*-i*, *-u* after *k, g, h*: "Mark's") **+ the house in *-aj*** (from its
founder) **+ the banner**. A banner is a word with *-i* (*Shtoni*, the Stone; *Vullfi*, the Wolf; *Rrjedi*, the Red).
- *Xhon Marku Tomësaj, of the Shtoni banner*;
- *Eshtëra Pitri Xhonaj*;
- a sworn maiden: *Shvorna Viktorija Majkëli*;
- a banner-chief: *Mark Xhoni Shtivënaj, Banër-qipër of the Vullfi*.

**Culture ids and slots** (proposed): `hillmen`: `given`, `father` (made from `given` in the definite), `house` (in *-aj*), `banner`.

---

## 3. Questions for the owner
1. **The Hill People's theme**: are northern Albanian highlanders right? If not, the nearest alternatives with the same standoffish, unconquered
   feel are **the Basques**, or **the Pashtun hill tribes** (Pashtunwali, the fortified *qala* houses). The tongue would change with the theme.
2. **The Arch Tribes: two kinds or one?** The proposal has river people (Ol Rimba, Sepik) and crest people (Ol Ontop, Highlands). They could
   be one people, or two tongues.
3. **Pigs**: Earth stock on the Arch (New Guinea's wealth animal), or a native beast in their place for the exchange?
4. **Names**: *Ol Asi* / *Tok Asi* and *Hilmanë* / *Hilmanisht*: keep them, or rename?
5. **The *-pela* epithets** are real Tok Pisin in form (*strongpela*, *longpela*). Keep them, or leave epithets out?

Once approved, the work is: `tools/names/tongues/tokasi.py` and `hilmanisht.py` (each with a TABLE of the rows above), the records in
`core/names` (`20-gen-*.js` and the culture map), a regeneration, a copy to `godot/tests/names/`, `test-names.js` and `knames_test.gd` passing,
one commit with `tools/commit.py`, and no push.
