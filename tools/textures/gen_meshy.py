#!/usr/bin/env python3
"""Generate owed textures through Meshy's text-to-image (the owner's Meshy credits), from core/materials/PROMPTS-NEEDED.md.

Meshy is reached through its connector in a Claude session (the `meshy_text_to_image` and `meshy_get_task_status` tools), not
from this script, so a run has three steps. This script does the two ends; the session does the middle:

    python3 tools/textures/gen_meshy.py plan --ids stone.flag.basalt,card.fern.porcelain   # or --owed; --max N (default 10)
        writes <out>/meshy-jobs.json: per image the id, the file name, the short prompt and its credits; prints the total.
        Nothing is spent. Ids already in the library, a batch file or the archive are skipped, as gen_openai.py does.
    (the session) for each job: meshy_text_to_image {ai_model, prompt, aspect_ratio "1:1"}, then meshy_get_task_status
        {task_id, task_type "text-to-image"}; confirm the credit total with the owner before the first call of a run.
    python3 tools/textures/gen_meshy.py fetch --file <job file> --task <task id> --url "<image url>"
        downloads the image to <out>/<file>, logs it (gen-log.json) and adds its draft record to batch-surfaces.json or
        batch-cards.json, the same drafts gen_openai.py writes. Then judge, process and wire as PROMPTS-NEEDED.md says.

**Short prompts.** Meshy takes at most 600 characters; the full prompts run 700-1300. `short_prompt()` rewrites only the
boilerplate (the base template, the tint sentence, the magenta sentence, "2048x2048") into short forms and keeps every
material line word for word. A prompt still over 600 takes a hand-written short form from `meshy-short.json` (id -> prompt,
in this folder); `plan` lists any that have neither, and skips them.

**Model.** gpt-image-2 (9 credits an image) by default: in the owner's test of 2026-12-01 it beat nano-banana-2 (6) on both a
floor (truer colour; both tiled) and a magenta card (nine distinct fronds on a clean key; nano-banana-2 repeated one frond and
mottled the magenta). `--model` changes it; the credits table is CREDITS below.

Output folder: `~/krator-textures/meshy-<date>/`, outside the repo, as gen_openai.py's.
"""
import argparse, datetime, hashlib, json, os, re, sys, time, urllib.error, urllib.request

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)
import gen_openai as G

LIMIT = 600
CREDITS = {'nano-banana': 3, 'nano-banana-2': 6, 'nano-banana-pro': 9, 'gpt-image-1.5': 9, 'gpt-image-2': 9,
           'gpt-image-2-5-flare': 9, 'gpt-image-2-5-sunburst': 9}
DEFAULT_MODEL = 'gpt-image-2'
SHORT_FILE = os.path.join(HERE, 'meshy-short.json')
MESHY_API = 'https://api.meshy.ai/openapi/v1'
DEFAULT_INBOX = os.path.join(HERE, '_meshy_inbox')

# (pattern, replacement): the boilerplate of the house prompts in short form. Material lines are never touched.
SUBS = [
    (r'(?i)\b(square),\s*2048\s*x\s*2048', r'\1'),
    (r'\b2048\s*x\s*2048,?\s*', ''),
    (r'Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge\.', 'Top-down, flat, filling the frame.'),
    (r'Top-down orthographic view of flat ground filling the whole frame edge to edge\.', 'Top-down flat ground filling the frame.'),
    (r'Orthographic top-down view, a flat, front-on decorative panel filling the whole frame edge to edge\.', 'A flat, front-on decorative panel filling the frame.'),
    (r'filling the whole frame edge to edge', 'filling the frame'),
    (r'Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image\.', 'Flat shadowless scan light.'),
    (r'Flat, even, shadowless lighting\.', 'Flat shadowless light.'),
    (r'No perspective, no objects standing up, no text, no border, no watermark\.', 'No perspective, upright objects, text or border.'),
    (r'No perspective, no objects, no text, no border, no watermark\.', 'No perspective, objects, text or border.'),
    (r'The left edge must continue into the right edge and the top into the bottom\.', 'Edges wrap.'),
    (r'Keep colours natural but slightly muted and even, so the (?:texture|sheet) can be tinted to different palettes without looking stained\.', 'Muted, even colour so it can be tinted.'),
    (r'Full colour: not tinted\.', 'Full colour.'),
    (r'no magenta, pink or purple anywhere in the subject', 'no magenta, pink or purple in the subject'),
    (r'no shadow on the background', 'no shadows'),
    (r'each whole with a clear margin of background all round it', 'each whole with a clear margin'),
    (r'No text, no border, no watermark\.', 'No text.'),
    (r'\s+', ' '),
]


