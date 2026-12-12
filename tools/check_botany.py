#!/usr/bin/env python3
"""Audit and census of Krator botanical species across all JS and Godot biomes.

Reads species and harvest definitions (HV(wood, edible, medicinal, notes, fruit),
SPECIES / PLANTS arrays & maps, PK helpers, station overlays, and Godot-native
elaborations in biomes/godot_native_flora.json), validates harvest signatures,
categorizes utilitarian roles (medicinal, reagent, fuel, food, and 11
miscellaneous craft domains), and synchronizes with biomes/botany_census.json.

Usage:
    python3 tools/check_botany.py --check          # verify census is up to date (used by test_all.py)
    python3 tools/check_botany.py --update         # regenerate/update biomes/botany_census.json
    python3 tools/check_botany.py biomes/<biome>   # audit single biome and sync to census
    python3 tools/check_botany.py --all            # print full census statistics
"""
import glob, json, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CENSUS_PATH = os.path.join(ROOT, 'biomes', 'botany_census.json')
GODOT_FLORA_PATH = os.path.join(ROOT, 'biomes', 'godot_native_flora.json')

# Classification keywords for utilitarian domains
MISC_KEYWORDS = {
    'textiles_cordage': [
        'fiber', 'fibre', 'cord', 'cordage', 'rope', 'thread', 'twine', 'yarn',
        'spinning', 'bast', 'cloth', 'fabric', 'textile', 'silk', 'stuffing',
        'padding', 'quilt', 'wicks', 'matting', 'string', 'bowstring'
    ],
    'weaving_thatch_paper': [
        'thatch', 'mat', 'mats', 'woven', 'weave', 'weaving', 'basket', 'baskets',
        'wicker', 'withies', 'wattle', 'screens', 'partitions', 'paper', 'scroll',
        'parchment', 'rafter', 'roofing'
    ],
    'dyes_pigments': [
        'dye', 'dyes', 'dyestuff', 'pigment', 'ink', 'inks', 'stain', 'stains',
        'colorant', 'paint', 'paints', 'ochre', 'wash', 'tincture', 'lake'
    ],
    'adhesives_resins': [
        'gum', 'gums', 'pitch', 'tar', 'resin', 'resins', 'latex', 'sap',
        'adhesive', 'glue', 'caulk', 'caulking', 'sealant', 'varnish', 'lacquer'
    ],
    'tannins_leather': [
        'tannin', 'tannins', 'tanbark', 'tanning', 'currying', 'leather', 'hide',
        'cure hides', 'gall', 'galls', 'iron gall', 'net preservative'
    ],
    'woodcraft_weapons': [
        'timber', 'woodcraft', 'carving', 'turnery', 'turned work', 'joinery',
        'cabinet', 'instrument', 'lute', 'violin', 'bow', 'bows', 'warbow',
        'shaft', 'shafts', 'arrow', 'lance', 'spear', 'staff', 'handle', 'haft',
        'fireproof', 'planking', 'dugout', 'frame'
    ],
    'bioluminescence': [
        'glow', 'glows', 'glowing', 'bioluminescent', 'lantern', 'lamp', 'illumination',
        'light', 'marker', 'shining', 'phosphor'
    ],
    'metallophytes_mining': [
        'hyperaccumulator', 'bio-ore', 'nickel', 'copper', 'chalcopyrite',
        'indicator', 'prospecting', 'accumulator', 'ore tell'
    ],
    'hygiene_sunscreen': [
        'soap', 'sunscreen', 'repellent', 'sponge', 'loofah', 'insect', 'cleanser',
        'powder', 'wash', 'bath', 'pykrete', 'insulation', 'sphagnum'
    ],
    'water_reservoir': [
        'reservoir', 'canteen', 'water tank', 'holding water', 'cistern',
        'drinking water', 'rainwater cup'
    ],
    'chronometer_marker': [
        'calendar', 'fire calendar', 'clock', 'chronometer', 'sacred', 'marker',
        'boundary', 'taboo', 'omen', 'monastic regulator'
    ]
}

