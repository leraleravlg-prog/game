extends Node

var axis := 0.0
var jump_held := false
var attack_held := false
var jump_just := false
var attack_just := false

var _t_jump := false
var _t_attack := false
var _t_axis := 0.0
var _prev_jump := false
var _prev_attack := false

func _process(_d: float) -> void:
	var a := _t_axis
	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A):
		a = -1.0
	elif Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D):
		a = 1.0
	axis = a
	jump_held = _t_jump or Input.is_key_pressed(KEY_SPACE)
	attack_held = _t_attack or Input.is_key_pressed(KEY_X)
	jump_just = jump_held and not _prev_jump
	attack_just = attack_held and not _prev_attack
	_prev_jump = jump_held
	_prev_attack = attack_held

func set_axis(v: float) -> void:
	_t_axis = clampf(v, -1.0, 1.0)

func press(what: String) -> void:
	match what:
		"jump": _t_jump = true
		"attack": _t_attack = true

func release(what: String) -> void:
	match what:
		"jump": _t_jump = false
		"attack": _t_attack = false
