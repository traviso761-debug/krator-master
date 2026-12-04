import os, sys, json
sys.stdout.reconfigure(encoding='utf-8')

with open(r'C:\Users\travi\Documents\krator-master\tools\trades_census.json', 'r', encoding='utf-8') as f:
    census = json.load(f)

with open(r'C:\Users\travi\Documents\krator-master\core\audio\data\clips.json', 'r', encoding='utf-8') as f:
    cat_clips = json.load(f)['clips']

SFX_DIR = r'C:\Users\travi\AppData\Local\Temp\claude\C--Users-travi-Documents-krator-master\e0c2b6a0-b97c-4f79-8bc3-442cdf482246\scratchpad\hyperjungle-sounds\game-sfx'
sfx_files = []
for root, dirs, files in os.walk(SFX_DIR):
    for fn in files:
        if fn.endswith(('.mp3', '.ogg', '.wav', '.flac')):
            sfx_files.append((os.path.basename(root), fn, os.path.join(root, fn)))

print(f"Total census trades: {len(census)}")
print(f"Total catalogue clips: {len(cat_clips)}")
print(f"Total game-sfx files: {len(sfx_files)}")

# Map trades to sound requirements
trade_keywords = {
    "bakers": ["oven", "fire", "crackle", "flame", "bread", "wood"],
    "butchers": ["knife", "slash", "cleaver", "chop", "axe", "meat"],
    "weavers and dyers": ["cloth", "rustle", "loom", "water", "splash", "foley"],
    "brewers": ["bubble", "liquid", "pour", "tavern", "vat", "gurgle"],
    "tanners": ["leather", "scrape", "water", "mud", "vat"],
    "shipwrights and boatbuilders": ["hammer", "wood", "creak", "saw", "boat", "timber"],
    "innkeepers and grooms": ["horse", "whinny", "stable", "backpack", "snort", "trot"],
    "town guard": ["cleats", "armor", "sword", "parry", "gate", "lock"],
    "coast guard": ["surf", "boat", "horn", "cannon", "bell", "ocean"],
    "temple priests and servants": ["bell", "chant", "singing-bowl", "gong", "prayer"],
    "shrine keepers": ["bell", "singing-bowl", "chime", "wind", "chant"],
    "shopkeepers and assistants": ["coin", "click", "counter", "door", "shelf"],
    "smiths and craftsmen": ["anvil", "smithing", "forge", "quench", "hammer"],
    "innkeepers and servers": ["tavern", "murmur", "lute", "oud", "cheer", "cup"],
    "porters and warehousemen": ["bag", "duffle", "lift", "drop", "crate", "box", "ratchet"],
    "industrial workers": ["gear", "drill", "hydraulic", "compressor", "lathe", "machine"],
    "power-house stokers and engineers": ["generator", "furnace", "fire", "steam", "switch", "relay"],
    "household service": ["footstep", "door", "hatch", "squeak", "broom"],
    "soldiers": ["marching", "cleats", "rifle", "cannon", "broadsword", "armor"],
    "teachers and scholars": ["scroll", "paper", "keystroke", "terminal", "page"],
    "guild officers and clerks": ["keystroke", "click", "switch", "coin", "lock"],
    "customs officers and clerks": ["gate", "hatch", "lock", "crate", "box"],
    "healers and nurses": ["breath", "tube", "liquid", "gasp", "healing", "drip"],
    "priests and undertakers": ["bell", "stone", "crypt", "gate", "tomb", "chant"],
    "lighthouse keepers": ["ocean", "surf", "foghorn", "horn", "gale", "wind"],
    "dockers and stevedores": ["boat", "loading", "rigging", "crate", "water", "duffle"],
    "river bargemen and quay hands": ["oar", "rowing", "boat", "water", "dock"],
    "fishers": ["splash", "water", "net", "boat", "caiman", "shore"],
    "market traders": ["market", "bazaar", "coin", "chatter", "crowd"],
    "farmhands and ploughmen": ["cattle", "bison", "aurochs", "dirt", "footstep"],
    "chinampa growers": ["water", "mud", "splash", "reed", "drip"],
    "orchardmen": ["leaves", "boots", "dirt", "fruit", "branch"],
    "miners": ["pickaxe", "hammer", "rock", "stone", "debris", "drop"],
    "quarrymen and masons": ["stone", "crypt", "drop", "hammer", "masonry"],
    "granary keepers and millers": ["mill", "gear", "cog", "ratchet", "wheel"],
    "beetle herders": ["chitter", "insect", "click", "carapace", "mandible"],
    "dairymen": ["cow", "moo", "cattle", "bucket", "milk"],
    "swineherds and duck keepers": ["pig", "oink", "duck", "waterfowl", "quack"],
    "mushroom growers": ["drip", "cavern", "water", "subterranean", "spore"],
    "envoys and embassy staff": ["door", "gate", "footstep", "court"],
    "ferrymen": ["oar", "rowing", "bell", "splash", "boat"],
    "elephant bug handlers and station hands": ["chitter", "beast", "growl", "harness", "snort"],
    "monks and lay brothers": ["chant", "gyuto", "kargyraa", "sygyt", "singing-bowl"],
    "palace and canton staffs": ["gate", "bulkhead", "cleats", "broadsword", "parry"]
}

coverage_report = []
for entry in census:
    trade = entry['trade']
    voth_bldg = entry.get('voth', '')
    kws = trade_keywords.get(trade, [])
    
    # Find matching clips in catalog or game-sfx
    matches = []
    for c in cat_clips:
        c_text = f"{c.get('id','')} {c.get('title','')} {' '.join(c.get('tags',[]))} {c.get('notes','')}".lower()
        if any(k in c_text for k in kws):
            matches.append((c.get('id'), c.get('title'), c.get('file')))
            
    for cat, fn, path in sfx_files:
        fn_text = f"{cat} {fn}".lower()
        if any(k in fn_text for k in kws):
            matches.append((fn, fn, path))
            
    # Deduplicate matches by name
    unique_matches = []
    seen = set()
    for mid, mtitle, mfile in matches:
        if mtitle not in seen:
            seen.add(mtitle)
            unique_matches.append((mid, mtitle, mfile))
            
    coverage_report.append({
        "trade": trade,
        "building": voth_bldg,
        "keywords": kws,
        "match_count": len(unique_matches),
        "matches": unique_matches[:4]
    })

print(f"\nChecked all {len(coverage_report)} trades:")
zero_matches = [r for r in coverage_report if r['match_count'] == 0]
print(f"Trades with at least 1 sound: {len(coverage_report) - len(zero_matches)} / {len(coverage_report)}")
print(f"Trades with 0 sounds: {len(zero_matches)}")

if zero_matches:
    for z in zero_matches:
        print("  ZERO MATCH:", z['trade'])
else:
    print("ALL 44 TRADES HAVE AT LEAST ONE MATCHING SOUND EFFECT!")
