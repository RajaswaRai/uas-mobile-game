extends Area2D
# Pintu keluar TKP. Kalau player berinteraksi lalu memilih kabur, dia
# meninggalkan penyelidikan dan mendapat BAD ENDING.

var player_inside: bool = false


func _ready() -> void:
	if has_node("InteractTooltip"):
		$InteractTooltip.visible = false
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		player_inside = true
		if has_node("InteractTooltip"):
			$InteractTooltip.visible = true


func _on_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		player_inside = false
		if has_node("InteractTooltip"):
			$InteractTooltip.visible = false
		# Kalau player kabur pas lagi ditanya, anggap "Batal".
		DialogueManager.force_resolve_choice(false)


func _unhandled_input(event: InputEvent) -> void:
	if not player_inside or not event.is_action_pressed("interact"):
		return
	if DialogueManager.is_awaiting_choice():
		return
	_try_flee()


func _try_flee() -> void:
	var flee: bool = await DialogueManager.ask(
		"Detektif",
		"Ini pintu keluar. Kalau aku pergi sekarang, kasus ini tak akan pernah terpecahkan... Tinggalkan TKP?",
		"Kabur",
		"Batal"
	)
	if flee:
		SceneFade.goto_scene("res://scenes/BadEndingScreen.tscn")
