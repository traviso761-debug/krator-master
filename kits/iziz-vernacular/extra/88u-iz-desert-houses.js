/* ================================================================= IZIZ VERNACULAR: the desert tier, drawer and defs (88u)
   [draw]. izdDraw(H) turns an IZDMOD record (88s) into an Izani desert house with the parts of 88t: per cell a plinth, a
   hollow body (69e vnBody: four walls cut round its doors and windows, the planned rooms behind them), its roof (a flat or
   walked roof behind a parapet, a barrel vault, a dome, a copper dome on a drum, a frond roof), its openings and roof tops;
   then the shade on the street face, the back yard with its annexes, the dress, and the interior's structure
   (vnIxStructure, keyed 'vern_dz_<wealth>_<frame>_<site>_<occupant>@<seed>').
   Registers VERN.def keys vern_dz_poor, vern_dz_middle, vern_dz_rich (nv 12; o: {v, site, occupant, kind, place,
   abandoned, water, weighyard, seed, house}). PLAN-DESERT.md step D2. */

const IZDMOD_FIT=(function(){
 let wired=false;
 return function(){
  if(wired||typeof IZDMOD==='undefined'||typeof KratorInteriors==='undefined')return;
  wired=true;
  const S=KratorInteriors.sets;
  IZDMOD.setFit(function(it){
   const inst=S.instantiate(it,0,0,0,{baseY:0,register:false,seed:0,prefix:'fit.'});
   return inst.buildings.every(function(B){const r=B.report||{};
    return!(r.warnings&&r.warnings.length)&&!(r.unreached&&r.unreached.length)&&!(r.dropped&&r.dropped.length);});
  });
 };
})();

function izdColors(H){
 const W=IZD_WALL[H.style.wall]||IZD_WALL.wall_mudbrick;
 const wall=vC(vPick(W.hex));
 return{
  wall,plinth:wall.clone().multiplyScalar(.78),
  roof:vC(vPick([0xc09a72,0xb89068,0xc8a47c])),
  /* timber and door leaves stay light: the wood's library map is dark, and a dark tint on it read as a black void (Travis, 2026-12-09) */
  wood:vC(vPick([0xb08a60,0xa07c56,0xbc946a])),
  leaf:vC(H.wealth==='poor'?0xc09c70:H.wealth==='rich'?0xa87648:0xb4885a),
  ochre:vC(vPick([0xd0632a,0xc85a24,0xd8702e])),
  ashlar:vC(vPick([0xc07250,0xb86a4a])),
  cloth:vC(vPick([0x3a2e26,0x4a3a2e])),
  awn:vC(vPick([0xd8702e,0xe08a3a])),
  trim:vC(H.wealth==='rich'?0x3f8a84:vPick([0xa07c56,0x3f8a84])),
  pave:vC(0xd8cdb8),jar:vC(0x9a5a38),reed:vC(0xb8a070),salt:vC(0xeee8dc),hide:vC(0xb89a74),
  chitin:vC(0x6a7a3a),eye:vC(0x1a1a12),palm:vC(vPick([0x9a8a5a,0x8e7e50]))
 };
}

/* the parapet over a cell's free edges: plain, the Izani step (merlons stepped in two), or the same in ashlar */
function izdParapet(H,c,O,top,col){
 const p=H.slots.cornice;if(!p)return;
 const E=H._edges||(H._edges=IZDMOD.cellEdges(H)),ashlar=p==='cornice_ashlarstep',item=ashlar?'dzBAshlar':'dzBMud',cc=ashlar?col.ashlar:col.wall;
 const ph=p==='cornice_plain'?.4:.55,t=.28;
 const segs={S:[O.x,O.z1-t/2,O.w,0],N:[O.x,O.z0+t/2,O.w,0],E:[O.x1-t/2,O.z,O.l,1],W:[O.x0+t/2,O.z,O.l,1]};
 const failing=H.style.wear==='failing';
 for(const e of['S','N','E','W']){if(E[c.id][e].shared)continue;const[x,z,L,side]=segs[e];
  vB(item,x,top,z,side?t:L,ph,side?L:t,0,cc);
  if(p==='cornice_plain')continue;
  /* the Izani step: a merlon every 0.9 m, stepped (a wide block under a narrow one) */
  const n=Math.max(1,Math.floor(L/.9));
  for(let i=0;i<n;i++){if(failing&&i%3===1)continue;const u=-L/2+L*(i+.5)/n,mx=side?x:x+u,mz=side?z+u:z;
   vB(item,mx,top+ph,mz,side?t:.42,.22,side?.42:t,0,cc);vB(item,mx,top+ph+.22,mz,side?t:.22,.2,side?.22:t,0,cc);}
 }
}

