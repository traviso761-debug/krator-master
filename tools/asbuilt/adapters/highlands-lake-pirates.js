// asbuilt-init: xanadu
// asbuilt-base: xanadu
// tools/asbuilt/adapters/highlands-lake-pirates.js: the Highlands kit's lake pirates page (kits/highlands, dist/highlands-lake-pirates.html;
// PLAN-LAKE-REAVERS.md L3, PLAN-BARGEWRECKERS.md D3). Every Reaver and Bargewrecker house is a frontier house: its rooms are HLFR_MOD.interior's explicit rooms (a room per cell storey), instantiated
// and furnished at the house's placement by targets/lake-pirates/94f-lp-furnish.js through KratorInteriors.furnishRoom (kept by
// xanadu.init.js in world metres). The tower storeys are joined by their ladder fixtures. The walls are every mesh but
// furniture, door leaves, glow cards and the ground (the base's generic classify).
window.ASBUILT_XA={name:'Lake pirates',classify:'generic'};
