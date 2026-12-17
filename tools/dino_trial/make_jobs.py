"""Writes the dinosaur trial's shot list for godot/tests/dino_trial/dino_shots.gd (TRIAL.md).

  python tools/dino_trial/make_jobs.py <glb dir> <png out dir> <jobs.json> [name ...]

Names default to the first two (velociraptor triceratops). The head close-up aims at the Head bone's rest position.
"""
import json, sys

gdir, out, path = sys.argv[1:4]
names = sys.argv[4:] or ['velociraptor', 'triceratops']
HEAD_M = {'velociraptor': 2.0, 'triceratops': 3.5, 'trex': 4.5, 'apatosaurus': 3.5, 'parasaurolophus': 3.0,
          'stegosaurus': 3.0}   # the head close-up's camera distance, metres
HEADS_ONLY = '--heads' in names
names = [n for n in names if n != '--heads']
shots = []
for d in names:
    hero = dict(dino=d, clip='Idle', t=0.3, yaw=40, pitch=9, dist=1.2)
    for m in ('asis', 'styl', 'real'):
        shots.append(dict(hero, name=f'{d}_{m}', mode=m))
    head = dict(dino=d, clip='Idle', t=0.3, yaw=70, pitch=8, dist_m=HEAD_M.get(d, 3.0), aim_bone='Head', aim=[0, 0, 0])
    for m in ('asis', 'real'):
        shots.append(dict(head, name=f'{d}_{m}_head', mode=m))
    side = dict(dino=d, clip='Idle', t=0.3, yaw=8, pitch=4, dist=1.15)
    shots.append(dict(side, name=f'{d}_wire_asis', mode='asis', wire=True))
    for lod in (0, 1, 2):
        shots.append(dict(side, name=f'{d}_wire_lod{lod}', mode='wire', lod=lod))
        shots.append(dict(side, name=f'{d}_real_lod{lod}', mode='real', lod=lod))
    for clip, t in (('Walk', 0.25), ('Run', 0.5), ('Attack', 0.55), ('Jump', 0.45)):
        for m in ('asis', 'real'):
            shots.append(dict(dino=d, name=f'{d}_{m}_{clip.lower()}', mode=m, clip=clip, t=t, yaw=28, pitch=6, dist=1.25))
if HEADS_ONLY:
    shots = [s for s in shots if s['name'].endswith('_head')]
json.dump({'dir': gdir, 'out': out, 'shots': shots}, open(path, 'w', encoding='utf-8', newline='\n'), indent=1)
print(len(shots), 'shots')
