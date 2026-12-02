# Schedule, lighting and life

## One clock
`DAY` seconds per 24 h (48 for testing, 120 for viewing). `hourNow(now)` from a start hour plus pause/offset state; expose `setHour(h)`, a range slider, a pause button, and show HH:MM in the HUD. Test at fixed hours (`clockPaused=true; setHour(11)`).

Schedule curves (hour → 0..1) built from smoothstep: `nightF` (dusk→dawn), `windowF` (17:30–19:00 up, 22:00–24:00 down), venue curves (`showF` 08–22, `concertF` 17–22, `arenaLightF` 17–23), `closedF` for gates (22:00–06:00). Every light, crowd, door and vehicle reads one curve; changing hours is then a constant.

## Sun, sky, shadows
- Sun direction from hour: elevation `sin(π·f)·Emax` (a low red sun peaks ~35°), azimuth sweeping 180° across the day; tune the azimuth offset so the reference painting's hour puts the sun where the painting has it.
- One DirectionalLight with a 4096² orthographic shadow camera (±260) that **follows the view target**; `castShadow` off below the horizon; bias −0.0006 / normalBias 1.2. Everything opaque casts and receives; terrain receives.
- Colour: warm but not saturated (HSL ~0.045/0.55), intensity ∝ elevation; ambient/hemisphere/sky brightness/fog colour all follow the day factor; a faint blue moon light at night.
- Sun as three sprites at camera + dir·2300: painted disc (gradient, swirls, limb darkening, rim spikes), additive corona that strengthens near the horizon, slow-rotating rays. Hide below the horizon.

## Scheduled lighting
- **Glow layer** points carry a `sched` attribute (0 always, 1 night-boosted, 2 venue hours, 3 windows, 4 concert) and the shader reads an `hour` uniform.
- **Windows**: instanced window strips with a per-instance lit/unlit colour and an emissive driven by `windowF`; hook `totalEmissiveRadiance *= vColor.r` so only lit instances glow. Doors never glow.
- Venue floods = a few PointLights on curves; braziers = cone flames + one warm point light; klieg beams = additive cones with a vertex-colour fade from the apex (sweep sky or forest); gate spotlights = SpotLight + visible cone. Keep total dynamic lights under ~20.
- Gates: two side masses + lintel + interior facing + a ribbed door that slides down from the lintel on `closedF`.

## Life
- **Pedestrians**: instanced body+head; walkable = paved/plaza pixels of the visible ground canvas (exclude venue floors); probe ahead, turn through candidate headings, reverse if boxed in; door visits from a registered door list; special states for stairs (parametric climb), elevators (shared cabin timeline, board during dwells), balconies.
- **Soldiers**: squads of 12 in 3×4 formation behind a leader that navigates like a pedestrian with longer look-ahead; sentries on wall walks facing outward with a slow scan.
- **Crowds**: seats precomputed on tiers; visible count = curve(hour) × slow fluctuation; staggered by seat index so they fill/empty gradually. Fighters/band hidden outside show hours.
- **Vehicles**: per-leg CatmullRom curves with eased parameter and dwell; VTOL descents onto pads; hangar approaches horizontal; yaw from horizontal tangent, pitch capped, bank from turn rate (never `lookAt`). **Sweep every route** against all geometry (instanced included, transparent excluded).
- **Timed events**: derive state from hour (departing / away / arriving / parked), not from timers.

## A shared simulation layer (core/simulation, first used by Mungo, Oct 2026)
- **Decisions step, motion is a pure function of time.** `SIM.step()` once per simulated minute picks each actor's next
  activity and place from its role's 24-hour schedule and the places' slots, and bakes the legs (walk, ride, drive,
  boat) of the trip; `SIM.pose(actor, t)` is then a pure function of motion time, so a jump, a replay or a Godot port
  gives the same positions. No runtime avoidance nudges what a port cannot replay.
- **One world clock with two axes:** motion time `t` always runs; the world hour runs only when the viewer runs it
  (held by default in preview pages, a 72-minute day when running). Trips finish while the hour is held.
- **Groups are events:** a caravan or a band of riders is an event (`every`, `window`, `from`/`to` ports, units of
  roles) that arrives together, splits to each member's schedule, and leaves together by another port.
- **Audit it:** `SIM.audit()` (unknown activities, hourly capacity shortfalls, places the reference point cannot reach)
  and `SIM.census()` belong in the verifier. A role whose `homes` exist nowhere makes homeless actors: sort roles by
  how many home kinds they accept before handing out beds.
- **Headless SwiftShader is too slow to watch a trip** (a 2-million-triangle world renders a frame every few seconds).
  Give long-running behaviours a debug stepper that advances only that system in simulated time (`_life.simBuggies(sec)`)
  and returns the state changes; assert on those instead of waiting for frames.
- Real-time timers are fine for ambient traffic in a world whose clock is held (Locus's buggy trips run on seconds, so
  they happen while the hour is still); scheduled work belongs on the world hour.

## Embodied economy, households, seasonal silent moots and vehicle headway (`5ad`, Nov 2026)
- **Zero-residual books & physical container budgets:** Every good, currency and tool carries `unit_kg`, `density_kg_m3` and a 1:1 3D prop (`KratorItemCatalog`). Depleting imported buffers under blockade must stall downstream crafts to `0.00` (`0.00000` goods & money ledger residual). Seal indoor storage (`StoredContents.visible = false`) for zero draw cost and reveal physical items on open stalls, cart beds, barter slabs or inspection (`overflow_places == 0`).
- **Zero placeholder box NPCs or ground sleepers:** Keep fallback stickman/box `MultiMesh`es permanently hidden (`visible = false`, `visible_instance_count = 0`); wire real `peoples.json` cultural & caravaneer tiers across rigged crowd slots, lazy-spawn seasonal traders (e.g. Vernal/Autumn Equinox *Silent Moot* Sasquatch: pitched hide lodges + quartz cairn offers when active vs bare lodge frames off-season), gate random `SOCIALIZE` visits to seasonal pavilions off-season, and ensure 100% of arrived visible sleepers rest on 3D mattresses (`off_bed_sleepers == 0`) with explicit `rent_beds` across inns/taverns/bunkhouses.
- **Households & symmetric social ties (`Phases A–C`):** Group citizens into typed households (`nuclear`, `extended`, `atelier`, `confraternity`, `garrison`, `bunkhouse`) with `0` unguarded children, symmetric bounded ties (`<= 14` per citizen, `sym_err == 0`), side-by-side kin walking/errand sharing, clickable `HOUSEHOLD & TIES` Status pills, and `[Share Chai]` / `[Vouch]` / `[Family & Gossip]` dialogue actions whose disposition shifts ripple across kin and friends.
- **Split-axle carts, rigged draft beasts & sequential invariant headway:** Ground-plant split `WheelAxle` pivots (`d_angle = d_dist / radius`), pitch chassis to road grade, snap Y onto bridge decks as well as terrain, hitch shared `Node.duplicate()` `fauna_rigged.glb` draft beasts (`yak`, `mule`, `donkey`, `bactrian-camel`), stagger departing convoy `lead_d = lerp(min_lead, vtot, vu)` so trailing wagons never pile up at `u = 0`, assign disjoint depot lanes, and place vehicles **sequentially (`0..N-1`)** against all `0..b-1` and building centres (`>= 4.6 m`) with a road-aligned fallback scan (`min_veh_sep >= 4.8 m`, `bldg_clips == 0`).

