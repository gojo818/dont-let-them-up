extends "res://tools/ad.gd"
## Kısa dikey Reels'ler (Türkçe): 4 asansör pilotu, 5 görev seçimi, 6 kameralar. Çekim: ROLE="reel --n=4" tools/make_ad.sh tr dikey çıktı.mp4
var h: Hotel

func _run() -> void:
	h = g.hotel
	mark("bas")
	g.opr = [3, 0.0]
	black.modulate.a = 0
	cap.position.y = ui.size.y * 0.2 - 150
	Sfx.track("ambience", 0.7)
	for a in OS.get_cmdline_user_args():
		match a:
			"--n=4": await _pilot()
			"--n=5": await _duties()
			"--n=6": await _cams()
	get_tree().quit()

func _steps(n: int, gap: float) -> void:
	for i in n: get_tree().create_timer(0.1 + i * gap).timeout.connect(Sfx.play.bind("step%d" % (1 + i % 4), 0.7))

## Korkutma ve başlık
func _end(scare := true) -> void:
	ticks.clear()
	_dark(1)
	cap.text = ""
	sub.text = ""
	Sfx.stop_tracks()
	g.kam.visible = false
	if scare:
		for i in 2:
			Sfx.play("heart", 1)
			await nap(0.45)
		var rp := h.room_pos(g.my_room)
		var f := actor("face", 0, rp + Vector3(0, 1.5, 0))
		shot(rp + Vector3(0, 1.5, 1.5), rp + Vector3(0, 1.5, 0), rp + Vector3(0, 1.5, 0.9), rp + Vector3(0, 1.5, 0), 0.25, 60)
		_dark(0)
		shake = 2.5
		Sfx.play("jumpscare", 1)
		await nap(0.9)
		f.queue_free()
		_dark(1)
	await nap(0.35)
	Sfx.play("bang", 0.8)
	big.modulate = Color("ff4a34")
	big.text = "DON'T\nLET THEM\nUP"
	Sfx.track("menu", 0.7)
	await nap(0.6)
	cap.position.y = ui.size.y * 0.66 - 150
	cap.add_theme_font_size_override("font_size", 84)
	caption("5 GECE  -  1-6 OYUNCU\nPC  +  MOBİL  +  QUEST 3")
	await nap(0.5)
	sub.text = "itch.io'da ücretsiz"
	await nap(2.4)

var ek := 1.0
func _pilot() -> void:
	ticks.append(func(_d: float) -> void: h.open_elevator(ek))
	var eye := Vector3(6.35, 1.6, 0.75)
	g.kam.visible = true
	g.kam.position = Vector3(0.09, -0.2, -0.42)
	shot(eye, Vector3(3.0, 1.45, 0.35), eye, Vector3(3.0, 1.42, 0.3), 4, 58)
	var m := actor("guest", 4, Vector3(-1.6, 0, 0.35))
	m.moving = true
	Sfx.play("ding", 0.8)
	caption("ASANSÖRDE\nTEK BAŞINASIN.")
	create_tween().tween_property(m, "position", Vector3(3.4, 0, 0.3), 2.6)
	_steps(8, 0.36)
	await nap(2.6)
	say("c4_hi")
	create_tween().tween_property(m, "position", Vector3(4.95, 0, 0.2), 0.9)
	shot(eye, Vector3(3.0, 1.42, 0.3), eye, Vector3(4.95, 1.42, 0.2), 1.0, 58)
	await nap(0.9)
	m.moving = false
	caption("ARTIK DEĞİLSİN.")
	create_tween().tween_property(self, "ek", 0.0, 0.8)
	Sfx.play("creak", 0.8)
	await nap(1.9)
	cap.text = ""
	sub.text = ""
	Sfx.play("buzz", 0.5)
	for k in [1, 0, 1, 0]:
		_dark(k * 0.8)
		await nap(0.13)
	m.mut = 1
	Sfx.play("creak", 1, 0.7)
	shot(eye, Vector3(4.95, 1.42, 0.2), eye + Vector3(-0.1, 0, -0.05), Vector3(4.95, 1.52, 0.2), 0.8, 54)
	await nap(0.9)
	m.mut = 2
	shake = 1.7
	white.modulate.a = 0.5
	Sfx.play("scream")
	Sfx.track("chase", 0.6)
	say("burst_m")
	await nap(0.7)
	caption("FLAŞI ÇEK!")
	create_tween().tween_property(m, "position", Vector3(5.45, 0, 0.45), 1.5)
	await nap(1.5)
	Sfx.play("flash", 1)
	white.modulate.a = 1.7
	m.visible = false
	cap.text = ""
	sub.text = ""
	Sfx.track("chase", 0.0)
	await nap(0.9)
	caption("GEÇ KALIRSAN\nSEN ÖLÜRSÜN.")
	await nap(1.5)
	await _end()

