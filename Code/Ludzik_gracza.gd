extends Ludzik
class_name Ludzik_gracza

var side = GLOBAL.SIDES.allies

func _ready() -> void:
	stats.load_resource(r_stats)
	prepare_eq()
	debug_text.text = "%s/%s" % [stats.hp, stats.max_hp]
	#TODO DODAĆ STARTOWĄ WARTOŚĆ
			

	
