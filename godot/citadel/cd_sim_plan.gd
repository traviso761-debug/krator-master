extends RefCounted
## THE HOUSEHOLD'S BOOK (2026-12-26): who lives in the citadel, where they sleep, what they do at every hour of the seven days, what is kept where and who carries it. Data
## and plain functions, no nodes: cd_sim_layer.gd walks it, tests/citadel_sim_test.gd reads it, and one can read it oneself.
##
## A LINE OF PEOPLE: [id, how one speaks of them, how many, sex ("m", "f", "" either), what they wear (cd_folk_looks.gd), the room their bed is in (cd_plan.gd), their mess,
## how hard the work is, {the week}]. The week is a day's book for every day ("*") and one for each day that is otherwise ("0" Manḍē, "1" Ṭyūsḍē, "2" Vensḍē, "3" Tarsḍē,
## "4" Firaiḍē, "5" Sa'arḍē, "6" Sanḍē).
## A DAY'S BOOK: "hour.minute WHAT where; …". WHAT:
##   WORK a+b*40      a post; several: a round, 40 minutes at each
##   DUTY a           to stand by at a ceremony or a table (work, but nobody is missed there)
##   EAT [mess][@place]   a meal out of that mess's store (one's own if none is said), at its table or at that place
##   PACK a           a meal out of the bag: whoever has one before them in the book takes it along from the table before
##   FREE a+b+c       one's own time: one of them, whichever it is today
##   REST [a]         on one's bed, or sitting at that place          SLEEP            HOME   out at the gate and down to the town
## For the first four the hour is when one is there (whoever has far to go sets off in time); for the others it is when one gets up and goes.
## "bed" is one's own, to sit on; "own" the table of one's own house in the yard.
## THE WEEK'S AFFAIRS (`AFFAIRS`) are cut into these days: from, to, who and where; a meal they run over is eaten after them.
## Where things stand and how one walks there is data/walk.json's (tools/places.py): every place named here is one of its places.
##
## The hours, the offices and the names of the feasts are *proposed*. What the texts say of them (cd_words*.gd) is kept to: eight beds at the gate and one of the eight always on
## the wall; the 24th bed of the barrack, which nobody sleeps in; ten of the damsels' twenty sleep in; six valets; twelve clerks; somebody sits up with the Felt Room's fire.

const FILE := "res://citadel/data/walk.json"
const LEAD := 90.0      # minutes before an affair in which whoever has to be there begins nothing new
const DAYS := ["Manḍē", "Ṭyūsḍē", "Vensḍē", "Tarsḍē", "Firaiḍē", "Sa'arḍē", "Sanḍē"]

# ------------------------------------------------------------------------------------------------ the people
## places that whole houses go to when they are free: written "~men" and so on in a day's book
const COMMON := {
	"~men": "under.men.game+under.men.stove+under.men.loft+under.hall.stand+bed", "~women": "under.women.sewing+under.women.loft+under.women.wash+bed+bed", "~yard": "yard.bench+yard.boards.front+yard.meadow+own+own",
	"~out": "upper.walk+spine.talk+cups.court+feast.balcony+kitchen.stand+chasm.benches+court.trees", "~harem": "harem.court+harem.winter+harem.court.walk+harem.winter.chairs+harem.court.dice+harem.school.music",
	"~guard": "guard.bench+guard.fire+guard.arms+guard.barrack+forest.lie"}

