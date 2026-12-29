extends RefCounted
## WHAT LONGSONG EATS, CARRIES AND PAYS. Goods are kilograms in what the builders drew (ls_sim_plan.gd's stores: their containers' room is all the room there is), in
## somebody's hands, in the hoist, on a cart or on a beast. Nothing goes from one place to another by itself: whoever has porter's hours (Week.LOADS) takes what is
## wanted soonest and lies nearest, thirty kilograms at a time, by the Hands and the Run. What is eaten was carried there by somebody, out of what was cooked by
## somebody, out of what came up the road on a cart.
##
## THE WAY OF THE BARLEY. Cart > the yard > the scales (weighed, booked) > the bin > the foot of the hoist > forty metres up > the kitchen > roasted and ground
## > the arks of a hall > a bowl. Tea: butter, brick tea, salt and wood the same way to the kettles; then in pails to the vats. The Assembly's four coppers are
## brewed where they stand, by the eight who are up first. The works' hall and the ward cook for themselves, from barley that is carried to them.
##
## WHAT IS WANTED. Each hall is kept as full as the week says it will be needed (`need`: who eats where, half hour by half hour, today and tomorrow): tea for four
## hours, tsampa until tomorrow noon; on Vensḍē evening for all of Tarsḍē, when no fire is lit. Every other store has a line in LEVELS. What the top of the house
## lacks is asked of the foot of the hoist (`_lack`), and that of the barn.
##
## THE LEDGER is closed: opening + made + imported = held + used + exported + spoiled, for every good, to a gram in thirty days (longsong_house_sim_test.gd). Water is
## left out of it: tea is what went in and the water of the spring, booked together as made. Money is KMoney's, in hundredths of a Talent.

const Week := preload("res://longsong/ls_sim_week.gd")
const Valley := preload("res://longsong/ls_valley.gd")
const KTownCarry := preload("res://krator/sim/town/ktown_carry.gd")
const KTownStore := preload("res://krator/sim/town/ktown_store.gd")
const KTownBooks := preload("res://krator/sim/town/ktown_books.gd")
const KTownMoney := preload("res://krator/sim/town/ktown_money.gd")
const KTownSpoil := preload("res://krator/sim/town/ktown_spoil.gd")
const KMoney := preload("res://krator/items/kmoney.gd")
const KItems := preload("res://krator/items/kitems.gd")

const AT := 0
const TO := 1
const KEY := 2
const ACT := 3
const WORK := 4
const LOAD := 5
const HOW := 6
const SEAT := 7
const WHY := 8
const DAY := 1440

# ------------------------------------------------------------------ the goods
## kilograms to a cubic metre as it is stored; Talents a kilogram (the old town's prices, godot/oidong/ov_monastery_econ.gd; what it did not have is marked +); what a
## load of it looks like
const KG_M3 := {"barley": 750.0, "tsampa": 600.0, "butter": 920.0, "butter_tea": 950.0, "tea_bricks": 350.0, "salt": 1200.0, "vegetables": 530.0, "dried_fruit": 650.0, "fuelwood": 400.0, "lamp_oil": 920.0, "incense": 500.0,
	"yak_wool": 300.0, "cloth": 300.0, "silk": 350.0, "bark_paper": 550.0, "pine_ink": 1080.0, "sutras": 550.0, "chronicles": 550.0, "relic_seals": 1500.0, "clockwork": 800.0, "mini_procrastinator": 400.0, "order_gear": 600.0,
	"brass": 4000.0, "steel": 4000.0, "glass": 1300.0, "lenses": 1200.0, "reagents": 700.0, "saffron": 180.0, "gold": 19300.0, "sand": 1550.0}
const PRICE := {"barley": 0.018, "tsampa": 0.09, "butter": 0.14, "butter_tea": 0.125, "tea_bricks": 0.52, "salt": 0.034, "vegetables": 0.03, "dried_fruit": 0.32, "fuelwood": 0.02, "lamp_oil": 0.165, "incense": 1.2,
	"yak_wool": 0.15, "cloth": 0.4, "silk": 9.0, "bark_paper": 0.36, "pine_ink": 1.1, "sutras": 1.375, "chronicles": 6.0, "relic_seals": 18.0, "clockwork": 9.33, "mini_procrastinator": 22.5, "order_gear": 4.4,
	"brass": 0.8, "steel": 0.6, "glass": 1.4, "lenses": 6.0, "reagents": 7.0, "saffron": 110.0, "gold": 900.0, "sand": 0.0}      # + vegetables, silk, glass, saffron, gold
const LOOKS := {"barley": "sack", "tsampa": "sack", "salt": "sack", "sand": "pack", "butter": "jar", "lamp_oil": "jar", "pine_ink": "jar", "butter_tea": "pail", "vegetables": "basket", "dried_fruit": "basket", "fuelwood": "wood", "incense": "basket",
	"saffron": "jar", "gold": "tray", "lenses": "tray", "clockwork": "tray", "relic_seals": "tray", "mini_procrastinator": "tray", "brass": "tray", "steel": "tray", "glass": "tray", "reagents": "jar", "chronicles": "book", "sutras": "bale"}
const SPOIL := {"butter_tea": 0.15, "vegetables": 0.002, "butter": 0.001, "tsampa": 0.001, "barley": 0.00025, "dried_fruit": 0.0005}

const CARRY := 30.0                # what one carries up and down stairs all day
const SACK := 50.0                 # ... and on the back over the thirty level metres between the yard, the scales and the bins
const HOIST_KG := 150.0
const HOIST_UP := 6                # minutes
const HOIST_DOWN := 4
const CART_KG := 1200.0            # two yaks and a two-wheeled cart
const BEASTS := 24
const BEAST_KG := 187.5            # four and a half tonnes on twenty-four: more than a yak's 75 and a horse's 100 in the old town, as the owner's caravan has it

# ------------------------------------------------------------------ bowls
## tsampa, tea, greens in kilograms: what the house says of itself (Assembly: 260 kg of tea and 111 of tsampa for 740 cushions)
const BOWL_OPEN := Vector3(0.15, 0.35, 0.0)
const BOWL_NOON := Vector3(0.20, 0.35, 0.09)
const BOWL_EVENING := Vector3(0.15, 0.30, 0.0)
const BOWL_BETWEEN := Vector3(0.05, 0.15, 0.0)
const BOWL_SICK := Vector3(0.10, 0.25, 0.0)
const BOWL_BAG := Vector3(0.12, 0.25, 0.0)
const FOOD := ["tsampa", "butter_tea", "vegetables"]

## halls that eat out of one another's arks are one (the ward's four tables: nothing of the ward is built, and nobody is seen carrying between them)
const HALL_ZONES := {"tab": ["tab.hall"], "mess": ["sch.mess"], "res": ["res.tea"], "cat": ["cat.reading"], "han": ["han.hall"], "kee": ["kee.table", "kee.gate", "kee.weigh", "kee.round"], "kit": ["kit.round", "kit.bake", "kit.scull"], "ass": ["ass.hall"],
	"ask": ["ask.porter", "ask.way"], "deb": ["deb.court"], "sick": ["cel.sick"], "sil": ["sil.radio"], "abb": ["abb.pantry"], "wel": ["wel.hall"], "ward": ["ward.hall.w", "ward.hall.h", "ward.hall.f", "ward.hall.m"]}
const OWN_FIRE := ["kit", "ass", "han", "ward"]      # they are cooked for where they are

# ------------------------------------------------------------------ what is kept where
## store, the good, ordered when there is less, up to, from where (the first that has some), how urgent (0 for the next meal, 1 as a rule, 2 when there is time).
## "hoist": the landing at the hoist's head; what is not there is asked of its foot, and there of FOOT's stores
const LEVELS := [
	["kit.barley", "barley", 700.0, 960.0, ["hoist"], 1], ["kit.roast", "barley", 90.0, 210.0, ["kit.barley"], 1], ["kit.wood", "fuelwood", 330.0, 540.0, ["hoist"], 1], ["kit.wood2", "fuelwood", 50.0, 120.0, ["hoist"], 1],
	["kit.butter", "butter", 85.0, 145.0, ["hoist"], 1], ["kit.tea", "tea_bricks", 27.0, 41.0, ["hoist"], 1], ["kit.salt", "salt", 60.0, 115.0, ["hoist"], 1], ["kit.larder", "vegetables", 120.0, 185.0, ["hoist"], 1], ["kit.roots", "vegetables", 40.0, 100.0, ["hoist"], 2],
	["ass.butter", "butter", 8.5, 16.0, ["kit.butter"], 1], ["ass.brick", "tea_bricks", 3.6, 7.0, ["kit.tea"], 1], ["ass.salt", "salt", 2.4, 6.0, ["kit.salt"], 1], ["ass.wood", "fuelwood", 34.0, 85.0, ["kit.wood"], 1],
	["han.barley", "barley", 90.0, 170.0, ["fro.barley", "tit.bin"], 1], ["han.butter", "butter", 7.0, 18.0, ["tit.butter"], 1], ["han.brick", "tea_bricks", 3.0, 9.0, ["tit.tea"], 1], ["han.salt", "salt", 2.0, 8.0, ["tit.salt"], 1], ["han.wood", "fuelwood", 70.0, 190.0, ["tit.wood"], 1],
	["ward.barley", "barley", 420.0, 700.0, ["fro.barley", "tit.bin"], 1], ["ward.butter", "butter", 26.0, 58.0, ["fro.butter", "tit.butter"], 1], ["ward.tea", "tea_bricks", 12.0, 38.0, ["ward.in", "tit.tea"], 1], ["ward.salt", "salt", 9.0, 28.0, ["ward.in", "tit.salt"], 1],
	["tit.wood", "fuelwood", 6500.0, 9000.0, ["ward.wood"], 2], ["tit.greens", "vegetables", 450.0, 900.0, ["ward.clamp"], 2], ["fro.greens", "vegetables", 60.0, 118.0, ["ward.clamp"], 1],
	["tit.salt", "salt", 3000.0, 3000.0, ["ward.in"], 2], ["tit.tea", "tea_bricks", 1480.0, 1480.0, ["ward.in"], 2], ["tit.oil", "lamp_oil", 2300.0, 2300.0, ["ward.in"], 2], ["tit.incense", "incense", 190.0, 190.0, ["ward.in"], 2], ["tit.wares", "", 800.0, 800.0, ["ward.in"], 2],
	["tit.fruit", "dried_fruit", 690.0, 690.0, ["ward.fruit"], 2],
	["run.oil", "lamp_oil", 230.0, 400.0, ["hoist"], 1], ["run.wool", "yak_wool", 60.0, 150.0, ["hoist"], 1],
	["cha.vat", "butter", 60.0, 118.0, ["kit.butter"], 2], ["cha.incense", "incense", 6.0, 11.5, ["hoist"], 2], ["fro.twigs", "incense", 8.0, 15.0, ["tit.incense"], 2],
	["pre.paper", "bark_paper", 900.0, 1580.0, ["fro.paper", "tit.paper"], 1], ["pre.ink", "pine_ink", 30.0, 88.0, ["tit.wares"], 1], ["pre.cloth", "cloth", 20.0, 60.0, ["hoist.low", "tit.wares"], 1], ["pre.coal", "fuelwood", 250.0, 680.0, ["tit.wood"], 2], ["pre.iron", "steel", 120.0, 235.0, ["tit.wares"], 2],
	# what the workshops above need: porters bring it as far as the shelf by their door, and one of the house takes it in
	["run.in", "bark_paper", 25.0, 60.0, ["hoist"], 1], ["run.in", "pine_ink", 2.0, 6.0, ["hoist"], 2], ["run.in", "brass", 6.0, 16.0, ["hoist"], 2], ["run.in", "steel", 1.0, 4.0, ["hoist"], 2], ["run.in", "reagents", 1.0, 4.0, ["hoist"], 2], ["run.in", "glass", 1.0, 4.0, ["hoist"], 2],
	["run.in", "incense", 1.0, 4.0, ["hoist"], 2], ["cat.paper", "bark_paper", 60.0, 150.0, ["run.in"], 2], ["cat.ink", "pine_ink", 8.0, 22.0, ["run.in"], 2], ["res.brass", "brass", 50.0, 88.0, ["run.in"], 2], ["res.steel", "steel", 20.0, 58.0, ["run.in"], 2],
	["res.reagents", "reagents", 12.0, 38.0, ["run.in"], 2], ["res.glass", "glass", 6.0, 24.0, ["run.in"], 2], ["res.incense", "incense", 2.0, 8.0, ["run.in"], 2],
	# what goes down and out
	["run.out", "clockwork", 90.0, 90.0, ["res.clockwork"], 2], ["run.out", "relic_seals", 40.0, 40.0, ["res.relicseals"], 2], ["run.out", "mini_procrastinator", 12.0, 12.0, ["res.minis"], 2], ["run.out", "chronicles", 60.0, 60.0, ["cat.scrolls"], 2],
	["kit.hoist", "clockwork", 60.0, 60.0, ["run.out"], 2], ["kit.hoist", "relic_seals", 40.0, 40.0, ["run.out"], 2], ["kit.hoist", "mini_procrastinator", 12.0, 12.0, ["run.out"], 2], ["kit.hoist", "chronicles", 60.0, 60.0, ["run.out"], 2], ["kit.hoist", "cloth", 60.0, 60.0, ["run.cloth"], 2],
	["ward.out", "sutras", 900.0, 900.0, ["pre.books"], 2], ["ward.out", "clockwork", 60.0, 60.0, ["hoist.low"], 2], ["ward.out", "relic_seals", 30.0, 30.0, ["hoist.low"], 2], ["ward.out", "mini_procrastinator", 8.0, 8.0, ["hoist.low"], 2], ["ward.out", "chronicles", 60.0, 60.0, ["hoist.low"], 2],
	["ward.out", "dried_fruit", 220.0, 220.0, ["tit.fruit"], 2], ["sta.new", "chronicles", 480.0, 480.0, ["cat.scrolls"], 2],
	# the market's stall
	["ward.stall", "tea_bricks", 20.0, 40.0, ["ward.in", "tit.tea"], 2], ["ward.stall", "dried_fruit", 25.0, 60.0, ["tit.fruit"], 2], ["ward.stall", "salt", 30.0, 60.0, ["ward.in", "tit.salt"], 2], ["ward.stall", "yak_wool", 15.0, 40.0, ["tit.wool"], 2], ["ward.stall", "butter", 10.0, 25.0, ["tit.butter"], 2],
	["ward.stall", "sutras", 8.0, 20.0, ["pre.books"], 2], ["ward.stall", "incense", 3.0, 8.0, ["ward.in", "tit.incense"], 2],
	# the treasury lays by for the season's Fealty (the attendants carry: nobody else goes in)
	["chr.paper", "bark_paper", 408.0, 425.0, ["run.in"], 2], ["chr.books", "sutras", 42.0, 51.0, ["run.in"], 2], ["run.in", "sutras", 14.0, 20.0, ["hoist"], 2], ["chr.silk", "silk", 82.0, 88.0, ["run.in"], 2], ["run.in", "silk", 6.0, 12.0, ["hoist"], 2], ["chr.lenses", "lenses", 6.6, 9.0, ["res.lenses"], 2],
	["chr.saffron", "saffron", 4.4, 5.6, ["ward.in"], 2], ["ward.out", "silk", 12.0, 12.0, ["tit.silk"], 2],
]
## what the Sultan has given is drunk in the house, a load at a time, when an attendant is going that way: nothing else waits for it
const GIVEN := [["chr.tea", "kit.tea", "tea_bricks", 9.0], ["chr.salt", "kit.salt", "salt", 9.0]]
## the barn's side of the hoist: from where each good is brought to its foot
const FOOT := {"barley": ["fro.barley", "tit.bin"], "fuelwood": ["tit.wood", "ward.wood"], "butter": ["fro.butter", "tit.butter"], "tea_bricks": ["tit.tea"], "salt": ["tit.salt"], "vegetables": ["fro.greens", "tit.greens", "ward.clamp"], "lamp_oil": ["tit.oil"], "yak_wool": ["fro.cloth", "tit.wool"],
	"incense": ["tit.incense"], "bark_paper": ["fro.paper", "tit.paper"], "pine_ink": ["tit.wares"], "brass": ["tit.wares"], "steel": ["tit.wares"], "reagents": ["tit.wares"], "glass": ["tit.wares"], "sutras": ["pre.books"], "silk": ["tit.silk"]}
