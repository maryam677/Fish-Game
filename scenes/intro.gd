extends Node2D

@onready var speech_bubble = $SpeechBubble
@onready var spongebob = $Backgroundsponge/spongebob
@onready var voice = $IntroVoice
@onready var bubbles = $Bubbles

var started := false

func _ready() -> void:
	speech_bubble.hide()
	spongebob.stop()
	bubbles.emitting = false

	await get_tree().create_timer(2.0).timeout
	if started or not is_inside_tree():
		return

	speech_bubble.show()
	spongebob.play("wave")
	voice.play()

	await voice.finished
	if started or not is_inside_tree():
		return

	speech_bubble.hide()
	spongebob.stop()

	await play_bubbles()
	if started or not is_inside_tree():
		return

	start_game()

func play_bubbles():
	bubbles.amount_ratio = 0.05
	bubbles.restart()
	bubbles.emitting = true

	var tween = create_tween()
	tween.tween_property(bubbles, "amount_ratio", 1.0, 2.0)
	tween.tween_property(bubbles, "amount_ratio", 0.0, 2.0)

	await tween.finished
	if started or not is_inside_tree():
		return

	bubbles.emitting = false

	await get_tree().create_timer(bubbles.lifetime).timeout

func _on_control_mouse_entered() -> void:
	if started:
		return
	start_game()

func start_game() -> void:
	started = true
	voice.stop()
	get_tree().change_scene_to_file("res://scenes/main.tscn")
