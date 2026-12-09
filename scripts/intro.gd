extends Control
# logos fade in and out one by one, then "Click to start" opens the menu.
# Ending on a click also lets the browser play the menu music (browsers block sound before the first click).

@export var pictures: Array[Texture2D] = [] # team logo, school logo, team picture (drag them in, in order)
@export var show_time := 1.5
@export var fade_time := 0.5

@onready var picture = $Picture
@onready var hint = $Hint
var leaving := false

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
	# the last picture stays a little, with the hint under it
	if pictures.size() > 0:
		picture.texture = pictures[0]
		create_tween().tween_property(picture, "modulate:a", 1.0, fade_time)
	hint.visible = true
	var blink = create_tween().set_loops()
	blink.tween_property(hint, "modulate:a", 0.3, 0.8)
	blink.tween_property(hint, "modulate:a", 1.0, 0.8)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		go_to_menu() # a click skips the logos or starts the game
	elif event is InputEventKey and event.pressed:
		go_to_menu()

func go_to_menu() -> void:
	if leaving:
		return
	leaving = true
	Sfx.play("click")
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
