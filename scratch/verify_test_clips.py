import json

with open(r'C:\Users\travi\Documents\krator-master\core\audio\data\clips.json', 'r', encoding='utf-8') as f:
    data = json.load(f)

clip_ids = {c['id'] for c in data['clips']}

test_clips = [
    'pixabay-deep-jungle-night-crickets-and-cicadas',
    'dailysounds-frogs-trilling',
    'adobe-ambience-nature-field-windy-02',
    'ia-cicada-loud-song',
    'lotsofsounds-fs-453199',
    'lotsofsounds-fs-535541',
    'lotsofsounds-fs-326869',
    'lotsofsounds-fs-414402',
    'lotsofsounds-fs-215415',
    'lotsofsounds-fs-260999',
    'lotsofsounds-fs-615447',
    'lotsofsounds-fs-166086',
    'lotsofsounds-fs-703642',
    'lotsofsounds-fs-69512',
    'lotsofsounds-fs-322990',
    'lotsofsounds-fs-204915',
    'lotsofsounds-fs-222642',
    'lotsofsounds-fs-366159',
    'lotsofsounds-fs-363092',
    'lotsofsounds-fs-213914',
    'lotsofsounds-fs-237210',
    'lotsofsounds-fs-450509',
    'lotsofsounds-fs-103998',
    'lotsofsounds-fs-173932',
    'adobe-ambience-ocean-shore-01',
    'kenney-jingles-pizzi-01',
    'pixabay-mournful-violin1-77966',
    'pixabay-el-violin-long-note-flanger-27946',
    'lotsofsounds-fs-244417',
    'pixabay-mournful-violin2-77967',
    'lotsofsounds-fs-401616',
    'lotsofsounds-fs-446613',
    'lotsofsounds-fs-671464',
    'lotsofsounds-fs-545744',
    'lotsofsounds-fs-320642',
    'lotsofsounds-fs-318638',
    'lotsofsounds-fs-8067',
    'lotsofsounds-fs-679486',
    'lotsofsounds-fs-476663',
    'lotsofsounds-fs-180015',
    'lotsofsounds-fs-57204',
    'lotsofsounds-fs-566346',
    'lotsofsounds-fs-654167',
    'lotsofsounds-fs-240732',
    'lotsofsounds-fs-459561',
    'lotsofsounds-fs-722399',
    'lotsofsounds-fs-243728',
    'lotsofsounds-fs-278903',
    'lotsofsounds-fs-260873',
    'lotsofsounds-fs-268580',
    'lotsofsounds-fs-197302',
    'lotsofsounds-fs-56642',
    'lotsofsounds-fs-754461',
    'lotsofsounds-fs-361667'
]

missing = [c for c in test_clips if c not in clip_ids]
print('Missing clips:', missing)
print(f'Verified {len(test_clips) - len(missing)} / {len(test_clips)} clips exist in catalog!')
