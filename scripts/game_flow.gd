extends Node2D

const MAX_UNITS_PER_PLAYER = 6
const BASE_POSITIONS = {
	1: Vector2i(0, 0),
	2: Vector2i(10, 6),}
const SKINS = {
	"1_melee": preload("res://assets/Units/Blue/Melee/Melee.png"),
	"2_melee": preload("res://assets/Units/Red/Melee/Melee.png"),
	"1_ranged": preload("res://assets/Units/Blue/Ranged/Ranged.png"),
	"2_ranged": preload("res://assets/Units/Red/Ranged/Ranged.png"),
	"1_tank": preload("res://assets/Units/Blue/Tank/Warrior_Blue.png"),
	"2_tank": preload("res://assets/Units/Red/Tank/Warrior_Red.png"),}
const HP_BAR_SCENE = preload("res://scenes/HpBar.tscn")
const HIGHLIGHT_DEPLOY = Color(0.2, 0.9, 0.3, 0.35)
const HIGHLIGHT_MOVE = Color(0.2, 0.5, 1.0, 0.35)
const HIGHLIGHT_ATTACK = Color(1.0, 0.2, 0.2, 0.8)
const MESSAGE_TIME = 2.0
const IMPACT_SCENE = preload("res://scenes/impact.tscn")
const FLASH_TIME_UNIT = 0.2
const DONE_TINT = Color(0.5, 0.5, 0.5)
const PROJECTILE_SCENE = preload("res://scenes/projectile.tscn")
const ARROW_SCENE = preload("res://scenes/arrow.tscn")
const HARPOON_SCENE = preload("res://scenes/harpoon.tscn")
const BUTTON_THEMES = {
	1: preload("res://assets/ui_blue.tres"),
	2: preload("res://assets/ui_red.tres"),}
const AVATARS = {
	"1_melee": preload("res://assets/UI Elements/UI Elements/Human Avatars/Avatars_02.png"),
	"1_ranged": preload("res://assets/UI Elements/UI Elements/Human Avatars/Avatars_03.png"),
	"1_tank": preload("res://assets/UI Elements/UI Elements/Human Avatars/Avatars_01.png"),
	"2_melee": preload("res://assets/Units/Red/Melee/Skull_Avatar.png"),
	"2_ranged": preload("res://assets/Units/Red/Ranged/Harpoon Shark_Avatar.png"),
	"2_tank": preload("res://assets/Units/Red/Tank/Minotaur_Avatar.png"),}
const COIN_ICON_PATH = "res://assets/UI Elements/UI Elements/Icons/Icon_03.png"
const INACTIVE_TINT = Color(0.6, 0.6, 0.6)
const RIBBON_TEXTURES = {
	1: preload("res://assets/UI Elements/UI Elements/Ribbons/Ribbon_Blue.png"),
	2: preload("res://assets/UI Elements/UI Elements/Ribbons/Ribbon_Red.png"),}
const UNIT_SCENE = preload("res://scenes/unit.tscn")
const UNIT_FRAMES = {
	"1_melee": preload("res://assets/Units/blue_melee_frames.tres"),
	"2_melee": preload("res://assets/Units/red_melee_frames.tres"),
	"1_ranged": preload("res://assets/Units/blue_ranged_frames.tres"),
	"2_ranged": preload("res://assets/Units/red_ranged_frames.tres"),
	"1_tank": preload("res://assets/Units/blue_tank_frames.tres"),
	"2_tank": preload("res://assets/Units/red_tank_frames.tres"),}
const UNIT_LOOK = {
	"1_melee": {"scale": 0.68, "y": 28, "x": 0},
	"1_ranged": {"scale": 0.88, "y": 21, "x": 0},
	"1_tank": {"scale": 0.88, "y": 21, "x": 0},
	"2_melee": {"scale": 1.0, "y": 20, "x": 0},
	"2_ranged": {"scale": 0.88, "y": 19, "x": -12},
	"2_tank": {"scale": 0.68, "y": 17, "x": -13},}
const DUST = preload("res://assets/Particle FX/Dust_01.png")
const WALK_TIME = 0.4 # seconds per tile
const HIT_POINT = 0.6 # the hit lands 60% into the attack animation
const ARROW_SPEED = 600.0 # same as projectile.gd
const DEATH_TIME = 0.5
const FIREBALL_TIME = 0.4 # about how long the base fireball flies
const AVATAR_CROP = Rect2(24, 24, 208, 208) # the avatars have empty space around the face
const OBSTACLE_FRAME_MS = 150 # a new bush frame every 0.15 s

# Which tiles are blocked and where the bases stand stays in code (Obstacles.TILES, BASE_POSITIONS).
@export_group("Blue base")
@export var blue_base_picture: Texture2D = preload("res://assets/Buildings/Blue Buildings/Barracks.png")
@export var blue_base_frames = 1 # pictures side by side in the file
@export var blue_base_scale = 0.667
@export var blue_base_drop = 0 # pixels to move it down (skips empty rows at the bottom of the picture)
@export_group("Red base")
@export var red_base_picture: Texture2D = preload("res://assets/Buildings/Red Buildings/Goblin Hut.png")
@export var red_base_frames = 16
@export var red_base_scale = 0.9
@export var red_base_drop = 13
const BASE_FRAME_MS = 100

@export_group("Obstacles")
# obstacle 1 gets the 1st picture, obstacle 2 the 2nd... and it starts again after the last one.
# size and shift go with the picture at the same number (missing = 80x80, no shift)
@export var obstacle_pictures: Array[Texture2D] = [
	preload("res://assets/Terrain/Decorations/Rocks/Rock4.png"),
	preload("res://assets/Terrain/Decorations/Bushes/Bushe1.png"),
	preload("res://assets/Terrain/Decorations/Rocks/Rock2.png"),
	preload("res://assets/Terrain/Decorations/Bushes/Bushe2.png"),]
@export var obstacle_sizes: Array[Vector2] = [Vector2(80, 80), Vector2(116, 116), Vector2(80, 80), Vector2(116, 116)]
@export var obstacle_shifts: Array[Vector2] = [Vector2(0, 0), Vector2(0, 8), Vector2(0, 0), Vector2(0, 8)]
@export_group("")

