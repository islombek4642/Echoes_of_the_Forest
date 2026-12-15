class_name CombatRules
extends RefCounted

const HURT_IFRAMES := 0.7


static func apply_player_damage(health: int, iframes_left: float, damage: int) -> Dictionary:
	if iframes_left > 0.0:
		return {
			"health": health,
			"iframes_left": iframes_left,
		}
	return {
		"health": maxi(0, health - damage),
		"iframes_left": HURT_IFRAMES,
	}


static func attack_damage(kind: String, target_id: String, window_open: bool) -> int:
	if target_id == "qoriqchi":
		return 2 if kind == "special" else 0
	if target_id == "forest_heart":
		if kind == "special" and window_open:
			return 2
		return 0
	if kind == "special":
		return 2
	if kind == "normal":
		return 1
	return 0
