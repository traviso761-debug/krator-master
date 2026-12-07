/* ================================================================= IZIZ VERNACULAR: guild halls and mercenary halls, drawn (the defs vern_hall_*)
   [draw] A hall's record (87hr, IZHALL: a KHALL.spec) drawn by the helper layer's hall drawer (87ha, vnhDraw) in the
   Vernacular's dress: sand plaster (adobe for a lodge) on a sandstone plinth, Iziz-orange stone round every door and window
   and in a course under the eaves, shutters, verdigris copper on a hall's roof and thatch on a lodge's and on the sheds.
   The defs take o.kind ('guild' | 'company' | 'bourse'), o.trade, o.tradition, o.bourse, o.rank, o.seed or o.v, o.cut
   ('ground' | 'upper' | 'top'):
     vern_hall_lodge, vern_hall_town, vern_hall_great   a guild's lodge, hall and great hall
     vern_hall_company                                  a mercenary band's lodge or a company's hall
     vern_hall_watch        the Watch: the hiring bourse in the Ancient police station (o.kind 'company': the Watch's own
                            company hall in the same shell), the settlers' ranges behind the Ancients' yard wall
     vern_hall_reliquary    the Reliquary: the Salvagers' hall in the Ancient laboratory, its sealed store apart behind
   The two shells are drawn to their measure (87ha), not with the Ancients kit's pieces: see that file. Seeds 37301-37399. */
const IZH_DRESS={seed:37301,
 it:{wall:'vPlaster',inner:'vPlaster',plinth:'vStone',yard:'vPlaster',shed:'vPlaster',earth:'vClayB'},
 cols(H){const poor=H.wealth==='lodge';return{wall:vC(vPick(poor?VPAL.adobe:VPAL.sand)),inner:vC(0xe6d2a8),em:vC(H.style.emblem),band:vC(vPick(VPAL.orange)),white:vC(0xf1e6cc),
  stone:vC(vPick(VPAL.stone)),dark:vC(vPick(VPAL.woodRich)),tim:vC(vPick(VPAL.woodMid)),gold:vC(0xc8a23a),earth:vC(0xb08a5a),straw:vC(0xc8b070),bronze:vC(0x9a7a3a),iron:vC(0x4a4a4e),
  roof:vC(vPick(VPAL.thatch)),anc:vC(0xd2cec6)};},
 roof(x,y,z,w,d,ry,col,H,g){const low=H.wealth==='lodge'||/^shed|^apart/.test(g.id);
  if(low)vnGableRoof(x,y,z,w,d,Math.max(1.4,d*.3),ry,'vGableT',col.roof,.7,'vGableW',col.tim,.42);
  else vnGableRoof(x,y,z,w,d,Math.max(1.5,d*.26),ry,'vGableCu',null,.6,'vGablePl',col.wall,.2);},
 win(x,y,z,ry,w,h,col,H,slit){vnWin(x,y,z,ry,w,h,slit?'open':vLit()?'lit':'glass','vStone',col.band,!slit);},
 door(x,y,z,ry,w,h,col,H){vnDoor(x,y,z,ry,w,h,'vStone',col.band,col.dark,false);},
 band(g,y,col,H,rich){for(const f of['N','S','E','W']){const ax=f==='N'||f==='S';
  vnhFace(rich?'vStone':'vPlaster',f,f==='E'?g.x1:f==='W'?g.x0:(g.x0+g.x1)/2,y-(rich?.55:.5),f==='S'?g.z1:f==='N'?g.z0:(g.z0+g.z1)/2,(ax?g.x1-g.x0:g.z1-g.z0)+.1,rich?.3:.4,.05,0,rich?col.band:col.white);}}};
function izhDrawHall(G,o,dflt){o=Object.assign({},dflt,o);const v=o.v|0;
 const H=o.hall||IZHALL.hall({kind:o.kind,trade:o.trade,rank:o.rank,tradition:o.tradition,bourse:o.bourse,atm:o.atm,masters:o.masters,reuse:o.reuse,seed:o.seed!=null?o.seed:KMODHOUSE.seedFor(37301,v,0),
  id:o.id!=null?o.id:undefined});
 const Hc=o.cut?Object.assign({},H,{id:H.id+'.'+o.cut}):H;G.userData.hall=Hc;vnhDraw(G,IZHALL,Hc,IZH_DRESS,o);}
const VTAG_HALL={type:['civic'],wealth:'civic',lit:true,role:'guild'},VTAG_HALL_MIL={type:['civic','military','multi-family dwelling'],wealth:'civic',lit:true,role:'guild'};
VERN.def({key:'vern_hall_lodge',name:'Guild lodge',family:'Guild and mercenary halls',tags:VTAG_HALL,w:24,d:36,h:14,build:(G,o)=>{reseed(37311+(o.v|0));izhDrawHall(G,o,{kind:'guild',trade:'farmers',rank:'lodge'});}});
VERN.def({key:'vern_hall_town',name:'Guild hall',family:'Guild and mercenary halls',tags:VTAG_HALL,w:26,d:52,h:15,build:(G,o)=>{reseed(37321+(o.v|0));izhDrawHall(G,o,{kind:'guild',trade:'farmers',rank:'hall'});}});
VERN.def({key:'vern_hall_great',name:'Great guild hall',family:'Guild and mercenary halls',tags:VTAG_HALL,w:45,d:111,h:16,build:(G,o)=>{reseed(37331+(o.v|0));izhDrawHall(G,o,{kind:'guild',trade:'farmers',rank:'great'});}});
VERN.def({key:'vern_hall_company',name:'Mercenary company\'s hall',family:'Guild and mercenary halls',tags:VTAG_HALL_MIL,w:55,d:66,h:18,build:(G,o)=>{reseed(37341+(o.v|0));izhDrawHall(G,o,{kind:'company',tradition:'MC-07',rank:'hall'});}});
VERN.def({key:'vern_hall_watch',name:'The Watch (the hiring bourse in the Ancient police station)',family:'Guild and mercenary halls',tags:VTAG_HALL_MIL,w:56,d:72,h:26,
 build:(G,o)=>{reseed(37351+(o.v|0));izhDrawHall(G,o,o.kind==='company'?{kind:'company',tradition:'MC-02',rank:'hall',reuse:true}:{kind:'bourse',bourse:'iziz-watch'});}});
VERN.def({key:'vern_hall_reliquary',name:'The Reliquary (the Salvagers\' hall in the Ancient laboratory)',family:'Guild and mercenary halls',tags:Object.assign({},VTAG_HALL,{type:['civic','industry']}),w:44,d:58,h:18,
 build:(G,o)=>{reseed(37361+(o.v|0));izhDrawHall(G,o,{kind:'guild',trade:'salvagers',rank:'hall'});}});
