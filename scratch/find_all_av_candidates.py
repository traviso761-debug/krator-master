import sys, json, os

sys.stdout.reconfigure(encoding='utf-8')

app_data = r"C:\Users\travi\.gemini\antigravity"
conv_id = "b9ab1eb0-3105-4308-899e-8fa987f739e3"
log_path = os.path.join(app_data, "brain", conv_id, ".system_generated", "logs", "transcript_full.jsonl")

def extract_obj(text, start_idx):
    # find first '{'
    b_idx = text.find('{', start_idx)
    if b_idx == -1: return None, 0
    depth = 0
    in_str = None
    escape = False
    for i in range(b_idx, len(text)):
        ch = text[i]
        if escape:
            escape = False
            continue
        if ch == '\\':
            escape = True
            continue
        if in_str:
            if ch == in_str:
                in_str = None
            continue
        else:
            if ch in ('"', "'", '`'):
                in_str = ch
            elif ch == '{':
                depth += 1
            elif ch == '}':
                depth -= 1
                if depth == 0:
                    return text[b_idx:i+1], i+1
    return None, 0

results = []
with open(log_path, "r", encoding="utf-8") as f:
    for line_idx, line in enumerate(f):
        # find ancients-valley or Ancients Valley
        for key in ["'ancients-valley':", '"ancients-valley":', "ancients-valley ="]:
            pos = line.find(key)
            while pos != -1:
                obj_text, next_pos = extract_obj(line, pos)
                if obj_text:
                    # count clips
                    import re
                    clips = re.findall(r"['\"]?clip['\"]?\s*:\s*['\"]([^'\"]+)['\"]", obj_text)
                    results.append((line_idx, len(clips), clips, obj_text[:300]))
                    pos = line.find(key, next_pos)
                else:
                    break

print(f"Total objects extracted: {len(results)}")
results.sort(key=lambda x: x[1], reverse=True)
for r in results[:20]:
    print(f"Step {r[0]}: {r[1]} clips -> {r[2]}")
