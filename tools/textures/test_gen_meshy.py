#!/usr/bin/env python3
"""gen_meshy.py offline: no Meshy call, no credits. Checks the short prompts (boilerplate shortened, material lines kept, the
magenta sentence whole on cards, every owed prompt under 600 with meshy-short.json), `plan` (jobs written, credits totalled,
delivered ids skipped, --max), and `fetch` from a local file (image saved, log row, draft batch record with the full prompt
and the prompt sent).

    python3 tools/textures/test_gen_meshy.py
"""
import base64, json, os, pathlib, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import gen_meshy as M
import gen_openai as G

PNG = base64.b64decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR4nGNg+M8AAAMBAQBcKo4NAAAAAElFTkSuQmCC')


def run(*args):
    r = subprocess.run([sys.executable, os.path.join(HERE, 'gen_meshy.py'), *args], capture_output=True, text=True, encoding='utf-8')
    return r.returncode, r.stdout + r.stderr


def main():
    ok = 0
    entries = {e['id']: e for e in G.parse_prompts(open(G.NEEDED, encoding='utf-8').read())[0]}
    hand = M.load_short()
    for pid, e in entries.items():
        sp = hand.get(pid) or M.short_prompt(e['prompt'])
        assert len(sp) <= M.LIMIT, (pid, len(sp))
        if pid.startswith('card.'):
            assert '#ff00ff' in sp and 'no magenta, pink or purple' in sp and 'no grey or white background' in sp, pid
        assert '2048' not in sp, pid
    ok += 1
    # the rest reads a fixture prompt file, not the real list (which runs down as textures are delivered)
    fix = os.path.join(HERE, 'test_prompts_fixture.md')
    os.environ['KRATOR_PROMPTS_NEEDED'] = fix
    entries = {e['id']: e for e in G.parse_prompts(open(fix, encoding='utf-8').read())[0]}
    s = M.short_prompt(entries['test.flag.basalt']['prompt'])
    full = entries['test.flag.basalt']['prompt']
    mat = full[full.index('Material:'):full.index('Keep colours')].strip()
    assert mat in s and s.startswith('Seamless tileable texture, square.') and s.endswith('so it can be tinted.'), s
    ok += 1

    out = tempfile.mkdtemp(prefix='gen-meshy-test-')
    rc, txt = run('plan', '--ids', 'test.flag.basalt,test.brass.plate,test.steel.loader', '--max', '2', '--out', out)
    jobs = json.load(open(os.path.join(out, 'meshy-jobs.json'), encoding='utf-8'))
    assert rc == 0 and len(jobs) == 2 and 'over --max 2' in txt and '18 credits' in txt, txt
    assert all(j['chars'] <= 600 and j['model'] == 'gpt-image-2' for j in jobs)
    ok += 1

    src = os.path.join(out, 'fake.png')
    open(src, 'wb').write(PNG)
    rc, txt = run('fetch', '--file', 'test.flag.basalt.png', '--task', 'task-123', '--url', pathlib.Path(src).as_uri(), '--out', out)
    assert rc == 0, txt
    assert open(os.path.join(out, 'test.flag.basalt.png'), 'rb').read() == PNG
    log = json.load(open(os.path.join(out, 'gen-log.json'), encoding='utf-8'))
    assert log[0]['task_id'] == 'task-123' and log[0]['provider'] == 'meshy'
    b = json.load(open(os.path.join(out, 'batch-surfaces.json'), encoding='utf-8'))
    assert b[0]['record']['id'] == 'test.flag.basalt' and b[0]['record']['_source']['prompt'] == full
    assert b[0]['record']['_source']['prompt_sent'] == jobs[0]['prompt'] and 'Meshy' in b[0]['record']['_source']['generator']
    ok += 1

    rc, txt = run('plan', '--ids', 'test.flag.basalt', '--out', out)
    assert 'already in the output folder' in txt, txt
    rc, txt = run('plan', '--ids', 'ground.brown_mud_02', '--out', out)
    assert rc != 0 and 'not in the prompt file' in txt, txt
    ok += 1

    # test `run --dry-run` and missing MESHY_API_KEY check
    env_no_key = dict(os.environ)
    env_no_key.pop('MESHY_API_KEY', None)
    r_dry = subprocess.run([sys.executable, os.path.join(HERE, 'gen_meshy.py'),
                            'run', '--ids', 'test.flag.basalt,test.brass.plate', '--dry-run', '--out', out],
                           capture_output=True, text=True, encoding='utf-8', env=env_no_key)
    assert r_dry.returncode == 0 and 'endpoint: POST https://api.meshy.ai/openapi/v1/text-to-image' in r_dry.stdout, r_dry.stdout + r_dry.stderr
    assert 'payload preview' in r_dry.stdout and '18 credits (dry-run: 0 API calls sent)' in r_dry.stdout, r_dry.stdout
    r_nokey = subprocess.run([sys.executable, os.path.join(HERE, 'gen_meshy.py'),
                              'run', '--ids', 'test.brass.plate', '--out', out],
                             capture_output=True, text=True, encoding='utf-8', env=env_no_key)
    assert r_nokey.returncode != 0 and 'MESHY_API_KEY is not set' in (r_nokey.stdout + r_nokey.stderr)
    ok += 1

    print('gen_meshy: %d checks pass' % ok)


if __name__ == '__main__':
    main()
