// tools/asbuilt/adapters/forbidden-city.js: the as-built probe's view of kits/forbidden-city (tools/asbuilt/README.md, "An
// adapter"). The page keeps everything the tool asks for: FC.asbuilt() (src/57-fc-interiors.js) gives the units (one per
// building, its storeys), the rooms (FC.rooms' records, their doors with the wall's depth as the gap, the stairs as links)
// and each room's pieces as the furnisher placed them; FC.asbuiltPrepare() furnishes and draws every storey's rooms whole
// (walls to their ceilings, the ceilings) with the roofs on. The walls: the buildings' shells (the style groups, 'arch') and
// the rooms' own (meshes marked userData.shell, 'shell'); the plan cut's solid caps, the door leaves, the furniture, the
// heads, the trees and the Sanctum's stand-in are not structure. The ground is the site's paving and turf. A roof space
// (under a star's ring roof or crown, under a range's hipped roof) is a `roof` record: claimed, not walked.
(function () { 'use strict';
  let D = null;
  const data = () => D || (D = FC.asbuilt());
  const up = (o, re) => { let p = o; while (p) { if (re.test(p.name || '')) return true; p = p.parent; } return false; };
  window.ASBUILT_ADAPTER = { name: 'The Forbidden City of Fulcrum',
    units() { return data().units; }, rooms() { return data().rooms; }, pieces(id) { return data().pieces(id); },
    shouldFurnish(r) { return r.furnish === true && !r.stair && !r.outdoor; },
    sparseTarget(r) { return FC.asbuiltSparse ? FC.asbuiltSparse(r) : null; },
    showFloor(uid, y) { FC.asbuiltShow(uid, y); }, prepare() { return FC.asbuiltPrepare(); },
    label(o) { return (o.name || 'mesh'); },
    classify(o, f) {
      if (up(o, /^fc\.int\./)) return o.userData && o.userData.shell ? 'shell' : null;
      if (up(o, /^fc\.sanctum$/) || f.biome || f.decor || f.people || f.lodCopy) return null;
      if (up(o, /^fc\.site$/)) return /\.(pave|turf|ground|stone|soil)$/.test(o.name || '') ? 'ground' : null;
      if (f.door) return null;                                   // a door's leaf in its doorway: an unlocked door, not a wall
      if (FC.STAGE.styles.some(k => up(o, new RegExp('^fc\\.' + k + '$')))) return /\.(glass|glassLit|gem|void|lamp)$/.test(o.name || '') ? null : 'arch';
      return f.isGround || f.terrain ? 'ground' : null;
    },
    snapKeep(o, f) { if (up(o, /^fc\.int\./)) return true; if (up(o, /^fc\.site$/)) return /\.(pave|turf|ground|stone)$/.test(o.name || ''); return false; } };
})();