const WARES := ["pine_ink", "brass", "steel", "reagents", "glass", "cloth"]      # ... from the south, on one shelf
const DOWN := ["clockwork", "relic_seals", "mini_procrastinator", "chronicles", "cloth"]      # these go down with the hoist, everything else up

# ------------------------------------------------------------------ what is made
## who (place and work), how many of them at most, minutes of one pair of hands a kilogram (krator/sim/registry.json's, where it has them), what goes in to a kilogram,
## what comes out and where to. The numbers of hands are what the house can sell or eat: the rest of a workshop mends what the house has
const TEA_IN := {"butter": 0.03, "tea_bricks": 0.012, "salt": 0.008, "fuelwood": 0.1}
const TSAMPA_IN := {"barley": 1.1111, "fuelwood": 0.2}
const WORKS := {
	"the kettles": {"at": ["cook|cook"], "most": 12, "min": 3.0, "in": TEA_IN, "out": "butter_tea", "to": "kit", "from": "kitchen"},
	"the quern": {"at": ["bake|cook", "cook|cook"], "most": 14, "min": 9.0, "in": TSAMPA_IN, "out": "tsampa", "to": "kit", "from": "kitchen"},
	"the coppers": {"at": ["coppers|cook"], "most": 8, "min": 3.0, "in": TEA_IN, "out": "butter_tea", "to": "ass", "from": "assembly"},
	"the works' hearth": {"at": ["han.cook|cook"], "most": 3, "min": 3.0, "in": TEA_IN, "out": "butter_tea", "to": "han", "from": "hands"},
	"the works' quern": {"at": ["han.cook|cook"], "most": 3, "min": 9.0, "in": TSAMPA_IN, "out": "tsampa", "to": "han", "from": "hands"},
	"the ward's hearths": {"at": ["ward.hall.h|cook"], "most": 8, "min": 3.0, "in": TEA_IN, "out": "butter_tea", "to": "ward", "from": "ward"},
	"the ward's quern": {"at": ["ward.hall.h|cook"], "most": 8, "min": 9.0, "in": TSAMPA_IN, "out": "tsampa", "to": "ward", "from": "ward"},
	"the press": {"at": ["press|print", "hang|print"], "most": 30, "min": 470.0, "in": {"bark_paper": 1.05, "pine_ink": 0.03, "cloth": 0.1}, "out": "sutras", "to": "pre.books", "from": "press"},
	"the scribes": {"at": ["read|copy"], "most": 24, "min": 4800.0, "in": {"bark_paper": 1.05, "pine_ink": 0.03}, "out": "chronicles", "to": "cat.scrolls", "from": "catalogue"},
	"the looms": {"at": ["looms|mend"], "most": 8, "min": 1460.0, "in": {"yak_wool": 1.1}, "out": "cloth", "to": "run.cloth", "from": "run"},
	"the clocks": {"at": ["mend|repair"], "most": 2, "min": 3000.0, "in": {"brass": 0.95, "lenses": 0.12, "steel": 0.05}, "out": "clockwork", "to": "res.clockwork", "from": "restore"},
	"the seals": {"at": ["seals|forge", "kiln|forge"], "most": 1, "min": 900.0, "in": {"brass": 1.02, "incense": 0.2}, "out": "relic_seals", "to": "res.relicseals", "from": "restore"},
	"the small Procrastinators": {"at": ["mend|repair"], "most": 1, "min": 12000.0, "in": {"clockwork": 0.8, "reagents": 0.4, "relic_seals": 0.05}, "out": "mini_procrastinator", "to": "res.minis", "from": "restore"},
	"the lenses": {"at": ["grind|grind", "great|grind"], "most": 1, "min": 4800.0, "in": {"glass": 2.0}, "out": "lenses", "to": "res.lenses", "from": "restore"},
	"the wood": {"at": ["ward.orchard|garden"], "most": 6, "min": 3.6, "in": {}, "out": "fuelwood", "to": "ward.wood", "from": "ward"},
	"the greens": {"at": ["ward.orchard|garden", "pears|garden"], "most": 18, "min": 12.0, "in": {}, "out": "vegetables", "to": "ward.clamp", "from": "ward"},
	"the drying racks": {"at": ["ward.orchard|garden"], "most": 6, "min": 40.0, "in": {}, "out": "dried_fruit", "to": "ward.fruit", "from": "ward"},
}
## by the season (spring, summer, autumn, winter): kilograms a day of greens out of the beds, of fruit off the racks
const GREENS := [85.0, 180.0, 205.0, 15.0]
const FRUIT := [0.0, 6.0, 26.0, 0.0]
const HARVEST := 3500.0            # ... and a week of the house's own barley, in the first four weeks of autumn: it comes up on the hamlets' carts, which pass the fields

# ------------------------------------------------------------------ the road
## the twelve that bring barley: their sacks of this Manḍē (tit.book, 96 in spring), and who brings what the herds and the paper makers send; by season as many
const SACKS := {"serpo": 11, "jang": 9, "shingkha": 9, "dongkar": 9, "shar": 8, "lho": 8, "ngonpo": 8, "chumig": 8, "nub": 7, "nyima": 7, "tsomo": 6, "ribo": 6}
const SEASON := [1.0, 0.625, 1.8334, 0.8334]
const WITH := {"jang": {"butter": 150.0, "yak_wool": 22.0}, "nub": {"butter": 140.0, "yak_wool": 20.0}, "ribo": {"bark_paper": 230.0, "silk": 6.2}}
const BACK := {"salt": 275.0, "tea_bricks": 80.0, "lamp_oil": 60.0}      # up the road again, over the twelve
## the caravan to Qiblai: every fourth Sa'arḍē one goes, and one that went seven weeks ago is home
const SELLS := {"sutras": 760.0, "chronicles": 22.0, "relic_seals": 11.0, "clockwork": 9.0, "mini_procrastinator": 1.0, "dried_fruit": 120.0, "silk": 12.0}
const BUYS := {"salt": 1390.0, "tea_bricks": 690.0, "lamp_oil": 860.0, "pine_ink": 30.0, "incense": 34.0, "cloth": 40.0, "steel": 12.0, "brass": 26.0, "reagents": 6.0, "glass": 7.0, "saffron": 1.4}
## the season's Gifts, both on the scales on Sa'arḍē (PLAN.md 7)
const FEALTY := {"sutras": 40.0, "bark_paper": 400.0, "silk": 80.0, "saffron": 4.0, "lenses": 6.0}
const ESTEEM := {"gold": 6.0, "silk": 40.0, "tea_bricks": 300.0, "salt": 40.0}
const FEALTY_FROM := {"sutras": "chr.books", "bark_paper": "chr.paper", "silk": "chr.silk", "saffron": "chr.saffron", "lenses": "chr.lenses"}
const ESTEEM_TO := {"gold": "chr.gold", "silk": "chr.silk", "tea_bricks": "chr.tea", "salt": "chr.salt"}

# ------------------------------------------------------------------ money
const TREASURY := "treasury:longsong"
const TILL := "till:longsong_market"
const HAMLETS_PURSE := "purse:hamlets"
const WAGE := 0.12                 # a day, with bed and three bowls (the old town's cap was 0.35 without them)
const PAID := ["servant", "artisan", "warden"]
const OFFERING := 0.2              # what a pilgrim leaves in the Lamp Hall on a day
const DONOR := 40.0
const SHOP_MARKUP := 1.2
const SHOP_BUYS := {"yak_wool": 0.7, "salt": 0.7, "incense": 0.7, "tea_bricks": 0.7, "butter": 0.7, "bark_paper": 0.7}
const PURSE := 20.0                # what is in the purse of whoever comes up the road with the first carts
## what a good is called on the stall's list and in a bag
const NAMES := {"barley": "Barley", "tsampa": "Tsampa", "butter": "Butter", "butter_tea": "Butter tea", "tea_bricks": "Brick tea", "salt": "Salt", "vegetables": "Roots and greens", "dried_fruit": "Dried pears", "fuelwood": "Firewood", "lamp_oil": "Lamp oil", "incense": "Juniper and incense",
	"yak_wool": "Yak wool", "cloth": "Woollen cloth", "silk": "Silk", "bark_paper": "Bark paper", "pine_ink": "Pine ink", "sutras": "Printed books", "chronicles": "Chronicles, copied by hand", "relic_seals": "Relic seals", "clockwork": "Clockwork", "mini_procrastinator": "A small Procrastinator",
	"brass": "Brass", "steel": "Steel", "glass": "Glass", "lenses": "Lenses", "reagents": "Reagents", "saffron": "Saffron", "gold": "Gold leaf"}

var S: Node3D
var P: RefCounted
var W: RefCounted
var people: Array = []
var stores := {}                   # id -> {id, room, zone, good, stock, cap_kg, cap_m3, at, by, node, ward, open, near}
var by_room := {}                  # "room|good" -> ids
var by_zone := {}                  # "zone|good" -> ids
var hall_of := {}                  # where one sits -> the hall it eats out of
var halls := {}                    # hall -> {good: ids}
var book: Dictionary = KTownCarry.book()
var ledger := {}                   # good -> {opening, made, imported, exported, consumed, spoiled, stolen}
var hand := {}                     # i -> what they carry {good: kg}
var bag := {}                      # i -> the bowl they took along [tsampa, tea]
var hoist := {"load": {}, "top": false, "until": 0, "going": 0}
var carts: Array = []              # a Manḍē's: {n, id (their store), hamlet, brings, back, state (home comes waits stands put goes gone), who leads, path, from, slot}
var line: Array = []               # the carts before the scales' door, by their n, the first first
var caravans: Array = []           # the two of them: {n, load, state}
var need := {}                     # day -> hall -> kilograms by half hours, three goods after one another
var hands := {}                    # "place|work" -> how many are at it
var km: RefCounted
var shop := {}
var sums := {}                     # today: {"tithe": kg, "eaten": kg, "bowls": n, ...}
var days: Array = []               # the days gone by, one Dictionary each
var gifts_log: Array = []          # [day, "in" or "out", good, kg]
var dry: Array = []                # whoever had no tea to it: [minute, hall, calling, place]
var hungry: Array = []             # whoever sat down to nothing: [minute, hall, calling, place, tsampa and tea there]
var metrics := {"loads": 0, "kg": 0.0, "hungry": 0, "over": 0.0, "dropped": 0, "waited": 0}

var _m := 0
var _draw := {}                    # hall -> [tsampa, tea, greens] eaten in this minute
var _left := {}                    # hall -> what is left of each, as the minute began and was eaten from
var _ups := {}                     # good -> how much of it the top of the house still asks for
var _scan := -1                    # whom one is at of those whose day after tomorrow is looked through
var _scan_day := 0
var _whole := {}                   # the days of `need` that everybody has been asked about
var _open := false
var _first := true
var _done := {}                    # what has been booked and may not be booked twice, whoever reckons it: "cart|day|n", "in|day|n", "wages|day" ... -> true


# ================================================================================================================ beginning
func setup(sim: Node3D) -> void:
	S = sim
	P = sim.get("P")
	W = sim.get("W")
	people = sim.get("citizens")
	for q: Dictionary in P.get("stores"):
		_store(q)
	var places: Dictionary = P.get("places")
	for h: String in HALL_ZONES:
		halls[h] = {}
		for g: String in FOOD:
			var ids: Array = []
			for r: String in HALL_ZONES[h]:
				ids.append_array(by_room.get("%s|%s" % [r, g], []))
			halls[h][g] = ids
	var names: Dictionary = P.get("HALLS")
	for h: String in names:
		var q: Dictionary = names[h]
		if q.has("out"):
			hall_of[q["out"]] = "ward"
		else:
			for k: String in q["seats"]:
				hall_of[k] = h
	for k: String in places:
		if not hall_of.has(k) and bool(places[k]["hid"]):
			hall_of[k] = "ward"
	for n in SACKS.size():
		stores["cart:%d" % n] = {"id": "cart:%d" % n, "room": "fro.foot", "zone": "road", "kind": "cart", "good": "", "stock": {}, "cap_kg": CART_KG, "cap_m3": 2.6, "at": Vector3(73, 0, 2), "by": Vector3(73, 0, 2), "node": stores["tit.floor"]["node"], "ward": false,
			"open": 63, "n": 1, "full": CART_KG, "pretended": false, "min": 0.0}
	for n in 2:
		caravans.append({"n": n, "load": {}, "state": "away", "coin": "caravan:%d" % n})
	for c: Dictionary in people:
		c["cap"] = CARRY
	_money()


func _store(q: Dictionary) -> void:
	var g: String = q["good"]
	var d := float(KG_M3.get(g, 500.0))
	var m3 := maxf(float(q["m3"]), float(q["kg"]) / d) * 1.0001
	var ward: bool = q["zone"] == "ward"
	var open := 0
	for cls in 6:
		if P.call("gets_to", cls, int(q["node"])):
			open |= 1 << cls
	var s := {"id": q["id"], "room": q["room"], "zone": q["zone"], "kind": q["kind"], "good": g, "stock": {}, "cap_m3": m3, "cap_kg": m3 * d if g != "" else float(q["kg"]), "at": q["at"], "by": q["by"], "node": q["node"], "ward": ward, "open": open,
		"n": q["n"], "full": float(q["kg"]), "pretended": q["pretended"], "min": float(q.get("min", 0.0))}
	if g == "":
		s["cap_m3"] = float(q["m3"])
	stores[q["id"]] = s
	for k: Array in [[by_room, q["room"]], [by_zone, q["zone"]]]:
		var key := "%s|%s" % [k[1], g]
		if not (k[0] as Dictionary).has(key):
			(k[0] as Dictionary)[key] = []
		((k[0] as Dictionary)[key] as Array).append(q["id"])


