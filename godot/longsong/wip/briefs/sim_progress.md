# The residents' simulation of Longsong: what stands (2026-12-29, 12:50 UTC)

## Where the files are
- I write in a private view of the project (`/tmp/claude-0/s/204396838936/scratchpad/work/sim/proj`, `.../mine`) and put a file into the house only after a run has proved it.
  What lies in `godot/longsong/ls_sim_{plan,week,layer}.gd` now is still the old state without `get_player_inv`: the scene goes on leaving the sim out.
- The web was made again at 12:23 (10,542 places in one piece, 22,175 ways, 185 groups, 86 stores; chronicle, silence, abbot, hours, debate and garden are in it): `godot/longsong/data/walk.json`.
  Not built yet, so standing on floors of mine: welcome, closed, dojo, stillness, tithe, press, hands, run.
- The page of numbers (hour by hour, each weekday, each zone, twenty people's days): `/tmp/claude-0/s/204396838936/scratchpad/work/longsong_week.txt` (12:39).

## The five stages
All five are written and have run headless: people, meals, goods, carriers, money, week, affairs, visitors, tithe, Gifts, `describe`, the stage, `tools/sim_day.gd`; the whole scene has come up with the sim,
the stage and the figures in it (1,673 people, no script error; pictures of the road, the carts and the Opening taken).
Last full run: `work/sim/week13.*.txt`, 12:21 to 12:39 (nine days watched; the house's test: eight days a minute at a time, a skip to the Gifts of the next season, thirty days, a year in weeks; the stage; the page).
`longsong_house_sim_test: FAIL, 4 of 41 checks failed`. The town audit's last run is week12's, three days: `town_audit longsong_house: FAIL, 2 of 25 checks failed` (people in one spot at the hatch, mended since; stores nobody has recorded, 20).

| what | wanted | last run |
|---|---|---|
| main meal in the Refectory, ordinary day | 78 in 100 | 78.4 to 78.6; Vensḍē 76.5, Tarsḍē 74.9 |
| three bowls a day | all | all; the longest gap 8 h 29 min, one novice (FAILS; mends in week14) |
| no ark empty | never | 7 sat down to nothing, all at the keepers' table (FAILS; their food came too late from day 3 on; mends in week14) |
| tea to it | all but 60 | 267 of 43,200 bowls without (FAILS, the same cause) |
| ways not found | none | 22, all novices sent to the Hall of Stillness behind the third ropes on Tarsḍē (FAILS; mends in week14) |
| time spent on one's feet | 15 in 100 | 14.97, of the house alone 14.24 |
| cushions at the Opening / Closing | 740 | 651 to 678 / 646 to 676 |
| jumps, ropes, beds, seats, people in one spot | none | none |
| the wheel with two, the gate with one | always | always |
| ring, masters, onlookers on Vensḍē | 34, 8, 300 | 34, 8, 310 (36 of them children); on no other day |
| somebody reads while they eat | always | 477 of 483 minutes, on Tarsḍē nobody |
| the Great Stillness | 250 at every hour | 245 to 492 |
| no workshop empty | never | never |
| tithe on Manḍē | 4,800 kg | 4,800 booked, weighed and in the bins, three Manḍēs |
| Gifts, days 5 to 7 and 96 to 98 | the list | exact in both seasons |
| packs at the crown | 18 | 18 every night |
| ledger, accounts over a month and a year | 1e-3 | 0.000000, and to the hundredth of a Talent |
| barn through a year | never empty | barley never under 21 t, tsampa 1.9 t |
| a skip of 87 days | under 1 s | 0.75 s |
| a minute | 4 ms, 12 at most | 2.8 on average; 5 of 11,016 over 12 (15.8 at most) |

## For whoever puts the crowd into the scene
Every door asks `host.someone_near()` four to eight times a second, and that walks through all 1,673 people: 1.39 ms a door, 141 doors measured. My layer answers the same question in 0.022 ms (`someone_at`, the same
answers at all 141). `longsong.gd` needs four lines for it before the crowd goes in; they are in the report.

## Now
Mends for the four are written; the run that tries them (week14: nine days, the test, seven days of the audit, the other three feasts) waits at the lane since 12:46.
Then: install, look at the scene once with `--no-crowd --sim`, pictures with the figures, every fault of the test once (`--bad=all`), report.