# flag zone (Change Request 3)
const FLAG_TILES = [Vector2i(5, 3), Vector2i(6, 3), Vector2i(5, 4), Vector2i(6, 4)]
const FLAG_COINS = 40
const FLAG_DAMAGE = 15
const SECOND_PLAYER_BONUS = 30
const FLAG_PICTURES = {
	0: preload("res://assets/UI Elements/Flag/flag_white.png"),
	1: preload("res://assets/UI Elements/Flag/flag_blue.png"),
	2: preload("res://assets/UI Elements/Flag/flag_red.png"),}
const FOAM_SCENE = preload("res://scenes/foam.tscn")
const FLAG_TOP_CUT = 14 # pixels of water taken off the top of the pond
const FLAG_BOTTOM_ADD = 10 # pixels of water added at the bottom of the pond
const FLAG_WATER = preload("res://assets/Terrain/Tileset/Water Background color.png")
const FLAG_SHORE = preload("res://assets/Terrain/Tileset/Tilemap_color3.png") # same grass as the Ground layer
const FLAG_STONE = preload("res://assets/Decor Frames/water_rocks_04.tres")
const FLAG_STONE_SPOT = Vector2(32, 46) # the feet of a unit on the tile
const FLAG_STONE_SIZE = 1.2
const FLAG_SMALL_STONE = preload("res://assets/Decor Frames/water_rocks_01.tres")
const FLAG_COLORS = {0: Color(1.0, 0.85, 0.2), 1: Color(0.3, 0.55, 1.0), 2: Color(1.0, 0.3, 0.3)}

var selected_unit_index = -1
var selected_deploy_type := "melee";
var units: Array = []
var base_bars: Dictionary = {}
var game_over := false
var message_timer: SceneTreeTimer
var base_effects: Dictionary = {}
var obstacle_sprites: Array = []
var base_sprites: Dictionary = {}
var match_ready := false
var flag_pole: Sprite2D
var busy := 0 # moves and attacks still playing; End Turn waits for them

@onready var mouse_input = $"../MouseInput"
@onready var player_economy = $"../PlayerEconomy"
@onready var turn_counter = $"../TurnCounter"
@onready var turn_label = $"../CanvasLayer/TurnBanner/TurnLabel"
@onready var blue_base = $"../BlueBase"
@onready var red_base = $"../RedBase"
@onready var player1_hud = $"../CanvasLayer/Player1HUD"
@onready var player2_hud = $"../CanvasLayer/Player2HUD"
@onready var unit_info = $"../CanvasLayer/UnitInfo"
@onready var action_icons = $"../CanvasLayer/ActionIcons"
@onready var attack_icon = $"../CanvasLayer/ActionIcons/Attack"
@onready var move_icon = $"../CanvasLayer/ActionIcons/Move"
const USED_TINT = Color(0.3, 0.3, 0.3, 0.8) # an action already used this turn
@onready var button_info = $"../CanvasLayer/ButtonInfo"
@onready var phase_hud = $"../CanvasLayer/Phase"
@onready var winner_label = $"../CanvasLayer/WinnerLabel"
@onready var picker = $"../CanvasLayer/Picker"
@onready var end_turn_button = $"../CanvasLayer/EndturnButton"
@onready var message_label = $"../CanvasLayer/Message"
@onready var music = $"../Music"
@onready var play_again_button = $"../CanvasLayer/WinnerLabel/PlayAgainButton"

# METHODS
func _process(_delta: float) -> void:
	for i in obstacle_sprites.size():
		var sprite = obstacle_sprites[i]
		sprite.frame = (Time.get_ticks_msec() / OBSTACLE_FRAME_MS + i * 3) % sprite.hframes

	if flag_pole:
		flag_pole.skew = sin(Time.get_ticks_msec() / 300.0) * 0.08 # flag moves in the wind
	update_hud()
	for unit in units:
		update_bar(unit)
		update_sprite(unit)
	update_base_bars()
	for player in base_sprites:
		var base = base_sprites[player]
		base.frame = (Time.get_ticks_msec() / BASE_FRAME_MS) % base.hframes

func _ready() -> void:
	z_index = 10
	
	mouse_input.place_unit.connect(_on_place_unit)
	mouse_input.move_unit.connect(_on_move_unit)
	mouse_input.attack_unit.connect(_on_attack_unit)
	mouse_input.command.connect(_on_command)
	
	blue_base.base_destroyed.connect(_on_base_destroyed)
	red_base.base_destroyed.connect(_on_base_destroyed)
	
	TurnManager.player_changed.connect(_on_player_changed)
	TurnManager.phase_changed.connect(_on_phase_changed)
	_on_phase_changed(TurnManager.current_player, TurnManager.get_current_phase())
	
	var grid = get_parent().get_node("BattleGrid")
	position = grid.position
	make_obstacles()
	make_bases()
	make_flag_pool()

	play_again_button.pressed.connect(_on_play_again)


	for button in picker.get_children():
		button.pressed.connect(_on_pick.bind(String(button.name)))
		add_cost(button, UnitData.get_stats(String(button.name))["cost"])
		button.mouse_entered.connect(show_button_info.bind(button))
		button.mouse_exited.connect(hide_button_info)


	turn_counter.turn_limit_reached.connect(_on_turn_limit)

	for player in BASE_POSITIONS:
		var base_bar = HP_BAR_SCENE.instantiate()
		add_child(base_bar)
		base_bar.bar_width = 80
		base_bars[player] = base_bar
		
	for player in BASE_POSITIONS:
		var effect = IMPACT_SCENE.instantiate()
		add_child(effect)
		effect.position = GridUtils.cell_to_pixel(BASE_POSITIONS[player]) + Vector2(64, 40)
		base_effects[player] = effect
	blue_base.damage_state_changed.connect(_on_base_state_changed)
	red_base.damage_state_changed.connect(_on_base_state_changed)
	
	coin_flip()

