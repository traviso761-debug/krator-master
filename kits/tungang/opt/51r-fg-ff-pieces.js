// prefix: fg
// ================================================================= THE FELL-FIRE SET (PLAN-FELLBANDS.md FB1: a raider band's fastness on the fells)
// The pieces a band's fell-fire is drawn with beside the Fellgang set's own (the head's house, huts, the smithy, the pens, a
// booth): the fire itself (the old picket brazier, a ring of spiked drums never let go out), the cold-cellar vault under a
// cairn, the sledge park that is the store, the captives' pen (bars with a brazier lit behind them), the cairn lookout, the
// gate in the hollow's notch, the token's post (the Feather, the Ivory Ring, the Notched Horn: v 0, 1, 2), the wrestling
// ring, the Deeds wall (marks and tallies, no English) and the trophy poles. core/camp/fellgang/53-camp-fellband.js lays them
// (KCAMP.fellBand -> KCAMP.outlawHQ); 51s-fg-ff-camp.js draws a laid fell-fire. Every opening has its leaf, bars or a lit fire.
Object.assign(TG.fg.BOX,{
 'fg-ff-fire':{w:9,d:9,h:2.6,form:'fixture',what:'the fell-fire: the band\'s picket brazier and its ring of drums'},
 'fg-ff-cellar':{w:5,d:5,h:2.4,form:'round',what:'the vault: a cold-cellar dug under a cairn, its hatch lidded in plate'},
 'fg-ff-sledges':{w:12,d:7.5,h:2,form:'yard',what:'the store: the taken sledges with their ice, sacks and crates'},
 'fg-ff-pen':{w:7,d:5,h:3,form:'house',what:'the captives\' pen: drystone, a front of bars, a brazier lit inside'},
 'fg-ff-cairnpost':{w:3.4,d:3.4,h:3.4,form:'fixture',what:'a lookout: a cairn with a windbreak, a lantern and a signal drum'},
 'fg-ff-gate':{w:10,d:3,h:4.4,form:'wall',what:'the gate in the notch: drystone piers, a rail lintel, plate leaves'},
 'fg-ff-featherpost':{w:2.2,d:1.2,h:3.2,form:'fixture',what:'the token\'s post, where it is sold and the toll left'},
 'fg-ff-ring':{w:9,d:9,h:1.6,form:'yard',what:'the wrestling ring by the fire'},
 'fg-ff-deeds':{w:8,d:1.4,h:2.6,form:'wall',what:'the Deeds wall: every Boast a mark, made good or not'},
 'fg-ff-trophies':{w:4,d:4,h:4.2,form:'fixture',what:'the trophy poles'}});
/* a spiked drum brazier: a rusted drum on three stones, holes punched round it, spikes on its rim, embers and flame inside */
function fgFfDrum(x,z,r,h,C,lit){const rc=fgCol('rust',C),sc=fgCol('stoneD',C);
 for(let k=0;k<3;k++){const a=k*TAU/3+.4;box('stoneD',x+Math.cos(a)*r*.7,0,z+Math.sin(a)*r*.7,.22,.16,.22,sc);}
 cyl('rust',x,.16,z,r,h,rc,12);ring('iron',x,.16+h,z,r+.01,.025,P('iron'),0,0,0,12);
 for(let k=0;k<8;k++){const a=k*TAU/8;fgSpike([x+Math.cos(a)*r,.16+h,z+Math.sin(a)*r],[Math.cos(a)*.3,1,Math.sin(a)*.3],r*.6);}
 for(let k=0;k<6;k++){const a=k*TAU/6+.26;ellip('glow',x+Math.cos(a)*(r+.004),.16+h*.45,z+Math.sin(a)*(r+.004),.045,.045,.02,hc(0xff7a2a),-a+PI/2,5);}
 if(lit!==false&&!C.worn){for(let k=0;k<4;k++)ellip('glow',x+(k%2-.5)*r*.6,.16+h+.04,z+(k>>1)*r*.5-r*.25,r*.34,.08,r*.3,hc(k%2?0xd04a18:0xff9a3a),0,5);
  smokeAt(x,.16+h+.5,z,{r:r*.8});haloAt(x,.16+h+.3,z,0xff7a2a,r>.35);}}
