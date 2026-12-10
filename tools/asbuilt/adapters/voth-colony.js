// asbuilt-root: repo
// asbuilt-query: ?sp=170
// asbuilt-init: xanadu
// asbuilt-base: xanadu
// tools/asbuilt/adapters/voth-colony.js: the Throne colonies' interiors page (settlements/voth/catalog/colony-interiors.html;
// PLAN-COLONY.md, "Interiors on a page"). Every colony house's rooms are VCMOD.interior's set item, planned, furnished and built
// at the house's place through KratorInteriors.sets.furnish (kept by xanadu.init.js in world metres, its stairs as links).
// The walls are IX.view.building's (cut at every planned door) and the drawer's hollow skin: every mesh but furniture, door
// leaves and the ground (the base's generic classify).
// The houses stand 170 m apart for the pass (?sp=170), so a veranda's open side is open. The planned stairs' footprints are the
// page's window._colonyStairs; its outdoor spaces (every veranda deck, the loft over each body's top ceiling) are window._colonyOutdoor.
window.ASBUILT_XA={name:'Throne colonies',classify:'generic',extraStairs:()=>window._colonyStairs||[],
 extraRooms:()=>window._colonyOutdoor||{rooms:[],pieces:{}}};
