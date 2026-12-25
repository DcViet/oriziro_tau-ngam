extends Node2D
## Màn lặn: bơi bằng cần ảo (hoặc WASD/mũi tên), bấm nút lao để bắn (Space/J), trúng thì giằng co:
## giữ nút để kéo về, thả khi con vật vùng vẫy. Mang túi về tàu để bán.
## Hình lấy qua Art.tex(); hiện đều là hình tạm trong res://art/tam/.

const W := 540.0
const H := 960.0
const WALL := 64.0
const PX := DiveSim.PX_PER_M
const SWIM_SPEED := 230.0
const FIRE_RANGE := 300.0
const FIRE_COOLDOWN := 0.6
const BOLT_SPEED := 760.0
const GAUGE_TOP := 190.0
const GAUGE_LEN := 560.0

var site: Dictionary
var seabed_y := 0.0
var sim: DiveSim
var csim: CatchSim
var rng := RandomNumberGenerator.new()

var bg: Node2D
var diver: Sprite2D
var cam: Camera2D
var fish_layer: Node2D
var decor_layer: Node2D
var bubble_layer: Node2D
var line: Line2D

var fish: Array[Dictionary] = []  # {node, sp, dir, radius, phase, spooked}
var hooked: Dictionary = {}
var bolt: Dictionary = {}  # {node, dir, life}
var ledges: Array[Rect2] = []
var bubbles: Array[Dictionary] = []  # {node, life}
var bubble_cd := 0.0
var vel := Vector2.ZERO
var facing := 1.0
var fire_cd := 0.0
var was_holding := false
var invuln := 0.0
var t := 0.0
var over := false
var toast_left := 0.0

var joy: Joystick
var fire_btn: HoldButton
var lbl_bag: Label
var lbl_value: Label
var bar_o2: ProgressBar
var bar_hp: ProgressBar
var gauge: Control
var toast: Label
var fight_box: Control
var fight_name: Label
var fight_hint: Label
var bar_pull: ProgressBar
var bar_tension: ProgressBar
var tension_fill: StyleBoxFlat
var end_box: Control
var end_title: Label
var end_stats: Label


func _ready() -> void:
	Progress.ensure_loaded()
	site = Sites.LIST[Progress.current_site]
	seabed_y = float(site.depth) * PX
	sim = DiveSim.new(site, Progress.o2_max(), Progress.bag_cap())
	rng.randomize()
	_build_world()
	_build_hud()
	_spawn_fish()


# ---------- Thế giới ----------

func _build_world() -> void:
	_make_ledges()
	bg = Node2D.new()
	bg.draw.connect(_draw_world)
	add_child(bg)
	decor_layer = Node2D.new()
	add_child(decor_layer)
	_spawn_decor()
	fish_layer = Node2D.new()
	add_child(fish_layer)
	line = Line2D.new()
	line.width = 2.0
	line.default_color = Color("e9eef2")
	add_child(line)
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
	cam.limit_bottom = int(seabed_y + 300.0)
	cam.position = Vector2(W / 2.0, diver.position.y)
	add_child(cam)
	cam.make_current()


func _draw_world() -> void:
	bg.draw_rect(Rect2(-100.0, -700.0, W + 200.0, 700.0), Color("bfe9f7"))
	var top := Color(str(site.top))
	var bottom := Color(str(site.bottom))
	var strips := 80
	var sh := seabed_y / strips
	for k in range(strips):
		bg.draw_rect(Rect2(0.0, k * sh, W, sh + 1.0), top.lerp(bottom, pow(float(k) / strips, 0.7)))
	for k in range(5):
		var x := 90.0 + k * 90.0
		bg.draw_colored_polygon(PackedVector2Array([Vector2(x, 0.0), Vector2(x + 46.0, 0.0), Vector2(x - 60.0, 620.0), Vector2(x - 150.0, 620.0)]), Color(1, 1, 1, 0.07))
	var rock := Art.tex("rock")
	_rock_rect(rock, Rect2(0.0, 0.0, WALL, seabed_y + 300.0))
	_rock_rect(rock, Rect2(W - WALL, 0.0, WALL, seabed_y + 300.0))
	_rock_rect(rock, Rect2(0.0, seabed_y, W, 300.0))
	for rect in ledges:
		_rock_rect(rock, rect)


func _rock_rect(tex: Texture2D, rect: Rect2) -> void:
	if tex:
		bg.draw_texture_rect(tex, rect, true)
	else:
		bg.draw_rect(rect, Color("5c7366"))


func _make_ledges() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 7 + Progress.current_site
	var n := int(seabed_y / 170.0)
	for k in range(n):
		var y := 160.0 + k * (seabed_y - 260.0) / n
		var w := r.randf_range(70.0, 170.0)
		var x := 0.0 if r.randf() < 0.5 else W - w
		ledges.append(Rect2(x, y, w, r.randf_range(34.0, 60.0)))


