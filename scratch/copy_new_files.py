import os, shutil, json

AUDIO_DIR = r'C:\Users\travi\Documents\krator-audio'
LIB_DIR = os.path.join(AUDIO_DIR, 'library')
PREV_DIR = os.path.join(AUDIO_DIR, 'lab', 'previews')
INTAKE_ARCHIVES = os.path.join(AUDIO_DIR, 'intake', '2026-10-29-archives-culture')
INTAKE_EXTERNAL = os.path.join(AUDIO_DIR, 'intake', '2026-10-29-external-repos')

os.makedirs(LIB_DIR, exist_ok=True)
os.makedirs(PREV_DIR, exist_ok=True)

# 1. Archives-culture files
with open(os.path.join(INTAKE_ARCHIVES, 'clips.json'), 'r', encoding='utf-8') as f:
    arc_data = json.load(f)

print(f"Archives-culture clips: {len(arc_data['clips'])}")
for c in arc_data['clips']:
    # The file path in c['file'] is relative to intake, e.g. audio/fs-350428.mp3
    src_file = os.path.join(INTAKE_ARCHIVES, c['file'].replace('/', os.sep))
    base_name = os.path.basename(src_file)
    dst_lib = os.path.join(LIB_DIR, base_name)
    dst_prev = os.path.join(PREV_DIR, c['id'] + '.mp3')
    
    if os.path.exists(src_file):
        if not os.path.exists(dst_lib):
            shutil.copy2(src_file, dst_lib)
        if not os.path.exists(dst_prev):
            shutil.copy2(src_file, dst_prev)
        c['file'] = 'library/' + base_name
    else:
        print(f"Warning: source file not found: {src_file}")

# Also copy pan flute stems
pan_flute_dir = os.path.join(INTAKE_ARCHIVES, 'audio', 'wav')
if os.path.exists(pan_flute_dir):
    pan_dst_lib = os.path.join(LIB_DIR, 'panflute')
    os.makedirs(pan_dst_lib, exist_ok=True)
    for fn in os.listdir(pan_flute_dir):
        if fn.endswith('.wav'):
            s = os.path.join(pan_flute_dir, fn)
            d = os.path.join(pan_dst_lib, fn)
            if not os.path.exists(d):
                shutil.copy2(s, d)

# 2. External-repos files
with open(os.path.join(INTAKE_EXTERNAL, 'clips.json'), 'r', encoding='utf-8') as f:
    ext_data = json.load(f)

print(f"External-repos clips: {len(ext_data['clips'])}")
for c in ext_data['clips']:
    src_file = os.path.join(INTAKE_EXTERNAL, c['file'].replace('/', os.sep))
    base_name = os.path.basename(src_file)
    dst_lib = os.path.join(LIB_DIR, base_name)
    dst_prev = os.path.join(PREV_DIR, c['id'] + '.mp3')
    
    if os.path.exists(src_file):
        if not os.path.exists(dst_lib):
            shutil.copy2(src_file, dst_lib)
        if not os.path.exists(dst_prev):
            shutil.copy2(src_file, dst_prev)
        c['file'] = 'library/' + base_name
    else:
        print(f"Warning: source file not found: {src_file}")

# Also copy kalimba samples
kalimba_dir = os.path.join(INTAKE_EXTERNAL, 'audio', 'Kalimba-SFZ-20190723', 'samples')
if os.path.exists(kalimba_dir):
    kal_dst_lib = os.path.join(LIB_DIR, 'kalimba')
    os.makedirs(kal_dst_lib, exist_ok=True)
    for fn in os.listdir(kalimba_dir):
        if fn.endswith('.wav'):
            s = os.path.join(kalimba_dir, fn)
            d = os.path.join(kal_dst_lib, fn)
            if not os.path.exists(d):
                shutil.copy2(s, d)

print("Files successfully copied to library and previews!")
