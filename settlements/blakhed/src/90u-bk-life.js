/* ================================================================= BLAKHED — SIMULATION CLOCK & STATE HOST (`BK_LIFE`)
   [G data] Pure simulation stepper for `src/78-bk-sim.js` (`BK_SIM`): steps `KCLOCK` and `SIM` on `FRAME_HOOKS`, maintaining
   live citizen schedules, Market Truce enforcement, Double Meeting tallies, and dugout/barrow ice-keeping with ZERO stand-in
   box-person or box-fauna meshes in the 3D scene. */

var BK_LIFE = { on: false, reason: 'not started' };

function bkStartLife() {
  if (typeof SIM === 'undefined' || typeof BK_SIM === 'undefined' || typeof KCLOCK === 'undefined' || !BK_PLAN) {
    BK_LIFE = { on: false, reason: 'missing SIM, BK_SIM, KCLOCK or BK_PLAN' };
    return BK_LIFE;
  }
  const D0 = (x, d) => x == null ? d : x;

  const clock = KCLOCK.make({ hour: SKY.hour, day: SKY.day, running: false, scale: 1 });
  BK_SIM.declare(clock, { plan: BK_PLAN, rings: BK_RINGS, seed: 44178 });

  const actors = SIM.all('actor');
  let lastMin = SIM.minute();
  const O = { on: true, clock, sim: BK_SIM, standinMeshes: 0, shown: 0, moving: 0, indoors: 0, inTruce: 0, steps: 0 };

  function tallyPoses() {
    let outdoors = 0, moving = 0, indoors = 0, inTruce = 0;
    const tSim = SIM.time();
    for (let i = 0; i < actors.length; i++) {
      const a = actors[i], p = SIM.pose(a, tSim);
      if (!p) continue;
      if (p.hidden) { indoors++; continue; }
      outdoors++;
      if (a.task && tSim < a.task.arrive) moving++;
      if (BK_SIM.inTruce(p.x, p.z)) inTruce++;
    }
    O.shown = outdoors;
    O.moving = moving;
    O.indoors = indoors;
    O.inTruce = inTruce;
  }

  function stepSim(dtReal) {
    clock.step(dtReal);
    const mNow = clock.day * 1440 + Math.floor(clock.hour * 60);
    if (mNow < lastMin || mNow - lastMin > 180) {
      SIM.jump();
      lastMin = mNow;
      return;
    }
    let guard = 0;
    while (lastMin < mNow && guard < 30) {
      lastMin++;
      SIM.step();
      O.steps++;
      guard++;
    }
  }

  O.run = function (minutes) {
    for (let i = 0; i < minutes; i++) {
      const m = clock.day * 1440 + Math.floor(clock.hour * 60) + 1;
      clock.day = Math.floor(m / 1440);
      clock.hour = (m % 1440 + 0.5) / 60;
      clock.t += 3;
      SIM.step();
      O.steps++;
    }
    lastMin = clock.day * 1440 + Math.floor(clock.hour * 60);
    tallyPoses();
    O.syncSummary();
    return window._bkSim;
  };

  O.syncSummary = function () {
    const E = SIM.econ(BK_SIM.S);
    const pool = SIM.happinessPool ? SIM.happinessPool(null) : null;
    window._bkSim = {
      on: true,
      actors: actors.length,
      places: SIM.order.place.length,
      standinMeshes: 0,
      shown: O.shown,
      moving: O.moving,
      indoors: O.indoors,
      inTruce: O.inTruce,
      truceEvents: BK_SIM.truceEvents.length,
      truceChecked: BK_SIM.truceChecked,
      meetings: BK_SIM.meetings.length,
      doubleHall: BK_SIM.doubleHall,
      happy: pool && pool.all && pool.all.mean != null ? +pool.all.mean.toFixed(1) : 0,
      kept: E ? E.kept : {},
      problems: BK_SIM.problems.concat(SIM.check())
    };
  };

  tallyPoses();
  O.syncSummary();
  FRAME_HOOKS.push(dt => {
    const dtClamped = Math.max(0, Math.min(0.1, D0(dt, 0.016)));
    if (clock.running) {
      stepSim(dtClamped);
      tallyPoses();
      O.syncSummary();
    }
  });

  BK_LIFE = O;
  return O;
}
