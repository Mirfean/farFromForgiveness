extends Node
class_name BattleMoves

func move_minion_path(minion: Ludzik, path: Array):
	for single_move in path:
		move_minion_single(minion, single_move)
	pass
	
func move_minion_single(minion: Ludzik, new_position: Vector2):
	#Tu jakiś twin i poruszanie ludkiem
	minion.global_position = new_position
	Juicee.preset_level_up(minion)
	Juicee.confetti(minion)
	pass
