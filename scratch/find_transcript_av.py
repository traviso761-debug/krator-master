import json, re

TP = r'C:\Users\travi\.gemini\antigravity\brain\b9ab1eb0-3105-4308-899e-8fa987f739e3\.system_generated\logs\transcript_full.jsonl'

print('Scanning transcript_full.jsonl for JSON structures with ancient valley and tracks/cuts...')

found_blocks = []
with open(TP, 'r', encoding='utf-8', errors='ignore') as f:
    for line_idx, line in enumerate(f):
        if 'ancient' in line.lower() and ('cuts' in line.lower() or 'tracks' in line.lower() or 'bed' in line.lower()):
            # check if there are json matches
            try:
                obj = json.loads(line)
                content = str(obj.get('content', '')) + str(obj.get('tool_calls', ''))
                # find JSON objects or presets
                if 'ancients-valley' in content or "ancient's valley" in content.lower():
                    matches = re.findall(r'(\{[^{}]*"ancients-valley"[^{}]*\})', content)
                    found_blocks.append((line_idx, obj.get('type'), obj.get('source'), len(content)))
            except Exception as e:
                pass

print(f'Found {len(found_blocks)} matching steps:')
for idx, t, src, l in found_blocks[-20:]:
    print(f'Line {idx}: type={t}, src={src}, length={l}')