# ================================================================================================================ stock
func _stock(id: String, g: String) -> float:
	return float((stores[id]["stock"] as Dictionary).get(g, 0.0))


## what is there and has been promised to nobody
func _spare(id: String, g: String) -> float:
	return _stock(id, g) - KTownCarry.promised_from(book, id, g)


func _room(id: String, g: String) -> float:
	if id != "kit.hoist" and id != "hoist.low":
		return KTownStore.room_for(stores[id], g, KG_M3) - KTownCarry.coming_into(book, id, g)
	var more: Dictionary = (hoist["load"] as Dictionary).duplicate() if int(hoist["going"]) != 0 and (id == "kit.hoist") == (int(hoist["going"]) > 0) else {}
	for w: Dictionary in KTownCarry.wants(book):
		if w["to"] == id:
			more[w["g"]] = float(more.get(w["g"], 0.0)) + float(w["kg"])
	return KTownStore.room_for(_with(stores[id], more), g, KG_M3)


## a store as it will be when that has come as well
static func _with(s: Dictionary, more: Dictionary) -> Dictionary:
	var out := s.duplicate()
	var st: Dictionary = (s["stock"] as Dictionary).duplicate()
	for g: String in more:
		st[g] = float(st.get(g, 0.0)) + float(more[g])
	out["stock"] = st
	return out


func _put(id: String, g: String, kg: float) -> float:
	return KTownStore.put(stores[id], g, kg, KG_M3)


func _take(id: String, g: String, kg: float) -> float:
	return KTownStore.take(stores[id], g, kg)


func _sum(ids: Array, g: String) -> float:
	var q := 0.0
	for id: String in ids:
		q += _stock(id, g)
	return q


## out of several at once: the six arks of the Table go down together
func _take_even(ids: Array, g: String, kg: float) -> float:
	var all := _sum(ids, g)
	if ids.size() < 2 or all <= kg:
		return _take_from(ids, g, kg)
	var got := 0.0
	for id: String in ids:
		got += _take(id, g, minf(kg - got, kg * _stock(id, g) / all))
	return got + (_take_from(ids, g, kg - got) if kg - got > 1e-9 else 0.0)


func _take_from(ids: Array, g: String, kg: float) -> float:
	var got := 0.0
	for id: String in ids:
		if kg - got <= 1e-9:
			break
		got += _take(id, g, kg - got)
	return got


func _put_among(ids: Array, g: String, kg: float) -> float:
	var got := 0.0
	for id: String in ids:
		if kg - got <= 1e-9:
			break
		got += _put(id, g, kg - got)
	return got


func _book(col: String, g: String, kg: float) -> void:
	if kg <= 0.0:
		return
	KTownBooks.ledger_book(ledger, col, g, kg)
	var k := col + "|" + g
	sums[k] = float(sums.get(k, 0.0)) + kg


## everything the house has, wherever it is just now
func holdings() -> Dictionary:
	var out := {}
	for id: String in stores:
		_add(out, stores[id]["stock"])
	for i: int in hand:
		_add(out, hand[i])
	for i: int in bag:
		_add(out, bag[i])
	_add(out, hoist["load"])
	for q: Dictionary in caravans:
		_add(out, q["load"])
	return out


static func _add(out: Dictionary, st: Dictionary) -> void:
	for g: String in st:
		if float(st[g]) != 0.0:
			out[g] = float(out.get(g, 0.0)) + float(st[g])


func ledger_report() -> Dictionary:
	var h := holdings()
	var goods := {}
	for g: String in h:
		goods[g] = true
	for g: String in ledger:
		goods[g] = true
	return KTownBooks.ledger_residuals(goods.keys(), KTownBooks.by_good(ledger), h)


# ================================================================================================================ bowls
## Tarsḍē is cold: after the Opening there is water, and a little more in the bowl. The sick, the wheel, the watch and the radio drink what was put by in a jar with a coat on
static func bowl(b: Array) -> Vector3:
	var key: String = b[KEY]
	var cold: bool = posmod(floori(int(b[AT]) / float(DAY)), 7) == 3 and not (key in WARM)
	if int(b[HOW]) & Week.PACKED:
		return BOWL_BAG if not cold else Vector3(BOWL_BAG.x * 1.15, 0.0, 0.0)
	if key in ["cushion", "cushion.n", "cushion.g", "bench.e"]:
		return BOWL_OPEN
	if cold:
		var q := _bowl(b, key)
		return Vector3(q.x * 1.15, 0.0, q.z)
	return _bowl(b, key)

const WARM := ["sickbed", "heal", "radio", "wheel", "kee.warden", "kee.eat", "cushion", "cushion.n", "cushion.g", "bench.e"]

static func _bowl(b: Array, key: String) -> Vector3:
	if key == "sickbed":
		return BOWL_SICK
	if str(b[WHY]).begins_with("a bowl between"):
		return BOWL_BETWEEN
	var h := posmod(int(b[AT]), DAY)
	if h >= 660 and h < 900:
		return BOWL_NOON
	return BOWL_EVENING


## who eats standing at the hearth fills the bowl there, and needs neither bag nor flask
const AT_HAND := {"cook": "kit", "bake": "kit"}

## somebody sits down to a bowl: is there one? (ls_sim_layer.gd counts the meal only then)
func eats(c: Dictionary, b: Array) -> bool:
	var i: int = c["i"]
	var q := bowl(b)
	if int(b[HOW]) & Week.PACKED and not AT_HAND.has(b[KEY]):
		var x := _out_of_the_bag(i, "tsampa", q.x)
		if x > 0.05:
			_bowls(Vector3(x, _out_of_the_bag(i, "butter_tea", q.y), 0.0))
			return true
		if str(c["role"]) == "carter":      # (bread of their own: it was never the house's)
			return true
		q = Vector3(BOWL_BETWEEN.x, 0.0 if q.y == 0.0 else BOWL_BETWEEN.y, 0.0)
	var h: String = hall_of.get(b[KEY], AT_HAND.get(b[KEY], ""))
	if h == "" and b[KEY] in ["wheel", "packs", "kee.warden", "glass.sit"]:
		h = "kee"
	if h == "":      # (nothing in the bag, and no hall where they stand)
		return _hungry(c, b, "no bag", 0.0, 0.0)
	if not _left.has(h):
		_left[h] = [_sum(halls[h]["tsampa"], "tsampa"), _sum(halls[h]["butter_tea"], "butter_tea"), _sum(halls[h]["vegetables"], "vegetables")]
	var l: Array = _left[h]
	if float(l[0]) < q.x * 0.9:
		return _hungry(c, b, h, l[0], l[1])
	if q.y > 0.0 and float(l[1]) < q.y * 0.5:      # (nothing in the pot: tsampa, and water from the spout)
		_dry(c, b, h)
	var d: Array = _draw.get(h, [0.0, 0.0, 0.0])
	for k in 3:
		var x := minf(q[k], maxf(0.0, float(l[k])))
		l[k] = float(l[k]) - x
		d[k] = float(d[k]) + x
	_draw[h] = d
	_bowls(q)
	_take_along(c, l, h)
	return true


func _hungry(c: Dictionary, b: Array, h: String, tsampa: float, tea: float) -> bool:
	metrics["hungry"] = int(metrics["hungry"]) + 1
	sums["hungry|" + h] = int(sums.get("hungry|" + h, 0)) + 1
	if hungry.size() < 900:
		hungry.append([_m, h, c["calling"], b[KEY], tsampa, tea])
	return false


func _dry(c: Dictionary, b: Array, h: String) -> void:
	metrics["dry"] = int(metrics.get("dry", 0)) + 1
	sums["dry|" + h] = int(sums.get("dry|" + h, 0)) + 1
	if dry.size() < 900:
		dry.append([_m, h, c["calling"], b[KEY]])


func _bowls(q: Vector3) -> void:
	sums["bowls"] = int(sums.get("bowls", 0)) + 1
	sums["eaten"] = float(sums.get("eaten", 0.0)) + q.x


## whoever will not be near a table at the next hour of eating fills a bag and a flask now; and nobody of the house goes about without a bowl's worth of tsampa in the fold of the robe
const RESERVE := 0.12

func _take_along(c: Dictionary, l: Array, h: String) -> void:
	if str(c["role"]) == "carter":
		return
	var i := int(c["i"])
	var has: Dictionary = bag.get(i, {})
	var q := _next_bowls(c)
	var ts := q.x
	var tea := minf(q.y - float(has.get("butter_tea", 0.0)), float(l[1])) if q.y > 0.0 else 0.0
	if not bool(c["guest"]) and not (h in ["sil", "abb", "ask", "sick"]) and float(l[0]) > 25.0 and (h != "ass" or float(has.get("tsampa", 0.0)) < 0.08):
		ts += RESERVE
	ts = minf(ts - float(has.get("tsampa", 0.0)), float(l[0]))
	if ts > 0.01:
		var got := _take_from(_nearest(halls[h]["tsampa"], c["mv_at"]), "tsampa", ts)
		l[0] = float(l[0]) - got
		has["tsampa"] = float(has.get("tsampa", 0.0)) + got
	if tea > 0.01:
		var got := _take_from(_nearest(halls[h]["butter_tea"], c["mv_at"]), "butter_tea", tea)
		l[1] = float(l[1]) - got
		has["butter_tea"] = float(has.get("butter_tea", 0.0)) + got
	if not has.is_empty():
		bag[i] = has


## what one eats out of the bag before one sits in a hall again: today, or as the first thing tomorrow (tsampa, tea)
func _next_bowls(c: Dictionary) -> Vector2:
	var out := Vector2.ZERO
	var L: Array = c["L"]
	for k in range(int(c["bi"]) + 1, L.size()):
		var b: Array = L[k]
		if int(b[HOW]) & Week.EATS:
			if not (int(b[HOW]) & Week.PACKED) or AT_HAND.has(b[KEY]):
				return out
			var q := bowl(b)
			out = Vector2(out.x + q.x, minf(out.y + q.y, 0.5))      # (a flask holds half a litre)
	for b: Array in W.call("blocks", c["i"], int(c["day"]) + 1):
		if int(b[HOW]) & Week.EATS:
			if not (int(b[HOW]) & Week.PACKED) or AT_HAND.has(b[KEY]):
				return out
			var q := bowl(b)
			out = Vector2(out.x + q.x, minf(out.y + q.y, 0.5))
	return out


## the pots of a hall, the nearest first
func _nearest(ids: Array, p: Vector3) -> Array:
	if ids.size() < 2:
		return ids
	var out := ids.duplicate()
	out.sort_custom(func(a: String, b: String) -> bool: return (stores[a]["at"] as Vector3).distance_squared_to(p) < (stores[b]["at"] as Vector3).distance_squared_to(p))
	return out


## is there a bowl's worth of tsampa in the fold of one's robe? (ls_sim_layer.gd: whoever has been up too long)
func has_bag(i: int) -> bool:
	return float((bag.get(i, {}) as Dictionary).get("tsampa", 0.0)) > 0.08


func _out_of_the_bag(i: int, g: String, kg: float) -> float:
	var has: Dictionary = bag.get(i, {})
	var q := minf(kg, float(has.get(g, 0.0)))
	if q <= 0.0:
		return 0.0
	has[g] = float(has[g]) - q
	if float(has[g]) < 1e-6:
		q += float(has[g])
		has.erase(g)
	if has.is_empty():
		bag.erase(i)
	_book("consumed", g, q)
	return q


## after a skip, and when the game begins: whoever eats out of a bag next has filled it where they ate last
func _pack_up() -> void:
	for c: Dictionary in people:
		if not c["L"] is Array or str(c["role"]) == "carter" or bool(c.get("away", false)):
			continue
		var L: Array = c["L"]
		var last := ""
		for k in L.size():
			var b: Array = L[k]
			if not (int(b[HOW]) & Week.EATS):
				continue
			if k <= int(c["bi"]) and not (int(b[HOW]) & Week.PACKED):
				last = hall_of.get(b[KEY], last)
		var h := last if last != "" and last != "ass" else ("ward" if bool((P.get("places") as Dictionary).get(c["home"], {}).get("hid", false)) else "tab")
		_take_along(c, [_sum(halls[h]["tsampa"], "tsampa"), _sum(halls[h]["butter_tea"], "butter_tea"), 0.0], h)


func _settle_bowls() -> void:
	for h: String in _draw:
		for k in 3:
			var g: String = FOOD[k]
			_book("consumed", g, _take_even(halls[h][g], g, float(_draw[h][k])))
	_draw.clear()
	_left.clear()


## who will eat where on a day, by half hours
func _foresee(i: int, d: int) -> void:
	if not need.has(d):
		need[d] = {}
	var N: Dictionary = need[d]
	var last := ""
	for b: Array in W.call("blocks", i, d):
		if not (int(b[HOW]) & Week.EATS):
			continue
		var q := bowl(b)
		var h: String = hall_of.get(b[KEY], "")
		if int(b[HOW]) & Week.PACKED:
			if str(people[i]["role"]) == "carter":
				continue
			h = AT_HAND.get(b[KEY], last if last != "" else "kit")
		if h == "":
			continue
		last = h
		if h == "ass" and int(b[HOW]) & Week.PACKED:      # (the flask is filled at the coppers; the bag at the next table)
			q.x = 0.0
		var m := int(b[AT]) - d * DAY
		var row: PackedFloat32Array = N.get(h, PackedFloat32Array())
		if row.is_empty():
			row.resize(144)
		var s := clampi(m / 30, 0, 47)
		row[s] += q.x
		row[48 + s] += q.y
		row[96 + s] += q.z
		N[h] = row


func _foresee_all(d: int) -> void:
	need[d] = {}
	for i in people.size():
		_foresee(i, d)
	_whole[d] = true


## kilograms of a good (0 tsampa, 1 tea, 2 greens) a hall will need between two minutes
func wanted(h: String, k: int, from: int, to: int) -> float:
	var q := 0.0
	var s := floori(from / 30.0)
	while s * 30 < to:
		var d := floori(s / 48.0)
		var N: Dictionary = need.get(d, {})
		if N.has(h):
			q += (N[h] as PackedFloat32Array)[48 * k + s - d * 48]
		s += 1
	return q


