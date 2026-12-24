extends CharacterBody2D

signal parried
signal died

const ArtLib := preload("res://art.gd")

const HERO_H := 76.0
const ATK_TIME := 0.36
const ATK_HIT_FROM := 0.11
const ATK_HIT_TO := 0.21
const PARRY_TIME := 0.30
const PARRY_FROM := 0.02
const PARRY_TO := 0.22
const HURT_TIME := 0.30
const FLASK_TIME := 0.55
const FLASK_MAX := 3

const SPEC := {
	"idle": {"frames": ["p_idle"], "fps": 4, "loop": true},
	"walk": {"frames": ["p_walk1", "p_walk2"], "fps": 8, "loop": true},
	"wind": {"frames": ["p_atk1"], "fps": 1, "loop": false},
	"attack": {"frames": ["p_atk2"], "fps": 1, "loop": false},
	"parry": {"frames": ["p_parry"], "fps": 1, "loop": false},
	"hurt": {"frames": ["p_hurt"], "fps": 1, "loop": false},
}

var facing := 1.0
var coyote := 0.0
var frozen := false
var state := "idle"
var timer := 0.0
var invuln := 0.0
var flask := FLASK_MAX
var dead := false
var anim: AnimatedSprite2D
var hitbox: Area2D
var hit_shape: CollisionShape2D
var hit_done := false
var body: Polygon2D

func _ready() -> void:
	collision_layer = 1
	collision_mask = 2
	var cap := CapsuleShape2D.new()
	cap.radius = 7.0
	cap.height = 44.0
	var cs := CollisionShape2D.new()
	cs.shape = cap
	cs.position = Vector2(0.0, -22.0)
	add_child(cs)
	anim = ArtLib.make_actor(SPEC, HERO_H)
	if anim != null:
		add_child(anim)
	else:
		body = Polygon2D.new()
		body.polygon = PackedVector2Array([
			Vector2(-7, -76), Vector2(7, -76), Vector2(7, 0), Vector2(-7, 0)
		])
		body.color = Color(0.78, 0.74, 0.64)
		add_child(body)
	hitbox = Area2D.new()
	hitbox.collision_layer = 16
	hitbox.collision_mask = 4
	hitbox.monitoring = false
	hit_shape = CollisionShape2D.new()
	var rs := RectangleShape2D.new()
	rs.size = Vector2(26, 34)
	hit_shape.shape = rs
	hit_shape.position = Vector2(22, -40)
	hitbox.add_child(hit_shape)
	add_child(hitbox)
	hitbox.area_entered.connect(_on_hit)

func _physics_process(dt: float) -> void:
	invuln = maxf(invuln - dt, 0.0)
	timer = maxf(timer - dt, 0.0)
	if dead:
		velocity.x = move_toward(velocity.x, 0.0, 320.0 * dt)
	elif frozen:
		velocity.x = 0.0
	else:
		_actions(dt)
	_gravity(dt)
	move_and_slide()
	_anim_tick()

func _actions(dt: float) -> void:
	match state:
		"attack":
			var el := ATK_TIME - timer
			if el >= ATK_HIT_FROM and el <= ATK_HIT_TO and not hit_done:
				_hit_on()
			if el > ATK_HIT_TO:
				_hit_off()
			if timer <= 0.0:
				state = "idle"
			velocity.x = move_toward(velocity.x, 0.0, 320.0 * dt)
			return
		"parry":
			if timer <= 0.0:
				state = "idle"
			velocity.x = move_toward(velocity.x, 0.0, 420.0 * dt)
			return
		"hurt":
			if timer <= 0.0:
				state = "idle"
			velocity.x = move_toward(velocity.x, 0.0, 260.0 * dt)
			return
		"flask":
			if timer <= 0.0:
				state = "idle"
			velocity.x = move_toward(velocity.x, 0.0, 320.0 * dt)
			return
	coyote = Balance.COYOTE if is_on_floor() else maxf(coyote - dt, 0.0)
	velocity.x = move_toward(velocity.x, Touch.axis * Balance.SPEED, 900.0 * dt)
	if absf(Touch.axis) > 0.1:
		facing = signf(Touch.axis)
	if Touch.parry_just:
		_start_parry()
	elif Touch.attack_just:
		_start_attack()
	elif Touch.flask_just:
		_start_flask()
	elif Touch.jump_just and coyote > 0.0:
		velocity.y = Balance.JUMP
		coyote = 0.0
	if Touch.jump_held and velocity.y < -60.0:
		velocity.y += 420.0 * dt

func _gravity(dt: float) -> void:
	if not is_on_floor():
		velocity.y = minf(velocity.y + Balance.GRAVITY * dt, 420.0)

func _anim_tick() -> void:
	if anim == null:
		return
	var want := "idle"
	match state:
		"attack":
			want = "attack" if (ATK_TIME - timer) >= ATK_HIT_FROM else "wind"
		"parry":
			want = "parry"
		"hurt":
			want = "hurt"
		_:
			want = "walk" if absf(velocity.x) > 8.0 and is_on_floor() else "idle"
	if anim.animation != want and anim.sprite_frames.has_animation(want):
		anim.play(want)
	anim.flip_h = facing < 0.0
	if body != null:
		body.scale.x = facing

func _start_attack() -> void:
	state = "attack"
	timer = ATK_TIME
	hit_done = false
	hit_shape.position.x = 22.0 * facing

func _start_parry() -> void:
	state = "parry"
	timer = PARRY_TIME
	_hit_off()

func _start_flask() -> void:
	if flask <= 0 or GameState.hp >= Balance.MAX_HP:
		return
	flask -= 1
	GameState.heal(1)
	state = "flask"
	timer = FLASK_TIME

func _hit_on() -> void:
	hit_done = true
	hitbox.monitoring = true

func _hit_off() -> void:
	hitbox.monitoring = false

func _on_hit(a: Area2D) -> void:
	if a.has_method("take_damage"):
		a.take_damage(1, global_position.x)

func take_damage(n: int, from_x: float) -> void:
	if dead or invuln > 0.0:
		return
	if state == "parry":
		var el := PARRY_TIME - timer
		if el >= PARRY_FROM and el <= PARRY_TO:
			invuln = 0.12
			parried.emit()
			return
	GameState.hurt(n)
	invuln = Balance.HURT_INVULN
	state = "hurt"
	timer = HURT_TIME
	var dir := signf(global_position.x - from_x)
	if dir == 0.0:
		dir = -facing
	velocity.x = 160.0 * dir
	velocity.y = -130.0
	if GameState.hp <= 0:
		_die()

func execute(target: Node) -> void:
	if target != null and target.has_method("take_damage"):
		target.take_damage(3, global_position.x)

func _die() -> void:
	dead = true
	state = "hurt"
	timer = 999.0
	_hit_off()
	GameState.shadow_room = GameState.room
	GameState.shadow_pos = global_position
	var sh := Sprite2D.new()
	var t: Texture2D = ArtLib.tex("p_idle")
	if t != null:
		sh.texture = t
		var s: float = HERO_H / float(t.get_height())
		sh.scale = Vector2(s, s)
		sh.offset = Vector2(0.0, -HERO_H * 0.5)
		sh.modulate = Color(0.42, 0.40, 0.55, 0.85)
		sh.z_index = -1
		sh.position = global_position
		get_parent().add_child(sh)
	died.emit()
