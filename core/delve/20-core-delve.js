// ================================================================= CORE — delve sites: small ruins as records  [G data]
// openworld/xanadu-sphere/PLAN-GUARDED-RUINS.md step R1 (the owner, 2026-12-14: "go ahead and build"). A delve site is a small place
// to go into (a battery, a vent station, a depot, a dish, a works): its cells (rooms, pits, yards, shafts), the openings between them,
// its hazards (core/hazard records), its guardians (kits/mechs and kits/extraplanar keys, with a role and a routine), its portals,
// its finds (items with a mass), and who knows of it. Plain data and pure functions: no THREE, no DOM. The Godot dungeon framework
// (openworld/xanadu-sphere/handoffs/07-RUINS-DUNGEONS.md) reads KDELVE.export; a page draws from KDELVE.register's records.
//
//   KDELVE.site(o) -> site           checked and filled (ids unique, links' ends known); throws on a malformed record
//   KDELVE.reach(site) -> {id: true}  the cells reachable from the entrances through the links (both ways)
//   KDELVE.audit(site, o) -> {ok, fails: [{rule, id, msg}]}   the rules below; o.minRooms (3), o.maxRooms (8)
//   KDELVE.register(T, site, o) -> {site, byId}   every cell, hazard, guardian, portal and find as a core/tags record, before drawing.
//                                    o: {origin: [x, y, z] (world, metres), ground(x, z) -> y, world (minefield seed)}
//   KDELVE.portalState(altDeg, o) -> 'shut' | 'flicker' | 'open'   a Station-pass portal from the Station's altitude over the site
//                                    (core/atmos A.skyStation): o {flicker (deg, 10), open (deg, 30)}
//   KDELVE.export(site) -> JSON-safe copy (format 'krator-delve', version 1)
//   KDELVE.OPENINGS, ROLES, KEYS, LIGHTS, CELL_KINDS
//
// A site (local frame: metres from the site's mark on the surface, x east, y up, z south):
//   {id, name, xan (its Xanadui name), px [x, y] (scale model 5.1), elev (m), mean (C), tier (relic tier 1-4), was, danger,
//    claim ('licence' | 'historians' | 'none'), fifth (the Sultan's Fifth owed), entrances [cell ids],
//    cells: [{id, kind, at [x, y, z] (the floor's centre), size [w, h, d], inside (bool), light}],
//    links: [{a, b, opening: {kind, state ('open' | 'shut' | 'locked' | 'jammed' | 'cycling')}}],
//    hazards: [{id, cell, at, name, hazard (a tags.hazard from KHAZ)} | {id, cell, name, field: {pts, per, cell, age, load, sign}}],
//    guardians: [{id, key, variant, role, cell, at, routine: {kind, path}, tell, wakes}],
//    portals: [{id, key, cell, at, size, state, opens}], finds: [{id, item, kg, count, rc, cell, claim, note}],
//    knows: {who: [...], tier: 1 | 2 | 3}, lore: [...]}
//
// The audit's rules (each a name in a fail): `entrances` (one at least, each a cell outside), `openings` (every link's opening a
// drawn kind: no void doorway; the owner, 2026-12-10), `reach` (every cell reachable), `size` (minRooms..maxRooms cells inside),
// `haz-cell`, `tells` (every hazard has a tell: a sign, fx or sound; a sentry's cycle warns), `guardians` (a known key and role),
// `feigner` (a feigner or hunter carries its tell), `finds` (a cell, a mass above 0), `portal` (a known key and opener), `content`
// (one hazard, one guardian and one find at least).
(function(root){
  'use strict';
  var d=function(x,v){return x==null?v:x;};
  function copy(o){if(o==null||typeof o!=='object')return o;if(Array.isArray(o))return o.map(copy);var c={};for(var k in o)if(typeof o[k]!=='function')c[k]=copy(o[k]);return c;}
  var OPENINGS=['open-air','door','blast-door','pressure-door','hatch','shutter','grille','gate','cage','ladder','stair','ramp','breach'];
  var STATES=['open','shut','locked','jammed','cycling'];
  var ROLES=['keeper','feigner','hunter','phenomenon'];
  var LIGHTS=['day','dim','dark','strips','glow'];
  var CELL_KINDS=['yard','field','pit','roof','bunker','room','hall','magazine','hangar','shaft','sump','platform','gallery','cradle',
    'bowl','focus','tank','bay','store','mast','stack','adit','cut'];
  var KEYS=['an_courier','an_gardener','an_lamplighter','an_lifter','an_mender','an_porter','an_shroud','an_sweeper','an_tripod','an_trooper',
    'an_wasp','an_watcher','st_blade','st_harpooner','xp_crawler','xp_haloed','xp_stilter','xp_sunhead','xp:void','xp:solid','xp:presence'];
  var PORTAL_KEYS=['door','tear','drowned'],OPENERS=['station-pass','always','never','host'];
  var RCS=['RC-1','RC-2','RC-3','RC-4','RC-5','RC-6'];
  function num3(v,what){if(!Array.isArray(v)||v.length!==3||!v.every(function(x){return typeof x==='number'&&isFinite(x);}))throw new Error('KDELVE.site: '+what+' must be [x, y, z]');return v.slice();}

  function site(o){
    if(!o||typeof o!=='object'||!o.id)throw new Error('KDELVE.site: a site needs an id');
    var s=copy(o),seen={};
    ['cells','links','hazards','guardians','portals','finds','entrances','lore'].forEach(function(k){s[k]=s[k]||[];});
    function uniq(x,what){if(!x.id)throw new Error('KDELVE.site: '+s.id+': a '+what+' with no id');
      if(seen[x.id])throw new Error('KDELVE.site: '+s.id+': duplicate id '+x.id);seen[x.id]=true;}
    s.cells.forEach(function(c){uniq(c,'cell');c.at=num3(c.at,c.id+'.at');c.size=num3(d(c.size,[4,3,4]),c.id+'.size');c.inside=!!c.inside;
      c.light=d(c.light,c.inside?'dark':'day');});
    var cells={};s.cells.forEach(function(c){cells[c.id]=c;});
    s.links.forEach(function(l,i){if(!cells[l.a]||!cells[l.b])throw new Error('KDELVE.site: '+s.id+': link '+i+' joins an unknown cell ('+l.a+', '+l.b+')');
      l.opening=l.opening||{};l.opening.state=d(l.opening.state,'open');});
    s.hazards.forEach(function(h){uniq(h,'hazard');if(h.at)h.at=num3(h.at,h.id+'.at');});
    s.guardians.forEach(function(g){uniq(g,'guardian');if(g.at)g.at=num3(g.at,g.id+'.at');g.variant=d(g.variant,0);g.routine=g.routine||{kind:'post'};});
    s.portals.forEach(function(p){uniq(p,'portal');if(p.at)p.at=num3(p.at,p.id+'.at');p.state=d(p.state,'shut');});
    s.finds.forEach(function(f){uniq(f,'find');f.count=d(f.count,1);f.claim=d(f.claim,s.claim||'none');});
    s.knows=s.knows||{who:[],tier:1};
    return s;}

  function reach(s){var adj={},R={},q=[];s.cells.forEach(function(c){adj[c.id]=[];});
    s.links.forEach(function(l){if(adj[l.a]&&adj[l.b]){adj[l.a].push(l.b);adj[l.b].push(l.a);}});
    (s.entrances||[]).forEach(function(e){if(adj[e]&&!R[e]){R[e]=true;q.push(e);}});
    while(q.length){var c=q.shift();adj[c].forEach(function(n){if(!R[n]){R[n]=true;q.push(n);}});}
    return R;}

  function hasTell(h){var t=h&&h.tell;return !!(t&&(t.sign||t.fx||t.sound));}
  function audit(s,o){o=o||{};var F=[],fail=function(rule,id,msg){F.push({rule:rule,id:id,msg:msg});};
    var cells={};(s.cells||[]).forEach(function(c){cells[c.id]=c;});
    if(!s.entrances||!s.entrances.length)fail('entrances',s.id,'no entrance');
    (s.entrances||[]).forEach(function(e){if(!cells[e])fail('entrances',e,'not a cell');else if(cells[e].inside)fail('entrances',e,'an entrance must be outside');});
    (s.links||[]).forEach(function(l,i){var k=l.opening&&l.opening.kind;
      if(OPENINGS.indexOf(k)<0)fail('openings',l.a+'-'+l.b,'opening "'+k+'" is not a drawn kind (no void doorways)');
      if(l.opening&&STATES.indexOf(l.opening.state)<0)fail('openings',l.a+'-'+l.b,'unknown state '+l.opening.state);});
    var R=reach(s);(s.cells||[]).forEach(function(c){if(!R[c.id])fail('reach',c.id,'not reachable from an entrance');});
    var inside=(s.cells||[]).filter(function(c){return c.inside;}).length,mn=d(o.minRooms,3),mx=d(o.maxRooms,8);
    if(inside<mn||inside>mx)fail('size',s.id,inside+' cells inside, want '+mn+'..'+mx);
    (s.hazards||[]).forEach(function(h){if(!cells[h.cell])fail('haz-cell',h.id,'unknown cell '+h.cell);
      if(h.field){if(!h.field.sign)fail('tells',h.id,'a minefield needs its sign (the craters, the bones)');if(!(h.field.pts&&h.field.pts.length>=3))fail('tells',h.id,'a minefield needs pts');}
      else if(!h.hazard)fail('tells',h.id,'no hazard');
      else{if(!hasTell(h.hazard))fail('tells',h.id,'no tell');
        if(h.hazard.trigger&&h.hazard.trigger.by==='near'&&h.hazard.cycle&&!(h.hazard.cycle.warn>0))fail('tells',h.id,'a gun with no warning');}});
    (s.guardians||[]).forEach(function(g){if(KEYS.indexOf(g.key)<0)fail('guardians',g.id,'unknown key '+g.key);
      if(ROLES.indexOf(g.role)<0)fail('guardians',g.id,'unknown role '+g.role);
      if(!cells[g.cell])fail('guardians',g.id,'unknown cell '+g.cell);
      if((g.role==='feigner'||g.role==='hunter')&&!g.tell)fail('feigner',g.id,'a '+g.role+' must carry its tell');
      if(g.routine&&g.routine.path)g.routine.path.forEach(function(c){if(!cells[c])fail('guardians',g.id,'routine through unknown cell '+c);});});
    (s.portals||[]).forEach(function(p){if(PORTAL_KEYS.indexOf(p.key)<0)fail('portal',p.id,'unknown key '+p.key);
      if(OPENERS.indexOf(p.opens)<0)fail('portal',p.id,'unknown opener '+p.opens);if(!cells[p.cell])fail('portal',p.id,'unknown cell '+p.cell);});
    (s.finds||[]).forEach(function(f){if(!cells[f.cell])fail('finds',f.id,'unknown cell '+f.cell);
      if(!(typeof f.kg==='number'&&f.kg>0))fail('finds',f.id,'a find needs a mass above 0 (the cargo rule)');
      if(f.rc!=null&&RCS.indexOf(f.rc)<0)fail('finds',f.id,'unknown relic class '+f.rc);});
    if(!(s.hazards||[]).length||!(s.guardians||[]).length||!(s.finds||[]).length)fail('content',s.id,'a site needs a hazard, a guardian and a find');
    return {ok:!F.length,fails:F};}

  function add3(a,b){return [a[0]+b[0],a[1]+b[1],a[2]+b[2]];}
  function register(T,s,o){o=o||{};if(!T||typeof T.add!=='function')throw new Error('KDELVE.register: a core/tags registry');
    var O=o.origin||[0,0,0],byId={},K=root.KHAZ,cells={};s.cells.forEach(function(c){cells[c.id]=c;});
    var G=o.ground,place=function(p){var w=add3(O,p);return w;};
    var top=T.add({'class':'landmark',kind:'delve-site',key:s.id,name:s.name,at:O.slice(),r:d(o.r,60),
      tags:{delve:{id:s.id,tier:s.tier,claim:s.claim,px:s.px},culture:'ancient'}});byId[s.id]=top;
    /* a people who keep away (s.taboo {of, why, r}): a core/hazard taboo record round the site */
    if(s.taboo)byId[s.id+':taboo']=T.add({'class':'feature',kind:'taboo',key:s.id+':taboo',name:s.name+': '+(s.taboo.why||'shunned'),at:O.slice(),
      tags:{taboo:{of:s.taboo.of||null,why:s.taboo.why||null,shape:{type:'cyl',r:d(s.taboo.r,200),h:400}},delve:{site:s.id}}});
    s.cells.forEach(function(c){byId[c.id]=T.add({'class':'feature',kind:'delve-cell',key:c.id,name:s.name+': '+c.kind,at:place(c.at),
      size:c.size.slice(),tags:{delve:{site:s.id,cell:c.id,kind:c.kind,inside:c.inside,light:c.light}}});});
    s.hazards.forEach(function(h){if(h.field){if(!K||!K.minefield)throw new Error('KDELVE.register: a minefield needs core/hazard');
        var pts=h.field.pts.map(function(p){return [O[0]+p[0],O[2]+p[1]];});
        var recs=K.minefield({world:d(o.world,0),id:s.id+':'+h.id,pts:pts,per:d(h.field.per,.3),cell:d(h.field.cell,8),age:d(h.field.age,1000),
          load:h.field.load,ground:G,name:h.name||'A mine'});
        byId[h.id]=recs.map(function(r){r.tags.delve={site:s.id,hazard:h.id};return T.add(r);});return;}
      var at=h.at?place(h.at):place(cells[h.cell].at);
      byId[h.id]=T.add({'class':'feature',kind:'delve-hazard',key:h.id,name:h.name||h.id,at:at,tags:{hazard:h.hazard,delve:{site:s.id,cell:h.cell}}});});
    s.guardians.forEach(function(g){var at=g.at?place(g.at):place(cells[g.cell].at);
      byId[g.id]=T.add({'class':'feature',kind:'guardian',key:g.id,name:g.key,at:at,tags:{delve:{site:s.id,cell:g.cell,key:g.key,variant:g.variant,
        role:g.role,routine:copy(g.routine),tell:g.tell||null,wakes:g.wakes||null},culture:g.key.indexOf('xp')===0?'extraplanar':g.key.indexOf('st_')===0?'stalker':'ancient'}});});
    s.portals.forEach(function(p){var at=p.at?place(p.at):place(cells[p.cell].at);
      byId[p.id]=T.add({'class':'feature',kind:'portal',key:p.id,name:'A '+p.key,at:at,tags:{delve:{site:s.id,cell:p.cell,key:p.key,opens:p.opens,state:p.state,size:p.size||null},origin:'extraplanar'}});});
    s.finds.forEach(function(f){var at=f.at?place(f.at):place(cells[f.cell].at);
      byId[f.id]=T.add({'class':'prop',kind:'find',key:f.id,name:f.item,at:at,tags:{delve:{site:s.id,cell:f.cell,item:f.item,kg:f.kg,count:f.count,rc:f.rc||null,claim:f.claim}}});});
    return {site:top,byId:byId};}

  function portalState(alt,o){o=o||{};if(typeof alt!=='number'||!isFinite(alt))return 'shut';
    return alt>=d(o.open,30)?'open':alt>=d(o.flicker,10)?'flicker':'shut';}

  function exportSite(s){var out=copy(s);out.format='krator-delve';out.version=1;return JSON.parse(JSON.stringify(out));}

  root.KDELVE={site:site,reach:reach,audit:audit,register:register,portalState:portalState,'export':exportSite,
    OPENINGS:OPENINGS,ROLES:ROLES,KEYS:KEYS,LIGHTS:LIGHTS,CELL_KINDS:CELL_KINDS,PORTAL_KEYS:PORTAL_KEYS,OPENERS:OPENERS,SITES:root.KDELVE&&root.KDELVE.SITES||{}};
})(typeof globalThis!=='undefined'?globalThis:this);