FUEL_KEYWORDS = ['fuel', 'firewood', 'charcoal', 'resin', 'tinder', 'wick', 'burn', 'torch']
REAGENT_KEYWORDS = ['reagent', 'alchemical', 'flux', 'catalyst', 'extract']

FLORA_FILE_TOKENS = [
    'species', 'floor', 'dressing', 'plants', 'trees',
    'life', 'lung-data', 'copperglacier', 'savage', 'north',
    'cauldron', 'painted-bloom', 'treeline', 'pillars', 'rainwall',
    'tableland', 'coast', 'savrim', 'halo', 'forest', 'steppe',
    'flora', 'conifers', 'ordeal', 'shumar', 'ranges'
]

# Abiotic rock/zone keys and tree sub-part inspector labels excluded from species counts
EXCLUDED_KEYS = {
    'stones', 'boulder', 'stone', 'phboulder', 'phstone', 'fernfrond', 'seam',
    'pad_sprouts', 'pad_sprouts_young_lattice_oaks',
    'bead_cone_buttons',
    'fellfield_stones', 'fellfield_stones_the_shattered_megabreccia_of_the_crest',
    'whorl_bristles', 'whorl_bristles_the_whorl_column',
    'bristle_crown', 'bristle_crown_the_bottle_brush',
    'cup_pads', 'cup_pads_the_lattice_oak',
    'parasol_fruit', 'parasol_fruit_the_lattice_oak',
    'gold_eggs', 'gold_eggs_on_the_bead_cone',
    'bulb_fruit', 'bulb_fruit_the_pillar_cap',
}


def strip_comments(text):
    def replacer(match):
        s = match.group(0)
        return ' ' if s.startswith('/') else s
    pattern = re.compile(
        r'//.*?$|/\*.*?\*/|\x27(?:\\.|[^\x5c\x27])*\x27|\"(?:\\.|[^\x5c\"])*\"|\`(?:\\.|[^\x5c\`])*\`',
        re.DOTALL | re.MULTILINE
    )
    return re.sub(pattern, replacer, text)


def parse_balanced(text, start_pos, open_ch='(', close_ch=')'):
    depth, start, in_quote, escape = 0, -1, None, False
    i = start_pos
    while i < len(text):
        ch = text[i]
        if escape:
            escape = False
            i += 1
            continue
        if ch == chr(92):
            escape = True
            i += 1
            continue
        if in_quote:
            if ch == in_quote:
                in_quote = None
            i += 1
            continue
        if ch in ('"', "'", '`'):
            in_quote = ch
            i += 1
            continue
        if ch == open_ch:
            if depth == 0:
                start = i + 1
            depth += 1
        elif ch == close_ch:
            depth -= 1
            if depth == 0:
                return text[start:i], i
        i += 1
    return None, len(text)


def split_args(arg_str):
    args, cur, depth, in_quote, escape = [], '', 0, None, False
    for ch in arg_str:
        if escape:
            cur += ch; escape = False; continue
        if ch == chr(92):
            cur += ch; escape = True; continue
        if in_quote:
            cur += ch
            if ch == in_quote: in_quote = None
            continue
        if ch in ('"', "'", '`'):
            in_quote = ch; cur += ch; continue
        if ch in ('(', '[', '{'):
            depth += 1; cur += ch; continue
        if ch in (')', ']', '}'):
            depth -= 1; cur += ch; continue
        if ch == ',' and depth == 0:
            args.append(cur.strip())
            cur = ''
            continue
        cur += ch
    if cur.strip():
        args.append(cur.strip())
    return args


def clean_val(v):
    v = v.strip()
    if (v.startswith("'") and v.endswith("'")) or (v.startswith('"') and v.endswith('"')) or (v.startswith('`') and v.endswith('`')):
        return v[1:-1].replace("\\'", "'").replace('\\"', '"').strip()
    return v


