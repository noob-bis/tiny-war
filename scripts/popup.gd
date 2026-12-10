extends Control

@export var title := ""
@export_multiline var body := ""


# fill in the text and stay hidden
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	$Panel/Box/Title.text = title
	$Panel/Box/Body.text = body
	visible = false


# show the box and pause the game
func open() -> void:
	$Panel/Box/Body.scroll_to_line(0)
	visible = true
	get_tree().paused = true


# hide the box and keep playing
func close() -> void:
	Sfx.play("click")
	visible = false
	get_tree().paused = false


# Close button
func _on_close_button_pressed() -> void:
	close()


# Esc also closes it
func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()
