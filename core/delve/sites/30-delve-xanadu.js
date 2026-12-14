// ================================================================= CORE — delve sites: the guarded ruins of Greater Xanadu  [G data]
// openworld/xanadu-sphere/PLAN-GUARDED-RUINS.md (the owner, 2026-12-14: the proposal's defaults agreed, "go ahead and build"). Five
// small Ancient ruins round the Sultanate, each with one main danger: the Gun Prow (a minefield and a sentry gun), the Sighing Stack
// (bad air and the fan), the Kennels (the Stalkers' charging depot), the Begging Bowl (a portal open while the Station passes), Nowt
// (the Glaziers' missing number: light-beam traps). Points are scale model 5.1 pixels (2 km a pixel); heights and means were read
// from the model on 2026-12-14. Names are working names (the owner renames freely).
//
//   KDELVE.SITES.xanadu() -> [site, ...]   built at call time from KHAZ (needs core/hazard 20, 22-core-hazard-bore.js and
//                                          25-core-hazard-ancient.js loaded first), each through KDELVE.site
//
// Every opening is a drawn door, hatch, shutter, grille, gate, cage or ladder: no void doorway (the owner, 2026-12-10).
(function(root){
  'use strict';
  var D=root.KDELVE;if(!D)throw new Error('core/delve/sites/30-delve-xanadu.js: load core/delve/20-core-delve.js first');
  var L=function(a,b,kind,state){return {a:a,b:b,opening:{kind:kind,state:state||'open'}};};
  var C=function(id,kind,at,size,inside,light){return {id:id,kind:kind,at:at,size:size,inside:!!inside,light:light};};

  function gunProw(K){return D.site({
    id:'gr-gunprow',name:'The Gun Prow',xan:'Gã-Prāu',px:[890,1572],elev:1515,mean:13,tier:3,claim:'licence',fifth:true,
    was:'an air-defence battery: three gun pits on the prow, a command bunker in the rock, a magazine, a radar mast, a drone hangar',
    danger:'a live minefield across the spur\'s neck and a sentry gun on the bunker roof',
    taboo:{of:['lizardmen'],why:'"the place that eats": the Lizardmen keep away',r:320},
    entrances:['neck'],
    cells:[C('neck','field',[300,0,0],[80,0,60]),C('field','field',[170,0,0],[150,0,90]),C('roof','roof',[40,4,0],[60,0,40]),
      C('pit1','pit',[-40,0,-36],[18,4,18]),C('pit2','pit',[-60,0,0],[18,4,18]),C('pit3','pit',[-40,0,36],[18,4,18]),C('mast','mast',[70,4,24],[6,32,6]),
      C('entry','room',[40,-6,0],[10,4,8],true,'dark'),C('gallery','gallery',[20,-6,0],[30,3.5,4],true,'dark'),
      C('command','room',[0,-6,-12],[16,4,12],true,'strips'),C('magazine','magazine',[0,-8,14],[14,4,10],true,'dark'),
      C('hangar','hangar',[-20,-4,0],[22,6,16],true,'dim')],
    links:[L('neck','field','open-air'),L('field','roof','ramp'),L('roof','pit1','stair'),L('roof','pit2','stair'),L('roof','pit3','stair'),
      L('roof','mast','ladder'),L('roof','entry','blast-door','cycling'),L('entry','gallery','door'),L('gallery','command','door','shut'),
      L('gallery','magazine','blast-door','locked'),L('gallery','hangar','shutter'),L('hangar','pit2','shutter','shut')],
    hazards:[
      {id:'gp-mines',cell:'field',name:'A mine of the Prow',field:{pts:[[100,-45],[245,-45],[245,45],[100,45]],per:.35,cell:8,age:1000,load:'frag',
        sign:'old craters, bleached bones and a cairn of Lizardman skulls at the edge'}},
      {id:'gp-sentry',cell:'roof',at:[40,6,0],name:'The sentry gun',hazard:K.sentry({reach:60,period:12,warn:1.5,on:2,seed:'gp-sentry'})},
      {id:'gp-door',cell:'entry',name:'The roof\'s blast door',hazard:K.blastDoor({w:4,h:3.6,period:90,seed:'gp-door'})},
      {id:'gp-propellant',cell:'magazine',name:'Sweating propellant',hazard:K.make({kind:'trap',danger:1,trigger:{by:'near',reset:null},
        effects:[{effect:'burn',dose:30},{effect:'damage',dose:40}],shape:{type:'box',w:14,h:4,d:10},
        tell:{colour:'#d0a030',fx:'sweat',sound:null,sign:'the propellant sweats an oily dew; a spark here is a blast'}})},
      {id:'gp-edge',cell:'pit2',at:[-75,0,0],name:'The prow\'s edge',hazard:K.make({kind:'fall',shape:{type:'box',w:6,h:4,d:120},
        tell:{sign:'the prow drops 3.5 km to the Rift floor'}})}],
    guardians:[
      {id:'gp-trooper',key:'an_trooper',variant:0,role:'hunter',cell:'roof',routine:{kind:'patrol',path:['roof','pit1','pit2','pit3','roof']},
        tell:'its forearms come up as a shield and the drum spins',wakes:'near'},
      {id:'gp-loader',key:'an_trooper',variant:1,role:'hunter',cell:'hangar',routine:{kind:'patrol',path:['hangar','gallery','entry','roof']},
        tell:'the yellow loader raises its forearms; the drum spins',wakes:'near'},
      {id:'gp-wasp1',key:'an_wasp',role:'hunter',cell:'hangar',routine:{kind:'post'},tell:'a red eye lights and the fans whine up',wakes:'sentry'},
      {id:'gp-wasp2',key:'an_wasp',role:'hunter',cell:'hangar',routine:{kind:'post'},tell:'a red eye lights and the fans whine up',wakes:'sentry'},
      {id:'gp-wasp3',key:'an_wasp',role:'hunter',cell:'hangar',routine:{kind:'post'},tell:'a red eye lights and the fans whine up',wakes:'sentry'},
      {id:'gp-mender',key:'an_mender',role:'keeper',cell:'roof',routine:{kind:'round',path:['roof','mast']},
        note:'keeps the sentry gun working: kill it and the gun is not repaired'}],
    finds:[
      {id:'gp-carbine',item:'relic_futuristic_carbine',kg:6,count:2,cell:'command'},
      {id:'gp-core',item:'ancient_gun_core',kg:180,rc:'RC-2',cell:'magazine'},
      {id:'gp-plot',item:'ancient_rift_plot_plate',kg:35,rc:'RC-5',cell:'command',note:'the plotting table: an Ancient map of the Rift'},
      {id:'gp-barrel',item:'ancient_aa_barrel',kg:6500,count:3,cell:'pit2',note:'tonnes of Ancient steel in a Sultanate short of iron; a cargo job'}],
    knows:{who:['lizardmen','order-of-the-beacon','marches-forts'],tier:3},
    lore:['The Beacon fort\'s sister battery; the Order of the Beacon may hold its record.',
      'Strongwall\'s Master of Mines and the Golden Tears want the steel; the Violet Storm wants it sealed.']});}

  function stack(K){return D.site({
    id:'gr-stack',name:'The Sighing Stack',xan:'Sāi-Siṭāk',px:[958,1523],elev:2631,mean:7,tier:2,claim:'licence',fifth:true,
    was:'the ventilation and pump station of the Ancients\' dead bore from Theodiga to Stair, 70 km from Theodiga; the bore runs about 1.1 km below',
    danger:'bad air pooled in the shaft and the sump, the fan\'s draught, the seal doors, the cage shaft',
    entrances:['saddle'],
    cells:[C('saddle','yard',[30,0,0],[60,0,40]),C('stack','stack',[-10,0,-18],[8,40,8]),
      C('headhouse','room',[0,0,0],[20,6,14],true,'dim'),C('fanhall','hall',[-24,0,0],[22,18,22],true,'dark'),
      C('pumproom','room',[0,-6,16],[14,4,10],true,'dark'),C('shafthead','shaft',[14,-4,-10],[8,8,8],true,'dark'),
      C('platform','platform',[14,-1100,-10],[40,6,10],true,'strips'),C('sump','sump',[14,-1108,-24],[12,6,12],true,'dark')],
    links:[L('saddle','headhouse','door','jammed'),L('saddle','stack','ladder'),L('headhouse','fanhall','door'),L('fanhall','pumproom','grille'),
      L('headhouse','shafthead','pressure-door','cycling'),L('shafthead','platform','cage'),L('platform','sump','ladder')],
    hazards:[
      {id:'ss-draught',cell:'fanhall',name:'The fan\'s draught',hazard:K.fanDraught({r:10,h:16,pull:3.5,period:240,seed:'ss-fan'})},
      {id:'ss-blades',cell:'fanhall',at:[-32,6,0],name:'The fan\'s blades',hazard:K.fanBlades({r:7,period:240,seed:'ss-fan'})},
      {id:'ss-seal',cell:'shafthead',name:'Past the shaft door',hazard:K.seal({door:'gr-stack.shaftdoor',shape:{type:'box',w:8,h:8,d:8}})},
      {id:'ss-badair',cell:'sump',name:'Bad air',hazard:K.make({kind:'gas',shape:{type:'box',w:12,h:2,d:12},
        tell:{sign:'the lamp flame shrinks and turns blue; a dead lizard on the floor'}})},
      {id:'ss-inrush',cell:'sump',name:'The sump fills',hazard:K.inrush({period:7200,shape:{type:'box',w:12,h:6,d:12},seed:'ss-inrush'})},
      {id:'ss-shaft',cell:'shafthead',name:'The shaft',hazard:K.make({kind:'fall',shape:{type:'cyl',r:3,h:8},
        tell:{sign:'1.1 km of shaft under a cage that may not hold'}})}],
    guardians:[
      {id:'ss-mender1',key:'an_mender',role:'keeper',cell:'fanhall',routine:{kind:'round',path:['fanhall','pumproom','fanhall']},wakes:'routine-broken'},
      {id:'ss-mender2',key:'an_mender',variant:1,role:'feigner',cell:'pumproom',routine:{kind:'round',path:['pumproom','fanhall']},
        tell:'the torch arm swings toward you and a red lamp comes on',wakes:'routine-broken'},
      {id:'ss-sweeper',key:'an_sweeper',role:'keeper',cell:'headhouse',routine:{kind:'round',path:['headhouse','fanhall','headhouse']},wakes:'routine-broken'},
      {id:'ss-lamp',key:'an_lamplighter',role:'keeper',cell:'saddle',routine:{kind:'round',path:['saddle','stack','saddle']},wakes:'routine-broken'},
      {id:'ss-watcher',key:'an_watcher',variant:1,role:'feigner',cell:'fanhall',routine:{kind:'round',path:['fanhall','headhouse']},
        tell:'it stops chirping and rises; its hook drops',wakes:'routine-broken'}],
    finds:[
      {id:'ss-drive',item:'ancient_fan_drive',kg:1400,rc:'RC-3',cell:'fanhall',note:'would give Theodiga power'},
      {id:'ss-board',item:'ancient_departure_board',kg:220,cell:'platform',note:'still shows a timetable: the Glaziers\' train that never comes'},
      {id:'ss-tools',item:'ancient_tool_roll',kg:12,count:4,cell:'pumproom'},
      {id:'ss-devisers',item:'devisers_rope_and_lamp',kg:9,cell:'platform',note:'the Rare Devisers\' team went down; the cage came back empty'}],
    knows:{who:['twins-guides','rare-devisers','glaziers'],tier:2},
    lore:['The stack sighs when the weather turns (caves breathe with the barometer); caravans on the Twins hear it.']});}

  function kennels(K){return D.site({
    id:'gr-kennels',name:'The Kennels',xan:'Qeneḷs',px:[1110,1475],elev:3453,mean:3,tier:2,claim:'none',fifth:false,
    was:'a highway service depot for road machines: six charging cradles under a cantilever roof, a power mast, a workshop, a parts store',
    danger:'the Stalkers that come home to recharge; listening spikes in the approach',
    entrances:['approach'],
    cells:[C('approach','field',[120,0,0],[120,0,80]),C('apron','yard',[30,0,0],[60,0,50]),C('cradles','cradle',[-10,0,-20],[40,7,12]),
      C('mast','mast',[20,0,30],[4,36,4]),C('midden','yard',[-40,0,20],[24,0,20]),
      C('workshop','room',[-10,0,10],[18,6,12],true,'dim'),C('store','store',[-28,0,10],[12,5,12],true,'dark'),
      C('control','room',[-10,0,26],[10,4,8],true,'dark')],
    links:[L('approach','apron','open-air'),L('apron','cradles','open-air'),L('apron','mast','ladder'),L('apron','midden','open-air'),
      L('apron','workshop','shutter'),L('workshop','store','grille','locked'),L('workshop','control','door','shut')],
    hazards:[
      {id:'kn-spike1',cell:'approach',at:[150,0,-20],name:'A listening spike',hazard:K.listenSpike({calls:['kn-harpooner','kn-blade'],seed:'kn-spike1'})},
      {id:'kn-spike2',cell:'approach',at:[110,0,25],name:'A listening spike',hazard:K.listenSpike({calls:['kn-harpooner','kn-blade'],seed:'kn-spike2'})},
      {id:'kn-spike3',cell:'approach',at:[80,0,-10],name:'A listening spike',hazard:K.listenSpike({calls:['kn-harpooner','kn-blade'],seed:'kn-spike3'})},
      {id:'kn-sand',cell:'approach',name:'Sand that moves',hazard:K.PREDATOR.stalkerSand(null,14,{fauna:['st_blade']})},
      {id:'kn-cradle1',cell:'cradles',at:[-20,0,-20],name:'A charging cradle',hazard:K.discharge({})},
      {id:'kn-cradle2',cell:'cradles',at:[0,0,-20],name:'A charging cradle',hazard:K.discharge({})}],
    guardians:[
      {id:'kn-harpooner',key:'st_harpooner',role:'hunter',cell:'cradles',routine:{kind:'round',path:['cradles','apron','approach','apron','cradles']},
        tell:'a hiss of air as a harpoon is charged',wakes:'near'},
      {id:'kn-blade',key:'st_blade',role:'hunter',cell:'cradles',routine:{kind:'round',path:['cradles','apron','midden','cradles']},
        tell:'the hooked arms unfold over its shoulders',wakes:'near'},
      {id:'kn-buried',key:'st_blade',role:'hunter',cell:'approach',at:[95,-.6,5],routine:{kind:'buried'},
        tell:'the sand moves where there is no wind',wakes:'near'},
      {id:'kn-watch1',key:'an_watcher',role:'keeper',cell:'mast',routine:{kind:'post'},wakes:'near',note:'its chirp calls the pair'},
      {id:'kn-watch2',key:'an_watcher',role:'keeper',cell:'mast',routine:{kind:'post'},wakes:'near',note:'its chirp calls the pair'}],
    finds:[
      {id:'kn-bales',item:'caravan_bale_mixed',kg:60,count:6,cell:'midden',note:'the gear of missing caravans'},
      {id:'kn-jars',item:'water_jar',kg:25,count:4,cell:'midden'},
      {id:'kn-tally',item:'guide_split_tally',kg:.2,cell:'midden',note:'a guide\'s split tally: the second half was never paid'},
      {id:'kn-harpoon',item:'msh_ancient_pneumatic_harpoon_rifle',kg:28,cell:'store'},
      {id:'kn-cell',item:'stalker_power_cell',kg:18,cell:'control'},
      {id:'kn-notebook',item:'yuni_ranger_notebook',kg:.4,cell:'midden',note:'a dead Yuni Ranger\'s notes: the cable runs east'}],
    knows:{who:['yuni-stalker-watch','caravan-masters'],tier:2},
    lore:['The cradles\' cable runs east into the peaks in a buried trench: the second tier of knowledge; what lies at its end stays unsaid.',
      'A new pair comes within a season of one being killed.']});}

  function bowl(K){return D.site({
    id:'gr-bowl',name:'The Begging Bowl',xan:'Bhol',px:[1170,1600],elev:3791,mean:1,tier:3,claim:'historians',fifth:false,
    was:'a ground station that talked to the Station: a 60 m dish held up to the sky, a control block in the slope, a cable gallery',
    danger:'a tear at the dish\'s focus that opens while the Station passes overhead',
    entrances:['road'],
    cells:[C('road','yard',[0,0,90],[20,0,40]),C('cordon','yard',[0,0,55],[30,0,20]),C('rim','roof',[0,2,25],[70,0,10]),
      C('bowl','bowl',[0,8,0],[60,18,60]),C('focus','focus',[0,34,0],[6,6,6]),
      C('control','room',[0,-2,42],[18,4,12],true,'dark'),C('gallery','gallery',[18,-4,42],[24,3,3],true,'strips'),
      C('relay','room',[34,-4,42],[10,4,8],true,'dark')],
    links:[L('road','cordon','gate'),L('cordon','rim','gate','locked'),L('rim','bowl','ladder'),L('bowl','focus','ladder'),
      L('rim','control','pressure-door','shut'),L('control','gallery','door'),L('gallery','relay','hatch')],
    hazards:[
      {id:'bb-taint',cell:'focus',name:'Space folded round the focus',hazard:K.make({kind:'time',danger:.5,shape:{type:'sphere',r:12},
        time:{scale:.5},tell:{sign:'frost that grows upward; your breath hangs in the air'}})},
      {id:'bb-rim',cell:'rim',at:[0,2,-5],name:'The dish\'s rim',hazard:K.make({kind:'fall',shape:{type:'box',w:70,h:4,d:4},
        tell:{sign:'a 20 m slide down the dish face'}})}],
    guardians:[
      {id:'bb-presence',key:'xp:presence',role:'phenomenon',cell:'focus',routine:{kind:'post'},note:'turns to face you; does nothing until a pass'},
      {id:'bb-void',key:'xp:void',role:'phenomenon',cell:'bowl',routine:{kind:'drift',path:['bowl','rim']}},
      {id:'bb-haloed',key:'xp_haloed',role:'hunter',cell:'focus',routine:{kind:'post'},
        tell:'the halo\'s eyes open and the ring spins up',wakes:'pass',note:'comes through on a pass; kill it or drive it back before the tear shuts'}],
    portals:[{id:'bb-tear',key:'tear',cell:'focus',at:[0,34,0],size:[2,5],state:'shut',opens:'station-pass'}],
    finds:[
      {id:'bb-ephemeris',item:'ancient_station_ephemeris',kg:3,rc:'RC-5',cell:'control',note:'the Station\'s pass table'},
      {id:'bb-horn',item:'ancient_feed_horn',kg:140,rc:'RC-5',cell:'focus'},
      {id:'bb-anchor',item:'ancient_tear_anchor',kg:22,rc:'RC-6',cell:'relay',claim:'historians',note:'the Historians want it sealed in Longsong'}],
    knows:{who:['historians','the-singers'],tier:3},
    lore:['The Historians keep a cordon: saffron seals, a register number, two monks and a pass table in a watch hut. No entry on pass nights.',
      'A heretic band of the Decree (the Singers) holds that the Song sung into the dish during a pass will mend the Wheel.',
      'The cable gallery is longer inside than out.']});}

  function nowt(K){return D.site({
    id:'gr-nowt',name:'Nowt',xan:'Nāuṭ',px:[1034,1650],elev:2715,mean:7,tier:2,claim:'licence',fifth:true,
    was:'an Ancient optics works that grew and cut photonic opal: a clean room, grow tanks under a glass floor, cutting bays',
    danger:'light-beam tripwires that drop shutters, crush doors, a glass floor, opal dust',
    entrances:['ledge'],
    cells:[C('ledge','yard',[30,0,0],[30,0,8]),C('mouth','adit',[10,0,0],[6,4,8]),
      C('airlock','room',[-4,0,0],[6,4,6],true,'dark'),C('beamhall','gallery',[-20,0,0],[24,4,4],true,'glow'),
      C('cleanroom','hall',[-40,0,0],[18,6,18],true,'strips'),C('growhall','tank',[-40,0,24],[22,8,18],true,'glow'),
      C('bays','bay',[-64,0,24],[18,5,12],true,'dim'),C('register','room',[-64,0,6],[8,4,6],true,'dark')],
    links:[L('ledge','mouth','open-air'),L('mouth','airlock','pressure-door','jammed'),L('airlock','beamhall','door'),
      L('beamhall','cleanroom','shutter','cycling'),L('cleanroom','growhall','door'),L('growhall','bays','shutter','cycling'),
      L('bays','register','door','locked')],
    hazards:[
      {id:'nw-beam1',cell:'beamhall',at:[-20,0,0],name:'A beam',hazard:K.beamWire({id:'gr-nowt.beam1',gate:'gr-nowt.shutter1',len:4,seed:'nw-beam1'})},
      {id:'nw-beam2',cell:'growhall',at:[-52,0,24],name:'A beam',hazard:K.beamWire({id:'gr-nowt.beam2',gate:'gr-nowt.shutter2',len:4,seed:'nw-beam2'})},
      {id:'nw-crush',cell:'cleanroom',at:[-31,0,0],name:'The clean room\'s door',hazard:K.blastDoor({w:3,h:3,period:60,seed:'nw-crush'})},
      {id:'nw-glass',cell:'growhall',name:'The glass floor',hazard:K.make({kind:'fall',danger:.8,shape:{type:'box',w:16,h:1,d:12},
        tell:{sign:'the glass is starred with cracks; the tanks glow 6 m below'}})},
      {id:'nw-dust',cell:'bays',name:'Opal dust',hazard:K.dust({shape:{type:'box',w:18,h:5,d:12}})},
      {id:'nw-lamp',cell:'growhall',at:[-40,4,30],name:'A curing lamp',hazard:K.cureLamp({})}],
    guardians:[
      {id:'nw-lamp1',key:'an_lamplighter',role:'keeper',cell:'beamhall',routine:{kind:'round',path:['beamhall','cleanroom','beamhall']},
        wakes:'routine-broken',note:'relights the beams you break'},
      {id:'nw-lamp2',key:'an_lamplighter',variant:1,role:'feigner',cell:'growhall',routine:{kind:'round',path:['growhall','bays','growhall']},
        tell:'a third eye opens red',wakes:'routine-broken'},
      {id:'nw-polisher',key:'an_gardener',role:'keeper',cell:'growhall',routine:{kind:'round',path:['growhall']},wakes:'routine-broken',
        note:'a gardener chassis working as a polisher'}],
    finds:[
      {id:'nw-opal',item:'photonic_opal_boule',kg:2.5,count:12,cell:'growhall',note:'flawless: the Geomancers and the Yusar pay astronomical sums'},
      {id:'nw-lens',item:'ancient_opal_lens',kg:4,rc:'RC-5',cell:'bays'},
      {id:'nw-register',item:'nowt_works_register',kg:1.2,cell:'register',note:'the Glaziers\' numbering was copied from this place'}],
    knows:{who:['glaziers'],tier:2},
    lore:['The Glaziers number every adit like a station on the Line and skip this one: "the stop where the train never stops".',
      'The one place in the valley where the Ancients\' cyan strips still glow.']});}

  D.SITES.xanadu=function(){var K=root.KHAZ;
    if(!K||!K.sentry||!K.seal)throw new Error('KDELVE.SITES.xanadu: load core/hazard 20, 22-core-hazard-bore.js and 25-core-hazard-ancient.js first');
    return [gunProw(K),stack(K),kennels(K),bowl(K),nowt(K)];};
})(typeof globalThis!=='undefined'?globalThis:this);
