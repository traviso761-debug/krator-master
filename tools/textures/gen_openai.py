#!/usr/bin/env python3
"""Generate owed textures through OpenAI's Images API, straight from core/materials/PROMPTS-NEEDED.md.

The owner pasted each prompt into ChatGPT (or Codex) and dropped the images in a folder; this does that step by API.
What comes out is the same as a hand delivery: a folder of images named after their ids, and draft batch files for
`process.py` (surfaces and pattern sheets) and `cards.py` (cut-outs on magenta). Nothing in the repo is changed: judge
the sets in the demo kit, copy the batch file into `tools/textures/batches/`, then process, wire and prune as
PROMPTS-NEEDED.md "How to deliver" says.

    python3 tools/textures/gen_openai.py --list                     # what the file holds, and which ids are really owed
    python3 tools/textures/gen_openai.py --ids rock.gossan,card.ichu  # dry run: what would be sent, how many images
    python3 tools/textures/gen_openai.py --ids rock.gossan --go       # send it (costs money)
    python3 tools/textures/gen_openai.py --owed --max 6 --go          # the first six still-owed prompts
    python3 tools/textures/gen_openai.py --json mine.json --go        # [{"id": ..., "prompt": ...}] from anywhere
    python3 tools/textures/gen_openai.py --models                     # the image models the key can use

**The list is not trusted.** PROMPTS-NEEDED.md falls behind deliveries, so every id is checked before it is sent: a
set already in `core/materials/library/<id>/` or `core/materials/patterns/<culture>/<name>/`, an id any batch file in
`tools/textures/batches/` installs, or an id in PROMPTS-archived.md counts as delivered and is skipped (`--force`
sends it anyway, for a redo). `--list` prints the check for every entry: the report of what is really still owed.

**Money.** Nothing is sent without `--go`. Each run is capped (`--max`, default 4 images), each image is one request,
and an image already in the output folder is not asked for again (so a stopped run resumes). `--price` (dollars an
image, from OpenAI's pricing page) makes the dry run print a total. The account's own monthly limit is the real cap:
set one on platform.openai.com.

**The key** is `OPENAI_API_KEY`, from the environment or, on Windows, the user's saved variables (so a key set with
`[Environment]::SetEnvironmentVariable('OPENAI_API_KEY', ..., 'User')` works without restarting the app). It is never
printed or written anywhere. Only the prompt text is sent.

Output (default `~/krator-textures/openai-<date>/`, outside the repo: originals are never committed):
  <id>.png (slashes become folders, as the delivery rule says), <id>.v2.png ... for `--variants`,
  batch-surfaces.json and batch-cards.json (drafts: check roughness, metal, scale and tint before using them),
  gen-log.json (one row per image: model, size, quality, sha1, the API's usage, any revised prompt).

The model does not promise seamless tiles: process.py's seam pass and the contact sheet still decide.
Standard library only (urllib); Pillow is not needed here.
"""
import argparse, base64, datetime, glob, hashlib, json, os, re, sys, time, urllib.error, urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
MAT = os.path.join(ROOT, 'core', 'materials')
NEEDED = os.environ.get('KRATOR_PROMPTS_NEEDED') or os.path.join(MAT, 'PROMPTS-NEEDED.md')   # the tests point it at a fixture
ARCHIVED = os.path.join(MAT, 'PROMPTS-archived.md')
BATCHES = os.path.join(ROOT, 'tools', 'textures', 'batches')
API = 'https://api.openai.com/v1'
DEFAULT_MODEL = 'gpt-image-1'

FENCE = re.compile(r'^\s*```')
ID_TOKEN = re.compile(r'`((?:patterns/)?[a-z0-9][a-z0-9_-]*(?:[./][a-z0-9_-]+)+)`')
ID_LINE = re.compile(r'^\s*(?:#{1,6}\s+|[-*]\s+|\*\*)?\**`')
ROW = re.compile(r'^\|\s*`([^`]+)`\s*\|(.+)\|\s*$')
MUTED = 'tinted to different palettes'


