extends Node2D

const FLASH_TIME = 0.2

@onready var smoke: AnimatedSprite2D = $Smoke
@onready var fire: AnimatedSprite2D = $Fire
@onready var big_flame: AnimatedSprite2D = $BigFlame


# a new base has no smoke or fire
func _ready() -> void:
	set_base_state("healthy")


# flash something red
func flash(target: CanvasItem) -> void:
	target.modulate = Color.RED
	var tween = target.create_tween()
	tween.tween_property(target, "modulate", Color.WHITE, FLASH_TIME)


# show the effect that matches the base damage
func set_base_state(state: String) -> void:
	smoke.visible = state == "smoke"
	fire.visible = state == "fire" or state == "destroyed"
	big_flame.visible = state == "destroyed"
	for effect in [smoke, fire, big_flame]:
		if effect.visible:
			effect.play()
		else:
			effect.stop()
