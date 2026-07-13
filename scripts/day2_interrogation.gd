extends CanvasLayer

@onready var suspect_select: SuspectSelectUI = $SuspectSelectUI
@onready var interrogation: InterrogationManager = $InterrogationUI
@onready var character_sprite: Sprite2D = $Sprite2D

var suspect_progress: Dictionary = {}   # suspect_id -> round_index tersimpan


func _ready() -> void:
	interrogation.hide()
	character_sprite.hide()
	suspect_select.suspect_chosen.connect(_on_suspect_chosen)
	interrogation.back_to_list.connect(_on_back_to_list)
	MusicManager.play_music("res://assets/music/questioning.mp3")


func _on_suspect_chosen(suspect: Dictionary) -> void:
	var suspect_id: String = suspect.get("id", "")
	var saved_round_index: int = suspect_progress.get(suspect_id, 0)

	_set_character_sprite(suspect_id)
	suspect_select.hide()
	interrogation.show()
	interrogation.start_interrogation(suspect, saved_round_index)


func _on_back_to_list(suspect_id: String, round_index: int) -> void:
	if suspect_id != "":
		suspect_progress[suspect_id] = round_index

	character_sprite.hide()
	interrogation.hide()
	suspect_select.show()


# Tinggi tampil target di layar (px) supaya semua potret tersangka tampak
# seukuran, berapa pun resolusi asli gambarnya (mis. 32x32 vs 64x64).
const PORTRAIT_TARGET_HEIGHT := 516.0

# Konvensi: res://assets/suspects/<id_tersangka>.png (mis. "rina" -> rina.png).
# Nama file bisa huruf kecil ("rina.png") atau kapital ("Rudi.png") — dua-duanya
# dicoba. Kalau gambarnya belum ada, sprite disembunyikan daripada error.
func _set_character_sprite(suspect_id: String) -> void:
	var tex := _load_portrait_texture(suspect_id)
	if tex == null:
		character_sprite.hide()
		return

	character_sprite.texture = tex
	var h := tex.get_height()
	if h > 0:
		var s := PORTRAIT_TARGET_HEIGHT / float(h)
		character_sprite.scale = Vector2(s, s)
	character_sprite.show()


func _load_portrait_texture(suspect_id: String) -> Texture2D:
	var cap: String = suspect_id.substr(0, 1).to_upper() + suspect_id.substr(1)
	var candidates: Array[String] = [suspect_id + ".png", cap + ".png"]
	for candidate in candidates:
		var path: String = "res://assets/suspects/" + candidate
		if ResourceLoader.exists(path):
			var tex = load(path)
			if tex is Texture2D:
				return tex
	return null
