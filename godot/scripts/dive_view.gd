extends Node2D
## Màn lặn: thế giới cuộn dọc, thợ lặn bơi bằng cần ảo (hoặc WASD/mũi tên), súng lao tự bắn con gần nhất.
## Hình lấy qua Art.tex(); hiện đều là hình tạm trong res://art/tam/.

const W := 540.0
const H := 960.0
const WALL := 64.0
const PX := DiveSim.PX_PER_M
const SEABED_Y := DiveSim.MAX_DEPTH_M * PX
const SWIM_SPEED := 230.0
const FIRE_RANGE := 320.0
const FIRE_COOLDOWN := 0.55
const BOLT_SPEED := 720.0
const GAUGE_TOP := 150.0
const GAUGE_LEN := 640.0

var sim: DiveSim
var rng := RandomNumberGenerator.new()

var bg: Node2D
var diver: Sprite2D
var cam: Camera2D
var fish_layer: Node2D
var bolt_layer: Node2D
var decor_layer: Node2D
var bubble_layer: Node2D
var ledges: Array[Rect2] = []
var bubbles: Array[Dictionary] = []  # {node, life}
var bubble_cd := 0.0

var fish: Array[Dictionary] = []  # {node, type, hp, dir, radius, phase}
var bolts: Array[Dictionary] = []  # {node, dir, life}
var vel := Vector2.ZERO
var fire_cd := 0.0
var invuln := 0.0
var t := 0.0
var over := false

var joy: Joystick
var lbl_fish: Label
var lbl_scrap: Label
var bar_o2: ProgressBar
var bar_hp: ProgressBar
var gauge: Control
var end_box: Control
var end_title: Label
var end_stats: Label


func _ready() -> void:
	Progress.ensure_loaded()
	sim = DiveSim.new(Progress.o2_max())
	rng.randomize()
	_build_world()
	_build_hud()
	_spawn_fish()


func _build_world() -> void:
	_make_ledges()
	bg = Node2D.new()
	bg.draw.connect(_draw_world)
	add_child(bg)
	fish_layer = Node2D.new()
	add_child(fish_layer)
	bolt_layer = Node2D.new()
	add_child(bolt_layer)

	decor_layer = Node2D.new()
	add_child(decor_layer)
	_spawn_decor()
	bubble_layer = Node2D.new()
	add_child(bubble_layer)

	var ship := Sprite2D.new()
	ship.texture = Art.tex("nautilus")
	ship.position = Vector2(W / 2.0, -30.0)
	add_child(ship)

	diver = Sprite2D.new()
	diver.texture = Art.tex("diver")
	diver.position = Vector2(W / 2.0, 40.0)
	add_child(diver)

	cam = Camera2D.new()
	cam.limit_left = 0
	cam.limit_right = int(W)
	cam.limit_top = -420
	cam.limit_bottom = int(SEABED_Y + 300.0)
	cam.position = Vector2(W / 2.0, diver.position.y)
	add_child(cam)
	cam.make_current()


func _depth_color(m: float) -> Color:
	var k := clampf(m / DiveSim.MAX_DEPTH_M, 0.0, 1.0)
	return Color("27c5e8").lerp(Color("041a33"), pow(k, 0.7))


func _draw_world() -> void:
	bg.draw_rect(Rect2(-100.0, -700.0, W + 200.0, 700.0), Color("bfe9f7"))
	var strips := 80
	var sh := SEABED_Y / strips
	for k in range(strips):
		bg.draw_rect(Rect2(0.0, k * sh, W, sh + 1.0), _depth_color(k * sh / PX))
	var rock := Art.tex("rock")
	_rock_rect(rock, Rect2(0.0, 0.0, WALL, SEABED_Y + 300.0), 0.0)
	_rock_rect(rock, Rect2(W - WALL, 0.0, WALL, SEABED_Y + 300.0), 0.0)
	_rock_rect(rock, Rect2(0.0, SEABED_Y, W, 300.0), 0.0)
	for rect in ledges:
		_rock_rect(rock, rect, 0.0)
	for k in range(5):
		var x := 90.0 + k * 90.0
		bg.draw_colored_polygon(PackedVector2Array([Vector2(x, 0.0), Vector2(x + 46.0, 0.0), Vector2(x - 60.0, 620.0), Vector2(x - 150.0, 620.0)]), Color(1, 1, 1, 0.07))


