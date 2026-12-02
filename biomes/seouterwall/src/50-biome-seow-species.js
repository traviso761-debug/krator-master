// ================================================================= SEOW — species (data + kit items): the cordillera's own plants
// The plan's borrowings (PLAN.md sections 4 and 7.3), drawn on the material library's cards, beside the NW outer wall's flora read in
// place (its larch, pines, shrubs and herbs). Where an Earth plant is the model it is named, so the drawing can be checked against it.
//   PUYA (Puya raimondii of the Andean puna; wouterwall's "puya spikes"): a rosette of saw-edged silver-blue leaves, and after decades
//     a spike of 4-9 m that flowers once and dies, standing dead for years: on the sunny slopes, the scree, the col's edges
//   RED GUYED STALK (Krator's own, biomes/godstep): a red fan-crowned stalk held up by its guy-roots in the wet seep gravel: by the
//     brooks, on the fans' live channels, on the tarns' strands (section 4, Oasis 1)
//   SKY POPPY and GOLD POPPY (Meconopsis; the high Andes' and Himalaya's poppies; oidong's sky poppies): blue-violet and golden on
//     the moraines' turf, the col and the puna after the melt, seed capsules by autumn, gone in winter
//   GOLDROOT (Rhodiola rosea, the thin-air stamina herb: section 4): fleshy rosettes in the scree under the crags
// Everything here is DATA and kit definitions; no placement (60). Tags follow the project rule (climate / aridity / abyssal / riparian /
// koppen) plus `zone` (46) and the harvest.
BIO.kit('seouterwall');   // this kit's own registry of items and buckets (core/biome: kits)
(function(){const {TAU,rr,ri}=BIO.fn;
const T3=BIO.host.THREE,C=h=>new T3.Color(h);SEOW.C=C;
const SEASON_K=typeof SEASON==='string'?SEASON:'autumn';SEOW.season=SEASON_K;
const K=(climate,aridity,riparian,koppen,zone)=>({climate,aridity,abyssal:false,riparian,koppen,zone});
const HV=(wood,edible,medicinal,notes,crop)=>({wood,edible:edible||[],medicinal:!!medicinal,notes:notes||'',crop:crop||null});
const PK=(name,tags,hv,items,extra)=>({name,tags:Object.assign(tags,{harvest:hv},extra||{}),items});
SEOW.PLANTS={
 puya:PK('Puya (the cordillera\'s giant bromeliad)',K('cold','semiarid','no',['Dsc','ET'],'puna'),
  HV('the dead spike (firewood where nothing else burns)',[],false,'Puya raimondii of the puna: a rosette of saw-edged silver-blue leaves a man\'s height across; after decades a spike of 4-9 m and thousands of flowers, then it dies and the spike stands for years. A few to a hillside, on the sunny slopes and the scree.'),['puya','puyaspike']),
 guyedstalk:PK('Red guyed stalk',K('cold','semiarid','yes',['Dsc','BSk'],'floor'),
  HV('none',[],false,'Krator\'s own (biomes/godstep): a red fan-crowned stalk held up by its guy-roots in the wet seep gravel by the brooks, on the fans and the tarns\' strands.'),['guyedstalk']),
 skypoppy:PK('Sky poppy',K('cold','semiarid','no',['Dsc','ET'],'moraine'),
  HV('none',[],false,'Meconopsis: nodding blue-violet poppies on the moraines\' turf and the col after the melt; seed capsules by autumn.'),['skypoppy']),
 goldpoppy:PK('Gold poppy',K('cold','semiarid','no',['Dsc','ET'],'puna'),
  HV('none',[],false,'Golden alpine poppies on the puna\'s gravel and the moraines in the short summer.'),['goldpoppy']),
 goldroot:PK('Goldroot',K('polar','arid','no',['ET','Dfc'],'scree'),
  HV('none',['the root (dried: smells of roses)'],true,'Roseroot (Rhodiola rosea), the thin-air stamina herb (PLAN.md section 4): fleshy rosettes in the scree under the crags.','goldroot'),['goldroot'],{crop:'goldroot'}),
 yareta:PK('Cordillera yareta',K('polar','arid','no',['ET','Dfc'],'fellfield'),
  HV('resinous cushion fuel, caulking adhesive resin',[],true,'Azorella compacta: rock-hard emerald cushion domes on high wind-blasted scree and fellfield; burns hot as fuel where no timber grows and yields a medicinal altitude-lung balm.'),['yareta']),
 snowlotus:PK('Oidong snow lotus',K('polar','semiarid','no',['ET','H'],'fellfield'),
  HV('woolly tinder and padding fibre',[],true,'Saussurea: pale woolly hooded alpine flower on frosty jade-karst talus and fellfield (PLAN.md Oasis 4); prized medicinal altitude-sickness tonic.'),['snowlotus']),
 mtnsorrel:PK('Gate-Bell mountain sorrel',K('cold','semiarid','yes',['Dfc','ET'],'shore'),
  HV('red-brown root dye',['tart vitamin-C leaves (salad)'],true,'Oxyria digyna: fleshy kidney-shaped crimson-rimmed leaves in wet snowmelt gravel and cirque ledges (PLAN.md Oasis 1); antiscorbutic trail greens.'),['mtnsorrel']),
 bobbysocksedge:PK('Bobby-sock sedge',K('cold','subhumid','yes',['Dfc','Cfc'],'shore'),
  HV('woven thatch, insulation mats, tough cordage fibre, peat fuel',[],false,'Tall peat-skirted tussock sedge lining warm seep shores and cirque meadows (PLAN.md Oasis 2); provides roof thatch and dry winter bedding.'),['bobbysocksedge']),
 brimstonelily:PK('Brimstone-lily',K('cold','semiarid','both',['Dfc','Csb'],'moraine'),
  HV('sulfur-yellow pigment dye, alchemical reagent',['roasted starchy bulb'],false,'Nodding sulfur-yellow bell-flowers on mineral-rich seep banks and sheltered moraines (PLAN.md Oasis 2); bulbs roast sweet and petals yield bright yellow pigment.'),['brimstonelily']),
 woollywillow:PK('Mirror-Scarp woolly willow',K('cold','semiarid','yes',['Dfc','ET'],'shore'),
  HV('flexible basketry withies, weaving rods, kindling fuel',[],true,'Salix lanata: silver-felted dwarf willow hugging tarn strands and moraine hollows (PLAN.md Oasis 3); salicin bark treats pass fever and aches.'),['woollywillow']),
 sweetroot:PK('Cordillera sweetroot',K('cold','semiarid','no',['Dfc','BSk'],'moraine'),
  HV('soil-binding fodder',['sweet woody taproot'],true,'Hedysarum: fern-leaved alpine legume with rose-purple spikes on moraine turf and larch lees (PLAN.md Oasis 3); sweet root chewed for stamina and throat soothing.'),['sweetroot']),
 coppermoss:PK('Waita copper-moss',K('cold','subhumid','yes',['Dfc','ET'],'floor'),
  HV('copper ore-indicator bio-ore reagent, verdigris mineral pigment',[],false,'Mielichhoferia: electric verdigris-green metallophyte cushions on copper-skarn scree and stream banks (PLAN.md Oasis 5); marks chalcopyrite and malachite veins.'),['coppermoss']),
 ivanchai:PK('Pass fireweed (Ivan-chai)',K('cold','semiarid','both',['Dfc','BSk'],'fan'),
  HV('silky seed-fluff stuffing and cordage fibre',['young spring shoots','fermented leaf tea'],true,'Chamaenerion angustifolium: tall magenta-spiked pioneer colonizing meltwater fans and gravel bars (PLAN.md Oasis 5); brewed as a soothing caravan tea.'),['ivanchai']),
 punagrass:PK('Godsgate ichu bunchgrass',K('cold','semiarid','no',['BSk','Dfc'],'puna'),
  HV('roofing thatch, twisted rope cordage, quick kindling fuel',[],false,'Stipa ichu: golden-straw wiry tussock grass dominating the outwash col and sunny puna slopes; twisted into pack-rope and adobe binder.'),['punagrass']),
 tola:PK('God-Bore tola shrub',K('cold','arid','no',['BSk','ET'],'puna'),
  HV('resinous firewood fuel, aromatic varnish resin, green-gold dye',[],true,'Parastrephia: low wind-clipped evergreen resinous shrub on dry sunny puna and col edges; burns fiercely in high wind and brews an altitude tea.'),['tola']),
 crowberry:PK('Moraine crowberry',K('cold','semiarid','no',['Dfc','ET'],'moraine'),
  HV('purple-black berry dye, kindling fuel',['thirst-quenching black berries'],true,'Empetrum: mat-forming alpine heath carpeting moraine till and krummholz lees; glossy berries quench pass thirst and stain leather deep plum.'),['crowberry'])};
SEOW.plantOfItem=item=>{for(const k in SEOW.PLANTS)if(SEOW.PLANTS[k].items.indexOf(item)>=0)return SEOW.PLANTS[k];return null;};
// the season's flowers: in bloom after the melt (spring, summer), seed capsules in autumn, nothing in winter (the counts: 60)
SEOW.BLOOM={spring:.8,summer:1,autumn:.3,winter:0}[SEASON_K];

// ---------------------------------------------------------------- textures (procedural, greyscale: the fallback when the page carries no
// library pack; the library's cards take their place: BIO.libSwap, materials.json's slots)
const TX={};
/* a rosette of strap leaves from the cell's foot (the puya, the goldroot) */
TX.rosette=BIO.alphaTex(128,(g,S)=>{g.lineCap='round';for(let k=0;k<34;k++){const a=Math.PI*(.06+.88*k/33),L=S*rr(.35,.5);
  g.strokeStyle='rgb('+ri(150,230)+','+ri(150,230)+','+ri(150,230)+')';g.lineWidth=rr(2,4);g.beginPath();g.moveTo(S/2,S*.98);g.lineTo(S/2-Math.cos(a)*L,S*.98-Math.sin(a)*L);g.stroke();}},[150,160,150]);
/* a spike over its rosette (the puya in flower) */
TX.spike=BIO.alphaTex(128,(g,S)=>{g.fillStyle='rgb(200,205,170)';g.fillRect(S*.42,S*.04,S*.16,S*.78);for(let k=0;k<20;k++){const a=Math.PI*(.06+.88*k/19),L=S*rr(.15,.25);
  g.strokeStyle='rgb(180,190,180)';g.lineWidth=3;g.beginPath();g.moveTo(S/2,S*.98);g.lineTo(S/2-Math.cos(a)*L,S*.98-Math.sin(a)*L);g.stroke();}},[170,175,150]);
/* a stalk under a fan (the guyed stalk) */
TX.stalk=BIO.alphaTex(128,(g,S)=>{g.fillStyle='rgb(200,90,60)';g.fillRect(S*.47,S*.25,S*.06,S*.75);g.beginPath();g.moveTo(S/2,S*.3);g.arc(S/2,S*.3,S*.28,Math.PI*1.1,Math.PI*1.9);g.closePath();g.fill();},[200,90,60]);
/* a few flowers on stems (the poppies) */
TX.bloom=BIO.alphaTex(128,(g,S)=>{for(let k=0;k<7;k++){const x=S*rr(.2,.8),y=S*rr(.15,.5);g.strokeStyle='rgb(120,150,110)';g.lineWidth=2;g.beginPath();g.moveTo(x,y);g.lineTo(S/2+rr(-6,6),S);g.stroke();
  g.fillStyle='rgb(235,235,235)';g.beginPath();g.arc(x,y,S*rr(.05,.08),0,TAU);g.fill();}},[200,200,200]);
/* deterministic procedural cards for the expanded cordillera species */
{const RS=KRAND.stream(62109),r=()=>RS.next(),rq=(a,b)=>a+(b-a)*r();
 const G2=v=>{const q=Math.round(Math.max(0,Math.min(255,v)));return 'rgb('+q+','+q+','+q+')';};
 TX.cushion=BIO.alphaTex(128,(g,S)=>{for(let k=0;k<22;k++){const a=r()*TAU,d=S*rq(0,.3);g.fillStyle=G2(150+90*r());g.beginPath();g.arc(S/2+Math.cos(a)*d,S*.66+Math.sin(a)*d*.45,S*rq(.08,.16),0,TAU);g.fill();}},[140,165,120]);
 TX.lotus=BIO.alphaTex(128,(g,S)=>{g.fillStyle=G2(220);g.beginPath();g.ellipse(S/2,S*.42,S*.22,S*.3,0,0,TAU);g.fill();
  for(let k=0;k<12;k++){const a=Math.PI*(.12+.76*k/11),L=S*rq(.25,.38);g.strokeStyle=G2(175+65*r());g.lineWidth=3;g.beginPath();g.moveTo(S/2,S*.95);g.lineTo(S/2-Math.cos(a)*L,S*.95-Math.sin(a)*L);g.stroke();}},[210,210,200]);
 TX.tussock=BIO.alphaTex(128,(g,S)=>{g.lineCap='round';for(let k=0;k<28;k++){const a=Math.PI*(.1+.8*k/27),L=S*rq(.52,.92);g.strokeStyle=G2(145+90*r());g.lineWidth=rq(1.4,2.5);
  g.beginPath();g.moveTo(S/2,S);g.quadraticCurveTo(S/2-Math.cos(a)*L*.5,S-Math.sin(a)*L*.62,S/2-Math.cos(a)*L,S-Math.sin(a)*L*.88);g.stroke();}},[170,165,125]);
 TX.shrub=BIO.alphaTex(128,(g,S)=>{g.lineCap='round';for(let k=0;k<14;k++){const a=Math.PI*(.14+.72*k/13),L=S*rq(.42,.8);const ex=S/2-Math.cos(a)*L,ey=S-Math.sin(a)*L;
  g.strokeStyle=G2(120);g.lineWidth=2.5;g.beginPath();g.moveTo(S/2,S);g.lineTo(ex,ey);g.stroke();
  for(let j=0;j<4;j++){const t=.42+.16*j;g.fillStyle=G2(160+78*r());g.beginPath();g.arc(S/2+(ex-S/2)*t+rq(-5,5),S+(ey-S)*t+rq(-5,5),rq(4,7),0,TAU);g.fill();}}},[145,155,135]);
 TX.spikeherb=BIO.alphaTex(128,(g,S)=>{g.lineCap='round';for(let s=0;s<4;s++){const bx=S*(.3+.13*s),tx=bx+rq(-10,10);g.strokeStyle=G2(130);g.lineWidth=2.2;g.beginPath();g.moveTo(S/2,S);g.lineTo(tx,S*.14);g.stroke();
  for(let k=0;k<8;k++){const t=.2+.07*k;g.fillStyle=G2(190+55*r());g.beginPath();g.arc(tx+(S/2-tx)*t+rq(-5,5),S*(.14+.45*t),rq(3.5,6),0,TAU);g.fill();}}},[185,120,165]);
 TX.sorrel=BIO.alphaTex(128,(g,S)=>{for(let k=0;k<12;k++){const a=Math.PI*(.12+.76*k/11),L=S*rq(.3,.65);const ex=S/2-Math.cos(a)*L,ey=S*.95-Math.sin(a)*L;
  g.strokeStyle=G2(130);g.lineWidth=2;g.beginPath();g.moveTo(S/2,S*.98);g.lineTo(ex,ey);g.stroke();
  g.fillStyle=G2(165+75*r());g.beginPath();g.arc(ex,ey,rq(6,10),0,TAU);g.fill();}},[135,160,115]);}
SEOW.TX=TX;

// ---------------------------------------------------------------- materials (the library's cards swap in: materials.json names each slot)
const leaf=(tex,key,o)=>BIO.leafMat(tex,key,Object.assign({swayW:'(position.y)',swayA:.04,alphaTest:.4},o||{}));
const M=SEOW.MAT={
 puya:leaf(TX.rosette,'puya',{swayA:.01}),puyaspike:leaf(TX.spike,'puyaspike',{swayA:.012}),
 guyedstalk:leaf(TX.stalk,'guyedstalk',{swayA:.05}),
 skypoppy:leaf(TX.bloom,'skypoppy',{swayA:.07}),goldpoppy:leaf(TX.bloom,'goldpoppy',{swayA:.07}),
 goldroot:leaf(TX.rosette,'goldroot',{swayA:.01}),
 yareta:leaf(TX.cushion,'yareta',{swayA:.005}),snowlotus:leaf(TX.lotus,'snowlotus',{swayA:.02}),
 mtnsorrel:leaf(TX.sorrel,'mtnsorrel',{swayA:.04}),bobbysocksedge:leaf(TX.tussock,'bobbysocksedge',{swayA:.06}),
 brimstonelily:leaf(TX.bloom,'brimstonelily',{swayA:.06}),woollywillow:leaf(TX.shrub,'woollywillow',{swayA:.04}),
 sweetroot:leaf(TX.spikeherb,'sweetroot',{swayA:.05}),coppermoss:leaf(TX.cushion,'coppermoss',{swayA:.006}),
 ivanchai:leaf(TX.spikeherb,'ivanchai',{swayA:.07}),punagrass:leaf(TX.tussock,'punagrass',{swayA:.07}),
 tola:leaf(TX.shrub,'tola',{swayA:.03}),crowberry:leaf(TX.cushion,'crowberry',{swayA:.015})};
SEOW.LIB=BIO.libSwap('seouterwall',M);
// a full-colour card carries its own colour: its instances take a near-white, a sixth of the procedural colour kept (nwouterwall's rule)
const LIBWHITE=C(0xf4f2ec);
const FULL=slot=>{if(!SEOW.LIB[slot]||typeof KMAT==='undefined'||!KMAT.packed)return false;const L=KMAT.packed('seouterwall',slot);return !!(L&&L.tint&&L.tint.keep>=.99);};
SEOW.libCol=(slot,c)=>FULL(slot)?LIBWHITE.clone().lerp(c&&c.isColor?c:C(c),.16):(c&&c.isColor?c:C(c));

// ---------------------------------------------------------------- instanced items (the NW outer wall's upright card, read in place)
const tuft=sunk=>NWOW.G.tuft(sunk);
BIO.def('puya',tuft(.04),M.puya,{label:'Puya rosettes (silver-blue, saw-edged)'});
BIO.def('puyaspike',tuft(.02),M.puyaspike,{label:'Puya in flower (a 4-9 m spike over its rosette; dead spikes stand for years)'});
BIO.def('guyedstalk',tuft(.05),M.guyedstalk,{label:'Red guyed stalks (in the wet seep gravel)'});
BIO.def('skypoppy',tuft(.05),M.skypoppy,{label:'Sky poppies ('+(SEASON_K==='autumn'?'their seed capsules, a last few flowers':SEASON_K==='winter'?'none in winter':'in flower after the melt')+')'});
BIO.def('goldpoppy',tuft(.05),M.goldpoppy,{label:'Gold poppies'});
BIO.def('goldroot',tuft(.45),M.goldroot,{label:'Goldroot (roseroot in the scree)'});   /* sunk to the rosette's foot: the card's root stays in the ground */
BIO.def('yareta',tuft(.2),M.yareta,{label:'Cordillera yareta (resinous emerald cushion domes)'});
BIO.def('snowlotus',tuft(.08),M.snowlotus,{label:'Oidong snow lotus (woolly alpine flower)'});
BIO.def('mtnsorrel',tuft(.06),M.mtnsorrel,{label:'Gate-Bell mountain sorrel (in snowmelt gravel)'});
BIO.def('bobbysocksedge',tuft(.04),M.bobbysocksedge,{label:'Bobby-sock sedge (peat-skirted tussocks)'});
BIO.def('brimstonelily',tuft(.05),M.brimstonelily,{label:'Brimstone-lily (sulfur-yellow alpine bells)'});
BIO.def('woollywillow',tuft(.05),M.woollywillow,{label:'Mirror-Scarp woolly willow (silver-felted dwarf shrub)'});
BIO.def('sweetroot',tuft(.05),M.sweetroot,{label:'Cordillera sweetroot (alpine legume)'});
BIO.def('coppermoss',tuft(.22),M.coppermoss,{label:'Waita copper-moss (verdigris metallophyte cushions)'});
BIO.def('ivanchai',tuft(.04),M.ivanchai,{label:'Pass fireweed / Ivan-chai (magenta pioneer spikes)'});
BIO.def('punagrass',tuft(.04),M.punagrass,{label:'Godsgate ichu bunchgrass (golden puna tussocks)'});
BIO.def('tola',tuft(.06),M.tola,{label:'God-Bore tola shrub (resinous puna heath)'});
BIO.def('crowberry',tuft(.16),M.crowberry,{label:'Moraine crowberry (alpine berry mat)'});
})();
