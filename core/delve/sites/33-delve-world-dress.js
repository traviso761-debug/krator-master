// ================================================================= CORE — delve sites: what the ten world ruins' rooms hold  [G data]
// openworld/PLAN-ANCIENT-SITES-10.md step A4 (the owner, 2026-12-21: "do quality pass"). KDELVE.DRESS rows for the ten sites of
// sites/32-delve-world.js, laid by KDELVE.dress (core/delve/22-core-delve-dress.js) clear of every opening's lane, the guardians'
// stands and the finds' rows, and audited by KDELVE.dressAudit. Only the ruins' own pieces (anr_*, the Ancients' fittings; dv_*,
// what delvers left), so the Godot station draws each from the ruins' prop kit (godot/data/props/ruins, KratorRuinProps).
// Rooms the station dresses with its own set pieces (the Ward's beds and theatre, the Crib's line and presses, the Lockup's
// cells, the Rail's coils and capacitor halls, the Larder's first two vaults) take no rows here.
//
//   load after 22-core-delve-dress.js: it adds KDELVE.DRESS['as-*'] and KDELVE.SETPIECES['as-*']
(function(root){
  'use strict';
  var D=root.KDELVE;if(!D||!D.DRESS)throw new Error('core/delve/sites/33-delve-world-dress.js: load core/delve/22-core-delve-dress.js first');
  var PI=Math.PI;
  function E(key,place,o){var e={key:key,place:place};for(var k in (o||{}))e[k]=o[k];return e;}
  function W(key,o){return E(key,'wall',o);}
  function Fl(key,o){return E(key,'floor',o);}
  function At(key,x,z,ry,o){o=o||{};o.at=[x,z];o.ry=ry||0;return E(key,'at',o);}
  // a delvers' camp by an entrance: a brazier, two bedrolls, a pack (the setpiece 'camp' of each site)
  function camp(set,x,z){return [At('dv_brazier',x,z,0,{set:set}),At('dv_bedroll',x+2.2,z+.4,PI/2,{set:set}),
    At('dv_bedroll',x-2.2,z-.3,-PI/2,{set:set}),At('dv_pack',x+.4,z+2.2,.4,{set:set})];}

  var R={
    'as-ward':{
      lobby:[W('anr_console_bank',{v:0}),W('anr_hazard_placard',{v:1}),Fl('anr_operator_seat',{v:0}),Fl('anr_operator_seat',{v:1}),Fl('dv_remains',{set:'wd-patient'}),Fl('anr_ceiling_fall')],
      pharmacy:[W('anr_parts_bin',{v:0}),W('anr_parts_bin',{v:1}),W('anr_tool_bench')],
      isolation:[W('anr_gowning_bench',{v:0}),W('anr_gowning_bench',{v:1}),W('anr_grow_tank',{v:0}),W('anr_grow_tank',{v:1}),Fl('anr_operator_seat'),Fl('anr_ceiling_fall')],
      terrace:camp('wd-camp',72,-16).concat([At('anr_warning_post',52,-10,-PI/2,{v:1})]),
      wing:[Fl('dv_beast_bones'),Fl('dv_remains')]},
    'as-stacks':{
      adit:[W('anr_fan_panel'),W('anr_hazard_placard',{v:2})],
      gallery:[W('anr_cable_tray'),W('anr_cable_tray'),W('anr_cable_tray'),W('anr_cable_drum')],
      hall1:[W('anr_clock_rack',{v:0}),W('anr_clock_rack',{v:1}),W('anr_clock_rack',{v:0}),W('anr_console_bank',{v:1}),Fl('anr_operator_seat')],
      hall2:[W('anr_clock_rack',{v:1}),W('anr_clock_rack',{v:0}),W('anr_clock_rack',{v:1}),W('anr_cable_tray'),Fl('anr_cable_drum'),Fl('anr_ceiling_fall')],
      hall3:[W('anr_clock_rack',{v:0}),W('anr_clock_rack',{v:0}),W('anr_console_bank',{v:2}),Fl('dv_remains',{set:'sk-diarist'}),Fl('dv_pack',{set:'sk-diarist'})],
      hall4:[W('anr_clock_rack',{v:1}),W('anr_clock_rack',{v:1}),W('anr_clock_rack',{v:0}),W('anr_clock_rack',{v:1}),W('anr_fan_panel'),Fl('anr_cable_drum'),Fl('dv_remains')],
      firn:[At('dv_watch_shelter',84,10,PI,{set:'sk-camp'})].concat(camp('sk-camp',90,-8))},
    'as-drywell':{
      headhouse:[W('anr_hazard_placard',{v:0}),Fl('anr_hand_winch')],
      capsule:[W('anr_console_bank',{v:0}),W('anr_console_bank',{v:1}),W('anr_tracking_desk',{v:0}),Fl('anr_operator_seat',{v:0}),Fl('anr_operator_seat',{v:1})],
      equipment:[W('anr_pump_set'),W('anr_valve_manifold'),Fl('anr_cable_drum'),Fl('anr_ceiling_fall')],
      tubegallery:[W('anr_cable_tray')],
      pad:[At('anr_warning_post',30,-14,PI,{v:0}),At('anr_warning_post',30,14,0,{v:3}),At('dv_wreck_cart',52,-8,.3)],
      plain:camp('dw-camp',124,10)},
    'as-candles':{
      pumphouse:[W('anr_pump_set'),W('anr_pump_set'),W('anr_valve_manifold'),Fl('anr_cable_drum')],
      control:[W('anr_console_bank',{v:2}),W('anr_tracking_desk',{v:1}),Fl('anr_operator_seat')],
      valves:[W('anr_valve_manifold'),W('anr_valve_manifold'),W('anr_pump_set'),W('anr_hazard_placard',{v:0})],
      store:[W('anr_parts_bin',{v:0}),W('anr_parts_bin',{v:1}),W('anr_tool_bench'),Fl('anr_hand_winch'),Fl('anr_ceiling_fall')],
      road:[At('anr_warning_post',120,-8,-PI/2,{v:2}),At('dv_wreck_cart',136,8,1.2)].concat(camp('cn-camp',134,-8))},
    'as-pens':{
      stairhead:[W('anr_hazard_placard',{v:3})],
      gallery:[W('anr_cable_tray'),W('anr_cable_tray'),W('anr_hand_winch')],
      control:[W('anr_console_bank',{v:0}),W('anr_console_bank',{v:1}),Fl('anr_plot_table',{v:0}),Fl('anr_operator_seat'),Fl('dv_remains')],
      torpedoes:[W('anr_shell_rack',{v:0}),W('anr_shell_rack',{v:1}),W('anr_ammo_hoist')],
      clifftop:[At('dv_watch_shelter',100,10,PI)].concat(camp('pn-camp',98,-6))},
    'as-nest':{
      bow:[W('anr_wasp_cradle',{v:0}),W('anr_wasp_cradle',{v:1}),W('anr_wasp_cradle',{v:0}),W('anr_wasp_cradle',{v:1}),W('anr_wasp_cradle',{v:0}),W('anr_wasp_cradle',{v:1}),W('anr_mender_dock',{v:0}),W('anr_cable_tray'),Fl('anr_cable_drum'),Fl('anr_parts_bin',{v:0}),Fl('anr_ceiling_fall')],
      deck:[W('anr_wasp_cradle',{v:0}),W('anr_wasp_cradle',{v:1}),W('anr_wasp_cradle',{v:0}),W('anr_mender_dock',{v:1}),Fl('anr_parts_bin',{v:0}),Fl('anr_parts_bin',{v:1}),Fl('anr_cable_drum'),W('anr_wasp_cradle',{v:1}),W('anr_wasp_cradle',{v:0}),Fl('anr_ceiling_fall'),Fl('dv_remains')],
      racks:[W('anr_wasp_cradle',{v:1}),W('anr_wasp_cradle',{v:0}),W('anr_wasp_cradle',{v:1}),W('anr_wasp_cradle',{v:0}),W('anr_wasp_cradle',{v:1}),Fl('anr_parts_bin',{v:1}),Fl('dv_remains')],
      bridge:[W('anr_console_bank',{v:1}),W('anr_tracking_desk',{v:0}),Fl('anr_operator_seat',{v:1})],
      floor:camp('ns-camp',94,-6).concat([At('dv_beast_bones',80,12,.8)])},
    'as-lockup':{
      front:[W('anr_console_bank',{v:0}),W('anr_tracking_desk',{v:1}),W('anr_hazard_placard',{v:4}),Fl('anr_operator_seat'),Fl('anr_ceiling_fall')],
      court:[W('dv_lectern'),Fl('anr_operator_seat',{v:0}),Fl('anr_operator_seat',{v:1}),Fl('anr_plot_table',{v:1})],
      evidence:[W('anr_parts_bin',{v:0}),W('anr_parts_bin',{v:1}),W('anr_parts_bin',{v:0}),W('anr_clock_rack',{v:1})],
      yard:[Fl('dv_remains',{set:'lk-inmate'}),Fl('dv_bedroll',{set:'lk-inmate'})],
      road:[At('anr_warning_post',70,-14,-PI/2,{v:1}),At('anr_warning_post',70,14,-PI/2,{v:1})]},
    'as-crib':{
      dock:[W('anr_hand_winch'),W('anr_parts_bin',{v:1}),Fl('anr_cable_drum')],
      parts:[W('anr_parts_bin',{v:0}),W('anr_parts_bin',{v:1}),W('anr_parts_bin',{v:0}),W('anr_tool_bench'),W('anr_cutting_bench',{v:0})],
      bus:[W('anr_capacitor_bank',{v:0}),Fl('anr_cable_drum')],
      testyard:[At('anr_warning_post',62,-30,0,{v:2}),At('anr_warning_post',62,-50,PI,{v:2}),Fl('dv_remains')],
      yard:[At('dv_wreck_cart',96,16,.5)].concat(camp('cr-camp',98,-12))},
    'as-larder':{
      portal:[W('anr_fan_panel'),W('anr_hazard_placard',{v:5})],
      tunnel:[W('anr_cable_tray'),W('anr_cable_tray')],
      airlock:[W('anr_gowning_bench',{v:1})],
      vault3:[W('anr_grow_tank',{v:0}),W('anr_grow_tank',{v:1}),W('anr_grow_tank',{v:0}),W('anr_grow_tank',{v:1}),W('anr_console_bank',{v:2}),Fl('anr_parts_bin',{v:0}),Fl('anr_ceiling_fall')],
      apron:[At('dv_watch_shelter',96,8,PI/2)].concat(camp('ld-camp',94,-6))},
    'as-rail':{
      control:[W('anr_console_bank',{v:0}),W('anr_console_bank',{v:1}),W('anr_tracking_desk',{v:0}),Fl('anr_operator_seat')],
      sledyard:[At('anr_hand_winch',70,10,PI),At('anr_cable_drum',76,-10,0)],
      apron:[At('dv_watch_shelter',114,14,PI),At('anr_warning_post',100,-16,-PI/2,{v:0})].concat(camp('lr-camp',116,-8))}
  };
  var SP={
    'as-ward':[{id:'wd-camp',name:'the delvers\' camp on the terrace',cell:'terrace',about:'they slept outside: the lobby chimes'},
      {id:'wd-patient',name:'the last patient',cell:'lobby',about:'the one who was admitted and never sedated enough'}],
    'as-stacks':[{id:'sk-camp',name:'the camp on the firn',cell:'firn',about:'a shelter against the wind off the wall'},
      {id:'sk-diarist',name:'the diarist',cell:'hall3',about:'the one who wrote the diary, where the gas found them'}],
    'as-drywell':[{id:'dw-camp',name:'the camp on the plain',cell:'plain',about:'Pylon\'s surveyors, or the Talovolci watching them'}],
    'as-candles':[{id:'cn-camp',name:'the tankers\' camp',cell:'road',about:'whoever comes for fuel waits for the vapour to lie down'}],
    'as-pens':[{id:'pn-camp',name:'the chart-makers\' camp',cell:'clifftop',about:'Hook\'s men, waiting for the tide'}],
    'as-nest':[{id:'ns-camp',name:'the loggers\' camp',cell:'floor',about:'at the foot of the climbing tree, a long way from the sound'}],
    'as-lockup':[{id:'lk-inmate',name:'the last inmate',cell:'yard',about:'arrested, held, never charged'}],
    'as-crib':[{id:'cr-camp',name:'the Forgemasters\' camp',cell:'yard',about:'Iziz\'s men, measuring what the line would make'}],
    'as-larder':[{id:'ld-camp',name:'the priests\' camp',cell:'apron',about:'Dalab\'s priests, come to find their God\'s sister'}],
    'as-rail':[{id:'lr-camp',name:'the astronomers\' camp',cell:'apron',about:'Roketstad\'s, before the climb'}]
  };
  // the 'at' points above are written in the site's frame; KDELVE.dress reads them from the cell's centre
  var O={'as-ward':{terrace:[70,0]},'as-stacks':{firn:[80,0]},'as-drywell':{pad:[40,0],plain:[120,0]},'as-candles':{road:[130,0]},
    'as-pens':{clifftop:[96,0]},'as-nest':{floor:[90,0]},'as-lockup':{road:[80,0]},'as-crib':{testyard:[50,-40],yard:[90,0]},
    'as-larder':{apron:[90,0]},'as-rail':{sledyard:[60,0],apron:[110,0]}};
  Object.keys(R).forEach(function(id){Object.keys(R[id]).forEach(function(cid){var o=(O[id]||{})[cid];
      R[id][cid].forEach(function(e){if(e.place!=='at')return;if(!o)throw new Error('33-delve-world-dress: no centre for '+id+':'+cid);
        e.at=[+(e.at[0]-o[0]).toFixed(3),+(e.at[1]-o[1]).toFixed(3)];});});
    D.DRESS[id]=R[id];D.SETPIECES[id]=SP[id]||[];});
})(typeof globalThis!=='undefined'?globalThis:this);
