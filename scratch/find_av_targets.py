import json, re

TP = r'C:\Users\travi\.gemini\antigravity\brain\b9ab1eb0-3105-4308-899e-8fa987f739e3\.system_generated\logs\transcript_full.jsonl'

print('Searching for all occurrences of Ancient Valley presets and cut clips in transcript...')

targets = []
with open(TP, 'r', encoding='utf-8', errors='ignore') as f:
    for idx, line in enumerate(f):
        l_low = line.lower()
        if 'ancient' in l_low and any(k in l_low for k in ['cut', 'soundtrack', 'toxic', 'relics', 'preset']):
            try:
                obj = json.loads(line)
                txt = json.dumps(obj)
                # search for JSON structures like "tracks": [ ... ] or "cuts": [ ... ] or presets
                if 'toxic-relics' in txt or 'music-ancient-valley' in txt or 'env_av_' in txt or 'combat_av_' in txt:
                    targets.append((idx, obj.get('type'), obj.get('source'), len(txt)))
            except:
                pass

print(f'Found {len(targets)} candidate entries:')
for idx, t, src, sz in targets:
    print(f'Line {idx}: type={t}, src={src}, size={sz}')
