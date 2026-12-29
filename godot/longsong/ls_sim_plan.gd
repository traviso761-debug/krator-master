extends RefCounted
## WHO LIVES AT LONGSONG, WHERE, AND WHAT IS WHERE: the residents' simulation reads this and nothing else of the building. It takes the web of ways, the places
## and the stores that the builders recorded (data/walk.json, tools/sim_export.gd made it), puts something in their stead where a zone is not built yet, and gives
## everybody a calling, a bed, a cushion and a seat at the Table. No room is drawn here and nobody walks: ls_sim_week.gd says when, ls_sim_layer.gd walks them,
## ls_sim_goods.gd carries, cooks and pays.
##
## THE YEAR'S GRAIN, worked out before anything was carried (364 days; everything in tonnes of barley):
##   out  1,240 at home (1,270 less thirty abroad) x 0.50 kg of tsampa a day (0.15 at the Opening, 0.20 at the Table, 0.15 in the evening)           620 kg
##        three hundred who eat late have a bowl between, 0.05 kg                                                                                     15 kg
##        pilgrims, valley people, carters, drovers, embassies: seventy bowls of 0.15 kg on a middling day, more on a Sanḍē                             12 kg
##        647 kg of tsampa a day are 719 kg of barley (a tenth is lost in the roasting and the sieve), and that is                                        262 t a year
##        what mice, damp and the harvest's own dust take of a full barn (one in four thousand a day)                                                    4 t
##   in   the tithe, two sevenths of what the twelve hamlets harvest. 2,840 people eat 632 t of 940 and keep 40 t of seed; the house has 268 t. It does not come
##        evenly: a Manḍē of spring brings 96 sacks (4.8 t, tit.book), of summer 60, of autumn, after the harvest, 176, of winter 80: 13 x 412 sacks       268 t
##        the house's own fields below the avenue, eight hectares, cut in the first four weeks of autumn                                                     14 t
##   so   282 in, 266 out: the barn gains what a bad year takes. It is at its lowest, about five weeks' bread, in the last days of summer, before the new barley; it
##        is full (about 100 t in its twelve bins) at the end of autumn; and nothing has to be bought. What is over is what goes back up the road when a hamlet has
##        had hail (tit.book: "it sent all of it back, by the same road, in the same sacks").
##   With the barley go 3 kg of butter, 1.2 kg of brick tea and 0.8 kg of salt to a hundred of butter tea; 1,340 kg of it are drunk on a day: 14.6 t of butter a
##   year from the two herding hamlets (five eighths of what they churn), 5.9 t of tea (a fifth of it out of the Gifts, the rest by the caravan) and 3.9 t of salt.

const House := preload("res://longsong/ls_plan.gd")
const KTownWalk := preload("res://krator/sim/town/ktown_walk.gd")
const KSimNames := preload("res://krator/ksim_names.gd")
const WALK := "res://longsong/data/walk.json"

## who may tread where: the ring of trust one goes as far as (PLAN.md 2). A lay servant goes as a novice does, and up the Red Pantry's stair
const TRUST := {"guest": 0, "novice": 1, "monk": 2, "elder": 3, "keeper": 4, "house": 5}
const REACH := [1, 2, 3, 4, 5, 2]
const PANTRY := ["run.red", "abb.pantry"]
## where nobody is to stand, though there is room: [room, place, metres]. (One place on the Floor is worn, and a card says so)
const LEFT_FREE := [["doj.floor", Vector2(-75.4, 55.6), 1.1]]

## stairs in a shaft: rooms whose floor is a flight from their lowest door to their highest
const SHAFTS := ["han.stair", "han.hoist", "run.red", "clo.stair", "sil.spiral"]

# ------------------------------------------------------------------ the ward, until it is built: REPLACE THIS TABLE when its builder records doors
## door: where one comes out of it on the avenue; min: how many minutes inside it the house lies; seats: how many can eat there
const DOORS := {"west": Vector3(-40.3, -7.5, -112), "east": Vector3(40.3, -7.5, -112), "road": Vector3(0, -7.5, -262)}
const WARD := {
	"ward.lay.w": {"door": "west", "min": 4.0, "name": "a house in the ward"}, "ward.lay.e": {"door": "east", "min": 4.0, "name": "a house in the ward"},
	"ward.barracks": {"door": "east", "min": 3.0, "name": "the barracks"}, "ward.hostel": {"door": "west", "min": 3.0, "name": "the hostel"},
	"ward.scholars": {"door": "west", "min": 3.0, "name": "the scholars' house"}, "ward.serai": {"door": "east", "min": 6.0, "name": "the caravanserai"},
	"ward.market": {"door": "west", "min": 5.0, "name": "the market"}, "ward.orchard": {"door": "west", "min": 8.0, "name": "the orchard"},
	"ward.fields": {"door": "road", "min": 12.0, "name": "the fields"}, "ward.stables": {"door": "east", "min": 5.0, "name": "the stables"},
	"ward.hall.w": {"door": "east", "min": 3.0, "seats": 50, "name": "the wardens' table"}, "ward.hall.h": {"door": "west", "min": 3.0, "seats": 60, "name": "the hostel's table"},
	"ward.hall.f": {"door": "west", "min": 7.0, "seats": 40, "name": "the field hall"}, "ward.hall.m": {"door": "west", "min": 5.0, "seats": 20, "name": "the market's tables"},
	"valley": {"door": "road", "min": 0.0, "name": "the valley"}, "abroad": {"door": "road", "min": 0.0, "name": "the road"},
}