## until when a hall is filled: tea for the next sitting, tsampa until tomorrow noon, and before the Great Stillness for all of it and the morning after
func _until(h: String, k: int) -> int:
	var d := floori(_m / float(DAY))
	var wd := posmod(d, 7)
	var now := _m - d * DAY
	if h == "kee":                 # (once a day somebody goes down with it, and on Tarsḍē nobody)
		return (d + 2) * DAY + 1080 if wd == 2 else (d + 1) * DAY + 1200
	if wd == 2 and now > 780:      # (no fire is lit tomorrow, and nobody carries)
		return (d + 2) * DAY + (400 if k == 1 else 780)
	if wd == 2 and k == 0 and h == "ward" or wd == 1 and k == 0 and h == "ward" and now > 780:      # (their querns are small)
		return (3 - wd + d) * DAY + 1300
	if k != 1:                     # (to the far rooms of the Red Palace, the Asking, the Infirmary and the guests nobody goes for a handful)
		return (d + (3 if k == 0 and h in ["sil", "abb", "ask", "sick"] else 1)) * DAY + 780
	if h in OWN_FIRE:              # (in the evening enough for the watch, and for those who are up before the cooks are)
		return (d + 1) * DAY + 440 if now > 960 else _m + 300
	if h == "tab":
		return d * DAY + 900 if now < 860 else (d * DAY + 1200 if now < 1110 else (d + 1) * DAY + 480)
	return d * DAY + 1200 if now < 940 else (d + 1) * DAY + 780      # (a load of tea to the far halls is an hour's way: twice a day)


# ================================================================================================================ what is wanted, and by whom it is brought
## asks for what a store lacks, a load at a time, of the first store that has some; -> what nobody has (a store at the hoist's head: `_ups`)
func _order(to: String, g: String, upto: float, sources: Array, prio: int) -> void:
	var lack := minf(upto - _stock(to, g) - KTownCarry.coming_into(book, to, g), _room(to, g))
	var least := minf(8.0, upto * 0.25)
	var guard := 0
	while lack >= least and guard < 24:
		guard += 1
		var src := ""
		var have := 0.0
		for s: String in sources:
			var id := "kit.hoist" if s == "hoist" else s
			if not stores.has(id):
				continue
			var q := _spare(id, g)
			if s == "hoist" and q < minf(least, 1.0):
				_ups[g] = float(_ups.get(g, 0.0)) + lack
				continue
			if q >= minf(least, 2.0):
				src = id
				have = q
				break
		if src == "":
			return
		var most := SACK if g == "barley" and (src in ["tit.floor", "fro.barley"] or src.begins_with("cart:")) else CARRY
		var kg := minf(minf(lack, most), have)
		if KTownCarry.want(book, src, to, g, kg, {"prio": prio, "min_kg": 0.01}).is_empty():
			return
		lack -= kg


## all there is of something somewhere goes somewhere else, to the last of it
func _all_of(from: String, g: String, to: String, prio: int) -> void:
	var q := minf(_spare(from, g), _room(to, g))
	var most := SACK if g == "barley" and (from == "tit.floor" or from.begins_with("cart:")) else CARRY
	var guard := 0
	while q > 0.02 and guard < 30:
		guard += 1
		var kg := minf(q, most)
		if KTownCarry.want(book, from, to, g, kg, {"prio": prio, "min_kg": 0.01}).is_empty():
			return
		q -= kg


## a few rows a minute, everything in five
func _orders(m: int) -> void:
	var k := posmod(m, 5)
	if k == 0:
		_foot()
	for r in range(k, LEVELS.size(), 5):
		var q: Array = LEVELS[r]
		if not stores.has(q[0]):
			continue
		if q[1] == "":
			for from: String in q[4]:
				for g: String in WARES:
					if _spare(from, g) > 0.5:
						_order(q[0], g, _stock(q[0], g) + KTownCarry.coming_into(book, q[0], g) + _spare(from, g), [from], q[5])
			continue
		var least: float = q[2]
		if int(q[5]) < 2 and posmod(floori(m / float(DAY)), 7) == 2 and posmod(m, DAY) > 560:      # (tomorrow nobody carries)
			least = maxf(least, float(q[3]) * 0.82)
		if q[0] == "kit.hoist" and _stock("hoist.low", q[1]) > 0.3:      # (what was sent down before lies there yet: nothing more of it until it is fetched)
			continue
		if _stock(q[0], q[1]) + KTownCarry.coming_into(book, q[0], q[1]) < least:
			_order(q[0], q[1], q[3], q[4], q[5])
	if k == 1:
		_clear_the_landings()
	var n := 0
	for h: String in halls:
		if posmod(n, 5) == k and not (h in OWN_FIRE):
			_order_hall(h)
		n += 1
	if k == 4:
		for q: Array in GIVEN:
			if stores.has(q[0]) and stores.has(q[1]) and _spare(q[0], q[2]) > 1.0 and KTownCarry.promised_from(book, q[0], q[2]) <= 0.0 and _room(q[1], q[2]) > 1.0:
				_order(q[1], q[2], _stock(q[1], q[2]) + KTownCarry.coming_into(book, q[1], q[2]) + float(q[3]), [q[0]], 2)
	if k == 3:      # (the coppers' tsampa for the Opening, from the evening before)
		_order_food("ass", 0, minf(236.0, wanted("ass", 0, m, m + (2700 if posmod(m / DAY, 7) == 2 and posmod(m, DAY) > 400 else 1800)) + (36.0 if posmod(m / DAY, 7) == 2 else 18.0)), 1)      # (and for the folds of the robes)


## what stands at either end of the hoist for somebody up there or down there is fetched to the last of it, whether it is wanted yet or not. (A store asks again only when it
## is low: the first load of what has come for it would stop it asking, and the ends of everything would fill the landing until nothing more can be set down)
func _clear_the_landings() -> void:
	for q: Array in LEVELS:
		var from := "kit.hoist" if "hoist" in (q[4] as Array) else ("hoist.low" if "hoist.low" in (q[4] as Array) else "")
		if from == "" or q[1] == "" or not stores.has(q[0]):
			continue
		if _spare(from, q[1]) > 0.3 and _room(q[0], q[1]) > 0.3:
			_all_of(from, q[1], q[0], q[5])


func _order_hall(h: String) -> void:
	for g in 3:
		var ids: Array = halls[h][FOOD[g]]
		if ids.is_empty():
			continue
		var q := wanted(h, g, _m, _until(h, g))
		if g == 1 and _brim():      # (a sixth of it goes stale in a night)
			q *= 1.28
		if q > 0.05:
			_order_food(h, g, q * 1.06 + (6.0 if q > 30.0 else 1.5), 0 if _sum(ids, FOOD[g]) < wanted(h, g, _m, _soon(100)) else 1)


## is it the day before the Great Stillness, when for a day and a half all has to be there that will be eaten?
func _brim() -> bool:
	return posmod(floori(_m / float(DAY)), 7) == 2 and posmod(_m, DAY) > 700


## so many minutes on; from four in the afternoon until half past eight tomorrow
func _soon(minutes: int) -> int:
	var h := posmod(_m, DAY)
	return _m + minutes if h < 960 else _m - h + DAY + 510


func _order_food(h: String, g: int, upto: float, prio: int) -> void:
	var ids: Array = halls[h][FOOD[g]]
	var good: String = FOOD[g]
	var have := 0.0
	for id: String in ids:
		have += _stock(id, good) + KTownCarry.coming_into(book, id, good)
	var from: Array = [["kit.flour", "kit.jar"], ["kit.kettle", "kit.churns"], ["kit.larder", "kit.roots"]][g]
	var keep: float = [25.0, 18.0, 0.0][g]      # (whoever cooks eats too)
	var guard := 0
	# (nobody is sent across the house with a cupful, unless it is wanted soon; and what is wanted before the porters are up is wanted in the afternoon)
	var least := minf(12.0, upto * 0.5) if have >= wanted(h, g, _m, _soon(190)) and not _brim() else minf(4.0, upto * 0.3)
	while upto - have >= least and guard < 12:
		guard += 1
		var to := ""
		var room := 0.5
		for id: String in ids:
			var r := _room(id, good)
			if r > room:
				room = r
				to = id
		if to == "":
			return
		var src := ""
		var best := 1.5
		for id: String in from:
			if not stores.has(id):
				continue
			var s := _spare(id, good) - (keep if id == from[0] else 0.0)
			if s > best:
				best = s
				src = id
		if src == "":
			return
		var kg := minf(minf(minf(upto - have, CARRY), best), room)
		if KTownCarry.want(book, src, to, good, kg, {"prio": prio, "min_kg": 0.01}).is_empty():
			return
		have += kg


## at the foot of the hoist: what the top still asks for, less what is on its way there; and what has come up the road and stands by the scales goes to its place
func _foot() -> void:
	for g: String in _ups:
		var way := float((hoist["load"] as Dictionary).get(g, 0.0)) + _spare("kit.hoist", g)
		_order("hoist.low", g, minf(float(_ups[g]) - way, 160.0 if g in ["barley", "fuelwood"] else 90.0), FOOT.get(g, []), 1)
	_ups.clear()
	for g: String in (stores["tit.floor"]["stock"] as Dictionary):
		for to: String in TITHE_TO.get(g, []):
			if _room(to, g) > 8.0:
				_all_of("tit.floor", g, to, 1)

## where what has been weighed goes: the yard's own piles first, which are used first
const TITHE_TO := {"barley": ["fro.barley", "tit.bin"], "butter": ["fro.butter", "tit.butter"], "yak_wool": ["fro.cloth", "tit.wool"], "bark_paper": ["fro.paper", "tit.paper"], "silk": ["tit.silk"],
	"salt": ["tit.salt"], "tea_bricks": ["tit.tea"], "lamp_oil": ["tit.oil"], "vegetables": ["fro.greens", "tit.greens"]}


# ------------------------------------------------------------------ the hoist
func _hoist(m: int) -> void:
	if m < int(hoist["until"]):
		return
	var l: Dictionary = hoist["load"]
	if int(hoist["going"]) != 0:      # (it has come to the other end)
		hoist["top"] = int(hoist["going"]) > 0
		hoist["going"] = 0
	var here := "kit.hoist" if hoist["top"] else "hoist.low"
	var there := "hoist.low" if hoist["top"] else "kit.hoist"
	for g: String in l.keys():
		var q := _put(here, g, float(l[g]))
		l[g] = float(l[g]) - q
		if float(l[g]) <= 1e-9:
			l.erase(g)
	if not l.is_empty():
		hoist["until"] = m + 5
		return
	var kg := 0.0
	var st: Dictionary = stores[here]["stock"]
	for g: String in st.keys():
		if (g in DOWN) != bool(hoist["top"]) or kg >= HOIST_KG:
			continue
		var q := _take(here, g, minf(HOIST_KG - kg, minf(_spare(here, g), KTownStore.room_for(_with(stores[there], l), g, KG_M3))))
		if q > 0.0:
			l[g] = float(l.get(g, 0.0)) + q
			kg += q
	if kg > 0.0 or _waits_there(there):
		hoist["going"] = -1 if hoist["top"] else 1
		hoist["until"] = m + (HOIST_DOWN if hoist["top"] else HOIST_UP)


func _waits_there(there: String) -> bool:
	for g: String in (stores[there]["stock"] as Dictionary):
		if (g in DOWN) == (there == "kit.hoist") and _spare(there, g) > 0.5:
			return true
	return false


# ------------------------------------------------------------------ whoever carries
func _class(c: Dictionary) -> int:
	return 4 if (c["cur"] as Array)[WHY] == "the keepers' food" or c.has("deep") else int(c["trust"])


## somebody in porter's hours is somewhere: they pick up, put down, look what is next, or sit down until there is something
func _next_load(c: Dictionary, b: Array) -> void:
	var i: int = c["i"]
	var until: int = b[TO]
	if c.has("job"):
		var w: Dictionary = c["job"]
		if not hand.has(i):
			var q := _take(w["from"], w["g"], float(w["kg"]))
			if q < 0.05:
				metrics["dropped"] = int(metrics["dropped"]) + 1
				_drop(c, w)
			else:
				hand[i] = {w["g"]: q}
				w["kg"] = q
				KTownCarry.take_up(w, q)
				_send(c, w["to"], until, LOOKS.get(w["g"], "bale"), b[WHY])
				return
		else:
			var g: String = w["g"]
			var q: float = hand[i][g]
			var to: String = w["to"]
			var got := _put(to, g, q)
			if q - got > 0.01:      # (it does not hold all of it: into the one beside it)
				got += _put_among(by_room.get("%s|%s" % [stores[to]["room"], g], []), g, q - got)
			if q - got > 0.01 and int(w.get("again", 0)) < 8:
				hand[i][g] = q - got
				KTownCarry.landed(w, got)
				w["again"] = int(w.get("again", 0)) + 1
				metrics["waited"] = int(metrics["waited"]) + 1
				S.call("_at", c, _m + 6)
				return
			if q - got > 1e-9:      # (nowhere: it is stood on the floor beside it, and said)
				(stores[to]["stock"] as Dictionary)[g] = _stock(to, g) + q - got
				if q - got > 0.01:
					metrics["over"] = float(metrics["over"]) + q - got
			hand.erase(i)
			if c.has("m1"):
				_far_is["%s>%s" % [w["from"], w["to"]]] = float(c["m0"]) + float(c["m1"]) + float(c["m2"])
			metrics["loads"] = int(metrics["loads"]) + 1
			metrics["kg"] = float(metrics["kg"]) + q
			KTownCarry.landed(w, q)
			_landed(w, g, q)
			_drop(c, w)
	if _handful(c, b, until):
		return
	var after := _after(c, until)
	if _m >= until - 5 or _m + int(_far(c["mv_at"], after[0]) * 1.2 / 4.29) >= int(after[1]) - 3:
		_home(c, b)
		return
	var next := _claim(c, until)
	if next.is_empty():
		_rest(c, b, until)
		return
	c["job"] = next
	if int(stores[next["from"]]["node"]) == int(c["node"]):
		S.call("_at", c, _m + 1)
		return
	_send(c, next["from"], until, "", b[WHY])


var _far_is := {}      # "store>store" -> metres, as it was walked

func _len(from: String, to: String) -> float:
	return float(_far_is.get("%s>%s" % [from, to], _far(stores[from]["by"], stores[to]["by"]) * 1.25))


## whoever has carried since the first bowl, and will not sit down to the next for a long while, has a handful out of the fold of their robe, a few steps aside
func _handful(c: Dictionary, b: Array, until: int) -> bool:
	if bool(c["guest"]) or bool(c["ward"]) or until - _m < 45 or not has_bag(int(c["i"])):
		return false
	var last := maxi(int(c["fed"]), int(c["woke"]))
	if _m - last < 190 or int(S.call("_next_meal", c)) - last < 345:
		return false
	var r := b.duplicate()
	r[KEY] = "room:aside"
	c["rest"] = r
	c["go"] = [_m, _m + 11, "room:aside", "EAT", "", "bowl", Week.EATS | Week.PACKED, -1, b[WHY]]
	S.call("_at", c, _m + 1)
	return true


