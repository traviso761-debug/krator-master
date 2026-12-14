# The Dasri split: Bowl Dasri and Free Dasri (plan, 2026-12-14)

**Status: a plan, nothing changed.** Travis, 2026-12-14: "the Bowl Dasri keep their Arab influence while the northern
desert Dasri take a bit more Apache influence including linguistically. the northern dasri are less urban and consider
the bowl dasri soft by comparison". The proposal doc (Part 1, and its open questions 1-8 and 20) is
https://claude.ai/artifact/ShsMEY349h7uXFwkhgxNSv . The first faction on the Free side is BF-12, the Dust-Devils
(`kits/dust-devils/PLAN.md`).

## 1. Who is who

- **Bowl Dasri:** the Jabal Sheikhdom (J1-J3), the Train of Jabal, Mantis's Dasri, Solta, Kolli, Arfwai, Ṣalṭ al-Bān,
  the Izani-Dasri oases W4-W8 and Esper, the Bowl's four bands (`openworld/catch-bowl/PLAN-BANDS.md`). Arab-leaning:
  what the repo already draws. Units from `core/simulation/PROPOSAL-JABAL-EAST-NOMADS.md` section 3.
- **Free Dasri:** Nomad Country (N1-N4): Shade, Furrow, Cline, W1-W3, the winter wadi camps and summer valleys.
  Apache-leaning: household camps under a war leader by reputation, brush wickiups and shades beside the black tent,
  horses, agave roasting, raid and pay-back, deed-names, the mother's group. Their speech's ejectives, nasals and ł came
  from contact with the Beast Riders' Tł'aai at Shade.
- Shared: the horn sign, the water-truce, the Shrine of the Deep Aquifer, the caravan hand.

## 2. Free Dasri speech: seven rules after the Bowl's (`tools/names/tongues/dasri.py`)

1. ṣ > ts', ṭ > t', q > k'. 2. ḥ > h; š written sh; dh > d. 3. Long vowels written double. 4. A vowel before a final n
is nasal (ṣan > ts'ą, ḥadmān > hadmąą). 5. l before a consonant or at the end > ł (qamal > k'amał). 6. A final t > t'.
7. The Bowl's vowel before a cluster dropped (istār > staar, iqrā > k'raa), kept before j (Ijrays). Names: no nasab and
no article; a given name and a deed-name (-í on a nickname); placed by the mother's group.

## 3. Steps

- **S0, lore (no page moves).** LORE.md 6.8 split into the two peoples; this file updated with Travis's answers.
- **S1, the tongue.** `dasri.py` gets a `free` variant (`VARIANTS`, as Dilihan's old Izani) and a TABLE of its forms;
  `python3 tools/names/tongue.py dasri`; the tongues page's Dasri tab gets Free Dasri (`lore/tongues-of-krator.html`:
  4 builds, 19 pages; rebuild and verify them).
- **S2, the names record.** `tools/names/build.py` writes `core/names/20-gen-dasri-free.js`; a `dasri_free` record in
  `30-names-cultures.js` (deed-name and mother's-group patterns); the `nomad` and `desert-nomads` aliases in
  `36-names-for.js` move to it; `test-names.js` and `golden-names.json`. Reaches isle-demo (2 builds, 22 pages): rebuild,
  verify, `port_baseline.py`.
- **S3, shared culture data (ride-along).** Parked in `TODO.md`'s all-builds list: a `dasri_free` people in
  `core/charactermodels/data/peoples.json` (102 pages) taking the raider, outrider, warden, oracle and herder tiers; the
  `nomad` label in `core/tags/52-core-tags-vocab.js` to "Free Dasri" (1,437 pages); the BF-12 sim template (208 pages);
  the Godot wardrobe manifests; the sacred-dancer tier renamed to an invented rite.
- **Not planned:** respelling the map's Nomad Country names (rivers, SITES.json, the proposals). They stay as the Train
  of Jabal's factors wrote them; docs give the Free form beside.
