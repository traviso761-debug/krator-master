// Hub 01's machine economy in node: the robot hamlets laid out (8aq7), the economy declared (8aq9), a stretch of days
// stepped minute by minute at the abstract level, and its checks, each with the condition that would fail it.
//   node kits/ancients/targets/hub01/test-hub01-sim.js [days]      -> 'all passed', or the failures (exit 1)
const fs=require('fs'),path=require('path'),vm=require('vm');
const ROOT=path.resolve(__dirname,'..','..','..','..'),DAYS=+(process.argv[2]||120);
const ctx={console,Math,Date};ctx.globalThis=ctx;ctx.window=undefined;vm.createContext(ctx);
const load=f=>vm.runInContext(fs.readFileSync(path.join(ROOT,f),'utf8'),ctx,{filename:f});
['core/rand/08-core-rand.js','core/space/20-core-space.js','core/city/33-city-strategies.js','core/hamlet/10-hamlet-wood.js',
 'core/hamlet/20-hamlet-cultures.js','core/hamlet/30-hamlet-village.js','kits/resources/src/42r-res-ore.js'].forEach(load);
fs.readdirSync(path.join(ROOT,'core/simulation')).filter(f=>/^77-sim-.*\.js$/.test(f)).sort().forEach(f=>load('core/simulation/'+f));
['kits/ancients/targets/hub01/8aq7-hub01-hamlet-plan.js','kits/ancients/targets/hub01/8aq9-hub01-sim.js'].forEach(load);
const fails=[];const ok=(name,c,detail)=>{console.log((c?'  ok   ':'  FAIL ')+name+(detail?'  ('+detail+')':''));if(!c)fails.push(name);};
const out=vm.runInContext(`(function(){
 let M=6*60;SIM.init({seed:20261207,hour:()=>(M%1440)/60,day:()=>Math.floor(M/1440),t:()=>M*3});
 const V=HB_HAMLETS.make((x,z)=>{const r=Math.hypot(x,z);return r>640&&r<1660;});
 // the ruin's fallen docks: a third, by a hash (the page's come from the draw's stream)
 const nodes=V.filter(o=>!o.v.error).map(o=>({id:o.spec.id,name:o.spec.name,deposits:o.deposits,recs:o.v.records.filter(Boolean).map(r=>
  Object.assign({},r,{wk:r.role==='house'&&!r.head&&KRAND.unit(KRAND.hash(7,KHAMLET.idHash(r.id)))<.3}))}));
 HB_SIM.make(nodes,{});SIM.jump();
 const r0=HB_SIM.report(),t0=Date.now(),days=${DAYS};
 const series=[];
 for(let d=0;d<days;d++){for(let k=0;k<1440;k++){M++;SIM.step();}if(d%20===19)series.push(HB_SIM.report());}
 const yields=HB_SIM.state().nodes.map(n=>({id:n.id,rates:Object.keys(n.dig).map(id=>{const D=n.deposits.find(x=>x.id===n.dig[id]);return [D.id,D.grade,n.rate[id]];})}));
 return {r0,r1:HB_SIM.report(),series,ms:Date.now()-t0,problems:SIM.check(),stocks:SIM.stocksBy?SIM.stocksBy():null,yields,mineRate:HB_SIM.T.mineRate};})()`,ctx);
const {r0,r1,series}=out;
console.log('stepped '+DAYS+' days in '+(out.ms/1000).toFixed(1)+' s');
for(const n of r1.nodes){const a=r0.nodes.find(x=>x.id===n.id);
 console.log(`  ${n.id}: robots ${a.robots} -> ${n.robots} of ${n.beds} berths, built ${n.built} (frame ${n.progress.toFixed(2)}${n.waiting?' waiting':''}), made ${n.commissioned}, retired ${n.retired}, cond ${a.cond.toFixed(2)} -> ${n.cond.toFixed(2)}`);
 console.log('    stock '+JSON.stringify(n.stock));}
console.log(`  hub: cond ${r0.hub.cond.toFixed(2)} -> ${r1.hub.cond.toFixed(2)}  stock ${JSON.stringify(r1.hub.stock)}`);
for(const s of series)console.log('  day '+s.day+': robots '+s.nodes.map(n=>n.robots).join('/')+'  cond '+s.nodes.map(n=>n.cond.toFixed(2)).join('/')+' hub '+s.hub.cond.toFixed(2));
ok('the world checks clean',out.problems.length===0,out.problems.slice(0,3).join('; '));
ok('three nodes run',r1.nodes.length===3);
ok('each node starts under its berths (room to grow)',r0.nodes.every(n=>n.robots<n.beds),r0.nodes.map(n=>n.robots+'/'+n.beds).join(' '));
const mined=r1.nodes.every(n=>Object.keys(n.stock).some(g=>/^ore-/.test(g)&&n.stock[g]>0)||n.stock['rare-earths']+n.stock.copper+n.stock.iron+n.stock.tin>0);
ok('every node mines (ore or concentrate in its warehouses)',mined);
ok('rare earths are won',r1.nodes.some(n=>n.stock['rare-earths']>0)||r1.hub.stock['rare-earths']>0);
ok('the hub is supplied (its condition did not only fall)',r1.hub.cond>r0.hub.cond-.001,r0.hub.cond.toFixed(3)+' -> '+r1.hub.cond.toFixed(3));
const made=r1.nodes.reduce((s,n)=>s+n.commissioned,0),ret=r1.nodes.reduce((s,n)=>s+n.retired,0);
ok('robots are built, slowly (some, and under one a node a day)',made>0&&made<r1.nodes.length*DAYS,'made '+made+', retired '+ret);
ok('no node over its berths',r1.nodes.every(n=>n.robots<=n.beds));
// the deposits (kits/resources): every deposit is dug by at least one mine, and its kind's ore is the node's
ok('every deposit has a mine on it',r1.nodes.every(n=>n.deposits.length&&n.deposits.every(D=>D.mines>0)),
 r1.nodes.map(n=>n.deposits.map(D=>D.kind+'/'+D.grade+':'+D.mines).join(',')+(n.idleMines?' idle '+n.idleMines:'')).join(' | '));
// and the grade sets the yield: a mine's rate is T.mineRate times its deposit's (x0.5 low, x1 medium, x2 high)
{const bad=[];for(const n of out.yields)for(const [dep,g,rate] of n.rates)if(Math.abs(rate-out.mineRate*{low:.5,medium:1,high:2}[g])>1e-9)bad.push(dep+' '+g+' '+rate);
 ok('each mine digs at its deposit\'s grade',bad.length===0&&out.yields.some(n=>n.rates.length),bad.slice(0,3).join('; '));}
// the books: per settlement, made + imported - exported - consumed = the change (77-sim-7-stocks.js), over the last day
let bad=[];if(out.stocks)for(const s in out.stocks){const st=out.stocks[s];if(!st||!st.by)continue;
 for(const g in st.by){const d=st.by[g].day;if(!d||d.change==null)continue;const lhs=(d.made||0)+(d.imported||0)-(d.exported||0)-(d.consumed||0);
  if(Math.abs(lhs-d.change)>.5)bad.push(s+' '+g+' '+lhs+' vs '+d.change);}}
ok('the books balance per settlement over the last day',bad.length===0,bad.slice(0,3).join('; '));
console.log(fails.length?fails.length+' failed':'all passed');process.exit(fails.length?1:0);
