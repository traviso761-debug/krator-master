# Writing a tongue script (the brief every tongue script follows)

The owner has approved the naming rules in `core/simulation/PROPOSAL-NAMES.md` (read section 1, your cultures' paragraphs in section 3,
section 4.5 on spelling). The demo records in `core/names/30-names-cultures.js`, `32-names-cultures-thin.js` and `34-names-more.js` hold a
dozen hand-made forms per culture. The full lists are now generated: every name is worn from one shared English source by each tongue's
sound changes.

**Read first:** `tools/names/source/README.md` (the respelling), `tools/names/tongue.py` (the module contract and helpers `syl`, `tokens`,
`given`, `words`), and the two worked examples `tools/names/tongues/izani.py` and `tools/names/tongues/sikau.py`.

**The rules of each tongue** are on `lore/tongues-of-krator.html`. Do NOT open that file (530 KB). Read instead the text already extracted
from it: `C:\Users\travi\AppData\Local\Temp\claude\0988c54af1b1af0d\1ed72d80-ed53-4aa2-8b49-a76743c0609f\scratchpad\tongues.txt` (the prose
and the tables that are in the HTML) and `...\scratchpad\tongue_data.txt` (the "From English" sound-change tables and "Names on the record"
tables that the page builds in script: `=== VOTHIC CH`, `=== IZANI NAMES` and so on). The Kimr tongue is `lore/kimr-tongue.md`. The scoped
tongues (Ria, Külaneva, Yonni, Mōlü-che and the thin ones) have their rules only in PROPOSAL-NAMES.md sections 3.5 and 3.6.

**Write, for each tongue you are given, `tools/names/tongues/<id>.py`** with:
- `ID`, and `wear(r, **opt) -> str`: a respelling worn into the tongue's page spelling, lower case, special letters as the tongues page
  writes them (ṭ, š, ı, ł, ŋ, macrons...). Do not apply the typed digraphs; the records do that.
- `TABLE = [(respelling, expected, why[, opt])]`: **every "From English" example of the page that the respelling can express, and every
  hand-made form in the demo records for your cultures** (respell its English source). The rules must reproduce every row. Where the page's
  form comes from English spelling rather than sound (as Izani *rroza* from *rose*), respell it the way the tongue's speakers said it (Sikau's
  `waar` for war) and say so in `why`; if a row still cannot be reproduced without breaking others, leave it out of TABLE and list it in the
  module docstring under "Not reproduced", with the reason. Aim for 15-30 rows.
- `CANON = {english name or meaning: form}` for canon forms the rules do not make (LORE.md's named people; canon words).
- `VARIANTS = {name: {opt}}` where a culture needs another form of the tongue.
- `OUTPUTS`: the lists it makes, exactly as `tools/names/build.py`'s docstring says. **Use the culture ids and the list (slot) names the
  records already use** (below). Given-name cultures take `source: 'given'` (family-name lists `source: 'surnames'`, tools/names/source/surnames.tsv); word-name cultures take `source: 'words'` with the `kinds` that
  culture names from (words.tsv's third column). If a culture needs a list built from words in a shape (two-root compounds, Gaulish
  `pre` stems, Zeijani subjects in `-um`), make a list of the single words in that shape (for example Talovolci `pre` stems with no ending,
  Zeijani `subj` nouns with the nominative); the record's pattern does the compounding.
- A docstring stating the rules in order, as `izani.py` does.

**Check with** `python3 tools/names/tongue.py <id>` (prints the table result and a sample of worn names; it must exit 0) and look at a
sample of the whole output: `python3 -c "import sys; sys.path.insert(0,'tools/names'); import tongue as T; m=T.load('<id>');
print([T.cap(m.wear(r)) for n,s,r in T.given()][:60])"`. Read the names: they must look like the tongue (compare with the demo's forms) and
never like plain English. Fix the rules, not the outputs.

**Do not** edit any file but your own new modules: not `tongue.py`, `build.py`, `source/`, the records in `core/names/`, the proposal, or
another writer's module. Do not run `tools/names/build.py` (others are writing modules at the same time). Run no builds, no GPU work: the
machine is short on memory. Use `python3`; text files UTF-8 with LF. No `//` comments are needed in Python; keep the code plain.

**Report back**: for each tongue, the table score, the OUTPUTS (culture, slot, count of forms), ten sample forms per output, every page
example you could not reproduce and why, and any rule you had to decide that the page does not settle (these become questions for the owner).

## The records' culture ids and list names

```
izani: given house trade place epithet          republic: given sn cant izgiven izhouse        freeclans: (uses republic's given) clan
chichani: given root clan seat hlev thing father  riders: given word tribe izgiven              hykkousoi: given learned gen deme
islanders, islanders_w: word                    xanadu: given word house line                  yuni: given sur trade family
historians: brother house                       dalab: high low da title hgiven                zeijani, ashnomads: subj verb son
dasri: given son laqab                          tabist: given son place                        borunsa: word clan
jimjam: given num day beast part                dilihan: (uses izani's)                        hum, coyote: syl
tungang: given fam loj                          fellgang: given kimrgiven family cant taken    glaziers: given job
khaayken: word clan                             talovolci: pre mid end father low              eternian: fam given
farside: fam given                              yusar: handle kin sur                          hayrant: word ;  timpar: word house crest
matok: given by                                 shumari: house given                           paintedmen: word hold
kimr: small beast clan                          lowria: given clan ;  highria: given clan      kulaneva: given pious stead
sumitoka: given house kgiven                    moluche: quality kuga rian                     yonni: root men rian
dzagh: given house                              drumtorus: given house                         tiguantin: given place
nazari: given                                   orders: word (Xanadui)
```
