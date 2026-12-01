// node settlements/mantis/test-mn-town.js: Mantis on core/city and its incense village on core/hamlet (stage M0,
// settlements/mantis/PLAN.md section 7), each check with a negative (tools/ktest.js): no two lots overlap and none stands in a
// street, every lot on ground it can stand on and above the lake, the three fabrics each in its quarter, the gates on the
// avenues and on the ground bake's roads, the wall open to the lake and run down to the water, the garden plots clear, the
// census the tune's; the village's buildings, its groves and trees, its yield, its lane to the merchant quarter, its books
// closing; the crop records; the same records twice and the baked file fresh.
'use strict';
const fs=require('fs'),path=require('path'),vm=require('vm');
const T=require('../../tools/ktest.js')(__filename);
const L=require('./mn-load.js');
const X=L.make(),W=X.town,V=X.incense,M=L.META;
const hyp=Math.hypot,corners=MN_TOWN.cornersOf,sat=MN_TOWN.crosses;
const overlaps=lots=>{const out=[],C=lots.map(corners);for(let i=0;i<lots.length;i++)for(let j=i+1;j<lots.length;j++)
  if(hyp(lots[i].x-lots[j].x,lots[i].z-lots[j].z)<(lots[i].w+lots[i].d+lots[j].w+lots[j].d)/2&&sat(C[i],C[j],.25))out.push([lots[i].id,lots[j].id]);return out;};
const segD=(x,z,a,b)=>{const dx=b[0]-a[0],dz=b[1]-a[1],l2=dx*dx+dz*dz||1e-9,t=Math.max(0,Math.min(1,((x-a[0])*dx+(z-a[1])*dz)/l2));return hyp(x-a[0]-t*dx,z-a[1]-t*dz);};
const toLine=(x,z,P)=>{let d=1e9;for(let i=1;i<P.length;i++)d=Math.min(d,segD(x,z,P[i-1],P[i]));return d;};
const inPoly=(x,z,P)=>{let c=false;for(let i=0,j=P.length-1;i<P.length;j=i++){const a=P[i],b=P[j];if((a[1]>z)!==(b[1]>z)&&x<(b[0]-a[0])*(z-a[1])/(b[1]-a[1])+a[0])c=!c;}return c;};
const LAKE=M.lake.level_m,streets=W.ways.filter(w=>w.cls!=='lane');

// 1. no overlaps; no lot in a street
{const ov=overlaps(W.lots);
 T.ok('no two of Mantis\'s '+W.lots.length+' lots overlap ('+W.dropped.length+' dropped)',ov.length===0&&W.dropped.length<=12,ov.slice(0,6).map(p=>p.join(' x ')).join(', '));
 const a=W.lots[40];
 T.neg('a lot laid over another is caught',lots=>overlaps(lots).length===0,W.lots.concat([Object.assign({},a,{id:a.id+'.dup',x:a.x+1})]),W.lots);
 const inStreet=lots=>lots.filter(r=>corners(r).concat([[r.x,r.z]]).some(p=>streets.some(w=>toLine(p[0],p[1],w.pts)<w.w/2-.3)));
 const bad=inStreet(W.lots);
 T.ok('no lot stands in a street ('+streets.length+' streets)',bad.length===0,bad.slice(0,4).map(r=>r.id).join(', '));
 const av=streets.find(w=>w.cls==='avenue'),mid=av.pts[1];
 T.neg('a lot set down on an avenue is caught',lots=>inStreet(lots).length===0,[Object.assign({},a,{x:mid[0],z:mid[1]})],[a]);}