func _draw() -> void:
	draw_flag_zone()
		
		
	var marks = highlight_tiles()
	for tile in marks:
		var rect = Rect2(GridUtils.cell_to_pixel(tile), Vector2(64, 64))
		if marks[tile] == HIGHLIGHT_ATTACK:
			draw_rect(rect, marks[tile], false, 3.0)
		else:
			draw_rect(rect.grow(-2), marks[tile])

		
	if selected_unit_index != -1:
			var pos = GridUtils.cell_to_pixel(units[selected_unit_index]["position"])
			draw_rect(Rect2(pos, Vector2(64, 64)), Color.YELLOW, false, 3.0)

func occupied_tiles() -> Array:
	var tiles = base_tiles(1) + base_tiles(2) + Obstacles.TILES
	for unit in units:
		tiles.append(unit["position"])
	return tiles

func _on_place_unit(tile: Vector2i) -> void:
	if game_over : return
	
	# figure out whose turn it is
	var current_player = TurnManager.current_player

	# look up that player's base position
	var deploy_zone = base_deploy_tiles(current_player)

	# if clicked tile is not in that list
	if tile not in deploy_zone:
		show_message("Deploy next to your own base")
	else: # if okat to deploy
		if tile in occupied_tiles():
			show_message("That tile is taken")
			return

		if count_total_units(current_player) >= MAX_UNITS_PER_PLAYER:
			show_message("You already have 6 units")
			return

		# check unit cost
		var unit = UnitData.get_stats(selected_deploy_type)
		var cost = unit["cost"]

		# try to purchase
		if !player_economy.spend_coins(current_player, cost):
			show_message("Not enough coins")
			return
		else:
			var bar = HP_BAR_SCENE.instantiate()
			bar.z_index = 1 # above the unit picture
			add_child(bar)
			units.append({
				"player": current_player,
				"type": selected_deploy_type,
				"position": tile,
				"hp": unit["hp"],
				"acted": true, # a new unit waits until your next turn
				"moved": true,
				"bar": bar,
				"sprite": make_sprite(current_player, selected_deploy_type, tile),
			})
			Sfx.play(["deploy", "deploy_2"].pick_random())

			queue_redraw() # to make the cicle appear

func _on_player_changed(player: int) -> void:
	if not match_ready:
		return # the coin flip starts the match, that is not a finished turn

	turn_counter.complete_turn()
	if game_over: return

	# each player's first turn uses only the starting bank (250)
	if turn_counter.get_completed_turns() >= 2:
		player_economy.give_passive_income(player, turn_counter.get_completed_turns() + 1)

func _on_base_destroyed(player: int) -> void:
	var winner = 1 if player == 2 else 2
	finish_game("Player %d wins!" % winner)

func _on_attack_unit(tile: Vector2i) -> void:
	if game_over : return
	
	var current_player = TurnManager.current_player
	
	if selected_unit_index == -1:
		# nothing selected yet, try to select a unit at this tile
		for i in range(units.size()):
			if units[i]["position"] == tile and units[i]["player"] == current_player:
				selected_unit_index = i
				print("Selected unit at  ", tile)
				queue_redraw()
				return
		print("No unit of yours there to select")
	else:
		# reselect (friendly unit)
		for i in range(units.size()):
			if units[i]["position"] == tile and units[i]["player"] == current_player and i != selected_unit_index:
				selected_unit_index = i
				print("Selected unit at ", tile)
				queue_redraw()
				return
				
		if units[selected_unit_index]["acted"]:
			show_message("This unit already attacked")
			return

		var other_player = 1 if current_player == 2 else 2
		
		if tile in base_tiles(other_player):
			var i = selected_unit_index
			if base_in_range(units[i]["position"], other_player, UnitData.get_stats(units[i]["type"])["range"]):
				var enemy_base = blue_base if other_player == 1 else red_base
				units[i]["acted"] = true
				enemy_base.take_damage(UnitData.get_stats(units[i]["type"])["atk"])
				var hit_time = strike(units[i], tile)
				get_tree().create_timer(hit_time).timeout.connect(Sfx.play.bind("base_hit"))


				selected_unit_index = -1
				queue_redraw()
				return
			
		var attacker_index = selected_unit_index
		var attacker_type = units[attacker_index]["type"]
		var attacker_stats = UnitData.get_stats(attacker_type)
		
		for i in range(units.size()):
			
			if units[i]["position"] == tile and units[i]["player"] == other_player:
				
				if AttackRange.can_attack(units[attacker_index]["position"], tile, attacker_stats["range"]):
					var damage = Damage.calculate_damage(attacker_type, units[i]["type"], attacker_stats["atk"])
					units[attacker_index]["acted"] = true
					units[i]["hp"] -= damage
					var hit_time = strike(units[attacker_index], tile)
					flash_unit(units[i], hit_time)


					if units[i]["hp"] <= 0:
						var bonus = player_economy.get_kill_bonus(units[i]["type"])
						player_economy.add_coins(current_player, bonus)
						Sfx.play("coin")
						units[i]["bar"].queue_free()
						remove_later(units[i], hit_time)

						units.erase(units[i])
						print("Dealt damage, Unit removed")
						selected_unit_index = -1
						queue_redraw()
						return
					else:
						print("Dealt damage")
						selected_unit_index = -1
						queue_redraw()
						return
				else:
					show_message("Out of range")
					queue_redraw()
					return

		print("No target here ", tile)

func _on_move_unit(tile: Vector2i) -> void:
	if game_over : return
	
	var current_player = TurnManager.current_player
	
	if selected_unit_index == -1:
		# nothing selected yet, try to select a unit at this tile
		for i in range(units.size()):
			if units[i]["position"] == tile and units[i]["player"] == current_player:
				selected_unit_index = i
				queue_redraw()
				print("Selected unit at  ", tile)
				return
		print("No unit of yours there to select")
	else:
		# reselect (friendly unit)
		for i in range(units.size()):
			if units[i]["position"] == tile and units[i]["player"] == current_player and i != selected_unit_index:
				selected_unit_index = i
				queue_redraw()
				print("Selected unit at ", tile)
				return
				
		if tile in occupied_tiles():
			show_message("Can't move there")
			return

		var moving_index = selected_unit_index
		var mover = units[moving_index]
		if mover["moved"]:
			show_message("This unit already moved")
			return

		var path = MovementRange.find_path(
			mover["position"],
			tile,
			occupied_tiles(),
			MovementRange.get_movement_range(mover["type"])
		)
		if path.is_empty():
			show_message("Can't move there")
			return

		mover["position"] = tile
		mover["moved"] = true
		walk(mover, path)

		print("Move unit to ", tile)
		if TurnManager.get_current_phase() != "Command" or mover["acted"]:
			selected_unit_index = -1
		queue_redraw()

