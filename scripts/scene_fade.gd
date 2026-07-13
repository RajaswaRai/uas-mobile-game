extends CanvasLayer
# SceneFade.gd
# Autoload/singleton — daftarkan di Project Settings > Autoload
# CanvasLayer ini bertahan lintas scene, dipakai buat transisi fade hitam.

@onready var color_rect: ColorRect = $ColorRect

var _fading: bool = false


func _ready() -> void:
	layer = 100
	color_rect.color = Color(0, 0, 0, 0)
	color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE


func fade_out(duration: float = 0.4) -> void:
	color_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	var tween = create_tween()
	tween.tween_property(color_rect, "color:a", 1.0, duration)
	await tween.finished


func fade_in(duration: float = 0.4) -> void:
	var tween = create_tween()
	tween.tween_property(color_rect, "color:a", 0.0, duration)
	await tween.finished
	color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE


# Fade ke hitam, pindah scene, lalu fade balik ke terang.
func goto_scene(path: String, duration: float = 0.4) -> void:
	if _fading:
		return
	_fading = true
	await fade_out(duration)
	get_tree().change_scene_to_file(path)
	await get_tree().process_frame
	await fade_in(duration)
	_fading = false
