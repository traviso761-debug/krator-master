// ================================================================= THE SHEET: the kit's rows (front +z toward the camera)
// The houses, the works, the wreck pieces, an overhang with its street, then a stretch of the crater wall as the village lays it.
const TITLE=KIT.title;
const FAMILIES=[
 {name:'Where they live, a smith family house, a hauler house, the Izani buyers house',keys:['hlf-smith','hlf-hauler','hlf-buyers'].map(key=>({key,o:{}}))},
 {name:'The works, the cutting forge, the cutting ground, the loading yard, the deep well',keys:['hlf-forge','hlf-cutting','hlf-yard','hlf-well'].map(key=>({key,o:{}}))},
 {name:'The Tooth, the rib gate and the sealed compartment',keys:['hlf-rib','hlf-sealed'].map(key=>({key,o:{}}))},
 {name:'A hull plate overhang and the street in its shade',keys:[{key:'hlf-overhang',o:{}}]},
 {name:'A stretch of the crater wall as the village lays it',keys:[{key:'hlf-wall',o:{}}]}
];
