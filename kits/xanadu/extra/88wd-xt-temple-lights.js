/* ================================================================= XANADU: a temple's lights, as records (kits/qiblai/PLAN-GRAND-CHAPELS.md section 10)
   [G data]: plain records; no three.js, no DOM. Every light of a temple's hall and of its outside, placed from the hall's own
   layout (88wb, XTEMPLE.hall) and the record's frame, so the page and Godot (godot/krator/temple_lights.gd) light the same hall.
     XTEMPLE.lights(T, H)   {id, order, electric, hall: [light], flames: [[x, y, z, s]], outside: [light], sums}
       light   {id, kind, src, room, x, y, z, colour, power, range, flicker, when, shadow, from, n, aim?, angle?, sweep?}
               id      '<temple id>/light/<kind>.<n>': stable while the layout is
               kind    rack, tree, relic, chandelier, wheel, rings, altar (the throne's two lamps), column (a lamp on a nave
                       column), hanging (a lamp hung on a small nave's axis), tier (a pool of the wall of
                       lamps), reading (a reading stand's lamp), hearth: lamps, 'always'. shaft, flash, well, glass, door: daylight
                       let in ('day'; the flash at 'noon'). bounce: a room's lamplight (or its daylight) off its walls, the one
                       light with no flame of its own (from 'room'). porch, crown, beacon, sweep, spill: the outside, at 'night'
               src     butter, oil, azure, hearth, electric (a flame or a filament); sun, sky (daylight); bounce
               x y z   the hall's frame, y from its floor (outside: the temple's frame, y from the ground)
               power   in lamps: 1 is one good butter-lamp rack. range in metres. flicker 0 (steady) to 1
               from    the layout's item it burns in: a catalog key, or an item's kind. Nothing here shines without one
               n       the flames it stands for (a pool of the wall of lamps stands for some sixty)
               aim, angle   a beam: where it points and its half-angle in degrees. sweep: seconds a turn (the beacon)
       flames  every flame the hall's own drawing shows (the wheels', the rings', the wall of lamps'), s its size: a glow, no
               light of its own. A catalog piece's flames are the piece's
     XTEMPLE.porchLamps(T)  the street door's two lanterns, [x, y, z] each: the drawer hangs them where the porch lights burn
     XTEMPLE.lightFaults(T, L, H)   the rules, as a list of faults (empty: sound): a light is inside its room and names what it
       burns in; each room keeps its caps (LIGHT_CAP: lights, shadow casters); every seat is within reach of a lamp that burns
       always (nobody sits in the dark); the wall of lamps shows its count; electric light only where the record has it; the
       throne has light on it.
   The eight (XTEMPLE.grand): the Flashing Eye's shaft falls on the Eye by day and at noon the lens throws it down the nave; the
   Open Record's library reads by electric lamps, one a stand; the Beacon's 365 lamps and its lamp room, the city's beacon by
   night; Viridian Thought's light well and tea hearth; the Iridescent Order's Light Wall, seven bands of colour across the
   floor by day and a glow outside by night; the Azure Dream's hall of cots under dim azure lamps; the Violet Storm and the
   White Lily by butter lamps. */
