extends CharacterBody2D

# --- Parameter Gerakan ---
@export var max_speed: float = 200.0      # Kecepatan jalan normal
@export var sprint_speed: float = 275.0   # Kecepatan saat pencet Shift (tambah sedikit)

# --- Konfigurasi Animasi ---
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
var last_direction: String = "down"

func _physics_process(_delta: float) -> void:
	# 1. Ambil input arah gerakan
	var input_vector: Vector2 = Vector2.ZERO
	input_vector.x = Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	input_vector.y = Input.get_action_strength("move_down") - Input.get_action_strength("move_up")
	
	# 2. Normalisasi gerakan diagonal agar tidak lebih cepat
	input_vector = input_vector.normalized()
	
	# 3. Logika Gerakan dan Fitur Shift (Sprint)
	if input_vector != Vector2.ZERO:
		# Tentukan kecepatan aktif (pakai sprint_speed jika Shift ditekan, jika tidak pakai max_speed)
		var current_speed: float = max_speed
		if Input.is_action_pressed("sprint"):
			current_speed = sprint_speed
			
		# Langsung set kecepatan penuh (tidak licin)
		velocity = input_vector * current_speed
		_update_animations(input_vector)
	else:
		# Langsung berhenti total
		velocity = Vector2.ZERO
		_update_animations(Vector2.ZERO)
		
	# 4. Eksekusi pergerakan mesin game
	move_and_slide()

# --- Logika Animasi ---
func _update_animations(direction: Vector2) -> void:
	if direction != Vector2.ZERO:
		if abs(direction.x) > abs(direction.y):
			if direction.x > 0:
				last_direction = "right"
			else:
				last_direction = "left"
		else:
			if direction.y > 0:
				last_direction = "down"
			else:
				last_direction = "up"
		
		animated_sprite.play(last_direction + "_move")
		
	else:
		if last_direction == "down":
			animated_sprite.play("default")
		else:
			animated_sprite.play(last_direction + "_idle")