func _rock_rect(tex: Texture2D, rect: Rect2, _m: float) -> void:
	if tex:
		bg.draw_texture_rect(tex, rect, true)
	else:
		bg.draw_rect(rect, Color("5c7366"))


func _spawn_fish() -> void:
	for type in DiveSim.FISH_TYPES:
		var spec: Dictionary = DiveSim.FISH_TYPES[type]
		var tex := Art.tex(type)
		for k in range(int(spec.count)):
			var n := Sprite2D.new()
			n.texture = tex
			var y := rng.randf_range(float(spec.min_m) * PX, SEABED_Y - 60.0)
			n.position = Vector2(rng.randf_range(WALL + 30.0, W - WALL - 30.0), y)
			fish_layer.add_child(n)
			var radius := 14.0
			if tex:
				radius = maxf(tex.get_width(), tex.get_height()) * 0.4
			fish.append({
				"node": n, "type": type, "hp": int(spec.hp),
				"dir": 1.0 if rng.randf() < 0.5 else -1.0,
				"radius": radius, "phase": rng.randf() * TAU,
			})


# ---------- HUD ----------

func _build_hud() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)
	var layer := Control.new()
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.theme = UiTheme.make()
	canvas.add_child(layer)

	var top := PanelContainer.new()
	top.position = Vector2(14.0, 14.0)
	layer.add_child(top)
	var box := VBoxContainer.new()
	top.add_child(box)
	lbl_fish = _hud_row(box, "ca_nho")
	lbl_scrap = _hud_row(box, "bolt")

	var bars := VBoxContainer.new()
	bars.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	bars.offset_left = -190.0
	bars.offset_right = -14.0
	bars.offset_top = 14.0
	layer.add_child(bars)
	bar_o2 = _bar(bars, "O2", Color("38c6f4"))
	bar_hp = _bar(bars, "Máu", Color("e8505b"))

	gauge = Control.new()
	gauge.position = Vector2(10.0, 0.0)
	gauge.size = Vector2(90.0, H)
	gauge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gauge.draw.connect(_draw_gauge)
	layer.add_child(gauge)

	joy = Joystick.new()
	joy.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	joy.offset_left = 10.0
	joy.offset_right = 330.0
	joy.offset_top = -340.0
	joy.offset_bottom = -10.0
	layer.add_child(joy)

	end_box = Control.new()
	end_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	end_box.visible = false
	layer.add_child(end_box)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	end_box.add_child(dim)
	var col := VBoxContainer.new()
	col.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	col.grow_horizontal = Control.GROW_DIRECTION_BOTH
	col.grow_vertical = Control.GROW_DIRECTION_BOTH
	col.add_theme_constant_override("separation", 18)
	end_box.add_child(col)
	end_title = Label.new()
	end_title.add_theme_font_size_override("font_size", 40)
	end_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(end_title)
	end_stats = Label.new()
	end_stats.add_theme_font_size_override("font_size", 24)
	end_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(end_stats)
	var again := Button.new()
	again.text = "Lặn lại"
	again.custom_minimum_size = Vector2(200.0, 64.0)
	again.add_theme_font_size_override("font_size", 26)
	again.pressed.connect(func() -> void: get_tree().reload_current_scene())
	col.add_child(again)
	var home := Button.new()
	home.text = "Về tàu Nautilus"
	home.custom_minimum_size = Vector2(200.0, 64.0)
	home.add_theme_font_size_override("font_size", 26)
	home.pressed.connect(func() -> void: get_tree().change_scene_to_file("res://scenes/hub.tscn"))
	col.add_child(home)


func _hud_row(parent: Control, icon: String) -> Label:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var tr := TextureRect.new()
	tr.texture = Art.tex(icon)
	tr.custom_minimum_size = Vector2(36.0, 26.0)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	row.add_child(tr)
	var l := Label.new()
	l.text = "0"
	l.custom_minimum_size = Vector2(70.0, 0.0)
	l.add_theme_font_size_override("font_size", 24)
	row.add_child(l)
	return l


func _bar(parent: Control, text: String, color: Color) -> ProgressBar:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var l := Label.new()
	l.text = text
	l.custom_minimum_size = Vector2(40.0, 0.0)
	row.add_child(l)
	var b := ProgressBar.new()
	b.custom_minimum_size = Vector2(130.0, 20.0)
	b.show_percentage = false
	b.max_value = 100.0
	b.value = 100.0
	var fill := StyleBoxFlat.new()
	fill.bg_color = color
	b.add_theme_stylebox_override("fill", fill)
	row.add_child(b)
	return b


