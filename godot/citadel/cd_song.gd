extends RefCounted
## THE SONG (Gīt), LINE BY LINE (2026-12-24; PLAN.md sections 1 and 9). The Xanadui's scripture as the ear has kept it for a thousand years,
## in the romanised Xanadui of lore/tongues-of-krator.html; where in the citadel each line is written; and what the court holds that it means.
## Its letters are data/song.png, one row a line, drawn by the page's own hand (tools/make_song.py writes both it and data/song.json).
## Nobody here knows what it says. The visitor may. All of it is proposed.

const LINES := [
	{"id": "xanadu", "say": "ĩ Xānaḍu ḍiḍ Qublā Xān", "at": "decree", "held": "The Khan's name, and ours. Everyone knows these two words. The rest of the Song has been explained; these have only been repeated."},
	{"id": "decree", "say": "e sateṭlī peleśā-ḍhom ḍikrī", "at": "decree", "held": "Peleśā is stone laid black and white by turns: so the masons say, who were paid for a great deal of it. Ḍikrī is the whole of the faith."},
	{"id": "alph", "say": "wer Ālph, da sekriḍ riwā, raṃ", "at": "tower", "held": "The river, by name. Sekriḍ: it may not be measured, sold or spat in. It is sold by the jar at the north gate."},
	{"id": "caverns", "say": "thrū kewān meśāles ṭu mã", "at": "sea", "held": "Meśāles ṭu mã: not to be measured by a man. The Keeper of Waters has therefore always been a woman, and knows to the bucket."},
	{"id": "sea", "say": "ḍāuṃ ṭu e saṃles sī", "at": "sea", "held": "Saṃles is without sun; or it is without sons. No prince has ever come down to look."},
	{"id": "miles", "say": "so ṭuwāis phāiw māil ab phāṭāil garāuṇḍ", "at": "court", "held": "Twice five miles. The court's mile was settled in the fourth reign, so that the sum should come right, at forty double paces."},
	{"id": "girdled", "say": "wid wāl aṃḍ ṭāwā wā gāḍal rāuṇḍ", "at": "walls", "held": "Gāḍal is a sash. On the feast of the Decree the whole wall is tied round with one, of red silk, thirteen hundred metres. The Vizier keeps the first bill in a frame."},
	{"id": "rills", "say": "aṃḍ der wā ghārḍã barāiṭ wid sinyuas ril", "at": "rills", "held": "Sinyuas is the great snake of the Ālph. The channels are his children, cut nose to tail."},
	{"id": "incense", "say": "wer balāsam menī ã insẽs-berĩ ṭirī", "at": "rills", "held": "The trees bear incense. When it was found that they did not, censers were hung in them until they did."},
	{"id": "forests", "say": "aṃḍ xīr wā phāres enśaṃṭ aj da xil", "at": "forest", "held": "Ancient as the hills. They were planted as old as could be carried. The largest came on a cart behind forty beasts, and leans away from the road it came by."},
	{"id": "sunny", "say": "ẽpholḍĩ sanī sapāṭ ab girīnarī", "at": "forest", "held": "Seven lawns, each a sunny spot. Ẽpholḍĩ: enfolding. Somebody must be lying in it, or it enfolds nobody. There are seven posts. The wages are not high."},
	{"id": "chasm", "say": "baṭ o! daṭ ḍhīp romāṃṭik qasam wic salãṭaḍ", "at": "chasm", "held": "The grammarians hear kajam, which is nothing, or qasam, which is an oath. An oath was thought the better reading. Officers are sworn on the bridge."},
	{"id": "cedarn", "say": "ḍāuṃ da girīn xil athwārṭ e sīḍan qawā", "at": "chasm", "held": "Athwārṭ is the noise a cedar makes in wind. Stand here in the afternoon."},
	{"id": "savage", "say": "e sawij peles!", "at": "chasm", "held": "A savage palace. The Vizier's clerks have this line over their own door, on the inside."},
	{"id": "waning", "say": "aj er binīth e wenĩ mūṃ waj xāṃṭaḍ", "at": "night", "held": "The moon that wanes is the giant, from midnight on. One walks here then, haunted or not. Shawls are lent."},
	{"id": "wailing", "say": "bāi wumã welĩ phor xar ḍīmã-lawā", "at": "chasm", "held": "A woman wailing. Eleven women held the post by turns, until the ninth Sultan had it done by a pipe. Their pensions are still paid."},
	{"id": "momently", "say": "e māiṭī phāuṃṭã momẽṭlī waj phors", "at": "court", "held": "Momẽṭlī: now and again. To make a fountain is nothing. It was a great labour to make one that stops."},
	{"id": "fragments", "say": "xyuj pharagmẽṭ wālṭaḍ lāik rībāuṃḍĩ xel", "at": "court", "held": "Huge fragments, leaping. Stones were tried first. The dent in the north kerb is all that remains of the first Master of Fountains' career."},
	{"id": "thresher", "say": "ār caphī garẽ binīth da thareśā phalel", "at": "court", "held": "Grain under a flail. The gilt balls are the grain. Nobody has been able to say who is threshing."},
	{"id": "mazy", "say": "phāiw māil miãḍarĩ wid e mejī mośã", "at": "court", "held": "Five miles, wandering. It is a line of scripture, and it is also the queue."},
	{"id": "tumult", "say": "aṃḍ sāṅk ĩ ṭumalṭ ṭu e lāiphles ośã", "at": "court", "held": "And sinks, with noise. Children set boats on it. The Keeper fishes them out below and stands them along her wall till Vensḍē, when they may be asked for."},
	{"id": "ancestral", "say": "ãsesṭaral wāisas parāphasāiĩ wār", "at": "night", "held": "Our grandparents, foretelling war. They have been right four times. It is a north wind that does it."},
	{"id": "shadow", "say": "da śāḍo ab da ḍhom ab peleśā", "at": "night", "held": "The shadow of the Dome. The pool was moved nine metres to have it fall in the right place. It had been suggested that the Dome be moved."},
	{"id": "midway", "say": "phaloṭaḍ miḍwe ān da wew", "at": "night", "held": "Midway: there is a lead line across the bed. Fish are discouraged."},
	{"id": "mingled", "say": "wer waj xāḍ da miṅgal meśā", "at": "night", "held": "Stand on the brass. The fountain is in the left ear and the caves are in the right. There is a fine for humming."},
	{"id": "caves", "say": "phrām da phāuṃṭã aṃḍ da kew", "at": "ice", "held": "From the fountain and the caves. It is the shortest line that has two buildings in it."},
	{"id": "miracle", "say": "iṭ waj e mirākal ab rer ḍiwāis", "at": "wheel", "held": "A device done rarely. The peacock is wound on one day of the year. It has been wound today; it is always said to have been wound today."},
	{"id": "ice", "say": "e sanī peleśā-ḍhom wid kew ab āis", "at": "ice", "held": "A dome of the sun, and ice. It was Davit, the philosopher, who saw that the line could simply be obeyed. Until then the ice had come up in buckets."},
	{"id": "damsel", "say": "e ḍāmsal wid e ḍalsimar", "at": "harem", "held": "The Ḍāmsal gave us the Song. Twenty pupils are taught to play as if any of them might be she. One of them, it is thought, is."},
	{"id": "vision", "say": "ĩ e wiśã waṃs āi sā", "at": "harem", "held": "Somebody saw her, once. It does not say who. Four families claim him."},
	{"id": "revive", "say": "quḍ āi rīwāiw widīṃ mī", "at": "temple", "held": "Sung on the in-breath. It is the only line that asks a question, and the wheel is let go slack for it."},
	{"id": "symphony", "say": "xar simphanī aṃḍ sāṅ", "at": "temple", "held": "Her simphanī is lost. We have the sāṅ."},
	{"id": "loud", "say": "daṭ wid myujik lāuḍ aṃḍ lāṅ", "at": "temple", "held": "Loud, and long. Visitors are surprised by how long."},
	{"id": "air", "say": "āi wuḍ bhilḍ daṭ ḍhom ĩ er", "at": "talar", "held": "I would build that dome in air. Every Sultan has. Seventeen ribs are up."},
	{"id": "beware", "say": "aṃḍ āl śuḍ karāi, Biwer! Biwer!", "at": "gate", "held": "What all should cry. The gate company cries it at every stranger, and has taken it for a name."},
	{"id": "flashing", "say": "xij phalaśĩ āi, xij phaloṭĩ xer", "at": "waiting", "held": "His flashing eyes, his floating hair. Painters are told this line before they are shown in to him, so that nobody is surprised later."},
	{"id": "circle", "say": "wīw e sarkal rāuṃḍ xim tharāis", "at": "decree", "held": "Three circles in the floor. The petitioner stands in the middle one and may not be interrupted there. He may be interrupted anywhere else."},
	{"id": "thread", "say": "aṃḍ qaloj yor āi wid xolī ḍreḍ", "at": "decree", "held": "Xolī ḍreḍ is the red thread. It goes three times round the wrist and one closes one's eyes. It comes off by itself, in time, like most petitions."},
	{"id": "honey", "say": "phor xī āṃ xanī-ḍyu xath pheḍ", "at": "feast", "held": "He is fed on honey-dew. There is therefore honey in everything, the fish included."},
	{"id": "paradise", "say": "aṃḍ ḍaraṅk da milk ab Peraḍāis", "at": "sultan", "held": "The milk of the pair of dice. Whoever throws lowest drinks it. It is good milk."},
]

static var _at: Dictionary = {}


static func line(id: String) -> Dictionary:
	for l: Dictionary in LINES:
		if l["id"] == id:
			return l
	return {}


## where a line's letters stand in data/song.png: {x, y, w, h} in its own 0..1, and `long`: its length in letter heights
static func cut(id: String) -> Dictionary:
	if _at.is_empty():
		_at = JSON.parse_string(FileAccess.get_file_as_string("res://citadel/data/song.json"))
	return _at["lines"].get(id, {})
