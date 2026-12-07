/* ================================================================= YUNI: modular houses, the record (kits/yuni/PLAN-MODULAR-HOUSES.md)
   [G data]: plain records and pure functions; no three.js, no DOM. Draws only through core/rand (KRAND), seeded per slot.
   Spec on core/modhouse (KMODHOUSE.create): Yuni's Sahel-and-Gaudi houses at poor, middle and rich wealth.
   Owner's canon rulings (2026-12-05):
     1. Gaudi is the newer fashion (Order & rich, trencadis with money); Sahel is the old & poor way.
     2. Hausa entrance hall (zaure) on middle & rich; inner court in rich areas; roof terrace counts as hot-season sleeping room.
     3. Glass is common (poor houses may glaze alongside shutters & vents).
     4. Placed in Yuni and all its satellites; bundled onto Yuni's sheet; iron family added for Gaudi rails.
   Slot ids: <face>.<storey>.<bay> (F front, E east, W west), F.roof, top.<n>, F.awn.<bay>. */
const YMOD=(function(){
 'use strict';
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 const R=KRAND;
 const{u,pickW,rng,irng,r2,r3,rect}=KMH;

 const ALL=['poor','middle','rich'],MR=['middle','rich'];
 const PARTS={
  /* windows */
  deep:      {slot:'window',storeys:'any',minBay:1.8,proj:.2,wealth:ALL,tris:110,form:'any',name:'deep glazed window'},
  shuttered: {slot:'window',storeys:'any',minBay:1.8,proj:.2,wealth:['poor','middle'],tris:100,form:'any',name:'shuttered window'},
  parabolic: {slot:'window',storeys:'any',minBay:2.0,proj:.25,wealth:MR,tris:150,form:'gaudi',name:'parabolic window'},
  roundWin:  {slot:'window',storeys:'any',minBay:2.0,proj:.2,wealth:MR,tris:140,form:'gaudi',name:'round window'},
  vents:     {slot:'window',storeys:'any',minBay:1.6,proj:.1,wealth:ALL,tris:60,form:'sahel',name:'triangle vents'},
  blank:     {slot:'window',storeys:'any',minBay:0,proj:0,wealth:ALL,tris:0,form:'any',name:'blank wall'},
  /* bays & upper doors */
  mashrabiya:{slot:'window',storeys:'upper',minBay:2.4,proj:.85,bay:true,wealth:MR,tris:520,form:'any',name:'mashrabiya box'},
  oriel:     {slot:'window',storeys:'upper',minBay:2.6,proj:.95,bay:true,wealth:['rich'],tris:680,form:'gaudi',name:'Gaudi trencadis oriel'},
  loggia:    {slot:'window',storeys:'upper',minBay:2.4,proj:.35,bay:true,span:2,wealth:['rich'],tris:620,form:'any',name:'upper loggia'},
  balcony:   {slot:'window',storeys:'upper',minBay:2.2,proj:1.05,bay:true,wealth:MR,tris:380,form:'any',name:'balcony door'},
  covered:   {slot:'window',storeys:'upper',minBay:0,proj:0,wealth:ALL,tris:0,form:'any',name:'under a span'},
  /* ground doors */
  plank:     {slot:'door',minBay:1.8,proj:.3,wealth:ALL,tris:140,form:'any',name:'plank door'},
  matDoor:   {slot:'door',minBay:1.6,proj:.2,wealth:['poor'],tris:90,form:'any',name:'mat curtain door'},
  parabDoor: {slot:'door',minBay:2.2,proj:.45,wealth:MR,tris:260,form:'gaudi',name:'parabolic arch door'},
  potige:    {slot:'door',minBay:2.4,proj:.55,wealth:MR,tris:320,form:'sahel',name:'Djenne potige door'},
  double:    {slot:'door',minBay:2.5,proj:.35,wealth:['rich'],tris:240,form:'any',name:'studded double door'},
  shop:      {slot:'door',minBay:2.4,proj:.65,wealth:['poor','middle'],tris:300,form:'any',name:'shop front'},
  /* rooflines */
  parapet:   {slot:'roof',wealth:ALL,tris:180,walk:true,form:'any',name:'plain parapet'},
  pinnacles: {slot:'roof',wealth:ALL,tris:340,walk:true,form:'sahel',name:'pinnacle pilasters'},
  horns:     {slot:'roof',wealth:MR,tris:300,walk:true,form:'sahel',name:'Sahel crenel horns'},
  wavy:      {slot:'roof',wealth:MR,tris:380,walk:true,form:'gaudi',name:'Gaudi wavy parapet'},
  tileCrown: {slot:'roof',wealth:MR,tris:360,walk:true,tile:true,form:'any',name:'mosaic tile frieze crown'},
  /* roof tops */
  kiosk:     {slot:'top',wealth:MR,tris:240,reach:true,form:'any',name:'roof stair kiosk'},
  ladder:    {slot:'top',wealth:['poor'],tris:90,reach:true,form:'any',name:'outside ladder'},
  jars:      {slot:'top',wealth:ALL,tris:110,use:true,form:'any',name:'jars and laundry'},
  pergola:   {slot:'top',wealth:ALL,tris:150,use:true,form:'any',name:'reed pergola'},
  cupola:    {slot:'top',wealth:['rich'],tris:420,tile:true,form:'gaudi',name:'trencadis cupola'},
  pavilion:  {slot:'top',wealth:['rich'],tris:360,use:true,form:'any',name:'roof pavilion'},
  /* awnings */
  cloth:     {slot:'awn',proj:1.15,wealth:ALL,tris:70,form:'any',name:'striped cloth awning'},
  mat:       {slot:'awn',proj:1.1,wealth:['poor'],tris:70,form:'any',name:'reed mat awning'},
  hood:      {slot:'awn',proj:.85,wealth:MR,tris:120,form:'any',name:'timber hood'}
 };

 const WEALTH={
  poor:{lot:[11,11],front:1.8,back:.6,side:.8,bays:[2,3],bayW:[2.4,2.8],h:3.1,plinth:.2,storeys:[[1,5],[2,5]],
   frame:[['block',5],['row',3],['compound',2]],
   form:[['sahel',8],['mixed',2]],
   wall:[['adobe',6],['adobeRed',2],['white',2]],
   dress:[['plain',5],['paint',3],['relief',2]],
   gwin:[['deep',4],['shuttered',4],['vents',2]],uwin:[['deep',5],['shuttered',3],['vents',2]],
   door:[['plank',5],['matDoor',3],['shop',2]],feature:[['none',1]],
   roof:[['parapet',6],['pinnacles',4]],
   top:[['ladder',5],['jars',4],['pergola',3]],ntop:[0,2],
   awn:[['none',5],['mat',3],['cloth',2]],toron:[['yes',6],['none',4]]},
  middle:{lot:[14,14],front:2.2,back:.7,side:.9,bays:[3,4],bayW:[2.6,3.0],h:3.2,plinth:.3,storeys:[[2,7],[3,3]],
   frame:[['block',4],['round',3],['cubes',2],['row',2]],
   form:[['mixed',5],['sahel',3],['gaudi',2]],
   wall:[['white',4],['blue',3],['adobe',2],['adobeRed',1]],
   dress:[['relief',4],['paint',2],['tile',2],['plain',2]],
   gwin:[['deep',5],['parabolic',3],['shuttered',2],['vents',1]],uwin:[['deep',4],['parabolic',4],['roundWin',2],['vents',1]],
   door:[['plank',3],['parabDoor',3],['potige',2],['shop',2]],
   feature:[['none',3],['mashrabiya',4],['balcony',4]],
   roof:[['parapet',3],['pinnacles',3],['horns',2],['wavy',3],['tileCrown',2]],
   top:[['kiosk',5],['jars',4],['pergola',3]],ntop:[1,2],
   awn:[['none',4],['cloth',3],['hood',3]],toron:[['yes',5],['none',5]]},
  rich:{lot:[20,20],front:3.0,back:.8,side:1.0,bays:[3,5],bayW:[2.8,3.2],h:3.4,plinth:.45,storeys:[[2,5],[3,5]],
   frame:[['round',3],['block',3],['cubes',2],['tower',2],['compound',2]],
   form:[['gaudi',5],['mixed',4],['sahel',1]],
   wall:[['white',4],['blue',3],['indigo',2],['adobe',1]],
   dress:[['tile',5],['relief',4],['plain',1]],
   gwin:[['parabolic',4],['deep',4],['roundWin',2]],uwin:[['parabolic',4],['roundWin',3],['deep',3]],
   door:[['double',4],['parabDoor',4],['potige',2]],
   feature:[['mashrabiya',3],['oriel',3],['loggia',2],['balcony',3]],
   roof:[['wavy',4],['tileCrown',3],['horns',2],['pinnacles',2],['parapet',1]],
   top:[['kiosk',5],['pavilion',3],['cupola',3],['pergola',2],['jars',2]],ntop:[1,3],
   awn:[['none',5],['hood',3],['cloth',2]],toron:[['yes',3],['none',7]]}
 };
 const CAP={poor:4000,middle:10000,rich:24000};
 const FRAME_TRIS={poor:420,middle:780,rich:1200};
 const formOk=(partForm,houseForm)=>partForm==='any'||houseForm==='mixed'||partForm===houseForm;

 /* ---------------------------------------------------------------- frame */
 function frameOf(seed,wealth,kind,o){o=o||{};const M=WEALTH[wealth];
  if(o.kind&&['block','round','cubes','tower','row','compound'].indexOf(o.kind)>=0)kind=o.kind;
  const lot={w:M.lot[0],d:M.lot[1]};
  let storeys=kind==='cubes'?2:(kind==='compound'&&wealth==='poor'?1:pickW(seed,'storeys',M.storeys));
  let bays=irng(seed,'bays',M.bays[0],M.bays[1]);
  const bayW=r2(rng(seed,'bayW',M.bayW[0],M.bayW[1]));
  const sideM=kind==='row'?.2:M.side;
  while(bays*bayW>lot.w-2*sideM&&bays>2)bays--;
  const W=r2(Math.min(lot.w-2*sideM,Math.max(storeys>1?5.6:4.8,bays*bayW)));
  const Dmax=lot.d-M.front-M.back;
  const D=r2(Math.min(Dmax,Math.max(storeys>1?6.0:5.4,rng(seed,'depth',W*.65,W*.92))));
  const hs=[];for(let i=0;i<storeys;i++)hs.push(M.h);
  const rc=kind==='round'?r2(Math.min(1.1,W*.12,D*.12)):0;
  const k=kind==='round'?.93:.88;
  const cx=0,cz=r2(lot.d/2-M.front-D/2);
  const F={kind,bays,bayW:r2(W/bays),W,D,cx,cz,rc,k,plinth:M.plinth,hs,storeys,party:kind==='row',faces:[]};
  F.faces.push({id:'F',storeys,bays});
  if(kind!=='row'){const sb=D>8.5?2:1;
   F.faces.push({id:'E',storeys:kind==='cubes'?1:storeys,bays:sb,side:1});
   F.faces.push({id:'W',storeys:kind==='cubes'?1:storeys,bays:sb,side:-1});}
  if(kind==='cubes'){F.upper={depth:r2(Math.max(4.0,D*.52))};}
  if(kind==='tower'){F.tower={r:r2(Math.min(2.0,W*.2)),h:r2(storeys*M.h+2.2),side:u(seed,'twSide',1)<.5?-1:1};}
  if(kind==='compound'){F.court=wealth==='rich'?{w:r2(W*.45),d:r2(D*.36)}:null;F.yard=wealth==='poor'?{d:2.6}:null;}
  return{lot,frame:F};}

 /* ---------------------------------------------------------------- style */
 function styleOf(seed,wealth,F,o){o=o||{};const M=WEALTH[wealth],S={};
  S.form=F.kind==='round'?(wealth==='poor'?'mixed':pickW(seed,'formR',[['gaudi',6],['mixed',4]])):pickW(seed,'form',M.form);
  S.wall=pickW(seed,'wall',M.wall);
  S.dress=pickW(seed,'dress',M.dress);
  const filt=list=>list.filter(e=>{const p=PARTS[e[0]];if(!p)return true;if(!formOk(p.form,S.form))return false;if(p.tile&&wealth==='middle'&&S.dress!=='tile')return false;return true;});
  const gws=filt(M.gwin),uws=filt(M.uwin);
  S.gwin=pickW(seed,'gwin',gws.length?gws:[['deep',1]]);
  S.uwin=pickW(seed,'uwin',uws.length?uws:[['deep',1]]);
  const doors=filt(M.door).filter(e=>PARTS[e[0]].minBay<=F.bayW&&(e[0]!=='shop'||F.storeys>1));
  S.door=pickW(seed,'door',doors.length?doors:[['plank',1]]);
  const n=F.bays;
  S.doorBay=S.door==='shop'?(u(seed,'shopSide',4)<.5?0:n-1):(n%2?(n-1)/2:(u(seed,'doorSide',4)<.5?n/2-1:n/2));
  const feats=F.storeys>1?filt(M.feature).filter(e=>e[0]==='none'||(PARTS[e[0]].minBay<=F.bayW&&(!PARTS[e[0]].span||n>=PARTS[e[0]].span))):[['none',1]];
  S.feature=pickW(seed,'feature',feats.length?feats:[['none',1]]);
  const roofs=filt(M.roof);
  S.roof=pickW(seed,'roof',roofs.length?roofs:[['parapet',1]]);
  const nt=irng(seed,'ntop',M.ntop[0],M.ntop[1]);const tops=[];
  const tpool=filt(M.top);
  for(let i=0;i<nt;i++){const c=tpool.filter(e=>tops.indexOf(e[0])<0);if(!c.length)break;tops.push(pickW(seed,'top.'+i,c));}
  /* a used roof needs a reach (kiosk on middle/rich, ladder on poor) */
  const hasUse=tops.some(t=>PARTS[t]&&PARTS[t].use);
  const hasReach=tops.some(t=>PARTS[t]&&PARTS[t].reach);
  if(hasUse&&!hasReach)tops.unshift(wealth==='poor'?'ladder':'kiosk');
  S.top=tops;
  S.awn=pickW(seed,'awn',M.awn);
  S.toron=S.form==='gaudi'?'none':pickW(seed,'toron',M.toron);
  S.zaure=wealth!=='poor'&&S.door!=='shop';
  S.roofSleep=tops.some(t=>PARTS[t]&&PARTS[t].reach);
  return S;}

 /* ---------------------------------------------------------------- slot filling */
 function fill(seed,wealth,F,S){const slots={},n=F.bays;
  for(let b=0;b<n;b++)slots['F.0.'+b]=b===S.doorBay?S.door:S.gwin;
  for(let s=1;s<F.storeys;s++)for(let b=0;b<n;b++)slots['F.'+s+'.'+b]=S.uwin;
  if(S.feature!=='none'&&F.storeys>1){
   const p=PARTS[S.feature];
   if(p.span===2&&n>=2){const b0=Math.max(0,Math.min(n-2,S.doorBay-(S.doorBay>=n/2?1:0)));slots['F.1.'+b0]=S.feature;slots['F.1.'+(b0+1)]='covered';}
   else{const b=S.doorBay;slots['F.1.'+b]=S.feature;}}
  for(const f of F.faces)if(f.id==='E'||f.id==='W')for(let s=0;s<f.storeys;s++)for(let b=0;b<f.bays;b++)slots[f.id+'.'+s+'.'+b]=s===0?S.gwin:S.uwin;
  slots['F.roof']=S.roof;
  S.top.forEach((t,i)=>{slots['top.'+i]=t;});
  if(S.awn!=='none')for(let b=0;b<n;b++){const up=F.storeys>1?slots['F.1.'+b]:null;
   if(up&&(up==='covered'||(PARTS[up]&&PARTS[up].bay)))continue;
   const g=slots['F.0.'+b];if(g==='shop'||g==='plank'||g==='matDoor'||g==='parabDoor'||g==='potige'||g==='double'||b%2===S.doorBay%2)slots['F.awn.'+b]=S.awn;}
  return slots;}

 /* ---------------------------------------------------------------- lot need, triangles, openings */
 function needOf(H){const F=H.frame;let front=0;
  for(const k in H.slots){const p=PARTS[H.slots[k]];if(!p||k[0]!=='F'||p.proj==null)continue;front=Math.max(front,p.proj);}
  front=Math.max(front,F.plinth+.35);
  return{front:r2(front),w:r2(F.W),d:r2(F.D)};}
 const extraTris=H=>{const S=H.style;return(S.dress!=='plain'?160:0)+(S.toron==='yes'?120:0);};

 /* storeys stacked with batter */
 function storeysOf(F){const S=[];let y=F.plinth,w=F.W,d=F.D,cz=F.cz;
  for(let i=0;i<F.storeys;i++){const h=F.hs[i];
   if(F.kind==='cubes'&&i===1){const s0=S[0],tw=s0.w*s0.k,td=s0.d*s0.k,UD=Math.min(F.upper.depth,td-1.4);w=r2(tw-.6);d=r2(UD);cz=r2(s0.cz-td/2+UD/2);y+=.25;}
   S.push({cx:F.cx,cz,y,h,w,d,k:F.k});y+=h;w=r2(w*F.k);d=r2(d*F.k);}
  return S;}
 function bayX(st,n,b){const wt=st.w*(1-(1-st.k)*.45),bw=wt/n;return{x:st.cx-wt/2+bw*(b+.5),bw};}

 /* [G data] openings list for hollow shell ymodShell */
 function openings(H){const F=H.frame,ST=storeysOf(F),out=[];
  for(const k in H.slots){if(!/^[FEW]\.\d+\.\d+$/.test(k))continue;
   const id=H.slots[k],p=PARTS[id];if(!p||id==='blank'||id==='covered')continue;
   const a=k.split('.'),face=a[0],s=+a[1],b=+a[2],st=ST[s];if(!st)continue;
   const fc=F.faces.find(q=>q.id===face);if(!fc)continue;
   const len=face==='F'?st.w:st.d,bw=len/fc.bays,u0=-len/2+bw*(b+.5);
   if(p.slot==='door'){const w=id==='shop'?Math.min(2.2,bw-.4):id==='double'?1.5:1.1;out.push({slot:k,face,storey:s,u:r3(u0),y0:0,y1:id==='shop'?2.3:2.15,w:r3(w),part:id});}
   else if(id==='balcony'){out.push({slot:k,face,storey:s,u:r3(u0),y0:0,y1:2.05,w:.95,part:id});}
   else if(id==='loggia'){out.push({slot:k,face,storey:s,u:r3(u0+bw/2),y0:.9,y1:st.h-.4,w:r3(2*bw-.6),part:id});}
   else if(id==='mashrabiya'||id==='oriel'){out.push({slot:k,face,storey:s,u:r3(u0),y0:.7,y1:st.h-.45,w:r3(Math.min(1.8,bw-.5)),part:id});}
   else{const w=id==='vents'?.9:Math.min(1.0,bw-.8);out.push({slot:k,face,storey:s,u:r3(u0),y0:.95,y1:2.1,w:r3(w),part:id});}}
  return out;}

 /* ---------------------------------------------------------------- interior (Y-M1b / Y-M4) */
 const WALL_T={poor:.35,middle:.4,rich:.45},SLAB=.25,IXW={poor:.2,middle:.5,rich:.8};
 const HUT={l:3.8,b:2.5,h:2.3};
 const KSPOTS=[['BC','z-'],['SL','x-',0],['SR','x+',0],['BL','z-',-1],['BR','z-',1]];
 function kSpot(g,sp){const L=HUT.l,B=HUT.b,x0=g.cx-g.w/2,x1=g.cx+g.w/2,z0=g.cz-g.d/2,side=sp[1],at=sp[2];
  if(side==='z-'){const cx=at==null?g.cx:at<0?x0+L/2:x1-L/2,cz=z0+B/2;return{spot:sp[0],cx:r3(cx),cz:r3(cz),w:L,d:B,door:[r3(cx),r3(cz+B/2)],ry:0};}
  const cx=side==='x-'?x0+B/2:x1-B/2,cz=g.cz,dx=side==='x-'?cx+B/2:cx-B/2;
  return{spot:sp[0],cx:r3(cx),cz:r3(cz),w:B,d:L,door:[r3(dx),r3(cz)],ry:r3(side==='x-'?Math.PI/2:-Math.PI/2)};}

 function programOf(H,ST,shop){const F=H.frame,S=H.style,ix=(name,k)=>u(R.hash(H.world|0,H.seed),'ix.'+name,k||0),pick=(name,L)=>L[Math.min(L.length-1,Math.floor(ix(name)*L.length))];
  const P=[];
  for(let i=0;i<F.storeys;i++){let L;
   if(H.wealth==='poor')L=i===0?(F.storeys===1?['cottage','store']:(shop?['shop','store']:pick('g',[['living','store'],['cottage']]))):(shop?['cottage']:['bedroom','store']);
   else if(H.wealth==='middle')L=i===0?(shop?['shop','kitchen']:pick('g',[['hall','living','kitchen'],['hall','kitchen','store']])):(shop&&i===1?['cottage','store']:i===1?['bedroom','bedroom']:['bedroom','study']);
   else L=i===0?pick('g',[['hall','living','kitchen','store'],['hall','audience','kitchen']]):i===1?pick('u1',[['bedroom','living','study'],['bedroom','bedroom','study']]):['bedroom','bedroom'];
   P.push(L);}
  return P;}

 function interior(H,E){const F=H.frame,S=H.style,ST=storeysOf(F),top=F.kind==='cubes'?ST[0]:ST[ST.length-1],t=WALL_T[H.wealth];
  const g={w:r2(top.w*top.k),d:r2(top.d*top.k),cx:F.cx,cz:top.cz},x0=g.cx-g.w/2+.6,x1=g.cx+g.w/2-.6;
  const dk='F.0.'+S.doorBay,dPart=H.slots[dk]||'plank',bx=bayX(ST[0],F.bays,S.doorBay),shop=dPart==='shop';
  const dw=shop?r2(Math.min(2.2,bx.bw-.4)):dPart==='double'?1.5:1.05;
  const dx=r2(Math.max(x0+dw/2-.2,Math.min(x1-dw/2+.2,bx.x)));
  const levels=ST.map((s,i)=>{const L={h:r2(i+1<ST.length?ST[i+1].y-s.y-SLAB:s.h)};
   if(F.kind==='cubes'&&i===1){const bz=g.cz-g.d/2,fz=s.cz+s.d*s.k/2;L.poly=rect(s.w*s.k,fz-bz,s.cx,(fz+bz)/2);}return L;});
  const prog=programOf(H,ST,shop);
  const TS=ST[ST.length-1],roofY=r3(TS.y+TS.h+.25);
  const bodies=[{id:'house',poly:rect(g.w,g.d,g.cx,g.cz),y:F.plinth,levels:levels.slice(),wall:t,slab:SLAB,roof:'flat',inset:true,
   doors:[{at:[dx,r3(g.cz+g.d/2)],w:dw}],program:prog.slice()}];
  const balconies=[];for(const k in H.slots)if(H.slots[k]==='balcony'){const s=+k.split('.')[1],b=+k.split('.')[2],st=ST[s];if(!st)continue;
   const q=bayX(st,F.bays,b),W=Math.min(2.0,q.bw-.4),zf=r3(st.cz+st.d*st.k/2);
   balconies.push({slot:k,level:s,at:[r2(q.x),zf],w:.95,to:'balcony',y:r3(st.y),deck:[r3(q.x-W/2),r3(q.x+W/2),r3(Math.min(zf,g.cz+g.d/2)-t-.35),r3(zf+1.0)]});}
  const wantKiosk=S.top.indexOf('kiosk')>=0&&F.kind!=='cubes'&&g.w>=HUT.l+1.0&&g.d>=HUT.l+1.0;
  const key='yu_mod_'+H.wealth+'@'+H.seed;
  const item={key,set:'yuni-mod',name:'Modular Yuni house, '+H.wealth+' ('+F.kind+')',culture:'yuni-common',wealth:IXW[H.wealth],
   types:shop?['single-family dwelling','market/shop']:['single-family dwelling'],
   lot:[H.lot.w,H.lot.d],bodies,rooms:[],units:1,residence:true,house:H.id,
   zaure:!!S.zaure,innerCourt:!!F.court,roofSleep:!!S.roofSleep,balconies,kiosk:null,roofDeck:null,
   note:'made from record (YMOD.interior): '+F.kind+', '+F.storeys+'s, '+S.form};
  if(wantKiosk){const B0=bodies[0];let hit=null;
   for(const sp of KSPOTS){const c=kSpot(g,sp);
    B0.levels=levels.slice(0,-1).concat([{h:r2(roofY-TS.y-SLAB)},{h:HUT.h,poly:rect(c.w,c.d,c.cx,c.cz)}]);B0.program=prog.concat([['hall']]);
    if(!E||E.fits(item)){hit=c;break;}}
   if(hit){Object.assign(hit,{y:roofY,h:HUT.h,closed:false});item.roofDeck={y:roofY,rect:[r3(g.cx-g.w/2),r3(g.cx+g.w/2),r3(g.cz-g.d/2),r3(g.cz+g.d/2)]};}
   else{B0.levels=levels;B0.program=prog;hit=Object.assign(kSpot(g,KSPOTS[0]),{y:roofY,h:HUT.h,closed:true});}
   item.kiosk=hit;}
  return item;}

 /* ---------------------------------------------------------------- rules */
 function parse(k){const a=k.split('.');return{face:a[0],storey:+a[1],bay:+a[2]};}
 const RULES={
  'known part':H=>Object.keys(H.slots).filter(k=>!PARTS[H.slots[k]]).map(k=>k+' '+H.slots[k]),
  'part in its slot':H=>Object.keys(H.slots).filter(k=>{const p=PARTS[H.slots[k]];if(!p)return false;
   if(k==='F.roof')return p.slot!=='roof';if(k.startsWith('top.'))return p.slot!=='top';if(k.indexOf('.awn.')>0)return p.slot!=='awn';
   const s=parse(k);if(p.slot==='door')return!(s.storey===0&&s.face==='F');
   if(p.slot!=='window')return true;if(p.storeys==='upper'&&s.storey<1)return true;return false;}),
  'wealth':H=>Object.keys(H.slots).filter(k=>{const p=PARTS[H.slots[k]];return p&&p.wealth.indexOf(H.wealth)<0;}),
  'form agrees':H=>{const S=H.style;return Object.keys(H.slots).filter(k=>{const p=PARTS[H.slots[k]];return p&&!formOk(p.form,S.form);});},
  'tile only with money':H=>{const S=H.style;return Object.keys(H.slots).filter(k=>{const p=PARTS[H.slots[k]];return p&&p.tile&&(H.wealth==='poor'||(H.wealth==='middle'&&S.dress!=='tile'));});},
  'bay width':H=>Object.keys(H.slots).filter(k=>{const p=PARTS[H.slots[k]];return p&&p.minBay!=null&&k[0]==='F'&&p.minBay>H.frame.bayW+1e-9;}),
  'one front door':H=>{const d=Object.keys(H.slots).filter(k=>k.startsWith('F.0.')&&PARTS[H.slots[k]]&&PARTS[H.slots[k]].slot==='door');return d.length===1?[]:['front doors: '+d.length];},
  'one family a storey':H=>{const bad=[],fam={};for(const k in H.slots){if(k.indexOf('.awn.')>0||!/^[FEW]\.\d+\.\d+$/.test(k))continue;
   const id=H.slots[k],p=PARTS[id];if(!p||p.slot!=='window'||p.bay||id==='covered'||id==='blank')continue;
   const s=k.split('.')[1];if(fam[s]==null)fam[s]=id;else if(fam[s]!==id)bad.push(k+' '+id+' beside '+fam[s]);}return bad;},
  'span covers its bays':H=>{const bad=[];for(const k in H.slots){const id=H.slots[k],p=PARTS[id];if(!p||!p.span)continue;const s=parse(k);
   for(let b=s.bay+1;b<s.bay+p.span;b++)if(H.slots[s.face+'.'+s.storey+'.'+b]!=='covered')bad.push(k+' leaves bay '+b);
   if(s.bay+p.span>H.frame.bays)bad.push(k+' past face');}
   for(const k in H.slots)if(H.slots[k]==='covered'){const s=parse(k);const prev=H.slots[s.face+'.'+s.storey+'.'+(s.bay-1)];if(!prev||!PARTS[prev]||!PARTS[prev].span)bad.push(k+' uncovered');}return bad;},
  'no awning under a bay':H=>Object.keys(H.slots).filter(k=>{if(k.indexOf('.awn.')<0)return false;const up=H.slots['F.1.'+k.split('.')[2]];return!!(up&&(up==='covered'||(PARTS[up]&&PARTS[up].bay)));}),
  'used roof has reach and parapet':H=>{const tops=Object.keys(H.slots).filter(k=>k.startsWith('top.')).map(k=>H.slots[k]);
   const hasUse=tops.some(t=>PARTS[t]&&PARTS[t].use),hasReach=tops.some(t=>PARTS[t]&&PARTS[t].reach);
   const bad=[];if(hasUse&&!hasReach)bad.push('used roof without stair kiosk or ladder');
   if((hasUse||hasReach)&&PARTS[H.slots['F.roof']]&&!PARTS[H.slots['F.roof']].walk)bad.push('non-walk parapet on used roof');return bad;},
  'on its lot':H=>{const n=H.need,F=H.frame,M=WEALTH[H.wealth],bad=[];
   if(F.W>H.lot.w-(F.party?0:2*M.side)+1e-9)bad.push('width '+F.W);
   const front=H.lot.d/2-(F.cz+F.D/2);if(n.front>front+1e-9)bad.push('front needs '+n.front+', has '+r2(front));
   if(F.cz-F.D/2<-H.lot.d/2+M.back-1e-9)bad.push('back past lot');return bad;},
  'under its cap':H=>H.tris>CAP[H.wealth]?['tris '+H.tris+' over '+CAP[H.wealth]]:[]
 };

 function signature(H){const F=H.frame,S=H.style,ks=Object.keys(H.slots).sort();
  return[H.wealth,F.kind,F.bays,F.storeys,S.form,S.wall,S.dress,S.toron].join('/')+'|'+ks.map(k=>k+'='+H.slots[k]).join(',');}

 const E=KMH.create({name:'YMOD',idPrefix:'ymod-',defaultWealth:'middle',parts:PARTS,wealth:WEALTH,cap:CAP,frameTris:FRAME_TRIS,
  frameOf,styleOf,fill,needOf,extraTris,interior,rules:RULES,signature});
 return Object.assign(E,{openings,storeysOf,interior});
})();
if(typeof module!=='undefined')module.exports=YMOD;