# ------------------------------------------------------------------ where people are when they are somewhere
## key, room, what one does there, the builders' word for it, how many are wanted, pose, height, which recorded groups it is (zone/id); then {to: what one looks
## at, gap: how far apart, off: how far from the middle at least, round: about whose middle}. A zone that was not built when this was written has no ids: whatever its
## builder records in that room for that act is taken. What is missing is made out of the web's own places (`made`), and `short` says so
const GROUPS := [
	# the front
	["road", "fro.road", "GUARD", "", 2, "stand", 0.0, [], {"rows": [[-2.7, -206, 5.4, 0, 2, PI]]}], ["bridge", "fro.road", "REST", "", 6, "sit", 0.45, ["front/fro.bridge"]],
	["stones", "fro.road", "PILGRIM", "", 12, "stand", 0.0, ["front/fro.stones"]], ["gate", "fro.gate", "GUARD", "", 4, "stand", 0.0, ["front/fro.gate"]],
	["drums", "fro.gate", "PRAY", "", 3, "stand", 0.0, ["front/fro.drums"]], ["avenue", "fro.avenue", "TALK", "", 26, "stand", 0.0, ["front/fro.walk"]],
	["pears", "fro.avenue", "WORK", "garden", 24, "stand", 0.0, ["front/fro.pears"]], ["avenue.watch", "fro.avenue", "GUARD", "", 2, "stand", 0.0, [], {"rows": [[-8.3, -108.0, 16.6, 0, 2, PI]]}],
	["water", "fro.foot", "REST", "", 15, "sit", 0.45, ["front/fro.still"]], ["fires", "fro.foot", "WORK", "fires", 4, "stand", 0.0, ["front/fro.fires"]],
	["sweep.foot", "fro.foot", "SWEEP", "sweep", 4, "stand", 0.0, [], {"at": [0, -24], "gap": 6.0}], ["cart.line", "fro.foot", "STAND", "", 24, "stand", 0.0, [], {"beside": "LINE"}], ["carts", "fro.foot", "STAND", "", 24, "stand", 0.0, [], {"beside": "PARK"}],
	["ring", "fro.drill", "DRILL", "", 34, "stand", 0.0, ["front/fro.drill"], {"rows": [[-69.2, -41.4, 2.6, 0, 2, PI]]}], ["masters", "fro.drill", "DRILL", "master", 8, "stand", 0.0, ["front/fro.master"], {"rows": [[-73.1, -55.4, 5.2, 0, 3, 0.0], [-80.2, -48.65, 0, 0, 1, PI * 0.5], [-55.6, -48.65, 0, 0, 1, -PI * 0.5], [-67.9, -38.6, 0, 0, 1, PI], [-79.5, -56.1, 0, 0, 1, PI]]}],
	["tiers", "fro.drill", "WATCH", "", 160, "sit", 0.45, ["front/fro.steps"]], ["paving", "fro.drill", "WATCH", "", 160, "stand", 0.0, ["front/fro.round"], {"rows": [[-85.0, -32.2, 1.3, 0, 26, PI], [-49.4, -53.6, 0, 1.3, 13, -PI * 0.5], [-86.6, -53.6, 0, 1.3, 13, PI * 0.5], [-70.6, -31.2, 1.3, 0, 4, PI]]}],
	["posts", "fro.drill", "DRILL", "", 4, "stand", 0.0, ["front/fro.posts"]], ["bouts", "fro.drill", "DRILL", "", 24, "stand", 0.0, [], {"at": [-68, -46], "gap": 1.7}], ["drill.watch", "fro.drill", "GUARD", "", 1, "stand", 0.0, [], {"rows": [[-47.3, -41.2, 0, 0, 1, -PI * 0.5]]}],
	["scale.yard", "fro.foot", "WORK", "weigh", 2, "stand", 0.0, ["front/fro.scale"]], ["sacks", "fro.foot", "WORK", "carry", 5, "stand", 0.0, ["front/fro.sacks"]],
	["lists", "fro.foot", "WORK", "carry", 5, "stand", 0.0, ["front/fro.lists"]], ["steps", "fro.stair", "REST", "", 4, "stand", 0.0, ["front/fro.step"]],
	["sweep.stair", "fro.stair", "SWEEP", "sweep", 8, "stand", 0.0, [], {"gap": 4.0}], ["head", "fro.terrace", "GUARD", "", 2, "stand", 0.0, [], {"rows": [[3.6, -0.2, 0, 0, 1, -PI * 0.5], [1.3, 4.9, 0, 0, 1, -2.6]]}],
	["sill", "fro.terrace", "REST", "", 18, "sit", 0.45, ["front/fro.sill"]], ["edge", "fro.terrace", "WATCH", "", 6, "stand", 0.0, ["front/fro.edge"]],
	["cloth", "fro.terrace", "WORK", "carry", 30, "stand", 0.0, [], {"at": [0, 6], "to": [0, -14], "gap": 0.9}], ["threshold", "fro.terrace", "STAND", "", 40, "stand", 0.0, [], {"to": [0, -40], "gap": 1.3}], ["masonry", "fro.stair", "WORK", "repair", 4, "stand", 0.0, [], {"gap": 5.0}], ["sweep.sill", "fro.terrace", "SWEEP", "sweep", 3, "stand", 0.0, [], {"gap": 9.0}],
	["horns.roof", "fro.roof", "RITE", "horns", 2, "stand", 0.0, ["front/fro.horns"]],
	# the Asking, the Hall, the chapels
	["porter", "ask.porter", "WORK", "porter", 1, "sit", 0.45, ["asking/ask.desk"]], ["ask.eat", "ask.porter", "EAT", "", 6, "sit", 0.45, ["asking/ask.table"]],
	["ask.bench", "ask.way", "REST", "", 6, "sit", 0.47, ["asking/ask.bench"]], ["book", "ask.way", "STAND", "", 1, "stand", 0.0, ["asking/ask.book"]],
	["ask.gate", "ask.way", "GUARD", "", 2, "stand", 0.0, ["asking/ask.gate"]], ["ask.rail", "ask.arms", "WORK", "arms", 2, "stand", 0.0, ["asking/ask.rail"]],
	["brooms", "ask.brooms", "WORK", "sweep", 2, "stand", 0.0, ["asking/ask.brooms"]],
	["hal.bench", "hal.forty", "REST", "", 20, "sit", 0.455, ["hall/hal.benches"]], ["hal.wheel", "hal.forty", "PILGRIM", "", 9, "stand", 0.0, ["hall/hal.wheel"]],
	["polish", "hal.forty", "WORK", "polish", 6, "kneel", 0.0, ["hall/hal.cloths"]], ["sweep.hall", "hal.forty", "SWEEP", "clean", 5, "stand", 0.0, ["hall/hal.sweep"]],
	["hal.door", "hal.forty", "GUARD", "", 2, "stand", 0.0, ["hall/hal.door"]], ["hal.ropes", "hal.forty", "GUARD", "", 2, "stand", 0.0, ["hall/hal.ropes"]],
	["board", "hal.forty", "STAND", "", 3, "stand", 0.0, ["hall/hal.week"]], ["hal.lamps", "hal.forty", "WORK", "carry", 2, "stand", 0.0, ["hall/hal.lamps"]],
	["founders", "cha.founders", "KNEEL", "", 16, "kneel", 0.12, ["chapels/cha.steps"]], ["lamps", "cha.lamps", "KNEEL", "", 24, "kneel", 0.02, ["chapels/cha.runners"]],
	["wicks", "cha.lamps", "WORK", "clean", 2, "sit", 0.45, ["chapels/cha.wicks"]],
	# to ask and to give
	["pairs", "deb.court", "DEBATE", "", 96, "cushion", 0.1, ["debate/deb.sit", "debate/deb.clap"], {"gap": 1.15, "two": true}], ["circles", "deb.court", "DEBATE", "", 2, "stand", 0.0, ["debate/deb.rings"], {"at": [-46, 31], "gap": 2.6}],
	["deb.bench", "deb.court", "WATCH", "", 19, "sit", 0.42, ["debate/deb.bench"], {"gap": 0.8, "edge": true}], ["deb.arches", "deb.court", "WATCH", "", 12, "stand", 0.0, ["debate/deb.arches"], {"gap": 1.4, "edge": true}],
	["sweep.court", "deb.court", "WORK", "clean", 4, "stand", 0.0, ["debate/deb.wash"], {"gap": 6.0}],
	["dance", "deb.court", "DRILL", "", 36, "stand", 0.0, [], {"at": [-46, 31], "rings": [[2.2, 6], [3.9, 12], [5.6, 18]]}],
	["undecided", "deb.gallery", "WATCH", "", 90, "sit", 0.45, ["debate/deb.undecided"], {"to": [-46, 31], "gap": 0.8}],
	["desks", "rea.hall", "READ_IN", "", 64, "sit", 0.485, ["readers/read"]], ["rea.up", "rea.hall", "STUDY", "", 8, "sit", 0.485, ["readers/up"]],
	["issue", "rea.hall", "WORK", "clerk", 2, "sit", 0.45, ["readers/issue"]], ["rea.cart", "rea.hall", "WORK", "clerk", 2, "stand", 0.0, ["readers/cart"]],
	["cloaks", "rea.cloaks", "WORK", "clerk", 1, "stand", 0.0, ["readers/cloaks"]], ["answers", "rea.answers", "WORK", "clerk", 1, "sit", 0.45, ["readers/reader"]],
	["witness", "tes.wait", "SIT", "", 12, "sit", 0.44, ["testimony/bench"]], ["listeners", "tes.hall", "WATCH", "", 24, "sit", 0.455, ["testimony/watch"]],
	["tes.clerks", "tes.hall", "WORK", "clerk", 3, "sit", 0.45, ["testimony/clerks", "testimony/third"]], ["stone", "tes.hall", "TALK", "", 1, "stand", 0.0, ["testimony/stone"]],
	["secretary", "tes.secretary", "WORK", "clerk", 1, "sit", 0.485, ["testimony/secretary"]], ["letters", "tes.secretary", "WORK", "clerk", 2, "sit", 0.45, ["testimony/letters"]],
	["wel.seat", "wel.hall", "SIT", "", 24, "sit", 0.45, [], {"gap": 1.6}], ["wel.stand", "wel.hall", "STAND", "", 16, "stand", 0.0, [], {"gap": 1.1, "to": [44, 31]}],
	["wel.serve", "wel.hall", "WORK", "carry", 3, "stand", 0.0, [], {"gap": 4.0}], ["given", "wel.gifts", "STAND", "", 5, "stand", 0.0, [], {"gap": 3.0}],
	["moss", "wel.moss", "REST", "", 4, "sit", 0.45, [], {"gap": 3.0}], ["moss.tend", "wel.moss", "WORK", "garden", 3, "stand", 0.0, [], {"gap": 4.0}],
	["wel.bath", "wel.bath", "WASH", "", 4, "sit", 0.45, [], {"gap": 1.5}],
	["wel.g1", "wel.g1", "SLEEP", "", 1, "lie", 0.4, []], ["wel.g2", "wel.g2", "SLEEP", "", 1, "lie", 0.4, []], ["wel.g3", "wel.g3", "SLEEP", "", 1, "lie", 0.4, []],
	["wel.g4", "wel.g4", "SLEEP", "", 1, "lie", 0.4, []], ["wel.g6", "wel.g6", "SLEEP", "", 1, "lie", 0.4, []],
	# the wheel
	["cushion", "ass.hall", "PRAY", "", 624, "cushion", 0.155, ["assembly/ass.monks"]], ["cushion.n", "ass.hall", "PRAY", "", 24, "cushion", 0.155, ["assembly/ass.novices"]],
	["cushion.g", "ass.hall", "PRAY", "", 52, "cushion", 0.155, ["assembly/ass.guests"]], ["bench.e", "ass.hall", "PRAY", "", 40, "sit", 0.46, ["assembly/ass.elders"]],
	["coppers", "ass.hall", "WORK", "cook", 8, "stand", 0.0, ["assembly/ass.tea"]], ["lectern", "ass.hall", "STAND", "", 1, "stand", 0.0, ["assembly/ass.reader"]],
	["brass", "ass.hall", "STAND", "", 100, "stand", 0.0, [], {"line": [[0, 76], [0, 108]], "gap": 0.62}], ["aisle", "ass.hall", "CARRY", "carry", 24, "stand", 0.0, [], {"gap": 1.2, "serves": ["cushion", "cushion.n", "cushion.g", "bench.e"]}], ["sweep.ass", "ass.hall", "SWEEP", "sweep", 6, "stand", 0.0, [], {"gap": 5.0, "over": ["brass", "aisle"]}],
	["gong", "ass.gallery", "RITE", "gong", 1, "stand", 0.0, ["assembly/ass.gong"]], ["horns", "ass.gallery", "RITE", "horns", 2, "stand", 0.0, ["assembly/ass.horns"]],
	["gallery", "ass.gallery", "REST", "", 8, "stand", 0.0, [], {"gap": 9.0, "to": [0, 92]}], ["turner", "ass.crown", "WORK", "repair", 1, "cushion", 0.155, ["assembly/ass.turner"]],
	["pour", "ass.crown", "WORK", "carry", 2, "stand", 0.0, [], {"gap": 1.0, "to": [0, 92]}], ["crown", "ass.crown", "WORK", "carry", 6, "stand", 0.0, [], {"gap": 0.8, "to": [0, 92]}],
	["wheels", "rou.n", "PRAY", "", 36, "stand", 0.0, ["round/rou.wheels"]], ["ropes", "rou.e", "GUARD", "", 4, "stand", 0.0, ["round/rou.ropes"]],
	["pebbles", "rou.s", "REST", "", 1, "sit", 0.66, ["round/rou.pebbles"]], ["spout", "rou.n", "REST", "", 1, "stand", 0.0, ["round/rou.water"]],
	["sweep.round", "rou.n", "SWEEP", "sweep", 3, "stand", 0.0, [], {"gap": 9.0}], ["sweep.south", "rou.s", "SWEEP", "sweep", 3, "stand", 0.0, [], {"gap": 9.0}],
	# the Table and the kitchen
	["table", "tab.hall", "EAT", "", 320, "sit", 0.45, ["table/tab.eat"]], ["table.g", "tab.hall", "EAT", "", 24, "sit", 0.45, ["table/tab.guests"]],
	["table.lay", "tab.hall", "WORK", "carry", 8, "stand", 0.0, ["table/tab.carry"]], ["table.read", "tab.hall", "READ_IN", "", 1, "cushion", 0.12, ["table/tab.read"]],
	["table.mend", "tab.hall", "WORK", "mend", 1, "cushion", 0.12, ["table/tab.mend"]], ["lavabo", "tab.lavabo", "WASH", "", 8, "stand", 0.0, ["table/tab.wash"]],
	["cook", "kit.round", "WORK", "cook", 16, "stand", 0.0, ["kitchen/kit.cook"]], ["kit.eat", "kit.round", "EAT", "", 6, "stand", 0.0, ["kitchen/kit.eat"]],
	["bake", "kit.bake", "WORK", "cook", 5, "stand", 0.0, ["kitchen/kit.bake"]], ["scull", "kit.scull", "WORK", "clean", 8, "stand", 0.0, ["kitchen/kit.clean"]], ["dryers", "kit.scull", "WORK", "clean", 6, "stand", 0.0, [], {"gap": 1.1}],
	["hatch", "kit.hatch", "WORK", "carry", 3, "stand", 0.0, ["kitchen/kit.out"]], ["larder", "kit.scull", "WORK", "carry", 9, "stand", 0.0, ["kitchen/kit.in"], {"gap": 1.0, "at": [78.0, 50.0]}],
	# the Sleeping House
	["beds.open", "cel.court", "SLEEP", "", 6, "lie", 0.385, ["cells/cel.sleep", "cells/cel.mat"]], ["sickbed", "cel.sick", "SICK", "", 12, "lie", 0.385, ["cells/cel.beds"]],
	["heal", "cel.sick", "WORK", "mend", 3, "stand", 0.0, ["cells/cel.heal"]], ["basin", "cel.bath", "WASH", "", 8, "sit", 0.29, ["cells/cel.basin"]],
	["pool", "cel.bath", "WASH", "", 12, "cushion", 0.0, ["cells/cel.pool"]], ["dry", "cel.bath", "WASH", "", 4, "sit", 0.45, ["cells/cel.dry"]],
	["warm", "cel.sick", "REST", "", 4, "sit", 0.45, ["cells/cel.warm"]], ["cel.wait", "cel.cross", "REST", "", 2, "sit", 0.47, ["cells/cel.wait"]],
	["cel.board", "cel.lobby", "STAND", "", 1, "stand", 0.0, [], {"spot": [28.15, 90.25], "to": [28.22, 89.33]}],
	["cel.bench", "cel.lobby", "REST", "", 2, "sit", 0.455, ["cells/cel.bench"]], ["sweep.cells", "cel.court", "SWEEP", "sweep", 4, "stand", 0.0, [], {"gap": 9.0}],
	# the School
	["sand", "sch.l1", "STUDY", "", 30, "cushion", 0.1, ["school/sand"]], ["evidence", "sch.l2", "STUDY", "", 28, "sit", 0.455, ["school/evidence"]],
	["study", "sch.study", "STUDY", "", 48, "sit", 0.45, ["school/study"]], ["slow", "sch.slow", "SIT", "", 26, "cushion", 0.1, ["school/slow"]],
	["forms", "sch.forms", "DRILL", "", 36, "stand", 0.0, ["school/forms"]], ["mess", "sch.mess", "EAT", "", 80, "sit", 0.455, ["school/mess"]],
	["teach.sand", "sch.l1", "WORK", "clerk", 1, "sit", 0.45, ["school/teacher"]], ["teach.evidence", "sch.l2", "WORK", "clerk", 1, "stand", 0.0, ["school/marking"]],
	["teach.novices", "sch.master", "WORK", "clerk", 1, "sit", 0.36, ["school/tenzin"]], ["teach.forms", "sch.forms", "DRILL", "master", 2, "stand", 0.0, [], {"gap": 5.0}],
	["teach.slow", "sch.slow", "STAND", "", 1, "stand", 0.0, []], ["sweep.board", "sch.board", "SWEEP", "sweep", 8, "stand", 0.0, [], {"gap": 3.0}], ["teach.study", "sch.study", "WALK", "", 2, "stand", 0.0, [], {"gap": 6.0}],
	# the Restoration Halls and the Catalogue
	["mend", "res.lens", "WORK", "repair", 21, "sit", 0.45, ["restore/res.mend"], {"gap": 2.0}], ["great", "res.lens", "WORK", "polish", 2, "stand", 0.0, ["restore/res.great"]],
	["grind", "res.lens", "WORK", "grind", 4, "sit", 0.45, ["restore/res.small"], {"gap": 2.0}], ["seals", "res.fire", "WORK", "repair", 3, "sit", 0.45, ["restore/res.seals"]],
	["kiln", "res.fire", "WORK", "forge", 5, "stand", 0.0, ["restore/res.hot"]], ["bind", "res.books", "WORK", "bind", 14, "sit", 0.45, ["restore/res.bind"]],
	["res.eat", "res.tea", "EAT", "", 40, "sit", 0.45, ["restore/res.eat"]],
	["read", "cat.reading", "READ_IN", "", 120, "sit", 0.47, ["catalogue/cat.read"]], ["sort", "cat.hall", "WORK", "clerk", 14, "sit", 0.45, ["catalogue/cat.sort"]],
	["cat.keep", "cat.keep", "WORK", "clerk", 1, "sit", 0.47, ["catalogue/cat.keeps"]], ["cat.top", "cat.hall", "WORK", "clerk", 1, "sit", 0.45, ["catalogue/cat.top"], {"at": [-46, 132]}],
	["cat.drawers", "cat.hall", "WORK", "clerk", 8, "stand", 0.0, [], {"gap": 5.0}],
	["peoples", "sta.one", "STUDY", "", 24, "sit", 0.47, ["stacks/sta.study1"]], ["ancients", "sta.two", "STUDY", "", 24, "sit", 0.45, ["stacks/sta.study2"]],
	["sta.clerk", "sta.one", "WORK", "clerk", 3, "sit", 0.47, ["stacks/sta.clerk1", "stacks/sta.keep1"]], ["sta.clerk2", "sta.two", "WORK", "clerk", 3, "stand", 0.0, ["stacks/sta.clerk2", "stacks/sta.keep2"]],
	["orders", "dee.three", "STUDY", "", 10, "sit", 0.47, ["deep/dee.study2", "deep/dee.stand", "deep/dee.rolls", "deep/dee.study1"]], ["dee.keep", "dee.three", "WORK", "clerk", 1, "sit", 0.47, ["deep/dee.keep1"]],
	["strange", "dee.four", "WATCH", "", 1, "sit", 0.47, ["deep/dee.keep2"]], ["rests", "nec.b", "REST", "porter", 16, "stand", 0.0, ["neck/nec.rest"]],
	["grille", "nec.a", "GUARD", "", 1, "sit", 0.45, ["neck/nec.keep"]], ["sta.gate", "sta.one", "GUARD", "", 1, "stand", 0.0, [], {"at": [2.2, 99.4], "to": [0, 96]}],
	# the west: the Garden, the Floor, the Closed Ward, Stillness
	["rake", "gar.days", "WORK", "garden", 3, "stand", 0.0, ["garden/gar.rakes"], {"given": [[-52.4, 39.58, 61.3, 2.0944, -58.6, 39.58, 61.0], [-41.1, 39.58, 66.3, -1.2217, -41.4, 39.58, 72.6]]}], ["gar.cushions", "gar.days", "PRAY", "", 24, "cushion", 0.085, ["garden/gar.cushions"], {"gap": 1.1, "edge": true, "flat": true}],
	["gar.book", "gar.days", "WORK", "clerk", 1, "cushion", 0.085, ["garden/gar.book"], {"edge": true, "flat": true}], ["gar.round", "gar.days", "WALK", "", 6, "stand", 0.0, ["garden/gar.round"], {"gap": 5.0, "flat": true}],
	["gravel", "gar.days", "SWEEP", "sweep", 24, "stand", 0.0, [], {"gap": 1.8, "flat": true}], ["boards", "gar.days", "REST", "", 20, "sit", 0.42, ["garden/gar.edge"], {"rows": [[-57.6, 72.72, 1.2, 0, 3, PI], [-44.5, 72.72, 2.2, 0, 2, PI], [-37.2, 72.72, 1.2, 0, 3, PI], [-58.72, 62.9, 0, 1.2, 3, PI * 0.5], [-58.72, 56.6, 0, 1.2, 3, PI * 0.5]], "y": 39.58, "back": 0.33}],
	["floor", "doj.floor", "DRILL", "", 24, "stand", 0.0, [], {"gap": 1.9}], ["floor.edge", "doj.floor", "WATCH", "", 10, "kneel", 0.0, [], {"gap": 1.1, "edge": true}],
	["staves", "doj.arms", "WORK", "polish", 2, "stand", 0.0, [], {"gap": 3.0}], ["bones", "doj.bones", "WORK", "mend", 1, "stand", 0.0, []], ["bones.wait", "doj.bones", "SICK", "", 2, "sit", 0.45, [], {"gap": 1.4}],
	["masters.room", "doj.masters", "REST", "", 4, "sit", 0.45, [], {"gap": 1.6}], ["doj.beds", "doj.masters", "SLEEP", "", 0, "lie", 0.4, []], ["sti.beds", "sti.masters", "SLEEP", "", 0, "lie", 0.4, []],
	["clo.tend", "clo.garden", "WORK", "garden", 1, "stand", 0.0, []], ["clo.clerk", "clo.r2", "WORK", "clerk", 1, "sit", 0.45, []], ["clo.bed", "clo.r2", "SLEEP", "", 1, "lie", 0.4, []], ["clo.hall", "clo.hall", "SIT", "", 4, "sit", 0.45, [], {"gap": 1.6}],
	["sit", "sti.hall", "PRAY", "", 120, "cushion", 0.1, [], {"gap": 1.05, "to": [-75, 90]}], ["held", "sti.garden", "REST", "", 6, "sit", 0.45, [], {"gap": 3.0, "to": [-62, 90], "edge": true}],
	["held.tend", "sti.garden", "WORK", "garden", 2, "stand", 0.0, [], {"gap": 6.0}], ["sti.shoes", "sti.lobby", "WORK", "clean", 1, "stand", 0.0, []],
	# the Red Palace
	["red.desk", "red.hall", "WORK", "copy", 1, "sit", 0.45, ["red/red.desk"]], ["red.door", "red.hall", "GUARD", "", 1, "sit", 0.45, ["red/red.door"]],
	["lost", "red.lost", "SIT", "", 6, "sit", 0.45, ["red/red.benches"]],
	# (the pen, a year that has been taken out, the ink and the index; the last two of the Chroniclers' stools and of their chairs stand back to back with a screen between)
	["chronicle", "chr.hall", "WORK", "copy", 4, "sit", 0.45, ["chronicle/chr.pen", "chronicle/chr.old", "chronicle/chr.ink"], {"at": [0, 134], "gap": 1.5}], ["chr.read", "chr.hall", "WATCH", "", 3, "stand", 0.0, ["chronicle/chr.read"], {"gap": 2.0}],
	["chr.evening", "chr.hall", "WATCH", "", 5, "sit", 0.435, ["chronicle/chr.evening"], {"at": [0, 139], "to": [0, 139], "gap": 1.1}], ["chr.rule", "chr.hall", "WORK", "clerk", 1, "stand", 0.0, [], {"spot": [1.2, 139.2], "to": [0.2, 139.08]}],
	["chroniclers", "chr.clerks", "WORK", "copy", 14, "sit", 0.45, ["chronicle/chr.clerk", "chronicle/chr.clerkc"], {"gap": 1.6}],
	["two.scales", "chr.treasury", "WORK", "weigh", 2, "stand", 0.0, ["chronicle/chr.weigh"], {"gap": 2.0}], ["treasury", "chr.treasury", "GUARD", "", 2, "stand", 0.0, ["chronicle/chr.guard"], {"gap": 3.0}],
	["council", "chr.council", "SIT", "", 10, "sit", 0.45, ["chronicle/chr.eleven"], {"at": [0, 131], "to": [0, 131], "gap": 2.2, "off": 3.4}], ["chr.hear", "chr.council", "SIT", "", 12, "sit", 0.455, ["chronicle/chr.hear"], {"gap": 1.4, "to": [0, 131]}],
	["elder.rooms", "sil.corridor", "SLEEP", "", 4, "stand", 0.0, [], {"doors": ["sil.corridor>sil.e1", "sil.corridor>sil.e2", "sil.corridor>sil.e3", "sil.corridor>sil.e4"]}],
	["radio", "sil.radio", "WORK", "clerk", 4, "sit", 0.45, [], {"gap": 1.3}], ["map", "sil.map", "WORK", "clerk", 4, "stand", 0.0, [], {"at": [56, 142], "to": [56, 142], "gap": 2.0, "off": 3.0}],
	["draw", "sil.draw", "WORK", "draw", 5, "sit", 0.45, [], {"gap": 1.8}], ["wardrobe", "sil.wardrobe", "WORK", "mend", 2, "stand", 0.0, [], {"gap": 2.4}],
	["abb.bed", "abb.bed", "SLEEP", "", 1, "lie", 0.4, ["abbot/abb.cot"]], ["abb.study", "abb.study", "SIT", "", 1, "sit", 0.45, ["abbot/abb.table#0"], {"at": [-5, 122]}], ["abb.guest", "abb.study", "STAND", "", 2, "stand", 0.0, [], {"at": [-1.9, 122], "to": [-4.9, 121.7], "gap": 1.1}],
	["abb.ante", "abb.ante", "SIT", "", 3, "sit", 0.45, ["abbot/abb.bench"], {"gap": 0.8}], ["abb.pantry", "abb.pantry", "WORK", "cook", 1, "stand", 0.0, ["abbot/abb.kettle"]], ["abb.week", "abb.pantry", "WORK", "clerk", 1, "stand", 0.0, ["abbot/abb.week"]],
	["abb.crates", "abb.pantry", "WORK", "carry", 1, "stand", 0.0, ["abbot/abb.crates"]], ["abb.cots", "abb.pantry", "SLEEP", "", 0, "lie", 0.44, ["abbot/abb.cots"]], ["abb.balcony", "abb.balcony", "WATCH", "", 1, "stand", 0.0, [], {"to": [0, 0]}],
	["hours", "hou.hall", "WORK", "repair", 3, "stand", 0.0, [], {"gap": 5.0}], ["observe", "hou.obs", "WATCH", "", 1, "stand", 0.0, []],
	["obs.desk", "hou.obs", "WORK", "clerk", 0, "sit", 0.46, ["hours/hou.desk"]], ["bees", "hou.west", "REST", "", 0, "sit", 0.455, ["hours/hou.westseat"]], ["low.roof", "hou.walk", "REST", "", 0, "sit", 0.47, ["hours/hou.eastseat"]],
	["sil.keep", "sil.corridor", "KEEP", "", 1, "stand", 0.0, ["silence/sil.keep"]],
	["watch.east", "hou.watch", "WATCH", "", 2, "sit", 0.45, ["hours/hou.windows"], {"gap": 2.0, "to": [120, 142]}], ["roof", "hou.walk", "WORK", "repair", 2, "stand", 0.0, [], {"gap": 6.0}],
	# down
	["kee.warden", "kee.gate", "WATCH", "", 1, "sit", 0.47, ["keepers/kee.warden"]], ["kee.watches", "kee.gate", "WORK", "repair", 4, "stand", 0.0, ["keepers/kee.wind", "keepers/kee.mender", "keepers/kee.early"]],
	["kee.waits", "kee.gate", "SIT", "", 0, "sit", 0.5, ["keepers/kee.waits"]],
	["kee.eat", "kee.table", "EAT", "", 12, "sit", 0.46, ["keepers/kee.table"]], ["kee.weigh", "kee.weigh", "WORK", "weigh", 3, "stand", 0.0, ["keepers/kee.scale"]], ["kee.book", "kee.weigh", "WORK", "clerk", 1, "sit", 0.47, ["keepers/kee.nights"]],
	["kee.bed", "kee.quiet", "SLEEP", "", 3, "lie", 0.24, ["keepers/kee.still"]], ["kee.sealed", "kee.sealed", "SIT", "", 1, "sit", 0.48, ["keepers/kee.sits"]],
	["wheel", "gla.cavern", "WATCH", "", 3, "stand", 0.0, ["glass/gla.bars"]], ["glass.sit", "gla.cavern", "SIT", "", 8, "cushion", 0.36, ["glass/gla.stones"]],
	["kee.loom", "kee.unmake", "WORK", "mend", 2, "sit", 0.54, ["keepers/kee.loom"]], ["kee.register", "kee.open", "WORK", "clerk", 1, "stand", 0.0, ["keepers/kee.register"]], ["kee.lamps", "kee.round", "WORK", "polish", 2, "stand", 0.0, ["keepers/kee.lamps"]],
	["nets", "gla.cavern", "WATCH", "", 8, "stand", 0.0, ["glass/gla.nets"]], ["cages", "dee.four", "STUDY", "", 3, "stand", 0.0, ["deep/dee.cages"]],
	["scoops", "gla.cavern", "WORK", "weigh", 2, "kneel", 0.0, ["glass/gla.scoops"]], ["packs", "gla.cavern", "WORK", "carry", 18, "stand", 0.0, ["glass/gla.shelf"], {"near": "gla.day", "gap": 0.9}],
	# the undercroft
	["weigh", "tit.scales", "WORK", "weigh", 2, "stand", 0.0, [], {"gap": 2.0}], ["tit.clerk", "tit.clerk", "WORK", "clerk", 1, "sit", 0.45, []],
	["bins", "tit.barn", "WORK", "carry", 8, "stand", 0.0, [], {"gap": 5.0}], ["unload", "tit.scales", "WORK", "carry", 6, "stand", 0.0, [], {"at": [71, 14], "gap": 1.6}], ["tit.stand", "tit.scales", "STAND", "", 6, "stand", 0.0, [], {"gap": 1.2}], ["scale.watch", "tit.scales", "GUARD", "", 1, "stand", 0.0, []],
	["press", "pre.hall", "WORK", "print", 24, "stand", 0.0, [], {"gap": 2.2}], ["hang", "pre.hall", "WORK", "print", 6, "stand", 0.0, [], {"gap": 4.0}], ["blocks", "pre.hall", "WORK", "draw", 8, "sit", 0.45, [], {"gap": 1.8}],
	["smith", "pre.smith", "WORK", "forge", 6, "stand", 0.0, [], {"gap": 2.4}], ["wood", "pre.wood", "WORK", "repair", 6, "stand", 0.0, [], {"gap": 2.2}],
	["han.eat", "han.hall", "EAT", "", 100, "sit", 0.45, [], {"gap": 0.8}], ["han.cook", "han.hall", "WORK", "cook", 3, "stand", 0.0, [], {"gap": 2.0}], ["han.rest", "han.hall", "REST", "", 20, "sit", 0.45, [], {"gap": 1.0, "edge": true}],
	# the Run
	["lamp.room", "run.lamp", "WORK", "clean", 6, "sit", 0.45, [], {"gap": 1.6}], ["wash", "run.laundry", "WORK", "launder", 10, "stand", 0.0, [], {"gap": 2.0}],
	["linen", "run.laundry", "WORK", "mend", 6, "sit", 0.45, [], {"gap": 1.6}], ["lines", "run.dry", "WORK", "launder", 6, "stand", 0.0, [], {"gap": 4.0}], ["looms", "run.dry", "WORK", "mend", 8, "sit", 0.45, [], {"gap": 2.6, "edge": true}],
]

