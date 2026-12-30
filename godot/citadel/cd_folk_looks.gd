extends RefCounted
## WHO WEARS WHAT (2026-12-26; its colours at full strength since the owner's word that Xanadu is meant to be colourful): the household's dress, by office. A house of
## five hundred dresses its people alike where it pays for the cloth, and every trade in the colour it has limed its own pillar with in the servants' hall: the kitchens
## yellow, the laundry blue, the gardens green, the chambers rose, the waters turquoise, the lamps violet, the stables orange; the Dome black and white; the court as it
## can afford, in patterned silks. It is dyed cloth and not paint: it has folds, wear and a weave. The cuts are tools/make_folk.py's COSTUMES, the stuffs its CLOTHS.
##   look("cook", 3)      the third cook: {"b", "wear", "face", "hat", "beard", "dye": {slot: [colour, stuff]}, "size", "does"}
## A line of KINDS: b (m, f, s; "" either), wear, hat, beard (share of the men), dye (slot: "stuff rrggbb"; several, one is drawn), old (share with grey in their hair)
const EARTHS := ["wool 7a3426", "wool 34486e", "wool a0733c", "wool 4c613a", "wool 5c3450", "wool 2c565c", "reedmadder ffffff", "reedsea ffffff", "felt 5a4a3a", "wool 8a4a56", "linen c4b48c", "wool 8a5030"]

const COMMON := {
	"shirt": ["linen a89a7e", "linen 9c8f76", "linen b0a48a"], "lining": ["linen b0662e"], "under": ["linen 5e4c3a"], "trousers": ["wool 2a2f4a", "wool 4a2430", "wool 2f4238", "wool 3a3430"], "boots": ["leather 2e221a", "leather 3d2b1e", "leather 231d1b"],
	"leather": ["leather 38271b"], "wood": ["wood 5a4028"], "iron": ["metal 6d6a66"], "brass": ["metal a07a3c"], "copper": ["metal 9a5a3a"], "clay": ["plain b9a98c"], "paper": ["plain d9ceb4"],
	"straw": ["straw a08a58"], "linen": ["linen b9ad94"], "sacking": ["linen 8a7350"], "food": ["felt a87a3e"], "hairy": ["hair 3a2c20"], "glow": ["plain ffb869"], "metal": ["metal a8894e"],
	"mail": ["mail 6b6966"], "plate": ["lamellar 6b6863"], "quilt": ["quilted 5a4a40", "quilted 6a6257", "quilted 4a5058"], "band": ["ribbed b5822c"], "edge": ["wool 4a3a2c"], "fur": ["sable 3a2a1f"],
	"veil": ["muslin c9b48c"], "hat": ["felt 7a3a24"], "sash": ["wool a83a20"], "mantle": ["wool b0662a"], "apron": ["linen cfc09a"], "trim": ["ribbed b5822c"], "robe": ["wool 1f5a60"], "coat": ["wool 6a2430"],
}