defBuilding({key:'fg-ff-fire',name:'The fell-fire',seed:9501,cls:'fixture',w:9,d:9,h:2.6,budget:8000,
 tags:{types:['plaza'],style:'salvage',role:'fire',light:'flame'},
 note:'the band\'s picket brazier grown up: a great spiked drum never let go out, six drums round it, split-log benches, a windbreak of plate on the windward side and the tally of the days the fire has burned',
 build(o){const C=fgCx(o),wc=fgCol('wood',C),pc=fgCol('pole',C);
  fgFfDrum(0,0,.62,1.05,C);
  for(let k=0;k<6;k++){const a=k*TAU/6+.3;fgFfDrum(Math.cos(a)*3.5,Math.sin(a)*3.5,.3,.82,C);}
  /* the benches between the drums, facing the great drum */
  for(let k=0;k<6;k++){const a=k*TAU/6+.3+TAU/12;W(Math.cos(a)*2.3,0,Math.sin(a)*2.3,-a+PI/2,()=>{box('wood',0,.38,0,1.7,.1,.4,wc);for(const sx of [-.62,.62])cyl('pole',sx,0,0,.1,.38,pc,6);});}
  /* the windbreak: plate and tin sheets on poles round the back half, the tally of the days burned painted on it */
  for(let k=0;k<5;k++){const a=PI+(k-2)*.34,x=Math.cos(a)*4.25,z=Math.sin(a)*4.25;W(x,0,z,-a-PI/2,()=>{const kind=k%2?'tin':'plate';
   box(kind,0,0,0,1.45,2.1+(k%3)*.18,.05,fgCol(kind,C),0,(k-2)*.03);pole('pole',[.7,0,-.06],[.7,2.4,-.06],.05,pc,5);
   if(k===2)for(let t=0;t<4;t++)fgTally(5,-.45+t*.3,.6,.03,.34,P('white'));});}
  fgNote('fire',1);}});
defBuilding({key:'fg-ff-cellar',name:'The cold-cellar (the band\'s vault)',seed:9502,cls:'landmark',w:5,d:5,h:2.4,budget:3200,
 tags:{types:['infrastructure'],style:'drystone',role:'vault',job:'warehousing'},
 note:'dug into the frozen ground under a drystone cairn; its hatch faces the yard, a plate lid hasped and chained shut, an aurochs skull on top',
 build(o){const C=fgCx(o),col=fgCol('stone',C),sc=fgCol('stoneD',C),pl=fgCol('plate',C);
  cyl('stone',0,Math.min(0,C.lo+.2),0,2.3,.3-Math.min(0,C.lo+.2),col,14);
  for(let k=0;k<4;k++)sector('stone',0,0,0,2.2-k*.45,0,TAU,.3+k*.42,.72+k*.42,k%2?sc:col,14);
  /* the hatch: a stone kerb and a sloped plate lid, hasp and chain, steps would go down under it */
  W(0,0,1.55,0,()=>{box('stoneD',0,.3,0,1.5,.5,1.2,sc,0,-.35);box('plate',0,.62,.05,1.3,.06,1.05,pl,0,-.35);
   for(const sx of [-.45,.45])box('iron',sx,.6,.1,.12,.03,.9,P('iron'),0,-.35);ring('iron',0,.42,.62,.07,.018,P('iron'),0,PI/2,0,8);cord('iron',[[0,.42,.62],[.3,.34,.7],[.55,.3,.62]],.014,P('iron'));});
  ellip('skull',0,2.05,0,.3,.22,.38,P('skull'),0,6);for(const s of [-1,1])beam('horn',[s*.22,2.18,0],[s*.75,2.5,-.1],.07,P('horn'),true,5,.02);}});
