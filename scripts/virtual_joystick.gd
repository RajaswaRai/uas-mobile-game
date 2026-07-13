extends Control
class_name TouchJoystick
# virtual_joystick.gd
# Joystick sentuh yang menyuntikkan InputEventAction move_up/down/left/right
# (lewat Input.parse_input_event()) sesuai arah tarikan knob — gameplay yang
# sudah ada (player.gd, dst) tidak perlu diubah sama sekali.

@export var max_radius: float = 60.0
@export var dead_zone: float = 0.25

@onready var knob: Control = $Knob

var _dragging: bool = false
var _center: Vector2 = Vector2.ZERO


func _ready() -> void:
	_center = size / 2.0
	_place_knob(Vector2.ZERO)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_dragging = true
			_update_from_position(event.position)
		else:
			_dragging = false
			_reset()
		accept_event()
	elif event is InputEventMouseMotion and _dragging:
		_update_from_position(event.position)
		accept_event()


func _update_from_position(local_pos: Vector2) -> void:
	var offset: Vector2 = local_pos - _center
	if offset.length() > max_radius:
		offset = offset.normalized() * max_radius
	_place_knob(offset)
	_update_actions(offset / max_radius)


func _place_knob(offset: Vector2) -> void:
	knob.position = _center + offset - knob.size / 2.0


func _update_actions(normalized: Vector2) -> void:
	_set_action("move_left", normalized.x < -dead_zone)
	_set_action("move_right", normalized.x > dead_zone)
	_set_action("move_up", normalized.y < -dead_zone)
	_set_action("move_down", normalized.y > dead_zone)


func _set_action(action: StringName, should_press: bool) -> void:
	var currently_pressed: bool = Input.is_action_pressed(action)
	if should_press == currently_pressed:
		return
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = should_press
	Input.parse_input_event(ev)


func _reset() -> void:
	_place_knob(Vector2.ZERO)
	_set_action("move_left", false)
	_set_action("move_right", false)
	_set_action("move_up", false)
	_set_action("move_down", false)


# Dipanggil dari luar (mis. TouchControls) kalau dialog tiba-tiba muncul
# di tengah jari masih menyeret knob — supaya arah gerak tidak "nyangkut".
func stop() -> void:
	_dragging = false
	_reset()
