import os, shutil

AUDIO_DIR = r'C:\Users\travi\Documents\krator-audio'
LIB_DIR = os.path.join(AUDIO_DIR, 'library')
PREV_DIR = os.path.join(AUDIO_DIR, 'lab', 'previews')
GEMINI_AUDIO = os.path.join(AUDIO_DIR, 'intake', '2026-10-29-gemini-biome-sounds', 'audio')

for fn in os.listdir(GEMINI_AUDIO):
    src = os.path.join(GEMINI_AUDIO, fn)
    dst_lib = os.path.join(LIB_DIR, fn)
    dst_prev = os.path.join(PREV_DIR, fn)
    shutil.copy2(src, dst_lib)
    shutil.copy2(src, dst_prev)

print(f"Copied {len(os.listdir(GEMINI_AUDIO))} files to library and previews!")
