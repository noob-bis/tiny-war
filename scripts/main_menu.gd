extends Control

@export var ribbon_pad = 40.0
@export var ribbon_hover = 24.0
@export var cloud_drift = Vector2(80, 25)
@export var duck_drift = Vector2(10, 60)
@export var fade_time = 0.8
@export var slide = 30.0

@onready var clouds = [$Decoration/ClouldLeft, $Decoration/ClouldRight]
@onready var buttons = [$VBoxContainer/StartButton, $VBoxContainer/HowToPlayButton, $VBoxContainer/CreditsButton, $VBoxContainer/ExitButton]
@onready var decor = $Decor
@onready var duck = $Decor/River/Duck
@onready var title = $TitleArea
@onready var button_box = $VBoxContainer


# start the background animations and the button hover
func _ready() -> void:
	for sprite in decor.find_children("*", "AnimatedSprite2D"):
		sprite.frame = randi() % sprite.sprite_frames.get_frame_count(sprite.animation)
	wander(duck, duck.position, duck_drift)
	for cloud in clouds:
		wander(cloud, cloud.position, cloud_drift)
	for button in buttons:
		button.mouse_entered.connect(stretch.bind(button, ribbon_hover))
		button.mouse_exited.connect(stretch.bind(button, 0.0))
	intro()


# Start Game button
func _on_start_button_pressed() -> void:
	Sfx.play("click")
	Transition.change_to("res://scenes/battle_map.tscn")


# How to play button
func _on_how_to_play_button_pressed() -> void:
	Sfx.play("click")
	$HowToPlay.open()


# Credits button
func _on_credits_button_pressed() -> void:
	Sfx.play("click")
	$Credits.open()


# Exit button
func _on_exit_button_pressed() -> void:
	Sfx.play("click")
	get_tree().quit()


# float to random spots near home, forever
func wander(thing: CanvasItem, home: Vector2, drift: Vector2) -> void:
	while is_inside_tree():
		var target = home + Vector2(randf_range(-drift.x, drift.x), randf_range(-drift.y, drift.y))
		var tween = create_tween()
		tween.tween_property(thing, "position", target, randf_range(3.0, 5.0)).set_trans(Tween.TRANS_SINE)
		await tween.finished


# make a button ribbon wider or normal again
func stretch(button: Button, extra: float) -> void:
	var ribbon = button.get_node("Ribbon")
	var tween = create_tween().set_parallel()
	tween.tween_property(ribbon, "offset_left", -ribbon_pad - extra, 0.12)
	tween.tween_property(ribbon, "offset_right", ribbon_pad + extra, 0.12)


# fade in the title first, then the buttons
func intro() -> void:
	title.modulate.a = 0.0
	button_box.modulate.a = 0.0
	var tween = create_tween()
	tween.tween_interval(0.3)
	tween.tween_property(title, "modulate:a", 1.0, fade_time)
	tween.parallel().tween_property(title, "position:y", title.position.y, fade_time).from(title.position.y - slide).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(button_box, "modulate:a", 1.0, fade_time * 0.75)
	tween.parallel().tween_property(button_box, "position:y", button_box.position.y, fade_time * 0.75).from(button_box.position.y + slide).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
