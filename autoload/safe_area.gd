extends Node

var left := 16.0
var right := 16.0
var top := 8.0
var bottom := 8.0

func _ready() -> void:
	_measure()
	get_viewport().size_changed.connect(_measure)

func _measure() -> void:
	var screen := DisplayServer.get_display_safe_area()
	var full := DisplayServer.window_get_size()
	if full.x <= 0 or full.y <= 0:
		return
	var scale := 640.0 / float(full.x)
	left = maxf(16.0, float(screen.position.x) * scale)
	top = maxf(8.0, float(screen.position.y) * scale)
	right = maxf(16.0, float(full.x - screen.end.x) * scale)
	bottom = maxf(8.0, float(full.y - screen.end.y) * scale)