def parse_hv(hv_str, filepath=''):
    args = split_args(hv_str)
    cargs = [clean_val(a) for a in args]
    fp_norm = filepath.replace(os.sep, '/')

    if 'farside' in fp_norm and '50-biome-farside' in fp_norm:
        edible = cargs[0] if len(cargs) > 0 else '[]'
        use = cargs[1] if len(cargs) > 1 else 'none'
        notes = cargs[3] if len(cargs) > 3 else ''
        return {'wood': use, 'edible': edible, 'medicinal': False, 'notes': notes, 'fruit': '', 'reagent': 'none'}
    if 'rheolith' in fp_norm:
        note = cargs[0] if len(cargs) > 0 else ''
        reagent = cargs[1] if len(cargs) > 1 else 'none'
        return {'wood': 'none', 'edible': '[]', 'medicinal': False, 'notes': note, 'fruit': '', 'reagent': reagent}
    if 'outlands' in fp_norm:
        use = cargs[0] if len(cargs) > 0 else 'none'
        edible = cargs[1] if len(cargs) > 1 else '[]'
        notes = cargs[2] if len(cargs) > 2 else ''
        return {'wood': use, 'edible': edible, 'medicinal': False, 'notes': notes, 'fruit': '', 'reagent': 'none'}
    if 'copperglacier' in fp_norm or 'firebliss' in fp_norm:
        use = cargs[0] if len(cargs) > 0 else 'none'
        food = cargs[1] if len(cargs) > 1 else '[]'
        med = cargs[2] if len(cargs) > 2 else 'false'
        note = cargs[3] if len(cargs) > 3 else ''
        return {'wood': use, 'edible': food, 'medicinal': med in ('true', True, '1'), 'notes': note, 'fruit': '', 'reagent': 'none'}

    wood = cargs[0] if len(cargs) > 0 else 'none'
    edible = cargs[1] if len(cargs) > 1 else '[]'
    med = cargs[2] if len(cargs) > 2 else 'false'
    notes = cargs[3] if len(cargs) > 3 else ''
    fruit = cargs[4] if len(cargs) > 4 else ''
    reagent = 'reagent' if fruit == 'reagent' else 'none'

    return {
        'wood': wood,
        'edible': edible,
        'medicinal': med in ('true', True, '1'),
        'notes': notes,
        'fruit': fruit,
        'reagent': reagent
    }


def classify_species(record):
    """Derive medicinal, fuel, reagent, edible and miscellaneous craft flags."""
    h = record.get('harvest') or {}
    notes = (h.get('notes') or '').lower()
    wood = (h.get('wood') or '').lower()
    edible_raw = str(h.get('edible') or '').strip()
    fruit = (h.get('fruit') or '').lower()
    reagent_val = (h.get('reagent') or '').lower()

    # Medicinal
    is_medicinal = bool(h.get('medicinal')) or any(w in notes for w in ['medicine', 'medicinal', 'physic', 'remedy', 'balm', 'healing'])

    # Fuel
    is_fuel = False
    combined_fuel_text = f'{wood} {notes}'
    if any(k in combined_fuel_text for k in FUEL_KEYWORDS) and 'none' not in combined_fuel_text.replace('firewood', '').replace('fuel', ''):
        is_fuel = any(re.search(r'\b' + re.escape(k) + r'\b', combined_fuel_text) for k in FUEL_KEYWORDS)

    # Reagent
    is_reagent = reagent_val == 'reagent' or fruit == 'reagent' or any(k in notes for k in REAGENT_KEYWORDS)

    # Edible
    is_edible = False
    if edible_raw and edible_raw not in ('[]', "['']", '""', "''", 'none', 'false'):
        is_edible = True
    elif any(k in notes for k in ['edible', 'eaten', 'fruit', 'berry', 'staple', 'nut', 'salad', 'tea', 'vegetable', 'grain']):
        is_edible = True

    # Misc domains
    search_text = f'{wood} {notes}'.lower()
    misc_domains = []
    for domain, kws in MISC_KEYWORDS.items():
        if any(re.search(r'\b' + re.escape(k) + r'\b', search_text) for k in kws):
            misc_domains.append(domain)

    return {
        'is_medicinal': is_medicinal,
        'is_fuel': is_fuel,
        'is_reagent': is_reagent,
        'is_edible': is_edible,
        'misc_domains': sorted(misc_domains)
    }