func _on_phase_changed(player: int, phase: String) -> void:
	update_buttons(player)
	selected_unit_index = -1
	queue_redraw()
	
	if phase == "Income":
		for unit in units:
			if unit["player"] == player:
				unit["acted"] = false
				unit["moved"] = false
		pay_flag(player)

	if phase == "End":
		apply_base_damage(player)
	
	if phase == "Income" or phase == "End":
		TurnManager.advance_phase()


func count_total_units(player: int) -> int:
	var count = 0
	for unit in units:
		if unit["player"] == player:
			count += 1
	return count

func update_hud() -> void:
	phase_hud.text = "%s" % [TurnManager.PHASES[TurnManager.current_phase_index]]
	player1_hud.text = player_text(1, blue_base.base_hp)
	player2_hud.text = player_text(2, red_base.base_hp)
	# the player whose turn it is stays bright, the other one is darker
	player1_hud.modulate = Color.WHITE if TurnManager.current_player == 1 else INACTIVE_TINT
	player2_hud.modulate = Color.WHITE if TurnManager.current_player == 2 else INACTIVE_TINT
	# turns left before the 40-turn limit (each player's turn counts as one)
	turn_label.text = "Turns left\n%d" % (turn_counter.MAX_TURNS - turn_counter.get_completed_turns())

	# stats of the clicked unit, shown above it (hidden when nothing is selected)
	if selected_unit_index == -1:
		unit_info.visible = false
		action_icons.visible = false
	else:
		var unit = units[selected_unit_index]
		var stats = UnitData.get_stats(unit["type"])
		unit_info.text = "HP %d/%d" % [unit["hp"], stats["hp"]]
		unit_info.reset_size() # fit the box to the text
		var unit_pos = unit["sprite"].get_global_transform_with_canvas().origin # the unit on the screen
		unit_info.position = unit_pos + Vector2(-unit_info.size.x / 2, -unit_info.size.y - 45)
		if unit_info.position.y < 0:
			unit_info.position.y = unit_pos.y + 40 # top row: show it under the unit instead
		show_action_icons(unit, unit_pos)
		unit_info.visible = true


func player_text(player: int, base_hp: int) -> String:
	var text = "Player %d\n[img=24]%s[/img] %d\nBase HP: %d" % [player, COIN_ICON_PATH, player_economy.get_coins(player), base_hp]
	return text + flag_line(player)

func flag_line(player: int) -> String:
	# one more HUD line: shows who gets the flag reward at the start of their turn
	var holder = flag_holder()
	if holder == player:
		var flag = FLAG_PICTURES[player].resource_path
		return "\n[img height=30]%s[/img] [pulse freq=1.5 color=#ffffff40][color=gold]Flag +%d / -%d[/color][/pulse]" % [flag, FLAG_COINS, FLAG_DAMAGE]
	if holder == 0 and flag_contested():
		return "\n[color=gray]Flag tied[/color]"
	return ""

func flag_contested() -> bool:
	# both players stand in the zone and the Tank rule did not pick one
	var teams = {}
	for unit in units:
		if unit["position"] in FLAG_TILES:
			teams[unit["player"]] = true
	return teams.size() == 2

func _on_pick(kind: String) -> void:
	Sfx.play("click")
	selected_deploy_type = kind
	for b in picker.get_children():
		b.modulate = Color.WHITE if b.name == kind else Color(0.6, 0.6, 0.6)

func apply_base_damage(player: int) -> void:
	var enemy = 1 if player == 2 else 2
	var survivors = []
	for unit in units:
		if unit["player"] == player:
			if unit["position"] in base_deploy_tiles(enemy):
				unit["hp"] -= BaseAttack.BASE_DAMAGE
				base_shoot(enemy, unit)
			if unit["hp"] <= 0:
				unit["bar"].queue_free()
				remove_later(unit, FIREBALL_TIME)
				continue
		survivors.append(unit)
	units = survivors
	selected_unit_index = -1
	queue_redraw()

func army_value(player: int) -> int:
	var total = 0
	for unit in units:
		if unit["player"] == player:
			total += UnitData.get_stats(unit["type"])["cost"]
	return total

func _on_turn_limit() -> void:
	var winner = 0
	if blue_base.base_hp > red_base.base_hp:
		winner = 1
	elif red_base.base_hp > blue_base.base_hp:
		winner = 2
	elif army_value(1) > army_value(2):
		winner = 1
	elif army_value(2) > army_value(1):
		winner = 2

	finish_game("Draw!" if winner == 0 else "Player %d wins!" % winner)

func update_bar(unit: Dictionary) -> void:
	var bar = unit["bar"]
	# follow the picture, so the bar walks with the unit
	var key = "%d_%s" % [unit["player"], unit["type"]]
	bar.position = unit["sprite"].position + Vector2(-28, 50 - UNIT_LOOK[key]["y"])
	var max_hp = UnitData.get_stats(unit["type"])["hp"]
	if bar.current_hp != unit["hp"] or bar.maximum_hp != max_hp:
		bar.set_hp(unit["hp"], max_hp)
	bar.visible = unit["hp"] < max_hp # full-health units show no bar

func update_base_bars() -> void:
	for player in base_bars:
		var base = blue_base if player == 1 else red_base
		var bar = base_bars[player]
		bar.position = GridUtils.cell_to_pixel(BASE_POSITIONS[player]) + Vector2(24, -20)
		if bar.current_hp != base.base_hp:
			bar.set_hp(base.base_hp, base.MAX_BASE_HP)