# ---------------------------------------------------------------- the prompt file
def parse_prompts(text):
    """[{id, prompt, line, kind: 'block'|'row'}] and the unparsed blocks [(line, first words)]."""
    lines = text.splitlines()
    out, unparsed, template = [], [], None
    i, last_close = 0, -1
    while i < len(lines):
        ln = lines[i]
        if FENCE.match(ln):
            j = i + 1
            while j < len(lines) and not FENCE.match(lines[j]):
                j += 1
            body = '\n'.join(lines[i + 1:j]).strip()
            # the id leads the paragraph just above the fence ("`id` (what it is; the stand-in is `other.id`):") or a
            # heading a paragraph or two up ("#### `id`"); only a paragraph's first line is read, so a stand-in named on
            # a wrapped line is never taken for the id
            pid, k, floor = None, i - 1, max(last_close, i - 12)
            while k > floor and pid is None:
                while k > floor and not lines[k].strip():
                    k -= 1
                top = k
                while top - 1 > floor and lines[top - 1].strip() and not FENCE.match(lines[top - 1]):
                    top -= 1
                m = ID_TOKEN.search(lines[top])
                if m and ID_LINE.match(lines[top]):
                    pid = m.group(1)
                k = top - 1
            if body:
                if template is None and 'Material:' in body and body.startswith('Seamless tileable'):
                    template = body[:body.index('Material:') + len('Material:')] + ' '
                if pid:
                    out.append({'id': pid, 'prompt': body, 'line': i + 1, 'kind': 'block'})
                else:
                    unparsed.append((i + 1, body[:70]))
            last_close = i = j
            i += 1
            continue
        m = ROW.match(ln)
        if m and m.group(1).lower() != 'id':
            out.append({'id': m.group(1), 'material': m.group(2).strip(), 'line': i + 1, 'kind': 'row'})
        i += 1
    for p in out:   # a table row takes the base template (PROMPTS-NEEDED.md: "Each takes the base template, then:")
        if p['kind'] == 'row':
            p['prompt'] = (template or '') + p.pop('material')
    return out, unparsed


# ---------------------------------------------------------------- is it really owed?
def set_dir(pid):
    if pid.startswith('patterns/'):
        return os.path.join(MAT, *pid.split('/'))
    return os.path.join(MAT, 'library', pid)


def batch_ids():
    """{id: batch file} for every set a batch file installs."""
    got = {}
    for f in sorted(glob.glob(os.path.join(BATCHES, '*.json'))):
        try:
            jobs = json.load(open(f, encoding='utf-8'))
        except (OSError, ValueError):
            continue
        for job in jobs if isinstance(jobs, list) else []:
            if not isinstance(job, dict):
                continue
            rid = (job.get('record') or {}).get('id')
            outp = (job.get('out') or '').replace('\\', '/')
            for key in filter(None, [rid, outp.split('core/materials/library/')[-1] if 'library/' in outp else None,
                                     ('patterns/' + outp.split('core/materials/patterns/')[-1]) if 'materials/patterns/' in outp else None]):
                got.setdefault(key.rstrip('/'), os.path.basename(f))
    return got


def archived_ids():
    try:
        return set(ID_TOKEN.findall(open(ARCHIVED, encoding='utf-8').read()))
    except OSError:
        return set()


def delivered(pid, batches, archived):
    """Why the id counts as delivered, or None if it is owed."""
    d = set_dir(pid)
    if os.path.isdir(d) and any(os.path.exists(os.path.join(d, f)) for f in ('meta.json', 'albedo.jpg', 'albedo.png')):
        return 'in ' + os.path.relpath(d, ROOT).replace(os.sep, '/')
    if pid in batches:
        return 'batch ' + batches[pid]
    if pid in archived:
        return 'in PROMPTS-archived.md'
    return None


# ---------------------------------------------------------------- the API
def api_key():
    k = os.environ.get('OPENAI_API_KEY')
    if not k and sys.platform == 'win32':
        try:
            import winreg
            with winreg.OpenKey(winreg.HKEY_CURRENT_USER, 'Environment') as h:
                k = winreg.QueryValueEx(h, 'OPENAI_API_KEY')[0]
        except OSError:
            k = None
    return (k or '').strip() or None


def call(base, key, path, payload=None, timeout=300):
    req = urllib.request.Request(base.rstrip('/') + path, method='POST' if payload is not None else 'GET',
                                 data=json.dumps(payload).encode('utf-8') if payload is not None else None,
                                 headers={'Authorization': 'Bearer ' + key, 'Content-Type': 'application/json'})
    waits = [5, 15, 45, 90]
    while True:
        try:
            with urllib.request.urlopen(req, timeout=timeout) as r:
                return json.loads(r.read().decode('utf-8'))
        except urllib.error.HTTPError as e:
            body = e.read().decode('utf-8', 'replace')
            try:
                msg = json.loads(body).get('error', {}).get('message', body)
            except ValueError:
                msg = body
            if e.code in (429, 500, 502, 503, 504) and waits and 'quota' not in msg.lower():
                w = float(e.headers.get('Retry-After') or waits[0])
                print('  HTTP %d, retrying in %ds: %s' % (e.code, w, msg[:120]), flush=True)
                waits.pop(0)
                time.sleep(w)
                continue
            raise RuntimeError('HTTP %d: %s' % (e.code, msg[:400]))
        except urllib.error.URLError as e:
            if waits:
                print('  network error, retrying in %ds: %s' % (waits[0], e.reason), flush=True)
                time.sleep(waits.pop(0))
                continue
            raise RuntimeError('network: %s' % e.reason)


