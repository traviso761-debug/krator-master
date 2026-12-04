import json, sys

sys.stdout.reconfigure(encoding='utf-8')

ids = [
    # Spacey Ambience
    'fs-174450',
    'fs-660108',
    'fs-38969',
    'fs-20703',
    'fs-322325',
    # Arpeggios
    'fs-473996',
    'fs-509466',
    'fs-261208',
    'fs-651797',
    # Discordant Noises
    'fs-262357',
    'fs-197302',
    'fs-702184',
    'fs-52301',
    'fs-169013',
    'fs-368719'
]

print("Total target sounds to retrieve:", len(ids))
with open(r'C:\Users\travi\Documents\krator-master\scratch\target_sound_ids.json', 'w', encoding='utf-8') as f:
    json.dump(ids, f)
