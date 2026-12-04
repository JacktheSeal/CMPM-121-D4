## Engine adapter: keeps the clock, passes keys to the Session, and draws what it holds.
## It never decides rules: those live in core/session.gd.
extends Node3D

const GRID := Vector2i(48, 48)  # your call: bigger grids make the dragon feel finer
const TICK_SECONDS := 0.1
const CAMERA_OFFSET := Vector3(0, 11, 7.5)  # above and behind the head
const DIRECTIONS := {
	"ui_up": Vector2i.UP,
	"ui_down": Vector2i.DOWN,
	"ui_left": Vector2i.LEFT,
	"ui_right": Vector2i.RIGHT,
}

var session := Session.new(GRID)
var meshes := {}  # kit piece name -> Mesh, shared by everything that shows it (Flyweight)
var segments: Array[MeshInstance3D] = []
var camera := Camera3D.new()
var double_up_node := MeshInstance3D.new()
var magnet_node := MeshInstance3D.new()
var speed_boost_node := MeshInstance3D.new()
var game_number: int = 0
var stage: Stage
var _clock := 0.0
var _food_node := MeshInstance3D.new()
var _hud_layer := CanvasLayer.new()
var _score_label := Label.new()
var _game_over_label := Label.new()


func _ready() -> void:
	meshes = Stage.load_kit()
	_build_stage()
	_setup_food()
	_setup_powerups()
	_setup_hud()
	_draw_dragon()
	_draw_food()
	_draw_powerups()
	_draw_hud()


## Input arrives as events, so even a tap shorter than one frame is never missed.
func _unhandled_input(event: InputEvent) -> void:
	if session.game_over:
		if event.is_action_pressed("ui_accept"):
			_restart_game()
		return

	for action in DIRECTIONS:
		if event.is_action_pressed(action):
			session.queue_turn(DIRECTIONS[action])


func _process(delta: float) -> void:
	if session.game_over:
		_draw_game_over()
		return

	_clock += delta
	while _clock >= TICK_SECONDS / session.get_tick_multiplier():
		_clock -= TICK_SECONDS / session.get_tick_multiplier()
		session.tick()
		_draw_dragon()
		_draw_food()
		_draw_powerups()
		_draw_hud()
	_follow(delta)


## Sky, light, and tiles live in app/stage.gd; the camera follows the head.
func _build_stage() -> void:
	stage = Stage.new(session.board.tiles, meshes)
	add_child(stage)
	add_child(camera)
	camera.position = _center(session.dragon.body[0]) + CAMERA_OFFSET


## Ease toward the head each frame, so the camera glides while the dragon steps.
func _follow(delta: float) -> void:
	var target := _center(session.dragon.body[0]) + CAMERA_OFFSET
	camera.position = camera.position.lerp(target, 1 - exp(-3 * delta))
	camera.look_at(camera.position - CAMERA_OFFSET)


func _draw_dragon() -> void:
	var body := session.dragon.body
	while segments.size() < body.size():
		var segment := MeshInstance3D.new()
		add_child(segment)
		segments.append(segment)
	var placed := Kit.layout(body)
	for i in segments.size():
		var segment := segments[i]
		segment.visible = i < body.size()
		if not segment.visible:
			continue
		var cell := body[i]
		segment.mesh = meshes[Kit.Piece.keys()[placed[i][0]].to_lower()]
		segment.position = _center(cell)
		segment.rotation.y = placed[i][1] * PI / 2


func _setup_food() -> void:
	if "food" in meshes:
		_food_node.mesh = meshes["food"]
	else:
		push_warning("The kit has no piece named food; run deno task art")
	add_child(_food_node)


func _draw_food() -> void:
	_food_node.visible = session.valid_food_position
	if session.valid_food_position:
		_food_node.position = _center(session.food_position)


func _setup_powerups() -> void:
	if "doubleUp" in meshes:
		double_up_node.mesh = meshes["doubleUp"]
	if "magnet" in meshes:
		magnet_node.mesh = meshes["magnet"]
	if "speedBoost" in meshes:
		speed_boost_node.mesh = meshes["speedBoost"]
	else:
		push_warning("The kit is missing a powerup mesh; run deno task art")
	add_child(double_up_node)
	add_child(magnet_node)
	add_child(speed_boost_node)


func _draw_powerups() -> void:
	double_up_node.visible = session.valid_powerup_position && session.next_powerup == "doubleUp"
	magnet_node.visible = session.valid_powerup_position && session.next_powerup == "magnet"
	speed_boost_node.visible = (
		session.valid_powerup_position && session.next_powerup == "speedBoost"
	)

	if session.valid_powerup_position:
		match session.next_powerup:
			"doubleUp":
				double_up_node.position = _center(session.powerup_position)
			"magnet":
				magnet_node.position = _center(session.powerup_position)
			"speedBoost":
				speed_boost_node.position = _center(session.powerup_position)


func _setup_hud() -> void:
	# score tracker top left
	_score_label.position = Vector2(24, 18)
	_score_label.add_theme_font_size_override("font_size", 32)
	_score_label.add_theme_color_override("font_color", Color("fff4d6"))
	_score_label.add_theme_color_override("font_outline_color", Color("1b1614"))
	_score_label.add_theme_constant_override("outline_size", 6)
	_hud_layer.add_child(_score_label)

	# game over text
	_game_over_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_game_over_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_game_over_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_game_over_label.add_theme_font_size_override("font_size", 36)
	_game_over_label.add_theme_color_override("font_color", Color("ffd6b0"))
	_game_over_label.add_theme_color_override("font_outline_color", Color("181210"))
	_game_over_label.add_theme_constant_override("outline_size", 8)
	_game_over_label.visible = false
	_hud_layer.add_child(_game_over_label)

	add_child(_hud_layer)


func _draw_hud() -> void:
	_score_label.visible = not session.game_over
	_score_label.text = "Score: %d" % session.score


func _draw_game_over() -> void:
	_score_label.visible = false
	_game_over_label.visible = true
	_game_over_label.text = (
		"Crashed!\nFinal Score: %d\nPress Enter or Space to play again" % session.score
	)


func _restart_game() -> void:
	game_number = wrapi(game_number + 1, 0, 4)
	session = Session.new(GRID, game_number)
	_clock = 0.0
	_game_over_label.visible = false
	camera.position = _center(session.dragon.body[0]) + CAMERA_OFFSET
	_draw_dragon()
	_draw_food()
	_draw_hud()
	stage.queue_free()
	_build_stage()


func _center(cell: Vector2i) -> Vector3:
	return Vector3(cell.x + 0.5, 0, cell.y + 0.5)