## where one eats: its seats, and the arks and vats it eats out of (goods: ls_sim_goods.gd). `out` halls are in the ward and are not drawn
const HALLS := {
	"tab": {"name": "the Refectory", "seats": ["table", "table.g"], "room": "tab.hall"}, "mess": {"name": "the School's small hall", "seats": ["mess"], "room": "sch.mess"},
	"res": {"name": "the Workshops' Table", "seats": ["res.eat"], "room": "res.tea"}, "cat": {"name": "the archive pantry", "seats": ["read"], "room": "cat.reading"},
	"han": {"name": "the works' hall", "seats": ["han.eat"], "room": "han.hall"}, "kee": {"name": "the keepers' table", "seats": ["kee.eat"], "room": "kee.table"},
	"kit": {"name": "the kitchen", "seats": ["kit.eat"], "room": "kit.round"}, "ass": {"name": "the Assembly", "seats": ["cushion", "cushion.n", "cushion.g", "bench.e"], "room": "ass.hall"},
	"ask": {"name": "the porter's table", "seats": ["ask.eat"], "room": "ask.porter"}, "sick": {"name": "the Infirmary", "seats": ["sickbed", "heal"], "room": "cel.sick"},
	"deb": {"name": "the stand in the court", "seats": ["deb.bench"], "room": "deb.court"},
	"sil": {"name": "the radio's own pot", "seats": ["radio"], "room": "sil.radio"}, "abb": {"name": "the Red Pantry", "seats": ["abb.study"], "room": "abb.pantry"}, "wel": {"name": "the guests' hall", "seats": ["wel.seat"], "room": "wel.hall"},
	"ward.w": {"name": "the wardens' table", "out": "ward.hall.w"}, "ward.h": {"name": "the hostel's table", "out": "ward.hall.h"},
	"ward.f": {"name": "the field hall", "out": "ward.hall.f"}, "ward.m": {"name": "the market's tables", "out": "ward.hall.m"},
}

# ------------------------------------------------------------------ PRETENDED: what holds goods in rooms whose builder has recorded nothing of the kind (yet)
## id, room, what it is, good, what it holds now (kg), its room (m3), where (world x, z; the room's middle without), how many. A row is dropped as soon as a store
## of that good is recorded in that room. The report names the ones that finished zones owe
const PRETEND := [
	# the barn: twelve bins of the farming hamlets, three bays for what the others bring, the seed and what goes back
	["tit.bin", "tit.barn", "bin", "barley", 62000.0, 192.0, [], 12], ["tit.butter", "tit.barn", "jar", "butter", 1400.0, 3.2, [24, 38], 20], ["tit.wool", "tit.barn", "bale", "yak_wool", 900.0, 12.0, [20, 38], 18],
	["tit.paper", "tit.barn", "crate", "bark_paper", 1500.0, 7.0, [28, 38], 24], ["tit.silk", "tit.barn", "chest", "silk", 90.0, 1.2, [32, 38], 4], ["tit.salt", "tit.barn", "sack", "salt", 1100.0, 2.6, [50, 38], 30],
	["tit.tea", "tit.barn", "shelf", "tea_bricks", 1500.0, 4.2, [54, 38], 40], ["tit.oil", "tit.barn", "jar", "lamp_oil", 1300.0, 2.6, [58, 38], 20], ["tit.fruit", "tit.barn", "basket", "dried_fruit", 700.0, 3.0, [46, 38], 24],
	["tit.greens", "tit.barn", "basket", "vegetables", 1300.0, 6.0, [42, 38], 30], ["tit.wood", "tit.barn", "stack", "fuelwood", 9000.0, 26.0, [38, 14], 3], ["tit.incense", "tit.barn", "chest", "incense", 60.0, 0.4, [36, 38], 2],
	["tit.wares", "tit.barn", "shelf", "", 800.0, 2.0, [60, 36], 8],
	# where a load is set down for whoever takes it on ("": whatever comes; kg is what it bears, and it opens empty): the scales' floor, the yard, both ends of the hoist, the shelf in the Run
	["tit.floor", "tit.scales", "floor", "", 5000.0, 9.0, [68, 20], 1], ["tit.back", "tit.scales", "floor", "", 900.0, 2.0, [75.5, 15.5], 1], ["hoist.low", "han.low", "floor", "", 420.0, 1.2, [72.4, 42.4], 1], ["kit.hoist", "kit.scull", "floor", "", 420.0, 1.2, [75.9, 51], 1],
	["run.in", "run.east", "shelf", "", 300.0, 1.0, [94.5, 139], 1], ["run.out", "run.east", "shelf", "", 300.0, 1.0, [94.5, 143], 1],
	# the works' hall, the Restoration Halls' table, the Infirmary
	["han.ark", "han.hall", "ark", "tsampa", 190.0, 0.29, [-8, 14], 2], ["han.vat", "han.hall", "vat", "butter_tea", 0.0, 0.30, [-6, 14], 1], ["res.ark", "res.tea", "ark", "tsampa", 90.0, 0.16, [80, 137], 1],
	["res.vat", "res.tea", "vat", "butter_tea", 0.0, 0.12, [82, 137], 1], ["cel.ark", "cel.sick", "chest", "tsampa", 30.0, 0.06, [], 1], ["cel.vat", "cel.sick", "churn", "butter_tea", 0.0, 0.06, [], 1],
	["ask.pot", "ask.porter", "churn", "butter_tea", 0.0, 0.03, [], 1], ["tab.greens", "tab.hall", "basket", "vegetables", 0.0, 0.8, [66, 58], 8],
	["han.barley", "han.hall", "sack", "barley", 180.0, 0.30, [7, 14], 4], ["han.butter", "han.hall", "jar", "butter", 19.0, 0.03, [8, 14], 1], ["han.brick", "han.hall", "shelf", "tea_bricks", 9.5, 0.04, [9, 14], 1], ["han.salt", "han.hall", "jar", "salt", 9.0, 0.01, [10, 14], 1],
	["han.wood", "han.hall", "stack", "fuelwood", 200.0, 0.6, [10, 17], 1],
	["ass.butter", "ass.hall", "jar", "butter", 17.0, 0.03, [13.5, 79], 2], ["ass.brick", "ass.hall", "chest", "tea_bricks", 7.5, 0.03, [13.5, 79], 1], ["ass.salt", "ass.hall", "jar", "salt", 6.5, 0.01, [13.5, 105], 1], ["ass.wood", "ass.hall", "basket", "fuelwood", 90.0, 0.3, [13.5, 105], 4],
	# the press, the Lamp Room, the Laundry
	["pre.paper", "pre.hall", "shelf", "bark_paper", 1600.0, 5.0, [-30, 36], 16], ["pre.ink", "pre.hall", "jar", "pine_ink", 90.0, 0.12, [-28, 36], 6], ["pre.books", "pre.hall", "shelf", "sutras", 420.0, 4.0, [-26, 36], 12],
	["pre.iron", "pre.smith", "bar rack", "steel", 240.0, 0.06, [], 2], ["pre.coal", "pre.smith", "stack", "fuelwood", 700.0, 2.2, [], 1], ["pre.gear", "pre.smith", "chest", "order_gear", 60.0, 0.3, [], 1],
	["run.oil", "run.lamp", "jar", "lamp_oil", 420.0, 0.6, [], 12], ["run.cloth", "run.laundry", "shelf", "cloth", 260.0, 1.6, [], 10], ["run.wool", "run.dry", "bale", "yak_wool", 150.0, 0.8, [], 3], ["pre.cloth", "pre.hall", "shelf", "cloth", 60.0, 0.3, [-32, 36], 3],
	["res.glass", "res.lens", "crate", "glass", 24.0, 0.05, [], 2], ["res.incense", "res.fire", "chest", "incense", 8.0, 0.04, [], 1], ["sta.new", "sta.one", "shelf", "chronicles", 60.0, 1.0, [], 6],
	["cat.paper", "cat.reading", "shelf", "bark_paper", 160.0, 0.3, [-60, 145], 2], ["cat.ink", "cat.reading", "jar", "pine_ink", 24.0, 0.03, [-60, 144], 2], ["cat.scrolls", "cat.hall", "shelf", "chronicles", 90.0, 0.8, [-34, 146], 4],
	# the Red Palace: what is given, and what the few who live there drink
	["chr.gold", "chr.treasury", "coffer", "gold", 9.0, 0.002, [], 1], ["chr.silk", "chr.treasury", "chest", "silk", 88.0, 0.8, [], 4], ["chr.saffron", "chr.treasury", "jar", "saffron", 5.8, 0.04, [], 2],
	["chr.tea", "chr.treasury", "chest", "tea_bricks", 120.0, 1.2, [], 8], ["chr.salt", "chr.treasury", "sack", "salt", 40.0, 0.4, [], 6], ["chr.lenses", "chr.treasury", "felt tray", "lenses", 9.0, 0.03, [], 2],
	["chr.books", "chr.treasury", "shelf", "sutras", 52.0, 0.4, [], 2], ["chr.paper", "chr.treasury", "shelf", "bark_paper", 430.0, 1.0, [], 4],
	["sil.pot", "sil.radio", "churn", "butter_tea", 0.0, 0.03, [], 1], ["sil.jar", "sil.radio", "jar", "tsampa", 8.0, 0.02, [], 1], ["abb.jar", "abb.pantry", "jar", "tsampa", 6.0, 0.02, [], 1], ["abb.pot", "abb.pantry", "churn", "butter_tea", 0.0, 0.02, [], 1],
	["wel.pot", "wel.hall", "churn", "butter_tea", 0.0, 0.05, [], 1], ["wel.jar", "wel.hall", "jar", "tsampa", 24.0, 0.045, [], 2],
	["wel.esteem", "wel.gifts", "floor", "", 600.0, 2.5, [], 1], ["wel.fealty", "wel.gifts", "floor", "", 700.0, 2.5, [], 1],
	# the ward's four tables and what stands behind them
	["ward.w.ark", "ward.hall.w", "ark", "tsampa", 160.0, 0.30, [], 2], ["ward.w.vat", "ward.hall.w", "vat", "butter_tea", 0.0, 0.22, [], 1], ["ward.h.ark", "ward.hall.h", "ark", "tsampa", 200.0, 0.36, [], 2],
	["ward.h.vat", "ward.hall.h", "vat", "butter_tea", 0.0, 0.32, [], 1], ["ward.f.ark", "ward.hall.f", "ark", "tsampa", 80.0, 0.16, [], 1], ["ward.f.vat", "ward.hall.f", "vat", "butter_tea", 0.0, 0.10, [], 1],
	["ward.m.ark", "ward.hall.m", "ark", "tsampa", 60.0, 0.12, [], 1], ["ward.m.vat", "ward.hall.m", "vat", "butter_tea", 0.0, 0.10, [], 1],
	["ward.butter", "ward.hall.h", "jar", "butter", 60.0, 0.1, [], 1], ["ward.tea", "ward.hall.h", "chest", "tea_bricks", 40.0, 0.1, [], 1], ["ward.salt", "ward.hall.h", "jar", "salt", 30.0, 0.04, [], 1], ["ward.wood", "ward.orchard", "stack", "fuelwood", 4000.0, 14.0, [], 3],
	["ward.barley", "ward.hall.h", "sack", "barley", 700.0, 1.2, [], 14], ["ward.clamp", "ward.orchard", "clamp", "vegetables", 9000.0, 20.0, [], 2], ["ward.fruit", "ward.orchard", "rack", "dried_fruit", 500.0, 3.4, [], 12], ["ward.stall", "ward.market", "stall", "", 600.0, 2.0, [], 1],
	["ward.in", "ward.serai", "floor", "", 5000.0, 15.0, [], 1], ["ward.out", "ward.serai", "floor", "", 2500.0, 7.0, [], 1], ["emb", "ward.serai", "floor", "", 1300.0, 5.0, [], 1],
]