# The stats of a unit type, in a box above its button while the mouse is on it.
func show_button_info(button: Button) -> void:
	var stats = UnitData.get_stats(String(button.name))
	button_info.text = "%s\nHP %d   ATK %d\nMove %d   Range %d" % [
		String(button.name).capitalize(), stats["hp"], stats["atk"], stats["move"], stats["range"]]
	button_info.reset_size() # fit the box to the text
	# centred above the button, 8 px gap
	button_info.position = button.global_position + Vector2((button.size.x - button_info.size.x) / 2, -button_info.size.y - 8)
	button_info.visible = true

func hide_button_info() -> void:
	button_info.visible = false

func end_turn() -> void:
	if game_over : return
	if busy > 0:
		show_message("Wait until the unit finishes")
		return
	Sfx.play("click")
	TurnManager.advance_phase()

func finish_game(text: String) -> void:
	if game_over:
		return # already ended, don't play the end sound twice
	game_over = true
	music.stop()
	Sfx.play("endgame")
	
	selected_unit_index = -1
	winner_label.text = text
	winner_label.visible = true
	play_again_button.visible = true
	end_turn_button.disabled = true
	queue_redraw()

func highlight_tiles() -> Dictionary:
	# {tile: color} for what the current player can do right now
	var result = {}
	if game_over:
		return result
	var player = TurnManager.current_player
	var phase = TurnManager.get_current_phase()
	if phase == "Command":
		if selected_unit_index == -1:
			var taken = occupied_tiles()
			for tile in base_deploy_tiles(player):
				if tile not in taken:
					result[tile] = HIGHLIGHT_DEPLOY
		else:
			var unit = units[selected_unit_index]
			if not unit["moved"]:
				for tile in reachable_tiles(unit):
					result[tile] = HIGHLIGHT_MOVE
			if not unit["acted"]:
				for tile in attack_targets(unit):
					result[tile] = HIGHLIGHT_ATTACK
	elif phase == "Deploy":
		var taken = occupied_tiles()
		for tile in base_deploy_tiles(player):
			if tile not in taken:
				result[tile] = HIGHLIGHT_DEPLOY
	elif selected_unit_index != -1:
		var unit = units[selected_unit_index]
		if phase == "Move" and not unit["moved"]:
			for tile in reachable_tiles(unit):
				result[tile] = HIGHLIGHT_MOVE
		elif phase == "Act" and not unit["acted"]:
			for tile in attack_targets(unit):
				result[tile] = HIGHLIGHT_ATTACK
	return result

func reachable_tiles(unit: Dictionary) -> Array:
	var tiles = []
	var blocked = occupied_tiles()
	var steps = MovementRange.get_movement_range(unit["type"])
	for x in range(GridUtils.GRID_COLS):
		for y in range(GridUtils.GRID_ROWS):
			var tile = Vector2i(x, y)
			if not MovementRange.find_path(unit["position"], tile, blocked, steps).is_empty():
				tiles.append(tile)
	return tiles

func attack_targets(unit: Dictionary) -> Array:
	var tiles = []
	var attack_range = UnitData.get_stats(unit["type"])["range"]
	var enemy = 1 if unit["player"] == 2 else 2
	for other in units:
		if other["player"] == enemy and AttackRange.can_attack(unit["position"], other["position"], attack_range):
			tiles.append(other["position"])
	if base_in_range(unit["position"], enemy, attack_range):
		tiles += base_tiles(enemy)
	return tiles

func show_message(text: String) -> void:
	message_label.text = text
	message_label.reset_size() # shrink the box to fit the new text
	message_label.position = (get_viewport_rect().size - message_label.size) / 2

	message_label.visible = true
	var timer = get_tree().create_timer(MESSAGE_TIME)
	message_timer = timer
	await timer.timeout
	if message_timer == timer:  # a newer message keeps showing
		message_label.visible = false

func _on_base_state_changed(player: int, state: String) -> void:
	base_effects[player].set_base_state(state)

func is_done(unit: Dictionary) -> bool:
	# grey when the unit has nothing left to do in this phase
	if unit["player"] != TurnManager.current_player:
		return false
	var phase = TurnManager.get_current_phase()
	if phase == "Command":
		return unit["moved"] and unit["acted"]
	return (phase == "Move" and unit["moved"]) or (phase == "Act" and unit["acted"])

func shoot(from_tile: Vector2i, to_tile: Vector2i, player: int) -> void:
	Sfx.play("arrow")
	
	# humans shoot an arrow, the monster shark throws a harpoon
	var projectile = (ARROW_SCENE if player == 1 else HARPOON_SCENE).instantiate()

	add_child(projectile)
	projectile.z_index = 5
	var center = Vector2(32, 32)
	var from_pos = to_global(GridUtils.cell_to_pixel(from_tile) + center)
	var to_pos = to_global(GridUtils.cell_to_pixel(to_tile) + center)
	projectile.fire(from_pos, to_pos)

func base_shoot(player: int, unit: Dictionary) -> void:
	Sfx.play("fireball")
	var projectile = PROJECTILE_SCENE.instantiate()
	add_child(projectile)
	projectile.z_index = 5
	projectile.scale = Vector2(0.2, 0.2) # the fireball picture is 429 px wide
	projectile.speed = 250.0 # the target is close, so fly slower
	var from_pos = to_global(GridUtils.cell_to_pixel(BASE_POSITIONS[player]) + Vector2(64, 64))
	var to_pos = to_global(GridUtils.cell_to_pixel(unit["position"]) + Vector2(32, 32))
	projectile.fire(from_pos, to_pos)
	await projectile.hit
	flash_unit(unit)

func base_tiles(player: int) -> Array:
	# the base covers a 2x2 block, BASE_POSITIONS is its top-left tile
	var corner = BASE_POSITIONS[player]
	return [corner, corner + Vector2i(1, 0), corner + Vector2i(0, 1), corner + Vector2i(1, 1)]

func base_deploy_tiles(player: int) -> Array:
	# every tile on the board that touches the base block
	var block = base_tiles(player)
	var result = []
	for tile in block:
		for next in Deployment.get_adjacent_tiles(tile):
			if GridUtils.is_cell_inside(next) and next not in block and next not in result:
				result.append(next)
	return result

