extends Node2D

const MAX_UNITS_PER_PLAYER = 6
const PLAYER_NAMES = {1: "Human", 2: "Monster"}
const BASE_POSITIONS = {1: Vector2i(0, 0), 2: Vector2i(10, 6)}
const FLAG_TILES = [Vector2i(5, 3), Vector2i(6, 3), Vector2i(5, 4), Vector2i(6, 4)]
const FLAG_COINS = 40
const FLAG_DAMAGE = 15
const SECOND_PLAYER_BONUS = 30

const HP_BAR_SCENE = preload("res://scenes/HpBar.tscn")
const IMPACT_SCENE = preload("res://scenes/impact.tscn")
const UNIT_SCENE = preload("res://scenes/unit.tscn")
const FOAM_SCENE = preload("res://scenes/foam.tscn")
const FIREBALL_SCENE = preload("res://scenes/projectile.tscn")
const ARROW_SCENE = preload("res://scenes/arrow.tscn")
const HARPOON_SCENE = preload("res://scenes/harpoon.tscn")

const UNIT_FRAMES = {
	"1_melee": preload("res://assets/Units/blue_melee_frames.tres"),
	"2_melee": preload("res://assets/Units/red_melee_frames.tres"),
	"1_ranged": preload("res://assets/Units/blue_ranged_frames.tres"),
	"2_ranged": preload("res://assets/Units/red_ranged_frames.tres"),
	"1_tank": preload("res://assets/Units/blue_tank_frames.tres"),
	"2_tank": preload("res://assets/Units/red_tank_frames.tres"),
}
const UNIT_LOOK = {
	"1_melee": {"scale": 0.68, "y": 28, "x": 0},
	"1_ranged": {"scale": 0.88, "y": 21, "x": 0},
	"1_tank": {"scale": 0.88, "y": 21, "x": 0},
	"2_melee": {"scale": 1.0, "y": 20, "x": 0},
	"2_ranged": {"scale": 0.88, "y": 19, "x": -12},
	"2_tank": {"scale": 0.68, "y": 17, "x": -13},
}
const AVATARS = {
	"1_melee": preload("res://assets/UI Elements/UI Elements/Human Avatars/Avatars_02.png"),
	"1_ranged": preload("res://assets/UI Elements/UI Elements/Human Avatars/Avatars_03.png"),
	"1_tank": preload("res://assets/UI Elements/UI Elements/Human Avatars/Avatars_01.png"),
	"2_melee": preload("res://assets/Units/Red/Melee/Skull_Avatar.png"),
	"2_ranged": preload("res://assets/Units/Red/Ranged/Harpoon Shark_Avatar.png"),
	"2_tank": preload("res://assets/Units/Red/Tank/Minotaur_Avatar.png"),
}
const BUTTON_THEMES = {
	1: preload("res://assets/ui_blue.tres"),
	2: preload("res://assets/ui_red.tres"),
}
const RIBBON_TEXTURES = {
	1: preload("res://assets/UI Elements/UI Elements/Ribbons/Ribbon_Blue.png"),
	2: preload("res://assets/UI Elements/UI Elements/Ribbons/Ribbon_Red.png"),
}
const FLAG_PICTURES = {
	0: preload("res://assets/UI Elements/Flag/flag_white.png"),
	1: preload("res://assets/UI Elements/Flag/flag_blue.png"),
	2: preload("res://assets/UI Elements/Flag/flag_red.png"),
}
const DUST = preload("res://assets/Particle FX/Dust_01.png")
const FLAG_WATER = preload("res://assets/Terrain/Tileset/Water Background color.png")
const FLAG_SHORE = preload("res://assets/Terrain/Tileset/Tilemap_color3.png")
const FLAG_STONE = preload("res://assets/Decor Frames/water_rocks_04.tres")
const FLAG_SMALL_STONE = preload("res://assets/Decor Frames/water_rocks_01.tres")
const COIN_ICON_PATH = "res://assets/UI Elements/UI Elements/Icons/Icon_03.png"

const HIGHLIGHT_DEPLOY = Color(0.2, 0.9, 0.3, 0.35)
const HIGHLIGHT_MOVE = Color(0.2, 0.5, 1.0, 0.35)
const HIGHLIGHT_ATTACK = Color(1.0, 0.2, 0.2, 0.8)
const DONE_TINT = Color(0.5, 0.5, 0.5)
const HIT_TINT = Color(1, 0.3, 0.3)
const DIM_TINT = Color(0.6, 0.6, 0.6)
const USED_TINT = Color(0.3, 0.3, 0.3, 0.8)
const AVATAR_CROP = Rect2(24, 24, 208, 208)

const MESSAGE_TIME = 2.0
const WALK_TIME = 0.4
const HIT_POINT = 0.6
const ARROW_SPEED = 600.0
const FLASH_TIME_UNIT = 0.2
const DEATH_TIME = 0.5
const DROP_TIME = 0.25
const DROP_HEIGHT = 40.0
const FLIP_TIME = 1.2
const FLIP_HEIGHT = 100.0
const FIREBALL_TIME = 0.4
const BASE_FRAME_MS = 100
const OBSTACLE_FRAME_MS = 150