const KINDS := {
	"sultan": {"b": "s", "wear": "sultan", "hat": "great", "beard": 1.0, "face": ["bone"], "size": 1.09, "dye": {"robe": ["brocade d8c490"], "coat": ["cloudred ffffff"], "trim": ["brocade b5822c"], "sash": ["silk 1f7a7c"],
		"fur": ["sable 2a1d16"], "hat": ["muslin efe6d2"], "band": ["brocade b5822c"], "shirt": ["silk ddd2bc"], "boots": ["leather 7a1d18"]}},
	"vizier": {"b": "m", "wear": "coat", "hat": "tall", "beard": 1.0, "long": true, "face": ["bronze"], "old": 1.0, "dye": {"robe": ["damask 2a4f8c"], "coat": ["wool 1b1a22"], "trim": ["ribbed 2f5fae"], "sash": ["wool 4a4a4c"],
		"fur": ["sable 2a2320"], "hat": ["felt 24211f"], "veil": ["muslin a2957c"], "band": ["ribbed 8a6a34"]}},
	"officer": {"b": "", "wear": "coat", "hat": "turban", "beard": 0.9, "old": 0.6, "dye": {"robe": ["damask 6a2432", "damask 245a4e", "damask 50346a", "damask a8742c"], "coat": ["cloudblue ffffff", "mosaic ffffff", "cloudgreen ffffff", "cloudgold ffffff", "velvet 3c2458", "reedplum ffffff"], "trim": ["ribbed c49a3c"],
		"sash": ["silk c8641c", "silk 1f7a7a", "silk a8264a"], "fur": ["astrakhan 2a2522"], "hat": ["muslin e0d4b8", "muslin c98a2a", "muslin 8fbcae"], "band": ["felt c49a3c", "felt 7a1f2a", "felt 2f6a3c", "felt 23407a"]}},
	"clerk": {"b": "", "wear": "robe", "hat": "cap", "beard": 0.35, "old": 0.25, "dye": {"robe": ["wool 2a4070", "wool 24545a", "wool 453054"], "trim": ["ribbed c89a3a"], "sash": ["reedmadder ffffff", "linen c9642a"], "hat": ["felt 1f1d20", "felt 7a1f1c"], "band": ["ribbed c89a3a"]}},
	"binder": {"b": "", "wear": "work", "hat": "cap", "beard": 0.5, "old": 0.8, "dye": {"robe": ["wool 4a4f5e", "wool 5a5047"], "trim": ["ribbed 8a7348"], "apron": ["leather 5a4128"], "hat": ["felt 2a2f3c"], "band": ["ribbed 8a7348"], "sash": ["leather 38271b"], "boots": ["leather 3d2b1e"]}},
	"usher": {"b": "", "wear": "vest", "hat": "cap", "beard": 0.3, "old": 0.3, "staff": true, "dye": {"robe": ["wool c9b07c"], "coat": ["wheels ffffff"], "trim": ["brocade b5822c"], "sash": ["silk 1f7a78", "silk 8a2a20", "silk 2f4a86"], "hat": ["felt 7a2a20"], "band": ["ribbed c49a3c"]}},
	"valet": {"b": "m", "wear": "chuba", "hat": "cap", "beard": 0.2, "dye": {"robe": ["wool 2a5a60"], "trim": ["ribbed c89a3a"], "sash": ["reedmadder ffffff"], "hat": ["felt 2a4a50"], "band": ["ribbed b8702c"], "trousers": ["wool 232a40"]}},
	"bearer": {"b": "m", "wear": "chuba", "hat": "cap", "beard": 0.3, "dye": {"robe": ["wool 6e2630", "wool 62222c"], "trim": ["ribbed d29a2c"], "sash": ["silk c49234"], "hat": ["felt 2a2024"], "band": ["ribbed d29a2c"], "trousers": ["wool 2a2024"]}},
	"domeman": {"b": "", "wear": "chuba", "hat": "cap", "beard": 0.1, "dye": {"robe": ["wool 1f1d20"], "trim": ["ribbed cfc3ab"], "sash": ["silk cfc3ab"], "hat": ["felt 1f1d20"], "band": ["ribbed cfc3ab"], "trousers": ["wool 1f1d20"]}},
	"cook": {"b": "", "wear": "work", "hat": "kerchief", "beard": 0.25, "old": 0.2, "dye": {"robe": ["wool b88c42", "linen d0b98a", "wool 94692f", "linen c6a050", "wool a3552c"], "trim": ["ribbed 8a2f1c"], "under": ["linen a8501c", "linen 5c6a3c", "linen cbb892"], "apron": ["linen e0d6bd 0.9", "linen 2f6a7a 0.7", "linen cdbb94 1.0", "linen 8a8f84 0.8"],
		"hat": ["linen efe6d2", "linen d8a23a", "linen 9c3a24"], "band": ["linen b8462a", "linen 3d5a6a"], "sash": ["linen b8462a", "linen 5a3a24"]}},
	"scullion": {"b": "", "wear": "work", "hat": "kerchief", "beard": 0.05, "size": 0.97, "dye": {"robe": ["linen b09250", "wool 7c5f34", "linen bfae88"], "trim": ["ribbed 7a4a20"], "apron": ["linen 8c7a5c 1.0", "leather 3a2c20 0.5"], "hat": ["linen c0703a", "linen b9a57e", "linen 5c6a4a"], "band": ["linen 7a4a20"], "sash": ["linen 7a4a2c"]}},
	"maid.grey": {"b": "f", "wear": "maid", "hat": "kerchief", "old": 0.4, "dye": {"robe": ["wool 565b66", "wool 494e5a", "wool 62666f"], "trim": ["ribbed 9a9c9e"], "apron": ["linen cbc6ba", "linen bfb9ac"], "edge": ["wool 2f3a5a"], "sash": ["wool 2f3a5a"], "hat": ["linen cbc6ba", "linen 565b66"], "iron": ["metal c4c6c6"]}},
	"maid": {"b": "f", "wear": "maid", "hat": "kerchief", "old": 0.2, "dye": {"robe": ["wool 6c3235", "wool 5c2a30", "wool 7a413c"], "trim": ["ribbed b08a45"], "apron": ["awayo ffffff", "kilim ffffff", "kilim d8d0c4"], "edge": ["wool 5a1f3a"], "sash": ["wool 1f6a70"],
		"hat": ["linen e0d2b8", "linen 7a2c34", "linen b58c44", "linen 3a5478"], "band": ["linen 4a1c26"]}},
	# (two houses here pay their own people, and nobody is to take them for the palace's: the Envoys' in indigo, the Valide's in sea green)
	"maid.env": {"b": "f", "wear": "maid", "hat": "kerchief", "old": 0.3, "dye": {"robe": ["wool 293556", "wool 232d4c", "wool 323f5e"], "trim": ["ribbed c8b27a"], "apron": ["linen c9bd9f", "linen b9ad92"], "edge": ["wool 8a5a22"], "sash": ["linen b5792c"],
		"hat": ["linen d8c49a", "linen 2f3f6c", "linen b5792c"], "band": ["ribbed 1f2a4c"]}},
	"maid.val": {"b": "f", "wear": "maid", "hat": "kerchief", "old": 0.4, "dye": {"robe": ["wool 1f5a50", "wool 2a6658", "wool 1c4e4c"], "trim": ["ribbed b9a878"], "apron": ["reedplum ffffff", "linen cdbfa2", "reedsea ffffff"], "edge": ["wool 4a2348"], "sash": ["silk 7a3a5a"],
		"hat": ["muslin d8ccb4", "linen 6a4a72", "linen 2a6658"], "band": ["ribbed 4a2348"]}},
	"laundress": {"b": "f", "wear": "work", "hat": "kerchief", "old": 0.2, "dye": {"robe": ["linen 3c6494", "linen 4a789c", "linen 33527e"], "trim": ["ribbed e0d6bd"], "apron": ["linen e4dac2", "linen cfc09a"], "hat": ["linen efe6d2", "linen 2f62a8"], "band": ["linen c9642a"], "sash": ["linen c9642a"]}},
	"gardener": {"b": "", "wear": "work", "hat": "brim", "beard": 0.35, "old": 0.4, "dye": {"robe": ["wool 4c6c3a", "wool 647c3a", "wool 3c6048", "linen 84904a"], "trim": ["ribbed c89a3a"], "apron": ["leather 4a3420", "leather 3a2a1c", "linen 5e5a48"], "hat": ["felt c0a060", "felt 8a5a2c", "felt a88a4a"],
		"band": ["ribbed a83a20"], "sash": ["leather 38271b"]}},
	"waterman": {"b": "", "wear": "work", "hat": "kerchief", "beard": 0.3, "old": 0.3, "dye": {"robe": ["wool 2a6a6e", "wool 34787c"], "trim": ["ribbed 14404a"], "apron": ["leather 211d1b"], "hat": ["wool 14404a"], "band": ["wool d8a23a"], "sash": ["leather 211d1b"]}},
	"keeper": {"b": "f", "wear": "work", "hat": "cap", "old": 1.0, "face": ["f_bronze"], "dye": {"robe": ["wool 28487a"], "trim": ["ribbed 6ab0b8"], "apron": ["leather 1d1a19"], "hat": ["felt 14305a"], "band": ["ribbed 6ab0b8"], "sash": ["leather 211d1b"]}},
	"lampman": {"b": "", "wear": "work", "hat": "cap", "beard": 0.2, "old": 0.3, "dye": {"robe": ["wool 4c3a66", "wool 584470"], "trim": ["ribbed d8a030"], "apron": ["leather 2a211b"], "hat": ["felt 34283f"], "band": ["ribbed d8a030"], "sash": ["leather 2a211b"]}},
	"stable": {"b": "", "wear": "work", "hat": "cap", "beard": 0.4, "old": 0.3, "dye": {"robe": ["wool a0602c", "wool 8c5026"], "trim": ["ribbed 4a2a18"], "apron": ["leather 4a3420"], "hat": ["felt 6a3a1c"], "band": ["ribbed d8b04a"], "sash": ["leather 38271b"]}},
	"guard": {"b": "", "wear": "guard", "hat": "helmet", "beard": 0.5, "old": 0.15, "dye": {"robe": ["quilted 8a2418"], "trim": ["ribbed c49a3c"], "plate": ["mirrored ffffff"], "sash": ["wool 1f5f7a"], "hat": ["steel 6a6660"], "band": ["steel 8a6a3a"], "veil": ["mail 6b6966"], "mail": ["mail 6b6966"],
		"trousers": ["wool 2a3f78"], "leather": ["leather 2e2119"], "metal": ["metal 6c675e"]}},
	"groom": {"b": "m", "wear": "chuba", "hat": "fur", "beard": 0.5, "dye": {"robe": ["wool 8c5026", "wool 7a4422"], "trim": ["ribbed d8b04a"], "sash": ["leather 38271b"], "hat": ["felt 7a3a1c"], "band": ["astrakhan 2a2018"], "fur": ["astrakhan 2a2018"]}},
	"monk": {"b": "", "wear": "monk", "hat": "", "beard": 0.0, "face": ["base_m"], "facef": ["f_bone"], "old": 0.4, "dye": {"robe": ["wool 5a4a38", "wool 4f4334"], "mantle": ["wool 8a3224", "wool b0682c", "wool b88e38", "wool 40683e", "wool 2c666a", "wool 34507e", "wool 543a6c", "wool d8ceb4"],
		"sash": ["wool 46331f"], "boots": ["leather 3d2b1e"]}},
	"dreamer": {"b": "", "wear": "monk", "hat": "", "beard": 0.0, "face": ["base_m"], "facef": ["f_bone"], "old": 0.3, "dye": {"robe": ["linen 33456b", "linen 41597f", "linen 2b3a5c"], "mantle": ["wool 1f2f55", "wool 2a4169"], "sash": ["wool a9a48f"]}},
	"abbot": {"b": "m", "wear": "monk", "hat": "", "beard": 0.0, "face": ["base_m"], "old": 1.0, "dye": {"robe": ["wool c08a2a"], "mantle": ["damask 8a2a20"], "sash": ["wool 46331f"]}},
	"historian": {"b": "m", "wear": "monk", "hat": "", "beard": 0.0, "face": ["base_m"], "dye": {"robe": ["wool 7a4a20"], "mantle": ["wool d0781f"], "sash": ["wool 7a4a20"]}},
	"physician": {"b": "", "wear": "vest", "hat": "turban", "beard": 1.0, "old": 0.8, "dye": {"robe": ["wool e0d8c4"], "coat": ["wool 1f6a50"], "trim": ["ribbed 8fbcae"], "sash": ["linen cfc09a"], "hat": ["muslin e8dfca"], "band": ["felt 1f6a50"]}},
	"astronomer": {"b": "m", "wear": "robe", "hat": "turban", "beard": 1.0, "long": true, "old": 1.0, "face": ["scout"], "dye": {"robe": ["figured 26356e"], "trim": ["ribbed c8b060"], "sash": ["silk c8b890"], "hat": ["muslin 3a4e86"], "band": ["felt c8b060"]}},
	"iceward": {"b": "m", "wear": "coat", "hat": "fur", "beard": 1.0, "old": 1.0, "face": ["bone"], "dye": {"robe": ["felt 8a9aa0"], "coat": ["felt 3a5a78"], "trim": ["ribbed 9ab0b8"], "fur": ["sable a89a88"], "sash": ["leather 38271b"], "hat": ["felt 3a5a78"], "band": ["sable a89a88"]}},
	"envoy": {"b": "", "wear": "coat", "hat": "turban", "beard": 0.7, "old": 0.5, "dye": {"robe": ["scrolls ffffff"], "coat": ["velvet 42225c"], "trim": ["brocade 9a5aa0"], "fur": ["astrakhan 201a20"], "sash": ["silk c8922a"], "hat": ["silk 6a2f82"], "band": ["brocade c8922a"]}},
	# (from Dalab: the green of whoever lives on light; white, gold on the head, and red where it is holy. From Voth: ash over brown, and the purple out of their blood-reed. LORE.md 6.1, 6.12)
	"dalab": {"b": "", "wear": "robe", "hat": "cap", "beard": 0.0, "old": 0.3, "skin": ["8b9878", "727f62", "9da78a", "5f6c52"], "dye": {"robe": ["linen d9cfb6", "damask d6ccb4"], "trim": ["brocade 8a1f1a"], "sash": ["silk 8a1f1a", "silk b5822c"], "hat": ["brocade c79a38"], "band": ["ribbed 8a1f1a"], "boots": ["leather 7a5a34"]}},
	"voth": {"b": "", "wear": "coat", "hat": "turban", "beard": 0.7, "old": 0.4, "skin": ["857669", "6e6158", "9a8c82", "5a4f49"], "dye": {"robe": ["damask 3a1c4e", "damask 2c1a3c"], "coat": ["velvet 3a2050", "velvet 2a1a3e", "velvet 4c2850"], "trim": ["brocade b9b2a4"],
		"fur": ["astrakhan 8b8579"], "sash": ["silk b9b2a4", "silk 8a5a1c"], "hat": ["muslin cdc6b8", "silk 42225c"], "band": ["velvet 42225c", "brocade b9b2a4"]}},
	"merchant": {"b": "", "wear": "coat", "hat": "fur", "beard": 0.8, "old": 0.5, "dye": {"robe": ["cloudgold ffffff", "damask 8a5a20"], "coat": ["velvet 5a2a18", "wool 24464a", "velvet 3a3a1c"], "trim": ["brocade c49a3c"], "sash": ["silk c8922a"],
		"fur": ["sable 2a2018", "sable 4a3420"], "hat": ["velvet 7a2a1c", "velvet 2f4a4a"], "band": ["brocade c8922a"]}},
	"envoy.iron": {"b": "", "wear": "vest", "hat": "", "beard": 0.5, "old": 0.4, "dye": {"robe": ["wool 6d6f66"], "coat": ["wool 3c4340"], "trim": ["ribbed 2c302e"], "sash": ["leather 7a2418"]}},
	"envoy.yuni": {"b": "", "wear": "robe", "hat": "turban", "beard": 0.5, "old": 0.4, "dye": {"robe": ["cloudblue ffffff", "damask b8883a"], "trim": ["ribbed e0c070"], "sash": ["silk a83a20"], "hat": ["muslin 2f78b0"], "band": ["felt e0c070"]}},
	"petitioner": {"b": "", "wear": ["chuba", "robe", "vest", "chuba"], "hat": ["fur", "cap", "turban", "brim", "kerchief", ""], "beard": 0.5, "old": 0.45, "dye": {"robe": EARTHS, "coat": EARTHS, "trim": ["ribbed c08a3a", "ribbed 8a2f22", "ribbed 2f4f8a"], "sash": ["reedmadder ffffff", "linen d0c098", "wool 2c626a", "leather 38271b", "reedplum ffffff"],
		"hat": ["felt 6a4a30", "felt 8a3a20", "felt 2f3f5a", "linen d0b070"], "band": ["astrakhan 2a2018", "ribbed a83a20", "ribbed c08a3a"]}},
	"countrywoman": {"b": "f", "wear": ["maid", "chuba", "robe"], "hat": ["kerchief", "brim", "long", ""], "old": 0.5, "dye": {"robe": EARTHS, "trim": ["ribbed c08a3a", "ribbed a8264a"], "apron": ["awayo ffffff", "kilim ffffff"], "edge": ["wool 5a1f3a"], "sash": ["reedsea ffffff", "linen d0c098", "reedmadder ffffff"],
		"hat": ["felt 5a3a28", "linen d8a23a", "felt 7a2430"], "band": ["ribbed a8264a"], "veil": ["linen c8747a", "linen d8b870"]}},
	# (whoever walks up to the palace to look at the water has put on the good coat for it)
	"towns": {"b": "", "wear": ["gown", "robe", "vest", "maid"], "wearm": ["robe", "vest", "chuba"], "hat": ["turban", "cap", "kerchief", "cap", ""], "beard": 0.55, "old": 0.35, "dye": {"robe": ["wool 9a2f3c", "wool 1f6a70", "reedplum ffffff", "wool b88a2c", "reedsea ffffff", "wool 3a4a8c", "cloudred ffffff", "wool 4a6a34"],
		"coat": ["wool 26406e", "cloudgold ffffff", "wool 7a2a30", "cloudgreen ffffff", "wool 205a54"], "trim": ["ribbed d8a83a", "ribbed e0d0a8", "ribbed 8a2f22"], "sash": ["silk d8a030", "reedmadder ffffff", "silk 1f7a78", "silk a8264a"], "apron": ["awayo ffffff", "kilim ffffff"], "edge": ["wool 5a1f3a"],
		"hat": ["muslin e0d4b8", "felt 7a2430", "muslin c98a2a", "felt 23407a", "muslin 8fbcae"], "band": ["ribbed d8a83a", "felt 7a1f2a", "felt 2f6a3c"], "veil": ["muslin e8d8b8", "linen c8747a"]}},
	# (and whoever has been sent for has borrowed the best one in the street)
	"caller": {"b": "", "wear": ["gown", "robe", "vest"], "wearm": ["coat", "robe", "vest", "chuba"], "hat": ["turban", "fur", "cap", "turban", "kerchief", "brim"], "beard": 0.6, "old": 0.5, "dye": {"robe": ["reedsea ffffff", "damask 7a2a30", "cloudgold ffffff", "damask 2a3f6a", "reedplum ffffff", "damask 3a5a4a", "cloudblue ffffff", "reedmadder ffffff"],
		"coat": ["velvet 1f3a44", "scrolls ffffff", "velvet 4a1a22", "wool 2a2630", "cloudgreen ffffff", "wool 5a3a22"], "trim": ["brocade b08a3a", "ribbed c8a85a", "ribbed 2f4f8a"], "fur": ["sable 3a2a1f", "astrakhan 2a2018"], "sash": ["silk c8922a", "silk 1f7a78", "reedmadder ffffff", "silk 7a5a8a"], "edge": ["wool 5a1f3a"],
		"hat": ["muslin c98a2a", "felt 3a2a24", "muslin e0d4b8", "silk 8a3a4a", "felt 23407a"], "band": ["ribbed d8a83a", "astrakhan 2a2018", "ribbed a83a20"], "veil": ["muslin e8d8b8", "muslin 8fbcae"]}},
	"valide": {"b": "f", "wear": "robe", "hat": "long", "old": 1.0, "face": ["f_bronze"], "dye": {"robe": ["velvet 3a1c42"], "trim": ["ribbed a89058"], "sash": ["silk 7a5a8a"], "veil": ["muslin d8ccb4"], "band": ["ribbed cfc3ab"], "hat": ["muslin cfc6b4"]}},
	"consort": {"b": "f", "wear": ["gown", "vest"], "hat": ["cap", "veil"], "old": 0.0, "dye": {"robe": ["cloudred ffffff", "damask d8c49a", "cloudgold ffffff", "damask 5c3262"], "coat": ["velvet 6a1a26", "velvet 244a6a", "velvet 1c4c44", "mosaic ffffff"], "trim": ["brocade c49a3c", "ribbed c8b88a"],
		"sash": ["silk e0a02c", "silk c0406a"], "hat": ["velvet 6a1424", "velvet 1f3f6a"], "band": ["brocade d8a030"], "veil": ["muslin e8d8b8", "muslin d89a80"], "fur": ["sable 2a1d16"]}},
	"lady": {"b": "f", "wear": ["gown", "robe", "vest"], "hat": ["veil", "cap", ""], "old": 0.25, "dye": {"robe": ["cloudgreen ffffff", "damask 4a8c78", "reedplum ffffff", "silk c49a48", "cloudblue ffffff", "damask 6a4076"], "coat": ["velvet 5a2852", "velvet 245448", "velvet 7a3c24"], "trim": ["brocade c49a3c", "ribbed e0c890"], "sash": ["silk e0b040", "silk a8264a"],
		"hat": ["velvet 6a2460", "velvet 8a3a1c"], "band": ["ribbed d8b050"], "veil": ["muslin e8d8b8", "muslin d89aa0"]}},
	"musician": {"b": "", "wear": "gown", "wearm": "robe", "hat": ["", "cap"], "old": 0.1, "beard": 0.2, "dye": {"robe": ["reedplum ffffff", "cloudgold ffffff", "reedsea ffffff", "reedmadder ffffff"], "trim": ["ribbed d8c070"], "sash": ["silk e0b040"], "hat": ["velvet 3a1f4a"], "band": ["ribbed d8c070"]}},
	"prince": {"b": "m", "wear": "chuba", "hat": "cap", "beard": 0.0, "size": [0.82, 0.74, 0.64], "dye": {"robe": ["cloudblue ffffff", "cloudgreen ffffff", "reedplum ffffff"], "trim": ["brocade c49a3c"], "sash": ["silk d8a030"], "hat": ["velvet 5a1f3a"], "band": ["brocade d8a030"]}},
	"litterman": {"b": "m", "wear": "chuba", "hat": "cap", "beard": 0.0, "size": 1.04, "dye": {"robe": ["wool 1c1b22"], "trim": ["ribbed b5822c"], "sash": ["silk a3231a"], "hat": ["felt 1c1b22"], "band": ["ribbed b5822c"], "trousers": ["wool 2a2624"]}},
	"bather": {"b": "", "wear": "bath", "hat": "", "beard": 0.4, "old": 0.3, "dye": {"robe": ["linen d8cdb4", "linen c98a3a", "linen 2f7f86", "linen a83a3a"], "trim": ["ribbed 74301f", "ribbed 23408a", "ribbed c89a3a"], "under": ["linen d8cdb4", "linen cabd9f", "linen d2c4a6"], "boots": ["wood 5a4028"]}},
	"child": {"b": "", "wear": "chuba", "hat": ["cap", ""], "beard": 0.0, "size": [0.66, 0.72, 0.60, 0.78], "dye": {"robe": EARTHS, "trim": ["ribbed c08a3a", "ribbed a8264a"], "sash": ["reedmadder ffffff", "wool 2c5a62"], "hat": ["felt 8a3a20", "felt 2f4f8a"], "band": ["ribbed c08a3a"]}},
}