def scan_file(filepath):
    """Extract species and harvest records from a single JS file."""
    rel = os.path.relpath(filepath, ROOT).replace(os.sep, '/')
    parts = rel.split('/')
    biome = parts[1] if len(parts) > 1 else ''
    try:
        with open(filepath, 'r', encoding='utf-8', errors='ignore') as fp:
            text = strip_comments(fp.read())
    except OSError:
        return []

    names_by_key = {}
    file_plants = {}

    for m in re.finditer(r'\{[^{}]*?\b(?:key|id)\s*:\s*[\'"]([\w\-]+)[\'"][^{}]*?\bname\s*:\s*[\'"]([^\'"]+)[\'"]', text):
        names_by_key[m.group(1)] = m.group(2)
    for m in re.finditer(r'\{[^{}]*?\bname\s*:\s*[\'"]([^\'"]+)[\'"][^{}]*?\b(?:key|id)\s*:\s*[\'"]([\w\-]+)[\'"]', text):
        names_by_key[m.group(2)] = m.group(1)
    for m in re.finditer(r'(\b\w+)\s*:\s*PK\(\s*[\'"]([^\'"]+)[\'"]', text):
        names_by_key[m.group(1)] = m.group(2)
    for m in re.finditer(r'(\b\w+)\s*:\s*\{\s*(?:key\s*:\s*[\'"][\w\-]+[\'"]\s*,\s*)?name\s*:\s*[\'"]([^\'"]+)[\'"]', text):
        names_by_key[m.group(1)] = m.group(2)

    def extract_hv_from_obj(obj_content):
        hv = None
        hv_pos = obj_content.find('HV(')
        if hv_pos != -1:
            hv_c, _ = parse_balanced(obj_content, hv_pos, '(', ')')
            if hv_c is not None:
                hv = parse_hv(hv_c, filepath)
        if hv is None:
            tag_pos = obj_content.find('tag(')
            if tag_pos != -1:
                tag_c, _ = parse_balanced(obj_content, tag_pos, '(', ')')
                if tag_c:
                    t_args = split_args(tag_c)
                    h_obj = t_args[1] if len(t_args) > 1 else '{}'
                    wm = re.search(r'(?:wood|use)\s*:\s*[\'"]([^\'"]+)[\'"]', h_obj)
                    wood = wm.group(1) if wm else 'none'
                    em = re.search(r'(?:edible|food)\s*:\s*(\[[^\]]*\])', h_obj)
                    edible = em.group(1) if em else '[]'
                    med = bool(re.search(r'medicinal\s*:\s*true', h_obj))
                    nm2 = re.search(r'notes?\s*:\s*[\'"]((?:\\.|[^\'"])*)[\'"]', h_obj)
                    notes = nm2.group(1).replace("\\'", "'") if nm2 else ''
                    hv = {'wood': wood, 'edible': edible, 'medicinal': med, 'notes': notes, 'fruit': '', 'reagent': 'none'}
        if hv is None:
            hm = re.search(r'harvest\s*:\s*\{', obj_content)
            if hm:
                hc, _ = parse_balanced(obj_content, hm.end() - 1, '{', '}')
                if hc:
                    wm = re.search(r'(?:wood|use)\s*:\s*[\'"]([^\'"]+)[\'"]', hc)
                    wood = wm.group(1) if wm else 'none'
                    em = re.search(r'(?:edible|food)\s*:\s*(\[[^\]]*\])', hc)
                    edible = em.group(1) if em else '[]'
                    med = bool(re.search(r'medicinal\s*:\s*true', hc))
                    nm2 = re.search(r'notes?\s*:\s*[\'"]((?:\\.|[^\'"])*)[\'"]', hc)
                    notes = nm2.group(1).replace("\\'", "'") if nm2 else ''
                    hv = {'wood': wood, 'edible': edible, 'medicinal': med, 'notes': notes, 'fruit': '', 'reagent': 'none'}
        return hv

    # 1. All HARVEST = { key: HV(...) } blocks
    for hm in re.finditer(r'(?:\.|\b)HARVEST\s*=\s*\{', text):
        brace_pos = hm.end() - 1
        h_block, _ = parse_balanced(text, brace_pos, '{', '}')
        if h_block:
            k_idx = 0
            while True:
                pos = h_block.find('HV(', k_idx)
                if pos == -1:
                    break
                hv_content, end_pos = parse_balanced(h_block, pos, '(', ')')
                pre = h_block[max(0, pos - 80):pos].strip()
                m = re.search(r'(\b[\w\-]+)\s*:\s*$', pre)
                if m:
                    key = m.group(1)
                    hv = parse_hv(hv_content, filepath)
                    name = names_by_key.get(key, key)
                    file_plants[key] = {'biome': biome, 'file': rel, 'key': key, 'name': name, 'harvest': hv}
                k_idx = end_pos

    # 2. All SPECIES = [ ... ] and PLANTS = [ ... ] array blocks
    for sm in re.finditer(r'(?:\.|\b)(?:SPECIES|PLANTS)\s*=\s*\[', text):
        bracket_pos = sm.end() - 1
        sp_block, _ = parse_balanced(text, bracket_pos, '[', ']')
        if sp_block:
            i = 0
            while i < len(sp_block):
                if sp_block[i] == '{':
                    obj_content, end_pos = parse_balanced(sp_block, i, '{', '}')
                    if obj_content:
                        km = re.search(r'\b(?:key|id)\s*:\s*[\'"]([\w\-]+)[\'"]', obj_content)
                        nm = re.search(r'\bname\s*:\s*[\'"]((?:\\.|[^\'"])*)[\'"]', obj_content)
                        lm = re.search(r'\blabel\s*:\s*[\'"]((?:\\.|[^\'"])*)[\'"]', obj_content)
                        key = km.group(1) if km else ''
                        label = lm.group(1).replace("\\'", "'") if lm else ''
                        name = nm.group(1).replace("\\'", "'") if nm else label
                        if not key and (label or name):
                            key = re.sub(r'[^a-z0-9]+', '_', (label or name).lower()).strip('_')
                        if key and name:
                            names_by_key[key] = name
                        hv = extract_hv_from_obj(obj_content)
                        if key:
                            if key not in file_plants:
                                file_plants[key] = {'biome': biome, 'file': rel, 'key': key, 'name': name or names_by_key.get(key, key), 'harvest': hv}
                            else:
                                if name:
                                    file_plants[key]['name'] = name
                                if hv:
                                    file_plants[key]['harvest'] = hv
                    i = end_pos
                else:
                    i += 1

    # 2b. PLANTS = { key: { name: ..., ... } } object blocks (non-PK)
    for pm in re.finditer(r'(?:\.|\b)PLANTS\s*=\s*\{', text):
        brace_pos = pm.end() - 1
        p_block, _ = parse_balanced(text, brace_pos, '{', '}')
        if p_block:
            for km in re.finditer(r'(\b[\w\-]+)\s*:\s*\{', p_block):
                key = km.group(1)
                if key in ('tags', 'harvest', 'items', 'form'):
                    continue
                obj_c, _ = parse_balanced(p_block, km.end() - 1, '{', '}')
                if obj_c:
                    nm = re.search(r'\bname\s*:\s*[\'"]((?:\\.|[^\'"])*)[\'"]', obj_c)
                    if not nm:
                        continue
                    name = nm.group(1).replace("\\'", "'")
                    names_by_key[key] = name
                    hv = extract_hv_from_obj(obj_c)
                    if key not in file_plants:
                        file_plants[key] = {'biome': biome, 'file': rel, 'key': key, 'name': name, 'harvest': hv}
                    else:
                        if name:
                            file_plants[key]['name'] = name
                        if hv:
                            file_plants[key]['harvest'] = hv

    # 3. PK(...) matches
    for m in re.finditer(r'(\b\w+)\s*:\s*PK\(', text):
        key = m.group(1)
        pos = m.end() - 1
        pk_content, _ = parse_balanced(text, pos, '(', ')')
        if pk_content:
            pk_args = split_args(pk_content)
            name = clean_val(pk_args[0]) if len(pk_args) > 0 else names_by_key.get(key, key)
            if name:
                names_by_key[key] = name
            hv_pos = pk_content.find('HV(')
            hv = None
            if hv_pos != -1:
                hv_c, _ = parse_balanced(pk_content, hv_pos, '(', ')')
                if hv_c is not None:
                    hv = parse_hv(hv_c, filepath)
            if key not in file_plants:
                file_plants[key] = {'biome': biome, 'file': rel, 'key': key, 'name': name, 'harvest': hv}
            else:
                if name:
                    file_plants[key]['name'] = name
                if hv:
                    file_plants[key]['harvest'] = hv

    # 4. Standalone objects with HV(...)
    for m in re.finditer(r'\{\s*key\s*:\s*[\'"]([\w\-]+)[\'"]\s*,\s*name\s*:\s*[\'"]([^\'"]+)[\'"]', text):
        k = m.group(1)
        name = m.group(2)
        obj_content, _ = parse_balanced(text, m.start(), '{', '}')
        if obj_content:
            hv_pos = obj_content.find('HV(')
            if hv_pos != -1:
                hv_c, _ = parse_balanced(obj_content, hv_pos, '(', ')')
                if hv_c is not None:
                    hv = parse_hv(hv_c, filepath)
                    if k not in file_plants:
                        file_plants[k] = {'biome': biome, 'file': rel, 'key': k, 'name': name, 'harvest': hv}
                    else:
                        if name:
                            file_plants[k]['name'] = name
                        if hv:
                            file_plants[k]['harvest'] = hv

    # 5. Special fragments: PAINTED_BLOOM.FLOWERS (41-biome-painted-bloom.js) & godthrone endolith
    if '41-biome-painted-bloom.js' in rel:
        fl_m = re.search(r'\bFLOWERS\s*=\s*\[', text)
        if fl_m:
            fl_b, _ = parse_balanced(text, fl_m.end() - 1, '[', ']')
            if fl_b:
                for om in re.finditer(r'\{[^{}]+\}', fl_b):
                    oc = om.group(0)
                    km = re.search(r'key\s*:\s*[\'"]([\w\-]+)[\'"]', oc)
                    nm = re.search(r'name\s*:\s*[\'"]((?:\\.|[^\'"])*)[\'"]', oc)
                    mm = re.search(r'model\s*:\s*[\'"]((?:\\.|[^\'"])*)[\'"]', oc)
                    if km and nm:
                        k = km.group(1)
                        n = nm.group(1).replace("\\'", "'")
                        mdl = mm.group(1).replace("\\'", "'") if mm else ''
                        is_med = (k == 'paintbrush')
                        notes = "The Painted Men's medicine (spring bloom flower: " + mdl + ")." if is_med else ("Spring superbloom flower (" + mdl + ").")
                        hv = {'wood': 'none', 'edible': '[]', 'medicinal': is_med, 'notes': notes, 'fruit': '', 'reagent': 'none'}
                        file_plants[k] = {'biome': biome, 'file': rel, 'key': k, 'name': n, 'harvest': hv}

    if '50-biome-godthrone-species.js' in rel and 'endolith' in text:
        file_plants['endolith'] = {
            'biome': 'godthrone',
            'file': rel,
            'key': 'endolith',
            'name': 'Cryptoendolith glass band',
            'harvest': {
                'wood': 'none',
                'edible': '[]',
                'medicinal': False,
                'notes': "Krator's own life inside frost-split volcanic glass stones below ~9 km.",
                'fruit': '',
                'reagent': 'none'
            }
        }

    for ak in list(file_plants.keys()):
        if ak in EXCLUDED_KEYS:
            del file_plants[ak]

    # Refresh names & attach utilitarian classifications
    for k, p in file_plants.items():
        if p['name'] == k and k in names_by_key:
            p['name'] = names_by_key[k]
        p.update(classify_species(p))

    return list(file_plants.values())