const FLAG_TOP_CUT = 14
const FLAG_BOTTOM_ADD = 10
const FLAG_STONE_SPOT = Vector2(32, 46)
const FLAG_STONE_SIZE = 1.2

@export_group("Blue base")
@export var blue_base_picture: Texture2D = preload("res://assets/Buildings/Blue Buildings/Barracks.png")
@export var blue_base_frames = 1
@export var blue_base_scale = 0.667
@export var blue_base_drop = 0
@export_group("Red base")
@export var red_base_picture: Texture2D = preload("res://assets/Buildings/Red Buildings/Goblin Hut.png")
@export var red_base_frames = 16
@export var red_base_scale = 0.9
@export var red_base_drop = 13
@export_group("Obstacles")
@export var obstacle_pictures: Array[Texture2D] = [
	preload("res://assets/Terrain/Decorations/Rocks/Rock4.png"),
	preload("res://assets/Terrain/Decorations/Bushes/Bushe1.png"),
	preload("res://assets/Terrain/Decorations/Rocks/Rock2.png"),
	preload("res://assets/Terrain/Decorations/Bushes/Bushe2.png"),
]
@export var obstacle_sizes: Array[Vector2] = [Vector2(80, 80), Vector2(116, 116), Vector2(80, 80), Vector2(116, 116)]
@export var obstacle_shifts: Array[Vector2] = [Vector2(0, 0), Vector2(0, 8), Vector2(0, 0), Vector2(0, 8)]
@export_group("")

var units: Array = []
var selected_unit_index = -1
var selected_deploy_type := "melee"
var game_over := false
var match_ready := false
var busy := 0
var message_timer: SceneTreeTimer
var base_bars: Dictionary = {}
var base_effects: Dictionary = {}
var base_sprites: Dictionary = {}
var obstacle_sprites: Array = []
var flag_pole: Sprite2D

@onready var mouse_input = $"../MouseInput"
@onready var player_economy = $"../PlayerEconomy"
@onready var turn_counter = $"../TurnCounter"
@onready var blue_base = $"../BlueBase"
@onready var red_base = $"../RedBase"
@onready var music = $"../Music"
@onready var turn_label = $"../CanvasLayer/TurnBanner/TurnLabel"
@onready var player1_hud = $"../CanvasLayer/Player1HUD"
@onready var player2_hud = $"../CanvasLayer/Player2HUD"
@onready var phase_hud = $"../CanvasLayer/Phase"
@onready var unit_info = $"../CanvasLayer/UnitInfo"
@onready var action_icons = $"../CanvasLayer/ActionIcons"
@onready var attack_icon = $"../CanvasLayer/ActionIcons/Attack"
@onready var move_icon = $"../CanvasLayer/ActionIcons/Move"
@onready var button_info = $"../CanvasLayer/ButtonInfo"
@onready var picker = $"../CanvasLayer/Picker"
@onready var end_turn_button = $"../CanvasLayer/EndturnButton"
@onready var message_label = $"../CanvasLayer/Message"
@onready var winner_label = $"../CanvasLayer/WinnerLabel"
@onready var play_again_button = $"../CanvasLayer/WinnerLabel/PlayAgainButton"


# set up the board, connect the signals, then flip the coin
func _ready() -> void:
	z_index = 10
	position = get_parent().get_node("BattleGrid").position

	mouse_input.tile_clicked.connect(_on_tile_clicked)
	TurnManager.player_changed.connect(_on_player_changed)
	TurnManager.phase_changed.connect(_on_phase_changed)
	turn_counter.turn_limit_reached.connect(_on_turn_limit)
	play_again_button.pressed.connect(_on_play_again)
	for base in [blue_base, red_base]:
		base.base_destroyed.connect(_on_base_destroyed)
		base.damage_state_changed.connect(_on_base_state_changed)

	update_buttons(TurnManager.current_player)
	for button in picker.get_children():
		button.pressed.connect(_on_pick.bind(String(button.name)))
		button.mouse_entered.connect(show_button_info.bind(button))
		button.mouse_exited.connect(hide_button_info)
		add_cost(button, UnitData.get_stats(String(button.name))["cost"])

	make_obstacles()
	make_bases()
	make_flag_zone()
	make_base_bars()
	make_base_effects()
	coin_flip()


# keep the animations and the HUD up to date every frame
func _process(_delta: float) -> void:
	var time = Time.get_ticks_msec()
	for i in obstacle_sprites.size():
		var sprite = obstacle_sprites[i]
		sprite.frame = (time / OBSTACLE_FRAME_MS + i * 3) % sprite.hframes
	for sprite in base_sprites.values():
		sprite.frame = (time / BASE_FRAME_MS) % sprite.hframes
	if flag_pole:
		flag_pole.skew = sin(time / 300.0) * 0.08

	update_hud()
	for unit in units:
		update_bar(unit)
		update_sprite(unit)
	update_base_bars()


# draw the flag zone, the colored tiles and the selected unit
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


# ---------- turns ----------