func _gauge_y(depth_m: float) -> float:
	return GAUGE_TOP + depth_m / DiveSim.MAX_DEPTH_M * GAUGE_LEN


func _draw_gauge() -> void:
	var x := 36.0
	var font := ThemeDB.fallback_font
	gauge.draw_line(Vector2(x, GAUGE_TOP), Vector2(x, GAUGE_TOP + GAUGE_LEN), Color(1, 1, 1, 0.85), 3.0)
	var ship := Art.tex("nautilus")
	if ship:
		gauge.draw_texture_rect(ship, Rect2(x - 26.0, GAUGE_TOP - 40.0, 56.0, 20.0), false)
	for type in DiveSim.FISH_TYPES:
		var m: float = DiveSim.FISH_TYPES[type].min_m
		var y := _gauge_y(m)
		gauge.draw_circle(Vector2(x + 30.0, y), 20.0, Color(0.05, 0.25, 0.4, 0.8))
		var tex := Art.tex(type)
		if tex:
			var k := minf(30.0 / tex.get_width(), 22.0 / tex.get_height())
			var sz := tex.get_size() * k
			gauge.draw_texture_rect(tex, Rect2(Vector2(x + 30.0, y) - sz / 2.0, sz), false)
		gauge.draw_string(font, Vector2(x + 6.0, y + 34.0), "%dm" % int(m), HORIZONTAL_ALIGNMENT_LEFT, -1.0, 15)
	var dy := _gauge_y(sim.depth_m)
	gauge.draw_circle(Vector2(x, dy), 18.0, Color("1f9be0"))
	gauge.draw_string(font, Vector2(x - 18.0, dy + 5.0), "%d" % int(sim.depth_m), HORIZONTAL_ALIGNMENT_CENTER, 36.0, 16)


# ---------- Vòng lặp ----------

func _process(dt: float) -> void:
	if over:
		return
	t += dt
	invuln = maxf(0.0, invuln - dt)
	_move_diver(dt)
	_update_fish(dt)
	_auto_fire(dt)
	_update_bolts(dt)
	_update_bubbles(dt)
	sim.update(dt, diver.position.y / PX)
	cam.position = Vector2(W / 2.0, diver.position.y)
	_refresh_hud()
	if sim.state != DiveSim.State.DIVING:
		_end_run()


func _input_dir() -> Vector2:
	var d := joy.value
	if d == Vector2.ZERO:
		var k := Vector2.ZERO
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
			k.x -= 1.0
		if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
			k.x += 1.0
		if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
			k.y -= 1.0
		if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
			k.y += 1.0
		d = k.limit_length(1.0)
	return d


func _move_diver(dt: float) -> void:
	vel = vel.move_toward(_input_dir() * SWIM_SPEED * Progress.swim_mult(), 900.0 * dt)
	var p := diver.position + vel * dt
	p.x = clampf(p.x, WALL + 18.0, W - WALL - 18.0)
	p.y = clampf(p.y, 4.0, SEABED_Y - 30.0)
	diver.position = p
	if vel.x < -10.0:
		diver.scale.x = -1.0
	elif vel.x > 10.0:
		diver.scale.x = 1.0
	diver.modulate.a = 0.5 if invuln > 0.0 and int(t * 12.0) % 2 == 0 else 1.0


func _update_fish(dt: float) -> void:
	for f in fish:
		var n: Sprite2D = f.node
		var spec: Dictionary = DiveSim.FISH_TYPES[f.type]
		var to_diver := diver.position - n.position
		if spec.chase and to_diver.length() < 420.0:
			var step := to_diver.normalized() * float(spec.speed) * dt
			n.position += step
			if absf(step.x) > 0.01:
				n.scale.x = signf(step.x)
		else:
			n.position.x += f.dir * float(spec.speed) * dt
			n.position.y += sin(t * 2.0 + f.phase) * 10.0 * dt
			if n.position.x < WALL + 24.0:
				f.dir = 1.0
			elif n.position.x > W - WALL - 24.0:
				f.dir = -1.0
			n.scale.x = f.dir
		var dmg: float = spec.dmg
		if dmg > 0.0 and invuln <= 0.0 and to_diver.length() < f.radius + 20.0:
			sim.hit(dmg)
			invuln = 1.0
			vel = -to_diver.normalized() * 320.0