def load_godot_native_flora():
    """Load Godot-native flora records from biomes/godot_native_flora.json."""
    if not os.path.isfile(GODOT_FLORA_PATH):
        return []
    try:
        with open(GODOT_FLORA_PATH, 'r', encoding='utf-8') as fp:
            raw = json.load(fp)
    except (OSError, ValueError):
        return []
    out = []
    for rec in raw:
        item = {
            'biome': rec['biome'],
            'file': rec['file'],
            'key': rec['key'],
            'name': rec['name'],
            'harvest': rec.get('harvest'),
        }
        item.update(classify_species(item))
        out.append(item)
    return out


def scan_biome(biome_path):
    """Scan all species files within a biome directory plus Godot-native additions."""
    bdir = os.path.join(ROOT, biome_path) if not os.path.isabs(biome_path) else biome_path
    bname = os.path.basename(bdir.rstrip('/' + os.sep))
    src_dir = os.path.join(bdir, 'src')
    st_dir = os.path.join(bdir, 'stations')

    cand = []
    if os.path.isdir(src_dir):
        cand += sorted(glob.glob(os.path.join(src_dir, '[0-9]*.js')))
        cand += sorted(glob.glob(os.path.join(src_dir, '*', '[0-9]*.js')))
    if os.path.isdir(st_dir):
        cand += sorted(glob.glob(os.path.join(st_dir, '*', '[0-9]*.js')))

    plants = []
    for f in cand:
        base = os.path.basename(f)
        if 'fauna' in base.lower() or base.startswith('87-host-gills') or base.startswith('9'):
            continue
        if any(w in base for w in FLORA_FILE_TOKENS):
            plants.extend(scan_file(f))

    # Merge Godot-native flora for this biome
    for gp in load_godot_native_flora():
        if gp['biome'] == bname:
            plants.append(gp)

    # Deduplicate within biome
    dedup = {}
    for p in plants:
        k = p['key']
        if k not in dedup:
            dedup[k] = p
        else:
            if dedup[k]['name'] == dedup[k]['key'] and p['name'] != p['key']:
                dedup[k]['name'] = p['name']
            if not dedup[k].get('harvest') and p.get('harvest'):
                dedup[k]['harvest'] = p['harvest']
                dedup[k].update(classify_species(p))
    return sorted(dedup.values(), key=lambda x: x['key'])


