extends CanvasLayer

var hp_label: Label
var essence_label: Label
var flask_label: Label

func _ready() -> void:
	hp_label = Label.new()
	hp_label.position = Vector2(SafeArea.left, SafeArea.top)
	hp_label.add_theme_color_override("font_color", Color(0.86, 0.80, 0.68))
	add_child(hp_label)
	essence_label = Label.new()
	essence_label.position = Vector2(640.0 - SafeArea.right - 60.0, SafeArea.top)
	essence_label.add_theme_color_override("font_color", Color(0.78, 0.58, 0.28))
	add_child(essence_label)
	flask_label = Label.new()
	flask_label.position = Vector2(SafeArea.left, SafeArea.top + 16.0)
	flask_label.add_theme_color_override("font_color", Color(0.62, 0.72, 0.66))
	add_child(flask_label)

func refresh(hp: int, essence: int, flask: int) -> void:
	hp_label.text = "ЖИЗНЬ " + str(hp)
	essence_label.text = str(essence)
	flask_label.text = "ФЛЯГА " + str(flask)