/* a cell's roof; returns the height its top reaches (the roof tops stand on the wall top, not the vault's crown) */
function izdRoof(H,c,O,top,col){
 const id=H.slots[c.id+'.roof'],W=IZD_WALL[H.slots[c.id+'.wall']]||IZD_WALL.wall_mudbrick;
 if(id==='roof_flat'||id==='roof_terrace'){
  vB('dzBMud',O.x,top-.05,O.z,O.w,.3,O.l,0,col.roof);
  if(id==='roof_flat'){for(const s of[-.3,.3]){const q=[O.x+s*O.w,O.z1+.25];vB('dzBPalmwood',q[0],top-.05,q[1],.14,.12,.7,0,col.wood);}}
  izdParapet(H,c,O,top+.25,col);return top+.25;
 }
 if(id==='roof_frond'){
  for(const sx of[-1,1])for(const sz of[-1,1])vPst('dzPPalmwood',O.x+sx*(O.w/2-.08),0,O.z+sz*(O.l/2-.08),.08,top+.1,col.wood);
  vB('dzBPalm',O.x,top,O.z,O.w+.6,.22,O.l+.7,0,col.palm);
  for(let i=0;i<4;i++)vB('dzBPalmwood',O.x-O.w/2+O.w*(i+.5)/4,top-.08,O.z,.1,.1,O.l+.5,0,col.wood);
  return top+.22;
 }
 if(c.id===H._down&&(id==='roof_vault'||id==='roof_dome'))return izdFallen(H,c,O,top,col,W,id);
 if(id==='roof_vault'){
  const alongZ=c.axis!=="x",span=alongZ?O.w:O.l,len=alongZ?O.l:O.w,rise=Math.round(Math.min(span*.32,1.4)*100)/100;
  const q=alongZ?null:qEuler(0,Math.PI/2,0);
  kput(W.v,[O.x,top,O.z],q,[span/2,rise,len],col.roof);
  for(const s of[-1,1]){const p=alongZ?[O.x,top,O.z+s*len/2]:[O.x+s*len/2,top,O.z];kput(W.e,p,alongZ?null:qEuler(0,Math.PI/2,0),[span/2,rise,1],col.wall);}
  izdParapet(H,c,O,top,col);return top;
 }
 if(id==='roof_dome'||id==='roof_copperdome'){
  const r=Math.round((Math.min(O.w,O.l)/2-.05)*100)/100;
  vB('dzBMud',O.x,top,O.z,O.w,.3,O.l,0,col.wall);
  if(id==='roof_copperdome'){
   kput('dzRBrick',[O.x,top+.3,O.z],null,[r*.82,1.0,r*.82],col.wall);
   kput('vDomeC',[O.x,top+1.3,O.z],null,[r*.84,r*.95,r*.84],vC(0xffffff));
   vBall('vFinial',O.x,top+1.3+r*.95+.15,O.z,.18);
  }else kput(W.d,[O.x,top+.3,O.z],null,[r,r*.82,r],col.roof);
  izdParapet(H,c,O,top+.3,col);return top+.3;
 }
 return top;
}

/* a fallen roof (IZDMOD.collapsed: a failing house on an abandoned site): the vault's end lunettes and a stub of it still on
   one end wall, or a dome's ring with no dome; the room below full of the roof's mudbrick lying on its floor, the heap's pieces
   touching each other and the walls (core/ruins watches the house: targets/desert/91u) */
