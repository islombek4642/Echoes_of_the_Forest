class_name WorldGraph
extends RefCounted

const SAVE_POINTS := ["g01", "g04", "g07", "c03", "c07", "n02", "n06", "h02"]
const SHARDS := [
	"shard_g02", "shard_g05", "shard_c04", "shard_c05",
	"shard_n03", "shard_n04", "shard_h01", "shard_h03",
]

const ROOMS := {
	"g01": {"name": "Boshlanish", "region": "grove", "east": "g02", "west": ""},
	"g02": {"name": "Yo‘lak", "region": "grove", "west": "g01", "east": "g03"},
	"g03": {"name": "O‘rmon cheti", "region": "grove", "west": "g02", "east": "g04"},
	"g04": {"name": "Birinchi ziyoratgoh", "region": "grove", "west": "g03", "east": "g05"},
	"g05": {"name": "Balandlik", "region": "grove", "west": "g04", "east": "g06"},
	"g06": {"name": "Ildiz qo‘riqchisi", "region": "grove", "west": "g05", "east": "g07"},
	"g07": {"name": "Qo‘riqchi zali", "region": "grove", "west": "g06", "east": "c01"},
	"c01": {"name": "G‘or og‘zi", "region": "caves", "west": "g07", "east": "c02"},
	"c02": {"name": "Tor yo‘lak", "region": "caves", "west": "c01", "east": "c03"},
	"c03": {"name": "Dash ziyoratgohi", "region": "caves", "west": "c02", "east": "c04"},
	"c04": {"name": "Uzilish", "region": "caves", "west": "c03", "east": "c05"},
	"c05": {"name": "Spor xonasi", "region": "caves", "west": "c04", "east": "c06"},
	"c06": {"name": "Aks-sado", "region": "caves", "west": "c05", "east": "c07"},
	"c07": {"name": "G‘or chiqishi", "region": "caves", "west": "c06", "east": "n01"},
	"n01": {"name": "Soyabon etagi", "region": "canopy", "west": "c07", "east": "n02"},
	"n02": {"name": "Tirmanish ziyoratgohi", "region": "canopy", "west": "n01", "east": "n03"},
	"n03": {"name": "Shaxta", "region": "canopy", "west": "n02", "east": "n04"},
	"n04": {"name": "Barglar", "region": "canopy", "west": "n03", "east": "n05"},
	"n05": {"name": "Shox qirol", "region": "canopy", "west": "n04", "east": "n06"},
	"n06": {"name": "Soyabon chiqishi", "region": "canopy", "west": "n05", "east": "h01"},
	"h01": {"name": "Yurak yo‘lagi", "region": "heart", "west": "n06", "east": "h02"},
	"h02": {"name": "Hujum ziyoratgohi", "region": "heart", "west": "h01", "east": "h03"},
	"h03": {"name": "To‘rtinchi yozuv", "region": "heart", "west": "h02", "east": "h04"},
	"h04": {"name": "Tanlov", "region": "heart", "west": "h03", "east": "h05"},
	"h05": {"name": "O‘rmon yuragi", "region": "heart", "west": "h04", "east": ""},
}

const DOOR_REQUIREMENTS := {
	"g06:east": {"boss": "root_warden"},
	"c06:east": {"boss": "echo"},
	"n05:east": {"boss": "branch_king"},
	"h03:east": {"lore": ["lore_1", "lore_2", "lore_3", "lore_4"]},
	"h04:east": {"ending_set": true},
}

const INTERNAL_GATES := {
	"c04": {"ability": "dash"},
	"n03": {"ability": "wall_climb"},
}


static func ids() -> Array:
	return ROOMS.keys()


static func neighbor(from_id: String, direction: String) -> String:
	var room: Dictionary = ROOMS.get(from_id, {})
	return str(room.get(direction, ""))


static func requirement(from_id: String, direction: String) -> Dictionary:
	return DOOR_REQUIREMENTS.get(from_id + ":" + direction, {})


static func internal_gate(room_id: String) -> Dictionary:
	return INTERNAL_GATES.get(room_id, {})


static func shard_gate(shard_id: String) -> Dictionary:
	if shard_id == "shard_g05":
		return {"ability": "double_jump"}
	return {}


static func display_name(room_id: String) -> String:
	var room: Dictionary = ROOMS.get(room_id, {})
	return str(room.get("name", room_id))


static func region_of(room_id: String) -> String:
	var room: Dictionary = ROOMS.get(room_id, {})
	return str(room.get("region", "grove"))
