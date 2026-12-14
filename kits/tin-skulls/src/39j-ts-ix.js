// ================================================================= INTERIORS: the Tin-Skulls' furniture chain (after the interiors bundle, 39i)
// The catalog has no Tin-Skull culture file yet: a planned room takes the scrap set (the poor salvage tier), the salvaged
// Ancients' pieces, the nomads' and the generic, in that order (kits/interiors 45-placer.js reads IX.CULTURE_FAMILY[room.culture]).
if(typeof KratorInteriors!=='undefined'&&KratorInteriors.CULTURE_FAMILY&&!KratorInteriors.CULTURE_FAMILY.tinskull)
 KratorInteriors.CULTURE_FAMILY.tinskull=['scrap','post-apoc','nomad','generic'];