function izdFallen(H,c,O,top,col,W,id){
 const t=O.t,iw=O.w-2*t,il=O.l-2*t,y0=H.frame.plinth;
 if(id==='roof_vault'){
  const alongZ=c.axis!=="x",span=alongZ?O.w:O.l,len=alongZ?O.l:O.w,rise=Math.round(Math.min(span*.32,1.4)*100)/100,stub=Math.round(len*.28*100)/100;
  const q=alongZ?null:qEuler(0,Math.PI/2,0),e=-1;   /* the stub hangs from the back end wall */
  kput(W.v,alongZ?[O.x,top,O.z+e*(len-stub)/2]:[O.x+e*(len-stub)/2,top,O.z],q,[span/2,rise,stub],col.roof);
  for(const s of[-1,1]){const p=alongZ?[O.x,top,O.z+s*len/2]:[O.x+s*len/2,top,O.z];kput(W.e,p,alongZ?null:qEuler(0,Math.PI/2,0),[span/2,rise,1],col.wall);}
 }else{
  for(const s of[-1,1]){vB('dzBMud',O.x,top,O.z+s*(O.l/2-.25),O.w,.3,.5,0,col.wall);vB('dzBMud',O.x+s*(O.w/2-.25),top,O.z,.5,.3,O.l-1,0,col.wall);}
 }
 /* the heap: a 3 x 3 spread of broken courses on the floor, the middle piece with one more on it */
 const nx=3,nz=3,gx=(iw-1.0)/(nx-1),gz=(il-1.0)/(nz-1);
 for(let i=0;i<nx;i++)for(let j=0;j<nz;j++){const rr=(lo,hi,k)=>KMODHOUSE.rng(H.seed,'fall.'+c.id+'.'+i+'.'+j+'.'+(k|0),lo,hi);   /* each piece from its own hash, not the draw count */
  const x=O.x-iw/2+.5+i*gx,z=O.z-il/2+.5+j*gz,w=Math.min(gx+.25,rr(.8,1.1,1)),d=Math.min(gz+.25,rr(.8,1.1,2)),h=rr(.22,.42,3)+(i===1&&j===1?.2:0);
  vB('dzBMud',x,y0,z,w,h,d,rr(-.4,.4,4),col.wall);
  if(i===1&&j===1)vB('dzBMud',x+.1,y0+h,z-.1,w*.7,rr(.2,.3,5),d*.6,rr(-.6,.6,6),col.roof);}
 izdParapet(H,c,O,id==='roof_dome'?top+.3:top,col);
 return id==='roof_dome'?top+.3:top;
}

