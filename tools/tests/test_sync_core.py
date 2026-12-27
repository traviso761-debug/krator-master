#!/usr/bin/env python3
"""godot/tools/sync_core.py in a scratch repo of its own files, a line of text each: core goes over a Godot copy that is behind
it, and never over one that was edited in place, committed or not (two such copies had drifted by 2026-12-24, and a plain run
would have deleted code the game uses). --check says which is which, and --take moves the text named, either way."""
import os, re, shutil, subprocess, sys, tempfile, time

HERE = os.path.dirname(os.path.abspath(__file__))
SCRIPT = os.path.join(HERE, '..', '..', 'godot', 'tools', 'sync_core.py')
ENV = {k: v for k, v in os.environ.items() if not k.startswith('GIT_')}
C, G = 'core/clock/kseason.gd', 'godot/tests/clock/kseason.gd'              # the copy that is edited in place here
C2, G2 = 'core/mask/kmask.gd', 'godot/tests/mask/kmask.gd'                  # and one that never is
fails = 0


def ok(cond, what):
    global fails
    print(('PASS  ' if cond else 'FAIL  ') + what)
    fails += 0 if cond else 1


tmp = tempfile.mkdtemp(prefix='sync_core_')
tick = time.time() + 60           # (each put is written later than all before it, and than what the script has copied)


def put(rel, text):
    global tick
    p = os.path.join(tmp, *rel.split('/'))
    os.makedirs(os.path.dirname(p), exist_ok=True)
    with open(p, 'w', encoding='utf-8', newline='\n') as fh:
        fh.write(text + '\n')
    tick += 60
    os.utime(p, (tick, tick))


def get(rel):
    p = os.path.join(tmp, *rel.split('/'))
    if not os.path.exists(p):
        return None
    with open(p, encoding='utf-8') as fh:
        return fh.read().rstrip('\n')


def git(*a, day=1):
    when = '2026-01-%02dT12:00:00+00:00' % day
    subprocess.run(['git'] + list(a), cwd=tmp, env=dict(ENV, GIT_COMMITTER_DATE=when, GIT_AUTHOR_DATE=when), check=True, capture_output=True)


def commit(day, *paths):
    git('add', '--', *(paths or ['.']))
    git('commit', '-q', '-m', 'day %d' % day, day=day)


def run(*a):
    r = subprocess.run([sys.executable, os.path.join(tmp, 'godot', 'tools', 'sync_core.py')] + list(a), cwd=tmp, env=ENV, capture_output=True, text=True)
    return r.returncode, r.stdout + r.stderr


def line(out, rel):
    return next((ln for ln in out.split('\n') if rel in ln), '')


try:
    os.makedirs(os.path.join(tmp, 'godot', 'tools'))
    os.makedirs(os.path.join(tmp, 'godot', 'data', 'characters'))
    shutil.copyfile(SCRIPT, os.path.join(tmp, 'godot', 'tools', 'sync_core.py'))
    git('init', '-q')
    for k, v in (('user.name', 'test'), ('user.email', 't@example.invalid'), ('commit.gpgsign', 'false'), ('core.autocrlf', 'false')):
        git('config', k, v)
    # every file it knows, from its own words on an empty project
    out = run('--check')[1]
    pairs = re.findall(r'^drift: (\S+) differs from ([^\s,]+)', out, re.M)
    for g, c in pairs:
        put(c, 'one')
    for c, g in re.findall(r'^twin drift: (\S+) \(.*?\) and (\S+) \(', out, re.M):
        put(c, 'twin')
        put(g, 'twin')
    ok(len(pairs) > 50 and (G, C) in pairs and (G2, C2) in pairs, '--check on an empty project names every copy (%d)' % len(pairs))
    rc, out = run()
    ok(rc == 0 and all(get(g) == 'one' for g, c in pairs), 'a plain run writes the copies that are missing')
    rc, out = run()
    ok(rc == 0 and out.strip() == 'in step' and run('--check')[0] == 0, 'and then all is in step')
    commit(1)

    # core goes over a copy that is behind it
    put(C, 'core two')
    rc, out = run()
    ok(rc == 0 and get(G) == 'core two', 'core edited here: copied')
    put(C, 'core three')
    rc, out = run()
    ok(rc == 0 and get(G) == 'core three', 'and edited again, neither committed: copied')
    commit(2)
    put(C, 'core four')
    commit(3)
    rc, out = run('--check')
    ok(rc == 1 and line(out, G) == 'drift: %s differs from %s' % (G, C), 'core committed alone: --check fails, and says no more than that')
    rc, out = run()
    ok(rc == 0 and get(G) == 'core four', 'and it is copied')
    commit(4)

    # and never over one that was edited in place
    put(G, 'written in the copy')
    put(C2, 'core two')
    rc, out = run()
    ok(rc == 1 and get(G) == 'written in the copy' and get(C) == 'core four' and 'not copied: ' + G in out, 'a copy edited here: left alone and named, exit 1')
    ok(get(G2) == 'core two', 'the others are copied all the same')
    commit(5)
    rc, out = run('--check')
    ok(rc == 1 and 'may not have all its text' in line(out, G) and '2026-01-05' in line(out, G), '--check says so of it, and when it was changed')
    rc, out = run()
    ok(rc == 1 and get(G) == 'written in the copy', 'the edit committed: left alone')
    put(C, 'core five, by one who does not know of it')
    rc, out = run()
    ok(rc == 1 and get(G) == 'written in the copy', 'and core edited after that: left alone')
    commit(6)
    put(G, 'written in the copy again')
    put(C2, 'core three')
    commit(7)
    rc, out = run('--take', 'godot')
    ok(get(C).startswith('core five') and get(G2) == 'core two', '--take without a name moves none of these')
    rc, out = run('--take', 'godot', G)
    ok(rc == 0 and get(C) == 'written in the copy again' and get(G2) == 'core two', '--take godot <path>: its text is in core, and no other file is touched')
    rc, out = run()
    ok(rc == 0 and get(G) == 'written in the copy again' and get(G2) == 'core three' and run('--check')[0] == 0, 'a plain run then has all in step')
    commit(8)
    put(C, 'core, in the same commit')
    put(G, 'the copy, in the same commit')
    commit(9)
    rc, out = run()
    ok(rc == 1 and get(G) == 'the copy, in the same commit', 'both changed by one commit, which does not say which is newer: left alone')
    rc, out = run('--take', 'core', 'kseason')
    ok(rc == 0 and get(G) == 'core, in the same commit' and run('--check')[0] == 0, '--take core <name>: core goes over it')
    commit(10)
    put(C, 'core, here')
    put(G, 'the copy, here and later')
    rc, out = run()
    ok(rc == 1 and get(G) == 'the copy, here and later', 'both edited here, the copy last: left alone')
finally:
    shutil.rmtree(tmp, ignore_errors=True)

print('test_sync_core: %d failed' % fails)
sys.exit(1 if fails else 0)
