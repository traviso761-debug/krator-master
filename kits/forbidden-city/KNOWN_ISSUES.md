# kits/forbidden-city: known issues

- **Proposed, not canon.** That a Forbidden City stands at the Sanctum's foot, its form, every name, the strata and their dates are this plan's proposal (PLAN.md, top and section 9). `LORE.md` 6.19 points here and states none of it as fact.
- **The Sanctum is a stand-in.** `FC.drawSanctum` draws the podium, ministries, stalk, solid, bands, windows, towers and parapet heads from `SANCTUM.plan`, without the target's own drawing (no fillets on the solid, no atria depth, no interiors). The real one is `kits/ancients/targets/sanctum`.
- **The heads are stand-ins.** Faceted busts with closed lids and the rank's metal; the Eternian kit's `etHead` carving is not used yet. Veiled heads are plain white blocks.
- **Massing only.** No interiors, no furniture; PLAN.md section 7 maps room kinds to existing catalogue pieces and lists the new pieces a full build would need.
- **A fork by reading in place.** The star prism and the gate are the Star Arcology's fragments, not copies: a change to `kits/star-arcology/src/40`, `41`, `50` or `52` reaches this page and both must be rebuilt.
- **Flat site.** The page stands on a level plain with two low ridges. Fulcrum is pinned on the scale model (5.1 px 409,621) but no ground is cut and no city stands round the moat.
- **Moats are slit rings.** core/water's still surface takes one simple polygon, so each moat is a ring cut by a 4 cm slit; it does not show.
- **Dark stone reads darker than its swatch.** The Founding and High Court walls take `stone.fortress.block`, whose joints darken the mean; the palette table in PLAN.md is the tint asked for, not a measurement of the render. No environment map on the metals (as on the Star Arcology).
- **The tag count is 761.** Lamps, masts and scaffolds are registered; individual range bays and wall merlons are not.
- **Edits.** The plan takes `{set: {id: {...}}}` deltas for stars; ranges, gates and walls are not editable by delta yet.
- **`AREAS.md` and the sheets are generated.** Run `fc_blueprint.py` after changing the plan; nothing checks that they are current.