function izdDraw(H){
 reseed(8751+((H.seed>>>0)%11));
 const F=H.frame,col=izdColors(H),E=H._edges=IZDMOD.cellEdges(H);
 H._down=IZDMOD.collapsed(H);
 const outs={};for(const c of F.cells)outs[c.id]=IZDMOD.cellOuter(H,c);
 let x0=1e9,x1=-1e9,z0=1e9,z1=-1e9,hMax=0;
 for(const c of F.cells){const O=outs[c.id];x0=Math.min(x0,O.x0);x1=Math.max(x1,O.x1);z0=Math.min(z0,O.z0);z1=Math.max(z1,O.z1);hMax=Math.max(hMax,c.h*c.storeys);}
 vnReg('Izani desert house ('+H.wealth+', '+F.kind+', '+F.occupant+')',(x0+x1)/2,(z0+z1)/2,Math.max(x1-x0,z1-z0)*.62+1,F.plinth+hMax+4,{
  wealth:H.wealth,lit:!!H.style.lit,type:H.interior?H.interior.types:['single-family dwelling']});

 /* 1. the ledge's rock behind the cells */
 if(F.kind==='ledge'){const cut=Math.max.apply(null,F.cells.map(c=>c.cut));
  vB('dzBSand',(x0+x1)/2,0,z0-cut/2-.6,x1-x0+2.4,hMax+2.6,cut+1.2,0,vC(0xa85a40));
  vB('dzBSand',(x0+x1)/2,hMax+2.6,z0-cut/2-1.2,x1-x0+3.4,1.6,cut+2.4,0,vC(0x9a5038));}

 /* 2. each cell: plinth, hollow body, roof */
 const tops={};
 for(const c of F.cells){
  const O=outs[c.id],W=IZD_WALL[H.slots[c.id+'.wall']]||IZD_WALL.wall_mudbrick,hh=c.h*c.storeys;
  vB('dzBSand',O.x,0,O.z,O.w,F.plinth,O.l,0,col.plinth);
  const dasri=H.slots[c.id+'.wall']==='wall_dasri';
  const cc=H.slots[c.id+'.wall']==='wall_ashlar'?col.ashlar:H.slots[c.id+'.wall']==='wall_frond'?col.palm:col.wall;
  vnBody(W.b,O.x,F.plinth,O.z,O.w,hh,O.l,0,cc,{t:O.t,k:dasri?.04:0,floor:'dzBMud',floorC:col.pave});
  if(dasri){for(let k=1;k<=Math.floor(hh/.9);k++){const y=F.plinth+k*.9-.05;
   for(const e of['S','N','E','W']){if(E[c.id][e].shared)continue;const f=1-.04*k*.9/hh,ns=e==='S'||e==='N';
    /* the course runs round the face's openings below their heads (the as-built probe met a course across a door) */
    const L=ns?O.w*f:O.l*f,c0=ns?O.x:O.z,cuts=[];
    for(let j=0;j<E[c.id][e].n;j++){const id=H.slots[c.id+'.'+e+'.'+j];if(!id)continue;const q=izdSlotPoint(H,c,e,j),u=ns?q.x:q.z;
     if(id==='door_iwan'){if(y<F.plinth+c.h)cuts.push([u-Math.max(1.2,c.w-2*O.t-.4)/2-.1,u+Math.max(1.2,c.w-2*O.t-.4)/2+.1]);}
     else if(y<F.plinth+2.4)cuts.push([u-.7,u+.7]);}
    if(c.via&&e===c.open&&y<F.plinth+2.4){const q=izdSlotPoint(H,c,c.open,0),u=ns?q.x:q.z;cuts.push([u-.7,u+.7]);}
    cuts.sort((a,b)=>a[0]-b[0]);let a0=c0-L/2;const runs=[];
    for(const ct of cuts){if(ct[0]>a0)runs.push([a0,Math.min(ct[0],c0+L/2)]);a0=Math.max(a0,ct[1]);}
    if(a0<c0+L/2)runs.push([a0,c0+L/2]);
    const off=(ns?(e==='S'?O.z1:O.z0):(e==='E'?O.x1:O.x0))+(e==='S'||e==='E'?-1:1)*(.04*(ns?O.l:O.w)/2)*(k*.9/hh)+(e==='S'||e==='E'?.03:-.03);
    for(const r of runs){const len=r[1]-r[0];if(len<.15)continue;const m=(r[0]+r[1])/2;
     if(ns)vB('dzBBrick',m,y,off,len,.07,.08,0,col.plinth);else vB('dzBBrick',off,y,m,.08,.07,len,0,col.plinth);}}}}
  tops[c.id]=F.plinth+hh;
  izdRoof(H,c,O,F.plinth+hh,col);
 }

 /* 3. the openings: every slot <cell>.<edge>.<n>; a tower's shaft takes a window on each storey above the first */
 let door0=null;
 for(const c of F.cells){const O=outs[c.id];
  for(const e of['S','N','E','W']){const ed=E[c.id][e];
   for(let i=0;i<ed.n;i++){const k=c.id+'.'+e+'.'+i,id=H.slots[k];if(!id)continue;const fn=IZD_DRAW[id];
    const p=izdSlotPoint(H,c,e,i),ctx={H,col,c,O,e,p,y:F.plinth,h:c.h,slot:k};
    if(fn)fn(ctx);
    if(c.id==='c0'&&e==='S'&&IZDMOD.PARTS[id].slot==='door')door0=p;
    if(c.shaft&&IZDMOD.PARTS[id].slot!=='door')for(let s=1;s<c.storeys;s++){const f=IZD_DRAW[id==='win_blank'?'win_vent':id];if(f)f(Object.assign({},ctx,{y:F.plinth+s*c.h}));}
   }}
  /* a hall that opens through another cell's wall: the same door in that cell's face */
  if(c.via){const v=F.cells.find(d=>d.id===c.via),Ov=outs[v.id],p=izdSlotPoint(H,c,c.open,0);
   const opp={S:'N',N:'S',E:'W',W:'E'}[c.open],face=opp==='S'?Ov.z1:opp==='N'?Ov.z0:opp==='E'?Ov.x1:Ov.x0;
   const q=opp==='S'||opp==='N'?{x:p.x,z:face,ry:opp==='S'?0:Math.PI}:{x:face,z:p.z,ry:opp==='E'?Math.PI/2:-Math.PI/2};
   IZD_DRAW.door_framed({H,col,c:v,O:Ov,e:opp,p:q,y:F.plinth,h:v.h});}
 }

 /* 4. roof tops */
 for(const k of Object.keys(H.slots).sort()){const m=/^(c\d+)\.top\.\d$/.exec(k);if(!m)continue;
  const c=F.cells.find(d=>d.id===m[1]),fn=IZD_DRAW[H.slots[k]];
  if(c&&fn)fn({H,col,c,O:outs[c.id],top:tops[c.id],tall:!!c.shaft});}

 /* 5. the shade on the street face: across the cells whose fronts stand on the street line */
 const sh=H.slots['shade.0'];
 if(sh){const P=IZDMOD.PARTS[sh];
  if(F.kind==='court'){const C=F.court,zc=C.z-C.l/2,iw=F.cells.find(c=>c.iwan);
   const n=Math.max(2,Math.round(C.w/2.4));
   for(let i=0;i<=n;i++){const x=C.x-C.w/2+.3+(C.w-.6)*i/n;if(iw&&Math.abs(x-iw.x)<iw.w/2+.2)continue;
    vB(sh==='shade_arcade'?'dzBAshlar':'dzPPalmwood',x,F.plinth,zc+P.proj-.2,.4,2.8,.4,0,sh==='shade_arcade'?col.ashlar:col.wood);}
   vB(sh==='shade_arcade'?'dzBAshlar':'dzBReed',C.x,F.plinth+2.8,zc+P.proj/2,C.w-.4,.25,P.proj,0,sh==='shade_arcade'?col.ashlar:col.reed);
  }else{
   const front=F.cells.filter(c=>Math.abs(outs[c.id].z1-z1)<.05);
   const fx0=Math.min.apply(null,front.map(c=>outs[c.id].x0)),fx1=Math.max.apply(null,front.map(c=>outs[c.id].x1)),fw=fx1-fx0,fx=(fx0+fx1)/2;
   const y=F.plinth+2.5;
   if(sh==='shade_awning')vnAwning(fx,y,z1,0,fw-.4,P.proj,col.awn);
   else{const n=Math.max(1,Math.round(fw/2.6));
    for(let i=0;i<=n;i++)vPst(sh==='shade_arcade'?'dzPAshlar':'dzPPalmwood',fx0+.2+(fw-.4)*i/n,0,z1+P.proj-.15,sh==='shade_arcade'?.22:.09,y,sh==='shade_arcade'?col.ashlar:col.wood);
    vB(sh==='shade_frondporch'?'dzBPalm':'dzBReed',fx,y,z1+P.proj/2,fw,.16,P.proj,0,sh==='shade_frondporch'?col.palm:col.reed);
    vB('dzBPalmwood',fx,y-.1,z1+P.proj-.15,fw,.12,.14,0,col.wood);}
  }}

 /* 6. the back yard: its wall, the annexes in a row along it, a gate */
 const ann=Object.keys(H.slots).filter(k=>/^ann\.\d+$/.test(k)).sort();
 const back=ann.length?3.2:.6,box={x0:x0-.2,x1:x1+.2,z0:z0-back,zh:z0};
 if(F.kind==='ledge')box.z0=z0;   /* the ledge's annexes stand beside it, in front of the rock */
 const yd=IZD_YARD[H.slots['yard.0']];if(yd&&ann.length&&F.kind!=='ledge')yd({H,col,box});else if(yd&&F.kind==='court')yd({H,col,box});
 ann.forEach(function(k,i){const fn=IZD_ANNEX[H.slots[k]];if(!fn)return;
  const at=F.kind==='ledge'?[x1+1.8,z1-1.6-i*2.8]:[box.x0+1.6+i*((box.x1-box.x0-3.2)/Math.max(1,ann.length-1)),box.z0+1.5];
  if(ann.length===1&&F.kind!=='ledge')at[0]=(box.x0+box.x1)/2;
  fn({H,col,at,ry:0});});
 if(H.slots['yard.gate']&&ann.length&&F.kind!=='ledge'){IZD_DRAW.door_gate({H,col,p:{x:box.x1,z:(box.z0+box.zh)/2,ry:Math.PI/2}});}

 /* 7. dress: the Izani mark at the street door, the occupant's, the site's, the salvage; wear */
 const O0=outs.c0;
 for(const k of Object.keys(H.slots).filter(k=>/^dress\.\d+$/.test(k)).sort()){const fn=IZD_DRESS[H.slots[k]];
  if(fn)fn({H,col,door:door0,y:F.plinth,O0,top:tops.c0});}
 if(H.style.wear!=='sound'){const n=H.style.wear==='failing'?6:3;
  for(let i=0;i<n;i++){const c=F.cells[i%F.cells.length],O=outs[c.id],u=((H.seed>>>(i*3))%97)/97;
   /* a patch on the cell's street face only, and never over an opening (the as-built probe found patches across doors) */
   if(E[c.id].S.shared)continue;const px=O.x0+.6+(O.w-1.2)*u,pw=.7+.3*u;let clear=true;
   for(let j=0;j<E[c.id].S.n;j++){if(!H.slots[c.id+'.S.'+j])continue;const q=izdSlotPoint(H,c,'S',j);if(Math.abs(q.x-px)<pw/2+.75)clear=false;}
   if(clear)vB('dzBBrick',px,F.plinth+.4+((H.seed>>>(i*5))%7)*.25,O.z1+.02,pw,.5,.04,0,col.plinth);}}

 /* 8. hollow walls and the planned rooms (69e) */
 const C=VERN.cur;
 if(C&&C.hollow&&C.hollow.length&&H.interior&&typeof KratorInteriors!=='undefined'){
  if(C.bands)vnBandsDraw(C);
  if(C._stoops&&typeof vnStoopsDraw==='function')vnStoopsDraw(C);
  vnHollowFlush(C);
  vnIxStructure(C,H.interior);
  C.hollow.length=0;
 }
 return{x0,x1,z0,z1};
}