# flip the coin and start the match
func coin_flip() -> void:
	if Transition.busy:
		await Transition.finished
	winner_label.text = "Flipping the coin..."
	winner_label.visible = true
	Sfx.play("coin")
	var coin = toss_coin()
	await get_tree().create_timer(FLIP_TIME).timeout

	var first = randi_range(1, 2)
	player_economy.add_coins(3 - first, SECOND_PLAYER_BONUS)
	winner_label.text = "%s goes first!" % PLAYER_NAMES[first]
	Sfx.play("coin")
	await get_tree().create_timer(1.5).timeout

	coin.queue_free()
	winner_label.visible = false
	TurnManager.start_match(first)
	match_ready = true


# count the turn and give the next player their income
func _on_player_changed(player: int) -> void:
	if not match_ready:
		return

	turn_counter.complete_turn()
	if game_over:
		return

	if turn_counter.get_completed_turns() >= 2:
		player_economy.give_passive_income(player, turn_counter.get_completed_turns() + 1)


# do the start of turn and end of turn work, then go to the next phase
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
	elif phase == "End":
		apply_base_damage(player)

	if phase != "Command":
		TurnManager.advance_phase()


# End Turn button
func end_turn() -> void:
	if game_over:
		return
	if busy > 0:
		show_message("Wait until the unit finishes")
		return
	Sfx.play("click")
	TurnManager.advance_phase()


# after 40 turns: most base HP wins, then the most expensive army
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
	finish_game("Draw!" if winner == 0 else "%s wins!" % PLAYER_NAMES[winner])


# the other player wins when a base is destroyed
func _on_base_destroyed(player: int) -> void:
	finish_game("%s wins!" % PLAYER_NAMES[3 - player])


# stop the game and show the result
func finish_game(text: String) -> void:
	if game_over:
		return
	game_over = true
	music.stop()
	Sfx.play("endgame")
	selected_unit_index = -1
	winner_label.text = text
	winner_label.visible = true
	play_again_button.visible = true
	end_turn_button.disabled = true
	queue_redraw()


# start a new match (the autoload has to be reset by hand)
func _on_play_again() -> void:
	Sfx.play("click")
	TurnManager.reset()
	get_tree().reload_current_scene()


# ---------- player actions ----------

# one click does it all: select, attack, move or deploy
func _on_tile_clicked(tile: Vector2i) -> void:
	if game_over:
		return
	var player = TurnManager.current_player

	for i in units.size():
		if units[i]["position"] == tile and units[i]["player"] == player:
			selected_unit_index = i
			queue_redraw()
			return

	if selected_unit_index != -1:
		var unit = units[selected_unit_index]
		var targets = attack_targets(unit)
		var reachable = reachable_tiles(unit)
		if not unit["acted"] and tile in targets:
			attack(tile)
			return
		if not unit["moved"] and tile in reachable:
			move(tile)
			return
		if tile in targets or tile in reachable:
			show_message("This unit already acted")
			return

	if tile in base_deploy_tiles(player):
		deploy(tile)
		return
	selected_unit_index = -1
	queue_redraw()


# buy a unit and put it next to the base
func deploy(tile: Vector2i) -> void:
	var player = TurnManager.current_player
	if tile in occupied_tiles():
		show_message("That tile is taken")
		return
	if count_total_units(player) >= MAX_UNITS_PER_PLAYER:
		show_message("You already have 6 units")
		return

	var stats = UnitData.get_stats(selected_deploy_type)
	if not player_economy.spend_coins(player, stats["cost"]):
		show_message("Not enough coins")
		return

	var bar = HP_BAR_SCENE.instantiate()
	bar.z_index = 1
	add_child(bar)
	var sprite = make_sprite(player, selected_deploy_type, tile)
	units.append({
		"player": player,
		"type": selected_deploy_type,
		"position": tile,
		"hp": stats["hp"],
		"acted": true,
		"moved": true,
		"bar": bar,
		"sprite": sprite,
	})
	drop_in(sprite)
	Sfx.play(["deploy", "deploy_2"].pick_random())
	queue_redraw()


# move the selected unit to a tile it can reach
func move(tile: Vector2i) -> void:
	var unit = units[selected_unit_index]
	var path = MovementRange.find_path(unit["position"], tile, occupied_tiles(),
		MovementRange.get_movement_range(unit["type"]))
	unit["position"] = tile
	unit["moved"] = true
	walk(unit, path)
	if unit["acted"]:
		selected_unit_index = -1
	queue_redraw()


# attack the enemy unit or base on this tile
func attack(tile: Vector2i) -> void:
	var unit = units[selected_unit_index]
	var enemy = 3 - unit["player"]
	var stats = UnitData.get_stats(unit["type"])
	unit["acted"] = true

	if tile in base_tiles(enemy):
		get_base(enemy).take_damage(stats["atk"])
		var hit_time = strike(unit, tile)
		get_tree().create_timer(hit_time).timeout.connect(Sfx.play.bind("base_hit"))
	else:
		var target = unit_at(tile)
		target["hp"] -= Damage.calculate_damage(unit["type"], target["type"], stats["atk"])
		var hit_time = strike(unit, tile)
		flash_unit(target, hit_time)
		if target["hp"] <= 0:
			player_economy.add_coins(unit["player"], player_economy.get_kill_bonus(target["type"]))
			Sfx.play("coin")
			target["bar"].queue_free()
			remove_later(target, hit_time)
			units.erase(target)

	selected_unit_index = -1
	queue_redraw()