const OWN_ENDS := {"beast leader": ["emb", "wel.esteem", "wel.fealty"]}
const ERRANDS := {"carries for the Red Palace": ["silence", "abbot"], "carries for the guests": ["welcome"], "the Gifts": ["chronicle", "welcome"]}      # (the zones one minds first)

func _drop(c: Dictionary, w: Dictionary) -> void:
	KTownCarry.drop(book, w)
	c.erase("job")
	c["load"] = ""


## the nearest of what is wanted soonest, that one may fetch and may bring, and can be done with by the end of one's hours
func _claim(c: Dictionary, until: int) -> Dictionary:
	var cls := _class(c)
	var here: Vector3 = c["mv_at"]
	var left := float(until + 10 - _m) * 3.4
	var after := _after(c, until)
	var cooks: bool = c["calling"] in ["cook", "baker"]
	var ends: Array = OWN_ENDS.get(c["calling"], [])
	var errand: Array = ERRANDS.get((c["cur"] as Array)[WHY], [])
	var carter: bool = c["calling"] == "carter"
	var best := {}
	var bd := 1e9
	for w: Dictionary in KTownCarry.wants(book):
		if str(w["by"]) != "":
			continue
		var a: Dictionary = stores[w["from"]]
		var z: Dictionary = stores[w["to"]]
		if (int(a["open"]) & int(z["open"])) >> cls & 1 == 0:
			continue
		if cls == 4 and z["zone"] != "keepers" or not ends.is_empty() and not (w["from"] in ends and w["to"] in ends):
			continue
		if carter and not (a["zone"] == "road" or z["zone"] == "road" and int(str(w["to"]).get_slice(":", 1)) == int(c["k"]) / 2):
			continue      # (they empty any cart that stands at the door, and load their own)
		if cooks and a["zone"] != "kitchen":      # (they do not go down to the ward with the books)
			continue
		var d1 := _far(here, a["by"])
		var d := d1 + 160.0 * float(w["prio"]) + (0.0 if errand.is_empty() else (-400.0 if z["zone"] in errand or a["zone"] in errand else 200.0))
		if d >= bd:
			continue
		var d2 := _len(w["from"], w["to"])
		if d1 * 1.2 + d2 > left or d1 * 1.2 / 4.29 + d2 / 3.6 + _far(z["by"], after[0]) * 1.2 / 4.29 > float(int(after[1]) - _m) + 3.0:
			continue
		if _stock(w["from"], w["g"]) < 0.05:
			continue
		bd = d
		best = w
	if not best.is_empty():
		best["by"] = str(c["i"])
	return best


## where one has to be when the hours of carrying are over, and when -> [Vector3, minute]
func _after(c: Dictionary, until: int) -> Array:
	var L: Array = c["L"]
	var k := int(c["bi"]) + 1
	if k >= L.size():
		return [c["mv_at"], until + 30]
	var b: Array = L[k]
	return [W.call("_middle", b[KEY], c), maxi(until, int(b[AT]))]


static func _far(a: Vector3, b: Vector3) -> float:
	return absf(a.x - b.x) + absf(a.z - b.z) + 2.2 * absf(a.y - b.y)


func _send(c: Dictionary, id: String, until: int, load_: String, why: String) -> void:
	c["go"] = [_m, until, "store:" + id, "CARRY" if load_ != "" else "WALK", "carry" if load_ != "" else "", load_, Week.LOADS, -1, why]
	c["load"] = load_
	S.call("_at", c, _m + 1)


## nothing to carry: one sits down where one's hours are kept, or where one is if that is far
func _rest(c: Dictionary, b: Array, until: int) -> void:
	c["idle_since"] = _m if not c.has("idle_since") else c["idle_since"]
	var key: String = c.get("base", "han.rest")
	if c["calling"] == "carter":      # (beside their cart, and up with it when the line moves)
		var t := cart_of(c)
		if not t.is_empty() and t["state"] in ["waits", "stands", "put"]:
			key = "carts" if t["state"] == "put" else "cart.line"
			var s: int = (P.get("places")[key]["seats"] as PackedInt32Array)[beside_cart(c) if key == "cart.line" else int(c["k"])]
			if int(c["seat"]) != s:
				c["go"] = [_m, until, key, "STAND", "", "", Week.LOADS, beside_cart(c) if key == "cart.line" else int(c["k"]), b[WHY]]
				S.call("_at", c, _m + 1)
				return
			S.call("_at", c, mini(until, _m + 3))
			return
	var up: bool = float((c["mv_at"] as Vector3).y) > 34.0
	if str(b[KEY]).begins_with("store:"):
		var at := "room:kit.scull" if up and key == "han.rest" else ("han.rest" if key == "han.rest" else key)
		var places: Dictionary = P.get("places")
		if at.begins_with("room:") or (places.has(at) and _far(c["mv_at"], _middle(at)) < minf(90.0, float(until - _m) * 1.0)):
			c["go"] = [_m, until, at, "SIT" if at == "han.rest" else "STAND", "", "", Week.LOADS, -1, b[WHY]]
			S.call("_at", c, _m + 1)
			return
	S.call("_at", c, mini(until, _m + 4 + int(S.call("_h", c["i"], _m) * 3.0)))


var _mids := {}
func _middle(key: String) -> Vector3:
	if not _mids.has(key):
		var ss: PackedInt32Array = P.get("places")[key]["seats"]
		var p := Vector3.ZERO
		for s: int in ss:
			p += (P.get("s_at") as PackedVector3Array)[s] / float(ss.size())
		_mids[key] = p
	return _mids[key]


## there is no way there (which should not be): what they have goes back to where it came from, and somebody else will be asked
func _gives_up(c: Dictionary) -> void:
	var i: int = c["i"]
	metrics["no_way"] = int(metrics.get("no_way", 0)) + 1
	if not c.has("job"):
		return
	var w: Dictionary = c["job"]
	if hand.has(i) and (hand[i] as Dictionary).has(w["g"]):
		(stores[w["from"]]["stock"] as Dictionary)[w["g"]] = _stock(w["from"], w["g"]) + float(hand[i][w["g"]])
		hand.erase(i)
	_drop(c, w)


## the hours are over
func _home(c: Dictionary, b: Array) -> void:
	c.erase("idle_since")
	c.erase("go")
	c["cur"] = [_m, _m, b[KEY], "STAND", "", "", 0, -1, b[WHY]]
	c["act"] = "STAND"
	c["work"] = ""
	c["load"] = ""
	S.call("_think", c)


## ls_sim_layer.gd: it is this one's minute, and they are in porter's hours -> whether that was all
func calls(c: Dictionary) -> bool:
	_m = S.get("_m")
	if c.has("go"):
		var nx: Array = c["go"]
		c.erase("go")
		c["nx"] = nx
		S.call("_go", c, nx, S.call("_target", c, nx, S.call("_free_seat", c, nx[KEY], nx[SEAT])))
		if int(c["st"]) != 1:
			if int(c["ev"]) == _m + 1:      # (the way is not known yet: in a minute)
				c["go"] = nx
			else:
				_gives_up(c)
		return true
	_next_load(c, c["cur"])
	return true


# ================================================================================================================ what is made and what is burned
func _mans(row: Array) -> int:
	var n := 0
	for k: String in row:
		n += int(hands.get(k, 0))
	return n


## ten minutes of every workshop, one or two of them a minute
func _works(m: int) -> void:
	var k := 0
	for name: String in WORKS:
		if posmod(m + k, 10) == 0:
			_work(name, m)
		k += 1
	if posmod(m, 10) == 5:
		_uses()


func _work(name: String, m: int) -> void:
	var q: Dictionary = WORKS[name]
	var n := mini(_mans(q["at"]), int(q["most"]))
	if n <= 0:
		return
	var g: String = q["out"]
	var kg := n * 10.0 / float(q["min"])
	var to: Array = [q["to"]] if stores.has(q["to"]) else halls[q["to"]][g]
	match name:
		"the kettles":
			kg = minf(kg, _tea_asked(m) - _sum(to, g))
		"the quern":
			kg = minf(n * 10.0 / float(q["min"]), 580.0 - _sum(to, g))
		"the coppers":
			kg = minf(kg, wanted("ass", 1, m, m + 420) * 1.02 + 14.0 - _sum(to, g))
		"the works' hearth", "the ward's hearths":
			kg = minf(kg, wanted(q["to"], 1, m, _until(q["to"], 1)) * 1.06 + 5.0 - _sum(to, g))
		"the works' quern", "the ward's quern":
			kg = minf(kg, wanted(q["to"], 0, m, _until(q["to"], 0)) * 1.05 + 5.0 - _sum(to, g))
		"the greens":
			kg = minf(kg, GREENS[_season(m)] - float(sums.get("made|vegetables", 0.0)))
		"the drying racks":
			kg = minf(kg, FRUIT[_season(m)] - float(sums.get("made|dried_fruit", 0.0)))
		"the wood":
			kg = minf(kg, 5200.0 - _stock("ward.wood", "fuelwood"))
		"the lenses":
			kg = minf(kg, 11.0 - _stock("res.lenses", "lenses"))
		"the clocks":
			kg = minf(kg, 40.0 - _stock("res.clockwork", "clockwork"))
		"the seals":
			kg = minf(kg, 9.0 - _stock("res.relicseals", "relic_seals"))
		"the small Procrastinators":
			kg = minf(kg, 6.0 - _stock("res.minis", "mini_procrastinator"))
	if kg <= 0.002:
		return
	var from: Dictionary = q["in"]
	for x: String in from:
		kg = minf(kg, _sum(by_zone.get("%s|%s" % [q["from"], x], []), x) / float(from[x]))
	var room := 0.0
	for id: String in to:
		room += maxf(0.0, KTownStore.room_for(stores[id], g, KG_M3))
	kg = minf(kg, room)
	if kg <= 0.002:
		sums["stood|" + name] = int(sums.get("stood|" + name, 0)) + 1
		return
	for x: String in from:
		_book("consumed", x, _take_from(by_zone["%s|%s" % [q["from"], x]], x, kg * float(from[x])))
	_book("made", g, _put_among(to, g, kg))


static func _season(m: int) -> int:
	return posmod(floori(m / (91.0 * DAY)), 4)


## the tea the kitchen has to have ready: what the halls it serves will drink in the next hours and do not have yet
func _tea_asked(m: int) -> float:
	var q := 0.0
	for h: String in halls:
		if h in ["ass", "han", "ward"]:
			continue
		q += maxf(0.0, wanted(h, 1, m, _until(h, 1) if h != "kit" else m + 240) * 1.06 - _sum(halls[h]["butter_tea"], "butter_tea") * (0.0 if h == "kit" else 1.0))
	return minf(q + 34.0, 430.0)


## what is burned and worn where people work: per pair of hands and minute
const USES := {"wicks|clean": ["chapels", {"butter": 0.0028, "incense": 0.0004}], "fires|fires": ["front", {"incense": 0.0007}], "smith|forge": ["press", {"steel": 0.00012, "fuelwood": 0.008}], "kiln|forge": ["restore", {"fuelwood": 0.004}],
	"linen|mend": ["run", {"cloth": 0.0006}], "chronicle|copy": ["chronicle", {"gold": 0.000022}], "cook|cook": ["kitchen", {"fuelwood": 0.006}], "bind|bind": ["restore", {"bark_paper": 0.00002, "cloth": 0.00002}]}
func _uses() -> void:
	for k: String in USES:
		var n := int(hands.get(k, 0)) if k != "fires|fires" else _by_the_twigs()
		if n <= 0:
			continue
		var from: Dictionary = USES[k][1]
		for g: String in from:
			_book("consumed", g, _take_from(by_zone.get("%s|%s" % [USES[k][0], g], []), g, n * 10.0 * float(from[g])))


## of the two who keep the fires at the foot of the stair, whoever stands where the twigs are kept
func _by_the_twigs() -> int:
	if not stores.has("fro.twigs"):
		return 0
	var n := 0
	for s: int in (P.get("places")["fires"]["seats"] as PackedInt32Array):
		var i := int((S.get("_taken") as PackedInt32Array)[s])
		if i >= 0 and int(people[i]["st"]) == 0 and int(people[i]["seat"]) == s and (P.get("s_at") as PackedVector3Array)[s].distance_to(stores["fro.twigs"]["at"]) < 34.0:
			n += 1
	return n


# ------------------------------------------------------------------ the sand: eighteen kilograms an hour, out of the crown into eighteen packs
const SAND_MIN := 0.3
func _pour(kg: float) -> void:
	var q := kg - _put("ass.glass", "sand", kg)
	if q > 0.0:      # (the glass is full to the brim, and there is a grain over)
		(stores["ass.glass"]["stock"] as Dictionary)["sand"] = _stock("ass.glass", "sand") + q


func _sand(m: int) -> void:
	if posmod(m, 5) == 0 and stores.has("ass.glass") and stores.has("gla.day"):
		_put("gla.day", "sand", _take("ass.glass", "sand", minf(SAND_MIN * 5.0, KTownStore.room_for(stores["gla.day"], "sand", KG_M3))))


# ================================================================================================================ what somebody does where they are
## ls_sim_layer.gd: somebody begins something
func begins(c: Dictionary, b: Array) -> void:
	_m = S.get("_m")
	_count(c, b)
	var i: int = c["i"]
	if int(b[HOW]) & Week.LOADS:
		if not str(b[KEY]).begins_with("store:") and not str(b[KEY]).begins_with("room:"):
			c["base"] = b[KEY]
		_next_load(c, b)
		return
	match str(b[KEY]):
		"lamp.room":
			if c["calling"] == "lamplighter":
				_fill_can(i)
		"packs":
			if b[WHY] == "the Putting Back" and b[ACT] == "WORK":
				c["pack"] = 0.0
		"crown":
			if hand.has(i) and (hand[i] as Dictionary).has("sand"):
				_pour(float(hand[i]["sand"]))
				sums["packs"] = int(sums.get("packs", 0)) + 1
				hand.erase(i)
				c["pack"] = 0.0
		"lamps":
			if c["role"] == "pilgrim" and int(c.get("gave_on", -1)) != _m / DAY:
				c["gave_on"] = _m / DAY
				_mint(TREASURY, OFFERING, "offerings in the Lamp Hall")
		"valley", "abroad":
			_gone(c, b[KEY])
	if b[WHY] == "lights the lamps" and hand.has(i):
		var l: Dictionary = hand[i]
		var q := minf(0.23, float(l.get("lamp_oil", 0.0)))
		if q > 0.0:
			l["lamp_oil"] = float(l["lamp_oil"]) - q
			_book("consumed", "lamp_oil", q)


func _fill_can(i: int) -> void:
	var l: Dictionary = hand.get(i, {})
	var q := 3.0 - float(l.get("lamp_oil", 0.0))
	if q > 1.2:
		l["lamp_oil"] = float(l.get("lamp_oil", 0.0)) + _take("run.oil", "lamp_oil", q)
		hand[i] = l