function izdBuild(wealth,G,o){
 IZDMOD_FIT();
 o=o||{};
 const wi=['poor','middle','rich'].indexOf(wealth),v=o.v|0;
 const seed=o.seed!=null?(o.seed>>>0):KMODHOUSE.seedFor(8751,wi,v);
 const id=o.id!=null?String(o.id):'vern_dz_'+wealth+'#'+v;
 const opt={wealth,seed,id,world:o.world};
 for(const k of['site','occupant','kind','place','abandoned','water','weighyard'])if(o[k]!=null)opt[k]=o[k];
 const H=o.house||IZDMOD.house(opt);
 G.userData.xmod=H;
 izdDraw(H);
}
function buildVernDzPoor(G,o){reseed(8761+(o.v|0));izdBuild('poor',G,o);}
function buildVernDzMiddle(G,o){reseed(8771+(o.v|0));izdBuild('middle',G,o);}
function buildVernDzRich(G,o){reseed(8781+(o.v|0));izdBuild('rich',G,o);}

VERN.def({key:'vern_dz_poor',name:'Izani desert house (poor)',family:'Desert dwellings — poor',
 tags:{wealth:'poor',lit:false,type:['single-family dwelling']},w:13,d:15,h:7,nv:12,build:buildVernDzPoor});