func _hud_on(on: bool) -> void:
	var hud: Hud = main.hud
	hud.visible = on
	hud.set_anchors_preset(Control.PRESET_TOP_LEFT)
	hud.size = Vector2(1280, 720)
	hud.scale = Vector2.ONE * 1.5  # görev düğmeleri telefonda okunsun
	hud.position = Vector2(-175, main.root.size.y / 2.0 - 400)
	hud.bar.modulate.a = 0
	hud.top.modulate.a = 0

func _duties() -> void:
	var rp := h.room_pos(g.my_room)
	g.last_plan = []
	g._plan(1)
	shot(rp + Vector3(0, 1.5, 1.6), rp + Vector3(0, 1.2, -1), rp + Vector3(0, 1.5, 1.3), rp + Vector3(0, 1.2, -1), 6, 56)
	_hud_on(true)
	caption("5 GECE.\nKİM NE YAPACAK?")
	await nap(1.3)
	for q in [[900, 0], [901, 1], [Net.my_id, 2], [901, 3], [Net.my_id, 4], [901, 5]]:
		g._plan_request(q[0], "take", q[1])
		Sfx.play("stamp", 0.6)
		await nap(0.32)
	caption("ASANSÖRÜ\nKİM ALIR?")
	await nap(1.0)
	g._plan_request(900, "take", 6)
	g._plan_request(900, "inside", 1)
	Sfx.play("bang", 0.8)
	await nap(1.5)
	_hud_on(false)
	main.hud.panel = ""
	g._start_night()
	main.hud.intro = 0
	g.speed = 0
	caption("MERT ALDI.")
	var a: Array = Game.CAB_SEAT
	g.pl[900][3] = g.cabin() * 8
	g.avs[900].tag.visible = false
	ticks.append(func(_d: float) -> void:
		h.open_elevator(0.0)
		g.avs[900].pose(Avatar.flat_pose(a[0] + Vector3(0, 0, 0.27), a[1] - 0.2, 0.06 * sin(st * 3), false, 0))
		g.avs[900].fresh = 1)
	var m := actor("guest", 3, Vector3(5.55, 0, 0.38))
	Sfx.play("ding", 0.7)
	shot(Vector3(4.36, 1.62, 0.7), Vector3(5.8, 1.4, 0.7), Vector3(4.4, 1.62, 0.7), Vector3(5.8, 1.45, 0.66), 3, 70)
	await nap(1.7)
	m.mut = 1
	Sfx.play("creak", 1, 0.7)
	await nap(0.8)
	m.mut = 2
	shake = 1.6
	white.modulate.a = 0.5
	Sfx.play("scream")
	Sfx.track("chase", 0.6)
	say("burst_f")
	await nap(1.0)
	caption("MERT'E\nVEDA EDİN.")
	await nap(1.7)
	m.visible = false
	await _end()

func _cams() -> void:
	var b := actor("beast", 0, Vector3.ZERO)
	sub.modulate = Color("9dffb0")
	Sfx.track("buzz", 0.25)
	caption("KAMERALARI İZLE.")
	# [kamera, canavarın yeri, süre]
	for q in [[5, Vector3(40.5, 0, -91.4), 1.9], [4, Vector3(40.9, 0, -50.9), 1.5], [2, Vector3(-0.1, 0, -51.0), 1.3], [2, Vector3(-0.1, 0, -47.6), 1.0]]:
		var c: Vector3 = h.cams[q[0]].origin
		b.position = q[1]
		sub.text = "● KAMERA %d  %s" % [q[0] + 1, Hotel.CAMS[q[0]]]
		var look: Vector3 = q[1] + Vector3(0, 1.15, 0)
		shot(c, look, c, look, 1, 54)
		_dark(0)
		Sfx.play("static", 0.7)
		Sfx.play("mstep1", 1)
		await nap(q[2])
		_dark(1)
		await nap(0.1)
	b.visible = false
	_dark(0)
	Sfx.play("static", 0.7)
	caption("NEREYE GİTTİ?")
	await nap(1.7)
	Sfx.track("buzz", 0.0)
	Sfx.track("ambience", 0.0)
	cap.text = ""
	sub.text = ""
	sub.modulate = Color.WHITE
	var rp := h.room_pos(g.my_room)
	b.position = rp + Vector3(-2.85, 0, -0.36)
	b.visible = true
	var e := rp + Vector3(0.5, 1.45, 0.6)
	shot(e, rp + Vector3(0.6, 1.2, -1.2), e, rp + Vector3(0.6, 1.2, -1.2), 1, 56)
	Sfx.play("heart", 1)
	await nap(0.9)
	Sfx.play("knock", 1)
	shot(e, rp + Vector3(0.6, 1.2, -1.2), e, rp + Vector3(-2.5, 1.35, -0.4), 1.0, 54)
	await nap(1.2)
	caption("ARKANDA.")
	say("m_3")
	shake = 0.4
	shot(e, rp + Vector3(-2.5, 1.35, -0.4), e + Vector3(-0.8, 0, -0.3), rp + Vector3(-2.5, 1.45, -0.4), 2.4, 54)
	await nap(2.5)
	await _end()
