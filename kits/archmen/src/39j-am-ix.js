// ================================================================= INTERIORS: the Archmen's furniture chain (after the interiors bundle, 39i)
// The catalog has no Archmen culture file yet: a planned room takes the islanders', the Fleet-born's (the Archmen's kin by the
// arcologies) and the generic pieces, in that order (kits/interiors 45-placer.js reads IX.CULTURE_FAMILY[room.culture]).
if(typeof KratorInteriors!=='undefined'&&KratorInteriors.CULTURE_FAMILY&&!KratorInteriors.CULTURE_FAMILY.archmen)
 KratorInteriors.CULTURE_FAMILY.archmen=['islander','fleet-born','generic'];
