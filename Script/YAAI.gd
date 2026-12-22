extends Node2D

const TEX_WHITE = preload("res://Assets/Pictures/Idiot.png")
const TEX_BLACK = preload("res://Assets/Pictures/Idiot 2.png")
const TEX_YI_BLACK = preload("res://Assets/Pictures/YI.png")
const TEX_YI_WHITE = preload("res://Assets/Pictures/YI 2.png")
var audio_song := preload("res://Assets/Songs/idiot_song.ogg")

const WIN_SIZE: Vector2i = Vector2i(320, 225)
const SMILEY_SIZE: Vector2 = Vector2(170, 170)
const SMILEY_POS: Vector2 = Vector2(75, 38)
const TITLE_WIN_SIZE: Vector2i = Vector2i(650, 160)
const ERROR_WIN_SIZE: Vector2i = Vector2i(350, 170)
const EXIT_WIN_SIZE: Vector2i = Vector2i(210, 105)

static var total_pets: int = 1
static var audio_player_ref: AudioStreamPlayer = null
static var exit_win_ref: Window = null

var is_title_window: bool = false
var is_error_box: bool = false
var is_exit_window: bool = false
var is_main_pet: bool = false
var is_dragging_error: bool = false
var drag_offset: Vector2 = Vector2.ZERO

var exit_open: bool = false
var exit_x: float = -210.0

var velocity: Vector2 = Vector2(270, 230)
var win: Window
var current_tex: Texture2D
var flash_timer: float = 0.0
var flash_speed: float = 0.35
var is_black: bool = false

var clicks_on_me: int = 0
var taunt_text: String = ""
var taunt_timer: float = 0.0

var taunts: Array[String] = [
	"YOU ARE AN IDIOT !",
	"HA-HA-HA-HA-HA-HA !"
]

func _ready() -> void:
	win = get_window()
	get_viewport().transparent_bg = true

	if is_title_window:
		current_tex = TEX_YI_BLACK
		win.size = TITLE_WIN_SIZE
		win.content_scale_size = Vector2i.ZERO
		var screen_rect := DisplayServer.screen_get_usable_rect()
		win.position = screen_rect.position + Vector2i(Vector2(screen_rect.size - win.size) * 0.5)
		return

	if is_error_box:
		win.size = ERROR_WIN_SIZE
		win.content_scale_size = Vector2i.ZERO
		return

	if is_exit_window:
		win.size = EXIT_WIN_SIZE
		win.content_scale_size = Vector2i.ZERO
		return

	current_tex = TEX_WHITE
	win.size = WIN_SIZE
	win.content_scale_size = Vector2i.ZERO
	get_tree().root.gui_embed_subwindows = false

	if total_pets == 1:
		is_main_pet = true
		get_tree().set_auto_accept_quit(false)

		var screen_rect_init := DisplayServer.screen_get_usable_rect()
		exit_x = float(screen_rect_init.position.x - EXIT_WIN_SIZE.x)

		var cursor_img: Image = TEX_WHITE.get_image()
		if cursor_img:
			var c_dup: Image = cursor_img.duplicate()
			c_dup.resize(32, 32, Image.INTERPOLATE_LANCZOS)
			var c_tex := ImageTexture.create_from_image(c_dup)
			Input.set_custom_mouse_cursor(c_tex, Input.CURSOR_ARROW, Vector2(16, 16))

		var audio_player := AudioStreamPlayer.new()
		if audio_song is AudioStreamOggVorbis:
			audio_song.loop = true
		audio_player.stream = audio_song
		audio_player.volume_db = -4.0
		add_child(audio_player)
		audio_player.play()
		audio_player_ref = audio_player

		spawn_background_title.call_deferred()
		spawn_exit_window.call_deferred()

	var angles := [Vector2(270, 230), Vector2(-280, 220), Vector2(250, -260), Vector2(-260, -240)]
	velocity = angles.pick_random()

	if total_pets == 1:
		var screen_rect := DisplayServer.screen_get_usable_rect()
		win.position = screen_rect.position + Vector2i(Vector2(screen_rect.size - win.size) * 0.5)

func spawn_background_title() -> void:
	var title_win := Window.new()
	title_win.size = TITLE_WIN_SIZE
	title_win.borderless = true
	title_win.always_on_top = true
	title_win.unfocusable = true
	title_win.transparent = true
	title_win.transparent_bg = true
	title_win.unresizable = true
	title_win.transient = false

	var screen_rect := DisplayServer.screen_get_usable_rect()
	title_win.position = screen_rect.position + Vector2i(Vector2(screen_rect.size - title_win.size) * 0.5)

	var title_node := Node2D.new()
	title_node.set_script(get_script())
	title_node.is_title_window = true

	title_win.add_child(title_node)
	get_tree().root.add_child.call_deferred(title_win)
	title_win.show.call_deferred()