/* a sledge: plate-shod runners turned up at the prow, a plank bed, its load (o.load: ice, sacks, crates) */
function fgFfSledge(x,z,ry,C,load){const wc=fgCol('wood',C),pl=fgCol('plate',C),L=3.4;
 W(x,0,z,ry,()=>{for(const sx of [-.55,.55]){box('plate',sx,0,0,.08,.12,L,pl);beam('plate',[sx,.06,L/2],[sx,.6,L/2+.35],.08,pl,false,4);}
  for(let k=0;k<4;k++)box('wood',0,.12,-L/2+.4+k*.85,1.3,.12,.12,wc);box('wood',0,.24,0,1.3,.05,L-.4,wc);
  if(load==='ice'){for(let i=0;i<3;i++)for(let j=0;j<2;j++)box('ice',(j-.5)*.55,.29+i*.36,-.9,.5,.34,.5,P('ice'));for(let j=0;j<4;j++)box('ice',((j%2)-.5)*.55,.29,.2+(j>>1)*.55,.5,.34,.5,P('ice'));box('straw',0,.29,1.2,1.1,.12,.5,P('sawdust'));}
  else if(load==='sacks'){for(let k=0;k<6;k++)ellip('hide',((k%2)-.5)*.55,.5+(k>4?.3:0),-1+Math.floor(k/2)*.7,.3,.26,.36,P('hide'),0,6);}
  else{for(let k=0;k<3;k++)box('wood',0,.29,-1+k*.95,.9,.6,.8,wc,(k-1)*.08);box('hide',0,.89,0,1.2,.05,2.6,P('hide'));}
  cord('rope',[[-.55,.62,L/2+.3],[0,.4,L/2+1.2],[.55,.62,L/2+.3]],.02,P('rope'));});}
defBuilding({key:'fg-ff-sledges',name:'The sledge park (the band\'s store)',seed:9503,cls:'prop',w:12,d:7.5,h:2,budget:5200,
 tags:{types:['infrastructure'],style:'salvage',role:'store',job:'warehousing'},
 note:'the store: the Ice-cutters\' taken sledges drawn up in a row, their ice packed in sawdust, the salt and grain in sacks, crates under hides; the sacks and crates are the catalog\'s',
 build(o){const C=fgCx(o),loads=['ice','ice','sacks','crates'];
  for(let k=0;k<4;k++)fgFfSledge(-4.2+k*2.8,-.6+(k%2)*.4,(fgU(C,10+k)-.5)*.12,C,loads[(k+(C.v|0))%4]);
  fgFurn('generic_sack',-5,null,3.1,.4);fgFurn('generic_sack',-4.2,null,3.3,-.2);fgFurn('generic_crate',4.6,null,3,0);fgFurn('generic_barrel',3.4,null,3.2,0);
  for(const x of [-5.6,5.6]){pole('pole',[x,0,-3.5],[x,1.6,-3.5],.06,fgCol('pole',C),5);}cord('rope',[[-5.6,1.5,-3.5],[0,1.25,-3.6],[5.6,1.5,-3.5]],.018,P('rope'));}});