def scan_all_biomes():
    """Scan all JS biomes under biomes/ plus Godot-only biomes in godot_native_flora.json."""
    biomes_dir = os.path.join(ROOT, 'biomes')
    biome_names = set()
    if os.path.isdir(biomes_dir):
        for entry in os.listdir(biomes_dir):
            bdir = os.path.join(biomes_dir, entry)
            if os.path.isdir(bdir):
                biome_names.add(entry)
    for gp in load_godot_native_flora():
        biome_names.add(gp['biome'])

    all_plants = []
    for bname in sorted(biome_names):
        all_plants.extend(scan_biome(os.path.join(biomes_dir, bname)))

    # Global deduplication by (biome, key)
    dedup = {}
    for p in all_plants:
        bk = (p['biome'], p['key'])
        if bk not in dedup:
            dedup[bk] = p
        else:
            if dedup[bk]['name'] == dedup[bk]['key'] and p['name'] != p['key']:
                dedup[bk]['name'] = p['name']
            if not dedup[bk].get('harvest') and p.get('harvest'):
                dedup[bk]['harvest'] = p['harvest']
                dedup[bk].update(classify_species(p))
    return sorted(dedup.values(), key=lambda x: (x['biome'], x['key']))


def load_census():
    if not os.path.isfile(CENSUS_PATH):
        return None
    try:
        with open(CENSUS_PATH, 'r', encoding='utf-8') as fp:
            return json.load(fp)
    except (OSError, ValueError):
        return None