# ------------------------------------------------------------------ who
## the callings: role, how many, where (a group's key, or several: the first that has a place), the act and the work; bed: which end of the Sleeping House (e, w), or
## down (the passage under it); tea: the hall nearest to the work; the sums of the monks' are 600
const CALLINGS := {
	"scribe": {"role": "monk", "n": 71, "at": ["read"], "work": "copy", "bed": "w", "tea": "cat", "says": "a scribe"},
	"binder": {"role": "monk", "n": 20, "at": ["bind"], "work": "bind", "bed": "e", "tea": "res", "says": "a binder"},
	"lens grinder": {"role": "monk", "n": 9, "at": ["grind", "great"], "work": "grind", "bed": "e", "tea": "res", "says": "grinds lenses"},
	"clock mender": {"role": "monk", "n": 30, "at": ["mend"], "work": "repair", "bed": "e", "tea": "res", "says": "mends clocks"},
	"seal cutter": {"role": "monk", "n": 12, "at": ["seals", "kiln"], "work": "forge", "bed": "e", "tea": "res", "says": "cuts seals"},
	"archivist": {"role": "monk", "n": 32, "at": ["cat.top", "cat.keep", "sort", "sta.clerk", "sta.clerk2", "cat.drawers"], "work": "clerk", "bed": "w", "tea": "cat", "says": "of the Catalogue"},
	"reader": {"role": "monk", "n": 10, "at": ["answers", "issue", "rea.cart", "cloaks"], "work": "clerk", "bed": "w", "tea": "", "says": "a reader"},
	"printer": {"role": "monk", "n": 48, "at": ["press", "hang"], "work": "print", "bed": "down", "tea": "han", "says": "a printer"},
	"weaver": {"role": "monk", "n": 12, "at": ["looms"], "work": "mend", "bed": "e", "tea": "res", "says": "weaves, and mends robes"},
	"gardener": {"role": "monk", "n": 36, "at": ["pears"], "work": "garden", "bed": "down", "tea": "ward.f", "says": "a gardener"},
	"orchard hand": {"role": "monk", "n": 24, "at": ["ward.orchard"], "work": "garden", "bed": "down", "tea": "ward.f", "says": "of the orchard"},
	"cook": {"role": "monk", "n": 42, "at": ["cook"], "work": "cook", "bed": "e", "tea": "kit", "early": true, "says": "a cook"},
	"baker": {"role": "monk", "n": 10, "at": ["bake"], "work": "cook", "bed": "e", "tea": "kit", "early": true, "says": "a baker"},
	"healer": {"role": "monk", "n": 12, "at": ["heal"], "work": "mend", "bed": "e", "tea": "sick", "watch": true, "says": "a healer"},
	"teacher": {"role": "monk", "n": 16, "at": ["teach.sand", "teach.evidence", "teach.forms", "teach.slow", "teach.study", "teach.novices"], "work": "clerk", "bed": "w", "tea": "mess", "says": "teaches"},
	"day bearer": {"role": "monk", "n": 36, "at": ["packs"], "work": "carry", "bed": "down", "tea": "res", "says": "carries the day"},
	"lamplighter": {"role": "monk", "n": 21, "at": ["lamp.room"], "work": "clean", "bed": "e", "tea": "res", "early": true, "says": "a lamplighter"},
	"sweeper": {"role": "monk", "n": 30, "at": ["sweep.hall", "sweep.round", "sweep.south", "sweep.cells", "sweep.ass", "sweep.sill", "brooms"], "work": "sweep", "bed": "down", "tea": "", "says": "a sweeper"},
	"horn player": {"role": "monk", "n": 6, "at": ["gallery"], "work": "horns", "bed": "w", "tea": "", "says": "plays the long horn"},
	"debater": {"role": "monk", "n": 36, "at": ["pairs"], "work": "", "bed": "w", "tea": "", "says": "a debater"},
	"still sitter": {"role": "monk", "n": 12, "at": ["sit"], "work": "", "bed": "still", "tea": "", "trust": "elder", "says": "in still meditation"},
	"clerk": {"role": "monk", "n": 15, "at": ["tes.clerks", "letters", "tit.clerk", "weigh"], "work": "clerk", "bed": "w", "tea": "", "says": "a clerk"},
	"guest monk": {"role": "monk", "n": 10, "at": ["wel.serve", "moss.tend"], "work": "carry", "bed": "w", "tea": "", "early": true, "says": "sees to the guests"},
	"sacristan": {"role": "monk", "n": 12, "at": ["wicks", "fires"], "work": "clean", "bed": "w", "tea": "", "early": true, "says": "keeps the lamps of the chapels"},
	"attendant": {"role": "monk", "n": 10, "at": ["treasury", "held.tend", "sti.shoes"], "work": "carry", "bed": "w", "tea": "", "trust": "elder", "says": "an attendant"},
	"student": {"role": "monk", "n": 28, "at": ["peoples", "ancients", "rea.up"], "work": "", "bed": "w", "tea": "cat", "says": "reads"},
	"novice": {"role": "novice", "n": 160, "at": ["sand"], "work": "", "bed": "school", "tea": "mess", "says": "a novice"},
	"elder": {"role": "elder", "n": 39, "at": ["chronicle"], "work": "copy", "bed": "elders", "tea": "", "says": "an elder"},
	"abbot": {"role": "elder", "n": 1, "at": ["abb.study"], "work": "", "bed": "abbot", "tea": "", "says": "the Abbot"},
	"operative": {"role": "operative", "n": 80, "at": ["floor"], "work": "", "bed": "w", "tea": "", "says": "of the road"},
	"master of arms": {"role": "master", "n": 8, "at": ["floor"], "work": "", "bed": "masters", "tea": "", "says": "a master of arms"},
	"keeper": {"role": "keeper", "n": 12, "at": ["wheel"], "work": "", "bed": "keepers", "tea": "kee", "says": "a keeper"},
	"warden": {"role": "warden", "n": 100, "at": ["gate"], "work": "", "bed": "ward.barracks", "tea": "ward.w", "says": "a warden"},
	"porter": {"role": "servant", "n": 34, "at": ["han.rest"], "work": "carry", "bed": "ward.lay", "tea": "han", "says": "a porter"},
	"scullion": {"role": "servant", "n": 14, "at": ["scull"], "work": "clean", "bed": "ward.lay", "tea": "han", "up": true, "says": "of the scullery"},
	"launderer": {"role": "servant", "n": 12, "at": ["wash", "lines", "linen"], "work": "launder", "bed": "ward.lay", "tea": "kit", "up": true, "says": "of the laundry"},
	"lamp hand": {"role": "servant", "n": 6, "at": ["lamp.room"], "work": "clean", "bed": "ward.lay", "tea": "kit", "up": true, "says": "of the Lamp Room"},
	"cleaner": {"role": "servant", "n": 16, "at": ["polish", "sweep.stair", "sweep.foot"], "work": "clean", "bed": "ward.lay", "tea": "han", "up": true, "says": "cleans"},
	"hall cook": {"role": "servant", "n": 6, "at": ["han.cook"], "work": "cook", "bed": "ward.lay", "tea": "han", "says": "cooks for the works' hall"},
	"barn hand": {"role": "servant", "n": 8, "at": ["bins"], "work": "carry", "bed": "ward.lay", "tea": "han", "says": "of the barn"},
	"ward cook": {"role": "servant", "n": 12, "at": ["ward.hall.h"], "work": "cook", "bed": "ward.lay", "tea": "ward.h", "says": "cooks at the hostel"},
	"stable hand": {"role": "servant", "n": 12, "at": ["ward.stables"], "work": "carry", "bed": "ward.lay", "tea": "ward.h", "says": "of the stables"},
	"smith": {"role": "artisan", "n": 12, "at": ["smith"], "work": "forge", "bed": "ward.lay", "tea": "han", "says": "a smith"},
	"carpenter": {"role": "artisan", "n": 12, "at": ["wood"], "work": "repair", "bed": "ward.lay", "tea": "han", "up": 6, "says": "a carpenter"},
	"block cutter": {"role": "artisan", "n": 16, "at": ["blocks"], "work": "draw", "bed": "ward.lay", "tea": "han", "up": true, "says": "cuts the blocks"},
	"mason": {"role": "artisan", "n": 10, "at": ["masonry"], "work": "repair", "bed": "ward.lay", "tea": "han", "says": "a mason"},
	"ward craftsman": {"role": "artisan", "n": 30, "at": ["ward.market"], "work": "repair", "bed": "ward.lay", "tea": "ward.m", "says": "has a workshop in the ward"},
	"scholar": {"role": "scholar", "n": 50, "at": ["desks"], "work": "", "bed": "ward.scholars", "tea": "ward.h", "says": "a scholar"},
	"trader": {"role": "trader", "n": 20, "at": ["ward.market"], "work": "clerk", "bed": "ward.lay", "tea": "ward.m", "says": "trades in the ward"},
	# those who come and go: they stand in the list all year, and are away until they come
	"drover": {"role": "caravan", "n": 24, "at": ["ward.serai"], "work": "carry", "bed": "abroad", "tea": "ward.h", "says": "a drover"},
	"pilgrim": {"role": "pilgrim", "n": 150, "at": ["wheels"], "work": "", "bed": "ward.hostel", "tea": "ward.h", "says": "a pilgrim"},
	"villager": {"role": "villager", "n": 114, "at": ["avenue"], "work": "", "bed": "valley", "tea": "", "says": "from the valley"},
	"child": {"role": "child", "n": 36, "at": ["avenue"], "work": "", "bed": "valley", "tea": "", "says": "from the valley"},
	"carter": {"role": "carter", "n": 24, "at": ["carts"], "work": "carry", "bed": "valley", "tea": "", "says": "with a cart of barley"},
	"headman": {"role": "carter", "n": 12, "at": ["carts"], "work": "", "bed": "valley", "tea": "", "says": "speaks for a hamlet"},
	"envoy": {"role": "envoy", "n": 1, "at": ["wel.seat"], "work": "", "bed": "abroad", "tea": "", "says": "the Sultan's envoy"},
	"suite": {"role": "envoy", "n": 12, "at": ["wel.stand"], "work": "", "bed": "abroad", "tea": "", "says": "of the envoy's suite"},
	"guardsman": {"role": "envoy", "n": 8, "at": ["wel.stand"], "work": "", "bed": "abroad", "tea": "", "says": "of the envoy's guard"},
	"beast leader": {"role": "envoy", "n": 12, "at": ["ward.serai"], "work": "carry", "bed": "abroad", "tea": "", "says": "leads the Sultan's beasts"},
	"guest": {"role": "guest", "n": 10, "at": ["wel.seat"], "work": "", "bed": "abroad", "tea": "", "says": "a guest of the house"},
}
const LOOK := {"monk": "monk", "novice": "novice", "elder": "elder", "operative": "traveller", "master": "monk", "keeper": "keeper", "warden": "warden", "servant": "lay", "scholar": "scholar", "artisan": "artisan",
	"trader": "lay2", "caravan": "carter", "pilgrim": "pilgrim", "villager": "villager", "child": "child", "carter": "carter", "envoy": "envoy", "guest": "envoy"}
const FROM_VALLEY := ["pilgrim", "villager", "child", "carter", "trader", "artisan", "servant", "caravan", "envoy", "guest"]
const COMERS := ["caravan", "pilgrim", "villager", "child", "carter", "envoy", "guest"]      # (not of the household)
const SEATS_AT := {"sit": 0.45, "cushion": 0.1, "kneel": 0.0, "stand": 0.0, "lie": 0.385}

var walk: Web                              # the ways
var frames := {}
var rooms := {}                            # id -> the plan's record, with wp (its outline in the world), y0, y1
var zones: Array = []                      # their names, by number: a node's `zone`
var zone_at := {}
var built: Array = []                      # the zones the web was made of
# the places, a row a seat
var s_at := PackedVector3Array()           # where one is when one is on it (the floor's height)
var s_yaw := PackedFloat32Array()
var s_h := PackedFloat32Array()
var s_node := PackedInt32Array()
var s_by := PackedVector3Array()           # the floor beside it one steps from (or the place itself)
var s_key := PackedStringArray()
var s_pose := PackedStringArray()
var places := {}                           # key -> {key, room, zone, act, work, pose, h, seats: PackedInt32Array, made}
var stores: Array = []                     # {id, room, zone, kind, good, kg, m3, n, at, node, by, pretended}
var doors: Array = []                      # the closed doors of the Sleeping House: {at, node, yaw, tier, n, away}
var berths := {}                           # which house -> [[where (Vector3), node, yaw, seat or -1], ...]
var people: Array = []                     # everybody, a Dictionary each (ls_sim_layer.gd adds what they are about)
var by_role := {}                          # role -> their numbers
var by_calling := {}
var short := {}                            # key -> how many places nobody recorded and were made here
var log := PackedStringArray()             # what had to be mended or put in the stead of something
var islands := {}                          # key -> how many recorded places lie on an island of the web, and are got to from beside it
var cut_off := {}                          # ... and how many nobody can get to at all
var ms := {}


static func make(path := WALK) -> RefCounted:
	var s: RefCounted = (load("res://longsong/ls_sim_plan.gd") as Script).new()
	s.call("_make", path)
	return s


func _make(path: String) -> void:
	var t := Time.get_ticks_msec()
	frames = House.frames()
	for r: Dictionary in House.rooms():
		var y0: float = (frames[r["zone"]] as Transform3D).origin.y + float(r["y"])
		r["wp"] = House.world_poly(r, frames)
		r["y0"] = y0
		r["y1"] = y0 + float(r["h"])
		rooms[r["id"]] = r
	for z: String in House.ZONES:
		zone_at[z] = zones.size()
		zones.append(z)
	zone_at["ward"] = zones.size()
	zones.append("ward")
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	built = d["zones"]
	walk = Web.new(4.0)
	_web(d)
	_standins()
	_stitch()
	ms["web"] = Time.get_ticks_msec() - t
	t = Time.get_ticks_msec()
	walk.weave(rooms)
	ms["nets"] = Time.get_ticks_msec() - t
	t = Time.get_ticks_msec()
	_raw_stores = d["stores"]
	_reached()
	_groups(d["places"])
	_stores(d["stores"])
	_berths()
	ms["places"] = Time.get_ticks_msec() - t
	t = Time.get_ticks_msec()
	_people()
	ms["people"] = Time.get_ticks_msec() - t


## who gets where at all: from the great gate, by the ways one's trust opens
var _open: Array = []
var _for := {}

