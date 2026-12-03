#!/usr/bin/env python3
"""gen_openai.py against a fake Images API on localhost: no key, no money. Checks the prompt parser (ids, the table rows'
template, a stand-in named on a wrapped line is not taken for the id), a dry run sends nothing, a run saves the images,
writes the draft batch files (a pattern sheet marked, a card keyed on magenta), retries a 429, and resumes without
asking again.

    python3 tools/textures/test_gen_openai.py
"""
import base64, json, os, subprocess, sys, tempfile, threading
from http.server import BaseHTTPRequestHandler, HTTPServer

HERE = os.path.dirname(os.path.abspath(__file__))
# the tests read a fixture prompt file, not the real list (which runs down as textures are delivered)
os.environ['KRATOR_PROMPTS_NEEDED'] = os.path.join(HERE, 'test_prompts_fixture.md')
sys.path.insert(0, HERE)
import gen_openai as g

PNG = base64.b64encode(bytes.fromhex(
    '89504e470d0a1a0a0000000d4948445200000001000000010806000000'
    '1f15c4890000000d49444154789c6360f8cf000000030101005c2a8e0d0000000049454e44ae426082')).decode()
calls = []
fails = {'left': 1}


class Fake(BaseHTTPRequestHandler):
    def log_message(self, *a):
        pass

    def _send(self, code, obj, headers=None):
        b = json.dumps(obj).encode()
        self.send_response(code)
        for k, v in (headers or {}).items():
            self.send_header(k, v)
        self.send_header('Content-Type', 'application/json')
        self.send_header('Content-Length', str(len(b)))
        self.end_headers()
        self.wfile.write(b)

    def do_GET(self):
        self._send(200, {'data': [{'id': 'gpt-image-1'}, {'id': 'gpt-4o'}]})

    def do_POST(self):
        body = json.loads(self.rfile.read(int(self.headers['Content-Length'])))
        assert self.headers['Authorization'] == 'Bearer test-key-not-real'
        if fails['left']:
            fails['left'] -= 1
            return self._send(429, {'error': {'message': 'slow down'}}, {'Retry-After': '0'})
        calls.append(body)
        self._send(200, {'data': [{'b64_json': PNG}], 'usage': {'total_tokens': 1}})


def run(*args, key=True):
    env = dict(os.environ)
    env.pop('OPENAI_API_KEY', None)
    if key:
        env['OPENAI_API_KEY'] = 'test-key-not-real'
    r = subprocess.run([sys.executable, os.path.join(HERE, 'gen_openai.py'), *args], capture_output=True, text=True,
                       encoding='utf-8', env=env)
    return r.returncode, r.stdout + r.stderr


def main():
    ok = 0
    text = '\n'.join([
        '| id | Material line |', '|---|---|', '| `ground.test.row` | Wet test mud. |', '',
        '```', 'Seamless tileable texture, square. The base template. Material: first block.', '```', '',
        '`ground.test.wrap` (a yard; the stand-in is', '`other.standin` tinted):', '```', 'Material: second.', '```', '',
        '#### `metal.test.head`', '- Used by: `someone`.', '', '```', 'Material: third.', '```'])
    got, unparsed = g.parse_prompts(text)
    ids = [p['id'] for p in got]
    assert ids == ['ground.test.row', 'ground.test.wrap', 'metal.test.head'], ids
    assert got[0]['prompt'] == 'Seamless tileable texture, square. The base template. Material: Wet test mud.', got[0]['prompt']
    assert len(unparsed) == 1 and 'base template' in unparsed[0][1], unparsed   # the id-less block is reported, not sent
    ok += 1

    srv = HTTPServer(('127.0.0.1', 0), Fake)
    threading.Thread(target=srv.serve_forever, daemon=True).start()
    base = 'http://127.0.0.1:%d' % srv.server_port
    out = tempfile.mkdtemp(prefix='gen-openai-test-')
    # examples taken from what the file still owes (ids leave it as they are delivered): a surface, a card, a pattern sheet
    owed = [e for e in g.parse_prompts(open(g.NEEDED, encoding='utf-8').read())[0]
            if not g.delivered(e['id'], g.batch_ids(), g.archived_ids())]
    plain = [e['id'] for e in owed if not e['id'].startswith(('card.', 'patterns/')) and e['prompt'].startswith('Seamless tileable')]
    surface = plain[0]
    card = next(e['id'] for e in owed if e['id'].startswith('card.'))
    pattern = next(e['id'] for e in owed if e['id'].startswith('patterns/'))
    ids = ','.join([surface, card, pattern])

    rc, txt = run('--ids', ids, '--out', out, '--api-base', base, '--price', '0.5', key=False)
    assert rc == 0 and 'dry run' in txt and 'about $1.50' in txt and not calls, txt
    ok += 1

    rc, txt = run('--ids', ids, '--out', out, '--api-base', base, '--go')
    assert rc == 0, txt
    assert len(calls) == 3 and all(c['n'] == 1 and c['model'] for c in calls), calls
    for f in (surface + '.png', card + '.png', pattern + '.png'):
        assert os.path.getsize(os.path.join(out, *f.split('/'))) > 0, f
    surf = json.load(open(os.path.join(out, 'batch-surfaces.json'), encoding='utf-8'))
    cards = json.load(open(os.path.join(out, 'batch-cards.json'), encoding='utf-8'))
    # a pattern sheet's record is keyed <culture>/<name>, as the library's are
    assert sorted(j['record']['id'] for j in surf) == sorted([surface, pattern[len('patterns/'):]])
    assert [j for j in surf if j['out'].startswith('core/materials/patterns/')][0]['options'].get('pattern') is True
    assert cards[0]['record']['id'] == card and cards[0]['options']['key'] == '#ff00ff'
    assert [j for j in surf if j['record']['id'] == surface][0]['record']['_source']['prompt'].startswith('Seamless tileable')
    assert len(json.load(open(os.path.join(out, 'gen-log.json'), encoding='utf-8'))) == 3
    assert 'test-key-not-real' not in txt and 'test-key-not-real' not in open(os.path.join(out, 'gen-log.json'), encoding='utf-8').read()
    ok += 1

    rc, txt = run('--ids', ids, '--out', out, '--api-base', base, '--go')
    assert rc == 0 and len(calls) == 3 and txt.count('already in the output folder') == 3, txt
    ok += 1

    rc, txt = run('--ids', ','.join(plain[1:4]), '--max', '1', '--out', out, '--api-base', base)
    assert 'over --max 1' in txt and txt.count('would send') == 1, txt
    rc, txt = run('--models', '--api-base', base)
    assert rc == 0 and 'gpt-image-1' in txt and 'gpt-4o' not in txt, txt
    ok += 1
    srv.shutdown()
    print('gen_openai: %d checks pass' % ok)


if __name__ == '__main__':
    main()
