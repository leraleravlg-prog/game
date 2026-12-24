extends Node

var axis := 0.0
var jump_held := false
var attack_held := false
var parry_held := false
var flask_held := false
var jump_just := false
var attack_just := false
var parry_just := false
var flask_just := false

var _t_jump := false
var _t_attack := false
var _t_parry := false
var _t_flask := false
var _t_axis := 0.0
var _pj := false
var _pa := false
var _pp := false
var _pf := false

func _process(_d: float) -> void:
	var a := _t_axis
	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A):
		a = -1.0
	elif Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D):
		a = 1.0
	axis = a
	jump_held = _t_jump or Input.is_key_pressed(KEY_SPACE)
	attack_held = _t_attack or Input.is_key_pressed(KEY_X)
	parry_held = _t_parry or Input.is_key_pressed(KEY_C)
	flask_held = _t_flask or Input.is_key_pressed(KEY_V)
	jump_just = jump_held and not _pj
	attack_just = attack_held and not _pa
	parry_just = parry_held and not _pp
	flask_just = flask_held and not _pf
	_pj = jump_held
	_pa = attack_held
	_pp = parry_held
	_pf = flask_held

func set_axis(v: float) -> void:
	_t_axis = clampf(v, -1.0, 1.0)

func press(what: String) -> void:
	match what:
		"jump": _t_jump = true
		"attack": _t_attack = true
		"parry": _t_parry = true
		"flask": _t_flask = true

func release(what: String) -> void:
	match what:
		"jump": _t_jump = false
		"attack": _t_attack = false
		"parry": _t_parry = false
		"flask": _t_flask = false