VERN.def({key:'vern_dz_middle',name:'Izani desert house (middle)',family:'Desert dwellings — middle',
 tags:{wealth:'middle',lit:false,type:['single-family dwelling']},w:21,d:21,h:9,nv:12,build:buildVernDzMiddle});
VERN.def({key:'vern_dz_rich',name:'Izani desert house (rich)',family:'Desert dwellings — rich',
 tags:{wealth:'rich',lit:true,type:['single-family dwelling']},w:28,d:31,h:22,nv:12,build:buildVernDzRich});

/* the same houses fixed to one site, for a host whose records carry a key and a variant only (core/hamlet's iziz_desert_*
   rows, ext/25): vern_dz_<site>_<wealth>, the frame and occupant still drawn from the record's menus for that site */
const IZD_SITE_NAME={salt:'the salt flats',oasis:'an oasis',redrock:'the red rock'};
for(const site of['salt','oasis','redrock'])for(const wealth of['poor','middle','rich']){
 const B=VERN.defs['vern_dz_'+wealth],wi=['poor','middle','rich'].indexOf(wealth);
 VERN.def({key:'vern_dz_'+site+'_'+wealth,name:'Izani desert house ('+wealth+', '+IZD_SITE_NAME[site]+')',family:'Desert dwellings — by site',
  tags:B.tags,w:B.w,d:B.d,h:B.h,nv:12,
  build:function(G,o){o=o||{};reseed(8791+wi*31+(o.v|0));const q=Object.assign({},o,{site});
   if(o.seed==null)q.seed=KMODHOUSE.seedFor(8752+['salt','oasis','redrock'].indexOf(site),wi,o.v|0);
   if(o.id==null)q.id='vern_dz_'+site+'_'+wealth+'#'+(o.v|0);izdBuild(wealth,G,q);}});
}
