extends Node
## The flow of the whole game: title, climb, pause, result, and back again.

enum Screen { TITLE, PLAYING, PAUSED, RESULT }

var screen := Screen.TITLE
var world: World
var hud: Hud
var menu := Menu.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(menu)
	menu.play.connect(start)
	menu.resume.connect(_resume)
	menu.quit_to_title.connect(_to_title)
	_to_title()


func start(tower: int) -> void:
	_clear_world()
	menu.close()
	Sound.start_music()  # after a click or key press, which browsers insist on
	world = World.new()
	world.process_mode = Node.PROCESS_MODE_PAUSABLE
	world.setup(tower)
	world.won.connect(_on_won)
	world.lost.connect(_on_lost)
	hud = Hud.new()
	hud.world = world
	add_child(world)
	add_child(hud)
	screen = Screen.PLAYING


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if screen == Screen.PLAYING:
			_pause()
		elif screen == Screen.PAUSED:
			_resume()
	elif event.is_action_pressed("restart") and screen in [Screen.PLAYING, Screen.RESULT]:
		start(world.tower_index)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and screen == Screen.PLAYING:
		_pause()


func _pause() -> void:
	screen = Screen.PAUSED
	get_tree().paused = true
	menu.paused()


func _resume() -> void:
	screen = Screen.PLAYING
	menu.close()
	get_tree().paused = false


func _on_won(milliseconds: int) -> void:
	screen = Screen.RESULT
	var is_best: bool = Settings.finish(world.tower_index, milliseconds)
	menu.result(true, world.tower_index, milliseconds, is_best)


func _on_lost() -> void:
	screen = Screen.RESULT
	menu.result(false, world.tower_index, 0, false)


func _to_title() -> void:
	_clear_world()
	screen = Screen.TITLE
	menu.title()


func _clear_world() -> void:
	get_tree().paused = false
	Sound.set_danger(0.0)
	if world:
		world.queue_free()
		hud.queue_free()
		world = null
