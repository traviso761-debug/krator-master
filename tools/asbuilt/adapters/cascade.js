// tools/asbuilt/adapters/cascade.js: Cascade (kits/cascade, dist/cascade.html), the hydropower arcology in three states (AV.SITES:
// refurbished at the origin, intact at (-900, -700), ruined at (900, -700)). Each site's plan has fourteen decks, each a storey
// of kits/ancients-interiors' plates (41-av-plans.js AV.storey): rooms {id, kind, label, poly, y, h, doors [{at, w, to}]} in the
// site's frame (world = S.x + x, S.y + y, S.z + z; not turned), a door's `to` a corridor's id or 'street'. The records come from
// AV.ensureRecords(state) (only the refurbished one at load: the trigger asks for the other two); the pieces are each deck's
// furnished rooms' placements (site frame). The decks are drawn on demand (AV.drawDeck: slabs, partitions with their door gaps,
// stairs; furniture probeSkip): the trigger draws every deck of every state into the scene, ceilings on.
(function(){'use strict';
const R3=v=>Math.round(v*1000)/1000;let ROOMS=null,UNITS=null,DONE=false;const PIECES={};
const OUT=/court|deck_open|terrace|roof|yard|garden|plaza|balcony|spillway|street/i,STAIR=/stair|lift|shaft|ramp|ladder|flight|core/i;
const NAMES={refurbished:'Cascade, refurbished',intact:'Cascade, intact',ruined:'Cascade, the post-Cataclysm ruin'};
function trigger(){if(DONE)return;DONE=true;
 Object.keys(AV.SITES).forEach(sk=>{try{AV.ensureRecords(sk);const P=AV.SITES[sk].plan;
  P.decks.forEach(dk=>{try{const g=AV.drawDeck(sk,dk.k,false);if(g){if(!g.parent)scene.add(g);g.visible=true;g.name='asbuilt:'+g.name;}}catch(e){console.warn('asbuilt cascade',sk,dk.k,e);}});}
  catch(e){console.warn('asbuilt cascade',sk,e);}});
 scene.updateMatrixWorld(true);}
function build(){if(ROOMS)return;trigger();ROOMS=[];UNITS=[];
 Object.keys(AV.SITES).forEach(sk=>{const S=AV.SITES[sk],RS=AV.IX.recordsByState[sk];if(!RS)return;const mine=[],byId={};
  Object.keys(RS.byDeck).forEach(k=>{const E=RS.byDeck[k],st=E.storey;
   (st.rooms||[]).forEach(r=>{if(!r.poly||r.poly.length<3)return;const P=r.poly.map(q=>[R3(S.x+q[0]),R3(S.z+q[1])]);
    let a=0;for(let i=0,j=P.length-1;i<P.length;j=i++)a+=(P[j][0]+P[i][0])*(P[j][1]-P[i][1]);
    const corr=r.kind==='corridor'||r.kind==='core';
    const room={id:sk+':'+r.id,name:r.label||r.kind||'room',use:r.kind,building:sk,unit:sk,drawn:true,y:R3(S.y+(r.y!=null?r.y:st.y)),h:R3(r.h||st.h||3),
     poly:P,circle:null,box:null,doors:[],area:R3(Math.abs(a)/2),furnish:!corr&&r.furnish!==false&&!(sk==='ruined'&&+k>=9),outdoor:OUT.test(r.kind||''),roof:false,
     stair:STAIR.test(r.kind||'')&&r.kind!=='core'?true:false,sheet:'',storey:+k,tier:null,_r:r};
    mine.push(room);byId[r.id]=room;});
   ((E.furnished||{}).rooms||[]).forEach(rm=>{const id=sk+':'+(rm.R&&rm.R.id);PIECES[id]=(PIECES[id]||[]).concat((rm.placements||[]).map(p=>({key:p.key,x:R3(S.x+p.x),y:R3(S.y+p.y),z:R3(S.z+p.z),ry:p.ry||0})));});});
  mine.forEach(room=>{const r=room._r;room.doors=(r.doors||[]).map((d,j)=>{const t=d.to&&d.to!=='street'?byId[d.to]:null;
   return {id:room.id+'>'+(t?String(d.to).split('.').pop():'out')+(j?'#'+j:''),x:R3(S.x+d.at[0]),z:R3(S.z+d.at[1]),w:d.w,to:t?t.id:'outside',out:!t};});
   if(!room.furnish)PIECES[room.id]=PIECES[room.id]||null;else PIECES[room.id]=PIECES[room.id]||[];delete room._r;});
  if(!mine.length)return;ROOMS.push(...mine);
  let x0=1e9,x1=-1e9,z0=1e9,z1=-1e9;const ys=[];mine.forEach(r=>{r.poly.forEach(([x,z])=>{x0=Math.min(x0,x);x1=Math.max(x1,x);z0=Math.min(z0,z);z1=Math.max(z1,z);});ys.push(r.y);});
  ys.sort((a,b)=>a-b);const lv=[];ys.forEach(y=>{if(!lv.length||y-lv[lv.length-1]>1)lv.push(y);});
  UNITS.push({id:sk,name:NAMES[sk]||sk,rect:{x0:x0-4,x1:x1+4,z0:z0-4,z1:z1+4},levels:lv.map((y,j)=>({y,name:'deck '+(j+1)}))});});}
window.ASBUILT_ADAPTER={name:'Cascade (the hydropower arcology)',
 units(){build();return UNITS;},rooms(){build();return ROOMS;},pieces(id){build();return PIECES[id]||null;},
 shouldFurnish(r){return r.furnish&&!r.outdoor&&!r.stair;},showFloor(){},prepare(){return null;},
 label(o){let p=o;while(p&&!p.name)p=p.parent;const m=Array.isArray(o.material)?o.material[0]:o.material;return (o.name||(m&&m.name)||'mesh')+(p&&p!==o?' in '+p.name:'');},
 classify(o,f){if(f.probeSkip||f.furniture||f.decor||f.people||f.biome||f.lodCopy)return null;if(f.isGround||f.terrain)return 'ground';
  let p=o;while(p){if(/^asbuilt:/.test(p.name||''))return 'shell';p=p.parent;}
  const m=Array.isArray(o.material)?o.material[0]:o.material;if(m&&(m.type==='MeshBasicMaterial'||m.type==='SpriteMaterial'||m.type==='PointsMaterial'))return null;return 'arch';},
 snapKeep(o,f){return !(f.people||f.biome||f.lodCopy)&&(!f.probeSkip||!!f.furniture||!!f.decor);}};
})();
