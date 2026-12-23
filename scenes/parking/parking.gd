extends Node2D

# ===================== MINIJUEGO 1: APARCAMIENTO =====================
# Estilo "Where's Waldo": descripción arriba, grid de coches, click al correcto

## --- Recursos ---
const CAR_SCENE: PackedScene = preload("res://scenes/parking/car.tscn")
const HEART_FULL: String = "res://assets/sprites/ui/heart_full.png"
const HEART_EMPTY: String = "res://assets/sprites/ui/heart_empty.png"


## --- Referencias UI ---
@onready var ui_layer: CanvasLayer = $UI
@onready var heart_container: HBoxContainer = %HeartContainer
@onready var description_label: Label = %DescriptionLabel
@onready var parking_lot: GridContainer = %ParkingLot
@onready var debug_label: Label = %DebugInfo


## --- Estado ---
var target_car: CarData = null
var current_options: Array = []
var cars_found: int = 0
const CARS_TO_WIN: int = 3
const HEART_ICON_SIZE: float = 40.0


## --- Inicialización ---
func _ready() -> void:
	Global.hearts_changed.connect(_update_hearts_ui)
	_update_hearts_ui(Global.get_hearts())
	_start_new_round()


## --- Lógica principal ---

func _start_new_round() -> void:
	for child in parking_lot.get_children():
		parking_lot.remove_child(child)
		child.queue_free()

	var all_cars: Array = CarData.all_cars
	if all_cars.is_empty():
		_generate_debug_cars()
		all_cars = CarData.all_cars

	target_car = all_cars.pick_random()

	current_options = CarData.get_random_cars(3, target_car)
	current_options.append(target_car)
	current_options.shuffle()

	description_label.text = target_car.generate_description()
	debug_label.text = "OBJETIVO: %s (%s)" % [target_car.display_name, target_car.car_id]

	for car_data: CarData in current_options:
		var car_instance = CAR_SCENE.instantiate()
		car_instance.setup(car_data, target_car == car_data)
		car_instance.car_clicked.connect(_on_car_clicked)
		parking_lot.add_child(car_instance)


func _on_car_clicked(_car_data: CarData, is_correct: bool) -> void:
	if is_correct:
		cars_found += 1
		_show_feedback("¡Correcto!", Color.GREEN)
		await get_tree().create_timer(0.8).timeout

		if cars_found >= CARS_TO_WIN:
			_complete_minigame()
		else:
			_start_new_round()
	else:
		Global.lose_heart()
		_show_feedback("¡Equivocado! -1♥", Color.RED)
		await get_tree().create_timer(1.0).timeout
		_start_new_round()


func _complete_minigame() -> void:
	_show_feedback("¡Encontraste el coche! 🎉", Color.GOLD)
	await get_tree().create_timer(1.5).timeout
	Global.go_to_next_scene()


func _show_feedback(text: String, color: Color) -> void:
	var label: Label = Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 36)
	label.add_theme_color_override("font_color", color)
	# No debe robar los clicks a los coches
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# En la capa UI para que el texto quede por encima del grid de coches
	ui_layer.add_child(label)
	# El Label no tiene padre Control: fijar el tamaño a mano para que el texto no se recorte
	label.size = get_viewport_rect().size
	label.global_position = Vector2.ZERO

	var tween: Tween = create_tween()
	tween.tween_property(label, "global_position:y", label.global_position.y - 80, 1.0)
	tween.tween_property(label, "modulate:a", 0.0, 1.0)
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


## --- Debug: generar coches de prueba si no hay assets ---
func _generate_debug_cars() -> void:
	var colors: Array[String] = ["rojo", "azul", "negro", "blanco", "gris", "verde"]
	var types: Array[String] = ["sedan", "suv", "compacto", "deportivo", "familiar"]
	var traits: Array[String] = ["antena", "llantas_deportivas", "pegatina", "techo_solar", "abolladura"]

	for i in range(12):
		var car: CarData = CarData.new()
		car.car_id = "car_%02d" % i
		car.display_name = "Coche %d" % (i + 1)
		car.color = colors.pick_random()
		car.type = types.pick_random()
		car.distinctive = [traits.pick_random(), traits.pick_random()]


func _exit_tree() -> void:
	Global.hearts_changed.disconnect(_update_hearts_ui)
