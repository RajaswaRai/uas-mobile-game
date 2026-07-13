extends Area2D
class_name EvidenceItem

@export var evidence_id: String = ""

var player_inside: bool = false
var showing_message: bool = false
var examined: bool = false


func _ready() -> void:
	if has_node("InteractTooltip"):
		$InteractTooltip.visible = false
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		player_inside = true
		if has_node("InteractTooltip") and not examined:
			$InteractTooltip.visible = true


func _on_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		player_inside = false
		if has_node("InteractTooltip"):
			$InteractTooltip.visible = false
		if showing_message:
			DialogueManager.hide_dialogue()
			showing_message = false
		# Kalau pemain kabur pas lagi ditanya "ambil sebagai bukti?", anggap
		# jawabannya "Tidak" supaya prompt-nya tidak nyangkut selamanya.
		DialogueManager.force_resolve_choice(false)


func _unhandled_input(event: InputEvent) -> void:
	if not player_inside or not event.is_action_pressed("interact"):
		return

	if DialogueManager.is_awaiting_choice():
		return

	if showing_message:
		DialogueManager.hide_dialogue()
		showing_message = false
	else:
		_examine()


func _examine() -> void:
	var data: Dictionary = EvidenceManager.evidence_database.get(evidence_id, {})
	var name_text: String = data.get("name", evidence_id)

	if examined:
		DialogueManager.show_message(name_text, "Kamu sudah mengambil ini sebagai bukti.")
		showing_message = true
		return

	var take_it: bool = await DialogueManager.ask("Detektif", "Kau menemukan %s. Ambil sebagai bukti?" % name_text, "Ambil", "Tidak")

	if take_it and not examined:
		examined = true
		EvidenceManager.collect_evidence(evidence_id)
		modulate = Color(0.55, 0.55, 0.55, 1.0)
		if has_node("InteractTooltip"):
			$InteractTooltip.visible = false
