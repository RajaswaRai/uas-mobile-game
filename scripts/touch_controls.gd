extends CanvasLayer
# TouchControls.gd
# Joystick gerak + tombol sprint/interaksi di layar untuk mobile/touch.
# Menyuntikkan InputEventAction lewat Input.parse_input_event() supaya
# perilakunya identik dengan menekan tombol keyboard asli — script gameplay
# yang sudah ada (player.gd, npc_base.gd, evidence_item.gd, dst) tidak perlu diubah.

@onready var joystick: TouchJoystick = $Control/Joystick
@onready var sprint_button: Button = $Control/SprintButton
@onready var interact_button: Button = $Control/InteractButton
@onready var controls_root: Control = $Control


func _ready() -> void:
	_wire_button(sprint_button, "sprint")
	_wire_button(interact_button, "interact")

	# Sembunyikan tombol layar selagi kotak dialog terbuka, supaya tidak
	# menumpuk dengan panel dialog dan tidak kepencet tidak sengaja. Joystick
	# juga dipaksa lepas supaya arah gerak tidak "nyangkut" kalau dialog
	# muncul persis saat jari masih menyeret knob-nya.
	DialogueManager.message_shown.connect(func():
		joystick.stop()
		controls_root.hide()
	)
	DialogueManager.message_hidden.connect(func(): controls_root.show())


func _wire_button(button: Button, action: StringName) -> void:
	button.button_down.connect(_press_action.bind(action))
	button.button_up.connect(_release_action.bind(action))
	# Kalau jari/mouse geser keluar tombol sambil masih ditekan, lepas juga
	# supaya action tidak "nyangkut" dalam keadaan ditekan terus.
	button.mouse_exited.connect(func():
		if Input.is_action_pressed(action):
			_release_action(action)
	)


func _press_action(action: StringName) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = true
	Input.parse_input_event(ev)


func _release_action(action: StringName) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = false
	Input.parse_input_event(ev)
