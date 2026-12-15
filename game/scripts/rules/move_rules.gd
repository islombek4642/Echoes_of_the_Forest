class_name MoveRules
extends RefCounted

const WALK_SPEED := 120.0
const COYOTE_TIME := 0.1
const JUMP_BUFFER := 0.12
const DASH_DURATION := 0.15
const DASH_DISTANCE := 180.0
const DASH_COOLDOWN := 0.6
const ATTACK_COOLDOWN := 0.35
const SPECIAL_COOLDOWN := 0.8


static func jump_allowed(on_floor: bool, coyote_left: float, buffer_left: float, air_jumps_used: int, double_jump: bool) -> bool:
	if buffer_left <= 0.0:
		return false
	if on_floor or coyote_left > 0.0:
		return true
	return double_jump and air_jumps_used < 1


static func dash_allowed(owned: bool, cooldown_left: float) -> bool:
	return owned and cooldown_left <= 0.0


static func wall_climb_allowed(owned: bool, on_wall: bool) -> bool:
	return owned and on_wall
