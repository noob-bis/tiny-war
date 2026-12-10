extends CanvasLayer

signal finished

const CLOUDS = [
	preload("res://assets/Terrain/Decorations/Clouds/Clouds_01.png"),
	preload("res://assets/Terrain/Decorations/Clouds/Clouds_05.png"),
]

@export var move_time := 0.6
@export var open_distance := 1100.0

@onready var left = $Left
@onready var right = $Right

var busy := false


# build the clouds once and hide them
func _ready() -> void:
	visible = false
	add_clouds()


# rows of overlapping clouds that cover the whole screen
func add_clouds() -> void:
	for row in 12:
		for column in 7:
			var cloud = Sprite2D.new()
			cloud.texture = CLOUDS[(row + column) % CLOUDS.size()]
			cloud.scale = Vector2(1.5, 1.5)
			cloud.position = Vector2(column * 200 - 40 + (row % 2) * 100, row * 80 - 40)
			if cloud.position.x < 640:
				left.add_child(cloud)
			else:
				right.add_child(cloud)


# close the clouds, change the scene, open them again
func change_to(path: String) -> void:
	if busy:
		return
	busy = true
	left.position.x = -open_distance
	right.position.x = open_distance
	visible = true

	await slide(0.0)
	get_tree().change_scene_to_file(path)
	await get_tree().scene_changed
	await slide(open_distance)

	visible = false
	busy = false
	finished.emit()


# move both sides this far from the middle
func slide(distance: float) -> void:
	var tween = create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	tween.tween_property(left, "position:x", -distance, move_time)
	tween.tween_property(right, "position:x", distance, move_time)
	await tween.finished
