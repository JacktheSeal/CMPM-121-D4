## One run at the game: the board and the dragon on it, from the first tick until the
## run ends. Rules that involve more than the dragon (food, score, what the dragon can
## run into) belong here, so Dragon stays about movement and app/ only draws.
class_name Session
extends RefCounted

var level_paths: Array[String] = [
	"levels/level1.txt", "levels/level2.txt", "levels/level3.txt", "levels/levelTest.txt"
]

var board: Board
var dragon: Dragon
var level: Level
var food_position: Vector2i  # stores the positions food are currently at
var valid_food_position: bool = true
var rng: RandomNumberGenerator
var score: int
var started: bool
var game_over: bool
var powerup_manager: PowerupManager
var powerup_position: Vector2i
var valid_powerup_position: bool = true
var current_powerup: String = ""
var next_powerup: String = ""
var powerup_active: bool = false


func _init(_grid_size: Vector2i, level_index: int = 0) -> void:
	game_over = false
	started = false
	#board = Board.bordered(grid_size)
	if _grid_size == Vector2i(10, 10):
		level_index = 3
	level = Level.new(level_paths[level_index])
	board = level.level_board
	dragon = Dragon.new(level.level_board.size)
	rng = RandomNumberGenerator.new()
	powerup_manager = PowerupManager.new()
	rng.seed = 2000  # set seed here
	valid_food_position = true
	valid_powerup_position = true
	score = 0
	spawn_food()
	spawn_powerup()


## One step of the rules. TODO for D4: food, growth, and collisions with the dragon's
## own body and with solid tiles (board.is_solid). Each needs the dragon and something
## else, which is why they go here rather than in Dragon.tick.
func tick() -> void:
	# stop game if death
	if game_over:
		return

	# await for first imput (is set true in main.gd _unhandled_input)
	if !started:
		return

	# update dragon
	dragon.tick()
	var dragon_head = dragon.body[0]
	var nearby_positions = []

	for x in range(-1, 2):
		for y in range(-1, 2):
			if x == 0 && y == 0:
				continue
			nearby_positions.append(dragon_head + Vector2i(x, y))

	var magnet_active = powerup_active && current_powerup == "magnet"

	var normal_collection = valid_food_position && dragon_head == food_position

	var magnet_collection = magnet_active && nearby_positions.has(food_position)
	# look for food and eat it if there
	if normal_collection || magnet_collection:
		if powerup_active && current_powerup == "doubleUp":
			score += 2
			dragon.grow(2)
		else:
			score += 1
			dragon.grow(1)

		spawn_food()

	if valid_powerup_position && dragon_head == powerup_position:
		powerup_active = true
		current_powerup = next_powerup
		print("powerup collected" + current_powerup)
		spawn_powerup()
		print("new powerup spawned:" + next_powerup)

	# check for death
	if board.is_solid(dragon_head) || dragon.body.rfind(dragon_head) > 0:
		# trigger game over
		game_over = true


func get_tick_multiplier() -> int:
	if powerup_active && current_powerup == "speedBoost":
		return 2
	return 1


func spawn_powerup() -> void:
	var free_cells: Array[Vector2i] = []
	for x in range(board.size.x):
		for y in range(board.size.y):
			var pos = Vector2i(x, y)
			if !board.is_solid(pos) && !dragon.body.has(pos) && pos != food_position:
				free_cells.append(pos)
	if free_cells.is_empty():
		valid_powerup_position = false
	else:
		valid_powerup_position = true
		var index = rng.randi_range(0, free_cells.size() - 1)
		next_powerup = powerup_manager.get_random_powerup(rng)
		powerup_position = free_cells[index]
		#update whatever visuals for powerup here probably


func spawn_food() -> void:
	# gather posible cells to place food in
	var free_cells: Array[Vector2i] = []
	for x in range(board.size.x):
		for y in range(board.size.y):
			var pos = Vector2i(x, y)
			if !board.is_solid(pos) && !dragon.body.has(pos):
				free_cells.append(pos)

	# check their is a place to put food and if so place one
	if free_cells.is_empty():
		#insert some sort of code to deal with reaching max amount of food possible for board size
		valid_food_position = false
	else:
		var index = rng.randi_range(0, free_cells.size() - 1)
		food_position = free_cells[index]
		#update whatever visuals for food here probably


func queue_turn(direction: Vector2i) -> void:
	started = true
	dragon.turn(direction)