func base_in_range(from_tile: Vector2i, player: int, attack_range: int) -> bool:
	for tile in base_tiles(player):
		if AttackRange.can_attack(from_tile, tile, attack_range):
			return true
	return false

func update_buttons(player: int) -> void:
	# buttons and pictures in the color of the player whose turn it is
	end_turn_button.theme = BUTTON_THEMES[player]
	picker.theme = BUTTON_THEMES[player]
	
	for button in picker.get_children():
		var kind = String(button.name)
		var icon = AtlasTexture.new()
		icon.atlas = AVATARS["%d_%s" % [player, kind]]
		icon.region = AVATAR_CROP
		button.icon = icon

	var ribbon = phase_hud.get_theme_stylebox("normal") as StyleBoxTexture
	ribbon.texture = RIBBON_TEXTURES[player]

func make_sprite(player: int, type: String, tile: Vector2i) -> AnimatedSprite2D:
	var key = "%d_%s" % [player, type]
	var sprite = UNIT_SCENE.instantiate()
	sprite.sprite_frames = UNIT_FRAMES[key]
	sprite.scale = Vector2.ONE * UNIT_LOOK[key]["scale"]
	face(sprite, key, player == 2) # red units look left, toward the blue base
	add_child(sprite)
	sprite.position = sprite_position(player, type, tile)
	sprite.play("idle")
	sprite.frame = randi() % sprite.sprite_frames.get_frame_count("idle")
	return sprite

func sprite_position(player: int, type: String, tile: Vector2i) -> Vector2:
	return GridUtils.cell_to_pixel(tile) + Vector2(32, UNIT_LOOK["%d_%s" % [player, type]]["y"])

func update_sprite(unit: Dictionary) -> void:
	# grey when done, red for a moment when hit
	var tint = DONE_TINT if is_done(unit) else Color.WHITE
	if unit.get("flash", false):
		tint = Color(1, 0.3, 0.3)
	unit["sprite"].modulate = tint

func face(sprite: AnimatedSprite2D, key: String, left: bool) -> void:
	sprite.flip_h = left
	# the side shift must flip with the picture
	sprite.offset.x = UNIT_LOOK[key]["x"] if left else -UNIT_LOOK[key]["x"]

func walk(unit: Dictionary, path: Array) -> void:
	# the rules already moved the unit, this only moves the picture tile by tile
	var sprite = unit["sprite"]
	var key = "%d_%s" % [unit["player"], unit["type"]]
	var tween = sprite.create_tween() # stops by itself if the sprite is freed
	sprite.play("run")
	wait_for(WALK_TIME * path.size())
	
	var steps = Sfx.play("footsteps", -6.0)
	if steps:
		# stop the loop when the walk is done
		get_tree().create_timer(WALK_TIME * path.size()).timeout.connect(steps.stop)
	
	var last_x = sprite.position.x
	for tile in path:
		var target = sprite_position(unit["player"], unit["type"], tile)
		if target.x != last_x:
			tween.tween_callback(face.bind(sprite, key, target.x < last_x))
			last_x = target.x
		tween.tween_property(sprite, "position", target, WALK_TIME)
	await tween.finished
	face(sprite, key, unit["player"] == 2)
	sprite.play("idle")

func flash_unit(unit: Dictionary, delay := 0.0) -> void:
	if delay > 0:
		await get_tree().create_timer(delay).timeout # wait until the hit lands
	unit["flash"] = true
	Sfx.play_first(["hit_" + unit["type"], "hit"])

	queue_redraw()
	await get_tree().create_timer(FLASH_TIME_UNIT).timeout
	unit["flash"] = false
	queue_redraw()

func strike(attacker: Dictionary, target_tile: Vector2i) -> float:
	# plays the attack toward the target and returns the seconds until the hit lands
	var sprite = attacker["sprite"]
	var key = "%d_%s" % [attacker["player"], attacker["type"]]
	var target_x = sprite_position(attacker["player"], attacker["type"], target_tile).x
	if target_x != sprite.position.x:
		face(sprite, key, target_x < sprite.position.x)
	sprite.play("attack")
	if attacker["type"] != "ranged": Sfx.play("sword")
	sprite.animation_finished.connect(end_attack.bind(attacker), CONNECT_ONE_SHOT)

	var frames = sprite.sprite_frames
	var hit_time = frames.get_frame_count("attack") / frames.get_animation_speed("attack") * HIT_POINT
	if attacker["type"] == "ranged":
		# the arrow (or harpoon) leaves at the hit point and still has to fly
		get_tree().create_timer(hit_time).timeout.connect(shoot.bind(attacker["position"], target_tile, attacker["player"]))
		var distance = (GridUtils.cell_to_pixel(target_tile) - GridUtils.cell_to_pixel(attacker["position"])).length()
		hit_time += distance / ARROW_SPEED
	wait_for(hit_time + 0.3)
	return hit_time

func wait_for(seconds: float) -> void:
	# End Turn is blocked until this animation is over (a timer, so it also ends if the unit dies)
	busy += 1
	get_tree().create_timer(seconds).timeout.connect(not_busy)

func not_busy() -> void:
	busy -= 1

func end_attack(unit: Dictionary) -> void:
	var key = "%d_%s" % [unit["player"], unit["type"]]
	face(unit["sprite"], key, unit["player"] == 2)
	unit["sprite"].play("idle")

func remove_later(unit: Dictionary, delay: float) -> void:

	var sprite = unit["sprite"]
	await get_tree().create_timer(delay).timeout
	if not is_instance_valid(sprite):
		return
	sprite.stop()
	Sfx.play_first(["death_%d" % unit["player"], "death"])
	# a puff of dust where the unit falls
	var dust = Sprite2D.new()
	dust.texture = DUST
	dust.hframes = 8
	dust.scale = Vector2(1.5, 1.5)
	dust.position = sprite.position + Vector2(0, 10)
	dust.z_index = 2 # in front of the unit picture
	add_child(dust)
	var puff = dust.create_tween()
	puff.tween_property(dust, "frame", 7, DEATH_TIME) # play frames 0 to 7 over the fade
	puff.tween_callback(dust.queue_free)


	var tween = sprite.create_tween().set_parallel()
	tween.tween_property(sprite, "modulate", Color(1, 0.3, 0.3, 0), DEATH_TIME) # turn red and fade out
	tween.tween_property(sprite, "position:y", sprite.position.y + 10, DEATH_TIME) # sink a little
	tween.chain().tween_callback(sprite.queue_free)

