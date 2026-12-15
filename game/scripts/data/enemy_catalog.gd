class_name EnemyCatalog
extends RefCounted

const ENEMY_IDS := [
	"qovoq",
	"ninachi",
	"ildiz_tish",
	"spor",
	"shoxchi",
	"barg",
	"qoriqchi",
	"aks_soya",
]

const BOSSES := {
	"root_warden": {"room": "g06", "max_health": 10, "name": "Ildiz qo‘riqchisi"},
	"echo": {"room": "c06", "max_health": 12, "name": "Aks-sado"},
	"branch_king": {"room": "n05", "max_health": 14, "name": "Shox qirol"},
	"forest_heart": {"room": "h05", "max_health": 16, "name": "O‘rmon yuragi"},
}


static func enemies() -> Array:
	return ENEMY_IDS.duplicate()


static func bosses() -> Dictionary:
	return BOSSES.duplicate(true)
