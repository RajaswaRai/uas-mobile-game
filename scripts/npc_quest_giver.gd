extends "res://scripts/npc_base.gd"

# rename file sesuai scene npc
# load script ini pada duplikat scene NPCBase

func define_interaction_steps() -> Array[Callable]:
	return [
		func(): step_dialogue(0),   # ngomong dulu (dialogue_index 0)
		func(): step_quest(),       # baru buka menu quest
	]
