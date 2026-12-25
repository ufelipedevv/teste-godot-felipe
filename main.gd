extends Node2D
## Mini-jogo de teste do Felipe: toque para pular e coletar as estrelas.

const GROUND_Y := 620.0
const GRAVITY := 1800.0
const JUMP_VELOCITY := -820.0

var player_pos := Vector2(220, GROUND_Y - 40)
var player_vel_y := 0.0
var on_ground := true
var score := 0
var best := 0
var stars: Array[Vector2] = []
var spawn_timer := 0.0
var time_played := 0.0
var label: Label
var audio: AudioStreamPlayer

func _ready() -> void:
	label = Label.new()
	label.position = Vector2(24, 16)
	label.add_theme_font_size_override("font_size", 40)
	label.add_theme_color_override("font_color", Color.WHITE)
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	label.add_theme_constant_override("shadow_offset_x", 2)
	label.add_theme_constant_override("shadow_offset_y", 2)
	add_child(label)
	audio = AudioStreamPlayer.new()
	add_child(audio)
	_spawn_star()
	_update_label()

func _update_label() -> void:
	label.text = "Estrelas: %d   Recorde: %d\nToque na tela para pular!" % [score, best]

func _spawn_star() -> void:
	var y := randf_range(180.0, GROUND_Y - 60.0)
	stars.append(Vector2(1340, y))

func _input(event: InputEvent) -> void:
	var pressed := false
	if event is InputEventScreenTouch and event.pressed:
		pressed = true
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		pressed = true
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		pressed = true
	if pressed and on_ground:
		player_vel_y = JUMP_VELOCITY
		on_ground = false
		_beep(520.0, 0.08)

func _beep(freq: float, duration: float) -> void:
	var rate := 22050
	var frames := int(rate * duration)
	var data := PackedByteArray()
	data.resize(frames)
	for i in frames:
		var t := float(i) / rate
		var env := 1.0 - float(i) / frames
		data[i] = int(128 + 90 * env * sin(TAU * freq * t))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_8_BITS
	wav.mix_rate = rate
	wav.data = data
	audio.stream = wav
	audio.play()

func _process(delta: float) -> void:
	time_played += delta
	# Fisica simples do jogador
	player_vel_y += GRAVITY * delta
	player_pos.y += player_vel_y * delta
	if player_pos.y >= GROUND_Y - 40:
		player_pos.y = GROUND_Y - 40
		player_vel_y = 0.0
		on_ground = true
	# Estrelas andando para a esquerda
	spawn_timer -= delta
	if spawn_timer <= 0.0:
		spawn_timer = randf_range(0.9, 1.6)
		_spawn_star()
	var speed := 320.0 + minf(time_played * 6.0, 220.0)
	var kept: Array[Vector2] = []
	for s in stars:
		s.x -= speed * delta
		if s.distance_to(player_pos) < 70.0:
			score += 1
			best = maxi(best, score)
			_beep(880.0, 0.12)
			_update_label()
		elif s.x > -60:
			kept.append(s)
		else:
			score = 0
			_update_label()
	stars = kept
	queue_redraw()

func _draw() -> void:
	# Ceu e nuvens
	draw_rect(Rect2(0, 0, 1600, 720), Color(0.35, 0.65, 0.95))
	for i in 5:
		var cx := fmod(i * 340.0 - time_played * 30.0, 1600.0) - 100.0
		var cy := 70.0 + (i % 3) * 45.0
		draw_circle(Vector2(cx, cy), 38, Color(1, 1, 1, 0.85))
		draw_circle(Vector2(cx + 42, cy + 6), 30, Color(1, 1, 1, 0.85))
		draw_circle(Vector2(cx - 42, cy + 8), 28, Color(1, 1, 1, 0.85))
	# Chao
	draw_rect(Rect2(0, GROUND_Y, 1600, 100), Color(0.25, 0.65, 0.3))
	draw_rect(Rect2(0, GROUND_Y, 1600, 12), Color(0.35, 0.8, 0.4))
	# Estrelas
	for s in stars:
		_draw_star(s, 26.0, Color(1.0, 0.85, 0.2))
	# Jogador (bolinha com olho)
	draw_circle(player_pos, 40, Color(0.95, 0.35, 0.3))
	draw_circle(player_pos + Vector2(14, -10), 11, Color.WHITE)
	draw_circle(player_pos + Vector2(17, -10), 5, Color.BLACK)
	draw_arc(player_pos + Vector2(8, 8), 14, 0.15 * PI, 0.85 * PI, 16, Color(0.4, 0.1, 0.1), 4.0)

func _draw_star(center: Vector2, radius: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 10:
		var r := radius if i % 2 == 0 else radius * 0.45
		var a := -PI / 2.0 + i * PI / 5.0 + time_played * 1.5
		points.append(center + Vector2(cos(a), sin(a)) * r)
	draw_colored_polygon(points, color)
