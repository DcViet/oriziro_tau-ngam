extends Node2D
## Biển mở nhìn từ trên xuống. Lái tàu Nautilus bằng cần ảo, tìm bóng sinh vật dưới nước, dừng tàu rồi
## thả thợ lặn (đánh dấu bằng phao) vào vòng tròn quanh tàu. Canh phao: nhấp nháy thì chờ, chìm hẳn thì
## bấm LAO. Con thường bắt ngay; con hiếm phải giằng co. Chở về cảng để bán.
## Hình lấy qua Art.tex(); hiện đều là hình tạm trong res://art/tam/.

enum Mode { SAIL, AIM, WAIT, BITE, FIGHT, PANEL }

const WORLD := Regions.WORLD
const SUB_SPEED := 210.0
const CAST_R := 230.0
const ATTRACT_R := 150.0
const TOO_CLOSE := 42.0
const NEAR := 120.0
const SHADOWS_PER_ZONE := 5
const CRATES := 6

var region: Dictionary
var mode: Mode = Mode.SAIL
var rng := RandomNumberGenerator.new()
var t := 0.0

var bg: Node2D
var fx: Node2D
var shadow_layer: Node2D
var sub: Sprite2D
var buoy: Sprite2D
var diver: Sprite2D
var cam: Camera2D

var vel := Vector2.ZERO
var shadows: Array[Dictionary] = []  # {node, id, zone, dir, turn, flee}
var respawns: Array[Dictionary] = []  # {zone, left}
var crates: Array[Dictionary] = []  # {node, left}
var target: Dictionary = {}  # bóng đang bơi tới phao
var wait_left := 0.0
var bite: BiteSim
var fight: FightSim
var hooked_id := ""
var was_held := false
var toast_left := 0.0

var joy: Joystick
var btn: HoldButton
var lbl_gold: Label
var lbl_hold: Label
var lbl_zone: Label
var toast: Label
var hint: Label
var fight_ui: Control
var overlay: Control
var panel_title: Label
var panel_body: VBoxContainer


func _ready() -> void:
	Progress.ensure_loaded()
	region = Regions.LIST[Progress.region]
	rng.randomize()
	_build_world()
	_build_hud()
	for z in range(region.zones.size()):
		for k in range(SHADOWS_PER_ZONE):
			_spawn_shadow(z)
	for k in range(CRATES):
		_spawn_crate()
	_say("Vùng biển %s" % region.name)


# ---------- Thế giới ----------

func _build_world() -> void:
	bg = Node2D.new()
	bg.draw.connect(_draw_world)
	add_child(bg)
	shadow_layer = Node2D.new()
	add_child(shadow_layer)

	_prop("port", Regions.PORT)
	_prop("boat", Regions.NPC)

	fx = Node2D.new()
	fx.draw.connect(_draw_fx)
	add_child(fx)

	diver = Sprite2D.new()
	diver.texture = Art.tex("diver")
	diver.modulate = Color(0.0, 0.08, 0.15, 0.4)
	diver.scale = Vector2(0.7, 0.7)
	diver.visible = false
	add_child(diver)
	buoy = Sprite2D.new()
	buoy.texture = Art.tex("buoy")
	buoy.visible = false
	add_child(buoy)

	sub = Sprite2D.new()
	sub.texture = Art.tex("sub_top")
	sub.position = Regions.PORT + Vector2(0.0, -170.0)
	sub.rotation = -PI / 2.0
	add_child(sub)

	cam = Camera2D.new()
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_right = int(WORLD.x)
	cam.limit_bottom = int(WORLD.y)
	cam.position = sub.position
	add_child(cam)
	cam.make_current()


func _prop(tex_name: String, pos: Vector2) -> void:
	var s := Sprite2D.new()
	s.texture = Art.tex(tex_name)
	s.position = pos
	add_child(s)


