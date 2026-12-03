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


func _init(grid_size: Vector2i) -> void:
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
	dragon.tick()

	if valid_food_position && dragon.body[0] == food_position:
		score += 1
		dragon.grow(1) # controlls how much it grows, probably replace latter so its not magic number
		spawn_food()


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
