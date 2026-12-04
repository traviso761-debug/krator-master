import os
import sys
import json
import shutil
import wave

sys.stdout.reconfigure(encoding='utf-8')

AUDIO_DIR = r'C:\Users\travi\Documents\krator-audio'
MASTER_DIR = r'C:\Users\travi\Documents\krator-master'
LIB_DIR = os.path.join(AUDIO_DIR, 'library')
PREV_DIR = os.path.join(AUDIO_DIR, 'lab', 'previews')

os.makedirs(LIB_DIR, exist_ok=True)
os.makedirs(PREV_DIR, exist_ok=True)

# 1. Update categories.json
cat_path = os.path.join(MASTER_DIR, 'core', 'audio', 'data', 'categories.json')
with open(cat_path, 'r', encoding='utf-8') as f:
    cat_data = json.load(f)

has_rr = any(c['id'] == 'inst.roundrobin' for c in cat_data['categories'])
if not has_rr:
    cat_data['categories'].append({
        'id': 'inst.roundrobin',
        'kind': 'inst',
        'name': 'Sample Packs & Round-Robins',
        'blurb': 'Multi-velocity instrument hits, round-robin tines, isolated note stems, and modular hit banks for step sequencers'
    })
    with open(cat_path, 'w', encoding='utf-8') as f:
        json.dump(cat_data, f, indent=2)
    print('Added inst.roundrobin to categories.json')
else:
    print('inst.roundrobin already present in categories.json')

# 2. Load existing clips.json
clips_path = os.path.join(MASTER_DIR, 'core', 'audio', 'data', 'clips.json')
with open(clips_path, 'r', encoding='utf-8') as f:
    master_clips_data = json.load(f)

existing_ids = {c['id'] for c in master_clips_data['clips']}
print(f'Starting with {len(existing_ids)} existing clips in clips.json')

added_clips = []

# --- A. Archives-Culture Intake (19 clips) ---
arc_dir = os.path.join(AUDIO_DIR, 'intake', '2026-10-29-archives-culture')
with open(os.path.join(arc_dir, 'clips.json'), 'r', encoding='utf-8') as f:
    arc_data = json.load(f)

for c in arc_data['clips']:
    cid = c['id']
    src_file = os.path.join(arc_dir, c['file'].replace('/', os.sep))
    base_name = os.path.basename(src_file)
    dst_lib = os.path.join(LIB_DIR, base_name)
    dst_prev = os.path.join(PREV_DIR, cid + '.mp3')
    
    if os.path.exists(src_file):
        if not os.path.exists(dst_lib):
            shutil.copy2(src_file, dst_lib)
        if not os.path.exists(dst_prev):
            shutil.copy2(src_file, dst_prev)
    
    if cid not in existing_ids:
        if c.get('category') == 'sfx.ambience':
            c['category'] = 'amb.element'
        c['file'] = 'library/' + base_name
        c['origFile'] = base_name
        c['share'] = True
        added_clips.append(c)
        existing_ids.add(cid)

print(f'Ingested Archives-Culture. Total new added so far: {len(added_clips)}')

# --- B. External-Repos Intake (7 clips) ---
ext_dir = os.path.join(AUDIO_DIR, 'intake', '2026-10-29-external-repos')
with open(os.path.join(ext_dir, 'clips.json'), 'r', encoding='utf-8') as f:
    ext_data = json.load(f)

for c in ext_data['clips']:
    cid = c['id']
    src_file = os.path.join(ext_dir, c['file'].replace('/', os.sep))
    base_name = os.path.basename(src_file)
    dst_lib = os.path.join(LIB_DIR, base_name)
    dst_prev = os.path.join(PREV_DIR, cid + '.mp3')
    
    if os.path.exists(src_file):
        if not os.path.exists(dst_lib):
            shutil.copy2(src_file, dst_lib)
        if not os.path.exists(dst_prev):
            shutil.copy2(src_file, dst_prev)
    
    if cid not in existing_ids:
        c['file'] = 'library/' + base_name
        c['origFile'] = base_name
        c['share'] = True
        added_clips.append(c)
        existing_ids.add(cid)

print(f'Ingested External-Repos. Total new added so far: {len(added_clips)}')

# --- C. 45 Kalimba Round-Robin Tine Hits (Jimjam) ---
kal_dir = os.path.join(ext_dir, 'audio', 'Kalimba-SFZ-20190723', 'samples')
kal_lib_dir = os.path.join(LIB_DIR, 'kalimba')
os.makedirs(kal_lib_dir, exist_ok=True)