func _draw_world() -> void:
	bg.draw_rect(Rect2(-600.0, -600.0, WORLD.x + 1200.0, WORLD.y + 1200.0), Color("0b2230"))
	var font := ThemeDB.fallback_font
	for i in range(region.zones.size()):
		var rect := Regions.zone_rect(i)
		var col := Color(str(region.zones[i].color))
		bg.draw_rect(rect, col)
		bg.draw_string(font, rect.position + Vector2(0.0, rect.size.y / 2.0), str(region.zones[i].name), HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 64, Color(1, 1, 1, 0.10))
	var r := RandomNumberGenerator.new()
	r.seed = 3 + Progress.region
	for k in range(140):
		var p := Vector2(r.randf_range(80.0, WORLD.x - 80.0), r.randf_range(80.0, WORLD.y - 80.0))
		var w := r.randf_range(18.0, 46.0)
		bg.draw_line(p, p + Vector2(w, 0.0), Color(1, 1, 1, 0.13), 2.0)
	var rock := Art.tex("rock")
	for rect in [Rect2(0, 0, WORLD.x, 60), Rect2(0, WORLD.y - 60, WORLD.x, 60), Rect2(0, 0, 60, WORLD.y), Rect2(WORLD.x - 60, 0, 60, WORLD.y)]:
		if rock:
			bg.draw_texture_rect(rock, rect, true)
		else:
			bg.draw_rect(rect, Color("5c7366"))
	for isl in region.islands:
		var c := Vector2(isl[0], isl[1])
		bg.draw_circle(c, isl[2] + 14.0, Color(1, 1, 1, 0.18))
		bg.draw_circle(c, isl[2], Color("e8d7a0"))
		bg.draw_circle(c + Vector2(-6.0, -4.0), isl[2] * 0.62, Color("4f9a5a"))
		bg.draw_circle(c + Vector2(10.0, 8.0), isl[2] * 0.36, Color("3d8049"))


func _draw_fx() -> void:
	if mode == Mode.AIM:
		fx.draw_circle(sub.position, CAST_R, Color(1, 1, 1, 0.10))
		fx.draw_arc(sub.position, CAST_R, 0.0, TAU, 64, Color(1, 1, 1, 0.7), 3.0)
	if buoy.visible:
		fx.draw_line(sub.position, buoy.position, Color(1, 1, 1, 0.5), 1.5)
		if bite and bite.phase == BiteSim.Phase.STRIKE:
			var k := fmod(t * 2.2, 1.0)
			fx.draw_arc(buoy.position, 14.0 + k * 40.0, 0.0, TAU, 40, Color(1, 1, 1, 1.0 - k), 3.0)
			fx.draw_arc(buoy.position, 6.0 + k * 22.0, 0.0, TAU, 32, Color(1, 1, 1, 1.0 - k), 2.0)


func _in_island(p: Vector2, margin: float) -> bool:
	for isl in region.islands:
		if p.distance_to(Vector2(isl[0], isl[1])) < isl[2] + margin:
			return true
	return false


func _free_point(rect: Rect2, margin: float) -> Vector2:
	var p := rect.get_center()
	for k in range(30):
		p = Vector2(rng.randf_range(rect.position.x + 50.0, rect.end.x - 50.0), rng.randf_range(rect.position.y + 50.0, rect.end.y - 50.0))
		if not _in_island(p, margin) and p.distance_to(Regions.PORT) > 220.0:
			break
	return p


# ---------- Bóng sinh vật ----------

func _spawn_shadow(zone: int) -> void:
	var id := ""
	for k in range(12):
		id = Regions.roll_species(region, zone, rng.randf())
		if region.species[id].kind != "rac":
			break
	var sp: Dictionary = region.species[id]
	if sp.kind == "rac":
		return
	var n := Sprite2D.new()
	n.texture = Art.tex(sp.tex)
	n.modulate = Color(0.0, 0.07, 0.14, 0.42)
	n.scale = Vector2.ONE * float([0.9, 1.4, 1.5][int(sp.rarity)])
	n.position = _free_point(Regions.zone_rect(zone), 40.0)
	shadow_layer.add_child(n)
	shadows.append({"node": n, "id": id, "zone": zone, "dir": Vector2.RIGHT.rotated(rng.randf() * TAU), "turn": rng.randf_range(2.0, 6.0), "flee": 0.0})