const SKIN := ["bf9470", "a87c58", "946a48", "7c5636"]
const HAIR := ["110e0c", "1d1713", "2d231b", "17120f"]
const OLD := ["8a847c", "6a645d", "a9a39a"]
## what a movement puts into one's hands
const HELD := {"spear": "spear", "sweep": "broom", "stir": "ladle", "lamp": "lamp", "water": "jug", "read": "book", "study": "book", "write": "pen", "scribe": "pen", "rub": "ewer", "sitdrink": "cup", "tray": "tray", "bear": "tray", "sup": "cup", "sack": "sack", "basket": "basket", "kora": "wheel", "give": "scroll", "beat": "beater", "strike": "ash", "sight": "astrolabe", "paint": "brush",
	"scour": "scrubber", "tend": "wiper", "patch": "mending", "jot": "slate", "tally": "cord", "con": "book", "sew": "sewing"}


static func _pick(v: Variant, r: float) -> Variant:
	return (v as Array)[int(r * (v as Array).size()) % (v as Array).size()] if v is Array else v


static func _dye(s: String, k: float) -> Array:
	# (a dye has gone into wool, and wool has a colour of its own)
	var c := Color(s.get_slice(" ", 1)).srgb_to_linear()
	var l := c.get_luminance()
	var of := s.get_slice(" ", 0)
	c = Color(l, l * 0.94, l * 0.84).lerp(c, 0.80 if of in ["wool", "felt", "linen", "quilted"] else 0.92)      # (and silk has none)
	return [Color(c.r * (0.86 + k * 0.6), c.g * (0.86 + k), c.b * (0.86 + k * 0.8)), of, float(s.get_slice(" ", 2))]      # (a third word: how much of the day's work is on it)


