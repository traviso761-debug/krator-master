/* ================================================================= THE IRON REPUBLIC: guild halls and mercenary halls, drawn (the defs hl_rep_hall_*)
   [draw] A hall's record (87hr, RHALL: a KHALL.spec) drawn by the Vernacular helper layer's hall drawer (kits/iziz-vernacular
   extra/87ha, vnhDraw, read in place) in the Republic's dress: brick for a lodge and for the Frikompanier, cream stucco for a
   guild's hall and great hall, on a fieldstone socle with an ashlar cap, sash windows in ashlar surrounds (slits on a company's
   outer faces), an ashlar cornice or a tarred board under the eaves, slate on every roof.
   The defs take o.kind ('guild' | 'company' | 'bourse'), o.trade, o.tradition, o.bourse, o.rank, o.seed or o.v, o.cut
   ('ground' | 'upper'):
     hl_rep_hall_lodge, hl_rep_hall_town, hl_rep_hall_great   a guild's lodge, hall and great hall
     hl_rep_hall_company                                      a Frikompani's lodge or company hall (a free-giant band's at its scale)
     hl_rep_hall_bourse                                       the Roketstad kontor's hiring bourse
   Seeds 38301-38399. */
const RPH_BRICK=[0x8a4a36,0x7a4232,0x965640];
const RPH_DRESS={seed:38301,
 it:{wall:'vPlaster',inner:'vPlaster',plinth:'hRubB',yard:'vStone',shed:'vStone',earth:'hCobble'},
 cols(H){const brick=H.wealth==='lodge'||H.style.kind==='company',bk=hC(vPick(RPH_BRICK));return{wall:brick?bk:hC(vPick(HPAL.stucco)),brick:bk,isBrick:brick,inner:hC(0xe8dcc0),em:hC(H.style.emblem),band:hC(vPick(HPAL.ashlar)),
  white:hC(0xf3ead8),stone:hC(vPick(HPAL.rubble)),dark:hC(vPick(HPAL.tar)),tim:hC(vPick(HPAL.pine)),gold:hC(vPick(HPAL.gold)),earth:hC(0x7a6a58),straw:hC(0xc8b070),bronze:hC(0x9a7a3a),iron:hC(0x3a3a40),
  roof:hC(vPick(HPAL.slate)),anc:hC(0xd2cec6)};},
 roof(x,y,z,w,d,ry,col,H,g){hnGable(x,y,z,w,d,/^shed|^apart/.test(g.id)?.55:.8,ry,'hGableSc',col.roof,.5,'vGablePl',col.wall);},
 win(x,y,z,ry,w,h,col,H,slit){vnWin(x,y,z,ry,w,h,slit?'open':vLit()?'lit':'glass','vStone',col.band,false);},
 door(x,y,z,ry,w,h,col,H){vnDoor(x,y,z,ry,w,h,'vStone',col.band,col.dark,false);},
 /* the chapterhouse (core/hall PLAN-CHAPTERHOUSES.md, Roketstad HM-15): the cone in slate (2,950 m: snow), the drum in cream
    stucco; the tower a stucco shaft with ashlar quoins and a slate cap under the Order's bell frame (the drawer's), the weather
    vane its finial (the aerial in it) */
 cone:0x565c66,drumWall:0xeee3c8,
 tower(t,col,H){const tx=(t.x0+t.x1)/2,tz=(t.z0+t.z1)/2,tw=t.x1-t.x0,pl=.45,hh=t.h-pl;hnSocle(tx,pl,tz,tw+.2,1.2,tw+.2,0);
  vB('vPlaster',tx,pl+1.2,tz,tw,hh-1.2,tw,0,hC(vPick(HPAL.stucco)));hnRBQuoins(tx,pl+1.2,tz,tw,hh-1.2,tw,0);
  vB('vStone',tx,t.h-.35,tz,tw+.5,.35,tw+.5,0,col.band);},
 band(g,y,col,H,rich){for(const f of['N','S','E','W']){const ax=f==='N'||f==='S';
  vnhFace(rich?'vStone':'vWood',f,f==='E'?g.x1:f==='W'?g.x0:(g.x0+g.x1)/2,y-(rich?.45:.4),f==='S'?g.z1:f==='N'?g.z0:(g.z0+g.z1)/2,(ax?g.x1-g.x0:g.z1-g.z0)+.16,rich?.36:.3,rich?.1:.05,0,rich?col.band:col.dark);}}};