def short_prompt(full):
    s = full
    for pat, rep in SUBS:
        s = re.sub(pat, rep, s)
    return s.strip()


def load_short():
    try:
        with open(SHORT_FILE, encoding='utf-8') as fh:
            return json.load(fh)
    except (OSError, ValueError):
        return {}


def out_dir(a):
    return a.out or os.path.join(os.path.expanduser('~'), 'krator-textures', 'meshy-' + datetime.date.today().isoformat())


def build_jobs(a, out, check_existing=True):
    with open(G.NEEDED, encoding='utf-8') as fh:
        entries, _ = G.parse_prompts(fh.read())
    batches, archived = G.batch_ids(), G.archived_ids()
    by = {e['id']: e for e in entries}
    if a.ids:
        want = [s.strip() for s in a.ids.split(',') if s.strip()]
        missing = [w for w in want if w not in by]
        if missing:
            sys.exit('not in the prompt file: ' + ', '.join(missing))
        picked = [by[w] for w in want]
    elif a.owed:
        picked = entries
    else:
        sys.exit('say what to plan: --ids or --owed (gen_openai.py --list shows what is owed)')
    hand = load_short()
    cost = CREDITS[a.model]
    jobs, skipped, long_ = [], [], []
    for e in picked:
        why = G.delivered(e['id'], batches, archived)
        if why and not a.force:
            skipped.append((e['id'], why))
            continue
        fname = e['id'] + '.png'
        if check_existing and out and os.path.exists(os.path.join(out, *fname.split('/'))):
            skipped.append((e['id'], 'already in the output folder'))
            continue
        sp = hand.get(e['id']) or short_prompt(e['prompt'])
        if len(sp) > LIMIT:
            long_.append((e['id'], len(sp)))
            continue
        jobs.append({'id': e['id'], 'file': fname, 'prompt': sp, 'chars': len(sp), 'model': a.model, 'credits': cost,
                     'full_prompt': e['prompt'], 'hand_short': e['id'] in hand})
    over = jobs[a.max:]
    jobs = jobs[:a.max]
    return jobs, skipped, long_, over, cost


def print_plan_lines(jobs, skipped, long_, over, max_n):
    for pid, why in skipped:
        print('skip  %s (%s)' % (pid, why))
    for pid, n in long_:
        print('long  %s (%d chars: add a short form to tools/textures/meshy-short.json)' % (pid, n))
    for j in jobs:
        print('job   %-42s %3d chars%s' % (j['file'], j['chars'], '  (hand short form)' if j['hand_short'] else ''))
    if over:
        print('not this run (over --max %d): %s' % (max_n, ', '.join(j['id'] for j in over)))


def cmd_plan(a):
    out = out_dir(a)
    jobs, skipped, long_, over, cost = build_jobs(a, out, check_existing=True)
    print_plan_lines(jobs, skipped, long_, over, a.max)
    os.makedirs(out, exist_ok=True)
    with open(os.path.join(out, 'meshy-jobs.json'), 'w', encoding='utf-8', newline='\n') as f:
        json.dump(jobs, f, indent=1, ensure_ascii=False, allow_nan=False)
    print('%d image(s) on %s: %d credits -> %s' % (len(jobs), a.model, cost * len(jobs), os.path.join(out, 'meshy-jobs.json')))


