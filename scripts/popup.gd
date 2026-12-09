extends Control
# one popup for How to play and Credits: write the title and text in the Inspector

@export var title := ""
@export_multiline var body := ""

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS # keeps working while the game is paused
	$Panel/Box/Title.text = title
	$Panel/Box/Body.text = body
	visible = false

func open() -> void:
	$Panel/Box/Body.scroll_to_line(0)
	visible = true
	get_tree().paused = true # mouse_input reads clicks with _input, so pausing is what stops the map

func close() -> void:
	Sfx.play("click")
	visible = false
	get_tree().paused = false

func _on_close_button_pressed() -> void:
	close()

func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		close() # Esc closes it too
		get_viewport().set_input_as_handled()
