// ---------- Mercury into a Dyson swarm ----------
// Original work. Three stages of one industry, each at the middle of the starship page's turntable (src/starship/page.js);
// the Stages panel (or #stage=) switches between them:
//   mine      the Mercury works (mine.js): one works of the first generation, pit to mass driver, a metre a unit
//   foundry   the foundry (foundry.js): the slugs caught off Mercury and made into collectors, ten metres a unit
//   swarm     the swarm (swarm.js): the inner Solar System as Mercury is taken apart, ten thousand km a unit
//   receiver  a receiver station in geostationary orbit (earth.js): lasers in, microwaves down, ten metres a unit
//   rectenna  a rectenna on the Earth (earth.js): the field the microwaves land on, a metre a unit
//   grid      the Earth at night (earth.js): its rectennas lighting up year by year, a hundred km a unit
// Over them: captions for every view, a guided tour, a share link, keys (arrows and Space for the bar, 1-6 for the
// stages), What is real (each stage's numbers sorted into physics, engineering and guesses), and a narrow-screen layout.
// The year bar along the foot of the screen is shared: it is the year since the seed landed, and every stage reads it
// (growth.js has the numbers). Each stage returns {group, view, pick, active(on), labels(on), buttons, rows()}; its
// buttons show only while it is on screen. The page's own lights are turned to suit each stage: the mine lights itself
// with a shadowing Sun low on the horizon, the swarm from the Sun at its middle.
import {makeKit} from './kit.js';
import {growthModel,big,watts,setSci} from './growth.js';
import {mine} from './mine.js';
import {foundry} from './foundry.js';
import {swarm} from './swarm.js';
import {receiver,rectenna,grid,earthTake} from './earth.js';

const ORDER=['mine','foundry','swarm','receiver','rectenna','grid'];

