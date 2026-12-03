## One run at the game: the board and the dragon on it, from the first tick until the
## run ends. Rules that involve more than the dragon (food, score, what the dragon can
## run into) belong here, so Dragon stays about movement and app/ only draws.
class_name Session
extends RefCounted

var board: Board
var dragon: Dragon
var food_position: Vector2i  # stores the positions food are currently at
var valid_food_position: bool = true
var rng: RandomNumberGenerator
var score: int
var started: bool
var game_over: bool


func _init(grid_size: Vector2i) -> void:
	game_over = false
	started = false
	board = Board.bordered(grid_size)
	dragon = Dragon.new(grid_size)
	rng = RandomNumberGenerator.new()
	rng.seed = 10  # set seed here
	valid_food_position = true
	score = 0
	spawn_food()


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

	# look for food and eat it if their
	if valid_food_position && dragon_head == food_position:
		score += 1
		dragon.grow(1)
		spawn_food()

	# check for death
	if board.is_solid(dragon_head) || dragon.body.rfind(dragon_head) > 0:
		# trigger game over
		game_over = true


func spawn_food() -> void:
	# gatther posible cells to place food in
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
