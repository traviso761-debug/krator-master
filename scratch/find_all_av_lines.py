import json

TP = r'C:\Users\travi\.gemini\antigravity\brain\b9ab1eb0-3105-4308-899e-8fa987f739e3\.system_generated\logs\transcript_full.jsonl'

line_nums = []
with open(TP, 'r', encoding='utf-8', errors='ignore') as f:
    for idx, line in enumerate(f):
        if "ancient's valley" in line.lower() or "ancients-valley" in line.lower():
            line_nums.append(idx)

print('Line numbers containing ancient valley in transcript_full.jsonl:')
print(line_nums[:50])
print(f'Total occurrences: {len(line_nums)}')
