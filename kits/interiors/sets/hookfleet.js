/* ======================== Interior set: Hookfleet & Port Mira ========================
   Port Mira 50-km Maritime Truce Zone & Hookfleet salvage/harbour halls:
   Admiralty Prize-Court & Truce Charter Hall, Pharos Optical Semaphore
   Signal-House, Salvage-Claim Chart Loft, Coopered Ranjrum Dockside
   Taproom, Shipwright Caulker's Oakum Shed, Cupronickel Salvage Barracks,
   and Truce Factor's Residence — furnished from the 10 bespoke Hookfleet
   catalog pieces + Islander/Iziz/Post-Apoc harbour fallbacks.
   ====================================================================== */
(function (IX) {
  'use strict';
  const SH = IX.sets.shape, rect = SH.rect, circle = SH.circle;
  const POOR = 0.34, MID = 0.58, RICH = 0.86, CIVIC = 0.80;
  const SF = ['single-family dwelling'], MF = ['multi-family dwelling'];
  if (!IX.CULTURE_FAMILY.hookfleet) IX.CULTURE_FAMILY.hookfleet = ['islander', 'iziz', 'post-apoc', 'generic', 'scrap'];

  const L = [];
  const add = function (it) { it.culture = 'hookfleet'; L.push(it); return it; };

  const hfBody = (id, w, d, n, program, o) => {
    o = o || {};
    const cx = o.cx || 0, cz = o.cz || 0, sh = o.sh || 3.3;
    return {
      id: id, poly: rect(w, d, cx, cz), y: o.G == null ? 0.45 : o.G,
      levels: Array.from({ length: n }, () => ({ h: sh })), wall: o.wall || 0.28, roof: o.roof || 'gable',
      doors: o.doors || [{ at: [cx + (o.doorX || 0), cz + d / 2], w: o.doorW || 1.4 }],
      program: program
    };
  };

  add({ key: 'hf-truce-prize-court', name: 'Port Mira 50-km Truce Prize-Court & Charter Hall', wealth: RICH, types: ['civic'], residence: false, lot: [24.0, 18.0],
    bodies: [hfBody('court_hall', 16.8, 11.4, 2, [['hf_prize_court', 'hf_chart_house'], ['hf_prize_court', 'study']], { G: 0.6, sh: 3.8, doorW: 1.8 })],
    note: 'Port Mira neutral maritime court displaying the 50-km Truce Charter lectern, brass-bound salvage-claim chart tables, prize-court benches and binnacle lamps' });

  add({ key: 'hf-pharos-signal-station', name: 'Pharos Optical Semaphore & Harbour Chain Watchhouse', wealth: CIVIC, types: ['infrastructure', 'civic'], residence: false, lot: [16.0, 16.0],
    bodies: [{ id: 'pharos_oct', poly: circle(5.8, 8), y: 0.8, levels: [{ h: 3.6 }, { h: 3.5 }], wall: 0.32, roof: 'flat',
      doors: [{ at: [0, +(5.8 * Math.cos(Math.PI / 8)).toFixed(3)], w: 1.4 }],
      program: [['hf_chart_house'], ['hf_chart_house']] }],
    note: 'octagonal Pharos semaphore watchhouse equipped with signal-flag code-desks, gill-safe curved navigator chairs and brass binnacle pedestals' });

  add({ key: 'hf-ranjrum-taproom', name: 'Dockside Coopered Ranjrum Taproom & Pilot Inn', wealth: MID, types: ['tavern'].concat(MF), units: 2, lot: [19.0, 15.0],
    bodies: [hfBody('taproom', 13.2, 9.4, 2, [['hf_ranjrum_taproom', 'kitchen'], ['hf_factor_home', 'hf_salvage_barracks']], { G: 0.4, sh: 3.3, doorW: 1.5 })],
    note: 'waterfront pilot tavern with coopered Ranjrum tap-rack bar on the quay floor and salvaged porthole berths above' });

  add({ key: 'hf-salvage-claim-office', name: 'Hookfleet Wreck-Salvage Registry & Chart House', wealth: RICH, types: ['market/shop', 'civic'], residence: false, lot: [17.0, 14.0],
    bodies: [hfBody('registry', 11.6, 8.6, 1, ['hf_chart_house', 'hf_prize_court'], { G: 0.5, sh: 3.5, doorW: 1.45 })],
    note: 'brass-bound salvage-claim registry where tug captains log pre-Cataclysm hull recoveries on cupronickel lockers and chart tables' });

  add({ key: 'hf-caulkers-oakum-loft', name: 'Careening Quay Caulker\'s Oakum & Pitch Shed', wealth: POOR, types: ['industry'], residence: false, lot: [16.0, 13.0],
    bodies: [hfBody('oakum_shed', 10.4, 7.6, 1, ['hf_caulker_loft', 'store'], { G: 0.35, sh: 3.2, doorW: 1.5 })],
    note: 'tar-scented shipwright loft furnished with oakum-spinning benches, pitch kettles and watertight cupronickel lockers' });

  add({ key: 'hf-salvage-crew-barracks', name: 'Salvage-Tug Crew Porthole Barracks', wealth: MID, types: MF, units: 2, lot: [18.0, 13.6],
    bodies: [
      hfBody('west_berth', 7.4, 7.8, 1, ['hf_factor_home'], { cx: -3.9, G: 0.45, sh: 3.1 }),
      hfBody('east_berth', 7.4, 7.8, 1, ['hf_salvage_barracks', 'kitchen'], { cx: 3.9, G: 0.45, sh: 3.1 })
    ],
    note: 'Hookfleet tug-crew quarters fitted with double-tier Ancient submarine porthole bunks and dogged cupronickel sea-lockers' });

  add({ key: 'hf-factor-residence', name: 'Port Mira Truce-Factor\'s House', wealth: RICH, types: SF, lot: [16.4, 15.2],
    bodies: [hfBody('factor_house', 10.2, 8.6, 2, [['hf_chart_house', 'kitchen'], ['hf_factor_home', 'bedroom']], { G: 0.55, sh: 3.3, doorW: 1.4 })],
    note: 'two-storey harbour factor and Tethyan pilot residence with gill-safe ergonomic chairs, brass binnacle lamps and cupronickel chests' });

  IX.sets.add({
    set: 'hookfleet',
    title: 'Hookfleet & Port Mira: 50-km Truce Courts, Pharos Signal Stations & Salvage Quays',
    culture: 'hookfleet',
    items: L
  });
})(KratorInteriors);
