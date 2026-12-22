extends SceneTree
## Pure random vs a shuffled bag: the longest wait for one of four items.
## Run: godot --headless --path . -s bag.gd


func _init() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2026
	var pure := func() -> int: return rng.randi_range(0, 3)
	var bag: Array[int] = []
	var bagged := func() -> int:
		if bag.is_empty():
			bag.assign([0, 1, 2, 3])
			for i in range(3, 0, -1):  # Fisher-Yates, using OUR generator
				var j := rng.randi_range(0, i)
				var held := bag[i]
				bag[i] = bag[j]
				bag[j] = held
		return bag.pop_back()
	print("pure random: longest wait %d draws" % _longest_wait(pure))
	print("shuffle bag: longest wait %d draws" % _longest_wait(bagged))
	quit()


func _longest_wait(draw: Callable) -> int:
	var wait := 0
	var longest := 0
	for i in 10000:
		wait += 1
		if draw.call() == 0:
			longest = maxi(longest, wait)
			wait = 0
	return longest
