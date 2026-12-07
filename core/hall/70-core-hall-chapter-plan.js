// ================================================================= CORE — hall: a chapterhouse set out (KHALL.setOut, frame 'chapter')
// [G data]: plain records and pure functions; no three.js, no DOM. Step C1 of core/hall/PLAN-CHAPTERHOUSES.md: the Order's common
// form as a frame, the way 20-core-hall-plan.js sets out a guild's hall, so the plan's rules, the layout and the lights (20, 30)
// take a chapter as they take a hall, and a kit's spec (40) draws it. From the street (+z) in:
//   the street wall and the parabolic gate between two pylons (frame.gate); the forecourt with the blue pool and the stele of the
//   vow (frame.court: the programme's yard); the front range, split by the inner passage; the square court, its round paving
//   ringing the drum hall at its centre (frame.chapter.inner, .drum); the four ranges round the court on one or two storeys, a
//   gallery on the court side and a flight up; the tower over the back-left corner, the whisper cell sealed at its foot
//   (frame.chapter.tower); the porter's lodge inside the street gate; a regional chapter's lay ward beside the right range
//   (range 'ward': the infirmary, the workshop, the stable, the lay quarters, the stores) across a lane.
//   frame.chapter {drum {x, z, r, h}, inner {x0, x1, z0, z1, cx, cz, r}, tower {x0, x1, z0, z1, h}, pool {x, z, r}, stele {x, z},
//                  passage {x0, x1, z0, z1}, ward}
// The court grows until every room fits on its ranges; rooms are rectangles of the range's depth, one after another along it.
(function(root){
 'use strict';
 const K=root.KHALL||(typeof KHALL!=='undefined'?KHALL:null);if(!K||!K.chapter||!K.setOut)throw new Error('core/hall: 10-60 first');
 const r2=v=>Math.round(v*100)/100;
 const DEPTH={priory:6,chapter:7,regional:8,cell:6},STOREYS={cell:1,priory:1,chapter:2,regional:2};
 const WARD={infirmary:1,workshop:1,stable:1,stores:1};
 function rec(r,range,level,x0,x1,z0,z1,y,h,face){const door=face==='S'?[r2((x0+x1)/2),z1]:face==='N'?[r2((x0+x1)/2),z0]:face==='E'?[x1,r2((z0+z1)/2)]:[x0,r2((z0+z1)/2)];
  return Object.assign({id:r.id,name:r.name,range,level,x0:r2(x0),x1:r2(x1),z0:r2(z0),z1:r2(z1),y:r2(y),h:r2(h),area:r2((x1-x0)*(z1-z0)),need:r.area,holds:r.holds,own:!!r.own,
   apart:r.apart==null?null:r.apart,door,face},r.sealed?{sealed:true}:{},r.group?{group:r.group}:{});}
 function setOutChapter(P){const rk=P.rank,D=DEPTH[rk],S=STOREYS[rk],plinth=.45,h0=3.8,h1=3.4,lv=[plinth,plinth+h0],hh=[h0,h1],reg=rk==='regional';
  const by={};for(const r of P.rooms)by[r.id]=r;
  const drumA=by.drum?by.drum.area:by.reading.area,side=Math.sqrt(drumA),r=r2(side/Math.SQRT2+.3),drumH=r2(Math.max(5.5,Math.min(9,4.5+side*.25)));
  const gp=3.4,ring=3.2,gal=2.2;
  /* which rooms go where: the drum (or a cell's reading room) at the court's centre; the whisper cell in the tower; the porter at
     the street gate; a regional chapter's ward rooms in the ward; ground first for the working rooms, upstairs for the cells */
  const centre=by.drum?'drum':'reading',ward=[],ground=[],upper=[];
  for(const q of P.rooms){if(q.id===centre||q.id==='whisper'||q.id==='porter')continue;
   if(reg&&(WARD[q.id]||q.group==='lay'))ward.push(q);else if(q.group==='cells'||q.id==='guests')(S>1?upper:ground).push(q);else ground.push(q);}
  const len=q=>r2(Math.max(3,Math.ceil(q.area/D*10+.5)/10));
  let Wc=r2(Math.max(2*r+2*ring+2*gal,12)),out=null;
  for(let it=0;it<80&&!out;it++,Wc=r2(Wc+1.5)){
   const X=Wc/2,zc1=0,zc0=-Wc,rooms=[],runs=[];
   /* the runs of each storey: the back range (east of the tower's square), the two wings, the front range's two halves */
   for(let L=0;L<S;L++)runs.push([
    {range:'back',a0:-X,a1:X+D,ax:'x',c0:zc0-D,c1:zc0,face:'S'},
    {range:'left',a0:zc0,a1:zc1,ax:'z',c0:-X-D,c1:-X,face:'E'},
    {range:'right',a0:zc0,a1:zc1,ax:'z',c0:X,c1:X+D,face:'W'},
    {range:'front',a0:-X-D,a1:-gp/2,ax:'x',c0:zc1,c1:zc1+D,face:'N'},
    {range:'front',a0:gp/2,a1:X+D,ax:'x',c0:zc1,c1:zc1+D,face:'N'}]);
   /* dealt round the court: each room tries the next run first, so every range has rooms */
   const nxt=[0,0],put=(q,L)=>{const R=runs[L],n=R.length;for(let k=0;k<n;k++){const u=R[(nxt[L]+k)%n],l=len(q);if(u.a1-u.a0<l-1e-6)continue;nxt[L]=(nxt[L]+k+1)%n;const a=u.a0;u.a0=r2(u.a0+l);
     rooms.push(u.ax==='x'?rec(q,u.range,L,a,a+l,u.c0,u.c1,lv[L],hh[L],u.face):rec(q,u.range,L,u.c0,u.c1,a,a+l,lv[L],hh[L],u.face));return true;}return false;};
   let ok=true;
   for(const q of ground)if(!put(q,0)&&!(S>1&&put(q,1))){ok=false;break;}
   if(ok)for(const q of upper)if(!(S>1?put(q,1):false)&&!put(q,0)){ok=false;break;}
   if(!ok)continue;
   /* the tower over the back-left corner, the whisper cell at its foot */
   const tw={x0:r2(-X-D),x1:r2(-X),z0:r2(zc0-D),z1:r2(zc0)};
   if(by.whisper)rooms.push(rec(by.whisper,'tower',0,tw.x0,tw.x1,tw.z0,tw.z1,plinth,h0,'E'));
   /* the drum at the court's centre */
   const cz=r2((zc0+zc1)/2),hs=side/2;rooms.push(rec(by[centre],'drum',0,-hs,hs,cz-hs,cz+hs,plinth,drumH,'S'));
   /* the forecourt, the street wall, the gate, the porter's lodge inside it */
   const W=Wc+2*D,Df=r2(Math.max(9,P.yard.area/W+.01)),zF=r2(zc1+D+Df),gw=P.yard.gate;
   if(by.porter)rooms.push(rec(by.porter,'lodge',0,gw/2+.6,gw/2+.6+3,zF-3,zF,plinth*.5,3,'W'));
   /* a regional chapter's ward: a range across a 6 m lane from the right range, as long as its rooms need, single storey */
   const ranges=[],wx0=r2(X+D+6),Dw=D;let wz=zc1+D;
   if(ward.length){for(const q of ward){const l=len(q);rooms.push(rec(q,'ward',0,wx0,wx0+Dw,wz-l,wz,plinth,h0,'W'));wz=r2(wz-l);}
    ranges.push({id:'ward',x0:wx0,x1:r2(wx0+Dw),z0:wz,z1:r2(zc1+D),levels:[h0]});}
   const L2=S>1?[h0,h1]:[h0];
   ranges.unshift({id:'back',x0:r2(-X),x1:r2(X+D),z0:r2(zc0-D),z1:r2(zc0),levels:L2},{id:'left',x0:r2(-X-D),x1:r2(-X),z0:r2(zc0),z1:r2(zc1),levels:L2},
    {id:'right',x0:r2(X),x1:r2(X+D),z0:r2(zc0),z1:r2(zc1),levels:L2},{id:'front',x0:r2(-X-D),x1:r2(X+D),z0:r2(zc1),z1:r2(zc1+D),levels:L2},
    {id:'tower',x0:tw.x0,x1:tw.x1,z0:tw.z0,z1:tw.z1,levels:L2},{id:'drum',x0:r2(-hs),x1:r2(hs),z0:r2(cz-hs),z1:r2(cz+hs),levels:[drumH]});
   if(by.porter)ranges.push({id:'lodge',x0:r2(gw/2+.6),x1:r2(gw/2+3.6),z0:r2(zF-3),z1:zF,levels:[3]});
   const towerH=r2(plinth+h0+(S>1?h1:0)+(rk==='priory'?6:8));
   const xm=Math.max(X+D,ward.length?wx0+Dw:0),zmin=Math.min(zc0-D,wz);
   const lot={w:Math.ceil(2*xm+4),d:Math.ceil(zF-zmin+5)};
   const stair=S>1?{x0:r2(-X+gal),x1:r2(-X+gal+5.6),z0:r2(zc1-gal-1.7),z1:r2(zc1-gal-.1),y0:plinth,y1:r2(plinth+h0),w:1.6}:null;
   out={lot,frame:{kind:'chapter',storeys:S,D,heights:{plinth,h0,h1},scale:1,court:{x0:r2(-W/2),x1:r2(W/2),z0:r2(zc1+D),z1:zF},
    gate:{x0:r2(-gw/2),x1:r2(gw/2),z:zF,w:gw,h:r2(Math.max(3.6,gw*1.35))},span:r2(2*xm),depth:r2(zF-zmin),ranges,rooms,loggias:[],stair,
    gallery:S>1?{y:r2(plinth+h0),w:gal}:null,reuseOwed:null,shell:null,prog:P,
    chapter:{drum:{x:0,z:cz,r,h:drumH,cone:r2(r*.75)},inner:{x0:r2(-X),x1:r2(X),z0:r2(zc0),z1:r2(zc1),cx:0,cz,r:r2(X-gal)},
     tower:Object.assign(tw,{h:towerH,form:P.tower}),pool:{x:0,z:r2(zc1+D+Df*.45),r:r2(Math.min(3.2,Df*.28))},stele:{x:r2(-W/4),z:r2(zc1+D+Df*.45)},
     passage:{x0:r2(-gp/2),x1:r2(gp/2),z0:r2(zc1),z1:r2(zc1+D)},ward:ward.length?{lane:[r2(X+D),wx0]}:null}}};}
  if(!out)throw new Error('KHALL.setOut: '+P.id+' does not fit its court');
  return out;}
 /* the rules a chapter adds to the plan's */
 Object.assign(K.PLAN_RULES,{
  'a chapter: the drum hall stands clear in its court, the round walk round it':H=>{const C=H.frame.chapter;if(!C)return[];const I=C.inner,d=C.drum,bad=[];
   if(d.x-d.r<I.x0+2.2-.01||d.x+d.r>I.x1-2.2+.01||d.z-d.r<I.z0+2.2-.01||d.z+d.r>I.z1-2.2+.01)bad.push('the drum hall runs into the galleries');return bad;},
  'a chapter: the whisper cell is under the tower, sealed':H=>{const C=H.frame.chapter;if(!C)return[];const w=H.frame.rooms.find(q=>q.id==='whisper');
   if(H.frame.prog.rank==='cell')return w?['a cell with a radio']:[];if(!w)return['no whisper cell'];const t=C.tower;
   return w.range==='tower'&&w.level===0&&w.sealed&&w.x0>=t.x0-.01&&w.x1<=t.x1+.01&&w.z0>=t.z0-.01&&w.z1<=t.z1+.01?[]:['the whisper cell is not sealed under the tower'];},
  'a chapter: the forecourt holds the pool, the gate is on the street':H=>{const C=H.frame.chapter;if(!C)return[];const c=H.frame.court,p=C.pool,g=H.frame.gate,bad=[];
   if(p.x-p.r<c.x0||p.x+p.r>c.x1||p.z-p.r<c.z0||p.z+p.r>c.z1)bad.push('the pool is not in the forecourt');if(Math.abs(g.z-c.z1)>.01)bad.push('the gate is not in the street wall');return bad;}});
 const setOut0=K.setOut;
 K.setOut=(P,o)=>P&&P.kind==='chapter'?setOutChapter(P):setOut0(P,o);
 K.setOutChapter=setOutChapter;
 if(typeof module!=='undefined'&&module.exports)module.exports=K;
})(typeof window!=='undefined'?window:typeof globalThis!=='undefined'?globalThis:this);
