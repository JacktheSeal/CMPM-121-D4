extends "res://tests/test_case.gd"


func test_a_tick_moves_the_dragon_head() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.tick()
	assert_eq(session.dragon.body[0], Vector2i(6, 5))


func test_the_dragon_starts_on_open_floor_inside_a_wall() -> void:
	var session := Session.new(Vector2i(10, 10))
	assert_true(session.board.is_solid(Vector2i(0, 0)))
	assert_true(not session.board.is_solid(session.dragon.body[0]))


func test_eating_grows_body_by_chosen_amount() -> void:
	var session := Session.new(Vector2i(10, 10))
	var initial_length := session.dragon.body.size()
	session.food_position = session.dragon.body[0] + Vector2i.RIGHT
	session.valid_food_position = true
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
