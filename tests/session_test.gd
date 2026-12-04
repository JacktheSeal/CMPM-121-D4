extends "res://tests/test_case.gd"


func test_a_tick_moves_the_dragon_head() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.queue_turn(Vector2i.RIGHT)
	session.tick()
	assert_eq(session.dragon.body[0], Vector2i(6, 5))


func test_the_dragon_starts_on_open_floor_inside_a_wall() -> void:
	var session := Session.new(Vector2i(10, 10))
	assert_true(session.board.is_solid(Vector2i(0, 0)))
	assert_true(not session.board.is_solid(session.dragon.body[0]))


func test_eating_grows_body_by_chosen_amount() -> void:
	var session := Session.new(Vector2i(10, 10))
	var initial_length := session.dragon.body.size()
	session.food_position = Vector2i(6, 5)
	session.valid_food_position = true
	session.queue_turn(Vector2i.RIGHT)
	session.tick()
	assert_eq(session.dragon.body.size(), initial_length + 1)
	assert_eq(session.score, 1)


func test_spawned_food_never_appears_on_dragon_body() -> void:
	var session := Session.new(Vector2i(10, 10))
	for _step in 20:
		var next_head := session.dragon.body[0] + session.dragon.heading
		next_head = Vector2i(
			posmod(next_head.x, session.dragon.size.x), posmod(next_head.y, session.dragon.size.y)
		)
		session.food_position = next_head
		session.valid_food_position = true
		session.tick()
		if session.valid_food_position:
			assert_true(not session.dragon.body.has(session.food_position))
			assert_true(not session.board.is_solid(session.food_position))


func test_nothing_moves_until_first_input() -> void:
	var session := Session.new(Vector2i(10, 10))
	var start_head: Vector2i = session.dragon.body[0]
	session.tick()
	assert_eq(session.dragon.body[0], start_head)
	assert_true(not session.game_over)


func test_hitting_wall_ends_run() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.queue_turn(Vector2i.RIGHT)
	for _i in 40:
		session.tick()
	assert_true(session.game_over)


func test_biting_body_ends_run() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.dragon.body = [
		Vector2i(6, 5),
		Vector2i(6, 6),
		Vector2i(5, 6),
		Vector2i(5, 5),
		Vector2i(5, 4),
	]
	session.dragon.heading = Vector2i.RIGHT
	session.started = true
	session.queue_turn(Vector2i.DOWN)
	session.tick()
	assert_true(session.game_over)


func test_chasing_tail_into_vacating_cell_is_safe() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.dragon.body = [
		Vector2i(5, 5),
		Vector2i(5, 6),
		Vector2i(6, 6),
		Vector2i(6, 5),
	]
	session.dragon.heading = Vector2i.RIGHT
	session.started = true
	session.tick()
	assert_true(not session.game_over)
	assert_eq(session.dragon.body[0], Vector2i(6, 5))


func test_double_up_grows_body_by_chosen_amount() -> void:
	var session := Session.new(Vector2i(10, 10))
	var initial_length := session.dragon.body.size()
	session.food_position = Vector2i(6, 5)
	session.valid_food_position = true
	session.powerup_active = true
	session.current_powerup = "doubleUp"
	session.queue_turn(Vector2i.RIGHT)
	session.tick()
	assert_eq(session.dragon.body.size(), initial_length + 2)
	assert_eq(session.score, 2)


func test_magnet_attracts_food() -> void:
	var session := Session.new(Vector2i(10, 10))
	var initial_length := session.dragon.body.size()
	session.food_position = Vector2i(7, 5)
	session.valid_food_position = true
	session.powerup_active = true
	session.current_powerup = "magnet"
	session.queue_turn(Vector2i.RIGHT)
	session.tick()
	assert_eq(session.dragon.body.size(), initial_length + 1)
	assert_eq(session.score, 1)