## (what a patterned cloth is dyed with is white; and what goes with it is matched to what one sees: the mean of its picture)
const SEEN := {"wheels": "886f50", "scrolls": "695142", "awayo": "6b4f46", "kilim": "6c5443", "mirrored": "766757", "cloudred": "8c5f4b", "cloudgold": "b78749", "cloudblue": "63586e", "cloudgreen": "616553", "reedplum": "8a6f6a", "reedmadder": "845c4c", "reedsea": "6a7068", "mosaic": "8d7a68"}


## the n-th of a kind; sex "m"/"f" where the house's books say so
static func look(kind: String, n := 0, sex := "", age := -1.0) -> Dictionary:
	var K: Dictionary = KINDS.get(kind, KINDS["petitioner"])
	var g := RandomNumberGenerator.new()
	g.seed = hash([kind, n, 7])
	for i in 3:
		g.randf()
	var b: String = K["b"]
	if b == "":
		b = sex if sex != "" else ("m" if g.randf() < 0.55 else "f")
	var boy := kind in ["child", "prince"] and b == "m"
	if kind in ["child", "prince"]:      # (children are drawn out of the women's pieces, boys and girls: cd_folk.gd body "c")
		b = "c"
	var f := b != "m" and b != "s"
	var faces: Array = K.get("facef" if f and K.has("facef") else "face", [])
	if faces.is_empty() or str(faces[0]).begins_with("f_") != f:
		faces = ["f_scout", "f_bronze", "f_bone"] if f else ["bronze", "scout", "bone", "bronze", "scout"]
	var o := {"kind": kind, "n": n, "b": b, "face": faces[(n + (absi(hash(kind)) if f else 0)) % faces.size()] if faces.size() < 4 else faces[(n * 2 + int(g.randf() * 2.0)) % faces.size()]}
	o["wear"] = _pick(K.get("wearm", K["wear"]) if not f else K["wear"], g.randf())
	o["hat"] = _pick(K.get("hat", ""), g.randf()) if not boy else "cap"
	var grey: bool = g.randf() < float(K.get("old", 0.0)) if age < 0.0 else age > 52.0
	o["beard"] = ""
	if not f and g.randf() < float(K.get("beard", 0.0)):
		o["beard"] = "long_beard" if K.get("long", false) else ("beard" if grey or g.randf() < 0.4 else "short_beard")
		if o["face"] == "bone" and o["beard"] != "long_beard":      # (he has one already, painted on him: the other hung out under it)
			o["beard"] = ""
	var z: Variant = K.get("size", 1.0)
	o["size"] = float((z as Array)[n % (z as Array).size()] if z is Array else z) * (1.0 + (g.randf() - 0.5) * (0.0 if kind == "sultan" else 0.07))
	var dye := {}
	for s: String in COMMON:
		dye[s] = _dye(_pick(COMMON[s], g.randf()), (g.randf() - 0.5) * 0.10)
	var same := g.randf()
	for s: String in K["dye"]:
		var c: Array = (K["dye"] as Dictionary)[s]
		# (a kind with its colours in order wears them in order: the four officers, the eight Orders, the two consorts)
		var in_order: bool = kind in ["officer", "monk", "consort", "prince"] and s in ["coat", "mantle", "robe"] and c.size() > 2 or kind in ["cook", "scullion", "maid", "maid.env", "maid.val", "laundress", "gardener", "waterman"] and c.size() > 1      # (nor are two neighbours at the same bench dressed alike)
		dye[s] = _dye(c[n % c.size()] if in_order else _pick(c, same if s in ["robe", "trim"] else g.randf()), (g.randf() - 0.5) * 0.12)
	# (a border is a shade of the coat it is on, not a line drawn round it; the linen has been washed with the rest)
	for q: Array in [["trim", "robe", 0.45], ["band", "hat", 0.40], ["shirt", "robe", 0.40], ["sash", "robe", 0.18]]:
		if (K["dye"] as Dictionary).has(q[1]):
			var to: Color = dye[q[1]][0]
			if SEEN.has(dye[q[1]][1]):
				to = to * Color(SEEN[dye[q[1]][1]]).srgb_to_linear()
			dye[q[0]][0] = (dye[q[0]][0] as Color).lerp(to, q[2])
	if o["wear"] == "vest":      # (a waistcoat is bound in what the robes of its kind are bound in; an apron has an edge of its own)
		dye["edge"] = dye["trim"]
	var sk := Color(SKIN[int(g.randf() * 3.4) % 4]).lerp(Color(SKIN[1]), g.randf() * 0.5).srgb_to_linear()
	if K.has("skin"):      # (who has come a long way)
		var own: Array = K["skin"]
		sk = Color(str(own[n % own.size()])).lerp(Color(str(own[(n + 1) % own.size()])), g.randf() * 0.4).srgb_to_linear()
	dye["skin"] = [sk, "plain"]
	dye["face"] = [sk, "plain"]
	# (the women's faces that there are are none of them old: a little ash in their hair, no more)
	dye["hair"] = [Color((OLD[int(g.randf() * 3.0) % 3] if not f else "4a4540") if grey else HAIR[int(g.randf() * 4.0) % 4]).srgb_to_linear(), "hair"]
	o["dye"] = dye
	o["old"] = grey
	# (some are thin, some are not; and whoever stands at a kettle all day is less often thin)
	o["girth"] = 1.0 if kind in ["sultan", "consort", "lady", "dreamer", "abbot"] else clampf(1.0 + (g.randf() + g.randf() - 1.0) * (0.13 if kind not in ["child", "prince"] else 0.05) + (0.045 if kind in ["cook", "officer", "towns"] else 0.0), 0.92, 1.13)
	if K.get("staff", false):
		o["staff"] = true
	return o


static func held(look_: Dictionary, move: String) -> String:
	var h: String = HELD.get(move, "")
	return "staff" if h == "spear" and look_.get("staff", false) else h
