extends Node2D

const FishScene = preload("res://scenes/fish.tscn")

# كل سطر هنا ليفل. win = الحجم المطلوب للفوز، danger = نسبة الأسماك الخطرة
# speed = سرعة الأسماك، wait = كل كام ثانية تظهر سمكة
const LEVELS = [
	{"win": 1.8, "danger": 0.30, "speed": 1.0, "wait": 1.0},
	{"win": 3.0, "danger": 0.45, "speed": 1.4, "wait": 0.7},
]

var level := 1
var score := 0
var win_size := 2.0
var danger_chance := 0.3
var speed_mult := 1.0
var state := "playing"

func _ready():
	level = Engine.get_meta("level", 1)
	score = Engine.get_meta("score", 0)
	var cfg = LEVELS[level - 1]
	win_size = cfg["win"]
	danger_chance = cfg["danger"]
	speed_mult = cfg["speed"]

	$spawntimer.wait_time = cfg["wait"]
	$spawntimer.timeout.connect(spawn_fish)
	$player.ate.connect(_on_player_ate)
	$player.died.connect(_on_player_died)

	$HUD/SizeBar.min_value = $player.fish_size
	$HUD/SizeBar.max_value = win_size
	$HUD/SizeBar.value = $player.fish_size
	update_score_text()

func update_score_text():
	$HUD/ScoreLabel1.text = "Level %d    Score  %d" % [level, score]

func spawn_fish():
	var fish = FishScene.instantiate()
	var from_left = randf() < 0.5
	fish.direction = 1.0 if from_left else -1.0
	fish.speed = randf_range(80, 200) * speed_mult

	var ratio = randf_range(0.4, 0.9)
	if randf() < danger_chance:
		ratio = randf_range(1.15, 1.8)
	fish.fish_size = $player.fish_size * ratio

	fish.position = Vector2(-200 if from_left else 1480, randf_range(60, 660))
	fish.player = $player
	fish.variant = randi() % 5
	add_child(fish)

func _on_player_ate(eaten_size):
	score += int(eaten_size * 100)
	update_score_text()
	$HUD/SizeBar.value = $player.fish_size
	if $player.fish_size >= win_size and state == "playing":
		$spawntimer.stop()
		play_win_sound()
		if level < LEVELS.size():
			state = "next"
			show_message("Level %d complete!" % level, "Press R, Space or click for Level %d" % (level + 1))
		else:
			state = "won"
			show_message("You are King of the Ocean!", "Press R, Space or click to play again")

func _on_player_died():
	if state != "playing":
		return
	state = "dead"
	$spawntimer.stop()
	show_message("You got eaten!", "Press R, Space or click to retry Level %d" % level)

func play_win_sound():
	var win_player = AudioStreamPlayer.new()
	win_player.stream = load("res://assets/sounds/win.wav")
	add_child(win_player)
	win_player.play()

func show_message(title, hint):
	$HUD/MessageLabel1.text = "%s\nScore: %d\n\n%s" % [title, score, hint]
	$HUD/MessageLabel1.show()

func _input(event):
	if state == "playing":
		return
	var go = false
	if event is InputEventKey and event.pressed and not event.echo:
		go = event.keycode == KEY_R or event.keycode == KEY_SPACE
	elif event is InputEventMouseButton and event.pressed:
		go = true
	if not go:
		return
	if state == "next":
		Engine.set_meta("level", level + 1)
		Engine.set_meta("score", score)
	elif state == "won":
		Engine.set_meta("level", 1)
		Engine.set_meta("score", 0)
	get_tree().reload_current_scene()
