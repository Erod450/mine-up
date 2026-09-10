class_name TestEffect
extends ItemEffect

var stat_name = "test_stat"

func apply(_context: Dictionary) -> void:
	if not (stat_name in Global):
		return
	
	var new_value = Global.get(stat_name) + 1
	Global.set(stat_name, new_value)
	Global.stat_changed.emit(stat_name, new_value)
