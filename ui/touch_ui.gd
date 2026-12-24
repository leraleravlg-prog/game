extends CanvasLayer

var knob: ColorRect
var drag := -1
var origin := Vector2.ZERO

func _ready() -> void:
	var stick := Control.new()
	stick.position = Vector2(SafeArea.left, 200)
	stick.size = Vector2(64, 64)
	var base := ColorRect.new()
	base.color = Color(0.30, 0.28, 0.26, 0.35)
	base.size = Vector2(64, 64)
	stick.add_child(base)
	knob = ColorRect.new()
	knob.color = Color(0.72, 0.62, 0.44, 0.7)
	knob.size = Vector2(22, 22)
	knob.position = Vector2(21, 21)
	stick.add_child(knob)
	add_child(stick)
	_btn("attack", Vector2(528, 208), 26)
	_btn("parry", Vector2(470, 244), 20)
	_btn("jump", Vector2(586, 178), 20)
	_btn("flask", Vector2(474, 186), 17)

func _btn(what: String, pos: Vector2, r: float) -> void:
	var b := Button.new()
	b.position = pos
	b.size = Vector2(r * 2.0, r * 2.0)
	b.modulate = Color(1, 1, 1, 0.35)
	b.button_down.connect(func(): Touch.press(what))
	b.button_up.connect(func(): Touch.release(what))
	add_child(b)

func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		var t := e as InputEventScreenTouch
		if t.pressed and t.position.x < 340.0:
			drag = t.index
			origin = t.position
		elif not t.pressed and t.index == drag:
			drag = -1
			Touch.set_axis(0.0)
			knob.position = Vector2(21, 21)
	elif e is InputEventScreenDrag:
		var m := e as InputEventScreenDrag
		if m.index == drag:
			var d: float = (m.position.x - origin.x) / 32.0
			Touch.set_axis(d)
			knob.position = Vector2(21 + clampf(d, -1.0, 1.0) * 16.0, 21)