# remember which unit type the player picked
func _on_pick(kind: String) -> void:
	Sfx.play("click")
	selected_deploy_type = kind
	for button in picker.get_children():
		button.modulate = Color.WHITE if button.name == kind else DIM_TINT


# bases hit the enemy units that end their turn next to them
func apply_base_damage(player: int) -> void:
	var enemy = 3 - player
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


# ---------- rules ----------

# who holds the flag (0 = nobody). If both are inside, only a Tank can win it
func flag_holder() -> int:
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


# true when both players stand in the flag zone
func flag_contested() -> bool:
	var teams = {}
	for unit in units:
		if unit["position"] in FLAG_TILES:
			teams[unit["player"]] = true
	return teams.size() == 2


# at the start of your turn, the flag gives coins and hurts the enemy base
func pay_flag(player: int) -> void:
	if game_over or flag_holder() != player:
		return
	player_economy.add_coins(player, FLAG_COINS)
	get_base(3 - player).take_damage(FLAG_DAMAGE)
	show_message("Flag held: +%d coins, enemy base -%d" % [FLAG_COINS, FLAG_DAMAGE])


# the base node of a player
func get_base(player: int) -> Node:
	return blue_base if player == 1 else red_base


# the four tiles under a base
func base_tiles(player: int) -> Array:
	var corner = BASE_POSITIONS[player]
	return [corner, corner + Vector2i(1, 0), corner + Vector2i(0, 1), corner + Vector2i(1, 1)]


# the tiles around a base, where units can be deployed
func base_deploy_tiles(player: int) -> Array:
	var block = base_tiles(player)
	var result = []
	for tile in block:
		for next in Deployment.get_adjacent_tiles(tile):
			if GridUtils.is_cell_inside(next) and next not in block and next not in result:
				result.append(next)
	return result


# true if any part of the base is close enough to hit
func base_in_range(from_tile: Vector2i, player: int, attack_range: int) -> bool:
	for tile in base_tiles(player):
		if AttackRange.can_attack(from_tile, tile, attack_range):
			return true
	return false


# every tile that something is standing on
func occupied_tiles() -> Array:
	var tiles = base_tiles(1) + base_tiles(2) + Obstacles.TILES
	for unit in units:
		tiles.append(unit["position"])
	return tiles


# the unit on a tile
func unit_at(tile: Vector2i) -> Dictionary:
	for unit in units:
		if unit["position"] == tile:
			return unit
	return {}


# true if the current player has a unit on this tile
func is_my_unit(tile: Vector2i) -> bool:
	var unit = unit_at(tile)
	return not unit.is_empty() and unit["player"] == TurnManager.current_player


# how many units a player has
func count_total_units(player: int) -> int:
	var count = 0
	for unit in units:
		if unit["player"] == player:
			count += 1
	return count


# total cost of a player's units
func army_value(player: int) -> int:
	var total = 0
	for unit in units:
		if unit["player"] == player:
			total += UnitData.get_stats(unit["type"])["cost"]
	return total


# all tiles a unit can walk to
func reachable_tiles(unit: Dictionary) -> Array:
	var tiles = []
	var blocked = occupied_tiles()
	var steps = MovementRange.get_movement_range(unit["type"])
	for x in GridUtils.GRID_COLS:
		for y in GridUtils.GRID_ROWS:
			var tile = Vector2i(x, y)
			if not MovementRange.find_path(unit["position"], tile, blocked, steps).is_empty():
				tiles.append(tile)
	return tiles


# all tiles a unit can attack
func attack_targets(unit: Dictionary) -> Array:
	var tiles = []
	var attack_range = UnitData.get_stats(unit["type"])["range"]
	var enemy = 3 - unit["player"]
	for other in units:
		if other["player"] == enemy and AttackRange.can_attack(unit["position"], other["position"], attack_range):
			tiles.append(other["position"])
	if base_in_range(unit["position"], enemy, attack_range):
		tiles += base_tiles(enemy)
	return tiles


# which tiles to color for the current player
func highlight_tiles() -> Dictionary:
	var result = {}
	if game_over or TurnManager.get_current_phase() != "Command":
		return result

	if selected_unit_index == -1:
		var taken = occupied_tiles()
		for tile in base_deploy_tiles(TurnManager.current_player):
			if tile not in taken:
				result[tile] = HIGHLIGHT_DEPLOY
		return result

	var unit = units[selected_unit_index]
	if not unit["moved"]:
		for tile in reachable_tiles(unit):
			result[tile] = HIGHLIGHT_MOVE
	if not unit["acted"]:
		for tile in attack_targets(unit):
			result[tile] = HIGHLIGHT_ATTACK
	return result


# ---------- unit pictures and effects ----------

# the name used to look up a unit's pictures, like "1_melee"
func look_key(unit: Dictionary) -> String:
	return "%d_%s" % [unit["player"], unit["type"]]