// 2. every lot on ground it can stand on: inside the wall's line, over the lake, the fall under its footprint 2.5 m at most
{const fall=r=>{const h=corners(r).map(p=>L.ground(p[0],p[1]));return Math.max(...h)-Math.min(...h);};
 const off=lots=>lots.filter(r=>!inPoly(r.x,r.z,W.zone)||L.ground(r.x,r.z)<LAKE+2||fall(r)>2.5);
 const worst=Math.max(...W.lots.map(fall)),low=Math.min(...W.lots.map(r=>L.ground(r.x,r.z)));
 T.ok('every lot is inside the wall, over the lake (the lowest '+(low-LAKE).toFixed(1)+' m over it) and on a fall of 2.5 m or less (the worst '+worst.toFixed(2)+' m)',
  off(W.lots).length===0,off(W.lots).slice(0,4).map(r=>r.id+' '+r.key).join(', '));
 T.neg('a lot moved into the lake is caught',lots=>off(lots).length===0,[Object.assign({},W.lots[0],{x:-1100,z:0})],[W.lots[0]]);
 const serai=Object.assign({},W.lots[0],{w:96,d:72,x:640,z:-40,ry:0});
 T.neg('Yuni\'s 96 m serai on the bare slope is caught (it wants its terrace: stage M2)',lots=>off(lots).length===0,[serai],[W.lots[0]]);}

// 3. three fabrics, each in its quarter: the houses and shops of a quarter are its own kit's
{const KITQ={old:'dasri',lake:'dasri',gardens:'dasri',yuni:'yuni',izani:'iziz-vernacular'};
 const share=lots=>{const out={};for(const q of MN_TOWN.QUARTERS){const mine=lots.filter(r=>r.district===q&&!r.civic);out[q]=mine.filter(r=>L.KIT[r.key]===KITQ[q]).length/Math.max(1,mine.length);}return out;};
 const S=share(W.lots),good=s=>MN_TOWN.QUARTERS.every(q=>s[q]>=.97);
 T.ok('each quarter is built of its own kit ('+MN_TOWN.QUARTERS.map(q=>q+' '+KITQ[q]+' '+(S[q]*100).toFixed(1)+' %').join(', ')+')',good(S));
 T.neg('an old town built of Yuni\'s houses is caught',lots=>good(share(lots)),W.lots.map(r=>r.district==='old'&&!r.civic?Object.assign({},r,{key:'mid_djenne_house'}):r),W.lots);
 const kits=new Set(W.lots.map(r=>L.KIT[r.key]));
 T.ok('every key is a piece of one of the three kits ('+Object.keys(W.census.byKey).length+' keys)',W.lots.every(r=>L.KIT[r.key])&&kits.size===3);}

// 4. the gates: each on its avenue's end, on the wall's line, where the ground bake's road begins; the strand at the Lake Street's end
{const av=W.ways.filter(w=>w.cls==='avenue');
 const onAv=g=>av.some(w=>hyp(w.pts[w.pts.length-1][0]-g.x,w.pts[w.pts.length-1][1]-g.z)<16);
 const road={'mn.gate.caravan':'caravan','mn.gate.izani':'izani','mn.gate.north':'north'};
 const onRoad=g=>{const t=M.tracks[road[g.id]],b=M.gates[road[g.id]];return hyp(t[0][0]-g.x,t[0][1]-g.z)<1&&hyp(b.x-g.x,b.z-g.z)<1;};
 T.ok('the three gates stand on their avenues\' ends and where the ground bake\'s roads begin (the two zone formulas agree)',W.gates.length===3&&W.gates.every(g=>onAv(g)&&onRoad(g)),
  W.gates.filter(g=>!(onAv(g)&&onRoad(g))).map(g=>g.id).join(', '));
 T.neg('a gate 60 m along the wall from its avenue is caught',g=>onAv(g)&&onRoad(g),Object.assign({},W.gates[0],{z:W.gates[0].z+60}),W.gates[0]);
 T.ok('the Lake Street ends on the strand, '+(W.strand.y-LAKE).toFixed(1)+' m over the water',onAv(W.strand)&&W.strand.y>LAKE+2&&W.strand.y<LAKE+12);}

