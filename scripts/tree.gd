extends AnimatedSprite2D


# start on a random frame so the trees do not move together
func _ready() -> void:
	play(animation)
	frame = randi() % sprite_frames.get_frame_count(animation)