func spawn_exit_window() -> void:
	var exit_win := Window.new()
	exit_win.size = EXIT_WIN_SIZE
	exit_win.borderless = true
	exit_win.always_on_top = true
	exit_win.unfocusable = true
	exit_win.transparent = true
	exit_win.transparent_bg = true
	exit_win.unresizable = true
	exit_win.transient = false
	exit_win.visible = false

	var screen_rect := DisplayServer.screen_get_usable_rect()
	exit_win.position = Vector2i(screen_rect.position.x - EXIT_WIN_SIZE.x, screen_rect.position.y + 8)

	var exit_node := Node2D.new()
	exit_node.set_script(get_script())
	exit_node.is_exit_window = true

	exit_win.add_child(exit_node)
	exit_win_ref = exit_win
	get_tree().root.add_child.call_deferred(exit_win)

func spawn_xp_error_box() -> void:
	var err_win := Window.new()
	err_win.size = ERROR_WIN_SIZE
	err_win.borderless = true
	err_win.always_on_top = true
	err_win.unfocusable = true
	err_win.transparent = true
	err_win.transparent_bg = true
	err_win.unresizable = true
	err_win.transient = false

	var screen_rect := DisplayServer.screen_get_usable_rect()
	var max_x: int = screen_rect.size.x - ERROR_WIN_SIZE.x - 30
	var max_y: int = screen_rect.size.y - ERROR_WIN_SIZE.y - 30
	var rx: int = randi_range(20, maxi(20, max_x))
	var ry: int = randi_range(20, maxi(20, max_y))
	err_win.position = screen_rect.position + Vector2i(rx, ry)

	var err_node := Node2D.new()
	err_node.set_script(get_script())
	err_node.is_error_box = true

	err_win.add_child(err_node)
	get_tree().root.add_child.call_deferred(err_win)
	err_win.show.call_deferred()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and !is_title_window and !is_error_box and !is_exit_window:
		on_alt_f4_attempt()

func on_alt_f4_attempt() -> void:
	taunt_text = "Alt+F4 won't save you!"
	taunt_timer = 2.5
	velocity = -velocity * 1.3
	queue_redraw()
	spawn_clone()
	spawn_clone()
	spawn_xp_error_box()

func _input(event: InputEvent) -> void:
	if is_title_window:
		return

	if is_exit_window:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			var m := get_local_mouse_position()
			var btn_esc := Rect2(45, 56, 120, 34)
			var close_btn := Rect2(EXIT_WIN_SIZE.x - 24, 4, 20, 18)
			if btn_esc.has_point(m) or close_btn.has_point(m):
				Input.set_custom_mouse_cursor(null)
				get_tree().quit()
		return

	if is_error_box:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			var m := get_local_mouse_position()
			var w: float = float(ERROR_WIN_SIZE.x)

			var title_bar := Rect2(0, 0, w - 26, 28)
			var close_rect := Rect2(w - 26, 3, 24, 22)
			var btn_you := Rect2(20, 115, 95, 34)
			var btn_are_an := Rect2(125, 115, 95, 34)
			var btn_idiot := Rect2(230, 115, 95, 34)

			if event.pressed:
				if close_rect.has_point(m) or btn_you.has_point(m) or btn_are_an.has_point(m) or btn_idiot.has_point(m):
					win.queue_free()
					spawn_clone()
					spawn_clone()
					return
				elif title_bar.has_point(m):
					is_dragging_error = true
					drag_offset = Vector2(DisplayServer.mouse_get_position()) - Vector2(win.position)
			else:
				is_dragging_error = false

		elif event is InputEventMouseMotion and is_dragging_error:
			win.position = Vector2i(Vector2(DisplayServer.mouse_get_position()) - drag_offset)
		return

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var mouse_local := get_local_mouse_position()
		var center := SMILEY_POS + SMILEY_SIZE * 0.5

		if mouse_local.distance_to(center) <= 76.0:
			on_pet_clicked()

func on_pet_clicked() -> void:
	clicks_on_me += 1

	velocity = -velocity * 1.2
	velocity.x = clamp(velocity.x, -880, 880)
	velocity.y = clamp(velocity.y, -880, 880)

	is_black = !is_black
	current_tex = TEX_BLACK if is_black else TEX_WHITE

	if clicks_on_me >= 3:
		clicks_on_me = 0
		taunt_text = "procreate() activated!"
		taunt_timer = 2.0
		spawn_clone()
		if randf() > 0.4:
			spawn_xp_error_box()
	else:
		taunt_text = taunts.pick_random()
		taunt_timer = 1.8

	queue_redraw()

