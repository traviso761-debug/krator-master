import json, os, sys

sys.stdout.reconfigure(encoding='utf-8')

clips_path = r'C:\Users\travi\Documents\krator-master\core\audio\data\clips.json'
with open(clips_path, 'r', encoding='utf-8') as f:
    cat_data = json.load(f)

existing_clips = cat_data.get('clips', [])
existing_ids = {c['id'] for c in existing_clips}
existing_files = {os.path.basename(c.get('file', '')).lower() for c in existing_clips}

intake_base = r'C:\Users\travi\Documents\krator-audio\intake'
batches = [
    '2026-10-29-gemini-biome-sounds',
    '2026-10-29-gemini-remaining-gaps',
    '2026-10-30-gemini-deep-gap-fill',
    '2026-10-30-claude-pass-additions'
]

print(f"Total clips already in catalog: {len(existing_clips)}")

for b in batches:
    bdir = os.path.join(intake_base, b, 'audio')
    manifest_path = os.path.join(intake_base, b, 'manifest.json')
    if not os.path.exists(manifest_path):
        manifest_path = os.path.join(intake_base, b, 'clips.json')
    
    audio_files = []
    if os.path.exists(bdir):
        audio_files = [f for f in os.listdir(bdir) if f.endswith(('.mp3', '.wav', '.ogg', '.flac'))]
    
    print(f"\n=== Batch: {b} ===")
    print(f"Audio files in audio/ folder: {len(audio_files)}")
    print(f"Manifest exists: {os.path.exists(manifest_path)}")
    
    # Check how many are already in existing_files
    already_imported = [f for f in audio_files if f.lower() in existing_files]
    new_files = [f for f in audio_files if f.lower() not in existing_files]
    print(f"  Already in catalog: {len(already_imported)}")
    print(f"  New to import: {len(new_files)}")
    if new_files[:5]:
        print(f"  Sample new: {new_files[:5]}")
