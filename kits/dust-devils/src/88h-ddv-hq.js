/* ================================================================= DUST-DEVILS: the HQ laid on its canyon (88h; PLAN.md, DD3)
   [draw]. DDVFIX.hq (core/camp 52's outlaw HQ programme on the canyon form) for a season and a stage, DDVFIX.plan for its pieces;
   each piece drawn where the plan lays it, fronts to the mouth, between two lines of granite tors that stand for the canyon's walls.
   The defs: ddv-hq-summer (the Crow's Table) and ddv-hq-winter (the Thorn); o.stage picks the stage (default established).
   After 52 and 60 (core/camp), which the record calls. A camp's rooms are each piece's own (the single defs carry them). */
const DDV_HQ_LAST={};
function ddvHqLay(season,stage){const rec=DDVFIX.hq({season,stage}),pl=DDVFIX.plan(rec);if(rec.error||pl.error)return{error:rec.error||pl.error,rec,pl};
 let x0=1e9,x1=-1e9,z0=1e9,z1=-1e9;for(const p of pl.pieces){const r=Math.max(p.w,p.d)/2;x0=Math.min(x0,p.x-r);x1=Math.max(x1,p.x+r);z0=Math.min(z0,p.z-r);z1=Math.max(z1,p.z+r);}
 return{rec,pl,box:[x0,z0,x1,z1]};}
function ddvHqDims(season){let w=0,d=0;for(const st of['foothold','established','surge']){const L=ddvHqLay(season,st);if(L.error)continue;
  w=Math.max(w,2*Math.max(-L.box[0],L.box[2])+12);d=Math.max(d,L.box[3]-L.box[1]+12);}return{w:Math.ceil(w),d:Math.ceil(d)};}
function ddvHqDraw(season,o){const stage=o&&o.stage||'established',L=ddvHqLay(season,stage);DDV_HQ_LAST[season]=L;if(L.error)return;
 const cz=(L.box[1]+L.box[3])/2,cw=L.pl.width,len=L.box[3]-L.box[1];
 W(0,0,-cz,0,()=>{
  /* the canyon's walls: tors in two lines outside the lookouts */
  const n=Math.max(4,Math.round(len/14));for(const s of[-1,1])for(let i=0;i<n;i++){const z=L.box[1]+2+i*(len-4)/(n-1);ddvTor(s*(cw/2+16+(i%3)),z,2.4+(i%2)*.8,i+(s>0?7:0));}
  for(const p of L.pl.pieces)W(p.x,0,p.z,p.ry,()=>DDV_DRAW[p.piece](o&&o.state==='shattered'?{state:'shattered'}:{}));});
 DDK.drawn.push({id:'hq-'+season,key:'ddv-hq-'+season,state:stage,pieces:L.pl.pieces.length});}
if(typeof defBuilding==='function')for(const season of['summer','winter']){const S=DDVFIX.SITES[season],key='ddv-hq-'+season,dm=ddvHqDims(season);DDV_HQ_DEFS.push(key);
 defBuilding({key,name:'Dust-Devil HQ at '+(season==='summer'?'the Crows Table, summer':'the Thorn, winter'),seed:season==='summer'?9634:9635,cut:false,w:dm.w,d:dm.d,h:9,budget:1500000,
  tags:{types:['military'],wealth:'poor',style:'dustdevil',role:'hq'},front:{x:0,yaw:0},
  note:'The Dust-Devils\' '+season+' HQ, '+S.name+' ('+S.ground+'): core/camp\'s outlaw HQ programme on the canyon form, laid by DDVFIX.plan (kits/dust-devils/PLAN.md, DD3)',
  build(o){if(typeof CURREC!=='undefined'&&CURREC){CURREC.ddvHq=season;CURREC.ix={skip:'a camp: each piece carries its own rooms on the single defs'};}ddvHqDraw(season,o);}});}
