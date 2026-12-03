// ================================================================= HIGH RIFT — species (data + kit items; PLAN.md section 5)
// The rift's own life answers one thing each that the faults give: SILICA (the sinter's dissolved opal: armour), COPPER (the acid ground's metals:
// pigment and poison), STEAM (the warm margins: water from the air). Every hot spring is a native island; the cold ground between is tussock and the
// high country's cushions (OIDONG.buildHigh, read in place); the heat-eaters on the vents' discs are the Hearths' (HEARTH.layout, read in place);
// the Mirror Graben's larch is nhighlands' larch as a kin (stations/mirror). Working names, proposed (PLAN.md section 5).
// Tags follow the project rule (climate / aridity / abyssal / riparian / Koppen) plus `heat` (the ground's temperature band, degC) and `native`.
// Everything here is DATA and kit definitions; placement is 60-biome-hrift-place.js.
BIO.kit('highrift');   // this kit's own registry of items and buckets (core/biome: kits)
var HRIFT={SITES:HRIFT_SITES,SOUND:HRIFT_SOUND};
(function(){const {TAU,clamp,smooth}=BIO.fn;
const T3=BIO.host.THREE,C=h=>new T3.Color(h);HRIFT.C=C;
const WHITE2=(function(){const d=new Uint8Array(16);for(let i=0;i<16;i++)d[i]=255;const t=new T3.DataTexture(d,2,2);t.colorSpace=T3.SRGBColorSpace;t.needsUpdate=true;return t;})();
const K=(c,a,r,kp,o)=>Object.assign({climate:c,aridity:a,abyssal:false,riparian:r,koppen:kp,holy:false,shared:null,alien:true,native:true},o||{});
const HV=(wood,edible,medicinal,notes,fruit)=>({wood:wood||'none',edible:edible||[],medicinal:!!medicinal,notes:notes||'',note:notes||'',fruit:fruit||null});
// ---------------------------------------------------------------- palettes (sRGB hex; the colour maths is the core's)
const PAL=HRIFT.PAL={
 opal:[0xe4e6e2,0xd8dcdc,0xeceae2,0xcfd6d8],opalDead:[0xf2f0ea,0xe8e6de],
 bead:[0xdcd8cc,0xe4dfd2,0xd0c8b8],beadStalk:[0xb87048,0xc88a52,0x9a6a48],
 verd:[0x4f9a8a,0x5fa89a,0x3f8a80,0x6ab0a0],verdFlower:[0xdfeef0,0xcfe4f0],
 heath:[0x5a6e52,0x667a5a,0x4e624a,0x728466],tussock:[0xa89a6a,0xb4a676,0x9a8c60,0xc0b282],
 crystal:[0xf0eef4,0xe6e0f0,0xd8cce8,0xc8b4e0,0xb49ad6],
 sintercup:[0xdedad0,0xe8e4da,0xcfd4cc,0xd4c8b6],sinterrim:[0xebebe4,0xd6e2dc],
 mirrorlich:[0x7a4238,0x8e4e3e,0x5c585a,0x6a4a44],
 cinnmoss:[0xb8422c,0xc85234,0x9a3624,0xd4603a],
 plume:[0xcad8d2,0xdbe6e0,0xb8ccc4,0xe4ece8],plumestalk:[0x7c8a82,0x6a7870],
 spindle:[0x4a443c,0x5a5044,0x3e3a34,0x6a5c4c],
 aufeis:[0x6c807c,0x7a8e88,0x5c706c,0x869890],
 gjarbell:[0xd8d4e0,0xe6e0ee,0xc4bcd4,0xeeeaf4],bellstem:[0x4e4852,0x5c5460],
 sulfcrown:[0xd8bc42,0xe6cc52,0xc4a434,0xead468],
 horstcush:[0x6c745c,0x7a8066,0x5c6450,0x848870],
 vfern:[0x62724c,0x728054,0x546442,0x82885c],
 spear:[0x789484,0x88a494,0x688476,0x94ae9e],
 amcrust:[0x7c6490,0x8e72a4,0x68567c,0x9e82b4]};
// ---------------------------------------------------------------- the species (5 original keys/indices 0..4 preserved + 12 native rift species)
const SPECIES=HRIFT.SPECIES=[
 {key:'opalcane',name:'Opal cane',how:'clumps of hollow jointed canes 1-2.5 m in the warm run-off, their skin a skeleton of opal silica drawn from the water: grey-white, a pearl sheen, translucent at the nodes; the dead stand white for years',
  items:['hrcane','hrnode'],tags:K('cold..temperate','semiarid','yes',['Cfb','Dfb','Dfc'],{heat:[30,70],harvest:HV('canes (pipes, flutes: the Fellgangs\' whistles)',[],false,'A cut cane whistles in the wind: the Fellgangs make pipes of them.')})},
 {key:'beadcap',name:'Bead cap',how:'fungoid knobs 5-30 cm on the sinter, each capped with a bead of geyserite it grows itself: they read as the sinter\'s own beading until you see the stalks',
  items:['hrbead','hrbeadstalk'],tags:K('cold..temperate','semiarid','no',['Cfb','Dfb','Dfc','ET'],{heat:[25,50],harvest:HV('none',[],false,'The beads come off as pale grit; nothing eats them.')})},
 {key:'verdwort',name:'Verdigris wort',how:'low rosettes of thick blue-green leaves crusted with copper salts round the acid springs, a copper accumulator; one blue-white flower spike',
  items:['hrwort','hrspike'],tags:K('cold..temperate','semiarid','both',['Dfb','Dfc'],{heat:[12,40],acid:true,harvest:HV('none',[],true,'Poisonous; burnt, its ash is a copper green pigment and ore indicator.')})},
 {key:'steamheath',name:'Steam heath',how:'a dense low heath on the warm margins and in the cataract\'s spray, its twigs hung with condensed droplets: it combs the steam for its water',
  items:['hrheath'],tags:K('cold..temperate','semiarid','both',['Cfb','Dfb','Dfc'],{heat:[10,25],harvest:HV('fuel (kindling)',[],false,'Resinous twigs burn even damp from the cataract spray; Fellgang camp kindling.')})},
 {key:'tussock',name:'Rift tussock',how:'bunch grass on the cold ground, tawny, the one plant everywhere between the hot springs',
  items:['hrtuss'],tags:K('polar..cold','semiarid','no',['ET','Dfb','Dfc','Cfb'],{heat:[-30,15],harvest:HV('thatch (and bedding)',[],false,'Tawny bunch grass cut for shieling thatch, pack-saddle stuffing and dry bedding.')}),native:false},
 {key:'sintercup',name:'Sinter cup',how:'shallow fluted silica chalices 10-28 cm wide on terraced rimstone lips, catching mineral condensation and accreting pearly opal rims',
  items:['hrsintercup','hrsinterrim'],tags:K('cold..temperate','semiarid','yes',['Cfb','Dfb','Dfc'],{heat:[35,65],harvest:HV('none',[],false,'Dried chalices hold water as travel cups; their mineral crust yields white silica abrasive powder.','reagent')})},
 {key:'mirrorlichen',name:'Mirror-scarp lichen',how:'metallic rust-and-slate foliose rosettes clinging to specular hematite fault-mirrors and dark scree below the scarps',
  items:['hrmirrorlich'],tags:K('cold..temperate','arid..semiarid','no',['Dfb','Dfc','ET'],{heat:[-15,20],harvest:HV('none',[],false,'Scraped from specular hematite faces for deep iron-red and slate textile dyes.')})},
 {key:'cinnabarmoss',name:'Cinnabar velvet',how:'dense vermilion-to-brick cushions on warm acid-sulfate gossan aprons, hyperaccumulating iron and mercury sulfides',
  items:['hrcinnmoss'],tags:K('cold..temperate','semiarid','both',['Dfb','Dfc'],{heat:[18,55],acid:true,harvest:HV('none',[],false,'Crimson mineral moss; dried mats give vermilion pigment and ore-vein prospecting indicators.','reagent')})},
 {key:'geyserplume',name:'Geyser plume',how:'feathery translucent silica-ribbed fans 40-90 cm bowing out of cataract mist and vent spray, channeling condensed steam to a basal cistern',
  items:['hrplume','hrplumestalk'],tags:K('cold..temperate','semiarid..mild','yes',['Cfb','Dfb','Dfc'],{heat:[15,45],harvest:HV('none',['shoot'],true,'Tender inner shoots are chewed for throat-soothing mucilage; dried plumes serve as fine hygrometer markers.')})},
 {key:'couleespindle',name:'Coulee spindle',how:'gnarled frost-cracked dark-barked dwarf spindles 0.5-1.3 m wedged between blocks of the andesite-dacite coulee lobes',
  items:['hrspindle'],tags:K('cold','semiarid','no',['Dfc','Dfb','ET'],{heat:[-25,18],harvest:HV('firewood (dense knotty kindling)',['nut'],false,'Oily dwarf-spindle nuts are roasted by Fellgang herders; its iron-hard wood burns slow and hot.')})},
 {key:'aufeisrush',name:'Aufeis rush',how:'wiry blue-grey jointed rushes 30-75 cm sprouting through meltwater cobble bars along outburst channels after winter ice breaks',
  items:['hraufeis'],tags:K('cold','semiarid','yes',['Dfc','Dfb','ET'],{heat:[-20,16],harvest:HV('thatch (and woven flood-bank matting)',['rhizome'],false,'Tough flood-scoured stems woven into baskets and sandals; starchy rhizomes dug in autumn.')})},
 {key:'gjarbell',name:'Gjar chime-bell',how:'pendant papery silicate bells on arched dark stalks in the warm still air of tension fissures, chiming faintly in fissure updrafts',
  items:['hrbell','hrbellstem'],tags:K('cold','arid..semiarid','no',['Dfc','ET'],{heat:[5,35],harvest:HV('none',[],true,'Dried silicate bells hung as wind-warning markers by Fellgangs; root infusion eases altitude headache.')})},
 {key:'sulfurcrown',name:'Sulfur crown',how:'clustered bright-ochre ribbed ventside funnels 8-22 cm on steaming acid-sulfur aprons, crusted with yellow native sulfur crystals',
  items:['hrsulfcrown'],tags:K('cold..temperate','semiarid','no',['Cfb','Dfb','Dfc','ET'],{heat:[40,80],acid:true,harvest:HV('none',[],false,'Sulfur-encrusted funnels harvested as alchemical flux and gunpowder reagent; caustic when fresh.','reagent')})},
 {key:'horstcushion',name:'Wedge cushion',how:'rock-hard wind-planed grey-olive hemispherical mounds 25-65 cm across on the exposed Dorsal Wedge horst and high plateau',
  items:['hrhorst'],tags:K('polar..cold','arid..semiarid','no',['ET','Dfc'],{heat:[-30,12],harvest:HV('fuel (peaty cushion turf)',[],true,'Resinous cushion hearts burn like peat in high-country camps; sap poultice seals frost-cracked skin.')})},
 {key:'vitreousfern',name:'Vitreous fern',how:'stiff glass-veined bronze-green fronds arching from warm fissure ledges and wet travertine steps',
  items:['hrvfern'],tags:K('cold..temperate','semiarid..mild','both',['Cfb','Dfb','Dfc'],{heat:[15,45],harvest:HV('none',['fiddlehead'],true,'Young fiddleheads boiled twice are edible greens; mature silica-veined fronds scour metal and horn.')})},
 {key:'alkalispear',name:'Alkali spear',how:'fleshy pale-glaucous bayonet blades 25-60 cm ringing cooled travertine shelves and mineral lake shores',
  items:['hrspear'],tags:K('cold..temperate','semiarid','both',['Cfb','Dfb','Dfc'],{heat:[8,32],harvest:HV('fibre (stiff leaf cordage)',['heart'],false,'Roasted leaf hearts are salty travel fare; retted blades yield rot-proof cordage for lake nets.')})},
 {key:'amethystcrust',name:'Amethyst crust',how:'violet-rimmed epithermal lichen-fungoid mats creeping across quartz-vein tuff and singing-fissure rims',
  items:['hramcrust'],tags:K('polar..cold','arid..semiarid','no',['ET','Dfc'],{heat:[0,35],harvest:HV('none',[],false,'Violet-edged crust scraped for royal-purple dye and used by prospectors as an epithermal silver-vein indicator.','reagent')})}];
SPECIES.forEach((S,i)=>{S.i=i;});
HRIFT.HARVEST={};SPECIES.forEach(S=>{HRIFT.HARVEST[S.key]=S.tags.harvest;});
const byKey={};SPECIES.forEach(S=>byKey[S.key]=S);HRIFT.byKey=byKey;
HRIFT.plantOfItem=it=>{for(const S of SPECIES)if(S.items.indexOf(it)>=0)return S;return it==='hrblade'?{name:'Bladed quartz (the singing crystals)',tags:null}:null;};
// ---------------------------------------------------------------- textures and materials (a card's procedural map is the fallback when the pack is absent:
// the library card swaps in by its slot, BIO.libSwap, materials.json: tussock -> card.ichu, heath -> card.steamcomb)
const TX={};
TX.tussock=BIO.alphaTex(256,(g,S)=>{for(let k=0;k<70;k++){const x0=S*(.35+.3*((k*37)%100)/100),a=-.9+1.8*((k*53)%100)/100;g.strokeStyle='rgba(200,190,150,1)';g.lineWidth=2;
 g.beginPath();g.moveTo(x0,S);g.quadraticCurveTo(x0+a*S*.15,S*.5,x0+a*S*.35,S*(.05+.25*((k*17)%100)/100));g.stroke();}},[200,190,150]);
TX.heath=BIO.alphaTex(256,(g,S)=>{for(let k=0;k<260;k++){const x=S*((k*61)%100)/100,y=S*((k*29+7)%100)/100,r=2+(k%4);g.fillStyle='rgba(120,140,110,1)';g.beginPath();g.arc(x,y,r,0,TAU);g.fill();}},[120,140,110]);
TX.plume=BIO.alphaTex(256,(g,S)=>{g.strokeStyle='rgba(220,235,230,1)';g.lineWidth=3;g.beginPath();g.moveTo(S*.5,S);g.lineTo(S*.5,S*.08);g.stroke();
 for(let k=0;k<28;k++){const t=k/28,y=S*(.92-t*.8),w=S*(.42*Math.sin(t*Math.PI));g.lineWidth=2;g.beginPath();g.moveTo(S*.5,y);g.lineTo(S*.5-w,y-S*.06);g.moveTo(S*.5,y);g.lineTo(S*.5+w,y-S*.06);g.stroke();}},[210,225,220]);
TX.vfern=BIO.alphaTex(256,(g,S)=>{g.strokeStyle='rgba(130,148,96,1)';g.lineWidth=3;g.beginPath();g.moveTo(S*.5,S);g.quadraticCurveTo(S*.52,S*.5,S*.5,S*.06);g.stroke();
 for(let k=0;k<20;k++){const t=k/20,y=S*(.9-t*.78),w=S*(.38*Math.pow(1-t*.75,.8));g.lineWidth=4;g.beginPath();g.moveTo(S*.5,y);g.lineTo(S*.5-w,y-S*.04);g.moveTo(S*.5,y);g.lineTo(S*.5+w,y-S*.04);g.stroke();}},[130,148,96]);
TX.spear=BIO.alphaTex(256,(g,S)=>{for(let k=0;k<11;k++){const a=-.55+k*.11,x0=S*(.46+.08*((k*19)%7)/7),L=S*(.68+.26*((k*23)%5)/5);g.fillStyle='rgba(145,175,160,1)';
 g.beginPath();g.moveTo(x0-7,S);g.lineTo(x0+Math.sin(a)*L,S-Math.cos(a)*L);g.lineTo(x0+7,S);g.closePath();g.fill();}},[145,175,160]);
TX.rush=BIO.alphaTex(256,(g,S)=>{for(let k=0;k<36;k++){const x0=S*(.3+.4*((k*41)%100)/100),a=-.45+.9*((k*31)%100)/100;g.strokeStyle='rgba(128,150,144,1)';g.lineWidth=2.5;
 g.beginPath();g.moveTo(x0,S);g.quadraticCurveTo(x0+a*S*.12,S*.48,x0+a*S*.28,S*(.06+.22*((k*13)%100)/100));g.stroke();}},[128,150,144]);
const solid=()=>{const m=BIO.solidMat?BIO.solidMat(WHITE2):new T3.MeshStandardMaterial({color:0xffffff,map:WHITE2,roughness:.78,metalness:0});m.vertexColors=true;return m;};
const M=HRIFT.M={
 tussock:BIO.leafMat(TX.tussock,'hr-tussock',{aN:true,swayW:'1.0',swayA:.10}),
 heath:BIO.leafMat(TX.heath,'hr-heath',{aN:true,swayW:'.4',swayA:.03}),
 plume:BIO.leafMat(TX.plume,'hr-plume',{aN:true,swayW:'.7',swayA:.07}),
 vfern:BIO.leafMat(TX.vfern,'hr-vfern',{aN:true,swayW:'.5',swayA:.05}),
 spear:BIO.leafMat(TX.spear,'hr-spear',{aN:true,swayW:'.25',swayA:.02}),
 rush:BIO.leafMat(TX.rush,'hr-rush',{aN:true,swayW:'.9',swayA:.09}),
 opal:new T3.MeshStandardMaterial({color:0xffffff,map:WHITE2,roughness:.28,metalness:0,vertexColors:true}),
 crystal:new T3.MeshStandardMaterial({color:0xffffff,map:WHITE2,roughness:.12,metalness:0,transparent:true,opacity:.86,vertexColors:true}),
 sulf:new T3.MeshStandardMaterial({color:0xffffff,map:WHITE2,roughness:.45,metalness:.05,vertexColors:true}),
 solid:solid()};
HRIFT.SWAP=BIO.libSwap('highrift',M);
// ---------------------------------------------------------------- the items
BIO.def('hrcane',BIO.fung.stalk({r0:.022,r1:.012,ribs:0,seg:6,rings:6}),M.opal,{label:'Opal cane'});
BIO.def('hrnode',BIO.fung.bladder({swell:.6,neck:.6,pleats:0,seg:6,rings:2,h:.5}),M.opal,{label:'Opal cane (nodes)'});
BIO.def('hrbead',BIO.fung.cap({form:'dome',h:.7,seg:9,rings:3,lump:.3,under:'none',seed:10101}),M.solid,{label:'Bead cap'});
BIO.def('hrbeadstalk',BIO.fung.stalk({r0:.18,r1:.12,ribs:0,seg:6,rings:2}),M.solid,{label:'Bead cap (stalk)'});
BIO.def('hrwort',BIO.fung.cap({form:'funnel',h:.22,seg:10,rings:2,wav:5,wavA:.18,under:'none',seed:10102}),M.solid,{label:'Verdigris wort'});
BIO.def('hrspike',BIO.fung.stalk({r0:.03,r1:.008,seg:5,rings:4}),M.solid,{label:'Verdigris wort (spike)'});
BIO.def('hrheath',BIO.geo.clump(),M.heath,{label:'Steam heath'});
BIO.def('hrtuss',BIO.geo.clump(),M.tussock,{label:'Rift tussock'});
// 12 new native High Rift species geometries
BIO.def('hrsintercup',BIO.fung.cap({form:'funnel',h:.45,seg:12,rings:4,ribs:12,ribA:.1,under:'pores',seed:10111}),M.opal,{label:'Sinter cup'});
BIO.def('hrsinterrim',BIO.fung.cap({form:'disc',h:.12,seg:12,rings:2,wav:6,wavA:.08,under:'none',seed:10112}),M.opal,{label:'Sinter cup (opal rim)'});
BIO.def('hrmirrorlich',BIO.fung.cap({form:'disc',h:.06,seg:10,rings:2,wav:5,wavA:.22,lump:.15,under:'none',seed:10113}),M.solid,{label:'Mirror-scarp lichen'});
BIO.def('hrcinnmoss',BIO.fung.cap({form:'dome',h:.42,seg:10,rings:3,lump:.35,under:'none',seed:10114}),M.solid,{label:'Cinnabar velvet'});
BIO.def('hrplume',BIO.geo.clump(),M.plume,{label:'Geyser plume'});
BIO.def('hrplumestalk',BIO.fung.stalk({r0:.04,r1:.018,bend:.16,ribs:4,seg:6,rings:4}),M.opal,{label:'Geyser plume (rib)'});
BIO.def('hrspindle',BIO.fung.stalk({r0:.11,r1:.025,bend:.22,ribs:6,ribA:.18,seg:7,rings:5}),M.solid,{label:'Coulee spindle'});
BIO.def('hraufeis',BIO.geo.clump(),M.rush,{label:'Aufeis rush'});
BIO.def('hrbell',BIO.fung.pod({tip:.45,h:1.2,seg:8,rings:4,hang:true}),M.opal,{label:'Gjar chime-bell'});
BIO.def('hrbellstem',BIO.fung.stalk({r0:.025,r1:.01,bend:.35,seg:5,rings:5}),M.solid,{label:'Gjar chime-bell (stalk)'});
BIO.def('hrsulfcrown',BIO.fung.cap({form:'funnel',h:.65,seg:9,rings:4,ribs:9,wav:5,wavA:.14,under:'pores',seed:10118}),M.sulf,{label:'Sulfur crown'});
BIO.def('hrhorst',BIO.fung.cap({form:'dome',h:.52,seg:12,rings:4,lump:.28,under:'none',seed:10119}),M.solid,{label:'Wedge cushion'});
BIO.def('hrvfern',BIO.geo.clump(),M.vfern,{label:'Vitreous fern'});
BIO.def('hrspear',BIO.geo.clump(),M.spear,{label:'Alkali spear'});
BIO.def('hramcrust',BIO.fung.cap({form:'disc',h:.07,seg:10,rings:2,wav:7,wavA:.2,lump:.18,under:'none',seed:10122}),M.solid,{label:'Amethyst crust'});
// the singing crystals: a blade of bladed quartz (lattice-bladed silica), a thin six-sided plate, origin at its root on the wall, out along +z, up +y
{const g=new T3.CylinderGeometry(.5,.5,1,6,1);g.scale(1,1,.06);g.rotateX(Math.PI/2);g.translate(0,0,.5);g.scale(1,1,1);
 const c=[];const p=g.attributes.position;for(let i=0;i<p.count;i++){const t=clamp(p.getZ(i),0,1);c.push(.8+.2*t,.8+.2*t,.85+.15*t);}g.setAttribute('color',new T3.Float32BufferAttribute(c,3));
 BIO.def('hrblade',g,M.crystal,{label:'Bladed quartz (the singing crystals)'});}
})();