func _reached() -> void:
	_open.clear()
	var from := walk.near_in(Vector3(0, -7.5, -188), "fro.gate")
	for cls in 6:
		var seen := PackedByteArray()
		seen.resize(walk.pos.size())
		seen[from] = 1
		var q := PackedInt32Array([from])
		var at := 0
		while at < q.size():
			var u := q[at]
			at += 1
			for e: Array in walk.adj[u]:
				var v := int(e[0])
				var least := int(walk.extra.get(mini(u, v) << 24 | maxi(u, v), 0))
				if seen[v] == 0 and walk.may(cls, v) and not walk.one_way.has(v << 24 | u) and (least == 0 or (cls != 5 and least <= cls)):
					seen[v] = 1
					q.append(v)
		_open.append(seen)
	walk.open = _open


func gets_to(cls: int, node: int) -> bool:
	return node >= 0 and (_open[cls] as PackedByteArray)[node] == 1


## the seats of a place that somebody of this trust can get to
func seats_for(key: String, cls: int) -> PackedInt32Array:
	var k := "%s %d" % [key, cls]
	var hit: Variant = _for.get(k)
	if hit != null:
		return hit
	var out := PackedInt32Array()
	for s: int in (places[key]["seats"] as PackedInt32Array):
		if gets_to(cls, s_node[s]):
			out.append(s)
	_for[k] = out
	return out


## is there something to eat and to drink where a hall is? (a stand that its builder has not recorded yet feeds nobody)
var _feeds := {}
func feeds(h: String) -> bool:
	if not _feeds.has(h):
		var r: String = (HALLS[h] as Dictionary).get("room", "")
		_feeds[h] = stores.any(func(s: Dictionary) -> bool: return s["room"] == r and s["good"] == "tsampa") and stores.any(func(s: Dictionary) -> bool: return s["room"] == r and s["good"] == "butter_tea")
	return _feeds[h]


# ================================================================================================================ the web
## One stretch of the way: its places, and the metres to each from its beginning
class Way extends RefCounted:
	var ids := PackedInt32Array()
	var cum := PackedFloat32Array()
	var m := 0.0


## The web of ways: a town's walk graph whose nodes know their room, zone, ring and how far off the walls are, with one net a trust. A way from one place to another is
## put together out of three stretches that many share (from the place to where one leaves its neighbourhood, from there to the other neighbourhood, and to the
## place), so that fifteen hundred people's thirty thousand ways a day are a few thousand searches in all, and most of them are over before breakfast
class Web extends KTownWalk:
	var clear := PackedFloat32Array()
	var room := PackedStringArray()
	var zone := PackedInt32Array()
	var ring := PackedInt32Array()
	var clump := PackedInt32Array()
	var rep := PackedInt32Array()
	var nets: Array = []
	var one_way := {}                      # "a << 24 | b" -> true: from a to b only
	var extra := {}                        # ... -> the least trust that may use it
	var in_room := {}                      # room -> its nodes
	var legs := {}
	var cuts := {}
	var asked := 0
	var spent := 0.0                       # what the searching has cost, counted in places of the ways found (the same on every machine)
	var lost := {}
	var us := 0                            # microseconds spent searching
	var open: Array = []                   # trust -> which places can be got to at all: nobody searches for a way to the others

	func put(p: Vector3, c: float, r: String, z: int, g: int) -> int:
		var id := add(p)
		clear.append(c)
		room.append(r)
		zone.append(z)
		ring.append(g)
		if not in_room.has(r):
			in_room[r] = []
		(in_room[r] as Array).append(id)
		return id

	func may(cls: int, i: int) -> bool:
		return ring[i] <= REACH_[cls] or (cls == 5 and room[i] in ["run.red", "abb.pantry"])

	const REACH_ := [1, 2, 3, 4, 5, 2]

	## a net for every trust; stairs that go one way go one way; neighbourhoods of some eight metres
	func weave(_rooms: Dictionary) -> void:
		nets.clear()
		legs.clear()
		cuts.clear()
		for cls in 6:
			var g := AStar3D.new()
			g.reserve_space(pos.size() + 16)
			for i in pos.size():
				if may(cls, i):
					g.add_point(i, pos[i])
			nets.append(g)
		for i in pos.size():
			for e: Array in adj[i]:
				var j := int(e[0])
				if j < i:
					continue
				var fwd := not one_way.has(j << 24 | i)
				var back := not one_way.has(i << 24 | j)
				if not fwd and not back:
					continue
				var least := int(extra.get(mini(i, j) << 24 | maxi(i, j), 0))
				for cls in range(least, 6):
					if least > 0 and cls == 5:
						continue
					var g: AStar3D = nets[cls]
					if g.has_point(i) and g.has_point(j):
						if fwd and back:
							g.connect_points(i, j, true)
						elif fwd:
							g.connect_points(i, j, false)
						else:
							g.connect_points(j, i, false)
		_clumps()

	func _clumps() -> void:
		var n := pos.size()
		clump.resize(n)
		clump.fill(-1)
		rep.clear()
		for s in n:
			if clump[s] >= 0:
				continue
			var c := rep.size()
			var q := PackedInt32Array([s])
			clump[s] = c
			var h := 0
			var mid := Vector3.ZERO
			while h < q.size():
				var u := q[h]
				h += 1
				mid += pos[u]
				for e: Array in adj[u]:
					var v := int(e[0])
					if clump[v] < 0 and room[v] == room[s] and pos[v].distance_to(pos[s]) < 8.0:
						clump[v] = c
						q.append(v)
			mid /= float(q.size())
			var best := s
			var bd := 1e9
			for u: int in q:
				var dd := pos[u].distance_squared_to(mid)
				if dd < bd:
					bd = dd
					best = u
			rep.append(best)

	## the shortest way from a to b for this trust, kept
	func leg(cls: int, a: int, b: int) -> Way:
		var k := cls << 48 | a << 24 | b
		var hit: Variant = legs.get(k)
		if hit != null:
			return hit
		var t := Time.get_ticks_usec()
		asked += 1
		var w := Way.new()
		var g: AStar3D = nets[cls]
		if g.has_point(a) and g.has_point(b) and (open.is_empty() or (open[cls] as PackedByteArray)[a] == (open[cls] as PackedByteArray)[b]):
			var was := Vector3.ZERO
			for i: int in g.get_id_path(a, b):
				if not w.ids.is_empty():
					w.m += was.distance_to(pos[i])
				was = pos[i]
				w.ids.append(i)
				w.cum.append(w.m)
		legs[k] = w
		spent += 4.0 + w.ids.size()
		us += Time.get_ticks_usec() - t
		return w

	func ready_leg(cls: int, a: int, b: int) -> bool:
		return legs.has(cls << 48 | a << 24 | b)

	## the way from a to b: [[Way, the first of its places, the last], ...], [] when there is none (`lost` counts those) or one is there
	func way(cls: int, a: int, b: int) -> Array:
		if a == b or a < 0 or b < 0:
			return []
		var ca := clump[a]
		var cb := clump[b]
		if ca != cb:
			var t := leg(cls, rep[ca], rep[cb])
			if t.ids.size() > 3:
				var k := cls << 48 | ca << 24 | cb
				var cut: Variant = cuts.get(k)
				if cut == null:
					var i := 0
					for j in t.ids.size():
						if clump[t.ids[j]] == ca:
							i = j + 1
					var o := t.ids.size() - 1
					while o > i and clump[t.ids[o]] == cb:
						o -= 1
					cut = Vector2i(i, o)
					cuts[k] = cut
				var c: Vector2i = cut
				if c.x < c.y:
					var h := leg(cls, a, t.ids[c.x])
					var e := leg(cls, t.ids[c.y], b)
					if not h.ids.is_empty() and not e.ids.is_empty():
						return [[h, 0, h.ids.size() - 1], [t, c.x, c.y], [e, 0, e.ids.size() - 1]]
		var w := leg(cls, a, b)
		if w.ids.is_empty():
			lost["%d %s>%s" % [cls, room[a], room[b]]] = int(lost.get("%d %s>%s" % [cls, room[a], room[b]], 0)) + 1
			return []
		return [[w, 0, w.ids.size() - 1]]

	## would the way have to be searched for? (then it costs time)
	func known(cls: int, a: int, b: int) -> bool:
		if a == b or a < 0 or b < 0:
			return true
		var ca := clump[a]
		var cb := clump[b]
		if ca == cb:
			return ready_leg(cls, a, b)
		var k := cls << 48 | ca << 24 | cb
		if not cuts.has(k):
			return ready_leg(cls, a, b)
		var c: Vector2i = cuts[k]
		var t: Way = legs.get(cls << 48 | rep[ca] << 24 | rep[cb])
		if c.x >= c.y:
			return ready_leg(cls, a, b)
		return ready_leg(cls, a, t.ids[c.x]) and ready_leg(cls, t.ids[c.y], b)

	static func metres(w: Array) -> float:
		var m := 0.0
		for q: Array in w:
			var y: Way = q[0]
			m += y.cum[q[2]] - y.cum[q[1]]
		return m

	## the nearest place of a room (or any that a trust may tread on) to a point, on about its level
	func near_in(p: Vector3, r: String, dy := 1.7) -> int:
		var best := -1
		var bd := 1e9
		for i: int in in_room.get(r, []):
			var q := pos[i]
			if absf(q.y - p.y) > dy:
				continue
			var d := Vector2(q.x - p.x, q.z - p.z).length_squared()
			if d < bd:
				bd = d
				best = i
		return best

	func near_any(p: Vector3, dy := 1.7, cls := 4) -> int:
		for rr: float in [4.0, 9.0, 20.0, 60.0]:
			var best := -1
			var bd := 1e9
			for i: int in around(p, rr):
				if absf(pos[i].y - p.y) > dy or not may(cls, i):
					continue
				var d := pos[i].distance_squared_to(p)
				if d < bd:
					bd = d
					best = i
			if best >= 0:
				return best
		return -1


## the long water in the avenue, to either side of where one can go over it, and the runnel down the middle of the broad steps (ls_approach.gd POOL, CROSS and BROAD):
## x and z from, x and z to, and the paving's height at the one end and at the other
const WATERS := [[-7.35, -174.8, 7.35, -111.7, -7.5, -7.5], [-7.35, -108.3, 7.35, -53.6, -7.5, -7.5], [-1.2, -51.2, 1.2, -28.8, -7.5, 0.0]]

## a place of the web nobody goes to
func _shut(i: int) -> void:
	(walk.in_room[walk.room[i]] as Array).erase(i)
	walk.ring[i] = 9
	for e: Array in walk.adj[i]:
		var l: Array = walk.adj[int(e[0])]
		for k in range(l.size() - 1, -1, -1):
			if int((l[k] as Array)[0]) == i:
				l.remove_at(k)
	(walk.adj[i] as Array).clear()


func _web(d: Dictionary) -> void:
	var ids: Array = d["rooms"]
	for n: Array in d["nodes"]:
		var r: String = str(ids[int(n[4])]) if int(n[4]) >= 0 else ""
		var z := -1
		var g := 1
		if r != "":
			z = zone_at[(rooms[r] as Dictionary)["zone"]]
			g = int((rooms[r] as Dictionary)["ring"])
		walk.put(Vector3(n[0], n[1], n[2]), float(n[3]), r, z, g)
	for e: Array in d["edges"]:
		walk.link(int(e[0]), int(e[1]), "ladder" if e.size() > 2 else "walk", -1.0, true)
	# (a threshold between two rooms belongs to the less trusted of them)
	for i in walk.pos.size():
		if walk.room[i] == "":
			for e: Array in walk.adj[i]:
				var j := int(e[0])
				if walk.room[j] != "":
					walk.zone[i] = walk.zone[j]
					walk.ring[i] = walk.ring[j]
					walk.room[i] = walk.room[j]
					break
		if walk.zone[i] < 0:
			walk.zone[i] = zone_at["front"]
	# (its floor can be waded on. Nobody of the house does)
	for i in walk.pos.size():
		var p0 := walk.pos[i]
		for q: Array in WATERS:
			if p0.x > q[0] and p0.x < q[2] and p0.z > q[1] and p0.z < q[3] and absf(p0.y - lerpf(q[4], q[5], (p0.z - float(q[1])) / (float(q[3]) - float(q[1])))) < 0.6:
				_shut(i)
				break
	# (the landings of the Neck at the first stack's floor are that floor's, not the stair's that goes on up behind the grille)
	for i in walk.pos.size():
		if walk.room[i] == "nec.top" and walk.pos[i].y <= 31.05:
			(walk.in_room["nec.top"] as Array).erase(i)
			(walk.in_room["nec.a"] as Array).append(i)
			walk.room[i] = "nec.a"
			walk.ring[i] = int((rooms["nec.a"] as Dictionary)["ring"])
	# (and the steps below the second stack's floor are behind the elders' grille)
	for i in walk.pos.size():
		if walk.room[i] == "nec.a" and walk.pos[i].y < 21.9:
			(walk.in_room["nec.a"] as Array).erase(i)
			(walk.in_room["nec.b"] as Array).append(i)
			walk.room[i] = "nec.b"
			walk.ring[i] = int((rooms["nec.b"] as Dictionary)["ring"])
	# the two stairs of the Neck: one goes down by the one (at the sand's left) and up by the other. Between the two stacks people go both ways by the way down: the
	# second stack has no door on the way up
	var side := PackedInt32Array()
	side.resize(walk.pos.size())
	for i in walk.pos.size():
		if walk.room[i].begins_with("nec."):
			var p := walk.pos[i]
			var ph := fposmod(rad_to_deg(atan2(p.x, 92.0 - p.z)) + (p.y - 31.0) * 60.0, 360.0)
			side[i] = 1 if minf(ph, 360.0 - ph) < 75.0 else -1
	for i in walk.pos.size():
		if side[i] == 0:
			continue
		for e: Array in walk.adj[i]:
			var j := int(e[0])
			if side[j] != side[i] or absf(walk.pos[i].y - walk.pos[j].y) < 0.15 or (side[i] == 1 and minf(walk.pos[i].y, walk.pos[j].y) > 21.5):
				continue
			if (walk.pos[j].y < walk.pos[i].y) == (side[i] == 1):
				walk.one_way[i << 24 | j] = true


# ------------------------------------------------------------------ in the stead of what is not built
func _standins() -> void:
	var missing: Array = []
	var shut: Array = []
	var stands := {}
	for id: String in rooms:
		var r: Dictionary = rooms[id]
		if r["state"] == "sealed":
			continue
		if built.has(r["zone"]):      # (a finished zone may have a room that the web did not get into: its door is not hung yet, or it does not open)
			if not _bare(r):
				continue
			shut.append(id)
		elif not missing.has(r["zone"]):
			missing.append(r["zone"])
		stands[id] = true
		if id in SHAFTS:
			_flight(r)
		else:
			_grid(r)
	if stands.is_empty():
		return
	log.append("not built, a plain floor in its stead: %s" % ", ".join(PackedStringArray(missing)))
	if not shut.is_empty():
		log.append("finished, and the web does not get into it, a plain floor in its stead: %s" % ", ".join(PackedStringArray(shut)))
	for l: Dictionary in House.LINKS:
		var ra: Dictionary = rooms[l["a"]]
		var rb: Dictionary = rooms[l["b"]]
		if not (stands.has(l["a"]) or stands.has(l["b"])) or l["kind"] in ["trap", "lift"]:
			continue
		var at := Vector3(l["at"][0], l["at"][1], l["at"][2])
		if l["kind"] == "stair":
			_stairs(ra, rb)
			continue
		var own: Dictionary = ra if stands.has(l["a"]) else rb
		var d := walk.put(at, 0.45, own["id"], zone_at[own["zone"]], mini(int(ra["ring"]), int(rb["ring"])))
		for r: Dictionary in [ra, rb]:
			var i := _near_but(at, r["id"], d)
			if i < 0:
				log.append("nobody gets from %s to the door at %s" % [r["id"], str(l["at"])])
				continue
			walk.link(d, i)
			for j: int in walk.in_room.get(r["id"], []):
				if j != d and j != i and absf(walk.pos[j].y - at.y) < 0.6 and Vector2(walk.pos[j].x - at.x, walk.pos[j].z - at.z).length() < 2.6:
					walk.link(d, j)
		if str(l.get("from", "")) == "inside":      # (a door without a handle)
			for e: Array in walk.adj[d]:
				if walk.room[int(e[0])] == l["b"]:
					walk.one_way[d << 24 | int(e[0])] = true


