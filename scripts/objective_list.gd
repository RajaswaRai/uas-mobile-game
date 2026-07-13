extends Control
class_name ObjectiveList

@onready var vbox: VBoxContainer = $Panel/MarginContainer/VBoxContainer
@onready var list_container: VBoxContainer = $Panel/MarginContainer/VBoxContainer/ListContainer
@onready var separator: HSeparator = $Panel/MarginContainer/VBoxContainer/HSeparator
@onready var collapse_button: Button = $Panel/MarginContainer/VBoxContainer/HeaderContainer/CollapseButton

var entries: Dictionary = {}   # quest_id -> Label
var collapsed: bool = false


func _ready() -> void:
	QuestManager.quest_accepted.connect(_on_quest_accepted)
	QuestManager.quest_progress_updated.connect(_on_quest_progress_updated)
	QuestManager.quest_completed.connect(_on_quest_completed)
	collapse_button.pressed.connect(_on_collapse_pressed)

	# Kalau ObjectiveList ini ready setelah ada quest yang sudah diterima duluan
	# (misal karena load save game), tampilkan juga yang sudah aktif.
	for quest_id in QuestManager.active_quests.keys():
		_add_entry(quest_id)

	_update_panel_size()


func _on_collapse_pressed() -> void:
	collapsed = !collapsed
	list_container.visible = !collapsed
	separator.visible = !collapsed
	collapse_button.text = "▶" if collapsed else "▼"
	_update_panel_size()


# Menyesuaikan tinggi panel supaya pas dengan konten (mengecil saat collapse)
func _update_panel_size() -> void:
	await get_tree().process_frame
	var content_size: Vector2 = vbox.get_combined_minimum_size()
	var margin_extra := 20.0  # total margin atas+bawah MarginContainer
	custom_minimum_size.y = content_size.y + margin_extra
	size.y = content_size.y + margin_extra


func _on_quest_accepted(quest_id: String) -> void:
	_add_entry(quest_id)


func _add_entry(quest_id: String) -> void:
	if entries.has(quest_id):
		return

	var quest: Dictionary = QuestManager.active_quests.get(quest_id, {})
	if quest.is_empty():
		return

	var title: String = quest["data"].get("title", quest_id)
	var required: int = quest["data"].get("required_amount", 1)
	var progress: int = quest.get("progress", 0)

	var label := Label.new()
	label.name = quest_id
	label.text = "• %s (%d/%d)" % [title, progress, required]
	label.autowrap_mode = TextServer.AUTOWRAP_WORD

	list_container.add_child(label)
	entries[quest_id] = label
	_update_panel_size()


func _on_quest_progress_updated(quest_id: String, current: int, required: int) -> void:
	if not entries.has(quest_id):
		return
	var quest: Dictionary = QuestManager.active_quests.get(quest_id, {})
	var title: String = quest["data"].get("title", quest_id) if not quest.is_empty() else quest_id
	entries[quest_id].text = "• %s (%d/%d)" % [title, current, required]


func _on_quest_completed(quest_id: String) -> void:
	if entries.has(quest_id):
		entries[quest_id].queue_free()
		entries.erase(quest_id)
		_update_panel_size()
