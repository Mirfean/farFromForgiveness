extends Ludzik
class_name Ludzik_oponent

var side = GLOBAL.SIDES.enemy

func _ready() -> void:
	stats.load_resource(r_stats)
	prepare_eq()
	debug_text.text = "%s/%s" % [stats.hp, stats.max_hp]