# where a unit picture stands on a tile
func sprite_position(player: int, type: String, tile: Vector2i) -> Vector2:
	return GridUtils.cell_to_pixel(tile) + Vector2(32, UNIT_LOOK["%d_%s" % [player, type]]["y"])


# create the picture for a new unit
func make_sprite(player: int, type: String, tile: Vector2i) -> AnimatedSprite2D:
	var key = "%d_%s" % [player, type]
	var sprite = UNIT_SCENE.instantiate()
	sprite.sprite_frames = UNIT_FRAMES[key]
	sprite.scale = Vector2.ONE * UNIT_LOOK[key]["scale"]
	face(sprite, key, player == 2)
	add_child(sprite)
	sprite.position = sprite_position(player, type, tile)
	sprite.play("idle")
	sprite.frame = randi() % sprite.sprite_frames.get_frame_count("idle")
	return sprite


# turn the picture left or right
func face(sprite: AnimatedSprite2D, key: String, left: bool) -> void:
	sprite.flip_h = left
	sprite.offset.x = UNIT_LOOK[key]["x"] if left else -UNIT_LOOK[key]["x"]


# a new unit drops onto its tile and fades in
func drop_in(sprite: AnimatedSprite2D) -> void:
	var land = sprite.position
	sprite.position.y -= DROP_HEIGHT
	sprite.self_modulate.a = 0.0
	var tween = sprite.create_tween()
	tween.tween_property(sprite, "position", land, DROP_TIME).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(sprite, "self_modulate:a", 1.0, DROP_TIME)
	tween.tween_callback(dust_puff.bind(land + Vector2(0, 10)))


# a small cloud of dust
func dust_puff(where: Vector2) -> void:
	var dust = Sprite2D.new()
	dust.texture = DUST
	dust.hframes = 8
	dust.scale = Vector2(1.5, 1.5)
	dust.position = where
	dust.z_index = 2
	add_child(dust)
	var tween = dust.create_tween()
	tween.tween_property(dust, "frame", 7, DEATH_TIME)
	tween.tween_callback(dust.queue_free)


# walk the picture along the path, one tile at a time
func walk(unit: Dictionary, path: Array) -> void:
	var sprite = unit["sprite"]
	var key = look_key(unit)
	var total_time = WALK_TIME * path.size()
	var tween = sprite.create_tween()
	sprite.play("run")
	wait_for(total_time)

	var footsteps = Sfx.play("footsteps", -6.0)
	if footsteps:
		get_tree().create_timer(total_time).timeout.connect(footsteps.stop)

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


# play the attack and return how long until it hits
func strike(attacker: Dictionary, target_tile: Vector2i) -> float:
	var sprite = attacker["sprite"]
	var target_x = sprite_position(attacker["player"], attacker["type"], target_tile).x
	if target_x != sprite.position.x:
		face(sprite, look_key(attacker), target_x < sprite.position.x)
	sprite.play("attack")
	if attacker["type"] != "ranged":
		Sfx.play("sword")
	sprite.animation_finished.connect(end_attack.bind(attacker), CONNECT_ONE_SHOT)

	var frames = sprite.sprite_frames
	var hit_time = frames.get_frame_count("attack") / frames.get_animation_speed("attack") * HIT_POINT
	if attacker["type"] == "ranged":
		get_tree().create_timer(hit_time).timeout.connect(shoot.bind(attacker["position"], target_tile, attacker["player"]))
		var distance = (GridUtils.cell_to_pixel(target_tile) - GridUtils.cell_to_pixel(attacker["position"])).length()
		hit_time += distance / ARROW_SPEED
	wait_for(hit_time + 0.3)
	return hit_time


# go back to standing after an attack
func end_attack(unit: Dictionary) -> void:
	face(unit["sprite"], look_key(unit), unit["player"] == 2)
	unit["sprite"].play("idle")


# humans shoot an arrow, monsters throw a harpoon
func shoot(from_tile: Vector2i, to_tile: Vector2i, player: int) -> void:
	Sfx.play("arrow")
	var projectile = (ARROW_SCENE if player == 1 else HARPOON_SCENE).instantiate()
	add_child(projectile)
	projectile.z_index = 5
	var center = Vector2(32, 32)
	projectile.fire(to_global(GridUtils.cell_to_pixel(from_tile) + center),
		to_global(GridUtils.cell_to_pixel(to_tile) + center))


# the base shoots a fireball at a unit
func base_shoot(player: int, unit: Dictionary) -> void:
	Sfx.play("fireball")
	var projectile = FIREBALL_SCENE.instantiate()
	add_child(projectile)
	projectile.z_index = 5
	projectile.scale = Vector2(0.2, 0.2)
	projectile.speed = 250.0
	projectile.fire(to_global(GridUtils.cell_to_pixel(BASE_POSITIONS[player]) + Vector2(64, 64)),
		to_global(GridUtils.cell_to_pixel(unit["position"]) + Vector2(32, 32)))
	await projectile.hit
	flash_unit(unit)


