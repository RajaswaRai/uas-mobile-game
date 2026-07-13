extends CharacterBody2D
class_name NpcBase

@export var npc_data: NpcStats
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var interaction_area: Area2D = $InteractionArea
var last_direction: String = "down"
var player_inside: bool = false

var current_dialogue_data: Array = []
var current_line_index: int = 0
var is_talking: bool = false

# --- Sistem antrian langkah interaksi ---
var interaction_steps: Array[Callable] = []
var step_index: int = 0
var step_in_progress: bool = false

func _ready() -> void:
	if has_node("InteractTooltip"):
		$InteractTooltip.visible = false
	
	if npc_data:
		animated_sprite.sprite_frames = npc_data.sprite_frames
		animated_sprite.play("default")
		interaction_area.body_entered.connect(_on_player_entered)
		interaction_area.body_exited.connect(_on_player_exited)
	else:
		push_error("Data NPC belum dimasukkan di Inspector!")
	
	interaction_steps = define_interaction_steps()

func _on_player_entered(body: Node2D) -> void:
	if body.name == "Player":
		player_inside = true
		if has_node("InteractTooltip"):
			$InteractTooltip.visible = true

func _on_player_exited(body: Node2D) -> void:
	if body.name == "Player":
		player_inside = false
		if has_node("InteractTooltip"):
			$InteractTooltip.visible = false
		end_dialogue()

func _unhandled_input(event: InputEvent) -> void:
	if player_inside and event.is_action_pressed("interact"):
		if is_talking:
			advance_dialogue()
		elif not step_in_progress:
			_run_current_step()

# === OVERRIDE INI di script turunan untuk menentukan urutan langkah ===
# Default: cuma dialog biasa
func define_interaction_steps() -> Array[Callable]:
	return [ func(): step_dialogue() ]

# Jalankan langkah yang sedang aktif
func _run_current_step() -> void:
	if interaction_steps.is_empty():
		return
	if step_index >= interaction_steps.size():
		step_index = 0
	step_in_progress = true
	interaction_steps[step_index].call()
	
	# Kalau step yang baru dijalankan ternyata sudah selesai secara instan
	# (next_step() sudah dipanggil di dalamnya tanpa menunggu apa pun),
	# langsung lanjut ke step berikutnya tanpa perlu tekan interact lagi.
	if not step_in_progress:
		_run_current_step()

# Panggil ini dari dalam tiap langkah saat langkah itu selesai
func next_step() -> void:
	step_in_progress = false
	step_index += 1
	if step_index >= interaction_steps.size():
		step_index = 0  # reset, NPC siap diajak interaksi dari awal lagi

# --- Langkah siap pakai: dialog ---
func step_dialogue(dialogue_index: int = 0) -> void:
	prepare_dialogue_from_json(dialogue_index)

# --- Langkah siap pakai: quest ---
func step_quest() -> void:
	print(npc_data.npc_name, ": membuka menu quest")
	QuestManager.open_quest_panel(npc_data, self)
	# Pastikan QuestManager memanggil next_step() lewat signal saat panel ditutup,
	# contoh: QuestManager.panel_closed.connect(next_step, CONNECT_ONE_SHOT)

# --- Sistem dialog ---
func prepare_dialogue_from_json(dialogue_index: int) -> void:
	var json_path = npc_data.get_dialogue(dialogue_index)
	if json_path == "" or not FileAccess.file_exists(json_path):
		print(npc_data.npc_name, ": (Hanya diam...)")
		next_step()
		return
	var file = FileAccess.open(json_path, FileAccess.READ)
	var json_string = file.get_as_text()
	file.close()
	var parsed_data = JSON.parse_string(json_string)
	if parsed_data is Array:
		current_dialogue_data = parsed_data
		current_line_index = 0
		is_talking = true
		advance_dialogue()
	else:
		print("Error: Format JSON salah.")
		next_step()

func advance_dialogue() -> void:
	if current_line_index >= current_dialogue_data.size():
		end_dialogue()
		return
	var current_line = current_dialogue_data[current_line_index]
	var name_text = current_line.get("name", "???")
	var text = current_line.get("text", "")
	var anim = current_line.get("animation", "default")
	animated_sprite.play(anim)
	DialogueManager.show_message(name_text, text)
	current_line_index += 1

func end_dialogue() -> void:
	if is_talking:
		is_talking = false
		current_dialogue_data.clear()
		current_line_index = 0
		animated_sprite.play("default")
		DialogueManager.hide_dialogue()
		next_step()  # dialog selesai -> lanjut ke langkah berikutnya kalau ada