export function model(api){
  const {THREE,C,scene,camera,animHooks}=api;
  const lights=scene.children.filter(o=>o.isLight);
  const dirs=lights.filter(l=>l.isDirectionalLight),amb=lights.find(l=>l.isAmbientLight);
  const [key,fill,lamp]=dirs;const base=new Map(lights.map(l=>[l,l.intensity]));
  const sunDir=key.position.clone().normalize();
  const kit=makeKit(THREE);
  const G=growthModel(C.growth||{});
  let YMAX=Math.ceil(G.years)+3;
  const T=kit.T={year:Math.min(YMAX,C.startYear||0),playing:false,rate:C.yearsPerSec||1.2};
  {const m=/(^|[#&])year=([\d.]+)/.exec(location.hash);if(m)T.year=Math.min(YMAX,+m[2]);}
  const O={mine:mine(api,kit,C.mine||{},G),foundry:foundry(api,kit,C.foundry||{},G,sunDir),swarm:swarm(api,kit,C.swarm||{},G),
    receiver:receiver(api,kit,C.receiver||{},G,sunDir),rectenna:rectenna(api,kit,C.rectenna||{},G),grid:grid(api,kit,C.grid||{},G,sunDir)};
  for(const k of ORDER)scene.add(O[k].group);
  // a stage may work a view out for itself (the foundry's, with Mercury behind it): it replaces the city file's numbers
  for(const k of ORDER)for(const [n,v] of Object.entries(O[k].views||{}))if(C.views&&C.views[n])Object.assign(C.views[n],v);
  const meta=k=>(C.stages&&C.stages[k])||{name:k,scale:''};
  // the page's lights, as a fraction of what the city file gave them, stage by stage
  const LIGHT=Object.assign({mine:{key:0,fill:0,lamp:0.15,amb:0.08},foundry:{key:0,fill:0.5,lamp:0.4,amb:0.5},swarm:{key:0,fill:0.15,lamp:0.35,amb:0.35},receiver:{key:1,fill:0.4,lamp:0.4,amb:0.4},rectenna:{key:0,fill:0,lamp:0,amb:0},grid:{key:0,fill:0,lamp:0,amb:0.1}},C.lights||{});
  const setLights=k=>{const L=LIGHT[k];if(key)key.intensity=base.get(key)*L.key;if(fill)fill.intensity=base.get(fill)*L.fill;if(lamp)lamp.intensity=base.get(lamp)*L.lamp;if(amb)amb.intensity=base.get(amb)*L.amb;};
  let cur=null,labelsOn=true;

  // ---- which buttons belong to whom (found by their first labels, before any is relabelled) ----
  const owner={};for(const k of ORDER)for(const b of Object.keys(O[k].buttons||{}))owner[b]=k;
  let btnEls=null;
  function syncButtons(){if(!btnEls){const all=[...document.querySelectorAll('#ui button')];if(!all.length)return;btnEls=[];
      for(const b of all)if(owner[b.textContent])btnEls.push([b,owner[b.textContent]]);}
    for(const [b,k] of btnEls)b.style.display=k===cur?'':'none';
    const eb=[...document.querySelectorAll('#ui button')].find(q=>q.textContent==='Events');if(eb)eb.style.display=O[cur].events?'':'none';fillEvents();}
  // ---- each stage's events, in one panel ----
  const evBox=document.createElement('div');evBox.setAttribute('role','dialog');evBox.setAttribute('aria-label','Events');
  evBox.style.cssText='position:fixed;left:12px;bottom:calc(var(--barh,56px) + 62px);display:none;z-index:9;background:rgba(12,10,8,.92);border-left:3px solid #d8803a;padding:6px;min-width:220px';document.body.appendChild(evBox);
  function fillEvents(){evBox.textContent='';const E=O[cur]&&O[cur].events;if(!E){evBox.style.display='none';return;}
    for(const [t,f] of Object.entries(E)){const b=document.createElement('button');b.textContent=t;b.style.cssText='display:block;width:100%;text-align:left;margin:2px 0;background:#2a2018;color:#f0e6d6;border:1px solid #8a5a30;padding:4px 10px;cursor:pointer;font:13px Georgia,serif';b.onclick=f;evBox.appendChild(b);}}

  // ---- the charts the close stages show: what the stuff is made of ----
  function bars(title,rows,note,unit){const c=kit.chart;c.show(title,note);const g=c.g,W=c.w,H=c.h;g.clearRect(0,0,W,H);
    const n=rows.length,rowH=Math.min(34,(H-8)/n),max=Math.max(...rows.map(r=>r[1]));g.font='19px Georgia, serif';
    rows.forEach(([name,v,use,col],i)=>{const y=6+i*rowH,w=(W-340)*v/max;g.fillStyle=col||'#d8803a';g.fillRect(150,y+4,w,rowH-10);
      g.fillStyle='#f0e6d6';g.fillText(name,4,y+rowH-12);g.fillStyle='#c0b4a0';g.fillText(v+(unit!=null?unit:C.unitPct===false?'':'%')+'  '+(use||''),156+w,y+rowH-12,W-160-w);});}
  const charts={
    mine:()=>{const M=C.mine||{};bars(M.chartTitle||'What a tonne of the crust becomes',(M.composition||[]).map(r=>[r[0],r[1],r[2],r[3]]),M.chartNote||'');},
    foundry:()=>{const F=C.foundry||{};bars(F.chartTitle||'A square metre of collector',(F.budget||[]).map(r=>[r[0],r[1],r[2],r[3]]),F.chartNote||'');},
    swarm:()=>{},
    receiver:()=>{const R=C.receiver||{};bars(R.chartTitle||'Where the power goes',(R.chain||[]).map(r=>[r[0],r[1],r[2],r[3]]),R.chartNote||'');},
    rectenna:()=>{const R=C.rectenna||{};if(O.rectenna.landChart)bars(R.landTitle||'Land per gigawatt',(R.land||[]).map(r=>[r[0],r[1],r[2],r[3]]),R.landNote||'',' km²');
      else bars(R.chartTitle||'How strong the beam is',(R.density||[]).map(r=>[r[0],r[1],r[2],r[3]]),R.chartNote||'',' W/m²');},
    grid:()=>{const E=earthTake(G,T.year),gw=+(E.W/1e12).toFixed(1),hu=+(G.humanityW/1e12).toFixed(0);
      // the heat the beams add, spread over the Earth, against what the greenhouse gases add now (2.7 W/m², IPCC AR6)
      if(O.grid.heatChart){const w=E.W/5.1e14;bars('Heat added to the Earth, W/m²',[['Greenhouse gases today',2.7,'2.7 W/m²','#e8883a'],['The beams, year '+T.year.toFixed(0),+w.toFixed(3),w.toFixed(3)+' W/m²','#9fd8ff'],['Beams at 100 times today\'s use',+(w>0?w*100*G.humanityW/E.W:3.7).toFixed(2),'3.7 W/m²','#ff6a6a']],
        'Beamed power is heat the Earth would not otherwise get. At humanity\'s 19 TW it is 1.4% of the greenhouse gases\' push; at a hundred times that, it would match them. A limit the swarm\'s owners would have to keep.',' W/m²');return;}
      bars('Humanity\'s power, TW',[['Humanity uses',hu,'today\'s 19 TW','#c0b4a0'],['From the swarm',gw,(E.share*100).toFixed(0)+'%, '+E.rectennas.toLocaleString()+' rectennas','#9fd8ff']],
        (C.grid&&C.grid.chartNote)||'',' TW');}};
  kit.redraw=()=>{if(kit.chart.on)charts[cur]();};

  function show(k){if(!O[k])k='mine';if(cur===k)return;cur=k;
    for(const [n,o] of Object.entries(O))if(n!==k){o.group.visible=false;o.active(false);}
    O[k].group.visible=true;O[k].active(true);
    setLights(k);kit.chart.hide();charts[k]();if(k==='swarm')O.swarm.active(true);
    syncButtons();markPanel();if(realOpen)fillReal();api.ctx.details=Object.assign(api.ctx.details||{},{stage:k});}

  // ---- the Stages panel ----
  const panel=document.createElement('div');panel.id='stages';panel.setAttribute('role','dialog');panel.setAttribute('aria-label','Stages');document.body.appendChild(panel);
  {const h=document.createElement('div');h.className='sub';h.textContent='Stages, ore to orbit';h.style.gridColumn='1/-1';panel.appendChild(h);}
  const pbtn={};
  for(const k of ORDER){const b=document.createElement('button');b.type='button';const m=meta(k);const t=document.createElement('div');t.textContent=m.name;
    const s=document.createElement('div');s.textContent=m.scale;s.style.cssText='font-size:12px;opacity:.75';b.append(t,s);
    b.onclick=()=>{panel.classList.remove('open');go(k);};panel.appendChild(b);pbtn[k]=b;}
  // a map of where each stage is, from the Sun out to the Earth (distances to scale, sizes not)
  const NS='http://www.w3.org/2000/svg',map=document.createElementNS(NS,'svg');map.setAttribute('viewBox','0 0 380 74');map.style.cssText='grid-column:1/-1;width:100%;height:auto';panel.appendChild(map);
  const X=au=>20+au*340,mk=(tag,a)=>{const e=document.createElementNS(NS,tag);for(const [k,v] of Object.entries(a))e.setAttribute(k,v);map.appendChild(e);return e;};
  mk('line',{x1:X(0),y1:40,x2:X(1.04),y2:40,stroke:'#5a4030','stroke-width':1});mk('circle',{cx:X(0),cy:40,r:9,fill:'#ffd870'});
  const MAPS={swarm:mk('rect',{x:X(0.5),y:22,width:X(0.66)-X(0.5),height:36,fill:'rgba(143,176,255,0.25)',stroke:'#8fb0ff'}),
    mine:mk('circle',{cx:X(0.387),cy:40,r:4,fill:'#a09a90'}),foundry:mk('circle',{cx:X(0.387),cy:30,r:2.5,fill:'#ffe0b0'}),
    grid:mk('circle',{cx:X(1),cy:40,r:6,fill:'#3a7ac0'}),receiver:mk('circle',{cx:X(1)-10,cy:30,r:2.5,fill:'#c8b0ff'}),rectenna:mk('rect',{x:X(1)-2,y:44,width:4,height:4,fill:'#9fd8ff'})};
  for(const [k,e] of Object.entries(MAPS)){e.style.cursor='pointer';e.addEventListener('click',()=>{panel.classList.remove('open');go(k);});const t=document.createElementNS(NS,'title');t.textContent=meta(k).name;e.appendChild(t);}
  for(const [t,au] of [['Sun',0],['Mercury',0.387],['swarm 0.5–0.66 AU',0.58],['Earth',1]]){const e=mk('text',{x:X(au),y:70,fill:'#c0b4a0','font-size':9,'text-anchor':'middle','font-family':'Georgia,serif'});e.textContent=t;}
  function markPanel(){for(const [k,b] of Object.entries(pbtn))b.setAttribute('aria-current',String(k===cur));
    for(const [k,e] of Object.entries(MAPS)){e.setAttribute('stroke',k===cur?'#ff9a40':(k==='swarm'?'#8fb0ff':'none'));e.setAttribute('stroke-width',k===cur?2.5:1);}}

  // ---- going from one stage to the next: out, a black frame with its name and scale, in ----
  const veil=document.createElement('div');
  veil.style.cssText='position:fixed;inset:0;background:#000;opacity:0;pointer-events:none;z-index:9;display:flex;flex-direction:column;align-items:center;justify-content:center;color:#f0e6d6;font:15px Georgia,serif';
  const vName=document.createElement('div'),vScale=document.createElement('div');vName.style.cssText='font-size:26px;letter-spacing:.06em;margin-bottom:6px';vScale.style.cssText='color:#d8803a';
  veil.append(vName,vScale);document.body.appendChild(veil);
  let tr=null;const ease=t=>t<=0?0:t>=1?1:t*t*(3-2*t);
  function go(k,v){if(!O[k])return;if(k===cur){api.view(v||O[k].view);return;}
    const p=camera.position,d=p.length()||1;tr={t0:performance.now(),k,v:v||O[k].view,from:{az:Math.atan2(p.z,p.x),el:Math.asin(Math.max(-1,Math.min(1,p.y/d))),d},swapped:false};
    vName.textContent=meta(k).name;vScale.textContent=meta(k).scale;}
  animHooks.push(now=>{if(!tr)return;const u=(now-tr.t0)/(C.flySecs||2.4)/1000;let fade;
    if(u<0.35){fade=ease(u/0.35);}
    else{if(!tr.swapped){tr.swapped=true;show(tr.k);api.view(tr.v);}fade=u<0.55?1:1-ease((u-0.55)/0.45);}
    veil.style.opacity=String(fade);if(u>=1){tr=null;veil.style.opacity='0';}});

  // ---- the year bar ----
  // An exponential does nothing to look at for most of its time and everything at the end: the swarm passes a
  // thousandth of the Sun only in its last seven or eight doublings. So the bar is not even in years: its first part
  // (C.kneeAt of it) holds the years up to that point, the rest the years after, and Play moves along the bar at one
  // pace (C.playSecs from end to end), quickly through the quiet decades and slowly through the last few years.
  const yearAtCov=c=>G.years+G.Td*Math.log2(c);
  let kneeY=Math.max(1,Math.min(G.years-1,yearAtCov(C.kneeCoverage||1e-3))),KP=C.kneeAt||0.35,PLAY=C.playSecs||28;
  const y2p=y=>y<=kneeY?y/kneeY*KP:KP+(y-kneeY)/(YMAX-kneeY)*(1-KP);
  const p2y=p=>p<=KP?p/KP*kneeY:kneeY+(p-KP)/(1-KP)*(YMAX-kneeY);
  const YB=kit.yearBar;YB.range.min='0';YB.range.max='1';YB.range.step='0.0005';YB.range.value=String(y2p(T.year));
  // the marks under the bar and the milestones over it, built again whenever the assumptions change
  let MS=[];
  function buildBar(){YB.ticks.textContent='';const marks=[0,10];for(let y=Math.max(20,Math.ceil(kneeY/2)*2);y<=YMAX;y+=YMAX>50?6:2)if(y-kneeY>-6||y===20)marks.push(y);
    for(const y of marks){if(y>YMAX)continue;const s=document.createElement('span');s.textContent=String(y);s.style.cssText='position:absolute;transform:translateX(-50%);left:calc(8px + (100% - 16px) * '+y2p(y)+')';YB.ticks.appendChild(s);}
    MS=[[earthTake(G,0).y0,'the Earth\'s first rectennas'],[earthTake(G,0).y1,'the rectennas carry all humanity uses'],[yearAtCov(0.01),'a hundredth of the Sun'],
      [yAt(y=>G.minedKg(y)/G.mercuryKg,0.32),'the digging reaches Mercury\'s iron core'],[yearAtCov(0.5),'half the Sun'],[G.years,'the swarm whole']].filter(m=>m[0]!=null&&m[0]>0).sort((a,b)=>a[0]-b[0]);
    for(const [y,t] of MS){const s=document.createElement('span');s.textContent='◆';s.title='Year '+y.toFixed(1)+': '+t;
      s.style.cssText='position:absolute;top:-24px;transform:translateX(-50%);color:#d8803a;font-size:10px;cursor:help;left:calc(8px + (100% - 16px) * '+y2p(y)+')';
      s.onclick=()=>{T.year=y;YB.range.value=String(y2p(y));stop();};YB.ticks.appendChild(s);}}
  // the milestones, as marks above the bar: hover for what each is; the label names the last one passed
  const yAt=(f,v)=>{let a=0,b=G.years;if(!(f(b)>=v))return null;for(let i=0;i<50;i++){const m=(a+b)/2;if(f(m)>=v)b=m;else a=m;}return b;};
  buildBar();
  const lastMS=y=>{let o='';for(const [my,t] of MS)if(y>=my-0.005)o=t;return o;};
  const setP=p=>{T.year=p2y(Math.max(0,Math.min(1,p)));};
  const stop=()=>{T.playing=false;YB.play.textContent='▶';};
  YB.range.addEventListener('input',()=>{setP(+YB.range.value);stop();});
  YB.play.onclick=()=>{if(T.year>=YMAX-0.01)T.year=0;T.playing=!T.playing;YB.play.textContent=T.playing?'❚❚':'▶';};
  let lastNow=0;var shownY=-1;
  const covText=y=>{const c=G.coverage(y)*100;return c>=99.95?'whole':c<0.001?'under 0.001% of the Sun':(c<1?c.toPrecision(2):c.toFixed(c<10?1:0))+'% of the Sun';};
  animHooks.push(now=>{const dt=lastNow?Math.min(0.1,(now-lastNow)/1000):0;lastNow=now;
    if(T.playing){setP(y2p(T.year)+dt/PLAY);if(T.year>=YMAX-1e-6){T.year=YMAX;stop();}}
    if(Math.abs(T.year-shownY)>0.005){shownY=T.year;if(cur==='grid')kit.redraw();YB.range.value=String(y2p(T.year));YB.label.textContent='Year '+T.year.toFixed(1)+' · '+covText(T.year);YB.label.title=lastMS(T.year)?'Last passed: '+lastMS(T.year):'';}});

  // ---- start ----
  const m=/(^|[#&])stage=([a-z]+)/.exec(location.hash);
  // a #view= names a view, and a view may name its stage and year: the page moves the camera, this picks the stage
  let first=m&&O[m[2]]?m[2]:(C.start||'mine');
  {const hv=/(^|[#&])view=([^&]*)/.exec(location.hash);if(hv){const want=decodeURIComponent(hv[2].replace(/\+/g,' ')).toLowerCase();
    for(const [n,v] of Object.entries(C.views||{}))if(n.toLowerCase()===want){if(v.stage&&O[v.stage])first=v.stage;if(v.year!=null)T.year=Math.min(YMAX,v.year);if(v.filter&&O[v.stage]&&O[v.stage].filter)setTimeout(()=>O[v.stage].filter(v.filter),1200);}}}
  show(first);
  {const hv=/(^|[#&])view=([^&]*)/.exec(location.hash);if(hv){const want=decodeURIComponent(hv[2].replace(/\+/g,' ')).toLowerCase();for(const n of Object.keys(C.views||{}))if(n.toLowerCase()===want)setTimeout(()=>captionFor(n),1500);}}
  if(m&&!/(^|[#&])(v|view)=/.test(location.hash))C.view0=O[cur].view;
  animHooks.unshift(()=>{if(!btnEls)syncButtons();});
  {const f=/(^|[#&])goto=([a-z]+)/.exec(location.hash);if(f&&O[f[2]])setTimeout(()=>go(f[2]),1000);}
  if(/(^|[#&])play(&|$)/.test(location.hash)){history.replaceState(null,'',location.pathname+location.search+location.hash.replace(/([#&])play(?=&|$)/,'$1').replace(/&&/g,'&').replace(/[#&]$/,''));
    setTimeout(()=>{if(!T.playing)YB.play.onclick();},1500);}

  // ---- captions: a line or two under the top bar, for a view or a moment ----
  const cap=document.createElement('div');cap.id='dyson-caption';
  cap.style.cssText='position:fixed;left:50%;transform:translateX(-50%);top:58px;max-width:min(640px,calc(100vw - 24px));box-sizing:border-box;padding:8px 14px;background:rgba(12,10,8,.86);border-left:3px solid #d8803a;color:#f0e6d6;font:14px/1.45 Georgia,serif;z-index:8;opacity:0;transition:opacity .6s;pointer-events:none';
  document.body.appendChild(cap);let capT=0;
  kit.caption=(t,secs)=>{if(!t){cap.style.opacity='0';return;}cap.textContent=t;cap.style.opacity='1';clearTimeout(capT);capT=setTimeout(()=>{cap.style.opacity='0';},(secs||Math.max(7,t.length/18))*1000);};
  const captionFor=name=>{const c=C.captions&&C.captions[name];if(c)kit.caption(c);};
  // the slug the mine follows goes on to the catcher
  O.mine.onFollowEnd=()=>{const v=C.views['Foundry: the catcher'];if(v)go('foundry',v);setTimeout(()=>kit.caption('Some hours and 97,000 km later: the catcher, where the slugs come in one a second and are stopped by the net.'),2600);};

  // ---- the tour: the views in order, at their years, each with its caption ----
  let tour=null;
  function tourStep(){if(!tour)return;const st=(C.tour||[])[tour.i];if(!st){endTour();return;}const [name,secs]=st,v=C.views[name];tour.i++;
    if(v){if(v.year!=null){T.year=Math.min(YMAX,v.year);stop();}go(v.stage||cur,v);if(v.filter&&O[v.stage]&&O[v.stage].filter)setTimeout(()=>O[v.stage].filter(v.filter),400);
      setTimeout(()=>{if(tour)captionFor(name);},v.stage&&v.stage!==cur?1300:100);}
    tour.timer=setTimeout(tourStep,(secs||8)*1000);}
  function endTour(){if(!tour)return;clearTimeout(tour.timer);tour=null;document.body.classList.remove('dyson-cine');const b=[...document.querySelectorAll('#ui button')].find(q=>q.textContent==='End the tour');if(b)b.textContent='Tour';}
  addEventListener('pointerdown',e=>{if(tour&&e.target&&e.target.tagName==='CANVAS')endTour();});

  // ---- keys: arrows step the year, Space plays it, 1 to 6 pick the stages ----
  addEventListener('keydown',e=>{const t=e.target;if(t&&(t.tagName==='INPUT'&&t.type!=='range'||t.tagName==='TEXTAREA'||t.isContentEditable))return;if(e.ctrlKey||e.metaKey||e.altKey)return;
    if(e.key==='ArrowLeft'||e.key==='ArrowRight'){e.preventDefault();setP(y2p(T.year)+(e.key==='ArrowRight'?1:-1)*(e.shiftKey?0.05:0.01));stop();}
    else if(e.key===' '&&!(t&&t.tagName==='BUTTON')){e.preventDefault();YB.play.onclick();}
    else if(/^[1-9]$/.test(e.key)&&ORDER[+e.key-1]){go(ORDER[+e.key-1]);}});

  // ---- What is real: each stage's numbers sorted by how sure they are ----
  // (realOpen is a var so that show(), which runs before this, can read it)
  var realOpen=false;
  const real=document.createElement('div');real.setAttribute('role','dialog');real.setAttribute('aria-label','What is real');
  real.style.cssText='position:fixed;left:12px;top:52px;width:min(420px,calc(100vw - 24px));max-height:calc(100vh - 190px);overflow:auto;box-sizing:border-box;padding:10px 14px;background:rgba(12,10,8,.92);border-left:3px solid #d8803a;color:#f0e6d6;font:13px/1.45 Georgia,serif;z-index:9;display:none';
  document.body.appendChild(real);
  function fillReal(){const H=(C.honesty||{})[cur]||{};real.textContent='';const h=document.createElement('div');h.style.cssText='font-size:16px;margin-bottom:4px';h.textContent='What is real: '+meta(cur).name;real.appendChild(h);
    for(const [k,t,c] of [['physics','Physics: as sure as anything','#9fd8ff'],['engineering','Engineering: known ways to do it, numbers estimated','#d8a03a'],['guesses','This page\'s guesses','#e86a4a'],['sources','Sources','#c0b4a0']]){
      if(!H[k]||!H[k].length)continue;const s=document.createElement('div');s.style.cssText='margin:8px 0 2px;color:'+c;s.textContent=t;real.appendChild(s);
      const ul=document.createElement('ul');ul.style.cssText='margin:0;padding-left:18px';for(const line of H[k]){const li=document.createElement('li');li.textContent=line;ul.appendChild(li);}real.appendChild(ul);}}

  // ---- a narrow screen: the chart smaller and off at first, the bar and panels fitted ----
  {const st=document.createElement('style');st.textContent=`@media (max-width:720px){
      #dyson-caption{top:auto!important;bottom:calc(var(--barh,56px) + 64px)!important;font-size:12.5px!important}
      #stages{grid-template-columns:1fr 1fr!important;max-width:calc(100vw - 16px)!important}}
    @media (max-width:520px){#stages{grid-template-columns:1fr!important}}`;document.head.appendChild(st);
    if(innerWidth<720){kit.yearBar.label.style.minWidth='120px';kit.yearBar.label.style.whiteSpace='normal';kit.yearBar.bar.style.fontSize='12px';if(kit.chart.on)kit.chart.toggle();}}

  // ---- More: the numbers, year by year, the assumptions (which the visitor may change), questions, words, credits ----
  const more=document.createElement('div');more.setAttribute('role','dialog');more.setAttribute('aria-label','More');
  more.style.cssText='position:fixed;left:50%;transform:translateX(-50%);top:52px;width:min(720px,calc(100vw - 24px));max-height:calc(100vh - var(--barh,56px) - 140px);overflow:auto;box-sizing:border-box;padding:10px 14px;background:rgba(12,10,8,.95);border-left:3px solid #d8803a;color:#f0e6d6;font:13px/1.45 Georgia,serif;z-index:10;display:none';
  document.body.appendChild(more);const M=C.more||{};let moreTab='Numbers';
  const el=(t,css,txt)=>{const e=document.createElement(t);if(css)e.style.cssText=css;if(txt!=null)e.textContent=txt;return e;};
  const table=(rows,head)=>{const t=el('table','border-collapse:collapse;width:100%;font-size:12.5px');if(head){const tr=el('tr');for(const h of head)tr.appendChild(el('th','text-align:left;color:#d8a03a;padding:2px 6px;border-bottom:1px solid #5a4030',h));t.appendChild(tr);}
    for(const r of rows){const tr=el('tr');r.forEach((c,i)=>tr.appendChild(el('td','padding:2px 6px;vertical-align:top;'+(i?'':'color:#c0b4a0'),String(c))));t.appendChild(tr);}return t;};
  const kardashev=W=>((Math.log10(W)-6)/10).toFixed(2);
  const assume={doublingYears:G.Td,areal:G.areal,worksKgPerSec:G.worksKgS,yield:G.yieldF};
  function reModel(){Object.assign(G,growthModel(Object.assign({},C.growth||{},assume)));YMAX=Math.ceil(G.years)+3;kneeY=Math.max(1,Math.min(G.years-1,yearAtCov(C.kneeCoverage||1e-3)));
    if(T.year>YMAX)T.year=YMAX;buildBar();shownY=-1;kit.redraw();}
  const TABS={
    'Numbers':()=>{const y=T.year,mined=G.minedFull,slag=mined-G.swarmKgFull,pay=(G.areal*(M.embodiedMJkg||100)*1e6)/(1361/Math.pow((G.shells[0]+G.shells[1])/2,2)*G.eff);
      return [el('div','color:#c0b4a0;margin-bottom:6px','The growth model\'s numbers, for the assumptions now set (Assumptions changes them).'),
        table([['Seed to whole swarm',G.years.toFixed(1)+' years, '+Math.round(G.years/G.Td)+' doublings of '+(G.Td*12).toFixed(0)+' months'],
          ['The swarm',big(G.swarmKgFull)+' kg, '+big(G.collectors(G.years+1))+' collectors of '+big(G.collectorM2)+' m²'],
          ['Dug from Mercury',big(mined)+' kg, '+(G.fracMercury*100).toFixed(0)+'% of it'+(G.fracMercury>1?' (more than there is: Mercury is not enough)':'')],
          ['Mass budget',big(G.swarmKgFull)+' kg into collectors, '+big(Math.max(0,slag))+' kg of slag and spent oxygen left on Mercury or in its orbit'],
          ['Power at the end',watts(G.sunW)+', '+big(G.sunW/G.humanityW)+' times what humanity uses'],
          ['Kardashev scale','today about 0.73; year '+y.toFixed(1)+': '+kardashev(Math.max(G.humanityW,G.interceptW(y)))+'; whole: '+kardashev(G.sunW)+' (Sagan\'s formula)'],
          ['A collector repays its energy in',(pay/86400).toFixed(1)+' days (at '+(M.embodiedMJkg||100)+' MJ a kilogram to make, a guess)'],
          ['From the Earth',M.fromEarth||''],['People and robots',M.people||'']].concat(M.extraNumbers||[])),
        el('div','color:#d8a03a;margin:10px 0 2px','Changes of speed (delta-v)'),table(M.deltav||[],['Leg','km/s','How']),
        el('div','color:#d8a03a;margin:10px 0 2px','Timescales'),table(M.timescales||[],['What','How long'])];},
    'Year by year':()=>{const rows=[];for(let y=0;y<=Math.ceil(G.years);y+=G.years>40?2:1){const E=earthTake(G,y);rows.push([y,(G.coverage(y)*100).toPrecision(2)+'%',watts(G.interceptW(y)),big(G.collectors(y)),big(G.works(y)),(G.mercuryLeftKg(y)/G.mercuryKg*100).toFixed(1)+'%',E.share>0?watts(E.W):'',kardashev(Math.max(G.humanityW,G.interceptW(y)))]);}
      return [table(rows,['Year','Sun caught','Power','Collectors','Works','Mercury left','To the Earth','Kardashev'])];},
    'Assumptions':()=>{const out=[el('div','color:#c0b4a0;margin-bottom:6px','Change what the whole page rests on. The year bar, the stages and the charts follow; the defaults are this page\'s guesses.')];
      for(const [k,t,lo,hi,st,fmt] of [['doublingYears','Doubling time, years',0.3,2,0.05,v=>(v*12).toFixed(0)+' months'],['areal','Collector mass, kg a square metre',0.1,4,0.05,v=>v.toFixed(2)+' kg/m²'],['worksKgPerSec','One works digs, kg a second',300,8000,100,v=>v+' kg/s'],['yield','Share of the rock that becomes collector',0.1,0.6,0.01,v=>(v*100).toFixed(0)+'%']]){
        const row=el('div','display:grid;grid-template-columns:230px 1fr 110px;gap:8px;align-items:center;margin:4px 0');const r=el('input','accent-color:#d8803a');r.type='range';r.min=lo;r.max=hi;r.step=st;r.value=assume[k];
        const v=el('span','',fmt(assume[k]));r.oninput=()=>{assume[k]=+r.value;v.textContent=fmt(assume[k]);reModel();sum.textContent=summary();};row.append(el('span','',t),r,v);out.push(row);}
      const summary=()=>'The swarm is whole in year '+G.years.toFixed(1)+', using '+(G.fracMercury*100).toFixed(0)+'% of Mercury'+(G.fracMercury>1?': more than there is.':'.');
      const sum=el('div','margin-top:8px;color:#f0e6d6',summary());out.push(sum);
      const reset=el('button','margin-top:8px;background:#2a2018;color:#f0e6d6;border:1px solid #8a5a30;padding:3px 10px;cursor:pointer','Back to the page\'s numbers');
      reset.onclick=()=>{Object.assign(assume,{doublingYears:(C.growth&&C.growth.doublingYears)||0.75,areal:(C.growth&&C.growth.areal)||1,worksKgPerSec:(C.growth&&C.growth.worksKgPerSec)||2000,yield:(C.growth&&C.growth.yield)||0.32});reModel();fillMore();};out.push(reset);
      const sci=el('label','display:block;margin-top:10px');const cb=el('input');cb.type='checkbox';cb.onchange=()=>{setSci(cb.checked);shownY=-1;kit.redraw();};sci.append(cb,document.createTextNode(' Write big numbers as powers of ten'));out.push(sci);
      return out;},
    'Compare':()=>{const B=[['Mercury',3.301e23,4.25,0.387,'close to the Sun, metal-rich, airless'],['Venus',4.867e24,10.4,0.723,'a hundred atmospheres of air to lift through'],['The Moon',7.35e22,2.38,1,'too small: the swarm needs '+(G.swarmKgFull/G.yieldF/7.35e22).toFixed(1)+' Moons'],['Mars',6.42e23,5.03,1.524,'far from the Sun and the shells'],['Ceres',9.4e20,0.51,2.77,'far too small, and far']];
      return [el('div','color:#c0b4a0;margin-bottom:6px','The same swarm from another body. It needs '+big(G.minedFull)+' kg dug; escape speed is what each throw costs; sunlight is what runs the works.'),
        table(B.map(([n,m,v,a,t])=>[n,(G.minedFull/m*100).toFixed(G.minedFull/m<0.01?3:0)+'% of it',v+' km/s',Math.round(1361/(a*a))+' W/m²',t]),['Body','Dug','Escape','Sunlight','Note'])];},
    'Calculator':()=>{const out=[el('div','color:#c0b4a0;margin-bottom:6px','Light pressure, gravity and heat for a film round the Sun.')];const st={g:1000,r:0.58};const res=el('div','margin-top:8px');
      const calc=()=>{const sig=st.g/1000,beta=1.53e-3/sig,T=Math.pow(1361/(st.r*st.r)*0.8/(2*0.9*5.67e-8),0.25),P=365.256*Math.pow(st.r,1.5);
        res.textContent='';res.append(table([['Light pressure over gravity','β = '+beta.toPrecision(2)+(beta>=1?': it hangs still or is blown away (a statite)':beta>0.1?': its orbit is noticeably slowed':': it simply orbits')],
          ['Orbit period',P.toFixed(0)+' days'],['Temperature, both faces radiating',Math.round(T)+' K ('+Math.round(T-273)+' °C)'],['Sunlight there',Math.round(1361/(st.r*st.r))+' W/m²']]));};
      for(const [k,t,lo,hi,s,f] of [['g','Mass of a square metre, grams',0.5,4000,0.5,v=>v+' g'],['r','Distance from the Sun, AU',0.1,2,0.01,v=>v+' AU']]){const row=el('div','display:grid;grid-template-columns:230px 1fr 90px;gap:8px;align-items:center;margin:4px 0');
        const r=el('input','accent-color:#d8803a');r.type='range';r.min=lo;r.max=hi;r.step=s;r.value=st[k];const v=el('span','',f(st[k]));r.oninput=()=>{st[k]=+r.value;v.textContent=f(st[k]);calc();};row.append(el('span','',t),r,v);out.push(row);}
      calc();out.push(res,el('div','color:#c0b4a0;margin-top:6px','A perfect mirror balances the Sun at 1.53 g/m² at any distance; the page\'s collectors are 1,000 g/m², so they orbit. The temperature takes 20% of the light leaving as the beam.'));return out;},
    'Questions':()=>(M.questions||[]).map(([q,a])=>{const d=el('div','margin:8px 0');d.append(el('div','color:#d8a03a',q),el('div','',a));return d;}),
    'Words':()=>[table((M.glossary||[]).map(([w,d])=>[w,d]))],
    'Timeline':()=>[table((M.timeline||[]).map(r=>[r[0],r[1]]),['Year','What happens'])],
    'Display':()=>{const out=[el('div','color:#c0b4a0;margin-bottom:6px','How the page looks and sounds.')];
      for(const [t,f,state] of [['Narrate: read the captions aloud',()=>{narrate=!narrate;if(!narrate&&window.speechSynthesis)speechSynthesis.cancel();},()=>narrate],
          ['Cinematic: the tour with nothing on the screen',()=>{more.style.display='none';document.body.classList.add('dyson-cine');if(!tour){tour={i:0};tourStep();}},()=>false],
          ['Low detail, for a slow machine',()=>{low=!low;const r=api.renderer;if(r){r.setPixelRatio(low?0.7:Math.min(2,devicePixelRatio));r.shadowMap.autoUpdate=!low;}},()=>low],
          ['Show the frame rate',()=>{fps.style.display=fps.style.display==='none'?'block':'none';},()=>fps.style.display!=='none'],
          ['A light panel colour',()=>{document.body.classList.toggle('dyson-light');},()=>document.body.classList.contains('dyson-light')]]){
        const b=el('button','display:block;margin:4px 0;background:'+(state()?'#5a3a20':'#2a2018')+';color:#f0e6d6;border:1px solid #8a5a30;padding:4px 10px;cursor:pointer;font:13px Georgia,serif',(state()?'✓ ':'')+t);
        b.onclick=()=>{f();if(more.style.display!=='none')fillMore();};out.push(b);}
      return out;},
    'Credits':()=>(M.credits||[]).map(t=>el('p','margin:6px 0',t))};
  function fillMore(){more.textContent='';const bar=el('div','display:flex;flex-wrap:wrap;gap:4px;margin-bottom:8px');
    for(const k of Object.keys(TABS)){const b=el('button','background:'+(k===moreTab?'#5a3a20':'#2a2018')+';color:#f0e6d6;border:1px solid #8a5a30;padding:3px 9px;cursor:pointer;font:13px Georgia,serif',k);b.onclick=()=>{moreTab=k;fillMore();};bar.appendChild(b);}
    const x=el('button','margin-left:auto;background:none;color:#f0e6d6;border:none;font-size:18px;cursor:pointer','×');x.setAttribute('aria-label','Close');x.onclick=()=>{more.style.display='none';};bar.appendChild(x);
    more.appendChild(bar);for(const n of TABS[moreTab]())more.appendChild(n);}
  addEventListener('keydown',e=>{if(e.key==='Escape'){more.style.display='none';real.style.display='none';realOpen=false;}});

  // ---- narration: the captions read aloud, by the browser's own voice ----
  let narrate=false;const capShow=kit.caption;
  kit.caption=(t,secs)=>{capShow(t,secs);if(narrate&&t&&window.speechSynthesis){speechSynthesis.cancel();const u=new SpeechSynthesisUtterance(t);u.rate=1;speechSynthesis.speak(u);}};
  // ---- cinematic: the tour with nothing on the screen but the scene and the captions ----
  const cine=document.createElement('style');cine.textContent='body.dyson-cine #ui,body.dyson-cine #stages,body.dyson-cine #views,body.dyson-cine #hud,body.dyson-cine #title,body.dyson-cine #side{opacity:0!important;pointer-events:none!important}';document.head.appendChild(cine);
  {const lt=document.createElement('style');lt.textContent='body.dyson-light #dyson-caption,body.dyson-light div[role=dialog]{background:rgba(244,238,226,.95)!important;color:#2a2018!important}';document.head.appendChild(lt);}
  // ---- low detail, and the frame rate ----
  let low=false;const fps=el('div','position:fixed;right:12px;bottom:calc(var(--barh,56px) + 62px);font:12px monospace;color:#9fd8ff;background:rgba(0,0,0,.6);padding:2px 6px;z-index:9;display:none');document.body.appendChild(fps);
  {let n=0,t0=performance.now();animHooks.push(()=>{n++;const t=performance.now();if(t-t0>1000){if(fps.style.display!=='none')fps.textContent=(n*1000/(t-t0)).toFixed(0)+' fps · '+(api.renderer||{info:{render:{calls:0}}}).info.render.calls+' draws';n=0;t0=t;}});}

  {const setBar=()=>{const ui=document.getElementById('ui');if(ui)document.documentElement.style.setProperty('--barh',Math.ceil(ui.getBoundingClientRect().height)+'px');};
    setTimeout(()=>{setBar();const ui=document.getElementById('ui');if(ui&&window.ResizeObserver)new ResizeObserver(setBar).observe(ui);else addEventListener('resize',setBar);},0);}
  const buttons={'Stages':()=>{const o=!panel.classList.contains('open');panel.classList.toggle('open',o);const vp=document.getElementById('views');if(vp&&o)vp.classList.remove('open');},
    'Labels':()=>{labelsOn=!labelsOn;for(const k of ORDER)if(O[k].labels)O[k].labels(labelsOn);},
    'Chart':()=>{kit.chart.toggle();if(kit.chart.on){charts[cur]();if(cur==='swarm')O.swarm.active(true);}},
    'Tour':()=>{if(tour){endTour();return;}tour={i:0};const b=[...document.querySelectorAll('#ui button')].find(q=>q.textContent==='Tour');if(b)b.textContent='End the tour';tourStep();},
    'What is real':()=>{realOpen=real.style.display==='none';if(realOpen)fillReal();real.style.display=realOpen?'block':'none';},
    'Events':()=>{evBox.style.display=evBox.style.display==='none'?'block':'none';},
    'More':()=>{const o=more.style.display==='none';if(o)fillMore();more.style.display=o?'block':'none';},
    'Share':()=>{const u=location.href,ok=()=>kit.caption('Link to this view copied: '+u,5);
      if(navigator.clipboard&&navigator.clipboard.writeText)navigator.clipboard.writeText(u).then(ok,()=>prompt('Copy this link',u));else prompt('Copy this link',u);}};
  for(const k of ORDER)Object.assign(buttons,O[k].buttons||{});
  const hud={
    mine:y=>'the works at 78° north · '+O.mine.numbers.NR+' rails of '+(O.mine.numbers.LEN/1000).toFixed(1)+' km, one firing, a slug a second · year '+y.toFixed(1)+': '+(y>=G.years?'the swarm is whole':G.works(y)<1.5?'this is the only works on Mercury':'Mercury\'s industry does the work of '+big(G.works(y))+' works like this'),
    foundry:y=>{const per=G.collectorM2*G.areal/(G.worksKgS*G.yieldF),all=y<G.years?G.collectors(y)*Math.LN2/G.Td/31557600:0;
      // light from the Earth: Earth and Mercury on circular orbits, the year on the bar
      const a1=2*Math.PI*y,a2=2*Math.PI*y/0.2408,dx=Math.cos(a1)-0.387*Math.cos(a2),dz=Math.sin(a1)-0.387*Math.sin(a2),lag=Math.hypot(dx,dz)*8.317;
      return 'the foundry, 97,000 km off Mercury · year '+y.toFixed(1)+': '+big(G.collectors(y))+' collectors made; here one every '+(per/60).toFixed(0)+' minutes'+(all>1?', in all '+big(all)+' a second':'')+' · the Earth\'s orders are '+lag.toFixed(1)+' light-minutes old';},
    receiver:y=>'a receiver station, 36,000 km above the equator · year '+y.toFixed(1)+': '+(earthTake(G,y).share<=0?'being readied: the swarm spends all it has on its own growth until year '+earthTake(G,y).y0.toFixed(1):'lasers in from the swarm, microwaves down; the Earth takes '+watts(earthTake(G,y).W)),
    rectenna:y=>'a rectenna, '+O.rectenna.site+', '+(2*O.rectenna.numbers.AX/1000)+' by '+(2*O.rectenna.numbers.AZ/1000)+' km, about 2 GW · year '+y.toFixed(1)+': '+(earthTake(G,y).share<=0?(y<earthTake(G,y).y0-1.5?'not built yet: the posts go in from year '+(earthTake(G,y).y0-1.5).toFixed(1):'being built; the beam comes in year '+earthTake(G,y).y0.toFixed(1)):(O.rectenna.pilotOff?'pilot beam cut: ':'')+(O.rectenna.power).toFixed(2)+' GW'+(O.rectenna.rain?' in the rain':'')+(O.rectenna.night?', at night':'')),
    grid:y=>{const E=earthTake(G,y);return 'the Earth at night · year '+y.toFixed(1)+': '+(E.share<=0?'no rectennas yet (the first in year '+E.y0.toFixed(1)+')':E.rectennas.toLocaleString()+' rectennas, '+watts(E.W)+', '+(E.share*100).toFixed(0)+'% of what humanity uses');},
    swarm:y=>'the inner Solar System · year '+y.toFixed(1)+': '+(G.coverage(y)*100<0.01?'under 0.01':(G.coverage(y)*100).toPrecision(3))+'% of the Sun caught · Mercury '+(G.mercuryLeftKg(y)/G.mercuryKg*100).toFixed(0)+'% left'};
  return {radius:C.radius||2000,minD:C.minD||4,
    get pick(){return O[cur].pick||[];},
    buttons,
    onView:(name,v)=>{panel.classList.remove('open');captionFor(name);if(v&&v.stage)show(v.stage);if(v&&v.stage&&O[v.stage].filter)O[v.stage].filter(v.filter);if(v&&v.year!=null){T.year=Math.min(YMAX,v.year);stop();}},
    hashExtra:()=>'stage='+cur+'&year='+T.year.toFixed(1),
    fingerprintRows:()=>{const rows=[];ORDER.forEach((k,i)=>{for(const r of (O[k].rows?O[k].rows():[]))rows.push(Object.assign({kind:k},r,{h:(r.h||0)+i*1e6}));});
      rows.push({kind:'growth',x:G.years,z:G.swarmKgFull/1e20,w:G.fracMercury,h:3e6});return rows;},
    hudOnly:now=>hud[cur](T.year)};
}