const PEOPLE := [
	# ------------------------------------------------ the Sultan and those about him
	["sultan", "the Sultan", 1, "m", "sultan", "sultan.plain", "sultan", 0.0, {
		"*": "7 DUTY sultan.levee; 7.50 EAT; 8.50 REST sultan.chair; 10.40 FREE sultan.ring; 12.30 EAT; 13.30 REST; 16 FREE upper.walk; 18.50 EAT; 19.50 FREE sultan.dice; 21.40 DUTY sultan.levee; 22.10 SLEEP",
		"0": "7 DUTY sultan.levee; 7.45 EAT; 8.30 REST sultan.chair; 14.10 EAT; 15.10 REST; 17 FREE sultan.ring; 18.50 EAT; 19.50 FREE sultan.dice; 21.40 DUTY sultan.levee; 22.10 SLEEP",
		"1": "7 DUTY sultan.levee; 7.45 EAT; 8.30 REST sultan.chair; 14.10 EAT; 14.50 REST sultan.bay; 16 FREE upper.walk; 18.50 EAT; 19.50 FREE sultan.dice; 21.40 DUTY sultan.levee; 22.10 SLEEP",
		"2": "5.50 DUTY sultan.levee; 6.20 EAT; 6.55 REST bath.pool; 12.20 PACK bath.rest; 13 REST; 19.10 EAT harem@harem.valide; 20 FREE harem.night.beans; 21.30 SLEEP",
		"3": "7.10 DUTY sultan.levee; 7.50 EAT; 13.40 EAT; 14.30 REST; 22.30 DUTY sultan.levee; 23 SLEEP",
		"4": "7 DUTY sultan.levee; 7.40 EAT; 8.10 FREE night.kiosk; 12.40 EAT harem@harem.court; 13.40 FREE harem.first; 16.30 FREE sultan.ring; 18.50 EAT; 19.50 FREE sultan.dice; 21.40 DUTY sultan.levee; 22.10 SLEEP",
		"5": "7.30 DUTY sultan.levee; 8.10 EAT; 8.50 REST sultan.bay; 10 FREE upper.walk; 13 EAT; 13.50 REST; 26.10 SLEEP",
		"6": "7.10 DUTY sultan.levee; 7.40 EAT; 13.50 EAT harem@harem.court; 14.50 FREE harem.valide; 16.40 REST sultan.bay; 18.50 EAT; 19.50 FREE sultan.dice; 21.40 DUTY sultan.levee; 22.10 SLEEP"}],
	["litterman", "one of the four who carry him", 4, "m", "litterman", "cups.valets", "hall", 0.7, {
		"*": "5.40 EAT; 6.50 WORK @sultan; 13.50 EAT; 14.50 WORK @sultan; 19.10 EAT; 20 WORK @sultan; 22.40 SLEEP",
		"0": "5.40 EAT; 6.50 WORK @sultan; 14.40 EAT; 15.40 WORK @sultan; 19.10 EAT; 20 WORK @sultan; 22.40 SLEEP",
		"2": "5.05 EAT; 5.45 WORK @sultan; 11 PACK @sultan; 11.40 WORK @sultan; 16.10 EAT; 16.50 WORK @sultan; 20 EAT harem@harem.lodge; 20.40 WORK @sultan; 24 SLEEP",
		"3": "5.40 EAT; 6.50 WORK @sultan; 14.40 EAT; 15.40 WORK @sultan; 18.50 EAT; 19.40 WORK @sultan; 22.40 SLEEP",
		"4": "5.40 EAT; 6.50 WORK @sultan; 13 EAT harem@harem.lodge; 13.40 WORK @sultan; 19.10 EAT; 20 WORK @sultan; 22.40 SLEEP",
		"5": "5.40 EAT; 6.50 WORK @sultan; 14 EAT; 15 WORK @sultan; 20.30 EAT dome@dome.servery; 21.20 WORK @sultan; 26.20 SLEEP",
		"6": "6.40 EAT; 7.40 WORK @sultan; 14 EAT harem@harem.lodge; 14.40 WORK @sultan; 19.10 EAT; 20 WORK @sultan; 22.40 SLEEP"}],
	["valet", "a valet of the bedchamber", 2, "m", "valet", "cups.valets", "hall", 0.3, {
		"2": "5 EAT; 5.35 WORK sultan.levee; 6.40 WORK sultan.robes; 11.40 EAT; 13 WORK cups.boots; 15.10 WORK sultan.robes+sultan.bath*50; 17 FREE cups.boots+cups.valets; 18 EAT; 19.20 FREE cups.boots+cups.valets; 22 WORK sultan.levee; 24.20 SLEEP",
		"3": "6.20 EAT; 7 WORK sultan.levee; 8 WORK sultan.robes; 11.40 EAT; 13 WORK cups.boots; 15.10 WORK sultan.robes+sultan.bath*50; 17 FREE cups.boots+cups.valets; 18 EAT; 19.20 WORK sultan.dice; 22 WORK sultan.levee; 23.30 SLEEP",
		"*": "5.40 EAT; 6.40 WORK sultan.levee; 7.50 WORK sultan.robes; 11.40 EAT; 13 WORK cups.boots; 15.10 WORK sultan.robes+sultan.bath*50; 17 FREE cups.boots+cups.valets; 18 EAT; 19.20 WORK sultan.dice; 21.30 WORK sultan.levee; 22.50 SLEEP",
		"5": "6.10 EAT; 7.10 WORK sultan.levee; 8.20 WORK sultan.robes; 11.40 EAT; 13 WORK cups.boots; 15.10 WORK sultan.robes+sultan.bath*50; 26.20 SLEEP",
		"6": "6.20 EAT; 7.10 WORK sultan.levee; 7.50 WORK sultan.robes; 11.40 EAT; 13 FREE cups.boots+cups.valets; 18 EAT; 19.20 WORK sultan.dice; 21.30 WORK sultan.levee; 22.50 SLEEP"}],
	["guard.day", "of the palace guard", 2, "", "guard", "under.men", "hall", 0.2, {
		"*": "5 EAT; 6 WORK sultan.guards; 13.50 EAT; 14.40 FREE ~men; 18.30 EAT; 19.20 FREE ~men; 20.40 SLEEP"}],
	["guard.eve", "of the palace guard", 2, "", "guard", "under.men", "hall", 0.2, {
		"*": "8 EAT; 9 FREE under.men.stove+spine.walls; 12.10 EAT; 13.40 WORK sultan.guards; 22.20 EAT; 23.10 SLEEP"}],
	["guard.night", "of the palace guard, by night", 1, "", "guard", "under.men", "hall", 0.2, {
		"*": "7 EAT; 7.50 SLEEP; 15.40 FREE ~men; 18.10 EAT; 19 FREE ~men; 21.40 WORK sultan.guards; 25.30 PACK sultan.guards; 26 WORK sultan.guards"}],

	# ------------------------------------------------ the Grand Vizier's house
	["vizier", "the Grand Vizier", 1, "m", "vizier", "vizier.bed", "vizier", 0.2, {
		"*": "5.30 WORK vizier.study; 7 EAT @vizier.table; 8 WORK vizier.divan; 12.20 EAT @vizier.table; 13.10 WORK vizier.study; 17 FREE vizier.court; 18.30 EAT @vizier.table; 19.20 WORK vizier.study; 22.40 SLEEP",
		"2": "5.30 WORK vizier.study; 7 EAT @vizier.table; 8 REST bath.navel; 9.40 REST bath.rest; 12.20 EAT @vizier.table; 14.20 WORK seals.maps; 18.30 EAT @vizier.table; 19.20 WORK vizier.study; 22.40 SLEEP",
		"4": "5.30 WORK vizier.study; 7 EAT @vizier.table; 8 WORK vizier.study; 12 EAT @vizier.table; 18 EAT @vizier.table; 19 WORK vizier.study; 22.40 SLEEP",
		"5": "6 WORK vizier.study; 7.20 EAT @vizier.table; 8.20 WORK vizier.divan; 12.20 EAT @vizier.table; 13.10 REST; 25.50 SLEEP",
		"6": "7 EAT @vizier.table; 14.20 EAT @vizier.table; 15.20 REST vizier.study; 18.30 EAT @vizier.table; 19.20 WORK vizier.study; 22 SLEEP"}],
	["ledger", "a clerk of the Ledger Hall", 7, "", "clerk", "vizier.clerks", "vizier", 0.2, {
		"*": "6.10 EAT; 7.20 WORK vizier.ledgers.desks; 11.50 EAT; 13 WORK vizier.ledgers.desks; 17.10 FREE vizier.court+vizier.clerks+street.smoke+chasm.benches+chasm.bridge+chasm.lover+chasm.behind+chasm.floor; 18.50 EAT; 19.50 FREE vizier.clerks.table+vizier.clerks; 21.30 SLEEP",
		"5": "6.10 EAT; 7.20 WORK vizier.ledgers.desks; 11.50 EAT; 13 FREE vizier.clerks+vizier.court+vizier.clerks.table; 25.50 SLEEP",
		"6": "9 EAT; 10 FREE vizier.court+chasm.benches+bowl.benches+street.orchard; 13 EAT; 14 FREE chasm.benches+vizier.clerks+street.benches; 18.50 EAT; 19.50 FREE vizier.clerks.table; 21.30 SLEEP"}],
	["secretary", "of the Grand Vizier's own table", 2, "", "clerk", "vizier.clerks", "vizier", 0.2, {
		"*": "5.50 EAT; 6.50 WORK vizier.study.stand; 8 WORK vizier.ante+vizier.divan.stand*90; 12.30 EAT; 13.30 WORK vizier.ante; 17.10 FREE vizier.court+vizier.clerks; 18.50 EAT; 19.40 WORK vizier.study.stand; 21 FREE vizier.clerks.table; 21.50 SLEEP",
		"5": "5.50 EAT; 6.50 WORK vizier.study.stand; 8 WORK vizier.ante; 12.30 EAT; 13.30 FREE vizier.court+vizier.clerks; 25.50 SLEEP",
		"6": "8.30 EAT; 9.30 FREE vizier.court; 13 EAT; 14 FREE chasm.benches+vizier.court; 18.50 EAT; 19.40 FREE vizier.clerks.table; 21.30 SLEEP"}],
	["sealclerk", "a clerk of the Chancellery", 2, "", "clerk", "vizier.clerks", "vizier", 0.2, {
		"*": "6 EAT; 7.30 WORK seals.hall.desks; 12 PACK street.benches; 12.50 WORK seals.hall+seals.maps*70; 16.30 FREE street.benches+street.orchard; 18.50 EAT; 19.50 FREE vizier.clerks.table; 21.30 SLEEP",
		"5": "6 EAT; 7.30 WORK seals.hall.desks; 12 PACK street.benches; 13 FREE vizier.clerks+vizier.court; 25.50 SLEEP",
		"6": "8 EAT; 9.30 FREE street.orchard+street.benches; 13 EAT; 14 FREE vizier.clerks+vizier.court; 18.50 EAT; 19.50 FREE vizier.clerks.table; 21.30 SLEEP"}],
	["librarian", "who keeps the Library", 1, "", "clerk", "vizier.clerks", "vizier", 0.2, {
		"*": "6.50 EAT; 8.40 WORK divan.shelves+divan.readers*80; 12 PACK divan.bench; 12.40 WORK divan.wheels+divan.shelves+divan.realm*60; 16.30 FREE ~out; 18.50 EAT; 19.50 FREE vizier.clerks.table; 21.30 SLEEP",
		"6": "9 EAT; 10 FREE vizier.court+chasm.benches; 13 EAT; 14 FREE vizier.clerks; 18.50 EAT; 19.50 FREE vizier.clerks.table; 21.30 SLEEP"}],

	# ------------------------------------------------ the officers of state and their houses
	["treasurer", "the Treasurer", 1, "", "officer", "mint.office", "mint", 0.2, {
		"*": "6.30 EAT; 7.20 WORK mint.office.desk; 9.40 WORK mint.hall.counter; 12.20 EAT; 13.10 WORK mint.office.desk; 15.10 WORK mint.strong+mint.press.table*60; 16.40 FREE street.orchard+street.benches; 18.50 EAT; 19.40 WORK mint.office.desk; 20.30 FREE mint.office.game; 21.20 SLEEP",
		"5": "6.30 EAT; 7.20 WORK mint.office.desk; 9.40 WORK mint.hall.counter; 12.20 EAT; 13.10 REST; 25.40 SLEEP", "6": "7.10 EAT; 14.40 EAT; 15.30 REST; 18.50 EAT; 19.40 FREE mint.office.game; 21 SLEEP"}],
	["sealkeeper", "the Keeper of the Seals", 1, "", "officer", "seals.wax", "seals", 0.2, {
		"*": "6.30 EAT; 7.20 WORK seals.hall.book; 12.20 EAT; 13.10 WORK seals.maps.table; 16.30 FREE street.orchard; 17.50 WORK seals.hall.wax; 18.50 EAT; 19.40 FREE seals.maps.stools; 21.20 SLEEP",
		"5": "6.30 EAT; 7.20 WORK seals.hall.book; 12.20 EAT; 13.10 REST; 25.40 SLEEP", "6": "7.10 EAT; 14.40 EAT; 15.30 REST; 18.50 EAT; 19.40 FREE seals.maps.stools; 21 SLEEP"}],
	["waxclerk", "who boils the wax", 1, "", "clerk", "seals.wax", "seals", 0.3, {
		"*": "6 EAT; 6.50 WORK seals.wax.kettles; 11.40 EAT; 12.30 WORK seals.wax.table+seals.wax.kettles*70; 17.40 WORK seals.hall.wax; 18.40 EAT; 19.30 FREE seals.maps.stools; 21 SLEEP",
		"6": "7 EAT; 8 FREE street.orchard+street.benches; 12.30 EAT; 13.30 FREE street.orchard+bowl.benches; 18.40 EAT; 19.30 FREE seals.maps.stools; 21 SLEEP"}],
	["chamberlain", "the High Chamberlain", 1, "", "officer", "town", "town", 0.1, {
		"*": "7 EAT; 8.40 WORK talar.book; 10.10 WORK waiting.loggia; 12.10 EAT ushers; 13 WORK waiting.tile; 15 WORK waiting.ushers; 17 HOME; 18.40 EAT; 21.30 SLEEP",
		"5": "8 EAT; 9.20 WORK waiting.loggia; 12.10 EAT ushers; 13 WORK waiting.ushers; 25.40 SLEEP", "6": "7.20 EAT; 14.20 EAT; 18.40 EAT; 21 SLEEP"}],
	["moneyer", "a moneyer of the court mint", 3, "", "stable", "town", "town", 0.6, {
		"*": "5.30 EAT; 7.10 WORK mint.press.screw+mint.press.furnace+mint.press.table*70; 11.50 PACK street.benches; 12.30 WORK mint.press.furnace+mint.press.table+mint.press.screw*70; 16.40 HOME; 18.30 EAT; 21 SLEEP",
		"6": "8 EAT; 12.30 EAT; 18.30 EAT; 21 SLEEP"}],
	["petclerk", "a clerk of petitions", 4, "", "clerk", "town", "town", 0.1, {
		"*": "6 EAT; 7.40 WORK court.clerks; 12 PACK court.arcade.w; 12.50 WORK court.clerks+court.clerks.stand*90; 16.20 HOME; 18.20 EAT; 21 SLEEP",
		"5": "6 EAT; 7.40 WORK court.clerks; 12 PACK court.arcade.w; 12.50 WORK court.clerks; 25.30 SLEEP", "6": "9 EAT; 13 EAT; 18.20 EAT; 21 SLEEP"}],
	["physician", "a physician of the White Lily", 2, "", "physician", "town", "town", 0.1, {
		"*": "6.30 EAT; 8.20 WORK wheel.physic; 11.50 EAT hall; 13 WORK wheel.physic+wheel.robes*100; 15.50 WORK upper.dose+upper.walk*200; 17.30 HOME; 19 EAT; 21.30 SLEEP",
		"5": "6.30 EAT; 8.20 WORK wheel.physic; 11.50 EAT hall; 13 WORK wheel.physic; 25.30 SLEEP", "6": "7.20 EAT; 14.20 EAT; 18.40 EAT; 21 SLEEP"}],
	["waterkeeper", "the Keeper of Waters", 1, "f", "keeper", "court.keeper", "keeper", 0.4, {
		"*": "4.50 EAT; 6 WORK sea.book+sea.dock*40; 8 WORK court.keeper; 9.40 WORK rills.trees+rills.work*50; 12.30 EAT; 13.20 REST; 14.50 WORK court.lung+court.fountain*40; 17.30 WORK court.keeper; 19 EAT; 20.10 SLEEP"}],

	# ------------------------------------------------ the barrack (the 24th bed is made every evening and nobody sleeps in it)
	["captain", "the Captain of the guard", 1, "", "officer", "guard.barrack", "barrack", 0.3, {
		"*": "5.50 EAT; 6.50 WORK guard.drill.captain; 8.10 WORK guard.arms; 11.50 EAT; 12.50 REST; 14.30 WORK guard.gates; 17.50 WORK guard.drill.captain; 19 EAT; 20 FREE ~guard; 21.40 SLEEP",
		"4": "5.50 EAT; 6.50 WORK guard.drill.captain; 8.10 WORK guard.arms; 11.50 EAT; 17.30 EAT company; 18.20 FREE ~guard; 21.40 SLEEP",
		"5": "5.50 EAT; 6.50 WORK guard.drill.captain; 8.10 WORK guard.arms; 11.50 EAT; 12.50 REST; 25.20 SLEEP", "6": "8.20 EAT; 13.10 EAT; 14 REST; 17.50 WORK guard.drill.captain; 19 EAT; 20 FREE ~guard; 21.40 SLEEP"}],
	["guard.a", "of the guard, the morning watch", 4, "", "guard", "guard.barrack", "barrack", 0.3, {
		"*": "4.50 EAT; 6.40 WORK court.guards+gate.watch*30; 11.40 EAT company; 12.30 WORK court.guards+gate.watch*30; 14.10 FREE ~guard; 17.50 WORK guard.drill; 19 EAT; 19.50 FREE ~guard; 21 SLEEP",
		"6": "5.40 EAT; 7.30 WORK court.guards+gate.watch*30; 11.40 EAT company; 12.30 WORK court.guards+gate.watch*30; 14 FREE guard.bench+forest.lie; 17.50 WORK guard.drill; 19 EAT; 19.50 FREE ~guard; 21 SLEEP"}],
	["guard.b", "of the guard, the evening watch", 4, "", "guard", "guard.barrack", "barrack", 0.3, {
		"*": "5.50 EAT; 6.50 WORK guard.drill; 8.10 FREE ~guard; 11.30 EAT; 13.50 WORK court.guards+gate.watch*30; 17 EAT company; 18 WORK talar.guard; 21.40 SLEEP",
		"3": "5.50 EAT; 6.50 WORK guard.drill; 8.10 FREE ~guard; 11.30 EAT; 13.50 WORK court.guards+gate.watch*30; 16.30 EAT company; 18 WORK talar.guard; 21.40 SLEEP",
		"5": "5.50 EAT; 6.50 WORK guard.drill; 8.10 FREE ~guard; 11.30 EAT; 12.20 REST; 16.30 EAT; 25.30 SLEEP"}],
	["guard.c", "of the guard, the Dome's watch", 3, "", "guard", "guard.barrack", "barrack", 0.3, {
		"*": "6 EAT; 8 WORK dome.guards; 12 EAT dome@dome.servery; 12.40 WORK dome.guards; 16.10 FREE ~guard; 17.50 WORK guard.drill; 19 EAT; 20 FREE ~guard; 21.30 SLEEP"}],
	["guard.d", "of the guard, the hay gate's watch", 3, "", "guard", "guard.barrack", "barrack", 0.3, {
		"*": "5.50 EAT; 6.50 WORK guard.gates; 11.50 EAT; 12.40 WORK guard.gates; 16 FREE ~guard; 17.50 WORK guard.drill; 19 EAT; 20 FREE ~guard; 21.30 SLEEP"}],
	["guard.e", "of the guard, the night watch", 3, "", "guard", "guard.barrack", "barrack", 0.3, {
		"*": "6.40 EAT; 7.30 SLEEP; 14.50 FREE ~guard; 17.50 WORK guard.drill; 19 EAT; 20.10 WORK walls.tower.south+guard.gates*150; 24.30 PACK guard.fire; 25.10 WORK guard.gates+walls.tower.south*150"}],
	["stable", "a groom of the pack beasts", 4, "", "stable", "guard.barrack", "barrack", 0.6, {
		"*": "5 EAT; 5.40 WORK guard.stable; 11.20 EAT; 12.40 WORK guard.stable+guard.hay*80; 16.40 FREE ~guard; 18.50 EAT; 19.40 FREE ~guard; 21 SLEEP"}],
	["armourer", "the armourer", 1, "", "lampman", "guard.barrack", "barrack", 0.5, {
		"*": "6 EAT; 7 WORK guard.arms; 11.50 EAT; 12.50 WORK guard.arms; 17 FREE ~guard; 18.50 EAT; 19.40 FREE ~guard; 21.20 SLEEP", "6": "7 EAT; 8 FREE guard.bench+forest.walk; 12 EAT; 13 FREE forest.lie+guard.bench; 18.50 EAT; 19.40 FREE ~guard; 21.20 SLEEP"}],

	# ------------------------------------------------ the household
	["valide", "the Valide, his mother", 1, "f", "valide", "harem.night", "harem", 0.0, {
		"*": "8 EAT @harem.valide; 9 REST harem.valide.seat; 11.20 FREE harem.winter.chairs; 12.40 EAT @harem.valide; 13.40 REST harem.valide.seat; 16.20 FREE harem.court; 18.40 EAT @harem.valide; 19.40 REST harem.valide.seat; 21.30 SLEEP",
		"2": "8 EAT @harem.valide; 9 REST harem.valide.seat; 12.20 EAT @harem.valide; 18.10 REST harem.valide.seat; 19.10 EAT @harem.valide; 20 FREE harem.night.beans; 21.50 SLEEP",
		"5": "8 EAT @harem.valide; 9 REST harem.valide.seat; 12.40 EAT @harem.valide; 13.40 REST; 24.20 SLEEP"}],
	["maid.night", "the Valide's own maid", 1, "f", "maid.val", "harem.night", "harem", 0.2, {
		"*": "6 EAT; 6.50 WORK harem.night+harem.valide*60; 12 EAT; 13 WORK harem.valide; 16.30 FREE harem.court; 18 EAT; 18.50 WORK harem.valide; 21.40 SLEEP", "5": "6 EAT; 6.50 WORK harem.night+harem.valide*60; 12 EAT; 13 WORK harem.valide; 24.20 SLEEP"}],
	["consort.first", "the first consort", 1, "f", "consort", "harem.first", "harem", 0.0, {
		"*": "8.10 EAT; 9.10 FREE harem.first+harem.court.dice+harem.winter; 12.40 EAT; 13.40 FREE harem.court+harem.court.dice+harem.first; 16 FREE harem.court.dice+harem.winter+night.nooks; 18.40 EAT; 19.40 FREE harem.first; 21.50 SLEEP",
		"5": "8.10 EAT; 9.10 FREE harem.first+harem.winter; 12.40 EAT; 13.40 REST; 24.20 SLEEP"}],
	["consort.second", "the second consort", 1, "f", "consort", "harem.second", "harem", 0.0, {
		"*": "8.10 EAT; 9.10 FREE harem.second+harem.winter+harem.vision; 12.40 EAT; 13.40 FREE harem.winter.chairs; 15.10 FREE harem.second; 15.50 FREE harem.school.music+harem.court.dice+night.swing; 18.40 EAT; 19.40 FREE harem.second; 21.50 SLEEP",
		"5": "8.10 EAT; 9.10 FREE harem.second+harem.winter; 12.40 EAT; 13.40 REST; 24.20 SLEEP"}],
	["prince", "one of the three princes", 3, "m", "prince", "harem.princes", "harem", 0.1, {
		"*": "7 EAT; 8 WORK harem.princes.desks; 11.30 FREE harem.princes+harem.vision; 12.40 EAT; 13.30 WORK harem.princes.drill; 15.20 FREE night.nooks+night.walk+harem.court; 18 EAT; 19 FREE harem.princes; 20.40 SLEEP",
		"5": "7 EAT; 8 WORK harem.princes.desks; 11.30 FREE harem.princes; 12.40 EAT; 13.40 REST; 23.50 SLEEP",
		"6": "8 EAT; 9 FREE harem.princes+harem.winter; 13.50 EAT; 14.50 FREE night.nooks+night.walk+harem.princes; 18 EAT; 19 FREE harem.princes; 20.40 SLEEP"}],
	["lodge", "a chamberlain of the lodge", 2, "f", "lady", "harem.lodge", "harem", 0.2, {
		"*": "5.50 EAT; 6.40 WORK harem.lodge.desk; 11.50 EAT; 12.50 WORK harem.lodge+harem.golden*60; 17 FREE harem.court; 18.10 EAT; 19 WORK harem.lodge.desk; 22.10 SLEEP",
		"5": "5.50 EAT; 6.40 WORK harem.lodge.desk; 11.50 EAT; 12.50 WORK harem.lodge; 24.20 SLEEP"}],
	["maid.lodge", "a maid of the household", 2, "f", "maid.val", "harem.lodge", "harem", 0.4, {
		"*": "5.30 EAT; 6.20 WORK harem.first+harem.second+harem.valide*50; 11.40 EAT; 12.40 WORK harem.lodge+harem.night+harem.princes*50; 13.45 WORK harem.court.beds; 15.05 WORK harem.lodge+harem.night*50; 17 FREE harem.court+harem.winter; 18.10 EAT; 19 WORK harem.lodge; 21.30 SLEEP"}],
	["mistress", "the mistress of music", 1, "f", "musician", "harem.school", "harem", 0.2, {
		"*": "7 EAT; 8.10 WORK harem.school.mistress; 12.10 EAT; 13.10 WORK harem.school.mistress; 16.50 FREE harem.court+harem.winter; 18.20 EAT; 19.10 FREE harem.school.music; 21.20 SLEEP", "5": "7 EAT; 8.10 WORK harem.school.mistress; 12.10 EAT; 13.10 REST; 24.20 SLEEP",
		"6": "8.30 EAT; 9.30 FREE harem.winter; 13.50 EAT; 14.50 FREE night.nooks+harem.court; 18.20 EAT; 19.10 FREE harem.school.music; 21.20 SLEEP"}],
	["damsel", "of the damsels' school", 9, "f", "musician", "harem.school", "harem", 0.2, {
		"*": "7 EAT; 8.10 WORK harem.school.music+harem.school.dance*70; 12.10 EAT; 13.10 WORK harem.school.music+harem.school.dance+harem.court.walk+harem.court*70; 16.10 FREE ~harem; 18.20 EAT; 19.10 FREE ~harem; 21.20 SLEEP",
		"5": "7 EAT; 8.10 WORK harem.school.music+harem.school.dance*70; 12.10 EAT; 13.10 REST; 24.30 SLEEP",
		"6": "8.30 EAT; 9.30 FREE ~harem; 13.50 EAT; 14.50 FREE night.nooks+night.benches+night.walk+harem.winter+harem.court; 18.20 EAT; 19.10 FREE ~harem; 21.20 SLEEP"}],

	# ------------------------------------------------ the kitchens, the hall, the lamps, the rooms: the men's loft
	["headcook", "the head cook", 1, "", "cook", "under.men", "kitchen", 0.5, {
		"*": "5.10 WORK kitchen.fires; 8.30 EAT; 9.10 WORK kitchen.table+kitchen.sweet+kitchen.small*50; 13.20 EAT; 14 REST under.men.stove; 16.20 WORK kitchen.fires+kitchen.table*70; 20 EAT; 21.20 SLEEP"}],
	["cook.early", "a cook, of the early fires", 3, "", "cook", "under.men", "kitchen", 0.6, {
		"*": "5 WORK kitchen.fires; 8.20 EAT; 9 WORK kitchen.fires+kitchen.table*60; 13 EAT; 14.10 FREE ~men; 18.20 EAT hall; 19.10 FREE ~men; 20.20 SLEEP"}],
	["cook.late", "a cook, of the evening fires", 2, "", "cook", "under.men", "kitchen", 0.6, {
		"*": "7.40 EAT hall; 9 WORK kitchen.table+kitchen.fires*50; 13.10 EAT; 13.50 WORK kitchen.oven+kitchen.fires*60+kitchen.small*80; 16.40 WORK kitchen.fires; 20.10 EAT; 21.40 SLEEP"}],
	["scullion.m", "a scullion", 3, "m", "scullion", "under.men", "kitchen", 0.7, {
		"*": "5.20 WORK kitchen.oven+kitchen.pans*60; 8.40 EAT; 9.20 WORK kitchen.spit*95+kitchen.wash+kitchen.small*90; 13.10 EAT; 13.50 WORK kitchen.wash; 15.30 FREE ~men; 17.20 WORK kitchen.spit*95+kitchen.pans+kitchen.wash*80; 20.40 EAT; 21.50 SLEEP"}],
	["traybearer", "a bearer of trays", 6, "", "bearer", "under.men", "hall", 0.8, {
		"*": "5.50 WORK kitchen.trays; 8.50 EAT; 9.50 FREE under.men.wash+under.hall.stand; 10.50 WORK kitchen.trays; 13.50 EAT; 14.40 FREE ~men; 16.50 WORK kitchen.trays; 20 EAT; 21.20 SLEEP",
		"3": "5.50 WORK kitchen.trays; 8.50 EAT; 9.50 FREE under.men.wash+under.hall.stand; 10.50 WORK kitchen.trays; 13.50 EAT; 14.40 FREE ~men; 16.10 WORK feast.line+feast.hoist*30+kitchen.trays*50; 20 EAT; 21.20 SLEEP"}],
	["storekeeper", "the keeper of the larders", 1, "", "clerk", "under.men", "kitchen", 0.3, {
		"*": "5.50 EAT hall; 6.40 WORK kitchen.store; 11.30 EAT; 12.10 WORK kitchen.store; 17 FREE ~men; 18.30 EAT hall; 19.20 FREE ~men; 21 SLEEP"}],
	["taster", "who eats first", 1, "m", "clerk", "town", "town", 0.1, {
		"*": "5.40 EAT; 7 WORK kitchen.taste; 13.40 EAT kitchen; 14.20 WORK kitchen.taste; 19.50 HOME; 21.20 EAT; 22 SLEEP"}],
	["lampman", "a keeper of the thousand lamps", 2, "", "lampman", "under.men", "hall", 0.4, {
		"*": "7.10 EAT; 8.30 WORK under.lamps.bench; 12.10 EAT; 13.20 WORK under.lamps.tiers+under.lamps.oil+under.lamps.book*50; 16.50 WORK spine.walls+decree.walk+waiting.corridor+talar.wait*25; 19.40 EAT; 20.40 FREE ~men; 21.40 SLEEP"}],
	["lampman.night", "who goes round with the lamp at night", 1, "", "lampman", "under.men", "hall", 0.4, {
		"*": "6.40 EAT; 7.30 SLEEP; 15.20 FREE ~men; 17.40 EAT; 19 WORK under.lamps.oil; 20.30 WORK spine.walls+feast.balcony+talar.wait+waiting.corridor+decree.walk*40; 25 PACK under.lamps.book; 25.40 WORK way.lamps+spine.walls+waiting.corridor*50"}],
	["winder", "a winder of the great wheel", 2, "", "bearer", "under.men", "hall", 0.9, {
		"*": "5.50 EAT; 6.50 WORK under.winch.wheel; 8.10 WORK under.winch.wait+under.winch.shoulder*60; 12 EAT; 13 WORK under.winch.wait+under.winch.shoulder*60; 18.55 EAT; 19.40 FREE under.hall.stand; 21 SLEEP",
		"2": "5.50 EAT; 6.50 WORK under.winch.wheel; 8.10 WORK under.winch.wait+under.winch.shoulder*60; 12 EAT; 13 WORK under.winch.wait+under.winch.shoulder*60; 18.55 EAT; 19.40 FREE under.hall.stand; 21.50 WORK under.winch.wait; 23.20 SLEEP",
		"3": "5.50 EAT; 6.50 WORK under.winch.wheel; 8.10 WORK under.winch.wait+under.winch.shoulder*60; 12 EAT; 13 WORK under.winch.wait+under.winch.shoulder*60; 18.55 EAT; 19.40 FREE under.hall.stand; 21 WORK under.winch.wait; 22.10 SLEEP",
		"5": "5.50 EAT; 6.50 WORK under.winch.wheel; 8.10 WORK under.winch.wait+under.winch.shoulder*60; 12 EAT; 13 WORK under.winch.wait+under.winch.shoulder*60; 18.55 EAT; 19.40 FREE ~men; 24.20 WORK under.winch.wait; 26 SLEEP",
		"6": "7.40 EAT; 8.20 WORK under.winch.wait+under.winch.shoulder*60; 12 EAT; 13 WORK under.winch.wait+under.winch.shoulder*60; 18.55 EAT; 19.40 FREE under.hall.stand; 21 SLEEP"}],
	["sweeper.m", "a sweeper of the courts", 1, "m", "scullion", "under.men", "hall", 0.5, {
		"*": "5.30 EAT; 6.50 WORK talar.sweep+court.sweep*80; 12 PACK court.trees; 12.40 WORK court.sweep+gate.sweep*90; 16 FREE court.trees+court.arcade.w; 18.30 EAT; 19.20 FREE ~men; 21 SLEEP"}],
	["domeman", "one of the Dome's own", 3, "", "domeman", "under.men", "hall", 0.4, {
		"*": "6 EAT; 8.10 WORK dome.mop+dome.by+dome.door*70; 12.20 EAT dome@dome.servery; 13 WORK dome.servery+dome.mop*70; 15.40 FREE night.walk+night.nooks; 18.40 EAT; 19.30 FREE ~men; 21 SLEEP",
		"6": "9.30 EAT; 10.20 FREE ~men; 13 EAT; 13.50 FREE ~out; 18.30 EAT; 19.20 FREE ~men; 21 SLEEP",
		"5": "8 EAT; 9 FREE ~men; 12 EAT; 14.20 WORK dome.mop+dome.servery*60; 17.50 EAT dome@dome.servery; 18.30 WORK dome.hall; 26 SLEEP"}],
	["waterhand", "of the Keeper's people", 2, "", "waterman", "under.men", "hall", 0.5, {
		"*": "5.50 EAT; 7 WORK tower.organ; 11.10 PACK upper.walk; 12 WORK upper.work+chasm.valve*90; 16.40 FREE ~men; 18.30 EAT; 19.20 FREE ~men; 21 SLEEP"}],
	["iceward", "the warden of the Caves of Ice", 1, "", "iceward", "under.men", "hall", 0.4, {
		"*": "6 EAT; 8.10 WORK ice.pits; 12.10 EAT dome@dome.servery; 13 WORK ice.look+ice.pits*60; 15.50 FREE night.walk+night.nooks; 18.30 EAT; 19.20 FREE ~men; 21 SLEEP",
		"6": "7 EAT; 8 FREE ~men; 12 EAT; 13 FREE upper.walk+under.men.stove; 18.30 EAT; 19.20 FREE ~men; 21 SLEEP"}],
	["headgardener", "the head gardener", 1, "", "gardener", "under.men", "hall", 0.4, {
		"*": "5.20 EAT; 6.30 WORK upper.work; 9.30 WORK upper.walk; 11.50 EAT; 13 WORK upper.work; 16 FREE upper.walk; 18.30 EAT; 19.20 FREE ~men; 21 SLEEP",
		"0": "5.20 EAT; 7 WORK night.work; 12 PACK night.nooks; 12.50 WORK night.work; 18.30 EAT; 19.20 FREE ~men; 21 SLEEP", "2": "5.20 EAT; 6.30 WORK rills.scour; 12 PACK rills.benches; 12.50 WORK rills.work; 18.30 EAT; 19.20 FREE ~men; 21 SLEEP",
		"3": "5.20 EAT; 7 WORK bowl.work+bowl.book*110; 12 PACK bowl.benches; 12.50 WORK bowl.work+bowl.book*110; 18.30 EAT; 19.20 FREE ~men; 21 SLEEP", "6": "7 EAT; 9.10 FREE night.walk+rills.walk; 13 PACK night.nooks; 13.40 FREE rills.walk; 18.30 EAT; 19.20 FREE ~men; 21 SLEEP"}],
	["gardener.upper", "a gardener of the Upper Garden", 1, "", "gardener", "under.men", "hall", 0.6, {
		"*": "5.20 EAT; 6.20 WORK upper.work; 11.50 EAT; 13 WORK upper.work+upper.sweep*80; 16.20 FREE ~men; 18.30 EAT; 19.20 FREE ~men; 20.50 SLEEP", "6": "7 EAT; 8 FREE upper.walk+under.men.game; 12 EAT; 13 FREE ~men; 18.30 EAT; 19.20 FREE ~men; 21 SLEEP"}],
	["usher.hour", "the keeper of the hours", 1, "", "usher", "under.men", "hall", 0.1, {
		"*": "4.40 EAT; 5.50 WORK decree.gong; 9 WORK waiting.ushers; 11.40 WORK talar.gong; 12.40 EAT ushers; 13.30 WORK waiting.ushers; 17.30 WORK talar.gong; 18.50 EAT; 19.40 FREE ~men; 20.40 SLEEP"}],
	["usher.m", "an usher of the waiting rooms", 3, "", "usher", "under.men", "hall", 0.1, {
		"*": "6 EAT; 7.30 WORK waiting.ushers+waiting.corridor*80; 12.10 EAT ushers; 13 WORK waiting.ushers+talar.wait*70; 17.20 FREE spine.talk+under.hall.stand; 18.40 EAT; 19.30 FREE ~men; 21.10 SLEEP",
		"5": "6 EAT; 7.30 WORK waiting.ushers; 12.10 EAT ushers; 13 WORK waiting.ushers; 16.30 EAT ushers; 26 SLEEP", "6": "9 EAT; 10.10 WORK waiting.ushers; 12.40 EAT ushers; 13 FREE ~out; 18.40 EAT; 19.30 FREE ~men; 21.10 SLEEP"}],
	["usher.night", "who sits up with the Felt Room's fire", 1, "", "usher", "under.men", "hall", 0.0, {
		"*": "6.40 EAT; 7.30 SLEEP; 15.40 FREE ~men; 18.50 EAT; 20 WORK waiting.felt; 25 PACK waiting.felt; 25.40 WORK waiting.felt"}],

	# ------------------------------------------------ the women's loft (breakfast is last night's bread, eaten there)
	["housekeeper", "the housekeeper", 1, "f", "maid", "under.women", "hall", 0.2, {
		"*": "5.30 PACK; 6.20 WORK under.linen.keeper; 11.40 EAT; 13 WORK spine.mend+under.linen.keeper*90; 17.10 EAT; 18.40 FREE ~women; 21 SLEEP"}],
	["linen", "a maid of the linen", 5, "f", "maid", "under.women", "hall", 0.5, {
		"*": "5.30 PACK; 6.20 WORK under.linen.fold+under.linen.press+waiting.stair+under.linen.lines*60; 11.30 EAT; 13 WORK under.linen.fold+waiting.stair+under.linen.walls+under.linen.press*60; 16.40 EAT; 18.20 FREE ~women; 20.50 SLEEP",
		"6": "6.30 PACK; 7.40 FREE ~women; 11.30 EAT; 13 FREE ~out; 17 EAT; 18.40 FREE ~women; 20.50 SLEEP"}],
	["seamstress", "a seamstress", 3, "f", "maid", "under.women", "hall", 0.2, {
		"*": "6.30 PACK; 7.20 WORK under.women.sewing; 11.50 EAT; 13.10 WORK under.women.sewing; 17 EAT; 18.20 FREE ~women; 21 SLEEP", "6": "7 PACK; 8 FREE ~women; 11.50 EAT; 13 FREE ~out; 17 EAT; 18.40 FREE ~women; 21 SLEEP"}],
	["maid.wait", "a maid of the waiting rooms", 4, "f", "maid.grey", "under.women", "hall", 0.4, {
		"*": "5.20 PACK; 6.20 WORK waiting.tree; 6.50 WORK waiting.silver; 9 WORK waiting.silver+decree.dust*80; 11.40 EAT; 12.50 WORK waiting.silver+spine.mend*70; 16 WORK waiting.silver; 18 EAT ushers; 18.50 FREE ~women; 20.50 SLEEP",
		"0": "5 PACK; 5.50 WORK decree.dust; 9.20 WORK spine.mend+waiting.silver*60; 11.40 EAT; 12.50 WORK waiting.silver+spine.mend*70; 16 WORK waiting.silver; 18 EAT ushers; 18.50 FREE ~women; 20.50 SLEEP",
		"5": "5.20 PACK; 6.20 WORK waiting.tree; 6.50 WORK waiting.silver; 9 WORK waiting.silver+decree.dust*80; 11.40 EAT; 12.50 WORK waiting.silver+spine.mend*70; 16 WORK waiting.silver; 17.40 EAT; 18.40 FREE ~women; 20.50 SLEEP",
		"6": "7 PACK; 8 FREE ~women; 11.40 EAT; 13 FREE ~out; 16.20 WORK waiting.silver; 18 EAT ushers; 18.50 FREE ~women; 20.50 SLEEP"}],
	["maid.wheel", "a maid of the eight rooms", 4, "f", "maid", "under.women", "hall", 0.4, {
		"*": "5.20 PACK; 6.40 WORK wheel.robes+wheel.hub.wipe+wheel.gold+wheel.maps+wheel.opal*50; 11.30 EAT; 12.40 WORK wheel.tea.make+wheel.robes+cups.given*50; 16 FREE cups.court+spine.talk; 17.20 EAT; 18.50 FREE ~women; 20.50 SLEEP",
		"6": "7 PACK; 8 FREE ~women; 11.40 EAT; 13 FREE ~out; 17.20 EAT; 18.50 FREE ~women; 20.50 SLEEP"}],
	["server", "who serves at the tables", 4, "f", "maid", "under.women", "hall", 0.5, {
		"*": "6 PACK; 7.20 WORK feast.servery+feast.rub*70; 11 EAT; 12 WORK feast.servery+spine.mend+feast.rub*70; 15.40 FREE spine.talk+cups.court; 17.10 EAT; 18.40 FREE ~women; 21 SLEEP",
		"3": "6 PACK; 8.20 WORK feast.servery; 12 EAT; 13 WORK feast.servery; 15.20 EAT; 16.10 WORK feast.servery+feast.line*50; 22.20 SLEEP", "5": "7 PACK; 8 FREE ~women; 11.20 EAT; 14.20 WORK dome.servery; 17.40 EAT dome@dome.servery; 26 SLEEP",
		"6": "9.30 PACK; 10.10 FREE ~women; 12.20 EAT; 13 FREE ~out; 17.10 EAT; 18.40 FREE ~women; 21 SLEEP"}],
	["cook.f", "a cook", 3, "f", "cook", "under.women", "kitchen", 0.6, {
		"*": "5.40 WORK kitchen.small+kitchen.table*90; 9 EAT; 9.40 WORK kitchen.small+kitchen.table*70; 13.10 EAT; 14 FREE kitchen.stand+spine.talk; 15.40 WORK kitchen.small; 17.40 EAT; 19 FREE ~women; 20.40 SLEEP"}],
	["confectioner", "the confectioner's people", 2, "", "cook", "under.women", "kitchen", 0.3, {
		"*": "6.20 PACK; 7.40 WORK kitchen.sweet; 12.20 EAT; 13 WORK kitchen.sweet; 16.10 FREE kitchen.stand+spine.talk; 17.30 EAT; 18.50 FREE ~women; 21 SLEEP",
		"5": "6.20 PACK; 7.40 WORK kitchen.sweet; 12.20 EAT; 13 WORK kitchen.sweet; 15 EAT; 26 SLEEP"}],
	["scullion.f", "a scullion", 3, "f", "scullion", "under.women", "kitchen", 0.7, {
		"*": "6 PACK; 7.20 WORK kitchen.wash; 11 EAT; 11.40 WORK kitchen.wash+kitchen.small*90; 16 FREE kitchen.stand+under.hall.stand; 17 EAT; 18.40 FREE ~women; 20.50 SLEEP"}],
	["sweeper.f", "a sweeper of the courts", 1, "f", "scullion", "under.women", "hall", 0.5, {
		"*": "5 PACK; 6.30 WORK talar.sweep+court.sweep*80; 12 PACK court.trees; 12.40 WORK court.sweep+gate.sweep*90; 15.40 FREE court.trees+court.arcade.w; 17.50 EAT; 18.50 FREE ~women; 20.50 SLEEP"}],
	["gardener.court", "a gardener of the Court of the Thousand", 1, "f", "gardener", "under.women", "hall", 0.6, {
		"*": "5 PACK; 6.30 WORK court.garden; 11.50 PACK court.trees; 12.40 WORK court.garden+gate.garden*90; 15.40 FREE court.trees; 17.50 EAT; 18.50 FREE ~women; 20.50 SLEEP", "6": "7 PACK; 8 FREE ~women; 12 EAT; 13 FREE ~out; 18 EAT; 19 FREE ~women; 21 SLEEP"}],
	["gardener.rills", "a gardener of the Rills", 2, "f", "gardener", "under.women", "hall", 0.6, {
		"*": "5.20 PACK; 6.40 WORK rills.work; 11.40 PACK rills.benches; 12.20 WORK rills.work; 15.20 FREE rills.benches+rills.walk; 17.10 EAT; 18.40 FREE ~women; 20.40 SLEEP", "2": "5.20 PACK; 6.40 WORK rills.scour; 11.40 PACK rills.benches; 12.20 WORK rills.scour; 15.20 FREE rills.benches; 17.10 EAT; 18.40 FREE ~women; 20.40 SLEEP",
		"6": "7 PACK; 8 FREE ~women; 11.50 EAT; 13 FREE ~out; 17.10 EAT; 18.40 FREE ~women; 20.40 SLEEP"}],
	["gardener.night", "a gardener of the Night Garden", 2, "f", "gardener", "under.women", "hall", 0.6, {
		"*": "5.20 PACK; 6.50 WORK night.work; 11.40 PACK night.nooks; 12.20 WORK night.work; 15.10 FREE night.nooks+night.walk; 17.20 EAT; 18.50 FREE ~women; 20.40 SLEEP", "6": "7 PACK; 8 FREE ~women; 11.50 EAT; 13 FREE ~out; 17.10 EAT; 18.40 FREE ~women; 20.40 SLEEP"}],
	["gardener.forest", "of the Enfolded, who never leave the walls", 1, "f", "gardener", "under.women", "hall", 0.5, {
		"*": "5.20 PACK; 7 WORK forest.work; 11.50 PACK forest.lie; 12.30 WORK forest.work; 15 FREE forest.walk+rills.walk; 17.20 EAT; 18.50 FREE ~women; 20.40 SLEEP"}],
	["usher.f", "an usher of the waiting rooms", 2, "f", "usher", "under.women", "hall", 0.1, {
		"*": "6 PACK; 7.10 WORK waiting.corridor+waiting.ushers*80; 11.30 EAT ushers; 12.20 WORK waiting.ushers+waiting.loggia*80; 16 FREE rills.benches+rills.walk; 18.10 EAT ushers; 19 FREE ~women; 21 SLEEP",
		"5": "6 PACK; 7.10 WORK waiting.corridor; 11.30 EAT ushers; 12.20 WORK waiting.ushers; 16 EAT ushers; 26 SLEEP", "6": "7 PACK; 8 FREE ~women; 11.30 EAT ushers; 12.20 WORK waiting.ushers; 16 FREE rills.benches+rills.walk; 18.10 EAT ushers; 19 FREE ~women; 21 SLEEP"}],

	# ------------------------------------------------ the married servants, in their twelve houses in the yard: two and two in the order they stand here,
	# the boy of the gate with a laundress, the one with the lamp with the Vizier's gardener
	["furnace.day", "a furnace man of the bath", 1, "", "stable", "yard.families", "house", 0.8, {
		"*": "4.30 EAT; 5.30 WORK bath.fire; 11.50 PACK bath.fire.bench; 12.30 WORK bath.fire+bath.fire.wood*80; 16.40 EAT; 17.40 FREE ~yard; 19.40 EAT; 20.40 SLEEP"}],
	["laundress", "a laundress", 4, "f", "laundress", "yard.families", "house", 0.7, {
		"*": "5.30 EAT; 6.40 WORK yard.laundry.tubs+yard.laundry.table+yard.laundry.coppers*70; 12 EAT; 13 WORK yard.laundry.tubs+yard.laundry.blue+yard.laundry.mangle*70; 16.40 FREE ~yard; 18.20 EAT; 19.10 FREE ~yard; 20.50 SLEEP",
		"6": "7 EAT; 8 FREE ~yard; 12 EAT; 13 FREE yard.bench+street.benches+bowl.benches; 18.20 EAT; 19.10 FREE ~yard; 20.50 SLEEP"}],
	["child.gate", "who minds the basket at the gate", 1, "", "child", "yard.families", "house", 0.1, {
		"*": "6.30 EAT; 7.40 FREE yard.boards.front+yard.meadow+yard.sweep; 10.40 WORK yard.gate.boy; 12.40 EAT; 13.40 FREE yard.meadow+yard.bench+yard.trough; 18.20 EAT; 19.10 FREE ~yard; 20 SLEEP"}],
	["furnace.night", "the furnace man, by night", 1, "", "stable", "yard.families", "house", 0.8, {
		"*": "6 EAT; 6.50 SLEEP; 14.10 FREE ~yard; 15.10 EAT; 16.20 WORK bath.fire; 22.30 PACK bath.fire.bench; 23.10 WORK bath.fire"}],
	["bathman", "an attendant of the bath", 2, "", "bather", "yard.families", "house", 0.4, {
		"*": "6 EAT; 7.10 WORK bath.dress.stand+bath.navel.wash+bath.rest.server*80; 12 PACK bath.fire.bench; 12.40 WORK bath.cold+bath.dress.stand+bath.navel.wash*70; 17 FREE ~yard; 18.20 EAT; 19.10 FREE ~yard; 21 SLEEP"}],
	["glazier", "the glazier", 1, "", "stable", "yard.families", "house", 0.5, {
		"*": "6 EAT; 7 WORK yard.shops.glass; 12 EAT; 13 WORK yard.shops.glass; 17 FREE ~yard; 18.20 EAT; 19.10 FREE ~yard; 21 SLEEP", "6": "7.30 EAT; 8.30 FREE ~yard; 12 EAT; 13 FREE bowl.benches+yard.bench; 18.20 EAT; 19.10 FREE ~yard; 21 SLEEP"}],
	["smith", "the smith", 1, "", "stable", "yard.families", "house", 0.8, {
		"*": "6 EAT; 7 WORK yard.shops.smith; 12 EAT; 13 WORK yard.shops.smith; 17 FREE ~yard; 18.20 EAT; 19.10 FREE ~yard; 21 SLEEP", "6": "7.30 EAT; 8.30 FREE ~yard; 12 EAT; 13 FREE bowl.benches+yard.bench; 18.20 EAT; 19.10 FREE ~yard; 21 SLEEP"}],
	["fuelman", "of the fuel court", 2, "", "stable", "yard.families", "house", 0.9, {
		"*": "5.20 EAT; 6.10 WORK yard.fuel.wood+yard.fuel.kettle*80; 11.50 EAT; 12.50 WORK yard.fuel.wood; 16 FREE ~yard; 18.20 EAT; 19.10 FREE ~yard; 20.50 SLEEP",
		"5": "6.20 EAT; 7.20 WORK yard.fuel.wood+yard.fuel.kettle*80; 11.50 EAT; 12.50 REST; 17.30 EAT; 18.40 WORK yard.fuel.wood; 24.40 SLEEP", "6": "8.30 EAT; 9.30 FREE ~yard; 12.30 EAT; 13.30 FREE ~yard; 18.20 EAT; 19.10 FREE ~yard; 20.50 SLEEP"}],
	["cooper", "the cooper", 1, "", "stable", "yard.families", "house", 0.6, {
		"*": "6 EAT; 7 WORK yard.shops.cooper; 12 EAT; 13 WORK yard.shops.cooper; 17 FREE ~yard; 18.20 EAT; 19.10 FREE ~yard; 21 SLEEP", "6": "7.30 EAT; 8.30 FREE ~yard; 12 EAT; 13 FREE bowl.benches+yard.bench; 18.20 EAT; 19.10 FREE ~yard; 21 SLEEP"}],
	["wheelwright", "the wheelwright", 1, "", "stable", "yard.families", "house", 0.6, {
		"*": "6 EAT; 7 WORK yard.shops.wheel; 12 EAT; 13 WORK yard.shops.wheel; 17 FREE ~yard; 18.20 EAT; 19.10 FREE ~yard; 21 SLEEP", "6": "7.30 EAT; 8.30 FREE ~yard; 12 EAT; 13 FREE bowl.benches+yard.bench; 18.20 EAT; 19.10 FREE ~yard; 21 SLEEP"}],
	["dyer", "the dyer", 1, "", "laundress", "yard.families", "house", 0.6, {
		"*": "6 EAT; 7 WORK yard.dye; 12 EAT; 13 WORK yard.dye+yard.dye.curtain*80; 17 FREE ~yard; 18.20 EAT; 19.10 FREE ~yard; 21 SLEEP", "6": "7.30 EAT; 8.30 FREE ~yard; 12 EAT; 13 FREE bowl.benches+yard.bench; 18.20 EAT; 19.10 FREE ~yard; 21 SLEEP"}],
	["porter", "of the granary and the carts", 2, "", "stable", "yard.families", "house", 0.9, {
		"*": "5 EAT; 5.50 WORK yard.granary; 11.30 EAT; 12.20 WORK yard.granary; 16 FREE ~yard; 18.20 EAT; 19.10 FREE ~yard; 20.40 SLEEP", "6": "7 EAT; 8 FREE ~yard; 12 EAT; 13 FREE ~yard; 18.20 EAT; 19.10 FREE ~yard; 20.40 SLEEP"}],
	["gatekeeper", "a keeper of the Gate of Loads", 2, "", "guard", "yard.families", "house", 0.2, {
		"*": "4.50 EAT; 5.40 WORK yard.gate; 11.40 EAT; 12.30 WORK yard.gate; 17.30 FREE ~yard; 18.30 EAT; 19.20 FREE ~yard; 20.40 SLEEP"}],
	["gardener.kitchen", "of the kitchen garden", 2, "", "gardener", "yard.families", "house", 0.6, {
		"*": "5.20 EAT; 6.50 WORK street.orchard.work+street.week+street.tower*80; 11.40 PACK street.orchard; 12.20 WORK street.orchard.work; 14.55 WORK street.week; 15.40 FREE street.orchard+street.benches; 18.20 EAT; 19.10 FREE ~yard; 20.40 SLEEP", "6": "7 EAT; 8 FREE ~yard; 12 EAT; 13 FREE ~yard; 18.20 EAT; 19.10 FREE ~yard; 20.40 SLEEP"}],
	["gardener.vizier", "the Grand Vizier's gardener", 1, "", "gardener", "yard.families", "house", 0.5, {
		"*": "5.30 EAT; 7 WORK shells.garden.work; 11.50 PACK shells.garden.house; 12.40 WORK shells.garden.work; 16 FREE street.smoke+yard.bench; 18.20 EAT; 19.10 FREE ~yard; 20.50 SLEEP", "6": "7 EAT; 8 FREE ~yard; 12 EAT; 13 FREE ~yard; 18.20 EAT; 19.10 FREE ~yard; 20.40 SLEEP"}],
	["child.lamp", "who carries the lamp in the orchard", 1, "", "child", "yard.families", "house", 0.1, {
		"*": "7.30 EAT; 8.30 FREE yard.meadow+yard.boards.front+yard.sweep; 12.20 EAT; 13.20 FREE street.orchard.work; 15.05 FREE street.orchard+bowl.walk; 16.50 EAT; 18.30 WORK street.orchard.work; 20.30 PACK yard.bench; 21 SLEEP"}],

	# ------------------------------------------------ the temple
	["abbot", "the abbot", 1, "", "abbot", "temple.cells", "temple", 0.0, {
		"*": "4.50 WORK temple.abbot; 7 EAT; 8 REST temple.cells; 10 WORK temple.altar; 12.10 EAT; 13.10 REST; 15 WORK temple.kora+temple.door*60; 17.40 WORK temple.abbot; 19 EAT; 20.40 SLEEP"}],
	["monk", "a monk of the Orders", 6, "", "monk", "temple.cells", "temple", 0.2, {
		"*": "4.50 WORK temple.choir; 7 EAT; 7.50 WORK temple.mill+temple.kora+temple.altar*80; 12.10 EAT; 13.10 FREE forest.walk+temple.cells; 15 WORK temple.kora+temple.mill+forest.work*60; 17.40 WORK temple.choir; 19 EAT; 20.40 SLEEP"}],
	["astronomer", "the astronomer", 1, "", "astronomer", "temple.cells", "temple", 0.0, {
		"*": "12.10 EAT; 13.10 REST temple.cells; 14 FREE wheel.maps.look; 15.50 FREE wheel.tea; 17 FREE forest.walk+rills.walk; 18.50 EAT; 20 WORK forest.walk; 24 PACK temple.cells; 24.40 WORK forest.lie; 27.40 SLEEP",
		"5": "12.10 EAT; 13.10 REST temple.cells; 26 SLEEP"}],

	# ------------------------------------------------ the Envoys' house
	["envoy.iron", "of the Iron Republic's embassy", 2, "", "envoy.iron", "envoys.iron", "envoys", 0.0, {
		"*": "7 EAT; 8.10 WORK envoys.iron; 10.30 FREE waiting.felt+rills.walk; 12.30 EAT; 13.40 FREE rills.benches+envoys.porch+night.walk; 17 REST envoys.iron; 18.40 EAT; 19.40 FREE envoys.hall+envoys.porch; 22 SLEEP", "5": "7.30 EAT; 8.40 WORK envoys.iron; 12.30 EAT; 13.40 REST; 25.20 SLEEP"}],
	["envoy.yuni", "of the Emir of Yuni's embassy", 2, "", "envoy.yuni", "envoys.school", "envoys", 0.0, {
		"*": "7.40 EAT; 8.40 FREE envoys.school+envoys.porch; 10.30 FREE waiting.glass+waiting.cabinet; 12.30 EAT; 13.40 FREE wheel.tea; 15.40 FREE rills.walk+envoys.school+rills.benches; 17 FREE envoys.porch; 18.40 EAT; 19.40 FREE envoys.hall+envoys.school; 22 SLEEP", "5": "7.30 EAT; 8.40 FREE envoys.school; 12.30 EAT; 13.40 REST; 25.20 SLEEP"}],
	["historian", "a monk of the Historians, from Longsong", 1, "", "historian", "envoys.monk", "envoys", 0.0, {
		"*": "5 WORK envoys.monk; 6.50 EAT; 8.20 FREE divan.readers; 10.40 FREE wheel.maps.look; 12.40 EAT; 14 FREE wheel.tea+temple.door+wheel.tea+forest.walk; 17 REST envoys.monk; 18.40 EAT; 19.40 REST envoys.monk; 21 SLEEP", "5": "5 WORK envoys.monk; 6.50 EAT; 8.20 FREE divan.readers; 12.40 EAT; 14 REST; 25.20 SLEEP"}],
	["guest.dalab", "from Dalab, who sleeps by day", 2, "", "dalab", "envoys.god", "envoys", 0.0, {
		"*": "6.40 EAT; 7.30 SLEEP; 15.30 FREE envoys.god+envoys.porch; 18.40 EAT; 19.40 FREE envoys.hall+rills.walk; 22 FREE night.walk+night.nooks+rills.walk; 25.30 FREE forest.lie+envoys.porch+rills.benches; 29 FREE envoys.porch", "5": "6.40 EAT; 7.30 SLEEP; 15.30 FREE envoys.porch; 16.50 EAT; 25.20 FREE envoys.porch+rills.benches; 29 FREE envoys.porch"}],
	["guest.voth", "from Voth, about a matter of spoons", 2, "", "voth", "envoys.voth", "envoys", 0.0, {
		"*": "7.20 EAT; 8.30 FREE envoys.voth; 10.20 FREE waiting.tile+waiting.cabinet; 12.30 EAT; 13.40 FREE envoys.voth; 14.50 FREE rills.benches+envoys.hall; 15.40 FREE night.walk+court.iwan.w; 18.40 EAT; 19.40 FREE envoys.voth+envoys.hall; 22 SLEEP", "5": "7.30 EAT; 8.40 FREE envoys.voth; 12.30 EAT; 13.40 REST; 25.20 SLEEP"}],
	["housefolk", "of the Envoys' house", 4, "", "maid.env", "envoys.back", "envoys", 0.4, {
		"*": "5.10 EAT; 5.50 WORK envoys.sand+envoys.pantry+envoys.pot*60; 11.30 EAT; 12.20 WORK envoys.horns+envoys.pantry+envoys.hall*60; 16 FREE envoys.porch+rills.benches; 18 EAT; 18.40 WORK envoys.horns+envoys.pantry; 20.40 SLEEP"}],

	# ------------------------------------------------ from the town, in at the gate in the morning and out at it before dark
	["counter", "of Counting Street", 4, "", "clerk", "town", "town", 0.1, {
		"*": "5.40 EAT; 7.30 WORK street.counters; 12 PACK street.benches; 12.40 WORK street.counters; 16.30 HOME; 18.30 EAT; 21 SLEEP", "6": "8 EAT; 12.30 EAT; 18.30 EAT; 21 SLEEP"}],
	["petitioner", "who has come with a petition", 7, "", "petitioner", "town", "town", 0.0, {
		"*": "6.30 EAT; 8.40 DUTY court.petitions; 10.20 DUTY court.petitions.wait; 12.20 PACK court.arcade.w; 13 DUTY court.petitions.wait+court.arcade.w*70; 16 HOME; 18 EAT; 20.50 SLEEP", "6": "8 EAT; 9.40 FREE court.trees+court.iwan.w+court.iwan.e; 13 PACK court.trees; 13.40 FREE court.trees+court.iwan.w; 16 HOME; 18 EAT; 21 SLEEP"}],
	["stonesitter", "who has a place-stone in the court", 3, "", "countrywoman", "town", "town", 0.0, {
		"*": "6 EAT; 8 DUTY court.trees; 12 PACK court.trees; 12.40 DUTY court.trees; 16.30 HOME; 18.20 EAT; 20.40 SLEEP"}],
	["merchant", "a merchant of the Golden Tears", 2, "", "merchant", "town", "town", 0.0, {
		"*": "7 EAT; 9.20 FREE waiting.loggia+waiting.tile+wheel.gold; 12.30 EAT ushers; 13.20 FREE wheel.opal+wheel.tea+wheel.gold+wheel.tea; 16 HOME; 18.30 EAT; 21.40 SLEEP", "4": "5 EAT; 18.30 EAT; 21 SLEEP", "5": "8 EAT; 10.20 FREE waiting.loggia+waiting.tile; 12.30 EAT ushers; 13.20 FREE wheel.opal+waiting.cabinet; 25.20 SLEEP",
		"6": "8 EAT; 12.30 EAT; 18.30 EAT; 21.40 SLEEP"}],
	["messenger", "a messenger of the gate", 1, "", "stable", "town", "town", 0.5, {
		"*": "5.40 EAT; 6.50 WORK gate.names.front; 9 WORK waiting.corridor+talar.book+court.clerks.stand*30; 12 EAT company; 13 WORK gate.names.front+mint.hall.payees+seals.hall*40; 16.40 HOME; 18.20 EAT; 21 SLEEP"}],
	# (the queue on the numbered stones, and whoever comes up to see the water jump: the great court is open to the town from morning to evening)
	["stander", "who is standing on a stone", 26, "", "petitioner", "town", "town", 0.0, {
		"*": "6 EAT; 8 DUTY court.stones; 12.10 PACK court.stones; 12.40 DUTY court.stones; 16.50 HOME; 18.40 EAT; 20.50 SLEEP",
		"6": "8 EAT; 10.10 FREE court.trees+court.arcade.e+court.iwan.w; 13 PACK court.trees+court.arcade.e+court.arcade.w; 13.40 FREE court.arcade.w+court.fountain; 15.40 HOME; 18 EAT; 21 SLEEP"}],
	["visitor", "from the town", 12, "", "towns", "town", "town", 0.0, {
		"*": "8 EAT; 9.40 FREE gate.wheel.w+court.fountain+court.stroll+court.iwan.w+court.iwan.e+gate.wheel.w; 12 PACK court.trees+court.arcade.e; 12.40 FREE court.stroll+talar.steps+gate.wheel.w+court.trees+gate.wheel.e+talar.steps+gate.wheel.e; 16.20 HOME; 18.30 EAT; 21.30 SLEEP"}],
	["child.town", "from the town", 3, "", "child", "town", "town", 0.0, {
		"*": "8 EAT; 9.40 FREE court.hop; 11.20 FREE court.fountain+court.stroll; 12 PACK court.trees+court.arcade.e; 12.40 FREE court.hop; 14.50 FREE court.fountain+court.stroll+court.trees; 16.20 HOME; 18.30 EAT; 20 SLEEP"}],
	# (they have been sent for, and wait their way from the room with the sundial to the one where the light goes over the wall: the waiting wing's own people, PLAN.md section 7)
	["caller", "who has been sent for", 11, "", "caller", "town", "town", 0.0, {
		"*": "7 EAT; 9.10 DUTY waiting.loggia+waiting.felt+waiting.tile*50; 12.10 PACK waiting.tile+waiting.felt; 12.50 DUTY waiting.tile+waiting.cabinet+waiting.glass*65; 16.10 HOME; 18.30 EAT; 21.20 SLEEP", "6": "8 EAT; 12.30 EAT; 18.30 EAT; 21.40 SLEEP"}],
	# (the Grand Vizier's own: they wait on seven pairs of benches, the longer the lower; and on the last of them, before the paper with his shadow on it, sits he)
	["sitter", "who is waiting for the Grand Vizier", 14, "", "petitioner", "town", "town", 0.0, {
		"*": "6.40 EAT; 8.30 DUTY vizier.divan; 12.10 PACK vizier.divan; 12.50 DUTY vizier.divan; 16.30 HOME; 18.40 EAT; 21 SLEEP", "6": "8 EAT; 12.30 EAT; 18.30 EAT; 21 SLEEP"}],
	# (the Library's: one writes, one mends, and four have come up to read)
	["copyist", "who copies in the Library", 1, "", "clerk", "town", "town", 0.0, {
		"*": "6.30 EAT; 8.30 WORK divan.copy; 12.10 PACK divan.bench; 12.50 WORK divan.copy; 16.30 HOME; 18.30 EAT; 21 SLEEP", "6": "8 EAT; 12.30 EAT; 18.30 EAT; 21 SLEEP"}],
	["binder", "who mends the Library's books", 1, "", "binder", "town", "town", 0.0, {
		"*": "6.10 EAT; 8.10 WORK divan.bind; 12.10 PACK divan.bench; 12.50 WORK wheel.maps.mend; 15.10 WORK divan.bind; 16.20 HOME; 18.20 EAT; 20.50 SLEEP", "6": "8 EAT; 12.30 EAT; 18.30 EAT; 21 SLEEP"}],
	["reader", "who has come up to read", 4, "", "caller", "town", "town", 0.0, {
		"*": "7 EAT; 8.50 FREE divan.readers; 12.10 PACK court.trees+divan.bench; 13 FREE divan.readers; 14.20 FREE wheel.tea+divan.readers; 16.10 HOME; 18.30 EAT; 21.30 SLEEP", "6": "8 EAT; 12.30 EAT; 18.30 EAT; 21.40 SLEEP"}],
	["usher.talar", "the usher of the great porch", 1, "", "usher", "town", "town", 0.0, {
		"*": "6.40 EAT; 8.20 WORK talar.usher; 12.10 EAT ushers; 12.50 WORK talar.usher; 17 HOME; 18.40 EAT; 21 SLEEP", "6": "8 EAT; 12.30 EAT; 18.30 EAT; 21 SLEEP"}],
	["porter.hall", "a porter of the great stairs", 2, "", "stable", "town", "town", 0.4, {
		"*": "6 EAT; 7.30 WORK talar.bundles; 12.10 EAT ushers; 12.50 WORK talar.bundles; 16.40 HOME; 18.20 EAT; 20.50 SLEEP", "6": "8 EAT; 12.30 EAT; 18.30 EAT; 21 SLEEP"}],
	# (he has been sent for, and they are waiting for him: on the bundle, all day)
	["woman.stair", "who is waiting by the stairs", 1, "f", "countrywoman", "town", "town", 0.0, {
		"*": "6.30 EAT; 7.50 DUTY talar.bundle; 12.10 PACK talar.bundle; 12.50 DUTY talar.bundle; 17 HOME; 18.40 EAT; 21 SLEEP", "6": "8 EAT; 12.30 EAT; 18.30 EAT; 21 SLEEP"}],
	["child.stair", "who is waiting with her", 1, "", "child", "town", "town", 0.0, {
		"*": "6.30 EAT; 7.50 DUTY talar.little; 9.10 FREE talar.wave; 9.50 DUTY talar.little; 10.40 FREE court.hop; 12 PACK talar.little; 12.50 DUTY talar.little; 14 FREE talar.wave; 14.50 DUTY talar.little; 15.20 FREE court.hop; 16.20 DUTY talar.little; 17 HOME; 18.40 EAT; 20 SLEEP", "6": "8 EAT; 12.30 EAT; 18.30 EAT; 20 SLEEP"}],
	["guard.porch", "of the guard, before the hall's door", 2, "", "guard", "town", "town", 0.0, {
		"*": "6.10 EAT; 8 WORK talar.guard; 12 EAT company; 12.40 WORK talar.guard; 17 HOME; 18.40 EAT; 21 SLEEP", "6": "8 EAT; 12.30 EAT; 18.30 EAT; 21 SLEEP"}],
	["buyer", "with business in Counting Street", 7, "", "towns", "town", "town", 0.0, {
		"*": "8 EAT; 9.50 DUTY street.counters.front+street.talk+street.benches*30; 12 PACK street.benches; 12.40 DUTY street.counters.front+street.orchard+street.talk*30; 15.50 HOME; 18.30 EAT; 21 SLEEP",
		"4": "7 EAT; 9.50 DUTY street.counters.front+street.talk+street.benches*30; 12 PACK street.benches; 13.10 DUTY street.counters.front+street.orchard+street.talk*30; 15.50 HOME; 18.30 EAT; 21 SLEEP",      # (market day: it opens at eight, so breakfast is at seven)
		"6": "8 EAT; 12.30 EAT; 18.30 EAT; 21.40 SLEEP"}],
	["gazer", "who has come up for the view", 5, "", "towns", "town", "town", 0.0, {
		"*": "8.10 EAT; 9.30 DUTY gate.wheel.w; 10 DUTY gate.view+gate.sofa.w+gate.kiosk.w*35; 12.10 PACK gate.sofa.w+gate.sofa.e; 12.50 DUTY gate.view+gate.sofa.e+gate.kiosk.e*35; 16.10 DUTY gate.wheel.e; 16.50 HOME; 18.40 EAT; 21.20 SLEEP"}],
	# (every day but one, all day: the drums turn without them)
	["pilgrim", "who comes up every day to turn the wheels", 4, "", "towns", "town", "town", 0.5, {
		"*": "6.40 EAT; 8.40 DUTY gate.wheel.w+gate.wheel.e*50; 11.50 PACK gate.sofa.w+gate.sofa.e; 12.30 DUTY gate.wheel.w+gate.wheel.e*50; 16.40 HOME; 18.40 EAT; 21 SLEEP", "6": "8 EAT; 12.30 EAT; 18.30 EAT; 21 SLEEP"}],
	["weeder", "who comes up by the day to weed the Bowl", 3, "f", "gardener", "town", "town", 0.6, {
		"*": "5.20 EAT; 7.10 WORK bowl.work; 11.50 PACK bowl.benches; 12.30 WORK bowl.work; 15.50 HOME; 18 EAT; 20.40 SLEEP", "6": "8 EAT; 12.30 EAT; 18.30 EAT; 21 SLEEP"}],
	["namekeeper", "who keeps the book of names", 1, "", "clerk", "town", "town", 0.0, {
		"*": "5.50 EAT; 7 WORK gate.names; 12 EAT company; 12.40 WORK gate.names; 16.10 HOME; 18.30 EAT; 21 SLEEP"}],
	["namekeeper.night", "who copies the book of names", 1, "", "clerk", "town", "town", 0.0, {
		"*": "14 EAT; 15.40 WORK gate.names; 20.10 EAT company; 20.50 WORK gate.names.desk; 23.40 WORK gate.names.night; 26.30 WORK gate.names.desk; 29.40 HOME; 31 EAT; 31.50 SLEEP"}],
	["tuner", "who keeps the house's instruments in tune", 1, "", "towns", "town", "town", 0.1, {
		"*": "7 EAT; 8.50 WORK wheel.strings.tune; 12.10 EAT ushers; 12.50 WORK wheel.strings.tune; 15.40 HOME; 18.30 EAT; 21 SLEEP", "6": "8 EAT; 12.30 EAT; 18.30 EAT; 21 SLEEP"}],
	# ------------------------------------------------ those who sleep for the house (their beds are the couches in the Room of Dreams; the sixth is nobody's)
	["dreamer", "of the Azure Dream, who sleeps here for the house", 4, "", "dreamer", "wheel.blue", "hall", 0.25, {
		"*": "6.30 WORK wheel.dreams; 7.40 EAT; 8.40 FREE upper.walk+cups.court*60; 12.10 EAT; 13.10 SLEEP; 15.40 WORK wheel.dreams; 16.40 FREE upper.walk; 18.30 EAT; 19.30 WORK wheel.dreams; 20.30 SLEEP"}],
	["dreamscribe", "of the Azure Dream, who writes it down", 1, "", "dreamer", "wheel.blue", "hall", 0.25, {
		"*": "7.10 EAT; 8 SLEEP; 15 FREE upper.walk; 17.40 EAT; 18.40 WORK wheel.dreams.desk; 25 PACK wheel.dreams.desk; 25.40 WORK wheel.dreams.desk"}],
]