## how many are at each kind of work, kept as they come and go
func _count(c: Dictionary, b: Array) -> void:
	if c.has("counted"):
		hands[c["counted"]] = int(hands[c["counted"]]) - 1
		c.erase("counted")
	if b[ACT] == "WORK":
		var k := "%s|%s" % [b[KEY], b[WORK]]
		hands[k] = int(hands.get(k, 0)) + 1
		c["counted"] = k


## ... and sets out for somewhere else
func leaves(c: Dictionary, nx: Array) -> void:
	_m = S.get("_m")
	if c.has("counted"):
		hands[c["counted"]] = int(hands[c["counted"]]) - 1
		c.erase("counted")
	c.erase("idle_since")
	var i: int = c["i"]
	if nx[KEY] == "crown" and nx[LOAD] == "pack" and not (hand.get(i, {}) as Dictionary).has("sand"):
		var q := _take("gla.day", "sand", 24.0)
		if q > 0.0:
			hand[i] = {"sand": q}
			c["pack"] = q
	var was: String = (c["cur"] as Array)[KEY]
	if was == "valley" or was == "abroad":
		_comes(c, was)
	if nx[KEY] == "valley" and c["calling"] == "carter" and int(c["k"]) % 2 == 0:
		var t := cart_of(c)
		if not t.is_empty() and t["state"] in ["waits", "stands", "put"]:
			t["path"] = PackedVector3Array([cart_at(t)[0]])
			t["state"] = "goes"
			t["who"] = i
			line.erase(t["n"])


# ================================================================================================================ the tithe
## a cart is a store that moves: "cart:3". Its people lead it up the road, it stands in the line before the scales' door (Plan.LINE) until it is the first, is emptied
## there by whoever has hands, and is put where it is out of the way (Plan.PARK); after the bowl what the house gives back is brought to it, and it goes home
const Plan := preload("res://longsong/ls_sim_plan.gd")
const CART_M_MIN := 4.2
const CART_BACK := 4.4             # metres behind its people

func _carts_of(d: int) -> void:
	carts.clear()
	line.clear()
	var season := _season(d * DAY)
	var room := 0.0
	var n := 0
	for id: String in SACKS:
		var l := {"barley": roundf(float(SACKS[id]) * float(SEASON[season])) * SACK}
		for g: String in WITH.get(id, {}):
			l[g] = float(WITH[id][g])
		var back := {}
		for g: String in BACK:
			back[g] = float(BACK[g]) / SACKS.size()
		var free := CART_KG - KTownStore.load_kg(l)
		room += free
		var road: Vector3 = (P.get("DOORS") as Dictionary)["road"]
		carts.append({"n": n, "id": "cart:%d" % n, "day": d, "hamlet": id, "brings": l, "own": free, "back": back, "state": "home", "who": -1, "path": PackedVector3Array([road]), "from": 0.0, "yaw": 0.0, "slot": 0})
		n += 1
	for t: Dictionary in carts:      # (in the first weeks of autumn the house's own barley lies on top of theirs, wherever there is room)
		t["own"] = HARVEST * float(t["own"]) / room if season == 2 and posmod(d, 91) < 28 else 0.0


## which cart is this one's: two carters to a cart, the first of them leads
func cart_of(c: Dictionary) -> Dictionary:
	var k := int(c["k"]) / (2 if c["calling"] == "carter" else 1)
	return carts[k] if c["calling"] in ["carter", "headman"] and k < carts.size() else {}


## the seat beside it in the line, or beside where it is put away
func beside_cart(c: Dictionary) -> int:
	var t := cart_of(c)
	if t.is_empty():
		return -1
	var slot: int = t["slot"] if t["state"] in ["waits", "stands"] else mini(line.size(), Plan.LINE.size() - 1)
	return slot * 2 + int(c["k"]) % 2


## where a cart is just now and which way it looks
func cart_at(t: Dictionary) -> Array:
	var p: PackedVector3Array = t["path"]
	if t["state"] in ["comes", "goes"]:
		return S.call("trail", people[int(t["who"])], CART_BACK, p[-1])
	var m := (float(S.get("clock_min")) - float(t["from"])) * CART_M_MIN
	for k in range(1, p.size()):
		var l := p[k - 1].distance_to(p[k])
		if m <= l and l > 0.01:
			return [p[k - 1].lerp(p[k], maxf(0.0, m / l)), atan2(p[k].x - p[k - 1].x, p[k].z - p[k - 1].z)]
		m -= l
	return [p[-1], float(t["yaw"])]


func _drive(t: Dictionary, by: Array) -> void:
	var p := PackedVector3Array([cart_at(t)[0]])
	for q: Array in by:
		p.append(Vector3(q[0], 0.0, q[1]))
	var l := 0.0
	for k in range(1, p.size()):
		l += p[k - 1].distance_to(p[k])
	t["path"] = p
	t["from"] = float(_m)
	t["there"] = _m + ceili(l / CART_M_MIN)
	t["yaw"] = float((by[-1] as Array)[2])
	var s: Dictionary = stores[t["id"]]
	s["at"] = p[-1]
	s["node"] = (P.get("walk") as RefCounted).call("near_in", p[-1], "fro.foot")
	s["by"] = ((P.get("walk") as RefCounted).get("pos") as PackedVector3Array)[int(s["node"])]
	s.erase("near")


## its people have set out from down the valley
func _comes(c: Dictionary, _from: String) -> void:
	if c["calling"] == "carter" and int(c["k"]) % 2 == 0:
		var t := cart_of(c)
		if not t.is_empty() and t["state"] == "home" and posmod(_m / DAY, 7) == 0:
			t["who"] = c["i"]
			t["state"] = "comes"
			_load_cart(t)
	elif c["calling"] == "drover":
		_caravan_in(int(c["k"]) / 12)


## what a hamlet sends lies on its cart as it comes on to the bridge: from here on it is the house's
func _load_cart(t: Dictionary) -> void:
	if _done.has("cart|%d|%d" % [t["day"], t["n"]]):
		return
	_done["cart|%d|%d" % [t["day"], t["n"]]] = true
	for g: String in t["brings"]:
		var q := _put(t["id"], g, float(t["brings"][g]))
		_book("imported", g, q)
		sums["tithe|" + g] = float(sums.get("tithe|" + g, 0.0)) + q
	if float(t["own"]) > 0.0:
		_book("made", "barley", _put(t["id"], "barley", float(t["own"])))


func _gone(c: Dictionary, where: String) -> void:
	if c["calling"] == "carter" and int(c["k"]) % 2 == 0:
		var t := cart_of(c)
		if not t.is_empty() and t["state"] == "goes":
			_send_home(t)
	elif c["calling"] == "drover" and where == "abroad":
		_caravan_out(int(c["k"]) / 12)


func _send_home(t: Dictionary) -> void:
	var st: Dictionary = stores[t["id"]]["stock"]
	for g: String in st.keys():
		_book("exported", g, _take(t["id"], g, float(st[g])))
	st.clear()
	t["state"] = "gone"
	_done["back|%d|%d" % [t["day"], t["n"]]] = true


## (in a skip) everything on a cart is weighed and in the barn at once
func _empty_cart(t: Dictionary) -> void:
	var st: Dictionary = stores[t["id"]]["stock"]
	for g: String in st.keys():
		var q := _take(t["id"], g, float(st[g]))
		sums["weighed|" + g] = float(sums.get("weighed|" + g, 0.0)) + q
		_book("spoiled", g, q - _put_among(TITHE_TO.get(g, []), g, q))
	st.clear()


## the line moves up; the first of it is emptied; an empty one is led away
func _yard(m: int) -> void:
	var h := posmod(m, DAY)
	for t: Dictionary in carts:
		if t["state"] == "comes" and int(people[int(t["who"])]["st"]) == 0:
			t["state"] = "waits"
			line.append(t["n"])
			t["slot"] = -1
	for k in line.size():
		var t: Dictionary = carts[line[k]]
		if int(t["slot"]) != k:
			t["slot"] = k
			_drive(t, [Plan.LINE[mini(k, Plan.LINE.size() - 1)]])
	if not line.is_empty():
		var t: Dictionary = carts[line[0]]
		if m >= int(t["there"]):
			t["state"] = "stands"
			var id: String = t["id"]
			var st: Dictionary = stores[id]["stock"]
			var left := 0.0
			for g: String in st:
				left += float(st[g])
				_all_of(id, g, "tit.floor", 0)
			if left < 0.05:
				line.pop_front()
				t["state"] = "put"
				_drive(t, [[76.4, -1.0, 0.0], [76.4, -19.0, 0.0], [70.0, -21.2, 0.0], [float(Plan.PARK[t["n"]][0]) + 2.0, -22.4, 0.0], Plan.PARK[t["n"]]])
	# what the hamlets are to have comes out of the barn to the scales' floor, and from there everybody fetches their own
	if posmod(m, 5) == 2 and h > 700 and h < 940:
		for g: String in BACK:
			var out := 0.0
			for t: Dictionary in carts:
				if t["state"] == "home" or _done.has("back|%d|%d" % [t["day"], t["n"]]):
					continue
				var lack := float(t["back"][g]) - _stock(t["id"], g) - KTownCarry.coming_into(book, t["id"], g)
				out += maxf(0.0, lack)
				if t["state"] == "put" and lack > 0.05 and h > 775:
					_order(t["id"], g, float(t["back"][g]), ["tit.back"], 0)
			if h < 880:
				_order("tit.back", g, minf(out, 300.0), [{"salt": "tit.salt", "tea_bricks": "tit.tea", "lamp_oil": "tit.oil"}[g]], 0)


## a sack that has come to the scales is weighed and written down
func _landed(w: Dictionary, g: String, q: float) -> void:
	if w["to"] == "tit.floor":
		sums["weighed|" + g] = float(sums.get("weighed|" + g, 0.0)) + q
	elif w["to"] == "wel.esteem":
		_gift("in", g, q)
	elif w["to"] == "emb":
		_take("emb", g, q)
		_book("exported", g, q)
		_gift("out", g, q)


## the first time something is reckoned, and only then (a skip may have reckoned it already, or a skip may begin in the middle of it)
func _once(what: String) -> bool:
	if _done.has(what):
		return false
	_done[what] = true
	return true


# ================================================================================================================ the caravan
func _caravan_in(n: int) -> void:
	var v: Dictionary = caravans[n]
	if v["state"] == "loaded" or not _once("in|%d|%d" % [_m / DAY, n]):
		return
	v["state"] = "home"
	var cost := 0.0
	for g: String in BUYS:
		v["load"][g] = float(BUYS[g])
		_book("imported", g, float(BUYS[g]))
		cost += float(BUYS[g]) * float(PRICE[g])
	_mint(v["coin"], float(v.get("sold", 1500.0)), "sold in Qiblai")
	_burn(v["coin"], cost, "bought in Qiblai")
	sums["caravan in"] = KTownStore.load_kg(v["load"])


func _caravan_out(n: int) -> void:
	var v: Dictionary = caravans[n]
	if v["state"] != "loaded":
		return
	_done["out|%d|%d" % [_m / DAY, n]] = true
	v["state"] = "away"
	var worth := 0.0
	for g: String in v["load"]:
		_book("exported", g, float(v["load"][g]))
		worth += float(v["load"][g]) * float(PRICE[g])
	sums["caravan out"] = KTownStore.load_kg(v["load"])
	v["sold"] = worth
	v["load"] = {}


## what has come is taken off the beasts into the serai's store (nobody sees it: the ward is not built); on the morning it goes the beasts are loaded
func _caravans(m: int) -> void:
	var h := posmod(m, DAY)
	var d := m / DAY
	for v: Dictionary in caravans:
		var x := posmod(d - 5 + 28 * int(v["n"]), 56)
		var l: Dictionary = v["load"]
		if v["state"] == "home" and not l.is_empty() and (x > 49 or h > 830):
			var left := 120.0
			for g: String in l.keys():
				var q := _put("ward.in", g, minf(float(l[g]), left))
				l[g] = float(l[g]) - q
				left -= q
				if float(l[g]) <= 1e-9:
					l.erase(g)
				if left <= 0.0:
					break
			if l.is_empty():      # (what is over of the money goes to the house; what is short it pays)
				var q := KTownMoney.balance(km, v["coin"]) - 150.0
				if q > 0.0:
					KTownMoney.pay(km, v["coin"], TREASURY, q, "the caravan's gain")
				elif q < 0.0:
					KTownMoney.pay(km, TREASURY, v["coin"], -q, "the caravan's purse")
		elif x == 0 and h >= 560 and h < 840 and v["state"] == "home":
			for g: String in SELLS:
				var q := _take("ward.out", g, float(SELLS[g]))
				if q > 0.0:
					l[g] = q
			v["state"] = "loaded"


# ================================================================================================================ the Gifts
## Fealty is laid ready in the Hall of Welcome the day before (the attendants bring it down), and is the Sultan's when it stands at the serai's door; Esteem is the
## house's when it stands before the scales
func _gifts(m: int) -> void:
	if posmod(m, 5) != 4 or not stores.has("wel.fealty") or not stores.has("emb"):
		return
	var d := m / DAY
	var qd := posmod(d, 91)
	var h := posmod(m, DAY)
	if qd < 4 or qd > 7:
		return
	if qd == 4 and h > 480 or qd == 5 and h < 560:
		for g: String in FEALTY:
			_order("wel.fealty", g, float(FEALTY[g]), [FEALTY_FROM[g]], 0)
	if qd == 5 and h >= 474:
		_esteem(d - qd)
	if qd == 5 and h >= 474 and h < 1000:
		for g: String in ESTEEM:
			_all_of("emb", g, "wel.esteem", 0)
	if (qd == 5 and h > 560) or qd == 6:
		for g: String in FEALTY:
			_all_of("wel.fealty", g, "emb", 0)
		for g: String in ESTEEM:
			_all_of("wel.esteem", g, ESTEEM_TO[g], 1)


## the Sultan's Gift stands on the beasts at the serai
func _esteem(q0: int) -> void:
	if not _once("esteem|%d" % q0):
		return
	for g: String in ESTEEM:
		_book("imported", g, _put("emb", g, float(ESTEEM[g])))


var _gave := {}                    # "in|0|gold" -> kilograms of this season's Gifts that have come into the Hall of Welcome, or have gone out of the serai
func _gift(way: String, g: String, q: float) -> void:
	var d := _m / DAY
	gifts_log.append([d, way, g, q])
	var k := "%s|%d|%s" % [way, d / 91, g]
	_gave[k] = float(_gave.get(k, 0.0)) + q


