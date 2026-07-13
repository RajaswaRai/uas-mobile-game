extends Control
class_name CaseFileUI

signal evidence_selected(evidence_id: String)

const ICON_FALLBACK := "res://assets/dialogue/idk.png"

@onready var panel: Panel = $Panel
@onready var content_vbox: VBoxContainer = $Panel/MarginContainer/VBoxContainer
@onready var header_label: Label = $Panel/MarginContainer/VBoxContainer/HeaderLabel
@onready var close_button: Button = $Panel/MarginContainer/VBoxContainer/CloseButton

@onready var list_scroll: ScrollContainer = $Panel/MarginContainer/VBoxContainer/ScrollContainer
@onready var list_container: VBoxContainer = $Panel/MarginContainer/VBoxContainer/ScrollContainer/EvidenceListContainer

@onready var carousel: VBoxContainer = $Panel/MarginContainer/VBoxContainer/Carousel
@onready var prev_button: Button = $Panel/MarginContainer/VBoxContainer/Carousel/CarouselRow/PrevButton
@onready var next_button: Button = $Panel/MarginContainer/VBoxContainer/Carousel/CarouselRow/NextButton
@onready var card_icon: TextureRect = $Panel/MarginContainer/VBoxContainer/Carousel/CarouselRow/Card/CardMargin/CardVBox/IconRect
@onready var card_name_label: Label = $Panel/MarginContainer/VBoxContainer/Carousel/CarouselRow/Card/CardMargin/CardVBox/NameLabel
@onready var card_desc_label: Label = $Panel/MarginContainer/VBoxContainer/Carousel/CarouselRow/Card/CardMargin/CardVBox/DescLabel
@onready var card_inspect_button: Button = $Panel/MarginContainer/VBoxContainer/Carousel/CarouselRow/Card/CardMargin/CardVBox/InspectButton
@onready var page_label: Label = $Panel/MarginContainer/VBoxContainer/Carousel/PageLabel
@onready var present_button: Button = $Panel/MarginContainer/VBoxContainer/Carousel/PresentButton

@onready var inspect_panel: Control = $InspectPanel
@onready var inspect_text: RichTextLabel = $InspectPanel/Panel/MarginContainer/VBoxContainer/ScrollContainer/InspectText
@onready var inspect_close_button: Button = $InspectPanel/Panel/MarginContainer/VBoxContainer/InspectCloseButton

var mode: String = "view"   # "view" (Day 1, cuma lihat) atau "select" (Day 2, pilih buat present)
var carousel_evidence: Array = []
var carousel_index: int = 0


func _ready() -> void:
	hide()
	inspect_panel.hide()
	close_button.pressed.connect(_on_close_pressed)
	prev_button.pressed.connect(_on_prev_pressed)
	next_button.pressed.connect(_on_next_pressed)
	present_button.pressed.connect(_on_present_pressed)
	card_inspect_button.pressed.connect(_on_card_inspect_pressed)
	inspect_close_button.pressed.connect(_on_inspect_close_pressed)


func open(p_mode: String = "view") -> void:
	mode = p_mode
	header_label.text = "Berkas Bukti" if mode == "view" else "Pilih Bukti untuk Ditunjukkan"
	inspect_panel.hide()

	if mode == "select":
		list_scroll.hide()
		carousel.show()
		_refresh_carousel()
	else:
		carousel.hide()
		list_scroll.show()
		_refresh_list()

	show()


func close() -> void:
	hide()


# =========================================================
# --- Catatan/log detail bukti (dipakai kedua mode) ---
# =========================================================
func _open_inspect(data: Dictionary) -> void:
	var log_text: String = data.get("log", "")
	if log_text == "":
		log_text = "(Tidak ada catatan tambahan untuk bukti ini.)"
	inspect_text.text = log_text
	inspect_panel.show()


func _on_inspect_close_pressed() -> void:
	inspect_panel.hide()


func _on_card_inspect_pressed() -> void:
	if carousel_evidence.is_empty():
		return
	_open_inspect(carousel_evidence[carousel_index])


