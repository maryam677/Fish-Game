extends Area2D

const FRIENDLY = [
	preload("res://assets/fish/friendly_1.png"),
	preload("res://assets/fish/friendly_2.png"),
	preload("res://assets/fish/friendly_3.png"),
	preload("res://assets/fish/friendly_4.png"),
	preload("res://assets/fish/friendly_5.png"),
]
const ANGRY = [
	preload("res://assets/fish/angry_1.png"),
	preload("res://assets/fish/angry_2.png"),
	preload("res://assets/fish/angry_3.png"),
	preload("res://assets/fish/angry_4.png"),
]

var speed := 100.0
var direction := 1.0
var fish_size := 1.0
var variant := 0
var player
var danger := false

func _ready():
	add_to_group("fish")
	scale = Vector2.ONE * fish_size
	$Sprite2D.flip_h = direction < 0
	if player:
		danger = fish_size >= player.fish_size
	update_look()

func _physics_process(delta):
	position.x += direction * speed * delta
	if position.x < -400 or position.x > 1700:
		queue_free()
	if player:
		var dangerous = fish_size >= player.fish_size
		if dangerous != danger:
			danger = dangerous
			update_look()

func update_look():
	var pool = ANGRY if danger else FRIENDLY
	$Sprite2D.texture = pool[variant % pool.size()]