## the gate company: eight, one of them always on the wall, two at the Throat while it is open, two at the counting hall; by whose bed it is
const COMPANY := {"id": "company", "says": "of the gate company", "look": "guard", "bed": "court.company", "mess": "company", "labour": 0.3, "n": 8,
	"wall": ["walls.tower.e", "walls.walk.e", "walls.tower.e", "walls.tower.e", "walls.walk.e", "walls.tower.e", "walls.tower.e", "walls.walk.e"],      # by whose three hours they are, from midnight
	"gate": [[12, 0, 1], [15, 2, 3], [6, 4, 5], [9, 6, 7]], "mint": [2, 5], "mint_at": 9.7}

# ------------------------------------------------------------------------------------------------ the week's affairs
## [the day, from, to, its name, {whose line, or "line:n" for the n-th of them: "WHAT where"}]. EAT within one is its meal
const AFFAIRS := [
	[0, 9.8333, 13.0, "The Petitions, in the Hall of the Decree", {"sultan": "DUTY decree.throne", "litterman": "WORK decree.bearers", "vizier": "DUTY decree.beside", "chamberlain": "DUTY decree.beside", "petitioner": "DUTY decree.places.w", "petitioner:0": "DUTY decree.stone",
		"secretary": "DUTY decree.desks", "usher.m": "DUTY decree.staffs", "usher.f:0": "DUTY decree.staffs", "guard.a": "DUTY decree.guards", "usher.hour": "WORK decree.gong", "merchant": "DUTY decree.places.e", "historian": "DUTY decree.places.e", "envoy.yuni": "DUTY decree.places.e",
		"guest.voth": "DUTY decree.places.e", "stonesitter": "DUTY decree.places.w", "physician:0": "DUTY decree.walk",
		"valide": "DUTY decree.gal.bank", "consort.first": "DUTY decree.gal.bank", "consort.second": "DUTY decree.gal.bank", "lodge:0": "DUTY decree.gal.bank", "maid.night": "DUTY decree.gal.bank", "damsel:0": "DUTY decree.gal.w", "damsel:1": "DUTY decree.gal.w", "damsel:2": "DUTY decree.gal.w",
		"damsel:3": "DUTY decree.gal.w", "damsel:4": "DUTY decree.gal.w", "damsel:5": "DUTY decree.gal.w"}],
	[1, 9.8333, 13.0, "The Divan sits", {"sultan": "DUTY divan.lattice", "litterman": "WORK divan.ante", "vizier": "DUTY divan.seat", "treasurer": "DUTY divan.council", "sealkeeper": "DUTY divan.council", "captain": "DUTY divan.council", "chamberlain": "DUTY divan.council",
		"physician:0": "DUTY divan.council", "secretary": "DUTY divan.minutes", "sealclerk": "DUTY divan.minutes", "usher.m:0": "DUTY divan.staffs", "usher.m:1": "DUTY divan.staffs", "messenger": "DUTY divan.ante"}],
	[1, 6.6667, 11.8333, "The great wash", {"laundress": "WORK yard.laundry.tubs+yard.laundry.coppers+yard.laundry.table*60", "dyer": "WORK yard.laundry.blue"}],
	[2, 8.8333, 11.5, "The men's morning at the bath", {"glazier": "REST bath.warm", "smith": "REST bath.navel", "cooper": "REST bath.rest", "wheelwright": "REST bath.navel", "ledger": "REST bath.navel+bath.warm+bath.rest+bath.dress", "treasurer": "REST bath.warm", "sealkeeper": "REST bath.rest"}],
	[2, 14.0, 16.5, "The women's afternoon at the bath", {"laundress": "REST bath.navel+bath.warm+bath.rest", "cook.f": "REST bath.warm+bath.rest+bath.navel", "counter:1": "REST bath.warm", "counter:2": "REST bath.navel", "gardener.vizier": "REST bath.rest"}],
	[2, 7.0, 11.3333, "The Waters: every channel is scoured, and no fountain plays till noon", {"waterkeeper": "WORK rills.scour", "waterhand": "WORK rills.scour"}],
	[3, 10.8333, 12.5, "The Envoys bring their gifts", {"sultan": "DUTY wheel.gold.take", "litterman": "WORK wheel.maps", "vizier": "DUTY wheel.gold.take", "treasurer": "DUTY wheel.gold.take", "chamberlain": "DUTY wheel.gold.take", "envoy.iron": "DUTY wheel.gold.give", "envoy.yuni": "DUTY wheel.gold.give",
		"guest.voth:0": "DUTY wheel.gold.give", "historian": "DUTY wheel.gold.give", "usher.m:0": "DUTY wheel.gold.take"}],
	[3, 17.8333, 21.0, "Dinner in the Hall of the Two Horns", {"sultan": "EAT feast@feast.sun", "litterman": "WORK feast.balcony", "vizier": "EAT feast@feast.high", "treasurer": "EAT feast@feast.high", "sealkeeper": "EAT feast@feast.high", "chamberlain": "EAT feast@feast.high", "envoy.iron": "EAT feast@feast.high",
		"envoy.yuni": "EAT feast@feast.high", "historian": "EAT feast@feast.tables", "guest.voth": "EAT feast@feast.tables", "guest.dalab": "EAT feast@feast.tables", "ledger": "EAT feast@feast.tables", "secretary": "EAT feast@feast.tables", "sealclerk": "EAT feast@feast.tables", "librarian": "EAT feast@feast.tables",
		"petclerk": "EAT feast@feast.tables", "merchant": "EAT feast@feast.tables", "physician": "EAT feast@feast.tables", "server": "WORK feast.serve", "traybearer:0": "WORK feast.line", "traybearer:1": "WORK feast.line", "usher.m:0": "DUTY feast.staffs", "usher.m:1": "DUTY feast.staffs",
		"guard.b:0": "DUTY feast.guards", "guard.b:1": "DUTY feast.guards", "mistress": "WORK feast.music", "damsel:0": "WORK feast.music", "damsel:1": "WORK feast.music", "damsel:2": "WORK feast.music", "damsel": "WORK feast.dance", "monk:0": "WORK feast.blow", "monk:1": "WORK feast.blow"}],
	[4, 6.8333, 8.1667, "The muster", {"stable": "WORK guard.drill", "guard.d": "WORK guard.drill", "armourer": "DUTY guard.butts"}],
	[4, 8.0, 12.0, "Market at the Gate of Loads", {"merchant": "WORK yard.balance", "laundress:0": "FREE yard.market", "child.lamp": "FREE yard.market", "confectioner:0": "FREE yard.market", "scullion.f:0": "FREE yard.market", "maid.wheel:0": "FREE yard.market", "buyer:0": "FREE yard.market", "buyer:1": "FREE yard.market", "buyer:2": "FREE yard.market", "buyer:3": "FREE yard.market"}],
	[4, 13.0, 17.0, "The reading of the ledger", {"vizier": "WORK vizier.ledgers.aloud", "secretary": "DUTY vizier.ledgers.below"}],
	[4, 15.0, 17.0, "Pay is called out at the counting hall", {"treasurer": "WORK mint.hall.pay", "counter:0": "WORK mint.hall.counter", "captain": "DUTY mint.hall.payees", "gatekeeper:0": "DUTY mint.hall.payees", "storekeeper": "DUTY mint.hall.payees", "waterkeeper": "DUTY mint.hall.payees", "gardener.kitchen:0": "DUTY mint.hall.payees",
		"petclerk:0": "DUTY mint.hall.payees"}],
	[5, 19.0, 24.0, "The Feast, in the Pleasure Dome", {"sultan": "EAT dome@dome.couch", "litterman": "WORK dome.rotunda", "valet": "WORK dome.by", "vizier": "EAT dome@dome.inner", "treasurer": "EAT dome@dome.inner", "sealkeeper": "EAT dome@dome.inner", "captain": "EAT dome@dome.inner", "chamberlain": "EAT dome@dome.inner",
		"physician": "EAT dome@dome.inner", "envoy.iron": "EAT dome@dome.inner", "envoy.yuni": "EAT dome@dome.inner", "historian": "EAT dome@dome.inner", "guest.voth": "EAT dome@dome.outer", "guest.dalab": "EAT dome@dome.outer", "prince": "EAT dome@dome.outer", "ledger": "EAT dome@dome.outer", "secretary": "EAT dome@dome.outer",
		"sealclerk": "EAT dome@dome.outer", "merchant": "EAT dome@dome.outer", "astronomer": "EAT dome@dome.hall", "mistress": "WORK dome.damsel", "damsel": "WORK dome.gallery", "damsel:8": "WORK dome.by", "valide": "EAT dome@dome.lattice", "consort.first": "EAT dome@dome.lattice",
		"consort.second": "EAT dome@dome.lattice", "maid.night": "DUTY dome.lattice", "lodge": "DUTY dome.lattice", "server": "WORK dome.serve", "domeman": "WORK dome.hall", "traybearer:0": "WORK dome.serve", "traybearer:1": "WORK dome.serve", "confectioner": "WORK dome.servery", "guard.b": "WORK dome.guards", "usher.m:0": "DUTY dome.door",
		"usher.m:1": "DUTY dome.door", "usher.m:2": "DUTY dome.hall", "usher.f:0": "DUTY dome.hall"}],
	[6, 2.0, 8.0, "", {"traybearer:0": "SLEEP", "traybearer:1": "SLEEP", "guard.b": "SLEEP", "usher.f:0": "SLEEP", "usher.f:1": "SLEEP", "confectioner": "SLEEP", "envoy.iron": "SLEEP", "merchant": "SLEEP"}],
	[6, 10.0, 12.5, "The Song is sung whole", {"sultan": "DUTY temple.core", "litterman": "WORK temple.kora", "vizier": "DUTY temple.core", "treasurer": "DUTY temple.core", "sealkeeper": "DUTY temple.core", "captain": "DUTY temple.core", "chamberlain": "DUTY temple.core", "physician": "DUTY temple.core", "abbot": "WORK temple.abbot",
		"monk": "WORK temple.choir", "historian": "DUTY temple.core", "librarian": "DUTY temple.core", "envoy.yuni": "DUTY temple.core", "waterhand:0": "DUTY temple.door", "guest.voth:0": "DUTY temple.door"}],
	[6, 13.8333, 14.8333, "The household dines together", {"valide": "EAT harem@harem.court", "consort.first": "EAT harem@harem.court", "consort.second": "EAT harem@harem.court"}],
]

