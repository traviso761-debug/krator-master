// ================================================================= GODSHEARTH — endemic 3,642 m caldera & Alien-Yellowstone climax flora (data, [G data])
// Sixteen high-caldera Kobresia meadow/shoreline species plus the six climax thermosynthetic & hydrothermal guild species of Godshearth (PLAN.md section 4):
//   SPECIES: calderahearth (8-18 m Caldera Dress Hearth), siphonorgan (14-22 m Multi-Pipe Cathedral Organ-Hearth), bobbysock (opalized geyserite ghost-stalk)
//   CLIMAX:  boilcup (40-80 degC hot-pool & rimstone-lip thermosynthetic chalice), shadecap (symbiotic foot-shading parasol), brimstonelily (solfatara rosette)
const GODSHEARTH_FLORA=(function(){
 const K=(c,a,r,kp,o)=>Object.assign({climate:c,aridity:a,abyssal:false,riparian:r,koppen:kp,holy:false,shared:null,alien:false,native:true,origin:'earth'},o||{});
 const KN=(c,a,r,kp,o)=>Object.assign({climate:c,aridity:a,abyssal:false,riparian:r,koppen:kp,holy:false,shared:null,alien:true,native:true},o||{});
 const HV=(wood,edible,medicinal,note)=>({wood,edible:edible||[],medicinal:!!medicinal,note:note||''});
 const PK=(name,c,a,r,kp,items,hv,o)=>({name,items,tags:Object.assign(K(c,a,r,kp,o),{harvest:hv})});
 const PKN=(name,c,a,r,kp,items,hv,o)=>({name,items,tags:Object.assign(KN(c,a,r,kp,o),{harvest:hv})});
 const SPECIES=[
  {key:'calderahearth',name:'Caldera climax hearth',
   how:'the caldera dress (8-18 m): a buttressed thermotropic limpet foot on 25-60 degC ground, a fluted silver-jade brine heat-pipe stalk, and two counter-rotated tiers of 2-3.2 m cupped obsidian-and-quicksilver radiator fans',
   items:['gh_cfoot','gh_cstalk','gh_cfan','gh_cfan_wide','gh_cwax'],
   tags:Object.assign(KN('cold..temperate','semiarid..subhumid','no',['Cwb','Dwb','Dwc','ET'],{heat:[25,60],kin:'hearth'}),
    {harvest:HV('heat-pipe tubes (fallen)',['hearth wax'],true,'The climax caldera form Dalab genepriests cross the rim to study.')})},
  {key:'siphonorgan',name:'Cathedral organ-hearth',
   how:'climax super-emergent (14-22 m) where thermal fault-discs merge into forest: 3-5 braided heat-pipe columns fused over a 3.5 m scalloped limpet carapace, crowned by triple radiator tiers and golden tallow chandeliers',
   items:['gh_cfoot','gh_cstalk','gh_cfan','gh_cwax','gh_hearthring'],
   tags:Object.assign(KN('cold..temperate','semiarid..subhumid','no',['Cwb','Dwb','Dwc'],{heat:[32,62],kin:'hearth'}),
    {harvest:HV('great siphon pipes (fallen)',['amber hearth wax'],true,'Multi-pipe veteran elders over deep ring-fracture heat junctions.')})},
  {key:'bobbysock',name:'Opalized bobby-sock stalk',
   how:'a dead caldera hearth drowned in silica run-off or left behind by the walk: hollow bleached stalk encased at the base in white-and-ochre cauliflower geyserite collars',
   items:['gh_gstalk','gh_gsock'],
   tags:Object.assign(KN('cold..temperate','semiarid..subhumid','both',['Cwb','Dwb','Dwc','ET'],{heat:[-20,24],kin:'stalkdead'}),
    {harvest:HV('silicified chimes; pipes',[],false,'Rings like porcelain when struck; marks centuries of shifting vent plumbing.')})}];
 SPECIES.forEach((S,i)=>{S.i=i;});
 const PLANTS={
  turf:PK('Frost turf (a short sedge and grass sward)','cold','semiarid','no',['Cwb','Dwb','Dwc','ET'],['gturf'],
   HV('none',[],false,'Grazing: the caldera\'s summer pasture (the Xanadui herders\'). Takes a frost any night of the year.')),
  calderagentian:PK('Prism gentian','cold..polar','semiarid','no',['Cwb','Dwb','Dwc','ET'],['ghgentian'],
   HV('none',[],true,'Intense cobalt-blue frost-hardy trumpets dotting the Kobresia turf; roots steeped as a bitter digestive.')),
  sintercushion:PK('Caldera silica-cushion','cold..polar','semiarid','no',['Dwb','Dwc','ET'],['ghcushion'],
   HV('none',[],false,'Dense pale-ochre wind-pruned cushions gripping cold sinter-gravel margins.')),
  prismrush:PK('Hot-lake rush','cold..temperate','subhumid','yes',['Cwb','Dwb','Dwc'],['ghrush'],
   HV('thatch; basketry',[],false,'Stiff dark-olive rushes ringing the warm shoreline of Prism Basin.')),
  hearthmarigold:PK('Warm-disc buttercup','cold..temperate','subhumid','both',['Cwb','Dwb','Dwc'],['ghbuttercup'],
   HV('none',[],false,'Bright golden rosettes crowding the 10-25 degC apron outside the boiling sinter discs.')),
  frostthyme:PK('Herders\' frost-thyme','cold..polar','semiarid','no',['Cwb','Dwb','Dwc','ET'],['ghthyme'],
   HV('seasoning',['leaves'],true,'Aromatic purple-green mats grazed by Xanadui beasts on dry caldera benches.')),
  calderamoss:PK('Steam-rim velvet moss','cold..temperate','humid','both',['Cwb','Dwb','Dwc','ET'],['ghmoss'],
   HV('packing; chinking',[],false,'Emerald-olive moss pillows fed by winter steam condensation around the hot lake.')),
  sinterlichen:PK('Banded sinter-lichen','polar..cold','semiarid','no',['Dwb','Dwc','ET'],['ghlichen'],
   HV('dye (ochre)',[],false,'Pale orange-and-ivory crustose lichen colonising cold dead sinter ledges.')),
  basaltprimrose:PK('Caldera-wall primrose','cold..polar','subhumid','no',['Dwb','Dwc','ET'],['ghprimrose'],
   HV('none',['blossoms'],true,'Rosy-magenta alpine primrose tucked into damp basalt talus crevices.')),
  warmclover:PK('Disc-edge trefoil','cold..temperate','subhumid','no',['Cwb','Dwb','Dwc'],['ghclover'],
   HV('fodder',[],false,'Low yellow-flowered nitrogen-fixing legume enriching the warm meadow ring.')),
  alkalisamphire:PK('Borax shore-samphire','cold..temperate','semiarid','yes',['Cwb','Dwb','Dwc'],['ghsamphire'],
   HV('soda-ash',['shoots'],false,'Fleshy olive-red halophyte thriving on mineralised hot-lake flats.')),
  calderawillow:PK('Dwarf caldera-willow','cold..polar','subhumid','both',['Dwb','Dwc','ET'],['ghwillow'],
   HV('kindling',[],true,'Ankle-high prostrate willow creeping across sheltered cold swales; bark brewed for aches.')),
  plumefern:PK('Condensate spleenwort','cold..temperate','subhumid','no',['Cwb','Dwb','Dwc','ET'],['ghfern'],
   HV('none',[],false,'Small tough frost-hardy ferns sheltered beneath warm basalt boulders.')),
  tussockfescue:PK('Rim bunch-fescue','cold..polar','semiarid','no',['Dwb','Dwc','ET'],['ghfescue'],
   HV('thatch; bedding',[],false,'Tall tawny-gold bunchgrass marking the drier outer caldera floor.')),
  snowedelweiss:PK('Godshearth wool-star','polar..cold','semiarid','no',['Dwc','ET'],['ghedelweiss'],
   HV('tinder (fluff)',[],true,'Felted silver-white star-bracts on windswept high gravel ridges.')),
  calderapuffball:PK('Pasture sinter-puffball','cold','semiarid','no',['Cwb','Dwb','Dwc','ET'],['ghpuffball'],
   HV('none',['young fruiting body'],true,'Pale ochre-cream meadow fungoid fruiting in late-summer frost turf; dry spores used as a styptic.')),
  boilcup:PKN('Boil cup','cold..temperate','humid','yes',['Cwb','Dwb','Dwc'],
   ['gh_boilbowl','gh_boillip'],
   HV('none',[],true,'Rooted in 40-80 degC pool and terrace rims with its bowl immersed in convecting mineral water and black radiator lip-fans above.'),
   {heat:[38,84]}),
  shadecap:PKN('Shade cap','cold..temperate','subhumid','no',['Cwb','Dwb','Dwc','ET'],
   ['gh_shadestem','gh_shadecap'],
   HV('none',[],false,'Porcelaneous silver-rimmed parasol of the 18-38 degC mixed ring that tilts to shade a hearth tree\'s warm foot from noon sun.'),
   {heat:[16,40]}),
  brimstonelily:PKN('Solfatara brimstone-lily','cold..temperate','subhumid','both',['Cwb','Dwb','Dwc'],
   ['gh_emberlily','gh_brimreed'],
   HV('sulphur mordant',[],false,'Blazing carotene-orange and canary-gold thermophilic rosette-chalices and brimstone culms edging warm sinter run-off.'),
   {heat:[14,48]})};
 const STAGES=['seedling','sapling','juvenile','mature','veteran'];
 return {SPECIES,PLANTS,STAGES};
})();
