extends Node2D

# ===================== MINIJUEGO 2: CONDUCCIÓN 2D =====================
# 3 carriles, cambio de carril, obstáculos, niebla, barra de tiempo

## --- Recursos ---
const PLAYER_CAR_SCENE: PackedScene = preload("res://scenes/driving/player_car.tscn")
const OBSTACLE_SCENE: PackedScene = preload("res://scenes/driving/obstacle.tscn")
const FOG_SCENE: PackedScene = preload("res://scenes/driving/fog_overlay.tscn")
const HEART_FULL: String = "res://assets/sprites/ui/heart_full.png"
const HEART_EMPTY: String = "res://assets/sprites/ui/heart_empty.png"
const LANE_ACTIVE: String = "res://assets/sprites/ui/lane_active.png"
const LANE_INACTIVE: String = "res://assets/sprites/ui/lane_inactive.png"


## --- Referencias UI ---
@onready var ui_layer: CanvasLayer = %UI
@onready var road: Node2D = %Road
@onready var obstacle_spawner: Node2D = %ObstacleSpawner
@onready var fog_layer: CanvasLayer = %FogLayer
@onready var heart_container: HBoxContainer = %HeartContainer
@onready var time_bar: ProgressBar = %TimeBar
@onready var time_label: Label = %TimeLabel
@onready var lane_indicator: HBoxContainer = %LaneIndicator


## --- Constantes ---
const LANE_POSITIONS: Array = [90.0, 270.0, 450.0]
const LANE_COUNT: int = 3
const PLAYER_Y: float = 750.0
const PLAYER_GROUP: String = "player"
const GAME_DURATION: float = 60.0
const BASE_SCROLL_SPEED: float = 300.0
const SPAWN_RATE_RANGE: Vector2 = Vector2(0.5, 1.5)  # obstáculos por segundo (inicio → final)
const FOG_DURATION_RANGE: Vector2 = Vector2(3.0, 6.0)
const FOG_COOLDOWN_RANGE: Vector2 = Vector2(8.0, 15.0)
const DESPAWN_Y: float = 1100.0
const HEART_ICON_SIZE: float = 40.0
const LANE_ICON_SIZE: float = 40.0


## --- Estado ---
var player_car: Node2D = null
var fog_overlay = null
var current_lane: int = 1
var time_remaining: float = GAME_DURATION
var scroll_speed: float = BASE_SCROLL_SPEED
var is_game_active: bool = true
var is_fog_active: bool = false
var fog_timer: float = 0.0
var next_fog_time: float = 0.0
var obstacles: Array = []
var lane_indicators: Array = []


## --- Inicialización ---
func _ready() -> void:
	Global.hearts_changed.connect(_update_hearts_ui)
	_update_hearts_ui(Global.get_hearts())

	player_car = PLAYER_CAR_SCENE.instantiate()
	player_car.add_to_group(PLAYER_GROUP)
	player_car.position = Vector2(LANE_POSITIONS[current_lane], PLAYER_Y)
	add_child(player_car)

	fog_overlay = FOG_SCENE.instantiate()
	fog_layer.add_child(fog_overlay)

	_create_lane_indicators()
	_update_lane_indicator()

	next_fog_time = randf_range(FOG_COOLDOWN_RANGE.x, FOG_COOLDOWN_RANGE.y)


## --- Game Loop ---
func _process(delta: float) -> void:
	if not is_game_active:
		return

	time_remaining -= delta
	var progress: float = (time_remaining / GAME_DURATION) * 100.0
	time_bar.value = progress
	time_label.text = "Tiempo: %d%%" % progress

	if time_remaining <= 0.0:
		_win_game()
		return

	_handle_fog(delta)
	_maybe_spawn_obstacle(delta)
	_update_obstacles(delta)

	scroll_speed = BASE_SCROLL_SPEED + (GAME_DURATION - time_remaining) * 2.0


## --- Input ---
func _unhandled_input(event: InputEvent) -> void:
	if not is_game_active:
		return

	if event.is_action_pressed("move_left"):
		_change_lane(-1)
	elif event.is_action_pressed("move_right"):
		_change_lane(1)


func _change_lane(direction: int) -> void:
	var new_lane: int = clampi(current_lane + direction, 0, LANE_COUNT - 1)
	if new_lane != current_lane:
		current_lane = new_lane
		_animate_lane_change(direction)
		_update_lane_indicator()