## after a skip: both Gifts where they are at that hour of the season's first week
func _settle_gifts(d: int, h: int) -> void:
	var qd := posmod(d, 91)
	if qd < 4 or qd > 7 or not stores.has("wel.fealty") or not stores.has("emb"):
		return
	var t := (qd - 4) * DAY + h
	for g: String in FEALTY:
		var rest := float(FEALTY[g]) - float(_gave.get("out|%d|%s" % [d / 91, g], 0.0))
		var from: String = FEALTY_FROM[g]
		if t >= 900 and t < DAY + 640:
			_shift(from, "wel.fealty", g, rest - _stock("wel.fealty", g))
		elif t >= DAY + 640 and rest > 0.01:
			var q := _take_from(["wel.fealty", from, "tit.paper", "tit.silk", "fro.paper", "pre.books", "res.lenses"], g, rest)
			_book("exported", g, q)
			_gift("out", g, q)
	if t < DAY + 474:
		return
	_esteem(d - qd)
	for g: String in ESTEEM:
		var rest := float(ESTEEM[g]) - float(_gave.get("in|%d|%s" % [d / 91, g], 0.0))
		if t >= DAY + 640 and rest > 0.01:
			_gift("in", g, _shift("emb", "wel.esteem", g, rest))
		if t >= 2 * DAY + 900:
			_shift("wel.esteem", ESTEEM_TO[g], g, _stock("wel.esteem", g))


## from one store to another at once, as much as there is room for
func _shift(from: String, to: String, g: String, kg: float) -> float:
	var q := _take(from, g, maxf(0.0, minf(kg, KTownStore.room_for(stores[to], g, KG_M3))))
	var got := _put(to, g, q)
	if q - got > 1e-12:
		_put(from, g, q - got)
	return got


# ================================================================================================================ money
func _money() -> void:
	km = KMoney.new({"talent": {"name": "Izani Talent", "talent": 1.0}})
	for q: Array in [[TREASURY, "longsong", "treasury", "the Treasury", 2400.0], [TILL, "market", "workplace", "the market's stall", 60.0], [HAMLETS_PURSE, "hamlets", "household", "the fifteen hamlets", 400.0],
			["caravan:0", "caravan", "caravan", "the caravan's purse", 150.0], ["caravan:1", "caravan", "caravan", "the other caravan's purse", 150.0]]:
		KTownMoney.open_account(km, {"id": q[0], "owner": q[1], "kind": q[2], "currency": "talent", "settlement": "longsong", "name": q[3]}, q[4])
	for c: Dictionary in people:
		if c["role"] in PAID or c["role"] == "trader":
			c["purse"] = "purse:%s" % c["id"]
			KTownMoney.open_account(km, {"id": c["purse"], "owner": c["id"], "kind": "household", "currency": "talent", "settlement": "longsong", "name": c["name"]}, 3.0 if c["role"] != "trader" else 12.0)
			_paid.append(c["i"])
	KTownMoney.open_account(km, {"id": "player", "owner": "player", "kind": "player", "currency": "talent", "name": "your purse"}, PURSE)
	km.call("open_books")
	var items := {}
	for g: String in NAMES:
		items["longsong_" + g] = {"label": NAMES[g], "unit_kg": 1.0, "food": g in ["tsampa", "butter", "butter_tea", "dried_fruit", "vegetables"], "stack": 50}
	KItems.register_goods(items)

var _paid: Array = []


func _mint(id: String, q: float, why: String) -> void:
	if q > 0.004:
		km.call("mint", id, int(round(q * KMoney.MINOR)), why)
		_coin(why, q)


func _burn(id: String, q: float, why: String) -> void:
	if q > 0.004:
		km.call("burn", id, int(round(q * KMoney.MINOR)), why)
		_coin(why, -q)


func _pay(a: String, b: String, q: float, why: String) -> float:
	var got := KTownMoney.pay(km, a, b, q, why)
	if b == TREASURY:
		_coin(why, got)
	elif a == TREASURY:
		_coin(why, -got)
	return got


func _coin(why: String, q: float) -> void:
	sums["T|" + why] = float(sums.get("T|" + why, 0.0)) + q


## Firaiḍē towards evening the lay are paid, and half of it goes home to the valley; on Sa'arḍē the market's stall sells what the house can spare; in the season's
## first week the donors come
func _coins(m: int) -> void:
	var wd := posmod(m / DAY, 7)
	var h := posmod(m, DAY)
	if wd == 4 and h >= 1020 and h < 1110:
		_wages((h - 1019) * _paid.size() / 90)
	elif wd == 5 and h >= 540 and h < 960:
		_sale(h, m)
	elif wd == 5 and h == 1020:
		_takings(posmod(m / DAY, 91) == 5)


func _wages(to: int) -> void:
	for k in range(int(sums.get("paid", 0)), mini(to, _paid.size())):
		_wage(people[_paid[k]])
	sums["paid"] = maxi(int(sums.get("paid", 0)), to)


func _wage(c: Dictionary) -> void:
	if c["role"] == "trader":
		return
	_pay(TREASURY, c["purse"], WAGE * 7.0, "wages")
	KTownMoney.pay(km, c["purse"], HAMLETS_PURSE, WAGE * 3.5, "sent home")


const ON_SALE := ["tea_bricks", "dried_fruit", "salt", "yak_wool", "butter", "sutras", "incense"]
func _sale(h: int, m: int) -> void:
	var g: String = ON_SALE[posmod(h, ON_SALE.size())]
	var from: String = HAMLETS_PURSE if h % 5 == 0 else str(people[_paid[posmod(h * 7 + m / DAY * 31, _paid.size())]]["purse"])
	var each := float(PRICE[g]) * SHOP_MARKUP
	var q := minf(0.36 / each, _stock("ward.stall", g))
	if q * each < 0.02 or KTownMoney.balance(km, from) < q * each:
		return
	KTownMoney.pay(km, from, TILL, q * each, "the market")
	_book("exported", g, _take("ward.stall", g, q))


func _takings(donors: bool) -> void:
	_pay(TILL, TREASURY, maxf(0.0, KTownMoney.balance(km, TILL) - 60.0), "the market's stall")
	_burn(HAMLETS_PURSE, maxf(0.0, KTownMoney.balance(km, HAMLETS_PURSE) - 400.0), "spent down the valley")
	if donors:
		_mint(TREASURY, DONOR * 10.0, "the donors")


func money_report() -> Dictionary:
	return {"check": km.call("check"), "treasury": KTownMoney.balance(km, TREASURY), "till": KTownMoney.balance(km, TILL)}


## the trade screen: what the stall has, at the market's prices
## the market's stall, for the trade screen: nothing on any day but Sa'arḍē, from nine to four
func shop_record() -> Dictionary:
	var h := posmod(_m, DAY)
	return stall() if posmod(_m / DAY, 7) == 5 and h >= 540 and h < 960 else {}


## what lies on it, and in its till
func stall() -> Dictionary:
	var stk := {}
	for g: String in KG_M3:
		stk[g] = floorf(_stock("ward.stall", g)) if stores.has("ward.stall") else 0.0
	var l := KTownMoney.shop_lines(KG_M3.keys(), stk, func(g: String) -> float: return float(PRICE[g]) if float(PRICE[g]) > 0.0 else -1.0, {"markup": SHOP_MARKUP, "buys": SHOP_BUYS,
		"room": func(g: String) -> float: return _room("ward.stall", g), "item": func(g: String) -> String: return "longsong_" + g})
	shop = KTownMoney.shop_open(km, shop, {"id": "market", "name": "the market in the ward", "keeper": "the market's traders", "till": TILL, "currency": "talent", "stock": stk, "prices": l["prices"], "buys": l["buys"], "room": l["room"], "items": l["items"]})
	return shop


func book_player_trade(kind: String, g: String, n: int) -> void:
	if kind == "buy":
		_book("exported", g, _take("ward.stall", g, float(n)))
	elif kind == "sell":
		_book("imported", g, _put("ward.stall", g, float(n)))


## how many of a drawn store's pieces have something in them
func pieces_at(place: String, _piece: String) -> int:
	if not stores.has(place):
		return 1 << 20
	var s: Dictionary = stores[place]
	return ceili(int(s["n"]) * clampf(KTownStore.load_kg(s["stock"]) / maxf(0.001, float(s["full"])), 0.0, 1.0) - 1e-6)


# ================================================================================================================ the minute, the night
func tick(m: int) -> void:
	_m = m
	_settle_bowls()
	if posmod(m, DAY) == 0:
		_night(m / DAY)
	_hoist(m)
	_orders(m)
	_works(m)
	_sand(m)
	if posmod(m / DAY, 7) == 0:
		_yard(m)
	_caravans(m)
	_gifts(m)
	_coins(m)
	_look_ahead(m)


func _night(d: int) -> void:
	_spoil()
	sums["day"] = d - 1
	days.append(sums)
	if days.size() > 400:
		days.pop_front()
	sums = {}
	if need.has(d - 1) and _whole.has(d - 1):      # (a day like it is known now)
		_typical.erase(posmod(d - 1, 7))
		_sum_up(d - 1)
	for k: int in need.keys():
		if k < d - 1:
			need.erase(k)
			_whole.erase(k)
	if posmod(d, 7) == 0:
		_carts_of(d)


func _spoil() -> void:
	var row: Array = []
	for id: String in stores:
		row.append(stores[id]["stock"])
	var lost: Dictionary = KTownSpoil.night(row, SPOIL, {"whole": false})
	for g: String in lost:
		if g != "kept":
			_book("spoiled", g, float(lost[g]))


## in the evening the day after tomorrow is looked through, a few people a minute
func _look_ahead(m: int) -> void:
	if posmod(m, DAY) == 1200 and not _whole.has(m / DAY + 2):
		_scan_day = m / DAY + 2
		need[_scan_day] = {}
		_scan = 0
		return
	if _scan >= 0:
		var to := mini(people.size(), _scan + 8)
		for i in range(_scan, to):
			_foresee(i, _scan_day)
		_scan = to if to < people.size() else -1
		if _scan < 0:
			_whole[_scan_day] = true


# ================================================================================================================ a skip
## what the stores that hold several things have in them at the beginning
const OPENS := {"tit.wares": {"pine_ink": 62.0, "brass": 70.0, "steel": 60.0, "reagents": 14.0, "glass": 16.0, "cloth": 60.0}, "ward.stall": {"tea_bricks": 36.0, "dried_fruit": 50.0, "salt": 50.0, "yak_wool": 30.0, "butter": 20.0, "sutras": 14.0, "incense": 6.0},
	"ward.out": {"sutras": 420.0, "chronicles": 14.0, "relic_seals": 7.0, "clockwork": 6.0, "dried_fruit": 90.0}, "run.in": {"bark_paper": 50.0, "pine_ink": 4.0, "brass": 12.0, "steel": 3.0, "reagents": 2.0, "glass": 3.0, "incense": 2.0, "silk": 6.0}}

## ls_sim_layer.gd jumps_to: from one hour to another without walking what lies between. Whatever is in somebody's hands is put down where it was going, the days
## between are reckoned in one go (`_coarse`), and everything stands as full as it would at that hour
func skip(was: float, now: float) -> void:
	_m = int(now)
	if _first:
		_first = false
		for id: String in stores:
			var s: Dictionary = stores[id]
			var g: String = s["good"]
			if g == "":
				for x: String in OPENS.get(id, {}):
					_put(id, x, float(OPENS[id][x]))
			elif g != "butter_tea":      # (it is a Manḍē: what the yard had of last week's is nearly gone)
				_put(id, g, float(s["full"]) * (0.12 if id == "fro.barley" else 1.0))
		_look_through(_m / DAY)
		_level(false)
		for c: Dictionary in people:
			if c["calling"] == "lamplighter":
				_fill_can(c["i"])
		if stores.has("ass.glass") and stores.has("gla.day"):      # (what the store is said to hold is a full glass, and since eleven it has been running)
			var fell := fposmod(_m - 1380.0, float(DAY)) * SAND_MIN
			(stores["gla.day"]["stock"] as Dictionary)["sand"] = fell
			(stores["ass.glass"]["stock"] as Dictionary)["sand"] = float(stores["ass.glass"]["full"]) - fell
		ledger = KTownBooks.ledger_open(holdings())
		sums = {}
		_road()
		return
	_put_all_down(now >= was and int(was) / DAY == _m / DAY)
	if now < was:      # (back to an earlier day, for a picture: what is to come is still to come)
		for k: String in _done.keys():
			if int(k.get_slice("|", 1)) >= _m / DAY - (6 if k.begins_with("esteem") else 0):
				_done.erase(k)
		for k: String in _gave.keys():
			if int(k.get_slice("|", 1)) >= _m / DAY / 91:
				_gave.erase(k)
	if now > was + 0.5:
		_coarse(int(was), _m)
	_look_through(_m / DAY)
	_level(true)
	for c: Dictionary in people:
		if c["calling"] == "lamplighter":
			_fill_can(c["i"])
	_carry_the_sand()
	_road()


func _look_through(d: int) -> void:
	_scan = -1
	for k: int in need.keys():
		if k < d or k > d + 2 or not _whole.has(k):
			need.erase(k)
			_whole.erase(k)
	for k in range(d, d + 3):
		if need.has(k):
			continue
		if k == d + 2 and posmod(d, 7) != 2:      # (that one in the next hours, a few people a minute)
			_scan_day = k
			need[k] = {}
			_scan = 0
		else:
			_foresee_all(k)


## everybody is where they would be (ls_sim_layer.gd, at the end of a skip): who is at work, and who brings what
func settled() -> void:
	hands.clear()
	for c: Dictionary in people:
		c.erase("counted")
		if int(c["st"]) == 0 and c["cur"] is Array:
			_count(c, c["cur"])
	_pack_up()


func _put_all_down(same_day: bool) -> void:
	for w: Dictionary in KTownCarry.wants(book):
		if float(w["carrying"]) > 0.0 and str(w["by"]) != "":
			var i := int(w["by"])
			if hand.has(i):
				for g: String in hand[i]:
					var q: float = hand[i][g]
					var got := _put(w["to"], g, q)
					got += _put(w["from"], g, q - got) if q - got > 1e-9 else 0.0
					if q - got > 1e-9:
						(stores[w["from"]]["stock"] as Dictionary)[g] = _stock(w["from"], g) + q - got
				hand.erase(i)
	book = KTownCarry.book()
	_ups.clear()
	for i: int in hand.keys():      # (packs of sand on the stair, cans of oil: up they go; a can stays with who has it)
		if (hand[i] as Dictionary).has("sand"):
			_pour(float(hand[i]["sand"]))
			hand.erase(i)
	for i: int in bag.keys():      # (the tsampa stays where it is; the tea is drunk)
		_out_of_the_bag(i, "butter_tea", 9.0)
	_settle_bowls()
	for g: String in hoist["load"]:
		var q: float = hoist["load"][g]
		var got := _put("kit.hoist" if not (g in DOWN) else "hoist.low", g, q)
		if q - got > 1e-9:
			(stores["hoist.low"]["stock"] as Dictionary)[g] = _stock("hoist.low", g) + q - got
	hoist = {"load": {}, "top": false, "until": _m, "going": 0}
	for t: Dictionary in carts:      # (what is on a cart is in the barn, or home)
		if t["state"] in ["comes", "waits", "stands"]:
			if not same_day:      # (`_road` has them where they stand a little later on the same morning, and what is on them)
				_empty_cart(t)
		elif KTownStore.load_kg(stores[t["id"]]["stock"]) > 0.05:
			_send_home(t)
	for from: String in ["tit.floor", "tit.back"]:
		for g: String in (stores[from]["stock"] as Dictionary).keys():
			var q := _take(from, g, _stock(from, g))
			q -= _put_among(TITHE_TO.get(g, []), g, q)
			if q > 1e-9:
				(stores[from]["stock"] as Dictionary)[g] = q
	for v: Dictionary in caravans:
		for g: String in (v["load"] as Dictionary).keys():
			if v["state"] == "home":
				var q: float = v["load"][g]
				q -= _put("ward.in", g, q)
				v["load"][g] = q
				if q <= 1e-9:
					v["load"].erase(g)


