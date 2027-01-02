# Fix round for Gemini: lacquerware mass and output (2026-12-05)

The coordinator reviewed `HANDOFF-GEMINI-LACQUERWARE-RESULT.md`. The owner wants two fixes to Part 3, in the worktree `C:\Users\travi\Documents\krator-gemini-lacquer` on branch `gemini/lacquerware`. Same rules as the first hand-off: one job at a time, no push, no merge.

**Do not push this branch or anything else to `origin/main`.** The coordinator's integration session merges and pushes, after the owner's yes. Today `origin/main` moved twice, through `da1e9f2e7` and `eba52cffb`, while a merge round was waiting on it.

## Fix 1: the lacquerware needs a core

- **The problem:** `T.chain.lacquerWork` (`core/region/data/xan-tune.js:368`) turns 0.5 kg of lacquer into 1 kg of lacquerware. Half the finished mass appears from nothing. A lacquered bowl, box or tray is a core carrying a thin lacquer film, and the core is most of its mass.
  - The core is turned or joined wood, hemp-cloth dry lacquer, or bamboo.
  - The film comes from many thin coats, roughly 5-15% of the finished mass.
- **What to do:** give the recipe a core input and keep its mass balanced. For example: `in:{timber: 0.9, lacquer: 0.12}`, `out:{lacquerware: 1}`. Treat the shortfall as offcuts and shavings: say so in a comment, or emit charcoal or nothing.
  - `timber` already exists (`xan-tune.js:26`; Timbar and p3 make it), so prefer it over a new good.
  - A carved or turned blank loses wood. Size the timber input so input mass ≥ output mass.
- **The supply line:** the Lacquerers' quarter (`er.lacquer_works`) now needs timber. Make sure a road carries timber to Erehwon: check `road.er-qb` and the Timbar hamlet. If you add timber to a road list, say which.
- **The Eternians:** do the same at `pw.palewharf` (`jj-tune.js`), with a local timber source there.
- **Done when:** the zero-sum ledger test in `core/simulation/test-sim.js` checks the new recipe, and a test asserts that lacquerware's input mass ≥ its output mass.

## Fix 2: match output to demand

- **The problem:** Erehwon made about 13.7 t of lacquerware a year but exported 1.7 t, against `T.gateWant.lacquerware = 14 kg/day` (about 5.1 t a year). Roughly 12 t a year piles up with nowhere to go.
- **What to do:** size production to what is used. That's the gateways' take, plus any home use you add.
  - Lower the Erehwon crew, tapping and refining so output sits near demand. Leave a small margin for stock.
  - Find why only 1.7 t of the 5.1 t demand was exported. Is a road missing `lacquerware`, a carrier cap too low, or the gate entry wrong? Fix that, so exports meet demand.
- **Home use:** don't add home consumption by the Citadel (`T.diet.court`) or the Pleasure Dome (`T.diet.dome`). That's an open owner question. Leave it as a note.
- **Stores:** must stay bounded. Nothing grows without limit over a two-year run.
- **Done when:** `node core/region/tests/test-xan-economy.js` shows lacquerware exports within about 15% of the gateways' want over the run. Add that as a check. Lacquerware stock at the end of a two-year run must be no more than about one season's output.
- **Re-run:** `test-sim.js`, `test-jj-economy.js`, `test-five-tunes.js`, `test-region-guards.js` and `test-ambush.js`, one at a time.

## Also

- **Renumber the prompt.** Your `card.tree.lacquer` prompt is section 92 in `core/materials/PROMPTS-NEEDED.md`. Another branch also used 92 (a wool texture), later archived as 93. Renumber yours to the next free number on your branch, then run the prompts check (`tools/check_prompts.py`).
- **Report.** Add a "Fix round" section to `HANDOFF-GEMINI-LACQUERWARE-RESULT.md` with:
  - the new commit ids;
  - the recipe as written;
  - the tonnages before and after (made, exported, end stock);
  - the test counts.
