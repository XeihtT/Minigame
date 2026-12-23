extends TextureButton

# ===================== COCHE INDIVIDUAL EN APARCAMIENTO =====================

signal car_clicked(car_data: CarData, is_correct: bool)


## --- Constantes ---
const CAR_SIZE: Vector2 = Vector2(160, 130)
const PLACEHOLDER_SIZE: Vector2i = Vector2i(120, 100)


## --- Variables ---
var car_data: CarData = null
var is_target: bool = false


func _ready() -> void:
	custom_minimum_size = CAR_SIZE
	ignore_texture_size = true
	stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED


## --- Setup público ---
func setup(data: CarData, is_correct_target: bool) -> void:
	car_data = data
	is_target = is_correct_target

	if data.sprite != null:
		texture_normal = data.sprite
	else:
		texture_normal = _create_color_placeholder(data.color)

	tooltip_text = "%s\n%s %s" % [data.display_name, data.color, data.type]


## --- Señales ---
func _on_pressed() -> void:
	car_clicked.emit(car_data, is_target)


## --- Helpers ---

func _create_color_placeholder(color_name: String) -> ImageTexture:
	var img: Image = Image.create(PLACEHOLDER_SIZE.x, PLACEHOLDER_SIZE.y, false, Image.FORMAT_RGBA8)
	img.fill(_color_from_name(color_name))

	for x in range(PLACEHOLDER_SIZE.x):
		img.set_pixel(x, 30, Color(0, 0, 0, 0.3))
		img.set_pixel(x, 70, Color(0, 0, 0, 0.3))

	return ImageTexture.create_from_image(img)


func _color_from_name(color_name: String) -> Color:
	match color_name:
		"rojo": return Color(0.8, 0.2, 0.2)
		"azul": return Color(0.2, 0.4, 0.8)
		"negro": return Color(0.15, 0.15, 0.15)
		"blanco": return Color(0.9, 0.9, 0.9)
		"gris": return Color(0.5, 0.5, 0.5)
		"verde": return Color(0.2, 0.7, 0.3)
		_: return Color(0.5, 0.5, 0.5)
