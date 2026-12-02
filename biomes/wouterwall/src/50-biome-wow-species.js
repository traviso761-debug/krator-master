// ================================================================= WOW — the bench's own species (data + kit items)
// PLAN.md section 4: two native species. The rest of the bench's flora is the NW outer wall's, read in place (48a-48d).
//   PUYA SPIKE (refs/02)   a giant rosette of grey spears on the dry bench at 4-5 km, under a flower spike 8-12 m tall that blooms once
//                          in a century: the dry high Andes' habit (Puya raimondii), spiral like the southern highlands' rosettes. The
//                          library's card.puya (a nine-cell sheet: a rosette cell of the top row; the flower spike cut from the bottom
//                          rows), placed by 60
//   DUST TOWER (refs/01)   the loess tablelands' colonies that trap the wind-blown dust and cement it into towers 5-30 m tall: rock-like
//                          bodies, so they are core/terrain KSTACKS mounds (46: WOW.dustTowers), drawn by the host on organic.dusttower
// Everything here is DATA and kit definitions; no placement. Tags follow the project rule (climate / aridity / abyssal / riparian /
// koppen) plus `zone` (46).
BIO.kit('wouterwall');   // this kit's own registry of items and buckets (core/biome: kits)
(function(){const {TAU}=BIO.fn;const T3=BIO.host.THREE;
const HV=(wood,edible,med,note)=>({wood,edible,medicinal:med,note});
const KT=(climate,aridity,koppen,zone,harvest)=>({climate,aridity,abyssal:false,riparian:'no',koppen,zone,harvest});
WOW.SPECIES=[
 {key:'puya',name:'Puya spike',native:true,ref:'refs/02',items:['puya','puyaspike'],tags:KT('cold','semiarid',['Dsc','Dfc','ET'],['steppe','tundra','scarp','hummock'],HV('none',[],false,'The century spike\'s dry stalk is a roof beam; its spears a thatch the Hayrant cut only from the dead.'))},
 {key:'dusttower',name:'Dust tower',native:true,ref:'refs/01',body:'KSTACKS mound',tags:KT('cold','semiarid',['Dsb','Dsc'],['yuan','steppe'],HV('none',[],false,'Colonies that cement the wind\'s dust into towers: the plateau\'s own builders. Not cut: a broken tower is a bad omen.'))},
 {key:'loesssage',name:'Yuan silver-sage',native:true,items:['wowsage'],tags:KT('cold','semiarid',['Dsb','Dsc','ET'],['yuan','steppe','scarp'],HV('kindling',[],true,'Aromatic grey-white steppe shrub anchoring loess tableland rims; leaves steeped for colds.'))},
 {key:'dustfescue',name:'Loess needle-fescue',native:true,items:['wowfescue'],tags:KT('cold','semiarid',['Dsb','Dsc','ET'],['yuan','steppe','tundra'],HV('thatch; fodder',[],false,'Dense golden-grey steppe bunchgrass stabilising wind-cut silt.'))},
 {key:'scarpcushion',name:'Bench-lip cushion',native:true,items:['wowcushion'],tags:KT('cold..polar','semiarid',['Dsc','Dfc','ET'],['scarp','tundra','hummock'],HV('none',[],false,'Rock-hard olive-ochre alpine cushion on 4.5 km windswept scarps.'))},
 {key:'towerlichen',name:'Dust-tower crust-lichen',native:true,items:['wowlichen'],tags:KT('cold','semiarid',['Dsb','Dsc'],['yuan','steppe'],HV('dye (ochre)',[],false,'Bright sulphur-and-ochre crustose lichen plating the cemented walls of Dust Towers.'))},
 {key:'slumpwillow',name:'Slump-hollow dwarf willow',native:true,items:['wowwillow'],tags:KT('cold..polar','subhumid',['Dsc','Dfc','ET'],['steppe','tundra','hummock'],HV('kindling; wicker',[],true,'Gnarled ankle-high willow catching snowmelt in loess slump bowls.'))},
 {key:'hayrantthyme',name:'Hayrant ridge-thyme',native:true,items:['wowthyme'],tags:KT('cold','semiarid',['Dsb','Dsc'],['yuan','steppe','scarp'],HV('seasoning',['leaves'],true,'Purple-flowered culinary thyme carpeting sunny dry bench slopes.'))},
 {key:'siltpoppy',name:'Yellow loess-poppy',native:true,items:['wowpoppy'],tags:KT('cold..polar','semiarid',['Dsc','Dfc','ET'],['steppe','scarp','hummock'],HV('none',[],true,'Papery saffron-yellow pioneer poppy blooming on fresh slump scars.'))},
 {key:'sturzstromfern',name:'Runout rock-fern',native:true,items:['wowfern'],tags:KT('cold..polar','semiarid',['Dsc','Dfc','ET'],['scarp','hummock','tundra'],HV('none',[],false,'Tough leathery cliff-fern tucked beneath tilted sturzstrom boulders.'))},
 {key:'benchgentian',name:'Frost-bench gentian',native:true,items:['wowgentian'],tags:KT('cold..polar','semiarid',['Dsc','Dfc','ET'],['steppe','tundra'],HV('none',[],true,'Deep azure trumpets opening in high steppe meadows; bitter tonic root.'))},
 {key:'tablewormwood',name:'Silver yuan-wormwood',native:true,items:['wowwormwood'],tags:KT('cold','semiarid',['Dsb','Dsc'],['yuan','steppe'],HV('smudge; kindling',[],true,'Bitter silvery steppe sub-shrub burned by Hayrant herders as insect smudge.'))},
 {key:'loessvetch',name:'Silt-binding milkvetch',native:true,items:['wowvetch'],tags:KT('cold','semiarid',['Dsb','Dsc','Dfc'],['yuan','steppe','scarp'],HV('fodder',[],false,'Sprawling purple-flowered nitrogen-fixer gripping gullied loess cliffs.'))},
 {key:'rimjuniper',name:'Prostrate edge-juniper',native:true,items:['wowjuniper'],tags:KT('cold..polar','semiarid',['Dsc','Dfc','ET'],['scarp','tundra','hummock'],HV('incense; kindling',['berries'],true,'Dark resinous mat-juniper hugging the 5 km outer wall edge.'))},
 {key:'dustonion',name:'Wild bench-chive',native:true,items:['wowchive'],tags:KT('cold','semiarid',['Dsb','Dsc','Dfc'],['yuan','steppe','hummock'],HV('none',['bulbs','chives'],false,'Slender hollow-leaved wild allium prized by Hayrant herders.'))},
 {key:'hummockmoss',name:'Runout gravel-moss',native:true,items:['wowmoss'],tags:KT('cold..polar','semiarid',['Dsc','Dfc','ET'],['tundra','hummock'],HV('chinking',[],false,'Bronze-green frost-hardy moss crusting shaded north-side hummocks.'))},
 {key:'coldastragalus',name:'Spiny cushion-tragacanth',native:true,items:['wowtrag'],tags:KT('cold','semiarid',['Dsb','Dsc','ET'],['yuan','steppe','scarp'],HV('gum (tragacanth); fuel',[],true,'Dome-shaped spiny gum-yielding shrub of the dry steppe.'))},
 {key:'loesspuffball',name:'Steppe dust-puffball',native:true,items:['wowpuff'],tags:KT('cold','semiarid',['Dsb','Dsc'],['yuan','steppe'],HV('styptic spores',['young fruiting body'],true,'Tan papery steppe fungoid fruiting after autumn rains on the yuan.'))}];
WOW.byKeyS={};WOW.SPECIES.forEach(S=>WOW.byKeyS[S.key]=S);
WOW.PLANTS={puya:{name:'Puya spike',items:['puya','puyaspike'],tags:WOW.SPECIES[0].tags}};
WOW.SPECIES.slice(2).forEach(S=>{WOW.PLANTS[S.key]={name:S.name,items:S.items,tags:S.tags};});
WOW.plantOfItem=item=>{for(const k in WOW.PLANTS)if(WOW.PLANTS[k].items.indexOf(item)>=0)return WOW.PLANTS[k];return null;};

// ---------------------------------------------------------------- textures (procedural, the fallback without the pack)
// the rosette: grey-green spears radiating from a dark heart, the dead skirt brown below; the spike: a column of pale green bracts
const TX={
 puya:BIO.canvasTex(128,128,(g,w,h)=>{g.clearRect(0,0,w,h);g.lineCap='round';
  for(let k=0;k<70;k++){const a=Math.PI*(1.05+.9*k/69),r=w*(.32+.16*((k*37)%11)/11),dead=k%3===0;g.strokeStyle=dead?'rgba(150,120,90,1)':'rgba(170,184,168,1)';
   g.lineWidth=dead?2:3;g.beginPath();g.moveTo(w/2,h*.92);g.lineTo(w/2+Math.cos(a)*r,h*.92+Math.sin(a)*r*(dead?-.45:1));g.stroke();}}),
 spike:BIO.canvasTex(32,128,(g,w,h)=>{g.clearRect(0,0,w,h);for(let y=4;y<h;y+=4){const s=1-y/h*.4;g.fillStyle=y%8?'rgba(200,210,150,1)':'rgba(170,186,120,1)';
  g.beginPath();g.ellipse(w/2,y,w*.42*s+1,3,0,0,TAU);g.fill();}})};
const WHITE2=BIO.canvasTex(2,2,g=>{g.fillStyle='#fff';g.fillRect(0,0,2,2);});
WOW.TX=TX;

// ---------------------------------------------------------------- geometries and materials
/* a tuft: three crossed upright quads, base at y=0, top at y=1 (v 1 at the foot), as the NW outer wall's */
const tuft=function(){const pos=[],uv=[],nor=[];for(let k=0;k<3;k++){const a=k/3*Math.PI+.2,ca=Math.cos(a),sa=Math.sin(a);
  const P=[[-.5,0],[.5,0],[.5,1],[-.5,1]].map(q=>[ca*q[0],q[1],sa*q[0],q[0]+.5,1-q[1]]);
  [0,1,2,0,2,3].forEach(i=>{pos.push(P[i][0],P[i][1],P[i][2]);uv.push(P[i][3],P[i][4]);nor.push(-sa,.3,ca);});}return BIO.geo._make(pos,nor,uv);};
const mound=f=>{const g=new T3.IcosahedronGeometry(.5,1);g.scale(1,f,1);g.translate(0,f*.35,0);return g;};
const spikeG=()=>{const g=new T3.ConeGeometry(.18,1,7,2);g.translate(0,.5,0);return g;};
const culmG=()=>{const g=new T3.CylinderGeometry(.045,.065,1,6,2);g.translate(0,.5,0);return g;};
const M=WOW.MAT={puya:BIO.leafMat(TX.puya,'puya',{swayW:'(position.y)',swayA:.012,alphaTest:.4}),
 puyaspike:BIO.leafMat(TX.spike,'puyaspike',{swayW:'(position.y)',swayA:.02,alphaTest:.4}),
 solid:BIO.solidMat(WHITE2,0xffffff)};
// THE LIBRARY (core/materials/PLAN.md): materials.json's puya and puyaspike take card.puya's cells
WOW.LIB=BIO.libSwap('wouterwall',M);
BIO.def('puya',tuft(),M.puya,{label:'Puya spike (a giant rosette of grey spears; the dead ones a brown skirt)'});
BIO.def('puyaspike',tuft(),M.puyaspike,{label:'A puya\'s century spike (8-12 m of pale green bracts: it blooms once and dies)'});
BIO.def('wowsage',mound(.55),M.solid,{label:'Yuan silver-sage'});
BIO.def('wowfescue',culmG(),M.solid,{label:'Loess needle-fescue'});
BIO.def('wowcushion',mound(.38),M.solid,{label:'Bench-lip cushion'});
BIO.def('wowlichen',mound(.12),M.solid,{label:'Dust-tower crust-lichen'});
BIO.def('wowwillow',mound(.48),M.solid,{label:'Slump-hollow dwarf willow'});
BIO.def('wowthyme',mound(.22),M.solid,{label:'Hayrant ridge-thyme'});
BIO.def('wowpoppy',spikeG(),M.solid,{label:'Yellow loess-poppy'});
BIO.def('wowfern',mound(.42),M.solid,{label:'Runout rock-fern'});
BIO.def('wowgentian',spikeG(),M.solid,{label:'Frost-bench gentian'});
BIO.def('wowwormwood',mound(.52),M.solid,{label:'Silver yuan-wormwood'});
BIO.def('wowvetch',mound(.3),M.solid,{label:'Silt-binding milkvetch'});
BIO.def('wowjuniper',mound(.36),M.solid,{label:'Prostrate edge-juniper'});
BIO.def('wowchive',culmG(),M.solid,{label:'Wild bench-chive'});
BIO.def('wowmoss',mound(.2),M.solid,{label:'Runout gravel-moss'});
BIO.def('wowtrag',mound(.44),M.solid,{label:'Spiny cushion-tragacanth'});
BIO.def('wowpuff',mound(.75),M.solid,{label:'Steppe dust-puffball'});

// ---------------------------------------------------------------- the terraces' crops (kits/crops: the wouterwall records, 2026-11-10)
// The Hayrant's terraced fields (station 1), each field one crop (60: WOW.buildCrops; the host gives the fields). A crop's item is
// 'crop.<id>' on the library's crop cards (materials.json: a cell each); the season sets each one's look (WOW.CROP_LOOK): the millet green
// in summer and gold in autumn, the buckwheat's stems red as it ripens, the garlic sown in autumn and lifted in summer
WOW.CROP_IDS=['dustmillet','redstem','dust-lentil','bench-garlic','wallhemp'];
{const SK=typeof SEASON==='string'?SEASON:'autumn';
 // per crop and season: {h: the plant's height (m; 0 not in the field), w: its width, c: the colour (a greyscale card's tint; a coloured
 // card's near-white)}. Winter: stubble and bare silt (the ground's own terrace tint)
 const L={dustmillet:{summer:{h:1.0,w:.9,c:0x9ab070},autumn:{h:1.15,w:.95,c:0xe0c070},spring:{h:.25,w:.3,c:0x8aa860}},
  redstem:{summer:{h:.8,w:.8,c:0xf4f0ec},autumn:{h:.9,w:.85,c:0xffe8e0},spring:{h:.2,w:.3,c:0xe8f0e0}},
  'dust-lentil':{summer:{h:.45,w:.6,c:0xf2f4ee},autumn:{h:.35,w:.55,c:0xe8dcc0},spring:{h:.15,w:.3,c:0xf2f4ee}},
  'bench-garlic':{summer:{h:.45,w:.45,c:0xe8f0e8},autumn:{h:.15,w:.2,c:0xf0f4ee},spring:{h:.35,w:.4,c:0xeef4ee},winter:{h:.08,w:.12,c:0xd8e0d8}},
  wallhemp:{summer:{h:2.2,w:1,c:0xf2f4ee},autumn:{h:2.4,w:1,c:0xeee6cc},spring:{h:.4,w:.4,c:0xf0f4ee}}};
 WOW.CROP_LOOK={};WOW.CROP_IDS.forEach(id=>{WOW.CROP_LOOK[id]=L[id][SK]||null;});}
const TXC=BIO.canvasTex(64,128,(g,w,h)=>{g.clearRect(0,0,w,h);g.strokeStyle='rgba(180,180,170,1)';g.lineWidth=2;
 for(let k=0;k<9;k++){const x=w*(.2+.6*k/8);g.beginPath();g.moveTo(w/2,h);g.quadraticCurveTo(x,h*.5,x+(k-4)*2,h*.08);g.stroke();}});
WOW.CROP_IDS.forEach(id=>{M['crop.'+id]=BIO.leafMat(TXC,'crop.'+id,{swayW:'(position.y)',swayA:id==='wallhemp'?.05:.08,alphaTest:.4});});
Object.assign(WOW.LIB,BIO.libSwap('wouterwall',Object.fromEntries(WOW.CROP_IDS.map(id=>['crop.'+id,M['crop.'+id]]))));
WOW.CROP_IDS.forEach(id=>{const C=typeof CROPS!=='undefined'&&CROPS.BY_ID[id];
 BIO.def('crop.'+id,tuft(),M['crop.'+id],{label:(C?C.name:id)+' (the Hayrant\'s terraced fields)',cap:120000,capWhy:'a terraced field\'s plants, a card every ~2.4 m on the treads of station 1\'s five field systems'});
 WOW.PLANTS['crop.'+id]={name:C?C.name:id,items:['crop.'+id],tags:{crop:id,harvest:{wood:'none',edible:C&&C.bucket!=='cordage'?[C.name]:[],medicinal:!!(C&&C.also.indexOf('medicine')>=0),note:C?C.note:''}}};});
})();
