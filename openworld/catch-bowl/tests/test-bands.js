// node openworld/catch-bowl/tests/test-bands.js: the Bowl's bands' year (openworld/catch-bowl/PLAN-BANDS.md, stage B0), each check
// with its negative (tools/ktest.js): every camp fully pitched with no two boxes overlapping; the year one unbroken run of ops;
// the summer pasture through the dead heat and home before the cool months' work; the market party back before the Train's
// salt season; every tent's load on enough camels; the marches on their legs; the same year twice.
'use strict';
const T=require('../../../tools/ktest.js')(__filename);
const {bake,X}=require('../tools/bake_bands.js');
const hyp=Math.hypot;
const corners=r=>{const c=Math.cos(r.ry),s=Math.sin(r.ry),hw=r.w/2,hd=r.d/2;return [[-hw,-hd],[hw,-hd],[hw,hd],[-hw,hd]].map(([u,v])=>[r.x+u*c+v*s,r.z-u*s+v*c]);};
const axes=P=>[0,1].map(i=>{const a=P[i],b=P[i+1],dx=b[0]-a[0],dz=b[1]-a[1],l=hyp(dx,dz)||1;return [-dz/l,dx/l];});
const sat=(A,B,slack)=>{for(const ax of axes(A).concat(axes(B))){const pa=A.map(p=>p[0]*ax[0]+p[1]*ax[1]),pb=B.map(p=>p[0]*ax[0]+p[1]*ax[1]);
  if(Math.max(...pa)<Math.min(...pb)+slack||Math.max(...pb)<Math.min(...pa)+slack)return false;}return true;};
const overlaps=recs=>{let n=0;const C=recs.map(corners);for(let i=0;i<recs.length;i++)for(let j=i+1;j<recs.length;j++)if(sat(C[i],C[j],.5))n++;return n;};
const Y=X.calendar.year;
const stateAt=(b,t)=>b.ops.find(o=>o.t0<=t&&t<o.t1);

// 1. every camp pitched in full, no two boxes overlapping
{const camps=X.bands.flatMap(b=>Object.values(b.camps));
 const short=camps.reduce((s,c)=>s+c.short.length,0),ov=camps.reduce((s,c)=>s+overlaps(c.records),0);
 T.ok(camps.length+' camps, every tent and pen pitched ('+short+' short), none overlapping ('+ov+')',short===0&&ov===0);
 const c=camps[0],bad=c.records.concat([Object.assign({},c.records[3],{id:'dup',x:c.records[3].x+1})]);
 T.neg('a tent pitched over another is caught',r=>overlaps(r)===0,bad,c.records);}

// 2. the year one unbroken run: every op begins where the last ended, from day 0 to day 370
{const gaps=ops=>{let g=0;for(let i=1;i<ops.length;i++)if(ops[i].t0!==ops[i-1].t1)g++;return g+(ops[0].t0!==0?1:0)+(ops[ops.length-1].t1<(Y+X.calendar.up)*1440?1:0);};
 const n=X.bands.reduce((s,b)=>s+gaps(b.ops),0);
 T.ok('each band\'s year is one unbroken run of '+X.bands.map(b=>b.ops.length).join(', ')+' ops',n===0);
 const o=X.bands[0].ops,broken=o.slice(0,5).concat(o.slice(6));
 T.neg('a missing op is caught',ops=>gaps(ops)===0,broken,o);}

// 3. the dead heat on the summer pasture, the cool months' work at home; the season marches leave from the base
{const where=(b,day)=>{const s=stateAt(b,day*1440);return s&&s.camp?s.camp.split('.')[0]:(s?s.op:'?');};
 const right=b=>where(b,20)==='summer'&&where(b,80)==='summer'&&where(b,100)==='winter'&&where(b,300)==='winter'&&where(b,2)==='winter';
 T.ok('every band is on its summer pasture through the dead heat (days 20-80) and home by day 100',X.bands.every(right),X.bands.map(b=>[20,80,100,300].map(d=>where(b,d)).join('/')).join('; '));
 const lazy=Object.assign({},X.bands[0],{ops:X.bands[0].ops.map(o=>o.camp?Object.assign({},o,{camp:o.camp.replace('summer','winter')}):o)});
 T.neg('a band that never goes up is caught',right,lazy,X.bands[0]);
 const fromBase=b=>b.ops.every((o,i)=>!(o.op==='march'&&(o.leg==='up'||o.leg==='down')&&o.s0===0)||b.ops[i-1].camp===(o.leg==='up'?'winter.base':'summer.base'));
 T.ok('the season marches strike at the base the track leaves from',X.bands.every(fromBase));}

// 4. the market party back before the salt season (day 300); the herd's sale is the tune's one in fifty
{const back=p=>p.home<300*1440&&p.arrive>p.leave&&p.depart>p.arrive&&p.home>p.depart;
 T.ok('each market party reaches Jabal and is home before day 300 ('+X.bands.map(b=>(b.party.home/1440).toFixed(1)).join(', ')+')',X.bands.every(b=>back(b.party)));
 T.neg('a party home after the salt season opens is caught',back,Object.assign({},X.bands[0].party,{home:310*1440}),X.bands[0].party);}

