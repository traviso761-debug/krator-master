# tools/names/source: the English every name is worn from

Every tongue of the crater is English worn down (`lore/tongues-of-krator.html`), so every name list starts from the same English:
`given.tsv` (the Ancients' given names) and `words.tsv` (the words name-giving peoples build names from). Each tongue's script in
`tools/names/tongues/` wears these by its own sound changes; `tools/names/build.py` writes the results into `core/names/`
(`core/simulation/PROPOSAL-NAMES.md` section 9).

## The respelling

A respelling is how the word was **said** in the Ancients' English (a General American / southern British middle), not how it was
spelled, because every tongue's changes work on sounds. One character or digraph per sound:

| Write | Sound | As in |
|---|---|---|
| `p b t d k g f v s z h m n l r w y` | as in English | |
| `T` | th in *thin* | `Tri` three |
| `D` | th in *this* | `Dis` this |
| `S` | sh | `Sip` ship |
| `Z` | the s in *measure* | `me.ZR` measure |
| `C` | ch | `Ciif` chief |
| `J` | j in *judge* | `JoorJ` George |
| `N` | ng in *sing* | `kiN` king |
| `a` | cat | `kat` |
| `e` | bed | `bed` |
| `i` | sit | `sit` |
| `o` | lot | `lot` |
| `u` | put, foot | `put` |
| `U` | cup, and the unstressed schwa | `kUp`, `Ji.nU` |
| `aa` | father | `faa.DR` |
| `ii` | see | `sii` |
| `uu` | food | `fuud` |
| `ei` | day | `dei` |
| `ai` | my | `mai` |
| `oi` | boy | `boi` |
| `au` | now | `nau` |
| `ou` | go | `gou` |
| `ea` | the vowel of *where*, *Mary* (before r) | `wear`, `mea.ri` |
| `oo` | the vowel of *north*, *door* (before r) | `noorT`, `door` |
| `O` | law, Paul (the thought vowel) | `pOl` |
| `Ur` | the vowel of *bird*, *her* (stressed) | `bUrd` |
| `R` | an unstressed *-er*, *-or*, *-ar* (letter, actor, cellar) | `le.tR` |

- **Syllables** are parted by `.`; the **stressed** syllable carries `'` before it when it is not the first (`i.'li.zU.bUT`). A word with no `'`
  is stressed on its first syllable.
- **r** after a vowel is written where a rhotic speaker says it (`staar`, `noorT`); a tongue that lost it (Yuni, Tungang, Dalab low) drops it.
- Write `kw` for *qu*, `ks` for *x*, `ny` for the *n-y* of *Daniel* (`dan.yUl`).
- The gloss column is the ordinary spelling (*Edward*); for words, the meaning.

`tools/names/tongue.py` reads a respelling into syllables (`syl(r)` -> `[(text, stressed)]`) and gives the flat form (`flat(r)`);
a tongue script may work on either.