defBuilding({key:'fg-ff-pen',name:'The captives\' pen',seed:9504,cls:'building',w:7,d:5,h:3,budget:5200,
 tags:{types:['military'],style:'drystone',role:'cages'},
 note:'drystone on three sides under a turf roof on fir poles, the front all iron bars and a barred gate leaf, a brazier lit inside so the bars stand against a fire, not a dark hole; straw, chain rings on the back wall',
 build(o){const C=fgCx(o),hw=3.3,hd=2.3,wh=2.3,col=fgCol('stone',C),pc=fgCol('pole',C),ic=P('iron');
  fgPlinth(-hw,hw,-hd,hd,C);
  fgWall(-hw,-hd,hw,-hd,.6,0,wh,C,col);fgWall(-hw,-hd,-hw,hd,.6,0,wh,C,col);fgWall(hw,-hd,hw,hd,.6,0,wh,C,col);
  box('straw',0,.02,-.2,hw*2-1.2,.06,hd*2-1.2,P('straw'));
  /* the roof: fir poles across, a turf slab with plate patches */
  for(let k=0;k<6;k++)pole('pole',[-hw-.1,wh+.05,-hd+.3+k*.82],[hw+.1,wh+.05,-hd+.3+k*.82],.07,pc,5);
  box('turf',0,wh+.12,0,hw*2+.5,.24,hd*2+.4,fgCol('turf',C));fgPatch(-1,wh+.38,.6,1.2,.05,0,C,'rust');
  /* the bars: a rail sill and head, bars at 0.14 m, the gate leaf of bars hung on the east post (shut) */
  const zf=hd-.15;box('iron',0,.05,zf,hw*2-.6,.1,.12,ic);box('iron',0,wh-.1,zf,hw*2-.6,.1,.12,ic);
  for(let x=-hw+.4;x<=hw-.4;x+=.14){if(x>.4&&x<1.5)continue;pole('iron',[x,.1,zf],[x,wh-.1,zf],.018,ic,4);}
  for(let x=.46;x<1.5;x+=.14)pole('iron',[x,.12,zf+.08],[x,2.02,zf+.08],.016,ic,4);box('iron',.95,.12,zf+.08,1.1,.06,.05,ic);box('iron',.95,1.96,zf+.08,1.1,.06,.05,ic);
  ring('iron',1.42,1.1,zf+.14,.08,.02,ic,0,PI/2,0,8);door(.95,0,zf,0,1.1,2);
  /* inside: the brazier, chain rings on the back wall, a water pail */
  fgFfDrum(-1.6,-.6,.26,.7,C);for(const x of [-1.2,0,1.2]){ring('iron',x,1.2,-hd+.32,.09,.022,ic,0,0,0,8);cord('iron',[[x,1.1,-hd+.32],[x+.1,.1,-hd+.6]],.012,ic);}
  cyl('wood',2,0,-.9,.22,.36,fgCol('wood',C),8);fgNote('captiveBeds',6);}});
defBuilding({key:'fg-ff-cairnpost',name:'A lookout cairn',seed:9505,cls:'fixture',w:3.4,d:3.4,h:3.4,budget:2600,
 tags:{types:['military'],style:'drystone',role:'lookout'},
 note:'on the hollow\'s rim: a drystone cairn, a half ring of plate against the wind, a horn lantern on a pole and a drum of plate to signal the fire',
 build(o){const C=fgCx(o),col=fgCol('stone',C),pc=fgCol('pole',C);
  cyl('stone',0,Math.min(0,C.lo+.2),0,1.2,.3-Math.min(0,C.lo+.2),col,12);for(let k=0;k<3;k++)sector('stone',0,0,0,1.05-k*.28,0,TAU,.3+k*.35,.65+k*.35,k%2?fgCol('stoneD',C):col,12);
  for(let k=0;k<4;k++){const a=PI*1.1+k*.38,x=Math.cos(a)*1.45,z=Math.sin(a)*1.45;W(x,0,z,-a-PI/2,()=>box(k%2?'tin':'plate',0,0,0,.95,1.5,.05,fgCol(k%2?'tin':'plate',C)));}
  pole('pole',[.9,0,.9],[.9,3.2,.9],.06,pc,6);pole('pole',[.9,3.1,.9],[1.3,3.1,.9],.03,pc,4);
  box('horn',1.3,2.65,.9,.22,.34,.22,P('horn'));if(!C.worn){ellip('glow',1.3,2.82,.9,.07,.1,.07,hc(0xffb04a),0,5);haloAt(1.3,2.82,.9,0xffa040,false);}
  cyl('rust',-.6,0,1.05,.3,.5,fgCol('rust',C),10);cyl('hide',-.6,.5,1.05,.3,.02,P('hide'),10);beam('wood',[-.9,.6,1.3],[-.55,.95,1.5],.025,fgCol('wood',C),true,4);}});
