extends Area2D
class_name CctvCamera

# Kamera CCTV cuma monolog, TIDAK langsung memberi bukti "cctv_lobby" —
# rekamannya baru bisa didapat lewat Toni (lihat scripts/npc/toni_interact.gd).

var player_inside: bool = false
var showing_message: bool = false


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
		if showing_message:
			DialogueManager.hide_dialogue()
			showing_message = false


func _unhandled_input(event: InputEvent) -> void:
	if not player_inside or not event.is_action_pressed("interact"):
		return

	if showing_message:
		DialogueManager.hide_dialogue()
		showing_message = false
	else:
		_examine()


func _examine() -> void:
	EvidenceManager.set_flag("cctv_examined")

	var text: String
	if EvidenceManager.has_evidence("cctv_lobby"):
		text = "Kamera CCTV lobi. Rekamannya sudah aku minta ke Toni."
	else:
		text = "Ini kamera CCTV yang mengarah ke lobi. Rekamannya pasti tersimpan di sistem, tapi aku butuh izin dari orang yang berwenang buat mengaksesnya — mungkin Toni tahu caranya."

	DialogueManager.show_message("Detektif", text)
	showing_message = true