// 5. the wall: built round the town, open where it faces the lake, a wing from each end down to the water
{const ring=W.wall.filter(w=>!w.wing),wings=W.wall.filter(w=>w.wing),C=W.centre;
 const west=w=>{const m=[(w.a[0]+w.b[0])/2,(w.a[1]+w.b[1])/2];return m[0]<C[0]&&Math.abs(Math.atan2(m[1]-C[1],-(m[0]-C[0])))<.5;};
 const open=ws=>ws.filter(w=>!w.wing&&west(w)).length===0;
 T.ok('the wall ('+ring.length+' runs) leaves the lake side open',open(W.wall)&&ring.length>60&&ring.length<96);
 T.neg('a run built across the strand is caught',open,W.wall.concat([{id:'x',a:[C[0]-700,C[1]-8],b:[C[0]-700,C[1]+8]}]),W.wall);
 const tips=['n','s'].map(k=>wings.filter(w=>w.id.indexOf('.wing.'+k+'.')>0).map(w=>Math.min(w.ya,w.yb)).sort((a,b)=>a-b)[0]);
 const wet=t=>t.every(y=>y<LAKE+1.2);
 T.ok('both wings run down to the water ('+wings.length+' runs; their ends at '+tips.map(y=>(y-LAKE).toFixed(2)).join(' and ')+' m over the level)',wings.length>20&&wet(tips));
 T.neg('a wing that stops on the slope is caught',wet,[tips[0],LAKE+9],tips);
 const gated=W.gates.every(g=>W.wall.some(w=>w.gate===g.id));
 T.ok('each gate has its run of the wall, and '+W.towers.length+' towers stand on the built line',gated&&W.towers.length>=8);}

// 6. the walled gardens' plots: clear of every lot and street, inside the wall, dates the most
{const clash=fs2=>fs2.filter(f=>{const C=corners(f);return !inPoly(f.x,f.z,W.zone)||W.lots.some(r=>hyp(r.x-f.x,r.z-f.z)<(r.w+r.d+f.w+f.d)/2&&sat(C,corners(r),0))||
   streets.some(w=>toLine(f.x,f.z,w.pts)<w.w/2+Math.min(f.w,f.d)/2-.5);});
 const by=W.fields.reduce((a,f)=>(a[f.crop]=(a[f.crop]||0)+1,a),{});
 T.ok(W.fields.length+' garden plots ('+JSON.stringify(by)+'), none on a lot or a street',W.fields.length>=150&&clash(W.fields).length===0&&by.dates>by.figs&&by.figs>0,
  clash(W.fields).slice(0,4).map(f=>f.id).join(', '));
 const h=W.lots.find(r=>r.district==='old');
 T.neg('a plot laid over a house is caught',fs2=>clash(fs2).length===0,[Object.assign({},W.fields[0],{x:h.x,z:h.z})],[W.fields[0]]);}

// 7. the census: the tune's 15,000 within a twentieth, each district within a quarter of the blueprint's
{const want=MN_TOWN.WANT,tune=L.TUNE_PLACE.people;
 const good=c=>Math.abs(c.people-tune)<=tune*.05&&MN_TOWN.QUARTERS.every(q=>Math.abs((c.byDistrict[q]||0)-want[q])<=want[q]*.25);
 T.ok('the census: '+W.census.people+' people in '+W.census.buildings+' buildings (the tune\'s '+tune+'); '+MN_TOWN.QUARTERS.map(q=>q+' '+W.census.byDistrict[q]+'/'+want[q]).join(', '),good(W.census));
 T.neg('a town of 23,308 is caught',good,Object.assign({},W.census,{people:23308}),W.census);
 const need=['resin-khan','serai','fish-landing','boatyard','market','shrine','merchant-tower','counting-house','resin-store','well','cistern','house-seat'];
 const has=lots=>need.every(r=>lots.some(l=>l.role===r));
 T.ok('the town has its resin khan, serais, fish landing, boatyard, markets, shrine, merchant towers, counting houses, resin stores, wells, cistern and the three houses\' seats',
  has(W.lots)&&new Set(W.lots.filter(l=>l.role==='house-seat').map(l=>l.house)).size===3,need.filter(r=>!W.lots.some(l=>l.role===r)).join(', '));
 T.neg('a town without its resin stores is caught',has,W.lots.filter(l=>l.role!=='resin-store'),W.lots);}

