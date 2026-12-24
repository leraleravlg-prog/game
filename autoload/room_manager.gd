extends Node

signal room_changed(index: int, from_left: bool)

func goto(index: int, from_left: bool) -> void:
	room_changed.emit(clampi(index, 0, 2), from_left)
