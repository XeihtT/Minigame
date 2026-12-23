extends CharacterBody2D

# ===================== COCHE JUGADOR =====================
# Movimiento visual suave entre carriles, inclinación al cambiar de carril

@onready var sprite: AnimatedSprite2D = %Sprite


func _ready() -> void:
	# Placeholder sprite si no hay asset
	if sprite.sprite_frames == null:
		_create_placeholder_sprite()


func _create_placeholder_sprite() -> void:
	var frames: SpriteFrames = SpriteFrames.new()

	# Frame único: rectángulo rojo simple
	var img: Image = Image.create(64, 96, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.8, 0.2, 0.2))

	# Ventanas
	for x in range(10, 54):
		for y in range(10, 30):
			img.set_pixel(x, y, Color(0.3, 0.5, 0.8))
		for y in range(40, 55):
			img.set_pixel(x, y, Color(0.3, 0.5, 0.8))

	# Luces traseras
	for x in range(10, 20):
		for y in range(80, 90):
			img.set_pixel(x, y, Color(1, 0, 0))
	for x in range(44, 54):
		for y in range(80, 90):
			img.set_pixel(x, y, Color(1, 0, 0))

	var tex: ImageTexture = ImageTexture.create_from_image(img)
	frames.add_frame("default", tex)
	sprite.sprite_frames = frames
	sprite.play("default")


# El movimiento X lo maneja Driving.gd via tween
# Aquí solo animaciones visuales (inclinación al girar)

func set_lane_change_animation(direction: float) -> void:
	# direction: -1 (izq), 1 (der)
	var tween: Tween = create_tween()
	tween.tween_property(sprite, "rotation", direction * 0.15, 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(sprite, "rotation", 0.0, 0.15).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
