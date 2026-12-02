// ================================================================= SCABLANDS — native overlay flora (data)
// The plants that belong to the flood-scoured coulees, kolk potholes, plunge-lake alkali rims, cataract seeps,
// giant current-ripple gravel bars, red interbed ledges, and erratic boulder shadows (biomes/scablands/PLAN.md).
// Pure engine-neutral data ([G data]): no three.js, no geometry, no DOM. 72-biome-scablands-pools.js draws and places them.
const SCABLANDS={};
(function(){
 const K=(c,a,r,kp)=>({climate:c,aridity:a,abyssal:false,riparian:r,koppen:kp,native:true});
 const HV=(wood,edible,medicinal,notes,fruit)=>({wood:wood||'none',edible:edible||[],medicinal:!!medicinal,notes:notes||'',fruit:fruit||null});
 SCABLANDS.SPECIES=[
  {key:'kolklily',name:'Kolk lily',travel:'seed',items:['kolkPad','kolkBloom'],
   tags:Object.assign(K('temperate','semiarid','yes',['BSk','BSh']),{harvest:HV('none',['rhizome'],false,'Only in the potholes that hold rain: its seed sleeps in the dry mud of an empty one for years; roasted rhizomes are starchy famine food.')})},
  {key:'quill',name:'Pothole quills',travel:'spores',items:['quillA','quillB'],
   tags:Object.assign(K('temperate','semiarid','yes',['BSk','BSh']),{harvest:HV('none',[],false,'A ring of stiff rosettes on the waterline; as the rain dries the ring is left standing on the rim, marking seasonal water levels.')})},
  {key:'sedge',name:'Seep sedge',travel:'seed',items:['sedgeA','sedgeB'],
   tags:Object.assign(K('temperate','semiarid','yes',['BSk','BSh','Csa']),{harvest:HV('thatch (and rush matting)',[],false,'Cut from wet pothole rims and plunge-lake shores for coarse roof thatch and woven camp mats.')})},
  {key:'sprayfern',name:'Spray fern',travel:'spores',items:['fernA','fernB'],
   tags:Object.assign(K('temperate','semiarid','yes',['BSk','Csa']),{harvest:HV('none',[],true,'In the seeps at the foot of the dry falls, where its spray once fell: the only fern for a hundred kilometres; frond poultice cools burns.')})},
  {key:'basaltstonecrop',name:'Coulee stonecrop',travel:'seed',items:['scStonecrop'],
   tags:Object.assign(K('temperate','arid..semiarid','no',['BSk','BSh','BWh']),{harvest:HV('none',['leaf'],true,'Fleshy bronze-green rosettes wedged in columnar basalt joints; juicy acid leaves quench thirst and soothe scrapes.')})},
  {key:'erraticshade',name:'Erratic shade-moss',travel:'spores',items:['scShadeMoss'],
   tags:Object.assign(K('temperate','semiarid','no',['BSk','Csa']),{harvest:HV('none',[],true,'Velvet moisture-trapping cushions tucked into the north shadow of dam-concrete and basalt erratics; absorbent wound dressing.')})},
  {key:'alkalicrust',name:'Alkali glasswort',travel:'seed',items:['scGlasswort'],
   tags:Object.assign(K('temperate','arid..semiarid','both',['BSk','BSh','BWh']),{harvest:HV('none',['shoot'],false,'Jointed crimson-tipped succulent ringing the plunge lake\'s white alkali rim; salty shoots eaten pickled, ash yields soda flux.','reagent')})},
  {key:'cataractliver',name:'Cataract liverwort',travel:'spores',items:['scLiverwort'],
   tags:Object.assign(K('temperate','semiarid','yes',['BSk','Csa']),{harvest:HV('none',[],true,'Dark emerald scalloped ribbons on dripping basalt shelves below the dry falls; steeped as a bitter fever-tea and green dye.')})},
  {key:'scourthistle',name:'Scour thistle',travel:'seed',items:['scThistle'],
   tags:Object.assign(K('temperate','arid..semiarid','no',['BSk','BSh','BWh']),{harvest:HV('fibre (bast cordage)',['root'],true,'Spiny silver-veined rosettes on flood-gravel bars; taproots roasted for winter fare and stems retted for tough cordage.')})},
  {key:'kolkmint',name:'Kolk pennyroyal',travel:'seed',items:['scMint'],
   tags:Object.assign(K('temperate','semiarid','yes',['BSk','BSh','Csa']),{harvest:HV('none',['leaf'],true,'Aromatic creeping herb carpeting damp mud collars of receding potholes; brewed as tea and rubbed on skin as a gnat repellent.')})},
  {key:'rebarlichen',name:'Rust-crust lichen',travel:'spores',items:['scRustLich'],
   tags:Object.assign(K('temperate','arid..semiarid','no',['BSk','BSh','BWh']),{harvest:HV('none',[],false,'Iron-orange crustose rosettes thriving on rusted rebar and weathered concrete of dam erratics; scraped for fast rust-orange textile dye.')})},
  {key:'floodrush',name:'Bar-trough rush',travel:'seed',items:['scBarRush'],
   tags:Object.assign(K('temperate','semiarid','both',['BSk','BSh']),{harvest:HV('thatch (and basketry)',[],false,'Dense olive-tan reed clumps in silt troughs between giant flood-current ripples; woven into baskets, fish traps and lamp wicks.')})},
  {key:'ledgebell',name:'Cliff-ledge harebell',travel:'seed',items:['scLedgeBell'],
   tags:Object.assign(K('cold..temperate','semiarid','no',['BSk','Csa','Csb']),{harvest:HV('none',[],true,'Nodding violet bells on wiry stems tucked into red-interbed benches along stepped coulee walls; petals yield pale blue ink.')})},
  {key:'potholecress',name:'Pothole cress',travel:'seed',items:['scCress'],
   tags:Object.assign(K('temperate','semiarid','yes',['BSk','BSh','Csa']),{harvest:HV('none',['leaf','seed'],false,'Peppery pale-green emergent tufts in shallow rainwater pockets at pothole margins; gathered as salad greens and mustard-hot seed.')})},
  {key:'screebroom',name:'Talus broom',travel:'seed',items:['scBroom'],
   tags:Object.assign(K('temperate','arid..semiarid','no',['BSk','BSh','BWh']),{harvest:HV('fuel (hot brushwood)',[],false,'Low green-twigged shrubs gripping basalt talus under coulee rims; burns clean and hot as campfire fuel and binds into stiff brooms.')})},
  {key:'interbedthyme',name:'Red-bed thyme',travel:'seed',items:['scThyme'],
   tags:Object.assign(K('temperate','arid..semiarid','no',['BSk','Csa','BSh']),{harvest:HV('none',['leaf'],true,'Woody mats of fragrant grey-green leaves spilling over ochre-red volcanic interbeds; culinary herb and antiseptic wash.')})},
  {key:'calichecup',name:'Caliche cup-fungus',travel:'spores',items:['scCaliche'],
   tags:Object.assign(K('temperate','semiarid','no',['BSk','BSh']),{harvest:HV('none',[],false,'Chalk-rimmed earthen cups fruiting in damp silt cracks under erratic boulders; spore powder used as pale mineral paint binder.','reagent')})}
 ];
 SCABLANDS.PLANTS={};SCABLANDS.byKey={};
 SCABLANDS.SPECIES.forEach((S,i)=>{S.i=i;SCABLANDS.PLANTS[S.key]=S;SCABLANDS.byKey[S.key]=S;});
 SCABLANDS.plantOfItem=item=>{for(const S of SCABLANDS.SPECIES)if(S.items.indexOf(item)>=0)return S;return null;};
})();