defBuilding({key:'fg-ff-gate',name:'The gate in the notch',seed:9506,cls:'building',w:10,d:3,h:4.4,budget:5200,
 tags:{types:['military'],style:'drystone',role:'gate'},
 note:'two drystone piers in the hollow\'s notch, a lintel of scrap rail with an aurochs skull on it, two leaves of Ancient plate on fir frames (one ajar by day), spikes along the top',
 build(o){const C=fgCx(o),col=fgCol('stone',C),pc=fgCol('pole',C),pl=fgCol('plate',C),gw=4.2;
  for(const s of [-1,1]){box('stone',s*(gw/2+1),Math.min(0,C.lo),0,2,3.9-Math.min(0,C.lo),2.4,col);box('stoneD',s*(gw/2+1),3.9,0,2.2,.18,2.6,fgCol('stoneD',C));
   fgWall(s*(gw/2+2),0,s*5,0,1.2,0,2.6,C,col);}
  beam('iron',[-gw/2-1.8,4.1,.2],[gw/2+1.8,4.1,.2],.16,P('iron'),false,4);
  ellip('skull',0,4.35,.35,.32,.26,.42,P('skull'),0,6);for(const s of [-1,1])beam('horn',[s*.24,4.5,.35],[s*.95,4.85,.1],.08,P('horn'),true,5,.02);
  for(let x=-gw/2-1.6;x<=gw/2+1.6;x+=.55)fgSpike([x,4.18,.2],[0,1,.15],.35);
  /* the leaves: the west shut, the east ajar; each a fir frame faced in plate */
  for(const s of [-1,1]){const lw=gw/2-.05;svLeaf(s*gw/4,0,.1,0,lw,3.4,{mk:'plate',col:C.worn?0xb8b2a4:0xffffff,t:.06,ajar:s>0&&!C.worn?.45:0,name:'a gate leaf of plate'});
   pole('pole',[s*(gw/2-.02),0,.1],[s*(gw/2-.02),3.6,.1],.09,pc,6);}
  door(0,0,.1,0,gw,3.4);fgSign('gate',-gw/2-1,2.4,1.22,0,C,{ch:.24});}});
defBuilding({key:'fg-ff-featherpost',name:'The token\'s post',seed:9507,cls:'fixture',w:2.2,d:1.2,h:3.2,budget:1800,
 tags:{types:['plaza'],style:'salvage',role:'tribute',job:'customs'},
 note:'a fir post with a crossbar where the band\'s token is sold and the toll left: v 0 Wildcat\'s Feathers (red-ochre, notched), v 1 the Hornbairns\' ivory rings, v 2 the Crag Drove\'s notched horn tips; a plate toll box on a stone at its foot',
 build(o){const C=fgCx(o),pc=fgCol('pole',C),v=(C.v|0)%3;
  pole('pole',[0,Math.min(0,C.lo),0],[0,3.1,0],.09,pc,6);beam('pole',[-.9,2.55,0],[.9,2.55,0],.05,pc,true,5);
  for(let k=0;k<7;k++){const x=-.8+k*.27;cord('rope',[[x,2.55,0],[x,2.2,0]],.008,P('rope'));
   if(v===0){box('paint',x,1.8,0,.05,.42,.012,P('red'),0,0,(fgU(C,30+k)-.5)*.3);box('paint',x,2.02,.006,.02,.18,.008,P('ochre'));}
   else if(v===1)ring('horn',x,2.12,0,.075,.018,P('skull'),0,PI/2,0,10);
   else cone('horn',x,1.98,0,.05,.22,P('horn'),6);}
  box('stone',.55,0,.5,.6,.5,.5,fgCol('stone',C));box('plate',.55,.5,.5,.46,.3,.36,fgCol('plate',C));box('rust',.55,.81,.5,.5,.03,.4,fgCol('rust',C));
  fgSign('token',0,1.0,.1,0,C,{ch:.16});}});
defBuilding({key:'fg-ff-ring',name:'The wrestling ring',seed:9508,cls:'prop',w:9,d:9,h:1.6,budget:2600,
 tags:{types:['plaza'],style:'drystone',role:'ring'},
 note:'packed earth inside a ring of stones and a rope on four posts, a log bench for the watchers and a horn of drink set out',
 build(o){const C=fgCx(o),col=fgCol('stone',C),pc=fgCol('pole',C);
  cyl('stoneD',0,0,0,3.7,.04,hc(0x6a5a48),20);
  for(let k=0;k<18;k++){const a=k*TAU/18+(fgU(C,40+k)-.5)*.1;ellip('stone',Math.cos(a)*3.9,.1,Math.sin(a)*3.9,.28,.2,.24,col,a,6);}
  const pts=[];for(let k=0;k<4;k++){const a=k*TAU/4+PI/4,x=Math.cos(a)*4.2,z=Math.sin(a)*4.2;pole('pole',[x,0,z],[x,1.3,z],.07,pc,6);pts.push([x,1.15,z]);}
  pts.push(pts[0]);cord('rope',pts,.025,P('rope'));
  W(0,0,-4.4+.1,0,()=>{box('wood',0,.38,0,3,.1,.4,fgCol('wood',C));for(const sx of [-1.1,1.1])cyl('pole',sx,0,0,.1,.38,pc,6);});
  beam('horn',[1.6,.48,-4.3],[1.9,.62,-4.3],.06,P('horn'),true,5,.03);}});