## a room of a finished zone with no floor in the web: none by its own name, and none by another's (a gallery over its own court goes by the court's)
func _bare(r: Dictionary) -> bool:
	if not (walk.in_room.get(r["id"], []) as Array).is_empty():
		return false
	var wp: PackedVector2Array = r["wp"]
	var got: Array = []
	for i in walk.pos.size():
		var p := walk.pos[i]
		if absf(p.y - float(r["y0"])) < 1.2 and Geometry2D.is_point_in_polygon(Vector2(p.x, p.z), wp):
			got.append(i)
	if got.is_empty():
		return true
	for i: int in got:      # (they are its own, by its own name)
		var was: Array = walk.in_room.get(walk.room[i], [])
		was.erase(i)
		walk.room[i] = r["id"]
	walk.in_room[r["id"]] = got
	return false


func _near_but(p: Vector3, r: String, no: int) -> int:
	var best := -1
	var bd := 1e9
	for i: int in walk.in_room.get(r, []):
		if i == no or absf(walk.pos[i].y - p.y) > 1.7:
			continue
		var d := walk.pos[i].distance_squared_to(p)
		if d < bd:
			bd = d
			best = i
	return best


## a floor two metres and a half from place to place
func _grid(r: Dictionary) -> void:
	var wp: PackedVector2Array = r["wp"]
	var b := Rect2(wp[0], Vector2.ZERO)
	for p: Vector2 in wp:
		b = b.expand(p)
	var nx := maxi(1, roundi((b.size.x - 1.0) / 2.4)) if b.size.x > 2.4 else 0
	var nz := maxi(1, roundi((b.size.y - 1.0) / 2.4)) if b.size.y > 2.4 else 0
	var ids := {}
	var z: int = zone_at[r["zone"]]
	for i in nx + 1:
		for j in nz + 1:
			var p := Vector2(b.position.x + 0.6 + (b.size.x - 1.2) * i / nx if nx > 0 else b.get_center().x, b.position.y + 0.6 + (b.size.y - 1.2) * j / nz if nz > 0 else b.get_center().y)
			var c := _inside(wp, p)
			if c >= 0.4:
				ids[Vector2i(i, j)] = walk.put(Vector3(p.x, r["y0"], p.y), c, r["id"], z, int(r["ring"]))
	if ids.is_empty():
		ids[Vector2i.ZERO] = walk.put(Vector3(b.get_center().x, r["y0"], b.get_center().y), 0.5, r["id"], z, int(r["ring"]))
	for q: Vector2i in ids:
		for o: Vector2i in [Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(1, -1)]:
			if ids.has(q + o):
				walk.link(ids[q], ids[q + o], "walk", -1.0, true)
	# (a slanted passage may have come out in pieces)
	var row: Array = walk.in_room[r["id"]]
	for k in range(1, row.size()):
		if (walk.adj[row[k]] as Array).is_empty():
			walk.link(row[k], row[k - 1])


## how far inside an outline a point lies (negative: outside)
static func _inside(wp: PackedVector2Array, p: Vector2) -> float:
	var d := 1e9
	for i in wp.size():
		d = minf(d, p.distance_to(Geometry2D.get_closest_point_to_segment(p, wp[i], wp[(i + 1) % wp.size()])))
	return d if Geometry2D.is_point_in_polygon(p, wp) else -d


## a shaft: a winding flight from its lowest door to its highest, or a straight one where it is long
func _flight(r: Dictionary) -> void:
	var lv: Array = []
	var ends: Array = []
	for l: Dictionary in House.LINKS:
		if l["a"] == r["id"] or l["b"] == r["id"]:
			lv.append(float(l["at"][1]))
			ends.append(Vector3(l["at"][0], l["at"][1], l["at"][2]))
	var lo: float = lv.min()
	var hi: float = lv.max()
	var wp: PackedVector2Array = r["wp"]
	var b := Rect2(wp[0], Vector2.ZERO)
	for p: Vector2 in wp:
		b = b.expand(p)
	var z: int = zone_at[r["zone"]]
	var was := -1
	if b.size.y > 20.0:
		var a: Vector3 = ends[0] if (ends[0] as Vector3).y < (ends[1] as Vector3).y else ends[1]
		var e: Vector3 = ends[1] if a == ends[0] else ends[0]
		var n := int(absf(e.z - a.z) / 2.2)
		for k in n + 1:
			var i := walk.put(Vector3(b.get_center().x, lerpf(a.y, e.y, float(k) / n), lerpf(a.z, e.z, float(k) / n)), 0.7, r["id"], z, int(r["ring"]))
			if was >= 0:
				walk.link(was, i)
			was = i
		return
	var rx := maxf(0.7, b.size.x * 0.5 - 0.6)
	var rz := maxf(0.7, b.size.y * 0.5 - 0.6)
	var turn := 1.72 * (2.0 * rx + 2.0 * rz)
	var m := (hi - lo) / tan(deg_to_rad(32.0))
	var n := maxi(2, int(m / 2.0))
	for k in n + 1:
		var a := TAU * m * k / n / (turn * 0.5)
		var i := walk.put(Vector3(b.get_center().x + rx * sin(a), lerpf(lo, hi, float(k) / n), b.get_center().y - rz * cos(a)), 0.7, r["id"], z, int(r["ring"]))
		if was >= 0:
			walk.link(was, i)
		was = i


## a flight inside one zone, from a corner of the lower floor to the nearest place of the upper
func _stairs(ra: Dictionary, rb: Dictionary) -> void:
	var lo: Dictionary = ra if float(ra["y0"]) < float(rb["y0"]) else rb
	var hi: Dictionary = rb if lo == ra else ra
	var from: Array = walk.in_room.get(lo["id"], [])
	var to: Array = walk.in_room.get(hi["id"], [])
	if from.is_empty() or to.is_empty():
		return
	var a: int = from[0]
	var e: int = to[0]
	var bd := 1e9
	for j: int in to:
		var d := walk.pos[a].distance_squared_to(walk.pos[j])
		if d < bd:
			bd = d
			e = j
	var h := float(hi["y0"]) - float(lo["y0"])
	var n := maxi(2, int(h / tan(deg_to_rad(32.0)) / 2.0))
	var was := a
	var p := walk.pos[a]
	var q := walk.pos[e]
	var out := signf(p.x - Rect2(lo["wp"][0], Vector2.ZERO).get_center().x)
	for k in range(1, n):
		var t := float(k) / n
		var i := walk.put(Vector3(lerpf(p.x, q.x, t) + 2.0 * sin(PI * t) * (out if out != 0.0 else 1.0), lerpf(p.y, q.y, t), lerpf(p.z, q.z, t)), 0.6, lo["id"], zone_at[lo["zone"]], int(lo["ring"]))
		walk.link(was, i)
		was = i
	walk.link(was, e)


## every door of the plan that the web does not go through is a way all the same (a leaf stood shut when it was made, or somebody was at work there); and the trap in the
## Assembly's floor, which opens for whoever carries the day
func _stitch() -> void:
	var g := AStar3D.new()
	g.reserve_space(walk.pos.size() + 16)
	for i in walk.pos.size():
		g.add_point(i, walk.pos[i])
	for i in walk.pos.size():
		for e: Array in walk.adj[i]:
			if int(e[0]) > i:
				g.connect_points(i, int(e[0]))
	var mended := PackedStringArray()
	for l: Dictionary in House.LINKS:
		if l["kind"] in ["trap", "lift", "stair"]:
			continue
		var at := Vector3(l["at"][0], l["at"][1], l["at"][2])
		var a := walk.near_in(at, l["a"])
		var b := walk.near_in(at, l["b"])
		if a < 0 or b < 0:
			log.append("no floor on one side of %s>%s" % [l["a"], l["b"]])
			continue
		var straight := walk.pos[a].distance_to(walk.pos[b])
		var ids := g.get_id_path(a, b)
		var m := 0.0
		for k in range(1, ids.size()):
			m += walk.pos[ids[k - 1]].distance_to(walk.pos[ids[k]])
		if ids.is_empty() or m > straight * 3.0 + 8.0:
			walk.link(a, b)
			g.connect_points(a, b)
			mended.append("%s>%s (%.1f m)" % [l["a"], l["b"], straight])
	if not mended.is_empty():
		log.append("doors of the plan that the web does not go through, joined here: %s" % ", ".join(mended))
	var up := walk.near_in(Vector3(0, 37, 87.5), "nec.top", 1.2)
	var out := walk.near_in(Vector3(0, 40, 88.6), "ass.hall", 0.5)
	if up >= 0 and out >= 0:
		walk.link(up, out, "trap")
		walk.one_way[up << 24 | out] = true
		walk.extra[mini(up, out) << 24 | maxi(up, out)] = TRUST["keeper"]
	var comp := walk.pieces()
	var big := KTownWalk.main_piece(comp)
	var alone := {}
	for i in comp.size():
		if comp[i] != big:
			alone[walk.room[i]] = int(alone.get(walk.room[i], 0)) + 1
	if not alone.is_empty():
		log.append("places nobody gets to: %s" % str(alone))


# ================================================================================================================ the places
func seat(at: Vector3, yaw: float, h: float, node: int, by: Vector3, key: String, pose: String) -> int:
	var j := s_at.size()
	if node >= 0 and not gets_to(4, node):
		var best := -1
		var bd := 9.0
		for i: int in walk.around(at, 3.0):
			if absf(walk.pos[i].y - at.y) < 1.2 and gets_to(4, i) and walk.pos[i].distance_squared_to(at) < bd:
				bd = walk.pos[i].distance_squared_to(at)
				best = i
		if best >= 0:
			node = best
			islands[key] = int(islands.get(key, 0)) + 1
		else:
			cut_off[key] = int(cut_off.get(key, 0)) + 1
	s_at.append(at)
	s_yaw.append(yaw)
	s_h.append(h)
	s_node.append(node)
	s_by.append(by)
	s_key.append(key)
	s_pose.append(pose)
	return j


func _groups(rec: Array) -> void:
	var by_id := {}
	var by_room := {}
	for q: Dictionary in rec:
		by_id["%s/%s" % [q["zone"], q["id"]]] = q
		if not by_room.has(q["room"]):
			by_room[q["room"]] = []
		(by_room[q["room"]] as Array).append(q)
	var used := {}
	for g: Array in GROUPS:
		for id: String in g[7]:
			used[id.get_slice("#", 0)] = true
	for g: Array in GROUPS:
		var key: String = g[0]
		var o: Dictionary = g[8] if g.size() > 8 else {}
		var r: Dictionary = rooms.get(g[1], {})
		var pl := {"key": key, "room": g[1], "zone": r["zone"], "act": g[2], "work": g[3], "pose": g[5], "h": g[6], "seats": PackedInt32Array(), "made": 0, "hid": false}
		var got: Array = []
		for id: String in g[7]:
			var id0 := id.get_slice("#", 0)
			if not by_id.has(id0):
				continue
			var q: Dictionary = by_id[id0]
			if id.contains("#"):      # (one place of several: whose the others are, others know)
				q = q.duplicate()
				q["at"] = (q["at"] as Array).slice(int(id.get_slice("#", 1)), int(id.get_slice("#", 1)) + 1)
			got.append(q)
		if (g[7] as Array).is_empty():
			for q: Dictionary in by_room.get(g[1], []):
				var id := "%s/%s" % [q["zone"], q["id"]]
				if used.has(id) or not _suits(q, g):
					continue
				got.append(q)
				used[id] = true
		var ss := PackedInt32Array()
		var rows: Array = []
		for q: Dictionary in got:
			for row: Array in q["at"]:
				rows.append([q, row])
		if o.has("two") and got.size() == 2:      # (the two of a pair one after the other: whoever sits, and whoever stands before them)
			var n: int = (got[0]["at"] as Array).size()
			var both: Array = []
			var had := {}
			for k in n:      # (whoever is nearest: one of a pair may have been left out, because nobody gets there)
				var a: Array = rows[k][1]
				var near := -1
				var nd := 9.0
				for j in range(n, rows.size()):
					var z: Array = rows[j][1]
					var dd := (float(z[0]) - float(a[0])) ** 2 + (float(z[2]) - float(a[2])) ** 2
					if dd < nd and not had.has(j):
						nd = dd
						near = j
				if near >= 0:
					had[near] = true
					both.append_array([rows[k], rows[near]])
			rows = both
		for x: Array in rows:
			var q: Dictionary = x[0]
			var row: Array = x[1]
			var at := Vector3(row[0], row[1], row[2])
			var by := Vector3(row[5], row[6], row[7]) if row.size() > 7 else at
			ss.append(seat(at, row[3], q.get("h", 0.0), int(row[4]), by, key, q.get("pose", "stand")))
		if ss.size() < int(g[4]):
			var had := ss.size()
			ss.append_array(_made(key, g, r, o, int(g[4]) - had, ss))
			pl["made"] = ss.size() - had
			if ss.size() > had:
				short[key] = [g[1], ss.size() - had, had, built.has(r["zone"])]
		pl["seats"] = ss
		places[key] = pl
	for key: String in WARD:
		var w: Dictionary = WARD[key]
		places[key] = {"key": key, "room": key, "zone": "ward", "act": "", "work": "", "pose": "stand", "h": 0.0, "seats": PackedInt32Array(), "made": 0, "hid": true, "min": w["min"], "node": door_node(w["door"]), "at": DOORS[w["door"]], "cap": int(w.get("seats", 0))}


## does what a builder has recorded serve for this
static func _suits(q: Dictionary, g: Array) -> bool:
	var acts: Array = q["acts"]
	var same := {"KNEEL": ["PRAY", "PILGRIM"], "SIT": ["REST", "AUDIENCE", "PRAY", "WATCH", "KEEP"], "STAND": ["WALK", "PILGRIM", "TALK", "AUDIENCE", "LODGE"], "SWEEP": [], "WATCH": ["REST", "KEEP"], "PRAY": ["REST"], "REST": ["TALK", "LODGE", "PILGRIM"],
		"GUARD": ["WATCH", "KEEP"], "SLEEP": ["LODGE"], "STUDY": ["READ_IN"], "DRILL": ["WATCH"] if g[3] == "master" else [], "WORK": []}
	var act: String = g[2]
	if not acts.has(act) and not acts.any(func(x: String) -> bool: return (same.get(act, []) as Array).has(x)):
		return false
	if act == "WORK":
		return str(q.get("work", "")) == g[3] or (g[3] in ["repair", "mend", "polish", "clean"] and str(q.get("work", "")) in ["repair", "mend", "polish", "clean"])
	return str(q.get("pose", "stand")) == g[5] or (g[5] in ["sit", "cushion", "kneel"] and str(q.get("pose", "stand")) in ["sit", "cushion", "kneel"])


## the carts of a Manḍē: how they stand one behind the other before the door of the scales, the first at the door; and where they are put when they are empty
## [x, z, the way they look]
const LINE := [[73.0, 2.0, 0.0], [73.0, -4.6, 0.0], [73.0, -11.2, 0.0], [73.0, -17.8, 0.0], [71.0, -23.4, 0.9], [64.8, -23.0, 1.5708], [58.2, -23.0, 1.5708], [51.6, -23.0, 1.5708], [45.0, -23.0, 1.5708], [38.4, -23.0, 1.5708], [31.8, -23.0, 1.5708], [25.8, -25.4, 1.5708]]
const PARK := [[56.0, -27.0, 0.0], [56.0, -18.4, 0.0], [52.0, -27.0, 0.0], [52.0, -18.4, 0.0], [48.0, -27.0, 0.0], [48.0, -18.4, 0.0], [44.0, -27.0, 0.0], [44.0, -18.4, 0.0], [40.0, -27.0, 0.0], [40.0, -18.4, 0.0], [36.0, -27.0, 0.0], [36.0, -18.4, 0.0]]