# =========================================================
# --- Mode "view": daftar biasa (dipakai di Day 1) ---
# =========================================================
func _refresh_list() -> void:
	for child in list_container.get_children():
		child.queue_free()

	var evidences: Array = EvidenceManager.get_collected_evidence()
	if evidences.is_empty():
		var empty_label := Label.new()
		empty_label.text = "Belum ada bukti yang dikumpulkan."
		list_container.add_child(empty_label)
		return

	for data in evidences:
		_add_list_entry(data)


func _add_list_entry(data: Dictionary) -> void:
	var entry := VBoxContainer.new()
	entry.add_theme_constant_override("separation", 4)

	var title_label := Label.new()
	title_label.text = data.get("name", "")
	title_label.add_theme_font_size_override("font_size", 16)
	entry.add_child(title_label)

	var desc_label := Label.new()
	desc_label.text = data.get("description", "")
	desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	entry.add_child(desc_label)

	if data.get("log", "") != "":
		var inspect_button := Button.new()
		inspect_button.text = "🔍 Inspect"
		inspect_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		inspect_button.pressed.connect(_open_inspect.bind(data))
		entry.add_child(inspect_button)

	var separator := HSeparator.new()
	entry.add_child(separator)

	list_container.add_child(entry)


# =========================================================
# --- Mode "select": carousel ala "Present Evidence" ---
# =========================================================
func _refresh_carousel() -> void:
	carousel_evidence = EvidenceManager.get_collected_evidence()
	carousel_index = 0
	_show_carousel_card()


func _show_carousel_card() -> void:
	if carousel_evidence.is_empty():
		card_name_label.text = "Belum ada bukti"
		card_desc_label.text = "Kumpulkan bukti dulu di TKP sebelum bisa ditunjukkan."
		card_icon.texture = load(ICON_FALLBACK)
		card_inspect_button.hide()
		page_label.text = "0/0"
		prev_button.disabled = true
		next_button.disabled = true
		present_button.disabled = true
		_update_panel_size()
		return

	var data: Dictionary = carousel_evidence[carousel_index]
	card_name_label.text = data.get("name", "")
	card_desc_label.text = data.get("description", "")
	card_icon.texture = _load_evidence_icon(data.get("id", ""))
	card_inspect_button.visible = data.get("log", "") != ""
	page_label.text = "%d/%d" % [carousel_index + 1, carousel_evidence.size()]

	prev_button.disabled = carousel_index <= 0
	next_button.disabled = carousel_index >= carousel_evidence.size() - 1
	present_button.disabled = false

	_update_panel_size()


func _load_evidence_icon(evidence_id: String) -> Texture2D:
	var texture_path := "res://assets/evidence/%s.png" % evidence_id
	if ResourceLoader.exists(texture_path):
		return load(texture_path)
	return load(ICON_FALLBACK)


func _on_prev_pressed() -> void:
	if carousel_index > 0:
		carousel_index -= 1
		_show_carousel_card()


func _on_next_pressed() -> void:
	if carousel_index < carousel_evidence.size() - 1:
		carousel_index += 1
		_show_carousel_card()


func _on_present_pressed() -> void:
	if carousel_evidence.is_empty():
		return
	var data: Dictionary = carousel_evidence[carousel_index]
	evidence_selected.emit(data.get("id", ""))
	close()


func _on_close_pressed() -> void:
	close()


# Panel di-anchor ke tengah layar (anchor kiri==kanan==0.5, atas==bawah==0.5).
# Samakan ukurannya dengan kebutuhan konten sebenarnya supaya teks tidak
# meluber, sambil tetap simetris di tengah.
func _update_panel_size() -> void:
	await get_tree().process_frame
	var min_size: Vector2 = content_vbox.get_combined_minimum_size()
	var target_size := Vector2(
		max(min_size.x + 32.0, 340.0),
		max(min_size.y + 32.0, 260.0)
	)
	var half := target_size / 2.0
	panel.offset_left = -half.x
	panel.offset_right = half.x
	panel.offset_top = -half.y
	panel.offset_bottom = half.y
