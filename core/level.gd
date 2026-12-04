## generates levels based on a text file
class_name Level
extends RefCounted

var level_board: Board


func _init(level_path: String):
	var level_str := get_text_from_file(level_path)
	if level_str.is_empty():
		push_error("level didnt string")
		return
	convert_text_to_level(level_str)


static func get_text_from_file(path: String) -> String:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("do better")
		return ""
	var text := file.get_as_text()
	file.close()
	return text


func convert_text_to_level(level_str: String):
	var legend: Dictionary = {}
	var map_lines: PackedStringArray = PackedStringArray()
	var mode = ""

	# read file and seperate into legend and map
	for raw_line in level_str.split("\n"):
		var line = raw_line.strip_edges(false, true)
		var trimmed = line.strip_edges()
		if trimmed.is_empty():
			continue
		if trimmed == "legend:":
			mode = "legend"
			continue
		if trimmed == "map:":
			mode = "map"
			continue

		if mode == "legend":
			var parts = trimmed.split("=", false, 1)
			if parts.size() == 2:
				var symbol = parts[0].strip_edges()
				var kind = parts[1].strip_edges()
				if symbol.length() == 1 && !(kind.is_empty()):
					legend[symbol] = kind
		elif mode == "map":
			map_lines.append(line)

	# convert level strings and legend into a damn board
	var height = map_lines.size()
	level_board = Board.new()
	var width = 0
	for y in height:
		var row: String = map_lines[y]
		width = max(width, row.length())
		for x in row.length():
			var ch = row.substr(x, 1)
			if ch in legend:
				level_board.tiles[Vector2i(x, y)] = legend[ch]
			else:
				print(ch)
				push_error("something whent wrong bozo, didnt map correctly")
				return
	level_board.size = Vector2i(width, height)