func add_cost(button: Button, cost: int) -> void:
	# coin picture + price on the right side of the button, the avatar is on the left
	button.text = ""
	var label = RichTextLabel.new()
	label.bbcode_enabled = true
	label.fit_content = true
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.scroll_active = false
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE # clicks go to the button
	label.add_theme_font_override("normal_font", button.get_theme_font("font"))
	label.add_theme_font_size_override("normal_font_size", 18)
	label.text = "[img=18]%s[/img] %d" % [COIN_ICON_PATH, cost]
	label.position = Vector2(52, 14)
	button.add_child(label)

func make_obstacles() -> void:
	for i in Obstacles.TILES.size():
		var n = i % obstacle_pictures.size()
		var texture = obstacle_pictures[n]
		var size = obstacle_sizes[n] if n < obstacle_sizes.size() else Vector2(80, 80)
		var shift = obstacle_shifts[n] if n < obstacle_shifts.size() else Vector2.ZERO
		var frame_size = texture.get_height() # frames are squares
		var sprite = Sprite2D.new()
		sprite.texture = texture
		sprite.hframes = texture.get_width() / frame_size
		sprite.scale = size / frame_size
		sprite.position = GridUtils.cell_to_pixel(Obstacles.TILES[i]) + Vector2(32, 32) + shift
		sprite.show_behind_parent = true # under the highlights and the units
		add_child(sprite)
		obstacle_sprites.append(sprite)

func make_bases() -> void:
	for player in BASE_POSITIONS:
		var look = {
			1: {"texture": blue_base_picture, "frames": blue_base_frames, "scale": blue_base_scale, "drop": blue_base_drop},
			2: {"texture": red_base_picture, "frames": red_base_frames, "scale": red_base_scale, "drop": red_base_drop},}[player]
		var sprite = Sprite2D.new()
		sprite.texture = look["texture"]
		sprite.hframes = look["frames"]
		sprite.scale = Vector2.ONE * look["scale"]
		sprite.centered = false # position = top-left corner of the picture
		var size = Vector2(look["texture"].get_width() / look["frames"], look["texture"].get_height()) * look["scale"]
		# stand on the bottom of the 2x2 block, "drop" skips the empty rows under the picture
		sprite.position = GridUtils.cell_to_pixel(BASE_POSITIONS[player]) + Vector2(64 - size.x / 2, 128 - size.y + look["drop"])
		sprite.show_behind_parent = true # under the highlights and the units
		add_child(sprite)
		base_sprites[player] = sprite

func coin_flip() -> void:
	# the scroll in the middle shows the flip, then the first player
	winner_label.text = "Flipping the coin..."
	winner_label.visible = true
	Sfx.play("coin")
	await get_tree().create_timer(1.2).timeout
	var first = randi_range(1, 2)
	# the second player starts with a few extra coins (the first player reaches the flag first)
	player_economy.add_coins(3 - first, SECOND_PLAYER_BONUS)
	winner_label.text = "Player %d goes first!" % first
	Sfx.play("coin")
	await get_tree().create_timer(1.5).timeout
	winner_label.visible = false
	TurnManager.start_match(first)
	match_ready = true

func _on_play_again() -> void:
	Sfx.play("click")
	TurnManager.reset() # the autoload is not reloaded with the scene, so reset it by hand
	get_tree().reload_current_scene()

# ---------- Command phase and flag zone (Change Request 3) ----------

func _on_command(tile: Vector2i) -> void:
	# one click: select your unit, attack, move, or deploy
	if game_over:
		return
	var player = TurnManager.current_player
	for i in range(units.size()):
		if units[i]["position"] == tile and units[i]["player"] == player:
			selected_unit_index = i
			queue_redraw()
			return
	if selected_unit_index != -1:
		var unit = units[selected_unit_index]
		if not unit["acted"] and tile in attack_targets(unit):
			_on_attack_unit(tile)
			return
		if not unit["moved"] and tile in reachable_tiles(unit):
			_on_move_unit(tile)
			return
		if tile in attack_targets(unit) or tile in reachable_tiles(unit):
			show_message("This unit already acted")
			return
	if tile in base_deploy_tiles(player):
		_on_place_unit(tile)
		return
	selected_unit_index = -1
	queue_redraw()

func flag_holder() -> int:
	# 0 = nobody. Alone in the zone = yours. Both sides in it = nobody,
	# unless only one side has a Tank there.
	var inside = {1: false, 2: false}
	var tank = {1: false, 2: false}
	for unit in units:
		if unit["position"] in FLAG_TILES:
			inside[unit["player"]] = true
			if unit["type"] == "tank":
				tank[unit["player"]] = true
	if inside[1] and not inside[2]:
		return 1
	if inside[2] and not inside[1]:
		return 2
	if inside[1] and inside[2] and tank[1] != tank[2]:
		return 1 if tank[1] else 2
	return 0

func pay_flag(player: int) -> void:
	# at the start of your turn: hold the flag = coins + damage to the enemy base
	if game_over or flag_holder() != player:
		return
	player_economy.add_coins(player, FLAG_COINS)
	var enemy_base = red_base if player == 1 else blue_base
	enemy_base.take_damage(FLAG_DAMAGE)
	show_message("Flag held: +%d coins, enemy base -%d" % [FLAG_COINS, FLAG_DAMAGE])

