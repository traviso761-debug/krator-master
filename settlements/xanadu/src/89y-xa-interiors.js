// ================================================================= 89y. THE INTERIORS: hollow walls, real doors, furnished rooms (2026-11-09)
// The Xanadu kit's interior set (kits/interiors/sets/xanadu.js: one item per def, the citadel's held) planned and furnished
// at every top-level placement whose def has an item, as Highlands does it (kits/highlands/src/89y-hl-furnish.js): the rooms
// from the master catalog (the generated 69d bundle: the xanadu culture through its chain, eastabyss and generic, with iziz and
// scrap), through core/furnish (KFURN: the records, core/tags) into one batch per bake; their floors, walls, stairs and entry
// flights in core/walk (KWALK). With the interiors on, the def is built with the Vernacular's hollow and auto bodies (69e,
// 69e6): a wall block or battered mass (xnWall) that matches a shell of the item is four walls, cut where the kit's doors and
// windows are, and its doors are UNLOCKED leaves into the planned rooms (core/door). ?interiors=1 turns it on (off by default:
// the roofs hide the rooms, and they cost triangles); ?furniture=0 places nothing.
//   XAF                 the placement pass (KFURN.create): XAF.buildings, XAF.placed, XAF.summary()
//   xaIxWalk()          once the world is built (the sheet: 90-xa-doors.js; Erewhon: 90b-er-build.js): every door's walk
//                       blocks into KWALK (shut = blocked) and any other block in an unlocked doorway switched off
//   window._interiors   {on, buildings, rooms, pieces, hollow, matched, planDoors}
KratorFurniture.setDetail(.5);
const XAF=KFURN.create(Object.assign(KFURN.flags(typeof XA_IX_DEFAULT!=='undefined'&&XA_IX_DEFAULT),{   // a target may have them on by default (targets/modular)

 catalog:KFURN.catalogOf(KratorFurniture),interiors:KratorInteriors,walk:KWALK,
 tags:(KTAGS.page=KTAGS.page||KTAGS.create({build:window.CITY?'erewhon':'xanadu'})),
 seed:(o,ctx,R)=>R.placed.length+1,
 draw:(rec,ctx)=>{KFURN.drawRec(XAF,rec,ctx.wealth,{detail:1,after:.5});}}));
KFURN.useBatch(XAF,KratorFurniture,KratorInteriors,{indexed:true});
VERN.interiors=XAF.interiors;
// the modular houses' roof stair huts (kits/xanadu 88p, M4): the record keeps the first hut spot the planner fits, planned as the
// hollow walls plan it ('local.', seed 0), so the hut's ladder is the planner's own
if(XAF.interiors&&typeof XMOD!=='undefined'&&XMOD.setFit)XMOD.setFit(it=>KratorInteriors.sets.instantiate(it,0,0,0,{baseY:0,register:false,seed:0,prefix:'local.'})
 .buildings.every(B=>{const R=B.report||{};return !(R.warnings||[]).length&&!(R.unreached||[]).length;}));