// 5. the loads on the camels: every tent's kg within its camels' 160 each
{const fits=ts=>ts.every(t=>t.camels*X.calendar.camel_kg>=t.load.kg);
 const all=X.bands.flatMap(b=>b.tents);
 T.ok('every load is on enough camels ('+X.bands[0].herd.pack+' pack camels a band, '+all.filter(t=>!t.pen).reduce((s,t)=>s+t.load.kg,0)/4+' kg a band)',fits(all));
 T.neg('a tent short of a camel is caught',fits,[Object.assign({},all[0],{camels:all[0].camels-1})],all);}

// 6. every march on a leg the band has, its stretch within the leg's length
{const onLegs=b=>b.ops.filter(o=>o.op==='march').every(o=>b.legs[o.leg]&&o.s1<=(b.legs[o.leg].km||hyp(b.legs[o.leg].pts[1][0]-b.legs[o.leg].pts[0][0],b.legs[o.leg].pts[1][1]-b.legs[o.leg].pts[0][1])/1000)+.05);
 T.ok('every march is on one of its band\'s legs and within it',X.bands.every(onLegs));
 const odd=Object.assign({},X.bands[1],{ops:X.bands[1].ops.map(o=>o.op==='march'?Object.assign({},o,{leg:'nowhere'}):o)});
 T.neg('a march on no leg is caught',onLegs,odd,X.bands[1]);}

// 8. living off the land (B3): the books close, nothing short
{const closes=L=>Object.values(L.books).every(r=>Math.abs(r.residual)<1e-6)&&Object.keys(L.short).length===0;
 T.ok('the books of each band close to 0 on every good, no staple short ('+X.bands.map(b=>b.living.runs.length).join(', ')+' supply runs a year)',X.bands.every(b=>closes(b.living)));
 const L=X.bands[0].living,leak=Object.assign({},L,{books:Object.assign({},L.books,{grain:Object.assign({},L.books.grain,{residual:12})})});
 T.neg('a leak in the grain is caught',closes,leak,L);}

// 9. the pasture: every camp's ledger closes, the herd never eats grass that is not there, and a grazing move leaves a
//    spent pasture for one with grass standing
{const led=L=>Object.values(L.fodder).every(f=>Math.abs(f.residual)<1e-6&&f.short===0&&f.closing<=f.cap+1e-6);
 T.ok('the pasture ledger of every camp closes with nothing eaten that was not standing',X.bands.every(b=>led(b.living)));
 const moves=b=>{let bad=0,n=0,c=0;b.ops.forEach((o,i)=>{if(o.op!=='camped')return;const m=b.ops.slice(i+1).find(q=>q.op==='march'),nx=b.ops.slice(i+1).find(q=>q.op==='camped');
   if(m&&m.why==='to fresh grass'&&nx){n++;if(!(o.g1<.05&&nx.g0>.5))bad++;}
   if(m&&m.why==='to clean ground'&&nx){c++;if(!((o.t1-o.t0)/1440>59&&nx.g0>.5))bad++;}});return {bad,n,c};};
 const M=X.bands.map(moves);
 T.ok('every move to fresh grass ('+M.map(m=>m.n).join(', ')+' a year) leaves a pasture under 5 % for one over half grown; the rest ('+M.map(m=>m.c).join(', ')+') leave a ground held sixty days',M.every(m=>m.bad===0&&m.n+m.c>0)&&M[0].n>0);
 const b0=X.bands[0],k=b0.ops.findIndex((o,i)=>o.op==='camped'&&b0.ops[i+2]&&b0.ops[i+2].why==='to fresh grass');
 const early=Object.assign({},b0,{ops:b0.ops.map((o,i)=>i===k?Object.assign({},o,{g1:.6}):o)});
 T.neg('a band leaving good grass is caught',b=>moves(b).bad===0,early,b0);}

// 10. water and fuel: the donkeys' trips carry the day's water, the water point is within a walk of every camp
{const wet=b=>b.living.water.trips*b.living.water.donkeys*b.living.water.l_donkey>=b.living.water.l_day&&Object.values(b.camps).every(c=>c.water&&c.water.m>50&&c.water.m<=3500);
 T.ok('the donkeys carry the water of each band ('+X.bands.map(b=>b.living.water.l_day+' l in '+b.living.water.trips+' trips').join(', ')+'), every camp within a walk of its water',X.bands.every(wet));
 const dry=Object.assign({},X.bands[0],{living:Object.assign({},X.bands[0].living,{water:Object.assign({},X.bands[0].living.water,{trips:1})})});
 T.neg('a band short of water is caught',wet,dry,X.bands[0]);}

// 7. the same year twice
T.ok('the same year twice',JSON.stringify(bake())===JSON.stringify(X));

T.done();