## places made out of the web's own: each on floor that is free, none nearer to another than `gap`
func _made(key: String, g: Array, r: Dictionary, o: Dictionary, want: int, have: PackedInt32Array) -> PackedInt32Array:
	var out := PackedInt32Array()
	var gap := float(o.get("gap", 1.2))
	var ground: Array = walk.in_room.get(g[1], [])
	if ground.is_empty():
		log.append("%s: %s has no floor" % [key, g[1]])
		return out
	if o.has("doors"):
		for d: String in o["doors"]:
			for l: Dictionary in House.LINKS:
				if "%s>%s" % [l["a"], l["b"]] == d:
					var at := Vector3(l["at"][0], l["at"][1], l["at"][2])
					var n := walk.near_in(at, g[1])
					out.append(seat(at, 0.0, 0.0, n, walk.pos[n], key, "stand"))
		return out
	if o.has("beside"):      # (two at each cart, one on either side of the yoke)
		var row: Array = LINE if o["beside"] == "LINE" else PARK
		for q: Array in row:
			for e: float in [-1.5, 1.5]:
				var side := Vector3(cos(q[2]), 0, -sin(q[2])) * e
				var at := Vector3(q[0], float(r["y0"]), q[1]) + side
				var n := walk.near_in(at, g[1])
				out.append(seat(at, q[2], 0.0, n, walk.pos[n], key, "stand"))
		return out
	if o.has("spot"):        # (the one place there is for it, before something that hangs or stands there)
		var at := Vector3(o["spot"][0], float(r["y0"]), o["spot"][1])
		var n := walk.near_in(at, g[1])
		out.append(seat(at, atan2(float(o["to"][0]) - at.x, float(o["to"][1]) - at.z), g[6], n, at, key, g[5]))
		return out
	if o.has("rows"):        # (in rows: [x, z of the first, dx, dz to the next, how many, the way they look]; on the floor there, or at a height of their own with the floor so far behind them)
		for q: Array in o["rows"]:
			for k in int(q[4]):
				var p := Vector2(float(q[0]) + float(q[2]) * k, float(q[1]) + float(q[3]) * k)
				var off := Vector2(sin(float(q[5])), cos(float(q[5]))) * -float(o.get("back", 0.0))
				var i := _free_at(p + off, ground, 0.0 if not o.has("back") else 0.6)
				if i < 0 or out.size() >= want:
					continue
				var by := Vector3(p.x + off.x, walk.pos[i].y, p.y + off.y)
				out.append(seat(Vector3(p.x, float(o.get("y", walk.pos[i].y)), p.y), q[5], g[6], i, by, key, g[5]))
		if out.size() < want:
			log.append("%s: %d places of %d in %s" % [key, out.size() + have.size(), want + have.size(), g[1]])
		return out
	if o.has("given"):       # (one by one, each with the place from which one gets to it: [x, y, z, the way one looks, x, y, z])
		for q: Array in o["given"]:
			if out.size() < want:
				var by := Vector3(q[4], q[5], q[6])
				out.append(seat(Vector3(q[0], q[1], q[2]), q[3], g[6], walk.near_in(by, g[1]), by, key, g[5]))
		return out
	if o.has("rings"):       # (rings one in the other, on a floor that is cleared for it: [metres, how many])
		var c := Vector2(o["at"][0], o["at"][1])
		for q: Array in o["rings"]:
			for k in int(q[1]):
				var p := c + Vector2.from_angle(TAU * k / float(q[1]) + float(q[0])) * float(q[0])
				var i := _free_at(p, ground, 0.0)
				if i >= 0:
					var at := Vector3(p.x, walk.pos[i].y, p.y)
					out.append(seat(at, atan2(c.x - p.x, c.y - p.y), g[6], i, at, key, g[5]))
		return out
	if o.has("serves"):      # (where whoever carries something round has to stop, so that nobody sits far from a stop: each time as near as can be to who is farthest)
		var who := PackedVector2Array()
		for k: String in o["serves"]:
			for s: int in places[k]["seats"]:
				who.append(Vector2(s_at[s].x, s_at[s].z))
		var row: Array = []
		var about := {}
		for s: int in _in_room(g[1]):
			_mark(about, Vector2(s_at[s].x, s_at[s].z), s_at[s].y, 0.8)
		for i: int in ground:
			var p := Vector2(walk.pos[i].x, walk.pos[i].z)
			if walk.clear[i] < 0.25 or absf(walk.pos[i].y - float(r["y0"])) > 0.3 or not gets_to(2, i) or not _apart(about, p, walk.pos[i].y, 0.8, 0.66):
				continue
			var near := 1e9
			for v: Vector2 in who:
				near = minf(near, v.distance_squared_to(p))
			if near >= 0.62 * 0.62:
				row.append([p, i])
		var far := PackedFloat32Array()
		far.resize(who.size())
		far.fill(1e9)
		while out.size() < want and not row.is_empty() and not who.is_empty():
			var j := 0
			for k in who.size():
				if far[k] > far[j]:
					j = k
			var best := 0
			for k in row.size():
				if (row[k][0] as Vector2).distance_squared_to(who[j]) < (row[best][0] as Vector2).distance_squared_to(who[j]):
					best = k
			var p: Vector2 = row[best][0]
			var at := Vector3(p.x, walk.pos[int(row[best][1])].y, p.y)
			out.append(seat(at, atan2(who[j].x - p.x, who[j].y - p.y), g[6], row[best][1], at, key, g[5]))
			for k in who.size():
				far[k] = minf(far[k], who[k].distance_to(p))
			row = row.filter(func(x: Array) -> bool: return (x[0] as Vector2).distance_to(p) > gap)
		return out
	var mid := Vector2.INF
	var least := 0.0
	if o.has("round") and places.has(o["round"]):
		var ss: PackedInt32Array = places[o["round"]]["seats"]
		var c := Vector2.ZERO
		for s: int in ss:
			c += Vector2(s_at[s].x, s_at[s].z)
		mid = c / maxf(1.0, ss.size())
		for s: int in ss:
			least = maxf(least, mid.distance_to(Vector2(s_at[s].x, s_at[s].z)))
		least += float(o.get("off", 0.0))
	elif o.has("at"):
		mid = Vector2(o["at"][0], o["at"][1])
		least = float(o.get("off", 0.0))
	elif o.has("near"):
		for s: Dictionary in _raw_stores:
			if s["id"] == o["near"]:
				mid = Vector2(s["p"][0], s["p"][2])
	# the spots there are: every place of the web, and rings of others in the free ground about it
	var spots: Array = []
	if o.has("line"):
		var a := Vector2(o["line"][0][0], o["line"][0][1])
		var b := Vector2(o["line"][1][0], o["line"][1][1])
		var n := int(a.distance_to(b) / gap)
		for k in n + 1:
			for e: float in [-0.55, 0.55, -1.2, 1.2]:
				var c := a.lerp(b, float(k) / n)
				var p := c + (b - a).orthogonal().normalized() * e
				var i := _free_at(p, ground, 0.0)
				if i >= 0:
					spots.append([absf(e) * 100.0 + absf(k - n * 0.5), p, i, atan2(c.x - p.x, c.y - p.y)])
	else:
		for i: int in ground:
			var p := walk.pos[i]
			if walk.clear[i] < 0.25 or absf(p.y - float(r["y0"])) > (0.3 if o.has("flat") else 6.0) or not gets_to(4, i):
				continue
			var q := Vector2(p.x, p.z)
			spots.append([0.0, q, i, 0.0])
			if walk.clear[i] >= 1.0 and want > ground.size() / 3:
				var rr := gap
				while rr < walk.clear[i] - 0.35 and rr < 1.6:
					for k in 6:
						spots.append([0.0, q + Vector2.from_angle(TAU * k / 6.0 + float(i % 7)) * rr, i, 0.0])
					rr += gap
	var wp: PackedVector2Array = r["wp"]
	for s: Array in spots:
		if o.has("line"):
			continue
		var q: Vector2 = s[1]
		if mid != Vector2.INF:
			var d := q.distance_to(mid)
			s[0] = d if d >= least else 1e6 + least - d
			s[3] = atan2(mid.x - q.x, mid.y - q.y)
		elif o.has("edge"):
			s[0] = _inside(wp, q)
		else:
			s[0] = float(absi(hash([key, roundi(q.x * 8.0), roundi(q.y * 8.0)])) % 10007)
			var c := Rect2(wp[0], Vector2.ZERO)
			for p: Vector2 in wp:
				c = c.expand(p)
			s[3] = atan2(c.get_center().x - q.x, c.get_center().y - q.y)
		if o.has("to"):
			s[3] = atan2(float(o["to"][0]) - q.x, float(o["to"][1]) - q.y)
	spots.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0] or (a[0] == b[0] and a[2] < b[2]))
	var grid := {}
	var cell := maxf(gap, 0.6)
	var others := {}
	for s: int in _in_room(g[1]):
		if not s_key[s] in (o.get("over", []) as Array):      # (one may stand where at another hour somebody else does)
			_mark(others, Vector2(s_at[s].x, s_at[s].z), s_at[s].y, 0.8)
	for s: int in have:
		_mark(grid, Vector2(s_at[s].x, s_at[s].z), s_at[s].y, cell)
	for q: Array in LEFT_FREE:
		if q[0] == g[1]:
			spots = spots.filter(func(x: Array) -> bool: return (x[1] as Vector2).distance_to(q[1]) > float(q[2]))
	for s: Array in spots:
		if out.size() >= want:
			break
		var q: Vector2 = s[1]
		var y := walk.pos[s[2]].y
		if not _apart(grid, q, y, cell, gap) or not _apart(others, q, y, 0.8, minf(gap, 0.7)):
			continue
		_mark(grid, q, y, cell)
		var at := Vector3(q.x, y, q.y)
		out.append(seat(at, s[3], g[6], s[2], at, key, g[5]))
	if out.size() < want:
		log.append("%s: %d places of %d in %s" % [key, out.size() + have.size(), want + have.size(), g[1]])
	return out


var _raw_stores: Array = []


func _free_at(p: Vector2, ground: Array, more: float) -> int:
	for i: int in ground:
		if Vector2(walk.pos[i].x, walk.pos[i].z).distance_to(p) < walk.clear[i] - 0.05 + more:
			return i
	return -1


func _in_room(r: String) -> PackedInt32Array:
	var out := PackedInt32Array()
	for k: String in places:
		if places[k]["room"] == r:
			out.append_array(places[k]["seats"])
	return out


static func _mark(grid: Dictionary, q: Vector2, y: float, cell: float) -> void:
	var k := Vector2i(floori(q.x / cell), floori(q.y / cell))
	if not grid.has(k):
		grid[k] = []
	(grid[k] as Array).append(Vector3(q.x, y, q.y))


static func _apart(grid: Dictionary, q: Vector2, y: float, cell: float, gap: float) -> bool:
	var k := Vector2i(floori(q.x / cell), floori(q.y / cell))
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			for v: Vector3 in grid.get(k + Vector2i(dx, dz), []):
				if absf(v.y - y) < 1.5 and Vector2(v.x, v.z).distance_to(q) < gap - 0.001:
					return false
	return true


func door_node(d: String) -> int:
	return walk.near_any(DOORS[d], 1.0, 0)


# ------------------------------------------------------------------ what holds goods
var alias := {}                            # a builder's name for a store -> the name it has here (the scene asks by the builder's: ls_sim_layer.gd, pieces_at)

func _stores(rec: Array) -> void:
	var has := {}
	var mine := {}
	for q: Array in PRETEND:
		if q[3] != "":
			mine["%s|%s" % [q[1], q[3]]] = q[0]
	var known_as := {}
	for q: Dictionary in rec:
		var n := int(q.get("n", 1))
		# (two of them say what one piece holds, the others what all of them do)
		var kg := float(q["kg"]) * (n if str(q["id"]) in ["gla.day", "hal.lamps"] else 1)
		var m3 := float(q["m3"]) * (n if str(q["id"]) in ["gla.day", "hal.lamps"] else 1)
		var p := Vector3(q["p"][0], q["p"][1], q["p"][2])
		var by := Vector3(q["by"][0], q["by"][1], q["by"][2]) if q.get("by") is Array else p
		var node := int(q["node"])
		if node < 0:
			node = walk.near_any(p, 2.5)
			by = walk.pos[node] if node >= 0 else p
		var id: String = q["id"] if str(q["id"]).contains(".") else "%s.%s" % [{"school": "sch", "readers": "rea", "testimony": "tes"}.get(q["zone"], q["zone"]), q["id"]]
		var rg := "%s|%s" % [q["room"], q["good"]]
		has[rg] = true
		if mine.has(rg) and mine[rg] != id:
			alias[id] = mine[rg]
			if known_as.has(rg) and not q["good"] in ["tsampa", "butter_tea"]:      # (twelve bins of one thing in one room are one store; the arks of a hall are not)
				var s: Dictionary = stores[int(known_as[rg])]
				s["kg"] = float(s["kg"]) + kg
				s["m3"] = float(s["m3"]) + m3
				s["n"] = int(s["n"]) + n
				continue
			if not known_as.has(rg):
				id = mine[rg]
			else:
				alias.erase(id)
		if not known_as.has(rg):
			known_as[rg] = stores.size()
		stores.append({"id": id, "room": q["room"], "zone": q["zone"], "kind": q.get("kind", "box"), "good": q["good"], "kg": kg, "m3": m3, "n": n, "at": p, "node": node, "by": by, "pretended": false})
	for q: Array in PRETEND:
		if has.has("%s|%s" % [q[1], q[3]]):
			continue
		var room: String = q[1]
		if WARD.has(room):
			var w: Dictionary = WARD[room]
			stores.append({"id": q[0], "room": room, "zone": "ward", "kind": q[2], "good": q[3], "kg": q[4], "m3": q[5], "n": q[7], "at": DOORS[w["door"]], "node": door_node(w["door"]), "by": DOORS[w["door"]], "pretended": true, "min": w["min"]})
			continue
		var r: Dictionary = rooms[room]
		var p := Vector2.ZERO
		if (q[6] as Array).is_empty():
			for v: Vector2 in r["wp"]:
				p += v / float((r["wp"] as PackedVector2Array).size())
			p += Vector2.from_angle(float(absi(hash(q[0])) % 628) / 100.0) * 1.2
		else:
			p = Vector2(q[6][0], q[6][1])
		var n := walk.near_in(Vector3(p.x, r["y0"], p.y), room, 2.0)
		if n < 0:
			log.append("%s: no floor in %s" % [q[0], room])
			continue
		stores.append({"id": q[0], "room": room, "zone": r["zone"], "kind": q[2], "good": q[3], "kg": q[4], "m3": q[5], "n": q[7], "at": Vector3(p.x, r["y0"], p.y), "node": n, "by": walk.pos[n], "pretended": true})


# ------------------------------------------------------------------ where one sleeps
## the hundred and eight doors, as ls_z_cells.gd has them (its doors(), F and ZW; tests/longsong_house_sim_test.gd holds the two against each other)
const CEL_AWAY := [[0, -1, 4], [0, 1, 11], [1, -1, 2], [1, -1, 9], [1, -1, 15], [1, 1, 6], [1, 1, 12], [2, -1, 5], [2, -1, 11], [2, 1, 1], [2, 1, 14]]
const CEL_F := [0.0, 3.2, 6.4]
static func cell_doors() -> Array:
	var out: Array = []
	for t in 3:
		for s: float in [-1.0, 1.0]:
			for n in 18:
				var x := -27.2 + 3.2 * n
				var id := ""
				if t == 0:
					id = str(({1: "c1", 7: "c2", 13: "c3"} if s < 0.0 else {3: "c4", 13: "c5", 16: "c6"}).get(n, ""))
					if s > 0.0 and n in [8, 9]:
						x = -2.45 if n == 8 else 1.74
				out.append({"x": x, "s": s, "t": t, "n": n, "id": id, "away": id == "c5" or CEL_AWAY.has([t, int(s), n])})
	return out


func _berths() -> void:
	var o: Vector3 = House.ORIGINS["cells"]
	var cells: Array = []
	for d: Dictionary in cell_doors():
		if d["id"] != "" or d["away"]:
			continue
		var at := o + Vector3(d["x"], CEL_F[d["t"]], float(d["s"]) * 3.12)
		var n := walk.near_in(at, "cel.court", 0.8)
		if n < 0:
			continue
		var row := {"at": at, "node": n, "yaw": 0.0 if float(d["s"]) > 0.0 else PI, "tier": d["t"], "n": d["n"], "side": d["s"]}
		doors.append(row)
		for k in 4:
			cells.append([at, n, row["yaw"], -1, doors.size() - 1])
	cells.sort_custom(func(a: Array, b: Array) -> bool: return (a[0] as Vector3).x < (b[0] as Vector3).x)
	berths["cells"] = cells
	berths["open"] = _seat_beds("beds.open")
	# PLAINLY: the Sleeping House has no more doors than that. A passage lies under it, eighty doors and four to a door; one goes down to it under either of the street's two
	# stairs, and from the Run. (Nobody has drawn these three ways down yet: a hatch and a stair under the head of each flight would do)
	berths["down"] = _behind([[Vector3(37.0, 40, 90.0), "cel.court"]], 130, "the lower passage, west") \
		+ _behind([[Vector3(85.0, 40, 94.0), "cel.court"]], 100, "the lower passage, east") + _behind([[Vector3(93.2, 40, 98.0), "run.east"]], 100, "the lower passage, by the Run")
	# ... and the novices sleep in a row of forty over the School's long board, up two stairs, one at either end of it
	berths["school"] = _behind([[Vector3(-32.0, 40, 90.6), "sch.board"], [Vector3(-75.0, 40, 90.6), "sch.board"]], 160, "the School's upper row")
	berths["elders"] = _behind_seats("elder.rooms", 39)
	berths["abbot"] = _seat_beds("abb.bed")
	berths["cots"] = _seat_beds("abb.cots")
	berths["masters"] = _seat_beds("doj.beds").slice(0, 8) + _behind([[Vector3(-83.0, 40, 73.5), "doj.masters"], [Vector3(-87.0, 40, 73.5), "doj.masters"]], maxi(0, 8 - (places["doj.beds"]["seats"] as PackedInt32Array).size()), "the masters' room")
	berths["still"] = _behind([[Vector3(-78.4, 49, 84.0), "sti.masters"], [Vector3(-78.4, 49, 90.0), "sti.masters"], [Vector3(-78.4, 49, 96.0), "sti.masters"]], 12, "the masters' cells")
	berths["keepers"] = _seat_beds("kee.bed")
	berths["pile"] = _seat_beds("clo.bed")