function xafWealth(D){const w=D.tags&&D.tags.wealth;return w==='poor'?.2:w==='rich'?.8:w==='civic'?.65:.5;}
// a top-level placement with an item in the set: its rooms planned and furnished where it stands (plain data on the group)
// THE CITADEL (2026-11-09): built by the citadel sessions (-pleasuredome, -citadel), so on Erewhon every placement inside its
// wall (CIT_POLY, targets/erewhon/87-er-layout.js: what settlements/xanadu/citadel/BLUEPRINT.md covers, the officers' and
// envoys' houses, the guard's barracks and the court temple with the palace) is built as it always was: no hollow walls, no rooms.
// The citadel sessions' OWN defs are not held (the combined rebuild, 2026-11-10): the hollow Moorish and Mughal buildings
// (xa_cit_*, kits/xanadu 78n, planned by kits/interiors/sets/xanadu-citadel.js) and both Pleasure Domes (78c/78d) take their
// rooms, furniture and walk floors here exactly as on those sessions' pages; what is held is the rest inside the wall
XAF.held=0;
const xaCitOwn=key=>/^xa_cit_|^xa_pleasure_dome/.test(key);
{const place0=VERN.place;
 VERN.place=function(sc,key,x,z,ry,o){const top=!VERN.cur;
  if(top&&XAF.interiors&&!xaCitOwn(key)&&typeof inCitadel==='function'&&inCitadel(x,z,0)){const I=VERN.interiors;VERN.interiors=null;XAF.held++;
   try{return place0.call(VERN,sc,key,x,z,ry,o);}finally{VERN.interiors=I;}}
  // the Pleasure Dome draws its own walls, openings and walk (78d): built with the Vernacular's hollow wrap off (69e would draw the
  // set item's planned walls over it: the rest rooms' windows onto the great pool were walled up), then furnished below
  let G;if(top&&key==='xa_pleasure_dome'){const I=VERN.interiors;VERN.interiors=null;try{G=place0.call(VERN,sc,key,x,z,ry,o);}finally{VERN.interiors=I;}}
  else G=place0.call(VERN,sc,key,x,z,ry,o);
  if(top&&G&&XAF.interiors&&(!o||((o.scale==null?1:o.scale))===1)){const it=KratorInteriors.sets.find(key)||(G.userData.xmod&&G.userData.xmod.interior)||null;   // a modular house (kits/xanadu 88p-88r) carries its own
   if(it&&!it.skip){const pre='xa.'+XAF.buildings.length+'.';
    // the Pleasure Dome's precinct stands XPDOME.OZ south of its lot's centre (kits/xanadu 78c): its rooms are planned there
    // and only furnished: the builder writes its own walls, floors and doors into core/walk (78d), while the item's rooms are each
    // the largest rectangle of a room (sets/xanadu.js), whose walls would cut the L-shaped rooms off (xdomeReach 72 of 78 with them)
    const dome=key==='xa_pleasure_dome',oz=dome&&typeof XPDOME!=='undefined'&&XPDOME.OZ!=null?XPDOME.OZ*((o&&o.scale!=null)?o.scale:1):0,at=oz?loc(x,z,0,oz,ry||0):[x,z];
    try{const r=XAF.interior(it,at[0],at[1],ry||0,XAF.adapter,Object.assign({baseY:(o&&o.y!=null?o.y:0),prefix:pre,seed:xafPlanSeed(it,pre)},dome?{walk:KWALK.create()}:{})).summary;
     if(it.house&&!dome)xafDecks(it,at[0],at[1],ry||0,(o&&o.y!=null?o.y:0),pre);
     G.userData.interior={rooms:r.rooms,pieces:r.pieces,residence:r.residence};Object.assign(XAF.buildings[XAF.buildings.length-1],{key,ixItem:it,interior:G.userData.interior});}
    catch(e){reportErr('interior '+key+': '+((e&&e.message)||e));}}}
  return G;};}