## HIS CARRYING CHAIR (cd_sim_chair.gd; its ways: tools/chair_ways.gd). Where it is set down, in the axes of the zone named: he goes on foot from there to whatever is his place there,
## and it waits till he comes back. `from`: which of his places it is for, by how their names begin; "bed" is his bed; `sits`: he does not get out of it there, and looks that way (degrees);
## `back`: there is no room to turn it about where it stands, and they go backwards with it so many metres first
const CHAIR := {
	"home": {"at": ["sultan", -9.6, -16.0], "from": ["sultan.", "bed"]},
	"throne": {"at": ["decree", 0.0, 22.3], "from": ["decree."], "back": 11.0},
	"lattice": {"at": ["spine", -59.0, 0.0], "from": ["divan."]},
	"garden": {"at": ["upper", -10.0, -5.2], "from": ["upper."]},
	"bath": {"at": ["street", 39.4, 26.0], "from": ["bath."]},
	"gifts": {"at": ["wheel", 0.0, -20.45], "from": ["wheel.gold."], "sits": 0.0},
	"horns": {"at": ["feast", 13.25, 16.4], "from": ["feast."]},
	"kiosk": {"at": ["night", 30.0, -41.0], "from": ["night.kiosk"]},
	"bank": {"at": ["night", -39.6, 32.4], "from": ["harem."]},
	"dome": {"at": ["dome", 11.8, 16.6], "from": ["dome."]},
	"temple": {"at": ["rills", 29.4, 18.5], "from": ["temple."]},
}
## from which of them to which he is ever carried (and back again); all but the last two go down by the hoist
const CARRIED := [["home", "throne"], ["home", "lattice"], ["home", "garden"], ["home", "bath"], ["home", "gifts"], ["home", "horns"], ["home", "kiosk"], ["home", "bank"], ["home", "dome"], ["home", "temple"],
	["kiosk", "bank"], ["temple", "bank"]]

