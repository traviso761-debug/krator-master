// ================================================================= CORE — delve sites: two extraplanar sites of Greater Xanadu  [G data]
// openworld/xanadu-sphere/PLAN-EXTRAPLANAR-SITES.md (the owner, 2026-12-14: "work on extra 2 extraplanar sites"; the proposal's
// twelve defaults agreed). Each has its own opener (21-core-delve-xp.js): the Long Minute, a tear in an Ancient clock house held
// almost still by the History Monks' time-wheel, the Dawdler ('wheel'); the Tethered Storm, a solid in a lightning mast's crown
// whose weather stands on the summit, a tear opening on each strike ('strike'). Points are scale model 5.1 pixels (2 km a pixel);
// heights and means read from the model on 2026-12-14. Names are working names; the Xanadui forms follow
// tools/names/tongues/xanadui.py's rules by hand.
//
//   KDELVE.SITES.xanaduXP() -> [site, ...]   built at call time from KHAZ (needs core/hazard 20, 25-core-hazard-ancient.js and
//                                            26-core-hazard-xp.js loaded first, and 21-core-delve-xp.js for the openers)
//
// Every opening is a drawn door, hatch, shutter, grille, gate or ladder: no void doorway (the owner, 2026-12-10). The tears are lit
// at their lips.
(function(root){
  'use strict';
  var D=root.KDELVE;if(!D)throw new Error('core/delve/sites/31-delve-xanadu-xp.js: load core/delve/20-core-delve.js first');
  var L=function(a,b,kind,state){return {a:a,b:b,opening:{kind:kind,state:state||'open'}};};
  var C=function(id,kind,at,size,inside,light){return {id:id,kind:kind,at:at,size:size,inside:!!inside,light:light};};
  var WHEEL='gr-longminute.dawdler';

  // The way in is +x (the record's frame), as at the guarded ruins. The drum's hall is the origin.
  function longMinute(K){return D.site({
    id:'gr-longminute',name:'The Long Minute',xan:'Lõ-Miniṭ',px:[1252,1626],elev:2903,mean:7,tier:3,claim:'historians',fifth:false,
    was:'the timing station for the Ancients\' signals on the road down the Longsong gorge: a white drum, a short mast, a clock room in the rock',
    danger:'a tear held almost still for 210 years by the Order\'s time-wheel, the Dawdler; time slows toward it and runs fast in the room below',
    entrances:['gate'],
    cells:[C('gate','yard',[70,0,0],[20,0,16]),C('edge','field',[66,0,34],[30,0,10]),
      Object.assign(C('lodge','room',[48,0,-16],[12,4,8],true,'day'),{kept:'historians'}),Object.assign(C('leat','room',[48,0,14],[8,4,8],true,'day'),{kept:'historians'}),
      Object.assign(C('porch','room',[22,0,0],[6,4,6],true,'strips'),{kept:'historians'}),Object.assign(C('hall','hall',[0,0,0],[26,9,26],true,'glow'),{kept:'historians'}),
      C('clockroom','room',[-32,-6,0],[10,4,10],true,'dark'),
      C('roof','roof',[0,9,0],[26,0,26]),C('mast','mast',[14,0,-21],[3,24,3])],
    links:[L('gate','edge','open-air'),L('gate','lodge','door'),L('gate','leat','door','shut'),L('gate','porch','pressure-door'),
      L('porch','hall','door'),L('hall','clockroom','door','shut'),L('hall','roof','ladder'),L('roof','mast','ladder')],
    hazards:[
      {id:'lm-held',cell:'hall',at:[-5,0,0],name:'The held time round the tear',hazard:K.heldTime({wheel:WHEEL,r:40,scale:1e-5})},
      {id:'lm-fast',cell:'clockroom',name:'The fast room',hazard:K.fastTime({wheel:WHEEL,scale:60,shape:{type:'box',w:10,h:4,d:10}})},
      {id:'lm-wheel',cell:'hall',at:[-5,0,0],name:'The Dawdler\'s drums',hazard:K.make({kind:'crush',danger:.6,shape:{type:'cyl',r:4.6,h:4},falloff:'none',
        tell:{colour:'#c89030',fx:'glyphs',sound:'drone',sign:'a ring of bronze glyph drums turning round the tear, painted with the Order\'s seals'}})},
      {id:'lm-edge',cell:'edge',at:[66,0,39],name:'The bench edge',hazard:K.make({kind:'fall',shape:{type:'box',w:30,h:4,d:2},
        tell:{sign:'prayer flags strung along the lip: 690 m down to the Longsong stream'}})}],
    guardians:[
      {id:'lm-crawler',key:'xp_crawler',role:'hunter',cell:'hall',at:[-2,0,0],routine:{kind:'held',wheel:WHEEL},
        tell:'its ring creeps a hair round its back in the slack season',wakes:'wheel',note:'half out of the tear, mid-rake; moves when the wheel stops'},
      {id:'lm-haloed',key:'xp_haloed',role:'hunter',cell:'hall',at:[-7,0,3],routine:{kind:'held',wheel:WHEEL},
        tell:'the halo\'s eyes: one blink a season',wakes:'wheel',note:'in the tear\'s mouth behind the Crawler'},
      {id:'lm-lamplighter',key:'an_lamplighter',role:'keeper',cell:'clockroom',routine:{kind:'post'},note:'still trims the clock; the monks leave it alone'}],
    portals:[{id:'lm-tear',key:'tear',cell:'hall',at:[-5,-1.5,0],size:[3,5],state:'shut',opens:'wheel'}],
    finds:[
      {id:'lm-lens',item:'ancient_clock_lens',kg:40,rc:'RC-6',cell:'clockroom',claim:'historians',
        note:'the tear\'s anchor: carried out, the tear closes, but frees both things first'},
      {id:'lm-caesium',item:'ancient_caesium_tube',kg:18,count:2,rc:'RC-4',cell:'clockroom'},
      {id:'lm-ledger',item:'longsong_slack_ledger',kg:4,cell:'lodge',note:'210 years of the Crawler\'s steps, measured each slack season'},
      {id:'lm-drums',item:'bronze_glyph_drum',kg:30,count:4,cell:'hall',claim:'historians',note:'the monks will not let them go'}],
    knows:{who:['historians'],tier:3},
    lore:['Three monks of Longsong keep the gate and wind the wheel by hand in the dry months. A letter from Longsong, or a shift at the winding, gets a visitor in.',
      'Longsong\'s blank seal, LS-008 (UNWRITTEN), is kept for what is in the tear, if the Order ever finds a way to move it.',
      'A visitor who walks to the wheel and back owes the world up to a day (core/anomaly, KANOM.owed).']});}

  // The way in is +x: up the fulgurite saddle from the east. The mast's foot is the origin.
  function tetheredStorm(K){var S=K.strike({seed:'gr-tether.strike',r:8,h:60});return D.site({
    id:'gr-tether',name:'The Tethered Storm',xan:'Ṭedharḍ Satorm',also:['the Nail (Nel)'],px:[1039,1496],elev:5880,mean:-9,tier:3,claim:'licence',fifth:true,
    was:'a weather works: a 120 m lightning mast that drew strikes off the highway, racks of seeding rockets, a capacitor vault',
    danger:'a solid in the mast\'s crown whose weather stands on the summit: a strike every 40 to 90 s, a tear opening on each',
    entrances:['saddle'],
    cells:[C('saddle','field',[90,0,0],[50,0,40]),
      C('hall','hall',[40,0,-22],[30,7,14],true,'dim'),C('vault','bunker',[40,0,10],[16,5,12],true,'glow'),
      C('shed','store',[62,0,10],[10,4,8],true,'strips'),
      C('foot','mast',[0,0,0],[12,60,12]),C('gallery','gallery',[0,60,0],[12,4,12]),C('crown','platform',[0,120,0],[14,2,14])],
    links:[L('saddle','hall','shutter'),L('saddle','shed','door'),L('saddle','foot','gate'),L('hall','vault','blast-door','shut'),
      L('shed','vault','door','locked'),L('foot','gallery','ladder'),L('gallery','crown','ladder')],
    hazards:[
      {id:'ts-strike',cell:'crown',at:[0,120,0],name:'The strike',hazard:S},
      {id:'ts-vault',cell:'vault',name:'The capacitor banks',hazard:K.discharge({w:12,d:8,mass:40,reset:30})},
      {id:'ts-cold',cell:'saddle',name:'Night cold on the summit',hazard:K.make({kind:'cold',danger:.4,shape:{type:'box',w:60,h:6,d:50},
        tell:{sign:'rime on every rail; -9 C on the year, far colder at night, the air half as thick as at sea level'}})},
      {id:'ts-gallery',cell:'gallery',name:'The gallery\'s open side',hazard:K.make({kind:'fall',shape:{type:'box',w:12,h:4,d:12},
        tell:{sign:'a lattice stair open to the hail, 60 m up'}})}],
    guardians:[
      {id:'ts-solid',key:'xp:solid',role:'phenomenon',cell:'crown',routine:{kind:'post'},note:'turns slowly 30 m over the crown; never moves'},
      {id:'ts-crawler1',key:'xp_crawler',role:'hunter',cell:'saddle',routine:{kind:'round',path:['saddle','foot']},
        tell:'the ring floating over its back brightens and turns',wakes:'sight',note:'came down a strike; how many are here is counted by strikes'},
      {id:'ts-crawler2',key:'xp_crawler',role:'hunter',cell:'gallery',routine:{kind:'post'},tell:'the ring floating over its back brightens and turns',wakes:'sight'},
      {id:'ts-mender1',key:'an_mender',role:'keeper',cell:'foot',routine:{kind:'round',path:['foot','gallery','crown']},note:'climbs after each strike to mend the lattice'},
      {id:'ts-mender2',key:'an_mender',role:'keeper',cell:'shed',routine:{kind:'post'}},
      {id:'ts-tripod',key:'an_tripod',role:'feigner',cell:'hall',routine:{kind:'post'},
        tell:'its sampling cups stop turning when someone comes near the vault',note:'a weather sampler on three legs: docile until the vault is opened'}],
    portals:[{id:'ts-tear',key:'tear',cell:'crown',at:[0,118.5,0],size:[2,6],state:'shut',opens:'strike'}],
    finds:[
      {id:'ts-rockets',item:'ancient_seeding_rocket',kg:9,count:24,rc:'RC-3',cell:'hall',note:'silver iodide: flares, signals, a little explosive'},
      {id:'ts-coil',item:'ancient_crown_coil',kg:60,rc:'RC-5',cell:'crown',note:'a superconductor, non-ferrous: the Seers of the Needle pay well'},
      {id:'ts-fulgurite',item:'fulgurite',kg:.6,count:10,cell:'saddle',note:'sand glassed by the strikes: collectors\' glass'},
      {id:'ts-cells',item:'ancient_capacitor_cell',kg:35,count:3,rc:'RC-4',cell:'vault',note:'still charged: dangerous to carry'}],
    knows:{who:['historians','seers','catch-caravaners'],tier:2},
    lore:['From 200 km it is a cloud that does not move. The Catch\'s caravaners call it the Nail and read its lean as a dust warning.',
      'The White Gills monks count the strikes they can see from the crossing and send the tally to Longsong.',
      'The Seers of the Needle know what the solid is, and say less than they know.']});}

  D.SITES.xanaduXP=function(){var K=root.KHAZ;
    if(!K||!K.heldTime||!K.strike||!K.discharge)throw new Error('KDELVE.SITES.xanaduXP: load core/hazard 20, 25-core-hazard-ancient.js and 26-core-hazard-xp.js first');
    if(D.OPENERS.indexOf('wheel')<0)throw new Error('KDELVE.SITES.xanaduXP: load core/delve/21-core-delve-xp.js first');
    return [tetheredStorm(K),longMinute(K)];};
})(typeof globalThis!=='undefined'?globalThis:this);
