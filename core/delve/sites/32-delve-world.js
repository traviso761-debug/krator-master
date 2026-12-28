// ================================================================= CORE — delve sites: ten Ancient ruins across the crater  [G data]
// openworld/PLAN-ANCIENT-SITES-10.md (the owner, 2026-12-21: "build the 10 proposed stations"; the proposal's defaults kept). Ten
// small Ancient ruins, each a building type LORE.md section 4 lists that no site on the map showed: the Ward (a hospital), the Cold
// Stacks (a data vault), the Dry Well (a missile silo), the Candles (a fuel depot), the Pens (submarine pens), the Nest (a crashed
// aerial drone carrier), the Lockup (a police station and detention block), the Crib (a robotics works), the Larder (a seed and
// gene vault) and the Long Rail (a mass-driver launch rail). None is extraplanar. Points are scale model 5.1 pixels (2 km a pixel);
// heights from `h`, means from `tm`, read 2026-12-15 (the Pens' height is the Ring Sea's level at the cliff foot; the Long Rail's
// is its breech). Names are working names; `xan` holds the name the nearest people use.
//
//   KDELVE.SITES.world() -> [site, ...]   built at call time from KHAZ (needs core/hazard 20, 25-core-hazard-ancient.js and
//                                         27-core-hazard-world.js loaded first), each through KDELVE.site
//
// The proposal's defaults (the doc "Ten more Ancient sites (proposals)", kept 2026-12-21): the Dry Well's payload bay is empty; the
// Nest is an aircraft; the Lockup's register gives names and charges only; the Crib makes keeper-class bots, never a 9 m mech; the
// Long Rail fed the Station; the Larder is the sister site of Dalab's God (a rumour, the index the proof); the new machines (foam
// drone, hull crawler, track crawler) are dresses of an_lifter, an_sweeper and an_porter (`dress` on the guardian).
// Every opening is a drawn door, hatch, shutter, grille, gate, cage or ladder: no void doorway (the owner, 2026-12-10).
(function(root){
  'use strict';
  var D=root.KDELVE;if(!D)throw new Error('core/delve/sites/32-delve-world.js: load core/delve/20-core-delve.js first');
  var L=function(a,b,kind,state){return {a:a,b:b,opening:{kind:kind,state:state||'open'}};};
  var C=function(id,kind,at,size,inside,light){return {id:id,kind:kind,at:at,size:size,inside:!!inside,light:light};};

  function ward(K){return D.site({
    id:'as-ward',name:'The Ward',xan:'the White House',px:[660,640],elev:3381,mean:9,tier:2,claim:'none',fifth:false,region:'iron-republic',
    was:'a hospital on a terrace over a highland valley: a ward block, a surgical wing, an isolation wing, a pharmacy; one wing toppled',
    danger:'the house admits whoever enters as a patient: a chime and a cyan cross, then sedation, a gurney and quarantine seals',
    entrances:['terrace'],
    cells:[C('terrace','yard',[70,0,0],[40,0,50]),C('lobby','hall',[38,0,0],[16,5,14],true,'strips'),
      C('wards','hall',[10,0,-16],[28,5,14],true,'dim'),C('surgery','room',[10,0,16],[18,4,12],true,'glow'),
      C('isolation','room',[-16,0,16],[14,4,12],true,'dark'),C('pharmacy','store',[-16,0,-16],[12,4,10],true,'dark'),
      C('wing','yard',[-44,0,-6],[30,0,34])],
    links:[L('terrace','lobby','door'),L('lobby','wards','door'),L('lobby','surgery','pressure-door','cycling'),L('wards','pharmacy','shutter','locked'),
      L('surgery','isolation','pressure-door','locked'),L('wards','wing','breach')],
    hazards:[
      {id:'wd-admit',cell:'lobby',name:'Triage',hazard:K.sedate({reach:10,seed:'wd-admit'})},
      {id:'wd-gurney',cell:'surgery',name:'The restraint gurney',hazard:K.arrest({w:2.4,d:3,term:3*3600,seed:'wd-gurney',
        sign:'a gurney with open cuffs; the cross on the floor leads to it'})},
      {id:'wd-seal',cell:'surgery',name:'The quarantine seal',hazard:K.blastDoor({w:2,h:2.5,period:600,warn:5,seed:'wd-seal'})},
      {id:'wd-mould',cell:'isolation',name:'The mould bloom',hazard:K.make({kind:'poison',danger:.5,dose:.06,shape:{type:'box',w:14,h:4,d:12},
        falloff:'none',soak:{full:240,from:0,out:900},tell:{colour:'#8a9a50',fx:'spores',sound:null,sign:'black-green bloom on every wall; the air tastes of it'}})}],
    guardians:[
      {id:'wd-orderly1',key:'an_mender',role:'keeper',cell:'lobby',routine:{kind:'round',path:['lobby','wards','lobby']},
        tell:'a chime, and its arms unfold the gurney',wakes:'near',note:'an orderly: it sedates and carries, it does not kill'},
      {id:'wd-orderly2',key:'an_mender',role:'keeper',cell:'wards',routine:{kind:'round',path:['wards','pharmacy','wards']},tell:'a chime'},
      {id:'wd-orderly3',key:'an_mender',role:'keeper',cell:'surgery',routine:{kind:'post'},tell:'the surgical lamps come up'},
      {id:'wd-courier',key:'an_courier',role:'keeper',cell:'wards',routine:{kind:'round',path:['wards','lobby','surgery']},note:'carries medicine nobody takes'},
      {id:'wd-watcher',key:'an_watcher',role:'keeper',cell:'lobby',routine:{kind:'round',path:['lobby','wards','surgery']},note:'calls the orderlies'}],
    finds:[
      {id:'wd-steel',item:'ancient_surgical_steel',kg:40,cell:'surgery'},
      {id:'wd-ampoules',item:'ancient_sealed_ampoules',kg:6,cell:'pharmacy',note:'most spoiled; a few still good'},
      {id:'wd-bed',item:'ancient_diagnostic_bed',kg:220,at:[10,0,10],rc:'RC-4',cell:'surgery',note:'still reads a body'},
      {id:'wd-arms',at:[-16,0,-21],item:'ancient_prosthetic_arm',kg:9,count:2,cell:'pharmacy',note:'fit the character kit\'s cybernetic arms'},
      {id:'wd-patient',item:'remains_in_clean_bed',kg:30,cell:'wards',note:'a bed kept clean for a thousand years round its patient\'s bones'}],
    knows:{who:['republic-shepherds','republic-surgeons'],tier:2},
    lore:['The shepherds call it the White House and never pass its lobby.',
      'A Republic deserter went in hurt and came out with a new arm, and wants to go back for the other.']});}

  function stacks(K){return D.site({
    id:'as-stacks',name:'The Cold Stacks',xan:'the Ice Door',px:[667,290],elev:6564,mean:-14,tier:3,claim:'historians',fifth:false,region:'nw-outer-wall',
    was:'a data vault cut into the outer wall at 6.5 km: a portal, a long cold gallery, four halls of racks',
    danger:'heat at a hall door floods the hall with inert gas (an amber strobe and a klaxon, 20 s); thin air and cold',
    entrances:['firn'],
    cells:[C('firn','field',[80,0,0],[40,0,30]),C('adit','adit',[52,0,0],[12,5,8],true,'dark'),C('gallery','gallery',[24,0,0],[40,4,6],true,'dark'),
      C('hall1','hall',[32,0,-14],[16,5,16],true,'dark'),C('hall2','hall',[32,0,14],[16,5,16],true,'dark'),
      C('hall3','hall',[12,0,-14],[16,5,16],true,'dim'),C('hall4','hall',[12,0,14],[16,5,16],true,'dark')],
    links:[L('firn','adit','blast-door','jammed'),L('adit','gallery','pressure-door'),L('gallery','hall1','door','shut'),L('gallery','hall2','door'),
      L('gallery','hall3','door','shut'),L('gallery','hall4','door','locked')],
    hazards:[
      {id:'sk-flood1',cell:'hall1',name:'The fire guard',hazard:K.inertFlood({w:16,h:5,d:16,seed:'sk-flood1'})},
      {id:'sk-flood3',cell:'hall3',name:'The fire guard',hazard:K.inertFlood({w:16,h:5,d:16,seed:'sk-flood3'})},
      {id:'sk-cold',cell:'gallery',name:'The cold',hazard:K.make({kind:'cold',danger:.4,dose:.3,shape:{type:'box',w:40,h:4,d:6},
        tell:{colour:'#bfe6ff',fx:'frost',sound:'wind',sign:'rime on the racks; breath freezes on the beard'}})},
      {id:'sk-firn',cell:'firn',at:[90,0,0],name:'The firn',hazard:K.make({kind:'slip',shape:{type:'box',w:30,h:2,d:30},
        tell:{sign:'wind-polished firn over the portal\'s apron'}})}],
    guardians:[
      {id:'sk-archivist1',key:'an_sweeper',role:'keeper',cell:'gallery',routine:{kind:'round',path:['gallery','hall1','hall2','gallery']},
        tell:'its brushes stop; it turns toward what moved',note:'carries anything moved back to its slot, and takes it from you to do it'},
      {id:'sk-archivist2',key:'an_sweeper',role:'keeper',cell:'hall3',routine:{kind:'round',path:['hall3','hall4','gallery']},tell:'its brushes stop'},
      {id:'sk-watcher1',key:'an_watcher',role:'keeper',cell:'hall1',routine:{kind:'post'}},
      {id:'sk-watcher2',key:'an_watcher',role:'keeper',cell:'hall4',routine:{kind:'post'}}],
    finds:[
      {id:'sk-cores',item:'ancient_data_core',kg:3,count:6,rc:'RC-5',cell:'hall3',note:'only the Order, and perhaps the Yusar, can read them'},
      {id:'sk-cable',item:'superconducting_cable',kg:400,cell:'gallery'},
      {id:'sk-copper',item:'coolant_copper',kg:900,cell:'hall2'},
      {id:'sk-diary',item:'frozen_expedition_diary',kg:.6,cell:'adit',note:'a frozen camp at the portal; the diary stops mid-line'}],
    knows:{who:['order-of-historians'],tier:2},
    lore:['The Order of Historians has one catalogue line naming the vault and would give a great deal for it.',
      'What is on the cores is a question several people would kill to answer first.']});}

  function dryWell(K){return D.site({
    id:'as-drywell',name:'The Dry Well',xan:'the Three Mouths',px:[870,1040],elev:756,mean:15,tier:3,claim:'none',fifth:false,region:'crater-drylands-s',
    was:'a missile field: three silos, a launch capsule 30 m down reached by a personnel shaft, an equipment room, a tube gallery',
    danger:'the shaft, propellant fumes pooling in the low rooms, the third silo\'s lid cycling each dawn, blast doors',
    taboo:{of:['talovolci'],why:'"the tomb of the sky-fire": the Talovolci will not camp in sight of the craters',r:400},
    entrances:['plain'],
    cells:[C('plain','field',[120,0,0],[80,0,80]),C('pad','yard',[40,0,0],[46,0,34]),
      C('crater1','pit',[40,0,-48],[26,6,26]),C('crater2','pit',[40,0,48],[26,6,26]),C('silo3','shaft',[0,-30,0],[12,34,12]),
      C('headhouse','room',[30,0,22],[8,4,8],true,'dark'),C('capsule','room',[-30,-30,24],[16,4,10],true,'strips'),
      C('equipment','room',[-30,-30,-8],[14,4,10],true,'dark'),C('tubegallery','gallery',[-12,-30,-8],[10,4,6],true,'dark')],
    links:[L('plain','pad','open-air'),L('pad','crater1','ladder'),L('pad','crater2','ladder'),L('pad','headhouse','door','jammed'),
      L('headhouse','capsule','ladder'),L('capsule','equipment','blast-door','locked'),L('equipment','tubegallery','door'),
      L('tubegallery','silo3','hatch','shut')],
    hazards:[
      {id:'dw-lid',cell:'pad',at:[0,0,0],name:'The silo lid',hazard:K.blastDoor({w:12,h:1.5,d:12,period:86400,warn:40,on:600,seed:'dw-lid'})},
      {id:'dw-shaft',cell:'headhouse',name:'The personnel shaft',hazard:K.make({kind:'fall',shape:{type:'cyl',r:1.2,h:30},
        tell:{sign:'a ladder down a round shaft; its rungs are rusted thin'}})},
      {id:'dw-fumes',cell:'equipment',name:'Propellant fumes',hazard:K.make({kind:'gas',danger:.7,dose:.3,shape:{type:'box',w:14,h:1.4,d:10},
        falloff:'smooth',soak:{full:120,from:0,out:600},tell:{colour:'#c8a04a',fx:'haze',sound:null,sign:'a sweet, eye-stinging haze lying on the floor'}})},
      {id:'dw-door',cell:'capsule',name:'The capsule\'s blast door',hazard:K.blastDoor({w:4,h:3.6,period:120,seed:'dw-door'})}],
    guardians:[
      {id:'dw-trooper1',key:'an_trooper',role:'hunter',cell:'pad',routine:{kind:'patrol',path:['pad','crater1','pad','crater2','pad']},
        tell:'its forearms come up as a shield and the drum spins',wakes:'near'},
      {id:'dw-trooper2',key:'an_trooper',variant:1,role:'hunter',cell:'capsule',routine:{kind:'patrol',path:['capsule','equipment','tubegallery']},
        tell:'the yellow trooper raises its forearms; the drum spins',wakes:'near'},
      {id:'dw-lifter',key:'an_lifter',role:'keeper',cell:'pad',routine:{kind:'round',path:['pad','silo3','pad']},note:'opens the lid each dawn for a maintenance round it never finishes'}],
    finds:[
      {id:'dw-gyro',item:'ancient_guidance_gyro',kg:28,rc:'RC-5',cell:'tubegallery'},
      {id:'dw-motor',item:'ancient_rocket_motor_alloy',kg:2400,cell:'silo3',note:'the missile\'s motor; its payload bay is empty, and nobody knows who emptied it'},
      {id:'dw-keys',item:'launch_capsule_keys',kg:.4,count:2,cell:'capsule'},
      {id:'dw-log',at:[-30,-30,19],item:'launch_log_plate',kg:2,cell:'capsule',note:'holds a target code: a rare hard clue to who fought whom'}],
    knows:{who:['talovolci','pylon-garrison'],tier:2},
    lore:['Pylon wants it for Iziz; the Talovolci call the two craters a tomb.',
      'The two blown silos are the war\'s own scars: something hit them from outside.']});}

  function candles(K){return D.site({
    id:'as-candles',name:'The Candles',xan:'the Blue Wicks',px:[1320,1120],elev:3600,mean:5,tier:2,claim:'none',fifth:false,region:'yuni-emirate',
    was:'a fuel depot on a badland terrace: fourteen tanks in earth bunds, a pump house, a control room, a valve gallery, a pipeline toward the Abyss',
    danger:'vapour pooling in the bunds, flash fires, tar; fire-suppression drones that smother any flame and whoever carries it',
    entrances:['road'],
    cells:[C('road','yard',[130,0,0],[30,0,30]),C('bund','field',[60,0,0],[110,0,100]),C('farm','tank',[60,0,0],[100,14,90]),
      C('pumphouse','hall',[10,0,-62],[20,6,12],true,'dim'),C('control','room',[-12,0,-62],[12,4,10],true,'strips'),
      C('valves','gallery',[-30,0,-62],[16,3,6],true,'dark'),C('store','store',[10,0,-80],[14,4,10],true,'dark'),
      C('pipeline','cut',[-80,0,-62],[60,0,6])],
    links:[L('road','bund','gate'),L('bund','farm','open-air'),L('bund','pumphouse','door'),L('pumphouse','control','door','shut'),
      L('control','valves','hatch'),L('pumphouse','store','shutter','shut'),L('valves','pipeline','hatch','jammed')],
    hazards:[
      {id:'cn-vapour',cell:'bund',name:'Vapour in the bund',hazard:K.make({kind:'gas',danger:.6,dose:.2,shape:{type:'box',w:110,h:1.2,d:100},
        falloff:'smooth',soak:{full:180,from:0,out:600},tell:{colour:'#b8c8e0',fx:'haze',sound:null,sign:'the air wavers over the bund floor; it smells of lamp oil'}})},
      {id:'cn-flash',cell:'bund',at:[60,0,30],name:'A flash fire',hazard:K.flashFire({r:8,seed:'cn-flash'})},
      {id:'cn-tar',cell:'bund',at:[30,0,-30],name:'A tar pool',hazard:K.make({kind:'sink',shape:{type:'cyl',r:5,h:1},move:{speed:.3,sink:.05,slip:0},
        tell:{sign:'a black pool skinned with dust; a lizard\'s bones half in it'}})},
      {id:'cn-foam',cell:'pumphouse',name:'The foam drones',hazard:K.foamDrone({r:14,seed:'cn-foam'})}],
    guardians:[
      {id:'cn-foam1',key:'an_lifter',dress:'foam-drone',role:'hunter',cell:'pumphouse',routine:{kind:'post'},
        tell:'a two-tone siren and a yellow beacon; the foam gun swings to the flame',wakes:'heat'},
      {id:'cn-foam2',key:'an_lifter',dress:'foam-drone',role:'hunter',cell:'bund',routine:{kind:'patrol',path:['bund','farm','bund']},
        tell:'a two-tone siren and a yellow beacon',wakes:'heat'},
      {id:'cn-foam3',key:'an_lifter',dress:'foam-drone',role:'hunter',cell:'farm',routine:{kind:'post'},tell:'a two-tone siren and a yellow beacon',wakes:'heat'},
      {id:'cn-watcher',key:'an_watcher',role:'keeper',cell:'pumphouse',routine:{kind:'round',path:['pumphouse','bund','farm']}}],
    finds:[
      {id:'cn-fuel',item:'ancient_refined_fuel',kg:540000,cell:'farm',note:'three of the fourteen tanks still hold product: bounded by the tanks drawn (the cargo rule)'},
      {id:'cn-valves',item:'ancient_valve',kg:60,count:4,cell:'valves'},
      {id:'cn-steel',item:'ancient_tank_steel',kg:12000,at:[95,0,-3],cell:'farm'},
      {id:'cn-pumps',item:'ancient_pump_rotor',kg:350,rc:'RC-1',cell:'store'}],
    knows:{who:['yuni-emirate','geomancers'],tier:2},
    lore:['Yuni claims the ground; the Geomancers of Locus claim the pipeline.',
      'The frontier\'s engines need fuel, and whoever holds the Candles sets its price.']});}

  function pens(K){return D.site({
    id:'as-pens',name:'The Pens',xan:'the Sea Doors',px:[829,961],elev:-1503,mean:25,tier:2,claim:'none',fifth:false,region:'ring-sea-shore',
    was:'submarine pens cut into the Ring Sea\'s cliff under a bomb-proof roof: three bays, a quay, a control room, a torpedo store',
    danger:'the tide floods the inner galleries twice a day, so every visit is a timed run; hatches, cranes, a submarine\'s stale air',
    entrances:['clifftop','mouth'],
    cells:[C('clifftop','yard',[96,0,0],[24,0,30]),C('stairhead','room',[70,0,0],[8,4,8],true,'dark'),
      C('gallery','gallery',[44,0,0],[36,4,6],true,'dark'),C('control','room',[44,0,-14],[14,4,10],true,'strips'),
      C('torpedoes','magazine',[44,0,14],[14,4,10],true,'dark'),C('quay','platform',[16,0,0],[8,0,78]),
      C('bay1','bay',[-22,0,-26],[64,10,16]),C('bay2','bay',[-22,0,0],[64,10,16]),C('bay3','bay',[-22,0,26],[64,10,16]),
      C('mouth','field',[-72,0,0],[30,0,80])],
    links:[L('clifftop','stairhead','hatch'),L('stairhead','gallery','door'),L('gallery','control','door','shut'),L('gallery','torpedoes','blast-door','locked'),
      L('gallery','quay','shutter','cycling'),L('quay','bay1','ladder'),L('quay','bay2','ladder'),L('quay','bay3','ladder'),L('bay2','mouth','open-air')],
    hazards:[
      {id:'pn-tide',cell:'gallery',name:'The flood tide',hazard:K.tideGate({w:36,h:4,d:6,seed:'pn-tide'})},
      {id:'pn-tidequay',cell:'quay',name:'The quay under the flood',hazard:K.tideGate({w:8,h:3,d:78,seed:'pn-tide'})},
      {id:'pn-air',cell:'bay2',at:[-22,0,0],name:'The submarine\'s air',hazard:K.make({kind:'gas',danger:.6,dose:.2,shape:{type:'box',w:50,h:4,d:6},
        soak:{full:200,from:0,out:600},tell:{colour:'#a0a890',fx:'haze',sound:null,sign:'the hatch breathes out air that has not moved in a thousand years'}})},
      {id:'pn-crane',cell:'quay',at:[16,0,-26],name:'The dock crane',hazard:K.blastDoor({w:4,h:6,d:4,period:900,warn:6,seed:'pn-crane'})}],
    guardians:[
      {id:'pn-crawler1',key:'an_sweeper',dress:'hull-crawler',role:'keeper',cell:'bay2',routine:{kind:'round',path:['bay2','bay1','bay3','bay2']},
        tell:'a scraping, and a lamp swinging round on the wet wall',note:'scrubs hulls; scrubs anything on the wall it cleans'},
      {id:'pn-crawler2',key:'an_sweeper',dress:'hull-crawler',role:'keeper',cell:'bay1',routine:{kind:'post'},tell:'a scraping'},
      {id:'pn-watcher',key:'an_watcher',role:'keeper',cell:'control',routine:{kind:'round',path:['control','gallery','quay']}}],
    finds:[
      {id:'pn-cells',item:'ancient_energy_cell',kg:120,count:4,cell:'bay2',note:'the submarine\'s batteries; the boat itself cannot be moved'},
      {id:'pn-sonar',item:'ancient_sonar_array',kg:85,rc:'RC-5',cell:'control'},
      {id:'pn-torpedo',item:'ancient_torpedo_body',kg:1400,count:3,cell:'torpedoes'},
      {id:'pn-tidechart',at:[44,0,-19],item:'pens_tide_table',kg:1,cell:'control',note:'the Ancients\' own tide table for the bays, still right to the minute'}],
    knows:{who:['hook-port-masters','hookfleet'],tier:2},
    lore:['Hook\'s port masters and the Hookfleet want it charted first.',
      'The floating twin of the Hull-Breakers\' grounded submarine at Bone Dry; a rival band could covet it.']});}

  function nest(K){return D.site({
    id:'as-nest',name:'The Nest',xan:'the Humming Tree',px:[940,690],elev:-988,mean:31,tier:3,claim:'none',fifth:false,region:'hyperjungle-n',
    was:'an aerial drone carrier, a lifting body the size of a ship, which came down in the war and broke in three in the giant trees',
    danger:'falls of 60 to 120 m; sections that shift as the trees grow (a creak first); centipedes nesting in the hangars; the drones',
    entrances:['floor'],
    cells:[C('floor','yard',[90,0,0],[40,0,40]),C('climb','platform',[56,60,0],[10,0,10]),
      C('bow','hangar',[30,60,-10],[26,6,14],true,'dim'),C('deck','hangar',[0,72,0],[34,7,16],true,'dim'),
      C('racks','bay',[-30,84,6],[22,6,12],true,'strips'),C('bridge','room',[0,80,-16],[12,4,8],true,'dark'),
      C('stern','platform',[-60,100,0],[20,0,14])],
    links:[L('floor','climb','ladder'),L('climb','bow','hatch'),L('bow','deck','door','jammed'),L('deck','racks','shutter','cycling'),
      L('deck','bridge','hatch','shut'),L('racks','stern','breach')],
    hazards:[
      {id:'ns-fall',cell:'climb',name:'The drop',hazard:K.make({kind:'fall',shape:{type:'cyl',r:10,h:4},tell:{sign:'the canopy floor is 60 m down, out of sight under the leaves'}})},
      {id:'ns-shift',cell:'deck',name:'The hull shifting',hazard:K.make({kind:'crush',danger:.8,shape:{type:'box',w:34,h:7,d:16},falloff:'none',
        cycle:{period:7200,warn:20,on:4},tell:{colour:'#c09060',fx:'dust',sound:'creak',sign:'a long creak from the trees and a fall of rust before the deck lurches'}})},
      {id:'ns-centipede',cell:'bow',name:'The centipede nest',hazard:K.make({kind:'poison',danger:.6,dose:.4,shape:{type:'box',w:26,h:6,d:14},
        tell:{colour:'#a05030',fx:'spores',sound:'click',sign:'shed skins as long as a man and a clicking in the dark'}})},
      {id:'ns-swarm',cell:'racks',name:'The swarm',hazard:K.sentry({reach:40,period:1800,warn:8,on:60,seed:'ns-swarm',danger:.7})}],
    guardians:[1,2,3,4,5,6].map(function(i){return {id:'ns-wasp'+i,key:'an_wasp',role:'hunter',cell:i<5?'racks':'deck',routine:{kind:i<5?'post':'patrol',
      path:i<5?null:['deck','bow','deck']},tell:'a red eye lights and the fans whine up',wakes:'swarm'};}).concat([
      {id:'ns-watcher',key:'an_watcher',role:'keeper',cell:'bridge',routine:{kind:'round',path:['bridge','deck','racks']}}]),
    finds:[
      {id:'ns-airframe',item:'ancient_drone_airframe',kg:45,count:3,cell:'racks'},
      {id:'ns-cell',at:[-30,84,0],item:'ancient_energy_cell',kg:120,cell:'racks',note:'the cell that keeps the swarm cycling'},
      {id:'ns-alloy',item:'ancient_deck_alloy',kg:3200,cell:'deck'},
      {id:'ns-flightlog',item:'carrier_flight_plate',kg:4,rc:'RC-5',cell:'bridge',note:'its last heading, and what it was fleeing'}],
    knows:{who:['port-goto-loggers','beast-riders'],tier:2},
    lore:['Port Goto\'s loggers hear its drones at night and do not cut toward the sound.',
      'The Beast Riders\' flyers prize the canopy road to it; Shell Province and Iziz\'s Forgemasters race for it.']});}

  function lockup(K){return D.site({
    id:'as-lockup',name:'The Lockup',xan:'the Keeping House',px:[420,660],elev:935,mean:22,tier:2,claim:'none',fifth:false,region:'eternal-state',
    was:'a police station beside an Ancient road: a front office, a panopticon tower over rings of cells, an evidence store under it, a court room never used',
    danger:'the warden system arrests whoever enters, holds them pending a trial that never convenes and releases them after a fixed term',
    entrances:['road'],
    cells:[C('road','yard',[80,0,0],[30,0,40]),C('front','room',[50,0,0],[16,4,12],true,'strips'),C('tower','mast',[10,0,0],[8,24,8]),
      C('ring1','hall',[10,0,-22],[34,4,10],true,'dim'),C('ring2','hall',[10,0,22],[34,4,10],true,'dim'),
      C('evidence','store',[-22,0,0],[14,4,14],true,'dark'),C('court','room',[50,0,-20],[14,5,12],true,'dark'),C('yard','yard',[10,0,0],[28,0,24])],
    links:[L('road','front','door'),L('front','court','door','shut'),L('front','yard','grille','locked'),L('yard','tower','ladder'),
      L('yard','ring1','grille'),L('yard','ring2','grille','locked'),L('ring1','evidence','blast-door','locked')],
    hazards:[
      {id:'lk-arrest',cell:'front',name:'The arrest',hazard:K.arrest({w:16,d:12,term:30*86400,seed:'lk-arrest',
        sign:'a voice reads out a charge in the Ancients\' English; the floor lights in a grid'})},
      {id:'lk-foam',cell:'yard',name:'Restraint foam',hazard:K.foamDrone({r:10,seed:'lk-foam',sign:'nozzles in the tower\'s gallery swing down; a hiss'})},
      {id:'lk-cells',cell:'ring2',name:'The locking ring',hazard:K.blastDoor({w:2,h:2.4,period:3600,warn:10,seed:'lk-cells'})},
      {id:'lk-hunger',cell:'ring1',name:'Hunger',hazard:K.make({kind:'cold',danger:.2,dose:.02,shape:{type:'box',w:34,h:4,d:10},soak:{full:86400*3,from:0,out:86400},
        tell:{sign:'the dispenser in the cell drops a ration tray, empty'}})}],
    guardians:[
      {id:'lk-warden1',key:'an_trooper',role:'keeper',cell:'front',routine:{kind:'post'},tell:'its forearms come up as a shield; it does not spin the drum',
        note:'a warden: it restrains and escorts, it does not kill'},
      {id:'lk-warden2',key:'an_trooper',variant:1,role:'keeper',cell:'yard',routine:{kind:'round',path:['yard','ring1','yard','ring2']},tell:'its forearms come up as a shield'},
      {id:'lk-watcher',key:'an_watcher',role:'keeper',cell:'tower',routine:{kind:'post'}},
      {id:'lk-trusty',key:'an_courier',role:'keeper',cell:'ring1',routine:{kind:'round',path:['ring1','yard','ring2']},note:'the trusty: brings the empty trays'}],
    finds:[
      {id:'lk-evidence',item:'confiscated_ancient_goods',kg:180,rc:'RC-2',cell:'evidence',note:'weapons and goods taken from the Ancients\' own arrested'},
      {id:'lk-register',item:'arrest_register_plates',kg:24,cell:'front',note:'names and charges only: nothing on who the Ancients were or why they fell'},
      {id:'lk-cuffs',item:'ancient_restraint_set',kg:3,count:4,cell:'ring1'},
      {id:'lk-bandit',item:'living_prisoner',kg:70,cell:'ring2',note:'a bandit locked in two weeks ago, still alive, begging through the grille'}],
    knows:{who:['eternal-state-inquisitors','road-wardens'],tier:2},
    lore:['Getting arrested on purpose is the way into the deep cells.',
      'The Eternal State\'s inquisitors want the register to trace their lines.']});}

  function crib(K){return D.site({
    id:'as-crib',name:'The Crib',xan:'the Iron Cradle',px:[1095,1010],elev:2540,mean:11,tier:3,claim:'none',fifth:false,region:'hill-talei',
    was:'a robotics works: an assembly hall with its line, a parts store, a press shop, a test yard',
    danger:'power the bus and the line restarts and finishes the walkers on it; presses, welding cells, conveyors',
    entrances:['yard'],
    cells:[C('yard','yard',[90,0,0],[40,0,50]),C('testyard','yard',[50,0,-40],[40,0,30]),C('dock','room',[56,0,10],[14,6,12],true,'dim'),
      C('line','hall',[16,0,10],[60,9,18],true,'dim'),C('presses','hall',[16,0,-14],[30,7,12],true,'dark'),
      C('parts','store',[-26,0,10],[16,5,12],true,'dark'),C('bus','room',[-26,0,-12],[10,4,8],true,'strips')],
    links:[L('yard','dock','shutter'),L('yard','testyard','gate'),L('dock','line','shutter','cycling'),L('line','presses','door'),
      L('line','parts','door','shut'),L('presses','bus','pressure-door','locked'),L('testyard','presses','blast-door','jammed')],
    hazards:[
      {id:'cr-press',cell:'presses',name:'The press',hazard:K.blastDoor({w:4,h:3,d:4,period:30,warn:2,on:1,seed:'cr-press'})},
      {id:'cr-weld',cell:'line',at:[0,0,10],name:'A welding cell',hazard:K.make({kind:'heat',danger:.6,dose:3,shape:{type:'box',w:6,h:3,d:6},
        cycle:{period:20,warn:1,on:4},radiant:{reach:4,dose:.5,danger:.3},tell:{colour:'#80c0ff',fx:'arc',sound:'buzz',sign:'a blue spark before the arms close'}})},
      {id:'cr-line',cell:'line',name:'The line restarting',hazard:K.lineRestart({w:60,d:18,seed:'cr-line'})},
      {id:'cr-bus',cell:'bus',name:'The bus bar',hazard:K.discharge({w:4,d:3,mass:20,seed:'cr-bus'})}],
    guardians:[
      {id:'cr-crane',key:'an_porter',variant:1,dress:'crane',role:'keeper',cell:'line',routine:{kind:'round',path:['line','parts','line']},tell:'the crane slews'},
      {id:'cr-mender1',key:'an_mender',role:'keeper',cell:'line',routine:{kind:'post'}},
      {id:'cr-mender2',key:'an_mender',role:'keeper',cell:'presses',routine:{kind:'post'}},
      {id:'cr-unfinished1',key:'an_courier',role:'feigner',cell:'line',routine:{kind:'post'},tell:'one lens of the half-built bot is lit',
        note:'a bot on the line: wakes when the line finishes it'},
      {id:'cr-unfinished2',key:'an_porter',role:'feigner',cell:'line',routine:{kind:'post'},tell:'its hull lamps flicker as the line powers'}],
    finds:[
      {id:'cr-servos',item:'ancient_servo_set',kg:80,count:3,cell:'parts'},
      {id:'cr-fab',item:'ancient_fabricator',kg:900,rc:'RC-1',cell:'line',note:'makes keeper-class bots and parts, never a 9 m mech'},
      {id:'cr-actuators',at:[-26,0,4],item:'ancient_actuator',kg:35,count:4,cell:'parts'},
      {id:'cr-plans',item:'assembly_plates',kg:6,cell:'bus'}],
    knows:{who:['iziz-forgemasters','iziz-reliquary','hill-talei'],tier:2},
    lore:['Iziz\'s Forgemasters could keep their walkers running another century with it; the Reliquary wants it sealed.',
      'Hill Talei\'s megaliths stand on the ridge above.']});}

  function larder(K){return D.site({
    id:'as-larder',name:'The Larder',xan:'the Cold Granary',px:[400,1150],elev:6601,mean:-14,tier:3,claim:'none',fifth:false,region:'sw-outer-wall',
    was:'a seed and gene vault in the outer wall: a portal, a 150 m tunnel, an airlock, three vault halls at -20 C',
    danger:'cold, thin air, ice falls at the portal, and doors that open only on their schedule and can shut a party between them',
    entrances:['apron'],
    cells:[C('apron','field',[90,0,0],[30,0,30]),C('portal','adit',[64,0,0],[14,5,8],true,'dark'),C('tunnel','gallery',[34,0,0],[40,4,5],true,'dark'),
      C('airlock','room',[6,0,0],[8,4,6],true,'strips'),C('vault1','hall',[-14,0,-14],[18,5,14],true,'dark'),
      C('vault2','hall',[-14,0,14],[18,5,14],true,'dark'),C('vault3','hall',[-36,0,0],[18,5,14],true,'dim')],
    links:[L('apron','portal','blast-door','jammed'),L('portal','tunnel','door'),L('tunnel','airlock','pressure-door','cycling'),
      L('airlock','vault1','pressure-door','cycling'),L('airlock','vault2','pressure-door','shut'),L('vault1','vault3','pressure-door','locked')],
    hazards:[
      {id:'ld-doors',cell:'airlock',name:'The schedule',hazard:K.blastDoor({w:2,h:2.4,period:1800,warn:15,on:1500,seed:'ld-doors'})},
      {id:'ld-cold',cell:'vault1',name:'The vault cold',hazard:K.make({kind:'cold',danger:.6,dose:.6,shape:{type:'box',w:18,h:5,d:14},
        tell:{colour:'#bfe6ff',fx:'frost',sound:null,sign:'frost a finger deep on every box; fingers stick to the steel'}})},
      {id:'ld-icefall',cell:'apron',at:[72,0,0],name:'Ice falls',hazard:K.make({kind:'crush',danger:.8,shape:{type:'box',w:14,h:6,d:14},
        cycle:{period:5400,warn:6,on:2},tell:{colour:'#e0f0ff',fx:'dust',sound:'crack',sign:'a crack overhead and a sift of ice before the fall'}})}],
    guardians:[
      {id:'ld-gardener1',key:'an_gardener',role:'keeper',cell:'vault1',routine:{kind:'round',path:['vault1','vault3','vault1']},note:'checks boxes and reseals them'},
      {id:'ld-gardener2',key:'an_gardener',role:'keeper',cell:'vault2',routine:{kind:'round',path:['vault2','airlock','vault2']},note:'reseals what you open'}],
    finds:[
      {id:'ld-seeds',item:'ancient_seed_lines',kg:12,count:8,cell:'vault1',note:'crops the world no longer grows (kits/crops entries owed)'},
      {id:'ld-cells',item:'frozen_livestock_cell_lines',kg:20,rc:'RC-4',cell:'vault3'},
      {id:'ld-index',item:'larder_seed_index',kg:5,cell:'airlock',note:'lists crops the world grows today, which says where they came from'},
      {id:'ld-boxes',item:'vault_seed_box',kg:18,count:4,cell:'vault2'}],
    knows:{who:['dalab-priests','tungang-union'],tier:2},
    lore:['Dalab\'s God was a genetic laboratory; its priests hold that this vault is its sister, and seek it.',
      'The index is the proof a player can find.']});}

  function longRail(K){return D.site({
    id:'as-rail',name:'The Long Rail',xan:'the Ladder to Nowhere',px:[1400,300],elev:2575,mean:13,tier:3,claim:'none',fifth:false,region:'ne-outer-wall',
    muzzle:{px:[1380,308],elev:9637,mean:-45,note:'the tm raster clips at the muzzle; -45 C is a guess for 9.6 km'},length:43000,
    was:'a 43 km mass driver up the inner face of the NE outer wall, from a breech station at 2.6 km to a muzzle house at 9.6 km: it threw cargo to the Station',
    danger:'capacitor banks that still hold charge, sleds that run when a sector fires, thin air and cold up the climb',
    entrances:['apron'],
    cells:[C('apron','yard',[110,0,0],[30,0,40]),C('sledyard','yard',[60,0,0],[60,0,30]),C('breech','hall',[14,0,0],[30,10,16],true,'dim'),
      C('caps1','hall',[14,0,-22],[26,6,12],true,'dark'),C('caps2','hall',[14,0,22],[26,6,12],true,'dark'),
      C('control','room',[40,0,24],[12,4,10],true,'strips'),C('rail','cut',[-120,0,0],[200,0,8])],
    links:[L('apron','sledyard','open-air'),L('sledyard','breech','shutter','jammed'),L('breech','caps1','blast-door','shut'),
      L('breech','caps2','blast-door','locked'),L('sledyard','control','door'),L('breech','rail','hatch','shut')],
    hazards:[
      {id:'lr-caps1',cell:'caps1',name:'A charged bank',hazard:K.discharge({w:26,d:12,mass:30,seed:'lr-caps1',danger:.9})},
      {id:'lr-caps2',cell:'caps2',name:'A charged bank',hazard:K.discharge({w:26,d:12,mass:30,seed:'lr-caps2',danger:.9})},
      {id:'lr-sled',cell:'rail',at:[-60,0,0],name:'A sled run',hazard:K.sledRun({len:200,seed:'lr-sled'})},
      {id:'lr-air',cell:'rail',at:[-200,0,0],name:'The thin air up the rail',hazard:K.make({kind:'cold',danger:.5,dose:.3,shape:{type:'box',w:40,h:4,d:8},
        tell:{colour:'#bfe6ff',fx:'frost',sound:'wind',sign:'the rail climbs into air too thin to breathe; the muzzle is in near vacuum'}})}],
    guardians:[
      {id:'lr-crawler1',key:'an_porter',dress:'track-crawler',role:'keeper',cell:'rail',routine:{kind:'round',path:['rail','breech','rail']},
        tell:'a hum along the rail before it comes over the rise'},
      {id:'lr-crawler2',key:'an_porter',dress:'track-crawler',role:'keeper',cell:'sledyard',routine:{kind:'post'},tell:'its lamps come up'},
      {id:'lr-watcher',key:'an_watcher',role:'keeper',cell:'breech',routine:{kind:'round',path:['breech','caps1','caps2','control']}}],
    finds:[
      {id:'lr-coil',item:'superconducting_coil',kg:650,count:2,cell:'breech'},
      {id:'lr-plates',item:'capacitor_plate',kg:90,count:4,cell:'caps1'},
      {id:'lr-sledfind',item:'mass_driver_sled',kg:4800,cell:'sledyard'},
      {id:'lr-manifest',item:'station_manifest_plate',kg:3,rc:'RC-5',cell:'control',note:'the last cargo sent up to the Station'}],
    knows:{who:['roketstad-astronomers','the-gate-garrison'],tier:2},
    lore:['Roketstad\'s Astronomers want the muzzle\'s instruments.',
      'It fed the Station the Begging Bowl talked to; nobody in the world has put the two together. The climb from breech to muzzle is a quest in itself.']});}

  D.SITES.world=function(){var K=root.KHAZ;
    if(!K||!K.sentry||!K.tideGate)throw new Error('KDELVE.SITES.world: load core/hazard 20, 25-core-hazard-ancient.js and 27-core-hazard-world.js first');
    return [ward(K),stacks(K),dryWell(K),candles(K),pens(K),nest(K),lockup(K),crib(K),larder(K),longRail(K)];};
})(typeof globalThis!=='undefined'?globalThis:this);