def save_census(plants):
    os.makedirs(os.path.dirname(CENSUS_PATH), exist_ok=True)
    with open(CENSUS_PATH, 'w', encoding='utf-8', newline='\n') as fp:
        json.dump(plants, fp, indent=2)
        fp.write('\n')


def check_or_update_biome(build_path, update=True):
    """Called by tools/build.py when a biome is built.
    Validates tags and keeps biomes/botany_census.json in step.
    Returns (code, message)."""
    rel = os.path.relpath(build_path, ROOT).replace(os.sep, '/')
    if not rel.startswith('biomes/'):
        return 0, ''

    biome_plants = scan_biome(rel)
    if not biome_plants:
        return 0, 'no botanical species definitions'

    # Audit tags
    missing_hv = [p['name'] for p in biome_plants if not p.get('harvest')]
    if missing_hv:
        warn = f"warning: {len(missing_hv)} species without HV harvest tag ({', '.join(missing_hv[:3])})"
    else:
        warn = ""

    if update:
        census = load_census() or []
        census_map = {(p['biome'], p['key']): p for p in census}
        changed = False
        for bp in biome_plants:
            bk = (bp['biome'], bp['key'])
            if bk not in census_map or census_map[bk] != bp:
                census_map[bk] = bp
                changed = True
        if changed:
            sorted_census = sorted(census_map.values(), key=lambda x: (x['biome'], x['key']))
            save_census(sorted_census)
            msg = f"{len(biome_plants)} species audited; updated botany_census.json"
        else:
            msg = f"{len(biome_plants)} species audited; census up to date"
    else:
        msg = f"{len(biome_plants)} species audited"

    return 0, f"{msg} ({warn})" if warn else msg