# turn a unit red for a moment
func flash_unit(unit: Dictionary, delay := 0.0) -> void:
	if delay > 0:
		await get_tree().create_timer(delay).timeout
	unit["flash"] = true
	Sfx.play("hit_" + unit["type"])
	queue_redraw()
	await get_tree().create_timer(FLASH_TIME_UNIT).timeout
	unit["flash"] = false
	queue_redraw()


# fade out a dead unit
func remove_later(unit: Dictionary, delay: float) -> void:
	var sprite = unit["sprite"]
	await get_tree().create_timer(delay).timeout
	if not is_instance_valid(sprite):
		return
	sprite.stop()
	Sfx.play("death_%d" % unit["player"])
	dust_puff(sprite.position + Vector2(0, 10))

	var tween = sprite.create_tween().set_parallel()
	tween.tween_property(sprite, "modulate", Color(1, 0.3, 0.3, 0), DEATH_TIME)
	tween.tween_property(sprite, "position:y", sprite.position.y + 10, DEATH_TIME)
	tween.chain().tween_callback(sprite.queue_free)


# block End Turn while an animation is playing
func wait_for(seconds: float) -> void:
	busy += 1
	get_tree().create_timer(seconds).timeout.connect(not_busy)


# one animation is done
func not_busy() -> void:
	busy -= 1


# grey if the unit is done, red if it was just hit
func update_sprite(unit: Dictionary) -> void:
	var done = unit["player"] == TurnManager.current_player and unit["moved"] and unit["acted"]
	var tint = DONE_TINT if done else Color.WHITE
	if unit.get("flash", false):
		tint = HIT_TINT
	unit["sprite"].modulate = tint


# keep the HP bar under the unit, only shown when damaged
func update_bar(unit: Dictionary) -> void:
	var bar = unit["bar"]
	bar.position = unit["sprite"].position + Vector2(-28, 50 - UNIT_LOOK[look_key(unit)]["y"])
	var max_hp = UnitData.get_stats(unit["type"])["hp"]
	if bar.current_hp != unit["hp"] or bar.maximum_hp != max_hp:
		bar.set_hp(unit["hp"], max_hp)
	bar.visible = unit["hp"] < max_hp


# update the HP bars of both bases
func update_base_bars() -> void:
	for player in base_bars:
		var base = get_base(player)
		var bar = base_bars[player]
		bar.position = GridUtils.cell_to_pixel(BASE_POSITIONS[player]) + Vector2(24, -20)
		if bar.current_hp != base.base_hp:
			bar.set_hp(base.base_hp, base.MAX_BASE_HP)


# show smoke or fire on a damaged base
func _on_base_state_changed(player: int, state: String) -> void:
	base_effects[player].set_base_state(state)


# ---------- HUD ----------

# refresh the text on screen and the box over the selected unit
func update_hud() -> void:
	phase_hud.text = TurnManager.get_current_phase()
	player1_hud.text = player_text(1)
	player2_hud.text = player_text(2)
	player1_hud.modulate = Color.WHITE if TurnManager.current_player == 1 else DIM_TINT
	player2_hud.modulate = Color.WHITE if TurnManager.current_player == 2 else DIM_TINT
	turn_label.text = "Turns left\n%d" % (turn_counter.MAX_TURNS - turn_counter.get_completed_turns())

	if selected_unit_index == -1:
		unit_info.visible = false
		action_icons.visible = false
		return

	var unit = units[selected_unit_index]
	unit_info.text = "HP %d/%d" % [unit["hp"], UnitData.get_stats(unit["type"])["hp"]]
	unit_info.reset_size()
	var unit_pos = unit["sprite"].get_global_transform_with_canvas().origin
	unit_info.position = unit_pos + Vector2(-unit_info.size.x / 2, -unit_info.size.y - 45)
	if unit_info.position.y < 0:
		unit_info.position.y = unit_pos.y + 40
	show_action_icons(unit, unit_pos)
	unit_info.visible = true


# the text of one player's panel
func player_text(player: int) -> String:
	var text = "%s\n[img=24]%s[/img] %d\nBase HP: %d" % [
		PLAYER_NAMES[player], COIN_ICON_PATH, player_economy.get_coins(player), get_base(player).base_hp]
	return text + flag_line(player)


# extra line in the panel about the flag
func flag_line(player: int) -> String:
	var holder = flag_holder()
	if holder == player:
		return "\n[img height=30]%s[/img] [pulse freq=1.5 color=#ffffff40][color=gold]Flag holding[/color][/pulse]" % FLAG_PICTURES[player].resource_path
	if holder == 0 and flag_contested():
		return "\n[color=gray]Flag tied[/color]"
	return ""


# sword and arrow icons: dark means already used
func show_action_icons(unit: Dictionary, unit_pos: Vector2) -> void:
	var mine = unit["player"] == TurnManager.current_player and TurnManager.get_current_phase() == "Command"
	action_icons.visible = mine
	if not mine:
		return
	attack_icon.modulate = USED_TINT if unit["acted"] else Color.WHITE
	move_icon.modulate = USED_TINT if unit["moved"] else Color.WHITE
	action_icons.position.x = unit_pos.x - action_icons.size.x / 2
	action_icons.position.y = unit_info.position.y - action_icons.size.y - 2
	if action_icons.position.y < 0:
		action_icons.position.y = unit_info.position.y + unit_info.size.y + 2