## where his bearers wait while he is where he is
const WAITS := {"decree.throne": "decree.bearers", "divan.lattice": "divan.ante", "bath.pool": "bath.cold", "bath.rest": "bath.dress", "harem": "harem.lodge", "wheel.gold.take": "wheel.maps", "feast.sun": "feast.balcony", "dome.couch": "dome.rotunda", "temple.core": "temple.kora", "night.kiosk": "night.walk", "upper.walk": "upper.chair", "": "sultan.ante"}

## whose the first spots of a place are
const KEPT := {"sultan.levee": {0: "sultan"}, "sultan.dice": {0: "sultan"}, "wheel.gold.take": {0: "sultan", 1: "vizier"}, "vizier.study": {0: "vizier"}, "vizier.divan": {0: "vizier"}, "mint.hall.pay": {0: "treasurer"}, "decree.stone": {0: "petitioner"}, "decree.beside": {0: "vizier"}}

# ------------------------------------------------------------------------------------------------ goods, and what holds them
const GOODS := ["grain", "roots", "greens", "tea", "wood", "dish"]
const LABEL := {"grain": "Grain", "roots": "Snow roots", "greens": "Greens", "tea": "Tea", "wood": "Firewood", "dish": "Cooked food"}
const KG_M3 := {"grain": 720.0, "roots": 420.0, "greens": 260.0, "tea": 180.0, "wood": 400.0, "dish": 800.0}
const PRICE := {"grain": 0.9, "roots": 0.7, "greens": 1.1, "tea": 14.0, "wood": 0.12, "dish": 1.6}      # quds a kilogram
## what is drawn there, and what one of them holds: [kg, m3]
const HOLDS := {"bin": [14000.0, 20.0], "pithos": [250.0, 0.35], "jar": [60.0, 0.05], "sack": [60.0, 0.065], "crate": [380.0, 0.36], "basket": [20.0, 0.0177], "chest": [60.0, 0.14], "press": [160.0, 0.30], "urn": [40.0, 0.045], "cauldron": [90.0, 0.10], "pan": [12.0, 0.014],
	"lid": [10.0, 0.012], "bay": [380.0, 1.0], "rick": [2600.0, 6.5]}
