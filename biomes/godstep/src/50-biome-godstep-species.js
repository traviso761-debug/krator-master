// ================================================================= GODSTEP — the kit: its ground classes, its items, its materials
// Godstep valley (PLAN.md): the god's stair of ponded titanium-basalt flows. Every flow is old (the owner, 2026-11-03), so the
// ground is a weathered skin, not fresh glass. The kit's species at station 1 are THE LAVA PIONEERS (PLAN.md section 3): crusts,
// cushions and the glass-loving lichens of a cold steppe on weathered rock, and the MOSS SKINS on the old cones in step 2's black
// sand; its loose stuff the talus under every riser (whole fallen columns among the blocks), the plains' stones and the
// procession's cairns. The ground's own colours are GSTEP.GROUND, which the host's painter reads (84-host-ground.js) through
// GSTEP.groundAt. Engine-independent: everything through BIO (BIOME-API.md); placement in 60, the order in 70.
const GSTEP={};
BIO.kit('godstep');
GSTEP.TAGS={climate:'cold',aridity:'arid',abyssal:false,riparian:'no',koppen:['BSk','BWk','Dfc']};
// ---------------------------------------------------------------- the ground classes (sRGB; PLAN.md sections 2 and 4)
GSTEP.GROUND={
 basalt:{col:0x2c2824,name:'Old titanium-basalt flow: its weathered skin, dark brown-black'},
 skin:{col:0x1e1c1c,name:'A younger lobe\'s skin (still black where the ilmenite holds)'},
 palag:{col:0x9a6430,name:'Palagonite rinds (the flow\'s glass gone orange)'},
 soil:{col:0x6a5a48,name:'Wind-blown soil in the joints and hollows'},
 lichen:{col:0x4a4a36,name:'Lichen crusts (black, grey-green and orange) on the old rock'},
 sand:{col:0x161516,name:'Black sand (step 2\'s floor, in dunes)'},
 moss:{col:0x56683a,name:'Moss skins (bright, on the old cones\' north faces)'},
 snow:{col:0xeef1f4,name:'Late winter\'s snow'},
 playa:{col:0xb8aa94,name:'The playa\'s pale silt (a pan behind a lobe)'},
 path:{col:0x5e5244,name:'The procession\'s way (worn, cairned)'},
 cone:{col:0x4a2a22,name:'Old scoria (a cone\'s red-brown cinders)'}};
GSTEP.CLASSES=['skin','palag','soil','lichen','sand','moss','snow','playa','path','cone'];
// the ground's weights at a point, from the host's fields (BIO.host.fields), 0..1 each; the old basalt is what shows where none does
GSTEP.groundAt=function(x,z,o){const F=BIO.host.fields;o=o||{};for(const q of GSTEP.CLASSES)o[q]=F[q]?F[q](x,z):0;
 o.sand*=1-o.cone*.8;o.cone*=1-o.moss*.6;return o;};
// ---------------------------------------------------------------- the items
// tints (sRGB): the basalt's blacks, an orange-rinded block now and then, the pioneers' greens and the crusts' colours
GSTEP.PAL={basalt:[0x4a4541,0x423e3d,0x504a45,0x544d47],rind:[0x6e4a30,0x7a5434],column:[0x46424a,0x4c4849,0x403c40],
 cushion:[0x5d6b38,0x6a7440,0x4f5e33,0x7a7a48],crust:[0x2a2a24,0x3c4030,0x8a5a24,0xa0702c,0x585a48],
 moss:[0x6e8a34,0x7f9a3c,0x5f7a2e,0x8aa040],cairn:[0x4c4844,0x5a534c,0x524c47],
 endolith:[0xd86e22,0xe47e2a,0xc25c1c],sage:[0x7e8a78,0x8c9684,0x707c6c],fescue:[0x8c865e,0x9c9468,0x7a7652],
 pink:[0x7a8272,0xa87484,0x8a7e78],saltbush:[0x8c9a86,0x9aa694,0x7c8a78],glasswort:[0x944a3c,0xa85644,0x7e6c44],
 rillefern:[0x445e34,0x4e6a3c,0x3a522c],ilmenitecup:[0x989c94,0xa8aca4,0x868c84],sandsedge:[0x4e5c42,0x5a684c,0x44503a],
 hearthbristle:[0x829438,0x92a240,0x728430],thyme:[0x6a7254,0x7c6882,0x5e684c],broom:[0x6c7a44,0x7c844c,0x8a7644],
 stonecrop:[0x7c7e48,0x8e6c42,0x6c7444],heather:[0x4a5a3a,0x585046,0x424e36]};