// 8. Jruf al-Insans: a village on core/hamlet in the hinterland, its buildings clear of each other and on gentle ground
{const C=V.census,far=hyp(V.site.x-W.centre[0],V.site.z-W.centre[1]);
 const slope=(x,z)=>hyp((L.ground(x+6,z)-L.ground(x-6,z))/12,(L.ground(x,z+6)-L.ground(x,z-6))/12);
 const steep=lots=>lots.filter(r=>corners(r).some(p=>slope(p[0],p[1])>.2));
 T.ok(V.name+': '+C.people+' people in '+C.households+' households, '+C.buildings+' buildings, '+(far/1000).toFixed(1)+' km from the souq, outside the wall',
  C.people>=280&&C.people<=380&&far>5000&&far<9500&&!inPoly(V.site.x,V.site.z,W.zone)&&V.lots.reduce((s,l)=>s+l.people,0)===C.people);
 T.ok('no two of the village\'s buildings overlap, none on ground steeper than 20 %',overlaps(V.lots).length===0&&steep(V.lots).length===0,
  overlaps(V.lots).length+' pairs, '+steep(V.lots).length+' steep');
 T.neg('a village building laid on another is caught',lots=>overlaps(lots).length===0,V.lots.concat([Object.assign({},V.lots[5],{id:'dup'})]),V.lots);
 const roles=lots=>['sorting-floor','resin-store','carriers','well','watch','factor'].every(r=>lots.some(l=>l.role===r));
 const factor=V.lots.find(l=>l.role==='factor');
 T.ok('the village has its sorting floors, resin stores, carriers\' compounds, wells and watch post, and the factor\'s house is the Izani house\'s ('+(factor&&factor.key)+')',
  roles(V.lots)&&factor&&L.KIT[factor.key]==='iziz-vernacular'&&V.lots.filter(l=>l!==factor).every(l=>L.KIT[l.key]==='dasri'));
 T.neg('a village without its sorting floors is caught',roles,V.lots.filter(l=>l.role!=='sorting-floor'),V.lots);}

// 9. the groves: parcels within the tappers' reach, off the lane and the highway, none on another, the trees inside their parcel
{const G=V.groves,roads=[M.tracks.village,M.tracks.izani_south];
 const out=gs=>gs.filter(g=>{const d=hyp(g.x-V.site.x,g.z-V.site.z);return d<200||d>1760||roads.some(P=>toLine(g.x,g.z,P)<g.w*.6);});
 const dup=gs=>{const seen=new Set();let n=0;for(const g of gs){const k=g.x+'|'+g.z;if(seen.has(k))n++;seen.add(k);}return n;};
 T.ok(G.length+' grove parcels within reach of the village, off the lane and the highway, none on another',G.length>150&&out(G).length===0&&dup(G)===0,out(G).slice(0,4).map(g=>g.id).join(', '));
 const onLane=M.tracks.village[8];
 T.neg('a parcel laid on the lane is caught',gs=>out(gs).length===0,[Object.assign({},G[0],{x:onLane[0],z:onLane[1]})],[G[0]]);
 const stray=ts=>ts.filter((t,i)=>{const g=G.find(q=>q.id===t.grove);return !g||t.pts.length!==g.trees||t.pts.some(p=>Math.abs(p[0]-g.x)>g.w/2||Math.abs(p[1]-g.z)>g.d/2);});
 const n=V.trees.reduce((s,t)=>s+t.pts.length,0),close=ts=>{let m=1e9;for(const t of ts)for(let i=0;i<t.pts.length;i++)for(let j=i+1;j<t.pts.length;j++)m=Math.min(m,hyp(t.pts[i][0]-t.pts[j][0],t.pts[i][1]-t.pts[j][1]));return m;};
 T.ok(n+' trees, every one inside its parcel, none within 4 m of another (the nearest two '+close(V.trees).toFixed(1)+' m apart)',stray(V.trees).length===0&&close(V.trees)>=4);
 T.neg('a tree outside its parcel is caught',ts=>stray(ts).length===0,[Object.assign({},V.trees[0],{pts:V.trees[0].pts.concat([[V.trees[0].pts[0][0]+400,V.trees[0].pts[0][1]]])})],[V.trees[0]]);
 const rest=G.filter(g=>g.resting).length,fr=G.filter(g=>g.crop==='frankincense').length;
 T.ok('a third or so of the '+fr+' frankincense parcels rest this year ('+rest+'); the myrrh ('+(G.length-fr)+' parcels) is never rested',rest>fr*.2&&rest<fr*.45&&G.every(g=>g.crop==='frankincense'||!g.resting));}