func _spawn_decor() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 21 + Progress.current_site
	var spots: Array[Vector2] = []
	for rect in ledges:
		var inner_x := rect.position.x + rect.size.x - 26.0 if rect.position.x <= 0.0 else rect.position.x + 26.0
		spots.append(Vector2(inner_x, rect.position.y))
	for k in range(9):
		spots.append(Vector2(WALL + 30.0 + k * 48.0, seabed_y))
	for p in spots:
		var tex := Art.tex("seaweed" if r.randf() < 0.6 else "coral")
		if tex == null:
			continue
		var s := Sprite2D.new()
		s.texture = tex
		s.offset = Vector2(0.0, -tex.get_height() / 2.0)
		s.position = p + Vector2(0.0, 3.0)
		s.flip_h = r.randf() < 0.5
		decor_layer.add_child(s)


func _spawn_fish() -> void:
	for sp in site.species:
		var tex := Art.tex(sp.tex)
		for k in range(int(sp.count)):
			var n := Sprite2D.new()
			n.texture = tex
			if str(sp.tint) != "":
				n.modulate = Color(str(sp.tint))
			var y := rng.randf_range(float(sp.min_m) * PX, seabed_y - 60.0)
			n.position = Vector2(rng.randf_range(WALL + 30.0, W - WALL - 30.0), y)
			fish_layer.add_child(n)
			var radius := 14.0
			if tex:
				radius = maxf(tex.get_width(), tex.get_height()) * 0.4
			fish.append({
				"node": n, "sp": sp, "dir": 1.0 if rng.randf() < 0.5 else -1.0,
				"radius": radius, "phase": rng.randf() * TAU, "spooked": 0.0,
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
	lbl_bag = _hud_row(box, "ca_nho")
	lbl_value = _hud_row(box, "bolt")

	var bars := VBoxContainer.new()
	bars.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	bars.offset_left = -200.0
	bars.offset_right = -14.0
	bars.offset_top = 14.0
	layer.add_child(bars)
	bar_o2 = _bar(bars, "O2", Color("38c6f4"), 130.0)
	bar_hp = _bar(bars, "Máu", Color("e8505b"), 130.0)

	gauge = Control.new()
	gauge.position = Vector2(10.0, 0.0)
	gauge.size = Vector2(90.0, H)
	gauge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gauge.draw.connect(_draw_gauge)
	layer.add_child(gauge)

	toast = Label.new()
	toast.position = Vector2(100.0, 250.0)
	toast.size = Vector2(W - 120.0, 80.0)
	toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	toast.add_theme_font_size_override("font_size", 24)
	toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast.visible = false
	layer.add_child(toast)

	fight_box = PanelContainer.new()
	fight_box.position = Vector2(110.0, 110.0)
	fight_box.custom_minimum_size = Vector2(W - 130.0, 0.0)
	fight_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fight_box.visible = false
	layer.add_child(fight_box)
	var fcol := VBoxContainer.new()
	fight_box.add_child(fcol)
	fight_name = Label.new()
	fight_name.add_theme_font_size_override("font_size", 22)
	fight_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fcol.add_child(fight_name)
	bar_pull = _bar(fcol, "Kéo", Color("5fd07a"), 300.0)
	bar_tension = _bar(fcol, "Dây", Color("f2b632"), 300.0)
	tension_fill = bar_tension.get_theme_stylebox("fill")
	fight_hint = Label.new()
	fight_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fcol.add_child(fight_hint)

	joy = Joystick.new()
	joy.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	joy.offset_left = 10.0
	joy.offset_right = 330.0
	joy.offset_top = -340.0
	joy.offset_bottom = -10.0
	layer.add_child(joy)

	fire_btn = HoldButton.new()
	fire_btn.text = "LAO"
	fire_btn.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	fire_btn.offset_left = -170.0
	fire_btn.offset_right = -20.0
	fire_btn.offset_top = -250.0
	fire_btn.offset_bottom = -100.0
	layer.add_child(fire_btn)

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
	end_title.add_theme_font_size_override("font_size", 36)
	end_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(end_title)
	end_stats = Label.new()
	end_stats.add_theme_font_size_override("font_size", 22)
	end_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(end_stats)
	var again := Button.new()
	again.text = "Lặn lại"
	again.custom_minimum_size = Vector2(240.0, 64.0)
	again.add_theme_font_size_override("font_size", 26)
	again.pressed.connect(func() -> void: get_tree().reload_current_scene())
	col.add_child(again)
	var home := Button.new()
	home.text = "Về tàu Nautilus"
	home.custom_minimum_size = Vector2(240.0, 64.0)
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
	l.custom_minimum_size = Vector2(84.0, 0.0)
	l.add_theme_font_size_override("font_size", 22)
	row.add_child(l)
	return l


func _bar(parent: Control, text: String, color: Color, width: float) -> ProgressBar:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var l := Label.new()
	l.text = text
	l.custom_minimum_size = Vector2(44.0, 0.0)
	row.add_child(l)
	var b := ProgressBar.new()
	b.custom_minimum_size = Vector2(width, 20.0)
	b.show_percentage = false
	b.max_value = 100.0
	b.value = 100.0
	var fill := StyleBoxFlat.new()
	fill.bg_color = color
	fill.set_corner_radius_all(8)
	b.add_theme_stylebox_override("fill", fill)
	row.add_child(b)
	return b


func _gauge_y(depth_m: float) -> float:
	return GAUGE_TOP + depth_m / float(site.depth) * GAUGE_LEN


func _draw_gauge() -> void:
	var x := 36.0
	var font := ThemeDB.fallback_font
	gauge.draw_line(Vector2(x, GAUGE_TOP), Vector2(x, GAUGE_TOP + GAUGE_LEN), Color(1, 1, 1, 0.85), 3.0)
	var ship := Art.tex("nautilus")
	if ship:
		gauge.draw_texture_rect(ship, Rect2(x - 26.0, GAUGE_TOP - 40.0, 56.0, 20.0), false)
	for sp in site.species:
		var m: float = sp.min_m
		var y := _gauge_y(m)
		gauge.draw_circle(Vector2(x + 30.0, y), 20.0, Color(0.05, 0.25, 0.4, 0.8))
		var tex := Art.tex(sp.tex)
		if tex:
			var k := minf(30.0 / tex.get_width(), 22.0 / tex.get_height())
			var sz := tex.get_size() * k
			var tint := Color.WHITE if str(sp.tint) == "" else Color(str(sp.tint))
			gauge.draw_texture_rect(tex, Rect2(Vector2(x + 30.0, y) - sz / 2.0, sz), false, tint)
		gauge.draw_string(font, Vector2(x + 6.0, y + 34.0), "%dm" % int(m), HORIZONTAL_ALIGNMENT_LEFT, -1.0, 15)
	var dy := _gauge_y(sim.depth_m)
	gauge.draw_circle(Vector2(x, dy), 18.0, Color("1f9be0"))
	gauge.draw_string(font, Vector2(x - 18.0, dy + 5.0), "%d" % int(sim.depth_m), HORIZONTAL_ALIGNMENT_CENTER, 36.0, 16)


func _say(text: String, seconds: float = 2.2) -> void:
	toast.text = text
	toast.visible = true
	toast_left = seconds


# ---------- Vòng lặp ----------

func _process(dt: float) -> void:
	if over:
		return
	t += dt
	invuln = maxf(0.0, invuln - dt)
	fire_cd = maxf(0.0, fire_cd - dt)
	if toast_left > 0.0:
		toast_left -= dt
		toast.visible = toast_left > 0.0
	var holding := fire_btn.held or Input.is_key_pressed(KEY_SPACE) or Input.is_key_pressed(KEY_J)
	if csim:
		_move_diver(dt, Vector2.ZERO)
		_update_fight(dt, holding)
	else:
		_move_diver(dt, _input_dir())
		if holding and not was_holding:
			_fire()
	was_holding = holding
	_update_fish(dt)
	_update_bolt(dt)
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


func _move_diver(dt: float, dir: Vector2) -> void:
	vel = vel.move_toward(dir * SWIM_SPEED * Progress.swim_mult(), 900.0 * dt)
	var p := diver.position + vel * dt
	p.x = clampf(p.x, WALL + 18.0, W - WALL - 18.0)
	p.y = clampf(p.y, 4.0, seabed_y - 30.0)
	diver.position = p
	if vel.x < -10.0:
		facing = -1.0
	elif vel.x > 10.0:
		facing = 1.0
	diver.scale.x = facing
	diver.modulate.a = 0.5 if invuln > 0.0 and int(t * 12.0) % 2 == 0 else 1.0


func _update_fish(dt: float) -> void:
	for f in fish:
		var n: Sprite2D = f.node
		var sp: Dictionary = f.sp
		var to_diver := diver.position - n.position
		if f == hooked:
			# Bị lao trúng: bị kéo dần về phía thợ lặn, giật mạnh khi vùng vẫy.
			var away := -to_diver.normalized()
			if away == Vector2.ZERO:
				away = Vector2(facing, 0.0)
			var want := diver.position + away * (50.0 + (1.0 - csim.progress) * 170.0)
			if csim.thrash:
				want += Vector2(sin(t * 38.0), cos(t * 31.0)) * 10.0
			n.position = n.position.lerp(want, minf(1.0, 6.0 * dt))
			n.scale.x = signf(away.x) if absf(away.x) > 0.05 else n.scale.x
			continue
		f.spooked = maxf(0.0, f.spooked - dt)
		var speed: float = float(sp.speed) * (2.5 if f.spooked > 0.0 else 1.0)
		if sp.chase and f.spooked <= 0.0 and to_diver.length() < 420.0:
			var step := to_diver.normalized() * speed * dt
			n.position += step
			if absf(step.x) > 0.01:
				n.scale.x = signf(step.x)
		else:
			n.position.x += f.dir * speed * dt
			n.position.y += sin(t * 2.0 + f.phase) * 10.0 * dt
			if n.position.x < WALL + 24.0:
				f.dir = 1.0
			elif n.position.x > W - WALL - 24.0:
				f.dir = -1.0
			n.scale.x = f.dir
		var dmg: float = sp.dmg
		if dmg > 0.0 and invuln <= 0.0 and to_diver.length() < f.radius + 20.0:
			sim.hit(dmg)
			invuln = 1.0
			vel = -to_diver.normalized() * 320.0


# ---------- Bắn lao và giằng co ----------

func _fire() -> void:
	if fire_cd > 0.0 or not bolt.is_empty():
		return
	if sim.bag_full():
		_say("Túi đầy rồi! Về tàu thôi.")
		return
	var dir := Vector2(facing, 0.0)
	var best_d := FIRE_RANGE
	for f in fish:
		var d: float = f.node.position.distance_to(diver.position)
		if d < best_d:
			best_d = d
			dir = (f.node.position - diver.position).normalized()
	fire_cd = FIRE_COOLDOWN
	var n := Sprite2D.new()
	n.texture = Art.tex("harpoon")
	n.position = diver.position
	n.rotation = dir.angle()
	add_child(n)
	bolt = {"node": n, "dir": dir, "life": 0.5}


func _update_bolt(dt: float) -> void:
	if bolt.is_empty():
		return
	var n: Sprite2D = bolt.node
	n.position += bolt.dir * BOLT_SPEED * dt
	bolt.life -= dt
	line.points = PackedVector2Array([diver.position, n.position])
	var hit: Dictionary = {}
	for f in fish:
		if f.node.position.distance_to(n.position) < f.radius + 8.0:
			hit = f
			break
	if hit.is_empty() and bolt.life > 0.0:
		return
	n.queue_free()
	bolt = {}
	if hit.is_empty():
		line.clear_points()
	else:
		hooked = hit
		csim = CatchSim.new(float(hit.sp.power), Progress.level("line"))
		fight_name.text = str(hit.sp.label)
		fight_box.visible = true


func _update_fight(dt: float, holding: bool) -> void:
	csim.update(dt, holding)
	line.points = PackedVector2Array([diver.position, hooked.node.position])
	bar_pull.value = csim.progress * 100.0
	bar_tension.value = csim.tension * 100.0
	tension_fill.bg_color = Color("e8505b") if csim.thrash or csim.tension > 0.75 else Color("f2b632")
	fight_hint.text = "Nó đang vùng vẫy! THẢ RA" if csim.thrash else "GIỮ nút LAO để kéo về"
	if csim.result == CatchSim.Result.ONGOING:
		return
	if csim.result == CatchSim.Result.CAUGHT:
		var c := sim.add_catch(hooked.sp, rng.randf())
		_say("%s %.1f kg, %d sao\n+%d vàng" % [c.label, c.kg, c.stars, c.value])
		hooked.node.queue_free()
		fish.erase(hooked)
	else:
		_say("Đứt dây!" if csim.result == CatchSim.Result.SNAPPED else "Sổng mất rồi!")
		hooked.spooked = 3.0
		hooked.dir = signf(hooked.node.position.x - diver.position.x)
		if hooked.dir == 0.0:
			hooked.dir = 1.0
	csim = null
	hooked = {}
	line.clear_points()
	fight_box.visible = false
	fire_cd = 0.5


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


func _refresh_hud() -> void:
	lbl_bag.text = "%d/%d" % [sim.bag.size(), sim.bag_cap]
	lbl_value.text = str(sim.bag_value())
	bar_o2.max_value = sim.o2_max
	bar_o2.value = sim.o2
	bar_hp.value = sim.hp
	gauge.queue_redraw()


func _end_run() -> void:
	over = true
	fight_box.visible = false
	toast.visible = false
	line.clear_points()
	var res := Progress.bank(sim)
	if sim.state == DiveSim.State.SURFACED:
		end_title.text = "Về tàu an toàn!"
	else:
		end_title.text = "Kiệt sức!\nMất nửa túi"
	var text := "%s, sâu nhất %d m\nMang về: %d con\nBán được: %d vàng" % [site.name, int(sim.max_depth_m), res.count, res.coins]
	for r in res.records:
		text += "\nKỷ lục mới: " + r
	end_stats.text = text
	end_box.visible = true
