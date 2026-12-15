// ================================================================= CORE — delve: dressing the sites (props, traps' and keepers' dress, setpieces)  [G data]
// The owner, 2026-12-15: "build the props and setpieces we need for the ancient ruins" (the five guarded ruins of
// openworld/xanadu-sphere/PLAN-GUARDED-RUINS.md and the two extraplanar sites of PLAN-EXTRAPLANAR-SITES.md). A site's rooms were bare
// shells; this lays what is in them as RECORDS: catalog furniture keys (the catalog's Ancient set, ancients_*; the ruins' own
// pieces, anr_*; the delvers' remains and the Historians' cordon, dv_*; the Order's pieces, yuni_order_*), each at a point and a
// turn in the site's frame, inside its cell, clear of the openings, the hazards, the guardians, the portal and the finds. A host
// draws the records (kits/ancients targets/guarded/8gr2-guarded-dress.js; Godot's dungeon framework later) and decides nothing.
// Plain data and pure functions: no THREE, no DOM. Placement draws from core/rand on (site, cell, index, salt), never from draw order.
//
//   KDELVE.DRESS[siteId] = {cellId: [entry, ...]}   what each cell holds (below); KDELVE.SETPIECES[siteId] = [{id, name, cell, about}]
//   KDELVE.dress(site, o) -> {pieces, held, fails}
//       o.dims(key, variant) -> {w, d, h, cap} (the host's catalog: KratorFurniture.entryDims and the piece's `holds.n`; cap 0 when
//       it holds nothing) - REQUIRED, so the data never copies the catalog's sizes; o.cap {key: n} caps for pieces the catalog
//       does not mark (DRESS_CAP below is the default); o.seed (0)
//       pieces: [{id, site, cell, key, v, at [x, 0, z], ry, size [w, h, d], place ('wall' | 'floor' | 'at'), wall ('n','e','s','w'),
//                 on ('roof' when it stands on a roof cell: the host lifts it to the roof's top), set (a setpiece id), holds
//                 {find, units}, pass (it may stand in a doorway lane: an air shower, a body under a door)}]
//       held: {findId: units} what the pieces hold of each find (the host does not draw those finds again)
//       fails: [{rule, id, msg}] a piece that found no room ('room'), an unknown key ('key')
//   KDELVE.keepOut(site, cellId) -> [{x0, z0, x1, z1, why}]   the rectangles nothing is laid on: openings' lanes, hazards with a
//       body, guardians' stands, the portal, the finds the host draws as crates (their row, as targets/guarded/8gr0 lays it)
//   KDELVE.dressAudit(site, res, o) -> {ok, fails}   every piece inside its cell, none overlapping another or a keep-out (unless
//       `pass`), every holder's units within its cap and every held find's units equal to its count (the cargo rule: what a
//       store holds is bounded by the containers drawn for it), every setpiece with a piece, no fails from dress
//   KDELVE.registerDress(T, site, res, o) -> {pieceId: record}   each piece a core/tags 'prop' record (kind 'delve-prop'), o.origin
//
// An entry: {key, v (variant), n (count, 1), place: 'wall' | 'floor' | 'at', at [dx, dz] (from the cell's centre, for 'at'),
//            ry (for 'at'), holds (a find id), set (a setpiece id), pass}
(function(root){
  'use strict';
  var D=root.KDELVE;if(!D)throw new Error('core/delve/22-core-delve-dress.js: load core/delve/20-core-delve.js first');
  var d=function(x,v){return x==null?v:x;};
  var PI=Math.PI,SALT=22015,T=.3,GAP=.25;   // T: half a wall's thickness (targets/guarded draws walls .6 thick on the cell's edge)
  // the span an opening takes on its wall and how deep its lane runs into the room (the frames targets/guarded/8gr0 draws)
  var SPAN={door:2.4,'blast-door':5.4,'pressure-door':3.0,shutter:3.8,grille:2.8,gate:3.8,hatch:2.0,ladder:1.4,stair:2.2,ramp:6.5,breach:3.0};
  var LANE={'blast-door':2.6,shutter:2.2,ramp:3};
  // caps for catalog pieces that do not say what they hold (kits/catalog's ancients_* and the Order's): drawn units, by eye
  var DRESS_CAP={ancients_weapon_rack:6,ancients_shelf:12,ancients_desk:2,ancients_cargo_pods:5,yuni_order_reading_desk:2};

  function E(key,place,o){var e={key:key,place:place};for(var k in o)e[k]=o[k];return e;}
  function W(key,o){return E(key,'wall',o||{});}
  function Fl(key,o){return E(key,'floor',o||{});}
  function At(key,x,z,ry,o){o=o||{};o.at=[x,z];o.ry=ry||0;return E(key,'at',o);}

  // ---------------------------------------------------------------- what each site's cells hold
  var DRESS={
    'gr-gunprow':{
      entry:[W('ancients_locker',{v:1}),W('ancients_locker',{v:1}),W('anr_hazard_placard',{v:0})],
      gallery:[W('anr_cable_tray'),W('anr_cable_tray'),W('anr_cable_tray'),W('anr_hazard_placard',{v:0})],
      command:[W('anr_console_bank',{v:1}),W('anr_console_bank',{v:2}),W('ancients_weapon_rack',{holds:'gp-carbine'}),W('ancients_board',{v:1}),
        Fl('anr_plot_table',{holds:'gp-plot'}),Fl('anr_operator_seat',{v:0}),Fl('anr_operator_seat',{v:1}),Fl('anr_operator_seat',{v:0})],
      magazine:[W('anr_shell_rack',{v:0}),W('anr_shell_rack',{v:1}),W('anr_ammo_hoist'),W('anr_hazard_placard',{v:0})],
      hangar:[W('anr_wasp_cradle',{v:0}),W('anr_wasp_cradle',{v:0}),W('anr_wasp_cradle',{v:1}),W('anr_tool_bench'),W('anr_mender_dock',{v:0}),
        Fl('anr_parts_bin',{v:0}),Fl('anr_parts_bin',{v:1}),Fl('anr_cable_drum'),Fl('ancients_cargo_pods',{v:0})],
      roof:[At('anr_sentry_hopper',-3,2.5,PI/2),At('anr_mender_dock',-10,-14,0,{v:0}),At('anr_parts_bin',-7.5,-14,0,{v:1})],
      neck:[At('anr_warning_post',-30,-6,-PI/2,{v:0,set:'gp-lane'}),At('anr_warning_post',-30,6,-PI/2,{v:2,set:'gp-lane'})],
      // the last lane: a prodder's stakes from the neck into the field, white where he found the ground clean, red on the mine that
      // stopped him; what is left of him and his pack beside it (the minefield's cairn, targets/guarded, stands nearer the battery)
      field:[At('dv_mine_marker',70,0,0,{v:0,set:'gp-lane'}),At('dv_mine_marker',62,.6,0,{v:0,set:'gp-lane'}),At('dv_mine_marker',54,1.4,0,{v:0,set:'gp-lane'}),
        At('dv_mine_marker',46,1.8,0,{v:0,set:'gp-lane'}),At('dv_mine_marker',39,2.6,0,{v:1,set:'gp-lane'}),
        At('dv_remains',36,4.2,.4,{v:0,set:'gp-lane'}),At('dv_pack',40,5.6,-.3,{v:1,set:'gp-lane'})],
      pit1:[At('anr_shell_casings',4,-3,.5)],pit3:[At('anr_shell_casings',-3,4,2.1)]
    },
    'gr-stack':{
      // the Devisers' cold camp on the saddle, by the jammed door: they went down the shaft and did not come up for their packs
      saddle:[At('dv_brazier',8,10,0,{v:1,set:'ss-camp'}),At('dv_bedroll',11,12,.3,{set:'ss-camp'}),At('dv_bedroll',5,12.4,-.2,{set:'ss-camp'}),
        At('dv_pack',9,14,.8,{v:0,set:'ss-camp'}),At('anr_warning_post',-14,8,PI/2,{v:3})],
      headhouse:[W('anr_console_bank',{v:0}),W('ancients_locker',{v:1}),W('ancients_locker',{v:0}),W('ancients_board',{v:1}),
        W('anr_mender_dock',{v:0}),Fl('anr_operator_seat',{v:0}),Fl('anr_parts_bin',{v:0})],
      fanhall:[W('anr_fan_panel',{v:0}),W('anr_mender_dock',{v:0}),W('anr_valve_manifold'),W('anr_hazard_placard',{v:4}),Fl('anr_cable_drum')],
      pumproom:[Fl('anr_pump_set'),W('anr_valve_manifold'),W('ancients_shelf',{v:0,holds:'ss-tools'}),W('anr_hazard_placard',{v:4})],
      shafthead:[W('anr_hazard_placard',{v:2}),W('anr_hazard_placard',{v:4})]
    },
    'gr-kennels':{
      approach:[At('dv_mine_marker',-40,-34,0,{v:1}),At('dv_mine_marker',-38,-30,0,{v:1})],
      apron:[At('anr_cable_drum',8,-14,.3),At('ancients_cargo_pods',-2,16,1.2,{v:1})],
      // the raided caravan: the cart the Stalkers stopped, the beast that drew it, one of the drovers; the bales and jars lie by it
      midden:[At('dv_wreck_cart',-6,-5,.4,{set:'kn-caravan'}),At('dv_beast_bones',5,-6,-.2,{set:'kn-caravan'}),At('dv_remains',8,7,2.2,{v:0,set:'kn-caravan'}),
        At('dv_pack',-8,7,1.1,{v:1,set:'kn-caravan'})],
      workshop:[W('anr_tool_bench'),W('anr_tool_bench'),W('ancients_shelf',{v:0}),Fl('anr_parts_bin',{v:1}),Fl('anr_cable_drum')],
      store:[W('ancients_shelf',{v:0}),W('ancients_shelf',{v:1}),W('ancients_weapon_rack',{holds:'kn-harpoon'}),Fl('ancients_cargo_pods',{v:1})],
      control:[W('anr_console_bank',{v:2}),Fl('anr_operator_seat',{v:1})]
    },
    'gr-bowl':{
      road:[At('anr_warning_post',-6,-8,0,{v:0})],
      // the Historians' cordon: seal posts and rope across the way up, the watch shelter, the log, the night's fire
      cordon:[At('dv_cordon_seal',-12,-6,0,{set:'bb-cordon'}),At('dv_cordon_rope',-9.6,-6,0,{set:'bb-cordon'}),At('dv_cordon_seal',-7.2,-6,0,{set:'bb-cordon'}),
        At('dv_cordon_seal',7.2,-6,0,{set:'bb-cordon'}),At('dv_cordon_rope',9.6,-6,0,{set:'bb-cordon'}),At('dv_cordon_seal',12,-6,0,{set:'bb-cordon'}),
        At('dv_watch_shelter',-10,5,0,{set:'bb-cordon'}),At('dv_lectern',-5,4,0,{set:'bb-cordon'}),At('dv_brazier',-5,7.5,0,{v:0,set:'bb-cordon'}),
        At('dv_bedroll',-12.5,7.5,0,{set:'bb-cordon'})],
      control:[Fl('anr_tracking_desk',{holds:'bb-ephemeris'}),W('anr_console_bank',{v:0}),W('anr_console_bank',{v:2}),W('ancients_locker',{v:1}),
        Fl('anr_operator_seat',{v:1}),W('anr_hazard_placard',{v:0})],
      gallery:[W('anr_cable_tray'),W('anr_cable_tray'),W('anr_cable_tray'),W('anr_cable_tray')],
      relay:[W('ancients_server_rack',{v:1}),W('ancients_server_rack',{v:1}),W('ancients_server_rack',{v:0}),Fl('anr_ceiling_fall')]
    },
    'gr-nowt':{
      ledge:[At('dv_pack',6,1.5,.2,{v:0})],
      airlock:[At('anr_air_shower',0,0,PI/2,{pass:true})],
      beamhall:[W('anr_hazard_placard',{v:3}),W('anr_hazard_placard',{v:3}),At('anr_prism_stand',-8,0.9,0),At('anr_prism_stand',8,-0.9,0)],
      // the halved thief: caught by the clean room's door as it cycled, the tray he carried spilled at the door
      cleanroom:[W('anr_gowning_bench'),W('anr_gowning_bench'),W('ancients_lab_bench',{v:1}),W('anr_hazard_placard',{v:0}),
        At('dv_remains',6.4,0,PI,{v:1,pass:true,set:'nw-thief'}),At('dv_pack',4.6,2.6,.5,{v:1,pass:true,set:'nw-thief'})],
      growhall:[Fl('anr_grow_tank',{v:0,holds:'nw-opal'}),Fl('anr_grow_tank',{v:0,holds:'nw-opal'}),Fl('anr_grow_tank',{v:1,holds:'nw-opal'}),
        Fl('anr_grow_tank',{v:0,holds:'nw-opal'}),W('anr_hazard_placard',{v:3})],
      bays:[W('anr_cutting_bench',{v:0,holds:'nw-lens'}),W('anr_cutting_bench',{v:1}),W('anr_cutting_bench',{v:1}),Fl('anr_parts_bin',{v:1})],
      register:[W('ancients_desk',{v:1,holds:'nw-register'}),W('ancients_shelf',{v:1}),Fl('anr_operator_seat',{v:0})]
    },
    'gr-tether':{
      // the burned party on the saddle: the strike that found them on the open summit
      saddle:[At('dv_remains',-6,-8,1.1,{v:2,set:'ts-burned'}),At('dv_remains',-3.5,-10.5,2.6,{v:2,set:'ts-burned'}),At('dv_pack',-8,-11,.2,{v:1,set:'ts-burned'}),
        At('anr_warning_post',-20,4,PI/2,{v:1})],
      hall:[W('anr_rocket_rack',{v:0,holds:'ts-rockets'}),W('anr_rocket_rack',{v:0,holds:'ts-rockets'}),W('anr_rocket_rack',{v:0,holds:'ts-rockets'}),
        W('anr_console_bank',{v:1}),Fl('anr_cable_drum'),Fl('anr_operator_seat',{v:1})],
      vault:[W('anr_capacitor_bank',{v:0,holds:'ts-cells'}),W('anr_capacitor_bank',{v:0,holds:'ts-cells'}),W('anr_capacitor_bank',{v:0,holds:'ts-cells'}),
        W('anr_hazard_placard',{v:1})],
      shed:[W('anr_mender_dock',{v:0}),W('anr_mender_dock',{v:1}),Fl('anr_parts_bin',{v:0})]
    },
    'gr-longminute':{
      gate:[At('anr_warning_post',-6,5,PI/2,{v:0})],
      lodge:[W('yuni_order_cell_cot'),W('yuni_order_cell_cot'),W('yuni_order_reading_desk',{holds:'lm-ledger'}),W('yuni_order_mat_rack')],
      leat:[Fl('anr_hand_winch')],
      porch:[W('anr_hazard_placard',{v:0})],
      hall:[W('yuni_order_lectern'),W('yuni_order_book_stack'),W('ancients_board',{v:1}),W('anr_hazard_placard',{v:0})],
      clockroom:[W('anr_clock_rack',{v:0,holds:'lm-caesium'}),W('anr_clock_rack',{v:0,holds:'lm-caesium'}),W('anr_console_bank',{v:0})]
    }
  };
  var SETPIECES={
    'gr-gunprow':[{id:'gp-lane',name:'The last lane',cell:'field',about:'a prodder\'s marker stakes into the minefield, white where the ground was clean, red on the mine that killed him; his bones and his spilled pack'}],
    'gr-stack':[{id:'ss-camp',name:'The Devisers\' cold camp',cell:'saddle',about:'a cold brazier, two bedrolls and a pack by the jammed door: the party went down the shaft and did not come back up for them'}],
    'gr-kennels':[{id:'kn-caravan',name:'The raided caravan',cell:'midden',about:'the cart the Stalkers stopped, the beast that drew it, a drover; their bales and jars round it'}],
    'gr-bowl':[{id:'bb-cordon',name:'The Historians\' cordon',cell:'cordon',about:'seal posts and rope across the way up to the dish, the watch shelter, the log on its lectern, the night fire'}],
    'gr-nowt':[{id:'nw-thief',name:'The halved thief',cell:'cleanroom',about:'a looter caught by the clean room\'s door as it cycled; the tray he carried spilled by the door'}],
    'gr-tether':[{id:'ts-burned',name:'The burned party',cell:'saddle',about:'two delvers the strike found on the open summit, their pack scorched beside them'}]
  };

  // ---------------------------------------------------------------- geometry
  function cellsOf(s){var c={};s.cells.forEach(function(x){c[x.id]=x;});return c;}
  // the point on cell A's edge facing cell B and the outward normal there (targets/guarded/8gr0-guarded-draw.js grFace, the same rule)
  function face(A,B){var ax=A.at[0],az=A.at[2],w=A.size[0],dp=A.size[2],dx=B.at[0]-ax,dz=B.at[2]-az;if(!dx&&!dz)dx=1;
    if(Math.abs(dx)*dp>=Math.abs(dz)*w){var s=Math.sign(dx);return {p:[ax+s*w/2,Math.max(az-dp/2+1.6,Math.min(az+dp/2-1.6,B.at[2]))],n:[s,0]};}
    var t=Math.sign(dz);return {p:[Math.max(ax-w/2+1.6,Math.min(ax+w/2-1.6,B.at[0])),az+t*dp/2],n:[0,t]};}
  function rect(x0,z0,x1,z1,why){return {x0:Math.min(x0,x1),z0:Math.min(z0,z1),x1:Math.max(x0,x1),z1:Math.max(z0,z1),why:why};}
  function hit(a,b,g){g=g||0;return a.x0<b.x1+g&&b.x0<a.x1+g&&a.z0<b.z1+g&&b.z0<a.z1+g;}
  // a piece's footprint in the site frame: w along its x, d along its z, turned ry (a quarter turn swaps them; any other turn
  // takes the turned rectangle's bounds)
  function foot(x,z,w,dp,ry){var c=Math.abs(Math.cos(ry)),s=Math.abs(Math.sin(ry)),hx=(w*c+dp*s)/2,hz=(w*s+dp*c)/2;return rect(x-hx,z-hz,x+hx,z+hz);}
  function inner(c){return rect(c.at[0]-c.size[0]/2+(c.inside?T:0),c.at[2]-c.size[2]/2+(c.inside?T:0),c.at[0]+c.size[0]/2-(c.inside?T:0),c.at[2]+c.size[2]/2-(c.inside?T:0));}
  var deep=function(c){return c.at[1]<-40;};

  function keepOut(s,cid){var C=cellsOf(s),c=C[cid],out=[];if(!c)return out;
    // the openings: a lane in front of each, on this cell's wall facing the other end (both ends when both are rooms)
    s.links.forEach(function(L){var k=L.opening.kind;if(k==='open-air')return;var other=L.a===cid?L.b:L.b===cid?L.a:null;if(!other)return;
      var O=C[other];if(k==='cage'){if(deep(O)){var h=3.2;out.push(rect(c.at[0]-h,c.at[2]-h,c.at[0]+h,c.at[2]+h,'cage'));}return;}
      if(!c.inside)return;var F=face(c,O),sp=(SPAN[k]||2.4)/2,ln=LANE[k]||1.8,n=F.n;
      if(n[0])out.push(rect(F.p[0],F.p[1]-sp,F.p[0]-n[0]*ln,F.p[1]+sp,'opening '+L.a+'-'+L.b));
      else out.push(rect(F.p[0]-sp,F.p[1],F.p[0]+sp,F.p[1]-n[1]*ln,'opening '+L.a+'-'+L.b));});
    // the hazards with a body (targets/guarded/8gr0 draws them so): a beam runs the cell's depth; the fan's disc and pier; the
    // propellant's drums; a lamp, a spike, a cradle or a crush door by its shape
    var bx=inner(c);
    s.hazards.forEach(function(h){if(h.cell!==cid||h.field)return;var p=h.at||c.at,H=h.hazard||{},sh=H.shape||{},by=H.trigger&&H.trigger.by;
      if(by==='beam'){out.push(rect(p[0]-.8,bx.z0,p[0]+.8,bx.z1,h.id));return;}
      if(h.id==='ss-blades'){out.push(rect(p[0]-2.5,bx.z0,p[0]+2.5,bx.z1,h.id));return;}
      if(h.id==='gp-propellant'){out.push(rect(p[0]-5.7,p[2]-3.7,p[0]+5.3,p[2]+3.7,h.id));return;}
      if(h.id==='gp-sentry'){out.push(rect(p[0]-1.6,p[2]-1.6,p[0]+3.4,p[2]+1.6,h.id));return;}
      if(!h.at)return;   // a hazard of the whole cell (the shaft, bad air) has no body to keep clear of
      if(sh.type==='cyl'&&sh.r<=8){var r=sh.r+1.2;out.push(rect(p[0]-r,p[2]-r,p[0]+r,p[2]+r,h.id));return;}
      if(sh.type==='box'&&sh.w<=6&&sh.d<=6){out.push(rect(p[0]-sh.w/2-.6,p[2]-sh.d/2-.6,p[0]+sh.w/2+.6,p[2]+sh.d/2+.6,h.id));}});
    // the guardians' stands (8gr0: at their point, or the first at the cell's middle and the rest on a ring round it)
    var i=0;s.guardians.forEach(function(g){if(g.cell!==cid||(g.routine&&g.routine.kind==='buried'))return;i++;var p=g.at;
      if(!p){var r=Math.min(c.size[0],c.size[2])*.28,a=i*2.4;p=[c.at[0]+(i>1?r*Math.cos(a):0),0,c.at[2]+(i>1?r*Math.sin(a):0)];}
      if(c.kind==='mast'||c.kind==='focus'||c.kind==='bowl')return;out.push(rect(p[0]-1.4,p[2]-1.4,p[0]+1.4,p[2]+1.4,'guardian '+g.id));});
    s.portals.forEach(function(p){if(p.cell!==cid)return;var q=p.at||c.at,r=(p.size?p.size[0]/2:1)+1.5;out.push(rect(q[0]-r,q[2]-r,q[0]+r,q[2]+r,'portal '+p.id));});
    return out;}
  // the finds the host still draws as crates (not held by a piece): their row (8gr0's finds loop)
  function findRows(s,cid,held){var C=cellsOf(s),c=C[cid],out=[];
    s.finds.forEach(function(f){if(f.cell!==cid||(held[f.id]||0)>=d(f.count,1))return;var p=f.at||c.at,n=Math.min(4,d(f.count,1)),step=f.kg>1000?2.2:1.2;
      var sz=Math.max(.4,Math.min(1.8,Math.cbrt(f.kg/300))),z=p[2]+(c.inside?c.size[2]*.25:3),hx=(n-1)/2*step+sz*.7+.4,hz=f.kg>=5000?4.7:sz*.5+.6;
      out.push(rect(p[0]-hx,z-hz,p[0]+hx,z+hz,'find '+f.id));});
    return out;}

  // ---------------------------------------------------------------- the dresser
  var WALLS=[{id:'n',ry:0},{id:'e',ry:-PI/2},{id:'s',ry:PI},{id:'w',ry:PI/2}];
  function dress(s,o){o=o||{};if(typeof o.dims!=='function')throw new Error('KDELVE.dress: o.dims(key, variant) -> {w, d, h, cap}');
    var R=root.KRAND,seed=R.child(SALT+d(o.seed,0),s.id),C=cellsOf(s),table=DRESS[s.id]||{},caps=o.cap||DRESS_CAP;
    var left={};s.finds.forEach(function(f){left[f.id]=d(f.count,1);});
    var pieces=[],held={},fails=[],u=function(a,b,c){return R.unit(R.hash(seed,a,b,c));};
    Object.keys(table).forEach(function(cid,ci){var c=C[cid];if(!c){fails.push({rule:'cell',id:s.id+':'+cid,msg:'no such cell'});return;}
      var kh=c.inside?R.child(seed,cid):seed,box=inner(c),placed=[],kept=keepOut(s,cid);
      // the finds that stay crates are known only once the holders are counted: count first, then reserve the rest
      table[cid].forEach(function(e){if(e.holds)held[e.holds]=held[e.holds]||0;});
      var wallStart=Math.floor(u(ci,0,1)*4),idx=0;
      var entries=[];table[cid].forEach(function(e){for(var k=0;k<d(e.n,1);k++)entries.push(e);});
      // holders first fill their finds in order: units = what is left, at most the piece's cap
      var plan=entries.map(function(e){var dm=o.dims(e.key,d(e.v,0));if(!dm)return {e:e,dm:null};var cap=dm.cap||caps[e.key]||0,units=0;
        if(e.holds){units=Math.min(cap,left[e.holds]||0);left[e.holds]=(left[e.holds]||0)-units;held[e.holds]+=units;}return {e:e,dm:dm,cap:cap,units:units};});
      var keep=kept.concat(findRows(s,cid,held));
      var free=function(f,pass,gap){for(var i=0;i<placed.length;i++)if(hit(f,placed[i],gap==null?GAP:gap))return false;
        if(!pass)for(var j=0;j<keep.length;j++)if(hit(f,keep[j],.01))return false;
        return f.x0>=box.x0-1e-6&&f.x1<=box.x1+1e-6&&f.z0>=box.z0-1e-6&&f.z1<=box.z1+1e-6;};
      plan.forEach(function(P,pi){var e=P.e,id=s.id+':'+cid+':'+e.key+':'+pi;
        if(!P.dm){fails.push({rule:'key',id:id,msg:'the catalog has no '+e.key});return;}
        var w=P.dm.w,dp=P.dm.d,h=P.dm.h,x=null,z=null,ry=0,wall=null;
        if(e.place==='at'){x=c.at[0]+e.at[0];z=c.at[2]+e.at[1];ry=e.ry||0;var f0=foot(x,z,w,dp,ry);
          if(!free(f0,e.pass,.02)){fails.push({rule:'room',id:id,msg:'its point is taken or outside '+cid});return;}placed.push(f0);}
        else if(e.place==='wall'){for(var t=0;t<4&&x==null;t++){var Wl=WALLS[(wallStart+idx+t)%4],along=(Wl.id==='n'||Wl.id==='s');
            var L0=along?box.x0:box.z0,L1=along?box.x1:box.z1;
            for(var q=L0+w/2;q<=L1-w/2+1e-6&&x==null;q+=.25){var px,pz;
              if(Wl.id==='n'){px=q;pz=box.z0+dp/2;}else if(Wl.id==='s'){px=q;pz=box.z1-dp/2;}else if(Wl.id==='w'){px=box.x0+dp/2;pz=q;}else{px=box.x1-dp/2;pz=q;}
              var f1=foot(px,pz,w,dp,Wl.ry);if(free(f1,e.pass)){x=px;z=pz;ry=Wl.ry;wall=Wl.id;placed.push(f1);}}}
          idx++;if(x==null){fails.push({rule:'room',id:id,msg:'no wall of '+cid+' has '+w.toFixed(2)+' m free'});return;}}
        else{var m=.9;for(var k=0;k<80&&x==null;k++){var r0=Math.floor(u(pi,k,7)*4)*PI/2,hx=(Math.abs(Math.cos(r0))*w+Math.abs(Math.sin(r0))*dp)/2,hz=(Math.abs(Math.sin(r0))*w+Math.abs(Math.cos(r0))*dp)/2;
            var X0=box.x0+m+hx,X1=box.x1-m-hx,Z0=box.z0+m+hz,Z1=box.z1-m-hz;if(X1<X0||Z1<Z0)continue;
            var px2=X0+(X1-X0)*u(pi,k,3),pz2=Z0+(Z1-Z0)*u(pi,k,5),f2=foot(px2,pz2,w,dp,r0);
            if(free(f2,e.pass)){x=px2;z=pz2;ry=r0;placed.push(f2);}}
          if(x==null){fails.push({rule:'room',id:id,msg:'no floor of '+cid+' has room for it'});return;}}
        var rec={id:id,site:s.id,cell:cid,key:e.key,v:d(e.v,0),at:[+x.toFixed(3),0,+z.toFixed(3)],ry:+ry.toFixed(4),size:[w,h,dp],place:e.place};
        if(wall)rec.wall=wall;if(c.kind==='roof')rec.on='roof';if(e.set)rec.set=e.set;if(e.pass)rec.pass=true;
        if(e.holds)rec.holds={find:e.holds,units:P.units,cap:P.cap};
        pieces.push(rec);});});
    return {pieces:pieces,held:held,fails:fails};}

  // ---------------------------------------------------------------- the audit
  function dressAudit(s,res,o){o=o||{};var F=res.fails.slice(),C=cellsOf(s),add=function(rule,id,msg){F.push({rule:rule,id:id,msg:msg});};
    var byCell={};res.pieces.forEach(function(p){(byCell[p.cell]=byCell[p.cell]||[]).push(p);});
    Object.keys(byCell).forEach(function(cid){var c=C[cid],box=inner(c),ps=byCell[cid],keep=keepOut(s,cid).concat(findRows(s,cid,res.held));
      ps.forEach(function(p,i){var f=foot(p.at[0],p.at[2],p.size[0],p.size[2],p.ry);
        if(f.x0<box.x0-1e-3||f.x1>box.x1+1e-3||f.z0<box.z0-1e-3||f.z1>box.z1+1e-3)add('inside',p.id,'it stands outside '+cid);
        for(var j=i+1;j<ps.length;j++){var g=foot(ps[j].at[0],ps[j].at[2],ps[j].size[0],ps[j].size[2],ps[j].ry);if(hit(f,g,-.005))add('overlap',p.id,'it overlaps '+ps[j].id);}
        if(!p.pass)keep.forEach(function(k){if(hit(f,k,-.005))add('keep',p.id,'it stands on '+k.why);});});});
    var units={};res.pieces.forEach(function(p){if(!p.holds)return;if(p.holds.units>p.holds.cap)add('cap',p.id,'it holds more than it can');
      if(!p.holds.units)add('cap',p.id,'it holds none of '+p.holds.find);units[p.holds.find]=(units[p.holds.find]||0)+p.holds.units;});
    Object.keys(units).forEach(function(fid){var f=s.finds.filter(function(x){return x.id===fid;})[0];
      if(!f)add('held',fid,'no such find');else if(units[fid]!==d(f.count,1))add('held',fid,'its holders hold '+units[fid]+' of '+d(f.count,1));});
    (SETPIECES[s.id]||[]).forEach(function(S){if(!res.pieces.some(function(p){return p.set===S.id;}))add('setpiece',S.id,'nothing laid');});
    return {ok:!F.length,fails:F};}

  function registerDress(T,s,res,o){o=o||{};if(!T||typeof T.add!=='function')throw new Error('KDELVE.registerDress: a core/tags registry');
    var O=o.origin||[0,0,0],byId={};
    (SETPIECES[s.id]||[]).forEach(function(S){var c=cellsOf(s)[S.cell];byId[S.id]=T.add({'class':'feature',kind:'delve-setpiece',key:S.id,name:s.name+': '+S.name,
      at:[O[0]+c.at[0],O[1],O[2]+c.at[2]],tags:{delve:{site:s.id,cell:S.cell,setpiece:S.id},note:S.about}});});
    res.pieces.forEach(function(p){byId[p.id]=T.add({'class':'prop',kind:'delve-prop',key:p.key,name:p.key,at:[O[0]+p.at[0],O[1]+p.at[1],O[2]+p.at[2]],
      tags:{delve:{site:s.id,cell:p.cell,piece:p.id,variant:p.v,ry:p.ry,set:p.set||null,holds:p.holds||null,on:p.on||null}}});});
    return byId;}

  D.DRESS=DRESS;D.SETPIECES=SETPIECES;D.DRESS_CAP=DRESS_CAP;D.dress=dress;D.keepOut=keepOut;D.dressAudit=dressAudit;D.registerDress=registerDress;D.face=face;
})(typeof globalThis!=='undefined'?globalThis:this);
