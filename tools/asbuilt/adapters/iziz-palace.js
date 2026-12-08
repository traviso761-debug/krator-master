// tools/asbuilt/adapters/iziz-palace.js: the Iziz palace (settlements/iziz, target palace: dist/iziz-palace.html). Its rooms are the
// layout's spaces (targets/palace/78q-palace-layout.js: IZPAL_SITE.L.buildings[].storeys[].spaces), planned on the grid in the
// page's (u, v) frame (u from the gate inward, v across, h from the mesa top: IZPAL_SITE.FR.P(u, v) -> world [x, z], FR.Y(h) -> y)
// and kept after load. A corridor is the cells no room took: one record per floor rect of it. Doors: dir 'u' is a wall on the
// line u = line, t along v ('v' the other way); from/to index the storey's spaces, -2 the outside; a portal carries its own at.
// The pieces are the catalog's records in core/tags, children of each room's record (95p: s.recId). The walls are the kit's
// baked InstancedMeshes (30-kit.js KIT.meshes): no group per room; the furniture is the group 'palace-furniture'.
(function(){'use strict';
const R3=v=>Math.round(v*1000)/1000;let ROOMS=null,UNITS=null;const PIECES={};
const OUT=/court|garden|terrace|yard|roof|parade|precinct|cloister/i;
function build(){if(ROOMS)return;ROOMS=[];UNITS=[];const S=IZPAL_SITE,FR=S.FR,L=S.L;
 const P=(u,v)=>{const q=FR.P(u,v);return [R3(q[0]),R3(q[1])];},polyOf=q=>[P(q.u0,q.v0),P(q.u1,q.v0),P(q.u1,q.v1),P(q.u0,q.v1)];
 const inQ=(q,u,v)=>u>=q.u0-.05&&u<=q.u1+.05&&v>=q.v0-.05&&v<=q.v1+.05;
 L.buildings.forEach(B=>{const mine=[];
  B.storeys.forEach(St=>{const y=R3(FR.Y(St.y));
   // each space's records: a room is its rect; a corridor each of its floor rects
   // the floor a space owns is its cells (s.rects: a room's rect is its plan before a later room took cells of it)
   // a room under a void rises through it piece by piece (78r: s.ceil, each a rect with its own ceiling y; s.ceilY is only the
   // highest): a space with ceiling pieces is recorded as those pieces, each at its own height
   const recs=St.spaces.map(s=>{if(s.gone||s.void)return [];const corr=s.kind==='corridor',cq=(s.ceil&&s.ceil.length)?s.ceil.map(c=>Object.assign({},c.q,{cy:c.y})):null;
    const qs=cq||((s.rects&&s.rects.length)?s.rects:(s.rect?[s.rect]:[]));
    return qs.map((q,i)=>{const h=R3(q.cy!=null?q.cy-St.y:(s.ceilY!=null?s.ceilY-St.y:St.h));return {id:B.id+':'+s.id+(qs.length>1?'#'+i:''),q,s,i,room:{id:B.id+':'+s.id+(qs.length>1?'#'+i:''),name:corr?'corridor':(s.name||s.kind),
     use:s.kind,building:B.id,unit:B.id,drawn:true,y,h,poly:polyOf(q),circle:null,box:null,doors:[],area:R3((q.u1-q.u0)*(q.v1-q.v0)),
     furnish:!corr&&!s.open,outdoor:OUT.test(s.kind||''),roof:false,stair:!!s.stair,sheet:St.sheet||'',storey:St.id,tier:null}};});});
   const find=(k,u,v)=>{const L2=recs[k]||[];return L2.find(r=>inQ(r.q,u,v))||L2[0];};
   recs.forEach((L2,k)=>L2.forEach(r=>{const s=r.s;
    (s.doors||[]).forEach((d,j)=>{let u,v;if(d.at){u=d.at[0];v=d.at[1];}else{const t=(d.t0+d.t1)/2;if(d.dir==='u'){u=d.line;v=t;}else{v=d.line;u=t;}}
     if(L2.length>1&&!inQ(r.q,u,v))return;   // a corridor's door belongs to the rect it is on
     const o=d.from===k?d.to:d.from,out=o==null||o<0,t=out?null:find(o,u,v),[x,z]=P(u,v);
     r.room.doors.push({id:r.id+'>'+(out?'out':(t?t.id.split(':').pop():'?'))+(j?'#'+j:''),x,z,w:d.w,to:out?'outside':(t?t.id:'outside'),out:out||!t});});
    // the space's pieces (its record's children), each given to the cell rect that holds it (the first rect when none does)
    let pz=null;if(typeof KTAGS!=='undefined'&&KTAGS.page&&s.recId){
     try{pz=(KTAGS.page.query({'class':'furniture',parent:s.recId})||[]).map(p=>({key:p.key,x:R3(p.at[0]),y:R3(p.at[1]),z:R3(p.at[2]),ry:p.ry||0}));}catch(e){pz=null;}}
    if(pz&&L2.length>1){const inP=(P,x,z)=>{let c=false;for(let i=0,j=P.length-1;i<P.length;j=i++){const a=P[i],b=P[j];if((a[1]>z)!==(b[1]>z)&&x<(b[0]-a[0])*(z-a[1])/(b[1]-a[1])+a[0])c=!c;}return c;};
     pz=pz.filter(p=>{const h=L2.find(q=>inP(q.room.poly,p.x,p.z));return h?h===r:r.i===0;});}
    PIECES[r.id]=pz;mine.push(r.room);}));});
  if(!mine.length)return;ROOMS.push(...mine);
  let x0=1e9,x1=-1e9,z0=1e9,z1=-1e9;mine.forEach(r=>r.poly.forEach(([x,z])=>{x0=Math.min(x0,x);x1=Math.max(x1,x);z0=Math.min(z0,z);z1=Math.max(z1,z);}));
  UNITS.push({id:B.id,name:B.name||B.id,rect:{x0:x0-4,x1:x1+4,z0:z0-4,z1:z1+4},levels:B.storeys.map(St=>({y:R3(FR.Y(St.y)),name:St.name||St.id}))});});}
const isFurn=(o,f)=>{if(f.interiors||f.furniture)return true;let p=o;while(p){if(p.name==='palace-furniture'||/^furniture/i.test((p.userData&&p.userData.inspectLabel)||''))return true;p=p.parent;}return false;};
window.ASBUILT_ADAPTER={name:'The Iziz palace (the House\'s palace on the mesa)',
 units(){build();return UNITS;},rooms(){build();return ROOMS;},pieces(id){build();return PIECES[id]||null;},
 shouldFurnish(r){return r.furnish&&!r.outdoor&&!r.stair;},showFloor(){},prepare(){return null;},
 label(o){const m=Array.isArray(o.material)?o.material[0]:o.material;return o.name||(m&&m.name)||'mesh';},
 classify(o,f){if(f.probeSkip||f.people||f.biome)return null;if(isFurn(o,f))return null;
  const m=Array.isArray(o.material)?o.material[0]:o.material;if(m&&(m.type==='MeshBasicMaterial'||m.type==='SpriteMaterial'))return null;return 'arch';},
 snapKeep(o,f){return !f.probeSkip||isFurn(o,f);}};
})();
