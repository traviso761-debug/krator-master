import os, json

AUDIO_DIR = r'C:\Users\travi\Documents\krator-audio'
MASTER_DIR = r'C:\Users\travi\Documents\krator-master'
PREV_DIR = os.path.join(AUDIO_DIR, 'lab', 'previews')

with open(os.path.join(MASTER_DIR, 'core', 'audio', 'data', 'clips.json'), 'r', encoding='utf-8') as f:
    d = json.load(f)

missing_previews = []
for c in d['clips']:
    cid = c['id']
    has_mp3 = os.path.exists(os.path.join(PREV_DIR, cid + '.mp3'))
    has_wav = os.path.exists(os.path.join(PREV_DIR, cid + '.wav'))
    if not (has_mp3 or has_wav):
        missing_previews.append(cid)

print(f"Total clips: {len(d['clips'])}")
print(f"Missing previews: {len(missing_previews)}")
if missing_previews:
    print('First missing:', missing_previews[:5])
