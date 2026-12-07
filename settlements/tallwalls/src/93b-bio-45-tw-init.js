/* ================================================================= TALLWALLS CLOUD-TERRACE FLORA INIT
   [G data] Binds biomes/shighlands right-handed spiral flora (trumpet, coilbark, volute, crozier, screwpine, ruffle)
   to Tallwalls' Greenstep relief (`tallwallsH`, `tallwallsSlope`, `tallwallsWater`, `TW_CITY.get().floraClear`),
   scoping groves to the Vrinemeton nemeton, rille rims, and Veil Basin spray orchards so SHIGH builds in < 0.5 s. */

const TW_FLORA = (function () {
  if (typeof BIO === 'undefined' || typeof TW === 'undefined' || typeof TW_CITY === 'undefined') return null;
  const city = TW_CITY.get();
  const R = 640;
  const cx = 0, cz = -250;
  const mask = (x, z) => {
    if (Math.hypot(x - cx, z - cz) > R) return 0;
    const sl = tallwallsSlope(x, z, 4);
    if (sl > 0.76) return 0;
    const cellH = KRAND.unit(KRAND.hash(Math.round(x / 14), Math.round(z / 14), 9653));
    const dSky = Math.hypot(x - TW.SKYLIGHT.x, z - TW.SKYLIGHT.z);
    const inNemeton = dSky >= 23.5 && dSky <= 52.0 && cellH <= 0.65;
    const dKip = Math.hypot(x, z - 40.0);
    const inRimGrove = dKip >= 216.0 && dKip <= 252.0 && cellH <= 0.30;
    const inVeilOrchard = z >= -775.0 && z <= -640.0 && Math.abs(x) <= 225.0 && cellH <= 0.24;
    const inPocket = cellH <= 0.025;
    if (!inNemeton && !inRimGrove && !inVeilOrchard && !inPocket) return 0;
    return city.floraClear(x, z, 2.5) ? 1 : 0;
  };
  const tags = (typeof KTAGS !== 'undefined' && KTAGS.VOCAB) ? KTAGS.create({ build: 'tallwalls-flora' }) : null;
  const space = typeof KSPACE !== 'undefined' ? KSPACE.create({ cell: 20 }) : null;
  const regs = [];
  return {
    R: R,
    cx: cx,
    cz: cz,
    mask: mask,
    tags: tags,
    space: space,
    regs: regs,
    seed: KRAND.hash(0x6c42, 9651)
  };
})();

function twFloraZoneAt(x, z) {
  const h = tallwallsH(x, z);
  const sl = tallwallsSlope(x, z, 4);
  const spray = TW.smooth(300, 45, Math.hypot(x, z + 460));
  const rock = clamp(TW.smooth(0.38, 0.80, sl), 0, 1);
  return {
    wet: clamp(0.68 + spray * 0.25, 0, 1),
    fog: clamp(0.62 + spray * 0.22, 0, 1),
    flow: clamp(spray * 0.65, 0, 1),
    rock: rock,
    slope: sl,
    oasis: z < -620 ? 0.18 : 0.06,
    canyon: TW.smooth(495, 25, h),
    cold: clamp(0.20 + TW.smooth(490, 530, h) * 0.16, 0, 1)
  };
}

const twFloraFields = {
  wet: (x, z) => twFloraZoneAt(x, z).wet,
  fog: (x, z) => twFloraZoneAt(x, z).fog,
  flow: (x, z) => twFloraZoneAt(x, z).flow,
  rock: (x, z) => twFloraZoneAt(x, z).rock,
  slope: (x, z) => twFloraZoneAt(x, z).slope,
  oasis: (x, z) => twFloraZoneAt(x, z).oasis,
  canyon: (x, z) => twFloraZoneAt(x, z).canyon,
  cold: (x, z) => twFloraZoneAt(x, z).cold
};

if (TW_FLORA) {
  BIO.init({
    THREE: THREE,
    scene: scene,
    terrainH: tallwallsH,
    waterH: (x, z) => {
      const w = tallwallsWater(x, z);
      return w.wet ? w.wy : -1e9;
    },
    mask: TW_FLORA.mask,
    obstacles: [],
    fields: twFloraFields,
    ticks: fn => FRAME_HOOKS.push((dt, now) => fn(dt, now / 1000)),
    seed: TW_FLORA.seed,
    origin: [[0, -28], [-120, -700], [140, 160]],
    center: [TW_FLORA.cx, TW_FLORA.cz],
    tags: TW_FLORA.tags,
    register: o => {
      TW_FLORA.regs.push(o);
      if (TW_FLORA.space && o && isFinite(o.x) && isFinite(o.z)) {
        TW_FLORA.space.insert(o, o.x, o.z, Math.max(0.5, o.r == null ? 1.4 : o.r));
      }
    },
    err: m => reportErr('flora ' + m),
    eye: () => [camera.position.x, camera.position.y, camera.position.z],
    lod: { hero: 480, mid: 1100, far: 3400, floor: [420, 880] }
  });
}