def cmd_fetch(a):
    out = out_dir(a)
    with open(os.path.join(out, 'meshy-jobs.json'), encoding='utf-8') as fh:
        jobs = json.load(fh)
    job = next((j for j in jobs if j['file'] == a.file or j['id'] == a.file), None)
    if not job:
        sys.exit('no job %s in %s' % (a.file, os.path.join(out, 'meshy-jobs.json')))
    if not a.url.startswith('https://') and not a.url.startswith('file:'):
        sys.exit('expected the https image url from meshy_get_task_status')
    raw = urllib.request.urlopen(a.url, timeout=300).read()
    dst = os.path.join(out, *job['file'].split('/'))
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    with open(dst, 'wb') as f:
        f.write(raw)
    logp = os.path.join(out, 'gen-log.json')
    log = json.load(open(logp, encoding='utf-8')) if os.path.exists(logp) else []
    log.append({'id': job['id'], 'file': job['file'], 'model': job['model'], 'provider': 'meshy', 'task_id': a.task,
                'credits': job['credits'], 'sha1': hashlib.sha1(raw).hexdigest(), 'short_prompt': job['prompt'],
                'time': datetime.datetime.now().isoformat(timespec='seconds')})
    with open(logp, 'w', encoding='utf-8', newline='\n') as f:
        json.dump(log, f, indent=1, ensure_ascii=False, allow_nan=False)
    day = datetime.date.today().isoformat()
    kind, rec = G.draft_job(job['id'], job['file'], job['full_prompt'], job['model'], day)
    src = rec['record']['_source']
    src['generator'] = 'Meshy text-to-image (%s, task %s), %s, by tools/textures/gen_meshy.py' % (job['model'], a.task, day)
    src['prompt_sent'] = job['prompt']
    G.merge_batch(os.path.join(out, 'batch-%s.json' % kind), [rec])
    print('saved %s (%d KB) -> batch-%s.json' % (job['file'], len(raw) // 1024, kind))


def meshy_payload(job, a):
    payload = {
        'ai_model': job['model'],
        'prompt': job['prompt'],
        'aspect_ratio': a.aspect_ratio,
    }
    if a.negative_prompt:
        payload['negative_prompt'] = a.negative_prompt
    if a.pose_mode:
        payload['pose_mode'] = a.pose_mode
    return payload


def meshy_request(base, key, path, payload=None, timeout=120):
    url = base.rstrip('/') + path
    data = json.dumps(payload, allow_nan=False).encode('utf-8') if payload is not None else None
    headers = {'Authorization': 'Bearer ' + key}
    if payload is not None:
        headers['Content-Type'] = 'application/json'
    req = urllib.request.Request(url, data=data, headers=headers, method='POST' if payload is not None else 'GET')
    waits = [3, 8, 20]
    while True:
        try:
            with urllib.request.urlopen(req, timeout=timeout) as resp:
                return json.loads(resp.read().decode('utf-8'))
        except urllib.error.HTTPError as e:
            body = e.read().decode('utf-8', 'replace')
            if e.code in (429, 500, 502, 503, 504) and waits:
                w = float(e.headers.get('Retry-After') or waits.pop(0))
                print('  HTTP %d from Meshy, retrying in %.0fs ...' % (e.code, w), flush=True)
                time.sleep(w)
                continue
            raise RuntimeError('Meshy HTTP %d on %s: %s' % (e.code, path, body[:400]))
        except urllib.error.URLError as e:
            if waits:
                w = waits.pop(0)
                print('  network error (%s), retrying in %ds ...' % (e.reason, w), flush=True)
                time.sleep(w)
                continue
            raise RuntimeError('Meshy network error: %s' % e.reason)


def ingest_job_pbr(src_png, kind, rec):
    """Derive Krator PBR maps into core/materials/{library,patterns}/<id>/ using process.py (surfaces/patterns) or cards.py (cut-outs),
    plus arm.jpg (AO=1, Roughness=G, Metalness=B) alongside roughness.png for ORM consumers."""
    out_rel = rec['out'].replace('\\', '/')
    dst_dir = os.path.join(ROOT, *out_rel.split('/'))
    record = dict(rec['record'])
    opts = dict(rec.get('options') or {})
    if kind == 'cards':
        import cards as KCARDS
        prompt_l = (record.get('_source', {}).get('prompt', '') or '').lower()
        if '3 x 3' in prompt_l or '3x3' in prompt_l:
            opts['anchor'] = 'none'
        KCARDS.run_one(src_png, dst_dir, record, opts)
    else:
        import process as KPROC
        from PIL import Image
        import numpy as np
        KPROC.run_one(src_png, dst_dir, record, opts)
        # Also write arm.jpg (R=AO 255, G=roughness, B=metalness) and record it in meta.json maps if requested/useful
        rp = os.path.join(dst_dir, 'roughness.png')
        if os.path.isfile(rp):
            r_u8 = np.asarray(Image.open(rp).convert('L'), dtype=np.uint8)
            ao_u8 = np.full_like(r_u8, 255)
            m_val = int(round(max(0.0, min(1.0, float(rec['record'].get('metal', 0.0)))) * 255.0))
            m_u8 = np.full_like(r_u8, m_val)
            arm = np.stack([ao_u8, r_u8, m_u8], axis=-1)
            Image.fromarray(arm, 'RGB').save(os.path.join(dst_dir, 'arm.jpg'), 'JPEG', quality=92, subsampling=0, optimize=True)
    return out_rel


def cmd_run(a):
    inbox = a.out or DEFAULT_INBOX
    jobs, skipped, long_, over, cost = build_jobs(a, inbox, check_existing=not a.dry_run)
    print_plan_lines(jobs, skipped, long_, over, a.max)
    endpoint = a.api_base.rstrip('/') + '/text-to-image'
    total_credits = cost * len(jobs)
    inbox_rel = os.path.relpath(inbox, ROOT).replace(os.sep, '/') if os.path.abspath(inbox).startswith(ROOT) else inbox.replace(os.sep, '/')
    if a.dry_run:
        print('endpoint: POST %s' % endpoint)
        print('inbox:    %s (ingest=%s)' % (inbox_rel, 'on' if a.ingest else 'off'))
        if jobs:
            preview = meshy_payload(jobs[0], a)
            print('payload preview (%s): %s' % (jobs[0]['id'], json.dumps(preview, ensure_ascii=False, allow_nan=False)))
        print('%d image(s) on %s: %d credits (dry-run: 0 API calls sent)' % (len(jobs), a.model, total_credits))
        return
    key = (os.environ.get('MESHY_API_KEY') or '').strip()
    if not key:
        sys.exit('MESHY_API_KEY is not set in the environment. Export MESHY_API_KEY=<your-meshy-key> to submit tasks, '
                 'or pass --dry-run to preview the batch plan without spending credits.')
    if not jobs:
        print('0 image(s) to submit.')
        return
    os.makedirs(inbox, exist_ok=True)
    manifest_path = os.path.join(inbox, 'manifest.json')
    manifest = json.load(open(manifest_path, encoding='utf-8')) if os.path.isfile(manifest_path) else []
    day = datetime.date.today().isoformat()
    failed = []
    saved = 0
    for idx, job in enumerate(jobs, 1):
        payload = meshy_payload(job, a)
        print('[%d/%d] POST %s (%s, %d credits) ...' % (idx, len(jobs), job['id'], job['model'], job['credits']), flush=True)
        try:
            sub = meshy_request(a.api_base, key, '/text-to-image', payload=payload)
            task_id = sub.get('result') or sub.get('id')
            if not task_id:
                raise RuntimeError('no task id in response: %r' % (sub,))
            t0 = time.time()
            status_obj = None
            while True:
                status_obj = meshy_request(a.api_base, key, '/text-to-image/' + str(task_id))
                st = (status_obj.get('status') or '').upper()
                if st == 'SUCCEEDED':
                    break
                if st in ('FAILED', 'CANCELED', 'CANCELLED', 'EXPIRED'):
                    err_msg = (status_obj.get('task_error') or {}).get('message') or status_obj
                    raise RuntimeError('task %s ended with %s: %s' % (task_id, st, err_msg))
                if time.time() - t0 > a.poll_timeout:
                    raise RuntimeError('task %s timed out after %ds (last status=%s)' % (task_id, a.poll_timeout, st))
                time.sleep(a.poll_interval)
            urls = status_obj.get('image_urls') or ([status_obj['image_url']] if status_obj.get('image_url') else [])
            if not urls:
                raise RuntimeError('task %s SUCCEEDED without image_urls: %r' % (task_id, status_obj))
            raw = urllib.request.urlopen(urls[0], timeout=300).read()
        except Exception as err:
            print('  failed %s: %s' % (job['id'], err), flush=True)
            failed.append((job['id'], str(err)))
            continue
        dst_png = os.path.join(inbox, *job['file'].split('/'))
        os.makedirs(os.path.dirname(dst_png), exist_ok=True)
        with open(dst_png, 'wb') as fh:
            fh.write(raw)
        kind, rec = G.draft_job(job['id'], job['file'], job['full_prompt'], job['model'], day)
        src_meta = rec['record']['_source']
        src_meta['generator'] = 'Meshy text-to-image (%s, task %s), %s, by tools/textures/gen_meshy.py' % (job['model'], task_id, day)
        src_meta['prompt_sent'] = job['prompt']
        G.merge_batch(os.path.join(inbox, 'batch-%s.json' % kind), [rec])
        ingested_to = None
        if a.ingest:
            ingested_to = ingest_job_pbr(dst_png, kind, rec)
        row = {
            'id': job['id'],
            'file': job['file'].replace(os.sep, '/'),
            'task_id': str(task_id),
            'model': job['model'],
            'credits': job['credits'],
            'sha1': hashlib.sha1(raw).hexdigest(),
            'prompt': job['prompt'],
            'ingested_to': ingested_to,
            'time': datetime.datetime.now().isoformat(timespec='seconds'),
        }
        manifest.append(row)
        with open(manifest_path, 'w', encoding='utf-8', newline='\n') as fh:
            json.dump(manifest, fh, indent=1, ensure_ascii=False, allow_nan=False)
            fh.write('\n')
        saved += 1
        print('  saved %s (%d KB)%s' % (job['file'], len(raw) // 1024, (' -> ' + ingested_to) if ingested_to else ''), flush=True)
    print('%d succeeded, %d failed (%d credits spent) -> %s' % (saved, len(failed), saved * cost, inbox_rel))
    if failed:
        sys.exit(1)


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n\n')[0])
    sub = ap.add_subparsers(dest='cmd', required=True)
    p = sub.add_parser('plan')
    p.add_argument('--ids')
    p.add_argument('--owed', action='store_true')
    p.add_argument('--force', action='store_true')
    p.add_argument('--max', type=int, default=10)
    p.add_argument('--model', default=DEFAULT_MODEL, choices=sorted(CREDITS))
    p.add_argument('--out')
    f = sub.add_parser('fetch')
    f.add_argument('--file', required=True, help="the job's file name or id")
    f.add_argument('--task', required=True)
    f.add_argument('--url', required=True)
    f.add_argument('--out')
    r = sub.add_parser('run', help='submit planned prompts to Meshy REST API, poll, download to _meshy_inbox, and ingest PBR maps')
    r.add_argument('--ids')
    r.add_argument('--owed', action='store_true')
    r.add_argument('--force', action='store_true')
    r.add_argument('--max', type=int, default=50)
    r.add_argument('--model', default=DEFAULT_MODEL, choices=sorted(CREDITS))
    r.add_argument('--aspect-ratio', default='1:1')
    r.add_argument('--negative-prompt', default='')
    r.add_argument('--pose-mode', default='')
    r.add_argument('--ingest', dest='ingest', action='store_true', default=True, help='derive PBR maps into core/materials/ (default: on)')
    r.add_argument('--no-ingest', dest='ingest', action='store_false', help='download PNGs only without running PBR derivation')
    r.add_argument('--dry-run', action='store_true', help='print batch plan, payload preview, and credit total without calling Meshy')
    r.add_argument('--poll-interval', type=float, default=5.0)
    r.add_argument('--poll-timeout', type=float, default=600.0)
    r.add_argument('--api-base', default=os.environ.get('KRATOR_MESHY_BASE', MESHY_API), help=argparse.SUPPRESS)
    r.add_argument('--out', help='inbox folder for downloaded PNGs and manifest (default: tools/textures/_meshy_inbox)')
    sub.add_parser('lengths', help='every owed prompt with its short length (what fits in 600)')
    a = ap.parse_args()
    if a.cmd == 'plan':
        cmd_plan(a)
    elif a.cmd == 'fetch':
        cmd_fetch(a)
    elif a.cmd == 'run':
        cmd_run(a)
    else:
        with open(G.NEEDED, encoding='utf-8') as fh:
            entries, _ = G.parse_prompts(fh.read())
        hand = load_short()
        n_ok = 0
        for e in entries:
            sp = hand.get(e['id']) or short_prompt(e['prompt'])
            ok = len(sp) <= LIMIT
            n_ok += ok
            print('%4d %4d %s %s' % (len(e['prompt']), len(sp), 'ok  ' if ok else 'LONG', e['id']))
        print('%d of %d fit in %d characters' % (n_ok, len(entries), LIMIT))


if __name__ == '__main__':
    main()
