
const DATA = {"built":"2026-10-30","local":true,"categories":[{"id":"sfx.combat","kind":"sfx","name":"Combat","blurb":"hits, swings, blocks, gunfire, explosions"},{"id":"sfx.tool","kind":"sfx","name":"Tools and work","blurb":"chopping, mining, sawing, smithing"},{"id":"sfx.move","kind":"sfx","name":"Movement","blurb":"footsteps by surface, cloth, armour, mounts"},{"id":"sfx.creature","kind":"sfx","name":"Creature calls","blurb":"single calls and cries, played as one-shots"},{"id":"sfx.ui","kind":"sfx","name":"Interface","blurb":"menus, notifications"},{"id":"amb.element","kind":"amb","name":"Ambient elements","blurb":"short to medium: rain, surf, a waterfall, wind, a chorus of insects, fire"},{"id":"amb.bed","kind":"bed","name":"Ambient beds","blurb":"long backgrounds: a biome by day or night, a city, a cave"},{"id":"music.ambient","kind":"music","name":"Ambient music","blurb":"sparse pieces and their stems, by biome or region"},{"id":"music.combat","kind":"music","name":"Combat music","blurb":"a biome's combat beat and its intensity layers"},{"id":"raw","kind":"raw","name":"Raw material","blurb":"recordings to cut and process: strange sounds, giant-insect candidates"},{"id":"inst.roundrobin","kind":"inst","name":"Sample Packs & Round-Robins","blurb":"Multi-velocity instrument hits, round-robin tines, isolated note stems, and modular hit banks for step sequencers"}],"statuses":["candidate","approved","rejected","used"],"music":{"_doc":"Music pieces, stems, and combat beats (core/audio/PLAN.md section 4.4, step A5).","pieces":[{"id":"music.hyperjungle.canopy_dawn","name":"Canopy Dawn Chorus","biome":"hyperjungle","dur":65,"fadeIn":4,"fadeOut":3,"hourWeight":[[4,0],[6,1],[9,0.4],[18,0]],"weatherWeight":{"rain":[[0,1],[0.6,0.2]],"wind":[[0,1],[2,0.1]]},"stems":[{"id":"pad","clip":"pixabay-rainforest-33441","role":"pad","vol":0.7,"chance":1},{"id":"flute","clip":"pixabay-bamboo-flute-02-543358","role":"melody","vol":0.85,"chance":0.85},{"id":"coqui","clip":"pixabay-coqui-88362","role":"texture","vol":0.6,"chance":0.7}],"tags":["dawn","peaceful","jungle"]},{"id":"music.hyperjungle.deep_twilight","name":"Deep Jungle Twilight","biome":"hyperjungle","dur":70,"fadeIn":5,"fadeOut":4,"hourWeight":[[16,0.1],[19,1],[23,0.8],[3,0.1]],"weatherWeight":{"rain":[[0,1],[0.5,0.4]]},"stems":[{"id":"pad","clip":"pixabay-rainforest-33441","role":"pad","vol":0.65,"chance":1},{"id":"native_flute","clip":"pixabay-native-flute-transition-5-209643","role":"melody","vol":0.8,"chance":0.8},{"id":"insect_atmo","clip":"pixabay-cricket-19830","role":"texture","vol":0.55,"chance":0.75}],"tags":["dusk","mystic","night"]},{"id":"music.savannah.scrub_solitude","name":"Scrub Solitude","biome":"savannah","dur":60,"fadeIn":4,"fadeOut":3.5,"hourWeight":[[7,0.4],[12,1],[17,0.8],[21,0.1]],"weatherWeight":{"wind":[[0,0.6],[1.5,1]]},"stems":[{"id":"wind_pad","clip":"pixabay-wind-savannah-74120","role":"pad","vol":0.7,"chance":1},{"id":"ney_melody","clip":"sfxmint-flute-note-01","role":"melody","vol":0.8,"chance":0.85},{"id":"distant_horn","clip":"sfxmint-war-horn-02","role":"texture","vol":0.5,"chance":0.6}],"tags":["day","wind","savannah"]},{"id":"music.savannah.stalker_night","name":"Stalker Night","biome":"savannah","dur":75,"fadeIn":5,"fadeOut":4,"hourWeight":[[20,0.5],[23,1],[4,0.9],[6,0.1]],"stems":[{"id":"night_pad","clip":"pixabay-cricket-19830","role":"pad","vol":0.6,"chance":1},{"id":"pan_pipe","clip":"pixabay-pan-pipe_d2-93859","role":"melody","vol":0.85,"chance":0.8},{"id":"harp_pluck","clip":"sfxmint-single-harp-pluck-01","role":"texture","vol":0.6,"chance":0.65}],"tags":["night","sparse","tension"]},{"id":"music.highlands.solitary_horn","name":"Highland Solitary Horn","biome":"highlands","dur":55,"fadeIn":3.5,"fadeOut":3,"stems":[{"id":"french_horn","clip":"sfxmint-french-horn-note-01","role":"melody","vol":0.85,"chance":1},{"id":"harp_stinger","clip":"mixkit-arabian-mystery-harp-2489","role":"texture","vol":0.7,"chance":0.75}],"tags":["mountains","vast","horn"]}],"combatBeats":[{"id":"combat.hyperjungle.cadence","name":"Hyperjungle War Cadence","biome":"hyperjungle","bpm":120,"barLen":4,"stems":{"percussion":"pixabay-battle-warrior-fighting-drums-478210","bass":"mixkit-deep-dark-horror-drum-557","lead":"pixabay-congas-and-woodblock-526722"},"tailClip":"kenney-jingles-hit-11","holdTime":5},{"id":"combat.savannah.drums","name":"Savannah Dune War Drums","biome":"savannah","bpm":110,"barLen":4,"stems":{"percussion":"pixabay-dune-percussion-antigroove-tribal-desert-cinematic-rhyth","bass":"mixkit-cinematic-ancient-drums-heartbeat-487","lead":"pixabay-war-horn-and-drums-512545"},"tailClip":"mixkit-cinematic-mystery-trailer-drum-hit-546","holdTime":4.5}]},"clips":[{"id":"adobe-ambience-helicopter-idling-long-02","legacy":null,"title":"Turbine Drone / Rotocraft Idle Bed","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#ambience-helicopter-idling-long-02","src":"helpx.adobe.com","origFile":"adobe-ambience-helicopter-idling-long-02.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.move","tags":["ambience","helicopter","idling","long","vehicles-boats"],"note":"Deep rhythmic mechanical turbine thrumming and rotor vibration for airborne skiffs.","duration":20,"file":"previews/adobe-ambience-helicopter-idling-long-02.mp3"},{"id":"adobe-ambience-ice-rink-two-people-skate-01","legacy":null,"title":"Cryogenic Ice Blade Fracturing","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#ambience-ice-rink-two-people-skate-01","src":"helpx.adobe.com","origFile":"adobe-ambience-ice-rink-two-people-skate-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["ambience","elements-magic","ice","people","rink","skate","two"],"note":"Sub-zero acoustic shearing and ice glide friction for cryo-magic effects.","duration":20,"file":"previews/adobe-ambience-ice-rink-two-people-skate-01.mp3"},{"id":"adobe-ambience-loading-boat-01","legacy":null,"title":"Harbor Dockside Boat Loading & Rigging","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#ambience-loading-boat-01","src":"helpx.adobe.com","origFile":"adobe-ambience-loading-boat-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.move","tags":["ambience","boat","loading","vehicles-boats"],"note":"Authentic harbor ambience with timber boat motions, creaking mooring lines, and water lapping.","duration":20,"file":"previews/adobe-ambience-loading-boat-01.mp3"},{"id":"adobe-ambience-nature-field-windy-02","legacy":null,"title":"Wasteland Prairie Gale Wind Bed","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#ambience-nature-field-windy-02","src":"helpx.adobe.com","origFile":"adobe-ambience-nature-field-windy-02.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["ambience","field","nature","wind-environment","windy"],"note":"Continuous atmospheric wind sweeping across open scrubland with subtle gust variations.","duration":20,"file":"previews/adobe-ambience-nature-field-windy-02.mp3"},{"id":"adobe-ambience-nature-near-swamp-01","legacy":null,"title":"Mire Wetland Biome Ambiance","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#ambience-nature-near-swamp-01","src":"helpx.adobe.com","origFile":"adobe-ambience-nature-near-swamp-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["ambience","nature","near","swamp","wind-environment"],"note":"Evocative wetland soundscape with ambient breeze, distant rustling rushes, and insect beds.","duration":20,"file":"previews/adobe-ambience-nature-near-swamp-01.mp3"},{"id":"adobe-ambience-ocean-shore-01","legacy":null,"title":"Ocean Shoreline Surf & Breakers","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#ambience-ocean-shore-01","src":"helpx.adobe.com","origFile":"adobe-ambience-ocean-shore-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["ambience","ocean","ocean-water","shore"],"note":"Full fidelity recording of undulating ocean surf breaking over coastal shoals.","duration":20,"file":"previews/adobe-ambience-ocean-shore-01.mp3"},{"id":"adobe-aurochs-bison-herd","legacy":null,"title":"Lowland Aurochs & Bison Herd Bellow","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#aurochs-bison-herd","src":"helpx.adobe.com","origFile":"adobe-aurochs-bison-herd.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["aurochs","bison","cattle","crater-drylands","grazer","lowlands"],"note":"Deep chest bellows and grunts of a heavy wild bovine herd; serves lowland aurochs, plains grazers, and dryland bison.","duration":15,"file":"previews/adobe-aurochs-bison-herd.mp3"},{"id":"adobe-drone-production-element-imaging-alien-bed-01","legacy":null,"title":"Extraterrestrial Relic Resonance Bed","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#drone-production-element-imaging-alien-bed-01","src":"helpx.adobe.com","origFile":"adobe-drone-production-element-imaging-alien-bed-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"raw","tags":["alien","bed","drone","element","imaging","production","scifi-relics-psionics"],"note":"Deep hypnotic harmonic drone bed evoking vast precursor chambers and psionic fields.","duration":20,"file":"previews/adobe-drone-production-element-imaging-alien-bed-01.mp3"},{"id":"adobe-drone-production-element-imaging-atonal-steady-constant-heavy-rumble-0","legacy":null,"title":"Tectonic Psionic Field Sub-Bass Rumble","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#drone-production-element-imaging-atonal-steady-constant-heavy-rumble-0","src":"helpx.adobe.com","origFile":"adobe-drone-production-element-imaging-atonal-steady-constant-heavy-rumble-0.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"raw","tags":["atonal","constant","drone","element","heavy","imaging","production","rumble","scifi-relics-psionics","steady"],"note":"Low-frequency steady subterranean resonance and gravitational disturbance.","duration":20,"file":"previews/adobe-drone-production-element-imaging-atonal-steady-constant-heavy-rumble-0.mp3"},{"id":"adobe-drone-production-element-imaging-flange-low-tones-electrical-hum-01","legacy":null,"title":"Flanged Plasma Reactor Harmonic Hum","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#drone-production-element-imaging-flange-low-tones-electrical-hum-01","src":"helpx.adobe.com","origFile":"adobe-drone-production-element-imaging-flange-low-tones-electrical-hum-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"raw","tags":["drone","electrical","element","flange","hum","imaging","low","production","scifi-relics-psionics","tones"],"note":"Modulated phase-shifted electromagnetic aura surrounding ancient power nodes.","duration":20,"file":"previews/adobe-drone-production-element-imaging-flange-low-tones-electrical-hum-01.mp3"},{"id":"adobe-equine-onager-whinny","legacy":null,"title":"Wild Equine & Onager Snorts","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#equine-onager-whinny","src":"helpx.adobe.com","origFile":"adobe-equine-onager-whinny.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["dunewalker","equine","grazer","kiang","mount","onager"],"note":"Soft whinnies, nostril snorts, and hooves of wild herd equines; serves brine-flat onagers, plateau kiangs, and dunewalkers.","duration":6.8,"file":"previews/adobe-equine-onager-whinny.mp3"},{"id":"adobe-explosion-blast-debris-fire-heavy-crackle-01","legacy":null,"title":"Catastrophic Debris Blast & Fire Crackle","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#explosion-blast-debris-fire-heavy-crackle-01","src":"helpx.adobe.com","origFile":"adobe-explosion-blast-debris-fire-heavy-crackle-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["blast","crackle","debris","explosion","explosions","fire","heavy"],"note":"Massive high-explosive detonation throwing fiery shrapnel with trailing timber crackle.","duration":20,"file":"previews/adobe-explosion-blast-debris-fire-heavy-crackle-01.wav"},{"id":"adobe-explosion-blast-fire-heavy-crackle-01","legacy":null,"title":"Sustained Roaring Blaze & Crackle","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#explosion-blast-fire-heavy-crackle-01","src":"helpx.adobe.com","origFile":"adobe-explosion-blast-fire-heavy-crackle-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["blast","crackle","elements-magic","explosion","fire","heavy"],"note":"Intense chemical or magical firestorm roaring with persistent ember popping.","duration":20,"file":"previews/adobe-explosion-blast-fire-heavy-crackle-01.mp3"},{"id":"adobe-explosion-blast-large-01","legacy":null,"title":"Heavy Shockwave Detonation","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#explosion-blast-large-01","src":"helpx.adobe.com","origFile":"adobe-explosion-blast-large-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["blast","explosion","explosions","large"],"note":"Tremendous concussive explosive blast with deep sub-bass transient impact.","duration":7.37,"file":"previews/adobe-explosion-blast-large-01.wav"},{"id":"adobe-explosion-building-demolition-debris-01","legacy":null,"title":"Structural Collapse Debris Blast","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#explosion-building-demolition-debris-01","src":"helpx.adobe.com","origFile":"adobe-explosion-building-demolition-debris-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["building","debris","demolition","explosion","explosions"],"note":"Heavy masonry collapse and tumbling rubble following structural demolition.","duration":10.27,"file":"previews/adobe-explosion-building-demolition-debris-01.mp3"},{"id":"adobe-explosion-c-4-close-01","legacy":null,"title":"Close-Range Demolition Charge","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#explosion-c-4-close-01","src":"helpx.adobe.com","origFile":"adobe-explosion-c-4-close-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["close","explosion","explosions"],"note":"Sharp fast rise and violent close-proximity blast concussion.","duration":3.03,"file":"previews/adobe-explosion-c-4-close-01.mp3"},{"id":"adobe-foley-footstep-barefoot-squeaky-kitchen-floor-01","legacy":null,"title":"Squeaking Floorboard Footstep","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#foley-footstep-barefoot-squeaky-kitchen-floor-01","src":"helpx.adobe.com","origFile":"adobe-foley-footstep-barefoot-squeaky-kitchen-floor-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.move","tags":["barefoot","floor","foley","footstep","kitchen","movement-foley","squeaky"],"note":"Tense stealth step producing an audible floor creak and timber squeak.","duration":6.16,"file":"previews/adobe-foley-footstep-barefoot-squeaky-kitchen-floor-01.mp3"},{"id":"adobe-foley-footstep-boots-running-on-leaves-and-dirt-01","legacy":null,"title":"Boots Running on Leaves & Soil","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#foley-footstep-boots-running-on-leaves-and-dirt-01","src":"helpx.adobe.com","origFile":"adobe-foley-footstep-boots-running-on-leaves-and-dirt-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.move","tags":["and","boots","dirt","foley","footstep","leaves","movement-foley","running"],"note":"Rapid sequence of footfalls traversing dry jungle foliage and packed earth.","duration":12.84,"file":"previews/adobe-foley-footstep-boots-running-on-leaves-and-dirt-01.mp3"},{"id":"adobe-foley-footstep-boots-walking-on-rock-salt-02","legacy":null,"title":"Crushing Salt / Crystal Strides","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#foley-footstep-boots-walking-on-rock-salt-02","src":"helpx.adobe.com","origFile":"adobe-foley-footstep-boots-walking-on-rock-salt-02.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.move","tags":["boots","foley","footstep","movement-foley","rock","salt","walking"],"note":"Crisp crunching strides over crystalline mineral flats or brittle ice crust.","duration":15.54,"file":"previews/adobe-foley-footstep-boots-walking-on-rock-salt-02.mp3"},{"id":"adobe-foley-footstep-cleats-walking-on-cement-01","legacy":null,"title":"Armored Greaves on Concrete","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#foley-footstep-cleats-walking-on-cement-01","src":"helpx.adobe.com","origFile":"adobe-foley-footstep-cleats-walking-on-cement-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.move","tags":["cement","cleats","foley","footstep","movement-foley","walking"],"note":"Spiked metallic tread clicking firmly across cracked concrete walkway.","duration":3.18,"file":"previews/adobe-foley-footstep-cleats-walking-on-cement-01.mp3"},{"id":"adobe-foley-footstep-cowboy-boots-dirt-debris-jump-single-01","legacy":null,"title":"Heavy Boot Land on Dirt & Debris","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#foley-footstep-cowboy-boots-dirt-debris-jump-single-01","src":"helpx.adobe.com","origFile":"adobe-foley-footstep-cowboy-boots-dirt-debris-jump-single-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.move","tags":["boots","cowboy","debris","dirt","foley","footstep","jump","movement-foley","single"],"note":"Solid foley thud of leather boots landing firmly on loose dirt and gravel.","duration":0.68,"file":"previews/adobe-foley-footstep-cowboy-boots-dirt-debris-jump-single-01.mp3"},{"id":"adobe-horror-beast-screech-01","legacy":null,"title":"Mutant Beast Pain Screech","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#horror-beast-screech-01","src":"helpx.adobe.com","origFile":"adobe-horror-beast-screech-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["beast","horror","mutants-monsters","screech"],"note":"High-pitched piercing screech of an agitated wasteland beast.","duration":3.94,"file":"previews/adobe-horror-beast-screech-01.wav"},{"id":"adobe-horror-dragon-growl-01","legacy":null,"title":"Apex Behemoth Guttural Growl","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#horror-dragon-growl-01","src":"helpx.adobe.com","origFile":"adobe-horror-dragon-growl-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["dragon","growl","horror","mutants-monsters"],"note":"Deep menacing resonant growl of an apex predator monster.","duration":7.8,"file":"previews/adobe-horror-dragon-growl-01.wav"},{"id":"adobe-horror-dragon-snorting-01","legacy":null,"title":"Behemoth Snort & Breath","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#horror-dragon-snorting-01","src":"helpx.adobe.com","origFile":"adobe-horror-dragon-snorting-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["dragon","horror","mutants-monsters","snorting"],"note":"Heavy nostril flare and aggressive snort of an armored brute.","duration":2.5,"file":"previews/adobe-horror-dragon-snorting-01.mp3"},{"id":"adobe-horror-monster-growl-01","legacy":null,"title":"Guttural Mutant Growl","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#horror-monster-growl-01","src":"helpx.adobe.com","origFile":"adobe-horror-monster-growl-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["growl","horror","monster","mutants-monsters"],"note":"Snarling low-end throat vibration of a subterranean monstrosity.","duration":2.55,"file":"previews/adobe-horror-monster-growl-01.mp3"},{"id":"adobe-horror-scary-alien-breathing-01","legacy":null,"title":"Aberrant Alien Respiration","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#horror-scary-alien-breathing-01","src":"helpx.adobe.com","origFile":"adobe-horror-scary-alien-breathing-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["alien","breathing","horror","mutants-monsters","scary"],"note":"Rhythmic otherworldly respiration of an alien bio-organism.","duration":4.17,"file":"previews/adobe-horror-scary-alien-breathing-01.mp3"},{"id":"adobe-horror-scary-human-male-heavy-breathing-03","legacy":null,"title":"Male Heavy Exhaustion Breathing","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#horror-scary-human-male-heavy-breathing-03","src":"helpx.adobe.com","origFile":"adobe-horror-scary-human-male-heavy-breathing-03.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["breathing","exertion-vocals","heavy","horror","human","male","scary"],"note":"Rapid breathless chest heaves and heavy gasping under extreme stamina drain.","duration":13.03,"file":"previews/adobe-horror-scary-human-male-heavy-breathing-03.mp3"},{"id":"adobe-horror-scary-human-male-heavy-panting-fast-01","legacy":null,"title":"Sprint Panting & Breathlessness","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#horror-scary-human-male-heavy-panting-fast-01","src":"helpx.adobe.com","origFile":"adobe-horror-scary-human-male-heavy-panting-fast-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["exertion-vocals","fast","heavy","horror","human","male","panting","scary"],"note":"High-tempo panting vocalization following an intensive sprint or dodge roll.","duration":2.12,"file":"previews/adobe-horror-scary-human-male-heavy-panting-fast-01.mp3"},{"id":"adobe-horror-water-creature-gurgling-01","legacy":null,"title":"Swamp Mutant Gurgle","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#horror-water-creature-gurgling-01","src":"helpx.adobe.com","origFile":"adobe-horror-water-creature-gurgling-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["creature","gurgling","horror","mutants-monsters","water"],"note":"Wet throat vocalization and bubbling snarl of an amphibious predator.","duration":7.61,"file":"previews/adobe-horror-water-creature-gurgling-01.mp3"},{"id":"adobe-human-breathe-through-tube-01","legacy":null,"title":"Hazmat / Gas Mask Respiration","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#human-breathe-through-tube-01","src":"helpx.adobe.com","origFile":"adobe-human-breathe-through-tube-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["breathe","exertion-vocals","human","through","tube"],"note":"Pressurized claustrophobic breathing through an environmental filter mask.","duration":6.1,"file":"previews/adobe-human-breathe-through-tube-01.mp3"},{"id":"adobe-human-crowd-gasp-soft-04","legacy":null,"title":"Distant Ambient Vocal Gasp","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#human-crowd-gasp-soft-04","src":"helpx.adobe.com","origFile":"adobe-human-crowd-gasp-soft-04.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["crowd","exertion-vocals","gasp","human","soft"],"note":"Stifled vocal breath reaction for stealth or crowd tension.","duration":1.24,"file":"previews/adobe-human-crowd-gasp-soft-04.mp3"},{"id":"adobe-human-female-gasp-01","legacy":null,"title":"Sharp Sudden Inhale Gasp","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#human-female-gasp-01","src":"helpx.adobe.com","origFile":"adobe-human-female-gasp-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["exertion-vocals","female","gasp","human"],"note":"Sudden reflex gasp of shock, fall impact, or near-miss reaction.","duration":0.53,"file":"previews/adobe-human-female-gasp-01.mp3"},{"id":"adobe-human-male-clear-throat-caveman-grunt-01","legacy":null,"title":"Melee Attack Effort Grunt","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#human-male-clear-throat-caveman-grunt-01","src":"helpx.adobe.com","origFile":"adobe-human-male-clear-throat-caveman-grunt-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["caveman","clear","exertion-vocals","grunt","human","male","throat"],"note":"Low guttural chest grunt during a heavy melee strike or vault.","duration":1.47,"file":"previews/adobe-human-male-clear-throat-caveman-grunt-01.mp3"},{"id":"adobe-industry-gate-metal-gate-drag-squeak-01","legacy":null,"title":"Armored Bulkhead Drag & Squeak","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#industry-gate-metal-gate-drag-squeak-01","src":"helpx.adobe.com","origFile":"adobe-industry-gate-metal-gate-drag-squeak-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.tool","tags":["doors-hatches-locks","drag","gate","industry","metal","squeak"],"note":"Friction drag of a massive rusted sliding metal door against stone.","duration":3.22,"file":"previews/adobe-industry-gate-metal-gate-drag-squeak-01.mp3"},{"id":"adobe-industry-gate-metal-gate-rattle-creak-and-squeak-01","legacy":null,"title":"Heavy Iron Gate Rattle & Creak","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#industry-gate-metal-gate-rattle-creak-and-squeak-01","src":"helpx.adobe.com","origFile":"adobe-industry-gate-metal-gate-rattle-creak-and-squeak-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.tool","tags":["and","creak","doors-hatches-locks","gate","industry","metal","rattle","squeak"],"note":"Weathered iron perimeter gate groaning and rattling on rusted hinges.","duration":5.32,"file":"previews/adobe-industry-gate-metal-gate-rattle-creak-and-squeak-01.mp3"},{"id":"adobe-industry-hatch-plastic-closing-05","legacy":null,"title":"Pneumatic Hatch Seal & Lock","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#industry-hatch-plastic-closing-05","src":"helpx.adobe.com","origFile":"adobe-industry-hatch-plastic-closing-05.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.tool","tags":["closing","doors-hatches-locks","hatch","industry","plastic"],"note":"Tactile airtight hatch door slamming shut and engaging security seal.","duration":0.21,"file":"previews/adobe-industry-hatch-plastic-closing-05.mp3"},{"id":"adobe-industry-hatch-plastic-opening-01","legacy":null,"title":"Airtight Hatch Depressurize & Open","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#industry-hatch-plastic-opening-01","src":"helpx.adobe.com","origFile":"adobe-industry-hatch-plastic-opening-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.tool","tags":["doors-hatches-locks","hatch","industry","opening","plastic"],"note":"Unlocking latch releasing pressure and popping open hatch access.","duration":0.39,"file":"previews/adobe-industry-hatch-plastic-opening-01.mp3"},{"id":"adobe-industry-hatchet-dropping-on-cement-01","legacy":null,"title":"Forged Steel Tool Impact on Cement","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#industry-hatchet-dropping-on-cement-01","src":"helpx.adobe.com","origFile":"adobe-industry-hatchet-dropping-on-cement-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["cement","dropping","hatchet","industry","robots-collisions"],"note":"Solid metallic clatter of heavy forged tool rebounding across hard concrete.","duration":0.61,"file":"previews/adobe-industry-hatchet-dropping-on-cement-01.mp3"},{"id":"adobe-industry-hydraulic-pump-run-short-01","legacy":null,"title":"Hydraulic Lift Pump Actuation","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#industry-hydraulic-pump-run-short-01","src":"helpx.adobe.com","origFile":"adobe-industry-hydraulic-pump-run-short-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.tool","tags":["hydraulic","industry","machines-tools","pump","run","short"],"note":"Pressurized industrial hydraulic piston humming and engaging machinery.","duration":14.4,"file":"previews/adobe-industry-hydraulic-pump-run-short-01.mp3"},{"id":"adobe-industry-metal-clink-gear-fast-06","legacy":null,"title":"Clockwork Mechanism Gear Train","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#industry-metal-clink-gear-fast-06","src":"helpx.adobe.com","origFile":"adobe-industry-metal-clink-gear-fast-06.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.tool","tags":["clink","fast","gear","industry","machines-tools","metal"],"note":"Rapid interlocking metallic teeth meshing inside an ancient mechanical automaton.","duration":0.32,"file":"previews/adobe-industry-metal-clink-gear-fast-06.mp3"},{"id":"adobe-industry-metal-clink-gear-slow-12","legacy":null,"title":"Heavy Mill Wheel Cog Engagement","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#industry-metal-clink-gear-slow-12","src":"helpx.adobe.com","origFile":"adobe-industry-metal-clink-gear-slow-12.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.tool","tags":["clink","gear","industry","machines-tools","metal","slow"],"note":"Slow rhythmic metallic cog turns and weighted mechanical transfer.","duration":0.54,"file":"previews/adobe-industry-metal-clink-gear-slow-12.mp3"},{"id":"adobe-industry-ratchet-clicking-01","legacy":null,"title":"Mechanical Ratchet & Pawl Winding","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#industry-ratchet-clicking-01","src":"helpx.adobe.com","origFile":"adobe-industry-ratchet-clicking-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.tool","tags":["clicking","industry","machines-tools","ratchet"],"note":"Tactile spring-loaded pawl ticking along a high-torque mechanical gear.","duration":0.55,"file":"previews/adobe-industry-ratchet-clicking-01.mp3"},{"id":"adobe-industry-switch-metal-switch-snapping-closed-01","legacy":null,"title":"Heavy Industrial Contactor Snap","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#industry-switch-metal-switch-snapping-closed-01","src":"helpx.adobe.com","origFile":"adobe-industry-switch-metal-switch-snapping-closed-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["closed","industry","metal","robots-collisions","snapping","switch"],"note":"Substantial magnetic relay and high-amperage mechanical breaker snap.","duration":0.64,"file":"previews/adobe-industry-switch-metal-switch-snapping-closed-01.mp3"},{"id":"adobe-industry-tool-air-compressor-blow-air-quick-01","legacy":null,"title":"Pneumatic Valve Pressure Release","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#industry-tool-air-compressor-blow-air-quick-01","src":"helpx.adobe.com","origFile":"adobe-industry-tool-air-compressor-blow-air-quick-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.tool","tags":["air","blow","compressor","industry","machines-tools","quick","tool"],"note":"High-pressure air jet burst purging industrial pneumatic lines.","duration":0.95,"file":"previews/adobe-industry-tool-air-compressor-blow-air-quick-01.mp3"},{"id":"adobe-liquid-mud-dropped-wet-splash-hard-03","legacy":null,"title":"Viscous Mud Pit Splash","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#liquid-mud-dropped-wet-splash-hard-03","src":"helpx.adobe.com","origFile":"adobe-liquid-mud-dropped-wet-splash-hard-03.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["dropped","hard","liquid","mud","ocean-water","splash","wet"],"note":"Dense slurping mud crater splash under high-velocity footfall or projectile.","duration":1.21,"file":"previews/adobe-liquid-mud-dropped-wet-splash-hard-03.mp3"},{"id":"adobe-liquid-mud-gurgle-03","legacy":null,"title":"Sulfur Mud Pool Bubbling","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#liquid-mud-gurgle-03","src":"helpx.adobe.com","origFile":"adobe-liquid-mud-gurgle-03.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["gurgle","liquid","mud","ocean-water"],"note":"Rhythmic viscous bubbles welling up and bursting in geothermal marsh mire.","duration":0.79,"file":"previews/adobe-liquid-mud-gurgle-03.mp3"},{"id":"adobe-liquid-water-bathtub-splash-01","legacy":null,"title":"Rushing Water Plunge Splash","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#liquid-water-bathtub-splash-01","src":"helpx.adobe.com","origFile":"adobe-liquid-water-bathtub-splash-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["bathtub","liquid","ocean-water","splash","water"],"note":"Resonant water displacement and swirling liquid slosh.","duration":1.07,"file":"previews/adobe-liquid-water-bathtub-splash-01.mp3"},{"id":"adobe-liquid-water-dripping-in-metal-bowl-04","legacy":null,"title":"Rhythmic Water Drip on Metal","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#liquid-water-dripping-in-metal-bowl-04","src":"helpx.adobe.com","origFile":"adobe-liquid-water-dripping-in-metal-bowl-04.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["bowl","dripping","liquid","metal","ocean-water","water"],"note":"Echoing cavern condensation drops striking an old metallic cistern.","duration":2.54,"file":"previews/adobe-liquid-water-dripping-in-metal-bowl-04.mp3"},{"id":"adobe-marsh-waterfowl-ducks","legacy":null,"title":"Marsh Waterfowl Quacking & Water Lapping","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#marsh-waterfowl-ducks","src":"helpx.adobe.com","origFile":"adobe-marsh-waterfowl-ducks.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["duck","lake-diver","marsh","quack","waterfowl","wetland"],"note":"Natural quacking and wing-fluttering of wild ducks and wetland divers in reed shallows.","duration":15,"file":"previews/adobe-marsh-waterfowl-ducks.mp3"},{"id":"adobe-production-element-title-transition-blast-impact-01","legacy":null,"title":"Heavy Titan Armor Concussion Impact","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#production-element-title-transition-blast-impact-01","src":"helpx.adobe.com","origFile":"adobe-production-element-title-transition-blast-impact-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["blast","element","impact","production","robots-collisions","title","transition"],"note":"High-kinetic impact slam rattling robotic chassis and external armor plate.","duration":2.02,"file":"previews/adobe-production-element-title-transition-blast-impact-01.mp3"},{"id":"adobe-production-element-title-transition-electrical-zap-01","legacy":null,"title":"High-Voltage Arc Discharge","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#production-element-title-transition-electrical-zap-01","src":"helpx.adobe.com","origFile":"adobe-production-element-title-transition-electrical-zap-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["electrical","element","elements-magic","production","title","transition","zap"],"note":"Sudden high-voltage electrical zap and plasma discharge snap.","duration":5.56,"file":"previews/adobe-production-element-title-transition-electrical-zap-01.mp3"},{"id":"adobe-production-element-title-transition-electrical-zap-03","legacy":null,"title":"Crackling Lightning Spark Arc","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#production-element-title-transition-electrical-zap-03","src":"helpx.adobe.com","origFile":"adobe-production-element-title-transition-electrical-zap-03.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["electrical","element","elements-magic","production","title","transition","zap"],"note":"Energetic electric arc sizzle and energetic pulse.","duration":1.02,"file":"previews/adobe-production-element-title-transition-electrical-zap-03.mp3"},{"id":"adobe-production-element-title-transition-noise-static-01","legacy":null,"title":"EMP Surge Noise Burst","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#production-element-title-transition-noise-static-01","src":"helpx.adobe.com","origFile":"adobe-production-element-title-transition-noise-static-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["element","hazards-radiation","noise","production","static","title","transition"],"note":"Violent electro-magnetic pulse static sweep disrupting electronic HUD systems.","duration":3.49,"file":"previews/adobe-production-element-title-transition-noise-static-01.mp3"},{"id":"adobe-puma-cougar-snarl","legacy":null,"title":"Mountain Lion & Cougar Snarl","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#puma-cougar-snarl","src":"helpx.adobe.com","origFile":"adobe-puma-cougar-snarl.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["cougar","felid","mountain-lion","predator","puma","southern-highlands"],"note":"Fierce felid snarl and throat hiss for mountain lions, badland cougars, thin-air pumas, and bough panthers.","duration":7.24,"file":"previews/adobe-puma-cougar-snarl.mp3"},{"id":"adobe-raptor-crag-eagle-call","legacy":null,"title":"Crag Eagle & Raptor Screech Call","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#raptor-crag-eagle-call","src":"helpx.adobe.com","origFile":"adobe-raptor-crag-eagle-call.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["bird","burn-hawk","crag-eagle","eagle","flyer","raptor"],"note":"High piercing raptor screech call echoing over crater rims; serves crag eagles, burn-hawks, and carrion condors.","duration":2.47,"file":"previews/adobe-raptor-crag-eagle-call.mp3"},{"id":"adobe-serpent-vine-boa-hiss","legacy":null,"title":"Vine Boa & Serpent Threat Hiss","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#serpent-vine-boa-hiss","src":"helpx.adobe.com","origFile":"adobe-serpent-vine-boa-hiss.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["boa","hiss","hyperjungle","rattlesnake","reptile","snake"],"note":"Prolonged aggressive reptile hiss for hyperjungle vine boas, desert rattlesnakes, and the Dalab lizard.","duration":1.96,"file":"previews/adobe-serpent-vine-boa-hiss.mp3"},{"id":"adobe-sports-backpack-shake-rattle-slow-02","legacy":null,"title":"Survival Rucksack Inventory Rattle","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#sports-backpack-shake-rattle-slow-02","src":"helpx.adobe.com","origFile":"adobe-sports-backpack-shake-rattle-slow-02.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.ui","tags":["backpack","rattle","shake","slow","sports","ui-inventory-scavenging"],"note":"Tactile rustle of nylon straps, canteens, and survival gear shifting inside an explorer's backpack.","duration":17.21,"file":"previews/adobe-sports-backpack-shake-rattle-slow-02.mp3"},{"id":"adobe-sports-bag-duffle-bag-drop-cement-floor-01","legacy":null,"title":"Heavy Gear Bag Drop on Floor","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#sports-bag-duffle-bag-drop-cement-floor-01","src":"helpx.adobe.com","origFile":"adobe-sports-bag-duffle-bag-drop-cement-floor-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.ui","tags":["bag","cement","drop","duffle","floor","sports","ui-inventory-scavenging"],"note":"Weighted impact foley of dropping a scavenged supply kit onto a bunker floor.","duration":1.22,"file":"previews/adobe-sports-bag-duffle-bag-drop-cement-floor-01.mp3"},{"id":"adobe-sports-bag-duffle-bag-lift-ground-03","legacy":null,"title":"Supply Duffel Hoist Foley","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#sports-bag-duffle-bag-lift-ground-03","src":"helpx.adobe.com","origFile":"adobe-sports-bag-duffle-bag-lift-ground-03.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.ui","tags":["bag","duffle","ground","lift","sports","ui-inventory-scavenging"],"note":"Lifting and shouldering heavy scavenged rations and scrap.","duration":2.35,"file":"previews/adobe-sports-bag-duffle-bag-lift-ground-03.mp3"},{"id":"adobe-technology-computer-laptop-keyboard-pushing-space-bar-04","legacy":null,"title":"Terminal Keystroke Actuation","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#technology-computer-laptop-keyboard-pushing-space-bar-04","src":"helpx.adobe.com","origFile":"adobe-technology-computer-laptop-keyboard-pushing-space-bar-04.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.ui","tags":["bar","computer","keyboard","laptop","pushing","space","technology","ui-inventory-scavenging"],"note":"Solid tactile terminal keypress for entering access codes into ancient mainframe consoles.","duration":0.55,"file":"previews/adobe-technology-computer-laptop-keyboard-pushing-space-bar-04.mp3"},{"id":"adobe-technology-controller-button-clicking-02","legacy":null,"title":"Tactile Controller Push-Button Click","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#technology-controller-button-clicking-02","src":"helpx.adobe.com","origFile":"adobe-technology-controller-button-clicking-02.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.ui","tags":["button","clicking","controller","technology","ui-inventory-scavenging"],"note":"Crisp mechanical interface click for UI menu selection and weapon toggles.","duration":0.32,"file":"previews/adobe-technology-controller-button-clicking-02.mp3"},{"id":"adobe-technology-electronic-buttons-arcade-game-buttons-single-01","legacy":null,"title":"Industrial Console Micro-Switch","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#technology-electronic-buttons-arcade-game-buttons-single-01","src":"helpx.adobe.com","origFile":"adobe-technology-electronic-buttons-arcade-game-buttons-single-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.ui","tags":["arcade","buttons","electronic","game","single","technology","ui-inventory-scavenging"],"note":"Spring-action micro-switch actuation for retro-tech computer terminals.","duration":0.32,"file":"previews/adobe-technology-electronic-buttons-arcade-game-buttons-single-01.mp3"},{"id":"adobe-technology-electronic-radio-static-01","legacy":null,"title":"Ionizing Atmospheric Radio Squelch","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#technology-electronic-radio-static-01","src":"helpx.adobe.com","origFile":"adobe-technology-electronic-radio-static-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["electronic","hazards-radiation","radio","static","technology"],"note":"Continuous analog radio static and electromagnetic interference from radioactive fallout.","duration":11.09,"file":"previews/adobe-technology-electronic-radio-static-01.mp3"},{"id":"adobe-technology-electronic-tv-static-01","legacy":null,"title":"White Noise Radiation Static","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#technology-electronic-tv-static-01","src":"helpx.adobe.com","origFile":"adobe-technology-electronic-tv-static-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["electronic","hazards-radiation","static","technology"],"note":"Dense high-frequency white noise static indicative of sensor saturation or nuclear haze.","duration":29.12,"file":"previews/adobe-technology-electronic-tv-static-01.mp3"},{"id":"adobe-weapon-armor-hit-01","legacy":null,"title":"Armor Strike Impact","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#weapon-armor-hit-01","src":"helpx.adobe.com","origFile":"adobe-weapon-armor-hit-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["armor","combat","hit","weapon"],"note":"Heavy blunt melee strike impacting iron plate armor.","duration":0.58,"file":"previews/adobe-weapon-armor-hit-01.mp3"},{"id":"adobe-weapon-arrow-shot-01","legacy":null,"title":"Arrow Shot Whistle","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#weapon-arrow-shot-01","src":"helpx.adobe.com","origFile":"adobe-weapon-arrow-shot-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["arrow","combat","shot","weapon"],"note":"High-tension arrow released from bow string whizzing through air.","duration":0.36,"file":"previews/adobe-weapon-arrow-shot-01.wav"},{"id":"adobe-weapon-axe-hit-metal-01","legacy":null,"title":"Axe Heavy Hit Metal","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#weapon-axe-hit-metal-01","src":"helpx.adobe.com","origFile":"adobe-weapon-axe-hit-metal-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["axe","combat","hit","metal","weapon"],"note":"Serrated combat axe slamming into iron sheet or shield.","duration":0.35,"file":"previews/adobe-weapon-axe-hit-metal-01.wav"},{"id":"adobe-weapon-bow-and-arrow-thump-01","legacy":null,"title":"Bow & Arrow Target Thump","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#weapon-bow-and-arrow-thump-01","src":"helpx.adobe.com","origFile":"adobe-weapon-bow-and-arrow-thump-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["and","arrow","bow","combat","thump","weapon"],"note":"Arrow projectile embedding deeply into wooden target.","duration":0.25,"file":"previews/adobe-weapon-bow-and-arrow-thump-01.mp3"},{"id":"adobe-weapon-bow-cross-bow-01","legacy":null,"title":"Crossbow Mechanical Discharge","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#weapon-bow-cross-bow-01","src":"helpx.adobe.com","origFile":"adobe-weapon-bow-cross-bow-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["bow","combat","cross","weapon"],"note":"Mechanical crossbow trigger release and bolt launch.","duration":0.63,"file":"previews/adobe-weapon-bow-cross-bow-01.mp3"},{"id":"adobe-weapon-broad-sword-drop-on-stone-01","legacy":null,"title":"Broadsword Drop on Stone","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#weapon-broad-sword-drop-on-stone-01","src":"helpx.adobe.com","origFile":"adobe-weapon-broad-sword-drop-on-stone-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["broad","combat","drop","stone","sword","weapon"],"note":"Heavy steel broadsword falling and clattering onto hard stone ground.","duration":0.69,"file":"previews/adobe-weapon-broad-sword-drop-on-stone-01.mp3"},{"id":"adobe-weapon-broad-sword-hit-metal-deflect-01","legacy":null,"title":"Broadsword Metal Deflect Clash","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#weapon-broad-sword-hit-metal-deflect-01","src":"helpx.adobe.com","origFile":"adobe-weapon-broad-sword-hit-metal-deflect-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["broad","combat","deflect","hit","metal","sword","weapon"],"note":"Resonant steel broadsword blade parrying and deflecting off metal plate.","duration":0.23,"file":"previews/adobe-weapon-broad-sword-hit-metal-deflect-01.wav"},{"id":"adobe-weapon-cannon-fire-01","legacy":null,"title":"Heavy Cannon Ordnance Fire","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#weapon-cannon-fire-01","src":"helpx.adobe.com","origFile":"adobe-weapon-cannon-fire-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["cannon","combat","fire","weapon"],"note":"Deep concussive black powder cannon discharge with acoustic tail.","duration":3.58,"file":"previews/adobe-weapon-cannon-fire-01.mp3"},{"id":"adobe-weather-ambience-after-rain-drizzle-distant-thunder-insects-swamp-01","legacy":null,"title":"Post-Storm Swamp Thunder & Rain","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#weather-ambience-after-rain-drizzle-distant-thunder-insects-swamp-01","src":"helpx.adobe.com","origFile":"adobe-weather-ambience-after-rain-drizzle-distant-thunder-insects-swamp-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["after","ambience","distant","drizzle","insects","rain","swamp","thunder","weather","wind-environment"],"note":"Rich humid atmosphere featuring post-rain canopy drips, distant rolling thunder, and marsh cicadas.","duration":20,"file":"previews/adobe-weather-ambience-after-rain-drizzle-distant-thunder-insects-swamp-01.mp3"},{"id":"adobe-weather-ambience-heavy-rain-downpour-splatty-01","legacy":null,"title":"Torrential Tropical Downpour","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#weather-ambience-heavy-rain-downpour-splatty-01","src":"helpx.adobe.com","origFile":"adobe-weather-ambience-heavy-rain-downpour-splatty-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["ambience","downpour","heavy","rain","splatty","weather","wind-environment"],"note":"Intense rainfall cascading against broadleaves and saturating soil.","duration":20,"file":"previews/adobe-weather-ambience-heavy-rain-downpour-splatty-01.mp3"},{"id":"adobe-weather-storm-lightning-bolt-crash-crack-01","legacy":null,"title":"Direct Lightning Bolt Strike","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#weather-storm-lightning-bolt-crash-crack-01","src":"helpx.adobe.com","origFile":"adobe-weather-storm-lightning-bolt-crash-crack-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["bolt","crack","crash","elements-magic","lightning","storm","weather"],"note":"Violent atmospheric thunder strike splitting the sky with instantaneous sonic boom.","duration":7.05,"file":"previews/adobe-weather-storm-lightning-bolt-crash-crack-01.mp3"},{"id":"adobe-wolf-highland-howl","legacy":null,"title":"Highland Wolf Lone Howl","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#wolf-highland-howl","src":"helpx.adobe.com","origFile":"adobe-wolf-highland-howl.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["canid","highlands","howl","northern-highlands","predator","wolf"],"note":"Mournful resonant wolf howl echoing across subalpine crags; serves the grey highland wolf and abyss hyena.","duration":4.43,"file":"previews/adobe-wolf-highland-howl.mp3"},{"id":"adobe-wolf-predator-growl","legacy":null,"title":"Highland Wolf Aggressive Growl","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#wolf-predator-growl","src":"helpx.adobe.com","origFile":"adobe-wolf-predator-growl.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["aggression","canid","growl","predator","wolf"],"note":"Low guttural predator snarl and warning growl for wild highland wolves and red dire-foxes.","duration":11.89,"file":"previews/adobe-wolf-predator-growl.mp3"},{"id":"citizendj-variety-stage-mimicry","legacy":"citizendj-variety-stage-mimicry","title":"Vaudeville Animal & Bird Mimicry","user":"unnamed performers","page":"https://citizen-dj.labs.loc.gov/loc-variety-stage/explore/","src":"Library of Congress","origFile":"citizendj-variety-stage-mimicry.mp3","license":"pd-age","lic":"Public domain","credit":"","share":true,"category":"raw","tags":["loc-mimicry","strange"],"note":"Citizen DJ / Library of Congress · Public Domain · early 20th century wildlife vocal impressions","duration":158.28,"file":"previews/citizendj-variety-stage-mimicry.mp3"},{"id":"creatorassets-merchant-coins-clink","legacy":null,"title":"Merchant Coins Clink 01","user":"CreatorAssets","page":"https://creatorassets.com/audio/coins-clink","src":"creatorassets.com","origFile":"creatorassets-merchant-coins-clink.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.ui","tags":["clink","coins","currency","foley","market-traders","shopkeepers-assistants"],"note":"Clear brass coin exchange between customer and market stall merchant.","duration":1.01,"file":"previews/creatorassets-merchant-coins-clink.mp3"},{"id":"dailysounds-airlock-open-close","legacy":null,"title":"Airlock Pressure Chamber Open and Close","user":"DailySounds","page":"https://dailysounds.org/sound/airlock-open-close/","src":"dailysounds.org","origFile":"Airlock_Open_Close_DailySounds.mp3","license":"rf-dailysounds","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.move","tags":["airlock","ancients-valley","door","hatch","pneumatic","pressure","sci-fi"],"note":"Downloaded from DailySounds (dailysounds.org). Original filename: Airlock_Open_Close_DailySounds.mp3","duration":22.41,"file":"previews/dailysounds-airlock-open-close.mp3"},{"id":"dailysounds-alien-tools","legacy":null,"title":"Alien Tools Mechanical Whir and Clicks","user":"DailySounds","page":"https://dailysounds.org/sound/alien-tools/","src":"dailysounds.org","origFile":"Alien_Tools_DailySounds.mp3","license":"rf-dailysounds","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.interface","tags":["alien","ancients-valley","clicks","mechanical","relic","technology","tools"],"note":"Downloaded from DailySounds (dailysounds.org). Original filename: Alien_Tools_DailySounds.mp3","duration":16.1,"file":"previews/dailysounds-alien-tools.mp3"},{"id":"dailysounds-ambulance-sirens","legacy":null,"title":"Emergency Response Siren Pulse","user":"DailySounds","page":"https://dailysounds.org/sound/ambulance-sirens/","src":"dailysounds.org","origFile":"Ambulance_Sirens_DailySounds.mp3","license":"rf-dailysounds","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.interface","tags":["alarm","emergency","horn","siren","warning"],"note":"Downloaded from DailySounds (dailysounds.org). Original filename: Ambulance_Sirens_DailySounds.mp3","duration":27.14,"file":"previews/dailysounds-ambulance-sirens.mp3"},{"id":"dailysounds-ancient-activation","legacy":null,"title":"Ancient Relic Power Activation Hum","user":"DailySounds","page":"https://dailysounds.org/sound/ancient-activation/","src":"dailysounds.org","origFile":"Ancient_Activation_DailySounds.mp3","license":"rf-dailysounds","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"raw","tags":["activation","ancient","ancients-valley","energy","hum","power","relic"],"note":"Downloaded from DailySounds (dailysounds.org). Original filename: Ancient_Activation_DailySounds.mp3","duration":18.19,"file":"previews/dailysounds-ancient-activation.mp3"},{"id":"dailysounds-beam-transporter-short","legacy":null,"title":"Matter Transporter Beam Hum","user":"DailySounds","page":"https://dailysounds.org/sound/beam-me-up-scotty-short/","src":"dailysounds.org","origFile":"Beam_Me_Up_Scotty_Short_DailySounds.mp3","license":"rf-dailysounds","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.move","tags":["beam","energy","sci-fi","teleport","transporter"],"note":"Downloaded from DailySounds (dailysounds.org). Original filename: Beam_Me_Up_Scotty_Short_DailySounds.mp3","duration":31.56,"file":"previews/dailysounds-beam-transporter-short.mp3"},{"id":"dailysounds-blown-circuit","legacy":null,"title":"Blown Electrical Circuit Arc and Pop","user":"DailySounds","page":"https://dailysounds.org/sound/blown-circut/","src":"dailysounds.org","origFile":"Blown_Circut_DailySounds.mp3","license":"rf-dailysounds","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.impact","tags":["arc","blown","circuit","electric","hazard","short","spark"],"note":"Downloaded from DailySounds (dailysounds.org). Original filename: Blown_Circut_DailySounds.mp3","duration":9.44,"file":"previews/dailysounds-blown-circuit.mp3"},{"id":"dailysounds-chupacabra-call","legacy":null,"title":"Chupacabra Mutant Predator Shriek Call","user":"DailySounds","page":"https://dailysounds.org/sound/chupacabra-call/","src":"dailysounds.org","origFile":"Chupacabra_Call_DailySounds.mp3","license":"rf-dailysounds","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["call","chupacabra","creature","fauna","mutant","predator","screech"],"note":"Downloaded from DailySounds (dailysounds.org). Original filename: Chupacabra_Call_DailySounds.mp3","duration":46.08,"file":"previews/dailysounds-chupacabra-call.mp3"},{"id":"dailysounds-computer-talk","legacy":null,"title":"Retro Arcology Computer Data Chatter","user":"DailySounds","page":"https://dailysounds.org/sound/computer-talk/","src":"dailysounds.org","origFile":"Computer_Talk_DailySounds.mp3","license":"rf-dailysounds","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.interface","tags":["computer","data","digital","processing","sci-fi","terminal"],"note":"Downloaded from DailySounds (dailysounds.org). Original filename: Computer_Talk_DailySounds.mp3","duration":48.4,"file":"previews/dailysounds-computer-talk.mp3"},{"id":"dailysounds-creepy-electronic-scan","legacy":null,"title":"Creepy Electronic Radar Sweep Scan","user":"DailySounds","page":"https://dailysounds.org/sound/creepy-electronic-scan/","src":"dailysounds.org","origFile":"Creepy_Electronic_Scan_DailySounds.mp3","license":"rf-dailysounds","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["ancients-valley","creepy","electronic","radar","scan","sensor","sweep"],"note":"Downloaded from DailySounds (dailysounds.org). Original filename: Creepy_Electronic_Scan_DailySounds.mp3","duration":37.48,"file":"previews/dailysounds-creepy-electronic-scan.mp3"},{"id":"dailysounds-crowd-chatter","legacy":null,"title":"Settlement Plaza Crowd Chatter","user":"DailySounds","page":"https://dailysounds.org/sound/crowd-chatter/","src":"dailysounds.org","origFile":"Crowd_Chatter_DailySounds.mp3","license":"rf-dailysounds","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.bed","tags":["chatter","crowd","market","people","settlement","town","voices"],"note":"Downloaded from DailySounds (dailysounds.org). Original filename: Crowd_Chatter_DailySounds.mp3","duration":15.43,"file":"previews/dailysounds-crowd-chatter.mp3"},{"id":"dailysounds-decompression-hiss-long","legacy":null,"title":"Long Pneumatic Decompression Valve Hiss","user":"DailySounds","page":"https://dailysounds.org/sound/decompression-hiss-long/","src":"dailysounds.org","origFile":"Decompression_Hiss_Long_DailySounds.mp3","license":"rf-dailysounds","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["decompression","gas","hiss","pneumatic","pressure","steam","valve"],"note":"Downloaded from DailySounds (dailysounds.org). Original filename: Decompression_Hiss_Long_DailySounds.mp3","duration":16.39,"file":"previews/dailysounds-decompression-hiss-long.mp3"},{"id":"dailysounds-digital-geiger-counter","legacy":null,"title":"Digital Geiger Counter Radiation Clicks","user":"DailySounds","page":"https://dailysounds.org/sound/digital-geiger-counter/","src":"dailysounds.org","origFile":"Digital_Geiger_Counter_DailySounds.mp3","license":"rf-dailysounds","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["ancients-valley","clicks","counter","geiger","hazard","radiation","toxic"],"note":"Downloaded from DailySounds (dailysounds.org). Original filename: Digital_Geiger_Counter_DailySounds.mp3","duration":47.82,"file":"previews/dailysounds-digital-geiger-counter.mp3"},{"id":"dailysounds-dolphin-clicks","legacy":null,"title":"Marine Dolphin Echolocation Clicks","user":"DailySounds","page":"https://dailysounds.org/sound/dolphin-clicks/","src":"dailysounds.org","origFile":"Dolphin_Clicks_DailySounds.mp3","license":"rf-dailysounds","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["clicks","dolphin","echolocation","fauna","marine","sonar"],"note":"Downloaded from DailySounds (dailysounds.org). Original filename: Dolphin_Clicks_DailySounds.mp3","duration":32.01,"file":"previews/dailysounds-dolphin-clicks.mp3"},{"id":"dailysounds-dolphins-solo","legacy":null,"title":"Solo Marine Dolphin Whistle","user":"DailySounds","page":"https://dailysounds.org/sound/dolphins-solo/","src":"dailysounds.org","origFile":"Dolphins_Solo_DailySounds.mp3","license":"rf-dailysounds","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["dolphin","fauna","marine","ocean","water","whistle"],"note":"Downloaded from DailySounds (dailysounds.org). Original filename: Dolphins_Solo_DailySounds.mp3","duration":14.24,"file":"previews/dailysounds-dolphins-solo.mp3"},{"id":"dailysounds-firetruck-sirens-horns","legacy":null,"title":"Industrial Klaxon Alarm and Horn","user":"DailySounds","page":"https://dailysounds.org/sound/firetruck-sirens-and-horns/","src":"dailysounds.org","origFile":"Firetruck_Sirens_And_Horns_DailySounds.mp3","license":"rf-dailysounds","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.interface","tags":["alarm","horn","intruder","klaxon","siren","warning"],"note":"Downloaded from DailySounds (dailysounds.org). Original filename: Firetruck_Sirens_And_Horns_DailySounds.mp3","duration":30.88,"file":"previews/dailysounds-firetruck-sirens-horns.mp3"},{"id":"dailysounds-frogs-trilling","legacy":null,"title":"Wetland Tree Frogs Trilling Chorus","user":"DailySounds","page":"https://dailysounds.org/sound/frogs-trilling/","src":"dailysounds.org","origFile":"Frogs_Trilling_DailySounds.mp3","license":"rf-dailysounds","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["fauna","frogs","hyperjungle","nature","swamp","trill","wetland"],"note":"Downloaded from DailySounds (dailysounds.org). Original filename: Frogs_Trilling_DailySounds.mp3","duration":64.75,"file":"previews/dailysounds-frogs-trilling.mp3"},{"id":"dailysounds-fuel-pump","legacy":null,"title":"Fuel Refinery Mechanism Pump Idle","user":"DailySounds","page":"https://dailysounds.org/sound/fuel-pump/","src":"dailysounds.org","origFile":"Fuel_Pump_DailySounds.mp3","license":"rf-dailysounds","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["engine","fuel","industrial","machinery","motor","pump"],"note":"Downloaded from DailySounds (dailysounds.org). Original filename: Fuel_Pump_DailySounds.mp3","duration":36.65,"file":"previews/dailysounds-fuel-pump.mp3"},{"id":"dailysounds-ghost-inside-the-machine","legacy":null,"title":"Ghost in the Machine Resonant Tonal Drone","user":"DailySounds","page":"https://dailysounds.org/sound/ghost-inside-the-machine/","src":"dailysounds.org","origFile":"Ghost_Inside_the_Machine_DailySounds.mp3","license":"rf-dailysounds","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"raw","tags":["ambient","ancients-valley","drone","eerie","ghost","machine","resonance"],"note":"Downloaded from DailySounds (dailysounds.org). Original filename: Ghost_Inside_the_Machine_DailySounds.mp3","duration":22.71,"file":"previews/dailysounds-ghost-inside-the-machine.mp3"},{"id":"dailysounds-ghost-ship-sonar","legacy":null,"title":"Derelict Ghost Ship Subsurface Sonar Ping","user":"DailySounds","page":"https://dailysounds.org/sound/ghost-ship-sonar/","src":"dailysounds.org","origFile":"Ghost_Ship_Sonar_DailySounds.mp3","license":"rf-dailysounds","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["echo","eerie","ghost-ship","ping","sonar","subsurface","water"],"note":"Downloaded from DailySounds (dailysounds.org). Original filename: Ghost_Ship_Sonar_DailySounds.mp3","duration":62.46,"file":"previews/dailysounds-ghost-ship-sonar.mp3"},{"id":"dailysounds-howling-coyotes","legacy":null,"title":"Pack of Coyotes Midnight Howl Chorus","user":"DailySounds","page":"https://dailysounds.org/sound/howling-coyotes/","src":"dailysounds.org","origFile":"Howling_Coyotes_DailySounds.mp3","license":"rf-dailysounds","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["coyotes","fauna","howl","night","pack","predator","savannah"],"note":"Downloaded from DailySounds (dailysounds.org). Original filename: Howling_Coyotes_DailySounds.mp3","duration":60.56,"file":"previews/dailysounds-howling-coyotes.mp3"},{"id":"dailysounds-jetpack-ignite-fly","legacy":null,"title":"Jetpack Thruster Ignition and Flight Burn","user":"DailySounds","page":"https://dailysounds.org/sound/jetpack-ignite-and-fly/","src":"dailysounds.org","origFile":"Jetpack_Ignite_and_Fly_DailySounds.mp3","license":"rf-dailysounds","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.move","tags":["flight","ignition","jetpack","propulsion","rocket","thruster"],"note":"Downloaded from DailySounds (dailysounds.org). Original filename: Jetpack_Ignite_and_Fly_DailySounds.mp3","duration":17.7,"file":"previews/dailysounds-jetpack-ignite-fly.mp3"},{"id":"dailysounds-jungle-owl","legacy":null,"title":"Canopy Jungle Owl Night Call","user":"DailySounds","page":"https://dailysounds.org/sound/jungle-owl/","src":"dailysounds.org","origFile":"Jungle_Owl_DailySounds.mp3","license":"rf-dailysounds","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["bird","call","fauna","hyperjungle","jungle","night","owl"],"note":"Downloaded from DailySounds (dailysounds.org). Original filename: Jungle_Owl_DailySounds.mp3","duration":16.86,"file":"previews/dailysounds-jungle-owl.mp3"},{"id":"dailysounds-lightsaber-energy-hum","legacy":null,"title":"Plasma Energy Blade Idle Hum","user":"DailySounds","page":"https://dailysounds.org/sound/lightsaber-energy-hum/","src":"dailysounds.org","origFile":"Lightsaber_Energy_Hum_DailySounds.mp3","license":"rf-dailysounds","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"raw","tags":["blade","buzz","energy","hum","plasma","sci-fi","weapon"],"note":"Downloaded from DailySounds (dailysounds.org). Original filename: Lightsaber_Energy_Hum_DailySounds.mp3","duration":29.46,"file":"previews/dailysounds-lightsaber-energy-hum.mp3"},{"id":"dailysounds-magic-teleport-poof","legacy":null,"title":"Blink Teleport Atmospheric Poof","user":"DailySounds","page":"https://dailysounds.org/sound/magic-teleport-poof/","src":"dailysounds.org","origFile":"Magic_Teleport_Poof_DailySounds.mp3","license":"rf-dailysounds","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.impact","tags":["burst","magic","poof","spell","teleport","whoosh"],"note":"Downloaded from DailySounds (dailysounds.org). Original filename: Magic_Teleport_Poof_DailySounds.mp3","duration":5.14,"file":"previews/dailysounds-magic-teleport-poof.mp3"},{"id":"dailysounds-modem-waiting-connection","legacy":null,"title":"Analog Data Handshake Line Drone","user":"DailySounds","page":"https://dailysounds.org/sound/modem-waiting-for-connection/","src":"dailysounds.org","origFile":"Modem_Waiting_for_Connection_DailySounds.mp3","license":"rf-dailysounds","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["carrier","handshake","modem","signal","static","telecom"],"note":"Downloaded from DailySounds (dailysounds.org). Original filename: Modem_Waiting_for_Connection_DailySounds.mp3","duration":15.13,"file":"previews/dailysounds-modem-waiting-connection.mp3"},{"id":"dailysounds-nuclear-meltdown-klaxon","legacy":null,"title":"Reactor Core Critical Meltdown Warning Klaxon","user":"DailySounds","page":"https://dailysounds.org/sound/nuclear-plant-meltdown/","src":"dailysounds.org","origFile":"Nuclear_Plant_Meltdown_DailySounds.mp3","license":"rf-dailysounds","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.interface","tags":["alarm","hazard","klaxon","meltdown","nuclear","reactor","warning"],"note":"Downloaded from DailySounds (dailysounds.org). Original filename: Nuclear_Plant_Meltdown_DailySounds.mp3","duration":22.72,"file":"previews/dailysounds-nuclear-meltdown-klaxon.mp3"},{"id":"dailysounds-otter-whales","legacy":null,"title":"Deep Ocean Whale Song Resonance","user":"DailySounds","page":"https://dailysounds.org/sound/otter-whales/","src":"dailysounds.org","origFile":"Otter_Whales_DailySounds.mp3","license":"rf-dailysounds","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["call","deep","fauna","marine","ocean","song","water","whale"],"note":"Downloaded from DailySounds (dailysounds.org). Original filename: Otter_Whales_DailySounds.mp3","duration":30.77,"file":"previews/dailysounds-otter-whales.mp3"},{"id":"dailysounds-radar-white-noise","legacy":null,"title":"High-Frequency Radar Static White Noise","user":"DailySounds","page":"https://dailysounds.org/sound/radar-white-noise/","src":"dailysounds.org","origFile":"Radar_White_Noise_DailySounds.mp3","license":"rf-dailysounds","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["hiss","noise","radar","radio","static","white-noise"],"note":"Downloaded from DailySounds (dailysounds.org). Original filename: Radar_White_Noise_DailySounds.mp3","duration":55.03,"file":"previews/dailysounds-radar-white-noise.mp3"},{"id":"dailysounds-restaurant-kitchen-ambience","legacy":null,"title":"Tavern Kitchen Cooking and Clatter Ambience","user":"DailySounds","page":"https://dailysounds.org/sound/resturant-kitchen-ambiance/","src":"dailysounds.org","origFile":"Resturant_Kitchen_Ambiance_DailySounds.mp3","license":"rf-dailysounds","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.bed","tags":["clatter","cooking","dishes","kitchen","pans","settlement","tavern"],"note":"Downloaded from DailySounds (dailysounds.org). Original filename: Resturant_Kitchen_Ambiance_DailySounds.mp3","duration":60.4,"file":"previews/dailysounds-restaurant-kitchen-ambience.mp3"},{"id":"dailysounds-scifi-blast-door","legacy":null,"title":"Heavy Hydraulic Blast Door Slide","user":"DailySounds","page":"https://dailysounds.org/sound/si-fi-door-sound/","src":"dailysounds.org","origFile":"SI_FI_Door_Sound_DailySounds.mp3","license":"rf-dailysounds","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.move","tags":["airlock","blast-door","door","hydraulic","sci-fi","slide"],"note":"Downloaded from DailySounds (dailysounds.org). Original filename: SI_FI_Door_Sound_DailySounds.mp3","duration":20.04,"file":"previews/dailysounds-scifi-blast-door.mp3"},{"id":"dailysounds-single-frog-calls","legacy":null,"title":"Solitary Marsh Bullfrog Croak","user":"DailySounds","page":"https://dailysounds.org/sound/single-frog-calls/","src":"dailysounds.org","origFile":"Single_Frog_Calls_DailySounds.mp3","license":"rf-dailysounds","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["croak","fauna","frog","hyperjungle","marsh","solitary","swamp"],"note":"Downloaded from DailySounds (dailysounds.org). Original filename: Single_Frog_Calls_DailySounds.mp3","duration":6.48,"file":"previews/dailysounds-single-frog-calls.mp3"},{"id":"dailysounds-solar-resonance","legacy":null,"title":"Deep Solar Flare Harmonic Resonance Bed","user":"DailySounds","page":"https://dailysounds.org/sound/solar-resonanace/","src":"dailysounds.org","origFile":"Solar_Resonanace_DailySounds.mp3","license":"rf-dailysounds","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["ancients-valley","drone","harmonic","mystic","resonance","solar","space"],"note":"Downloaded from DailySounds (dailysounds.org). Original filename: Solar_Resonanace_DailySounds.mp3","duration":124.04,"file":"previews/dailysounds-solar-resonance.mp3"},{"id":"dailysounds-subway-arrive-ambience","legacy":null,"title":"Rail Transport Train Platform Arrival","user":"DailySounds","page":"https://dailysounds.org/sound/track-subway-arrive-ambiance/","src":"dailysounds.org","origFile":"Track_Subway_Arrive_Ambiance_DailySounds.mp3","license":"rf-dailysounds","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.bed","tags":["arrival","rail","rumble","station","subway","train","transit"],"note":"Downloaded from DailySounds (dailysounds.org). Original filename: Track_Subway_Arrive_Ambiance_DailySounds.mp3","duration":34.43,"file":"previews/dailysounds-subway-arrive-ambience.mp3"},{"id":"dailysounds-tractor-wont-start","legacy":null,"title":"Combustion Engine Starter Sputter and Choke","user":"DailySounds","page":"https://dailysounds.org/sound/tractor-won-t-start/","src":"dailysounds.org","origFile":"Tractor_Won_t_Start_DailySounds.mp3","license":"rf-dailysounds","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.impact","tags":["choke","engine","fail","mechanical","motor","sputter","starter"],"note":"Downloaded from DailySounds (dailysounds.org). Original filename: Tractor_Won_t_Start_DailySounds.mp3","duration":8.46,"file":"previews/dailysounds-tractor-wont-start.mp3"},{"id":"dailysounds-underwater-ventilator","legacy":null,"title":"Submerged Life Support Ventilator Breathing","user":"DailySounds","page":"https://dailysounds.org/sound/underwater-ventilator/","src":"dailysounds.org","origFile":"Underwater_Ventilator_DailySounds.mp3","license":"rf-dailysounds","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["air","breathing","regulator","scuba","underwater","ventilator","water"],"note":"Downloaded from DailySounds (dailysounds.org). Original filename: Underwater_Ventilator_DailySounds.mp3","duration":20.38,"file":"previews/dailysounds-underwater-ventilator.mp3"},{"id":"dailysounds-vulture-sounds","legacy":null,"title":"Savannah Carrion Vulture Hiss and Screech","user":"DailySounds","page":"https://dailysounds.org/sound/vulturing-vulture-sounds/","src":"dailysounds.org","origFile":"Vulturing_Vulture_Sounds_DailySounds.mp3","license":"rf-dailysounds","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["bird","carrion","fauna","savannah","scavenger","screech","vulture"],"note":"Downloaded from DailySounds (dailysounds.org). Original filename: Vulturing_Vulture_Sounds_DailySounds.mp3","duration":28.54,"file":"previews/dailysounds-vulture-sounds.mp3"},{"id":"dailysounds-worp-worp-alien-gun","legacy":null,"title":"Energy Blaster Worp Pulse Discharge","user":"DailySounds","page":"https://dailysounds.org/sound/worp-worp-alien-gun/","src":"dailysounds.org","origFile":"Worp_Worp_Alien_Gun_DailySounds.mp3","license":"rf-dailysounds","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.impact","tags":["alien","blaster","discharge","gun","laser","pulse","weapon"],"note":"Downloaded from DailySounds (dailysounds.org). Original filename: Worp_Worp_Alien_Gun_DailySounds.mp3","duration":32.36,"file":"previews/dailysounds-worp-worp-alien-gun.mp3"},{"id":"fs-123044","legacy":"123044","title":"howler_monkey_jungle_4.wav","user":"itsmrjack","page":"https://freesound.org/people/itsmrjack/sounds/123044/","src":"Freesound","origFile":"123044.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.creature","tags":["howl","primate"],"note":"","duration":68.006,"file":"previews/fs-123044.mp3"},{"id":"fs-171945","legacy":"171945","title":"LowWhalesong.wav","user":"RebekahDay","page":"https://freesound.org/people/RebekahDay/sounds/171945/","src":"Freesound","origFile":"171945.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"raw","tags":["strange"],"note":"try 2x for a far-off canopy beast","duration":16.0195,"file":"previews/fs-171945.mp3"},{"id":"fs-201502","legacy":"201502","title":"bees or wasps hum buzz in tree by the sea.wav","user":"martian","page":"https://freesound.org/people/martian/sounds/201502/","src":"Freesound","origFile":"201502.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.element","tags":["insect"],"note":"pitch down for the big flyers","duration":61.3547,"file":"previews/fs-201502.mp3"},{"id":"fs-202876","legacy":"202876","title":"African savanna 2.wav","user":"AugustSandberg","page":"https://freesound.org/people/AugustSandberg/sounds/202876/","src":"Freesound","origFile":"202876.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.bed","tags":["savannah"],"note":"the savannah base","duration":113.837,"file":"previews/fs-202876.mp3"},{"id":"fs-240549","legacy":"240549","title":"Dragonfly caught in net, wing movement","user":"jaegrover","page":"https://freesound.org/people/jaegrover/sounds/240549/","src":"Freesound","origFile":"240549.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"raw","tags":["dragonfly-wings","giant-insect","insect"],"note":"dry papery wing beats of a netted dragonfly; at 0.25x a stiff, clattering giant wing","duration":44.976,"file":"previews/fs-240549.mp3"},{"id":"fs-256873","legacy":"256873","title":"Jungle Night Geko or Monkey Call Creepy","user":"JamboME","page":"https://freesound.org/people/JamboME/sounds/256873/","src":"Freesound","origFile":"256873.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.creature","tags":["call"],"note":"","duration":35.5668,"file":"previews/fs-256873.mp3"},{"id":"fs-270411","legacy":"270411","title":"Fire-bellied toads in a windy spring day","user":"darthbaul","page":"https://freesound.org/people/darthbaul/sounds/270411/","src":"Freesound","origFile":"270411.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.creature","tags":["call","fire-bellied-toads"],"note":"fire-bellied toads' mournful 'oop' calls in wind; first 120 s; eerie at 0.5x","duration":120.007,"file":"previews/fs-270411.mp3"},{"id":"fs-271673","legacy":"271673","title":"garden pond hydrophone","user":"odilonmarcenaro","page":"https://freesound.org/people/odilonmarcenaro/sounds/271673/","src":"Freesound","origFile":"271673.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.bed","tags":["lake"],"note":"garden pond hydrophone: bubbles and ticks under the surface","duration":118.647,"file":"previews/fs-271673.mp3"},{"id":"fs-333225","legacy":"333225","title":"Bako National Park, Borneo Island, Rain Forest Ambience daytime 01.10.2013 Roland R-26 OMNI Mics.wav","user":"gladkiy","page":"https://freesound.org/people/gladkiy/sounds/333225/","src":"Freesound","origFile":"333225.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.bed","tags":["day","hyperjungle","hyperjungle-s"],"note":"the base of the day bed","duration":63.8417,"file":"previews/fs-333225.mp3"},{"id":"fs-394966","legacy":"394966","title":"Spring Peepers - field recording","user":"briankenny","page":"https://freesound.org/people/briankenny/sounds/394966/","src":"Freesound","origFile":"394966.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.creature","tags":["call","spring-peepers"],"note":"spring peeper chorus; at 0.25x the peeps become slow sonar pings","duration":58.932,"file":"previews/fs-394966.mp3"},{"id":"fs-408650","legacy":"408650","title":"Tinamu Tao singing in the Amazonian Rainforest","user":"felix.blume","page":"https://freesound.org/people/felix.blume/sounds/408650/","src":"Freesound","origFile":"408650.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.creature","tags":["call"],"note":"try 0.5x for something large in the canopy","duration":600.642,"file":"previews/fs-408650.mp3"},{"id":"fs-414248","legacy":"414248","title":"Howler Monkeys","user":"FlyingMarmot","page":"https://freesound.org/people/FlyingMarmot/sounds/414248/","src":"Freesound","origFile":"414248.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.creature","tags":["howl","primate"],"note":"","duration":82.9054,"file":"previews/fs-414248.mp3"},{"id":"fs-423711","legacy":"423711","title":"Jungle, Tropical birds and insects","user":"myrinvp","page":"https://freesound.org/people/myrinvp/sounds/423711/","src":"Freesound","origFile":"423711.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.bed","tags":["day","hyperjungle","hyperjungle-s"],"note":"","duration":39.9866,"file":"previews/fs-423711.mp3"},{"id":"fs-424763","legacy":"424763","title":"Jungle_Choco 01.wav","user":"jaime_enrique","page":"https://freesound.org/people/jaime_enrique/sounds/424763/","src":"Freesound","origFile":"424763.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.bed","tags":["hyperjungle","hyperjungle-s","night"],"note":"the most downloaded CC0 jungle night","duration":60.4467,"file":"previews/fs-424763.mp3"},{"id":"fs-429590","legacy":"429590","title":"Pacific Treefrogs in Mating Season","user":"superfreq","page":"https://freesound.org/people/superfreq/sounds/429590/","src":"Freesound","origFile":"429590.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.creature","tags":["call","treefrog-bed"],"note":"CC0 · rapid interlocking 'rib-bit' chorus","duration":88.3274,"file":"previews/fs-429590.mp3"},{"id":"fs-437955","legacy":"437955","title":"G12-23-Gibbons Hooting.wav","user":"craigsmith","page":"https://freesound.org/people/craigsmith/sounds/437955/","src":"Freesound","origFile":"437955.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.creature","tags":["call"],"note":"a call that answers across the valley","duration":50.2616,"file":"previews/fs-437955.mp3"},{"id":"fs-454356","legacy":"454356","title":"wind drone howl tunnel stairwell5 eerie.flac","user":"kyles","page":"https://freesound.org/people/kyles/sounds/454356/","src":"Freesound","origFile":"454356.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.element","tags":["howl-bamboo","wind"],"note":"","duration":63.75,"file":"previews/fs-454356.mp3"},{"id":"fs-462863","legacy":"462863","title":"Common toad (Bufo bufo)","user":"Breviceps","page":"https://freesound.org/people/Breviceps/sounds/462863/","src":"Freesound","origFile":"462863.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.creature","tags":["call","common-toad"],"note":"European common toad's soft quacking croaks","duration":11.4,"file":"previews/fs-462863.mp3"},{"id":"fs-466955","legacy":"466955","title":"Night close to a river, crickets and frogs, bird sometimes.","user":"felix.blume","page":"https://freesound.org/people/felix.blume/sounds/466955/","src":"Freesound","origFile":"466955.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.bed","tags":["hyperjungle","hyperjungle-n","quiet"],"note":"thin it out: N has few animals left","duration":171.606,"file":"previews/fs-466955.mp3"},{"id":"fs-474421","legacy":"474421","title":"Grasshopper on microphone! (grasshopper close up)","user":"Zsombor99","page":"https://freesound.org/people/Zsombor99/sounds/474421/","src":"Freesound","origFile":"474421.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"raw","tags":["giant-insect","grasshopper-close","insect"],"note":"grasshopper stridulating right on the microphone; 0.25x gives a wooden ratchet a metre long","duration":34.92,"file":"previews/fs-474421.mp3"},{"id":"fs-477400","legacy":"477400","title":"Borneo Rain Forest Cicada.mp3","user":"Astounded","page":"https://freesound.org/people/Astounded/sounds/477400/","src":"Freesound","origFile":"477400.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.element","tags":["insect"],"note":"the dusk swell; layer it into a wall","duration":1502.85,"file":"previews/fs-477400.mp3"},{"id":"fs-486390","legacy":"486390","title":"Barred Owl Calling","user":"danielmcadams","page":"https://freesound.org/people/danielmcadams/sounds/486390/","src":"Freesound","origFile":"486390.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.creature","tags":["barred-owl","bird","temperate"],"note":"the \"who cooks for you\" call; slowed, a laughing beast","duration":44.0744,"file":"previews/fs-486390.mp3"},{"id":"fs-486437","legacy":"486437","title":"Nature, Cicadas, Night, Forest, Rainforest, Jungle, Malaysia, Penang (Zoom F8n, DPA 4060)","user":"Marcel Gnauk","page":"https://freesound.org/people/FreeToUseSounds/sounds/486437/","src":"Freesound","origFile":"486437.mp3","license":"cc-by-3.0","lic":"CC BY 3.0: credit the recordist","credit":"\"Nature, Cicadas, Night, Forest, Rainforest, Jungle, Malaysia, Penang (Zoom F8n, DPA 4060)\" by Marcel Gnauk, https://freesound.org/people/FreeToUseSounds/sounds/486437/, Creative Commons Attribution 3.0 (https://creativecommons.org/licenses/by/3.0/)","share":true,"category":"amb.element","tags":["insect"],"note":"Marcel Gnauk (Freesound): piercing Penang night cicadas (DPA 4060)","duration":129.55,"file":"previews/fs-486437.mp3"},{"id":"fs-493058","legacy":"493058","title":"Periodical Cicada Chorus at Keystone State Park Pennsylvania","user":"heyheymaimai","page":"https://freesound.org/people/heyheymaimai/sounds/493058/","src":"Freesound","origFile":"493058.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.element","tags":["17-year-cicada","insect"],"note":"a periodical cicada wall; try 0.25x for a swarm of giants","duration":24.6874,"file":"previews/fs-493058.mp3"},{"id":"fs-498407","legacy":"498407","title":"Soprano pipistrelle bat, time-expanded","user":"iainmccurdy","page":"https://freesound.org/people/iainmccurdy/sounds/498407/","src":"Freesound","origFile":"498407.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.creature","tags":["bat","pipistrelle"],"note":"soprano pipistrelle echolocation, time-expanded; clicks and sweeps","duration":32.832,"file":"previews/fs-498407.mp3"},{"id":"fs-513290","legacy":"513290","title":"jungle-creature call","user":"charlesart","page":"https://freesound.org/people/charlesart/sounds/513290/","src":"Freesound","origFile":"513290.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"raw","tags":["strange"],"note":"","duration":3.77905,"file":"previews/fs-513290.mp3"},{"id":"fs-519662","legacy":"519662","title":"17-year periodical cicadas, Virginia 2020","user":"mpuffenbarger","page":"https://freesound.org/people/mpuffenbarger/sounds/519662/","src":"Freesound","origFile":"519662.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.element","tags":["17-year-cicadas","insect"],"note":"Magicicada chorus, Virginia 2020; an eerie pulsing wall of sound","duration":44.184,"file":"previews/fs-519662.mp3"},{"id":"fs-520882","legacy":"520882","title":"Wasp from different positions","user":"pimstoltz","page":"https://freesound.org/people/pimstoltz/sounds/520882/","src":"Freesound","origFile":"520882.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"raw","tags":["giant-insect","insect","wasp-pass"],"note":"a wasp circling the mic from all sides; slowed 4x it is a giant flyby with doppler","duration":120,"file":"previews/fs-520882.mp3"},{"id":"fs-523906","legacy":"523906","title":"Frogs Croaking / Night Atmosphere / Rain","user":"Beetlemuse","page":"https://freesound.org/people/Beetlemuse/sounds/523906/","src":"Freesound","origFile":"523906.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.creature","tags":["call","night-rain"],"note":"frogs croaking in the rain","duration":66.241,"file":"previews/fs-523906.mp3"},{"id":"fs-524918","legacy":"524918","title":"Rainforest Insects 1","user":"Evil_Ear_Recordings","page":"https://freesound.org/people/Evil_Ear_Recordings/sounds/524918/","src":"Freesound","origFile":"524918.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.bed","tags":["hyperjungle","hyperjungle-savage"],"note":"try 0.5x: the chorus gets heavier and closer","duration":76.9727,"file":"previews/fs-524918.mp3"},{"id":"fs-527844","legacy":"527844","title":"Alligator Growls 02.wav","user":"D.jones","page":"https://freesound.org/people/D.jones/sounds/527844/","src":"Freesound","origFile":"527844.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"raw","tags":["predator-growl","strange"],"note":"CC0 · sub-bass wet reptilian throat growl; try 0.5x for giant beasts","duration":9.88472,"file":"previews/fs-527844.mp3"},{"id":"fs-547898","legacy":"547898","title":"Madagascar hissing cockroach (Gromphadorhina portentosa) hissing","user":"nicotep","page":"https://freesound.org/people/nicotep/sounds/547898/","src":"Freesound","origFile":"547898.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"raw","tags":["giant-insect","hissing-roach","insect"],"note":"long breathy hisses from a Madagascar roach; at 0.3x it becomes a giant's exhalation, layer under mandible clicks","duration":120.007,"file":"previews/fs-547898.mp3"},{"id":"fs-548490","legacy":"548490","title":"European nightjar churring (Caprimulgus europaeus)","user":"joakgust","page":"https://freesound.org/people/joakgust/sounds/548490/","src":"Freesound","origFile":"548490.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.creature","tags":["bird","nightjar-churr","temperate"],"note":"European nightjar's long mechanical churr; first 120 s; a perfect alien engine hum at 0.5x","duration":120,"file":"previews/fs-548490.mp3"},{"id":"fs-570203","legacy":"570203","title":"Dragonfly flying by","user":"RatBird","page":"https://freesound.org/people/RatBird/sounds/570203/","src":"Freesound","origFile":"570203.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.element","tags":["dragonfly-flyby","insect"],"note":"a 2 s dragonfly pass; usable as a quick whoosh at 0.5x","duration":1.992,"file":"previews/fs-570203.mp3"},{"id":"fs-572768","legacy":"572768","title":"whip-poor-wills at night","user":"mycompasstv","page":"https://freesound.org/people/mycompasstv/sounds/572768/","src":"Freesound","origFile":"572768.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.creature","tags":["bird","temperate","whip-poor-will"],"note":"whip-poor-wills at night; relentless repetition for an unsettling night","duration":39.471,"file":"previews/fs-572768.mp3"},{"id":"fs-574139","legacy":"574139","title":"Rainforest_frogs.wav","user":"Jim-Bretherick","page":"https://freesound.org/people/Jim-Bretherick/sounds/574139/","src":"Freesound","origFile":"574139.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.creature","tags":["call"],"note":"already processed: granular frogs","duration":60.2012,"file":"previews/fs-574139.mp3"},{"id":"fs-574328","legacy":"574328","title":"Rainforest_frogs2 copy.wav","user":"Jim-Bretherick","page":"https://freesound.org/people/Jim-Bretherick/sounds/574328/","src":"Freesound","origFile":"574328.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.creature","tags":["call"],"note":"its second version","duration":118.335,"file":"previews/fs-574328.mp3"},{"id":"fs-574555","legacy":"574555","title":"Wind howl moan gusts window Stratford 190427.flac","user":"TRP","page":"https://freesound.org/people/TRP/sounds/574555/","src":"Freesound","origFile":"574555.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.element","tags":["howl-bamboo","wind"],"note":"","duration":292.765,"file":"previews/fs-574555.mp3"},{"id":"fs-575899","legacy":"575899","title":"Single bumblebee","user":"VMan533","page":"https://freesound.org/people/VMan533/sounds/575899/","src":"Freesound","origFile":"575899.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.element","tags":["bumblebee","insect"],"note":"one bumblebee close up; 0.5x for a fat, lazy drone","duration":43.056,"file":"previews/fs-575899.mp3"},{"id":"fs-576082","legacy":"576082","title":"Brood X periodical cicadas, medium and far distance","user":"editfour","page":"https://freesound.org/people/editfour/sounds/576082/","src":"Freesound","origFile":"576082.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.element","tags":["brood-x","insect"],"note":"Brood X cicadas at middle and far distance; good bed, pitch down for an alien summer","duration":35.056,"file":"previews/fs-576082.mp3"},{"id":"fs-577366","legacy":"577366","title":"Electronic Cicadas .wav","user":"Jim-Bretherick","page":"https://freesound.org/people/Jim-Bretherick/sounds/577366/","src":"Freesound","origFile":"577366.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"raw","tags":["electronic","strange"],"note":"cicadas already processed into something mechanical","duration":90.4732,"file":"previews/fs-577366.mp3"},{"id":"fs-581638","legacy":"581638","title":"Tree Frogs Symphony with Crickets 44.1 16.1 LUFS.wav","user":"RedHatCreator","page":"https://freesound.org/people/RedHatCreator/sounds/581638/","src":"Freesound","origFile":"581638.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.creature","tags":["call"],"note":"","duration":20,"file":"previews/fs-581638.mp3"},{"id":"fs-615748","legacy":"615748","title":"Amb - Bamboos creaking and rustling with the wind","user":"nyoz","page":"https://freesound.org/people/nyoz/sounds/615748/","src":"Freesound","origFile":"615748.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.element","tags":["howl-bamboo","wind"],"note":"","duration":252.876,"file":"previews/fs-615748.mp3"},{"id":"fs-621135","legacy":"621135","title":"Ant communication","user":"Hcartaxo","page":"https://freesound.org/people/Hcartaxo/sounds/621135/","src":"Freesound","origFile":"621135.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"raw","tags":["ant-stridulation","giant-insect","insect"],"note":"ant communication sounds (squeaks, scrapes); 0.25x for a hive-mind chatter","duration":120,"file":"previews/fs-621135.mp3"},{"id":"fs-635951","legacy":"635951","title":"Jungle Night over Soufriere, St Lucia, Carribian (Extended)","user":"el_boss","page":"https://freesound.org/people/el_boss/sounds/635951/","src":"Freesound","origFile":"635951.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.bed","tags":["hyperjungle","hyperjungle-s","night"],"note":"cut out the distant music","duration":1193.58,"file":"previews/fs-635951.mp3"},{"id":"fs-637064","legacy":"637064","title":"American woodcock and whip-poor-wills","user":"lukewarm_sound","page":"https://freesound.org/people/lukewarm_sound/sounds/637064/","src":"Freesound","origFile":"637064.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.creature","tags":["bird","temperate","woodcock"],"note":"woodcock peents with whip-poor-wills; the peent pitched down is a strange croak","duration":20.256,"file":"previews/fs-637064.mp3"},{"id":"fs-637065","legacy":"637065","title":"Katydid_rattle_insect_chorus.wav","user":"lukewarm_sound","page":"https://freesound.org/people/lukewarm_sound/sounds/637065/","src":"Freesound","origFile":"637065.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.element","tags":["insect"],"note":"try 0.25x: a creature ratcheting","duration":7.33925,"file":"previews/fs-637065.mp3"},{"id":"fs-669717","legacy":"669717","title":"bat-like monster sonar click.wav","user":"vestibule-door","page":"https://freesound.org/people/vestibule-door/sounds/669717/","src":"Freesound","origFile":"669717.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.creature","tags":["bat","monster-sonar"],"note":"a designed bat-like sonar click","duration":7.00247,"file":"previews/fs-669717.mp3"},{"id":"fs-670270","legacy":"670270","title":"Bamboo creaking in wind","user":"CalebLopez","page":"https://freesound.org/people/CalebLopez/sounds/670270/","src":"Freesound","origFile":"670270.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.element","tags":["howl-bamboo","wind"],"note":"","duration":314,"file":"previews/fs-670270.mp3"},{"id":"fs-675432","legacy":"675432","title":"S27-24 Gibbon squeals.wav","user":"craigsmith","page":"https://freesound.org/people/craigsmith/sounds/675432/","src":"Freesound","origFile":"675432.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.creature","tags":["call"],"note":"","duration":28.1067,"file":"previews/fs-675432.mp3"},{"id":"fs-701135","legacy":"701135","title":"Eurasian eagle owl","user":"bruno.auzet","page":"https://freesound.org/people/bruno.auzet/sounds/701135/","src":"Freesound","origFile":"701135.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.creature","tags":["bird","eagle-owl","temperate"],"note":"Eurasian eagle owl's deep hoots; pitch down for something huge in the dark","duration":84.384,"file":"previews/fs-701135.mp3"},{"id":"fs-724207","legacy":"724207","title":"Termites eating bamboo in night","user":"Vivekk21","page":"https://freesound.org/people/Vivekk21/sounds/724207/","src":"Freesound","origFile":"724207.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"raw","tags":["giant-insect","insect","termites"],"note":"termites crunching bamboo; 0.5x with reverb for a colony eating a house","duration":20.256,"file":"previews/fs-724207.mp3"},{"id":"fs-724581","legacy":"724581","title":"Bat echolocation call captured with a batbox","user":"Sacha.Julien","page":"https://freesound.org/people/Sacha.Julien/sounds/724581/","src":"Freesound","origFile":"724581.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.creature","tags":["bat","batbox"],"note":"echolocation through a bat detector: dry clicks and chirps","duration":225.196,"file":"previews/fs-724581.mp3"},{"id":"fs-725450","legacy":"725450","title":"Bat calls, Meysset Cave, Batbox","user":"Sacha.Julien","page":"https://freesound.org/people/Sacha.Julien/sounds/725450/","src":"Freesound","origFile":"725450.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"raw","tags":["strange"],"note":"","duration":446.581,"file":"previews/fs-725450.mp3"},{"id":"fs-725451","legacy":"725451","title":"Little Bittern and Great reed warber songs in the Salagou lake","user":"Sacha.Julien","page":"https://freesound.org/people/Sacha.Julien/sounds/725451/","src":"Freesound","origFile":"725451.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.creature","tags":["bird","little-bittern","temperate"],"note":"little bittern barking with great reed warblers; first 120 s; low woof suits a marsh creature","duration":120.007,"file":"previews/fs-725451.mp3"},{"id":"fs-734531","legacy":"734531","title":"Ants very close XY mic","user":"Sacha.Julien","page":"https://freesound.org/people/Sacha.Julien/sounds/734531/","src":"Freesound","origFile":"734531.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"raw","tags":["ant-footsteps","giant-insect","insect"],"note":"ants walking very close to an XY pair; slow 8x for chitin feet on stone","duration":120,"file":"previews/fs-734531.mp3"},{"id":"fs-742498","legacy":"742498","title":"Insects - Katydids","user":"TheKingOfGeeks360","page":"https://freesound.org/people/TheKingOfGeeks360/sounds/742498/","src":"Freesound","origFile":"742498.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.element","tags":["insect","katydids"],"note":"North American katydid chorus; layer as a night bed in temperate woods","duration":38.113,"file":"previews/fs-742498.mp3"},{"id":"fs-746557","legacy":"746557","title":"Pine Beetle with a great rhythm as it destroys a south Mississippi pine.","user":"capt48","page":"https://freesound.org/people/capt48/sounds/746557/","src":"Freesound","origFile":"746557.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"raw","tags":["bark-beetle-chew","giant-insect","insect"],"note":"rhythmic pine-beetle chewing inside wood; try 0.25x for a larva gnawing through a ship's hull","duration":18.442,"file":"previews/fs-746557.mp3"},{"id":"fs-748256","legacy":"748256","title":"Alien Loon Bird Calling Sound","user":"Mastersoundboy2005","page":"https://freesound.org/people/Mastersoundboy2005/sounds/748256/","src":"Freesound","origFile":"748256.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"raw","tags":["eerie-wail","strange"],"note":"CC0 · haunting alien loon wails across nocturnal mist","duration":79.388,"file":"previews/fs-748256.mp3"},{"id":"fs-751848","legacy":"751848","title":"Late Summer Loons","user":"itinerantmonk108","page":"https://freesound.org/people/itinerantmonk108/sounds/751848/","src":"Freesound","origFile":"751848.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.creature","tags":["bird","loons","temperate"],"note":"common loons wailing across a lake; slowed slightly it sounds like a wounded beast","duration":84.14,"file":"previews/fs-751848.mp3"},{"id":"fs-755272","legacy":"755272","title":"bat echolocation at 0.07 times speed","user":"Garuda1982","page":"https://freesound.org/people/Garuda1982/sounds/755272/","src":"Freesound","origFile":"755272.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"raw","tags":["strange"],"note":"","duration":13.4684,"file":"previews/fs-755272.mp3"},{"id":"fs-755275","legacy":"755275","title":"bat echolocation at 0.05 times speed","user":"Garuda1982","page":"https://freesound.org/people/Garuda1982/sounds/755275/","src":"Freesound","origFile":"755275.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"raw","tags":["strange"],"note":"ultrasound slowed until you can hear it","duration":50.6047,"file":"previews/fs-755275.mp3"},{"id":"fs-76454","legacy":"76454","title":"AE0027 Wind howling through cracks in a window 07-27-2009.flac","user":"audible-edge","page":"https://freesound.org/people/audible-edge/sounds/76454/","src":"Freesound","origFile":"76454.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.element","tags":["howl-bamboo","wind"],"note":"","duration":480,"file":"previews/fs-76454.mp3"},{"id":"fs-779565","legacy":"779565","title":"strange alien creature growl","user":"musselmox","page":"https://freesound.org/people/musselmox/sounds/779565/","src":"Freesound","origFile":"779565.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"raw","tags":["strange"],"note":"already designed","duration":2.44544,"file":"previews/fs-779565.mp3"},{"id":"fs-804503","legacy":"804503","title":"Wetland - Evening Pond at Hawk's Point Golf Course; Includes American Green Tree Frog, American Bullfrog, and Various Birds","user":"TheKingOfGeeks360","page":"https://freesound.org/people/TheKingOfGeeks360/sounds/804503/","src":"Freesound","origFile":"804503.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.bed","tags":["flooded-forest"],"note":"CC0 · deep bullfrog foghorn bass notes with evening cricket bed","duration":65.4398,"file":"previews/fs-804503.mp3"},{"id":"fs-804838","legacy":"804838","title":"Forest Ambience, Monk’s Trail, Chiang Mai, Thailand (March 7, 2019)","user":"marc.om","page":"https://freesound.org/people/marc.om/sounds/804838/","src":"Freesound","origFile":"804838.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.bed","tags":["day","hyperjungle","hyperjungle-s"],"note":"","duration":95.9608,"file":"previews/fs-804838.mp3"},{"id":"fs-806571","legacy":"806571","title":"Cicadas in Erawan Forest, Thailand (Feb 25, 2019)","user":"marc.om","page":"https://freesound.org/people/marc.om/sounds/806571/","src":"Freesound","origFile":"806571.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.element","tags":["insect"],"note":"","duration":60.2013,"file":"previews/fs-806571.mp3"},{"id":"fs-806572","legacy":"806572","title":"Cicadas on Monk's Trail, Chiang Mai, Thailand (March 7, 2019)","user":"marc.om","page":"https://freesound.org/people/marc.om/sounds/806572/","src":"Freesound","origFile":"806572.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.element","tags":["insect"],"note":"","duration":120.506,"file":"previews/fs-806572.mp3"},{"id":"fs-808163","legacy":"808163","title":"Bamboo in the wind","user":"DreamSweetInSeaMajor","page":"https://freesound.org/people/DreamSweetInSeaMajor/sounds/808163/","src":"Freesound","origFile":"808163.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.element","tags":["howl-bamboo","wind"],"note":"","duration":54.9,"file":"previews/fs-808163.mp3"},{"id":"fs-811205","legacy":"811205","title":"Insects - Madagascar Hissing Cockroach, Several Hisses","user":"TheKingOfGeeks360","page":"https://freesound.org/people/TheKingOfGeeks360/sounds/811205/","src":"Freesound","origFile":"811205.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"raw","tags":["giant-insect","insect","roach-hiss"],"note":"several short, sharp hisses; pitch down 1 octave for a threat display from a horse-sized beetle","duration":10.416,"file":"previews/fs-811205.mp3"},{"id":"fs-812933","legacy":"812933","title":"Howler monkey howling in the evening jungle","user":"zachrau","page":"https://freesound.org/people/zachrau/sounds/812933/","src":"Freesound","origFile":"812933.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.creature","tags":["howl","primate"],"note":"layer under the bamboo: what the Screamers answer","duration":29.4078,"file":"previews/fs-812933.mp3"},{"id":"fs-814851","legacy":"814851","title":"howler monkeys and birds ambience in Corcovado National Park","user":"cabinadevuelo","page":"https://freesound.org/people/cabinadevuelo/sounds/814851/","src":"Freesound","origFile":"814851.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.creature","tags":["howl","primate"],"note":"","duration":63.192,"file":"previews/fs-814851.mp3"},{"id":"fs-814852","legacy":"814852","title":"Woodworm eating wood","user":"Mixigodo","page":"https://freesound.org/people/Mixigodo/sounds/814852/","src":"Freesound","origFile":"814852.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"raw","tags":["giant-insect","insect","woodworm"],"note":"woodworm larva rasping in timber; slow 4x and add low-pass for something boring through a wall","duration":15.36,"file":"previews/fs-814852.mp3"},{"id":"fs-817623","legacy":"817623","title":"Fourroniere - gomphocerus sibiricus2_AB","user":"nicotep","page":"https://freesound.org/people/nicotep/sounds/817623/","src":"Freesound","origFile":"817623.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.element","tags":["insect"],"note":"a dry rasp; the lattice mantis?","duration":229.975,"file":"previews/fs-817623.mp3"},{"id":"fs-817925","legacy":"817925","title":"Inside the bee box, swarm of bees","user":"Nordliecht","page":"https://freesound.org/people/Nordliecht/sounds/817925/","src":"Freesound","origFile":"817925.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.element","tags":["bee-swarm","insect"],"note":"swarming bees inside the box; slow 2x for a nest of something large","duration":26.064,"file":"previews/fs-817925.mp3"},{"id":"fs-827925","legacy":"827925","title":"Hornet stuck in lamp","user":"nicotep","page":"https://freesound.org/people/nicotep/sounds/827925/","src":"Freesound","origFile":"827925.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"raw","tags":["giant-insect","hornet-buzz","insect"],"note":"a hornet bumping inside a lamp; 0.3x gives a heavy droning wingbeat with knocks","duration":120,"file":"previews/fs-827925.mp3"},{"id":"fs-831713","legacy":"831713","title":"Click beetle","user":"BugginOut.wav","page":"https://freesound.org/people/BugginOut.wav/sounds/831713/","src":"Freesound","origFile":"831713.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"raw","tags":["click-beetle","giant-insect","insect"],"note":"dry snapping clicks; pitch down 2 octaves for a carapace joint or a jaw snap","duration":12.192,"file":"previews/fs-831713.mp3"},{"id":"fs-850650","legacy":"850650","title":"Toads in Wisconsin","user":"coleyoung_sounds","page":"https://freesound.org/people/coleyoung_sounds/sounds/850650/","src":"Freesound","origFile":"850650.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.creature","tags":["american-toads","call"],"note":"American toads trilling in Wisconsin; long trills pitch down to a growl","duration":19.248,"file":"previews/fs-850650.mp3"},{"id":"fs-864090","legacy":"864090","title":"260724_21h47 Albi Echapee verte pond lower bassin - Hydrophone","user":"Sadiquecat","page":"https://freesound.org/people/Sadiquecat/sounds/864090/","src":"Freesound","origFile":"864090.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.bed","tags":["lake"],"note":"under the lake's surface","duration":18.9591,"file":"previews/fs-864090.mp3"},{"id":"fs-867031","legacy":"867031","title":"Crayfish clicking sound - out of water","user":"felix.blume","page":"https://freesound.org/people/felix.blume/sounds/867031/","src":"Freesound","origFile":"867031.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.element","tags":["insect"],"note":"clicks for the millipede ranches","duration":77.0417,"file":"previews/fs-867031.mp3"},{"id":"fs-867584","legacy":"867584","title":"Imaginary Creature Calls and Growls — by GLORB","user":"bassimat","page":"https://freesound.org/people/bassimat/sounds/867584/","src":"Freesound","origFile":"867584.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"raw","tags":["strange"],"note":"","duration":120,"file":"previews/fs-867584.mp3"},{"id":"fs-868995","legacy":"868995","title":"Light Rain, Frogs and Toads at Night - Rémire-Montjoly, French Guiana","user":"felix.blume","page":"https://freesound.org/people/felix.blume/sounds/868995/","src":"Freesound","origFile":"868995.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.bed","tags":["hyperjungle","hyperjungle-s","rain"],"note":"the rain state","duration":516.833,"file":"previews/fs-868995.mp3"},{"id":"fs-870582","legacy":"870582","title":"Small Frogs, Many, Constant, Stereo","user":"CHallSmith","page":"https://freesound.org/people/CHallSmith/sounds/870582/","src":"Freesound","origFile":"870582.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.creature","tags":["call"],"note":"a bed of frogs for the flooded forest","duration":801.372,"file":"previews/fs-870582.mp3"},{"id":"fs-871624","legacy":"871624","title":"Night at Nouragues science campsite (Amazon rainforest)","user":"Clément_Baudet","page":"https://freesound.org/people/Cl%C3%A9ment_Baudet/sounds/871624/","src":"Freesound","origFile":"871624.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.bed","tags":["hyperjungle","hyperjungle-s","night"],"note":"a long loop; cut out any camp noise","duration":513.426,"file":"previews/fs-871624.mp3"},{"id":"fs-871650","legacy":"871650","title":"Howler monkeys and frogs - A Night in amazon rainforest - French Guiana","user":"Clément_Baudet","page":"https://freesound.org/people/Cl%C3%A9ment_Baudet/sounds/871650/","src":"Freesound","origFile":"871650.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.bed","tags":["hyperjungle","hyperjungle-s","night"],"note":"the base of the night bed","duration":222.812,"file":"previews/fs-871650.mp3"},{"id":"ftus-apes-library","legacy":"ftus-apes-library","title":"Apes & Gibbon Vocalizations Compilation","user":"Marcel Gnauk","page":"https://www.freetousesounds.com/sfx/apes-sound-effects-library","src":"Free To Use Sounds","origFile":"ftus-apes-library.mp3","license":"rf-ftus","lic":"Royalty-free: game only, never re-shared","credit":"\"Apes & Gibbon Vocalizations Compilation\" by Marcel Gnauk, https://www.freetousesounds.com/sfx/apes-sound-effects-library, Free To Use Sounds license (royalty-free, no re-sharing) (https://www.freetousesounds.com/faq/)","share":false,"category":"sfx.creature","tags":["howl","primate"],"note":"Marcel Gnauk: escalating primate & gibbon hoots and screams","duration":74.42,"file":"previews/ftus-apes-library.mp3"},{"id":"ftus-bamboo-thailand","legacy":"ftus-bamboo-thailand","title":"Bamboo Forest Ambience, Thailand","user":"Marcel Gnauk","page":"https://www.freetousesounds.com/sfx/bamboo-forest-ambience-thailand","src":"Free To Use Sounds","origFile":"ftus-bamboo-thailand.mp3","license":"rf-ftus","lic":"Royalty-free: game only, never re-shared","credit":"\"Bamboo Forest Ambience, Thailand\" by Marcel Gnauk, https://www.freetousesounds.com/sfx/bamboo-forest-ambience-thailand, Free To Use Sounds license (royalty-free, no re-sharing) (https://www.freetousesounds.com/faq/)","share":false,"category":"amb.element","tags":["howl-bamboo","wind"],"note":"Marcel Gnauk: giant Thai bamboo swaying in wind","duration":60.05,"file":"previews/ftus-bamboo-thailand.mp3"},{"id":"ftus-bat-cave-thailand","legacy":"ftus-bat-cave-thailand","title":"Bat Cave & Swift Colony, Thailand","user":"Marcel Gnauk","page":"https://www.freetousesounds.com/sfx/bat-cave-sound-effects-thailand","src":"Free To Use Sounds","origFile":"ftus-bat-cave-thailand.mp3","license":"rf-ftus","lic":"Royalty-free: game only, never re-shared","credit":"\"Bat Cave & Swift Colony, Thailand\" by Marcel Gnauk, https://www.freetousesounds.com/sfx/bat-cave-sound-effects-thailand, Free To Use Sounds license (royalty-free, no re-sharing) (https://www.freetousesounds.com/faq/)","share":false,"category":"raw","tags":["strange"],"note":"Marcel Gnauk: chittering subterranean bat & swift swarm","duration":194.88,"file":"previews/ftus-bat-cave-thailand.mp3"},{"id":"ftus-cicada-insects","legacy":"ftus-cicada-insects","title":"Free Cicada Insects Sound Effects","user":"Marcel Gnauk","page":"https://www.freetousesounds.com/sfx/cicada-insects-sound-effects","src":"Free To Use Sounds","origFile":"ftus-cicada-insects.mp3","license":"rf-ftus","lic":"Royalty-free: game only, never re-shared","credit":"\"Free Cicada Insects Sound Effects\" by Marcel Gnauk, https://www.freetousesounds.com/sfx/cicada-insects-sound-effects, Free To Use Sounds license (royalty-free, no re-sharing) (https://www.freetousesounds.com/faq/)","share":false,"category":"amb.element","tags":["insect"],"note":"Marcel Gnauk: metallic tropical cicada buzz","duration":65.42,"file":"previews/ftus-cicada-insects.mp3"},{"id":"ftus-costa-rica-howlers","legacy":"ftus-costa-rica-howlers","title":"Costa Rican Howler Monkey Ambience","user":"Marcel Gnauk","page":"https://www.freetousesounds.com/sfx/costa-rican-howler-monkey-ambience","src":"Free To Use Sounds","origFile":"ftus-costa-rica-howlers.mp3","license":"rf-ftus","lic":"Royalty-free: game only, never re-shared","credit":"\"Costa Rican Howler Monkey Ambience\" by Marcel Gnauk, https://www.freetousesounds.com/sfx/costa-rican-howler-monkey-ambience, Free To Use Sounds license (royalty-free, no re-sharing) (https://www.freetousesounds.com/faq/)","share":false,"category":"sfx.creature","tags":["howl","primate"],"note":"Marcel Gnauk: deep guttural Costa Rican canopy roars","duration":70.92,"file":"previews/ftus-costa-rica-howlers.mp3"},{"id":"ftus-croaking-frog-chorus","legacy":"ftus-croaking-frog-chorus","title":"Croaking Frog Chorus","user":"Marcel Gnauk","page":"https://www.freetousesounds.com/sfx/croaking-frog-chorus-sound-library","src":"Free To Use Sounds","origFile":"ftus-croaking-frog-chorus.mp3","license":"rf-ftus","lic":"Royalty-free: game only, never re-shared","credit":"\"Croaking Frog Chorus\" by Marcel Gnauk, https://www.freetousesounds.com/sfx/croaking-frog-chorus-sound-library, Free To Use Sounds license (royalty-free, no re-sharing) (https://www.freetousesounds.com/faq/)","share":false,"category":"sfx.creature","tags":["call"],"note":"Marcel Gnauk: dense interlocking frog voices","duration":60.36,"file":"previews/ftus-croaking-frog-chorus.mp3"},{"id":"ftus-dark-drone","legacy":"ftus-dark-drone","title":"Free Dark Drone Sound Effects","user":"Marcel Gnauk","page":"https://www.freetousesounds.com/sfx/free-dark-drone-sound-effects","src":"Free To Use Sounds","origFile":"ftus-dark-drone.mp3","license":"rf-ftus","lic":"Royalty-free: game only, never re-shared","credit":"\"Free Dark Drone Sound Effects\" by Marcel Gnauk, https://www.freetousesounds.com/sfx/free-dark-drone-sound-effects, Free To Use Sounds license (royalty-free, no re-sharing) (https://www.freetousesounds.com/faq/)","share":false,"category":"raw","tags":["strange"],"note":"Marcel Gnauk: ominous tonal undercurrent","duration":49.22,"file":"previews/ftus-dark-drone.mp3"},{"id":"ftus-flying-foxes","legacy":"ftus-flying-foxes","title":"Flying Foxes and Fruit Bat Sounds","user":"Marcel Gnauk","page":"https://www.freetousesounds.com/sfx/flying-foxes-and-fruit-bat-sounds","src":"Free To Use Sounds","origFile":"ftus-flying-foxes.mp3","license":"rf-ftus","lic":"Royalty-free: game only, never re-shared","credit":"\"Flying Foxes and Fruit Bat Sounds\" by Marcel Gnauk, https://www.freetousesounds.com/sfx/flying-foxes-and-fruit-bat-sounds, Free To Use Sounds license (royalty-free, no re-sharing) (https://www.freetousesounds.com/faq/)","share":false,"category":"raw","tags":["strange"],"note":"Marcel Gnauk: fruit bat screeches and leathery wing-flaps","duration":60.07,"file":"previews/ftus-flying-foxes.mp3"},{"id":"ftus-frogs-thailand","legacy":"ftus-frogs-thailand","title":"Frog Sound Effects, Thailand","user":"Marcel Gnauk","page":"https://www.freetousesounds.com/sfx/frog-sound-effects-thailand","src":"Free To Use Sounds","origFile":"ftus-frogs-thailand.mp3","license":"rf-ftus","lic":"Royalty-free: game only, never re-shared","credit":"\"Frog Sound Effects, Thailand\" by Marcel Gnauk, https://www.freetousesounds.com/sfx/frog-sound-effects-thailand, Free To Use Sounds license (royalty-free, no re-sharing) (https://www.freetousesounds.com/faq/)","share":false,"category":"sfx.creature","tags":["call"],"note":"Marcel Gnauk: resonant Thai bullfrogs and tree frogs","duration":34.1,"file":"previews/ftus-frogs-thailand.mp3"},{"id":"ftus-hollow-bamboo","legacy":"ftus-hollow-bamboo","title":"Free Dark and Hollow Bamboo Trees Ambience","user":"Marcel Gnauk","page":"https://www.freetousesounds.com/sfx/free-bamboo-tree-sound-effects","src":"Free To Use Sounds","origFile":"ftus-hollow-bamboo.mp3","license":"rf-ftus","lic":"Royalty-free: game only, never re-shared","credit":"\"Free Dark and Hollow Bamboo Trees Ambience\" by Marcel Gnauk, https://www.freetousesounds.com/sfx/free-bamboo-tree-sound-effects, Free To Use Sounds license (royalty-free, no re-sharing) (https://www.freetousesounds.com/faq/)","share":false,"category":"amb.element","tags":["howl-bamboo","wind"],"note":"Marcel Gnauk: dark, hollow bamboo trees knocking and creaking","duration":55.75,"file":"previews/ftus-hollow-bamboo.mp3"},{"id":"ftus-house-gecko","legacy":"ftus-house-gecko","title":"Free Asian House Gecko Sounds, Sri Lanka","user":"Marcel Gnauk","page":"https://www.freetousesounds.com/sfx/free-asian-house-gecko-sounds","src":"Free To Use Sounds","origFile":"ftus-house-gecko.mp3","license":"rf-ftus","lic":"Royalty-free: game only, never re-shared","credit":"\"Free Asian House Gecko Sounds, Sri Lanka\" by Marcel Gnauk, https://www.freetousesounds.com/sfx/free-asian-house-gecko-sounds, Free To Use Sounds license (royalty-free, no re-sharing) (https://www.freetousesounds.com/faq/)","share":false,"category":"sfx.creature","tags":["call"],"note":"Marcel Gnauk: sharp Sri Lankan reptile chirps and clicks","duration":15.34,"file":"previews/ftus-house-gecko.mp3"},{"id":"ftus-insect-wings","legacy":"ftus-insect-wings","title":"Insect Wings Sound Effects Compilation","user":"Marcel Gnauk","page":"https://www.freetousesounds.com/sfx/insect-wings-sound-effects","src":"Free To Use Sounds","origFile":"ftus-insect-wings.mp3","license":"rf-ftus","lic":"Royalty-free: game only, never re-shared","credit":"\"Insect Wings Sound Effects Compilation\" by Marcel Gnauk, https://www.freetousesounds.com/sfx/insect-wings-sound-effects, Free To Use Sounds license (royalty-free, no re-sharing) (https://www.freetousesounds.com/faq/)","share":false,"category":"amb.element","tags":["insect"],"note":"Marcel Gnauk: close wing-beats; try 0.25x for giant flyers","duration":70.51,"file":"previews/ftus-insect-wings.mp3"},{"id":"ftus-night-rainforest-thailand","legacy":"ftus-night-rainforest-thailand","title":"Night Rainforest Sound Library, Thailand","user":"Marcel Gnauk","page":"https://www.freetousesounds.com/sfx/night-rainforest-sound-library-thailand","src":"Free To Use Sounds","origFile":"ftus-night-rainforest-thailand.mp3","license":"rf-ftus","lic":"Royalty-free: game only, never re-shared","credit":"\"Night Rainforest Sound Library, Thailand\" by Marcel Gnauk, https://www.freetousesounds.com/sfx/night-rainforest-sound-library-thailand, Free To Use Sounds license (royalty-free, no re-sharing) (https://www.freetousesounds.com/faq/)","share":false,"category":"amb.bed","tags":["hyperjungle","hyperjungle-s","night"],"note":"Marcel Gnauk: deep Thai rainforest night chorus","duration":105.74,"file":"previews/ftus-night-rainforest-thailand.mp3"},{"id":"ftus-phong-nha-vietnam","legacy":"ftus-phong-nha-vietnam","title":"Rainforest Ambience, Phong Nha National Park, Vietnam","user":"Marcel Gnauk","page":"https://www.freetousesounds.com/sfx/rainforest-ambience-phong-nha-vietnam","src":"Free To Use Sounds","origFile":"ftus-phong-nha-vietnam.mp3","license":"rf-ftus","lic":"Royalty-free: game only, never re-shared","credit":"\"Rainforest Ambience, Phong Nha National Park, Vietnam\" by Marcel Gnauk, https://www.freetousesounds.com/sfx/rainforest-ambience-phong-nha-vietnam, Free To Use Sounds license (royalty-free, no re-sharing) (https://www.freetousesounds.com/faq/)","share":false,"category":"amb.bed","tags":["day","hyperjungle","hyperjungle-s"],"note":"Marcel Gnauk: karst jungle canopy in Phong Nha, Vietnam","duration":200.07,"file":"previews/ftus-phong-nha-vietnam.mp3"},{"id":"ftus-spooky-wind-costa-rica","legacy":"ftus-spooky-wind-costa-rica","title":"Spooky Wind Sounds, Costa Rica","user":"Marcel Gnauk","page":"https://www.freetousesounds.com/sfx/spooky-wind-sounds-costa-rica","src":"Free To Use Sounds","origFile":"ftus-spooky-wind-costa-rica.mp3","license":"rf-ftus","lic":"Royalty-free: game only, never re-shared","credit":"\"Spooky Wind Sounds, Costa Rica\" by Marcel Gnauk, https://www.freetousesounds.com/sfx/spooky-wind-sounds-costa-rica, Free To Use Sounds license (royalty-free, no re-sharing) (https://www.freetousesounds.com/faq/)","share":false,"category":"amb.element","tags":["howl-bamboo","wind"],"note":"Marcel Gnauk: eerie tropical mountain wind howl","duration":61.27,"file":"previews/ftus-spooky-wind-costa-rica.mp3"},{"id":"ftus-underwater","legacy":"ftus-underwater","title":"Free Underwater Hydrophone Sound Effects","user":"Marcel Gnauk","page":"https://www.freetousesounds.com/sfx/free-underwater-sound-effects","src":"Free To Use Sounds","origFile":"ftus-underwater.mp3","license":"rf-ftus","lic":"Royalty-free: game only, never re-shared","credit":"\"Free Underwater Hydrophone Sound Effects\" by Marcel Gnauk, https://www.freetousesounds.com/sfx/free-underwater-sound-effects, Free To Use Sounds license (royalty-free, no re-sharing) (https://www.freetousesounds.com/faq/)","share":false,"category":"amb.bed","tags":["lake"],"note":"Marcel Gnauk: sub-surface hydrophone layer","duration":70.99,"file":"previews/ftus-underwater.mp3"},{"id":"ftus-wetland-malaysia","legacy":"ftus-wetland-malaysia","title":"Free Wetland Sound Effects, Malaysia","user":"Marcel Gnauk","page":"https://www.freetousesounds.com/sfx/free-wetland-sound-effects-malaysia","src":"Free To Use Sounds","origFile":"ftus-wetland-malaysia.mp3","license":"rf-ftus","lic":"Royalty-free: game only, never re-shared","credit":"\"Free Wetland Sound Effects, Malaysia\" by Marcel Gnauk, https://www.freetousesounds.com/sfx/free-wetland-sound-effects-malaysia, Free To Use Sounds license (royalty-free, no re-sharing) (https://www.freetousesounds.com/faq/)","share":false,"category":"amb.bed","tags":["flooded-forest"],"note":"Marcel Gnauk: Malaysian tropical wetland bed","duration":65.74,"file":"previews/ftus-wetland-malaysia.mp3"},{"id":"ia-bullfrog-swamp-twang","legacy":"ia-bullfrog-swamp-twang","title":"Bullfrog Swamp Twangs","user":"Nicholas Judy","page":"https://archive.org/details/Designers-Choice-Collection-Animals","src":"Internet Archive","origFile":"ia-bullfrog-swamp-twang.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.creature","tags":["bullfrog-twang","call"],"note":"Internet Archive / TDC UCS · CC0 1.0 · deep twanging bass croaks in quiet swamp","duration":16.31,"file":"previews/ia-bullfrog-swamp-twang.mp3"},{"id":"ia-cicada-loud-song","legacy":"ia-cicada-loud-song","title":"Cicada Sustained Loud Stridulation","user":"Nicholas Judy","page":"https://archive.org/details/Designers-Choice-Collection-Animals","src":"Internet Archive","origFile":"ia-cicada-loud-song.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.element","tags":["insect","loud-cicada"],"note":"Internet Archive / TDC UCS · CC0 1.0 · sustained piercing high-frequency canopy cicada song","duration":21.05,"file":"previews/ia-cicada-loud-song.mp3"},{"id":"ia-gibbon-squeals","legacy":"ia-gibbon-squeals","title":"Wild Gibbon Squeals & Howls","user":"SSE Library","page":"https://archive.org/details/SSE_Library_ANIMALS","src":"Internet Archive","origFile":"ia-gibbon-squeals.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.creature","tags":["gibbon-howl","howl","primate"],"note":"Internet Archive / SSE Library · CC0 1.0 · high wild canopy gibbon squeals and whoops","duration":28.18,"file":"previews/ia-gibbon-squeals.mp3"},{"id":"ia-porcupine-grunts-quills","legacy":"ia-porcupine-grunts-quills","title":"Porcupine Puffing Grunts & Quills Rattle","user":"SSE Library","page":"https://archive.org/details/SSE_Library_ANIMALS","src":"Internet Archive","origFile":"ia-porcupine-grunts-quills.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"raw","tags":["quill-rattle","strange"],"note":"Internet Archive / SSE Library · CC0 1.0 · defensive quill rattling and throat puffs","duration":25.92,"file":"previews/ia-porcupine-grunts-quills.mp3"},{"id":"inat-katydid","legacy":"inat-katydid","title":"Broad-tipped Conehead Katydid (Neoconocephalus triops)","user":"iNaturalist user #405389174","page":"https://www.inaturalist.org/observations/405389174","src":"iNaturalist","origFile":"inat-katydid.wav","license":"cc-by-4.0","lic":"CC BY 4.0: credit the recordist","credit":"\"Broad-tipped Conehead Katydid (Neoconocephalus triops)\" by iNaturalist user #405389174, https://www.inaturalist.org/observations/405389174, Creative Commons Attribution 4.0 (https://creativecommons.org/licenses/by/4.0/)","share":true,"category":"amb.element","tags":["electric-buzz","insect"],"note":"iNaturalist #405389174 · relentless high-voltage mechanical drone; try 0.25x","duration":11.4,"file":"previews/inat-katydid.mp3"},{"id":"inat-poison-frog","legacy":"inat-poison-frog","title":"Amazonian Poison Frog (Ameerega)","user":"iNaturalist user #385228732","page":"https://www.inaturalist.org/observations/385228732","src":"iNaturalist","origFile":"inat-poison-frog.mp3","license":"cc-by-4.0","lic":"CC BY 4.0: credit the recordist","credit":"\"Amazonian Poison Frog (Ameerega)\" by iNaturalist user #385228732, https://www.inaturalist.org/observations/385228732, Creative Commons Attribution 4.0 (https://creativecommons.org/licenses/by/4.0/)","share":true,"category":"sfx.creature","tags":["call","dart-frog"],"note":"iNaturalist #385228732 (Putumayo, Colombia) · high-speed rhythmic piping whistles","duration":18.22,"file":"previews/inat-poison-frog.mp3"},{"id":"kenney-jingles-hit-03","legacy":null,"title":"Cinematic Tension Combat Hit 03","user":"Kenney","page":"https://kenney.nl/assets/music-jingles#jingles_HIT03","src":"kenney.nl","origFile":"kenney-jingles-hit-03.ogg","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.combat","tags":["combat","crater-drylands","hit","percussion","sunder-flats","tension"],"note":"Dry cinematic combat accent impact for sudden desert encounters.","duration":0.75,"file":"previews/kenney-jingles-hit-03.mp3"},{"id":"kenney-jingles-hit-11","legacy":null,"title":"Cinematic Tension Combat Hit 11","user":"Kenney","page":"https://kenney.nl/assets/music-jingles#jingles_HIT11","src":"kenney.nl","origFile":"kenney-jingles-hit-11.ogg","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.combat","tags":["combat","hit","percussion","tension","the-crook"],"note":"Percussive tension impact for glacial chasm ambushes.","duration":0.96,"file":"previews/kenney-jingles-hit-11.mp3"},{"id":"kenney-jingles-pizzi-01","legacy":null,"title":"Solitary Pizzicato String Motif 01","user":"Kenney","page":"https://kenney.nl/assets/music-jingles#jingles_PIZZI01","src":"kenney.nl","origFile":"kenney-jingles-pizzi-01.ogg","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["badlands","outlands","pizzicato","solitary","strings"],"note":"Solitary pizzicato string motif for dry scrub and desolate badlands.","duration":1,"file":"previews/kenney-jingles-pizzi-01.mp3"},{"id":"kenney-jingles-pizzi-07","legacy":null,"title":"Solitary Pizzicato String Motif 07","user":"Kenney","page":"https://kenney.nl/assets/music-jingles#jingles_PIZZI07","src":"kenney.nl","origFile":"kenney-jingles-pizzi-07.ogg","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["crater-drylands","pizzicato","solitary","strings"],"note":"Melancholy solitary pizzicato string phrase across baked alkaline salt flats.","duration":1.32,"file":"previews/kenney-jingles-pizzi-07.mp3"},{"id":"kenney-jingles-pizzi-12","legacy":null,"title":"Solitary Pizzicato String Motif 12","user":"Kenney","page":"https://kenney.nl/assets/music-jingles#jingles_PIZZI12","src":"kenney.nl","origFile":"kenney-jingles-pizzi-12.ogg","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["basalt-spirelands","pizzicato","solitary","strings"],"note":"Sparse wandering plucked motif drifting through columnar basalt towers.","duration":0.99,"file":"previews/kenney-jingles-pizzi-12.mp3"},{"id":"kenney-jingles-pizzi-14","legacy":null,"title":"Solitary Pizzicato String Motif 14","user":"Kenney","page":"https://kenney.nl/assets/music-jingles#jingles_PIZZI14","src":"kenney.nl","origFile":"kenney-jingles-pizzi-14.ogg","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["pizzicato","solitary","strings","the-crook"],"note":"Tense solitary pizzicato question over glacial copper moraines.","duration":0.92,"file":"previews/kenney-jingles-pizzi-14.mp3"},{"id":"kenney-jingles-steel-01","legacy":null,"title":"Resonant Steel Guitar Stinger 01","user":"Kenney","page":"https://kenney.nl/assets/music-jingles#jingles_STEEL01","src":"kenney.nl","origFile":"kenney-jingles-steel-01.ogg","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["guitar","slide","steel","the-crook"],"note":"Resonant acoustic slide steel stinger echoing across glacial cirques.","duration":1.38,"file":"previews/kenney-jingles-steel-01.mp3"},{"id":"kenney-jingles-steel-02","legacy":null,"title":"Resonant Steel Guitar Stinger 02","user":"Kenney","page":"https://kenney.nl/assets/music-jingles#jingles_STEEL02","src":"kenney.nl","origFile":"kenney-jingles-steel-02.ogg","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["guitar","outlands","resonator","steel"],"note":"Desolate acoustic steel resonator phrase across sunbaked scree.","duration":1.39,"file":"previews/kenney-jingles-steel-02.mp3"},{"id":"kenney-jingles-steel-03","legacy":null,"title":"Resonant Steel Guitar Stinger 03","user":"Kenney","page":"https://kenney.nl/assets/music-jingles#jingles_STEEL03","src":"kenney.nl","origFile":"kenney-jingles-steel-03.ogg","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["basalt-spirelands","guitar","solitary","steel"],"note":"Hollow expanse acoustic steel chord for basalt spire canyons.","duration":1.39,"file":"previews/kenney-jingles-steel-03.mp3"},{"id":"kenney-jingles-steel-07","legacy":null,"title":"Resonant Steel Guitar Stinger 07","user":"Kenney","page":"https://kenney.nl/assets/music-jingles#jingles_STEEL07","src":"kenney.nl","origFile":"kenney-jingles-steel-07.ogg","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["crater-drylands","guitar","steel","wasteland"],"note":"Melancholy wasteland steel guitar phrase for crater dryland expanses.","duration":1.55,"file":"previews/kenney-jingles-steel-07.mp3"},{"id":"kenney-jingles-steel-12","legacy":null,"title":"Resonant Steel Guitar Stinger 12","user":"Kenney","page":"https://kenney.nl/assets/music-jingles#jingles_STEEL12","src":"kenney.nl","origFile":"kenney-jingles-steel-12.ogg","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["guitar","harmonic","screamer-shallows","steel"],"note":"Subdued acoustic steel harmonic stinger across coastal crystal flats.","duration":1.26,"file":"previews/kenney-jingles-steel-12.mp3"},{"id":"kenney-jingles-steel-14","legacy":null,"title":"Resonant Steel Guitar Stinger 14","user":"Kenney","page":"https://kenney.nl/assets/music-jingles#jingles_STEEL14","src":"kenney.nl","origFile":"kenney-jingles-steel-14.ogg","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["guitar","steel","sunder-flats"],"note":"Lingering acoustic steel harmony over fulgurite glass deserts.","duration":1.38,"file":"previews/kenney-jingles-steel-14.mp3"},{"id":"kenney-mining-pick-impact","legacy":null,"title":"Impact Mining Pick 000","user":"Kenney","page":"https://kenney.nl/assets/impact-sounds","src":"kenney.nl","origFile":"kenney-mining-pick-impact.ogg","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.tool","tags":["crafting","miners","mining","pickaxe","quarry","quarrymen-masons"],"note":"Pickaxe striking deep ore vein in subsurface drift mine.","duration":0.94,"file":"previews/kenney-mining-pick-impact.mp3"},{"id":"kenney-scholar-book-flip","legacy":null,"title":"Book Parchment Page Flip 1","user":"Kenney","page":"https://kenney.nl/assets/rpg-audio#bookFlip1","src":"kenney.nl","origFile":"kenney-scholar-book-flip.ogg","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.tool","tags":["book","clerk","customs-clerks","foley","guild-clerks","parchment","scholar","teachers-scholars"],"note":"Crisp vellum page turning in archival ledger or academy desk.","duration":0.84,"file":"previews/kenney-scholar-book-flip.mp3"},{"id":"kenney-tanner-leather-drop","legacy":null,"title":"Drop Cured Leather","user":"Kenney","page":"https://kenney.nl/assets/rpg-audio#dropLeather","src":"kenney.nl","origFile":"kenney-tanner-leather-drop.ogg","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.tool","tags":["crafting","hide","leather","tanners","tannery"],"note":"Thick treated hide dropping onto wooden workshop table.","duration":0.5,"file":"previews/kenney-tanner-leather-drop.mp3"},{"id":"kenney-tavern-metal-pot","legacy":null,"title":"Metal Pot Clank 1","user":"Kenney","page":"https://kenney.nl/assets/rpg-audio#metalPot1","src":"kenney.nl","origFile":"kenney-tavern-metal-pot.ogg","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.tool","tags":["foley","household-service","innkeepers-servers","kitchen","pot","tavern"],"note":"Cast iron cooking pot set on stone stove in kitchen or tavern.","duration":1.59,"file":"previews/kenney-tavern-metal-pot.mp3"},{"id":"kenney-weaver-cloth-rustle","legacy":null,"title":"Cloth Rustle 01","user":"Kenney","page":"https://kenney.nl/assets/rpg-audio","src":"kenney.nl","origFile":"kenney-weaver-cloth-rustle.ogg","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.tool","tags":["cloth","crafting","loom","textile","weavers-dyers"],"note":"Heavy woven textile handling in dye house and loom shop.","duration":0.72,"file":"previews/kenney-weaver-cloth-rustle.mp3"},{"id":"mixkit-2431","legacy":null,"title":"Rain in the jungle and birds","user":"Not named on Mixkit item listing","page":"https://mixkit.co/free-sound-effects/download/2431/?context=item+grid","src":"mixkit.co","origFile":"mixkit-2431.mp3","license":"rf-mixkit","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["bird","jungle","rain","storm","tropical"],"note":"Mixkit item ID 2431, listed as “Rain in the jungle and birds” under Jungle / Nature / Rain / Bird. Downloaded the publisher's 256 kbps MP3 preview (full listed duration) because the WAV is 7.98 MB and exceeds the intake limit. Local-only license; do not redistribute as a standalone asset.","duration":30.170975056689343,"file":"previews/mixkit-2431.mp3"},{"id":"mixkit-2434","legacy":null,"title":"Birds in the jungle","user":"Not named on Mixkit item listing","page":"https://mixkit.co/free-sound-effects/download/2434/?context=item+grid","src":"mixkit.co","origFile":"mixkit-2434.mp3","license":"rf-mixkit","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.bed","tags":["bird","day","forest","jungle","tropical"],"note":"Mixkit item ID 2434, listed as “Birds in the jungle” under Jungle / Nature / Forest / Bird. Downloaded the publisher's 256 kbps MP3 preview (full listed duration) because the WAV is 16.1 MB and exceeds the intake limit. Local-only license; do not redistribute as a standalone asset. The earlier Mixkit bird/monkey/cricket items in held/ were excluded as already present.","duration":60.82800453514739,"file":"previews/mixkit-2434.mp3"},{"id":"mixkit-air-zoom-vacuum-2608","legacy":null,"title":"Air Zoom Vacuum Suction 2608","user":"Mixkit","page":"https://mixkit.co/free-sound-effects/air-zoom-vacuum-2608/","src":"mixkit.co","origFile":"mixkit-air-zoom-vacuum-2608.mp3","license":"rf-mixkit","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.tool","tags":["hazard","suction","trap","vacuum","whoosh"],"note":"Rapid inward air/water draw for aquatic bladderwort suction traps.","duration":2.57,"file":"previews/mixkit-air-zoom-vacuum-2608.mp3"},{"id":"mixkit-arabian-mystery-harp-2489","legacy":null,"title":"Arabian Mystery Harp Stinger 2489","user":"Mixkit","page":"https://mixkit.co/free-sound-effects/arabian-mystery-harp-notification-2489/","src":"mixkit.co","origFile":"mixkit-arabian-mystery-harp-2489.mp3","license":"rf-mixkit","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["ambient","harp","loom-chasms","modal","zeijani"],"note":"Solitary modal desert harp phrase for Zeijani culture and Loom-Chasms.","duration":6.97,"file":"previews/mixkit-arabian-mystery-harp-2489.mp3"},{"id":"mixkit-bells-of-mystery-581","legacy":null,"title":"Bells of Mystery Chime 581","user":"Mixkit","page":"https://mixkit.co/free-sound-effects/bells-of-mystery-581/","src":"mixkit.co","origFile":"mixkit-bells-of-mystery-581.mp3","license":"rf-mixkit","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["ambient","bells","chime","mystery","screamer-shallows"],"note":"Ethereal solitary mystery bells for crystal flats and wind whistlers.","duration":13.38,"file":"previews/mixkit-bells-of-mystery-581.mp3"},{"id":"mixkit-calm-thunderstorm-jungle-2415","legacy":null,"title":"Calm Thunderstorm in the Jungle 2415","user":"Mixkit","page":"https://mixkit.co/free-sound-effects/calm-thunderstorm-in-the-jungle-2415/","src":"mixkit.co","origFile":"mixkit-calm-thunderstorm-jungle-2415.mp3","license":"rf-mixkit","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["jungle","rain","storm","thunder","weather"],"note":"Rainforest canopy thunderstorm with distant thunder roll for auto/rain weather.","duration":99.63,"file":"previews/mixkit-calm-thunderstorm-jungle-2415.mp3"},{"id":"mixkit-cinematic-ancient-drums-heartbeat-487","legacy":null,"title":"Cinematic Ancient Drums Heartbeat 487","user":"Mixkit","page":"https://mixkit.co/free-sound-effects/cinematic-ancient-drums-heartbeat-487/","src":"mixkit.co","origFile":"mixkit-cinematic-ancient-drums-heartbeat-487.mp3","license":"rf-mixkit","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["ancient","combat","drum","heartbeat","korona","the-arch-seamounts"],"note":"Low ancient ritual drum heartbeat combat pulse for deep jungle and seamount surges.","duration":77.14,"file":"previews/mixkit-cinematic-ancient-drums-heartbeat-487.mp3"},{"id":"mixkit-cinematic-mystery-trailer-drum-hit-546","legacy":null,"title":"Cinematic Mystery Trailer Drum Hit 546","user":"Mixkit","page":"https://mixkit.co/free-sound-effects/cinematic-mystery-trailer-drum-hit-546/","src":"mixkit.co","origFile":"mixkit-cinematic-mystery-trailer-drum-hit-546.mp3","license":"rf-mixkit","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["combat","drum","high-rift","hit","percussion"],"note":"Resonant mystery drum hit for high cataract canyon combat.","duration":10.45,"file":"previews/mixkit-cinematic-mystery-trailer-drum-hit-546.mp3"},{"id":"mixkit-cinematic-tension-choir-transition-662","legacy":null,"title":"Cinematic Tension Choir Transition 662","user":"Mixkit","page":"https://mixkit.co/free-sound-effects/cinematic-tension-choir-transition-662/","src":"mixkit.co","origFile":"mixkit-cinematic-tension-choir-transition-662.mp3","license":"rf-mixkit","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["ambient","choir","drone","voth"],"note":"Eerie rising choral tension drone across misty wetlands.","duration":21.76,"file":"previews/mixkit-cinematic-tension-choir-transition-662.mp3"},{"id":"mixkit-crystal-chime-3108","legacy":null,"title":"Crystal Chime Resonance 3108","user":"Mixkit","page":"https://mixkit.co/free-sound-effects/crystal-chime-3108/","src":"mixkit.co","origFile":"mixkit-crystal-chime-3108.mp3","license":"rf-mixkit","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["chime","crystal","cultural","ethereal","screamers"],"note":"Pure high-frequency crystal resonance matching Screamer crystalline harmonics.","duration":3.28,"file":"previews/mixkit-crystal-chime-3108.mp3"},{"id":"mixkit-deep-dark-horror-drum-557","legacy":null,"title":"Deep Dark Horror Drum 557","user":"Mixkit","page":"https://mixkit.co/free-sound-effects/deep-dark-horror-drum-557/","src":"mixkit.co","origFile":"mixkit-deep-dark-horror-drum-557.mp3","license":"rf-mixkit","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["arachnoid-network","combat","dark","drum","horror","necanyons"],"note":"Subterranean heavy combat drum strike for dark chasm encounters.","duration":6.39,"file":"previews/mixkit-deep-dark-horror-drum-557.mp3"},{"id":"mixkit-locking-shop-door-202","legacy":null,"title":"Locking Shop Door with Keys 202","user":"Mixkit","page":"https://mixkit.co/free-sound-effects/locking-a-shop-door-with-keys-202/","src":"mixkit.co","origFile":"mixkit-locking-shop-door-202.mp3","license":"rf-mixkit","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.tool","tags":["customs-clerks","door","foley","keys","lock","shopkeepers-assistants","town-guard"],"note":"Heavy brass key turning in shop bolt lock at night curfew.","duration":9.17,"file":"previews/mixkit-locking-shop-door-202.mp3"},{"id":"mixkit-meditation-bell-chime-3109","legacy":null,"title":"Relaxing Meditation Bell Chime 3109","user":"Mixkit","page":"https://mixkit.co/free-sound-effects/relaxing-bell-chime-3109/","src":"mixkit.co","origFile":"mixkit-meditation-bell-chime-3109.mp3","license":"rf-mixkit","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["bell","chime","cultural","eternian","meditation","monastery","monks-of-history"],"note":"Meditative sustained bell chime for Monks of History cloister ritual.","duration":2.68,"file":"previews/mixkit-meditation-bell-chime-3109.mp3"},{"id":"mixkit-tactical-drone-ambience-2744","legacy":null,"title":"Tactical Subterranean Drone Ambience 2744","user":"Mixkit","page":"https://mixkit.co/free-sound-effects/tactical-drone-ambience-2744/","src":"mixkit.co","origFile":"mixkit-tactical-drone-ambience-2744.mp3","license":"rf-mixkit","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["ambient","arachnoid-network","drone","subterranean"],"note":"Desolate low-frequency drone bed for deep web labyrinths.","duration":96.14,"file":"previews/mixkit-tactical-drone-ambience-2744.mp3"},{"id":"mixkit-tribal-ritual-drums-567","legacy":null,"title":"Tribal Ritual Drums 567","user":"Mixkit","page":"https://mixkit.co/free-sound-effects/tribal-ritual-drums-567/","src":"mixkit.co","origFile":"mixkit-tribal-ritual-drums-567.mp3","license":"rf-mixkit","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["combat","drum","ritual","swamp","tribal","voth"],"note":"Muffled tribal ritual combat percussion rhythm for stagnant marshes and swamps.","duration":40.43,"file":"previews/mixkit-tribal-ritual-drums-567.mp3"},{"id":"mixkit-wind-blowing-ambience-2658","legacy":null,"title":"Wind Blowing Ambience 2658","user":"Mixkit","page":"https://mixkit.co/free-sound-effects/wind-blowing-ambience-2658/","src":"mixkit.co","origFile":"mixkit-wind-blowing-ambience-2658.mp3","license":"rf-mixkit","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["breeze","clear","open","weather","wind"],"note":"Gentle open prairie and canopy breeze for clear weather state.","duration":117.53,"file":"previews/mixkit-wind-blowing-ambience-2658.mp3"},{"id":"mixkit-winter-wind-loop-1175","legacy":null,"title":"Winter Wind Loop 1175","user":"Mixkit","page":"https://mixkit.co/free-sound-effects/winter-wind-loop-1175/","src":"mixkit.co","origFile":"mixkit-winter-wind-loop-1175.mp3","license":"rf-mixkit","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["chill","snow","snowfall","weather","wind","winter"],"note":"Subtle low winter breeze with soft chill whispers for snowfall weather state.","duration":25.76,"file":"previews/mixkit-winter-wind-loop-1175.mp3"},{"id":"noaa-atlantic-cod","legacy":null,"title":"Atlantic Cod","user":"NOAA Fisheries, Northeast Fisheries Science Center, Passive Acoustics Branch","page":"https://www.fisheries.noaa.gov/national/science-data/sounds-ocean-fish-and-invertebrates","src":"www.fisheries.noaa.gov","origFile":"noaa-atlantic-cod.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"sfx.creature","tags":["alien","call","fish","grunt","underwater"],"note":"NOAA citation record names the recording creator as NOAA Fisheries, NEFSC, Passive Acoustics Branch (2023), matching U.S. federal work. Official NOAA copyright guidance permits NOAA audio to be downloaded and distributed and asks for source credit. File is the NOAA-hosted original clip.","duration":6.12,"file":"previews/noaa-atlantic-cod.mp3"},{"id":"noaa-earthquake","legacy":null,"title":"Earthquake","user":"NOAA Fisheries, Northeast Fisheries Science Center, Passive Acoustics Branch","page":"https://www.fisheries.noaa.gov/s3/2023-04/Quake-NOAA-Kline-01-amplified-LPfilter200-earthquake-clip.mp3","src":"www.fisheries.noaa.gov","origFile":"noaa-earthquake.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"amb.element","tags":["arachnoid-network","earthquake","high-rift","loom-chasms","rumble","seismic","tectonic"],"note":"NOAA Fisheries NEFSC Passive Acoustics Branch recording; useful as a tectonic rumble/event for Loom-Chasms, High Rift, and Arachnoid Network. Canonical NOAA collection page: https://www.fisheries.noaa.gov/national/science-data/sounds-ocean-environmental-and-anthropogenic","duration":83,"file":"previews/noaa-earthquake.mp3"},{"id":"noaa-snapping-shrimp","legacy":null,"title":"Snapping Shrimp","user":"NOAA Fisheries, Northeast Fisheries Science Center, Passive Acoustics Branch","page":"https://www.fisheries.noaa.gov/s3/2023-04/Alsp-snaps-NOAA-PAGroup-02-amplified-snapping-shrimp-clip.mp3","src":"www.fisheries.noaa.gov","origFile":"noaa-snapping-shrimp.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"sfx.creature","tags":["click","giant-insect","invertebrate","shrimp","snap","underwater"],"note":"Recording listed on NOAA Fisheries Sounds of Ocean Fish and Invertebrates; item-specific hosted audio URL used to distinguish this clip. Usage terms verified on NOAA copyright page.","duration":5.04,"file":"previews/noaa-snapping-shrimp.mp3"},{"id":"noaa-soundscape","legacy":null,"title":"Soundscape","user":"NOAA Fisheries, Northeast Fisheries Science Center, Passive Acoustics Branch","page":"https://www.fisheries.noaa.gov/s3/2023-04/Sdsc01-HourlySancSdCompiled-GRNMS-NOAA-PAGroup-26-amplified-soundscape-clip.mp3","src":"www.fisheries.noaa.gov","origFile":"noaa-soundscape.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"amb.bed","tags":["arch-seamounts","chorus","fish","marine","shrimp","soundscape","underwater"],"note":"NOAA Fisheries NEFSC Passive Acoustics Branch underwater soundscape; the official page spectrogram identifies snapping shrimp and fish chorusing; useful as a biological bed reference for Arch Seamounts. Review for any non-biological recording artifacts before production use. Canonical NOAA collection page: https://www.fisheries.noaa.gov/national/science-data/sounds-ocean-environmental-and-anthropogenic","duration":60,"file":"previews/noaa-soundscape.mp3"},{"id":"noaa-toadfish","legacy":null,"title":"Toadfish","user":"NOAA Fisheries, Northeast Fisheries Science Center, Passive Acoustics Branch","page":"https://www.fisheries.noaa.gov/s3/2023-04/Opsp-tonal-NOAA-PAGroup-01-amplified-LPfilter500-toadfish-clip.mp3","src":"www.fisheries.noaa.gov","origFile":"noaa-toadfish.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"sfx.creature","tags":["call","fish","toadfish","tonal","underwater"],"note":"Recording listed on NOAA Fisheries Sounds of Ocean Fish and Invertebrates; item-specific hosted audio URL used to distinguish this clip. Usage terms verified on NOAA copyright page.","duration":5.04,"file":"previews/noaa-toadfish.mp3"},{"id":"nps-alligator","legacy":"nps-alligator","title":"American Alligator Bellow (Everglades)","user":"U.S. National Park Service","page":"https://www.nps.gov/subjects/sound/sounds-alligator.htm","src":"NPS Sound Gallery","origFile":"nps-alligator.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"raw","tags":["strange"],"note":"NPS Public Domain: sub-bass Everglades reptile bellow; try 0.5x","duration":25.63,"file":"previews/nps-alligator.mp3"},{"id":"nps-anhinga","legacy":"nps-anhinga","title":"Anhinga Rattling Calls (Everglades)","user":"U.S. National Park Service","page":"https://www.nps.gov/subjects/sound/sounds-anhinga.htm","src":"NPS Sound Gallery","origFile":"nps-anhinga.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"sfx.creature","tags":["call"],"note":"NPS Public Domain: prehistoric rattling Everglades waterbird","duration":10.24,"file":"previews/nps-anhinga.mp3"},{"id":"nps-avalanche","legacy":null,"title":"Avalanche","user":"National Park Service (NPS)","page":"https://www.nps.gov/subjects/sound/avalanche.htm","src":"NPS Sound Gallery","origFile":"nps-avalanche.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"amb.element","tags":["avalanche","crook-glacier","geological","ice","impact","ne-tharn"],"note":"Booming and banging avalanche recording from Denali; useful as a glacial or cold-plateau mass-movement event.","duration":6,"file":"previews/nps-avalanche.mp3"},{"id":"nps-bearcubs","legacy":null,"title":"Bear with cubs","user":"National Park Service (NPS)","page":"https://www.nps.gov/subjects/sound/sounds-bearcubs.htm","src":"NPS Sound Gallery","origFile":"nps-bearcubs.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"sfx.creature","tags":["bear","call","cubs","mammal","wildlife"],"note":"NPS transcript describes bear cubs making mewling, crying noises; possible alien infant or small creature call. Original NPS MP3, unchanged. NPS Sound Gallery states public-domain use and asks for appropriate credit.","duration":6.277375,"file":"previews/nps-bearcubs.mp3"},{"id":"nps-bees","legacy":"nps-bees","title":"Swarming Bees Buzz (Yosemite)","user":"U.S. National Park Service","page":"https://www.nps.gov/subjects/sound/sounds-bee.htm","src":"NPS Sound Gallery","origFile":"nps-bees.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"amb.element","tags":["insect"],"note":"NPS Public Domain: dense swarm hum; pitch down for heavy flyers","duration":2.85,"file":"previews/nps-bees.mp3"},{"id":"nps-boreal-chorus-frogs","legacy":"nps-boreal-chorus-frogs","title":"Boreal Chorus Frogs (Yellowstone)","user":"NPS/Neal Herbert","page":"https://www.nps.gov/yell/learn/photosmultimedia/sounds-chorusfrogs.htm","src":"NPS Sound Gallery","origFile":"nps-boreal-chorus-frogs.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"sfx.creature","tags":["call","chorus-frogs"],"note":"boreal chorus frogs (comb-strum creaks); slow 2x for a ratcheting insect-frog","duration":41.352,"file":"previews/nps-boreal-chorus-frogs.mp3"},{"id":"nps-common-poorwill","legacy":"nps-common-poorwill","title":"Common Poorwill","user":"U.S. National Park Service","page":"https://www.nps.gov/subjects/sound/sounds-common-poorwill.htm","src":"NPS Sound Gallery","origFile":"nps-common-poorwill.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"sfx.creature","tags":["bird","poorwill","temperate"],"note":"a high whistled call; try 0.5x","duration":6.56,"file":"previews/nps-common-poorwill.mp3"},{"id":"nps-common-raven","legacy":"nps-common-raven","title":"Common Raven calls (Grand Teton)","user":"U.S. National Park Service","page":"https://www.nps.gov/subjects/sound/sounds-common-raven.htm","src":"NPS Sound Gallery","origFile":"nps-common-raven.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"sfx.creature","tags":["bird","raven","temperate"],"note":"common raven croaks and knocks; varied calls for a scavenger","duration":5.747,"file":"previews/nps-common-raven.mp3"},{"id":"nps-coyote-chase","legacy":null,"title":"Coyote Chase","user":"National Park Service (NPS)","page":"https://www.nps.gov/subjects/sound/sounds-coyote-chase.htm","src":"NPS Sound Gallery","origFile":"nps-coyote-chase.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"sfx.creature","tags":["coyote","howl","mammal","running","wildlife"],"note":"NPS transcript describes a coyote howl followed by rustling, running, squawking, and another howl; useful as a layered creature movement/call. Original NPS MP3, unchanged. NPS Sound Gallery states public-domain use and asks for appropriate credit.","duration":11.47575,"file":"previews/nps-coyote-chase.mp3"},{"id":"nps-crickets","legacy":"nps-crickets","title":"Night Crickets Chorus","user":"U.S. National Park Service","page":"https://www.nps.gov/subjects/sound/sounds-crickets.htm","src":"NPS Sound Gallery","origFile":"nps-crickets.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"amb.element","tags":["insect"],"note":"NPS Public Domain: clean rhythmic cricket layer","duration":29.18,"file":"previews/nps-crickets.mp3"},{"id":"nps-dawn-chorus","legacy":"nps-dawn-chorus","title":"Dawn Chorus in Amphitheater","user":"U.S. National Park Service","page":"https://www.nps.gov/subjects/sound/sounds-dawnchorus_bryce.htm","src":"NPS Sound Gallery","origFile":"nps-dawn-chorus.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"amb.bed","tags":["hyperjungle","hyperjungle-n","quiet"],"note":"NPS Public Domain: echoing canyon/forest dawn","duration":10.06,"file":"previews/nps-dawn-chorus.mp3"},{"id":"nps-elk","legacy":"nps-elk","title":"Elk Bugling Unearthly Whistle","user":"U.S. National Park Service","page":"https://www.nps.gov/subjects/sound/sounds-elk.htm","src":"NPS Sound Gallery","origFile":"nps-elk.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"sfx.creature","tags":["alien-bugle","howl","primate"],"note":"NPS Public Domain · bizarre, screaming glissando whistle ending in guttural grunts","duration":20.58,"file":"previews/nps-elk.mp3"},{"id":"nps-grasshopper","legacy":"nps-grasshopper","title":"Grasshopper Stridulation (Yosemite)","user":"U.S. National Park Service","page":"https://www.nps.gov/subjects/sound/sounds-grasshopper.htm","src":"NPS Sound Gallery","origFile":"nps-grasshopper.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"amb.element","tags":["insect"],"note":"NPS Public Domain: dry mechanical stridulation; try 0.5x","duration":2.93,"file":"previews/nps-grasshopper.mp3"},{"id":"nps-green-treefrog","legacy":"nps-green-treefrog","title":"American Green Tree Frog (Everglades)","user":"U.S. National Park Service","page":"https://www.nps.gov/subjects/sound/sounds-green-treefrog.htm","src":"NPS Sound Gallery","origFile":"nps-green-treefrog.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"sfx.creature","tags":["call"],"note":"NPS Public Domain: nasal, reed-like Everglades tree frog","duration":9.98,"file":"previews/nps-green-treefrog.mp3"},{"id":"nps-humpback","legacy":"nps-humpback","title":"Humpback Whale Hydrophone Vocalizations (Glacier Bay)","user":"U.S. National Park Service","page":"https://www.nps.gov/subjects/sound/sounds-humpback-whale.htm","src":"NPS Sound Gallery","origFile":"nps-humpback.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"raw","tags":["strange"],"note":"NPS Public Domain: hydrophone whale song; try 2x for a canopy leviathan","duration":7.55,"file":"previews/nps-humpback.mp3"},{"id":"nps-ocean","legacy":null,"title":"Ocean","user":"National Park Service (NPS)","page":"https://www.nps.gov/subjects/sound/sounds-ocean.htm","src":"NPS Sound Gallery","origFile":"nps-ocean.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"amb.element","tags":["arch-seamounts","coastal","gulls","ocean","ria-delta","surf","water"],"note":"Rolling waves with gull calls, recorded at Olympic National Park; a short coastal/wave texture for the Arch or Ria coast.","duration":6,"file":"previews/nps-ocean.mp3"},{"id":"nps-pigfrog","legacy":"nps-pigfrog","title":"Pig Frog Grunts (Everglades)","user":"U.S. National Park Service","page":"https://www.nps.gov/subjects/sound/sounds-pigfrog.htm","src":"NPS Sound Gallery","origFile":"nps-pigfrog.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"sfx.creature","tags":["call"],"note":"NPS Public Domain: deep guttural Everglades grunts; try 0.5x","duration":2.09,"file":"previews/nps-pigfrog.mp3"},{"id":"nps-ptarmigan","legacy":"nps-ptarmigan","title":"Ptarmigan calls (Denali)","user":"U.S. National Park Service","page":"https://www.nps.gov/subjects/sound/sounds-ptarmigan.htm","src":"NPS Sound Gallery","origFile":"nps-ptarmigan.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"sfx.creature","tags":["bird","ptarmigan","temperate"],"note":"ptarmigan's rattling, belching call; pitch down for a strange croaking beast","duration":7.053,"file":"previews/nps-ptarmigan.mp3"},{"id":"nps-rain","legacy":"nps-rain","title":"Forest Rain (Devils Postpile)","user":"U.S. National Park Service","page":"https://www.nps.gov/subjects/sound/sounds-rain.htm","src":"NPS Sound Gallery","origFile":"nps-rain.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"amb.bed","tags":["hyperjungle","hyperjungle-s","rain"],"note":"NPS Public Domain: clean forest rain layer","duration":4.96,"file":"previews/nps-rain.mp3"},{"id":"nps-rockfall","legacy":null,"title":"Rockfall","user":"National Park Service (NPS)","page":"https://www.nps.gov/subjects/sound/rockfall.htm","src":"NPS Sound Gallery","origFile":"nps-rockfall.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"amb.element","tags":["arachnoid-network","geological","high-rift","rockfall","scree","siphon-pits"],"note":"Rocks tumbling down a slope at Yellowstone; useful for crater rims, rift walls, and basalt talus events.","duration":9,"file":"previews/nps-rockfall.mp3"},{"id":"nps-sandhill-crane","legacy":"nps-sandhill-crane","title":"Sandhill Crane","user":"U.S. National Park Service","page":"https://www.nps.gov/subjects/sound/sounds-sandhill-crane.htm","src":"NPS Sound Gallery","origFile":"nps-sandhill-crane.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"sfx.creature","tags":["bird","crane","temperate"],"note":"rolling, rattling bugle; sounds prehistoric","duration":6.3,"file":"previews/nps-sandhill-crane.mp3"},{"id":"nps-sandhill-cranes","legacy":"nps-sandhill-cranes","title":"Sandhill Cranes calling (Denali)","user":"U.S. National Park Service","page":"https://www.nps.gov/subjects/sound/sounds-sandhill-crane.htm","src":"NPS Sound Gallery","origFile":"nps-sandhill-cranes.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"sfx.creature","tags":["bird","sandhill-cranes","temperate"],"note":"rolling bugle calls of sandhill cranes; prehistoric and alien","duration":6.296,"file":"previews/nps-sandhill-cranes.mp3"},{"id":"nps-spadefoot-toad","legacy":"nps-spadefoot-toad","title":"Couch's Spadefoot Toad Chorus (Saguaro)","user":"U.S. National Park Service","page":"https://www.nps.gov/subjects/sound/cspadefoottoad.htm","src":"NPS Sound Gallery","origFile":"nps-spadefoot-toad.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"sfx.creature","tags":["call"],"note":"NPS Public Domain: eerie, raspy amphibian wail","duration":36.49,"file":"previews/nps-spadefoot-toad.mp3"},{"id":"nps-spotted-bat","legacy":"nps-spotted-bat","title":"Spotted Bat Echolocation Clicks (Yosemite)","user":"U.S. National Park Service","page":"https://www.nps.gov/subjects/sound/sounds-spotted-bat.htm","src":"NPS Sound Gallery","origFile":"nps-spotted-bat.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"raw","tags":["strange"],"note":"NPS Public Domain: high-pitched biological sonar clicks","duration":6.92,"file":"previews/nps-spotted-bat.mp3"},{"id":"nps-spotted-owl","legacy":"nps-spotted-owl","title":"Spotted Owl","user":"U.S. National Park Service","page":"https://www.nps.gov/subjects/sound/sounds-spotted-owl.htm","src":"NPS Sound Gallery","origFile":"nps-spotted-owl.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"sfx.creature","tags":["bird","spotted-owl","temperate"],"note":"deep hoots; pitch down for something large","duration":5.3,"file":"previews/nps-spotted-owl.mp3"},{"id":"nps-stream","legacy":null,"title":"Stream","user":"National Park Service (NPS)","page":"https://www.nps.gov/subjects/sound/sounds-stream.htm","src":"NPS Sound Gallery","origFile":"nps-stream.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"amb.element","tags":["flowing-water","ria-delta","ria-river","river","stream","water"],"note":"Flowing stream recording from Muir Woods; a water-current layer for the Ria River Valley and Double Delta.","duration":5,"file":"previews/nps-stream.mp3"},{"id":"nps-uau-petrel","legacy":"nps-uau-petrel","title":"'Ua'u / Hawaiian Petrel Nocturnal Calls (Haleakala)","user":"U.S. National Park Service","page":"https://www.nps.gov/subjects/sound/sounds-uau.htm","src":"NPS Sound Gallery","origFile":"nps-uau-petrel.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"sfx.creature","tags":["call"],"note":"NPS Public Domain: uncanny nocturnal Hawaiian petrel calls","duration":26.04,"file":"previews/nps-uau-petrel.mp3"},{"id":"nps-wilsons-snipe","legacy":"nps-wilsons-snipe","title":"Wilson's Snipe winnowing (Yellowstone)","user":"NPS/Jennifer Jerrett","page":"https://www.nps.gov/yell/learn/photosmultimedia/sounds-wilsonssnip.htm","src":"NPS Sound Gallery","origFile":"nps-wilsons-snipe.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"sfx.creature","tags":["bird","snipe-winnowing","temperate"],"note":"Wilson's snipe winnowing (tail feathers) at night; first 120 s; a ghostly hollow whistle","duration":120.007,"file":"previews/nps-wilsons-snipe.mp3"},{"id":"oga-hammer-on-anvil","legacy":null,"title":"Hammer on Anvil","user":"cynicmusic","page":"https://opengameart.org/content/hammer-on-anvil","src":"OpenGameArt","origFile":"oga-hammer-on-anvil.ogg","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.tool","tags":["anvil","blacksmith","foundry","iron-republic","metal"],"note":"Rhythmic heavy hammer blows striking iron anvil in an Iron Republic foundry.","duration":1.33,"file":"previews/oga-hammer-on-anvil.mp3"},{"id":"oga-insect-or-alien-scream","legacy":null,"title":"Insect or alien scream","user":"qubodup","page":"https://opengameart.org/content/insect-or-alien-scream","src":"OpenGameArt","origFile":"oga-insect-or-alien-scream.flac","license":"cc0","lic":"CC0","credit":"","share":true,"category":"raw","tags":["alien","giant-insect","insect","scream"],"note":"chittering insectoid scream; already alien","duration":5,"file":"previews/oga-insect-or-alien-scream.mp3"},{"id":"oga-peacock-scream","legacy":null,"title":"Peacock scream","user":"popthebubbles4","page":"https://opengameart.org/content/peacock-scream","src":"OpenGameArt","origFile":"oga-peacock-scream.flac","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.creature","tags":["bird","scream"],"note":"piercing peacock scream; a jungle shriek","duration":5,"file":"previews/oga-peacock-scream.mp3"},{"id":"oga-smithing-workshop","legacy":null,"title":"Smithing Workshop Hammer & Quench","user":"HaelDB","page":"https://opengameart.org/content/smithing-sound","src":"OpenGameArt","origFile":"oga-smithing-workshop.ogg","license":"cc-by-3.0","lic":"CC BY 3.0: credit the recordist","credit":"\"Smithing Workshop Hammer & Quench\" by HaelDB, https://opengameart.org/content/smithing-sound, CC BY 3.0 (https://creativecommons.org/licenses/by/3.0/)","share":true,"category":"sfx.tool","tags":["forge","hammer","iron-republic","metal","smithing"],"note":"Sequence of anvil hammer strikes and sizzling quench in foundry water.","duration":3.96,"file":"previews/oga-smithing-workshop.mp3"},{"id":"oga-their-coming-horn","legacy":null,"title":"Ancient War Horn Call","user":"spookymodem","page":"https://opengameart.org/content/their-coming-generic-horn-sound","src":"OpenGameArt","origFile":"oga-their-coming-horn.ogg","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.combat","tags":["giants","horn","mountain-echo","talovolci","war-horn"],"note":"Deep reverberant war horn blast echoing across high mountain chasms of the Cloud Giants.","duration":5.15,"file":"previews/oga-their-coming-horn.mp3"},{"id":"oga-tiny-vicious-creature","legacy":null,"title":"Tiny vicious creature","user":"Darsycho","page":"https://opengameart.org/content/tiny-vicious-creature","src":"OpenGameArt","origFile":"oga-tiny-vicious-creature.ogg","license":"cc0","lic":"CC0","credit":"","share":true,"category":"raw","tags":["creature","growl"],"note":"small snarling creature; pitch down for something larger","duration":5,"file":"previews/oga-tiny-vicious-creature.mp3"},{"id":"pixabay-006379_starlings-various-weird-calls-noisy-7am-stratford","legacy":null,"title":"006379 Starlings Various Weird Calls Noisy 7Am Stratford B 190721Mp3","user":"Freesound Community","page":"https://pixabay.com/sound-effects/006379_starlings-various-weird-calls-noisy-7am-stratford-b-190721mp3-50597/","src":"pixabay.com","origFile":"freesound_community-006379_starlings-various-weird-calls-noisy-7am-stratford-b-190721mp3-50597.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["alien","bird","creature","fauna","voice"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":231.02,"file":"previews/pixabay-006379_starlings-various-weird-calls-noisy-7am-stratford.mp3"},{"id":"pixabay-026912-bird-chirping-rainfores-74552","legacy":null,"title":"026912 Bird Chirping Rainforest Sound","user":"Freesound Community","page":"https://pixabay.com/sound-effects/026912_bird-chirping-rainforest-sound-74552/","src":"pixabay.com","origFile":"freesound_community-026912_bird-chirping-rainforest-sound-74552.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["ambient","rainforest","weather"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":22.86,"file":"previews/pixabay-026912-bird-chirping-rainfores-74552.mp3"},{"id":"pixabay-062740-creepy-ghost-scream-81907","legacy":null,"title":"062740 Creepy Ghost Scream","user":"Freesound Community","page":"https://pixabay.com/sound-effects/062740_creepy-ghost-scream-81907/","src":"pixabay.com","origFile":"freesound_community-062740_creepy-ghost-scream-81907.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["combat","scream","vocal"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":3.52,"file":"previews/pixabay-062740-creepy-ghost-scream-81907.mp3"},{"id":"pixabay-4th-dimension-63571","legacy":null,"title":"4th Dimension","user":"Freesound Community","page":"https://pixabay.com/sound-effects/4th-dimension-63571/","src":"pixabay.com","origFile":"freesound_community-4th-dimension-63571.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.ui","tags":["alien","misc","scifi","space"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community. Sci-fi / exoplanetary atmospheric element.","duration":7.96,"file":"previews/pixabay-4th-dimension-63571.mp3"},{"id":"pixabay-air-impact-wrench-82141","legacy":null,"title":"Air Impact Wrench","user":"Freesound Community","page":"https://pixabay.com/sound-effects/air-impact-wrench-82141/","src":"pixabay.com","origFile":"freesound_community-air-impact-wrench-82141.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","impact","sfx","weapon"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":6.86,"file":"previews/pixabay-air-impact-wrench-82141.mp3"},{"id":"pixabay-alien-exoplanetary-vibration-f-290898","legacy":null,"title":"Alien Exoplanetary Vibration Fnx Sound 2025","user":"Fnx Sound","page":"https://pixabay.com/sound-effects/alien-exoplanetary-vibration-fnx-sound-2025-290898/","src":"pixabay.com","origFile":"fnx_sound-alien-exoplanetary-vibration-fnx-sound-2025-290898.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["alien","element","resonance","scifi","space"],"note":"Downloaded from Pixabay by contributor. Creator: Fnx Sound. Sci-fi / exoplanetary atmospheric element.","duration":25.42,"file":"previews/pixabay-alien-exoplanetary-vibration-f-290898.mp3"},{"id":"pixabay-alien-spaceship-roar-287340","legacy":null,"title":"Alien Spaceship Roar","user":"Fnx Sound","page":"https://pixabay.com/sound-effects/alien-spaceship-roar-287340/","src":"pixabay.com","origFile":"fnx_sound-alien-spaceship-roar-287340.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["alien","creature","resonance","scifi","space"],"note":"Downloaded from Pixabay by contributor. Creator: Fnx Sound. Sci-fi / exoplanetary atmospheric element.","duration":40.97,"file":"previews/pixabay-alien-spaceship-roar-287340.mp3"},{"id":"pixabay-alien-talking-312011","legacy":null,"title":"Alien Talking (Extraterrestrial Vocalizations)","user":"Artificiallyinspired","page":"https://pixabay.com/sound-effects/alien-talking-312011/","src":"pixabay.com","origFile":"artificiallyinspired-alien-talking-312011.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["alien","talking","talk","voice","speech","creature","fauna","extraterrestrial","ancients-valley","vocalization"],"note":"Downloaded from Pixabay by contributor. Creator: Artificiallyinspired.","duration":8.1,"file":"previews/pixabay-alien-talking-312011.mp3"},{"id":"pixabay-alien-technology-resonance-287319","legacy":null,"title":"Alien Technology Resonance","user":"Fnx Sound","page":"https://pixabay.com/sound-effects/alien-technology-resonance-287319/","src":"pixabay.com","origFile":"fnx_sound-alien-technology-resonance-287319.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["alien","element","resonance","scifi","space"],"note":"Downloaded from Pixabay by contributor. Creator: Fnx Sound. Sci-fi / exoplanetary atmospheric element.","duration":10.54,"file":"previews/pixabay-alien-technology-resonance-287319.mp3"},{"id":"pixabay-alien-underworld-sound-287342","legacy":null,"title":"Alien Underworld Sound","user":"Fnx Sound","page":"https://pixabay.com/sound-effects/alien-underworld-sound-287342/","src":"pixabay.com","origFile":"fnx_sound-alien-underworld-sound-287342.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.ui","tags":["alien","misc","scifi","space"],"note":"Downloaded from Pixabay by contributor. Creator: Fnx Sound. Sci-fi / exoplanetary atmospheric element.","duration":16.66,"file":"previews/pixabay-alien-underworld-sound-287342.mp3"},{"id":"pixabay-ambience-sfx-563453","legacy":null,"title":"Ambience Sfx","user":"Mova Background Music","page":"https://pixabay.com/sound-effects/ambience-sfx-563453/","src":"pixabay.com","origFile":"mova_background_music-ambience-sfx-563453.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["ambient","atmosphere","drone"],"note":"Downloaded from Pixabay by contributor. Creator: Mova Background Music.","duration":14.58,"file":"previews/pixabay-ambience-sfx-563453.mp3"},{"id":"pixabay-ambient-soundscapes-006-space-303245","legacy":null,"title":"Ambient Soundscapes 006 Space Atmosphere","user":"Audiopapkin","page":"https://pixabay.com/sound-effects/ambient-soundscapes-006-space-atmosphere-303245/","src":"pixabay.com","origFile":"audiopapkin-ambient-soundscapes-006-space-atmosphere-303245.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.bed","tags":["alien","ambient","atmosphere","drone","scifi","space"],"note":"Downloaded from Pixabay by contributor. Creator: Audiopapkin. Sci-fi / exoplanetary atmospheric element.","duration":163.97,"file":"previews/pixabay-ambient-soundscapes-006-space-303245.mp3"},{"id":"pixabay-ambient-soundscapes-007-space-304974","legacy":null,"title":"Ambient Soundscapes 007 Space Atmosphere","user":"Audiopapkin","page":"https://pixabay.com/sound-effects/ambient-soundscapes-007-space-atmosphere-304974/","src":"pixabay.com","origFile":"audiopapkin-ambient-soundscapes-007-space-atmosphere-304974.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.bed","tags":["alien","ambient","atmosphere","drone","scifi","space"],"note":"Downloaded from Pixabay by contributor. Creator: Audiopapkin. Sci-fi / exoplanetary atmospheric element.","duration":145.08,"file":"previews/pixabay-ambient-soundscapes-007-space-304974.mp3"},{"id":"pixabay-anmlrept-snake-hiss-simulated-482701","legacy":null,"title":"Anmlrept Snake Hiss Simulated Vocal Nicholas Judy Tdc","user":"Designerschoice","page":"https://pixabay.com/sound-effects/anmlrept_snake-hiss-simulated-vocal_nicholas-judy_tdc-482701/","src":"pixabay.com","origFile":"designerschoice-anmlrept_snake-hiss-simulated-vocal_nicholas-judy_tdc-482701.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["creature","vocalization"],"note":"Downloaded from Pixabay by contributor. Creator: Designerschoice.","duration":41.51,"file":"previews/pixabay-anmlrept-snake-hiss-simulated-482701.mp3"},{"id":"pixabay-bamboo-athmo-99544","legacy":null,"title":"Bamboo Athmo","user":"Samuelfjohanns","page":"https://pixabay.com/sound-effects/bamboo-athmo-99544/","src":"pixabay.com","origFile":"samuelfjohanns-bamboo-athmo-99544.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.bed","tags":["ambient","rainforest","weather"],"note":"Downloaded from Pixabay by contributor. Creator: Samuelfjohanns.","duration":29.18,"file":"previews/pixabay-bamboo-athmo-99544.mp3"},{"id":"pixabay-bamboo-flute-02-543358","legacy":null,"title":"Bamboo Flute 02","user":"Mrganso","page":"https://pixabay.com/sound-effects/bamboo-flute-02-543358/","src":"pixabay.com","origFile":"mrganso-bamboo-flute-02-543358.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["acoustic","ambient","flute","instrument","music"],"note":"Downloaded from Pixabay by contributor. Creator: Mrganso.","duration":7.03,"file":"previews/pixabay-bamboo-flute-02-543358.mp3"},{"id":"pixabay-basilisk-angry-hissing-growl-roar-519426","legacy":null,"title":"Basilisk Angry Hissing Growl & Roar","user":"Phatphrogstudio","page":"https://pixabay.com/sound-effects/basilisk-angry-hissing-growl-roar-519426/","src":"pixabay.com","origFile":"phatphrogstudio-basilisk-voice-angry-hissing-growl-roar-519426.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["basilisk","fauna","growl","hiss","mutant","predator","roar"],"note":"Downloaded from Pixabay by contributor. Creator: Phatphrogstudio.","duration":6.84,"file":"previews/pixabay-basilisk-angry-hissing-growl-roar-519426.mp3"},{"id":"pixabay-basilisk-serpent-threat-hiss-482701","legacy":null,"title":"Basilisk Serpent Threat Hiss","user":"Designerschoice","page":"https://pixabay.com/sound-effects/basilisk-serpent-threat-hiss-482701/","src":"pixabay.com","origFile":"designerschoice-anmlrept_snake-hiss-simulated-vocal_nicholas-judy_tdc-482701.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["basilisk","creature","fauna","hiss","reptile","snake","threat"],"note":"Downloaded from Pixabay by contributor. Creator: Designerschoice.","duration":41.51,"file":"previews/pixabay-basilisk-serpent-threat-hiss-482701.mp3"},{"id":"pixabay-basilisk-voice-angry-hissing-g-519426","legacy":null,"title":"Basilisk Voice Angry Hissing Growl Roar","user":"Phatphrogstudio","page":"https://pixabay.com/sound-effects/basilisk-voice-angry-hissing-growl-roar-519426/","src":"pixabay.com","origFile":"phatphrogstudio-basilisk-voice-angry-hissing-growl-roar-519426.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["creature","vocalization"],"note":"Downloaded from Pixabay by contributor. Creator: Phatphrogstudio.","duration":6.84,"file":"previews/pixabay-basilisk-voice-angry-hissing-g-519426.mp3"},{"id":"pixabay-bat-chirp-close-up-29644","legacy":null,"title":"Bat Chirp Close Up","user":"Freesound Community","page":"https://pixabay.com/sound-effects/bat-chirp-close-up-29644/","src":"pixabay.com","origFile":"freesound_community-bat-chirp-close-up-29644.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["alien","bat","creature","fauna","voice"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":29.98,"file":"previews/pixabay-bat-chirp-close-up-29644.mp3"},{"id":"pixabay-battle-warrior-fighting-drums-478210","legacy":null,"title":"Battle Warrior Fighting Drums","user":"Tatamusic","page":"https://pixabay.com/sound-effects/battle-warrior-fighting-drums-478210/","src":"pixabay.com","origFile":"tatamusic-battle-warrior-fighting-drums-478210.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["combat","percussion","war"],"note":"Downloaded from Pixabay by contributor. Creator: Tatamusic. Dynamic combat impact / percussion.","duration":44.75,"file":"previews/pixabay-battle-warrior-fighting-drums-478210.mp3"},{"id":"pixabay-bayside-stillness-with-seabirds-relaxing-ocean-sounds-51","legacy":null,"title":"Bayside Stillness With Seabirds Relaxing Ocean Sounds","user":"Meditativetiger","page":"https://pixabay.com/sound-effects/bayside-stillness-with-seabirds-relaxing-ocean-sounds-515689/","src":"pixabay.com","origFile":"meditativetiger-bayside-stillness-with-seabirds-relaxing-ocean-sounds-515689.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["alien","bird","creature","fauna","voice"],"note":"Downloaded from Pixabay by contributor. Creator: Meditativetiger.","duration":32.03,"file":"previews/pixabay-bayside-stillness-with-seabirds-relaxing-ocean-sounds-51.mp3"},{"id":"pixabay-bongo-clean-526720","legacy":null,"title":"Bongo Clean","user":"Adinkra Audio","page":"https://pixabay.com/sound-effects/bongo-clean-526720/","src":"pixabay.com","origFile":"adinkra_audio-bongo-clean-526720.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["combat","drums","music","percussion","tribal"],"note":"Downloaded from Pixabay by contributor. Creator: Adinkra Audio.","duration":16.04,"file":"previews/pixabay-bongo-clean-526720.mp3"},{"id":"pixabay-bubbling-stream-65616","legacy":null,"title":"Bubbling Stream","user":"Freesound Community","page":"https://pixabay.com/sound-effects/bubbling-stream-65616/","src":"pixabay.com","origFile":"freesound_community-bubbling-stream-65616.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.ui","tags":["foley"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":30.49,"file":"previews/pixabay-bubbling-stream-65616.mp3"},{"id":"pixabay-bullet-hit-metal-84818","legacy":null,"title":"Bullet Hit Metal","user":"Freesound Community","page":"https://pixabay.com/sound-effects/bullet-hit-metal-84818/","src":"pixabay.com","origFile":"freesound_community-bullet-hit-metal-84818.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["foley","impact","metal"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":0.67,"file":"previews/pixabay-bullet-hit-metal-84818.mp3"},{"id":"pixabay-cargo-ship-horn-352063","legacy":null,"title":"Cargo Ship Horn","user":"Universfield","page":"https://pixabay.com/sound-effects/cargo-ship-horn-352063/","src":"pixabay.com","origFile":"universfield-cargo-ship-horn-352063.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["ambient","sfx","soundscape"],"note":"Downloaded from Pixabay by contributor. Creator: Universfield.","duration":2.45,"file":"previews/pixabay-cargo-ship-horn-352063.mp3"},{"id":"pixabay-chaos-sphere-180630","legacy":null,"title":"Chaos Sphere","user":"Soundreality","page":"https://pixabay.com/sound-effects/chaos-sphere-180630/","src":"pixabay.com","origFile":"soundreality-chaos-sphere-180630.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.ui","tags":["misc"],"note":"Downloaded from Pixabay by contributor. Creator: Soundreality.","duration":24.05,"file":"previews/pixabay-chaos-sphere-180630.mp3"},{"id":"pixabay-charging-machine-90403","legacy":null,"title":"Charging Machine","user":"Freesound Community","page":"https://pixabay.com/sound-effects/charging-machine-90403/","src":"pixabay.com","origFile":"freesound_community-charging-machine-90403.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.tool","tags":["industrial","machine","mechanical","tool"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":4.73,"file":"previews/pixabay-charging-machine-90403.mp3"},{"id":"pixabay-cinematic-ambient-pad-485511","legacy":null,"title":"Cinematic Ambient Pad","user":"Soundreality","page":"https://pixabay.com/sound-effects/cinematic-ambient-pad-485511/","src":"pixabay.com","origFile":"soundreality-cinematic-ambient-pad-485511.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.bed","tags":["ambient","atmosphere","drone"],"note":"Downloaded from Pixabay by contributor. Creator: Soundreality.","duration":55.42,"file":"previews/pixabay-cinematic-ambient-pad-485511.mp3"},{"id":"pixabay-cinematic-background-1-293545","legacy":null,"title":"Cinematic Background 1","user":"Ncprime","page":"https://pixabay.com/sound-effects/cinematic-background-1-293545/","src":"pixabay.com","origFile":"ncprime-cinematic-background-1-293545.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.ui","tags":["misc"],"note":"Downloaded from Pixabay by contributor. Creator: Ncprime.","duration":7.47,"file":"previews/pixabay-cinematic-background-1-293545.mp3"},{"id":"pixabay-cliffs-mist-and-seabird-echoes-relaxing-ocean-sounds-515","legacy":null,"title":"Cliffs Mist And Seabird Echoes Relaxing Ocean Sounds","user":"Meditativetiger","page":"https://pixabay.com/sound-effects/cliffs-mist-and-seabird-echoes-relaxing-ocean-sounds-515702/","src":"pixabay.com","origFile":"meditativetiger-cliffs-mist-and-seabird-echoes-relaxing-ocean-sounds-515702.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["alien","bird","creature","fauna","voice"],"note":"Downloaded from Pixabay by contributor. Creator: Meditativetiger.","duration":32.03,"file":"previews/pixabay-cliffs-mist-and-seabird-echoes-relaxing-ocean-sounds-515.mp3"},{"id":"pixabay-compressed-air-gun-burst-504173","legacy":null,"title":"Compressed Air Gun Burst","user":"Soundeffectsparty","page":"https://pixabay.com/sound-effects/compressed-air-gun-burst-504173/","src":"pixabay.com","origFile":"soundeffectsparty-compressed-air-gun-burst-504173.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","impact","sfx","weapon"],"note":"Downloaded from Pixabay by contributor. Creator: Soundeffectsparty.","duration":5.04,"file":"previews/pixabay-compressed-air-gun-burst-504173.mp3"},{"id":"pixabay-congas-and-woodblock-526722","legacy":null,"title":"Congas And Woodblock","user":"Adinkra Audio","page":"https://pixabay.com/sound-effects/congas-and-woodblock-526722/","src":"pixabay.com","origFile":"adinkra_audio-congas-and-woodblock-526722.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["combat","drums","music","percussion","tribal"],"note":"Downloaded from Pixabay by contributor. Creator: Adinkra Audio.","duration":16.04,"file":"previews/pixabay-congas-and-woodblock-526722.mp3"},{"id":"pixabay-construction-sounds-oscillating-saw-free-high-quality-so","legacy":null,"title":"Construction Sounds Oscillating Saw Free High Quality Sound Fx","user":"Freesound Community","page":"https://pixabay.com/sound-effects/construction-sounds-oscillating-saw-free-high-quality-sound-fx-60862/","src":"pixabay.com","origFile":"freesound_community-construction-sounds-oscillating-saw-free-high-quality-sound-fx-60862.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.tool","tags":["industrial","machine","mechanical","tool"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":61.63,"file":"previews/pixabay-construction-sounds-oscillating-saw-free-high-quality-so.mp3"},{"id":"pixabay-coqui-88362","legacy":null,"title":"Coqui","user":"Freesound Community","page":"https://pixabay.com/sound-effects/coqui-88362/","src":"pixabay.com","origFile":"freesound_community-coqui-88362.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["creature","vocalization"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":1.57,"file":"previews/pixabay-coqui-88362.mp3"},{"id":"pixabay-coqui-galore-209528","legacy":null,"title":"Coqui Galore","user":"Empressnefertitimumbi","page":"https://pixabay.com/sound-effects/coqui-galore-209528/","src":"pixabay.com","origFile":"empressnefertitimumbi-coqui-galore-209528.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["creature","vocalization"],"note":"Downloaded from Pixabay by contributor. Creator: Empressnefertitimumbi.","duration":61.7,"file":"previews/pixabay-coqui-galore-209528.mp3"},{"id":"pixabay-cosmic-alien-frequency-287329","legacy":null,"title":"Cosmic Alien Frequency","user":"Fnx Sound","page":"https://pixabay.com/sound-effects/cosmic-alien-frequency-287329/","src":"pixabay.com","origFile":"fnx_sound-cosmic-alien-frequency-287329.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.ui","tags":["alien","misc","scifi","space"],"note":"Downloaded from Pixabay by contributor. Creator: Fnx Sound. Sci-fi / exoplanetary atmospheric element.","duration":10.54,"file":"previews/pixabay-cosmic-alien-frequency-287329.mp3"},{"id":"pixabay-cosmic-signal-351588","legacy":null,"title":"Cosmic Signal","user":"Diff Style","page":"https://pixabay.com/sound-effects/cosmic-signal-351588/","src":"pixabay.com","origFile":"diff_style-cosmic-signal-351588.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.ui","tags":["alien","misc","scifi","space"],"note":"Downloaded from Pixabay by contributor. Creator: Diff Style. Sci-fi / exoplanetary atmospheric element.","duration":66.9,"file":"previews/pixabay-cosmic-signal-351588.mp3"},{"id":"pixabay-cosmic-slabshift-418844","legacy":null,"title":"Cosmic Slabshift","user":"Krnbeatz","page":"https://pixabay.com/sound-effects/cosmic-slabshift-418844/","src":"pixabay.com","origFile":"krnbeatz-cosmic-slabshift-418844.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.ui","tags":["alien","misc","scifi","space"],"note":"Downloaded from Pixabay by contributor. Creator: Krnbeatz. Sci-fi / exoplanetary atmospheric element.","duration":26.64,"file":"previews/pixabay-cosmic-slabshift-418844.mp3"},{"id":"pixabay-creakingnoise-35017","legacy":null,"title":"Creakingnoise","user":"Freesound Community","page":"https://pixabay.com/sound-effects/creakingnoise-35017/","src":"pixabay.com","origFile":"freesound_community-creakingnoise-35017.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.ui","tags":["foley"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":44.5,"file":"previews/pixabay-creakingnoise-35017.mp3"},{"id":"pixabay-creepy-ghost-screech-81907","legacy":null,"title":"Creepy Ghost Screech","user":"Freesound Community","page":"https://pixabay.com/sound-effects/creepy-ghost-screech-81907/","src":"pixabay.com","origFile":"freesound_community-062740_creepy-ghost-scream-81907.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["ancients-valley","creepy","horror","mutant","scream","screech"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":4.26,"file":"previews/pixabay-creepy-ghost-screech-81907.mp3"},{"id":"pixabay-crossbows_firing-97671","legacy":null,"title":"Crossbows Firing","user":"Freesound Community","page":"https://pixabay.com/sound-effects/crossbows_firing-97671/","src":"pixabay.com","origFile":"freesound_community-crossbows_firing-97671.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","impact","ranged","sfx","weapon"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":4.9,"file":"previews/pixabay-crossbows_firing-97671.mp3"},{"id":"pixabay-dark-tribal-drum-and-atmo-60361","legacy":null,"title":"Dark Tribal Drum And Atmo","user":"Freesound Community","page":"https://pixabay.com/sound-effects/dark-tribal-drum-and-atmo-60361/","src":"pixabay.com","origFile":"freesound_community-dark-tribal-drum-and-atmo-60361.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["combat","drums","music","percussion","tribal"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":43.32,"file":"previews/pixabay-dark-tribal-drum-and-atmo-60361.mp3"},{"id":"pixabay-death-whistle-noise-1-600666","legacy":null,"title":"Death Whistle Noise 1","user":"Alex Jauk","page":"https://pixabay.com/sound-effects/death-whistle-noise-1-600666/","src":"pixabay.com","origFile":"alex_jauk-death-whistle-noise-1-600666.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","impact","sfx","terror","weapon"],"note":"Downloaded from Pixabay by contributor. Creator: Alex Jauk.","duration":2.59,"file":"previews/pixabay-death-whistle-noise-1-600666.mp3"},{"id":"pixabay-death-whistle-noise-2-600665","legacy":null,"title":"Death Whistle Noise 2","user":"Alex Jauk","page":"https://pixabay.com/sound-effects/death-whistle-noise-2-600665/","src":"pixabay.com","origFile":"alex_jauk-death-whistle-noise-2-600665.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","impact","sfx","terror","weapon"],"note":"Downloaded from Pixabay by contributor. Creator: Alex Jauk.","duration":1.93,"file":"previews/pixabay-death-whistle-noise-2-600665.mp3"},{"id":"pixabay-death-whistle-noise-3-600664","legacy":null,"title":"Death Whistle Noise 3","user":"Alex Jauk","page":"https://pixabay.com/sound-effects/death-whistle-noise-3-600664/","src":"pixabay.com","origFile":"alex_jauk-death-whistle-noise-3-600664.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","impact","sfx","terror","weapon"],"note":"Downloaded from Pixabay by contributor. Creator: Alex Jauk.","duration":1.18,"file":"previews/pixabay-death-whistle-noise-3-600664.mp3"},{"id":"pixabay-deep-space-26725","legacy":null,"title":"Deep Space","user":"Freesound Community","page":"https://pixabay.com/sound-effects/deep-space-26725/","src":"pixabay.com","origFile":"freesound_community-deep-space-26725.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.ui","tags":["alien","misc","scifi","space"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community. Sci-fi / exoplanetary atmospheric element.","duration":8.71,"file":"previews/pixabay-deep-space-26725.mp3"},{"id":"pixabay-dejembe-beat-2-320923","legacy":null,"title":"Dejembe Beat 2","user":"Ethnicsoundscapes","page":"https://pixabay.com/sound-effects/dejembe-beat-2-320923/","src":"pixabay.com","origFile":"ethnicsoundscapes-dejembe-beat-2-320923.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["ambient","sfx","soundscape"],"note":"Downloaded from Pixabay by contributor. Creator: Ethnicsoundscapes.","duration":28.22,"file":"previews/pixabay-dejembe-beat-2-320923.mp3"},{"id":"pixabay-depressurized-and-pressurized-air-tank-st-90484","legacy":null,"title":"Depressurized And Pressurized Air Tank St","user":"Freesound Community","page":"https://pixabay.com/sound-effects/depressurized-and-pressurized-air-tank-st-90484/","src":"pixabay.com","origFile":"freesound_community-depressurized-and-pressurized-air-tank-st-90484.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.tool","tags":["industrial","machine","mechanical","pneumatic","tool"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":7.46,"file":"previews/pixabay-depressurized-and-pressurized-air-tank-st-90484.mp3"},{"id":"pixabay-distorted-extraterrestrial-mes-442714","legacy":null,"title":"Distorted Extraterrestrial Message","user":"Alex Jauk","page":"https://pixabay.com/sound-effects/distorted-extraterrestrial-message-442714/","src":"pixabay.com","origFile":"alex_jauk-distorted-extraterrestrial-message-442714.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.ui","tags":["misc"],"note":"Downloaded from Pixabay by contributor. Creator: Alex Jauk.","duration":4.86,"file":"previews/pixabay-distorted-extraterrestrial-mes-442714.mp3"},{"id":"pixabay-distorted-extraterrestrial-message-alien-442714","legacy":null,"title":"Distorted Extraterrestrial Message (Alien Transmission)","user":"Alex Jauk","page":"https://pixabay.com/sound-effects/distorted-extraterrestrial-message-alien-442714/","src":"pixabay.com","origFile":"alex_jauk-distorted-extraterrestrial-message-442714.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["alien","ancients-valley","extraterrestrial","message","radio","sci-fi","transmission","voice"],"note":"Downloaded from Pixabay by contributor. Creator: Alex Jauk.","duration":4.86,"file":"previews/pixabay-distorted-extraterrestrial-message-alien-442714.mp3"},{"id":"pixabay-driftwood-melodies-relaxing-ocean-sounds-515701","legacy":null,"title":"Driftwood Melodies Relaxing Ocean Sounds","user":"Meditativetiger","page":"https://pixabay.com/sound-effects/driftwood-melodies-relaxing-ocean-sounds-515701/","src":"pixabay.com","origFile":"meditativetiger-driftwood-melodies-relaxing-ocean-sounds-515701.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.bed","tags":["ambient","bed","coast","environment","nature","water"],"note":"Downloaded from Pixabay by contributor. Creator: Meditativetiger.","duration":32.03,"file":"previews/pixabay-driftwood-melodies-relaxing-ocean-sounds-515701.mp3"},{"id":"pixabay-drone-29-126669","legacy":null,"title":"Drone 29","user":"Bretbernhoft","page":"https://pixabay.com/sound-effects/drone-29-126669/","src":"pixabay.com","origFile":"bretbernhoft-drone-29-126669.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["ambient","drone","element","texture"],"note":"Downloaded from Pixabay by contributor. Creator: Bretbernhoft.","duration":120.07,"file":"previews/pixabay-drone-29-126669.mp3"},{"id":"pixabay-drone-52-222753","legacy":null,"title":"Drone 52","user":"Bretbernhoft","page":"https://pixabay.com/sound-effects/drone-52-222753/","src":"pixabay.com","origFile":"bretbernhoft-drone-52-222753.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["ambient","drone","element","texture"],"note":"Downloaded from Pixabay by contributor. Creator: Bretbernhoft.","duration":120.03,"file":"previews/pixabay-drone-52-222753.mp3"},{"id":"pixabay-dune-percussion-antigroove-tribal-desert-cinematic-rhyth","legacy":null,"title":"Dune Percussion Antigroove Tribal Desert Cinematic Rhythm","user":"Diogodasilvasimoes","page":"https://pixabay.com/sound-effects/dune-percussion-antigroove-tribal-desert-cinematic-rhythm-525794/","src":"pixabay.com","origFile":"diogodasilvasimoes-dune-percussion-antigroove-tribal-desert-cinematic-rhythm-525794.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["combat","drums","music","percussion","tribal"],"note":"Downloaded from Pixabay by contributor. Creator: Diogodasilvasimoes.","duration":8.45,"file":"previews/pixabay-dune-percussion-antigroove-tribal-desert-cinematic-rhyth.mp3"},{"id":"pixabay-eagle-scream-112940","legacy":null,"title":"Eagle Scream","user":"Iedurodrigues","page":"https://pixabay.com/sound-effects/eagle-scream-112940/","src":"pixabay.com","origFile":"iedurodrigues-eagle-scream-112940.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["creature","vocalization"],"note":"Downloaded from Pixabay by contributor. Creator: Iedurodrigues.","duration":1.78,"file":"previews/pixabay-eagle-scream-112940.mp3"},{"id":"pixabay-eerie-music-box-hits-38112","legacy":null,"title":"Eerie Music Box Hits","user":"Freesound Community","page":"https://pixabay.com/sound-effects/eerie-music-box-hits-38112/","src":"pixabay.com","origFile":"freesound_community-eerie-music-box-hits-38112.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["chime","melodic","solitary"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community. Solitary musical stinger.","duration":3.08,"file":"previews/pixabay-eerie-music-box-hits-38112.mp3"},{"id":"pixabay-el-violin-long-note-flanger-27946","legacy":null,"title":"El Violin Long Note Flanger","user":"Freesound Community","page":"https://pixabay.com/sound-effects/el-violin-long-note-flanger-27946/","src":"pixabay.com","origFile":"freesound_community-el-violin-long-note-flanger-27946.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["acoustic","ambient","instrument","music","strings"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":22.44,"file":"previews/pixabay-el-violin-long-note-flanger-27946.mp3"},{"id":"pixabay-epic-war-combat-scream-352707","legacy":null,"title":"Epic War Combat Scream","user":"Universfield","page":"https://pixabay.com/sound-effects/epic-war-combat-scream-352707/","src":"pixabay.com","origFile":"universfield-epic-war-combat-scream-352707.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","scream","vocal"],"note":"Downloaded from Pixabay by contributor. Creator: Universfield.","duration":2.18,"file":"previews/pixabay-epic-war-combat-scream-352707.mp3"},{"id":"pixabay-exoplanetary-alien-vibration-bed-290898","legacy":null,"title":"Exoplanetary Alien Vibration Bed","user":"Fnx Sound","page":"https://pixabay.com/sound-effects/exoplanetary-alien-vibration-bed-290898/","src":"pixabay.com","origFile":"fnx_sound-alien-exoplanetary-vibration-fnx-sound-2025-290898.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"raw","tags":["alien","ancients-valley","drone","exoplanetary","resonance","sub-bass","vibration"],"note":"Downloaded from Pixabay by contributor. Creator: Fnx Sound.","duration":25.42,"file":"previews/pixabay-exoplanetary-alien-vibration-bed-290898.mp3"},{"id":"pixabay-explosion-de-estrellas-9752","legacy":null,"title":"Explosion De Estrellas","user":"Vsanroses","page":"https://pixabay.com/sound-effects/explosion-de-estrellas-9752/","src":"pixabay.com","origFile":"vsanroses-explosion-de-estrellas-9752.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","explosion","impact"],"note":"Downloaded from Pixabay by contributor. Creator: Vsanroses. Dynamic combat impact / percussion.","duration":51.7,"file":"previews/pixabay-explosion-de-estrellas-9752.mp3"},{"id":"pixabay-explosions-sound-effect-337381","legacy":null,"title":"Explosions Sound Effect","user":"Ahmed Abdulaal","page":"https://pixabay.com/sound-effects/explosions-sound-effect-337381/","src":"pixabay.com","origFile":"ahmed_abdulaal-explosions-sound-effect-337381.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","explosion","impact"],"note":"Downloaded from Pixabay by contributor. Creator: Ahmed Abdulaal. Dynamic combat impact / percussion.","duration":22.07,"file":"previews/pixabay-explosions-sound-effect-337381.mp3"},{"id":"pixabay-extraterrestrial-souls-in-the-287354","legacy":null,"title":"Extraterrestrial Souls In The Void","user":"Fnx Sound","page":"https://pixabay.com/sound-effects/extraterrestrial-souls-in-the-void-287354/","src":"pixabay.com","origFile":"fnx_sound-extraterrestrial-souls-in-the-void-287354.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.ui","tags":["alien","misc","scifi","space"],"note":"Downloaded from Pixabay by contributor. Creator: Fnx Sound. Sci-fi / exoplanetary atmospheric element.","duration":11.02,"file":"previews/pixabay-extraterrestrial-souls-in-the-287354.mp3"},{"id":"pixabay-extraterrestrial-souls-in-the-void-bed-287354","legacy":null,"title":"Extraterrestrial Souls in the Void Bed","user":"Fnx Sound","page":"https://pixabay.com/sound-effects/extraterrestrial-souls-in-the-void-bed-287354/","src":"pixabay.com","origFile":"fnx_sound-extraterrestrial-souls-in-the-void-287354.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"raw","tags":["alien","ancients-valley","drone","extraterrestrial","mystic","void"],"note":"Downloaded from Pixabay by contributor. Creator: Fnx Sound.","duration":11.02,"file":"previews/pixabay-extraterrestrial-souls-in-the-void-bed-287354.mp3"},{"id":"pixabay-feedback_noise_echoboy_001-75035","legacy":null,"title":"Feedback Noise Echoboy 001","user":"Freesound Community","page":"https://pixabay.com/sound-effects/feedback_noise_echoboy_001-75035/","src":"pixabay.com","origFile":"freesound_community-feedback_noise_echoboy_001-75035.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["ambient","element","texture"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":53.54,"file":"previews/pixabay-feedback_noise_echoboy_001-75035.mp3"},{"id":"pixabay-fluorescent-forest-ambient-536763","legacy":null,"title":"Fluorescent Forest Ambient","user":"Soundreality","page":"https://pixabay.com/sound-effects/fluorescent-forest-ambient-536763/","src":"pixabay.com","origFile":"soundreality-fluorescent-forest-ambient-536763.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.bed","tags":["ambient","atmosphere","drone"],"note":"Downloaded from Pixabay by contributor. Creator: Soundreality.","duration":63.86,"file":"previews/pixabay-fluorescent-forest-ambient-536763.mp3"},{"id":"pixabay-forcefield-ambience-67572","legacy":null,"title":"Forcefield Ambience","user":"Freesound Community","page":"https://pixabay.com/sound-effects/forcefield-ambience-67572/","src":"pixabay.com","origFile":"freesound_community-forcefield-ambience-67572.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["ambient","element","texture"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":58.39,"file":"previews/pixabay-forcefield-ambience-67572.mp3"},{"id":"pixabay-forest-love-piano-fantasy-63521","legacy":null,"title":"Forest Love Piano Fantasy","user":"Freesound Community","page":"https://pixabay.com/sound-effects/forest-love-piano-fantasy-63521/","src":"pixabay.com","origFile":"freesound_community-forest-love-piano-fantasy-63521.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["acoustic","ambient","instrument","music"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":34.87,"file":"previews/pixabay-forest-love-piano-fantasy-63521.mp3"},{"id":"pixabay-frog-croaking-type-3-293318","legacy":null,"title":"Frog Croaking Type 3","user":"Ribhavagrawal","page":"https://pixabay.com/sound-effects/frog-croaking-type-3-293318/","src":"pixabay.com","origFile":"ribhavagrawal-frog-croaking-type-3-293318.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["creature","vocalization"],"note":"Downloaded from Pixabay by contributor. Creator: Ribhavagrawal.","duration":8.15,"file":"previews/pixabay-frog-croaking-type-3-293318.mp3"},{"id":"pixabay-frog-croaking-type-4-293321","legacy":null,"title":"Frog Croaking Type 4","user":"Ribhavagrawal","page":"https://pixabay.com/sound-effects/frog-croaking-type-4-293321/","src":"pixabay.com","origFile":"ribhavagrawal-frog-croaking-type-4-293321.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["creature","vocalization"],"note":"Downloaded from Pixabay by contributor. Creator: Ribhavagrawal.","duration":8.15,"file":"previews/pixabay-frog-croaking-type-4-293321.mp3"},{"id":"pixabay-frog-croaks-22312","legacy":null,"title":"Frog Croaks","user":"Freesound Community","page":"https://pixabay.com/sound-effects/frog-croaks-22312/","src":"pixabay.com","origFile":"freesound_community-frog-croaks-22312.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["creature","vocalization"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":39.32,"file":"previews/pixabay-frog-croaks-22312.mp3"},{"id":"pixabay-fruit_bats3-78156","legacy":null,"title":"Fruit Bats3","user":"Freesound Community","page":"https://pixabay.com/sound-effects/fruit_bats3-78156/","src":"pixabay.com","origFile":"freesound_community-fruit_bats3-78156.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["alien","bat","creature","fauna","voice"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":38.14,"file":"previews/pixabay-fruit_bats3-78156.mp3"},{"id":"pixabay-futuristic-alien-oscillation-287324","legacy":null,"title":"Futuristic Alien Oscillation","user":"Fnx Sound","page":"https://pixabay.com/sound-effects/futuristic-alien-oscillation-287324/","src":"pixabay.com","origFile":"fnx_sound-futuristic-alien-oscillation-287324.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.ui","tags":["alien","misc","scifi","space"],"note":"Downloaded from Pixabay by contributor. Creator: Fnx Sound. Sci-fi / exoplanetary atmospheric element.","duration":10.54,"file":"previews/pixabay-futuristic-alien-oscillation-287324.mp3"},{"id":"pixabay-futuristic-alien-resonance-287308","legacy":null,"title":"Futuristic Alien Resonance","user":"Fnx Sound","page":"https://pixabay.com/sound-effects/futuristic-alien-resonance-287308/","src":"pixabay.com","origFile":"fnx_sound-futuristic-alien-resonance-287308.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["alien","element","resonance","scifi","space"],"note":"Downloaded from Pixabay by contributor. Creator: Fnx Sound. Sci-fi / exoplanetary atmospheric element.","duration":10.42,"file":"previews/pixabay-futuristic-alien-resonance-287308.mp3"},{"id":"pixabay-harp-melody-g-arabian-400519","legacy":null,"title":"Harp Melody G Arabian","user":"Adinkra Audio","page":"https://pixabay.com/sound-effects/harp-melody-g-arabian-400519/","src":"pixabay.com","origFile":"adinkra_audio-harp-melody-g-arabian-400519.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["acoustic","ambient","instrument","music","plucked"],"note":"Downloaded from Pixabay by contributor. Creator: Adinkra Audio.","duration":21.92,"file":"previews/pixabay-harp-melody-g-arabian-400519.mp3"},{"id":"pixabay-heartbeat-drum-sound-83410","legacy":null,"title":"Heartbeat Drum Sound","user":"Freesound Community","page":"https://pixabay.com/sound-effects/heartbeat-drum-sound-83410/","src":"pixabay.com","origFile":"freesound_community-heartbeat-drum-sound-83410.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["combat","drums","music","percussion","tribal"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":5.9,"file":"previews/pixabay-heartbeat-drum-sound-83410.mp3"},{"id":"pixabay-heatpress-squeaking-and-creaking-76663","legacy":null,"title":"Heatpress Squeaking And Creaking","user":"Freesound Community","page":"https://pixabay.com/sound-effects/heatpress-squeaking-and-creaking-76663/","src":"pixabay.com","origFile":"freesound_community-heatpress-squeaking-and-creaking-76663.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.tool","tags":["industrial","machine","mechanical","tool"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":37.94,"file":"previews/pixabay-heatpress-squeaking-and-creaking-76663.mp3"},{"id":"pixabay-heavy-tribal-beat-76580","legacy":null,"title":"Heavy Tribal Beat","user":"Freesound Community","page":"https://pixabay.com/sound-effects/heavy-tribal-beat-76580/","src":"pixabay.com","origFile":"freesound_community-heavy-tribal-beat-76580.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["combat","drums","music","percussion","tribal"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":5.45,"file":"previews/pixabay-heavy-tribal-beat-76580.mp3"},{"id":"pixabay-hitech-logo-intro-329551","legacy":null,"title":"Hitech Logo Intro","user":"43084433","page":"https://pixabay.com/sound-effects/hitech-logo-intro-329551/","src":"pixabay.com","origFile":"43084433-hitech-logo-intro-329551.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.ui","tags":["alien","misc","scifi","space"],"note":"Downloaded from Pixabay by contributor. Creator: 43084433. Sci-fi / exoplanetary atmospheric element.","duration":10.32,"file":"previews/pixabay-hitech-logo-intro-329551.mp3"},{"id":"pixabay-horizon-dreams-deep-blue-and-song-relaxing-ocean-sounds","legacy":null,"title":"Horizon Dreams Deep Blue And Song Relaxing Ocean Sounds","user":"Meditativetiger","page":"https://pixabay.com/sound-effects/horizon-dreams-deep-blue-and-song-relaxing-ocean-sounds-515704/","src":"pixabay.com","origFile":"meditativetiger-horizon-dreams-deep-blue-and-song-relaxing-ocean-sounds-515704.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.bed","tags":["ambient","bed","coast","environment","nature","water"],"note":"Downloaded from Pixabay by contributor. Creator: Meditativetiger.","duration":32.03,"file":"previews/pixabay-horizon-dreams-deep-blue-and-song-relaxing-ocean-sounds.mp3"},{"id":"pixabay-horror-birds-40493","legacy":null,"title":"Horror Birds","user":"Freesound Community","page":"https://pixabay.com/sound-effects/horror-birds-40493/","src":"pixabay.com","origFile":"freesound_community-horror-birds-40493.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["alien","bird","creature","fauna","voice"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":13.13,"file":"previews/pixabay-horror-birds-40493.mp3"},{"id":"pixabay-hum-13-50706","legacy":null,"title":"Hum 13","user":"Freesound Community","page":"https://pixabay.com/sound-effects/hum-13-50706/","src":"pixabay.com","origFile":"freesound_community-hum-13-50706.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["ambient","drone","element","texture"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":11.28,"file":"previews/pixabay-hum-13-50706.mp3"},{"id":"pixabay-impact-sound-effect-335395","legacy":null,"title":"Impact Sound Effect","user":"Recordx Media","page":"https://pixabay.com/sound-effects/impact-sound-effect-335395/","src":"pixabay.com","origFile":"recordx_media-impact-sound-effect-335395.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.ui","tags":["misc"],"note":"Downloaded from Pixabay by contributor. Creator: Recordx Media.","duration":1.37,"file":"previews/pixabay-impact-sound-effect-335395.mp3"},{"id":"pixabay-industrial-hum-486946","legacy":null,"title":"Industrial Hum","user":"Faespencer","page":"https://pixabay.com/sound-effects/industrial-hum-486946/","src":"pixabay.com","origFile":"faespencer-industrial-hum-486946.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["ambient","drone","element","texture"],"note":"Downloaded from Pixabay by contributor. Creator: Faespencer.","duration":10.06,"file":"previews/pixabay-industrial-hum-486946.mp3"},{"id":"pixabay-intergalactic-alien-vibration-287326","legacy":null,"title":"Intergalactic Alien Vibration","user":"Fnx Sound","page":"https://pixabay.com/sound-effects/intergalactic-alien-vibration-287326/","src":"pixabay.com","origFile":"fnx_sound-intergalactic-alien-vibration-287326.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["alien","element","resonance","scifi","space"],"note":"Downloaded from Pixabay by contributor. Creator: Fnx Sound. Sci-fi / exoplanetary atmospheric element.","duration":10.54,"file":"previews/pixabay-intergalactic-alien-vibration-287326.mp3"},{"id":"pixabay-jungle-and-forest-ambient-atmo-433243","legacy":null,"title":"Jungle And Forest Ambient Atmospheric Effect","user":"Vishiv","page":"https://pixabay.com/sound-effects/jungle-and-forest-ambient-atmospheric-effect-433243/","src":"pixabay.com","origFile":"vishiv-jungle-and-forest-ambient-atmospheric-effect-433243.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["ambient","rainforest","weather"],"note":"Downloaded from Pixabay by contributor. Creator: Vishiv.","duration":14.83,"file":"previews/pixabay-jungle-and-forest-ambient-atmo-433243.mp3"},{"id":"pixabay-jungle-crickets-noise-408791","legacy":null,"title":"Jungle Crickets Noise","user":"Soundreality","page":"https://pixabay.com/sound-effects/jungle-crickets-noise-408791/","src":"pixabay.com","origFile":"soundreality-jungle-crickets-noise-408791.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["ambient","element","insects","texture"],"note":"Downloaded from Pixabay by contributor. Creator: Soundreality.","duration":41.18,"file":"previews/pixabay-jungle-crickets-noise-408791.mp3"},{"id":"pixabay-jungle-forest-ambient-atmosphere-433243","legacy":null,"title":"Jungle & Forest Ambient Atmosphere","user":"Vishiv","page":"https://pixabay.com/sound-effects/jungle-forest-ambient-atmosphere-433243/","src":"pixabay.com","origFile":"vishiv-jungle-and-forest-ambient-atmospheric-effect-433243.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.bed","tags":["ambient","atmosphere","forest","hyperjungle","jungle","nature"],"note":"Downloaded from Pixabay by contributor. Creator: Vishiv.","duration":14.83,"file":"previews/pixabay-jungle-forest-ambient-atmosphere-433243.mp3"},{"id":"pixabay-kalimba-atmosphere-32457","legacy":null,"title":"Kalimba Atmosphere","user":"Freesound Community","page":"https://pixabay.com/sound-effects/kalimba-atmosphere-32457/","src":"pixabay.com","origFile":"freesound_community-kalimba-atmosphere-32457.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["acoustic","ambient","instrument","music"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":52.58,"file":"previews/pixabay-kalimba-atmosphere-32457.mp3"},{"id":"pixabay-light-metal-crash-6765","legacy":null,"title":"Light Metal Crash","user":"Freesound Community","page":"https://pixabay.com/sound-effects/light-metal-crash-6765/","src":"pixabay.com","origFile":"freesound_community-light-metal-crash-6765.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["foley","impact","metal"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":3.58,"file":"previews/pixabay-light-metal-crash-6765.mp3"},{"id":"pixabay-looping-horror-groaning-64518","legacy":null,"title":"Looping Horror Groaning","user":"Freesound Community","page":"https://pixabay.com/sound-effects/looping-horror-groaning-64518/","src":"pixabay.com","origFile":"freesound_community-looping-horror-groaning-64518.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","scream","vocal"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":7.26,"file":"previews/pixabay-looping-horror-groaning-64518.mp3"},{"id":"pixabay-losing-horn-313723","legacy":null,"title":"Losing Horn","user":"U L5Xum8Z250","page":"https://pixabay.com/sound-effects/losing-horn-313723/","src":"pixabay.com","origFile":"u_l5xum8z250-losing-horn-313723.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["ambient","sfx","soundscape"],"note":"Downloaded from Pixabay by contributor. Creator: U L5Xum8Z250.","duration":6.05,"file":"previews/pixabay-losing-horn-313723.mp3"},{"id":"pixabay-loud-space-launch-351055","legacy":null,"title":"Loud Space Launch","user":"Idoberg","page":"https://pixabay.com/sound-effects/loud-space-launch-351055/","src":"pixabay.com","origFile":"idoberg-loud-space-launch-351055.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["acoustic","ambient","instrument","music","plucked"],"note":"Downloaded from Pixabay by contributor. Creator: Idoberg.","duration":6.43,"file":"previews/pixabay-loud-space-launch-351055.mp3"},{"id":"pixabay-low-cinematic-squelch-bass-20089","legacy":null,"title":"Low Cinematic Squelch Bass","user":"Freesound Community","page":"https://pixabay.com/sound-effects/low-cinematic-squelch-bass-20089/","src":"pixabay.com","origFile":"freesound_community-low-cinematic-squelch-bass-20089.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","impact","sfx","weapon"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":71.09,"file":"previews/pixabay-low-cinematic-squelch-bass-20089.mp3"},{"id":"pixabay-low-horn-185556","legacy":null,"title":"Low Horn","user":"Trading Nation","page":"https://pixabay.com/sound-effects/low-horn-185556/","src":"pixabay.com","origFile":"trading_nation-low-horn-185556.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["ambient","sfx","soundscape"],"note":"Downloaded from Pixabay by contributor. Creator: Trading Nation.","duration":10.73,"file":"previews/pixabay-low-horn-185556.mp3"},{"id":"pixabay-low-trombone-blips-67528","legacy":null,"title":"Low Trombone Blips","user":"Freesound Community","page":"https://pixabay.com/sound-effects/low-trombone-blips-67528/","src":"pixabay.com","origFile":"freesound_community-low-trombone-blips-67528.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["ambient","sfx","soundscape"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":16.32,"file":"previews/pixabay-low-trombone-blips-67528.mp3"},{"id":"pixabay-machine-working-sound-244256","legacy":null,"title":"Machine Working Sound","user":"Hasin2004","page":"https://pixabay.com/sound-effects/machine-working-sound-244256/","src":"pixabay.com","origFile":"hasin2004-machine-working-sound-244256.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.tool","tags":["industrial","machine","mechanical","tool"],"note":"Downloaded from Pixabay by contributor. Creator: Hasin2004.","duration":20.47,"file":"previews/pixabay-machine-working-sound-244256.mp3"},{"id":"pixabay-male-horror-scream-08-352438","legacy":null,"title":"Male Horror Scream 08","user":"Universfield","page":"https://pixabay.com/sound-effects/male-horror-scream-08-352438/","src":"pixabay.com","origFile":"universfield-male-horror-scream-08-352438.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","scream","vocal"],"note":"Downloaded from Pixabay by contributor. Creator: Universfield.","duration":5.09,"file":"previews/pixabay-male-horror-scream-08-352438.mp3"},{"id":"pixabay-man-pain-scream-02-567205","legacy":null,"title":"Man Pain Scream 02","user":"Universfield","page":"https://pixabay.com/sound-effects/man-pain-scream-02-567205/","src":"pixabay.com","origFile":"universfield-man-pain-scream-02-567205.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","scream","vocal"],"note":"Downloaded from Pixabay by contributor. Creator: Universfield.","duration":2.09,"file":"previews/pixabay-man-pain-scream-02-567205.mp3"},{"id":"pixabay-many-frog-352769","legacy":null,"title":"Many Frog","user":"Stu9","page":"https://pixabay.com/sound-effects/many-frog-352769/","src":"pixabay.com","origFile":"stu9-many-frog-352769.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["creature","vocalization"],"note":"Downloaded from Pixabay by contributor. Creator: Stu9.","duration":3.84,"file":"previews/pixabay-many-frog-352769.mp3"},{"id":"pixabay-metal-container-rumble-325675","legacy":null,"title":"Metal Container Rumble","user":"Audiopapkin","page":"https://pixabay.com/sound-effects/metal-container-rumble-325675/","src":"pixabay.com","origFile":"audiopapkin-metal-container-rumble-325675.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.tool","tags":["foley","impact","metal"],"note":"Downloaded from Pixabay by contributor. Creator: Audiopapkin.","duration":21.97,"file":"previews/pixabay-metal-container-rumble-325675.mp3"},{"id":"pixabay-metal-crack-606770","legacy":null,"title":"Metal Crack","user":"Tutmozis","page":"https://pixabay.com/sound-effects/metal-crack-606770/","src":"pixabay.com","origFile":"tutmozis-metal-crack-606770.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.tool","tags":["foley","impact","metal"],"note":"Downloaded from Pixabay by contributor. Creator: Tutmozis.","duration":1.07,"file":"previews/pixabay-metal-crack-606770.mp3"},{"id":"pixabay-metal-rattling-415814","legacy":null,"title":"Metal Rattling","user":"Photos","page":"https://pixabay.com/sound-effects/metal-rattling-415814/","src":"pixabay.com","origFile":"photos-metal-rattling-415814.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.tool","tags":["foley","impact","metal"],"note":"Downloaded from Pixabay by contributor. Creator: Photos.","duration":9.05,"file":"previews/pixabay-metal-rattling-415814.mp3"},{"id":"pixabay-metal-scraping-metal-108325","legacy":null,"title":"Metal Scraping Metal","user":"Freesound Community","page":"https://pixabay.com/sound-effects/metal-scraping-metal-108325/","src":"pixabay.com","origFile":"freesound_community-metal-scraping-metal-108325.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.tool","tags":["foley","impact","metal"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":7.16,"file":"previews/pixabay-metal-scraping-metal-108325.mp3"},{"id":"pixabay-metal-whoosh-hit-10-202176","legacy":null,"title":"Metal Whoosh Hit 10","user":"Floraphonic","page":"https://pixabay.com/sound-effects/metal-whoosh-hit-10-202176/","src":"pixabay.com","origFile":"floraphonic-metal-whoosh-hit-10-202176.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","impact","sfx","swing","weapon"],"note":"Downloaded from Pixabay by contributor. Creator: Floraphonic.","duration":0.6,"file":"previews/pixabay-metal-whoosh-hit-10-202176.mp3"},{"id":"pixabay-metal-whoosh-hit-4-201906","legacy":null,"title":"Metal Whoosh Hit 4","user":"Floraphonic","page":"https://pixabay.com/sound-effects/metal-whoosh-hit-4-201906/","src":"pixabay.com","origFile":"floraphonic-metal-whoosh-hit-4-201906.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","impact","sfx","swing","weapon"],"note":"Downloaded from Pixabay by contributor. Creator: Floraphonic.","duration":1.25,"file":"previews/pixabay-metal-whoosh-hit-4-201906.mp3"},{"id":"pixabay-mini-crossbow-foley-102860","legacy":null,"title":"Mini Crossbow Foley","user":"Freesound Community","page":"https://pixabay.com/sound-effects/mini-crossbow-foley-102860/","src":"pixabay.com","origFile":"freesound_community-mini-crossbow-foley-102860.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","impact","ranged","sfx","weapon"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":12.7,"file":"previews/pixabay-mini-crossbow-foley-102860.mp3"},{"id":"pixabay-monster-howl-277521","legacy":null,"title":"Monster Howl","user":"Chiiri","page":"https://pixabay.com/sound-effects/monster-howl-277521/","src":"pixabay.com","origFile":"chiiri-monster-howl-277521.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["creature","vocalization"],"note":"Downloaded from Pixabay by contributor. Creator: Chiiri.","duration":10.71,"file":"previews/pixabay-monster-howl-277521.mp3"},{"id":"pixabay-morphed-metal-cinematic-arcology-dischar-124763","legacy":null,"title":"Morphed Metal Cinematic Arcology Discharge","user":"Submority","page":"https://pixabay.com/sound-effects/morphed-metal-cinematic-arcology-dischar-124763/","src":"pixabay.com","origFile":"submority-morphed-metal-discharged-cinematic-trailer-sound-effects-124763.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"raw","tags":["ancients-valley","arcology","discharge","impact","metal","relic"],"note":"Downloaded from Pixabay by contributor. Creator: Submority.","duration":13.08,"file":"previews/pixabay-morphed-metal-cinematic-arcology-dischar-124763.mp3"},{"id":"pixabay-morphed-metal-discharged-cinem-124763","legacy":null,"title":"Morphed Metal Discharged Cinematic Trailer Sound Effects","user":"Submority","page":"https://pixabay.com/sound-effects/morphed-metal-discharged-cinematic-trailer-sound-effects-124763/","src":"pixabay.com","origFile":"submority-morphed-metal-discharged-cinematic-trailer-sound-effects-124763.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.tool","tags":["foley","impact","metal"],"note":"Downloaded from Pixabay by contributor. Creator: Submority.","duration":13.08,"file":"previews/pixabay-morphed-metal-discharged-cinem-124763.mp3"},{"id":"pixabay-mournful-violin1-77966","legacy":null,"title":"Mournful Violin1","user":"Freesound Community","page":"https://pixabay.com/sound-effects/mournful-violin1-77966/","src":"pixabay.com","origFile":"freesound_community-mournful-violin1-77966.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["acoustic","ambient","instrument","music","strings"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":37.01,"file":"previews/pixabay-mournful-violin1-77966.mp3"},{"id":"pixabay-mournful-violin2-77967","legacy":null,"title":"Mournful Violin2","user":"Freesound Community","page":"https://pixabay.com/sound-effects/mournful-violin2-77967/","src":"pixabay.com","origFile":"freesound_community-mournful-violin2-77967.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["acoustic","ambient","instrument","music","strings"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":45.12,"file":"previews/pixabay-mournful-violin2-77967.mp3"},{"id":"pixabay-mystery-449303","legacy":null,"title":"Mystery","user":"Svenullmann22","page":"https://pixabay.com/sound-effects/mystery-449303/","src":"pixabay.com","origFile":"svenullmann22-mystery-449303.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.ui","tags":["misc"],"note":"Downloaded from Pixabay by contributor. Creator: Svenullmann22.","duration":32.6,"file":"previews/pixabay-mystery-449303.mp3"},{"id":"pixabay-mystical-355968","legacy":null,"title":"Mystical","user":"Koiroylers","page":"https://pixabay.com/sound-effects/mystical-355968/","src":"pixabay.com","origFile":"koiroylers-mystical-355968.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["chime","melodic","solitary"],"note":"Downloaded from Pixabay by contributor. Creator: Koiroylers. Solitary musical stinger.","duration":3.08,"file":"previews/pixabay-mystical-355968.mp3"},{"id":"pixabay-native-flute-transition-5-209643","legacy":null,"title":"Native Flute Transition 5","user":"Floraphonic","page":"https://pixabay.com/sound-effects/native-flute-transition-5-209643/","src":"pixabay.com","origFile":"floraphonic-native-flute-transition-5-209643.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["acoustic","ambient","flute","instrument","music"],"note":"Downloaded from Pixabay by contributor. Creator: Floraphonic.","duration":9.53,"file":"previews/pixabay-native-flute-transition-5-209643.mp3"},{"id":"pixabay-native-flute-transition-6-209642","legacy":null,"title":"Native Flute Transition 6","user":"Floraphonic","page":"https://pixabay.com/sound-effects/native-flute-transition-6-209642/","src":"pixabay.com","origFile":"floraphonic-native-flute-transition-6-209642.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["acoustic","ambient","flute","instrument","music"],"note":"Downloaded from Pixabay by contributor. Creator: Floraphonic.","duration":9.53,"file":"previews/pixabay-native-flute-transition-6-209642.mp3"},{"id":"pixabay-old-machine-184439","legacy":null,"title":"Old Machine","user":"Alban Gogh","page":"https://pixabay.com/sound-effects/old-machine-184439/","src":"pixabay.com","origFile":"alban_gogh-old-machine-184439.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.tool","tags":["industrial","machine","mechanical","tool"],"note":"Downloaded from Pixabay by contributor. Creator: Alban Gogh.","duration":60.12,"file":"previews/pixabay-old-machine-184439.mp3"},{"id":"pixabay-old-ninja-grunt-72661","legacy":null,"title":"Old Ninja Grunt","user":"Freesound Community","page":"https://pixabay.com/sound-effects/old-ninja-grunt-72661/","src":"pixabay.com","origFile":"freesound_community-old-ninja-grunt-72661.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.ui","tags":["foley"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":9.94,"file":"previews/pixabay-old-ninja-grunt-72661.mp3"},{"id":"pixabay-oud-c-arabian-400521","legacy":null,"title":"Oud C Arabian","user":"Adinkra Audio","page":"https://pixabay.com/sound-effects/oud-c-arabian-400521/","src":"pixabay.com","origFile":"adinkra_audio-oud-c-arabian-400521.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["acoustic","ambient","instrument","music","plucked"],"note":"Downloaded from Pixabay by contributor. Creator: Adinkra Audio.","duration":21.92,"file":"previews/pixabay-oud-c-arabian-400521.mp3"},{"id":"pixabay-pan-pipe_d2-93859","legacy":null,"title":"Pan Pipe D2","user":"Freesound Community","page":"https://pixabay.com/sound-effects/pan-pipe_d2-93859/","src":"pixabay.com","origFile":"freesound_community-pan-pipe_d2-93859.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["acoustic","ambient","flute","instrument","music"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":10.49,"file":"previews/pixabay-pan-pipe_d2-93859.mp3"},{"id":"pixabay-pan-pipes-105-44926","legacy":null,"title":"Pan Pipes 105","user":"Freesound Community","page":"https://pixabay.com/sound-effects/pan-pipes-105-44926/","src":"pixabay.com","origFile":"freesound_community-pan-pipes-105-44926.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["acoustic","ambient","flute","instrument","music"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":2.47,"file":"previews/pixabay-pan-pipes-105-44926.mp3"},{"id":"pixabay-panflute_j008b-77898","legacy":null,"title":"Panflute J008B","user":"Freesound Community","page":"https://pixabay.com/sound-effects/panflute_j008b-77898/","src":"pixabay.com","origFile":"freesound_community-panflute_j008b-77898.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["acoustic","ambient","flute","instrument","music"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":30.77,"file":"previews/pixabay-panflute_j008b-77898.mp3"},{"id":"pixabay-parrots-26716","legacy":null,"title":"Parrots","user":"Freesound Community","page":"https://pixabay.com/sound-effects/parrots-26716/","src":"pixabay.com","origFile":"freesound_community-parrots-26716.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.ui","tags":["foley"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":19.6,"file":"previews/pixabay-parrots-26716.mp3"},{"id":"pixabay-peaceful-24736","legacy":null,"title":"Peaceful","user":"Freesound Community","page":"https://pixabay.com/sound-effects/peaceful-24736/","src":"pixabay.com","origFile":"freesound_community-peaceful-24736.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["chime","melodic","solitary"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community. Solitary musical stinger.","duration":71.12,"file":"previews/pixabay-peaceful-24736.mp3"},{"id":"pixabay-performing-secret-magic-ritual-sfx-458635","legacy":null,"title":"Performing Secret Magic Ritual SFX","user":"Kuzu420","page":"https://pixabay.com/sound-effects/performing-secret-magic-ritual-sfx-458635/","src":"pixabay.com","origFile":"kuzu420-performing-secret-magic-ritual-sfx-458635.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["ambient","sfx","soundscape"],"note":"Downloaded from Pixabay by contributor. Creator: Kuzu420.","duration":18.68,"file":"previews/pixabay-performing-secret-magic-ritual-sfx-458635.mp3"},{"id":"pixabay-philippines-gong-sounds-01-552321","legacy":null,"title":"Philippines Gong Sounds 01","user":"Armotonic","page":"https://pixabay.com/sound-effects/philippines-gong-sounds-01-552321/","src":"pixabay.com","origFile":"armotonic-philippines-gong-sounds-01-552321.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["ambient","bell","element","texture"],"note":"Downloaded from Pixabay by contributor. Creator: Armotonic.","duration":11.1,"file":"previews/pixabay-philippines-gong-sounds-01-552321.mp3"},{"id":"pixabay-pneumatic-nail-gun-single-shots-and-rapid-fire-504091","legacy":null,"title":"Pneumatic Nail Gun Single Shots And Rapid Fire","user":"Soundeffectsparty","page":"https://pixabay.com/sound-effects/pneumatic-nail-gun-single-shots-and-rapid-fire-504091/","src":"pixabay.com","origFile":"soundeffectsparty-pneumatic-nail-gun-single-shots-and-rapid-fire-504091.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","impact","sfx","weapon"],"note":"Downloaded from Pixabay by contributor. Creator: Soundeffectsparty.","duration":7.06,"file":"previews/pixabay-pneumatic-nail-gun-single-shots-and-rapid-fire-504091.mp3"},{"id":"pixabay-production-elements-impactor-e-188986","legacy":null,"title":"Production Elements Impactor E","user":"Primalhousemusic","page":"https://pixabay.com/sound-effects/production-elements-impactor-e-188986/","src":"pixabay.com","origFile":"primalhousemusic-production-elements-impactor-e-188986.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.ui","tags":["misc"],"note":"Downloaded from Pixabay by contributor. Creator: Primalhousemusic.","duration":8.59,"file":"previews/pixabay-production-elements-impactor-e-188986.mp3"},{"id":"pixabay-quot-rainforest-quot-sound-eff-456937","legacy":null,"title":"Quot Rainforest Quot Sound Effect","user":"Alban Gogh","page":"https://pixabay.com/sound-effects/quot-rainforest-quot-sound-effect-456937/","src":"pixabay.com","origFile":"alban_gogh-quot-rainforest-quot-sound-effect-456937.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["ambient","rainforest","weather"],"note":"Downloaded from Pixabay by contributor. Creator: Alban Gogh.","duration":18.24,"file":"previews/pixabay-quot-rainforest-quot-sound-eff-456937.mp3"},{"id":"pixabay-radio-noise-clicks-77721","legacy":null,"title":"Radio Noise Clicks","user":"Freesound Community","page":"https://pixabay.com/sound-effects/radio_noise_clicks-77721/","src":"pixabay.com","origFile":"freesound_community-radio_noise_clicks-77721.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.ui","tags":["misc"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":28.34,"file":"previews/pixabay-radio-noise-clicks-77721.mp3"},{"id":"pixabay-radio-noise-clicks-geiger-counter-static-77721","legacy":null,"title":"Radio Noise Clicks (Geiger Counter Static)","user":"Freesound Community","page":"https://pixabay.com/sound-effects/radio-noise-clicks-geiger-counter-static-77721/","src":"pixabay.com","origFile":"freesound_community-radio_noise_clicks-77721.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["ancients-valley","clicks","counter","geiger","hazard","noise","radiation","radio","static"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":28.31,"file":"previews/pixabay-radio-noise-clicks-geiger-counter-static-77721.mp3"},{"id":"pixabay-rainforest-33441","legacy":null,"title":"Rainforest","user":"Freesound Community","page":"https://pixabay.com/sound-effects/rainforest-33441/","src":"pixabay.com","origFile":"freesound_community-rainforest-33441.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.bed","tags":["ambient","rainforest","weather"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":30.1,"file":"previews/pixabay-rainforest-33441.mp3"},{"id":"pixabay-rainforest-canopy-atmosphere-456937","legacy":null,"title":"Rainforest Canopy Atmosphere","user":"Alban Gogh","page":"https://pixabay.com/sound-effects/rainforest-canopy-atmosphere-456937/","src":"pixabay.com","origFile":"alban_gogh-quot-rainforest-quot-sound-effect-456937.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.bed","tags":["atmosphere","birds","canopy","hyperjungle","nature","rainforest"],"note":"Downloaded from Pixabay by contributor. Creator: Alban Gogh.","duration":18.24,"file":"previews/pixabay-rainforest-canopy-atmosphere-456937.mp3"},{"id":"pixabay-rainforest-flutes-159983","legacy":null,"title":"Rainforest Flutes","user":"Mavopix","page":"https://pixabay.com/sound-effects/rainforest-flutes-159983/","src":"pixabay.com","origFile":"mavopix-rainforest-flutes-159983.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.bed","tags":["ambient","rainforest","weather"],"note":"Downloaded from Pixabay by contributor. Creator: Mavopix.","duration":31.06,"file":"previews/pixabay-rainforest-flutes-159983.mp3"},{"id":"pixabay-rainforest-monsoon-loopable-591742","legacy":null,"title":"Rainforest Monsoon Loopable","user":"Iainbruce","page":"https://pixabay.com/sound-effects/rainforest-monsoon-loopable-591742/","src":"pixabay.com","origFile":"iainbruce-rainforest-monsoon-loopable-591742.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.bed","tags":["ambient","rainforest","weather"],"note":"Downloaded from Pixabay by contributor. Creator: Iainbruce.","duration":118.73,"file":"previews/pixabay-rainforest-monsoon-loopable-591742.mp3"},{"id":"pixabay-retro-space-sounds-7-176210","legacy":null,"title":"Retro Space Sounds 7","user":"Diff Style","page":"https://pixabay.com/sound-effects/retro-space-sounds-7-176210/","src":"pixabay.com","origFile":"diff_style-retro-space-sounds-7-176210.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.ui","tags":["alien","misc","scifi","space"],"note":"Downloaded from Pixabay by contributor. Creator: Diff Style. Sci-fi / exoplanetary atmospheric element.","duration":8.67,"file":"previews/pixabay-retro-space-sounds-7-176210.mp3"},{"id":"pixabay-rhythmic-tribal-groove-by-alien-i-trust-125_bpm-275682","legacy":null,"title":"Rhythmic Tribal Groove By Alien I Trust 125 BPM","user":"Alien I Trust","page":"https://pixabay.com/sound-effects/rhythmic-tribal-groove-by-alien-i-trust-125_bpm-275682/","src":"pixabay.com","origFile":"alien_i_trust-rhythmic-tribal-groove-by-alien-i-trust-125_bpm-275682.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["combat","drums","music","percussion","tribal"],"note":"Downloaded from Pixabay by contributor. Creator: Alien I Trust.","duration":15.39,"file":"previews/pixabay-rhythmic-tribal-groove-by-alien-i-trust-125_bpm-275682.mp3"},{"id":"pixabay-rising-drone-noise-94374","legacy":null,"title":"Rising Drone Noise","user":"Freesound Community","page":"https://pixabay.com/sound-effects/rising-drone-noise-94374/","src":"pixabay.com","origFile":"freesound_community-rising-drone-noise-94374.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["ambient","atmosphere","drone"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":2.71,"file":"previews/pixabay-rising-drone-noise-94374.mp3"},{"id":"pixabay-robo-alien-menace_cybernetic-alien-creature_fnx-sound-28","legacy":null,"title":"Robo Alien Menace Cybernetic Alien Creature Fnx Sound","user":"Fnx Sound","page":"https://pixabay.com/sound-effects/robo-alien-menace_cybernetic-alien-creature_fnx-sound-287651/","src":"pixabay.com","origFile":"fnx_sound-robo-alien-menace_cybernetic-alien-creature_fnx-sound-287651.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["alien","creature","fauna","voice"],"note":"Downloaded from Pixabay by contributor. Creator: Fnx Sound.","duration":17.57,"file":"previews/pixabay-robo-alien-menace_cybernetic-alien-creature_fnx-sound-28.mp3"},{"id":"pixabay-running-on-metal-74791","legacy":null,"title":"Running On Metal","user":"Freesound Community","page":"https://pixabay.com/sound-effects/running-on-metal-74791/","src":"pixabay.com","origFile":"freesound_community-running-on-metal-74791.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.tool","tags":["foley","impact","metal"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":10.9,"file":"previews/pixabay-running-on-metal-74791.mp3"},{"id":"pixabay-sad-and-cosmic-60795","legacy":null,"title":"Sad And Cosmic","user":"Freesound Community","page":"https://pixabay.com/sound-effects/sad-and-cosmic-60795/","src":"pixabay.com","origFile":"freesound_community-sad-and-cosmic-60795.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["alien","chime","melodic","scifi","solitary","space"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community. Sci-fi / exoplanetary atmospheric element.","duration":19.03,"file":"previews/pixabay-sad-and-cosmic-60795.mp3"},{"id":"pixabay-sad-chime-effect-99818","legacy":null,"title":"Sad Chime Effect","user":"Freesound Community","page":"https://pixabay.com/sound-effects/sad-chime-effect-99818/","src":"pixabay.com","origFile":"freesound_community-sad-chime-effect-99818.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["chime","melodic","solitary"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community. Solitary musical stinger.","duration":3.53,"file":"previews/pixabay-sad-chime-effect-99818.mp3"},{"id":"pixabay-sci-fi-geiger-mono-222759","legacy":null,"title":"Sci-Fi Geiger Counter (Radiation Detector)","user":"Diff Style","page":"https://pixabay.com/sound-effects/sci-fi-geiger-mono-222759/","src":"pixabay.com","origFile":"diff_style-sci-fi-geiger-mono-222759.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["geiger","counter","radiation","detector","clicks","hazard","sci-fi","ancients-valley","ambient","mono"],"note":"Downloaded from Pixabay by contributor. Creator: Diff Style.","duration":126.04,"file":"previews/pixabay-sci-fi-geiger-mono-222759.mp3"},{"id":"pixabay-sci-fi-soft-boom-189993","legacy":null,"title":"Sci Fi Soft Boom","user":"Liecio","page":"https://pixabay.com/sound-effects/sci-fi-soft-boom-189993/","src":"pixabay.com","origFile":"liecio-sci-fi-soft-boom-189993.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","explosion","impact"],"note":"Downloaded from Pixabay by contributor. Creator: Liecio. Dynamic combat impact / percussion.","duration":9.9,"file":"previews/pixabay-sci-fi-soft-boom-189993.mp3"},{"id":"pixabay-scream-horror-sfx-490908","legacy":null,"title":"Scream Horror Sfx","user":"Jusatti890","page":"https://pixabay.com/sound-effects/scream-horror-sfx-490908/","src":"pixabay.com","origFile":"jusatti890-scream-horror-sfx-490908.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","scream","vocal"],"note":"Downloaded from Pixabay by contributor. Creator: Jusatti890.","duration":18.24,"file":"previews/pixabay-scream-horror-sfx-490908.mp3"},{"id":"pixabay-scream-horror-sfx-490909","legacy":null,"title":"Scream Horror Sfx","user":"Jusatti890","page":"https://pixabay.com/sound-effects/scream-horror-sfx-490909/","src":"pixabay.com","origFile":"jusatti890-scream-horror-sfx-490909.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","scream","vocal"],"note":"Downloaded from Pixabay by contributor. Creator: Jusatti890.","duration":30.02,"file":"previews/pixabay-scream-horror-sfx-490909.mp3"},{"id":"pixabay-slime-alien-sound-with-reverb-291370","legacy":null,"title":"Slime Alien Creature Reverb","user":"Artificiallyinspired","page":"https://pixabay.com/sound-effects/slime-alien-sound-with-reverb-291370/","src":"pixabay.com","origFile":"artificiallyinspired-slime-alien-sound-with-reverb-291370.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["alien","slime","creature","mutant","reverb","ancients-valley"],"note":"Downloaded from Pixabay by contributor. Creator: Artificiallyinspired.","duration":5.07,"file":"previews/pixabay-slime-alien-sound-with-reverb-291370.mp3"},{"id":"pixabay-snake-rattle-sound-hq-240150","legacy":null,"title":"Snake Rattle Sound Hq","user":"Tanweraman","page":"https://pixabay.com/sound-effects/snake-rattle-sound-hq-240150/","src":"pixabay.com","origFile":"tanweraman-snake-rattle-sound-hq-240150.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["creature","vocalization"],"note":"Downloaded from Pixabay by contributor. Creator: Tanweraman.","duration":1.91,"file":"previews/pixabay-snake-rattle-sound-hq-240150.mp3"},{"id":"pixabay-sound-effect-dream-pack-174505","legacy":null,"title":"Sound Effect Dream Pack","user":"Seaeagle Music","page":"https://pixabay.com/sound-effects/sound-effect-dream-pack-174505/","src":"pixabay.com","origFile":"seaeagle_music-sound-effect-dream-pack-174505.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.ui","tags":["misc"],"note":"Downloaded from Pixabay by contributor. Creator: Seaeagle Music.","duration":18.89,"file":"previews/pixabay-sound-effect-dream-pack-174505.mp3"},{"id":"pixabay-sound-effect-thriller-1-108404","legacy":null,"title":"Sound Effect Thriller 1","user":"Phoenix Connection Brazil","page":"https://pixabay.com/sound-effects/sound-effect-thriller-1-108404/","src":"pixabay.com","origFile":"phoenix_connection_brazil-sound-effect-thriller-1-108404.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.ui","tags":["misc"],"note":"Downloaded from Pixabay by contributor. Creator: Phoenix Connection Brazil.","duration":1.88,"file":"previews/pixabay-sound-effect-thriller-1-108404.mp3"},{"id":"pixabay-space-ambiance-1-mono-221025","legacy":null,"title":"Space Ambiance 1 Mono","user":"Diff Style","page":"https://pixabay.com/sound-effects/space-ambiance-1-mono-221025/","src":"pixabay.com","origFile":"diff_style-space-ambiance-1-mono-221025.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.ui","tags":["alien","misc","scifi","space"],"note":"Downloaded from Pixabay by contributor. Creator: Diff Style. Sci-fi / exoplanetary atmospheric element.","duration":126.09,"file":"previews/pixabay-space-ambiance-1-mono-221025.mp3"},{"id":"pixabay-space-atmosphere-drone-bed-006-303245","legacy":null,"title":"Space Atmosphere Drone Bed 006","user":"Audiopapkin","page":"https://pixabay.com/sound-effects/space-atmosphere-drone-bed-006-303245/","src":"pixabay.com","origFile":"audiopapkin-ambient-soundscapes-006-space-atmosphere-303245.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.bed","tags":["ambient","ancients-valley","atmosphere","bed","drone","scifi","space"],"note":"Downloaded from Pixabay by contributor. Creator: Audiopapkin.","duration":163.97,"file":"previews/pixabay-space-atmosphere-drone-bed-006-303245.mp3"},{"id":"pixabay-space-atmosphere-drone-bed-007-304974","legacy":null,"title":"Space Atmosphere Drone Bed 007","user":"Audiopapkin","page":"https://pixabay.com/sound-effects/space-atmosphere-drone-bed-007-304974/","src":"pixabay.com","origFile":"audiopapkin-ambient-soundscapes-007-space-atmosphere-304974.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.bed","tags":["ambient","ancients-valley","atmosphere","bed","drone","scifi","space"],"note":"Downloaded from Pixabay by contributor. Creator: Audiopapkin.","duration":145.08,"file":"previews/pixabay-space-atmosphere-drone-bed-007-304974.mp3"},{"id":"pixabay-space-danger-32677","legacy":null,"title":"Space Danger","user":"Freesound Community","page":"https://pixabay.com/sound-effects/space-danger-32677/","src":"pixabay.com","origFile":"freesound_community-space-danger-32677.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["ambient","sfx","soundscape"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":22.66,"file":"previews/pixabay-space-danger-32677.mp3"},{"id":"pixabay-space-rocket-319230","legacy":null,"title":"Space Rocket","user":"Soundreality","page":"https://pixabay.com/sound-effects/space-rocket-319230/","src":"pixabay.com","origFile":"soundreality-space-rocket-319230.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.ui","tags":["alien","misc","scifi","space"],"note":"Downloaded from Pixabay by contributor. Creator: Soundreality. Sci-fi / exoplanetary atmospheric element.","duration":18.02,"file":"previews/pixabay-space-rocket-319230.mp3"},{"id":"pixabay-squeak-metal-ps-004-389398","legacy":null,"title":"Squeak Metal Ps 004","user":"Audiopapkin","page":"https://pixabay.com/sound-effects/squeak-metal-ps-004-389398/","src":"pixabay.com","origFile":"audiopapkin-squeak-metal-ps-004-389398.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.tool","tags":["foley","impact","metal"],"note":"Downloaded from Pixabay by contributor. Creator: Audiopapkin.","duration":4.1,"file":"previews/pixabay-squeak-metal-ps-004-389398.mp3"},{"id":"pixabay-squeak-metal-ps-011-389403","legacy":null,"title":"Squeak Metal Ps 011","user":"Audiopapkin","page":"https://pixabay.com/sound-effects/squeak-metal-ps-011-389403/","src":"pixabay.com","origFile":"audiopapkin-squeak-metal-ps-011-389403.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.tool","tags":["foley","impact","metal"],"note":"Downloaded from Pixabay by contributor. Creator: Audiopapkin.","duration":5.54,"file":"previews/pixabay-squeak-metal-ps-011-389403.mp3"},{"id":"pixabay-squeak-metal-ps-017-389407","legacy":null,"title":"Squeak Metal Ps 017","user":"Audiopapkin","page":"https://pixabay.com/sound-effects/squeak-metal-ps-017-389407/","src":"pixabay.com","origFile":"audiopapkin-squeak-metal-ps-017-389407.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.tool","tags":["foley","impact","metal"],"note":"Downloaded from Pixabay by contributor. Creator: Audiopapkin.","duration":4.94,"file":"previews/pixabay-squeak-metal-ps-017-389407.mp3"},{"id":"pixabay-studio-atmospheric-drums-443147","legacy":null,"title":"Studio Atmospheric Drums","user":"Dragon","page":"https://pixabay.com/sound-effects/studio-atmospheric-drums-443147/","src":"pixabay.com","origFile":"dragon-studio-atmospheric-drums-443147.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["combat","drums","music","percussion","tribal"],"note":"Downloaded from Pixabay by contributor. Creator: Dragon.","duration":5.59,"file":"previews/pixabay-studio-atmospheric-drums-443147.mp3"},{"id":"pixabay-studio-deep-sea-alien-sound-487681","legacy":null,"title":"Studio Deep Sea Alien Sound","user":"Dragon","page":"https://pixabay.com/sound-effects/studio-deep-sea-alien-sound-487681/","src":"pixabay.com","origFile":"dragon-studio-deep-sea-alien-sound-487681.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["alien","creature","fauna","voice"],"note":"Downloaded from Pixabay by contributor. Creator: Dragon.","duration":3.72,"file":"previews/pixabay-studio-deep-sea-alien-sound-487681.mp3"},{"id":"pixabay-studio-frog-croaking-sound-eff-322956","legacy":null,"title":"Studio Frog Croaking Sound Effect","user":"Dragon","page":"https://pixabay.com/sound-effects/studio-frog-croaking-sound-effect-322956/","src":"pixabay.com","origFile":"dragon-studio-frog-croaking-sound-effect-322956.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["creature","vocalization"],"note":"Downloaded from Pixabay by contributor. Creator: Dragon.","duration":8.1,"file":"previews/pixabay-studio-frog-croaking-sound-eff-322956.mp3"},{"id":"pixabay-studio-tense-drum-loop-450461","legacy":null,"title":"Studio Tense Drum Loop","user":"Dragon","page":"https://pixabay.com/sound-effects/studio-tense-drum-loop-450461/","src":"pixabay.com","origFile":"dragon-studio-tense-drum-loop-450461.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["combat","drums","music","percussion","tribal"],"note":"Downloaded from Pixabay by contributor. Creator: Dragon.","duration":6.31,"file":"previews/pixabay-studio-tense-drum-loop-450461.mp3"},{"id":"pixabay-studio-tribal-drum-beat-443144","legacy":null,"title":"Studio Tribal Drum Beat","user":"Dragon","page":"https://pixabay.com/sound-effects/studio-tribal-drum-beat-443144/","src":"pixabay.com","origFile":"dragon-studio-tribal-drum-beat-443144.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["combat","drums","music","percussion","tribal"],"note":"Downloaded from Pixabay by contributor. Creator: Dragon.","duration":9.84,"file":"previews/pixabay-studio-tribal-drum-beat-443144.mp3"},{"id":"pixabay-swamp-frogs-croaking-chorus-322956","legacy":null,"title":"Swamp Frogs Croaking Chorus","user":"Dragon Studio","page":"https://pixabay.com/sound-effects/swamp-frogs-croaking-chorus-322956/","src":"pixabay.com","origFile":"dragon-studio-frog-croaking-sound-effect-322956.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["croaking","fauna","frog","hyperjungle","swamp","wetland"],"note":"Downloaded from Pixabay by contributor. Creator: Dragon Studio.","duration":8.1,"file":"previews/pixabay-swamp-frogs-croaking-chorus-322956.mp3"},{"id":"pixabay-swing-whoosh-9-198502","legacy":null,"title":"Swing Whoosh 9","user":"Floraphonic","page":"https://pixabay.com/sound-effects/swing-whoosh-9-198502/","src":"pixabay.com","origFile":"floraphonic-swing-whoosh-9-198502.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","impact","sfx","swing","weapon"],"note":"Downloaded from Pixabay by contributor. Creator: Floraphonic.","duration":0.19,"file":"previews/pixabay-swing-whoosh-9-198502.mp3"},{"id":"pixabay-swing-whoosh-metal-hit-10-234626","legacy":null,"title":"Swing Whoosh Metal Hit 10","user":"Floraphonic","page":"https://pixabay.com/sound-effects/swing-whoosh-metal-hit-10-234626/","src":"pixabay.com","origFile":"floraphonic-swing-whoosh-metal-hit-10-234626.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","impact","sfx","swing","weapon"],"note":"Downloaded from Pixabay by contributor. Creator: Floraphonic.","duration":1.78,"file":"previews/pixabay-swing-whoosh-metal-hit-10-234626.mp3"},{"id":"pixabay-swing-whoosh-metal-hit-11-234627","legacy":null,"title":"Swing Whoosh Metal Hit 11","user":"Floraphonic","page":"https://pixabay.com/sound-effects/swing-whoosh-metal-hit-11-234627/","src":"pixabay.com","origFile":"floraphonic-swing-whoosh-metal-hit-11-234627.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","impact","sfx","swing","weapon"],"note":"Downloaded from Pixabay by contributor. Creator: Floraphonic.","duration":1.73,"file":"previews/pixabay-swing-whoosh-metal-hit-11-234627.mp3"},{"id":"pixabay-swing-whoosh-metal-hit-14-234631","legacy":null,"title":"Swing Whoosh Metal Hit 14","user":"Floraphonic","page":"https://pixabay.com/sound-effects/swing-whoosh-metal-hit-14-234631/","src":"pixabay.com","origFile":"floraphonic-swing-whoosh-metal-hit-14-234631.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","impact","sfx","swing","weapon"],"note":"Downloaded from Pixabay by contributor. Creator: Floraphonic.","duration":1.54,"file":"previews/pixabay-swing-whoosh-metal-hit-14-234631.mp3"},{"id":"pixabay-swing-whoosh-metal-hit-17-234634","legacy":null,"title":"Swing Whoosh Metal Hit 17","user":"Floraphonic","page":"https://pixabay.com/sound-effects/swing-whoosh-metal-hit-17-234634/","src":"pixabay.com","origFile":"floraphonic-swing-whoosh-metal-hit-17-234634.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","impact","sfx","swing","weapon"],"note":"Downloaded from Pixabay by contributor. Creator: Floraphonic.","duration":2.14,"file":"previews/pixabay-swing-whoosh-metal-hit-17-234634.mp3"},{"id":"pixabay-swing-whoosh-metal-hit-19-234636","legacy":null,"title":"Swing Whoosh Metal Hit 19","user":"Floraphonic","page":"https://pixabay.com/sound-effects/swing-whoosh-metal-hit-19-234636/","src":"pixabay.com","origFile":"floraphonic-swing-whoosh-metal-hit-19-234636.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","impact","sfx","swing","weapon"],"note":"Downloaded from Pixabay by contributor. Creator: Floraphonic.","duration":1.97,"file":"previews/pixabay-swing-whoosh-metal-hit-19-234636.mp3"},{"id":"pixabay-tibetans-536548","legacy":null,"title":"Tibetans","user":"Sergequadrado","page":"https://pixabay.com/sound-effects/tibetans-536548/","src":"pixabay.com","origFile":"sergequadrado-tibetans-536548.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["acoustic","ambient","instrument","music","ritual"],"note":"Downloaded from Pixabay by contributor. Creator: Sergequadrado.","duration":47.02,"file":"previews/pixabay-tibetans-536548.mp3"},{"id":"pixabay-tranquil-tide-pool-symphony-relaxing-ocean-sounds-515700","legacy":null,"title":"Tranquil Tide Pool Symphony Relaxing Ocean Sounds","user":"Meditativetiger","page":"https://pixabay.com/sound-effects/tranquil-tide-pool-symphony-relaxing-ocean-sounds-515700/","src":"pixabay.com","origFile":"meditativetiger-tranquil-tide-pool-symphony-relaxing-ocean-sounds-515700.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.bed","tags":["ambient","bed","coast","environment","nature","water"],"note":"Downloaded from Pixabay by contributor. Creator: Meditativetiger.","duration":32.03,"file":"previews/pixabay-tranquil-tide-pool-symphony-relaxing-ocean-sounds-515700.mp3"},{"id":"pixabay-tropical-birds-chirping-canopy-74552","legacy":null,"title":"Tropical Birds Chirping Canopy","user":"Freesound Community","page":"https://pixabay.com/sound-effects/tropical-birds-chirping-canopy-74552/","src":"pixabay.com","origFile":"freesound_community-026912_bird-chirping-rainforest-sound-74552.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["bird","chirping","fauna","hyperjungle","rainforest","tropical"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":112.97,"file":"previews/pixabay-tropical-birds-chirping-canopy-74552.mp3"},{"id":"pixabay-vampires-monster-bat-chirping-sounds-353695","legacy":null,"title":"Vampires Monster Bat Chirping Sounds","user":"The","page":"https://pixabay.com/sound-effects/vampires-monster-bat-chirping-sounds-353695/","src":"pixabay.com","origFile":"the-vampires-monster-bat-chirping-sounds-353695.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["alien","bat","creature","fauna","voice"],"note":"Downloaded from Pixabay by contributor. Creator: The.","duration":73.25,"file":"previews/pixabay-vampires-monster-bat-chirping-sounds-353695.mp3"},{"id":"pixabay-vampires-monster-bat-chirping-type-1-354288","legacy":null,"title":"Vampires Monster Bat Chirping Type 1","user":"The","page":"https://pixabay.com/sound-effects/vampires-monster-bat-chirping-type-1-354288/","src":"pixabay.com","origFile":"the-vampires-monster-bat-chirping-type-1-354288.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["alien","bat","creature","fauna","voice"],"note":"Downloaded from Pixabay by contributor. Creator: The.","duration":4.73,"file":"previews/pixabay-vampires-monster-bat-chirping-type-1-354288.mp3"},{"id":"pixabay-vampires-monster-bat-chirping-type-2-355965","legacy":null,"title":"Vampires Monster Bat Chirping Type 2","user":"The","page":"https://pixabay.com/sound-effects/vampires-monster-bat-chirping-type-2-355965/","src":"pixabay.com","origFile":"the-vampires-monster-bat-chirping-type-2-355965.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["alien","bat","creature","fauna","voice"],"note":"Downloaded from Pixabay by contributor. Creator: The.","duration":2.77,"file":"previews/pixabay-vampires-monster-bat-chirping-type-2-355965.mp3"},{"id":"pixabay-violin-abuse-43925","legacy":null,"title":"Violin Abuse","user":"Freesound Community","page":"https://pixabay.com/sound-effects/violin-abuse-43925/","src":"pixabay.com","origFile":"freesound_community-violin-abuse-43925.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["acoustic","ambient","instrument","music","strings"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":7.87,"file":"previews/pixabay-violin-abuse-43925.mp3"},{"id":"pixabay-war-horn-and-drums-512545","legacy":null,"title":"War Horn And Drums","user":"Soundmarker33","page":"https://pixabay.com/sound-effects/war-horn-and-drums-512545/","src":"pixabay.com","origFile":"soundmarker33-war-horn-and-drums-512545.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["brass","horn","music","signal","war"],"note":"Downloaded from Pixabay by contributor. Creator: Soundmarker33.","duration":18.16,"file":"previews/pixabay-war-horn-and-drums-512545.mp3"},{"id":"pixabay-war-horn-sfx-319881","legacy":null,"title":"War Horn SFX","user":"Kave Msri","page":"https://pixabay.com/sound-effects/war-horn-sfx-319881/","src":"pixabay.com","origFile":"kave_msri-war-horn-sfx-319881.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["brass","horn","music","signal","war"],"note":"Downloaded from Pixabay by contributor. Creator: Kave Msri.","duration":15.52,"file":"previews/pixabay-war-horn-sfx-319881.mp3"},{"id":"pixabay-warbling-19-370588","legacy":null,"title":"Warbling 19","user":"Bretbernhoft","page":"https://pixabay.com/sound-effects/warbling-19-370588/","src":"pixabay.com","origFile":"bretbernhoft-warbling-19-370588.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["ambient","sfx","soundscape"],"note":"Downloaded from Pixabay by contributor. Creator: Bretbernhoft.","duration":120.03,"file":"previews/pixabay-warbling-19-370588.mp3"},{"id":"pixabay-waterfall-2-27954","legacy":null,"title":"Waterfall 2","user":"Freesound Community","page":"https://pixabay.com/sound-effects/waterfall-2-27954/","src":"pixabay.com","origFile":"freesound_community-waterfall-2-27954.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.ui","tags":["foley"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":30.41,"file":"previews/pixabay-waterfall-2-27954.mp3"},{"id":"pixabay-waves-of-calm-the-oceans-breath-relaxing-ocean-sounds-51","legacy":null,"title":"Waves Of Calm The Oceans Breath Relaxing Ocean Sounds","user":"Meditativetiger","page":"https://pixabay.com/sound-effects/waves-of-calm-the-oceans-breath-relaxing-ocean-sounds-515693/","src":"pixabay.com","origFile":"meditativetiger-waves-of-calm-the-oceans-breath-relaxing-ocean-sounds-515693.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.bed","tags":["ambient","bed","coast","environment","nature","water"],"note":"Downloaded from Pixabay by contributor. Creator: Meditativetiger.","duration":32.03,"file":"previews/pixabay-waves-of-calm-the-oceans-breath-relaxing-ocean-sounds-51.mp3"},{"id":"pixabay-weird-bird-82644","legacy":null,"title":"Weird Bird","user":"Freesound Community","page":"https://pixabay.com/sound-effects/weird-bird-82644/","src":"pixabay.com","origFile":"freesound_community-weird-bird-82644.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["alien","bird","creature","fauna","voice"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":2.4,"file":"previews/pixabay-weird-bird-82644.mp3"},{"id":"pixabay-weird-bird-sound-82713","legacy":null,"title":"Weird Bird Sound","user":"Freesound Community","page":"https://pixabay.com/sound-effects/weird-bird-sound-82713/","src":"pixabay.com","origFile":"freesound_community-weird-bird-sound-82713.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["alien","bird","creature","fauna","voice"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":0.68,"file":"previews/pixabay-weird-bird-sound-82713.mp3"},{"id":"pixabay-weird-synth-sound-96736","legacy":null,"title":"Weird Synth Sound","user":"Freesound Community","page":"https://pixabay.com/sound-effects/weird-synth-sound-96736/","src":"pixabay.com","origFile":"freesound_community-weird-synth-sound-96736.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["ambient","sfx","soundscape"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":3.26,"file":"previews/pixabay-weird-synth-sound-96736.mp3"},{"id":"pixabay-weird-talking-47375","legacy":null,"title":"Weird Talking","user":"Freesound Community","page":"https://pixabay.com/sound-effects/weird-talking-47375/","src":"pixabay.com","origFile":"freesound_community-weird-talking-47375.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["alien","creature","fauna","voice"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":10.34,"file":"previews/pixabay-weird-talking-47375.mp3"},{"id":"pixabay-wrong-47985","legacy":null,"title":"Wrong","user":"Freesound Community","page":"https://pixabay.com/sound-effects/wrong-47985/","src":"pixabay.com","origFile":"freesound_community-wrong-47985.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["ambient","sfx","soundscape"],"note":"Downloaded from Pixabay by contributor. Creator: Freesound Community.","duration":3.07,"file":"previews/pixabay-wrong-47985.mp3"},{"id":"sfxmint-acid-metal-poison-01","legacy":null,"title":"Acid Metal Poison Effect 01","user":"SFXMint","page":"https://sfxmint.com/sounds/poison-effect-01","src":"sfxmint.com","origFile":"sfxmint-acid-metal-poison-01.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.element","tags":["acid","cinnabar","high-rift","mineral","sizzle","verdigris"],"note":"High-frequency chemical sizzle and simmering mineral soup for Lakes Verdigris & Cinnabar.","duration":2.77,"file":"previews/sfxmint-acid-metal-poison-01.mp3"},{"id":"sfxmint-anvil-hammer-01","legacy":null,"title":"Muted Blacksmith Hammer On Anvil 01","user":"SFXMint","page":"https://sfxmint.com/sounds/impact-anvil-01","src":"sfxmint.com","origFile":"sfxmint-anvil-hammer-01.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.tool","tags":["anvil","blacksmith","crafting","hammer","smiths-craftsmen","smithy"],"note":"Muted hammer on anvil stroke for smithy and metalworking craftsmen.","duration":2,"file":"previews/sfxmint-anvil-hammer-01.mp3"},{"id":"sfxmint-blizzard-wind-03","legacy":null,"title":"Howling Blizzard Wind 03","user":"SFXMint","page":"https://sfxmint.com/sounds/blizzard-wind-03","src":"sfxmint.com","origFile":"sfxmint-blizzard-wind-03.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.element","tags":["arctic","blizzard","gale","storm","weather","wind"],"note":"Violent arctic gale wind with whistling gusts for blizzard and ash storm states.","duration":16.96,"file":"previews/sfxmint-blizzard-wind-03.mp3"},{"id":"sfxmint-canyon-whistle-desert-wind-04","legacy":null,"title":"Canyon Whistle Desert Wind 04","user":"SFXMint","page":"https://sfxmint.com/sounds/desert-wind-04","src":"sfxmint.com","origFile":"sfxmint-canyon-whistle-desert-wind-04.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.bed","tags":["canyon","desert","loom-chasms","whistling","wind","yardang"],"note":"High whistling desert winds scouring through razor-sharp yardangs and basalt needles in Deep Warp Chasms.","duration":8.3,"file":"previews/sfxmint-canyon-whistle-desert-wind-04.mp3"},{"id":"sfxmint-chime-bar-36","legacy":null,"title":"Warm Vibraphone-Style Chime Bar Strike 36","user":"SFXMint","page":"https://sfxmint.com/sounds/instrument-chime-bar-36","src":"sfxmint.com","origFile":"sfxmint-chime-bar-36.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["bronze","chime","cultural","gamelan","izani","temple"],"note":"Resonant tuned bronze bar strike recalling court gamelan metallophones.","duration":2,"file":"previews/sfxmint-chime-bar-36.mp3"},{"id":"sfxmint-cloth-whip-snap-38","legacy":null,"title":"Sheet Snapping Cloth Whipping 38","user":"SFXMint","page":"https://sfxmint.com/sounds/paper-fabric-cloth-whip-38","src":"sfxmint.com","origFile":"sfxmint-cloth-whip-snap-38.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.move","tags":["hazard","snare","tendril","vine","whip"],"note":"Sharp snapping whip lash for Korona constrictor vine snares springing shut.","duration":4,"file":"previews/sfxmint-cloth-whip-snap-38.mp3"},{"id":"sfxmint-coin-table-roll-03","legacy":null,"title":"Wobbling Table Coin Roll 03","user":"SFXMint","page":"https://sfxmint.com/sounds/coin-roll-03","src":"sfxmint.com","origFile":"sfxmint-coin-table-roll-03.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.ui","tags":["coin","foley","market","market-traders","shopkeepers-assistants","trader"],"note":"Metal coin rolling and settling on merchant counter.","duration":1.59,"file":"previews/sfxmint-coin-table-roll-03.mp3"},{"id":"sfxmint-creaking-lake-ice-freeze-01","legacy":null,"title":"Creaking Lake Ice Freeze 01","user":"SFXMint","page":"https://sfxmint.com/sounds/ice-freeze-01","src":"sfxmint.com","origFile":"sfxmint-creaking-lake-ice-freeze-01.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.element","tags":["creak","glacier","groan","ice","pressure","the-crook"],"note":"Structural groan of creeping glacial ice tongue under colossal tectonic pressure.","duration":3.99,"file":"previews/sfxmint-creaking-lake-ice-freeze-01.mp3"},{"id":"sfxmint-crocodile-jaws-snap-03","legacy":null,"title":"Snapping Jaws Crocodile 03","user":"SFXMint","page":"https://sfxmint.com/sounds/crocodile-03","src":"sfxmint.com","origFile":"sfxmint-crocodile-jaws-snap-03.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.creature","tags":["bite","carnivorous-plant","hazard","jaws","snap","trap"],"note":"Bone-snapping biological clamp for carnivorous snap traps and jaw-leaves.","duration":1,"file":"previews/sfxmint-crocodile-jaws-snap-03.mp3"},{"id":"sfxmint-dramatic-sting-10","legacy":null,"title":"Trembling String Dramatic Sting 10","user":"SFXMint","page":"https://sfxmint.com/sounds/dramatic-sting-10","src":"sfxmint.com","origFile":"sfxmint-dramatic-sting-10.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["ambient","cello","highlands","stalker-gate","string","tremolo"],"note":"Trembling bowed acoustic string tension stinger for rocky ridgelines and passes.","duration":2.96,"file":"previews/sfxmint-dramatic-sting-10.mp3"},{"id":"sfxmint-flute-note-01","legacy":null,"title":"Middle-Register Flute Note 01","user":"SFXMint","page":"https://sfxmint.com/sounds/flute-note-01","src":"sfxmint.com","origFile":"sfxmint-flute-note-01.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["cultural","desert-nomads","flute","ney","woodwind","xanadui"],"note":"Airy modal reed flute tone fitting Xanadui and desert caravanserai.","duration":3.36,"file":"previews/sfxmint-flute-note-01.mp3"},{"id":"sfxmint-french-horn-note-01","legacy":null,"title":"Middle Register French Horn Note 01","user":"SFXMint","page":"https://sfxmint.com/sounds/french-horn-note-01","src":"sfxmint.com","origFile":"sfxmint-french-horn-note-01.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["ambient","brass","highlands","horn","solitary"],"note":"Middle register solitary horn tone sounding across highland crags.","duration":3.33,"file":"previews/sfxmint-french-horn-note-01.mp3"},{"id":"sfxmint-frost-spread-ice-freeze-06","legacy":null,"title":"Frost Spread Ice Freeze 06","user":"SFXMint","page":"https://sfxmint.com/sounds/ice-freeze-06","src":"sfxmint.com","origFile":"sfxmint-frost-spread-ice-freeze-06.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.element","tags":["frost","ice","permafrost","spindrift","tharn-shield","tundra"],"note":"Thin high-frequency hiss of dry ice crystals scouring frozen ground across cryogenic steppe.","duration":2.75,"file":"previews/sfxmint-frost-spread-ice-freeze-06.mp3"},{"id":"sfxmint-frosted-window-ice-crack-06","legacy":null,"title":"Frosted Window Ice Crack 06","user":"SFXMint","page":"https://sfxmint.com/sounds/ice-crack-06","src":"sfxmint.com","origFile":"sfxmint-frosted-window-ice-crack-06.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.element","tags":["bedrock","crack","frost-quake","permafrost","tharn-shield"],"note":"Sharp metallic reports of thermal frost-cracking of frozen bedrock (frost quakes).","duration":2.21,"file":"previews/sfxmint-frosted-window-ice-crack-06.mp3"},{"id":"sfxmint-frozen-branch-snap-05","legacy":null,"title":"Frozen Branch Snap 05","user":"SFXMint","page":"https://sfxmint.com/sounds/branch-break-05","src":"sfxmint.com","origFile":"sfxmint-frozen-branch-snap-05.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.move","tags":["cold","frost","grab","hazard","snap","wood"],"note":"Sharp timber crack for carnivorous grab limbs snapping and frozen crevasse edges.","duration":2.03,"file":"previews/sfxmint-frozen-branch-snap-05.mp3"},{"id":"sfxmint-glacier-ice-crack-07","legacy":null,"title":"Glacier Ice Crack 07","user":"SFXMint","page":"https://sfxmint.com/sounds/ice-crack-07","src":"sfxmint.com","origFile":"sfxmint-glacier-ice-crack-07.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.element","tags":["crack","crevasse","fracture","glacier","ice","the-crook"],"note":"Explosive gunshot report of crevasse fracture propagation in moving glacial ice.","duration":3,"file":"previews/sfxmint-glacier-ice-crack-07.mp3"},{"id":"sfxmint-hissing-gas-poison-03","legacy":null,"title":"Hissing Gas Poison Effect 03","user":"SFXMint","page":"https://sfxmint.com/sounds/poison-effect-03","src":"sfxmint.com","origFile":"sfxmint-hissing-gas-poison-03.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.element","tags":["fume","gas","hazard","hiss","poison","toxic"],"note":"Pressurized toxic gas discharge for CO2 hollows, fumaroles, and chemical vents.","duration":2.07,"file":"previews/sfxmint-hissing-gas-poison-03.mp3"},{"id":"sfxmint-hollow-metallic-dark-horror-drone-01","legacy":null,"title":"Hollow Metallic Dark Horror Drone 01","user":"SFXMint","page":"https://sfxmint.com/sounds/hollow-metallic-dark-horror-drone-01","src":"sfxmint.com","origFile":"sfxmint-hollow-metallic-dark-horror-drone-01.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["ambient","arachnoid-network","drone","hollow","metallic","necanyons"],"note":"Hollow metallic dark resonance drone echoing through iron gorges.","duration":6,"file":"previews/sfxmint-hollow-metallic-dark-horror-drone-01.mp3"},{"id":"sfxmint-horror-drone-25","legacy":null,"title":"Pulsing Dread Dark Horror Drone 25","user":"SFXMint","page":"https://sfxmint.com/sounds/horror-drone-25","src":"sfxmint.com","origFile":"sfxmint-horror-drone-25.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["ambient","arachnoid-network","drone","horror","pulse"],"note":"Pulsing subterranean dread drone for bioluminescent silk chasm depths.","duration":11,"file":"previews/sfxmint-horror-drone-25.mp3"},{"id":"sfxmint-ice-like-glass-cracking-75","legacy":null,"title":"Ice-Like Glass Cracking 75","user":"SFXMint","page":"https://sfxmint.com/sounds/glass-crack-75","src":"sfxmint.com","origFile":"sfxmint-ice-like-glass-cracking-75.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.move","tags":["arachnoid","chink","footstep","glass","obsidian","vitrophyre"],"note":"Sharp glass-like clatter of black obsidian flakes and vitrophyre sheets ringing underfoot.","duration":2,"file":"previews/sfxmint-ice-like-glass-cracking-75.mp3"},{"id":"sfxmint-instrument-gong-36","legacy":null,"title":"Large Deep Gong Hit 36","user":"SFXMint","page":"https://sfxmint.com/sounds/instrument-gong-36","src":"sfxmint.com","origFile":"sfxmint-instrument-gong-36.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["ambient","deep","gong","siphon-pits","strike"],"note":"Deep bass gong strike for subterranean and geyser basin ambient transitions.","duration":2,"file":"previews/sfxmint-instrument-gong-36.mp3"},{"id":"sfxmint-instrument-kalimba-46","legacy":null,"title":"Double Pluck Kalimba Note 46","user":"SFXMint","page":"https://sfxmint.com/sounds/instrument-kalimba-46","src":"sfxmint.com","origFile":"sfxmint-instrument-kalimba-46.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["ambient","kalimba","korona","pluck","solitary"],"note":"Solitary resonant lamellophone double pluck hanging in the humid hyperjungle canopy.","duration":3,"file":"previews/sfxmint-instrument-kalimba-46.mp3"},{"id":"sfxmint-instrument-singing-bowl-57","legacy":null,"title":"Struck Once Singing Bowl 57","user":"SFXMint","page":"https://sfxmint.com/sounds/instrument-singing-bowl-57","src":"sfxmint.com","origFile":"sfxmint-instrument-singing-bowl-57.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["ambient","crater-drylands","drone","overtone","singing-bowl","siphon-pits"],"note":"Deep harmonic singing bowl strike with long meditative overtone decay.","duration":4,"file":"previews/sfxmint-instrument-singing-bowl-57.mp3"},{"id":"sfxmint-knife-slice-01","legacy":null,"title":"Quick Chopping Knife Slice 01","user":"SFXMint","page":"https://sfxmint.com/sounds/knife-slice-01","src":"sfxmint.com","origFile":"sfxmint-knife-slice-01.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.tool","tags":["butchers","cleaver","crafting","kitchen","knife","meat"],"note":"Heavy cleaver slicing briskly on wooden butcher block.","duration":1.33,"file":"previews/sfxmint-knife-slice-01.mp3"},{"id":"sfxmint-lava-bubbling-04","legacy":null,"title":"Slow Heavy Lava Bubbling 04","user":"SFXMint","page":"https://sfxmint.com/sounds/lava-bubbling-04","src":"sfxmint.com","origFile":"sfxmint-lava-bubbling-04.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.element","tags":["fumarole","hazard","heat","lava","magma","volcano"],"note":"Viscous boiling molten rock for volcanic caldera vents and ash fall biomes.","duration":2.29,"file":"previews/sfxmint-lava-bubbling-04.mp3"},{"id":"sfxmint-low-throaty-camel-grumble-01","legacy":null,"title":"Low Throaty Camel Grumble 01","user":"SFXMint","page":"https://sfxmint.com/sounds/camel-grumble-01","src":"sfxmint.com","origFile":"sfxmint-low-throaty-camel-grumble-01.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.creature","tags":["alien","fauna","grumble","guttural","hexapod","stalker"],"note":"Raw guttural throat vibration base for pitching down 14 semitones into apex Stalker Hexapod call.","duration":4.1,"file":"previews/sfxmint-low-throaty-camel-grumble-01.mp3"},{"id":"sfxmint-mud-squelch-walk-02","legacy":null,"title":"Walking Mud Squelch 02","user":"SFXMint","page":"https://sfxmint.com/sounds/mud-squelch-02","src":"sfxmint.com","origFile":"sfxmint-mud-squelch-walk-02.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.move","tags":["diatreme","geothermal","mud","siphon-pits","squelch","viscous"],"note":"Viscous glooping foley traversing geothermal mud cauldrons and Maar diatreme crater floors.","duration":3.65,"file":"previews/sfxmint-mud-squelch-walk-02.mp3"},{"id":"sfxmint-river-flow-ambience-04","legacy":null,"title":"Steady Flow River Ambience 04","user":"SFXMint","page":"https://sfxmint.com/sounds/river-ambience-04","src":"sfxmint.com","origFile":"sfxmint-river-flow-ambience-04.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.bed","tags":["channel","current","flow","fluvial","ria-river","river"],"note":"Deep surging continental river current flowing through alluvial floodplain cut-banks.","duration":7.98,"file":"previews/sfxmint-river-flow-ambience-04.mp3"},{"id":"sfxmint-rolling-surf-ocean-waves-42","legacy":null,"title":"Rolling Surf Ocean Waves 42","user":"SFXMint","page":"https://sfxmint.com/sounds/ambience-ocean-42","src":"sfxmint.com","origFile":"sfxmint-rolling-surf-ocean-waves-42.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.bed","tags":["breakers","ocean","seamounts","surf","the-arch","waves"],"note":"Colossal oceanic breakers colliding violently with columnar basalt seamounts and sea-stacks.","duration":12,"file":"previews/sfxmint-rolling-surf-ocean-waves-42.mp3"},{"id":"sfxmint-rowing-oar-stroke-01","legacy":null,"title":"Wooden Rowing Oar Stroke 01","user":"SFXMint","page":"https://sfxmint.com/sounds/rowing-oar-stroke-01","src":"sfxmint.com","origFile":"sfxmint-rowing-oar-stroke-01.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.move","tags":["boat","ferrymen","fishers","foley","islanders","oar","river-bargemen","rowing","water"],"note":"Wooden oar blade dipping and pulling through water for river skiff or canoe.","duration":4.06,"file":"previews/sfxmint-rowing-oar-stroke-01.mp3"},{"id":"sfxmint-single-harp-pluck-01","legacy":null,"title":"Ringing Single Harp Pluck 01","user":"SFXMint","page":"https://sfxmint.com/sounds/single-harp-pluck-01","src":"sfxmint.com","origFile":"sfxmint-single-harp-pluck-01.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["ambient","harp","loom-chasms","pluck","string"],"note":"Ringing solitary harp string pluck for weaver canyons and arid steppe.","duration":2.92,"file":"previews/sfxmint-single-harp-pluck-01.mp3"},{"id":"sfxmint-steady-desert-wind-03","legacy":null,"title":"Steady Desert Wind 03","user":"SFXMint","page":"https://sfxmint.com/sounds/desert-wind-03","src":"sfxmint.com","origFile":"sfxmint-steady-desert-wind-03.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.bed","tags":["basin","desert","graben","loom-chasms","steppe","wind"],"note":"Expansive arid wind sweeping across Weavers Cradle loess piedmont and basalt horst benches.","duration":20.29,"file":"previews/sfxmint-steady-desert-wind-03.mp3"},{"id":"sfxmint-stone-chisel-06","legacy":null,"title":"Chiseled Stone Block 06","user":"SFXMint","page":"https://sfxmint.com/sounds/stone-block-06","src":"sfxmint.com","origFile":"sfxmint-stone-chisel-06.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.tool","tags":["crafting","masonry","quarry","quarrymen-masons","stone"],"note":"Chisel strike cutting ashlar stone in quarry and stonemason yard.","duration":2.36,"file":"previews/sfxmint-stone-chisel-06.mp3"},{"id":"sfxmint-stone-mill-grind-01","legacy":null,"title":"Slow Coarse Stone Mill Grinding 01","user":"SFXMint","page":"https://sfxmint.com/sounds/stone-mill-grinding-01","src":"sfxmint.com","origFile":"sfxmint-stone-mill-grind-01.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.tool","tags":["foley","grain","granary","granary-keepers-millers","mill","millstone"],"note":"Heavy granite millstones slowly grinding grain in watermill or granary.","duration":5.46,"file":"previews/sfxmint-stone-mill-grind-01.mp3"},{"id":"sfxmint-suction-gore-squish-10","legacy":null,"title":"Suction Release Gore Squish 10","user":"SFXMint","page":"https://sfxmint.com/sounds/gore-squish-10","src":"sfxmint.com","origFile":"sfxmint-suction-gore-squish-10.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.creature","tags":["bladderwort","hazard","squish","suction","trap","viscous"],"note":"Wet cavity suction pop for underwater carnivorous bladder traps and flypaper peeling.","duration":1.38,"file":"previews/sfxmint-suction-gore-squish-10.mp3"},{"id":"sfxmint-surface-bubble-underwater-01","legacy":null,"title":"Surface Bubble Underwater Ambience 01","user":"SFXMint","page":"https://sfxmint.com/sounds/underwater-ambience-01","src":"sfxmint.com","origFile":"sfxmint-surface-bubble-underwater-01.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.element","tags":["blowhole","caldera","seamounts","surge","the-arch","underwater"],"note":"Hydraulic compression surge and subterranean marine blowhole water churning.","duration":17.3,"file":"previews/sfxmint-surface-bubble-underwater-01.mp3"},{"id":"sfxmint-taiko-drum-02","legacy":null,"title":"Pounding Rhythm Taiko Drum 02","user":"SFXMint","page":"https://sfxmint.com/sounds/taiko-drum-02","src":"sfxmint.com","origFile":"sfxmint-taiko-drum-02.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.combat","tags":["combat","drum","korona","percussion","siphon-pits","taiko"],"note":"Pounding heavy drum rhythm for deep canopy and volcanic maar encounters.","duration":5.1,"file":"previews/sfxmint-taiko-drum-02.mp3"},{"id":"sfxmint-taiko-drum-05","legacy":null,"title":"Hall Echo Taiko Drum 05","user":"SFXMint","page":"https://sfxmint.com/sounds/taiko-drum-05","src":"sfxmint.com","origFile":"sfxmint-taiko-drum-05.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["ash-nomads","cultural","drum","izani","percussion","ritual","taiko"],"note":"Resonant ceremonial hide drum boom for Izani temples and nomad gatherings.","duration":4.2,"file":"previews/sfxmint-taiko-drum-05.mp3"},{"id":"sfxmint-temple-bell-01","legacy":null,"title":"Singing Bowl Temple Bell 01","user":"SFXMint","page":"https://sfxmint.com/sounds/temple-bell-01","src":"sfxmint.com","origFile":"sfxmint-temple-bell-01.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["ambient","high-rift","resonance","singing-bowl","temple-bell"],"note":"Sustained resonant bell overtone for high rift and gjár fissure acoustic spaces.","duration":5.09,"file":"previews/sfxmint-temple-bell-01.mp3"},{"id":"sfxmint-temple-bell-02","legacy":null,"title":"Large Gong Temple Bell 02","user":"SFXMint","page":"https://sfxmint.com/sounds/temple-bell-02","src":"sfxmint.com","origFile":"sfxmint-temple-bell-02.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["ambient","bell","bronze","gong","the-arch-seamounts"],"note":"Large resonant temple gong reverberating through tidal sea caverns.","duration":5.73,"file":"previews/sfxmint-temple-bell-02.mp3"},{"id":"sfxmint-temple-bell-05","legacy":null,"title":"Distant Temple Bell 05","user":"SFXMint","page":"https://sfxmint.com/sounds/temple-bell-05","src":"sfxmint.com","origFile":"sfxmint-temple-bell-05.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["ambient","basalt-spirelands","bell","distant","solitary"],"note":"Distant solitary bronze bell strike echoing across columnar basalt spires.","duration":4.71,"file":"previews/sfxmint-temple-bell-05.mp3"},{"id":"sfxmint-tension-drone-01","legacy":null,"title":"Dark Wide Tension Drone 01","user":"SFXMint","page":"https://sfxmint.com/sounds/tension-drone-01","src":"sfxmint.com","origFile":"sfxmint-tension-drone-01.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["ambient","drone","siphon-pits","sub-bass","tension","voth"],"note":"Wide dark tension drone for murky stagnant swampland and sulfur pits.","duration":14.59,"file":"previews/sfxmint-tension-drone-01.mp3"},{"id":"sfxmint-trap-steel-spike-scrape-01","legacy":null,"title":"Trap Steel Spike Scrape 01","user":"SFXMint","page":"https://sfxmint.com/sounds/steel-spike-scrape-01","src":"sfxmint.com","origFile":"sfxmint-trap-steel-spike-scrape-01.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.tool","tags":["hazard","pit","punji","spike","spring","trap"],"note":"Sharp metal spike springing for punji pits and native defensive perimeter traps.","duration":2.12,"file":"previews/sfxmint-trap-steel-spike-scrape-01.mp3"},{"id":"sfxmint-underground-earth-rumble-03","legacy":null,"title":"Underground Earth Rumble 03","user":"SFXMint","page":"https://sfxmint.com/sounds/earth-rumble-03","src":"sfxmint.com","origFile":"sfxmint-underground-earth-rumble-03.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.element","tags":["downdraft","gale","massif","rumble","stalker-gate","tectonic"],"note":"Sub-audible low-frequency tectonic mass vibration echoing through Stalker Massif graben defiles.","duration":3.3,"file":"previews/sfxmint-underground-earth-rumble-03.mp3"},{"id":"sfxmint-underground-flood-rush-10","legacy":null,"title":"Underground Flood Water Rush 10","user":"SFXMint","page":"https://sfxmint.com/sounds/flood-water-rush-10","src":"sfxmint.com","origFile":"sfxmint-underground-flood-rush-10.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.element","tags":["fissure","ponor","region-101","swallow-sink","underground","waterfall"],"note":"Violent acoustic signature of rushing water plunging into subterranean basalt karst fissures.","duration":9.45,"file":"previews/sfxmint-underground-flood-rush-10.mp3"},{"id":"sfxmint-volcanic-earth-rumble-05","legacy":null,"title":"Volcanic Earth Rumble 05","user":"SFXMint","page":"https://sfxmint.com/sounds/earth-rumble-05","src":"sfxmint.com","origFile":"sfxmint-volcanic-earth-rumble-05.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.element","tags":["arachnoid","fissure","graben","rumble","tectonic","volcanic"],"note":"Subterranean tectonic settling groans and deep degassing hum from radial fissure dike swarms.","duration":6.2,"file":"previews/sfxmint-volcanic-earth-rumble-05.mp3"},{"id":"sfxmint-war-drum-01","legacy":null,"title":"Steady Marching War Drum 01","user":"SFXMint","page":"https://sfxmint.com/sounds/war-drum-01","src":"sfxmint.com","origFile":"sfxmint-war-drum-01.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.combat","tags":["combat","drum","highlands","marching","percussion","stalker-gate"],"note":"Muffled steady marching war drum cadence for highland and mountain pass combat intensity.","duration":5.82,"file":"previews/sfxmint-war-drum-01.mp3"},{"id":"sfxmint-war-drum-04","legacy":null,"title":"Fast Tribal War Drum 04","user":"SFXMint","page":"https://sfxmint.com/sounds/war-drum-04","src":"sfxmint.com","origFile":"sfxmint-war-drum-04.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.combat","tags":["combat","drum","loom-chasms","outlands","percussion","tribal"],"note":"Fast tribal hand-drum combat rhythm for desert chasm and badland skirmishes.","duration":5.25,"file":"previews/sfxmint-war-drum-04.mp3"},{"id":"sfxmint-war-horn-02","legacy":null,"title":"Distant War Horn 02","user":"SFXMint","page":"https://sfxmint.com/sounds/war-horn-02","src":"sfxmint.com","origFile":"sfxmint-war-horn-02.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["ambient","brass","horn","necanyons","solitary","stalker-gate"],"note":"Distant desolate acoustic horn call echoing through rocky fissures.","duration":5,"file":"previews/sfxmint-war-horn-02.mp3"},{"id":"sfxmint-waterfall-stream-39","legacy":null,"title":"Small Waterfall Flowing Stream 39","user":"SFXMint","page":"https://sfxmint.com/sounds/water-stream-39","src":"sfxmint.com","origFile":"sfxmint-waterfall-stream-39.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.element","tags":["cataract","high-rift","sinter","stream","terrace","waterfall"],"note":"Rushing water cascading over silica sinter basins for the Opaline Cataract.","duration":5.55,"file":"previews/sfxmint-waterfall-stream-39.mp3"},{"id":"sfxmint-wet-slime-splat-01","legacy":null,"title":"Heavy Wet Slime Splat 01","user":"SFXMint","page":"https://sfxmint.com/sounds/cartoon-splat-01","src":"sfxmint.com","origFile":"sfxmint-wet-slime-splat-01.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.tool","tags":["flypaper","hazard","mucilage","slime","trap","viscous"],"note":"Viscous mucilage splat for sticky flypaper leaves curling over prey.","duration":2,"file":"previews/sfxmint-wet-slime-splat-01.mp3"},{"id":"sfxmint-windy-reeds-swamp-09","legacy":null,"title":"Windy Reeds Swamp Ambience 09","user":"SFXMint","page":"https://sfxmint.com/sounds/swamp-ambience-09","src":"sfxmint.com","origFile":"sfxmint-windy-reeds-swamp-09.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.bed","tags":["delta","estuary","marsh","reeds","ria-river","wind"],"note":"Rustling riverine reeds and wet salt-marsh canopy for the Double Delta estuary.","duration":8.11,"file":"previews/sfxmint-windy-reeds-swamp-09.mp3"},{"id":"sfxmint-wood-chisel-03","legacy":null,"title":"Wood Carving Chisel 03","user":"SFXMint","page":"https://sfxmint.com/sounds/chisel-03","src":"sfxmint.com","origFile":"sfxmint-wood-chisel-03.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.tool","tags":["carver","chisel","crafting","shipwrights-boatbuilders","woodwork"],"note":"Chisel gouging seasoned timber for boatbuilding and woodwork.","duration":2.49,"file":"previews/sfxmint-wood-chisel-03.mp3"},{"id":"sonniss-biohazard-creature","legacy":"sonniss-biohazard-creature","title":"Biohazard Creature Organic Texture 041","user":"BluezoneCorp","page":"https://archive.org/details/sonniss-gdc-2023-game-audio-bundle-normalized","src":"Internet Archive","origFile":"sonniss-biohazard-creature.mp3","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"raw","tags":["strange"],"note":"Sonniss GDC: wet chitinous creature movement","duration":3.05,"file":"previews/sonniss-biohazard-creature.mp3"},{"id":"sonniss-biohazard-insects","legacy":"sonniss-biohazard-insects","title":"Biohazard Organic Insect Ambience 001","user":"BluezoneCorp","page":"https://archive.org/details/sonniss-gdc-2023-game-audio-bundle-normalized","src":"Internet Archive","origFile":"sonniss-biohazard-insects.mp3","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["insect"],"note":"Sonniss GDC: close, visceral chitin swarm texture","duration":30.05,"file":"previews/sonniss-biohazard-insects.mp3"},{"id":"sonniss-camel-gargle","legacy":"sonniss-camel-gargle","title":"Camel Guttural Growl, Roar & Gargle 07","user":"Articulated Sounds","page":"https://archive.org/details/sonniss-gdc-2020-game-audio-bundle-normalized","src":"Internet Archive","origFile":"sonniss-camel-gargle.mp3","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"raw","tags":["strange"],"note":"Sonniss GDC: raw vocal-tract gargle and roar; pitch down for beasts","duration":1.3,"file":"previews/sonniss-camel-gargle.mp3"},{"id":"sonniss-forest-creak","legacy":"sonniss-forest-creak","title":"Forest Tree Wood Creaking Texture 016","user":"BluezoneCorp","page":"https://archive.org/details/sonniss-gdc-2023-game-audio-bundle-normalized","src":"Internet Archive","origFile":"sonniss-forest-creak.mp3","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["howl-bamboo","wind"],"note":"Sonniss GDC: close woody stress groan; try 0.5x","duration":2.74,"file":"previews/sonniss-forest-creak.mp3"},{"id":"sonniss-india-jungle-insects","legacy":"sonniss-india-jungle-insects","title":"Jungle insects and birds passing wide the evening (South India)","user":"Charlie Atanasyan / Faunethic","page":"https://archive.org/details/sonniss-gdc-2017-game-audio-bundle-normalized","src":"Internet Archive","origFile":"sonniss-india-jungle-insects.mp3","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["insect"],"note":"Sonniss GDC: wide evening jungle insect sweep","duration":154.01,"file":"previews/sonniss-india-jungle-insects.mp3"},{"id":"sonniss-india-rice-frogs","legacy":"sonniss-india-rice-frogs","title":"Rice field frogs and insects close, wide at night (South India)","user":"Charlie Atanasyan / Faunethic","page":"https://archive.org/details/sonniss-gdc-2017-game-audio-bundle-normalized","src":"Internet Archive","origFile":"sonniss-india-rice-frogs.mp3","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["call","flooded-forest"],"note":"Sonniss GDC: close wide-stereo amphibious night chorus","duration":124.42,"file":"previews/sonniss-india-rice-frogs.mp3"},{"id":"sonniss-mangrove-dusk","legacy":"sonniss-mangrove-dusk","title":"TROPICAL Mangrove at dusk mysterious grainy atmosphere","user":"Articulated Sounds","page":"https://archive.org/details/sonniss-gdc-2017-game-audio-bundle-normalized","src":"Internet Archive","origFile":"sonniss-mangrove-dusk.mp3","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.bed","tags":["dusk","hyperjungle","hyperjungle-s"],"note":"Sonniss GDC: dense, grainy mangrove dusk atmosphere","duration":199.42,"file":"previews/sonniss-mangrove-dusk.mp3"},{"id":"sonniss-night-creature","legacy":"sonniss-night-creature","title":"Alien Planet Night Creature Ambience (BC0247_036)","user":"BlueZone","page":"https://archive.org/details/sonniss-gdc-2019-game-audio-bundle-normalized","src":"Internet Archive","origFile":"sonniss-night-creature.mp3","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"raw","tags":["strange"],"note":"Sonniss GDC: alien nocturnal creature calls","duration":55.82,"file":"previews/sonniss-night-creature.mp3"},{"id":"sonniss-rainforest-morning","legacy":"sonniss-rainforest-morning","title":"TROPICAL Rainforest morning sheltered fresh woods under the canopy","user":"Articulated Sounds","page":"https://archive.org/details/sonniss-gdc-2017-game-audio-bundle-normalized","src":"Internet Archive","origFile":"sonniss-rainforest-morning.mp3","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.bed","tags":["day","hyperjungle","hyperjungle-s"],"note":"Sonniss GDC: sheltered fresh woods under the canopy","duration":107.28,"file":"previews/sonniss-rainforest-morning.mp3"},{"id":"sonniss-rainforest-night","legacy":"sonniss-rainforest-night","title":"TROPICAL Rainforest night sleep with soft sparse bird calls","user":"Articulated Sounds","page":"https://archive.org/details/sonniss-gdc-2017-game-audio-bundle-normalized","src":"Internet Archive","origFile":"sonniss-rainforest-night.mp3","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.bed","tags":["hyperjungle","hyperjungle-n","quiet"],"note":"Sonniss GDC: quiet nocturnal forest with sparse calls","duration":74.76,"file":"previews/sonniss-rainforest-night.mp3"},{"id":"sonniss-ringing-tree","legacy":"sonniss-ringing-tree","title":"Wind Sculpture: Raw Ringing Tree 01","user":"344 Audio","page":"https://archive.org/details/sonniss-gdc-2023-game-audio-bundle-normalized","src":"Internet Archive","origFile":"sonniss-ringing-tree.mp3","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["howl-bamboo","wind"],"note":"Sonniss GDC: resonant Aeolian pipe-tree drone; pair with culms","duration":180.05,"file":"previews/sonniss-ringing-tree.mp3"},{"id":"sonniss-rio-monkeys","legacy":"sonniss-rio-monkeys","title":"Rio de Janeiro Subtropical Birds & Monkeys Ambience","user":"Monte Sound","page":"https://archive.org/details/sonniss-gdc-2016-game-audio-bundle-normalized","src":"Internet Archive","origFile":"sonniss-rio-monkeys.mp3","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["howl","primate"],"note":"Sonniss GDC: distant canopy primate calls","duration":178.42,"file":"previews/sonniss-rio-monkeys.mp3"},{"id":"sonniss-rwanda-crickets","legacy":"sonniss-rwanda-crickets","title":"Rwanda Night Crickets Ambience","user":"Monte Sound","page":"https://archive.org/details/sonniss-gdc-2016-game-audio-bundle-normalized","src":"Internet Archive","origFile":"sonniss-rwanda-crickets.mp3","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["hyperjungle","hyperjungle-savage","insect"],"note":"Sonniss GDC: dense Rwandan night cricket pulse","duration":190.2,"file":"previews/sonniss-rwanda-crickets.mp3"},{"id":"sonniss-thailand-cicadas","legacy":"sonniss-thailand-cicadas","title":"Forest cicadas, insects and birds at night (Thailand)","user":"Charlie Atanasyan / Faunethic","page":"https://archive.org/details/sonniss-gdc-2017-game-audio-bundle-normalized","src":"Internet Archive","origFile":"sonniss-thailand-cicadas.mp3","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["insect"],"note":"Sonniss GDC: wide nocturnal Thai cicada & insect wall","duration":174.53,"file":"previews/sonniss-thailand-cicadas.mp3"},{"id":"sonniss-thailand-rain","legacy":"sonniss-thailand-rain","title":"Rain in forest the day (Thailand)","user":"Charlie Atanasyan / Faunethic","page":"https://archive.org/details/sonniss-gdc-2017-game-audio-bundle-normalized","src":"Internet Archive","origFile":"sonniss-thailand-rain.mp3","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.bed","tags":["hyperjungle","hyperjungle-s","rain"],"note":"Sonniss GDC: steady tropical canopy rainfall","duration":65.93,"file":"previews/sonniss-thailand-rain.mp3"},{"id":"sonniss-wetland-frogs","legacy":"sonniss-wetland-frogs","title":"TROPICAL Wetland swamp evening foaming frog dusk chorus","user":"Articulated Sounds","page":"https://archive.org/details/sonniss-gdc-2017-game-audio-bundle-normalized","src":"Internet Archive","origFile":"sonniss-wetland-frogs.mp3","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["call","flooded-forest"],"note":"Sonniss GDC: bubbling, foaming swamp frog dusk chorus","duration":140.5,"file":"previews/sonniss-wetland-frogs.mp3"},{"id":"sonniss-whistling-wind","legacy":"sonniss-whistling-wind","title":"Strange Whistling Wind Moan (Argentina)","user":"Articulated Sounds","page":"https://archive.org/details/sonniss-gdc-2020-game-audio-bundle-normalized","src":"Internet Archive","origFile":"sonniss-whistling-wind.mp3","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["howl-bamboo","wind"],"note":"Sonniss GDC: pitched whistling air moan","duration":74.93,"file":"previews/sonniss-whistling-wind.mp3"},{"id":"soundopedia-cave-water-echo-ambience","legacy":null,"title":"Cave Water Echo Ambience","user":"Soundopedia","page":"https://soundopedia.com/sounds/1774202592111","src":"Soundopedia","origFile":"soundopedia-cave-water-echo-ambience.mp3","license":"rf-soundopedia","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["cave","echo","karst","region-101","subterranean","vault"],"note":"Echoing water drops and subterranean resonance in dark volcanic karst swallow vaults.","duration":16.74,"file":"previews/soundopedia-cave-water-echo-ambience.mp3"},{"id":"soundopedia-continuous-thunder-lightning","legacy":null,"title":"Continuous Thunder and Lightning Storm Sound","user":"Soundopedia","page":"https://soundopedia.com/sounds/1774202591859","src":"Soundopedia","origFile":"soundopedia-continuous-thunder-lightning.mp3","license":"rf-soundopedia","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["lightning","rain","storm","thunder","weather"],"note":"Rolling thunderclaps and ambient electrical storm rumble for storm weather state.","duration":128.88,"file":"previews/soundopedia-continuous-thunder-lightning.mp3"},{"id":"soundopedia-gong-continuous-beating","legacy":null,"title":"Continuous Gong Beating Sound","user":"Soundopedia","page":"https://soundopedia.com/sounds/1774202591881","src":"Soundopedia","origFile":"soundopedia-gong-continuous-beating.mp3","license":"rf-soundopedia","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["ceremony","cultural","gong","izani","procession","temple-priests"],"note":"Rhythmic bronze gong beating for temple processions and imperial court convocations.","duration":34.95,"file":"previews/soundopedia-gong-continuous-beating.mp3"},{"id":"soundopedia-gong-strike-resonance","legacy":null,"title":"Gong Strike Resonating Sound","user":"Soundopedia","page":"https://soundopedia.com/sounds/1774202591869","src":"Soundopedia","origFile":"soundopedia-gong-strike-resonance.mp3","license":"rf-soundopedia","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["cultural","gong","izani","monks-lay-brothers","resonance","temple","temple-priests"],"note":"Deep ceremonial bronze gong strike with long overtone decay.","duration":6.94,"file":"previews/soundopedia-gong-strike-resonance.mp3"},{"id":"soundopedia-hammer-nail-timber","legacy":null,"title":"Heavy Manual Hammer Blow Driving Iron Nail Into Timber","user":"Soundopedia","page":"https://soundopedia.com/sounds/1774202592396","src":"Soundopedia","origFile":"soundopedia-hammer-nail-timber.mp3","license":"rf-soundopedia","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.tool","tags":["carpenter","crafting","hammer","nail","shipwrights-boatbuilders","timber"],"note":"Solid framing hammer driving iron spike into seasoned framing beam.","duration":1.83,"file":"previews/soundopedia-hammer-nail-timber.mp3"},{"id":"soundopedia-metal-thali-wooden-rod","legacy":null,"title":"Metal Thali Struck with Wooden Rod Sound","user":"Soundopedia","page":"https://soundopedia.com/sounds/1774202591995","src":"Soundopedia","origFile":"soundopedia-metal-thali-wooden-rod.mp3","license":"rf-soundopedia","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.tool","tags":["alarm","foley","gong","metal","shrine-keepers","town-guard"],"note":"Sharp metal disc strike sounding curfew or gathering alert in village watch.","duration":11.38,"file":"previews/soundopedia-metal-thali-wooden-rod.mp3"},{"id":"soundopedia-parrot-chirping","legacy":null,"title":"Parrot chirping on rooftop","user":"Soundopedia","page":"https://soundopedia.com/sounds/parrot-chirping-on-rooftop","src":"Soundopedia","origFile":"soundopedia-parrot-chirping.mp3","license":"rf-soundopedia","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["bird","parrot"],"note":"lively parrot chirps and whistles","duration":19.25,"file":"previews/soundopedia-parrot-chirping.mp3"},{"id":"soundopedia-puja-bell-conch-damru","legacy":null,"title":"Puja Ritual with Bell Conch and Damru","user":"Soundopedia","page":"https://soundopedia.com/sounds/1774202591902","src":"Soundopedia","origFile":"soundopedia-puja-bell-conch-damru.mp3","license":"rf-soundopedia","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["bell","conch","cultural","damru","eternian","monks-of-history","ritual","temple-priests"],"note":"Sacred temple ritual acoustic with brass bell, conch horn call, and rhythm drum.","duration":186.86,"file":"previews/soundopedia-puja-bell-conch-damru.mp3"},{"id":"soundopedia-sauna-water-sizzling-rocks","legacy":null,"title":"Water Sizzling on Hot Volcanic Rocks","user":"Soundopedia","page":"https://soundopedia.com/sounds/1774202592493","src":"Soundopedia","origFile":"soundopedia-sauna-water-sizzling-rocks.mp3","license":"rf-soundopedia","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["fissure","hazard","heat","sizzle","steam","vent"],"note":"Aggressive steam sizzle for water dropping into volcanic vents and thermal hazards.","duration":12.82,"file":"previews/soundopedia-sauna-water-sizzling-rocks.mp3"},{"id":"soundopedia-water-bubble-ambience","legacy":null,"title":"Geothermal Water Bubble Ambience","user":"Soundopedia","page":"https://soundopedia.com/sounds/1774202592115","src":"Soundopedia","origFile":"soundopedia-water-bubble-ambience.mp3","license":"rf-soundopedia","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["boiling","bubble","conduit","geothermal","siphon-pits"],"note":"Continuous low-frequency boiling conduits and hydrothermal gas venting for Siphon Pits.","duration":20.95,"file":"previews/soundopedia-water-bubble-ambience.mp3"},{"id":"wmc-bat-feeding-buzz","legacy":"wmc-bat-feeding-buzz","title":"Bat feeding buzz, slowed to 1/10 speed (Pennsylvania)","user":"Kaldari","page":"https://commons.wikimedia.org/wiki/File:Bat_feeding_buzz.wav","src":"Wikimedia Commons","origFile":"wmc-bat-feeding-buzz.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.creature","tags":["bat","feeding-buzz"],"note":"a bat's feeding buzz at 1/10 speed; a rising rattle that could be a predator closing","duration":7.053,"file":"previews/wmc-bat-feeding-buzz.mp3"},{"id":"wmc-cicada-orni","legacy":"wmc-cicada-orni","title":"Cicada orni singing (Herault, France)","user":"DavidDelon","page":"https://commons.wikimedia.org/wiki/File:Cicada_orni.ogg","src":"Wikimedia Commons","origFile":"wmc-cicada-orni.mp3","license":"pd-author","lic":"Public domain","credit":"","share":true,"category":"amb.element","tags":["cicada-orni","insect"],"note":"Mediterranean cicada's rapid ticking song; 0.5x gives a mechanical clatter","duration":63.504,"file":"previews/wmc-cicada-orni.mp3"},{"id":"wmc-cicadas-in-greece","legacy":null,"title":"Cicadas in Greece","user":"Channel R","page":"https://commons.wikimedia.org/wiki/File:Cicadas_in_Greece.ogg","src":"Wikimedia Commons","origFile":"wmc-cicadas-in-greece.ogg","license":"pd-author","lic":"Public domain","credit":"","share":true,"category":"amb.element","tags":["cicada","day","insect","mediterranean"],"note":"Mediterranean cicada chorus","duration":27.84,"file":"previews/wmc-cicadas-in-greece.mp3"},{"id":"wmc-finnish-bush-crickets","legacy":"wmc-finnish-bush-crickets","title":"Bush-crickets stridulating (Southern Finland)","user":"Mysid","page":"https://commons.wikimedia.org/wiki/File:Grasshoppers.ogg","src":"Wikimedia Commons","origFile":"wmc-finnish-bush-crickets.ogg","license":"pd-author","lic":"Public domain","credit":"","share":true,"category":"amb.element","tags":["bush-crickets","insect"],"note":"Finnish bush-crickets stridulating with jackdaws behind; cut the bell","duration":17.08,"file":"previews/wmc-finnish-bush-crickets.mp3"},{"id":"wmc-hoary-bat-chirps","legacy":"wmc-hoary-bat-chirps","title":"Hoary bat echolocation chirps, slowed to 1/10 speed (Pennsylvania)","user":"Kaldari","page":"https://commons.wikimedia.org/wiki/File:Hoary_bat_chirp_recording.wav","src":"Wikimedia Commons","origFile":"wmc-hoary-bat-chirps.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.creature","tags":["bat","hoary-bat"],"note":"hoary bat chirps at 1/10 speed; bird-like sweeps, pitch down for sonar of something big","duration":25.078,"file":"previews/wmc-hoary-bat-chirps.mp3"},{"id":"wmc-nz-cicada-in-hand","legacy":"wmc-nz-cicada-in-hand","title":"Chorus cicada distress buzz held in hand (New Zealand)","user":"Richard001","page":"https://commons.wikimedia.org/wiki/File:New_Zealand_Cicada_held_in_hand-audio.ogg","src":"Wikimedia Commons","origFile":"wmc-nz-cicada-in-hand.mp3","license":"pd-author","lic":"Public domain","credit":"","share":true,"category":"raw","tags":["cicada-distress","giant-insect","insect"],"note":"a cicada's distress buzz held in the hand; pitch down 2 octaves for a cornered giant","duration":11.233,"file":"previews/wmc-nz-cicada-in-hand.mp3"},{"id":"wmc-sound-of-singing-bowl","legacy":null,"title":"Tibetan Singing Bowl Resonance","user":"Valera N. Trubin","page":"https://commons.wikimedia.org/wiki/File:The_sound_of_a_singing_bowl.wav","src":"Wikimedia Commons","origFile":"wmc-sound-of-singing-bowl.wav","license":"cc-by-4.0","lic":"CC BY 4.0: credit the recordist","credit":"\"Tibetan Singing Bowl Resonance\" by Valera N. Trubin, https://commons.wikimedia.org/wiki/File:The_sound_of_a_singing_bowl.wav, CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/)","share":true,"category":"music.ambient","tags":["harmonic","meditation","monks-of-history","resonance","screamers","singing-bowl"],"note":"Sustained pure brass singing bowl tone with rich oscillating harmonics for Longsong rituals and Screamer spires.","duration":27.6,"file":"previews/wmc-sound-of-singing-bowl.mp3"},{"id":"wmc-yannick-dauby-bats-echolocation","legacy":null,"title":"Bats echolocation","user":"Yannick Dauby","page":"https://commons.wikimedia.org/wiki/File:Yannick_Dauby_-_Bats_echolocation_(CC_by).ogg","src":"Wikimedia Commons","origFile":"wmc-yannick-dauby-bats-echolocation.ogg","license":"cc-by-2.5","lic":"CC BY 2.5: credit the recordist","credit":"\"Bats echolocation\" by Yannick Dauby, https://commons.wikimedia.org/wiki/File:Yannick_Dauby_-_Bats_echolocation_(CC_by).ogg, CC BY 2.5 (https://creativecommons.org/licenses/by/2.5/)","share":true,"category":"sfx.creature","tags":["bat","echolocation"],"note":"bat echolocation, audible; good for a swarm","duration":55.41,"file":"previews/wmc-yannick-dauby-bats-echolocation.mp3"},{"id":"adobe-production-element-title-transition-swell-01","legacy":null,"title":"Cinematic Transition Swell Riser 01","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html","src":"helpx.adobe.com","origFile":"adobe-production-element-title-transition-swell-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["transition","riser","swell","cinematic","escalation"],"note":"Massive cinematic orchestral and synth swell riser for bridging exploration to high-threat combat.","duration":8.56,"file":"previews/adobe-production-element-title-transition-swell-01.wav"},{"id":"adobe-production-element-title-transition-swell-02","legacy":null,"title":"Snappy Tension Swell Riser 02","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html","src":"helpx.adobe.com","origFile":"adobe-production-element-title-transition-swell-02.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["transition","riser","swell","fast","tension"],"note":"Fast 3-second tension swell riser leading cleanly into a measure downbeat.","duration":2.73,"file":"previews/adobe-production-element-title-transition-swell-02.wav"},{"id":"adobe-production-element-title-transition-swell-04","legacy":null,"title":"Atmospheric Ominous Swell 04","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html","src":"helpx.adobe.com","origFile":"adobe-production-element-title-transition-swell-04.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["transition","riser","swell","ominous","drone"],"note":"Dark atmospheric tonal swell for building tension before danger state.","duration":6.48,"file":"previews/adobe-production-element-title-transition-swell-04.wav"},{"id":"adobe-production-element-title-transition-ascend-01","legacy":null,"title":"Pitch Ascend Transition Riser 01","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html","src":"helpx.adobe.com","origFile":"adobe-production-element-title-transition-ascend-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["transition","riser","ascend","pitch-sweep"],"note":"Rising frequency sweep and tonal crescendo for immediate combat alerts.","duration":1.7,"file":"previews/adobe-production-element-title-transition-ascend-01.wav"},{"id":"adobe-production-element-title-transition-ascend-02","legacy":null,"title":"Pitch Ascend Transition Riser 02","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html","src":"helpx.adobe.com","origFile":"adobe-production-element-title-transition-ascend-02.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["transition","riser","ascend","energy"],"note":"Rapid energetic ascend riser for high-stakes encounters.","duration":1.47,"file":"previews/adobe-production-element-title-transition-ascend-02.wav"},{"id":"adobe-production-element-title-transition-metallic-swell-01","legacy":null,"title":"Metallic Shimmer Swell 01","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html","src":"helpx.adobe.com","origFile":"adobe-production-element-title-transition-metallic-swell-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["transition","swell","metallic","alien","shimmer"],"note":"Resonant metallic bowed texture swelling into a crystal peak.","duration":3.6,"file":"previews/adobe-production-element-title-transition-metallic-swell-01.wav"},{"id":"adobe-production-element-title-transition-bell-swell-01","legacy":null,"title":"Mystic Bell Chime Swell 01","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html","src":"helpx.adobe.com","origFile":"adobe-production-element-title-transition-bell-swell-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["transition","swell","bell","mystic","chime"],"note":"Atmospheric chiming bell swell for ancient ruins or shrine transitions.","duration":2.63,"file":"previews/adobe-production-element-title-transition-bell-swell-01.wav"},{"id":"adobe-production-element-title-transition-stab-dark-long-01","legacy":null,"title":"Titan Braam Impact Stinger 01","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html","src":"helpx.adobe.com","origFile":"adobe-production-element-title-transition-stab-dark-long-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["transition","stinger","braam","impact","sub-bass","dark"],"note":"Deep guttural brass-and-synth braam hit with prolonged sub-bass tail for sudden enemy encounters.","duration":15.27,"file":"previews/adobe-production-element-title-transition-stab-dark-long-01.wav"},{"id":"adobe-production-element-title-transition-stab-dark-long-02","legacy":null,"title":"Heavy Dark Drone Stinger 02","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html","src":"helpx.adobe.com","origFile":"adobe-production-element-title-transition-stab-dark-long-02.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["transition","stinger","braam","heavy","dark"],"note":"Massive low-end impact hit with decaying distortion wash.","duration":14.91,"file":"previews/adobe-production-element-title-transition-stab-dark-long-02.wav"},{"id":"adobe-production-element-title-transition-metallic-blast-01","legacy":null,"title":"Metallic Blast Impact Stinger 01","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html","src":"helpx.adobe.com","origFile":"adobe-production-element-title-transition-metallic-blast-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["transition","impact","metallic","blast","hit"],"note":"Punchy metallic impact transient followed by reverb tail.","duration":2.06,"file":"previews/adobe-production-element-title-transition-metallic-blast-01.wav"},{"id":"adobe-production-element-title-transition-hit-impact-short-01","legacy":null,"title":"Sub Drop Impact Hit 01","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html","src":"helpx.adobe.com","origFile":"adobe-production-element-title-transition-hit-impact-short-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["transition","impact","sub-drop","punch","short"],"note":"Fast sub-frequency kick impact for downbeat synchronization.","duration":2.25,"file":"previews/adobe-production-element-title-transition-hit-impact-short-01.wav"},{"id":"adobe-production-element-title-transition-hit-impact-short-04","legacy":null,"title":"Tight Percussive Downbeat Hit 04","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html","src":"helpx.adobe.com","origFile":"adobe-production-element-title-transition-hit-impact-short-04.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["transition","impact","transient","downbeat"],"note":"Crisp transient punch to lock directly onto the first beat of combat.","duration":1.35,"file":"previews/adobe-production-element-title-transition-hit-impact-short-04.wav"},{"id":"adobe-production-element-title-transition-descend-01","legacy":null,"title":"Tension Release Descend 01","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html","src":"helpx.adobe.com","origFile":"adobe-production-element-title-transition-descend-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["transition","descend","wind-down","release"],"note":"Descending pitch and filter sweep for combat exit and return to exploration.","duration":2.91,"file":"previews/adobe-production-element-title-transition-descend-01.wav"},{"id":"adobe-production-element-title-transition-spin-down-descend-01","legacy":null,"title":"Tape Spin-Down Wind-Down 01","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html","src":"helpx.adobe.com","origFile":"adobe-production-element-title-transition-spin-down-descend-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["transition","spin-down","wind-down","tape-stop"],"note":"Mechanical tape-stop and power-down deceleration stinger.","duration":1.53,"file":"previews/adobe-production-element-title-transition-spin-down-descend-01.wav"},{"id":"music-ancient-valley-toxic-relics-10min","legacy":null,"title":"Ancient Valley Relics & Toxic Lake (10-Minute Epic Bed)","user":"Krator Expedition Audio","page":"https://krator.internal/audio/ancient-valley","src":"krator.internal","origFile":"music-ancient-valley-toxic-relics-10min.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["ancient","toxic-lake","relics","ambient","major-bed","10-minute","epic"],"note":"Expansive 10-minute long-form ambient exploration bed with evolving modular synth textures and distant subterranean reverberations.","duration":600,"file":"previews/music-ancient-valley-toxic-relics-10min.wav"},{"id":"music-hyperjungle-sound-board-loop-60s","legacy":null,"title":"Hyperjungle Biosphere Ambience Bed (60s Loop)","user":"Krator Expedition Audio","page":"https://krator.internal/audio/hyperjungle","src":"krator.internal","origFile":"music-hyperjungle-sound-board-loop-60s.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["hyperjungle","canopy","loop","fauna","60s","bed"],"note":"Pristine 60-second seamless loop combining tropical canopy calls, bat echolocation, and Amazonian frogs.","duration":60,"file":"previews/music-hyperjungle-sound-board-loop-60s.wav"},{"id":"adobe-weapon-sword-hits-sword-01","legacy":null,"title":"High-Velocity Katana Parrying Clash 01","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#adobe-weapon-sword-hits-sword-01","src":"helpx.adobe.com","origFile":"adobe-weapon-sword-hits-sword-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","weapon","sword","clash","parry","metal","blade"],"note":"Crisp high-speed steel parry clash between two tempered blade edges.","duration":0.98,"file":"previews/adobe-weapon-sword-hits-sword-01.wav"},{"id":"adobe-weapon-sword-hits-sword-02","legacy":null,"title":"Heavy Broadsword Blade Cross 02","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#adobe-weapon-sword-hits-sword-02","src":"helpx.adobe.com","origFile":"adobe-weapon-sword-hits-sword-02.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","weapon","sword","blade-cross","steel","lock"],"note":"Resonant heavy sword-on-sword strike with sliding friction resonance.","duration":0.66,"file":"previews/adobe-weapon-sword-hits-sword-02.wav"},{"id":"adobe-weapon-armor-hit-02","legacy":null,"title":"Kinetic Armor Plate Deflection 02","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#adobe-weapon-armor-hit-02","src":"helpx.adobe.com","origFile":"adobe-weapon-armor-hit-02.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","weapon","armor","hit","deflection","plate"],"note":"Heavy kinetic projectile or weapon ricochet deflecting off hardened armor plating.","duration":0.43,"file":"previews/adobe-weapon-armor-hit-02.wav"},{"id":"adobe-weapon-staff-hit-body-fast-01","legacy":null,"title":"Martial Arts Quarterstaff Blunt Impact 01","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#adobe-weapon-staff-hit-body-fast-01","src":"helpx.adobe.com","origFile":"adobe-weapon-staff-hit-body-fast-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","weapon","staff","blunt","impact","foley","body-hit"],"note":"Fast wooden staff blunt strike landing solidly against heavy padded cloth armor.","duration":0.27,"file":"previews/adobe-weapon-staff-hit-body-fast-01.wav"},{"id":"adobe-explosion-demolition-large-deep-powerful-blast-01","legacy":null,"title":"Seismic Demolition Concussion Blast 01","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#adobe-explosion-demolition-large-deep-powerful-blast-01","src":"helpx.adobe.com","origFile":"adobe-explosion-demolition-large-deep-powerful-blast-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","explosion","blast","demolition","sub-bass","heavy","concussion"],"note":"Colossal seismic high-yield detonation with prolonged deep earth rumble tail.","duration":9.5,"file":"previews/adobe-explosion-demolition-large-deep-powerful-blast-01.wav"},{"id":"adobe-explosion-c4-close-01","legacy":null,"title":"Tactical C-4 Breach Impact 01","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#adobe-explosion-c4-close-01","src":"helpx.adobe.com","origFile":"adobe-explosion-c4-close-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","explosion","c4","breach","close","shockwave"],"note":"Sharp high-pressure explosive breach crack followed by immediate acoustic shockwave.","duration":3.03,"file":"previews/adobe-explosion-c4-close-01.wav"},{"id":"adobe-explosion-cannon-fire-multiple-01","legacy":null,"title":"Triple Heavy Artillery Barrage 01","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#adobe-explosion-cannon-fire-multiple-01","src":"helpx.adobe.com","origFile":"adobe-explosion-cannon-fire-multiple-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","explosion","cannon","artillery","barrage","multiple"],"note":"Staggered three-round heavy artillery salvo echoing across open wasteland canyons.","duration":3.08,"file":"previews/adobe-explosion-cannon-fire-multiple-01.wav"},{"id":"adobe-horror-dragon-breathe-01","legacy":null,"title":"Incendiary Wyrm Exhalation 01","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#adobe-horror-dragon-breathe-01","src":"helpx.adobe.com","origFile":"adobe-horror-dragon-breathe-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["combat","creature","breathe","hiss","dragon","wyrm","heat"],"note":"Hissing pressurized exhalation preceding an incendiary plasma stream.","duration":1.44,"file":"previews/adobe-horror-dragon-breathe-01.wav"},{"id":"adobe-horror-demon-hissing-01","legacy":null,"title":"Chitinous Parasite Aggro Hiss 01","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#adobe-horror-demon-hissing-01","src":"helpx.adobe.com","origFile":"adobe-horror-demon-hissing-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["combat","creature","hiss","parasite","chitinous","swarm"],"note":"Aggressive venomous hiss of swarming subterranean crawler brood.","duration":5.03,"file":"previews/adobe-horror-demon-hissing-01.wav"},{"id":"adobe-production-element-title-transition-blast-energy-01","legacy":null,"title":"Overcharged Energy Blaster Discharge 01","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#adobe-production-element-title-transition-blast-energy-01","src":"helpx.adobe.com","origFile":"adobe-production-element-title-transition-blast-energy-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","energy","blaster","plasma","discharge","sci-fi"],"note":"High-energy capacitor discharge beam with sizzling ionized plasma decay.","duration":2.02,"file":"previews/adobe-production-element-title-transition-blast-energy-01.wav"},{"id":"adobe-production-element-title-transition-blast-energy-03","legacy":null,"title":"Heavy Plasma Cannon Blast 03","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#adobe-production-element-title-transition-blast-energy-03","src":"helpx.adobe.com","origFile":"adobe-production-element-title-transition-blast-energy-03.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","energy","cannon","plasma","heavy","beam"],"note":"Dense sonic punch followed by expanding magnetic field hum.","duration":2.68,"file":"previews/adobe-production-element-title-transition-blast-energy-03.wav"},{"id":"adobe-production-element-title-transition-blast-pulse-01","legacy":null,"title":"Warp Pulse Burst Discharge 01","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#adobe-production-element-title-transition-blast-pulse-01","src":"helpx.adobe.com","origFile":"adobe-production-element-title-transition-blast-pulse-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","pulse","warp","blaster","burst","discharge","laser"],"note":"Rapid dual-cycle warp pulse burst with descending pitch signature.","duration":3.86,"file":"previews/adobe-production-element-title-transition-blast-pulse-01.wav"},{"id":"adobe-production-element-title-transition-blast-pulse-04","legacy":null,"title":"High-Frequency Blaster Pulse 04","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#adobe-production-element-title-transition-blast-pulse-04","src":"helpx.adobe.com","origFile":"adobe-production-element-title-transition-blast-pulse-04.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","pulse","blaster","laser","high-frequency","burst"],"note":"Snap-transient pulsed blaster bolt for rapid fire skirmishes.","duration":8.3,"file":"previews/adobe-production-element-title-transition-blast-pulse-04.wav"},{"id":"adobe-production-element-title-transition-laser-horn-01","legacy":null,"title":"Cybernetic Laser War Horn 01","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#adobe-production-element-title-transition-laser-horn-01","src":"helpx.adobe.com","origFile":"adobe-production-element-title-transition-laser-horn-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","horn","laser","war-horn","cybernetic","alert","boss"],"note":"Massive brass-modeled synthesizer laser horn signaling titan unit deployment.","duration":4.8,"file":"previews/adobe-production-element-title-transition-laser-horn-01.wav"},{"id":"adobe-production-element-title-transition-laser-distorted-01","legacy":null,"title":"Heavy Distorted Railgun Beam 01","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#adobe-production-element-title-transition-laser-distorted-01","src":"helpx.adobe.com","origFile":"adobe-production-element-title-transition-laser-distorted-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","laser","railgun","distorted","beam","shockwave"],"note":"Overdriven particle accelerator beam ripping through atmospheric medium.","duration":3.9,"file":"previews/adobe-production-element-title-transition-laser-distorted-01.wav"},{"id":"adobe-production-element-title-transition-feedback-blast-01","legacy":null,"title":"EMP Feedback Concussion Shockwave 01","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#adobe-production-element-title-transition-feedback-blast-01","src":"helpx.adobe.com","origFile":"adobe-production-element-title-transition-feedback-blast-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","emp","shockwave","feedback","blast","electronics"],"note":"Electromagnetic feedback surge overloading shields and energy conduits.","duration":3.5,"file":"previews/adobe-production-element-title-transition-feedback-blast-01.wav"},{"id":"adobe-production-element-title-transition-electrical-surge-01","legacy":null,"title":"Arc Generator Electrical Surge 01","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#adobe-production-element-title-transition-electrical-surge-01","src":"helpx.adobe.com","origFile":"adobe-production-element-title-transition-electrical-surge-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","electrical","surge","lightning","arc","shock"],"note":"Violent high-voltage electrical arcing across metallic superstructure.","duration":2.18,"file":"previews/adobe-production-element-title-transition-electrical-surge-01.wav"},{"id":"adobe-production-element-title-transition-whoosh-alarm-01","legacy":null,"title":"Intruder Threat Alarm Whoosh 01","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#adobe-production-element-title-transition-whoosh-alarm-01","src":"helpx.adobe.com","origFile":"adobe-production-element-title-transition-whoosh-alarm-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","alarm","whoosh","siren","alert","transition"],"note":"Doppler-shifted alarm whoosh signaling perimeter breach or combat escalation.","duration":2.07,"file":"previews/adobe-production-element-title-transition-whoosh-alarm-01.wav"},{"id":"adobe-production-element-title-transition-demonic-01","legacy":null,"title":"Dark Malice Combat Stinger 01","user":"Adobe Systems Incorporated","page":"https://helpx.adobe.com/audition/using/sound-effects-music-loop-files.html#adobe-production-element-title-transition-demonic-01","src":"helpx.adobe.com","origFile":"adobe-production-element-title-transition-demonic-01.wav","license":"rf-adobe","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","stinger","demonic","dark","threat","transition"],"note":"Ominous atonal cluster hit and distorted vocal resonance for elite hostile encounters.","duration":4.48,"file":"previews/adobe-production-element-title-transition-demonic-01.wav"},{"id":"pixabay-arabic-oud-melodic-motif","legacy":null,"title":"Arabic Oud Melodic Motif","user":"Pixabay Artist 44231991","page":"https://pixabay.com","src":"pixabay.com","origFile":"44231991-music_fx_arabic_oud-214789.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["oud","plucked-strings","lute","melody","motif","arab","middle-eastern","bed","acoustic","traditional"],"note":"Authentic expressive acoustic Arabic oud phrases and ornamental flourishes.","duration":30.05,"file":"previews/pixabay-arabic-oud-melodic-motif.mp3"},{"id":"freesound-arabic-darbuka-riq-rhythm","legacy":null,"title":"Arabic Darbuka & Riq Rhythm Groove","user":"Freesound Community","page":"https://freesound.org","src":"Freesound","origFile":"freesound_community-arabic-rythm-74123.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.combat","tags":["darbuka","riq","percussion","drums","rhythm","groove","arab","middle-eastern","traditional","combat"],"note":"Energetic traditional Middle-Eastern rhythm featuring crisp darbuka doums and riq jingles.","duration":14.95,"file":"previews/freesound-arabic-darbuka-riq-rhythm.mp3"},{"id":"freesound-arab-ney-flute-solos","legacy":null,"title":"Arab Ney Flute Atmospheric Solos","user":"Freesound Community","page":"https://freesound.org","src":"Freesound","origFile":"freesound_community-arab-flute-67513.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["ney","flute","woodwind","melody","motif","arab","middle-eastern","bed","acoustic","atmospheric"],"note":"Haunting, breathy traditional Arab reed ney flute improvisations.","duration":23.3,"file":"previews/freesound-arab-ney-flute-solos.mp3"},{"id":"freesound-alexandria-mosque-adhan-echo","legacy":null,"title":"Alexandria Mosque Adhan (Call to Prayer Echo)","user":"Freesound Community","page":"https://freesound.org","src":"Freesound","origFile":"freesound_community-alexandria-mosque-call-to-prayer-72488.mp3","license":"cc-by-3.0","lic":"CC BY 3.0: credit the recordist","credit":"\"Alexandria Mosque Adhan (Call to Prayer Echo)\" by Freesound Community, licensed under cc-by-3.0.","share":true,"category":"sfx.voice","tags":["adhan","call-to-prayer","vocal","voice","chant","echo","arab","egyptian","middle-eastern","sacred"],"note":"Atmospheric field recording of the evening Adhan echoing across historic Alexandria minarets.","duration":53.83,"file":"previews/freesound-alexandria-mosque-adhan-echo.mp3"},{"id":"freesound-hypnotic-call-to-prayer-drone","legacy":null,"title":"Hypnotic Call to Prayer Atmospheric Drone","user":"Freesound Community","page":"https://freesound.org","src":"Freesound","origFile":"freesound_community-hypnotic-call-to-prayer-49580.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["adhan","call-to-prayer","drone","vocal","voice","hypnotic","arab","middle-eastern","bed","sacred"],"note":"Reverberant, meditative chant layered over a deep acoustic drone.","duration":183.67,"file":"previews/freesound-hypnotic-call-to-prayer-drone.mp3"},{"id":"pixabay-bazaar-souk-marketplace-ambience","legacy":null,"title":"Bazaar & Souk Marketplace Ambience","user":"Sifawin","page":"https://pixabay.com","src":"pixabay.com","origFile":"sifawin-ambiance-souk-rman-01-432714.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.bed","tags":["souk","bazaar","market","chatter","ambience","arab","north-african","moroccan","field-recording"],"note":"Lively authentic souk atmosphere with trader calls, footfall, and distant bazaar commerce.","duration":42.5,"file":"previews/pixabay-bazaar-souk-marketplace-ambience.mp3"},{"id":"freesound-ethnic-kemence-rebab-fiddle-motif","legacy":null,"title":"Ethnic Rebab / Kemençe Fiddle Motif","user":"Freesound Community","page":"https://freesound.org","src":"Freesound","origFile":"freesound_community-ethnic-violin-64897.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["rebab","kemence","violin","fiddle","strings","melody","motif","arab","middle-eastern","mediterranean"],"note":"Expressive bowed Mediterranean and Middle-Eastern fiddle microtonal ornamentation.","duration":16.7,"file":"previews/freesound-ethnic-kemence-rebab-fiddle-motif.mp3"},{"id":"pixabay-tibetan-bells-singing-bowl-meditation","legacy":null,"title":"Tibetan Bells & Singing Bowl Meditation","user":"Pixabay Artist 54789481","page":"https://pixabay.com","src":"pixabay.com","origFile":"54789481-wind-chimes-fengshui-tibetan-bells-meditation-491007.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["tibetan-bells","singing-bowl","bells","chimes","meditation","drone","tibetan","himalayan","buddhist","sacred"],"note":"Resonant Tibetan metal bells, singing bowl harmonics, and tranquil chime decays.","duration":44.06,"file":"previews/pixabay-tibetan-bells-singing-bowl-meditation.mp3"},{"id":"pixabay-overtone-throat-singing-sub-drone","legacy":null,"title":"Overtone Throat Singing & Sub-Bass Drone","user":"Tomas Herudek","page":"https://pixabay.com","src":"pixabay.com","origFile":"tomas_herudek-drone-throat-singing-amp-booms-256198.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["throat-singing","khoomei","voice","vocal","drone","sub-bass","tibetan","mongolian","shamanic","ritual"],"note":"Deep guttural Tuvan/Mongolian overtone throat singing layered with resonant ritual booms.","duration":44.33,"file":"previews/pixabay-overtone-throat-singing-sub-drone.mp3"},{"id":"pixabay-shamanic-deep-trance-frame-drum","legacy":null,"title":"Shamanic Deep Trance Frame Drum & Drone","user":"Baranova N","page":"https://pixabay.com","src":"pixabay.com","origFile":"baranova_n-shamanic-deep-trance-604343.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["shaman-drum","frame-drum","percussion","drone","trance","rhythm","shamanic","siberian","mongolian","ritual","combat"],"note":"Hypnotic repetitive shamanic frame drum heartbeat with spiritual overtone resonance.","duration":30.04,"file":"previews/pixabay-shamanic-deep-trance-frame-drum.mp3"},{"id":"pixabay-adinkra-tribal-war-drums","legacy":null,"title":"Adinkra Tribal War Drums","user":"Adinkra Audio","page":"https://pixabay.com","src":"pixabay.com","origFile":"adinkra_audio-tribal-drums-526712.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["drums","percussion","war-drum","tribal","african","west-african","rhythm","combat","battle"],"note":"Energetic traditional African tribal drum polyrhythm for combat skirmishes.","duration":16.04,"file":"previews/pixabay-adinkra-tribal-war-drums.mp3"},{"id":"pixabay-west-african-djembe-polyrhythm","legacy":null,"title":"West African Djembe Polyrhythm Loop","user":"EthnicSoundscapes","page":"https://pixabay.com","src":"pixabay.com","origFile":"ethnicsoundscapes-dejembe-beat-2-320923.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["djembe","drums","percussion","polyrhythm","african","west-african","tribal","rhythm","combat"],"note":"Authentic hand-played West African djembe cadence with slap, tone, and bass strikes.","duration":28.22,"file":"previews/pixabay-west-african-djembe-polyrhythm.mp3"},{"id":"pixabay-tribal-oriental-percussion-ensemble","legacy":null,"title":"Tribal Oriental Percussion Ensemble","user":"Fidel Fortune","page":"https://pixabay.com","src":"pixabay.com","origFile":"fidelfortune-tribal-oriental-percussion-drums-223084.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["drums","percussion","ensemble","tribal","oriental","middle-eastern","rhythm","combat","battle"],"note":"Dynamic multi-layered percussion blending frame drums, shakers, and ethnic hand drums.","duration":45.62,"file":"previews/pixabay-tribal-oriental-percussion-ensemble.mp3"},{"id":"pixabay-asiatic-bamboo-flute-koto-overture","legacy":null,"title":"Asiatic Bamboo Flute & Koto Overture","user":"DJ Art Music","page":"https://pixabay.com","src":"pixabay.com","origFile":"djartmusic-asiatic-intro_1-283723.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["shakuhachi","flute","koto","guzheng","woodwind","plucked-strings","intro","melody","japanese","chinese","asiatic"],"note":"Elegant Far-Eastern musical intro featuring emotive bamboo flute and plucked koto arpeggios.","duration":16.04,"file":"previews/pixabay-asiatic-bamboo-flute-koto-overture.mp3"},{"id":"pixabay-ninja-combat-strike-taiko-stinger","legacy":null,"title":"Ninja Combat Strike & Taiko Stinger","user":"Hinsophary010","page":"https://pixabay.com","src":"pixabay.com","origFile":"hinsophary010-ninja-action-sound-356269.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["taiko","percussion","stinger","hit","strike","ninja","japanese","combat"],"note":"Sharp martial arts hit with booming taiko decay and sword whoosh impact.","duration":8.1,"file":"previews/pixabay-ninja-combat-strike-taiko-stinger.mp3"},{"id":"pixabay-viking-gjallarhorn-battle-horn-call","legacy":null,"title":"Viking Gjallarhorn Battle Horn Call","user":"RlxMusic24","page":"https://pixabay.com","src":"pixabay.com","origFile":"rlxmusic24-relaxing-music-original-viking-attacking-battle-horn-116623.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["war-horn","gjallarhorn","brass","horn","battle-cry","viking","norse","combat","stinger"],"note":"Resonant bellowing Viking war horn reverberating across mountain valleys.","duration":5.9,"file":"previews/pixabay-viking-gjallarhorn-battle-horn-call.mp3"},{"id":"pixabay-desert-sun-mirage-thermal-drone","legacy":null,"title":"Desert Sun Mirage Thermal Drone","user":"DrmSeq","page":"https://pixabay.com","src":"pixabay.com","origFile":"drmseq-desert-sun-164212.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["drone","pad","ambient","heat","sun","mirage","desert","bed"],"note":"Shimmering heat-haze ambient drone evoking baking sun over endless dunes.","duration":45.74,"file":"previews/pixabay-desert-sun-mirage-thermal-drone.mp3"},{"id":"pixabay-endless-desert-dunes-wind-ambience","legacy":null,"title":"Endless Desert Dunes Wind Ambience","user":"Estudio Coati","page":"https://pixabay.com","src":"pixabay.com","origFile":"estudiocoati-sonido-ambiente-desierto-ambience-sound-desert-217122.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.bed","tags":["desert","dunes","wind","atmosphere","environment","ambience","field-recording"],"note":"Expansive natural outdoor desert environment recording with shifting sands and hollow breezes.","duration":202.54,"file":"previews/pixabay-endless-desert-dunes-wind-ambience.mp3"},{"id":"pixabay-desert-gale-wind-gust-1","legacy":null,"title":"Desert Gale Wind Gust I","user":"Tanwer Aman","page":"https://pixabay.com","src":"pixabay.com","origFile":"tanweraman-desert-wind-1-350398.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["wind","gale","gust","weather","desert","storm","element"],"note":"Swirling high-velocity wind gust tearing across arid rock ridges.","duration":28.81,"file":"previews/pixabay-desert-gale-wind-gust-1.mp3"},{"id":"pixabay-desert-gale-wind-gust-2","legacy":null,"title":"Desert Gale Wind Gust II","user":"Tanwer Aman","page":"https://pixabay.com","src":"pixabay.com","origFile":"tanweraman-desert-wind-2-350417.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["wind","gale","gust","weather","desert","storm","element"],"note":"Low roaring desert wind gust buffeting canyon walls.","duration":32.39,"file":"previews/pixabay-desert-gale-wind-gust-2.mp3"},{"id":"freesound-desert-night-cicadas-dune-crickets","legacy":null,"title":"Desert Night Cicadas & Dune Crickets","user":"Freesound Community","page":"https://freesound.org","src":"Freesound","origFile":"freesound_community-desert-insects-52089.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.element","tags":["cicadas","crickets","insects","night","desert","fauna","element"],"note":"Nocturnal desert insect chorus under star-filled night skies.","duration":333.48,"file":"previews/freesound-desert-night-cicadas-dune-crickets.mp3"},{"id":"pixabay-gentle-coastal-waves-lapping-sand","legacy":null,"title":"Gentle Coastal Waves Lapping on Sand","user":"Dennis H18","page":"https://pixabay.com","src":"pixabay.com","origFile":"dennish18-small-waves-onto-the-sand-143040.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["waves","water","surf","shore","sand","ocean","coast","element"],"note":"Pristine coastal water washing smoothly over sand shores.","duration":135.19,"file":"previews/pixabay-gentle-coastal-waves-lapping-sand.mp3"},{"id":"freesound-footsteps-shuffling-deep-sand","legacy":null,"title":"Footsteps Shuffling in Deep Sand","user":"Freesound Community","page":"https://freesound.org","src":"Freesound","origFile":"freesound_community-sand-step-95801.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.move","tags":["footsteps","steps","sand","foley","movement","desert"],"note":"Heavy crunching footsteps sinking into loose desert sand.","duration":8.28,"file":"previews/freesound-footsteps-shuffling-deep-sand.mp3"},{"id":"pixabay-cinematic-violin-ostinato-loop","legacy":null,"title":"Cinematic Violin Ostinato Loop","user":"Mleckert82","page":"https://pixabay.com","src":"pixabay.com","origFile":"mleckert82-violin-loop-154193.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["violin","strings","ostinato","loop","melody","motif","cinematic"],"note":"Rhythmic, driving bowed violin ostinato loop providing propulsive motion.","duration":16.09,"file":"previews/pixabay-cinematic-violin-ostinato-loop.mp3"},{"id":"freesound-violin-rapid-arpeggio-sequence","legacy":null,"title":"Violin Rapid Arpeggio Sequence","user":"Freesound Community","page":"https://freesound.org","src":"Freesound","origFile":"freesound_community-violin-sequence-15-97625.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["violin","strings","sequence","arpeggio","ostinato","classical"],"note":"Brisk classical violin arpeggiated passage across upper registers.","duration":5.98,"file":"previews/freesound-violin-rapid-arpeggio-sequence.mp3"},{"id":"freesound-frantic-staccato-violin-run","legacy":null,"title":"Frantic Staccato Violin Run","user":"Freesound Community","page":"https://freesound.org","src":"Freesound","origFile":"freesound_community-crazy-violin-89255.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.combat","tags":["violin","strings","staccato","spiccato","frantic","tension","combat"],"note":"High-speed spiccato and staccato violin bowing creating intense action suspense.","duration":9.05,"file":"previews/freesound-frantic-staccato-violin-run.mp3"},{"id":"freesound-screeching-violin-glissando-harmonic","legacy":null,"title":"Screeching Violin Glissando & Harmonic","user":"Freesound Community","page":"https://freesound.org","src":"Freesound","origFile":"freesound_community-violin-glissando-5-28370.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.combat","tags":["violin","strings","glissando","harmonic","tension","screech","stinger"],"note":"Unsettling upward and downward string glissandi producing eerie dissonant harmonics.","duration":27.92,"file":"previews/freesound-screeching-violin-glissando-harmonic.mp3"},{"id":"pixabay-dissonant-horror-violin-drone","legacy":null,"title":"Dissonant Horror Violin Drone","user":"Dragon Studio","page":"https://pixabay.com","src":"pixabay.com","origFile":"dragon-studio-scary-violin-382735.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["violin","strings","dissonant","drone","horror","tension","suspense"],"note":"Dark scratching tremolo strings and microtonal dissonance.","duration":10.97,"file":"previews/pixabay-dissonant-horror-violin-drone.mp3"},{"id":"freesound-col-legno-violin-percussive-hit-5","legacy":null,"title":"Col Legno Violin Percussive Hit V","user":"Freesound Community","page":"https://freesound.org","src":"Freesound","origFile":"freesound_community-violin-percussion-5-66386.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.combat","tags":["violin","col-legno","percussion","chop","strings","strike","rhythm"],"note":"Wood-on-string percussive strike (col legno battuto) on acoustic violin.","duration":16.39,"file":"previews/freesound-col-legno-violin-percussive-hit-5.mp3"},{"id":"freesound-col-legno-violin-percussive-hit-8","legacy":null,"title":"Col Legno Violin Percussive Hit VIII","user":"Freesound Community","page":"https://freesound.org","src":"Freesound","origFile":"freesound_community-violin-percussion-8-42540.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.combat","tags":["violin","col-legno","percussion","chop","strings","strike","rhythm"],"note":"Sharp percussive chop strike on violin body and strings.","duration":2.52,"file":"previews/freesound-col-legno-violin-percussive-hit-8.mp3"},{"id":"freesound-col-legno-violin-percussive-hit-12","legacy":null,"title":"Col Legno Violin Percussive Hit XII","user":"Freesound Community","page":"https://freesound.org","src":"Freesound","origFile":"freesound_community-violin-percussion-12-97628.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.combat","tags":["violin","col-legno","percussion","chop","strings","strike","rhythm"],"note":"Resonant acoustic violin chop hit with rapid wooden transient.","duration":2.9,"file":"previews/freesound-col-legno-violin-percussive-hit-12.mp3"},{"id":"freesound-col-legno-violin-percussive-tap","legacy":null,"title":"Col Legno Violin Percussive Rhythmic Tap","user":"Freesound Community","page":"https://freesound.org","src":"Freesound","origFile":"freesound_community-violin-percussion-97109.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.combat","tags":["violin","col-legno","percussion","chop","strings","strike","rhythm"],"note":"Bowed staccato percussive slap useful for hybrid battle rhythms.","duration":5.14,"file":"previews/freesound-col-legno-violin-percussive-tap.mp3"},{"id":"william-hector-horde-war-drums-epic","legacy":null,"title":"Horde War Drums (Colossal Percussion)","user":"William Hector","page":"https://pixabay.com","src":"pixabay.com","origFile":"horde_war_drums_by_william_hector.wav","license":"cc-by-3.0","lic":"CC BY 3.0: credit the recordist","credit":"\"Horde War Drums (Colossal Percussion)\" by William Hector, licensed under cc-by-3.0.","share":true,"category":"music.combat","tags":["war-drum","taiko","toms","percussion","drums","battle","war","horde","epic","combat"],"note":"Colossal battle percussion groove with thunderous low-end impacts and syncopated war rhythms.","duration":14.77,"file":"previews/william-hector-horde-war-drums-epic.wav"},{"id":"pixabay-wasteland-showdown-combat-bed","legacy":null,"title":"Wasteland Showdown Action Combat Bed","user":"Pixabay Artist","page":"https://pixabay.com","src":"pixabay.com","origFile":"Wasteland Showdown.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["drums","percussion","groove","action","battle","wasteland","combat","bed"],"note":"Gritty post-apocalyptic combat groove with heavy driving drums and bass pulse.","duration":211.85,"file":"previews/pixabay-wasteland-showdown-combat-bed.mp3"},{"id":"opengameart-epic-battle-theme-full-orchestral","legacy":null,"title":"Epic Battle Theme (Full Orchestral Clash)","user":"OpenGameArt Composer","page":"https://pixabay.com","src":"pixabay.com","origFile":"battle theme.flac","license":"cc-by-3.0","lic":"CC BY 3.0: credit the recordist","credit":"\"Epic Battle Theme (Full Orchestral Clash)\" by OpenGameArt Composer, licensed under cc-by-3.0.","share":true,"category":"music.combat","tags":["orchestral","brass","strings","drums","battle","war","epic","combat","clash"],"note":"Full symphonic battle theme with roaring brass fanfares, surging strings, and timpani.","duration":205,"file":"previews/opengameart-epic-battle-theme-full-orchestral.mp3"},{"id":"pixabay-ancient-war-drums-thunder-groove","legacy":null,"title":"Ancient War Drums Thunder Groove","user":"Dragon Studio","page":"https://pixabay.com","src":"pixabay.com","origFile":"dragon-studio-ancient-war-drums-463214.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["war-drum","drums","percussion","ancient","thunder","groove","combat","battle"],"note":"Thundering tom and taiko war rhythm for intense tactical encounters.","duration":7.58,"file":"previews/pixabay-ancient-war-drums-thunder-groove.mp3"},{"id":"freesound-war-drum-marching-cadence-loop","legacy":null,"title":"War Drum Marching Cadence Loop","user":"Freesound Community","page":"https://freesound.org","src":"Freesound","origFile":"freesound_community-war-drum-loop-103870.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.combat","tags":["war-drum","snare","marching","cadence","drums","percussion","combat","loop"],"note":"Steady disciplined war march snare and bass drum cadence.","duration":7.08,"file":"previews/freesound-war-drum-marching-cadence-loop.mp3"},{"id":"freesound-action-drums-78-bpm-low-end","legacy":null,"title":"Deep Low-End Action Battle Drums (78 BPM)","user":"Freesound Community","page":"https://freesound.org","src":"Freesound","origFile":"freesound_community-action-drums-78-low-67673.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.combat","tags":["drums","percussion","sub-bass","low-end","action","battle","combat","loop"],"note":"Deep 78 BPM heavy low-end acoustic drum groove for deliberate skirmishes.","duration":24,"file":"previews/freesound-action-drums-78-bpm-low-end.mp3"},{"id":"pixabay-thunderous-action-battle-percussion","legacy":null,"title":"Thunderous Action Battle Percussion","user":"India Happy","page":"https://pixabay.com","src":"pixabay.com","origFile":"india_happy-action-drums-487092.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["drums","percussion","action","battle","energy","combat","loop"],"note":"High-energy cinematic combat drum groove with layered rimshots and kicks.","duration":47.67,"file":"previews/pixabay-thunderous-action-battle-percussion.mp3"},{"id":"pixabay-rapid-pursuit-combat-drum-grooves","legacy":null,"title":"Rapid Pursuit Combat Drum Grooves","user":"BombinSound","page":"https://pixabay.com","src":"pixabay.com","origFile":"bombinsound-drum-energetic-version-7-gotta-go-fast-616769.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["drums","percussion","fast","pursuit","energy","action","combat","loop"],"note":"Accelerated uptempo battle rhythm ideal for high-speed chases and boss phases.","duration":18.89,"file":"previews/pixabay-rapid-pursuit-combat-drum-grooves.mp3"},{"id":"pixabay-heavy-tactical-action-loop-90-bpm","legacy":null,"title":"Heavy Tactical Action Loop (90 BPM)","user":"Brvhrtz","page":"https://pixabay.com","src":"pixabay.com","origFile":"brvhrtz-action-loop-e-90-bpm-brvhrtz-233462.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["drums","bass","percussion","tactical","heavy","action","combat","loop"],"note":"Gritty 90 BPM tactical combat loop with crunching kicks and synthetic percussion.","duration":21.37,"file":"previews/pixabay-heavy-tactical-action-loop-90-bpm.mp3"},{"id":"pixabay-dramatic-action-drums-staccato-piano","legacy":null,"title":"Dramatic Action Drums & Staccato Piano","user":"Alex Zavesa","page":"https://pixabay.com","src":"pixabay.com","origFile":"alexzavesa-action-drums-and-piano-logo-main-version-520088.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["piano","drums","percussion","staccato","dramatic","action","combat","motif"],"note":"Urgent staccato piano ostinato underpinned by crisp action percussion.","duration":15.36,"file":"previews/pixabay-dramatic-action-drums-staccato-piano.mp3"},{"id":"pixabay-layered-battle-drum-percussion-mix","legacy":null,"title":"Layered Battle Drum Percussion Mix","user":"Remixotron","page":"https://pixabay.com","src":"pixabay.com","origFile":"remixotron-drum-mix-song-625510.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["drums","percussion","ensemble","layer","rhythm","combat"],"note":"Full multi-frequency drum mix suitable for building multi-layer combat tiers.","duration":19.46,"file":"previews/pixabay-layered-battle-drum-percussion-mix.mp3"},{"id":"pixabay-thumping-action-drone-rhythmic-pad","legacy":null,"title":"Thumping Action Drone & Rhythmic Pad","user":"Fronbondi Skegs","page":"https://pixabay.com","src":"pixabay.com","origFile":"fronbondi_skegs-pad-fast-paced-thumping-action-ambient-background-loop-339887.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["pad","drone","pulse","thumping","synth","action","combat","loop"],"note":"Driving synthetic thumping pulse and atmospheric pad that bridges exploration and danger.","duration":94.99,"file":"previews/pixabay-thumping-action-drone-rhythmic-pad.mp3"},{"id":"pixabay-heart-racing-action-drone","legacy":null,"title":"Heart-Racing High-Tension Action Drone","user":"Fronbondi Skegs","page":"https://pixabay.com","src":"pixabay.com","origFile":"fronbondi_skegs-drone-heart-racing-action-ambient-background-track-236436.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["drone","pulse","tension","heartbeat","suspense","action","combat"],"note":"Heartbeat-like low frequency pulse escalating tension for high-stakes combat situations.","duration":64.03,"file":"previews/pixabay-heart-racing-action-drone.mp3"},{"id":"pixabay-rapid-combat-escalation-buildup","legacy":null,"title":"Rapid Combat Escalation Buildup","user":"Timmy Snake","page":"https://pixabay.com","src":"pixabay.com","origFile":"timmysnake-that-escalated-quickly-266481.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["riser","buildup","escalation","tension","drums","combat","stinger"],"note":"Dramatic crescendo riser transitioning seamlessly from silence into intense combat.","duration":16.03,"file":"previews/pixabay-rapid-combat-escalation-buildup.mp3"},{"id":"pixabay-yo-tu-battle-theme-2-skirmish-loop","legacy":null,"title":"Yo-Tu Battle Theme II (Skirmish Loop)","user":"Yo-Tu","page":"https://pixabay.com","src":"pixabay.com","origFile":"yo-tu-battle-theme-2-looping-tune-225562.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["synth","drums","melody","skirmish","video-game","combat","loop"],"note":"Melodic video game battle theme with syncopated drums and lead synths.","duration":10.94,"file":"previews/pixabay-yo-tu-battle-theme-2-skirmish-loop.mp3"},{"id":"pixabay-yo-tu-battle-theme-3-groove-loop","legacy":null,"title":"Yo-Tu Battle Theme III (Combat Groove Loop)","user":"Yo-Tu","page":"https://pixabay.com","src":"pixabay.com","origFile":"yo-tu-battle-music-3-looping-theme-232881.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["synth","bass","percussion","action","video-game","combat","loop"],"note":"Driving bass-heavy video game combat groove designed for seamless looping.","duration":9.62,"file":"previews/pixabay-yo-tu-battle-theme-3-groove-loop.mp3"},{"id":"pixabay-yo-tu-rising-stress-danger-loop","legacy":null,"title":"Yo-Tu Rising Stress (Danger Pulse Loop)","user":"Yo-Tu","page":"https://pixabay.com","src":"pixabay.com","origFile":"yo-tu-rising-stress-looping-song-232885.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["synth","pulse","tension","stress","danger","video-game","combat","loop"],"note":"Tense minimalist danger pulse with rising harmonic stress.","duration":12.84,"file":"previews/pixabay-yo-tu-rising-stress-danger-loop.mp3"},{"id":"pixabay-yo-tu-desolation-somber-bed","legacy":null,"title":"Yo-Tu Desolation (Somber Musical Bed)","user":"Yo-Tu","page":"https://pixabay.com","src":"pixabay.com","origFile":"yo-tu-giving-down-on-hope-looping-232189.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["synth","pad","melancholy","desolation","atmospheric","video-game","bed","loop"],"note":"Quiet, reflective ambient pad theme with sparse melancholic phrasing.","duration":12.84,"file":"previews/pixabay-yo-tu-desolation-somber-bed.mp3"},{"id":"pixabay-yo-tu-point-of-no-return-expedition-bed","legacy":null,"title":"Yo-Tu Point of No Return (Expedition Bed)","user":"Yo-Tu","page":"https://pixabay.com","src":"pixabay.com","origFile":"yo-tu-no-return-looping-tune-234063.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["synth","chords","expedition","adventure","video-game","bed","loop"],"note":"Adventurous synth chord progression evoking deep wilderness expeditions.","duration":12.84,"file":"previews/pixabay-yo-tu-point-of-no-return-expedition-bed.mp3"},{"id":"pixabay-yo-tu-fall-of-a-new-world-cataclysm-bed","legacy":null,"title":"Yo-Tu Fall of a New World (Cataclysm Bed)","user":"Yo-Tu","page":"https://pixabay.com","src":"pixabay.com","origFile":"yo-tu-fall-of-a-new-world-looping-tune-234066.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["synth","strings","cataclysm","ruins","ancient","video-game","bed","loop"],"note":"Sweeping synthetic strings and solemn chords describing ruined ancient civilizations.","duration":12.84,"file":"previews/pixabay-yo-tu-fall-of-a-new-world-cataclysm-bed.mp3"},{"id":"pixabay-yo-tu-night-is-strange-eerie-night-bed","legacy":null,"title":"Yo-Tu Night is Strange (Eerie Night Bed)","user":"Yo-Tu","page":"https://pixabay.com","src":"pixabay.com","origFile":"yo-tu-night-is-strange-looping-225550.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["synth","eerie","night","mystery","atmospheric","video-game","bed","loop"],"note":"Unsettling nocturnal soundscape with alien harmonic chimes and subdued drones.","duration":12.84,"file":"previews/pixabay-yo-tu-night-is-strange-eerie-night-bed.mp3"},{"id":"pixabay-yo-tu-lost-between-worlds-limbo-bed","legacy":null,"title":"Yo-Tu Lost Between Worlds (Limbo Bed)","user":"Yo-Tu","page":"https://pixabay.com","src":"pixabay.com","origFile":"yo-tu-lost-between-worlds-looping-tune-225547.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["synth","ethereal","limbo","void","space","video-game","bed","loop"],"note":"Weightless cosmic pad with floating reverb tails for portal or void regions.","duration":12.84,"file":"previews/pixabay-yo-tu-lost-between-worlds-limbo-bed.mp3"},{"id":"pixabay-yo-tu-creepy-hums-dark-sub-drone","legacy":null,"title":"Yo-Tu Creepy Hums (Dark Sub-Bass Drone)","user":"Yo-Tu","page":"https://pixabay.com","src":"pixabay.com","origFile":"yo-tu-creepy-hums-225536.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.bed","tags":["drone","sub-bass","hum","creepy","dark","void","ambient","bed"],"note":"Deep vibrating sub-bass hum ideal for cavernous relics and alien interiors.","duration":16.03,"file":"previews/pixabay-yo-tu-creepy-hums-dark-sub-drone.mp3"},{"id":"pixabay-hypnotic-bass-line-125-bpm","legacy":null,"title":"Hypnotic Bass Line (125 BPM)","user":"Alien I Trust","page":"https://pixabay.com","src":"pixabay.com","origFile":"alien_i_trust-hypnotic-bass-loop-by-alien-i-trust-125_bpm-240828.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["bass","synth-bass","hypnotic","groove","electronic","sci-fi","combat","loop"],"note":"Pulsing 125 BPM synth-bass line with hypnotic filter modulation.","duration":7.71,"file":"previews/pixabay-hypnotic-bass-line-125-bpm.mp3"},{"id":"pixabay-groovy-shaker-percussion-loop-125-bpm","legacy":null,"title":"Groovy Shaker & Percussion Loop (125 BPM)","user":"Alien I Trust","page":"https://pixabay.com","src":"pixabay.com","origFile":"alien_i_trust-groovy-shaker-amp-percussion-loop-by-alien-i-trust-125_bpm-240914.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["shaker","percussion","groove","electronic","rhythm","combat","loop"],"note":"Tight 125 BPM shaker and acoustic percussion top-loop.","duration":7.71,"file":"previews/pixabay-groovy-shaker-percussion-loop-125-bpm.mp3"},{"id":"pixabay-melodic-synth-lead-sequence-125-bpm","legacy":null,"title":"Melodic Synth Lead Sequence (125 BPM)","user":"Alien I Trust","page":"https://pixabay.com","src":"pixabay.com","origFile":"alien_i_trust-melodic-synth-line-by-alien-i-trust-125_bpm-240911.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["synth","lead","melody","sequence","electronic","sci-fi","bed","loop"],"note":"Warm melodic analog synth lead sequence with smooth resonance.","duration":15.39,"file":"previews/pixabay-melodic-synth-lead-sequence-125-bpm.mp3"},{"id":"pixabay-abstract-rhythmic-synth-pattern-125-bpm","legacy":null,"title":"Abstract Rhythmic Synth Pattern (125 BPM)","user":"Alien I Trust","page":"https://pixabay.com","src":"pixabay.com","origFile":"alien_i_trust-abstract-rhythmic-pattern-by-alien-i-trust-125-bpm-240947.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["synth","rhythm","percussion","pattern","electronic","sci-fi","combat","loop"],"note":"Glitchy syncopated modular synth pattern for cybernetic battles.","duration":7.71,"file":"previews/pixabay-abstract-rhythmic-synth-pattern-125-bpm.mp3"},{"id":"pixabay-subsonic-abyss-bass-pulse-125-bpm","legacy":null,"title":"Subsonic Abyss Deep Bass Pulse (125 BPM)","user":"Alien I Trust","page":"https://pixabay.com","src":"pixabay.com","origFile":"alien_i_trust-subsonic-abyss-by-alien-i-trust-125_bpm-269458.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["sub-bass","pulse","abyss","deep","electronic","sci-fi","combat","loop"],"note":"Ultra-low frequency rolling sub-bass foundation for intense encounters.","duration":15.39,"file":"previews/pixabay-subsonic-abyss-bass-pulse-125-bpm.mp3"},{"id":"pixabay-mystic-ethereal-atmosphere-bed","legacy":null,"title":"Mystic Ethereal Atmosphere Bed","user":"Alien I Trust","page":"https://pixabay.com","src":"pixabay.com","origFile":"alien_i_trust-mystic-ethereal-by-alien-i-trust-269504.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["pad","ethereal","mystic","ambient","space","electronic","bed"],"note":"Shimmering celestial synth pad evoking mysterious alien landscapes.","duration":26.04,"file":"previews/pixabay-mystic-ethereal-atmosphere-bed.mp3"},{"id":"pixabay-hypnotic-minimalist-sequence-125-bpm","legacy":null,"title":"Hypnotic Minimalist Sequence (125 BPM)","user":"Alien I Trust","page":"https://pixabay.com","src":"pixabay.com","origFile":"alien_i_trust-hypnotic-rominimal-sequence-by-alien-i-trust-125-bpm-link-in-bio-271588.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["synth","minimal","sequence","hypnotic","electronic","combat","loop"],"note":"Subtle rolling minimal synth groove with hypnotic rhythmic hooks.","duration":15.39,"file":"previews/pixabay-hypnotic-minimalist-sequence-125-bpm.mp3"},{"id":"pixabay-pressure-kick-beat-stem-125-bpm","legacy":null,"title":"Pressure Kick Beat Stem (125 BPM)","user":"Alien I Trust","page":"https://pixabay.com","src":"pixabay.com","origFile":"alien_i_trust-pressure-kick-by-alien-i-trust-125-bpm-1-272607.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"raw","tags":["kick","drums","beat","sub-bass","stem","electronic","loop"],"note":"Heavy punchy 125 BPM techno kick drum stem.","duration":3.84,"file":"previews/pixabay-pressure-kick-beat-stem-125-bpm.mp3"},{"id":"pixabay-industrial-machine-pulse-125-bpm","legacy":null,"title":"Industrial Machine Pulse (125 BPM)","user":"Alien I Trust","page":"https://pixabay.com","src":"pixabay.com","origFile":"alien_i_trust-industrial-pulse-by-alien-i-trust-125_bpm-275019.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["industrial","pulse","rhythm","machine","electronic","combat","loop"],"note":"Heavy percussive machine rhythm with metallic clangs.","duration":15.39,"file":"previews/pixabay-industrial-machine-pulse-125-bpm.mp3"},{"id":"pixabay-monster-bot-vocoder-rhythm-125-bpm","legacy":null,"title":"Monster Bot Vocoder Robotic Rhythm (125 BPM)","user":"Alien I Trust","page":"https://pixabay.com","src":"pixabay.com","origFile":"alien_i_trust-monster-bot-vocoder-by-alien-i-trust-125_bpm-275007.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["vocoder","robot","voice","synth","industrial","electronic","combat","loop"],"note":"Grotesque robotic vocal chops synthesized through a 125 BPM vocoder.","duration":7.71,"file":"previews/pixabay-monster-bot-vocoder-rhythm-125-bpm.mp3"},{"id":"pixabay-time-traveller-electronic-pulse-120-bpm","legacy":null,"title":"Time Traveller Electronic Pulse (120 BPM)","user":"Alien I Trust","page":"https://pixabay.com","src":"pixabay.com","origFile":"alien_i_trust-link-in-bio-time-traveller-by-alien-i-trust-120_bpm-275538.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["synth","pulse","arpeggio","sci-fi","time","electronic","combat","loop"],"note":"120 BPM clockwork synth pulse driving temporal tension.","duration":8.05,"file":"previews/pixabay-time-traveller-electronic-pulse-120-bpm.mp3"},{"id":"pixabay-interstellar-dreamer-cosmic-synth-pad","legacy":null,"title":"Interstellar Dreamer Cosmic Synth Pad","user":"Alien I Trust","page":"https://pixabay.com","src":"pixabay.com","origFile":"alien_i_trust-interstellar-dreamer-by-alien-i-trust-289662.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["pad","synth","cosmic","space","ethereal","sci-fi","bed"],"note":"Drifting interstellar synth textures with lush stereo widening.","duration":34.59,"file":"previews/pixabay-interstellar-dreamer-cosmic-synth-pad.mp3"},{"id":"pixabay-cybernetic-synth-sequence-125-bpm","legacy":null,"title":"Cybernetic Synth Sequence (125 BPM)","user":"Alien I Trust","page":"https://pixabay.com","src":"pixabay.com","origFile":"alien_i_trust-synth-sequence-by-alien-i-trust-125_bpm-304846.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["synth","sequence","arpeggio","cybernetic","electronic","combat","loop"],"note":"Fast 125 BPM electronic synth arpeggiator motif.","duration":30.75,"file":"previews/pixabay-cybernetic-synth-sequence-125-bpm.mp3"},{"id":"pixabay-dystopian-winds-atmospheric-drone","legacy":null,"title":"Dystopian Winds Atmospheric Drone","user":"Alien I Trust","page":"https://pixabay.com","src":"pixabay.com","origFile":"alien_i_trust-dystopian-winds-by-alien-i-trust-290058.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["drone","wind","pad","dystopian","dark","atmospheric","sci-fi","bed"],"note":"Bleak dystopian wind harmonics and brooding dark pads.","duration":68.99,"file":"previews/pixabay-dystopian-winds-atmospheric-drone.mp3"},{"id":"pixabay-space-traveller-celestial-pad","legacy":null,"title":"Space Traveller Deep Celestial Pad","user":"Alien I Trust","page":"https://pixabay.com","src":"pixabay.com","origFile":"alien_i_trust-space-traveller-by-alien-i-trust-304778.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["pad","synth","celestial","space","voyage","sci-fi","bed"],"note":"Deep cosmic voyage pad suitable for planetary transit and ruins exploration.","duration":71.08,"file":"previews/pixabay-space-traveller-celestial-pad.mp3"},{"id":"pixabay-rising-dystopia-riser-pulse-125-bpm","legacy":null,"title":"Rising Dystopia Battle Riser & Pulse (125 BPM)","user":"Alien I Trust","page":"https://pixabay.com","src":"pixabay.com","origFile":"alien_i_trust-rising-dystopia-by-alien-i-trust-125_bpm-319113.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["riser","buildup","pulse","synth","dystopian","tension","electronic","combat","loop"],"note":"Tension-building 125 BPM riser and pulse for escalating combat encounters.","duration":18.05,"file":"previews/pixabay-rising-dystopia-riser-pulse-125-bpm.mp3"},{"id":"pixabay-alien-monster-growl-bass-125-bpm","legacy":null,"title":"Alien Monster Growl Bass (125 BPM)","user":"Alien I Trust","page":"https://pixabay.com","src":"pixabay.com","origFile":"alien_i_trust-alien-monster-bass-by-alien-i-trust-125_bpm-320360.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["bass","growl","synth-bass","monster","alien","electronic","combat","loop"],"note":"Gnarly creature-like synthesized growl bass groove.","duration":7.71,"file":"previews/pixabay-alien-monster-growl-bass-125-bpm.mp3"},{"id":"pixabay-crystal-arpeggio-sequence-125-bpm","legacy":null,"title":"Crystal Arpeggio Lead Sequence (125 BPM)","user":"Alien I Trust","page":"https://pixabay.com","src":"pixabay.com","origFile":"alien_i_trust-melodic-arpeggio-by-alien-i-trust-125_bpm-240936.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["arpeggio","synth","melody","crystal","electronic","bed","loop"],"note":"Glistening, crystalline arpeggio lines with bright digital sparkle.","duration":15.39,"file":"previews/pixabay-crystal-arpeggio-sequence-125-bpm.mp3"},{"id":"freesound-prepared-piano-percussive-strike","legacy":null,"title":"Prepared Piano Percussive Staccato Strike","user":"Freesound Community","page":"https://freesound.org","src":"Freesound","origFile":"freesound_community-piano-percussion-97927.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.combat","tags":["piano","prepared-piano","percussion","strike","staccato","acoustic","stinger"],"note":"Muted prepared piano strike with resonant wooden hammer snap.","duration":3.84,"file":"previews/freesound-prepared-piano-percussive-strike.mp3"},{"id":"freesound-synth-flute-pastoral-arpeggio","legacy":null,"title":"Synth Flute Pastoral Arpeggio","user":"Freesound Community","page":"https://freesound.org","src":"Freesound","origFile":"freesound_community-arpeggio-43971.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["arpeggio","flute","synth","pastoral","melody","motif"],"note":"Whimsical pastoral melodic arpeggio sequence.","duration":7.75,"file":"previews/freesound-synth-flute-pastoral-arpeggio.mp3"},{"id":"freesound-jet-engine-turbine-spool-whine","legacy":null,"title":"Jet Engine Turbine Spool & Whine","user":"Freesound Community","page":"https://freesound.org","src":"Freesound","origFile":"freesound_community-takeofftake5-75655.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.move","tags":["turbine","engine","takeoff","spool","whine","mechanical"],"note":"High-pitched turbine spooling whine and roar for high-tech propulsion.","duration":19.32,"file":"previews/freesound-jet-engine-turbine-spool-whine.mp3"},{"id":"pixabay-angelic-heavenly-vocal-choir-pad","legacy":null,"title":"Angelic Heavenly Vocal Choir Pad","user":"Dragon Studio","page":"https://pixabay.com","src":"pixabay.com","origFile":"dragon-studio-heavenly-choir-515273.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["choir","vocal","voice","angelic","ethereal","pad","sacred","bed"],"note":"Warm cathedral choral voices singing a sustained ethereal chord.","duration":18.31,"file":"previews/pixabay-angelic-heavenly-vocal-choir-pad.mp3"},{"id":"pixabay-haunting-howling-chasm-wind","legacy":null,"title":"Haunting Howling Chasm Wind","user":"Dragon Studio","page":"https://pixabay.com","src":"pixabay.com","origFile":"dragon-studio-haunting-wind-515270.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["wind","howl","chasm","haunting","weather","element"],"note":"Hollow, ghostly wind whistling through deep cavernous ravines.","duration":12.62,"file":"previews/pixabay-haunting-howling-chasm-wind.mp3"},{"id":"pixabay-harsh-blinding-blizzard-wind","legacy":null,"title":"Harsh Blinding Blizzard Wind","user":"Dragon Studio","page":"https://pixabay.com","src":"pixabay.com","origFile":"dragon-studio-harsh-wind-515272.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["wind","blizzard","storm","harsh","weather","element"],"note":"Aggressive howling blizzard gale with blowing ice particles.","duration":13.39,"file":"previews/pixabay-harsh-blinding-blizzard-wind.mp3"},{"id":"pixabay-brittle-glass-shatter-debris-impact","legacy":null,"title":"Brittle Glass Shatter & Debris Impact","user":"Dragon Studio","page":"https://pixabay.com","src":"pixabay.com","origFile":"dragon-studio-glass-shattering-511316.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["glass","shatter","break","impact","debris","foley"],"note":"Sharp crystalline glass fracture and scattered tinkling fragments.","duration":4.03,"file":"previews/pixabay-brittle-glass-shatter-debris-impact.mp3"},{"id":"pixabay-digital-system-glitch-distortion-burst","legacy":null,"title":"Digital System Glitch Distortion Burst","user":"Dragon Studio","page":"https://pixabay.com","src":"pixabay.com","origFile":"dragon-studio-glitching-out-570463.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.ui","tags":["glitch","digital","distortion","burst","ui","sci-fi"],"note":"Corrupted cybernetic audio burst with bitcrushed data stutter.","duration":1.67,"file":"previews/pixabay-digital-system-glitch-distortion-burst.mp3"},{"id":"pixabay-hologram-static-glitch-artifacts","legacy":null,"title":"Hologram Static & Glitch Artifacts","user":"Dragon Studio","page":"https://pixabay.com","src":"pixabay.com","origFile":"dragon-studio-glitchy-effect-511315.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.ui","tags":["glitch","static","hologram","artifacts","ui","sci-fi"],"note":"Interference buzz and short glitch transients for malfunctioning tech.","duration":2.78,"file":"previews/pixabay-hologram-static-glitch-artifacts.mp3"},{"id":"pixabay-spotted-hyena-cackling-laugh","legacy":null,"title":"Spotted Hyena Cackling Laugh","user":"Dragon Studio","page":"https://pixabay.com","src":"pixabay.com","origFile":"dragon-studio-hyena-laugh-1-515980.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["hyena","laugh","cackle","call","creature","savanna","fauna"],"note":"Wild predator cackling laugh for scavenger beasts.","duration":1.8,"file":"previews/pixabay-spotted-hyena-cackling-laugh.mp3"},{"id":"pixabay-northern-husky-lone-howl","legacy":null,"title":"Northern Husky Lone Howl","user":"Dragon Studio","page":"https://pixabay.com","src":"pixabay.com","origFile":"dragon-studio-husky-dog-howling-515976.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["husky","dog","wolf","howl","call","creature","tundra","fauna"],"note":"Soulful canine howl echoing across tundra wastes.","duration":1.03,"file":"previews/pixabay-northern-husky-lone-howl.mp3"},{"id":"freesound-medieval-warrior-battle-cry","legacy":null,"title":"Medieval Warrior Battle Cry","user":"Freesound Community","page":"https://freesound.org","src":"Freesound","origFile":"freesound_community-middle-ages-war-crywav-14780.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.voice","tags":["war-cry","shout","battle","warrior","medieval","voice","combat"],"note":"Full-throated soldier war cry charging into battle.","duration":1.85,"file":"previews/freesound-medieval-warrior-battle-cry.mp3"},{"id":"freesound-distant-colossus-war-machines-thrum","legacy":null,"title":"Distant Colossus War Machines Thrum","user":"Freesound Community","page":"https://freesound.org","src":"Freesound","origFile":"freesound_community-distant-alien-war-machines-34364.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.combat","tags":["war-machine","colossus","thrum","mechanical","alien","combat","rumble"],"note":"Heavy seismic mechanical footfalls and humming reactor engines.","duration":13.51,"file":"previews/freesound-distant-colossus-war-machines-thrum.mp3"},{"id":"pixabay-tactical-military-radio-communication-chatter","legacy":null,"title":"Tactical Military Radio Communication Chatter","user":"U Wxn5lzrjy3","page":"https://pixabay.com","src":"pixabay.com","origFile":"u_wxn5lzrjy3-military-radio-communication-222904.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.voice","tags":["radio","chatter","communication","military","tactical","voice","static"],"note":"Authentic static-laden tactical radio dispatch transmissions.","duration":37.51,"file":"previews/pixabay-tactical-military-radio-communication-chatter.mp3"},{"id":"pixabay-dark-sub-bass-club-kick-129-bpm","legacy":null,"title":"Dark Sub-Bass Club Kick (129 BPM)","user":"AeonAchamoth","page":"https://pixabay.com","src":"pixabay.com","origFile":"aeonachamoth-dark-techno-kick-129-bpm-350318.mp3","license":"rf-pixabay","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"raw","tags":["kick","drums","techno","sub-bass","stem","loop"],"note":"129 BPM heavy thumping techno kick drum sample.","duration":5.8,"file":"previews/pixabay-dark-sub-bass-club-kick-129-bpm.mp3"},{"id":"freesound-dusty-lofi-vinyl-drum-groove","legacy":null,"title":"Dusty Lo-Fi Vinyl Drum Groove","user":"Freesound Community","page":"https://freesound.org","src":"Freesound","origFile":"freesound_community-dirty-lofi-beat-66297.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["drums","lo-fi","vinyl","groove","percussion","dusty","loop"],"note":"Warm vinyl crackle drum loop with vintage tape saturation.","duration":17.83,"file":"previews/freesound-dusty-lofi-vinyl-drum-groove.mp3"},{"id":"freesound-industrial-mechanical-tumbler-rhythm","legacy":null,"title":"Industrial Mechanical Tumbler Rhythm Loop","user":"Freesound Community","page":"https://freesound.org","src":"Freesound","origFile":"freesound_community-the-washing-machine-drum-loop-61517.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.combat","tags":["drums","percussion","industrial","mechanical","tumbler","loop"],"note":"Hypnotic heavy rhythmic metallic chug and tumble.","duration":158.42,"file":"previews/freesound-industrial-mechanical-tumbler-rhythm.mp3"},{"id":"sonniss-geodrone-subterranean-bedrock","legacy":null,"title":"Geophone Bedrock Resonant Drone XXIV","user":"InMotionAudio","page":"https://sonniss.com/gameaudiogdc","src":"Sonniss GDC","origFile":"DSGNDron_Geofon24_InMotionAudio_GEODRONE.wav","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.bed","tags":["ancients","arcology","drone","geophone","subterranean","bedrock","earth","bed"],"note":"Low-frequency geophone transducer buried in rock capturing subterranean earth resonances.","duration":13.63,"file":"previews/sonniss-geodrone-subterranean-bedrock.mp3"},{"id":"sonniss-geodrone-seismic-mass-hum","legacy":null,"title":"Geophone Seismic Earth Mass Drone XVII","user":"InMotionAudio","page":"https://sonniss.com/gameaudiogdc","src":"Sonniss GDC","origFile":"DSGNDron_Geofon17_InMotionAudio_GEODRONE.wav","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.bed","tags":["ancients","arcology","drone","seismic","sub-bass","hum","bedrock","bed"],"note":"Deep seismic mass pressure and hum from bedrock seismic sensors.","duration":39.19,"file":"previews/sonniss-geodrone-seismic-mass-hum.mp3"},{"id":"sonniss-emf-conduit-induction-drone","legacy":null,"title":"Electromagnetic Coil Induction Drone","user":"InMotionAudio","page":"https://sonniss.com/gameaudiogdc","src":"Sonniss GDC","origFile":"ELECEmf_Electromagnetic59_InMotionAudio_Electromagnesis Samples Volume 1.wav","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["ancients","arcology","emf","radiation","induction","coil","hum","electronic"],"note":"Direct inductive EMF sensor capture of high-voltage electromagnetic radiation.","duration":10.05,"file":"previews/sonniss-emf-conduit-induction-drone.mp3"},{"id":"sonniss-emf-high-voltage-conduit-buzz","legacy":null,"title":"Electromagnetic High-Voltage Conduit Buzz","user":"InMotionAudio","page":"https://sonniss.com/gameaudiogdc","src":"Sonniss GDC","origFile":"ELECEmf_Electromagnetic66_InMotionAudio_Electromagnesis Samples Volume 1.wav","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["ancients","arcology","emf","voltage","buzz","power","energy","electronic"],"note":"Unshielded high-tension electrical conduit hum and field buzz.","duration":7.39,"file":"previews/sonniss-emf-high-voltage-conduit-buzz.mp3"},{"id":"sonniss-arp2600-crunchy-bass-dive","legacy":null,"title":"ARP 2600 Dissonant Crunchy Bass Dive","user":"Bolt","page":"https://sonniss.com/gameaudiogdc","src":"Sonniss GDC","origFile":"DSGNBass_Crunchy Bass Dive Dissonant_BOLT_ARP2600.wav","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["ancients","arcology","modular","synth","bass","sub-bass","analog","arp2600"],"note":"Authentic vintage ARP 2600 analog modular synthesizer dissonant sub-bass drop.","duration":9.1,"file":"previews/sonniss-arp2600-crunchy-bass-dive.mp3"},{"id":"sonniss-arp2600-android-wah-vocalization","legacy":null,"title":"ARP 2600 Droid Modular Speech Synthesis","user":"Bolt","page":"https://sonniss.com/gameaudiogdc","src":"Sonniss GDC","origFile":"ROBTVox_Android Talking Wah Goofy 01_BOLT_ARP2600.wav","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.voice","tags":["ancients","arcology","droid","vocoder","speech","robot","modular","voice"],"note":"Modular filter vocalization speech patch on ARP 2600.","duration":5.18,"file":"previews/sonniss-arp2600-android-wah-vocalization.mp3"},{"id":"sonniss-arp2600-sawtooth-computer-telemetry","legacy":null,"title":"ARP 2600 Retro Computer Sawtooth Telemetry","user":"Bolt","page":"https://sonniss.com/gameaudiogdc","src":"Sonniss GDC","origFile":"SCICmpt_Retro Computer Glitches Sawtooth Chaotic_BOLT_ARP2600.wav","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["ancients","arcology","computer","telemetry","glitch","sawtooth","modular","electronic"],"note":"Chaotic sawtooth retro-computer computation telemetry from ARP 2600.","duration":36.77,"file":"previews/sonniss-arp2600-sawtooth-computer-telemetry.mp3"},{"id":"sonniss-alien-interface-telemetry-texture-3","legacy":null,"title":"Alien Interface Quantum Telemetry Texture III","user":"BluezoneCorp","page":"https://sonniss.com/gameaudiogdc","src":"Sonniss GDC","origFile":"Bluezone_BC0300_alien_interface_sci_fi_texture_003.wav","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.ui","tags":["ancients","arcology","alien","interface","telemetry","scifi","quantum","ui"],"note":"Extraterrestrial computer telemetry texture and complex data chirps.","duration":3.48,"file":"previews/sonniss-alien-interface-telemetry-texture-3.mp3"},{"id":"sonniss-alien-interface-telemetry-chirp-46","legacy":null,"title":"Alien Computational Processing Chirps XLVI","user":"BluezoneCorp","page":"https://sonniss.com/gameaudiogdc","src":"Sonniss GDC","origFile":"Bluezone_BC0300_alien_interface_sci_fi_texture_046.wav","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.ui","tags":["ancients","arcology","alien","computation","chirp","telemetry","interface","ui"],"note":"High-frequency alien data processing chirps and quantum telemetry bursts.","duration":2.62,"file":"previews/sonniss-alien-interface-telemetry-chirp-46.mp3"},{"id":"sonniss-holographic-ui-data-glitch","legacy":null,"title":"Futuristic Holographic Data Glitch III","user":"BluezoneCorp","page":"https://sonniss.com/gameaudiogdc","src":"Sonniss GDC","origFile":"Bluezone_BC0303_futuristic_user_interface_data_glitch_003.wav","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.ui","tags":["ancients","arcology","ui","hologram","glitch","futuristic","data"],"note":"Holographic display interface glitch and computation burst.","duration":4.5,"file":"previews/sonniss-holographic-ui-data-glitch.mp3"},{"id":"sonniss-alien-tripod-organic-liquid-resonator","legacy":null,"title":"Alien Walker Organic Liquid Resonator V","user":"BluezoneCorp","page":"https://sonniss.com/gameaudiogdc","src":"Sonniss GDC","origFile":"Bluezone_BC0292_alien_tripod_texture_organic_liquid_005.wav","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["ancients","arcology","alien","organic","liquid","resonator","walker"],"note":"Viscous organic fluid circulating in massive alien walker mechanisms.","duration":14,"file":"previews/sonniss-alien-tripod-organic-liquid-resonator.mp3"},{"id":"sonniss-alien-tripod-pneumatic-vent","legacy":null,"title":"Alien Pneumatic Exhaust & Black Smoke Vent","user":"BluezoneCorp","page":"https://sonniss.com/gameaudiogdc","src":"Sonniss GDC","origFile":"Bluezone_BC0292_alien_tripod_pneumatic_chemical_weapon_black_smoke_001.wav","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["ancients","arcology","pneumatic","exhaust","steam","smoke","chemical","combat"],"note":"High-pressure pneumatic burst and chemical steam vent.","duration":6.43,"file":"previews/sonniss-alien-tripod-pneumatic-vent.mp3"},{"id":"sonniss-boltdriver-guitar-strings-swell","legacy":null,"title":"Boltdriver Rotary Swell on Single Coil Guitar Strings","user":"Pole Position","page":"https://sonniss.com/gameaudiogdc","src":"Sonniss GDC","origFile":"Guitar Pickup - Blade - Single Coil - Bridge - Boltdriver - Short Swells.wav","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["beast-rider","guitar","metal-string","boltdriver","power-tool","industrial","distortion"],"note":"High-RPM bolt-driver power tool held directly against electric guitar strings over single-coil pickup.","duration":51.26,"file":"previews/sonniss-boltdriver-guitar-strings-swell.mp3"},{"id":"sonniss-dremel-bass-pickup-grind","legacy":null,"title":"Rotary Dremel Grind on P-Bass Pickup & Strings","user":"Pole Position","page":"https://sonniss.com/gameaudiogdc","src":"Sonniss GDC","origFile":"Guitar Pickup - Squier P-Bass - Dremel - One Shots.wav","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["beast-rider","guitar","bass","metal-string","dremel","grind","power-tool","screech"],"note":"Rotary grinding Dremel on heavy bass strings creating feral industrial metallic distortion.","duration":31.4,"file":"previews/sonniss-dremel-bass-pickup-grind.mp3"},{"id":"sonniss-guitar-pickup-raw-interference","legacy":null,"title":"Electric Guitar Pickup Raw Interference & Thumps","user":"Pole Position","page":"https://sonniss.com/gameaudiogdc","src":"Sonniss GDC","origFile":"Interference - Guitar Pickup - Buzz Hum - Thin - Swells - Hits Thumps.wav","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.element","tags":["beast-rider","guitar","pickup","interference","buzz","hum","thump","raw"],"note":"Scavenged guitar pickup electro-magnetic interference, buzzing swells and percussive body thumps.","duration":64.83,"file":"previews/sonniss-guitar-pickup-raw-interference.mp3"},{"id":"sonniss-overdriven-plastic-comb-string-scrape","legacy":null,"title":"Overdriven Comb Scraping Steel Strings","user":"Rogue Waves","page":"https://sonniss.com/gameaudiogdc","src":"Sonniss GDC","origFile":"MUSCStngr_Plastic Comb Scraping Strings, 2, Overdriven_RogueWaves_MetalTensions.wav","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["beast-rider","guitar","metal-string","scrape","stinger","tension","overdrive"],"note":"Overdriven scraping across steel guitar strings creating visceral apocalyptic tension.","duration":55.19,"file":"previews/sonniss-overdriven-plastic-comb-string-scrape.mp3"},{"id":"sonniss-whammy-bar-dive-bomb-tension","legacy":null,"title":"Low Whammy Bar Open String Dive Bomb","user":"Rogue Waves","page":"https://sonniss.com/gameaudiogdc","src":"Sonniss GDC","origFile":"MUSCStngr_Open String Dive Bomb Down, Whammy bar, Low_RogueWaves_MetalTensions_13.wav","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["beast-rider","guitar","whammy","dive-bomb","stinger","tension","combat"],"note":"Deep whammy bar dive bomb on low guitar string; menacing combat transition.","duration":15.11,"file":"previews/sonniss-whammy-bar-dive-bomb-tension.mp3"},{"id":"sonniss-forest-owls-night-canopy","legacy":null,"title":"Deciduous Night Canopy (Tawny Owls & Leaves)","user":"Justsoundeffects","page":"https://sonniss.com/gameaudiogdc","src":"Sonniss GDC","origFile":"BIRDPrey_Spring Night Deciduous Forest Many Tawny Owls Wind Leaves Rustling_JSE_FA.wav","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.bed","tags":["hyperjungle","forest","canopy","owls","night","leaves","bed"],"note":"Deep nocturnal forest canopy with multiple predatory owls calling and wind rustling leaves.","duration":52.17,"file":"previews/sonniss-forest-owls-night-canopy.mp3"},{"id":"sonniss-forest-spring-birds-pipit-canopy","legacy":null,"title":"Mixed Forest Canopy (Yellowhammer, Blackcap & Insects)","user":"Justsoundeffects","page":"https://sonniss.com/gameaudiogdc","src":"Sonniss GDC","origFile":"AMBForst_Spring Afternoon Edge of Mixed Forest Yellowhammer Eurasian Blackcap Tree Pipit Insects_JSE_FA.wav","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.bed","tags":["hyperjungle","forest","canopy","birds","insects","afternoon","bed"],"note":"Vibrant afternoon woodland canopy with warbling birds, tree pipits, and humming insects.","duration":88.45,"file":"previews/sonniss-forest-spring-birds-pipit-canopy.mp3"},{"id":"sonniss-hyperjungle-predatory-growl","legacy":null,"title":"Apex Predator Deep Sustained Throat Growl","user":"DavidDumais","page":"https://sonniss.com/gameaudiogdc","src":"Sonniss GDC","origFile":"CREAMisc_Creature 05 Long Growl 31_DDUMAIS_MCSFX.wav","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["hyperjungle","creature","predator","growl","throat","beast"],"note":"Menacing sustained guttural throat growl of an apex jungle predator.","duration":1.72,"file":"previews/sonniss-hyperjungle-predatory-growl.mp3"},{"id":"sonniss-hyperjungle-cyber-creature-awakening","legacy":null,"title":"Biomechanical Creature Cybernetic Awakening","user":"DavidDumais","page":"https://sonniss.com/gameaudiogdc","src":"Sonniss GDC","origFile":"CREAMisc_Creature Power On 14_DDUMAIS_MCSFX.wav","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.creature","tags":["hyperjungle","creature","cybernetic","power-on","awakening","biomechanical"],"note":"Cybernetic mechanical power-on whining coupled with organic creature respiration.","duration":1.76,"file":"previews/sonniss-hyperjungle-cyber-creature-awakening.mp3"},{"id":"sonniss-lotech-tape-pad-dmin","legacy":null,"title":"Lo-Tech Degraded Tape Pad (D Minor, 110 BPM)","user":"Used Bin Loops","page":"https://sonniss.com/gameaudiogdc","src":"Sonniss GDC","origFile":"UBL_Lo-Tech_110_one_shot_pad_Dmin.wav","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["music","pad","tape","lo-fi","dmin","chords","usedbinloops"],"note":"Degraded cassette tape harmonic pad chord in D minor with analog flutter.","duration":12.98,"file":"previews/sonniss-lotech-tape-pad-dmin.mp3"},{"id":"sonniss-lotech-tape-atmosphere-csharp","legacy":null,"title":"Lo-Tech Degraded Tape Atmosphere (C# Major, 90 BPM)","user":"Used Bin Loops","page":"https://sonniss.com/gameaudiogdc","src":"Sonniss GDC","origFile":"UBL_Lo-Tech_90_one_shot_atmosphere_C#maj.wav","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.ambient","tags":["music","atmosphere","tape","lo-fi","csharp","bed","usedbinloops"],"note":"Lush degraded tape ambient chord atmosphere in C# major.","duration":13.33,"file":"previews/sonniss-lotech-tape-atmosphere-csharp.mp3"},{"id":"sonniss-subterranean-club-music-spill","legacy":null,"title":"Subterranean Cantina Club Beat Spill","user":"TheWorkRoom Audio Post","page":"https://sonniss.com/gameaudiogdc","src":"Sonniss GDC","origFile":"MUS026.wav","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.bed","tags":["music","cantina","club","beat","sub-bass","muffled","spill","theworkroom"],"note":"Muffled bass rhythm leaking through heavy concrete walls from an underground cantina.","duration":35.79,"file":"previews/sonniss-subterranean-club-music-spill.mp3"},{"id":"sonniss-ceremonial-temple-bronze-gong","legacy":null,"title":"Ceremonial Bronze Temple Gong Resonance","user":"Orbital Emitter","page":"https://sonniss.com/gameaudiogdc","src":"Sonniss GDC","origFile":"80,TheGong.wav","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["tibetan","xanadu","temple","gong","bronze","stinger","resonance","strike"],"note":"Massive ceremonial bronze temple gong strike with rich low-frequency decay.","duration":6.52,"file":"previews/sonniss-ceremonial-temple-bronze-gong.mp3"},{"id":"sonniss-cinematic-strings-section-riser","legacy":null,"title":"Symphonic String Section Pitch Riser","user":"Orbital Emitter","page":"https://sonniss.com/gameaudiogdc","src":"Sonniss GDC","origFile":"112,StringsSectionRiser.wav","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"music.combat","tags":["music","strings","riser","tension","orchestral","climax","combat"],"note":"Surging orchestral strings chromatic riser creating intense climax tension.","duration":10.07,"file":"previews/sonniss-cinematic-strings-section-riser.mp3"},{"id":"sonniss-modern-cinematic-impact-sub-boom","legacy":null,"title":"Modern Cinematic Sub-Bass Impact Boom","user":"BluezoneCorp","page":"https://sonniss.com/gameaudiogdc","src":"Sonniss GDC","origFile":"Bluezone_BC0294_modern_cinematic_impact_boom_003.wav","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"sfx.combat","tags":["combat","impact","boom","sub-bass","cinematic","trailer","stinger"],"note":"Thunderous modern trailer sub-bass impact boom and drop.","duration":5,"file":"previews/sonniss-modern-cinematic-impact-sub-boom.mp3"},{"id":"drones-alien-imaging-bed-01","legacy":null,"title":"Alien Atmospheric Imaging Drone Bed 01","user":"Production Elements","page":"Drones Production Pack","src":"source","origFile":"Drone Production Element Imaging Alien Bed 01.wav","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.bed","tags":["ancients","arcology","alien","drone","pad","atmospheric","bed"],"note":"Deep eerie alien imaging pad with shifting spectral overtones.","duration":87.12,"file":"previews/drones-alien-imaging-bed-01.mp3"},{"id":"drones-pulsing-sub-bass-bed-01","legacy":null,"title":"Deep Sub-Bass Pulsing Bed 01","user":"Production Elements","page":"Drones Production Pack","src":"source","origFile":"Drone Production Element Imaging Bed Pulsing Bass 01.wav","license":"rf-sonniss","lic":"Royalty-free: game only, never re-shared","credit":"","share":false,"category":"amb.bed","tags":["music","pulse","sub-bass","drone","bed","rhythm","dark"],"note":"Low rhythmic pulsing sub-bass drone for underground tension.","duration":88.17,"file":"previews/drones-pulsing-sub-bass-bed-01.mp3"},{"id":"lotsofsounds-fs-56642","legacy":null,"title":"Didgeridoo Ambient Drone","user":"Lots of Sounds / Freesound #56642","page":"https://freesound.org/s/56642/","src":"Freesound","origFile":"56642.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["didgeridoo","drone","ambient","space","outback"],"note":"Sustained didgeridoo drone with spacious resonant overtones for Yuni outback expanse.","duration":55.94,"file":"previews/lotsofsounds-fs-56642.mp3"},{"id":"lotsofsounds-fs-361667","legacy":null,"title":"Digeridooufo Ambient Didgeridoo","user":"Lots of Sounds / Freesound #361667","page":"https://freesound.org/s/361667/","src":"Freesound","origFile":"361667.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["didgeridoo","drone","ufo","unearthly","stretch"],"note":"Stretched, unearthly didgeridoo resonance with subtle uncanny texture.","duration":60.22,"file":"previews/lotsofsounds-fs-361667.mp3"},{"id":"lotsofsounds-fs-754461","legacy":null,"title":"Western Guitar Ambience","user":"Lots of Sounds / Freesound #754461","page":"https://freesound.org/s/754461/","src":"Freesound","origFile":"754461.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["guitar","banjo","folk","western","desert","loop"],"note":"Ambient acoustic guitar and sparse frontier folk chords for settlement areas.","duration":113.59,"file":"previews/lotsofsounds-fs-754461.mp3"},{"id":"lotsofsounds-fs-320642","legacy":null,"title":"Processed Banjo Arpeggio","user":"Lots of Sounds / Freesound #320642","page":"https://freesound.org/s/320642/","src":"Freesound","origFile":"320642.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.combat","tags":["banjo","arpeggio","loop","percussion","plucked"],"note":"Fast, aggressive plucked banjo arpeggio with percussive attack.","duration":14.77,"file":"previews/lotsofsounds-fs-320642.mp3"},{"id":"lotsofsounds-fs-671464","legacy":null,"title":"D Minor Banjo Loop","user":"Lots of Sounds / Freesound #671464","page":"https://freesound.org/s/671464/","src":"Freesound","origFile":"671464.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["banjo","d-minor","loop","folk","country","strings"],"note":"Steadily picked metal-string banjo loop in D minor, raw and twangy.","duration":62.68,"file":"previews/lotsofsounds-fs-671464.mp3"},{"id":"lotsofsounds-fs-446613","legacy":null,"title":"Bminor Bassoon Clarinet Loop","user":"Lots of Sounds / Freesound #446613","page":"https://freesound.org/s/446613/","src":"Freesound","origFile":"446613.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["bassoon","clarinet","woodwind","b-minor","loop","reed"],"note":"Low register rhythmic bassoon and reed counterphrase.","duration":16.33,"file":"previews/lotsofsounds-fs-446613.mp3"},{"id":"lotsofsounds-fs-401616","legacy":null,"title":"Thoughtful Flute Music","user":"Lots of Sounds / Freesound #401616","page":"https://freesound.org/s/401616/","src":"Freesound","origFile":"401616.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["flute","woodwind","calm","nature","thoughtful"],"note":"Acoustic breath-rich wooden flute melody with expressive ornaments.","duration":23.44,"file":"previews/lotsofsounds-fs-401616.mp3"},{"id":"lotsofsounds-fs-520148","legacy":null,"title":"Celtic Whistle Tune","user":"Lots of Sounds / Freesound #520148","page":"https://freesound.org/s/520148/","src":"Freesound","origFile":"520148.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["whistle","tin-whistle","recorder","folk","melody","celtic"],"note":"Solo tin whistle / pipe melody evoking Northumbrian / northern folk contour.","duration":22.64,"file":"previews/lotsofsounds-fs-520148.mp3"},{"id":"lotsofsounds-fs-318638","legacy":null,"title":"Layered Throat Singing","user":"Lots of Sounds / Freesound #318638","page":"https://freesound.org/s/318638/","src":"Freesound","origFile":"318638.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["throat-singing","overtone","vocal","drone","khoomei"],"note":"Multi-layered overtone throat singing drone and upper harmonic whistles.","duration":28.41,"file":"previews/lotsofsounds-fs-318638.mp3"},{"id":"lotsofsounds-fs-383023","legacy":null,"title":"Ukulele Loop","user":"Lots of Sounds / Freesound #383023","page":"https://freesound.org/s/383023/","src":"Freesound","origFile":"383023.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["ukulele","plucked-strings","island","loop","warm"],"note":"Warm acoustic plucked ukulele chord pattern with relaxed pacing.","duration":15.21,"file":"previews/lotsofsounds-fs-383023.mp3"},{"id":"lotsofsounds-fs-244417","legacy":null,"title":"Scary Violin Loop","user":"Lots of Sounds / Freesound #244417","page":"https://freesound.org/s/244417/","src":"Freesound","origFile":"244417.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.combat","tags":["violin","strings","loop","tension","creepy"],"note":"Tight, aggressive violin ostinato loop with bowed harmonic friction.","duration":13.33,"file":"previews/lotsofsounds-fs-244417.mp3"},{"id":"lotsofsounds-fs-260999","legacy":null,"title":"Tunneldrone Ambient Dark","user":"Lots of Sounds / Freesound #260999","page":"https://freesound.org/s/260999/","src":"Freesound","origFile":"260999.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["tunnel","drone","dark","sub-bass","stone","space"],"note":"Deep cavernous subterranean drone with resonant low acoustic rumble.","duration":30,"file":"previews/lotsofsounds-fs-260999.mp3"},{"id":"lotsofsounds-fs-615447","legacy":null,"title":"Whistling Ventilation Ducts","user":"Lots of Sounds / Freesound #615447","page":"https://freesound.org/s/615447/","src":"Freesound","origFile":"615447.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.bed","tags":["ventilation","ducts","whistling","industrial","tunnel","wind"],"note":"High-velocity air through massive shafts with metallic resonance.","duration":77.32,"file":"previews/lotsofsounds-fs-615447.mp3"},{"id":"lotsofsounds-fs-166086","legacy":null,"title":"Desert Train Passing","user":"Lots of Sounds / Freesound #166086","page":"https://freesound.org/s/166086/","src":"Freesound","origFile":"166086.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.move","tags":["train","rail","railway","vibration","rumble","wheel"],"note":"Heavy metal rail wheel clatter, distance horn, track vibration (by Felix Blume).","duration":154.21,"file":"previews/lotsofsounds-fs-166086.mp3"},{"id":"lotsofsounds-fs-243728","legacy":null,"title":"Drone Ambient Artificial","user":"Lots of Sounds / Freesound #243728","page":"https://freesound.org/s/243728/","src":"Freesound","origFile":"243728.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["organ","pad","drone","evolving","divine","procession"],"note":"Slow, measured organ-like chords and synthetic brass decay.","duration":104,"file":"previews/lotsofsounds-fs-243728.mp3"},{"id":"lotsofsounds-fs-8067","legacy":null,"title":"Low Vocal Drone","user":"Lots of Sounds / Freesound #8067","page":"https://freesound.org/s/8067/","src":"Freesound","origFile":"8067.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["vocal","drone","bass","choir","contra-bass","male-voice"],"note":"Deep sustained male vocal drone on pitch D with choir resonance.","duration":32.57,"file":"previews/lotsofsounds-fs-8067.mp3"},{"id":"lotsofsounds-fs-57204","legacy":null,"title":"Men Shouting Hey","user":"Lots of Sounds / Freesound #57204","page":"https://freesound.org/s/57204/","src":"Freesound","origFile":"57204.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.voice","tags":["chant","shout","voices","group","hey","communal"],"note":"Ensemble male vocal shout accent (isolated clean hit).","duration":1.29,"file":"previews/lotsofsounds-fs-57204.mp3"},{"id":"lotsofsounds-fs-268580","legacy":null,"title":"Rattlesnake Rattle Hiss","user":"Lots of Sounds / Freesound #268580","page":"https://freesound.org/s/268580/","src":"Freesound","origFile":"268580.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.creature","tags":["rattle","shaker","snake","hiss","desert","dry"],"note":"High-frequency dry organic rattle buzz and rhythmic hissing.","duration":26,"file":"previews/lotsofsounds-fs-268580.mp3"},{"id":"lotsofsounds-fs-260873","legacy":null,"title":"Snake Charmer Melody","user":"Lots of Sounds / Freesound #260873","page":"https://freesound.org/s/260873/","src":"Freesound","origFile":"260873.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["oud","string","desert","hypnotic","can-rubber-band"],"note":"Folkloric plucked string buzz motif with microtonal inflection.","duration":5.32,"file":"previews/lotsofsounds-fs-260873.mp3"},{"id":"lotsofsounds-fs-103998","legacy":null,"title":"Wood Knocks (Resonant)","user":"Lots of Sounds / Freesound #103998","page":"https://freesound.org/s/103998/","src":"Freesound","origFile":"103998.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.foley","tags":["woodblock","knocks","block","wood","percussion","click"],"note":"Resonant dry woodblock impact with crisp initial transient.","duration":2.44,"file":"previews/lotsofsounds-fs-103998.mp3"},{"id":"lotsofsounds-fs-104000","legacy":null,"title":"Wood Knocks (Short One-Shot)","user":"Lots of Sounds / Freesound #104000","page":"https://freesound.org/s/104000/","src":"Freesound","origFile":"104000.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.foley","tags":["woodblock","percussion","one-shot","click","dry"],"note":"Short, dry single woodblock strike without reverb tail.","duration":1.25,"file":"previews/lotsofsounds-fs-104000.mp3"},{"id":"lotsofsounds-fs-173932","legacy":null,"title":"Small Bell Ding","user":"Lots of Sounds / Freesound #173932","page":"https://freesound.org/s/173932/","src":"Freesound","origFile":"173932.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.foley","tags":["bell","small-bell","ding","chime","metal","ring"],"note":"Crisp metallic service bell chime with pure acoustic decay.","duration":14.21,"file":"previews/lotsofsounds-fs-173932.mp3"},{"id":"lotsofsounds-fs-235561","legacy":null,"title":"Salt Shaking (Rhythm Shaker)","user":"Lots of Sounds / Freesound #235561","page":"https://freesound.org/s/235561/","src":"Freesound","origFile":"235561.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.combat","tags":["shaker","rhythm","shake","percussion","offbeat"],"note":"Rhythmic shaking with subtle particulate texture.","duration":10.53,"file":"previews/lotsofsounds-fs-235561.mp3"},{"id":"lotsofsounds-fs-204915","legacy":null,"title":"Singing Bowl Tone","user":"Lots of Sounds / Freesound #204915","page":"https://freesound.org/s/204915/","src":"Freesound","origFile":"204915.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["singing-bowl","bowl","bell","sustain","meditation"],"note":"Tuned singing bowl struck and sustained with lingering shimmer.","duration":93.82,"file":"previews/lotsofsounds-fs-204915.mp3"},{"id":"lotsofsounds-fs-222642","legacy":null,"title":"Spouting Horn Kauai","user":"Lots of Sounds / Freesound #222642","page":"https://freesound.org/s/222642/","src":"Freesound","origFile":"222642.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.element","tags":["volcanic","geyser","groan","gurgling","vent","horn"],"note":"Deep subterranean vent blast, gurgling rock resonance, hydrothermal roar.","duration":16.36,"file":"previews/lotsofsounds-fs-222642.mp3"},{"id":"lotsofsounds-fs-366159","legacy":null,"title":"Underwater Ambience Loop","user":"Lots of Sounds / Freesound #366159","page":"https://freesound.org/s/366159/","src":"Freesound","origFile":"366159.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.bed","tags":["bubbling","boiling","acid","chemical","deep-rumble","lava"],"note":"Deep bubbling, boiling chemical soup and subterranean low rumble.","duration":240,"file":"previews/lotsofsounds-fs-366159.mp3"},{"id":"lotsofsounds-fs-41196","legacy":null,"title":"Timbales Hits Collection","user":"Lots of Sounds / Freesound #41196","page":"https://freesound.org/s/41196/","src":"Freesound","origFile":"41196.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.combat","tags":["hand-drum","percussion","timbales","slap","oneshot","hits"],"note":"50 individual clean hand drum strikes with rimshots, slaps, open tones.","duration":74.78,"file":"previews/lotsofsounds-fs-41196.mp3"},{"id":"lotsofsounds-fs-459561","legacy":null,"title":"Taiko Drum Loop","user":"Lots of Sounds / Freesound #459561","page":"https://freesound.org/s/459561/","src":"Freesound","origFile":"459561.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.combat","tags":["taiko","drum","percussion","martial","cadence","loop"],"note":"Disciplined low resonant skin drum cadence with forward drive.","duration":39.3,"file":"previews/lotsofsounds-fs-459561.mp3"},{"id":"lotsofsounds-fs-278903","legacy":null,"title":"Ethereal Choir Pad","user":"Lots of Sounds / Freesound #278903","page":"https://freesound.org/s/278903/","src":"Freesound","origFile":"278903.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["choir","choral","vocal","pad","ethereal","gregorian"],"note":"Sustained choral vocal bed with ghostly harmonics and subtle swell.","duration":18.72,"file":"previews/lotsofsounds-fs-278903.mp3"},{"id":"lotsofsounds-fs-453199","legacy":null,"title":"Electronic Beat Loop (Eurorack Modular)","user":"Lots of Sounds / Freesound #453199","page":"https://freesound.org/s/453199/","src":"Freesound","origFile":"453199.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["modular","eurorack","synth","pulse","electronic","loop"],"note":"Semi-meditative modular synth pulse loop at 74 BPM with precise electronic clocking.","duration":153.13,"file":"previews/lotsofsounds-fs-453199.mp3"},{"id":"lotsofsounds-fs-535541","legacy":null,"title":"Rhythmic Synth Pulses","user":"Lots of Sounds / Freesound #535541","page":"https://freesound.org/s/535541/","src":"Freesound","origFile":"535541.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["synth","pulse","square-wave","electronic","precision"],"note":"Sharp, articulated square-wave synthesizer pulse pattern with robotic accuracy.","duration":64.04,"file":"previews/lotsofsounds-fs-535541.mp3"},{"id":"lotsofsounds-fs-326869","legacy":null,"title":"Modular Synth Static (Degraded Tape / Noise)","user":"Lots of Sounds / Freesound #326869","page":"https://freesound.org/s/326869/","src":"Freesound","origFile":"326869.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.foley","tags":["modular","static","dusty","degraded-tape","noise","glitch"],"note":"Textured analog static and electrical scratch from dusty modular circuits.","duration":65.64,"file":"previews/lotsofsounds-fs-326869.mp3"},{"id":"lotsofsounds-fs-414402","legacy":null,"title":"Beep Machine Sounds (Telemetry & Chirps)","user":"Lots of Sounds / Freesound #414402","page":"https://freesound.org/s/414402/","src":"Freesound","origFile":"414402.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.foley","tags":["beep","bleep","telemetry","chirp","eurorack","machine"],"note":"Clean telemetry blips, chirps, and analog machine pulses.","duration":35.8,"file":"previews/lotsofsounds-fs-414402.mp3"},{"id":"lotsofsounds-fs-215415","legacy":null,"title":"Notification Ping (Synthesized Sonar Chirp)","user":"Lots of Sounds / Freesound #215415","page":"https://freesound.org/s/215415/","src":"Freesound","origFile":"215415.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.foley","tags":["ping","sonar","chirp","synth","blip","ui"],"note":"Clean resonant electronic ping with pure decaying tail.","duration":6.04,"file":"previews/lotsofsounds-fs-215415.mp3"},{"id":"lotsofsounds-fs-476663","legacy":null,"title":"Vocal Chops with Harmony (Tonal Language)","user":"Lots of Sounds / Freesound #476663","page":"https://freesound.org/s/476663/","src":"Freesound","origFile":"476663.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["vocal-chops","autotune","tonal-language","harmony","pitch","vox"],"note":"Catchy autotuned vocal chops and melodic invented syllable fragments with clean harmony.","duration":35.64,"file":"previews/lotsofsounds-fs-476663.mp3"},{"id":"lotsofsounds-fs-722399","legacy":null,"title":"Luminous Mystical Music (Vocal Pad & Synth)","user":"Lots of Sounds / Freesound #722399","page":"https://freesound.org/s/722399/","src":"Freesound","origFile":"722399.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["vocal-pad","choir","dreamy","mystical","meditative","synth"],"note":"Evolving luminous choir and vocal synth chords with expansive stereo field.","duration":55.21,"file":"previews/lotsofsounds-fs-722399.mp3"},{"id":"lotsofsounds-fs-679486","legacy":null,"title":"How Long Choir (Female Choral Harmony)","user":"Lots of Sounds / Freesound #679486","page":"https://freesound.org/s/679486/","src":"Freesound","origFile":"679486.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["choir","choral","harmony","vocal","b-minor","reverent"],"note":"Reverent multi-part female vocal choral harmony backing at 80 BPM.","duration":53.54,"file":"previews/lotsofsounds-fs-679486.mp3"},{"id":"lotsofsounds-fs-237210","legacy":null,"title":"Large Mechanical Clock (Cyclic Tick Loop)","user":"Lots of Sounds / Freesound #237210","page":"https://freesound.org/s/237210/","src":"Freesound","origFile":"237210.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.foley","tags":["clock","mechanical","ticking","cyclic","ostinato","precision"],"note":"Crisp mechanical gear and clock ticking cycle recorded in an aircraft cockpit.","duration":26.91,"file":"previews/lotsofsounds-fs-237210.mp3"},{"id":"lotsofsounds-fs-450509","legacy":null,"title":"Clock Tick With Reverb","user":"Lots of Sounds / Freesound #450509","page":"https://freesound.org/s/450509/","src":"Freesound","origFile":"450509.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.foley","tags":["clock","tick","reverb","echo","phase-shift","cyclic"],"note":"Clock ticks isolated and sustained with spatial echo decay.","duration":15.2,"file":"previews/lotsofsounds-fs-450509.mp3"},{"id":"lotsofsounds-fs-240732","legacy":null,"title":"Marching On Concrete Loop","user":"Lots of Sounds / Freesound #240732","page":"https://freesound.org/s/240732/","src":"Freesound","origFile":"240732.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.combat","tags":["march","marching","boots","concrete","cadence","military"],"note":"Disciplined military-style marching boots cadence on solid surface.","duration":8.77,"file":"previews/lotsofsounds-fs-240732.mp3"},{"id":"lotsofsounds-fs-654167","legacy":null,"title":"Accordion Loop (Slavic / Folk Motif)","user":"Lots of Sounds / Freesound #654167","page":"https://freesound.org/s/654167/","src":"Freesound","origFile":"654167.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["accordion","folk","slavic","polka","loop","reed"],"note":"Lively acoustic accordion melodic loop with rhythmic bellows compression.","duration":100.72,"file":"previews/lotsofsounds-fs-654167.mp3"},{"id":"lotsofsounds-fs-180015","legacy":null,"title":"Foot Stomp (Deep Impact Pulse)","user":"Lots of Sounds / Freesound #180015","page":"https://freesound.org/s/180015/","src":"Freesound","origFile":"180015.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.combat","tags":["stomp","foot","pulse","impact","ground","percussion"],"note":"Deep, resonant acoustic single foot stomp on solid ground with low-end thud.","duration":12.35,"file":"previews/lotsofsounds-fs-180015.mp3"},{"id":"lotsofsounds-fs-392483","legacy":null,"title":"Boot Footsteps (Rhythmic Stomping)","user":"Lots of Sounds / Freesound #392483","page":"https://freesound.org/s/392483/","src":"Freesound","origFile":"392483.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.foley","tags":["boots","footsteps","stomp","wooden-floor","rhythm","dance"],"note":"Aggressive boot footsteps and rhythmic stomps on hollow wooden stage floor.","duration":3.58,"file":"previews/lotsofsounds-fs-392483.mp3"},{"id":"lotsofsounds-fs-197302","legacy":null,"title":"Bowed Metal Drone (Dissonant Screech)","user":"Lots of Sounds / Freesound #197302","page":"https://freesound.org/s/197302/","src":"Freesound","origFile":"197302.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["bowed-metal","dissonant","drone","screech","resonate","rift"],"note":"Unstable metallic overtone friction from bowing heavy architectural metal.","duration":41.38,"file":"previews/lotsofsounds-fs-197302.mp3"},{"id":"lotsofsounds-fs-213914","legacy":null,"title":"Underwater Drowning Effect (Bowed Cello Pressure)","user":"Lots of Sounds / Freesound #213914","page":"https://freesound.org/s/213914/","src":"Freesound","origFile":"213914.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["bowed-cello","underwater","submerged","pressure","dark","rosin"],"note":"Muffled, low-frequency acoustic bowed cello resonance with fluid weight.","duration":28.71,"file":"previews/lotsofsounds-fs-213914.mp3"},{"id":"lotsofsounds-fs-69512","legacy":null,"title":"Winter Wind Whistling (Desolate Expanse)","user":"Lots of Sounds / Freesound #69512","page":"https://freesound.org/s/69512/","src":"Freesound","origFile":"69512.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.bed","tags":["wind","whistling","winter","desolate","hollow","howling"],"note":"Haunting cold wind whistling through gaps with vast, hollow emptiness.","duration":239.49,"file":"previews/lotsofsounds-fs-69512.mp3"},{"id":"lotsofsounds-fs-322990","legacy":null,"title":"Glass Aquaphone Drone (Ice & Water Memory)","user":"Lots of Sounds / Freesound #322990","page":"https://freesound.org/s/322990/","src":"Freesound","origFile":"322990.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["aquaphone","waterphone","bowed-glass","ice","water-memory","shimmer"],"note":"Evolving resonant metallic and glass drone from bowed waterphone with subtle pitch wobble.","duration":267.14,"file":"previews/lotsofsounds-fs-322990.mp3"},{"id":"lotsofsounds-fs-839571","legacy":null,"title":"Contemplative String Loop Violin Cello","user":"Lots of Sounds / Freesound #839571","page":"https://freesound.org/s/839571/","src":"Freesound","origFile":"839571.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["cello","violin","bowed-strings","largo","melancholic","anchor"],"note":"Sparse, introspective bowed cello and violin phrase in slow largo tempo.","duration":45.01,"file":"previews/lotsofsounds-fs-839571.mp3"},{"id":"lotsofsounds-fs-363092","legacy":null,"title":"Log Fire Crackling (Thermal Heat & Crackle)","user":"Lots of Sounds / Freesound #363092","page":"https://freesound.org/s/363092/","src":"Freesound","origFile":"363092.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.element","tags":["fire","crackle","flames","thermal","volcano","heat"],"note":"Continuous crisp fire crackling and popping embers with close proximity.","duration":21.03,"file":"previews/lotsofsounds-fs-363092.mp3"},{"id":"lotsofsounds-fs-703642","legacy":null,"title":"Medieval Blacksmith Festival (Anvil & Hammer)","user":"Lots of Sounds / Freesound #703642","page":"https://freesound.org/s/703642/","src":"Freesound","origFile":"703642.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.foley","tags":["anvil","blacksmith","hammer","metal-impact","crafting","resonance"],"note":"Rhythmic heavy metal hammer blows on forged iron anvil with authentic ring.","duration":94.2,"file":"previews/lotsofsounds-fs-703642.mp3"},{"id":"lotsofsounds-fs-545744","legacy":null,"title":"Mandolin Porch Loop (Acoustic Pluck)","user":"Lots of Sounds / Freesound #545744","page":"https://freesound.org/s/545744/","src":"Freesound","origFile":"545744.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["mandolin","plucked-strings","folk","measured-rhythm","acoustic","porch"],"note":"Outdoor acoustic picked mandolin loop with measured rhythm and bright twang.","duration":81.7,"file":"previews/lotsofsounds-fs-545744.mp3"},{"id":"lotsofsounds-fs-566346","legacy":null,"title":"Detuned Mandolin Chord Loop","user":"Lots of Sounds / Freesound #566346","page":"https://freesound.org/s/566346/","src":"Freesound","origFile":"566346.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["mandolin","detuned","chords","arpeggio","100bpm","rough"],"note":"Detuned acoustic mandolin arpeggiated chord sequence at 100 BPM.","duration":19.2,"file":"previews/lotsofsounds-fs-566346.mp3"},{"id":"fs-350428","legacy":null,"title":"Royal Trumpet Fanfare","user":"Lots of Sounds Community (Asset #350428)","page":"https://freesound.org/s/350428/","src":"Freesound","origFile":"fs-350428.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.combat","tags":["republic","military","trumpet","fanfare","brass","martial","royal"],"note":"Disciplined military trumpet fanfare for Republic ceremonial inspection and combat alert.","duration":8.66,"file":"previews/fs-350428.mp3"},{"id":"fs-19433","legacy":null,"title":"Snare Drum Roll","user":"Lots of Sounds Community (Asset #19433)","page":"https://freesound.org/s/19433/","src":"Freesound","origFile":"fs-19433.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.combat","tags":["republic","snare","drum-roll","percussion","marching","cadence"],"note":"Clean snare drum roll on Sonor snare drum for disciplined military cadence.","duration":6.24,"file":"previews/fs-19433.mp3"},{"id":"fs-256128","legacy":null,"title":"Brass Fanfare TaDa","user":"Lots of Sounds Community (Asset #256128)","page":"https://freesound.org/s/256128/","src":"Freesound","origFile":"fs-256128.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.combat","tags":["republic","brass","fanfare","triumphant","horns","reveal","victory"],"note":"Triumphant brass fanfare sting with trumpets and horns for victory or high rank announcement.","duration":5.94,"file":"previews/fs-256128.mp3"},{"id":"fs-835857","legacy":null,"title":"Redwood Ravens and Water","user":"Lots of Sounds Community (Asset #835857)","page":"https://freesound.org/s/835857/","src":"Freesound","origFile":"fs-835857.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.bed","tags":["coyoteman","canyon","echo","raven","stream","nature","wilderness"],"note":"Recording of ravens and birds echoing in deep canyons with wing flaps and distant water rushing.","duration":77.06,"file":"previews/fs-835857.mp3"},{"id":"fs-342465","legacy":null,"title":"Epic Tribe Drum Loop","user":"Lots of Sounds Community (Asset #342465)","page":"https://freesound.org/s/342465/","src":"Freesound","origFile":"fs-342465.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.combat","tags":["jimjam","sw-highlands","drums","war-drums","percussion","loop","martial"],"note":"Acoustic hand and frame drum battle loop for tribal martial rhythm.","duration":8.28,"file":"previews/fs-342465.mp3"},{"id":"fs-425971","legacy":null,"title":"Happy Melodic Marimba Loop","user":"Lots of Sounds Community (Asset #425971)","page":"https://freesound.org/s/425971/","src":"Freesound","origFile":"fs-425971.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["jimjam","sw-highlands","marimba","wooden-percussion","melodic","resonance"],"note":"Warm resonant acoustic wooden marimba loop providing melodic motion.","duration":18.06,"file":"previews/fs-425971.mp3"},{"id":"fs-377639","legacy":null,"title":"Bell Chime Ring","user":"Lots of Sounds Community (Asset #377639)","page":"https://freesound.org/s/377639/","src":"Freesound","origFile":"fs-377639.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.element","tags":["throne-volcano","bell","chime","high-tone","resonance","leitmotif"],"note":"Single bell ringing with a clear high sustained chime to complete the 4-part Throne Volcano motif.","duration":7.71,"file":"previews/fs-377639.mp3"},{"id":"fs-506266","legacy":null,"title":"Medieval Lute Chords","user":"f-r-a-g-i-l-e","page":"https://freesound.org/s/506266/","src":"Freesound","origFile":"fs-506266.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["hykkousoi","desert-highlands","lute","medieval","minstrel","chords","acoustic"],"note":"Plucked lute chords in 3/4 time signature at 100 BPM with gentle ancient minstrel resonance.","duration":14.46,"file":"previews/fs-506266.mp3"},{"id":"fs-257884","legacy":null,"title":"Church Organ Simulator","user":"jmayoff","page":"https://freesound.org/people/jmayoff/sounds/257884/","src":"Freesound","origFile":"fs-257884.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["eternal-state","church-organ","organ","pipe-organ","ceremonial","drone"],"note":"Deep church organ chords and sustained pipe air resonance for aged courtly procession.","duration":30,"file":"previews/fs-257884.mp3"},{"id":"fs-527278","legacy":null,"title":"Bagpipe Chanter Low G","user":"IowaSpaceWizard","page":"https://freesound.org/people/IowaSpaceWizard/sounds/527278/","src":"Freesound","origFile":"fs-527278.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["tungangs","underground","bagpipe","chanter","smallpipes","folk","northern"],"note":"Acoustic bagpipe chanter Low G tone and reed buzz for Northern English folk motif.","duration":8.9,"file":"previews/fs-527278.mp3"},{"id":"fs-395667","legacy":null,"title":"Boreal Chorus Frog Mixed Speeds","user":"a23spyro","page":"https://freesound.org/people/a23spyro/sounds/395667/","src":"Freesound","origFile":"fs-395667.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.bed","tags":["sw-highlands","frog","frog-chorus","swamp","fungal-forest","amphibian"],"note":"Multi-speed Boreal chorus frog acoustic field recording creating rich damp marsh layers.","duration":525.8,"file":"previews/fs-395667.mp3"},{"id":"oga-epic-march-loop","legacy":null,"title":"Epic March Loop","user":"Eldritch Grim","page":"https://opengameart.org/content/epic-march-loop","src":"OpenGameArt","origFile":"oga-epic-march-loop.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.combat","tags":["republic","march","war-march","percussion","orchestral","disciplined"],"note":"Disciplined war march loop with heavy bass drums, snare rolls, and martial tempo.","duration":43.58,"file":"previews/oga-epic-march-loop.mp3"},{"id":"oga-fanfare","legacy":null,"title":"Just a Random Brass Fanfare","user":"Spring Spring","page":"https://opengameart.org/content/just-a-random-fanfare","src":"OpenGameArt","origFile":"oga-fanfare.ogg","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.combat","tags":["republic","fanfare","brass","trumpet","horn","triumphant"],"note":"Triumphant brass victory fanfare phrase with natural horn acoustics.","duration":9.2,"file":"previews/oga-fanfare.mp3"},{"id":"oga-raw-pan-flute","legacy":null,"title":"Raw Pan Flute Audio Recordings","user":"pattingthestar","page":"https://opengameart.org/content/wip-raw-pan-flute-audio","src":"OpenGameArt","origFile":"oga-raw-pan-flute.tar","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["voth","hykkousoi","pan-flute","flute","reed","pipes","woodwind","stems"],"note":"Raw acoustic pan flute recordings and phrases, unpacked to 10 isolated note WAV stems (B3 through G5).","duration":22.5,"file":"previews/oga-raw-pan-flute.mp3"},{"id":"loc-true-to-the-flag-march","legacy":null,"title":"True to the Flag March","user":"Edison Concert Band","page":"https://citizen-dj.labs.loc.gov/loc-edison/use/","src":"Library of Congress","origFile":"loc-true-to-the-flag-march.wav","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"music.combat","tags":["republic","loc","citizen-dj","brass-band","march","public-domain","vintage"],"note":"Historical acoustic brass band marching cadence recorded by Edison Concert Band.","duration":14.56,"file":"previews/loc-true-to-the-flag-march.mp3"},{"id":"loc-arkansas-traveler","legacy":null,"title":"The Arkansas Traveler (Frontier Fiddle)","user":"Len Spencer (LOC Diamond Disc 2018620415)","page":"https://citizen-dj.labs.loc.gov/loc-variety-stage/use/","src":"Library of Congress","origFile":"loc-arkansas-traveler.wav","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"music.ambient","tags":["beast-riders","yuni","frontier","fiddle","loc","citizen-dj","public-domain"],"note":"Historic 1913 acoustic frontier fiddle breakdown and spoken dialogue sketch.","duration":30.28,"file":"previews/loc-arkansas-traveler.mp3"},{"id":"loc-trumpet-solo","legacy":null,"title":"Recollections Trumpet Solo with Orchestra","user":"Vincent Buono & Edison Concert Orchestra (LOC 2018620418)","page":"https://citizen-dj.labs.loc.gov/loc-variety-stage/use/","src":"Library of Congress","origFile":"loc-trumpet-solo.wav","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"music.combat","tags":["republic","military","trumpet","loc","citizen-dj","vintage","public-domain"],"note":"1913 virtuoso military cornet/trumpet solo with full orchestra recorded on Edison Diamond Disc.","duration":30.32,"file":"previews/loc-trumpet-solo.mp3"},{"id":"loc-polski-taniec","legacy":null,"title":"Polski Taniec (Polish Folk Dance)","user":"Edison Concert Band (LOC Edison 00694087)","page":"https://citizen-dj.labs.loc.gov/loc-edison/use/","src":"Library of Congress","origFile":"loc-polski-taniec.wav","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"music.ambient","tags":["republic","slavic","polish-dance","folk","loc","citizen-dj","public-domain"],"note":"Traditional Slavic / Polish dance orchestration featuring folk melodic ornaments and brass rhythm.","duration":21.36,"file":"previews/loc-polski-taniec.mp3"},{"id":"loc-slavic-folk-song","legacy":null,"title":"Malo-Russkaya Piesnia (Ukrainian Slavic Folk Song)","user":"Edison Concert Band (LOC Edison 00694086)","page":"https://citizen-dj.labs.loc.gov/loc-edison/use/","src":"Library of Congress","origFile":"loc-slavic-folk-song.wav","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"music.ambient","tags":["republic","slavic","ukrainian","folk-song","loc","citizen-dj","public-domain"],"note":"Historical Ukrainian/Slavic folk song performance capturing genuine Eastern European melodic intervals.","duration":12.01,"file":"previews/loc-slavic-folk-song.mp3"},{"id":"musopen-1st-violin-stem","legacy":null,"title":"1st Violin Stem B 03","user":"Musopen String Orchestra","page":"https://commons.wikimedia.org/wiki/File:1st_violin_B_03.wav","src":"Wikimedia Commons","origFile":"musopen-1st-violin-b03.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.combat","tags":["iziz","violin","musopen","strings","stems","classical","acoustic"],"note":"Studio multi-track isolated 1st violin stem recorded for Musopen, providing clean melodic and ostinato material.","duration":82.81,"file":"previews/musopen-1st-violin-stem.mp3"},{"id":"musopen-beethoven-cello","legacy":null,"title":"Beethoven Cello Sonata No. 3 (2nd Movement Allegro Molto)","user":"Musopen Chamber Artists","page":"https://commons.wikimedia.org/wiki/File:Ludwig_van_Beethoven_%E2%80%94_Cello_Sonata_No._3_(2nd_movement).ogg","src":"Wikimedia Commons","origFile":"musopen-beethoven-cello.ogg","license":"pd-age","lic":"Public domain","credit":"","share":true,"category":"music.ambient","tags":["floodlands","cello","solo-cello","bowed-strings","musopen","anchor","desolate"],"note":"Expressive acoustic solo cello performance, sparse and contemplative with expansive silences.","duration":137.4,"file":"previews/musopen-beethoven-cello.mp3"},{"id":"freepats-pipe-organ","legacy":null,"title":"Church Organ Emulation (Aeolus)","user":"Roberto (FreePats Project)","page":"https://freepats.zenvoid.org/Organ/pipe-organ.html","src":"freepats.zenvoid.org","origFile":"freepats-church-organ-demo.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["eternal-state","church-organ","pipe-organ","freepats","ceremonial","stone-resonance"],"note":"Authentic pipe organ acoustic emulation featuring deep bass pedals, diapason pipes, and cathedral resonance.","duration":84,"file":"previews/freepats-pipe-organ.mp3"},{"id":"freepats-kalimba-samples","legacy":null,"title":"Kalimba Sound Bank (Round-Robin Samples)","user":"Xavimart, Gonzalo, and Roberto (FreePats Project)","page":"https://freepats.zenvoid.org/Ethnic/kalimba.html","src":"freepats.zenvoid.org","origFile":"freepats-kalimba-sfz.tar.xz","license":"cc0","lic":"CC0","credit":"","share":true,"category":"music.ambient","tags":["jimjam","kalimba","wooden-percussion","freepats","thumb-piano","round-robin","stems"],"note":"Real acoustic kalimba recorded with Zoom H1 recorders, providing round-robin individual tine hit WAV samples.","duration":120,"file":"previews/freepats-kalimba-samples.mp3"},{"id":"ia-78-halay-oud","legacy":null,"title":"Halay (Levant / Armenian Folk Dance with 2 Srinks and Oud)","user":"Sam Haidostian (Ashoogh 78rpm KGM-741-YDH)","page":"https://archive.org/details/78_halay_sam-haidostian_gbia0067247e","src":"Internet Archive","origFile":"78_halay_sam_haidostian.mp3","license":"pd-age","lic":"Public domain","credit":"","share":true,"category":"music.ambient","tags":["desert-highlands","oud","srink","pipes","78rpm","great78","folk-dance","public-domain"],"note":"Authentic historic acoustic performance featuring two traditional srink reed flutes and oud playing a regional desert highland dance.","duration":194.2,"file":"previews/ia-78-halay-oud.mp3"},{"id":"ia-78-politikos-sirtos","legacy":null,"title":"Politikos Sirtos (Greek Modal Syrtos Dance)","user":"Standard International Greek Orchestra (Matrix 10-438)","page":"https://archive.org/details/78_politikos-sirtos_gbia0093503b","src":"Internet Archive","origFile":"78_politikos_sirtos.mp3","license":"pd-age","lic":"Public domain","credit":"","share":true,"category":"music.ambient","tags":["hykkousoi","greek","sirtos","syrtos","plucked-strings","modal","78rpm","public-domain"],"note":"Traditional Greek Syrtos acoustic modal dance with plucked string instruments and measured festive pacing.","duration":208.5,"file":"previews/ia-78-politikos-sirtos.mp3"},{"id":"ia-78-kalamatianos","legacy":null,"title":"Kalamatianos (Greek 7/8 Odd-Meter Folk Dance)","user":"Standard International Greek Orchestra (Matrix 10-437)","page":"https://archive.org/details/78_kalamatianos_gbia0093503a","src":"Internet Archive","origFile":"78_kalamatianos.mp3","license":"pd-age","lic":"Public domain","credit":"","share":true,"category":"music.ambient","tags":["hykkousoi","the-cut","greek","7-8","odd-meter","kalamatianos","ostinato","78rpm","public-domain"],"note":"Historic acoustic 7/8 meter Greek folk dance rhythm (3+2+2) featuring modal strings and disciplined repeated cadence.","duration":201.3,"file":"previews/ia-78-kalamatianos.mp3"},{"id":"kalimba-tine-1-01","legacy":null,"title":"Kalimba Tine 1_01 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"1_01.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (1_01) for Jimjam tribal melodies and step sequencer programming.","duration":3.07,"file":"previews/kalimba-tine-1-01.wav"},{"id":"kalimba-tine-1-02","legacy":null,"title":"Kalimba Tine 1_02 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"1_02.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (1_02) for Jimjam tribal melodies and step sequencer programming.","duration":2.46,"file":"previews/kalimba-tine-1-02.wav"},{"id":"kalimba-tine-1-03","legacy":null,"title":"Kalimba Tine 1_03 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"1_03.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (1_03) for Jimjam tribal melodies and step sequencer programming.","duration":2.94,"file":"previews/kalimba-tine-1-03.wav"},{"id":"kalimba-tine-1-04","legacy":null,"title":"Kalimba Tine 1_04 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"1_04.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (1_04) for Jimjam tribal melodies and step sequencer programming.","duration":3.07,"file":"previews/kalimba-tine-1-04.wav"},{"id":"kalimba-tine-1-05","legacy":null,"title":"Kalimba Tine 1_05 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"1_05.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (1_05) for Jimjam tribal melodies and step sequencer programming.","duration":3.05,"file":"previews/kalimba-tine-1-05.wav"},{"id":"kalimba-tine-2-01","legacy":null,"title":"Kalimba Tine 2_01 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"2_01.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (2_01) for Jimjam tribal melodies and step sequencer programming.","duration":2.08,"file":"previews/kalimba-tine-2-01.wav"},{"id":"kalimba-tine-2-02","legacy":null,"title":"Kalimba Tine 2_02 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"2_02.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (2_02) for Jimjam tribal melodies and step sequencer programming.","duration":2.23,"file":"previews/kalimba-tine-2-02.wav"},{"id":"kalimba-tine-2-03","legacy":null,"title":"Kalimba Tine 2_03 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"2_03.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (2_03) for Jimjam tribal melodies and step sequencer programming.","duration":2.73,"file":"previews/kalimba-tine-2-03.wav"},{"id":"kalimba-tine-2-04","legacy":null,"title":"Kalimba Tine 2_04 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"2_04.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (2_04) for Jimjam tribal melodies and step sequencer programming.","duration":2.38,"file":"previews/kalimba-tine-2-04.wav"},{"id":"kalimba-tine-2-05","legacy":null,"title":"Kalimba Tine 2_05 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"2_05.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (2_05) for Jimjam tribal melodies and step sequencer programming.","duration":2.82,"file":"previews/kalimba-tine-2-05.wav"},{"id":"kalimba-tine-3-01","legacy":null,"title":"Kalimba Tine 3_01 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"3_01.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (3_01) for Jimjam tribal melodies and step sequencer programming.","duration":2.55,"file":"previews/kalimba-tine-3-01.wav"},{"id":"kalimba-tine-3-02","legacy":null,"title":"Kalimba Tine 3_02 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"3_02.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (3_02) for Jimjam tribal melodies and step sequencer programming.","duration":2.18,"file":"previews/kalimba-tine-3-02.wav"},{"id":"kalimba-tine-3-03","legacy":null,"title":"Kalimba Tine 3_03 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"3_03.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (3_03) for Jimjam tribal melodies and step sequencer programming.","duration":2.27,"file":"previews/kalimba-tine-3-03.wav"},{"id":"kalimba-tine-3-04","legacy":null,"title":"Kalimba Tine 3_04 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"3_04.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (3_04) for Jimjam tribal melodies and step sequencer programming.","duration":2.78,"file":"previews/kalimba-tine-3-04.wav"},{"id":"kalimba-tine-3-05","legacy":null,"title":"Kalimba Tine 3_05 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"3_05.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (3_05) for Jimjam tribal melodies and step sequencer programming.","duration":2.17,"file":"previews/kalimba-tine-3-05.wav"},{"id":"kalimba-tine-3-06","legacy":null,"title":"Kalimba Tine 3_06 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"3_06.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (3_06) for Jimjam tribal melodies and step sequencer programming.","duration":2.05,"file":"previews/kalimba-tine-3-06.wav"},{"id":"kalimba-tine-3-07","legacy":null,"title":"Kalimba Tine 3_07 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"3_07.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (3_07) for Jimjam tribal melodies and step sequencer programming.","duration":2.63,"file":"previews/kalimba-tine-3-07.wav"},{"id":"kalimba-tine-4-01","legacy":null,"title":"Kalimba Tine 4_01 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"4_01.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (4_01) for Jimjam tribal melodies and step sequencer programming.","duration":1.94,"file":"previews/kalimba-tine-4-01.wav"},{"id":"kalimba-tine-4-02","legacy":null,"title":"Kalimba Tine 4_02 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"4_02.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (4_02) for Jimjam tribal melodies and step sequencer programming.","duration":1.93,"file":"previews/kalimba-tine-4-02.wav"},{"id":"kalimba-tine-4-03","legacy":null,"title":"Kalimba Tine 4_03 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"4_03.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (4_03) for Jimjam tribal melodies and step sequencer programming.","duration":2.03,"file":"previews/kalimba-tine-4-03.wav"},{"id":"kalimba-tine-4-04","legacy":null,"title":"Kalimba Tine 4_04 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"4_04.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (4_04) for Jimjam tribal melodies and step sequencer programming.","duration":2.08,"file":"previews/kalimba-tine-4-04.wav"},{"id":"kalimba-tine-4-05","legacy":null,"title":"Kalimba Tine 4_05 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"4_05.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (4_05) for Jimjam tribal melodies and step sequencer programming.","duration":2.77,"file":"previews/kalimba-tine-4-05.wav"},{"id":"kalimba-tine-4-06","legacy":null,"title":"Kalimba Tine 4_06 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"4_06.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (4_06) for Jimjam tribal melodies and step sequencer programming.","duration":2.13,"file":"previews/kalimba-tine-4-06.wav"},{"id":"kalimba-tine-4-07","legacy":null,"title":"Kalimba Tine 4_07 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"4_07.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (4_07) for Jimjam tribal melodies and step sequencer programming.","duration":2.25,"file":"previews/kalimba-tine-4-07.wav"},{"id":"kalimba-tine-5-01","legacy":null,"title":"Kalimba Tine 5_01 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"5_01.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (5_01) for Jimjam tribal melodies and step sequencer programming.","duration":1.94,"file":"previews/kalimba-tine-5-01.wav"},{"id":"kalimba-tine-5-02","legacy":null,"title":"Kalimba Tine 5_02 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"5_02.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (5_02) for Jimjam tribal melodies and step sequencer programming.","duration":1.97,"file":"previews/kalimba-tine-5-02.wav"},{"id":"kalimba-tine-5-03","legacy":null,"title":"Kalimba Tine 5_03 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"5_03.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (5_03) for Jimjam tribal melodies and step sequencer programming.","duration":1.84,"file":"previews/kalimba-tine-5-03.wav"},{"id":"kalimba-tine-5-04","legacy":null,"title":"Kalimba Tine 5_04 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"5_04.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (5_04) for Jimjam tribal melodies and step sequencer programming.","duration":2.04,"file":"previews/kalimba-tine-5-04.wav"},{"id":"kalimba-tine-5-05","legacy":null,"title":"Kalimba Tine 5_05 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"5_05.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (5_05) for Jimjam tribal melodies and step sequencer programming.","duration":1.83,"file":"previews/kalimba-tine-5-05.wav"},{"id":"kalimba-tine-5-06","legacy":null,"title":"Kalimba Tine 5_06 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"5_06.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (5_06) for Jimjam tribal melodies and step sequencer programming.","duration":1.76,"file":"previews/kalimba-tine-5-06.wav"},{"id":"kalimba-tine-5-07","legacy":null,"title":"Kalimba Tine 5_07 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"5_07.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (5_07) for Jimjam tribal melodies and step sequencer programming.","duration":1.8,"file":"previews/kalimba-tine-5-07.wav"},{"id":"kalimba-tine-6-01","legacy":null,"title":"Kalimba Tine 6_01 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"6_01.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (6_01) for Jimjam tribal melodies and step sequencer programming.","duration":1.92,"file":"previews/kalimba-tine-6-01.wav"},{"id":"kalimba-tine-6-02","legacy":null,"title":"Kalimba Tine 6_02 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"6_02.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (6_02) for Jimjam tribal melodies and step sequencer programming.","duration":1.83,"file":"previews/kalimba-tine-6-02.wav"},{"id":"kalimba-tine-6-03","legacy":null,"title":"Kalimba Tine 6_03 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"6_03.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (6_03) for Jimjam tribal melodies and step sequencer programming.","duration":1.62,"file":"previews/kalimba-tine-6-03.wav"},{"id":"kalimba-tine-6-04","legacy":null,"title":"Kalimba Tine 6_04 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"6_04.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (6_04) for Jimjam tribal melodies and step sequencer programming.","duration":2.59,"file":"previews/kalimba-tine-6-04.wav"},{"id":"kalimba-tine-6-05","legacy":null,"title":"Kalimba Tine 6_05 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"6_05.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (6_05) for Jimjam tribal melodies and step sequencer programming.","duration":1.63,"file":"previews/kalimba-tine-6-05.wav"},{"id":"kalimba-tine-7-01","legacy":null,"title":"Kalimba Tine 7_01 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"7_01.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (7_01) for Jimjam tribal melodies and step sequencer programming.","duration":1.87,"file":"previews/kalimba-tine-7-01.wav"},{"id":"kalimba-tine-7-02","legacy":null,"title":"Kalimba Tine 7_02 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"7_02.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (7_02) for Jimjam tribal melodies and step sequencer programming.","duration":2,"file":"previews/kalimba-tine-7-02.wav"},{"id":"kalimba-tine-7-03","legacy":null,"title":"Kalimba Tine 7_03 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"7_03.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (7_03) for Jimjam tribal melodies and step sequencer programming.","duration":1.99,"file":"previews/kalimba-tine-7-03.wav"},{"id":"kalimba-tine-7-04","legacy":null,"title":"Kalimba Tine 7_04 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"7_04.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (7_04) for Jimjam tribal melodies and step sequencer programming.","duration":2.04,"file":"previews/kalimba-tine-7-04.wav"},{"id":"kalimba-tine-7-05","legacy":null,"title":"Kalimba Tine 7_05 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"7_05.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (7_05) for Jimjam tribal melodies and step sequencer programming.","duration":2.07,"file":"previews/kalimba-tine-7-05.wav"},{"id":"kalimba-tine-f3-01","legacy":null,"title":"Kalimba Tine F3_01 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"F3_01.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (F3_01) for Jimjam tribal melodies and step sequencer programming.","duration":2.9,"file":"previews/kalimba-tine-f3-01.wav"},{"id":"kalimba-tine-f3-03","legacy":null,"title":"Kalimba Tine F3_03 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"F3_03.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (F3_03) for Jimjam tribal melodies and step sequencer programming.","duration":2.73,"file":"previews/kalimba-tine-f3-03.wav"},{"id":"kalimba-tine-f3-04","legacy":null,"title":"Kalimba Tine F3_04 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"F3_04.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (F3_04) for Jimjam tribal melodies and step sequencer programming.","duration":2.9,"file":"previews/kalimba-tine-f3-04.wav"},{"id":"kalimba-tine-f3-05","legacy":null,"title":"Kalimba Tine F3_05 (Jimjam Round-Robin)","user":"FreePats Project","page":"https://freepats.zenvoid.org/Percussion/kalimba.html","src":"freepats.zenvoid.org","origFile":"F3_05.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["jimjam-tine","kalimba","round-robin","sample-pack","tine-hit","one-shot"],"note":"Isolated round-robin kalimba tine strike (F3_05) for Jimjam tribal melodies and step sequencer programming.","duration":2.88,"file":"previews/kalimba-tine-f3-05.wav"},{"id":"panflute-stem-pan-flute-b3-1","legacy":null,"title":"Pan Flute Stem B3 1 (Voth / Highlands)","user":"OpenGameArt Community","page":"https://opengameart.org/content/pan-flute","src":"OpenGameArt","origFile":"Pan Flute B3 1.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["voth-flute","pan-flute","stem","sample-pack","round-robin","one-shot"],"note":"Isolated acoustic pan flute note stem (B3 1) for Voth highland aerophones and modal layering.","duration":7.36,"file":"previews/panflute-stem-pan-flute-b3-1.wav"},{"id":"panflute-stem-pan-flute-b4-1","legacy":null,"title":"Pan Flute Stem B4 1 (Voth / Highlands)","user":"OpenGameArt Community","page":"https://opengameart.org/content/pan-flute","src":"OpenGameArt","origFile":"Pan Flute B4 1.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["voth-flute","pan-flute","stem","sample-pack","round-robin","one-shot"],"note":"Isolated acoustic pan flute note stem (B4 1) for Voth highland aerophones and modal layering.","duration":5.37,"file":"previews/panflute-stem-pan-flute-b4-1.wav"},{"id":"panflute-stem-pan-flute-b5-1","legacy":null,"title":"Pan Flute Stem B5 1 (Voth / Highlands)","user":"OpenGameArt Community","page":"https://opengameart.org/content/pan-flute","src":"OpenGameArt","origFile":"Pan Flute B5 1.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["voth-flute","pan-flute","stem","sample-pack","round-robin","one-shot"],"note":"Isolated acoustic pan flute note stem (B5 1) for Voth highland aerophones and modal layering.","duration":6.26,"file":"previews/panflute-stem-pan-flute-b5-1.wav"},{"id":"panflute-stem-pan-flute-d4-1","legacy":null,"title":"Pan Flute Stem D4 1 (Voth / Highlands)","user":"OpenGameArt Community","page":"https://opengameart.org/content/pan-flute","src":"OpenGameArt","origFile":"Pan Flute D4 1.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["voth-flute","pan-flute","stem","sample-pack","round-robin","one-shot"],"note":"Isolated acoustic pan flute note stem (D4 1) for Voth highland aerophones and modal layering.","duration":6.4,"file":"previews/panflute-stem-pan-flute-d4-1.wav"},{"id":"panflute-stem-pan-flute-d5-1","legacy":null,"title":"Pan Flute Stem D5 1 (Voth / Highlands)","user":"OpenGameArt Community","page":"https://opengameart.org/content/pan-flute","src":"OpenGameArt","origFile":"Pan Flute D5 1.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["voth-flute","pan-flute","stem","sample-pack","round-robin","one-shot"],"note":"Isolated acoustic pan flute note stem (D5 1) for Voth highland aerophones and modal layering.","duration":6.1,"file":"previews/panflute-stem-pan-flute-d5-1.wav"},{"id":"panflute-stem-pan-flute-e4-1","legacy":null,"title":"Pan Flute Stem E4 1 (Voth / Highlands)","user":"OpenGameArt Community","page":"https://opengameart.org/content/pan-flute","src":"OpenGameArt","origFile":"Pan Flute E4 1.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["voth-flute","pan-flute","stem","sample-pack","round-robin","one-shot"],"note":"Isolated acoustic pan flute note stem (E4 1) for Voth highland aerophones and modal layering.","duration":6.98,"file":"previews/panflute-stem-pan-flute-e4-1.wav"},{"id":"panflute-stem-pan-flute-e5-1","legacy":null,"title":"Pan Flute Stem E5 1 (Voth / Highlands)","user":"OpenGameArt Community","page":"https://opengameart.org/content/pan-flute","src":"OpenGameArt","origFile":"Pan Flute E5 1.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["voth-flute","pan-flute","stem","sample-pack","round-robin","one-shot"],"note":"Isolated acoustic pan flute note stem (E5 1) for Voth highland aerophones and modal layering.","duration":6.7,"file":"previews/panflute-stem-pan-flute-e5-1.wav"},{"id":"panflute-stem-pan-flute-g3-1","legacy":null,"title":"Pan Flute Stem G3 1 (Voth / Highlands)","user":"OpenGameArt Community","page":"https://opengameart.org/content/pan-flute","src":"OpenGameArt","origFile":"Pan Flute G3 1.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["voth-flute","pan-flute","stem","sample-pack","round-robin","one-shot"],"note":"Isolated acoustic pan flute note stem (G3 1) for Voth highland aerophones and modal layering.","duration":6.37,"file":"previews/panflute-stem-pan-flute-g3-1.wav"},{"id":"panflute-stem-pan-flute-g4-1","legacy":null,"title":"Pan Flute Stem G4 1 (Voth / Highlands)","user":"OpenGameArt Community","page":"https://opengameart.org/content/pan-flute","src":"OpenGameArt","origFile":"Pan Flute G4 1.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["voth-flute","pan-flute","stem","sample-pack","round-robin","one-shot"],"note":"Isolated acoustic pan flute note stem (G4 1) for Voth highland aerophones and modal layering.","duration":4.76,"file":"previews/panflute-stem-pan-flute-g4-1.wav"},{"id":"panflute-stem-pan-flute-g5-1","legacy":null,"title":"Pan Flute Stem G5 1 (Voth / Highlands)","user":"OpenGameArt Community","page":"https://opengameart.org/content/pan-flute","src":"OpenGameArt","origFile":"Pan Flute G5 1.wav","license":"cc0","lic":"CC0","credit":"","share":true,"category":"inst.roundrobin","tags":["voth-flute","pan-flute","stem","sample-pack","round-robin","one-shot"],"note":"Isolated acoustic pan flute note stem (G5 1) for Voth highland aerophones and modal layering.","duration":5.86,"file":"previews/panflute-stem-pan-flute-g5-1.wav"},{"id":"nps-yell-fountainpaintpots","legacy":null,"title":"Fountain Paint Pots Boiling Mud Pots","user":"National Park Service (Yellowstone National Park)","page":"https://www.nps.gov/yell/learn/photosmultimedia/sounds-fountainpaintpots.htm","src":"NPS Sound Gallery","origFile":"nps-yell-fountainpaintpots.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"amb.element","tags":["se-basin","siphon-pits","mudpot","geothermal","viscous","boiling","field-recording"],"note":"Viscous, rhythmic bubbling mud cauldrons for Maar crater floors and Siphon vent throats in Siphon Pits.","duration":96.42,"file":"previews/nps-yell-fountainpaintpots.mp3"},{"id":"nps-yell-artistpaintpots","legacy":null,"title":"Artist Paint Pots Viscous Mud Cauldrons","user":"National Park Service (Yellowstone National Park)","page":"https://www.nps.gov/yell/learn/photosmultimedia/sounds-artistpaintpots.htm","src":"NPS Sound Gallery","origFile":"nps-yell-artistpaintpots.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"amb.element","tags":["se-basin","siphon-pits","mudpot","glooping","geothermal","field-recording"],"note":"Thick glooping mineral-rich mud cauldrons venting subterranean gas for Siphon Pits geothermal nodes.","duration":184.18,"file":"previews/nps-yell-artistpaintpots.mp3"},{"id":"nps-yell-norrisblackgrowler","legacy":null,"title":"Norris Black Growler High Pressure Steam Fumarole","user":"National Park Service (Yellowstone National Park)","page":"https://www.nps.gov/yell/learn/photosmultimedia/sounds-blackgrowler.htm","src":"NPS Sound Gallery","origFile":"nps-yell-norrisblackgrowler.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"amb.element","tags":["se-basin","siphon-pits","stalker-gate","fumarole","steam","field-recording"],"note":"High-pressure steam venting through wet basalt talus fissures with a metallic razor-sharp hiss.","duration":31.85,"file":"previews/nps-yell-norrisblackgrowler.mp3"},{"id":"nps-yell-dragonsmouth","legacy":null,"title":"Dragon's Mouth Spring Subterranean Water Surge","user":"National Park Service (Yellowstone National Park)","page":"https://www.nps.gov/yell/learn/photosmultimedia/sounds-dragonsmouth.htm","src":"NPS Sound Gallery","origFile":"nps-yell-dragonsmouth.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"amb.element","tags":["se-basin","siphon-pits","collision-corridor","subterranean","gas-burp","geothermal","field-recording"],"note":"Subterranean thump-whoosh of hydrothermal gas burps and sloshing conduits in deep maar caves.","duration":83.02,"file":"previews/nps-yell-dragonsmouth.mp3"},{"id":"nps-yell-fumaroles","legacy":null,"title":"Norris Porcelain Basin Fumarole Steam","user":"National Park Service (Yellowstone National Park)","page":"https://www.nps.gov/yell/learn/photosmultimedia/sounds-fumaroles.htm","src":"NPS Sound Gallery","origFile":"nps-yell-fumaroles.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"amb.element","tags":["high-rift","siphon-pits","stalker-gate","fumarole","steam","porcelainite","field-recording"],"note":"Continuous pressurized steam release through silica sinter crusts in High Rift and Siphon Pits.","duration":38.06,"file":"previews/nps-yell-fumaroles.mp3"},{"id":"nps-yell-hurricanevent","legacy":null,"title":"Hurricane Vent Binaural Steam Wind Ambience","user":"National Park Service (Yellowstone National Park)","page":"https://www.nps.gov/yell/learn/photosmultimedia/sounds-hurricanevent.htm","src":"NPS Sound Gallery","origFile":"nps-yell-hurricanevent.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"amb.bed","tags":["collision-corridor","stalker-gate","steam","wind-shear","geothermal","binaural","field-recording"],"note":"Dynamic wind tunnel where violent dry winds collide with massive geothermal steam plumes in Breached Diatremes.","duration":97.48,"file":"previews/nps-yell-hurricanevent.mp3"},{"id":"nps-yell-puffnstuff","legacy":null,"title":"Puff 'n Stuff Geyser Rhythm","user":"National Park Service (Yellowstone National Park)","page":"https://www.nps.gov/yell/learn/photosmultimedia/sounds-puffnstuff.htm","src":"NPS Sound Gallery","origFile":"nps-yell-puffnstuff.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"amb.element","tags":["stalker-gate","lake-vapora","hot-spring","geyser","submerged-surge","field-recording"],"note":"Rhythmic surging and chugging of boiling submerged hot springs in Lake Vapora geothermal caldera.","duration":59.97,"file":"previews/nps-yell-puffnstuff.mp3"},{"id":"nps-yell-singinglake","legacy":null,"title":"Singing Lake Ice Resonance","user":"National Park Service (Yellowstone National Park)","page":"https://www.nps.gov/yell/learn/photosmultimedia/sounds-singinglake.htm","src":"NPS Sound Gallery","origFile":"nps-yell-singinglake.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"amb.element","tags":["ne-tharn","copper-glacier","ice-resonance","laser-ping","permafrost","field-recording"],"note":"Eerie laser-like acoustic pinging and booming resonance through expanding ice sheets in NE Tharn.","duration":133.33,"file":"previews/nps-yell-singinglake.mp3"},{"id":"nps-yell-redfox","legacy":null,"title":"Red Fox Barking Call","user":"National Park Service (Yellowstone National Park)","page":"https://www.nps.gov/yell/learn/photosmultimedia/sounds-redfox.htm","src":"NPS Sound Gallery","origFile":"nps-yell-redfox.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"sfx.creature","tags":["nw-lowlands","red-dire-fox","fox","bark","vocalization","field-recording"],"note":"Sharp nocturnal territorial barking and warning calls for the NW Lowlands red dire-fox.","duration":8.69,"file":"previews/nps-yell-redfox.mp3"},{"id":"nps-bison-bellow","legacy":null,"title":"Yellowstone Bison Low Bellow","user":"National Park Service (Yellowstone National Park)","page":"https://www.nps.gov/subjects/sound/sounds-bison.htm","src":"NPS Sound Gallery","origFile":"nps-bison-bellow.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"sfx.creature","tags":["nw-lowlands","outlands","aurochs","bison","bellow","vocalization","field-recording"],"note":"Deep guttural low-frequency bellow and rutting grunt for Lowland aurochs and native plains grazers.","duration":6.36,"file":"previews/nps-bison-bellow.mp3"},{"id":"nps-alligator-bellow","legacy":null,"title":"Everglades Alligator Deep Bellow","user":"National Park Service (Everglades National Park)","page":"https://www.nps.gov/subjects/sound/sounds-alligator.htm","src":"NPS Sound Gallery","origFile":"nps-alligator-bellow.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"sfx.creature","tags":["sw-lowlands","hyperjungle","gharial","caiman","reptilian-bellow","field-recording"],"note":"Infrasonic water-dancing bellow and throat roar for SW Lowlands gharial and Hyperjungle armoured river caiman.","duration":25.63,"file":"previews/nps-alligator-bellow.mp3"},{"id":"nps-bighorn-clash","legacy":null,"title":"Bighorn Sheep Ramming Horns Clash","user":"National Park Service (Zion National Park)","page":"https://www.nps.gov/subjects/sound/sounds-bighorn-ram.htm","src":"NPS Sound Gallery","origFile":"nps-bighorn-clash.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"sfx.creature","tags":["e-badlands","n-highlands","bighorn","ram","clash","foley","field-recording"],"note":"Heavy resonant horn-clash impact report echoing across canyon walls for Badland bighorn and Ridge ibex.","duration":17.69,"file":"previews/nps-bighorn-clash.mp3"},{"id":"nps-elk-bugle","legacy":null,"title":"Rocky Mountain Elk Bugle","user":"National Park Service (Great Sand Dunes National Park)","page":"https://www.nps.gov/subjects/sound/sounds-elk.htm","src":"NPS Sound Gallery","origFile":"nps-elk-bugle.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"sfx.creature","tags":["n-highlands","upland-elk","bugle","vocalization","field-recording"],"note":"Piercing multi-octave bugle call and low chuckle for Upland elk in misty old-growth highland forests.","duration":20.59,"file":"previews/nps-elk-bugle.mp3"},{"id":"nps-river-otter","legacy":null,"title":"River Otter Vocalizations and Splash","user":"National Park Service","page":"https://www.nps.gov/subjects/sound/sounds-otter.htm","src":"NPS Sound Gallery","origFile":"nps-river-otter.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"sfx.creature","tags":["n-highlands","river-otter","chitter","splash","water","field-recording"],"note":"Inquisitive chitters, grunts, and energetic river splashes for N Highlands giant river otter.","duration":13.63,"file":"previews/nps-river-otter.mp3"},{"id":"nps-denali-wolf","legacy":null,"title":"Denali Wolf Pack Howl","user":"National Park Service (Denali National Park)","page":"https://www.nps.gov/subjects/sound/sounds-wolf.htm","src":"NPS Sound Gallery","origFile":"nps-denali-wolf.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"sfx.creature","tags":["n-highlands","grey-highland-wolf","wolf","howl","pack","field-recording"],"note":"Haunting distant pack howling echoing through subalpine boreal transitions for Grey highland wolf.","duration":8.39,"file":"previews/nps-denali-wolf.mp3"},{"id":"nps-bald-eagle","legacy":null,"title":"Bald Eagle Shrill Chatter","user":"National Park Service (Yellowstone National Park)","page":"https://www.nps.gov/subjects/sound/sounds-bald-eagle.htm","src":"NPS Sound Gallery","origFile":"nps-bald-eagle.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"sfx.creature","tags":["n-highlands","sw-lowlands","crag-eagle","raptor","shrill-call","field-recording"],"note":"High shrill chatter and piercing cries for N Highlands crag eagle and SW Lowlands ridge raptor.","duration":2.52,"file":"previews/nps-bald-eagle.mp3"},{"id":"nps-coyotes-pack","legacy":null,"title":"Mojave Coyotes Night Yip Chorus","user":"National Park Service (Mojave National Preserve)","page":"https://www.nps.gov/subjects/sound/sounds-coyotes.htm","src":"NPS Sound Gallery","origFile":"nps-coyotes-pack.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"sfx.creature","tags":["outlands","se-desert","coyote","night-pack","yip-howl","field-recording"],"note":"Nocturnal pack yipping, chattering, and howling for Outlands / Coyote Men desert borders.","duration":9.93,"file":"previews/nps-coyotes-pack.mp3"},{"id":"nps-osprey-whistle","legacy":null,"title":"Osprey Piercing Whistle","user":"National Park Service (Grand Teton National Park)","page":"https://www.nps.gov/subjects/sound/sounds-osprey.htm","src":"NPS Sound Gallery","origFile":"nps-osprey-whistle.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"sfx.creature","tags":["nw-lowlands","marsh-harrier","osprey","whistle-call","field-recording"],"note":"Sharp piercing whistles and aerial diving alarm calls for NW Lowlands marsh harrier.","duration":3.56,"file":"previews/nps-osprey-whistle.mp3"},{"id":"nps-hermit-thrush","legacy":null,"title":"Hermit Thrush Descending Fluting Trill","user":"National Park Service (Yosemite National Park)","page":"https://www.nps.gov/subjects/sound/sounds-hermit-thrush.htm","src":"NPS Sound Gallery","origFile":"nps-hermit-thrush.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"sfx.creature","tags":["loom-chasms","chasm-darter","descending-trill","whistle","vocalization","field-recording"],"note":"Ethereal fluting whistle with descending trills echoing off canyon walls for Loom-Chasms Chasm Darter.","duration":7.14,"file":"previews/nps-hermit-thrush.mp3"},{"id":"nps-glba-ice-beach","legacy":null,"title":"Glacier Bay Ice on Beach Wash","user":"National Park Service (Glacier Bay National Park)","page":"https://www.nps.gov/glba/learn/nature/glaciers-soundscape-gallery.htm","src":"NPS Sound Gallery","origFile":"nps-glba-ice-beach.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"amb.element","tags":["copper-glacier","glacier-bay","ice-wash","sandur","field-recording"],"note":"Meltwater lapping against stranded glacial bergs and outwash gravel plain in Copper Glacier proglacial tarn.","duration":124.57,"file":"previews/nps-glba-ice-beach.mp3"},{"id":"nps-glba-seltzer","legacy":null,"title":"Bergy Seltzer Pressurized Ice Bubbles Popping","user":"National Park Service (Glacier Bay National Park)","page":"https://www.nps.gov/glba/learn/nature/glaciers-soundscape-gallery.htm","src":"NPS Sound Gallery","origFile":"nps-glba-seltzer.mp3","license":"pd-usgov","lic":"Public domain","credit":"","share":true,"category":"amb.element","tags":["high-rift","copper-glacier","acid-pool","ice-fizz","seltzer","field-recording"],"note":"Effervescent acoustic fizz of ancient pressurized gas bubbles escaping melting ice / simmering acid pools.","duration":15.73,"file":"previews/nps-glba-seltzer.mp3"},{"id":"lotsofsounds-fs-555737","legacy":null,"title":"Canyon River Flow","user":"Lots of Sounds / Freesound #555737","page":"https://freesound.org/s/555737/","src":"Freesound","origFile":"lotsofsounds-fs-555737.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.element","tags":["loom-chasms","collision-corridor","canyon","river","flow","water","field-recording"],"note":"Rushing river through a narrow basalt gorge for Loom-Chasms graben floors and Collision Corridor.","duration":55.06,"file":"previews/lotsofsounds-fs-555737.mp3"},{"id":"lotsofsounds-fs-274259","legacy":null,"title":"Waterfall Loop","user":"Lots of Sounds / Freesound #274259","page":"https://freesound.org/s/274259/","src":"Freesound","origFile":"lotsofsounds-fs-274259.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.element","tags":["high-rift","collision-corridor","waterfall","cataract","loop","water","field-recording"],"note":"Fast-flowing multi-tiered waterfall loop for High Rift Opaline Cataract and subterranean swallow sinks.","duration":79.95,"file":"previews/lotsofsounds-fs-274259.mp3"},{"id":"lotsofsounds-fs-450755","legacy":null,"title":"Hawaii Ocean Waves","user":"Lots of Sounds / Freesound #450755","page":"https://freesound.org/s/450755/","src":"Freesound","origFile":"lotsofsounds-fs-450755.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.bed","tags":["the-arch","exposed-seamounts","ocean","surf","breaker","waves","sea-cliff","field-recording"],"note":"Colossal ocean breakers and surging coastal surf colliding with basalt sea-stacks in The Arch.","duration":131.52,"file":"previews/lotsofsounds-fs-450755.mp3"},{"id":"lotsofsounds-fs-457318","legacy":null,"title":"Autumn Wind Dry Leaves","user":"Lots of Sounds / Freesound #457318","page":"https://freesound.org/s/457318/","src":"Freesound","origFile":"lotsofsounds-fs-457318.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.bed","tags":["loom-chasms","weavers-cradle","loess","steppe-wind","breeze","dry","field-recording"],"note":"Dry golden steppe breeze sweeping across high loess benches and rustling weaver-spore tendrils.","duration":61.8,"file":"previews/lotsofsounds-fs-457318.mp3"},{"id":"lotsofsounds-fs-22331","legacy":null,"title":"Hollow Empty Wind","user":"Lots of Sounds / Freesound #22331","page":"https://freesound.org/s/22331/","src":"Freesound","origFile":"lotsofsounds-fs-22331.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.bed","tags":["loom-chasms","siphon-pits","maar-crater","hollow-wind","deep-graben","ambience"],"note":"Hollow acoustic resonance within deep maar crater amphitheatres and 180m basalt horst chasms.","duration":49.47,"file":"previews/lotsofsounds-fs-22331.mp3"},{"id":"lotsofsounds-fs-104320","legacy":null,"title":"Simple Desert Wind","user":"Lots of Sounds / Freesound #104320","page":"https://freesound.org/s/104320/","src":"Freesound","origFile":"lotsofsounds-fs-104320.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.bed","tags":["loom-chasms","the-catch","se-desert","desert-wind","salt-playa","ambience"],"note":"Minimal heat-baked desert breeze with fine salt/sand grains for Lake Nim halite sump and The Catch.","duration":70.03,"file":"previews/lotsofsounds-fs-104320.mp3"},{"id":"lotsofsounds-fs-448196","legacy":null,"title":"Iceland Wind And Rain","user":"Lots of Sounds / Freesound #448196","page":"https://freesound.org/s/448196/","src":"Freesound","origFile":"lotsofsounds-fs-448196.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.bed","tags":["copper-glacier","ne-tharn","blizzard","katabatic-wind","storm","field-recording"],"note":"Subpolar glacial storm and howling katabatic gales sweeping down Copper Glacier moraine loops.","duration":275.12,"file":"previews/lotsofsounds-fs-448196.mp3"},{"id":"lotsofsounds-fs-222521","legacy":null,"title":"Earthquake Cracking","user":"Lots of Sounds / Freesound #222521","page":"https://freesound.org/s/222521/","src":"Freesound","origFile":"lotsofsounds-fs-222521.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.element","tags":["arachnoid-network","stalker-gate","ne-tharn","earthquake","cracking","tectonic-rumble","sfx"],"note":"Deep rumbling subterranean tectonic settling and thermal bedrock fracture reports in concentric scarps.","duration":17.6,"file":"previews/lotsofsounds-fs-222521.mp3"},{"id":"lotsofsounds-fs-383654","legacy":null,"title":"Electricity Crackling","user":"Lots of Sounds / Freesound #383654","page":"https://freesound.org/s/383654/","src":"Freesound","origFile":"lotsofsounds-fs-383654.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.element","tags":["stalker-gate","lake-vapora","steam-plume","electrical-crackling","static","sfx"],"note":"Static electrical crackling in dense mineralized steam plumes around Lake Vapora.","duration":9.25,"file":"previews/lotsofsounds-fs-383654.mp3"},{"id":"lotsofsounds-fs-567249","legacy":null,"title":"Rocks Bricks Falling","user":"Lots of Sounds / Freesound #567249","page":"https://freesound.org/s/567249/","src":"Freesound","origFile":"lotsofsounds-fs-567249.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.move","tags":["stalker-gate","collision-corridor","scree","rockfall","porcelainite","clatter","sfx"],"note":"Clattering basalt scree slides and shattered porcelainite chert needles clinking underfoot.","duration":7.42,"file":"previews/lotsofsounds-fs-567249.mp3"},{"id":"lotsofsounds-fs-352870","legacy":null,"title":"Footsteps Dirt Gravel","user":"Lots of Sounds / Freesound #352870","page":"https://freesound.org/s/352870/","src":"Freesound","origFile":"lotsofsounds-fs-352870.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.move","tags":["loom-chasms","siphon-pits","scoria","loess","foley","footsteps","walk"],"note":"Substrate locomotion foley: crunching on vesicular scoria cinders and dry loess silt paths.","duration":54.77,"file":"previews/lotsofsounds-fs-352870.mp3"},{"id":"lotsofsounds-fs-564957","legacy":null,"title":"Monster Creature Sound Effect","user":"Lots of Sounds / Freesound #564957","page":"https://freesound.org/s/564957/","src":"Freesound","origFile":"lotsofsounds-fs-564957.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.creature","tags":["siphon-pits","scoria-burrower","hexapod","warning-snarl","guttural","sfx"],"note":"Deep guttural warning snarl and thoracic hiss for Siphon Pits Scoria Burrower.","duration":8.39,"file":"previews/lotsofsounds-fs-564957.mp3"},{"id":"lotsofsounds-fs-145786","legacy":null,"title":"Rope Cracking Tension","user":"Lots of Sounds / Freesound #145786","page":"https://freesound.org/s/145786/","src":"Freesound","origFile":"lotsofsounds-fs-145786.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.move","tags":["loom-chasms","weavers-cradle","settlement-foley","tension-loom","rope-creak","harness"],"note":"Creak of massive wooden tension looms and heavy hexapod draft harnesses under load in Ostrukh.","duration":35.23,"file":"previews/lotsofsounds-fs-145786.mp3"},{"id":"lotsofsounds-fs-87980","legacy":null,"title":"Coffee Grinder Several Grinding Durations","user":"Lots of Sounds / Freesound #87980","page":"https://freesound.org/s/87980/","src":"Freesound","origFile":"lotsofsounds-fs-87980.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.move","tags":["loom-chasms","weavers-cradle","settlement-foley","stone-quern","grain-grinding","sfx"],"note":"Low rhythmic grinding of stone grain querns in Ostrukh-on-Water and Spindle Fan settlement areas.","duration":19.49,"file":"previews/lotsofsounds-fs-87980.mp3"},{"id":"lotsofsounds-fs-9508","legacy":null,"title":"Water Splash","user":"Lots of Sounds / Freesound #9508","page":"https://freesound.org/s/9508/","src":"Freesound","origFile":"lotsofsounds-fs-9508.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.creature","tags":["nw-lowlands","ria-river","giant-beaver","tail-slap","water-splash","sfx"],"note":"Sharp water slap report for NW Lowlands giant beaver tail-warning and river hexapod dens.","duration":1.04,"file":"previews/lotsofsounds-fs-9508.mp3"},{"id":"lotsofsounds-fs-332722","legacy":null,"title":"Night in Costa Rican Cloud Forest","user":"Lots of Sounds / Freesound #332722","page":"https://freesound.org/s/332722/","src":"Freesound","origFile":"lotsofsounds-fs-332722.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.bed","tags":["s-highlands","cloud-forest","monteverde","nocturnal-bed","insects","nature","field-recording"],"note":"Dense nocturnal cloud forest bed with mist, dripping moisture, and layered understory resonance for S Highlands.","duration":165.68,"file":"previews/lotsofsounds-fs-332722.mp3"},{"id":"lotsofsounds-fs-344204","legacy":null,"title":"Jungle River Daytime","user":"Lots of Sounds / Freesound #344204","page":"https://freesound.org/s/344204/","src":"Freesound","origFile":"lotsofsounds-fs-344204.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"amb.bed","tags":["ria-river","hyperjungle","fluvial","river-canopy","flowing-water","field-recording"],"note":"Surging riparian river current with gallery forest canopy breeze for Ria River Valley and Hyperjungle brook.","duration":38.08,"file":"previews/lotsofsounds-fs-344204.mp3"},{"id":"lotsofsounds-fs-260881","legacy":null,"title":"Cat Purring Close","user":"Lots of Sounds / Freesound #260881","page":"https://freesound.org/s/260881/","src":"Freesound","origFile":"lotsofsounds-fs-260881.mp3","license":"cc0","lic":"CC0","credit":"","share":true,"category":"sfx.creature","tags":["siphon-pits","siphon-tree","symbiont","sub-bass-purr","hexapod-vibration","field-recording"],"note":"Low-frequency continuous purring vibration source for Siphon-tree symbiont anchored in geothermal vents.","duration":89.55,"file":"previews/lotsofsounds-fs-260881.mp3"}],"legacy":{"76454":"fs-76454","123044":"fs-123044","171945":"fs-171945","201502":"fs-201502","202876":"fs-202876","240549":"fs-240549","256873":"fs-256873","270411":"fs-270411","271673":"fs-271673","333225":"fs-333225","394966":"fs-394966","408650":"fs-408650","414248":"fs-414248","423711":"fs-423711","424763":"fs-424763","429590":"fs-429590","437955":"fs-437955","454356":"fs-454356","462863":"fs-462863","466955":"fs-466955","474421":"fs-474421","477400":"fs-477400","486390":"fs-486390","486437":"fs-486437","493058":"fs-493058","498407":"fs-498407","513290":"fs-513290","519662":"fs-519662","520882":"fs-520882","523906":"fs-523906","524918":"fs-524918","527844":"fs-527844","547898":"fs-547898","548490":"fs-548490","570203":"fs-570203","572768":"fs-572768","574139":"fs-574139","574328":"fs-574328","574555":"fs-574555","575899":"fs-575899","576082":"fs-576082","577366":"fs-577366","581638":"fs-581638","615748":"fs-615748","621135":"fs-621135","635951":"fs-635951","637064":"fs-637064","637065":"fs-637065","669717":"fs-669717","670270":"fs-670270","675432":"fs-675432","701135":"fs-701135","724207":"fs-724207","724581":"fs-724581","725450":"fs-725450","725451":"fs-725451","734531":"fs-734531","742498":"fs-742498","746557":"fs-746557","748256":"fs-748256","751848":"fs-751848","755272":"fs-755272","755275":"fs-755275","779565":"fs-779565","804503":"fs-804503","804838":"fs-804838","806571":"fs-806571","806572":"fs-806572","808163":"fs-808163","811205":"fs-811205","812933":"fs-812933","814851":"fs-814851","814852":"fs-814852","817623":"fs-817623","817925":"fs-817925","827925":"fs-827925","831713":"fs-831713","850650":"fs-850650","864090":"fs-864090","867031":"fs-867031","867584":"fs-867584","868995":"fs-868995","870582":"fs-870582","871624":"fs-871624","871650":"fs-871650","citizendj-variety-stage-mimicry":"citizendj-variety-stage-mimicry","ftus-apes-library":"ftus-apes-library","ftus-bamboo-thailand":"ftus-bamboo-thailand","ftus-bat-cave-thailand":"ftus-bat-cave-thailand","ftus-cicada-insects":"ftus-cicada-insects","ftus-costa-rica-howlers":"ftus-costa-rica-howlers","ftus-croaking-frog-chorus":"ftus-croaking-frog-chorus","ftus-dark-drone":"ftus-dark-drone","ftus-flying-foxes":"ftus-flying-foxes","ftus-frogs-thailand":"ftus-frogs-thailand","ftus-hollow-bamboo":"ftus-hollow-bamboo","ftus-house-gecko":"ftus-house-gecko","ftus-insect-wings":"ftus-insect-wings","ftus-night-rainforest-thailand":"ftus-night-rainforest-thailand","ftus-phong-nha-vietnam":"ftus-phong-nha-vietnam","ftus-spooky-wind-costa-rica":"ftus-spooky-wind-costa-rica","ftus-underwater":"ftus-underwater","ftus-wetland-malaysia":"ftus-wetland-malaysia","ia-bullfrog-swamp-twang":"ia-bullfrog-swamp-twang","ia-cicada-loud-song":"ia-cicada-loud-song","ia-gibbon-squeals":"ia-gibbon-squeals","ia-porcupine-grunts-quills":"ia-porcupine-grunts-quills","inat-katydid":"inat-katydid","inat-poison-frog":"inat-poison-frog","nps-alligator":"nps-alligator","nps-anhinga":"nps-anhinga","nps-bees":"nps-bees","nps-boreal-chorus-frogs":"nps-boreal-chorus-frogs","nps-common-poorwill":"nps-common-poorwill","nps-common-raven":"nps-common-raven","nps-crickets":"nps-crickets","nps-dawn-chorus":"nps-dawn-chorus","nps-elk":"nps-elk","nps-grasshopper":"nps-grasshopper","nps-green-treefrog":"nps-green-treefrog","nps-humpback":"nps-humpback","nps-pigfrog":"nps-pigfrog","nps-ptarmigan":"nps-ptarmigan","nps-rain":"nps-rain","nps-sandhill-crane":"nps-sandhill-crane","nps-sandhill-cranes":"nps-sandhill-cranes","nps-spadefoot-toad":"nps-spadefoot-toad","nps-spotted-bat":"nps-spotted-bat","nps-spotted-owl":"nps-spotted-owl","nps-uau-petrel":"nps-uau-petrel","nps-wilsons-snipe":"nps-wilsons-snipe","sonniss-biohazard-creature":"sonniss-biohazard-creature","sonniss-biohazard-insects":"sonniss-biohazard-insects","sonniss-camel-gargle":"sonniss-camel-gargle","sonniss-forest-creak":"sonniss-forest-creak","sonniss-india-jungle-insects":"sonniss-india-jungle-insects","sonniss-india-rice-frogs":"sonniss-india-rice-frogs","sonniss-mangrove-dusk":"sonniss-mangrove-dusk","sonniss-night-creature":"sonniss-night-creature","sonniss-rainforest-morning":"sonniss-rainforest-morning","sonniss-rainforest-night":"sonniss-rainforest-night","sonniss-ringing-tree":"sonniss-ringing-tree","sonniss-rio-monkeys":"sonniss-rio-monkeys","sonniss-rwanda-crickets":"sonniss-rwanda-crickets","sonniss-thailand-cicadas":"sonniss-thailand-cicadas","sonniss-thailand-rain":"sonniss-thailand-rain","sonniss-wetland-frogs":"sonniss-wetland-frogs","sonniss-whistling-wind":"sonniss-whistling-wind","wmc-bat-feeding-buzz":"wmc-bat-feeding-buzz","wmc-cicada-orni":"wmc-cicada-orni","wmc-finnish-bush-crickets":"wmc-finnish-bush-crickets","wmc-hoary-bat-chirps":"wmc-hoary-bat-chirps","wmc-nz-cicada-in-hand":"wmc-nz-cicada-in-hand"}};
const $ = id => document.getElementById(id);
function el(tag, cls, html) { const e = document.createElement(tag); if (cls) e.className = cls; if (html != null) e.innerHTML = html; return e; }
function esc(s) { return String(s).replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c])); }
const fmt = s => { s = Math.max(0, Math.round(s)); return Math.floor(s / 60) + ':' + String(s % 60).padStart(2, '0'); };
const secs = v => (v < 10 ? v.toFixed(2) : v.toFixed(1)) + ' s';
const clamp = (v, lo, hi) => Math.min(hi, Math.max(lo, v));
const st2r = st => Math.pow(2, st / 12);
const uid = () => Math.random().toString(36).slice(2, 10);
function mulberry32(a) { return () => { a |= 0; a = a + 0x6D2B79F5 | 0; let t = Math.imul(a ^ a >>> 15, 1 | a); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296; }; }
function hashStr(s) { let h = 2166136261; for (let i = 0; i < s.length; i++) { h ^= s.charCodeAt(i); h = Math.imul(h, 16777619); } return h >>> 0; }
function css(name) { return getComputedStyle(document.documentElement).getPropertyValue(name).trim(); }
const PLAY = '<svg viewBox="0 0 16 16"><path d="M4 2l10 6-10 6z"/></svg>';
const PAUSE = '<svg viewBox="0 0 16 16"><path d="M3 2h4v12H3zM9 2h4v12H9z"/></svg>';
const CLIPS = {};
let commentsOn = false, downloadsApi = null;
window.openComments = () => {};

/* ---------- audio core: context, pitch shifter, decoding ---------- */
/* Pitch shift without changing speed: two read heads sweep a short delay line under Hann windows that sum to one. */
const WORKLET = `class PS extends AudioWorkletProcessor {
  static get parameterDescriptors() { return [{ name: 'ratio', defaultValue: 1, minValue: 0.25, maxValue: 4 }]; }
  constructor() { super(); this.N = 1 << 15; this.b = [new Float32Array(this.N), new Float32Array(this.N)]; this.w = 0; this.ph = 0; this.W = 2048; }
  read(b, pos) { const N = this.N; pos = (pos % N + N) % N; const i = Math.floor(pos), f = pos - i; return b[i] * (1 - f) + b[(i + 1) & (N - 1)] * f; }
  process(ins, outs, prm) {
    const inp = ins[0], out = outs[0], r = prm.ratio[0], n = out[0].length, W = this.W;
    for (let i = 0; i < n; i++) {
      for (let c = 0; c < 2; c++) { const ch = inp[c] || inp[0]; this.b[c][this.w] = ch ? ch[i] : 0; }
      if (Math.abs(r - 1) < 1e-4) { for (let c = 0; c < out.length; c++) out[c][i] = this.b[c & 1][this.w]; }
      else {
        this.ph += (1 - r) / W; this.ph -= Math.floor(this.ph);
        const p2 = (this.ph + 0.5) % 1, g1 = Math.sin(Math.PI * this.ph) ** 2, g2 = Math.sin(Math.PI * p2) ** 2;
        for (let c = 0; c < out.length; c++) { const b = this.b[c & 1]; out[c][i] = this.read(b, this.w - this.ph * W) * g1 + this.read(b, this.w - p2 * W) * g2; }
      }
      this.w = (this.w + 1) & (this.N - 1);
    }
    return true;
  }
}
registerProcessor('pitch-shift', PS);`;
let ctx = null;
function audioCtx() {
  if (!ctx) ctx = new (window.AudioContext || window.webkitAudioContext)();
  if (ctx.state === 'suspended') ctx.resume();
  return ctx;
}
const wk = new WeakMap(); let wkUrl = null;
function ensureWorklet(c) {
  if (!wk.has(c)) {
    if (!wkUrl) wkUrl = URL.createObjectURL(new Blob([WORKLET], { type: 'application/javascript' }));
    wk.set(c, (c.audioWorklet ? c.audioWorklet.addModule(wkUrl) : Promise.reject(new Error('no worklet')))
      .then(() => true).catch(() => { document.body.classList.add('no-pitch'); return false; }));
  }
  return wk.get(c);
}
function makeShifter(c, st) {
  const n = new AudioWorkletNode(c, 'pitch-shift', { numberOfInputs: 1, numberOfOutputs: 1, outputChannelCount: [2] });
  n.parameters.get('ratio').value = st2r(st || 0); return n;
}
/* Decoded clips, a few at a time. Long recordings decode at half rate to keep memory sane. */
const decoded = new Map();
function getClipOrCutMeta(id) {
  if (!id) return null;
  if (typeof CLIPS !== 'undefined' && CLIPS[id]) return CLIPS[id];
  const catalogMatch = (typeof DATA !== 'undefined' && DATA.clips) ? DATA.clips.find(x => x.id === id) : null;
  if (catalogMatch) return catalogMatch;
  const cuts = typeof localCuts !== 'undefined' ? [...(localCuts || []), ...(sharedCuts || [])] : [];
  const cut = cuts.find(x => x.id === id);
  if (cut) {
    const parent = (typeof CLIPS !== 'undefined' && CLIPS[cut.clip]) ? CLIPS[cut.clip] : {};
    return {
      id: cut.id,
      title: cut.name || 'Cut Clip',
      category: parent.category || 'cut',
      duration: Math.max(0.05, (cut.end || 0) - (cut.start || 0)),
      isCut: true,
      cut: cut,
      fx: (cut && cut.fx) ? cut.fx : {}
    };
  }
  return null;
}

function decode(id) {
  if (decoded.has(id)) { const p = decoded.get(id); decoded.delete(id); decoded.set(id, p); return p; }
  const cut = typeof localCuts !== 'undefined' ? [...(localCuts || []), ...(sharedCuts || [])].find(x => x.id === id) : null;
  if (cut) {
    const getBaseBuf = (cut.chain && cut.chain.length)
      ? Promise.all(cut.chain.map(item => decode(item.id))).then(bufs => concatBuffers(bufs, cut.chainXf != null ? cut.chainXf : 0.5, cut.chain.map(item => item.vol != null ? item.vol : 1.0)))
      : decode(cut.clip);
    const p = getBaseBuf.then(parentBuf => {
      const start = clamp(cut.start || 0, 0, parentBuf.duration);
      const end = clamp(cut.end || parentBuf.duration, start + 0.05, parentBuf.duration);
      let sliced = slice(parentBuf, start, end);
      if (cut.xf > 0) sliced = loopable(sliced, cut.xf);
      return sliced;
    });
    p.catch(() => decoded.delete(id));
    decoded.set(id, p);
    while (decoded.size > 8) decoded.delete(decoded.keys().next().value);
    return p;
  }
  const c = CLIPS[id];
  if (!c) return Promise.reject(new Error('That clip is not on this page.'));
  const rate = c.duration > 240 ? 22050 : 44100;
  const p = fetch(c.file).then(r => { if (!r.ok) throw new Error('Could not load ' + c.title + '.'); return r.arrayBuffer(); })
    .then(ab => new OfflineAudioContext(2, 1, rate).decodeAudioData(ab));
  p.catch(() => decoded.delete(id));
  decoded.set(id, p);
  while (decoded.size > 8) decoded.delete(decoded.keys().next().value);
  return p;
}
function mkBuf(ch, n, sr) { return new AudioBuffer({ numberOfChannels: ch, length: Math.max(1, n), sampleRate: sr }); }
function slice(b, s, e) {
  const sr = b.sampleRate, a = clamp(Math.round(s * sr), 0, b.length - 1), z = clamp(Math.round(e * sr), a + 1, b.length);
  const o = mkBuf(b.numberOfChannels, z - a, sr);
  for (let c = 0; c < b.numberOfChannels; c++) o.copyToChannel(b.getChannelData(c).subarray(a, z), c);
  return o;
}
/* Makes a buffer loop cleanly: its last xf seconds are crossfaded into its start, and the buffer gets that much shorter. */
function loopable(b, xf) {
  const X = Math.min(Math.round(xf * b.sampleRate), Math.floor(b.length / 2));
  if (X < 2) return b;
  const n = b.length - X, o = mkBuf(b.numberOfChannels, n, b.sampleRate);
  for (let c = 0; c < b.numberOfChannels; c++) {
    const d = b.getChannelData(c), od = new Float32Array(n); od.set(d.subarray(0, n));
    for (let i = 0; i < X; i++) { const t = i / X; od[i] = d[i] * Math.sin(t * Math.PI / 2) + d[n + i] * Math.cos(t * Math.PI / 2); }
    o.copyToChannel(od, c);
  }
  return o;
}
function reversed(b) {
  const o = mkBuf(b.numberOfChannels, b.length, b.sampleRate);
  for (let c = 0; c < b.numberOfChannels; c++) { const d = b.getChannelData(c).slice(); d.reverse(); o.copyToChannel(d, c); }
  return o;
}
const derived = new Map();
async function trackBuffer(src, opt) {
  const key = [src.clip, src.start, src.end, opt.xf || 0, opt.rev ? 1 : 0].join('|');
  if (derived.has(key)) return derived.get(key);
  const base = await decode(src.clip);
  let b = (src.start > 0 || (src.end > 0 && src.end < base.duration)) ? slice(base, src.start, src.end > 0 ? src.end : base.duration) : base;
  if (opt.xf > 0) b = loopable(b, opt.xf);
  if (opt.rev) b = reversed(b);
  derived.set(key, b);
  while (derived.size > 24) derived.delete(derived.keys().next().value);
  return b;
}
function srcLength(src) {
  const c = CLIPS[src.clip]; if (!c) return 0;
  const end = src.end > 0 ? Math.min(src.end, c.duration) : c.duration;
  return Math.max(0.01, end - src.start);
}

/* ---------- Library: the catalogue, filtered and sorted ---------- */
const players = new Map();
const board = $('board'), status = $('status');
DATA.clips.forEach(c => { CLIPS[c.id] = c; });
const CAT = {}; DATA.categories.forEach(c => { CAT[c.id] = c; });
const total = DATA.clips.length;
function updateStatus() {
  const n = [...players.values()].filter(p => p.a && !p.a.paused).length;
  status.innerHTML = total + ' clips &middot; scene: ' + scene.tracks.length + (scene.tracks.length === 1 ? ' track' : ' tracks') +
    (n ? ' &middot; <b>' + n + ' playing</b>' : '') + (live ? ' &middot; <b>scene playing</b>' : '');
}
/* Usage notes: per clip, {status, use, text, by, at}. Shared through the db ('notes', one document per clip id); kept in
   this browser when the db is out of reach. */
const LS_NOTES = 'krator-audio-lab-notes';
let notes = {}, localNotes = (() => { try { return JSON.parse(localStorage.getItem(LS_NOTES) || '{}'); } catch (e) { return {}; } })();
const noteOf = id => notes[id] || localNotes[id] || null;
const statusOf = id => (noteOf(id) || {}).status || 'candidate';
/* Which groups are folded, and the filters, per viewer. */
const LS_FOLD = 'krator-audio-lab-folded', LS_FILT = 'krator-audio-lab-filters';
const folded = new Set((() => { try { return JSON.parse(localStorage.getItem(LS_FOLD) || '[]'); } catch (e) { return []; } })());
function saveFolded() { try { localStorage.setItem(LS_FOLD, JSON.stringify([...folded])); } catch (e) {} }
function foldAll(open) { document.querySelectorAll('#board details.grp').forEach(d => { d.open = open; }); }
const LENS = [['', 'Any length'], ['0-5', 'Under 5 s'], ['5-30', '5 to 30 s'], ['30-120', '30 s to 2 min'], ['120-600', '2 to 10 min'], ['600-99999', 'Over 10 min']];
const SORTS = [['category', 'Category'], ['title', 'Title'], ['creator', 'Creator'], ['duration', 'Shortest first'], ['-duration', 'Longest first'], ['status', 'Status']];
const LICS = [['', 'Any license'], ['free', 'CC0 and public domain'], ['by', 'CC BY (credit)'], ['rf', 'Royalty-free (local only)']];
let filt = { q: '', cat: '', lic: '', status: '', len: '', sort: 'category', group: true, hideMulti: true, tags: [] };
try { Object.assign(filt, JSON.parse(localStorage.getItem(LS_FILT) || '{}')); } catch (e) {}
function saveFilt() { try { localStorage.setItem(LS_FILT, JSON.stringify(filt)); } catch (e) {} }
function fillFilters() {
  const opt = (s, v, l) => { const o = el('option', '', esc(l)); o.value = v; s.appendChild(o); };
  const counts = {}; DATA.clips.forEach(c => { counts[c.category] = (counts[c.category] || 0) + 1; });
  const cs = $('lib-cat'); opt(cs, '', 'All (' + total + ')');
  DATA.categories.forEach(c => { if (counts[c.id]) opt(cs, c.id, c.name + ' (' + counts[c.id] + ')'); });
  LICS.forEach(([v, l]) => opt($('lib-lic'), v, l));
  const ss = $('lib-status'); opt(ss, '', 'Any status'); DATA.statuses.forEach(s => opt(ss, s, s[0].toUpperCase() + s.slice(1))); opt(ss, 'noted', 'Has a note');
  LENS.forEach(([v, l]) => opt($('lib-len'), v, l));
  SORTS.forEach(([v, l]) => opt($('lib-sort'), v, l));
  $('lib-q').value = filt.q; $('lib-cat').value = filt.cat; $('lib-lic').value = filt.lic; $('lib-status').value = filt.status;
  $('lib-len').value = filt.len; $('lib-sort').value = filt.sort; $('lib-group').checked = filt.group;
  if ($('lib-hide-multisamples')) $('lib-hide-multisamples').checked = filt.hideMulti !== false;
  let qt = null;
  $('lib-q').oninput = () => { clearTimeout(qt); qt = setTimeout(() => { filt.q = $('lib-q').value; renderLibrary(); }, 150); };
  [['lib-cat', 'cat'], ['lib-lic', 'lic'], ['lib-status', 'status'], ['lib-len', 'len'], ['lib-sort', 'sort']].forEach(([id, k]) => { $(id).onchange = () => { filt[k] = $(id).value; renderLibrary(); }; });
  $('lib-group').onchange = () => { filt.group = $('lib-group').checked; renderLibrary(); };
  if ($('lib-hide-multisamples')) $('lib-hide-multisamples').onchange = () => { filt.hideMulti = $('lib-hide-multisamples').checked; renderLibrary(); };
  $('lib-clear').onclick = () => { filt = { q: '', cat: '', lic: '', status: '', len: '', sort: filt.sort, group: filt.group, tags: [] };
    $('lib-q').value = ''; ['lib-cat', 'lib-lic', 'lib-status', 'lib-len'].forEach(id => { $(id).value = ''; }); renderLibrary(); };
}
const SEARCH_ALIASES = {
  'alient': 'alien', 'taking': 'talking', 'geiger': 'geiger', 'rad': 'radiation', 'soundscape': 'soundscapes'
};
function normSearchToken(w) { return SEARCH_ALIASES[w] || w; }
function matching() {
  const rawQ = filt.q.toLowerCase().trim();
  const words = rawQ ? rawQ.split(/[\s_/-]+/).filter(Boolean) : [];
  const len = filt.len ? filt.len.split('-').map(Number) : null;
  const hideMulti = filt.hideMulti !== false;
  const searchTargetsRR = words.some(w => ['tine', 'robin', 'stem', 'sample', 'pack'].includes(w));
  return DATA.clips.filter(c => {
    if (hideMulti && filt.cat !== 'inst.roundrobin' && !searchTargetsRR) {
      if (c.category === 'inst.roundrobin') return false;
    }
    if (filt.cat && c.category !== filt.cat) return false;
    if (filt.lic === 'free' && !(c.license === 'cc0' || c.license.startsWith('pd-'))) return false;
    if (filt.lic === 'by' && !c.license.startsWith('cc-by')) return false;
    if (filt.lic === 'rf' && !c.license.startsWith('rf-')) return false;
    if (filt.status === 'noted') { const n = noteOf(c.id); if (!n || !(n.text || n.use)) return false; }
    else if (filt.status && statusOf(c.id) !== filt.status) return false;
    if (len && !(c.duration >= len[0] && c.duration < len[1])) return false;
    for (const t of filt.tags) if (!c.tags.includes(t)) return false;
    if (words.length) {
      const n = noteOf(c.id) || {};
      const hay = [
        c.id, c.title, c.user, c.note, c.tags.join(' '), c.category, c.src,
        c.page || '', c.origFile || '', c.file || '', n.use, n.text
      ].join(' ').toLowerCase();
      const hayNorm = hay.replace(/[-_./]/g, ' ');
      for (const rawW of words) {
        const w = normSearchToken(rawW);
        const match = hay.includes(rawW) || hay.includes(w) || hayNorm.includes(rawW) || hayNorm.includes(w);
        if (!match) {
          if (w.length >= 5) {
            const prefix = w.slice(0, 4);
            if (!hay.includes(prefix) && !hayNorm.includes(prefix)) return false;
          } else {
            return false;
          }
        }
      }
    }
    return true;
  });
}
function sorted(list) {
  const key = filt.sort.replace('-', ''), desc = filt.sort.startsWith('-'), ord = {};
  DATA.categories.forEach((c, i) => { ord[c.id] = i; });
  const v = c => key === 'category' ? ord[c.category] * 1e6 + 0 : key === 'creator' ? (c.user || '').toLowerCase() : key === 'status' ? DATA.statuses.indexOf(statusOf(c.id)) : key === 'duration' ? c.duration : c.title.toLowerCase();
  return list.slice().sort((a, b) => { let x = v(a), y = v(b), r = x < y ? -1 : x > y ? 1 : 0; if (!r) r = a.title.toLowerCase() < b.title.toLowerCase() ? -1 : 1; return desc ? -r : r; });
}
function renderTags(list) {
  const box = $('lib-tags'), count = {};
  list.forEach(c => c.tags.forEach(t => { count[t] = (count[t] || 0) + 1; }));
  filt.tags.forEach(t => { if (!count[t]) count[t] = 0; });
  const top = Object.keys(count).sort((a, b) => filt.tags.includes(b) - filt.tags.includes(a) || count[b] - count[a] || (a < b ? -1 : 1)).slice(0, 36);
  box.textContent = '';
  top.forEach(t => {
    const b = el('button', 'chip', esc(t) + ' <span>' + count[t] + '</span>'); b.type = 'button';
    b.setAttribute('aria-pressed', filt.tags.includes(t));
    b.onclick = () => { filt.tags = filt.tags.includes(t) ? filt.tags.filter(x => x !== t) : [...filt.tags, t]; renderLibrary(); };
    box.appendChild(b);
  });
}
const PAGE = 60, shownIn = {};
function renderLibrary() {
  saveFilt();
  const list = sorted(matching());
  renderTags(list);
  $('lib-count').textContent = list.length + ' of ' + DATA.clips.length + ' clips';
  board.textContent = '';
  if (!list.length) { board.appendChild(el('p', 'empty', 'No clip matches these filters.')); return; }
  const groups = [];
  if (filt.group) DATA.categories.forEach(cat => { const g = list.filter(c => c.category === cat.id); if (g.length) groups.push({ key: cat.id, name: cat.name, blurb: cat.blurb, clips: g }); });
  else groups.push({ key: 'all', name: 'All matching clips', blurb: '', clips: list });
  for (const g of groups) {
    const sec = el('details', 'grp'); sec.open = filt.q ? true : !folded.has(g.key);
    const sum = el('summary'); sum.append(el('h2', '', esc(g.name)), el('span', 'count', g.clips.length + (g.clips.length === 1 ? ' clip' : ' clips')));
    sec.appendChild(sum);
    sec.addEventListener('toggle', () => { if (!filt.q) { sec.open ? folded.delete(g.key) : folded.add(g.key); saveFolded(); } });
    if (g.blurb) sec.appendChild(el('p', '', esc(g.blurb)));
    const ul = el('div', 'strips'); sec.appendChild(ul);
    const n = Math.max(PAGE, shownIn[g.key] || 0);
    g.clips.slice(0, n).forEach(c => ul.appendChild(clipRow(c)));
    if (g.clips.length > n) {
      const more = el('button', 'btn more', 'Show ' + Math.min(PAGE, g.clips.length - n) + ' more of ' + (g.clips.length - n)); more.type = 'button';
      more.onclick = () => { shownIn[g.key] = n + PAGE; renderLibrary(); };
      sec.appendChild(more);
    }
    board.appendChild(sec);
  }
}
function playerFor(c) {
  if (players.has(c.id)) return players.get(c.id);
  const p = { a: null, rate: 1, pitch: 0, vol: 0.8, loop: false, shift: null, routed: false, view: null };
  p.audio = () => {
    if (p.a) return p.a;
    const a = new Audio(c.file); a.preload = 'auto'; a.volume = p.vol; a.loop = p.loop;
    a.preservesPitch = false; a.mozPreservesPitch = false; a.webkitPreservesPitch = false; a.playbackRate = p.rate;
    a.addEventListener('timeupdate', () => { if (p.view) p.view.time(a); });
    const sync = () => { if (p.view) p.view.sync(a); updateStatus(); };
    a.addEventListener('play', sync); a.addEventListener('pause', sync); a.addEventListener('ended', sync);
    a.addEventListener('error', () => { if (p.view) p.view.err(); });
    p.a = a; return a;
  };
  p.route = async () => {
    if (p.routed) return;
    if (location.protocol === 'file:' || p.pitch === 0) return;
    p.routed = true;
    const ac = audioCtx(), ok = await ensureWorklet(ac), src = ac.createMediaElementSource(p.a);
    if (ok) { p.shift = makeShifter(ac, p.pitch); src.connect(p.shift).connect(ac.destination); } else src.connect(ac.destination);
  };
  players.set(c.id, p); return p;
}
function clipRow(c) {
  const p = playerFor(c), n = noteOf(c.id) || {}, st = statusOf(c.id);
  const s = el('div', 'strip'); s.id = 'clip-' + c.id; s.setAttribute('data-comment-target', '');
  const btn = el('button', 'play', PLAY); btn.type = 'button'; btn.setAttribute('aria-label', 'Play ' + c.title);
  const catName = (CAT[c.category] && CAT[c.category].name) || c.category;
  const fileName = c.origFile || (c.file ? c.file.split('/').pop() : '') || (c.id + '.mp3');
  const tagsStr = (c.tags && c.tags.length) ? c.tags.join(', ') : '';
  const noteSnippet = c.note ? '<span class="meta-sep">&middot;</span><span class="note-snip" title="' + esc(c.note) + '">📝 ' + esc(c.note) + '</span>' : '';
  const useSnippet = (n.use || n.text) ? '<span class="meta-sep">&middot;</span><span class="usenote-snip" title="' + esc(n.text || '') + '">💡 ' + (n.use ? '<b>' + esc(n.use) + ':</b> ' : '') + esc(n.text || '') + '</span>' : '';

  const line1 = el('div', 'meta-line1',
    '<strong class="name" title="' + esc(c.title) + '">' + esc(c.title) + '</strong>' +
    '<span class="dur-pill">' + fmt(c.duration) + '</span>' +
    '<span class="cat-pill">' + esc(catName) + '</span>'
  );
  const line2 = el('div', 'meta-line2',
    '<span class="origfile" title="File: ' + esc(fileName) + '">📁 <code>' + esc(fileName) + '</code></span>' +
    '<span class="meta-sep">&middot;</span>' +
    '<span class="lic" title="Usage rights: ' + esc(c.license) + '">' + esc(c.lic) + '</span>' +
    (tagsStr ? '<span class="meta-sep">&middot;</span><span class="tagline" title="Tags: ' + esc(tagsStr) + '">🏷️ ' + esc(tagsStr) + '</span>' : '') +
    '<span class="meta-sep">&middot;</span><span class="user-src">' + esc(c.user) + ' &middot; <a href="' + esc(c.page) + '" target="_blank" rel="noopener">' + esc(c.src) + '</a></span>' +
    noteSnippet +
    useSnippet
  );
  const ctl = el('div', 'ctl');
  const pill = el('span', 'pill st-' + st, esc(st));
  const more = el('button', 'btn mini', 'More'); more.type = 'button'; more.setAttribute('aria-expanded', 'false');
  const note = el('button', 'btn mini', 'Note'); note.type = 'button';
  const cut = el('button', 'btn mini', 'Cut'); cut.type = 'button';
  const add = el('button', 'btn mini', '+ Scene'); add.type = 'button';
  const cmt = el('button', 'btn mini cmt', 'Comment'); cmt.type = 'button'; cmt.hidden = !commentsOn; cmt.onclick = () => openComments(s);
  const rev = el('button', 'btn mini', 'Rev'); rev.type = 'button'; rev.setAttribute('aria-pressed', 'false'); rev.title = 'Reverse clip playback';
  rev.onclick = async () => {
    p.reverse = !p.reverse;
    rev.setAttribute('aria-pressed', p.reverse);
    rev.textContent = p.reverse ? 'Rev [ON]' : 'Rev';
    if (p.reverse) {
      if (p.a && !p.a.paused) p.a.pause();
      await playClipReversed(c, p, btn, prog, time);
    } else {
      if (p.revSrc) { try { p.revSrc.stop(); } catch(e){} p.revSrc = null; }
      p.revPlaying = false;
      btn.innerHTML = PLAY;
    }
  };
  const stack = el('button', 'btn mini', '+ Stack'); stack.type = 'button'; stack.title = 'Stack or append end-to-end in Cut';
  stack.onclick = (e) => {
    e.stopPropagation();
    document.querySelectorAll('.stk-menu').forEach(m => m.remove());
    const menu = el('div', 'stk-menu');
    const rect = stack.getBoundingClientRect();
    menu.style.top = (window.scrollY + rect.bottom + 4) + 'px';
    menu.style.left = Math.max(10, window.scrollX + rect.left - 40) + 'px';

    const curOffset = ed.sel ? Math.max(0, ed.cursor - ed.sel[0]) : (ed.cursor || 0);
    const snapOffset = ed.sel ? (ed.sel[1] - ed.sel[0]) : (ed.buf ? ed.buf.duration : 0);
    const items = [
      ['🔗 Append End-to-End (Sequence)', async () => { await appendClipToCutChain(c.id); }],
      ['Layer (Parallel mix at 0.00s)', async () => {
        await addLayerToCut(c.id, 0);
        showTab('cut');
        if ($('ed-mode-layer')) $('ed-mode-layer').click();
      }],
      ['Layer at Cursor (' + curOffset.toFixed(2) + 's)', async () => {
        await addLayerToCut(c.id, curOffset);
        showTab('cut');
        if ($('ed-mode-layer')) $('ed-mode-layer').click();
      }],
      ['Snap to End of Cut (' + snapOffset.toFixed(2) + 's)', async () => {
        await addLayerToCut(c.id, snapOffset);
        showTab('cut');
        if ($('ed-mode-layer')) $('ed-mode-layer').click();
      }]
    ];

    items.forEach(([label, fn]) => {
      const b = el('button', '', esc(label));
      b.onclick = () => { fn(); menu.remove(); };
      menu.appendChild(b);
    });

    const closeHandler = ev => { if (!menu.contains(ev.target) && ev.target !== stack) { menu.remove(); window.removeEventListener('click', closeHandler); } };
    setTimeout(() => window.addEventListener('click', closeHandler), 10);
    document.body.appendChild(menu);
  };
  const toCue = el('button', 'btn mini', '+ Cue'); toCue.type = 'button';
  toCue.onclick = () => { cueAddVariant({ clip: c.id, start: 0, end: 0, name: c.title }); toCue.textContent = 'Added'; setTimeout(() => { toCue.textContent = '+ Cue'; }, 1200); };
  const toStk = el('button', 'btn mini primary', '+ Soundtrack');
  toStk.type = 'button';
  toStk.onclick = (e) => { e.stopPropagation(); openSoundtrackAddMenu(c, toStk); };
  ctl.append(pill, more, note, cut, rev, add, toStk, stack, toCue, cmt);
  const track = el('div', 'track');
  const prog = el('div', 'prog', '<i></i>'), time = el('span', 'time', '0:00 / ' + fmt(c.duration));
  track.append(prog, time);
  const extra = el('div', 'extra'); extra.hidden = true;
  const editor = el('div', 'noteed'); editor.hidden = true;
  s.append(btn, line1, ctl, line2, track, extra, editor);
  p.view = {
    time: a => { const d = a.duration || c.duration; prog.firstChild.style.width = (100 * a.currentTime / d) + '%'; time.textContent = fmt(a.currentTime) + ' / ' + fmt(d); },
    sync: a => { btn.innerHTML = a.paused ? PLAY : PAUSE; s.classList.toggle('on', !a.paused); },
    err: () => { time.textContent = 'could not load'; }
  };
  if (p.a) { p.view.time(p.a); p.view.sync(p.a); }
  btn.onclick = async () => {
    if (p.reverse) {
      if (p.revPlaying) {
        if (p.revSrc) { try { p.revSrc.stop(); } catch(e){} p.revSrc = null; }
        p.revPlaying = false;
        btn.innerHTML = PLAY;
      } else {
        await playClipReversed(c, p, btn, prog, time);
      }
      return;
    }
    const a = p.audio(); if (a.paused) { await p.route(); a.play().catch(() => {}); } else a.pause();
  };
  prog.onclick = e => {
    const a = p.audio(), r = prog.getBoundingClientRect();
    const seek = () => { a.currentTime = (e.clientX - r.left) / r.width * (a.duration || c.duration); };
    a.readyState ? seek() : a.addEventListener('loadedmetadata', seek, { once: true });
  };
  more.onclick = () => {
    const open = extra.hidden; extra.hidden = !open; more.setAttribute('aria-expanded', open);
    if (open && !extra.firstChild) {
      const speed = el('div', 'speed'); speed.setAttribute('role', 'group'); speed.setAttribute('aria-label', 'Speed and pitch');
      [0.25, 0.5, 1, 2].forEach(r => { const b = el('button', '', r + 'x'); b.type = 'button'; b.dataset.r = r; b.setAttribute('aria-pressed', r === p.rate); speed.appendChild(b); });
      speed.onclick = e => { const b = e.target.closest('button'); if (!b) return; p.rate = +b.dataset.r; speed.querySelectorAll('button').forEach(x => x.setAttribute('aria-pressed', x === b)); if (p.a) p.a.playbackRate = p.rate; };
      const pitch = el('label', 'pitch pitchctl', '<span>' + (p.pitch > 0 ? '+' : '') + p.pitch + ' st</span>');
      const pv = el('input'); pv.type = 'range'; pv.min = -24; pv.max = 24; pv.step = 1; pv.value = p.pitch; pv.id = 'pitch-' + c.id; pv.setAttribute('aria-label', 'Pitch in semitones'); pitch.prepend(pv);
      pv.oninput = async () => { p.pitch = +pv.value; pitch.lastChild.textContent = (p.pitch > 0 ? '+' : '') + p.pitch + ' st'; if (p.pitch !== 0 && !p.routed && location.protocol !== 'file:') await p.route(); if (p.shift) p.shift.parameters.get('ratio').value = st2r(p.pitch); };
      const loop = el('button', 'btn mini', 'Loop'); loop.type = 'button'; loop.setAttribute('aria-pressed', p.loop);
      loop.onclick = () => { p.loop = !p.loop; loop.setAttribute('aria-pressed', p.loop); if (p.a) p.a.loop = p.loop; };
      const vol = el('input'); vol.type = 'range'; vol.min = 0; vol.max = 1; vol.step = 0.01; vol.value = p.vol; vol.id = 'vol-' + c.id; vol.setAttribute('aria-label', 'Volume');
      vol.oninput = () => { p.vol = +vol.value; if (p.a) p.a.volume = p.vol; };
      extra.append(speed, pitch, loop, el('span', 'msg', 'volume'), vol, el('span', 'msg', esc(c.id) + (c.origFile ? ' &middot; ' + esc(c.origFile) : '') + (c.credit ? ' &middot; credit: ' + esc(c.credit) : '')));
    }
  };
  note.onclick = () => {
    const open = editor.hidden; editor.hidden = !open; if (!open || editor.firstChild) return;
    const cur = noteOf(c.id) || {};
    const ss = el('select'); ss.id = 'note-st-' + c.id; DATA.statuses.forEach(x => { const o = el('option', '', esc(x)); o.value = x; ss.appendChild(o); }); ss.value = cur.status || 'candidate';
    const use = el('input'); use.type = 'text'; use.id = 'note-use-' + c.id; use.maxLength = 120; use.placeholder = 'what it is for: a cue, a biome, a scene'; use.value = cur.use || '';
    const txt = el('textarea'); txt.id = 'note-txt-' + c.id; txt.maxLength = 1000; txt.rows = 2; txt.placeholder = 'notes'; txt.value = cur.text || '';
    const save = el('button', 'btn primary mini', 'Save note'); save.type = 'button';
    const msg = el('span', 'msg');
    const lab = (t, x) => { const l = el('label', 'field', esc(t)); l.appendChild(x); return l; };
    editor.append(lab('Status', ss), lab('Use for', use), lab('Note', txt), save, msg);
    save.onclick = async () => { msg.textContent = 'Saving...'; msg.textContent = await saveNote(c.id, { status: ss.value, use: use.value.trim().slice(0, 120), text: txt.value.trim().slice(0, 1000) }); };
  };
  cut.onclick = () => { if (p.a) p.a.pause(); openInEditor(c.id, null, null, p.a ? p.a.currentTime : 0); };
  add.onclick = () => {
    const t = addTrack({ clip: c.id, start: 0, end: 0, name: c.title }, c.category === 'amb.bed' ? 'bed' : 'events');
    t.vol = p.vol; t.speed = p.rate; t.pitch = p.pitch; renderTracks(); changed();
    add.textContent = 'Added'; setTimeout(() => { add.textContent = '+ Scene'; }, 1200);
  };
  return s;
}
async function saveNote(id, n) {
  const body = { ...n, by: me, at: Date.now() };
  if (dbApi) {
    try { await dbApi.collection('notes').doc(id).set(body); return 'Saved for everyone on this page.'; }
    catch (e) { /* keep it here instead */ }
  }
  localNotes[id] = body; try { localStorage.setItem(LS_NOTES, JSON.stringify(localNotes)); } catch (e) {}
  renderLibrary();
  return dbApi ? 'Saved in this browser (only editors of the page can share notes).' : 'Saved in this browser.';
}
function buildLibrary() { fillFilters(); renderLibrary(); }

/* ---------- tabs ---------- */
const TABS = ['library', 'cut', 'cues', 'scene', 'music', 'beat'];
function showTab(name) {
  TABS.forEach(n => { $('tab-' + n).hidden = n !== name; $('tb-' + n).setAttribute('aria-selected', n === name); });
  if (name === 'cut') drawWave();
  if (name === 'scene') drawTimeline();
  if (name === 'music') {
    renderMusicSim();
    if (typeof syncSavedScenesDropdown === 'function') syncSavedScenesDropdown();
  }
  if (name === 'beat') {
    if (typeof drawBeatOrbitCanvas === 'function') drawBeatOrbitCanvas(0);
  }
}
TABS.forEach(n => { $('tb-' + n).onclick = () => showTab(n); });


function mixBuffers(b1, b2, offsetSec, vol2, rev2) {
  if (!b2) return b1;
  const sr = b1.sampleRate;
  const chs = Math.max(b1.numberOfChannels, b2.numberOfChannels);
  const offsetSamples = Math.round((offsetSec || 0) * sr);
  const totalSamples = Math.max(b1.length, Math.max(0, offsetSamples) + b2.length);
  const out = new AudioBuffer({ numberOfChannels: chs, length: totalSamples, sampleRate: sr });
  for (let c = 0; c < chs; c++) {
    const src1 = b1.getChannelData(Math.min(c, b1.numberOfChannels - 1));
    const dst = out.getChannelData(c);
    dst.set(src1, 0);
  }
  const b2Work = rev2 ? reversed(b2) : b2;
  const startDst = Math.max(0, offsetSamples);
  const startSrc = offsetSamples < 0 ? -offsetSamples : 0;
  const copyLen = Math.min(b2Work.length - startSrc, totalSamples - startDst);
  for (let c = 0; c < chs; c++) {
    const src2 = b2Work.getChannelData(Math.min(c, b2Work.numberOfChannels - 1));
    const dst = out.getChannelData(c);
    for (let i = 0; i < copyLen; i++) {
      dst[startDst + i] += src2[startSrc + i] * (vol2 != null ? vol2 : 0.8);
    }
  }
  return out;
}
async function playClipReversed(c, p, btn, prog, time) {
  const ac = audioCtx();
  const base = await decode(c.id);
  const revBuf = reversed(base);
  if (p.revSrc) { try { p.revSrc.stop(); } catch(e){} }
  const src = ac.createBufferSource();
  src.buffer = revBuf;
  src.playbackRate.value = p.rate || 1;
  const gain = ac.createGain();
  gain.gain.value = p.vol != null ? p.vol : 0.8;
  src.connect(gain).connect(ac.destination);
  p.revSrc = src;
  p.revPlaying = true;
  btn.innerHTML = PAUSE;
  const t0 = ac.currentTime;
  const dur = revBuf.duration / (p.rate || 1);
  src.start(0);
  const iv = setInterval(() => {
    if (!p.revPlaying || ac.currentTime >= t0 + dur) {
      clearInterval(iv);
      if (p.revPlaying) {
        p.revPlaying = false;
        btn.innerHTML = PLAY;
        prog.firstChild.style.width = '0%';
        time.textContent = '0:00 / ' + fmt(c.duration);
      }
      return;
    }
    const elap = ac.currentTime - t0;
    prog.firstChild.style.width = (100 * elap / dur) + '%';
    time.textContent = fmt(elap) + ' / ' + fmt(dur);
  }, 50);
  src.onended = () => {
    p.revPlaying = false;
    btn.innerHTML = PLAY;
    clearInterval(iv);
    prog.firstChild.style.width = '0%';
    time.textContent = '0:00 / ' + fmt(c.duration);
  };
}


/* ---------- END-TO-END BUFFER CONCATENATION & SPLICING ---------- */
function concatBuffers(buffers, spliceXfSec = 0.5, volumes = null) {
  if (!buffers || !buffers.length) return null;
  if (buffers.length === 1) return buffers[0];

  const sr = buffers[0].sampleRate;
  const chs = Math.max(...buffers.map(b => b.numberOfChannels));
  const xfSamples = Math.round(Math.max(0, spliceXfSec) * sr);

  let totalLength = 0;
  for (let i = 0; i < buffers.length; i++) {
    totalLength += buffers[i].length;
    if (i > 0) totalLength -= Math.min(xfSamples, Math.min(buffers[i-1].length, buffers[i].length) / 2);
  }

  const out = new AudioBuffer({ numberOfChannels: chs, length: Math.max(1, Math.round(totalLength)), sampleRate: sr });

  let writePos = 0;
  for (let bIdx = 0; bIdx < buffers.length; bIdx++) {
    const curBuf = buffers[bIdx];
    const curVol = (volumes && volumes[bIdx] != null) ? volumes[bIdx] : 1.0;
    const curLen = curBuf.length;

    if (bIdx === 0) {
      for (let c = 0; c < chs; c++) {
        const srcData = curBuf.getChannelData(Math.min(c, curBuf.numberOfChannels - 1));
        const dstData = out.getChannelData(c);
        for (let i = 0; i < curLen; i++) dstData[i] = srcData[i] * curVol;
      }
      writePos = curLen;
    } else {
      const prevLen = buffers[bIdx - 1].length;
      const actualXf = Math.min(xfSamples, Math.floor(curLen / 2), Math.floor(prevLen / 2));
      const overlapStart = writePos - actualXf;

      for (let c = 0; c < chs; c++) {
        const srcData = curBuf.getChannelData(Math.min(c, curBuf.numberOfChannels - 1));
        const dstData = out.getChannelData(c);

        for (let i = 0; i < actualXf; i++) {
          const t = actualXf > 1 ? (i / actualXf) : 0.5;
          const gainIn = Math.sin(t * Math.PI / 2);
          const gainOut = Math.cos(t * Math.PI / 2);
          dstData[overlapStart + i] = dstData[overlapStart + i] * gainOut + srcData[i] * curVol * gainIn;
        }

        for (let i = actualXf; i < curLen; i++) {
          dstData[overlapStart + i] = srcData[i] * curVol;
        }
      }
      writePos = overlapStart + curLen;
    }
  }

  return out;
}

let cutChain = [];
let cutChainXf = 0.5;

async function compileCutChain() {
  if (!cutChain.length) {
    if (ed.clip) {
      try { ed.buf = await decode(ed.clip); } catch(e){}
    } else {
      ed.buf = null;
    }
  } else if (cutChain.length === 1) {
    if (!cutChain[0].buf && cutChain[0].id) {
      try { cutChain[0].buf = await decode(cutChain[0].id); } catch(e){}
    }
    ed.buf = cutChain[0].buf;
    ed.clip = cutChain[0].id;
  } else {
    const bufs = [];
    const vols = [];
    for (const item of cutChain) {
      if (!item.buf && item.id) {
        try { item.buf = await decode(item.id); } catch(e){}
      }
      if (item.buf) {
        bufs.push(item.buf);
        vols.push(item.vol != null ? item.vol : 1.0);
      }
    }
    if (bufs.length) {
      ed.buf = concatBuffers(bufs, cutChainXf != null ? cutChainXf : 0.5, vols);
    }
  }

  if (ed.buf) {
    ed.view = [0, ed.buf.duration];
    ed.sel = [0, ed.buf.duration];
    ed.cursor = 0;
  }
  drawWave();
  syncSel();
  renderCutChainChips();
}

function renderCutChainChips() {
  const box = $('ed-chain-chips');
  const sumEl = $('ed-chain-summary');
  if (!box) return;
  box.textContent = '';

  if (!cutChain.length) {
    if (sumEl) sumEl.textContent = 'Single clip';
    return;
  }

  if (sumEl) sumEl.textContent = 'Sequence: ' + cutChain.length + ' clips (' + (ed.buf ? fmt(ed.buf.duration) : '--') + ')';

  cutChain.forEach((item, idx) => {
    const chip = el('div', 'chip', '<strong>' + (idx + 1) + '.</strong> ' + esc(item.name || item.id) + ' <button type="button" style="background:none; border:0; color:#ef4444; font-weight:bold; cursor:pointer; margin-left:4px;">&times;</button>');
    chip.querySelector('button').onclick = async (e) => {
      e.stopPropagation();
      cutChain.splice(idx, 1);
      await compileCutChain();
    };
    box.appendChild(chip);

    if (idx < cutChain.length - 1) {
      box.appendChild(el('span', '', '➔'));
    }
  });
}

async function appendClipToCutChain(clipId, startNewIfEmpty = false) {
  const meta = getClipOrCutMeta(clipId);
  const name = meta ? meta.title : clipId;

  if (!cutChain.length) {
    if (!startNewIfEmpty) {
      const curId = ed.editing || ed.clip;
      if (curId && ed.buf) {
        const curMeta = getClipOrCutMeta(curId);
        cutChain.push({
          id: curId,
          buf: ed.buf,
          vol: 1.0,
          name: curMeta ? curMeta.title : curId
        });
      }
    }
  }

  edMsg('Loading audio for "' + name + '"...');
  let buf = null;
  try {
    buf = await decode(clipId);
  } catch (err) {
    edMsg('Could not decode clip: ' + (err.message || err));
    return;
  }

  cutChain.push({
    id: clipId,
    buf: buf,
    vol: 1.0,
    name: name
  });

  showTab('cut');
  if ($('ed-mode-chain')) {
    $('ed-mode-chain').setAttribute('aria-pressed', 'true');
    $('ed-mode-layer').setAttribute('aria-pressed', 'false');
    if ($('ed-chain-panel')) $('ed-chain-panel').style.display = 'flex';
    if ($('ed-layer-panel')) $('ed-layer-panel').style.display = 'none';
  }

  await compileCutChain();
  edMsg('Appended "' + name + '" end-to-end (Total: ' + cutChain.length + ' clips, ' + (ed.buf ? fmt(ed.buf.duration) : '') + ').');
}

// Cut Chain panel event wiring
if ($('ed-chain-add-btn')) {
  $('ed-chain-add-btn').onclick = () => {
    openClipPicker(async (clipId) => {
      await appendClipToCutChain(clipId);
    }, 'all');
  };
}

if ($('ed-chain-clear-btn')) {
  $('ed-chain-clear-btn').onclick = async () => {
    cutChain = [];
    await compileCutChain();
    edMsg('Cleared end-to-end chain.');
  };
}

if ($('ed-chain-xf')) {
  $('ed-chain-xf').oninput = async (e) => {
    cutChainXf = clamp(parseFloat(e.target.value) || 0, 0, 5);
    if ($('ed-chain-xf-val')) $('ed-chain-xf-val').textContent = cutChainXf.toFixed(2) + 's';
    if (cutChain.length > 1) {
      await compileCutChain();
    }
  };
}

if ($('ed-mode-chain')) {
  $('ed-mode-chain').onclick = () => {
    $('ed-mode-chain').setAttribute('aria-pressed', 'true');
    $('ed-mode-layer').setAttribute('aria-pressed', 'false');
    if ($('ed-chain-panel')) $('ed-chain-panel').style.display = 'flex';
    if ($('ed-layer-panel')) $('ed-layer-panel').style.display = 'none';
  };
}

if ($('ed-mode-layer')) {
  $('ed-mode-layer').onclick = () => {
    $('ed-mode-chain').setAttribute('aria-pressed', 'false');
    $('ed-mode-layer').setAttribute('aria-pressed', 'true');
    if ($('ed-chain-panel')) $('ed-chain-panel').style.display = 'none';
    if ($('ed-layer-panel')) $('ed-layer-panel').style.display = 'flex';
  };
}

/* ---------- Cut: the waveform editor ---------- */
const ed = { clip: '', buf: null, view: [0, 1], sel: null, cursor: 0, editing: null, play: null, speed: 1, pitch: 0, drag: null, stackClip: '', stackBuf: null, stackVol: 0.8, stackOffset: 0, stackRev: false };
let edLayers = []; // Multi-clip parallel layer stack: Array of { id, clipId, name, buf, offset, vol, rev }
const LAYER_COLORS = ['#f59e0b', '#06b6d4', '#a855f7', '#10b981', '#ec4899', '#3b82f6', '#f97316', '#14b8a6'];

function edMsg(t) { $('ed-msg').textContent = t || ''; }

async function addLayerToCut(clipId, offsetSec = 0, vol = 0.8, rev = false) {
  if (!clipId) return;
  const clipMeta = CLIPS[clipId] || getClipOrCutMeta(clipId) || { title: clipId };
  edMsg('Loading stacked layer "' + clipMeta.title + '"...');
  try {
    const buf = await decode(clipId);
    const lyr = {
      id: 'lyr-' + uid(),
      clipId: clipId,
      name: clipMeta.title,
      buf: buf,
      offset: Math.round(Number(offsetSec || 0) * 100) / 100,
      vol: vol != null ? vol : 0.8,
      rev: !!rev
    };
    edLayers.push(lyr);
    renderLayersList();
    drawWave();
    if (ed.play) edPlay(ed.play.loop);
    edMsg('Stacked layer added: "' + clipMeta.title + '" at +' + lyr.offset.toFixed(2) + 's.');
  } catch(e) {
    edMsg('Could not load stacked layer: ' + (e.message || 'error'));
  }
}

async function loadLayersForCut(layersData) {
  edLayers = [];
  if (!layersData || !layersData.length) {
    renderLayersList();
    return;
  }
  for (const item of layersData) {
    try {
      const buf = await decode(item.id || item.clipId);
      const clipMeta = CLIPS[item.id || item.clipId] || getClipOrCutMeta(item.id || item.clipId) || { title: item.name || item.id };
      edLayers.push({
        id: 'lyr-' + uid(),
        clipId: item.id || item.clipId,
        name: item.name || clipMeta.title,
        buf: buf,
        offset: Math.round(Number(item.offset || 0) * 100) / 100,
        vol: item.vol != null ? item.vol : 0.8,
        rev: !!item.rev
      });
    } catch(e) {}
  }
  renderLayersList();
  drawWave();
}

function renderLayersList() {
  const container = $('ed-layers-container');
  if (!container) return;
  container.textContent = '';
  
  const sumEl = $('ed-chain-summary');
  if (sumEl) {
    if (cutChain && cutChain.length > 1) {
      sumEl.textContent = 'Sequence: ' + cutChain.length + ' clips (' + (ed.buf ? fmt(ed.buf.duration) : '--') + ')';
    } else if (edLayers.length > 0) {
      sumEl.textContent = 'Parallel: Base + ' + edLayers.length + ' stacked layers';
    } else {
      sumEl.textContent = 'Single clip';
    }
  }

  if (!edLayers.length) {
    container.innerHTML = '<div style="font-size: 12px; color: var(--muted); font-style: italic; padding: 6px 0;">No parallel layers stacked yet. Choose a clip above or click "+ Stack -> Layer" on any clip in the Library.</div>';
    return;
  }

  edLayers.forEach((lyr, idx) => {
    const col = LAYER_COLORS[idx % LAYER_COLORS.length];
    const card = el('div', 'layer-card');
    card.style.cssText = 'display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 8px 12px; background: rgba(0,0,0,0.22); border: 1px solid var(--line); border-left: 3px solid ' + col + '; border-radius: 4px; padding: 6px 10px;';

    const info = el('div');
    info.style.cssText = 'display: flex; align-items: center; gap: 8px; min-width: 200px; flex: 1;';
    info.innerHTML = '<span style="background:' + col + '; color:#000; font:700 10px var(--mono); padding:1px 5px; border-radius:3px;">L' + (idx+1) + '</span>' +
      '<strong style="font-size: 12px; color: var(--fg); overflow: hidden; text-overflow: ellipsis; white-space: nowrap; max-width: 260px;" title="' + esc(lyr.name) + '">' + esc(lyr.name) + '</strong>' +
      '<span style="font: 11px var(--mono); color: var(--muted);">' + fmt(lyr.buf ? lyr.buf.duration : 0) + '</span>';
    
    const ctls = el('div');
    ctls.style.cssText = 'display: flex; align-items: center; gap: 8px; flex-wrap: wrap;';

    // Start offset input
    const offLbl = el('label');
    offLbl.style.cssText = 'font-size: 11px; color: var(--muted); display: inline-flex; align-items: center; gap: 4px;';
    offLbl.textContent = 'Start at: ';
    const offInp = el('input');
    offInp.type = 'number';
    offInp.step = '0.05';
    offInp.value = (lyr.offset || 0).toFixed(2);
    offInp.style.cssText = 'width: 65px; padding: 2px 4px; font: 11px var(--mono); background: var(--bg); color: var(--fg); border: 1px solid var(--line); border-radius: 3px;';
    offInp.oninput = () => {
      lyr.offset = Math.round((parseFloat(offInp.value) || 0) * 100) / 100;
      drawWave();
      if (ed.play) edPlay(ed.play.loop);
    };
    offLbl.appendChild(offInp);
    offLbl.appendChild(document.createTextNode('s'));

    // Quick cursor button
    const curBtn = el('button', 'btn mini', '📍 Cursor');
    curBtn.type = 'button';
    curBtn.title = 'Set this layer to start at current cursor position in cut';
    curBtn.onclick = () => {
      const rel = ed.sel ? Math.max(0, ed.cursor - ed.sel[0]) : (ed.cursor || 0);
      lyr.offset = Math.round(rel * 100) / 100;
      offInp.value = lyr.offset.toFixed(2);
      drawWave();
      if (ed.play) edPlay(ed.play.loop);
      edMsg('Set L' + (idx+1) + ' start time to cursor (' + lyr.offset.toFixed(2) + 's).');
    };

    // Quick snap to end button
    const snapBtn = el('button', 'btn mini', 'Snap End');
    snapBtn.type = 'button';
    snapBtn.title = 'Snap this layer to start at end of base cut';
    snapBtn.onclick = () => {
      const endT = ed.sel ? (ed.sel[1] - ed.sel[0]) : (ed.buf ? ed.buf.duration : 0);
      lyr.offset = Math.round(endT * 100) / 100;
      offInp.value = lyr.offset.toFixed(2);
      drawWave();
      if (ed.play) edPlay(ed.play.loop);
      edMsg('Snapped L' + (idx+1) + ' to end of base cut (' + lyr.offset.toFixed(2) + 's).');
    };

    // Volume control
    const volLbl = el('label');
    volLbl.style.cssText = 'font-size: 11px; color: var(--muted); display: inline-flex; align-items: center; gap: 4px;';
    volLbl.textContent = 'Vol: ';
    const volInp = el('input');
    volInp.type = 'range';
    volInp.min = '0';
    volInp.max = '1.5';
    volInp.step = '0.05';
    volInp.value = lyr.vol != null ? lyr.vol : 0.8;
    volInp.style.width = '65px';
    const volVal = el('span', '', Math.round((lyr.vol != null ? lyr.vol : 0.8) * 100) + '%');
    volVal.style.cssText = 'font: 10px var(--mono); min-width: 28px;';
    volInp.oninput = () => {
      lyr.vol = parseFloat(volInp.value);
      volVal.textContent = Math.round(lyr.vol * 100) + '%';
      drawWave();
      if (ed.play) edPlay(ed.play.loop);
    };
    volLbl.append(volInp, volVal);

    // Reverse toggle
    const revBtn = el('button', 'btn mini' + (lyr.rev ? ' primary' : ''), lyr.rev ? 'Rev [ON]' : 'Rev');
    revBtn.type = 'button';
    revBtn.title = 'Reverse playback of this layer';
    revBtn.onclick = () => {
      lyr.rev = !lyr.rev;
      revBtn.className = 'btn mini' + (lyr.rev ? ' primary' : '');
      revBtn.textContent = lyr.rev ? 'Rev [ON]' : 'Rev';
      drawWave();
      if (ed.play) edPlay(ed.play.loop);
    };

    // Delete button
    const delBtn = el('button', 'btn mini', '✕');
    delBtn.type = 'button';
    delBtn.style.cssText = 'color: #f87171; border-color: rgba(248,113,113,0.3); font-weight: bold;';
    delBtn.title = 'Remove this layer';
    delBtn.onclick = () => {
      edLayers.splice(idx, 1);
      renderLayersList();
      drawWave();
      if (ed.play) edPlay(ed.play.loop);
    };

    ctls.append(offLbl, curBtn, snapBtn, volLbl, revBtn, delBtn);
    card.append(info, ctls);
    container.appendChild(card);
  });
}

function fillClipSelect() {
  const s = $('ed-clip'), stk = $('ed-stack-clip');
  for (const cat of DATA.categories) {
    const list = DATA.clips.filter(c => c.category === cat.id).sort((a, b) => a.title.toLowerCase() < b.title.toLowerCase() ? -1 : 1);
    if (!list.length) continue;
    const og = el('optgroup'); og.label = cat.name;
    const og2 = stk ? el('optgroup') : null; if (og2) og2.label = cat.name;
    const pkr = $('ed-stack-clip-picker');
    const ogPkr = pkr ? el('optgroup') : null; if (ogPkr) ogPkr.label = cat.name;
    for (const c of list) {
      const o = el('option', '', esc(c.title) + ' (' + fmt(c.duration) + ')'); o.value = c.id; og.appendChild(o);
      if (og2) { const o2 = el('option', '', esc(c.title) + ' (' + fmt(c.duration) + ')'); o2.value = c.id; og2.appendChild(o2); }
      if (ogPkr) { const oP = el('option', '', esc(c.title) + ' (' + fmt(c.duration) + ')'); oP.value = c.id; ogPkr.appendChild(oP); }
    }
    s.appendChild(og);
    if (stk && og2) stk.appendChild(og2);
    if (pkr && ogPkr) pkr.appendChild(ogPkr);
  }
  s.onchange = () => { if (s.value) openInEditor(s.value); };

  if ($('ed-layer-add-btn')) {
    $('ed-layer-add-btn').onclick = async () => {
      const pkr = $('ed-stack-clip-picker');
      if (pkr && pkr.value) {
        await addLayerToCut(pkr.value, 0);
      } else {
        edMsg('Please choose a clip to stack first.');
      }
    };
  }
  if ($('ed-layer-add-cursor-btn')) {
    $('ed-layer-add-cursor-btn').onclick = async () => {
      const pkr = $('ed-stack-clip-picker');
      if (pkr && pkr.value) {
        const curOffset = ed.sel ? Math.max(0, ed.cursor - ed.sel[0]) : (ed.cursor || 0);
        await addLayerToCut(pkr.value, curOffset);
      } else {
        edMsg('Please choose a clip to stack first.');
      }
    };
  }
  if ($('ed-layer-clear-all')) {
    $('ed-layer-clear-all').onclick = () => {
      edLayers = [];
      renderLayersList();
      drawWave();
      if (ed.play) edPlay(ed.play.loop);
      edMsg('Cleared all stacked layers.');
    };
  }
  if (stk) {
    stk.onchange = async () => {
      const sid = stk.value;
      ed.stackClip = sid;
      if (!sid) {
        ed.stackBuf = null;
        drawWave();
        edMsg('Stack layer removed.');
        return;
      }
      edMsg('Loading stack layer ' + (CLIPS[sid] ? CLIPS[sid].title : sid) + '...');
      try {
        ed.stackBuf = await decode(sid);
        drawWave();
        edMsg('Stacked "' + (CLIPS[sid] ? CLIPS[sid].title : sid) + '" on current clip.');
      } catch(e) { edMsg('Could not load stack layer.'); }
    };
    if ($('ed-stack-vol')) $('ed-stack-vol').oninput = () => { ed.stackVol = parseFloat($('ed-stack-vol').value); drawWave(); if (ed.play) edPlay(ed.play.loop); };
    if ($('ed-stack-offset')) $('ed-stack-offset').oninput = () => { ed.stackOffset = parseFloat($('ed-stack-offset').value) || 0; drawWave(); if (ed.play) edPlay(ed.play.loop); };
    if ($('ed-stack-rev')) $('ed-stack-rev').onclick = () => {
      ed.stackRev = !ed.stackRev;
      $('ed-stack-rev').setAttribute('aria-pressed', ed.stackRev);
      drawWave();
      if (ed.play) edPlay(ed.play.loop);
    };
    if ($('ed-stack-clear')) $('ed-stack-clear').onclick = () => {
      ed.stackClip = '';
      ed.stackBuf = null;
      stk.value = '';
      drawWave();
      edMsg('Cleared stack layer.');
      if (ed.play) edPlay(ed.play.loop);
    };
  }
}
async function openInEditor(id, sel, cutId, cursor) {
  showTab('cut'); edStop();
  ed.clip = id; ed.editing = cutId || null; $('ed-clip').value = id;
  ed.buf = null; ed.sel = sel || null; ed.cursor = cursor || 0;
  $('cut-update').hidden = !ed.editing;
  edMsg('Loading ' + (CLIPS[id] ? CLIPS[id].title : id) + '...'); drawWave(); syncSel();
  try {
    const b = await decode(id);
    if (ed.clip !== id) return;
    ed.buf = b; ed.view = sel ? [Math.max(0, sel[0] - (sel[1] - sel[0]) * 0.25), Math.min(b.duration, sel[1] + (sel[1] - sel[0]) * 0.25)] : [0, b.duration];
    edMsg(CLIPS[id].duration > 240 ? 'Long recording: shown at half sample rate.' : '');
  } catch (e) { edMsg(e.message || 'Could not load that clip.'); }
  drawWave(); syncSel();
}
function syncSel() {
  const s = ed.sel;
  $('ed-start').value = s ? s[0].toFixed(2) : ''; $('ed-end').value = s ? s[1].toFixed(2) : '';
  $('ed-len').textContent = s ? 'Selection ' + secs(s[1] - s[0]) : (ed.buf ? 'Cursor ' + secs(ed.cursor) + ' of ' + fmt(ed.buf.duration) : 'No clip');
  const none = !ed.buf;
  ['ed-play', 'ed-zoomout', 'ed-all'].forEach(k => { $(k).disabled = none; });
  ['ed-loop', 'ed-zoomsel', 'ed-find', 'cut-save', 'cut-scene', 'cut-cue'].forEach(k => { $(k).disabled = none || !s; });
  $('cut-update').disabled = none || !s;
}
function waveSize() {
  const cv = $('wave'), dpr = window.devicePixelRatio || 1, w = cv.clientWidth || 600, h = cv.clientHeight || 170;
  if (cv.width !== Math.round(w * dpr) || cv.height !== Math.round(h * dpr)) { cv.width = Math.round(w * dpr); cv.height = Math.round(h * dpr); }
  const g = cv.getContext('2d'); g.setTransform(dpr, 0, 0, dpr, 0, 0); return [g, w, h];
}
function edPos() {
  const p = ed.play; if (!p) return null;
  const e = (audioCtx().currentTime - p.t0) * edT.speed;
  if (e < 0) return p.rev ? p.to : p.from;
  const pos = p.loop ? e % p.len : Math.min(e, p.len);
  return p.rev ? p.to - pos : p.from + pos;
}
function drawWave() {
  if ($('tab-cut').hidden) return;
  const [g, w, h] = waveSize();
  g.clearRect(0, 0, w, h);
  g.fillStyle = css('--panel'); g.fillRect(0, 0, w, h);
  g.font = '12px ' + css('--mono');
  if (!ed.buf) { g.fillStyle = css('--muted'); g.fillText(ed.clip ? 'Loading...' : 'Choose a clip above, or press Cut on any clip in the Library.', 12, h / 2); return; }
  const [v0, v1] = ed.view, b = ed.buf, sr = b.sampleRate, d0 = b.getChannelData(0), d1 = b.numberOfChannels > 1 ? b.getChannelData(1) : d0;
  const tx = t => (t - v0) / (v1 - v0) * w, mid = (h - 18) / 2, amp = mid - 4;
  if (ed.sel) {
    const s0 = ed.sel[0], s1 = ed.sel[1], selDur = Math.max(0.01, s1 - s0);
    const ls = parseFloat($('cut-loop-start') ? $('cut-loop-start').value : 0) || 0;
    const rawLe = parseFloat($('cut-loop-end') ? $('cut-loop-end').value : 0) || 0;
    const le = (rawLe > ls && rawLe <= selDur) ? rawLe : selDur;

    if (ls > 0.01) {
      // Intro shaded region (orange)
      g.fillStyle = 'rgba(240, 173, 78, 0.22)';
      g.fillRect(tx(s0), 0, tx(s0 + ls) - tx(s0), h - 18);

      // Loop start divider line
      g.strokeStyle = '#f0ad4e';
      g.lineWidth = 1.5;
      g.beginPath();
      g.moveTo(tx(s0 + ls), 0);
      g.lineTo(tx(s0 + ls), h - 18);
      g.stroke();
      g.lineWidth = 1.0;

      // Loop shaded region (green)
      g.fillStyle = 'rgba(82, 199, 125, 0.20)';
      g.fillRect(tx(s0 + ls), 0, tx(s0 + le) - tx(s0 + ls), h - 18);

      // Text markers
      g.fillStyle = '#f0ad4e';
      g.fillText('INTRO', tx(s0) + 4, 14);
      g.fillStyle = '#52c77d';
      g.fillText('🔁 LOOP', tx(s0 + ls) + 4, 14);
    } else {
      g.fillStyle = css('--sel');
      g.fillRect(tx(s0), 0, tx(s1) - tx(s0), h - 18);
    }
  }
  const s0 = v0 * sr, spp = (v1 - v0) * sr / w, stride = Math.max(1, Math.floor(spp / 96));
  const LO = new Float32Array(w), HI = new Float32Array(w); let peak = 0;
  for (let x = 0; x < w; x++) {
    const a = Math.max(0, Math.floor(s0 + x * spp)), z = Math.min(b.length, Math.floor(s0 + (x + 1) * spp) + 1);
    let lo = 0, hi = 0;
    for (let i = a; i < z; i += stride) { const v = (d0[i] + d1[i]) * 0.5; if (v < lo) lo = v; if (v > hi) hi = v; }
    LO[x] = lo; HI[x] = hi; peak = Math.max(peak, hi, -lo);
  }
  /* Quiet recordings are drawn taller (up to 20x) so their shape shows; the label says how much. */
  const zoomY = clamp(0.9 / Math.max(peak, 1e-4), 1, 20);
  g.strokeStyle = css('--fg'); g.globalAlpha = 0.85; g.beginPath();
  for (let x = 0; x < w; x++) { g.moveTo(x + 0.5, mid - HI[x] * amp * zoomY); g.lineTo(x + 0.5, mid - LO[x] * amp * zoomY + 0.5); }
  g.stroke(); g.globalAlpha = 1;
  if (zoomY > 1.2) { const lab = 'drawn ' + zoomY.toFixed(1) + 'x taller'; g.fillStyle = css('--muted'); g.fillText(lab, w - g.measureText(lab).width - 8, 14); }
  if (ed.sel) { g.strokeStyle = css('--accent'); g.lineWidth = 2; [ed.sel[0], ed.sel[1]].forEach(t => { g.beginPath(); g.moveTo(tx(t), 0); g.lineTo(tx(t), h - 18); g.stroke(); }); g.lineWidth = 1; }
  const steps = [0.01, 0.02, 0.05, 0.1, 0.2, 0.5, 1, 2, 5, 10, 15, 30, 60, 120, 300], span = v1 - v0;
  const st = steps.find(s => span / s <= 9) || 600;
  g.fillStyle = css('--muted'); g.strokeStyle = css('--line');
  g.beginPath(); g.moveTo(0, h - 18.5); g.lineTo(w, h - 18.5); g.stroke();
  for (let t = Math.ceil(v0 / st) * st; t <= v1; t += st) {
    const x = tx(t); g.beginPath(); g.moveTo(x + 0.5, h - 18); g.lineTo(x + 0.5, h - 13); g.stroke();
    g.fillText(st < 1 ? t.toFixed(st < 0.1 ? 2 : 1) : fmt(t), x + 3, h - 4);
  }
  const ph = ed.play ? edPos() : ed.cursor;
  if (ph != null && ph >= v0 && ph <= v1) { g.strokeStyle = css('--lit'); g.lineWidth = 2; g.beginPath(); g.moveTo(tx(ph), 0); g.lineTo(tx(ph), h - 18); g.stroke(); g.lineWidth = 1; }
  let badgeY = 16;
  if (edT && edT.reverse) {
    g.fillStyle = css('--accent'); g.font = 'bold 11px ' + css('--mono');
    g.fillText('[REVERSED]', 12, badgeY);
    badgeY += 16;
  }
  if (edLayers && edLayers.length) {
    edLayers.forEach((lyr, idx) => {
      if (!lyr.buf) return;
      const col = LAYER_COLORS[idx % LAYER_COLORS.length];
      const s0 = ed.sel ? ed.sel[0] : 0;
      const tStart = s0 + (lyr.offset || 0);
      const tEnd = tStart + lyr.buf.duration;
      
      const x0 = tx(tStart), x1 = tx(tEnd);
      if (x1 > 0 && x0 < w) {
        g.fillStyle = col + '20';
        g.fillRect(Math.max(0, x0), 0, Math.min(w, x1) - Math.max(0, x0), h - 18);
        g.strokeStyle = col;
        g.lineWidth = 1.5;
        g.beginPath();
        g.moveTo(x0, 0);
        g.lineTo(x0, h - 18);
        g.stroke();
        g.lineWidth = 1.0;
      }
      
      g.fillStyle = col;
      g.font = 'bold 10px ' + css('--mono');
      const offStr = (lyr.offset >= 0 ? '+' : '') + Number(lyr.offset || 0).toFixed(2) + 's';
      const volStr = Math.round((lyr.vol != null ? lyr.vol : 0.8) * 100) + '%';
      const lyrLabel = '[L' + (idx + 1) + ': ' + lyr.name + ' @ ' + offStr + ' (' + volStr + ')' + (lyr.rev ? ' REV' : '') + ']';
      g.fillText(lyrLabel, 12, badgeY);
      badgeY += 14;
    });
  } else if (ed.stackBuf && ed.stackClip) {
    g.fillStyle = '#f59e0b'; g.font = 'bold 11px ' + css('--mono');
    const stkTtl = CLIPS[ed.stackClip] ? CLIPS[ed.stackClip].title : ed.stackClip;
    g.fillText('[STACK: ' + stkTtl + ' (' + (ed.stackOffset >= 0 ? '+' : '') + Number(ed.stackOffset).toFixed(2) + 's, ' + Math.round((ed.stackVol || 0.8)*100) + '%)' + (ed.stackRev ? ' REV' : '') + ']', 12, badgeY);
  }
}
function xToT(e) {
  const r = $('wave').getBoundingClientRect(), [v0, v1] = ed.view;
  return clamp(v0 + (e.clientX - r.left) / r.width * (v1 - v0), 0, ed.buf ? ed.buf.duration : 0);
}
(() => {
  const cv = $('wave');
  cv.addEventListener('pointerdown', e => {
    if (!ed.buf) return;
    cv.setPointerCapture(e.pointerId);
    const t = xToT(e), r = cv.getBoundingClientRect(), tol = 6 / r.width * (ed.view[1] - ed.view[0]);
    let edge = null;
    if (ed.sel) { if (Math.abs(t - ed.sel[0]) < tol) edge = 0; else if (Math.abs(t - ed.sel[1]) < tol) edge = 1; }
    ed.drag = { x: e.clientX, t, edge, moved: false };
  });
  cv.addEventListener('pointermove', e => {
    const d = ed.drag; if (!d) return;
    if (Math.abs(e.clientX - d.x) > 3) d.moved = true;
    if (!d.moved) return;
    const t = xToT(e);
    if (d.edge != null) { ed.sel[d.edge] = t; if (ed.sel[0] > ed.sel[1]) { ed.sel.reverse(); d.edge = 1 - d.edge; } }
    else ed.sel = [Math.min(t, d.t), Math.max(t, d.t)];
    syncSel(); drawWave();
  });
  cv.addEventListener('pointerup', () => {
    const d = ed.drag; ed.drag = null; if (!d) return;
    if (!d.moved) { ed.cursor = d.t; if (d.edge == null) ed.sel = null; }
    if (ed.sel && ed.sel[1] - ed.sel[0] < 0.01) ed.sel = null;
    syncSel(); drawWave();
  });
  cv.addEventListener('keydown', e => { if (e.key === ' ') { e.preventDefault(); ed.play ? edStop() : edPlay(false); } });
})();
['ed-start', 'ed-end'].forEach((k, i) => {
  $(k).onchange = () => {
    if (!ed.buf) return;
    const v = clamp(parseFloat($(k).value) || 0, 0, ed.buf.duration);
    const s = ed.sel ? ed.sel.slice() : [ed.cursor, Math.min(ed.buf.duration, ed.cursor + 2)];
    s[i] = v; if (s[1] - s[0] < 0.01) s[1 - i] = clamp(v + (i ? -0.5 : 0.5), 0, ed.buf.duration);
    ed.sel = [Math.min(s[0], s[1]), Math.max(s[0], s[1])]; syncSel(); drawWave();
  };
});
/* The cut's own sound: the same chain a scene track has, heard in Cut and saved with the clip. */
const FXKEYS = ['vol', 'pan', 'speed', 'pitch', 'lowcut', 'highcut', 'q', 'grit', 'verb', 'fadeIn', 'fadeOut'];
function cleanFx(x) {
  const t = newTrack({}, 'events'), o = {};
  x = x || {};
  FXKEYS.forEach(k => { o[k] = x[k] != null && isFinite(+x[k]) ? clamp(+x[k], TLIM[k][0], TLIM[k][1]) : t[k]; });
  o.reverse = !!x.reverse;
  return o;
}
const fxOf = t => { const o = {}; FXKEYS.forEach(k => { o[k] = t[k]; }); o.reverse = !!t.reverse; return o; };
let edT = null;
function resetEdT(fx) { edT = Object.assign(newTrack({}, 'events'), { id: 'ed', __ed: true }, cleanFx(fx)); renderEdFx(); }
function renderEdFx() {
  const box = $('ed-fx'); if (!box) return; box.textContent = '';
  box.append(fieldset('Level', ['vol', 'pan'], edT), fieldset('Speed and pitch', ['speed', 'pitch'], edT),
    fieldset('Timbre', ['lowcut', 'highcut', 'q', 'grit', 'verb'], edT), fieldset('Fades', ['fadeIn', 'fadeOut'], edT));
  $('ed-rev').setAttribute('aria-pressed', !!edT.reverse);
}
async function edGraph(c, isLive) {
  const ok = await ensureWorklet(c);
  const out = c.createGain(); out.connect(c.destination);
  const verb = c.createConvolver(); verb.buffer = impulse(c, scene.space, 7); verb.connect(out);
  const ch = makeChain(c, out, verb, ok && (isLive || edT.pitch !== 0), edT);
  setChain(ch, edT, c, false);
  return { out, ch };
}
/* The piece being heard: the selection, else from the cursor to the end. */
function edPiece(loop) {
  const sel = ed.sel, from = sel ? sel[0] : (ed.cursor >= ed.buf.duration - 0.05 ? 0 : ed.cursor), to = sel ? sel[1] : ed.buf.duration;
  let b = slice(ed.buf, from, to);
  if (edLayers && edLayers.length) {
    for (const lyr of edLayers) {
      if (lyr.buf) {
        b = mixBuffers(b, lyr.buf, lyr.offset || 0, lyr.vol != null ? lyr.vol : 0.8, !!lyr.rev);
      }
    }
  } else if (ed.stackBuf) {
    b = mixBuffers(b, ed.stackBuf, parseFloat($('ed-stack-offset') ? $('ed-stack-offset').value : 0) || 0, parseFloat($('ed-stack-vol') ? $('ed-stack-vol').value : 0.8) || 0.8, !!ed.stackRev);
  }
  const ls = parseFloat($('cut-loop-start') ? $('cut-loop-start').value : 0) || 0;
  const le = parseFloat($('cut-loop-end') ? $('cut-loop-end').value : 0) || 0;
  const hasIntroLoop = loop && (ls > 0 || (le > 0 && le < b.duration));
  if (loop && !hasIntroLoop) b = loopable(b, parseFloat($('cut-xf').value) || 0);
  if (edT.reverse) b = reversed(b);
  return { b, from, to };
}
function envelope(g, T, len, t) {
  let fi = Math.max(0.004, t.fadeIn), fo = Math.max(0.004, t.fadeOut);
  if (fi + fo > len) { const k = len / (fi + fo); fi *= k; fo *= k; }
  g.gain.setValueAtTime(0, T); g.gain.linearRampToValueAtTime(1, T + fi);
  g.gain.setValueAtTime(1, T + len - fo); g.gain.linearRampToValueAtTime(0, T + len);
}
async function edPlay(loop) {
  edStop(); if (!ed.buf) return;
  loop = !!(loop && ed.sel);
  const c = audioCtx();
  if (c.state === 'suspended') await c.resume();
  const G = await edGraph(c, true), { b, from, to } = edPiece(loop);
  const s = c.createBufferSource(), env = c.createGain();
  s.buffer = b;
  const ls = parseFloat($('cut-loop-start') ? $('cut-loop-start').value : 0) || 0;
  const le = parseFloat($('cut-loop-end') ? $('cut-loop-end').value : 0) || 0;
  const hasIntroLoop = loop && (ls > 0 || (le > 0 && le < b.duration));
  if (hasIntroLoop) {
    s.loop = true;
    s.loopStart = ls;
    s.loopEnd = (le > ls && le <= b.duration) ? le : b.duration;
  } else {
    s.loop = loop;
  }
  s.playbackRate.value = edT.speed;
  s.connect(env).connect(G.ch.input);
  const t0 = c.currentTime + 0.03;
  if (!loop) envelope(env, t0, b.duration / edT.speed, edT);
  s.start(t0);
  const me = ed.play = { s, G, t0, from, to, loop, len: b.duration, rev: !!edT.reverse };
  s.onended = () => { if (ed.play === me) { ed.play = null; setTimeout(() => G.out.disconnect(), 4000); drawWave(); } };
  $('ed-loop').setAttribute('aria-pressed', loop); kick();
}
function edStop() {
  if (ed.play) {
    const p = ed.play; ed.play = null;
    try { p.s.stop(); } catch (e) {}
    p.G.out.gain.setTargetAtTime(0, p.G.out.context.currentTime, 0.03); setTimeout(() => p.G.out.disconnect(), 300);
  }
  $('ed-loop').setAttribute('aria-pressed', 'false'); drawWave();
}
function edApply(key) {
  if (!ed.play) return;
  if (key === 'speed') ed.play.s.playbackRate.setTargetAtTime(edT.speed, ed.play.s.context.currentTime, 0.03);
  setChain(ed.play.G.ch, edT, ed.play.s.context, true);
}
$('ed-rev').onclick = () => { edT.reverse = !edT.reverse; $('ed-rev').setAttribute('aria-pressed', edT.reverse); if (ed.play) edPlay(ed.play.loop); changed(); };
$('ed-reset').onclick = () => { resetEdT(null); if (ed.play) edApply(); changed(); };
/* Renders the selection through its sound settings, reverb tail included. */
async function renderCut() {
  const sr = 44100, { b } = edPiece(false), len = b.duration / edT.speed, tail = edT.verb > 0.01 ? scene.space : 0.02;
  const oc = new OfflineAudioContext(2, Math.ceil((len + tail) * sr), sr), G = await edGraph(oc, false);
  const s = oc.createBufferSource(), env = oc.createGain();
  s.buffer = b; s.playbackRate.value = edT.speed; s.connect(env).connect(G.ch.input);
  envelope(env, 0, len, edT); s.start(0);
  const res = await oc.startRendering(), chs = [res.getChannelData(0).slice(), res.getChannelData(1).slice()];
  let peak = 0; chs.forEach(o => { for (let i = 0; i < o.length; i++) peak = Math.max(peak, Math.abs(o[i])); });
  return { chs, sr, k: peak > 0.98 ? 0.98 / peak : 1 };
}
/* ---------- export formats: WAV, or MP3 through lamejs (loaded from cdnjs on first use) ---------- */
const FORMATS = [['wav', 'WAV (lossless, loops cleanly)'], ['mp3-320', 'MP3 320 kbps'], ['mp3-192', 'MP3 192 kbps'], ['mp3-128', 'MP3 128 kbps']];
const LS_FMT = 'hyperjungle-sound-board-format';
let fmtPref = 'wav';
try { const v = localStorage.getItem(LS_FMT); if (FORMATS.some(f => f[0] === v)) fmtPref = v; } catch (e) {}
['cut-fmt', 'sc-fmt'].forEach(id => {
  const s = $(id);
  FORMATS.forEach(([v, l]) => { const o = el('option', '', esc(l)); o.value = v; s.appendChild(o); });
  s.value = fmtPref;
  s.onchange = () => { fmtPref = s.value; ['cut-fmt', 'sc-fmt'].forEach(x => { $(x).value = fmtPref; }); try { localStorage.setItem(LS_FMT, fmtPref); } catch (e) {} };
});
let lamePromise = null;
function loadLame() {
  if (window.lamejs) return Promise.resolve(window.lamejs);
  if (!lamePromise) lamePromise = new Promise((res, rej) => {
    const s = document.createElement('script');
    s.src = 'https://cdnjs.cloudflare.com/ajax/libs/lamejs/1.2.1/lame.min.js';
    s.onload = () => window.lamejs ? res(window.lamejs) : rej(new Error('the MP3 encoder did not load'));
    s.onerror = () => { lamePromise = null; rej(new Error('the MP3 encoder could not be downloaded')); };
    document.head.appendChild(s);
  });
  return lamePromise;
}
async function mp3(chs, sr, k, kbps, onProgress) {
  const lame = await loadLame(), enc = new lame.Mp3Encoder(2, sr, kbps), n = chs[0].length, out = [], B = 1152;
  const toI16 = (src, a, z) => { const o = new Int16Array(z - a); for (let i = a; i < z; i++) { const s = Math.max(-1, Math.min(1, src[i] * k)); o[i - a] = s < 0 ? s * 0x8000 : s * 0x7fff; } return o; };
  for (let i = 0, f = 0; i < n; i += B, f++) {
    const z = Math.min(n, i + B), buf = enc.encodeBuffer(toI16(chs[0], i, z), toI16(chs[1], i, z));
    if (buf.length) out.push(new Uint8Array(buf.buffer, buf.byteOffset, buf.length).slice());
    if (f % 400 === 399) { if (onProgress) onProgress(i / n); await new Promise(r => setTimeout(r, 0)); }
  }
  const end = enc.flush(); if (end.length) out.push(new Uint8Array(end.buffer, end.byteOffset, end.length).slice());
  const data = new Uint8Array(out.reduce((a, b) => a + b.length, 0)); let o = 0; for (const b of out) { data.set(b, o); o += b.length; }
  return data;
}
/* One audio file in the chosen format: {data, ext, label}. */
async function encodeAs(fmt, chs, sr, k, onProgress) {
  if (fmt.startsWith('mp3')) return { data: await mp3(chs, sr, k, +fmt.split('-')[1], onProgress), ext: 'mp3', label: 'MP3 ' + fmt.split('-')[1] + ' kbps' };
  return { data: wav(chs, sr, k), ext: 'wav', label: 'WAV' };
}
const MP3_LOOP_NOTE = ' MP3 pads a few milliseconds of silence at each end, so it will not loop seamlessly: use WAV for loops.';
$('cut-wav').onclick = async () => {
  if (!ed.buf || !ed.sel) return;
  if (!downloadsApi) { edMsg('Saving files is not available in this view.'); return; }
  const cut = cutFromEditor(), name = slug(cut.name), fmt = $('cut-fmt').value;
  edMsg('Rendering the cut...');
  try {
    const { chs, sr, k } = await renderCut(), c = CLIPS[cut.clip];
    if (fmt !== 'wav') edMsg('Encoding MP3...');
    const f = await encodeAs(fmt, chs, sr, k, p => edMsg('Encoding MP3... ' + Math.round(p * 100) + '%'));
    const txt = 'Cut "' + cut.name + '" from "' + c.title + '" by ' + c.user + ' (' + c.lic + ') ' + c.page + ', ' + cut.start + ' to ' + cut.end + ' s\n' +
      'Sound: ' + JSON.stringify(cut.fx) + '\n' + (/BY/.test(c.lic) ? 'Credit the recordist wherever this sound is used.\n' : '') + (/NC/.test(c.lic) ? 'Non-commercial license: not for anything sold.\n' : '');
    await downloadsApi.save({ filename: name + '.zip', data: zip([{ name: name + '.' + f.ext, data: f.data }, { name: name + '-credits.txt', data: new TextEncoder().encode(txt) }]) });
    edMsg('Saved ' + name + '.zip (' + f.label + ' and a credits file).' + (f.ext === 'mp3' && cut.xf > 0 ? MP3_LOOP_NOTE : ''));
  } catch (e) { edMsg(e && e.code === 'declined' ? 'Not saved.' : 'Could not save the cut (' + ((e && (e.code || e.message)) || 'error') + ').'); }
};
$('ed-play').onclick = () => edPlay(false);
$('ed-loop').onclick = () => { if (ed.play && ed.play.loop) edStop(); else edPlay(true); };
$('ed-stop').onclick = edStop;
$('ed-zoomsel').onclick = () => { if (ed.sel) { const pad = (ed.sel[1] - ed.sel[0]) * 0.1; ed.view = [Math.max(0, ed.sel[0] - pad), Math.min(ed.buf.duration, ed.sel[1] + pad)]; drawWave(); } };
$('ed-zoomout').onclick = () => {
  if (!ed.buf) return; const [a, b] = ed.view, c = (a + b) / 2, half = Math.min(ed.buf.duration, (b - a) * 2) / 2;
  let v0 = c - half, v1 = c + half; if (v0 < 0) { v1 -= v0; v0 = 0; } if (v1 > ed.buf.duration) { v0 -= v1 - ed.buf.duration; v1 = ed.buf.duration; }
  ed.view = [Math.max(0, v0), v1]; drawWave();
};
$('ed-all').onclick = () => { if (ed.buf) { ed.view = [0, ed.buf.duration]; drawWave(); } };

/* Loop finder: slides the end of the selection to where the sound best matches its start, then snaps both edges to zero crossings. */
function zeroSnap(d, i) {
  const R = 400;
  for (let k = 0; k < R; k++) {
    for (const j of [i + k, i - k]) if (j > 0 && j < d.length && (d[j - 1] <= 0) !== (d[j] <= 0)) return j;
  }
  return i;
}
$('ed-find').onclick = () => {
  if (!ed.buf || !ed.sel) return;
  const b = ed.buf, sr = b.sampleRate, d0 = b.getChannelData(0), d1 = b.numberOfChannels > 1 ? b.getChannelData(1) : d0;
  const len = ed.sel[1] - ed.sel[0];
  if (len < 0.2) { edMsg('Select at least 0.2 s to find loop points.'); return; }
  const A = Math.round(ed.sel[0] * sr), B = Math.round(ed.sel[1] * sr);
  const W = Math.round(Math.min(0.08, len / 6) * sr), R = Math.round(Math.min(0.5, len / 4) * sr), step = Math.max(1, Math.round(sr / 6000));
  const mono = i => d0[i] + d1[i];
  let best = B, bs = -2;
  for (let e = Math.max(A + 2 * W, B - R); e <= Math.min(b.length - W - 1, B + R); e += step) {
    let s = 0, ea = 0, eb = 0;
    for (let i = 0; i < W; i += 2) { const x = mono(A + i), y = mono(e + i); s += x * y; ea += x * x; eb += y * y; }
    const c = s / Math.sqrt(ea * eb + 1e-12); if (c > bs) { bs = c; best = e; }
  }
  const a2 = zeroSnap(d0, A), b2 = zeroSnap(d0, best);
  ed.sel = [a2 / sr, b2 / sr];
  if (!(parseFloat($('cut-xf').value) > 0)) $('cut-xf').value = Math.min(1, Math.round((ed.sel[1] - ed.sel[0]) / 8 * 20) / 20).toFixed(2);
  syncSel(); drawWave();
  edMsg('Loop match ' + Math.round(Math.max(0, bs) * 100) + '%' + (bs > 0.8 ? ': should repeat cleanly.' : bs > 0.5 ? ': close; the crossfade will smooth it.' : ': weak; try a longer or steadier passage.') + ' Press Loop selection to hear it.');
  if (ed.play && ed.play.loop) edPlay(true);
};

/* Cut clips: the shared list (db) plus ones kept on this device. */
const DEFAULT_AV_CUTS = [
  {
    id: 'cut-av-signal2',
    name: 'ancient signal2',
    clip: 'dailysounds-ghost-ship-sonar',
    start: 0,
    end: 2.5,
    xf: 0.1,
    fx: { pitch: -6, speed: 1.0, lowcut: 200, highcut: 8000, verb: 0.40, vol: 0.95 },
    category: "Ancient's Valley",
    at: Date.now()
  },
  {
    id: 'cut-av-signal-speedy',
    name: 'ancient signal 3 - speedy',
    clip: 'pixabay-cosmic-signal-351588',
    start: 0,
    end: 3.2,
    xf: 0.15,
    fx: { pitch: 2, speed: 1.35, lowcut: 150, verb: 0.30, vol: 0.90 },
    category: "Ancient's Valley",
    at: Date.now()
  },
  {
    id: 'cut-av-taiko-danger',
    name: 'Taiko Battle Cadence (Aligned)',
    clip: 'sfxmint-taiko-drum-02',
    start: 0,
    end: 5.1,
    xf: 0,
    fx: { speed: 1.0, verb: 0.20, vol: 0.95 },
    category: "Ancient's Valley",
    at: Date.now()
  },
  {
    id: 'cut-av-horn-echo',
    name: 'Ancient War Horn Echo',
    clip: 'sfxmint-war-horn-02',
    start: 0,
    end: 4.8,
    xf: 0.2,
    fx: { pitch: -2, verb: 0.45, vol: 0.85 },
    category: "Ancient's Valley",
    at: Date.now()
  },
  {
    id: 'cut-av-geiger-burst',
    name: 'Caustic Geiger Radiation Pulse',
    clip: 'pixabay-sci-fi-geiger-mono-222759',
    start: 1.0,
    end: 4.2,
    xf: 0.1,
    fx: { lowcut: 300, highcut: 7000, vol: 0.85 },
    category: "Ancient's Valley",
    at: Date.now()
  },
  {
    id: 'cut-av-relic-sub',
    name: 'Relic Harmonic Sub-Bass Pulse',
    clip: 'adobe-drone-production-element-imaging-alien-bed-01',
    start: 2.0,
    end: 8.5,
    xf: 0.3,
    fx: { pitch: -4, verb: 0.50, vol: 0.90 },
    category: "Ancient's Valley",
    at: Date.now()
  }
];

let sharedCuts = [], localCuts = [...DEFAULT_AV_CUTS], dbApi = null, me = null, isOwner = false;
function cutFromEditor() {
  const isChain = cutChain && cutChain.length > 1;
  const hasLayers = edLayers && edLayers.length > 0;
  const clipMeta = getClipOrCutMeta(ed.clip);
  let defName = (clipMeta ? clipMeta.title : (CLIPS[ed.clip] ? CLIPS[ed.clip].title : 'Cut')) + ' ' + fmt(ed.sel[0]) + '-' + fmt(ed.sel[1]);
  if (isChain) {
    defName = 'Chain (' + cutChain.length + ' clips) ' + fmt(ed.sel[0]) + '-' + fmt(ed.sel[1]);
  } else if (hasLayers) {
    defName = (clipMeta ? clipMeta.title : 'Cut') + ' + ' + edLayers.length + ' layers ' + fmt(ed.sel[0]) + '-' + fmt(ed.sel[1]);
  }
  const name = $('cut-name').value.trim() || defName;
  const loopStartVal = parseFloat($('cut-loop-start') ? $('cut-loop-start').value : 0) || 0;
  const loopEndVal = parseFloat($('cut-loop-end') ? $('cut-loop-end').value : 0) || 0;
  return {
    name: name.slice(0, 60),
    clip: ed.clip || (cutChain && cutChain[0] ? cutChain[0].id : ''),
    start: Math.round(ed.sel[0] * 1000) / 1000,
    end: Math.round(ed.sel[1] * 1000) / 1000,
    xf: clamp(parseFloat($('cut-xf').value) || 0, 0, 5),
    loopStart: loopStartVal > 0 ? Math.round(loopStartVal * 1000) / 1000 : 0,
    loopEnd: loopEndVal > 0 ? Math.round(loopEndVal * 1000) / 1000 : 0,
    fx: fxOf(edT),
    chain: isChain ? cutChain.map(c => ({ id: c.id, vol: c.vol != null ? c.vol : 1.0, name: c.name || c.id })) : null,
    chainXf: isChain ? cutChainXf : null,
    layers: hasLayers ? edLayers.map(l => ({ id: l.clipId, offset: l.offset || 0, vol: l.vol != null ? l.vol : 0.8, rev: !!l.rev, name: l.name })) : null
  };
}
function trackFromCut(cut) {
  const t = addTrack({ clip: cut.clip, start: cut.start, end: cut.end, name: cut.name }, cut.end - cut.start > 20 ? 'bed' : 'events');
  if (cut.xf > 0) t.loopXf = cut.xf;
  if (cut.fx) Object.assign(t, cleanFx(cut.fx));
  return t;
}
async function saveCut(update) {
  if (!ed.buf || !ed.sel) return;
  const cut = cutFromEditor();
  if (update && ed.editing) {
    const loc = localCuts.find(x => x.id === ed.editing);
    if (loc) { Object.assign(loc, cut); persistLocal(); renderCuts(); edMsg('Updated "' + cut.name + '" on this device.'); return; }
    if (dbApi) {
      try { await dbApi.collection('cuts').doc(ed.editing).set({ ...cut, by: me, at: Date.now() }); edMsg('Updated "' + cut.name + '".'); return; }
      catch (e) { edMsg('Could not update the shared clip (' + ((e && e.code) || 'error') + '). Saved a copy on this device.'); }
    }
  }
  if (dbApi && !update) {
    try { const ref = await dbApi.collection('cuts').add({ ...cut, by: me, at: Date.now() }); ed.editing = ref.id; $('cut-update').hidden = false; edMsg('Saved "' + cut.name + '". Everyone on this page can use it.'); return; }
    catch (e) { /* falls through to a local copy */ }
  }
  const id = 'local-' + uid(); localCuts.unshift({ id, ...cut, at: Date.now() }); persistLocal(); renderCuts();
  ed.editing = id; $('cut-update').hidden = false;
  edMsg('Saved "' + cut.name + '" on this device' + (dbApi ? ' (only editors of this page can share clips).' : '.'));
}

function updateCutLoopSummary() {
  const sumEl = $('cut-loop-summary');
  if (!sumEl) return;
  const selDur = ed.sel ? Math.max(0.01, ed.sel[1] - ed.sel[0]) : (ed.buf ? ed.buf.duration : 0);
  const ls = parseFloat($('cut-loop-start') ? $('cut-loop-start').value : 0) || 0;
  const rawLe = parseFloat($('cut-loop-end') ? $('cut-loop-end').value : 0) || 0;
  const le = (rawLe > ls && rawLe <= selDur) ? rawLe : selDur;

  if (ls > 0.01) {
    const loopSpan = Math.max(0, le - ls);
    sumEl.innerHTML = '<span style="color:#f0ad4e;"><strong>Intro:</strong> 0.00s&ndash;' + ls.toFixed(2) + 's</span> &bull; <span style="color:#52c77d;"><strong>Loop:</strong> ' + ls.toFixed(2) + 's&ndash;' + le.toFixed(2) + 's (' + loopSpan.toFixed(2) + 's)</span>';
  } else if (rawLe > 0.01 && rawLe < selDur - 0.01) {
    sumEl.innerHTML = '<span style="color:#52c77d;"><strong>Loop:</strong> 0.00s&ndash;' + le.toFixed(2) + 's</span>';
  } else {
    sumEl.textContent = 'No intro (loops entire ' + (selDur ? selDur.toFixed(2) + 's' : 'cut') + ')';
  }
}

if ($('cut-loop-start')) $('cut-loop-start').oninput = () => { updateCutLoopSummary(); drawWave(); };
if ($('cut-loop-end')) $('cut-loop-end').oninput = () => { updateCutLoopSummary(); drawWave(); };

if ($('cut-set-loop-start-cursor')) $('cut-set-loop-start-cursor').onclick = () => {
  if (!ed.sel) return;
  const rel = Math.max(0, Math.min(ed.sel[1] - ed.sel[0] - 0.1, ed.cursor - ed.sel[0]));
  $('cut-loop-start').value = rel.toFixed(2);
  updateCutLoopSummary();
  drawWave();
};

if ($('cut-set-loop-end-cursor')) $('cut-set-loop-end-cursor').onclick = () => {
  if (!ed.sel) return;
  const ls = parseFloat($('cut-loop-start').value) || 0;
  const rel = Math.max(ls + 0.1, Math.min(ed.sel[1] - ed.sel[0], ed.cursor - ed.sel[0]));
  $('cut-loop-end').value = rel.toFixed(2);
  updateCutLoopSummary();
  drawWave();
};

if ($('cut-clear-loop-points')) $('cut-clear-loop-points').onclick = () => {
  $('cut-loop-start').value = '0';
  $('cut-loop-end').value = '';
  updateCutLoopSummary();
  drawWave();
};

$('cut-save').onclick = () => saveCut(false);
$('cut-update').onclick = () => saveCut(true);
$('cut-scene').onclick = () => {
  if (!ed.buf || !ed.sel) return;
  const cut = cutFromEditor();
  trackFromCut(cut);
  renderTracks(); changed(); edMsg('Added "' + cut.name + '" to the scene, with its sound settings.');
};
let savedNote = 'Loading saved work...';
function renderCuts() {
  ['cut-list', 'lib-cuts'].forEach(id => renderCutsInto($(id)));
  updateSavedCount();
  if (typeof registerAllCutsToClips === 'function') registerAllCutsToClips();
  try {
    if (typeof renderSoundtrackEditor === 'function' && typeof currentSoundtrack !== 'undefined' && currentSoundtrack) {
      renderSoundtrackEditor();
    }
  } catch(e) {}
}
let savedCutsGroupBy = localStorage.getItem('krator_saved_cuts_groupby') || 'biome';
function setSavedCutsGroupBy(val) {
  savedCutsGroupBy = val;
  try { localStorage.setItem('krator_saved_cuts_groupby', val); } catch(e){}
  document.querySelectorAll('.saved-cuts-groupby-select').forEach(sel => { sel.value = val; });
  renderCuts();
}
function toggleSavedCutSubgroups(open) {
  document.querySelectorAll('.saved-subgroup').forEach(d => { d.open = open; });
}

function getCutBiomeGroup(c) {
  const src = CLIPS[c.clip] || getClipOrCutMeta(c.clip) || (c.chain ? { title: c.name } : null) || {};
  const hay = ((src.tags || []).join(' ') + ' ' + (src.notes || '') + ' ' + (src.title || '') + ' ' + (c.name || '')).toLowerCase();
  if (hay.includes('ancient') || hay.includes('lake') || hay.includes('relic')) return "Ancient's Valley";
  if (hay.includes('nw-lowlands') || hay.includes('nwlowlands') || hay.includes('nw lowlands')) return "NW Lowlands";
  if (hay.includes('sw-lowlands') || hay.includes('swlowlands') || hay.includes('sw lowlands')) return "SW Lowlands";
  if (hay.includes('n-highlands') || hay.includes('nhighlands') || hay.includes('n highlands')) return "N Highlands";
  if (hay.includes('s-highlands') || hay.includes('shighlands') || hay.includes('s highlands')) return "S Highlands";
  if (hay.includes('e-highlands') || hay.includes('ehighlands') || hay.includes('e highlands')) return "E Highlands";
  if (hay.includes('badland')) return "Badlands";
  if (hay.includes('se-basin') || hay.includes('sebasin') || hay.includes('se basin')) return "SE Basin";
  if (hay.includes('outland')) return "Outland";
  if (hay.includes('rift-rim') || hay.includes('riftrim') || hay.includes('rift rim')) return "Rift Rim";
  if (hay.includes('rift-floor') || hay.includes('riftfloor') || hay.includes('rift floor')) return "Rift Floor";
  if (hay.includes('rift-valleys') || hay.includes('riftvalleys') || hay.includes('rift valley')) return "Rift Valleys";
  if (hay.includes('godthrone') || hay.includes('god-throne')) return "Godthrone";
  if (hay.includes('airless-rim') || hay.includes('airlessrim') || hay.includes('airless rim')) return "Airless Rim";
  if (hay.includes('nw-outer-wall') || hay.includes('nwouterwall') || hay.includes('nw outer wall')) return "NW Outer Wall";
  if (hay.includes('farside') || hay.includes('far-side')) return "Farside";
  if (hay.includes('w-outer-wall') || hay.includes('wouterwall') || hay.includes('w outer wall')) return "W Outer Wall";
  if (hay.includes('sw-highlands') || hay.includes('swhighlands') || hay.includes('sw highlands')) return "SW Highlands";
  if (hay.includes('korona')) return "Korona";
  if (hay.includes('east-abyss') || hay.includes('eastabyss') || hay.includes('east abyss')) return "East Abyss";
  return "General / Unassigned Biome";
}

function getCutCultureGroup(c) {
  const src = CLIPS[c.clip] || getClipOrCutMeta(c.clip) || (c.chain ? { title: c.name } : null) || {};
  const hay = ((src.tags || []).join(' ') + ' ' + (src.notes || '') + ' ' + (src.title || '') + ' ' + (c.name || '')).toLowerCase();
  if (hay.includes('jimjam') || hay.includes('kalimba')) return "Jimjam Tribe";
  if (hay.includes('voth') || hay.includes('pan-flute') || hay.includes('panflute')) return "Voth Highland Aerophones";
  if (hay.includes('republic') || hay.includes('military') || hay.includes('fanfare')) return "Republic Guard & Military";
  if (hay.includes('iziz') || hay.includes('violin') || hay.includes('strings')) return "Iziz Freehold Strings";
  if (hay.includes('hykkousoi') || hay.includes('lute') || hay.includes('oud') || hay.includes('sirtos') || hay.includes('kalamatianos')) return "Hykkousoi Plucked & Modal";
  if (hay.includes('beast-riders') || hay.includes('yuni') || hay.includes('fiddle')) return "Beast-Riders & Nomads";
  if (hay.includes('tungangs') || hay.includes('bagpipe')) return "Tungangs Deep Dwellers";
  if (hay.includes('eternal-state') || hay.includes('organ')) return "Eternal State Ceremonial";
  if (hay.includes('coyoteman') || hay.includes('coyote-man') || hay.includes('coyote')) return "Coyote Men / Badland Clans";
  if (hay.includes('korona')) return "Korona Tech & Wreckage";
  if (hay.includes('godthrone')) return "Godthrone Monks";
  return "General / Unassigned Culture";
}

function getCutCategoryGroup(c) {
  const src = CLIPS[c.clip] || getClipOrCutMeta(c.clip) || (c.chain ? { title: c.name } : null) || {};
  const cat = src.category || 'amb.bed';
  return (CAT[cat] && CAT[cat].name) || cat;
}

function renderCutsInto(container) {
  container.textContent = '';
  document.querySelectorAll('.saved-cuts-groupby-select').forEach(sel => { sel.value = savedCutsGroupBy; });
  const all = [...localCuts.map(c => ({ ...c, local: true })), ...sharedCuts];
  if (!dbApi) container.appendChild(el('div', 'saved-status-msg', '<span>' + esc(savedNote) + '</span>'));
  if (!all.length) { container.appendChild(el('div', 'saved-status-msg', '<span>No cut clips yet. In Cut, select a passage and press Save as new clip.</span>')); return; }

  const makeCutLi = (c) => {
    const src = CLIPS[c.clip] || getClipOrCutMeta(c.clip) || (c.chain ? { title: c.name } : null), li = el('li');
    li.appendChild(el('strong', '', esc(c.name)));
    const loopLabel = c.loopStart > 0 ? (' &middot; 🔁 intro ' + c.loopStart + 's / loop') : '';
    li.appendChild(el('span', '', esc(src ? src.title : 'clip not on this page') + ' &middot; ' + secs(c.end - c.start) + (c.xf ? ' &middot; loop ' + c.xf + ' s' : '') + loopLabel + (c.local ? ' &middot; this device' : '')));
    if (!c.local && me && c.by === me) li.appendChild(el('span', 'mine', 'yours'));
    const bt = (label, fn) => { const b = el('button', 'btn mini', esc(label)); b.type = 'button'; b.onclick = fn; b.disabled = !src; li.appendChild(b); return b; };
    bt('Edit', async () => {
      await openInEditor(c.clip, [c.start, c.end], c.id);
      $('cut-name').value = c.name;
      $('cut-xf').value = c.xf || 0;
      if ($('cut-loop-start')) $('cut-loop-start').value = c.loopStart || 0;
      if ($('cut-loop-end')) $('cut-loop-end').value = c.loopEnd || '';
      if (typeof updateCutLoopSummary === 'function') updateCutLoopSummary();
      resetEdT(c.fx);
      if (c.layers && c.layers.length) {
        await loadLayersForCut(c.layers);
        if ($('ed-mode-layer')) $('ed-mode-layer').click();
      } else {
        edLayers = [];
        renderLayersList();
      }
    });
    bt('+ Scene', () => { trackFromCut(c); renderTracks(); changed(); edMsg('Added "' + c.name + '" to the scene.'); });
    bt('+ Soundtrack', (e) => {
      e.stopPropagation();
      const parent = CLIPS[c.clip] || {};
      const cutMeta = {
        id: c.id,
        title: c.name || 'Saved Cut',
        category: parent.category || 'amb.bed',
        duration: Math.max(0.1, (c.end || 0) - (c.start || 0)),
        isCut: true
      };
      if (typeof openSoundtrackAddMenu === 'function') openSoundtrackAddMenu(cutMeta, e.currentTarget);
    });
    const stkBtn = el('button', 'btn mini', '+ Stack');
    stkBtn.type = 'button';
    stkBtn.title = 'Stack or append end-to-end in Cut';
    stkBtn.onclick = (e) => {
      e.stopPropagation();
      document.querySelectorAll('.stk-menu').forEach(m => m.remove());
      const menu = el('div', 'stk-menu');
      const rect = stkBtn.getBoundingClientRect();
      menu.style.top = (window.scrollY + rect.bottom + 4) + 'px';
      menu.style.left = Math.max(10, window.scrollX + rect.left - 40) + 'px';

      const curOffset = ed.sel ? Math.max(0, ed.cursor - ed.sel[0]) : (ed.cursor || 0);
      const snapOffset = ed.sel ? (ed.sel[1] - ed.sel[0]) : (ed.buf ? ed.buf.duration : 0);
      const items = [
        ['🔗 Append End-to-End (Sequence)', async () => {
          await appendClipToCutChain(c.id, cutChain.length === 0);
        }],
        ['Layer (Parallel mix at 0.00s)', async () => {
          await addLayerToCut(c.id, 0);
          showTab('cut');
          if ($('ed-mode-layer')) $('ed-mode-layer').click();
        }],
        ['Layer at Cursor (' + curOffset.toFixed(2) + 's)', async () => {
          await addLayerToCut(c.id, curOffset);
          showTab('cut');
          if ($('ed-mode-layer')) $('ed-mode-layer').click();
        }],
        ['Snap to End of Cut (' + snapOffset.toFixed(2) + 's)', async () => {
          await addLayerToCut(c.id, snapOffset);
          showTab('cut');
          if ($('ed-mode-layer')) $('ed-mode-layer').click();
        }]
      ];

      items.forEach(([label, fn]) => {
        const item = el('button', 'stk-menu-item', label);
        item.type = 'button';
        item.onclick = async () => {
          menu.remove();
          await fn();
        };
        menu.appendChild(item);
      });

      document.body.appendChild(menu);
      const closeMenu = (ev) => {
        if (!menu.contains(ev.target) && ev.target !== stkBtn) {
          menu.remove();
          document.removeEventListener('click', closeMenu);
        }
      };
      setTimeout(() => document.addEventListener('click', closeMenu), 10);
    };
    li.appendChild(stkBtn);
    if (c.local || (me && c.by === me) || isOwner) {
      const del = bt('Delete', async () => {
        if (del.dataset.armed !== '1') { del.dataset.armed = '1'; del.textContent = c.local ? 'Delete?' : 'Delete for everyone?'; return; }
        if (c.local) { localCuts = localCuts.filter(x => x.id !== c.id); persistLocal(); renderCuts(); }
        else { try { await dbApi.collection('cuts').doc(c.id).delete(); } catch (e) { edMsg('Could not delete that clip (' + ((e && e.code) || 'error') + ').'); } }
      });
      del.disabled = false;
    }
    return li;
  };

  if (savedCutsGroupBy === 'flat') {
    const ul = el('ul');
    for (const c of all) ul.appendChild(makeCutLi(c));
    container.appendChild(ul);
  } else {
    const groups = {};
    for (const c of all) {
      let g = 'General';
      if (savedCutsGroupBy === 'biome') g = getCutBiomeGroup(c);
      else if (savedCutsGroupBy === 'culture') g = getCutCultureGroup(c);
      else if (savedCutsGroupBy === 'category') g = getCutCategoryGroup(c);
      if (!groups[g]) groups[g] = [];
      groups[g].push(c);
    }
    const sortedKeys = Object.keys(groups).sort((a,b) => a.localeCompare(b));
    for (const gk of sortedKeys) {
      const gCuts = groups[gk];
      const det = el('details', 'saved-subgroup');
      det.open = true;
      const sum = el('summary');
      sum.innerHTML = '<span>📁 ' + esc(gk) + '</span><span class="count">' + gCuts.length + (gCuts.length === 1 ? ' cut' : ' cuts') + '</span>';
      det.appendChild(sum);
      const ul = el('ul');
      for (const c of gCuts) ul.appendChild(makeCutLi(c));
      det.appendChild(ul);
      container.appendChild(det);
    }
  }
}
/* Saved scenes, drawn in the Library and in Scene. */
let savedScenes = null, scenesError = null;
function renderScenes() {
  ['sc-list', 'lib-scenes'].forEach(id => renderScenesInto($(id)));
  updateSavedCount();
  if (typeof syncSavedScenesDropdown === 'function') syncSavedScenesDropdown();
}
function renderScenesInto(list) {
  list.textContent = '';
  if (scenesError) { list.appendChild(el('li', '', '<span>Saved scenes could not load (' + esc(scenesError) + ').</span>')); return; }
  if (!dbApi || !savedScenes) { list.appendChild(el('li', '', '<span>' + esc(savedNote) + '</span>')); return; }
  if (!savedScenes.length) { list.appendChild(el('li', '', '<span>No saved scenes yet. In Scene, name the scene and press Save scene.</span>')); return; }
  for (const { id, m } of savedScenes) {
    const li = el('li');
    li.appendChild(el('strong', '', esc(m.name || 'Untitled scene')));
    li.appendChild(el('span', '', m.tracks.length + ' tracks &middot; ' + (+m.length || 0) + ' s' + (m.seamless ? ' &middot; loop' : '')));
    if (me && m.by === me) li.appendChild(el('span', 'mine', 'yours'));
    const load = el('button', 'btn mini', 'Load'); load.type = 'button';
    load.onclick = () => { stopScene(); scene = cleanScene(m); sceneDoc = m.by === me || isOwner ? id : null; syncSceneFields(); renderTracks(); changed(); showTab('scene'); smsg('Loaded "' + (scene.name || 'Untitled scene') + '".'); };
    li.appendChild(load);
    if ((me && m.by === me) || isOwner) {
      const del = el('button', 'btn mini', 'Delete'); del.type = 'button';
      del.onclick = async () => {
        if (del.dataset.armed !== '1') { del.dataset.armed = '1'; del.textContent = 'Delete for everyone?'; return; }
        try { await dbApi.collection('scenes').doc(id).delete(); if (sceneDoc === id) sceneDoc = null; } catch (e) { smsg('Could not delete that scene (' + ((e && e.code) || 'error') + ').'); }
      };
      li.appendChild(del);
    }
    list.appendChild(li);
  }
}
function updateSavedCount() {
  const n = (savedScenes ? savedScenes.length : 0), k = localCuts.length + sharedCuts.length;
  $('saved-count').textContent = n + (n === 1 ? ' scene' : ' scenes') + ', ' + k + (k === 1 ? ' cut clip' : ' cut clips');
}

/* ---------- Scene: tracks, engine, render ---------- */
const TLIM = { vol: [0, 1.5], pan: [-1, 1], speed: [0.25, 2], pitch: [-24, 24], lowcut: [20, 5000], highcut: [200, 20000], q: [0, 20],
  grit: [0, 1], verb: [0, 1], start: [0, 300], dur: [0, 300], loopXf: [0, 5], first: [0, 300], every: [0.2, 300], jitter: [0, 120],
  chance: [0, 100], maxLen: [0, 120], fadeIn: [0, 30], fadeOut: [0, 30], rPitch: [0, 24], rVol: [0, 1], rPan: [0, 1] };
function newTrack(src, mode) {
  return { id: uid(), src, mode, mute: false, solo: false, reverse: false, biome: 'hyperjungle', hourCurve: null, weatherCurve: null, vol: 0.8, pan: 0, speed: 1, pitch: 0,
    lowcut: 20, highcut: 20000, q: 0, grit: 0, verb: 0.15, start: 0, dur: 0, loopXf: 1, first: 0, every: 8, jitter: 4, chance: 100,
    maxLen: 0, fadeIn: mode === 'bed' ? 2 : 0.02, fadeOut: mode === 'bed' ? 2 : 0.3, rPitch: 0, rVol: 0, rPan: 0 };
}
/* Saved work from the sound board names clips by their old ids (bare Freesound numbers): read them as the catalogue's. */
const clipId = id => { id = String(id || '').slice(0, 80); return CLIPS[id] ? id : (DATA.legacy[id] || id); };
function cleanSrc(s) { s = s || {}; return { clip: clipId(s.clip), start: clamp(+s.start || 0, 0, 7200), end: clamp(+s.end || 0, 0, 7200), name: String(s.name || '').slice(0, 80) }; }
function cleanTrack(x) {
  x = x || {};
  const t = newTrack(cleanSrc(x.src), x.mode === 'bed' ? 'bed' : 'events');
  for (const k in TLIM) if (x[k] != null && isFinite(+x[k])) t[k] = clamp(+x[k], TLIM[k][0], TLIM[k][1]);
  t.mute = !!x.mute; t.solo = !!x.solo; t.reverse = !!x.reverse;
  t.biome = String(x.biome || 'hyperjungle').toLowerCase().trim().replace(/[^a-z0-9_-]/g, '-').slice(0, 40) || 'hyperjungle';
  if (Array.isArray(x.hourCurve)) t.hourCurve = JSON.parse(JSON.stringify(x.hourCurve));
  if (x.weatherCurve && typeof x.weatherCurve === 'object') t.weatherCurve = JSON.parse(JSON.stringify(x.weatherCurve));
  if (typeof x.id === 'string' && /^[a-z0-9_-]{1,32}$/.test(x.id)) t.id = x.id;
  return t;
}
const SDEF = { name: '', length: 60, seamless: true, xf: 3, fadeIn: 2, fadeOut: 3, space: 2, master: 0.9, seed: 1, normalize: true, tracks: [] };
function cleanScene(x) {
  x = x || {};
  const s = { ...SDEF, tracks: [] };
  s.name = String(x.name || '').slice(0, 80);
  const num = (k, lo, hi) => { if (x[k] != null && isFinite(+x[k])) s[k] = clamp(+x[k], lo, hi); };
  num('length', 2, 300); num('xf', 0.2, 10); num('fadeIn', 0, 30); num('fadeOut', 0, 30); num('space', 0.2, 8); num('master', 0, 1.5); num('seed', 0, 999999);
  s.seed = Math.round(s.seed);
  if (x.seamless != null) s.seamless = !!x.seamless;
  if (x.normalize != null) s.normalize = !!x.normalize;
  if (Array.isArray(x.tracks)) s.tracks = x.tracks.slice(0, 24).map(cleanTrack);
  return s;
}
let scene = cleanScene({}), sceneDoc = null;
function addTrack(src, mode) { const t = newTrack(cleanSrc(src), mode); scene.tracks.push(t); return t; }
const isActive = t => t.__ed ? true : scene.tracks.some(x => x.solo) ? t.solo : !t.mute;
function smsg(t) { $('sc-msg').textContent = t || ''; }

/* scene settings fields */
const SFIELDS = [['sc-name', 'name', 'text'], ['sc-len', 'length', 2, 300], ['sc-xf', 'xf', 0.2, 10], ['sc-fin', 'fadeIn', 0, 30], ['sc-fout', 'fadeOut', 0, 30],
  ['sc-space', 'space', 0.2, 8], ['sc-master', 'master', 0, 1.5], ['sc-seed', 'seed', 0, 999999]];
function syncSceneFields() {
  SFIELDS.forEach(([id, k]) => { $(id).value = scene[k]; });
  $('sc-seamless').checked = scene.seamless; $('sc-norm').checked = scene.normalize;
  $('sc-fin').disabled = $('sc-fout').disabled = scene.seamless; $('sc-xf').disabled = !scene.seamless;
}
SFIELDS.forEach(([id, k, lo, hi]) => {
  $(id).onchange = () => {
    if (lo === 'text') scene[k] = $(id).value.slice(0, 80);
    else { scene[k] = clamp(parseFloat($(id).value) || 0, lo, hi); if (k === 'seed') scene[k] = Math.round(scene[k]); $(id).value = scene[k]; }
    if (live && k === 'master') live.master.gain.setTargetAtTime(scene.master, live.c.currentTime, 0.05);
    if (live && (k === 'space' || k === 'seed')) restartSoon();
    changed();
  };
});
$('sc-seamless').onchange = () => { scene.seamless = $('sc-seamless').checked; syncSceneFields(); changed(); };
$('sc-norm').onchange = () => { scene.normalize = $('sc-norm').checked; changed(); };
$('sc-reroll').onclick = () => { scene.seed = Math.floor(Math.random() * 999999); $('sc-seed').value = scene.seed; if (live) restartSoon(); changed(); };

/* Where each track's calls land: a fixed random sequence per seed and track, so the timeline, live play and the render agree. */
const planCache = new Map();
function planFor(t, horizon) {
  const key = [scene.seed, t.id, t.first, t.every, t.jitter, t.chance, t.rPitch, t.rVol, t.rPan, horizon].join('|');
  if (planCache.has(key)) return planCache.get(key);
  const r = mulberry32((scene.seed * 2654435761) ^ hashStr(t.id)), out = [];
  let at = t.first;
  while (at < horizon && out.length < 5000) {
    const c = r(), p = r() * 2 - 1, v = r(), pn = r() * 2 - 1, j = r() * 2 - 1;
    if (c * 100 < t.chance) out.push({ at, det: p * t.rPitch * 100, vol: 1 - v * t.rVol, pan: pn * t.rPan });
    at += Math.max(0.2, t.every + j * t.jitter);
  }
  planCache.set(key, out);
  if (planCache.size > 200) planCache.delete(planCache.keys().next().value);
  return out;
}
function impulse(c, secsLen, seed) {
  const sr = c.sampleRate, n = Math.max(64, Math.round(secsLen * sr)), b = c.createBuffer(2, n, sr), r = mulberry32(seed ^ 0x9e3779b9);
  for (let ch = 0; ch < 2; ch++) { const d = b.getChannelData(ch); for (let i = 0; i < n; i++) d[i] = (r() * 2 - 1) * Math.pow(1 - i / n, 3); }
  return b;
}
const gritCache = {};
function gritCurve(g) {
  if (g <= 0.001) return null;
  const k = Math.round(g * 100); if (gritCache[k]) return gritCache[k];
  const n = 2048, cv = new Float32Array(n), a = 1 + g * 40;
  for (let i = 0; i < n; i++) { const x = i / (n - 1) * 2 - 1; cv[i] = Math.tanh(a * x) / Math.tanh(a); }
  return (gritCache[k] = cv);
}
function makeChain(c, master, verb, withShift, t) {
  const input = c.createGain(), sh = withShift ? makeShifter(c, t.pitch) : null;
  const hp = c.createBiquadFilter(), lp = c.createBiquadFilter(), ws = c.createWaveShaper(), pan = c.createStereoPanner(), vol = c.createGain(), send = c.createGain();
  hp.type = 'highpass'; lp.type = 'lowpass'; ws.oversample = '2x';
  (sh ? input.connect(sh) : input).connect(hp).connect(lp).connect(ws).connect(pan).connect(vol).connect(master);
  vol.connect(send).connect(verb);
  return { input, sh, hp, lp, ws, pan, vol, send, bed: null };
}
function getAreaWeight(areaName) {
  areaName = (areaName || 'all').toLowerCase();
  if (areaName === 'all' || areaName === 'both') return 1.0;
  const s = $('sc-area-weight-' + areaName);
  if (s) return +s.value || 0;
  const blendEl = $('sc-biome-blend');
  if (blendEl) {
    const blend = +blendEl.value || 0;
    if (areaName === 'hyperjungle') return 1.0 - blend;
    if (areaName === 'savannah') return blend;
  }
  return 1.0;
}
function calcTrackGain(t) {
  if (!isActive(t)) return 0;
  let baseVol = t.vol / (1 + (t.grit || 0) * 1.5);
  if (t.__ed) return baseVol;
  const hour = +($('sc-hour') ? $('sc-hour').value : 12);
  const rain = +($('sc-rain') ? $('sc-rain').value : 0);
  const wind = +($('sc-wind') ? $('sc-wind').value : 0.5);
  const fog = +($('sc-fog') ? $('sc-fog').value : 0);

  let bWeight = 1.0;
  const b = (t.biome || 'all').toLowerCase();
  if (b !== 'all' && b !== 'both') {
    bWeight = getAreaWeight(b);
  }

  let hWeight = 1.0;
  if (t.hourCurve && window.KSOUNDSCAPE) {
    hWeight = window.KSOUNDSCAPE.evalHour(t.hourCurve, hour);
  }

  let wWeight = 1.0;
  if (t.weatherCurve && window.KSOUNDSCAPE) {
    wWeight = window.KSOUNDSCAPE.evalWeather(t.weatherCurve, { rain, wind, fog });
  }

  return baseVol * bWeight * hWeight * wWeight;
}
function setChain(ch, t, c, isLive) {
  const set = (p, v) => { if (isLive) p.setTargetAtTime(v, c.currentTime, 0.03); else p.value = v; };
  set(ch.vol.gain, calcTrackGain(t));
  set(ch.pan.pan, t.pan); set(ch.hp.frequency, t.lowcut); set(ch.lp.frequency, t.highcut);
  ch.hp.Q.value = t.q; ch.lp.Q.value = t.q; set(ch.send.gain, t.verb);
  ch.ws.curve = gritCurve(t.grit);
  if (ch.sh) ch.sh.parameters.get('ratio').value = st2r(t.pitch);
  if (ch.bed) set(ch.bed.playbackRate, t.speed);
}
async function buildGraph(c, isLive) {
  const ok = await ensureWorklet(c);
  const out = c.createGain(); out.connect(c.destination);
  const lim = c.createDynamicsCompressor();
  lim.threshold.value = -3; lim.knee.value = 6; lim.ratio.value = 12; lim.attack.value = 0.003; lim.release.value = 0.2;
  const master = c.createGain(); master.gain.value = scene.master; master.connect(lim).connect(out);
  const verb = c.createConvolver(); verb.buffer = impulse(c, scene.space, scene.seed); verb.connect(master);
  const G = { c, out, master, verb, tracks: [], isLive, seamless: !isLive && scene.seamless, errors: [], srcs: [] };
  for (const t of scene.tracks) {
    let buf;
    try { buf = await trackBuffer(t.src, { xf: t.mode === 'bed' ? t.loopXf : 0, rev: t.reverse }); }
    catch (e) { G.errors.push(t.src.name || t.src.clip); continue; }
    const ch = makeChain(c, master, verb, ok && (isLive || t.pitch !== 0), t);
    setChain(ch, t, c, false);
    G.tracks.push({ t, buf, ch, bedStarted: false });
  }
  return G;
}
function startBed(G, tr, t0, from) {
  const t = tr.t, b = tr.buf, c = G.c;
  const start = t.start, end = t.dur > 0 ? t.start + t.dur : Infinity;
  if (end <= from) { tr.bedStarted = true; return; }
  const begin = Math.max(start, from), s = c.createBufferSource(), g = c.createGain();
  s.buffer = b; s.loop = true; s.playbackRate.value = t.speed;
  s.connect(g).connect(tr.ch.input);
  const T = t0 + begin, offset = ((begin - start) * t.speed) % b.duration;
  let fi = (G.seamless && start === 0) ? 0 : (from <= start ? t.fadeIn : 0), fo = end < Infinity ? (t.fadeOut || 0.004) : 0;
  if (end < Infinity && fi + fo > t.dur) { const k = t.dur / (fi + fo); fi *= k; fo *= k; }
  if (fi > 0) { g.gain.setValueAtTime(0, T); g.gain.linearRampToValueAtTime(1, T + fi); }
  if (end < Infinity) { g.gain.setValueAtTime(1, t0 + end - fo); g.gain.linearRampToValueAtTime(0, t0 + end); s.stop(t0 + end + 0.05); }
  s.start(Math.max(T, c.currentTime), offset);
  tr.ch.bed = s; tr.bedStarted = true; G.srcs.push(s);
}
function playEvent(G, tr, ev, t0) {
  const t = tr.t, b = tr.buf, c = G.c;
  const eff = calcTrackGain(t);
  if (eff <= 0.001) return;
  const rate = t.speed * Math.pow(2, ev.det / 1200);
  const srcLen = t.maxLen > 0 ? Math.min(t.maxLen, b.duration) : b.duration, len = srcLen / rate, T = t0 + ev.at;
  if (G.isLive && T < c.currentTime) return;
  const s = c.createBufferSource(), g = c.createGain();
  s.buffer = b; s.playbackRate.value = rate;
  let fi = Math.max(0.004, t.fadeIn), fo = Math.max(0.004, t.fadeOut);
  if (fi + fo > len) { const k = len / (fi + fo); fi *= k; fo *= k; }
  g.gain.setValueAtTime(0, T); g.gain.linearRampToValueAtTime(ev.vol, T + fi);
  g.gain.setValueAtTime(ev.vol, T + len - fo); g.gain.linearRampToValueAtTime(0, T + len);
  s.connect(g);
  if (ev.pan) { const p = c.createStereoPanner(); p.pan.value = clamp(ev.pan, -1, 1); g.connect(p).connect(tr.ch.input); } else g.connect(tr.ch.input);
  s.start(T, 0, srcLen + 0.01);
  if (G.isLive) { G.srcs.push(s); s.onended = () => { const i = G.srcs.indexOf(s); if (i >= 0) G.srcs.splice(i, 1); }; }
}
function schedule(G, from, to, t0, horizon) {
  for (const tr of G.tracks) {
    const t = tr.t;
    if (t.mode === 'bed') { if (!tr.bedStarted && t.start < to) startBed(G, tr, t0, from); continue; }
    for (const ev of planFor(t, horizon)) { if (ev.at >= to) break; if (ev.at >= from) playEvent(G, tr, ev, t0); }
  }
}

/* live play */
let live = null, liveToken = 0, restartTimer = null;
async function playScene() {
  stopScene(true);
  if (!scene.tracks.length) { smsg('Add tracks first: press + Scene on a clip in the Library or Cut.'); return; }
  const token = ++liveToken, c = audioCtx();
  smsg('Loading ' + scene.tracks.length + ' tracks...');
  const G = await buildGraph(c, true);
  if (token !== liveToken) { G.out.disconnect(); return; }
  G.t0 = c.currentTime + 0.15; G.until = 0;
  const tick = () => {
    const now = c.currentTime - G.t0, to = now + 1.5;
    if (to > G.until) { schedule(G, G.until, to, G.t0, 3600); G.until = to; }
  };
  tick(); G.timer = setInterval(tick, 250);
  live = G; $('sc-play').textContent = 'Stop scene';
  smsg(G.errors.length ? 'Could not load: ' + G.errors.join(', ') : 'Playing. Changes to sliders apply as you move them.');
  updateStatus(); kick();
}
function stopScene(quiet) {
  liveToken++;
  if (restartTimer) { clearTimeout(restartTimer); restartTimer = null; }
  if (!live) return;
  clearInterval(live.timer);
  const G = live; live = null;
  const now = G.c.currentTime;
  G.out.gain.setTargetAtTime(0, now, 0.05);
  setTimeout(() => { G.srcs.forEach(s => { try { s.stop(); } catch (e) {} }); G.tracks.forEach(tr => { try { tr.ch.bed && tr.ch.bed.stop(); } catch (e) {} }); G.out.disconnect(); }, 300);
  $('sc-play').textContent = 'Play scene'; if (!quiet) smsg('');
  updateStatus(); drawTimeline();
}
function restartSoon() { if (!live) return; clearTimeout(restartTimer); restartTimer = setTimeout(() => { restartTimer = null; if (live) playScene(); }, 350); }
function applyLive(t) {
  if (!live) return;
  live.tracks.forEach(tr => { setChain(tr.ch, tr.t, live.c, true); });
}
$('sc-play').onclick = () => { if (live) stopScene(); else playScene(); };

/* render */
let baked = null;
$('sc-render').onclick = async () => {
  if (!scene.tracks.length) { smsg('Add tracks first.'); return; }
  stopScene(true);
  smsg('Rendering...'); $('sc-render').disabled = true;
  try {
    const sr = 44100, L = scene.length, X = scene.seamless ? Math.min(scene.xf, L / 2) : 0, total = L + X;
    const oc = new OfflineAudioContext(2, Math.ceil(total * sr), sr);
    const G = await buildGraph(oc, false);
    schedule(G, 0, total, 0, total);
    if (!scene.seamless) {
      const g = G.out.gain, fi = Math.min(scene.fadeIn, L / 2), fo = Math.min(scene.fadeOut, L / 2);
      if (fi > 0) { g.setValueAtTime(0, 0); g.linearRampToValueAtTime(1, fi); }
      if (fo > 0) { g.setValueAtTime(1, L - fo); g.linearRampToValueAtTime(0, L); }
    }
    const res = await oc.startRendering();
    const n = Math.round(L * sr), xn = Math.min(Math.round(X * sr), res.length - n);
    const chs = [0, 1].map(i => {
      const d = res.getChannelData(i), o = d.slice(0, n);
      for (let k = 0; k < xn; k++) { const u = k / xn; o[k] = o[k] * Math.sin(u * Math.PI / 2) + d[n + k] * Math.cos(u * Math.PI / 2); }
      return o;
    });
    let peak = 0; chs.forEach(o => { for (let i = 0; i < o.length; i++) peak = Math.max(peak, Math.abs(o[i])); });
    const k = peak < 1e-6 ? 1 : scene.normalize ? 0.89 / peak : peak > 0.98 ? 0.98 / peak : 1;
    const data = wav(chs, sr, k);
    if (baked) URL.revokeObjectURL(baked.url);
    const name = slug(scene.name);
    baked = { url: URL.createObjectURL(new Blob([data], { type: 'audio/wav' })), name, L, wav: data, chs, sr, k, credits: credits(), seamless: scene.seamless };
    $('sc-audio').src = baked.url; $('sc-baked').hidden = false; $('sc-wavmsg').textContent = '';
    smsg('Rendered ' + L + ' s' + (scene.seamless ? ' as a seamless loop' : '') + (peak < 1e-6 ? '; it came out silent: check mutes and start times' : '') +
      (G.errors.length ? '. Could not load: ' + G.errors.join(', ') : '') + '. The player below loops it.');
  } catch (e) { smsg('Render failed: ' + ((e && e.message) || e)); }
  $('sc-render').disabled = false;
};
$('sc-seam').onclick = () => { const a = $('sc-audio'); if (!baked) return; a.loop = true; a.currentTime = Math.max(0, baked.L - 3); a.play().catch(() => {}); };
function wav(chs, sr, k) {
  const n = chs[0].length, buf = new ArrayBuffer(44 + n * 4), v = new DataView(buf);
  const str = (o, s) => { for (let i = 0; i < s.length; i++) v.setUint8(o + i, s.charCodeAt(i)); };
  str(0, 'RIFF'); v.setUint32(4, 36 + n * 4, true); str(8, 'WAVEfmt '); v.setUint32(16, 16, true); v.setUint16(20, 1, true);
  v.setUint16(22, 2, true); v.setUint32(24, sr, true); v.setUint32(28, sr * 4, true); v.setUint16(32, 4, true); v.setUint16(34, 16, true);
  str(36, 'data'); v.setUint32(40, n * 4, true);
  for (let i = 0, o = 44; i < n; i++) for (let c = 0; c < 2; c++, o += 2) {
    const s = Math.max(-1, Math.min(1, chs[c][i] * k)); v.setInt16(o, s < 0 ? s * 0x8000 : s * 0x7fff, true);
  }
  return new Uint8Array(buf);
}
const CRC = (() => { const t = new Uint32Array(256); for (let n = 0; n < 256; n++) { let c = n; for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1; t[n] = c >>> 0; } return t; })();
function crc32(d) { let c = 0xffffffff; for (let i = 0; i < d.length; i++) c = CRC[(c ^ d[i]) & 255] ^ (c >>> 8); return (c ^ 0xffffffff) >>> 0; }
function zip(files) {
  const enc = new TextEncoder(), parts = [], central = []; let off = 0;
  for (const f of files) {
    const name = enc.encode(f.name), crc = crc32(f.data), sz = f.data.length;
    const h = new DataView(new ArrayBuffer(30));
    h.setUint32(0, 0x04034b50, true); h.setUint16(4, 20, true); h.setUint32(14, crc, true); h.setUint32(18, sz, true);
    h.setUint32(22, sz, true); h.setUint16(26, name.length, true);
    parts.push(new Uint8Array(h.buffer), name, f.data);
    const cd = new DataView(new ArrayBuffer(46));
    cd.setUint32(0, 0x02014b50, true); cd.setUint16(4, 20, true); cd.setUint16(6, 20, true); cd.setUint32(16, crc, true);
    cd.setUint32(20, sz, true); cd.setUint32(24, sz, true); cd.setUint16(28, name.length, true); cd.setUint32(42, off, true);
    central.push(new Uint8Array(cd.buffer), name);
    off += 30 + name.length + sz;
  }
  const csz = central.reduce((a, b) => a + b.length, 0), end = new DataView(new ArrayBuffer(22));
  end.setUint32(0, 0x06054b50, true); end.setUint16(8, files.length, true); end.setUint16(10, files.length, true);
  end.setUint32(12, csz, true); end.setUint32(16, off, true);
  return new Blob([...parts, ...central, new Uint8Array(end.buffer)], { type: 'application/zip' });
}
const slug = s => (s || 'hyperjungle-scene').toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '').slice(0, 60) || 'hyperjungle-scene';
function credits() {
  const L = ['Hyperjungle Sound Board scene: ' + (scene.name || 'untitled'), 'Length ' + scene.length + ' s' + (scene.seamless ? ', seamless loop' : '') + ', seed ' + scene.seed, '', 'Tracks:'];
  const lic = new Set();
  scene.tracks.forEach(t => {
    const c = CLIPS[t.src.clip]; if (!c) return; lic.add(c.lic);
    L.push('- ' + (t.src.name || c.title) + ' (' + t.mode + '): from "' + c.title + '" by ' + c.user + ', ' + c.lic + ', ' + c.page +
      (t.src.start || t.src.end ? ' [' + t.src.start + ' to ' + (t.src.end || 'end') + ' s]' : ''));
  });
  if ([...lic].some(x => /BY/.test(x))) L.push('', 'This scene uses CC BY material: credit those recordists wherever the sound is used.');
  if ([...lic].some(x => /NC/.test(x))) L.push('CC BY-NC material is in this scene: it may not go into anything sold.');
  return L.join('\n') + '\n';
}

/* track cards */
const SLIDERS = {
  vol: ['Volume', { min: 0, max: 1.5, step: 0.01, fmt: v => Math.round(v * 100) + '%' }],
  pan: ['Pan', { min: -1, max: 1, step: 0.01, fmt: v => Math.abs(v) < 0.02 ? 'centre' : (v < 0 ? 'L ' : 'R ') + Math.round(Math.abs(v) * 100) }],
  speed: ['Speed (pitch follows)', { min: 0.25, max: 2, step: 0.01, fmt: v => v.toFixed(2) + 'x' }],
  pitch: ['Pitch, speed kept', { min: -24, max: 24, step: 1, fmt: v => (v > 0 ? '+' : '') + v + ' st', cls: 'pitchctl' }],
  lowcut: ['Low cut', { min: 20, max: 5000, log: true, fmt: v => v < 25 ? 'off' : Math.round(v) + ' Hz' }],
  highcut: ['High cut', { min: 200, max: 20000, log: true, fmt: v => v > 19000 ? 'off' : v >= 1000 ? (v / 1000).toFixed(1) + ' kHz' : Math.round(v) + ' Hz' }],
  q: ['Resonance', { min: 0, max: 20, step: 0.5, fmt: v => v.toFixed(1) + ' dB' }],
  grit: ['Grit', { min: 0, max: 1, step: 0.01, fmt: v => Math.round(v * 100) + '%' }],
  verb: ['Space (reverb)', { min: 0, max: 1, step: 0.01, fmt: v => Math.round(v * 100) + '%' }],
  start: ['Starts at', { min: 0, max: 300, step: 0.5, fmt: secs, plan: true }],
  dur: ['Plays for', { min: 0, max: 300, step: 0.5, fmt: v => v === 0 ? 'to the end' : secs(v), plan: true }],
  loopXf: ['Loop smoothing', { min: 0, max: 5, step: 0.05, fmt: v => v === 0 ? 'off' : secs(v), rebuild: true }],
  first: ['First call at', { min: 0, max: 120, step: 0.1, fmt: secs, plan: true }],
  every: ['Every', { min: 0.2, max: 120, log: true, fmt: secs, plan: true }],
  jitter: ['Plus or minus', { min: 0, max: 60, step: 0.1, fmt: v => v === 0 ? 'exact' : secs(v), plan: true }],
  chance: ['Chance', { min: 0, max: 100, step: 1, fmt: v => Math.round(v) + '%', plan: true }],
  maxLen: ['Max length', { min: 0, max: 60, step: 0.1, fmt: v => v === 0 ? 'whole' : secs(v), plan: true }],
  fadeIn: ['Fade in', { min: 0, max: 20, step: 0.01, fmt: v => v < 0.03 ? 'sudden' : secs(v), plan: true }],
  fadeOut: ['Fade out', { min: 0, max: 20, step: 0.01, fmt: v => v < 0.03 ? 'sudden' : secs(v), plan: true }],
  rPitch: ['Pitch spread', { min: 0, max: 12, step: 0.5, fmt: v => v === 0 ? 'none' : '±' + v + ' st', plan: true }],
  rVol: ['Volume spread', { min: 0, max: 1, step: 0.01, fmt: v => v === 0 ? 'none' : '-' + Math.round(v * 100) + '%', plan: true }],
  rPan: ['Pan spread', { min: 0, max: 1, step: 0.01, fmt: v => v === 0 ? 'none' : '±' + Math.round(v * 100), plan: true }]
};
function slider(t, key) {
  const [label, o] = SLIDERS[key];
  const f = el('label', 'sl' + (o.cls ? ' ' + o.cls : ''));
  const top = el('span', 'sl-top'), val = el('output');
  top.append(el('span', '', esc(label)), val);
  const r = el('input'); r.type = 'range'; r.id = 'T' + t.id + '-' + key;
  const toS = v => o.log ? Math.log(v / o.min) / Math.log(o.max / o.min) * 1000 : v, fromS = s => o.log ? o.min * Math.pow(o.max / o.min, s / 1000) : +s;
  r.min = o.log ? 0 : o.min; r.max = o.log ? 1000 : o.max; r.step = o.log ? 1 : o.step; r.value = toS(t[key]);
  const show = () => { val.textContent = o.fmt(t[key]); };
  r.oninput = () => {
    let v = fromS(r.value); if (o.log) v = Math.round(v * 100) / 100;
    t[key] = clamp(v, TLIM[key][0], TLIM[key][1]); show();
    if (t.__ed) { edApply(key); changed(true); return; }
    if (o.rebuild || (key === 'speed' && t.mode === 'events')) { if (o.rebuild) restartSoon(); } else applyLive(t);
    if (o.plan || key === 'speed') drawTimeline();
    changed(true);
  };
  show(); f.append(top, r); return f;
}
function fieldset(name, keys, t) { const fs = el('fieldset'); fs.appendChild(el('legend', '', esc(name))); keys.forEach(k => fs.appendChild(slider(t, k))); return fs; }
function renderTracks() {
  const box = $('tracks'); box.textContent = '';
  updateStatus();
  if (!scene.tracks.length) { box.appendChild(el('p', 'empty', 'No tracks yet. Press + Scene on a clip in the Library, or on a cut in Cut.')); drawTimeline(); return; }
  scene.tracks.forEach((t, i) => {
    const c = CLIPS[t.src.clip];
    const card = el('div', 'tcard' + (isActive(t) ? '' : ' off')); card.style.setProperty('--tc', 'var(--c' + (i % 6) + ')');
    card.id = 'track-' + t.id; card.setAttribute('data-comment-target', '');
    const head = el('div', 'thead');
    const nm = el('input', 'tname'); nm.type = 'text'; nm.value = t.src.name || (c ? c.title : t.src.clip); nm.maxLength = 80; nm.id = 'T' + t.id + '-name';
    nm.setAttribute('aria-label', 'Track name'); nm.onchange = () => { t.src.name = nm.value.slice(0, 80); changed(); };
    const seg = el('div', 'seg'); seg.setAttribute('role', 'group'); seg.setAttribute('aria-label', 'How this track plays');
    [['bed', 'Bed'], ['events', 'Calls']].forEach(([m, l]) => {
      const b = el('button', '', l); b.type = 'button'; b.setAttribute('aria-pressed', t.mode === m);
      b.onclick = () => { if (t.mode === m) return; t.mode = m; renderTracks(); restartSoon(); changed(); }; seg.appendChild(b);
    });
    const bseg = el('div', 'field-inline');
    bseg.style.display = 'inline-flex'; bseg.style.alignItems = 'center'; bseg.style.gap = '5px';
    const blbl = el('span', '', 'Area:');
    blbl.style.font = '500 11px var(--mono)'; blbl.style.color = 'var(--muted)';
    const bInput = el('input', 'fmt');
    bInput.type = 'text'; bInput.value = t.biome || 'hyperjungle';
    bInput.style.width = '120px'; bInput.style.padding = '3px 6px'; bInput.style.font = '500 12px var(--mono)';
    bInput.title = 'Designate area or biome manually (e.g. ancients-valley, hyperjungle, savannah, swhighlands, wouterwall, ruins, all)';
    bInput.onchange = () => {
      t.biome = String(bInput.value || 'hyperjungle').toLowerCase().trim().replace(/[^a-z0-9_-]/g, '-').slice(0, 40) || 'hyperjungle';
      applyLive(t); updateAreaBlendSliders(); renderTracks(); drawTimeline(); changed();
    };
    const bSelect = el('select', 'fmt');
    bSelect.style.width = 'auto'; bSelect.style.padding = '3px 4px'; bSelect.style.font = '500 11px var(--mono)';
    bSelect.title = 'Choose an area preset';
    [
      ['', 'Preset area...'],
      ['ancients-valley', "Ancient's Valley"],
      ['hyperjungle', 'Hyperjungle'],
      ['savannah', 'Savannah'],
      ['nwlowlands', 'NW Lowlands'],
      ['swlowlands', 'SW Lowlands'],
      ['nhighlands', 'N Highlands'],
      ['shighlands', 'S Highlands'],
      ['ehighlands', 'E Highlands'],
      ['swhighlands', 'SW Highlands'],
      ['badlands', 'Badlands'],
      ['sebasin', 'SE Basin'],
      ['outland', 'Outland'],
      ['riftrim', 'Rift Rim'],
      ['riftfloor', 'Rift Floor'],
      ['riftvalleys', 'Rift Valleys'],
      ['godthrone', 'Godthrone'],
      ['airlessrim', 'Airless Rim'],
      ['nwouterwall', 'NW Outer Wall'],
      ['farside', 'Farside'],
      ['wouterwall', 'W Outer Wall'],
      ['korona', 'Korona'],
      ['eastabyss', 'East Abyss'],
      ['the-cut', 'The Cut'],
      ['caustic-catch', 'Caustic Catch'],
      ['underground', 'Underground / Tungangs'],
      ['floodlands', 'Ruined Floodlands'],
      ['volcano', 'Throne Volcano'],
      ['ring-sea', 'Ring Sea'],
      ['ruins', 'Ruins'],
      ['canyon', 'Canyon'],
      ['lake', 'Valley Lake'],
      ['all', 'Global / All']
    ].forEach(([val, lbl]) => {
      const o = el('option', '', lbl); o.value = val;
      bSelect.appendChild(o);
    });
    bSelect.onchange = () => {
      if (!bSelect.value) return;
      t.biome = bSelect.value; bInput.value = t.biome; bSelect.value = '';
      applyLive(t); updateAreaBlendSliders(); renderTracks(); drawTimeline(); changed();
    };
    bseg.append(blbl, bInput, bSelect);
    const tog = (label, key) => {
      const b = el('button', 'btn mini', label); b.type = 'button'; b.setAttribute('aria-pressed', !!t[key]);
      b.onclick = () => { t[key] = !t[key]; if (key === 'reverse') restartSoon(); else applyLive(t); renderTracks(); changed(); }; return b;
    };
    const act = (label, fn) => { const b = el('button', 'btn mini', label); b.type = 'button'; b.onclick = fn; return b; };
    const cmt = act('Comment', () => openComments(card)); cmt.classList.add('cmt'); cmt.hidden = !commentsOn;
    head.append(nm, seg, bseg, tog('Solo', 'solo'), tog('Mute', 'mute'), tog('Reverse', 'reverse'),
      act('+ Stack', () => {
        const picker = el('select', 'fmt'); picker.style.maxWidth = '180px'; picker.style.margin = '0 4px';
        const d0 = el('option', '', 'Choose clip to stack...'); d0.value = ''; picker.appendChild(d0);
        DATA.clips.forEach(cl => {
          const o = el('option', '', esc(cl.title)); o.value = cl.id; picker.appendChild(o);
        });
        picker.onchange = () => {
          if (!picker.value) return;
          const sT = cleanTrack(JSON.parse(JSON.stringify(t)));
          sT.id = uid();
          sT.src = { clip: picker.value, start: 0, end: 0, name: (CLIPS[picker.value] ? CLIPS[picker.value].title : picker.value) + ' (Stacked on ' + (t.src.name || t.src.clip) + ')' };
          sT.vol = t.vol * 0.8;
          scene.tracks.splice(i + 1, 0, sT);
          renderTracks(); restartSoon(); changed();
        };
        head.insertBefore(picker, cmt);
        picker.focus();
      }),
      act('Duplicate', () => { const d = cleanTrack(JSON.parse(JSON.stringify(t))); d.id = uid(); scene.tracks.splice(i + 1, 0, d); renderTracks(); restartSoon(); changed(); }),
      act('Cut', () => { resetEdT(fxOf(t)); openInEditor(t.src.clip, t.src.end > 0 ? [t.src.start, t.src.end] : null); $('cut-name').value = t.src.name || ''; }),
      act('Remove', () => { scene.tracks.splice(i, 1); renderTracks(); restartSoon(); changed(); }), cmt);
    let curveBadges = '';
    if (t.hourCurve) curveBadges += ' · [Hour Curve]';
    if (t.weatherCurve) { const wKeys = Object.keys(t.weatherCurve).join('/'); curveBadges += ' · [Weather: ' + wKeys + ']'; }
    head.appendChild(el('div', 'tsrc', esc(c ? c.title + ' · ' + c.user : 'clip not on this page') + ' · ' +
      (t.src.start || t.src.end ? secs(t.src.start) + ' to ' + (t.src.end ? secs(t.src.end) : 'end') : 'whole clip') + ' · ' + secs(srcLength(t.src)) +
      (c && /NC/.test(c.lic) ? ' · not for sale' : '') + curveBadges));
    const body = el('div', 'tbody');
    body.append(fieldset('Level', ['vol', 'pan'], t), fieldset('Speed and pitch', ['speed', 'pitch'], t), fieldset('Timbre', ['lowcut', 'highcut', 'q', 'grit', 'verb'], t));
    if (t.mode === 'bed') body.append(fieldset('Timing', ['start', 'dur', 'loopXf'], t), fieldset('Fades', ['fadeIn', 'fadeOut'], t));
    else body.append(fieldset('Timing', ['first', 'every', 'jitter', 'chance', 'maxLen'], t), fieldset('Fades, each call', ['fadeIn', 'fadeOut'], t),
      fieldset('Variation, each call', ['rPitch', 'rVol', 'rPan'], t));
    card.append(head, body); box.appendChild(card);
  });
  drawTimeline();
}
function drawTimeline() {
  if ($('tab-scene').hidden) return;
  const cv = $('timeline'), dpr = window.devicePixelRatio || 1, rows = Math.max(1, scene.tracks.length), rh = 16, h = 26 + rows * rh + 6, w = cv.clientWidth || 600;
  cv.style.height = h + 'px'; cv.width = Math.round(w * dpr); cv.height = Math.round(h * dpr);
  const g = cv.getContext('2d'); g.setTransform(dpr, 0, 0, dpr, 0, 0);
  const L = scene.length, X = scene.seamless ? Math.min(scene.xf, L / 2) : 0, span = L + X, tx = t => 8 + t / span * (w - 16);
  g.font = '11px ' + css('--mono'); g.fillStyle = css('--muted'); g.strokeStyle = css('--line');
  const steps = [1, 2, 5, 10, 15, 30, 60], st = steps.find(s => span / s <= 10) || 60;
  for (let t = 0; t <= span + 1e-6; t += st) { g.beginPath(); g.moveTo(tx(t) + 0.5, 18); g.lineTo(tx(t) + 0.5, h - 4); g.stroke(); g.fillText(fmt(t), tx(t) + 3, 12); }
  if (X > 0) { g.fillStyle = css('--sel'); g.fillRect(tx(L), 18, tx(span) - tx(L), h - 22); g.fillStyle = css('--muted'); g.fillText('crossfades into the start', Math.min(tx(L) + 3, w - 170), h - 6 > 30 ? 30 : 12); }
  if (!scene.tracks.length) { g.fillStyle = css('--muted'); g.fillText('Tracks appear here, one row each.', 12, 36); return; }
  scene.tracks.forEach((t, i) => {
    const y = 22 + i * rh, color = css('--c' + (i % 6)), dur = srcLength(t.src);
    const eff = calcTrackGain(t);
    const effFactor = t.vol > 0.001 ? Math.min(1, eff / t.vol) : 1;
    g.globalAlpha = isActive(t) ? (0.2 + 0.8 * effFactor) : 0.15; g.fillStyle = color;
    if (t.mode === 'bed') { const e = t.dur > 0 ? Math.min(span, t.start + t.dur) : span; if (t.start < span) g.fillRect(tx(t.start), y + 3, Math.max(2, tx(e) - tx(t.start)), rh - 6); }
    else {
      const len = (t.maxLen > 0 ? Math.min(t.maxLen, dur) : dur) / t.speed;
      for (const ev of planFor(t, span)) { g.globalAlpha = (isActive(t) ? 0.35 + 0.65 * ev.vol : 0.25); g.fillRect(tx(ev.at), y + 3, Math.max(2, tx(ev.at + len / Math.pow(2, ev.det / 1200)) - tx(ev.at)), rh - 6); }
    }
  });
  g.globalAlpha = 1;
  if (live) { const p = live.c.currentTime - live.t0; if (p >= 0 && p <= span) { g.strokeStyle = css('--fg'); g.lineWidth = 2; g.beginPath(); g.moveTo(tx(p), 16); g.lineTo(tx(p), h - 2); g.stroke(); g.lineWidth = 1; } }
}
let raf = 0;
function kick() { if (!raf) raf = requestAnimationFrame(frame); }
function frame() {
  raf = 0;
  if (ed.play) drawWave();
  if (live) { const p = Math.max(0, live.c.currentTime - live.t0); $('sc-clock').textContent = fmt(p) + (p > scene.length ? ' (past the loop length)' : ''); drawTimeline(); }
  if (ed.play || live) kick();
}
$('sc-clear').onclick = () => {
  const b = $('sc-clear');
  if (b.dataset.armed !== '1') { b.dataset.armed = '1'; b.textContent = 'Clear all tracks?'; setTimeout(() => { b.dataset.armed = ''; b.textContent = 'Clear'; }, 3000); return; }
  b.dataset.armed = ''; b.textContent = 'Clear';
  stopScene(); scene = cleanScene({}); sceneDoc = null; syncSceneFields(); renderTracks(); changed();
};
$('stopall').onclick = () => { players.forEach(p => { if (p.a) { p.a.pause(); p.a.currentTime = 0; } }); edStop(); stopScene(); const a = $('sc-audio'); if (a) a.pause(); };
window.addEventListener('resize', () => { drawWave(); drawTimeline(); });
window.matchMedia('(prefers-color-scheme: dark)').addEventListener('change', () => { drawWave(); drawTimeline(); });

/* this device: the scene in progress and cuts that are not shared */
/* ---------- Cues: named SFX with variants (KCUE, core/audio/22-core-audio-cues.js) ---------- */
let sharedCues = [], localCues = [], cue = null, cueDoc = null, cueSeed = Math.floor(Math.random() * 999999);
const cueStates = new Map();
function cueMsg(t) { $('cue-msg').textContent = t || ''; }
const clipsById = () => CLIPS;
function newCue() { return KCUE.clean({ id: '', category: 'sfx.combat', variants: [] }); }
function fillCueForm() {
  const cs = $('cue-cat'); cs.textContent = '';
  DATA.categories.filter(c => c.kind === 'sfx' || c.kind === 'amb').forEach(c => { const o = el('option', '', esc(c.name)); o.value = c.id; cs.appendChild(o); });
  KCUE.BUSES.forEach(b => { const o = el('option', '', b); o.value = b; $('cue-bus').appendChild(o); });
  const dl = $('cue-clips');
  DATA.clips.slice().sort((a, b) => a.title.toLowerCase() < b.title.toLowerCase() ? -1 : 1).forEach(c => { const o = el('option'); o.value = c.title + ' [' + c.id + ']'; dl.appendChild(o); });
  $('cue-seed').value = cueSeed;
  $('cue-seed').onchange = () => { cueSeed = Math.max(0, Math.round(+$('cue-seed').value || 0)); cueStates.clear(); };
  $('cue-dist').oninput = () => { $('cue-dist-v').textContent = $('cue-dist').value + ' m'; };
  const F = [['cue-id', v => { cue.id = String(v).toLowerCase().trim(); }], ['cue-cat', v => { cue.category = v; }], ['cue-bus', v => { cue.bus = v; }],
    ['cue-p0', v => { cue.pitch[0] = +v; }], ['cue-p1', v => { cue.pitch[1] = +v; }], ['cue-g0', v => { cue.gainDb[0] = +v; }], ['cue-g1', v => { cue.gainDb[1] = +v; }],
    ['cue-norep', v => { cue.noRepeat = +v; }], ['cue-cool', v => { cue.cooldown = +v; }], ['cue-voices', v => { cue.maxVoices = +v; }],
    ['cue-dmin', v => { cue.distance.min = +v; }], ['cue-dmax', v => { cue.distance.max = +v; }], ['cue-notes', v => { cue.notes = v; }]];
  F.forEach(([id, set]) => { $(id).onchange = () => { set($(id).value); cue = KCUE.clean(cue); syncCueForm(); cueStates.delete(cue.id); changed(); }; });
  $('cue-new').onclick = () => { cue = newCue(); cueDoc = null; syncCueForm(); renderCueVars(); cueMsg('A new cue: give it a dotted name, then add variants.'); $('cue-id').focus(); };
  $('cue-add-btn').onclick = () => {
    const v = $('cue-add').value, m = v.match(/\[([^\]]+)\]$/), id = m ? m[1] : (DATA.clips.find(c => c.title === v) || {}).id;
    if (!id || !CLIPS[id]) { cueMsg('Pick a clip from the list as you type.'); return; }
    cueAddVariant({ clip: id, start: 0, end: 0, name: CLIPS[id].title }); $('cue-add').value = '';
  };
  $('cue-fire').onclick = () => fireCue();
  $('cue-fire10').onclick = () => { for (let i = 0; i < 10; i++) setTimeout(fireCue, i * 450); };
  $('cue-save').onclick = saveCue;
  $('cue-del').onclick = deleteCue;
  $('cue-comment').onclick = () => openComments($('tab-cues'));
}
function syncCueForm() {
  const c = cue;
  $('cue-id').value = c.id; $('cue-cat').value = c.category; $('cue-bus').value = c.bus;
  $('cue-p0').value = c.pitch[0]; $('cue-p1').value = c.pitch[1]; $('cue-g0').value = c.gainDb[0]; $('cue-g1').value = c.gainDb[1];
  $('cue-norep').value = c.noRepeat; $('cue-cool').value = c.cooldown; $('cue-voices').value = c.maxVoices;
  $('cue-dmin').value = c.distance.min; $('cue-dmax').value = c.distance.max; $('cue-notes').value = c.notes;
  $('cue-dist').max = Math.max(10, Math.ceil(c.distance.max * 1.2));
}
function cueAddVariant(v) {
  if (!cue) cue = newCue();
  cue.variants.push({ clip: v.clip, start: v.start || 0, end: v.end || 0, weight: 1, fx: v.fx || {}, name: v.name || '' });
  cue = KCUE.clean(cue); syncCueForm(); renderCueVars(); changed();
  cueMsg('Added "' + (v.name || CLIPS[v.clip].title) + '" as variant ' + cue.variants.length + (cue.id ? ' of ' + cue.id : '') + '.');
}
function renderCueVars() {
  const box = $('cue-vars'); box.textContent = '';
  if (!cue.variants.length) { box.appendChild(el('p', 'empty', 'No variants yet. Use "+ Cue" on clips in the Library, "Add to cue" in Cut, or the box above.')); return; }
  cue.variants.forEach((v, i) => {
    const c = CLIPS[v.clip], row = el('div', 'layer');
    const fxs = Object.keys(v.fx).filter(k => k !== 'reverse').map(k => k + ' ' + (+v.fx[k]).toFixed(2)).join(', ') + (v.fx.reverse ? ', reversed' : '');
    row.appendChild(el('div', 'lname', (i + 1) + '. ' + esc(v.name || (c ? c.title : v.clip)) + '<small>' + (!c ? 'not on this page &middot; ' : v.name && v.name !== c.title ? esc(c.title) + ' &middot; ' : '') +
      (v.end ? secs(v.start) + ' to ' + secs(v.end) : 'whole clip') + (fxs ? ' &middot; ' + esc(fxs) : '') + '</small>'));
    const ctl = el('div', 'lctl');
    const w = el('input'); w.type = 'range'; w.min = 0.1; w.max = 10; w.step = 0.1; w.value = v.weight; w.id = 'cv' + i + '-w';
    const wl = el('label', 'field', 'Weight ' + v.weight.toFixed(1)); wl.appendChild(w);
    w.oninput = () => { v.weight = +w.value; wl.firstChild.textContent = 'Weight ' + v.weight.toFixed(1); changed(); };
    const play = el('button', 'btn mini', 'Play'); play.type = 'button'; play.onclick = () => playVariant(i);
    const rm = el('button', 'btn mini', 'Remove'); rm.type = 'button'; rm.onclick = () => { cue.variants.splice(i, 1); cueStates.delete(cue.id); renderCueVars(); changed(); };
    ctl.append(wl, play, rm); row.appendChild(ctl); box.appendChild(row);
  });
}
/* One play: the variant's own sound settings, then the cue's random pitch (as a speed change, like a real recording
   played faster or slower) and volume, the distance falloff, and a pan when scattering. */
async function playPick(f, label) {
  const c = audioCtx(), base = CLIPS[f.clip];
  if (!base) { cueMsg('Clip ' + f.clip + ' is not on this page.'); return false; }
  let buf;
  try { buf = await trackBuffer({ clip: f.clip, start: f.start, end: f.end }, { rev: !!f.fx.reverse }); } catch (e) { cueMsg(e.message); return false; }
  const t = Object.assign(newTrack({}, 'events'), { __ed: true }, f.fx, { vol: 1, pitch: 0 });
  const dist = +$('cue-dist').value, scatter = $('cue-scatter').checked;
  if (scatter) t.pan = clamp((t.pan || 0) + (Math.random() * 2 - 1) * 0.9, -1, 1);
  const out = c.createGain(); out.connect(c.destination);
  const verb = c.createConvolver(); verb.buffer = impulse(c, 1.5, 3); verb.connect(out);
  const ch = makeChain(c, out, verb, false, t); setChain(ch, t, c, false);
  const s = c.createBufferSource(), g = c.createGain();
  s.buffer = buf; s.playbackRate.value = (t.speed || 1) * st2r(f.pitch);
  const fall = KCUE.falloff(cue, dist);
  g.gain.value = f.gain * fall;
  if (dist > cue.distance.min) { const muffle = c.createBiquadFilter(); muffle.type = 'lowpass'; muffle.frequency.value = Math.max(800, 20000 * fall); s.connect(muffle).connect(g); } else s.connect(g);
  g.connect(ch.input);
  s.start();
  s.onended = () => { setTimeout(() => out.disconnect(), 2000); if (label) label(); };
  return true;
}
async function fireCue() {
  if (!cue || !cue.variants.length) { cueMsg('Add variants first.'); return; }
  const key = cue.id || '_draft';
  if (!cueStates.has(key)) cueStates.set(key, KCUE.state());
  const st = cueStates.get(key), f = KCUE.fire(cue, st, audioCtx().currentTime, cueSeed);
  if (!f) { logCue('refused: ' + (st.voices >= cue.maxVoices ? 'voice cap (' + cue.maxVoices + ')' : 'cooldown')); return; }
  const v = cue.variants[f.variant], n = st.n;
  logCue('#' + n + ' variant ' + (f.variant + 1) + ' (' + (v.name || (CLIPS[v.clip] || {}).title || v.clip) + '), pitch ' + (f.pitch >= 0 ? '+' : '') + f.pitch.toFixed(2) +
    ' st, ' + (20 * Math.log10(f.gain)).toFixed(1) + ' dB' + (+$('cue-dist').value ? ', ' + $('cue-dist').value + ' m away' : ''));
  const ok = await playPick(f, () => KCUE.done(st));
  if (!ok) KCUE.done(st);
}
async function playVariant(i) {
  const v = cue.variants[i];
  await playPick({ variant: i, clip: v.clip, start: v.start, end: v.end, fx: v.fx, pitch: v.fx.pitch || 0, gain: v.fx.vol != null ? v.fx.vol : 1 });
}
function logCue(t) { const ol = $('cue-log'), li = el('li', '', esc(t)); ol.prepend(li); while (ol.children.length > 30) ol.lastChild.remove(); }
function renderCueList() {
  const ul = $('cue-list'); ul.textContent = '';
  const all = [...localCues.map(c => ({ c, local: true, id: c.id })), ...sharedCues.map(x => ({ c: x.c, id: x.id, by: x.by }))];
  if (!all.length) { ul.appendChild(el('li', '', '<span>No cues yet. Press New cue.</span>')); return; }
  all.sort((a, b) => a.c.id < b.c.id ? -1 : 1).forEach(x => {
    const li = el('li'), b = el('button', 'btn mini', 'Open'); b.type = 'button';
    li.appendChild(el('strong', '', esc(x.c.id || '(unnamed)')));
    li.appendChild(el('span', '', x.c.variants.length + ' variants' + (x.local ? ' &middot; this device' : '')));
    b.onclick = () => { cue = KCUE.clean(JSON.parse(JSON.stringify(x.c))); cueDoc = x.local ? null : x.id; syncCueForm(); renderCueVars(); showTab('cues'); cueMsg('Opened ' + cue.id + '.'); };
    li.appendChild(b); ul.appendChild(li);
  });
}
async function saveCue() {
  cue = KCUE.clean(cue);
  const p = KCUE.validate(cue, clipsById());
  if (p.length) { cueMsg('Not saved: ' + p.join('; ') + '.'); return; }
  if (dbApi) {
    try { await dbApi.collection('cues').doc(cue.id).set({ ...JSON.parse(JSON.stringify(cue)), by: me, at: Date.now() }); cueDoc = cue.id;
      localCues = localCues.filter(c => c.id !== cue.id); persistLocal(); cueMsg('Saved ' + cue.id + ' for everyone on this page.'); return; }
    catch (e) { /* keep it here */ }
  }
  localCues = localCues.filter(c => c.id !== cue.id); localCues.push(JSON.parse(JSON.stringify(cue))); persistLocal(); renderCueList();
  cueMsg('Saved ' + cue.id + ' in this browser' + (dbApi ? ' (only editors of the page can share cues).' : '.'));
}
async function deleteCue() {
  const b = $('cue-del');
  if (b.dataset.armed !== '1') { b.dataset.armed = '1'; b.textContent = 'Delete ' + (cue.id || 'this cue') + '?'; setTimeout(() => { b.dataset.armed = ''; b.textContent = 'Delete'; }, 3000); return; }
  b.dataset.armed = ''; b.textContent = 'Delete';
  localCues = localCues.filter(c => c.id !== cue.id); persistLocal();
  if (cueDoc && dbApi) { try { await dbApi.collection('cues').doc(cueDoc).delete(); } catch (e) { cueMsg('Could not delete the shared cue (' + ((e && e.code) || 'error') + ').'); } }
  cue = newCue(); cueDoc = null; syncCueForm(); renderCueVars(); renderCueList();
}
$('cut-cue').onclick = () => {
  if (!ed.buf || !ed.sel) return;
  const k = cutFromEditor();
  cueAddVariant({ clip: k.clip, start: k.start, end: k.end, fx: k.fx, name: k.name });
  edMsg('Added to cue ' + (cue.id || '(unnamed)') + ' as variant ' + cue.variants.length + '. Open the Cues tab to fire it.');
};

/* Never rename this key or the db collections (scenes, cuts): saved work would vanish from the page. README, "Saved work survives updates". */
const LS = 'hyperjungle-sound-board-v2';
let saveTimer = null;
function persistLocal() { try { localStorage.setItem(LS, JSON.stringify({ scene, cuts: localCuts, edfx: edT ? fxOf(edT) : null, cues: localCues, cueDraft: cue })); } catch (e) {} }
function changed(quiet) { updateStatus(); clearTimeout(saveTimer); saveTimer = setTimeout(persistLocal, 600); }
function restoreLocal() {
  try {
    const v = JSON.parse(localStorage.getItem(LS) || 'null'); if (!v) return;
    if (v.scene) scene = cleanScene(v.scene);
    if (v.edfx) resetEdT(v.edfx);
    if (Array.isArray(v.cues)) localCues = v.cues.slice(0, 200).map(KCUE.clean);
    if (v.cueDraft) cue = KCUE.clean(v.cueDraft);
if (Array.isArray(v.cuts) && v.cuts.length > 0) {
      localCuts = v.cuts.slice(0, 200).map(c => ({ id: String(c.id || 'local-' + uid()), name: String(c.name || 'Cut').slice(0, 60), clip: clipId(c.clip),
        start: clamp(+c.start || 0, 0, 7200), end: clamp(+c.end || 0, 0, 7200), xf: clamp(+c.xf || 0, 0, 5), fx: c.fx ? cleanFx(c.fx) : null, at: +c.at || 0,
        category: c.category || (c.name && c.name.toLowerCase().includes('ancient') ? "Ancient's Valley" : 'Custom Cuts'),
        layers: Array.isArray(c.layers) ? c.layers : [],
        chain: Array.isArray(c.chain) ? c.chain.slice(0, 20).map(item => ({ id: String(item.id), vol: +item.vol || 1, name: String(item.name || '') })) : null,
        chainXf: c.chainXf != null ? +c.chainXf : 0.5 }));
      // Ensure default Ancient's Valley cuts are merged if missing
      DEFAULT_AV_CUTS.forEach(defCut => {
        if (!localCuts.some(c => c.id === defCut.id || c.name === defCut.name)) {
          localCuts.push(defCut);
        }
      });
    } else {
      localCuts = [...DEFAULT_AV_CUTS];
    }
  } catch (e) {}
}

/* ---------- start ---------- */
buildLibrary(); fillClipSelect(); resetEdT(null); cue = newCue(); restoreLocal(); fillCueForm(); syncCueForm(); renderCueVars(); renderCueList(); syncSceneFields(); renderTracks(); renderCuts(); syncSel(); updateStatus();
function updateSoundscapeSim() {
  const blendEl = $('sc-biome-blend');
  if (!blendEl) return;
  const blend = +blendEl.value;
  const hour = +($('sc-hour') ? $('sc-hour').value : 12);
  const rain = +($('sc-rain') ? $('sc-rain').value : 0);
  const wind = +($('sc-wind') ? $('sc-wind').value : 0.5);

  const jPct = Math.round((1 - blend) * 100);
  const sPct = Math.round(blend * 100);
  if ($('sc-blend-val')) {
    if (blend <= 0.02) $('sc-blend-val').textContent = '100% Hyperjungle';
    else if (blend >= 0.98) $('sc-blend-val').textContent = '100% Savannah';
    else $('sc-blend-val').textContent = jPct + '% Jungle / ' + sPct + '% Savannah';
  }
  if ($('sc-blend-sub')) {
    if (blend < 0.2) $('sc-blend-sub').textContent = 'Dense rainforest canopy, insects & damp earth';
    else if (blend > 0.8) $('sc-blend-sub').textContent = 'Arid plains, whistling wind & dry grass';
    else $('sc-blend-sub').textContent = 'Ecotone transition zone (Hyperjungle & Savannah blended)';
  }

  if ($('sc-hour-val')) {
    const hh = Math.floor(hour), mm = Math.round((hour - hh) * 60);
    const timestr = String(hh).padStart(2, '0') + ':' + String(mm).padStart(2, '0');
    let label = 'Day';
    if (hour >= 4.5 && hour < 7.5) label = 'Dawn Chorus';
    else if (hour >= 11 && hour < 14) label = 'Midday Sun';
    else if (hour >= 18 && hour < 21) label = 'Dusk Transition';
    else if (hour >= 21 || hour < 4.5) label = 'Night Ambience';
    $('sc-hour-val').textContent = timestr + ' (' + label + ')';
  }

  if ($('sc-rain-val')) {
    const rPct = Math.round(rain * 100);
    let rLbl = 'Dry';
    if (rain > 0.7) rLbl = 'Monsoon / Downpour';
    else if (rain > 0.3) rLbl = 'Steady Rain';
    else if (rain > 0.05) rLbl = 'Light Drizzle';
    $('sc-rain-val').textContent = rPct + '% (' + rLbl + ')';
  }

  if ($('sc-wind-val')) {
    let wLbl = 'Gentle Breeze';
    if (wind > 2.2) wLbl = 'Storm Gale';
    else if (wind > 1.2) wLbl = 'Stiff Wind';
    else if (wind < 0.2) wLbl = 'Dead Calm';
    $('sc-wind-val').textContent = wind.toFixed(1) + ' (' + wLbl + ')';
  }

  applyLive();
  drawTimeline();
}

function loadA4DemoScene() {
  stopScene();
  scene = cleanScene({
    name: 'Step A4: Hyperjungle ⟷ Savannah Crossfade',
    length: 60,
    seamless: true,
    xf: 3,
    fadeIn: 2,
    fadeOut: 2,
    master: 0.9,
    seed: 1337,
    tracks: [
      {
        id: 'hj-bed',
        src: { clip: 'pixabay-rainforest-33441', name: 'Rainforest Canopy Ambience Bed', start: 0, end: 0 },
        mode: 'bed',
        biome: 'hyperjungle',
        vol: 0.85,
        loopXf: 2,
        hourCurve: [[5, 0.6], [12, 1.0], [18, 0.7], [22, 0.2]],
        weatherCurve: { rain: [[0, 0.3], [1, 1.0]] }
      },
      {
        id: 'hj-calls',
        src: { clip: 'fs-423711', name: 'Tropical Birds & Coqui Wildlife Calls', start: 0, end: 0 },
        mode: 'events',
        biome: 'hyperjungle',
        vol: 0.75,
        every: 7,
        jitter: 3,
        chance: 90,
        rPitch: 2,
        rVol: 0.2,
        hourCurve: [[5, 1.0], [12, 0.85], [17, 1.0], [21, 0.1]],
        weatherCurve: { rain: [[0, 1.0], [0.8, 0.1]] }
      },
      {
        id: 'sav-bed',
        src: { clip: 'fs-202876', name: 'African Savannah Gale Wind Bed', start: 0, end: 0 },
        mode: 'bed',
        biome: 'savannah',
        vol: 0.8,
        loopXf: 2,
        hourCurve: [[6, 0.7], [13, 1.0], [19, 0.8], [23, 0.3]],
        weatherCurve: { wind: [[0, 0.5], [3, 1.0]] }
      },
      {
        id: 'sav-calls',
        src: { clip: 'kenney-jingles-pizzi-01', name: 'Savannah Shrub Crickets & Stalkers', start: 0, end: 0 },
        mode: 'events',
        biome: 'savannah',
        vol: 0.7,
        every: 9,
        jitter: 4,
        chance: 85,
        rPitch: 3,
        rVol: 0.3,
        hourCurve: [[11, 1.0], [17, 0.8], [22, 0.4]]
      }
    ]
  });
  syncSceneFields();
  renderTracks();
  updateSoundscapeSim();
  changed();
  smsg('Loaded Step A4 Demo Scene: Hyperjungle & Savannah crossfade ready. Press "Play scene" and drag the blend slider!');
}

if ($('sc-biome-blend')) $('sc-biome-blend').oninput = updateSoundscapeSim;
if ($('sc-hour')) $('sc-hour').oninput = updateSoundscapeSim;
if ($('sc-rain')) $('sc-rain').oninput = updateSoundscapeSim;
if ($('sc-wind')) $('sc-wind').oninput = updateSoundscapeSim;
if ($('sc-blend-jungle')) $('sc-blend-jungle').onclick = () => { $('sc-biome-blend').value = 0.0; updateSoundscapeSim(); };
if ($('sc-blend-mid')) $('sc-blend-mid').onclick = () => { $('sc-biome-blend').value = 0.5; updateSoundscapeSim(); };
if ($('sc-blend-savannah')) $('sc-blend-savannah').onclick = () => { $('sc-biome-blend').value = 1.0; updateSoundscapeSim(); };

/* ---------- multi-area & biome blender logic ---------- */
const knownAreaColors = {
  'ancients-valley': '#f59e0b',
  'hyperjungle': '#10b981',
  'savannah': '#eab308',
  'nwlowlands': '#38bdf8',
  'swlowlands': '#34d399',
  'nhighlands': '#818cf8',
  'shighlands': '#a78bfa',
  'ehighlands': '#fb923c',
  'swhighlands': '#8b5cf6',
  'badlands': '#d97706',
  'sebasin': '#f59e0b',
  'outland': '#84cc16',
  'riftrim': '#f43f5e',
  'riftfloor': '#e11d48',
  'riftvalleys': '#be123c',
  'godthrone': '#dc2626',
  'airlessrim': '#94a3b8',
  'nwouterwall': '#60a5fa',
  'farside': '#2dd4bf',
  'wouterwall': '#ef4444',
  'korona': '#c084fc',
  'eastabyss': '#6366f1',
  'arcology': '#38bdf8',
  'underground': '#78716c',
  'floodlands': '#0284c7',
  'volcano': '#b91c1c',
  'caustic-catch': '#14b8a6',
  'the-cut': '#f97316',
  'ring-sea': '#06b6d4',
  'ruins': '#ec4899',
  'canyon': '#059669',
  'lake': '#0284c7',
  'all': '#64748b'
};

function getActiveSceneAreas() {
  const areas = new Set();
  (scene.tracks || []).forEach(t => {
    const b = (t.biome || '').toLowerCase().trim();
    if (b && b !== 'all' && b !== 'both') areas.add(b);
  });
  if (!areas.size) {
    areas.add('hyperjungle');
    areas.add('savannah');
  }
  return Array.from(areas);
}

function updateAreaBlendSliders() {
  const box = $('sc-area-sliders-box');
  if (!box) return;
  const active = getActiveSceneAreas();
  // Preserve existing slider values if already present
  const currentValues = {};
  box.querySelectorAll('input[type=range]').forEach(inp => {
    currentValues[inp.dataset.area] = inp.value;
  });

  box.textContent = '';
  active.forEach(area => {
    const col = knownAreaColors[area] || 'var(--lit)';
    const val = currentValues[area] != null ? currentValues[area] : (area === 'ancients-valley' || area === 'hyperjungle' ? '1.0' : '0.5');

    const card = el('div', '', '');
    card.style.background = 'rgba(255,255,255,0.03)';
    card.style.border = '1px solid var(--line)';
    card.style.borderRadius = '6px';
    card.style.padding = '8px 10px';
    card.style.display = 'grid';
    card.style.gap = '4px';

    const top = el('div', '', '');
    top.style.display = 'flex';
    top.style.justifyContent = 'space-between';
    top.style.alignItems = 'center';

    const lbl = el('strong', '', '<span style="display:inline-block; width:8px; height:8px; border-radius:50%; background:' + col + '; margin-right:6px;"></span>' + esc(area));
    lbl.style.fontSize = '12px';
    lbl.style.fontFamily = 'var(--mono)';

    const read = el('span', '', Math.round(+val * 100) + '%');
    read.id = 'sc-area-readout-' + area;
    read.style.font = '600 12px var(--mono)';
    read.style.color = col;

    top.append(lbl, read);

    const row = el('div', '', '');
    row.style.display = 'flex';
    row.style.alignItems = 'center';
    row.style.gap = '6px';

    const rng = el('input');
    rng.type = 'range';
    rng.id = 'sc-area-weight-' + area;
    rng.dataset.area = area;
    rng.min = '0';
    rng.max = '1';
    rng.step = '0.05';
    rng.value = val;
    rng.style.flex = '1';
    rng.oninput = () => {
      read.textContent = Math.round(+rng.value * 100) + '%';
      updateSoundscapeSim();
    };

    const b100 = el('button', 'btn mini', '100%');
    b100.type = 'button';
    b100.onclick = () => { rng.value = 1.0; read.textContent = '100%'; updateSoundscapeSim(); };

    const b0 = el('button', 'btn mini', '0%');
    b0.type = 'button';
    b0.onclick = () => { rng.value = 0.0; read.textContent = '0%'; updateSoundscapeSim(); };

    row.append(rng, b100, b0);
    card.append(top, row);
    box.appendChild(card);
  });
}

function loadAncientsValleyDemoScene() {
  stopScene();
  scene = cleanScene({
    name: "Ancient's Valley Basin & Ruins Overlay",
    length: 75,
    seamless: true,
    xf: 3.5,
    fadeIn: 2.5,
    fadeOut: 2.5,
    master: 0.92,
    seed: 42007,
    tracks: [
      {
        id: 'av-relic-hum',
        src: { clip: 'adobe-drone-production-element-imaging-alien-bed-01', name: 'Ancient Relic Harmonic Resonance Bed', start: 0, end: 0 },
        mode: 'bed',
        biome: 'ancients-valley',
        vol: 0.75,
        loopXf: 2
      },
      {
        id: 'av-lake-wash',
        src: { clip: 'adobe-ambience-ocean-shore-01', name: '17m Terminal Lake Wash & Surf', start: 0, end: 0 },
        mode: 'bed',
        biome: 'ancients-valley',
        vol: 0.65,
        loopXf: 2
      },
      {
        id: 'av-canyon-wind',
        src: { clip: 'adobe-ambience-nature-field-windy-02', name: 'Outer Wall Slump Canyon Wind', start: 0, end: 0 },
        mode: 'bed',
        biome: 'ancients-valley',
        vol: 0.70,
        loopXf: 2,
        weatherCurve: { wind: [[0, 0.4], [2, 1.0]] }
      },
      {
        id: 'av-highlands-cascade',
        src: { clip: 'mixkit-calm-thunderstorm-jungle-2415', name: 'SW Highlands Rain Wall & Cascade Roar', start: 0, end: 0 },
        mode: 'bed',
        biome: 'swhighlands',
        vol: 0.68,
        loopXf: 2,
        weatherCurve: { rain: [[0, 0.5], [1, 1.0]] }
      },
      {
        id: 'av-reactor-surge',
        src: { clip: 'adobe-drone-production-element-imaging-flange-low-tones-electrical-hum-01', name: 'Flanged Arcology Reactor Harmonic Hum', start: 0, end: 0 },
        mode: 'events',
        biome: 'ancients-valley',
        first: 3,
        every: 14,
        jitter: 4,
        vol: 0.82,
        rPitch: 1.5,
        rVol: 0.2
      },
      {
        id: 'av-pneumatic-vent',
        src: { clip: 'adobe-industry-tool-air-compressor-blow-air-quick-01', name: 'Pneumatic Pressure Relief Valve & Servo Vent', start: 0, end: 0 },
        mode: 'events',
        biome: 'ancients-valley',
        first: 1,
        every: 8,
        jitter: 3,
        vol: 0.75,
        pitch: -3,
        rVol: 0.25
      },
      {
        id: 'av-ancient-horn',
        src: { clip: 'sfxmint-war-horn-02', name: 'Distant Solitary Ancient Horn Echo', start: 0, end: 0 },
        mode: 'events',
        biome: 'ancients-valley',
        first: 18,
        every: 24,
        jitter: 8,
        vol: 0.78,
        verb: 0.35
      },
      {
        id: 'av-mutant-screech',
        src: { clip: 'adobe-horror-beast-screech-01', name: 'Valley Mutant Predator Screech', start: 0, end: 0 },
        mode: 'events',
        biome: 'ancients-valley',
        first: 10,
        every: 20,
        jitter: 6,
        vol: 0.60,
        rPitch: 2.0
      }
    ]
  });

  syncSceneFields();
  updateAreaBlendSliders();
  renderTracks();
  updateSoundscapeSim();
  changed();
  smsg('Loaded Ancient\'s Valley Basin & Ruins Soundscape: Relic resonance, pneumatic vents, lake wash, and highland cascades ready!');
}

if ($('sc-load-a4-demo')) $('sc-load-a4-demo').onclick = loadA4DemoScene;
if ($('sc-load-ancients')) $('sc-load-ancients').onclick = loadAncientsValleyDemoScene;
if ($('sc-preset-ancients')) $('sc-preset-ancients').onclick = () => {
  const av = $('sc-area-weight-ancients-valley'), hl = $('sc-area-weight-swhighlands');
  if (av) { av.value = 1.0; const r = $('sc-area-readout-ancients-valley'); if (r) r.textContent = '100%'; }
  if (hl) { hl.value = 0.0; const r = $('sc-area-readout-swhighlands'); if (r) r.textContent = '0%'; }
  updateSoundscapeSim();
};
if ($('sc-preset-border')) $('sc-preset-border').onclick = () => {
  const av = $('sc-area-weight-ancients-valley'), hl = $('sc-area-weight-swhighlands');
  if (av) { av.value = 0.5; const r = $('sc-area-readout-ancients-valley'); if (r) r.textContent = '50%'; }
  if (hl) { hl.value = 0.5; const r = $('sc-area-readout-swhighlands'); if (r) r.textContent = '50%'; }
  updateSoundscapeSim();
};
if ($('sc-add-area-btn')) $('sc-add-area-btn').onclick = () => {
  const inp = $('sc-add-area-input');
  if (!inp || !inp.value.trim()) return;
  const tag = inp.value.trim().toLowerCase().replace(/[^a-z0-9_-]/g, '-');
  inp.value = '';
  // Append as a dummy or add to first track if not present
  if (scene.tracks.length > 0 && !scene.tracks.some(t => t.biome === tag)) {
    scene.tracks[0].biome = tag;
  }
  updateAreaBlendSliders();
  renderTracks();
  updateSoundscapeSim();
};
updateAreaBlendSliders();



/* ---------- step A5: music director & simulator ---------- */
let msState = null;
let msTimeline = [];
let msLiveAudioNodes = [];
let msAuditioning = false;

function initMusicState() {
  if (!window.KMUSIC) return;
  const seed = +$('ms-seed').value || 424242;
  msState = KMUSIC.createState(seed, { minSilence: 180, maxSilence: 600 });
  msTimeline = [];
  const logEl = $('ms-log');
  if (logEl) logEl.innerHTML = '<li>[00:00:00] Director initialized with seed ' + seed + '. Waiting for simulation step.</li>';
  updateMusicUI([]);
}

function updateMusicUI(commands) {
  if (!msState) return;
  const s = msState;
  const badge = $('ms-badge');
  const title = $('ms-title');
  const stemsList = $('ms-stems-list');
  const duckVal = $('ms-duck-val');
  const duckFill = $('ms-duck-fill');
  const clockEl = $('ms-clock');

  // Clock
  const hrs = Math.floor(s.time / 3600);
  const mins = Math.floor((s.time % 3600) / 60);
  const secs = Math.floor(s.time % 60);
  const gameHour = +$('ms-hour').value;
  clockEl.textContent = 'Sim Time: ' + String(hrs).padStart(2,'0') + ':' + String(mins).padStart(2,'0') + ':' + String(secs).padStart(2,'0') + ' (Hour ' + gameHour.toFixed(1) + ')';

  // Duck meter
  const pct = Math.round(s.busDuck * 100);
  const db = (20 * Math.log10(Math.max(0.01, s.busDuck))).toFixed(1);
  duckVal.textContent = pct + '% (' + (db >= 0 ? '0 dB' : db + ' dB') + ')';
  duckFill.style.width = pct + '%';
  duckFill.style.background = s.busDuck < 0.6 ? '#ef4444' : s.busDuck < 0.9 ? '#5eb4ef' : 'var(--accent)';

  // Badge & Title & Stems
  stemsList.textContent = '';
  if (s.combat.active) {
    if (s.combat.holdTimer > 0) {
      badge.className = 'music-badge hold';
      badge.textContent = 'COMBAT HOLD';
      title.textContent = 'Combat Tail (' + s.combat.holdTimer.toFixed(1) + 's hold remaining)';
    } else {
      badge.className = 'music-badge combat';
      badge.textContent = 'COMBAT ' + (s.combat.intensity === 2 ? 'BATTLE' : 'SKIRMISH');
      title.textContent = s.combat.currentBeatId + ' (Intensity ' + s.combat.intensity + ')';
    }
    s.combat.activeStems.forEach(stem => {
      const p = el('span', 'music-stem-pill active', esc(stem));
      stemsList.appendChild(p);
    });
  } else if (s.activeAmbient) {
    badge.className = 'music-badge ambient';
    badge.textContent = 'AMBIENT';
    const rem = Math.max(0, s.activeAmbient.dur - s.activeAmbient.elapsed).toFixed(0);
    title.textContent = s.activeAmbient.pieceId + ' (' + rem + 's left)';
    s.activeAmbient.stems.forEach(stem => {
      const p = el('span', 'music-stem-pill active', esc(stem.role + ': ' + stem.id));
      stemsList.appendChild(p);
    });
  } else {
    badge.className = 'music-badge silence';
    badge.textContent = 'SILENCE';
    const nextIn = Math.max(0, s.silenceTimer).toFixed(0);
    title.textContent = 'Sparse Silence (Next piece in ~' + Math.floor(nextIn / 60) + 'm ' + (nextIn % 60) + 's)';
    stemsList.appendChild(el('span', 'music-stem-pill', 'None (Natural ambience active)'));
  }

  // Append to decision log
  if (commands && commands.length > 0) {
    const logEl = $('ms-log');
    commands.forEach(cmd => {
      const li = el('li');
      const timeStr = '[' + String(hrs).padStart(2,'0') + ':' + String(mins).padStart(2,'0') + ':' + String(secs).padStart(2,'0') + '] ';
      if (cmd.type === 'start_ambient') {
        li.innerHTML = '<span style="color:#5eb4ef;">' + timeStr + 'START AMBIENT: ' + esc(cmd.pieceId) + '</span> (stems: ' + cmd.stems.map(s => s.role).join(', ') + ')';
      } else if (cmd.type === 'stop_ambient') {
        li.innerHTML = '<span style="color:#78a994;">' + timeStr + 'STOP AMBIENT: ' + esc(cmd.pieceId) + '</span>';
      } else if (cmd.type === 'start_combat_beat') {
        li.innerHTML = '<span style="color:#ef4444; font-weight:700;">' + timeStr + 'START COMBAT (Intensity ' + cmd.intensity + '): ' + esc(cmd.beatId) + '</span>';
      } else if (cmd.type === 'update_combat_stems') {
        li.innerHTML = '<span style="color:#f5b041;">' + timeStr + 'COMBAT INTENSITY -> ' + cmd.intensity + '</span> (added: ' + cmd.addStems.map(s => s.role).join(', ') + ')';
      } else if (cmd.type === 'stop_combat_beat') {
        li.innerHTML = '<span style="color:#f5b041;">' + timeStr + 'STOP COMBAT: Tail hit played, combat ended</span>';
      } else if (cmd.type === 'duck_bus') {
        li.innerHTML = '<span style="color:#a78bfa;">' + timeStr + 'DUCK BUS: ' + cmd.bus + ' -> ' + Math.round(cmd.targetGain * 100) + '% (' + cmd.fadeTime + 's fade)</span>';
      } else if (cmd.type === 'set_snapshot') {
        li.innerHTML = '<span style="color:#e2e8f0;">' + timeStr + 'SNAPSHOT -> ' + cmd.snapshot + '</span>';
      }
      if (logEl.firstChild) logEl.insertBefore(li, logEl.firstChild);
      else logEl.appendChild(li);
    });
    while (logEl.children.length > 80) logEl.removeChild(logEl.lastChild);
  }
}

function getMusicInputs() {
  const biome = $('ms-biome') ? $('ms-biome').value : 'hyperjungle';
  const hour = +($('ms-hour') ? $('ms-hour').value : 5.0);
  const rain = +($('ms-rain') ? $('ms-rain').value : 0);
  const wind = +($('ms-wind') ? $('ms-wind').value : 0.3);
  const indoors = $('ms-indoors') ? $('ms-indoors').checked : false;
  const frequency = +($('ms-freq') ? $('ms-freq').value : 1.0);
  const combatIntensity = +$('ms-combat-grp').dataset.intensity || 0;
  const pieces = DATA.music ? DATA.music.pieces : [];
  const combatBeats = DATA.music ? DATA.music.combatBeats : [];

  return {
    biomes: { [biome]: 1.0 },
    hour,
    weather: { rain, wind, fog: 0 },
    indoors,
    combatIntensity,
    region: biome + '.region_' + Math.floor(hour / 4),
    frequency,
    pieces,
    combatBeats
  };
}

function stepMusicDirector(dt) {
  if (!msState || !window.KMUSIC) initMusicState();
  const inputs = getMusicInputs();
  const res = KMUSIC.step(msState, inputs, dt);
  msState = res.state;
  updateMusicUI(res.commands);

  // Advance game hour slider slightly during stepped simulation
  const hEl = $('ms-hour');
  if (hEl) {
    const nextH = (parseFloat(hEl.value) + (dt / 3600)) % 24;
    hEl.value = Math.round(nextH * 100) / 100;
    syncMusicLabels();
  }
}

function syncMusicLabels() {
  if ($('ms-hour-lbl')) $('ms-hour-lbl').textContent = (+($('ms-hour').value)).toFixed(1) + ':00';
  if ($('ms-rain-lbl')) $('ms-rain-lbl').textContent = Math.round(+($('ms-rain').value) * 100) + '%';
  if ($('ms-wind-lbl')) $('ms-wind-lbl').textContent = (+($('ms-wind').value)).toFixed(1);
  if ($('ms-freq-lbl')) $('ms-freq-lbl').textContent = (+($('ms-freq').value)).toFixed(2) + 'x';
}

function drawMusicTimeline(timeline) {
  const cv = $('music-timeline');
  if (!cv) return;
  const dpr = window.devicePixelRatio || 1;
  const w = cv.clientWidth || 800, h = cv.clientHeight || 130;
  if (cv.width !== Math.round(w * dpr) || cv.height !== Math.round(h * dpr)) {
    cv.width = Math.round(w * dpr);
    cv.height = Math.round(h * dpr);
  }
  const ctx = cv.getContext('2d');
  ctx.save();
  ctx.scale(dpr, dpr);
  ctx.clearRect(0, 0, w, h);

  const totalSecs = 24 * 3600;
  const tx = t => (t / totalSecs) * w;

  // 1. Day / Night gradient sky band
  const skyH = 18;
  const grad = ctx.createLinearGradient(0, 0, w, 0);
  grad.addColorStop(0.00, '#0f172a'); // 00:00 Night
  grad.addColorStop(0.20, '#1e1b4b'); // 05:00 Pre-dawn
  grad.addColorStop(0.25, '#d97706'); // 06:00 Dawn
  grad.addColorStop(0.35, '#38bdf8'); // 08:00 Morning
  grad.addColorStop(0.50, '#60a5fa'); // 12:00 Midday
  grad.addColorStop(0.70, '#fb923c'); // 17:00 Sunset
  grad.addColorStop(0.80, '#4c1d95'); // 19:00 Dusk
  grad.addColorStop(1.00, '#0f172a'); // 24:00 Night
  ctx.fillStyle = grad;
  ctx.fillRect(0, 0, w, skyH);

  // Hour tick lines
  ctx.fillStyle = 'rgba(255, 255, 255, 0.4)';
  ctx.font = '10px var(--mono)';
  for (let hr = 0; hr <= 24; hr += 3) {
    const x = tx(hr * 3600);
    ctx.fillRect(x, skyH, 1, h - skyH);
    ctx.fillText(String(hr).padStart(2, '0') + ':00', x + 3, 13);
  }

  // Grid labels
  ctx.fillStyle = 'var(--muted)';
  ctx.fillText('Ambient Pieces', 8, 38);
  ctx.fillText('Combat Beats', 8, 70);
  ctx.fillText('Ambience Duck Curve (100% -> 50%)', 8, 102);

  if (!timeline || !timeline.length) {
    ctx.fillStyle = 'var(--muted)';
    ctx.font = '12px var(--mono)';
    ctx.textAlign = 'center';
    ctx.fillText('Click "Simulate 24-Hour Day" to compute and graph schedule', w / 2, h / 2 + 10);
    ctx.restore();
    return;
  }

  // Draw timeline events
  let activeAmbStart = null;
  let activeCombatStart = null;

  timeline.forEach(step => {
    step.commands.forEach(cmd => {
      if (cmd.type === 'start_ambient') activeAmbStart = step.t;
      if (cmd.type === 'stop_ambient' && activeAmbStart != null) {
        const x0 = tx(activeAmbStart), x1 = tx(step.t);
        ctx.fillStyle = 'rgba(56, 189, 248, 0.75)'; // Cyan
        ctx.fillRect(x0, 26, Math.max(3, x1 - x0), 16);
        ctx.strokeStyle = '#38bdf8';
        ctx.strokeRect(x0, 26, Math.max(3, x1 - x0), 16);
        activeAmbStart = null;
      }
      if (cmd.type === 'start_combat_beat') activeCombatStart = step.t;
      if (cmd.type === 'stop_combat_beat' && activeCombatStart != null) {
        const x0 = tx(activeCombatStart), x1 = tx(step.t);
        ctx.fillStyle = 'rgba(239, 68, 68, 0.85)'; // Crimson
        ctx.fillRect(x0, 56, Math.max(3, x1 - x0), 16);
        ctx.strokeStyle = '#ef4444';
        ctx.strokeRect(x0, 56, Math.max(3, x1 - x0), 16);
        activeCombatStart = null;
      }
    });
  });

  // Draw duck curve
  ctx.beginPath();
  ctx.strokeStyle = '#34d399'; // Emerald
  ctx.lineWidth = 1.5;
  timeline.forEach((step, idx) => {
    const x = tx(step.t);
    // duck 1.0 -> y=90, duck 0.5 -> y=118
    const y = 90 + (1.0 - step.busDuck) * 56;
    if (idx === 0) ctx.moveTo(x, y);
    else ctx.lineTo(x, y);
  });
  ctx.stroke();

  ctx.restore();
}

function runFullDaySim() {
  if (!window.KMUSIC || !DATA.music) return;
  const seed = +$('ms-seed').value || 424242;
  const pieces = DATA.music.pieces.map(KMUSIC.cleanPiece);
  const combatBeats = DATA.music.combatBeats.map(KMUSIC.cleanCombatBeat);
  const freq = +$('ms-freq').value || 1.0;

  const scenario = {
    dt: 5,
    startHour: 5.0,
    startBiomes: { [$('ms-biome').value]: 1.0 },
    frequency: freq,
    events: [
      { t: 7200, region: 'hyperjungle.canopy_lookout' },
      { t: 18000, biomes: { savannah: 1.0 }, region: 'savannah.scrub' },
      { t: 28800, combat: 1 },
      { t: 29100, combat: 2 },
      { t: 29700, combat: 0 },
      { t: 50400, weather: { rain: 0.8, wind: 1.5, fog: 0.2 } },
      { t: 72000, combat: 1 },
      { t: 72300, combat: 0 }
    ]
  };

  const sim = KMUSIC.simulateDay(seed, pieces, combatBeats, scenario);
  msTimeline = sim.timeline;
  msState = sim.finalState;

  $('ms-sim-stats').textContent = sim.stats.totalAmbientPieces + ' ambient pieces, ' +
    sim.stats.totalCombatEngagements + ' combat encounters, avg silence ' +
    sim.stats.avgSilenceSeconds + 's (' + (sim.stats.totalAmbienceDuckedSeconds / 60).toFixed(0) + ' min ducked)';

  drawMusicTimeline(sim.timeline);
  updateMusicUI(sim.timeline.slice(-8).flatMap(t => t.commands));
}

function renderMusicSim() {
  if (!msState) initMusicState();
  syncMusicLabels();
  drawMusicTimeline(msTimeline);
}

// Wire Music Tab Event Listeners
if ($('ms-hour')) $('ms-hour').oninput = () => { syncMusicLabels(); };
if ($('ms-rain')) $('ms-rain').oninput = () => { syncMusicLabels(); };
if ($('ms-wind')) $('ms-wind').oninput = () => { syncMusicLabels(); };
if ($('ms-freq')) $('ms-freq').oninput = () => { syncMusicLabels(); };

if ($('ms-h-dawn')) $('ms-h-dawn').onclick = () => { $('ms-hour').value = 6.0; syncMusicLabels(); };
if ($('ms-h-noon')) $('ms-h-noon').onclick = () => { $('ms-hour').value = 12.0; syncMusicLabels(); };
if ($('ms-h-dusk')) $('ms-h-dusk').onclick = () => { $('ms-hour').value = 19.0; syncMusicLabels(); };
if ($('ms-h-night')) $('ms-h-night').onclick = () => { $('ms-hour').value = 0.0; syncMusicLabels(); };

if ($('ms-c-0')) $('ms-c-0').onclick = () => setCombatIntensity(0);
if ($('ms-c-1')) $('ms-c-1').onclick = () => setCombatIntensity(1);
if ($('ms-c-2')) $('ms-c-2').onclick = () => setCombatIntensity(2);

function setCombatIntensity(val) {
  $('ms-combat-grp').dataset.intensity = val;
  ['ms-c-0', 'ms-c-1', 'ms-c-2'].forEach((id, i) => {
    $(id).setAttribute('aria-pressed', i === val);
  });
  stepMusicDirector(1.0);
}

if ($('ms-step-btn')) $('ms-step-btn').onclick = () => stepMusicDirector(10);
if ($('ms-hour-btn')) $('ms-hour-btn').onclick = () => { for (let i = 0; i < 72; i++) stepMusicDirector(50); };
if ($('ms-sim24-btn')) $('ms-sim24-btn').onclick = runFullDaySim;
if ($('ms-reset-btn')) $('ms-reset-btn').onclick = initMusicState;

if ($('ms-arrive-btn')) $('ms-arrive-btn').onclick = () => {
  if (!msState) initMusicState();
  const rId = 'region_' + Math.floor(Math.random() * 9999);
  const inputs = getMusicInputs();
  inputs.region = rId;
  const res = KMUSIC.step(msState, inputs, 1.0);
  msState = res.state;
  updateMusicUI(res.commands);
};

/* ================================================================= REGIONAL SOUNDTRACK & MUSIC DIRECTOR */

function ensureSoundtrackDefaults(stk) {
  if (!stk) return;
  if (!stk.bpm) stk.bpm = 120;
  if (!stk.meter) stk.meter = 4;
  if (!stk.quantize) stk.quantize = 'bar';
  if (!stk.transitions) {
    stk.transitions = {
      riserClip: 'adobe-production-element-title-transition-swell-01',
      riserLeadTime: 2.0,
      hitClip: 'adobe-production-element-title-transition-stab-dark-long-01',
      tailClip: 'adobe-production-element-title-transition-descend-01',
      vol: 0.90,
      autoOnCombat: true,
      autoOnXfade: true,
      filterSweep: true
    };
  } else {
    if (stk.transitions.vol == null) stk.transitions.vol = 0.90;
    if (stk.transitions.riserLeadTime == null) stk.transitions.riserLeadTime = 2.0;
    if (stk.transitions.autoOnCombat == null) stk.transitions.autoOnCombat = true;
    if (stk.transitions.autoOnXfade == null) stk.transitions.autoOnXfade = true;
    if (stk.transitions.filterSweep == null) stk.transitions.filterSweep = true;
  }
  if (!stk.bed) stk.bed = { major: {}, minors: [] };
  if (!stk.bed.major) stk.bed.major = {};
  if (stk.bed.major.speed == null) stk.bed.major.speed = 1.0;
  if (stk.bed.major.pitch == null) stk.bed.major.pitch = 0;
  if (!stk.bed.minors) stk.bed.minors = [];
  stk.bed.minors.forEach(m => {
    if (m.speed == null) m.speed = 1.0;
    if (m.pitch == null) m.pitch = 0;
  });
  ensureCombatTracks(stk.combat);
}

function ensureCombatTracks(combat) {
  if (!combat) return;
  if (!combat.dangerTracks) combat.dangerTracks = [];
  if (!combat.fullCombatTracks) combat.fullCombatTracks = [];
  if (combat.danger && combat.danger.clip && !combat.dangerTracks.some(t => t.clip === combat.danger.clip)) {
    combat.dangerTracks.push({
      id: uid(),
      clip: combat.danger.clip,
      name: 'Danger Skirmish Lead',
      vol: combat.danger.vol != null ? combat.danger.vol : 0.85,
      fadeIn: 3.0,
      fadeOut: 3.0
    });
  }
  if (combat.fullCombat && combat.fullCombat.clip && !combat.fullCombatTracks.some(t => t.clip === combat.fullCombat.clip)) {
    combat.fullCombatTracks.push({
      id: uid(),
      clip: combat.fullCombat.clip,
      name: 'Full Combat Battle Drums',
      vol: combat.fullCombat.vol != null ? combat.fullCombat.vol : 0.95,
      fadeIn: 2.0,
      fadeOut: 3.0
    });
  }
  if (combat.bedVol == null) combat.bedVol = 0.25;
  if (combat.envVol == null) combat.envVol = 0.35;
  if (combat.layerProgression == null) combat.layerProgression = true;
}


function registerAllCutsToClips() {
  const cuts = typeof localCuts !== 'undefined' ? [...(localCuts || []), ...(sharedCuts || [])] : [];
  cuts.forEach(cut => {
    if (!cut || !cut.id) return;
    const parent = (typeof CLIPS !== 'undefined' && CLIPS[cut.clip]) ? CLIPS[cut.clip] : ((typeof DATA !== 'undefined' && DATA.clips) ? DATA.clips.find(x => x.id === cut.clip) : null);
    const dur = Math.max(0.05, (cut.end || 0) - (cut.start || 0));
    CLIPS[cut.id] = {
      id: cut.id,
      title: cut.name || 'Saved Cut',
      name: cut.name || 'Saved Cut',
      category: (parent && parent.category) ? parent.category : 'cut',
      duration: dur,
      isCut: true,
      user: cut.by || (cut.local ? 'Saved locally' : 'Shared cut'),
      lic: parent ? (parent.lic || parent.license || 'CC') : 'Custom',
      license: parent ? (parent.lic || parent.license || 'CC') : 'Custom',
      origFile: parent ? parent.origFile : '',
      file: parent ? parent.file : '',
      cut: cut,
      loopStart: cut.loopStart || 0,
      loopEnd: cut.loopEnd || 0,
      fx: (cut && cut.fx) ? cut.fx : {}
    };
  });
}

function getClipOrCutMeta(id) {
  if (!id) return null;
  registerAllCutsToClips();
  if (typeof CLIPS !== 'undefined' && CLIPS[id]) return CLIPS[id];
  const catalogMatch = (typeof DATA !== 'undefined' && DATA.clips) ? DATA.clips.find(x => x.id === id) : null;
  if (catalogMatch) return catalogMatch;
  const cuts = typeof localCuts !== 'undefined' ? [...(localCuts || []), ...(sharedCuts || [])] : [];
  const cut = cuts.find(x => x.id === id);
  if (cut) {
    const parent = (typeof CLIPS !== 'undefined' && CLIPS[cut.clip]) ? CLIPS[cut.clip] : ((typeof DATA !== 'undefined' && DATA.clips) ? DATA.clips.find(x => x.id === cut.clip) : null);
    const dur = Math.max(0.05, (cut.end || 0) - (cut.start || 0));
    const meta = {
      id: cut.id,
      title: cut.name || 'Saved Cut',
      name: cut.name || 'Saved Cut',
      category: (parent && parent.category) ? parent.category : 'cut',
      duration: dur,
      isCut: true,
      user: cut.by || (cut.local ? 'Saved locally' : 'Shared cut'),
      lic: parent ? (parent.lic || parent.license || 'CC') : 'Custom',
      license: parent ? (parent.lic || parent.license || 'CC') : 'Custom',
      origFile: parent ? parent.origFile : '',
      file: parent ? parent.file : '',
      cut: cut,
      fx: (cut && cut.fx) ? cut.fx : {}
    };
    if (typeof CLIPS !== 'undefined') CLIPS[cut.id] = meta;
    return meta;
  }
  return null;
}

function getTrackEffectiveFx(item) {
  if (!item || !item.clip) return { speed: 1.0, pitch: 0, pitchVar: 0, pan: 0, panVar: 0, isRev: false, lowcut: 20, highcut: 20000, grit: 0, verb: 0.15 };
  const meta = getClipOrCutMeta(item.clip);
  const cut = meta ? (meta.cut || (meta.isCut ? meta : null)) : null;
  const cutFx = (cut && cut.fx) ? cut.fx : ((meta && meta.fx) ? meta.fx : {});

  // If item has an explicit user-adjusted pitch or non-zero pitch, use it;
  // otherwise inherit from cutFx (saved in the Cut tool)
  const pitch = (item.pitch != null && (item.__userPitch || item.pitch !== 0 || !cutFx.pitch))
    ? +item.pitch
    : (cutFx.pitch != null ? +cutFx.pitch : (item.pitch != null ? +item.pitch : 0));

  const speed = (item.speed != null && (item.__userSpeed || item.speed !== 1.0 || !cutFx.speed))
    ? +item.speed
    : (cutFx.speed != null ? +cutFx.speed : (item.speed != null ? +item.speed : 1.0));

  return {
    speed: speed,
    pitch: pitch,
    pitchVar: item.pitchVar != null ? +item.pitchVar : (cutFx.pitchVar != null ? +cutFx.pitchVar : 0),
    pan: item.pan != null ? +item.pan : (cutFx.pan != null ? +cutFx.pan : 0),
    panVar: item.panVar != null ? +item.panVar : (cutFx.panVar != null ? +cutFx.panVar : 0),
    isRev: item.reverse != null ? !!item.reverse : (cutFx.reverse != null ? !!cutFx.reverse : false),
    lowcut: item.lowcut != null ? +item.lowcut : (cutFx.lowcut != null ? +cutFx.lowcut : 20),
    highcut: item.highcut != null ? +item.highcut : (cutFx.highcut != null ? +cutFx.highcut : 20000),
    grit: item.grit != null ? +item.grit : (cutFx.grit != null ? +cutFx.grit : 0),
    verb: item.verb != null ? +item.verb : (cutFx.verb != null ? +cutFx.verb : 0.15),
  };
}

function fmtPan(v) {
  const n = +v || 0;
  if (Math.abs(n) < 0.03) return 'Center';
  if (n < 0) return Math.round(-n * 100) + '% L';
  return Math.round(n * 100) + '% R';
}

function fmtPanVar(v) {
  const n = +v || 0;
  if (n <= 0.01) return '0%';
  return '±' + Math.round(n * 100) + '%';
}

function fmtPitchVar(v) {
  const n = +v || 0;
  if (n <= 0.01) return '0 st';
  return '±' + n + ' st';
}



const LS_SOUNDTRACKS = 'krator_soundtracks';
const LS_SCENES_LOCAL = 'krator_audio_scenes';


const BIOME_PRESETS = {
  'nwlowlands': {
    id: 'nwlowlands',
    name: 'NW Lowlands (Western Plains & Meadow Winds)',
    category: 'biome',
    env: {
      duckVol: 0.35,
      tracks: [
        {
          id: 'env_nwl_wind',
          clip: 'adobe-ambience-nature-field-windy-02',
          name: 'Lowland Grassland Wind Bed',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        },
        {
          id: 'env_nwl_frogs',
          clip: 'dailysounds-frogs-trilling',
          name: 'Riverbed Frogs Trilling',
          vol: 0.55,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        },
        {
          id: 'env_nwl_crickets',
          clip: 'nps-crickets',
          name: 'Prairie Crickets Choir',
          vol: 0.50,
          continuous: true,
          stackable: true,
          fadeIn: 2.5,
          fadeOut: 2.5
        }
      ]
    },
    stings: [
      {
        id: 'sting_nwl_pluck',
        clip: 'kenney-jingles-pizzi-01',
        name: 'Meadow Pluck Sting',
        vol: 0.75,
        interval: 240,
        jitterPct: 40,
        chance: 80,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.6
      }
    ]
  },
  'swlowlands': {
    id: 'swlowlands',
    name: 'SW Lowlands (Warm Humid Marsh & Wetland Edge)',
    category: 'biome',
    env: {
      duckVol: 0.35,
      tracks: [
        {
          id: 'env_swl_swamp',
          clip: 'adobe-weather-ambience-after-rain-drizzle-distant-thunder-insects-swamp-01',
          name: 'Humid Marsh Edge & Distant Thunder',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 3.5,
          fadeOut: 3.5
        },
        {
          id: 'env_swl_insects',
          clip: 'pixabay-jungle-crickets-noise-408791',
          name: 'Wetland Insects Chorus',
          vol: 0.55,
          continuous: true,
          stackable: true,
          fadeIn: 2.5,
          fadeOut: 2.5
        }
      ]
    },
    stings: [
      {
        id: 'sting_swl_frog',
        clip: 'dailysounds-frogs-trilling',
        name: 'Marsh Bullfrog Call',
        vol: 0.80,
        interval: 180,
        jitterPct: 35,
        chance: 85,
        pitch: -2,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'nhighlands': {
    id: 'nhighlands',
    name: 'N Highlands (Cold Dry Steppe & Mountain Winds)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_nh_wind',
          clip: 'lotsofsounds-fs-69512',
          name: 'High Steppe Winter Wind Whistling',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        },
        {
          id: 'env_nh_field',
          clip: 'adobe-ambience-nature-field-windy-02',
          name: 'Mountain Pass Draft',
          vol: 0.60,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_nh_cicada',
        clip: 'freesound-desert-night-cicadas-dune-crickets',
        name: 'Highland Dune Cicadas',
        vol: 0.75,
        interval: 260,
        jitterPct: 40,
        chance: 80,
        pitch: 1,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'shighlands': {
    id: 'shighlands',
    name: 'S Highlands (Torrential Rain Wall & Cascade Roar)',
    category: 'biome',
    env: {
      duckVol: 0.35,
      tracks: [
        {
          id: 'env_sh_cascade',
          clip: 'mixkit-calm-thunderstorm-jungle-2415',
          name: 'Rain Wall & Cascade Torrent Roar',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 3.5,
          fadeOut: 3.5
        },
        {
          id: 'env_sh_wind',
          clip: 'adobe-ambience-nature-field-windy-02',
          name: 'Crag Mountain Gust Bed',
          vol: 0.60,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_sh_splash',
        clip: 'adobe-liquid-mud-dropped-wet-splash-hard-03',
        name: 'Cliff Splash & Wet Landslide',
        vol: 0.80,
        interval: 200,
        jitterPct: 40,
        chance: 80,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.6
      }
    ]
  },
  'ehighlands': {
    id: 'ehighlands',
    name: 'E Highlands (Inner Wall Altiplano & Banded Rock)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_eh_wind',
          clip: 'adobe-ambience-nature-field-windy-02',
          name: 'Altiplano Dry East Wind Bed',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        },
        {
          id: 'env_eh_cicada',
          clip: 'ia-cicada-loud-song',
          name: 'Banded Rock Cicada Drone',
          vol: 0.55,
          continuous: true,
          stackable: true,
          fadeIn: 2.5,
          fadeOut: 2.5
        }
      ]
    },
    stings: [
      {
        id: 'sting_eh_pluck',
        clip: 'kenney-jingles-pizzi-01',
        name: 'High Altiplano Pluck',
        vol: 0.75,
        interval: 240,
        jitterPct: 40,
        chance: 80,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'badlands': {
    id: 'badlands',
    name: 'Badlands (Scablands, Coulees & Desolate Basalt)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_bl_wind',
          clip: 'adobe-ambience-nature-field-windy-02',
          name: 'Coulee Canyon Dry Gale Bed',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        },
        {
          id: 'env_bl_rattle',
          clip: 'lotsofsounds-fs-268580',
          name: 'Scabland Rattle Shaker Ambience',
          vol: 0.55,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_bl_pluck',
        clip: 'lotsofsounds-fs-260873',
        name: 'Badland Desolate Pluck Motif',
        vol: 0.80,
        interval: 220,
        jitterPct: 35,
        chance: 85,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'sebasin': {
    id: 'sebasin',
    name: 'SE Basin (Salt Flats, Ancient Dam Breach & Dry Lakes)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_seb_wind',
          clip: 'adobe-ambience-nature-field-windy-02',
          name: 'Salt Flat Basin Hollow Draft',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 3.5,
          fadeOut: 3.5
        },
        {
          id: 'env_seb_glass',
          clip: 'lotsofsounds-fs-322990',
          name: 'Dry Lakebed Glass Aquaphone Resonance',
          vol: 0.60,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_seb_bowl',
        clip: 'lotsofsounds-fs-204915',
        name: 'Salt Basin Singing Bowl Shimmer',
        vol: 0.80,
        interval: 280,
        jitterPct: 40,
        chance: 85,
        pitch: 0,
        pitchVar: 1.5,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'outland': {
    id: 'outland',
    name: 'Outland (Endless Frontier Savanna & Beast Herds)',
    category: 'biome',
    env: {
      duckVol: 0.35,
      tracks: [
        {
          id: 'env_out_wind',
          clip: 'adobe-ambience-nature-field-windy-02',
          name: 'Frontier Open Horizon Prairie Wind',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        },
        {
          id: 'env_out_herd',
          clip: 'adobe-aurochs-bison-herd',
          name: 'Wandering Aurochs Beast Herd Distant Shuffling',
          vol: 0.60,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_out_pluck',
        clip: 'kenney-jingles-pizzi-01',
        name: 'Outland Horizon Pluck',
        vol: 0.75,
        interval: 260,
        jitterPct: 40,
        chance: 80,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'riftrim': {
    id: 'riftrim',
    name: 'Rift Rim (Precipitous Cliff Edge & Thermal Updrafts)',
    category: 'biome',
    env: {
      duckVol: 0.35,
      tracks: [
        {
          id: 'env_rr_rumble',
          clip: 'adobe-drone-production-element-imaging-atonal-steady-constant-heavy-rumble-0',
          name: 'Yawning Tectonic Void Low Rumble',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        },
        {
          id: 'env_rr_wind',
          clip: 'adobe-ambience-nature-field-windy-02',
          name: 'Precipice Updraft Gale Bed',
          vol: 0.65,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_rr_clatter',
        clip: 'lotsofsounds-fs-103998',
        name: 'Gorge Rock Clatter',
        vol: 0.80,
        interval: 160,
        jitterPct: 35,
        chance: 85,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.6
      }
    ]
  },
  'riftfloor': {
    id: 'riftfloor',
    name: 'Rift Floor (Subterranean Depths & High Pressure Magma)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_rf_tunnel',
          clip: 'lotsofsounds-fs-260999',
          name: 'Rift Floor Deep Ambient Sub-Bass Drone',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        },
        {
          id: 'env_rf_boiling',
          clip: 'lotsofsounds-fs-366159',
          name: 'Atmospheric Heavy Pressure & Boiling Mud',
          vol: 0.65,
          continuous: true,
          stackable: true,
          fadeIn: 3.5,
          fadeOut: 3.5
        }
      ]
    },
    stings: [
      {
        id: 'sting_rf_vent',
        clip: 'lotsofsounds-fs-222642',
        name: 'Subterranean Sulfur Eruption Roar',
        vol: 0.85,
        interval: 180,
        jitterPct: 40,
        chance: 90,
        pitch: -2,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'riftvalleys': {
    id: 'riftvalleys',
    name: 'Rift Valleys (Extradimensional Screech & Unearthly Dissonance)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_rv_screech',
          clip: 'lotsofsounds-fs-197302',
          name: 'Bowed Metal Extradimensional Screech Drone',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        },
        {
          id: 'env_rv_pressure',
          clip: 'lotsofsounds-fs-213914',
          name: 'Submerged Distortion Cello Pressure',
          vol: 0.65,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_rv_alien',
        clip: 'pixabay-robo-alien-menace_cybernetic-alien-creature_fnx-sound-28',
        name: 'Extradimensional Reptilian Menace',
        vol: 0.85,
        interval: 180,
        jitterPct: 35,
        chance: 85,
        pitch: -1,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'godthrone': {
    id: 'godthrone',
    name: 'Godthrone (Titanium Shield Volcano Caldera & Thermal Roar)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_gt_boiling',
          clip: 'lotsofsounds-fs-366159',
          name: 'Titanium Shield Volcano Magma Rumble',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        },
        {
          id: 'env_gt_fire',
          clip: 'lotsofsounds-fs-363092',
          name: 'Thermal Caldera Heat & Log Fire Crackle',
          vol: 0.60,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_gt_vent',
        clip: 'lotsofsounds-fs-222642',
        name: 'Summit Vent Eruption Roar',
        vol: 0.85,
        interval: 160,
        jitterPct: 35,
        chance: 90,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      },
      {
        id: 'sting_gt_anvil',
        clip: 'lotsofsounds-fs-703642',
        name: 'Godthrone Anvil Hammer Strikes',
        vol: 0.80,
        interval: 220,
        jitterPct: 40,
        chance: 85,
        pitch: 0,
        pitchVar: 1.5,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'airlessrim': {
    id: 'airlessrim',
    name: 'Airless Rim (Class O Vacuum Wall & Suit Radio Hum)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_ar_breath',
          clip: 'adobe-human-breathe-through-tube-01',
          name: 'Suit Respiration & Vacuum Atmosphere Hum',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        },
        {
          id: 'env_ar_static',
          clip: 'lotsofsounds-fs-326869',
          name: 'Cosmic Static & Space Modular Noise',
          vol: 0.55,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_ar_ping',
        clip: 'lotsofsounds-fs-215415',
        name: 'Cosmic Sonar Telemetry Ping',
        vol: 0.80,
        interval: 220,
        jitterPct: 35,
        chance: 85,
        pitch: 0,
        pitchVar: 1.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'nwouterwall': {
    id: 'nwouterwall',
    name: 'NW Outer Wall (Yeti Kingdom Glacial Battlements & Ice Howl)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_nwo_wind',
          clip: 'lotsofsounds-fs-69512',
          name: 'Freezing Blizzard Mountain Howl',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        },
        {
          id: 'env_nwo_glass',
          clip: 'lotsofsounds-fs-322990',
          name: 'Glacial Ice Memory Aquaphone Drone',
          vol: 0.65,
          continuous: true,
          stackable: true,
          fadeIn: 3.5,
          fadeOut: 3.5
        }
      ]
    },
    stings: [
      {
        id: 'sting_nwo_yeti',
        clip: 'adobe-horror-water-creature-gurgling-01',
        name: 'Distant Yeti Frost Roar',
        vol: 0.80,
        interval: 200,
        jitterPct: 40,
        chance: 85,
        pitch: -2,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.6
      }
    ]
  },
  'farside': {
    id: 'farside',
    name: 'Farside (Farport Ocean Coast & Alien Marine Flora)',
    category: 'biome',
    env: {
      duckVol: 0.35,
      tracks: [
        {
          id: 'env_far_surf',
          clip: 'adobe-ambience-ocean-shore-01',
          name: 'Heavy Ocean Surf & Coastal Gale Bed',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 3.5,
          fadeOut: 3.5
        },
        {
          id: 'env_far_rain',
          clip: 'adobe-weather-ambience-after-rain-drizzle-distant-thunder-insects-swamp-01',
          name: 'Coastal Rain & Maritime Drizzle',
          vol: 0.60,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_far_pluck',
        clip: 'kenney-jingles-pizzi-01',
        name: 'Farport Harbor Pluck Sting',
        vol: 0.75,
        interval: 220,
        jitterPct: 40,
        chance: 80,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'wouterwall': {
    id: 'wouterwall',
    name: 'W Outer Wall (Loess Slump Terraces & Box Canyon Wind)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_wow_wind',
          clip: 'adobe-ambience-nature-field-windy-02',
          name: 'Slump Canyon Heavy Wind Bed',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        },
        {
          id: 'env_wow_hum',
          clip: 'adobe-drone-production-element-imaging-flange-low-tones-electrical-hum-01',
          name: 'Flanged Arcology Loess Harmonic Hum',
          vol: 0.60,
          continuous: true,
          stackable: true,
          fadeIn: 3.5,
          fadeOut: 3.5
        }
      ]
    },
    stings: [
      {
        id: 'sting_wow_rock',
        clip: 'adobe-weapon-broad-sword-drop-on-stone-01',
        name: 'Box Canyon Sturzstrom Rockfall',
        vol: 0.80,
        interval: 180,
        jitterPct: 35,
        chance: 85,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.6
      }
    ]
  },
  'swhighlands': {
    id: 'swhighlands',
    name: 'SW Highlands (Fungal Forest, Landslide Lake & Rain Wall)',
    category: 'biome',
    env: {
      duckVol: 0.35,
      tracks: [
        {
          id: 'env_swh_cascade',
          clip: 'mixkit-calm-thunderstorm-jungle-2415',
          name: 'SW Highlands Rain Wall & Cascade Roar',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 3.5,
          fadeOut: 3.5
        },
        {
          id: 'env_swh_frogs',
          clip: 'dailysounds-frogs-trilling',
          name: 'Wet Fungal Forest Frogs',
          vol: 0.60,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_swh_stomp',
        clip: 'lotsofsounds-fs-180015',
        name: 'Mycelial Underground Stomp Pulse',
        vol: 0.85,
        interval: 200,
        jitterPct: 35,
        chance: 85,
        pitch: -1,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'korona': {
    id: 'korona',
    name: 'Korona (Volcanic Corona Tepuis & Tonal Winds)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_kor_synth',
          clip: 'lotsofsounds-fs-722399',
          name: 'Luminous Mystical Corona Atmospheric Pad',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        },
        {
          id: 'env_kor_voice',
          clip: 'lotsofsounds-fs-476663',
          name: 'Tonal Syllable Wind Whispers',
          vol: 0.55,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_kor_telemetry',
        clip: 'lotsofsounds-fs-414402',
        name: 'Tepui Fissure Telemetry Whistle',
        vol: 0.80,
        interval: 180,
        jitterPct: 35,
        chance: 85,
        pitch: 1,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'eastabyss': {
    id: 'eastabyss',
    name: 'East Abyss (Yawning Bottomless Void & Abyss Wind)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_ea_rumble',
          clip: 'adobe-drone-production-element-imaging-atonal-steady-constant-heavy-rumble-0',
          name: 'Abyssal Bottomless Void Low Frequency Rumble',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 4.5,
          fadeOut: 4.5
        },
        {
          id: 'env_ea_tunnel',
          clip: 'lotsofsounds-fs-260999',
          name: 'Cavernous Sub-Bass Void Drone',
          vol: 0.65,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_ea_bowl',
        clip: 'lotsofsounds-fs-204915',
        name: 'Abyss Singing Bowl Chime',
        vol: 0.80,
        interval: 240,
        jitterPct: 40,
        chance: 85,
        pitch: -2,
        pitchVar: 1.5,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'ancients-valley': {
    id: 'ancients-valley',
    name: "Ancient's Valley (Relics & Toxic Lake)",
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_av_geiger',
          clip: 'pixabay-sci-fi-geiger-mono-222759',
          name: 'Sci-Fi Geiger Counter (Radiation Detector)',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0,
          every: 10,
          jitter: 3
        },
        {
          id: 'env_av_wind',
          clip: 'adobe-ambience-nature-field-windy-02',
          name: 'Wasteland Prairie Gale Wind Bed',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0,
          every: 15,
          jitter: 5
        },
        {
          id: 'env_av_lake',
          clip: 'adobe-ambience-ocean-shore-01',
          name: 'Toxic Terminal Lake Wash & Surf',
          vol: 0.65,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0,
          every: 12,
          jitter: 4
        },
        {
          id: 'env_av_highlands',
          clip: 'mixkit-calm-thunderstorm-jungle-2415',
          name: 'SW Highlands Rain Wall & Cascade Roar',
          vol: 0.68,
          continuous: false,
          stackable: true,
          fadeIn: 5.0,
          fadeOut: 5.0,
          every: 25,
          jitter: 6
        },
        {
          id: 'env_av_pneumatic',
          clip: 'adobe-industry-tool-air-compressor-blow-air-quick-01',
          name: 'Pneumatic Pressure Relief Valve & Servo Vent',
          vol: 0.72,
          continuous: false,
          stackable: false,
          fadeIn: 0.1,
          fadeOut: 1.0,
          every: 8,
          jitter: 3
        }
      ]
    },
    stings: [
      {
        id: 'sting_av_alien_talk',
        clip: 'pixabay-alien-talking-312011',
        name: 'Alien Talking (Extraterrestrial Vocalizations)',
        vol: 0.85,
        interval: 300,
        jitterPct: 40,
        chance: 90,
        pitch: 0,
        pitchVar: 3.0,
        pan: 0,
        panVar: 0.7
      },
      {
        id: 'sting_av_robo_menace',
        clip: 'pixabay-robo-alien-menace_cybernetic-alien-creature_fnx-sound-28',
        name: 'Robo Alien Menace Cybernetic Creature',
        vol: 0.80,
        interval: 420,
        jitterPct: 50,
        chance: 80,
        pitch: -2,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      },
      {
        id: 'sting_av_deep_sea',
        clip: 'pixabay-studio-deep-sea-alien-sound-487681',
        name: 'Studio Deep Sea Alien Sound',
        vol: 0.75,
        interval: 270,
        jitterPct: 35,
        chance: 85,
        pitch: 1,
        pitchVar: 2.5,
        pan: 0,
        panVar: 0.6
      },
      {
        id: 'sting_av_beast',
        clip: 'adobe-horror-beast-screech-01',
        name: 'Valley Mutant Predator Screech',
        vol: 0.65,
        interval: 360,
        jitterPct: 45,
        chance: 75,
        pitch: 2,
        pitchVar: 3.0,
        pan: 0,
        panVar: 0.8
      }
    ]
  },

  'hyperjungle': {
    id: 'hyperjungle',
    name: 'Hyperjungle (Canopy & Night Crickets)',
    category: 'biome',
    env: {
      duckVol: 0.35,
      tracks: [
        {
          id: 'env_hj_canopy',
          clip: 'pixabay-rainforest-canopy-atmosphere-456937',
          name: 'Rainforest Canopy Atmosphere',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        },
        {
          id: 'env_hj_frogs',
          clip: 'dailysounds-frogs-trilling',
          name: 'Wetland Frogs Trilling',
          vol: 0.60,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        },
        {
          id: 'env_hj_crickets',
          clip: 'pixabay-jungle-crickets-noise-408791',
          name: 'Jungle Night Crickets',
          vol: 0.50,
          continuous: true,
          stackable: true,
          fadeIn: 2.5,
          fadeOut: 2.5
        }
      ]
    },
    stings: [
      {
        id: 'sting_hj_birds',
        clip: 'pixabay-tropical-birds-chirping-canopy-74552',
        name: 'Tropical Birds Canopy Call',
        vol: 0.80,
        interval: 180,
        jitterPct: 40,
        chance: 85,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.6
      }
    ]
  },
  'desert-highlands': {
    id: 'desert-highlands',
    name: 'Desert Highlands (Arid Scrub & Gale Wind)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_dh_wind',
          clip: 'adobe-ambience-nature-field-windy-02',
          name: 'Arid Prairie Gale Wind Bed',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        },
        {
          id: 'env_dh_cicadas',
          clip: 'freesound-desert-night-cicadas-dune-crickets',
          name: 'Dune Night Crickets & Cicadas',
          vol: 0.55,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_dh_rattle',
        clip: 'lotsofsounds-fs-268580',
        name: 'Desert Rattlesnake Rattle Buzz',
        vol: 0.75,
        interval: 240,
        jitterPct: 40,
        chance: 80,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'arcology': {
    id: 'arcology',
    name: 'Ancient Arcologies (Modular Synths & Telemetry)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_arc_modular',
          clip: 'lotsofsounds-fs-453199',
          name: 'Eurorack Modular Synth Pulse Loop',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        },
        {
          id: 'env_arc_static',
          clip: 'lotsofsounds-fs-326869',
          name: 'Modular Synth Static (Degraded Tape)',
          vol: 0.50,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        },
        {
          id: 'env_arc_geiger',
          clip: 'pixabay-sci-fi-geiger-mono-222759',
          name: 'Sci-Fi Geiger Radiation Detector',
          vol: 0.55,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_arc_telemetry',
        clip: 'lotsofsounds-fs-414402',
        name: 'Beep Machine Telemetry & Chirps',
        vol: 0.80,
        interval: 180,
        jitterPct: 35,
        chance: 90,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.6
      },
      {
        id: 'sting_arc_ping',
        clip: 'lotsofsounds-fs-215415',
        name: 'Synthesized Sonar Ping',
        vol: 0.75,
        interval: 300,
        jitterPct: 40,
        chance: 85,
        pitch: 0,
        pitchVar: 1.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'underground': {
    id: 'underground',
    name: 'Underground / Tungangs (Sub-Bass Drones & Rail Resonance)',
    category: 'biome',
    env: {
      duckVol: 0.35,
      tracks: [
        {
          id: 'env_ug_tunnel',
          clip: 'lotsofsounds-fs-260999',
          name: 'Tunnel Sub-Bass Ambient Dark Drone',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        },
        {
          id: 'env_ug_vents',
          clip: 'lotsofsounds-fs-615447',
          name: 'Whistling Ventilation Ducts',
          vol: 0.60,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        },
        {
          id: 'env_ug_train',
          clip: 'lotsofsounds-fs-166086',
          name: 'Desert Train Passing Rail Vibration',
          vol: 0.55,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_ug_anvil',
        clip: 'lotsofsounds-fs-703642',
        name: 'Medieval Blacksmith Anvil & Hammer',
        vol: 0.80,
        interval: 240,
        jitterPct: 40,
        chance: 80,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'floodlands': {
    id: 'floodlands',
    name: 'Ruined Floodlands & Dried Lakes (Bowed Aquaphone & Desolate Wind)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_fl_wind',
          clip: 'lotsofsounds-fs-69512',
          name: 'Winter Wind Whistling Desolate Expanse',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        },
        {
          id: 'env_fl_aquaphone',
          clip: 'lotsofsounds-fs-322990',
          name: 'Glass Aquaphone Drone (Ice & Water Memory)',
          vol: 0.65,
          continuous: true,
          stackable: true,
          fadeIn: 3.5,
          fadeOut: 3.5
        }
      ]
    },
    stings: [
      {
        id: 'sting_fl_bowl',
        clip: 'lotsofsounds-fs-204915',
        name: 'Tuned Singing Bowl Resonance',
        vol: 0.80,
        interval: 300,
        jitterPct: 40,
        chance: 85,
        pitch: 0,
        pitchVar: 1.5,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'volcano': {
    id: 'volcano',
    name: 'Throne Volcano (Boiling Acid & Log Fire Thermal Crackle)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_volc_rumble',
          clip: 'lotsofsounds-fs-366159',
          name: 'Underwater Boiling Acid / Low Earth Rumble',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        },
        {
          id: 'env_volc_fire',
          clip: 'lotsofsounds-fs-363092',
          name: 'Log Fire & Thermal Crackle',
          vol: 0.60,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_volc_vent',
        clip: 'lotsofsounds-fs-222642',
        name: 'Hydrothermal Vent Eruption Roar',
        vol: 0.85,
        interval: 180,
        jitterPct: 40,
        chance: 85,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'caustic-catch': {
    id: 'caustic-catch',
    name: 'Caustic Catch (Chemical Soup & Submerged Fluid Pressure)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_cc_bubbling',
          clip: 'lotsofsounds-fs-366159',
          name: 'Bubbling Chemical Acid Soup',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0
        },
        {
          id: 'env_cc_pressure',
          clip: 'lotsofsounds-fs-213914',
          name: 'Submerged Bowed Cello Fluid Pressure',
          vol: 0.65,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_cc_vent',
        clip: 'lotsofsounds-fs-222642',
        name: 'Chemical Geyser Burst',
        vol: 0.80,
        interval: 240,
        jitterPct: 40,
        chance: 80,
        pitch: -2,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'the-cut': {
    id: 'the-cut',
    name: 'The Cut (Cyclic Mechanical Clockwork & Precision Wood Clicks)',
    category: 'biome',
    env: {
      duckVol: 0.35,
      tracks: [
        {
          id: 'env_cut_clock',
          clip: 'lotsofsounds-fs-237210',
          name: 'Large Mechanical Clock (Cyclic Tick Loop)',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        },
        {
          id: 'env_cut_echo',
          clip: 'lotsofsounds-fs-450509',
          name: 'Clock Tick With Spatial Reverb',
          vol: 0.60,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_cut_wood',
        clip: 'lotsofsounds-fs-103998',
        name: 'Precision Wood Knocks',
        vol: 0.80,
        interval: 120,
        jitterPct: 30,
        chance: 90,
        pitch: 0,
        pitchVar: 1.0,
        pan: 0,
        panVar: 0.5
      },
      {
        id: 'sting_cut_bell',
        clip: 'lotsofsounds-fs-173932',
        name: 'Small Celestial Chime Ding',
        vol: 0.75,
        interval: 200,
        jitterPct: 40,
        chance: 85,
        pitch: 0,
        pitchVar: 1.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'ring-sea': {
    id: 'ring-sea',
    name: 'Ring Sea (Warm Coastal Shoreline Surf)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_rs_surf',
          clip: 'adobe-ambience-ocean-shore-01',
          name: 'Ocean Shoreline Waves Surf',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 3.5,
          fadeOut: 3.5
        }
      ]
    },
    stings: [
      {
        id: 'sting_rs_pluck',
        clip: 'kenney-jingles-pizzi-01',
        name: 'Warm Shoreline String Pluck',
        vol: 0.75,
        interval: 240,
        jitterPct: 40,
        chance: 80,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ]
  },
  'savannah': {
    id: 'savannah',
    name: 'Great Savannah (Wilds & Gale Winds)',
    category: 'biome',
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_sav_wind',
          clip: 'adobe-ambience-nature-field-windy-02',
          name: 'Savannah Grassland Wind',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ]
    },
    stings: [
      {
        id: 'sting_sav_cricket',
        clip: 'kenney-jingles-pizzi-01',
        name: 'Savannah Shrub Stalkers',
        vol: 0.75,
        interval: 300,
        jitterPct: 40,
        chance: 85,
        pitch: 0,
        pitchVar: 3.0,
        pan: 0,
        panVar: 0.7
      }
    ]
  }
};

const CULTURE_PRESETS = {
  'ancients-valley': {
    id: 'ancients-valley',
    name: "Ancient's Valley (10-Min Relic Bed & Alien Vibration)",
    category: 'culture',
    bed: {
      bpm: 120,
      meter: 4,
      quantize: 'bar',
      transitions: {
        riserClip: 'adobe-production-element-title-transition-swell-01',
        riserLeadTime: 2.0,
        hitClip: 'adobe-production-element-title-transition-stab-dark-long-01',
        tailClip: 'adobe-production-element-title-transition-descend-01',
        vol: 0.90,
        autoOnCombat: true,
        autoOnXfade: true,
        filterSweep: true
      },
      major: {
        clip: 'music-ancient-valley-toxic-relics-10min',
        name: "Ancient Valley Relics & Toxic Lake (10-Minute Epic Bed)",
        vol: 0.85,
        fadeIn: 6.0,
        fadeOut: 5.0,
        duty: 70,
        cycle: 90
      },
      minors: [
        {
          id: 'minor_av_alien_vib',
          clip: 'pixabay-alien-exoplanetary-vibration-f-290898',
          name: 'Alien Exoplanetary Vibration',
          vol: 0.65,
          fadeIn: 5.0,
          fadeOut: 4.0,
          lockedToMajor: true,
          chance: 80,
          every: 45
        },
        {
          id: 'minor_av_relic_bed',
          clip: 'adobe-drone-production-element-imaging-alien-bed-01',
          name: 'Extraterrestrial Relic Resonance Bed',
          vol: 0.70,
          fadeIn: 6.0,
          fadeOut: 4.0,
          lockedToMajor: false,
          chance: 75,
          every: 55
        },
        {
          id: 'minor_av_reactor_hum',
          clip: 'adobe-drone-production-element-imaging-flange-low-tones-electrical-hum-01',
          name: 'Flanged Plasma Reactor Harmonic Hum',
          vol: 0.68,
          fadeIn: 5.0,
          fadeOut: 5.0,
          lockedToMajor: false,
          chance: 70,
          every: 60
        },
        {
          id: 'minor_av_space_amb',
          clip: 'pixabay-ambient-soundscapes-006-space-303245',
          name: 'Ambient Soundscapes 006 Space Atmosphere',
          vol: 0.75,
          fadeIn: 7.0,
          fadeOut: 5.0,
          lockedToMajor: true,
          chance: 85,
          every: 50
        }
      ]
    },
    stings: [
      {
        id: 'sting_av_horn_echo',
        clip: 'sfxmint-war-horn-02',
        name: 'Distant Solitary Ancient Horn Echo',
        vol: 0.82,
        interval: 240,
        jitterPct: 30,
        chance: 85,
        pitch: -1,
        pitchVar: 1.5,
        pan: 0,
        panVar: 0.4
      },
      {
        id: 'sting_av_horn_call',
        clip: 'oga-their-coming-horn',
        name: 'Ancient War Horn Call',
        vol: 0.85,
        interval: 320,
        jitterPct: 40,
        chance: 80,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      }
    ],
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.25,
      envVol: 0.35,
      holdTail: 5.0,
      dangerTracks: [
        {
          id: 'danger_av_tribal',
          clip: 'pixabay-rhythmic-tribal-groove-by-alien-i-trust-125_bpm-275682',
          name: 'Rhythmic Tribal Groove (Danger)',
          vol: 0.85,
          fadeIn: 3.0,
          fadeOut: 3.0
        },
        {
          id: 'danger_av_taiko',
          clip: 'sfxmint-taiko-drum-02',
          name: 'Pounding Rhythm Taiko Drum 02',
          vol: 0.90,
          fadeIn: 2.0,
          fadeOut: 3.0
        },
        {
          id: 'danger_av_signal',
          clip: 'pixabay-cosmic-signal-351588',
          name: 'Cosmic Signal Pulse Lead',
          vol: 0.82,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_av_drums',
          clip: 'mixkit-cinematic-ancient-drums-heartbeat-487',
          name: 'Cinematic Ancient Drums Heartbeat (Full Combat)',
          vol: 0.95,
          fadeIn: 2.0,
          fadeOut: 3.0
        },
        {
          id: 'combat_av_war_thunder',
          clip: 'pixabay-ancient-war-drums-thunder-groove',
          name: 'Ancient War Drums Thunder Groove',
          vol: 0.92,
          fadeIn: 2.0,
          fadeOut: 3.0
        }
      ]
    }
  },

  'iziz': {
    id: 'iziz',
    name: 'Iziz Arcology (Solo Violin Signature & Tension Ostinati)',
    category: 'culture',
    bed: {
      bpm: 110,
      meter: 4,
      quantize: 'bar',
      major: {
        clip: 'pixabay-mournful-violin1-77966',
        name: 'Iziz Mournful Solo Violin Theme',
        vol: 0.85,
        fadeIn: 5.0,
        fadeOut: 5.0,
        duty: 70,
        cycle: 90
      },
      minors: [
        {
          id: 'minor_iziz_flanger',
          clip: 'pixabay-el-violin-long-note-flanger-27946',
          name: 'Sustained Violin Air Flanger',
          vol: 0.65,
          fadeIn: 4.0,
          fadeOut: 4.0,
          lockedToMajor: true,
          chance: 80,
          every: 45
        }
      ]
    },
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.25,
      envVol: 0.35,
      holdTail: 5.0,
      dangerTracks: [
        {
          id: 'combat_iziz_danger',
          clip: 'lotsofsounds-fs-244417',
          name: 'Iziz Tense Violin Ostinato Loop',
          vol: 0.85,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_iziz_full',
          clip: 'pixabay-mournful-violin2-77967',
          name: 'Iziz Citadel Violin War Cadence',
          vol: 0.90,
          fadeIn: 2.0,
          fadeOut: 4.0
        }
      ]
    }
  },
  'voth': {
    id: 'voth',
    name: 'Voth (Traditional Wooden Flute & Low Bassoon Response)',
    category: 'culture',
    bed: {
      bpm: 104,
      meter: 4,
      quantize: 'bar',
      major: {
        clip: 'lotsofsounds-fs-401616',
        name: 'Thoughtful Wooden Flute Melody',
        vol: 0.85,
        fadeIn: 4.0,
        fadeOut: 4.0,
        duty: 65,
        cycle: 85
      },
      minors: [
        {
          id: 'minor_voth_bassoon',
          clip: 'lotsofsounds-fs-446613',
          name: 'B-Minor Bassoon & Clarinet Response Loop',
          vol: 0.70,
          fadeIn: 3.5,
          fadeOut: 3.5,
          lockedToMajor: false,
          chance: 85,
          every: 40
        }
      ]
    },
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.25,
      envVol: 0.35,
      holdTail: 5.0,
      dangerTracks: [
        {
          id: 'combat_voth_danger',
          clip: 'fs-498407',
          name: 'Voth Low Reed Drone',
          vol: 0.80,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_voth_full',
          clip: 'pixabay-pressure-kick-beat-stem-125-bpm',
          name: 'Voth War Pulse',
          vol: 0.85,
          fadeIn: 2.0,
          fadeOut: 4.0
        }
      ]
    }
  },
  'beast-riders': {
    id: 'beast-riders',
    name: 'Beast Riders (Twang Banjo, Resonator Guitar & Mandolin)',
    category: 'culture',
    bed: {
      bpm: 116,
      meter: 4,
      quantize: 'bar',
      major: {
        clip: 'lotsofsounds-fs-671464',
        name: 'D Minor Banjo Strum Loop',
        vol: 0.85,
        fadeIn: 4.0,
        fadeOut: 4.0,
        duty: 70,
        cycle: 90
      },
      minors: [
        {
          id: 'minor_br_mandolin',
          clip: 'lotsofsounds-fs-545744',
          name: 'Acoustic Mandolin Porch Pluck',
          vol: 0.70,
          fadeIn: 3.5,
          fadeOut: 3.5,
          lockedToMajor: true,
          chance: 80,
          every: 45
        }
      ]
    },
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.20,
      envVol: 0.30,
      holdTail: 5.0,
      dangerTracks: [
        {
          id: 'combat_br_danger',
          clip: 'lotsofsounds-fs-320642',
          name: 'Processed Banjo Arpeggio Combat Loop',
          vol: 0.90,
          fadeIn: 2.5,
          fadeOut: 2.5
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_br_full',
          clip: 'pixabay-pressure-kick-beat-stem-125-bpm',
          name: 'Beast Riders Gallop Kick Beat',
          vol: 0.85,
          fadeIn: 2.0,
          fadeOut: 4.0
        }
      ]
    }
  },
  'scyvoi': {
    id: 'scyvoi',
    name: 'Scyvoi & Xanadu (Layered Throat Singing & Singing Bowls)',
    category: 'culture',
    bed: {
      bpm: 88,
      meter: 4,
      quantize: 'bar',
      major: {
        clip: 'lotsofsounds-fs-318638',
        name: 'Layered Throat Singing Overtone Drone',
        vol: 0.85,
        fadeIn: 6.0,
        fadeOut: 6.0,
        duty: 70,
        cycle: 90
      },
      minors: [
        {
          id: 'minor_scy_bowl',
          clip: 'lotsofsounds-fs-204915',
          name: 'Tuned Singing Bowl Harmonic Shimmer',
          vol: 0.65,
          fadeIn: 5.0,
          fadeOut: 5.0,
          lockedToMajor: true,
          chance: 80,
          every: 50
        }
      ]
    },
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.30,
      envVol: 0.35,
      holdTail: 5.0,
      dangerTracks: [
        {
          id: 'combat_scy_danger',
          clip: 'sfxmint-instrument-singing-bowl-57',
          name: 'Resonant Tibetan Bell Clash',
          vol: 0.80,
          fadeIn: 2.0,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_scy_full',
          clip: 'pixabay-ancient-war-drums-thunder-groove',
          name: 'Thunder War Drums Cadence',
          vol: 0.85,
          fadeIn: 2.0,
          fadeOut: 4.0
        }
      ]
    }
  },
  'dalab': {
    id: 'dalab',
    name: 'Dalab (God Voice, Vocal Drone, Sacred Choir & Foot Stomps)',
    category: 'culture',
    bed: {
      bpm: 96,
      meter: 4,
      quantize: 'bar',
      major: {
        clip: 'lotsofsounds-fs-8067',
        name: 'Low Vocal Drone on D',
        vol: 0.85,
        fadeIn: 5.0,
        fadeOut: 5.0,
        duty: 70,
        cycle: 90
      },
      minors: [
        {
          id: 'minor_dalab_choir',
          clip: 'lotsofsounds-fs-679486',
          name: 'Congregation Choral Harmony',
          vol: 0.75,
          fadeIn: 4.0,
          fadeOut: 4.0,
          lockedToMajor: true,
          chance: 85,
          every: 45
        },
        {
          id: 'minor_dalab_god',
          clip: 'lotsofsounds-fs-476663',
          name: 'Autotuned Tonal God Voice Chops',
          vol: 0.70,
          fadeIn: 3.0,
          fadeOut: 3.0,
          lockedToMajor: false,
          chance: 70,
          every: 35
        }
      ]
    },
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.25,
      envVol: 0.30,
      holdTail: 5.0,
      dangerTracks: [
        {
          id: 'combat_dalab_danger',
          clip: 'lotsofsounds-fs-180015',
          name: 'Deep Foot Stomp Impact Pulse',
          vol: 0.85,
          fadeIn: 2.0,
          fadeOut: 2.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_dalab_full',
          clip: 'lotsofsounds-fs-57204',
          name: 'Men Shouting Hey (Choral Shout Response)',
          vol: 0.90,
          fadeIn: 1.5,
          fadeOut: 3.0
        }
      ]
    }
  },
  'hykkousoi': {
    id: 'hykkousoi',
    name: 'Hykkousoi (Greek Plucked Lyre / Mandolin & Uneven Dance Cadence)',
    category: 'culture',
    bed: {
      bpm: 112,
      meter: 7,
      quantize: 'bar',
      major: {
        clip: 'lotsofsounds-fs-545744',
        name: 'Acoustic Mandolin Pluck Motif',
        vol: 0.85,
        fadeIn: 4.0,
        fadeOut: 4.0,
        duty: 70,
        cycle: 85
      },
      minors: [
        {
          id: 'minor_hyk_detuned',
          clip: 'lotsofsounds-fs-566346',
          name: 'Detuned Mandolin Arpeggiated Chords',
          vol: 0.70,
          fadeIn: 3.5,
          fadeOut: 3.5,
          lockedToMajor: true,
          chance: 80,
          every: 40
        }
      ]
    },
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.25,
      envVol: 0.35,
      holdTail: 5.0,
      dangerTracks: [
        {
          id: 'combat_hyk_danger',
          clip: 'pixabay-pressure-kick-beat-stem-125-bpm',
          name: 'Measured Dance Kick Pulse',
          vol: 0.85,
          fadeIn: 2.0,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_hyk_full',
          clip: 'lotsofsounds-fs-459561',
          name: 'Driving Resonant Percussion Cadence',
          vol: 0.85,
          fadeIn: 2.0,
          fadeOut: 4.0
        }
      ]
    }
  },
  'republic': {
    id: 'republic',
    name: 'Republic (Slavic Folk Accordion & Disciplined Military March)',
    category: 'culture',
    bed: {
      bpm: 120,
      meter: 4,
      quantize: 'bar',
      major: {
        clip: 'lotsofsounds-fs-654167',
        name: 'Slavic Folk Accordion Loop',
        vol: 0.85,
        fadeIn: 4.5,
        fadeOut: 4.5,
        duty: 70,
        cycle: 90
      },
      minors: [
        {
          id: 'minor_rep_boots',
          clip: 'lotsofsounds-fs-240732',
          name: 'Marching Boots Concrete Cadence',
          vol: 0.65,
          fadeIn: 3.0,
          fadeOut: 3.0,
          lockedToMajor: false,
          chance: 85,
          every: 35
        }
      ]
    },
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.25,
      envVol: 0.30,
      holdTail: 5.0,
      dangerTracks: [
        {
          id: 'combat_rep_danger',
          clip: 'lotsofsounds-fs-240732',
          name: 'Disciplined Marching Advance',
          vol: 0.85,
          fadeIn: 2.0,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_rep_full',
          clip: 'lotsofsounds-fs-459561',
          name: 'Republic Taiko War March',
          vol: 0.90,
          fadeIn: 2.0,
          fadeOut: 4.0
        }
      ]
    }
  },
  'korona': {
    id: 'korona',
    name: 'Korona (Tonal Language Syllables & Luminous Synthesizers)',
    category: 'culture',
    bed: {
      bpm: 98,
      meter: 4,
      quantize: 'bar',
      major: {
        clip: 'lotsofsounds-fs-476663',
        name: 'Autotuned Tonal Language Vocal Chops',
        vol: 0.85,
        fadeIn: 4.0,
        fadeOut: 4.0,
        duty: 65,
        cycle: 80
      },
      minors: [
        {
          id: 'minor_kor_luminous',
          clip: 'lotsofsounds-fs-722399',
          name: 'Luminous Mystical Vocal Synth Pad',
          vol: 0.70,
          fadeIn: 4.5,
          fadeOut: 4.5,
          lockedToMajor: true,
          chance: 80,
          every: 45
        }
      ]
    },
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.30,
      envVol: 0.35,
      holdTail: 5.0,
      dangerTracks: [
        {
          id: 'combat_kor_danger',
          clip: 'adobe-drone-production-element-imaging-atonal-steady-constant-heavy-rumble-0',
          name: 'Atonal Sub Rumble Pulse',
          vol: 0.80,
          fadeIn: 2.5,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_kor_full',
          clip: 'pixabay-ancient-war-drums-thunder-groove',
          name: 'Korona War Rhythm',
          vol: 0.85,
          fadeIn: 2.0,
          fadeOut: 4.0
        }
      ]
    }
  },
  'eternal-state': {
    id: 'eternal-state',
    name: 'Eternal State (Relic Ceremonial Organ & Inhuman Choir)',
    category: 'culture',
    bed: {
      bpm: 84,
      meter: 4,
      quantize: 'bar',
      major: {
        clip: 'lotsofsounds-fs-243728',
        name: 'Artificial Ceremonial Organ Drone',
        vol: 0.85,
        fadeIn: 6.0,
        fadeOut: 6.0,
        duty: 70,
        cycle: 90
      },
      minors: [
        {
          id: 'minor_es_choir',
          clip: 'lotsofsounds-fs-278903',
          name: 'Ethereal Inhuman Choir Pad',
          vol: 0.70,
          fadeIn: 5.0,
          fadeOut: 5.0,
          lockedToMajor: true,
          chance: 85,
          every: 45
        }
      ]
    },
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.30,
      envVol: 0.35,
      holdTail: 5.0,
      dangerTracks: [
        {
          id: 'combat_es_danger',
          clip: 'soundopedia-gong-continuous-beating',
          name: 'Continuous Ceremonial Gong',
          vol: 0.80,
          fadeIn: 2.5,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_es_full',
          clip: 'pixabay-ancient-war-drums-thunder-groove',
          name: 'State Formal War Cadence',
          vol: 0.85,
          fadeIn: 2.0,
          fadeOut: 4.0
        }
      ]
    }
  },
  'coyoteman': {
    id: 'coyoteman',
    name: 'Coyoteman Lands (Canyon Pulse, Rattle Buzz & Distant Plucks)',
    category: 'culture',
    bed: {
      bpm: 100,
      meter: 4,
      quantize: 'bar',
      major: {
        clip: 'lotsofsounds-fs-260873',
        name: 'Desert Microtonal Pluck Motif',
        vol: 0.85,
        fadeIn: 4.0,
        fadeOut: 4.0,
        duty: 65,
        cycle: 85
      },
      minors: [
        {
          id: 'minor_coy_rattle',
          clip: 'lotsofsounds-fs-268580',
          name: 'Desert Rattle Buzz & Shaker',
          vol: 0.70,
          fadeIn: 3.5,
          fadeOut: 3.5,
          lockedToMajor: true,
          chance: 80,
          every: 40
        }
      ]
    },
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.25,
      envVol: 0.35,
      holdTail: 5.0,
      dangerTracks: [
        {
          id: 'combat_coy_danger',
          clip: 'pixabay-ancient-war-drums-thunder-groove',
          name: 'Canyon Distance War Drum',
          vol: 0.80,
          fadeIn: 2.0,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_coy_full',
          clip: 'pixabay-ancient-war-drums-thunder-groove',
          name: 'Coyoteman War Drums Cadence',
          vol: 0.85,
          fadeIn: 2.0,
          fadeOut: 4.0
        }
      ]
    }
  },
  'lizardmen': {
    id: 'lizardmen',
    name: 'Lizardmen / The Rift (Extradimensional Screech & Dissonance)',
    category: 'culture',
    bed: {
      bpm: 92,
      meter: 4,
      quantize: 'bar',
      major: {
        clip: 'lotsofsounds-fs-197302',
        name: 'Bowed Metal Dissonant Screech Drone',
        vol: 0.80,
        fadeIn: 5.0,
        fadeOut: 5.0,
        duty: 65,
        cycle: 85
      },
      minors: [
        {
          id: 'minor_liz_pressure',
          clip: 'lotsofsounds-fs-213914',
          name: 'Submerged Bowed Cello Pressure',
          vol: 0.65,
          fadeIn: 4.0,
          fadeOut: 4.0,
          lockedToMajor: true,
          chance: 80,
          every: 45
        }
      ]
    },
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.25,
      envVol: 0.35,
      holdTail: 5.0,
      dangerTracks: [
        {
          id: 'combat_liz_danger',
          clip: 'pixabay-robo-alien-menace_cybernetic-alien-creature_fnx-sound-28',
          name: 'Discordant Reptilian Menace',
          vol: 0.80,
          fadeIn: 2.0,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_liz_full',
          clip: 'pixabay-pressure-kick-beat-stem-125-bpm',
          name: 'Rift Extradimensional Pulse',
          vol: 0.85,
          fadeIn: 2.0,
          fadeOut: 4.0
        }
      ]
    }
  },
  'yuni': {
    id: 'yuni',
    name: 'Yuni Outback & Settlements (Didgeridoo & Western Porch Guitar)',
    category: 'culture',
    bed: {
      bpm: 100,
      meter: 4,
      quantize: 'bar',
      major: {
        clip: 'lotsofsounds-fs-56642',
        name: 'Acoustic Didgeridoo Ambient Drone',
        vol: 0.85,
        fadeIn: 5.0,
        fadeOut: 5.0,
        duty: 65,
        cycle: 90
      },
      minors: [
        {
          id: 'minor_yuni_guitar',
          clip: 'lotsofsounds-fs-754461',
          name: 'Western Acoustic Guitar Ambience',
          vol: 0.70,
          fadeIn: 4.0,
          fadeOut: 4.0,
          lockedToMajor: true,
          chance: 80,
          every: 45
        }
      ]
    },
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.25,
      envVol: 0.35,
      holdTail: 5.0,
      dangerTracks: [
        {
          id: 'combat_yuni_danger',
          clip: 'lotsofsounds-fs-361667',
          name: 'Stretched Unearthly Didgeridoo UFO',
          vol: 0.85,
          fadeIn: 2.5,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_yuni_full',
          clip: 'pixabay-ancient-war-drums-thunder-groove',
          name: 'Outback War Drum Pulse',
          vol: 0.85,
          fadeIn: 2.0,
          fadeOut: 4.0
        }
      ]
    }
  }
};

function buildCompositeSoundtrack(biomeKey, cultureKey) {
  const b = BIOME_PRESETS[biomeKey] || savedSoundtracks[biomeKey] || BIOME_PRESETS['hyperjungle'];
  const c = CULTURE_PRESETS[cultureKey] || savedSoundtracks[cultureKey] || CULTURE_PRESETS['iziz'];
  return {
    id: `combo-${b.id}-${c.id}`,
    region: `${b.id}__${c.id}`,
    name: `${c.name.split(' (')[0]} in ${b.name.split(' (')[0]}`,
    biomeId: b.id,
    cultureId: c.id,
    isCombo: true,
    masterVol: 0.9,
    bed: JSON.parse(JSON.stringify(c.bed || { bpm: 120, meter: 4, quantize: 'bar', minors: [] })),
    env: JSON.parse(JSON.stringify(b.env || { duckVol: 0.40, tracks: [] })),
    stings: [
      ...(c.stings || []),
      ...(b.stings || [])
    ],
    combat: JSON.parse(JSON.stringify(c.combat || { dangerTracks: [], fullCombatTracks: [] }))
  };
}

const STK_PRESETS = {
  'ancients-valley': {
    id: 'soundtrack-ancients-valley',
    region: 'ancients-valley',
    name: "Ancient's Valley (Relics & Toxic Lake)",
    masterVol: 0.9,
    bed: {
      bpm: 120,
      meter: 4,
      quantize: 'bar',
      transitions: {
        riserClip: 'adobe-production-element-title-transition-swell-01',
        riserLeadTime: 2.0,
        hitClip: 'adobe-production-element-title-transition-stab-dark-long-01',
        tailClip: 'adobe-production-element-title-transition-descend-01',
        vol: 0.90,
        autoOnCombat: true,
        autoOnXfade: true,
        filterSweep: true
      },
      major: {
        clip: 'music-ancient-valley-toxic-relics-10min',
        name: "Ancient Valley Relics & Toxic Lake (10-Minute Epic Bed)",
        vol: 0.85,
        fadeIn: 6.0,
        fadeOut: 5.0,
        duty: 70,       // 70% of time audible
        cycle: 90       // 90s total cycle (63s play, 27s silence)
      },
      minors: [
        {
          id: 'minor_alien_vib',
          clip: 'pixabay-alien-exoplanetary-vibration-f-290898',
          name: 'Alien Exoplanetary Vibration',
          vol: 0.65,
          fadeIn: 5.0,
          fadeOut: 4.0,
          lockedToMajor: true,
          chance: 80,
          every: 45
        },
        {
          id: 'minor_relic_bed',
          clip: 'adobe-drone-production-element-imaging-alien-bed-01',
          name: 'Extraterrestrial Relic Resonance Bed',
          vol: 0.70,
          fadeIn: 6.0,
          fadeOut: 4.0,
          lockedToMajor: false,
          chance: 75,
          every: 55
        },
        {
          id: 'minor_reactor_hum',
          clip: 'adobe-drone-production-element-imaging-flange-low-tones-electrical-hum-01',
          name: 'Flanged Plasma Reactor Harmonic Hum',
          vol: 0.68,
          fadeIn: 5.0,
          fadeOut: 5.0,
          lockedToMajor: false,
          chance: 70,
          every: 60
        },
        {
          id: 'minor_space_amb',
          clip: 'pixabay-ambient-soundscapes-006-space-303245',
          name: 'Ambient Soundscapes 006 Space Atmosphere',
          vol: 0.75,
          fadeIn: 7.0,
          fadeOut: 5.0,
          lockedToMajor: true,
          chance: 85,
          every: 50
        }
      ]
    },
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_geiger',
          clip: 'pixabay-sci-fi-geiger-mono-222759',
          name: 'Sci-Fi Geiger Counter (Radiation Detector)',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0,
          every: 10,
          jitter: 3
        },
        {
          id: 'env_wind',
          clip: 'adobe-ambience-nature-field-windy-02',
          name: 'Wasteland Prairie Gale Wind Bed',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0,
          every: 15,
          jitter: 5
        },
        {
          id: 'env_toxic_lake',
          clip: 'adobe-ambience-ocean-shore-01',
          name: 'Toxic Terminal Lake Wash & Surf',
          vol: 0.65,
          continuous: true,
          stackable: true,
          fadeIn: 4.0,
          fadeOut: 4.0,
          every: 12,
          jitter: 4
        },
        {
          id: 'env_highlands_cascade',
          clip: 'mixkit-calm-thunderstorm-jungle-2415',
          name: 'SW Highlands Rain Wall & Cascade Roar',
          vol: 0.68,
          continuous: false,
          stackable: true,
          fadeIn: 5.0,
          fadeOut: 5.0,
          every: 25,
          jitter: 6
        },
        {
          id: 'env_pneumatic_vent',
          clip: 'adobe-industry-tool-air-compressor-blow-air-quick-01',
          name: 'Pneumatic Pressure Relief Valve & Servo Vent',
          vol: 0.72,
          continuous: false,
          stackable: false,
          fadeIn: 0.1,
          fadeOut: 1.0,
          every: 8,
          jitter: 3
        }
      ]
    },
    stings: [
      {
        id: 'sting_alien_talk',
        clip: 'pixabay-alien-talking-312011',
        name: 'Alien Talking (Extraterrestrial Vocalizations)',
        vol: 0.85,
        interval: 300,
        jitterPct: 40,
        chance: 90,
        pitch: 0,
        pitchVar: 3.0,
        pan: 0,
        panVar: 0.7
      },
      {
        id: 'sting_robo_menace',
        clip: 'pixabay-robo-alien-menace_cybernetic-alien-creature_fnx-sound-28',
        name: 'Robo Alien Menace Cybernetic Creature',
        vol: 0.80,
        interval: 420,
        jitterPct: 50,
        chance: 80,
        pitch: -2,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.5
      },
      {
        id: 'sting_deep_sea',
        clip: 'pixabay-studio-deep-sea-alien-sound-487681',
        name: 'Studio Deep Sea Alien Sound',
        vol: 0.75,
        interval: 270,
        jitterPct: 35,
        chance: 85,
        pitch: 1,
        pitchVar: 2.5,
        pan: 0,
        panVar: 0.6
      },
      {
        id: 'sting_war_horn',
        clip: 'sfxmint-war-horn-02',
        name: 'Distant Solitary Ancient Horn Echo',
        vol: 0.82,
        interval: 240,
        jitterPct: 30,
        chance: 85,
        pitch: -1,
        pitchVar: 1.5,
        pan: 0,
        panVar: 0.4
      },
      {
        id: 'sting_beast_screech',
        clip: 'adobe-horror-beast-screech-01',
        name: 'Valley Mutant Predator Screech',
        vol: 0.65,
        interval: 360,
        jitterPct: 45,
        chance: 75,
        pitch: 2,
        pitchVar: 3.0,
        pan: 0,
        panVar: 0.8
      }
    ],
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.25,
      envVol: 0.35,
      holdTail: 5.0,
      dangerTracks: [
        {
          id: 'danger_tribal',
          clip: 'pixabay-rhythmic-tribal-groove-by-alien-i-trust-125_bpm-275682',
          name: 'Rhythmic Tribal Groove (Danger)',
          vol: 0.85,
          fadeIn: 3.0,
          fadeOut: 3.0
        },
        {
          id: 'danger_taiko',
          clip: 'sfxmint-taiko-drum-02',
          name: 'Pounding Rhythm Taiko Drum 02',
          vol: 0.90,
          fadeIn: 2.0,
          fadeOut: 3.0
        },
        {
          id: 'danger_signal',
          clip: 'pixabay-cosmic-signal-351588',
          name: 'Cosmic Signal Pulse Lead',
          vol: 0.82,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_drums',
          clip: 'mixkit-cinematic-ancient-drums-heartbeat-487',
          name: 'Cinematic Ancient Drums Heartbeat (Full Combat)',
          vol: 0.95,
          fadeIn: 2.0,
          fadeOut: 3.0
        },
        {
          id: 'combat_war_thunder',
          clip: 'pixabay-ancient-war-drums-thunder-groove',
          name: 'Ancient War Drums Thunder Groove',
          vol: 0.92,
          fadeIn: 2.0,
          fadeOut: 3.0
        }
      ]
    }
  },

  'iziz': {
    id: 'soundtrack-iziz',
    region: 'iziz',
    name: "Iziz Arcology (Citadel Ruins & Gale)",
    masterVol: 0.9,
    bed: {
      major: {
        clip: 'pixabay-4th-dimension-63571',
        vol: 0.80,
        fadeIn: 7.0,
        fadeOut: 5.0,
        duty: 65,
        cycle: 100
      },
      minors: [
        {
          id: 'minor_arc_hum',
          clip: 'adobe-drone-production-element-imaging-flange-low-tones-electrical-hum-01',
          name: 'Arcology Reactor Flange Low Hum',
          vol: 0.70,
          fadeIn: 4.0,
          fadeOut: 4.0,
          lockedToMajor: true,
          chance: 85,
          every: 40
        }
      ]
    },
    env: {
      duckVol: 0.45,
      tracks: [
        {
          id: 'env_iziz_wind',
          clip: 'adobe-ambience-nature-field-windy-02',
          name: 'High Altitude Arcology Gale Wind',
          vol: 0.75,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0,
          every: 10,
          jitter: 3
        }
      ]
    },
    stings: [
      {
        id: 'sting_iziz_horn',
        clip: 'sfxmint-war-horn-02',
        name: 'Distant Citadel Alarm Horn',
        vol: 0.85,
        interval: 320,
        jitterPct: 45,
        chance: 90,
        pitch: 0,
        pitchVar: 1.5,
        pan: 0,
        panVar: 0.5
      }
    ],
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.25,
      envVol: 0.35,
      holdTail: 6.0,
      dangerTracks: [
        {
          id: 'danger_iziz',
          clip: 'pixabay-rhythmic-tribal-groove-by-alien-i-trust-125_bpm-275682',
          name: 'Arcology Intruder Alert Rhythms',
          vol: 0.85,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_iziz',
          clip: 'mixkit-cinematic-ancient-drums-heartbeat-487',
          name: 'Full Arcology Security Defense Drums',
          vol: 0.95,
          fadeIn: 2.0,
          fadeOut: 3.0
        }
      ]
    }
  },

  'hyperjungle': {
    id: 'soundtrack-hyperjungle',
    region: 'hyperjungle',
    name: 'Hyperjungle Canopy (60s Loop & Tribal Cadence)',
    masterVol: 0.9,
    bpm: 110,
    meter: 4,
    quantize: 'bar',
    transitions: {
      riserClip: 'adobe-production-element-title-transition-swell-02',
      riserLeadTime: 1.5,
      hitClip: 'adobe-production-element-title-transition-metallic-blast-01',
      tailClip: 'adobe-production-element-title-transition-spin-down-descend-01',
      vol: 0.90,
      autoOnCombat: true,
      autoOnXfade: true,
      filterSweep: true
    },
    bed: {
      major: {
        clip: 'music-hyperjungle-sound-board-loop-60s',
        name: 'Hyperjungle Biosphere Ambience Bed (60s Loop)',
        vol: 0.85,
        fadeIn: 6.0,
        fadeOut: 5.0,
        duty: 75,
        cycle: 80
      },
      minors: []
    },
    env: {
      duckVol: 0.35,
      tracks: [
        {
          id: 'env_monsoon',
          clip: 'mixkit-calm-thunderstorm-jungle-2415',
          name: 'Canopy Monsoon & Thunder Roar',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0,
          every: 10,
          jitter: 2
        }
      ]
    },
    stings: [
      {
        id: 'sting_birds',
        clip: 'fs-423711',
        name: 'Tropical Birds & Coqui Frog Chorus',
        vol: 0.80,
        interval: 240,
        jitterPct: 30,
        chance: 95,
        pitch: 0,
        pitchVar: 2.0,
        pan: 0,
        panVar: 0.8
      }
    ],
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.20,
      envVol: 0.30,
      holdTail: 5.0,
      dangerTracks: [
        {
          id: 'danger_hj',
          clip: 'pixabay-rhythmic-tribal-groove-by-alien-i-trust-125_bpm-275682',
          name: 'Jungle Stalker Skirmish',
          vol: 0.85,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_hj',
          clip: 'mixkit-cinematic-ancient-drums-heartbeat-487',
          name: 'Apex Predator Battle Drums',
          vol: 0.95,
          fadeIn: 2.0,
          fadeOut: 3.0
        }
      ]
    }
  },

  'savannah': {
    id: 'soundtrack-savannah',
    region: 'savannah',
    name: 'Great Savannah (Wilds & Gale Winds)',
    masterVol: 0.9,
    bed: {
      major: {
        clip: 'fs-202876',
        vol: 0.80,
        fadeIn: 5.0,
        fadeOut: 5.0,
        duty: 70,
        cycle: 85
      },
      minors: []
    },
    env: {
      duckVol: 0.40,
      tracks: [
        {
          id: 'env_sav_wind',
          clip: 'adobe-ambience-nature-field-windy-02',
          name: 'Savannah Grassland Wind',
          vol: 0.70,
          continuous: true,
          stackable: true,
          fadeIn: 3.0,
          fadeOut: 3.0,
          every: 12,
          jitter: 4
        }
      ]
    },
    stings: [
      {
        id: 'sting_cricket',
        clip: 'kenney-jingles-pizzi-01',
        name: 'Savannah Shrub Stalkers',
        vol: 0.75,
        interval: 300,
        jitterPct: 40,
        chance: 85,
        pitch: 0,
        pitchVar: 3.0,
        pan: 0,
        panVar: 0.7
      }
    ],
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.25,
      envVol: 0.35,
      holdTail: 5.0,
      dangerTracks: [
        {
          id: 'danger_sav',
          clip: 'pixabay-rhythmic-tribal-groove-by-alien-i-trust-125_bpm-275682',
          name: 'Savannah Outrider Skirmish',
          vol: 0.85,
          fadeIn: 3.0,
          fadeOut: 3.0
        }
      ],
      fullCombatTracks: [
        {
          id: 'combat_sav',
          clip: 'mixkit-cinematic-ancient-drums-heartbeat-487',
          name: 'Savannah Chariot Battle Drums',
          vol: 0.95,
          fadeIn: 2.0,
          fadeOut: 3.0
        }
      ]
    }
  }
};

const LS_ACTIVE_SOUNDTRACK = 'krator_active_soundtrack';

function persistActiveSoundtrack() {
  if (!currentSoundtrack) return;
  try {
    localStorage.setItem(LS_ACTIVE_SOUNDTRACK, JSON.stringify(currentSoundtrack));
  } catch(e) {}
}

let savedSoundtracks = {};
try { savedSoundtracks = JSON.parse(localStorage.getItem(LS_SOUNDTRACKS) || '{}'); } catch(e){}

var currentSoundtrack = null;
try {
  const activeSaved = localStorage.getItem(LS_ACTIVE_SOUNDTRACK);
  if (activeSaved) {
    currentSoundtrack = JSON.parse(activeSaved);
  }
} catch(e) {}
if (!currentSoundtrack) {
  currentSoundtrack = buildCompositeSoundtrack('hyperjungle', 'iziz');
}
ensureCombatTracks(currentSoundtrack.combat);

let stkLive = null;
let stkTimer = null;
let stkStartTime = 0;
let isCrossfading = false;

function stkFeedback(msg) {
  const elMsg = $('stk-dissect-msg');
  if (elMsg) { elMsg.textContent = msg; setTimeout(() => { if (elMsg.textContent === msg) elMsg.textContent = ''; }, 6000); }
  if (typeof smsg === 'function') {
    try { smsg(msg); } catch(e) {}
  }
}

const PRESET_SCENES = [
  {
    id: 'preset_ancients_valley',
    name: "Ancient's Valley (Relics & Toxic Lake)",
    tracks: [
      { id: 'av1', src: { clip: 'adobe-drone-production-element-imaging-alien-bed-01', name: 'Ancient Relic Resonance Bed' }, mode: 'bed', vol: 0.75 },
      { id: 'av2', src: { clip: 'adobe-ambience-ocean-shore-01', name: 'Terminal Lake Wash & Surf' }, mode: 'bed', vol: 0.65 },
      { id: 'av3', src: { clip: 'adobe-ambience-nature-field-windy-02', name: 'Slump Canyon Wind Bed' }, mode: 'bed', vol: 0.70 },
      { id: 'av4', src: { clip: 'pixabay-sci-fi-geiger-mono-222759', name: 'Sci-Fi Geiger Counter' }, mode: 'events', every: 12, vol: 0.75 },
      { id: 'av5', src: { clip: 'sfxmint-war-horn-02', name: 'Ancient Horn Echo' }, mode: 'events', every: 25, vol: 0.78 },
      { id: 'av6', src: { clip: 'mixkit-calm-thunderstorm-jungle-2415', name: 'SW Highlands Rain Wall & Cascade Roar' }, mode: 'bed', vol: 0.68 },
      { id: 'av7', src: { clip: 'adobe-drone-production-element-imaging-flange-low-tones-electrical-hum-01', name: 'Flanged Arcology Reactor Hum' }, mode: 'bed', vol: 0.72 },
      { id: 'av8', src: { clip: 'adobe-horror-beast-screech-01', name: 'Valley Mutant Predator Screech' }, mode: 'events', every: 20, vol: 0.65 }
    ]
  },
  {
    id: 'preset_hyperjungle_savannah',
    name: "Hyperjungle ⟷ Savannah Crossfade",
    tracks: [
      { id: 'hj1', src: { clip: 'pixabay-rainforest-33441', name: 'Rainforest Canopy Ambience Bed' }, mode: 'bed', vol: 0.85 },
      { id: 'hj2', src: { clip: 'fs-423711', name: 'Tropical Birds & Coqui Wildlife' }, mode: 'events', every: 7, vol: 0.75 },
      { id: 'sav1', src: { clip: 'fs-202876', name: 'African Savannah Gale Wind Bed' }, mode: 'bed', vol: 0.80 },
      { id: 'sav2', src: { clip: 'kenney-jingles-pizzi-01', name: 'Savannah Shrub Stalkers' }, mode: 'events', every: 9, vol: 0.70 }
    ]
  },
  {
    id: 'preset_iziz_arcology',
    name: "Iziz Arcology (High-Tech & Industrial Drones)",
    tracks: [
      { id: 'iz1', src: { clip: 'adobe-drone-production-element-imaging-flange-low-tones-electrical-hum-01', name: 'Arcology Reactor Hum' }, mode: 'bed', vol: 0.80 },
      { id: 'iz2', src: { clip: 'adobe-industry-tool-air-compressor-blow-air-quick-01', name: 'Pneumatic Vent Relief Valve' }, mode: 'events', every: 10, vol: 0.75 },
      { id: 'iz3', src: { clip: 'pixabay-alien-talking-312011', name: 'Extraterrestrial Transmission' }, mode: 'events', every: 18, vol: 0.70 }
    ]
  }
];

function dissectSceneIntoSoundtrack(sc) {
  if (!sc || !Array.isArray(sc.tracks) || !sc.tracks.length) return null;
  const regId = slug(sc.name || 'custom_region');
  const stk = {
    id: 'soundtrack-' + regId,
    region: regId,
    name: (sc.name ? sc.name + ' (Soundtrack)' : 'Imported Region Soundtrack'),
    masterVol: sc.master != null ? sc.master : 0.9,
    bed: {
      major: { clip: null, vol: 0.85, fadeIn: 6.0, fadeOut: 5.0, duty: 70, cycle: 90 },
      minors: []
    },
    env: {
      duckVol: 0.40,
      tracks: []
    },
    stings: [],
    combat: {
      intensity: 0,
      layerProgression: true,
      bedVol: 0.25,
      envVol: 0.35,
      holdTail: 5.0,
      dangerTracks: [
        { id: uid(), clip: 'pixabay-rhythmic-tribal-groove-by-alien-i-trust-125_bpm-275682', name: 'Danger Skirmish Lead', vol: 0.85, fadeIn: 3.0, fadeOut: 3.0 }
      ],
      fullCombatTracks: [
        { id: uid(), clip: 'mixkit-cinematic-ancient-drums-heartbeat-487', name: 'Full Combat Battle Drums', vol: 0.95, fadeIn: 2.0, fadeOut: 3.0 }
      ]
    }
  };

  let assignedMajor = false;

  sc.tracks.forEach(tr => {
    const cid = tr.src && tr.src.clip;
    if (!cid) return;
    const meta = CLIPS[cid] || DATA.clips.find(c => c.id === cid) || {};
    const cat = meta.category || '';
    const tags = meta.tags || [];
    const isMusic = cat.startsWith('music.') || tags.some(t => ['music', 'melody', 'pad', 'flute', 'drone', 'chords', 'harp', 'theme'].includes(t));
    const isCombat = cat === 'music.combat' || tags.some(t => ['combat', 'battle', 'war', 'drums'].includes(t));
    const isEnv = cat === 'amb.bed' || cat === 'amb.element' || tags.some(t => ['rain', 'wind', 'jungle', 'ocean', 'water', 'cricket', 'swamp', 'river', 'atmosphere'].includes(t));

    if (isCombat) {
      if (!stk.combat.dangerTracks.length) {
        stk.combat.dangerTracks.push({ id: uid(), clip: cid, name: tr.src.name || meta.title || cid, vol: tr.vol || 0.85, fadeIn: 3, fadeOut: 3 });
      } else {
        stk.combat.fullCombatTracks.push({ id: uid(), clip: cid, name: tr.src.name || meta.title || cid, vol: tr.vol || 0.95, fadeIn: 2, fadeOut: 3 });
      }
      return;
    }

    if (tr.mode === 'bed' || isMusic) {
      if (!assignedMajor && (isMusic || cat.startsWith('music.'))) {
        stk.bed.major.clip = cid;
        stk.bed.major.vol = tr.vol || 0.85;
        assignedMajor = true;
      } else if (!assignedMajor) {
        stk.bed.major.clip = cid;
        stk.bed.major.vol = tr.vol || 0.85;
        assignedMajor = true;
      } else {
        stk.bed.minors.push({
          id: uid(),
          clip: cid,
          name: tr.src.name || meta.title || cid,
          vol: tr.vol || 0.65,
          fadeIn: tr.fadeIn || 4.0,
          fadeOut: tr.fadeOut || 3.0,
          lockedToMajor: true,
          chance: 80,
          every: 45
        });
      }
      return;
    }

    if (isEnv) {
      stk.env.tracks.push({
        id: uid(),
        clip: cid,
        name: tr.src.name || meta.title || cid,
        vol: tr.vol || 0.70,
        continuous: tr.mode === 'bed',
        stackable: true,
        fadeIn: 3.0,
        fadeOut: 3.0,
        dur: 15,
        every: tr.every || 45
      });
      return;
    }

    // Episodic Sting
    stk.stings.push({
      id: uid(),
      clip: cid,
      name: tr.src.name || meta.title || cid,
      vol: tr.vol || 0.80,
      interval: Math.max(120, (tr.every || 60) * 4),
      jitterPct: 40,
      chance: tr.chance || 85
    });
  });

  return stk;
}

function syncSavedScenesDropdown() {
  const sel = $('stk-saved-scenes-sel');
  if (!sel) return;
  sel.innerHTML = '';

  const defaultOpt = document.createElement('option');
  defaultOpt.value = '';
  defaultOpt.textContent = '-- Choose Soundscape to Dissect --';
  sel.appendChild(defaultOpt);

  // 1. Active Soundscape from Scene Tab (if available)
  if (typeof scene !== 'undefined' && scene && Array.isArray(scene.tracks) && scene.tracks.length) {
    const grpActive = document.createElement('optgroup');
    grpActive.label = 'Active Soundscape (Scene Tab)';
    const opt = document.createElement('option');
    opt.value = '__active_scene__';
    opt.textContent = 'Active: ' + (scene.name || 'Untitled Soundscape') + ' (' + scene.tracks.length + ' tracks)';
    grpActive.appendChild(opt);
    sel.appendChild(grpActive);
  }

  // 2. Built-in Demo Soundscapes
  const grpPresets = document.createElement('optgroup');
  grpPresets.label = 'Built-in Demo Soundscapes';
  PRESET_SCENES.forEach(ps => {
    const opt = document.createElement('option');
    opt.value = ps.id;
    opt.textContent = ps.name + ' (' + ps.tracks.length + ' tracks)';
    grpPresets.appendChild(opt);
  });
  sel.appendChild(grpPresets);

  // 3. User Saved Soundscapes (Cloud or LocalStorage)
  const userList = [...(typeof savedScenes !== 'undefined' && savedScenes ? savedScenes : []), ...(typeof localScenes !== 'undefined' && localScenes ? localScenes : [])];
  if (userList.length) {
    const grpUser = document.createElement('optgroup');
    grpUser.label = 'User Saved Soundscapes';
    userList.forEach(s => {
      const sc = s.m || s;
      const opt = document.createElement('option');
      opt.value = s.id || ('user_' + Math.random());
      opt.textContent = (sc.name || s.id || 'Untitled soundscape') + ' (' + (sc.tracks ? sc.tracks.length : 0) + ' tracks)';
      grpUser.appendChild(opt);
    });
    sel.appendChild(grpUser);
  }
}

if ($('stk-saved-scenes-sel')) {
  $('stk-saved-scenes-sel').onfocus = syncSavedScenesDropdown;
  $('stk-saved-scenes-sel').onmousedown = () => {
    if ($('stk-saved-scenes-sel').options.length <= 1) syncSavedScenesDropdown();
  };
}

/* ---------- REAL-TIME AUDIO PLAYBACK ENGINE ---------- */

async function playSoundtrack(stk = currentSoundtrack) {
  stopSoundtrack();
  ensureSoundtrackDefaults(stk);

  const ac = audioCtx();
  const G = {
    c: ac,
    stk: stk,
    masterGain: ac.createGain(),
    crossfadeA: ac.createGain(),
    crossfadeAFilter: ac.createBiquadFilter(),
    crossfadeB: ac.createGain(),
    crossfadeBFilter: ac.createBiquadFilter(),
    busBed: ac.createGain(),
    busBedFilter: ac.createBiquadFilter(),
    busEnv: ac.createGain(),
    busEnvDuck: ac.createGain(),
    busStings: ac.createGain(),
    busCombat: ac.createGain(),
    busTransitions: ac.createGain(),
    busCombatDanger: null,
    busCombatFull: null,
    majorSource: null,
    majorGain: null,
    nodes: [],
    t0: ac.currentTime,
    bpm: stk.bpm || 120,
    meter: stk.meter || 4,
    quantize: stk.quantize || 'bar',
    beatDur: 60 / Math.max(20, stk.bpm || 120),
    barDur: (60 / Math.max(20, stk.bpm || 120)) * Math.max(1, stk.meter || 4),
    majorPhase: 'silence',
    majorPhaseStart: ac.currentTime,
    combatState: stk.combat.intensity || 0,
    combatHoldEnd: 0,
    stingsTimers: {},
    errors: []
  };

  G.masterGain.gain.setValueAtTime(stk.masterVol || 0.9, ac.currentTime);
  G.masterGain.connect(ac.destination);

  // Equal-Power Crossfade Filters
  G.crossfadeAFilter.type = 'lowpass';
  G.crossfadeAFilter.frequency.setValueAtTime(20000, ac.currentTime);
  G.crossfadeAFilter.Q.setValueAtTime(1.5, ac.currentTime);
  G.crossfadeA.gain.setValueAtTime(1.0, ac.currentTime);
  G.crossfadeA.connect(G.crossfadeAFilter);
  G.crossfadeAFilter.connect(G.masterGain);

  G.crossfadeBFilter.type = 'lowpass';
  G.crossfadeBFilter.frequency.setValueAtTime(20000, ac.currentTime);
  G.crossfadeBFilter.Q.setValueAtTime(1.5, ac.currentTime);
  G.crossfadeB.gain.setValueAtTime(0.0, ac.currentTime);
  G.crossfadeB.connect(G.crossfadeBFilter);
  G.crossfadeBFilter.connect(G.masterGain);

  // Bus Bed with spectral ducking filter (clears space for combat drums)
  G.busBedFilter.type = 'lowpass';
  G.busBedFilter.frequency.setValueAtTime(20000, ac.currentTime);
  G.busBedFilter.Q.setValueAtTime(1.8, ac.currentTime);
  G.busBed.connect(G.busBedFilter);
  G.busBedFilter.connect(G.crossfadeA);

  G.busEnvDuck.connect(G.busEnv);
  G.busEnv.connect(G.crossfadeA);
  G.busStings.connect(G.crossfadeA);
  G.busCombat.connect(G.crossfadeA);

  // Transitions bus wired directly to master
  G.busTransitions.gain.setValueAtTime((stk.transitions && stk.transitions.vol != null) ? stk.transitions.vol : 0.90, ac.currentTime);
  G.busTransitions.connect(G.masterGain);

  // Environmental and Stinger Reverb Convolver
  try {
    G.verbConvolver = ac.createConvolver();
    G.verbConvolver.buffer = impulse(ac, (typeof scene !== 'undefined' && scene.space) ? scene.space : 2.5, 7);
    G.verbConvolver.connect(G.crossfadeA);
    G.nodes.push(G.verbConvolver);
  } catch(e) {}

  // 1. Setup Major Bed loop
  if (stk.bed.major && stk.bed.major.clip) {
    try {
      const mb = stk.bed.major;
      const meta = getClipOrCutMeta(mb.clip);
      const fx = getTrackEffectiveFx(mb);
      let buf = await decode(mb.clip);
      if (fx.isRev && typeof reversed === 'function') buf = reversed(buf);

      let shifter = null;
      if (Math.abs(fx.pitch) > 0.01 && typeof ensureWorklet === 'function' && typeof makeShifter === 'function') {
        try {
          if (await ensureWorklet(ac)) shifter = makeShifter(ac, fx.pitch);
        } catch(e) {}
      }

      const g = ac.createGain();
      g.gain.setValueAtTime(0, ac.currentTime);

      let introBuf = null;
      if (mb.introClip) {
        try { introBuf = await decode(mb.introClip); } catch(e) {}
      }

      const hasInternalLoop = (mb.loopStart != null && mb.loopStart > 0) || (mb.loopEnd != null && mb.loopEnd > 0 && mb.loopEnd < buf.duration);
      const src = ac.createBufferSource();

      if (hasInternalLoop) {
        src.buffer = buf;
        src.loop = true;
        src.loopStart = mb.loopStart || 0;
        src.loopEnd = (mb.loopEnd && mb.loopEnd > (mb.loopStart || 0)) ? mb.loopEnd : buf.duration;
      } else {
        const isTight = (meta && meta.isCut) || (buf.duration < 15.0);
        const xfDur = isTight ? 0.02 : 2.0;
        src.buffer = loopable(buf, xfDur);
        src.loop = true;
      }

      if (shifter) {
        src.playbackRate.value = fx.speed;
      } else {
        src.playbackRate.value = fx.speed * Math.pow(2, fx.pitch / 12);
      }

      let lastNode = src;
      if (shifter) {
        lastNode.connect(shifter);
        lastNode = shifter;
        G.nodes.push(shifter);
      }
      lastNode.connect(g);
      g.connect(G.busBed);

      const now = ac.currentTime;
      if (introBuf) {
        const introSrc = ac.createBufferSource();
        introSrc.buffer = introBuf;
        introSrc.playbackRate.value = fx.speed;
        introSrc.connect(g);
        introSrc.start(now);
        const effIntroDur = introBuf.duration / Math.max(0.1, fx.speed);
        src.start(now + effIntroDur, mb.loopStart || 0);
        G.nodes.push(introSrc);
      } else {
        src.start(now, 0);
      }

      G.majorSource = src;
      G.majorGain = g;
      mb.__nodeSrc = src;
      mb.__nodeShifter = shifter;
      mb.__nodeGain = g;
      G.nodes.push(src, g);
    } catch(e) { G.errors.push('Major bed: ' + e.message); }
  }

  // 2. Setup Minor Beds loops
  if (stk.bed.minors && stk.bed.minors.length) {
    for (const m of stk.bed.minors) {
      if (!m.clip) continue;
      try {
        const meta = getClipOrCutMeta(m.clip);
        const fx = getTrackEffectiveFx(m);
        let buf = await decode(m.clip);
        if (fx.isRev && typeof reversed === 'function') buf = reversed(buf);

        let shifter = null;
        if (Math.abs(fx.pitch) > 0.01 && typeof ensureWorklet === 'function' && typeof makeShifter === 'function') {
          try {
            if (await ensureWorklet(ac)) shifter = makeShifter(ac, fx.pitch);
          } catch(e) {}
        }

        const g = ac.createGain();
        g.gain.setValueAtTime(0, ac.currentTime);

        let introBuf = null;
        if (m.introClip) {
          try { introBuf = await decode(m.introClip); } catch(e) {}
        }

        const hasInternalLoop = (m.loopStart != null && m.loopStart > 0) || (m.loopEnd != null && m.loopEnd > 0 && m.loopEnd < buf.duration);
        const src = ac.createBufferSource();

        if (hasInternalLoop) {
          src.buffer = buf;
          src.loop = true;
          src.loopStart = m.loopStart || 0;
          src.loopEnd = (m.loopEnd && m.loopEnd > (m.loopStart || 0)) ? m.loopEnd : buf.duration;
        } else {
          const isTight = (meta && meta.isCut) || (buf.duration < 15.0);
          const xfDur = isTight ? 0.02 : 2.0;
          src.buffer = loopable(buf, xfDur);
          src.loop = true;
        }

        if (shifter) {
          src.playbackRate.value = fx.speed;
        } else {
          src.playbackRate.value = fx.speed * Math.pow(2, fx.pitch / 12);
        }

        let lastNode = src;
        if (shifter) {
          lastNode.connect(shifter);
          lastNode = shifter;
          G.nodes.push(shifter);
        }
        lastNode.connect(g);
        g.connect(G.busBed);

        const now = ac.currentTime;
        if (introBuf) {
          const introSrc = ac.createBufferSource();
          introSrc.buffer = introBuf;
          introSrc.playbackRate.value = fx.speed;
          introSrc.connect(g);
          introSrc.start(now);
          const effIntroDur = introBuf.duration / Math.max(0.1, fx.speed);
          src.start(now + effIntroDur, m.loopStart || 0);
          G.nodes.push(introSrc);
        } else {
          src.start(now, 0);
        }

        m.__nodeGain = g;
        m.__nodeSrc = src;
        m.__nodeShifter = shifter;
        G.nodes.push(src, g);
      } catch(e) { G.errors.push('Minor bed: ' + e.message); }
    }
  }

  // 3. Setup Environmental Loops
  if (stk.env && stk.env.tracks && stk.env.tracks.length) {
    for (const ev of stk.env.tracks) {
      if (!ev.clip) continue;
      try {
        const fx = getTrackEffectiveFx(ev);
        let buf = await decode(ev.clip);
        if (fx.isRev && typeof reversed === 'function') buf = reversed(buf);
        const src = ac.createBufferSource();
        src.buffer = loopable(buf, 2.0);
        src.loop = true;

        let shifter = null;
        if (Math.abs(fx.pitch) > 0.01 && typeof ensureWorklet === 'function' && typeof makeShifter === 'function') {
          try {
            if (await ensureWorklet(ac)) shifter = makeShifter(ac, fx.pitch);
          } catch(e) {}
        }
        if (shifter) {
          src.playbackRate.value = fx.speed;
        } else {
          src.playbackRate.value = fx.speed * Math.pow(2, fx.pitch / 12);
        }

        const g = ac.createGain();
        const eFin = Math.max(0.1, ev.fadeIn != null ? ev.fadeIn : 3.0);
        g.gain.setValueAtTime(0, ac.currentTime);
        if (ev.continuous) {
          g.gain.linearRampToValueAtTime(ev.vol || 0.7, ac.currentTime + eFin);
        }

        let lastNode = src;
        if (shifter) {
          lastNode.connect(shifter);
          lastNode = shifter;
          G.nodes.push(shifter);
        }
        lastNode.connect(g);
        g.connect(G.busEnvDuck);
        src.start(0);
        ev.__nodeGain = g;
        G.nodes.push(src, g);
      } catch(e) { G.errors.push('Env track: ' + e.message); }
    }
  }

  // 4. Setup Combat Multi-Track Loops & Busses
  if (stk.combat) {
    G.busCombatDanger = ac.createGain();
    G.busCombatDanger.gain.setValueAtTime(0, ac.currentTime);
    G.busCombatDanger.connect(G.busCombat);

    G.busCombatFull = ac.createGain();
    G.busCombatFull.gain.setValueAtTime(0, ac.currentTime);
    G.busCombatFull.connect(G.busCombat);

    G.nodes.push(G.busCombatDanger, G.busCombatFull);

    // Setup Danger tracks
    for (const tr of stk.combat.dangerTracks) {
      if (!tr.clip) continue;
      try {
        const meta = getClipOrCutMeta(tr.clip);
        const fx = getTrackEffectiveFx(tr);
        let buf = await decode(tr.clip);
        if (fx.isRev && typeof reversed === 'function') buf = reversed(buf);

        let shifter = null;
        if (Math.abs(fx.pitch) > 0.01 && typeof ensureWorklet === 'function' && typeof makeShifter === 'function') {
          try {
            if (await ensureWorklet(ac)) shifter = makeShifter(ac, fx.pitch);
          } catch(e) {}
        }

        const g = ac.createGain();
        g.gain.setValueAtTime(tr.vol != null ? tr.vol : 0.85, ac.currentTime);

        let introBuf = null;
        if (tr.introClip) {
          try { introBuf = await decode(tr.introClip); } catch(e) {}
        }

        const hasInternalLoop = (tr.loopStart != null && tr.loopStart > 0) || (tr.loopEnd != null && tr.loopEnd > 0 && tr.loopEnd < buf.duration);
        const src = ac.createBufferSource();

        if (hasInternalLoop) {
          src.buffer = buf;
          src.loop = true;
          src.loopStart = tr.loopStart || 0;
          src.loopEnd = (tr.loopEnd && tr.loopEnd > (tr.loopStart || 0)) ? tr.loopEnd : buf.duration;
        } else {
          const isTight = (meta && meta.isCut) || (buf.duration < 15.0);
          const xfDur = tr.xf != null ? tr.xf : (isTight ? 0.02 : 2.0);
          src.buffer = (xfDur > 0.005) ? loopable(buf, xfDur) : buf;
          src.loop = true;
        }

        if (shifter) {
          src.playbackRate.value = fx.speed;
        } else {
          src.playbackRate.value = fx.speed * Math.pow(2, fx.pitch / 12);
        }

        let lastNode = src;
        if (shifter) {
          lastNode.connect(shifter);
          lastNode = shifter;
          G.nodes.push(shifter);
        }
        lastNode.connect(g);
        g.connect(G.busCombatDanger);

        const now = ac.currentTime;
        if (introBuf) {
          const introSrc = ac.createBufferSource();
          introSrc.buffer = introBuf;
          introSrc.playbackRate.value = fx.speed;
          introSrc.connect(g);
          introSrc.start(now);
          const effIntroDur = introBuf.duration / Math.max(0.1, fx.speed);
          src.start(now + effIntroDur, tr.loopStart || 0);
          G.nodes.push(introSrc);
        } else {
          src.start(now, 0);
        }

        tr.__nodeSrc = src;
        tr.__nodeGain = g;
        tr.__nodeShifter = shifter;
        G.nodes.push(src, g);
      } catch(e) { G.errors.push('Danger track (' + tr.clip + '): ' + e.message); }
    }

    // Setup Full Combat tracks
    for (const tr of stk.combat.fullCombatTracks) {
      if (!tr.clip) continue;
      try {
        const meta = getClipOrCutMeta(tr.clip);
        const fx = getTrackEffectiveFx(tr);
        let buf = await decode(tr.clip);
        if (fx.isRev && typeof reversed === 'function') buf = reversed(buf);

        let shifter = null;
        if (Math.abs(fx.pitch) > 0.01 && typeof ensureWorklet === 'function' && typeof makeShifter === 'function') {
          try {
            if (await ensureWorklet(ac)) shifter = makeShifter(ac, fx.pitch);
          } catch(e) {}
        }

        const g = ac.createGain();
        g.gain.setValueAtTime(tr.vol != null ? tr.vol : 0.95, ac.currentTime);

        let introBuf = null;
        if (tr.introClip) {
          try { introBuf = await decode(tr.introClip); } catch(e) {}
        }

        const hasInternalLoop = (tr.loopStart != null && tr.loopStart > 0) || (tr.loopEnd != null && tr.loopEnd > 0 && tr.loopEnd < buf.duration);
        const src = ac.createBufferSource();

        if (hasInternalLoop) {
          src.buffer = buf;
          src.loop = true;
          src.loopStart = tr.loopStart || 0;
          src.loopEnd = (tr.loopEnd && tr.loopEnd > (tr.loopStart || 0)) ? tr.loopEnd : buf.duration;
        } else {
          const isTight = (meta && meta.isCut) || (buf.duration < 15.0);
          const xfDur = tr.xf != null ? tr.xf : (isTight ? 0.02 : 2.0);
          src.buffer = (xfDur > 0.005) ? loopable(buf, xfDur) : buf;
          src.loop = true;
        }

        if (shifter) {
          src.playbackRate.value = fx.speed;
        } else {
          src.playbackRate.value = fx.speed * Math.pow(2, fx.pitch / 12);
        }

        let lastNode = src;
        if (shifter) {
          lastNode.connect(shifter);
          lastNode = shifter;
          G.nodes.push(shifter);
        }
        lastNode.connect(g);
        g.connect(G.busCombatFull);

        const now = ac.currentTime;
        if (introBuf) {
          const introSrc = ac.createBufferSource();
          introSrc.buffer = introBuf;
          introSrc.playbackRate.value = fx.speed;
          introSrc.connect(g);
          introSrc.start(now);
          const effIntroDur = introBuf.duration / Math.max(0.1, fx.speed);
          src.start(now + effIntroDur, tr.loopStart || 0);
          G.nodes.push(introSrc);
        } else {
          src.start(now, 0);
        }

        tr.__nodeSrc = src;
        tr.__nodeGain = g;
        tr.__nodeShifter = shifter;
        G.nodes.push(src, g);
      } catch(e) { G.errors.push('Combat full (' + tr.clip + '): ' + e.message); }
    }
  }

  // 5. Initialize Stings Timers
  if (stk.stings && stk.stings.length) {
    stk.stings.forEach(stg => {
      const intervalSec = Math.max(10, (stg.interval || 300));
      G.stingsTimers[stg.id] = ac.currentTime + (intervalSec * (0.3 + 0.7 * Math.random()));
    });
  }

  stkLive = G;
  stkStartTime = Date.now();
  $('stk-play-btn').textContent = '⏹ Stop Soundtrack';
  $('stk-hud-badge').className = 'music-badge ambient';
  $('stk-hud-badge').textContent = 'AUDITIONING';
  $('stk-hud-title').textContent = stk.name || 'Regional Soundtrack Active';

  if (stkTimer) clearInterval(stkTimer);
  stkTimer = setInterval(stkEngineTick, 100);
  stkEngineTick();

  if (G.errors.length) {
    console.warn('Soundtrack start warnings:', G.errors);
  }
}

function stopSoundtrack() {
  if (stkTimer) { clearInterval(stkTimer); stkTimer = null; }
  if (stkLive) {
    try {
      stkLive.nodes.forEach(n => {
        try { if (n.stop) n.stop(); } catch(e){}
        try { if (n.disconnect) n.disconnect(); } catch(e){}
      });
    } catch(e){}
    stkLive = null;
  }
  $('stk-play-btn').textContent = '▶ Audition Soundtrack';
  $('stk-hud-badge').className = 'music-badge silence';
  $('stk-hud-badge').textContent = 'IDLE';
  if ($('stk-clock')) $('stk-clock').textContent = 'Elapsed: 00:00 / Long-Play Loop';
  if ($('stk-bed-state-lbl')) $('stk-bed-state-lbl').textContent = 'Ready';
  if ($('stk-bed-meter')) $('stk-bed-meter').style.width = '0%';
}

function stkEngineTick() {
  if (!stkLive) return;
  const G = stkLive, c = G.c, now = c.currentTime;
  const stk = G.stk;

  // 1. Update Elapsed Timer & Visual Beat Metronome
  const elapsedSecs = Math.floor((Date.now() - stkStartTime) / 1000);
  const mm = String(Math.floor(elapsedSecs / 60)).padStart(2, '0');
  const ss = String(elapsedSecs % 60).padStart(2, '0');
  if ($('stk-clock')) $('stk-clock').textContent = 'Elapsed: ' + mm + ':' + ss + ' / Long-Play Loop';

  const beatDur = G.beatDur || 0.5;
  const meter = G.meter || 4;
  const totalBeats = Math.floor((now - G.t0) / beatDur);
  const curBeat = (totalBeats % meter) + 1;
  const curBar = Math.floor(totalBeats / meter) + 1;

  if ($('stk-beat-label')) $('stk-beat-label').textContent = curBar + '.' + curBeat;

  for (let b = 1; b <= 4; b++) {
    const led = $('stk-led-' + b);
    if (!led) continue;
    if (b > meter) {
      led.style.display = 'none';
    } else {
      led.style.display = 'inline-block';
      if (b === curBeat) {
        if (b === 1) {
          led.style.background = '#e6a23c';
          led.style.boxShadow = '0 0 8px #e6a23c';
        } else {
          led.style.background = '#4fa8e8';
          led.style.boxShadow = '0 0 6px #4fa8e8';
        }
      } else {
        led.style.background = '#222';
        led.style.boxShadow = 'none';
      }
    }
  }

  // 2. Combat State & Override Evaluation
  ensureCombatTracks(stk.combat);
  const combatIntensity = stk.combat.intensity || 0;
  if (combatIntensity !== G.combatState) {
    if (combatIntensity === 0 && G.combatState > 0) {
      if (!G.combatHoldEnd) G.combatHoldEnd = now + (stk.combat.holdTail || 5.0);
      if (now < G.combatHoldEnd) {
        if ($('stk-hud-badge')) { $('stk-hud-badge').className = 'music-badge hold'; $('stk-hud-badge').textContent = 'HOLD TAIL'; }
      } else {
        G.combatState = 0;
        G.combatHoldEnd = 0;
        if (G.busCombatDanger) G.busCombatDanger.gain.setTargetAtTime(0, now, 0.5);
        if (G.busCombatFull) G.busCombatFull.gain.setTargetAtTime(0, now, 0.5);
      }
    } else {
      G.combatState = combatIntensity;
      G.combatHoldEnd = 0;
    }
  }

  const inCombat = G.combatState > 0 || (G.combatHoldEnd && now < G.combatHoldEnd);

  if (inCombat) {
    const curLevel = G.combatState || (G.combatHoldEnd ? 1 : 0);
    const additive = stk.combat.layerProgression !== false;

    if (curLevel === 1) {
      if (G.busCombatDanger) G.busCombatDanger.gain.setTargetAtTime(1.0, now, 0.3);
      if (G.busCombatFull) G.busCombatFull.gain.setTargetAtTime(0.0, now, 0.3);
      if ($('stk-hud-badge')) { $('stk-hud-badge').className = 'music-badge combat'; $('stk-hud-badge').textContent = 'DANGER (SKIRMISH)'; }
    } else if (curLevel === 2) {
      if (G.busCombatFull) G.busCombatFull.gain.setTargetAtTime(1.0, now, 0.3);
      if (G.busCombatDanger) G.busCombatDanger.gain.setTargetAtTime(additive ? 1.0 : 0.0, now, 0.3);
      if ($('stk-hud-badge')) { $('stk-hud-badge').className = 'music-badge combat'; $('stk-hud-badge').textContent = additive ? 'FULL COMBAT + DANGER' : 'FULL COMBAT'; }
    }
  } else {
    if (G.busCombatDanger) G.busCombatDanger.gain.setTargetAtTime(0.0, now, 0.5);
    if (G.busCombatFull) G.busCombatFull.gain.setTargetAtTime(0.0, now, 0.5);
  }

  // Combat Ducking Multipliers for Bed & Environment
  const combatBedMult = inCombat ? (stk.combat.bedVol != null ? stk.combat.bedVol : 0.25) : 1.0;
  const combatEnvMult = inCombat ? (stk.combat.envVol != null ? stk.combat.envVol : 0.35) : 1.0;

  // 3. Major Bed Duty Cycle State Machine
  const mb = stk.bed.major;
  const cycle = Math.max(20, mb.cycle || 90);
  const duty = Math.max(10, Math.min(100, mb.duty != null ? mb.duty : 70)) / 100;
  const playDur = cycle * duty;
  const silenceDur = cycle * (1 - duty);
  const fin = Math.min(mb.fadeIn || 6.0, playDur / 2);
  const fout = Math.min(mb.fadeOut || 5.0, playDur / 2);

  const cycleTime = (now - G.t0) % cycle;
  let isMajorActive = false;
  let majorGainVal = 0;

  if (cycleTime < playDur) {
    isMajorActive = true;
    if (cycleTime < fin) {
      majorGainVal = (cycleTime / fin) * (mb.vol || 0.85);
      G.majorPhase = 'fade_in';
      if ($('stk-bed-state-lbl')) $('stk-bed-state-lbl').textContent = (inCombat ? '[Combat Ducked] ' : '') + 'Fading In (' + (fin - cycleTime).toFixed(0) + 's)';
    } else if (cycleTime > playDur - fout) {
      const rem = playDur - cycleTime;
      majorGainVal = (rem / fout) * (mb.vol || 0.85);
      G.majorPhase = 'fade_out';
      if ($('stk-bed-state-lbl')) $('stk-bed-state-lbl').textContent = (inCombat ? '[Combat Ducked] ' : '') + 'Fading Out (' + rem.toFixed(0) + 's)';
    } else {
      majorGainVal = mb.vol || 0.85;
      G.majorPhase = 'playing';
      if ($('stk-bed-state-lbl')) $('stk-bed-state-lbl').textContent = (inCombat ? '[Combat Ducked] ' : '') + 'Major Bed Active (' + (playDur - cycleTime).toFixed(0) + 's left)';
    }
    const duckTarget = (stk.env.duckVol != null ? stk.env.duckVol : 0.40) * combatEnvMult;
    if (G.busEnvDuck) G.busEnvDuck.gain.setTargetAtTime(duckTarget, now, 0.4);
    if ($('stk-env-duck-lbl')) $('stk-env-duck-lbl').textContent = Math.round(duckTarget * 100) + '% ' + (inCombat ? '(Combat Ducked)' : '(Ducked for Bed)');
    if ($('stk-env-meter')) $('stk-env-meter').style.width = Math.round(duckTarget * 100) + '%';
  } else {
    isMajorActive = false;
    majorGainVal = 0;
    const remSilence = cycle - cycleTime;
    const breakElapsed = cycleTime - playDur;
    const purePct = Math.max(0, Math.min(100, mb.silencePurePct != null ? mb.silencePurePct : 0)) / 100;
    const ambDur = silenceDur * (1 - purePct);

    let envTarget = 1.0;
    let phaseName = 'Ambience Breather';

    if (purePct >= 0.98) {
      envTarget = 0.0;
      phaseName = 'Total Silence';
      G.majorPhase = 'pure_silence';
    } else if (purePct <= 0.02) {
      envTarget = 1.0;
      phaseName = 'Ambience Breather';
      G.majorPhase = 'ambience_silence';
    } else {
      if (breakElapsed < ambDur) {
        envTarget = 1.0;
        phaseName = 'Ambience Breather';
        G.majorPhase = 'ambience_silence';
      } else {
        envTarget = 0.0;
        phaseName = 'Total Silence';
        G.majorPhase = 'pure_silence';
      }
    }

    const envSilenceLevel = envTarget * combatEnvMult;
    if (G.busEnvDuck) G.busEnvDuck.gain.setTargetAtTime(envSilenceLevel, now, 0.6);
    if ($('stk-bed-state-lbl')) $('stk-bed-state-lbl').textContent = (inCombat ? '[Combat Ducked] ' : '') + phaseName + ' (' + remSilence.toFixed(0) + 's left)';
    if ($('stk-env-duck-lbl')) $('stk-env-duck-lbl').textContent = Math.round(envSilenceLevel * 100) + '% (' + phaseName + ')';
    if ($('stk-env-meter')) $('stk-env-meter').style.width = Math.round(envSilenceLevel * 100) + '%';
  }

  const finalMajorGain = majorGainVal * combatBedMult;
  if (G.majorGain) G.majorGain.gain.setTargetAtTime(finalMajorGain, now, 0.1);
  if ($('stk-bed-meter')) $('stk-bed-meter').style.width = Math.min(100, Math.round((finalMajorGain / (mb.vol || 0.85)) * 100)) + '%';

  // 4b. Environmental Ambience: Stackable vs Non-Stackable with Fade In/Out
  let nonStackableActive = null;
  (stk.env.tracks || []).forEach(ev => {
    if (ev.stackable === false) {
      if (ev.continuous) {
        nonStackableActive = ev;
      } else {
        const evCycle = Math.max(10, ev.every || 45);
        const evDur = Math.max(3, ev.dur || 15);
        const evPhase = (now - G.t0) % evCycle;
        if (evPhase < evDur) nonStackableActive = ev;
      }
    }
  });

  (stk.env.tracks || []).forEach(ev => {
    if (!ev.__nodeGain) return;
    const eFin = Math.max(0.1, ev.fadeIn != null ? ev.fadeIn : 3.0);
    const eFout = Math.max(0.1, ev.fadeOut != null ? ev.fadeOut : 3.0);
    const targetVol = ev.vol != null ? ev.vol : 0.70;

    if (nonStackableActive) {
      if (ev === nonStackableActive) {
        if (ev.continuous) {
          ev.__nodeGain.gain.setTargetAtTime(targetVol, now, Math.max(0.05, eFin / 3));
        } else {
          const evCycle = Math.max(10, ev.every || 45);
          const evDur = Math.max(3, ev.dur || 15);
          const fin = Math.min(eFin, evDur / 2);
          const fout = Math.min(eFout, evDur / 2);
          const evPhase = (now - G.t0) % evCycle;
          let curGain = 0;
          if (evPhase < evDur) {
            if (evPhase < fin) curGain = (evPhase / fin) * targetVol;
            else if (evPhase > evDur - fout) curGain = ((evDur - evPhase) / fout) * targetVol;
            else curGain = targetVol;
          }
          ev.__nodeGain.gain.setTargetAtTime(curGain, now, 0.1);
        }
      } else {
        ev.__nodeGain.gain.setTargetAtTime(0, now, Math.max(0.05, eFout / 3));
      }
    } else {
      if (ev.continuous) {
        ev.__nodeGain.gain.setTargetAtTime(targetVol, now, Math.max(0.05, eFin / 3));
      } else {
        const evCycle = Math.max(10, ev.every || 45);
        const evDur = Math.max(3, ev.dur || 15);
        const fin = Math.min(eFin, evDur / 2);
        const fout = Math.min(eFout, evDur / 2);
        const evPhase = (now - G.t0) % evCycle;
        let curGain = 0;
        if (evPhase < evDur) {
          if (evPhase < fin) curGain = (evPhase / fin) * targetVol;
          else if (evPhase > evDur - fout) curGain = ((evDur - evPhase) / fout) * targetVol;
          else curGain = targetVol;
        }
        ev.__nodeGain.gain.setTargetAtTime(curGain, now, 0.1);
      }
    }
  });

  // 4. Minor Beds Activation (lockedToMajor & combat ducking check)
  if (stk.bed.minors && stk.bed.minors.length) {
    stk.bed.minors.forEach(m => {
      if (!m.__nodeGain) return;
      if (m.lockedToMajor && !isMajorActive) {
        m.__nodeGain.gain.setTargetAtTime(0, now, 0.5);
      } else {
        const mVol = (m.vol || 0.65) * combatBedMult;
        m.__nodeGain.gain.setTargetAtTime(mVol, now, 0.5);
      }
    });
  }

  // 5. Stings Scheduler (>5 min order)
  let nearestStingRemaining = 99999;
  if (stk.stings && stk.stings.length) {
    stk.stings.forEach(stg => {
      const nextTime = G.stingsTimers[stg.id] || 0;
      const diff = nextTime - now;
      if (diff > 0 && diff < nearestStingRemaining) nearestStingRemaining = diff;

      if (now >= nextTime) {
        const roll = Math.random() * 100;
        if (roll <= (stg.chance || 85)) {
          triggerStingOneShot(stg);
        }
        const base = Math.max(10, stg.interval || 300);
        const jitter = (stg.jitterPct || 40) / 100;
        const nextInterval = base * (1 + (Math.random() - 0.5) * 2 * jitter);
        G.stingsTimers[stg.id] = now + nextInterval;
      }
    });
  }

  if (nearestStingRemaining < 9999) {
    const sMin = Math.floor(nearestStingRemaining / 60);
    const sSec = Math.floor(nearestStingRemaining % 60);
    if ($('stk-next-sting-lbl')) $('stk-next-sting-lbl').textContent = '~' + sMin + 'm ' + String(sSec).padStart(2,'0') + 's';
  } else {
    if ($('stk-next-sting-lbl')) $('stk-next-sting-lbl').textContent = 'None pending';
  }
}

async function triggerStingOneShot(stg) {
  try {
    const ac = (stkLive && stkLive.c) ? stkLive.c : audioCtx();
    if (ac.state === 'suspended') await ac.resume();

    const fx = getTrackEffectiveFx(stg);
    const vol = stg.vol != null ? +stg.vol : 0.8;

    let buf = await decode(stg.clip);
    if (!buf) return;
    if (fx.isRev && typeof reversed === 'function') {
      buf = reversed(buf);
    }

    const src = ac.createBufferSource();
    src.buffer = buf;

    // Pitch calculation (semitones + random variation)
    const pitchOffset = fx.pitchVar > 0 ? (Math.random() * 2 - 1) * fx.pitchVar : 0;
    const finalPitch = fx.pitch + pitchOffset;

    let shifterNode = null;
    if (Math.abs(finalPitch) > 0.01 && typeof ensureWorklet === 'function' && typeof makeShifter === 'function') {
      try {
        const ok = await ensureWorklet(ac);
        if (ok) shifterNode = makeShifter(ac, finalPitch);
      } catch(e) {}
    }

    if (shifterNode) {
      // Speed affects playbackRate; pitch is handled cleanly by AudioWorklet without time-stretching/warping!
      src.playbackRate.value = Math.max(0.05, fx.speed * (0.98 + 0.04 * Math.random()));
    } else {
      // Resampling fallback if audio worklet is unavailable
      const pitchRatio = Math.pow(2, finalPitch / 12);
      src.playbackRate.value = Math.max(0.05, fx.speed * pitchRatio * (0.98 + 0.04 * Math.random()));
    }

    // Filters: lowcut (highpass) and highcut (lowpass)
    const hp = ac.createBiquadFilter();
    hp.type = 'highpass';
    hp.frequency.setValueAtTime(Math.max(20, fx.lowcut), ac.currentTime);

    const lp = ac.createBiquadFilter();
    lp.type = 'lowpass';
    lp.frequency.setValueAtTime(Math.min(20000, fx.highcut), ac.currentTime);

    const g = ac.createGain();
    g.gain.setValueAtTime(vol, ac.currentTime);

    let lastNode = src;
    if (shifterNode) {
      lastNode.connect(shifterNode);
      lastNode = shifterNode;
    }
    lastNode.connect(hp);
    hp.connect(lp);
    lastNode = lp;

    let ws = null;
    if (fx.grit > 0.01 && typeof gritCurve === 'function') {
      ws = ac.createWaveShaper();
      ws.curve = gritCurve(fx.grit);
      ws.oversample = '2x';
      lastNode.connect(ws);
      lastNode = ws;
    }

    lastNode.connect(g);
    lastNode = g;

    // Stereo Panning & Pan Variation
    let panner = null;
    let finalPan = fx.pan || 0;
    if (ac.createStereoPanner) {
      try {
        const panOffset = fx.panVar > 0 ? (Math.random() * 2 - 1) * fx.panVar : 0;
        finalPan = Math.max(-1, Math.min(1, (fx.pan || 0) + panOffset));
        panner = ac.createStereoPanner();
        panner.pan.setValueAtTime(finalPan, ac.currentTime);
        lastNode.connect(panner);
        lastNode = panner;
      } catch(e) {}
    }

    const dest = (stkLive && stkLive.busStings) ? stkLive.busStings : ac.destination;
    lastNode.connect(dest);

    // Reverb handling
    let send = null, localVerb = null;
    if (fx.verb > 0.01) {
      const verbTarget = (stkLive && stkLive.verbConvolver) ? stkLive.verbConvolver : null;
      if (verbTarget) {
        send = ac.createGain();
        send.gain.setValueAtTime(fx.verb, ac.currentTime);
        lastNode.connect(send);
        send.connect(verbTarget);
      } else if (typeof impulse === 'function') {
        try {
          localVerb = ac.createConvolver();
          localVerb.buffer = impulse(ac, 2.5, 7);
          localVerb.connect(dest);
          send = ac.createGain();
          send.gain.setValueAtTime(fx.verb, ac.currentTime);
          lastNode.connect(send);
          send.connect(localVerb);
        } catch(err){}
      }
    }

    src.start(0);

    const meta = getClipOrCutMeta(stg.clip);
    const title = (meta && meta.title) ? meta.title : (stg.name || stg.clip);
    stkFeedback('Triggered sting: ' + title + ' (' + (finalPitch >= 0 ? '+' : '') + finalPitch.toFixed(1) + ' st, ' + fmtPan(finalPan) + ')');

    const cleanNodes = [src, hp, lp, g, ws, panner, send, localVerb].filter(Boolean);
    if (stkLive) {
      stkLive.nodes.push(...cleanNodes);
    }

    src.onended = () => {
      if (stkLive) {
        cleanNodes.forEach(n => {
          const idx = stkLive.nodes.indexOf(n);
          if (idx >= 0) stkLive.nodes.splice(idx, 1);
        });
      }
      setTimeout(() => {
        cleanNodes.forEach(n => {
          try { n.disconnect(); } catch(e){}
        });
      }, 500);
    };
  } catch(e) {
    console.warn('Could not trigger sting ' + (stg ? stg.clip : ''), e);
  }
}



function getIntroLoopBadge(tr, totalDur) {
  if (!tr) return '';
  const d = totalDur || 30.0;
  const hasLoopPoints = (tr.loopStart != null && tr.loopStart > 0) || (tr.loopEnd != null && tr.loopEnd > 0 && tr.loopEnd < d);
  const hasIntroClip = !!tr.introClip;
  if (!hasLoopPoints && !hasIntroClip) return '';

  let label = '';
  if (hasIntroClip) {
    const im = getClipOrCutMeta(tr.introClip);
    label = 'Intro: ' + (im ? (im.title || tr.introClip) : tr.introClip);
  } else if (hasLoopPoints) {
    const startStr = (tr.loopStart || 0).toFixed(1) + 's';
    const endStr = (tr.loopEnd || d).toFixed(1) + 's';
    if (tr.loopStart > 0) {
      label = `Intro: 0-${startStr} &bull; Loop: ${startStr}-${endStr}`;
    } else {
      label = `Loop: 0-${endStr}`;
    }
  }
  return `<span class="stk-badge" style="background:#1d3b2b; color:#52c77d; border:1px solid #2a523b;" title="Custom Intro &amp; Loop Points">🔁 ${label}</span>`;
}

/* ---------- INTRO & LOOP POINTS MODAL ---------- */

function openIntroLoopModal(tr, groupName) {
  if (!tr || !tr.clip) {
    stkFeedback('Please select a clip for this track first.');
    return;
  }
  const meta = getClipOrCutMeta(tr.clip);
  const totalDur = (meta && meta.duration) ? meta.duration : 10.0;
  const title = (meta && meta.title) ? meta.title : tr.clip;
  const bpm = currentSoundtrack.bpm || 120;
  const meter = currentSoundtrack.meter || 4;
  const barDur = (60 / bpm) * meter;

  let loopStart = tr.loopStart != null ? Math.max(0, +tr.loopStart) : 0;
  let loopEnd = (tr.loopEnd != null && +tr.loopEnd > 0) ? Math.min(totalDur, +tr.loopEnd) : totalDur;
  let introClip = tr.introClip || '';

  let auditionCtx = null;
  let auditionSrc = null;
  let auditionGain = null;
  let auditionTimer = null;

  function stopAudition() {
    if (auditionTimer) { clearInterval(auditionTimer); auditionTimer = null; }
    if (auditionSrc) {
      try { auditionSrc.stop(); auditionSrc.disconnect(); } catch(e){}
      auditionSrc = null;
    }
    if (auditionCtx) {
      try { auditionCtx.close(); } catch(e){}
      auditionCtx = null;
    }
    const playStatus = modal.querySelector('#stk-intro-status');
    if (playStatus) playStatus.textContent = 'Audition stopped';
  }

  async function startAudition(offset, desc) {
    stopAudition();
    try {
      auditionCtx = new (window.AudioContext || window.webkitAudioContext)();
      const buf = await decode(tr.clip);
      auditionSrc = auditionCtx.createBufferSource();
      auditionSrc.buffer = buf;
      auditionSrc.loop = true;
      auditionSrc.loopStart = loopStart;
      auditionSrc.loopEnd = Math.min(buf.duration, Math.max(loopStart + 0.05, loopEnd));

      auditionGain = auditionCtx.createGain();
      auditionGain.gain.setValueAtTime(tr.vol != null ? tr.vol : 0.85, auditionCtx.currentTime);

      auditionSrc.connect(auditionGain);
      auditionGain.connect(auditionCtx.destination);

      const startPos = Math.max(0, Math.min(offset, buf.duration - 0.05));
      auditionSrc.start(0, startPos);

      const playStatus = modal.querySelector('#stk-intro-status');
      if (playStatus) playStatus.textContent = desc || 'Playing audition...';

      const t0 = auditionCtx.currentTime;
      auditionTimer = setInterval(() => {
        if (!auditionCtx || !auditionSrc) { clearInterval(auditionTimer); return; }
        const elapsed = auditionCtx.currentTime - t0;
        let curTime = startPos + elapsed;
        if (curTime > auditionSrc.loopEnd && auditionSrc.loop) {
          const span = auditionSrc.loopEnd - auditionSrc.loopStart;
          if (span > 0.05) {
            curTime = auditionSrc.loopStart + ((curTime - auditionSrc.loopEnd) % span);
          }
        }
        const cursor = modal.querySelector('#stk-intro-cursor');
        if (cursor) {
          const pct = Math.max(0, Math.min(100, (curTime / totalDur) * 100));
          cursor.style.left = pct + '%';
        }
        const timeReadout = modal.querySelector('#stk-intro-time-readout');
        if (timeReadout) timeReadout.textContent = curTime.toFixed(2) + 's / ' + totalDur.toFixed(2) + 's';
      }, 50);
    } catch(e) {
      console.warn('Audition error', e);
      const playStatus = modal.querySelector('#stk-intro-status');
      if (playStatus) playStatus.textContent = 'Audition error: ' + e.message;
    }
  }

  const modal = el('div', 'stk-modal');
  modal.style.position = 'fixed';
  modal.style.inset = '0';
  modal.style.background = 'rgba(0,0,0,0.75)';
  modal.style.zIndex = '9999';
  modal.style.display = 'flex';
  modal.style.alignItems = 'center';
  modal.style.justifyContent = 'center';

  modal.innerHTML = `
    <div style="background:var(--panel); border:1px solid var(--accent); border-radius:10px; width:540px; max-width:95vw; padding:18px 20px; box-shadow:0 8px 32px rgba(0,0,0,0.8);">
      <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:12px;">
        <strong style="font-size:15px; color:var(--fg);">🔁 Intro &amp; Loop Section Editor</strong>
        <button type="button" class="btn mini" id="stk-intro-close">&times;</button>
      </div>

      <div style="font-size:12px; color:var(--muted); margin-bottom:12px;">
        Track: <strong style="color:var(--fg);">${esc(title)}</strong> (${totalDur.toFixed(3)}s) &bull; Master Tempo: <strong>${bpm} BPM</strong> (${barDur.toFixed(2)}s/bar)
      </div>

      <!-- Visual Timeline Bar -->
      <div style="margin-bottom:14px;">
        <div style="display:flex; justify-content:space-between; font-size:11px; color:var(--muted); margin-bottom:4px;">
          <span>Timeline Preview</span>
          <span id="stk-intro-time-readout">0.00s / ${totalDur.toFixed(2)}s</span>
        </div>
        <div style="position:relative; height:34px; background:var(--bg); border:1px solid var(--line); border-radius:6px; overflow:hidden;">
          <div id="stk-intro-bar-intro" style="position:absolute; top:0; bottom:0; left:0; width:0%; background:rgba(240, 173, 78, 0.4); border-right:2px solid #f0ad4e; display:flex; align-items:center; justify-content:center; font-size:10px; font-weight:700; color:#f0ad4e; overflow:hidden; white-space:nowrap;">
            INTRO
          </div>
          <div id="stk-intro-bar-loop" style="position:absolute; top:0; bottom:0; left:0; width:100%; background:rgba(82, 199, 125, 0.35); border-right:2px solid #52c77d; display:flex; align-items:center; justify-content:center; font-size:10px; font-weight:700; color:#52c77d; overflow:hidden; white-space:nowrap;">
            🔁 REPEATING LOOP
          </div>
          <div id="stk-intro-cursor" style="position:absolute; top:0; bottom:0; left:0%; width:2px; background:#fff; box-shadow:0 0 6px #fff; pointer-events:none; transition:left 0.05s linear;"></div>
        </div>
        <div style="display:flex; justify-content:space-between; font-size:11px; margin-top:4px;" id="stk-intro-desc-readout">
          Calculating...
        </div>
      </div>

      <!-- Loop Points Configuration -->
      <div style="background:var(--bg); border:1px solid var(--line); border-radius:8px; padding:12px; margin-bottom:12px;">
        <!-- Intro End / Loop Start Point -->
        <div style="margin-bottom:12px;">
          <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:4px;">
            <label style="font-size:11px; font-weight:700; text-transform:uppercase; color:#f0ad4e;">
              1. Intro End / Loop Start (Plays once at start)
            </label>
            <span style="font-size:11px; font-family:var(--mono); color:var(--fg);" id="stk-intro-start-val">${loopStart.toFixed(2)}s</span>
          </div>
          <div style="display:flex; gap:8px; align-items:center;">
            <input type="range" id="stk-intro-start-range" min="0" max="${totalDur.toFixed(2)}" step="0.01" value="${loopStart}" style="flex:1;">
            <input type="number" id="stk-intro-start-num" min="0" max="${totalDur.toFixed(2)}" step="0.05" value="${loopStart.toFixed(2)}" style="width:70px; padding:3px 6px; font-size:12px;">
          </div>
          <div style="display:flex; gap:6px; flex-wrap:wrap; margin-top:6px;">
            <span style="font-size:10px; color:var(--muted); line-height:22px;">Snap Intro:</span>
            <button type="button" class="btn mini" id="stk-snap-in-0">0s (No Intro)</button>
            <button type="button" class="btn mini" id="stk-snap-in-1bar">1 Bar (${barDur.toFixed(2)}s)</button>
            <button type="button" class="btn mini" id="stk-snap-in-2bars">2 Bars (${(barDur*2).toFixed(2)}s)</button>
            <button type="button" class="btn mini" id="stk-snap-in-4bars">4 Bars (${(barDur*4).toFixed(2)}s)</button>
            <button type="button" class="btn mini" id="stk-snap-in-8bars">8 Bars (${(barDur*8).toFixed(2)}s)</button>
          </div>
        </div>

        <!-- Loop End Point -->
        <div>
          <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:4px;">
            <label style="font-size:11px; font-weight:700; text-transform:uppercase; color:#52c77d;">
              2. Loop End Point (Wraps back to Loop Start)
            </label>
            <span style="font-size:11px; font-family:var(--mono); color:var(--fg);" id="stk-intro-end-val">${loopEnd.toFixed(2)}s</span>
          </div>
          <div style="display:flex; gap:8px; align-items:center;">
            <input type="range" id="stk-intro-end-range" min="0.1" max="${totalDur.toFixed(2)}" step="0.01" value="${loopEnd}" style="flex:1;">
            <input type="number" id="stk-intro-end-num" min="0.1" max="${totalDur.toFixed(2)}" step="0.05" value="${loopEnd.toFixed(2)}" style="width:70px; padding:3px 6px; font-size:12px;">
          </div>
          <div style="display:flex; gap:6px; flex-wrap:wrap; margin-top:6px;">
            <span style="font-size:10px; color:var(--muted); line-height:22px;">Snap End:</span>
            <button type="button" class="btn mini" id="stk-snap-end-full">Track End (${totalDur.toFixed(2)}s)</button>
            <button type="button" class="btn mini" id="stk-snap-end-4bars">+4 Bars</button>
            <button type="button" class="btn mini" id="stk-snap-end-8bars">+8 Bars</button>
            <button type="button" class="btn mini" id="stk-snap-end-16bars">+16 Bars</button>
          </div>
        </div>
      </div>

      <!-- Separate Intro Clip Option -->
      <div style="background:var(--bg); border:1px solid var(--line); border-radius:8px; padding:10px 12px; margin-bottom:12px;">
        <div style="display:flex; justify-content:space-between; align-items:center;">
          <div>
            <label style="font-size:11px; font-weight:700; text-transform:uppercase; color:var(--accent); display:block;">
              Alternative: Separate Intro Clip
            </label>
            <span style="font-size:11px; color:var(--muted);" id="stk-intro-clip-name">
              ${introClip ? ('Intro: ' + esc((getClipOrCutMeta(introClip) || {}).title || introClip)) : 'None (using main track intro)'}
            </span>
          </div>
          <div style="display:flex; gap:6px;">
            <button type="button" class="btn mini" id="stk-intro-pick-btn">${introClip ? 'Change' : '+ Pick Intro Clip'}</button>
            ${introClip ? '<button type="button" class="btn mini" id="stk-intro-clear-clip-btn">&times; Clear</button>' : ''}
          </div>
        </div>
      </div>

      <!-- Interactive Audition Controls -->
      <div style="background:rgba(0,0,0,0.25); border:1px solid var(--line); border-radius:8px; padding:10px 12px; margin-bottom:14px;">
        <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:6px;">
          <span style="font-size:11px; font-weight:700; color:var(--fg);">Audition Preview</span>
          <span style="font-size:11px; color:var(--accent); font-style:italic;" id="stk-intro-status">Ready</span>
        </div>
        <div style="display:flex; gap:8px; flex-wrap:wrap;">
          <button type="button" class="btn mini" id="stk-aud-intro" title="Play from 2s before intro ends into the loop">▶ Intro &rarr; Loop</button>
          <button type="button" class="btn mini" id="stk-aud-seam" title="Play from 2.5s before loop ends to hear seam wrap">▶ Loop Seam Wrap</button>
          <button type="button" class="btn mini" id="stk-aud-start" title="Play from 0.0s">▶ From 0.0s</button>
          <button type="button" class="btn mini" id="stk-aud-stop">⏹ Stop</button>
        </div>
      </div>

      <!-- Modal Footer Actions -->
      <div style="display:flex; justify-content:space-between; align-items:center;">
        <button type="button" class="btn mini" id="stk-intro-reset">Reset to Full Loop</button>
        <div style="display:flex; gap:8px;">
          <button type="button" class="btn mini" id="stk-intro-cancel">Cancel</button>
          <button type="button" class="btn primary mini" id="stk-intro-apply">Apply Intro &amp; Loop</button>
        </div>
      </div>
    </div>
  `;

  document.body.appendChild(modal);

  function updateVisuals() {
    const introPct = Math.max(0, Math.min(100, (loopStart / totalDur) * 100));
    const loopSpan = Math.max(0.01, loopEnd - loopStart);
    const loopPct = Math.max(0, Math.min(100 - introPct, (loopSpan / totalDur) * 100));

    const barIntro = modal.querySelector('#stk-intro-bar-intro');
    const barLoop = modal.querySelector('#stk-intro-bar-loop');
    const startVal = modal.querySelector('#stk-intro-start-val');
    const endVal = modal.querySelector('#stk-intro-end-val');
    const descReadout = modal.querySelector('#stk-intro-desc-readout');

    if (barIntro) {
      barIntro.style.width = introPct + '%';
      barIntro.textContent = loopStart > 0.1 ? ('INTRO (' + loopStart.toFixed(1) + 's)') : '';
    }
    if (barLoop) {
      barLoop.style.left = introPct + '%';
      barLoop.style.width = loopPct + '%';
      barLoop.textContent = loopSpan > 0.5 ? ('🔁 LOOP (' + loopSpan.toFixed(1) + 's)') : 'LOOP';
    }
    if (startVal) startVal.textContent = loopStart.toFixed(2) + 's';
    if (endVal) endVal.textContent = loopEnd.toFixed(2) + 's';

    if (descReadout) {
      const barsInLoop = (loopSpan / barDur).toFixed(1);
      if (loopStart > 0) {
        descReadout.innerHTML = `
          <span style="color:#f0ad4e;"><strong>Intro:</strong> 0.00s &ndash; ${loopStart.toFixed(2)}s (${(loopStart / barDur).toFixed(1)} bars)</span>
          <span style="color:#52c77d;"><strong>Loop:</strong> ${loopStart.toFixed(2)}s &ndash; ${loopEnd.toFixed(2)}s (${loopSpan.toFixed(2)}s &bull; ${barsInLoop} bars)</span>
        `;
      } else {
        descReadout.innerHTML = `
          <span style="color:var(--muted);">No intro (loops immediately from 0.00s)</span>
          <span style="color:#52c77d;"><strong>Loop:</strong> 0.00s &ndash; ${loopEnd.toFixed(2)}s (${loopSpan.toFixed(2)}s &bull; ${barsInLoop} bars)</span>
        `;
      }
    }
  }

  const startRange = modal.querySelector('#stk-intro-start-range');
  const startNum = modal.querySelector('#stk-intro-start-num');
  const endRange = modal.querySelector('#stk-intro-end-range');
  const endNum = modal.querySelector('#stk-intro-end-num');

  function setLoopStart(val) {
    loopStart = Math.max(0, Math.min(+val, loopEnd - 0.05));
    startRange.value = loopStart;
    startNum.value = loopStart.toFixed(2);
    updateVisuals();
  }

  function setLoopEnd(val) {
    loopEnd = Math.max(loopStart + 0.05, Math.min(+val, totalDur));
    endRange.value = loopEnd;
    endNum.value = loopEnd.toFixed(2);
    updateVisuals();
  }

  startRange.oninput = e => setLoopStart(e.target.value);
  startNum.oninput = e => setLoopStart(e.target.value);
  endRange.oninput = e => setLoopEnd(e.target.value);
  endNum.oninput = e => setLoopEnd(e.target.value);

  // Snaps for Intro
  modal.querySelector('#stk-snap-in-0').onclick = () => setLoopStart(0);
  modal.querySelector('#stk-snap-in-1bar').onclick = () => setLoopStart(barDur);
  modal.querySelector('#stk-snap-in-2bars').onclick = () => setLoopStart(barDur * 2);
  modal.querySelector('#stk-snap-in-4bars').onclick = () => setLoopStart(barDur * 4);
  modal.querySelector('#stk-snap-in-8bars').onclick = () => setLoopStart(barDur * 8);

  // Snaps for Loop End
  modal.querySelector('#stk-snap-end-full').onclick = () => setLoopEnd(totalDur);
  modal.querySelector('#stk-snap-end-4bars').onclick = () => setLoopEnd(loopStart + barDur * 4);
  modal.querySelector('#stk-snap-end-8bars').onclick = () => setLoopEnd(loopStart + barDur * 8);
  modal.querySelector('#stk-snap-end-16bars').onclick = () => setLoopEnd(loopStart + barDur * 16);

  // Separate intro clip picker
  modal.querySelector('#stk-intro-pick-btn').onclick = () => {
    stopAudition();
    openClipPicker(cid => {
      introClip = cid;
      const im = getClipOrCutMeta(cid);
      modal.querySelector('#stk-intro-clip-name').textContent = 'Intro: ' + (im ? im.title : cid);
      updateVisuals();
    }, 'all');
  };

  const clearIntroBtn = modal.querySelector('#stk-intro-clear-clip-btn');
  if (clearIntroBtn) {
    clearIntroBtn.onclick = () => {
      introClip = '';
      modal.querySelector('#stk-intro-clip-name').textContent = 'None (using main track intro)';
      clearIntroBtn.remove();
    };
  }

  // Audition buttons
  modal.querySelector('#stk-aud-intro').onclick = () => {
    const startPos = Math.max(0, loopStart - 2.0);
    startAudition(startPos, 'Auditioning Intro &rarr; Loop boundary at ' + loopStart.toFixed(2) + 's...');
  };
  modal.querySelector('#stk-aud-seam').onclick = () => {
    const startPos = Math.max(loopStart, loopEnd - 2.5);
    startAudition(startPos, 'Auditioning Loop Seam wrap (' + loopEnd.toFixed(2) + 's &rarr; ' + loopStart.toFixed(2) + 's)...');
  };
  modal.querySelector('#stk-aud-start').onclick = () => {
    startAudition(0, 'Playing from beginning (0.00s)...');
  };
  modal.querySelector('#stk-aud-stop').onclick = stopAudition;

  // Close & Cancel
  modal.querySelector('#stk-intro-close').onclick = () => { stopAudition(); modal.remove(); };
  modal.querySelector('#stk-intro-cancel').onclick = () => { stopAudition(); modal.remove(); };

  // Reset to full loop
  modal.querySelector('#stk-intro-reset').onclick = () => {
    stopAudition();
    tr.loopStart = 0;
    tr.loopEnd = 0;
    tr.introClip = null;
    modal.remove();
    persistActiveSoundtrack();
    renderSoundtrackEditor();
    if (stkLive) playSoundtrack();
    stkFeedback('Reset "' + title + '" to normal continuous loop.');
  };

  // Apply
  modal.querySelector('#stk-intro-apply').onclick = () => {
    stopAudition();
    tr.loopStart = loopStart > 0.01 ? +loopStart.toFixed(4) : 0;
    tr.loopEnd = (loopEnd < totalDur - 0.01 && loopEnd > loopStart) ? +loopEnd.toFixed(4) : 0;
    tr.introClip = introClip || null;
    modal.remove();
    persistActiveSoundtrack();
    renderSoundtrackEditor();
    if (stkLive) playSoundtrack();
    const summary = tr.loopStart > 0
      ? `Intro: ${tr.loopStart.toFixed(2)}s | Loop: ${tr.loopStart.toFixed(2)}s - ${(tr.loopEnd || totalDur).toFixed(2)}s`
      : `Loop: 0.00s - ${(tr.loopEnd || totalDur).toFixed(2)}s`;
    stkFeedback(`Configured Intro &amp; Loop for "${title}" (${summary})`);
  };

  updateVisuals();
}

/* ---------- AUTO-ALIGN BEAT & TEMPO MODAL ---------- */

function openAutoAlignModal(tr, groupName) {
  const meta = getClipOrCutMeta(tr.clip);
  const myDur = meta ? (meta.duration || 5.0) : 5.0;
  const myName = meta ? (meta.title || tr.clip) : 'Selected Track';

  const otherTracks = [];
  if (currentSoundtrack.bed && currentSoundtrack.bed.major && currentSoundtrack.bed.major.clip && currentSoundtrack.bed.major !== tr) {
    otherTracks.push({ role: 'Major Bed', item: currentSoundtrack.bed.major });
  }
  (currentSoundtrack.bed && currentSoundtrack.bed.minors || []).forEach((m, i) => {
    if (m !== tr && m.clip) otherTracks.push({ role: 'Minor Bed #' + (i + 1), item: m });
  });
  (currentSoundtrack.combat && currentSoundtrack.combat.dangerTracks || []).forEach((t, i) => {
    if (t !== tr && t.clip) otherTracks.push({ role: 'Danger #' + (i + 1), item: t });
  });
  (currentSoundtrack.combat && currentSoundtrack.combat.fullCombatTracks || []).forEach((t, i) => {
    if (t !== tr && t.clip) otherTracks.push({ role: 'Combat #' + (i + 1), item: t });
  });

  const modal = el('div', 'stk-modal');
  modal.style.position = 'fixed';
  modal.style.inset = '0';
  modal.style.background = 'rgba(0,0,0,0.75)';
  modal.style.zIndex = '9999';
  modal.style.display = 'flex';
  modal.style.alignItems = 'center';
  modal.style.justifyContent = 'center';

  modal.innerHTML = `
    <div style="background:var(--panel); border:1px solid var(--accent); border-radius:10px; width:480px; max-width:95vw; padding:18px 20px; box-shadow:0 8px 32px rgba(0,0,0,0.8);">
      <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:12px;">
        <strong style="font-size:15px; color:var(--fg);">⚡ Auto-Align Beat &amp; Tempo Ratio</strong>
        <button type="button" class="btn mini" id="stk-align-close">&times;</button>
      </div>
      <div style="font-size:12px; color:var(--muted); margin-bottom:14px;">
        Align <strong>${esc(myName)}</strong> (${myDur.toFixed(3)}s) to match another track or snap to the Master BPM grid without pitch distortion.
      </div>

      <div style="margin-bottom:14px; background:var(--bg); border:1px solid var(--line); border-radius:8px; padding:12px;">
        <label style="font-size:11px; font-weight:700; text-transform:uppercase; color:var(--accent); display:block; margin-bottom:6px;">
          Option 1: Align to Another Track
        </label>
        <div style="margin-bottom:8px;">
          <select id="stk-align-ref-sel" style="width:100%; padding:6px 8px; border-radius:6px; font-size:12px;">
            ${otherTracks.length ? otherTracks.map((ot, i) => {
              const om = getClipOrCutMeta(ot.item.clip);
              const oTitle = om ? (om.title || ot.item.clip) : ot.item.clip;
              const oDur = om ? (om.duration || 5.0) : 5.0;
              const isSignal = /signal/i.test(oTitle);
              return `<option value="${i}" ${isSignal ? 'selected' : ''}>${esc(ot.role)}: ${esc(oTitle)} (${oDur.toFixed(3)}s)</option>`;
            }).join('') : '<option value="">No other tracks available</option>'}
          </select>
        </div>
        <div style="display:flex; align-items:center; justify-content:space-between; gap:10px;">
          <span style="font-size:11px; color:var(--muted);">Bar / Measure Ratio:</span>
          <select id="stk-align-ratio" style="padding:4px 8px; border-radius:6px; font-size:12px;">
            <option value="1">1 : 1 (Equal bar length)</option>
            <option value="2">2 : 1 (This track plays 2x faster)</option>
            <option value="0.5">1 : 2 (This track plays half as fast)</option>
            <option value="4">4 : 1 (Quarter bar)</option>
          </select>
        </div>
        <div style="margin-top:10px; padding:8px 10px; background:rgba(0,0,0,0.25); border-radius:6px; font-size:11px; font-family:var(--mono); color:var(--fg);" id="stk-align-calc-preview">
          Calculating...
        </div>
        <div style="text-align:right; margin-top:8px;">
          <button type="button" class="btn primary mini" id="stk-align-apply-track" ${!otherTracks.length ? 'disabled' : ''}>Apply Track Alignment</button>
        </div>
      </div>

      <div style="background:var(--bg); border:1px solid var(--line); border-radius:8px; padding:12px;">
        <label style="font-size:11px; font-weight:700; text-transform:uppercase; color:var(--accent); display:block; margin-bottom:6px;">
          Option 2: Snap to Master BPM (${currentSoundtrack.bpm || 120} BPM)
        </label>
        <div style="display:flex; align-items:center; justify-content:space-between; gap:10px; margin-bottom:8px;">
          <span style="font-size:11px; color:var(--muted);">Fit into Musical Bars:</span>
          <select id="stk-align-bpm-bars" style="padding:4px 8px; border-radius:6px; font-size:12px;">
            <option value="1">1 Bar (4 beats)</option>
            <option value="2" selected>2 Bars (8 beats)</option>
            <option value="4">4 Bars (16 beats)</option>
            <option value="8">8 Bars (32 beats)</option>
          </select>
        </div>
        <div style="text-align:right;">
          <button type="button" class="btn primary mini" id="stk-align-apply-bpm">Snap to BPM Grid</button>
        </div>
      </div>
    </div>
  `;

  document.body.appendChild(modal);

  const updatePreview = () => {
    if (!otherTracks.length) return;
    const refIdx = +modal.querySelector('#stk-align-ref-sel').value;
    const ref = otherTracks[refIdx];
    if (!ref) return;
    const refMeta = getClipOrCutMeta(ref.item.clip);
    const refEffectiveFx = getTrackEffectiveFx(ref.item);
    const refDur = (refMeta && refMeta.duration) ? refMeta.duration : 5.0;
    const refEffectiveDur = refDur / Math.max(0.1, refEffectiveFx.speed || 1.0);

    const ratio = +modal.querySelector('#stk-align-ratio').value || 1.0;
    const targetSpeed = (myDur / refEffectiveDur) * ratio;

    modal.querySelector('#stk-align-calc-preview').innerHTML = `
      Reference: ${refEffectiveDur.toFixed(3)}s &bull; This clip: ${myDur.toFixed(3)}s<br>
      <strong>Exact Speed Ratio: ${targetSpeed.toFixed(6)}x</strong>
    `;
  };

  if (otherTracks.length) {
    modal.querySelector('#stk-align-ref-sel').onchange = updatePreview;
    modal.querySelector('#stk-align-ratio').onchange = updatePreview;
    updatePreview();
  }

  modal.querySelector('#stk-align-close').onclick = () => modal.remove();

  modal.querySelector('#stk-align-apply-track').onclick = () => {
    const refIdx = +modal.querySelector('#stk-align-ref-sel').value;
    const ref = otherTracks[refIdx];
    if (!ref) return;
    const refMeta = getClipOrCutMeta(ref.item.clip);
    const refEffectiveFx = getTrackEffectiveFx(ref.item);
    const refDur = (refMeta && refMeta.duration) ? refMeta.duration : 5.0;
    const refEffectiveDur = refDur / Math.max(0.1, refEffectiveFx.speed || 1.0);
    const ratio = +modal.querySelector('#stk-align-ratio').value || 1.0;
    const targetSpeed = +((myDur / refEffectiveDur) * ratio).toFixed(6);

    tr.speed = targetSpeed;
    tr.__userSpeed = true;
    if (tr.__nodeSrc) {
      if (tr.__nodeShifter) {
        tr.__nodeSrc.playbackRate.value = tr.speed;
      } else {
        const p = tr.pitch || 0;
        tr.__nodeSrc.playbackRate.value = tr.speed * Math.pow(2, p / 12);
      }
    }
    persistActiveSoundtrack();
    renderSoundtrackEditor();
    modal.remove();
    stkFeedback('Auto-aligned to ' + (refMeta ? refMeta.title : 'track') + ' (Speed: ' + targetSpeed.toFixed(4) + 'x)');
  };

  modal.querySelector('#stk-align-apply-bpm').onclick = () => {
    const bars = +modal.querySelector('#stk-align-bpm-bars').value || 2;
    const bpm = currentSoundtrack.bpm || 120;
    const meter = currentSoundtrack.meter || 4;
    const barDur = (60 / bpm) * meter;
    const targetDur = barDur * bars;
    const targetSpeed = +(myDur / targetDur).toFixed(6);

    tr.speed = targetSpeed;
    tr.__userSpeed = true;
    if (tr.__nodeSrc) {
      if (tr.__nodeShifter) {
        tr.__nodeSrc.playbackRate.value = tr.speed;
      } else {
        const p = tr.pitch || 0;
        tr.__nodeSrc.playbackRate.value = tr.speed * Math.pow(2, p / 12);
      }
    }
    persistActiveSoundtrack();
    renderSoundtrackEditor();
    modal.remove();
    stkFeedback('Snapped to ' + bars + ' bars of ' + bpm + ' BPM (Speed: ' + targetSpeed.toFixed(4) + 'x)');
  };
}

/* ---------- BEAT QUANTIZATION & TRANSITIONS SCHEDULER ---------- */

function getNextQuantizedTime(ac, bpm = 120, meter = 4, quantize = 'bar', t0 = 0) {
  if (quantize === 'instant') return ac.currentTime;
  const bDur = 60 / Math.max(20, bpm);
  const qDur = (quantize === 'beat') ? bDur : (bDur * Math.max(1, meter));
  const elapsed = Math.max(0, ac.currentTime - (t0 || 0));
  const nextQ = Math.ceil((elapsed + 0.05) / qDur) * qDur;
  return (t0 || 0) + nextQ;
}

async function triggerTransitionFX(type, atTime = 0) {
  if (!stkLive) return;
  const stk = stkLive.stk;
  if (!stk.transitions) return;
  let clipId = null;
  if (type === 'riser') clipId = stk.transitions.riserClip;
  else if (type === 'hit') clipId = stk.transitions.hitClip;
  else if (type === 'tail') clipId = stk.transitions.tailClip;
  if (!clipId) return;

  try {
    const ac = stkLive.c;
    const buf = await decode(clipId);
    const src = ac.createBufferSource();
    src.buffer = buf;
    const g = ac.createGain();
    g.gain.setValueAtTime(stk.transitions.vol != null ? stk.transitions.vol : 0.90, ac.currentTime);
    src.connect(g);
    g.connect(stkLive.busTransitions);
    const startT = Math.max(ac.currentTime, atTime || ac.currentTime);
    src.start(startT);
    stkFeedback(`⚡ Transition ${type.toUpperCase()} fired (${clipId})`);
  } catch(e) {
    console.warn(`Transition ${type} trigger error:`, e);
  }
}

async function auditionTransitionClip(clipId, vol = 0.90) {
  if (!clipId) { stkFeedback('No clip assigned for this slot.'); return; }
  try {
    const ac = audioCtx();
    const buf = await decode(clipId);
    const src = ac.createBufferSource();
    src.buffer = buf;
    const g = ac.createGain();
    g.gain.setValueAtTime(vol, ac.currentTime);
    src.connect(g);
    g.connect(ac.destination);
    src.start(0);
    stkFeedback('Auditioning: ' + clipId);
  } catch(e) {
    stkFeedback('Could not audition clip: ' + e.message);
  }
}

function setCombatIntensity(newLevel) {
  if (!currentSoundtrack) return;
  currentSoundtrack.combat.intensity = newLevel;
  ensureCombatTracks(currentSoundtrack.combat);

  if ($('stk-combat-off')) $('stk-combat-off').setAttribute('aria-pressed', newLevel === 0 ? 'true' : 'false');
  if ($('stk-combat-danger')) $('stk-combat-danger').setAttribute('aria-pressed', newLevel === 1 ? 'true' : 'false');
  if ($('stk-combat-full')) $('stk-combat-full').setAttribute('aria-pressed', newLevel === 2 ? 'true' : 'false');

  if (!stkLive) {
    renderSoundtrackEditor();
    return;
  }

  const G = stkLive, ac = G.c, now = ac.currentTime;
  const stk = G.stk;
  const oldLevel = G.combatState;

  if (newLevel > oldLevel) {
    const nextDownbeat = getNextQuantizedTime(ac, stk.bpm || 120, stk.meter || 4, stk.quantize || 'bar', G.t0);
    const delta = Math.max(0, nextDownbeat - now);

    if (stk.transitions && stk.transitions.autoOnCombat) {
      if (stk.transitions.riserClip) {
        triggerTransitionFX('riser', now);
      }
      if (stk.transitions.hitClip) {
        triggerTransitionFX('hit', nextDownbeat);
      }
    }

    const additive = stk.combat.layerProgression !== false;
    if (newLevel === 1) {
      if (G.busCombatDanger) {
        G.busCombatDanger.gain.setValueAtTime(0, nextDownbeat);
        G.busCombatDanger.gain.linearRampToValueAtTime(1.0, nextDownbeat + 0.1);
      }
      if (G.busCombatFull) G.busCombatFull.gain.setTargetAtTime(0.0, nextDownbeat, 0.2);
    } else if (newLevel === 2) {
      if (G.busCombatFull) {
        G.busCombatFull.gain.setValueAtTime(0, nextDownbeat);
        G.busCombatFull.gain.linearRampToValueAtTime(1.0, nextDownbeat + 0.1);
      }
      if (G.busCombatDanger) {
        if (additive) G.busCombatDanger.gain.setTargetAtTime(1.0, nextDownbeat, 0.2);
        else G.busCombatDanger.gain.setTargetAtTime(0.0, nextDownbeat, 0.2);
      }
    }

    if (stk.transitions && stk.transitions.filterSweep && G.busBedFilter) {
      G.busBedFilter.frequency.setValueAtTime(20000, nextDownbeat);
      G.busBedFilter.frequency.exponentialRampToValueAtTime(320, nextDownbeat + 0.35);
    }

    G.combatState = newLevel;
    G.combatHoldEnd = 0;
    stkFeedback(`Combat Level ${newLevel} scheduled for downbeat in ${delta.toFixed(2)}s`);
  } else if (newLevel < oldLevel) {
    if (newLevel === 0) {
      if (stk.transitions && stk.transitions.tailClip) {
        triggerTransitionFX('tail', now);
      }
      G.combatHoldEnd = now + (stk.combat.holdTail || 5.0);
      stkFeedback(`Leaving combat. Hold tail active for ${(stk.combat.holdTail || 5.0).toFixed(1)}s`);
    } else {
      G.combatState = newLevel;
      G.combatHoldEnd = 0;
      if (G.busCombatDanger) G.busCombatDanger.gain.setTargetAtTime(1.0, now, 0.3);
      if (G.busCombatFull) G.busCombatFull.gain.setTargetAtTime(0.0, now, 0.3);
    }

    if (stk.transitions && stk.transitions.filterSweep && G.busBedFilter && newLevel === 0) {
      G.busBedFilter.frequency.setTargetAtTime(20000, now, 0.8);
    }
  }

  renderSoundtrackEditor();
}

/* ---------- REGION TRANSITION CROSSFADE (AUDIO LAB) ---------- */

async function crossfadeToSoundtrack(targetStk, dur = 8.0) {
  if (!stkLive) {
    currentSoundtrack = targetStk;
    renderSoundtrackEditor();
    playSoundtrack(currentSoundtrack);
    return;
  }

  isCrossfading = true;
  const G = stkLive, ac = G.c, now = ac.currentTime;
  const progBox = $('stk-xfade-prog'), progBar = $('stk-xfade-bar');
  if (progBox) progBox.style.display = 'block';
  if (progBar) progBar.style.width = '0%';

  stkFeedback('Crossfading: ' + currentSoundtrack.name + ' ➔ ' + targetStk.name + ' (' + dur + 's)...');

  const newBusBed = ac.createGain(), newBusEnv = ac.createGain(), newBusEnvDuck = ac.createGain(), newBusStings = ac.createGain(), newBusCombat = ac.createGain();
  newBusBed.connect(G.crossfadeB);
  newBusEnvDuck.connect(newBusEnv);
  newBusEnv.connect(G.crossfadeB);
  newBusStings.connect(G.crossfadeB);
  newBusCombat.connect(G.crossfadeB);

  // Setup Major Bed of target
  if (targetStk.bed.major && targetStk.bed.major.clip) {
    try {
      const buf = await decode(targetStk.bed.major.clip);
      const src = ac.createBufferSource();
      src.buffer = loopable(buf, 2.0);
      src.loop = true;
      const g = ac.createGain();
      g.gain.setValueAtTime(targetStk.bed.major.vol || 0.85, ac.currentTime);
      src.connect(g);
      g.connect(newBusBed);
      src.start(0);
      G.nodes.push(src, g);
    } catch(e){}
  }

  // Setup Env loops of target
  if (targetStk.env && targetStk.env.tracks) {
    for (const ev of targetStk.env.tracks) {
      if (!ev.clip) continue;
      try {
        const buf = await decode(ev.clip);
        const src = ac.createBufferSource();
        src.buffer = loopable(buf, 2.0);
        src.loop = true;
        const g = ac.createGain();
        g.gain.setValueAtTime(ev.vol || 0.70, ac.currentTime);
        src.connect(g);
        g.connect(newBusEnvDuck);
        src.start(0);
        G.nodes.push(src, g);
      } catch(e){}
    }
  }

  // Equal-Power Cosine Gain Curves & Spectral LPF Filter Sweeps
  if (targetStk.transitions && targetStk.transitions.autoOnXfade && targetStk.transitions.riserClip) {
    triggerTransitionFX('riser', now);
  }

  const N = 64;
  const curveOut = new Float32Array(N);
  const curveIn = new Float32Array(N);
  for (let i = 0; i < N; i++) {
    const p = i / (N - 1);
    curveOut[i] = Math.cos((p * Math.PI) / 2);
    curveIn[i] = Math.sin((p * Math.PI) / 2);
  }

  G.crossfadeA.gain.setValueCurveAtTime(curveOut, now, dur);
  G.crossfadeB.gain.setValueCurveAtTime(curveIn, now, dur);

  if (G.crossfadeAFilter) {
    G.crossfadeAFilter.frequency.setValueAtTime(20000, now);
    G.crossfadeAFilter.frequency.exponentialRampToValueAtTime(220, now + dur * 0.65);
  }
  if (G.crossfadeBFilter) {
    G.crossfadeBFilter.frequency.setValueAtTime(220, now);
    G.crossfadeBFilter.frequency.exponentialRampToValueAtTime(20000, now + dur);
  }

  const startXf = Date.now();
  const xfTimer = setInterval(() => {
    const elapsed = (Date.now() - startXf) / 1000;
    const pct = Math.min(100, Math.round((elapsed / dur) * 100));
    if (progBar) progBar.style.width = pct + '%';
    if (elapsed >= dur) {
      clearInterval(xfTimer);
      if (progBox) progBox.style.display = 'none';
      currentSoundtrack = targetStk;
      isCrossfading = false;
      renderSoundtrackEditor();
      playSoundtrack(currentSoundtrack);
      stkFeedback('Crossfade complete. Active soundtrack: ' + currentSoundtrack.name);
    }
  }, 50);
}

/* ---------- CLIP PICKER MODAL (WITH SAVED CUT CLIPS & AUDITION PLAYBACK) ---------- */

function openClipPicker(onSelect, filterCat) {
  const modal = el('div', 'stk-modal');
  const box = el('div', 'stk-modal-box');
  box.style.maxWidth = '840px';
  box.style.width = '95vw';

  const head = el('div', 'stk-modal-head', '<h3>Select Clip for Soundtrack</h3><button type="button" class="btn mini">&times; Close</button>');
  const body = el('div', 'stk-modal-body');

  let currentCat = filterCat || 'all';
  let currentSort = 'cat';
  let isGrouped = true;
  let activePreviewAudio = null;
  let activePreviewBtn = null;
  let activePreviewItem = null;
  let activePreviewProg = null;
  let activePreviewTime = null;

  function stopActivePreview() {
    if (activePreviewAudio) {
      try {
        if (typeof activePreviewAudio.pause === 'function') activePreviewAudio.pause();
        if (activePreviewAudio.currentTime != null) activePreviewAudio.currentTime = 0;
      } catch(e){}
      activePreviewAudio = null;
    }
    if (activePreviewBtn) {
      activePreviewBtn.innerHTML = PLAY;
      activePreviewBtn = null;
    }
    if (activePreviewItem) {
      activePreviewItem.classList.remove('on');
      activePreviewItem = null;
    }
    if (activePreviewProg) {
      activePreviewProg.style.width = '0%';
      activePreviewProg = null;
    }
    if (activePreviewTime) {
      activePreviewTime.textContent = activePreviewTime.dataset.dur || '';
      activePreviewTime = null;
    }
  }

  // Gather all available clips: saved cuts + catalog clips!
  const savedCutList = typeof localCuts !== 'undefined' ? [...(localCuts || []).map(c => ({ ...c, local: true })), ...(sharedCuts || [])] : [];
  const cutClipItems = savedCutList.map(cut => {
    const parent = CLIPS[cut.clip] || DATA.clips.find(x => x.id === cut.clip) || {};
    const dur = Math.max(0.1, (cut.end || 0) - (cut.start || 0));
    return {
      id: cut.id,
      title: cut.name || 'Saved Cut Clip',
      category: 'cut',
      parentCategory: parent.category || 'amb.bed',
      user: cut.by || (cut.local ? 'Saved on this device' : 'Shared Cut'),
      duration: dur,
      isCut: true,
      parentClip: cut.clip,
      parentTitle: parent.title || cut.clip,
      start: cut.start,
      end: cut.end,
      xf: cut.xf || 0,
      tags: ['cut', 'saved cut', ...(parent.tags || [])],
      origFile: parent.origFile || '',
      file: parent.file
    };
  });

  // Ensure all cuts are registered in CLIPS
  cutClipItems.forEach(c => { CLIPS[c.id] = c; });

  const allAvailableClips = [...cutClipItems, ...DATA.clips];

  // 1. Search, Sort & Group Controls Bar
  const ctrlRow = el('div', 'row', `
    <input type="search" placeholder="Search title, category, tags, filename, saved cuts..." class="fmt stk-picker-q" style="flex:2; min-width:200px;">
    <label style="display:flex; align-items:center; gap:6px; font-size:12px; margin:0; white-space:nowrap;">
      <span>Sort by:</span>
      <select class="fmt stk-picker-sort" style="font-size:12px; padding:5px 8px; border-radius:6px; background:var(--bg); color:var(--fg); border:1px solid var(--line);">
        <option value="cat">Category (A ➔ Z)</option>
        <option value="title">Title (A ➔ Z)</option>
        <option value="dur_desc">Duration (Longest first)</option>
        <option value="dur_asc">Duration (Shortest first)</option>
      </select>
    </label>
    <label class="check" style="margin:0; font-size:12px; white-space:nowrap;" title="Group clips under category headers">
      <input type="checkbox" class="stk-picker-group" checked> Group
    </label>
  `);

  const qInput = ctrlRow.querySelector('.stk-picker-q');
  const sortSel = ctrlRow.querySelector('.stk-picker-sort');
  const groupChk = ctrlRow.querySelector('.stk-picker-group');

  // 2. Category Chips Bar (identical to Library page + Saved Cuts chip)
  const chipsBar = el('div', 'chips', '');
  chipsBar.style.marginTop = '4px';
  chipsBar.style.marginBottom = '6px';
  chipsBar.style.maxHeight = '90px';
  chipsBar.style.overflowY = 'auto';

  // Calculate category counts
  const catCounts = { cut: cutClipItems.length };
  DATA.clips.forEach(c => { catCounts[c.category] = (catCounts[c.category] || 0) + 1; });
  const catMap = { cut: 'Saved Cut Clips' };
  DATA.categories.forEach(c => { catMap[c.id] = c.name; });

  function renderCategoryChips() {
    chipsBar.textContent = '';

    // "All" chip
    const allChip = el('button', 'chip', 'All <span>' + allAvailableClips.length + '</span>');
    allChip.type = 'button';
    allChip.setAttribute('aria-pressed', currentCat === 'all' || !currentCat ? 'true' : 'false');
    allChip.onclick = () => {
      currentCat = 'all';
      renderCategoryChips();
      renderPickerList();
    };
    chipsBar.appendChild(allChip);

    // "Saved Cuts" chip (if any saved cuts exist)
    if (cutClipItems.length > 0) {
      const cutsChip = el('button', 'chip', '✂️ Saved Cuts <span>' + cutClipItems.length + '</span>');
      cutsChip.type = 'button';
      cutsChip.setAttribute('aria-pressed', currentCat === 'cut' ? 'true' : 'false');
      cutsChip.onclick = () => {
        currentCat = currentCat === 'cut' ? 'all' : 'cut';
        renderCategoryChips();
        renderPickerList();
      };
      chipsBar.appendChild(cutsChip);
    }

    // Individual category chips
    DATA.categories.forEach(cat => {
      const count = catCounts[cat.id] || 0;
      if (!count) return;
      const isPressed = currentCat === cat.id || (
        (currentCat === 'music' && cat.id.startsWith('music.')) ||
        (currentCat === 'amb' && cat.id.startsWith('amb.')) ||
        (currentCat === 'sfx' && cat.id.startsWith('sfx.'))
      );
      const chip = el('button', 'chip', esc(cat.name) + ' <span>' + count + '</span>');
      chip.type = 'button';
      chip.setAttribute('aria-pressed', isPressed ? 'true' : 'false');
      chip.onclick = () => {
        if (currentCat === cat.id) {
          currentCat = 'all';
        } else {
          currentCat = cat.id;
        }
        renderCategoryChips();
        renderPickerList();
      };
      chipsBar.appendChild(chip);
    });
  }

  // 3. Status readout row
  const statusRow = el('div', '', `
    <div style="display:flex; justify-content:space-between; align-items:center; font-size:12px; color:var(--muted); padding:2px 4px;">
      <span class="stk-picker-count">Showing clips...</span>
      <button type="button" class="btn mini stk-picker-clear" style="padding:2px 8px; font-size:11px;">Clear Filters</button>
    </div>
  `);
  const countSpan = statusRow.querySelector('.stk-picker-count');
  statusRow.querySelector('.stk-picker-clear').onclick = () => {
    qInput.value = '';
    currentCat = 'all';
    currentSort = 'cat';
    sortSel.value = 'cat';
    renderCategoryChips();
    renderPickerList();
  };

  // 4. Clips List Container
  const list = el('div', 'strips', '');
  list.style.maxHeight = '52vh';
  list.style.overflowY = 'auto';
  list.style.paddingRight = '4px';

  function clipMatchesCat(c, catTarget) {
    if (!catTarget || catTarget === 'all') return true;
    const cat = c.category || '';
    const pCat = c.parentCategory || '';
    if (catTarget === 'cut') return !!c.isCut;
    if (catTarget === 'music') return cat.startsWith('music.') || (c.isCut && pCat.startsWith('music.'));
    if (catTarget === 'amb') return cat.startsWith('amb.') || (c.isCut && pCat.startsWith('amb.'));
    if (catTarget === 'sfx') return cat.startsWith('sfx.') || (c.isCut && pCat.startsWith('sfx.'));
    return cat === catTarget || (c.isCut && pCat === catTarget);
  }

  function clipMatchesQuery(c, qStr) {
    if (!qStr) return true;
    const n = (typeof noteOf === 'function' && c.id ? noteOf(c.id) : null) || {};
    const hay = [
      c.id || '', c.title || '', c.user || '', c.category || '',
      c.isCut ? 'cut saved cut' : '',
      c.isCut ? (c.parentTitle || '') : '',
      (catMap[c.category] || ''),
      (c.tags || []).join(' '),
      c.origFile || '',
      c.file || '',
      n.text || '', n.use || ''
    ].join(' ').toLowerCase();
    const hayNorm = hay.replace(/[-_./]/g, ' ');
    return qStr.split(/\s+/).every(w => hay.includes(w) || hayNorm.includes(w));
  }

  function renderPickerList() {
    stopActivePreview();
    list.textContent = '';
    const q = (qInput && qInput.value ? qInput.value : '').toLowerCase().trim();

    let matches = allAvailableClips.filter(c => clipMatchesQuery(c, q));
    let crossCatFallback = false;

    if (currentCat && currentCat !== 'all') {
      const inCat = matches.filter(c => clipMatchesCat(c, currentCat));
      if (inCat.length > 0 || !q) {
        matches = inCat;
      } else {
        crossCatFallback = true;
      }
    }

    countSpan.textContent = 'Showing ' + matches.length + ' of ' + allAvailableClips.length + ' clips' + 
      (crossCatFallback ? ' (found across other categories)' : '') + 
      (cutClipItems.length ? ' (' + cutClipItems.length + ' saved cuts)' : '');

    if (!matches.length) {
      list.innerHTML = '<p class="empty" style="text-align:center; padding:24px; color:var(--muted);">No clips match the search query.</p>';
      return;
    }

    // Sort matches
    matches.sort((a, b) => {
      if (currentSort === 'cat') {
        if (a.isCut && !b.isCut) return -1;
        if (!a.isCut && b.isCut) return 1;
        const catA = (catMap[a.category] || a.category).toLowerCase();
        const catB = (catMap[b.category] || b.category).toLowerCase();
        if (catA !== catB) return catA.localeCompare(catB);
        return (a.title || '').localeCompare(b.title || '');
      } else if (currentSort === 'title') {
        return (a.title || '').localeCompare(b.title || '');
      } else if (currentSort === 'dur_desc') {
        return (b.duration || 0) - (a.duration || 0);
      } else if (currentSort === 'dur_asc') {
        return (a.duration || 0) - (b.duration || 0);
      }
      return 0;
    });

    let lastCat = null;
    const maxVisible = q ? 200 : (currentCat === 'all' ? 120 : 200);

    matches.slice(0, maxVisible).forEach(c => {
      if (isGrouped && c.category !== lastCat) {
        lastCat = c.category;
        const catHeader = el('div', '', `
          <div style="font-size:11px; font-weight:700; text-transform:uppercase; letter-spacing:0.06em; color:var(--accent); padding:10px 4px 4px 4px; border-bottom:1px solid var(--line); margin-top:8px; display:flex; justify-content:space-between;">
            <span>${c.isCut ? '✂️ SAVED CUT CLIPS' : '📁 ' + esc(catMap[c.category] || c.category)}</span>
            <span style="font-weight:400; color:var(--muted);">${c.isCut ? cutClipItems.length : (catCounts[c.category] || 0)} clips</span>
          </div>
        `);
        list.appendChild(catHeader);
      }

      const item = el('div', 'strip');
      if (c.isCut) {
        item.style.borderLeft = '3px solid #b5651d';
      }

      const pBtn = el('button', 'play', PLAY);
      pBtn.type = 'button';
      pBtn.setAttribute('aria-label', 'Play or pause ' + c.title);

      const meta = el('div', 'meta');
      meta.innerHTML = `
        <div class="name" style="font-weight:600; color:var(--fg); cursor:pointer;" title="Click to play or pause">${esc(c.title)}</div>
        <div class="sub" style="font-size:12px; color:var(--muted);">
          ${c.isCut ? '<span class="stk-badge" style="background:#2a1f4a; color:#c4a2ff; border:1px solid #5a3ba8; margin-right:4px;">✂️ Saved Cut</span>' : ''}
          <span style="display:inline-block; padding:1px 6px; border-radius:4px; background:var(--bg); border:1px solid var(--line); font-size:10px; font-weight:500; margin-right:4px;">${esc(catMap[c.category] || c.category)}</span>
          &middot; ${fmt(c.duration)}
          ${c.isCut ? ' &middot; <span style="color:var(--muted);">from ' + esc(c.parentTitle) + ' (' + (c.start||0).toFixed(1) + 's - ' + (c.end||0).toFixed(1) + 's' + (c.xf ? ' · loop xf ' + c.xf + 's' : '') + ')</span>' : ''}
          ${!c.isCut && c.tags && c.tags.length ? ' &middot; ' + esc(c.tags.slice(0, 3).join(', ')) : ''}
          ${c.origFile ? ' &middot; 📁 ' + esc(c.origFile) : ''}
        </div>
      `;

      const selBtn = el('button', 'btn mini primary', 'Select Clip');
      selBtn.style.padding = '6px 14px';
      selBtn.style.fontWeight = '600';
      selBtn.onclick = () => {
        stopActivePreview();
        onSelect(c.id);
        closeModal();
      };

      const track = el('div', 'track');
      const prog = el('div', 'prog', '<i style="width:0%"></i>');
      const progBar = prog.firstChild;
      const timeSpan = el('span', 'time', '0:00 / ' + fmt(c.duration));
      timeSpan.dataset.dur = '0:00 / ' + fmt(c.duration);
      track.append(prog, timeSpan);

      function togglePlay() {
        if (activePreviewAudio && activePreviewBtn === pBtn) {
          stopActivePreview();
          return;
        }
        stopActivePreview();

        if (c.isCut) {
          pBtn.innerHTML = PAUSE;
          item.classList.add('on');
          decode(c.id).then(buf => {
            const ac = (stkLive && stkLive.c) || audioCtx();
            const src = ac.createBufferSource();
            src.buffer = buf;
            src.loop = true;
            const g = ac.createGain();
            g.gain.setValueAtTime(0.85, ac.currentTime);
            src.connect(g);
            g.connect(ac.destination);
            src.start(0);

            const startTime = ac.currentTime;
            const dur = buf.duration;
            const timer = setInterval(() => {
              if (!activePreviewAudio) { clearInterval(timer); return; }
              const elapsed = (ac.currentTime - startTime) % dur;
              progBar.style.width = Math.min(100, (elapsed / dur) * 100) + '%';
              timeSpan.textContent = fmt(elapsed) + ' / ' + fmt(dur);
            }, 60);

            activePreviewAudio = {
              pause: () => {
                clearInterval(timer);
                try { src.stop(); } catch(e){}
              }
            };
            activePreviewBtn = pBtn;
            activePreviewItem = item;
            activePreviewProg = progBar;
            activePreviewTime = timeSpan;
          }).catch(err => {
            timeSpan.textContent = 'Cut decode error';
            stopActivePreview();
          });
          return;
        }

        const a = new Audio(c.file);
        a.volume = 0.85;

        a.ontimeupdate = () => {
          const d = a.duration || c.duration || 1;
          progBar.style.width = Math.min(100, (a.currentTime / d) * 100) + '%';
          timeSpan.textContent = fmt(a.currentTime) + ' / ' + fmt(d);
        };
        a.onended = () => {
          stopActivePreview();
        };
        a.onerror = () => {
          timeSpan.textContent = 'Preview error';
          stopActivePreview();
        };

        a.play().then(() => {
          activePreviewAudio = a;
          activePreviewBtn = pBtn;
          activePreviewItem = item;
          activePreviewProg = progBar;
          activePreviewTime = timeSpan;
          pBtn.innerHTML = PAUSE;
          item.classList.add('on');
        }).catch(err => {
          console.warn('HTMLAudioElement play failed, attempting WebAudio decode fallback...', err);
          decode(c.id).then(buf => {
            const ac = (stkLive && stkLive.c) || audioCtx();
            const src = ac.createBufferSource();
            src.buffer = buf;
            const g = ac.createGain();
            g.gain.setValueAtTime(0.85, ac.currentTime);
            src.connect(g);
            g.connect(ac.destination);
            src.start(0);
            activePreviewAudio = { pause: () => { try { src.stop(); } catch(e){} } };
            activePreviewBtn = pBtn;
            activePreviewItem = item;
            pBtn.innerHTML = PAUSE;
            item.classList.add('on');
            src.onended = stopActivePreview;
          }).catch(e => {
            timeSpan.textContent = 'Audio error';
            stopActivePreview();
          });
        });
      }

      pBtn.onclick = togglePlay;
      meta.querySelector('.name').onclick = togglePlay;

      prog.onclick = e => {
        if (!activePreviewAudio || activePreviewBtn !== pBtn) {
          togglePlay();
          return;
        }
        const rect = prog.getBoundingClientRect();
        const pct = Math.max(0, Math.min(1, (e.clientX - rect.left) / rect.width));
        const d = c.duration;
        if (activePreviewAudio.currentTime != null) {
          activePreviewAudio.currentTime = pct * (activePreviewAudio.duration || d);
        }
      };

      item.append(pBtn, meta, selBtn, track);
      list.appendChild(item);
    });

    if (matches.length > maxVisible) {
      const moreNote = el('div', '', '<p style="text-align:center; font-size:12px; color:var(--muted); padding:10px;">Showing top ' + maxVisible + ' of ' + matches.length + ' matching clips. Type in the search box to narrow down.</p>');
      list.appendChild(moreNote);
    }
  }

  qInput.oninput = renderPickerList;
  sortSel.onchange = e => { currentSort = e.target.value; renderPickerList(); };
  groupChk.onchange = e => { isGrouped = e.target.checked; renderPickerList(); };

  const closeModal = () => {
    stopActivePreview();
    if (modal.parentNode) document.body.removeChild(modal);
  };

  head.querySelector('button').onclick = closeModal;
  modal.onclick = e => { if (e.target === modal) closeModal(); };

  renderCategoryChips();
  renderPickerList();

  body.append(ctrlRow, chipsBar, statusRow, list);
  box.append(head, body);
  modal.appendChild(box);
  document.body.appendChild(modal);

  qInput.focus();
}

/* ---------- FLOATING MENU FOR LIBRARY & SAVED WORK CLIP ROWS ---------- */
function openSoundtrackAddMenu(c, targetBtn) {
  document.querySelectorAll('.stk-menu').forEach(m => m.remove());
  const menu = el('div', 'stk-menu');
  const rect = targetBtn.getBoundingClientRect();
  menu.style.top = (window.scrollY + rect.bottom + 4) + 'px';
  menu.style.left = Math.max(10, window.scrollX + rect.left - 40) + 'px';

  const meta = getClipOrCutMeta(c.id);
  const cut = meta ? (meta.cut || (meta.isCut ? meta : null)) : null;
  const cutFx = (cut && cut.fx) ? cut.fx : ((meta && meta.fx) ? meta.fx : {});

  const items = [
    ['+ Major Bed', () => {
      currentSoundtrack.bed.major.clip = c.id;
      currentSoundtrack.bed.major.name = c.title;
      if (cutFx.pitch != null) currentSoundtrack.bed.major.pitch = +cutFx.pitch;
      if (cutFx.speed != null) currentSoundtrack.bed.major.speed = +cutFx.speed;
      if (cut && cut.loopStart != null) currentSoundtrack.bed.major.loopStart = +cut.loopStart;
      if (cut && cut.loopEnd != null) currentSoundtrack.bed.major.loopEnd = +cut.loopEnd;
      stkFeedback('Set "' + c.title + '" as Major Bed.');
      renderSoundtrackEditor();
    }],
    ['+ Minor Bed', () => {
      currentSoundtrack.bed.minors.push({
        id: uid(),
        clip: c.id,
        name: c.title,
        vol: cutFx.vol != null ? +cutFx.vol : 0.65,
        pitch: cutFx.pitch != null ? +cutFx.pitch : 0,
        speed: cutFx.speed != null ? +cutFx.speed : 1.0,
        loopStart: (cut && cut.loopStart != null) ? +cut.loopStart : 0,
        loopEnd: (cut && cut.loopEnd != null) ? +cut.loopEnd : 0,
        fadeIn: 4,
        fadeOut: 3,
        lockedToMajor: true,
        chance: 80,
        every: 45
      });
      stkFeedback('Added "' + c.title + '" to Minor Beds.');
      renderSoundtrackEditor();
    }],
    ['+ Environmental Bed', () => {
      currentSoundtrack.env.tracks.push({
        id: uid(),
        clip: c.id,
        name: c.title,
        vol: cutFx.vol != null ? +cutFx.vol : 0.70,
        pitch: cutFx.pitch != null ? +cutFx.pitch : 0,
        speed: cutFx.speed != null ? +cutFx.speed : 1.0,
        fadeIn: 3.0,
        fadeOut: 3.0,
        continuous: true,
        stackable: true,
        every: 12,
        jitter: 4
      });
      stkFeedback('Added "' + c.title + '" to Environmental Ambience.');
      renderSoundtrackEditor();
    }],
    ['+ Episodic Sting (>5 min)', () => {
      currentSoundtrack.stings.push({
        id: uid(),
        clip: c.id,
        name: c.title,
        vol: cutFx.vol != null ? +cutFx.vol : 0.80,
        interval: 300,
        jitterPct: 40,
        chance: 85,
        pitch: cutFx.pitch != null ? +cutFx.pitch : 0,
        pitchVar: 0,
        pan: cutFx.pan != null ? +cutFx.pan : 0,
        panVar: 0,
        speed: cutFx.speed != null ? +cutFx.speed : 1.0,
        verb: cutFx.verb != null ? +cutFx.verb : 0.15,
        lowcut: cutFx.lowcut != null ? +cutFx.lowcut : 20,
        highcut: cutFx.highcut != null ? +cutFx.highcut : 20000,
        reverse: cutFx.reverse != null ? !!cutFx.reverse : false
      });
      stkFeedback('Added "' + c.title + '" as Sting.');
      renderSoundtrackEditor();
    }],
    ['+ Combat Danger Track', () => {
      ensureCombatTracks(currentSoundtrack.combat);
      currentSoundtrack.combat.dangerTracks.push({
        id: uid(),
        clip: c.id,
        name: c.title,
        vol: cutFx.vol != null ? +cutFx.vol : 0.85,
        pitch: cutFx.pitch != null ? +cutFx.pitch : 0,
        speed: cutFx.speed != null ? +cutFx.speed : 1.0,
        loopStart: (cut && cut.loopStart != null) ? +cut.loopStart : 0,
        loopEnd: (cut && cut.loopEnd != null) ? +cut.loopEnd : 0,
        fadeIn: 3,
        fadeOut: 3
      });
      stkFeedback('Added "' + c.title + '" to Danger Tracks.');
      renderSoundtrackEditor();
    }],
    ['+ Full Combat Track', () => {
      ensureCombatTracks(currentSoundtrack.combat);
      currentSoundtrack.combat.fullCombatTracks.push({
        id: uid(),
        clip: c.id,
        name: c.title,
        vol: cutFx.vol != null ? +cutFx.vol : 0.95,
        pitch: cutFx.pitch != null ? +cutFx.pitch : 0,
        speed: cutFx.speed != null ? +cutFx.speed : 1.0,
        loopStart: (cut && cut.loopStart != null) ? +cut.loopStart : 0,
        loopEnd: (cut && cut.loopEnd != null) ? +cut.loopEnd : 0,
        fadeIn: 2,
        fadeOut: 3
      });
      stkFeedback('Added "' + c.title + '" to Full Combat Tracks.');
      renderSoundtrackEditor();
    }]
  ];

  items.forEach(([label, fn]) => {
    const b = el('button', '', esc(label));
    b.onclick = () => { fn(); menu.remove(); };
    menu.appendChild(b);
  });

  const closeHandler = ev => { if (!menu.contains(ev.target) && ev.target !== targetBtn) { menu.remove(); window.removeEventListener('click', closeHandler); } };
  setTimeout(() => window.addEventListener('click', closeHandler), 10);
  document.body.appendChild(menu);
}

/* ---------- SOUNDTRACK EDITOR UI RENDERING ---------- */

function updatePacingDisplay() {
  const stk = currentSoundtrack;
  if (!stk || !stk.bed || !stk.bed.major) return;
  const mb = stk.bed.major;
  const cycle = Math.max(20, mb.cycle || 90);
  const duty = Math.max(10, Math.min(100, mb.duty != null ? mb.duty : 70));
  const purePct = Math.max(0, Math.min(100, mb.silencePurePct != null ? mb.silencePurePct : 0));

  const musicSec = Math.round(cycle * (duty / 100));
  const breakSec = cycle - musicSec;
  const pureSec = Math.round(breakSec * (purePct / 100));
  const ambSec = breakSec - pureSec;

  const musicPct = duty;
  const ambPct = Math.round((ambSec / cycle) * 100);
  const pureTotalPct = Math.max(0, 100 - musicPct - ambPct);

  if ($('stk-major-duty')) $('stk-major-duty').value = duty;
  if ($('stk-major-duty-val')) $('stk-major-duty-val').textContent = duty + '%';
  if ($('stk-major-cycle')) $('stk-major-cycle').value = cycle;
  if ($('stk-major-cycle-val')) $('stk-major-cycle-val').textContent = cycle + 's';

  if ($('stk-major-purepct')) $('stk-major-purepct').value = purePct;
  if ($('stk-major-purepct-val')) {
    if (purePct === 0) $('stk-major-purepct-val').textContent = '100% Amb';
    else if (purePct === 100) $('stk-major-purepct-val').textContent = '100% Silence';
    else $('stk-major-purepct-val').textContent = purePct + '% Pure';
  }

  // Update visual bar
  if ($('stk-bar-music')) $('stk-bar-music').style.width = musicPct + '%';
  if ($('stk-bar-amb')) $('stk-bar-amb').style.width = ambPct + '%';
  if ($('stk-bar-pure')) $('stk-bar-pure').style.width = pureTotalPct + '%';

  // Update labels
  if ($('stk-bar-music-lbl')) $('stk-bar-music-lbl').textContent = '🎵 Music: ' + musicSec + 's (' + musicPct + '%)';
  if ($('stk-bar-amb-lbl')) $('stk-bar-amb-lbl').textContent = '🍃 Ambience Breather: ' + ambSec + 's (' + ambPct + '%)';
  if ($('stk-bar-pure-lbl')) $('stk-bar-pure-lbl').textContent = '🤫 Total Silence: ' + pureSec + 's (' + pureTotalPct + '%)';

  // Highlight active break toggle button
  const btnAmb = $('stk-break-amb');
  const btnSplit = $('stk-break-split');
  const btnPure = $('stk-break-pure');
  if (btnAmb && btnSplit && btnPure) {
    btnAmb.classList.toggle('primary', purePct === 0);
    btnSplit.classList.toggle('primary', purePct > 0 && purePct < 100);
    btnPure.classList.toggle('primary', purePct === 100);
  }
}

function renderSoundtrackEditor() {
  if (typeof registerAllCutsToClips === 'function') registerAllCutsToClips();
  if (typeof currentSoundtrack === 'undefined' || !currentSoundtrack) return;
  const stk = currentSoundtrack;
  ensureCombatTracks(stk.combat);
  if (typeof persistActiveSoundtrack === 'function') persistActiveSoundtrack();

  // Master fields & Beat Quantization
  if ($('stk-master')) $('stk-master').value = stk.masterVol || 0.9;
  if ($('stk-master-val')) $('stk-master-val').textContent = Math.round((stk.masterVol || 0.9) * 100) + '%';

  ensureSoundtrackDefaults(stk);
  if ($('stk-master-bpm')) $('stk-master-bpm').value = stk.bpm || 120;
  if ($('stk-master-meter')) $('stk-master-meter').value = stk.meter || 4;
  if ($('stk-quantize-mode')) $('stk-quantize-mode').value = stk.quantize || 'bar';

  // Tier 5 Transitions Deck rendering
  const tr = stk.transitions || {};
  const rMeta = getClipOrCutMeta(tr.riserClip);
  const hMeta = getClipOrCutMeta(tr.hitClip);
  const tMeta = getClipOrCutMeta(tr.tailClip);

  if ($('stk-riser-name')) $('stk-riser-name').textContent = (rMeta && rMeta.title) ? rMeta.title : (tr.riserClip || 'None selected');
  if ($('stk-riser-sub')) $('stk-riser-sub').textContent = rMeta ? ((rMeta.category || 'sfx') + ' · ' + fmt(rMeta.duration)) : 'Select anticipation riser';
  if ($('stk-riser-lead')) $('stk-riser-lead').value = tr.riserLeadTime != null ? tr.riserLeadTime : 2.0;
  if ($('stk-riser-lead-val')) $('stk-riser-lead-val').textContent = (tr.riserLeadTime != null ? tr.riserLeadTime : 2.0).toFixed(2) + 's';

  if ($('stk-hit-name')) $('stk-hit-name').textContent = (hMeta && hMeta.title) ? hMeta.title : (tr.hitClip || 'None selected');
  if ($('stk-hit-sub')) $('stk-hit-sub').textContent = hMeta ? ((hMeta.category || 'sfx') + ' · ' + fmt(hMeta.duration)) : 'Select downbeat impact braam';

  if ($('stk-tail-name')) $('stk-tail-name').textContent = (tMeta && tMeta.title) ? tMeta.title : (tr.tailClip || 'None selected');
  if ($('stk-tail-sub')) $('stk-tail-sub').textContent = tMeta ? ((tMeta.category || 'sfx') + ' · ' + fmt(tMeta.duration)) : 'Select combat exit wind-down';

  if ($('stk-trans-vol')) $('stk-trans-vol').value = tr.vol != null ? tr.vol : 0.90;
  if ($('stk-trans-vol-val')) $('stk-trans-vol-val').textContent = Math.round((tr.vol != null ? tr.vol : 0.90) * 100) + '%';
  if ($('stk-trans-auto-combat')) $('stk-trans-auto-combat').checked = tr.autoOnCombat !== false;
  if ($('stk-trans-auto-xfade')) $('stk-trans-auto-xfade').checked = tr.autoOnXfade !== false;
  if ($('stk-trans-spectral-lpf')) $('stk-trans-spectral-lpf').checked = tr.filterSweep !== false;

  // Major Bed
  const mb = stk.bed.major || {};
  const mMeta = getClipOrCutMeta(mb.clip);
  const mTitle = (mMeta && mMeta.title) ? mMeta.title : (mb.name || mb.clip || 'None selected');
  const mDur = (mMeta && mMeta.duration) ? fmt(mMeta.duration) : '';
  if ($('stk-major-name')) $('stk-major-name').textContent = mTitle;
  if ($('stk-major-sub')) {
    const badge = getIntroLoopBadge(mb, mMeta ? mMeta.duration : 0);
    const baseInfo = mMeta ? ((mMeta.isCut ? 'Saved Cut' : mMeta.category) + (mDur ? ' · ' + mDur : '') + (mMeta.origFile ? ' · 📁 ' + mMeta.origFile : '')) : 'Select a musical bed clip';
    $('stk-major-sub').innerHTML = esc(baseInfo) + (badge ? (' ' + badge) : '');
  }
  if ($('stk-major-vol')) $('stk-major-vol').value = mb.vol || 0.85;
  if ($('stk-major-vol-val')) $('stk-major-vol-val').textContent = Math.round((mb.vol || 0.85) * 100) + '%';
  const mbSpd = mb.speed != null ? mb.speed : 1.0;
  const mbPitch = mb.pitch != null ? mb.pitch : 0.0;
  if ($('stk-major-spd')) $('stk-major-spd').value = mbSpd;
  if ($('stk-major-spd-val')) $('stk-major-spd-val').textContent = mbSpd.toFixed(4) + 'x';
  if ($('stk-major-pitch')) $('stk-major-pitch').value = mbPitch;
  if ($('stk-major-pitch-val')) $('stk-major-pitch-val').textContent = (mbPitch > 0 ? '+' : '') + mbPitch.toFixed(1) + ' st';
  if ($('stk-major-fin')) $('stk-major-fin').value = mb.fadeIn || 6.0;
  if ($('stk-major-fin-val')) $('stk-major-fin-val').textContent = (mb.fadeIn || 6.0).toFixed(1) + 's';
  if ($('stk-major-fout')) $('stk-major-fout').value = mb.fadeOut || 5.0;
  if ($('stk-major-fout-val')) $('stk-major-fout-val').textContent = (mb.fadeOut || 5.0).toFixed(1) + 's';
  updatePacingDisplay();

  // Minor Beds List
  const minorsList = $('stk-minors-list');
  if (minorsList) {
    minorsList.textContent = '';
    (stk.bed.minors || []).forEach((m, idx) => {
      const meta = getClipOrCutMeta(m.clip);
      const title = (meta && meta.title) ? meta.title : (m.name || m.clip);
      const durStr = (meta && meta.duration) ? fmt(meta.duration) : '';
      const card = el('div', 'stk-subitem');
      card.innerHTML = `
        <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:8px;">
          <div style="display:flex; align-items:center; gap:8px; flex-wrap:wrap;">
            <span class="stk-badge b-bed">Minor Bed #${idx+1}</span>
            <strong style="color:var(--fg);">${esc(title)}</strong>
            ${durStr ? `<span style="font-size:11px; color:var(--muted);">(${durStr})</span>` : ''}
            ${getIntroLoopBadge(m, meta ? meta.duration : 0)}
          </div>
          <div style="display:flex; align-items:center; gap:8px; flex-wrap:wrap;">
            <button type="button" class="btn mini stk-m-intro" title="Specify an intro section or separate intro clip before looping">🔁 Intro &amp; Loop</button>
            <button type="button" class="btn mini stk-m-align" title="Calculate exact mathematical ratio to align beat/tempo">⚡ Auto-Align Ratio</button>
            <label class="check" style="margin:0; font-size:12px;" title="When checked, fades in and out locked to the Major Bed active phase. When unchecked, plays independently.">
              <input type="checkbox" class="stk-m-lock" ${m.lockedToMajor ? 'checked' : ''}> Lock to Major Bed
            </label>
            <button type="button" class="btn mini stk-m-del">&times; Remove</button>
          </div>
        </div>
        <div class="stk-ctrl-grid" style="margin-top:4px;">
          <div class="sl">
            <div class="sl-top"><span>Track Volume</span><output>${Math.round((m.vol||0.65)*100)}%</output></div>
            <input type="range" class="stk-m-vol" min="0" max="1.5" step="0.05" value="${m.vol||0.65}">
          </div>
          <div class="sl">
            <div class="sl-top"><span>Speed Ratio</span><output>${(m.speed != null ? m.speed : 1.0).toFixed(4)}x</output></div>
            <input type="range" class="stk-m-spd" min="0.25" max="3.0" step="0.0001" value="${m.speed != null ? m.speed : 1.0}">
          </div>
          <div class="sl">
            <div class="sl-top"><span>Pitch Shift</span><output>${(m.pitch || 0) > 0 ? '+' : ''}${(m.pitch || 0).toFixed(1)} st</output></div>
            <input type="range" class="stk-m-pitch" min="-12" max="12" step="0.5" value="${m.pitch || 0}">
          </div>
          <div class="sl">
            <div class="sl-top"><span>Fade In</span><output>${(m.fadeIn||4).toFixed(1)}s</output></div>
            <input type="range" class="stk-m-fin" min="0.5" max="15" step="0.5" value="${m.fadeIn||4}">
          </div>
          <div class="sl">
            <div class="sl-top"><span>Fade Out</span><output>${(m.fadeOut||3).toFixed(1)}s</output></div>
            <input type="range" class="stk-m-fout" min="0.5" max="15" step="0.5" value="${m.fadeOut||3}">
          </div>
        </div>
      `;
      card.querySelector('.stk-m-intro').onclick = () => openIntroLoopModal(m, 'minorBed');
      card.querySelector('.stk-m-align').onclick = () => openAutoAlignModal(m, 'minorBed');
      card.querySelector('.stk-m-lock').onchange = e => { m.lockedToMajor = e.target.checked; renderSoundtrackEditor(); };
      card.querySelector('.stk-m-vol').oninput = e => {
        m.vol = +e.target.value;
        e.target.previousElementSibling.lastChild.textContent = Math.round(m.vol*100) + '%';
        if (m.__nodeGain) m.__nodeGain.gain.setValueAtTime(m.vol, (stkLive && stkLive.c) ? stkLive.c.currentTime : 0);
      };
      card.querySelector('.stk-m-spd').oninput = e => {
        m.speed = +e.target.value;
        m.__userSpeed = true;
        e.target.previousElementSibling.lastChild.textContent = m.speed.toFixed(4) + 'x';
        if (m.__nodeSrc) {
          if (m.__nodeShifter) {
            m.__nodeSrc.playbackRate.value = m.speed;
          } else {
            const p = m.pitch || 0;
            m.__nodeSrc.playbackRate.value = m.speed * Math.pow(2, p / 12);
          }
        }
      };
      card.querySelector('.stk-m-pitch').oninput = e => {
        m.pitch = +e.target.value;
        m.__userPitch = true;
        e.target.previousElementSibling.lastChild.textContent = (m.pitch > 0 ? '+' : '') + m.pitch.toFixed(1) + ' st';
        if (m.__nodeShifter && m.__nodeShifter.setPitch) {
          m.__nodeShifter.setPitch(m.pitch);
        } else if (m.__nodeSrc) {
          const s = m.speed || 1.0;
          m.__nodeSrc.playbackRate.value = s * Math.pow(2, m.pitch / 12);
        }
      };
      card.querySelector('.stk-m-fin').oninput = e => { m.fadeIn = +e.target.value; e.target.previousElementSibling.lastChild.textContent = m.fadeIn.toFixed(1) + 's'; };
      card.querySelector('.stk-m-fout').oninput = e => { m.fadeOut = +e.target.value; e.target.previousElementSibling.lastChild.textContent = m.fadeOut.toFixed(1) + 's'; };
      card.querySelector('.stk-m-del').onclick = () => { stk.bed.minors.splice(idx, 1); renderSoundtrackEditor(); if (stkLive) playSoundtrack(); };
      minorsList.appendChild(card);
    });
  }

  // Environmental Ambience
  if ($('stk-env-duckvol')) $('stk-env-duckvol').value = stk.env.duckVol != null ? stk.env.duckVol : 0.40;
  if ($('stk-env-duckvol-val')) $('stk-env-duckvol-val').textContent = Math.round((stk.env.duckVol != null ? stk.env.duckVol : 0.40) * 100) + '%';

  const envsList = $('stk-envs-list');
  if (envsList) {
    envsList.textContent = '';
    (stk.env.tracks || []).forEach((ev, idx) => {
      const meta = getClipOrCutMeta(ev.clip);
      const title = (meta && meta.title) ? meta.title : (ev.name || ev.clip);
      const durStr = (meta && meta.duration) ? fmt(meta.duration) : '';
      const card = el('div', 'stk-subitem');
      card.innerHTML = `
        <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:8px;">
          <div style="display:flex; align-items:center; gap:8px;">
            <span class="stk-badge b-env">Env Bed #${idx+1}</span>
            <strong style="color:var(--fg);">${esc(title)}</strong>
            ${durStr ? `<span style="font-size:11px; color:var(--muted);">(${durStr})</span>` : ''}
            ${ev.stackable === false ? '<span class="stk-badge" style="background:#3b2d18; color:#f0ad4e; border:1px solid #735123;">Non-Stackable (Exclusive)</span>' : '<span class="stk-badge" style="background:#182b22; color:#52c77d; border:1px solid #2a523b;">Stackable</span>'}
          </div>
          <div style="display:flex; align-items:center; gap:12px; flex-wrap:wrap;">
            <label class="check" style="margin:0; font-size:12px;" title="When checked, loops continuously. When unchecked, plays intermittently.">
              <input type="checkbox" class="stk-e-loop" ${ev.continuous ? 'checked' : ''}> Continuous Loop
            </label>
            <label class="check" style="margin:0; font-size:12px;" title="When unchecked (Non-stackable), no other environmental clip can start or play while this is playing.">
              <input type="checkbox" class="stk-e-stack" ${ev.stackable !== false ? 'checked' : ''}> Stackable
            </label>
            <button type="button" class="btn mini stk-e-del">&times; Remove</button>
          </div>
        </div>
        <div class="stk-ctrl-grid" style="margin-top:4px;">
          <div class="sl">
            <div class="sl-top"><span>Track Volume</span><output>${Math.round((ev.vol||0.7)*100)}%</output></div>
            <input type="range" class="stk-e-vol" min="0" max="1.5" step="0.05" value="${ev.vol||0.7}">
          </div>
          <div class="sl">
            <div class="sl-top"><span>Fade In</span><output>${(ev.fadeIn != null ? ev.fadeIn : 3.0).toFixed(1)}s</output></div>
            <input type="range" class="stk-e-fin" min="0.1" max="15" step="0.5" value="${ev.fadeIn != null ? ev.fadeIn : 3.0}">
          </div>
          <div class="sl">
            <div class="sl-top"><span>Fade Out</span><output>${(ev.fadeOut != null ? ev.fadeOut : 3.0).toFixed(1)}s</output></div>
            <input type="range" class="stk-e-fout" min="0.1" max="15" step="0.5" value="${ev.fadeOut != null ? ev.fadeOut : 3.0}">
          </div>
          ${!ev.continuous ? `
          <div class="sl">
            <div class="sl-top"><span>Active Duration</span><output>${ev.dur||15}s</output></div>
            <input type="range" class="stk-e-dur" min="3" max="60" step="1" value="${ev.dur||15}">
          </div>
          <div class="sl">
            <div class="sl-top"><span>Interval</span><output>${ev.every||45}s</output></div>
            <input type="range" class="stk-e-every" min="10" max="180" step="5" value="${ev.every||45}">
          </div>
          ` : ''}
        </div>
      `;
      card.querySelector('.stk-e-loop').onchange = e => { ev.continuous = e.target.checked; renderSoundtrackEditor(); };
      card.querySelector('.stk-e-stack').onchange = e => {
        ev.stackable = e.target.checked;
        renderSoundtrackEditor();
        stkFeedback(ev.stackable ? 'Track set to Stackable (overlapping allowed)' : 'Track set to Non-Stackable (Exclusive: blocks other environment clips)');
      };
      card.querySelector('.stk-e-vol').oninput = e => { ev.vol = +e.target.value; e.target.previousElementSibling.lastChild.textContent = Math.round(ev.vol*100) + '%'; };
      if (card.querySelector('.stk-e-fin')) {
        card.querySelector('.stk-e-fin').oninput = e => {
          ev.fadeIn = +e.target.value;
          e.target.previousElementSibling.lastChild.textContent = ev.fadeIn.toFixed(1) + 's';
        };
      }
      if (card.querySelector('.stk-e-fout')) {
        card.querySelector('.stk-e-fout').oninput = e => {
          ev.fadeOut = +e.target.value;
          e.target.previousElementSibling.lastChild.textContent = ev.fadeOut.toFixed(1) + 's';
        };
      }
      if (card.querySelector('.stk-e-dur')) {
        card.querySelector('.stk-e-dur').oninput = e => { ev.dur = +e.target.value; e.target.previousElementSibling.lastChild.textContent = ev.dur + 's'; };
      }
      if (card.querySelector('.stk-e-every')) {
        card.querySelector('.stk-e-every').oninput = e => { ev.every = +e.target.value; e.target.previousElementSibling.lastChild.textContent = ev.every + 's'; };
      }
      card.querySelector('.stk-e-del').onclick = () => { stk.env.tracks.splice(idx, 1); renderSoundtrackEditor(); };
      envsList.appendChild(card);
    });
  }

  // Episodic Stings List
  const stingsList = $('stk-stings-list');
  if (stingsList) {
    stingsList.textContent = '';
    (stk.stings || []).forEach((stg, idx) => {
      const meta = getClipOrCutMeta(stg.clip);
      const title = (meta && meta.title) ? meta.title : (stg.name || stg.clip);
      const sFx = getTrackEffectiveFx(stg);
      if (stg.pitch == null) stg.pitch = sFx.pitch;
      if (stg.speed == null) stg.speed = sFx.speed;
      const durStr = (meta && meta.duration) ? fmt(meta.duration / (sFx.speed || 1)) : '';
      const card = el('div', 'stk-subitem');
      card.innerHTML = `
        <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:8px;">
          <div style="display:flex; align-items:center; gap:8px;">
            <span class="stk-badge b-sting">Sting #${idx+1}</span>
            <strong style="color:var(--fg);">${esc(title)}</strong>
            ${durStr ? `<span style="font-size:11px; color:var(--muted);">(${durStr})</span>` : ''}
          </div>
          <div style="display:flex; align-items:center; gap:8px;">
            <button type="button" class="btn mini stk-s-test">▶ Test Trigger</button>
            <button type="button" class="btn mini stk-s-del">&times; Remove</button>
          </div>
        </div>
        <div class="stk-ctrl-grid" style="margin-top:4px;">
          <div class="sl">
            <div class="sl-top"><span>Volume</span><output>${Math.round((stg.vol||0.8)*100)}%</output></div>
            <input type="range" class="stk-s-vol" min="0" max="1.5" step="0.05" value="${stg.vol||0.8}">
          </div>
          <div class="sl">
            <div class="sl-top"><span>Interval (~min)</span><output>${Math.round((stg.interval||300)/60)}m (${stg.interval||300}s)</output></div>
            <input type="range" class="stk-s-int" min="30" max="900" step="15" value="${stg.interval||300}">
          </div>
          <div class="sl">
            <div class="sl-top"><span>Timing Jitter (&plusmn;%)</span><output>${stg.jitterPct||40}%</output></div>
            <input type="range" class="stk-s-jit" min="0" max="80" step="5" value="${stg.jitterPct||40}">
          </div>
          <div class="sl">
            <div class="sl-top"><span>Trigger Chance</span><output>${stg.chance||85}%</output></div>
            <input type="range" class="stk-s-chn" min="10" max="100" step="5" value="${stg.chance||85}">
          </div>
        </div>
        <div class="stk-ctrl-grid" style="margin-top:8px; padding-top:8px; border-top:1px dashed var(--line);">
          <div class="sl">
            <div class="sl-top"><span style="color:var(--accent); font-weight:600;">Speed / Slowing</span><output>${(+sFx.speed).toFixed(2)}x</output></div>
            <input type="range" class="stk-s-speed" min="0.25" max="2.0" step="0.05" value="${+sFx.speed}">
          </div>
          <div class="sl">
            <div class="sl-top"><span>Pitch Shift</span><output>${+sFx.pitch >= 0 ? '+' : ''}${+sFx.pitch} st</output></div>
            <input type="range" class="stk-s-pitch" min="-24" max="24" step="1" value="${+sFx.pitch}">
          </div>
          <div class="sl">
            <div class="sl-top"><span style="color:var(--accent); font-weight:600;">Pitch Var (&plusmn;st)</span><output>${fmtPitchVar(+sFx.pitchVar)}</output></div>
            <input type="range" class="stk-s-pitchvar" min="0" max="12" step="0.5" value="${+sFx.pitchVar}">
          </div>
          <div class="sl">
            <div class="sl-top"><span>Stereo Pan</span><output>${fmtPan(+sFx.pan)}</output></div>
            <input type="range" class="stk-s-pan" min="-1" max="1" step="0.05" value="${+sFx.pan}">
          </div>
          <div class="sl">
            <div class="sl-top"><span style="color:var(--accent); font-weight:600;">Pan Var (&plusmn;)</span><output>${fmtPanVar(+sFx.panVar)}</output></div>
            <input type="range" class="stk-s-panvar" min="0" max="1" step="0.05" value="${+sFx.panVar}">
          </div>
          <div class="sl">
            <div class="sl-top"><span>Reverb</span><output>${Math.round((+sFx.verb)*100)}%</output></div>
            <input type="range" class="stk-s-verb" min="0" max="1.0" step="0.05" value="${+sFx.verb}">
          </div>
          <div class="sl">
            <div class="sl-top"><span>Lowcut</span><output>${Math.round(+sFx.lowcut)} Hz</output></div>
            <input type="range" class="stk-s-lowcut" min="20" max="1000" step="10" value="${+sFx.lowcut}">
          </div>
          <div class="sl">
            <div class="sl-top"><span>Highcut</span><output>${Math.round(+sFx.highcut)} Hz</output></div>
            <input type="range" class="stk-s-highcut" min="1000" max="20000" step="200" value="${+sFx.highcut}">
          </div>
          <div style="display:flex; align-items:flex-end; padding-bottom:4px;">
            <button type="button" class="btn mini stk-s-rev" aria-pressed="${!!sFx.isRev}" style="font-weight:600; width:100%;">
              ${sFx.isRev ? '⏪ Reversed' : '▶ Forward'}
            </button>
          </div>
        </div>
      `;
      card.querySelector('.stk-s-test').onclick = () => triggerStingOneShot(stg);
      card.querySelector('.stk-s-vol').oninput = e => { stg.vol = +e.target.value; e.target.previousElementSibling.lastChild.textContent = Math.round(stg.vol*100) + '%'; persistActiveSoundtrack(); };
      card.querySelector('.stk-s-int').oninput = e => { stg.interval = +e.target.value; e.target.previousElementSibling.lastChild.textContent = Math.round(stg.interval/60) + 'm (' + stg.interval + 's)'; persistActiveSoundtrack(); };
      card.querySelector('.stk-s-jit').oninput = e => { stg.jitterPct = +e.target.value; e.target.previousElementSibling.lastChild.textContent = stg.jitterPct + '%'; persistActiveSoundtrack(); };
      card.querySelector('.stk-s-chn').oninput = e => { stg.chance = +e.target.value; e.target.previousElementSibling.lastChild.textContent = stg.chance + '%'; persistActiveSoundtrack(); };
      card.querySelector('.stk-s-speed').oninput = e => { stg.speed = +e.target.value; stg.__userSpeed = true; e.target.previousElementSibling.lastChild.textContent = (+e.target.value).toFixed(2) + 'x'; persistActiveSoundtrack(); };
      card.querySelector('.stk-s-pitch').oninput = e => { stg.pitch = +e.target.value; stg.__userPitch = true; e.target.previousElementSibling.lastChild.textContent = (+e.target.value >= 0 ? '+' : '') + e.target.value + ' st'; persistActiveSoundtrack(); };
      card.querySelector('.stk-s-pitchvar').oninput = e => { stg.pitchVar = +e.target.value; e.target.previousElementSibling.lastChild.textContent = fmtPitchVar(stg.pitchVar); persistActiveSoundtrack(); };
      card.querySelector('.stk-s-pan').oninput = e => { stg.pan = +e.target.value; e.target.previousElementSibling.lastChild.textContent = fmtPan(stg.pan); persistActiveSoundtrack(); };
      card.querySelector('.stk-s-panvar').oninput = e => { stg.panVar = +e.target.value; e.target.previousElementSibling.lastChild.textContent = fmtPanVar(stg.panVar); persistActiveSoundtrack(); };
      card.querySelector('.stk-s-verb').oninput = e => { stg.verb = +e.target.value; e.target.previousElementSibling.lastChild.textContent = Math.round(+e.target.value * 100) + '%'; persistActiveSoundtrack(); };
      card.querySelector('.stk-s-lowcut').oninput = e => { stg.lowcut = +e.target.value; e.target.previousElementSibling.lastChild.textContent = Math.round(+e.target.value) + ' Hz'; persistActiveSoundtrack(); };
      card.querySelector('.stk-s-highcut').oninput = e => { stg.highcut = +e.target.value; e.target.previousElementSibling.lastChild.textContent = Math.round(+e.target.value) + ' Hz'; persistActiveSoundtrack(); };
      card.querySelector('.stk-s-rev').onclick = e => {
        stg.reverse = !stg.reverse;
        e.target.setAttribute('aria-pressed', stg.reverse);
        e.target.textContent = stg.reverse ? '⏪ Reversed' : '▶ Forward';
        persistActiveSoundtrack();
      };
      card.querySelector('.stk-s-del').onclick = () => { stk.stings.splice(idx, 1); renderSoundtrackEditor(); };
      stingsList.appendChild(card);
    });
  }

  // Combat Section Rendering
  if ($('stk-combat-additive')) {
    $('stk-combat-additive').checked = stk.combat.layerProgression !== false;
    $('stk-combat-additive').onchange = e => {
      stk.combat.layerProgression = e.target.checked;
      stkFeedback(e.target.checked ? 'Additive progression: Full Combat layers over Danger.' : 'Exclusive: Full Combat plays alone.');
    };
  }

  if ($('stk-combat-bedvol')) {
    $('stk-combat-bedvol').value = stk.combat.bedVol != null ? stk.combat.bedVol : 0.25;
    if ($('stk-combat-bedvol-val')) $('stk-combat-bedvol-val').textContent = Math.round((stk.combat.bedVol != null ? stk.combat.bedVol : 0.25) * 100) + '%';
    $('stk-combat-bedvol').oninput = e => {
      stk.combat.bedVol = +e.target.value;
      if ($('stk-combat-bedvol-val')) $('stk-combat-bedvol-val').textContent = Math.round(stk.combat.bedVol * 100) + '%';
    };
  }

  if ($('stk-combat-envvol')) {
    $('stk-combat-envvol').value = stk.combat.envVol != null ? stk.combat.envVol : 0.35;
    if ($('stk-combat-envvol-val')) $('stk-combat-envvol-val').textContent = Math.round((stk.combat.envVol != null ? stk.combat.envVol : 0.35) * 100) + '%';
    $('stk-combat-envvol').oninput = e => {
      stk.combat.envVol = +e.target.value;
      if ($('stk-combat-envvol-val')) $('stk-combat-envvol-val').textContent = Math.round(stk.combat.envVol * 100) + '%';
    };
  }

  if ($('stk-combat-hold')) {
    $('stk-combat-hold').value = stk.combat.holdTail || 5.0;
    if ($('stk-combat-hold-val')) $('stk-combat-hold-val').textContent = (stk.combat.holdTail || 5.0).toFixed(1) + 's';
    $('stk-combat-hold').oninput = e => {
      stk.combat.holdTail = +e.target.value;
      if ($('stk-combat-hold-val')) $('stk-combat-hold-val').textContent = stk.combat.holdTail.toFixed(1) + 's';
    };
  }

  const curC = stk.combat.intensity || 0;
  ['stk-combat-off', 'stk-combat-danger', 'stk-combat-full'].forEach((id, i) => {
    if ($(id)) $(id).setAttribute('aria-pressed', i === curC ? 'true' : 'false');
  });

  // Render Danger Tracks
  const dList = $('stk-danger-tracks-list');
  if (dList) {
    dList.textContent = '';
    if (!stk.combat.dangerTracks.length) {
      dList.innerHTML = '<div style="font-size:12px; color:var(--muted); font-style:italic; padding:8px 4px;">No danger tracks. Click "+ Add Danger Clip".</div>';
    } else {
      stk.combat.dangerTracks.forEach((tr, idx) => {
        const meta = getClipOrCutMeta(tr.clip);
        const title = (meta && meta.title) ? meta.title : (tr.name || tr.clip);
        const durStr = (meta && meta.duration) ? fmt(meta.duration) : '';
        const trFx = getTrackEffectiveFx(tr);
        const card = el('div', 'stk-subitem');
        card.style.borderLeft = '3px solid #f0ad4e';
        card.innerHTML = `
          <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:6px;">
            <div style="display:flex; align-items:center; gap:6px;">
              <span class="stk-badge" style="background:#3b2d18; color:#f0ad4e; border:1px solid #735123;">Danger #${idx+1}</span>
              <strong style="color:var(--fg); font-size:13px;">${esc(title)}</strong>
              ${durStr ? `<span style="font-size:11px; color:var(--muted);">(${durStr})</span>` : ''}
              ${getIntroLoopBadge(tr, meta ? meta.duration : 0)}
            </div>
            <div style="display:flex; align-items:center; gap:6px; flex-wrap:wrap;">
              <button type="button" class="btn mini stk-c-intro" title="Specify an intro section or separate intro clip before looping">🔁 Intro &amp; Loop</button>
              <button type="button" class="btn mini primary stk-c-align" title="Auto-align time ratio to another track (e.g. ancient signal) or snap to Master BPM">⚡ Auto-Align Ratio</button>
              <button type="button" class="btn mini stk-c-del">&times; Remove</button>
            </div>
          </div>
          <div class="stk-ctrl-grid" style="margin-top:6px;">
            <div class="sl">
              <div class="sl-top"><span>Volume</span><output>${Math.round((tr.vol||0.85)*100)}%</output></div>
              <input type="range" class="stk-c-vol" min="0" max="1.5" step="0.05" value="${tr.vol||0.85}">
            </div>
            <div class="sl">
              <div class="sl-top"><span>Speed Ratio</span><output>${(trFx.speed||1.0).toFixed(4)}x</output></div>
              <input type="range" class="stk-c-spd" min="0.25" max="3.0" step="0.005" value="${trFx.speed||1.0}">
            </div>
            <div class="sl">
              <div class="sl-top"><span>Pitch Shift</span><output>${(trFx.pitch||0) > 0 ? '+' : ''}${(trFx.pitch||0).toFixed(1)} st</output></div>
              <input type="range" class="stk-c-pitch" min="-12" max="12" step="0.5" value="${trFx.pitch||0}">
            </div>
            <div class="sl">
              <div class="sl-top"><span>Fade In</span><output>${(tr.fadeIn!=null?tr.fadeIn:3).toFixed(1)}s</output></div>
              <input type="range" class="stk-c-fin" min="0.1" max="10" step="0.5" value="${tr.fadeIn!=null?tr.fadeIn:3}">
            </div>
            <div class="sl">
              <div class="sl-top"><span>Fade Out</span><output>${(tr.fadeOut!=null?tr.fadeOut:3).toFixed(1)}s</output></div>
              <input type="range" class="stk-c-fout" min="0.1" max="10" step="0.5" value="${tr.fadeOut!=null?tr.fadeOut:3}">
            </div>
          </div>
        `;
        card.querySelector('.stk-c-vol').oninput = e => {
          tr.vol = +e.target.value;
          e.target.previousElementSibling.lastChild.textContent = Math.round(tr.vol * 100) + '%';
          if (tr.__nodeGain) tr.__nodeGain.gain.setValueAtTime(tr.vol, (stkLive && stkLive.c) ? stkLive.c.currentTime : 0);
        };
        card.querySelector('.stk-c-spd').oninput = e => {
          tr.speed = +e.target.value;
          tr.__userSpeed = true;
          e.target.previousElementSibling.lastChild.textContent = tr.speed.toFixed(4) + 'x';
          if (tr.__nodeSrc) {
            if (tr.__nodeShifter) {
              tr.__nodeSrc.playbackRate.value = tr.speed;
            } else {
              const p = tr.pitch || 0;
              tr.__nodeSrc.playbackRate.value = tr.speed * Math.pow(2, p / 12);
            }
          }
        };
        card.querySelector('.stk-c-pitch').oninput = e => {
          tr.pitch = +e.target.value;
          tr.__userPitch = true;
          e.target.previousElementSibling.lastChild.textContent = (tr.pitch > 0 ? '+' : '') + tr.pitch.toFixed(1) + ' st';
          if (tr.__nodeShifter && tr.__nodeShifter.setPitch) {
            tr.__nodeShifter.setPitch(tr.pitch);
          } else if (tr.__nodeSrc) {
            const s = tr.speed || 1.0;
            tr.__nodeSrc.playbackRate.value = s * Math.pow(2, tr.pitch / 12);
          }
        };
        card.querySelector('.stk-c-intro').onclick = () => openIntroLoopModal(tr, 'danger');
        card.querySelector('.stk-c-align').onclick = () => openAutoAlignModal(tr, 'danger');
        card.querySelector('.stk-c-fin').oninput = e => {
          tr.fadeIn = +e.target.value;
          e.target.previousElementSibling.lastChild.textContent = tr.fadeIn.toFixed(1) + 's';
        };
        card.querySelector('.stk-c-fout').oninput = e => {
          tr.fadeOut = +e.target.value;
          e.target.previousElementSibling.lastChild.textContent = tr.fadeOut.toFixed(1) + 's';
        };
        card.querySelector('.stk-c-del').onclick = () => {
          stk.combat.dangerTracks.splice(idx, 1);
          renderSoundtrackEditor();
          if (stkLive) playSoundtrack();
        };
        dList.appendChild(card);
      });
    }
  }

  // Render Full Combat Tracks
  const fList = $('stk-full-tracks-list');
  if (fList) {
    fList.textContent = '';
    if (!stk.combat.fullCombatTracks.length) {
      fList.innerHTML = '<div style="font-size:12px; color:var(--muted); font-style:italic; padding:8px 4px;">No combat tracks. Click "+ Add Combat Clip".</div>';
    } else {
      stk.combat.fullCombatTracks.forEach((tr, idx) => {
        const meta = getClipOrCutMeta(tr.clip);
        const title = (meta && meta.title) ? meta.title : (tr.name || tr.clip);
        const durStr = (meta && meta.duration) ? fmt(meta.duration) : '';
        const trFx = getTrackEffectiveFx(tr);
        const card = el('div', 'stk-subitem');
        card.style.borderLeft = '3px solid #ef6464';
        card.innerHTML = `
          <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:6px;">
            <div style="display:flex; align-items:center; gap:6px;">
              <span class="stk-badge" style="background:#3a1818; color:#ef6464; border:1px solid #6b2828;">Combat #${idx+1}</span>
              <strong style="color:var(--fg); font-size:13px;">${esc(title)}</strong>
              ${durStr ? `<span style="font-size:11px; color:var(--muted);">(${durStr})</span>` : ''}
              ${getIntroLoopBadge(tr, meta ? meta.duration : 0)}
            </div>
            <div style="display:flex; align-items:center; gap:6px; flex-wrap:wrap;">
              <button type="button" class="btn mini stk-c-intro" title="Specify an intro section or separate intro clip before looping">🔁 Intro &amp; Loop</button>
              <button type="button" class="btn mini primary stk-c-align" title="Auto-align time ratio to another track (e.g. ancient signal) or snap to Master BPM">⚡ Auto-Align Ratio</button>
              <button type="button" class="btn mini stk-c-del">&times; Remove</button>
            </div>
          </div>
          <div class="stk-ctrl-grid" style="margin-top:6px;">
            <div class="sl">
              <div class="sl-top"><span>Volume</span><output>${Math.round((tr.vol||0.95)*100)}%</output></div>
              <input type="range" class="stk-c-vol" min="0" max="1.5" step="0.05" value="${tr.vol||0.95}">
            </div>
            <div class="sl">
              <div class="sl-top"><span>Speed Ratio</span><output>${(trFx.speed||1.0).toFixed(4)}x</output></div>
              <input type="range" class="stk-c-spd" min="0.25" max="3.0" step="0.005" value="${trFx.speed||1.0}">
            </div>
            <div class="sl">
              <div class="sl-top"><span>Pitch Shift</span><output>${(trFx.pitch||0) > 0 ? '+' : ''}${(trFx.pitch||0).toFixed(1)} st</output></div>
              <input type="range" class="stk-c-pitch" min="-12" max="12" step="0.5" value="${trFx.pitch||0}">
            </div>
            <div class="sl">
              <div class="sl-top"><span>Fade In</span><output>${(tr.fadeIn!=null?tr.fadeIn:2).toFixed(1)}s</output></div>
              <input type="range" class="stk-c-fin" min="0.1" max="10" step="0.5" value="${tr.fadeIn!=null?tr.fadeIn:2}">
            </div>
            <div class="sl">
              <div class="sl-top"><span>Fade Out</span><output>${(tr.fadeOut!=null?tr.fadeOut:3).toFixed(1)}s</output></div>
              <input type="range" class="stk-c-fout" min="0.1" max="10" step="0.5" value="${tr.fadeOut!=null?tr.fadeOut:3}">
            </div>
          </div>
        `;
        card.querySelector('.stk-c-vol').oninput = e => {
          tr.vol = +e.target.value;
          e.target.previousElementSibling.lastChild.textContent = Math.round(tr.vol * 100) + '%';
          if (tr.__nodeGain) tr.__nodeGain.gain.setValueAtTime(tr.vol, (stkLive && stkLive.c) ? stkLive.c.currentTime : 0);
        };
        card.querySelector('.stk-c-spd').oninput = e => {
          tr.speed = +e.target.value;
          tr.__userSpeed = true;
          e.target.previousElementSibling.lastChild.textContent = tr.speed.toFixed(4) + 'x';
          if (tr.__nodeSrc) {
            if (tr.__nodeShifter) {
              tr.__nodeSrc.playbackRate.value = tr.speed;
            } else {
              const p = tr.pitch || 0;
              tr.__nodeSrc.playbackRate.value = tr.speed * Math.pow(2, p / 12);
            }
          }
        };
        card.querySelector('.stk-c-pitch').oninput = e => {
          tr.pitch = +e.target.value;
          tr.__userPitch = true;
          e.target.previousElementSibling.lastChild.textContent = (tr.pitch > 0 ? '+' : '') + tr.pitch.toFixed(1) + ' st';
          if (tr.__nodeShifter && tr.__nodeShifter.setPitch) {
            tr.__nodeShifter.setPitch(tr.pitch);
          } else if (tr.__nodeSrc) {
            const s = tr.speed || 1.0;
            tr.__nodeSrc.playbackRate.value = s * Math.pow(2, tr.pitch / 12);
          }
        };
        card.querySelector('.stk-c-intro').onclick = () => openIntroLoopModal(tr, 'fullCombat');
        card.querySelector('.stk-c-align').onclick = () => openAutoAlignModal(tr, 'fullCombat');
        card.querySelector('.stk-c-fin').oninput = e => {
          tr.fadeIn = +e.target.value;
          e.target.previousElementSibling.lastChild.textContent = tr.fadeIn.toFixed(1) + 's';
        };
        card.querySelector('.stk-c-fout').oninput = e => {
          tr.fadeOut = +e.target.value;
          e.target.previousElementSibling.lastChild.textContent = tr.fadeOut.toFixed(1) + 's';
        };
        card.querySelector('.stk-c-del').onclick = () => {
          stk.combat.fullCombatTracks.splice(idx, 1);
          renderSoundtrackEditor();
          if (stkLive) playSoundtrack();
        };
        fList.appendChild(card);
      });
    }
  }
}

/* Wire Soundtrack Editor Listeners */
if ($('stk-play-btn')) $('stk-play-btn').onclick = () => { if (stkLive) stopSoundtrack(); else playSoundtrack(); };

if ($('stk-load-preset-btn')) $('stk-load-preset-btn').onclick = () => {
  loadSelectedSoundtrackPreset();
};

if ($('stk-biome-sel')) $('stk-biome-sel').onchange = () => {
  loadSelectedSoundtrackPreset();
};

if ($('stk-culture-sel')) $('stk-culture-sel').onchange = () => {
  loadSelectedSoundtrackPreset();
};

document.querySelectorAll('input[name="stk-mode"]').forEach(r => {
  r.onchange = () => loadSelectedSoundtrackPreset();
});

if ($('stk-save-preset-btn')) $('stk-save-preset-btn').onclick = () => {
  const name = prompt('Name this regional soundtrack:', currentSoundtrack.name || 'Custom Region Soundtrack');
  if (!name) return;
  currentSoundtrack.name = name;
  const id = 'custom-' + slug(name);
  currentSoundtrack.id = id;
  savedSoundtracks[id] = JSON.parse(JSON.stringify(currentSoundtrack));
  try { localStorage.setItem(LS_SOUNDTRACKS, JSON.stringify(savedSoundtracks)); } catch(e){}
  syncSoundtrackPresetOptions();
  $('stk-preset-sel').value = id;
  stkFeedback('Saved "' + name + '" to browser soundtracks.');
};

if ($('stk-export-json-btn')) $('stk-export-json-btn').onclick = () => {
  const blob = new Blob([JSON.stringify(currentSoundtrack, null, 2)], { type: 'application/json' });
  const a = document.createElement('a');
  a.href = URL.createObjectURL(blob);
  a.download = (slug(currentSoundtrack.name) || 'soundtrack') + '.json';
  a.click();
  stkFeedback('Exported soundtrack definition JSON.');
};

if ($('stk-master')) $('stk-master').oninput = e => {
  currentSoundtrack.masterVol = +e.target.value;
  $('stk-master-val').textContent = Math.round(+e.target.value * 100) + '%';
  if (stkLive && stkLive.masterGain) stkLive.masterGain.gain.setValueAtTime(+e.target.value, stkLive.c.currentTime);
  persistActiveSoundtrack();
};

if ($('stk-major-vol')) $('stk-major-vol').oninput = e => {
  currentSoundtrack.bed.major.vol = +e.target.value;
  $('stk-major-vol-val').textContent = Math.round(+e.target.value * 100) + '%';
  if (currentSoundtrack.bed.major.__nodeGain) currentSoundtrack.bed.major.__nodeGain.gain.setValueAtTime(currentSoundtrack.bed.major.vol, (stkLive && stkLive.c) ? stkLive.c.currentTime : 0);
  persistActiveSoundtrack();
};
if ($('stk-major-spd')) $('stk-major-spd').oninput = e => {
  currentSoundtrack.bed.major.speed = +e.target.value;
  currentSoundtrack.bed.major.__userSpeed = true;
  if ($('stk-major-spd-val')) $('stk-major-spd-val').textContent = currentSoundtrack.bed.major.speed.toFixed(4) + 'x';
  if (currentSoundtrack.bed.major.__nodeSrc) {
    if (currentSoundtrack.bed.major.__nodeShifter) {
      currentSoundtrack.bed.major.__nodeSrc.playbackRate.value = currentSoundtrack.bed.major.speed;
    } else {
      const p = currentSoundtrack.bed.major.pitch || 0;
      currentSoundtrack.bed.major.__nodeSrc.playbackRate.value = currentSoundtrack.bed.major.speed * Math.pow(2, p / 12);
    }
  }
  persistActiveSoundtrack();
};
if ($('stk-major-pitch')) $('stk-major-pitch').oninput = e => {
  currentSoundtrack.bed.major.pitch = +e.target.value;
  currentSoundtrack.bed.major.__userPitch = true;
  if ($('stk-major-pitch-val')) $('stk-major-pitch-val').textContent = (currentSoundtrack.bed.major.pitch > 0 ? '+' : '') + currentSoundtrack.bed.major.pitch.toFixed(1) + ' st';
  if (currentSoundtrack.bed.major.__nodeShifter && currentSoundtrack.bed.major.__nodeShifter.setPitch) {
    currentSoundtrack.bed.major.__nodeShifter.setPitch(currentSoundtrack.bed.major.pitch);
  } else if (currentSoundtrack.bed.major.__nodeSrc) {
    const s = currentSoundtrack.bed.major.speed || 1.0;
    currentSoundtrack.bed.major.__nodeSrc.playbackRate.value = s * Math.pow(2, currentSoundtrack.bed.major.pitch / 12);
  }
  persistActiveSoundtrack();
};
if ($('stk-major-intro-btn')) $('stk-major-intro-btn').onclick = () => {
  if (currentSoundtrack && currentSoundtrack.bed && currentSoundtrack.bed.major && currentSoundtrack.bed.major.clip) {
    openIntroLoopModal(currentSoundtrack.bed.major, 'majorBed');
  } else {
    stkFeedback('Please select a Major Bed clip first.');
  }
};
if ($('stk-major-align-btn')) $('stk-major-align-btn').onclick = () => {
  if (currentSoundtrack && currentSoundtrack.bed && currentSoundtrack.bed.major && currentSoundtrack.bed.major.clip) {
    openAutoAlignModal(currentSoundtrack.bed.major, 'majorBed');
  } else {
    stkFeedback('Please select a Major Bed clip first.');
  }
};
if ($('stk-major-fin')) $('stk-major-fin').oninput = e => { currentSoundtrack.bed.major.fadeIn = +e.target.value; $('stk-major-fin-val').textContent = (+e.target.value).toFixed(1) + 's'; persistActiveSoundtrack(); };
if ($('stk-major-fout')) $('stk-major-fout').oninput = e => { currentSoundtrack.bed.major.fadeOut = +e.target.value; $('stk-major-fout-val').textContent = (+e.target.value).toFixed(1) + 's'; persistActiveSoundtrack(); };
if ($('stk-major-duty')) $('stk-major-duty').oninput = e => { currentSoundtrack.bed.major.duty = +e.target.value; updatePacingDisplay(); persistActiveSoundtrack(); };
if ($('stk-major-cycle')) $('stk-major-cycle').oninput = e => { currentSoundtrack.bed.major.cycle = +e.target.value; updatePacingDisplay(); persistActiveSoundtrack(); };
if ($('stk-major-purepct')) $('stk-major-purepct').oninput = e => { currentSoundtrack.bed.major.silencePurePct = +e.target.value; updatePacingDisplay(); persistActiveSoundtrack(); };

function setPacingPreset(duty, purePct, feedbackMsg) {
  if (!currentSoundtrack || !currentSoundtrack.bed || !currentSoundtrack.bed.major) return;
  const mb = currentSoundtrack.bed.major;
  mb.duty = duty;
  mb.silencePurePct = purePct;
  updatePacingDisplay();
  persistActiveSoundtrack();
  stkFeedback(feedbackMsg);
}

if ($('stk-pace-wall')) $('stk-pace-wall').onclick = () => setPacingPreset(100, 0, 'Pacing: Continuous Music (100% Music, no silence breaks).');
if ($('stk-pace-amb')) $('stk-pace-amb').onclick = () => setPacingPreset(70, 0, 'Pacing: Music + Ambience Breathers (nature ambience fills the musical pauses).');
if ($('stk-pace-balanced')) $('stk-pace-balanced').onclick = () => setPacingPreset(55, 40, 'Pacing: Balanced (55% Music, 27% Ambience Breather, 18% Total Silence).');
if ($('stk-pace-sparse')) $('stk-pace-sparse').onclick = () => setPacingPreset(35, 50, 'Pacing: Atmospheric Sparse (35% Music, 32% Ambience Breather, 33% Total Silence).');
if ($('stk-pace-silence')) $('stk-pace-silence').onclick = () => setPacingPreset(50, 100, 'Pacing: Dead Silence Drops (50% Music, 50% Total Pure Silence).');

if ($('stk-break-amb')) $('stk-break-amb').onclick = () => {
  if (!currentSoundtrack || !currentSoundtrack.bed || !currentSoundtrack.bed.major) return;
  currentSoundtrack.bed.major.silencePurePct = 0;
  updatePacingDisplay();
  persistActiveSoundtrack();
  stkFeedback('Break style: Ambience Only (environmental sounds fill the break).');
};

if ($('stk-break-split')) $('stk-break-split').onclick = () => {
  if (!currentSoundtrack || !currentSoundtrack.bed || !currentSoundtrack.bed.major) return;
  currentSoundtrack.bed.major.silencePurePct = 50;
  updatePacingDisplay();
  persistActiveSoundtrack();
  stkFeedback('Break style: Split (half Ambience Breather, half Pure Silence).');
};

if ($('stk-break-pure')) $('stk-break-pure').onclick = () => {
  if (!currentSoundtrack || !currentSoundtrack.bed || !currentSoundtrack.bed.major) return;
  currentSoundtrack.bed.major.silencePurePct = 100;
  updatePacingDisplay();
  persistActiveSoundtrack();
  stkFeedback('Break style: Total Silence (both music and ambience drop out).');
};

if ($('stk-change-major-btn')) $('stk-change-major-btn').onclick = () => {
  openClipPicker(cid => {
    const meta = getClipOrCutMeta(cid);
    const cut = meta ? (meta.cut || (meta.isCut ? meta : null)) : null;
    const cutFx = (cut && cut.fx) ? cut.fx : ((meta && meta.fx) ? meta.fx : {});
    currentSoundtrack.bed.major.clip = cid;
    currentSoundtrack.bed.major.name = meta ? meta.title : cid;
    if (cutFx.pitch != null) currentSoundtrack.bed.major.pitch = +cutFx.pitch;
    if (cutFx.speed != null) currentSoundtrack.bed.major.speed = +cutFx.speed;
    if (cut && cut.loopStart != null) currentSoundtrack.bed.major.loopStart = +cut.loopStart;
    if (cut && cut.loopEnd != null) currentSoundtrack.bed.major.loopEnd = +cut.loopEnd;
    renderSoundtrackEditor();
    if (stkLive) playSoundtrack();
  }, 'music');
};

if ($('stk-add-minor-btn')) $('stk-add-minor-btn').onclick = () => {
  openClipPicker(cid => {
    const meta = getClipOrCutMeta(cid);
    currentSoundtrack.bed.minors.push({ id: uid(), clip: cid, name: meta ? meta.title : cid, vol: 0.65, fadeIn: 4, fadeOut: 3, lockedToMajor: true, chance: 80, every: 45 });
    renderSoundtrackEditor();
    if (stkLive) playSoundtrack();
  }, 'music');
};

if ($('stk-add-env-btn')) $('stk-add-env-btn').onclick = () => {
  openClipPicker(cid => {
    const meta = getClipOrCutMeta(cid);
    currentSoundtrack.env.tracks.push({ id: uid(), clip: cid, name: meta ? meta.title : cid, vol: 0.70, continuous: true, stackable: true, fadeIn: 3.0, fadeOut: 3.0, every: 12, jitter: 4 });
    renderSoundtrackEditor();
    if (stkLive) playSoundtrack();
  }, 'amb');
};

if ($('stk-env-duckvol')) $('stk-env-duckvol').oninput = e => {
  currentSoundtrack.env.duckVol = +e.target.value;
  $('stk-env-duckvol-val').textContent = Math.round(+e.target.value * 100) + '%';
};

if ($('stk-add-sting-btn')) $('stk-add-sting-btn').onclick = () => {
  openClipPicker(cid => {
    const meta = getClipOrCutMeta(cid);
    const cut = meta ? (meta.cut || (meta.isCut ? meta : null)) : null;
    const cutFx = (cut && cut.fx) ? cut.fx : ((meta && meta.fx) ? meta.fx : {});
    currentSoundtrack.stings.push({
      id: uid(),
      clip: cid,
      name: meta ? meta.title : cid,
      vol: cutFx.vol != null ? +cutFx.vol : 0.80,
      interval: 300,
      jitterPct: 40,
      chance: 85,
      pitch: cutFx.pitch != null ? +cutFx.pitch : 0,
      pitchVar: cutFx.pitchVar != null ? +cutFx.pitchVar : 0,
      pan: cutFx.pan != null ? +cutFx.pan : 0,
      panVar: cutFx.panVar != null ? +cutFx.panVar : 0,
      speed: cutFx.speed != null ? +cutFx.speed : 1.0,
      verb: cutFx.verb != null ? +cutFx.verb : 0.15,
      lowcut: cutFx.lowcut != null ? +cutFx.lowcut : 20,
      highcut: cutFx.highcut != null ? +cutFx.highcut : 20000,
      reverse: cutFx.reverse != null ? !!cutFx.reverse : false
    });
    renderSoundtrackEditor();
    stkFeedback('Added "' + (meta ? meta.title : cid) + '" as Sting.');
  }, 'all');
};

if ($('stk-combat-off')) $('stk-combat-off').onclick = () => setCombatIntensity(0);
if ($('stk-combat-danger')) $('stk-combat-danger').onclick = () => setCombatIntensity(1);
if ($('stk-combat-full')) $('stk-combat-full').onclick = () => setCombatIntensity(2);

if ($('stk-add-danger-btn')) $('stk-add-danger-btn').onclick = () => {
  openClipPicker(cid => {
    ensureCombatTracks(currentSoundtrack.combat);
    const meta = getClipOrCutMeta(cid);
    const cut = meta ? (meta.cut || (meta.isCut ? meta : null)) : null;
    const cutFx = (cut && cut.fx) ? cut.fx : ((meta && meta.fx) ? meta.fx : {});
    currentSoundtrack.combat.dangerTracks.push({
      id: uid(),
      clip: cid,
      name: meta ? meta.title : cid,
      vol: cutFx.vol != null ? +cutFx.vol : 0.85,
      speed: cutFx.speed != null ? +cutFx.speed : 1.0,
      pitch: cutFx.pitch != null ? +cutFx.pitch : 0,
      loopStart: (cut && cut.loopStart != null) ? +cut.loopStart : 0,
      loopEnd: (cut && cut.loopEnd != null) ? +cut.loopEnd : 0,
      fadeIn: 3.0,
      fadeOut: 3.0
    });
    renderSoundtrackEditor();
    if (stkLive) playSoundtrack();
    stkFeedback('Added "' + (meta ? meta.title : cid) + '" to Danger Layer.');
  }, 'all');
};

if ($('stk-add-full-btn')) $('stk-add-full-btn').onclick = () => {
  openClipPicker(cid => {
    ensureCombatTracks(currentSoundtrack.combat);
    const meta = getClipOrCutMeta(cid);
    const cut = meta ? (meta.cut || (meta.isCut ? meta : null)) : null;
    const cutFx = (cut && cut.fx) ? cut.fx : ((meta && meta.fx) ? meta.fx : {});
    currentSoundtrack.combat.fullCombatTracks.push({
      id: uid(),
      clip: cid,
      name: meta ? meta.title : cid,
      vol: cutFx.vol != null ? +cutFx.vol : 0.95,
      speed: cutFx.speed != null ? +cutFx.speed : 1.0,
      pitch: cutFx.pitch != null ? +cutFx.pitch : 0,
      loopStart: (cut && cut.loopStart != null) ? +cut.loopStart : 0,
      loopEnd: (cut && cut.loopEnd != null) ? +cut.loopEnd : 0,
      fadeIn: 2.0,
      fadeOut: 3.0
    });
    renderSoundtrackEditor();
    if (stkLive) playSoundtrack();
    stkFeedback('Added "' + (meta ? meta.title : cid) + '" to Full Combat Layer.');
  }, 'all');
};

// Region Transition crossfade button
if ($('stk-do-xfade-btn')) $('stk-do-xfade-btn').onclick = () => {
  const targetKey = $('stk-target-preset-sel').value;
  const dur = +$('stk-xfade-dur').value || 8.0;
  const targetStk = STK_PRESETS[targetKey] || savedSoundtracks[targetKey];
  if (!targetStk) { stkFeedback('Select a valid destination region.'); return; }
  crossfadeToSoundtrack(JSON.parse(JSON.stringify(targetStk)), dur);
};

if ($('stk-xfade-dur')) $('stk-xfade-dur').oninput = e => {
  $('stk-xfade-dur-val').textContent = (+e.target.value).toFixed(1) + 's';
};

function getSoundtrackMode() {
  const r = document.querySelector('input[name="stk-mode"]:checked');
  return r ? r.value : 'combo';
}

function syncSoundtrackPresetOptions() {
  const bSel = $('stk-biome-sel');
  const cSel = $('stk-culture-sel');
  const sel = $('stk-preset-sel');
  const targetSel = $('stk-target-preset-sel');

  const customKeys = Object.keys(savedSoundtracks);

  // Populate Layer 1 Biome Dropdown
  if (bSel) {
    const prevB = bSel.value;
    bSel.textContent = '';
    // Categorized optgroups for Layer 1 Biomes
    const groups = [
      { label: 'World Regions & Lowlands', ids: ['nwlowlands', 'swlowlands', 'sebasin', 'badlands', 'outland', 'eastabyss'] },
      { label: 'Highlands & Mesas', ids: ['nhighlands', 'shighlands', 'ehighlands', 'swhighlands', 'korona'] },
      { label: 'Walls, Rims & Volcanoes', ids: ['godthrone', 'airlessrim', 'nwouterwall', 'wouterwall', 'riftrim', 'riftfloor', 'riftvalleys', 'farside'] },
      { label: 'Flagship Ecosystems', ids: ['ancients-valley', 'hyperjungle', 'savannah', 'the-cut', 'caustic-catch', 'ring-sea', 'underground', 'floodlands'] }
    ];

    groups.forEach(g => {
      const optG = el('optgroup'); optG.label = g.label;
      g.ids.forEach(id => {
        const b = BIOME_PRESETS[id];
        if (b) {
          const opt = el('option', '', esc(b.name));
          opt.value = b.id;
          optG.appendChild(opt);
        }
      });
      if (optG.children.length) bSel.appendChild(optG);
    });

    if (customKeys.length) {
      const bCustomGroup = el('optgroup'); bCustomGroup.label = 'Saved Custom Soundtracks';
      customKeys.forEach(k => {
        const p = savedSoundtracks[k];
        const opt = el('option', '', esc(p.name || k));
        opt.value = k;
        bCustomGroup.appendChild(opt);
      });
      bSel.appendChild(bCustomGroup);
    }

    if (currentSoundtrack && currentSoundtrack.biomeId && (BIOME_PRESETS[currentSoundtrack.biomeId] || savedSoundtracks[currentSoundtrack.biomeId])) {
      bSel.value = currentSoundtrack.biomeId;
    } else if (currentSoundtrack && currentSoundtrack.region && (BIOME_PRESETS[currentSoundtrack.region] || savedSoundtracks[currentSoundtrack.region])) {
      bSel.value = currentSoundtrack.region;
    } else if (prevB && (BIOME_PRESETS[prevB] || savedSoundtracks[prevB])) {
      bSel.value = prevB;
    } else {
      bSel.value = 'ancients-valley';
    }
  }

  // Populate Layer 2 Culture Dropdown
  if (cSel) {
    const prevC = cSel.value;
    cSel.textContent = '';
    const cGroup = el('optgroup'); cGroup.label = 'Cultures & Motifs (Layer 2)';
    Object.values(CULTURE_PRESETS).forEach(c => {
      const opt = el('option', '', esc(c.name));
      opt.value = c.id;
      cGroup.appendChild(opt);
    });
    cSel.appendChild(cGroup);

    if (customKeys.length) {
      const cCustomGroup = el('optgroup'); cCustomGroup.label = 'Saved Custom Soundtracks';
      customKeys.forEach(k => {
        const p = savedSoundtracks[k];
        const opt = el('option', '', esc(p.name || k));
        opt.value = k;
        cCustomGroup.appendChild(opt);
      });
      cSel.appendChild(cCustomGroup);
    }

    if (currentSoundtrack && currentSoundtrack.cultureId && (CULTURE_PRESETS[currentSoundtrack.cultureId] || savedSoundtracks[currentSoundtrack.cultureId])) {
      cSel.value = currentSoundtrack.cultureId;
    } else if (currentSoundtrack && currentSoundtrack.region && (CULTURE_PRESETS[currentSoundtrack.region] || savedSoundtracks[currentSoundtrack.region])) {
      cSel.value = currentSoundtrack.region;
    } else if (prevC && (CULTURE_PRESETS[prevC] || savedSoundtracks[prevC])) {
      cSel.value = prevC;
    } else {
      cSel.value = 'ancients-valley';
    }
  }

  // Populate Legacy / Target Dropdown
  if (targetSel) {
    targetSel.textContent = '';
    const optG = el('optgroup'); optG.label = 'Combination & Regional Presets';
    Object.values(STK_PRESETS).forEach(p => {
      const o = el('option', '', esc(p.name)); o.value = p.region; optG.appendChild(o);
    });
    targetSel.appendChild(optG);
    if (customKeys.length) {
      const optGC = el('optgroup'); optGC.label = 'Saved Custom Soundtracks';
      customKeys.forEach(k => {
        const p = savedSoundtracks[k];
        const o = el('option', '', esc(p.name || k)); o.value = k; optGC.appendChild(o);
      });
      targetSel.appendChild(optGC);
    }
  }

  if (sel) {
    sel.textContent = '';
    Object.values(STK_PRESETS).forEach(p => {
      const o = el('option', '', esc(p.name)); o.value = p.region; sel.appendChild(o);
    });
    if (customKeys.length) {
      customKeys.forEach(k => {
        const p = savedSoundtracks[k];
        const o = el('option', '', esc(p.name || k)); o.value = k; sel.appendChild(o);
      });
    }
  }
}

function loadSelectedSoundtrackPreset() {
  const mode = getSoundtrackMode();
  const bKey = $('stk-biome-sel') ? $('stk-biome-sel').value : 'ancients-valley';
  const cKey = $('stk-culture-sel') ? $('stk-culture-sel').value : 'ancients-valley';

  if (savedSoundtracks[bKey] && (mode === 'biome' || !savedSoundtracks[cKey])) {
    currentSoundtrack = JSON.parse(JSON.stringify(savedSoundtracks[bKey]));
  } else if (savedSoundtracks[cKey] && mode === 'culture') {
    currentSoundtrack = JSON.parse(JSON.stringify(savedSoundtracks[cKey]));
  } else if (mode === 'combo') {
    if (bKey === 'ancients-valley' && cKey === 'ancients-valley' && STK_PRESETS['ancients-valley']) {
      currentSoundtrack = JSON.parse(JSON.stringify(STK_PRESETS['ancients-valley']));
    } else {
      currentSoundtrack = buildCompositeSoundtrack(bKey, cKey);
    }
  } else if (mode === 'culture') {
    const c = CULTURE_PRESETS[cKey] || savedSoundtracks[cKey] || STK_PRESETS[cKey] || CULTURE_PRESETS['ancients-valley'];
    currentSoundtrack = JSON.parse(JSON.stringify(c));
    if (!currentSoundtrack.env) currentSoundtrack.env = { duckVol: 0.4, tracks: [] };
  } else if (mode === 'biome') {
    const b = BIOME_PRESETS[bKey] || savedSoundtracks[bKey] || STK_PRESETS[bKey] || BIOME_PRESETS['ancients-valley'];
    currentSoundtrack = JSON.parse(JSON.stringify(b));
    if (!currentSoundtrack.bed) currentSoundtrack.bed = { bpm: 120, meter: 4, major: {}, minors: [] };
    if (!currentSoundtrack.combat) currentSoundtrack.combat = { dangerTracks: [], fullCombatTracks: [] };
  }

  ensureCombatTracks(currentSoundtrack.combat);
  renderSoundtrackEditor();
  if (stkLive) playSoundtrack();
  stkFeedback('Loaded soundtrack (' + mode.toUpperCase() + '): ' + currentSoundtrack.name);
}

// Dissection Buttons
if ($('stk-pull-active-btn')) $('stk-pull-active-btn').onclick = () => {
  if (!scene || !scene.tracks || !scene.tracks.length) {
    stkFeedback('The active scene has no tracks to dissect. Build a scene first in the Scene tab.');
    return;
  }
  const dissected = dissectSceneIntoSoundtrack(scene);
  if (dissected) {
    currentSoundtrack = dissected;
    renderSoundtrackEditor();
    if (stkLive) playSoundtrack();
    stkFeedback('Dissected Active Scene into 1 Major Bed, ' + dissected.bed.minors.length + ' Minor Beds, ' + dissected.env.tracks.length + ' Env Loops, ' + dissected.stings.length + ' Stings.');
  }
};

if ($('stk-pull-saved-btn')) $('stk-pull-saved-btn').onclick = () => {
  const sel = $('stk-saved-scenes-sel');
  const id = sel.value;
  if (!id) { stkFeedback('Please select a soundscape from the dropdown first.'); return; }
  let sc = null;
  if (id === '__active_scene__') {
    sc = scene;
  } else {
    const preset = PRESET_SCENES.find(x => x.id === id);
    if (preset) sc = preset;
    if (!sc && typeof savedScenes !== 'undefined' && savedScenes) { const found = savedScenes.find(x => x.id === id); if (found) sc = found.m; }
    if (!sc && typeof localScenes !== 'undefined' && localScenes) { const found = localScenes.find(x => x.id === id); if (found) sc = (found.m || found); }
  }

  if (sc) {
    const dissected = dissectSceneIntoSoundtrack(sc);
    if (dissected) {
      currentSoundtrack = dissected;
      renderSoundtrackEditor();
      if (stkLive) playSoundtrack();
      stkFeedback('Successfully dissected "' + (sc.name || 'Soundscape') + '" into soundtrack layers!');
    } else {
      stkFeedback('Could not dissect this soundscape (no valid tracks found).');
    }
  } else {
    stkFeedback('Could not load that soundscape.');
  }
};

if ($('stk-import-file-input')) $('stk-import-file-input').onchange = e => {
  const file = e.target.files && e.target.files[0];
  if (!file) return;
  const reader = new FileReader();
  reader.onload = ev => {
    try {
      const data = JSON.parse(ev.target.result);
      if (data.tracks) {
        const dissected = dissectSceneIntoSoundtrack(data);
        if (dissected) {
          currentSoundtrack = dissected;
          renderSoundtrackEditor();
          if (stkLive) playSoundtrack();
          stkFeedback('Successfully imported & dissected "' + file.name + '"!');
        }
      } else if (data.bed && data.env) {
        currentSoundtrack = data;
        renderSoundtrackEditor();
        if (stkLive) playSoundtrack();
        stkFeedback('Successfully loaded soundtrack file "' + file.name + '"!');
      } else {
        stkFeedback('Unrecognized JSON structure.');
      }
    } catch(err) {
      stkFeedback('JSON parse error: ' + err.message);
    }
  };
  reader.readAsText(file);
};

// Initial setup
syncSoundtrackPresetOptions();
renderSoundtrackEditor();
syncSavedScenesDropdown();
setTimeout(syncSavedScenesDropdown, 200);
setTimeout(syncSavedScenesDropdown, 1000);

/* ---------- BAKE SOUNDTRACK SAMPLE (10 MIN / 600S) ---------- */
let bakedStk = null;

async function bakeSoundtrackSample(stk = currentSoundtrack, dur = 600) {
  const statusEl = $('stk-bake-status');
  const btn = $('stk-bake-btn');
  const resultBox = $('stk-bake-result');
  const audioEl = $('stk-bake-audio');
  const infoEl = $('stk-bake-info');

  if (btn) {
    btn.disabled = true;
    btn.textContent = '⏳ Baking (' + Math.round(dur/60) + ' min)...';
  }
  if (statusEl) statusEl.textContent = 'Loading and decoding audio clips for ' + Math.round(dur/60) + '-minute render...';

  try {
    const sr = 44100;
    const oc = new OfflineAudioContext(2, Math.ceil(dur * sr), sr);

    // 1. Collect all clips needed
    const clipIds = [];
    if (stk.bed.major && stk.bed.major.clip) clipIds.push(stk.bed.major.clip);
    (stk.bed.minors || []).forEach(m => { if (m.clip) clipIds.push(m.clip); });
    (stk.env.tracks || []).forEach(ev => { if (ev.clip) clipIds.push(ev.clip); });
    (stk.stings || []).forEach(s => { if (s.clip) clipIds.push(s.clip); });
    if (stk.bed && stk.bed.major && stk.bed.major.introClip) clipIds.push(stk.bed.major.introClip);
    (stk.bed && stk.bed.minors || []).forEach(m => { if (m.introClip) clipIds.push(m.introClip); });
    if (stk.combat) {
      ensureCombatTracks(stk.combat);
      stk.combat.dangerTracks.forEach(tr => {
        if (tr.clip) clipIds.push(tr.clip);
        if (tr.introClip) clipIds.push(tr.introClip);
      });
      stk.combat.fullCombatTracks.forEach(tr => {
        if (tr.clip) clipIds.push(tr.clip);
        if (tr.introClip) clipIds.push(tr.introClip);
      });
    }

    const uniqueClipIds = [...new Set(clipIds)];
    const buffers = {};
    for (let i = 0; i < uniqueClipIds.length; i++) {
      const cid = uniqueClipIds[i];
      if (statusEl) statusEl.textContent = 'Decoding clip ' + (i + 1) + ' of ' + uniqueClipIds.length + ' (' + cid + ')...';
      try {
        buffers[cid] = await decode(cid);
      } catch(err) {
        console.warn('Could not decode clip ' + cid, err);
      }
    }

    if (statusEl) statusEl.textContent = 'Scheduling ' + Math.round(dur/60) + '-minute multi-track graph...';

    // Master bus
    const masterGain = oc.createGain();
    masterGain.gain.setValueAtTime(stk.masterVol || 0.9, 0);
    masterGain.connect(oc.destination);

    // Sub-buses
    const busBed = oc.createGain();
    const busEnv = oc.createGain();
    const busEnvDuck = oc.createGain();
    const busStings = oc.createGain();
    const busCombat = oc.createGain();

    busBed.connect(masterGain);
    busEnvDuck.connect(busEnv);
    busEnv.connect(masterGain);
    busStings.connect(masterGain);
    busCombat.connect(masterGain);

    // Reverb Convolver for Offline Bake
    let bakeVerbConvolver = null;
    if (typeof impulse === 'function') {
      try {
        bakeVerbConvolver = oc.createConvolver();
        bakeVerbConvolver.buffer = impulse(oc, (typeof scene !== 'undefined' && scene.space) ? scene.space : 2.5, 7);
        bakeVerbConvolver.connect(masterGain);
      } catch(e) {}
    }

    let bakeWorkletOk = false;
    if (typeof ensureWorklet === 'function') {
      try { bakeWorkletOk = await ensureWorklet(oc); } catch(e) {}
    }

    // Fade-in at start of render and fade-out at end
    const leadIn = 3.0, tailOut = 5.0;
    masterGain.gain.setValueAtTime(0, 0);
    masterGain.gain.linearRampToValueAtTime(stk.masterVol || 0.9, leadIn);
    masterGain.gain.setValueAtTime(stk.masterVol || 0.9, dur - tailOut);
    masterGain.gain.linearRampToValueAtTime(0, dur);

    const inCombat = stk.combat && stk.combat.intensity > 0;
    const combatBedMult = inCombat ? (stk.combat.bedVol != null ? stk.combat.bedVol : 0.25) : 1.0;
    const combatEnvMult = inCombat ? (stk.combat.envVol != null ? stk.combat.envVol : 0.35) : 1.0;

    // 1. Schedule Major Bed cycles
    const mb = stk.bed.major;
    const cycle = Math.max(20, mb.cycle || 90);
    const duty = Math.max(10, Math.min(100, mb.duty != null ? mb.duty : 70)) / 100;
    const playDur = cycle * duty;
    const silenceDur = cycle * (1 - duty);
    const fin = Math.min(mb.fadeIn || 6.0, playDur / 2);
    const fout = Math.min(mb.fadeOut || 5.0, playDur / 2);
    const majorTargetVol = (mb.vol || 0.85) * combatBedMult;

    if (mb.clip && buffers[mb.clip]) {
      const mbFx = getTrackEffectiveFx(mb);
      let mbBuf = buffers[mb.clip];
      if (mbFx.isRev && typeof reversed === 'function') mbBuf = reversed(mbBuf);
      const hasInternalLoop = (mb.loopStart != null && mb.loopStart > 0) || (mb.loopEnd != null && mb.loopEnd > 0 && mb.loopEnd < mbBuf.duration);
      const src = oc.createBufferSource();
      if (hasInternalLoop) {
        src.buffer = mbBuf;
        src.loop = true;
        src.loopStart = mb.loopStart || 0;
        src.loopEnd = (mb.loopEnd && mb.loopEnd > (mb.loopStart || 0)) ? mb.loopEnd : mbBuf.duration;
      } else {
        src.buffer = loopable(mbBuf, 2.0);
        src.loop = true;
      }

      let shifter = null;
      if (Math.abs(mbFx.pitch) > 0.01 && bakeWorkletOk && typeof makeShifter === 'function') {
        try { shifter = makeShifter(oc, mbFx.pitch); } catch(e) {}
      }
      if (shifter) {
        src.playbackRate.value = Math.max(0.05, mbFx.speed);
      } else {
        src.playbackRate.value = Math.max(0.05, mbFx.speed * Math.pow(2, mbFx.pitch / 12));
      }

      const g = oc.createGain();
      g.gain.setValueAtTime(0, 0);

      for (let t = 0; t < dur; t += cycle) {
        const tStart = t;
        const tPlayEnd = Math.min(dur, tStart + playDur);
        const tCycleEnd = Math.min(dur, tStart + cycle);

        g.gain.setValueAtTime(0, tStart);
        g.gain.linearRampToValueAtTime(majorTargetVol, Math.min(tPlayEnd, tStart + fin));
        if (tPlayEnd - fout > tStart + fin) {
          g.gain.setValueAtTime(majorTargetVol, tPlayEnd - fout);
        }
        g.gain.linearRampToValueAtTime(0, tPlayEnd);
        g.gain.setValueAtTime(0, tCycleEnd);

        // Automate Environmental Ducking, Ambience Breathers, and Pure Silence Drops
        const duckVal = (stk.env.duckVol != null ? stk.env.duckVol : 0.40) * combatEnvMult;
        const purePct = Math.max(0, Math.min(100, mb.silencePurePct != null ? mb.silencePurePct : 0)) / 100;
        const ambDur = (cycle - playDur) * (1 - purePct);
        const tAmbEnd = Math.min(dur, tPlayEnd + ambDur);

        // 1. Music playing: ducked
        busEnvDuck.gain.setValueAtTime(duckVal, tStart);
        busEnvDuck.gain.setValueAtTime(duckVal, Math.max(tStart, tPlayEnd - 0.5));

        // 2. Break behavior:
        if (purePct >= 0.98) {
          // Pure silence immediately after music fade
          busEnvDuck.gain.linearRampToValueAtTime(0, Math.min(dur, tPlayEnd + 1.0));
          busEnvDuck.gain.setValueAtTime(0, Math.max(tPlayEnd, tCycleEnd - 1.0));
          busEnvDuck.gain.linearRampToValueAtTime(duckVal, tCycleEnd);
        } else if (purePct <= 0.02) {
          // 100% ambience breather
          busEnvDuck.gain.linearRampToValueAtTime(1.0 * combatEnvMult, Math.min(dur, tPlayEnd + 1.5));
          busEnvDuck.gain.setValueAtTime(1.0 * combatEnvMult, Math.max(tPlayEnd, tCycleEnd - 0.5));
          busEnvDuck.gain.linearRampToValueAtTime(duckVal, tCycleEnd);
        } else {
          // Split: Ambience breather first, then ramp down into pure silence!
          busEnvDuck.gain.linearRampToValueAtTime(1.0 * combatEnvMult, Math.min(dur, tPlayEnd + 1.5));
          busEnvDuck.gain.setValueAtTime(1.0 * combatEnvMult, Math.max(tPlayEnd, tAmbEnd - 1.0));
          busEnvDuck.gain.linearRampToValueAtTime(0, Math.min(dur, tAmbEnd + 1.0));
          busEnvDuck.gain.setValueAtTime(0, Math.max(tAmbEnd, tCycleEnd - 1.0));
          busEnvDuck.gain.linearRampToValueAtTime(duckVal, tCycleEnd);
        }
      }

      let lastNode = src;
      if (shifter) {
        lastNode.connect(shifter);
        lastNode = shifter;
      }
      lastNode.connect(g);
      g.connect(busBed);
      src.start(0);
      src.stop(dur);
    }

    // 2. Schedule Minor Beds
    (stk.bed.minors || []).forEach(m => {
      if (!m.clip || !buffers[m.clip]) return;
      const mFx = getTrackEffectiveFx(m);
      let mBuf = buffers[m.clip];
      if (mFx.isRev && typeof reversed === 'function') mBuf = reversed(mBuf);
      const src = oc.createBufferSource();
      src.buffer = loopable(mBuf, 2.0);
      src.loop = true;

      let shifter = null;
      if (Math.abs(mFx.pitch) > 0.01 && bakeWorkletOk && typeof makeShifter === 'function') {
        try { shifter = makeShifter(oc, mFx.pitch); } catch(e) {}
      }
      if (shifter) {
        src.playbackRate.value = Math.max(0.05, mFx.speed);
      } else {
        src.playbackRate.value = Math.max(0.05, mFx.speed * Math.pow(2, mFx.pitch / 12));
      }

      const g = oc.createGain();
      g.gain.setValueAtTime(0, 0);

      const mTargetVol = (m.vol || 0.65) * combatBedMult;
      if (m.lockedToMajor) {
        for (let t = 0; t < dur; t += cycle) {
          const tStart = t;
          const tPlayEnd = Math.min(dur, tStart + playDur);
          const mFin = m.fadeIn || 4.0;
          const mFout = m.fadeOut || 3.0;

          g.gain.setValueAtTime(0, tStart);
          g.gain.linearRampToValueAtTime(mTargetVol, Math.min(tPlayEnd, tStart + mFin));
          if (tPlayEnd - mFout > tStart + mFin) {
            g.gain.setValueAtTime(mTargetVol, tPlayEnd - mFout);
          }
          g.gain.linearRampToValueAtTime(0, tPlayEnd);
          g.gain.setValueAtTime(0, Math.min(dur, tStart + cycle));
        }
      } else {
        g.gain.setValueAtTime(0, 0);
        g.gain.linearRampToValueAtTime(mTargetVol, m.fadeIn || 4.0);
        g.gain.setValueAtTime(mTargetVol, dur - (m.fadeOut || 3.0));
        g.gain.linearRampToValueAtTime(0, dur);
      }

      let lastNode = src;
      if (shifter) {
        lastNode.connect(shifter);
        lastNode = shifter;
      }
      lastNode.connect(g);
      g.connect(busBed);
      src.start(0);
      src.stop(dur);
    });

    // 3. Schedule Environmental Ambience (with Stackable vs Non-Stackable exclusivity & Fade In/Out)
    const nonStackableEv = (stk.env.tracks || []).find(ev => ev.stackable === false);

    (stk.env.tracks || []).forEach(ev => {
      if (!ev.clip || !buffers[ev.clip]) return;
      const evFx = getTrackEffectiveFx(ev);
      let evBuf = buffers[ev.clip];
      if (evFx.isRev && typeof reversed === 'function') evBuf = reversed(evBuf);
      const src = oc.createBufferSource();
      src.buffer = loopable(evBuf, 2.0);
      src.loop = true;

      let shifter = null;
      if (Math.abs(evFx.pitch) > 0.01 && bakeWorkletOk && typeof makeShifter === 'function') {
        try { shifter = makeShifter(oc, evFx.pitch); } catch(e) {}
      }
      if (shifter) {
        src.playbackRate.value = Math.max(0.05, evFx.speed);
      } else {
        src.playbackRate.value = Math.max(0.05, evFx.speed * Math.pow(2, evFx.pitch / 12));
      }

      const g = oc.createGain();
      g.gain.setValueAtTime(0, 0);

      const eFin = Math.max(0.1, ev.fadeIn != null ? ev.fadeIn : 3.0);
      const eFout = Math.max(0.1, ev.fadeOut != null ? ev.fadeOut : 3.0);
      const targetVol = ev.vol != null ? ev.vol : 0.70;

      if (ev.stackable === false) {
        if (ev.continuous) {
          g.gain.setValueAtTime(0, 0);
          g.gain.linearRampToValueAtTime(targetVol, Math.min(dur, eFin));
          g.gain.setValueAtTime(targetVol, Math.max(0, dur - eFout));
          g.gain.linearRampToValueAtTime(0, dur);
        } else {
          const evCycle = Math.max(10, ev.every || 45);
          const evDur = Math.max(3, ev.dur || 15);
          const fin = Math.min(eFin, evDur / 2);
          const fout = Math.min(eFout, evDur / 2);
          for (let t = 0; t < dur; t += evCycle) {
            const tEnd = Math.min(dur, t + evDur);
            g.gain.setValueAtTime(0, t);
            g.gain.linearRampToValueAtTime(targetVol, Math.min(tEnd, t + fin));
            if (tEnd - fout > t + fin) {
              g.gain.setValueAtTime(targetVol, tEnd - fout);
            }
            g.gain.linearRampToValueAtTime(0, tEnd);
          }
        }
      } else {
        if (!nonStackableEv) {
          if (ev.continuous) {
            g.gain.setValueAtTime(0, 0);
            g.gain.linearRampToValueAtTime(targetVol, Math.min(dur, eFin));
            g.gain.setValueAtTime(targetVol, Math.max(0, dur - eFout));
            g.gain.linearRampToValueAtTime(0, dur);
          } else {
            const evCycle = Math.max(10, ev.every || 45);
            const evDur = Math.max(3, ev.dur || 15);
            const fin = Math.min(eFin, evDur / 2);
            const fout = Math.min(eFout, evDur / 2);
            for (let t = 0; t < dur; t += evCycle) {
              const tEnd = Math.min(dur, t + evDur);
              g.gain.setValueAtTime(0, t);
              g.gain.linearRampToValueAtTime(targetVol, Math.min(tEnd, t + fin));
              if (tEnd - fout > t + fin) {
                g.gain.setValueAtTime(targetVol, tEnd - fout);
              }
              g.gain.linearRampToValueAtTime(0, tEnd);
            }
          }
        } else if (nonStackableEv.continuous) {
          g.gain.setValueAtTime(0, 0);
        } else {
          const nsCycle = Math.max(10, nonStackableEv.every || 45);
          const nsDur = Math.max(3, nonStackableEv.dur || 15);
          for (let t = 0; t < dur; t += nsCycle) {
            const tEnd = Math.min(dur, t + nsDur);
            g.gain.setValueAtTime(0, t);
            g.gain.setValueAtTime(0, tEnd);
            g.gain.linearRampToValueAtTime(targetVol, Math.min(dur, tEnd + eFin));
          }
        }
      }

      let lastNode = src;
      if (shifter) {
        lastNode.connect(shifter);
        lastNode = shifter;
      }
      lastNode.connect(g);
      g.connect(busEnvDuck);
      src.start(0);
      src.stop(dur);
    });

    // 4. Schedule Episodic Stings across the duration
    (stk.stings || []).forEach(stg => {
      if (!stg.clip || !buffers[stg.clip]) return;
      const baseInterval = Math.max(15, stg.interval || 300);
      const jitter = (stg.jitterPct || 40) / 100;
      let tSting = baseInterval * 0.4;

      while (tSting < dur - 5) {
        const roll = Math.random() * 100;
        if (roll <= (stg.chance || 85)) {
          const fx = getTrackEffectiveFx(stg);
          const rawBuf = buffers[stg.clip];
          const stgBuf = (fx.isRev && typeof reversed === 'function') ? reversed(rawBuf) : rawBuf;
          const src = oc.createBufferSource();
          src.buffer = stgBuf;
          const pitchOffset = fx.pitchVar > 0 ? (Math.random() * 2 - 1) * fx.pitchVar : 0;
          const finalPitch = fx.pitch + pitchOffset;

          let shifter = null;
          if (Math.abs(finalPitch) > 0.01 && bakeWorkletOk && typeof makeShifter === 'function') {
            try { shifter = makeShifter(oc, finalPitch); } catch(e) {}
          }
          if (shifter) {
            src.playbackRate.value = Math.max(0.05, fx.speed * (0.98 + 0.04 * Math.random()));
          } else {
            const pitchRatio = Math.pow(2, finalPitch / 12);
            src.playbackRate.value = Math.max(0.05, fx.speed * pitchRatio * (0.98 + 0.04 * Math.random()));
          }

          const hp = oc.createBiquadFilter();
          hp.type = 'highpass';
          hp.frequency.setValueAtTime(Math.max(20, fx.lowcut), tSting);

          const lp = oc.createBiquadFilter();
          lp.type = 'lowpass';
          lp.frequency.setValueAtTime(Math.min(20000, fx.highcut), tSting);

          const g = oc.createGain();
          g.gain.setValueAtTime(stg.vol || 0.8, tSting);

          let lastNode = src;
          if (shifter) {
            lastNode.connect(shifter);
            lastNode = shifter;
          }
          lastNode.connect(hp);
          hp.connect(lp);
          lastNode = lp;

          if (fx.grit > 0.01 && typeof gritCurve === 'function') {
            const ws = oc.createWaveShaper();
            ws.curve = gritCurve(fx.grit);
            lastNode.connect(ws);
            lastNode = ws;
          }

          lastNode.connect(g);
          lastNode = g;

          if (oc.createStereoPanner) {
            try {
              const panOffset = fx.panVar > 0 ? (Math.random() * 2 - 1) * fx.panVar : 0;
              const finalPan = Math.max(-1, Math.min(1, (fx.pan || 0) + panOffset));
              const panner = oc.createStereoPanner();
              panner.pan.setValueAtTime(finalPan, tSting);
              lastNode.connect(panner);
              lastNode = panner;
            } catch(e) {}
          }

          lastNode.connect(busStings);

          if (fx.verb > 0.01 && bakeVerbConvolver) {
            const send = oc.createGain();
            send.gain.setValueAtTime(fx.verb, tSting);
            g.connect(send);
            send.connect(bakeVerbConvolver);
          }

          src.start(tSting);
        }
        tSting += baseInterval * (1 + (Math.random() - 0.5) * 2 * jitter);
      }
    });

    // 5. Schedule Combat Multi-Track Layers & Progression
    ensureCombatTracks(stk.combat);
    const busCombatDanger = oc.createGain();
    const busCombatFull = oc.createGain();
    busCombatDanger.connect(busCombat);
    busCombatFull.connect(busCombat);

    if (stk.combat.intensity === 1) {
      busCombatDanger.gain.setValueAtTime(1.0, 0);
      busCombatFull.gain.setValueAtTime(0.0, 0);
    } else if (stk.combat.intensity === 2) {
      busCombatFull.gain.setValueAtTime(1.0, 0);
      busCombatDanger.gain.setValueAtTime(stk.combat.layerProgression !== false ? 1.0 : 0.0, 0);
    } else {
      busCombatDanger.gain.setValueAtTime(0.0, 0);
      busCombatFull.gain.setValueAtTime(0.0, 0);
    }

    // Schedule Danger tracks
    stk.combat.dangerTracks.forEach(tr => {
      if (!tr.clip || !buffers[tr.clip]) return;
      const trFx = getTrackEffectiveFx(tr);
      let trBuf = buffers[tr.clip];
      if (trFx.isRev && typeof reversed === 'function') trBuf = reversed(trBuf);
      const hasInternalLoop = (tr.loopStart != null && tr.loopStart > 0) || (tr.loopEnd != null && tr.loopEnd > 0 && tr.loopEnd < trBuf.duration);
      const src = oc.createBufferSource();
      if (hasInternalLoop) {
        src.buffer = trBuf;
        src.loop = true;
        src.loopStart = tr.loopStart || 0;
        src.loopEnd = (tr.loopEnd && tr.loopEnd > (tr.loopStart || 0)) ? tr.loopEnd : trBuf.duration;
      } else {
        src.buffer = loopable(trBuf, 1.5);
        src.loop = true;
      }

      let shifter = null;
      if (Math.abs(trFx.pitch) > 0.01 && bakeWorkletOk && typeof makeShifter === 'function') {
        try { shifter = makeShifter(oc, trFx.pitch); } catch(e) {}
      }
      if (shifter) {
        src.playbackRate.value = Math.max(0.05, trFx.speed);
      } else {
        src.playbackRate.value = Math.max(0.05, trFx.speed * Math.pow(2, trFx.pitch / 12));
      }

      const g = oc.createGain();
      g.gain.setValueAtTime(tr.vol != null ? tr.vol : 0.85, 0);

      let lastNode = src;
      if (shifter) {
        lastNode.connect(shifter);
        lastNode = shifter;
      }
      lastNode.connect(g);
      g.connect(busCombatDanger);
      src.start(0);
      src.stop(dur);
    });

    // Schedule Full Combat tracks
    stk.combat.fullCombatTracks.forEach(tr => {
      if (!tr.clip || !buffers[tr.clip]) return;
      const trFx = getTrackEffectiveFx(tr);
      let trBuf = buffers[tr.clip];
      if (trFx.isRev && typeof reversed === 'function') trBuf = reversed(trBuf);
      const hasInternalLoop = (tr.loopStart != null && tr.loopStart > 0) || (tr.loopEnd != null && tr.loopEnd > 0 && tr.loopEnd < trBuf.duration);
      const src = oc.createBufferSource();
      if (hasInternalLoop) {
        src.buffer = trBuf;
        src.loop = true;
        src.loopStart = tr.loopStart || 0;
        src.loopEnd = (tr.loopEnd && tr.loopEnd > (tr.loopStart || 0)) ? tr.loopEnd : trBuf.duration;
      } else {
        src.buffer = loopable(trBuf, 1.5);
        src.loop = true;
      }

      let shifter = null;
      if (Math.abs(trFx.pitch) > 0.01 && bakeWorkletOk && typeof makeShifter === 'function') {
        try { shifter = makeShifter(oc, trFx.pitch); } catch(e) {}
      }
      if (shifter) {
        src.playbackRate.value = Math.max(0.05, trFx.speed);
      } else {
        src.playbackRate.value = Math.max(0.05, trFx.speed * Math.pow(2, trFx.pitch / 12));
      }

      const g = oc.createGain();
      g.gain.setValueAtTime(tr.vol != null ? tr.vol : 0.95, 0);

      let lastNode = src;
      if (shifter) {
        lastNode.connect(shifter);
        lastNode = shifter;
      }
      lastNode.connect(g);
      g.connect(busCombatFull);
      src.start(0);
      src.stop(dur);
    });

    if (statusEl) statusEl.textContent = 'Rendering ' + Math.round(dur/60) + '-minute audio buffer (running fast offline)...';

    const rendered = await oc.startRendering();

    if (statusEl) statusEl.textContent = 'Encoding 16-bit PCM WAV file...';

    const n = rendered.length;
    const chs = [rendered.getChannelData(0), rendered.getChannelData(1)];
    let peak = 0;
    chs.forEach(d => { for (let i = 0; i < n; i++) if (Math.abs(d[i]) > peak) peak = Math.abs(d[i]); });
    const k = peak < 1e-6 ? 1 : 0.89 / peak;

    const wavData = wav(chs, sr, k);
    const wavBlob = new Blob([wavData], { type: 'audio/wav' });
    const wavUrl = URL.createObjectURL(wavBlob);

    const creditsText = generateSoundtrackCredits(stk, dur);
    const mbSize = (wavBlob.size / 1e6).toFixed(1);

    bakedStk = {
      name: slug(stk.name || 'soundtrack'),
      dur: dur,
      wavData: wavData,
      wavUrl: wavUrl,
      credits: creditsText
    };
    window.bakedStk = bakedStk;

    if (audioEl) {
      audioEl.src = wavUrl;
      if (typeof audioEl.load === 'function') audioEl.load();
    }

    if (infoEl) {
      infoEl.textContent = 'Render complete: ' + Math.round(dur/60) + ' min (' + mbSize + ' MB WAV) · 44.1kHz 16-bit stereo';
    }

    if (resultBox) resultBox.style.display = 'block';
    if (statusEl) statusEl.textContent = '✅ ' + Math.round(dur/60) + '-minute sample rendered successfully!';
    stkFeedback('Bake complete! You can audition below or download the WAV / ZIP bundle.');

  } catch(err) {
    console.error('Bake error:', err);
    if (statusEl) statusEl.textContent = '❌ Render failed: ' + err.message;
  } finally {
    if (btn) {
      btn.disabled = false;
      btn.textContent = '📦 Bake Sample';
    }
  }
}

function generateSoundtrackCredits(stk, dur) {
  const L = [];
  L.push('KRATOR: RECKONING OF THE GODS - REGIONAL SOUNDTRACK EXPORT');
  L.push('Region: ' + (stk.name || 'Custom Region'));
  L.push('Sample Duration: ' + Math.round(dur/60) + ' minutes (' + dur + ' seconds)');
  L.push('Render Date: ' + new Date().toISOString().slice(0, 10));
  L.push('Master Bus Volume: ' + Math.round((stk.masterVol || 0.9) * 100) + '%');

  const mb = (stk.bed && stk.bed.major) ? stk.bed.major : {};
  const cycle = Math.max(20, mb.cycle || 90);
  const duty = Math.max(10, Math.min(100, mb.duty != null ? mb.duty : 70));
  const purePct = Math.max(0, Math.min(100, mb.silencePurePct != null ? mb.silencePurePct : 0));
  const musicSec = Math.round(cycle * (duty / 100));
  const breakSec = cycle - musicSec;
  const pureSec = Math.round(breakSec * (purePct / 100));
  const ambSec = breakSec - pureSec;
  L.push('Pacing Cycle: ' + cycle + 's (Music: ' + musicSec + 's [' + duty + '%], Ambience Breather: ' + ambSec + 's, Total Silence: ' + pureSec + 's)');
  L.push('');
  L.push('ATTRIBUTIONS & CREDITS FOR INCLUDED RECORDINGS:');
  L.push('All audio recordings utilized in this regional soundtrack conform to commercial-grade CC0, Public Domain, or CC-BY licensing.');
  L.push('');

  if (stk.bed.major && stk.bed.major.clip) {
    const c = getClipOrCutMeta(stk.bed.major.clip) || {};
    L.push('• Major Bed: "' + (c.title || stk.bed.major.name || stk.bed.major.clip) + '" by ' + (c.user || 'Unknown') + ' [' + (c.lic || c.license || 'Custom') + ']');
    if (c.page) L.push('  Source: ' + c.page);
  }

  (stk.bed.minors || []).forEach((m, i) => {
    const c = getClipOrCutMeta(m.clip) || {};
    L.push('• Minor Bed #' + (i + 1) + ': "' + (c.title || m.name || m.clip) + '" by ' + (c.user || 'Unknown') + ' [' + (c.lic || c.license || 'Custom') + ']');
    if (c.page) L.push('  Source: ' + c.page);
  });

  (stk.env.tracks || []).forEach((ev, i) => {
    const c = getClipOrCutMeta(ev.clip) || {};
    L.push('• Environmental Loop #' + (i + 1) + ': "' + (c.title || ev.name || ev.clip) + '" by ' + (c.user || 'Unknown') + ' [' + (c.lic || c.license || 'Custom') + ']');
    if (c.page) L.push('  Source: ' + c.page);
  });

  (stk.stings || []).forEach((s, i) => {
    const c = getClipOrCutMeta(s.clip) || {};
    const sFx = getTrackEffectiveFx(s);
    L.push('• Episodic Sting #' + (i + 1) + ': "' + (c.title || s.name || s.clip) + '" by ' + (c.user || 'Unknown') + ' [' + (c.lic || c.license || 'Custom') + ']');
    L.push('  Pitch: ' + (sFx.pitch >= 0 ? '+' : '') + sFx.pitch + ' st (Var: ' + fmtPitchVar(sFx.pitchVar) + '), Pan: ' + fmtPan(sFx.pan) + ' (Var: ' + fmtPanVar(sFx.panVar) + ')');
    if (c.page) L.push('  Source: ' + c.page);
  });

  if (stk.combat) {
    ensureCombatTracks(stk.combat);
    (stk.combat.dangerTracks || []).forEach((tr, i) => {
      const c = getClipOrCutMeta(tr.clip) || {};
      L.push('• Danger Track #' + (i + 1) + ': "' + (c.title || tr.name || tr.clip) + '" by ' + (c.user || 'Unknown') + ' [' + (c.lic || c.license || 'Custom') + ']');
    });
    (stk.combat.fullCombatTracks || []).forEach((tr, i) => {
      const c = getClipOrCutMeta(tr.clip) || {};
      L.push('• Full Combat Track #' + (i + 1) + ': "' + (c.title || tr.name || tr.clip) + '" by ' + (c.user || 'Unknown') + ' [' + (c.lic || c.license || 'Custom') + ']');
    });
  }

  return L.join('\n');
}

// Trigger bake
if ($('stk-bake-btn')) $('stk-bake-btn').onclick = () => {
  const durEl = $('stk-bake-dur') || $('stk-bake-len');
  const dur = durEl ? (+durEl.value || 600) : 600;
  bakeSoundtrackSample(currentSoundtrack, dur);
};

if ($('stk-bake-dl-wav')) $('stk-bake-dl-wav').onclick = () => {
  if (!bakedStk) return;
  const a = document.createElement('a');
  a.href = bakedStk.wavUrl;
  a.download = bakedStk.name + '-' + Math.round(bakedStk.dur/60) + 'min.wav';
  a.click();
};

if ($('stk-bake-dl-zip')) $('stk-bake-dl-zip').onclick = () => {
  if (!bakedStk) return;
  const enc = new TextEncoder();
  const zipBlob = zip([
    { name: bakedStk.name + '-' + Math.round(bakedStk.dur/60) + 'min.wav', data: bakedStk.wavData },
    { name: bakedStk.name + '-credits.txt', data: enc.encode(bakedStk.credits) }
  ]);
  const a = document.createElement('a');
  a.href = URL.createObjectURL(zipBlob);
  a.download = bakedStk.name + '-' + Math.round(bakedStk.dur/60) + 'min-bundle.zip';
  a.click();
};









initMusicState();

updateSoundscapeSim();

{ const h = (location.hash || '').slice(1); if (TABS.includes(h)) showTab(h); }

/* ---------- capabilities: saving files, comments, shared cuts and scenes ---------- */
(async () => {
  if (!window.claude || !window.claude.use) {
    $('sc-wav').hidden = true; $('cut-wav').hidden = true;
    savedNote = 'Shared scenes and cut clips need this page opened in claude.ai. Work made here stays in this browser.';
    renderScenes(); renderCuts(); return;
  }
  const [downloads, comments, db, user] = await Promise.all(['downloads', 'comments', 'db', 'user'].map(n => window.claude.use(n).catch(() => null)));
  downloadsApi = downloads;
  if (!downloads) { $('cut-wav').hidden = true; $('sc-wav').hidden = true; $('sc-wavmsg').textContent = 'Saving files is not available in this view; you can still listen here.'; }
  else $('sc-wav').onclick = async () => {
    if (!baked) return;
    const fmt = $('sc-fmt').value, msgEl = $('sc-wavmsg');
    try {
      if (fmt !== 'wav') msgEl.textContent = 'Encoding MP3...';
      const f = fmt === 'wav' ? { data: baked.wav, ext: 'wav', label: 'WAV' } : await encodeAs(fmt, baked.chs, baked.sr, baked.k, p => { msgEl.textContent = 'Encoding MP3... ' + Math.round(p * 100) + '%'; });
      await downloads.save({ filename: baked.name + '.zip', data: zip([{ name: baked.name + '.' + f.ext, data: f.data }, { name: baked.name + '-credits.txt', data: new TextEncoder().encode(baked.credits) }]) });
      msgEl.textContent = 'Saved ' + baked.name + '.zip (' + f.label + ' and a credits file).' + (f.ext === 'mp3' && baked.seamless ? MP3_LOOP_NOTE : '');
    }
    catch (e) { msgEl.textContent = e && e.code === 'declined' ? 'Not saved.' : 'Could not save the file here (' + ((e && (e.code || e.message)) || 'error') + ').'; }
  };
  if (comments) {
    commentsOn = true;
    window.openComments = async target => {
      try { await comments.openComposer({ element: target }); }
      catch (e) { if (e && ['unavailable', 'not_granted', 'capability_disabled', 'capability_removed'].includes(e.code)) { commentsOn = false; document.querySelectorAll('.cmt').forEach(b => { b.hidden = true; }); } }
    };
    document.querySelectorAll('.cmt').forEach(b => { b.hidden = false; });
    $('ed-comment').onclick = () => openComments($('tab-cut'));
    $('sc-comment').onclick = () => openComments($('tab-scene'));
  }
  if (!db) {
    savedNote = 'Shared scenes and cut clips need this page opened in claude.ai while signed in. Work made here stays in this browser.';
    renderScenes(); renderCuts(); return;
  }
  dbApi = db;
  /* Usage notes, one document per clip id. Never rename this collection (README, "Saved work survives updates"). */
  let noteTimer = null;
  /* Cues, one document per cue id. Never rename this collection. */
  db.collection('cues').onSnapshot(snap => {
    sharedCues = snap.docs.map(d => { const x = d.data() || {}; return { id: d.id, c: KCUE.clean(x), by: x.by || null }; }).filter(x => x.c.id);
    renderCueList();
  }, () => {});
  db.collection('notes').onSnapshot(snap => {
    const next = {};
    snap.docs.forEach(d => { const n = d.data() || {}; next[d.id] = { status: DATA.statuses.includes(n.status) ? n.status : 'candidate',
      use: String(n.use || '').slice(0, 120), text: String(n.text || '').slice(0, 1000), by: n.by || null, at: +n.at || 0 }; });
    notes = next; clearTimeout(noteTimer); noteTimer = setTimeout(renderLibrary, 100);
  }, () => {});
  /* Subscribe first; who is viewing only decides the "yours" labels and Delete, so it fills in when it answers. */
  const within = (p, d) => Promise.race([p.catch(() => d), new Promise(r => setTimeout(() => r(d), 4000))]);
  if (user) Promise.all([within(user.id(), null), within(user.isOwner(), false)]).then(([id, own]) => { me = id; isOwner = !!own; renderScenes(); renderCuts(); });
  db.collection('cuts').orderBy('at', 'desc').limit(300).onSnapshot(snap => {
    sharedCuts = snap.docs.map(d => { const c = d.data() || {}; return { id: d.id, name: String(c.name || 'Cut').slice(0, 60), clip: clipId(c.clip),
      start: clamp(+c.start || 0, 0, 7200), end: clamp(+c.end || 0, 0, 7200), xf: clamp(+c.xf || 0, 0, 5), fx: c.fx ? cleanFx(c.fx) : null, by: c.by || null }; }).filter(c => c.end > c.start);
    renderCuts();
  }, e => { savedNote = 'Saved cut clips could not load (' + ((e && e.code) || 'error') + ').'; renderCuts(); });
  $('sc-save').hidden = false;
  const col = db.collection('scenes');
  col.orderBy('at', 'desc').limit(200).onSnapshot(snap => {
    scenesError = null;
    savedScenes = snap.docs.map(d => ({ id: d.id, m: d.data() })).filter(x => x.m && Array.isArray(x.m.tracks));
    renderScenes();
  }, e => { scenesError = (e && e.code) || 'error'; renderScenes(); });
  $('sc-save').onclick = async () => {
    if (!scene.name) { smsg('Give the scene a name first.'); $('sc-name').focus(); return; }
    const body = { ...JSON.parse(JSON.stringify(scene)), by: me, at: Date.now() };
    try {
      if (sceneDoc) await col.doc(sceneDoc).set(body); else sceneDoc = (await col.add(body)).id;
      smsg('Saved "' + scene.name + '". Everyone on this page can load it.');
    } catch (e) {
      smsg(e && (e.code === 'permission_denied' || e.code === 'not_granted') ? 'Only editors of this page can share scenes. Your scene stays on this device.' : 'Could not save the scene (' + ((e && e.code) || 'error') + ').');
    }
  };
})();
