extends Control
class_name SuspectSelectUI

signal suspect_chosen(suspect: Dictionary)

const PORTRAIT_FALLBACK := "res://assets/dialogue/idk.png"

@export var suspects_path: String = "res://data/suspects.json"

@onready var panel: Panel = $CenterContainer/Panel
@onready var content_vbox: VBoxContainer = $CenterContainer/Panel/MarginContainer/VBoxContainer
@onready var list_container: HBoxContainer = $CenterContainer/Panel/MarginContainer/VBoxContainer/ListContainer
@onready var skip_button: Button = $CenterContainer/Panel/MarginContainer/VBoxContainer/SkipToConclusionButton

var suspects: Array = []


func _ready() -> void:
	_load_suspects()
	_build_list()
	_update_panel_size()
	skip_button.pressed.connect(_on_skip_pressed)


# Buat pemain yang sudah pede tanpa perlu menginterogasi siapa-siapa lagi —
# opsi yang butuh bukti belum didapat otomatis tersembunyi di ConclusionForm
# sendiri, jadi tidak ada risiko "menang" tanpa benar-benar menemukan buktinya.
func _on_skip_pressed() -> void:
	SceneFade.goto_scene("res://scenes/ConclusionForm.tscn")


# Panel di-CenterContainer, jadi cukup samakan custom_minimum_size dengan
# kebutuhan konten sebenarnya (lebar & tinggi) - CenterContainer yang
# mengurus posisinya supaya tetap di tengah layar.
func _update_panel_size() -> void:
	await get_tree().process_frame
	var min_size: Vector2 = content_vbox.get_combined_minimum_size()
	var margin_extra := Vector2(32, 32)
	panel.custom_minimum_size = min_size + margin_extra


func _load_suspects() -> void:
	if not FileAccess.file_exists(suspects_path):
		push_error("File suspects tidak ditemukan: %s" % suspects_path)
		return
	var file = FileAccess.open(suspects_path, FileAccess.READ)
	var json_string = file.get_as_text()
	file.close()

	var parsed = JSON.parse_string(json_string)
	if parsed is Array:
		suspects = parsed
	else:
		push_error("Format suspects.json salah, harus berupa Array of Dictionary.")


func _build_list() -> void:
	for child in list_container.get_children():
		child.queue_free()

	for suspect in suspects:
		_add_suspect_card(suspect)


func _add_suspect_card(suspect: Dictionary) -> void:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(150, 210)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	card.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	margin.add_child(vbox)

	var portrait := TextureRect.new()
	portrait.custom_minimum_size = Vector2(0, 90)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.texture = _load_portrait(suspect.get("id", ""))
	vbox.add_child(portrait)

	var name_label := Label.new()
	name_label.text = suspect.get("name", "???")
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.add_theme_font_size_override("font_size", 18)
	vbox.add_child(name_label)

	var desc_label := Label.new()
	desc_label.text = suspect.get("description", "")
	desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	desc_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc_label.add_theme_font_size_override("font_size", 11)
	vbox.add_child(desc_label)

	# Tombol transparan menutupi seluruh kartu supaya kartunya bisa
	# diketuk di mana saja, bukan cuma di satu tombol kecil.
	var button := Button.new()
	button.flat = true
	button.text = ""
	button.pressed.connect(func(): suspect_chosen.emit(suspect))
	card.add_child(button)

	list_container.add_child(card)


func _load_portrait(suspect_id: String) -> Texture2D:
	# Nama file bisa huruf kecil ("rina.png") atau kapital ("Rudi.png").
	var cap: String = suspect_id.substr(0, 1).to_upper() + suspect_id.substr(1)
	var candidates: Array[String] = [suspect_id + ".png", cap + ".png"]
	for candidate in candidates:
		var path: String = "res://assets/suspects/" + candidate
		if ResourceLoader.exists(path):
			var tex = load(path)
			if tex is Texture2D:
				return tex
	return load(PORTRAIT_FALLBACK)
