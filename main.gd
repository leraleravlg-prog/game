extends Node2D

const PlayerScript := preload("res://player/player.gd")
const RoomScript := preload("res://world/room.gd")
const HudScript := preload("res://ui/hud.gd")
const TouchScript := preload("res://ui/touch_ui.gd")
const ArtLib := preload("res://art.gd")

var player: CharacterBody2D
var room: Node2D
var cam: Camera2D
var hud: CanvasLayer
var ui: CanvasLayer
var entry := Vector2(64, 200)

func _ready() -> void:
	RenderingServer.set_default_clear_color(Color(0.05, 0.05, 0.07))
	GameState.reset()
	player = PlayerScript.new()
	player.position = entry
	add_child(player)
	cam = Camera2D.new()
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_right = 640
	cam.limit_bottom = 288
	cam.position_smoothing_enabled = true
	cam.position_smoothing_speed = 7.0
	player.add_child(cam)
	cam.make_current()
	hud = HudScript.new()
	add_child(hud)
	ui = TouchScript.new()
	add_child(ui)
	player.died.connect(_on_died)
	RoomManager.room_changed.connect(_on_room)
	_open(0, false)

func _on_room(index: int, from_left: bool) -> void:
	_open(index, from_left)

func _open(index: int, from_left: bool) -> void:
	if room != null:
		room.queue_free()
	room = RoomScript.new()
	room.index = index
	add_child(room)
	room.door_left.connect(func(): _open(maxi(index - 1, 0), true))
	room.door_right.connect(func(): _open(mini(index + 1, 2), false))
	GameState.room = index
	entry = Vector2(56 if from_left else 584, 200)
	player.position = entry
	player.velocity = Vector2.ZERO
	_spawn_shadow(index)
	hud.refresh(GameState.hp, GameState.essence, player.flask)

func _spawn_shadow(index: int) -> void:
	if GameState.shadow_room != index:
		return
	var t: Texture2D = ArtLib.tex("p_idle")
	if t == null:
		return
	var sh := Sprite2D.new()
	sh.texture = t
	var s: float = 76.0 / float(t.get_height())
	sh.scale = Vector2(s, s)
	sh.offset = Vector2(0.0, -38.0)
	sh.modulate = Color(0.42, 0.40, 0.55, 0.85)
	sh.z_index = -1
	sh.position = GameState.shadow_pos
	room.add_child(sh)

func _on_died() -> void:
	await get_tree().create_timer(1.4).timeout
	get_tree().reload_current_scene()

func _process(_d: float) -> void:
	hud.refresh(GameState.hp, GameState.essence, player.flask)
