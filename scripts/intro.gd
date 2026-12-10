extends Control

@export var pictures: Array[Texture2D] = []
@export var show_time := 1.5
@export var fade_time := 0.5

@onready var picture = $Picture
@onready var hint = $Hint

var leaving := false


# show each logo, then a blinking "Click to start"
func _ready() -> void:
	hint.visible = false
	picture.modulate.a = 0.0
	for texture in pictures:
		picture.texture = texture
		var tween = create_tween()
		tween.tween_property(picture, "modulate:a", 1.0, fade_time)
		tween.tween_interval(show_time)
		tween.tween_property(picture, "modulate:a", 0.0, fade_time)
		await tween.finished
	hint.visible = true
	var blink = create_tween().set_loops()
	blink.tween_property(hint, "modulate:a", 0.3, 0.8)
	blink.tween_property(hint, "modulate:a", 1.0, 0.8)


# any click or key skips to the menu (the browser needs a click to play sound)
func _input(event: InputEvent) -> void:
	if (event is InputEventMouseButton or event is InputEventKey) and event.pressed:
		go_to_menu()


# open the main menu once
func go_to_menu() -> void:
	if leaving:
		return
	leaving = true
	Sfx.play("click")
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
