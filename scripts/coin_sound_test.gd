extends Node2D

@onready var coin_sound: AudioStreamPlayer = $AudioStreamPlayer


# press SPACE to hear the coin sound
func _unhandled_key_input(event: InputEvent) -> void:
	if event.pressed and not event.echo and event.keycode == KEY_SPACE:
		coin_sound.play()