defBuilding({key:'fg-ff-deeds',name:'The Deeds wall',seed:9509,cls:'building',w:8,d:1.4,h:2.6,budget:3800,
 tags:{types:['civic'],style:'drystone',role:'deeds',job:'scribing'},
 note:'the band\'s Deeds at the fire: a drystone wall faced in plate, each Boast a family mark, a white square where it was made good and a red cross where not, the tallies under; no English (the Fellgangs\' marks)',
 build(o){const C=fgCx(o),col=fgCol('stone',C),n=12+((fgU(C,50)*8)|0);
  fgWall(-3.8,0,3.8,0,1,0,2.3,C,col);box('stoneD',0,2.3,0,7.8,.14,1.1,fgCol('stoneD',C));
  for(let k=0;k<4;k++)box(k%2?'plate':'tin',-2.85+k*1.9,.45,.53,1.75,1.7,.04,fgCol(k%2?'plate':'tin',C),0,(fgU(C,60+k)-.5)*.04);
  for(let i=0;i<n;i++){const col2=i%6,row=Math.floor(i/6),x=-3.2+col2*1.28,y=1.85-row*.55;if(y<.6)break;
   fgMark(i*7+3,x,y,.57,0,.3);const good=fgU(C,70+i)<.78;
   if(good)box('paint',x+.36,y-.08,.565,.16,.16,.01,P('white'));else for(const a of [PI/4,-PI/4])box('paint',x+.36,y-.08,.57,.05,.22,.01,P('red'),0,0,a);
   fgTally(1+((fgU(C,90+i)*5)|0),x+.05,y-.32,.57,.13,P('ochre'));}}});
defBuilding({key:'fg-ff-trophies',name:'The trophy poles',seed:9510,cls:'fixture',w:4,d:4,h:4.2,budget:2600,
 tags:{types:['plaza'],style:'salvage',role:'trophies'},
 note:'three poles by the fire: a Labber\'s white helmet, a Lizard\'s scale, aurochs and tusker skulls, taken sledge prows; heroes and deeds, no spirits',
 build(o){const C=fgCx(o),pc=fgCol('pole',C);
  const P3=[[-1.2,-.6],[1.1,-.9],[.1,1.1]];P3.forEach(([x,z],i)=>{pole('pole',[x,Math.min(0,C.lo),z],[x,3.8+i*.2,z],.08,pc,6);
   if(i===0){ellip('plate',x,3.95,z,.22,.2,.24,fgCol('plate',C),0,8);box('paint',x,3.9,z+.2,.26,.06,.02,P('black'));}
   else if(i===1){box('paint',x,3.6,z,.5,.6,.05,hc(0x4a6a4a),0,.1);ellip('skull',x,3.0,z+.1,.26,.2,.34,P('skull'),0,6);}
   else{ellip('skull',x,4.05,z,.3,.22,.38,P('skull'),0,6);for(const s of [-1,1])beam('horn',[x+s*.22,4.15,z],[x+s*.7,4.5,z-.15],.07,P('horn'),true,5,.02);}
   for(let k=0;k<3;k++)ring('rope',x,1.4+k*.5,z,.1,.02,P('rope'),0,0,0,8);});
  for(const [x,z,ry] of [[-1.6,1.2,.4],[1.7,.8,-.5]])W(x,0,z,ry,()=>{box('plate',0,0,0,.1,.12,1.4,fgCol('plate',C),.3);beam('plate',[0,.06,.7],[0,.6,1.05],.08,fgCol('plate',C),false,4);});}});
