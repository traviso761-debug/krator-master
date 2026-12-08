// Hub 01's machine economy on the page (8aq9-hub01-sim.js): the present-day site's robot nodes (HB_SITE[1].NODES, laid
// out and drawn by 8aq8) declared into core/simulation, stepped minute by minute from the frame hook (TICKS) at the
// panel's speed, and read back into the panel at the bottom left. The world clock is the panel's own minute counter
// (the page has no clock of its own): a day is 1 440 world minutes, motion time 3 s a minute (core/clock's 72-minute
// day). Every settlement is abstract, so nothing is posed and the drawn robots stand where the hamlets put them.
// window._hbSim: {report, minute, run(days)} for the console and verify.
(function(){const S1=typeof HB_SITE!=='undefined'&&HB_SITE[1];
 if(!S1||!S1.NODES||!S1.NODES.length||typeof SIM==='undefined'||typeof HB_SIM==='undefined')return;
 let M=6*60,acc=0,sp=2;
 SIM.init({seed:20261207,hour:()=>(M%1440)/60,day:()=>Math.floor(M/1440),t:()=>M*3,err:m=>console.warn('Hub 01 sim: '+m)});
 HB_SIM.make(S1.NODES,{hubAt:[1620,0]});SIM.jump();
 const GR={low:'low',medium:'medium',high:'high'};
 const SPEEDS=[['pause',0],['1 min/s',1],['1 h/s',60],['1 day/s',1440]];
 const step=n=>{for(let i=0;i<n;i++){M++;SIM.step();}};
 // ---- the panel
 const el=document.createElement('div');el.id='hbSim';
 el.style.cssText='position:fixed;left:10px;bottom:10px;z-index:20;background:rgba(18,17,16,.84);color:#ddd6cc;'+
  'font:11px/1.45 ui-monospace,Consolas,monospace;padding:8px 10px;border-radius:6px;max-width:460px;pointer-events:auto';
 document.body.appendChild(el);
 let open=true;
 const kt=v=>v>=10000?(v/1000).toFixed(0)+'k':v>=1000?(v/1000).toFixed(1)+'k':String(v);
 const bar=c=>{const n=Math.round(c*10);return '<span style="color:'+(c>.66?'#9fd49a':c>.33?'#e8c66a':'#e07a5f')+'">'+'█'.repeat(n)+'</span><span style="color:#555">'+'█'.repeat(10-n)+'</span>';};
 const NAMES={'rare-earths':'RE',copper:'Cu',tin:'Sn',iron:'Fe',parts:'parts',cores:'cores'};
 function draw(){const r=HB_SIM.report();if(!r)return;const d=Math.floor(M/1440),h=Math.floor(M%1440/60),mi=M%60;
  let s='<div style="display:flex;justify-content:space-between;gap:12px"><b>Hub 01 now: the machines\' economy</b>'+
   '<a href="#" data-k="t" style="color:#8ff0ff">'+(open?'hide':'show')+'</a></div>';
  s+='<div>day '+d+', '+String(h).padStart(2,'0')+':'+String(mi).padStart(2,'0')+' &nbsp;'+SPEEDS.map((x,i)=>
   '<a href="#" data-k="'+i+'" style="color:'+(i===sp?'#fff':'#8a857c')+';text-decoration:'+(i===sp?'underline':'none')+'">'+x[0]+'</a>').join(' · ')+'</div>';
  if(open){const tot=r.nodes.reduce((a,n)=>a+n.robots,0),beds=r.nodes.reduce((a,n)=>a+n.beds,0);
   s+='<div style="margin-top:4px">the hub &nbsp;'+bar(r.hub.cond)+' '+Math.round(r.hub.cond*100)+'% &nbsp;<span style="color:#8a857c">depot</span> '+
    ['rare-earths','iron','copper','tin'].map(g=>NAMES[g]+' '+kt(r.hub.stock[g])).join(' ')+'</div>';
   for(const n of r.nodes){const nm=n.name.replace(/^Node (.), /,'$1 · ');
    s+='<div style="margin-top:4px"><b>'+nm+'</b> <span style="color:#8a857c">('+(n.deposits&&n.deposits.length?n.deposits.map(D=>D.kind.replace('-',' ')+', '+GR[D.grade]).join('; '):n.ores.join(', '))+')</span><br>'+
     '&nbsp;robots '+n.robots+'/'+n.beds+' &nbsp;'+bar(n.cond)+' '+Math.round(n.cond*100)+'% &nbsp;next robot '+Math.round(Math.min(1,n.progress)*100)+'%'+
     (n.waiting?' <span style="color:#e8c66a">(short of parts)</span>':'')+(n.stopped?' <span style="color:#e8c66a">bins full: mines stopped</span>':'')+'<br>'+
     '&nbsp;<span style="color:#8a857c">store</span> '+['rare-earths','copper','tin','iron','parts','cores'].map(g=>NAMES[g]+' '+kt(n.stock[g])).join(' ')+
     ' &nbsp;<span style="color:#8a857c">built</span> '+n.commissioned+' <span style="color:#8a857c">worn out</span> '+n.retired+'</div>';}
   s+='<div style="margin-top:4px;color:#8a857c">'+tot+' robots in '+beds+' berths · units are tonnes · core/simulation, every node abstract</div>';}
  el.innerHTML=s;}
 el.addEventListener('click',e=>{const k=e.target.getAttribute&&e.target.getAttribute('data-k');if(k==null)return;e.preventDefault();
  if(k==='t')open=!open;else sp=+k;draw();});
 // ---- the drawn robots (8aq8's live set, HB_LIVE[1]): each node shows one drawn robot for each the sim counts, up to
 // the slots drawn, in a fixed hashed order (a new robot appears in the next slot, a worn-out one leaves the last);
 // the lane haulers shuttle their lanes while the clock runs (6 m/s of real time, at any speed: a picture, not the
 // sim's carts, which are abstract); and the haul routes' trucks (SIM.trade's timer carriers) drive from stop to stop
 // while they sail, round the valley floor (radius and bearing eased between the stops, never inside 600 m).
 const LV=typeof HB_LIVE!=='undefined'&&HB_LIVE[1];let moved=false;
 const BY={},SPARE=[];
 if(LV){LV.slots.forEach((s,i)=>{if(s.spare){SPARE.push(s);return;}(BY[s.node]=BY[s.node]||[]).push(s);
   s.h=KRAND.unit(KRAND.hash(12300,i,77));if(s.lane){const l=s.lane,dx=l.p1[0]-l.p0[0],dz=l.p1[1]-l.p0[1];s.len=Math.hypot(dx,dz);s.u=l.t;s.fw=l.dir>0;}});
  for(const k in BY)BY[k].sort((a,b)=>a.h-b.h);}
 function showCounts(){if(!LV)return;const r=HB_SIM.report();
  for(const n of r.nodes){const L=BY[n.id]||[],k=Math.min(L.length,n.robots);
   L.forEach((s,i)=>{const on=i<k;if(on!==s.on){LV.pose(s,s.at[0],s.at[1],s.at[2],on);moved=true;}});}}
 function laneStep(dt){if(!LV)return;
  for(const k in BY)for(const s of BY[k]){if(!s.lane||!s.on||s.len<1)continue;const l=s.lane;
   s.u+=(s.fw?1:-1)*6*dt/s.len;if(s.u>1){s.u=1;s.fw=false;}if(s.u<0){s.u=0;s.fw=true;}
   const dx=l.p1[0]-l.p0[0],dz=l.p1[1]-l.p0[1],nx=-dz/s.len,nz=dx/s.len,sd=Math.abs(l.side)*(s.fw?1:-1);
   LV.pose(s,l.p0[0]+dx*s.u+nx*sd,l.p0[1]+dz*s.u+nz*sd,Math.atan2(dx,dz)+(s.fw?0:Math.PI),true);moved=true;}}
 const RINGPT=(a,b,f)=>{const ra=Math.hypot(a.x,a.z),rb=Math.hypot(b.x,b.z),ta=Math.atan2(a.z,a.x);let dt=Math.atan2(b.z,b.x)-ta;
  dt=Math.atan2(Math.sin(dt),Math.cos(dt));const e=f*f*(3-2*f),r=Math.max(600,ra+(rb-ra)*e),t=ta+dt*f;return [r*Math.cos(t),r*Math.sin(t)];};
 function routeStep(){if(!LV||!SIM.TRADE)return;let i=0;
  for(const id of SIM.TRADE.order){const R=SIM.TRADE.routes[id];if(!/^hub01-/.test(id))continue;
   for(const C of R.carriers){const s=SPARE[i++];if(!s)return;
    const go=C.phase==='sail'&&C.eta!=null&&C.departs!=null&&C.eta>C.departs;
    if(!go){if(s.on){LV.pose(s,0,0,0,false);moved=true;}continue;}
    const A=SIM.R.place[R.stops[C.from].place],B=SIM.R.place[R.stops[C.to].place];if(!A||!B)continue;
    const f=Math.min(1,Math.max(0,(M+acc-C.departs)/(C.eta-C.departs))),p=RINGPT(A,B,f),q=RINGPT(A,B,Math.min(1,f+.01));
    LV.pose(s,p[0],p[1],Math.atan2(q[0]-p[0],q[1]-p[1]),true);moved=true;}}}
 let since=0;
 TICKS.push(dt=>{const r=SPEEDS[sp][1];if(r){acc+=dt*r;const n=Math.min(2880,Math.floor(acc));acc-=n;step(n);laneStep(Math.min(dt,.1));}
  routeStep();since+=dt;if(since>.4){since=0;draw();showCounts();}if(moved&&LV){LV.flush();moved=false;}});
 showCounts();if(LV)LV.flush();
 draw();
 window._hbSim={report:HB_SIM.report,minute:()=>M,run:days=>{step(Math.round(days*1440));draw();showCounts();routeStep();if(LV)LV.flush();return HB_SIM.report();},
  drawn:()=>LV?Object.fromEntries(Object.keys(BY).map(k=>[k,BY[k].filter(s=>s.on).length])):null,
  trucks:()=>SPARE.filter(s=>s.on).length,speed:i=>{sp=i;draw();}};})();