# ---------------------------------------------------------------- draft batch records
def draft_job(pid, fname, prompt, model, day):
    card = pid.startswith('card.') or '#ff00ff' in prompt.lower() or 'magenta' in prompt.lower()
    fam = pid.split('/')[1] if pid.startswith('patterns/') else pid.split('.')[0]
    src = {'generator': 'OpenAI Images API (%s), %s, by tools/textures/gen_openai.py' % (model, day),
           'prompt': prompt, 'licence': 'generated for this project by its owner'}
    rec = {'id': pid[len('patterns/'):] if pid.startswith('patterns/') else pid, 'family': fam, 'colour': '#ffffff', 'roughness': 0.85, 'metal': 1 if fam == 'metal' else 0,
           'scale': [1, 1], 'tint': MUTED in prompt, '_source': src}
    out = os.path.relpath(set_dir(pid), ROOT).replace(os.sep, '/')
    if card:
        rec['kind'] = 'card'
        return 'cards', {'src': fname, 'out': out, 'record': rec, 'options': {'key': '#ff00ff', 'anchor': 'center'}}
    opts = {'lift': 0.12, 'rough': 0.85, 'rough_var': 0.2}
    if pid.startswith('patterns/'):
        opts['pattern'] = True
    return 'surfaces', {'src': fname, 'out': out, 'record': rec, 'options': opts}


def merge_batch(path, jobs):
    have = json.load(open(path, encoding='utf-8')) if os.path.exists(path) else []
    keep = [j for j in have if j['src'] not in {n['src'] for n in jobs}]
    with open(path, 'w', encoding='utf-8', newline='\n') as f:
        json.dump(keep + jobs, f, indent=1, ensure_ascii=False)
        f.write('\n')