def main():
    args = sys.argv[1:]
    if not args or '--all' in args:
        plants = scan_all_biomes()
        med = sum(1 for p in plants if p['is_medicinal'])
        fuel = sum(1 for p in plants if p['is_fuel'])
        reagent = sum(1 for p in plants if p['is_reagent'])
        edible = sum(1 for p in plants if p['is_edible'])
        misc = sum(1 for p in plants if p['misc_domains'])
        biomes_count = len(set(p['biome'] for p in plants))
        print(f"Krator Botany Census: {len(plants)} species across {biomes_count} biomes.")
        print(f"  - Medicinal: {med}")
        print(f"  - Reagents:  {reagent}")
        print(f"  - Fuel:      {fuel}")
        print(f"  - Edible:    {edible}")
        print(f"  - Misc Craft Domains: {misc}")
        return 0

    if '--update' in args or '-u' in args:
        plants = scan_all_biomes()
        save_census(plants)
        print(f"Updated {CENSUS_PATH} with {len(plants)} species across {len(set(p['biome'] for p in plants))} biomes.")
        return 0

    if '--check' in args or '-c' in args:
        current = scan_all_biomes()
        recorded = load_census()
        if recorded is None:
            print(f"FAIL: {CENSUS_PATH} not found. Run python3 tools/check_botany.py --update to generate.")
            return 1

        curr_map = {(p['biome'], p['key']): p for p in current}
        rec_map = {(p['biome'], p['key']): p for p in recorded}

        added = set(curr_map.keys()) - set(rec_map.keys())
        removed = set(rec_map.keys()) - set(curr_map.keys())
        diffs = []
        for k in set(curr_map.keys()) & set(rec_map.keys()):
            if curr_map[k] != rec_map[k]:
                diffs.append(k)

        if added or removed or diffs:
            print(f"FAIL: botany census mismatch (new biomes or species modified without updating census):")
            if added:
                print(f"  Added species ({len(added)}): {sorted(list(added))[:5]}...")
            if removed:
                print(f"  Removed species ({len(removed)}): {sorted(list(removed))[:5]}...")
            if diffs:
                print(f"  Changed species ({len(diffs)}): {sorted(diffs)[:5]}...")
            print("Run 'python3 tools/check_botany.py --update' to sync biomes/botany_census.json.")
            return 1

        print(f"PASS: botany census in step ({len(current)} species across {len(set(p['biome'] for p in current))} biomes).")
        return 0

    # Single biome argument
    biome_arg = args[0]
    code, msg = check_or_update_biome(biome_arg, update='--no-sync' not in args)
    print(f"{biome_arg}: {msg}")
    return code


if __name__ == '__main__':
    sys.exit(main())