// the kit's own mass and flights with the interiors on: a battered block that matches a shell is drawn hollow (69e6
// vaBattered, its faces in the flat box item of its kind); a flight of steps (xnFlight) is a strip in core/walk, so a
// raised door's own stair is a way in for the reachability audit
if(XAF.interiors){
 {const w0=xnWall;xnWall=function(x,y,z,w,h,d,ry,c,kind){const k=xnBatterK(w,h,d),flat={wash:'xWashB',earth:'xEarthB',stone:'xRubB',dressed:'vStone'}[kind||'wash'];
   if(vaBattered(flat,x,y,z,w,h,d,ry,c,k))return k;return w0.apply(this,arguments);};}
 {const f0=xnFlight;xnFlight=function(x,y,z,ry,w,rise,item,c){const r=f0.apply(this,arguments);const n=Math.max(2,Math.round(rise/.17)),run=n*.34;
   const W2=(lz,ly)=>{const q=loc(x,z,0,lz,ry),v=IZDOOR._w(q[0],ly,q[1]);return[v[0],v[2],v[1]];};
   KWALK.strip({a:W2(.3,y),b:W2(-run+.05,y+rise),w:Math.max(.6,w-.1),name:'xa flight',tag:'interior:xa-flight'});return r;};}
 // the iwan (xnIwan: a solid 1 m block before the wall, its door on the block's outer face): on a building drawn hollow, the block
 // is two piers and a lintel round a passage, and the door is the hollow wall's behind it (unlocked, into the rooms), the
 // passage floored; so a manor's or a guild hall's iwan is its way in (2026-11-10: the audit found those buildings sealed)
 {const iw0=xnIwan;xnIwan=function(x,y,z,ry,w,h,d,c,o){const C=VERN.cur;if(!(C&&C.hollow&&C.ixItem))return iw0.apply(this,arguments);
   o=o||{};c=c||xC(xPick(XPAL.wash));const P=(u,v)=>loc(x,z,u,v,ry),aw=w*.78,ah=h*.86,dw=Math.min(2.2,aw*.4),dh=Math.min(3.2,ah*.5),pw=(w-dw)/2;
   for(const sg of[-1,1]){const q=P(sg*(dw/2+pw/2),d/2);vB('xWashB',q[0],y,q[1],pw,h,d,ry,c);}
   {const q=P(0,d/2);vB('xWashB',q[0],y+dh,q[1],dw,h-dh,d,ry,c);}
   const a=P(0,d+.02);kput(o.mosaic===false?'xArchW':'xArchM',[a[0],y,a[1]],qEuler(0,ry,0),[aw,ah,.14],o.mosaic===false?c:null);
   const b=P(0,d+.05);xvFr(b[0],y+ah+.05,b[1],w-.4,Math.max(.5,(h-ah)*.55),.12,ry);
   const f=P(0,d/2);vB('xPaint',f[0],y+h,f[1],w+.2,.14,d+.2,ry,xC(XPAL.white));
   xnDoorway(x,y,z,ry,dw,dh,{});const fr=P(0,d);vaThreshold(fr[0],y,fr[1],ry,dw,d+.2);};}
 xnDoorway=vaWrapDoorway(xnDoorway);xnPane=vaWrapPane(xnPane,{stained:'xStainedB',frosted:'xFrostedB'});xnRoom=vaWrapRoom(xnRoom);}
// the batch becomes meshes with each bake (the furniture TEXTURED, 2026-11-10: the detail map's hook from the bundle, tex=True,
// then the sRGB one chained after it) (the sheet bakes once; Erewhon chunk by chunk, each chunk's pieces into its group)
{const bake0=kbake;kbake=function(sc){if(XAF.interiors&&XAF.batch){const g=XAF.batch.flush(sc);g.userData.probeSkip=false;g.children.forEach(m=>{const prev=m.material.onBeforeCompile;m.material.onBeforeCompile=prev&&prev!==KFURN.srgbHook?function(sh){prev.call(this,sh);KFURN.srgbHook(sh);}:KFURN.srgbHook;});}return bake0.apply(this,arguments);};}
function xaIxWalk(){if(!XAF.interiors)return 0;KDOOR.walk(KWALK);window._doorwaysCleared=KDOOR.clearDoorways(KWALK);
 const S=XAF.summary();window._interiors={on:true,buildings:XAF.buildings.length,rooms:XAF.buildings.reduce((a,b)=>a+((b.interior&&b.interior.rooms)||0),0),
  pieces:S.interiorPieces,held:XAF.held,hollow:VHOLLOW.bodies,matched:VAUTO.matched,planDoors:(VAUTO.planDoors==null?0:VAUTO.planDoors)};return KDOOR.list.length;}
// the cutaway's units (core/host 99-host-cutaway, X; 2026-11-09): every furnished top-level building, its storeys from its set
// item (the bodies' levels and the explicit rooms' floors, one storey per distinct floor more than a metre apart)
/* a modular house's decks into core/walk (kits/xanadu 88p, M4), placed as the sets place the item (48b xf): each balcony's deck
   at its storey's floor, through the balcony door the planner does not draw (the wall's blocks at it are switched off), and a
   planned stair hut's roof deck at the hut's floor, through the hut's door onto it */
