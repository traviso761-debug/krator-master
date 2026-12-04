import json

with open(r'C:\Users\travi\Documents\krator-master\core\audio\data\clips.json', 'r', encoding='utf-8') as f:
    data = json.load(f)

clip_ids = {c['id'] for c in data['clips']}

new_biome_clips = [
    'adobe-ambience-nature-field-windy-02',
    'dailysounds-frogs-trilling',
    'nps-crickets',
    'kenney-jingles-pizzi-01',
    'adobe-weather-ambience-after-rain-drizzle-distant-thunder-insects-swamp-01',
    'pixabay-jungle-crickets-noise-408791',
    'lotsofsounds-fs-69512',
    'freesound-desert-night-cicadas-dune-crickets',
    'mixkit-calm-thunderstorm-jungle-2415',
    'adobe-liquid-mud-dropped-wet-splash-hard-03',
    'ia-cicada-loud-song',
    'lotsofsounds-fs-268580',
    'lotsofsounds-fs-260873',
    'lotsofsounds-fs-322990',
    'lotsofsounds-fs-204915',
    'adobe-aurochs-bison-herd',
    'adobe-drone-production-element-imaging-atonal-steady-constant-heavy-rumble-0',
    'lotsofsounds-fs-103998',
    'lotsofsounds-fs-260999',
    'lotsofsounds-fs-366159',
    'lotsofsounds-fs-222642',
    'lotsofsounds-fs-197302',
    'lotsofsounds-fs-213914',
    'pixabay-robo-alien-menace_cybernetic-alien-creature_fnx-sound-28',
    'lotsofsounds-fs-363092',
    'lotsofsounds-fs-703642',
    'adobe-human-breathe-through-tube-01',
    'lotsofsounds-fs-326869',
    'lotsofsounds-fs-215415',
    'adobe-horror-water-creature-gurgling-01',
    'adobe-ambience-ocean-shore-01',
    'adobe-drone-production-element-imaging-flange-low-tones-electrical-hum-01',
    'adobe-weapon-broad-sword-drop-on-stone-01',
    'lotsofsounds-fs-180015',
    'lotsofsounds-fs-722399',
    'lotsofsounds-fs-476663',
    'lotsofsounds-fs-414402'
]

missing = [c for c in new_biome_clips if c not in clip_ids]
print('Missing clips:', missing)
print(f'Verified: {len(new_biome_clips) - len(missing)} / {len(new_biome_clips)} clips exist in catalog!')