func _update_shadows(dt: float) -> void:
	for r in respawns.duplicate():
		r.left -= dt
		if r.left <= 0.0:
			_spawn_shadow(r.zone)
			respawns.erase(r)
	for s in shadows:
		var n: Sprite2D = s.node
		if s == target:
			var to := buoy.position - n.position
			s.dir = to.normalized()
			n.position += s.dir * 80.0 * dt
		else:
			s.flee = maxf(0.0, s.flee - dt)
			s.turn -= dt
			if s.turn <= 0.0:
				s.turn = rng.randf_range(2.0, 6.0)
				s.dir = s.dir.rotated(rng.randf_range(-1.2, 1.2))
			var rect := Regions.zone_rect(s.zone).grow(-40.0)
			if n.position.x < rect.position.x:
				s.dir.x = absf(s.dir.x)
			elif n.position.x > rect.end.x:
				s.dir.x = -absf(s.dir.x)
			if n.position.y < rect.position.y:
				s.dir.y = absf(s.dir.y)
			elif n.position.y > rect.end.y:
				s.dir.y = -absf(s.dir.y)
			for isl in region.islands:
				var c := Vector2(isl[0], isl[1])
				if n.position.distance_to(c) < isl[2] + 40.0:
					s.dir = (n.position - c).normalized()
			n.position += s.dir * (150.0 if s.flee > 0.0 else 28.0) * dt
		n.rotation = s.dir.angle()
		n.flip_v = absf(n.rotation) > PI / 2.0


func _remove_shadow(s: Dictionary) -> void:
	if s.is_empty():
		return
	respawns.append({"zone": s.zone, "left": 18.0})
	s.node.queue_free()
	shadows.erase(s)


# ---------- Thùng trôi ----------

func _spawn_crate() -> void:
	var n := Sprite2D.new()
	n.texture = Art.tex("crate")
	n.position = _free_point(Rect2(60.0, 60.0, WORLD.x - 120.0, WORLD.y - 120.0), 30.0)
	add_child(n)
	move_child(n, fx.get_index())
	crates.append({"node": n, "left": 0.0})