(function(X,XO){
 'use strict';
 const R=v=>Math.round(v*100)/100,TAU=Math.PI*2;
 /* what burns: a colour and how much it flickers */
 const SRC={butter:{colour:0xffb55a,flicker:.35},oil:{colour:0xffbe6e,flicker:.25},azure:{colour:0x8fb8ff,flicker:.2},hearth:{colour:0xff9648,flicker:.6},
  electric:{colour:0xffe2b4,flicker:0},sun:{colour:0xfff4dc,flicker:0},sky:{colour:0xcfe0ff,flicker:0},bounce:{colour:0xffc888,flicker:0}};
 /* a catalog piece that burns: where its light sits (dy up, out from its wall, or hang below the ceiling), and what it gives */
 const PIECE={xanadu_common_butter_lamp_rack:{kind:'rack',src:'butter',dy:1.15,out:.45,power:1.1,range:6.5,n:8},
  xanadu_court_lamp_tree:{kind:'tree',src:'oil',dy:1.9,power:1,range:7,n:6},
  xanadu_court_relic_lamp:{kind:'relic',src:'butter',dy:1.05,power:1.8,range:10,n:1,shadow:true},
  xanadu_court_great_chandelier:{kind:'chandelier',src:'oil',hang:1.3,power:2.8,range:14,n:12,shadow:true,wire:true}};
 const CAP={hall:{lights:96,shadow:4},outside:{lights:12,shadow:1}};
 const mix=(a,b,t)=>{const c=k=>Math.round(((a>>k)&255)*(1-t)+((b>>k)&255)*t);return(c(16)<<16)|(c(8)<<8)|c(0);};
 X.LIGHT_SRC=SRC;X.LIGHT_PIECE=PIECE;X.LIGHT_CAP=CAP;
 /* the two lanterns at the street door, on brackets either side of it: [x, y, z] in the temple's frame (88xb draws them here) */
 X.porchLamps=function(T){const F=T.frame,y=F.plinth+(F.entryY==null?0:F.entryY)+2.6,z=(F.entry==null?F.front:F.entry)+.45,dw=1.6;
  return[-1,1].map(s=>[R(s*(dw/2+.9)),R(y),R(z)]);};
 X.lights=function(T,H){H=H||X.hall(T);const O=XO.get(T.style.order),S=T.slots,N=H.nave,A=H.sanctum,wired=!!T.style.lit,great=T.wealth==='great';
  const hall=[],flames=[],count={};const room=r=>r==='sanctum'?A:N;
  const put=(kind,src,rm,x,y,z,o)=>{const k=count[kind]=(count[kind]||0)+1,s=SRC[src];
   const L=Object.assign({id:T.id+'/light/'+kind+'.'+(k-1),kind,src,room:rm,x:R(x),y:R(y),z:R(z),colour:s.colour,power:1,range:6,flicker:s.flicker,when:'always',shadow:false,from:kind,n:1},o);
   L.power=R(L.power);L.range=R(L.range);hall.push(L);return L;};
  const dim=H.show&&H.show.part==='cotshall';   /* the Hall of Dreaming: the sleepers' lamps are low and blue */
  const ven=H.items.find(i=>i.layer==='focus'&&i.kind!=='image')||{x:0,y:2,z:(A.z0+A.z1)/2};
  for(const i of H.items){const rm=room(i.room),y=i.y==null?0:i.y;
   if(i.kind==='piece'&&PIECE[i.key]){const P=PIECE[i.key],el=wired&&P.wire,out=P.out||0;
    put(P.kind,el?'electric':P.src,i.room,i.x+Math.sin(i.ry)*out,P.hang!=null?rm.h-P.hang:y+P.dy,i.z+Math.cos(i.ry)*out,
     {power:P.power*(el?1.25:1),range:P.range,n:P.n,shadow:!!P.shadow,from:i.key});}
   else if(i.kind==='lampwheel'||i.kind==='rings'){const rings=i.kind==='rings',el=wired,src=el?'electric':'butter';
    put(rings?'rings':'wheel',src,i.room,i.x,i.y+(rings?.5:-.05),i.z,{power:(rings?2.6:2)*(el?1.2:1),range:Math.max(9,rm.h*1.15,(rm.x1-rm.x0)/2+4.5),
     n:rings?24:8,shadow:i.room==='sanctum',from:i.kind});
    for(const g of rings?[[0,1],[.7,.66],[1.3,.36]]:[[0,1]])for(let k=0;k<8;k++){const a=k/8*TAU;flames.push([R(i.x+Math.sin(a)*i.r*g[1]),R(i.y+g[0]+.2),R(i.z+Math.cos(a)*i.r*g[1]),.08]);}}
   else if(i.kind==='collamp')put('column',dim?'azure':wired?'electric':'butter',i.room,i.x,i.y,i.z,{power:dim?.4:.8,range:dim?5.5:7,from:'collamp'}),flames.push([i.x,R(i.y+.1),i.z,.06]);
   else if(i.kind==='altarlamp')put('altar','butter',i.room,i.x,y+.4,i.z,{power:.7,range:6,from:'altarlamp'}),flames.push([i.x,R(y+.33),i.z,.055]);
   else if(i.kind==='hanglamp')put('hanging',wired?'electric':'butter',i.room,i.x,i.y,i.z,{power:.9,range:Math.max(7,rm.h+2.5),from:'hanglamp'}),flames.push([i.x,R(i.y+.1),i.z,.07]);
   else if(i.kind==='lamptier'){   /* the wall of lamps: every flame shown, and a pool of light a stretch of wall */
    const x0=i.face*(N.x1-.2);for(let k=0;k<i.count;k++){const t=k%i.tiers,q=Math.floor(k/i.tiers);flames.push([R(x0-i.face*(i.tiers-1-t)*.3),R(.5+t*.42+.13),R(i.z0+(i.z1-i.z0)*(q+.5)/i.per),.035]);}
    const m=Math.max(2,Math.ceil((i.z1-i.z0)/3.2));for(let k=0;k<m;k++)put('tier','butter',i.room,i.face*(N.x1-1.15),1.3,i.z0+(i.z1-i.z0)*(k+.5)/m,
     {power:.95,range:6.5,n:Math.round(i.count/m),from:'lamptier',flicker:.2});}
   else if(i.kind==='boxwall'&&i.level){put('reading',wired?'electric':'butter',i.room,i.face*(rm.x1-.6),i.y+2,(i.z0+i.z1)/2,{power:.45,range:3.4,from:'boxwall'});flames.push([R(i.face*(rm.x1-.45)),R(i.y+1.95),R((i.z0+i.z1)/2),.04]);}
   else if(i.kind==='readstand'){put('reading',wired?'electric':'butter',i.room,i.x+Math.sin(i.ry)*.2,1.3,i.z+Math.cos(i.ry)*.2,{power:.45,range:3.4,from:'readstand'});flames.push([R(i.x),1.28,R(i.z),.04]);}
   else if(i.kind==='hearth')put('hearth','hearth',i.room,i.x,.62,i.z,{power:1.6,range:7.5,from:'hearth'});
   else if(i.kind==='lightshaft'){   /* daylight down the tower onto the Eye; at noon the lens throws it down the nave */
    const ty=ven.y+1.3,fall=Math.max(1,A.h-.15-ty);
    put('shaft','sun',i.room,i.x,A.h-.15,i.z,{when:'day',power:7,range:fall+3,shadow:true,from:'lightshaft',aim:[R(ven.x),R(ty),R(ven.z)],angle:R(Math.max(6,Math.min(20,Math.atan(i.r*1.25/fall)*180/Math.PI)))});
    const fz=N.z1-2,len=Math.hypot(fz-ven.z,ty-1.4);
    put('flash','sun',i.room,ven.x,ty+.2,ven.z+.5,{when:'noon',colour:mix(SRC.sun.colour,O.wall,.25),power:3.5,range:len+4,from:'lightshaft',aim:[0,1.4,R(fz)],angle:7});}
   else if(i.kind==='lightbands'){   /* the Light Wall's colours across the floor, a band an Order */
    const w=H.items.find(q=>q.kind==='lightwall'),f=w?w.face:1,dz=(i.z1-i.z0)/i.n,top=w?Math.min(w.y1,N.h-.5):N.h-.5;
    for(let k=0;k<i.n;k++)put('glass','sun',i.room,f*(N.x1-.2),top,i.z0+dz*(k+.5),{when:'day',colour:mix(XO.list[k].wall,0xffffff,.2),power:4.5,range:14,from:'lightwall',
     aim:[R(f*(N.x1-5.4)),0,R(i.z0+dz*(k+.5))],angle:13});}}
  /* a well open to the lantern over the throne (the ceiling's part), or the crown's daylight alone */
  if(S['sh.ceil']==='lanternwell'||S['sh.light']==='daylight'){const ty=ven.y+1.2;
   put('well','sun','sanctum',ven.x,A.h-.1,ven.z,{when:'day',colour:mix(SRC.sun.colour,O?O.wall:0xffffff,.12),power:5,range:A.h+2,shadow:true,from:S['sh.ceil']==='lanternwell'?'lanternwell':'daylight',aim:[R(ven.x),R(ty),R(ven.z)],angle:26});}
  /* the street door stands open to the pilgrims: the sky's light down the first of the nave */
  put('door','sky','nave',0,Math.min(H.door.h-.3,2.6),N.z1-.15,{when:'day',power:2.2,range:14,from:'door',aim:[0,0,R(N.z1-7)],angle:38});
  /* each room's light off its own walls: what the lamps give (and by day what the daylight gives), tinted by the Order's wash */
  for(const rm of['sanctum','nave']){const B=room(rm),cx=(B.x0+B.x1)/2,cz=(B.z0+B.z1)/2,reach=Math.hypot(B.x1-B.x0,B.z1-B.z0)*.7+B.h*.3;
   for(const when of['always','day']){const sum=hall.filter(l=>l.room===rm&&l.kind!=='bounce'&&(when==='day'?(l.when==='day'):l.when==='always')).reduce((s,l)=>s+l.power,0);if(!(sum>0))continue;
    const base=when==='day'?SRC.sun.colour:(dim?SRC.azure.colour:SRC.bounce.colour);
    put('bounce','bounce',rm,cx,B.h*.55,cz,{when,colour:mix(base,O?O.wall:0xffffff,.3),power:Math.max(.25,sum*.2),range:reach,from:'room',n:0});}}
  /* the outside, by night */
  const out=[],oc={},F=T.frame,Hh=X.heights(T),sm=F.masses.find(m=>m.id==='sanctum');
  const outp=(kind,src,x,y,z,o)=>{const k=oc[kind]=(oc[kind]||0)+1,s=SRC[src];const L=Object.assign({id:T.id+'/light/'+kind+'.'+(k-1),kind,src,room:'outside',x:R(x),y:R(y),z:R(z),colour:s.colour,power:1,range:9,flicker:s.flicker,when:'night',shadow:false,from:kind,n:1},o);out.push(L);return L;};
  for(const p of X.porchLamps(T))outp('porch',wired?'electric':'butter',p[0],p[1],p[2],{power:1.2,range:9,from:'door'});
  const crown=S.crown;
  if(crown==='lantern')outp('crown','butter',sm.cx,Hh.sanctumTop+1.9,sm.cz,{power:1.6,range:14,from:'lantern',n:8});
  if(crown==='beacon'){outp('beacon',wired?'electric':'butter',sm.cx,Hh.sanctumTop+2,sm.cz,{power:6,range:70,flicker:0,from:'beacon',n:1,shadow:false});
   outp('sweep',wired?'electric':'butter',sm.cx,Hh.sanctumTop+2,sm.cz,{power:9,range:220,flicker:0,from:'beacon',n:0,aim:[R(sm.cx),R(Hh.sanctumTop+1.2),R(sm.cz+100)],angle:7,sweep:16});}
  const lw=H.items.find(q=>q.kind==='lightwall');   /* the Light Wall by night: the hall's lamps through its glass */
  if(lw){const nm=F.masses.find(m=>m.id==='nave'),n=3,x=lw.face*(nm.w/2+1.2);for(let k=0;k<n;k++)outp('spill','butter',x,F.plinth+nm.y+N.h*.55,lw.z0+(lw.z1-lw.z0)*(k+.5)/n,
    {colour:mix(XO.list[(k*3+1)%8].wall,0xffffff,.35),power:.8,range:9,from:'lightwall',n:0});}
  const sums={hall:hall.length,flames:flames.length,outside:out.length,shadow:hall.filter(l=>l.shadow).length,
   always:R(hall.filter(l=>l.when==='always').reduce((s,l)=>s+l.power,0)),day:R(hall.filter(l=>l.when==='day').reduce((s,l)=>s+l.power,0))};
  return{id:T.id,order:O?O.key:null,electric:wired,hall,flames,outside:out,sums};};
 /* the rules */
 X.lightFaults=function(T,L,H){H=H||X.hall(T);L=L||X.lights(T,H);const f=[],N=H.nave,A=H.sanctum,ids={};
  const keys={};for(const i of H.items)keys[i.kind==='piece'?i.key:i.kind]=1;keys.room=1;keys.door=1;keys.lantern=1;keys.beacon=1;keys.daylight=1;keys.lanternwell=1;
  for(const l of L.hall.concat(L.outside)){if(ids[l.id])f.push(l.id+': a second light of this id');ids[l.id]=1;
   for(const k of['x','y','z','power','range','flicker'])if(typeof l[k]!=='number'||!isFinite(l[k]))f.push(l.id+': '+k+' is not a number');
   if(!(l.power>0))f.push(l.id+': no power');if(!(l.range>=2))f.push(l.id+': a range under 2 m');
   if(!X.LIGHT_SRC[l.src])f.push(l.id+': unknown source '+l.src);
   if(!keys[l.from])f.push(l.id+': burns in '+l.from+', which the hall does not hold');
   if(l.src==='electric'&&!T.style.lit)f.push(l.id+': electric light in a hall the record does not wire');
   if(l.aim&&!(l.angle>0&&l.angle<=60))f.push(l.id+': a beam without its angle');}
  for(const l of L.hall){const B=l.room==='sanctum'?A:N;
   if(l.x<B.x0+.1||l.x>B.x1-.1||l.z<B.z0+.1||l.z>B.z1-.1||l.y<.2||l.y>B.h-.05)f.push(l.id+': outside its room');}
  if(L.hall.length>X.LIGHT_CAP.hall.lights)f.push('the hall: '+L.hall.length+' lights, over '+X.LIGHT_CAP.hall.lights);
  if(L.hall.filter(l=>l.shadow).length>X.LIGHT_CAP.hall.shadow)f.push('the hall: more than '+X.LIGHT_CAP.hall.shadow+' lights cast shadows');
  if(L.outside.length>X.LIGHT_CAP.outside.lights)f.push('the outside: '+L.outside.length+' lights, over '+X.LIGHT_CAP.outside.lights);
  /* nobody sits in the dark: every seat within reach of a lamp that always burns (a room's bounce is no lamp) */
  const lamps=L.hall.filter(l=>l.when==='always'&&l.kind!=='bounce');let dark=0;
  for(const i of H.items)if(i.kind==='seat'||(i.kind==='piece'&&i.seat)){let lit=false;for(const l of lamps)if(Math.hypot(l.x-i.x,l.z-i.z,l.y-.6)<=l.range){lit=true;break;}if(!lit)dark++;}
  if(dark)f.push('the nave: '+dark+' seats beyond the reach of any lamp');
  /* the throne has light on it */
  const ven=H.items.find(i=>i.layer==='focus'&&i.kind!=='image');
  if(ven&&!lamps.some(l=>l.room==='sanctum'&&Math.hypot(l.x-ven.x,l.z-ven.z)<=l.range*.8))f.push('the throne: no lamp within reach of what is venerated');
  /* the wall of lamps shows its count */
  const tiers=H.items.filter(i=>i.kind==='lamptier');
  if(tiers.length){const want=tiers.reduce((s,i)=>s+i.count,0),pool=L.hall.filter(l=>l.kind==='tier').reduce((s,l)=>s+l.n,0),shown=L.flames.filter(q=>q[3]===.035).length;
   if(shown!==want)f.push('the wall of lamps: '+shown+' flames shown of '+want);if(Math.abs(pool-want)>tiers.length*6)f.push('the wall of lamps: its pools stand for '+pool+' of '+want);}
  return f;};
})(typeof XTEMPLE!=='undefined'?XTEMPLE:require('./88wb-xt-temple-hall.js'),typeof XORDER!=='undefined'?XORDER:require('./88v-xt-orders.js'));
if(typeof module!=='undefined')module.exports=require('./88wb-xt-temple-hall.js');
