extends Area2D

signal ate(eaten_size)
signal died

var fish_size := 0.6
var alive := true
var eat_player: AudioStreamPlayer
var die_player: AudioStreamPlayer

func _ready():
	scale = Vector2.ONE * fish_size
	area_entered.connect(_on_area_entered)

	eat_player = AudioStreamPlayer.new()
	eat_player.stream = load("res://assets/sounds/eat.wav")
	add_child(eat_player)

	die_player = AudioStreamPlayer.new()
	die_player.stream = load("res://assets/sounds/die.wav")
	add_child(die_player)

func _physics_process(delta):
	if not alive:
		return
	var to_mouse = get_global_mouse_position() - global_position
	if to_mouse.length() > 10:
		position += to_mouse.normalized() * min(400.0, to_mouse.length() * 3.0) * delta
		$Sprite2D.flip_h = to_mouse.x < 0
	position = position.clamp(Vector2(50, 40), Vector2(1230, 680))

func _on_area_entered(area):
	if not alive or not area.is_in_group("fish"):
		return
	if area.fish_size < fish_size:
		var eaten_size = area.fish_size
		fish_size += eaten_size * 0.18
		area.queue_free()
		eat_player.pitch_scale = randf_range(0.95, 1.2)
		eat_player.play()
		var t = create_tween()
		t.tween_property(self, "scale", Vector2.ONE * fish_size, 0.15)
		ate.emit(eaten_size)
	else:
		alive = false
		die_player.play()
		create_tween().tween_property($Sprite2D, "modulate:a", 0.0, 0.6)
		died.emit()