func _animate_lane_change(direction: int) -> void:
	var target_x: float = LANE_POSITIONS[current_lane]
	var tween: Tween = create_tween()
	tween.tween_property(player_car, "position:x", target_x, 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	player_car.set_lane_change_animation(float(direction))


## --- Indicadores de carril ---
func _create_lane_indicators() -> void:
	for i in range(LANE_COUNT):
		var indicator: TextureRect = TextureRect.new()
		indicator.custom_minimum_size = Vector2(LANE_ICON_SIZE, LANE_ICON_SIZE)
		indicator.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		indicator.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		lane_indicator.add_child(indicator)
		lane_indicators.append(indicator)


func _update_lane_indicator() -> void:
	for i in range(lane_indicators.size()):
		var indicator: TextureRect = lane_indicators[i]
		if i == current_lane:
			indicator.texture = load(LANE_ACTIVE) as Texture2D
			indicator.modulate = Color(1, 1, 1, 1)
		else:
			indicator.texture = load(LANE_INACTIVE) as Texture2D
			indicator.modulate = Color(1, 1, 1, 0.4)


## --- Niebla ---
func _handle_fog(delta: float) -> void:
	if fog_overlay == null:
		return

	if is_fog_active:
		fog_timer -= delta
		fog_overlay.set_fog_intensity(fog_timer / FOG_DURATION_RANGE.y)
		if fog_timer <= 0.0:
			is_fog_active = false
			fog_overlay.set_fog_intensity(0.0)
			next_fog_time = randf_range(FOG_COOLDOWN_RANGE.x, FOG_COOLDOWN_RANGE.y)
	else:
		next_fog_time -= delta
		if next_fog_time <= 0.0:
			_activate_fog()


func _activate_fog() -> void:
	is_fog_active = true
	fog_timer = randf_range(FOG_DURATION_RANGE.x, FOG_DURATION_RANGE.y)
	fog_overlay.set_fog_intensity(1.0)

	var label: Label = _create_float_label("¡NIEBLA! 🌫️", Color(0.8, 0.8, 0.8), 36)
	_tween_float_away(label, 60.0, 1.5)


## --- Obstáculos ---
func _maybe_spawn_obstacle(delta: float) -> void:
	var progress: float = 1.0 - time_remaining / GAME_DURATION
	var spawn_rate: float = lerpf(SPAWN_RATE_RANGE.x, SPAWN_RATE_RANGE.y, progress)
	# spawn_rate es por segundo: multiplicar por delta lo hace independiente de los FPS
	if randf() < spawn_rate * delta:
		_spawn_obstacle()


func _spawn_obstacle() -> void:
	var obstacle = OBSTACLE_SCENE.instantiate()

	var lane: int = randi() % LANE_COUNT
	obstacle.setup(lane, _pick_obstacle_type(), is_fog_active)
	obstacle.position = Vector2(LANE_POSITIONS[lane], -100.0)
	obstacle.collided.connect(_on_obstacle_collision)

	obstacle_spawner.add_child(obstacle)
	obstacles.append(obstacle)


func _pick_obstacle_type() -> String:
	var types: Array[String] = ["construction", "boar", "construction", "boar", "cone"]
	if is_fog_active:
		types.append("cone")
		types.append("cone")
	return types.pick_random()


func _update_obstacles(delta: float) -> void:
	for obstacle in obstacles.duplicate():
		obstacle.position.y += scroll_speed * delta

		if obstacle.position.y > DESPAWN_Y:
			obstacles.erase(obstacle)
			obstacle.queue_free()


func _on_obstacle_collision(obstacle) -> void:
	Global.lose_heart()
	obstacles.erase(obstacle)
	obstacle.queue_free()

	if Global.get_hearts() <= 0:
		is_game_active = false
		return

	var label: Label = _create_float_label("💥 -1♥", Color.RED, 32)
	label.global_position = obstacle.global_position - label.size / 2.0
	_tween_float_away(label, 80.0, 1.0)


## --- Win/Lose ---
func _win_game() -> void:
	is_game_active = false
	_show_result(true)


func _show_result(won: bool) -> void:
	var text: String = "¡LLEGASTE A CASA! 🏠" if won else "SE TE ACABARON LOS CORAZONES 💔"
	var color: Color = Color.GREEN if won else Color.RED

	_create_float_label(text, color, 40)

	await get_tree().create_timer(2.5).timeout
	Global.go_to_next_scene()


## --- UI ---
func _create_float_label(text: String, color: Color, font_size: int) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	# No debe robar input al juego
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# En la capa UI para que el texto quede por encima de la niebla y del HUD
	ui_layer.add_child(label)
	# El Label no tiene padre Control: fijar el tamaño a mano para que el texto no se recorte
	label.size = get_viewport_rect().size
	label.global_position = Vector2.ZERO
	return label


func _tween_float_away(label: Label, distance: float, duration: float) -> void:
	var tween: Tween = create_tween()
	tween.tween_property(label, "global_position:y", label.global_position.y - distance, duration)
	tween.tween_property(label, "modulate:a", 0.0, duration)
	tween.finished.connect(label.queue_free)


func _update_hearts_ui(count: int) -> void:
	for child in heart_container.get_children():
		heart_container.remove_child(child)
		child.queue_free()

	for i in range(Global.get_max_hearts()):
		var heart: TextureRect = TextureRect.new()
		heart.custom_minimum_size = Vector2(HEART_ICON_SIZE, HEART_ICON_SIZE)
		heart.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		heart.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		heart.texture = load(HEART_FULL if i < count else HEART_EMPTY) as Texture2D
		heart_container.add_child(heart)


func _exit_tree() -> void:
	Global.hearts_changed.disconnect(_update_hearts_ui)
