extends RefCounted
## HOW HIGH A WALKER STANDS OVER THE LAND ITSELF: on the lumps, banks and tussock feet the near ground (krator/near_ground.gd) draws within some fifty metres
## of the eye and the land's own height, its collision included, has not got. Whoever puts feet on the ground adds it (krator/player_avatar.gd,
## krator/hero/hero_stand_in.gd); 0 where no near ground is drawn, on a bridge, a floor or a rock.

static var ask := Callable()      # (x, z) of the local frame -> metres; the near ground's own while it is drawn


static func at(x: float, z: float) -> float:
	return float(ask.call(x, z)) if ask.is_valid() else 0.0
