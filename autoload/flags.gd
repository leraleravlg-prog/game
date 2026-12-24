extends Node

var doors := {}
var taken := {}

func open_door(id: String) -> void:
	doors[id] = true

func is_open(id: String) -> bool:
	return doors.get(id, false)

func take(id: String) -> void:
	taken[id] = true

func has_taken(id: String) -> bool:
	return taken.get(id, false)
