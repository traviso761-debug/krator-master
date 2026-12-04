import os, json, re

BRAIN_DIR = r'C:\Users\travi\.gemini\antigravity\brain'
print('Searching brain directory for ancient valley cuts and tracks...')

results = []
for root, dirs, files in os.walk(BRAIN_DIR):
    for fn in files:
        if fn.endswith('.md') or fn.endswith('.json') or fn.endswith('.jsonl') or fn.endswith('.html'):
            fp = os.path.join(root, fn)
            try:
                with open(fp, 'r', encoding='utf-8', errors='ignore') as f:
                    content = f.read()
                if "ancient's valley" in content.lower() or "ancients-valley" in content.lower() or "toxic-relics" in content.lower() or "toxic lake" in content.lower():
                    matches = content.lower().count("ancient's valley") + content.lower().count("ancients-valley") + content.lower().count("toxic-relics")
                    results.append((matches, fp, len(content)))
            except Exception as e:
                pass

results.sort(key=lambda x: x[0], reverse=True)
print(f'Found {len(results)} matching files in brain!')
for m, fp, sz in results[:15]:
    print(f'[{m} matches, {sz} bytes] {fp}')