if os.path.exists(kal_dir):
    for fn in sorted(os.listdir(kal_dir)):
        if fn.endswith('.wav'):
            base = os.path.splitext(fn)[0]
            cid = 'kalimba-tine-' + base.lower().replace('_', '-')
            src = os.path.join(kal_dir, fn)
            dst_lib = os.path.join(kal_lib_dir, fn)
            dst_prev = os.path.join(PREV_DIR, cid + '.wav')
            
            if not os.path.exists(dst_lib):
                shutil.copy2(src, dst_lib)
            if not os.path.exists(dst_prev):
                shutil.copy2(src, dst_prev)
            
            with wave.open(src, 'rb') as w:
                dur = round(w.getnframes() / float(w.getframerate()), 2)
            
            if cid not in existing_ids:
                added_clips.append({
                    'id': cid,
                    'title': f'Kalimba Tine {base} (Jimjam Round-Robin)',
                    'creator': 'FreePats Project',
                    'source': 'https://freepats.zenvoid.org/Percussion/kalimba.html',
                    'license': 'cc0',
                    'licenseText': 'Creative Commons 0 (CC0 1.0 Universal)',
                    'attribution': '"Kalimba SFZ Round-Robin" via FreePats Project, CC0 1.0 Universal.',
                    'category': 'inst.roundrobin',
                    'tags': ['jimjam-tine', 'kalimba', 'round-robin', 'sample-pack', 'tine-hit', 'one-shot'],
                    'duration': dur,
                    'notes': f'Isolated round-robin kalimba tine strike ({base}) for Jimjam tribal melodies and step sequencer programming.',
                    'file': 'library/kalimba/' + fn,
                    'origFile': fn,
                    'status': 'cleared',
                    'share': True
                })
                existing_ids.add(cid)

print(f'Ingested Kalimba samples. Total new added so far: {len(added_clips)}')

# --- D. 10 Pan Flute Stems (Voth / Highlands) ---
pan_dir = os.path.join(arc_dir, 'audio', 'wav')
pan_lib_dir = os.path.join(LIB_DIR, 'panflute')
os.makedirs(pan_lib_dir, exist_ok=True)

if os.path.exists(pan_dir):
    for fn in sorted(os.listdir(pan_dir)):
        if fn.endswith('.wav'):
            base = os.path.splitext(fn)[0]
            cid = 'panflute-stem-' + base.lower().replace(' ', '-').replace('_', '-')
            src = os.path.join(pan_dir, fn)
            dst_lib = os.path.join(pan_lib_dir, fn)
            dst_prev = os.path.join(PREV_DIR, cid + '.wav')
            
            if not os.path.exists(dst_lib):
                shutil.copy2(src, dst_lib)
            if not os.path.exists(dst_prev):
                shutil.copy2(src, dst_prev)
            
            with wave.open(src, 'rb') as w:
                dur = round(w.getnframes() / float(w.getframerate()), 2)
            
            note_name = base.replace('Pan Flute ', '').strip()
            if cid not in existing_ids:
                added_clips.append({
                    'id': cid,
                    'title': f'Pan Flute Stem {note_name} (Voth / Highlands)',
                    'creator': 'OpenGameArt Community',
                    'source': 'https://opengameart.org/content/pan-flute',
                    'license': 'cc0',
                    'licenseText': 'Creative Commons 0 (CC0 1.0 Universal)',
                    'attribution': '"Pan Flute Audio Recordings" via OpenGameArt, CC0 1.0 Universal.',
                    'category': 'inst.roundrobin',
                    'tags': ['voth-flute', 'pan-flute', 'stem', 'sample-pack', 'round-robin', 'one-shot'],
                    'duration': dur,
                    'notes': f'Isolated acoustic pan flute note stem ({note_name}) for Voth highland aerophones and modal layering.',
                    'file': 'library/panflute/' + fn,
                    'origFile': fn,
                    'status': 'cleared',
                    'share': True
                })
                existing_ids.add(cid)

print(f'Ingested Pan Flute samples. Total new added so far: {len(added_clips)}')

# --- E. Gemini Biome Sounds (39 clips) ---
gemini_dir = os.path.join(AUDIO_DIR, 'intake', '2026-10-29-gemini-biome-sounds')
with open(os.path.join(gemini_dir, 'clips.json'), 'r', encoding='utf-8') as f:
    gemini_data = json.load(f)

for c in gemini_data['clips']:
    cid = c['id']
    src_file = os.path.join(gemini_dir, c['file'].replace('/', os.sep))
    base_name = os.path.basename(src_file)
    dst_lib = os.path.join(LIB_DIR, base_name)
    dst_prev = os.path.join(PREV_DIR, cid + '.mp3')
    
    if os.path.exists(src_file):
        if not os.path.exists(dst_lib):
            shutil.copy2(src_file, dst_lib)
        if not os.path.exists(dst_prev):
            shutil.copy2(src_file, dst_prev)
    
    if cid not in existing_ids:
        # map license to valid canonical key
        if c.get('license') == 'public domain':
            c['license'] = 'pd-usgov'
        c['file'] = 'library/' + base_name
        c['origFile'] = base_name
        c['share'] = True
        added_clips.append(c)
        existing_ids.add(cid)

print(f'Ingested Gemini Biome Sounds. Total new clips added in this run: {len(added_clips)}')

# 3. Append to clips.json and save
master_clips_data['clips'].extend(added_clips)
with open(clips_path, 'w', encoding='utf-8') as f:
    json.dump(master_clips_data, f, indent=2)

print(f'Successfully updated clips.json! Grand total clips: {len(master_clips_data["clips"])}')
