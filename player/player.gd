extends CharacterBody2D

var facing := 1.0
var coyote := 0.0
var frozen := false
var body: Polygon2D

func _ready() -> void:
	collision_layer = 1
	collision_mask = 2
	var cap := CapsuleShape2D.new()
	cap.radius = 6.0
	cap.height = 22.0
	var cs := CollisionShape2D.new()
	cs.shape = cap
	add_child(cs)
	body = Polygon2D.new()
	body.polygon = PackedVector2Array([
		Vector2(-7, -11), Vector2(7, -11), Vector2(7, 11), Vector2(-7, 11)
	])
	body.color = Color(0.78, 0.74, 0.64)
	add_child(body)

func _physics_process(dt: float) -> void:
	if frozen:
		velocity.x = 0.0
		move_and_slide()
		return
	coyote = Balance.COYOTE if is_on_floor() else maxf(coyote - dt, 0.0)
	velocity.x = move_toward(velocity.x, Touch.axis * Balance.SPEED, 900.0 * dt)
	if absf(Touch.axis) > 0.1:
		facing = signf(Touch.axis)
		body.scale.x = facing
	if not is_on_floor():
		velocity.y = minf(velocity.y + Balance.GRAVITY * dt, 420.0)
	if Touch.jump_just and coyote > 0.0:
		velocity.y = Balance.JUMP
		coyote = 0.0
	if Touch.jump_held and velocity.y < -60.0:
		velocity.y += 420.0 * dt
	move_and_slide()