func _seat_beds(key: String) -> Array:
	var out: Array = []
	for s: int in places[key]["seats"]:
		out.append([s_at[s], s_node[s], s_yaw[s], s, -1])
	return out


func _behind(at: Array, n: int, _what: String) -> Array:
	var out: Array = []
	for k in n:
		var q: Array = at[k % at.size()]
		var i := walk.near_in(q[0], q[1], 1.0)
		if i < 0:
			continue
		out.append([q[0], i, 0.0, -1, -1])
	return out


func _behind_seats(key: String, n: int) -> Array:
	var out: Array = []
	var ss: PackedInt32Array = places[key]["seats"]
	for k in n:
		var s := ss[k % ss.size()]
		out.append([s_at[s], s_node[s], s_yaw[s], -1, -1])
	return out


# ================================================================================================================ the people
## a number between 0 and 1 that is always the same for this person and this question
static func h(a: int, b: int, c: int = 0) -> float:
	var x := (a * 73856093) ^ (b * 19349663) ^ (c * 83492791) ^ 797
	x = (x ^ (x >> 13)) * 1274126177
	x = x ^ (x >> 16)
	return float(absi(x) % 100000) / 100000.0


func _people() -> void:
	var left := {}
	for k: String in berths:
		left[k] = (berths[k] as Array).duplicate()
	for name_: String in CALLINGS:
		var q: Dictionary = CALLINGS[name_]
		for k in int(q["n"]):
			_one(name_, q, k, left)
	_by_names()
	# who sits where: a cushion in the Assembly, a place at the Table. Two who share a craft that begins before the Opening share a cushion, a day each
	_cushions()
	_tables()


## a thousand people take the names of some twenty chroniclers, so there are nine of nearly every one. The house tells them apart by what it knows of them
const BY_NAMES := ["who hums", "who came in the snow", "who was a ferryman", "who mislays spoons", "who came for a week", "the younger", "who keeps string", "who sings flat", "who was a judge", "who never sits", "who gets letters", "who came twice", "who draws in the margins",
	"who cannot swim", "who won the argument", "who lost the argument", "who was a miller", "who is always early", "who talks to the stoves", "who had a shop", "who remembers numbers", "who sleeps by the window", "who was sent", "who knows the goats", "who reads walking", "who was a tax clerk",
	"who paints cats", "who never asks twice", "who waters everything", "who came by sea", "who is always last", "who was a baker once", "who counts stairs", "who snores", "who lets the cat in", "who was somebody else", "who whistles", "who came with a donkey"]
const YOUNG_NAMES := ["who asks", "who came with a goat", "who counts aloud", "the youngest", "who loses things", "from the end bed", "who can whistle", "who walks at night", "who is always last", "who knows the answer", "who grew", "who has a loose tooth", "who came in the snow", "who chews the brush", "who is nearly tall",
	"who laughs first", "who came back", "who keeps a beetle", "who can do the owl", "who was not asleep", "who sits on one foot", "who writes to an aunt", "who is good at soup", "who fell in the pond"]

func _by_names() -> void:
	var of := {}
	for c: Dictionary in people:
		if c["calling"] == "abbot" or c["role"] in FROM_VALLEY:
			continue
		var n: String = c["name"]
		var row: Array = of.get(n, [])
		row.append(c["i"])
		of[n] = row
	for n: String in of:
		var row: Array = of[n]
		if row.size() < 2:
			continue
		var used := {}
		for i: int in row.slice(1):      # (the first of them has the name to themselves)
			var pool: Array = YOUNG_NAMES if people[i]["role"] == "novice" else BY_NAMES
			var from := absi(hash("%s|%d" % [n, i])) % pool.size()
			for k in pool.size():
				var b: String = pool[(from + k) % pool.size()]
				if not used.has(b):
					used[b] = true
					people[i]["name"] = "%s, %s" % [n, b]
					break


func _one(calling: String, q: Dictionary, k: int, left: Dictionary) -> void:
	var i := people.size()
	var role: String = q["role"]
	var trust: String = "elder" if calling == "clerk" and k in [7, 8, 9] else q.get("trust", {"monk": "monk", "novice": "novice", "elder": "elder", "operative": "elder", "master": "elder", "keeper": "keeper", "warden": "monk", "servant": "house", "artisan": "house"}.get(role, "guest"))
	var c := {"i": i, "id": "%s-%d" % [calling.replace(" ", "-"), k + 1], "role": role, "calling": calling, "says": q["says"], "k": k, "trust": TRUST[trust if calling != "clerk" or k != 14 else "keeper"], "look": LOOK[role], "cushion": -1, "sit": -1, "tseat": -1, "turn": k % 2}
	if calling == "abbot":
		c["look"] = "abbot"
	elif role == "servant" and h(i, 3) < 0.5:
		c["look"] = "lay2"
	elif role == "pilgrim" and k % 2 == 1:
		c["look"] = "pilgrim2"
	elif calling == "headman":
		c["look"] = "villager"
	c["age"] = "child" if role == "child" else ("elder" if role == "elder" or (role in ["monk", "warden", "scholar", "servant", "pilgrim", "villager"] and h(i, 5) < 0.14) or calling == "headman" else ("young" if role == "novice" or h(i, 5) > 0.72 else "adult"))
	var n: Dictionary = KSimNames.draw_person("longsong", c["id"], "xanadu" if role in FROM_VALLEY else "historians", "", "common", {}, 797)
	c["name"] = "The Abbot" if calling == "abbot" else str(n.get("name", c["id"]))
	c["sex"] = str(n.get("sex", "m"))
	c["guest"] = role in COMERS
	# a bed
	var bed: String = q["bed"] if calling != "clerk" or k != 14 else "pile"      # (the Clerk from the Pile sleeps in the Closed Ward, with a lamp)
	var b: Array = []
	if calling == "attendant" and not (left["cots"] as Array).is_empty():      # (two of them sleep at the Abbot's kettle)
		bed = "cots"
	match bed:
		"e", "w":
			# (the operatives and whoever has an early or a late duty first: what is left goes down)
			if (left["open"] as Array).size() > 0 and calling in ["student", "scribe", "debater"] and k < 3:
				b = (left["open"] as Array).pop_back()
				c["home"] = "cells"
			elif (left["cells"] as Array).size() > (0 if role == "operative" else 80):      # (eighty are kept for those of the road)
				b = (left["cells"] as Array).pop_back() if bed == "e" else (left["cells"] as Array).pop_front()
				c["home"] = "cells"
			else:
				b = (left["down"] as Array).pop_back() if bed == "e" else (left["down"] as Array).pop_front()
				c["home"] = "down"
		"down":
			b = (left["down"] as Array).pop_front()
			c["home"] = "down"
		"school", "elders", "masters", "still", "abbot", "pile", "cots":
			b = (left[bed] as Array).pop_front()
			c["home"] = bed
		"keepers":      # (three beds for twelve who stand four watches of three: no bed is ever cold)
			b = (berths["keepers"] as Array)[k % maxi(1, (berths["keepers"] as Array).size())]
			c["home"] = "keepers"
		"ward.lay":
			c["home"] = "ward.lay.w" if k % 2 == 0 else "ward.lay.e"
		_:
			c["home"] = bed
	if b.is_empty():
		var w: Dictionary = places[c["home"]]
		b = [w["at"], w["node"], 0.0, -1, -1]
	c["bed"] = b[0]
	c["bed_node"] = b[1]
	c["bed_yaw"] = b[2]
	c["bed_seat"] = b[3]
	c["door"] = b[4]
	people.append(c)
	for g: Array in [[by_role, role], [by_calling, calling]]:
		var into: Dictionary = g[0]
		if not into.has(g[1]):
			into[g[1]] = []
		(into[g[1]] as Array).append(i)


func _cushions() -> void:
	var j := 0
	for i: int in by_role["novice"]:
		people[i]["cushion"] = j if j < 24 else j - 24
		people[i]["row"] = "cushion.n" if j < 24 else "cushion"
		j += 1
	j = 0
	for i: int in by_role["elder"]:
		people[i]["cushion"] = j
		people[i]["row"] = "bench.e"
		j += 1
	# 136 of the 624 maroon ones are the older novices'. Of the rest 376 have an owner, 112 have two
	var early: Array = []
	var late: Array = []
	for i: int in by_role["monk"]:
		var q: Dictionary = CALLINGS[people[i]["calling"]]
		people[i]["row"] = "cushion"
		if people[i]["calling"] == "still sitter":
			people[i]["cushion"] = -1      # (they have their own, in the Hall of Stillness)
		elif q.has("early") or q.has("watch") or people[i]["calling"] in ["day bearer", "gardener", "sweeper", "orchard hand"]:
			early.append(i)
		else:
			late.append(i)
	var at := 136
	var room := 624 - 136
	# (as many share as there must be: pairs of one calling, one at the Opening on even days and the other on odd)
	var pairs := maxi(0, early.size() + late.size() - room)
	var e := 0
	while e < early.size():
		var i: int = early[e]
		people[i]["cushion"] = at
		if pairs > 0 and e + 1 < early.size() and people[early[e + 1]]["calling"] == people[i]["calling"]:
			var m: int = early[e + 1]
			people[m]["cushion"] = at
			people[i]["mate"] = m
			people[m]["mate"] = i
			people[i]["parity"] = 0
			people[m]["parity"] = 1
			pairs -= 1
			e += 1
		e += 1
		at += 1
	for i: int in late:
		people[i]["cushion"] = at if at < 624 else -1
		at += 1
	if at > 624:
		log.append("%d monks have no cushion" % (at - 624))
	j = 0
	for i: int in by_role["scholar"]:
		people[i]["cushion"] = j % 52
		people[i]["row"] = "cushion.g"
		j += 1


## THE THREE SITTINGS are three parts of the house, so that no workshop is ever empty, and there are three hundred and twenty places for nine hundred and fifty people:
## it comes out to a dozen or so. TURNS: how many of those whose turn the week settles (the kitchen's two turns, the bearers', the watch's upper posts) come to each.
## SITS: for every other craft how many of ten eat at the first and at the second; the rest eat last, and have a bowl in the middle of the morning
const TURNS := {"cook": [21, 0, 21], "baker": [5, 0, 5], "day bearer": [18, 0, 18], "healer": [3, 2, 6], "warden": [14, 0, 23], "the radio's": [4, 0, 8]}
const SITS := {"scribe": [0, 5], "binder": [0, 5], "lens grinder": [0, 5], "clock mender": [0, 5], "seal cutter": [0, 5], "archivist": [0, 5], "weaver": [0, 5], "student": [0, 5], "lamplighter": [0, 6], "debater": [1, 7],
	"teacher": [2, 8], "reader": [2, 8], "clerk": [2, 8], "guest monk": [3, 7], "horn player": [3, 7], "sweeper": [2, 8], "sacristan": [2, 8], "attendant": [3, 7], "still sitter": [0, 10],
	"launderer": [1, 9], "lamp hand": [0, 10], "cleaner": [2, 8], "scullion": [5, 0], "porter": [0, 7], "block cutter": [0, 10]}

func _tables() -> void:
	var sits: Array = [[], [], []]
	var turns := [0, 0, 0]
	for w: String in TURNS:
		for s in 3:
			turns[s] += int(TURNS[w][s])
	for r: String in ["novice", "elder", "master"]:
		for i: int in by_role[r]:
			sits[0].append(i)
	for i: int in by_role["operative"]:
		people[i]["sit"] = 1 + int(people[i]["k"]) % 2
	turns[1] += 19      # (of the eighty of the road some fifty are at home, and twelve of them at the radio)
	turns[2] += 19
	for w: String in by_calling:
		var row: Array = by_calling[w]
		if w == "printer":      # (thirty at the presses in the morning, who eat last; the eighteen of the second turn eat first and go down)
			for k in row.size():
				(sits[0 if k >= 30 else 2] as Array).append(row[k])
		elif w == "gardener":
			for i: int in row:
				people[i]["sit"] = 2
			turns[2] += 26
		elif w == "carpenter":      # (six of the twelve, who come up with what they have made)
			for k in row.size():
				if k % 2 == 0:      # (every other one, so that whichever six have the benches on a day, three of them are still there at eleven)
					(sits[0] as Array).append(row[k])
				else:
					people[row[k]]["sit"] = -1
		elif SITS.has(w):
			for k in row.size():
				var x := posmod(k * 7, 10)
				var a: int = SITS[w][0]
				(sits[0 if x < a else (1 if x < a + int(SITS[w][1]) else 2)] as Array).append(row[k])
	# (what does not come out even: from the fullest sitting to the emptiest, those of the crafts that have halves anyway)
	# (serves at one sitting and eats at another: the same number every day, ls_sim_week.gd's DUTIES)
	for guard in 90:
		var full := [sits[0].size() + turns[0], sits[1].size() + turns[1], sits[2].size() + turns[2]]
		var most := 0 if full[0] >= full[1] and full[0] >= full[2] else (1 if full[1] >= full[2] else 2)
		var least := 0 if full[0] <= full[1] and full[0] <= full[2] else (1 if full[1] <= full[2] else 2)
		if full[most] - full[least] < 3:
			break
		var row: Array = sits[most]
		var moved := false
		for j in range(row.size() - 1, -1, -1):
			if people[row[j]]["calling"] in ["scribe", "debater", "student", "sweeper", "clock mender", "archivist", "teacher", "clerk", "guest monk", "attendant", "reader"] and posmod(j * 5 + guard, 3) == 0:
				(sits[least] as Array).append(row.pop_at(j))
				moved = true
				break
		if not moved:
			break
	for s in 3:
		var row: Array = sits[s]
		for k in row.size():
			people[row[k]]["sit"] = s
			# (a place of one's own; a craft sits together, and the novices at the two tables nearest the reader)
			people[row[k]]["tseat"] = k if k < 320 else -1
	for i: int in by_role["warden"]:
		people[i]["sit"] = -1      # (those of the upper posts, by the day: ls_sim_week.gd)
	for i: int in by_role["scholar"]:
		people[i]["sit"] = int(people[i]["k"]) % 3
		people[i]["tseat"] = 1000 + int(people[i]["k"]) / 3
	log.append("the Table: %d, %d and %d at the three sittings, of 320 places" % [sits[0].size() + turns[0], sits[1].size() + turns[1], sits[2].size() + turns[2]])


## what the web, the places and the people came to, in a few lines
func report() -> PackedStringArray:
	var out := PackedStringArray()
	out.append("web: %d places, %d of them in the stead of what is not built; %d neighbourhoods; ms %s" % [walk.pos.size(), walk.pos.size() - _built_nodes(), walk.rep.size(), str(ms)])
	out.append_array(log)
	var made := PackedStringArray()
	for k: String in short:
		if short[k][3]:
			made.append("%s in %s: %d (%d recorded)" % [k, short[k][0], short[k][1], short[k][2]])
	out.append("made here in finished zones: %s" % "; ".join(made))
	out.append("got to from beside: %s; not to be got to: %s" % [str(islands), str(cut_off)])
	out.append("people: %d, %d of them of the house; seats %d; stores %d" % [people.size(), people.filter(func(c: Dictionary) -> bool: return not c["guest"]).size(), s_at.size(), stores.size()])
	return out


func _built_nodes() -> int:
	var n := 0
	for i in walk.pos.size():
		if built.has(zones[walk.zone[i]]):
			n += 1
	return n