func _auto_fire(dt: float) -> void:
	fire_cd -= dt
	if fire_cd > 0.0:
		return
	var best := -1
	var best_d := FIRE_RANGE
	for k in range(fish.size()):
		var d: float = fish[k].node.position.distance_to(diver.position)
		if d < best_d:
			best_d = d
			best = k
	if best < 0:
		return
	fire_cd = FIRE_COOLDOWN * Progress.fire_cd_mult()
	var dir: Vector2 = (fish[best].node.position - diver.position).normalized()
	var n := Sprite2D.new()
	n.texture = Art.tex("harpoon")
	n.position = diver.position
	n.rotation = dir.angle()
	bolt_layer.add_child(n)
	bolts.append({"node": n, "dir": dir, "life": 0.9})


func _update_bolts(dt: float) -> void:
	for b in bolts.duplicate():
		var n: Sprite2D = b.node
		n.position += b.dir * BOLT_SPEED * dt
		b.life -= dt
		var used: bool = b.life <= 0.0
		if not used:
			for f in fish.duplicate():
				if f.node.position.distance_to(n.position) < f.radius + 8.0:
					f.hp -= 1
					used = true
					if f.hp <= 0:
						sim.catch_fish(f.type)
						f.node.queue_free()
						fish.erase(f)
					break
		if used:
			n.queue_free()
			bolts.erase(b)


func _refresh_hud() -> void:
	lbl_fish.text = str(sim.fish)
	lbl_scrap.text = str(sim.scrap)
	bar_o2.max_value = sim.o2_max
	bar_o2.value = sim.o2
	bar_hp.value = sim.hp
	gauge.queue_redraw()


func _end_run() -> void:
	over = true
	Progress.bank(sim)
	if sim.state == DiveSim.State.SURFACED:
		end_title.text = "Lên thuyền an toàn!"
	else:
		end_title.text = "Kiệt sức! Mất một nửa thu hoạch"
	end_stats.text = "Sâu nhất: %d m\nCá: %d    Ốc vít: %d" % [int(sim.max_depth_m), sim.banked_fish(), sim.banked_scrap()]
	end_box.visible = true


# ---------- Trang trí ----------

func _make_ledges() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 7
	for k in range(46):
		var y := 160.0 + k * (SEABED_Y - 260.0) / 46.0
		var w := r.randf_range(70.0, 170.0)
		var x := 0.0 if r.randf() < 0.5 else W - w
		ledges.append(Rect2(x, y, w, r.randf_range(34.0, 60.0)))


func _spawn_decor() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 21
	var spots: Array[Vector2] = []
	for rect in ledges:
		var inner_x := rect.position.x + rect.size.x - 26.0 if rect.position.x <= 0.0 else rect.position.x + 26.0
		spots.append(Vector2(inner_x, rect.position.y))
	for k in range(9):
		spots.append(Vector2(WALL + 30.0 + k * 48.0, SEABED_Y))
	for p in spots:
		var name := "seaweed" if r.randf() < 0.6 else "coral"
		var tex := Art.tex(name)
		if tex == null:
			continue
		var s := Sprite2D.new()
		s.texture = tex
		s.offset = Vector2(0.0, -tex.get_height() / 2.0)
		s.position = p + Vector2(0.0, 3.0)
		s.flip_h = r.randf() < 0.5
		decor_layer.add_child(s)


func _update_bubbles(dt: float) -> void:
	bubble_cd -= dt
	if bubble_cd <= 0.0:
		bubble_cd = 0.4
		var tex := Art.tex("bubble")
		if tex:
			var n := Sprite2D.new()
			n.texture = tex
			n.position = diver.position + Vector2(rng.randf_range(-8.0, 8.0), -16.0)
			n.scale = Vector2.ONE * rng.randf_range(0.6, 1.2)
			bubble_layer.add_child(n)
			bubbles.append({"node": n, "life": 1.6})
	for b in bubbles.duplicate():
		b.life -= dt
		b.node.position += Vector2(sin(t * 5.0 + b.node.position.y) * 12.0, -70.0) * dt
		b.node.modulate.a = clampf(b.life, 0.0, 1.0)
		if b.life <= 0.0:
			b.node.queue_free()
			bubbles.erase(b)
