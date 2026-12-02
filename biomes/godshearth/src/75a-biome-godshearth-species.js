// ================================================================= GODSHEARTH — endemic 3,642 m caldera & Prism Basin flora (data, [G data])
// Sixteen high-caldera species spanning the Kobresia frost-turf pasture, warm sinter-disc aprons, Prism Basin hot-lake margins and basalt rim scree.
const GODSHEARTH_FLORA=(function(){
 const K=(c,a,r,kp)=>({climate:c,aridity:a,abyssal:false,riparian:r,koppen:kp,holy:false,shared:null,alien:false,native:true,origin:'earth'});
 const HV=(wood,edible,medicinal,note)=>({wood,edible:edible||[],medicinal:!!medicinal,note:note||''});
 const PK=(name,c,a,r,kp,items,hv)=>({name,items,tags:Object.assign(K(c,a,r,kp),{harvest:hv})});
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
   HV('none',['young fruiting body'],true,'Pale ochre-cream meadow fungoid fruiting in late-summer frost turf; dry spores used as a styptic.'))};
 return {PLANTS};
})();