func spawn_clone() -> void:
	total_pets += 1

	if audio_player_ref:
		audio_player_ref.pitch_scale = clampf(1.0 + float(total_pets) * 0.015, 1.0, 1.45)

	var clone_win := Window.new()
	clone_win.size = WIN_SIZE
	clone_win.borderless = true
	clone_win.always_on_top = true
	clone_win.unfocusable = true
	clone_win.transparent = true
	clone_win.transparent_bg = true
	clone_win.unresizable = true
	clone_win.transient = false

	var screen_rect := DisplayServer.screen_get_usable_rect()
	var new_pos := win.position + Vector2i(randi_range(-80, 80), randi_range(-80, 80))
	clone_win.position = new_pos.clamp(screen_rect.position, screen_rect.position + screen_rect.size - WIN_SIZE)

	var clone_node := Node2D.new()
	clone_node.set_script(get_script())

	clone_win.add_child(clone_node)
	get_tree().root.add_child(clone_win)
	clone_win.show()

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("ui_cancel"):
		Input.set_custom_mouse_cursor(null)
		get_tree().quit()
		return

	if is_error_box:
		return

	if is_exit_window:
		flash_timer += delta
		if flash_timer >= 0.35:
			flash_timer = 0.0
			is_black = !is_black
			queue_redraw()
		return

	if is_title_window:
		flash_timer += delta
		if flash_timer >= flash_speed:
			flash_timer = 0.0
			is_black = !is_black
			current_tex = TEX_YI_BLACK if is_black else TEX_YI_WHITE
			queue_redraw()
		return

	if is_main_pet and exit_win_ref:
		var g_mouse: Vector2i = DisplayServer.mouse_get_position()
		var s_rect: Rect2i = DisplayServer.screen_get_usable_rect()
		var trigger_rect: Rect2i = Rect2i(s_rect.position, Vector2i(65, 65))
		var hold_rect: Rect2i = Rect2i(s_rect.position, Vector2i(EXIT_WIN_SIZE.x + 30, EXIT_WIN_SIZE.y + 30))

		if not exit_open and trigger_rect.has_point(g_mouse):
			exit_open = true
			exit_win_ref.visible = true
		elif exit_open and not hold_rect.has_point(g_mouse):
			exit_open = false

		var hidden_x: float = float(s_rect.position.x - EXIT_WIN_SIZE.x)
		var shown_x: float = float(s_rect.position.x + 8)
		var target_x: float = shown_x if exit_open else hidden_x
		exit_x = lerpf(exit_x, target_x, clampf(delta * 12.0, 0.0, 1.0))
		exit_win_ref.position = Vector2i(roundi(exit_x), s_rect.position.y + 8)

		if not exit_open and exit_x <= hidden_x + 2.0:
			exit_win_ref.visible = false

	var dynamic_flash: float = clampf(0.35 - float(total_pets) * 0.005, 0.12, 0.35)

	var mouse_local := get_local_mouse_position()
	var center := SMILEY_POS + SMILEY_SIZE * 0.5
	var dist := mouse_local.distance_to(center)
	if dist < 110.0:
		var evade_dir := (center - mouse_local).normalized()
		velocity += evade_dir * 750.0 * delta
		velocity.x = clamp(velocity.x, -850, 850)
		velocity.y = clamp(velocity.y, -880, 880)

	if taunt_timer > 0.0:
		taunt_timer -= delta
		if taunt_timer <= 0.0:
			taunt_text = ""
			queue_redraw()

	flash_timer += delta
	if flash_timer >= dynamic_flash:
		flash_timer = 0.0
		is_black = !is_black
		current_tex = TEX_BLACK if is_black else TEX_WHITE
		queue_redraw()

	var screen_rect := DisplayServer.screen_get_usable_rect()
	var pos := Vector2(win.position) + velocity * delta

	if pos.x <= screen_rect.position.x:
		pos.x = screen_rect.position.x
		velocity.x = abs(velocity.x)
	elif pos.x + win.size.x >= screen_rect.position.x + screen_rect.size.x:
		pos.x = screen_rect.position.x + screen_rect.size.x - win.size.x
		velocity.x = -abs(velocity.x)

	if pos.y <= screen_rect.position.y:
		pos.y = screen_rect.position.y
		velocity.y = abs(velocity.y)
	elif pos.y + win.size.y >= screen_rect.position.y + screen_rect.size.y:
		pos.y = screen_rect.position.y + screen_rect.size.y - win.size.y
		velocity.y = -abs(velocity.y)

	win.position = Vector2i(pos)