## a meal, as raw goods or out of a kitchen
const MEAL := {"raw": {"grain": 0.100, "roots": 0.047, "tea": 0.0037}, "dish": {"dish": 0.5, "tea": 0.0037}}
## THE STORES: the place they are at, what they hold it in, how much of each is wanted there, who fills them, from where and when; "eats" the mess's tables
const STORES := {
	"granary": {"at": "yard.granary", "in": [["bin", 8]], "keep": {"grain": 9000.0, "roots": 600.0, "greens": 40.0, "tea": 30.0}, "from": ["cart.loads"], "by": "porter"},
	"garden": {"at": "street.orchard", "in": [["basket", 8]], "keep": {}},
	"larder": {"at": "kitchen.store", "in": [["pithos", 41], ["crate", 4]], "keep": {"grain": 620.0, "roots": 260.0, "greens": 50.0, "tea": 24.0}, "from": ["garden", "cart.loads", "granary"], "by": "porter gardener.kitchen"},
	"kitchen.raw": {"at": "kitchen.table", "in": [["crate", 2], ["basket", 6], ["jar", 4]], "keep": {"grain": 60.0, "roots": 30.0, "greens": 14.0, "tea": 4.0}, "from": ["larder"], "by": "scullion.m scullion.f"},
	"kitchen": {"at": "kitchen.trays", "in": [["cauldron", 6], ["pan", 12]], "keep": {"tea": 3.0}, "from": ["kitchen.raw"], "by": "scullion.m scullion.f", "mess": "dish", "eats": ["kitchen.stand", "kitchen.table"]},
	"hall": {"at": "under.hall.urns", "in": [["urn", 2], ["cauldron", 2]], "keep": {"dish": 74.0, "tea": 2.4}, "from": ["kitchen"], "by": "traybearer", "mess": "dish", "eats": ["under.hall.table"]},
	"sultan": {"at": "sultan.dice", "in": [["lid", 3]], "keep": {"dish": 5.0, "tea": 0.4}, "from": ["kitchen"], "by": "traybearer", "mess": "dish", "eats": ["sultan.dice"]},
	"ushers": {"at": "waiting.ushers", "in": [["lid", 3], ["urn", 1]], "keep": {"dish": 16.0, "tea": 0.6}, "from": ["kitchen"], "by": "traybearer", "mess": "dish", "eats": ["waiting.ushers"]},
	"feast": {"at": "feast.servery", "in": [["lid", 16]], "keep": {"tea": 1.6}, "days": {"3": {"dish": 42.0, "after": 12.0}}, "from": ["kitchen"], "by": "server traybearer", "mess": "dish", "eats": ["feast.tables"]},
	"dome": {"at": "dome.servery", "in": [["lid", 10], ["cauldron", 1]], "keep": {"dish": 40.0, "tea": 1.8}, "days": {"5": {"dish": 72.0, "tea": 2.4, "after": 9.0}}, "from": ["kitchen"], "by": "domeman traybearer", "mess": "dish", "eats": ["dome.servery", "dome.servery.sit"]},
	"harem": {"at": "harem.lodge", "in": [["lid", 6], ["chest", 1]], "keep": {"dish": 30.0, "tea": 1.2}, "from": ["dome"], "by": "maid.lodge lodge", "mess": "dish", "eats": ["harem.court", "harem.court.dice", "harem.school.music"]},
	"vizier": {"at": "vizier.clerks", "in": [["chest", 2], ["jar", 2], ["sack", 2]], "keep": {"grain": 60.0, "roots": 30.0, "tea": 2.4}, "from": ["granary"], "by": "porter", "mess": "raw", "eats": ["vizier.clerks.table", "vizier.clerks"]},
	"mint": {"at": "mint.office", "in": [["chest", 1]], "keep": {"grain": 5.0, "roots": 3.0, "tea": 0.4}, "from": ["cart.gate"], "by": "moneyer", "mess": "raw", "eats": ["mint.office"]},
	"seals": {"at": "seals.wax.table", "in": [["chest", 1]], "keep": {"grain": 8.0, "roots": 5.0, "tea": 0.6}, "from": ["cart.gate"], "by": "moneyer", "mess": "raw", "eats": ["seals.maps.stools", "seals.wax.table"]},
	"keeper": {"at": "court.keeper", "in": [["chest", 1]], "keep": {"grain": 5.0, "roots": 3.0, "tea": 0.4}, "from": ["cart.gate"], "by": "company", "mess": "raw", "eats": ["court.keeper"]},
	"company": {"at": "court.company.table", "in": [["chest", 2], ["sack", 1]], "keep": {"grain": 36.0, "roots": 18.0, "tea": 1.6}, "from": ["cart.gate"], "by": "company", "mess": "raw", "eats": ["court.company.table"]},
	"barrack": {"at": "guard.fire", "in": [["press", 1], ["sack", 4], ["jar", 1]], "keep": {"grain": 90.0, "roots": 44.0, "tea": 3.6}, "from": ["cart.hay"], "by": "stable", "mess": "raw", "eats": ["guard.fire", "guard.bench"]},
	"temple": {"at": "temple.cells", "in": [["chest", 2], ["sack", 1]], "keep": {"grain": 26.0, "roots": 13.0, "tea": 1.2}, "from": ["cart.hay"], "by": "monk", "mess": "raw", "eats": ["temple.cells"]},
	"envoys": {"at": "envoys.pantry", "in": [["press", 1], ["sack", 2]], "keep": {"grain": 44.0, "roots": 22.0, "tea": 2.0}, "from": ["cart.hay"], "by": "housefolk", "mess": "raw", "eats": ["envoys.table", "envoys.hall"]},
	"fuel": {"at": "yard.fuel.wood", "in": [["rick", 5]], "keep": {"wood": 5200.0}, "from": ["cart.fuel"], "by": "fuelman"},
	"furnace": {"at": "bath.fire.wood", "in": [["bay", 7]], "keep": {"wood": 2100.0}, "when": [5, 18.6, 24.6], "from": ["fuel"], "by": "fuelman furnace.night furnace.day"},
	"tea": {"at": "street.counters", "in": [["jar", 6]], "keep": {"tea": 22.0}, "from": ["cart.gate"], "by": "counter"},
	"town": {"at": "town", "in": [["press", 6], ["jar", 6]], "keep": {"grain": 60.0, "roots": 30.0, "tea": 2.4}, "mess": "raw", "eats": ["town"]},
}
## WHAT COMES IN: [place, the days, the hour, minutes it stays, kg, m3, what it brings (kg a time)]; it is paid for out of the Treasury
const CARTS := {
	"cart.loads": ["yard.gate.cart", [0, 1, 2, 3, 4, 5], 6.5, 420.0, 600.0, 1.4, {"grain": 60.0, "roots": 26.0, "greens": 14.0, "tea": 3.0}, "the carter's wagon"],
	"cart.fuel": ["yard.fuel.wood", [0, 2, 4], 7.0, 480.0, 1000.0, 2.5, {"wood": 700.0}, "the wood wagon"],
	"cart.hay": ["guard.gates", [0, 3], 7.5, 480.0, 400.0, 1.0, {"grain": 74.0, "roots": 38.0, "tea": 3.2}, "the hay cart"],
	"cart.gate": ["gate.terrace", [1, 4], 8.0, 420.0, 160.0, 0.35, {"grain": 34.0, "roots": 18.0, "tea": 5.0}, "a barrow from the town"],
}
const DOOR := Vector3(0.0, -1.5, -35.0)      # where the road to the town begins: whoever goes home leaves the book there


