extends Node2D

const BaseScript = preload("res://scripts/base_destroy.gd")


# damage a base until it is destroyed
func _ready() -> void:
	print("===== BASE DESTROY TEST =====")
	var base = BaseScript.new()
	add_child(base)
	base.base_destroyed.connect(_on_base_destroyed)

	print("Starting HP: ", base.base_hp)
	base.take_damage(30)
	base.take_damage(30)
	base.take_damage(10)
	print("Final HP: ", base.base_hp)


# print the winner
func _on_base_destroyed(player_id: int) -> void:
	print("Player ", 3 - player_id, " wins!")