func _draw() -> void:
	var font := ThemeDB.fallback_font

	if is_exit_window:
		var ew: float = float(EXIT_WIN_SIZE.x)
		var eh: float = float(EXIT_WIN_SIZE.y)

		var bg_col: Color = Color.BLACK if is_black else Color(0.93, 0.91, 0.85)
		var border_col: Color = Color.WHITE if is_black else Color(0.0, 0.33, 0.89)
		var bar_col: Color = Color(0.15, 0.15, 0.15) if is_black else Color(0.04, 0.35, 0.88)
		var fg_col: Color = Color.WHITE if is_black else Color.BLACK
		var btn_bg: Color = Color(0.1, 0.1, 0.1) if is_black else Color(0.94, 0.94, 0.94)

		draw_rect(Rect2(0, 0, ew, eh), bg_col, true)
		draw_rect(Rect2(0, 0, ew, eh), border_col, false, 3.0)

		draw_rect(Rect2(0, 0, ew, 24), bar_col, true)
		draw_string(font, Vector2(8, 17), "EXIT.EXE", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color.WHITE)

		draw_rect(Rect2(ew - 24, 4, 20, 16), Color(0.85, 0.2, 0.15), true)
		draw_string(font, Vector2(ew - 19, 17), "X", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.WHITE)

		draw_string(font, Vector2(0, 44), "QUIT YAAI ?", HORIZONTAL_ALIGNMENT_CENTER, ew, 14, fg_col)

		draw_rect(Rect2(45, 56, 120, 34), btn_bg, true)
		draw_rect(Rect2(45, 56, 120, 34), border_col, false, 2.0)
		draw_string(font, Vector2(45, 78), "ESC", HORIZONTAL_ALIGNMENT_CENTER, 120, 15, fg_col)
		return

	if is_error_box:
		var w: float = float(ERROR_WIN_SIZE.x)
		var h: float = float(ERROR_WIN_SIZE.y)

		draw_rect(Rect2(0, 0, w, h), Color(0.93, 0.91, 0.85), true)
		draw_rect(Rect2(0, 0, w, h), Color(0.0, 0.33, 0.89), false, 3.0)

		draw_rect(Rect2(0, 0, w, 28), Color(0.04, 0.35, 0.88), true)
		draw_string(font, Vector2(10, 20), "ERROR", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)

		draw_rect(Rect2(w - 24, 4, 20, 20), Color(0.85, 0.2, 0.15), true)
		draw_string(font, Vector2(w - 19, 19), "X", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color.WHITE)

		var tri_center := Vector2(38, 70)
		draw_colored_polygon([tri_center + Vector2(0, -20), tri_center + Vector2(20, 16), tri_center + Vector2(-20, 16)], Color(1.0, 0.85, 0.0))
		draw_polyline([tri_center + Vector2(0, -20), tri_center + Vector2(20, 16), tri_center + Vector2(-20, 16), tri_center + Vector2(0, -20)], Color.BLACK, 2.0)
		draw_string(font, tri_center + Vector2(-4, 12), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color.BLACK)

		draw_string(font, Vector2(75, 76), "YOU ARE AN IDIOT", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color.BLACK)

		var btn_names := ["YOU", "ARE AN", "IDIOT"]
		for i in 3:
			var bx: float = 20.0 + float(i) * 105.0
			var by: float = 115.0
			draw_rect(Rect2(bx, by, 95, 34), Color(0.94, 0.94, 0.94), true)
			draw_rect(Rect2(bx, by, 95, 34), Color(0.0, 0.24, 0.45), false, 2.0)
			draw_string(font, Vector2(bx, by + 23), btn_names[i], HORIZONTAL_ALIGNMENT_CENTER, 95, 14, Color.BLACK)
		return

	if is_title_window:
		if current_tex:
			var tex_size: Vector2 = current_tex.get_size()
			var ratio: float = minf(float(win.size.x) / tex_size.x, float(win.size.y) / tex_size.y)
			var draw_size: Vector2 = tex_size * ratio
			var draw_pos: Vector2 = (Vector2(win.size) - draw_size) * 0.5
			draw_texture_rect(current_tex, Rect2(draw_pos, draw_size), false)
		return

	if current_tex:
		draw_texture_rect(current_tex, Rect2(SMILEY_POS, SMILEY_SIZE), false)

	if taunt_text != "":
		var box_width := float(WIN_SIZE.x)
		var f_size := 18
		while font.get_string_size(taunt_text, HORIZONTAL_ALIGNMENT_CENTER, -1, f_size).x > 305.0 and f_size > 11:
			f_size -= 1
		var text_pos := Vector2(0, 24)
		var text_color: Color = Color.BLACK if is_black else Color.WHITE
		var outline_color: Color = Color.WHITE if is_black else Color.BLACK
		draw_string_outline(font, text_pos, taunt_text, HORIZONTAL_ALIGNMENT_CENTER, box_width, f_size, 2, outline_color)
		draw_string(font, text_pos, taunt_text, HORIZONTAL_ALIGNMENT_CENTER, box_width, f_size, text_color)
		draw_string(font, text_pos + Vector2(1, 0), taunt_text, HORIZONTAL_ALIGNMENT_CENTER, box_width, f_size, text_color)
