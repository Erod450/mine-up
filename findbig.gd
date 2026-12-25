@tool
extends EditorScript

func _run():
	var f = FileAccess.open("res://hra/scenes/main.tscn", FileAccess.READ)
	var header = ""
	var sizes = {}
	while not f.eof_reached():
		var line = f.get_line()
		if line.begins_with("["):
			header = line
		sizes[header] = sizes.get(header, 0) + line.length()
	var keys = sizes.keys()
	keys.sort_custom(func(a, b): return sizes[a] > sizes[b])
	for k in keys.slice(0, 10):
		print("%.2f MB  %s" % [sizes[k] / 1048576.0, k])