## the sand stands where the hour has it: between eleven and midnight it is on the stair, and all of it is in the packs by eleven
func _carry_the_sand() -> void:
	if not stores.has("ass.glass") or not stores.has("gla.day"):
		return
	var fell := fposmod(_m - 1380.0, float(DAY)) * SAND_MIN
	var q := _stock("gla.day", "sand") - fell
	if q > 0.0:
		_put("ass.glass", "sand", _take("gla.day", "sand", q))
	else:
		_put("gla.day", "sand", _take("ass.glass", "sand", -q))


## on a Manḍē that is walked through the first cart is empty at about a quarter to nine, and the last at two: they come faster than they can be weighed, and stand in a line
const FIRST_EMPTY := 525
const EMPTIED := 28

## the carts, the caravans and the embassy as they stand at this hour of this day (what lay between has been reckoned by _coarse)
func _road() -> void:
	var d := _m / DAY
	var h := posmod(_m, DAY)
	carts.clear()
	line.clear()
	if posmod(d, 7) == 0:
		_carts_of(d)
		for t: Dictionary in carts:
			var n: int = t["n"]
			var at := Week.CARTS_AT + n * Week.CART_EVERY
			for c: Dictionary in people:
				if c["calling"] == "carter" and int(c["k"]) == n * 2:
					t["who"] = c["i"]
			if h < at:      # (at home, or on the road: ls_sim_layer.gd sets its people out, and `leaves` finds it)
				continue
			_load_cart(t)
			if h < FIRST_EMPTY + n * EMPTIED:
				t["state"] = "waits"
				t["slot"] = line.size()
				line.append(n)
				_stand(t, Plan.LINE[t["slot"]])
				continue
			_empty_cart(t)
			_stand(t, Plan.PARK[n])
			t["state"] = "put" if h < 960 + n * 4 else "gone"
			if t["state"] == "put" and h > 860 and not _done.has("back|%d|%d" % [d, n]):
				for g: String in BACK:
					_put(t["id"], g, _from_barn(g, float(t["back"][g])))
	for v: Dictionary in caravans:
		var n: int = v["n"]
		var x := posmod(d - 5 + 28 * n, 56)
		var home := x > 49 or (x == 49 and _done.has("in|%d|%d" % [d, n])) or (x == 0 and h < 860)
		if v["state"] == "loaded" and not home:
			_caravan_out(n)
		elif v["state"] != "loaded":
			v["state"] = "home" if home else "away"
	_settle_gifts(d, h)


func _stand(t: Dictionary, q: Array) -> void:
	t["path"] = PackedVector3Array([Vector3(q[0], 0.0, q[1])])
	_drive(t, [q])
	t["there"] = _m


## days gone by without anybody walking them: what is eaten, burned, made, brought and sent, straight out of the barn and into it
var _typical := {}                 # weekday -> the kilograms of tsampa, tea and greens of a day like it, by half hours (144)

func _coarse(from: int, to: int) -> void:
	var m := from
	while m < to:
		var d := m / DAY
		var e := mini(to, (d + 1) * DAY)
		_coarse_day(d, m - d * DAY, e - d * DAY)
		m = e
		if m == (d + 1) * DAY:
			_m = m
			_night(d + 1)
			_m = to


func _sum_up(d: int) -> PackedFloat32Array:
	var wd := posmod(d, 7)
	if not _typical.has(wd):
		var was: Variant = need.get(d)
		var one := 1.0
		if not _whole.has(d):      # (every third is asked, and stands for three, until the first such day has gone by a minute at a time)
			need[d] = {}
			for i in range(d % 3, people.size(), 3):
				_foresee(i, d)
			one = 3.0
		var row := PackedFloat32Array()
		row.resize(144)
		for h: String in need[d]:
			var q: PackedFloat32Array = need[d][h]
			for k in 144:
				row[k] += q[k] * one
		_typical[wd] = row
		if one > 1.0:
			need.erase(d)
			if was != null:
				need[d] = was
	return _typical[wd]


func _from_barn(g: String, q: float) -> float:
	return _take_from(BARN.get(g, []), g, q)

const BARN := {"barley": ["tit.bin", "ward.barley", "kit.barley"], "butter": ["fro.butter", "tit.butter"], "tea_bricks": ["chr.tea", "tit.tea"], "salt": ["chr.salt", "tit.salt"], "fuelwood": ["ward.wood", "tit.wood"], "vegetables": ["ward.clamp", "tit.greens", "fro.greens"], "lamp_oil": ["tit.oil"], "incense": ["tit.incense"],
	"bark_paper": ["tit.paper", "fro.paper"], "pine_ink": ["tit.wares"], "cloth": ["tit.wares", "run.cloth", "hoist.low"], "yak_wool": ["tit.wool", "fro.cloth"], "brass": ["tit.wares"], "steel": ["tit.wares"], "reagents": ["tit.wares"], "glass": ["tit.wares"], "clockwork": ["res.clockwork"], "relic_seals": ["res.relicseals"]}


## something is made out of the barn's stock at once; -> how much of it came out
func _make_now(g: String, kg: float, from: Dictionary) -> float:
	for x: String in from:
		var have := 0.0
		for id: String in BARN.get(x, []):
			have += _stock(id, x)
		kg = minf(kg, have / float(from[x]))
	if kg <= 0.0:
		return 0.0
	for x: String in from:
		_book("consumed", x, _from_barn(x, kg * float(from[x])))
	_book("made", g, kg)
	return kg


## store, good, up to, so much a day, and out of what: what the attendants carry into the treasury
const LAID_BY := [["chr.paper", "bark_paper", 425.0, 9.0, ["tit.paper", "fro.paper"]], ["chr.books", "sutras", 50.0, 1.2, ["pre.books"]], ["chr.silk", "silk", 88.0, 1.8, ["tit.silk"]], ["chr.lenses", "lenses", 8.0, 0.25, ["res.lenses"]]]

func _coarse_day(d: int, h0: int, h1: int) -> void:
	var f := (h1 - h0) / float(DAY)
	var row := _sum_up(d)
	var eat := Vector3.ZERO
	for k in 3:
		for s in range(h0 / 30, ceili(h1 / 30.0)):
			eat[k] += row[48 * k + s]
	var got := _make_now("tsampa", eat.x, TSAMPA_IN)
	_book("consumed", "tsampa", got)
	sums["eaten"] = float(sums.get("eaten", 0.0)) + got
	if got < eat.x - 0.5:
		sums["short"] = float(sums.get("short", 0.0)) + eat.x - got
	_book("consumed", "butter_tea", _make_now("butter_tea", eat.y, TEA_IN))
	_book("consumed", "vegetables", _from_barn("vegetables", eat.z))
	var season := _season(d * DAY)
	var wd := posmod(d, 7)
	if wd != 3:
		var on := f * 7.0 / 6.0
		for q: Array in [["ward.wood", "fuelwood", 470.0], ["ward.clamp", "vegetables", GREENS[season]], ["ward.fruit", "dried_fruit", FRUIT[season]]]:
			_book("made", q[1], _put(q[0], q[1], float(q[2]) * on))
		for q: Array in [["the press", 26.0, ["ward.out", "pre.books"]], ["the scribes", 2.0, ["ward.out", "cat.scrolls", "sta.new"]], ["the looms", 3.3, ["tit.wares", "run.cloth"]], ["the clocks", 0.27, ["ward.out", "res.clockwork"]], ["the seals", 0.4, ["ward.out", "res.relicseals"]], ["the lenses", 0.12, ["res.lenses"]], ["the small Procrastinators", 0.045, ["ward.out", "res.minis"]]]:
			var w: Dictionary = WORKS[q[0]]
			var g: String = w["out"]
			var room := 0.0
			for id: String in q[2]:
				if stores.has(id):
					room += maxf(0.0, _room(id, g)) if id != "ward.out" else maxf(0.0, float(SELLS.get(g, 0.0)) * 1.1 - _stock(id, g))
			var in_: Dictionary = (w["in"] as Dictionary).duplicate()
			in_.erase("lenses")
			var kg := _make_now(g, minf(room, float(q[1]) * on), in_)
			for id: String in q[2]:
				if stores.has(id) and kg > 1e-9:
					kg -= _put(id, g, minf(kg, maxf(0.0, float(SELLS.get(g, 0.0)) * 1.1 - _stock(id, g))) if id == "ward.out" else kg)
			if kg > 1e-9:
				_book("exported", g, kg)
	for q: Array in LAID_BY:
		var lack := minf(minf(float(q[2]) - _stock(q[0], q[1]), float(q[3]) * f), KTownStore.room_for(stores[q[0]], q[1], KG_M3)) if stores.has(q[0]) else 0.0
		if lack > 0.0:
			_put(q[0], q[1], _take_from(q[4], q[1], lack))
	for q: Array in [["lamp_oil", 21.0], ["incense", 0.8], ["cloth", 0.7], ["butter", 2.4], ["fuelwood", 70.0]]:
		_book("consumed", q[0], _from_barn(q[0], float(q[1]) * f))
	# what happens at an hour
	var on_way := func(at: int) -> bool: return h0 < at and at <= h1
	if wd == 0 and on_way.call(720):
		if carts.is_empty() or int(carts[0]["day"]) != d:
			_carts_of(d)
		for t: Dictionary in carts:
			_load_cart(t)
			_empty_cart(t)
	if wd == 0 and on_way.call(960):
		for n in SACKS.size():
			if _once("back|%d|%d" % [d, n]):
				for g: String in BACK:
					_book("exported", g, _from_barn(g, float(BACK[g]) / SACKS.size()))
	for n in 2:
		var x := posmod(d - 5 + 28 * n, 56)
		if x == 49 and on_way.call(800) and not _done.has("in|%d|%d" % [d, n]):
			_m = d * DAY + 800
			_caravan_in(n)
			for g: String in (caravans[n]["load"] as Dictionary):
				var q: float = caravans[n]["load"][g]
				q -= _put({"salt": "tit.salt", "tea_bricks": "tit.tea", "lamp_oil": "tit.oil", "incense": "tit.incense", "saffron": "chr.saffron"}.get(g, "tit.wares"), g, q)
				q -= _put("ward.in", g, q) if q > 1e-9 else 0.0
				_book("spoiled", g, q)
			caravans[n]["load"] = {}
			var over := KTownMoney.balance(km, caravans[n]["coin"]) - 150.0
			if over > 0.0:
				_pay(caravans[n]["coin"], TREASURY, over, "the caravan's gain")
			elif over < 0.0:
				_pay(TREASURY, caravans[n]["coin"], -over, "the caravan's purse")
		elif x == 0 and on_way.call(860) and not _done.has("out|%d|%d" % [d, n]):
			_m = d * DAY + 860
			if caravans[n]["state"] != "loaded":
				for g: String in SELLS:
					caravans[n]["load"][g] = _take_from(["ward.out", "pre.books", "cat.scrolls", "res.relicseals", "res.clockwork", "res.minis", "ward.fruit", "tit.fruit", "tit.silk"], g, float(SELLS[g]))
				caravans[n]["state"] = "loaded"
			_caravan_out(n)
	if wd == 4 and on_way.call(1110):
		_wages(_paid.size())
	if wd == 5:
		for h in range(maxi(540, h0), mini(960, h1)):
			_sale(h, d * DAY + h)
		if on_way.call(1020):
			_takings(posmod(d, 91) == 5)
	_mint(TREASURY, OFFERING * (120.0 if wd == 6 else 42.0) * maxf(0.0, mini(960, h1) - maxi(480, h0)) / 480.0, "offerings in the Lamp Hall")
	_settle_gifts(d, h1)


## everything as full as it is at such an hour: the kitchen out of the barn, the halls out of the kitchen
func _level(booked: bool) -> void:
	for q: Array in LEVELS:
		var id: String = q[0]
		var g: String = q[1]
		if not stores.has(id) or stores[id]["zone"] in ["chronicle", "ward"] and id != "ward.barley" and id != "ward.stall" or id in ["run.out", "kit.hoist", "tit.salt", "tit.tea", "tit.oil", "tit.incense", "tit.wares"]:
			continue
		var lack := (float(q[2]) + float(q[3])) * 0.5 - _stock(id, g)
		if lack <= 0.0:
			continue
		var row: Array = []
		for s: String in q[4]:
			row.append_array(FOOT.get(g, []) if s in ["hoist", "run.in"] else [s])
		_put(id, g, _take_from(row, g, minf(lack, KTownStore.room_for(stores[id], g, KG_M3))))
	for h: String in halls:
		for k in 2:
			var ids: Array = halls[h][FOOD[k]]
			if ids.is_empty():
				continue
			var lack := wanted(h, k, _m, _until(h, k)) * 1.05 + 3.0 - _sum(ids, FOOD[k])
			if lack > 0.0:
				_fill(ids, FOOD[k], lack, booked, TSAMPA_IN if k == 0 else TEA_IN)
	_fill(["kit.flour", "kit.jar"], "tsampa", 470.0 - _sum(["kit.flour", "kit.jar"], "tsampa"), booked, TSAMPA_IN)
	if posmod(_m / DAY, 7) != 3:
		_fill(["kit.kettle"], "butter_tea", 200.0 - _stock("kit.kettle", "butter_tea"), booked, TEA_IN)
	var lack_greens := wanted("tab", 2, _m, _m + 300) - _sum(halls["tab"]["vegetables"], "vegetables")
	if lack_greens > 0.0:
		_put_among(halls["tab"]["vegetables"], "vegetables", _from_barn("vegetables", lack_greens))


func _fill(ids: Array, g: String, kg: float, booked: bool, from: Dictionary) -> void:
	var room := 0.0
	for id: String in ids:
		room += KTownStore.room_for(stores[id], g, KG_M3)
	kg = minf(kg, room)
	if kg <= 0.01:
		return
	if booked:
		kg = _make_now(g, kg, from)
	_put_among(ids, g, kg)
