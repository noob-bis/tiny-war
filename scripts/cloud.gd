extends Sprite2D

# A cloud that floats slowly around.
@export var drift := Vector2(80, 20) # how far it can float from its spot, in pixels
@export var speed := 10.0 # pixels per second

@onready var home = position # the spot you placed it on


func _ready() -> void:
	wander()


func wander() -> void:
	# float to a random spot near home, then pick a new one, forever
	while is_inside_tree():
		var target = home + Vector2(randf_range(-drift.x, drift.x), randf_range(-drift.y, drift.y))
		var tween = create_tween()
		tween.tween_property(self, "position", target, position.distance_to(target) / speed).set_trans(Tween.TRANS_SINE)
		await tween.finished