(function(){const T3=BIO.host.THREE,K=KRAND,S=0x6057;
 const WHITE2=new T3.DataTexture(new Uint8Array([255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255]),2,2);
 WHITE2.colorSpace=T3.SRGBColorSpace;WHITE2.needsUpdate=true;
 // a block: an icosahedron with its vertices pushed in and out by a hash of the vertex (a weathered angular fragment of a flow)
 const block=(det,seed,flat)=>{const g=new T3.IcosahedronGeometry(1,det),p=g.attributes.position,key=new Map();
  for(let i=0;i<p.count;i++){const x=p.getX(i),y=p.getY(i),z=p.getZ(i),k=Math.round(x*1e3)+','+Math.round(y*1e3)+','+Math.round(z*1e3);
   let f=key.get(k);if(f==null){f=.78+.4*K.unit(K.hash(seed,key.size,0xB10C));key.set(k,f);}
   p.setXYZ(i,x*f,y*f*(flat==null?.78:flat),z*f);}
  g.computeVertexNormals();return g;};
 // a fallen column: a hexagonal prism (the colonnade's joints), its ends a little out of square, lying along x, 1 long, ~.32 across
 const column=()=>{const g=new T3.CylinderGeometry(.16,.17,1,6,1,false);g.rotateZ(Math.PI/2);const p=g.attributes.position;
  for(let i=0;i<p.count;i++){const x=p.getX(i);if(Math.abs(x)>.49)p.setX(i,x+(K.unit(K.hash(S,Math.round(p.getY(i)*1e3),Math.round(p.getZ(i)*1e3)))-.5)*.05);}
  g.computeVertexNormals();return g;};
 // a cairn: five stones stacked, the broadest at the foot (the procession's marks down the stair)
 const cairn=()=>{const parts=[];let y=0;for(let k=0;k<5;k++){const r=.55-.08*k,g=block(0,S+40+k,.7);g.scale(r,r*.55,r*(.9+.15*K.unit(K.hash(S,k,0xCA))));
   g.rotateY(K.unit(K.hash(S,k,0xCB))*6.28);g.translate((K.unit(K.hash(S,k,0xCC))-.5)*.06,y+r*.42,(K.unit(K.hash(S,k,0xCD))-.5)*.06);y+=r*.62;parts.push(g.toNonIndexed());}
  const pos=[],nor=[],uv=[];for(const g of parts){const P=g.attributes.position.array,N=g.attributes.normal.array,U=g.attributes.uv?g.attributes.uv.array:null;
   for(let i=0;i<P.length/3;i++){pos.push(P[i*3],P[i*3+1],P[i*3+2]);nor.push(N[i*3],N[i*3+1],N[i*3+2]);uv.push(U?U[i*2]:0,U?U[i*2+1]:0);}}
  return BIO.geo._make(pos,nor,uv);};
 // merge helper for procedural shrub / tussock / cup-lichen 3D flora geometry
 const merge=(parts)=>{const pos=[],nor=[],uv=[],col=[];
  for(const [g,m] of parts){const n=g.index?g.toNonIndexed():g;n.applyMatrix4(m);
   const P=n.attributes.position.array,N=n.attributes.normal.array,U=n.attributes.uv?n.attributes.uv.array:null,C=n.attributes.color?n.attributes.color.array:null;
   for(let i=0;i<P.length/3;i++){pos.push(P[i*3],P[i*3+1],P[i*3+2]);nor.push(N[i*3],N[i*3+1],N[i*3+2]);uv.push(U?U[i*2]:0,U?U[i*2+1]:0);col.push(C?C[i*3]:1,C?C[i*3+1]:1,C?C[i*3+2]:1);}}
  return BIO.geo._make(pos,nor,uv,col);};
 const M4=()=>new T3.Matrix4(),Q=(x,y,z)=>new T3.Quaternion().setFromEuler(new T3.Euler(x,y,z)),V=(x,y,z)=>new T3.Vector3(x,y,z);
 // a spray of radial blades / stems (bunchgrass, sedge, ephedra broom, lip-fern)
 const tuft3D=(n,h,spread,r0,seed)=>{const parts=[];
  for(let k=0;k<n;k++){const a=k/n*6.283+K.unit(K.hash(seed,k,1))*.5,tilt=spread*(.45+.55*K.unit(K.hash(seed,k,2))),len=h*(.75+.45*K.unit(K.hash(seed,k,3)));
   const g=new T3.CylinderGeometry(r0*.25,r0,len,4,1);g.translate(0,len*.5,0);
   const m=M4().compose(V(0,0,0),Q(0,-a,0).multiply(Q(0,0,tilt)),V(1,1,1));parts.push([g,m]);}
  return merge(parts);};
 // a clustered woody dwarf shrub (sage, saltbush, heather)
 const shrub3D=(n,seed)=>{const parts=[];
  for(let k=0;k<n;k++){const a=k/n*6.283+K.unit(K.hash(seed,k,1))*.4,d=.18+.3*K.unit(K.hash(seed,k,2)),y=.12+.32*K.unit(K.hash(seed,k,3)),rad=.18+.16*K.unit(K.hash(seed,k,4));
   const g=block(0,seed+k*7,.72);const m=M4().compose(V(Math.cos(a)*d,y,Math.sin(a)*d),Q(0,a,0),V(rad,rad*.8,rad));parts.push([g,m]);}
  return merge(parts);};
 // pixie-cup lichen cluster (ilmenitecup)
 const cups3D=(seed)=>{const parts=[];
  for(let k=0;k<5;k++){const a=k/5*6.283,d=k===0?0:.22+.14*K.unit(K.hash(seed,k,1)),h=.32+.28*K.unit(K.hash(seed,k,2));
   const st=new T3.CylinderGeometry(.03,.04,h,5,1);st.translate(0,h*.5,0);parts.push([st,M4().compose(V(Math.cos(a)*d,0,Math.sin(a)*d),Q(0,a,0),V(1,1,1))]);
   const cp=new T3.CylinderGeometry(.14,.04,.12,6,1);cp.translate(0,h+.04,0);parts.push([cp,M4().compose(V(Math.cos(a)*d,0,Math.sin(a)*d),Q(0,a,0),V(1,1,1))]);}
  return merge(parts);};
 const M=GSTEP.MAT={rock:BIO.solidMat(null),cushion:BIO.solidMat(null),crust:BIO.solidMat(null),flora:BIO.solidMat(WHITE2)};
 M.rock.userData.gstep='rock';M.cushion.userData.gstep='cushion';M.crust.userData.gstep='crust';M.flora.userData.gstep='flora';
 if(BIO.fung){M.cushion.vertexColors=true;M.crust.vertexColors=true;M.flora.vertexColors=true;}
 BIO.def('boulder',block(1,S+1),M.rock,{label:'Talus blocks (titanium basalt, fallen from the colonnades)',cls:'feature',kind:'rock'});
 BIO.def('column',column(),M.rock,{label:'Fallen columns (whole hexagonal prisms from a front\'s colonnade)',cls:'feature',kind:'rock'});
 BIO.def('stone',block(0,S+2,.7),M.rock,{label:'Stones on the plain (weathered, soil between them)',cls:'feature',kind:'rock'});
 BIO.def('cairn',cairn(),M.rock,{label:'A cairn (the procession\'s way down the god\'s stair: Godostera)',cls:'feature',kind:'structure'});
 /* THE LAVA PIONEERS (PLAN.md section 3; BIO.fung, core/biome/33): cushion plants, crusts, moss skins, and 14 native plateau/rille/playa/hearth species */
 if(BIO.fung){
  BIO.def('cushion',BIO.fung.cap({form:'dome',h:.42,seg:12,rings:3,lump:.22,under:'none',seed:S+11}),M.cushion,{label:'Cushion plants (the lava pioneers: tight domes in the joints)',cls:'flora',kind:'pioneer'});
  BIO.def('crust',BIO.fung.crust({lobes:6,lobeA:.34,seg:16,rings:2,seed:S+12}),M.crust,{label:'Crusts and glass-loving lichens (black, grey-green and orange)',cls:'flora',kind:'pioneer'});
  BIO.def('mossmat',BIO.fung.crust({lobes:7,lobeA:.28,seg:16,rings:2,seed:S+13}),M.crust,{label:'Moss skins on an old cone (bright green on its north face)',cls:'flora',kind:'moss'});
  BIO.def('endolith',BIO.fung.crust({lobes:5,lobeA:.38,seg:14,rings:2,seed:S+14}),M.crust,{label:'Palagonite glass-crust (orange endolithic band on basalt glass)',cls:'flora',kind:'pioneer'});
  BIO.def('basaltsage',shrub3D(6,S+15),M.flora,{label:'Basalt-joint sage (silvery aromatic steppe wormwood)',cls:'flora',kind:'shrub'});
  BIO.def('kipukafescue',tuft3D(11,.7,.52,.03,S+16),M.flora,{label:'Kipuka wire-fescue (cold-steppe bunchgrass)',cls:'flora',kind:'grass'});
  BIO.def('scoriapink',BIO.fung.cap({form:'dome',h:.32,seg:10,rings:2,lump:.18,under:'none',seed:S+17}),M.cushion,{label:'Scoria-cinder cushion-pink (cinder-cone rosette)',cls:'flora',kind:'pioneer'});
  BIO.def('playasaltbush',shrub3D(7,S+18),M.flora,{label:'Playa alkali-bush (halophyte saltbush on silt-pan edges)',cls:'flora',kind:'shrub'});
  BIO.def('glasswort',tuft3D(8,.45,.32,.045,S+19),M.flora,{label:'Silt-pan glasswort (jointed crimson-tipped halophyte)',cls:'flora',kind:'halophyte'});
  BIO.def('rillefern',tuft3D(9,.5,.68,.035,S+20),M.flora,{label:'Rille-wall lip-fern (crevice fern in basalt column joints)',cls:'flora',kind:'fern'});
  BIO.def('ilmenitecup',cups3D(S+21),M.flora,{label:'Ilmenite-cup lichen (metallophyte pixie-cup lichen)',cls:'flora',kind:'lichen'});
  BIO.def('blacksandsedge',tuft3D(10,.6,.58,.028,S+22),M.flora,{label:'Dune-foot black-sedge (sand-binding sedge on black dunes)',cls:'flora',kind:'sedge'});
  BIO.def('hearthbristle',BIO.fung.cap({form:'dome',h:.28,seg:10,rings:2,lump:.26,under:'none',seed:S+23}),M.cushion,{label:'Hearth-rim bristle-moss (velvety olive-gold vent moss)',cls:'flora',kind:'moss'});
  BIO.def('stairthyme',BIO.fung.crust({lobes:8,lobeA:.22,seg:14,rings:2,seed:S+24}),M.crust,{label:'Godostera trail-thyme (prostrate aromatic path cushion)',cls:'flora',kind:'herb'});
  BIO.def('cinderbroom',tuft3D(9,.85,.42,.038,S+25),M.flora,{label:'Cinder-slope ephedra (jointed green-russet broom-shrub)',cls:'flora',kind:'shrub'});
  BIO.def('basaltstonecrop',BIO.fung.cap({form:'dome',h:.26,seg:10,rings:2,lump:.14,under:'none',seed:S+26}),M.cushion,{label:'Basalt-lip stonecrop (water-storing succulent star rosette)',cls:'flora',kind:'succulent'});
  BIO.def('frostheather',shrub3D(5,S+27),M.flora,{label:'Step-crest frost-heather (dwarf evergreen alpine heath)',cls:'flora',kind:'shrub'});}
 GSTEP.LIB=BIO.libSwap('godstep',M);   /* the library's maps (materials.json): the basalt's grain on the blocks, the pioneers' detail */
})();
const _GK=(o)=>Object.assign({climate:'cold',aridity:'arid',abyssal:false,riparian:'no',koppen:['BSk','BWk','Dfc']},o);
const _GHV=(wood,edible,medicinal,notes,fruit)=>({wood,edible:edible||[],medicinal:!!medicinal,notes:notes||'',fruit:fruit||null,crop:null});
const HV=_GHV;
GSTEP.SPECIES=[
 {key:'cushion',name:'Cushion plants',where:'the old plains\' joints and the lee of blocks',
  tags:_GK({zone:'plain',harvest:HV('resinous kindling fuel, wind-packing insulation',[],true,'Tight wind-hard lava-pioneer domes rooted in weathered basalt joints; dried cushions burn hot on the treeless stair and brew a bitter altitude tea.')})},
 {key:'crust',name:'Crusts and lichens',where:'old rock, stable blocks',
  tags:_GK({zone:'basalt',harvest:HV('rust-ochre and grey-green textile dyes, tinder scrapings',[],true,'Black, grey-green and orange glass-loving lichens gripping weathered titanium-basalt flows; scraped for fast wool dyes and a styptic wound powder.')})},
 {key:'mossmat',name:'Moss skins',where:'the old cones\' north faces in the black sand (refs/08)',
  tags:_GK({aridity:'semiarid',zone:'cone',harvest:HV('absorbent wound dressing, hygiene padding, pale green dye',[],true,'Bright green moss carpets clinging to the shaded north faces of old scoria cones in step 2\'s black sand; prized as absorbent sphagnum-like dressing.')})},
 {key:'endolith',name:'Palagonite glass-crust',where:'palagonite rinds and glassy flow skins',
  tags:_GK({zone:'palag',harvest:HV('titanium-orange mineral pigment dye, glass-etching alchemical reagent',[],false,'Vivid tangerine-orange endolithic crust colonizing weathered palagonite rinds (PLAN.md section 3); harvested for permanent mineral paint and alchemical flux.')})},
 {key:'basaltsage',name:'Basalt-joint sage',where:'wind-blown soil in polygonal basalt cracks and talus',
  tags:_GK({zone:'soil',harvest:HV('fragrant kindling fuel, insect repellent smudge',[],true,'Silvery-grey woody steppe wormwood rooting in basalt-joint soil; brewed as a bitter medicinal stomachic and burned to ward biting gnats at camp.')})},
 {key:'kipukafescue',name:'Kipuka wire-fescue',where:'older kipuka soil pockets and bench flats',
  tags:_GK({zone:'soil',harvest:HV('twisted cordage and pack-rope fibre, boot-liner stuffing, thatch',[],false,'Stiff blue-straw cold-steppe bunchgrass on older kipuka benches; woven into durable pack-cordage and insulating straw boot-liners.')})},
 {key:'scoriapink',name:'Scoria-cinder cushion-pink',where:'red-brown scoria cones and riser talus',
  tags:_GK({zone:'cone',harvest:HV('saponin cleansing soap root, pale-pink dye',[],true,'Tight grey-green rosette with pale rose blossoms on cinder cones; its crushed roots lather in cold water for trail hygiene and soothe skin chafing.')})},
 {key:'playasaltbush',name:'Playa alkali-bush',where:'the saline rims of pale silt playa pans',
  tags:_GK({zone:'playa',harvest:HV('soda-ash soap reagent and glass flux, dry twig fuel',['salty leaves','parched seeds'],false,'Silvery succulent-leaved halophyte ringing storm-flooded playas; burned to white soda-ash for soap and glassmaking, with edible salty greens.')})},
 {key:'glasswort',name:'Silt-pan glasswort',where:'damp saline margins of silt playas',
  tags:_GK({riparian:'both',zone:'playa',harvest:HV('alkali glassmaking flux reagent, crimson dye',['crisp salty shoots'],false,'Jointed crimson-tipped fleshy stems along damp playa margins; crisp pickled shoots supply winter salt and its ash fluxes titanium glass.')})},
 {key:'rillefern',name:'Rille-wall lip-fern',where:'shaded basalt column joints and talus crevices',
  tags:_GK({aridity:'semiarid',zone:'talus',harvest:HV('dark brown-black ink and dye',[],true,'Dark curled drought-resilient fern tucked inside shaded basalt column crevices; fronds steep into a warming medicinal chest-tea.')})},
 {key:'ilmenitecup',name:'Ilmenite-cup lichen',where:'old lichen-covered basalt benches',
  tags:_GK({zone:'lichen',harvest:HV('titanium-iron ore indicator, tinder',[],true,'Miniature stalked grey-silver goblet lichen accumulating titanium-iron dust on old benches; guides prospectors and yields an antibiotic wound wash.')})},
 {key:'blacksandsedge',name:'Dune-foot black-sedge',where:'leeward toes of step 2\'s black basalt sand dunes',
  tags:_GK({zone:'sand',harvest:HV('basketry and mat weaving fibre, tough sandal cordage',[],false,'Wiry dark-leaved sand-binding sedge anchoring the leeward toes of black basalt dunes; its tough blades weave into dust-screens and sandals.')})},
 {key:'hearthbristle',name:'Hearth-rim bristle-moss',where:'warm fault joints, palagonite seeps and cone margins',
  tags:_GK({aridity:'semiarid',riparian:'both',zone:'moss',harvest:HV('thermal-seep indicator, soft wound sponge',[],true,'Velvety olive-gold moss thriving beside warm fault joints and fumarole margins; cools thermal burns as a medicinal poultice.')})},
 {key:'stairthyme',name:'Godostera trail-thyme',where:'borders of the cairned procession way and sunny benches',
  tags:_GK({zone:'path',harvest:HV('antiseptic hygiene wash',['aromatic trail spice','warming tea'],true,'Prostrate aromatic thyme cushions edging the cairned procession way; crushed leaves scent trail broth and yield an antiseptic oil.')})},
 {key:'cinderbroom',name:'Cinder-slope ephedra',where:'dry scoria slopes and riser talus',
  tags:_GK({zone:'cone',harvest:HV('light firewood fuel, tanbark tannin',[],true,'Leafless jointed green-russet broom-shrub on dry scoria and talus; steeped by couriers as a potent medicinal respiratory and stamina stimulant.')})},
 {key:'basaltstonecrop',name:'Basalt-lip stonecrop',where:'shallow weathered basalt pockets and lichen shelves',
  tags:_GK({zone:'soil',harvest:HV('water-reservoir trail quencher',['crisp succulent leaves'],true,'Plump bronze-green star rosettes storing meltwater in shallow basalt pockets; chewed raw as a thirst quencher or crushed as a cooling balm.')})},
 {key:'frostheather',name:'Step-crest frost-heather',where:'cold high-step benches and shaded soil pockets',
  tags:_GK({aridity:'semiarid',koppen:['BSk','Dfc','ET'],zone:'soil',harvest:HV('smoky resinous camp fuel, dark leather tannin',['tart frost berries'],false,'Gnarled dark-evergreen dwarf heath with waxy bell-flowers on cold high-step benches; burns even damp and tans hide dark brown.')})}
];
