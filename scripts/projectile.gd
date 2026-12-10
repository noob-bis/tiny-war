extends Node2D

signal hit

var speed = 600.0


# hidden until fired
func _ready() -> void:
	hide()


# fly to the target, then remove itself
func fire(from_pos: Vector2, to_pos: Vector2) -> void:
	show()
	global_position = from_pos
	if has_node("AnimatedSprite2D"):
		$AnimatedSprite2D.play("fireball")
	look_at(to_pos)

	var tween = create_tween()
	tween.tween_property(self, "global_position", to_pos, from_pos.distance_to(to_pos) / speed)
	await tween.finished
	hit.emit()
	queue_free()
