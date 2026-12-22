extends SceneTree
## A* on a grid with Godot's built-in AStarGrid2D.
## Run: godot --headless --path . -s grid_path.gd

const MAP := [
	"S...#....",
	".##.#.##.",
	".#..#.#..",
	".#.##.#.#",
	".#......G",
]


func _init() -> void:
	var grid := AStarGrid2D.new()
	grid.region = Rect2i(0, 0, MAP[0].length(), MAP.size())
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_MANHATTAN
	grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_MANHATTAN
	grid.update()  # call this before marking walls: it clears them
	var start := Vector2i.ZERO
	var goal := Vector2i.ZERO
	for y in MAP.size():
		for x in MAP[y].length():
			match MAP[y][x]:
				"#": grid.set_point_solid(Vector2i(x, y))
				"S": start = Vector2i(x, y)
				"G": goal = Vector2i(x, y)
	var path := grid.get_id_path(start, goal)
	for y in MAP.size():
		var row := ""
		for x in MAP[y].length():
			var on_path: bool = Vector2i(x, y) in path and MAP[y][x] == "."
			row += "o" if on_path else MAP[y][x]
		print(row)
	print("%d steps" % (path.size() - 1))
	quit()