# ------------------------------------------------------------------------------------------------ reading it
## "8.40 WORK a+b*50; …" -> [[minute, what, [places], stay, mess], …]
static func day(line: String) -> Array:
	var out: Array = []
	for part: String in line.split(";", false):
		var w := part.strip_edges().split(" ", false)
		var hm := w[0].split(".")
		var e := [float(hm[0]) * 60.0 + (float(hm[1].rpad(2, "0")) if hm.size() > 1 else 0.0), w[1], [], 0.0, ""]
		if w.size() > 2:
			var where: String = COMMON.get(w[2], w[2])
			if where.contains("*"):
				e[3] = float(where.get_slice("*", 1))
				where = where.get_slice("*", 0)
			if w[1] == "EAT":
				e[4] = where.get_slice("@", 0)
				e[2] = [where.get_slice("@", 1)] if where.contains("@") else []
			else:
				e[2] = Array(where.split("+", false))
		out.append(e)
	return out


## everybody: [{line, k, says, sex, look, bed, mess, labour, days: {"*": …}}, …]
static func people() -> Array:
	var out: Array = []
	for q: Array in PEOPLE:
		for k in int(q[2]):
			out.append({"line": q[0], "k": k, "says": q[1], "sex": q[3], "look": q[4], "bed": q[5], "mess": q[6], "labour": q[7], "days": q[8]})
	for k in int(COMPANY["n"]):
		out.append({"line": COMPANY["id"], "k": k, "says": COMPANY["says"], "sex": "", "look": COMPANY["look"], "bed": COMPANY["bed"], "mess": COMPANY["mess"], "labour": COMPANY["labour"], "days": {"*": _company(k)}})
	return out


