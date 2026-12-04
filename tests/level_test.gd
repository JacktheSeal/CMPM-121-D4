extends "res://tests/test_case.gd"


func test_parser_loads_every_level():
	var session = Session.new(Vector2i(10, 10))
	var paths = session.level_paths
	for path in paths:
		var loaded = Level.new(path)
		assert_true(loaded.level_board != null)
		assert_true(loaded.level_board.size.x > 0 && loaded.level_board.size.y > 0)
		assert_true(not loaded.level_board.tiles.is_empty())
		for cell in loaded.level_board.tiles:
			assert_true(loaded.level_board.tiles[cell] in Board.TILES)


func test_every_level_has_clear_start():
	var session = Session.new(Vector2i(10, 10))
	var paths = session.level_paths
	for path in paths:
		var loaded = Level.new(path)
		var board = loaded.level_board
		assert_true(board != null)
		@warning_ignore("integer_division")
		var center = board.size / 2
		assert_true(not board.is_solid(center))
