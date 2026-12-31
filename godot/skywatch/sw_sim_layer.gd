class_name SkywatchSimLayer
extends Node3D
## Full Godot-Native Settlement Simulation, Subsidized Trade Economy & Physical Prop Layer for Skywatch (`res://skywatch.tscn`).
## Faithful GDScript twin of Krator's canonical simulation engine (`core/simulation/77-sim-*.js`, `PROPOSAL-ARDENT-JIMJAM.md`,
## `PLAN-MONEY.md`, `PLAN-PILGRIMS.md`, & `SCHEMA.md`):
## - `420` persistent named citizens across Priory halls, Mesa Basement vaults, havelis, townhouses, inns, gates & farmsteads
## - Royal Subsidy Lifeline (`Raja of Jimjam`), Southern Precision Guild Caravan (`Roketstad` & `Ardent`), Northern Frontier
##   Convoy (`Boatmurder` & `Sasquatch`), & Astrological Pilgrim Cohorts (`0` conjured crafts; strict `0.00` Ledger & Money residual!)
## - Walkable Sub-Observatory Mesa Basement (`sw_mesa_cliff_vault` ground-level cart dock + `3` undercroft vaults/workshops)
##   with embodied `Mesa Undercroft Porters` physically on/off-loading carts and carrying cargo up into the Mesa & Priory
## - Explicit physical Mass (`kg`), Bulk Density (`kg/m³`), Volume (`m³` / `L`), and Container/Building Storage Space Budgets
## - 1:1 Physical 3D Prop Representation (`SkywatchItemCatalog`) for all 23 goods, 2 currencies & 12 tools across containers
##   (hidden inside sealed storage when closed; visible on stalls, open docks, loaded carts/caravans, hands & when selected!).

const SkywatchTerrainFlora := preload("res://skywatch/sw_terrain_flora.gd")
const SkywatchCelestial := preload("res://skywatch/sw_celestial.gd")
const SkywatchItemCatalogScript := preload("res://skywatch/sw_item_catalog.gd")
const KCharPack := preload("res://krator/character/kchar_pack.gd")
const SkywatchBeds := preload("res://skywatch/sw_beds.gd")
const SkywatchTracks := preload("res://skywatch/sw_tracks.gd")
const SkywatchWays := preload("res://skywatch/sw_ways.gd")
const SkywatchInside := preload("res://skywatch/sw_inside.gd")
const SkywatchLadder := preload("res://skywatch/sw_ladder.gd")
const KratorDoorPeopleScript := preload("res://krator/kit_door_people.gd")
const KratorVehiclesLoaderScript := preload("res://krator/vehicles_loader.gd")
const KratorSimCrowdScript := preload("res://krator/sim_crowd.gd")
const KWheeled := preload("res://krator/wheeled.gd")
const KItems := preload("res://krator/items/kitems.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const KMoney := preload("res://krator/items/kmoney.gd")
const KTrade := preload("res://krator/items/ktrade.gd")
const KTownBooks := preload("res://krator/sim/town/ktown_books.gd")
const KTownGovern := preload("res://krator/sim/town/ktown_govern.gd")
const KTownSpoil := preload("res://krator/sim/town/ktown_spoil.gd")
const KTownMoney := preload("res://krator/sim/town/ktown_money.gd")
const KTownRota := preload("res://krator/sim/town/ktown_rota.gd")
const KTownCarry := preload("res://krator/sim/town/ktown_carry.gd")
const KTownNeeds := preload("res://krator/sim/town/ktown_needs.gd")
const KTownWork := preload("res://krator/sim/town/ktown_work.gd")
const KTownAbstract := preload("res://krator/sim/town/ktown_abstract.gd")
const KMover := preload("res://krator/kmover.gd")
const KTownWalk := preload("res://krator/sim/town/ktown_walk.gd")
const KTownStore := preload("res://krator/sim/town/ktown_store.gd")
const KTownPlaces := preload("res://krator/sim/town/ktown_places.gd")
const KTownTask := preload("res://krator/sim/town/ktown_task.gd")
## the mover's counts for this town (catch-ups: a rule that put someone somewhere with no way; warps)
var mover_book: Dictionary = {}
## Money (the owner, 2026-12-11; LORE.md, "Coinage is settled"): Jimjam's coin is the rupee, 12 to the Izani Talent.
## Households, tills and the Crown's purse for wages keep rupees; the Raja's treasury, the bazaar's merchant houses
## (who deal with the caravans) and the player keep Talents, changed at the money changers less their spread.
const RUPEES_PER_TALENT := 12.0
const MONEY_SPREAD := 0.03
const TILL_FLOAT_T := 2.5                  # what a till keeps back from the excise, Talents' worth
const SHOP_BUY_SHARE := 0.6
const DYAD_M := 1.15                        # how far apart two stand who talk
const DYAD_REACH_M := 2.8                  # who stand this near each other fall to talking (a step up, and a step back)
const TILL_EXCISE := 0.25                  # of a till's day's takings over its float: the Crown's excise
const TILL_KEEPER := 0.15                  # ... the keeper's household's share (the rest pays the merchant houses for the goods)                # what a shop pays for a good, of what it sells it for
const PLAYER_PURSE_T := 40.0               # the player's purse on arrival, Talents
const WORK_DAY_H := 9.0                    # the hours of a full day's work, for a wage by the hour (krator/sim/town/ktown_money.gd)
## WORK SKILLS on the job (KProgress.WORK_SKILLS; the owner, 2026-12-13: trades a gym cannot teach): a works' trade, by the
## first good its recipe makes. A worker's skill at it sets his pace there (WORK_PACE) and rises with the hours he works
## it, by the registry's growth.use rule slowed to an NPC's life (NPC_WORK_GAIN) (KCombatStats.skill_gain at use_per_s a world second, the stronger rule against
## his own level: KProgress.work_use's). Almanacs (the astronomers' reckoning) and poultices (medicine, a gym skill) are
## no work skill. Cloth is crafting while tailoring awaits the owner's word (KProgress: a proposal)
const WORK_TRADE := {
	"rice": "harvesting", "frostoat": "harvesting", "goldroot": "harvesting", "snowpotato": "harvesting", "ivanchai": "harvesting",
	"tea_leaves": "harvesting", "apricot": "harvesting", "cotton_bale": "harvesting", "charcoal_fuel": "harvesting",
	"birch_tar": "harvesting", "salt": "mining",
	"flatbread": "cooking", "spiced_chai": "cooking", "spirits": "cooking", "flour": "cooking",
	"fine_tools": "smithing", "brass_optics": "smithing", "cloth": "crafting", "palm_paper": "crafting",
}
## an NPC learns his trade true to life, far slower than the player (the owner, 2026-12-13: "npcs gain skill much much
## slower than pcs; theirs should be more true to life"): the player's rule x this. A full shift at 30 is about 0.02 a day,
## some 6 points a year there and fewer higher up: an apprentice is a journeyman (50) after five or six years, a master
## (80) after a working life. The registry's growth.npc_work.scale when it carries one (a PROPOSAL, like KProgress's)
static var NPC_WORK_GAIN: float = float((KGamePace.read("growth.npc_work", {"scale": 0.002}) as Dictionary).get("scale", 0.002))
## a worker's pace at his trade by his skill there: 0.6 at none, 1.0 at 50 (a journeyman), 1.4 at 100
const WORK_PACE_0 := 0.6
const WORK_PACE_K := 0.8
const WAGE_T := 0.35                       # a day's wage from the Crown, Talents' worth (paid in rupees)
const KNews := preload("res://krator/news.gd")
const KProgress := preload("res://krator/kprogress.gd")
const KUnrest := preload("res://krator/unrest.gd")
const KCrime := preload("res://krator/crime.gd")
const LAW_TAKE_M := 2.6                    # how near a store the player takes from it
const LAW_SEE_M := 14.0                    # how far off a taking is seen
const LAW_NEAR_M := 3.0                    # ... and this near it is seen whichever way they face
const LAW_SEE_COS := -0.17                 # they see what is within about 100 degrees of the way they face
const LAW_ANGRY_DISP := -20.0              # one whose own regard for the player is this low may take it back themselves
const LAW_PLAYER_STRENGTH := 40.0          # the player's strength here (for the bag, and for who is strong enough to seize)
const LAW_ARREST_M := 12.0                 # a guard at the place has the player if the player is this near
static var LAW_COME_MIN: float = KGamePace.game_min(720.0)   # sim minutes a guard keeps coming before the thief is called gone (12 real minutes)
const UNREST_PUSHBACK := 1.4               # Skywatch's own: a priory town on the Raja's subsidy is hard to tip
const UNREST_PLAZA := "sw_forecourt_plaza" # where the town stands to be heard
const UNREST_CROWD_SHARE: Array = [0, 0, 12, 22, 30]   # of a hundred, by stage: who stands before the Priory at dusk
const UNREST_STRIKE_SHARE := 15            # of a hundred workers, at strike: whose hands are down
const UNREST_DOLE_T := 0.6                 # the Priory's dole, talents a working hand, when its treasury can bear it
const PLAYER_STIR := 1.6                   # the player's talk against the Priory: this much pressure a day were the whole town to have it fresh
const PLAYER_CALM := 0.8                   # the player's talk for it: this much goodwill, the same way
const PLAYER_STIR_DISP := 40.0             # how a citizen must be disposed to the player to listen to each
const PLAYER_CALM_DISP := 50.0
const PLAYER_FAVOUR_DISP := 65.0
const PLAYER_FAVOUR := 0.12                # each of the Priory's hands looking away takes this much of its push back
const PLAYER_FAVOUR_MAX := 0.6
const PLAYER_FAVOUR_DAYS := 2.0
const PLAYER_DENIED_AT := 0.12             # the share of the town that has the player's talk when the Priory denies it
const NEWS_EVERY_MIN := 10.0               # townsfolk in company pass news on this often
const NEWS_STAPLES: Array = ["rice", "flatbread", "salt", "charcoal_fuel", "spiced_chai", "palm_paper"]
const NEWS_ABOUT: Array = ["raja", "day_keepers", "jimjam", "iron_republic", "frontier", "iziz", "historians", "skywatch"]
const NEWS_ACTS_DAYS := 6.0                # news of this town's stores moves a caravan's trade for this long after its home has it
## what each convoy lands here ("in") and takes away ("out") at its depot (as _execute_caravan_exchange has it)
const CARAVAN_TRADE: Dictionary = {
	"royal_subsidy": {"in": ["rice", "salt", "tea_leaves", "charcoal_fuel", "cotton_bale", "palm_paper"], "out": ["almanacs"]},
	"precision_guild": {"in": ["lens_blanks", "precision_parts", "fine_tools", "bronze_ingots", "charcoal_fuel"], "out": ["brass_optics", "qiviut_wool", "ancient_salvage", "poultice"]},
	"north_frontier": {"in": ["qiviut_wool", "ancient_salvage", "ivanchai", "salt"], "out": ["flatbread", "spiced_chai", "cloth"]},
	"izani_caravan": {"in": ["tea_leaves", "cotton_bale", "spirits", "rice"], "out": ["almanacs", "amber"]},
	"historian_courier": {"in": ["birch_tar", "amber", "placer_gold", "palm_paper"], "out": ["brass_optics", "almanacs"]},
}
## the production governor (krator/sim/town/ktown_govern.gd): each workshop works as hard as the town's use and a few
## days' cover ask, between a third of its full rate and half again over it. `least`: the shelf stock kept of a good
## nobody has asked for lately (the almanacs the pilgrims and the caravans come for)
const GOVERN := {"every": 60, "cover": 3.0, "ti": 1.5, "alpha": 0.3, "min": 0.3, "max": 1.5, "smooth": 2.0,
	"least": {"almanacs": 40.0, "brass_optics": 6.0, "poultice": 6.0, "cloth": 8.0, "fine_tools": 4.0}}
## what rots of a good's stock a night in the town's stores (krator/sim/town/ktown_spoil.gd; the households' larders
## keep theirs): brewed chai within days, bread in a fortnight, fruit and fresh roots in weeks, grain, leaf and cotton
## slowest; salt, metal, paper, cloth, glass, tar, amber and the almanacs never
const SPOIL := {"spiced_chai": 0.25, "flatbread": 0.06, "apricot": 0.04, "goldroot": 0.03, "snowpotato": 0.015,
	"poultice": 0.01, "flour": 0.004, "rice": 0.003, "frostoat": 0.003, "tea_leaves": 0.002, "ivanchai": 0.002,
	"cotton_bale": 0.002, "qiviut_wool": 0.001}
const PRICE_MEMORY_H := 72.0               # the town's sense of its usual stock of a good: an average over about this many hours
const PRICE_MIN := 0.7
const PRICE_MAX := 1.6
const PRICE_SHORT := 1.3                   # at this price and over a staple is short, and the town says so
const PRICE_GLUT := 0.8                    # at this and under it goes cheap

## the share of what a porter's strength carries freely that is a porter's load (the rest is the stair and the day)
const PORTER_LOAD_SHARE := 0.42
const HANDCART_TARE_KG := 70.0             # the hand cart itself
const CART_ROLLING := 0.07                 # a cart's drag on a made road, of its weight
## goods too heavy by the measure for one back, that two porters carry between them in a crate, as a litter is carried
const TEAM_GOODS: Array[String] = ["bronze_ingots", "precision_parts", "lens_blanks", "brass_optics"]
const TEAM_CRATE_GLB := "res://data/props/trade/container_slatted_crate.glb"
const TEAM_CRATE_TARE_KG := 14.0
const TEAM_LOAD_SHARE := 0.55              # of what the two can lift: they have a stair to climb with it
const TEAM_STAND_OFF := [0.38, 0.30]       # how far from the crate's end the mate stands, with it before her, and the lead, with it behind her
const TEAM_GRIP_H := 1.02                  # how high its handholds ride: at the waist, where her arms reach them
static var TEAM_LIFT_MIN: float = KGamePace.game_min(3.0)   # sim minutes the two stand with their hands on it as it comes up (3 s)
## the porters' dock, where they wait when there is nothing to carry, and how long a cart stands to be unloaded
const DOCK := "sw_mesa_cliff_vault"
const DOCK_DOOR := Vector3(-20.0, 4.52, 82.6)
## ... outside, round the corner from its door: on the paving between the stair to the terraces and the great stair, in their
## shade and open to the hearth, where no one's way through the town goes and no cart is ever put. The way out from there: by
## the ring's opening, round the foot of the stair, and by the aisle between the carts in their bays
const PORTER_REST_AT := Vector3(-6.4, 4.64, 80.6)
const PORTER_REST_WAY: Array[Vector3] = [PORTER_REST_AT, Vector3(-5.3, 4.64, 84.3), Vector3(-5.9, 4.64, 88.5)]
const BAY_AISLE_Z := 88.35
const GROUND_SITS: Array[String] = ["sit_crosslegged", "ual_sit_talk"]       # (there is nothing to sit on: KratorSimCrowd's on_ground)
static var CART_UNLOAD_MIN: float = 180.0 / KGamePace.town_m_per_min()     # a cart not unloaded by then, its drover shifts the rest himself: a porter comes back from 180 m off by then
## a caravan comes in of an afternoon, stays the night and is off the next morning (owner, 2026-12-01). Its day's trade
## is done in parts through the stay: as many as its several visits a day used to make, so the town is supplied as it was
const CARAVAN_ARRIVE_H: Array[float] = [13.5, 14.5, 15.5, 16.5, 17.5]
const CARAVAN_DEPART_H: Array[float] = [6.0, 6.4, 6.8, 7.2, 7.6]
const CARAVAN_EXCHANGES: Array[int] = [8, 7, 6, 6, 6]

# Regional Caravaneer & Pass-Teamster Outfit Roster (`peoples.json` -> `[people_id, tier_id, title, body_id, hold_spec]`).
const CART_DROVER_OUTFIT_ROSTER: Array = [
	["northern_pass_caravaneers", "royal_subsidy_purser", "Royal Subsidy Dock Purser", "mpfb_male", {"L": "abacus_ledger", "R": "lantern"}],
	["northern_pass_caravaneers", "cempu_yak_teamster", "Cempu Granary Yak-Teamster", "mpfb_male", {"R": "goad", "L": "feedbag"}],
	["northern_pass_caravaneers", "roketstad_optics_factor", "Roketstad Bonded Optics Factor", "mpfb_female", {"R": "brass_spyglass", "L": "abacus_ledger"}],
	["northern_pass_caravaneers", "serai_soda_factor", "Serai Soda-Pan Silk Factor", "mpfb_female", {"L": "salt_assay_scale", "R": "goad"}],
	["northern_pass_caravaneers", "pioneer_line_courier", "Pioneer Undercroft Relay Drover", "mpfb_male", {"R": "lantern", "L": "scroll"}],
	["northern_pass_caravaneers", "ardent_silk_guard", "Ardent Customs Convoy Drover", "mpfb_male", {"R": "msh_fell_lochaber_axe", "L": "ardent_bronze_horn"}],
	["northern_pass_caravaneers", "silent_moot_broker", "Silent-Moot Salt & Truce Broker", "mpfb_female", {"R": "cairn_truce_clapper", "L": "salt_assay_scale"}],
	["northern_pass_caravaneers", "matok_salvage_drover", "Boatmurder Alloy Freight Drover", "mpfb_male", {"R": "msh_bandit_hullcutter_boarding_axe", "L": "rivet_token_ring"}],
	["northern_pass_caravaneers", "leng_qiviut_outlander", "Leng Qiviut Bale Carrier", "mpfb_female", {"R": "msh_khaayken_spear", "L": "lantern"}],
	["northern_pass_caravaneers", "cut_contraband_smuggler", "Night-Pass Bonded Cask Runner", "mpfb_male", {"R": "goad", "L": "sack"}],
	["sasquatch", "scree_tooth_panner", "Sasquatch Tarn-Clan Trade Porter", "mpfb_male", {"R": "sack"}],
]
const CARAVAN_ESCORT_OUTFIT_ROSTER: Array = [
	[
		["northern_pass_caravaneers", "royal_subsidy_purser", "Raja's Crown Subsidy Purser", "mpfb_male", {"L": "abacus_ledger", "R": "lantern"}],
		["northern_pass_caravaneers", "cempu_yak_teamster", "Cempu Royal Stipend Teamster", "mpfb_female", {"R": "goad", "L": "feedbag"}],
		["northern_pass_caravaneers", "serai_soda_factor", "Serai Salt & Folio Factor", "mpfb_male", {"L": "salt_assay_scale", "R": "goad"}],
	],
	[
		["northern_pass_caravaneers", "roketstad_optics_factor", "Roketstad Precision Optics Factor", "mpfb_male", {"R": "brass_spyglass", "L": "abacus_ledger"}],
		["northern_pass_caravaneers", "ardent_silk_guard", "Ardent Free-Clan Brigandine Escort", "mpfb_female", {"R": "msh_fell_lochaber_axe", "L": "ardent_bronze_horn"}],
		["northern_pass_caravaneers", "pioneer_line_courier", "Pioneer Beacon-Line Courier", "mpfb_male", {"R": "lantern", "L": "scroll"}],
	],
	[
		["northern_pass_caravaneers", "leng_qiviut_outlander", "Leng Qiviut Pass Outlander", "mpfb_female", {"R": "msh_khaayken_spear", "L": "lantern"}],
		["northern_pass_caravaneers", "matok_salvage_drover", "Boatmurder Hull-Rivet Salvage Drover", "mpfb_male", {"R": "msh_bandit_hullcutter_boarding_axe", "L": "rivet_token_ring"}],
		["sasquatch", "hoar_wind_packer", "Sasquatch Tarn-Clan Qiviut Packer", "mpfb_male", {"L": "feedbag"}],
	],
	[
		["northern_pass_caravaneers", "serai_soda_factor", "Izani & Serai Spice Factor", "mpfb_male", {"L": "salt_assay_scale", "R": "goad"}],
		["catch_twins_caravaneers", "two_horns_guide", "Two-Horns Silk Pass-Master", "mpfb_female", {"R": "goad", "L": "lantern"}],
		["northern_pass_caravaneers", "cut_contraband_smuggler", "Erewhon Night-Pass Teamster", "mpfb_male", {"R": "goad", "L": "sack"}],
	],
	[
		["historians", "skywatch_visiting_scholar", "Oidong Nine-Stage Almanac Envoy", "mpfb_female", {"L": "abacus_ledger", "R": "scroll"}],
		["northern_pass_caravaneers", "silent_moot_broker", "Silent-Moot Truce-Quartz Broker", "mpfb_male", {"R": "cairn_truce_clapper", "L": "salt_assay_scale"}],
		["sasquatch", "bone_larch_elder", "Sasquatch Bone-Larch Truce Elder", "mpfb_male", {"R": "cairn_truce_clapper"}],
	],
]

const TARGET_POPULATION := 720
const NUM_CARTS := 22
const MAX_TIES_PER_CITIZEN := 14
## the one town pace (RECONCILE step 2, 2026-12-14; KGamePace's 72-minute day): metres a game minute at 1x. Until then the
## town ran a 24-hour day at 1x and walked 80 m a game minute; what a body does in the world (a lift, a wagon turned, a
## gap on the road) is set in world seconds or metres below, so it keeps its real length on the one clock
static var WALK_M_PER_MIN: float = KGamePace.town_m_per_min()                             # 1.43 m/s: 4.29
static var CART_M_PER_MIN: float = KGamePace.m_per_min(KGamePace.TOWN_CART_MPS)          # a laden beast's walk, 1.4 m/s
static var CARAVAN_M_PER_MIN: float = KGamePace.m_per_min(KGamePace.TOWN_CARAVAN_MPS)    # at the pace of those who walk with it
const WALK_EDGE_M := 3.0                    # over this much of a walk's ends one goes out to one's side of the way, or back in
const VEH_LANE_M := 1.35                    # a vehicle keeps this far right of the road's middle
const PIER_WAY := Vector3(-9.3, 4.52, 98.7)    # the road past the priory gate's west pier, to the freight apron
const VEH_FORE_M := 2.5                     # a vehicle is so long before its middle, with its beast (to the middle of the beast's breast),
const VEH_AFT_M := 0.8                      # ... and behind it;
const VEH_CLEAR_M := 1.7                    # ... two whose middle lines are this far apart are clear of each other (they are 1.4 m wide)
static var DRIVE_STEP_MIN: float = KGamePace.game_min(3.0)     # the traffic is worked out in steps of this (four metres of a cart's way)
static var DRIVE_JUMP_MIN: float = KGamePace.game_min(1800.0)  # ... unless the clock has gone on by more than this at once
static var CART_LOOK_MIN: float = KGamePace.game_min(2.4)      # one that sets out looks eight times this far on along the others' ways,
static var CARAVAN_LOOK_MIN: float = KGamePace.game_min(5.4)   # ... and seven times this far along a caravan's
const TURNS_IN_M := 24.0                    # one with less than this of its way before it is about to turn into its bay
const CROSSING_M := 7.5                     # a crossing of roads reaches so far from its middle
const WAGON_ROUND_M := 3.0                  # ... and so much further, for who comes up to it, where a caravan turns off
const BAY_ROW := 18                         # so many bays in a row by the road at a shop or a field
const DOCK_BAYS := 4                        # as many carts as the freight apron holds
const YARD_HOLDS := {"sw_mesa_cliff_vault": DOCK_BAYS, "sw_town_windmill": 4, "sw_almanac_print_shop": 3, "sw_nw_cedar_camp": 4,
	"sw_south_wayfarer_inn": 3, "sw_kraal_wheelwright": 3, "sw_yak_switch_corral": 3}      # as many carts as a yard holds that has few bays (_yard_open); no more are sent there
static var DRIVE_HELD_MIN: float = KGamePace.game_min(48.0)    # one waits this long for what stands in its way, and then squeezes by
const DRAWN_ON_M := 200.0                   # what drives nearer to the viewer than this is put on its way in every frame
const WAGON_GAP_M := 10.0                   # a caravan's wagons, one behind another on the road,
const WAGON_LOOK_M := 3.3                   # ... and a place on the road between them at every so many metres, which is theirs too,
const OUT_M := 16.0                         # so far a wagon drives as it comes round from where it stood on to the road
const WAGON_STAND_M := 6.0                  # ... and closed up where they stand
static var CART_GAP_MIN: float = 12.6 / CART_M_PER_MIN          # two carts leave a depot no nearer together than this (a dozen metres of road)
static var SWAY_PER_MIN: float = 0.85 / KGamePace.game_min(60.0)   # radians: who stands about somewhere sways round the middle of it once in seven minutes
static var TALK_TURN_MIN: float = KGamePace.game_min(30.0)     # of two who talk one speaks so long, and then the other
const CART_CAP_M3 := 0.85
const CART_CAP_KG := 320.0
# a caravan is six of the two-wheeled carts drawn for it (the donkey cart's 1.1 x 0.9 m bed, a load 0.86 m deep), each
# drawing what a yak or camel pulls (450 kg): what the six carry, no more (CARGO.md)
const CARAVAN_WAGONS := 6                  # a caravan's wagons; its load is shared out over them
const CARAVAN_ESCORTS := 3                 # its people: one walking by each of the first three wagons
const CARAVAN_CAP_M3 := 0.85 * CARAVAN_WAGONS
const CARAVAN_CAP_KG := 450.0 * CARAVAN_WAGONS
const HANDCART_CAP_M3 := 0.30              # a hand cart's box: 0.92 x 0.65 m inside, 0.50 m deep (drawn: _add_handcart_box)
# the beds the load is drawn on (godot/krator/CARGO.md): a load is never more than the bed physically takes in the
# good's own full-size parcels or stacks, so the sim and the picture cannot disagree
const CART_BED := {"bed": Vector2(1.1, 0.9), "height": 0.86}         # 0.85 m3 (CART_CAP_M3)
const HANDCART_BED := {"bed": Vector2(0.92, 0.65), "height": 0.50}   # 0.30 m3 (HANDCART_CAP_M3): the box drawn on its deck
const HANDCART_BOX_WALL := 0.035          # the box's side boards
const HANDCART_PULL_TIP_Y := 0.80          # pulled, the handles' ends are lifted to the puller's hands (the cart tips on its axle)
const HANDCART_TIP_RATE := 4.0             # how fast it tips up or settles back onto its handles (1/s)
const WAGON_BED := {"bed": Vector2(1.1, 0.9), "height": 0.86}         # 0.85 m3, the cart drawn: six make CARAVAN_CAP_M3
const WAGON_SECTIONS := 2                  # a wagon's bed in two strips across, a good to a strip
# what each convoy brings, by part of its stay (units, before the news moves it): its manifest is loaded at home, as
# much of it as its wagons take, and only that is landed (CARGO.md: no load the wagons cannot carry)
const ROYAL_PERIOD_DAYS := 7               # the royal supply caravan comes once a week (the owner, 2026-12-10)
const ROYAL_GOODS: Array[String] = ["rice", "salt", "tea_leaves", "charcoal_fuel", "cotton_bale", "palm_paper"]
const ROYAL_REQUEST_WEEKS := 2.2            # it is asked for what the next week and a margin need, less what the town holds
## Jimjam, the Raja's seat, as a town nobody is watching (the owner, 2026-12-11; krator/sim/town/ktown_abstract.gd):
## the royal stores and the quarter they feed, kept as books. The royal caravan's load is drawn from its stores (what
## they do not hold, it does not bring), and what the caravan takes from Skywatch lands there and is used there. Its
## stores hold what their mass and volume allow; its workshops are governed; its grain and leaf keep slowly.
const JIMJAM := {
	"id": "jimjam", "name": "Jimjam (the royal stores)", "people": 3000,
	"store": {"cap_kg": 60000.0, "cap_m3": 120.0},
	"use": {"rice": 0.08, "salt": 0.002, "tea_leaves": 0.004, "charcoal_fuel": 0.02, "cotton_bale": 0.001, "palm_paper": 0.001, "almanacs": 0.0005},
	"trades": {
		"rice_farms": {"workers": 150, "shift": "early", "out": {"rice": 0.25}},
		"salt_pans": {"workers": 25, "shift": "early", "out": {"salt": 0.05}},
		"tea_gardens": {"workers": 36, "shift": "early", "out": {"tea_leaves": 0.06}},
		"charcoal_burners": {"workers": 32, "shift": "day", "out": {"charcoal_fuel": 0.3}},
		"cotton_fields": {"workers": 18, "shift": "early", "out": {"cotton_bale": 0.04}},
		"palm_folio_makers": {"workers": 16, "shift": "day", "out": {"palm_paper": 0.04}},
	},
	"stock": {"rice": 960.0, "salt": 30.0, "tea_leaves": 50.0, "charcoal_fuel": 240.0, "cotton_bale": 14.0, "palm_paper": 14.0, "almanacs": 20.0},
	"spoil": {"rice": 0.003, "tea_leaves": 0.002, "cotton_bale": 0.002},
	"govern": {"cover": 4.0},
}
const TRADER_COME_PCT := 45                 # an independent caravan comes on about this share of days
const CARAVAN_IMPORTS: Dictionary = {
	"royal_subsidy": {"rice": 68.0, "salt": 16.0, "tea_leaves": 16.0, "charcoal_fuel": 22.0, "cotton_bale": 12.0, "palm_paper": 8.0},
	"precision_guild": {"lens_blanks": 8.0, "precision_parts": 7.5, "fine_tools": 12.0, "bronze_ingots": 14.0, "charcoal_fuel": 12.0},
	"north_frontier": {"qiviut_wool": 12.0, "ancient_salvage": 10.0, "ivanchai": 10.0, "salt": 8.0},
	"izani_caravan": {"tea_leaves": 12.0, "cotton_bale": 10.0, "spirits": 8.0, "rice": 32.0},
	"historian_courier": {"birch_tar": 10.0, "amber": 6.0, "placer_gold": 4.0, "palm_paper": 5.0},
}

const PHIL_ENTERTAINMENT_PLACES: Array[String] = [
	"sw_chai_tavern",
	"sw_rivet_yak_tavern",
	"sw_pilgrim_inn",
	"sw_north_teamster_serai",
	"sw_south_wayfarer_inn",
	"sw_caravanserai",
	"sw_spring_hammam",
	"sw_forecourt_plaza",
	"sw_shop_food",
	"sw_shop_spice",
	"sw_stall_0",
	"sw_stall_2",
	"sw_stall_8",
]

const WEEKDAYS: Array[String] = [
	"Sandē (Sun-Day)", "Mūndē (Moon-Day)", "Faiardē (Fire-Day)",
	"Vāttardē (Water-Day)", "Vuddē (Wood-Day)", "Gōlhdudē (Gold-Day)", "Ērthudē (Earth-Day)",
]

const NEED_KEYS: Array[String] = ["eat", "drink", "sleep", "socialize", "relax", "contemplate", "material"]
const NEED_RATES_PER_MIN: Dictionary = {
	"eat": 120.0 / 1440.0,
	"drink": 156.0 / 1440.0,
	"sleep": 106.0 / 1440.0,
	"socialize": 48.0 / 1440.0,
	"relax": 42.0 / 1440.0,
	"contemplate": 38.0 / 1440.0,
	"material": 24.0 / 1440.0,
}
## what an activity eases, a minute, once arrived (KTownNeeds.relieve; WORK's contemplation by role is _drift_needs_and_relief's)
const NEED_FILL: Dictionary = {
	"SLEEP": {"sleep": 0.52, "relax": 0.18},
	"EAT": {"eat": 2.6, "drink": 1.2, "socialize": 0.55},
	"DRINK": {"drink": 5.2, "relax": 0.65},
	"SOCIALIZE": {"socialize": 1.85, "relax": 0.65},
	"RELAX": {"relax": 1.90, "socialize": 0.45},
	"CONTEMPLATE": {"contemplate": 2.10, "relax": 0.50},
	"BUY": {"material": 2.40, "socialize": 0.65},
}

const FOOD_GOODS: Array[String] = [
	"rice", "frostoat", "snowpotato", "apricot", "flour", "flatbread", "spiced_chai", "ivanchai",
]
# a meal is eaten by weight: two dishes of MEAL_KG between them; a day's food is FOOD_KG_PER_DAY a head, and costs
# FOOD_T_PER_KG talents a kilogram at the shop (a good's unit is its sack or crate: rice 12 kg, flatbread 6 kg)
const MEAL_KG := 0.5
const FOOD_KG_PER_DAY := 1.4
const FOOD_T_PER_KG := 0.5
const SHOP_FOOD_DAYS := 3.0
const PANTRY_SEED_DAYS := 2.5               # a household's larder at the start                 # a shopper buys about this many days' food for the household
const SHOP_BAG_MAX_KG := 18.0               # ... no more than one pair of hands carries home
const ALL_GOODS: Array[String] = [
	"rice", "salt", "tea_leaves", "charcoal_fuel", "cotton_bale", "palm_paper",
	"lens_blanks", "precision_parts", "fine_tools", "bronze_ingots",
	"qiviut_wool", "ancient_salvage", "birch_tar", "ivanchai", "amber", "placer_gold", "spirits",
	"frostoat", "snowpotato", "apricot", "goldroot",
	"flour", "flatbread", "spiced_chai", "cloth", "poultice", "brass_optics", "almanacs",
]
const GOOD_LABELS: Dictionary = {
	"rice": "Lowland Rice",
	"salt": "Evaporite Salt",
	"tea_leaves": "Dried Tea & Spice",
	"charcoal_fuel": "Kiln Charcoal",
	"cotton_bale": "Raw Cotton Bale",
	"palm_paper": "Palm-Folio Reams",
	"lens_blanks": "Optical Lens Blanks",
	"precision_parts": "Roketstad Gears",
	"fine_tools": "Tempered Guild Tools",
	"bronze_ingots": "Cast Bronze Ingots",
	"qiviut_wool": "Qiviut Musk-Wool",
	"ancient_salvage": "Dam-Breach Salvage",
	"birch_tar": "Distilled Birch-Tar",
	"ivanchai": "Roasted Ivanchai",
	"amber": "Fossil Pine-Amber",
	"placer_gold": "Placer Gold Dust",
	"spirits": "Spiced Arrack & Spirits",
	"frostoat": "Frostoat Grain",
	"snowpotato": "Snowpotatoes",
	"apricot": "Sun-Apricots",
	"goldroot": "Goldroot Herb",
	"flour": "Milled Flour",
	"flatbread": "Tandoor Flatbread",
	"spiced_chai": "Spiced Chai",
	"cloth": "Kalamkari Cloth",
	"poultice": "Goldroot Poultice",
	"brass_optics": "Collimated Optics",
	"almanacs": "Sacred Almanacs",
}

const FIRST_NAMES_M: Array[String] = [
	"Arul", "Kavi", "Devraj", "Senthil", "Bala", "Maran", "Vikram", "Chotu", "Rajan", "Tariq",
	"Navin", "Pranav", "Kiran", "Harish", "Jayan", "Murugan", "Selvam", "Anand", "Dinesh", "Gopal",
	"Qasim", "Zafar", "Tenzin", "Lobsang", "Bao", "Chen", "Farid", "Ishan", "Madhav", "Nikhil",
	"Rohan", "Darshan", "Surya", "Karthik", "Vasanth", "Manoj", "Gautam", "varun", "Ramesh", "Ashwin",
]
const FIRST_NAMES_F: Array[String] = [
	"Meera", "Ananya", "Kavya", "Selvi", "Priya", "Lakshmi", "Nila", "Valli", "Devi", "Tara",
	"Roshni", "Revathi", "Malathi", "Indira", "Sita", "Padma", "Uma", "Deepa", "Kamala", "Shanti",
	"Yasmin", "Soraya", "Pema", "Dolma", "Mei", "Lin", "Zoya", "Asha", "Bhavana", "Chitra",
	"Saranya", "Nandini", "Gayathri", "Kalyani", "Radha", "Vasuki", "Janaki", "Amala", "Mythili", "Sudha",
]
const SURNAMES: Array[String] = [
	"Vān-Kāval", "Cempu", "Kōttai", "Mirkettu", "Sērai", "Gilhāsu", "Rūtthu", "Kauntu",
	"Pāsu", "Kilhnu", "Nādu", "Sundar", "Vēlu", "Tārā", "Qiblai", "Kalam",
	"Pettukār", "Jyōtisi", "Tanti", "Uppukār", "Mēsa", "Sūryavan", "Chakkara", "Vānavan",
]

var terrain: RefCounted = null
var citadel: RefCounted = null
var town: RefCounted = null
var celestial: RefCounted = null
var sim_crowd: Node3D = null
var item_catalog: RefCounted = null

# Core Simulation Registries
var places: Dictionary = {}          # place_id -> Dictionary
var place_ids: Array[String] = []
var warehouse_ids: Array[String] = []
## the places as records on the shared module (KTownPlaces, RECONCILE step 5): by act, open by the hours, nearest by
## the walk. Skywatch's place records are its own places (a place's `acts` is its `activities`)
var place_reg = KTownPlaces.new()
var _shops_by_good: Dictionary = {}  # good -> Array[String]
var nav_nodes: Dictionary = {}       # node_id -> {id, pos: Vector3, road: bool, snap: bool, edges: Array}
## the graph the routes run on (krator/sim/town/ktown_walk.gd): a node keyed by its nav id, tagged "road" where a cart may
## stand; an edge's kind "road" where a cart may go. nav_nodes keeps each node's record for its readers
var walk = KTownWalk.new(16.0)
## the one order book (KTownCarry, RECONCILE step 7a): a want "to|good" -> {to, g, kg, from, carrying, ...}, what a place
## lacks for a cart, a porter or a team to carry; planned afresh each hour (`_plan_hauls`, KTownCarry.want_most), a cart's
## load taken up on it (`take_up`) and landed (`landed`)
var haul_book: Dictionary = KTownCarry.book()
var _cart_reach_cache: Dictionary = {}
var _haul_from: Dictionary = {}      # good -> the stores and the works that make it, as far as a cart reaches them

var citizens: Array[Dictionary] = []
var households: Array[Dictionary] = []
var carts: Array[Dictionary] = []
var tools: Array[Dictionary] = []      # each tool of each citizen's kit: {id, kind, owner, side, at (place id), carrier}
var caravans: Array[Dictionary] = []
var _crossings: Array[Vector2] = []
var _round_at: Dictionary = {}                  # crossing -> whether caravans turn off there (_caravans_round)
var _ways_by: Array = []                        # where no bay by the road may be: [from, to, how near] (_in_a_way)
var _bays_ok: Dictionary = {}                   # "place|bay" -> whether a cart can stand there at all (_bay_stands)
var _arcs: Dictionary = {}                      # cart -> what it has still to drive of the arc out of its bay, or into one (_arc_of)
var _by: Dictionary = {}                        # what the vehicle last asked about goes by though it is in its way (_in_the_way)
var _drive_min: float = -1.0               # the minute the traffic is worked out to
var _drawn_min: float = -1.0               # ... and the minute that what drives was last drawn at, a frame or some further on
var _cart_last_out: Dictionary = {}        # place id -> the minute a cart last left it (the next leaves CART_GAP_MIN after)
var _bay_node_cache: Dictionary = {}
var storage_containers: Array[Dictionary] = []
var moot_slabs: Array[Dictionary] = []
var moot_active: bool = false
var moot_sasquatch_root: Node3D = null
var moot_sasquatch_actors: Array[Dictionary] = []
var _fauna_scene_cache: Node3D = null
var _fauna_proto_nodes: Dictionary = {}

# Simulation Clock, Royal Subsidy Money & Strict Zero-Residual Ledger
var sim_minute: float = 0.0
var _accum_min: float = 0.0
var inside: SkywatchInside = null          # the way indoors to the beds and the upper floors
const WG_WEST := Vector3(-43.5, 1.6, 142.0)           # where the water gates' guards stand
const WG_EAST := Vector3(41.5, 2.8, 161.5)
var door_people := KratorDoorPeopleScript.new()        # who opens the town's doors (`door_rig`: the scene's)
var door_rig: Dictionary = {}
var ways: SkywatchWays = null              # the stairs and bridges as they stand, under those who walk there
var _last_sky_abs_min: float = -1e9
var _last_hour_bucket: int = -1
var _last_day_bucket: int = -1
var imports_enabled: bool = true

## the town's books (krator/items/kmoney.gd: accounts in rupees and Talents); `money` keeps the ledger's totals in
## Talents' worth and the flows by kind
var kmoney: RefCounted = null
signal trade_requested(pid: String, keeper_idx: int)   # the player asked a shopkeeper to trade: the host opens its screen
var money: Dictionary = {
	"opening": 0.0,
	"in": 0.0,
	"out": 0.0,
	"subsidy_received": 0.0,
	"customs_received": 0.0,
	"export_revenue": 0.0,
	"pilgrim_revenue": 0.0,
	"import_bills_paid": 0.0,
}
var ledger: Dictionary = {
	"opening": {},
	"made": {},
	"imported": {},
	"exported": {},
	"consumed": {},
	"spoiled": {},
	"short": {},
}

var metrics: Dictionary = {
	"population": 0,
	"workers": 0,
	"dependants": 0,
	"homeless": 0,
	"route_failures": 0,
	"meals_eaten": 0,
	"cooked_meals": 0,
	"eaten_out": 0,
	"drinks_had": 0,
	"errands_completed": 0,
	"porter_hauls": 0,
	"goods_produced": 0.0,
	"almanacs_printed": 0.0,
	"cart_deliveries": 0,
	"caravan_trades": 0,
	"royal_subsidy_convoys": 0,
	"precision_guild_convoys": 0,
	"frontier_convoys": 0,
	"izani_convoys": 0,
	"historian_convoys": 0,
	"moot_slab_barters": 0,
	"marriages_formed": 0,
	"apprentices_graduated": 0,
	"active_pilgrims": 8,
	"mean_happiness": 82.0,
	"mean_efficiency": 1.0,
	"active_outdoor": 0,
	"embodied_rigged": 0,
	"embodied_multimesh": 0,
	"by_activity": {},
}
var daily_production: Dictionary = {}
var daily_consumption: Dictionary = {}

# Open-World 3D Embodiment Nodes
var citizens_mmi: MultiMeshInstance3D = null
var carts_mmi: MultiMeshInstance3D = null
var vehicles_loader: RefCounted = null
var vehicles_root: Node3D = null
var caravaneer_root: Node3D = null
var caravaneer_actors: Array[Dictionary] = []
var team_hauls: Array = []                 # [{lead, mate, good, qty, carried, node}]: two porters with a crate between them
var visitors: Array = []                   # a caravan's people in town while it stays: three a caravan, [vi * 3 + k]
var news: KNews = null                     # what is known in the town, who has heard it, and what has gone out with the caravans
var news_enabled: bool = true
var _last_news_bucket: int = -1
var _news_flags: Dictionary = {}           # local events already told of, and the day
var news_trade_enabled: bool = true        # the news moves what the caravans bring, take and pay
var unrest: KUnrest = null                 # the town's temper: how far up the bowl it sits, and why
var unrest_enabled: bool = true
signal law_said(title: String, body: String)   # what the law does to the player, for the host to show
var law: KCrime = null                     # the town's law (the isle demo's crime and punishment), and the player's standing with the town
var law_enabled: bool = true
var player_inv: KInventory = null          # the player's bag
var player_bag: Dictionary = {}            # good -> measures in it (on the town's books still)
var law_stolen: Array = []                 # [{good, qty, pid, key, m}]: taken and not given back
var law_cases: Array = []                  # [{guard, pid, at, odds, t0}]: a guard on his way
var law_wanted: bool = false
var law_returned: float = 0.0              # measures given back to their stores at the last arrest or seizure
var player_held_until: float = -1.0
var player_cell: Vector3 = Vector3.ZERO
var _law_next_look: float = 0.0
var _unrest_stage_i: int = 0
var _unrest_tone: float = 0.0              # the town's regard for the Raja, as last reckoned
var _unrest_calm: float = 0.0              # the goodwill the player's talk for the Priory has made
var _unrest_favours: Dictionary = {}       # citizen idx -> the minute that hand of the Priory stops looking away
var _unrest_hinder_set: float = 0.0        # what unrest_player_hinder set (a deed, not a favour)
var prices_enabled: bool = true            # a good's price moves with the town's stock of it
var govern_enabled: bool = true            # the workshops work to the town's use (GOVERN)
var spoil_enabled: bool = true             # perishables rot in the stores (SPOIL)
var books := KTownBooks.new(3)             # the goods books by the day (made, used, short, sent away, taken in, rotted)
var governor := KTownGovern.new(GOVERN)
var jimjam_enabled: bool = true            # the royal caravan draws on Jimjam's books (JIMJAM); off, it brings what is asked
var jimjam = null
var _price_ref: Dictionary = {}            # good -> the stock of it the town has lately been used to
var _price_fac: Dictionary = {}            # good -> its price now, as a multiple of the usual
var _porter_idx: Array = []                # the porters' citizen indices
var _team_crate_tpl: Node3D = null
var _team_crate_half := Vector3(0.45, 0.35, 0.3)
var storage_root: Node3D = null
var _cart_nodes: Array[Node3D] = []
var _caravan_wagon_nodes: Array = [] # Array[Array[Node3D]]
var _sec_cap_cache: Dictionary = {}  # "kind|section|good" -> units a container section takes
var _no_section: Dictionary = {}  # "place|source|good" -> times the sim wanted room for a good no container of the place takes
var _mmi_to_citizen_idx: PackedInt32Array = PackedInt32Array()
var _mmi_to_cart_idx: PackedInt32Array = PackedInt32Array()
var _slot_to_citizen: Dictionary = {}   # sim_crowd npc index -> citizen idx
var _citizen_to_slot: Dictionary = {}   # citizen idx -> sim_crowd npc index
var _last_pool_size: int = 0
var _pool_reassign_acc: float = 99.0
var _storage_sync_acc: float = 99.0
var _pose_eval_acc: float = 99.0
var _dialogue_refresh_acc: float = 99.0
var _sim_h_grid: PackedFloat32Array = PackedFloat32Array()
const _SIM_HX0: float = -260.0
const _SIM_HZ0: float = -200.0
const _SIM_HSTEP: float = 2.0
const _SIM_HNX: int = 261
const _SIM_HNZ: int = 371
var _selected_storage_idx: int = -1
var _current_sky_day: float = 44.0
var _current_sky_hour: float = 23.5
var _current_sky_state: Dictionary = {}


func setup_simulation(
	p_terrain: RefCounted,
	p_citadel: RefCounted,
	p_town: RefCounted,
	p_celestial: RefCounted,
	p_sim_crowd: Node3D,
	init_day: float,
	init_hour: float,
	init_sky_state: Dictionary = {}
) -> void:
	name = "SkywatchSimLayer"
	terrain = p_terrain
	citadel = p_citadel
	town = p_town
	celestial = p_celestial
	sim_crowd = p_sim_crowd
	_current_sky_day = init_day
	_current_sky_hour = init_hour
	_current_sky_state = init_sky_state

	for g_k: String in ALL_GOODS:
		daily_production[g_k] = 0.0
		daily_consumption[g_k] = 0.0

	vehicles_loader = KratorVehiclesLoaderScript.new()
	vehicles_loader.call("ensure_collection", "carts-sleds")
	vehicles_loader.call("ensure_collection", "catalog-props")
	vehicles_loader.call("ensure_collection", "resources")

	item_catalog = SkywatchItemCatalogScript.new()
	item_catalog.call("setup", vehicles_loader, citadel.get("mat_lib") if citadel != null else null)

	_bake_sim_height_grid()
	_build_nav_graph()
	ways = SkywatchWays.new()
	ways.setup((citadel.get("walkways") if citadel != null else []) + SkywatchInside.walkways())
	ways.floor_at = _floor_near
	ways.put_on(nav_nodes, ["st2_a", "st2_b", "st3_a", "st3_b"])
	ways.put_before(nav_nodes, nav_nodes.keys().filter(func(id: String) -> bool: return id.begins_with("min_br_in_")))
	_register_all_places()
	inside = SkywatchInside.new()
	inside.lay(nav_nodes, places, _link_nav.bind(false, false), "porch" in ((town.get("piece_marks") as Dictionary).get("jj_caravanserai#0", []) if town != null else []))
	_graph_of_nodes()
	_connect_places_to_nav()
	ways.lay(nav_nodes)
	_register_goods_as_items()
	_populate_village(TARGET_POPULATION)
	_build_social_and_family_graph()
	_spawn_economy_carts_and_caravans()
	_build_storage_containers()
	_seed_initial_stocks_within_budgets()
	_open_money()
	reset_ledger()
	_load_fauna_draft_beasts()
	_build_embodiment_multimeshes()
	_init_equinox_moot_slabs_and_sasquatch()
	_configure_sim_crowd_pool()

	jump_to_clock(init_day, fposmod(init_hour - 1.5, 24.0))
	step_minutes(90.0)
	jump_to_clock(init_day, init_hour)
	_sync_all_storage_containers(Vector3(-2.6, 6.0, 102.5), true)
	_update_embodiment(Vector3(-2.6, 6.0, 102.5), 0.016, true)


# ===========================================================================
# 1. MULTI-LEVEL 3D NAVIGATION GRAPH (INCLUDING MESA BASEMENT & FRONTIER PASS)
# ===========================================================================

func _add_nav_node(nid: String, pos: Vector3, is_road: bool = false, snap_terrain: bool = true) -> void:
	var p_use: Vector3 = pos
	if snap_terrain and terrain != null:
		p_use.y = float(terrain.height_at(pos.x, pos.z))
	if walk.id(nid) >= 0:
		metrics["nav_readded"] = int(metrics.get("nav_readded", 0)) + 1
	nav_nodes[nid] = {
		"id": nid,
		"pos": p_use,
		"road": is_road,
		"snap": snap_terrain,
		"edges": [],
	}
	walk.add(p_use, "road" if is_road else "", nid)


func _link_nav(a_id: String, b_id: String, road_ok: bool = false, snap_edge: bool = true, cost_mult: float = 1.0) -> void:
	if not nav_nodes.has(a_id) or not nav_nodes.has(b_id):
		return
	var na: Dictionary = nav_nodes[a_id] as Dictionary
	var nb: Dictionary = nav_nodes[b_id] as Dictionary
	var pa: Vector3 = na["pos"] as Vector3
	var pb: Vector3 = nb["pos"] as Vector3
	var dist: float = maxf(0.5, pa.distance_to(pb)) * cost_mult
	(na["edges"] as Array).append({"to": b_id, "cost": dist, "road": road_ok, "snap": snap_edge})
	(nb["edges"] as Array).append({"to": a_id, "cost": dist, "road": road_ok, "snap": snap_edge})
	walk.link(walk.id(a_id), walk.id(b_id), "road" if road_ok else "walk", dist, true)


## the graph the routes run on, made anew from the nodes as they stand once the stairs' ends are put on their treads (sw_ways.gd) and
## the rooms' own nodes are laid (sw_inside.gd: tagged "inside")
func _graph_of_nodes() -> void:
	walk = KTownWalk.new(16.0)
	for nid: String in nav_nodes:
		var n: Dictionary = nav_nodes[nid]
		walk.add(n["pos"] as Vector3, "inside" if n.has("inside") else "road" if bool(n["road"]) else "", nid)
	for a_id: String in nav_nodes:
		for e: Dictionary in (nav_nodes[a_id]["edges"] as Array):
			if a_id < str(e["to"]):                        # (an edge is on the list of both its nodes)
				walk.link(walk.id(a_id), walk.id(str(e["to"])), "road" if bool(e["road"]) else "walk", float(e["cost"]), true)


func _build_nav_graph() -> void:
	nav_nodes.clear()
	walk = KTownWalk.new(16.0)

	# A. Summit Observatory (+77.16 m) <-> Meridian (+53.02 m) <-> Orrery (+31.25 m) (`snap = false`)
	_add_nav_node("sum_dome", Vector3(0.0, 77.16, 4.8), false, false)
	_add_nav_node("sum_door", Vector3(0.0, 77.13, 13.4), false, false)
	_add_nav_node("st3_a", Vector3(11.5, 69.2, 11.2), false, false)
	_add_nav_node("st3_b", Vector3(16.0, 61.0, -1.0), false, false)
	_add_nav_node("mer_n", Vector3(-3.8, 53.02, -18.2), false, false)
	_add_nav_node("mer_w", Vector3(-18.4, 53.02, 2.0), false, false)
	_add_nav_node("mer_s", Vector3(0.0, 53.02, 19.0), false, false)
	_add_nav_node("mer_e", Vector3(18.4, 53.02, 2.0), false, false)
	_add_nav_node("st2_a", Vector3(-20.2, 45.8, -8.2), false, false)
	_add_nav_node("st2_b", Vector3(-20.5, 38.2, 7.6), false, false)
	_add_nav_node("orr_porch", Vector3(-8.5, 31.25, 20.2), false, false)
	_add_nav_node("orr_s", Vector3(0.0, 31.25, 21.8), false, false)
	_add_nav_node("orr_in", Vector3(0.0, 31.25, 9.5), false, false)

	_link_nav("sum_dome", "sum_door", false, false)
	_link_nav("sum_door", "st3_a", false, false, 1.15)
	_link_nav("st3_a", "st3_b", false, false, 1.15)
	_link_nav("st3_b", "mer_n", false, false, 1.15)
	_link_nav("mer_n", "mer_w", false, false)
	_link_nav("mer_w", "mer_s", false, false)
	_link_nav("mer_s", "mer_e", false, false)
	_link_nav("mer_e", "mer_n", false, false)
	_link_nav("mer_n", "st2_a", false, false, 1.15)
	_link_nav("st2_a", "st2_b", false, false, 1.15)
	_link_nav("st2_b", "orr_porch", false, false, 1.15)
	_link_nav("orr_porch", "orr_s", false, false)
	_link_nav("orr_s", "orr_in", false, false)

	# B. Natural Mesa Crown (`+28.03 m`) Cloister Ring & 7 Skybridges/Minarets
	# (round the Orrery's steps and its corners in every lane, and before the two lodges' doors: nearer in one went through them)
	var mesa_ring: Array = [
		["mesa_s", Vector3(0.0, 28.03, 34.0)],
		["mesa_sw", Vector3(-22.9, 28.03, 22.9)],
		["mesa_w", Vector3(-31.5, 28.03, 8.0)],
		["mesa_wn", Vector3(-31.3, 28.03, -6.5)],
		["mesa_nw", Vector3(-22.0, 28.03, -21.5)],
		["mesa_n", Vector3(0.0, 28.03, -33.6)],
		["mesa_ne", Vector3(22.3, 28.03, -22.3)],
		["mesa_en", Vector3(31.3, 28.03, -6.5)],
		["mesa_e", Vector3(31.5, 28.03, 8.0)],
		["mesa_se", Vector3(21.0, 28.03, 20.6)],
	]
	for mr_v: Variant in mesa_ring:
		var mra: Array = mr_v as Array
		_add_nav_node(str(mra[0]), mra[1] as Vector3, false, false)
	for mi_r: int in mesa_ring.size():
		var cur_k: String = str((mesa_ring[mi_r] as Array)[0])
		var nxt_k: String = str((mesa_ring[(mi_r + 1) % mesa_ring.size()] as Array)[0])
		_link_nav(cur_k, nxt_k, false, false)
	_link_nav("orr_s", "mesa_s", false, false)

	_add_nav_node("mesa_torana", Vector3(0.0, 28.03, 46.4), false, false)
	_link_nav("mesa_s", "mesa_torana", false, false)
	_add_nav_node("mesa_chief_door", Vector3(0.0, 28.10, -37.6), false, false)
	_add_nav_node("mesa_chief_in", Vector3(0.6, 28.16, -43.0), false, false)
	_link_nav("mesa_n", "mesa_chief_door", false, false)
	_link_nav("mesa_chief_door", "mesa_chief_in", false, false)
	_add_nav_node("mesa_tel_lunar", Vector3(41.5, 28.04, -14.0), false, false)
	_add_nav_node("mesa_tel_app", Vector3(47.5, 28.04, 21.0), false, false)
	_link_nav("mesa_en", "mesa_tel_lunar", false, false)
	_add_nav_node("mesa_es", Vector3(32.0, 28.03, 18.5), false, false)      # (between the east lodge and the cellar's stairwell)
	_link_nav("mesa_e", "mesa_es", false, false)
	_link_nav("mesa_es", "mesa_tel_app", false, false)

	if celestial != null and (celestial.get("minarets") is Array):
		var mins: Array = celestial.get("minarets") as Array
		for m_idx: int in mins.size():
			var md: Dictionary = mins[m_idx] as Dictionary
			var bpos: Vector3 = md["base_pos"] as Vector3
			var wspot: Vector3 = md.get("walk_station_pos", md["top_pos"]) as Vector3
			var dir_xz: Vector2 = Vector2(bpos.x, bpos.z).normalized()
			var br_in_id: String = "min_br_in_%d" % m_idx
			var br_out_id: String = "min_br_out_%d" % m_idx
			var sum_id: String = "min_top_%d" % m_idx
			_add_nav_node(br_in_id, Vector3(dir_xz.x * 56.0, 28.05, dir_xz.y * 56.0), false, false)
			_add_nav_node(br_out_id, Vector3(dir_xz.x * 110.5, bpos.y + 0.92, dir_xz.y * 110.5), false, false)
			_add_nav_node(sum_id, wspot, false, false)
			var best_mr: String = "mesa_n"
			var best_md: float = 1e9
			for mr_v2: Variant in mesa_ring + [["mesa_es", (nav_nodes["mesa_es"] as Dictionary)["pos"]]]:
				var mra2: Array = mr_v2 as Array
				if str(mra2[0]) in ["mesa_w", "mesa_e"]:      # (straight on from there it is through the lodge)
					continue
				var d2: float = (mra2[1] as Vector3).distance_to(Vector3(dir_xz.x * 56.0, 28.05, dir_xz.y * 56.0))
				if d2 < best_md:
					best_md = d2
					best_mr = str(mra2[0])
			_link_nav(best_mr, br_in_id, false, false)
			_link_nav(br_in_id, br_out_id, false, false, 1.1)
			_link_nav(br_out_id, sum_id, false, false, 1.35)

	# C. Rock-Cut Mesa Stairway, Hillside Live/Work Terraces (`+11.52 m` & `+19.12 m`), Sanctuary Bailey (`z = 50..168 m`) & Sub-Observatory Mesa Basement (`snap = false` underground!)
	_add_nav_node("stair_cleft_mid", Vector3(0.0, 16.3, 67.5), false, false)
	_add_nav_node("stair_cleft_low", Vector3(0.0, 11.52, 74.4), false, false)
	_add_nav_node("hearth_n", Vector3(0.0, 4.55, 85.0), false, false)
	_add_nav_node("hearth_w", Vector3(-6.8, 4.55, 91.0), false, false)
	_add_nav_node("hearth_e", Vector3(6.8, 4.55, 91.0), false, false)
	_add_nav_node("hearth_s", Vector3(0.0, 4.52, 98.3), true, false)       # (so far behind the gate that who keeps right clears its piers)
	_add_nav_node("hearth_cart_turn", Vector3(-20.0, 4.52, 99.5), true, false)
	_add_nav_node("undercroft_queue_s", Vector3(-20.0, 4.52, 90.5), true, false)
	_add_nav_node("undercroft_dock_out", Vector3(-20.0, 4.52, 82.6), true, false)
	_add_nav_node("undercroft_lower_hall", Vector3(-20.0, 4.52, 60.0), true, false)
	_add_nav_node("undercroft_ramp_bot", Vector3(-20.0, 4.52, 44.0), false, false)
	_add_nav_node("undercroft_ramp_top", Vector3(-20.0, 16.52, 20.6), false, false)
	_add_nav_node("undercroft_w", Vector3(-18.5, 16.52, 0.0), false, false)
	_add_nav_node("undercroft_n", Vector3(0.0, 16.52, -13.0), false, false)
	_add_nav_node("undercroft_e", Vector3(18.5, 16.52, 0.0), false, false)
	_add_nav_node("undercroft_stair_bot", Vector3(26.0, 16.52, 21.0), false, false)
	_add_nav_node("undercroft_stair_top", Vector3(26.0, 28.03, 41.2), false, false)

	# Stepped Hillside Live/Work Terraces (`+11.52 m` Porter/Factor Lodge & `+19.12 m` Optician Ateliers -> `+28.03 m` Mesa Crown)
	_add_nav_node("terrace_stair_bot", Vector3(-8.3, 4.52, 88.6), false, false)
	_add_nav_node("terrace1_e", Vector3(-8.3, 11.52, 74.2), false, false)
	_add_nav_node("terrace1_bridge", Vector3(-2.5, 11.52, 74.4), false, false)
	_add_nav_node("terrace1_prom", Vector3(-20.5, 11.52, 75.2), false, false)
	_add_nav_node("terrace1_in", Vector3(-20.5, 11.66, 69.5), false, false)
	_add_nav_node("terrace1_w", Vector3(-31.1, 11.52, 79.6), false, false)
	_add_nav_node("terrace2_w", Vector3(-31.1, 19.12, 63.8), false, false)
	_add_nav_node("terrace2_court", Vector3(-20.0, 19.12, 64.2), false, false)
	_add_nav_node("terrace2_in", Vector3(-20.0, 19.26, 57.8), false, false)
	_add_nav_node("terrace2_e", Vector3(-8.9, 19.12, 66.6), false, false)
	_add_nav_node("terrace2_top", Vector3(-8.9, 28.03, 46.4), false, false)

	# Mirror East Scarp Terraces (`+11.52 m` Folio-Scribes Lodge & `+19.12 m` Historian/Telegraph Atelier -> `+28.03 m` Mesa Crown)
	_add_nav_node("eter_stair_bot", Vector3(8.3, 4.52, 88.6), false, false)
	_add_nav_node("eter1_w", Vector3(8.3, 11.52, 74.2), false, false)
	_add_nav_node("eter1_bridge", Vector3(2.5, 11.52, 74.4), false, false)
	_add_nav_node("eter1_prom", Vector3(20.5, 11.52, 75.2), false, false)
	_add_nav_node("eter1_in", Vector3(20.5, 11.66, 69.5), false, false)
	_add_nav_node("eter1_e", Vector3(31.1, 11.52, 79.6), false, false)
	_add_nav_node("eter2_e", Vector3(31.1, 19.12, 63.8), false, false)
	_add_nav_node("eter2_court", Vector3(20.0, 19.12, 64.2), false, false)
	_add_nav_node("eter2_in", Vector3(20.0, 19.26, 57.8), false, false)
	_add_nav_node("eter2_w", Vector3(8.9, 19.12, 66.6), false, false)
	_add_nav_node("eter2_top", Vector3(8.9, 28.03, 46.4), false, false)

	_add_nav_node("stepwell_mid", Vector3(23.5, 4.10, 96.0), false, true)
	_add_nav_node("stepwell_kund", Vector3(33.4, 3.28, 98.5), false, true)
	_add_nav_node("priory_gate", Vector3(0.0, 4.52, 104.0), true, false)
	_add_nav_node("bridge_n", Vector3(0.0, 4.55, 110.5), true, false)
	_add_nav_node("bridge_c", Vector3(0.0, 4.55, 132.0), true, false)
	_add_nav_node("bridge_s", Vector3(0.0, 4.55, 153.5), true, false)
	_add_nav_node("arch_s", Vector3(0.0, 2.82, 166.5), true, false)

	_link_nav("mesa_torana", "stair_cleft_mid", false, false, 1.2)
	_link_nav("stair_cleft_mid", "stair_cleft_low", false, false, 1.15)
	_link_nav("stair_cleft_low", "hearth_n", false, false, 1.15)
	_link_nav("hearth_n", "hearth_w", false, false)
	_link_nav("hearth_n", "hearth_e", false, false)
	_link_nav("hearth_w", "hearth_s", false, false)
	_link_nav("hearth_e", "hearth_s", false, false)
	_link_nav("hearth_e", "stepwell_mid", false, true)
	_link_nav("stepwell_mid", "stepwell_kund", false, true)
	_link_nav("hearth_e", "eter_stair_bot", false, false)
	_link_nav("hearth_n", "eter_stair_bot", false, false)
	_link_nav("eter_stair_bot", "eter1_w", false, false, 1.15)
	_link_nav("eter1_w", "eter1_bridge", false, false)
	_link_nav("eter1_bridge", "stair_cleft_low", false, false)
	_link_nav("eter1_w", "eter1_prom", false, false)
	_link_nav("eter1_prom", "eter1_in", false, false)
	_link_nav("eter1_prom", "eter1_e", false, false)
	_link_nav("eter1_e", "eter2_e", false, false, 1.15)
	_link_nav("eter2_e", "eter2_court", false, false)
	_link_nav("eter2_court", "eter2_in", false, false)
	_link_nav("eter2_court", "eter2_w", false, false)
	_link_nav("eter2_w", "eter2_top", false, false, 1.15)
	_link_nav("eter2_top", "mesa_torana", false, false)
	_link_nav("eter2_top", "mesa_se", false, false)
	_link_nav("hearth_s", "priory_gate", true, false)
	_link_nav("hearth_s", "hearth_cart_turn", true, false)
	_add_nav_node("print_apron", Vector3(16.5, 4.52, 86.2), true, false)
	_add_nav_node("print_door", Vector3(21.2, 4.56, 83.2), false, false)
	_add_nav_node("print_in", Vector3(21.2, 4.60, 76.8), false, false)
	_link_nav("hearth_s", "print_apron", true, false)
	_link_nav("hearth_e", "print_door", false, false)
	_link_nav("print_apron", "print_door", false, false)
	_link_nav("print_door", "print_in", false, false)
	_link_nav("hearth_cart_turn", "undercroft_queue_s", true, false)
	_link_nav("undercroft_queue_s", "undercroft_dock_out", true, false)
	_link_nav("hearth_w", "terrace_stair_bot", false, false)
	_link_nav("hearth_n", "terrace_stair_bot", false, false)
	_link_nav("terrace_stair_bot", "undercroft_dock_out", false, false)
	_link_nav("terrace_stair_bot", "terrace1_e", false, false, 1.15)
	_link_nav("terrace1_e", "terrace1_bridge", false, false)
	_link_nav("terrace1_bridge", "stair_cleft_low", false, false)
	_link_nav("terrace1_e", "terrace1_prom", false, false)
	_link_nav("terrace1_prom", "terrace1_in", false, false)
	_link_nav("terrace1_prom", "terrace1_w", false, false)
	_link_nav("terrace1_w", "terrace2_w", false, false, 1.15)
	_link_nav("terrace2_w", "terrace2_court", false, false)
	_link_nav("terrace2_court", "terrace2_in", false, false)
	_link_nav("terrace2_court", "terrace2_e", false, false)
	_link_nav("terrace2_e", "terrace2_top", false, false, 1.15)
	_link_nav("terrace2_top", "mesa_torana", false, false)
	_link_nav("terrace2_top", "mesa_sw", false, false)
	_link_nav("undercroft_dock_out", "undercroft_lower_hall", true, false)
	_link_nav("undercroft_lower_hall", "undercroft_ramp_bot", false, false)
	_link_nav("undercroft_ramp_bot", "undercroft_ramp_top", false, false, 1.15)
	_link_nav("undercroft_ramp_top", "undercroft_w", false, false)
	_link_nav("undercroft_w", "undercroft_n", false, false)
	_link_nav("undercroft_n", "undercroft_e", false, false)
	_link_nav("undercroft_e", "undercroft_stair_bot", false, false)
	_link_nav("undercroft_stair_bot", "undercroft_stair_top", false, false, 1.15)
	_link_nav("undercroft_stair_top", "mesa_torana", false, false)
	# (round the parapet of its stairwell: straight there one walked over the open well)
	_add_nav_node("undercroft_stair_w", Vector3(22.4, 28.03, 41.4), false, false)
	_link_nav("undercroft_stair_top", "undercroft_stair_w", false, false)
	_link_nav("undercroft_stair_w", "mesa_se", false, false)

	_link_nav("priory_gate", "bridge_n", true, false)
	_link_nav("bridge_n", "bridge_c", true, false)
	_link_nav("bridge_c", "bridge_s", true, false)
	_link_nav("bridge_s", "arch_s", true, false)

	# D. Walled `Karavan-Peṭ` Street Grid (`x = -108..+108, z = 168..336`, `y = 2.8 m`):
	#    `road = true` vehicle corridors run ONLY along 100% unobstructed 12m+ avenues (`x = 0.0`, `x = ±96.0`, `z = 276.0`, `z = 174.8` NW Gate)!
	var main_zs: Array[float] = [175.0, 188.0, 204.0, 218.0, 234.0, 250.0, 263.0, 276.0, 294.0, 314.0, 328.0, 336.0]
	var prev_ms: String = "arch_s"
	for zi: int in main_zs.size():
		var mz: float = main_zs[zi]
		var nid_m: String = "tw_m_%d" % int(mz)
		_add_nav_node(nid_m, Vector3(0.0, 2.8, 329.5 if int(mz) == 328 else mz), true, true)
		_link_nav(prev_ms, nid_m, true, true)
		prev_ms = nid_m

	# Unobstructed `z = 276.0` West-East Gate Boulevard (`road = true`, `13.5 m` wide clear avenue!)
	var blvd_xs: Array[float] = [-108.0, -96.0, -84.0, -60.0, -34.0, -12.0, 0.0, 12.0, 34.0, 60.0, 84.0, 96.0, 108.0]
	var prev_b: String = ""
	for bx_v: float in blvd_xs:
		var bid: String = "tw_m_276" if absf(bx_v) < 0.1 else ("tw_r276_x%d" % int(roundf(bx_v)))
		if not nav_nodes.has(bid):
			_add_nav_node(bid, Vector3(bx_v, 2.8, 276.0), true, true)
		if prev_b != "":
			_link_nav(prev_b, bid, true, true)
		prev_b = bid

	# Unobstructed `x = -96.0` West Ring Road & `x = +96.0` East Ring Road (`road = true`, between `±84` houses & `±108` walls!)
	for side_x: int in [-96, 96]:
		var vzs: Array[float] = [174.8, 204.0, 238.0, 276.0, 314.0, 328.0]
		var prv_v: String = ""
		for vz_f: float in vzs:
			var vz_i: int = int(roundf(vz_f))
			var vid: String = "tw_r%d_x%d" % [vz_i, side_x]
			if not nav_nodes.has(vid):
				_add_nav_node(vid, Vector3(float(side_x), 2.8, 329.0 if vz_i == 328 else vz_f), true, true)
			if prv_v != "":
				_link_nav(prv_v, vid, true, true)
			prv_v = vid

	# NW Gate Vehicle Approach (`(-96, 174.8) <-> (-72, 174.8) <-> (-72, 162.0)` — 100% clear of buildings!)
	_add_nav_node("tw_r175_x-72", Vector3(-72.0, 2.8, 174.8), true, true)
	_link_nav("tw_r175_x-96", "tw_r175_x-72", true, true)

	# Pedestrian-only (`road = false`) neighborhood walkways so citizens reach every courtyard door cleanly without carts cutting through blocks!
	for ped_row: Array in [
		[175, [-72.0, -56.0, -34.0, 0.0, 34.0, 58.0, 96.0]],
		[204, [-96.0, -64.0, -34.0, 0.0, 34.0, 64.0, 96.0]],
		[314, [-96.0, -64.0, -34.0, 0.0, 34.0, 64.0, 96.0]],
		[328, [-96.0, -60.0, 0.0, 60.0, 96.0]],
	]:
		var prz: int = int(ped_row[0])
		var pxs: Array = ped_row[1] as Array
		var p_prev: String = ""
		for px_v: Variant in pxs:
			var px: float = float(px_v)
			var pid_n: String = ("tw_m_%d" % prz) if absf(px) < 0.1 else ("tw_r%d_x%d" % [prz, int(roundf(px))])
			if not nav_nodes.has(pid_n):
				_add_nav_node(pid_n, Vector3(px, 2.8, 329.0 if prz == 328 else float(prz)), false, true)
			if p_prev != "":
				_link_nav(p_prev, pid_n, false, true)
			p_prev = pid_n

	_add_nav_node("tw_serai_gate", Vector3(15.5, 2.8, 234.0), true, true)
	_add_nav_node("tw_serai_court", Vector3(41.5, 2.85, 234.0), true, false)
	_link_nav("tw_m_234", "tw_serai_gate", true, true)
	_link_nav("tw_serai_gate", "tw_serai_court", true, false)

	_add_nav_node("tw_tavern_porch", Vector3(-15.6, 2.80, 215.0), false, true)
	_add_nav_node("tw_tavern_door", Vector3(-19.1, 3.43, 215.0), false, false)
	_add_nav_node("tw_tavern_hall", Vector3(-27.2, 3.43, 215.5), false, false)
	_link_nav("tw_m_218", "tw_tavern_porch", false, true)
	_link_nav("tw_tavern_porch", "tw_tavern_door", false, false)
	_link_nav("tw_tavern_door", "tw_tavern_hall", false, false)

	_add_nav_node("tw_well_n", Vector3(-8.2, 2.8, 221.5), false, true)
	_link_nav("tw_m_218", "tw_well_n", false, true)
	_add_nav_node("tw_well_s", Vector3(9.2, 2.8, 283.5), false, true)
	_link_nav("tw_r276_x12", "tw_well_s", false, true)
	_add_nav_node("tw_well_w", Vector3(-91.5, 2.8, 268.0), false, true)
	_link_nav("tw_r276_x-96", "tw_well_w", false, true)
	_add_nav_node("tw_well_e", Vector3(92.0, 2.8, 268.0), false, true)
	_link_nav("tw_r276_x96", "tw_well_e", false, true)

	# (on the dry bank by each gate, inside the wall, from the bailey: the stream runs through the gate itself, 2 m deep)
	_add_nav_node("wg_west_in", WG_WEST, false, true)
	_link_nav("tw_r175_x-34", "wg_west_in", false, true)
	_add_nav_node("wg_east_in", WG_EAST, false, true)
	_link_nav("tw_r175_x34", "wg_east_in", false, true)

	# NW Forest Gate (`(-72, 168)`) -> Woodcutters' Camp, NW Windmill (around outside of NW Bastion!), *Silent Cairn Meadow* (`Mೌna-Santhai`) & Northern Frontier Trail!
	_add_nav_node("gate_nw_out", Vector3(-72.0, 2.75, 160.5), true, true)
	_add_nav_node("nw_corner_out", Vector3(-115.5, 2.45, 160.5), true, true)
	_add_nav_node("port_nw_forest", Vector3(-72.0, 2.45, 142.0), true, true)
	_add_nav_node("nw_wm_road", Vector3(-111.0, 2.40, 186.0), true, true)
	_add_nav_node("moot_pav", Vector3(-118.0, 2.50, 156.8), false, true)
	_add_nav_node("moot_aisle_n", Vector3(-135.0, 2.50, 143.5), false, true)
	_add_nav_node("moot_aisle_s", Vector3(-135.0, 2.50, 170.0), false, true)
	# (the trail's points but the first, which is the forest gate's, and the last, which is the port)
	var trail_ids: Array[String] = ["port_nw_forest", "n_trail_bridge_s", "n_trail_bridge_n", "n_pass_mid", "n_trail_w", "port_north_frontier"]
	for k_t: int in range(1, trail_ids.size()):
		var p_t: Vector2 = SkywatchTerrainFlora.N_TRAIL[k_t]
		_add_nav_node(trail_ids[k_t], Vector3(p_t.x, 3.0, p_t.y), true, true)
	_link_nav("tw_r175_x-72", "gate_nw_out", true, true)
	_link_nav("gate_nw_out", "port_nw_forest", true, true)
	_link_nav("gate_nw_out", "nw_corner_out", true, true)
	_link_nav("nw_corner_out", "nw_wm_road", true, true)
	_link_nav("port_nw_forest", "moot_pav", false, true)
	_link_nav("moot_pav", "moot_aisle_n", false, true)
	_link_nav("moot_aisle_n", "moot_aisle_s", false, true)
	_link_nav("moot_pav", "moot_aisle_s", false, true)
	for k_t: int in range(1, trail_ids.size()):
		_link_nav(trail_ids[k_t - 1], trail_ids[k_t], true, true)

	# E. Outlying West & East Agricultural Terraces (lanes at `x = ±164` sit cleanly between `±142` and `±188` fields/farmhouses!)
	var w_xs: Array[int] = [-124, -164, -204, -236]
	var prev_w: String = "tw_r276_x-108"
	for wx_i: int in w_xs:
		var wid: String = "farm_w_x%d" % wx_i
		_add_nav_node(wid, Vector3(float(wx_i), 2.2, 276.0), true, true)
		_link_nav(prev_w, wid, true, true)
		prev_w = wid
	for wz_f: Array in [["farm_w_z202", 204.0], ["farm_w_z232", 236.0], ["farm_w_z254", 256.0], ["farm_w_z298", 298.0]]:
		_add_nav_node(str(wz_f[0]), Vector3(-164.0, 2.2, float(wz_f[1])), true, true)
	_link_nav("farm_w_z202", "farm_w_z232", true, true)
	_link_nav("farm_w_z232", "farm_w_z254", true, true)
	_link_nav("farm_w_z254", "farm_w_x-164", true, true)
	_link_nav("farm_w_x-164", "farm_w_z298", true, true)
	_add_nav_node("farm_w_orchard", Vector3(-212.0, 2.2, 214.0), true, true)
	_link_nav("farm_w_z232", "farm_w_orchard", true, true)

	var e_xs: Array[int] = [124, 164, 204, 236]
	var prev_e: String = "tw_r276_x108"
	for ex_i: int in e_xs:
		var eid: String = "farm_e_x%d" % ex_i
		_add_nav_node(eid, Vector3(float(ex_i), 2.0, 276.0), true, true)
		_link_nav(prev_e, eid, true, true)
		prev_e = eid
	for ez_f: Array in [["farm_e_z198", 202.0], ["farm_e_z224", 236.0], ["farm_e_z254", 256.0], ["farm_e_z298", 298.0]]:
		_add_nav_node(str(ez_f[0]), Vector3(164.0, 2.0, float(ez_f[1])), true, true)
	_link_nav("farm_e_z198", "farm_e_z224", true, true)
	_link_nav("farm_e_z224", "farm_e_z254", true, true)
	_link_nav("farm_e_z254", "farm_e_x164", true, true)
	_link_nav("farm_e_x164", "farm_e_z298", true, true)
	_add_nav_node("farm_e_orchard", Vector3(212.0, 2.0, 214.0), true, true)
	_link_nav("farm_e_z224", "farm_e_orchard", true, true)

	# F. Royal Jimjam Pass Highway (`z = 336..522 m`), South *Pēṭṭai* Kraal (`z = 358`), & South-Highway Farm Benches (`z = 380.5, 418.5` north of farmhouses!)
	var hwy_zs: Array[int] = [348, 358, 372, 381, 392, 412, 419, 430, 456, 474, 500, 522]
	var prev_h: String = "tw_m_336"
	for hz_i: int in hwy_zs:
		var hzf: float = float(hz_i)
		var hid: String = "hwy_z%d" % hz_i
		_add_nav_node(hid, Vector3(SkywatchTerrainFlora.highway_center_x(hzf), SkywatchTerrainFlora.highway_elevation(hzf), hzf), true, true)
		_link_nav(prev_h, hid, true, true)
		prev_h = hid

	var hx392: float = SkywatchTerrainFlora.highway_center_x(392.0)
	_add_nav_node("sf_392_w1", Vector3(hx392 - 22.0, 1.0, 380.5), true, true)
	_add_nav_node("sf_392_w2", Vector3(hx392 - 54.0, 1.0, 380.5), true, true)
	_add_nav_node("sf_392_e1", Vector3(hx392 + 22.0, 1.0, 380.5), true, true)
	_add_nav_node("sf_392_e2", Vector3(hx392 + 56.0, 1.0, 380.5), true, true)
	_add_nav_node("sf_392_wm", Vector3(hx392 + 94.0, 1.0, 380.5), true, true)
	_link_nav("hwy_z381", "sf_392_w1", true, true)
	_link_nav("sf_392_w1", "sf_392_w2", true, true)
	_link_nav("hwy_z381", "sf_392_e1", true, true)
	_link_nav("sf_392_e1", "sf_392_e2", true, true)
	_link_nav("sf_392_e2", "sf_392_wm", true, true)

	var hx430: float = SkywatchTerrainFlora.highway_center_x(430.0)
	_add_nav_node("sf_430_w", Vector3(hx430 - 22.0, -1.2, 418.5), true, true)
	_add_nav_node("sf_430_e1", Vector3(hx430 + 22.0, -1.2, 418.5), true, true)
	_add_nav_node("sf_430_e2", Vector3(hx430 + 52.0, -1.2, 418.5), true, true)
	_link_nav("hwy_z419", "sf_430_w", true, true)
	_link_nav("hwy_z419", "sf_430_e1", true, true)
	_link_nav("sf_430_e1", "sf_430_e2", true, true)


## the node nearest a point, the climb weighed 3.5 a metre (a road node when `require_road`)
func _nearest_nav_node(pos: Vector3, require_road: bool = false) -> String:
	# (none of the rooms' own nodes: one comes to a house by its door)
	var i: int = walk.nearest(pos, ["road"] if require_road else ["road", ""], 3.5)
	return walk.key_of[i] if i >= 0 else ""


## the cheapest way between two nodes by their ids (krator/sim/town/ktown_walk.gd, cached by the pair); road_only keeps a
## cart to the roads, from the road nodes nearest its ends, and falls back on any way when the roads have none
func find_nav_route(src_node: String, dst_node: String, road_only: bool = false) -> Array[String]:
	if src_node == "" or dst_node == "" or not nav_nodes.has(src_node) or not nav_nodes.has(dst_node):
		return []
	if road_only:
		if not bool((nav_nodes[src_node] as Dictionary)["road"]):
			src_node = _nearest_nav_node((nav_nodes[src_node] as Dictionary)["pos"] as Vector3, true)
		if not bool((nav_nodes[dst_node] as Dictionary)["road"]):
			dst_node = _nearest_nav_node((nav_nodes[dst_node] as Dictionary)["pos"] as Vector3, true)
		if src_node == "" or dst_node == "":
			return []
	if src_node == dst_node:
		var single: Array[String] = [src_node]
		return single
	var ids: PackedInt32Array = walk.route_ids(walk.id(src_node), walk.id(dst_node), ["road"] if road_only else [])
	if ids.is_empty() and road_only:
		ids = walk.route_ids(walk.id(src_node), walk.id(dst_node))
	var out: Array[String] = []
	for k: int in ids:
		out.append(walk.key_of[k])
	return out


# ===========================================================================
# 2. PLACES REGISTRY + ARCHITECTURAL STORAGE VOLUME (`m³`) & MASS (`kg`) BUDGETS
# ===========================================================================

func _default_storage_budget_for_kind(kind_s: String, is_store: bool, beds: int) -> Vector2:
	# Returns Vector2(budget_m3, budget_kg) derived from architectural floor bay area × stack height × aisle factor!
	if is_store:
		match kind_s:
			"caravanserai":
				return Vector2(180.0, 72000.0)
			"warehouse":
				return Vector2(145.0, 64000.0)
			"workshop":
				return Vector2(72.0, 38000.0)
		return Vector2(120.0, 52000.0)
	match kind_s:
		"observatory", "library":
			return Vector2(14.0, 6500.0)
		"workshop":
			return Vector2(18.0, 9500.0)
		"shop":
			return Vector2(12.0, 5800.0)
		"stall":
			return Vector2(2.2, 1100.0)
		"inn", "tavern", "dormitory":
			return Vector2(15.0, 7200.0)
		"windmill", "forestry":
			return Vector2(14.0, 6800.0)
		"field", "orchard":
			return Vector2(4.2, 2100.0)
		"home", "farmhouse":
			return Vector2(3.6, 1600.0) if beds >= 14 else Vector2(2.0, 950.0)
		"civic", "guardpost":
			return Vector2(4.5, 2800.0)
	return Vector2(2.0, 1000.0)


func _add_place(spec: Dictionary) -> void:
	var pid: String = str(spec["id"])
	var door_p: Vector3 = spec["door"] as Vector3
	var spots_in: Array = spec.get("spots", []) as Array
	if spots_in.is_empty():
		spots_in = [door_p]
	var kind_s: String = str(spec.get("kind", "civic"))
	var is_store: bool = bool(spec.get("store", false))
	var beds_n: int = int(spec.get("beds", 0))
	var def_bud: Vector2 = _default_storage_budget_for_kind(kind_s, is_store, beds_n)
	var b_m3: float = float(spec.get("budget_m3", def_bud.x))
	var b_kg: float = float(spec.get("budget_kg", def_bud.y))
	var p: Dictionary = {
		"id": pid,
		"name": str(spec.get("name", pid)),
		"kind": kind_s,
		"pos": spec.get("pos", door_p) as Vector3,
		"door": door_p,
		"nav_id": str(spec.get("nav_id", "")),
		"indoor": bool(spec.get("indoor", false)),
		"walkable_interior": bool(spec.get("walkable_interior", false)),
		"subterranean": bool(spec.get("subterranean", false)),
		"spots": spots_in,
		# `[Vector3, yaw_rad]` for each drawn bed: the hall's own beds, then its sleeping loft's bunks (`sw_beds.gd`)
		"bed_spots": (spec.get("bed_spots", []) as Array) + SkywatchBeds.bed_spots(str(spec["id"])),
		"activities": spec.get("activities", []) as Array,
		"acts": [],                      # (KTownPlaces reads `acts`: the same Array as `activities`, set below)
		"hours": spec.get("hours", [0.0, 24.0]) as Array,
		"beds": beds_n,
		"rent_beds": int(spec.get("rent_beds", 0)),
		"rent_occ": 0,
		"rent_rate_talents": float(spec.get("rent_rate_talents", 0.20)),
		"residents": [],
		"mess": bool(spec.get("mess", false)),
		"pantry": {},
		"posts": spec.get("posts", []) as Array,
		"workers": [],
		"store": is_store,
		"stock": {},
		"shop": spec.get("shop", []) as Array,
		"recipe": spec.get("recipe", {}) as Dictionary,
		"budget_m3": b_m3,
		"budget_kg": b_kg,
		"container_cap_m3": b_m3,
		"container_cap_kg": b_kg,
		"container_indices": [],
	}
	p["acts"] = p["activities"]
	for g_k: String in ALL_GOODS:
		(p["stock"] as Dictionary)[g_k] = 0.0
	places[pid] = p
	place_ids.append(pid)
	if is_store:
		warehouse_ids.append(pid)


func _make_ring_spots(center: Vector3, rad: float, count: int, snap_t: bool = false) -> Array:
	var arr: Array = []
	for i: int in range(count):
		var a: float = TAU * float(i) / float(maxi(1, count)) + 0.25
		var sp := Vector3(center.x + cos(a) * rad, center.y, center.z + sin(a) * rad)
		if snap_t and terrain != null:
			sp.y = float(terrain.height_at(sp.x, sp.z))
		arr.append(sp)
	return arr


func _make_field_spots(center: Vector3, yaw_r: float) -> Array:
	var xf := Transform3D(Basis(Vector3.UP, yaw_r), center)
	var arr: Array = []
	for lx: float in [-8.5, -3.0, 3.0, 8.5]:
		for lz: float in [-5.5, 0.0, 5.5]:
			arr.append(xf * Vector3(lx, 0.46, lz))
	return arr


func _register_all_places() -> void:
	places.clear()
	place_ids.clear()
	warehouse_ids.clear()
	var y0: float = 2.8

	# --- A. Mesa Priory & Summit Observatory Landmarks (100% Import-Dependent Recipes: `palm_paper`, `lens_blanks`, `precision_parts`!) ---
	_add_place({
		"id": "sw_summit_observatory", "name": "Raja's Eye Summit Observatory", "kind": "observatory",
		"pos": Vector3(0.0, 77.16, 0.0), "door": Vector3(0.0, 77.13, 13.4), "nav_id": "sum_door",
		"indoor": true, "walkable_interior": true, "budget_m3": 9.0, "budget_kg": 4800.0,
		"spots": [Vector3(0.0, 77.16, 5.6), Vector3(-5.2, 77.16, 3.2), Vector3(5.2, 77.16, 3.2), Vector3(-3.8, 77.16, -3.6), Vector3(3.8, 77.16, -3.6)],
		"activities": ["WORK", "CONTEMPLATE"],
		"posts": [
			{"role": "Royal Eye Astronomer", "count": 6, "shift": "day", "tier": "skywatch_royal_eye", "people": "jimjam"},
			{"role": "Night-Watch Astronomer", "count": 5, "shift": "night", "tier": "skywatch_royal_eye", "people": "jimjam"},
		],
		"recipe": {"in": {"palm_paper": 0.09, "charcoal_fuel": 0.04, "lens_blanks": 0.02}, "out": {"almanacs": 0.36}, "per_hr": 1.0},
	})
	_add_place({
		"id": "sw_meridian_terraces", "name": "Meridian Court & Secondary Cupolas", "kind": "observatory",
		"pos": Vector3(0.0, 53.02, 0.0), "door": Vector3(-3.8, 53.02, -18.2), "nav_id": "mer_n",
		"indoor": false, "walkable_interior": true,
		"spots": [Vector3(-17.8, 53.02, -6.0), Vector3(-18.2, 53.02, 4.0), Vector3(17.8, 53.02, 6.0), Vector3(0.0, 53.02, 18.5)],
		"activities": ["WORK", "CONTEMPLATE", "RELAX"],
		"posts": [
			{"role": "Syzygy Heliographer", "count": 4, "shift": "day", "tier": "skywatch_heliographer", "people": "jimjam"},
			{"role": "Deep-Sky Observer", "count": 3, "shift": "night", "tier": "skywatch_ephemerist", "people": "jimjam"},
		],
	})
	_add_place({
		"id": "sw_orrery_rotunda", "name": "Grand Planetarium & Mechanical Orrery", "kind": "observatory",
		"pos": Vector3(0.0, 31.25, 0.0), "door": Vector3(0.0, 31.25, 21.8), "nav_id": "orr_s",
		"indoor": true, "walkable_interior": true, "budget_m3": 12.0, "budget_kg": 6200.0,
		"spots": _make_ring_spots(Vector3(0.0, 31.26, 0.0), 11.2, 8),
		"activities": ["WORK", "CONTEMPLATE", "SOCIALIZE"],
		"posts": [
			{"role": "Orrery Mechanician", "count": 5, "shift": "day", "tier": "school_wheel_horologer", "people": "jimjam"},
			{"role": "Nocturnal Clock-Keeper", "count": 2, "shift": "night", "tier": "astronomer_priest", "people": "jimjam"},
		],
		"recipe": {"in": {"precision_parts": 0.04, "palm_paper": 0.08}, "out": {"almanacs": 0.30}, "per_hr": 1.0},
	})
	_add_place({
		"id": "sw_scholars_residence", "name": "Kauntavan Hōlh — Scholars' Residence", "kind": "dormitory",
		"pos": Vector3(-40.5, 28.18, 8.0), "door": Vector3(-33.0, 28.05, 8.0), "nav_id": "mesa_w",
		"indoor": true, "walkable_interior": true, "beds": 47, "mess": true,
		"spots": [Vector3(-37.5, 28.18, 4.0), Vector3(-42.5, 28.18, 4.0), Vector3(-37.5, 28.18, 12.0), Vector3(-42.5, 28.18, 12.0), Vector3(-40.0, 28.18, 8.0)],
		"bed_spots": [
			[Vector3(-44.10, 28.74, 14.80), PI * 0.5],
			[Vector3(-44.10, 28.74, 11.70), PI * 0.5],
			[Vector3(-44.10, 28.74, 4.30), PI * 0.5],
			[Vector3(-44.10, 28.74, 1.20), PI * 0.5],
			[Vector3(-36.90, 28.64, 0.60), PI * 0.5],
		],
		"activities": ["SLEEP", "EAT", "DRINK", "RELAX", "SOCIALIZE"],
		"posts": [{"role": "Cloister Steward", "count": 4, "shift": "early", "tier": "cempu_villager", "people": "jimjam"}],
	})
	_add_place({
		"id": "sw_visitor_residence", "name": "Gestu-Van Hōlh — Visitors' Residence", "kind": "dormitory",
		"pos": Vector3(40.5, 28.18, 8.0), "door": Vector3(33.0, 28.05, 8.0), "nav_id": "mesa_e",
		"indoor": true, "walkable_interior": true, "beds": 36, "rent_beds": 8, "rent_rate_talents": 0.30, "mess": true,
		"spots": [Vector3(37.5, 28.18, 4.0), Vector3(42.5, 28.18, 4.0), Vector3(37.5, 28.18, 12.0), Vector3(42.5, 28.18, 12.0), Vector3(40.0, 28.18, 8.0)],
		"bed_spots": [
			[Vector3(44.10, 28.74, 1.20), -PI * 0.5],
			[Vector3(44.10, 28.74, 4.30), -PI * 0.5],
			[Vector3(44.10, 28.74, 11.70), -PI * 0.5],
			[Vector3(44.10, 28.74, 14.80), -PI * 0.5],
			[Vector3(36.90, 28.64, 15.40), -PI * 0.5],
		],
		"activities": ["SLEEP", "EAT", "DRINK", "RELAX", "SOCIALIZE"],
		"posts": [{"role": "Guest-Hall Warden", "count": 4, "shift": "early", "tier": "cempu_villager", "people": "jimjam"}],
	})
	_add_place({
		"id": "sw_ephemeris_library", "name": "Grand Ephemeris Library", "kind": "library",
		"pos": Vector3(-29.5, 28.18, -27.5), "door": Vector3(-23.5, 28.06, -20.5), "nav_id": "mesa_nw",
		"indoor": true, "walkable_interior": true, "budget_m3": 16.0, "budget_kg": 7600.0,
		"spots": [Vector3(-27.0, 28.18, -24.5), Vector3(-31.5, 28.18, -25.5), Vector3(-28.0, 28.18, -29.8), Vector3(-32.0, 28.18, -29.5), Vector3(-25.5, 28.18, -27.0)],
		"activities": ["WORK", "CONTEMPLATE", "RELAX"],
		"posts": [
			{"role": "Synodical Ephemerist", "count": 10, "shift": "day", "tier": "skywatch_ephemerist", "people": "jimjam"},
			{"role": "Visiting Historian Scribe", "count": 5, "shift": "day", "tier": "visiting_monk_scholar", "people": "historians"},
		],
		"recipe": {"in": {"palm_paper": 0.14, "charcoal_fuel": 0.04}, "out": {"almanacs": 0.48}, "per_hr": 1.0},
	})
	_add_place({
		"id": "sw_ceremonial_sanctuary", "name": "Sanctuary of the Six Moons", "kind": "sanctuary",
		"pos": Vector3(30.5, 28.18, -26.5), "door": Vector3(24.0, 28.06, -20.0), "nav_id": "mesa_ne",
		"indoor": true, "walkable_interior": true,
		"spots": [Vector3(27.8, 28.18, -24.0), Vector3(31.8, 28.18, -24.5), Vector3(29.0, 28.18, -28.5), Vector3(29.8, 28.18, -25.8)],
		"activities": ["WORK", "CONTEMPLATE", "SOCIALIZE"],
		"posts": [
			{"role": "Six-Moons Cantor-Priest", "count": 7, "shift": "day", "tier": "astronomer_priest", "people": "jimjam"},
			{"role": "Vigil Star-Priest", "count": 4, "shift": "night", "tier": "astronomer_priest", "people": "jimjam"},
		],
	})
	_add_place({
		"id": "sw_chief_astronomer_office", "name": "Mahā-Jyōtisa Kāryālaya — Chief Astronomer's Office & Chambers", "kind": "office",
		"pos": Vector3(0.0, 28.16, -44.0), "door": Vector3(0.0, 28.10, -38.2), "nav_id": "mesa_chief_in",
		"indoor": true, "walkable_interior": true, "beds": 1, "rent_beds": 0, "mess": true,
		"spots": [
			Vector3(0.90, 28.16, -46.65),
			Vector3(-1.10, 28.16, -42.85),
			Vector3(2.90, 28.16, -42.85),
			Vector3(1.20, 33.44, -43.80),
		],
		"bed_spots": [
			[Vector3(5.20, 34.00, -46.60), -PI * 0.5],
		],
		"activities": ["SLEEP", "EAT", "WORK", "CONTEMPLATE", "RELAX", "SOCIALIZE"],
		"posts": [
			{"role": "Royal Ephemeris Clerk", "count": 2, "shift": "day", "tier": "skywatch_ephemerist", "people": "jimjam"},
		],
	})
	_add_place({
		"id": "sw_mesa_telescopes", "name": "East Rim Lunar Synod Refractors", "kind": "observatory",
		"pos": Vector3(43.0, 28.04, -14.0), "door": Vector3(41.5, 28.04, -14.0), "nav_id": "mesa_tel_lunar",
		"spots": [Vector3(41.5, 28.04, -14.0), Vector3(40.2, 28.04, -12.2), Vector3(47.8, 28.04, 21.0), Vector3(46.2, 28.04, 19.2)],
		"activities": ["WORK", "CONTEMPLATE"],
		"posts": [
			{"role": "Terrace Refractor Observer", "count": 3, "shift": "day", "tier": "skywatch_heliographer", "people": "jimjam"},
			{"role": "Lunar Synod Watcher", "count": 3, "shift": "night", "tier": "skywatch_ephemerist", "people": "jimjam"},
		],
	})

	if celestial != null and (celestial.get("minarets") is Array):
		var mins_p: Array = celestial.get("minarets") as Array
		for m_i: int in mins_p.size():
			var md_p: Dictionary = mins_p[m_i] as Dictionary
			var wsp: Vector3 = md_p.get("walk_station_pos", md_p["top_pos"]) as Vector3
			_add_place({
				"id": str(md_p["id"]), "name": str(md_p["name"]), "kind": "minaret",
				"pos": wsp, "door": wsp, "nav_id": "min_top_%d" % m_i,
				"spots": [wsp, wsp + Vector3(0.6, 0.0, -0.5), wsp + Vector3(-0.6, 0.0, 0.5)],
				"activities": ["WORK", "CONTEMPLATE"],
				"posts": [
					{"role": "Minaret Alidade Watcher", "count": 1, "shift": "day", "tier": "skywatch_heliographer", "people": "jimjam"},
					{"role": "Nocturnal Horizon Sight-Keeper", "count": 1, "shift": "night", "tier": "astronomer_priest", "people": "jimjam"},
				],
			})

	# --- A2. Sub-Observatory Walkable Mesa Basement Warehouses, Ground-Level Cart Dock & Stepped Hillside Live/Work Terraces! ---
	_add_place({
		"id": "sw_mesa_cliff_vault",
		"name": "Mēsa Andar-Vōlhtu — Cliff-Foot Freight Dock & Royal Subsidy Vault",
		"kind": "warehouse",
		"pos": Vector3(-20.0, 4.52, 62.0), "door": Vector3(-20.0, 4.52, 82.6), "nav_id": "undercroft_dock_out",
		"indoor": true, "walkable_interior": true, "subterranean": true, "store": true, "beds": 0, "mess": false,
		"budget_m3": 165.0, "budget_kg": 76000.0,
		"spots": [
			Vector3(-22.4, 4.54, 65.0), Vector3(-17.6, 4.54, 65.0),      # (in the hall: beside the way in stand the gatehouse's wings)
			Vector3(-22.2, 4.54, 71.0), Vector3(-17.8, 4.54, 71.0),
			Vector3(-22.2, 4.54, 65.5), Vector3(-17.8, 4.54, 65.5),
			Vector3(-22.2, 4.54, 60.0), Vector3(-17.8, 4.54, 60.0),
			Vector3(-22.2, 4.54, 54.5), Vector3(-17.8, 4.54, 54.5),
			Vector3(-22.2, 4.54, 49.0), Vector3(-17.8, 4.54, 49.0),
		],
		"activities": ["WORK", "BUY"],
		"shop": ["rice", "salt", "charcoal_fuel", "palm_paper", "almanacs"],
		"posts": [
			{"role": "Mesa Undercroft Porter", "count": 6, "shift": "early", "tier": "pass_muleteer", "people": "jimjam"},
			{"role": "Mesa Undercroft Porter", "count": 4, "shift": "market", "tier": "pass_muleteer", "people": "jimjam"},
		],
	})
	_add_place({
		"id": "sw_hillside_porter_lodge",
		"name": "Andar-Kāval Hōlh — Hillside Factors' & Porters' Live/Work Terrace",
		"kind": "dormitory",
		"pos": Vector3(-20.5, 11.66, 68.4), "door": Vector3(-20.5, 11.56, 73.8), "nav_id": "terrace1_in",
		"indoor": true, "walkable_interior": true, "beds": 22, "rent_beds": 2, "rent_rate_talents": 0.22, "mess": true,
		"budget_m3": 14.0, "budget_kg": 6800.0,
		"spots": [
			Vector3(-23.9, 11.66, 71.5), Vector3(-17.1, 11.66, 71.5),
			Vector3(-20.5, 11.54, 78.2), Vector3(-13.2, 11.54, 78.2),
		],
		"bed_spots": [
			[Vector3(-27.00, 12.22, 65.30), 0.0],
			[Vector3(-24.00, 12.22, 65.30), 0.0],
			[Vector3(-17.00, 12.22, 65.30), 0.0],
			[Vector3(-14.00, 12.22, 65.30), 0.0],
			[Vector3(-26.90, 12.12, 70.80), 0.0],
			[Vector3(-14.10, 12.12, 70.80), 0.0],
		],
		"activities": ["SLEEP", "WORK", "EAT", "DRINK", "RELAX", "SOCIALIZE"],
		"posts": [
			{"role": "Vault Assay & Tally Factor", "count": 5, "shift": "day", "tier": "almanac_factor", "people": "jimjam"},
		],
	})
	_add_place({
		"id": "sw_hillside_artisan_ateliers",
		"name": "Gilhāsu-Shilpi Hōlh — Hillside Opticians' & Ephemeris Ateliers",
		"kind": "workshop",
		"pos": Vector3(-20.0, 19.26, 56.5), "door": Vector3(-20.0, 19.16, 61.8), "nav_id": "terrace2_in",
		"indoor": true, "walkable_interior": true, "beds": 16, "mess": true,
		"budget_m3": 16.0, "budget_kg": 7800.0,
		"spots": [
			Vector3(-24.2, 19.26, 58.2), Vector3(-15.8, 19.26, 59.7),
			Vector3(-20.0, 19.14, 67.2), Vector3(-15.5, 19.14, 69.5),
		],
		"bed_spots": [
			[Vector3(-26.30, 19.82, 53.60), 0.0],
			[Vector3(-23.40, 19.82, 53.60), 0.0],
			[Vector3(-16.60, 19.82, 53.60), 0.0],
			[Vector3(-13.70, 19.82, 53.60), 0.0],
		],
		"activities": ["SLEEP", "WORK", "EAT", "RELAX", "CONTEMPLATE"],
		"posts": [
			{"role": "Hillside Ephemeris Optician", "count": 5, "shift": "day", "tier": "school_eye_optician", "people": "jimjam"},
		],
		"recipe": {
			"in": {"lens_blanks": 0.05, "precision_parts": 0.04, "palm_paper": 0.05},
			"out": {"brass_optics": 0.14, "almanacs": 0.16},
			"per_hr": 1.0,
		},
	})
	_add_place({
		"id": "sw_east_scribe_terrace",
		"name": "Patti-Ezhutthu Hōlh — East Scarp Folio-Scribes' & Engravers' Lodge",
		"kind": "dormitory",
		"pos": Vector3(20.5, 11.66, 68.4), "door": Vector3(20.5, 11.56, 73.8), "nav_id": "eter1_in",
		"indoor": true, "walkable_interior": true, "beds": 22, "rent_beds": 2, "rent_rate_talents": 0.22, "mess": true,
		"budget_m3": 14.0, "budget_kg": 6800.0,
		"spots": [
			Vector3(17.1, 11.66, 71.5), Vector3(23.9, 11.66, 71.5),
			Vector3(20.5, 11.54, 78.2), Vector3(13.2, 11.54, 78.2),
		],
		"bed_spots": [
			[Vector3(14.00, 12.22, 65.30), 0.0],
			[Vector3(17.00, 12.22, 65.30), 0.0],
			[Vector3(24.00, 12.22, 65.30), 0.0],
			[Vector3(27.00, 12.22, 65.30), 0.0],
			[Vector3(14.10, 12.12, 70.80), 0.0],
			[Vector3(26.90, 12.12, 70.80), 0.0],
		],
		"activities": ["SLEEP", "WORK", "EAT", "DRINK", "RELAX", "SOCIALIZE"],
		"posts": [
			{"role": "Folio Woodblock Engraver", "count": 6, "shift": "day", "tier": "skywatch_ephemerist", "people": "jimjam"},
		],
	})
	_add_place({
		"id": "sw_historian_telegraph_atelier",
		"name": "Kāla-Tanti Hōlh — Historian Archive Cell & Pioneers Telegraph Repeater",
		"kind": "workshop",
		"pos": Vector3(20.0, 19.26, 56.5), "door": Vector3(20.0, 19.16, 61.8), "nav_id": "eter2_in",
		"indoor": true, "walkable_interior": true, "beds": 16, "mess": true,
		"budget_m3": 14.0, "budget_kg": 7200.0,
		"spots": [
			Vector3(16.0, 19.26, 59.7), Vector3(24.0, 19.26, 59.7),
			Vector3(20.0, 19.14, 68.2), Vector3(15.5, 19.14, 69.5),
		],
		"bed_spots": [
			[Vector3(13.70, 19.82, 53.60), 0.0],
			[Vector3(16.60, 19.82, 53.60), 0.0],
			[Vector3(23.40, 19.82, 53.60), 0.0],
			[Vector3(26.30, 19.82, 53.60), 0.0],
		],
		"activities": ["SLEEP", "WORK", "EAT", "RELAX", "CONTEMPLATE"],
		"posts": [
			{"role": "Longsong Archive Chronicler", "count": 4, "shift": "day", "tier": "visiting_monk_scholar", "people": "historians"},
			{"role": "Pioneers Heliograph Signaller", "count": 3, "shift": "late", "tier": "skywatch_heliographer", "people": "jimjam"},
		],
	})
	_add_place({
		"id": "sw_mesa_salt_relic_vault",
		"name": "Uppu-Rēlikku Vōlhtu — Bonded Salt-Bond & Relic Assay Alcove",
		"kind": "workshop",
		"pos": Vector3(-27.4, 4.54, 61.0), "door": Vector3(-20.0, 4.54, 61.0), "nav_id": "undercroft_lower_hall",
		"indoor": true, "walkable_interior": true, "subterranean": true,
		"budget_m3": 24.0, "budget_kg": 14000.0,
		"spots": [Vector3(-26.2, 4.54, 58.5), Vector3(-26.2, 4.54, 63.5)],
		"activities": ["WORK", "BUY"],
		"shop": ["salt", "amber", "placer_gold", "ancient_salvage"],
		"posts": [{"role": "Salt-Bond & Relic Assayer", "count": 4, "shift": "day", "tier": "almanac_factor", "people": "jimjam"}],
	})
	_add_place({
		"id": "sw_mesa_optics_cellar",
		"name": "Andar-Hōlh Gilhāsu-Vōrk — Sub-Observatory Lens & Clockwork Vault",
		"kind": "workshop",
		"pos": Vector3(-19.0, 16.54, 0.0), "door": Vector3(-18.5, 16.54, 0.0), "nav_id": "undercroft_w",
		"indoor": true, "walkable_interior": true, "subterranean": true, "store": true,
		"budget_m3": 68.0, "budget_kg": 38000.0,
		"spots": [
			Vector3(-17.2, 16.54, -3.2), Vector3(-17.2, 16.54, 3.2),
			Vector3(-23.4, 16.54, -4.5), Vector3(-23.4, 16.54, 4.5),
			Vector3(-13.5, 16.54, -4.5), Vector3(-13.5, 16.54, 4.5),
			Vector3(-20.5, 16.54, -14.0), Vector3(-20.5, 16.54, 14.0),
		],
		"activities": ["WORK", "BUY"],
		"shop": ["brass_optics", "fine_tools"],
		"posts": [{"role": "Subterranean Lens-Collimator", "count": 6, "shift": "day", "tier": "calamine_smith", "people": "jimjam"}],
		"recipe": {
			"in": {"lens_blanks": 0.12, "precision_parts": 0.10, "bronze_ingots": 0.10, "charcoal_fuel": 0.08},
			"out": {"brass_optics": 0.34},
			"per_hr": 1.0,
		},
	})
	_add_place({
		"id": "sw_mesa_almanac_depository",
		"name": "Lōng-Kauntu Vōlhtu — Subterranean Almanac Press & Bullion Vault",
		"kind": "warehouse",
		"pos": Vector3(0.0, 16.54, -13.2), "door": Vector3(0.0, 16.54, -13.0), "nav_id": "undercroft_n",
		"indoor": true, "walkable_interior": true, "subterranean": true, "store": true,
		"budget_m3": 74.0, "budget_kg": 44000.0,
		"spots": [
			Vector3(-3.2, 16.54, -11.6), Vector3(3.2, 16.54, -11.6),
			Vector3(-5.0, 16.54, -16.8), Vector3(5.0, 16.54, -16.8),
			Vector3(0.0, 16.54, -9.2), Vector3(-7.5, 16.54, -10.8),
			Vector3(7.5, 16.54, -10.8), Vector3(0.0, 16.54, -16.8),
		],
		"activities": ["WORK", "CONTEMPLATE", "BUY"],
		"shop": ["almanacs", "palm_paper"],
		"posts": [{"role": "Undercroft Almanac Binder", "count": 5, "shift": "day", "tier": "almanac_factor", "people": "jimjam"}],
		"recipe": {"in": {"palm_paper": 0.14, "charcoal_fuel": 0.04}, "out": {"almanacs": 0.40}, "per_hr": 1.0},
	})
	_add_place({
		"id": "sw_mesa_provisions_cellar",
		"name": "Mēsa Dippu Stōr — Priory Deep Reserve Granary & Cold Cellar",
		"kind": "warehouse",
		"pos": Vector3(19.0, 16.54, 0.0), "door": Vector3(18.5, 16.54, 0.0), "nav_id": "undercroft_e",
		"indoor": true, "walkable_interior": true, "subterranean": true, "store": true,
		"budget_m3": 118.0, "budget_kg": 56000.0,
		"spots": [
			Vector3(12.5, 16.54, -15.0), Vector3(12.5, 16.54, -4.5), Vector3(12.5, 16.54, 0.0),
			Vector3(12.5, 16.54, 4.5), Vector3(12.5, 16.54, 15.0), Vector3(18.5, 16.54, -14.5),
			Vector3(20.6, 16.54, -5.0), Vector3(20.6, 16.54, 0.0), Vector3(20.6, 16.54, 5.0),
			Vector3(18.5, 16.54, 14.5), Vector3(24.0, 16.54, -14.5), Vector3(24.0, 16.54, 14.5),
		],
		"activities": ["WORK", "BUY"],
		"shop": ["rice", "frostoat", "flour", "snowpotato", "apricot", "cloth"],
		"posts": [{"role": "Deep-Cellar Tally-Keeper", "count": 4, "shift": "early", "tier": "cempu_villager", "people": "jimjam"}],
	})

	# --- B. Enclosed Sanctuary Forecourt, Sacred Hearth & Contact-Spring Stepwell Kund ---
	_add_place({
		"id": "sw_forecourt_plaza", "name": "Sacred Hearth Fire-Court", "kind": "sacred_plaza",
		"pos": Vector3(0.0, 4.55, 91.0), "door": Vector3(0.0, 4.55, 85.5), "nav_id": "hearth_n",
		"spots": _make_ring_spots(Vector3(0.0, 4.58, 91.0), 6.2, 10),
		"activities": ["WORK", "SOCIALIZE", "RELAX", "CONTEMPLATE"],
		"posts": [{"role": "Sacred Hearth Fire-Keeper", "count": 4, "shift": "late", "tier": "oracle_attendant", "people": "jimjam"}],
	})
	_add_place({
		"id": "sw_stepwell_kund", "name": "Contact-Spring Stepwell Kund", "kind": "well",
		"pos": Vector3(38.0, 3.25, 98.5), "door": Vector3(33.4, 3.28, 98.5), "nav_id": "stepwell_kund",
		"spots": [Vector3(32.2, 3.28, 97.2), Vector3(32.2, 3.28, 99.8), Vector3(34.5, 3.25, 95.8), Vector3(34.5, 3.25, 101.2)],
		"activities": ["DRINK", "RELAX", "SOCIALIZE"],
	})
	_add_place({
		"id": "sw_almanac_print_shop", "name": "Raja-Panycāngga Mudhrana-Shālā — Royal Almanac Print Shop", "kind": "workshop",
		"pos": Vector3(21.2, 4.60, 76.2), "door": Vector3(21.2, 4.56, 82.6), "nav_id": "print_in",
		"indoor": true, "walkable_interior": true, "beds": 0, "rent_beds": 0,
		"budget_m3": 18.0, "budget_kg": 9500.0,
		"spots": [Vector3(17.4, 4.60, 75.8), Vector3(21.4, 4.60, 75.2), Vector3(25.2, 4.60, 76.0)],
		"activities": ["WORK", "BUY"],
		"shop": ["almanacs"],
		"posts": [
			{"role": "Master Block-Printer", "count": 2, "shift": "day", "tier": "almanac_factor", "people": "jimjam"},
			{"role": "Almanac Folio-Binder", "count": 1, "shift": "day", "tier": "almanac_factor", "people": "jimjam"},
		],
		"recipe": {"in": {"palm_paper": 0.22, "charcoal_fuel": 0.05}, "out": {"almanacs": 0.55}, "per_hr": 1.0},
	})

	# --- C. Walled `Karavan-Peṭ` Civic, Hospitality, Warehouses, Wells, Shops & Bazaar Stalls ---
	_add_place({
		"id": "sw_well_north", "name": "North Bazaar Windlass Well", "kind": "well",
		"pos": Vector3(-10.5, y0, 221.5), "door": Vector3(-8.2, y0, 221.5), "nav_id": "tw_well_n",
		"spots": _make_ring_spots(Vector3(-10.5, y0, 221.5), 2.35, 6, true),
		"activities": ["DRINK", "SOCIALIZE"],
	})
	_add_place({
		"id": "sw_well_south", "name": "South Crossroads Public Well", "kind": "well",
		"pos": Vector3(11.5, y0, 283.5), "door": Vector3(9.2, y0, 283.5), "nav_id": "tw_well_s",
		"spots": _make_ring_spots(Vector3(11.5, y0, 283.5), 2.35, 6, true),
		"activities": ["DRINK", "SOCIALIZE"],
	})
	_add_place({
		"id": "sw_well_west", "name": "West Teamster Ring-Road Well", "kind": "well",
		"pos": Vector3(-87.5, y0, 268.0), "door": Vector3(-91.5, y0, 268.0), "nav_id": "tw_well_w",
		"spots": _make_ring_spots(Vector3(-87.5, y0, 268.0), 2.35, 6, true),
		"activities": ["DRINK", "SOCIALIZE"],
	})
	_add_place({
		"id": "sw_well_east", "name": "East Caravanserai Ring-Road Well", "kind": "well",
		"pos": Vector3(88.5, y0, 268.0), "door": Vector3(92.0, y0, 268.0), "nav_id": "tw_well_e",
		"spots": _make_ring_spots(Vector3(88.5, y0, 268.0), 2.35, 6, true),
		"activities": ["DRINK", "SOCIALIZE"],
	})
	_add_place({
		"id": "sw_spring_hammam", "name": "Spring Hammām — Artesian Steam Bathhouse", "kind": "civic",
		"pos": Vector3(56.0, y0, 183.5), "door": Vector3(56.0, y0, 189.2), "nav_id": "tw_r204_x64",
		"indoor": true, "walkable_interior": true, "budget_m3": 8.0, "budget_kg": 4200.0,
		"spots": [Vector3(53.2, y0 + 0.2, 183.5), Vector3(58.8, y0 + 0.2, 183.5), Vector3(56.0, y0 + 0.2, 186.8)],
		"activities": ["WORK", "RELAX", "SOCIALIZE", "DRINK"],
		"posts": [{"role": "Hammam Steam-Keeper", "count": 5, "shift": "late", "tier": "cempu_villager", "people": "jimjam"}],
	})
	_add_place({
		"id": "sw_caravanserai", "name": "Raja-Pāsu Courtyard Caravanserai", "kind": "caravanserai",
		"pos": Vector3(53.0, y0, 234.0), "door": Vector3(15.8, y0, 234.0), "nav_id": "tw_serai_court",
		"indoor": false, "walkable_interior": true, "beds": 34, "rent_beds": 18, "rent_rate_talents": 0.20, "mess": true, "store": true,
		"budget_m3": 195.0, "budget_kg": 76000.0,
		"spots": _make_ring_spots(Vector3(36.7, y0 + 0.06, 234.0), 2.4, 14),
		"activities": ["SLEEP", "WORK", "EAT", "DRINK", "SOCIALIZE", "RELAX", "BUY"],
		"shop": ["rice", "spiced_chai", "flatbread", "frostoat", "cloth", "fine_tools", "brass_optics", "almanacs", "qiviut_wool", "birch_tar", "ivanchai", "amber"],
		"posts": [
			{"role": "Caravan Sarai Factor", "count": 6, "shift": "market", "tier": "serai_soda_factor", "people": "northern_pass_caravaneers"},
			{"role": "Qiblai Silk Factor", "count": 5, "shift": "market", "tier": "ardent_silk_guard", "people": "northern_pass_caravaneers"},
			{"role": "Convoy Muleteer", "count": 6, "shift": "early", "tier": "cempu_yak_teamster", "people": "northern_pass_caravaneers"},
		],
	})
	_add_place({
		"id": "sw_serai_cart_yard", "name": "Raja-Pāsu Serai Teamster Cart Yard", "kind": "yard",
		"pos": Vector3(64.0, y0, 234.0), "door": Vector3(60.5, y0, 234.0), "nav_id": "tw_serai_court",
		"indoor": false, "beds": 0, "rent_beds": 0,
		"spots": [Vector3(58.0, y0 + 0.05, 231.0), Vector3(58.0, y0 + 0.05, 237.0), Vector3(99.0, y0, 222.0)],
		"activities": ["WORK", "RELAX", "SOCIALIZE"],
	})
	_add_place({
		"id": "sw_pilgrim_inn", "name": "Sēvan-Stār Coaching Inn & Hostel", "kind": "inn",
		"pos": Vector3(-34.0, y0, 307.0), "door": Vector3(-15.0, y0, 307.0), "nav_id": "tw_m_314",
		"indoor": true, "beds": 24, "rent_beds": 16, "rent_rate_talents": 0.25, "mess": true,
		"spots": [Vector3(-13.8, y0, 304.5), Vector3(-13.8, y0, 309.5), Vector3(-16.2, y0, 307.0)],
		"activities": ["SLEEP", "WORK", "EAT", "DRINK", "SOCIALIZE", "RELAX"],
		"hours": [0.0, 24.0],
		"posts": [{"role": "Coaching-Inn Hosteler", "count": 8, "shift": "late", "tier": "chai_wallah", "people": "jimjam"}],
		"recipe": {"in": {"flour": 0.28, "tea_leaves": 0.12, "charcoal_fuel": 0.08}, "out": {"flatbread": 0.62, "spiced_chai": 0.44}, "per_hr": 1.0},
	})
	_add_place({
		"id": "sw_north_teamster_serai", "name": "Uttara Karavan-Hōlh — North Teamsters' & Drovers' Hostel", "kind": "inn",
		"pos": Vector3(-74.0, y0, 224.0), "door": Vector3(-55.2, y0, 224.0), "nav_id": "tw_r204_x-64",
		"indoor": true, "beds": 24, "rent_beds": 14, "rent_rate_talents": 0.20, "mess": true,
		"spots": [Vector3(-54.0, y0, 221.5), Vector3(-54.0, y0, 226.5), Vector3(-56.5, y0, 224.0)],
		"activities": ["SLEEP", "WORK", "EAT", "DRINK", "SOCIALIZE", "RELAX"],
		"hours": [0.0, 24.0],
		"posts": [{"role": "Teamster-Hostel Keeper", "count": 7, "shift": "late", "tier": "pass_muleteer", "people": "jimjam"}],
		"recipe": {"in": {"flour": 0.22, "ivanchai": 0.10, "charcoal_fuel": 0.06}, "out": {"flatbread": 0.50, "spiced_chai": 0.34}, "per_hr": 1.0},
	})
	_add_place({
		"id": "sw_chai_tavern", "name": "Chai Karavan Hausu (Chai & Caravan Inn)", "kind": "tavern",
		"pos": Vector3(-26.5, y0 + 0.63, 215.0), "door": Vector3(-19.1, y0 + 0.63, 215.0), "nav_id": "tw_tavern_hall",
		"indoor": true, "walkable_interior": true, "beds": 5, "rent_beds": 6, "rent_rate_talents": 0.18, "mess": true,
		"spots": [
			Vector3(-33.70, 3.43, 216.75),
			Vector3(-29.20, 3.43, 213.40),
			Vector3(-29.20, 3.43, 217.20),
			Vector3(-25.40, 3.43, 215.20),
			Vector3(-13.80, y0, 212.50),
			Vector3(-13.80, y0, 217.50),
		],
		"bed_spots": [
			[Vector3(-31.50, 3.89, 210.80), PI * 0.5],
			[Vector3(-31.50, 3.89, 213.00), PI * 0.5],
		],
		"activities": ["SLEEP", "WORK", "EAT", "DRINK", "SOCIALIZE", "RELAX", "BUY"],
		"hours": [0.0, 24.0],
		"shop": ["spiced_chai", "flatbread", "ivanchai"],
		"posts": [{"role": "Chai-House Brewer", "count": 7, "shift": "late", "tier": "chai_wallah", "people": "jimjam"}],
		"recipe": {"in": {"tea_leaves": 0.18, "goldroot": 0.08, "charcoal_fuel": 0.08}, "out": {"spiced_chai": 0.90, "flatbread": 0.32}, "per_hr": 1.0},
	})
	_add_place({
		"id": "sw_rivet_yak_tavern", "name": "Rivettu Yākku Hausu (The Rivet & Yak — Salvage Tavern)", "kind": "tavern",
		"pos": Vector3(24.5, y0 + 0.63, 294.0), "door": Vector3(16.5, y0, 294.0), "nav_id": "tw_m_294",
		"indoor": true, "beds": 10, "rent_beds": 6, "rent_rate_talents": 0.20, "mess": true,
		"spots": [Vector3(15.2, y0, 291.5), Vector3(15.2, y0, 296.5), Vector3(17.5, y0, 294.0)],
		"activities": ["SLEEP", "WORK", "EAT", "DRINK", "SOCIALIZE", "RELAX", "BUY"],
		"hours": [0.0, 24.0],
		"shop": ["spirits", "spiced_chai", "flatbread"],
		"posts": [{"role": "Salvage-Tavern Tapster", "count": 7, "shift": "late", "tier": "chai_wallah", "people": "jimjam"}],
		"recipe": {"in": {"frostoat": 0.20, "apricot": 0.12, "charcoal_fuel": 0.08}, "out": {"spirits": 0.42, "flatbread": 0.30}, "per_hr": 1.0},
	})
	_add_place({
		"id": "sw_bronze_telegraph_hall", "name": "Pāsu Tanti Hōlh — Pioneers Telegraph & Dispatch Hall", "kind": "civic",
		"pos": Vector3(46.0, y0, 291.5), "door": Vector3(46.0, y0, 286.5), "nav_id": "tw_r276_x34",
		"indoor": true, "beds": 4, "budget_m3": 8.0, "budget_kg": 4600.0,
		"spots": [Vector3(44.0, y0, 285.5), Vector3(48.0, y0, 285.5), Vector3(46.0, y0, 284.2)],
		"activities": ["SLEEP", "WORK", "SOCIALIZE"],
		"posts": [{"role": "Telegraph Dispatch Clerk", "count": 6, "shift": "day", "tier": "pioneer_line_courier", "people": "northern_pass_caravaneers"}],
	})

	_add_place({
		"id": "sw_customs_warehouse", "name": "Royal Pass Bonded Customs Warehouse", "kind": "warehouse",
		"pos": Vector3(68.0, y0, 299.0), "door": Vector3(68.0, y0, 286.0), "nav_id": "tw_r276_x60",
		"indoor": true, "store": true, "beds": 0, "mess": false,
		"budget_m3": 156.0, "budget_kg": 70000.0,
		"spots": [Vector3(64.0, y0, 285.5), Vector3(71.0, y0, 285.5), Vector3(67.5, y0, 283.5)],
		"activities": ["WORK", "BUY"],
		"shop": ["rice", "frostoat", "flour", "cloth", "fine_tools", "brass_optics", "birch_tar"],
		"posts": [{"role": "Customs Warehouse Factor", "count": 6, "shift": "day", "tier": "royal_subsidy_purser", "people": "northern_pass_caravaneers"}],
	})
	_add_place({
		"id": "sw_town_granary", "name": "Bonded Caravan Granary", "kind": "warehouse",
		"pos": Vector3(-56.0, y0, 296.0), "door": Vector3(-56.0, y0, 285.0), "nav_id": "tw_r276_x-60",
		"indoor": true, "store": true,
		"budget_m3": 150.0, "budget_kg": 68000.0,
		"spots": [Vector3(-53.5, y0, 284.5), Vector3(-58.5, y0, 284.5)],
		"activities": ["WORK", "BUY"],
		"shop": ["rice", "frostoat", "snowpotato", "flour", "apricot", "salt", "ivanchai"],
		"posts": [{"role": "Granary Tally-Keeper", "count": 6, "shift": "early", "tier": "cempu_villager", "people": "jimjam"}],
	})
	_add_place({
		"id": "sw_east_granary", "name": "Priory Tithe Granary", "kind": "warehouse",
		"pos": Vector3(186.0, 2.0, 256.0), "door": Vector3(186.0, 2.0, 268.0), "nav_id": "farm_e_x204",
		"indoor": true, "store": true,
		"budget_m3": 98.0, "budget_kg": 48000.0,
		"spots": [Vector3(183.5, 2.0, 269.0), Vector3(188.5, 2.0, 269.0)],
		"activities": ["WORK", "BUY"],
		"shop": ["frostoat", "snowpotato", "apricot"],
		"posts": [{"role": "Tithe Granary Factor", "count": 4, "shift": "early", "tier": "cempu_villager", "people": "jimjam"}],
	})

	_add_place({
		"id": "sw_magistrate_court", "name": "Pass-Magistrate's Kacheri Court", "kind": "civic",
		"pos": Vector3(31.0, y0, 313.5), "door": Vector3(16.5, y0, 313.5), "nav_id": "tw_m_314",
		"indoor": true, "beds": 0, "mess": false, "budget_m3": 6.0, "budget_kg": 4500.0,
		"spots": [Vector3(15.5, y0, 311.0), Vector3(15.5, y0, 316.0), Vector3(18.0, y0, 313.5)],
		"activities": ["WORK", "SOCIALIZE"],
		"posts": [{"role": "Kacheri Pass-Clerk", "count": 8, "shift": "day", "tier": "almanac_factor", "people": "jimjam"}],
	})
	_add_place({
		"id": "sw_optics_smithy", "name": "Birāsu Gilhāsu Kilhnu (Brass & Optics Guild)", "kind": "workshop",
		"pos": Vector3(23.0, y0, 183.0), "door": Vector3(14.5, y0, 183.0), "nav_id": "tw_m_188",
		"indoor": false, "walkable_interior": true, "beds": 0, "budget_m3": 20.0, "budget_kg": 11000.0,
		"spots": [Vector3(21.5, y0 + 0.2, 181.5), Vector3(24.5, y0 + 0.2, 183.6), Vector3(15.8, y0, 182.5), Vector3(15.8, y0, 184.5)],
		"activities": ["WORK", "BUY"],
		"shop": ["brass_optics", "fine_tools"],
		"posts": [{"role": "Calamine Lens-Smith", "count": 10, "shift": "day", "tier": "calamine_smith", "people": "jimjam"}],
		"recipe": {
			"in": {"lens_blanks": 0.14, "precision_parts": 0.12, "bronze_ingots": 0.14, "charcoal_fuel": 0.14},
			"out": {"brass_optics": 0.42},
			"per_hr": 1.0,
		},
	})

	var shop_defs: Array = [
		["sw_shop_jeweler", "Astrolabe & Brass Jeweler", Vector3(19.5, y0, 197.0), Vector3(13.2, y0, 197.0), "tw_m_204", 4, "Precision Astrolabe Maker", 6, "school_eye_optician", ["brass_optics", "almanacs", "amber", "placer_gold"], {"in": {"lens_blanks": 0.08, "precision_parts": 0.08, "bronze_ingots": 0.08}, "out": {"brass_optics": 0.26}, "per_hr": 1.0}],
		["sw_apothecary", "Golhdu-Rūttu Apothecary", Vector3(-18.5, y0, 179.0), Vector3(-12.8, y0, 179.0), "tw_m_175", 4, "Goldroot Apothecary", 6, "goldroot_apothecary", ["poultice", "goldroot", "birch_tar"], {"in": {"goldroot": 0.18, "salt": 0.06}, "out": {"poultice": 0.52}, "per_hr": 1.0}],
		["sw_shop_spice", "Saffron & Star-Anise Vault", Vector3(-18.5, y0, 189.0), Vector3(-12.8, y0, 189.0), "tw_m_188", 4, "High-Pass Spice Factor", 6, "spice_merchant", ["spiced_chai", "tea_leaves", "ivanchai", "goldroot", "apricot"], {"in": {"tea_leaves": 0.12, "goldroot": 0.06}, "out": {"spiced_chai": 0.36}, "per_hr": 1.0}],
		["sw_shop_textiles", "Silk & Dome-Velvet Weavers", Vector3(-19.0, y0, 199.0), Vector3(-12.8, y0, 199.0), "tw_m_204", 5, "Kalamkari Loom-Weaver", 8, "lotus_weaver", ["cloth"], {"in": {"cotton_bale": 0.22}, "out": {"cloth": 0.48}, "per_hr": 1.0}],
		["sw_shop_food", "Tandoor Flatbread Kitchen", Vector3(-19.0, y0, 233.0), Vector3(-12.8, y0, 233.0), "tw_m_234", 5, "Tandoor Bread-Baker", 9, "tandoor_baker", ["flatbread", "rice", "flour", "snowpotato", "apricot"], {"in": {"flour": 0.46, "salt": 0.06, "charcoal_fuel": 0.10}, "out": {"flatbread": 1.28}, "per_hr": 1.0}],
		["sw_shop_general", "High-Pass Provisioner", Vector3(-19.0, y0, 244.5), Vector3(-12.8, y0, 244.5), "tw_m_250", 4, "Expedition Provisioner", 6, "spice_merchant", ["rice", "frostoat", "snowpotato", "flour", "fine_tools", "cloth", "poultice", "birch_tar"], {}],
		["sw_shop_weapons", "Caravan Escort Bladesmith", Vector3(-19.0, y0, 256.5), Vector3(-12.8, y0, 256.5), "tw_m_263", 4, "Pass-Escort Bladesmith", 6, "calamine_smith", ["fine_tools"], {"in": {"bronze_ingots": 0.12, "ancient_salvage": 0.08, "charcoal_fuel": 0.12}, "out": {"fine_tools": 0.24}, "per_hr": 1.0}],
		["sw_shop_armor", "Calamine Leather Outfitter", Vector3(-42.0, y0, 259.5), Vector3(-42.0, y0, 266.5), "tw_r276_x-34", 4, "Leather & Felt Outfitter", 6, "lotus_weaver", ["cloth", "fine_tools"], {"in": {"qiviut_wool": 0.15}, "out": {"cloth": 0.36}, "per_hr": 1.0}],
	]
	for sd_v: Variant in shop_defs:
		var sd: Array = sd_v as Array
		var d_door: Vector3 = sd[3] as Vector3
		var out_x: float = 1.6 if d_door.x < 0.0 else -1.6
		_add_place({
			"id": str(sd[0]), "name": str(sd[1]), "kind": "shop",
			"pos": sd[2] as Vector3, "door": d_door, "nav_id": str(sd[4]),
			"indoor": true, "beds": int(sd[5]),
			"spots": [
				d_door + Vector3(out_x * 0.4, 0.0, -2.2),
				d_door + Vector3(out_x * 0.9, 0.0, -0.8),
				d_door + Vector3(out_x * 0.4, 0.0, 0.8),
				d_door + Vector3(out_x * 1.1, 0.0, 2.2),
				d_door + Vector3(out_x * 1.6, 0.0, 0.0),
			],
			"activities": ["WORK", "SLEEP", "EAT", "BUY", "SOCIALIZE"],
			"hours": [6.5, 20.0],
			"shop": sd[9] as Array,
			"posts": [{"role": str(sd[6]), "count": int(sd[7]), "shift": "market", "tier": str(sd[8]), "people": "jimjam"}],
			"recipe": sd[10] as Dictionary,
		})

	# Twenty-Four Open-Air Bazaar Stalls (`sw_stall_0` .. `sw_stall_23`: 16 Main Bazaar + 8 Gate Boulevard!)
	var w_stalls: Array[float] = [178.0, 192.0, 206.0, 232.0, 250.0, 262.5, 290.0, 310.0]
	var e_stalls: Array[float] = [178.0, 192.0, 206.0, 217.0, 256.0, 263.5, 292.0, 312.0]
	for si: int in range(16):
		var is_w: bool = si < 8
		var sz_s: float = w_stalls[si] if is_w else e_stalls[si - 8]
		var sx_s: float = -8.8 if is_w else 8.8
		var front_x: float = -5.6 if is_w else 5.6
		var is_food_stall: bool = (si % 2 == 0)
		_add_place({
			"id": "sw_stall_%d" % si,
			"name": ("Fresh Produce & Flatbread Stall #%d" if is_food_stall else "Bazaar Craft & Almanac Stall #%d") % (si + 1),
			"kind": "stall",
			"pos": Vector3(sx_s, y0, sz_s),
			"door": Vector3(front_x, y0, sz_s),
			"spots": [
				Vector3(sx_s + (1.2 if is_w else -1.2), y0, sz_s - 0.8),
				Vector3(sx_s + (1.2 if is_w else -1.2), y0, sz_s + 0.8),
				Vector3(front_x, y0, sz_s - 1.5),
				Vector3(front_x, y0, sz_s + 1.5),
			],
			"activities": ["WORK", "BUY", "EAT", "SOCIALIZE"],
			"hours": [7.0, 19.5],
			"shop": ["rice", "frostoat", "snowpotato", "apricot", "flatbread", "spiced_chai", "ivanchai"] if is_food_stall else ["cloth", "fine_tools", "poultice", "almanacs", "brass_optics", "amber"],
			"posts": [{"role": "Bazaar Stallholder", "count": 2, "shift": "market", "tier": "spice_merchant" if not is_food_stall else "lotus_gardener", "people": "xanadu" if si % 5 == 3 else "jimjam"}],
		})
	var blvd_xs_st: Array[float] = [-66.0, -34.0, 34.0, 66.0]
	for bsi: int in range(8):
		var bx_s: float = blvd_xs_st[int(bsi / 2)]
		var is_north_side: bool = (bsi % 2 == 0)
		var bz_s: float = 267.6 if is_north_side else 284.4
		var bfront_z: float = 270.4 if is_north_side else 281.6
		var st_id_i: int = 16 + bsi
		var is_fd_b: bool = (bsi % 2 == 0)
		_add_place({
			"id": "sw_stall_%d" % st_id_i,
			"name": ("Boulevard Provision Stall #%d" if is_fd_b else "Boulevard Caravan Gear Stall #%d") % (st_id_i + 1),
			"kind": "stall",
			"pos": Vector3(bx_s, y0, bz_s),
			"door": Vector3(bx_s, y0, bfront_z),
			"spots": [Vector3(bx_s - 0.9, y0, bz_s), Vector3(bx_s + 0.9, y0, bz_s), Vector3(bx_s - 1.2, y0, bfront_z), Vector3(bx_s + 1.2, y0, bfront_z)],
			"activities": ["WORK", "BUY", "EAT", "SOCIALIZE"],
			"hours": [7.0, 19.5],
			"shop": ["flatbread", "spiced_chai", "rice", "apricot", "ivanchai"] if is_fd_b else ["fine_tools", "cloth", "birch_tar", "salt", "poultice"],
			"posts": [{"role": "Boulevard Stallholder", "count": 2, "shift": "market", "tier": "spice_merchant" if not is_fd_b else "chai_wallah", "people": "jimjam"}],
		})

	# --- D. Expanded Residential Havelis & Townhouses (29 residential lots inside `x = -84..+84`) ---
	var house_defs: Array = [
		["sw_haveli_west", "Lord High Astrologer's Haveli", Vector3(-72.0, y0, 190.0), Vector3(-59.5, y0, 190.0), 22],
		["sw_haveli_east", "Royal Factor's Turret Haveli", Vector3(78.0, y0, 189.0), Vector3(65.5, y0, 189.0), 22],
		["sw_haveli_nw", "Pass-Syndic's Cedar-Gate Haveli", Vector3(-49.0, y0, 185.0), Vector3(-37.5, y0, 185.0), 22],
		["sw_haveli_sw", "South-Ward Bullion Broker's Haveli", Vector3(-76.0, y0, 297.0), Vector3(-64.0, y0, 297.0), 22],
		["sw_haveli_se", "East-Ward Spice-Syndic's Haveli", Vector3(82.0, y0, 298.0), Vector3(70.0, y0, 298.0), 22],
		["sw_townhouse_0", "Chief Ephemeris-Factor's Haveli", Vector3(-49.0, y0, 204.0), Vector3(-37.5, y0, 204.0), 22],
		["sw_townhouse_1", "Master Lens-Grinder's House", Vector3(-35.0, y0, 182.0), Vector3(-28.5, y0, 182.0), 14],
		["sw_townhouse_2", "Synodical Scribe's Townhouse", Vector3(-45.0, y0, 224.0), Vector3(-38.5, y0, 224.0), 14],
		["sw_townhouse_3", "Caravan Dragoman's Tower-House", Vector3(-45.0, y0, 240.0), Vector3(-38.5, y0, 240.0), 14],
		["sw_townhouse_4", "Copper-Brazier Artisan House", Vector3(-74.0, y0, 250.0), Vector3(-74.0, y0, 256.5), 14],
		["sw_townhouse_5", "Muleteer's Ochre Cottage", Vector3(-58.0, y0, 259.5), Vector3(-58.0, y0, 265.5), 11],
		["sw_townhouse_6", "Mountain Guide's Dwelling", Vector3(-78.0, y0, 316.0), Vector3(-72.0, y0, 316.0), 11],
		["sw_townhouse_9", "Convoy Farrier's House", Vector3(-60.0, y0, 316.0), Vector3(-60.0, y0, 322.5), 14],
		["sw_townhouse_7", "Spring-Keeper's Terracotta House", Vector3(39.0, y0, 182.0), Vector3(33.5, y0, 182.0), 11],
		["sw_townhouse_8", "Lamp-Oil & Wax Chandler's House", Vector3(41.0, y0, 196.0), Vector3(35.0, y0, 196.0), 14],
		["sw_townhouse_10", "Customs Clerk's Cottage", Vector3(54.0, y0, 316.5), Vector3(54.0, y0, 310.5), 11],
		["sw_townhouse_11", "Toll-Guard's Terracotta House", Vector3(68.0, y0, 316.5), Vector3(68.0, y0, 310.5), 11],
		["sw_townhouse_12", "Almanac Woodblock-Cutter's House", Vector3(62.0, y0, 198.0), Vector3(55.5, y0, 198.0), 14],
		["sw_townhouse_13", "Qiviut-Felt Fuller's House", Vector3(-82.0, y0, 206.0), Vector3(-75.5, y0, 206.0), 14],
		["sw_townhouse_14", "Yak-Drover's Courtyard House", Vector3(-82.0, y0, 240.0), Vector3(-75.5, y0, 240.0), 14],
		["sw_townhouse_15", "Pack-Saddle Harness Maker's Cottage", Vector3(-82.0, y0, 259.0), Vector3(-82.0, y0, 265.0), 11],
		["sw_townhouse_16", "Salt-Weigher's Brick House", Vector3(-46.0, y0, 316.0), Vector3(-46.0, y0, 322.5), 14],
		["sw_townhouse_17", "Telegraph Lineman's Dwelling", Vector3(82.0, y0, 316.5), Vector3(82.0, y0, 310.5), 11],
		["sw_townhouse_18", "Calamine Smelter's House", Vector3(80.0, y0, 202.0), Vector3(73.5, y0, 202.0), 14],
		["sw_townhouse_19", "Chai-Roaster's Courtyard House", Vector3(-35.0, y0, 196.0), Vector3(-28.5, y0, 196.0), 14],
		["sw_townhouse_20", "Quarry-Mason's Cottage", Vector3(-20.0, y0, 290.5), Vector3(-14.0, y0, 290.5), 11],
		["sw_townhouse_21", "Night-Watchman's Cottage", Vector3(-20.0, y0, 320.0), Vector3(-14.0, y0, 320.0), 11],
		["sw_townhouse_22", "Water-Carrier's Dwelling", Vector3(19.5, y0, 320.0), Vector3(13.5, y0, 320.0), 11],
	]
	for hd_v: Variant in house_defs:
		var hd: Array = hd_v as Array
		var hdoor: Vector3 = hd[3] as Vector3
		_add_place({
			"id": str(hd[0]), "name": str(hd[1]), "kind": "home",
			"pos": hd[2] as Vector3, "door": hdoor, "indoor": true, "beds": int(hd[4]),
			"spots": [hdoor, hdoor + Vector3(1.2, 0.0, 0.8), hdoor + Vector3(-1.2, 0.0, -0.8)],
			"activities": ["SLEEP", "EAT", "DRINK", "RELAX", "SOCIALIZE"],
		})

	# --- E. City Gates, Water-Gates, Watchtower, NW Timber Bunkhouse & *Silent Cairn Meadow* ---
	var fort_posts: Array = [
		["sw_wall_gate_north", "Vān-Kāval NW Priory Gate", Vector3(-72.0, y0, 168.0), Vector3(-72.0, y0, 174.0), "tw_r175_x-72", 0, 7],
		["sw_town_caravan_gate", "South Royal Highway Gate", Vector3(0.0, y0, 336.0), Vector3(3.5, y0, 329.5), "tw_m_328", 0, 9],
		["sw_wall_gate_west", "West Goldroot Farm Gate", Vector3(-108.0, y0, 276.0), Vector3(-101.5, y0, 273.0), "tw_r276_x-96", 0, 7],
		["sw_wall_gate_east", "East Orchard Gate", Vector3(108.0, y0, 276.0), Vector3(101.5, y0, 273.0), "tw_r276_x96", 0, 7],
		["sw_watergate_west", "West Emerald-Stream Water-Gate", Vector3(-48.0, 1.8, 120.0), WG_WEST, "wg_west_in", 0, 4],
		["sw_watergate_east", "East Emerald-Stream Water-Gate", Vector3(48.0, 1.8, 144.0), WG_EAST, "wg_east_in", 0, 4],
		["sw_highway_watchtower", "Royal Pass Convoy Watchtower", Vector3(SkywatchTerrainFlora.highway_center_x(474.0) - 15.0, SkywatchTerrainFlora.highway_elevation(474.0), 474.0), Vector3(SkywatchTerrainFlora.highway_center_x(474.0) - 7.5, SkywatchTerrainFlora.highway_elevation(474.0), 474.0), "hwy_z474", 0, 5],
	]
	for fp_v: Variant in fort_posts:
		var fp: Array = fp_v as Array
		var fdoor: Vector3 = fp[3] as Vector3
		var n_g: int = int(fp[6])
		var n_day: int = maxi(1, int(ceil(float(n_g) * 0.65)))
		var n_ngt: int = maxi(1, n_g - n_day)
		var fp_spots: Array = [fdoor, fdoor + Vector3(-2.0, 0.0, 1.5), fdoor + Vector3(2.0, 0.0, -1.5)]
		if str(fp[0]) == "sw_watergate_west":
			fp_spots = [fdoor, fdoor + Vector3(1.5, 0.0, 1.5), fdoor + Vector3(2.0, 0.0, -1.5)]
		_add_place({
			"id": str(fp[0]), "name": str(fp[1]), "kind": "guardpost",
			"pos": fp[2] as Vector3, "door": fdoor, "nav_id": str(fp[4]),
			"indoor": false, "beds": 0, "mess": true,
			"spots": fp_spots,
			"activities": ["WORK", "EAT", "DRINK"],
			"posts": [
				{"role": "Skywatch Wall Guard", "count": n_day, "shift": "day", "tier": "skywatch_guard", "people": "jimjam"},
				{"role": "Night-Watch Sentinel", "count": n_ngt, "shift": "night", "tier": "skywatch_guard", "people": "jimjam"},
			],
		})

	_add_place({
		"id": "sw_nw_cedar_camp", "name": "NW Cedar-Grove Timber Bunkhouse & Woodcutters' Yard", "kind": "forestry",
		"pos": Vector3(-88.0, 2.45, 145.0), "door": Vector3(-77.5, 2.45, 145.0), "nav_id": "port_nw_forest",
		"indoor": true, "beds": 22, "rent_beds": 2, "rent_rate_talents": 0.14, "mess": true,
		"budget_m3": 22.0, "budget_kg": 11500.0,
		"spots": _make_ring_spots(Vector3(-76.0, 2.45, 145.0), 5.5, 8, true),
		"activities": ["SLEEP", "WORK", "EAT", "DRINK", "RELAX", "SOCIALIZE"],
		"posts": [
			{"role": "Cedar Woodcutter", "count": 6, "shift": "early", "tier": "silent_moot_broker", "people": "northern_pass_caravaneers"},
			{"role": "Birch-Tar Kilner", "count": 3, "shift": "day", "tier": "matok_salvage_drover", "people": "northern_pass_caravaneers"},
			{"role": "Silent-Moot Tarn Barterer", "count": 2, "shift": "early", "tier": "bone_larch_elder", "people": "sasquatch"},
		],
		"recipe": {"in": {}, "out": {"charcoal_fuel": 0.28, "birch_tar": 0.12}, "per_hr": 1.0},
	})
	_add_place({
		"id": "sw_moot_witness_pavilion", "name": "Mೌna-Santhai — Silent Moot Witness & Truce-Gong Pavilion", "kind": "civic",
		"pos": Vector3(-122.5, 2.50, 156.8), "door": Vector3(-118.5, 2.50, 156.8), "nav_id": "moot_pav",
		"indoor": false, "beds": 0, "budget_m3": 8.0, "budget_kg": 4500.0,
		"spots": [
			Vector3(-122.5, 2.52, 156.8), Vector3(-125.6, 2.50, 145.5), Vector3(-125.8, 2.50, 149.2),
			Vector3(-125.6, 2.50, 153.0), Vector3(-126.0, 2.50, 156.8), Vector3(-125.6, 2.50, 160.6),
			Vector3(-125.8, 2.50, 164.4), Vector3(-125.6, 2.50, 168.2), Vector3(-123.8, 2.50, 151.0),
			Vector3(-123.8, 2.50, 162.5),
		],
		"activities": ["WORK", "CONTEMPLATE", "SOCIALIZE"],
		"posts": [
			{"role": "Silent-Moot Truce Witness", "count": 2, "shift": "day", "tier": "silent_moot_broker", "people": "northern_pass_caravaneers"},
			{"role": "Almanac Truce Chronicler", "count": 2, "shift": "day", "tier": "almanac_factor", "people": "jimjam"},
		],
	})

	# --- E2. South Highway *Pēṭṭai* Caravan Kraal (`z = 349..368, y = 2.20 m`) ---
	var hx_kraal: float = SkywatchTerrainFlora.highway_center_x(358.0)
	_add_place({
		"id": "sw_south_wayfarer_inn", "name": "Pēttai Karavan Sarāi — South Gate Wayfarer Inn", "kind": "inn",
		"pos": Vector3(hx_kraal - 28.0, 2.20, 358.0), "door": Vector3(hx_kraal - 10.5, 2.20, 358.0), "nav_id": "hwy_z358",
		"indoor": true, "beds": 20, "rent_beds": 12, "rent_rate_talents": 0.22, "mess": true,
		"spots": [Vector3(hx_kraal - 9.5, 2.20, 355.5), Vector3(hx_kraal - 9.5, 2.20, 360.5), Vector3(hx_kraal - 11.5, 2.20, 358.0)],
		"activities": ["SLEEP", "WORK", "EAT", "DRINK", "SOCIALIZE", "RELAX", "BUY"],
		"shop": ["flatbread", "spiced_chai", "spirits"],
		"posts": [{"role": "Kraal Innkeeper", "count": 7, "shift": "late", "tier": "chai_wallah", "people": "jimjam"}],
		"recipe": {"in": {"flour": 0.24, "tea_leaves": 0.10, "charcoal_fuel": 0.06}, "out": {"flatbread": 0.54, "spiced_chai": 0.38}, "per_hr": 1.0},
	})
	_add_place({
		"id": "sw_salt_bond_booth", "name": "Uppu-Bōndu Kāval — Salt-Bond & Bullion Assay Booth", "kind": "shop",
		"pos": Vector3(hx_kraal + 21.0, 2.20, 352.5), "door": Vector3(hx_kraal + 14.5, 2.20, 352.5), "nav_id": "hwy_z348",
		"indoor": true, "beds": 3, "budget_m3": 10.0, "budget_kg": 6200.0,
		"spots": [Vector3(hx_kraal + 13.5, 2.20, 351.0), Vector3(hx_kraal + 13.5, 2.20, 354.0)],
		"activities": ["SLEEP", "WORK", "BUY"],
		"shop": ["salt", "amber", "placer_gold"],
		"posts": [{"role": "Salt-Bond Assayer", "count": 4, "shift": "market", "tier": "almanac_factor", "people": "jimjam"}],
	})
	_add_place({
		"id": "sw_kraal_wheelwright", "name": "Chakkara-Vōrk — Pass Wheelwright, Farrier & Axle Forge", "kind": "workshop",
		"pos": Vector3(hx_kraal + 21.5, 2.20, 366.5), "door": Vector3(hx_kraal + 15.0, 2.20, 366.5), "nav_id": "hwy_z372",
		"indoor": true, "beds": 4, "budget_m3": 14.0, "budget_kg": 8200.0,
		"spots": [Vector3(hx_kraal + 13.8, 2.20, 365.0), Vector3(hx_kraal + 13.8, 2.20, 368.0)],
		"activities": ["SLEEP", "WORK", "BUY"],
		"shop": ["fine_tools", "birch_tar"],
		"posts": [{"role": "Kraal Wheelwright & Farrier", "count": 5, "shift": "day", "tier": "calamine_smith", "people": "jimjam"}],
		"recipe": {"in": {"bronze_ingots": 0.10, "birch_tar": 0.06, "charcoal_fuel": 0.10}, "out": {"fine_tools": 0.22}, "per_hr": 1.0},
	})
	# Queue 3 `transshipment_yard`: the yak draft-switch corral behind the booth & wheelwright (`sw_town_builder.gd`), a yard
	# like the serai cart yard; its stalls face the highway through the gap between them
	_add_place({
		"id": "sw_yak_switch_corral", "name": "Yākku-Māttu Kōral — Yak Draft-Switch Transshipment Corral", "kind": "yard",
		"pos": Vector3(hx_kraal + 34.5, 2.20, 358.5), "door": Vector3(hx_kraal + 27.5, 2.20, 358.5), "nav_id": "hwy_z358",
		"indoor": false, "beds": 0, "rent_beds": 0,
		"spots": [Vector3(hx_kraal + 27.0, 2.20, 356.8), Vector3(hx_kraal + 27.0, 2.20, 360.2), Vector3(hx_kraal + 26.0, 2.20, 358.5)],
		"activities": ["WORK", "RELAX", "SOCIALIZE"],
	})
	_add_place({
		"id": "sw_well_kraal", "name": "South Kraal Teamster Well", "kind": "well",
		"pos": Vector3(hx_kraal - 12.2, 2.20, 349.5), "door": Vector3(hx_kraal - 9.8, 2.20, 349.5), "nav_id": "hwy_z348",
		"spots": _make_ring_spots(Vector3(hx_kraal - 12.2, 2.20, 349.5), 2.35, 6, true),
		"activities": ["DRINK", "SOCIALIZE"],
	})

	# --- F. Outlying Windmills, 10 Farmhouses, 19 Irrigated Alpine Terrace Fields & 2 Orchards ---
	var hx_392: float = SkywatchTerrainFlora.highway_center_x(392.0)
	var hx_430: float = SkywatchTerrainFlora.highway_center_x(430.0)
	var windmills: Array = [
		["sw_town_windmill", "Karavan-Pet NW Ridge Grain Windmill", Vector3(-118.0, 2.4, 186.0), Vector3(-110.5, 2.4, 186.0), "nw_wm_road"],
		["sw_west_windmill", "West Terrace Grain Windmill", Vector3(-164.0, 2.5, 194.0), Vector3(-164.0, 2.5, 202.0), "farm_w_z202"],
		["sw_south_windmill", "Royal Pass Ridge Windmill", Vector3(hx_392 + 106.0, 1.0, 392.0), Vector3(hx_392 + 96.0, 1.0, 392.0), "sf_392_wm"],
	]
	for wm_v: Variant in windmills:
		var wm: Array = wm_v as Array
		var wdoor: Vector3 = wm[3] as Vector3
		var wm_spots: Array = [wdoor, wdoor + Vector3(-2.0, 0.0, 1.8), wdoor + Vector3(2.0, 0.0, -1.8)]
		if str(wm[0]) == "sw_town_windmill":
			wm_spots = [Vector3(-118.0, 2.4, 176.2), Vector3(-120.5, 2.4, 176.2), Vector3(-115.5, 2.4, 176.2)]
		elif str(wm[0]) == "sw_west_windmill":
			wm_spots = [Vector3(-164.0, 2.5, 203.5), Vector3(-164.0, 2.5, 205.6), Vector3(-161.5, 2.5, 204.2)]
		_add_place({
			"id": str(wm[0]), "name": str(wm[1]), "kind": "windmill",
			"pos": wm[2] as Vector3, "door": wdoor, "nav_id": str(wm[4]),
			"spots": wm_spots,
			"activities": ["WORK"],
			"posts": [{"role": "Windmill Grain-Miller", "count": 5, "shift": "early", "tier": "tandoor_baker", "people": "jimjam"}],
			"recipe": {"in": {"frostoat": 0.30, "rice": 0.34}, "out": {"flour": 0.88}, "per_hr": 1.0},
		})

	var farmhouses: Array = [
		["sw_farmhouse_w1", "Goldroot Terrace Farmhouse", Vector3(-144.0, 2.2, 254.0), Vector3(-144.0, 2.2, 265.0), "farm_w_x-124", 11],
		["sw_farmhouse_w2", "West Frostoat Domed Farmhouse", Vector3(-188.0, 2.2, 256.0), Vector3(-188.0, 2.2, 266.0), "farm_w_x-204", 11],
		["sw_farmhouse_w3", "Upper Meadow Snowpotato Homestead", Vector3(-144.0, 2.3, 198.0), Vector3(-154.0, 2.3, 204.0), "farm_w_z202", 11],
		["sw_farmhouse_w4", "Outer Cedar-Edge Barley Farmhouse", Vector3(-218.0, 2.2, 256.0), Vector3(-218.0, 2.2, 266.0), "farm_w_x-236", 11],
		["sw_farmhouse_e1", "East Orchard Courtyard Farmhouse", Vector3(144.0, 2.0, 254.0), Vector3(144.0, 2.0, 265.0), "farm_e_x124", 11],
		["sw_farmhouse_e2", "Apricot Terrace Domed Farmhouse", Vector3(144.0, 2.0, 298.0), Vector3(144.0, 2.0, 287.0), "farm_e_x124", 11],
		["sw_farmhouse_e3", "Stepwell-Brook Herb Farmhouse", Vector3(186.0, 2.1, 196.0), Vector3(174.0, 2.1, 202.0), "farm_e_z198", 11],
		["sw_farmhouse_e4", "East Apricot-Row Homestead", Vector3(218.0, 2.0, 254.0), Vector3(218.0, 2.0, 265.0), "farm_e_x204", 11],
		["sw_farmhouse_s1", "Upper Pass Highway Homestead", Vector3(hx_392 - 36.0, 1.0, 392.0), Vector3(hx_392 - 25.0, 1.0, 392.0), "sf_392_w1", 11],
		["sw_farmhouse_s2", "Lower Saddle Terrace Farmhouse", Vector3(hx_430 + 34.0, -1.2, 430.0), Vector3(hx_430 + 23.0, -1.2, 430.0), "sf_430_e1", 11],
	]
	for fh_v: Variant in farmhouses:
		var fh: Array = fh_v as Array
		var fh_door: Vector3 = fh[3] as Vector3
		_add_place({
			"id": str(fh[0]), "name": str(fh[1]), "kind": "farmhouse",
			"pos": fh[2] as Vector3, "door": fh_door, "nav_id": str(fh[4]),
			"indoor": true, "beds": int(fh[5]),
			"spots": [fh_door, fh_door + Vector3(-2.5, 0.0, 1.5), fh_door + Vector3(2.5, 0.0, 1.5)],
			"activities": ["SLEEP", "EAT", "DRINK", "RELAX", "SOCIALIZE", "WORK"],
			"posts": [{"role": "Homestead Yeoman", "count": 3, "shift": "early", "tier": "highland_farmer", "people": "jimjam"}],
		})

	var fields: Array = [
		["sw_field_w1", "West Frostoat Plot I", Vector3(-142.0, 2.2, 222.0), 0.0, "frostoat", 0.24],
		["sw_field_w2", "West Goldroot Plot II", Vector3(-188.0, 2.2, 222.0), 0.0, "goldroot", 0.20],
		["sw_field_w3", "West Snowpotato Plot III", Vector3(-142.0, 2.2, 300.0), PI, "snowpotato", 0.24],
		["sw_field_w4", "West Frostoat Plot IV", Vector3(-186.0, 2.2, 300.0), PI, "frostoat", 0.24],
		["sw_field_w5", "West Goldroot Plot V", Vector3(-224.0, 2.2, 300.0), PI, "goldroot", 0.20],
		["sw_field_w6", "West Snowpotato Plot VI", Vector3(-224.0, 2.2, 222.0), 0.0, "snowpotato", 0.24],
		["sw_field_w7", "West Ivanchai Meadow Plot VII", Vector3(-194.0, 2.3, 194.0), 0.0, "ivanchai", 0.20],
		["sw_field_e1", "East Frostoat Plot I", Vector3(142.0, 2.0, 222.0), 0.0, "frostoat", 0.24],
		["sw_field_e2", "East Snowpotato Plot II", Vector3(186.0, 2.0, 222.0), 0.0, "snowpotato", 0.24],
		["sw_field_e3", "East Frostoat Plot III", Vector3(184.0, 2.0, 300.0), PI, "frostoat", 0.24],
		["sw_field_e4", "East Goldroot Plot IV", Vector3(222.0, 2.0, 300.0), PI, "goldroot", 0.20],
		["sw_field_e5", "East Snowpotato Plot V", Vector3(142.0, 2.1, 194.0), 0.0, "snowpotato", 0.24],
		["sw_field_e6", "East Ivanchai Plot VI", Vector3(222.0, 2.0, 222.0), 0.0, "ivanchai", 0.20],
		["sw_field_e7", "East Frostoat Plot VII", Vector3(142.0, 1.9, 326.0), PI, "frostoat", 0.24],
		["sw_field_s1", "Upper Pass Frostoat Terrace I", Vector3(hx_392 - 70.0, 1.0, 392.0), PI * 0.5, "frostoat", 0.24],
		["sw_field_s2", "Upper Pass Goldroot Terrace II", Vector3(hx_392 + 38.0, 1.0, 392.0), -PI * 0.5, "goldroot", 0.20],
		["sw_field_s3", "Upper Pass Frostoat Terrace III", Vector3(hx_392 + 74.0, 1.0, 392.0), -PI * 0.5, "frostoat", 0.24],
		["sw_field_s4", "Lower Pass Snowpotato Terrace IV", Vector3(hx_430 - 36.0, -1.2, 430.0), PI * 0.5, "snowpotato", 0.24],
		["sw_field_s5", "Lower Pass Frostoat Terrace V", Vector3(hx_430 + 68.0, -1.2, 430.0), -PI * 0.5, "frostoat", 0.24],
	]
	for fl_v: Variant in fields:
		var fl: Array = fl_v as Array
		var fpos: Vector3 = fl[2] as Vector3
		var fyaw: float = float(fl[3])
		var crop_g: String = str(fl[4])
		var rate_g: float = float(fl[5])
		var fspots: Array = _make_field_spots(fpos, fyaw)
		_add_place({
			"id": str(fl[0]), "name": str(fl[1]), "kind": "field",
			"pos": fpos, "door": fspots[0] as Vector3,
			"spots": fspots,
			"activities": ["WORK"],
			"posts": [{"role": "Terrace Crop-Farmer", "count": 5, "shift": "early", "tier": "highland_farmer", "people": "jimjam"}],
			"recipe": {"in": {}, "out": {crop_g: rate_g}, "per_hr": 1.0},
		})

	for orch_s: Array in [
		["sw_orchard_west", "West Blossom Apricot Orchard", Vector3(-212.0, 2.2, 214.0), "farm_w_orchard"],
		["sw_orchard_east", "East Blossom Apricot Orchard", Vector3(212.0, 2.0, 214.0), "farm_e_orchard"],
	]:
		var opos: Vector3 = orch_s[2] as Vector3
		_add_place({
			"id": str(orch_s[0]), "name": str(orch_s[1]), "kind": "orchard",
			"pos": opos, "door": opos + Vector3(-4.0 if opos.x > 0.0 else 4.0, 0.0, 0.0), "nav_id": str(orch_s[3]),
			"spots": _make_ring_spots(opos, 7.5, 8, true),
			"activities": ["WORK", "RELAX"],
			"posts": [{"role": "Apricot Orchardist", "count": 6, "shift": "early", "tier": "highland_farmer", "people": "jimjam"}],
			"recipe": {"in": {}, "out": {"apricot": 0.30}, "per_hr": 1.0},
		})

	# Map-Edge Trade Ports for Visiting Caravans (South Royal Pass + North Boatmurder/Sasquatch Frontier Trail!)
	_add_place({
		"id": "port_south_highway", "name": "Royal Jimjam Pass Southern Entry", "kind": "port",
		"pos": Vector3(SkywatchTerrainFlora.highway_center_x(522.0), SkywatchTerrainFlora.highway_elevation(522.0), 522.0),
		"door": Vector3(SkywatchTerrainFlora.highway_center_x(522.0), SkywatchTerrainFlora.highway_elevation(522.0), 522.0),
		"nav_id": "hwy_z522", "activities": [],
	})
	_add_place({
		"id": "port_north_frontier", "name": "Northern Boatmurder & Sasquatch Border Trail", "kind": "port",
		"pos": Vector3(-136.0, 3.40, 44.0),
		"door": Vector3(-136.0, 3.40, 44.0),
		"nav_id": "port_north_frontier", "activities": [],
	})


func _connect_places_to_nav() -> void:
	place_reg = KTownPlaces.new(places, place_ids)
	_shops_by_good.clear()
	var fail_cnt: int = 0
	for pid: String in place_ids:
		var p: Dictionary = places[pid] as Dictionary
		p["hash_f"] = float(pid.hash() & 0xFFFF)
		var nid: String = str(p["nav_id"])
		if nid == "" or not nav_nodes.has(nid):
			nid = _nearest_nav_node(p["door"] as Vector3, false)
			p["nav_id"] = nid
		var test_r: Array[String] = find_nav_route(nid, "tw_m_234", false)
		if test_r.is_empty():
			fail_cnt += 1
		for gv: Variant in (p["shop"] as Array):
			var gk: String = str(gv)
			if not _shops_by_good.has(gk):
				_shops_by_good[gk] = []
			(_shops_by_good[gk] as Array).append(pid)
	metrics["route_failures"] = fail_cnt


# ===========================================================================
# 3. 420-CITIZEN POPULATION, BUDGETED STORAGE CONTAINERS & ZERO-RESIDUAL LEDGER
# ===========================================================================

var _jobs_unfilled_no_bed := 0      # job tickets left open at setup for want of a free bed
var _dependants_unhoused := 0       # dependants not settled for want of a free bed


func _populate_village(target_n: int) -> void:
	citizens.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7704201

	var job_tickets: Array[Dictionary] = []
	for pid: String in place_ids:
		var p: Dictionary = places[pid] as Dictionary
		for post_v: Variant in (p["posts"] as Array):
			var post: Dictionary = post_v as Dictionary
			var cnt: int = int(post.get("count", 1))
			for _k: int in range(cnt):
				job_tickets.append({
					"work_id": pid,
					"role": str(post["role"]),
					"shift": str(post.get("shift", "day")),
					"tier": str(post.get("tier", "cempu_townsfolk")),
					"people": str(post.get("people", "jimjam")),
				})

	var home_slots: Array[String] = []
	for pid_h: String in place_ids:
		var ph: Dictionary = places[pid_h] as Dictionary
		var beds: int = int(ph["beds"])
		for _b: int in range(beds):
			home_slots.append(pid_h)

	var used_bed: PackedByteArray = PackedByteArray()
	used_bed.resize(home_slots.size())
	var citizen_specs: Array[Dictionary] = []

	var hero_defs: Array[Dictionary] = [
		{
			"id": "sw_phil_spawn",
			"name": "Phil",
			"hero_kind": "phil",
			"home_id": "sw_chai_tavern",
			"work_id": "",
			"role": "Izani Corsair & Tavern Regular",
			"shift": "day",
			"tier": "phil",
			"people": "izani",
			"dependant": true,
			"seed": 4001,
			"tool_name": "copper_lota",
		},
		{
			"id": "sw_priest_summit",
			"name": "Ambro",
			"hero_kind": "ambro",
			"home_id": "sw_chief_astronomer_office",
			"work_id": "sw_ceremonial_sanctuary",
			"role": "High Astronomer-Priest",
			"shift": "day",
			"tier": "astronomer_priest",
			"people": "jimjam",
			"dependant": false,
			"seed": 4002,
			"tool_name": "brass_astrolabe",
		},
		{
			"id": "sw_chai_barista",
			"name": "Ustad Chotu",
			"hero_kind": "barista",
			"home_id": "sw_chai_tavern",
			"work_id": "sw_chai_tavern",
			"role": "Master Chai-Wallah",
			"shift": "market",
			"tier": "chai_wallah",
			"people": "jimjam",
			"dependant": false,
			"seed": 4003,
			"tool_name": "chai_kettle",
		},
	]
	for hdef: Dictionary in hero_defs:
		var h_hid: String = str(hdef["home_id"])
		for bi_h: int in range(home_slots.size()):
			if used_bed[bi_h] == 0 and home_slots[bi_h] == h_hid:
				used_bed[bi_h] = 1
				break
		citizen_specs.append(hdef)

	for jt: Dictionary in job_tickets:
		if citizen_specs.size() >= target_n - 125:
			break
		var wid: String = str(jt["work_id"])
		var wp: Dictionary = places[wid] as Dictionary
		var wpos: Vector3 = wp["door"] as Vector3
		var best_bi: int = -1
		var best_d: float = 1e12
		for bi: int in range(home_slots.size()):
			if used_bed[bi] != 0:
				continue
			var hid_c: String = home_slots[bi]
			var d_hb: float = 0.0 if hid_c == wid else wpos.distance_to((places[hid_c] as Dictionary)["door"] as Vector3)
			if float(wpos.y) > 14.0 and float(((places[hid_c] as Dictionary)["door"] as Vector3).y) < 10.0:
				d_hb += 140.0
			if best_bi < 0 or d_hb < best_d:
				best_d = d_hb
				best_bi = bi
		# no bed free anywhere: the job stays open (the caravanserai took the overflow before, past its beds)
		if best_bi < 0:
			_jobs_unfilled_no_bed += 1
			continue
		var chosen_home: String = home_slots[best_bi]
		used_bed[best_bi] = 1
		citizen_specs.append({
			"home_id": chosen_home,
			"work_id": wid,
			"role": str(jt["role"]),
			"shift": str(jt["shift"]),
			"tier": str(jt["tier"]),
			"people": str(jt["people"]),
			"dependant": false,
		})

	var dep_roles: Array[String] = [
		"Household Elder", "Apprentice Star-Student", "Priory Pilgrim", "Homestead Kin", "Town Weaver's Apprentice"
	]
	var bi_scan: int = 0
	while citizen_specs.size() < target_n:
		while bi_scan < home_slots.size() and used_bed[bi_scan] != 0:
			bi_scan += 1
		# the town is as many as its beds: no household past its last free bed (it wrapped round onto taken beds before)
		if bi_scan >= home_slots.size():
			_dependants_unhoused = target_n - citizen_specs.size()
			break
		var dep_home: String = home_slots[bi_scan]
		used_bed[bi_scan] = 1
		bi_scan += 1
		var dep_idx: int = citizen_specs.size()
		var is_mesa_dep: bool = float(((places[dep_home] as Dictionary)["door"] as Vector3).y) > 20.0
		citizen_specs.append({
			"home_id": dep_home,
			"work_id": "",
			"role": "Novice Star-Student" if is_mesa_dep else dep_roles[dep_idx % dep_roles.size()],
			"shift": "day",
			"tier": "visiting_monk_scholar" if is_mesa_dep else "cempu_villager",
			"people": "jimjam",
			"dependant": true,
		})

	var workers_cnt: int = 0
	var deps_cnt: int = 0
	for ci: int in range(citizen_specs.size()):
		var cs: Dictionary = citizen_specs[ci]
		var hero_k: String = str(cs.get("hero_kind", ""))
		var is_hero: bool = hero_k != ""
		var is_f: bool = false if is_hero else (ci % 2 == 1)
		var fn_arr: Array[String] = FIRST_NAMES_F if is_f else FIRST_NAMES_M
		var full_name: String = str(cs["name"]) if cs.has("name") else ("%s %s" % [fn_arr[(ci * 7 + rng.randi_range(0, 5)) % fn_arr.size()], SURNAMES[(ci * 3 + rng.randi_range(0, 3)) % SURNAMES.size()]])
		var hid: String = str(cs["home_id"])
		var wid_c: String = str(cs["work_id"])
		var is_dep: bool = bool(cs["dependant"])
		if is_dep:
			deps_cnt += 1
		else:
			workers_cnt += 1

		var home_p: Dictionary = places[hid] as Dictionary
		(home_p["residents"] as Array).append(ci)
		if wid_c != "" and places.has(wid_c):
			((places[wid_c] as Dictionary)["workers"] as Array).append(ci)

		var home_spots: Array = home_p["spots"] as Array
		var init_spot: Vector3 = home_spots[ci % home_spots.size()] as Vector3
		var role_s: String = str(cs["role"])
		var is_sacred: bool = role_s.contains("Astronomer") or role_s.contains("Priest") or role_s.contains("Ephemerist") or role_s.contains("Scribe") or role_s.contains("Student")
		var needs_d: Dictionary = {
			"eat": rng.randf_range(12.0, 46.0),
			"drink": rng.randf_range(10.0, 44.0),
			"sleep": rng.randf_range(8.0, 38.0),
			"socialize": rng.randf_range(14.0, 42.0),
			"relax": rng.randf_range(12.0, 40.0),
			"contemplate": rng.randf_range(10.0, 42.0),
			"material": rng.randf_range(8.0, 28.0),
		}
		var traits_d: Dictionary = {
			"sociable": 2.85 if hero_k == "phil" else (1.55 if hero_k == "barista" else rng.randf_range(0.75, 1.35)),
			"devout": 2.25 if hero_k == "ambro" else (0.30 if hero_k == "phil" else (rng.randf_range(1.15, 1.55) if is_sacred else rng.randf_range(0.75, 1.25))),
			"hardy": rng.randf_range(0.85, 1.25),
			"tavern_proclivity": 4.0 if hero_k == "phil" else 1.0,
		}
		var kit_c: Dictionary = {} if is_hero else _work_kit(role_s, int(cs.get("seed", 5000 + ci * 31)))
		var tool_name: String = str(cs.get("tool_name", _kit_tool(kit_c)))
		var citizen: Dictionary = {
			"idx": ci,
			"id": str(cs.get("id", "cit_%03d" % ci)),
			"name": full_name,
			"hero_kind": hero_k,
			"is_hero": is_hero,
			"sex": "f" if is_f else "m",
			"body": "mpfb_female" if is_f else "mpfb_male",
			"people": str(cs["people"]),
			"tier": str(cs["tier"]),
			"role": role_s,
			"dependant": is_dep,
			"home_id": hid,
			"work_id": wid_c,
			"shift": str(cs["shift"]),
			"rest_day": -1 if is_hero else KTownRota.rest_day(ci),
			"seed": int(cs.get("seed", 5000 + ci * 31)),
			"needs": needs_d,
			"traits": traits_d,
			"happiness": 86.0 if is_hero else 82.0,
			"mood": "thriving",
			"eff": 1.12 if is_hero else 1.08,
			"loyalty": rng.randf_range(0.76, 0.94),
			"clothes_wear": rng.randf_range(0.05, 0.25) if is_hero else rng.randf_range(0.05, 0.42),
			"tool_name": tool_name,
			"kit": kit_c,
			"tools_in_hand": false,
			"tool_wear": rng.randf_range(0.04, 0.22) if is_hero else rng.randf_range(0.05, 0.45),
			"purse_seed_t": 18.0 if is_hero else rng.randf_range(2.5, 8.5),
			"carrying_good": "",
			"carrying_qty": 0.0,
			"porter_cargo_good": "",
			"porter_cargo_qty": 0.0,
			"porter_dst_id": "",
			"cooked_bonus_until": -999.0,
			"venues_visited": {},
			"meals_count": 0,
			"drinks_count": 0,
			"sleeps_count": 0,
			"act": "RELAX",
			"place_id": hid,
			"spot": init_spot,
			"exact_spot": false,
			"exact_y": bool(home_p.get("subterranean", false)) or float(init_spot.y) > 12.0,
			"has_look_target": false,
			"look_target": Vector3.ZERO,
			"task_end_min": 0.0,
			"travel_start_min": 0.0,
			"travel_end_min": 0.0,
			"path_pts": [],
			"path_snaps": [],
			"path_cum": [],
			"path_total_m": 0.0,
			"errand_kind": "",
			"errand_good": "",
			"pos": init_spot,
			"yaw": rng.randf() * TAU,
			"moving": false,
			"hidden": false,
			"tunic_col": _color_for_tier(str(cs["tier"]), ci),
			"combat": _build_initial_combat_profile(hero_k, role_s, ci),
			"disposition_base": 74.0 if hero_k == "phil" else (82.0 if hero_k == "ambro" else (80.0 if hero_k == "barista" else rng.randf_range(32.0, 68.0))),
			"disposition": 75.0,
			"household_id": -1,
			"age_bracket": "adult",
			"ties": [],
			"conv_partner_idx": -1,
			"conv_listener": false,
		}
		# what this citizen carries, wears and holds: the same inventory the player's characters have (krator/items),
		# its places and what it carries freely by the citizen's own strength
		citizen["inv"] = KInventory.new(float((citizen["combat"] as Dictionary)["strength"]))
		citizen["bag"] = {}
		_recompute_citizen_mood(citizen, 0.0)
		citizens.append(citizen)

	metrics["population"] = citizens.size()
	metrics["workers"] = workers_cnt
	metrics["dependants"] = deps_cnt
	metrics["homeless"] = 0


# ---------------------------------------------------------------------------------------------------------------------
# Items and inventories (krator/items): a good in a citizen's hands is an item with the weight of its measure, carried
# in the citizen's own inventory; what the citizen's strength does not carry freely slows the walk.
# ---------------------------------------------------------------------------------------------------------------------

## the item a good is, in the shared item table
static func item_of(good: String) -> String:
	return "good:" + good


func _register_goods_as_items() -> void:
	for g_v: Variant in SkywatchItemCatalogScript.ITEM_SPECS:
		var sp: Dictionary = SkywatchItemCatalogScript.ITEM_SPECS[g_v]
		var rec := {"n": str(sp.get("label", g_v)), "kg": float(sp.get("unit_kg", 1.0)), "cat": "food" if bool(sp.get("food", false)) else "goods",
			"mat": "food" if bool(sp.get("food", false)) else "wood", "goods": true}
		var glb := "res://data/props/trade/%s.glb" % str(sp.get("trade_glb", ""))
		if str(sp.get("trade_glb", "")) != "" and FileAccess.file_exists(glb):
			rec["glb"] = glb
		KItems.register(item_of(str(g_v)), rec)


## into and out of a citizen's own inventory, by measure
## Tools are things (the owner, 2026-12-10): each tool of a citizen's kit is a record kept at its owner's work place
## (on the workshop's rack, at the field's shed, in the gate's guardroom; at home for one with no work place) and in
## hand only while its owner works there. A new tool bought for a worn one is carried to the work place and takes its
## place there; the worn one is scrapped.
func _build_tools() -> void:
	tools.clear()
	for c: Dictionary in citizens:
		for side: String in ["R", "L"]:
			var kind: String = str((c.get("kit", {}) as Dictionary).get(side, ""))
			if kind == "":
				continue
			tools.append({"id": "tool_%04d" % tools.size(), "kind": kind, "owner": int(c["idx"]), "side": side,
				"at": _tool_keep_place(c), "carrier": -1})


func _tool_keep_place(c: Dictionary) -> String:
	var wid: String = str(c.get("work_id", ""))
	return wid if wid != "" and places.has(wid) else str(c["home_id"])


## a tool is in its owner's hand while the owner works at the place it is kept, else on its rack there
func _sync_tools() -> void:
	if tools.is_empty():
		_build_tools()
	var in_hand: Dictionary = {}
	for c: Dictionary in citizens:
		var keep: String = _tool_keep_place(c)
		var at_work: bool = str(c["act"]) == "WORK" and str(c["place_id"]) == keep and sim_minute >= float(c.get("travel_end_min", 0.0))
		c["tools_in_hand"] = at_work
		in_hand[int(c["idx"])] = at_work
		# bought cloth, once home, is made up into the household's clothes
		if str(c.get("carrying_good", "")) == "cloth" and str(c["place_id"]) == str(c["home_id"]) and not bool(c.get("moving", false)) and sim_minute >= float(c.get("travel_end_min", 0.0)):
			_carry_out(c, "cloth")
			c["carrying_good"] = ""
			c["carrying_qty"] = 0.0
			c["clothes_wear"] = 0.0
			metrics["cloth_made_up"] = int(metrics.get("cloth_made_up", 0)) + 1
		if at_work and bool(c.get("new_tool", false)):
			c["new_tool"] = false
			c["tool_wear"] = 0.0
			if str(c.get("carrying_good", "")) == "fine_tools":
				_carry_out(c, "fine_tools")
				c["carrying_good"] = ""
				c["carrying_qty"] = 0.0
			metrics["tools_replaced"] = int(metrics.get("tools_replaced", 0)) + 1
	for tl: Dictionary in tools:
		var oi: int = int(tl["owner"])
		if bool(in_hand.get(oi, false)):
			tl["carrier"] = oi
			tl["at"] = ""
		else:
			tl["carrier"] = -1
			tl["at"] = _tool_keep_place(citizens[oi])


## the tools resting at a place (a workshop's rack): kind -> count
func get_tools_at(pid: String) -> Dictionary:
	var out: Dictionary = {}
	for tl: Dictionary in tools:
		if str(tl["at"]) == pid:
			out[str(tl["kind"])] = int(out.get(str(tl["kind"]), 0)) + 1
	return out


func _carry_in(c: Dictionary, good: String, qty: float) -> void:
	if c.has("inv") and good != "" and qty > 0.0:
		(c["inv"] as RefCounted).call("add_bulk", item_of(good), qty)


func _carry_out(c: Dictionary, good: String, qty: float = -1.0) -> void:
	if c.has("inv") and good != "":
		(c["inv"] as RefCounted).call("remove_bulk", item_of(good), qty)


# ---- two porters and a crate ----------------------------------------------------------------------------------------

func _porters() -> Array:
	if _porter_idx.is_empty():
		for ci: int in range(citizens.size()):
			if str((citizens[ci] as Dictionary)["role"]) == "Mesa Undercroft Porter":
				_porter_idx.append(ci)
	return _porter_idx


## a porter as a carrier on the order book (KTownCarry.carrier "porter": its free carry, PORTER_LOAD_SHARE of its
## strength), made once
func _porter_carrier(c: Dictionary) -> Dictionary:
	if not c.has("book_carrier"):
		var st: float = float((c["inv"] as RefCounted).get("strength")) if c.has("inv") else KTownCarry.CARRY_KG["adult"]
		c["book_carrier"] = KTownCarry.carrier("porter", "cit:%d" % int(c["idx"]), {"cap_kg": st * PORTER_LOAD_SHARE})
	return c["book_carrier"] as Dictionary


## another porter standing idle where this one is, with empty hands: the other end of the crate. -> index or -1
func _find_porter_mate(c: Dictionary) -> int:
	var here: String = str(c["place_id"])
	for ci_v: Variant in _porters():
		var m: Dictionary = citizens[int(ci_v)]
		if int(ci_v) == int(c["idx"]) or str(m["place_id"]) != here or bool(m["moving"]) or str(m["act"]) != "WORK":
			continue
		if str(m.get("porter_cargo_good", "")) != "" or str(m.get("team_role", "")) != "" or bool(m.get("hidden", false)):
			continue
		return int(ci_v)
	return -1


## the measures of a good two porters carry between them: a share of what the two lift together, less the crate
func team_load_units(a: Dictionary, b: Dictionary, good: String) -> float:
	var both: Dictionary = KInventory.can_lift(0.0, [float((a["inv"] as RefCounted).get("strength")), float((b["inv"] as RefCounted).get("strength"))])
	var kg: float = maxf(0.0, float(both["have"]) * TEAM_LOAD_SHARE - TEAM_CRATE_TARE_KG)
	return clampf(kg / maxf(1.0, SkywatchItemCatalogScript.get_item_unit_kg(good)), 2.0, 12.0)


## the lead has the load on the books (porter_cargo_*); each carries half its weight; the mate is sent the same way
## -> the sim minutes the lead waits before setting off (the mate's walk to the crate, and the lift)
func _start_team(lead: Dictionary, mate_i: int, good: String, qty: float, dst_id: String) -> float:
	var mate: Dictionary = citizens[mate_i]
	lead["team_role"] = "lead"
	lead["team_mate"] = mate_i
	mate["team_role"] = "mate"
	mate["team_lead"] = int(lead["idx"])
	_carry_in(lead, good, qty * 0.5)
	_carry_in(mate, good, qty * 0.5)
	# the crate stays on the ground until the second porter has walked to its other end: the lead waits by it that
	# long, then the two lift it and go
	var via: Array = _dock_via(mate["pos"] as Vector3, lead["pos"] as Vector3) if str(lead["place_id"]) == DOCK else []
	var way: Array = [mate["pos"]] + via + [lead["pos"]]
	var way_m := PackedFloat32Array([0.0])
	var flat: Array = [false]
	for i: int in range(1, way.size()):
		way_m.append(way_m[-1] + (way[i - 1] as Vector3).distance_to(way[i] as Vector3))
		flat.append(false)
	var gather_min: float = maxf(0.06, way_m[-1] / WALK_M_PER_MIN) + TEAM_LIFT_MIN
	# (the two as one carrier on the order book: KTownCarry.team, their strengths summed)
	team_hauls.append({"lead": int(lead["idx"]), "mate": mate_i, "good": good, "qty": qty, "carried": false, "node": null, "up": 0.0,
		"gather_way": [way, flat, way_m], "t_start": sim_minute, "depart": sim_minute + gather_min, "synced": false,
		"carrier": KTownCarry.team("team:%d" % int(lead["idx"]), [_porter_carrier(lead), _porter_carrier(mate)])})
	_assign_task(mate, {"act": "WORK", "place_id": dst_id, "dur": 12.0, "errand_kind": "", "errand_good": "", "depart_delay": gather_min}, sim_minute, false)
	metrics["team_hauls"] = int(metrics.get("team_hauls", 0)) + 1
	metrics["team_kg_hauled"] = float(metrics.get("team_kg_hauled", 0.0)) + qty * SkywatchItemCatalogScript.get_item_unit_kg(good)
	return gather_min


## the load is down: both have their hands and their own weight back
func _end_team(lead: Dictionary) -> void:
	if str(lead.get("team_role", "")) != "lead":
		return
	for i: int in range(team_hauls.size() - 1, -1, -1):
		var th: Dictionary = team_hauls[i]
		if int(th["lead"]) != int(lead["idx"]):
			continue
		var mate: Dictionary = citizens[int(th["mate"])]
		_carry_out(mate, str(th["good"]))
		_carry_out(lead, str(th["good"]))
		mate["team_role"] = ""
		mate["team_lead"] = -1
		if th.get("node") is Node3D and is_instance_valid(th["node"]):
			(th["node"] as Node3D).queue_free()
		team_hauls.remove_at(i)
	lead["team_role"] = ""
	lead["team_mate"] = -1


## a team's crate drawn where it is: between its carriers at the waist while they walk, set down beside the lead when
## they stand; hidden far from the viewer
func _update_team_crates(viewer_pos: Vector3, dt: float) -> void:
	for th_v: Variant in team_hauls:
		var th: Dictionary = th_v
		var lp: Vector3 = (citizens[int(th["lead"])] as Dictionary)["pos"]
		var near: bool = lp.distance_to(viewer_pos) < 110.0 and not bool((citizens[int(th["lead"])] as Dictionary).get("hidden", false))
		th["up"] = clampf(float(th.get("up", 0.0)) + (dt / 0.6 if bool(th["carried"]) else -dt / 0.6), 0.0, 1.0)
		if not near:
			if th.get("node") is Node3D and is_instance_valid(th["node"]):
				(th["node"] as Node3D).visible = false
			continue
		if not (th.get("node") is Node3D) or not is_instance_valid(th["node"]):
			if _team_crate_tpl == null and FileAccess.file_exists(TEAM_CRATE_GLB):
				var doc := GLTFDocument.new()
				var st := GLTFState.new()
				preload("res://krator/glb_mips.gd").want(st)
				if doc.append_from_file(TEAM_CRATE_GLB, st) == OK:
					var holder := Node3D.new()
					var model := doc.generate_scene(st) as Node3D
					var bb := AABB()
					var first := true
					for mi_v: Variant in model.find_children("*", "MeshInstance3D", true, false):
						var mi := mi_v as MeshInstance3D
						var b: AABB = mi.transform * mi.mesh.get_aabb()
						bb = b if first else bb.merge(b)
						first = false
					if not first:
						model.position = Vector3(-bb.get_center().x, -bb.position.y, -bb.get_center().z)
						_team_crate_half = bb.size * 0.5
					holder.add_child(model)
					_team_crate_tpl = holder
			if _team_crate_tpl == null:
				continue
			var crate := _team_crate_tpl.duplicate() as Node3D
			crate.name = "TeamCrate_%d" % int(th["lead"])
			add_child(crate)
			th["node"] = crate
		var tp: Dictionary = _team_pose(th)
		var node := th["node"] as Node3D
		node.visible = true
		node.global_transform = Transform3D(Basis(tp["left"] as Vector3, -float(tp["pitch"])) * Basis(Vector3.UP, float(tp["yaw"])), tp["center"] as Vector3)


## the hands of a crate's carrier on its handholds (KCharFigure.hands_on), for the figure that draws the citizen now;
## any other figure's hands are its own
func _team_hands(c: Dictionary, npc_e: Dictionary) -> void:
	var fig: Variant = npc_e.get("fig")
	if not (fig is KCharFigure):
		return
	var kf := fig as KCharFigure
	var role: String = str(c.get("team_role", ""))
	var goals := {}
	if role != "":
		var lead_i: int = int(c["idx"]) if role == "lead" else int(c.get("team_lead", -1))
		for th_v: Variant in team_hauls:
			var th: Dictionary = th_v
			if int(th["lead"]) != lead_i or not bool(th["carried"]) or float(th.get("up", 0.0)) < 0.5:
				continue
			var tp: Dictionary = _team_pose(th)
			var fwd: Vector3 = tp["fwd"]
			var left: Vector3 = tp["left"]
			var gw: float = minf(float(tp["wid"]), 0.24)
			# the lead holds the front end (behind her, where her arms hang back to it), the mate the rear end (before her); the wrists a little short
			var end_s: float = 1.0 if role == "lead" else -1.0
			# (hers go no higher behind her than her arms do: a tall lead has it lower than the mate)
			var hold_y: float = float(tp["grip_y"]) - (maxf(TEAM_GRIP_H - kf.holds_behind(), 0.0) if role == "lead" else 0.0)
			var at: Vector3 = (tp["center"] as Vector3) + (fwd * (end_s * (float(tp["len"]) - 0.02 + 0.07)) + Vector3(0.0, hold_y, 0.0)).rotated(left, -float(tp["pitch"]))
			goals = {"L": at + left * gw, "R": at - left * gw}
	if not goals.is_empty():
		kf.hands_on = goals
	elif not kf.hands_on.is_empty():
		kf.hands_on = {}


## where a team's mate is to be: the crate's length behind the lead, and as they walk as high as their way is there
func _team_rear(th: Dictionary, motion_min: float, drawn: bool) -> Vector3:
	var la: Dictionary = citizens[int(th["lead"])]
	var ma: Dictionary = citizens[int(th["mate"])]
	var tp: Dictionary = _team_pose(th)
	var gap: float = float(tp["len"]) * 2.0 + TEAM_STAND_OFF[0] + TEAM_STAND_OFF[1]
	var rear: Vector3 = (la["pos"] as Vector3) - (tp["fwd"] as Vector3) * gap
	ma["on_way"] = null
	if bool(la["moving"]) and bool(th["synced"]):
		_walk_place(ma, motion_min, drawn, gap)
		rear.y = (ma["pos"] as Vector3).y if ma["on_way"] == null else ways.height(ma["on_way"], rear, (ma["pos"] as Vector3).y, drawn)
	return rear


## where a team's crate is and how its carriers hold it: {center (its base's middle), yaw, carried, fwd, left, len, wid, grip_y,
## pitch: how far its front end is up over its rear end, on a stair}
func _team_pose(th: Dictionary) -> Dictionary:
	var la: Dictionary = citizens[int(th["lead"])]
	var ma: Dictionary = citizens[int(th["mate"])]
	var half := _team_crate_half
	var long_x: bool = half.x > half.z
	var len_h: float = half.x if long_x else half.z
	var wid_h: float = half.z if long_x else half.x
	var yw: float = float(la["yaw"])
	var fwd := Vector3(sin(yw), 0.0, cos(yw))
	var left := Vector3(cos(yw), 0.0, -sin(yw))
	var lp: Vector3 = la["pos"]
	var grip_y: float = minf(half.y * 2.0, 0.78) * 0.86
	var carried: bool = bool(th.get("carried", false))
	var base: Vector3 = lp - fwd * (len_h + TEAM_STAND_OFF[1])
	var pitch: float = atan2(lp.y - float((ma["pos"] as Vector3).y), len_h * 2.0 + TEAM_STAND_OFF[0] + TEAM_STAND_OFF[1]) if carried else 0.0
	base.y = (lp.y + float((ma["pos"] as Vector3).y)) * 0.5 + clampf(TEAM_GRIP_H - grip_y, 0.05, 0.6) * smoothstep(0.0, 1.0, float(th.get("up", 0.0)))
	# (it tilts about the middle of its handholds: its two ends stay as far from those who hold them. And the one who goes up
	# before it cannot stoop for it behind her: its front end is as high over her feet as on the level, the other the higher)
	base += Vector3(0.0, grip_y, 0.0) - Vector3(0.0, grip_y, 0.0).rotated(left, -pitch) + Vector3(0.0, maxf(0.0, tan(pitch)) * TEAM_STAND_OFF[1], 0.0)
	return {"center": base, "yaw": yw + (PI * 0.5 if long_x else 0.0), "carried": carried, "fwd": fwd, "left": left, "len": len_h, "wid": wid_h, "grip_y": grip_y,
		"pitch": pitch}


# ---- porters with nothing to carry, and carts to unload ----------------------------------------------------------------

## in the ring where the porters wait (not on the stair over it), and inside the dock
static func _in_rest_ring(p: Vector3) -> bool:
	return p.distance_to(PORTER_REST_AT) < 2.0


static func _in_dock(p: Vector3) -> bool:
	return p.z < DOCK_DOOR.z - 0.4 and p.x < DOCK_DOOR.x + 10.0


## what a walk between two spots of the dock, of the yard outside its door or of the place where the porters wait goes by:
## the door when only one of the two is inside, and the porters' own way when only one is in their ring
static func _dock_via(from: Vector3, to: Vector3) -> Array:
	var way: Array = [DOCK_DOOR] if _in_dock(from) != _in_dock(to) else []
	if _in_rest_ring(from) == _in_rest_ring(to):
		return way
	var far: Vector3 = to if _in_rest_ring(from) else from
	var out: Array = PORTER_REST_WAY.duplicate()
	if far.x < -10.8:
		out.append(Vector3(clampf(DOCK_DOOR.x if _in_dock(far) else far.x, -14.7, -10.8), PORTER_REST_AT.y, BAY_AISLE_Z))
	out.append_array(way)
	if _in_rest_ring(to):
		out.reverse()
	return out


## nothing to carry: the porters wait together by the dock, some sitting and some standing, in a ring so that
## they face each other, and look again for work every few minutes
func _porter_rest_task(c: Dictionary) -> Dictionary:
	var ring: Array = _porters()
	var i: int = maxi(0, ring.find(int(c["idx"])))
	# (the ring is open where the way comes in)
	var open_to: Vector3 = PORTER_REST_WAY[1] - PORTER_REST_AT
	var a: float = atan2(open_to.z, open_to.x) + lerpf(TAU / 12.0, TAU * 11.0 / 12.0, float(i) / float(maxi(1, ring.size() - 1)))
	var spot: Vector3 = PORTER_REST_AT + Vector3(cos(a), 0.0, sin(a)) * 1.6
	c["porter_state"] = "rest"
	return {"act": "WORK", "place_id": DOCK, "dur": 5.0, "errand_kind": "", "errand_good": "", "custom_spot": spot, "exact_spot": true, "exact_y": true,
		"look_target": PORTER_REST_AT, "walk_in_place": true}


## a cart standing at the dock with its load still on it: this porter goes to it for a load (the load is spoken for on
## the cart until the porter is there to take it). -> the task, or {} when no cart needs hands
func _porter_unload_task(c: Dictionary) -> Dictionary:
	for ki: int in range(carts.size()):
		var ct: Dictionary = carts[ki]
		if str(ct["state"]) != "unloading" or str(ct.get("place_id", "")) != DOCK:
			continue
		var free_q: float = float(ct["qty"]) - float(ct.get("reserved", 0.0))
		if free_q < 0.25:
			continue
		var take: float = minf(porter_load_units(c, str(ct["good"])), free_q)
		ct["reserved"] = float(ct.get("reserved", 0.0)) + take
		c["porter_state"] = "to_cart"
		c["cart_idx"] = ki
		c["cart_take"] = take
		var cpos: Vector3 = ct["pos"]
		var side: float = 1.45 if int(c["idx"]) % 2 == 0 else -1.45
		var spot: Vector3 = cpos + Vector3(side, 0.0, 0.7 * float(int(c["idx"]) % 3 - 1))
		spot.y = _snap_vehicle_ground_y(spot)
		return {"act": "WORK", "place_id": DOCK, "dur": 0.5, "errand_kind": "", "errand_good": "", "custom_spot": spot, "exact_spot": true, "exact_y": true,
			"look_target": cpos, "walk_in_place": true}
	return {}


## the porter has reached the cart: the load comes off it into the porter's hands
func _porter_take_from_cart(c: Dictionary) -> void:
	var ki: int = int(c.get("cart_idx", -1))
	var want: float = float(c.get("cart_take", 0.0))
	c["porter_state"] = ""
	c["cart_idx"] = -1
	c["cart_take"] = 0.0
	if ki < 0 or ki >= carts.size():
		return
	var ct: Dictionary = carts[ki]
	ct["reserved"] = maxf(0.0, float(ct.get("reserved", 0.0)) - want)
	if str(ct["state"]) != "unloading" or str(ct["good"]) == "":
		return
	var got: float = minf(want, float(ct["qty"]))
	if got < 0.01:
		return
	ct["qty"] = float(ct["qty"]) - got
	c["porter_cargo_good"] = str(ct["good"])
	c["porter_cargo_qty"] = got
	c["porter_dst_id"] = DOCK
	_carry_in(c, str(ct["good"]), got)
	c["porter_state"] = "from_cart"
	var day_c: int = int(floorf(sim_minute / 1440.0))
	c["porter_loads"] = (int(c.get("porter_loads", 0)) if int(c.get("porter_loads_day", -1)) == day_c else 0) + 1
	c["porter_loads_day"] = day_c
	metrics["cart_loads_carried"] = int(metrics.get("cart_loads_carried", 0)) + 1


## a cart's whole load into its destination's stock at once (the drover's own work; overflow to a store with room)
func _cart_drop_all(ct: Dictionary, now_min: float) -> void:
	var dst_id_c: String = str(ct["dst_id"])
	var g_d: String = str(ct["good"])
	var q_d: float = float(ct["qty"])
	if g_d != "" and q_d > 0.0:
		var placed_q: float = _add_clamped_stock(dst_id_c, "stock", g_d, q_d)
		if placed_q < q_d:
			var rem_o: float = q_d - placed_q
			# what the place had no room for stays on the cart, which takes it on to a store with room, or back to where it was loaded
			var fb_to: String = ""
			var fb_room: float = 0.25
			for fb_wh: String in ["sw_town_granary", "sw_east_granary", "sw_customs_warehouse", "sw_caravanserai", "sw_mesa_cliff_vault", str(ct.get("loaded_at", ""))]:
				if not places.has(fb_wh) or (fb_to != "" and fb_wh == str(ct.get("loaded_at", ""))):
					continue
				var r_fb: float = _cart_room_for(fb_wh, g_d, ct)
				if fb_wh != dst_id_c and r_fb > fb_room and _yard_open(ct, dst_id_c, fb_wh):
					fb_to = fb_wh
					fb_room = r_fb
			if fb_to != "":
				ct["qty"] = rem_o
				ct["src_id"] = dst_id_c
				ct["dst_id"] = fb_to
				ct["want_q"] = 0.0
				ct["place_id"] = dst_id_c
				_route_cart(ct, fb_to, now_min)
				ct["state"] = "to_dropoff"
				return
			if rem_o > 1e-4:
				# no store has room: the load stays on the cart, which stands in its bay and tries again in a while
				ct["qty"] = rem_o
				ct["want_q"] = 0.0
				ct["place_id"] = dst_id_c
				ct["state"] = "to_dropoff"
				ct["travel_end_min"] = now_min + 20.0
				metrics["cart_waits_for_room"] = int(metrics.get("cart_waits_for_room", 0)) + 1
				return
	ct["qty"] = 0.0
	ct["good"] = ""
	ct["reserved"] = 0.0
	ct["place_id"] = dst_id_c
	ct["state"] = "idle"
	ct["travel_end_min"] = now_min + 3.5
	metrics["cart_deliveries"] = int(metrics["cart_deliveries"]) + 1


## the measures of a good a porter takes in one load: by the porter's own strength
func porter_load_units(c: Dictionary, good: String) -> float:
	var inv: RefCounted = c["inv"]
	var spare := maxf(0.0, float(inv.call("cap_kg")) * PORTER_LOAD_SHARE - float(inv.call("worn_kg")))
	return clampf(spare / maxf(1.0, SkywatchItemCatalogScript.get_item_unit_kg(good)), 1.5, 6.0)


## shopping carried home: what a citizen bought is in the citizen's bag (and inventory) until the citizen is home, and
## only then in the pantry
func _deliver_bag(c: Dictionary, to_place: String) -> void:
	var bag: Dictionary = c.get("bag", {}) as Dictionary
	if bag.is_empty():
		return
	var dst: String = to_place if places.has(to_place) else str(c["home_id"])
	var pan: Dictionary = (places[dst] as Dictionary)["pantry"] as Dictionary
	# into the larder as far as it has room: what does not fit stays in the shopper's bag, never heaped past the larder
	var kept: Dictionary = {}
	for g_v: Variant in bag:
		var put: float = float(bag[g_v])
		if _has_hold(dst, "pantry"):
			put = minf(put, _hold_room(dst, str(g_v), "pantry"))
		if put > 1e-6:
			pan[g_v] = float(pan.get(g_v, 0.0)) + put
			_carry_out(c, str(g_v), put)
		if float(bag[g_v]) - put > 1e-6:
			kept[g_v] = float(bag[g_v]) - put
	bag.clear()
	for k_v: Variant in kept:
		bag[k_v] = kept[k_v]
	c["carrying_good"] = ""
	c["carrying_qty"] = 0.0
	metrics["bags_brought_home"] = int(metrics.get("bags_brought_home", 0)) + 1



## whether any of a shopper's bag would go into the larder at home now (what a full larder cannot take is carried on
## until there is room, not taken home again and again)
func _bag_fits_home(c: Dictionary, hid: String) -> bool:
	if not places.has(hid) or not _has_hold(hid, "pantry"):
		return true
	for g_v: Variant in (c.get("bag", {}) as Dictionary):
		if _hold_room(hid, str(g_v), "pantry") >= 0.25:
			return true
	return false

## the figure a citizen is drawn by now (null when it is not embodied, or not in sight)
func get_citizen_figure(cit_idx: int, any_state: bool = false) -> Node3D:
	if sim_crowd == null or not _citizen_to_slot.has(cit_idx):
		return null
	var pool: Array = sim_crowd.get("npcs")
	var slot := int(_citizen_to_slot[cit_idx])
	if slot < 0 or slot >= pool.size():
		return null
	var e: Dictionary = pool[slot]
	for key: String in ["fig", "actor"]:
		var n: Variant = e.get(key)
		if n is Node3D and is_instance_valid(n) and ((n as Node3D).is_visible_in_tree() or any_state):
			return n
	return null


func get_cart_node(cart_idx: int) -> Node3D:
	return _cart_nodes[cart_idx] if cart_idx >= 0 and cart_idx < _cart_nodes.size() and _cart_nodes[cart_idx] != null and is_instance_valid(_cart_nodes[cart_idx]) else null


## a citizen's own inventory, with what it wears and holds as it is drawn now (the clothes are the drawn figure's)
func get_citizen_inventory(cit_idx: int) -> RefCounted:
	if cit_idx < 0 or cit_idx >= citizens.size() or not (citizens[cit_idx] as Dictionary).has("inv"):
		return null
	var c: Dictionary = citizens[cit_idx]
	var inv: RefCounted = c["inv"]
	var fig := get_citizen_figure(cit_idx)
	if fig is KCharFigure and (fig as KCharFigure).record is Dictionary:
		inv.call("wear_from", (fig as KCharFigure).record, {})
	_sync_citizen_hands(c)
	return inv


## what the status window shows of a citizen's load: {carry: {cur, max, speed}, equipment}
func get_citizen_carry_data(cit_idx: int) -> Dictionary:
	if cit_idx < 0 or cit_idx >= citizens.size() or not (citizens[cit_idx] as Dictionary).has("inv"):
		return {}
	var c: Dictionary = citizens[cit_idx]
	var inv: RefCounted = c["inv"]
	_sync_citizen_hands(c)
	return {"carry": {"cur": float(inv.call("load_kg")), "max": float(inv.call("cap_kg")), "speed": float(inv.call("speed"))}, "equipment": true}


## the tools a citizen's work puts in the hands are worn items (a load of goods is not: what a shopper has in hand is the
## goods themselves, and a porter's load is drawn on him)
func _sync_citizen_hands(c: Dictionary) -> void:
	var inv: RefCounted = c["inv"]
	var worn: Dictionary = inv.get("worn")
	var want: Dictionary = {}
	if str(c.get("porter_cargo_good", "")) == "" and str(c.get("carrying_good", "")) == "":
		var hs := _hold_spec_for_citizen(c)
		if hs.get("R") != null and KItems.has_item(str(hs["R"])):
			want["hand_r"] = str(hs["R"])
		if hs.get("L") != null and KItems.has_item(str(hs["L"])):
			want["hand_l"] = str(hs["L"])
	for hslot: String in ["hand_r", "hand_l"]:
		if want.has(hslot):
			worn[hslot] = want[hslot]
		else:
			worn.erase(hslot)


## a trade's work kit: the tools its people own and hold at work, {"R", "L", "both"} (one table: the tool a citizen owns,
## wears out and replaces is the one in their hand). An empty kit: a trade whose work is with empty hands (a porter
## between loads, an astronomer at the eyepiece is kept empty by the hold rules).
static func _work_kit(r: String, seed_i: int = 0) -> Dictionary:
	if r.contains("Porter"):
		return {}
	elif r.contains("Guard") or r.contains("Sentinel"):
		return {"R": "msh_xanadu_spear", "L": "msh_xanadu_oval_shield"}
	elif r.contains("Farmer") or r.contains("Yeoman"):
		return {"R": "sickle", "L": "basket"} if seed_i % 2 == 0 else {"R": "hoe"}
	elif r.contains("Orchard"):
		return {"R": "pruning_shears", "L": "basket"}
	elif r.contains("Apothecary"):
		return {"L": "mortar_pestle", "R": "pruning_shears"}
	elif r.contains("Woodcutter"):
		return {"R": "axe"} if seed_i % 2 == 0 else {"R": "saw"}
	elif r.contains("Muleteer"):
		return {"R": "goad", "L": "lantern"}
	elif r.contains("Astrolabe Maker"):
		return {"R": "hammer", "L": "brass_astrolabe"}
	elif r.contains("Smith") or r.contains("smith") or r.contains("Mechanician") or r.contains("Collimator") or r.contains("Wheelwright"):
		return {"R": "hammer", "L": "smith_tongs"}
	elif r.contains("Optician"):
		return {"R": "jj_emerald_collimator_loupe"}
	elif r.contains("Clock-Keeper"):
		return {"R": "jj_three_wheel_escapement"}
	elif r.contains("Weaver") or r.contains("Outfitter"):
		return {"R": "shuttle"}
	elif r.contains("Block-Printer"):
		return {"R": "jj_kalamkari_dye_tray"}
	elif r.contains("Engraver"):
		return {"R": "jj_iron_stylus", "L": "jj_palm_pothi_bundle"}
	elif r.contains("Kilner"):
		return {"R": "ladle", "L": "bucket"}
	elif r.contains("Steam-Keeper"):
		return {"R": "bucket", "L": "ladle"}
	elif r.contains("Tapster"):
		return {"R": "jj_palm_arrack_gourd", "L": "cup"}
	elif r.contains("Brewer"):
		return {"R": "chai_kettle", "L": "ladle"}
	elif r.contains("Hosteler") or r.contains("Innkeeper") or r.contains("Hostel Keeper"):
		return {"L": "serving_tray", "R": "chai_kettle"}
	elif r.contains("Baker") or r.contains("Miller"):
		return {"R": "baker_peel", "both": true} if seed_i % 2 == 0 else {"R": "ladle", "L": "bowl"}
	elif r.contains("Fire-Keeper") or r.contains("Cantor"):
		return {"R": "censer"}
	elif r.contains("Star-Priest"):
		return {"R": "jj_sibyl_alabaster_censer"}
	elif r.contains("Chronicler"):
		return {"L": "jj_palm_pothi_bundle", "R": "jj_iron_stylus"} if r.contains("Truce") else {"L": "book", "R": "quill"}
	elif r.contains("Truce Witness"):
		return {"R": "jj_palm_pothi_bundle"}
	elif r.contains("Ephemerist") or r.contains("Scribe") or r.contains("Clerk") or r.contains("Binder"):
		return {"L": "abacus_ledger", "R": "quill"}
	elif r.contains("Assayer"):
		return {"R": "xan_mint_assay_balance"}
	elif r.contains("Watcher") or r.contains("Heliographer") or r.contains("Sight-Keeper"):
		return {"L": "brass_astrolabe", "R": "quill"}
	elif r.contains("Heliograph"):
		return {"R": "lantern"}
	elif r.contains("Astronomer") or r.contains("Observer"):
		return {"R": "brass_spyglass"}
	elif r.contains("Steward"):
		return {"R": "broom"}
	elif r.contains("Warden"):
		return {"R": "lantern", "L": "abacus_ledger"}
	elif r.contains("Factor") or r.contains("Stallholder") or r.contains("Provisioner") or r.contains("Tally") or r.contains("Barterer"):
		return {"L": "abacus_ledger"} if seed_i % 2 == 0 else {"L": "purse"}
	return {}


## the tool a citizen owns and wears out: the kit's main tool
static func _kit_tool(kit: Dictionary) -> String:
	return str(kit.get("R", kit.get("L", "")))


static func _build_initial_combat_profile(hero_k: String, role_s: String, seed_i: int) -> Dictionary:
	var is_guard: bool = role_s.contains("Guard") or role_s.contains("Sentinel") or role_s.contains("Bladesmith")
	var is_hardy_worker: bool = role_s.contains("Smith") or role_s.contains("Farmer") or role_s.contains("Woodcutter") or role_s.contains("Muleteer") or role_s.contains("Porter")
	var atk: float = 18.0 + float((seed_i * 7) % 14)
	var def_v: float = 17.0 + float((seed_i * 11) % 14)
	var tgh: float = 18.0 + float((seed_i * 5) % 15)
	var str_v: float = 17.0 + float((seed_i * 3) % 14)
	var ma_v: float = 14.0 + float((seed_i * 9) % 12)
	var armor_kg: float = 3.5
	var base_limb_hp: float = 100.0
	if hero_k == "phil":
		atk = 58.0; def_v = 54.0; tgh = 52.0; str_v = 48.0; ma_v = 44.0; armor_kg = 6.5; base_limb_hp = 115.0
	elif hero_k == "ambro":
		atk = 28.0; def_v = 36.0; tgh = 34.0; str_v = 26.0; ma_v = 38.0; armor_kg = 4.0; base_limb_hp = 100.0
	elif hero_k == "barista":
		atk = 30.0; def_v = 32.0; tgh = 38.0; str_v = 34.0; ma_v = 28.0; armor_kg = 3.0; base_limb_hp = 105.0
	elif is_guard:
		atk += 24.0; def_v += 24.0; tgh += 20.0; str_v += 18.0; armor_kg = 11.0; base_limb_hp = 110.0
	elif is_hardy_worker:
		atk += 8.0; tgh += 12.0; str_v += 14.0; armor_kg = 4.5
	var max_poise_v: float = roundf(40.0 + tgh * 0.8 + str_v * 0.4 + armor_kg * 0.5)
	var max_focus_v: float = roundf(100.0 + ma_v * 0.25)
	var limbs_d: Dictionary = {}
	for lk: String in ["head", "chest", "stomach", "left_arm", "right_arm", "left_leg", "right_leg"]:
		limbs_d[lk] = {"hp": base_limb_hp, "max_hp": base_limb_hp}
	return {
		"blood": 100.0,
		"max_blood": 100.0,
		"poise": max_poise_v,
		"max_poise": max_poise_v,
		"focus": max_focus_v,
		"max_focus": max_focus_v,
		"melee_attack": atk,
		"melee_defense": def_v,
		"toughness": tgh,
		"strength": str_v,
		"martial_arts": ma_v,
		"limbs": limbs_d,
	}


static func _hold_spec_for_citizen(c: Dictionary) -> Dictionary:
	# Anyone peering into a telescope or minaret alidade (`peer_eyepiece`) MUST keep both hands empty!
	if _clip_for_citizen_activity(c) == "peer_eyepiece":
		return {}
	# two porters with a crate between them have both hands on it
	if str(c.get("team_role", "")) != "":
		return {}
	var hk: String = str(c.get("hero_kind", ""))
	var act: String = str(c["act"])
	# a sleeper's hands are empty: anything carried is set down by the bed
	if act == "SLEEP":
		return {}
	if hk == "phil":
		return {}
	elif hk == "ambro":
		# (both his clips lift the left hand: the astrolabe stays in the right)
		var left: Variant = {"CONTEMPLATE": "lantern", "DRINK": "copper_lota", "EAT": "tandoori_naan"}.get(act)
		return {"R": "brass_astrolabe"} if left == null else {"L": left, "R": "brass_astrolabe"}
	elif hk == "barista":
		if act in ["DRINK", "EAT"]:                     # (both his clips lift the left hand)
			return {"L": "copper_lota" if act == "DRINK" else "chai_glass"}
		return {"R": "chai_kettle", "L": "chai_glass"} if act == "WORK" else {"R": "chai_glass"}
	if act == "DRINK":
		# in the hand the clip brings to the lips: standing (`drink`) the left, seated (`sit_drink`) the right
		return {"L": "copper_lota"} if _clip_for_citizen_activity(c) == "drink" else {"R": "copper_lota"}
	elif act == "EAT":
		return {"L": "tandoori_naan", "R": "chai_glass"} if int(c["seed"]) % 2 == 0 else {"L": "apricot_laddoo", "R": "chai_glass"}

	# (what a porter has is drawn on him as it is: npc_e["load"])
	var p_good: String = str(c.get("carrying_good", ""))
	if p_good != "":
		if SkywatchItemCatalogScript.ITEM_SPECS.has(p_good):
			var hp: String = str((SkywatchItemCatalogScript.ITEM_SPECS[p_good] as Dictionary).get("hand_prop", "sack"))
			return {"R": hp}
		return {"R": "sack"}

	# the kit is in hand only once it has been taken off its rack at the work place (`_sync_tools`)
	if act == "WORK" and c.has("kit"):
		return (c["kit"] as Dictionary).duplicate() if bool(c.get("tools_in_hand", false)) else {}
	return {}


static func _color_for_tier(tier_s: String, seed_i: int) -> Color:
	var v: float = float(seed_i % 7) / 6.0
	match tier_s:
		"skywatch_royal_eye", "astronomer_priest":
			return Color(lerpf(0.68, 0.84, v), lerpf(0.18, 0.28, v), lerpf(0.16, 0.24, v))
		"skywatch_ephemerist", "skywatch_heliographer":
			return Color(lerpf(0.82, 0.94, v), lerpf(0.58, 0.72, v), lerpf(0.18, 0.28, v))
		"visiting_monk_scholar", "skywatch_visiting_scholar":
			return Color(lerpf(0.56, 0.70, v), lerpf(0.24, 0.34, v), lerpf(0.16, 0.22, v))
		"skywatch_guard":
			return Color(lerpf(0.18, 0.26, v), lerpf(0.28, 0.38, v), lerpf(0.46, 0.58, v))
		"highland_farmer", "goldroot_apothecary", "lotus_gardener":
			return Color(lerpf(0.32, 0.48, v), lerpf(0.48, 0.62, v), lerpf(0.24, 0.34, v))
		"chai_wallah":
			return Color(lerpf(0.58, 0.74, v), lerpf(0.18, 0.28, v), lerpf(0.18, 0.26, v))
		"tandoor_baker":
			return Color(lerpf(0.84, 0.92, v), lerpf(0.80, 0.88, v), lerpf(0.68, 0.78, v))
		"calamine_smith":
			return Color(lerpf(0.42, 0.56, v), lerpf(0.28, 0.38, v), lerpf(0.16, 0.24, v))
		"pass_muleteer":
			return Color(lerpf(0.26, 0.38, v), lerpf(0.32, 0.44, v), lerpf(0.24, 0.34, v))
		"spice_merchant", "guild", "rich":
			return Color(lerpf(0.16, 0.28, v), lerpf(0.44, 0.58, v), lerpf(0.52, 0.66, v))
		"lotus_weaver":
			return Color(lerpf(0.62, 0.78, v), lerpf(0.24, 0.38, v), lerpf(0.46, 0.58, v))
	return Color(lerpf(0.66, 0.82, v), lerpf(0.56, 0.70, v), lerpf(0.42, 0.54, v))


# ===========================================================================
# 3B. PHYSICAL 3D STORAGE CONTAINERS & VOLUME / MASS / DENSITY BUDGETING
# ===========================================================================

func _add_storage_bay(
	pid: String,
	label_s: String,
	c_kind: String,
	world_pos: Vector3,
	yaw_r: float,
	bay_count: int,
	goods_filter: Array,
	always_open: bool = false,
	source_dict_key: String = "stock",
	currency_mode: String = "",
	spare_tools: Array = [],
	snap_ground: bool = false
) -> void:
	if not places.has(pid) or item_catalog == null or storage_root == null:
		return
	var use_p: Vector3 = world_pos
	if snap_ground and terrain != null and use_p.y < 10.0:
		use_p.y = float(terrain.height_at(use_p.x, use_p.z))
	var st_idx: int = storage_containers.size()
	var cap_d: Dictionary = SkywatchItemCatalogScript.get_container_capacity(c_kind, bay_count)
	var c_spec: Dictionary = SkywatchItemCatalogScript.CONTAINER_SPECS.get(c_kind, {}) as Dictionary
	var c_stack: int = 1 if always_open else int(c_spec.get("stack", 1))
	var node_c: Node3D = item_catalog.call("instantiate_storage_container", c_kind, {}, always_open, bay_count, "", c_stack) as Node3D
	node_c.position = use_p
	node_c.rotation.y = yaw_r
	var rec_meta: Dictionary = {
		"id": "storage_%03d" % st_idx,
		"name": label_s,
		"key": c_kind,
		"family": "Skywatch Storage Bay",
		"culture": "jimjam",
		"sim_storage_idx": st_idx,
		"place_id": pid,
	}
	node_c.set_meta("krator_piece_record", rec_meta)
	for mi_ch: Node in node_c.find_children("*", "MeshInstance3D", true, false):
		mi_ch.set_meta("krator_piece_record", rec_meta)
	# Lightweight non-blocking Area3D hitbox (`monitoring = false`) so clicking any crate/barrel/coffer hits cleanly without impeding Walker!
	var area := Area3D.new()
	area.name = "StoragePickArea"
	area.monitoring = false
	area.monitorable = false
	area.set_meta("krator_piece_record", rec_meta)
	var csz: Vector3 = (SkywatchItemCatalogScript.CONTAINER_SPECS.get(c_kind, {}) as Dictionary).get("size", Vector3(0.86, 0.72, 0.72)) as Vector3
	var g_box := AABB()
	var g_first := true
	for gp_v: Variant in (node_c.get_meta("storage_grid", []) as Array):
		var gb := AABB((gp_v as Vector3) - Vector3(csz.x * 0.5, 0.0, csz.z * 0.5), csz)
		g_box = gb if g_first else g_box.merge(gb)
		g_first = false
	var bshape := BoxShape3D.new()
	bshape.size = g_box.size + Vector3(0.16, 0.16, 0.16)
	var col_s := CollisionShape3D.new()
	col_s.shape = bshape
	col_s.position = g_box.get_center() + Vector3(0.0, 0.06, 0.0)
	area.add_child(col_s)
	node_c.add_child(area)
	storage_root.add_child(node_c)

	var entry: Dictionary = {
		"idx": st_idx,
		"id": "storage_%03d" % st_idx,
		"name": label_s,
		"place_id": pid,
		"container_kind": c_kind,
		"bay_count": bay_count,
		"cap_m3": float(cap_d["cap_m3"]),
		"cap_kg": float(cap_d["cap_kg"]),
		"tare_kg": float(cap_d["tare_kg"]),
		"pos": use_p,
		"always_open": always_open,
		"source_key": source_dict_key,
		"goods_filter": goods_filter,
		"currency_mode": currency_mode,
		"spare_tools": spare_tools,
		"node": node_c,
		"sec_base": -1,
		"sec_count": 0,
	}
	# the bay's sections join its place's hold for its source (its stock or its pantry): each a strip of one container's
	# floor that holds one good, up to its share of the container's room and strength and what its floor shows
	if currency_mode == "":
		var pl_d: Dictionary = places[pid] as Dictionary
		if not pl_d.has("sections"):
			pl_d["sections"] = {}
		var by_src: Dictionary = pl_d["sections"] as Dictionary
		if not by_src.has(source_dict_key):
			by_src[source_dict_key] = []
		var secs: Array = by_src[source_dict_key] as Array
		entry["sec_base"] = secs.size()
		var c_secs: Array = item_catalog.call("storage_sections", c_kind) as Array
		var unit_m3: float = float(cap_d["cap_m3"]) / float(maxi(1, bay_count))
		var unit_kg: float = float(cap_d["cap_kg"]) / float(maxi(1, bay_count))
		for u_i: int in range(maxi(1, bay_count)):
			for s_i: int in range(c_secs.size()):
				var cs: Dictionary = c_secs[s_i] as Dictionary
				secs.append({"bay": st_idx, "unit": u_i, "sec": s_i, "kind": c_kind, "accepts": goods_filter,
					"cap_m3": unit_m3 * float(cs["share"]), "cap_kg": unit_kg * float(cs["share"]),
					"bed": cs["bed"], "height": float(cs["height"])})
		entry["sec_count"] = secs.size() - int(entry["sec_base"])
	storage_containers.append(entry)
	((places[pid] as Dictionary)["container_indices"] as Array).append(st_idx)


## how many units of a good one section takes: its share of the container's room filled at the good's density, and its
## strength (CARGO.md: min(cap_kg, cap_m3 x density)); whole units. (Opened, it shows the good's parcels as far as its
## floor and depth lay them: a container is packed tighter than parcels set down on a cart bed.)
func _sec_cap_units(sec: Dictionary, good_id: String) -> float:
	var key: String = "%s|%d|%s" % [str(sec["kind"]), int(sec["sec"]), good_id]
	if _sec_cap_cache.has(key):
		return float(_sec_cap_cache[key])
	var u_kg: float = maxf(0.01, SkywatchItemCatalogScript.get_item_unit_kg(good_id))
	var u_m3: float = maxf(1e-5, SkywatchItemCatalogScript.get_item_unit_m3(good_id))
	var cap: float = floorf(minf(float(sec["cap_kg"]) / u_kg, float(sec["cap_m3"]) / u_m3) + 1e-6)
	_sec_cap_cache[key] = cap
	return cap


## where a place's goods lie: its stock (or pantry) laid into its sections, a good to a section. A section keeps its good
## while that good still needs it (the first ones filled, the last part full), and is given up when the good runs short;
## more of a good goes into empty sections that take it, the goods in name order. {"fill": [[good, units]...] by section,
## "over": {good: units that do not fit}}. The ledger stays the place's own: only which good is in which section is kept
## (KTownStore.sections_fill, RECONCILE step 3: the store module's sections; a works holds one empty section back for
## each good its recipe makes that has none, so its inputs cannot fill every section and leave its make no room)
func _place_hold(pid: String, source: String = "stock") -> Dictionary:
	var pl: Dictionary = places[pid] as Dictionary
	var secs: Array = ((pl.get("sections", {}) as Dictionary).get(source, []) as Array)
	if not pl.has("sec_goods"):
		pl["sec_goods"] = {}
	var by_src: Dictionary = pl["sec_goods"] as Dictionary
	if not by_src.has(source):
		by_src[source] = []
	var outs: Array = []
	if source == "stock":
		outs = ((pl.get("recipe", {}) as Dictionary).get("out", {}) as Dictionary).keys()
	return KTownStore.sections_fill(secs, by_src[source] as Array, pl.get(source, {}) as Dictionary, _sec_cap_units, outs)


## the room a place's hold has for a good, in units (KTownStore.sections_room)
func _hold_room(pid: String, good_id: String, source: String = "stock") -> float:
	var secs: Array = (((places[pid] as Dictionary)["sections"] as Dictionary)[source] as Array)
	return KTownStore.sections_room(secs, _place_hold(pid, source), good_id, _sec_cap_units)


## whether any section of a place's hold takes a good at all
func _hold_takes(pid: String, good_id: String, source: String) -> bool:
	for sec: Variant in (((places[pid] as Dictionary)["sections"] as Dictionary).get(source, []) as Array):
		if ((sec as Dictionary)["accepts"] as Array).has(good_id):
			return true
	return false


func _has_hold(pid: String, source: String) -> bool:
	return not ((((places[pid] as Dictionary).get("sections", {}) as Dictionary).get(source, []) as Array).is_empty())


func _build_storage_containers() -> void:
	storage_containers.clear()
	if storage_root != null:
		storage_root.queue_free()
	storage_root = Node3D.new()
	storage_root.name = "SimStorageRoot"
	add_child(storage_root)

	# 1. Sub-Observatory Mesa Basement Vaults & Ground-Level Freight Dock (`Mēsa Aṇḍar-Hōḷ`!)
	_add_storage_bay("sw_mesa_cliff_vault", "Dockside Royal Subsidy Rice Bins", "grain_bin", Vector3(-27.2, 4.53, 72.0), PI * 0.5, 22, ["rice", "frostoat", "flour"], true, "stock", "", ["satchel"])
	_add_storage_bay("sw_mesa_cliff_vault", "Dockside Kiln-Charcoal & Birch-Tar Ricks", "fuel_rick", Vector3(-27.2, 4.53, 63.0), PI * 0.5, 20, ["charcoal_fuel", "birch_tar"], true, "stock", "", ["axe"])
	_add_storage_bay("sw_mesa_cliff_vault", "Dockside Salt, Tea, Ivanchai & Folio Crates", "slatted_crate", Vector3(-27.2, 4.53, 54.0), PI * 0.5, 20, ["salt", "tea_leaves", "ivanchai", "palm_paper", "cotton_bale"], false)
	_add_storage_bay("sw_mesa_cliff_vault", "Dockside Heavy Bronze, Amber & Salvage Pallets", "slatted_crate", Vector3(-12.6, 4.53, 62.0), -PI * 0.5, 20, ["bronze_ingots", "ancient_salvage", "fine_tools", "almanacs", "amber", "placer_gold"], true)
	_add_storage_bay("sw_mesa_salt_relic_vault", "Assay Alcove Salt-Bond & Amber Strongboxes", "optic_strongbox", Vector3(-27.2, 4.54, 60.5), PI * 0.5, 6, ["salt", "amber", "placer_gold", "ancient_salvage"], true, "stock", "", ["abacus_ledger"])

	# Sub-Observatory West Optics & Clockwork Cellar (`sw_mesa_optics_cellar`, `y = +16.54 m`)
	_add_storage_bay("sw_mesa_optics_cellar", "Undercroft Annealed Lens-Blank Vault", "optic_strongbox", Vector3(-28.4, 16.54, -6.5), PI * 0.5, 20, ["lens_blanks", "brass_optics"], true, "stock", "", ["brass_astrolabe"])
	_add_storage_bay("sw_mesa_optics_cellar", "Roketstad Clockwork & Bronze Strongboxes", "slatted_crate", Vector3(-28.4, 16.54, 6.5), PI * 0.5, 18, ["precision_parts", "bronze_ingots", "fine_tools", "charcoal_fuel"], false, "stock", "", ["hammer"])

	# Sub-Observatory North Almanac Depository & Crown Bullion Vault (`sw_mesa_almanac_depository`, `y = +16.54 m`)
	_add_storage_bay("sw_mesa_almanac_depository", "Palm-Folio & Sacred Almanac Strongboxes", "optic_strongbox", Vector3(-8.5, 16.54, -12.5), PI * 0.5, 20, ["palm_paper", "almanacs", "charcoal_fuel"], true, "stock", "", ["reed_stylus"])
	_add_storage_bay("sw_mesa_almanac_depository", "Raja's Crown Subsidy Bullion Coffers", "treasury_coffer", Vector3(8.5, 16.54, -12.5), -PI * 0.5, 14, [], false, "stock", "treasury")

	# Sub-Observatory East Deep Provisions Cellar (`sw_mesa_provisions_cellar`, `y = +16.54 m`)
	_add_storage_bay("sw_mesa_provisions_cellar", "Deep Cellar Lotus-Rice & Frostoat Bins", "grain_bin", Vector3(27.6, 16.54, -8.5), -PI * 0.5, 24, ["rice", "frostoat", "flour"], false)
	_add_storage_bay("sw_mesa_provisions_cellar", "Deep Cellar Tuber, Apricot & Salt Casks", "banded_barrel", Vector3(27.6, 16.54, 0.0), -PI * 0.5, 22, ["snowpotato", "apricot", "salt", "spiced_chai", "ivanchai", "spirits"], false)
	_add_storage_bay("sw_mesa_provisions_cellar", "Deep Cellar Qiviut & Cotton Fibre Bales", "corded_bale", Vector3(27.6, 16.54, 8.5), -PI * 0.5, 20, ["qiviut_wool", "cotton_bale", "cloth", "poultice"], false)

	# 2. Town Warehouses, Caravanserai & Magistracy Treasury
	_add_storage_bay("sw_caravanserai", "Caravanserai Royal Subsidy Grain Bins", "grain_bin", Vector3(38.5, 2.85, 226.5), 0.3, 10, ["rice", "frostoat", "flour"], true)
	_add_storage_bay("sw_caravanserai", "Caravanserai Tea, Ivanchai & Folio Crates", "slatted_crate", Vector3(52.0, 2.85, 226.5), -0.2, 10, ["tea_leaves", "ivanchai", "palm_paper", "salt", "spiced_chai", "flatbread", "birch_tar"], true)
	_add_storage_bay("sw_caravanserai", "Caravanserai Qiviut & Cotton Caravan Bales", "corded_bale", Vector3(52.0, 2.85, 241.5), PI, 10, ["qiviut_wool", "cotton_bale", "cloth"], true)
	_add_storage_bay("sw_caravanserai", "Caravanserai Export Optics, Amber & Almanacs", "optic_strongbox", Vector3(38.5, 2.85, 241.5), 0.0, 10, ["almanacs", "brass_optics", "ancient_salvage", "fine_tools", "poultice", "amber", "placer_gold", "spirits"], true)

	_add_storage_bay("sw_customs_warehouse", "Bonded Roketstad Optics & Gear Vault", "optic_strongbox", Vector3(61.5, 2.80, 287.2), PI, 9, ["lens_blanks", "precision_parts", "brass_optics", "almanacs", "amber", "placer_gold"], false)
	_add_storage_bay("sw_customs_warehouse", "Bonded Ardent Bronze & Guild Tool Crates", "slatted_crate", Vector3(74.2, 2.80, 287.2), PI, 9, ["bronze_ingots", "fine_tools", "ancient_salvage", "birch_tar"], false)
	_add_storage_bay("sw_customs_warehouse", "Bonded Cotton, Cloth & Grain Bins", "grain_bin", Vector3(61.5, 2.80, 310.5), 0.0, 9, ["rice", "frostoat", "flour", "cotton_bale", "cloth"], false)
	_add_storage_bay("sw_customs_warehouse", "Bonded Kiln-Charcoal & Fuel Ricks", "fuel_rick", Vector3(74.2, 2.80, 310.5), 0.0, 9, ["charcoal_fuel", "tea_leaves", "ivanchai", "salt", "poultice", "spirits"], false)

	_add_storage_bay("sw_town_granary", "Town Granary Lowland Rice & Frostoat Bins", "grain_bin", Vector3(-51.5, 2.80, 288.2), PI, 10, ["rice", "frostoat"], false)
	_add_storage_bay("sw_town_granary", "Town Granary Milled Flour & Flatbread Bins", "grain_bin", Vector3(-60.5, 2.80, 288.2), PI, 10, ["flour", "flatbread"], false)
	_add_storage_bay("sw_town_granary", "Town Granary Snowpotato, Apricot & Salt Casks", "banded_barrel", Vector3(-56.0, 2.80, 304.5), 0.0, 10, ["snowpotato", "apricot", "salt", "spiced_chai", "ivanchai"], false)

	_add_storage_bay("sw_east_granary", "Tithe Granary Frostoat Bins", "grain_bin", Vector3(181.5, 2.0, 265.5), 0.0, 8, ["frostoat", "rice", "flour"], false, "stock", "", ["sickle", "hoe"], true)
	_add_storage_bay("sw_east_granary", "Tithe Granary Snowpotato & Apricot Casks", "banded_barrel", Vector3(190.5, 2.0, 265.5), 0.0, 8, ["snowpotato", "apricot", "goldroot", "ivanchai"], false, "stock", "", [], true)

	_add_storage_bay("sw_magistrate_court", "Kacheri Customs & Market Coin Coffers", "treasury_coffer", Vector3(18.2, 2.80, 313.5), -PI * 0.5, 3, [], false, "stock", "market")

	# 3. Priory Halls, West & East Hillside Live/Work Terraces, Workshops, Guild Shops, Inns, South Kraal & Windmills
	_add_storage_bay("sw_summit_observatory", "Summit Folio & Eyepiece Chest", "optic_strongbox", Vector3(4.2, 77.16, 8.8), -0.5, 3, ["palm_paper", "lens_blanks", "charcoal_fuel", "almanacs"], false, "stock", "", ["brass_astrolabe"])
	_add_storage_bay("sw_orrery_rotunda", "Orrery Gear & Almanac Calibration Chest", "optic_strongbox", Vector3(-6.2, 31.26, 16.4), 0.4, 3, ["precision_parts", "palm_paper", "almanacs"], false)
	_add_storage_bay("sw_ephemeris_library", "Scriptorium Palm-Folio & Ink Chests", "larder_chest", Vector3(-25.8, 28.18, -22.2), 0.68, 4, ["palm_paper", "charcoal_fuel", "almanacs"], false, "stock", "", ["reed_stylus"])
	# the residence halls' kitchens: a larder of three chests against the front wall, left of the portal
	_add_storage_bay("sw_scholars_residence", "Scholars' Refectory Larder", "larder_chest", Vector3(-35.9, 28.18, 14.0), -PI * 0.5, 3, MESS_FOODS, false, "stock")
	_add_storage_bay("sw_visitor_residence", "Guest-Hall Refectory Larder", "larder_chest", Vector3(35.9, 28.18, 2.0), PI * 0.5, 3, MESS_FOODS, false, "stock")
	_add_storage_bay("sw_hillside_porter_lodge", "Hillside Porter Lodge Larder & Tally Chest", "larder_chest", Vector3(-25.8, 11.66, 68.2), PI * 0.5, 3, ["rice", "flatbread", "spiced_chai", "almanacs"], false, "stock", "", ["abacus_ledger"])
	_add_storage_bay("sw_hillside_artisan_ateliers", "Hillside Atelier Lens-Blank & Folio Strongbox", "optic_strongbox", Vector3(-25.6, 19.26, 59.5), PI * 0.5, 4, ["lens_blanks", "precision_parts", "palm_paper", "brass_optics", "almanacs"], false, "stock", "", ["brass_astrolabe", "reed_stylus"])
	_add_storage_bay("sw_east_scribe_terrace", "East Scribe Terrace Folio & Ink Chest", "larder_chest", Vector3(25.8, 11.66, 68.2), -PI * 0.5, 3, ["palm_paper", "almanacs", "spiced_chai"], false, "stock", "", ["reed_stylus"])
	_add_storage_bay("sw_historian_telegraph_atelier", "Historian Archive & Telegraph Battery Chest", "optic_strongbox", Vector3(25.6, 19.26, 59.5), -PI * 0.5, 3, ["almanacs", "precision_parts", "amber"], false, "stock", "", ["brass_astrolabe"])
	_add_storage_bay("sw_chief_astronomer_office", "Chief Astronomer's Ephemeris & Folio Strongbox", "optic_strongbox", Vector3(5.85, 28.16, -40.65), -PI * 0.5, 3, ["almanacs", "palm_paper", "brass_optics"], false, "stock", "", ["brass_astrolabe", "reed_stylus"])
	_add_storage_bay("sw_almanac_print_shop", "Print-Shop Folio Ream & Almanac Chest", "optic_strongbox", Vector3(28.4, 4.60, 73.2), -PI * 0.5, 8, ["palm_paper", "almanacs"], true, "stock", "", ["reed_stylus"])
	_add_storage_bay("sw_almanac_print_shop", "Print-Shop Ink Charcoal & Ream Crates", "slatted_crate", Vector3(28.4, 4.60, 79.8), -PI * 0.5, 8, ["palm_paper", "charcoal_fuel", "almanacs"], true)

	_add_storage_bay("sw_optics_smithy", "Optics Kiln Lens & Spyglass Bench", "optic_strongbox", Vector3(16.2, 2.82, 179.8), -PI * 0.5, 4, ["lens_blanks", "precision_parts", "brass_optics"], true, "stock", "", ["hammer"])
	_add_storage_bay("sw_optics_smithy", "Optics Kiln Bronze & Charcoal Crate", "slatted_crate", Vector3(16.2, 2.82, 186.4), -PI * 0.5, 4, ["bronze_ingots", "charcoal_fuel", "fine_tools"], true)

	for sh_spec: Array in [
		["sw_shop_jeweler", "Astrolabe Display Strongbox", "optic_strongbox", Vector3(14.2, 2.80, 197.0), -PI * 0.5, 3, ["lens_blanks", "precision_parts", "bronze_ingots", "brass_optics", "almanacs", "amber", "placer_gold"], true, []],
		["sw_apothecary", "Apothecary Goldroot & Salve Chest", "larder_chest", Vector3(-13.8, 2.80, 179.0), PI * 0.5, 3, ["goldroot", "salt", "poultice", "birch_tar"], true, []],
		["sw_shop_spice", "Tea & Cardamom Chests", "slatted_crate", Vector3(-13.8, 2.80, 189.0), PI * 0.5, 3, ["tea_leaves", "ivanchai", "goldroot", "apricot", "spiced_chai"], true, []],
		["sw_shop_textiles", "Weaver's Cotton & Kalamkari Bales", "corded_bale", Vector3(-13.8, 2.80, 199.0), PI * 0.5, 3, ["cotton_bale", "cloth"], true, ["loom_shuttle"]],
		["sw_shop_food", "Tandoor Flour, Fuel & Naan Larder", "larder_chest", Vector3(-13.8, 2.80, 233.0), PI * 0.5, 4, ["flour", "salt", "charcoal_fuel", "flatbread", "rice", "snowpotato", "apricot"], true, ["copper_ladle"]],
		["sw_shop_general", "Provisioner's Supply Crates", "slatted_crate", Vector3(-13.8, 2.80, 244.5), PI * 0.5, 4, ["rice", "frostoat", "snowpotato", "flour", "fine_tools", "cloth", "poultice", "birch_tar"], true, []],
		["sw_shop_weapons", "Bladesmith Salvage & Tool Rack", "slatted_crate", Vector3(-13.8, 2.80, 256.5), PI * 0.5, 3, ["bronze_ingots", "ancient_salvage", "charcoal_fuel", "fine_tools"], true, ["halberd_spear", "hammer"]],
		["sw_shop_armor", "Outfitter Qiviut Fleece & Cloth Bales", "corded_bale", Vector3(-42.0, 2.80, 265.2), 0.0, 3, ["qiviut_wool", "cloth", "fine_tools"], true, []],
	]:
		_add_storage_bay(str(sh_spec[0]), str(sh_spec[1]), str(sh_spec[2]), sh_spec[3] as Vector3, float(sh_spec[4]), int(sh_spec[5]), sh_spec[6] as Array, bool(sh_spec[7]), "stock", "", sh_spec[8] as Array)

	_add_storage_bay("sw_pilgrim_inn", "Coaching-Inn Kitchen Larder", "larder_chest", Vector3(-15.8, 2.80, 305.2), PI * 0.5, 4, ["flour", "tea_leaves", "charcoal_fuel", "flatbread", "spiced_chai"], false)
	_add_storage_bay("sw_north_teamster_serai", "Teamster-Hostel Kitchen Larder", "larder_chest", Vector3(-56.2, 2.80, 222.5), PI * 0.5, 4, ["flour", "ivanchai", "charcoal_fuel", "flatbread", "spiced_chai"], false)
	_add_storage_bay("sw_chai_tavern", "Chai-House Tea & Samovar Casks", "banded_barrel", Vector3(-16.4, 2.80, 211.4), PI * 0.5, 4, ["tea_leaves", "ivanchai", "goldroot", "charcoal_fuel", "spiced_chai", "flatbread"], true, "stock", "", ["copper_ladle", "corsair_flask"])
	_add_storage_bay("sw_rivet_yak_tavern", "Rivet & Yak Arrack & Barley Casks", "banded_barrel", Vector3(17.2, 2.80, 292.0), -PI * 0.5, 4, ["frostoat", "apricot", "charcoal_fuel", "spirits", "spiced_chai", "flatbread"], true, "stock", "", ["corsair_flask"])
	_add_storage_bay("sw_bronze_telegraph_hall", "Pioneers Dispatch & Wire Spool Chest", "optic_strongbox", Vector3(46.0, 2.80, 287.2), PI, 2, ["bronze_ingots", "almanacs"], false)

	var hx_k: float = SkywatchTerrainFlora.highway_center_x(358.0)
	_add_storage_bay("sw_south_wayfarer_inn", "South Kraal Wayfarer Kitchen Larder", "larder_chest", Vector3(hx_k - 11.4, 2.20, 356.2), PI * 0.5, 4, ["flour", "tea_leaves", "charcoal_fuel", "flatbread", "spiced_chai", "spirits"], false, "stock", "", [], true)
	_add_storage_bay("sw_salt_bond_booth", "Salt-Bond & Placer-Gold Assay Coffer", "optic_strongbox", Vector3(hx_k + 15.6, 2.20, 352.5), -PI * 0.5, 3, ["salt", "amber", "placer_gold"], true, "stock", "", ["abacus_ledger"], true)
	_add_storage_bay("sw_kraal_wheelwright", "Kraal Wheelwright Birch-Tar & Axle Crate", "slatted_crate", Vector3(hx_k + 16.0, 2.20, 366.5), -PI * 0.5, 3, ["bronze_ingots", "birch_tar", "charcoal_fuel", "fine_tools"], true, "stock", "", ["hammer"], true)

	for wm_id: String in ["sw_town_windmill", "sw_west_windmill", "sw_south_windmill"]:
		var wp_m: Dictionary = places[wm_id] as Dictionary
		var wd_p: Vector3 = wp_m["door"] as Vector3
		_add_storage_bay(wm_id, "%s Grain Hopper Bins" % str(wp_m["name"]), "grain_bin", wd_p + Vector3(2.8, 0.0, 1.8), 0.0, 4, ["frostoat", "rice", "flour"], false, "stock", "", [], true)

	_add_storage_bay("sw_nw_cedar_camp", "Cedar Camp Charcoal & Birch-Tar Rick", "fuel_rick", Vector3(-75.5, 2.45, 142.0), 0.2, 4, ["charcoal_fuel", "birch_tar"], true, "stock", "", ["saw", "axe"], true)

	# 4. Twenty-Four Open-Air Bazaar & Boulevard Stalls (`always_open = true` so goods are displayed in-world!)
	for si_b: int in range(24):
		var st_pid: String = "sw_stall_%d" % si_b
		if not places.has(st_pid):
			continue
		var st_p: Dictionary = places[st_pid] as Dictionary
		var spos: Vector3 = st_p["pos"] as Vector3
		var is_f_st: bool = (si_b % 2 == 0)
		var st_off: Vector3
		var st_yaw: float
		if si_b < 16:
			st_off = Vector3(0.95 if spos.x < 0.0 else -0.95, 0.0, 1.35)
			st_yaw = PI * 0.5 if spos.x < 0.0 else -PI * 0.5
		else:
			st_off = Vector3(1.35, 0.0, 0.95 if spos.z < 276.0 else -0.95)
			st_yaw = 0.0 if spos.z < 276.0 else PI
		_add_storage_bay(
			st_pid,
			"%s Display Counter" % str(st_p["name"]),
			"banded_barrel" if is_f_st else "optic_strongbox",
			spos + st_off,
			st_yaw,
			2,
			st_p["shop"] as Array,
			true
		)

	# 5. Household Pantries (`source_key = "pantry"`, closed `StoredContents.visible = false` unless inspected!) & Field Harvest Bins
	for pid_h: String in place_ids:
		var ph: Dictionary = places[pid_h] as Dictionary
		var hk_s: String = str(ph["kind"])
		if hk_s in ["home", "farmhouse"]:
			var hpos: Vector3 = ph["door"] as Vector3
			var p_cnt: int = 3 if int(ph["beds"]) >= 14 else 2
			_add_storage_bay(pid_h, "%s Pantry Larder" % str(ph["name"]), "larder_chest", hpos + Vector3(2.2, 0.0, -1.8), 0.0, p_cnt, FOOD_GOODS, false, "pantry", "", [], true)
		elif int(ph.get("beds", 0)) > 0 and not bool(ph.get("mess", false)) and hk_s not in ["field", "orchard"]:
			# anyone who lives at their work (a shopkeeper over the shop, a keeper in the hall) keeps their food in a larder
			# there too: a pantry is never a heap with no cupboard
			_add_storage_bay(pid_h, "%s Household Larder" % str(ph["name"]), "larder_chest", (ph["door"] as Vector3) + Vector3(-2.0, 0.0, -1.6), 0.0, 2, FOOD_GOODS, false, "pantry", "", [], true)
		if hk_s in ["field", "orchard"]:
			var fdoor: Vector3 = ph["door"] as Vector3
			var rec_out: Dictionary = (ph["recipe"] as Dictionary).get("out", {}) as Dictionary
			var f_goods: Array = rec_out.keys()
			var f_ckind: String = "grain_bin" if f_goods.has("frostoat") else ("larder_chest" if f_goods.has("goldroot") else "banded_barrel")
			_add_storage_bay(pid_h, "%s Harvest Bin" % str(ph["name"]), f_ckind, fdoor + Vector3(2.2, 0.0, 2.0), 0.0, 2, f_goods, false, "stock", "", [], true)

	# Compute exact container-backed `container_cap_m3` & `container_cap_kg` (clamped within `budget_m3` / `budget_kg`!) for every place
	for pid_c: String in place_ids:
		var pc: Dictionary = places[pid_c] as Dictionary
		var c_idxs: Array = pc["container_indices"] as Array
		if c_idxs.is_empty():
			pc["container_cap_m3"] = float(pc["budget_m3"])
			pc["container_cap_kg"] = float(pc["budget_kg"])
		else:
			var sum_m3: float = 0.0
			var sum_kg: float = 0.0
			for idx_v: Variant in c_idxs:
				var sc_d: Dictionary = storage_containers[int(idx_v)]
				sum_m3 += float(sc_d["cap_m3"])
				sum_kg += float(sc_d["cap_kg"])
			pc["container_cap_m3"] = minf(float(pc["budget_m3"]), sum_m3)
			pc["container_cap_kg"] = minf(float(pc["budget_kg"]), sum_kg)


func get_place_storage_usage(pid: String) -> Dictionary:
	if not places.has(pid):
		return {}
	var p: Dictionary = places[pid] as Dictionary
	var combined: Dictionary = {}
	for gk: String in ALL_GOODS:
		var q: float = float((p["stock"] as Dictionary).get(gk, 0.0)) + float((p["pantry"] as Dictionary).get(gk, 0.0))
		if q > 1e-6:
			combined[gk] = q
	var mv: Dictionary = SkywatchItemCatalogScript.calc_stock_mass_and_volume(combined)
	var cap_m3: float = maxf(0.05, float(p["container_cap_m3"]))
	var cap_kg: float = maxf(1.0, float(p["container_cap_kg"]))
	var used_m3: float = float(mv["vol_m3"])
	var used_kg: float = float(mv["mass_kg"])
	var pct_vol: float = (used_m3 / cap_m3) * 100.0
	var pct_mass: float = (used_kg / cap_kg) * 100.0
	var over_u: float = 0.0
	var over_g: Dictionary = {}
	var unbounded: bool = false
	for src_k: String in ["stock", "pantry"]:
		var has_goods: bool = false
		for q_v: Variant in (p[src_k] as Dictionary).values():
			if float(q_v) > 1e-3:
				has_goods = true
				break
		if not has_goods:
			continue
		if _has_hold(pid, src_k):
			var ov: Dictionary = _place_hold(pid, src_k)["over"] as Dictionary
			for og: String in ov:
				over_u += float(ov[og])
				over_g[og] = float(over_g.get(og, 0.0)) + float(ov[og])
		else:
			unbounded = true
	return {
		"used_m3": used_m3,
		"cap_m3": cap_m3,
		"budget_m3": float(p["budget_m3"]),
		"used_kg": used_kg,
		"cap_kg": cap_kg,
		"budget_kg": float(p["budget_kg"]),
		"mean_density_kg_m3": float(mv["mean_density_kg_m3"]),
		"fill_pct_vol": pct_vol,
		"fill_pct_mass": pct_mass,
		"limiting": "VOLUME" if pct_vol >= pct_mass else "MASS",
		"over_budget": used_m3 > cap_m3 + 0.02 or used_kg > cap_kg + 0.5 or over_u > 0.01,
		"overflow_units": over_u,
		"over_goods": over_g,
		"unbounded": unbounded,
	}


func get_place_remaining_units_for_good(pid: String, good_id: String, source: String = "stock") -> float:
	if not places.has(pid):
		return 0.0
	if _has_hold(pid, source):
		var r: float = _hold_room(pid, good_id, source)
		if r <= 0.0 and not _hold_takes(pid, good_id, source):
			var nk: String = "%s|%s|%s" % [pid, source, good_id]
			_no_section[nk] = int(_no_section.get(nk, 0)) + 1
		return r
	var u: Dictionary = get_place_storage_usage(pid)
	var rem_m3: float = maxf(0.0, float(u["cap_m3"]) - float(u["used_m3"]))
	var rem_kg: float = maxf(0.0, float(u["cap_kg"]) - float(u["used_kg"]))
	var u_m3: float = maxf(1e-5, SkywatchItemCatalogScript.get_item_unit_m3(good_id))
	var u_kg: float = maxf(0.01, SkywatchItemCatalogScript.get_item_unit_kg(good_id))
	return minf(rem_m3 / u_m3, rem_kg / u_kg)


func get_city_storage_budget_report() -> Dictionary:
	var tot_used_m3: float = 0.0
	var tot_cap_m3: float = 0.0
	var tot_bud_m3: float = 0.0
	var tot_used_kg: float = 0.0
	var tot_cap_kg: float = 0.0
	var over_cnt: int = 0
	var over_ids: Array = []
	var unb_cnt: int = 0
	var over_u_tot: float = 0.0
	var mesa_basement_used_m3: float = 0.0
	var mesa_basement_cap_m3: float = 0.0
	for pid: String in place_ids:
		var p: Dictionary = places[pid] as Dictionary
		if (p["container_indices"] as Array).is_empty() and not bool(p["store"]):
			continue
		var u: Dictionary = get_place_storage_usage(pid)
		tot_used_m3 += float(u["used_m3"])
		tot_cap_m3 += float(u["cap_m3"])
		tot_bud_m3 += float(u["budget_m3"])
		tot_used_kg += float(u["used_kg"])
		tot_cap_kg += float(u["cap_kg"])
		if bool(u["over_budget"]):
			over_cnt += 1
			over_ids.append("%s %s kg%.0f/%.0f m3 %.2f/%.2f" % [pid, str(u.get("over_goods", {})), float(u["used_kg"]), float(u["cap_kg"]), float(u["used_m3"]), float(u["cap_m3"])])
		if bool(u["unbounded"]):
			unb_cnt += 1
		over_u_tot += float(u["overflow_units"])
		if bool(p.get("subterranean", false)):
			mesa_basement_used_m3 += float(u["used_m3"])
			mesa_basement_cap_m3 += float(u["cap_m3"])
	return {
		"used_m3": tot_used_m3,
		"cap_m3": tot_cap_m3,
		"budget_m3": tot_bud_m3,
		"used_kg": tot_used_kg,
		"cap_kg": tot_cap_kg,
		"overflow_places": over_cnt,
		"overflow_ids": over_ids,
		"unbounded_places": unb_cnt,
		"overflow_units": over_u_tot,
		"mesa_basement_used_m3": mesa_basement_used_m3,
		"mesa_basement_cap_m3": mesa_basement_cap_m3,
		"containers_count": storage_containers.size(),
	}


func _add_clamped_stock(pid: String, dict_name: String, good_id: String, want_qty: float) -> float:
	if want_qty <= 0.0 or not places.has(pid):
		return 0.0
	var room: float = get_place_remaining_units_for_good(pid, good_id, dict_name)
	var add_q: float = minf(want_qty, room)
	if add_q > 1e-5:
		var d: Dictionary = (places[pid] as Dictionary)[dict_name] as Dictionary
		d[good_id] = float(d.get(good_id, 0.0)) + add_q
	return add_q


func _seed_initial_stocks_within_budgets() -> void:
	# 1. Household Pantries (~3.5 days initial cover, strictly clamped to household larder `m³` & `kg` capacity!)
	for pid_s: String in place_ids:
		var ps: Dictionary = places[pid_s] as Dictionary
		var res_arr: Array = ps["residents"] as Array
		if not res_arr.is_empty() and not bool(ps["mess"]):
			var n_res: float = float(res_arr.size())
			# a few days' food by weight (PANTRY_SEED_DAYS), shared over the household's staples
			var seed_share: Dictionary = {"rice": 0.26, "flatbread": 0.24, "frostoat": 0.18, "snowpotato": 0.16, "apricot": 0.10, "ivanchai": 0.06}
			for sg: String in seed_share:
				var kg_s: float = n_res * FOOD_KG_PER_DAY * PANTRY_SEED_DAYS * float(seed_share[sg])
				_add_clamped_stock(pid_s, "pantry", sg, kg_s / SkywatchItemCatalogScript.get_item_unit_kg(sg))
		elif not res_arr.is_empty():
			# a mess (a hall's kitchen) starts with its residents' food for MESS_FOOD_DAYS
			for mf: String in MESS_FOODS:
				var kg_m: float = float(res_arr.size()) * FOOD_KG_PER_DAY * MESS_FOOD_DAYS / float(MESS_FOODS.size())
				_add_clamped_stock(pid_s, "stock", mf, kg_m / SkywatchItemCatalogScript.get_item_unit_kg(mf))

	# 2. Specialized Warehouse & Sub-Observatory Mesa Basement Stocks
	#    (Imported reagents `lens_blanks`, `precision_parts`, `palm_paper` hold ~12-16 hrs buffer so 36h pass blockades stall crafts cleanly!)
	var store_seeds: Dictionary = {
		"sw_mesa_cliff_vault": {
			"rice": 65.0, "charcoal_fuel": 26.0, "birch_tar": 10.0, "salt": 26.0, "tea_leaves": 18.0, "ivanchai": 14.0,
			"palm_paper": 3.0, "cotton_bale": 12.0, "bronze_ingots": 18.0, "ancient_salvage": 12.0, "fine_tools": 14.0,
			"amber": 8.0, "placer_gold": 6.0,
		},
		"sw_mesa_optics_cellar": {
			"lens_blanks": 3.0, "precision_parts": 3.5, "bronze_ingots": 14.0,
			"charcoal_fuel": 8.0, "brass_optics": 16.0, "fine_tools": 10.0,
		},
		"sw_mesa_almanac_depository": {
			"palm_paper": 3.0, "charcoal_fuel": 5.0, "almanacs": 24.0,
		},
		"sw_mesa_provisions_cellar": {
			"rice": 78.0, "frostoat": 62.0, "flour": 52.0, "snowpotato": 46.0,
			"apricot": 34.0, "salt": 24.0, "ivanchai": 14.0, "spirits": 10.0,
			"qiviut_wool": 10.0, "cloth": 20.0, "poultice": 16.0,
		},
		"sw_caravanserai": {
			"rice": 76.0, "frostoat": 52.0, "spiced_chai": 36.0, "flatbread": 40.0, "ivanchai": 16.0,
			"tea_leaves": 22.0, "palm_paper": 2.5, "birch_tar": 12.0, "cotton_bale": 14.0, "qiviut_wool": 14.0,
			"cloth": 24.0, "fine_tools": 18.0, "brass_optics": 18.0, "almanacs": 22.0, "ancient_salvage": 12.0,
			"poultice": 16.0, "amber": 10.0, "placer_gold": 6.0, "spirits": 12.0,
		},
		"sw_customs_warehouse": {
			"lens_blanks": 3.0, "precision_parts": 3.5, "bronze_ingots": 22.0, "fine_tools": 24.0,
			"ancient_salvage": 12.0, "birch_tar": 10.0, "charcoal_fuel": 24.0, "cotton_bale": 14.0, "cloth": 22.0,
			"rice": 52.0, "frostoat": 46.0, "flour": 40.0, "salt": 22.0, "poultice": 14.0, "amber": 8.0, "placer_gold": 5.0, "spirits": 10.0,
		},
		"sw_town_granary": {
			"rice": 96.0, "frostoat": 84.0, "flour": 76.0, "flatbread": 48.0,
			"snowpotato": 62.0, "apricot": 46.0, "salt": 30.0, "spiced_chai": 26.0, "ivanchai": 18.0,
		},
		"sw_east_granary": {
			"frostoat": 56.0, "snowpotato": 44.0, "apricot": 34.0, "goldroot": 20.0, "ivanchai": 12.0,
		},
	}
	for sp_id_v: Variant in store_seeds.keys():
		var sp_id: String = str(sp_id_v)
		var smap: Dictionary = store_seeds[sp_id] as Dictionary
		for gk_v: Variant in smap.keys():
			_add_clamped_stock(sp_id, "stock", str(gk_v), float(smap[gk_v]))

	# 3. Retail Shops, Bazaar Stalls & Workshop Input Buffers (fit cleanly inside each stall/shop's container budget!)
	for pid_r: String in place_ids:
		var pr: Dictionary = places[pid_r] as Dictionary
		if bool(pr["store"]):
			continue
		var shop_g: Array = pr["shop"] as Array
		var is_stall: bool = str(pr["kind"]) == "stall"
		for sg_v: Variant in shop_g:
			var sg: String = str(sg_v)
			if is_stall and sg in ["lens_blanks", "precision_parts", "palm_paper"]:
				continue
			var init_q: float = 1.2 if sg in ["lens_blanks", "precision_parts", "palm_paper"] else (3.5 if is_stall else 9.0)
			_add_clamped_stock(pid_r, "stock", sg, init_q)
		var rec_p: Dictionary = pr["recipe"] as Dictionary
		if rec_p.has("in"):
			for ig_v: Variant in (rec_p["in"] as Dictionary).keys():
				var ig: String = str(ig_v)
				var cur_v: float = float((pr["stock"] as Dictionary).get(ig, 0.0))
				var want_in: float = 1.2 if ig in ["lens_blanks", "precision_parts", "palm_paper"] else 9.0
				if cur_v < want_in:
					_add_clamped_stock(pid_r, "stock", ig, want_in - cur_v)


# ===========================================================================
# 3B-II. SOCIAL & FAMILY RELATIONSHIPS (PHASES A–C) + EQUINOX SILENT MOOT
# ===========================================================================

const RECIPROCAL_TIE_KIND: Dictionary = {
	"spouse": "spouse",
	"parent": "child",
	"child": "parent",
	"sibling": "sibling",
	"kin": "kin",
	"mentor": "apprentice",
	"apprentice": "mentor",
	"workmate": "workmate",
	"best_friend": "best_friend",
	"friend": "friend",
	"drinking_companion": "drinking_companion",
	"sweetheart": "sweetheart",
	"rival": "rival",
	"grudge": "grudge",
}

const TIE_DISPLAY_LABELS: Dictionary = {
	"spouse": "Spouse",
	"parent": "Child",
	"child": "Parent",
	"sibling": "Sibling",
	"kin": "Household Kin",
	"mentor": "Apprentice",
	"apprentice": "Mentor",
	"workmate": "Workmate",
	"best_friend": "Best Friend",
	"friend": "Friend",
	"drinking_companion": "Chai Companion",
	"sweetheart": "Sweetheart",
	"rival": "Rival",
	"grudge": "Grudge",
}


func _has_social_tie(a_idx: int, b_idx: int) -> bool:
	if a_idx < 0 or a_idx >= citizens.size():
		return false
	for td: Dictionary in (citizens[a_idx]["ties"] as Array):
		if int(td["target_idx"]) == b_idx:
			return true
	return false


func _add_social_tie(a_idx: int, b_idx: int, kind_ab: String, affinity: float, trust: float) -> bool:
	if a_idx == b_idx or a_idx < 0 or b_idx < 0 or a_idx >= citizens.size() or b_idx >= citizens.size():
		return false
	if _has_social_tie(a_idx, b_idx):
		return false
	var ta: Array = citizens[a_idx]["ties"] as Array
	var tb: Array = citizens[b_idx]["ties"] as Array
	if ta.size() >= MAX_TIES_PER_CITIZEN or tb.size() >= MAX_TIES_PER_CITIZEN:
		return false
	var kind_ba: String = str(RECIPROCAL_TIE_KIND.get(kind_ab, kind_ab))
	var cl_aff: float = clampf(affinity, -1.0, 1.0)
	var cl_tr: float = clampf(trust, 0.0, 1.0)
	ta.append({"target_idx": b_idx, "kind": kind_ab, "affinity": cl_aff, "trust": cl_tr})
	tb.append({"target_idx": a_idx, "kind": kind_ba, "affinity": cl_aff, "trust": cl_tr})
	return true


func _upgrade_tie_kind(a_idx: int, b_idx: int, new_ab: String, new_aff: float, new_tr: float) -> void:
	var bi: int = b_idx
	var new_ba: String = str(RECIPROCAL_TIE_KIND.get(new_ab, new_ab))
	for td_a: Dictionary in (citizens[a_idx]["ties"] as Array):
		if int(td_a["target_idx"]) == bi:
			td_a["kind"] = new_ab
			td_a["affinity"] = clampf(new_aff, -1.0, 1.0)
			td_a["trust"] = clampf(new_tr, 0.0, 1.0)
	for td_b: Dictionary in (citizens[bi]["ties"] as Array):
		if int(td_b["target_idx"]) == a_idx:
			td_b["kind"] = new_ba
			td_b["affinity"] = clampf(new_aff, -1.0, 1.0)
			td_b["trust"] = clampf(new_tr, 0.0, 1.0)


func _build_social_and_family_graph() -> void:
	households.clear()
	for ci_reset: int in range(citizens.size()):
		citizens[ci_reset]["ties"] = []
		citizens[ci_reset]["household_id"] = -1
		citizens[ci_reset]["age_bracket"] = "adult"

	var rng := RandomNumberGenerator.new()
	rng.seed = 0x51A1C707

	# 1. Group residents by `home_id` into structured Households (`stem_haveli`, `nuclear`, `confraternity`, `lodger_hall`)
	for pid: String in place_ids:
		var pl: Dictionary = places[pid] as Dictionary
		var res: Array = pl["residents"] as Array
		if res.is_empty():
			continue
		var pkind: String = str(pl["kind"])
		var is_family_home: bool = pkind in ["home", "farmhouse", "shop"]
		var hh_idx: int = households.size()
		var fam_surname: String = SURNAMES[(hh_idx * 5 + 3) % SURNAMES.size()]
		var hh_kind: String = "confraternity"
		if pkind in ["inn", "tavern", "caravanserai", "forestry"]:
			hh_kind = "lodger_hall"
		elif is_family_home:
			hh_kind = "stem_haveli" if int(pl["beds"]) >= 16 else "nuclear"

		var adults: Array[int] = []
		var deps: Array[int] = []
		for r_v: Variant in res:
			var r_ci: int = int(r_v)
			var rc: Dictionary = citizens[r_ci]
			rc["household_id"] = hh_idx
			if is_family_home and not bool(rc["is_hero"]):
				# Core kin share household surname; ~25% are married-in / apprentices keeping birth surname
				if (r_ci + hh_idx) % 4 != 3:
					var first_tok: String = str(rc["name"]).split(" ")[0]
					rc["name"] = "%s %s" % [first_tok, fam_surname]
			if bool(rc["dependant"]) and not bool(rc["is_hero"]):
				deps.append(r_ci)
			else:
				adults.append(r_ci)
				rc["age_bracket"] = "elder" if (not bool(rc["is_hero"]) and r_ci % 13 == 0) else "adult"

		# Strictly assign `"child"` ONLY when `is_family_home` AND `adults.size() >= 1` -> `0` orphan children without adult guardians!
		var children_arr: Array[int] = []
		for di: int in range(deps.size()):
			var d_ci: int = deps[di]
			var dc: Dictionary = citizens[d_ci]
			var role_d: String = str(dc["role"])
			if role_d.contains("Elder"):
				dc["age_bracket"] = "elder"
				adults.append(d_ci)
			elif is_family_home and not adults.is_empty() and (di % 2 == 0):
				dc["age_bracket"] = "child"
				dc["role"] = "Household Child"
				children_arr.append(d_ci)
			else:
				dc["age_bracket"] = "youth"

		households.append({
			"id": hh_idx,
			"home_id": pid,
			"home_name": str(pl["name"]),
			"surname": fam_surname,
			"kind": hh_kind,
			"members": res.duplicate(),
			"adults": adults,
			"children": children_arr,
			"active_shopper_idx": -1,
		})

		# Wire intra-household family & housemate ties
		if is_family_home:
			var males: Array[int] = []
			var females: Array[int] = []
			for a_ci: int in adults:
				if bool(citizens[a_ci]["is_hero"]):
					continue
				if str(citizens[a_ci]["sex"]) == "m":
					males.append(a_ci)
				else:
					females.append(a_ci)
			var n_couples: int = mini(mini(males.size(), females.size()), 3 if hh_kind == "stem_haveli" else 1)
			var parent_pool: Array[int] = []
			for cp_i: int in range(n_couples):
				var h_i: int = males[cp_i]
				var w_i: int = females[cp_i]
				_add_social_tie(h_i, w_i, "spouse", rng.randf_range(0.76, 0.96), rng.randf_range(0.80, 0.98))
				parent_pool.append(h_i)
				parent_pool.append(w_i)
			if parent_pool.is_empty() and not adults.is_empty():
				parent_pool.append(adults[0])

			# Link children & youths to adult guardians (`parent <-> child`), and siblings to each other
			var young_list: Array[int] = children_arr.duplicate()
			for d_ci2: int in deps:
				if str(citizens[d_ci2]["age_bracket"]) == "youth":
					young_list.append(d_ci2)
			for yi: int in range(young_list.size()):
				var ch_ci: int = young_list[yi]
				var p1: int = parent_pool[(yi * 2) % parent_pool.size()]
				_add_social_tie(p1, ch_ci, "parent", rng.randf_range(0.80, 0.96), rng.randf_range(0.82, 0.96))
				if parent_pool.size() >= 2:
					var p2: int = parent_pool[(yi * 2 + 1) % parent_pool.size()]
					if p2 != p1:
						_add_social_tie(p2, ch_ci, "parent", rng.randf_range(0.80, 0.96), rng.randf_range(0.82, 0.96))
				for yj: int in range(yi + 1, mini(young_list.size(), yi + 4)):
					_add_social_tie(ch_ci, young_list[yj], "sibling", rng.randf_range(0.65, 0.92), rng.randf_range(0.72, 0.92))

			# Connect remaining adult household kin (`sibling` / `kin`)
			for ai: int in range(adults.size()):
				for aj: int in range(ai + 1, mini(adults.size(), ai + 4)):
					var kind_k: String = "sibling" if (ai + aj) % 3 == 0 else "kin"
					_add_social_tie(adults[ai], adults[aj], kind_k, rng.randf_range(0.58, 0.88), rng.randf_range(0.68, 0.90))
		else:
			# Priory Confraternities & Lodger Halls: `workmate` / `friend` / `mentor` fellowships
			for mi_h: int in range(res.size()):
				var a_h: int = int(res[mi_h])
				for step_h: int in range(1, mini(4, res.size())):
					var b_h: int = int(res[(mi_h + step_h) % res.size()])
					var tie_h: String = "best_friend" if step_h == 1 and mi_h % 3 == 0 else "friend"
					_add_social_tie(a_h, b_h, tie_h, rng.randf_range(0.56, 0.88), rng.randf_range(0.64, 0.88))

	# 2. Workplace Guild Ties (`mentor <-> apprentice`, `workmate`, & occasional professional `rival`)
	for pid_w: String in place_ids:
		var pw: Dictionary = places[pid_w] as Dictionary
		var wks: Array = pw["workers"] as Array
		if wks.size() < 2:
			continue
		for wi: int in range(wks.size()):
			var w_a: int = int(wks[wi])
			var w_b: int = int(wks[(wi + 1) % wks.size()])
			if wi == 0 and wks.size() >= 3:
				_add_social_tie(w_a, w_b, "mentor", rng.randf_range(0.68, 0.90), rng.randf_range(0.75, 0.94))
			else:
				_add_social_tie(w_a, w_b, "workmate", rng.randf_range(0.48, 0.82), rng.randf_range(0.58, 0.85))
			if wks.size() >= 5 and wi % 5 == 2:
				var w_riv: int = int(wks[(wi + 3) % wks.size()])
				_add_social_tie(w_a, w_riv, "rival", rng.randf_range(-0.68, -0.35), rng.randf_range(0.15, 0.35))

	# 3. Cross-Household Friendships, Chai Companions, Unmarried Sweethearts & Feuds (`grudge`)
	var single_m: Array[int] = []
	var single_f: Array[int] = []
	for ci_s: int in range(3, citizens.size()):
		var cs_d: Dictionary = citizens[ci_s]
		if str(cs_d["age_bracket"]) not in ["adult", "youth"]:
			continue
		var has_spouse: bool = false
		for td_s: Dictionary in (cs_d["ties"] as Array):
			if str(td_s["kind"]) == "spouse":
				has_spouse = true
				break
		if not has_spouse:
			if str(cs_d["sex"]) == "m":
				single_m.append(ci_s)
			else:
				single_f.append(ci_s)

	var n_sweet: int = mini(26, mini(single_m.size(), single_f.size()))
	for sw_i: int in range(n_sweet):
		var sm_i: int = single_m[(sw_i * 3) % single_m.size()]
		var sf_i: int = single_f[(sw_i * 5 + 2) % single_f.size()]
		if int(citizens[sm_i]["household_id"]) != int(citizens[sf_i]["household_id"]):
			_add_social_tie(sm_i, sf_i, "sweetheart", rng.randf_range(0.72, 0.89), rng.randf_range(0.70, 0.90))

	for ci_f: int in range(3, citizens.size()):
		var peer_1: int = 3 + ((ci_f * 17 + 11) % maxi(1, citizens.size() - 3))
		var peer_2: int = 3 + ((ci_f * 29 + 7) % maxi(1, citizens.size() - 3))
		_add_social_tie(ci_f, peer_1, "drinking_companion" if ci_f % 4 == 0 else "friend", rng.randf_range(0.52, 0.84), rng.randf_range(0.58, 0.84))
		if ci_f % 9 == 0:
			_add_social_tie(ci_f, peer_2, "grudge", rng.randf_range(-0.82, -0.45), rng.randf_range(0.08, 0.25))

	# 4. Anchor Hero NPCs (`Phil`, `Ambro`, `Ustad Chotu`) into Skywatch's living social web!
	if citizens.size() >= 3:
		_add_social_tie(0, 2, "drinking_companion", 0.88, 0.86) # Phil <-> Ustad Chotu
		_add_social_tie(1, 2, "friend", 0.76, 0.88)             # Ambro <-> Ustad Chotu
		_add_social_tie(0, 1, "friend", 0.58, 0.70)             # Phil <-> Ambro
		for hc_i: int in range(3, mini(citizens.size(), 60)):
			var hr_role: String = str(citizens[hc_i]["role"])
			if hr_role.contains("Brewer") or hr_role.contains("Tapster") or hr_role.contains("Muleteer"):
				_add_social_tie(0, hc_i, "drinking_companion", 0.78, 0.75)
			elif hr_role.contains("Astronomer") or hr_role.contains("Ephemerist") or hr_role.contains("Priest"):
				_add_social_tie(1, hc_i, "mentor", 0.82, 0.90)
			elif hr_role.contains("Baker") or hr_role.contains("Spice"):
				_add_social_tie(2, hc_i, "best_friend", 0.84, 0.88)


func _tick_daily_social_lifecycle() -> void:
	# Drift affinities from shared homes/workplaces, wed high-affinity sweethearts into spare beds, & graduate seasoned apprentices!
	for ci: int in range(citizens.size()):
		var c: Dictionary = citizens[ci]
		var hid_c: String = str(c["home_id"])
		var wid_c: String = str(c["work_id"])
		for td: Dictionary in (c["ties"] as Array):
			var bi: int = int(td["target_idx"])
			if bi <= ci or bi >= citizens.size():
				continue
			var cb: Dictionary = citizens[bi]
			var tk: String = str(td["kind"])
			var d_aff: float = 0.0
			if str(cb["home_id"]) == hid_c or (wid_c != "" and str(cb["work_id"]) == wid_c):
				d_aff = 0.015 if tk not in ["rival", "grudge"] else -0.008
			elif tk == "sweetheart":
				d_aff = 0.022
			if absf(d_aff) > 1e-4:
				var next_aff: float = clampf(float(td["affinity"]) + d_aff, -1.0, 1.0)
				_upgrade_tie_kind(ci, bi, tk, next_aff, float(td["trust"]))
				if tk == "sweetheart" and next_aff >= 0.86 and int(metrics["marriages_formed"]) < 18:
					# Marriage budding: move into a home with spare bed capacity if needed and upgrade to `spouse`!
					var target_home: String = hid_c
					var hp_a: Dictionary = places[hid_c] as Dictionary
					if (hp_a["residents"] as Array).size() >= int(hp_a["beds"]):
						var hp_b: Dictionary = places[str(cb["home_id"])] as Dictionary
						if (hp_b["residents"] as Array).size() < int(hp_b["beds"]):
							target_home = str(cb["home_id"])
						else:
							for cand_hid: String in place_ids:
								var ph_c: Dictionary = places[cand_hid] as Dictionary
								if str(ph_c["kind"]) in ["home", "farmhouse"] and (ph_c["residents"] as Array).size() + 2 <= int(ph_c["beds"]):
									target_home = cand_hid
									break
					for m_ci: int in [ci, bi]:
						var old_h: String = str(citizens[m_ci]["home_id"])
						if old_h != target_home and places.has(target_home) and ((places[target_home] as Dictionary)["residents"] as Array).size() < int((places[target_home] as Dictionary)["beds"]):
							((places[old_h] as Dictionary)["residents"] as Array).erase(m_ci)
							((places[target_home] as Dictionary)["residents"] as Array).append(m_ci)
							citizens[m_ci]["home_id"] = target_home
					_upgrade_tie_kind(ci, bi, "spouse", 0.92, 0.94)
					metrics["marriages_formed"] = int(metrics["marriages_formed"]) + 1
					_news_event("wedding", {"a": str(citizens[ci]["name"]), "b": str(citizens[bi]["name"])}, "l:wed:%d:%d" % [ci, bi], [ci, bi])
				elif tk in ["mentor", "apprentice"] and next_aff >= 0.85 and int(metrics["apprentices_graduated"]) < 24:
					var app_idx: int = bi if tk == "mentor" else ci
					var men_idx: int = ci if tk == "mentor" else bi
					if bool(citizens[app_idx]["dependant"]) and str(citizens[men_idx]["work_id"]) != "":
						citizens[app_idx]["dependant"] = false
						citizens[app_idx]["work_id"] = str(citizens[men_idx]["work_id"])
						citizens[app_idx]["role"] = "Journeyman " + str(citizens[men_idx]["role"]).split(" ")[-1]
						((places[str(citizens[men_idx]["work_id"])] as Dictionary)["workers"] as Array).append(app_idx)
						metrics["workers"] = int(metrics["workers"]) + 1
						metrics["dependants"] = maxi(0, int(metrics["dependants"]) - 1)
					_upgrade_tie_kind(ci, bi, "workmate", 0.88, 0.92)
					metrics["apprentices_graduated"] = int(metrics["apprentices_graduated"]) + 1
					_news_event("graduate", {"a": str(citizens[app_idx]["name"]), "b": str(citizens[men_idx]["name"])}, "l:grad:%d:%d" % [app_idx, men_idx], [app_idx, men_idx])


func modify_citizen_disposition(cit_idx: int, delta: float, reason: String = "") -> Dictionary:
	if cit_idx < 0 or cit_idx >= citizens.size():
		return {"ok": false}
	var c: Dictionary = citizens[cit_idx]
	c["disposition_base"] = clampf(float(c.get("disposition_base", 50.0)) + delta, -100.0, 100.0)
	_recompute_citizen_mood(c, sim_minute)
	var rippled: int = 0
	for td: Dictionary in (c["ties"] as Array):
		var nb_i: int = int(td["target_idx"])
		if nb_i < 0 or nb_i >= citizens.size():
			continue
		var tk: String = str(td["kind"])
		var mult: float = 0.0
		if tk in ["spouse", "parent", "child", "sibling", "kin"]:
			mult = 0.60 if delta >= 0.0 else 0.75
		elif tk in ["best_friend", "friend", "mentor", "apprentice", "sweetheart", "drinking_companion"]:
			mult = 0.35 if delta >= 0.0 else 0.50
		elif tk == "workmate":
			mult = 0.20 if delta >= 0.0 else 0.30
		elif tk in ["rival", "grudge"]:
			mult = -0.25
		if absf(mult * delta) >= 0.25:
			var nc: Dictionary = citizens[nb_i]
			nc["disposition_base"] = clampf(float(nc.get("disposition_base", 50.0)) + delta * mult, -100.0, 100.0)
			_recompute_citizen_mood(nc, sim_minute)
			rippled += 1
	return {
		"ok": true,
		"citizen_idx": cit_idx,
		"reason": reason,
		"new_disposition": float(c["disposition"]),
		"rippled_count": rippled,
	}


func player_share_chai_with_citizen(cit_idx: int) -> String:
	if cit_idx < 0 or cit_idx >= citizens.size():
		return "No citizen selected."
	var c: Dictionary = citizens[cit_idx]
	var needs: Dictionary = c["needs"] as Dictionary
	needs["drink"] = maxf(0.0, float(needs["drink"]) - 28.0)
	needs["socialize"] = maxf(0.0, float(needs["socialize"]) - 24.0)
	var res: Dictionary = modify_citizen_disposition(cit_idx, 9.0, "shared_chai")
	return "%s warms their hands on a steaming glass of Kulhir-Kuppam cardamom chai with you! (Disposition now %+d; word spreads warmly to %d household kin & friends.)" % [
		str(c["name"]), int(round(float(res.get("new_disposition", 60.0)))), int(res.get("rippled_count", 0))
	]


func vouch_with_citizen(cit_idx: int) -> String:
	if cit_idx < 0 or cit_idx >= citizens.size():
		return "No citizen selected."
	var c: Dictionary = citizens[cit_idx]
	var best_ally_name: String = ""
	var best_ally_disp: float = -999.0
	var best_rel_lbl: String = ""
	for td: Dictionary in (c["ties"] as Array):
		var tk: String = str(td["kind"])
		if tk in ["rival", "grudge"]:
			continue
		var nb_i: int = int(td["target_idx"])
		if nb_i >= 0 and nb_i < citizens.size():
			var d_nb: float = float(citizens[nb_i].get("disposition", 50.0))
			if d_nb > best_ally_disp:
				best_ally_disp = d_nb
				best_ally_name = str(citizens[nb_i]["name"])
				best_rel_lbl = str(TIE_DISPLAY_LABELS.get(tk, tk)).to_lower()
	if best_ally_name != "" and best_ally_disp >= 55.0:
		var res_v: Dictionary = modify_citizen_disposition(cit_idx, 12.0, "vouched_by_kin")
		return "\"Ah—any friend of my %s %s (+%d) is welcome under our eaves!\" %s clasps your forearm in Jamtōkku greeting. (Disposition now %+d.)" % [
			best_rel_lbl, best_ally_name, int(round(best_ally_disp)), str(c["name"]), int(round(float(res_v.get("new_disposition", 65.0))))
		]
	var res_p: Dictionary = modify_citizen_disposition(cit_idx, 4.0, "polite_greeting")
	return "You offer the Six-Moons road greeting to %s. Share chai with their kin or guildmates first to earn a stronger vouch! (Disposition now %+d.)" % [
		str(c["name"]), int(round(float(res_p.get("new_disposition", 55.0))))
	]


func build_citizen_family_gossip_lines(cit_idx: int) -> String:
	if cit_idx < 0 or cit_idx >= citizens.size():
		return ""
	var c: Dictionary = citizens[cit_idx]
	var hh_id: int = int(c.get("household_id", -1))
	var hname: String = str((places[str(c["home_id"])] as Dictionary)["name"]) if places.has(str(c["home_id"])) else str(c["home_id"])
	var kin_names := PackedStringArray()
	var friend_names := PackedStringArray()
	var rival_names := PackedStringArray()
	for td: Dictionary in (c["ties"] as Array):
		var nb_i: int = int(td["target_idx"])
		if nb_i < 0 or nb_i >= citizens.size():
			continue
		var nm: String = str(citizens[nb_i]["name"])
		var tk: String = str(td["kind"])
		var lbl: String = str(TIE_DISPLAY_LABELS.get(tk, tk))
		if tk in ["spouse", "parent", "child", "sibling", "kin"]:
			if kin_names.size() < 3:
				kin_names.append("%s (%s)" % [nm, lbl])
		elif tk in ["rival", "grudge"]:
			if rival_names.size() < 2:
				rival_names.append("%s (%s)" % [nm, lbl])
		else:
			if friend_names.size() < 3:
				friend_names.append("%s (%s)" % [nm, lbl])
	var parts := PackedStringArray()
	if hh_id >= 0 and hh_id < households.size():
		var hh: Dictionary = households[hh_id]
		parts.append("Our household at %s numbers %d souls (%s)." % [hname, (hh["members"] as Array).size(), str(hh["kind"]).replace("_", " ")])
	if not kin_names.is_empty():
		parts.append("My closest kin here are %s." % ", ".join(kin_names))
	if not friend_names.is_empty():
		parts.append("Off shift I share chai with %s." % ", ".join(friend_names))
	if not rival_names.is_empty():
		parts.append("Though between us, keep a wide berth around %s—we don't see eye to eye!" % " and ".join(rival_names))
	if is_moot_active():
		parts.append("Have you walked out the NW Gate to Mೌna-Santhai? The Sasquatch Silent Moot cairns are laid with amber, qiviut, and birch-tar right now!")
	return " ".join(parts)


func get_social_graph_summary() -> Dictionary:
	var tot_ties: int = 0
	var max_ties: int = 0
	var unguarded_children: int = 0
	var symmetric_errors: int = 0
	var married_cnt: int = 0
	for ci: int in range(citizens.size()):
		var c: Dictionary = citizens[ci]
		var t_arr: Array = c["ties"] as Array
		tot_ties += t_arr.size()
		max_ties = maxi(max_ties, t_arr.size())
		if str(c.get("age_bracket", "")) == "child":
			var hh_i: int = int(c.get("household_id", -1))
			if hh_i < 0 or hh_i >= households.size() or ((households[hh_i] as Dictionary)["adults"] as Array).is_empty():
				unguarded_children += 1
		for td: Dictionary in t_arr:
			if str(td["kind"]) == "spouse":
				married_cnt += 1
			var nb: int = int(td["target_idx"])
			if not _has_social_tie(nb, ci):
				symmetric_errors += 1
	return {
		"households_count": households.size(),
		"total_directed_ties": tot_ties,
		"max_ties_per_citizen": max_ties,
		"unguarded_children": unguarded_children,
		"symmetric_errors": symmetric_errors,
		"married_citizens": married_cnt,
	}


func is_moot_active(day_val: float = -1e9) -> bool:
	var use_d: float = _current_sky_day if day_val < -1e8 else day_val
	var st: Dictionary = SkywatchCelestial.get_sasquatch_moot_state(use_d)
	return bool(st.get("active", false))


func _init_equinox_moot_slabs_and_sasquatch() -> void:
	moot_slabs.clear()
	if moot_sasquatch_root != null:
		moot_sasquatch_root.queue_free()
		moot_sasquatch_root = null
	moot_sasquatch_actors.clear()

	var slab_defs: Array = [
		["amber", 3.0, "fine_tools", 2.0, "Taiga Fossil Pine-Amber Nodules"],
		["qiviut_wool", 4.0, "flatbread", 4.0, "Outer-Wall Winter Qiviut Fleece Bundle"],
		["birch_tar", 4.0, "cloth", 3.0, "Sealed Birch-Bark Tar Pitch Cask"],
		["ivanchai", 4.0, "apricot", 4.0, "Fermented Alpine Fireweed Ivanchai"],
		["placer_gold", 2.0, "bronze_ingots", 3.0, "Glacial Stream Placer-Gold Quills"],
		["ancient_salvage", 3.0, "poultice", 3.0, "Dam-Breach Pre-Cataclysm Alloy Relics"],
		["qiviut_wool", 3.0, "salt", 4.0, "Combed Musk-Ox Underdown Bale"],
		["amber", 2.0, "spiced_chai", 4.0, "Clear Sun-Amber Resin Pieces"],
		["birch_tar", 3.0, "salt", 3.0, "Waterproofing Birch-Tar Tubes"],
		["ivanchai", 5.0, "rice", 5.0, "Pressed Ivanchai Brick Bundle"],
		["placer_gold", 2.0, "brass_optics", 1.0, "Nugget-Vial & Quartz Specimen"],
		["ancient_salvage", 4.0, "fine_tools", 2.0, "Salvaged Titanium-Bronze Instrument Casing"],
	]
	var cairns_arr: Array = (town.get("moot_cairn_nodes") as Array) if (town != null and "moot_cairn_nodes" in town) else []
	for si: int in range(12):
		var sd: Array = slab_defs[si % slab_defs.size()] as Array
		var cd: Dictionary = (cairns_arr[si] as Dictionary) if (si < cairns_arr.size() and cairns_arr[si] is Dictionary) else {}
		var cairn_n: Node3D = cd.get("root", null) as Node3D if cd.has("root") else ((cairns_arr[si] as Node3D) if (si < cairns_arr.size() and cairns_arr[si] is Node3D) else null)
		var sq_mount_n: Node3D = cd.get("sasquatch_mount", null) as Node3D
		var tn_mount_n: Node3D = cd.get("town_mount", null) as Node3D
		var c_pos: Vector3 = (cd.get("pos", cairn_n.position) as Vector3) if cairn_n != null else Vector3(-129.0, 2.50, 145.0 + float(si) * 2.2)
		if cairn_n != null:
			var rec_m: Dictionary = (cairn_n.get_meta("krator_piece_record", {}) as Dictionary).duplicate()
			rec_m["sim_moot_slab_idx"] = si
			cairn_n.set_meta("krator_piece_record", rec_m)
			for ch_m: Node in cairn_n.find_children("*", "MeshInstance3D", true, false):
				ch_m.set_meta("krator_piece_record", rec_m)
			var area_m := Area3D.new()
			area_m.name = "MootSlabPickArea"
			area_m.monitoring = false
			area_m.monitorable = false
			area_m.set_meta("krator_piece_record", rec_m)
			var cs_m := CollisionShape3D.new()
			var bs_m := BoxShape3D.new()
			bs_m.size = Vector3(1.55, 1.35, 1.55)
			cs_m.shape = bs_m
			cs_m.position = Vector3(0.0, 0.65, 0.0)
			area_m.add_child(cs_m)
			cairn_n.add_child(area_m)
		moot_slabs.append({
			"idx": si,
			"id": "sw_moot_cairn_%02d" % si,
			"title": "Silent Barter Cairn #%d — %s" % [si + 1, str(sd[4])],
			"offer_good": str(sd[0]),
			"offer_qty": float(sd[1]),
			"ask_good": str(sd[2]),
			"ask_qty": float(sd[3]),
			"traded": false,
			"last_moot_key": "",
			"pos": c_pos,
			"cairn_node": cairn_n,
			"sasquatch_mount": sq_mount_n,
			"town_mount": tn_mount_n,
		})

	moot_sasquatch_root = Node3D.new()
	moot_sasquatch_root.name = "EquinoxMootSasquatchRoot"
	moot_sasquatch_root.visible = false
	add_child(moot_sasquatch_root)
	_sync_moot_prop_mounts(true)


func _ensure_moot_sasquatch_spawned() -> void:
	if moot_sasquatch_root == null or moot_sasquatch_root.get_child_count() > 0:
		return
	if not KratorSimCrowdScript.has_character_pieces():
		return
	var sq_tiers: Array = [
		["bone_larch_elder", "Bone-Larch Truce-Quartz Clan-Elder", {"R": "cairn_truce_clapper"}],
		["frost_jaw_forager", "Frost-Jaw Tarn Crag Forager", {"R": "msh_khaayken_spear"}],
		["hoar_wind_packer", "Hoar-Wind High-Pass Qiviut Packer", {"L": "feedbag"}],
		["scree_tooth_panner", "Scree-Tooth Glacial Stream Placer-Panner", {"R": "sack"}],
	]
	for qi: int in range(12):
		var sl_d: Dictionary = moot_slabs[qi]
		var t_spec: Array = sq_tiers[qi % sq_tiers.size()] as Array
		var sq_tier: String = str(t_spec[0])
		var sq_role_lbl: String = str(t_spec[1])
		var sq_hold: Dictionary = t_spec[2] as Dictionary
		var sp_pos: Vector3 = (sl_d["pos"] as Vector3) + Vector3(-2.15, 0.0, 0.0)
		if terrain != null:
			sp_pos.y = float(terrain.height_at(sp_pos.x, sp_pos.z))
		var sq_meta: Dictionary = {
			"id": "sasquatch_trader_%02d" % qi,
			"name": "%s #%d (Silent Moot)" % [sq_role_lbl, qi + 1],
			"key": sq_tier,
			"family": "Equinox Silent Moot",
			"culture": "sasquatch",
			"sim_moot_slab_idx": qi,
		}
		var holder := Node3D.new()
		holder.name = "SasquatchTrader_%02d" % qi
		holder.position = sp_pos
		holder.rotation.y = PI * 0.5 + float((qi % 3) - 1) * 0.08
		var sc_v: float = 1.34 + float(qi % 4) * 0.02
		holder.scale = Vector3(sc_v, sc_v * 1.015, sc_v)
		holder.set_meta("krator_piece_record", sq_meta)
		moot_sasquatch_root.add_child(holder)

		var body_s: String = "mpfb_female" if (qi % 3 == 1) else "mpfb_male"
		var kfig := KratorSimCrowdScript.create_cached_figure(body_s)
		holder.add_child(kfig)
		kfig.set_process(false)
		var sq_rec: Dictionary = KratorSimCrowdScript.build_cultural_record(14200 + qi * 53, kfig.kit, "sasquatch", sq_tier)
		kfig.apply(sq_rec)
		kfig.set_process(false)
		var clean_sq_hold: Dictionary = {}
		if not sq_hold.is_empty() and kfig.has_method("hold"):
			for side_sq: String in ["R", "L"]:
				var pid_sq: Variant = sq_hold.get(side_sq, null)
				if pid_sq != null and FileAccess.file_exists("%s/pieces/props/%s.glb" % [KratorSimCrowdScript.CHAR_DIR, str(pid_sq)]):
					clean_sq_hold[side_sq] = str(pid_sq)
			if not clean_sq_hold.is_empty():
				kfig.call("hold", clean_sq_hold)
		var init_sq_clip: String = KratorSimCrowdScript._resolve_anim(kfig, "ual_arms_folded" if clean_sq_hold.is_empty() else "idle_5")
		kfig.play(init_sq_clip)
		kfig.cloth = false
		kfig.step_crowd_lod(0.15 + float(qi) * 0.06)
		for mi_sq: Node in kfig.find_children("*", "MeshInstance3D", true, false):
			mi_sq.set_meta("krator_piece_record", sq_meta)
		moot_sasquatch_actors.append({
			"actor": holder,
			"fig": kfig,
			"acc": 0.0,
		})


func _sync_moot_prop_mounts(force_rebuild: bool = false) -> void:
	var st: Dictionary = SkywatchCelestial.get_sasquatch_moot_state(_current_sky_day)
	var active_now: bool = bool(st.get("active", false))
	var mkey: String = "%s_%d" % [str(st.get("season", "off")), int(floorf(_current_sky_day / 180.0))]
	if town != null and town.has_method("set_moot_active"):
		town.call("set_moot_active", active_now)
	if active_now:
		_ensure_moot_sasquatch_spawned()
	if moot_sasquatch_root != null:
		moot_sasquatch_root.visible = active_now

	for si: int in range(moot_slabs.size()):
		var sl: Dictionary = moot_slabs[si]
		if active_now and str(sl["last_moot_key"]) != mkey:
			sl["last_moot_key"] = mkey
			sl["traded"] = false
			force_rebuild = true
		var cn: Node3D = sl.get("cairn_node", null) as Node3D
		if cn == null:
			continue
		var sq_m: Node3D = sl.get("sasquatch_mount", null) as Node3D
		if sq_m == null:
			sq_m = cn.get_node_or_null("SasquatchOfferMount") as Node3D
		var tn_m: Node3D = sl.get("town_mount", null) as Node3D
		if tn_m == null:
			tn_m = cn.get_node_or_null("TownCounterMount") as Node3D
		var is_traded: bool = bool(sl["traded"])
		if sq_m != null:
			sq_m.visible = active_now and (not is_traded)
			if sq_m.visible:
				var off_g: String = str(sl["offer_good"])
				if force_rebuild or str(sq_m.get_meta("shown_good", "")) != off_g:
					for ch: Node in sq_m.get_children():
						ch.free()
					if item_catalog != null:
						# the offer: two full units of the good, side by side (godot/krator/CARGO.md)
						var p1: Node3D = item_catalog.call("instantiate_cargo", off_g, 1.0, "", {"count": 2, "bed": Vector2(0.4, 1.2)}) as Node3D
						sq_m.add_child(p1)
					sq_m.set_meta("shown_good", off_g)
		if tn_m != null:
			tn_m.visible = active_now and is_traded
			if tn_m.visible:
				var ask_g2: String = str(sl["ask_good"])
				if force_rebuild or str(tn_m.get_meta("shown_good", "")) != ask_g2:
					for ch2: Node in tn_m.get_children():
						ch2.free()
					if item_catalog != null:
						var q1: Node3D = item_catalog.call("instantiate_cargo", ask_g2, 1.0, "", {"count": 2, "bed": Vector2(0.4, 1.2)}) as Node3D
						tn_m.add_child(q1)
					tn_m.set_meta("shown_good", ask_g2)
	moot_active = active_now


func get_moot_slab_state(slab_idx: int) -> Dictionary:
	if slab_idx < 0 or slab_idx >= moot_slabs.size():
		return {}
	var sl: Dictionary = moot_slabs[slab_idx]
	var st: Dictionary = SkywatchCelestial.get_sasquatch_moot_state(_current_sky_day)
	var stks: Dictionary = get_warehouse_stocks()
	var ask_g: String = str(sl["ask_good"])
	var ask_q: float = float(sl["ask_qty"])
	var town_av: float = float(stks.get(ask_g, 0.0))
	return {
		"idx": slab_idx,
		"title": str(sl["title"]),
		"moot_active": bool(st.get("active", false)),
		"season_label": str(st.get("label", "Off-Season")),
		"moot_day_num": int(st.get("day_index", 0)),
		"offer_good": str(sl["offer_good"]),
		"offer_label": str(GOOD_LABELS.get(str(sl["offer_good"]), str(sl["offer_good"]))),
		"offer_qty": float(sl["offer_qty"]),
		"ask_good": ask_g,
		"ask_label": str(GOOD_LABELS.get(ask_g, ask_g)),
		"ask_qty": ask_q,
		"town_available": town_av,
		"traded": bool(sl["traded"]),
		"can_barter": bool(st.get("active", false)) and (not bool(sl["traded"])) and town_av >= ask_q + 1.0,
	}


func execute_moot_slab_barter(slab_idx: int) -> Dictionary:
	var info: Dictionary = get_moot_slab_state(slab_idx)
	if info.is_empty() or not bool(info.get("moot_active", false)):
		return {"ok": false, "message": "The Silent Cairn Meadow is between equinox moots—only bare larch lodge frames stand until the next Equinox."}
	if bool(info.get("traded", false)):
		return {"ok": false, "message": "This quartz cairn slab's silent exchange has already been sealed for the current Equinox Moot."}
	var sl: Dictionary = moot_slabs[slab_idx]
	var ask_g: String = str(sl["ask_good"])
	var ask_q: float = float(sl["ask_qty"])
	var off_g: String = str(sl["offer_good"])
	var off_q: float = float(sl["offer_qty"])
	if float(info.get("town_available", 0.0)) + 0.05 < ask_q:
		return {"ok": false, "message": "Town warehouses lack enough %s (need %.0f units) to match the Sasquatch cairn offer." % [str(GOOD_LABELS.get(ask_g, ask_g)), ask_q]}
	var export_stores: Array = ["sw_caravanserai", "sw_customs_warehouse", "sw_town_granary", "sw_mesa_cliff_vault"]
	for pid_e: String in place_ids:
		var pe: Dictionary = places[pid_e] as Dictionary
		if (bool(pe["store"]) or not (pe["shop"] as Array).is_empty()) and not export_stores.has(pid_e):
			export_stores.append(pid_e)
	var exported_q: float = _book_export_from_stores(export_stores, ask_g, ask_q, 0.0)
	if exported_q <= 0.05:
		return {"ok": false, "message": "Town warehouses lack enough %s (need %.0f units) to match the Sasquatch cairn offer." % [str(GOOD_LABELS.get(ask_g, ask_g)), ask_q]}
	var import_stores: Array = ["sw_caravanserai", "sw_customs_warehouse", "sw_mesa_cliff_vault", "sw_town_granary"]
	var landed_q: float = _land_import_across_stores(import_stores, off_g, off_q)
	sl["traded"] = true
	metrics["moot_slab_barters"] = int(metrics["moot_slab_barters"]) + 1
	_sync_moot_prop_mounts(true)
	return {
		"ok": true,
		"exported_good": ask_g,
		"exported_qty": exported_q,
		"imported_good": off_g,
		"imported_qty": landed_q,
		"message": "Bronze witness gong struck once: laid %.0f %s on Cairn #%d and claimed %.0f %s in wordless truce!" % [
			exported_q, str(GOOD_LABELS.get(ask_g, ask_g)), slab_idx + 1, landed_q, str(GOOD_LABELS.get(off_g, off_g))
		],
	}


# ===========================================================================
# 3C. STRICT ZERO-RESIDUAL GOODS & MONEY LEDGER (`SIM.ledger` Twin)
# ===========================================================================

func get_total_city_holdings() -> Dictionary:
	var tot: Dictionary = {}
	for gk: String in ALL_GOODS:
		tot[gk] = 0.0
	for pid: String in place_ids:
		var p: Dictionary = places[pid] as Dictionary
		var stk: Dictionary = p["stock"] as Dictionary
		var pan: Dictionary = p["pantry"] as Dictionary
		for gk2: String in ALL_GOODS:
			tot[gk2] = float(tot[gk2]) + float(stk.get(gk2, 0.0)) + float(pan.get(gk2, 0.0))
	for ct: Dictionary in carts:
		var cg: String = str(ct.get("good", ""))
		var cq: float = float(ct.get("qty", 0.0))
		if cg != "" and cq > 0.0 and tot.has(cg):
			tot[cg] = float(tot[cg]) + cq
	for c: Dictionary in citizens:
		var pg: String = str(c.get("porter_cargo_good", ""))
		var pq: float = float(c.get("porter_cargo_qty", 0.0))
		if pg != "" and pq > 0.0 and tot.has(pg):
			tot[pg] = float(tot[pg]) + pq
		var bag_h: Dictionary = c.get("bag", {}) as Dictionary
		for bg_v: Variant in bag_h:
			if tot.has(bg_v):
				tot[bg_v] = float(tot[bg_v]) + float(bag_h[bg_v])
	# what the player has taken is the town's still (it goes back on an arrest)
	for pg_v: Variant in player_bag:
		if tot.has(pg_v):
			tot[pg_v] = float(tot[pg_v]) + float(player_bag[pg_v])
	return tot


func get_total_money_talents() -> float:
	if kmoney == null:
		return 0.0
	var tot_m: float = 0.0
	for id_v: Variant in kmoney.get("order"):
		tot_m += _acct_t(str(id_v))
	return tot_m


# ---- money: accounts, units ------------------------------------------------------------------------------------------

## the books: the Raja's treasury (Talents) and the Crown's purse for wages (rupees), the bazaar's merchant houses
## (Talents), a till for every shop (rupees, its keeper's), a purse for every citizen (rupees), the player's (Talents),
## and the money changers'
func _open_money() -> void:
	kmoney = KMoney.new({
		"talent": {"name": "Izani Talent", "talent": 1.0, "unit": "Talents"},
		"rupee": {"name": "rupee", "talent": 1.0 / RUPEES_PER_TALENT, "unit": "rupees"},
	}, MONEY_SPREAD)
	kmoney.mint("changer:talent", _mt(400.0), "opening")
	kmoney.mint("changer:rupee", _mr(500.0), "opening")
	kmoney.account({"id": "treasury:skywatch", "owner": "raja", "kind": "treasury", "currency": "talent", "settlement": "skywatch", "name": "the Raja's treasury"})
	kmoney.account({"id": "crown:skywatch", "owner": "raja", "kind": "treasury", "currency": "rupee", "settlement": "skywatch", "name": "the Crown's purse for wages"})
	kmoney.account({"id": "guild:bazaar", "owner": "bazaar", "kind": "guild", "currency": "talent", "settlement": "skywatch", "name": "the bazaar's merchant houses"})
	kmoney.mint("treasury:skywatch", _mt(560.0), "opening")
	kmoney.mint("crown:skywatch", _mr(80.0), "opening")
	kmoney.mint("guild:bazaar", _mt(240.0), "opening")
	for pid: String in places:
		var p: Dictionary = places[pid]
		if (p.get("shop", []) as Array).is_empty():
			continue
		var keeper: int = -1
		for c: Dictionary in citizens:
			if str(c.get("work_id", "")) == pid and not bool(c.get("is_hero", false)):
				keeper = int(c["idx"])
				break
		p["keeper"] = keeper
		kmoney.account({"id": "till:" + pid, "owner": pid, "kind": "workplace", "currency": "rupee", "settlement": "skywatch",
			"owned_by": ("cit:%d" % keeper) if keeper >= 0 else null, "name": str(p.get("name", pid)) + "'s till"})
		kmoney.mint("till:" + pid, _mr(TILL_FLOAT_T), "opening")
	for c: Dictionary in citizens:
		var aid := "cit:%d" % int(c["idx"])
		kmoney.account({"id": aid, "owner": str(c["id"]), "kind": "household", "currency": "rupee", "settlement": "skywatch", "name": str(c["name"])})
		kmoney.mint(aid, _mr(float(c.get("purse_seed_t", 0.0))), "opening")
		c.erase("purse_seed_t")
	kmoney.account({"id": "player", "owner": "player", "kind": "player", "currency": "talent", "settlement": null, "name": "your purse"})
	kmoney.mint("player", _mt(PLAYER_PURSE_T), "opening")


## Talents to hundredths of a Talent, and a Talents' worth to hundredths of a rupee
static func _mt(t: float) -> int:
	return maxi(0, int(roundf(t * KMoney.MINOR)))


static func _mr(t: float) -> int:
	return maxi(0, int(roundf(t * RUPEES_PER_TALENT * KMoney.MINOR)))


## an account's balance in Talents' worth
func _acct_t(id: String) -> float:
	if kmoney == null or not kmoney.call("has", id):
		return 0.0
	var a: Dictionary = kmoney.call("acct", id)
	return float(a["balance"]) / KMoney.MINOR * float((kmoney.get("cur") as Dictionary)[a["currency"]]["talent"])


## what the Raja's treasury holds, Talents and the Crown's rupees together, in Talents' worth
func treasury_talents() -> float:
	return _acct_t("treasury:skywatch") + _acct_t("crown:skywatch")


## a citizen's purse, in Talents' worth (rupees in hand)
func citizen_purse_t(c: Dictionary) -> float:
	return _acct_t("cit:%d" % int(c["idx"]))


func citizen_purse_text(c: Dictionary) -> String:
	if kmoney == null:
		return ""
	return str(kmoney.call("format", int(kmoney.call("balance", "cit:%d" % int(c["idx"]))), "rupee", false))


## the Crown's wage purse is kept in rupees: when it is short of what is due the treasury changes Talents for rupees
func _crown_rupees_for(need_r: int) -> void:
	var have: int = int(kmoney.call("balance", "crown:skywatch"))
	if have >= need_r:
		return
	var cost_t: int = int(kmoney.call("cost_in", need_r - have, "rupee", "talent"))
	cost_t = mini(cost_t, int(kmoney.call("balance", "treasury:skywatch")))
	if cost_t > 0:
		kmoney.call("exchange", "treasury:skywatch", "crown:skywatch", cost_t, "the Crown's wages changed")


const POOL_ACCT := {"treasury_talents": "treasury:skywatch", "market_talents": "guild:bazaar"}


func reset_ledger() -> void:
	var hold: Dictionary = get_total_city_holdings()
	for gk: String in ALL_GOODS:
		(ledger["opening"] as Dictionary)[gk] = float(hold[gk])
		(ledger["made"] as Dictionary)[gk] = 0.0
		(ledger["imported"] as Dictionary)[gk] = 0.0
		(ledger["exported"] as Dictionary)[gk] = 0.0
		(ledger["consumed"] as Dictionary)[gk] = 0.0
		(ledger["spoiled"] as Dictionary)[gk] = 0.0
		(ledger["short"] as Dictionary)[gk] = 0.0
	books.rebase(_ledger_totals())
	money["opening"] = get_total_money_talents()
	if kmoney != null:
		kmoney.call("open_books")
	money["in"] = 0.0
	money["out"] = 0.0
	money["subsidy_received"] = 0.0
	money["customs_received"] = 0.0
	money["export_revenue"] = 0.0
	money["pilgrim_revenue"] = 0.0
	money["import_bills_paid"] = 0.0


func get_ledger_report() -> Dictionary:
	var closing: Dictionary = get_total_city_holdings()
	var by_good: Dictionary = {}
	var max_res: float = 0.0
	for gk: String in ALL_GOODS:
		var op: float = float((ledger["opening"] as Dictionary).get(gk, 0.0))
		var md: float = float((ledger["made"] as Dictionary).get(gk, 0.0))
		var im: float = float((ledger["imported"] as Dictionary).get(gk, 0.0))
		var ex: float = float((ledger["exported"] as Dictionary).get(gk, 0.0))
		var co: float = float((ledger["consumed"] as Dictionary).get(gk, 0.0))
		var sp: float = float((ledger["spoiled"] as Dictionary).get(gk, 0.0))
		var cl: float = float(closing.get(gk, 0.0))
		var exp_cl: float = op + md + im - ex - co - sp
		var res: float = cl - exp_cl
		max_res = maxf(max_res, absf(res))
		by_good[gk] = {
			"opening": op, "made": md, "imported": im,
			"exported": ex, "consumed": co, "spoiled": sp,
			"closing": cl, "residual": res,
		}
	var m_close: float = get_total_money_talents()
	var m_exp: float = float(money["opening"]) + float(money["in"]) - float(money["out"])
	var m_res: float = m_close - m_exp
	return {
		"ok": max_res < 0.01 and absf(m_res) < 0.01,
		"max_abs_residual": max_res,
		"money_opening": float(money["opening"]),
		"money_in": float(money["in"]),
		"money_out": float(money["out"]),
		"money_closing": m_close,
		"money_residual": m_res,
		"subsidy_talents": float(money["subsidy_received"]),
		"by_good": by_good,
	}


func _book_make(pid: String, good_id: String, want_qty: float) -> float:
	var added: float = _add_clamped_stock(pid, "stock", good_id, want_qty)
	if added > 0.0:
		(ledger["made"] as Dictionary)[good_id] = float((ledger["made"] as Dictionary).get(good_id, 0.0)) + added
		daily_production[good_id] = float(daily_production.get(good_id, 0.0)) + added
		metrics["goods_produced"] = float(metrics["goods_produced"]) + added
		if pid == "sw_almanac_print_shop" and good_id == "almanacs":
			metrics["almanacs_printed"] = float(metrics.get("almanacs_printed", 0.0)) + added
	return added


func _book_import(pid: String, good_id: String, want_qty: float) -> float:
	var added: float = _add_clamped_stock(pid, "stock", good_id, want_qty)
	if added > 0.0:
		(ledger["imported"] as Dictionary)[good_id] = float((ledger["imported"] as Dictionary).get(good_id, 0.0)) + added
	return added


func _book_export_from_stores(store_list: Array, good_id: String, want_qty: float, min_keep: float = 4.0) -> float:
	var rem: float = want_qty
	var taken_tot: float = 0.0
	for sp_v: Variant in store_list:
		if rem <= 0.01:
			break
		var sp_id: String = str(sp_v)
		if not places.has(sp_id):
			continue
		var stk: Dictionary = (places[sp_id] as Dictionary)["stock"] as Dictionary
		var cur: float = float(stk.get(good_id, 0.0))
		var avail: float = maxf(0.0, cur - min_keep)
		if avail <= 0.01:
			continue
		var t: float = minf(rem, avail)
		stk[good_id] = cur - t
		rem -= t
		taken_tot += t
	if taken_tot > 0.0:
		(ledger["exported"] as Dictionary)[good_id] = float((ledger["exported"] as Dictionary).get(good_id, 0.0)) + taken_tot
	return taken_tot


func _book_consume_dict(dict_ref: Dictionary, good_id: String, want_qty: float) -> float:
	var cur: float = float(dict_ref.get(good_id, 0.0))
	var take: float = minf(cur, maxf(0.0, want_qty))
	if take > 0.0:
		dict_ref[good_id] = cur - take
		(ledger["consumed"] as Dictionary)[good_id] = float((ledger["consumed"] as Dictionary).get(good_id, 0.0)) + take
		daily_consumption[good_id] = float(daily_consumption.get(good_id, 0.0)) + take
	if take + 1e-4 < want_qty:
		(ledger["short"] as Dictionary)[good_id] = float((ledger["short"] as Dictionary).get(good_id, 0.0)) + (want_qty - take)
	return take


## money from beyond the town (the Crown's subsidy, a caravan's payment, a pilgrim's) into one of its Talent accounts
func _book_money_in(pool_key: String, amount: float, kind_key: String = "") -> void:
	if amount <= 0.0 or kmoney == null:
		return
	var got: int = int(kmoney.call("mint", str(POOL_ACCT.get(pool_key, pool_key)), _mt(amount), kind_key if kind_key != "" else "in"))
	var got_t: float = float(got) / KMoney.MINOR
	money["in"] = float(money["in"]) + got_t
	if kind_key != "" and money.has(kind_key):
		money[kind_key] = float(money[kind_key]) + got_t


## money paid out of the town (a caravan's bill) from one of its Talent accounts, as far as it holds. -> Talents paid
func _book_money_out(pool_key: String, amount: float, kind_key: String = "") -> float:
	if amount <= 0.0 or kmoney == null:
		return 0.0
	var paid: int = int(kmoney.call("burn", str(POOL_ACCT.get(pool_key, pool_key)), _mt(amount), kind_key if kind_key != "" else "out"))
	var paid_t: float = float(paid) / KMoney.MINOR
	money["out"] = float(money["out"]) + paid_t
	if kind_key != "" and money.has(kind_key):
		money[kind_key] = float(money[kind_key]) + paid_t
	return paid_t


func set_external_imports_enabled(enabled: bool) -> void:
	imports_enabled = enabled


# ===========================================================================
# 4. HAULING CARTS (INCLUDING MESA DOCK) & 5 EXTERNAL TRADE CARAVANS
# ===========================================================================

func _spawn_economy_carts_and_caravans() -> void:
	carts.clear()
	caravans.clear()
	var home_whs: Array[String] = [
		"sw_mesa_cliff_vault", "sw_customs_warehouse", "sw_town_granary", "sw_caravanserai",
		"sw_mesa_cliff_vault", "sw_east_granary", "sw_customs_warehouse", "sw_town_granary",
		"sw_mesa_cliff_vault", "sw_caravanserai", "sw_customs_warehouse", "sw_town_granary",
		"sw_caravanserai", "sw_south_wayfarer_inn", "sw_nw_cedar_camp", "sw_east_granary",
	]
	for ci: int in range(NUM_CARTS):
		var wh_id: String = home_whs[ci % home_whs.size()]
		var wp: Vector3 = (places[wh_id] as Dictionary)["door"] as Vector3
		carts.append({
			"id": "cart_%02d" % ci,
			"name": "Guild Hauling Cart #%d" % (ci + 1),
			"home_wh": wh_id,
			"is_handcart": (ci % 6 == 4),
			"state": "idle",
			"good": "",
			"qty": 0.0,
			"cap_m3": CART_CAP_M3,
			"cap_kg": CART_CAP_KG,
			"src_id": wh_id,
			"dst_id": wh_id,
			"place_id": wh_id,
			"travel_start_min": 0.0,
			"travel_end_min": 0.0,
			"path_pts": [],
			"path_snaps": [],
			"path_cum": PackedFloat32Array(),
			"path_total_m": 0.0,
			"pos": wp,
			"last_pos": wp,
			"yaw": 0.0,
			"moving": false,
		})

	# 5 Canonical External Convoys:
	var cv_defs: Array = [
		["caravan_0", "Raja's Royal Subsidy Convoy", "royal_subsidy", "port_south_highway", "sw_mesa_cliff_vault", "rice", 15.0],
		["caravan_1", "Roketstad & Ardent Precision Guild Caravan", "precision_guild", "port_south_highway", "sw_customs_warehouse", "lens_blanks", 42.0],
		["caravan_2", "Boatmurder & Sasquatch Frontier Convoy", "north_frontier", "port_north_frontier", "sw_caravanserai", "qiviut_wool", 68.0],
		["caravan_3", "Izani & Two-Horns Silk-Spice Convoy", "izani_caravan", "port_south_highway", "sw_south_wayfarer_inn", "tea_leaves", 96.0],
		["caravan_4", "Oidong Historian & Taiga Amber Courier", "historian_courier", "port_north_frontier", "sw_caravanserai", "birch_tar", 124.0],
	]
	for k_i: int in range(cv_defs.size()):
		var cd: Array = cv_defs[k_i] as Array
		var port_id: String = str(cd[3])
		var port_p: Vector3 = (places[port_id] as Dictionary)["door"] as Vector3
		caravans.append({
			"id": str(cd[0]),
			"name": str(cd[1]),
			"convoy_kind": str(cd[2]),
			"port_id": port_id,
			"depot_id": str(cd[4]),
			"state": "away",
			"next_event_min": float(cd[6]),
			"good": str(cd[5]),
			"qty": 48.0,
			"cap_m3": CARAVAN_CAP_M3,
			"cap_kg": CARAVAN_CAP_KG,
			"travel_start_min": 0.0,
			"travel_end_min": 0.0,
			"path_pts": [],
			"path_snaps": [],
			"path_cum": PackedFloat32Array(),
			"path_total_m": 0.0,
			"pos": port_p,
			"yaw": PI,
			"moving": false,
			"visible": false,
		})


# ===========================================================================
# 5. SIMULATION STEPPING, PORTERS, SUBSIDY CONVOYS, BUDGETED RECIPES & MEALS
# ===========================================================================

func sync_sky_context(sky_day: float, sky_hour: float, sky_state: Dictionary = {}) -> void:
	_current_sky_day = sky_day
	_current_sky_hour = fposmod(sky_hour, 24.0)
	if not sky_state.is_empty():
		_current_sky_state = sky_state


func tick_frame(dt: float, sky_day: float, sky_hour: float, clock_rate: float, viewer_pos: Vector3, sky_state: Dictionary = {}) -> void:
	sync_sky_context(sky_day, sky_hour, sky_state)
	var clamped_dt: float = clampf(dt, 0.0, 0.1)
	var sky_abs_min: float = sky_day * 1440.0 + fposmod(sky_hour, 24.0) * 60.0
	if _last_sky_abs_min < -1e8:
		_last_sky_abs_min = sky_abs_min
	else:
		var sky_jump: float = absf(sky_abs_min - _last_sky_abs_min)
		var expected_adv: float = maxf(2.0, (clock_rate * clamped_dt) / 60.0 * 4.0)
		if sky_jump > maxf(12.0, expected_adv):
			jump_to_clock(sky_day, sky_hour)
			_last_sky_abs_min = sky_abs_min
			_sync_all_storage_containers(viewer_pos, true)
			_update_embodiment(viewer_pos, clamped_dt, true)
			return
		_last_sky_abs_min = sky_abs_min

	var eff_rate_sec_per_sec: float = maxf(1.0, clock_rate)
	var d_min: float = (eff_rate_sec_per_sec * clamped_dt) / 60.0
	_pose_eval_acc += clamped_dt
	var u0: int = Time.get_ticks_usec()
	if clock_rate > 4.0 * KGamePace.one_x() or _pose_eval_acc >= 0.10 or (_accum_min + d_min) >= 0.20:
		_pose_eval_acc = 0.0
		step_minutes(d_min)
	else:
		_accum_min += d_min
	var u1: int = Time.get_ticks_usec()
	_law_step(viewer_pos)
	var u2: int = Time.get_ticks_usec()
	_storage_sync_acc += clamped_dt
	if _storage_sync_acc >= 0.65:
		_storage_sync_acc = 0.0
		_sync_all_storage_containers(viewer_pos, false)
	var u3: int = Time.get_ticks_usec()
	_update_embodiment(viewer_pos, clamped_dt, false)
	# what a frame of the town costs, microseconds, smoothed
	metrics["us_step"] = lerpf(float(metrics.get("us_step", 0.0)), float(u1 - u0), 0.1)
	metrics["us_law"] = lerpf(float(metrics.get("us_law", 0.0)), float(u2 - u1), 0.1)
	metrics["us_storage"] = lerpf(float(metrics.get("us_storage", 0.0)), float(u3 - u2), 0.1)
	metrics["us_embody"] = lerpf(float(metrics.get("us_embody", 0.0)), float(Time.get_ticks_usec() - u3), 0.1)


## goods taken back off their carriers: into their store as room allows, the rest into the next store with room
func _put_back(first: String, g: String, q: float) -> void:
	var left: float = q
	for pid: String in [first, "sw_town_granary", "sw_east_granary", "sw_customs_warehouse", "sw_caravanserai", "sw_mesa_cliff_vault"]:
		if left <= 1e-5:
			return
		left -= _add_clamped_stock(pid, "stock", g, left)
	# then any place in town that keeps the good and has room for it
	for pid2: String in place_ids:
		if left <= 1e-5:
			return
		if _has_hold(pid2, "stock") and _hold_takes(pid2, g, "stock"):
			left -= _add_clamped_stock(pid2, "stock", g, left)
	if left > 1e-5:
		# no store in town has room (the ledger must still balance): the remainder goes back where it came from
		var stk_b: Dictionary = (places[first] as Dictionary)["stock"] as Dictionary
		stk_b[g] = float(stk_b.get(g, 0.0)) + left


func _return_in_transit_goods_conservatively() -> void:
	# Return any cart or porter in-transit cargo back to source/depot before resetting routes on `jump_to_clock` (`0.00` ledger drift!)
	for ct: Dictionary in carts:
		var g_c: String = str(ct.get("good", ""))
		var q_c: float = float(ct.get("qty", 0.0))
		if g_c != "" and q_c > 0.0:
			var back_id: String = str(ct.get("src_id", "sw_mesa_cliff_vault"))
			if not places.has(back_id):
				back_id = "sw_mesa_cliff_vault"
			_put_back(back_id, g_c, q_c)
		ct["qty"] = 0.0
		ct["good"] = ""
		ct["reserved"] = 0.0
		ct["claim_q"] = 0.0
		if str(ct["state"]) == "unloading":
			ct["state"] = "idle"
	for c: Dictionary in citizens:
		c["porter_state"] = ""
		var pg: String = str(c.get("porter_cargo_good", ""))
		var pq: float = float(c.get("porter_cargo_qty", 0.0))
		if pg != "" and pq > 0.0:
			_put_back("sw_mesa_cliff_vault", pg, pq)
			_carry_out(c, pg)
		_end_team(c)
		c["porter_cargo_good"] = ""
		c["porter_cargo_qty"] = 0.0
		c["porter_dst_id"] = ""
		_deliver_bag(c, str(c["home_id"]))


func jump_to_clock(day_val: float, hour_val: float) -> void:
	_return_in_transit_goods_conservatively()
	_current_sky_day = day_val
	_current_sky_hour = fposmod(hour_val, 24.0)
	if celestial != null and celestial.get("sky_model") != null:
		var sm: Object = celestial.get("sky_model") as Object
		var site_d: Variant = celestial.get("site")
		if sm != null and sm.has_method("sky_state") and site_d is Dictionary:
			_current_sky_state = sm.call("sky_state", site_d, _current_sky_hour, day_val) as Dictionary

	var target_min: float = maxf(0.0, day_val * 1440.0 + fposmod(hour_val, 24.0) * 60.0)
	sim_minute = target_min
	_accum_min = 0.0
	_last_hour_bucket = int(floorf(sim_minute / 60.0))
	_last_day_bucket = int(floorf(sim_minute / 1440.0))
	_last_sky_abs_min = target_min
	# the clock set by hand: what was being said belongs to another day
	news = null
	_news_flags.clear()
	_last_news_bucket = -1
	_price_ref.clear()
	_price_fac.clear()
	unrest = null
	_unrest_stage_i = 0
	# (the law keeps what it knows across a clock set by hand: the bag is on the books; but nobody is on his way, and
	# one who was held is let go)
	for cs_j: Variant in law_cases:
		(citizens[int((cs_j as Dictionary)["guard"])] as Dictionary).erase("law_case")
	law_cases.clear()
	player_held_until = -1.0
	_unrest_calm = 0.0
	_unrest_favours.clear()
	_unrest_hinder_set = 0.0
	for cv_n: Dictionary in caravans:
		cv_n.erase("news_day")

	var hr_now: float = fposmod(hour_val, 24.0)
	var wday: int = posmod(int(floorf(day_val)), 7)

	for hh_r: Dictionary in households:
		hh_r["active_shopper_idx"] = -1
	for ci_clr: int in range(citizens.size()):
		citizens[ci_clr]["at_eyepiece"] = false

	for ci: int in range(citizens.size()):
		var c: Dictionary = citizens[ci]
		var needs: Dictionary = c["needs"] as Dictionary
		var since_morn: float = fposmod(hr_now - 6.5, 24.0)
		var shift_j: String = str(c["shift"])
		if bool(c.get("is_hero", false)):
			needs["eat"] = clampf(16.0 + fmod(since_morn, 6.5) * 5.2, 8.0, 48.0)
			needs["drink"] = clampf(14.0 + fmod(since_morn, 4.5) * 6.5, 8.0, 48.0)
			needs["sleep"] = 18.0 if (hr_now >= 8.0 and hr_now < 23.8) else 34.0
		elif shift_j == "night":
			var since_eve: float = fposmod(hr_now - 17.0, 24.0)
			needs["eat"] = clampf(18.0 + fmod(since_eve, 7.5) * 7.0 + float(ci % 11), 8.0, 66.0)
			needs["drink"] = clampf(14.0 + fmod(since_eve, 4.5) * 9.0 + float(ci % 9), 8.0, 64.0)
			needs["sleep"] = clampf(10.0 + since_eve * 3.4, 6.0, 68.0) if (hr_now >= 16.5 or hr_now < 9.0) else clampf(60.0 - (hr_now - 9.0) * 7.5, 8.0, 70.0)
		else:
			needs["eat"] = clampf(18.0 + fmod(since_morn, 7.5) * 7.2 + float(ci % 11), 8.0, 68.0)
			needs["drink"] = clampf(14.0 + fmod(since_morn, 4.5) * 9.5 + float(ci % 9), 8.0, 66.0)
			needs["sleep"] = clampf(8.0 + since_morn * 3.4, 6.0, 68.0) if (hr_now >= 6.0 and hr_now < 22.2) else clampf(58.0 - fposmod(hr_now - 22.2, 24.0) * 7.5, 8.0, 70.0)

		var decision: Dictionary = _choose_next_task(c, hr_now, wday, true)
		_assign_task(c, decision, sim_minute, true)
		_recompute_citizen_mood(c, sim_minute)

	# every cart at its own depot, in a bay of its own; then half of them are about their work, part way along
	_cart_last_out.clear()
	_drive_min = sim_minute
	for ct_h: Dictionary in carts:
		ct_h.erase("bay")
		ct_h.erase("bay_pid")
		ct_h.erase("bay_at")
	for ct_h2: Dictionary in carts:
		var wait_pid: String = _cart_wait_place(ct_h2)
		ct_h2["state"] = "idle"
		ct_h2["place_id"] = wait_pid
		ct_h2["path_pts"] = []
		ct_h2["travel_start_min"] = sim_minute
		ct_h2["arrive_min"] = sim_minute
		ct_h2["travel_end_min"] = sim_minute
		ct_h2.erase("park_yaw")
		var home_slot: Dictionary = _depot_dock_slot(wait_pid, _cart_bay(ct_h2, wait_pid))
		ct_h2["pos"] = home_slot["pos"] as Vector3
		ct_h2["yaw"] = float(home_slot["yaw"])
	for ki: int in range(carts.size()):
		var ct: Dictionary = carts[ki]
		if ki % 2 == 0:
			_dispatch_idle_cart(ct, sim_minute, true)
		KMover.warp(ct, "setup")                # (set out as the town stands: not driven there)

	if not caravans.is_empty():
		for cvi: int in range(caravans.size()):
			var cv_o: Dictionary = caravans[cvi]
			if imports_enabled and (cvi == 0 or cvi == 2):
				cv_o["visible"] = true
				cv_o["good"] = "rice" if cvi == 0 else "qiviut_wool"
				cv_o["qty"] = 52.0 if cvi == 0 else 36.0
				_route_caravan(cv_o, cvi, true, sim_minute)
				var cv_span: float = float(cv_o["travel_end_min"]) - float(cv_o["travel_start_min"])
				var frac_cv: float = 0.58 if cvi == 0 else 0.72
				_caravan_set_out(cv_o, sim_minute - cv_span * frac_cv)
				cv_o["state"] = "inbound"
				cv_o["visit_day"] = int(floor(sim_minute / 1440.0))
			else:
				cv_o["visible"] = false
				cv_o["state"] = "away"
				cv_o["next_event_min"] = sim_minute
				cv_o["visit_day"] = -1
	_spread_carts()
	_sync_moot_prop_mounts(false)
	_sync_rentable_beds_occupancy(hr_now)
	_evaluate_all_poses(sim_minute)
	_refresh_summary_metrics()


func step_minutes(delta_min: float) -> void:
	if delta_min <= 0.0:
		return
	_accum_min += delta_min
	var step_sz: float = 1.0 if _accum_min <= 30.0 else (3.0 if _accum_min <= 360.0 else 6.0)
	while _accum_min >= 0.20:
		var dt_m: float = minf(_accum_min, step_sz)
		_accum_min -= dt_m
		sim_minute += dt_m
		_step_slice(dt_m)
	_evaluate_all_poses(sim_minute + _accum_min)
	_refresh_summary_metrics()


func _step_slice(dt_m: float) -> void:
	var day_idx: int = int(floorf(sim_minute / 1440.0))
	var wday: int = posmod(day_idx, 7)
	var hr_now: float = fposmod(sim_minute / 60.0, 24.0)

	var n_cit: int = citizens.size()
	for ci: int in range(n_cit):
		var c: Dictionary = citizens[ci]
		_drift_needs_and_relief(c, dt_m)

		var arrived: bool = sim_minute >= float(c["travel_end_min"])
		var cur_act: String = str(c["act"])

		# Wake rested day-shift citizens promptly at daybreak (`05:45..06:30`) so morning workers do not oversleep past 06:00!
		if cur_act == "SLEEP" and arrived and not bool(c.get("is_hero", false)):
			var sh_w: String = str(c["shift"])
			var awake_win: bool = (hr_now >= 16.6 or hr_now < 8.5) if sh_w == "night" else (hr_now >= 5.75 and hr_now < 21.8)
			if awake_win and float((c["needs"] as Dictionary)["sleep"]) <= 28.0:
				_complete_current_task(c, sim_minute)
				var wake_dec: Dictionary = _choose_next_task(c, hr_now, wday, false)
				_assign_task(c, wake_dec, sim_minute, false)
				_recompute_citizen_mood(c, sim_minute)
				continue

		if cur_act == "WORK" and arrived and float((c["needs"] as Dictionary)["drink"]) >= 68.0 and float(c.get("porter_cargo_qty", 0.0)) <= 0.0:
			var well_id: String = _post_or_well(c, _nearest_place_with_activity(c["pos"] as Vector3, "DRINK", hr_now))
			if well_id != "" and well_id != str(c["place_id"]):
				_assign_task(c, {"act": "DRINK", "place_id": well_id, "dur": KGamePace.act_min("DRINK"), "errand_kind": "", "errand_good": ""}, sim_minute, false)
				continue
			# nowhere to drink is open (a night watch), or none near: a drink from the water kept at the post, and back to it
			_assign_task(c, {"act": "DRINK", "place_id": str(c["place_id"]), "dur": KGamePace.act_min("DRINK"), "errand_kind": "", "errand_good": ""}, sim_minute, false)
			metrics["drinks_at_post"] = int(metrics.get("drinks_at_post", 0)) + 1
			continue

		if sim_minute >= float(c["task_end_min"]):
			_complete_current_task(c, sim_minute)
			var next_dec: Dictionary = _choose_next_task(c, hr_now, wday, false)
			_assign_task(c, next_dec, sim_minute, false)
			_recompute_citizen_mood(c, sim_minute)
	_sync_tools()

	var hr_bucket: int = int(floorf(sim_minute / 60.0))
	if hr_bucket != _last_hour_bucket:
		var hrs_elapsed: float = clampf(float(hr_bucket - _last_hour_bucket), 1.0, 6.0)
		_last_hour_bucket = hr_bucket
		_restock_workshops_and_stalls_conservatively()
		_tick_hourly_production(hrs_elapsed)
		books.observe(sim_minute, _ledger_totals())
		if jimjam_enabled:
			_jimjam().hour(sim_minute, hrs_elapsed)
		if govern_enabled:
			_govern_hour()
		if prices_enabled:
			_tick_prices(hrs_elapsed)
		_tick_unrest(hrs_elapsed, hr_bucket)
		_tick_hourly_pilgrims(hrs_elapsed)

	var day_bucket: int = int(floorf(sim_minute / 1440.0))
	if day_bucket != _last_day_bucket:
		_last_day_bucket = day_bucket
		if spoil_enabled:
			_spoil_night()
		if jimjam_enabled:
			_jimjam().night(sim_minute)
		_tick_daily_wear_payroll_and_loyalty()
		_tick_daily_social_lifecycle()
		_sync_moot_prop_mounts(false)
		_tick_news_daily(day_bucket, sim_minute)

	_drive_to(sim_minute)
	_tick_carts_and_caravans(sim_minute)

	var news_bucket: int = int(floorf(sim_minute / NEWS_EVERY_MIN))
	if news_bucket != _last_news_bucket:
		_last_news_bucket = news_bucket
		_tick_news(news_bucket, sim_minute)


func _drift_needs_and_relief(c: Dictionary, dt_m: float) -> void:
	var needs: Dictionary = c["needs"] as Dictionary
	var act: String = str(c["act"])
	var arrived: bool = sim_minute >= float(c["travel_end_min"])

	KTownNeeds.rise(needs, NEED_RATES_PER_MIN, dt_m, NEED_KEYS, {"drink": 1.32} if act == "WORK" else {},
		["sleep"] if act == "SLEEP" and arrived else [])

	if not arrived:
		return

	if NEED_FILL.has(act):
		KTownNeeds.relieve(needs, NEED_FILL[act], dt_m)
	match act:
		"WORK":
			if str(c["role"]).contains("Astronomer") or str(c["role"]).contains("Priest") or str(c["role"]).contains("Ephemerist"):
				needs["contemplate"] = maxf(0.0, float(needs["contemplate"]) - 0.25 * dt_m)


func _draw_good_from_place_or_warehouses(primary_pid: String, good_id: String, want_qty: float, consume_immediately: bool) -> float:
	var rem: float = want_qty
	var got: float = 0.0
	# what is at the place itself, or in a store beside it (its door within NEAR_STORE_M): what it lacks was to be
	# carried to it, or the buyer walks on to a store that has it (the owner, 2026-12-10)
	var search: Array = [primary_pid]
	if places.has(primary_pid):
		var pdoor: Vector3 = (places[primary_pid] as Dictionary)["door"] as Vector3
		for st_id: String in HAUL_STORES:
			if st_id != primary_pid and places.has(st_id) and pdoor.distance_to((places[st_id] as Dictionary)["door"] as Vector3) <= NEAR_STORE_M:
				search.append(st_id)
	for pid_v: Variant in search:
		if rem <= 1e-4:
			break
		var pid: String = str(pid_v)
		if not places.has(pid):
			continue
		var stk: Dictionary = (places[pid] as Dictionary)["stock"] as Dictionary
		var av: float = float(stk.get(good_id, 0.0))
		if av <= 1e-4:
			continue
		var take: float = minf(rem, av)
		if consume_immediately:
			_book_consume_dict(stk, good_id, take)
		else:
			stk[good_id] = av - take
		got += take
		rem -= take
	if consume_immediately and rem > 1e-4:
		(ledger["short"] as Dictionary)[good_id] = float((ledger["short"] as Dictionary).get(good_id, 0.0)) + rem
	return got


func _complete_current_task(c: Dictionary, now_min: float) -> void:
	var act: String = str(c["act"])
	var pid: String = str(c["place_id"])
	# a walk shorter than a tick is over before the poses are drawn: the task ends where the walk ended, not where it began
	if now_min >= float(c["travel_end_min"]) and bool(c.get("moving", false)) and (c.get("path_pts", []) as Array).size() >= 2 and not c.has("dyad"):
		c["pos"] = c["path_pts"][-1]
	var needs: Dictionary = c["needs"] as Dictionary
	if not places.has(pid):
		return
	var p: Dictionary = places[pid] as Dictionary

	# Complete embodied Porter cargo drop-off (`0.00` conservation drift!)
	var p_good: String = str(c.get("porter_cargo_good", ""))
	var p_qty: float = float(c.get("porter_cargo_qty", 0.0))
	# a load is set down only where it is going: a porter whose haul a drink or a meal broke off carries it on
	var p_dst0: String = str(c.get("porter_dst_id", ""))
	if p_dst0 != "" and places.has(p_dst0) and p_dst0 != pid:
		p_good = ""
	if p_good != "" and p_qty > 0.0:
		var dst_p_id: String = str(c.get("porter_dst_id", pid))
		if not places.has(dst_p_id):
			dst_p_id = "sw_mesa_cliff_vault"
		var accepted: float = _add_clamped_stock(dst_p_id, "stock", p_good, p_qty)
		if accepted < p_qty - 1e-4 and dst_p_id != DOCK and pid == dst_p_id:
			# what the hall had no room for, the porter carries back down to the dock (`_choose_porter_work_task`)
			_carry_out(c, p_good, accepted)
			c["porter_cargo_qty"] = p_qty - accepted
			c["porter_dst_id"] = DOCK
			c["porter_carry_back"] = true
			_end_team(c)
			p_qty = accepted
			p_good = ""
		elif accepted < p_qty - 1e-4:
			var here_stk: Dictionary = (places[dst_p_id] as Dictionary)["stock"] as Dictionary
			here_stk[p_good] = float(here_stk.get(p_good, 0.0)) + (p_qty - accepted)
	if p_good != "" and p_qty > 0.0:
		_carry_out(c, p_good)
		_end_team(c)
		c["porter_cargo_good"] = ""
		c["porter_cargo_qty"] = 0.0
		c["porter_dst_id"] = ""
		if str(c.get("porter_state", "")) == "from_cart":
			c["porter_state"] = ""
		metrics["porter_hauls"] = int(metrics["porter_hauls"]) + 1
		metrics["porter_kg_hauled"] = float(metrics.get("porter_kg_hauled", 0.0)) + p_qty * SkywatchItemCatalogScript.get_item_unit_kg(p_good)

	# a porter come to a cart for a load takes it off the cart now
	if str(c.get("porter_state", "")) == "to_cart":
		_porter_take_from_cart(c)

	# shopping carried home: it reaches the pantry when the citizen has come home with it
	if pid == str(c["home_id"]) and not (c.get("bag", {}) as Dictionary).is_empty():
		_deliver_bag(c, pid)

	if act == "EAT":
		_consume_meal_at(c, p, now_min)
		c["meals_count"] = int(c.get("meals_count", 0)) + 1
	elif act == "DRINK":
		needs["drink"] = maxf(0.0, float(needs["drink"]) - 42.0)
		c["drinks_count"] = int(c.get("drinks_count", 0)) + 1
		metrics["drinks_had"] = int(metrics["drinks_had"]) + 1
	elif act == "BUY":
		var ekind: String = str(c["errand_kind"])
		if ekind == "food":
			# Strictly conservative transfer from shop/granary stock -> household pantry within household `larder_chest` `m³` & `kg` capacity! (`0` conjured food!)
			var hid_b: String = str(c["home_id"])
			# what the household's shoppers already carry home counts against the larder's room
			var pending_b: Dictionary = {}
			for oc: Dictionary in citizens:
				if str(oc["home_id"]) == hid_b:
					var ob: Dictionary = oc.get("bag", {}) as Dictionary
					for og: Variant in ob:
						pending_b[og] = float(pending_b.get(og, 0.0)) + float(ob[og])
			# a few days' food for the household, by weight, two-fifths of it at most of any one good
			var n_hh: float = 1.0
			if places.has(hid_b):
				n_hh = maxf(1.0, float(((places[hid_b] as Dictionary)["residents"] as Array).size()))
			var want_kg: float = minf(SHOP_BAG_MAX_KG, n_hh * FOOD_KG_PER_DAY * SHOP_FOOD_DAYS)
			var total_b: float = 0.0
			var total_kg: float = 0.0
			var cost_b: float = 0.0
			var last_fg: String = ""
			for fg: String in FOOD_GOODS:
				if total_kg >= want_kg - 0.05:
					break
				var u_kg: float = SkywatchItemCatalogScript.get_item_unit_kg(fg)
				var room_h: float = get_place_remaining_units_for_good(hid_b, fg, "pantry") - float(pending_b.get(fg, 0.0))
				var want_f: float = minf(want_kg * 0.4, want_kg - total_kg) / maxf(0.5, u_kg)
				want_f = minf(want_f, room_h)
				if want_f * u_kg >= 0.25:
					var pulled: float = _draw_good_from_place_or_warehouses(pid, fg, want_f, false)
					if pulled > 0.0:
						# into the shopper's own hands: it is the household's when it has been carried home
						var bag_b: Dictionary = c["bag"] as Dictionary
						bag_b[fg] = float(bag_b.get(fg, 0.0)) + pulled
						_carry_in(c, fg, pulled)
						total_b += pulled
						total_kg += pulled * u_kg
						cost_b += pulled * u_kg * FOOD_T_PER_KG * price_factor(fg)
						last_fg = fg
			c["carrying_good"] = last_fg
			c["carrying_qty"] = total_b
			_citizen_spend_internal(c, cost_b, pid)
			if pid == hid_b and not (c.get("bag", {}) as Dictionary).is_empty():
				_deliver_bag(c, pid)
		elif ekind == "tool":
			var got_t: float = _draw_good_from_place_or_warehouses(pid, "fine_tools", 1.0, true)
			if got_t >= 0.5:
				# the new tool is made up from the guild's stock and carried to the work place, where it takes the
				# worn one's place on the rack (`_sync_tools`); the worn one is scrapped there
				c["new_tool"] = true
				c["carrying_good"] = "fine_tools"
				_carry_in(c, "fine_tools", 1.0)
				c["carrying_qty"] = got_t
				_citizen_spend_internal(c, 1.8 * price_factor("fine_tools"), pid)
		elif ekind == "clothes":
			var got_c: float = _draw_good_from_place_or_warehouses(pid, "cloth", 1.0, true)
			if got_c >= 0.5:
				# the cloth is carried home and made up there (`_sync_tools`): the clothes are new only then
				c["carrying_good"] = "cloth"
				_carry_in(c, "cloth", 1.0)
				c["carrying_qty"] = got_c
				_citizen_spend_internal(c, 1.5 * price_factor("cloth"), pid)
		elif ekind == "poultice":
			var got_p: float = _draw_good_from_place_or_warehouses(pid, "poultice", 1.0, true)
			if got_p >= 0.5:
				c["carrying_good"] = "poultice"
				_carry_in(c, "poultice", 1.0)
				c["carrying_qty"] = got_p
				_citizen_spend_internal(c, 1.2 * price_factor("poultice"), pid)
		needs["material"] = maxf(0.0, float(needs["material"]) - 38.0)
		var hh_done: int = int(c.get("household_id", -1))
		if hh_done >= 0 and hh_done < households.size() and int((households[hh_done] as Dictionary).get("active_shopper_idx", -1)) == int(c["idx"]):
			(households[hh_done] as Dictionary)["active_shopper_idx"] = -1
		c["errand_kind"] = ""
		metrics["errands_completed"] = int(metrics["errands_completed"]) + 1
	elif act == "SLEEP":
		c["sleeps_count"] = int(c.get("sleeps_count", 0)) + 1
		# a new tool stays with its owner overnight, to be taken to work in the morning (`_sync_tools`)
		if pid == str(c["home_id"]) and not bool(c.get("new_tool", false)):
			if str(c.get("carrying_good", "")) != "":
				_carry_out(c, str(c["carrying_good"]))
			c["carrying_good"] = ""
			c["carrying_qty"] = 0.0


## a citizen pays for what it bought, in rupees, into the till of the place that sold it (the Crown's purse where the
## place keeps none: a mess, a hall's own kitchen). Money moves between accounts; none is made
func _citizen_spend_internal(c: Dictionary, amount_t: float, pid: String = "") -> void:
	if kmoney == null or amount_t <= 0.0:
		return
	var to: String = ("till:" + pid) if kmoney.call("has", "till:" + pid) else "crown:skywatch"
	kmoney.call("pay", "cit:%d" % int(c["idx"]), to, _mr(amount_t), "bought at " + (pid if pid != "" else "the hall"))


## Skywatch's meals (KTownNeeds.meal_policy "store", RECONCILE step 7a): two dishes out of a store make a full meal, a
## dish counting when 0.55 of its portion was drawn; the dishes in the order tried at a mess, at home (the pantry, the
## household's FOOD_GOODS) and eaten out (a tavern's or a stall's: one dish out is a served meal, `_consume_meal_at`)
static var MEAL_POLICY: Dictionary = KTownNeeds.meal_policy("store", {
	"dishes": ["rice", "flatbread", "frostoat", "snowpotato", "apricot", "spiced_chai"], "want_n": 2, "min_share": 0.55,
	"ease_full": {"eat": 76.0, "drink": 32.0}, "ease_one": {"eat": 42.0, "drink": 18.0}})
const MEAL_DISHES_OUT: Array = ["flatbread", "spiced_chai", "rice", "apricot", "snowpotato", "frostoat"]
const MEAL_EASE_NONE := {"eat": 16.0}             # sat down to a meal with nothing on the table: the sitting alone


func _consume_meal_at(c: Dictionary, p: Dictionary, now_min: float) -> void:
	var needs: Dictionary = c["needs"] as Dictionary
	var is_home: bool = str(p["id"]) == str(c["home_id"])
	var pid: String = str(p["id"])
	var n: int = 0
	var from_place := func(g: String, por: float) -> float:
		return _draw_good_from_place_or_warehouses(pid, g, por, true)
	if bool(p["mess"]):
		n = KTownNeeds.dishes_from(MEAL_POLICY, from_place, _dish_units)
	elif is_home:
		# the pantry gives a whole dish or none
		var pantry: Dictionary = p["pantry"] as Dictionary
		var from_pantry := func(g: String, por: float) -> float:
			if float(pantry.get(g, 0.0)) < por:
				return 0.0
			_book_consume_dict(pantry, g, por)
			return por
		n = KTownNeeds.dishes_from(MEAL_POLICY, from_pantry, _dish_units, FOOD_GOODS)
	else:
		n = KTownNeeds.dishes_from(MEAL_POLICY, from_place, _dish_units, MEAL_DISHES_OUT)
		if n >= 1:
			n = int(MEAL_POLICY["want_n"])          # (a dish served out is a cooked meal)
		_citizen_spend_internal(c, 0.45, pid)
		metrics["eaten_out"] = int(metrics["eaten_out"]) + 1

	var ease: Dictionary = KTownNeeds.meal_ease(MEAL_POLICY, n)
	KTownNeeds.ease(needs, ease if not ease.is_empty() else MEAL_EASE_NONE)
	if n >= int(MEAL_POLICY["want_n"]):
		c["cooked_bonus_until"] = now_min + 480.0
		metrics["cooked_meals"] = int(metrics["cooked_meals"]) + 1
	metrics["meals_eaten"] = int(metrics["meals_eaten"]) + 1


func _household_food_days(home_id: String) -> float:
	if not places.has(home_id):
		return 5.0
	var hp: Dictionary = places[home_id] as Dictionary
	if bool(hp["mess"]):
		return 5.0
	var n_res: float = maxf(1.0, float((hp["residents"] as Array).size()))
	var pantry: Dictionary = hp["pantry"] as Dictionary
	var tot_kg: float = 0.0
	for fg: String in FOOD_GOODS:
		tot_kg += float(pantry.get(fg, 0.0)) * SkywatchItemCatalogScript.get_item_unit_kg(fg)
	return tot_kg / (n_res * FOOD_KG_PER_DAY)


## one dish of a meal, in the good's units (half of MEAL_KG)
func _dish_units(good_id: String) -> float:
	return MEAL_KG * 0.5 / maxf(0.5, SkywatchItemCatalogScript.get_item_unit_kg(good_id))


func detect_special_astrological_occasion(day_val: float, hour_val: float, sky_state: Dictionary = {}) -> Dictionary:
	var hr: float = fposmod(hour_val, 24.0)
	var sun_alt: float = float(sky_state.get("sunAlt", -14.0 if (hr >= 18.8 or hr < 6.4) else 22.0))
	var ecl_frac: float = float(sky_state.get("eclipse", 0.0))
	var is_night_or_twilight: bool = (hr >= 17.4 or hr < 6.8) or sun_alt < -1.0
	var day_i: int = int(roundf(day_val))

	if ecl_frac > 0.04:
		return {
			"id": "total_eclipse",
			"title": "Gerēttu Saisijī — Total Solar-Giant Syzygy",
			"lines": [
				"Behold, traveler! I am Ambro—even in daytime I keep vigil at the Sacred Hearth for Gerēttu Saisijī, the Grand Syzygy Eclipse!",
				"Right now the Sun passes directly behind our tidally locked Ringed Sovereign, turning midday twilight-violet while the Giant's ice-rings blaze like a golden halo.",
				"In Jamtōkku chronicle, a Royal Syzygy seals the boundary of an epoch. Peer through any eyepiece on the [Sun/Eclipse] setting to witness the ring-plane corona!",
			],
		}

	if not is_night_or_twilight:
		return {}

	var matched_id: String = ""
	if day_i == 44 and absf(hr - 23.5) < 0.35:
		matched_id = "spawn_six_moon_night"

	if matched_id == "" and celestial != null and (celestial.get("astrological_dates") is Array):
		for ad_v: Variant in (celestial.get("astrological_dates") as Array):
			var ad: Dictionary = ad_v as Dictionary
			var ad_id: String = str(ad.get("id", ""))
			if ad_id == "total_eclipse":
				continue
			var ad_day: int = int(roundf(float(ad.get("day", -999.0))))
			if day_i == ad_day or ((ad_id == "double_dark" or ad_id == "full_concordance") and posmod(day_i - ad_day, 91) == 0):
				matched_id = ad_id
				break

	if matched_id == "" and day_i == 44:
		matched_id = "spawn_six_moon_night"

	if matched_id == "" and not sky_state.is_empty():
		var wk_lit: float = 0.5
		var th_lit: float = 0.5
		var day_transit_now: bool = false
		var td_occult_now: bool = false
		var lap_up: int = 0
		for mv: Variant in (sky_state.get("moons", []) as Array):
			var md: Dictionary = mv as Dictionary
			var mn: String = str(md.get("name", "")).to_lower()
			var mlit: float = float(md.get("lit", 0.5))
			var mdir: Vector3 = md.get("dir", Vector3.ZERO) as Vector3
			if mn == "week":
				wk_lit = mlit
			elif mn == "thirteen":
				th_lit = mlit
			elif mn == "day":
				if int(md.get("front", 0)) == 1 and absf(float(md.get("along", 99.0))) < 1.05:
					day_transit_now = true
				if mdir.y > 0.08:
					lap_up += 1
			elif mn == "two-day":
				if int(md.get("front", 1)) == 0 and absf(float(md.get("along", 99.0))) < 1.65:
					td_occult_now = true
				if mdir.y > 0.08:
					lap_up += 1
			elif mn == "four-day" and mdir.y > 0.08:
				lap_up += 1
		if wk_lit <= 0.08 and th_lit <= 0.08:
			matched_id = "double_dark"
		elif wk_lit >= 0.88 and th_lit >= 0.88:
			matched_id = "full_concordance"
		elif day_transit_now:
			matched_id = "day_transit"
		elif td_occult_now:
			matched_id = "hidden_child"
		elif lap_up == 3 and day_i % 11 == 0:
			matched_id = "laplace_parade"

	var j_date: String = str(celestial.call("format_jamtokku_date", day_val, hr)) if (celestial != null and celestial.has_method("format_jamtokku_date")) else ("Day %d" % day_i)
	match matched_id:
		"spawn_six_moon_night":
			return {
				"id": "spawn_six_moon_night",
				"title": "Six-Moon Arrival Vigil (%s)" % j_date,
				"lines": [
					"Peace of the Six Spheres upon you, traveler! I am Ambro, Astronomer-Priest of Skywatch. You arrive on an auspicious vigil—%s, near the heart of our 91-day Count." % j_date,
					"Look eastward above the Mesa: because Krator is tidally locked to the Ringed Sovereign, our Giant hangs motionless in Skywatch's sky while its six moons—Dē, Tū-Dē, crimson Fōr-Dē, Vīkku, Thartīn, and Trojan Kampaniyan—weave the living clock of the heavens.",
					"Tonight the moons stand high along the ring-plane, blessing pilgrims and pass-caravans alike. Climb the Rock-Cut Stairway behind me and press [E] at any refractor or minaret alidade to behold their discs magnified!",
				],
			}
		"full_concordance":
			return {
				"id": "full_concordance",
				"title": "Gerēttu Kankōrdansu — Full-Moons Concordance",
				"lines": [
					"Rejoice by the Sacred Hearth, traveler! I am Ambro—tonight is Gerēttu Kankōrdansu, the Full Concordance of the Counting Moons (%s)!" % j_date,
					"Both seven-day Vīkku and thirteen-day Thartīn blaze at full phase together beside the Ringed Sovereign, flooding our 3,817-metre summit in twin silver ring-light.",
					"In Jamtōkku custom this is a Raja's Night: caravan charters, treaties, and marriage vows sworn beneath the Double Full Moon carry the witness of the entire Count.",
				],
			}
		"double_dark":
			return {
				"id": "double_dark",
				"title": "Dabal Dārkku · Van Sandē (Count 1/91)",
				"lines": [
					"Step softly toward the fire, pilgrim—I am Ambro. Tonight is Dabal Dārkku, Van Sandē, the sacred Double Dark that resets our 91-day Count (%s)." % j_date,
					"Once every ninety-one days—thirteen seven-day weeks matching seven thirteen-day circuits—both Counting Moons, Vīkku and Thartīn, turn their unlit hemispheres toward Krator at the same hour.",
					"With the two great lantern-moons dark, only the inner Laplace trio—volcanic Dē, grooved Tū-Dē, and red Fōr-Dē—gleam like coals on the rings, marking a clean slate for debts and ledgers.",
				],
			}
		"day_transit":
			return {
				"id": "day_transit",
				"title": "Dē-Kuros — Kiln-Blessed Transit",
				"lines": [
					"Welcome, traveler! I am Ambro, keeping watch over Dē-Kuros—the Kiln-Blessed Transit (%s)!" % j_date,
					"Innermost Dē laps Krator every twelve hours, tidally kneaded until its sulfur calderas glow; tonight it crosses directly across the sunlit cloud-bands of the Ringed Sovereign.",
					"Down in Karavan-Pet, our calamine lens-founders light their glass kilns under this transit so telescope objectives anneal without flaw. Aim an eyepiece at [Dē (Day)] to watch its crossing!",
				],
			}
		"laplace_parade":
			return {
				"id": "laplace_parade",
				"title": "Laplāsu Chēn — Inner Moon Resonance Trio",
				"lines": [
					"Greetings, star-seeker! I am Ambro—tonight the Priory celebrates the Laplāsu Chēn, the Triple Resonance Parade (%s)." % j_date,
					"Volcanic Dē, icy grooved Tū-Dē, and iron-red Fōr-Dē are locked in an ancient 1:2:4 orbital harmony; tonight all three gather side-by-side within a single eyepiece field beside the rings!",
					"Walk up to the East Rim Lunar Refractor or the Raja's Eye at the +77-metre summit to compare all three worlds in one breath.",
				],
			}
		"hidden_child":
			return {
				"id": "hidden_child",
				"title": "Hiddan Chailhdu — Limb-Graze Occultation",
				"lines": [
					"Peace be upon your road, traveler—I am Ambro. Tonight we observe the Hiddan Chailhdu, the Omen of the Hidden Child (%s)." % j_date,
					"Watch the Ringed Sovereign's rim closely: grooved icy Tū-Dē is slipping behind the Giant's limb in occultation, hiding from Krator while its sister moons shine on.",
					"Our day-keepers teach that counsels sworn or children born during Tū-Dē's hiding keep secrets deeper than the contact-spring cavern.",
				],
			}
		"new_fire_solstice":
			return {
				"id": "new_fire_solstice",
				"title": "Nyū Faiyar — Winter Solstice Vigil",
				"lines": [
					"Warmth of the New Fire upon you, pilgrim! I am Ambro—tonight is Nyū Faiyar, the Winter Solstice vigil (%s) that anchors our 365-day solar year." % j_date,
					"At sundown the Sun set at azimuth 242° straight along our Solstice Minaret's alidade; every hearth in Karavan-Pet and the Priory was extinguished and relit from this Sacred Hearth behind me.",
					"Warm your hands by the newborn flame, then ascend the Mesa to watch the evening moons bless the turning of the year.",
				],
			}
		"planetary_parade":
			return {
				"id": "planetary_parade",
				"title": "Sēvan-Stār Parēdu — Seven Sister Planets",
				"lines": [
					"Up before daybreak, traveler? Well timed! I am Ambro, greeting observers for the Sēvan-Stār Parēdu—the Dawn Parade of all Seven Sister Planets (%s)." % j_date,
					"Arcing above Skywatch's negative horizon shine scorched Āshu, the double planet Rastu & Sindar, clouded Vēlu, golden Kraun, ringed Furostu, and eccentric Vandiraru.",
					"Open any telescope eyepiece and use the [Planets] bar—at high magnification you can split the Rust-and-Cinder binary pair yourself!",
				],
			}
		"spring_equinox":
			return {
				"id": "spring_equinox",
				"title": "17 Ceppatampar — Equinox First-Crescent Watch",
				"lines": [
					"Welcome to the Equinox Watch of 17 Ceppatampar, traveler! I am Ambro—tonight day and night stand in equal balance across Krator (%s)." % j_date,
					"Following the Double Dark, both Counting Moons—Vīkku and Thartīn—emerge tonight as slender waxing crescents beside the Giant's rings.",
					"Our ephemerists in the Grand Library measure tonight's first crescent to calibrate every star-almanac carried down the Royal Jimjam Pass.",
				],
			}
	return {}


func _pick_phil_entertainment_venue(c: Dictionary, hr_now: float) -> String:
	var cur_pid: String = str(c["place_id"])
	var best_pid: String = "sw_chai_tavern"
	var best_score: float = -1e9
	var step_hash: int = int(floorf(sim_minute / 22.0)) + int(c["seed"])
	for i: int in range(PHIL_ENTERTAINMENT_PLACES.size()):
		var pid: String = PHIL_ENTERTAINMENT_PLACES[i]
		if not places.has(pid):
			continue
		var p: Dictionary = places[pid] as Dictionary
		if not place_reg.open_at(pid, hr_now):
			continue
		var kind_s: String = str(p["kind"])
		var tavern_wt: float = 4.2 if kind_s in ["tavern", "inn", "caravanserai"] else (2.6 if kind_s in ["sacred_plaza", "shop"] else 2.1)
		if pid == cur_pid:
			tavern_wt *= 0.18
		var roll_v: float = fposmod(sin(float((step_hash + i * 17) * 12.9898)) * 43758.5453, 1.0)
		var sc: float = tavern_wt * (0.65 + 0.75 * roll_v)
		if sc > best_score:
			best_score = sc
			best_pid = pid
	return best_pid


func _choose_hero_task(c: Dictionary, hr_now: float, _wday: int, initial_snap: bool) -> Dictionary:
	var hk: String = str(c["hero_kind"])
	var needs: Dictionary = c["needs"] as Dictionary
	var cur_pos: Vector3 = c["pos"] as Vector3
	# up for a cup of water where they sleep, between sleeps
	if not initial_snap and str(c["act"]) == "SLEEP" and float(needs["drink"]) >= 60.0:
		metrics["drinks_between_sleeps"] = int(metrics.get("drinks_between_sleeps", 0)) + 1
		return {"act": "DRINK", "place_id": str(c["place_id"]), "dur": KGamePace.act_min("DRINK"), "custom_spot": cur_pos, "exact_spot": true, "exact_y": true}

	if hk == "phil":
		var phil_sleep_hr: bool = (hr_now >= 2.25 and hr_now < 8.0)
		if phil_sleep_hr or float(needs["sleep"]) >= 86.0:
			return {
				"act": "SLEEP", "place_id": "sw_chai_tavern", "dur": 95.0,
				"custom_spot": Vector3(-31.50, 3.89, 213.00), "exact_spot": true, "exact_y": true, "bed_slot_pref": 1,
			}
		if float(needs["drink"]) >= 58.0:
			var drink_tavern: bool = (int(sim_minute) % 3 != 0) and (hr_now >= 6.0 and hr_now < 23.9)
			var w_dest: String = "sw_chai_tavern" if drink_tavern else _nearest_place_with_activity(cur_pos, "DRINK", hr_now)
			if w_dest == "":
				w_dest = "sw_well_north"
			return {"act": "DRINK", "place_id": w_dest, "dur": KGamePace.act_min("DRINK")}
		if float(needs["eat"]) >= 50.0 or ((hr_now >= 8.2 and hr_now < 9.5 or hr_now >= 18.5 and hr_now < 20.5) and float(needs["eat"]) >= 30.0):
			var eat_spots: Array[String] = ["sw_chai_tavern", "sw_pilgrim_inn", "sw_caravanserai", "sw_shop_food"]
			var eat_pick: String = eat_spots[posmod(int(floorf(sim_minute / 30.0)), eat_spots.size())]
			if hr_now >= 20.0 and eat_pick == "sw_shop_food":
				eat_pick = "sw_chai_tavern"
			return {"act": "EAT", "place_id": eat_pick, "dur": KGamePace.act_min("EAT")}
		if initial_snap and int(roundf(_current_sky_day)) == 44 and hr_now >= 22.8:
			return {
				"act": "SOCIALIZE", "place_id": "sw_forecourt_plaza", "dur": KGamePace.act_min("SOCIALIZE"),
				"custom_spot": Vector3(2.20, 4.64, 95.80), "exact_spot": true, "exact_y": false,
				"look_target": Vector3(-2.60, 4.66, 102.50),
			}
		var ent_pid: String = _pick_phil_entertainment_venue(c, hr_now)
		var ent_act: String = "SOCIALIZE" if float(needs["socialize"]) >= float(needs["relax"]) * 0.65 else "RELAX"
		return {"act": ent_act, "place_id": ent_pid, "dur": KGamePace.act_min(ent_act)}

	if hk == "ambro":
		var occ: Dictionary = detect_special_astrological_occasion(_current_sky_day, hr_now, _current_sky_state)
		var on_special_vigil: bool = not occ.is_empty()
		# (a vigil kept, he sleeps the morning out and leaves the sanctuary's dawn rite to the priests: up at 08:00 he
		# slept 4.5 h a night, C8)
		var ambro_sleep_hr: bool = (hr_now >= 3.6 and hr_now < 9.8) if on_special_vigil else (hr_now >= 22.2 or hr_now < 5.7)
		if (ambro_sleep_hr and not (on_special_vigil and initial_snap)) or float(needs["sleep"]) >= 84.0:
			return {
				"act": "SLEEP", "place_id": "sw_chief_astronomer_office", "dur": 90.0,
				"custom_spot": Vector3(5.20, 34.00, -46.60), "exact_spot": true, "exact_y": true, "bed_slot_pref": 0,
			}
		if float(needs["drink"]) >= 66.0 and not initial_snap:
			return {"act": "DRINK", "place_id": "sw_stepwell_kund", "dur": KGamePace.act_min("DRINK")}
		if (float(needs["eat"]) >= 58.0 or ((hr_now >= 7.2 and hr_now < 8.3 or hr_now >= 17.0 and hr_now < 17.6) and float(needs["eat"]) >= 32.0 and not on_special_vigil)) and not initial_snap:
			return {
				"act": "EAT", "place_id": "sw_chief_astronomer_office", "dur": KGamePace.act_min("EAT"),
				"custom_spot": Vector3(1.20, 33.44, -46.05), "exact_spot": true, "exact_y": true,
			}

		if on_special_vigil:
			return {
				"act": "CONTEMPLATE",
				"contemplate_kind": "vigil",
				"place_id": "sw_forecourt_plaza",
				"dur": KGamePace.act_min("CONTEMPLATE", 38.0, "vigil"),
				"custom_spot": Vector3(-3.35, 4.64, 99.75),
				"exact_spot": true,
				"exact_y": false,
				"look_target": Vector3(-2.60, 4.66, 102.50),
			}

		if hr_now >= 5.7 and hr_now < 9.8:
			return {"act": "WORK", "place_id": "sw_ceremonial_sanctuary", "dur": 42.0}
		elif hr_now >= 9.8 and hr_now < 12.2:
			return {
				"act": "WORK",
				"place_id": "sw_chief_astronomer_office",
				"dur": 42.0,
				"custom_spot": Vector3(0.90, 28.16, -46.65),
				"exact_spot": true,
				"exact_y": true,
				"look_target": Vector3(0.90, 28.95, -45.75),
			}
		elif hr_now >= 12.2 and hr_now < 13.4:
			return {"act": "WORK", "place_id": "sw_ephemeris_library", "dur": 36.0}
		elif hr_now >= 13.4 and hr_now < 14.7:
			return {"act": "WORK", "place_id": "sw_orrery_rotunda", "dur": 38.0}
		elif hr_now >= 14.7 and hr_now < 17.0:
			return {
				"act": "WORK",
				"place_id": "sw_summit_observatory",
				"dur": 45.0,
				"custom_spot": Vector3(-1.65, 77.14, 13.45),
				"exact_spot": true,
				"exact_y": true,
				"look_target": Vector3(0.80, 77.14, 15.60),
			}
		elif hr_now >= 17.6 and hr_now < 20.2:
			return {
				"act": "WORK",
				"place_id": "sw_chief_astronomer_office",
				"dur": 42.0,
				"custom_spot": Vector3(0.90, 28.16, -46.65),
				"exact_spot": true,
				"exact_y": true,
				"look_target": Vector3(0.90, 28.95, -45.75),
			}
		return {"act": "CONTEMPLATE", "place_id": "sw_forecourt_plaza", "dur": KGamePace.act_min("CONTEMPLATE", 38.0, "stargazing"), "contemplate_kind": "stargazing"}

	if hk == "barista":
		var chotu_sleep_hr: bool = (hr_now >= 23.4 or hr_now < 6.3)
		if chotu_sleep_hr or float(needs["sleep"]) >= 86.0:
			return {
				"act": "SLEEP", "place_id": "sw_chai_tavern", "dur": 95.0,
				"custom_spot": Vector3(-31.50, 3.89, 210.80), "exact_spot": true, "exact_y": true, "bed_slot_pref": 0,
			}
		if float(needs["drink"]) >= 64.0 and not initial_snap:
			return {"act": "DRINK", "place_id": "sw_well_north", "dur": KGamePace.act_min("DRINK")}
		if (float(needs["eat"]) >= 56.0 or ((hr_now >= 6.3 and hr_now < 7.3 or hr_now >= 21.3 and hr_now < 22.3) and float(needs["eat"]) >= 28.0)) and not initial_snap:
			var meal_pl: String = "sw_shop_food" if (hr_now >= 7.0 and hr_now < 19.8) else "sw_pilgrim_inn"
			return {"act": "EAT", "place_id": meal_pl, "dur": KGamePace.act_min("EAT")}
		if hr_now >= 7.3 and hr_now < 21.3:
			return {
				"act": "WORK",
				"place_id": "sw_chai_tavern",
				"dur": 55.0,
				"custom_spot": Vector3(-33.70, 3.43, 219.76),
				"exact_spot": true,
				"exact_y": true,
				"look_target": Vector3(-33.70, 3.43, 216.50),
			}
		if float(needs["material"]) >= 45.0 and hr_now >= 7.5 and hr_now < 19.2:
			return {"act": "BUY", "place_id": "sw_shop_spice", "dur": KGamePace.act_min("BUY"), "errand_kind": "browse", "errand_good": "spiced_chai"}
		var eve_pl: String = "sw_caravanserai" if int(floorf(sim_minute / 30.0)) % 2 == 0 else "sw_forecourt_plaza"
		return {"act": "SOCIALIZE", "place_id": eve_pl, "dur": KGamePace.act_min("SOCIALIZE")}

	return {"act": "RELAX", "place_id": str(c["home_id"]), "dur": KGamePace.act_min("RELAX")}


func _choose_porter_work_task(c: Dictionary, initial_snap: bool) -> Dictionary:
	# Embodied `Mesa Undercroft Porter` loop: carries goods from the Ground-Level Cart Dock (`sw_mesa_cliff_vault`)
	# up the subterranean ramp & Mesa stair to the Under-Observatory Cellars & Priory Halls, and carries finished
	# `almanacs` / `brass_optics` back down to the Ground-Level Cart Dock for outbound caravans!
	var cur_pl: String = str(c["place_id"])
	if initial_snap:
		var stage_pls: Array[String] = ["sw_mesa_cliff_vault", "sw_mesa_optics_cellar", "sw_mesa_almanac_depository", "sw_mesa_provisions_cellar"]
		return {"act": "WORK", "place_id": stage_pls[int(c["idx"]) % stage_pls.size()], "dur": 16.0}

	# a load still in hand (one a hall had no room for) is carried back to the dock first
	if bool(c.get("porter_carry_back", false)) and str(c.get("porter_cargo_good", "")) != "":
		c["porter_carry_back"] = false
		return {"act": "WORK", "place_id": str(c.get("porter_dst_id", DOCK)), "dur": 12.0}
	c["porter_carry_back"] = false
	# a haul a drink or a meal broke off is taken on to where it was going
	var held_dst: String = str(c.get("porter_dst_id", ""))
	if str(c.get("porter_cargo_good", "")) != "" and str(c.get("porter_state", "")) != "from_cart" and places.has(held_dst) and held_dst != cur_pl:
		return {"act": "WORK", "place_id": held_dst, "dur": 12.0}
	if cur_pl != "sw_mesa_cliff_vault":
		# Pick up finished Priory/Undercroft exports (`almanacs` or `brass_optics`) to bring down to the ground-level cart dock!
		var up_stk: Dictionary = (places[cur_pl] as Dictionary)["stock"] as Dictionary if places.has(cur_pl) else {}
		var wait_e: float = 0.0
		for exp_g: String in ["almanacs", "brass_optics"]:
			var av_e: float = float(up_stk.get(exp_g, 0.0))
			var room_d: float = get_place_remaining_units_for_good("sw_mesa_cliff_vault", exp_g)
			if av_e >= 4.0 and room_d >= 2.0:
				var mate_e: int = _find_porter_mate(c) if TEAM_GOODS.has(exp_g) else -1
				var load_e: float = team_load_units(c, citizens[mate_e], exp_g) if mate_e >= 0 else porter_load_units(c, exp_g)
				var take_e: float = minf(load_e, minf(av_e - 2.0, room_d))
				if take_e >= 0.5:
					up_stk[exp_g] = av_e - take_e
					c["porter_cargo_good"] = exp_g
					c["porter_cargo_qty"] = take_e
					c["porter_dst_id"] = "sw_mesa_cliff_vault"
					if mate_e >= 0 and take_e > porter_load_units(c, exp_g) + 0.25:
						wait_e = _start_team(c, mate_e, exp_g, take_e, "sw_mesa_cliff_vault")
					else:
						_carry_in(c, exp_g, take_e)
					break
		return {"act": "WORK", "place_id": "sw_mesa_cliff_vault", "dur": 12.0, "depart_delay": wait_e}

	# a load just taken off a cart goes into the dock's store
	if str(c.get("porter_state", "")) == "from_cart" and str(c.get("porter_cargo_good", "")) != "":
		var in_spots: Array = (places[DOCK] as Dictionary)["spots"] as Array
		var store_at: Vector3 = in_spots[2 + int(c["idx"]) % maxi(1, in_spots.size() - 2)]
		return {"act": "WORK", "place_id": DOCK, "dur": 0.4, "errand_kind": "", "errand_good": "", "custom_spot": store_at, "exact_spot": true, "exact_y": true,
			"walk_in_place": true}
	c["porter_state"] = ""
	# loads go round in turn (cart unloads included): a porter who has carried more today than one waiting by the door lets that one go first
	var day_k: int = int(floorf(sim_minute / 1440.0))
	var my_loads: int = int(c.get("porter_loads", 0)) if int(c.get("porter_loads_day", -1)) == day_k else 0
	for o: Dictionary in citizens:
		if o != c and str(o.get("porter_state", "")) == "rest" and str(o["place_id"]) == DOCK:
			var o_loads: int = int(o.get("porter_loads", 0)) if int(o.get("porter_loads_day", -1)) == day_k else 0
			if o_loads < my_loads:
				return _porter_rest_task(c)
	# a cart at the dock to unload comes before anything else
	var unload_dec: Dictionary = _porter_unload_task(c)
	if not unload_dec.is_empty():
		return unload_dec

	# At `sw_mesa_cliff_vault`: pick an upper vault or Priory hall needing restock!
	var dock_stk: Dictionary = (places["sw_mesa_cliff_vault"] as Dictionary)["stock"] as Dictionary
	var porter_routes: Array = [
		["palm_paper", "sw_mesa_almanac_depository"],
		["palm_paper", "sw_ephemeris_library"],
		["palm_paper", "sw_summit_observatory"],
		["lens_blanks", "sw_mesa_optics_cellar"],
		["precision_parts", "sw_mesa_optics_cellar"],
		["bronze_ingots", "sw_mesa_optics_cellar"],
		["charcoal_fuel", "sw_mesa_almanac_depository"],
		["rice", "sw_mesa_provisions_cellar"],
		["salt", "sw_mesa_provisions_cellar"],
	]
	# a hall up on the mesa that wants a good the dock holds comes first (the hourly wants: carts do not go up there)
	var mesa_wants: Array = []
	for w_v: Variant in KTownCarry.wants(haul_book):
		var w_m: Dictionary = w_v as Dictionary
		if not KTownCarry.can_take(_porter_carrier(c), w_m):
			continue
		if not _cart_reaches(str(w_m["to"])) and str(w_m["to"]) != DOCK and float(dock_stk.get(str(w_m["g"]), 0.0)) >= 1.0:
			mesa_wants.append([str(w_m["g"]), str(w_m["to"])])
	var offset_k: int = int(c["idx"]) + int(floorf(sim_minute / 15.0))
	var n_mw: int = mesa_wants.size()
	if n_mw > 0:
		porter_routes = mesa_wants + porter_routes
	for ri: int in range(porter_routes.size()):
		# the halls' wants in turn first (spread over the porters), then the standing rounds, rotated
		var pr: Array = (porter_routes[(offset_k + ri) % n_mw] if ri < n_mw else porter_routes[n_mw + (offset_k + ri - n_mw) % (porter_routes.size() - n_mw)]) as Array
		var pg: String = str(pr[0])
		var dst_id: String = str(pr[1])
		var av_d: float = float(dock_stk.get(pg, 0.0))
		var room_u: float = get_place_remaining_units_for_good(dst_id, pg)
		var max_carry: float = porter_load_units(c, pg)
		if av_d >= 1.5 and room_u >= 1.0:
			# a load is taken out of the dock's store at the store: a porter further off walks there first
			var st_spots: Array = (places[DOCK] as Dictionary)["spots"] as Array
			var st_at: Vector3 = st_spots[2 + int(c["idx"]) % maxi(1, st_spots.size() - 2)]
			if (c["pos"] as Vector3).distance_to(st_at) > 8.0:
				return {"act": "WORK", "place_id": DOCK, "dur": 0.3, "errand_kind": "", "errand_good": "", "custom_spot": st_at, "exact_spot": true, "exact_y": true,
					"walk_in_place": true}
			# a heavy good, and another porter standing by: the two take a crate of it between them
			var mate_i: int = _find_porter_mate(c) if TEAM_GOODS.has(pg) else -1
			var team_u: float = team_load_units(c, citizens[mate_i], pg) if mate_i >= 0 else 0.0
			var take_u: float = minf(maxf(max_carry, team_u), minf(av_d, room_u))
			c["porter_loads"] = my_loads + 1
			c["porter_loads_day"] = day_k
			dock_stk[pg] = av_d - take_u
			c["porter_cargo_good"] = pg
			c["porter_cargo_qty"] = take_u
			c["porter_dst_id"] = dst_id
			var wait_u: float = 0.0
			if mate_i >= 0 and take_u > max_carry + 0.25:
				wait_u = _start_team(c, mate_i, pg, take_u, dst_id)
			else:
				_carry_in(c, pg, take_u)
			return {"act": "WORK", "place_id": dst_id, "dur": 12.0, "depart_delay": wait_u}

	# nothing to carry and no cart to unload: wait with the others by the dock
	return _porter_rest_task(c)


## a contemplation of a kind: the kind's own row of the one table (KGamePace.ACT_MIN, step 7c: vigil 45, stargazing 34,
## witness 30, reflection 38). The act stays CONTEMPLATE; the task carries its kind.
static func _contemplate(dest: String, kind: String, extra: Dictionary = {}) -> Dictionary:
	var e: Dictionary = extra.duplicate()
	e["contemplate_kind"] = kind
	return _task(dest, "CONTEMPLATE", KGamePace.act_min("CONTEMPLATE", 38.0, kind), e)


## THE CHOICE OF TASK (KTownTask, RECONCILE step 7b): one chain of steps in the needs' order, each a gate and Skywatch's
## policy, with the town's own steps where its rules put them: the named heroes' days first, the rear of a crate with
## it, the unrest's crowd and strike after the shopping carried home, the moot after the errands. Each policy keeps the
## old branch's body; an everyday act (drink, eat, buy, company, rest, a stretch of work) takes KGamePace.ACT_MIN's
## minutes (decision 5: the same in every town), the rest (a sleep, a porter's leg, a crowd, a vigil) its own.
const TASK_ORDER: Array = ["hero", "mate", "night", "wake", "drink", "supper", "eat", "bag", "unrest", "work", "errand", "moot", "social"]
## hungry by the eat meter (a pressure, 0 met .. 100): the shared gate; a mealtime's lower bar is Skywatch's own (`_eat_due`)
static var EAT_POLICY: Dictionary = KTownNeeds.meal_policy("pressure", {"field": "needs", "key": "eat", "above": 56.0})
var _task_chain: Dictionary = {}


func _choose_next_task(c: Dictionary, hr_now: float, wday: int, initial_snap: bool) -> Dictionary:
	if _task_chain.is_empty():
		_task_chain = KTownTask.chain({
			"hero": KTownTask.step(func(cc: Dictionary, _t: Dictionary) -> bool: return bool(cc.get("is_hero", false)), _task_hero),
			"mate": KTownTask.step(func(cc: Dictionary, _t: Dictionary) -> bool: return str(cc.get("team_role", "")) == "mate", _task_mate),
			"night": KTownTask.step(_night_due, _task_sleep),
			"wake": KTownTask.step(_wake_cup_due, _task_wake_cup),
			"drink": KTownTask.pressure_step("drink", _task_drink, 66.0, "needs"),
			"supper": KTownTask.step(_supper_due, _task_supper),
			"eat": KTownTask.step(_eat_due, _task_eat),
			"bag": KTownTask.step(Callable(), _task_bag_home),
			"unrest": KTownTask.step(func(_cc: Dictionary, _t: Dictionary) -> bool: return _unrest_stage_i >= 2, _task_unrest),
			"work": KTownTask.step(_work_due, _task_work),
			"errand": KTownTask.step(Callable(), _task_errand),
			"moot": KTownTask.step(Callable(), _task_moot),
			"social": KTownTask.step(Callable(), _task_free_time),
		}, TASK_ORDER)
	# a porter's wait by the dock door ends with the task it was (the next wait sets it again)
	if not bool(c.get("is_hero", false)) and str(c.get("porter_state", "")) == "rest":
		c["porter_state"] = ""
	var ctx: Dictionary = {"hr": hr_now, "wday": wday, "snap": initial_snap, "now": sim_minute, "hid": str(c["home_id"])}
	var t: Dictionary = KTownTask.settle(KTownTask.choose(_task_chain, c, ctx), _place_known, str(c["home_id"]))
	t["place_id"] = str(t["dest"])
	if not t.has("errand_kind"):
		t["errand_kind"] = ""
	if not t.has("errand_good"):
		t["errand_good"] = ""
	return t


func _place_known(pid: String) -> bool:
	return places.has(pid)


## a task with its own minutes (not an everyday act), Skywatch's extra fields with it
static func _task(dest: String, act: String, dur: float, extra: Dictionary = {}) -> Dictionary:
	var t: Dictionary = KTownTask.task(dest, act, dur)
	t.merge(extra)
	return t


## an everyday act, for the one table's minutes (KGamePace.ACT_MIN)
static func _act(dest: String, act: String, extra: Dictionary = {}) -> Dictionary:
	var t: Dictionary = KTownTask.act(dest, act)
	t.merge(extra)
	return t


## a decision in Skywatch's own shape ({act, place_id, dur, ...}: a hero's day, a porter's legs) as a chain task
static func _as_task(dec: Dictionary) -> Dictionary:
	dec["dest"] = str(dec.get("place_id", ""))
	return dec


func _task_hero(c: Dictionary, x: Dictionary) -> Dictionary:
	return _as_task(_choose_hero_task(c, float(x["hr"]), int(x["wday"]), bool(x["snap"])))


## the rear end of a crate stays with it until the lead has set the load down
func _task_mate(c: Dictionary, _x: Dictionary) -> Dictionary:
	var lead_i: int = int(c.get("team_lead", -1))
	if lead_i >= 0 and lead_i < citizens.size() and str((citizens[lead_i] as Dictionary).get("porter_cargo_good", "")) != "" and int((citizens[lead_i] as Dictionary).get("team_mate", -1)) == int(c["idx"]):
		return _task(str(c["place_id"]), "WORK", 2.0)
	c["team_role"] = ""
	c["team_lead"] = -1
	return {}


func _night_due(c: Dictionary, x: Dictionary) -> bool:
	return KTownRota.asleep(str(c["shift"]), float(x["hr"])) or float((c["needs"] as Dictionary)["sleep"]) >= 92.0


func _task_sleep(c: Dictionary, x: Dictionary) -> Dictionary:
	var hr_now: float = float(x["hr"])
	var hid: String = str(x["hid"])
	# up for a cup of water at home between sleeps (a day-sleeper's long sleep would otherwise go thirsty)
	if not bool(x["snap"]) and float((c["needs"] as Dictionary)["drink"]) >= 60.0 and str(c["place_id"]) == hid:
		metrics["drinks_between_sleeps"] = int(metrics.get("drinks_between_sleeps", 0)) + 1
		return _act(hid, "DRINK")
	var sleep_dur: float = 110.0 if bool(x["snap"]) else 85.0
	if str(c["shift"]) != "night" and hr_now < 5.6:
		sleep_dur = clampf((5.80 - hr_now) * 60.0, 20.0, 85.0)
	return _task(hid, "SLEEP", sleep_dur)


## a cup of water at home on waking (a meal eases thirst too, so a day-sleeper fed on waking and after the shift would
## otherwise go a day with no drink taken)
func _wake_cup_due(c: Dictionary, x: Dictionary) -> bool:
	return not bool(x["snap"]) and str(c["act"]) == "SLEEP" and str(c["place_id"]) == str(x["hid"]) and float((c["needs"] as Dictionary)["drink"]) >= 20.0


func _task_wake_cup(_c: Dictionary, x: Dictionary) -> Dictionary:
	metrics["drinks_on_waking"] = int(metrics.get("drinks_on_waking", 0)) + 1
	return _act(str(x["hid"]), "DRINK")


func _task_drink(c: Dictionary, x: Dictionary) -> Dictionary:
	var w_pl: String = _post_or_well(c, _nearest_place_with_activity(c["pos"] as Vector3, "DRINK", float(x["hr"]), false, int(c["idx"])))
	return _act(w_pl, "DRINK") if w_pl != "" else {}


## a worker at the post drinks from the water kept there when the nearest well or tavern is more than a short walk off
## (a watch on the minaret does not walk an hour for a cup); elsewhere, the well
const POST_WATER_WALK_MIN := 15.0


func _post_or_well(c: Dictionary, well_id: String) -> String:
	var here: String = str(c["place_id"])
	if here == "" or here != str(c["work_id"]) or not places.has(here):
		return well_id
	if well_id == "" or _walk_min_est(c["pos"] as Vector3, well_id, here) > POST_WATER_WALK_MIN:
		return here
	return well_id


## Shared Household Suppers (18:00-20:00) draw co-resident kin home to dine together
func _supper_due(c: Dictionary, x: Dictionary) -> bool:
	var hr_now: float = float(x["hr"])
	var shift_s: String = str(c["shift"])
	return hr_now >= 18.0 and hr_now < 20.0 and float((c["needs"] as Dictionary)["eat"]) >= 26.0 and _household_food_days(str(x["hid"])) > 0.35 and shift_s != "late" and shift_s != "night"


func _task_supper(_c: Dictionary, x: Dictionary) -> Dictionary:
	return _act(str(x["hid"]), "EAT")


## hungry (the shared gate on the eat meter), or a mealtime and peckish: a night worker's mealtimes are on waking and
## after the shift, before the day's sleep (KTownRota's night: work 19:30-05:00, asleep 09:00-16:30)
func _eat_due(c: Dictionary, x: Dictionary) -> bool:
	var hr_now: float = float(x["hr"])
	var meal_time: bool = (hr_now >= 5.6 and hr_now < 7.6) or (hr_now >= 18.0 and hr_now < 20.6)
	if str(c["shift"]) == "night":
		meal_time = (hr_now >= 16.5 and hr_now < 19.3) or (hr_now >= 5.0 and hr_now < 9.0)
	return KTownNeeds.hungry(EAT_POLICY, c, float(x["now"])) or (meal_time and float((c["needs"] as Dictionary)["eat"]) >= 34.0)


## where to eat: at home with food in the larder, else (or one meal in five, by day) a tavern near at hand
func _task_eat(c: Dictionary, x: Dictionary) -> Dictionary:
	var hr_now: float = float(x["hr"])
	var hid: String = str(x["hid"])
	var cur_pos: Vector3 = c["pos"] as Vector3
	var food_days: float = _household_food_days(hid)
	var eat_out_roll: bool = ((int(c["seed"]) + int(sim_minute)) % 5 == 0) and hr_now >= 7.0 and hr_now < 22.0 and str(c.get("age_bracket", "adult")) != "child"
	if food_days > 0.35 and not eat_out_roll:
		return _act(hid, "EAT")
	var tavern_id: String = _nearest_place_with_activity(cur_pos, "EAT", hr_now, true, int(c["idx"]))
	if tavern_id != "" and food_days > 0.35 and _walk_min_est(cur_pos, tavern_id, str(c["place_id"])) > LEISURE_WALK_MIN:
		tavern_id = ""                       # (eating out is for a tavern near at hand; there is food at home)
	return _act(tavern_id if tavern_id != "" else hid, "EAT")


## shopping in hand is carried home first (a carry, not a rest: its own minutes)
func _task_bag_home(c: Dictionary, x: Dictionary) -> Dictionary:
	var hid: String = str(x["hid"])
	if not (c.get("bag", {}) as Dictionary).is_empty() and str(c["place_id"]) != hid and _bag_fits_home(c, hid):
		return _task(hid, "RELAX", 8.0)
	return {}


## THE UNREST (a host rule: KUnrest's stage, `_tick_unrest`): at demand and over, some of the town stand before the Priory
## in the hour before supper to be heard; at strike, some hands are down through the working day (a load in hand is
## carried first). A crowd's minutes are its own
func _task_unrest(c: Dictionary, x: Dictionary) -> Dictionary:
	if str(c.get("age_bracket", "adult")) == "child" or not places.has(UNREST_PLAZA) or str(c.get("porter_cargo_good", "")) != "" or str(c.get("team_role", "")) != "":
		return {}
	var hr_now: float = float(x["hr"])
	var c_idx: int = int(c["idx"])
	var day_u: int = int(floorf(sim_minute / 1440.0))
	if hr_now >= 16.4 and hr_now < 18.0 and posmod(c_idx * 7 + day_u * 3, 100) < int(UNREST_CROWD_SHARE[_unrest_stage_i]):
		return _task(UNREST_PLAZA, "SOCIALIZE", 45.0)
	if _unrest_stage_i >= 3 and not bool(c["dependant"]) and str(c["work_id"]) != "" and hr_now >= 8.0 and hr_now < 17.0 and posmod(c_idx * 13 + 5, 100) < UNREST_STRIKE_SHARE:
		return _task(UNREST_PLAZA, "SOCIALIZE", 60.0)
	return {}


func _work_due(c: Dictionary, x: Dictionary) -> bool:
	return not bool(c["dependant"]) and str(c["work_id"]) != "" and int(x["wday"]) != int(c["rest_day"]) and KTownRota.in_window(float(x["hr"]), KTownRota.window(str(c["shift"])))


## at work in the shift's window: a worn tool replaced first; the porters' legs are their own (`_choose_porter_work_task`)
func _task_work(c: Dictionary, x: Dictionary) -> Dictionary:
	var hr_now: float = float(x["hr"])
	if float(c["tool_wear"]) >= 0.88 and not bool(c.get("new_tool", false)) and hr_now >= 7.0 and hr_now < 19.0:
		var tool_shop: String = _find_shop_selling("fine_tools", c["pos"] as Vector3)
		if tool_shop != "":
			return _act(tool_shop, "BUY", {"errand_kind": "tool", "errand_good": "fine_tools"})
	if str(c["role"]) == "Mesa Undercroft Porter":
		return _as_task(_choose_porter_work_task(c, bool(x["snap"])))
	return _act(str(c["work_id"]), "WORK")


## One-Shopper Delegated Household BUY Errand (`active_shopper_idx`): children never shop alone
func _task_errand(c: Dictionary, x: Dictionary) -> Dictionary:
	var hr_now: float = float(x["hr"])
	if hr_now < 7.0 or hr_now >= 19.2 or str(c.get("age_bracket", "adult")) == "child":
		return {}
	var hid: String = str(x["hid"])
	var c_idx: int = int(c["idx"])
	var cur_pos: Vector3 = c["pos"] as Vector3
	if _household_food_days(hid) < 1.8:
		var hh_i: int = int(c.get("household_id", -1))
		var can_shop: bool = true
		if hh_i >= 0 and hh_i < households.size():
			var cur_sh: int = int((households[hh_i] as Dictionary).get("active_shopper_idx", -1))
			if cur_sh >= 0 and cur_sh != c_idx and cur_sh < citizens.size() and (str(citizens[cur_sh]["act"]) == "BUY" or not ((citizens[cur_sh] as Dictionary).get("bag", {}) as Dictionary).is_empty()):
				can_shop = false                     # (one is out buying, or on the way home with it)
		if can_shop:
			var f_shop: String = _find_food_shop(cur_pos)
			if f_shop != "":
				if hh_i >= 0 and hh_i < households.size():
					(households[hh_i] as Dictionary)["active_shopper_idx"] = c_idx
				return _act(f_shop, "BUY", {"errand_kind": "food", "errand_good": "flatbread"})
	if float(c["clothes_wear"]) >= 0.88:
		var c_shop: String = _find_shop_selling("cloth", cur_pos)
		if c_shop != "":
			return _act(c_shop, "BUY", {"errand_kind": "clothes", "errand_good": "cloth"})
	return {}


## THE MOOT (a host rule: the equinox's Silent Moot, `is_moot_active`): a share of the town goes to witness it (a vigil's
## minutes, its own)
func _task_moot(c: Dictionary, x: Dictionary) -> Dictionary:
	var hr_now: float = float(x["hr"])
	if is_moot_active() and hr_now >= 8.0 and hr_now < 18.2 and str(c.get("age_bracket", "adult")) != "child" and (int(c["idx"]) + int(floorf(sim_minute / 45.0))) % 19 == 0:
		return _contemplate("sw_moot_witness_pavilion", "witness")
	return {}


## free time: company, rest, contemplation or browsing, by the needs and the traits, near where one is
func _task_free_time(c: Dictionary, x: Dictionary) -> Dictionary:
	var hr_now: float = float(x["hr"])
	var hid: String = str(x["hid"])
	var needs: Dictionary = c["needs"] as Dictionary
	var traits: Dictionary = c["traits"] as Dictionary
	var cur_pos: Vector3 = c["pos"] as Vector3
	# one far from home whose round and the walk back would run into bedtime heads home now and winds down there briefly
	# (a round begun across the town at bedtime would put the walk home into the night's sleep)
	# (and one at home in the hour before bed stays in)
	if str(c["place_id"]) == hid:
		if KTownRota.asleep(str(c["shift"]), fmod(hr_now + 1.0, 24.0)):
			return _act(hid, "RELAX")
	else:
		var home_walk: float = _walk_min_est(cur_pos, hid, str(c["place_id"]))
		if home_walk > POST_WATER_WALK_MIN and KTownRota.asleep(str(c["shift"]), fmod(hr_now + (home_walk + 40.0) / 60.0, 24.0)):
			return _task(hid, "RELAX", 10.0)
	var s_soc: float = float(needs["socialize"]) * float(traits["sociable"])
	var s_rel: float = float(needs["relax"])
	var s_con: float = float(needs["contemplate"]) * float(traits["devout"])
	var s_mat: float = float(needs["material"]) * (1.2 if (hr_now >= 8.0 and hr_now < 18.5) else 0.2)

	var best_act: String = "SOCIALIZE"
	var best_sc: float = s_soc
	if s_con > best_sc:
		best_sc = s_con
		best_act = "CONTEMPLATE"
	if s_rel > best_sc:
		best_sc = s_rel
		best_act = "RELAX"
	if s_mat > best_sc and hr_now >= 7.5 and hr_now < 19.0 and str(c.get("age_bracket", "adult")) != "child":
		best_act = "BUY"

	# company, rest or reflection go on where one already is, when that venue (not a home: a house's company is its
	# own) offers it and is open: a round at the tavern is followed by another there, not a walk to the next tavern
	# (with the one table's shorter acts, RECONCILE decision 5, the free time is chosen more often a day)
	var here: String = str(c["place_id"])
	if best_act != "BUY" and places.has(here) and not (str((places[here] as Dictionary)["kind"]) in ["home", "farmhouse"]) \
			and ((places[here] as Dictionary)["activities"] as Array).has(best_act) and place_reg.open_at(here, hr_now) \
			and (here != "sw_moot_witness_pavilion" or is_moot_active()):
		if best_act == "CONTEMPLATE":
			return _contemplate(here, "reflection")
		return _act(here, best_act)
	var free_pl: String = _nearest_place_with_activity(cur_pos, best_act, hr_now, best_act != "RELAX", int(c["idx"]))
	# free time is spent near where one is: a venue past LEISURE_WALK_MIN's walk is given up for home (RECONCILE step 2:
	# at the one pace a farmhouse's 580 m into town is two hours each way)
	if free_pl != "" and free_pl != hid and _walk_min_est(cur_pos, free_pl, str(c["place_id"])) > LEISURE_WALK_MIN:
		free_pl = hid
		# company far from town is a neighbour's: the nearest other household within the walk, sought too once an
		# evening by one whose first want was out of reach (a farm with family at home spent every evening indoors, C10)
		var day_v: int = int(floorf(sim_minute / 1440.0))
		var evening_call: bool = best_act != "BUY" and hr_now >= 18.5 and hr_now < 21.5 and int(c.get("visit_day", -1)) != day_v
		if best_act == "SOCIALIZE" or evening_call:
			# (a call of custom is on the next farm, under half an hour off by the lanes; an hour each way put the town over its walking share)
			var nb_best: float = LEISURE_WALK_MIN if best_act == "SOCIALIZE" else NEIGHBOUR_CALL_MIN
			best_act = "SOCIALIZE"
			c["visit_day"] = day_v
			for pid_n: Variant in place_reg.by_act("SOCIALIZE"):
				var pn: Dictionary = places[str(pid_n)] as Dictionary
				if str(pid_n) == hid or not (str(pn["kind"]) in ["home", "farmhouse"]):   # (a farm's neighbours are farms)
					continue
				var wn: float = _walk_min_est(cur_pos, str(pid_n), str(c["place_id"]))
				if str(pn["kind"]) == "farmhouse" and wn > NEIGHBOUR_CALL_MIN:
					continue          # (a farm calls on the next farm only)
				if wn < nb_best:
					nb_best = wn
					free_pl = str(pid_n)
		if not ((places[free_pl] as Dictionary).get("activities", []) as Array).has(best_act) or best_act == "BUY":
			best_act = "RELAX"
	if free_pl == "":
		free_pl = hid
		best_act = "RELAX"
	if best_act == "CONTEMPLATE":
		return _contemplate(free_pl, "reflection")      # (not an everyday act of the one table yet: step 7c)
	return _act(free_pl, best_act, {"errand_kind": "browse" if best_act == "BUY" else ""})


## free time and eating out go no farther than this walk (game minutes, at the one pace about 260 m)
const LEISURE_WALK_MIN := 60.0
## the evening's call on a neighbour goes no farther than this walk
const NEIGHBOUR_CALL_MIN := 25.0


## the walk to a place's door, game minutes: the straight line and a third for the way's turns, at WALK_M_PER_MIN
## from a place (from_pid), the walk its route takes on the town's ways (cached a pair of places): the straight line
## and a third came in under the hour for a farmhouse's 455 m round to the Fire-Court (106 min), and the farm went
## to the forecourt each evening and slept 4 h (C8, RECONCILE step 2)
func _walk_min_est(from_pos: Vector3, pid: String, from_pid: String = "") -> float:
	if not places.has(pid):
		return 0.0
	var dp: Vector3 = (places[pid] as Dictionary)["door"] as Vector3
	if from_pid != "" and from_pid != pid and places.has(from_pid):
		_route_door_m(from_pid, pid)
	var line_min: float = (Vector2(from_pos.x, from_pos.z).distance_to(Vector2(dp.x, dp.z)) * 1.3 + absf(from_pos.y - dp.y) * 2.2) / WALK_M_PER_MIN
	if from_pid != "" and from_pid != pid and places.has(from_pid):
		var rm: float = _route_door_m(from_pid, pid)
		if rm >= 0.0:
			# (the longer of the two: the route's length, and the line with its climb weighed; a climb up the mesa is
			# no shorter for the way being straight)
			var sd: Vector3 = (places[from_pid] as Dictionary)["door"] as Vector3
			return maxf(line_min, (rm + Vector2(from_pos.x, from_pos.z).distance_to(Vector2(sd.x, sd.z))) / WALK_M_PER_MIN)
	return line_min


## metres from a place's door to another's by its route on the ways (-1: none), cached a pair (ktown_walk)
func _route_door_m(from_pid: String, pid: String) -> float:
	return walk.pair_cached(from_pid, pid, _route_door_m_calc.bind(from_pid, pid))


func _route_door_m_calc(from_pid: String, pid: String) -> float:
	var sp: Dictionary = places[from_pid] as Dictionary
	var nr: Array[String] = find_nav_route(str(sp["nav_id"]), str((places[pid] as Dictionary)["nav_id"]), false)
	var m := 0.0
	var prev: Vector3 = sp["door"] as Vector3
	for nid: String in nr:
		var np: Vector3 = (nav_nodes[nid] as Dictionary)["pos"] as Vector3
		m += prev.distance_to(np)
		prev = np
	m += prev.distance_to((places[pid] as Dictionary)["door"] as Vector3)
	return m if not nr.is_empty() else -1.0


func _nearest_place_with_activity(from_pos: Vector3, act: String, hr_now: float, prefer_public: bool = false, cit_idx: int = -1) -> String:
	var list_p: Array = place_reg.by_act(act)
	var best_id: String = ""
	var best_score: float = 1e12
	var pos_venues: Dictionary = {}
	var neg_venues: Dictionary = {}
	if cit_idx >= 0 and cit_idx < citizens.size() and act in ["SOCIALIZE", "RELAX", "EAT", "DRINK"]:
		for td: Dictionary in (citizens[cit_idx]["ties"] as Array):
			var nb_i: int = int(td["target_idx"])
			if nb_i < 0 or nb_i >= citizens.size():
				continue
			var nb_pl: String = str(citizens[nb_i]["place_id"])
			var tk: String = str(td["kind"])
			if tk in ["rival", "grudge"]:
				neg_venues[nb_pl] = true
			elif tk in ["spouse", "best_friend", "sweetheart", "drinking_companion", "friend"]:
				pos_venues[nb_pl] = true
	for pid_v: Variant in list_p:
		var pid: String = str(pid_v)
		if pid == "sw_moot_witness_pavilion" and not is_moot_active():
			continue
		var p: Dictionary = places[pid] as Dictionary
		if prefer_public and str(p["kind"]) == "home":
			continue
		if not place_reg.open_at(pid, hr_now):
			continue
		var dp: Vector3 = p["door"] as Vector3
		var d: float = from_pos.distance_to(dp) + absf(from_pos.y - dp.y) * 2.2
		var jitter: float = fposmod(sin(float(p["hash_f"]) * 0.013 + sim_minute * 0.07) * 437.5, 18.0)
		var sc: float = d + jitter
		if pos_venues.has(pid):
			sc /= 2.4
		if neg_venues.has(pid):
			sc *= 4.0
		if sc < best_score:
			best_score = sc
			best_id = pid
	return best_id


## the nearest place that sells food and has some on hand (else the nearest that sells it): an empty counter sends
## the shopper on to one with food, who carries it home from there
func _find_food_shop(from_pos: Vector3) -> String:
	var best_id: String = ""
	var best_d: float = 1e12
	var seen: Dictionary = {}
	for fg: String in FOOD_GOODS:
		for pid_v: Variant in (_shops_by_good.get(fg, []) as Array):
			var pid: String = str(pid_v)
			if seen.has(pid):
				continue
			seen[pid] = true
			var p: Dictionary = places[pid] as Dictionary
			var stk: Dictionary = p["stock"] as Dictionary
			var has_food: bool = false
			for fg2: String in FOOD_GOODS:
				if (p.get("shop", []) as Array).has(fg2) and float(stk.get(fg2, 0.0)) >= 0.5:
					has_food = true
					break
			var d: float = from_pos.distance_to(p["door"] as Vector3) + (0.0 if has_food else 400.0)
			if d < best_d:
				best_d = d
				best_id = pid
	return best_id


func _find_shop_selling(good_key: String, from_pos: Vector3) -> String:
	var list_s: Array = _shops_by_good.get(good_key, []) as Array
	var best_id: String = ""
	var best_d: float = 1e12
	for pid_v: Variant in list_s:
		var pid: String = str(pid_v)
		var p: Dictionary = places[pid] as Dictionary
		var stk_v: float = float((p["stock"] as Dictionary).get(good_key, 0.0))
		var penalty: float = 0.0 if stk_v >= 1.0 else 180.0
		var d: float = from_pos.distance_to(p["door"] as Vector3) + penalty
		if d < best_d:
			best_d = d
			best_id = pid
	return best_id


func _assign_task(c: Dictionary, dec: Dictionary, now_min: float, snap_in_progress: bool) -> void:
	var dst_id: String = str(dec["place_id"])
	if not places.has(dst_id):
		dst_id = str(c["home_id"])
	var src_id: String = str(c["place_id"])
	var dst_p: Dictionary = places[dst_id] as Dictionary
	var spots: Array = dst_p["spots"] as Array
	var has_custom: bool = dec.get("custom_spot") is Vector3
	var dst_spot: Vector3 = (dec["custom_spot"] as Vector3) if has_custom else (spots[(int(c["idx"]) + int(now_min)) % spots.size()] as Vector3)
	var prev_act: String = str(c["act"])
	var was_exact: bool = bool(c.get("exact_spot", false))
	# where it sets out from, and by which node: one who gets up, from beside its bed (sw_inside.gd)
	var from_pos: Vector3 = c["pos"]
	var src_nav: String = str((places[src_id] as Dictionary)["nav_id"]) if places.has(src_id) else ""
	var down := {}                             # (the ladder it comes down by, and the one it goes up)
	var up := {}
	if inside.places.has(src_id):
		var out_of: Array = inside.out_of(src_id, from_pos, src_nav)
		from_pos = out_of[0]
		src_nav = out_of[1]
		down = out_of[3] if out_of.size() > 3 else {}

	c.erase("to_bed")
	if str(dec["place_id"]) != str(c.get("place_id", "")):
		c.erase("dyad")
	c["act"] = str(dec["act"])
	c["errand_kind"] = str(dec.get("errand_kind", ""))
	c["errand_good"] = str(dec.get("errand_good", ""))
	c["bed_slot_pref"] = int(dec.get("bed_slot_pref", -1))
	c["exact_spot"] = bool(dec.get("exact_spot", false))
	c["exact_y"] = bool(dec.get("exact_y", false)) or bool(dst_p.get("subterranean", false))
	c["has_look_target"] = dec.get("look_target") is Vector3
	c["look_target"] = (dec["look_target"] as Vector3) if bool(c["has_look_target"]) else Vector3.ZERO
	c["at_eyepiece"] = false

	# Position one active Summit astronomer directly at the lowered Raja's Eye eyepiece (`(0.0, 77.16, 4.26) -> (0.0, 77.16, 3.60)`) with empty hands!
	if dst_id == "sw_summit_observatory" and str(c["act"]) == "WORK" and not has_custom and not bool(c.get("is_hero", false)):
		var rl_s: String = str(c["role"])
		if rl_s.contains("Astronomer") or rl_s.contains("Observer") or rl_s.contains("Sight-Keeper"):
			var eyepiece_taken: bool = false
			for oc_i: int in range(citizens.size()):
				if oc_i != int(c["idx"]) and bool(citizens[oc_i].get("at_eyepiece", false)) and str(citizens[oc_i]["place_id"]) == "sw_summit_observatory" and str(citizens[oc_i]["act"]) == "WORK":
					eyepiece_taken = true
					break
			if not eyepiece_taken:
				dst_spot = Vector3(0.0, 77.16, 4.26)
				c["exact_spot"] = true
				c["exact_y"] = true
				c["has_look_target"] = true
				c["look_target"] = Vector3(0.0, 77.16, 3.60)
				c["at_eyepiece"] = true
			elif spots.size() > 1:
				dst_spot = spots[1 + ((int(c["idx"]) + int(now_min)) % (spots.size() - 1))] as Vector3
	if c.get("venues_visited") is Dictionary:
		(c["venues_visited"] as Dictionary)[dst_id] = int((c["venues_visited"] as Dictionary).get(dst_id, 0)) + 1

	# and where it goes: to its bed, which it takes as it sets off for it, or to a spot on one of the place's floors
	var dst_nav: String = str(dst_p["nav_id"])
	if inside.places.has(dst_id):
		var bed: int = _take_bed(c, dst_id, prev_act == "SLEEP") if str(c["act"]) == "SLEEP" else -1
		if bed >= 0:
			dst_spot = inside.places[dst_id]["beds"][bed][0]
			dst_nav = inside.places[dst_id]["beds"][bed][1]
			up = inside.places[dst_id]["beds"][bed][3] if inside.places[dst_id]["beds"][bed].size() > 3 else {}
		else:
			dst_nav = inside.node_at(dst_id, dst_spot, dst_nav)

	# another task in the place it is already in: the same business goes on where it stands; other business there it
	# walks to (before, it was set on another of the place's spots at once, up to 38 m off: the sim audit, C2)
	var walk_here: bool = false
	if src_id == dst_id and not snap_in_progress and not has_custom and not bool(c["at_eyepiece"]) and not bool(dec.get("walk_in_place", false)):
		if str(c["act"]) == prev_act and c.get("spot") is Vector3:
			dst_spot = c["spot"] as Vector3
			if (c["pos"] as Vector3).distance_to(dst_spot) > 1.6:
				walk_here = true                       # (it stood by the one it carried with, not at its own spot)
			elif was_exact != bool(c["exact_spot"]):
				dst_spot = _centre_for(c, c["pos"], now_min)
		elif (c["pos"] as Vector3).distance_to(dst_spot) > 0.4:
			walk_here = true
		else:
			dst_spot = _centre_for(c, c["pos"], now_min)
	elif src_id == dst_id and not snap_in_progress:
		walk_here = true                               # (to the very spot it is given there, or the eyepiece)

	# (one who is to stand about there sways round the spot: the walk ends where that begins)
	var stands_at: Vector3 = dst_spot + _sway(c, float(c.get("stands_from", 0.0)))
	var pts: Array[Vector3] = []
	var snaps: Array[bool] = []
	var legs: Dictionary = {}                  # the number of a leg's last point -> the stair or bridge the leg is on (sw_ways.gd)
	var via: Array = []
	var nroute: Array[String] = []
	if src_id != dst_id and places.has(src_id):
		nroute = find_nav_route(src_nav, dst_nav, false)
		if not down.is_empty():
			SkywatchLadder.go_by(down, false, pts, snaps, legs)
		else:
			pts.append(from_pos)
			snaps.append(false)
		if _in_rest_ring(pts[0]):
			# from where the porters wait: out of the dock already, so its door is on the way only to the inside
			nroute = nroute.slice(1)
			via = _dock_via(pts[0], (nav_nodes[nroute[0]] as Dictionary)["pos"] as Vector3 if not nroute.is_empty() else dst_spot)
			for q: Vector3 in via:
				pts.append(q)
				snaps.append(false)
		SkywatchWays.go_by(nav_nodes, nroute, pts, snaps, legs)
		pts.append(stands_at)
		snaps.append((not bool(c["exact_y"])) and (not bool(dst_p["indoor"])) and float(dst_spot.y) < 12.0)
	elif (bool(dec.get("walk_in_place", false)) or walk_here) and (c["pos"] as Vector3).distance_to(dst_spot) > 0.4:
		# a walk within one place: straight, but at the dock (a porter between the store, a cart and where they wait)
		if not down.is_empty():
			SkywatchLadder.go_by(down, false, pts, snaps, legs)
		else:
			pts.append(from_pos)
			snaps.append(false)
		via = _dock_via(pts[0], dst_spot) if dst_id == DOCK else []
		for q: Vector3 in via:
			pts.append(q)
			snaps.append(false)
		if src_nav != dst_nav:
			nroute = find_nav_route(src_nav, dst_nav, false)
			SkywatchWays.go_by(nav_nodes, nroute, pts, snaps, legs)
		pts.append(stands_at)
		snaps.append(false)
	if not up.is_empty() and pts.size() >= 2:
		SkywatchLadder.go_by(up, true, pts, snaps, legs)

	var cum := PackedFloat32Array()
	var total_m: float = 0.0
	if pts.size() >= 2:
		cum.resize(pts.size())
		cum[0] = 0.0
		for pi: int in range(1, pts.size()):
			# (up a ladder it is slower: as long as what one walks meanwhile)
			total_m += float((legs[pi] as Dictionary)["long"]) if legs.has(pi) and (legs[pi] as Dictionary).has("ladder") else pts[pi - 1].distance_to(pts[pi])
			cum[pi] = total_m

	# a citizen carrying more than its strength carries freely walks slower (KInventory.speed)
	var walk_min: float = total_m / (WALK_M_PER_MIN * (float((c["inv"] as RefCounted).call("speed")) if c.has("inv") else 1.0))
	var dwell_min: float = float(dec.get("dur", 35.0)) * (1.0 if bool(c.get("is_hero", false)) else (0.80 + 0.40 * fposmod(float(c["seed"]) * 0.137, 1.0)))

	c["place_id"] = dst_id
	c["spot"] = dst_spot
	c["path_pts"] = pts
	c["path_snaps"] = snaps
	c["path_cum"] = cum
	c["path_total_m"] = total_m
	c["path_side"] = ways.sides(pts, legs)
	c["path_legs"] = legs
	# the stretch of it where one keeps to one's own side: all of it but the porters' way, which is between carts and people
	var narrow: int = via.size() - via.count(DOCK_DOOR)
	c["lane_from_m"] = cum[narrow] if narrow > 0 and _in_rest_ring(pts[0]) else 0.0
	c["lane_to_m"] = cum[-1 - narrow] if narrow > 0 and _in_rest_ring(pts[-1]) else total_m
	# (indoors the free floor is as wide as one: in the middle of it)
	if not nroute.is_empty() and (nav_nodes[nroute[0]].has("inside") or nav_nodes[nroute[-1]].has("inside")):
		var open := nroute.filter(func(n: String) -> bool: return not nav_nodes[n].has("inside"))
		if nav_nodes[nroute[0]].has("inside"):
			c["lane_from_m"] = cum[pts.find(nav_nodes[open[0]]["pos"])] if not open.is_empty() else total_m
		if nav_nodes[nroute[-1]].has("inside"):
			c["lane_to_m"] = cum[pts.find(nav_nodes[open[-1]]["pos"])] if not open.is_empty() else 0.0

	if snap_in_progress:
		KMover.warp(c, "setup")                 # (the town laid out as it stands: no one walked here)
		var roll_walk: bool = (not bool(c.get("is_hero", false))) and (int(c["idx"]) % 4 == 1) and total_m > 8.0 and str(c["act"]) != "SLEEP"
		if roll_walk:
			var frac: float = 0.15 + 0.70 * fposmod(float(c["seed"]) * 0.271, 1.0)
			c["travel_start_min"] = now_min - walk_min * frac
			c["travel_end_min"] = float(c["travel_start_min"]) + walk_min
			c["task_end_min"] = float(c["travel_end_min"]) + dwell_min * 0.6
		else:
			c["travel_start_min"] = now_min - walk_min - 2.0
			c["travel_end_min"] = now_min - 1.0
			c["pos"] = dst_spot
			c["task_end_min"] = now_min + (dwell_min if bool(c.get("is_hero", false)) else dwell_min * (0.25 + 0.75 * fposmod(float(c["seed"]) * 0.313, 1.0)))
	else:
		# (a wait before setting off: a porter standing by a crate until the other end of it is manned)
		var wait_m: float = maxf(0.0, float(dec.get("depart_delay", 0.0)))
		c["travel_start_min"] = now_min + wait_m
		c["travel_end_min"] = now_min + wait_m + walk_min
		c["task_end_min"] = now_min + wait_m + walk_min + dwell_min
	if pts.size() >= 2:
		c["stands_from"] = c["travel_end_min"]
	if pts.size() >= 2 or snap_in_progress:
		c.erase("dyad")                            # (it leaves whom it talked to)


## the bed one takes who goes to sleep at a place of `inside`: the one it lies in, the one it asks for, or the first free one from
## its own number on; one there is no way to only when no other is free. -1: none is
func _take_bed(c: Dictionary, pid: String, abed: bool) -> int:
	var slot: int = int(c.get("bed_slot", -1))
	if abed and slot >= 0 and str(c.get("bed_pid", "")) == pid:
		return slot
	var beds: Array = inside.places[pid]["beds"]
	var taken := PackedByteArray()
	taken.resize(beds.size())
	for o: Dictionary in citizens:
		if str(o["act"]) == "SLEEP" and str(o.get("bed_pid", "")) == pid and int(o.get("bed_slot", -1)) >= 0 and o["idx"] != c["idx"]:
			taken[int(o["bed_slot"])] = 1
	var pref: int = int(c.get("bed_slot_pref", -1))
	slot = pref if pref >= 0 and pref < beds.size() and taken[pref] == 0 else -1
	for by_a_way: bool in [true, false]:
		for k: int in beds.size():
			var b: int = (int(c["idx"]) + k) % beds.size()
			if slot < 0 and taken[b] == 0 and bool(beds[b][2]) == by_a_way:
				slot = b
	c["bed_slot"] = slot
	c["bed_pid"] = pid
	return slot


func _recompute_citizen_mood(c: Dictionary, now_min: float) -> void:
	var needs: Dictionary = c["needs"] as Dictionary
	var sat_sum: float = (
		(100.0 - float(needs["eat"])) * 1.45
		+ (100.0 - float(needs["drink"])) * 1.45
		+ (100.0 - float(needs["sleep"])) * 1.30
		+ (100.0 - float(needs["socialize"])) * 0.90
		+ (100.0 - float(needs["relax"])) * 0.85
		+ (100.0 - float(needs["contemplate"])) * 0.85
		+ (100.0 - float(needs["material"])) * 0.70
	) / 7.50

	if now_min < float(c["cooked_bonus_until"]):
		sat_sum += 6.5
	if float(c["clothes_wear"]) > 0.85:
		sat_sum -= 5.0
	if float(c["tool_wear"]) > 0.85:
		sat_sum -= 4.0

	var worst_vital: float = maxf(float(needs["eat"]), maxf(float(needs["drink"]), float(needs["sleep"])))
	if worst_vital > 82.0:
		sat_sum = minf(sat_sum, 100.0 - (worst_vital - 45.0))

	var hap: float = clampf(sat_sum, 5.0, 100.0)
	c["happiness"] = hap
	if hap >= 76.0:
		c["mood"] = "thriving"
		c["eff"] = 1.12
	elif hap >= 56.0:
		c["mood"] = "content"
		c["eff"] = 1.00
	elif hap >= 36.0:
		c["mood"] = "strained"
		c["eff"] = 0.82
	else:
		c["mood"] = "miserable"
		c["eff"] = 0.58
	var base_disp: float = float(c.get("disposition_base", 50.0))
	c["disposition"] = clampf(base_disp + (hap - 65.0) * 0.35 + (float(c["loyalty"]) - 0.80) * 25.0, -100.0, 100.0)


const HAUL_STORES: Array[String] = [
	"sw_mesa_cliff_vault", "sw_customs_warehouse", "sw_town_granary", "sw_caravanserai", "sw_east_granary",
	"sw_mesa_optics_cellar", "sw_mesa_almanac_depository", "sw_mesa_provisions_cellar",
]
const MESS_FOODS: Array[String] = ["rice", "flatbread", "frostoat", "snowpotato"]
const NEAR_STORE_M := 10.0         # a store this near a shop's door is drawn on as the shop's own back room
const SHOP_FOOD_TARGET := 12.0     # units a shop keeps of a food it sells (a non-food: SHOP_GOOD_TARGET)
const SHOP_GOOD_TARGET := 4.0
const MESS_FOOD_DAYS := 2.0        # a mess keeps its residents' food for this many days
const DEPOT_EXPORT_TARGET := 16.0  # units of each good a trading caravan buys that are brought to its depot


## A place's wants: what its workshop's recipe, its counter or its mess lacks, set out once an hour as haul jobs. Carts
## take them (`_take_haul_job`) and porters the ones up on the mesa (`_choose_porter_work_task`); nothing moves here.
## (Before, this moved the goods from the warehouses into the places at once, carried by no one, up to 396 m.)
func _restock_workshops_and_stalls_conservatively() -> void:
	_plan_hauls()


## (a want's `kg` is in the good's units here, as Skywatch's stocks are: a sack, a crate)
func _plan_hauls() -> void:
	(haul_book["wants"] as Dictionary).clear()
	for pid: String in place_ids:
		var p: Dictionary = places[pid] as Dictionary
		var stk: Dictionary = p["stock"] as Dictionary
		if not bool(p["store"]):
			var rec: Dictionary = p["recipe"] as Dictionary
			if rec.has("in"):
				for ig_v: Variant in (rec["in"] as Dictionary).keys():
					var ig: String = str(ig_v)
					var cur_i: float = float(stk.get(ig, 0.0))
					if cur_i < 4.5:
						KTownCarry.want_most(haul_book, pid, ig, minf(5.0 - cur_i, get_place_remaining_units_for_good(pid, ig)))
			for sg_v: Variant in (p.get("shop", []) as Array):
				var sg: String = str(sg_v)
				var made_here: bool = rec.has("out") and (rec["out"] as Dictionary).has(sg)
				if made_here:
					continue
				var tgt: float = SHOP_FOOD_TARGET if FOOD_GOODS.has(sg) else SHOP_GOOD_TARGET
				var cur_s: float = float(stk.get(sg, 0.0))
				if cur_s < tgt * 0.5:
					KTownCarry.want_most(haul_book, pid, sg, minf(tgt - cur_s, get_place_remaining_units_for_good(pid, sg)))
		if bool(p.get("mess", false)):
			var n_res: float = float((p["residents"] as Array).size())
			if n_res > 0.0:
				for mf: String in MESS_FOODS:
					var tgt_u: float = n_res * FOOD_KG_PER_DAY * MESS_FOOD_DAYS / float(MESS_FOODS.size()) / SkywatchItemCatalogScript.get_item_unit_kg(mf)
					var cur_m: float = float(stk.get(mf, 0.0))
					if cur_m < tgt_u * 0.6:
						KTownCarry.want_most(haul_book, pid, mf, minf(tgt_u - cur_m, get_place_remaining_units_for_good(pid, mf)))
	# a caravan in town: what it buys is brought to its depot, and what it landed at a depot that is no store goes on
	for cv: Dictionary in caravans:
		var dep: String = str(cv["depot_id"])
		if not places.has(dep):
			continue
		var dstk: Dictionary = (places[dep] as Dictionary)["stock"] as Dictionary
		if str(cv["state"]) in ["inbound", "trading"]:
			for eg: String in _caravan_export_goods(str(cv["convoy_kind"])):
				var cur_e: float = float(dstk.get(eg, 0.0))
				if cur_e < DEPOT_EXPORT_TARGET * 0.6:
					KTownCarry.want_most(haul_book, dep, eg, minf(DEPOT_EXPORT_TARGET - cur_e, get_place_remaining_units_for_good(dep, eg)))
		if not bool((places[dep] as Dictionary)["store"]):
			var dp: Dictionary = places[dep] as Dictionary
			for g_v: Variant in dstk.keys():
				var g: String = str(g_v)
				if float(dstk[g]) < 1.0 or (dp.get("shop", []) as Array).has(g) or ((dp["recipe"] as Dictionary).get("in", {}) as Dictionary).has(g):
					continue
				var home_st: String = _home_store_for(g)
				if home_st != "":
					KTownCarry.want_most(haul_book, home_st, g, float(dstk[g]), dep)
	# a hall up on the mesa is reached by porters from the dock: what it wants and the dock lacks, carts bring to the dock
	var dock_stk0: Dictionary = (places[DOCK] as Dictionary)["stock"] as Dictionary
	for w_v0: Variant in KTownCarry.wants(haul_book):
		var w0: Dictionary = w_v0 as Dictionary
		var d0: String = str(w0["to"])
		if d0 == DOCK or _cart_reaches(d0):
			continue
		var g0: String = str(w0["g"])
		var short0: float = float(w0["kg"]) + 2.0 - float(dock_stk0.get(g0, 0.0))
		if short0 >= 0.5:
			KTownCarry.want_most(haul_book, DOCK, g0, minf(short0, get_place_remaining_units_for_good(DOCK, g0)))
	# less what is already on its way there (the carts', the porters' and the teams' loads)
	for ct: Dictionary in carts:
		var st_c: String = str(ct["state"])
		if st_c in ["to_pickup", "to_dropoff", "unloading"]:
			KTownCarry.less(haul_book, "%s|%s" % [str(ct["dst_id"]), str(ct["good"])], _cart_brings(ct))
	for c: Dictionary in citizens:
		var pg: String = str(c.get("porter_cargo_good", ""))
		if pg != "":
			KTownCarry.less(haul_book, "%s|%s" % [str(c.get("porter_dst_id", "")), pg], float(c.get("porter_cargo_qty", 0.0)))
	KTownCarry.prune(haul_book)


## what a cart brings to where it is bound: its load, or what it is on its way to fetch
static func _cart_brings(ct: Dictionary) -> float:
	return float(ct.get("claim_q", 0.0)) if str(ct["state"]) == "to_pickup" else float(ct["qty"])


## a place's room for a good once what other carts than this one are bringing there is put away
func _cart_room_for(pid: String, good_id: String, ct: Dictionary) -> float:
	var r: float = get_place_remaining_units_for_good(pid, good_id)
	for o: Dictionary in carts:
		if str(o["dst_id"]) == pid and str(o["state"]) in ["to_pickup", "to_dropoff", "unloading"] and not is_same(o, ct):
			if str(o["good"]) == good_id:
				r -= _cart_brings(o)
			elif r > 0.0 and _has_hold(pid, "stock"):
				r -= _shelf_for_another(pid, str(o["good"]), _cart_brings(o), good_id)
	return r


## the room for a good on the empty shelves that a load of another good will take. (A stall keeps rice or potatoes on the same shelf: each was sent for
## as if the other were not coming, and the second to come was turned away.)
func _shelf_for_another(pid: String, other: String, qty: float, good_id: String) -> float:
	var fill: Array = _place_hold(pid, "stock")["fill"]
	var secs: Array = ((places[pid] as Dictionary)["sections"] as Dictionary)["stock"]
	var left: float = qty
	var lost: float = 0.0
	for i: int in range(secs.size()):
		if str(fill[i][0]) == other:
			left -= _sec_cap_units(secs[i], other) - float(fill[i][1])
	for i: int in range(secs.size()):
		if left > 0.01 and str(fill[i][0]) == "" and (secs[i]["accepts"] as Array).has(other):
			left -= _sec_cap_units(secs[i], other)
			if (secs[i]["accepts"] as Array).has(good_id):
				lost += _sec_cap_units(secs[i], good_id)
	return lost


## what of a good lies at a place and no other cart than this one is on its way to fetch. (All the idle carts were sent for the same load: two in three
## came for nothing.)
func _haul_unclaimed(pid: String, good_id: String, ct: Dictionary) -> float:
	var q: float = float(((places[pid] as Dictionary)["stock"] as Dictionary).get(good_id, 0.0))
	for o: Dictionary in carts:
		if str(o["src_id"]) == pid and str(o["good"]) == good_id and str(o["state"]) == "to_pickup" and not is_same(o, ct):
			q -= float(o.get("claim_q", 0.0))
	return q


## what a cart may be sent to a place for: of what nobody else is coming for, all but what is gathered there for somebody: for a caravan in town that
## buys it at this depot, or for the porters, who carry it up from the dock to the mesa's halls. (Carts took it away again as fast as others brought it:
## the town's almanacs went to and fro between the dock and the caravanserai the whole day.) The dock keeps
## what its own caravan buys on two visits: with one visit's kept, the few units over it went off to the caravanserai, and more were fetched back
## an hour later
func _haul_avail(pid: String, good_id: String, ct: Dictionary) -> float:
	var q: float = _haul_unclaimed(pid, good_id, ct)
	for cv: Dictionary in caravans:
		if q > 0.0 and str(cv["depot_id"]) == pid and (pid == DOCK or str(cv["state"]) in ["inbound", "trading"]) and _caravan_export_goods(str(cv["convoy_kind"])).has(good_id):
			q -= DEPOT_EXPORT_TARGET * (2.0 if pid == DOCK else 1.0)
			break
	if q > 0.0 and pid == DOCK:
		for w: Dictionary in KTownCarry.wants(haul_book):
			if str(w["g"]) == good_id and str(w["to"]) != DOCK and not _cart_reaches(str(w["to"])):
				q -= KTownCarry.asked(w)
	return q


## the store a good is kept in (where a depot that is no store sends what was landed at it)
func _home_store_for(good_id: String) -> String:
	if FOOD_GOODS.has(good_id):
		return "sw_town_granary"
	for st: String in ["sw_customs_warehouse", "sw_caravanserai", "sw_mesa_cliff_vault"]:
		if get_place_remaining_units_for_good(st, good_id) >= 1.0:
			return st
	return ""


## a cart drives to a place only if its door is near a road (the mesa's halls are a porter's to reach, from the dock)
func _cart_reaches(pid: String) -> bool:
	if _cart_reach_cache.has(pid):
		return bool(_cart_reach_cache[pid])
	var ok: bool = false
	if places.has(pid):
		var door: Vector3 = (places[pid] as Dictionary)["door"] as Vector3
		var rn: String = _nearest_nav_node(door, true)
		ok = rn != "" and door.distance_to((nav_nodes[rn] as Dictionary)["pos"] as Vector3) <= 40.0
	_cart_reach_cache[pid] = ok
	return ok


## where a cart fills a want from: a store, or the works that make the good, nearest the place that wants it
func _haul_source(w: Dictionary, ct: Dictionary) -> String:
	var g: String = str(w["g"])
	var dst: String = str(w["to"])
	if str(w.get("from", "")) != "":
		return str(w["from"])
	if not _haul_from.has(g):
		var from: Array[String] = []
		for id: String in place_ids:
			var pl: Dictionary = places[id] as Dictionary
			var is_src: bool = bool(pl["store"]) or (((pl["recipe"] as Dictionary).get("out", {}) as Dictionary).has(g))
			# what is at the mesa dock is there for the porters to carry up; carts take only its exports away
			if is_src and _cart_reaches(id) and (id != DOCK or g in ["almanacs", "brass_optics"]):
				from.append(id)
		_haul_from[g] = from
	var dpos: Vector3 = (places[dst] as Dictionary)["door"] as Vector3
	var best: String = ""
	var best_d: float = 1e12
	for pid: String in _haul_from[g]:
		var p: Dictionary = places[pid] as Dictionary
		if pid == dst or float((p["stock"] as Dictionary).get(g, 0.0)) < 1.0 or _haul_avail(pid, g, ct) < 1.0:
			continue
		var d: float = dpos.distance_to(p["door"] as Vector3)
		if d < best_d:
			best_d = d
			best = pid
	return best


## an idle cart takes the first want on the book it can carry (its carrier record: KTownCarry.can_take): from where to
## where, and how much, taken up on the want (false: none). A want with under half a unit left asked goes off the book
func _take_haul_job(ct: Dictionary) -> Dictionary:
	var cr: Dictionary = _cart_carrier(ct)
	for w_v: Variant in KTownCarry.wants(haul_book):
		var w: Dictionary = w_v as Dictionary
		if not KTownCarry.can_take(cr, w):
			continue
		var dst: String = str(w["to"])
		if not _cart_reaches(dst):
			continue
		var src: String = _haul_source(w, ct)
		if src == "" or src == dst or not _cart_reaches(src):
			continue
		var q: float = minf(minf(KTownCarry.asked(w), _cart_load_max(ct, str(w["g"]))),
			minf(_haul_avail(src, str(w["g"]), ct), _cart_room_for(dst, str(w["g"]), ct)))
		if q < 0.5 or not _yard_open(ct, src, dst):
			continue
		KTownCarry.take_up(w, q)
		if KTownCarry.asked(w) < 0.5:
			KTownCarry.drop(haul_book, w)
		return {"src": src, "dst": dst, "good": str(w["g"]), "qty": q}
	return {}


## a cart as a carrier on the order book (KTownCarry.carrier "cart": its bed's kg and m3; a hand cart's box), made once
func _cart_carrier(ct: Dictionary) -> Dictionary:
	if not ct.has("book_carrier"):
		ct["book_carrier"] = KTownCarry.carrier("cart", "cart:%d" % carts.find(ct),
			{"cap_kg": float(ct.get("cap_kg", CART_CAP_KG)), "cap_m3": float(ct.get("cap_m3", CART_CAP_M3))})
	return ct["book_carrier"] as Dictionary


## the goods a caravan of this kind buys in the town
func _caravan_export_goods(kind: String) -> Array:
	match kind:
		"royal_subsidy":
			return ["almanacs"]
		"precision_guild":
			return ["brass_optics", "qiviut_wool", "ancient_salvage", "poultice"]
		"north_frontier":
			return ["flatbread", "spiced_chai", "cloth"]
		"izani_caravan":
			return ["almanacs", "amber"]
	return ["brass_optics", "almanacs"]


## the work skill a place's recipe practises (WORK_TRADE by its first good made), or ""
func trade_of(pid: String) -> String:
	var p: Dictionary = places.get(pid, {}) as Dictionary
	if p.has("trade"):
		return str(p["trade"])
	var t := ""
	var outs: Dictionary = ((p.get("recipe", {}) as Dictionary).get("out", {}) as Dictionary)
	for g: Variant in outs:
		t = str(WORK_TRADE.get(g, ""))
		break
	if t == "smithing" and outs.has("brass_optics") and not ((p.get("recipe", {}) as Dictionary).get("in", {}) as Dictionary).has("bronze_ingots"):
		t = "crafting"   # (lenses ground and set without bronze cast: an optician's craft, not a smith's)
	if not p.is_empty():
		p["trade"] = t
	return t


## a citizen's work skill (KProgress.WORK_SKILLS): what his years at his trade gave him the first time it is read (20 to
## 70 from his seed: no one is hired green), WORK_DEFAULT at any other
func work_skill(c: Dictionary, k: String) -> float:
	var ws: Dictionary = c.get("work_sk", {}) as Dictionary
	if not c.has("work_sk"):
		c["work_sk"] = ws
	if not ws.has(k):
		var mine := trade_of(str(c.get("work_id", ""))) == k
		ws[k] = 20.0 + float(posmod(int(c.get("seed", 0)) * 7919 + k.hash(), 51)) if mine else KProgress.WORK_DEFAULT
	return float(ws[k])


## his pace at work skill k (WORK_PACE_0 + WORK_PACE_K x skill / 100)
func work_pace(c: Dictionary, k: String) -> float:
	return WORK_PACE_0 + WORK_PACE_K * work_skill(c, k) / 100.0


## hours worked at work skill k: the gain by KProgress.work_use's rule, at an NPC's pace (NPC_WORK_GAIN) (-> points)
func work_use(c: Dictionary, k: String, hrs: float) -> float:
	var cur := work_skill(c, k)
	if cur >= 100.0 or hrs <= 0.0:
		return 0.0
	var g := KCombatStats.skill_gain(cur, KCombatStats.use_per_s() * hrs * 3600.0 * NPC_WORK_GAIN, cur)
	(c["work_sk"] as Dictionary)[k] = minf(100.0, cur + g)
	metrics["work_skill_gain"] = float(metrics.get("work_skill_gain", 0.0)) + g
	return g


const SW_WORK_KEYS := {"act": "act", "place": "place_id", "t1": "travel_end_min"}


func _work_weight(c: Dictionary) -> float:
	var tr := trade_of(str(c["place_id"]))
	return float(c["eff"]) * (work_pace(c, tr) if tr != "" else 1.0)


func _tick_hourly_production(hrs: float) -> void:
	# the hands at their posts, each weighed by its efficiency x its trade's pace by skill (step 7c: the shared count)
	var place_eff_sum: Dictionary = KTownWork.present_weighted(citizens, sim_minute, "WORK", SW_WORK_KEYS, _work_weight)
	for ci: int in range(citizens.size()):
		var c: Dictionary = citizens[ci]
		if str(c["act"]) == "WORK":
			c["worked_h"] = float(c.get("worked_h", 0.0)) + hrs   # the hours on the job, its walks and hauls with them: the wage's
		if str(c["act"]) == "WORK" and sim_minute >= float(c["travel_end_min"]):
			var tr := trade_of(str(c["place_id"]))
			if tr != "":
				work_use(c, tr, hrs)
			c["tool_wear"] = clampf(float(c["tool_wear"]) + 0.012 * hrs, 0.0, 1.0)

	for pid: String in place_ids:
		var p: Dictionary = places[pid] as Dictionary
		var rec: Dictionary = p["recipe"] as Dictionary
		if rec.is_empty():
			continue
		var eff_workers: float = float(place_eff_sum.get(pid, 0.0))
		if eff_workers <= 0.01:
			continue
		var stk: Dictionary = p["stock"] as Dictionary
		var in_map: Dictionary = rec.get("in", {}) as Dictionary
		var out_map: Dictionary = rec.get("out", {}) as Dictionary
		var scale_f: float = eff_workers * hrs * float(rec.get("per_hr", 1.0))

		# 1. Clamp by available recipe inputs (`0` conjured crafts when `lens_blanks`, `precision_parts`, `palm_paper`, `cotton_bale`, etc. run out!)
		scale_f = KTownWork.inputs_limit(in_map, stk, scale_f, [], ledger["short"], 1e-4, true)

		# 2. Clamp by physical building storage headroom (`m³` & `kg` budget!)
		for og_v0: Variant in out_map.keys():
			var og0: String = str(og_v0)
			var want_out: float = float(out_map[og0]) * scale_f
			if want_out > 1e-4:
				var room_o: float = get_place_remaining_units_for_good(pid, og0)
				if room_o < want_out:
					scale_f *= (room_o / want_out)

		if scale_f <= 0.005:
			continue

		for ig_v2: Variant in in_map.keys():
			var ig2: String = str(ig_v2)
			var used: float = float(in_map[ig2]) * scale_f
			_book_consume_dict(stk, ig2, used)

		for og_v: Variant in out_map.keys():
			var og: String = str(og_v)
			var made: float = float(out_map[og]) * scale_f
			_book_make(pid, og, made)


func _sync_rentable_beds_occupancy(hr_now: float) -> void:
	var occ_sky: Dictionary = detect_special_astrological_occasion(_current_sky_day, hr_now, _current_sky_state)
	var pilg_cnt: int = 36 if not occ_sky.is_empty() else 8
	metrics["active_pilgrims"] = pilg_cnt
	var night_factor: float = 0.92 if (hr_now >= 20.5 or hr_now < 6.8) else 0.38
	var caravan_guests: int = 0
	for cv_g: Dictionary in caravans:
		if bool(cv_g.get("visible", false)) and str(cv_g.get("state", "")) == "trading":
			caravan_guests += 3
	var rem_guests: int = int(roundf(float(pilg_cnt) * night_factor)) + caravan_guests
	var lodge_order: Array[String] = [
		"sw_pilgrim_inn", "sw_caravanserai", "sw_north_teamster_serai", "sw_south_wayfarer_inn",
		"sw_chai_tavern", "sw_rivet_yak_tavern", "sw_visitor_residence",
		"sw_hillside_porter_lodge", "sw_east_scribe_terrace", "sw_nw_cedar_camp",
	]
	var phil_sleeping_tavern: bool = citizens.size() > 0 and str(citizens[0]["act"]) == "SLEEP" and str(citizens[0]["place_id"]) == "sw_chai_tavern"
	var tot_rent: int = 0
	var tot_occ: int = 0
	for pid_l: String in place_ids:
		var pl_l: Dictionary = places[pid_l] as Dictionary
		pl_l["rent_occ"] = 0
		tot_rent += int(pl_l.get("rent_beds", 0))
	if phil_sleeping_tavern and places.has("sw_chai_tavern"):
		(places["sw_chai_tavern"] as Dictionary)["rent_occ"] = 1
		tot_occ += 1
	for lid: String in lodge_order:
		if not places.has(lid) or rem_guests <= 0:
			continue
		var pl_h: Dictionary = places[lid] as Dictionary
		var cap_r: int = int(pl_h.get("rent_beds", 0)) - int(pl_h.get("rent_occ", 0))
		if cap_r <= 0:
			continue
		var take_r: int = mini(cap_r, maxi(1, int(ceil(float(rem_guests) * 0.55))))
		pl_h["rent_occ"] = int(pl_h.get("rent_occ", 0)) + take_r
		rem_guests -= take_r
		tot_occ += take_r
	metrics["rentable_beds_total"] = tot_rent
	metrics["rentable_beds_occupied"] = tot_occ


func get_rentable_beds_summary() -> Dictionary:
	var by_place: Dictionary = {}
	var tot_b: int = 0
	var occ_b: int = 0
	var inns_n: int = 0
	var taverns_n: int = 0
	for pid_r: String in place_ids:
		var pr: Dictionary = places[pid_r] as Dictionary
		var rb: int = int(pr.get("rent_beds", 0))
		if rb <= 0:
			continue
		var ro: int = int(pr.get("rent_occ", 0))
		tot_b += rb
		occ_b += ro
		var k_r: String = str(pr["kind"])
		if k_r in ["inn", "caravanserai"]:
			inns_n += 1
		elif k_r == "tavern":
			taverns_n += 1
		by_place[pid_r] = {"rent_beds": rb, "rent_occ": ro, "rate": float(pr.get("rent_rate_talents", 0.20)), "kind": k_r}
	return {
		"total_rent_beds": tot_b,
		"occupied_rent_beds": occ_b,
		"inns_with_rent_beds": inns_n,
		"taverns_with_rent_beds": taverns_n,
		"camp_rent_beds": int((places.get("sw_nw_cedar_camp", {}) as Dictionary).get("rent_beds", 0)),
		"by_place": by_place,
	}


func _tick_hourly_pilgrims(hrs: float) -> void:
	# Astrological Pilgrim Cohort (`PLAN-PILGRIMS.md` twin): surges on special Almanac dates, renting beds at inns/taverns & buying Almanacs!
	var hr_now: float = fposmod(sim_minute / 60.0, 24.0)
	_sync_rentable_beds_occupancy(hr_now)
	var pilg_cnt: int = int(metrics.get("active_pilgrims", 8))
	if not imports_enabled:
		return
	var rent_rev: float = 0.0
	if hr_now >= 20.0 or hr_now < 6.0:
		for pid_rb: String in [
			"sw_pilgrim_inn", "sw_caravanserai", "sw_north_teamster_serai", "sw_south_wayfarer_inn",
			"sw_chai_tavern", "sw_rivet_yak_tavern", "sw_visitor_residence",
			"sw_hillside_porter_lodge", "sw_east_scribe_terrace", "sw_nw_cedar_camp",
		]:
			if places.has(pid_rb):
				var prb: Dictionary = places[pid_rb] as Dictionary
				rent_rev += float(prb.get("rent_occ", 0)) * float(prb.get("rent_rate_talents", 0.20)) * (hrs / 10.0)
	if hr_now < 7.0 or hr_now > 22.5:
		if rent_rev > 0.01:
			_book_money_in("market_talents", rent_rev, "pilgrim_revenue")
		return
	var pilg_scale: float = (float(pilg_cnt) / 36.0) * hrs
	# the pilgrims are served by those keeping the house: with no one at work in it nothing is eaten or sold there (the
	# audit's I3: the inn's flatbread and the serai's almanacs went with nobody there)
	var ate_f: float = _draw_good_from_place_or_warehouses("sw_pilgrim_inn", "flatbread", 0.35 * pilg_scale, true) if _staffed("sw_pilgrim_inn") else 0.0
	var ate_c: float = _draw_good_from_place_or_warehouses("sw_chai_tavern", "spiced_chai", 0.40 * pilg_scale, true) if _staffed("sw_chai_tavern") else 0.0
	var souv_from: Array = []
	for sp_a: String in ["sw_caravanserai", "sw_mesa_almanac_depository"]:
		if _staffed(sp_a):
			souv_from.append(sp_a)
	var souv_a: float = _book_export_from_stores(souv_from, "almanacs", 0.18 * pilg_scale, 6.0)
	var spend_t: float = ate_f * 2.2 + ate_c * 2.6 + souv_a * 14.0 + rent_rev
	if spend_t > 0.01:
		_book_money_in("market_talents", spend_t, "pilgrim_revenue")


## someone at work in a place now (arrived, not on the way)
func _staffed(pid: String) -> bool:
	for c: Dictionary in citizens:
		if str(c["act"]) == "WORK" and str(c["place_id"]) == pid and sim_minute >= float(c.get("travel_end_min", 0.0)):
			return true
	return false


## the ledger's running totals as the day books read them
func _ledger_totals() -> Dictionary:
	return {"made": ledger["made"], "used": ledger["consumed"], "short": ledger["short"], "exported": ledger["exported"],
		"imported": ledger["imported"], "spoiled": ledger["spoiled"]}


## what the town holds of a good in its stores and on its carriers toward them: its supply line (not the households'
## larders, the porters' and shoppers' bags, or what the player carries)
func _supply_line() -> Dictionary:
	var pos: Dictionary = {}
	for pid: String in place_ids:
		var stk: Dictionary = (places[pid] as Dictionary)["stock"] as Dictionary
		for g_v: Variant in stk:
			pos[g_v] = float(pos.get(g_v, 0.0)) + float(stk[g_v])
	for ct: Dictionary in carts:
		var cg: String = str(ct.get("good", ""))
		if cg != "":
			pos[cg] = float(pos.get(cg, 0.0)) + float(ct.get("qty", 0.0))
	for c: Dictionary in citizens:
		var pg: String = str(c.get("porter_cargo_good", ""))
		if pg != "":
			pos[pg] = float(pos.get(pg, 0.0)) + float(c.get("porter_cargo_qty", 0.0))
	return pos


## each hour: every workshop's rate, as the governor sets it from the day books and the supply line
func _govern_hour() -> void:
	var recipes: Dictionary = {}
	var ins: Dictionary = {}
	var n_in: Dictionary = {}
	for pid: String in place_ids:
		var rec: Dictionary = (places[pid] as Dictionary)["recipe"] as Dictionary
		var outs: Dictionary = rec.get("out", {}) as Dictionary
		if outs.is_empty():
			continue
		recipes[pid] = {"out": outs.keys()}
		var o_sum: float = 0.0
		for og: Variant in outs:
			o_sum += float(outs[og])
		var in_m: Dictionary = rec.get("in", {}) as Dictionary
		for og2: Variant in outs:
			if not ins.has(og2):
				ins[og2] = {}
			n_in[og2] = int(n_in.get(og2, 0)) + 1
			for ig: Variant in in_m:
				(ins[og2] as Dictionary)[ig] = float((ins[og2] as Dictionary).get(ig, 0.0)) + float(in_m[ig]) / maxf(o_sum, 1e-6)
	for og3: Variant in ins:
		for ig2: Variant in ins[og3]:
			ins[og3][ig2] = float(ins[og3][ig2]) / float(n_in[og3])
	var pos: Dictionary = _supply_line()
	var k: Dictionary = governor.look(sim_minute, books, recipes, ins, func(g: Variant) -> float: return float(pos.get(g, 0.0)))
	for pid2: Variant in k:
		var rec2: Dictionary = (places[pid2] as Dictionary)["recipe"] as Dictionary
		if not rec2.has("per_hr_full"):
			rec2["per_hr_full"] = float(rec2.get("per_hr", 1.0))
		rec2["per_hr"] = float(rec2["per_hr_full"]) * float(k[pid2])


## at midnight: the perishables rot in the town's stores, booked as spoiled
func _spoil_night() -> void:
	var stores: Array = []
	for pid: String in place_ids:
		stores.append((places[pid] as Dictionary)["stock"])
	var rot: Dictionary = KTownSpoil.night(stores, SPOIL, {"whole": false})
	for g_v: Variant in rot:
		(ledger["spoiled"] as Dictionary)[g_v] = float((ledger["spoiled"] as Dictionary).get(g_v, 0.0)) + float(rot[g_v])
		metrics["goods_spoiled"] = float(metrics.get("goods_spoiled", 0.0)) + float(rot[g_v])


## what a unit of each good costs to make here: the labour (a worker-hour's wage over what the hour makes) and the
## inputs at their own cost; a good not made here at its list price (krator/sim/town/ktown_money.gd)
func get_cost_prices() -> Dictionary:
	var recipes: Dictionary = {}
	for pid: String in place_ids:
		var rec: Dictionary = (places[pid] as Dictionary)["recipe"] as Dictionary
		if not (rec.get("out", {}) as Dictionary).is_empty():
			recipes[pid] = {"out": rec["out"], "in": rec.get("in", {})}
	return KTownMoney.cost_prices(recipes, WAGE_T / WORK_DAY_H, func(g: Variant) -> float: return float((SkywatchItemCatalogScript.ITEM_SPECS.get(g, {}) as Dictionary).get("price_t", 1.0)))


## Jimjam's books (made the first time they are asked for)
func _jimjam():
	if jimjam == null:
		var spec: Dictionary = JIMJAM.duplicate(true)
		var gd: Dictionary = {}
		for g: String in ALL_GOODS:
			gd[g] = {"kg": SkywatchItemCatalogScript.get_item_unit_kg(g), "m3": SkywatchItemCatalogScript.get_item_unit_m3(g)}
		spec["goods"] = gd
		jimjam = KTownAbstract.new(spec)
	return jimjam


func get_jimjam_report() -> Dictionary:
	return _jimjam().report()


## the governor's last look: {good: {use, pos, cap, mult, target}}
func get_governed() -> Dictionary:
	return governor.view


func _tick_daily_wear_payroll_and_loyalty() -> void:
	# a day's close at every till: of the takings over its float, a quarter to the Crown's purse in excise, a share to
	# its keeper's household, and the rest to the bazaar's merchant houses for the goods, changed into their Talents
	# (which brings the rupees back to the changers, who change them out again for the Crown's wages); then the Raja's
	# excise on the merchant houses (a quarter, to 120 Talents a day), and the Crown's wages. Money moves; none is made
	for pid_x: String in places:
		var till_x: String = "till:" + pid_x
		if kmoney.call("has", till_x):
			var over: int = int(kmoney.call("balance", till_x)) - _mr(TILL_FLOAT_T)
			if over > 0:
				kmoney.call("pay", till_x, "crown:skywatch", int(over * TILL_EXCISE), "till excise")
				var ki_x: int = int((places[pid_x] as Dictionary).get("keeper", -1))
				if ki_x >= 0:
					kmoney.call("pay", till_x, "cit:%d" % ki_x, int(over * TILL_KEEPER), "the keeper's share")
				var whole_x: int = int(over * (1.0 - TILL_EXCISE - TILL_KEEPER))
				if whole_x > 0 and int(kmoney.call("exchange", till_x, "guild:bazaar", whole_x, "the goods, to the merchant houses")) == 0:
					kmoney.call("pay", till_x, "crown:skywatch", whole_x, "the goods, to the Crown's factor")
	kmoney.call("pay", "guild:bazaar", "treasury:skywatch", mini(int(int(kmoney.call("balance", "guild:bazaar")) * 0.25), _mt(120.0)), "bazaar excise")
	# a wage for the hours each worked since the last (a day off, or a day in the cells, earns nothing)
	var wage_hr: float = WAGE_T / WORK_DAY_H
	var due_all: int = 0
	for c_w: Dictionary in citizens:
		if not bool(c_w["dependant"]):
			c_w["wage_due"] = _mr(KTownMoney.wage(minf(float(c_w.get("worked_h", 0.0)), WORK_DAY_H * 1.5), wage_hr))
			c_w["worked_h"] = 0.0
			due_all += int(c_w["wage_due"])
	_crown_rupees_for(due_all)

	var due_n: int = 0
	var unpaid_n: int = 0
	for ci: int in range(citizens.size()):
		var c: Dictionary = citizens[ci]
		c["clothes_wear"] = clampf(float(c["clothes_wear"]) + 0.06, 0.0, 1.0)
		var hap: float = float(c["happiness"])
		c["loyalty"] = clampf(float(c["loyalty"]) + (0.02 if hap >= 65.0 else (-0.03 if hap < 40.0 else 0.0)), 0.1, 1.0)
		if not bool(c["dependant"]) and int(c.get("wage_due", 0)) > 0:
			due_n += 1
			if int(kmoney.call("pay", "crown:skywatch", "cit:%d" % ci, int(c["wage_due"]), "wages", true)) == 0:
				unpaid_n += 1
	metrics["wages_unpaid_share"] = float(unpaid_n) / float(maxi(1, due_n))


static func _cart_max_units_for_good(good_id: String, cap_m3: float, cap_kg: float) -> float:
	var u_m3: float = maxf(1e-5, SkywatchItemCatalogScript.get_item_unit_m3(good_id))
	var u_kg: float = maxf(0.05, SkywatchItemCatalogScript.get_item_unit_kg(good_id))
	return floorf(minf(cap_m3 / u_m3, cap_kg / u_kg))


static func cargo_bed_opts(hand: bool, wagon: bool) -> Dictionary:
	return (WAGON_BED if wagon else (HANDCART_BED if hand else CART_BED)).duplicate()


## the most units of a good a vehicle takes: its volume and mass limits, and no more than its drawn bed holds of the
## good's real parcels (a load the bed cannot show is a load the vehicle cannot carry)
func _load_max_units(good_id: String, cap_m3: float, cap_kg: float, bed_opts: Dictionary, beds: int = 1) -> float:
	var by_cap: float = _cart_max_units_for_good(good_id, cap_m3, cap_kg)
	if item_catalog == null or good_id == "":
		return by_cap
	var u_kg: float = maxf(0.05, SkywatchItemCatalogScript.get_item_unit_kg(good_id))
	var bed_kg: float = float(item_catalog.call("cargo_bed_kg", good_id, bed_opts["bed"], 1, float(bed_opts["height"]))) * float(beds)
	return minf(by_cap, floorf(bed_kg / u_kg))


func _cart_load_max(ct: Dictionary, good_id: String) -> float:
	return _load_max_units(good_id, float(ct.get("cap_m3", CART_CAP_M3)), float(ct.get("cap_kg", CART_CAP_KG)), cargo_bed_opts(bool(ct.get("is_handcart", false)), false))


## the cart is drawn where its drive wants it (within KMover's slack), or has not been through the mover yet. (Waiting
## too for the drawn cart to reach the way's end, its bay, was tried on 2026-12-15: 29 fewer deliveries in two days and
## no fewer hand-overs out of place by the runner, which puts a place at one point and so cannot tell its bays apart)
func _cart_at_want(ct: Dictionary) -> bool:
	if not (ct.get("mv_at") is Vector3) or not (ct.get("mv_want") is Vector3):
		return true
	return (ct["mv_at"] as Vector3).distance_to(ct["mv_want"] as Vector3) <= 2.5


func _tick_carts_and_caravans(now_min: float) -> void:
	# 1. Economy Hauling Carts (`fields/workshops/mesa-basement-dock <-> warehouses <-> mills/bakeries/shops`, strictly mass & volume budgeted!)
	for ki: int in range(carts.size()):
		var ct: Dictionary = carts[ki]
		if now_min < float(ct["travel_end_min"]):
			continue
		var st_c: String = str(ct["state"])
		# a load is taken or handed only where the cart is drawn: a cart the headway pass held back, or still being
		# brought up by the mover, finishes its drive first (RECONCILE step 2a)
		if st_c in ["to_pickup", "to_dropoff"] and not _cart_at_want(ct):
			continue
		if st_c == "to_pickup":
			var sp: Dictionary = places[str(ct["src_id"])] as Dictionary
			var sstk: Dictionary = sp["stock"] as Dictionary
			var g_k: String = str(ct["good"])
			var max_u: float = _cart_load_max(ct, g_k)
			# what it was sent for, and more only if that is to spare there: not what others have gathered meanwhile for a caravan or the porters
			var there: float = maxf(_haul_avail(str(ct["src_id"]), g_k, ct), minf(float(ct.get("claim_q", 0.0)), _haul_unclaimed(str(ct["src_id"]), g_k, ct)))
			var take_q: float = minf(max_u, minf(there, _cart_room_for(str(ct["dst_id"]), g_k, ct)))
			if float(ct.get("want_q", 0.0)) > 0.0:
				take_q = minf(take_q, float(ct["want_q"]))
			ct["claim_q"] = 0.0
			if take_q >= 0.25:
				sstk[g_k] = float(sstk.get(g_k, 0.0)) - take_q
				ct["qty"] = take_q
				ct["loaded_at"] = str(ct["src_id"])
				ct["place_id"] = str(ct["src_id"])
				_route_cart(ct, str(ct["dst_id"]), now_min)
				ct["state"] = "to_dropoff"
			else:
				ct["qty"] = 0.0
				ct["good"] = ""
				ct["place_id"] = str(ct["src_id"])
				ct["state"] = "idle"
				ct["travel_end_min"] = now_min + 3.0
		elif st_c == "to_dropoff":
			if str(ct["dst_id"]) == DOCK and float(ct["qty"]) > 0.25:
				# at the porters' dock a cart stands while they carry its load in (its drover does it if no one comes)
				ct["state"] = "unloading"
				ct["place_id"] = DOCK
				ct["reserved"] = 0.0
				ct["unload_until"] = now_min + CART_UNLOAD_MIN
				ct["travel_end_min"] = now_min
			else:
				_cart_drop_all(ct, now_min)
		elif st_c == "unloading":
			if float(ct["qty"]) <= 0.01 or now_min >= float(ct.get("unload_until", 0.0)):
				_cart_drop_all(ct, now_min)
		elif st_c == "to_home":
			ct["place_id"] = _cart_wait_place(ct)
			ct["state"] = "idle"
			ct["travel_end_min"] = now_min + 2.0
		else:
			_dispatch_idle_cart(ct, now_min, false)

	# 2. Five External Trade & Royal Subsidy Caravans
	for vi: int in range(caravans.size()):
		var cv: Dictionary = caravans[vi]
		var vst: String = str(cv["state"])
		var ckind: String = str(cv["convoy_kind"])
		var port_id: String = str(cv["port_id"])
		var depot_id: String = str(cv["depot_id"])

		var day_n: int = int(floor(now_min / 1440.0))
		var hr_n: float = fposmod(now_min, 1440.0) / 60.0
		if vst == "away" and now_min >= float(cv["next_event_min"]):
			if not imports_enabled:
				cv["next_event_min"] = now_min + 30.0
				continue
			# it comes in of an afternoon: the royal caravan once a week, an independent one on the days it comes
			if hr_n < CARAVAN_ARRIVE_H[vi % CARAVAN_ARRIVE_H.size()] or hr_n >= 21.5 or int(cv.get("visit_day", -1)) == day_n:
				continue
			if not _caravan_comes_on(cv, vi, day_n):
				cv["visit_day"] = day_n
				continue
			cv["visit_day"] = day_n
			if ckind == "royal_subsidy":
				cv["next_visit_day"] = day_n + ROYAL_PERIOD_DAYS
				if not cv.has("mark_min"):
					_royal_mark(cv)
			cv["visible"] = true
			if ckind == "royal_subsidy":
				cv["good"] = "rice"
			elif ckind == "precision_guild":
				cv["good"] = "lens_blanks"
			elif ckind == "north_frontier":
				cv["good"] = "qiviut_wool"
			elif ckind == "izani_caravan":
				cv["good"] = "tea_leaves"
			else:
				cv["good"] = "birch_tar"
			_load_caravan_manifest(cv, vi)
			_route_caravan(cv, vi, true, now_min)
			cv["state"] = "inbound"
		elif vst == "inbound" and now_min >= float(cv["travel_end_min"]):
			# in: it stays the night and is off the next morning; its trade is done in parts through the stay
			var parts: int = CARAVAN_EXCHANGES[vi % CARAVAN_EXCHANGES.size()]
			cv["depart_min"] = float(day_n + 1) * 1440.0 + CARAVAN_DEPART_H[vi % CARAVAN_DEPART_H.size()] * 60.0
			cv["exch_every"] = maxf(20.0, (float(cv["depart_min"]) - 40.0 - now_min) / float(parts))
			cv["exch_left"] = parts - 1
			if imports_enabled:
				_execute_caravan_exchange(cv)
			cv["state"] = "trading"
			cv["moving"] = false
			cv["next_event_min"] = now_min + float(cv["exch_every"])
			metrics["caravan_trades"] = int(metrics["caravan_trades"]) + 1
			metrics["caravan_nights"] = int(metrics.get("caravan_nights", 0)) + 1
			_news_caravan_in(cv, now_min)
		elif vst == "trading" and now_min >= float(cv.get("depart_min", now_min)):
			if ckind == "royal_subsidy":
				cv["good"] = "almanacs"
			elif ckind == "precision_guild":
				cv["good"] = "brass_optics"
			elif ckind == "north_frontier":
				cv["good"] = "flatbread"
			elif ckind == "izani_caravan":
				cv["good"] = "cloth"
			else:
				cv["good"] = "almanacs"
			# the outbound load is what its trade put in its wagons (and any of its manifest the town had no room for)
			cv["qty"] = _cv_held(cv, str(cv["good"]))
			if ckind == "royal_subsidy":
				# it takes back the town's request: next week's caravan is loaded with it
				cv["request"] = _royal_request(cv)
				_royal_mark(cv)
			_route_caravan(cv, vi, false, now_min)
			cv["state"] = "outbound"
			_news_caravan_out(cv, now_min)
		elif vst == "trading" and int(cv.get("exch_left", 0)) > 0 and now_min >= float(cv["next_event_min"]):
			# another part of its trade
			if imports_enabled:
				_execute_caravan_exchange(cv)
			cv["exch_left"] = int(cv["exch_left"]) - 1
			cv["next_event_min"] = now_min + float(cv.get("exch_every", 60.0))
			_news_at_depot(cv, now_min)
			metrics["caravan_trades"] = int(metrics["caravan_trades"]) + 1
		elif vst == "outbound" and now_min >= float(cv["travel_end_min"]):
			cv["visible"] = false
			cv["moving"] = false
			cv["state"] = "away"
			cv["load"] = []
			cv["next_event_min"] = now_min

	_tick_visitors(now_min)


# ---------------------------------------------------------------------------------------------------------------------
# A caravan's people in town. While their caravan stays (its trade done in parts, its wagons parked), one keeps the
# wagons and the others go about: the shops by day, a tavern of an evening where they fall in with whoever is there, a
# bed at the serai by night, and back to the wagons before it is off in the morning. What they buy is the town's trade
# with the road (an export sale: the goods leave the shop's stock, the money comes into the market's).
# ---------------------------------------------------------------------------------------------------------------------

func _visitor(vi: int, k: int) -> Dictionary:
	if visitors.is_empty():
		for v_i: int in range(caravans.size()):
			for v_k: int in range(3):
				visitors.append({"vi": v_i, "k": v_k, "in_town": false, "task": "wagon", "until": 0.0, "place_id": "", "pos": Vector3.ZERO, "spot": Vector3.ZERO,
					"yaw": 0.0, "moving": false, "hidden": false, "acted": true, "path_pts": [], "path_snaps": [], "path_cum": PackedFloat32Array(),
					"path_total_m": 0.0, "t0": 0.0, "t1": 0.0, "visits": 0, "has_look": false, "look": Vector3.ZERO, "bought": ""})
	return visitors[vi * 3 + k]


func _tick_visitors(now_min: float) -> void:
	var hr: float = fposmod(now_min, 1440.0) / 60.0
	for vi: int in range(caravans.size()):
		var cv: Dictionary = caravans[vi]
		for k: int in range(3):
			var v: Dictionary = _visitor(vi, k)
			if str(cv["state"]) != "trading":
				v["in_town"] = false
				v["task"] = "wagon"
				v["hidden"] = false
				v["until"] = 0.0
				continue
			if k == 0:
				continue                         # one keeps the wagons
			if bool(v["in_town"]) and not bool(v["acted"]) and now_min >= float(v["t1"]):
				_visitor_arrived(v, now_min)
			if now_min < float(v["until"]):
				continue
			var depart: float = float(cv.get("depart_min", now_min + 120.0))
			var want: String = "shop"
			if now_min >= depart - 50.0:
				want = "wagon"
			elif hr >= 22.0 or hr < 5.4:
				want = "sleep"
			elif hr >= 18.0:
				want = "tavern"
			if want == "wagon" and not bool(v["in_town"]):
				v["until"] = now_min + 10.0
				continue
			_visitor_go(v, cv, want, now_min, hr, depart)


func _visitor_go(v: Dictionary, cv: Dictionary, want: String, now_min: float, hr: float, depart: float) -> void:
	var depot: String = str(cv["depot_id"])
	var from_pl: String = str(v["place_id"]) if bool(v["in_town"]) and places.has(str(v["place_id"])) else depot
	var from_pos: Vector3 = (v["pos"] as Vector3) if bool(v["in_town"]) else ((cv["pos"] as Vector3) + Vector3(1.9, 0.0, 1.5))
	var dst: String = depot
	var dwell: float = 0.0
	match want:
		"sleep":
			# a bed where the caravan lodges, else at the serai
			var dk: String = str((places[depot] as Dictionary).get("kind", ""))
			dst = depot if dk in ["inn", "caravanserai"] else "sw_caravanserai"
			var wake: float = floorf(now_min / 1440.0) * 1440.0 + 5.4 * 60.0
			if wake <= now_min:
				wake += 1440.0
			dwell = maxf(20.0, minf(wake, depart - 50.0) - now_min)
		"tavern":
			dst = _nearest_place_with_activity(from_pos, "SOCIALIZE", hr, true, -1)
			if dst == "":
				dst = _nearest_place_with_activity(from_pos, "EAT", hr, true, -1)
			dwell = 50.0
		"shop":
			var shops: Array = place_reg.by_act("BUY")
			var open: Array = []
			for sp_v: Variant in shops:
				if str(sp_v) != DOCK and not bool((places[str(sp_v)] as Dictionary).get("subterranean", false)):
					open.append(sp_v)
			if not open.is_empty():
				dst = str(open[(int(v["vi"]) * 7 + int(v["k"]) * 3 + int(v["visits"])) % open.size()])
			dwell = 16.0
	if dst == "" or not places.has(dst):
		dst = depot
	var dp: Dictionary = places[dst] as Dictionary
	var spots: Array = dp["spots"] as Array
	var spot: Vector3 = spots[(int(v["vi"]) + int(v["k"]) * 2 + int(v["visits"])) % spots.size()] if not spots.is_empty() else (dp["door"] as Vector3)
	if want == "wagon":
		spot = (cv["pos"] as Vector3) + Vector3(1.9 if int(v["k"]) % 2 == 0 else -1.9, 0.0, 1.5 - float(int(v["k"])) * 8.2)
		spot.y = _snap_vehicle_ground_y(spot)
	var pts: Array[Vector3] = [from_pos]
	var snaps: Array[bool] = [true]
	if from_pl != dst:
		for nid: String in find_nav_route(str((places[from_pl] as Dictionary)["nav_id"]), str(dp["nav_id"]), false):
			var nd: Dictionary = nav_nodes[nid] as Dictionary
			pts.append(nd["pos"] as Vector3)
			snaps.append(bool(nd["snap"]))
	pts.append(spot)
	snaps.append(not bool(dp.get("indoor", false)))
	var cum := PackedFloat32Array()
	cum.resize(pts.size())
	cum[0] = 0.0
	var tot: float = 0.0
	for i: int in range(1, pts.size()):
		tot += pts[i - 1].distance_to(pts[i])
		cum[i] = tot
	v["path_pts"] = pts
	v["path_snaps"] = snaps
	v["path_cum"] = cum
	v["path_total_m"] = tot
	v["t0"] = now_min
	v["t1"] = now_min + tot / WALK_M_PER_MIN
	v["until"] = float(v["t1"]) + dwell
	v["spot"] = spot
	v["place_id"] = dst
	v["task"] = want
	v["in_town"] = true
	v["acted"] = false
	v["hidden"] = false
	v["has_look"] = false
	v["visits"] = int(v["visits"]) + 1


## come where it was going: a thing bought at a shop or a tavern, a word with whoever of the town is there, or to bed
func _visitor_arrived(v: Dictionary, now_min: float) -> void:
	v["acted"] = true
	var pid: String = str(v["place_id"])
	var task: String = str(v["task"])
	if task == "wagon":
		v["in_town"] = false
		return
	if task == "sleep":
		v["hidden"] = true
		metrics["visitor_nights"] = int(metrics.get("visitor_nights", 0)) + 1
		return
	if not places.has(pid):
		return
	var pl: Dictionary = places[pid] as Dictionary
	# a purchase: one measure of something the place sells and has to spare
	var wares: Array = (pl.get("shop", []) as Array).duplicate()
	v["bought"] = ""
	if task == "tavern":
		wares = ["spiced_chai", "flatbread", "spirits"]
	var cv_b: Dictionary = caravans[int(v["vi"])]
	var first_w: int = int(v["visits"])
	for w_j: int in range(wares.size()):
		if float(_trade_bias(cv_b, str(wares[w_j]), "out")["qty"]) > 1.05:
			first_w = w_j                # what is dear at home is what they look for first
			break
	for w_i: int in range(wares.size()):
		var good: String = str(wares[(w_i + first_w) % wares.size()])
		var got: float = _book_export_from_stores([pid], good, 1.0, 3.0)
		if got > 0.01:
			var over: float = float(_trade_bias(cv_b, good, "out", [pid])["price"])
			var price: float = float((SkywatchItemCatalogScript.ITEM_SPECS.get(good, {}) as Dictionary).get("price_t", 1.0)) * price_factor(good) * over
			if over > 1.01:
				_news_count("news_premium_sales", 1)
			_book_money_in("market_talents", got * price, "export_revenue")
			v["bought"] = good
			metrics["visitor_purchases"] = int(metrics.get("visitor_purchases", 0)) + 1
			break
	# a word with one of the town who is there: the visitor walks up to the nearest and stands by; it is company for them too
	var near: Dictionary = {}
	var near_m: float = 12.0
	for c: Dictionary in citizens:
		if str(c["place_id"]) != pid or bool(c["moving"]) or bool(c.get("hidden", false)) or str(c["act"]) == "SLEEP":
			continue
		var c_m: float = Vector2(c["pos"].x - v["spot"].x, c["pos"].z - v["spot"].z).length()
		if c_m < near_m and absf(c["pos"].y - v["spot"].y) < 2.0:
			near = c
			near_m = c_m
	if near.is_empty():
		return
	var cp: Vector3 = near["pos"]
	var from: Vector3 = v["spot"]
	var off := Vector3(from.x - cp.x, 0.0, from.z - cp.z)
	var to: Vector3 = cp + (off.normalized() if off.length() > 0.05 else Vector3(1.0, 0.0, 0.0)) * DYAD_M
	var way_m: float = from.distance_to(to)
	v["path_pts"] = [from, to]
	v["path_snaps"] = [false, false]
	v["path_cum"] = PackedFloat32Array([0.0, way_m])
	v["path_total_m"] = way_m
	v["t0"] = now_min
	v["t1"] = now_min + way_m / WALK_M_PER_MIN
	v["until"] = maxf(float(v["until"]), float(v["t1"]) + 1.0)
	v["spot"] = to
	v["look"] = cp
	v["has_look"] = true
	var needs: Dictionary = near["needs"] as Dictionary
	needs["socialize"] = maxf(0.0, float(needs["socialize"]) - 8.0)
	metrics["visitor_chats"] = int(metrics.get("visitor_chats", 0)) + 1
	_news_visitor_chat(v, near, now_min)


## what a visitor who has come in to a tavern has in hand there: what they bought, as the prop of its good ("": nothing)
static func _visitor_table_prop(v: Dictionary) -> String:
	if str(v["task"]) != "tavern" or bool(v["moving"]) or not bool(v["acted"]) or str(v["bought"]) == "":
		return ""
	return str((SkywatchItemCatalogScript.ITEM_SPECS[str(v["bought"])] as Dictionary)["hand_prop"])


## what a visitor plays where they stand: a word with whoever is there, else the drink or the bread they bought
static func _visitor_clip(v: Dictionary) -> String:
	if bool(v["has_look"]):
		return "ual_talk"
	if _visitor_table_prop(v) == "":
		return "idle_5"
	return "ual_consume" if str(v["bought"]) == "flatbread" else "drink"


## where each of a staying caravan's people in town is now
func _evaluate_visitor_poses(motion_min: float) -> void:
	for v_v: Variant in visitors:
		var v: Dictionary = v_v
		if not bool(v["in_town"]):
			continue
		var pts: Array = v["path_pts"] as Array
		var t0: float = float(v["t0"])
		var t1: float = float(v["t1"])
		if motion_min < t1 and pts.size() >= 2 and t1 > t0 + 1e-4:
			var smp: Dictionary = _sample_polyline_pose(pts, v["path_snaps"] as Array, v["path_cum"] as PackedFloat32Array, float(v["path_total_m"]), clampf((motion_min - t0) / (t1 - t0), 0.0, 1.0))
			var wp: Vector3 = smp["pos"]
			if bool(smp.get("on_ground", true)):       # (in a house, on a stair or a terrace the way has a height of its own)
				wp.y = _snap_vehicle_ground_y(wp)
			v["pos"] = wp
			v["yaw"] = float(smp["yaw"])
			v["moving"] = true
			v["hidden"] = false
		else:
			var sp: Vector3 = v["spot"]
			v["pos"] = sp
			v["moving"] = false
			if bool(v["has_look"]):
				var to_l: Vector3 = (v["look"] as Vector3) - sp
				v["yaw"] = atan2(to_l.x, to_l.z)
			var pl: Dictionary = places.get(str(v["place_id"]), {}) as Dictionary
			# asleep, or inside a house that is not walked into: not drawn
			v["hidden"] = str(v["task"]) == "sleep" or (bool(pl.get("indoor", false)) and not bool(pl.get("walkable_interior", false)) and str(v["task"]) != "wagon")


func _land_import_across_stores(stores: Array, good_id: String, want_qty: float, max_city_stock: float = -1.0) -> float:
	var rem: float = want_qty
	if max_city_stock > 0.0:
		var cur_tot: float = 0.0
		for pid_chk: String in place_ids:
			cur_tot += float(((places[pid_chk] as Dictionary)["stock"] as Dictionary).get(good_id, 0.0))
		rem = minf(rem, maxf(0.0, max_city_stock - cur_tot))
	var landed: float = 0.0
	for sp_v: Variant in stores:
		if rem <= 0.05:
			break
		var got: float = _book_import(str(sp_v), good_id, rem)
		landed += got
		rem -= got
	return landed


func _execute_caravan_exchange(cv: Dictionary) -> void:
	var ckind: String = str(cv["convoy_kind"])
	# a caravan deals only at its own depot: what it lands there is carried on, what it buys was carried there
	var dep: Array = [str(cv["depot_id"])]
	if ckind == "royal_subsidy":
		# the week's supplies, landed in parts through its stay
		var parts_left: float = float(maxi(1, int(cv.get("exch_left", 0)) + 1))
		# (not what it has bought here: it landed that again at the next part of its trade)
		var held_g: Dictionary = {}
		for sec: Dictionary in _cv_load(cv):
			if str(sec["good"]) != "" and not (CARAVAN_TRADE[ckind]["out"] as Array).has(str(sec["good"])):
				held_g[str(sec["good"])] = true
		for g_r: Variant in held_g.keys():
			_unload_caravan(cv, dep, str(g_r), _cv_held(cv, str(g_r)) / parts_left)
		# the week's subsidy, paid with the week's supplies, a part at each landing (it was the whole week at every part)
		_book_money_in("treasury_talents", 240.0 * float(ROYAL_PERIOD_DAYS) / float(CARAVAN_EXCHANGES[0]), "subsidy_received")
		_load_caravan(cv, dep, "almanacs", 14.0 * float(ROYAL_PERIOD_DAYS) / float(CARAVAN_EXCHANGES[0]) * _tq(cv, "almanacs", "out"), 6.0)
		metrics["royal_subsidy_convoys"] = int(metrics["royal_subsidy_convoys"]) + 1
	elif ckind == "precision_guild":
		var prec_stores: Array = ["sw_customs_warehouse", "sw_mesa_cliff_vault", "sw_mesa_optics_cellar"]
		var l_lens: float = _unload_caravan(cv, dep, "lens_blanks", _cv_base(cv, "lens_blanks") * _tq(cv, "lens_blanks", "in"), 12.0)
		var l_gear: float = _unload_caravan(cv, dep, "precision_parts", _cv_base(cv, "precision_parts") * _tq(cv, "precision_parts", "in"), 11.0)
		var l_tool: float = _unload_caravan(cv, dep, "fine_tools", _cv_base(cv, "fine_tools") * _tq(cv, "fine_tools", "in"))
		var l_brnz: float = _unload_caravan(cv, dep, "bronze_ingots", _cv_base(cv, "bronze_ingots") * _tq(cv, "bronze_ingots", "in"))
		_unload_caravan(cv, dep, "charcoal_fuel", _cv_base(cv, "charcoal_fuel") * _tq(cv, "charcoal_fuel", "in"))
		var bill: float = l_lens * 4.5 * _tp(cv, "lens_blanks", "in") + l_gear * 5.2 * _tp(cv, "precision_parts", "in") + l_tool * 3.0 * _tp(cv, "fine_tools", "in") + l_brnz * 2.2 * _tp(cv, "bronze_ingots", "in")
		_book_money_out("treasury_talents", bill, "import_bills_paid")
		_book_money_in("treasury_talents", 36.0, "customs_received")
		var ex_opt: float = _load_caravan(cv, dep, "brass_optics", 12.0 * _tq(cv, "brass_optics", "out"), 5.0)
		var ex_qiv: float = _load_caravan(cv, dep, "qiviut_wool", 6.0 * _tq(cv, "qiviut_wool", "out"), 4.0)
		var ex_sal: float = _load_caravan(cv, dep, "ancient_salvage", 6.0 * _tq(cv, "ancient_salvage", "out"), 4.0)
		var ex_plt: float = _load_caravan(cv, dep, "poultice", 5.0 * _tq(cv, "poultice", "out"), 4.0)
		_book_money_in("market_talents", ex_opt * 12.0 * _tp(cv, "brass_optics", "out") + ex_qiv * 7.0 * _tp(cv, "qiviut_wool", "out") + ex_sal * 8.0 * _tp(cv, "ancient_salvage", "out") + ex_plt * 4.5 * _tp(cv, "poultice", "out"), "export_revenue")
		metrics["precision_guild_convoys"] = int(metrics["precision_guild_convoys"]) + 1
	elif ckind == "north_frontier":
		var fr_stores: Array = ["sw_caravanserai", "sw_mesa_cliff_vault", "sw_customs_warehouse"]
		var l_qiv: float = _unload_caravan(cv, dep, "qiviut_wool", _cv_base(cv, "qiviut_wool") * _tq(cv, "qiviut_wool", "in"))
		var l_sal: float = _unload_caravan(cv, dep, "ancient_salvage", _cv_base(cv, "ancient_salvage") * _tq(cv, "ancient_salvage", "in"))
		var l_ivc: float = _unload_caravan(cv, dep, "ivanchai", _cv_base(cv, "ivanchai") * _tq(cv, "ivanchai", "in"))
		_unload_caravan(cv, dep, "salt", _cv_base(cv, "salt") * _tq(cv, "salt", "in"))
		_book_money_out("market_talents", l_qiv * 2.2 * _tp(cv, "qiviut_wool", "in") + l_sal * 2.5 * _tp(cv, "ancient_salvage", "in") + l_ivc * 1.4 * _tp(cv, "ivanchai", "in"), "import_bills_paid")
		_book_money_in("treasury_talents", 26.0, "customs_received")
		var ex_fb: float = _load_caravan(cv, dep, "flatbread", 10.0 * _tq(cv, "flatbread", "out"), 8.0)
		var ex_ch: float = _load_caravan(cv, dep, "spiced_chai", 9.0 * _tq(cv, "spiced_chai", "out"), 6.0)
		var ex_cl: float = _load_caravan(cv, dep, "cloth", 7.0 * _tq(cv, "cloth", "out"), 6.0)
		_book_money_in("market_talents", ex_fb * 2.1 * _tp(cv, "flatbread", "out") + ex_ch * 2.6 * _tp(cv, "spiced_chai", "out") + ex_cl * 5.2 * _tp(cv, "cloth", "out"), "export_revenue")
		metrics["frontier_convoys"] = int(metrics["frontier_convoys"]) + 1
	elif ckind == "izani_caravan":
		var iz_stores: Array = ["sw_customs_warehouse", "sw_caravanserai", "sw_town_granary"]
		var l_tea: float = _unload_caravan(cv, dep, "tea_leaves", _cv_base(cv, "tea_leaves") * _tq(cv, "tea_leaves", "in"))
		var l_cot: float = _unload_caravan(cv, dep, "cotton_bale", _cv_base(cv, "cotton_bale") * _tq(cv, "cotton_bale", "in"))
		var l_spr: float = _unload_caravan(cv, dep, "spirits", _cv_base(cv, "spirits") * _tq(cv, "spirits", "in"))
		_unload_caravan(cv, dep, "rice", _cv_base(cv, "rice") * _tq(cv, "rice", "in"))
		_book_money_out("market_talents", l_tea * 1.8 * _tp(cv, "tea_leaves", "in") + l_cot * 2.0 * _tp(cv, "cotton_bale", "in") + l_spr * 2.4 * _tp(cv, "spirits", "in"), "import_bills_paid")
		_book_money_in("treasury_talents", 28.0, "customs_received")
		var ex_alm: float = _load_caravan(cv, dep, "almanacs", 8.0 * _tq(cv, "almanacs", "out"), 6.0)
		var ex_amb: float = _load_caravan(cv, dep, "amber", 4.0 * _tq(cv, "amber", "out"), 3.0)
		_book_money_in("market_talents", ex_alm * 11.0 * _tp(cv, "almanacs", "out") + ex_amb * 9.5 * _tp(cv, "amber", "out"), "export_revenue")
		metrics["izani_convoys"] = int(metrics["izani_convoys"]) + 1
	else:
		var hi_stores: Array = ["sw_caravanserai", "sw_mesa_cliff_vault", "sw_customs_warehouse"]
		var l_tar: float = _unload_caravan(cv, dep, "birch_tar", _cv_base(cv, "birch_tar") * _tq(cv, "birch_tar", "in"))
		var l_amb: float = _unload_caravan(cv, dep, "amber", _cv_base(cv, "amber") * _tq(cv, "amber", "in"))
		var l_gld: float = _unload_caravan(cv, dep, "placer_gold", _cv_base(cv, "placer_gold") * _tq(cv, "placer_gold", "in"))
		_unload_caravan(cv, dep, "palm_paper", _cv_base(cv, "palm_paper") * _tq(cv, "palm_paper", "in"), 14.0)
		_book_money_out("treasury_talents", l_tar * 1.6 * _tp(cv, "birch_tar", "in") + l_amb * 3.5 * _tp(cv, "amber", "in") + l_gld * 6.0 * _tp(cv, "placer_gold", "in"), "import_bills_paid")
		_book_money_in("treasury_talents", 22.0, "customs_received")
		var ex_op2: float = _load_caravan(cv, dep, "brass_optics", 6.0 * _tq(cv, "brass_optics", "out"), 5.0)
		var ex_al2: float = _load_caravan(cv, dep, "almanacs", 6.0 * _tq(cv, "almanacs", "out"), 5.0)
		_book_money_in("market_talents", ex_op2 * 12.0 * _tp(cv, "brass_optics", "out") + ex_al2 * 11.0 * _tp(cv, "almanacs", "out"), "export_revenue")
		metrics["historian_convoys"] = int(metrics["historian_convoys"]) + 1


func _dispatch_idle_cart(ct: Dictionary, now_min: float, immediate_midroute: bool) -> void:
	var best_src: String = ""
	var best_dst: String = ""
	var best_good: String = ""

	# Priority 1: Collect harvested crops / charcoal from fields, orchards & NW cedar camp to granaries or Mesa dock!
	for pid: String in place_ids:
		var p: Dictionary = places[pid] as Dictionary
		var k_s: String = str(p["kind"])
		if k_s in ["field", "orchard", "forestry"]:
			var stk: Dictionary = p["stock"] as Dictionary
			for gk: String in ALL_GOODS:
				if float(stk.get(gk, 0.0)) >= 4.0 and _haul_avail(pid, gk, ct) >= 4.0:
					var cand_dst: String = "sw_mesa_cliff_vault" if gk == "charcoal_fuel" else ("sw_east_granary" if float((p["pos"] as Vector3).x) > 105.0 else "sw_town_granary")
					if _cart_room_for(cand_dst, gk, ct) >= 2.0 and _yard_open(ct, pid, cand_dst):
						best_src = pid
						best_good = gk
						best_dst = cand_dst
						break
		if best_src != "":
			break

	# Priority 2: a place's want (a workshop's input, a counter, a mess, a caravan's depot)
	ct["want_q"] = 0.0
	if best_src == "":
		var job: Dictionary = _take_haul_job(ct)
		if not job.is_empty():
			best_src = str(job["src"])
			best_dst = str(job["dst"])
			best_good = str(job["good"])
			ct["want_q"] = float(job["qty"])

	# Priority 3: Ground-level logistics between `sw_mesa_cliff_vault` (Mesa Basement Dock!), `sw_customs_warehouse`, `sw_caravanserai`, `sw_town_granary`, `sw_optics_smithy` & mills!
	if best_src == "":
		var routes_fallback: Array = [
			["sw_mesa_cliff_vault", "sw_town_granary", "rice"],
			["sw_mesa_cliff_vault", "sw_optics_smithy", "charcoal_fuel"],
			["sw_customs_warehouse", "sw_mesa_cliff_vault", "lens_blanks"],
			["sw_customs_warehouse", "sw_mesa_cliff_vault", "precision_parts"],
			["sw_customs_warehouse", "sw_optics_smithy", "bronze_ingots"],
			["sw_caravanserai", "sw_mesa_cliff_vault", "palm_paper"],
			["sw_mesa_cliff_vault", "sw_caravanserai", "almanacs"],
			["sw_caravanserai", "sw_almanac_print_shop", "palm_paper"],
			["sw_mesa_cliff_vault", "sw_almanac_print_shop", "palm_paper"],
			["sw_almanac_print_shop", "sw_caravanserai", "almanacs"],
			["sw_almanac_print_shop", "sw_mesa_cliff_vault", "almanacs"],
			["sw_town_granary", "sw_town_windmill", "rice"],
			["sw_town_granary", "sw_west_windmill", "frostoat"],
			["sw_town_windmill", "sw_shop_food", "flour"],
			["sw_caravanserai", "sw_shop_textiles", "cotton_bale"],
			["sw_caravanserai", "sw_shop_armor", "qiviut_wool"],
		]
		var base_k: int = posmod(int(ct["id"].substr(5)) + int(now_min * 0.12), routes_fallback.size())
		for try_i: int in range(routes_fallback.size()):
			var pick_r: Array = routes_fallback[(base_k + try_i) % routes_fallback.size()] as Array
			var s_c: String = str(pick_r[0])
			var d_c: String = str(pick_r[1])
			var g_c: String = str(pick_r[2])
			var s_av: float = float(((places[s_c] as Dictionary)["stock"] as Dictionary).get(g_c, 0.0))
			if s_av >= 2.0 and _haul_avail(s_c, g_c, ct) >= 2.0 and _cart_room_for(d_c, g_c, ct) >= 1.5 and _yard_open(ct, s_c, d_c):
				best_src = s_c
				best_dst = d_c
				best_good = g_c
				break

	if best_src == "":
		# nothing to haul: beast carts wait at the Caravanserai Cart Yard; handcarts wait near their home warehouse
		var wait_id: String = _cart_wait_place(ct)
		if wait_id != "" and places.has(wait_id) and str(ct.get("place_id", "")) != wait_id and not immediate_midroute:
			ct["good"] = ""
			ct["qty"] = 0.0
			_route_cart(ct, wait_id, now_min)
			ct["state"] = "to_home"
			return
		ct["state"] = "idle"
		ct["travel_end_min"] = now_min + 6.0
		return

	# what it is sent for is spoken for from now on, at both ends
	var take0: float = minf(_cart_load_max(ct, best_good), minf(_haul_avail(best_src, best_good, ct), _cart_room_for(best_dst, best_good, ct)))
	if float(ct.get("want_q", 0.0)) > 0.0:
		take0 = minf(take0, float(ct["want_q"]))
	ct["claim_q"] = 0.0
	ct["src_id"] = best_src
	ct["dst_id"] = best_dst
	ct["good"] = best_good
	var cur_pl: String = str(ct["place_id"])
	if cur_pl == best_src:
		var src_stk: Dictionary = (places[best_src] as Dictionary)["stock"] as Dictionary
		if take0 >= 0.25:
			src_stk[best_good] = float(src_stk.get(best_good, 0.0)) - take0
			ct["qty"] = take0
			ct["loaded_at"] = best_src
			_route_cart(ct, best_dst, now_min)
			ct["state"] = "to_dropoff"
		else:
			ct["qty"] = 0.0
			ct["good"] = ""
			ct["state"] = "idle"
			ct["travel_end_min"] = now_min + 4.0
			return
	else:
		ct["qty"] = 0.0
		ct["claim_q"] = take0
		_route_cart(ct, best_src, now_min)
		ct["state"] = "to_pickup"

	if immediate_midroute and float(ct["path_total_m"]) > 10.0:
		var span: float = float(ct["arrive_min"]) - float(ct["travel_start_min"])
		var frac: float = 0.25 + 0.50 * fposmod(float(ct["id"].hash()) * 0.017, 1.0)
		ct["travel_start_min"] = now_min - span * frac
		ct["arrive_min"] = float(ct["travel_start_min"]) + span
		ct["travel_end_min"] = float(ct["arrive_min"])


func _route_vehicle(v: Dictionary, src_place: String, dst_place: String, now_min: float, speed_m_min: float) -> void:
	var s_nav: String = str((places[src_place] as Dictionary)["nav_id"])
	var d_nav: String = str((places[dst_place] as Dictionary)["nav_id"])
	var r_nodes: Array[String] = find_nav_route(s_nav, d_nav, true)
	var pts: Array[Vector3] = []
	var snaps: Array[bool] = []
	for nid: String in r_nodes:
		var nd: Dictionary = nav_nodes[nid] as Dictionary
		pts.append(nd["pos"] as Vector3)
		snaps.append(bool(nd["snap"]))
	if pts.size() < 2:
		pts = [(places[src_place] as Dictionary)["door"] as Vector3, (places[dst_place] as Dictionary)["door"] as Vector3]
		snaps = [true, true]
	var cum := PackedFloat32Array()
	cum.resize(pts.size())
	cum[0] = 0.0
	var tot: float = 0.0
	for i: int in range(1, pts.size()):
		tot += pts[i - 1].distance_to(pts[i])
		cum[i] = tot
	v["path_pts"] = pts
	v["path_snaps"] = snaps
	v["path_cum"] = cum
	v["path_total_m"] = tot
	v["travel_start_min"] = now_min
	v["travel_end_min"] = now_min + maxf(0.5, tot / speed_m_min)


# ---------------------------------------------------------------------------------------------------------------------
# Bays and lanes. A cart stands in a bay of its own at a depot (the lowest free, kept until it leaves) and drives from
# its bay to the road, along the road, and into its bay at the other end: where it is drawn is always a point of a way
# it is driving, or the bay it stopped in. (Before, a way ended at the depot's road node and the cart was then drawn
# in a bay up to 45 m off, some of them inside buildings; and a cart waiting for work was drawn creeping along the
# last of its old way, because its wait was kept in the same number as its trip's end.)
# ---------------------------------------------------------------------------------------------------------------------

func _cart_wait_place(ct: Dictionary) -> String:
	if bool(ct.get("is_handcart", false)) or str(ct.get("proto_key", "")) == "hl_rep_hand_cart":
		var home: String = str(ct.get("home_wh", "sw_caravanserai"))
		return home if home != DOCK else "sw_almanac_print_shop"     # (the freight apron's bays are for those at work)
	return "sw_serai_cart_yard"


func _cart_bay(ct: Dictionary, pid: String) -> int:
	if str(ct.get("bay_pid", "")) == pid and ct.has("bay"):
		return int(ct["bay"])
	# (the shops and stalls about one crossing have their bays in the same places: a bay is free that nobody stands in, or is on
	# the way to, whatever it is a bay of)
	var i: int = 0
	var slot: Dictionary = _depot_dock_slot(pid, 0)
	while i < BAY_ROW * 2 and (not _bay_stands(pid, i, slot) or carts.any(func(o: Dictionary) -> bool: return not is_same(o, ct) and _keeps_bay(o, slot))):
		i += 1
		slot = _depot_dock_slot(pid, i)
	ct["bay_pid"] = pid
	ct["bay"] = i
	ct["bay_at"] = slot.duplicate()
	return i


## whether a cart can stand in bay `i` of a place at all: on no crossing of roads, level, as high as the first bay is (not down in a canal),
## and in nobody's way
func _bay_stands(pid: String, i: int, slot: Dictionary) -> bool:
	var key: String = "%s|%d" % [pid, i]
	if not _bays_ok.has(key):
		var at: Vector3 = slot["pos"]
		var max_dy: float = 1.2 if pid in ["sw_south_wayfarer_inn", "sw_kraal_wheelwright", "sw_salt_bond_booth", "sw_yak_switch_corral"] else 0.7
		var ok: bool = _crossing_at(at) <= 0 and absf(at.y - (_depot_dock_slot(pid, 0)["pos"] as Vector3).y) <= max_dy and not _in_a_way(pid, slot)
		for w: Vector2 in ([Vector2(0.8, 1.9), Vector2(-0.8, 1.9), Vector2(0.8, -1.9), Vector2(-0.8, -1.9)] if ok else []):
			var wheel: Vector3 = at + Vector3(w.x, 0.0, w.y).rotated(Vector3.UP, slot["yaw"])
			ok = ok and absf(_snap_vehicle_ground_y(wheel) - at.y) <= 0.5
		_bays_ok[key] = ok
	return _bays_ok[key]


## whether a bay by the road is in the way: where a caravan stands while it stays, or comes in there; or in a road, for a row of bays is
## straight and the highway bends. (One stood with its side in the lane there: whoever came by waited, and drove through it at last)
func _in_a_way(pid: String, slot: Dictionary) -> bool:
	if _generic_bay_frame(pid).is_empty():
		return false                                       # (a yard has its own places for its bays)
	if _ways_by.is_empty():
		for vi: int in caravans.size():
			var way: Array = _caravan_lane(vi)["way"]
			for n: int in range(1, way.size()):
				_ways_by.append([way[n - 1], way[n], VEH_CLEAR_M + 0.3])
		for id: String in nav_nodes:
			for e: Dictionary in nav_nodes[id]["edges"]:
				if bool(e["road"]) and id < str(e["to"]):
					_ways_by.append([nav_nodes[id]["pos"], nav_nodes[str(e["to"])]["pos"], VEH_LANE_M + VEH_CLEAR_M])
	var at := Vector2(slot["pos"].x, slot["pos"].z)
	var fore: Vector2 = SkywatchTracks.fore(slot["yaw"])
	return _ways_by.any(func(w: Array) -> bool:
		var near: PackedVector2Array = Geometry2D.get_closest_points_between_segments(at - fore * VEH_AFT_M, at + fore * VEH_FORE_M, Vector2(w[0].x, w[0].z), Vector2(w[1].x, w[1].z))
		return near[0].distance_to(near[1]) < w[2] and minf(absf(w[0].y - slot["pos"].y), absf(w[1].y - slot["pos"].y)) < 3.4)


## whether cart `o` has the bay at `slot`: it stands there or is on its way to it, or is to leave it and waits there still till the road is clear
## (centers closer than 5.5 m are rejected regardless of yaw so neighboring shops with opposite bay rows cannot park nose-to-tail 4.4 m apart)
func _keeps_bay(o: Dictionary, slot: Dictionary) -> bool:
	var sp: Vector3 = slot["pos"]
	if o.has("bay_at"):
		var bp: Vector3 = o["bay_at"]["pos"]
		if (absf(bp.y - sp.y) < 3.4 and Vector2(bp.x - sp.x, bp.z - sp.z).length() < 5.5) or _veh_gap(bp, o["bay_at"]["yaw"], sp, slot["yaw"]) < VEH_CLEAR_M:
			return true
	if _waits_to_leave(o):
		var lp: Vector3 = o["track"]["at"][0]
		if (absf(lp.y - sp.y) < 3.4 and Vector2(lp.x - sp.x, lp.z - sp.z).length() < 5.5) or _veh_gap(lp, o["track"]["yaw"][0], sp, slot["yaw"]) < VEH_CLEAR_M:
			return true
	return false


## whether a cart is to go somewhere and has not set out yet
func _waits_to_leave(ct: Dictionary) -> bool:
	return ct.has("track") and _on_way(ct, _drive_min) and float(ct["travel_start_min"]) >= _drive_min - DRIVE_STEP_MIN * 0.5


## how many points of a bay's way are an aisle between bays: one drives up its middle, a turning circle from the bays either side
func _aisle_n(pid: String, way: Array) -> int:
	var yard: String = _yard_of(pid)
	return way.size() - 1 if yard == DOCK or yard == "sw_almanac_print_shop" else 0


## over the east forecourt to the aisle at `x`, and up it to the bay beside it at `z`
static func _forecourt_way(x: float, z: float) -> Array:
	var way: Array = [Vector3(9.6, 4.52, 98.3)]
	if z < 97.0:
		way.append(Vector3(x, 4.52, 98.6))
	if z < 91.0:
		way.append(Vector3(x, 4.52, z + 5.0))
	return way


## the way between the road and bay `idx` of a depot, in order from the road to the bay (without the bay itself)
func _bay_way(pid: String, idx: int) -> Array:
	var slot: Vector3 = _depot_dock_slot(pid, idx)["pos"] as Vector3
	pid = _yard_of(pid)
	if pid == DOCK:
		if idx >= DOCK_BAYS:
			return _forecourt_way(24.6, slot.z)
		# in at the apron's south side and up the aisle between the two columns
		return [PIER_WAY, Vector3(-16.8, 4.52, 100.6), Vector3(-16.8, 4.52, slot.z + 5.0)]
	if pid == "sw_caravanserai":
		return [Vector3(signf(slot.x) * 96.0, 2.8, slot.z + 4.5)]
	if pid == "sw_serai_cart_yard":
		return [Vector3(signf(slot.x) * 96.0, 2.8, slot.z + 3.2)]
	if pid == "sw_almanac_print_shop":
		return _forecourt_way(17.7 if idx < 4 else 24.6, slot.z)
	if pid in ["sw_south_wayfarer_inn", "sw_kraal_wheelwright", "sw_salt_bond_booth", "sw_yak_switch_corral"]:
		return [Vector3(SkywatchTerrainFlora.highway_center_x(slot.z - 4.5), 2.2, slot.z - 4.5)]
	if pid == "sw_nw_cedar_camp":
		return [Vector3(-72.0, 2.5, slot.z + 4.5)]
	if pid == "sw_town_windmill":
		return [Vector3(_mill_road_x(slot.z - 4.5), 2.5, slot.z - 4.5)]
	var g: Dictionary = _generic_bay_frame(pid)
	if g.is_empty() or idx % BAY_ROW == 0:
		return []
	return [(g["road_p"] as Vector3) + (g["dir"] as Vector3) * maxf(0.0, float(idx % BAY_ROW) * 6.8 - 4.0)]


## the mill road outside the west wall, from the north-west corner (-115.5, 160.5) down to the mill (-111, 186)
static func _mill_road_x(z: float) -> float:
	return -115.5 + (z - 160.5) * (4.5 / 25.5)


## the road node a cart joins the road at from bay `idx` of a depot (and leaves it at, coming)
func _bay_road_node(pid: String, idx: int) -> String:
	pid = _yard_of(pid)
	if pid == DOCK or pid == "sw_almanac_print_shop":
		return "hearth_s"
	if pid == "sw_town_windmill":
		return "nw_corner_out"
	var key: String = "%s|%d" % [pid, idx]
	if _bay_node_cache.has(key):
		return str(_bay_node_cache[key])
	var way: Array = _bay_way(pid, idx)
	var near: Vector3 = (way[0] as Vector3) if not way.is_empty() else (_depot_dock_slot(pid, idx)["pos"] as Vector3)
	var g: Dictionary = _generic_bay_frame(pid)
	var nid: String = str(g["road_id"]) if not g.is_empty() else _nearest_nav_node(near, true)
	_bay_node_cache[key] = nid
	return nid


## a depot with no yard of its own: its bays stand along the road at its road node, on the side its door is on, clear
## of both lanes. -> {road_id, road_p, dir (along the road), perp (toward the door)}; {} for a depot with its own yard
func _generic_bay_frame(pid: String) -> Dictionary:
	if pid in [DOCK, "sw_caravanserai", "sw_serai_cart_yard", "sw_almanac_print_shop", "sw_south_wayfarer_inn", "sw_kraal_wheelwright", "sw_salt_bond_booth", "sw_yak_switch_corral", "sw_nw_cedar_camp", "sw_town_windmill"]:
		return {}
	var key: String = "frame|" + pid
	if _bay_node_cache.has(key):
		return _bay_node_cache[key] as Dictionary
	var pl: Dictionary = places.get(pid, {}) as Dictionary
	var nav_id_f: String = str(pl.get("nav_id", ""))
	var road_id: String = _nearest_nav_node((nav_nodes[nav_id_f] as Dictionary)["pos"] as Vector3, true) if nav_nodes.has(nav_id_f) else "tw_m_234"
	var road_p: Vector3 = (nav_nodes[road_id] as Dictionary)["pos"] as Vector3
	var door: Vector3 = pl.get("door", road_p + Vector3(1.0, 0.0, 0.0)) as Vector3
	var to_door := Vector3(door.x - road_p.x, 0.0, door.z - road_p.z)
	var dir := Vector3(0.0, 0.0, 1.0)
	var best: float = -1.0
	for e_v: Variant in ((nav_nodes[road_id] as Dictionary)["edges"] as Array):
		var e: Dictionary = e_v
		if not bool(e["road"]):
			continue
		var np: Vector3 = (nav_nodes[str(e["to"])] as Dictionary)["pos"] as Vector3
		var d := Vector3(np.x - road_p.x, 0.0, np.z - road_p.z)
		if d.length() < 0.5:
			continue
		d = d.normalized()
		# the road that runs past the door, not the one that runs at it; of two ways along it, the door's
		var across: float = absf(d.x * to_door.z - d.z * to_door.x) + 0.01 * d.dot(to_door)
		if across > best + 0.001:
			best = across
			dir = d
	var perp := Vector3(dir.z, 0.0, -dir.x)
	if perp.dot(to_door) < 0.0:
		perp = -perp
	var out: Dictionary = {"road_id": road_id, "road_p": road_p, "dir": dir, "perp": perp}
	_bay_node_cache[key] = out
	return out


static func _poly_prune(pts: Array[Vector3]) -> Array[Vector3]:
	# points on top of one another, and a point a way goes to only to come straight back from, are dropped
	var out: Array[Vector3] = []
	for p: Vector3 in pts:
		if out.is_empty() or Vector2(p.x - out[-1].x, p.z - out[-1].z).length() > 0.6:
			out.append(p)
	var again: bool = true
	while again and out.size() >= 3:
		again = false
		for i: int in range(1, out.size() - 1):
			var a := Vector2(out[i].x - out[i - 1].x, out[i].z - out[i - 1].z)
			var b := Vector2(out[i + 1].x - out[i].x, out[i + 1].z - out[i].z)
			if a.length() > 0.01 and b.length() > 0.01 and a.normalized().dot(b.normalized()) < -0.85:
				out.remove_at(i)
				again = true
				break
	return out


## a vehicle's way: the points it is led over, and the line it drives by them (sw_tracks.gd)
func _set_way(v: Dictionary, pts: Array[Vector3], track: Dictionary) -> float:
	v["path_pts"] = pts
	v["track"] = track
	v["path_total_m"] = float(track["cum"][-1])
	v["turns"] = {}
	return v["path_total_m"]


## a cart sets out from the bay it stands in for a bay at `dst_pid`
func _route_cart(ct: Dictionary, dst_pid: String, now_min: float) -> void:
	var from_pid: String = str(ct.get("bay_pid", ct.get("place_id", dst_pid)))
	if not places.has(from_pid):
		from_pid = dst_pid
	var from_bay: int = _cart_bay(ct, from_pid)
	if _yard_of(from_pid) == _yard_of(dst_pid):
		# in the yard it is wanted in already
		ct["bay_pid"] = dst_pid
		ct["path_pts"] = []
		ct["travel_start_min"] = now_min
		ct["arrive_min"] = now_min
		ct["travel_end_min"] = now_min + 0.5
		return
	var pts: Array[Vector3] = [_depot_dock_slot(from_pid, from_bay)["pos"] as Vector3]
	var out_way: Array = _bay_way(from_pid, from_bay)
	out_way.reverse()
	for p_o: Variant in out_way:
		pts.append(p_o as Vector3)
	var a_node: String = _bay_road_node(from_pid, from_bay)
	var stood: float = float(ct.get("park_yaw", _depot_dock_slot(from_pid, from_bay)["yaw"]))
	ct["held_min"] = 0.0
	ct.erase("by")
	ct.erase("bay")
	ct.erase("bay_pid")
	ct.erase("bay_at")
	var bay: int = _cart_bay(ct, dst_pid)
	var slot: Dictionary = _depot_dock_slot(dst_pid, bay)
	for nid: String in find_nav_route(a_node, _bay_road_node(dst_pid, bay), true):
		pts.append((nav_nodes[nid] as Dictionary)["pos"] as Vector3)
	for p_i: Variant in _bay_way(dst_pid, bay):
		pts.append(p_i as Vector3)
	pts.append(slot["pos"] as Vector3)
	pts = _poly_prune(pts)
	if pts.size() < 2:
		pts = [pts[0], slot["pos"] as Vector3]
	# from the bay, as it stands there, by the right of the road into the other bay, headed the one way or the other along it
	var track: Dictionary = SkywatchTracks.join(SkywatchTracks.start(pts[0], stood),
			SkywatchTracks.road(pts.slice(1, -1), VEH_LANE_M, _aisle_n(from_pid, out_way), _aisle_n(dst_pid, _bay_way(dst_pid, bay)), SkywatchTracks.MORE, SkywatchTracks.MORE) if pts.size() >= 4 else {}, slot["pos"], [float(slot["yaw"]), float(slot["yaw"]) + PI])
	var tot: float = _set_way(ct, pts, track)
	var t0: float = maxf(now_min, float(_cart_last_out.get(from_pid, -1.0e9)) + CART_GAP_MIN)
	_cart_last_out[from_pid] = t0
	ct["travel_start_min"] = t0
	ct["arrive_min"] = t0 + maxf(0.3, tot / CART_M_PER_MIN)
	ct["travel_end_min"] = float(ct["arrive_min"])
	ct["park_yaw"] = float(track["yaw_end"])
	if ct.has("bay_at"):
		ct["bay_at"]["yaw"] = float(track["yaw_end"])


## where caravan `vi` stands while it stays: the road node it leaves the road at and its way in from there. Its lead
## wagon stops at the way's last point and the others stand behind it along the way.
func _caravan_lane(vi: int) -> Dictionary:
	var dep: String = str(caravans[vi]["depot_id"])
	if dep == DOCK:
		# in the two painted bays on the west side of the freight apron, clear of the carts': two files of three
		return {"node": "hearth_s", "road_pts": 2, "way": [PIER_WAY, Vector3(-17.2, 4.52, 100.6), Vector3(-25.4, 4.52, 100.9), Vector3(-25.4, 4.52, 86.8)], "file_m": -4.0}
	if dep == "sw_customs_warehouse":
		return {"node": "tw_r276_x96", "way": [Vector3(97.4, 2.8, 281.0), Vector3(100.3, 2.8, 286.0), Vector3(100.3, 2.8, 317.0)]}
	if dep == "sw_south_wayfarer_inn":
		var way_i: Array = []
		for z_i: float in [378.0, 374.0, 368.0, 360.0, 352.0, 343.0]:
			way_i.append(Vector3(SkywatchTerrainFlora.highway_center_x(z_i) + (3.4 if z_i > 377.0 else 6.6), 2.2, z_i))
		return {"node": "hwy_z381", "way": way_i}
	# the ring road east of the serai: one caravan against the serai's side, another (the later comer) against the wall
	var second: bool = false
	for vj: int in range(vi):
		if str(caravans[vj]["depot_id"]) == dep:
			second = true
	if second:
		return {"node": "tw_r276_x96", "way": [Vector3(98.2, 2.8, 271.5), Vector3(100.5, 2.8, 266.5), Vector3(100.5, 2.8, 234.0)]}
	return {"node": "tw_r276_x96", "way": [Vector3(94.4, 2.8, 270.5), Vector3(91.8, 2.8, 264.0), Vector3(91.8, 2.8, 222.0)]}


## the middle of the road a wagon that stands at `p` comes out to, to leave the depot by
func _caravan_out(dep: String, p: Vector3) -> Array:
	if dep == DOCK:
		return [Vector3(-27.0, 4.52, 100.6), Vector3(-17.2, 4.52, 100.6), PIER_WAY]
	if dep == "sw_south_wayfarer_inn":
		var out: Array = []
		for z: float in range(int(p.z) - 4, 379, 6):
			out.append(Vector3(SkywatchTerrainFlora.highway_center_x(z), 2.2, z))
		return out
	return [Vector3(96.0, 2.8, p.z + (4.0 if dep == "sw_customs_warehouse" else -4.0))]


## the road caravan `vi` comes in by: from its port to where it leaves it for its lane
func _caravan_road(vi: int) -> Array[Vector3]:
	var road: Array[Vector3] = []
	for nid: String in find_nav_route(str((places[str(caravans[vi]["port_id"])] as Dictionary)["nav_id"]), str(_caravan_lane(vi)["node"]), true):
		road.append((nav_nodes[nid] as Dictionary)["pos"] as Vector3)
	return road


## a caravan sets out: in from its port to its lane, or out of its lane to its port
func _route_caravan(cv: Dictionary, vi: int, inbound: bool, now_min: float) -> void:
	var lane: Dictionary = _caravan_lane(vi)
	var road: Array[Vector3] = _caravan_road(vi)
	if not inbound:
		road.reverse()
	# each wagon has a way of its own, to where it stands: one behind another, or in two files side by side
	var ways_w: Array = []
	var on_road: int = int(lane.get("road_pts", 0))    # (so many of its way's first points are road all the same)
	for k: int in CARAVAN_WAGONS:
		var way: Array = (lane["way"] as Array).duplicate()
		var back: float = float(k) * WAGON_STAND_M
		if lane.has("file_m"):
			back = float(k / 2) * WAGON_STAND_M
			if k % 2 == 0:                              # (the first of a pair into the far file)
				for i: int in [-1, -2]:
					way[i] += Vector3(float(lane["file_m"]), 0.0, -1.0 if i == -1 else 0.0)
		while way.size() > 1 and (way[-1] as Vector3).distance_to(way[-2]) <= back:
			back -= (way[-1] as Vector3).distance_to(way[-2])
			way.pop_back()
		if way.size() > 1:
			way[-1] = (way[-1] as Vector3).move_toward(way[-2], back)
		var from: Dictionary = {} if inbound else (cv["park_poses"] as Array)[k]
		if not inbound:
			way = _caravan_out(str(cv["depot_id"]), from["pos"])
		var pts: Array[Vector3] = []
		pts.assign((road + way) if inbound else (way + road))
		var w := {}
		if inbound:
			# it keeps its lane on the road: not where it stands at the depot
			_set_way(w, pts, SkywatchTracks.road(pts, VEH_LANE_M, 0, way.size() - on_road))
		else:
			# round in an arc to the road; but on the freight apron there is no room for that: it is backed out, and round as it goes
			var begun: Dictionary = SkywatchTracks.start(from["pos"], from["yaw"])
			if str(cv["depot_id"]) == DOCK:
				SkywatchTracks.ahead(begun, maxf(0.5, 101.0 - float(from["pos"].z)), true)
				SkywatchTracks.round_by(begun, -PI * 0.25, true)
				SkywatchTracks.ahead(begun, 0.8, true)
				SkywatchTracks.ahead(begun, 0.8)
				SkywatchTracks.round_by(begun, -PI * 0.25)
			_set_way(w, pts, SkywatchTracks.join(begun, SkywatchTracks.road(pts, VEH_LANE_M, 2 if str(cv["depot_id"]) == DOCK else 0, 0, SkywatchTracks.MORE), Vector3.ZERO, []))
		ways_w.append(w)
	cv["ways"] = ways_w
	# how far each is behind: on the road all alike; they go out the last first, each when the one before it has gone far enough
	var behind := PackedFloat32Array()
	behind.resize(CARAVAN_WAGONS)
	for k: int in CARAVAN_WAGONS:
		behind[k] = float(k) * WAGON_GAP_M
	if not inbound:
		behind[-1] = 0.0
		for k: int in range(CARAVAN_WAGONS - 2, -1, -1):
			behind[k] = behind[k + 1] + maxf(14.0 if str(cv["depot_id"]) == DOCK else 3.0, WAGON_GAP_M - float(ways_w[k]["path_total_m"]) + float(ways_w[k + 1]["path_total_m"]))
	cv["behind_m"] = behind
	# the stretch of road its wagons come round on to as they go out (the freight apron is a crossing of its own)
	cv.erase("out_box")
	if not inbound and str(cv["depot_id"]) != DOCK:
		var box := Rect2(Vector2(cv["park_poses"][0]["pos"].x, cv["park_poses"][0]["pos"].z), Vector2.ZERO)
		for w: Dictionary in ways_w:
			for d: int in range(0, int(OUT_M) + 1, 2):
				var p: Vector3 = _way_pose(w, d)["pos"]
				box = box.expand(Vector2(p.x, p.z))
		cv["out_box"] = box.grow(1.5)
	var first: Dictionary = ways_w[0 if inbound else -1]
	for key: String in ["path_pts", "path_total_m"]:
		cv[key] = first[key]
	cv["tail_first"] = not inbound
	# (coming, its first wagon starts its train's length along the way, the others on the road behind it)
	cv["head_m"] = minf(float(CARAVAN_WAGONS - 1) * WAGON_GAP_M, float(first["path_total_m"]) * 0.45) if inbound else 0.0
	var far: float = float(first["path_total_m"])
	if inbound:
		for k: int in CARAVAN_WAGONS:
			far = maxf(far, float(ways_w[k]["path_total_m"]) + behind[k])
	cv["arrive_span"] = maxf(0.5, (far - float(cv["head_m"])) / CARAVAN_M_PER_MIN)
	_caravan_set_out(cv, now_min)
	if inbound:
		cv["park_poses"] = _wagon_poses(cv, float(cv["arrive_min"]) - 0.001)


func _caravan_set_out(cv: Dictionary, start_min: float) -> void:
	cv.erase("by")
	cv["travel_start_min"] = start_min
	cv["travel_end_min"] = start_min + float(cv.get("arrive_span", 1.0))
	cv["arrive_min"] = float(cv["travel_end_min"])


## where one who walks with a wagon goes: so far beside its middle, so far before it. Between the priory gate and the hearth it is
## narrow, and they go before its beast there
static func _escort_at(p: Vector3) -> Vector2:
	var k: float = 1.0
	if p.z > 90.0 and p.z < 116.0 and absf(p.x) < 22.0:
		k = smoothstep(0.0, 1.0, clampf(maxf((absf(p.x) - 13.0) / 8.0, (p.z - 107.0) / 8.0), 0.0, 1.0))
	return Vector2(0.35, 3.7).lerp(Vector2(1.85, 1.55), k)


## where a vehicle is `d` metres along its way
func _way_pose(v: Dictionary, d: float) -> Dictionary:
	var at: Array = SkywatchTracks.pose(v["track"], d)
	return {"pos": Vector3(at[0].x, _snap_vehicle_ground_y(at[0]), at[0].z), "yaw": at[1]}


## how far apart the middle lines of two vehicles are, each with its beast before it (more than 9 m: 9)
static func _veh_gap(pa: Vector3, ya: float, pb: Vector3, yb: float) -> float:
	var a := Vector2(pa.x, pa.z)
	var b := Vector2(pb.x, pb.z)
	if a.distance_squared_to(b) > 81.0 or absf(pa.y - pb.y) > 3.4:
		return 9.0
	var fa := Vector2(sin(ya), cos(ya))
	var fb := Vector2(sin(yb), cos(yb))
	var near: PackedVector2Array = Geometry2D.get_closest_points_between_segments(a - fa * VEH_AFT_M, a + fa * VEH_FORE_M, b - fb * VEH_AFT_M, b + fb * VEH_FORE_M)
	return near[0].distance_to(near[1])


# ===========================================================================
# 6. PURE-TIME 3D POSE EVALUATION, CONTAINER CONTENTS & CARGO EMBODIMENT
# ===========================================================================

func _bake_sim_height_grid() -> void:
	if terrain == null:
		return
	_sim_h_grid.resize(_SIM_HNX * _SIM_HNZ)
	var k: int = 0
	for iz: int in _SIM_HNZ:
		var wz: float = _SIM_HZ0 + float(iz) * _SIM_HSTEP
		for ix: int in _SIM_HNX:
			var wx: float = _SIM_HX0 + float(ix) * _SIM_HSTEP
			_sim_h_grid[k] = float(terrain.height_at(wx, wz))
			k += 1


func _terrain_y_fast(x: float, z: float) -> float:
	if not _sim_h_grid.is_empty():
		var fx: float = clampf((x - _SIM_HX0) / _SIM_HSTEP, 0.0, float(_SIM_HNX - 1) - 1e-4)
		var fz: float = clampf((z - _SIM_HZ0) / _SIM_HSTEP, 0.0, float(_SIM_HNZ - 1) - 1e-4)
		var ix: int = int(fx)
		var iz: int = int(fz)
		var tx: float = fx - float(ix)
		var tz: float = fz - float(iz)
		var row0: int = iz * _SIM_HNX + ix
		var row1: int = row0 + _SIM_HNX
		var h0: float = lerpf(_sim_h_grid[row0], _sim_h_grid[row0 + 1], tx)
		var h1: float = lerpf(_sim_h_grid[row1], _sim_h_grid[row1 + 1], tx)
		return lerpf(h0, h1, tz)
	if terrain != null:
		return float(terrain.height_at(x, z))
	return 0.0


func _sample_polyline_pose(pts: Array, snaps: Array, cum: PackedFloat32Array, total_m: float, u01: float) -> Dictionary:
	var n: int = pts.size()
	if n == 0:
		return {"pos": Vector3.ZERO, "yaw": 0.0}
	if n == 1 or total_m <= 0.01:
		return {"pos": pts[0] as Vector3, "yaw": 0.0}
	var dist_t: float = clampf(u01, 0.0, 1.0) * total_m
	var seg_i: int = 0
	for i: int in range(n - 1):
		if dist_t <= cum[i + 1] or i == n - 2:
			seg_i = i
			break
	var d0: float = cum[seg_i]
	var d1: float = maxf(d0 + 0.001, cum[seg_i + 1])
	var f: float = clampf((dist_t - d0) / (d1 - d0), 0.0, 1.0)
	var p0: Vector3 = pts[seg_i] as Vector3
	var p1: Vector3 = pts[seg_i + 1] as Vector3
	var p: Vector3 = p0.lerp(p1, f)
	var on_ground: bool = bool(snaps[seg_i]) and bool(snaps[seg_i + 1])
	if terrain != null and on_ground:
		p.y = _terrain_y_fast(p.x, p.z)
	var dv: Vector3 = p1 - p0
	var yaw_r: float = atan2(dv.x, dv.z) if Vector2(dv.x, dv.z).length_squared() > 1e-5 else 0.0
	return {"pos": p, "yaw": yaw_r, "on_ground": on_ground}


## where one who walks is at a moment: so far along its way (`behind`: less so much), out to its own side of it. `drawn`: on the
## very floor of a stair
func _walk_place(c: Dictionary, motion_min: float, drawn: bool, behind: float = 0.0) -> void:
	var pts: Array = c["path_pts"]
	var cum: PackedFloat32Array = c["path_cum"]
	var side: PackedVector3Array = c["path_side"]
	var t0: float = c["travel_start_min"]
	var d: float = maxf(0.0, clampf((motion_min - t0) / (float(c["travel_end_min"]) - t0), 0.0, 1.0) * float(c["path_total_m"]) - behind)
	var i: int = clampi(cum.bsearch(d), 1, pts.size() - 1)          # (the leg to this point)
	var from: Vector3 = pts[i - 1]
	var to: Vector3 = pts[i]
	var f: float = clampf((d - cum[i - 1]) / maxf(0.001, cum[i] - cum[i - 1]), 0.0, 1.0)
	# (out to that side as one sets off, and back in: a walk begins where one stood and ends where one is to stand)
	var out: float = float(c["lane"]) * clampf(minf(d - float(c["lane_from_m"]), float(c["lane_to_m"]) - d) / WALK_EDGE_M, 0.0, 1.0)
	var p: Vector3 = from.lerp(to, f) + side[i - 1].lerp(side[i], f) * out
	var on: Variant = (c["path_legs"] as Dictionary).get(i)
	if on != null and (on as Dictionary).has("ladder"):
		var there: Array = SkywatchLadder.at(on, f)
		c["pos"] = there[0]
		c["yaw"] = there[1]
		c["on_way"] = on
		c["rung"] = there[2]
		return
	if on != null and not ways.by(on, p):
		on = null
	if on != null:
		p.y = ways.height(on, p, p.y, drawn)
	elif terrain != null and bool((c["path_snaps"] as Array)[i - 1]) and bool((c["path_snaps"] as Array)[i]):
		p.y = _terrain_y_fast(p.x, p.z)
	c["pos"] = p
	c["on_way"] = on
	var dv: Vector3 = to - from
	c["yaw"] = atan2(dv.x, dv.z) if Vector2(dv.x, dv.z).length_squared() > 1e-5 else 0.0


## those who walk and are drawn are where they are in this very frame, and so is what drives near `viewer_pos`: the town works its
## people's and its carts' places out ten times a second, and a walker went by hops of 12 cm, which its feet on a stair would go by too
func _walk_drawn(viewer_pos: Vector3) -> void:
	var now_m: float = sim_minute + _accum_min
	for ci_v: Variant in _citizen_to_slot:
		var c: Dictionary = citizens[int(ci_v)]
		if bool(c.get("mv_chasing", false)):
			continue                                       # (KMover brings it up to its way: it is where the last pass put it)
		if bool(c["moving"]) and str(c.get("team_role", "")) != "mate" and now_m < float(c["travel_end_min"]) and (c["path_pts"] as Array).size() >= 2:
			_walk_place(c, now_m, true)
		elif bool(c["moving"]) and c.has("dyad"):
			c["pos"] = _dyad_place(c["dyad"], now_m)       # (on its way up to whom it is to talk to)
	for th_v: Variant in team_hauls:
		var th: Dictionary = th_v
		var la: Dictionary = citizens[int(th["lead"])]
		var ma: Dictionary = citizens[int(th["mate"])]
		if not bool(th["carried"]) or not bool(la["moving"]) or not bool(th["synced"]) or now_m >= float(la["travel_end_min"]):
			continue
		if _citizen_to_slot.has(int(th["lead"])) or _citizen_to_slot.has(int(th["mate"])):
			_walk_place(la, now_m, true)
			ma["pos"] = _team_rear(th, now_m, true)
			ma["yaw"] = float(la["yaw"])
	_drawn_min = now_m
	for ct: Dictionary in carts:
		if _drives_on(ct, now_m) and (ct["pos"] as Vector3).distance_squared_to(viewer_pos) < DRAWN_ON_M * DRAWN_ON_M:
			var cp: Array = _cart_pose(ct, now_m)
			ct["pos"] = cp[0]
			ct["yaw"] = cp[1]
	for cv: Dictionary in caravans:
		if bool(cv["visible"]) and _drives_on(cv, now_m) and (cv["pos"] as Vector3).distance_squared_to(viewer_pos) < DRAWN_ON_M * DRAWN_ON_M * 1.5:
			_put_wagons(cv, now_m)
	_evaluate_visitor_poses(now_m)


## whether a cart or a caravan goes on by itself until the traffic is next worked out: one that waits stands where it was then
func _drives_on(v: Dictionary, now_m: float) -> bool:
	return bool(v["moving"]) and float(v.get("held_min", 0.0)) == 0.0 and _on_way(v, now_m)


## a caravan's wagons put where they are at `t`, and the caravan where its foremost is
func _put_wagons(cv: Dictionary, t: float) -> void:
	var w_poses: Array = _wagon_poses(cv, t)
	if not w_poses.is_empty():
		var on_way: bool = _on_way(cv, t)
		var lead: Dictionary = w_poses[-1 if on_way and bool(cv.get("tail_first", false)) else 0]
		cv["pos"] = lead["pos"]
		cv["yaw"] = lead["yaw"]
		cv["moving"] = on_way
	else:
		cv["moving"] = false
	cv["wagon_poses"] = w_poses


## those who are drawn open the doors they come to (krator/kit_door_people.gd), and the viewer holds one open it stands in
func _open_doors(viewer_pos: Vector3) -> void:
	var now_m: float = sim_minute + _accum_min
	var who: Array = [[viewer_pos, viewer_pos]]
	for ci_v: Variant in _citizen_to_slot:
		var c: Dictionary = citizens[int(ci_v)]
		var at: Vector3 = c["pos"]
		if bool(c["hidden"]) or not door_people.about(at):
			continue
		if bool(c["moving"]):
			who.append([at, _further(c, float(c["travel_start_min"]), float(c["travel_end_min"]), now_m)])
		else:
			who.append([at, at])
	for v: Dictionary in visitors:
		if bool(v["in_town"]) and not bool(v["hidden"]) and door_people.about(v["pos"]):
			who.append([v["pos"], _further(v, float(v["t0"]), float(v["t1"]), now_m) if bool(v["moving"]) else v["pos"]])
	door_people.look(who)


## where one who walks will be a door's distance on along its way
func _further(c: Dictionary, t0: float, t1: float, now_m: float) -> Vector3:
	var pts: Array = c["path_pts"]
	if pts.size() < 2 or t1 <= t0:
		return c["pos"]
	var cum: PackedFloat32Array = c["path_cum"]
	var d: float = clampf((now_m - t0) / (t1 - t0), 0.0, 1.0) * float(c["path_total_m"]) + KratorDoorPeopleScript.OPENS
	var i: int = clampi(cum.bsearch(d), 1, pts.size() - 1)
	return (pts[i - 1] as Vector3).lerp(pts[i], clampf((d - cum[i - 1]) / maxf(0.001, cum[i] - cum[i - 1]), 0.0, 1.0))


## the floor under a place, NAN where a ray meets none
func _floor_near(p: Vector3) -> float:
	if not is_inside_tree():
		return NAN
	var q := PhysicsRayQueryParameters3D.create(p + Vector3(0.0, 0.7, 0.0), p - Vector3(0.0, 0.7, 0.0))
	q.hit_back_faces = false
	if sim_crowd != null and sim_crowd.get("_talk_hitbox_rids") is Array:
		q.exclude = sim_crowd.get("_talk_hitbox_rids")
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	return (hit["position"] as Vector3).y if not hit.is_empty() else NAN


var _trail_ends := Vector2.ZERO            # the ground at the northern trail's bridge's two ends


func _snap_vehicle_ground_y(pos: Vector3) -> float:
	# 1. Priory Forecourt, Mesa Cliff-Vault Freight Apron & East Forecourt Print Shop Apron (`z = 50..103.5`)
	if pos.x >= -33.2 and pos.x <= 32.0 and pos.z >= 77.5 and pos.z <= 103.5:
		return 4.52
	if pos.x > -28.0 and pos.x < -12.0 and pos.z < 78.0:
		return 4.52
	# 2. Masonry `SpringStreamBridge` Deck (`x in [-5.2, +5.2], z in [103.5, 166.5]`) — keeps cart wheels planted on the `4.55 m` bridge deck!
	if absf(pos.x) <= 5.2 and pos.z >= 103.5 and pos.z <= 166.5:
		if pos.z < 110.0:
			return lerpf(4.52, 4.55, (pos.z - 103.5) / 6.5)
		elif pos.z <= 154.0:
			return 4.55
		else:
			var y_south: float = _terrain_y_fast(pos.x, 166.5) if terrain != null else 2.82
			return lerpf(4.55, y_south, (pos.z - 154.0) / 12.5)
	if terrain != null and pos.y < 12.0:
		var y: float = _terrain_y_fast(pos.x, pos.z)
		if absf(pos.x - SkywatchTerrainFlora.N_BRIDGE_X) <= SkywatchTerrainFlora.N_BRIDGE_HALF_M and pos.z > 96.0 and pos.z < 138.0:
			if _trail_ends == Vector2.ZERO:
				_trail_ends = Vector2(terrain.height_at(SkywatchTerrainFlora.N_BRIDGE_X, SkywatchTerrainFlora.N_BRIDGE_Z[0]), terrain.height_at(SkywatchTerrainFlora.N_BRIDGE_X, SkywatchTerrainFlora.N_BRIDGE_Z[3]))
			y = maxf(y, SkywatchTerrainFlora.trail_bridge_y(pos.x, pos.z, _trail_ends))
		return y
	return pos.y


func _sample_vehicle_road_pitch(pos: Vector3, yaw_r: float) -> float:
	var fwd := Vector3(sin(yaw_r), 0.0, cos(yaw_r))
	var y_f: float = _snap_vehicle_ground_y(pos + fwd * 1.35)
	var y_b: float = _snap_vehicle_ground_y(pos - fwd * 1.35)
	return clampf(-atan2(y_f - y_b, 2.70), -0.26, 0.26)


## the yard a place's carts stand in: the freight apron for all that is up the Mesa (the nearest road to it is the undercroft's)
func _yard_of(pid: String) -> String:
	if pid == DOCK or not places.has(pid):
		return pid
	return DOCK if str(_generic_bay_frame(pid).get("road_id", "")).begins_with("undercroft") else pid


## whether a cart may be sent from `src` to `dst`: not to a yard with few bays (the freight apron, the windmill's roadside, the print
## shop's forecourt, the cedar camp, the inn by the highway, the yaks' corral) when as many are there, or on the way, as it holds (the
## handcarts that wait at the print shop have room there besides)
func _yard_open(ct: Dictionary, src: String, dst: String) -> bool:
	for yard: String in YARD_HOLDS:
		if _yard_of(src) != yard and _yard_of(dst) != yard:
			continue
		var n: int = 0
		for o: Dictionary in carts:
			if not is_same(o, ct) and (_yard_of(str(o.get("bay_pid", ""))) == yard or (str(o["state"]) == "to_pickup" and _yard_of(str(o["dst_id"])) == yard) or (_waits_to_leave(o) and _yard_of(str(o.get("place_id", ""))) == yard)):
				n += 1
		if n >= int(YARD_HOLDS[yard]):
			return false
	return true


func _depot_dock_slot(pid: String, slot_idx: int) -> Dictionary:
	pid = _yard_of(pid)
	var p: Vector3
	var yaw: float = 0.0
	if pid == DOCK:
		# the freight apron: two columns either side of an aisle, facing the dock (the caravan's lane is west of them)
		if slot_idx >= DOCK_BAYS:                  # (one that comes all the same: across the forecourt, by the print shop)
			p = Vector3(29.0, 4.52, 87.4 + float(slot_idx - DOCK_BAYS) * 6.2)
		else:
			p = Vector3(-21.2 if slot_idx % 2 == 0 else -12.4, 4.52, 86.8 + float(int(slot_idx / 2)) * 6.4)
		yaw = PI
	elif pid == "sw_caravanserai":
		# on the ring road north of where the caravans stand (the serai's own walls are west of x = 88),
		# staying well south of the north curtain wall (z = 168); then by the West Ring clear of the teamster serai
		p = Vector3(91.8, 2.8, 209.0 - float(slot_idx) * 7.0) if slot_idx < 5 else Vector3(-91.8, 2.8, 202.0 - float(slot_idx - 5) * 7.0 if slot_idx < 9 else 246.0 + float(slot_idx - 9) * 7.0)
	elif pid == "sw_serai_cart_yard":
		if slot_idx < 8:
			# East Ring outer shoulder abreast of the Caravanserai (7.0 m spacing so opposite headings clear nose-to-nose), south of north wall (z = 168)
			p = Vector3(100.5, 2.8, 227.6 - float(slot_idx) * 7.0)
		elif slot_idx < 17:
			# West Ring outer shoulder well clear of Crossing 5 (z = 276) and the north wall (z = 168)
			p = Vector3(-100.5, 2.8, 240.0 - float(slot_idx - 8) * 7.0)
		else:
			# overflow south of Crossing 5 on West Ring, clear of the south wall (z = 336)
			p = Vector3(-100.5, 2.8, 294.0 + float(slot_idx - 17) * 7.0)
		yaw = PI
	elif pid == "sw_almanac_print_shop":
		# East Forecourt Print Shop Apron bays clear of East Stair (x <= 9.7), print shop south wall (z = 82.4), and stepwell (x >= 33.4)
		# (two columns either side of an aisle; and what they do not hold, east of them)
		p = Vector3(13.3 + float(slot_idx % 2) * 8.8, 4.52, 86.8 + float(int(slot_idx / 2)) * 6.6) if slot_idx < 4 else Vector3(29.0, 4.52, 87.4 + float(slot_idx - 4) * 6.2)
		yaw = PI
	elif pid in ["sw_south_wayfarer_inn", "sw_kraal_wheelwright", "sw_salt_bond_booth", "sw_yak_switch_corral"]:
		var z_i: float
		if slot_idx < 3:
			z_i = (368.0 - float(slot_idx) * 7.0) if pid == "sw_kraal_wheelwright" else (354.0 + float(slot_idx) * 7.0)
		elif slot_idx == 3:
			z_i = 347.0
		else:
			z_i = 382.0 + float(slot_idx - 4) * 7.0
		p = Vector3(SkywatchTerrainFlora.highway_center_x(z_i) - 5.0, 2.2, z_i)
		yaw = atan2(SkywatchTerrainFlora.highway_center_x(z_i + 1.0) - SkywatchTerrainFlora.highway_center_x(z_i - 1.0), 2.0)
	elif pid == "sw_nw_cedar_camp":
		# (southward from the gate, for the gate tower stands north, as far as the canal; on the one side of its road and on the other)
		p = Vector3(-67.4 if slot_idx % 6 < 3 else -76.6, 2.45, 150.5 - float(slot_idx % 3) * 7.0)
	elif pid == "sw_town_windmill":
		# outside the west wall, on the west side of the mill road that comes down from the north-west corner
		var z_w: float = 175.0 - float(slot_idx % 2) * 6.8      # (the mill itself stands across the road's last metres)
		p = Vector3(_mill_road_x(z_w) + (-4.4 if slot_idx % 4 < 2 else 4.4), 2.5, z_w)
	else:
		var g: Dictionary = _generic_bay_frame(pid)
		# (a row on the door's side of the road, and then the other side)
		p = (g["road_p"] as Vector3) + (g["perp"] as Vector3) * (4.4 if slot_idx < BAY_ROW else -4.4) + (g["dir"] as Vector3) * (float(slot_idx % BAY_ROW) * 6.8)
		yaw = atan2((g["dir"] as Vector3).x, (g["dir"] as Vector3).z)
	p.y = _snap_vehicle_ground_y(p)
	return {"pos": p, "yaw": yaw}


func _evaluate_all_poses(motion_min: float) -> void:
	var outdoor_cnt: int = 0
	var used_bed_slots: Dictionary = {} # place_id -> PackedByteArray
	var social_at_place: Dictionary = {} # place_id -> Array[int]
	# a sleeper keeps the bed it lay down in: those already abed claim their own beds first, so one who comes to bed
	# later never turns another out of his (before, the beds were dealt again each frame in citizen order, and a sleeper
	# was moved to another bed up to 19 m off whenever one with a lower number lay down: the sim audit, C2)
	var kept_bed: Dictionary = {}       # citizen idx -> the bed slot it keeps
	for ci_k: int in range(citizens.size()):
		var ck: Dictionary = citizens[ci_k]
		var slot_k: int = int(ck.get("bed_slot", -1))
		if slot_k < 0:
			continue
		if str(ck["act"]) != "SLEEP" or str(ck.get("bed_pid", "")) != str(ck["place_id"]):
			ck.erase("bed_slot")              # up and about: the bed is no longer his
			ck.erase("to_bed")
			continue
		var bs_k: Array = (places[str(ck["place_id"])] as Dictionary).get("bed_spots", []) as Array
		if slot_k >= bs_k.size():
			continue
		if not used_bed_slots.has(str(ck["place_id"])):
			var ua_k := PackedByteArray()
			ua_k.resize(bs_k.size())
			used_bed_slots[str(ck["place_id"])] = ua_k
		var used_k: PackedByteArray = used_bed_slots[str(ck["place_id"])] as PackedByteArray
		if used_k[slot_k] == 0:
			used_k[slot_k] = 1
			used_bed_slots[str(ck["place_id"])] = used_k
			kept_bed[ci_k] = slot_k

	_leave_dyads(motion_min)
	for ci: int in range(citizens.size()):
		var c: Dictionary = citizens[ci]
		c["conv_partner_idx"] = -1
		c["conv_listener"] = false
		var t0: float = float(c["travel_start_min"])
		var t1: float = float(c["travel_end_min"])
		var pts: Array = c["path_pts"] as Array
		if motion_min < t1 and pts.size() >= 2 and t1 > t0 + 1e-4:
			var lane_off: float = (float(ci % 5) - 2.0) * 0.30
			# Phase C: Side-by-side `0.75 m` walking pairs when kin/friends walk toward the same venue!
			for td_w: Dictionary in (c["ties"] as Array):
				var nb_w: int = int(td_w["target_idx"])
				if nb_w >= 0 and nb_w < citizens.size() and str(td_w["kind"]) not in ["rival", "grudge"]:
					var cw: Dictionary = citizens[nb_w]
					if bool(cw["moving"]) and str(cw["place_id"]) == str(c["place_id"]):
						lane_off = -0.38 if ci < nb_w else 0.38
						break
			# (over to it at a quarter of its pace, but as it sets off, when it is on the middle of the way still)
			var lane_at: float = float(c.get("lane_at", -1.0))
			c["lane"] = move_toward(float(c["lane"]), lane_off, (motion_min - lane_at) * WALK_M_PER_MIN * 0.25) if lane_at >= t0 and lane_at <= motion_min else lane_off
			c["lane_at"] = motion_min
			_walk_place(c, motion_min, false)
			c["moving"] = motion_min >= t0 - 1e-4          # (not yet set off: standing where the walk begins)
			c["hidden"] = false
			outdoor_cnt += 1
		else:
			var pid: String = str(c["place_id"])
			var p: Dictionary = places[pid] as Dictionary
			var sp: Vector3 = c["spot"] as Vector3
			var act_s: String = str(c["act"])
			if act_s == "SLEEP":
				var bspots: Array = p.get("bed_spots", []) as Array
				var claimed_slot: int = int(kept_bed.get(ci, -1))
				if claimed_slot < 0 and not bspots.is_empty():
					if not used_bed_slots.has(pid):
						var u_arr := PackedByteArray()
						u_arr.resize(bspots.size())
						used_bed_slots[pid] = u_arr
					var used_arr: PackedByteArray = used_bed_slots[pid] as PackedByteArray
					var pref_i: int = int(c.get("bed_slot_pref", -1))
					if pref_i >= 0 and pref_i < bspots.size() and used_arr[pref_i] == 0:
						claimed_slot = pref_i
					else:
						var base_bi: int = posmod(int(c["idx"]), bspots.size())
						for step_b: int in range(bspots.size()):
							var try_bi: int = (base_bi + step_b) % bspots.size()
							if used_arr[try_bi] == 0:
								claimed_slot = try_bi
								break
					if claimed_slot >= 0:
						used_arr[claimed_slot] = 1
						used_bed_slots[pid] = used_arr
				if claimed_slot >= 0:
					c["bed_slot"] = claimed_slot
					c["bed_pid"] = pid
					var bs: Array = bspots[claimed_slot] as Array
					# a bed newly claimed some way from where the walk ended: walked to (it was set on it at once, up to
					# 36 m off and a floor up: hidden by the old pace's teleport bound, RECONCILE step 2). The bed is held
					# for it on the way (to_bed)
					var d_bed: float = (c["pos"] as Vector3).distance_to(bs[0] as Vector3)
					if not kept_bed.has(ci) and d_bed > 1.0 and not bool(c.get("to_bed", false)):
						var pb: Array[Vector3] = [c["pos"] as Vector3, bs[0] as Vector3]
						var sb: Array[bool] = [false, false]
						var cb := PackedFloat32Array([0.0, d_bed])
						c["path_pts"] = pb
						c["path_snaps"] = sb
						c["path_cum"] = cb
						c["path_total_m"] = d_bed
						c["path_side"] = PackedVector3Array([Vector3.ZERO, Vector3.ZERO])
						c["path_legs"] = {}
						c["lane_from_m"] = 0.0
						c["lane_to_m"] = 0.0
						c["travel_start_min"] = motion_min
						c["travel_end_min"] = motion_min + d_bed / WALK_M_PER_MIN
						c["to_bed"] = true
						c["moving"] = true
						c["hidden"] = false
						outdoor_cnt += 1
						continue
					c.erase("to_bed")
					c["pos"] = bs[0] as Vector3
					c["yaw"] = float(bs[1])
					c["exact_y"] = true
					c["moving"] = false
					c["hidden"] = false
					outdoor_cnt += 1
				else:
					c["pos"] = sp
					c["moving"] = false
					c["hidden"] = true
				continue

			var is_ind: bool = bool(p["indoor"]) and not bool(p["walkable_interior"])
			var hide_inside: bool = (not bool(c.get("is_hero", false))) and is_ind and (str(p["kind"]) == "home" and int(c["idx"]) % 3 != 0)
			if str(c.get("porter_cargo_good", "")) != "":
				c["stands_from"] = motion_min                  # (he has set his load down by him: he stays there, and sways on from there once it is gone)
			var wp: Vector3 = sp + _sway(c, motion_min)
			if terrain != null and (not bool(c.get("exact_y", false))) and (not bool(p.get("subterranean", false))) and (not bool(p["indoor"])) and wp.y < 12.0 and str(p["kind"]) != "field":
				wp.y = _terrain_y_fast(wp.x, wp.z)
			c["pos"] = wp
			var center_p: Vector3 = (c["look_target"] as Vector3) if bool(c.get("has_look_target", false)) else (p["pos"] as Vector3)
			var to_c: Vector3 = center_p - wp
			c["yaw"] = atan2(to_c.x, to_c.z) if Vector2(to_c.x, to_c.z).length_squared() > 0.04 else float(c["yaw"])
			c["moving"] = false
			c["hidden"] = hide_inside
			if not hide_inside:
				outdoor_cnt += 1
				if act_s in ["SOCIALIZE", "RELAX"] and not bool(c.get("exact_spot", false)) and not bool(c.get("is_hero", false)):
					if not social_at_place.has(pid):
						social_at_place[pid] = []
					(social_at_place[pid] as Array).append(ci)

	# Phase C: face-to-face conversations, 1.15 m apart, among those at a place to socialize or relax. A pair, once met,
	# keeps its partner and its two spots as long as both stay (`dyad`: partner, place, spot, yaw); a new pair meets where
	# the first of them stands, and the other walks up to them (`from`, `t0`, `t1`). Those above in the list who had a pair
	# that is over stand where it left them (_leave_dyads)
	for pid_dy_v: Variant in social_at_place.keys():
		var arr_dy: Array = social_at_place[pid_dy_v] as Array
		var pid_dy: String = str(pid_dy_v)
		for i_d: int in range(arr_dy.size()):
			var a_ci: int = int(arr_dy[i_d])
			var ca: Dictionary = citizens[a_ci]
			if ca.has("dyad"):
				if a_ci < int(ca["dyad"]["with"]):
					_dyad_pose(a_ci, int(ca["dyad"]["with"]), motion_min)
				continue
			var chosen_b: int = -1
			for j_d: int in range(i_d + 1, arr_dy.size()):
				var b_ci: int = int(arr_dy[j_d])
				if citizens[b_ci].has("dyad"):
					continue
				if ((ca["pos"] as Vector3).distance_to(citizens[b_ci]["pos"] as Vector3)) > DYAD_REACH_M:
					continue                    # (only those near enough to step up to each other)
				if _has_social_tie(a_ci, b_ci):
					chosen_b = b_ci
					break
				if chosen_b < 0:
					chosen_b = b_ci
			if chosen_b >= 0:
				var pa_d: Vector3 = ca["pos"] as Vector3
				var from_b: Vector3 = citizens[chosen_b]["pos"] as Vector3
				var to_b: Vector3 = from_b - pa_d
				to_b.y = 0.0
				var ang_d: float = float((a_ci + chosen_b) % 12) * (TAU / 12.0)
				var dir_d: Vector3 = _free_side(arr_dy, a_ci, chosen_b, to_b.normalized() if to_b.length() > 0.05 else Vector3(cos(ang_d), 0.0, sin(ang_d)))
				var pb_d: Vector3 = pa_d + dir_d * DYAD_M
				var p_dy: Dictionary = places[pid_dy] as Dictionary
				if terrain != null and (not bool(p_dy["indoor"])) and pa_d.y < 12.0:
					pb_d.y = _terrain_y_fast(pb_d.x, pb_d.z)
				else:
					pb_d.y = pa_d.y
				ca["dyad"] = {"with": chosen_b, "place": pid_dy, "pos": pa_d, "yaw": atan2(dir_d.x, dir_d.z)}
				citizens[chosen_b]["dyad"] = {"with": a_ci, "place": pid_dy, "pos": pb_d, "yaw": atan2(-dir_d.x, -dir_d.z),
					"from": from_b, "t0": motion_min, "t1": motion_min + from_b.distance_to(pb_d) / WALK_M_PER_MIN}
				_dyad_pose(a_ci, chosen_b, motion_min)

	# two porters with a crate. First the mate walks to the crate's rear end while the lead stands by it and the crate
	# stays on the ground; then the two lift it; then they walk, the mate the crate's length behind the lead (the front
	# end) and facing the way they go; where they stop it is set down between them.
	for th_v: Variant in team_hauls:
		var th: Dictionary = th_v
		var la: Dictionary = citizens[int(th["lead"])]
		var ma: Dictionary = citizens[int(th["mate"])]
		if str(la["place_id"]) != str(ma["place_id"]):
			th["carried"] = false
			continue
		if not bool(th["synced"]) and (la["path_pts"] as Array).size() >= 1 and float(la["travel_start_min"]) >= float(th["t_start"]) - 1e-4:
			# the mate goes the lead's way, at the lead's times
			for key: String in ["path_pts", "path_snaps", "path_cum", "path_total_m", "path_side", "path_legs", "lane_from_m", "lane_to_m", "travel_start_min", "travel_end_min", "task_end_min"]:
				ma[key] = la[key]
			th["synced"] = true
		var rear: Vector3 = _team_rear(th, motion_min, false)
		var hands_on_at: float = float(th["depart"]) - TEAM_LIFT_MIN
		ma["hidden"] = bool(la["hidden"])
		if motion_min < hands_on_at:
			var way_g: Array = (th["gather_way"] as Array)[0]
			var way_m: PackedFloat32Array = (th["gather_way"] as Array)[2]
			way_g[-1] = rear
			var u_g: float = clampf((motion_min - float(th["t_start"])) / maxf(1e-4, hands_on_at - float(th["t_start"])), 0.0, 1.0)
			var there: Dictionary = _sample_polyline_pose(way_g, (th["gather_way"] as Array)[1] as Array, way_m, way_m[-1], u_g)
			ma["pos"] = there["pos"]
			ma["moving"] = u_g < 1.0 and (way_g[0] as Vector3).distance_to(rear) > 0.2
			ma["yaw"] = float(there["yaw"]) if bool(ma["moving"]) else float(la["yaw"])
			th["carried"] = false
		else:
			ma["pos"] = rear
			ma["yaw"] = float(la["yaw"])
			ma["moving"] = bool(la["moving"])
			# up it comes while they stand with their hands on it; it is carried while they walk; set down where they stop
			th["carried"] = bool(la["moving"]) or motion_min < float(th["depart"]) + 0.02

	# what is drawn never outruns a walk: every pass above says where each wants to be; the mover takes them there
	# (RECONCILE step 2a). A catch-up is counted: a rule above put someone somewhere with no way
	var walk_mm: float = KMover.m_min("walk")
	for c_mv: Dictionary in citizens:
		var r_mv: Dictionary = KMover.follow(c_mv, c_mv["pos"] as Vector3, motion_min, walk_mm, mover_book)
		if bool(r_mv["moving"]):
			var to_mv: Vector3 = (c_mv["pos"] as Vector3) - (r_mv["pos"] as Vector3)
			c_mv["pos"] = r_mv["pos"]
			c_mv["moving"] = true
			if Vector2(to_mv.x, to_mv.z).length_squared() > 0.01:
				c_mv["yaw"] = atan2(to_mv.x, to_mv.z)
	metrics["active_outdoor"] = outdoor_cnt

	# 1. A cart is on its way (in its lane on the road, on the way itself into and out of its bay), or in its bay. One that
	#    would drive into another waits: nothing on wheels is ever moved aside
	_drive_to(motion_min)
	for ct: Dictionary in carts:
		var cp: Array = _cart_pose(ct, motion_min)
		ct["pos"] = cp[0]
		ct["yaw"] = cp[1]
		ct["moving"] = cp[2]                           # (not yet set off: standing in its bay, where the way begins)

	# 2. A caravan's wagons follow one another along its way; come to its lane's end they stand where they stopped
	for cv: Dictionary in caravans:
		if not bool(cv["visible"]):
			cv["wagon_poses"] = []
			continue
		_put_wagons(cv, motion_min)

	# a cart is drawn no faster than it drives (the mover, as the citizens above)
	var cart_mm: float = KMover.m_min("cart")
	for ct_mv: Dictionary in carts:
		ct_mv["mv_want"] = ct_mv["pos"]          # (kept: a hand-over waits till the drawn cart is there, _cart_at_want)
		var rc_mv: Dictionary = KMover.follow(ct_mv, ct_mv["pos"] as Vector3, motion_min, cart_mm, mover_book)
		if bool(rc_mv["moving"]):
			ct_mv["pos"] = rc_mv["pos"]
			ct_mv["moving"] = true
	metrics["mover"] = KMover.report(mover_book)
	_evaluate_visitor_poses(motion_min)


## how far one who stands about somewhere is from the middle of it (`spot`): it sways round it, from where its walk ended
func _sway(c: Dictionary, t: float) -> Vector3:
	if bool(c.get("exact_spot", false)) or str(c["act"]) == "SLEEP":
		return Vector3.ZERO
	var ph: float = (t - float(c.get("stands_from", 0.0))) * SWAY_PER_MIN + float(c["seed"]) * 0.17
	var r: float = 0.85 if str(c["act"]) == "WORK" else 0.68
	return Vector3(cos(ph) * r, 0.0, sin(ph * 1.3) * r)


## the middle to stand about so that one is at `at` now
func _centre_for(c: Dictionary, at: Vector3, t: float) -> Vector3:
	return at - _sway(c, t)


## whether one stands at its place now to talk to others there
func _is_sociable(c: Dictionary, t: float) -> bool:
	return str(c["act"]) in ["SOCIALIZE", "RELAX"] and not bool(c.get("exact_spot", false)) and not bool(c.get("is_hero", false)) \
		and not (t < float(c["travel_end_min"]) and (c["path_pts"] as Array).size() >= 2)


## the pairs of whom one has gone, or taken up something else, are over: who stays stands about where that left them (before,
## it was back on its own spot at once; and two who came back to a place later were set on the spots of their last talk there)
func _leave_dyads(t: float) -> void:
	var over: Array[Dictionary] = []
	for c: Dictionary in citizens:
		if not c.has("dyad"):
			continue
		var d: Dictionary = c["dyad"]
		var o: Dictionary = citizens[int(d["with"])]
		if not (_is_sociable(c, t) and _is_sociable(o, t) and str(c["place_id"]) == str(d["place"]) and str(o["place_id"]) == str(d["place"])
				and o.has("dyad") and int(o["dyad"]["with"]) == int(c["idx"])):
			over.append(c)
	for c: Dictionary in over:
		if _is_sociable(c, t) and str(c["place_id"]) == str(c["dyad"]["place"]):
			c["spot"] = _centre_for(c, _dyad_place(c["dyad"], t), t)
		c.erase("dyad")


## where one of a pair is: at its spot, or on its way up to the other
func _dyad_place(d: Dictionary, t: float) -> Vector3:
	if not d.has("from") or t >= float(d["t1"]):
		return d["pos"]
	return (d["from"] as Vector3).lerp(d["pos"], clampf((t - float(d["t0"])) / (float(d["t1"]) - float(d["t0"])), 0.0, 1.0))


## the side of the first of a new pair on which the other is to stand: the nearest to where it comes from with nobody there
func _free_side(here: Array, a_ci: int, b_ci: int, dir: Vector3) -> Vector3:
	var pa: Vector3 = citizens[a_ci]["pos"]
	for turn: float in [0.0, 0.6, -0.6, 1.2, -1.2, 1.9, -1.9, 2.6, -2.6]:
		var way: Vector3 = dir.rotated(Vector3.UP, turn)
		var at: Vector3 = pa + way * DYAD_M
		var free := true
		for o_v: Variant in here:
			var o: Dictionary = citizens[int(o_v)]
			if int(o_v) != a_ci and int(o_v) != b_ci and (o["pos"] as Vector3).distance_to(at) < 0.6:
				free = false
				break
		if free:
			return way
	return dir


## two citizens in conversation, at their pair's spots, facing each other, taking turns to speak; or the one on its way up to
## the other, who waits
func _dyad_pose(a_ci: int, b_ci: int, motion_min: float) -> void:
	var talks := true
	for ci: int in [a_ci, b_ci]:
		var c: Dictionary = citizens[ci]
		var d: Dictionary = c["dyad"]
		c["pos"] = _dyad_place(d, motion_min)
		c["yaw"] = float(d["yaw"])
		if d.has("from") and motion_min < float(d["t1"]):
			talks = false
			var way: Vector3 = (d["pos"] as Vector3) - (d["from"] as Vector3)
			if Vector2(way.x, way.z).length() > 0.25:
				c["moving"] = true
				c["on_way"] = null
				c["yaw"] = atan2(way.x, way.z)
	if not talks:
		return
	var a_speaks: bool = (int(floorf(motion_min / TALK_TURN_MIN)) + a_ci) % 2 == 0
	citizens[a_ci]["conv_partner_idx"] = b_ci
	citizens[b_ci]["conv_partner_idx"] = a_ci
	citizens[a_ci]["conv_listener"] = not a_speaks
	citizens[b_ci]["conv_listener"] = a_speaks


## whether a cart or caravan is on its way at `t`
func _on_way(v: Dictionary, t: float) -> bool:
	return t < float(v.get("arrive_min", v["travel_end_min"])) and (v["path_pts"] as Array).size() >= 2 and float(v.get("arrive_min", v["travel_end_min"])) > float(v["travel_start_min"]) + 1e-4


## where a cart is at `t`: [pos, yaw, whether it drives]
func _cart_pose(ct: Dictionary, t: float) -> Array:
	if _on_way(ct, t):
		var tot: float = maxf(0.1, float(ct["path_total_m"]))
		var t0: float = ct["travel_start_min"]
		var u: float = clampf((t - t0) / (float(ct["arrive_min"]) - t0), 0.0, 1.0)
		var at: Dictionary = _way_pose(ct, u * tot)
		return [at["pos"], at["yaw"], t >= t0 - 1e-4]
	var pid: String = str(ct.get("bay_pid", ct.get("place_id", "")))
	var slot: Dictionary = _depot_dock_slot(pid if places.has(pid) else "sw_caravanserai", _cart_bay(ct, pid if places.has(pid) else "sw_caravanserai"))
	return [slot["pos"], float(ct.get("park_yaw", slot["yaw"])), false]


## how far a cart is along its way at `t`
static func _cart_m(ct: Dictionary, t: float) -> float:
	return float(ct["path_total_m"]) * clampf((t - float(ct["travel_start_min"])) / maxf(0.01, float(ct["arrive_min"]) - float(ct["travel_start_min"])), 0.0, 1.0)


## how far its first wagon is along its way at `t`
func _caravan_m(cv: Dictionary, t: float) -> float:
	return float(cv["head_m"]) + CARAVAN_M_PER_MIN * (t - float(cv["travel_start_min"]))


## how far wagon `k` of a caravan drives behind the next before it (0: it is the first)
func _wagon_gap(cv: Dictionary, k: int) -> float:
	var next: int = k + (1 if bool(cv["tail_first"]) else -1)
	return float(cv["behind_m"][k]) - float(cv["behind_m"][next]) if next >= 0 and next < CARAVAN_WAGONS else 0.0


## where a caravan's wagons are at `t`
func _wagon_poses(cv: Dictionary, t: float) -> Array:
	var out: Array = []
	if _on_way(cv, t):
		var m: float = _caravan_m(cv, t)
		for k: int in CARAVAN_WAGONS:
			out.append(_way_pose(cv["ways"][k], m - float(cv["behind_m"][k])))
	elif cv.has("park_poses") and str(cv["state"]) in ["inbound", "trading"]:
		return cv["park_poses"]
	else:
		return cv.get("wagon_poses", [])
	return out


## the carts that are put on the road part way along (the clock was set) are put where nothing else is: elsewhere on their way, or
## still in their bay
func _spread_carts() -> void:
	var at: Array = []
	for cv: Dictionary in caravans:
		if bool(cv["visible"]):
			for w: Dictionary in _wagon_poses(cv, sim_minute):
				at.append([w["pos"], w["yaw"]])
	for ct: Dictionary in carts:
		if not _on_way(ct, sim_minute):
			at.append(_cart_pose(ct, sim_minute))
	for ct: Dictionary in carts:
		if not _on_way(ct, sim_minute):
			continue
		var span: float = float(ct["arrive_min"]) - float(ct["travel_start_min"])
		var part: float = (sim_minute - float(ct["travel_start_min"])) / span
		for go: int in 13:
			var gone: float = fposmod(part + float(go) * 0.077, 0.92) if go < 12 else 0.0
			ct["travel_start_min"] = sim_minute - span * gone
			ct["arrive_min"] = float(ct["travel_start_min"]) + span
			ct["travel_end_min"] = ct["arrive_min"]
			var pose: Array = _cart_pose(ct, sim_minute)
			if _crossing_on(pose[0], pose[1]) < 0 and at.all(func(o: Array) -> bool: return _veh_gap(o[0], o[1], pose[0], pose[1]) > VEH_CLEAR_M + 1.0):
				break
		at.append(_cart_pose(ct, sim_minute))


## the traffic, from where it was last worked out to `until`: a cart that would come too near another vehicle in its way stands
## and waits, and so does a caravan; what it waits is put on the times of its way, and so it is later where it goes
func _drive_to(until: float) -> void:
	if _drive_min > until or until - _drive_min > DRIVE_JUMP_MIN:
		_drive_min = until
	while _drive_min < until - 1e-6:
		var h: float = minf(DRIVE_STEP_MIN, until - _drive_min)
		var t: float = _drive_min + h
		var drawn: float = clampf(_drawn_min, _drive_min, t)      # (one that begins to wait stands where it was last drawn, not a hand's breadth back)
		var at: Array = []                          # everything on wheels: [pos, yaw, whether it drives, the caravan it is of or -1, the crossing it is on or -1, whether it is on its way]
		for ct: Dictionary in carts:
			var pose: Array = _cart_pose(ct, _drive_min)
			pose[2] = pose[2] and float(ct.get("held_min", 0.0)) == 0.0
			var out: bool = _on_way(ct, _drive_min) and _drive_min > float(ct["travel_start_min"])
			at.append(pose + [-1, _cart_on(ct, pose[0], pose[1], _drive_min) if out else -1, out])
		for vi: int in caravans.size():
			if bool(caravans[vi]["visible"]):
				var goes: bool = _on_way(caravans[vi], _drive_min) and float(caravans[vi].get("held_min", 0.0)) == 0.0
				for w: Dictionary in _wagon_poses(caravans[vi], _drive_min):
					at.append([w["pos"], w["yaw"], goes, vi, _crossing_on(w["pos"], w["yaw"]) if _on_way(caravans[vi], _drive_min) else -1, _on_way(caravans[vi], _drive_min)])
		# a caravan has the right of way: the road between its wagons, and a wagon's length and more before it, is taken too
		var real: int = at.size()
		for vi: int in caravans.size():
			# (not by one that is still to set out: it waits itself till that road is clear)
			if bool(caravans[vi]["visible"]) and _on_way(caravans[vi], _drive_min) and not (caravans[vi].has("out_box") and not _begun(caravans[vi])):
				var cv: Dictionary = caravans[vi]
				for k: int in CARAVAN_WAGONS:
					# (from the mesa's dock they drive twice as far apart as others: all of that road, or somebody comes in between)
					var gap: float = _wagon_gap(cv, k)
					for ahead: int in range(1, maxi(3, int(gap / WAGON_LOOK_M))):
						var w: Dictionary = _way_pose(cv["ways"][k], _caravan_m(cv, _drive_min) - float(cv["behind_m"][k]) + WAGON_LOOK_M * float(ahead))
						at.append([w["pos"], w["yaw"], float(cv.get("held_min", 0.0)) == 0.0, vi, _crossing_at(w["pos"]), true, gap > 0.0])
		_arcs.clear()
		for ki: int in carts.size():
			if at[ki][5]:
				var arc: Array = _arc_of(carts[ki])
				if not arc.is_empty():
					_arcs[ki] = arc
		var k0: int = carts.size()
		for vi: int in caravans.size():
			var cv: Dictionary = caravans[vi]
			if not bool(cv["visible"]):
				continue
			var n: int = _wagon_poses(cv, _drive_min).size()
			if _on_way(cv, t):
				var to: Array = _wagon_poses(cv, t)
				var stop := false
				var by: Dictionary = {}
				for k: int in n:
					stop = stop or _in_the_way(at, real, k0 + k, to[k]["pos"], to[k]["yaw"], vi, float(cv.get("held_min", 0.0)))
					by.merge(_by)
				var held_v: bool = float(cv.get("held_min", 0.0)) > 0.0
				if _waits(cv, stop, h, by):
					for key: String in ["travel_start_min", "travel_end_min", "arrive_min"]:
						cv[key] = float(cv[key]) + (h if held_v else t - drawn)
				else:
					for k: int in n:
						at[k0 + k] = [to[k]["pos"], to[k]["yaw"], true, vi, _crossing_on(to[k]["pos"], to[k]["yaw"]), true]
			k0 += n
		for ki: int in carts.size():
			var ct: Dictionary = carts[ki]
			if t <= float(ct["travel_start_min"]) or not _on_way(ct, _drive_min):
				continue
			var to: Array = _cart_pose(ct, t)
			var held_c: bool = float(ct.get("held_min", 0.0)) > 0.0
			if _waits(ct, _in_the_way(at, real, ki, to[0], to[1], -1, float(ct.get("held_min", 0.0))), h, _by):
				# (one that has not set out yet does not by a part of a step either)
				var late: float = t - float(ct["travel_start_min"]) if float(ct["travel_start_min"]) >= _drive_min - DRIVE_STEP_MIN * 0.5 else h if held_c else t - drawn
				for key: String in ["travel_start_min", "travel_end_min", "arrive_min"]:
					ct[key] = float(ct[key]) + late
			else:
				at[ki] = to + [-1, _cart_on(ct, to[0], to[1], t), true]
		_drive_min = t


## the crossing a vehicle at `p` is on, its beast's breast counted, or -1: who waits before one has not that in the way of who comes round
## it. A caravan's wagons come round wide, and so one waits WAGON_ROUND_M further back where caravans turn off
func _crossing_on(p: Vector3, yaw: float) -> int:
	var k: int = _crossing_at(p)
	var fore := Vector3(SkywatchTracks.fore(yaw).x, 0.0, SkywatchTracks.fore(yaw).y)
	if k < 0:
		k = _crossing_at(p + fore * VEH_FORE_M)
	if k < 0:
		k = _crossing_at(p + fore * (VEH_FORE_M + WAGON_ROUND_M))
		if k >= 0 and not _caravans_round(k):
			k = -1
	return k


## the crossing a cart at `p` is on at `t`. One that comes out of its bay right before a crossing has it from when it sets out (it looked:
## _cart_comes), and does not stop for it across the road; and one that turns into a bay beside a crossing is not on it because its nose is
## towards it. (It waited for the one on the crossing, and that one for it.)
func _cart_on(ct: Dictionary, p: Vector3, yaw: float, t: float) -> int:
	var track: Dictionary = ct["track"]
	var m: float = _cart_m(ct, t)
	var total: float = float(ct["path_total_m"])
	var in_m: float = float(track.get("in_m", 0.0))
	if in_m > 0.0 and m > total - in_m:
		var k_in: int = _crossing_at(p)
		if k_in >= 0:
			return k_in
		if not track.has("in_k"):
			var found_in: int = -1
			var d_in: float = maxf(0.0, total - in_m)
			while d_in <= total + 1e-4:
				var pi: Array = SkywatchTracks.pose(track, minf(total, d_in))
				var ki: int = _crossing_at(pi[0])
				if ki >= 0:
					found_in = ki
					break
				d_in += 1.2
			track["in_k"] = found_in
		return int(track["in_k"])
	var k: int = _crossing_on(p, yaw)
	if k < 0 and m < float(track.get("out_m", 0.0)):
		if not track.has("out_k"):
			var out_m_k: float = float(track["out_m"])
			var found_out: int = -1
			for d_out: float in [out_m_k, minf(total, out_m_k + 4.5)]:
				var out_p: Array = SkywatchTracks.pose(track, d_out)
				var ko: int = _crossing_on(out_p[0], out_p[1])
				if ko >= 0:
					found_out = ko
					break
			track["out_k"] = found_out
		k = track["out_k"]
	return k


## whether any caravan turns off at crossing `k` on its way in or out: by the roads they have, not by who is on them now. (Asked of those on
## their way, a crossing grew by those 3 m under a cart that stood waiting before it, as another caravan set out: it was "on" the crossing then,
## drove on in among the wagons of the one that was passing, and neither came off it again; by evening every road in town stood full)
func _caravans_round(k: int) -> bool:
	if not _round_at.has(k):
		_round_at[k] = range(caravans.size()).any(func(vi: int) -> bool:
			var way_in: Array = []
			way_in.append_array(_caravan_road(vi))
			var lane: Array = _caravan_lane(vi)["way"]
			var way_out: Array = _caravan_out(str(caravans[vi]["depot_id"]), lane[-1])
			var back: Array = way_in.duplicate()
			back.reverse()
			way_out.append_array(back)
			way_in.append_array(lane)
			return _turns_at({"turns": {}, "path_pts": way_in}, k) or _turns_at({"turns": {}, "path_pts": way_out}, k))
	return _round_at[k]


## the crossing of roads `p` is on (its number among them), or -1
func _crossing_at(p: Vector3) -> int:
	if _crossings.is_empty():
		_crossings.append(Vector2(-17.2, 100.6))       # (the freight apron, and its mouth, is one too)
		_crossings.append(Vector2(0.0, 98.3))          # (and where its road leaves the Mesa road)
		for id: String in nav_nodes:
			var n: Dictionary = nav_nodes[id]
			if (n["edges"] as Array).filter(func(e: Dictionary) -> bool: return bool(e["road"])).size() >= 3:
				_crossings.append(Vector2(n["pos"].x, n["pos"].z))
	if p.y > 4.0 and p.y < 6.0 and p.x > -33.0 and p.x < -10.0 and p.z > 80.0 and p.z < 105.0:
		return 0
	for k: int in _crossings.size():
		if absf(p.x - _crossings[k].x) < CROSSING_M and absf(p.z - _crossings[k].y) < CROSSING_M:
			return k
	return -1


## whether one waits, for something is in its way (counted: how long carts wait, and how long they squeeze by one another). What it
## squeezes by (`by`) it goes on by till it is clear of it, and does not wait as long again after one step, beside it
func _waits(v: Dictionary, stop: bool, h: float, by: Dictionary) -> bool:
	if stop:
		v["held_min"] = float(v.get("held_min", 0.0)) + h
		metrics["carts_held_min"] = float(metrics.get("carts_held_min", 0.0)) + h
	else:
		v["held_min"] = 0.0
		v["by"] = by
		if not by.is_empty():
			metrics["carts_by_min"] = float(metrics.get("carts_by_min", 0.0)) + h
	return stop


## whether cart `i`, or caravan `vi`, is on its way to the freight apron
func _to_apron(i: int, vi: int) -> bool:
	if vi >= 0:
		return str(caravans[vi]["depot_id"]) == DOCK and str(caravans[vi]["state"]) == "inbound"
	return _yard_of(str(carts[i].get("bay_pid", ""))) == DOCK


## whether a vehicle's way turns off at crossing `k`, or begins or ends there
func _turns_at(v: Dictionary, k: int) -> bool:
	var known: Dictionary = v["turns"]
	if not known.has(k):
		var pts: Array = v["path_pts"]
		known[k] = _crossing_at(pts[0]) == k or _crossing_at(pts[-1]) == k
		for n: int in range(1, pts.size() - 1):
			if _crossing_at(pts[n]) == k and ((pts[n] as Vector3) - pts[n - 1]).normalized().dot(((pts[n + 1] as Vector3) - pts[n]).normalized()) < 0.8:
				known[k] = true
	return known[k]


## whether `a`, a cart or a caravan, may go over crossing `k` while `b` is on it: nowhere does its way come near what `b` still has before it
## there (one turns off to its own side of the road, say, and the other goes the other way; or `b` is by the place where their ways cross)
func _ways_clear(a: Dictionary, b: Dictionary, k: int) -> bool:
	var gone: float = _cart_m(b, _drive_min) - 1.2 if b.has("track") else -1.0      # (of a caravan more wagons follow)
	for ta: Dictionary in _tracks_of(a):
		for tb: Dictionary in _tracks_of(b):
			for pb: Array in _way_over(tb, k):
				if pb[2] >= gone and _way_over(ta, k).any(func(pa: Array) -> bool: return _veh_gap(pa[0], pa[1], pb[0], pb[1]) < VEH_CLEAR_M + 0.3):
					return false
	return true


## the way of a cart, or those of a caravan's first wagon and its last
static func _tracks_of(v: Dictionary) -> Array:
	return [v["track"]] if v.has("track") else [v["ways"][0]["track"], v["ways"][-1]["track"]]


## where a way goes while it is on crossing `k`: [pos, yaw, so far along] every so far (kept with the way)
func _way_over(track: Dictionary, k: int) -> Array:
	var over: Dictionary = track.get_or_add("over", {})
	if over.is_empty():
		var cum: PackedFloat32Array = track["cum"]
		var total: float = cum[-1] if cum.size() > 1 else 0.0
		for n: int in ceili(total / 1.2) + 1:
			var m: float = minf(total, 1.2 * float(n))
			var at: Array = SkywatchTracks.pose(track, m)
			(over.get_or_add(_crossing_on(at[0], at[1]), []) as Array).append([at[0], at[1], m])
	return over.get(k, [])


## whether vehicle `i` of `at` keeps off crossing `k` for now. Those that go the same way follow each other over it, and those that
## meet pass each other if neither turns off, or their ways keep clear of each other; on the freight apron one drives at a time, for
## there is one way in between its bays
func _crossing_taken(at: Array, real: int, i: int, k: int, p: Vector3, yaw: float, vi: int) -> bool:
	var turns: bool = _turns_at(carts[i] if vi < 0 else caravans[vi]["ways"][0], k)
	var to_apron: bool = _to_apron(i, vi)
	for o: int in at.size():
		var ok: int = at[o][4]
		var vo: int = at[o][3]
		if o == i or ok < 0 or (vi >= 0 and vo == vi):
			continue
		if o >= real and not at[o][6] and ((vi >= 0 and vo > vi) or (k == 1 and _to_apron(o, vo))):
			continue                                   # (of two caravans that come up to it the earlier in the list goes first; and one bound for the apron waits itself)
		if (ok == 0 and k == 0) or (k == 1 and to_apron and ok <= 1):
			return true                                # (who is bound for the apron waits before the Mesa road till all is clear)
		if k == 0 and ok == 1 and not to_apron and _to_apron(o, vo):
			return true                                # (and who is in a bay there lets the one that comes in go first)
		if ok != k:
			continue
		var same: float = cos(float(at[o][1]) - yaw)
		if same < 0.7 and (same > -0.7 or turns or _turns_at(carts[o] if vo < 0 else caravans[vo]["ways"][0], k)):
			if k <= 1 or not _ways_clear(carts[i] if vi < 0 else caravans[vi], carts[o] if vo < 0 else caravans[vo], k):
				return true
	return false


## whether vehicle `i`, gone on to `p`, keeps out of a stretch where a caravan's wagons come round on to the road: a cart that is on
## it drives on off it, none comes on to it till the last wagon is out, and the first wagon waits till it is clear
func _out_taken(at: Array, i: int, p: Vector3, yaw: float, vi: int, setting_off: bool) -> bool:
	var fore: Vector2 = SkywatchTracks.fore(yaw) * VEH_FORE_M
	for vo: int in caravans.size():
		var cv: Dictionary = caravans[vo]
		if not cv.has("out_box") or not bool(cv["visible"]) or not _on_way(cv, _drive_min):
			continue
		var box: Rect2 = cv["out_box"]
		var gone: float = CARAVAN_M_PER_MIN * (_drive_min - float(cv["travel_start_min"]))
		if not _begun(cv) and _caravan_goes_by(vo):
			if vi == vo:
				return true
			continue                                   # (it waits itself for that one, and holds nobody up meanwhile)
		if vi == vo:
			if not _begun(cv):
				for k: int in carts.size():
					var q := Vector2(at[k][0].x, at[k][0].z)
					if at[k][5] and (box.has_point(q) or box.has_point(q + SkywatchTracks.fore(at[k][1]) * VEH_FORE_M) or (int(at[k][4]) >= 0 and _soon_in(k, box))):
						return true
		elif gone < float(cv["behind_m"][0]) + OUT_M and box.has_point(Vector2(p.x, p.z) + fore):
			if setting_off or (int(at[i][4]) < 0 and not box.has_point(Vector2(at[i][0].x, at[i][0].z) + SkywatchTracks.fore(at[i][1]) * VEH_FORE_M)):
				# (but while one still stands on a crossing behind it, on its way here, the caravan has not begun: that one must get off)
				if setting_off or _begun(cv) or not range(carts.size()).any(func(k: int) -> bool: return at[k][5] and int(at[k][4]) >= 0 and _soon_in(k, box)):
					return true
		elif vi < 0 and gone < float(cv["behind_m"][0]) + OUT_M and int(at[i][4]) < 0 and _crossing_on(p, yaw) >= 0 and _soon_in(i, box):
			return true                                # (it waits before a crossing, not on it)
	return false


## whether a caravan has begun to drive, not only been told to
func _begun(cv: Dictionary) -> bool:
	return _drive_min - float(cv["travel_start_min"]) >= DRIVE_STEP_MIN * 0.5


## whether another caravan drives by where caravan `vo`, about to set out, comes round on to the road, or will within a wagon's distance or two:
## then it lets that one pass. (It came out behind the first of its wagons, and each waited for the other.) Of two about to set out the earlier in
## the list goes first
func _caravan_goes_by(vo: int) -> bool:
	var cv: Dictionary = caravans[vo]
	if float(cv.get("asked_min", -1.0)) != _drive_min:
		cv["asked_min"] = _drive_min
		cv["goes_by"] = false
		for vk: int in caravans.size():
			if vk == vo or not bool(caravans[vk]["visible"]) or not _on_way(caravans[vk], _drive_min) or not (_begun(caravans[vk]) or vk < vo):
				continue
			for more: int in range(0, 25, 6):
				for w: Dictionary in _wagon_poses(caravans[vk], _drive_min + float(more) / CARAVAN_M_PER_MIN):
					cv["goes_by"] = cv["goes_by"] or (cv["out_box"] as Rect2).has_point(Vector2(w["pos"].x, w["pos"].z))
	return cv["goes_by"]


## whether cart `k` drives into `box` on its next stretch of road
func _soon_in(k: int, box: Rect2) -> bool:
	var ct: Dictionary = carts[k]
	var t0: float = float(ct["travel_start_min"])
	var d: float = float(ct["path_total_m"]) * clampf((_drive_min - t0) / maxf(0.01, float(ct["arrive_min"]) - t0), 0.0, 1.0)
	for more: float in [8.0, 14.0, 20.0]:
		var p: Vector3 = SkywatchTracks.pose(ct["track"], d + more)[0]
		if box.has_point(Vector2(p.x, p.z)):
			return true
	return false


## whether cart `i`, about to set out, would come before or into another on its arc out to the road, as both drive now. On that arc it
## stands across both lanes if it has to stop, and nobody gets by: so nobody may be there, or come to stand there meanwhile, and where the arc
## ends on a crossing it must have that one before it sets out
func _cart_comes(at: Array, real: int, i: int) -> bool:
	var ct: Dictionary = carts[i]
	var out_m: float = float((ct["track"] as Dictionary).get("out_m", 0.0))
	var mine: Array = []
	var arc: int = 0                               # so many of its looks are on its arc, the first in its lane included
	for n: int in range(1, 9):
		mine.append(_cart_pose(ct, _drive_min + CART_LOOK_MIN * float(n)))
		if CART_M_PER_MIN * CART_LOOK_MIN * float(n - 1) < out_m:
			arc = n
	for o: int in real:
		if o != i and at[o][5]:
			for n: int in arc:
				if _comes_near(mine[n], at[o]):
					return true
	if arc > 0:
		var checked_k := {}
		for n: int in mini(mine.size(), arc + 2):
			var onto: int = _crossing_on(mine[n][0], mine[n][1])
			if onto >= 0 and not checked_k.has(onto):
				checked_k[onto] = true
				if _crossing_taken(at, real, i, onto, mine[n][0], mine[n][1], -1) or _full_behind(at, real, i, onto, -1):
					return true
	var look_n: int = mini(8, maxi(arc + 2, 4))
	for k: int in carts.size():
		if k == i or not at[k][5]:
			continue
		var held: bool = float(carts[k].get("held_min", 0.0)) > 0.0
		var its: Array = []
		for m: int in range(0, look_n + 2):
			its.append(_cart_pose(carts[k], _drive_min + CART_LOOK_MIN * float(m)))
		for n: int in range(1, look_n + 1):
			if held and _comes_near(mine[n - 1], its[0]):
				return true
			for m: int in range(1 if n <= arc else n, n + 2):
				if _comes_near(mine[n - 1], its[m]):
					return true
	return false


static func _comes_near(a: Array, b: Array) -> bool:
	return absf(a[0].x - b[0].x) + absf(a[0].z - b[0].z) < 14.0 and _veh_gap(b[0], b[1], a[0], a[1]) < VEH_CLEAR_M + 0.3


## which of its caravan's wagons `at[i]` is
static func _wagon_of(at: Array, i: int, vi: int) -> int:
	var k: int = 0
	while i - k - 1 >= 0 and int(at[i - k - 1][3]) == vi:
		k += 1
	return k


## where vehicle `v` on `track`, `d` metres along it, is off crossing `k` again: {"m": so far along, "pose"}; {} if its way ends there
func _off_crossing(track: Dictionary, d: float, k: int) -> Dictionary:
	var tot: float = float(track["cum"][-1])
	var on := false
	while d < tot:
		d = minf(d + 1.5, tot)
		var p: Array = SkywatchTracks.pose(track, d)
		var aft: Vector2 = SkywatchTracks.fore(p[1]) * VEH_AFT_M
		if _crossing_at(p[0]) == k or _crossing_at(p[0] - Vector3(aft.x, 0.0, aft.y)) == k:
			on = true
		elif on:
			return {"m": d, "pose": p}
	return {}


## whether moving cart `k` is about to brake behind a stopped vehicle within one cart pitch along its track
func _queue_stopped(at: Array, real: int, k: int, skip_i: int, depth: int = 0) -> bool:
	if depth >= 5:
		return true
	var ct: Dictionary = carts[k]
	var m0: float = _cart_m(ct, _drive_min)
	var tot: float = float(ct["path_total_m"])
	if tot - m0 < TURNS_IN_M:
		return true
	var ahead: Array = SkywatchTracks.pose(ct["track"], minf(tot, m0 + 7.6))
	for o: int in real:
		if o == k or o == skip_i or not at[o][5]:
			continue
		if _veh_gap(at[o][0], at[o][1], ahead[0], ahead[1]) < VEH_CLEAR_M:
			if not at[o][2] or int(at[o][3]) >= 0:
				return true
			if cos(float(at[o][1]) - float(ahead[1])) > 0.7 and _queue_stopped(at, real, o, skip_i, depth + 1):
				return true
	return false


## whether there is no room for vehicle `i` on its way behind crossing `k`: nobody drives on to a crossing who could not leave it, for those
## who stand on one keep everybody off it, and among them may be the one they wait for. (Carts that stood there behind others who waited for it
## themselves filled the roads of the town from midnight till five.) Room for those before it that go the same way is wanted too, and a caravan
## wants it for all its wagons; behind a caravan one waits till its last wagon is off
func _full_behind(at: Array, real: int, i: int, k: int, vi: int) -> bool:
	var track: Dictionary
	var d: float
	var room: int = 1
	if vi < 0:
		track = carts[i]["track"]
		d = _cart_m(carts[i], _drive_min)
	else:
		track = caravans[vi]["ways"][_wagon_of(at, i, vi)]["track"]
		d = maxf(0.0, _caravan_m(caravans[vi], _drive_min))
		room = 1 + ceili(Array(caravans[vi]["behind_m"]).max() / WAGON_GAP_M)
	var off: Dictionary = _off_crossing(track, d, k)
	# if a cart turns into a bay right past (or from inside) crossing `k`, wait outside the crossing while a vehicle sits across (or is approaching) that turn-in
	if vi < 0:
		var in_m_f: float = float(track.get("in_m", 0.0))
		var tot_f: float = float(carts[i]["path_total_m"])
		var ref_m: float = float(off["m"]) if not off.is_empty() else tot_f
		if in_m_f > 0.0 and tot_f - ref_m <= in_m_f + 8.0:
			var look_mov: bool = k >= 2 and float(carts[i].get("held_min", 0.0)) < DRIVE_HELD_MIN
			var my_y_f: float = float(at[i][1])
			var d_f: float = maxf(d + 1.5, tot_f - in_m_f)
			while d_f <= tot_f + 1e-4:
				var pf: Array = SkywatchTracks.pose(track, minf(tot_f, d_f))
				for o: int in real:
					if o == i or not at[o][5]:
						continue
					if not at[o][2] and _veh_gap(at[o][0], at[o][1], pf[0], pf[1]) < VEH_CLEAR_M + 0.3:
						return true
					if look_mov and o < carts.size() and at[o][2] and cos(float(at[o][1]) - my_y_f) <= 0.7 and absf(at[o][0].x - pf[0].x) + absf(at[o][0].z - pf[0].z) < 34.0:
						for step_f: int in range(1, 7):
							var op_f: Array = _cart_pose(carts[o], _drive_min + CART_LOOK_MIN * float(step_f))
							if _veh_gap(op_f[0], op_f[1], pf[0], pf[1]) < VEH_CLEAR_M + 0.3:
								return true
				d_f += 1.5
	if off.is_empty():
		return false
	if vi < 0:
		for o: int in carts.size():
			if o != i and at[o][5] and int(at[o][4]) == k:
				var its: Dictionary = _off_crossing(carts[o]["track"], _cart_m(carts[o], _drive_min), k)
				if not its.is_empty() and (its["pose"][0] as Vector3).distance_to(off["pose"][0]) < 5.0:
					if float(carts[o]["path_total_m"]) - float(its["m"]) < TURNS_IN_M:
						return true
					room += 1
	for n: int in room:
		var there: Array = SkywatchTracks.pose(track, float(off["m"]) + float(n) * (7.6 if vi < 0 else WAGON_GAP_M))
		for o: int in real:
			if o != i and at[o][5] and (vi < 0 or int(at[o][3]) != vi) and _veh_gap(at[o][0], at[o][1], there[0], there[1]) < VEH_CLEAR_M:
				# (one that drives will be gone by then, unless it is rolling into a stopped queue; never ignore a caravan or one about to turn in)
				if not at[o][2] or int(at[o][3]) >= 0 or float(carts[o]["path_total_m"]) - _cart_m(carts[o], _drive_min) < TURNS_IN_M:
					return true
				if int(at[o][3]) < 0 and cos(float(at[o][1]) - float(there[1])) > 0.7 and _queue_stopped(at, real, o, i):
					return true
	return false


## whether a caravan will be by `p` within a good half minute: one waits in its bay till it has gone by
func _caravan_comes(p: Vector3) -> bool:
	for cv: Dictionary in caravans:
		if bool(cv["visible"]) and _on_way(cv, _drive_min):
			for k: int in range(1, 8):
				if (_wagon_poses(cv, _drive_min + CARAVAN_LOOK_MIN * float(k))[-1 if bool(cv["tail_first"]) else 0]["pos"] as Vector3).distance_to(p) < 7.0:
					return true
	return false


## what a cart that has begun to come out of its bay, or to turn into one, has still to drive of that arc: [pos, yaw] every so far
func _arc_of(ct: Dictionary) -> Array:
	var track: Dictionary = ct["track"]
	var total: float = ct["path_total_m"]
	var m: float = _cart_m(ct, _drive_min)
	var till: float = float(track.get("out_m", 0.0))
	if m >= till:
		till = total if m > total - float(track.get("in_m", 0.0)) else m
	return range(ceili((till - m) / 1.2)).map(func(n: int) -> Array: return SkywatchTracks.pose(track, minf(till, m + 1.2 * float(n + 1))))


## whether vehicle `i` of `at`, gone on to `p`, comes on to the arc another cart is driving out of its bay or into one: that one has it to itself
## till it is by. (Else the second stopped beside the first, and right before its nose: neither could go on.) Of two on their arcs the earlier in
## the list goes first; and who is in such a place already drives on out of it
func _on_an_arc(at: Array, i: int, p: Vector3, yaw: float, vi: int) -> bool:
	for o: int in _arcs:
		if o == i or (vi < 0 and i < o and _arcs.has(i)) or absf(at[o][0].x - p.x) + absf(at[o][0].z - p.z) > 24.0:
			continue
		var comes: bool = false
		for a: Array in _arcs[o]:
			if _veh_gap(a[0], a[1], at[i][0], at[i][1]) < VEH_CLEAR_M:
				comes = false
				break
			comes = comes or _veh_gap(a[0], a[1], p, yaw) < VEH_CLEAR_M
		if comes:
			return true
	return false


## whether cart `i`, about to turn off the road into its bay, would cross in front of or into a vehicle on that turn-in arc:
## it waits in its own lane before entering the turn-in so oncoming traffic clears instead of deadlocking mid-turn
func _turn_in_taken(at: Array, real: int, i: int) -> bool:
	if int(at[i][4]) >= 0:
		return false                                   # (already on a crossing: finish clearing it instead of locking against traffic waiting outside)
	var ct: Dictionary = carts[i]
	var track: Dictionary = ct["track"]
	var in_m: float = float(track.get("in_m", 0.0))
	if in_m <= 0.0:
		return false
	var total: float = float(ct["path_total_m"])
	var m0: float = _cart_m(ct, _drive_min)
	var m1: float = _cart_m(ct, _drive_min + DRIVE_STEP_MIN)
	if m0 > total - in_m or m1 <= total - in_m:
		return false
	var arc_pts: Array = []
	var d_a: float = maxf(m0 + 1.5, total - in_m)
	while d_a <= total + 1e-4:
		arc_pts.append(SkywatchTracks.pose(track, minf(total, d_a)))
		d_a += 1.5
	var my_p: Vector3 = at[i][0]
	var my_y: float = float(at[i][1])
	var my_f: Vector2 = SkywatchTracks.fore(my_y)
	for o: int in at.size():
		if o == i or not at[o][5]:
			continue
		if absf(at[o][0].x - my_p.x) + absf(at[o][0].z - my_p.z) > 28.0:
			continue
		var same_dir: bool = cos(float(at[o][1]) - my_y) > 0.7
		# never wait for a caravan's lookahead points (`o >= real`) behind us or belonging to a stopped caravan (empty road)
		if o >= real and (same_dir or not at[o][2]):
			continue
		var ahead_o: float = Vector2(at[o][0].x - my_p.x, at[o][0].z - my_p.z).dot(my_f)
		if same_dir and ahead_o <= 0.0:
			continue
		# of two stopped carts about to turn across each other, the earlier in the list goes first
		if o < carts.size() and not at[o][2] and i < o:
			var ot: Dictionary = carts[o]["track"]
			var o_in: float = float(ot.get("in_m", 0.0))
			if o_in > 0.0:
				var o_tot: float = float(carts[o]["path_total_m"])
				if _cart_m(carts[o], _drive_min) <= o_tot - o_in and _cart_m(carts[o], _drive_min + DRIVE_STEP_MIN) > o_tot - o_in:
					continue
		for a: Array in arc_pts:
			if _veh_gap(at[o][0], at[o][1], a[0], a[1]) < VEH_CLEAR_M:
				return true
		if o < carts.size() and at[o][2] and not same_dir:
			for step_n: int in range(1, 3):
				var op: Array = _cart_pose(carts[o], _drive_min + CART_LOOK_MIN * float(step_n))
				for a: Array in arc_pts:
					if _veh_gap(op[0], op[1], a[0], a[1]) < VEH_CLEAR_M:
						return true
	return false


## whether vehicle `i` of `at`, gone on to `p`, would be too near another than it is now (it may always draw away from one). One
## that has waited long enough squeezes by what stands (much longer, by one that only waits too), not by what drives. From `real` on, `at` has the road a caravan is about
## to take: a cart stops short of it, if it is not in it already, and so does of two caravans the later in the list
func _in_the_way(at: Array, real: int, i: int, p: Vector3, yaw: float, vi: int, held: float) -> bool:
	_by = {}
	var setting_off: bool = vi < 0 and float(carts[i]["travel_start_min"]) >= _drive_min - DRIVE_STEP_MIN * 0.5      # (it looks first)
	var follows: bool = vi >= 0 and _wagon_gap(caravans[vi], _wagon_of(at, i, vi)) > 0.0       # (behind another wagon of its caravan: the first asks for the crossings, for them all)
	var comes_out: bool = vi >= 0 and caravans[vi].has("out_box") and _begun(caravans[vi]) and _caravan_m(caravans[vi], _drive_min) < float(caravans[vi]["behind_m"][0]) + OUT_M
	if setting_off:
		held *= 0.25                                   # (in its bay it is in nobody's way: it has time)
	if setting_off and (_caravan_comes(p) or _cart_comes(at, real, i)):
		return true
	if vi < 0 and not setting_off and _turn_in_taken(at, real, i):
		return true
	if _out_taken(at, i, p, yaw, vi, setting_off):
		return true
	var onto: int = _crossing_on(p, yaw) if vi >= 0 else _cart_on(carts[i], p, yaw, _drive_min + DRIVE_STEP_MIN)
	if onto >= 0 and int(at[i][4]) != onto and not follows and (_crossing_taken(at, real, i, onto, p, yaw, vi) or _full_behind(at, real, i, onto, vi)):
		return true
	if held < DRIVE_HELD_MIN * 4.0 and not follows and _on_an_arc(at, i, p, yaw, vi):
		return true
	var was_by: Dictionary = (carts[i] if vi < 0 else caravans[vi]).get("by", {})
	for o: int in at.size():
		if o >= real and vi < 0 and int(at[i][4]) >= 0:
			break                                      # (on a crossing already: the caravan waits for it to be off)
		if o == i or (vi >= 0 and (at[o][3] == vi or (o >= real and (int(at[o][3]) > vi or comes_out)))):
			continue                                   # (while its wagons come out on to the road the others wait for them, _out_taken, and not they for these)
		if o >= real and vi < 0 and not setting_off and cos(float(at[o][1]) - yaw) > 0.7:
			continue                                   # (one that goes the caravan's way goes between its wagons)
		var clear: float = VEH_CLEAR_M + (0.7 if o >= real else 7.0 if setting_off and int(at[o][3]) >= 0 and at[o][5] else 3.0 if setting_off and at[o][2] and at[o][5] else 0.0 if at[o][5] else -0.3)      # (closer by one in its bay)
		var gap: float = _veh_gap(at[o][0], at[o][1], p, yaw)
		if gap < clear:
			var was: float = _veh_gap(at[o][0], at[o][1], at[i][0], at[i][1])
			var id: int = o if int(at[o][3]) < 0 else carts.size() + int(at[o][3])      # (a cart, or a whole caravan)
			if gap < was - 1e-4 and (o < real or was >= VEH_CLEAR_M):
				var same_dir: bool = at[o][5] and cos(float(at[o][1]) - yaw) > 0.7
				if at[o][2] or same_dir or not (was_by.has(id) or held >= DRIVE_HELD_MIN * 4.0):
					return true
				_by[id] = true
			elif was_by.has(id) and not at[o][2]:
				_by[id] = true                             # (beside a stopped one still)
	return false


func _get_container_live_items(entry: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	var cmode: String = str(entry.get("currency_mode", ""))
	if cmode == "treasury":
		# the Raja's Talents and the Crown's rupees, as they are held
		var tal: float = _acct_t("treasury:skywatch")
		var rup: float = _acct_t("crown:skywatch") * RUPEES_PER_TALENT
		if tal >= 0.5:
			out["talents"] = tal
		if rup >= 0.5:
			out["rupees"] = rup
		return out
	elif cmode == "market":
		# the bazaar's merchant houses deal in Talents
		var m_tal: float = _acct_t("guild:bazaar")
		if m_tal >= 0.5:
			out["talents"] = m_tal
		return out

	var pid: String = str(entry["place_id"])
	if not places.has(pid):
		return out
	var p: Dictionary = places[pid] as Dictionary
	var src_d: Dictionary = p[str(entry["source_key"])] as Dictionary
	var filt: Array = entry["goods_filter"] as Array
	for gk_v: Variant in filt:
		var gk: String = str(gk_v)
		var q: float = float(src_d.get(gk, 0.0))
		if q >= 0.25:
			out[gk] = q
	for tk_v: Variant in (entry.get("spare_tools", []) as Array):
		out[str(tk_v)] = 1.0
	return out


func _sync_single_storage_container(st_idx: int, viewer_pos: Vector3) -> void:
	if st_idx < 0 or st_idx >= storage_containers.size() or item_catalog == null:
		return
	var entry: Dictionary = storage_containers[st_idx]
	var node_c: Node3D = entry.get("node", null) as Node3D
	if node_c == null:
		return
	var is_sel: bool = (_selected_storage_idx == st_idx)
	var near_open: bool = bool(entry["always_open"]) and (entry["pos"] as Vector3).distance_to(viewer_pos) <= 105.0
	if int(entry.get("sec_count", 0)) > 0:
		item_catalog.call("sync_container_loads", node_c, _bay_loads(entry), is_sel or near_open)
		return
	var items_map: Dictionary = _get_container_live_items(entry)
	item_catalog.call("sync_container_contents", node_c, items_map, is_sel or near_open)


## a bay's loads for drawing: by container, by section, [good, kg, the most kg the section takes of it]
func _bay_loads(entry: Dictionary) -> Array:
	var h: Dictionary = _place_hold(str(entry["place_id"]), str(entry["source_key"]))
	var fill: Array = h["fill"] as Array
	var secs: Array = ((((places[str(entry["place_id"])] as Dictionary)["sections"] as Dictionary)[str(entry["source_key"])]) as Array)
	var out: Array = []
	for u_i: int in range(maxi(1, int(entry["bay_count"]))):
		out.append([])
	for i: int in range(int(entry["sec_base"]), int(entry["sec_base"]) + int(entry["sec_count"])):
		var sec: Dictionary = secs[i] as Dictionary
		var f: Array = fill[i] as Array
		var row: Array = out[int(sec["unit"])] as Array
		while row.size() <= int(sec["sec"]):
			row.append(["", 0.0])
		var fg: String = str(f[0])
		var u_kg: float = SkywatchItemCatalogScript.get_item_unit_kg(fg) if fg != "" else 0.0
		row[int(sec["sec"])] = [fg, float(f[1]) * u_kg, _sec_cap_units(sec, fg) * u_kg if fg != "" else 0.0]
	return out


func _sync_all_storage_containers(viewer_pos: Vector3, force_all: bool) -> void:
	for si: int in range(storage_containers.size()):
		if not force_all and si != _selected_storage_idx:
			var cp: Vector3 = storage_containers[si]["pos"] as Vector3
			if cp.distance_to(viewer_pos) > 115.0:
				continue
		_sync_single_storage_container(si, viewer_pos)


func set_selected_storage(st_idx: int) -> void:
	var prev: int = _selected_storage_idx
	_selected_storage_idx = st_idx
	if prev >= 0 and prev < storage_containers.size():
		_sync_single_storage_container(prev, Vector3.ZERO)
	if st_idx >= 0 and st_idx < storage_containers.size():
		_sync_single_storage_container(st_idx, (storage_containers[st_idx]["pos"] as Vector3))


func _configure_sim_crowd_pool() -> void:
	if sim_crowd == null:
		return
	if "external_sim_driven" in sim_crowd:
		sim_crowd.set("external_sim_driven", true)
	if "spawn_batch_per_frame" in sim_crowd:
		sim_crowd.set("spawn_batch_per_frame", 4)
	# what a porter has is drawn on him, and stands on the floor by him where he stands
	if "loads_from" in sim_crowd:
		sim_crowd.set("loads_from", item_catalog)
		sim_crowd.set("loads_down", _load_stands)
		KCharPack.prepare()


## whether a porter's load of `size` can stand at `at` (KratorSimCrowd.loads_down): there put on the floor, level or nearly, with nothing and nobody in its
## way, or null
const BED_HALF := 0.62                     # metres from the middle of a sleeper to the side of the bed
const BY_ONE := 0.3                        # and from the middle of anybody else to what stands by them

func _load_stands(at: Transform3D, size: Vector3, e: Dictionary) -> Variant:
	var feet: Vector3 = e["world_pos"]
	var drop := 0.25
	if str((citizens[int(e["bound_cit_idx"])] as Dictionary)["act"]) == "SLEEP":      # (he is on a bed: beside it, and lower than he is)
		if absf((at.origin - feet).dot(Vector3(cos(float(e["yaw"])), 0.0, -sin(float(e["yaw"]))))) < BED_HALF + size.z * 0.5:
			return null
		drop = 0.9
	var space := get_world_3d().direct_space_state
	var ray := PhysicsRayQueryParameters3D.create(at.origin + Vector3.UP * 0.6, at.origin + Vector3.DOWN * drop)
	ray.exclude = sim_crowd.get("_talk_hitbox_rids")
	var on := space.intersect_ray(ray)
	if on.is_empty() or (on["normal"] as Vector3).y < 0.97:
		return null
	at.origin = on["position"]
	at.basis = Basis(Quaternion(Vector3.UP, on["normal"])) * at.basis
	for corner: Vector2 in [Vector2(-1.0, -1.0), Vector2(1.0, -1.0), Vector2(-1.0, 1.0), Vector2(1.0, 1.0)]:
		var under := at * Vector3(corner.x * (size.x * 0.5 - 0.04), 0.0, corner.y * (size.z * 0.5 - 0.04))
		ray.from = under + Vector3.UP * 0.1
		ray.to = under + Vector3.DOWN * 0.04
		if space.intersect_ray(ray).is_empty():
			return null
	var box := BoxShape3D.new()
	box.size = Vector3(size.x, size.y - 0.05, size.z)
	var room := PhysicsShapeQueryParameters3D.new()
	room.shape = box
	room.transform = at * Transform3D(Basis.IDENTITY, Vector3(0.0, 0.05 + box.size.y * 0.5, 0.0))
	room.collide_with_areas = true
	room.exclude = ray.exclude
	if space.intersect_shape(room, 16).any(func(hit: Dictionary) -> bool: return not hit["collider"] is Area3D or hit["collider"].name == "StoragePickArea"):
		return null
	var to := at.affine_inverse()
	for c: Dictionary in citizens:                 # (who stands there or is coming to, drawn yet or not; who goes by, goes by)
		if bool(c["hidden"]) or int(c["idx"]) == int(e["bound_cit_idx"]) or (bool(c["moving"]) and (c["path_pts"] as Array).is_empty()):
			continue
		var who: Vector3 = to * ((c["path_pts"] as Array)[-1] if bool(c["moving"]) else c["pos"])
		if absf(who.x) < size.x * 0.5 + BY_ONE and absf(who.z) < size.z * 0.5 + BY_ONE and absf(who.y) < 1.5:
			return null
	return at


const VEHICLE_PROTO_RIG_SPECS: Dictionary = {
	"hl_rep_farm_cart#0": {
		"yaw_offset": 0.0, "wheel_sign": 1.0, "lift": 0.0, "skip_surfs": [2],
		"axles": [[0.599, -1.309, 0.599, 0.78, -99.0, 99.0]],
		"cargo_pos": Vector3(0.0, 0.86, -1.22), "beast": "mule", "beast_fwd": 1.85,
	},
	"hl_rep_farm_cart#1": {
		"yaw_offset": 0.0, "wheel_sign": 1.0, "lift": 0.0, "skip_surfs": [2],
		"axles": [[0.599, -1.309, 0.599, 0.78, -99.0, 99.0]],
		"cargo_pos": Vector3(0.0, 0.86, -1.22), "beast": "mule", "beast_fwd": 1.85,
	},
	"hl_rep_wagon#0": {
		"yaw_offset": 0.0, "wheel_sign": 1.0, "lift": 0.0, "skip_surfs": [],
		"axles": [[0.459, -0.132, 0.459, 0.78, -1.0, 99.0], [0.579, -2.031, 0.579, 0.78, -99.0, -1.0]],
		"cargo_pos": Vector3(0.0, 0.84, -1.18), "beast": "yak", "beast_fwd": 2.15,
	},
	"hl_rep_wagon#1": {
		"yaw_offset": 0.0, "wheel_sign": 1.0, "lift": 0.0, "skip_surfs": [],
		"axles": [[0.459, -0.132, 0.459, 0.78, -1.0, 99.0], [0.579, -2.031, 0.579, 0.78, -99.0, -1.0]],
		"cargo_pos": Vector3(0.0, 0.84, -1.18), "beast": "yak", "beast_fwd": 2.15,
	},
	"hl_rus_cart#0": {
		"yaw_offset": 0.0, "wheel_sign": 1.0, "lift": 0.0, "skip_surfs": [],
		"axles": [[0.550, -0.956, 0.550, 0.70, -99.0, 99.0]],
		"cargo_pos": Vector3(0.0, 0.64, -0.92), "beast": "donkey", "beast_fwd": 1.72,
	},
	"hl_rus_cart#1": {
		"yaw_offset": 0.0, "wheel_sign": 1.0, "lift": 0.0, "skip_surfs": [2],
		"axles": [[0.550, -0.956, 0.550, 0.70, -99.0, 99.0]],
		"cargo_pos": Vector3(0.0, 0.64, -0.92), "beast": "donkey", "beast_fwd": 1.72,
	},
	"hl_rep_hand_cart#0": {
		"yaw_offset": PI, "wheel_sign": -1.0, "lift": 0.0, "skip_surfs": [],
		"axles": [[0.419, 0.755, 0.419, 0.52, -99.0, 99.0]],
		"cargo_pos": Vector3(0.0, 0.52, 0.44), "beast": "", "beast_fwd": 0.0,
	},
	"scyvoi_cart_supply#0": {
		"yaw_offset": 0.0, "wheel_sign": 1.0, "lift": 0.025, "skip_surfs": [2, 3],
		"axles": [[1.050, -0.400, 1.050, 1.13, -99.0, 99.0]],
		"cargo_pos": Vector3(0.0, 1.12, -0.38), "beast": "yak", "beast_fwd": 2.38,
	},
	"scyvoi_cart_supply#1": {
		"yaw_offset": 0.0, "wheel_sign": 1.0, "lift": 0.025, "skip_surfs": [],
		"axles": [[1.050, -0.400, 1.050, 1.13, -99.0, 99.0]],
		"cargo_pos": Vector3(0.0, 1.12, -0.38), "beast": "yak", "beast_fwd": 2.38,
	},
	"fellgang_vardo_wagon#0": {
		"yaw_offset": PI, "wheel_sign": -1.0, "lift": 0.015, "skip_surfs": [],
		"axles": [[0.380, -1.320, 0.380, 0.72, -99.0, -0.2], [0.498, 0.920, 0.498, 0.72, -0.2, 99.0]],
		"cargo_pos": Vector3(0.0, 0.88, 1.35), "beast": "mule", "beast_fwd": 2.48,
	},
	"nomad_camel_cart#0": {
		"yaw_offset": 0.0, "wheel_sign": 1.0, "lift": 0.024, "skip_surfs": [2, 3, 4, 5],
		"axles": [[0.720, -1.200, 0.720, 0.93, -99.0, 99.0]],
		"cargo_pos": Vector3(0.0, 0.92, -1.22), "beast": "bactrian-camel", "beast_fwd": 2.20,
	},
	"nomad_camel_cart#1": {
		"yaw_offset": 0.0, "wheel_sign": 1.0, "lift": 0.024, "skip_surfs": [2, 3, 4, 5],
		"axles": [[0.720, -1.200, 0.720, 0.93, -99.0, 99.0]],
		"cargo_pos": Vector3(0.0, 0.92, -1.22), "beast": "bactrian-camel", "beast_fwd": 2.20,
	},
}


static func _set_owner_recursive(n: Node, owner_n: Node) -> void:
	for ch: Node in n.get_children():
		ch.owner = owner_n
		_set_owner_recursive(ch, owner_n)


func _load_fauna_draft_beasts() -> void:
	var old_holder: Node = get_node_or_null("_FaunaDraftTemplates")
	if old_holder != null:
		old_holder.free()
	_fauna_proto_nodes.clear()
	var glb_path := "res://data/vehicles/fauna_rigged.glb"
	if not FileAccess.file_exists(glb_path) or KratorGalleryNav.is_lfs_pointer(glb_path):
		return
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	if doc.append_from_file(glb_path, state) != OK:
		return
	var full_scn := doc.generate_scene(state) as Node3D
	if full_scn == null:
		return
	var tmpl_holder := Node3D.new()
	tmpl_holder.name = "_FaunaDraftTemplates"
	tmpl_holder.visible = false
	add_child(tmpl_holder)

	for sp_k: String in ["yak", "mule", "donkey", "bactrian-camel"]:
		var valid_k: String = sp_k.validate_node_name()
		var sub := full_scn.duplicate() as Node3D
		if sub == null:
			continue
		var keep_animal: Node3D = null
		var anim_src: AnimationPlayer = null
		var drop_nodes: Array[Node] = []
		for ch: Node in sub.get_children():
			if ch is AnimationPlayer:
				anim_src = ch as AnimationPlayer
			elif ch is Node3D:
				if ch.name == sp_k or ch.name == valid_k or KratorGltfNames.is_renamed(String(ch.name), valid_k):
					keep_animal = ch as Node3D
				else:
					drop_nodes.append(ch)
		if keep_animal == null:
			sub.free()
			continue
		var chosen_root_name: String = String(keep_animal.name)
		for dn: Node in drop_nodes:
			dn.free()
		if anim_src != null:
			anim_src.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
			var clean_lib := AnimationLibrary.new()
			for anim_nm: StringName in anim_src.get_animation_list():
				var orig_anim: Animation = anim_src.get_animation(anim_nm)
				if orig_anim == null:
					continue
				var dup_anim: Animation = orig_anim.duplicate(true) as Animation
				dup_anim.loop_mode = Animation.LOOP_LINEAR
				for ti: int in range(dup_anim.get_track_count() - 1, -1, -1):
					var np: NodePath = dup_anim.track_get_path(ti)
					var root_nm: String = String(np.get_name(0)) if np.get_name_count() > 0 else ""
					if root_nm != chosen_root_name and root_nm != sp_k and root_nm != valid_k:
						dup_anim.remove_track(ti)
				var short_nm: String = String(anim_nm)
				if short_nm.contains("/"):
					short_nm = short_nm.get_slice("/", 1)
				clean_lib.add_animation(StringName(short_nm), dup_anim)
			for lib_nm: StringName in anim_src.get_animation_library_list():
				anim_src.remove_animation_library(lib_nm)
			anim_src.add_animation_library(&"", clean_lib)
		sub.name = "Template_" + valid_k
		tmpl_holder.add_child(sub)
		_fauna_proto_nodes["beast_" + sp_k] = sub
	full_scn.free()


func _spawn_draft_beast_instance(parent: Node3D, species_s: String, rec_meta: Dictionary) -> Dictionary:
	var cache_key: String = "beast_" + species_s
	if species_s == "" or not _fauna_proto_nodes.has(cache_key):
		return {}
	var tmpl_node: Node3D = _fauna_proto_nodes[cache_key] as Node3D
	if tmpl_node == null:
		return {}
	var inst: Node3D = tmpl_node.duplicate() as Node3D
	if inst == null:
		return {}
	inst.name = "DraftBeast_" + species_s.validate_node_name()
	var anim_p: AnimationPlayer = null
	for ch: Node in inst.get_children():
		if ch is AnimationPlayer:
			anim_p = ch as AnimationPlayer
			break
	for mi_b: Node in inst.find_children("*", "MeshInstance3D", true, false):
		var gmi_b := mi_b as MeshInstance3D
		# a beast in the shafts wears its harness, not a pack: the model's pack saddles and panniers (all of them at once,
		# the donkey three sets) hung on a beast already pulling its cart's load
		if str(gmi_b.name).begins_with("Slot_Tack_"):
			gmi_b.visible = false
			continue
		gmi_b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		gmi_b.visibility_range_end = 115.0
		gmi_b.visibility_range_end_margin = 10.0
		gmi_b.set_meta("krator_piece_record", rec_meta)
	parent.add_child(inst)
	if anim_p != null and anim_p.has_animation("idle_graze"):
		anim_p.play("idle_graze")
		anim_p.advance(fposmod(float(rec_meta.get("id", "").hash()) * 0.07, 0.8))
	return {
		"node": inst,
		"anim": anim_p,
		"playing": "idle_graze",
	}


func _get_split_vehicle_proto_meshes(piece_key: String, variant_i: int, rig_spec: Dictionary) -> Dictionary:
	var cache_k: String = "split_%s#%d" % [piece_key, variant_i]
	if _fauna_proto_nodes.has(cache_k):
		return _fauna_proto_nodes[cache_k] as Dictionary
	var pdict: Dictionary = vehicles_loader.call("get_proto", "carts-sleds", piece_key, variant_i) as Dictionary if vehicles_loader != null else {}
	var surfs: Array = pdict.get("surfaces", []) as Array
	var skip_s: Array = rig_spec.get("skip_surfs", []) as Array
	var axle_specs: Array = rig_spec.get("axles", []) as Array
	var body_meshes: Array[ArrayMesh] = []
	var axle_mesh_lists: Array = []
	for _ai: int in range(axle_specs.size()):
		axle_mesh_lists.append([])

	for si: int in range(surfs.size()):
		if skip_s.has(si):
			continue
		var sd: Dictionary = surfs[si] as Dictionary
		var src_am: ArrayMesh = sd.get("array_mesh", null) as ArrayMesh
		var mat: Material = sd.get("material", null) as Material
		if src_am == null or src_am.get_surface_count() == 0:
			continue
		var arr: Array = src_am.surface_get_arrays(0)
		var vv: PackedVector3Array = arr[Mesh.ARRAY_VERTEX] as PackedVector3Array
		if vv.is_empty():
			continue
		var has_n: bool = arr[Mesh.ARRAY_NORMAL] is PackedVector3Array and (arr[Mesh.ARRAY_NORMAL] as PackedVector3Array).size() == vv.size()
		var nn: PackedVector3Array = arr[Mesh.ARRAY_NORMAL] as PackedVector3Array if has_n else PackedVector3Array()
		var has_uv: bool = arr[Mesh.ARRAY_TEX_UV] is PackedVector2Array and (arr[Mesh.ARRAY_TEX_UV] as PackedVector2Array).size() == vv.size()
		var uv: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV] as PackedVector2Array if has_uv else PackedVector2Array()
		var has_uv2: bool = arr[Mesh.ARRAY_TEX_UV2] is PackedVector2Array and (arr[Mesh.ARRAY_TEX_UV2] as PackedVector2Array).size() == vv.size()
		var uv2: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV2] as PackedVector2Array if has_uv2 else PackedVector2Array()
		var has_col: bool = arr[Mesh.ARRAY_COLOR] is PackedColorArray and (arr[Mesh.ARRAY_COLOR] as PackedColorArray).size() == vv.size()
		var cc: PackedColorArray = arr[Mesh.ARRAY_COLOR] as PackedColorArray if has_col else PackedColorArray()
		var ii: PackedInt32Array = arr[Mesh.ARRAY_INDEX] as PackedInt32Array if arr[Mesh.ARRAY_INDEX] is PackedInt32Array else PackedInt32Array()
		if ii.is_empty():
			ii.resize(vv.size())
			for vi_g: int in range(vv.size()):
				ii[vi_g] = vi_g

		var st_body := SurfaceTool.new()
		st_body.begin(Mesh.PRIMITIVE_TRIANGLES)
		var body_cnt: int = 0
		var st_axles: Array[SurfaceTool] = []
		var axle_cnts: Array[int] = []
		for _ai2: int in range(axle_specs.size()):
			var st_w := SurfaceTool.new()
			st_w.begin(Mesh.PRIMITIVE_TRIANGLES)
			st_axles.append(st_w)
			axle_cnts.append(0)

		var n_idx: int = ii.size() - (ii.size() % 3)
		for t: int in range(0, n_idx, 3):
			var i0: int = ii[t]
			var i1: int = ii[t + 1]
			var i2: int = ii[t + 2]
			var cen: Vector3 = (vv[i0] + vv[i1] + vv[i2]) / 3.0
			var hit_ax: int = -1
			for ai: int in range(axle_specs.size()):
				var asp: Array = axle_specs[ai] as Array
				var ay: float = float(asp[0])
				var az: float = float(asp[1])
				var rad: float = float(asp[2])
				var x_min: float = float(asp[3])
				var z_min: float = float(asp[4])
				var z_max: float = float(asp[5])
				if absf(cen.x) >= x_min and cen.z >= z_min and cen.z <= z_max and Vector2(cen.y - ay, cen.z - az).length() <= rad * 1.16:
					hit_ax = ai
					break
			var st_dst: SurfaceTool = st_axles[hit_ax] if hit_ax >= 0 else st_body
			var pivot_off: Vector3 = Vector3(0.0, float((axle_specs[hit_ax] as Array)[0]), float((axle_specs[hit_ax] as Array)[1])) if hit_ax >= 0 else Vector3.ZERO
			for v_idx: int in [i0, i1, i2]:
				if has_n:
					st_dst.set_normal(nn[v_idx])
				if has_uv:
					st_dst.set_uv(uv[v_idx])
				if has_uv2:
					st_dst.set_uv2(uv2[v_idx])
				if has_col:
					st_dst.set_color(cc[v_idx])
				st_dst.add_vertex(vv[v_idx] - pivot_off)
			if hit_ax >= 0:
				axle_cnts[hit_ax] += 1
			else:
				body_cnt += 1

		if body_cnt > 0:
			var bm_out: ArrayMesh = st_body.commit()
			if mat != null:
				bm_out.surface_set_material(0, mat)
			body_meshes.append(bm_out)
		for ai3: int in range(axle_specs.size()):
			if axle_cnts[ai3] > 0:
				var wm_out: ArrayMesh = st_axles[ai3].commit()
				if mat != null:
					wm_out.surface_set_material(0, mat)
				(axle_mesh_lists[ai3] as Array).append(wm_out)

	var built: Dictionary = {"body": body_meshes, "axles": axle_mesh_lists}
	_fauna_proto_nodes[cache_k] = built
	return built


## a vehicle's bed: of its body's level faces (facing up or down), the height that has the most area, leaving out the
## top of any cover or canopy and anything near the ground; the load's seat is that floor's middle (area-weighted), a
## little above it. null when the body has no such floor.
static var _cargo_seat_cache: Dictionary = {}


## a hand cart's box: four side boards standing on the deck round the cargo seat, the room inside HANDCART_BED's (what
## HANDCART_CAP_M3 says it holds), in the deck's own wood. The model is a bare deck, so a load had nothing round it
static func _add_handcart_box(chassis: Node3D, seat: Vector3, rec_meta: Dictionary) -> void:
	var room: Vector2 = HANDCART_BED["bed"] as Vector2
	var h: float = float(HANDCART_BED["height"])
	var t: float = HANDCART_BOX_WALL
	# the boards: the library's timber, mapped by the box's own metres (object triplanar, so the grain rides with the cart;
	# the deck's material is an atlas, which a triplanar or BoxMesh mapping washes out to its pale cells)
	var sm := StandardMaterial3D.new()
	sm.albedo_color = Color(0.62, 0.48, 0.36)
	sm.roughness = 0.82
	var w_alb: Texture2D = KProcMesh.tex("wood.reclaimed", "albedo")
	if w_alb != null:
		sm.albedo_texture = w_alb
		var w_nrm: Texture2D = KProcMesh.tex("wood.reclaimed", "normal")
		if w_nrm != null:
			sm.normal_enabled = true
			sm.normal_texture = w_nrm
		sm.uv1_triplanar = true
		sm.uv1_world_triplanar = false
		sm.uv1_scale = Vector3.ONE / 1.2
	else:
		sm.albedo_color = Color(0.36, 0.25, 0.16)
	var mat: Material = sm
	var box := Node3D.new()
	box.name = "HandcartBox"
	box.position = seat
	chassis.add_child(box)
	# [size, centre]: the two long sides outside the room's width, the two ends between them
	for b: Array in [[Vector3(t, h, room.y + 2.0 * t), Vector3(-(room.x + t) * 0.5, h * 0.5, 0.0)],
			[Vector3(t, h, room.y + 2.0 * t), Vector3((room.x + t) * 0.5, h * 0.5, 0.0)],
			[Vector3(room.x, h, t), Vector3(0.0, h * 0.5, -(room.y + t) * 0.5)],
			[Vector3(room.x, h, t), Vector3(0.0, h * 0.5, (room.y + t) * 0.5)]]:
		var bm := BoxMesh.new()
		bm.size = b[0] as Vector3
		var mi := MeshInstance3D.new()
		mi.mesh = bm
		mi.position = b[1] as Vector3
		if mat != null:
			mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visibility_range_end = 185.0
		mi.visibility_range_end_margin = 15.0
		mi.set_meta("krator_piece_record", rec_meta)
		box.add_child(mi)


static func _cargo_seat(body_list: Array) -> Variant:
	if body_list.is_empty():
		return null
	var key: String = str((body_list[0] as Resource).get_instance_id()) + ":" + str(body_list.size())
	if _cargo_seat_cache.has(key):
		return _cargo_seat_cache[key]
	var lo := Vector3(1e9, 1e9, 1e9)
	var hi := Vector3(-1e9, -1e9, -1e9)
	for m_v: Variant in body_list:
		var ab: AABB = (m_v as Mesh).get_aabb()
		lo = lo.min(ab.position)
		hi = hi.max(ab.end)
	var bins: Dictionary = {}        # height bin -> [area, sum x*area, sum z*area]
	for m_v2: Variant in body_list:
		var am := m_v2 as ArrayMesh
		if am == null:
			continue
		for si: int in range(am.get_surface_count()):
			var arr: Array = am.surface_get_arrays(si)
			var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var ix: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			var n_tri: int = (ix.size() if not ix.is_empty() else vs.size()) / 3
			for t: int in range(n_tri):
				var a: Vector3 = vs[ix[t * 3]] if not ix.is_empty() else vs[t * 3]
				var b: Vector3 = vs[ix[t * 3 + 1]] if not ix.is_empty() else vs[t * 3 + 1]
				var c: Vector3 = vs[ix[t * 3 + 2]] if not ix.is_empty() else vs[t * 3 + 2]
				var nrm: Vector3 = (b - a).cross(c - a)
				var area: float = nrm.length() * 0.5
				if area < 1e-5 or absf(nrm.normalized().y) < 0.9:
					continue
				var cen: Vector3 = (a + b + c) / 3.0
				if cen.y > hi.y - 0.2 or cen.y < lo.y + 0.3:
					continue
				var k: int = int(roundf(cen.y / 0.03))
				var e: Array = bins.get(k, [0.0, 0.0, 0.0])
				bins[k] = [float(e[0]) + area, float(e[1]) + cen.x * area, float(e[2]) + cen.z * area]
	var best_k: int = 0
	var best_a: float = 0.0
	for k2: int in bins:
		if float((bins[k2] as Array)[0]) > best_a:
			best_a = float((bins[k2] as Array)[0])
			best_k = k2
	var out: Variant = null
	if best_a >= 0.25:
		var e2: Array = bins[best_k]
		out = Vector3(float(e2[1]) / best_a, float(best_k) * 0.03 + 0.02, float(e2[2]) / best_a)
	_cargo_seat_cache[key] = out
	return out


func _spawn_vehicle_proto_node(parent: Node3D, node_name: String, piece_key: String, variant_i: int, rec_meta: Dictionary, override_beast: String = "") -> Node3D:
	var holder := Node3D.new()
	holder.name = node_name
	holder.set_meta("krator_piece_record", rec_meta)
	parent.add_child(holder)

	var spec_k: String = "%s#%d" % [piece_key, variant_i]
	var rig_spec: Dictionary = VEHICLE_PROTO_RIG_SPECS.get(spec_k, VEHICLE_PROTO_RIG_SPECS.get("%s#0" % piece_key, {
		"yaw_offset": 0.0, "wheel_sign": 1.0, "lift": 0.0, "skip_surfs": [],
		"axles": [], "cargo_pos": Vector3(0.0, 0.85, -0.35), "beast": "mule", "beast_fwd": 1.95,
	})) as Dictionary

	var chassis := Node3D.new()
	chassis.name = "ChassisRoot"
	holder.add_child(chassis)

	var split_d: Dictionary = _get_split_vehicle_proto_meshes(piece_key, variant_i, rig_spec)
	var body_list: Array = split_d.get("body", []) as Array
	var axle_lists: Array = split_d.get("axles", []) as Array
	var axle_specs: Array = rig_spec.get("axles", []) as Array
	var wheel_axles_meta: Array = []

	if not body_list.is_empty():
		for bi: int in range(body_list.size()):
			var mi := MeshInstance3D.new()
			mi.name = "BodySurf_%d" % bi
			mi.mesh = body_list[bi] as ArrayMesh
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.visibility_range_end = 185.0
			mi.visibility_range_end_margin = 15.0
			mi.set_meta("krator_piece_record", rec_meta)
			chassis.add_child(mi)
		for ai: int in range(axle_specs.size()):
			var asp: Array = axle_specs[ai] as Array
			var ax_node := Node3D.new()
			ax_node.name = "WheelAxle_%d" % ai
			ax_node.position = Vector3(0.0, float(asp[0]), float(asp[1]))
			chassis.add_child(ax_node)
			var w_meshes: Array = axle_lists[ai] as Array
			for wi: int in range(w_meshes.size()):
				var wmi := MeshInstance3D.new()
				wmi.name = "WheelSurf_%d" % wi
				wmi.mesh = w_meshes[wi] as ArrayMesh
				wmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				wmi.visibility_range_end = 145.0
				wmi.visibility_range_end_margin = 12.0
				wmi.set_meta("krator_piece_record", rec_meta)
				ax_node.add_child(wmi)
			wheel_axles_meta.append({
				"node": ax_node,
				"radius": maxf(0.25, float(asp[2])),
				"sign": float(rig_spec.get("wheel_sign", 1.0)),
				"angle": 0.0,
			})
	else:
		var fb_mi := MeshInstance3D.new()
		fb_mi.mesh = _build_hauling_cart_mesh()
		fb_mi.set_meta("krator_piece_record", rec_meta)
		chassis.add_child(fb_mi)

	var cargo_mount := Node3D.new()
	cargo_mount.name = "CargoPropMount"
	# the load rides on the vehicle's own bed (the largest level floor of its body, under any cover), found from the mesh;
	# the spec's hand-set point was off the bed on some (on the yak's back ahead of a supply cart)
	var seat_v: Variant = _cargo_seat(body_list)
	cargo_mount.position = (seat_v as Vector3) if seat_v is Vector3 else (rig_spec.get("cargo_pos", Vector3(0.0, 0.85, -0.35)) as Vector3)
	holder.set_meta("cargo_seat", cargo_mount.position)
	cargo_mount.visible = false
	chassis.add_child(cargo_mount)
	if piece_key == "hl_rep_hand_cart" and not body_list.is_empty():
		_add_handcart_box(chassis, cargo_mount.position, rec_meta)
		# the axle and the handles' ends, for tipping the cart up onto its puller's hands (_step_vehicle_rig_and_beast).
		# The ends are the model's (carts-sleds.glb hl_rep_hand_cart__v0_s0: the two shafts run from the deck at z -0.24,
		# y 0.62 down to z -1.35, y 0.126, where a parked cart rests on them)
		if not axle_specs.is_empty():
			var asp0: Array = axle_specs[0] as Array
			holder.set_meta("handcart_axle", Vector3(0.0, float(asp0[0]), float(asp0[1])))
			holder.set_meta("handcart_tip", Vector3(0.0, 0.126, -1.35))

	var want_beast: String = override_beast if override_beast != "" else str(rig_spec.get("beast", ""))
	var beast_entry: Dictionary = _spawn_draft_beast_instance(holder, want_beast, rec_meta)

	holder.set_meta("chassis_node", chassis)
	holder.set_meta("wheel_axles", wheel_axles_meta)
	holder.set_meta("yaw_offset", float(rig_spec.get("yaw_offset", 0.0)))
	holder.set_meta("lift_y", float(rig_spec.get("lift", 0.0)))
	holder.set_meta("beast_entry", beast_entry)
	holder.set_meta("beast_fwd", float(rig_spec.get("beast_fwd", 1.95)))
	holder.set_meta("is_handcart", piece_key == "hl_rep_hand_cart")
	return holder


## a caravan's hold: CARAVAN_WAGONS x WAGON_SECTIONS sections, each {good, qty} (units)
func _cv_load(cv: Dictionary) -> Array:
	var ld: Array = cv.get("load", []) as Array
	if ld.size() != CARAVAN_WAGONS * WAGON_SECTIONS:
		ld = []
		for i: int in range(CARAVAN_WAGONS * WAGON_SECTIONS):
			ld.append({"good": "", "qty": 0.0})
		cv["load"] = ld
	return ld


static func _wagon_sec_opts() -> Dictionary:
	return {"bed": Vector2((WAGON_BED["bed"] as Vector2).x / float(WAGON_SECTIONS) - 0.04, (WAGON_BED["bed"] as Vector2).y), "height": float(WAGON_BED["height"])}


## how many units of a good one wagon section takes: its share of the caravan's room and mass, and what its strip shows
func _wagon_sec_cap(good_id: String) -> float:
	var key: String = "wagon|%s" % good_id
	if _sec_cap_cache.has(key):
		return float(_sec_cap_cache[key])
	var n: float = float(CARAVAN_WAGONS * WAGON_SECTIONS)
	var u_kg: float = maxf(0.01, SkywatchItemCatalogScript.get_item_unit_kg(good_id))
	var u_m3: float = maxf(1e-5, SkywatchItemCatalogScript.get_item_unit_m3(good_id))
	var cap: float = minf(CARAVAN_CAP_KG / n / u_kg, CARAVAN_CAP_M3 / n / u_m3)
	if item_catalog != null:
		var o: Dictionary = _wagon_sec_opts()
		cap = minf(cap, float(item_catalog.call("cargo_bed_kg", good_id, o["bed"], 1, float(o["height"]))) / u_kg)
	cap = floorf(cap + 1e-6)
	_sec_cap_cache[key] = cap
	return cap


func _cv_held(cv: Dictionary, good_id: String) -> float:
	var t: float = 0.0
	for sec: Dictionary in _cv_load(cv):
		if str(sec["good"]) == good_id:
			t += float(sec["qty"])
	return t


func _cv_room(cv: Dictionary, good_id: String) -> float:
	var cap: float = _wagon_sec_cap(good_id)
	var r: float = 0.0
	for sec: Dictionary in _cv_load(cv):
		if str(sec["good"]) == good_id:
			r += cap - float(sec["qty"])
		elif str(sec["good"]) == "":
			r += cap
	return maxf(0.0, r)


## stow up to `want` units: topping up the sections that hold the good, then the empty ones; what it stowed
func _cv_stow(cv: Dictionary, good_id: String, want: float) -> float:
	var cap: float = _wagon_sec_cap(good_id)
	var left: float = want
	for pass_i: int in range(2):
		for sec: Dictionary in _cv_load(cv):
			if left <= 1e-6:
				break
			var mine: bool = str(sec["good"]) == good_id
			if (pass_i == 0 and not mine) or (pass_i == 1 and str(sec["good"]) != ""):
				continue
			var t: float = minf(left, cap - float(sec["qty"]))
			if t <= 1e-6:
				continue
			sec["good"] = good_id
			sec["qty"] = float(sec["qty"]) + t
			left -= t
	return want - left


## take up to `want` units out, the last sections first; what it took
func _cv_take(cv: Dictionary, good_id: String, want: float) -> float:
	var left: float = want
	var ld: Array = _cv_load(cv)
	for i: int in range(ld.size() - 1, -1, -1):
		var sec: Dictionary = ld[i] as Dictionary
		if left <= 1e-6:
			break
		if str(sec["good"]) != good_id:
			continue
		var t: float = minf(left, float(sec["qty"]))
		sec["qty"] = float(sec["qty"]) - t
		left -= t
		if float(sec["qty"]) <= 1e-6:
			sec["good"] = ""
			sec["qty"] = 0.0
	return want - left


## does this caravan come today: the royal one on its week's day, an independent one on about TRADER_COME_PCT of days
func _caravan_comes_on(cv: Dictionary, vi: int, day_n: int) -> bool:
	if str(cv["convoy_kind"]) == "royal_subsidy":
		return day_n >= int(cv.get("next_visit_day", -1))
	var h: int = posmod(hash("%d|%d|%s" % [day_n, vi, str(cv["id"])]), 100)
	return h < TRADER_COME_PCT


func _town_stock(good_id: String) -> float:
	var t: float = 0.0
	for pid: String in place_ids:
		var p: Dictionary = places[pid] as Dictionary
		t += float((p["stock"] as Dictionary).get(good_id, 0.0)) + float((p["pantry"] as Dictionary).get(good_id, 0.0))
	return t


## where the town's use of each good stood when the royal caravan last left (its request is the use since)
func _royal_mark(cv: Dictionary) -> void:
	cv["mark_min"] = sim_minute
	cv["mark_used"] = (ledger["consumed"] as Dictionary).duplicate()
	cv["mark_short"] = (ledger["short"] as Dictionary).duplicate()


## the request sent back: for each good the town needs from the realm, a week's use (what was used and what it went
## short of since the last caravan, by the week) for the next week and a margin, less what the town holds now
func _royal_request(cv: Dictionary) -> Dictionary:
	var days: float = maxf(0.5, (sim_minute - float(cv.get("mark_min", sim_minute - 1440.0))) / 1440.0)
	var used_now: Dictionary = ledger["consumed"] as Dictionary
	var short_now: Dictionary = ledger["short"] as Dictionary
	var used_was: Dictionary = cv.get("mark_used", {}) as Dictionary
	var short_was: Dictionary = cv.get("mark_short", {}) as Dictionary
	var goods: Array = ROYAL_GOODS.duplicate()
	for g_s: Variant in short_now.keys():
		var g: String = str(g_s)
		if goods.has(g) or float(short_now[g]) - float(short_was.get(g, 0.0)) < 0.5:
			continue
		for k_i: Variant in CARAVAN_IMPORTS.keys():
			if (CARAVAN_IMPORTS[k_i] as Dictionary).has(g):
				goods.append(g)
				break
	var req: Dictionary = {}
	for g_v: Variant in goods:
		var g: String = str(g_v)
		var used: float = float(used_now.get(g, 0.0)) - float(used_was.get(g, 0.0)) + float(short_now.get(g, 0.0)) - float(short_was.get(g, 0.0))
		var week: float = maxf(0.0, used) / days * float(ROYAL_PERIOD_DAYS)
		var want: float = week * ROYAL_REQUEST_WEEKS - _town_stock(g)
		if want >= 1.0:
			req[g] = ceilf(want)
	return req


func _cv_base(cv: Dictionary, good_id: String) -> float:
	return float((CARAVAN_IMPORTS.get(str(cv["convoy_kind"]), {}) as Dictionary).get(good_id, 0.0))


## at home the caravan is loaded with its manifest, part by part of its stay, a part of each good in turn, as far as its
## wagons take it (the news's quantity bias read quietly: it is counted when the goods are dealt)
func _load_caravan_manifest(cv: Dictionary, vi: int) -> void:
	# the royal caravan home in Jimjam: what it took from Skywatch lands in the royal stores (what they have no room
	# for is left with the caravan's masters, booked as an overflow)
	if str(cv["convoy_kind"]) == "royal_subsidy" and jimjam_enabled:
		for sec_h: Variant in (cv.get("load", []) as Array):
			var sd: Dictionary = sec_h as Dictionary
			if str(sd.get("good", "")) != "" and float(sd.get("qty", 0.0)) > 1e-6:
				var landed: float = _jimjam().land(str(sd["good"]), float(sd["qty"]), sim_minute)
				if landed < float(sd["qty"]) - 1e-6:
					_jimjam().overflow[str(sd["good"])] = float(_jimjam().overflow.get(str(sd["good"]), 0.0)) + float(sd["qty"]) - landed
	cv["load"] = []
	var parts: int = CARAVAN_EXCHANGES[vi % CARAVAN_EXCHANGES.size()]
	var imp: Dictionary = CARAVAN_IMPORTS.get(str(cv["convoy_kind"]), {}) as Dictionary
	if str(cv["convoy_kind"]) == "royal_subsidy":
		# what the town asked for with last week's caravan (the first, a start-up load), as far as its wagons take it
		var req: Dictionary = cv.get("request", {}) as Dictionary
		if req.is_empty():
			for g0: String in imp:
				req[g0] = float(imp[g0]) * 3.0
		for g_q: Variant in req.keys():
			if jimjam_enabled:
				var want_j: float = minf(float(req[g_q]), _jimjam().available(str(g_q)))
				_jimjam().draw(str(g_q), _cv_stow(cv, str(g_q), want_j), sim_minute)
			else:
				_cv_stow(cv, str(g_q), float(req[g_q]))
		cv["manifest"] = req.duplicate()
		cv["qty"] = _cv_held(cv, str(cv["good"]))
		return
	for _p: int in range(parts):
		for g: String in imp:
			_cv_stow(cv, g, float(imp[g]) * float(_trade_bias(cv, g, "in")["qty"]))
	cv["qty"] = _cv_held(cv, str(cv["good"]))


## land a good from the caravan's hold: no more than it carries; what landed leaves the hold
func _unload_caravan(cv: Dictionary, stores: Array, good_id: String, want_qty: float, max_city_stock: float = -1.0) -> float:
	var w: float = minf(want_qty, _cv_held(cv, good_id))
	if w <= 1e-6:
		return 0.0
	var landed: float = _land_import_across_stores(stores, good_id, w, max_city_stock)
	var taken: float = _cv_take(cv, good_id, landed)
	metrics["caravan_unmanifested"] = float(metrics.get("caravan_unmanifested", 0.0)) + maxf(0.0, landed - taken)
	return landed


## an export goes only into room the wagons have
func _load_caravan(cv: Dictionary, stores: Array, good_id: String, want_qty: float, min_keep: float = 4.0) -> float:
	var w: float = minf(want_qty, _cv_room(cv, good_id))
	if w <= 1e-6:
		return 0.0
	var took: float = _book_export_from_stores(stores, good_id, w, min_keep)
	_cv_stow(cv, good_id, took)
	return took


## draw a wagon's three sections, each its good's own parcels or pieces on its strip of the bed
func _sync_wagon_load(veh_node: Node3D, cv: Dictionary, wagon_k: int) -> void:
	if veh_node == null or item_catalog == null:
		return
	var chassis: Node3D = (veh_node.get_meta("chassis_node") as Node3D) if veh_node.has_meta("chassis_node") else null
	var mount: Node3D = (chassis.get_node_or_null("CargoPropMount") if chassis != null else veh_node.get_node_or_null("CargoPropMount")) as Node3D
	if mount == null:
		return
	var old: Node = mount.get_node_or_null("Cargo")
	if old != null:
		old.free()
	var ld: Array = _cv_load(cv)
	var o: Dictionary = _wagon_sec_opts()
	var sec_w: float = (WAGON_BED["bed"] as Vector2).x / float(WAGON_SECTIONS)
	var any: bool = false
	for s_i: int in range(WAGON_SECTIONS):
		var sec: Dictionary = ld[wagon_k * WAGON_SECTIONS + s_i] as Dictionary
		var g: String = str(sec["good"])
		var nm: String = "Cargo_s%d" % s_i
		var cn: Node3D = mount.get_node_or_null(nm) as Node3D
		if g == "" or float(sec["qty"]) <= 0.1:
			if cn != null:
				cn.free()
			continue
		any = true
		var kg: float = float(sec["qty"]) * SkywatchItemCatalogScript.get_item_unit_kg(g)
		if cn != null and str(cn.get_meta("krator_good", "")) != g:
			cn.free()
			cn = null
		if cn == null:
			cn = item_catalog.call("instantiate_cargo", g, kg, "", o) as Node3D
			cn.name = nm
			cn.position = Vector3((float(s_i) - float(WAGON_SECTIONS - 1) * 0.5) * sec_w, 0.0, 0.0)
			mount.add_child(cn)
		else:
			item_catalog.call("sync_cargo", cn, kg)
	mount.visible = any


func _sync_vehicle_cargo_prop(veh_node: Node3D, good_id: String, qty: float, wagon: bool = false) -> void:
	if veh_node == null or item_catalog == null:
		return
	var chassis: Node3D = (veh_node.get_meta("chassis_node") as Node3D) if veh_node.has_meta("chassis_node") else null
	var mount: Node3D = (chassis.get_node_or_null("CargoPropMount") if chassis != null else veh_node.get_node_or_null("CargoPropMount")) as Node3D
	if mount == null:
		return
	if good_id == "" or qty <= 0.1 or not SkywatchItemCatalogScript.ITEM_SPECS.has(good_id):
		mount.visible = false
		return
	mount.visible = true
	# the load as the catalog draws an amount (godot/krator/CARGO.md): its real kilograms as full-size parcels (each holding
	# what it holds), the pieces of a stack or a bin's heap, on the cart's own bed; never a smaller prop for a smaller load
	var load_kg: float = qty * SkywatchItemCatalogScript.get_item_unit_kg(good_id)
	var hand: bool = bool(veh_node.get_meta("is_handcart", false))
	var cargo: Node3D = mount.get_node_or_null("Cargo") as Node3D
	if cargo == null or str(cargo.get_meta("krator_good", "")) != good_id:
		if cargo != null:
			cargo.free()
		cargo = item_catalog.call("instantiate_cargo", good_id, load_kg, "", cargo_bed_opts(hand, wagon)) as Node3D
		cargo.name = "Cargo"
		mount.add_child(cargo)
	else:
		item_catalog.call("sync_cargo", cargo, load_kg)


func _build_embodiment_multimeshes() -> void:
	var body_mat := StandardMaterial3D.new()
	body_mat.vertex_color_use_as_albedo = true
	body_mat.roughness = 0.78
	body_mat.cull_mode = BaseMaterial3D.CULL_DISABLED

	var c_mm := MultiMesh.new()
	c_mm.transform_format = MultiMesh.TRANSFORM_3D
	c_mm.use_colors = true
	c_mm.mesh = _build_embodied_citizen_mesh()
	c_mm.instance_count = citizens.size()
	citizens_mmi = MultiMeshInstance3D.new()
	citizens_mmi.name = "VillageSimCitizensMMI"
	citizens_mmi.multimesh = c_mm
	citizens_mmi.material_override = body_mat
	citizens_mmi.set_meta("krator", {
		"id": "VillageSimCitizensMMI",
		"kit": "skywatch-sim",
		"name": "Embodied Skywatch Citizen",
		"label": "Skywatch Village Citizen",
	})
	add_child(citizens_mmi)

	var v_mm := MultiMesh.new()
	v_mm.transform_format = MultiMesh.TRANSFORM_3D
	v_mm.use_colors = true
	v_mm.mesh = _build_embodied_citizen_mesh()
	v_mm.instance_count = NUM_CARTS + 15
	carts_mmi = MultiMeshInstance3D.new()
	carts_mmi.name = "VillageSimCartsMMI"
	carts_mmi.multimesh = v_mm
	carts_mmi.material_override = body_mat
	carts_mmi.set_meta("krator", {
		"id": "VillageSimCartsMMI",
		"kit": "skywatch-sim",
		"name": "Economy Cart Drover",
		"label": "Skywatch Cart Drover",
	})
	add_child(carts_mmi)

	vehicles_root = Node3D.new()
	vehicles_root.name = "SimVehiclesRoot"
	add_child(vehicles_root)

	_cart_nodes.clear()
	var cart_proto_specs: Array = [
		["hl_rep_farm_cart", 0, "Mule-Drawn Produce Farm-Cart"],
		["hl_rep_wagon", 0, "Yak-Drawn Four-Wheel Freight Wagon"],
		["hl_rep_farm_cart", 1, "Mule-Drawn Harvest Cart"],
		["hl_rus_cart", 0, "Donkey-Drawn Highland Rustic Cart"],
		["hl_rep_hand_cart", 0, "Hand-Drawn Bazaar Street Cart"],
		["hl_rep_wagon", 1, "Yak-Drawn Guild Flatbed Wagon"],
	]
	for ki: int in range(carts.size()):
		var ct: Dictionary = carts[ki]
		var ps: Array = cart_proto_specs[ki % cart_proto_specs.size()] as Array
		ct["proto_key"] = str(ps[0])
		ct["proto_var"] = int(ps[1])
		ct["proto_label"] = str(ps[2])
		if str(ps[0]) == "hl_rep_hand_cart":
			# a cart pulled by a person carries what that person can pull, less the cart: a strong puller's load is
			# heavier than a weak one's (the beasts' carts keep the cart's own limit)
			ct["puller_strength"] = drover_strength(ki)
			ct["cap_kg"] = maxf(60.0, KInventory.pull_cap_kg(drover_strength(ki), CART_ROLLING) - HANDCART_TARE_KG)
			# and only what its box holds: a hand cart is not a donkey cart's bed
			ct["cap_m3"] = HANDCART_CAP_M3
			ct["is_handcart"] = true
		var c_rec: Dictionary = {
			"id": str(ct["id"]),
			"name": "%s (%s)" % [str(ct["name"]), str(ps[2])],
			"key": str(ps[0]),
			"family": "Skywatch Hauling Cart",
			"culture": "jimjam",
			"sim_cart_idx": ki,
		}
		_cart_nodes.append(_spawn_vehicle_proto_node(vehicles_root, "SimCart_%02d" % ki, str(ps[0]), int(ps[1]), c_rec))

	_caravan_wagon_nodes.clear()
	var caravan_unit_specs: Array = [
		[
			["nomad_camel_cart", 0, "Royal Subsidy Camel Cart", "bactrian-camel"],
			["scyvoi_cart_supply", 0, "Crown Stipend & Folio Wagon", "yak"],
			["scyvoi_cart_supply", 1, "Raja's Factor Camel Wagon", "bactrian-camel"],
			["nomad_camel_cart", 1, "Subsidy Rice Camel Cart", "bactrian-camel"],
			["scyvoi_cart_supply", 0, "Crown Salt & Tea Wagon", "yak"],
			["hl_rus_cart", 0, "Subsidy Charcoal Cart", "donkey"],
		],
		[
			["hl_rep_wagon", 0, "Roketstad Precision Optics Wagon", "yak"],
			["fellgang_vardo_wagon", 0, "Ardent Instrument & Gear Vardo", "mule"],
			["scyvoi_cart_supply", 1, "Cempu Bronze & Tool Supply Wagon", "yak"],
			["hl_rep_wagon", 1, "Roketstad Parts Wagon", "mule"],
			["scyvoi_cart_supply", 0, "Cempu Ingot Wagon", "yak"],
			["hl_rus_cart", 0, "Guild Charcoal Cart", "donkey"],
		],
		[
			["nomad_camel_cart", 1, "Outer-Wall Qiviut Pack Cart", "bactrian-camel"],
			["hl_rus_cart", 0, "Boatmurder Alloy Salvage Cart", "donkey"],
			["scyvoi_cart_supply", 0, "Sasquatch Border-Fair Wagon", "yak"],
			["nomad_camel_cart", 0, "Outer-Wall Fireweed Pack Cart", "bactrian-camel"],
			["hl_rus_cart", 0, "Frontier Salt Cart", "donkey"],
			["scyvoi_cart_supply", 1, "Border Salvage Wagon", "yak"],
		],
		[
			["nomad_camel_cart", 0, "Izani Spice & Tea Camel Cart", "bactrian-camel"],
			["hl_rep_wagon", 1, "Two-Horns Cotton & Silk Wagon", "mule"],
			["fellgang_vardo_wagon", 0, "Erewhon Factor Vardo", "mule"],
			["nomad_camel_cart", 1, "Izani Rice Camel Cart", "bactrian-camel"],
			["hl_rep_wagon", 0, "Two-Horns Spirits Wagon", "mule"],
			["nomad_camel_cart", 0, "Izani Tea Camel Cart", "bactrian-camel"],
		],
		[
			["scyvoi_cart_supply", 1, "Oidong Historian Folio Wagon", "yak"],
			["hl_rus_cart", 0, "Taiga Birch-Tar & Amber Cart", "donkey"],
			["nomad_camel_cart", 1, "High-Pass Placer-Gold Pack Cart", "bactrian-camel"],
			["scyvoi_cart_supply", 0, "Oidong Paper Wagon", "yak"],
			["hl_rus_cart", 0, "Taiga Tar Cart", "donkey"],
			["nomad_camel_cart", 0, "High-Pass Amber Pack Cart", "bactrian-camel"],
		],
	]
	for vi: int in range(caravans.size()):
		var cv: Dictionary = caravans[vi]
		var u_specs: Array = caravan_unit_specs[vi % caravan_unit_specs.size()] as Array
		var unit_nodes: Array[Node3D] = []
		var unit_names := PackedStringArray()
		for ui: int in range(u_specs.size()):
			var us: Array = u_specs[ui] as Array
			unit_names.append(str(us[2]))
			var cv_rec: Dictionary = {
				"id": "%s_u%d" % [str(cv["id"]), ui],
				"name": "%s — %s" % [str(cv["name"]), str(us[2])],
				"key": str(us[0]),
				"family": "Royal Pass Trade Caravan",
				"culture": "jimjam" if vi == 0 else ("iron_republic" if vi == 1 else ("izani" if vi == 3 else ("historians" if vi == 4 else "frontier"))),
				"sim_caravan_idx": vi,
			}
			unit_nodes.append(_spawn_vehicle_proto_node(vehicles_root, "SimCaravan_%d_%d" % [vi, ui], str(us[0]), int(us[1]), cv_rec, str(us[3])))
		cv["unit_labels"] = ", ".join(unit_names)
		_caravan_wagon_nodes.append(unit_nodes)

	_spawn_caravaneer_actors()


## how strong the drover of cart `ki` is (the hand carts are pulled by theirs): 22 to 43, by the cart
static func drover_strength(ki: int) -> float:
	return 22.0 + float(posmod(ki * 7 + 3, 22))


func _make_caravaneer_actor_entry(
	parent: Node3D,
	node_name: String,
	seed_val: int,
	people_id: String,
	tier_id: String,
	role_title: String,
	body_id: String,
	hold_spec: Dictionary,
	rec_meta: Dictionary
) -> Dictionary:
	var is_f: bool = body_id == "mpfb_female"
	var fn_arr: Array[String] = FIRST_NAMES_F if is_f else FIRST_NAMES_M
	var full_name: String = "%s %s" % [
		fn_arr[posmod(seed_val * 7, fn_arr.size())],
		SURNAMES[posmod(seed_val * 3, SURNAMES.size())],
	]
	rec_meta["caravaneer_name"] = full_name
	rec_meta["caravaneer_role"] = role_title
	rec_meta["name"] = "%s (%s)" % [full_name, role_title]

	var holder := Node3D.new()
	holder.name = node_name
	holder.visible = false
	if people_id == "sasquatch":
		holder.scale = Vector3(1.35, 1.36, 1.35)
	holder.set_meta("krator_piece_record", rec_meta)
	parent.add_child(holder)

	var pick_area := Area3D.new()
	pick_area.name = "CaravaneerPickArea"
	pick_area.monitoring = false
	pick_area.monitorable = false
	pick_area.set_meta("krator_piece_record", rec_meta)
	var pick_cs := CollisionShape3D.new()
	var pick_cap := CapsuleShape3D.new()
	pick_cap.radius = 0.34
	pick_cap.height = 1.84
	pick_cs.shape = pick_cap
	pick_cs.position = Vector3(0.0, 0.92, 0.0)
	pick_area.add_child(pick_cs)
	holder.add_child(pick_area)

	return {
		"id": node_name,
		"name": full_name,
		"role": role_title,
		"people": people_id,
		"tier": tier_id,
		"body": body_id,
		"seed": seed_val,
		"hold_spec": hold_spec.duplicate(true) if not hold_spec.is_empty() else {},
		"rec_meta": rec_meta,
		"actor": holder,
		"fig": null,
		"playing_clip": "",
		"pose_acc": fmod(float(seed_val) * 0.05, 0.07),
		"cadence_jitter": 0.93 + 0.14 * fmod(float(seed_val) * 0.23, 1.0),
	}


func _ensure_caravaneer_fig(ce: Dictionary) -> KCharFigure:
	var existing: Variant = ce.get("fig", null)
	if existing is KCharFigure:
		return existing as KCharFigure
	var holder := ce.get("actor", null) as Node3D
	if holder == null or not KratorSimCrowdScript.has_character_pieces():
		return null
	var body_id := str(ce["body"])
	var seed_val := int(ce["seed"])
	var people_id := str(ce["people"])
	var tier_id := str(ce["tier"])
	var hold_spec: Dictionary = ce.get("hold_spec", {}) as Dictionary
	var rec_meta: Dictionary = ce.get("rec_meta", {}) as Dictionary

	var kfig := KratorSimCrowdScript.create_cached_figure(body_id)
	holder.add_child(kfig)
	kfig.set_process(false)
	var c_rec: Dictionary = KratorSimCrowdScript.build_cultural_record(seed_val, kfig.kit, people_id, tier_id)
	kfig.apply(c_rec)
	kfig.set_process(false)

	var use_hold: Dictionary = hold_spec.duplicate(true) if not hold_spec.is_empty() else {}
	if use_hold.is_empty() and c_rec.get("hold") is Dictionary:
		use_hold = (c_rec["hold"] as Dictionary).duplicate(true)
	if not use_hold.is_empty() and kfig.has_method("hold"):
		var clean_hold: Dictionary = {}
		for side_k: String in ["R", "L"]:
			var pid_v: Variant = use_hold.get(side_k, null)
			if pid_v != null and FileAccess.file_exists("%s/pieces/props/%s.glb" % [KratorSimCrowdScript.CHAR_DIR, str(pid_v)]):
				clean_hold[side_k] = str(pid_v)
		if use_hold.has("both"):
			clean_hold["both"] = bool(use_hold["both"])
		elif clean_hold.has("R") and not clean_hold.has("L") and str(clean_hold["R"]).contains("spear"):
			clean_hold["both"] = true
		if not clean_hold.is_empty():
			kfig.call("hold", clean_hold)

	for mi_c: Node in kfig.find_children("*", "MeshInstance3D", true, false):
		mi_c.set_meta("krator_piece_record", rec_meta)

	var init_clip: String = KratorSimCrowdScript._resolve_anim(kfig, "idle_5")
	kfig.play(init_clip)
	kfig.cloth = false
	kfig.step_crowd_lod(0.08 + fmod(float(seed_val) * 0.031, 0.25))
	ce["fig"] = kfig
	ce["playing_clip"] = init_clip
	return kfig


func _spawn_caravaneer_actors() -> void:
	caravaneer_actors.clear()
	if caravaneer_root != null:
		caravaneer_root.queue_free()
		caravaneer_root = null
	if not KratorSimCrowdScript.has_character_pieces():
		return

	caravaneer_root = Node3D.new()
	caravaneer_root.name = "SimCaravaneersRoot"
	add_child(caravaneer_root)

	for ki: int in range(carts.size()):
		var ct: Dictionary = carts[ki]
		var spec_d: Array = CART_DROVER_OUTFIT_ROSTER[ki % CART_DROVER_OUTFIT_ROSTER.size()] as Array
		var d_meta: Dictionary = {
			"id": "drover_%02d" % ki,
			"key": str(spec_d[1]),
			"family": "Skywatch Regional Caravaneer",
			"culture": str(spec_d[0]),
			"sim_cart_idx": ki,
		}
		var d_entry: Dictionary = _make_caravaneer_actor_entry(
			caravaneer_root,
			"SimDrover_%02d" % ki,
			8800 + ki * 41,
			str(spec_d[0]),
			str(spec_d[1]),
			str(spec_d[2]),
			str(spec_d[3]),
			spec_d[4] as Dictionary,
			d_meta
		)
		ct["drover_name"] = str(d_entry["name"])
		ct["drover_role"] = str(d_entry["role"])
		ct["drover_culture"] = str(d_entry["people"])
		caravaneer_actors.append(d_entry)

	for vi: int in range(caravans.size()):
		var cv: Dictionary = caravans[vi]
		var esc_group: Array = CARAVAN_ESCORT_OUTFIT_ROSTER[vi % CARAVAN_ESCORT_OUTFIT_ROSTER.size()] as Array
		var escort_labels := PackedStringArray()
		for wk: int in range(3):
			var spec_e: Array = esc_group[wk % esc_group.size()] as Array
			var e_meta: Dictionary = {
				"id": "escort_%d_%d" % [vi, wk],
				"key": str(spec_e[1]),
				"family": "Royal Pass Caravan Escort",
				"culture": str(spec_e[0]),
				"sim_caravan_idx": vi,
			}
			var e_entry: Dictionary = _make_caravaneer_actor_entry(
				caravaneer_root,
				"SimCaravanEscort_%d_%d" % [vi, wk],
				9400 + vi * 97 + wk * 31,
				str(spec_e[0]),
				str(spec_e[1]),
				str(spec_e[2]),
				str(spec_e[3]),
				spec_e[4] as Dictionary,
				e_meta
			)
			escort_labels.append("%s (%s)" % [str(e_entry["name"]), str(e_entry["role"])])
			caravaneer_actors.append(e_entry)
		cv["escort_roster"] = ", ".join(escort_labels)

	if carts_mmi != null and carts_mmi.multimesh != null:
		carts_mmi.multimesh.visible_instance_count = 0
		carts_mmi.visible = false


## `in_hand`: a drink or a food in the left hand ("": none), which `drink` and `ual_consume` lift, in place of what they
## carry there of their own. `by_itself`: not beside a wagon, whose turns are its crew's too: whoever walks alone turns round step by
## step, as everybody in town does
func _step_caravaneer_actor(ce: Dictionary, pos_w: Vector3, yaw_r: float, is_mv: bool, idle_clip_s: String, viewer_pos: Vector3, dt: float, move_clip_s: String = "walk", in_hand: String = "", by_itself: bool = false) -> bool:
	var actor := ce.get("actor", null) as Node3D
	if actor == null:
		return false
	var cam_dist: float = pos_w.distance_to(viewer_pos)
	var clamped_dt: float = clampf(dt, 0.0, 0.1)
	ce["moving"] = is_mv
	ce["idle_clip"] = idle_clip_s
	var want_clip: String = KratorSimCrowdScript.gait_of(ce, move_clip_s if is_mv else idle_clip_s, pos_w)
	var turn: KratorSimCrowdScript.KCharTurn = KratorSimCrowdScript.turn_person(ce, pos_w, yaw_r, clamped_dt, want_clip) if by_itself and ce.get("fig", null) != null else null
	if turn == null:
		KratorSimCrowdScript.put_round(ce)
	var drawn_at: Vector3 = turn.at if turn != null else pos_w
	var seen: bool = KratorSimCrowdScript.seen_at(actor, drawn_at)
	actor.rotation.y = turn.yaw if turn != null else yaw_r
	KratorSimCrowdScript.move_person(ce, drawn_at)
	if cam_dist >= 108.0:
		ce.erase("way")
		actor.visible = false
		return false
	var fig: Variant = ce.get("fig", null)
	if fig == null:
		fig = _ensure_caravaneer_fig(ce)
		if fig == null:
			actor.visible = false
			return false
	actor.visible = true
	if fig.has_method("set_shadow_casting"):
		fig.set_shadow_casting(cam_dist <= 30.0)
	if str(ce.get("in_hand", "")) != in_hand:
		if str(ce.get("in_hand", "")) == "":
			ce["own_hold"] = fig.held.duplicate()
		ce["in_hand"] = in_hand
		fig.hold(ce["own_hold"] if in_hand == "" else (ce["own_hold"] as Dictionary).merged({"L": in_hand, "both": false}, true))
	if turn != null:
		want_clip = turn.clip(want_clip)
		turn.looked_at(true, cam_dist)
	fig.cloth = cam_dist < 7.5
	if str(ce["playing_clip"]) != want_clip and not KratorSimCrowdScript.change_clip(ce, want_clip, seen, cam_dist < 7.5):
		ce["pose_acc"] = 0.0
		return true
	if cam_dist < 7.5:
		KratorSimCrowdScript.step_person(ce, clamped_dt, true)
	elif cam_dist < 18.0:
		KratorSimCrowdScript.step_person(ce, clamped_dt, false)
	elif cam_dist < 38.0:
		KratorSimCrowdScript.step_person(ce, clamped_dt, false, false)
	else:
		var acc: float = float(ce["pose_acc"]) + clamped_dt
		if acc >= 0.14:
			KratorSimCrowdScript.step_person(ce, acc, false, false)
			acc = 0.0
		ce["pose_acc"] = acc
	return true


func _step_vehicle_rig_and_beast(veh_node: Node3D, world_pos: Vector3, world_yaw: float, is_mv: bool, dt: float, viewer_pos: Vector3) -> void:
	if veh_node == null:
		return
	var cam_d: float = world_pos.distance_to(viewer_pos)
	if cam_d > 192.0:
		veh_node.visible = false
		veh_node.set_meta("last_world_pos", world_pos)
		return
	var was_vis: bool = veh_node.visible
	veh_node.visible = true
	var beast_e: Dictionary = veh_node.get_meta("beast_entry", {}) as Dictionary
	var b_node := beast_e.get("node", null) as Node3D

	var pose_v4 := Vector4(world_pos.x, world_pos.y, world_pos.z, world_yaw)
	# (a hand cart still settling back onto its handles is not at rest yet)
	var settling: bool = absf(float(veh_node.get_meta("handcart_tilt", 0.0))) > 0.002
	if was_vis and not is_mv and not settling and veh_node.has_meta("last_pose_v4") and (veh_node.get_meta("last_pose_v4") as Vector4).is_equal_approx(pose_v4):
		if b_node != null:
			b_node.visible = (cam_d <= 115.0)
			if cam_d <= 56.0:
				var anim_idle := beast_e.get("anim", null) as AnimationPlayer
				if anim_idle != null:
					var b_acc0: float = float(beast_e.get("acc", 0.0)) + clampf(dt, 0.0, 0.1)
					if b_acc0 >= 0.08:
						anim_idle.advance(b_acc0 * 0.85)
						b_acc0 = 0.0
					beast_e["acc"] = b_acc0
		return
	veh_node.set_meta("last_pose_v4", pose_v4)

	var lift_y: float = float(veh_node.get_meta("lift_y", 0.0))
	var yaw_off: float = float(veh_node.get_meta("yaw_offset", 0.0))

	# Wheeled kinematics (krator/wheeled.gd): the sim's road point leads the chassis by its origin, and the cart's fixed
	# (rearmost) axle trails it, rolling only along its own heading. A moving cart so comes round a corner, or follows
	# a lane change or a headway nudge, turning as a wheeled thing does: it no longer pivots on the spot or slides
	# sideways. Parked, or after a jump, it stands on the sim's own pose. The vehicle node stays on the sim's position
	# (headway and building clearance are measured there); `world_yaw` is the rig's heading from here on.
	var whl: Dictionary = veh_node.get_meta("wheeled", {}) as Dictionary
	if whl.is_empty():
		var axle_back: float = 0.0
		for ax0: Dictionary in (veh_node.get_meta("wheel_axles", []) as Array):
			var ax0_n := ax0.get("node", null) as Node3D
			if ax0_n != null:
				axle_back = maxf(axle_back, -ax0_n.position.z * cos(yaw_off))
		whl = KWheeled.new_trailer(axle_back if axle_back >= 0.3 else 1.0)
		veh_node.set_meta("wheeled", whl)
	if is_mv and was_vis and not KWheeled.needs_seat(whl, world_pos):
		KWheeled.step(whl, world_pos, dt, world_yaw)
		world_yaw = float(whl["yaw"])
	else:
		KWheeled.seat(whl, world_pos, world_yaw)

	var road_pitch: float = _sample_vehicle_road_pitch(world_pos, world_yaw)
	veh_node.global_transform = Transform3D(Basis.IDENTITY, world_pos)

	var chassis: Node3D = (veh_node.get_meta("chassis_node") as Node3D) if veh_node.has_meta("chassis_node") else null
	if chassis != null:
		var pitch_local: float = -road_pitch if absf(yaw_off) > 1.5 else road_pitch
		chassis.transform = Transform3D(Basis(Vector3.UP, world_yaw + yaw_off) * Basis(Vector3.RIGHT, pitch_local), Vector3(0.0, lift_y, 0.0))
		if veh_node.has_meta("handcart_axle"):
			# a hand cart parked rests on its handles; pulled, it tips on its axle until the handles' ends are in the
			# puller's hands, and settles back when it stops. The wheels stay where they are (they turn about the axle)
			var axle_p: Vector3 = veh_node.get_meta("handcart_axle")
			var tip_p: Vector3 = veh_node.get_meta("handcart_tip")
			var arm := Vector2(tip_p.z - axle_p.z, tip_p.y - axle_p.y)
			var a_rest: float = atan2(arm.y, -arm.x)
			var a_pull: float = asin(clampf((HANDCART_PULL_TIP_Y - axle_p.y) / arm.length(), -1.0, 1.0))
			var want_t: float = (a_pull - a_rest) if is_mv else 0.0
			var tilt: float = float(veh_node.get_meta("handcart_tilt", want_t))
			tilt = lerpf(tilt, want_t, 1.0 - exp(-HANDCART_TIP_RATE * clampf(dt, 0.0, 0.1)))
			veh_node.set_meta("handcart_tilt", tilt)
			# rotate about the axle line (the model's x through axle_p): positive lifts the model's -z end
			var rb := Basis(Vector3.RIGHT, tilt)
			chassis.transform = chassis.transform * Transform3D(rb, axle_p - rb * axle_p)

	# Advance split `WheelAxle` rotation strictly proportional to forward travel distance `d_dist / radius`!
	var prev_p_v: Variant = veh_node.get_meta("last_world_pos") if veh_node.has_meta("last_world_pos") else null
	var d_dist: float = 0.0
	var fwd_w := Vector3(sin(world_yaw), 0.0, cos(world_yaw))
	if prev_p_v is Vector3:
		var dp: Vector3 = world_pos - (prev_p_v as Vector3)
		var step_len: float = Vector2(dp.x, dp.z).length()
		if step_len > 1e-4 and step_len < 6.0:
			var dir_sgn: float = 1.0 if Vector2(dp.x, dp.z).dot(Vector2(fwd_w.x, fwd_w.z)) >= -0.05 else -1.0
			d_dist = step_len * dir_sgn
		elif is_mv:
			d_dist = KGamePace.TOWN_CART_MPS * clampf(dt, 0.0, 0.1)
	elif is_mv:
		d_dist = KGamePace.TOWN_CART_MPS * clampf(dt, 0.0, 0.1)
	veh_node.set_meta("last_world_pos", world_pos)
	if not bool(whl["reseated"]):
		d_dist = float(whl["roll"])   # what the fixed axle rolled (less than the road point's travel in a turn)

	if absf(d_dist) > 1e-5:
		var axles: Array = veh_node.get_meta("wheel_axles", []) as Array
		for ax_d: Dictionary in axles:
			var ax_n := ax_d.get("node", null) as Node3D
			if ax_n != null:
				var rad: float = maxf(0.25, float(ax_d.get("radius", 0.50)))
				var sgn: float = float(ax_d.get("sign", 1.0))
				var ang: float = fposmod(float(ax_d.get("angle", 0.0)) + (d_dist / rad) * sgn, TAU)
				ax_d["angle"] = ang
				ax_n.rotation.x = ang

	# Position & animate hitched draft beast (`yak`, `mule`, `donkey`, `bactrian-camel`) between shafts on road slope!
	if b_node != null:
		if cam_d > 115.0:
			b_node.visible = false
		else:
			b_node.visible = true
			var b_fwd: float = float(veh_node.get_meta("beast_fwd", 1.95))
			var b_pos: Vector3 = world_pos + fwd_w * b_fwd
			b_pos.y = _snap_vehicle_ground_y(b_pos)
			var b_pitch: float = _sample_vehicle_road_pitch(b_pos, world_yaw)
			b_node.global_transform = Transform3D(Basis(Vector3.UP, world_yaw) * Basis(Vector3.RIGHT, b_pitch), b_pos)
			var anim_p := beast_e.get("anim", null) as AnimationPlayer
			if anim_p != null:
				var want_b_clip: String = "walk" if is_mv else "idle_graze"
				if str(beast_e.get("playing", "")) != want_b_clip and anim_p.has_animation(want_b_clip):
					anim_p.play(want_b_clip)
					beast_e["playing"] = want_b_clip
				if cam_d <= 68.0:
					anim_p.advance(clampf(dt, 0.0, 0.1) * (1.15 if is_mv else 0.85))


func _update_embodiment(viewer_pos: Vector3, dt: float, force_reassign: bool) -> void:
	_pool_reassign_acc += dt
	_dialogue_refresh_acc += dt
	var refresh_dlg: bool = force_reassign or _dialogue_refresh_acc >= 2.0
	if refresh_dlg:
		_dialogue_refresh_acc = 0.0
	var npcs_arr: Array = (sim_crowd.get("npcs") as Array) if (sim_crowd != null and "npcs" in sim_crowd) else []

	var pool_grew: bool = npcs_arr.size() != _last_pool_size
	_last_pool_size = npcs_arr.size()
	if npcs_arr.size() >= 1 and (force_reassign or pool_grew or _pool_reassign_acc >= 0.45):
		_pool_reassign_acc = 0.0
		_reassign_rigged_pool(npcs_arr, viewer_pos)

	_walk_drawn(viewer_pos)
	var rigged_cnt: int = 0
	for slot_k_v: Variant in _slot_to_citizen.keys():
		var slot_i: int = int(slot_k_v)
		var cit_i: int = int(_slot_to_citizen[slot_i])
		if slot_i < 0 or slot_i >= npcs_arr.size() or cit_i < 0 or cit_i >= citizens.size():
			continue
		var npc_e: Dictionary = npcs_arr[slot_i] as Dictionary
		var c: Dictionary = citizens[cit_i]
		if bool(c["hidden"]):
			var act_h: Node3D = npc_e.get("actor") as Node3D
			if act_h != null:
				act_h.visible = false
			continue
		rigged_cnt += 1
		var c_pl: Dictionary = places.get(str(c["place_id"]), {}) as Dictionary
		var on_way: Variant = c.get("on_way") if bool(c["moving"]) else null
		npc_e["exact_y"] = (not bool(c["moving"]) and bool(c.get("exact_y", false))) or bool(c_pl.get("subterranean", false)) or float((c["pos"] as Vector3).y) > 6.0 or on_way != null
		if not bool(npc_e.get("talking", false)):
			var cit_changed: bool = int(npc_e.get("bound_cit_idx", -1)) != cit_i
			npc_e["bound_cit_idx"] = cit_i
			npc_e["world_pos"] = c["pos"] as Vector3
			npc_e["yaw"] = float(c["yaw"])
			npc_e["moving"] = bool(c["moving"])
			var up_it: bool = on_way != null and (on_way as Dictionary).has("ladder")
			npc_e["climbs"] = {} if on_way == null else (SkywatchLadder.climbs(on_way, c["rung"]) if up_it else ways.climbs(on_way, c["pos"] as Vector3))
			npc_e["idle_clip"] = _clip_for_citizen_activity(c)
			npc_e["on_ground"] = str(npc_e["idle_clip"]) in GROUND_SITS
			# what a porter has is on him (a crate between two of them is their team's)
			npc_e["load"] = str(c.get("porter_cargo_good", "")) if str(c.get("team_role", "")) == "" else ""
			npc_e["load_kg"] = float(c.get("porter_cargo_qty", 0.0)) * SkywatchItemCatalogScript.get_item_unit_kg(str(npc_e["load"]))
			npc_e["load_of"] = cit_i
			# a carrier of a crate walks as one carrying a heavy load, hands on the crate's handholds
			if str(c.get("team_role", "")) != "":
				npc_e["move_clip"] = "walk_carry"
			elif up_it:
				# up a bunk's ladder and in, or out of it and down
				npc_e["move_clip"] = "sleep" if on_way["part"] == "over" and int(on_way["to"]) > 0 else "ladder"
			elif npc_e.has("move_clip"):
				npc_e.erase("move_clip")
			if up_it and on_way["part"] == "over":
				npc_e["fade"] = SkywatchLadder.OVER_S * 0.9
				npc_e["goes_with"] = true        # (it is where the ladder has it: held back to get up and turn round first, it came to the rungs in one jump)
			elif npc_e.has("fade"):
				npc_e.erase("fade")
				npc_e.erase("goes_with")
			_team_hands(c, npc_e)
			if up_it and npc_e.get("fig") is KCharFigure:
				(npc_e["fig"] as KCharFigure).hands_on = SkywatchLadder.hands(on_way, c["rung"])
			if cit_changed or refresh_dlg:
				var hk_s: String = str(c.get("hero_kind", ""))
				npc_e["talk_name"] = str(c["name"])
				npc_e["talk_role"] = str(c["role"])
				npc_e["label"] = "%s · %s" % [str(c["role"]), str(c["mood"]).capitalize()]
				npc_e["talk_lines"] = build_citizen_dialogue(c)
				var actor_n: Node3D = npc_e.get("actor") as Node3D
				if actor_n != null:
					actor_n.scale = Vector3(1.35, 1.36, 1.35) if str(c["people"]) == "sasquatch" else Vector3.ONE
					var rec_meta: Dictionary = {
						"id": str(c["id"]),
						"name": "%s (%s)" % [str(c["name"]), str(c["role"])],
						"key": str(c["tier"]),
						"family": "Skywatch Hero Citizen" if hk_s != "" else "Skywatch Sim Citizen",
						"culture": str(c["people"]),
						"sim_citizen_idx": cit_i,
					}
					actor_n.set_meta("krator_piece_record", rec_meta)
					var hb: Node = actor_n.get_node_or_null("TalkHitbox")
					if hb != null:
						hb.set_meta("krator_piece_record", rec_meta)
			var fig_obj: Variant = npc_e.get("fig", null)
			if fig_obj is Object and (fig_obj as Object).has_method("hold"):
				# (nothing else is in his hands before he has set it down)
				var has_on: Variant = npc_e.get("carries")
				var want_hold: Dictionary = _hold_spec_for_citizen(c) if has_on == null or has_on.is_off() else {}
				var hold_sig: String = "%s|%s|%s" % [str(want_hold.get("L", "")), str(want_hold.get("R", "")), str(want_hold.get("both", false))]
				if str(npc_e.get("last_hold_sig", "__init__")) != hold_sig:
					npc_e["last_hold_sig"] = hold_sig
					(fig_obj as Object).call("hold", want_hold)

	if door_people.due(door_rig, dt):
		_open_doors(viewer_pos)
	_update_team_crates(viewer_pos, dt)
	var up0: int = Time.get_ticks_usec()
	if sim_crowd != null and sim_crowd.has_method("step_external_pool"):
		sim_crowd.call("step_external_pool", dt, viewer_pos, _slot_to_citizen)
	metrics["us_pool"] = lerpf(float(metrics.get("us_pool", 0.0)), float(Time.get_ticks_usec() - up0), 0.1)
	var uv0: int = Time.get_ticks_usec()

	var walk_phase_base: float = Time.get_ticks_msec() * 0.009
	var unembodied_out: int = 0
	for ci: int in range(citizens.size()):
		if not _citizen_to_slot.has(ci) and not bool(citizens[ci]["hidden"]):
			unembodied_out += 1
	metrics["embodied_multimesh"] = unembodied_out
	if citizens_mmi != null and citizens_mmi.multimesh != null:
		citizens_mmi.multimesh.visible_instance_count = 0
		citizens_mmi.visible = false

	var use_rigged_caravaneers: bool = caravaneer_actors.size() >= (carts.size() + caravans.size() * 3)
	var rigged_caravaneer_vis: int = 0
	var cmm: MultiMesh = carts_mmi.multimesh if (carts_mmi != null and carts_mmi.multimesh != null) else null
	if cmm != null:
		_mmi_to_cart_idx.resize(cmm.instance_count)
	var cw_i: int = 0

	for ki: int in range(carts.size()):
		var ct: Dictionary = carts[ki]
		var cpos: Vector3 = ct["pos"] as Vector3
		var cyaw_c: float = float(ct["yaw"])
		var is_mv: bool = bool(ct["moving"])
		var fwd_c := Vector3(sin(cyaw_c), 0.0, cos(cyaw_c))
		var right_c := Vector3(-cos(cyaw_c), 0.0, sin(cyaw_c))
		var pkey_c: String = str(ct.get("proto_key", ""))
		var is_hand: bool = (pkey_c == "hl_rep_hand_cart")
		if ki < _cart_nodes.size() and _cart_nodes[ki] != null:
			var cn: Node3D = _cart_nodes[ki]
			_step_vehicle_rig_and_beast(cn, cpos, cyaw_c, is_mv, dt, viewer_pos)
			if is_hand and is_mv and cn.visible and cn.has_meta("wheeled"):
				# the puller stays between the handles: ahead of the cart along the heading the cart really has
				cyaw_c = float((cn.get_meta("wheeled") as Dictionary).get("yaw", cyaw_c))
				fwd_c = Vector3(sin(cyaw_c), 0.0, cos(cyaw_c))
				right_c = Vector3(-cos(cyaw_c), 0.0, sin(cyaw_c))
			_sync_vehicle_cargo_prop(cn, str(ct["good"]), float(ct["qty"]))
		var d_pos: Vector3
		if is_hand:
			d_pos = cpos + fwd_c * (1.24 if is_mv else 1.05) + right_c * (0.0 if is_mv else 0.55)
		else:
			var side_w: float = 1.28 if ki % 2 == 0 else -1.28
			d_pos = cpos + fwd_c * (1.75 if is_mv else 1.55) + right_c * side_w
		d_pos.y = _snap_vehicle_ground_y(d_pos)
		var d_yaw: float = cyaw_c if is_mv else (cyaw_c + (-0.45 if ki % 2 == 0 else 0.45))
		if use_rigged_caravaneers:
			var d_idle: String = ["ual_talk", "talk_open", "idle_5", "give"][ki % 4]
			var d_move: String = "pull_handcart" if is_hand else "walk"
			if _step_caravaneer_actor(caravaneer_actors[ki], d_pos, d_yaw, is_mv, d_idle, viewer_pos, dt, d_move):
				rigged_caravaneer_vis += 1
			if is_hand:
				# between the shafts both hands are on them: what the puller carries is put away until the cart stands
				var pe: Dictionary = caravaneer_actors[ki]
				if pe.get("fig") is KCharFigure and bool(pe.get("hands_free", false)) != is_mv:
					pe["hands_free"] = is_mv
					(pe["fig"] as KCharFigure).hold({} if is_mv else (pe.get("hold_spec", {}) as Dictionary))
		elif cmm != null and cw_i < cmm.instance_count:
			var dbob: float = absf(sin(walk_phase_base + float(ki) * 1.1)) * 0.055 if is_mv else 0.0
			var loaded: bool = float(ct["qty"]) > 0.1
			var col_c := Color(0.88, 0.72, 0.36) if loaded else Color(0.58, 0.48, 0.38)
			cmm.set_instance_transform(cw_i, Transform3D(Basis(Vector3.UP, d_yaw), d_pos + Vector3(0.0, dbob, 0.0)))
			cmm.set_instance_color(cw_i, col_c)
			_mmi_to_cart_idx[cw_i] = ki
			cw_i += 1

	for vi: int in range(caravans.size()):
		var cv: Dictionary = caravans[vi]
		var vis_v: bool = bool(cv["visible"])
		var u_nodes: Array = _caravan_wagon_nodes[vi] as Array if vi < _caravan_wagon_nodes.size() else []
		if not vis_v:
			for un_h: Variant in u_nodes:
				if un_h is Node3D:
					(un_h as Node3D).visible = false
			if use_rigged_caravaneers:
				for wk_h: int in range(3):
					var ce_h: Dictionary = caravaneer_actors[carts.size() + vi * 3 + wk_h]
					var act_ch := ce_h.get("actor", null) as Node3D
					if act_ch != null:
						act_ch.visible = false
			continue
		var is_cv_mv: bool = bool(cv["moving"])
		var w_poses_v: Array = cv.get("wagon_poses", []) as Array
		for wagon_k: int in range(CARAVAN_WAGONS):
			var w_p: Vector3
			var wyaw: float
			if wagon_k < w_poses_v.size():
				var wd_k: Dictionary = w_poses_v[wagon_k] as Dictionary
				w_p = wd_k["pos"] as Vector3
				wyaw = float(wd_k["yaw"])
			else:
				var vpos: Vector3 = cv["pos"] as Vector3
				wyaw = float(cv["yaw"])
				w_p = vpos - Vector3(sin(wyaw), 0.0, cos(wyaw)) * (float(wagon_k) * 8.2)
				w_p.y = _snap_vehicle_ground_y(w_p)
			var fwd_w := Vector3(sin(wyaw), 0.0, cos(wyaw))
			var right_w := Vector3(-cos(wyaw), 0.0, sin(wyaw))
			if wagon_k < u_nodes.size() and u_nodes[wagon_k] is Node3D:
				var wn := u_nodes[wagon_k] as Node3D
				_step_vehicle_rig_and_beast(wn, w_p, wyaw, is_cv_mv, dt, viewer_pos)
				_sync_wagon_load(wn, cv, wagon_k)
			if wagon_k >= CARAVAN_ESCORTS:
				continue
			var escort_p: Vector3 = w_p + right_w * _escort_at(w_p).x * (1.0 if wagon_k % 2 == 0 else -1.0) + fwd_w * _escort_at(w_p).y
			escort_p.y = _snap_vehicle_ground_y(escort_p)
			if use_rigged_caravaneers:
				var esc_idx: int = carts.size() + vi * 3 + wagon_k
				var esc_idle: String = ["talk_open", "ual_talk", "idle_5"][wagon_k % 3]
				var in_town: Dictionary = visitors[vi * 3 + wagon_k] if visitors.size() > vi * 3 + wagon_k else {}
				if not in_town.is_empty() and bool(in_town["in_town"]):
					# gone into town while the caravan stays: drawn where it is (not at all while it sleeps or is indoors)
					if bool(in_town["hidden"]):
						var act_t := (caravaneer_actors[esc_idx] as Dictionary).get("actor", null) as Node3D
						if act_t != null:
							act_t.visible = false
					else:
						if _step_caravaneer_actor(caravaneer_actors[esc_idx], in_town["pos"] as Vector3, float(in_town["yaw"]), bool(in_town["moving"]), _visitor_clip(in_town), viewer_pos, dt, "walk", _visitor_table_prop(in_town), true):
							rigged_caravaneer_vis += 1
				elif _step_caravaneer_actor(caravaneer_actors[esc_idx], escort_p, wyaw, is_cv_mv, esc_idle, viewer_pos, dt):
					rigged_caravaneer_vis += 1
			elif cmm != null and cw_i < cmm.instance_count:
				var ebob: float = absf(sin(walk_phase_base + float(vi * 5 + wagon_k))) * 0.055 if is_cv_mv else 0.0
				var esc_col := Color(0.84, 0.30, 0.22) if vi == 0 else (Color(0.26, 0.50, 0.76) if vi == 1 else Color(0.68, 0.52, 0.30))
				cmm.set_instance_transform(cw_i, Transform3D(Basis(Vector3.UP, wyaw), escort_p + Vector3(0.0, ebob, 0.0)))
				cmm.set_instance_color(cw_i, esc_col)
				_mmi_to_cart_idx[cw_i] = 100 + vi
				cw_i += 1

	# Step Equinox Sasquatch Silent Traders when Moot is active and viewer is near NW Meadow!
	if force_reassign:
		_sync_moot_prop_mounts(false)
	if moot_active and moot_sasquatch_root != null:
		for sq_e: Dictionary in moot_sasquatch_actors:
			var sq_act := sq_e.get("actor", null) as Node3D
			var sq_fig: Variant = sq_e.get("fig", null)
			if sq_act == null or sq_fig == null:
				continue
			var sq_d: float = sq_act.global_position.distance_to(viewer_pos)
			if sq_d < 120.0:
				var acc_sq: float = float(sq_e.get("acc", 0.0)) + clampf(dt, 0.0, 0.1)
				if acc_sq >= 0.10:
					sq_fig.step_crowd_lod(acc_sq * 0.85, sq_d <= 18.0)
					acc_sq = 0.0
				sq_e["acc"] = acc_sq

	if cmm != null:
		cmm.visible_instance_count = 0 if use_rigged_caravaneers else cw_i
		carts_mmi.visible = not use_rigged_caravaneers
	metrics["us_vehicles"] = lerpf(float(metrics.get("us_vehicles", 0.0)), float(Time.get_ticks_usec() - uv0), 0.1)
	metrics["embodied_caravaneers"] = rigged_caravaneer_vis
	metrics["embodied_rigged"] = rigged_cnt


func _reassign_rigged_pool(npcs_arr: Array, viewer_pos: Vector3) -> void:
	var locked_slots: Dictionary = {}
	var locked_cits: Dictionary = {}
	for hero_i: int in range(mini(3, mini(npcs_arr.size(), citizens.size()))):
		locked_slots[hero_i] = hero_i
		locked_cits[hero_i] = hero_i

	for sk_v: Variant in _slot_to_citizen.keys():
		var si: int = int(sk_v)
		if si < 3:
			continue
		var ci_cur: int = int(_slot_to_citizen[si])
		if si < npcs_arr.size() and ci_cur >= 3 and ci_cur < citizens.size():
			var ne: Dictionary = npcs_arr[si] as Dictionary
			var c_cur: Dictionary = citizens[ci_cur]
			if bool(ne.get("talking", false)) or (not bool(c_cur["hidden"]) and (c_cur["pos"] as Vector3).distance_to(viewer_pos) < 62.0):
				locked_slots[si] = ci_cur
				locked_cits[ci_cur] = si

	_slot_to_citizen = locked_slots.duplicate()
	_citizen_to_slot = locked_cits.duplicate()

	var cands: Array = []
	for ci: int in range(3, citizens.size()):
		if _citizen_to_slot.has(ci):
			continue
		var c: Dictionary = citizens[ci]
		if bool(c["hidden"]):
			continue
		var d: float = (c["pos"] as Vector3).distance_to(viewer_pos)
		if d <= 105.0:
			cands.append([d, ci])
	cands.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))

	var cand_cursor: int = 0
	for si2: int in range(3, npcs_arr.size()):
		if _slot_to_citizen.has(si2):
			continue
		var ne2: Dictionary = npcs_arr[si2] as Dictionary
		var slot_body: String = str(ne2.get("body", "mpfb_male"))
		var slot_people: String = str(ne2.get("people", "jimjam"))
		var slot_tier: String = str(ne2.get("tier", ""))
		var chosen_k: int = -1
		for ck0: int in range(cand_cursor, cands.size()):
			var ci_t0: int = int((cands[ck0] as Array)[1])
			if not _citizen_to_slot.has(ci_t0) and str(citizens[ci_t0]["people"]) == slot_people and str(citizens[ci_t0]["tier"]) == slot_tier and str(citizens[ci_t0]["body"]) == slot_body:
				chosen_k = ck0
				break
		if chosen_k < 0:
			for ck1: int in range(cand_cursor, cands.size()):
				var ci_t1: int = int((cands[ck1] as Array)[1])
				if not _citizen_to_slot.has(ci_t1) and str(citizens[ci_t1]["people"]) == slot_people and str(citizens[ci_t1]["body"]) == slot_body:
					chosen_k = ck1
					break
		# Keep Sasquatch rigs exclusively for Sasquatch citizens (and vice-versa)!
		if chosen_k < 0 and slot_people != "sasquatch":
			for ck: int in range(cand_cursor, cands.size()):
				var ci_test: int = int((cands[ck] as Array)[1])
				if _citizen_to_slot.has(ci_test) or str(citizens[ci_test]["people"]) == "sasquatch":
					continue
				if str(citizens[ci_test]["body"]) == slot_body:
					chosen_k = ck
					break
		if chosen_k < 0 and slot_people != "sasquatch":
			for ck2: int in range(cand_cursor, cands.size()):
				var ci_t2: int = int((cands[ck2] as Array)[1])
				if not _citizen_to_slot.has(ci_t2) and str(citizens[ci_t2]["people"]) != "sasquatch":
					chosen_k = ck2
					break
		if chosen_k >= 0:
			var best_ci: int = int((cands[chosen_k] as Array)[1])
			_slot_to_citizen[si2] = best_ci
			_citizen_to_slot[best_ci] = si2
		else:
			var act_unused: Node3D = ne2.get("actor") as Node3D
			if act_unused != null:
				act_unused.visible = false

	# a crate is carried by two: with every figure already held by someone near, a carrier close to the viewer takes
	# the figure of whoever is drawn farthest off, so that a crate is never seen with one end in the air
	for th_v: Variant in team_hauls:
		for key: String in ["lead", "mate"]:
			var tci: int = int((th_v as Dictionary)[key])
			if tci < 3 or _citizen_to_slot.has(tci) or bool(citizens[tci]["hidden"]) or str(citizens[tci]["people"]) == "sasquatch":
				continue
			var td: float = (citizens[tci]["pos"] as Vector3).distance_to(viewer_pos)
			if td > 62.0:
				continue
			var far_slot: int = -1
			var far_d: float = td + 4.0
			for sk2_v: Variant in _slot_to_citizen.keys():
				var s3: int = int(sk2_v)
				var c3i: int = int(_slot_to_citizen[s3])
				if s3 < 3 or s3 >= npcs_arr.size() or bool((npcs_arr[s3] as Dictionary).get("talking", false)):
					continue
				if str((npcs_arr[s3] as Dictionary).get("people", "jimjam")) == "sasquatch" or str(citizens[c3i].get("team_role", "")) != "":
					continue
				var d3: float = (citizens[c3i]["pos"] as Vector3).distance_to(viewer_pos)
				if d3 > far_d:
					far_d = d3
					far_slot = s3
			if far_slot >= 0:
				_citizen_to_slot.erase(int(_slot_to_citizen[far_slot]))
				_slot_to_citizen[far_slot] = tci
				_citizen_to_slot[tci] = far_slot


## what a citizen is seen doing. No place here has seats of its own for them: who sits, sits on the floor (the clips of
## character/kchar_ground.gd), never in a chair's pose
static func _clip_for_citizen_activity(c: Dictionary) -> String:
	var hk: String = str(c.get("hero_kind", ""))
	var act: String = str(c["act"])
	var pid: String = str(c.get("place_id", ""))
	if hk == "phil":
		return "sleep" if act == "SLEEP" else "idle_11"
	elif hk == "ambro":
		if act == "SLEEP":
			return "sleep"
		elif act == "DRINK":
			return "drink"
		elif act == "EAT":
			return "ual_consume"
		elif pid == "sw_ephemeris_library":
			return "sit_floor_read"
		elif pid == "sw_ceremonial_sanctuary":
			return "kneel_pray"
		elif pid == "sw_summit_observatory":
			return "hold_astrolabe_sight"
		return "idle_5" if act in ["WORK", "CONTEMPLATE"] else "ual_talk"
	elif hk == "barista":
		if act == "SLEEP":
			return "sleep"
		elif act == "DRINK":
			return "drink"
		elif act == "EAT":
			return "ual_consume"
		return "pour_high_chai" if act == "WORK" else "ual_talk"
	var sd: int = int(c["seed"])
	if bool(c.get("at_eyepiece", false)) and act == "WORK":
		return "peer_eyepiece"
	if int(c.get("conv_partner_idx", -1)) >= 0 and act in ["SOCIALIZE", "RELAX"]:
		return "agree" if bool(c.get("conv_listener", false)) else ("ual_talk" if sd % 2 == 0 else "talk_open")
	match act:
		"WORK":
			var r: String = str(c["role"])
			if r.contains("Porter"):
				# waiting with the others: some sit, some stand and talk
				if str(c.get("porter_state", "")) == "rest":
					return ["sit_crosslegged", "ual_talk", "ual_sit_talk", "talk_open", "idle_5"][int(c["idx"]) % 5]
				return "give" if sd % 2 == 0 else "take"
			elif r.contains("Watcher") or r.contains("Heliographer") or r.contains("Sight-Keeper") or r.contains("Astronomer") or r.contains("Observer"):
				return "hold_astrolabe_sight" if sd % 2 == 0 else "sit_floor_write"
			elif r.contains("Collimator") or r.contains("Astrolabe Maker"):
				return "grind_lens_rotary"
			elif r.contains("Smith") or r.contains("Farrier") or r.contains("Mechanician"):
				return "hammer_anvil" if sd % 3 != 0 else "grind_lens_rotary"
			elif r.contains("Brewer"):
				return "pour_high_chai"
			elif r.contains("Baker"):
				return "knead_tandoor_slap" if sd % 2 == 0 else "give"
			elif r.contains("Hosteler") or r.contains("Cook") or r.contains("Miller"):
				return "cook_stir" if sd % 3 != 0 else "give"
			elif r.contains("Weaver") or r.contains("Tailor") or r.contains("Outfitter"):
				return "sit_floor_weave"
			elif r.contains("Clerk") or r.contains("Ephemerist") or r.contains("Factor") or r.contains("Tally") or r.contains("Binder"):
				return "sit_floor_write" if sd % 2 == 0 else "sit_floor_read"
			elif r.contains("Priest") or r.contains("Acolyte") or r.contains("Fire-Keeper"):
				return "kneel_pray" if sd % 2 == 0 else "idle_5"
			elif r.contains("Orchard"):
				return "pick_fruit" if sd % 2 == 0 else "harvest"
			elif r.contains("Farmer") or r.contains("Yeoman"):
				return "harvest" if sd % 2 == 0 else "dig"
			elif r.contains("Woodcutter"):
				return "saw"
			elif r.contains("Steward") or r.contains("Warden"):
				return "sweep" if sd % 2 == 0 else "walk_carry"
			return ["talk_open", "ual_talk", "give", "idle_3"][sd % 4]
		"EAT":
			return ["ual_consume", "sit_floor_drink", "take"][sd % 3]
		"DRINK":
			if pid in ["sw_well_north", "sw_well_south"] and sd % 2 == 0:
				return "crank_windlass"
			return ["drink", "sit_floor_drink", "take"][sd % 3]
		"SLEEP":
			return "sleep"
		"BUY":
			return ["give", "take", "talk_open"][sd % 3]
		"CONTEMPLATE":
			return ["kneel_pray", "ual_arms_folded", "idle_5"][sd % 3]
		"SOCIALIZE":
			return ["ual_talk", "talk_open", "agree"][sd % 3]
	return ["idle", "idle_3", "stretch"][sd % 3]


# ===========================================================================
# 7. TELEMETRY, STORAGE / VOLUME / MASS CARDS, DIALOGUE & INSPECTOR
# ===========================================================================

func _refresh_summary_metrics() -> void:
	var by_act: Dictionary = {
		"WORK": 0, "EAT": 0, "DRINK": 0, "BUY": 0,
		"SOCIALIZE": 0, "RELAX": 0, "CONTEMPLATE": 0, "SLEEP": 0, "WALK": 0,
	}
	var hap_sum: float = 0.0
	var eff_sum: float = 0.0
	for ci: int in range(citizens.size()):
		var c: Dictionary = citizens[ci]
		hap_sum += float(c["happiness"])
		eff_sum += float(c["eff"])
		var ak: String = str(c["act"])
		by_act[ak] = int(by_act.get(ak, 0)) + 1
		if bool(c["moving"]):
			by_act["WALK"] = int(by_act["WALK"]) + 1
	var n_f: float = maxf(1.0, float(citizens.size()))
	metrics["mean_happiness"] = hap_sum / n_f
	metrics["mean_efficiency"] = eff_sum / n_f
	metrics["by_activity"] = by_act


func get_warehouse_stocks() -> Dictionary:
	var totals: Dictionary = {}
	for gk: String in ALL_GOODS:
		totals[gk] = 0.0
	for pid: String in place_ids:
		var p: Dictionary = places[pid] as Dictionary
		if bool(p["store"]) or not (p["shop"] as Array).is_empty():
			var stk: Dictionary = p["stock"] as Dictionary
			for gk2: String in ALL_GOODS:
				totals[gk2] = float(totals[gk2]) + float(stk.get(gk2, 0.0))
	return totals


func build_citizen_dialogue(c: Dictionary) -> Array:
	var pid_s: String = str(c["place_id"])
	var pname: String = str((places[pid_s] as Dictionary)["name"]) if places.has(pid_s) else pid_s
	var hname: String = str((places[str(c["home_id"])] as Dictionary)["name"]) if places.has(str(c["home_id"])) else str(c["home_id"])
	var needs: Dictionary = c["needs"] as Dictionary
	var act: String = str(c["act"])
	var hk: String = str(c.get("hero_kind", ""))

	if hk == "phil":
		var phil_classic: String = "I don't put much trust in astrology, except when Four-Day and Thirteen are full, I always seem to meet shady dames... None of these priests here mentioned THAT in their almanac."
		var phil_live: String = ""
		if bool(c["moving"]):
			phil_live = "Just stretching my sea-legs over toward %s—a corsair's gotta sample every tavern, tea-house, and bazaar table in Karavan-Pet." % pname
		elif act == "SLEEP":
			phil_live = "Catching some shut-eye upstairs at %s before the next round of taverns opens up." % pname
		elif act == "EAT":
			phil_live = "Hot tandoor flatbread and lowland lotus-rice here at %s beats hardtack on the Ring Sea any day!" % pname
		elif act == "DRINK":
			phil_live = "Wetting my whistle at %s—this mountain air at three thousand eight hundred meters dries a man right out." % pname
		else:
			phil_live = "Holding court here at %s. If there's a livelier bar or caravan lounge in Skywatch, point me at it!" % pname
		return [phil_classic, phil_live]

	if hk == "ambro":
		var occ: Dictionary = detect_special_astrological_occasion(_current_sky_day, _current_sky_hour, _current_sky_state)
		if not occ.is_empty() and act != "SLEEP":
			return (occ["lines"] as Array).duplicate()
		if bool(c["moving"]):
			return [
				"Peace of the Six Spheres, traveler! I am Ambro—walking across the Priory toward %s for my %s." % [pname, "priestly duties" if act == "WORK" else act.to_lower()],
				"Seek me out by the Sacred Hearth on auspicious nights of the Count—such as Double Dark, Full Concordance, or Kiln-Blessed Transit—and I will gladly read the sky for you.",
			]
		elif act == "WORK":
			var duty_desc: String = "leading the Six-Moons liturgy beneath the Suspended Lunar Rood"
			if pid_s == "sw_ephemeris_library":
				duty_desc = "cross-checking the 91-day synodical tables on Royal Subsidy palm-paper in the Grand Ephemeris Library"
			elif pid_s == "sw_orrery_rotunda":
				duty_desc = "verifying the Roketstad differential brass gear-train of our Grand Mechanical Orrery"
			elif pid_s == "sw_summit_observatory":
				duty_desc = "inspecting the meridian seals of the 22-metre Raja's Eye Great Refractor"
			return [
				"Blessings upon you, traveler. I am Ambro, Astronomer-Priest of Skywatch, currently %s here at %s." % [duty_desc, pname],
				"When night falls on special astrological dates of our Jamtōkku Almanac, meet me down at the Sacred Hearth and I shall explain the alignment overhead!",
			]
		elif act == "EAT" or act == "DRINK":
			return [
				"Even an astronomer-priest must tend the mortal vessel—pausing at %s for %s before returning to the spheres." % [pname, "snowmelt spring water" if act == "DRINK" else "warm mess rations"],
			]
		elif act == "SLEEP":
			return ["Resting in Kauntavan Hōlh before the next meridian watch."]
		return [
			"I am Ambro, tending the evening incense at %s. Step to any Almanac preset on the top-left bar to witness Skywatch's sacred nights!" % pname,
		]

	if hk == "barista":
		if bool(c["moving"]):
			return [
				"One moment, friend! Ustad Chotu is stepping over to %s (%s)—back behind the brass samovars shortly!" % [pname, act.to_lower()],
			]
		elif act == "WORK":
			return [
				"Step right up to the brass samovars, traveler—fresh masala chai steeped from Kulhir-Kuppam Royal Subsidy tea leaves, cardamom, and high-pasture cream!",
				"Phil's usually propping up one of my booths when he isn't roaming the Caravanserai—take a seat and warm yourself!",
			]
		elif act == "DRINK":
			return ["Fetching a fresh pail of snowmelt water at %s—only sweet spring water makes proper Karavan-Pet chai!" % pname]
		elif act == "EAT":
			return ["Grabbing hot tandoor flatbread at %s after hours on my feet behind the tea counter!" % pname]
		elif act == "SLEEP":
			return ["Resting my bones after steaming three hundred cups of cardamom chai today..."]
		return [
			"Off shift from the Chai House samovars for an hour—catching up with caravan friends here at %s!" % pname,
		]

	var line1: String = ""
	var p_cargo: String = str(c.get("porter_cargo_good", ""))
	if p_cargo != "":
		line1 = "Make way on the ramp! I am %s, %s—hauling %.1f units of %s up to %s." % [
			str(c["name"]), str(c["role"]), float(c["porter_cargo_qty"]), str(GOOD_LABELS.get(p_cargo, p_cargo)), pname
		]
	elif bool(c["moving"]):
		line1 = "Blessings of the Six Moons! I am %s, %s—walking over to %s for %s." % [str(c["name"]), str(c["role"]), pname, act.to_lower()]
	elif act == "WORK":
		line1 = "I am %s (%s), on duty here at %s. Working efficiency is %d%% today." % [str(c["name"]), str(c["role"]), pname, int(round(float(c["eff"]) * 100.0))]
		var tr_i := trade_of(str(c.get("work_id", "")))
		if tr_i != "":
			line1 += " %s skill %d." % [tr_i.capitalize(), int(work_skill(c, tr_i))]
	elif act == "DRINK":
		line1 = "Drawing cool snowmelt spring water here at %s before returning to my duties." % pname
	elif act == "EAT":
		line1 = "Sharing a warm meal of lowland rice, tandoor flatbread, and spiced chai at %s." % pname
	elif act == "BUY":
		var eg: String = str(c["errand_kind"])
		line1 = "Running an errand at %s (%s) to keep our household stocked at %s." % [pname, eg if eg != "" else "market browsing", hname]
	elif act == "CONTEMPLATE":
		line1 = "Keeping quiet contemplation under the Count of the Moons at %s." % pname
	else:
		line1 = "Taking a breather at %s. Our home is %s." % [pname, hname]

	var line2: String = "Mood: %s (%d/100) · Purse %s · Hunger %d%% · Thirst %d%% · Tool (%s) wear %d%%." % [
		str(c["mood"]).capitalize(),
		int(round(float(c["happiness"]))),
		citizen_purse_text(c),
		int(round(float(needs["eat"]))),
		int(round(float(needs["drink"]))),
		str(c["tool_name"]).replace("_", " "),
		int(round(float(c["tool_wear"]) * 100.0)),
	]
	# and the news, if this one has heard any worth telling
	var news_line: String = get_citizen_news_line(int(c["idx"])) if act != "SLEEP" else ""
	var said: Array = [line1, line2]
	if unrest != null and _unrest_stage_i >= 1 and act != "SLEEP":
		var why: String = str(unrest.grievance().get("label", "hard days"))
		said.append(["", "There's grumbling, and I'll not say it is wrong: %s.", "We stood before the Priory to be heard: %s.", "Hands are down till it is answered: %s.", "It has gone past asking: %s."][_unrest_stage_i] % why)
	if news_line != "":
		said.append(news_line)
	return said


static func _disposition_label(disp_score: float) -> String:
	if disp_score >= 70.0:
		return "Warm / Devoted"
	elif disp_score >= 45.0:
		return "Friendly"
	elif disp_score >= 20.0:
		return "Cordial"
	elif disp_score >= -15.0:
		return "Neutral"
	elif disp_score >= -50.0:
		return "Wary"
	return "Hostile"


# ---------------------------------------------------------------------------------------------------------------------
# News (KNews, krator/news.gd). A caravan comes in with what had happened at home by the day it set out; its people
# tell it to whoever they fall in with and hear the town's news back; townsfolk in company pass it on, a little less
# of it left at each mouth; what is written (a decree, the Historians' dispatches) is posted at the depot and read
# whole; the heliograph brings the urgent word a day after it happened, thin, days before the caravan with the story.
# The town's own events (a caravan in, the subsidy come or late, a staple short, a kept sky, a wedding) go the same
# rounds, and leave with the caravans: `news.abroad` is what each of the caravans' homes knows of Skywatch, and when.
# Nothing here touches goods or money. Holders: "c:<citizen idx>", "cv:<caravan id>", "notice:<place id>", "helio:<source id>".
# ---------------------------------------------------------------------------------------------------------------------

func _news_ready() -> bool:
	if not news_enabled:
		return false
	if news == null:
		news = KNews.new()
		if not news.load_data():
			news_enabled = false
			return false
	return true


func _news_src(cv: Dictionary) -> Dictionary:
	return news.sources.get(str(cv["convoy_kind"]), {}) if news != null else {}


## a holder's name, as a citizen would say it
func _news_label(holder: String) -> String:
	if holder.begins_with("cv:"):
		for cv_v: Variant in caravans:
			if "cv:" + str((cv_v as Dictionary)["id"]) == holder:
				return str(_news_src(cv_v as Dictionary).get("teller", "a caravaneer"))
		return "a caravaneer"
	if holder.begins_with("c:"):
		var ci: int = int(holder.substr(2))
		return str(citizens[ci]["name"]) if ci >= 0 and ci < citizens.size() else "someone"
	if holder.begins_with("notice:"):
		var pid: String = holder.substr(7)
		return "the notice at %s" % (str((places[pid] as Dictionary)["name"]) if places.has(pid) else "the gate")
	if holder.begins_with("helio:"):
		return "the heliograph"
	if holder == "player":
		return "the stranger"
	return ""


func _news_count(key: String, n: int) -> void:
	if n != 0:
		metrics[key] = int(metrics.get(key, 0)) + n


## a local event, and those who saw it (they have it whole, and their households with them)
func _news_event(kind: String, vals: Dictionary, id: String, witnesses: Array) -> String:
	if not _news_ready():
		return ""
	var nid: String = news.local(kind, vals, sim_minute, id)
	if nid == "":
		return ""
	_news_count("news_local_events", 1)
	for w_v: Variant in witnesses:
		var wi: int = int(w_v)
		if wi < 0 or wi >= citizens.size():
			continue
		news.learn("c:%d" % wi, nid, sim_minute)
		var hid: String = str(citizens[wi]["home_id"])
		if places.has(hid):
			for r_v: Variant in ((places[hid] as Dictionary).get("residents", []) as Array):
				news.learn("c:%d" % int(r_v), nid, sim_minute, "c:%d" % wi, 1, KNews.RETELL_FID)
	return nid


## who is at a place (or works there) and awake
func _news_people_of(pid: String) -> Array:
	var out: Array = []
	for c: Dictionary in citizens:
		if str(c["act"]) != "SLEEP" and ((str(c["place_id"]) == pid and sim_minute >= float(c["travel_end_min"])) or str(c["work_id"]) == pid):
			out.append(int(c["idx"]))
	return out


## a caravan's dealings at its depot: it and a few of those there tell each other the news
func _news_at_depot(cv: Dictionary, now_min: float) -> void:
	if not _news_ready():
		return
	var holder: String = "cv:" + str(cv["id"])
	var there: Array = _news_people_of(str(cv["depot_id"]))
	for j: int in range(mini(3, there.size())):
		var ci: int = int(there[(j + int(floorf(now_min / 60.0))) % there.size()])
		_news_count("news_from_caravans", news.tell(holder, "c:%d" % ci, now_min, 1).size())
		_news_count("news_to_caravans", news.tell("c:%d" % ci, holder, now_min, 1).size())


## a caravan is in: it has what happened at home up to the day it set out, the written part of it goes up at the
## depot, and that it is in is itself the day's talk
func _news_caravan_in(cv: Dictionary, now_min: float) -> void:
	if not _news_ready():
		return
	var src: Dictionary = _news_src(cv)
	if src.is_empty():
		return
	var day_n: int = int(floorf(now_min / 1440.0))
	var holder: String = "cv:" + str(cv["id"])
	var set_out: int = day_n - int(src.get("days", 3))
	var got: Array = news.load_carrier(holder, str(src["id"]), int(cv.get("news_day", set_out - 12)) + 1, set_out, now_min, int(src.get("cap", 3)))
	for rel_v: Variant in (src.get("relays", []) as Array):
		got.append_array(news.load_carrier(holder, str(rel_v), set_out - 10, set_out - 2, now_min, 1))
	cv["news_day"] = set_out
	_news_count("news_brought", got.size())
	var depot: String = str(cv["depot_id"])
	if bool(src.get("notice", false)):
		for id_v: Variant in got:
			if bool((news.items[str(id_v)] as Dictionary)["official"]):
				news.learn("notice:" + depot, str(id_v), now_min, holder, 1, 1.0)
				_news_count("news_posted", 1)
	var seen: Array = _news_people_of(depot)
	var depot_name: String = (str((places[depot] as Dictionary)["name"]) if places.has(depot) else depot).split(" — ")[0]
	_news_event("arrival", {"name": str(cv["name"]), "where_name": depot_name, "where": depot, "topic": "in:" + str(cv["id"])}, "l:in:%s:%d" % [str(cv["id"]), day_n], seen)
	if str(cv["convoy_kind"]) == "royal_subsidy":
		_news_flags["subsidy_day"] = day_n
		_news_event("subsidy", {"where": depot}, "l:subsidy:%d" % day_n, seen)
	_news_at_depot(cv, now_min)


## a caravan is off: what it heard of the town goes home with it, and is known there when it gets there
func _news_caravan_out(cv: Dictionary, now_min: float) -> void:
	if not _news_ready():
		return
	var src: Dictionary = _news_src(cv)
	if src.is_empty():
		return
	_news_count("news_carried_out", news.carry_out("cv:" + str(cv["id"]), str(src["id"]), now_min + float(src.get("days", 3)) * 1440.0))


## one of a caravan's people and a citizen have a word: two things each way
func _news_visitor_chat(v: Dictionary, c: Dictionary, now_min: float) -> void:
	if not _news_ready():
		return
	var holder: String = "cv:" + str((caravans[int(v["vi"])] as Dictionary)["id"])
	var ch: String = "c:%d" % int(c["idx"])
	_news_count("news_from_caravans", news.tell(holder, ch, now_min, 2).size())
	_news_count("news_to_caravans", news.tell(ch, holder, now_min, 2).size())


## every ten minutes: those in company pass on what they know, in passing talk (a thing is told on its chance: weighty
## news most times, small talk seldom). At leisure, at table or at a counter one falls into talk every twenty minutes
## or so; at work once an hour. A notice is read by a few of those who stand by it.
func _tick_news(bucket: int, now_min: float) -> void:
	if not _news_ready() or news.items.is_empty():
		return
	var by_place: Dictionary = {}
	for c: Dictionary in citizens:
		if str(c["act"]) == "SLEEP" or now_min < float(c["travel_end_min"]):
			continue
		var pid: String = str(c["place_id"])
		if not by_place.has(pid):
			by_place[pid] = []
		(by_place[pid] as Array).append(int(c["idx"]))
	var told: int = 0
	var read: int = 0
	for pid2: String in by_place:
		var here: Array = by_place[pid2]
		var nh: String = "notice:" + pid2
		if news.known.has(nh):
			for j: int in range(mini(4, here.size())):
				read += news.tell(nh, "c:%d" % int(here[(bucket + j) % here.size()]), now_min, 1, 1.0).size()
		if here.size() < 2:
			continue
		var talkers: Array = []
		for ci_v: Variant in here:
			var act: String = str(citizens[int(ci_v)]["act"])
			if (bucket + int(ci_v)) % (2 if act in ["SOCIALIZE", "RELAX", "EAT", "DRINK", "BUY"] else 6) == 0:
				talkers.append(int(ci_v))
		var n: int = talkers.size()
		if n < 2:
			continue
		var off: int = (bucket + int(KNews.h32(pid2) % 97)) % n
		for j2: int in range(0, n - 1, 2):
			told += news.exchange("c:%d" % int(talkers[(off + j2) % n]), "c:%d" % int(talkers[(off + j2 + 1) % n]), now_min, 1, bucket)
	_news_count("news_tellings", told)
	_news_count("news_read", read)


## once a day: old news is forgotten; the heliograph's urgent word; the town's own events
func _tick_news_daily(day_n: int, now_min: float) -> void:
	if not _news_ready():
		return
	news.tidy(now_min)
	# the heliograph: the urgent word from a source on a signal line, a day after it happened and little of it
	for key: String in news.sources:
		var src: Dictionary = news.sources[key]
		if not bool(src.get("helio", false)):
			continue
		for r_v: Variant in news.from_abroad(str(src["id"]), day_n - 1):
			if not bool((r_v as Dictionary)["urgent"]):
				continue
			var hid: String = news.add(r_v as Dictionary)
			var hh: String = "helio:" + str(src["id"])
			news.learn(hh, hid, now_min, "", 0, 0.62)
			for c: Dictionary in citizens:
				if str(c["role"]).contains("Heliograph"):
					_news_count("news_by_heliograph", news.tell(hh, "c:%d" % int(c["idx"]), now_min, 2, 1.0).size())
	# the stores: a staple short or going cheap, by its price (which is its stock against what the town is used to)
	var at_market: Array = []
	for c2: Dictionary in citizens:
		if places.has(str(c2["work_id"])) and not ((places[str(c2["work_id"])] as Dictionary).get("shop", []) as Array).is_empty():
			at_market.append(int(c2["idx"]))
	for g2: String in NEWS_STAPLES:
		var pf: float = price_factor(g2)
		var kind: String = "shortage" if pf >= PRICE_SHORT else ("glut" if pf <= PRICE_GLUT else "")
		if kind != "" and int(_news_flags.get(kind + g2, -99)) < day_n - 3:
			_news_flags[kind + g2] = day_n
			_news_event(kind, {"good": g2.replace("_", " "), "data": {"good": g2, "dir": 1 if kind == "shortage" else -1}, "topic": "stores:" + g2}, "l:%s:%s:%d" % [kind, g2, day_n], at_market)
	# the subsidy: late by three days and more, the town says so
	if not _news_flags.has("subsidy_day"):
		_news_flags["subsidy_day"] = day_n
	else:
		var late: int = day_n - int(_news_flags["subsidy_day"])
		if late >= 3 and late % 2 == 1:
			_news_event("subsidy_late", {"n": late}, "l:sublate:%d" % day_n, at_market)
	# the sky: a night the almanac named, kept by the Priory
	var occ: Dictionary = detect_special_astrological_occasion(float(day_n), 22.5)
	if not occ.is_empty() and int(_news_flags.get("sky" + str(occ.get("id", "")), -99)) < day_n - 2:
		_news_flags["sky" + str(occ.get("id", ""))] = day_n
		var watchers: Array = []
		for c3: Dictionary in citizens:
			var role3: String = str(c3["role"])
			if role3.contains("Astronomer") or role3.contains("Watcher") or role3.contains("Observer") or role3.contains("Heliograph") or role3.contains("Sight-Keeper"):
				watchers.append(int(c3["idx"]))
		_news_event("sky", {"title": str(occ.get("title", "the night"))}, "l:sky:%s:%d" % [str(occ.get("id", "")), day_n], watchers)


# ---------------------------------------------------------------------------------------------------------------------
# News moves trade. Three things, none of which makes or loses a measure or a coin (every landing, sale and payment is
# booked as before; only how much and for how much changes):
#  1. A price for every good that moves with the town's stock of it: against what the town has lately been used to
#     holding (a slow average), half the stock is about 1.4 times the price and double is about 0.7. Citizens pay it at
#     the stalls, a caravan's people pay it there too, and a good far enough off its usual price is itself news
#     (short, or going cheap), which leaves with the caravans.
#  2. A caravan trades by what it knows of its own home's market (it carries that news in: dear at home, it takes more
#     of it from here and brings less; cheap at home, the other way) and by what its home has heard of this town's
#     stores (a shortage heard there brings more on the caravans from there, for some days after the news got there,
#     which is days after it happened: relief comes late, and keeps coming a while after it is needed).
#  3. Knowing is worth money: a caravan pays over the usual price for what is dear at its home only to a seller who
#     has heard that it is (the caravan's own people tell it in the town; a stallkeeper who has not heard sells as ever).
# ---------------------------------------------------------------------------------------------------------------------

## once an hour: the town's stock of each good against its slow average, and the price that makes
func _tick_prices(hrs: float) -> void:
	KTownMoney.ema_prices(get_total_city_holdings(), ALL_GOODS, _price_ref, _price_fac, hrs,
		{"memory_h": PRICE_MEMORY_H, "lo": PRICE_MIN, "hi": PRICE_MAX})


## what a good costs here now, as a multiple of its usual price
func price_factor(good: String) -> float:
	return float(_price_fac.get(good, 1.0))


## does anyone who sells at one of these places know this piece of news
func _news_seller_knows(place_list: Array, news_id: String) -> bool:
	for c: Dictionary in citizens:
		if place_list.has(str(c["work_id"])) and news.knows("c:%d" % int(c["idx"]), news_id):
			return true
	for pid_v: Variant in place_list:
		if news.knows("notice:" + str(pid_v), news_id):
			return true
	return false


## what the news does to a caravan's trade in a good. `role` "in": the caravan lands it here; "out": it takes it
## away. `sellers`: the places it deals at (for what their people have heard). -> {qty, price}: multiples of how much
## it would bring or take and of the usual price, and `why`: the news that did it
func _trade_bias(cv: Dictionary, good: String, role: String, sellers: Array = []) -> Dictionary:
	var out: Dictionary = {"qty": 1.0, "price": 1.0, "why": []}
	if news == null or not news_trade_enabled:
		return out
	var src: Dictionary = _news_src(cv)
	if src.is_empty():
		return out
	var q: float = 1.0
	var p: float = 1.0
	var holder: String = "cv:" + str(cv["id"])
	# what the caravan knows of its home's market
	for id: String in news.what(holder):
		var r: Dictionary = news.items.get(id, {})
		var d: Dictionary = r.get("data", {})
		if r.is_empty() or str(r["source"]) == "local" or str(d.get("good", "")) != good:
			continue
		var dir: float = float(d.get("dir", 0.0))
		var f: float = news.fresh(id, sim_minute)
		if role == "out":
			q *= 1.0 + 0.45 * dir * f
			if dir < 0.0:
				p *= 1.0 + 0.15 * dir * f
			elif _news_seller_knows(sellers, id):
				p *= 1.0 + 0.25 * dir * f
		else:
			q *= 1.0 - 0.35 * dir * f
			p *= 1.0 + 0.25 * dir * f
		(out["why"] as Array).append(id)
	# what its home has heard of this town's stores
	for k_v: Variant in news.known_abroad(str(src["id"]), sim_minute):
		var k: Dictionary = k_v
		var rec: Dictionary = k["rec"]
		var kind: String = str(rec["kind"])
		if not (kind in ["shortage", "glut"]) or str((rec.get("data", {}) as Dictionary).get("good", "")) != good:
			continue
		var f2: float = clampf(1.0 - (sim_minute - float(k["arrive"])) / (NEWS_ACTS_DAYS * 1440.0), 0.0, 1.0) * float(k["fid"])
		if f2 <= 0.0:
			continue
		var short: bool = kind == "shortage"
		if role == "in":
			q *= 1.0 + (0.6 if short else -0.4) * f2
		else:
			q *= 1.0 + (-0.5 if short else 0.4) * f2
		(out["why"] as Array).append(str(k["id"]))
	out["qty"] = clampf(q, 0.3, 2.2)
	out["price"] = clampf(p, 0.7, 1.6)
	return out


## the goods the news could be moving a caravan's trade in (those its own news and its home's news of this town name)
func _trade_goods(cv: Dictionary) -> Array:
	var out: Array = []
	if news == null:
		return out
	for id: String in news.what("cv:" + str(cv["id"])):
		var g: String = str(((news.items.get(id, {}) as Dictionary).get("data", {}) as Dictionary).get("good", ""))
		if g != "" and not out.has(g):
			out.append(g)
	for id2: String in (news.abroad.get(str(_news_src(cv).get("id", "")), {}) as Dictionary):
		var rec: Dictionary = ((news.abroad[str(_news_src(cv)["id"])] as Dictionary)[id2] as Dictionary)["rec"]
		var g2: String = str((rec.get("data", {}) as Dictionary).get("good", ""))
		if g2 != "" and not out.has(g2):
			out.append(g2)
	return out


## how much of a good a caravan lands or takes, for the usual measure of it (and the count kept of what the news did)
func _tq(cv: Dictionary, good: String, role: String) -> float:
	var b: float = float(_trade_bias(cv, good, role)["qty"])
	if b > 1.02:
		_news_count("news_trades_more", 1)
	elif b < 0.98:
		_news_count("news_trades_less", 1)
	return b


## the price a caravan pays or asks for a good, as a multiple of the usual (it deals at its depot)
func _tp(cv: Dictionary, good: String, role: String) -> float:
	var b: float = float(_trade_bias(cv, good, role, [str(cv["depot_id"])])["price"])
	if absf(b - 1.0) > 0.01:
		_news_count("news_prices_moved", 1)
	return b


## what the news is doing to trade now, for a panel or a test: a row for each caravan and good it has moved
func get_trade_report() -> Dictionary:
	var rows: Array = []
	if news != null:
		for cv: Dictionary in caravans:
			for g: String in _trade_goods(cv):
				for role: String in ["in", "out"]:
					if not (((CARAVAN_TRADE.get(str(cv["convoy_kind"]), {}) as Dictionary).get(role, []) as Array).has(g)):
						continue
					var b: Dictionary = _trade_bias(cv, g, role, [str(cv["depot_id"])])
					if absf(float(b["qty"]) - 1.0) > 0.01 or absf(float(b["price"]) - 1.0) > 0.01:
						var why: Array = []
						for id_v: Variant in (b["why"] as Array):
							var rec: Dictionary = news.items.get(str(id_v), {})
							if rec.is_empty():
								for sk: String in news.abroad:
									if (news.abroad[sk] as Dictionary).has(str(id_v)):
										rec = ((news.abroad[sk] as Dictionary)[str(id_v)] as Dictionary)["rec"]
							why.append(str(rec.get("text", id_v)))
						rows.append({"caravan": str(cv["id"]), "good": g, "role": role, "qty": float(b["qty"]), "price": float(b["price"]), "why": why})
	var prices: Dictionary = {}
	for g2: String in _price_fac:
		if absf(float(_price_fac[g2]) - 1.0) > 0.02:
			prices[g2] = float(_price_fac[g2])
	return {"rows": rows, "prices": prices}


# ---------------------------------------------------------------------------------------------------------------------
# Unrest (KUnrest, krator/unrest.gd; core/simulation/PLAN-POLITICS.md section 1). The town's temper is how far up the
# bowl it sits. What presses on it here: a staple short (by its price), empty bowls, wages the treasury could not pay,
# the Raja's subsidy late, the town's ill regard for the Raja (by the news it has heard: his hard decrees), and hard
# days (the town's mean happiness). The Priory pushes back in proportion, the stronger for the town's good regard.
# What a stage is here: grumble is said aloud (a citizen asked says the grievance, and it is news); at demand some of
# the town stand before the Priory in the hour before supper; at strike some hands are down, and it is a crisis the Priory answers a day
# on, by the grievance: a dole from its treasury (coin moved to the working hands, none made), or with an empty
# treasury its guards, which ends it sooner and rankles after. Treason opens only to the player's push
# (unrest_player_push). Every stage, crisis and answer is news, and leaves with the caravans: the world's sense of
# Skywatch's strength falls with it.
# ---------------------------------------------------------------------------------------------------------------------

func _tick_unrest(hrs: float, hour_i: int) -> void:
	if not unrest_enabled:
		return
	if unrest == null:
		unrest = KUnrest.new()
		unrest.pushback = UNREST_PUSHBACK
		unrest.auto_answer = false
	# a staple short
	for g: String in NEWS_STAPLES:
		var pf: float = price_factor(g)
		unrest.press("short:" + g, (pf - 1.15) if pf >= 1.2 else 0.0, "no %s to be had" % g.replace("_", " "), "relief", "world", "skywatch")
	# empty bowls
	var hungry: int = 0
	for c: Dictionary in citizens:
		if float((c["needs"] as Dictionary)["eat"]) >= 78.0:
			hungry += 1
	var hungry_share: float = float(hungry) / float(maxi(1, citizens.size()))
	unrest.press("hunger", hungry_share * 3.0 if hungry_share > 0.04 else 0.0, "empty bowls", "relief", "world", "skywatch")
	# wages unpaid, the subsidy late
	var unpaid: float = float(metrics.get("wages_unpaid_share", 0.0))
	unrest.press("unpaid", 0.8 * unpaid if unpaid > 0.05 else 0.0, "wages unpaid", "pay", "world", "raja")
	var late: int = int(floorf(sim_minute / 1440.0)) - int(_news_flags.get("subsidy_day", int(floorf(sim_minute / 1440.0))))
	unrest.press("subsidy_late", minf(0.4, 0.1 * float(late - 2)) if late >= 3 else 0.0, "the Raja's subsidy late", "pay", "world", "raja")
	# the town's regard for the Raja, by what it has heard of him (reckoned four times a day)
	if news != null and hour_i % 6 == 0:
		var holders: Array = []
		for ci: int in range(citizens.size()):
			holders.append("c:%d" % ci)
		_unrest_tone = news.standing(holders, "raja", sim_minute)
	unrest.press("decrees", 1.2 * (-_unrest_tone - 0.05) if _unrest_tone < -0.05 else 0.0, "the Raja's hard decrees", "crackdown", "world", "raja")
	_unrest_player_from_talk(hour_i)
	unrest.goodwill = clampf(maxf(_unrest_tone, 0.0) * 1.0, 0.0, 0.5) + _unrest_calm
	# hard days
	var mean_h: float = float(metrics.get("mean_happiness", 60.0))
	unrest.press("mood", 0.8 * (50.0 - mean_h) / 50.0 if mean_h < 50.0 else 0.0, "hard days", "relief", "world", "skywatch")
	unrest.step(hrs * 60.0, sim_minute)
	_unrest_stage_i = unrest.stage_index()
	_unrest_events(hour_i)
	metrics["unrest_level"] = unrest.level()
	metrics["unrest_stage_i"] = _unrest_stage_i


## who sees a turn in the town's temper: those at the forecourt, and one in nine of the rest
func _unrest_witnesses(hour_i: int) -> Array:
	var out: Array = []
	for c: Dictionary in citizens:
		if str(c["act"]) != "SLEEP" and (str(c["place_id"]) == UNREST_PLAZA or posmod(int(c["idx"]) + hour_i, 9) == 0):
			out.append(int(c["idx"]))
	return out


func _unrest_events(hour_i: int) -> void:
	for e_v: Variant in unrest.take_events():
		var e: Dictionary = e_v
		var g: Dictionary = e.get("grievance", {})
		var label: String = str(g.get("label", "hard days"))
		match str(e["kind"]):
			"stage":
				_news_count("unrest_stage_changes", 1)
				var to: String = str(e["to"])
				if to == "calm":
					_news_event("unrest_calm", {}, "l:unrest:calm:%d" % hour_i, _unrest_witnesses(hour_i))
				elif bool(e["up"]) and to in ["grumble", "demand", "strike"]:
					_news_event("unrest_" + to, {"grievance": label}, "l:unrest:%s:%d" % [to, hour_i], _unrest_witnesses(hour_i))
			"crisis":
				_news_count("unrest_crises", 1)
				_news_event("crisis", {"grievance": label}, "l:crisis:%d" % hour_i, _unrest_witnesses(hour_i))
			"answer_due":
				_unrest_answer(e, hour_i)
			"tipped":
				metrics["unrest_tipped"] = 1


## the Priory answers a standing crisis: by the grievance, and by what its treasury can bear
func _unrest_answer(e: Dictionary, hour_i: int) -> void:
	var measure: String = str(e.get("measure", "crackdown"))
	var paid: float = 0.0
	if measure in ["relief", "pay"]:
		# a dole from the treasury into every working hand: coin moved, none made
		var hands: Array = []
		for c: Dictionary in citizens:
			if not bool(c["dependant"]):
				hands.append(c)
		var each: float = minf(UNREST_DOLE_T, treasury_talents() * 0.3 / float(maxi(1, hands.size())))
		if each >= 0.1:
			_crown_rupees_for(_mr(each) * hands.size())
			for c2: Dictionary in hands:
				paid += float(kmoney.call("pay", "crown:skywatch", "cit:%d" % int(c2["idx"]), _mr(each), "the Priory's dole")) / KMoney.MINOR / RUPEES_PER_TALENT
		else:
			measure = "crackdown"            # an empty treasury has only its guards
	unrest.relieve(measure, sim_minute)
	_unrest_stage_i = unrest.stage_index()
	_news_count("unrest_answers", 1)
	if measure == "crackdown":
		_news_count("unrest_crackdowns", 1)
		_news_event("crackdown", {}, "l:crackdown:%d" % hour_i, _unrest_witnesses(hour_i))
	else:
		metrics["unrest_dole_talents"] = float(metrics.get("unrest_dole_talents", 0.0)) + paid
		_news_event("relief", {"n": int(roundf(paid))}, "l:relief:%d" % hour_i, _unrest_witnesses(hour_i))


## the player's push on the town's temper (a deed of theirs, named): the only way past strike. -> how much it took
func unrest_player_push(amount: float, label: String, remedy: String = "crackdown") -> float:
	if unrest == null:
		_tick_unrest(0.0, int(floorf(sim_minute / 60.0)))
	if unrest == null:
		return 0.0
	var got: float = unrest.push(amount, label, "player", remedy, "player")
	_unrest_stage_i = unrest.stage_index()
	return got


## the player takes away part of the Priory's push back (0..1: the relief robbed, the guard bribed)
func unrest_player_hinder(share: float) -> void:
	if unrest == null:
		_tick_unrest(0.0, int(floorf(sim_minute / 60.0)))
	if unrest != null:
		_unrest_hinder_set = clampf(share, 0.0, 1.0)
		unrest.hindered = maxf(unrest.hindered, _unrest_hinder_set)


## the town's temper for a panel or a test
func get_unrest_report() -> Dictionary:
	return unrest.report() if unrest != null else {"level": 0.0, "stage": "calm", "grievances": []}


# ---------------------------------------------------------------------------------------------------------------------
# The player's hand on the town's temper, through talk (the talk window asks get_talk_actions / do_talk_action).
#  - Stir up: the player says the town's grievance aloud to a citizen who will listen (disposition 40 and over). It is a
#    piece of news from then on: it goes from mouth to mouth like any other, and the player's push on the temper is by
#    how far it has gone and how new it is. One telling is nothing much; a talkative town does the rest.
#  - Speak for the Priory: the same, the other way (to one who trusts the player: 50 and over): the further it has
#    gone, the stronger the Priory's push back.
#  - Ask them to look away: one of the Priory's own hands (a guard, a sentinel, a steward, a warden) who thinks well
#    of the player (65 and over) lets things lie for two days: each takes some of the push back away. It spends regard.
#  - The Priory answers talk with talk: said widely enough against it, it posts a denial at the forecourt, which goes
#    round like any news; the more have read it, the less the stranger's word presses (it is not unsaid).
# The talk is about the player, so it is the player's name too: it leaves with the caravans (news.standing_abroad of
# "player").
# ---------------------------------------------------------------------------------------------------------------------

## the live piece of the player's talk of a kind that has gone farthest: {id, reach (the share of the town that has it), fresh}
func _player_talk_reach(kind: String) -> Dictionary:
	var best: Dictionary = {"id": "", "reach": 0.0, "fresh": 0.0}
	if news == null:
		return best
	for id: String in news.items:
		if str((news.items[id] as Dictionary)["kind"]) != kind:
			continue
		var fr: float = news.fresh(id, sim_minute)
		if fr <= 0.0:
			continue
		var n: int = 0
		for ci: int in range(citizens.size()):
			if news.knows("c:%d" % ci, id):
				n += 1
		var reach: float = float(n) / float(maxi(1, citizens.size()))
		if reach * fr >= float(best["reach"]) * float(best["fresh"]):
			best = {"id": id, "reach": reach, "fresh": fr}
	return best


## the player's push and pull on the temper, by how far their talk has gone (each hour, and at once when they speak)
func _unrest_player_from_talk(hour_i: int) -> void:
	if unrest == null:
		return
	var st: Dictionary = _player_talk_reach("player_stir")
	# the Priory's denial, read, takes the force out of the talk (it does not unsay it)
	var dn: Dictionary = _player_talk_reach("denial")
	var rate: float = PLAYER_STIR * maxf(0.0, float(st["reach"]) - 0.6 * minf(float(st["reach"]), float(dn["reach"]))) * float(st["fresh"])
	unrest.press("player:stir", rate if rate > 0.004 else 0.0, "a stranger's talk against the Priory", "crackdown", "player", "player")
	var cl: Dictionary = _player_talk_reach("player_calm")
	_unrest_calm = PLAYER_CALM * float(cl["reach"]) * float(cl["fresh"])
	# those of the Priory's hands who are looking away
	var looking_away: int = 0
	for k: Variant in _unrest_favours.keys():
		if float(_unrest_favours[k]) <= sim_minute:
			_unrest_favours.erase(k)
		else:
			looking_away += 1
	unrest.hindered = clampf(maxf(_unrest_hinder_set, minf(PLAYER_FAVOUR_MAX, PLAYER_FAVOUR * float(looking_away))), 0.0, 1.0)
	# the Priory denies what is said against it once it is said widely
	var sid: String = str(st["id"])
	if sid != "" and float(st["reach"]) >= PLAYER_DENIED_AT and not _news_flags.has("denied:" + sid):
		_news_flags["denied:" + sid] = hour_i
		var did: String = _news_event("denial", {}, "l:denial:" + sid, _unrest_witnesses(hour_i))
		if did != "":
			news.learn("notice:" + UNREST_PLAZA, did, sim_minute, "", 0, 1.0)
			_news_count("player_denials", 1)


## the player's talk of a kind as a piece of news: the one going round now, or a new one when that is stale or denied
func _player_talk_item(kind: String, grievance_label: String) -> String:
	var n: int = int(_news_flags.get(kind + "_n", 0))
	var id: String = "p:%s:%d" % [kind, n]
	if news.items.has(id) and news.fresh(id, sim_minute) < 0.34:
		n += 1
		_news_flags[kind + "_n"] = n
		id = "p:%s:%d" % [kind, n]
	if not news.items.has(id):
		news.local(kind, {"grievance": grievance_label}, sim_minute, id)
		news.learn("player", id, sim_minute)
	return id


static func _is_priory_hand(role: String) -> bool:
	return role.contains("Guard") or role.contains("Sentinel") or role.contains("Steward") or role.contains("Warden")


## what the player can do in talk with this citizen now: Array of {id, label, tip}
func get_talk_actions(cit_idx: int) -> Array:
	var out: Array = []
	if cit_idx < 0 or cit_idx >= citizens.size():
		return out
	var shop_pid: String = keeper_shop_here(cit_idx)
	if shop_pid != "":
		out.append({"id": "trade", "label": "Trade", "tip": "See what %s sells and buys, and the prices." % str((places[shop_pid] as Dictionary).get("name", "the shop"))})
	if not unrest_enabled or not news_enabled:
		return out
	out.append({"id": "stir", "label": "Stir up", "tip": "Say the town's grievance aloud. If they will listen, it spreads from them."})
	if _unrest_stage_i >= 1:
		out.append({"id": "calm", "label": "Speak for the Priory", "tip": "Ask patience. If they trust you, it spreads from them."})
	if _is_priory_hand(str(citizens[cit_idx]["role"])):
		out.append({"id": "favour", "label": "Ask them to look away", "tip": "One of the Priory's own: two days of letting things lie, if they think well of you."})
	return out.slice(0, 3)


## the shop a citizen keeps, when the citizen is at it and working: "" otherwise
func keeper_shop_here(cit_idx: int) -> String:
	if kmoney == null or cit_idx < 0 or cit_idx >= citizens.size():
		return ""
	var c: Dictionary = citizens[cit_idx]
	var pid: String = str(c.get("work_id", ""))
	if not places.has(pid) or int((places[pid] as Dictionary).get("keeper", -1)) != cit_idx:
		return ""
	if str(c["act"]) != "WORK" or str(c["place_id"]) != pid:
		return ""
	return pid


## a shop as KTrade's record: its stock (the place's own), prices in rupees, what it buys, its stores' room, its till
func shop_record(pid: String) -> Dictionary:
	var p: Dictionary = places[pid]
	var room_of := func(g: String) -> float: return get_place_remaining_units_for_good(pid, g, "stock")
	var item := func(g: String) -> String: return item_of(g)
	var ln: Dictionary = KTownMoney.shop_lines(p.get("shop", []), p["stock"], _shop_unit_r,
		{"listed": "all", "buy_all": SHOP_BUY_SHARE, "room": room_of, "item": item, "min_each": 0, "buy_min": 0})
	var ki: int = int(p.get("keeper", -1))
	return {"id": pid, "name": str(p.get("name", pid)), "keeper": str(citizens[ki]["name"]) if ki >= 0 else "",
		"till": "till:" + pid, "currency": "rupee", "stock": p["stock"], "prices": ln["prices"], "buys": ln["buys"], "room": ln["room"],
		"items": ln["items"]}


## a good's shop price in rupees now (its usual price in Talents by the price factor), -1 if it has none
func _shop_unit_r(g: String) -> float:
	var spec: Dictionary = SkywatchItemCatalogScript.ITEM_SPECS.get(g, {}) as Dictionary
	if not spec.has("price_t"):
		return -1.0
	return float(spec["price_t"]) * price_factor(g) * RUPEES_PER_TALENT


## the player's bag (made when first wanted: the law makes it too)
func get_player_inv() -> RefCounted:
	if player_inv == null:
		player_inv = KInventory.new(LAW_PLAYER_STRENGTH)
	return player_inv


## the player's trade at a shop, as the town's books see it: what was bought left the town's holdings for the player's
## own, what was sold came into them
func book_player_trade(kind: String, good: String, n: int) -> void:
	KTownMoney.book_trade(_ledger_col_add, kind, good, n)
	metrics["player_trades"] = int(metrics.get("player_trades", 0)) + 1


## one of the ledger's columns ({good: amount}) moved by q
func _ledger_col_add(col: String, good: String, q: float) -> void:
	(ledger[col] as Dictionary)[good] = float((ledger[col] as Dictionary).get(good, 0.0)) + q


## the player does one of them. -> {line: what is said back, ok}
func do_talk_action(cit_idx: int, id: String) -> Dictionary:
	if id == "trade" and cit_idx >= 0 and cit_idx < citizens.size():
		var who_t: String = str(citizens[cit_idx]["name"])
		var shop_pid: String = keeper_shop_here(cit_idx)
		if shop_pid == "":
			return {"ok": false, "line": "\"Come to the shop when it is open,\" says %s." % who_t}
		trade_requested.emit(shop_pid, cit_idx)
		return {"ok": true, "line": "\"Look, and ask the price of anything,\" says %s." % who_t}
	if cit_idx < 0 or cit_idx >= citizens.size() or not _news_ready():
		return {"ok": false, "line": ""}
	var hour_i: int = int(floorf(sim_minute / 60.0))
	if unrest == null:
		_tick_unrest(0.0, hour_i)
	if unrest == null:
		return {"ok": false, "line": ""}
	var c: Dictionary = citizens[cit_idx]
	var who: String = str(c["name"])
	var disp: float = float(c.get("disposition", 50.0))
	var holder: String = "c:%d" % cit_idx
	match id:
		"stir":
			if disp < PLAYER_STIR_DISP:
				modify_citizen_disposition(cit_idx, -4.0, "stirred_unwelcome")
				return {"ok": false, "line": "%s looks you over. \"That is no talk for a stranger to bring here.\" (They will have none of it, and think the less of you.)" % who}
			var why: String = str(unrest.grievance().get("label", "the Priory keeps the best for itself"))
			if why.begins_with("a stranger"):
				why = "the Priory keeps the best for itself"
			var sid: String = _player_talk_item("player_stir", why)
			var got: int = news.learn(holder, sid, sim_minute, "player", 1, 1.0)
			_news_count("player_stirs", 1)
			_unrest_player_from_talk(hour_i)
			if got == 0:
				return {"ok": true, "line": "\"So they are all saying,\" says %s. (They had it already.)" % who}
			return {"ok": true, "line": "\"%s... I had thought it. Now it is said.\" %s will carry it. (It goes from mouth to mouth from here, and the town's temper with it.)" % [(why.left(1).to_upper() + why.substr(1)), who]}
		"calm":
			if disp < PLAYER_CALM_DISP:
				return {"ok": false, "line": "\"And why should I take a stranger's word for the Priory?\" says %s. (They do not trust you enough.)" % who}
			var cid: String = _player_talk_item("player_calm", "")
			var got_c: int = news.learn(holder, cid, sim_minute, "player", 1, 1.0)
			_news_count("player_calms", 1)
			_unrest_player_from_talk(hour_i)
			return {"ok": true, "line": ("%s nods slowly. \"I will say as much at home.\" (It goes round from here, and steadies the Priory's hand.)" % who) if got_c > 0 else ("\"I have said so myself,\" says %s." % who)}
		"favour":
			if not _is_priory_hand(str(c["role"])):
				return {"ok": false, "line": ""}
			if _unrest_favours.has(cit_idx):
				return {"ok": true, "line": "\"I have said I see nothing,\" says %s. \"Do not ask twice.\"" % who}
			if disp < PLAYER_FAVOUR_DISP:
				modify_citizen_disposition(cit_idx, -3.0, "favour_refused")
				return {"ok": false, "line": "%s stiffens. \"I keep the Priory's peace, not yours.\" (They do not think well enough of you.)" % who}
			_unrest_favours[cit_idx] = sim_minute + PLAYER_FAVOUR_DAYS * 1440.0
			modify_citizen_disposition(cit_idx, -6.0, "favour_asked")
			_news_count("player_favours", 1)
			_unrest_player_from_talk(hour_i)
			return {"ok": true, "line": "%s looks the other way. \"Two days. After that I have eyes again.\" (The Priory's push back is the weaker for it: %d %% of it gone.)" % [who, int(roundf(unrest.hindered * 100.0))]}
	return {"ok": false, "line": ""}


# ---------------------------------------------------------------------------------------------------------------------
# The law in the town (KCrime, krator/crime.gd: the isle demo's crime and punishment; the party's side of it is
# krator/party/kparty_law.gd). Every store in the town is somebody's, and the player has paid for nothing: taking a
# measure out of one (E at a store) is theft. What is taken is in the player's bag and still on the town's books (it
# counts among the town's holdings, as a citizen's shopping does), so the ledger closes whatever comes of it.
#  - Unseen, nothing comes of it. Seen (a citizen awake and about within LAW_SEE_M on the same floor, looking that
#    way or right beside): the player's standing with the town falls (KCrime.COST), those who saw think the less of
#    the player themselves (their disposition, and their kin's after them), and it is news about the player, which
#    goes round the town and out with the caravans.
#  - One who saw it, angry (their own regard at LAW_ANGRY_DISP or under) and strong enough, takes it back there and
#    then. (There is no fighting in this town yet: where the party's law has them attack, here they seize it.)
#  - Else the alarm: the nearest guard on watch within the law's reach comes to the place. If the player is still
#    about when he gets there he arrests by the law's odds for how far he came: what was taken goes back and the
#    player spends the night in the watch-house (Skywatch's own term: a day, three for running; the isle's is a week);
#    gone, or slipping him, the player is wanted, and a guard on watch who comes near tries again.
# ---------------------------------------------------------------------------------------------------------------------

func _law_ready() -> bool:
	if not law_enabled:
		return false
	if law == null:
		law = KCrime.new(20261201, {})  # (crime.arrest and crime.jail from the table: no scene's own reach or sentence, the Sim master's ruling 2026-12-04; a polity's written law may set a sentence)
		get_player_inv()
	return true


## the store nearest before the player to take from (-1 none): within reach and not behind
func nearest_storage(viewer: Vector3, fwd: Vector3) -> int:
	var best: int = -1
	var best_d: float = LAW_TAKE_M
	for si: int in range(storage_containers.size()):
		var e: Dictionary = storage_containers[si]
		if str(e.get("currency_mode", "")) != "":
			continue
		var p: Vector3 = e["pos"]
		if absf(p.y - viewer.y) > 2.2:
			continue
		var to := Vector3(p.x - viewer.x, 0.0, p.z - viewer.z)
		var d: float = to.length()
		if d < best_d and (d < 0.9 or to.normalized().dot(Vector3(fwd.x, 0.0, fwd.z).normalized()) > 0.25) and not _law_first_good(e).is_empty():
			best_d = d
			best = si
	return best


## what would be taken out of a store: the first good of its own it has a measure of. -> {good, key, pid} or {}
func _law_first_good(e: Dictionary) -> Dictionary:
	var pid: String = str(e["place_id"])
	if not places.has(pid):
		return {}
	var key: String = str(e["source_key"])
	var src: Dictionary = (places[pid] as Dictionary)[key] as Dictionary
	for g_v: Variant in (e["goods_filter"] as Array):
		if float(src.get(str(g_v), 0.0)) >= 1.0:
			return {"good": str(g_v), "key": key, "pid": pid}
	return {}


## what the prompt says of a store: {action, sub}
func get_take_prompt(st_idx: int) -> Dictionary:
	if st_idx < 0 or st_idx >= storage_containers.size():
		return {}
	var e: Dictionary = storage_containers[st_idx]
	var g: Dictionary = _law_first_good(e)
	if g.is_empty():
		return {}
	var pname: String = str((places[str(g["pid"])] as Dictionary)["name"]).split(" — ")[0]
	return {"action": "Take %s" % str(GOOD_LABELS.get(str(g["good"]), str(g["good"]))), "sub": "%s's: taking it is theft" % pname}


## those awake and about who have a place in sight: citizen indices
func _law_witnesses(at: Vector3) -> Array:
	var out: Array = []
	for c: Dictionary in citizens:
		if bool(c["hidden"]) or str(c["act"]) == "SLEEP":
			continue
		var p: Vector3 = c["pos"]
		if absf(p.y - at.y) > 3.5:
			continue
		var to := Vector3(at.x - p.x, 0.0, at.z - p.z)
		var d: float = to.length()
		if d > LAW_SEE_M:
			continue
		var yw: float = float(c["yaw"])
		if d <= LAW_NEAR_M or to.normalized().dot(Vector3(sin(yw), 0.0, cos(yw))) >= LAW_SEE_COS:
			out.append(int(c["idx"]))
	return out


static func _law_is_guard(c: Dictionary) -> bool:
	var role: String = str(c["role"])
	return role.contains("Guard") or role.contains("Sentinel")


## the nearest guard on watch to a place: [citizen index (-1 none), metres]
func _law_nearest_guard(at: Vector3, within: float) -> Array:
	var best: int = -1
	var bd: float = within
	for c: Dictionary in citizens:
		if not _law_is_guard(c) or str(c["act"]) != "WORK" or c.has("law_case"):
			continue
		var d: float = (c["pos"] as Vector3).distance_to(at)
		if d < bd:
			bd = d
			best = int(c["idx"])
	return [best, bd]


func _law_give_back(lots: Array) -> float:
	var back: float = 0.0
	for lot_v: Variant in lots:
		var lot: Dictionary = lot_v
		var g: String = str(lot["good"])
		var have: float = minf(float(player_bag.get(g, 0.0)), float(lot["qty"]))
		if have <= 0.0:
			continue
		player_bag[g] = float(player_bag[g]) - have
		if float(player_bag[g]) <= 1e-6:
			player_bag.erase(g)
		player_inv.remove_bulk(item_of(g), have)
		var src: Dictionary = (places[str(lot["pid"])] as Dictionary)[str(lot["key"])] as Dictionary
		src[g] = float(src.get(g, 0.0)) + have
		back += have
	return back


## the player takes a measure out of a store. -> {ok, line, good, seen, standing}
func player_take(st_idx: int, viewer: Vector3) -> Dictionary:
	if not _law_ready() or st_idx < 0 or st_idx >= storage_containers.size():
		return {"ok": false, "line": ""}
	if is_player_held():
		return {"ok": false, "line": "You are held."}
	var e: Dictionary = storage_containers[st_idx]
	var g: Dictionary = _law_first_good(e)
	if g.is_empty():
		return {"ok": false, "line": "There is nothing in it to take."}
	var good: String = str(g["good"])
	var label: String = str(GOOD_LABELS.get(good, good))
	var src: Dictionary = (places[str(g["pid"])] as Dictionary)[str(g["key"])] as Dictionary
	src[good] = float(src[good]) - 1.0
	player_bag[good] = float(player_bag.get(good, 0.0)) + 1.0
	player_inv.add_bulk(item_of(good), 1.0)
	var lot: Dictionary = {"good": good, "qty": 1.0, "pid": str(g["pid"]), "key": str(g["key"]), "m": sim_minute}
	law_stolen.append(lot)
	_news_count("law_takings", 1)
	var at: Vector3 = e["pos"]
	var wits: Array = _law_witnesses(at)
	var res: Dictionary = law.offence("theft", "player", "skywatch", not wits.is_empty(), sim_minute)
	var pname: String = str((places[str(g["pid"])] as Dictionary)["name"]).split(" — ")[0]
	if wits.is_empty():
		return {"ok": true, "good": good, "seen": false, "standing": float(res["standing"]), "line": "You take a measure of %s. Nobody saw." % label.to_lower()}
	_news_count("law_seen", 1)
	# those who saw it think the less of the player themselves, and it is the town's talk
	var first: Dictionary = citizens[int(wits[0])]
	for k: int in range(mini(5, wits.size())):
		modify_citizen_disposition(int(wits[k]), -8.0, "saw_theft")
	_news_event("player_theft", {"good": label.to_lower(), "where_name": pname, "topic": "player:theft"}, "l:theft:%d" % int(sim_minute * 10.0), wits)
	var out: Dictionary = {"ok": true, "good": good, "seen": true, "standing": float(res["standing"]), "witnesses": wits.size()}
	# a guard who saw it himself is on the player there and then
	for w_v: Variant in wits:
		var wc: Dictionary = citizens[int(w_v)]
		if _law_is_guard(wc) and str(wc["act"]) == "WORK":
			out["line"] = "%s, on watch, saw you take the %s." % [str(wc["name"]), label.to_lower()]
			_law_try_arrest(wc, law.arrest_odds((wc["pos"] as Vector3).distance_to(viewer)))
			return out
	# one who saw it, angry and strong enough, takes it back
	for w_v2: Variant in wits:
		var ac: Dictionary = citizens[int(w_v2)]
		if float(ac.get("disposition", 50.0)) <= LAW_ANGRY_DISP and float((ac["combat"] as Dictionary)["strength"]) >= LAW_PLAYER_STRENGTH * 0.9:
			_law_give_back([lot])
			law_stolen.erase(lot)
			law.add_standing("skywatch", -float(KCrime.COST["escape"]))
			_news_count("law_seized", 1)
			out["seized"] = true
			out["standing"] = law.standing_of("skywatch")
			out["line"] = "%s takes the %s out of your hands. \"Not here, stranger.\"" % [str(ac["name"]), label.to_lower()]
			return out
	# the alarm
	var gr: Array = _law_nearest_guard(at, float((law.cfg["arrest"] as Dictionary)["reach"]))
	if int(gr[0]) < 0:
		out["line"] = "%s saw you take the %s. The town thinks the less of you (%d)." % [str(first["name"]), label.to_lower(), int(roundf(float(res["standing"])))]
		return out
	var gc: Dictionary = citizens[int(gr[0])]
	gc["law_case"] = true
	_assign_task(gc, {"act": "WORK", "place_id": str(g["pid"]), "dur": 10.0, "errand_kind": "", "errand_good": "", "custom_spot": at + Vector3(0.9, 0.0, 0.9), "exact_spot": true}, sim_minute, false)
	law_cases.append({"guard": int(gr[0]), "pid": str(g["pid"]), "at": at, "odds": law.arrest_odds(float(gr[1])), "t0": sim_minute})
	_news_count("law_alarms", 1)
	out["alarm"] = true
	out["line"] = "%s shouts for the watch: %s is coming (%d m off). The town thinks the less of you (%d)." % [str(first["name"]), str(gc["name"]), int(float(gr[1])), int(roundf(float(res["standing"])))]
	return out


## a guard is up with the player: the arrest, by the odds for how far he came (one who was wanted has run: the longer term)
func _law_try_arrest(gc: Dictionary, odds: float) -> bool:
	var res: Dictionary = law.arrest("player", "theft", sim_minute, odds, law_wanted, "skywatch")
	gc.erase("law_case")
	if not bool(res["arrested"]):
		law.add_standing("skywatch", -float(KCrime.COST["escape"]))
		law_wanted = true
		_news_count("law_escapes", 1)
		law_said.emit("You slip the watch", "%s could not hold you. You are wanted in Skywatch." % str(gc["name"]))
		return false
	var back: float = _law_give_back(law_stolen)
	law_returned = back
	law_stolen.clear()
	law_wanted = false
	var post: String = str(gc["work_id"])
	player_cell = ((places[post] as Dictionary)["door"] as Vector3) if places.has(post) else (gc["pos"] as Vector3)
	player_held_until = sim_minute + float(res["days"]) * 1440.0
	_news_count("law_arrests", 1)
	_news_event("player_arrest", {"name": str(gc["name"]), "topic": "player:theft"}, "l:arrest:%d" % int(sim_minute * 10.0), [int(gc["idx"])])
	law_said.emit("Arrested", "%s takes you to the watch-house: %s. %s" % [str(gc["name"]), "a night" if float(res["days"]) <= 1.0 else "%d days%s" % [int(float(res["days"])), ", for running" if bool(res.get("resisted", false)) else ""],
		("What you took goes back (%d measures)." % int(roundf(back))) if back > 0.0 else ""])
	return true


func is_player_held() -> bool:
	return sim_minute < player_held_until


## each frame (tick_frame): the guards on their way, a guard near one who is wanted, and letting go
func _law_step(viewer: Vector3) -> void:
	if law == null:
		return
	if player_held_until > 0.0 and sim_minute >= player_held_until:
		player_held_until = -1.0
		law.release("player", sim_minute)
		law_said.emit("Let go", "You are put out of the watch-house.")
	if is_player_held():
		return
	var keep: Array = []
	for cs_v: Variant in law_cases:
		var cs: Dictionary = cs_v
		var gc: Dictionary = citizens[int(cs["guard"])]
		if sim_minute < float(gc["travel_end_min"]) and sim_minute - float(cs["t0"]) < LAW_COME_MIN:
			keep.append(cs)
			continue
		# he is at the place (or gave up coming): is the player still about?
		if (gc["pos"] as Vector3).distance_to(viewer) <= LAW_ARREST_M and sim_minute - float(cs["t0"]) < LAW_COME_MIN:
			_law_try_arrest(gc, float(cs["odds"]))
		else:
			gc.erase("law_case")
			law.add_standing("skywatch", -float(KCrime.COST["escape"]))
			law_wanted = true
			_news_count("law_escapes", 1)
			law_said.emit("Wanted", "%s found the thief gone. You are wanted in Skywatch." % str(gc["name"]))
	law_cases = keep
	# wanted: a guard on watch who has the player close by tries
	if law_wanted and law_cases.is_empty() and sim_minute >= _law_next_look:
		_law_next_look = sim_minute + 0.5
		var gr: Array = _law_nearest_guard(viewer, LAW_ARREST_M)
		if int(gr[0]) >= 0 and not bool(citizens[int(gr[0])]["hidden"]):
			_law_try_arrest(citizens[int(gr[0])], law.arrest_odds(float(gr[1])))


## the law for a panel or a test
func get_law_report() -> Dictionary:
	return {"standing": law.standing_of("skywatch") if law != null else 0.0, "bag": player_bag.duplicate(), "held": is_player_held(), "held_until": player_held_until,
		"wanted": law_wanted, "cases": law_cases.size(), "stolen": law_stolen.size(), "returned": law_returned, "stats": law.stats.duplicate() if law != null else {}}


## what a citizen would say if asked for news ("" with none worth telling)
func get_citizen_news_line(cit_idx: int) -> String:
	if news == null or cit_idx < 0 or cit_idx >= citizens.size():
		return ""
	return news.say("c:%d" % cit_idx, sim_minute, _news_label)


## the town's news for a panel or a test: every piece with how far it has gone, the town's regard for each power and
## its sense of their strength, and what each of the caravans' homes has heard of Skywatch
func get_news_report() -> Dictionary:
	var rep: Dictionary = {"items": [], "standing": {}, "abroad": {}, "stats": {}}
	if news == null:
		return rep
	var holders: Array = []
	for ci: int in range(citizens.size()):
		holders.append("c:%d" % ci)
	for id: String in news.items:
		var r: Dictionary = news.items[id]
		(rep["items"] as Array).append({"id": id, "kind": str(r["kind"]), "about": str(r["about"]), "source": str(r["source"]), "text": str(r["text"]),
			"reach": news.reach(id, holders), "fresh": news.fresh(id, sim_minute), "weight": float(r["weight"])})
	for about: String in NEWS_ABOUT:
		(rep["standing"] as Dictionary)[about] = {"tone": news.standing(holders, about, sim_minute), "power": news.standing(holders, about, sim_minute, "power")}
	for key: String in news.sources:
		var sid: String = str((news.sources[key] as Dictionary)["id"])
		(rep["abroad"] as Dictionary)[sid] = {"known": news.known_abroad(sid, sim_minute).size(), "on_the_road": (news.abroad.get(sid, {}) as Dictionary).size() - news.known_abroad(sid, sim_minute).size(),
			"tone": news.standing_abroad(sid, "skywatch", sim_minute), "power": news.standing_abroad(sid, "skywatch", sim_minute, "power")}
	rep["stats"] = news.stats.duplicate()
	return rep


func get_citizen_status_data(cit_idx: int) -> Dictionary:
	if cit_idx < 0 or cit_idx >= citizens.size():
		return {}
	var c: Dictionary = citizens[cit_idx]
	var needs: Dictionary = c["needs"] as Dictionary
	var combat_d: Dictionary = c["combat"] as Dictionary
	var limbs_d: Dictionary = combat_d["limbs"] as Dictionary
	var pname: String = str((places[str(c["place_id"])] as Dictionary)["name"]) if places.has(str(c["place_id"])) else str(c["place_id"])
	var eta_m: float = maxf(0.0, float(c["travel_end_min"]) - sim_minute) if bool(c["moving"]) else maxf(0.0, float(c["task_end_min"]) - sim_minute)
	var pg_s: String = str(c.get("porter_cargo_good", ""))
	var act_text: String = ("Hauling %s -> %s" % [str(GOOD_LABELS.get(pg_s, pg_s)), pname]) if pg_s != "" else (("Walking -> %s (%s · %.1fm)" % [pname, str(c["act"]), eta_m]) if bool(c["moving"]) else ("%s @ %s" % [str(c["act"]), pname]))

	var hp_sum: float = 0.0
	var hp_max_sum: float = 0.0
	var limb_rows: Array = []
	var limb_labels: Array = [
		["head", "Head"], ["chest", "Chest"], ["stomach", "Stomach"],
		["left_arm", "L.Arm"], ["right_arm", "R.Arm"], ["left_leg", "L.Leg"], ["right_leg", "R.Leg"],
	]
	for lp: Array in limb_labels:
		var lk: String = str(lp[0])
		var ld: Dictionary = limbs_d.get(lk, {"hp": 100.0, "max_hp": 100.0}) as Dictionary
		var chp: float = float(ld["hp"])
		var mhp: float = maxf(1.0, float(ld["max_hp"]))
		hp_sum += maxf(0.0, chp)
		hp_max_sum += mhp
		limb_rows.append({"key": lk, "label": str(lp[1]), "cur": chp, "max": mhp})

	var disp: float = float(c.get("disposition", 55.0))
	var hh_idx_s: int = int(c.get("household_id", -1))
	var hname_s: String = str((places[str(c["home_id"])] as Dictionary)["name"]) if places.has(str(c["home_id"])) else str(c["home_id"])
	var hh_summary_s: String = "%s (%s)" % [hname_s, str(c.get("age_bracket", "adult")).capitalize()]
	if hh_idx_s >= 0 and hh_idx_s < households.size():
		var hh_d: Dictionary = households[hh_idx_s]
		hh_summary_s = "%s · %d kin (%s · %s)" % [
			hname_s, (hh_d["members"] as Array).size(), str(hh_d["kind"]).replace("_", " ").capitalize(), str(c.get("age_bracket", "adult")).capitalize()
		]
	var tie_pills: Array = []
	for td_st: Dictionary in (c.get("ties", []) as Array):
		var t_ci: int = int(td_st["target_idx"])
		if t_ci < 0 or t_ci >= citizens.size():
			continue
		var tk_s: String = str(td_st["kind"])
		var t_lbl: String = str(TIE_DISPLAY_LABELS.get(tk_s, tk_s.capitalize()))
		tie_pills.append({
			"idx": t_ci,
			"citizen_idx": t_ci,
			"name": str(citizens[t_ci]["name"]),
			"role": str(citizens[t_ci]["role"]),
			"kind": tk_s,
			"label": t_lbl,
			"affinity": float(td_st["affinity"]) * 100.0,
			"disposition": float(citizens[t_ci].get("disposition", 50.0)),
		})
	return {
		"kind": "npc",
		"citizen_idx": cit_idx,
		"id": str(c["id"]),
		"badge": "HERO NPC" if bool(c.get("is_hero", false)) else "SIM CITIZEN",
		"name": str(c["name"]),
		"subtitle": "%s · %s (%s)" % [str(c["role"]), str(c["people"]).capitalize(), str(c["mood"]).capitalize()],
		"activity_code": "WALK -> " + str(c["act"]) if bool(c["moving"]) else str(c["act"]),
		"activity_text": act_text,
		"disposition": disp,
		"disposition_label": "%s (%+d)" % [_disposition_label(disp), int(round(disp))],
		"household_summary": hh_summary_s,
		"social_ties": tie_pills,
		"combat_summary": "Atk %d · Def %d · Tgh %d · %s" % [
			int(round(float(combat_d["melee_attack"]))),
			int(round(float(combat_d["melee_defense"]))),
			int(round(float(combat_d["toughness"]))),
			str(c["tool_name"]).replace("_", " "),
		],
		"combat_bars": [
			{"label": "Health", "cur": roundf(hp_sum / 7.0), "max": roundf(hp_max_sum / 7.0), "color": Color(0.26, 0.78, 0.42)},
			{"label": "Blood", "cur": float(combat_d["blood"]), "max": float(combat_d["max_blood"]), "color": Color(0.84, 0.22, 0.24)},
			{"label": "Poise", "cur": float(combat_d["poise"]), "max": float(combat_d["max_poise"]), "color": Color(0.90, 0.72, 0.26)},
			{"label": "Focus", "cur": float(combat_d["focus"]), "max": float(combat_d["max_focus"]), "color": Color(0.32, 0.72, 0.92)},
		],
		"limbs": limb_rows,
		"need_bars": [
			{"label": "Food", "pct": clampf(100.0 - float(needs["eat"]), 0.0, 100.0)},
			{"label": "Water", "pct": clampf(100.0 - float(needs["drink"]), 0.0, 100.0)},
			{"label": "Rest", "pct": clampf(100.0 - float(needs["sleep"]), 0.0, 100.0)},
			{"label": "Social", "pct": clampf(100.0 - float(needs["socialize"]), 0.0, 100.0)},
			{"label": "Relax", "pct": clampf(100.0 - float(needs["relax"]), 0.0, 100.0)},
			{"label": "Spirit", "pct": clampf(100.0 - float(needs["contemplate"]), 0.0, 100.0)},
		],
	}


func get_object_status_data(base_pick: Dictionary) -> Dictionary:
	if not bool(base_pick.get("hit", false)):
		return {}

	var mmi_obj: Object = base_pick.get("mmi", null)
	if mmi_obj == citizens_mmi:
		var inst_i: int = int(base_pick.get("instance", base_pick.get("idx", -1)))
		if inst_i >= 0 and inst_i < _mmi_to_citizen_idx.size():
			return get_citizen_status_data(_mmi_to_citizen_idx[inst_i])
	elif mmi_obj == carts_mmi:
		var c_inst: int = int(base_pick.get("instance", base_pick.get("idx", -1)))
		if c_inst >= 0 and c_inst < _mmi_to_cart_idx.size():
			var code: int = _mmi_to_cart_idx[c_inst]
			if code < 100 and code < carts.size():
				return _format_cart_status_data(code)
			elif code >= 100 and (code - 100) < caravans.size():
				return _format_caravan_status_data(code - 100)

	var rec: Dictionary = base_pick.get("record", {}) as Dictionary if base_pick.get("record") is Dictionary else {}
	if rec.has("sim_citizen_idx"):
		return get_citizen_status_data(int(rec["sim_citizen_idx"]))
	if rec.has("sim_storage_idx"):
		return _format_storage_status_data(int(rec["sim_storage_idx"]))
	if rec.has("sim_cart_idx"):
		return _format_cart_status_data(int(rec["sim_cart_idx"]))
	if rec.has("sim_caravan_idx"):
		return _format_caravan_status_data(int(rec["sim_caravan_idx"]))
	if rec.has("sim_moot_slab_idx"):
		return _format_moot_slab_status_data(int(rec["sim_moot_slab_idx"]))

	var pid_check: String = str(rec.get("id", base_pick.get("id", "")))
	if pid_check != "" and places.has(pid_check):
		return _format_place_status_data(pid_check, base_pick)

	var raw_title: String = str(rec.get("name", base_pick.get("title", "Selected Object")))
	var cat_s: String = str(rec.get("family", rec.get("kit", base_pick.get("kind", "WORLD OBJECT")))).to_upper()
	var props_arr: Array = []
	if base_pick.get("pos") is Vector3:
		var hp: Vector3 = base_pick["pos"] as Vector3
		props_arr.append(["Location", "x %.1f · y %.1f · z %.1f" % [hp.x, hp.y, hp.z]])
	if str(rec.get("key", "")) != "":
		props_arr.append(["Piece Key", str(rec["key"])])
	if str(rec.get("culture", "")) != "":
		props_arr.append(["Culture", str(rec["culture"]).capitalize()])
	var body_lines: PackedStringArray = str(base_pick.get("body", "")).split("\n", false)
	for bl: String in body_lines:
		if props_arr.size() >= 6:
			break
		var kv: PackedStringArray = bl.split(":", true, 1)
		if kv.size() == 2:
			props_arr.append([kv[0].strip_edges(), kv[1].strip_edges()])
		else:
			props_arr.append(["Detail", bl.strip_edges()])
	return {
		"kind": "object",
		"id": pid_check if pid_check != "" else raw_title,
		"badge": cat_s.substr(0, 18),
		"name": raw_title,
		"subtitle": str(base_pick.get("tooltip", cat_s)),
		"properties": props_arr,
		"bars": [],
	}


func _format_storage_status_data(st_idx: int) -> Dictionary:
	if st_idx < 0 or st_idx >= storage_containers.size():
		return {}
	var entry: Dictionary = storage_containers[st_idx]
	var pid: String = str(entry["place_id"])
	var pname: String = str((places[pid] as Dictionary)["name"]) if places.has(pid) else pid
	var items_map: Dictionary = _get_container_live_items(entry)
	var mv: Dictionary = SkywatchItemCatalogScript.calc_stock_mass_and_volume(items_map)
	var cap_m3: float = maxf(0.05, float(entry["cap_m3"]))
	var cap_kg: float = maxf(1.0, float(entry["cap_kg"]))
	var used_m3: float = minf(cap_m3, float(mv["vol_m3"]))
	var used_kg: float = minf(cap_kg, float(mv["mass_kg"]))
	var c_lbl: String = str((SkywatchItemCatalogScript.CONTAINER_SPECS.get(str(entry["container_kind"]), {}) as Dictionary).get("label", str(entry["container_kind"])))

	var manifest_parts := PackedStringArray()
	for ik_v: Variant in items_map.keys():
		var ik: String = str(ik_v)
		var qv: float = float(items_map[ik])
		if qv >= 0.25:
			var u_l: float = SkywatchItemCatalogScript.get_item_unit_liters(ik)
			var u_k: float = SkywatchItemCatalogScript.get_item_unit_kg(ik)
			manifest_parts.append("%s ×%.0f (%.0f kg / %.0f L)" % [str(GOOD_LABELS.get(ik, ik.capitalize())), qv, qv * u_k, qv * u_l])
	var manifest_s: String = ", ".join(manifest_parts) if not manifest_parts.is_empty() else "Empty Container"
	var lim_s: String = "Volume-Bound" if (used_m3 / cap_m3) >= (used_kg / cap_kg) else "Mass-Bound"

	return {
		"kind": "object",
		"sim_storage_idx": st_idx,
		"id": str(entry["id"]),
		"badge": "STORAGE CONTAINER",
		"name": str(entry["name"]),
		"subtitle": "%s (×%d Bay) · %s" % [c_lbl, int(entry["bay_count"]), pname],
		"properties": [
			["Contents", manifest_s],
			["Volume Budget", "%.2f / %.2f m³ (%.0f L)" % [used_m3, cap_m3, used_m3 * 1000.0]],
			["Mass Budget", "%.1f / %.0f kg (+%.0f kg tare)" % [used_kg, cap_kg, float(entry["tare_kg"])]],
			["Bulk Density", "%.0f kg/m³ (%s)" % [float(mv["mean_density_kg_m3"]), lim_s]],
			["Visibility", "Open / Inspected (3D Props Shown)" if (_selected_storage_idx == st_idx or bool(entry["always_open"])) else "Sealed Container (Props Stowed)"],
		],
		"bars": [
			{"label": "Volume m³", "cur": roundf(used_m3 * 100.0), "max": roundf(cap_m3 * 100.0), "color": Color(0.32, 0.74, 0.90)},
			{"label": "Mass kg", "cur": roundf(used_kg), "max": roundf(cap_kg), "color": Color(0.90, 0.68, 0.26)},
		],
	}


func _format_cart_status_data(cart_idx: int) -> Dictionary:
	if cart_idx < 0 or cart_idx >= carts.size():
		return {}
	var ct: Dictionary = carts[cart_idx]
	var src_nm: String = str((places[str(ct["src_id"])] as Dictionary)["name"]) if places.has(str(ct["src_id"])) else str(ct["src_id"])
	var dst_nm: String = str((places[str(ct["dst_id"])] as Dictionary)["name"]) if places.has(str(ct["dst_id"])) else str(ct["dst_id"])
	var cg: String = str(ct["good"])
	var cq: float = float(ct["qty"])
	var mv: Dictionary = SkywatchItemCatalogScript.calc_stock_mass_and_volume({cg: cq} if cg != "" and cq > 0.0 else {})
	var drover_str: String = "%s (%s)" % [str(ct.get("drover_name", "Teamster")), str(ct.get("drover_role", "Pass Muleteer"))]
	return {
		"kind": "object",
		"sim_cart_idx": cart_idx,
		"id": str(ct["id"]),
		"badge": "HAULING CART",
		"name": str(ct["name"]),
		"subtitle": "%s · %s" % [str(ct.get("proto_label", "Timber Cart")), str(ct["state"]).to_upper()],
		"properties": [
			["Drover", drover_str if not ct.has("puller_strength") else "%s  ·  strength %d, pulls up to %.0f kg" % [drover_str, int(ct["puller_strength"]), KInventory.pull_cap_kg(float(ct["puller_strength"]), CART_ROLLING)]],
			["State", "Hauling Cargo" if str(ct["state"]) == "to_dropoff" else ("En Route to Pickup" if str(ct["state"]) == "to_pickup" else "Parked at Depot")],
			["Origin", src_nm],
			["Destination", dst_nm],
			["Cargo", "%s (%.1f u · %.0f kg · %.0f L)" % [str(GOOD_LABELS.get(cg, "Empty Bed")), cq, float(mv["mass_kg"]), float(mv["vol_liters"])]],
			["Density", "%.0f kg/m³" % float(mv["mean_density_kg_m3"]) if cq > 0.0 else "—"],
		],
		"bars": [
			{"label": "Mass kg", "cur": roundf(float(mv["mass_kg"])), "max": float(ct.get("cap_kg", CART_CAP_KG)), "color": Color(0.88, 0.70, 0.28)},
			{"label": "Vol L", "cur": roundf(float(mv["vol_liters"])), "max": float(ct.get("cap_m3", CART_CAP_M3)) * 1000.0, "color": Color(0.34, 0.76, 0.88)},
		],
	}


func _format_caravan_status_data(cv_idx: int) -> Dictionary:
	if cv_idx < 0 or cv_idx >= caravans.size():
		return {}
	var cv: Dictionary = caravans[cv_idx]
	var cg: String = str(cv["good"])
	var cq: float = float(cv["qty"])
	# the whole of what its wagons carry (its hold), for the bars; the lead cargo line is its main good
	var held_all: Dictionary = {}
	for sec_v: Variant in _cv_load(cv):
		var sd: Dictionary = sec_v as Dictionary
		if str(sd["good"]) != "":
			held_all[str(sd["good"])] = float(held_all.get(str(sd["good"]), 0.0)) + float(sd["qty"])
	var mv: Dictionary = SkywatchItemCatalogScript.calc_stock_mass_and_volume(held_all)
	var mv_lead: Dictionary = SkywatchItemCatalogScript.calc_stock_mass_and_volume({cg: cq})
	var depot_nm: String = str((places[str(cv["depot_id"])] as Dictionary)["name"]) if places.has(str(cv["depot_id"])) else str(cv["depot_id"])
	var data: Dictionary = {
		"kind": "object",
		"sim_caravan_idx": cv_idx,
		"id": str(cv["id"]),
		"badge": "TRADE CARAVAN",
		"name": str(cv["name"]),
		"subtitle": "3-Vehicle Convoy · %s" % str(cv["state"]).to_upper(),
		"properties": [
			["Convoy State", str(cv["state"]).capitalize()],
			["Depot", depot_nm],
			["Escorts", str(cv.get("escort_roster", "Regional Pass Escorts"))],
			["Lead Cargo", "%s (%.0f u · %.0f kg · %.2f m³)" % [str(GOOD_LABELS.get(cg, cg)), cq, float(mv_lead["mass_kg"]), float(mv_lead["vol_m3"])]],
			["Vehicles", str(cv.get("unit_labels", "Camel Cart, Supply Wagon, Hawdaj"))],
		],
		"bars": [
			{"label": "Mass kg", "cur": roundf(float(mv["mass_kg"])), "max": CARAVAN_CAP_KG, "color": Color(0.30, 0.74, 0.86)},
			{"label": "Vol L", "cur": roundf(float(mv["vol_liters"])), "max": CARAVAN_CAP_M3 * 1000.0, "color": Color(0.88, 0.68, 0.28)},
		],
	}
	# the news it carries, and what that news is doing to its trade
	if news != null:
		var props_c: Array = data["properties"]
		var holder: String = "cv:" + str(cv["id"])
		var tops: Array = news.top(holder, sim_minute, 2)
		for t_i: int in range(tops.size()):
			props_c.append(["News" if t_i == 0 else "Also heard", str((news.items[str(tops[t_i])] as Dictionary)["text"])])
		for g: String in _trade_goods(cv):
			for role: String in ["in", "out"]:
				if not (((CARAVAN_TRADE.get(str(cv["convoy_kind"]), {}) as Dictionary).get(role, []) as Array).has(g)):
					continue
				var b: Dictionary = _trade_bias(cv, g, role, [str(cv["depot_id"])])
				if absf(float(b["qty"]) - 1.0) > 0.03 or absf(float(b["price"]) - 1.0) > 0.03:
					props_c.append(["Brings" if role == "in" else "Takes", "%s: %d %% of the usual, at %d %% of the usual price" % [str(GOOD_LABELS.get(g, g)), int(roundf(float(b["qty"]) * 100.0)), int(roundf(float(b["price"]) * 100.0))]])
	return data


func _format_moot_slab_status_data(slab_idx: int) -> Dictionary:
	var st: Dictionary = get_moot_slab_state(slab_idx)
	if st.is_empty():
		return {}
	var active_b: bool = bool(st["moot_active"])
	var traded_b: bool = bool(st["traded"])
	var status_txt: String = "Off-Season (Standing Larch Frames & Bare Quartz Slab)"
	if active_b:
		status_txt = "Completed for this Equinox" if traded_b else ("Active Offer — Press [E] to Barter!" if bool(st["can_barter"]) else "Active Offer (Insufficient Town Stock)")
	return {
		"kind": "object",
		"sim_moot_slab_idx": slab_idx,
		"id": "sw_moot_cairn_%02d" % slab_idx,
		"badge": "SILENT MOOT CAIRN",
		"name": str(st["title"]),
		"subtitle": str(st["season_label"]),
		"properties": [
			["Moot Status", status_txt],
			["Sasquatch Offer", "%.0f × %s" % [float(st["offer_qty"]), str(st["offer_label"])]],
			["Town Counter-Gift", "%.0f × %s (Town has %.0f)" % [float(st["ask_qty"]), str(st["ask_label"]), float(st["town_available"])]],
			["Protocol", "Zero-speech truce watched from Mೌna-Santhai Bronze-Gong Pavilion"],
		],
		"bars": [],
	}


func _format_place_status_data(pid: String, _base_pick: Dictionary = {}) -> Dictionary:
	var pl: Dictionary = places[pid] as Dictionary
	var present: int = 0
	for ci_p: int in range(citizens.size()):
		if str(citizens[ci_p]["place_id"]) == pid and not bool(citizens[ci_p]["moving"]):
			present += 1
	var u: Dictionary = get_place_storage_usage(pid)
	var props_p: Array = [
		["Building Type", "%s%s" % [str(pl["kind"]).capitalize(), " (Mesa Basement)" if bool(pl.get("subterranean", false)) else ""]],
		["Citizens Here", "%d present now (%d workers)" % [present, (pl["workers"] as Array).size()]],
		["Storage Vol", "%.2f / %.2f m³ (%.0f%% · %d bays)" % [float(u["used_m3"]), float(u["cap_m3"]), float(u["fill_pct_vol"]), (pl["container_indices"] as Array).size()]],
		["Storage Mass", "%.0f / %.0f kg (%.0f kg/m³ · %s)" % [float(u["used_kg"]), float(u["cap_kg"]), float(u["mean_density_kg_m3"]), str(u["limiting"])]],
	]
	if int(pl["beds"]) > 0:
		props_p.append(["Housing", "%d / %d beds (%s)" % [(pl["residents"] as Array).size(), int(pl["beds"]), "Mess Hall" if bool(pl["mess"]) else ("Pantry %.1fd" % _household_food_days(pid))]])
	var rb_cnt: int = int(pl.get("rent_beds", 0))
	if rb_cnt > 0:
		props_p.append(["Rentable Beds", "%d / %d rented (%.2f T/night)" % [int(pl.get("rent_occ", 0)), rb_cnt, float(pl.get("rent_rate_talents", 0.35))]])
	var bars_p: Array = [
		{"label": "Vol m³", "cur": roundf(float(u["used_m3"]) * 10.0), "max": maxf(1.0, roundf(float(u["cap_m3"]) * 10.0)), "color": Color(0.34, 0.76, 0.90)},
		{"label": "Mass kg", "cur": roundf(float(u["used_kg"])), "max": maxf(10.0, roundf(float(u["cap_kg"]))), "color": Color(0.88, 0.68, 0.28)},
	]
	var stk_p: Dictionary = pl["stock"] as Dictionary
	for gk_p: String in ALL_GOODS:
		var qv: float = float(stk_p.get(gk_p, 0.0))
		if qv >= 1.0 and bars_p.size() < 4:
			bars_p.append({"label": str(GOOD_LABELS.get(gk_p, gk_p)).split(" ")[-1], "cur": qv, "max": maxf(40.0, qv * 1.4), "color": Color(0.46, 0.78, 0.44)})
	if pid == UNREST_PLAZA and unrest != null:
		var why_p: String = str(unrest.grievance().get("label", ""))
		props_p.append(["The town's temper", "%s (%d of 100)%s" % [unrest.stage().capitalize(), int(roundf(unrest.level() * 100.0)), (": " + why_p) if why_p != "" else ""]])
	# what it sells that is off the usual price today
	var off_p: Array = []
	for w_v: Variant in (pl.get("shop", []) as Array):
		var pf_w: float = price_factor(str(w_v))
		if absf(pf_w - 1.0) >= 0.08:
			off_p.append("%s %d %%" % [str(GOOD_LABELS.get(str(w_v), str(w_v))), int(roundf(pf_w * 100.0))])
	if not off_p.is_empty():
		props_p.append(["Prices (of usual)", ", ".join(off_p)])
	return {
		"kind": "object",
		"place_id": pid,
		"id": pid,
		"badge": str(pl["kind"]).to_upper(),
		"name": str(pl["name"]),
		"subtitle": "Skywatch Sim Building · %s" % pid,
		"properties": props_p,
		"bars": bars_p,
	}


func format_citizen_inspector_card(cit_idx: int) -> Dictionary:
	if cit_idx < 0 or cit_idx >= citizens.size():
		return {}
	var c: Dictionary = citizens[cit_idx]
	var needs: Dictionary = c["needs"] as Dictionary
	var pname: String = str((places[str(c["place_id"])] as Dictionary)["name"]) if places.has(str(c["place_id"])) else str(c["place_id"])
	var hname: String = str((places[str(c["home_id"])] as Dictionary)["name"]) if places.has(str(c["home_id"])) else str(c["home_id"])
	var wname: String = str((places[str(c["work_id"])] as Dictionary)["name"]) if places.has(str(c["work_id"])) else "Household Dependant"
	var eta_m: float = maxf(0.0, float(c["travel_end_min"]) - sim_minute) if bool(c["moving"]) else maxf(0.0, float(c["task_end_min"]) - sim_minute)
	var state_s: String = ("Walking -> %s (%s, %.1f min)" % [pname, str(c["act"]), eta_m]) if bool(c["moving"]) else ("%s @ %s (%.1f min left)" % [str(c["act"]), pname, eta_m])
	var fdays: float = _household_food_days(str(c["home_id"]))

	var lines := PackedStringArray()
	lines.append("Role:      %s (%s · shift: %s · %s)" % [str(c["role"]), str(c["people"]).capitalize(), str(c["shift"]), citizen_purse_text(c)])
	lines.append("Home:      %s (Pantry: %.1f days)" % [hname, fdays])
	lines.append("Workplace: %s" % wname)
	lines.append("Activity:  %s" % state_s)
	lines.append("Mood:      %s (Happiness %.0f/100 · Work Eff %d%% · Loyalty %d%%)" % [
		str(c["mood"]).to_upper(), float(c["happiness"]), int(round(float(c["eff"]) * 100.0)), int(round(float(c["loyalty"]) * 100.0))
	])
	lines.append("Needs (0=full, 100=urgent): Eat %.0f | Drink %.0f | Sleep %.0f | Soc %.0f | Relax %.0f | Pray %.0f | Mat %.0f" % [
		float(needs["eat"]), float(needs["drink"]), float(needs["sleep"]),
		float(needs["socialize"]), float(needs["relax"]), float(needs["contemplate"]), float(needs["material"])
	])
	lines.append("Gear:      Tunic wear %d%% · Tool: %s (wear %d%%)%s" % [
		int(round(float(c["clothes_wear"]) * 100.0)),
		str(c["tool_name"]),
		int(round(float(c["tool_wear"]) * 100.0)),
		(" · Carrying " + str(c["carrying_good"])) if str(c["carrying_good"]) != "" else "",
	])
	return {
		"hit": true,
		"title": "CITIZEN — %s (%s)" % [str(c["name"]), str(c["id"])],
		"tooltip": "%s · %s [%s]" % [str(c["name"]), str(c["role"]), str(c["act"])],
		"body": "\n".join(lines),
	}


func enrich_inspect_pick(base_pick: Dictionary) -> Dictionary:
	if not bool(base_pick.get("hit", false)):
		return base_pick

	var mmi_obj: Object = base_pick.get("mmi", null)
	if mmi_obj == citizens_mmi:
		var inst_i: int = int(base_pick.get("instance", base_pick.get("idx", -1)))
		if inst_i >= 0 and inst_i < _mmi_to_citizen_idx.size():
			return format_citizen_inspector_card(_mmi_to_citizen_idx[inst_i])
	elif mmi_obj == carts_mmi:
		var c_inst: int = int(base_pick.get("instance", base_pick.get("idx", -1)))
		if c_inst >= 0 and c_inst < _mmi_to_cart_idx.size():
			var code: int = _mmi_to_cart_idx[c_inst]
			if code < 100 and code < carts.size():
				var ct: Dictionary = carts[code]
				return {
					"hit": true,
					"title": "SIM CART — %s" % str(ct["name"]),
					"tooltip": "%s (%s)" % [str(ct["name"]), str(ct["state"])],
					"body": "State: %s\nRoute: %s -> %s\nCargo: %s (%.1f units)" % [
						str(ct["state"]), str(ct["src_id"]), str(ct["dst_id"]),
						GOOD_LABELS.get(str(ct["good"]), "Empty"), float(ct["qty"])
					],
				}
			elif code >= 100 and (code - 100) < caravans.size():
				var cv: Dictionary = caravans[code - 100]
				return {
					"hit": true,
					"title": "TRADE CARAVAN — %s" % str(cv["name"]),
					"tooltip": "%s (%s)" % [str(cv["name"]), str(cv["state"])],
					"body": "State: %s\nCargo: %s (%.0f units)\nDepot: %s" % [
						str(cv["state"]), GOOD_LABELS.get(str(cv["good"]), str(cv["good"])), float(cv["qty"]), str(cv["depot_id"])
					],
				}

	var rec: Dictionary = base_pick.get("record", {}) as Dictionary if base_pick.get("record") is Dictionary else {}
	if rec.has("sim_citizen_idx"):
		return format_citizen_inspector_card(int(rec["sim_citizen_idx"]))
	if rec.has("sim_storage_idx"):
		var sd_st: Dictionary = _format_storage_status_data(int(rec["sim_storage_idx"]))
		var body_st := PackedStringArray()
		for pr_row: Array in (sd_st.get("properties", []) as Array):
			body_st.append("%s: %s" % [str(pr_row[0]), str(pr_row[1])])
		return {
			"hit": true,
			"title": "STORAGE — %s" % str(sd_st.get("name", "")),
			"tooltip": "%s · %s" % [str(sd_st.get("name", "")), str(sd_st.get("subtitle", ""))],
			"body": "\n".join(body_st),
		}
	if rec.has("sim_cart_idx"):
		var ci_c: int = int(rec["sim_cart_idx"])
		if ci_c >= 0 and ci_c < carts.size():
			var ct2: Dictionary = carts[ci_c]
			return {
				"hit": true,
				"title": "SIM CART — %s (%s)" % [str(ct2["name"]), str(ct2.get("proto_label", ""))],
				"tooltip": "%s (%s)" % [str(ct2["name"]), str(ct2["state"])],
				"body": "Model: %s\nState: %s\nRoute: %s -> %s\nCargo: %s (%.1f units)" % [
					str(ct2.get("proto_key", "")), str(ct2["state"]), str(ct2["src_id"]), str(ct2["dst_id"]),
					GOOD_LABELS.get(str(ct2["good"]), "Empty"), float(ct2["qty"])
				],
			}
	if rec.has("sim_caravan_idx"):
		var vi_c: int = int(rec["sim_caravan_idx"])
		if vi_c >= 0 and vi_c < caravans.size():
			var cv2: Dictionary = caravans[vi_c]
			return {
				"hit": true,
				"title": "TRADE CARAVAN — %s" % str(cv2["name"]),
				"tooltip": "%s (%s)" % [str(cv2["name"]), str(cv2["state"])],
				"body": "Vehicles: %s\nState: %s\nCargo: %s (%.0f units)\nDepot: %s" % [
					str(cv2.get("unit_labels", "")), str(cv2["state"]), GOOD_LABELS.get(str(cv2["good"]), str(cv2["good"])), float(cv2["qty"]), str(cv2["depot_id"])
				],
			}

	if rec.has("sim_moot_slab_idx"):
		var ms_d: Dictionary = get_moot_slab_state(int(rec["sim_moot_slab_idx"]))
		if not ms_d.is_empty():
			return {
				"hit": true,
				"title": "SILENT MOOT — %s" % str(ms_d["title"]),
				"tooltip": "%s (%s)" % [str(ms_d["title"]), str(ms_d["season_label"])],
				"body": "Season: %s\nSasquatch Offer: %.0f × %s\nRequested Town Gift: %.0f × %s (Available: %.0f)\nState: %s" % [
					str(ms_d["season_label"]), float(ms_d["offer_qty"]), str(ms_d["offer_label"]),
					float(ms_d["ask_qty"]), str(ms_d["ask_label"]), float(ms_d["town_available"]),
					"Traded" if bool(ms_d["traded"]) else ("Active — Press [E] to Barter" if bool(ms_d["moot_active"]) else "Off-Season")
				],
			}

	var pid_check: String = str(rec.get("id", base_pick.get("id", "")))
	if pid_check != "" and places.has(pid_check):
		var pl: Dictionary = places[pid_check] as Dictionary
		var u_pl: Dictionary = get_place_storage_usage(pid_check)
		var present: int = 0
		for ci_p: int in range(citizens.size()):
			if str(citizens[ci_p]["place_id"]) == pid_check and not bool(citizens[ci_p]["moving"]):
				present += 1
		var st_parts := PackedStringArray()
		var stk_p: Dictionary = pl["stock"] as Dictionary
		for gk_p: String in ALL_GOODS:
			var qv: float = float(stk_p.get(gk_p, 0.0))
			if qv >= 0.5:
				st_parts.append("%s:%.0f" % [gk_p, qv])
		var rb_note: String = (" | Rentable Beds: %d/%d" % [int(pl.get("rent_occ", 0)), int(pl.get("rent_beds", 0))]) if int(pl.get("rent_beds", 0)) > 0 else (" | Rentable Beds: 0 (Camp)" if pid_check == "sw_nw_cedar_camp" else "")
		var sim_note: String = "\n--- SIM & STORAGE BUDGET ---\nKind: %s | Residents: %d/%d%s | Workers: %d | Present: %d\nStorage: %.2f / %.2f m³ | %.0f / %.0f kg (%s)" % [
			str(pl["kind"]), (pl["residents"] as Array).size(), int(pl["beds"]), rb_note, (pl["workers"] as Array).size(), present,
			float(u_pl["used_m3"]), float(u_pl["cap_m3"]), float(u_pl["used_kg"]), float(u_pl["cap_kg"]), str(u_pl["limiting"])
		]
		if not st_parts.is_empty():
			sim_note += "\nStocks: " + ", ".join(st_parts)
		var out_d: Dictionary = base_pick.duplicate()
		out_d["body"] = str(base_pick.get("body", "")) + sim_note
		return out_d

	return base_pick


func format_sim_hud_text(day_val: float, hour_val: float) -> String:
	var wday: int = posmod(int(floorf(day_val)), 7)
	var by_act: Dictionary = metrics.get("by_activity", {}) as Dictionary
	var stks: Dictionary = get_warehouse_stocks()
	var lrep: Dictionary = get_ledger_report()
	var srep: Dictionary = get_city_storage_budget_report()
	var active_carts: int = 0
	for ct: Dictionary in carts:
		if bool(ct["moving"]):
			active_carts += 1
	var vis_cv: int = 0
	for cv: Dictionary in caravans:
		if bool(cv["visible"]):
			vis_cv += 1

	var lines := PackedStringArray()
	lines.append("SKYWATCH SUBSIDIZED ECONOMY & SIM LAYER  ·  %s  %02d:%02d" % [WEEKDAYS[wday], int(floorf(hour_val)), int(floorf(fposmod(hour_val, 1.0) * 60.0))])
	lines.append("Pop: %d (%d Workers · %d Dependants · 0 Homeless) | Pilgrims: %d | Embodied: %d (%d Rigged + %d MMI)" % [
		int(metrics["population"]), int(metrics["workers"]), int(metrics["dependants"]),
		int(metrics["active_pilgrims"]), int(metrics["active_outdoor"]), int(metrics["embodied_rigged"]), int(metrics["embodied_multimesh"])
	])
	lines.append("Treasury: %.0f Talents (Subsidy +%.0f T) | Hauling Carts: %d/%d | Porter Hauls: %d | Convoys: %d" % [
		treasury_talents(), float(money["subsidy_received"]),
		active_carts, carts.size(), int(metrics["porter_hauls"]), vis_cv
	])
	lines.append("Storage Budget: %.1f / %.1f m³ (%.1f t / %.1f t · %d 3D Bays · Mesa Basement %.1f/%.1f m³) | Ledger Res: %.4f" % [
		float(srep["used_m3"]), float(srep["cap_m3"]), float(srep["used_kg"]) * 0.001, float(srep["cap_kg"]) * 0.001,
		int(srep["containers_count"]), float(srep["mesa_basement_used_m3"]), float(srep["mesa_basement_cap_m3"]),
		float(lrep["max_abs_residual"])
	])
	lines.append("Now: Work %d · Walk %d · Eat %d · Drink %d · Shop %d · Social/Relax %d · Pray %d · Sleep %d" % [
		int(by_act.get("WORK", 0)), int(by_act.get("WALK", 0)), int(by_act.get("EAT", 0)), int(by_act.get("DRINK", 0)),
		int(by_act.get("BUY", 0)), int(by_act.get("SOCIALIZE", 0)) + int(by_act.get("RELAX", 0)),
		int(by_act.get("CONTEMPLATE", 0)), int(by_act.get("SLEEP", 0))
	])
	lines.append("--- ROYAL SUBSIDY, IMPORTED PRECISION REAGENTS & EXPORT STOCKS ---")
	lines.append("Food:   Rice %.0f · Frostoat %.0f · Flour %.0f · Flatbread %.0f · Snowpotato %.0f · Apricot %.0f · Chai %.0f" % [
		float(stks["rice"]), float(stks["frostoat"]), float(stks["flour"]), float(stks["flatbread"]),
		float(stks["snowpotato"]), float(stks["apricot"]), float(stks["spiced_chai"])
	])
	lines.append("Import: Lens Blanks %.0f · Roketstad Gears %.0f · Fine Tools %.0f · Bronze %.0f · Folio %.0f · Qiviut %.0f · Salvage %.0f" % [
		float(stks["lens_blanks"]), float(stks["precision_parts"]), float(stks["fine_tools"]),
		float(stks["bronze_ingots"]), float(stks["palm_paper"]), float(stks["qiviut_wool"]), float(stks["ancient_salvage"])
	])
	lines.append("Export: Brass Optics %.0f · Star Almanacs %.0f · Cloth %.0f · Poultice %.0f · Salt %.0f · Tea %.0f · Charcoal %.0f" % [
		float(stks["brass_optics"]), float(stks["almanacs"]), float(stks["cloth"]),
		float(stks["poultice"]), float(stks["salt"]), float(stks["tea_leaves"]), float(stks["charcoal_fuel"])
	])
	return "\n".join(lines)


func get_minimap_crowd_points(max_pts: int = 120) -> Array[Vector2]:
	var out: Array[Vector2] = []
	var step_c: int = maxi(1, int(citizens.size() / maxi(1, max_pts)))
	for i: int in range(0, citizens.size(), step_c):
		var c: Dictionary = citizens[i]
		if not bool(c["hidden"]):
			var p: Vector3 = c["pos"] as Vector3
			out.append(Vector2(p.x, p.z))
	return out


# ===========================================================================
# 8. PROCEDURAL MULTIMESH GEOMETRY FOR FAR CITIZENS & HAULING CARTS
# ===========================================================================

static func _append_box_to_st(st: SurfaceTool, center: Vector3, sz: Vector3, col: Color) -> void:
	var bm := BoxMesh.new()
	bm.size = sz
	var arr: Array = bm.surface_get_arrays(0)
	var vv: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var nn: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var ii: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	for idx: int in ii:
		st.set_normal(nn[idx])
		st.set_color(col)
		st.add_vertex(vv[idx] + center)


static func _build_embodied_citizen_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_box_to_st(st, Vector3(-0.11, 0.38, 0.0), Vector3(0.14, 0.76, 0.16), Color(0.32, 0.28, 0.25))
	_append_box_to_st(st, Vector3(0.11, 0.38, 0.0), Vector3(0.14, 0.76, 0.16), Color(0.32, 0.28, 0.25))
	_append_box_to_st(st, Vector3(0.0, 0.72, 0.0), Vector3(0.42, 0.44, 0.28), Color(0.92, 0.92, 0.92))
	_append_box_to_st(st, Vector3(0.0, 1.14, 0.0), Vector3(0.44, 0.50, 0.26), Color(1.0, 1.0, 1.0))
	_append_box_to_st(st, Vector3(0.0, 0.92, 0.0), Vector3(0.45, 0.10, 0.28), Color(1.15, 1.05, 0.78))
	_append_box_to_st(st, Vector3(-0.27, 1.08, 0.03), Vector3(0.11, 0.48, 0.13), Color(0.94, 0.94, 0.94))
	_append_box_to_st(st, Vector3(0.27, 1.08, 0.03), Vector3(0.11, 0.48, 0.13), Color(0.94, 0.94, 0.94))
	_append_box_to_st(st, Vector3(0.0, 1.50, 0.02), Vector3(0.21, 0.23, 0.22), Color(0.76, 0.56, 0.42))
	_append_box_to_st(st, Vector3(0.0, 1.63, -0.01), Vector3(0.26, 0.14, 0.27), Color(1.08, 1.04, 0.96))
	return st.commit()


static func _build_hauling_cart_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wood := Color(0.54, 0.38, 0.24)
	var rim := Color(0.32, 0.26, 0.22)
	_append_box_to_st(st, Vector3(0.0, 0.62, -0.35), Vector3(1.18, 0.10, 1.75), wood)
	_append_box_to_st(st, Vector3(-0.56, 0.84, -0.35), Vector3(0.08, 0.36, 1.72), wood)
	_append_box_to_st(st, Vector3(0.56, 0.84, -0.35), Vector3(0.08, 0.36, 1.72), wood)
	_append_box_to_st(st, Vector3(0.0, 0.84, -1.18), Vector3(1.18, 0.36, 0.08), wood)
	_append_box_to_st(st, Vector3(-0.36, 0.72, 0.95), Vector3(0.07, 0.07, 1.15), wood)
	_append_box_to_st(st, Vector3(0.36, 0.72, 0.95), Vector3(0.07, 0.07, 1.15), wood)
	for sx: float in [-0.66, 0.66]:
		for wi: int in range(8):
			var a: float = TAU * float(wi) / 8.0
			var wy: float = 0.46 + sin(a) * 0.42
			var wz: float = -0.35 + cos(a) * 0.42
			_append_box_to_st(st, Vector3(sx, wy, wz), Vector3(0.08, 0.22, 0.22), rim)
		_append_box_to_st(st, Vector3(sx, 0.46, -0.35), Vector3(0.12, 0.18, 0.18), wood)
	_append_box_to_st(st, Vector3(-0.22, 0.96, -0.45), Vector3(0.46, 0.46, 0.68), Color(1.05, 1.0, 0.90))
	_append_box_to_st(st, Vector3(0.24, 0.92, -0.22), Vector3(0.44, 0.38, 0.62), Color(0.98, 0.94, 0.86))
	_append_box_to_st(st, Vector3(0.0, 0.52, 1.35), Vector3(0.34, 0.96, 0.24), Color(0.55, 0.48, 0.40))
	_append_box_to_st(st, Vector3(0.0, 1.16, 1.38), Vector3(0.40, 0.46, 0.24), Color(0.88, 0.82, 0.72))
	_append_box_to_st(st, Vector3(0.0, 1.52, 1.40), Vector3(0.22, 0.24, 0.22), Color(0.76, 0.56, 0.42))
	return st.commit()
