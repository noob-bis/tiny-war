extends Sprite2D

@export var drift := Vector2(80, 20)
@export var speed := 10.0

@onready var home = position


# start floating
func _ready() -> void:
	wander()


# float to random spots near home, forever
func wander() -> void:
	while is_inside_tree():
		var target = home + Vector2(randf_range(-drift.x, drift.x), randf_range(-drift.y, drift.y))
		var tween = create_tween()
		tween.tween_property(self, "position", target, position.distance_to(target) / speed).set_trans(Tween.TRANS_SINE)
		await tween.finished