# show a message in the middle of the screen for a moment
func show_message(text: String) -> void:
	message_label.text = text
	message_label.reset_size()
	message_label.position = (get_viewport_rect().size - message_label.size) / 2
	message_label.visible = true

	var timer = get_tree().create_timer(MESSAGE_TIME)
	message_timer = timer
	await timer.timeout
	if message_timer == timer:
		message_label.visible = false


# change the buttons to the color of the current player
func update_buttons(player: int) -> void:
	end_turn_button.theme = BUTTON_THEMES[player]
	picker.theme = BUTTON_THEMES[player]
	for button in picker.get_children():
		var icon = AtlasTexture.new()
		icon.atlas = AVATARS["%d_%s" % [player, button.name]]
		icon.region = AVATAR_CROP
		button.icon = icon
	var ribbon = phase_hud.get_theme_stylebox("normal") as StyleBoxTexture
	ribbon.texture = RIBBON_TEXTURES[player]


# put the coin picture and price on a unit button
func add_cost(button: Button, cost: int) -> void:
	button.text = ""
	var label = RichTextLabel.new()
	label.bbcode_enabled = true
	label.fit_content = true
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.scroll_active = false
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("normal_font", button.get_theme_font("font"))
	label.add_theme_font_size_override("normal_font_size", 18)
	label.text = "[img=18]%s[/img] %d" % [COIN_ICON_PATH, cost]
	label.position = Vector2(52, 14)
	button.add_child(label)


# show a unit's stats above its button
func show_button_info(button: Button) -> void:
	var stats = UnitData.get_stats(String(button.name))
	button_info.text = "%s\nHP %d   ATK %d\nMove %d   Range %d" % [
		String(button.name).capitalize(), stats["hp"], stats["atk"], stats["move"], stats["range"]]
	button_info.reset_size()
	button_info.position = button.global_position + Vector2((button.size.x - button_info.size.x) / 2, -button_info.size.y - 8)
	button_info.visible = true


# hide the stats box
func hide_button_info() -> void:
	button_info.visible = false


# the coin jumps up and falls behind the scroll while spinning
func toss_coin() -> Sprite2D:
	var coin = Sprite2D.new()
	coin.texture = load(COIN_ICON_PATH)
	coin.scale = Vector2(1.25, 1.25)
	coin.position = Vector2(get_viewport_rect().size.x / 2, winner_label.position.y - 50)
	winner_label.get_parent().add_child(coin)

	var jump = coin.create_tween().set_trans(Tween.TRANS_QUAD)
	jump.tween_property(coin, "position:y", coin.position.y - FLIP_HEIGHT, FLIP_TIME / 2).set_ease(Tween.EASE_OUT)
	jump.tween_callback(coin.get_parent().move_child.bind(coin, winner_label.get_index()))
	jump.tween_property(coin, "position:y", winner_label.position.y + 70, FLIP_TIME / 2).set_ease(Tween.EASE_IN)

	var spin = coin.create_tween().set_loops(6)
	spin.tween_property(coin, "scale:y", 0.15, FLIP_TIME / 12)
	spin.tween_property(coin, "scale:y", 1.25, FLIP_TIME / 12)
	return coin


# ---------- board setup ----------

# put the rocks and bushes on the blocked tiles
func make_obstacles() -> void:
	for i in Obstacles.TILES.size():
		var n = i % obstacle_pictures.size()
		var texture = obstacle_pictures[n]
		var size = obstacle_sizes[n] if n < obstacle_sizes.size() else Vector2(80, 80)
		var shift = obstacle_shifts[n] if n < obstacle_shifts.size() else Vector2.ZERO
		var frame_size = texture.get_height()
		var sprite = Sprite2D.new()
		sprite.texture = texture
		sprite.hframes = texture.get_width() / frame_size
		sprite.scale = size / frame_size
		sprite.position = GridUtils.cell_to_pixel(Obstacles.TILES[i]) + Vector2(32, 32) + shift
		sprite.show_behind_parent = true
		add_child(sprite)
		obstacle_sprites.append(sprite)


# put the two base buildings on the map
func make_bases() -> void:
	var looks = {
		1: {"texture": blue_base_picture, "frames": blue_base_frames, "scale": blue_base_scale, "drop": blue_base_drop},
		2: {"texture": red_base_picture, "frames": red_base_frames, "scale": red_base_scale, "drop": red_base_drop},
	}
	for player in BASE_POSITIONS:
		var look = looks[player]
		var sprite = Sprite2D.new()
		sprite.texture = look["texture"]
		sprite.hframes = look["frames"]
		sprite.scale = Vector2.ONE * look["scale"]
		sprite.centered = false
		var size = Vector2(look["texture"].get_width() / look["frames"], look["texture"].get_height()) * look["scale"]
		sprite.position = GridUtils.cell_to_pixel(BASE_POSITIONS[player]) + Vector2(64 - size.x / 2, 128 - size.y + look["drop"])
		sprite.show_behind_parent = true
		add_child(sprite)
		base_sprites[player] = sprite


