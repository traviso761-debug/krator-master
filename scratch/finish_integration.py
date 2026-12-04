import sys, json, os

sys.stdout.reconfigure(encoding='utf-8')

# Update the saved presets on disk!
disk_presets = [
    r'C:\Users\travi\Documents\krator-audio\saved_presets\soundtracks\ancients-valley.json',
    r'C:\Users\travi\Documents\krator-master\core\audio\saved_presets\soundtracks\ancients-valley.json'
]

for dp in disk_presets:
    if os.path.exists(dp):
        with open(dp, 'r', encoding='utf-8') as f:
            stk_data = json.load(f)
        
        # Add bass loop and space arp if missing
        minors = stk_data.setdefault('bed', {}).setdefault('minors', [])
        if not any(m.get('clip') == 'user-ancient-bass-loop' for m in minors):
            minors.insert(0, {
                "id": "minor_av_bass_loop",
                "clip": "user-ancient-bass-loop",
                "name": "Ancient Sub-Bass Synthesizer Rhythm Loop (8.0s)",
                "vol": 0.85,
                "fadeIn": 4.0,
                "fadeOut": 4.0,
                "lockedToMajor": True,
                "chance": 85,
                "every": 35
            })
        if not any(m.get('clip') == 'lotsofsounds-space-arp-f-chord-473996' for m in minors):
            minors.insert(1, {
                "id": "minor_av_space_arp",
                "clip": "lotsofsounds-space-arp-f-chord-473996",
                "name": "Cosmic Space Arp (F Chord Atmosphere)",
                "vol": 0.75,
                "fadeIn": 5.0,
                "fadeOut": 4.0,
                "lockedToMajor": False,
                "chance": 80,
                "every": 50
            })
        
        # Add danger track for bass loop
        danger = stk_data.setdefault('combat', {}).setdefault('dangerTracks', [])
        if not any(d.get('clip') == 'user-ancient-bass-loop' for d in danger):
            danger.append({
                "id": "danger_av_bass_loop",
                "clip": "user-ancient-bass-loop",
                "name": "Ancient Sub-Bass Rhythm (Combat Danger)",
                "vol": 0.90,
                "fadeIn": 2.0,
                "fadeOut": 3.0
            })
        
        with open(dp, 'w', encoding='utf-8') as f:
            json.dump(stk_data, f, indent=2)
        print("✓ Updated disk preset:", dp)

print("Disk presets updated successfully!")
