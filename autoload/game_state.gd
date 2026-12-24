extends Node

var essence := 0
var hp := Balance.MAX_HP
var stains := 0
var room := 0

func reset() -> void:
	essence = 0
	hp = Balance.MAX_HP
	stains = 0
	room = 0

func hurt(n: int) -> void:
	hp = maxi(hp - n, 0)

func heal(n: int) -> void:
	hp = mini(hp + n, Balance.MAX_HP)