// 10. the yield and the tappers: the tapped trees are what the tappers can keep; the resin a year is the trees' own
{const Y=V.yield,K=V.crops,kg=y=>Math.abs(y.kg.frankincense-y.trees.frankincense*K.frankincense.kgTree)<1e-6&&Math.abs(y.kg.myrrh-y.trees.myrrh*K.myrrh.kgTree)<1e-6;
 const kept=(Y.trees.frankincense+Y.trees.myrrh)/K.frankincense.perTapper,tapped=G=>G.filter(g=>!g.resting).reduce((s,g)=>s+g.trees,0);
 T.ok(Y.trees.frankincense+' frankincense and '+Y.trees.myrrh+' myrrh trees tapped by '+V.tappers+' tappers ('+kept.toFixed(1)+' tappers\' worth), giving '+
  Math.round(Y.kg.frankincense)+' kg and '+Math.round(Y.kg.myrrh)+' kg a year',kg(Y)&&kept>=V.tappers*.97&&kept<=V.tappers*1.06&&tapped(V.groves)===Y.trees.frankincense+Y.trees.myrrh&&V.tappers<V.census.focusJobs);
 T.neg('a yield that is not the trees\' own is caught',kg,{trees:Y.trees,kg:{frankincense:Y.kg.frankincense*2,myrrh:Y.kg.myrrh}},Y);
 const make=L.TUNE_PLACE.make.frankincense,share=Y.kg.frankincense/make,fair=s=>s>.05&&s<.4;
 T.ok('the village gives '+(share*100).toFixed(1)+' % of Mantis\'s '+make+' kg of frankincense a year (the tune\'s): one village among the houses\' groves, not all of them',fair(share));
 T.neg('a village tapping more than the whole town makes is caught',fair,Y.kg.frankincense*8/make,share);}

