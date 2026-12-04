import json, os, sys

sys.stdout.reconfigure(encoding='utf-8')

intake_base = r'C:\Users\travi\Documents\krator-audio\intake'
batches = [
    '2026-10-29-gemini-remaining-gaps',
    '2026-10-30-gemini-deep-gap-fill',
    '2026-10-30-claude-pass-additions'
]

for b in batches:
    print(f"\n==================== {b} ====================")
    bpath = os.path.join(intake_base, b)
    for f in os.listdir(bpath):
        if f.endswith('.json') or f.endswith('.md'):
            fp = os.path.join(bpath, f)
            print(f"File: {f} ({os.path.getsize(fp)} bytes)")
            if f.endswith('.json'):
                try:
                    with open(fp, 'r', encoding='utf-8') as jf:
                        d = json.load(jf)
                        if isinstance(d, list):
                            print(f"  List of {len(d)} items. Sample item 0:")
                            print(json.dumps(d[0], indent=2))
                        elif isinstance(d, dict):
                            keys = list(d.keys())
                            print(f"  Dict with keys: {keys}")
                            for k in ['clips', 'assets', 'sounds']:
                                if k in d:
                                    print(f"  Key '{k}' has {len(d[k])} items. Sample 0:")
                                    print(json.dumps(d[k][0], indent=2))
                except Exception as e:
                    print("  Error reading json:", e)