func draw_flag_zone() -> void:
	# grass around the pond: the shore pieces of the tileset (the light border faces
	# the water, like the island edges). The water itself is the pond node under this.
	var top_left = GridUtils.cell_to_pixel(FLAG_TILES[0])
	var size = Vector2(64, 64)
	# shore piece in the tileset (x, y) -> where it goes, next to the pond
	var shore = {
		Vector2(1, 2): [Vector2(0, -1), Vector2(1, -1)], # grass above, border at the bottom
		Vector2(1, 0): [Vector2(0, 2), Vector2(1, 2)], # grass below, border at the top
		Vector2(2, 1): [Vector2(-1, 0), Vector2(-1, 1)], # grass on the left, border on the right
		Vector2(0, 1): [Vector2(2, 0), Vector2(2, 1)],} # grass on the right, border on the left
	for piece in shore:
		for cell in shore[piece]:
			var where = top_left + cell * 64
			if piece == Vector2(1, 2): # top shore comes down a bit, so the stones sit in the middle
				draw_texture_rect_region(FLAG_SHORE, Rect2(where, Vector2(64, FLAG_TOP_CUT)), Rect2(Vector2(64, 64), Vector2(64, FLAG_TOP_CUT)))
				where.y += FLAG_TOP_CUT
			if piece == Vector2(1, 0): # bottom shore goes down a bit: more water at the bottom
				where.y += FLAG_BOTTOM_ADD
			draw_texture_rect_region(FLAG_SHORE, Rect2(where, size), Rect2(piece * 64, size))
	# grass over the top of the side borders too, so the corners line up with the cut
	for cell in [Vector2(-1, 0), Vector2(2, 0)]:
		draw_texture_rect_region(FLAG_SHORE, Rect2(top_left + cell * 64, Vector2(64, FLAG_TOP_CUT)), Rect2(Vector2(64, 64), Vector2(64, FLAG_TOP_CUT)))
	# the side borders go down with the bottom shore (only the border part of the piece)
	var below = top_left + Vector2(0, 128)
	draw_texture_rect_region(FLAG_SHORE, Rect2(below + Vector2(-16, 0), Vector2(16, FLAG_BOTTOM_ADD)), Rect2(Vector2(2 * 64 + 48, 96), Vector2(16, FLAG_BOTTOM_ADD)))
	draw_texture_rect_region(FLAG_SHORE, Rect2(below + Vector2(128, 0), Vector2(16, FLAG_BOTTOM_ADD)), Rect2(Vector2(0, 96), Vector2(16, FLAG_BOTTOM_ADD)))
	if flag_pole:
		flag_pole.texture = FLAG_PICTURES[flag_holder()]

func make_flag_pond() -> void:
	# the water: a plus shape (the pond + the shore tiles around it), drawn under the
	# shore pieces. It clips its children, so the foam only shows inside the water.
	var t = GridUtils.cell_to_pixel(FLAG_TILES[0])
	var pond = Polygon2D.new()
	pond.polygon = PackedVector2Array([
		t + Vector2(0, -64), t + Vector2(128, -64), t + Vector2(128, 0), t + Vector2(192, 0),
		t + Vector2(192, 128), t + Vector2(128, 128), t + Vector2(128, 192), t + Vector2(0, 192),
		t + Vector2(0, 128), t + Vector2(-64, 128), t + Vector2(-64, 0), t + Vector2(0, 0)])
	pond.texture = FLAG_WATER
	pond.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	pond.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	pond.show_behind_parent = true # under the shore pieces drawn in draw_flag_zone()
	add_child(pond)
	# moving foam along the shore, like around the island
	for cell in [Vector2(0, -1), Vector2(1, -1), Vector2(0, 2), Vector2(1, 2),
			Vector2(-1, 0), Vector2(-1, 1), Vector2(2, 0), Vector2(2, 1)]:
		var foam = FOAM_SCENE.instantiate()
		foam.position = t + cell * 64 + Vector2(32, 32)
		if cell.y == -1:
			foam.position.y += FLAG_TOP_CUT # follows the shore that came down
		elif cell.y == 2:
			foam.position.y += FLAG_BOTTOM_ADD
		pond.add_child(foam)

func make_flag_pool() -> void:
	make_flag_pond()
	# a stone on each flag tile, under the feet of a unit standing there,
	# and the flag on a small stone in the middle
	for cell in FLAG_TILES:
		add_flag_decor(FLAG_STONE, GridUtils.cell_to_pixel(cell) + FLAG_STONE_SPOT, FLAG_STONE_SIZE)
	var middle = GridUtils.cell_to_pixel(FLAG_TILES[3]) # where the 4 tiles meet
	add_flag_decor(FLAG_SMALL_STONE, middle + Vector2(0, 4))
	flag_pole = Sprite2D.new()
	flag_pole.texture = FLAG_PICTURES[0]
	flag_pole.centered = false
	flag_pole.offset = Vector2(-4, -36) # the bottom of the pole stands on the stone
	flag_pole.scale = Vector2(1.7, 1.7)
	flag_pole.position = middle + Vector2(0, 6)
	add_child(flag_pole)

func add_flag_decor(frames: SpriteFrames, where: Vector2, size := 1.0) -> void:
	var sprite = AnimatedSprite2D.new()
	sprite.scale = Vector2(size, size)
	sprite.sprite_frames = frames
	sprite.position = where
	add_child(sprite)
	sprite.play()

func show_action_icons(unit: Dictionary, unit_pos: Vector2) -> void:
	# sword = can still attack, arrow = can still move; dark = already used this turn
	var mine = unit["player"] == TurnManager.current_player and TurnManager.get_current_phase() == "Command"
	action_icons.visible = mine
	if not mine:
		return
	attack_icon.modulate = USED_TINT if unit["acted"] else Color.WHITE
	move_icon.modulate = USED_TINT if unit["moved"] else Color.WHITE
	action_icons.position.x = unit_pos.x - action_icons.size.x / 2
	action_icons.position.y = unit_info.position.y - action_icons.size.y - 2 # on top of the HP box
	if action_icons.position.y < 0:
		action_icons.position.y = unit_info.position.y + unit_info.size.y + 2 # top row: under the HP box

func is_my_unit(tile: Vector2i) -> bool:
	for unit in units:
		if unit["position"] == tile and unit["player"] == TurnManager.current_player:
			return true
	return false
