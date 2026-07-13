extends "res://scripts/npc_base.gd"

func define_interaction_steps() -> Array[Callable]:
	return [
		func(): step_dialogue(1),
		func(): step_dialogue(0),
		func(): step_quest(),
	]

func test():
	print("Step test")
	# to move index of interaction steps by one
	next_step()