# ---------------------------------------------------------------- main
def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n\n')[0])
    ap.add_argument('--list', action='store_true', help='list every prompt in PROMPTS-NEEDED.md with its delivered check')
    ap.add_argument('--ids', help='comma-separated ids from PROMPTS-NEEDED.md')
    ap.add_argument('--owed', action='store_true', help='every id the check says is still owed')
    ap.add_argument('--json', help='a JSON list of {"id", "prompt"} instead of PROMPTS-NEEDED.md')
    ap.add_argument('--force', action='store_true', help='send ids the check says are delivered (a redo)')
    ap.add_argument('--go', action='store_true', help='really send the requests (without it: a dry run)')
    ap.add_argument('--max', type=int, default=4, help='most images this run asks for (default 4)')
    ap.add_argument('--variants', type=int, default=1, help='images per id (alternates are <id>.v2.png ...)')
    ap.add_argument('--model', default=os.environ.get('KRATOR_IMAGE_MODEL', DEFAULT_MODEL))
    ap.add_argument('--size', default='1024x1024', help="the API's size (the library keeps 1024 px)")
    ap.add_argument('--quality', default='high')
    ap.add_argument('--price', type=float, help='dollars an image, for the dry run total')
    ap.add_argument('--out', help='output folder (default ~/krator-textures/openai-<date>)')
    ap.add_argument('--api-base', default=os.environ.get('KRATOR_OPENAI_BASE', API), help=argparse.SUPPRESS)
    ap.add_argument('--models', action='store_true', help='list the image models this key can use')
    a = ap.parse_args()

    if a.models:
        key = api_key() or sys.exit('OPENAI_API_KEY is not set (see the top of this file).')
        ids = sorted(m['id'] for m in call(a.api_base, key, '/models').get('data', []))
        print('\n'.join(i for i in ids if 'image' in i or 'dall' in i) or '(no image models listed)')
        return

    batches, archived = batch_ids(), archived_ids()
    if a.json:
        entries = [{'id': e['id'], 'prompt': e['prompt'], 'line': 0, 'kind': 'json'} for e in json.load(open(a.json, encoding='utf-8'))]
        unparsed = []
    else:
        entries, unparsed = parse_prompts(open(NEEDED, encoding='utf-8').read())
    for e in entries:
        e['done'] = delivered(e['id'], batches, archived)

    if a.list:
        owed = [e for e in entries if not e['done']]
        w = max([len(e['id']) for e in entries] + [10])
        for e in entries:
            print('%-*s  line %4d  %s' % (w, e['id'], e['line'], ('delivered: ' + e['done']) if e['done'] else 'OWED'))
        for ln, words in unparsed:
            print('%-*s  line %4d  no id found above the block: %s' % (w, '?', ln, words))
        print('\n%d prompts: %d still owed, %d already delivered; %d blocks without an id' %
              (len(entries), len(owed), len(entries) - len(owed), len(unparsed)))
        return

    if a.ids:
        want = [s.strip() for s in a.ids.split(',') if s.strip()]
        by = {e['id']: e for e in entries}
        missing = [w for w in want if w not in by]
        if missing:
            sys.exit('not in the prompt file: ' + ', '.join(missing) + ' (pass --json for prompts from elsewhere)')
        picked = [by[w] for w in want]
    elif a.owed or a.json:
        picked = entries
    else:
        ap.error('say what to generate: --ids, --owed or --json (or --list to look first)')

    day = datetime.date.today().isoformat()
    out = a.out or os.path.join(os.path.expanduser('~'), 'krator-textures', 'openai-' + day)
    plan, skipped = [], []
    for e in picked:
        if e['done'] and not a.force:
            skipped.append((e['id'], e['done']))
            continue
        for v in range(1, a.variants + 1):
            fname = e['id'] + ('.png' if v == 1 else '.v%d.png' % v)
            if os.path.exists(os.path.join(out, fname)):
                skipped.append((e['id'] + ('' if v == 1 else ' v%d' % v), 'already in the output folder'))
                continue
            plan.append((e, fname))
    over = plan[a.max:]
    plan = plan[:a.max]

    for pid, why in skipped:
        print('skip  %s (%s)' % (pid, why))
    for e, fname in plan:
        print('%s  %s  <- %s' % ('send' if a.go else 'would send', fname, e['prompt'][-90:].replace('\n', ' ')))
    if over:
        print('not this run (over --max %d): %s' % (a.max, ', '.join(f for _, f in over)))
    cost = (' about $%.2f' % (a.price * len(plan))) if a.price is not None else ''
    print('%d image(s), model %s, %s, quality %s%s -> %s' % (len(plan), a.model, a.size, a.quality, cost, out))
    if not a.go or not plan:
        if plan:
            print('dry run: nothing sent. Add --go to send.')
        return

    key = api_key() or sys.exit('OPENAI_API_KEY is not set (see the top of this file).')
    os.makedirs(out, exist_ok=True)
    logp = os.path.join(out, 'gen-log.json')
    log = json.load(open(logp, encoding='utf-8')) if os.path.exists(logp) else []
    jobs, failed = {'surfaces': [], 'cards': []}, []
    for n, (e, fname) in enumerate(plan, 1):
        print('[%d/%d] %s ...' % (n, len(plan), fname), flush=True)
        t0 = time.time()
        try:
            r = call(a.api_base, key, '/images/generations',
                     {'model': a.model, 'prompt': e['prompt'], 'size': a.size, 'quality': a.quality, 'n': 1})
            d = (r.get('data') or [{}])[0]
            if d.get('b64_json'):
                raw = base64.b64decode(d['b64_json'])
            elif d.get('url'):
                raw = urllib.request.urlopen(d['url'], timeout=300).read()
            else:
                raise RuntimeError('no image in the response')
        except RuntimeError as err:
            print('  failed: %s' % err, flush=True)
            failed.append((fname, str(err)))
            continue
        dst = os.path.join(out, *fname.split('/'))
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        with open(dst, 'wb') as f:
            f.write(raw)
        sha = hashlib.sha1(raw).hexdigest()
        log.append({'id': e['id'], 'file': fname, 'model': a.model, 'size': a.size, 'quality': a.quality, 'sha1': sha,
                    'usage': r.get('usage'), 'revised_prompt': d.get('revised_prompt'), 'seconds': round(time.time() - t0, 1),
                    'time': datetime.datetime.now().isoformat(timespec='seconds'), 'prompt_line': e['line']})
        with open(logp, 'w', encoding='utf-8', newline='\n') as f:
            json.dump(log, f, indent=1, ensure_ascii=False)
        kind, job = draft_job(e['id'], fname, e['prompt'], a.model, day)
        if fname.endswith('.png') and '.v' in fname[-7:]:
            job['out'] += '.' + fname[:-4].rsplit('.v', 1)[1]   # an alternate installs beside the first take
            job['record']['id'] += '.' + fname[:-4].rsplit('.v', 1)[1]
        jobs[kind].append(job)
        print('  saved %s (%d KB, %.0fs)' % (fname, len(raw) // 1024, time.time() - t0), flush=True)
    for kind, js in jobs.items():
        if js:
            merge_batch(os.path.join(out, 'batch-%s.json' % kind), js)
    got = sum(len(js) for js in jobs.values())
    print('\n%d saved, %d failed -> %s' % (got, len(failed), out))
    for fname, err in failed:
        print('  failed %s: %s' % (fname, err))
    if got:
        print('next: judge them in the demo kit; then copy the batch file into tools/textures/batches/ and run process.py '
              '(surfaces) or cards.py (cut-outs) on this folder.')
    sys.exit(1 if failed and not got else 0)


if __name__ == '__main__':
    main()
