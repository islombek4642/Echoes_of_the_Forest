class_name BossBrain
extends RefCounted


static func phase(health: int, max_health: int) -> int:
	if health * 2 <= max_health:
		return 2
	return 1