# HP bar above each base
func make_base_bars() -> void:
	for player in BASE_POSITIONS:
		var bar = HP_BAR_SCENE.instantiate()
		add_child(bar)
		bar.bar_width = 80
		base_bars[player] = bar


# smoke and fire for each base
func make_base_effects() -> void:
	for player in BASE_POSITIONS:
		var effect = IMPACT_SCENE.instantiate()
		add_child(effect)
		effect.position = GridUtils.cell_to_pixel(BASE_POSITIONS[player]) + Vector2(64, 40)
		base_effects[player] = effect


# build the pond, the stones and the flag
func make_flag_zone() -> void:
	make_flag_pond()
	for tile in FLAG_TILES:
		add_flag_decor(FLAG_STONE, GridUtils.cell_to_pixel(tile) + FLAG_STONE_SPOT, FLAG_STONE_SIZE)
	var middle = GridUtils.cell_to_pixel(FLAG_TILES[3])
	add_flag_decor(FLAG_SMALL_STONE, middle + Vector2(0, 4))

	flag_pole = Sprite2D.new()
	flag_pole.texture = FLAG_PICTURES[0]
	flag_pole.centered = false
	flag_pole.offset = Vector2(-4, -36)
	flag_pole.scale = Vector2(1.7, 1.7)
	flag_pole.position = middle + Vector2(0, 6)
	add_child(flag_pole)


# the water with foam around its edge
func make_flag_pond() -> void:
	var t = GridUtils.cell_to_pixel(FLAG_TILES[0])
	var pond = Polygon2D.new()
	pond.polygon = PackedVector2Array([
		t + Vector2(0, -64), t + Vector2(128, -64), t + Vector2(128, 0), t + Vector2(192, 0),
		t + Vector2(192, 128), t + Vector2(128, 128), t + Vector2(128, 192), t + Vector2(0, 192),
		t + Vector2(0, 128), t + Vector2(-64, 128), t + Vector2(-64, 0), t + Vector2(0, 0)])
	pond.texture = FLAG_WATER
	pond.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	pond.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	pond.show_behind_parent = true
	add_child(pond)

	for cell in [Vector2(0, -1), Vector2(1, -1), Vector2(0, 2), Vector2(1, 2),
			Vector2(-1, 0), Vector2(-1, 1), Vector2(2, 0), Vector2(2, 1)]:
		var foam = FOAM_SCENE.instantiate()
		foam.position = t + cell * 64 + Vector2(32, 32)
		if cell.y == -1:
			foam.position.y += FLAG_TOP_CUT
		elif cell.y == 2:
			foam.position.y += FLAG_BOTTOM_ADD
		pond.add_child(foam)


# one animated stone
func add_flag_decor(frames: SpriteFrames, where: Vector2, size := 1.0) -> void:
	var sprite = AnimatedSprite2D.new()
	sprite.scale = Vector2(size, size)
	sprite.sprite_frames = frames
	sprite.position = where
	add_child(sprite)
	sprite.play()


# draw the grass around the pond and pick the flag color
func draw_flag_zone() -> void:
	var top_left = GridUtils.cell_to_pixel(FLAG_TILES[0])
	var size = Vector2(64, 64)
	var top_piece = Rect2(Vector2(64, 64), Vector2(64, FLAG_TOP_CUT))
	var shore = {
		Vector2(1, 2): [Vector2(0, -1), Vector2(1, -1)],
		Vector2(1, 0): [Vector2(0, 2), Vector2(1, 2)],
		Vector2(2, 1): [Vector2(-1, 0), Vector2(-1, 1)],
		Vector2(0, 1): [Vector2(2, 0), Vector2(2, 1)],
	}
	for piece in shore:
		for cell in shore[piece]:
			var where = top_left + cell * 64
			if piece == Vector2(1, 2):
				draw_texture_rect_region(FLAG_SHORE, Rect2(where, Vector2(64, FLAG_TOP_CUT)), top_piece)
				where.y += FLAG_TOP_CUT
			if piece == Vector2(1, 0):
				where.y += FLAG_BOTTOM_ADD
			draw_texture_rect_region(FLAG_SHORE, Rect2(where, size), Rect2(piece * 64, size))

	for cell in [Vector2(-1, 0), Vector2(2, 0)]:
		draw_texture_rect_region(FLAG_SHORE, Rect2(top_left + cell * 64, Vector2(64, FLAG_TOP_CUT)), top_piece)

	var below = top_left + Vector2(0, 128)
	draw_texture_rect_region(FLAG_SHORE, Rect2(below + Vector2(-16, 0), Vector2(16, FLAG_BOTTOM_ADD)), Rect2(Vector2(176, 96), Vector2(16, FLAG_BOTTOM_ADD)))
	draw_texture_rect_region(FLAG_SHORE, Rect2(below + Vector2(128, 0), Vector2(16, FLAG_BOTTOM_ADD)), Rect2(Vector2(0, 96), Vector2(16, FLAG_BOTTOM_ADD)))

	if flag_pole:
		flag_pole.texture = FLAG_PICTURES[flag_holder()]
