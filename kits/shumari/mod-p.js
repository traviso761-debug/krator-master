/* Shumari's adoption of core/modhouse P1-P11 (PROPOSALS.md; core/modhouse/kit-p.js reads this, tests/test-mod-p.js runs it).
   Node only: no page loads this file, and the record (extra/88p SMMOD) is unchanged. A socketed-monument kit: its slots are
   whole-house parts (masonry, F.roof, dome, shoulder, drumLights, portal, window, gallery, chimney, fountain, socket), each
   drawn wherever extra/88r smModDraw puts it, not F.<storey>.<bay> cells. */
'use strict';
/* the core kit-p.js boots (the helpers hang off it: KMODHOUSE.ix) */
const KMH = () => globalThis.KMODHOUSE || require('../../core/modhouse/10-core-modhouse.js');
/* the crown of the house: the roof and what stands on it (domes, their shoulders and drum lights, the mass-stove stacks) */
const CROWN = /^(F\.roof|dome|shoulder|drumLights|chimney)$/;
/* P5: a one-level body's programme is SMMOD's flat list of room names (['cottage'], ['living', 'bedroom', 'shrine']), the one
   storey's rooms, which kits/interiors plans as such (tests/test-modular-interiors.js plans 2000 houses clean); KMODHOUSE.ix.check
   reads a programme as a list of storeys, so it counts a name's letters as rooms ('cottage': 7) and a flat list's names as
   storeys. Such a finding is the kit's convention only when the body, its programme read as one storey, checks clean. */
const flat = B => Array.isArray(B.program) && B.program.length > 0 && B.program.every(x => typeof x === 'string');
function flatOnly(msg, H) {
  const it = H.interior, B = it && (it.bodies || []).find(b => msg.indexOf(b.id + ': ') === 0);
  if (!B || !flat(B) || (B.levels || []).length !== 1) return false;
  const one = Object.assign({}, it, { bodies: [Object.assign({}, B, { program: [B.program] })] });
  return !KMH().ix.check(one).length;
}
module.exports = {
  id: 'shumari', global: 'SMMOD', record: 'kits/shumari/extra/88p-sm-mod-record.js',
  /* the castes are SMMOD's wealths (cadet, hearth, sword); kits/interiors 'shumari' plans them (tests/test-modular-interiors.js) */
  ix: { sets: ['shumari'] },
  menu: 'kits/shumari/mod-record.json',
  p1: {
    /* no town places sm-mod-* yet (settlements/ has none of the def keys; only godot/data/kits/kits-manifest.json packs them) */
    towns: []
  },
  states: {
    /* no slot names a storey: the crown falls with any ruin; the gallery (the cantilevered winter bay, the upper kuttab or
       lowland loggia) hangs on the upper storey, so it falls when that storey does (storey 1: on a one-storey house, always) */
    storeyOf: s => s === 'gallery' ? 1 : null,
    roofy: s => CROWN.test(s),
    /* the portal is the house's door (its slot kind is 'portal', not 'door') */
    opening: (p, s) => s === 'window' || s === 'portal',
    /* a worn house has struck its regimental banners; the shields stay */
    worn: { shut: p => p === 'regiment_banner_pair' ? 'socket_none' : null },
    /* the build order: masonry is the frame; openings, galleries, fountains and sockets the infill; the crown the roof */
    phaseOf: (s, p) => CROWN.test(s) ? 'roof' : s === 'masonry' ? 'frame' : 'infill'
  },
  p5: { known: flatOnly },
  materials: {
    file: 'kits/shumari/materials.json',
    /* one palette (SMMOD's style names no palette: place and caste pick parts, not materials). Traced from extra/88q's
       part drawers and src/40-41's helpers (smParapet, smPishtaq, smDome, smLacquerBay, smChimney, smSocket, smSabilGrille) */
    palettes: { default: { wall: 'basalt', stone: 'travertine', roof: 'slate', timber: 'cedar', trim: 'lacquer', metal: 'bronzeCast', cloth: 'flag' } },
    infer: (id, P) => ({
      masonry: ['wall', 'stone'],                /* basalt rubble / ashlar, travertine quoins, ironstone courses */
      'F.roof': ['stone', 'roof', 'timber'],     /* parapet and shurafat in travertine and basalt, slate-and-cedar eaves */
      dome: ['stone', 'metal'],                  /* chiselled / carved stucco shell, bronze finial */
      shoulder: ['stone'],                       /* smMuqarnasRow: basalt and travertine */
      drumLights: ['stone'],                     /* smQamariyya: travertine frames (the panes are glass) */
      portal: ['stone', 'timber', 'metal'],      /* smPishtaq / smHumanDoor: ablaq voussoirs, cedar leaves, bronze */
      window: ['stone', 'timber'],               /* smModWindowTrim: ablaq arch, cedar shutters */
      gallery: ['trim', 'timber', 'stone', 'roof', 'metal'], /* smLacquerBay: crimson lacquer, cedar, travertine, slate hood, bronze */
      chimney: ['stone', 'metal'],               /* smChimney: basalt stack, iron cap */
      fountain: ['stone', 'metal'],              /* smSabilGrille: basalt basin, bronze grille */
      socket: ['metal', 'cloth']                 /* smSocket: bronze mounts, banner cloth */
    })[P.slot]
  },
  skip: {
    P4: 'SMMOD\'s slots are whole-house parts: smModDraw puts one part at many places (every window, both domes) from the frame\'s main/wing/dome geometry, so no slot has one frame to give (impostors still run)',
    P10: 'no facade grammar: SMMOD has no <face>.<storey>.<bay> slots, its galleries and portals are placed by smModDraw from the frame',
    P11: 'Shumari\'s roofs carry domes, shurafat parapets and mass-stove stacks, not a deck for a house (stacking is for the pueblo and shell kits)'
  }
};