## one of the eight at the gate: three hours on the wall, three at the Throat, and what is left
static func _company(k: int) -> String:
	var wall := 3.0 * k
	var gate := 0.0
	for g: Array in COMPANY["gate"]:
		if k in [int(g[1]), int(g[2])]:
			gate = float(g[0])
	var L: Array = [[wall, "WORK " + str(COMPANY["wall"][k])], [gate, "WORK gate.throat"]]
	if k in COMPANY["mint"]:
		L.append([COMPANY["mint_at"], "WORK mint.hall.guard"])
	# asleep: seven hours that are free, begun as near to nine in the evening as they can be
	var best := 21.0
	var bd := 99.0
	for j in 48:
		var s := j * 0.5
		var ok := true
		for w: Array in L:
			var from := float(w[0]) - 0.9
			var to := float(w[0]) + 3.0 + 0.6
			for t in 15:
				var h := fposmod(s + t * 0.5, 24.0)
				if fposmod(h - from, 24.0) < to - from:
					ok = false
		var d := absf(fposmod(s - 21.0 + 12.0, 24.0) - 12.0)
		if ok and d < bd:
			bd = d
			best = s
	L.append([best, "SLEEP"])
	L.append([fposmod(best + 7.1, 24.0), "EAT"])
	# two more meals, where there is an hour
	for want: float in [5.4, 10.4]:
		var at := fposmod(best + 7.1 + want, 24.0)
		for j in 24:
			var h := fposmod(at + (0.25 * (j + 1) * 0.5) * (1.0 if j % 2 == 0 else -1.0), 24.0)
			var ok := true
			for w: Array in L:
				var len := 7.0 if str(w[1]) == "SLEEP" else 1.0 if str(w[1]) == "EAT" else 3.0
				if fposmod(h - float(w[0]) + 0.9, 24.0) < len + 1.3:
					ok = false
			if ok:
				L.append([h, "EAT"])
				break
	# and between them their own time
	var all: Array = []
	for w: Array in L:
		all.append([float(w[0]), w[1]])
		var len := 7.0 if str(w[1]) == "SLEEP" else 0.75 if str(w[1]) == "EAT" else 2.7 if str(w[1]).contains("mint") else 3.0
		if str(w[1]) != "SLEEP":
			all.append([fposmod(float(w[0]) + len, 24.0), "FREE court.company+court.company.fire+court.arcade.e"])
	all.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	var out := PackedStringArray()
	for i in all.size():
		if str(all[i][1]).begins_with("FREE"):      # (none, where something begins at once)
			var next: float = float(all[(i + 1) % all.size()][0]) + (24.0 if i == all.size() - 1 else 0.0)
			if next - float(all[i][0]) < 0.2:
				continue
		var h := float(all[i][0])
		out.append("%d.%02d %s" % [int(h), int(roundf((h - floorf(h)) * 60.0)) % 60, all[i][1]])
	return "; ".join(out)


## A WEEK of one of them: [[minute of the week, what, [places], stay, mess, the affair's name or ""], …] in order, the affairs cut in
static func week(p: Dictionary) -> Array:
	var out: Array = []
	var days: Dictionary = p["days"]
	for d in 7:
		for e: Array in day(days.get(str(d), days["*"])):
			out.append([d * 1440.0 + float(e[0]), e[1], e[2], e[3], e[4], ""])
	out.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	# (a book that runs past midnight ends in the next day's: its last lines stand before that day's own)
	for a: Array in AFFAIRS:
		var who: Dictionary = a[4]
		var what := str(who.get("%s:%d" % [p["line"], p["k"]], who.get(p["line"], "")))
		if what == "":
			continue
		var from := int(a[0]) * 1440.0 + float(a[1]) * 60.0
		var to := int(a[0]) * 1440.0 + float(a[2]) * 60.0
		var e: Array = day("0 " + what)[0]
		var rest: Array = []
		var was: Array = []       # what would have been going on when it ends
		var next: Array = []      # what comes after that
		var missed: Array = []    # the meal it ran over
		for q: Array in out:
			var t := float(q[0])
			if t < to:
				was = q
			elif next.is_empty():
				next = q
			if t >= from and t < to:
				if str(q[1]) in ["EAT", "PACK"] and str(e[1]) not in ["EAT", "SLEEP"]:
					missed = q
				elif str(q[1]) in ["EAT", "PACK"] and str(e[1]) == "SLEEP":
					missed = q
				continue
			if t >= from - LEAD and t < from and str(q[1]) not in ["EAT", "PACK"] and str(a[3]) != "":      # (nothing new is begun just before it)
				continue
			rest.append(q)
		rest.append([from, e[1], e[2], e[3], e[4], a[3], to])      # (its end: nobody leaves an affair for his dinner)
		var left := 10080.0 if next.is_empty() else float(next[0]) - to
		if not missed.is_empty():
			rest.append([to, missed[1], missed[2], missed[3], missed[4], ""])
			left -= 45.0
			if not next.is_empty() and left > 75.0 and str(was[1]) not in ["EAT", "PACK"]:
				rest.append([to + 45.0, was[1], was[2], was[3], was[4], str(was[5])])
		elif not next.is_empty() and str(next[1]) == "SLEEP" and str(was[1]) not in ["SLEEP", "WORK", "DUTY"]:      # (straight to bed)
			rest.append([to, "SLEEP", [], 0.0, "", ""])
			rest.erase(next)
		elif str(was[1]) == "SLEEP" or (str(was[1]) not in ["EAT", "PACK"] and left > (75.0 if str(was[1]) in ["WORK", "DUTY"] else 40.0)):
			rest.append([to, was[1], was[2], was[3], was[4], str(was[5])])
		rest.sort_custom(func(x: Array, y: Array) -> bool: return float(x[0]) < float(y[0]))
		out = rest
	for q: Array in out:
		q[0] = fposmod(float(q[0]), 10080.0)
	out.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	return out


## which line of a week is in force at a minute of it: [index, minutes since it began, minutes till the next]
static func at(w: Array, minute: float) -> Array:
	var m := fposmod(minute, 10080.0)
	var i := w.size() - 1
	for j in w.size():
		if float(w[j][0]) <= m + 1e-4:
			i = j
		else:
			break
	var since := fposmod(m - float(w[i][0]), 10080.0)
	var next := fposmod(float(w[(i + 1) % w.size()][0]) - m, 10080.0)
	return [i, since, next if next > 1e-4 else 10080.0]


## what is on at a minute of the week: the affairs' names
static func affairs(minute: float) -> Array:
	var m := fposmod(minute, 10080.0)
	var out: Array = []
	for a: Array in AFFAIRS:
		if m >= int(a[0]) * 1440.0 + float(a[1]) * 60.0 and m < int(a[0]) * 1440.0 + float(a[2]) * 60.0:
			out.append(a[3])
	return out