/* brick is the kit's stone box under a brick tint: the drawer's wall item follows the hall */
function rphDrawHall(G,o,dflt){o=Object.assign({},dflt,o);const v=o.v|0;
 const H=o.hall||RHALL.hall({kind:o.kind,trade:o.trade,rank:o.rank,tradition:o.tradition,bourse:o.bourse,atm:o.atm,masters:o.masters,seed:o.seed!=null?o.seed:KMODHOUSE.seedFor(38301,v,0),
  id:o.id!=null?o.id:undefined});
 const brick=H.wealth==='lodge'||H.style.kind==='company',D=Object.assign({},RPH_DRESS,{it:Object.assign({},RPH_DRESS.it,{wall:brick?'vStone':'vPlaster'})});
 const Hc=o.cut?Object.assign({},H,{id:H.id+'.'+o.cut}):H;G.userData.hall=Hc;vnhDraw(G,RHALL,Hc,D,o);}
/* the Order's chapterhouse at Roketstad (HM-15): KHALL.chapter in the Order's common form, drawn by the Vernacular helper layer's
   chapter drawer (kits/iziz-vernacular/extra/87hc, vncDraw, read in place) in this dress */
function rphDrawChapter(G,o){const v=o.v|0,H=o.hall||RHALL.hall({node:o.node||'HM-15',seed:o.seed!=null?o.seed:KMODHOUSE.seedFor(38371,v,0)});
 const brick=false,D=Object.assign({},RPH_DRESS,{it:Object.assign({},RPH_DRESS.it,{wall:'vPlaster'})});
 const Hc=o.cut?Object.assign({},H,{id:H.id+'.'+o.cut}):H;G.userData.hall=Hc;vncDraw(G,RHALL,Hc,D,o);}
const HRB_HALL={wealth:'civic',lit:true,role:'guild'};
HL.def({key:'hl_rep_hall_lodge',name:'Guild lodge',branch:'republican',family:'Guild and mercenary halls',tags:Object.assign({type:['civic']},HRB_HALL),w:26,d:44,h:13,build:(G,o)=>{reseed(38311+(o.v|0));rphDrawHall(G,o,{kind:'guild',trade:'smiths',rank:'lodge'});}});
HL.def({key:'hl_rep_hall_town',name:'Guild hall',branch:'republican',family:'Guild and mercenary halls',tags:Object.assign({type:['civic']},HRB_HALL),w:30,d:68,h:16,build:(G,o)=>{reseed(38321+(o.v|0));rphDrawHall(G,o,{kind:'guild',trade:'smiths',rank:'hall'});}});
HL.def({key:'hl_rep_hall_great',name:'Great guild hall',branch:'republican',family:'Guild and mercenary halls',tags:Object.assign({type:['civic']},HRB_HALL),w:62,d:192,h:17,build:(G,o)=>{reseed(38331+(o.v|0));rphDrawHall(G,o,{kind:'guild',trade:'smiths',rank:'great'});}});
HL.def({key:'hl_rep_hall_company',name:'Frikompani hall',branch:'republican',family:'Guild and mercenary halls',tags:Object.assign({type:['civic','military','multi-family dwelling']},HRB_HALL),w:60,d:108,h:24,build:(G,o)=>{reseed(38341+(o.v|0));rphDrawHall(G,o,{kind:'company',tradition:'MC-01',rank:'hall'});}});
HL.def({key:'hl_rep_hall_bourse',name:'Hiring bourse (the Roketstad kontor)',branch:'republican',family:'Guild and mercenary halls',tags:Object.assign({type:['civic','military','multi-family dwelling']},HRB_HALL),w:52,d:48,h:16,build:(G,o)=>{reseed(38351+(o.v|0));rphDrawHall(G,o,{kind:'bourse',bourse:'roketstad-kontor'});}});
HL.def({key:'hl_rep_hall_chapter',name:'The Order\'s chapterhouse (the chapter at Roketstad)',branch:'republican',family:'The Order of Historians',tags:Object.assign({type:['civic','multi-family dwelling']},HRB_HALL,{role:'chapter'}),w:48,d:58,h:20,
 build:(G,o)=>{reseed(38371+(o.v|0));rphDrawChapter(G,o);}});