function xafDecks(it,x,z,ry,y0,pre){if(typeof KWALK==='undefined')return;const c=Math.cos(ry),s=Math.sin(ry),xf=p=>[x+p[0]*c+p[1]*s,z-p[0]*s+p[1]*c];
 const deck=(r,y,name)=>KWALK.poly({pts:[[r[0],r[2]],[r[1],r[2]],[r[1],r[3]],[r[0],r[3]]].map(p=>{const q=xf(p);return[q[0],q[1],y0+y];}),name,tag:wt});
 const wt='built:'+pre+it.key;   /* the house's own walls (49b: the walk tag 'built:'+its id); a piece of furniture is never moved */
 /* the door's way through: every block within a door's half-width of its centre, from .9 m in to .3 m out, switched off */
 const open=(at,ry2,y)=>{const n=[Math.sin(ry2),Math.cos(ry2)],t=[n[1],-n[0]];
  for(const k of[-.9,-.6,-.3,0,.3])for(const l of[-.4,-.2,0,.2,.4]){const q=xf([at[0]+n[0]*k+t[0]*l,at[1]+n[1]*k+t[1]*l]);
   for(let g=0;g<6;g++){const b=KWALK.blocked(q[0],y0+y+.05,q[1],.2,1.7);if(!b||b.tag!==wt)break;KWALK.setBlock(b,false);}}};
 for(const b of it.balconies||[]){if(!b.deck)continue;deck(b.deck,b.y,'balcony '+b.slot);open(b.at,0,b.y);}
 const h=it.hut;if(h&&!h.closed&&it.roofDeck){deck(it.roofDeck.rect,it.roofDeck.y,'roof deck');open(h.door,h.ry,h.y);}}
/* the hollow walls (69e vnIxStructure) plan an item once under the prefix 'local.'; the planner seeds its stair choice from the
   planned body's id (kits/interiors 46-planner: IX.hash(id)^seed), so a furnishing plan under 'xa.<n>.' put the stair (and the
   rooms split round it) elsewhere than the walls drawn: three houses in four of the modular set. This seed cancels the prefix
   for the item's one multi-storey body (none with stairs: 0, as before); the rest is float ties at odd turns (a few in a hundred) */
function xafPlanSeed(it,pre){const B=it&&it.bodies;if(!B)return 0;let id=null;
 for(let i=0;i<B.length;i++){const L=B[i].levels;if(!(typeof L==="number"?L>1:L&&L.length>1))continue;if(id!=null)return 0;id=B[i].id||('b'+i);}
 if(id==null)return 0;const h=KratorInteriors.hash;return (h(pre+it.key+'.'+id)^h('local.'+it.key+'.'+id))>>>0;}
function xafUnits(F,defs){const U=[];for(const B of F.buildings){const it=B.ixItem||KratorInteriors.sets.find(B.key);if(!it||it.skip||!B.interior)continue;
 const ys=[];for(const b of it.bodies||[]){let y=(b.y==null?0:b.y);for(const l of(Array.isArray(b.levels)?b.levels:Array.from({length:(b.levels==null?1:b.levels)},()=>({h:3})))){ys.push([y,(l.h==null?3:l.h)]);y+=(l.h==null?3:l.h);}}
 for(const r of it.rooms||[])ys.push([(r.y==null?0:r.y),Math.min((r.h==null?3:r.h),4.8)]);ys.sort((a,b)=>a[0]-b[0]);
 const lv=[];for(const [y,h] of ys)if(!lv.length||y-lv[lv.length-1].y0>1){lv.push({y:((B.baseY==null?0:B.baseY))+y,y0:y,h,name:lv.length?'storey '+(lv.length+1):'ground'});}
 const D=defs[B.key];U.push({id:'ix.'+U.length,name:(D&&D.name)||B.key,x:B.x,z:B.z,ry:B.ry,w:(D&&(D.fw||D.w))||20,d:(D&&(D.fd||D.d))||20,levels:lv.map(L=>({y:L.y,h:L.h,name:L.name}))});}
 return U;}