// 11. the lane to the merchant quarter and the year's books
{const ln=V.lane,store=W.lots.find(l=>l.id===ln.at),gate=W.gates.find(g=>g.id===ln.gate);
 const good=l=>{const s=W.lots.find(q=>q.id===l.at);return !!s&&s.role==='resin-store'&&s.district==='izani'&&l.gate==='mn.gate.izani'&&l.km>7&&l.km<11&&l.to===L.TUNE_PLACE.id;};
 T.ok('the lane ('+ln.id+') runs '+ln.km+' km down to the Izani highway, in by the Izani Gate and to a resin store of the merchant quarter ('+(store&&store.id)+', '+
  (store?hyp(store.x-gate.x,store.z-gate.z).toFixed(0):'?')+' m inside the gate); '+ln.minutes+' minutes a way',good(ln)&&(gate.port.trade||[]).indexOf(ln.id)>=0);
 T.neg('a lane that ends at a house in the old town is caught',good,Object.assign({},ln,{at:W.lots.find(l=>l.district==='old'&&!l.civic).id}),ln);
 const B=V.books,closed=b=>b.residual===0&&Object.values(b.goods).every(g=>Math.abs(g.opening+g.tapped-g.carried-g.closing)<1e-9)&&b.short===0&&b.backKg>=b.backNeedKg-1e-6;
 T.ok('the books close: '+Object.entries(B.goods).map(([k,g])=>k+' '+g.tapped+' kg tapped, '+g.carried+' carried, '+g.closing+' in store').join('; ')+'; '+B.trips+
  ' strings of '+ln.beasts+' camels; '+Math.round(B.backKg)+' kg of grain and goods brought back',closed(B)&&Math.abs(B.goods.frankincense.tapped-V.yield.kg.frankincense)<1e-6);
 const cooked=JSON.parse(JSON.stringify(B));cooked.goods.frankincense.carried-=40;
 T.neg('forty kilos of frankincense gone from the books is caught',closed,cooked,B);
 const small=MN_INCENSE.books({tapped:V.yield.kg,beasts:2,load:150,trip:5,backNeed:B.backNeedKg});
 T.neg('a string of two camels cannot carry the village\'s bread back',closed,small,B);
 T.ok('the stores hold the most resin ever waiting ('+B.peakKg+' kg against '+V.yield.storeKg+' kg of room)',B.peakKg<=V.yield.storeKg);
 const dry=[0,100,139,250,300].every(MN_INCENSE.inWindow)&&![150,200,240].some(MN_INCENSE.inWindow),mon=BOWL_TUNE.calendar.windows.monsoon;
 T.ok('the tapping season is the dry months: it stops before the tune\'s monsoon ('+mon.join('-')+') and starts after it',dry&&V.window[1]<=mon[0]&&V.window[0]>=mon[1]);}

// 12. the crop records: myrrh is kits/crops' own; frankincense is not there yet, so Mantis carries the record in the kit's shape
{const ctx={console,Math};ctx.globalThis=ctx;ctx.window=ctx;vm.createContext(ctx);
 for(const f of ['10-crop-core.js','20-crop-records.js'])vm.runInContext(fs.readFileSync(path.join(L.ROOT,'kits','crops','src',f),'utf8'),ctx);
 const has=id=>!!ctx.CROPS.LIST.find(c=>c.id===id),R=V.crops.frankincense.R;
 T.ok('kits/crops has myrrh; it has no frankincense yet, so the record here stands in (when the kit gains it, delete MN_INCENSE.CROPS.frankincense.R: TODO.md)',
  has('myrrh')&&!has('frankincense')&&R[0]==='frankincense'&&ctx.CROPS.LIST.some(c=>c.bucket===R[2]));
 T.neg('a crop the kit lacks is not found',has,'nonesuch','myrrh');}

// 13. the same records twice; the baked file is this layout
{const Y=L.make(),key=Z=>JSON.stringify([Z.town.lots.map(l=>[l.id,l.key,+l.x.toFixed(3),+l.z.toFixed(3)]),Z.incense.lots.map(l=>[l.id,l.key,+l.x.toFixed(3)]),
   Z.incense.groves.map(g=>[g.id,g.crop,g.trees]),Z.incense.trees[7].pts.slice(0,5)]);
 T.ok('the town, the village and the groves are the same twice',key(X)===key(Y));
 const laid=JSON.parse(fs.readFileSync(path.join(L.ROOT,'godot','data','mantis','mantis-laid.json'),'utf8'));
 const same=d=>d.lots.length===W.lots.length+V.lots.length&&d.census.town===W.census.people&&d.village.groves.length===V.groves.length&&d.fields.length===W.fields.length;
 T.ok('godot/data/mantis/mantis-laid.json is this layout ('+laid.lots.length+' lots; node settlements/mantis/bake_mantis.js --check for the bytes)',same(laid));
 T.neg('a stale baked file is caught',same,Object.assign({},laid,{lots:laid.lots.slice(1)}),laid);}

T.done();
