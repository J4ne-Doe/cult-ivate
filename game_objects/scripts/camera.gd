extends Camera2D

@export var following : Node2D
@export var tint : CanvasModulate

@onready var timer = $Timer
var rng = RandomNumberGenerator.new()
var offseted_position = Vector2.ZERO
var shake_intensity = 0
var falloff_intensity = 1

func _physics_process(delta):
	if (!following): return

	if !timer.is_stopped():
		offset = Vector2(
			rng.randf_range(-shake_intensity, shake_intensity),
			rng.randf_range(-shake_intensity, shake_intensity)
		)
	
	global_position = following.global_position

	shake_intensity *= falloff_intensity
	tint.color = tint.color.lerp(Color.hex(0x363d4bff), falloff_intensity * delta) 

func shake(length, inte, falloff):
	timer.wait_time = length
	timer.start()
	shake_intensity = inte
	position_smoothing_enabled = false
	falloff_intensity = falloff

	tint.color = Color(1, 0, 0, 1)

		
