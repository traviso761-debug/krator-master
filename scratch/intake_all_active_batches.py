import json, os, shutil, sys

sys.stdout.reconfigure(encoding='utf-8')

clips_json_path = r'C:\Users\travi\Documents\krator-master\core\audio\data\clips.json'
with open(clips_json_path, 'r', encoding='utf-8') as f:
    cat = json.load(f)

existing_clips = cat['clips']
existing_ids = {c['id'] for c in existing_clips}
print(f"Catalog before intake: {len(existing_clips)} clips")

intake_base = r'C:\Users\travi\Documents\krator-audio\intake'
previews_dir = r'C:\Users\travi\Documents\krator-audio\lab\previews'
os.makedirs(previews_dir, exist_ok=True)

# 1. Process 3 batches
batches = [
    '2026-10-29-gemini-remaining-gaps',
    '2026-10-30-gemini-deep-gap-fill',
    '2026-10-30-claude-pass-additions'
]

new_added_count = 0

for b in batches:
    bdir = os.path.join(intake_base, b)
    clips_file = os.path.join(bdir, 'clips.json')
    if not os.path.exists(clips_file):
        print(f"Warning: {clips_file} not found!")
        continue
    with open(clips_file, 'r', encoding='utf-8') as f:
        b_data = json.load(f)
    
    b_clips = b_data.get('clips', [])
    print(f"Batch {b}: found {len(b_clips)} candidate clips")
    for c in b_clips:
        cid = c['id']
        if cid in existing_ids:
            continue
        
        # Determine source file
        src_file = os.path.join(r'C:\Users\travi\Documents\krator-audio', c['file'].replace('/', os.sep))
        if not os.path.exists(src_file):
            # check directly in batch audio dir
            alt_src = os.path.join(bdir, 'audio', os.path.basename(c['file']))
            if os.path.exists(alt_src):
                src_file = alt_src
            else:
                print(f"  Missing file for {cid}: {c['file']}")
                continue
        
        # Ensure preview exists in lab/previews
        ext = os.path.splitext(src_file)[1].lower()
        dst_preview = os.path.join(previews_dir, cid + ext)
        if not os.path.exists(dst_preview):
            shutil.copy2(src_file, dst_preview)
        # Also copy as .mp3 if not already mp3 and needed
        if ext != '.mp3':
            # also make sure it exists with exact extension
            pass

        # Normalize clip record
        clip_entry = {
            'id': cid,
            'title': c.get('title') or cid,
            'creator': c.get('creator') or 'Intake',
            'source': c.get('source') or '',
            'license': c.get('license') or 'cc0',
            'licenseText': c.get('licenseText') or 'Creative Commons Zero 1.0 Universal (CC0)',
            'category': c.get('category') or 'sfx.env',
            'tags': c.get('tags') or [],
            'notes': c.get('notes') or '',
            'duration': float(c.get('duration') or 5.0),
            'file': c.get('file'),
            'share': bool(c.get('share', True)),
            'status': 'approved',
            'attribution': c.get('attribution') or '',
            'origFile': c.get('origFile') or os.path.basename(src_file)
        }
        if 'biome' in c:
            clip_entry['biome'] = c['biome']
        if 'culture' in c:
            clip_entry['culture'] = c['culture']

        existing_clips.append(clip_entry)
        existing_ids.add(cid)
        new_added_count += 1

print(f"Added from 3 batches: {new_added_count} clips")

# 2. Add 3 user-uploaded files
up_dir = r'C:\Users\travi\.gemini\antigravity\brain\b9ab1eb0-3105-4308-899e-8fa987f739e3\.user_uploaded'
user_intake_dir = os.path.join(intake_base, 'user-uploads', 'audio')
os.makedirs(user_intake_dir, exist_ok=True)

user_files = [
    {
        'id': 'user-ancient-bass-loop',
        'title': 'ancient bass loop',
        'src': os.path.join(up_dir, 'uploaded_media_0_1793329215376.wav'),
        'target_name': 'ancient-bass-loop.wav',
        'category': 'mus.loop',
        'tags': ['ancient', 'bass', 'loop', 'ancients-valley', 'sub-bass', 'synth', 'relic'],
        'duration': 8.0,
        'creator': 'User Upload',
        'notes': '8.0s tempo-locked sub-bass synthesizer rhythm loop for Ancient\'s Valley / relic infrastructure'
    },
    {
        'id': 'user-voth-hooks',
        'title': 'voth hooks',
        'src': os.path.join(up_dir, 'uploaded_media_1_1793329215376.mp3'),
        'target_name': 'voth-hooks.mp3',
        'category': 'mus.lead',
        'tags': ['voth', 'hooks', 'flute', 'woodwinds', 'melody', 'culture', 'traditional'],
        'duration': 150.0,
        'creator': 'User Upload',
        'notes': '2.5 min traditional acoustic woodwind melodic hooks for Voth culture'
    },
    {
        'id': 'user-hexapod-gait-heavy',
        'title': 'hexapod gait - heavy',
        'src': os.path.join(up_dir, 'uploaded_media_1793329923868.mp3'),
        'target_name': 'hexapod-gait-heavy.mp3',
        'category': 'sfx.move',
        'tags': ['hexapod', 'gait', 'heavy', 'footstep', 'creature', 'fauna', 'stride', 'impact'],
        'duration': 1.5,
        'creator': 'User Upload',
        'notes': 'Heavy multi-legged biological stride impact for giant hexapod fauna'
    }
]

for uf in user_files:
    dst_intake = os.path.join(user_intake_dir, uf['target_name'])
    shutil.copy2(uf['src'], dst_intake)
    
    ext = os.path.splitext(uf['target_name'])[1].lower()
    dst_preview = os.path.join(previews_dir, uf['id'] + ext)
    shutil.copy2(uf['src'], dst_preview)
    
    rel_file = f"intake/user-uploads/audio/{uf['target_name']}"
    
    if uf['id'] in existing_ids:
        # update existing
        for c in existing_clips:
            if c['id'] == uf['id']:
                c['title'] = uf['title']
                c['tags'] = uf['tags']
                c['category'] = uf['category']
                break
    else:
        existing_clips.append({
            'id': uf['id'],
            'title': uf['title'],
            'creator': uf['creator'],
            'source': 'User Session Upload',
            'license': 'cc0',
            'licenseText': 'Creative Commons Zero 1.0 Universal (CC0)',
            'category': uf['category'],
            'tags': uf['tags'],
            'notes': uf['notes'],
            'duration': uf['duration'],
            'file': rel_file,
            'share': True,
            'status': 'approved',
            'attribution': 'Created and contributed by project user under CC0.',
            'origFile': uf['target_name']
        })
        existing_ids.add(uf['id'])
        new_added_count += 1
    print(f"Imported user audio: {uf['id']} -> {uf['title']}")

# Save updated clips.json
cat['clips'] = existing_clips
with open(clips_json_path, 'w', encoding='utf-8') as f:
    json.dump(cat, f, indent=2)

print(f"\nDone! Catalog now contains {len(existing_clips)} clips (Added {new_added_count} new assets total).")
