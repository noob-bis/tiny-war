extends Node2D

const PROJECTILE = preload("res://scenes/projectile.tscn")
const START_POSITION = Vector2(100, 100)


# click to fire a projectile at the mouse
func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var projectile = PROJECTILE.instantiate()
		add_child(projectile)
		projectile.hit.connect(_on_projectile_hit)
		projectile.fire(START_POSITION, get_global_mouse_position())


# say when it arrives
func _on_projectile_hit() -> void:
	print("hit")
