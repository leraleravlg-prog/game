class_name Art
extends RefCounted

const ROOT := "res://"

static func tex(name: String) -> Texture2D:
	var p: String = ROOT + name + ".png"
	if not ResourceLoader.exists(p):
		push_warning("нет спрайта: " + p)
		return null
	return load(p) as Texture2D

static func make_actor(spec: Dictionary, target_h: float) -> AnimatedSprite2D:
	var any: Texture2D = null
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	for key in spec.keys():
		var data: Dictionary = spec[key]
		var an: String = String(key)
		frames.add_animation(an)
		frames.set_animation_speed(an, maxf(float(data.get("fps", 8)), 1.0))
		frames.set_animation_loop(an, bool(data.get("loop", false)))
		for fname in data.get("frames", []):
			var t: Texture2D = tex(String(fname))
			if t == null:
				continue
			if any == null:
				any = t
			frames.add_frame(an, t)
	if any == null:
		return null
	var s: float = target_h / float(any.get_height())
	var a := AnimatedSprite2D.new()
	a.sprite_frames = frames
	a.scale = Vector2(s, s)
	a.offset = Vector2(0.0, -target_h * 0.5)
	a.centered = true
	a.animation = "idle" if frames.has_animation("idle") else String(frames.get_animation_names()[0])
	a.play(a.animation)
	return a