func _update_crates(dt: float) -> void:
	for c in crates:
		var n: Sprite2D = c.node
		if not n.visible:
			c.left -= dt
			if c.left <= 0.0:
				n.position = _free_point(Rect2(60.0, 60.0, WORLD.x - 120.0, WORLD.y - 120.0), 30.0)
				n.visible = true
			continue
		n.rotation = sin(t * 1.3 + n.position.x) * 0.15
		if n.position.distance_to(sub.position) < 44.0:
			var g := rng.randi_range(20, 60)
			Progress.gold += g
			Progress.save_game()
			_say("Vớt được thùng trôi: +%d vàng" % g)
			n.visible = false
			c.left = 40.0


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
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(top)
	var box := VBoxContainer.new()
	top.add_child(box)
	lbl_gold = _hud_row(box, "bolt")
	lbl_hold = _hud_row(box, "ca_nho")

	lbl_zone = _label(layer, Rect2(170.0, 18.0, 356.0, 40.0), 24)
	lbl_zone.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	toast = _label(layer, Rect2(40.0, 150.0, 460.0, 90.0), 24)
	toast.visible = false
	hint = _label(layer, Rect2(40.0, 560.0, 460.0, 70.0), 22)

	fight_ui = Control.new()
	fight_ui.position = Vector2(50.0, 250.0)
	fight_ui.size = Vector2(440.0, 130.0)
	fight_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fight_ui.visible = false
	fight_ui.draw.connect(_draw_fight)
	layer.add_child(fight_ui)

	joy = Joystick.new()
	joy.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	joy.offset_left = 10.0
	joy.offset_right = 330.0
	joy.offset_top = -340.0
	joy.offset_bottom = -10.0
	layer.add_child(joy)

	btn = HoldButton.new()
	btn.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	btn.offset_left = -180.0
	btn.offset_right = -20.0
	btn.offset_top = -260.0
	btn.offset_bottom = -100.0
	layer.add_child(btn)

	overlay = Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.visible = false
	layer.add_child(overlay)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(dim)
	var panel := PanelContainer.new()
	panel.position = Vector2(30.0, 70.0)
	panel.size = Vector2(480.0, 820.0)
	overlay.add_child(panel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	panel.add_child(col)
	panel_title = Label.new()
	panel_title.add_theme_font_size_override("font_size", 32)
	panel_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(panel_title)
	panel_body = VBoxContainer.new()
	panel_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel_body.add_theme_constant_override("separation", 8)
	col.add_child(panel_body)


func _label(parent: Control, rect: Rect2, size: int) -> Label:
	var l := Label.new()
	l.position = rect.position
	l.size = rect.size
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", size)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


func _hud_row(parent: Control, icon: String) -> Label:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var tr := TextureRect.new()
	tr.texture = Art.tex(icon)
	tr.custom_minimum_size = Vector2(34.0, 26.0)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	row.add_child(tr)
	var l := Label.new()
	l.custom_minimum_size = Vector2(84.0, 0.0)
	l.add_theme_font_size_override("font_size", 22)
	row.add_child(l)
	return l


func _draw_fight() -> void:
	if fight == null:
		return
	var font := ThemeDB.fallback_font
	var w := fight_ui.size.x
	var sp: Dictionary = region.species[hooked_id]
	fight_ui.draw_style_box(UiTheme.box(Color(UiTheme.IRON, 0.93), UiTheme.BRASS, 16, 3, 0), Rect2(-12.0, -40.0, w + 24.0, 176.0))
	fight_ui.draw_string(font, Vector2(0.0, -10.0), str(sp.label), HORIZONTAL_ALIGNMENT_CENTER, w, 24, UiTheme.PAPER)
	# Thanh giằng co: ô đích và thanh của người chơi.
	fight_ui.draw_rect(Rect2(0.0, 10.0, w, 40.0), Color("0b141d"))
	var box_col := Color("5fd07a") if fight.in_box() else Color("5a6a78")
	fight_ui.draw_rect(Rect2((fight.target - fight.width / 2.0) * w, 10.0, fight.width * w, 40.0), box_col)
	fight_ui.draw_rect(Rect2(0.0, 22.0, fight.bar * w, 16.0), UiTheme.BRASS)
	fight_ui.draw_rect(Rect2(fight.bar * w - 4.0, 6.0, 8.0, 48.0), UiTheme.PAPER)
	# Tiến độ kéo về và độ căng dây.
	fight_ui.draw_string(font, Vector2(0.0, 80.0), "Kéo về", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 16, UiTheme.PAPER)
	fight_ui.draw_rect(Rect2(70.0, 66.0, w - 70.0, 16.0), Color("0b141d"))
	fight_ui.draw_rect(Rect2(70.0, 66.0, (w - 70.0) * fight.progress, 16.0), Color("5fd07a"))
	fight_ui.draw_string(font, Vector2(0.0, 108.0), "Dây", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 16, UiTheme.PAPER)
	fight_ui.draw_rect(Rect2(70.0, 94.0, w - 70.0, 16.0), Color("0b141d"))
	fight_ui.draw_rect(Rect2(70.0, 94.0, (w - 70.0) * fight.strain, 16.0), Color("e8505b"))


func _say(text: String, seconds: float = 2.4) -> void:
	toast.text = text
	toast.visible = true
	toast_left = seconds


# ---------- Vòng lặp ----------

func _process(dt: float) -> void:
	t += dt
	if toast_left > 0.0:
		toast_left -= dt
		toast.visible = toast_left > 0.0
	var held := btn.held or Input.is_key_pressed(KEY_SPACE) or Input.is_key_pressed(KEY_J)
	var pressed := held and not was_held
	was_held = held

	if mode != Mode.PANEL:
		_update_shadows(dt)
		_update_crates(dt)
	match mode:
		Mode.SAIL:
			_sail(dt)
			if pressed:
				_sail_action()
		Mode.AIM:
			if pressed or _input_dir() != Vector2.ZERO:
				mode = Mode.SAIL
		Mode.WAIT:
			_wait(dt)
			if pressed:
				_reel_in("")
		Mode.BITE:
			_bite(dt, pressed)
		Mode.FIGHT:
			_fight(dt, held)

	var focus := sub.position
	var zoom := 1.0
	if mode == Mode.BITE or mode == Mode.FIGHT:
		focus = buoy.position
		zoom = 1.35
	cam.position = cam.position.lerp(focus, minf(1.0, 5.0 * dt))
	cam.zoom = cam.zoom.lerp(Vector2(zoom, zoom), minf(1.0, 4.0 * dt))
	_refresh_hud()
	fx.queue_redraw()
	fight_ui.queue_redraw()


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


func _sail(dt: float) -> void:
	var speed := SUB_SPEED * (1.0 + 0.12 * Progress.level("engine"))
	vel = vel.move_toward(_input_dir() * speed, 520.0 * dt)
	var p := sub.position + vel * dt
	p.x = clampf(p.x, 96.0, WORLD.x - 96.0)
	p.y = clampf(p.y, 96.0, WORLD.y - 96.0)
	for isl in region.islands:
		var c := Vector2(isl[0], isl[1])
		var d := p.distance_to(c)
		if d < isl[2] + 34.0:
			p = c + (p - c).normalized() * (isl[2] + 34.0)
	sub.position = p
	if vel.length() > 12.0:
		sub.rotation = lerp_angle(sub.rotation, vel.angle(), minf(1.0, 6.0 * dt))


func _near(p: Vector2) -> bool:
	return sub.position.distance_to(p) < NEAR


func _sail_action() -> void:
	if _near(Regions.PORT):
		_open_port()
	elif _near(Regions.NPC):
		_open_npc()
	elif vel.length() > 25.0:
		_say("Dừng tàu hẳn rồi mới thả lặn.")
	elif Progress.hold_full():
		_say("Khoang đầy rồi! Về cảng bán thôi.")
	else:
		mode = Mode.AIM
		vel = Vector2.ZERO


func _unhandled_input(e: InputEvent) -> void:
	if mode != Mode.AIM:
		return
	var screen_pos := Vector2.ZERO
	if e is InputEventScreenTouch and e.pressed:
		screen_pos = e.position
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and e.device != InputEvent.DEVICE_ID_EMULATION:
		screen_pos = e.position
	else:
		return
	cast_at(get_canvas_transform().affine_inverse() * screen_pos)


## Thả thợ lặn tại điểm p của thế giới (phải nằm trong vòng tròn quanh tàu).
func cast_at(p: Vector2) -> void:
	if mode != Mode.AIM:
		return
	if p.distance_to(sub.position) > CAST_R:
		_say("Chạm vào trong vòng tròn.")
		return
	if _in_island(p, 6.0) or not Rect2(60.0, 60.0, WORLD.x - 120.0, WORLD.y - 120.0).has_point(p):
		_say("Chỗ đó không có nước.")
		return
	buoy.position = p
	buoy.visible = true
	buoy.scale = Vector2.ONE
	buoy.modulate = Color.WHITE
	diver.position = p + Vector2(0.0, 18.0)
	diver.visible = true
	target = {}
	var scared := false
	for s in shadows:
		if s.node.position.distance_to(p) < TOO_CLOSE:
			s.flee = 3.0
			s.dir = (s.node.position - p).normalized()
			scared = true
	if scared:
		_say("Thả gần quá, nó bơi mất rồi!")
	wait_left = rng.randf_range(3.0, 7.0) / (1.0 + 0.15 * Progress.level("sonar"))
	mode = Mode.WAIT


func _wait(dt: float) -> void:
	buoy.position.y += sin(t * 3.0) * 4.0 * dt
	if target.is_empty():
		var reach := ATTRACT_R * (1.0 + 0.2 * Progress.level("sonar"))
		var best := reach
		for s in shadows:
			var d: float = s.node.position.distance_to(buoy.position)
			if s.flee <= 0.0 and d < best:
				best = d
				target = s
	if not target.is_empty():
		if target.node.position.distance_to(buoy.position) < 16.0:
			_start_bite(target.id)
		return
	wait_left -= dt
	if wait_left <= 0.0:
		_start_bite(Regions.roll_species(region, Regions.zone_at(buoy.position), rng.randf()))


func _start_bite(id: String) -> void:
	hooked_id = id
	var sp: Dictionary = region.species[id]
	bite = BiteSim.new(int(sp.bobs), int(sp.rarity))
	mode = Mode.BITE


func _bite(dt: float, pressed: bool) -> void:
	if pressed:
		bite.tap()
	else:
		bite.update(dt)
	var sunk := bite.phase == BiteSim.Phase.STRIKE
	buoy.scale = Vector2.ONE * (0.6 if sunk else 1.0 + 0.35 * bite.bob_amount())
	buoy.modulate = Color(1, 1, 1, 0.55) if sunk else Color.WHITE
	if bite.phase != BiteSim.Phase.DONE:
		return
	var res := bite.result
	bite = null
	var sp: Dictionary = region.species[hooked_id]
	if res == BiteSim.Result.HOOKED:
		if int(sp.rarity) == 0:
			_land()
		else:
			fight = FightSim.new(int(sp.rarity), Progress.level("gun"))
			fight_ui.visible = true
			mode = Mode.FIGHT
	else:
		_reel_in("Giật sớm quá, nó sợ bỏ đi!" if res == BiteSim.Result.SCARED else "Chậm mất rồi, nó nhả ra!")


func _fight(dt: float, held: bool) -> void:
	fight.update(dt, held)
	if not target.is_empty():
		target.node.position = buoy.position + Vector2(sin(t * 9.0), cos(t * 7.0)) * 22.0 * (1.0 - fight.progress)
	if fight.result == FightSim.Result.ONGOING:
		return
	var won := fight.result == FightSim.Result.CAUGHT
	fight = null
	fight_ui.visible = false
	if won:
		_land()
	else:
		_reel_in("Đứt dây! Nó thoát rồi.")


func _land() -> void:
	var sp: Dictionary = region.species[hooked_id]
	var c := Regions.make_catch(hooked_id, sp, rng.randf())
	var record := Progress.add_catch(c)
	_remove_shadow(target)
	target = {}
	if sp.kind == "rac":
		_reel_in("Vớt được %s (bán %d vàng)" % [c.label, c.value])
	else:
		_reel_in("%s %.1f kg, %d sao%s\nTrị giá %d vàng" % [c.label, c.kg, c.stars, ", kỷ lục mới!" if record else "", c.value], 3.0)


## Thu phao về, tùy chọn kèm thông báo. Con đang bơi tới (nếu có) bỏ chạy.
func _reel_in(text: String, seconds: float = 2.4) -> void:
	if not target.is_empty():
		target.flee = 3.0
		target.dir = (target.node.position - buoy.position).normalized()
		if target.dir == Vector2.ZERO:
			target.dir = Vector2.RIGHT
		target = {}
	bite = null
	fight = null
	fight_ui.visible = false
	buoy.visible = false
	diver.visible = false
	mode = Mode.SAIL
	if text != "":
		_say(text, seconds)


func _refresh_hud() -> void:
	lbl_gold.text = str(Progress.gold)
	lbl_hold.text = "%d/%d" % [Progress.hold.size(), Progress.hold_cap()]
	lbl_zone.text = str(region.zones[Regions.zone_at(sub.position)].name)
	var label := "THẢ LẶN"
	var tip := ""
	match mode:
		Mode.SAIL:
			if _near(Regions.PORT):
				label = "VÀO CẢNG"
			elif _near(Regions.NPC):
				label = "NÓI CHUYỆN"
		Mode.AIM:
			label = "HỦY"
			tip = "Chạm vào trong vòng tròn để thả thợ lặn. Thả gần bóng sinh vật, đừng thả trúng nó."
		Mode.WAIT:
			label = "THU VỀ"
			tip = "Chờ sinh vật tới..."
		Mode.BITE:
			label = "LAO!"
			tip = "PHAO CHÌM, BẤM LAO NGAY!" if bite and bite.phase == BiteSim.Phase.STRIKE else "Phao đang nhấp nháy, khoan đã..."
		Mode.FIGHT:
			label = "KÉO"
			tip = "Giữ để thanh dài ra, thả để ngắn lại. Giữ đầu thanh trong ô."
	if btn.text != label:
		btn.text = label
		btn.queue_redraw()
	hint.text = tip
	btn.visible = mode != Mode.PANEL
	joy.visible = mode != Mode.PANEL


# ---------- Cảng và người nhờ việc ----------

func _clear_panel(title: String) -> void:
	mode = Mode.PANEL
	vel = Vector2.ZERO
	overlay.visible = true
	panel_title.text = title
	for ch in panel_body.get_children():
		ch.queue_free()


func _close_panel() -> void:
	overlay.visible = false
	mode = Mode.SAIL


func _text(s: String, size: int) -> void:
	var l := Label.new()
	l.text = s
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", size)
	panel_body.add_child(l)


func _row(text: String, enabled: bool, on_press: Callable) -> void:
	var b := Button.new()
	b.text = text
	b.disabled = not enabled
	b.custom_minimum_size = Vector2(0.0, 54.0)
	b.add_theme_font_size_override("font_size", 21)
	if enabled:
		b.pressed.connect(on_press)
	panel_body.add_child(b)


func _open_port() -> void:
	_clear_panel("Cảng " + str(region.name))
	_text("Vàng: %d      Khoang: %d/%d" % [Progress.gold, Progress.hold.size(), Progress.hold_cap()], 22)
	_row("Bán hết khoang (+%d vàng)" % Progress.hold_value(), not Progress.hold.is_empty(), func() -> void:
		var v := Progress.sell_all()
		_open_port()
		_say("Bán được %d vàng" % v))
	_row("Xưởng máy", true, _open_shop)
	_row("Hải trình", true, _open_map)
	_row("Thư viện của Conseil", true, _open_book)
	_row("Rời cảng", true, _close_panel)


func _open_shop() -> void:
	_clear_panel("Xưởng máy")
	_text("Vàng: %d" % Progress.gold, 22)
	for key in Progress.UPGRADES:
		var u: Dictionary = Progress.UPGRADES[key]
		_text("%s (cấp %d/%d): %s" % [u.name, Progress.level(key), Progress.MAX_LEVEL, u.desc], 18)
		var cost := Progress.cost(key)
		if cost < 0:
			_row("Tối đa", false, Callable())
		else:
			_row("Nâng cấp: %d vàng" % cost, Progress.gold >= cost, func() -> void:
				Progress.buy(key)
				_open_shop())
	_row("Quay lại", true, _open_port)


func _open_map() -> void:
	_clear_panel("Hải trình")
	_text("Vàng: %d" % Progress.gold, 22)
	for i in range(Regions.LIST.size()):
		var r: Dictionary = Regions.LIST[i]
		if i == Progress.region:
			_row("▶ %s (đang ở đây)" % r.name, false, Callable())
		elif Progress.region_open(i):
			_row("Đi tới %s" % r.name, true, func() -> void:
				Progress.region = i
				Progress.save_game()
				get_tree().reload_current_scene())
		else:
			_row("Mở %s: %d vàng" % [r.name, int(r.cost)], Progress.gold >= int(r.cost), func() -> void:
				Progress.buy_region(i)
				_open_map())
	_row("Quay lại", true, _open_port)


func _open_book() -> void:
	_clear_panel("Thư viện của Conseil")
	var found := 0
	for id in region.species:
		if Progress.book.has(id):
			found += 1
	_text("%s: đã bắt %d/%d loại" % [region.name, found, region.species.size()], 20)
	var names := ["thường", "hiếm", "cực hiếm"]
	for id in region.species:
		var sp: Dictionary = region.species[id]
		var e: Dictionary = Progress.book.get(id, {})
		if e.is_empty():
			_text("???  (%s)" % ("đồ vớt" if sp.kind == "rac" else names[int(sp.rarity)]), 19)
		elif sp.kind == "rac":
			_text("%s: vớt %d cái" % [sp.label, int(e.n)], 19)
		else:
			_text("%s (%s): %d con, kỷ lục %.1f kg" % [sp.label, names[int(sp.rarity)], int(e.n), float(e.best)], 19)
	_row("Quay lại", true, _open_port)


func _open_npc() -> void:
	_clear_panel(str(region.npc))
	var q := Progress.current_quest()
	if q.is_empty():
		_text("Giáo sư đã giúp hết việc ở vùng này rồi. Hẹn gặp ở vùng biển khác!", 22)
	else:
		var have := Progress.count_in_hold(q.id)
		_text(str(q.text), 22)
		_text("Cần: %d %s (trong khoang đang có %d)\nThưởng: %d vàng" % [int(q.n), region.species[q.id].label, have, int(q.reward)], 20)
		_row("Giao hàng", have >= int(q.n), func() -> void:
			var reward := int(q.reward)
			Progress.turn_in_quest()
			_open_npc()
			_say("Xong việc: +%d vàng" % reward))
	_row("Tạm biệt", true, _close_panel)
