extends Area2D

# ===================== OBSTÁCULO =====================
# Tipos: construction (carril bloqueado), boar (jabalí), cone (conito obra)

signal collided(obstacle)


## --- Tipos y propiedades ---
enum Type { CONSTRUCTION, BOAR, CONE }

const PLAYER_GROUP: String = "player"
const IMAGE_SIZE: int = 64

var obstacle_type: Type = Type.CONSTRUCTION
var lane_index: int = 0
var is_in_fog: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


## --- Setup ---
func setup(lane: int, type_str: String, in_fog: bool) -> void:
	lane_index = lane
	is_in_fog = in_fog

	match type_str:
		"construction": obstacle_type = Type.CONSTRUCTION
		"boar": obstacle_type = Type.BOAR
		"cone": obstacle_type = Type.CONE
		_: obstacle_type = Type.CONSTRUCTION

	_update_visuals()
	_configure_collision()


func _update_visuals() -> void:
	var sprite: AnimatedSprite2D = $Sprite
	var frames: SpriteFrames = SpriteFrames.new()
	frames.add_frame("default", ImageTexture.create_from_image(_create_obstacle_image()))
	sprite.sprite_frames = frames
	sprite.play("default")

	match obstacle_type:
		Type.CONSTRUCTION: sprite.scale = Vector2(1.5, 1.5)
		Type.BOAR: sprite.scale = Vector2(1.2, 1.2)
		Type.CONE: sprite.scale = Vector2(0.8, 0.8)


func _configure_collision() -> void:
	var shape_node: CollisionShape2D = $CollisionShape2D
	var rect: RectangleShape2D = shape_node.shape as RectangleShape2D
	if rect == null:
		return

	match obstacle_type:
		Type.CONSTRUCTION: rect.size = Vector2(80, 120)
		Type.BOAR: rect.size = Vector2(60, 50)
		Type.CONE: rect.size = Vector2(30, 40)


## --- Colisión ---
func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group(PLAYER_GROUP):
		collided.emit(self)


## --- Visuales por tipo ---
func _create_obstacle_image() -> Image:
	var w: int = IMAGE_SIZE
	var h: int = IMAGE_SIZE
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)

	match obstacle_type:
		Type.CONSTRUCTION:
			for x in range(w):
				for y in range(h):
					if (x + y) % 16 < 8:
						img.set_pixel(x, y, Color(1, 0.5, 0))
					else:
						img.set_pixel(x, y, Color(1, 0.9, 0))
			for y: int in [16, 32, 48]:
				for x in range(w):
					img.set_pixel(x, y, Color(0, 0, 0, 0.5))

		Type.BOAR:
			var half_w: float = w / 2.0
			var half_h: float = h / 2.0
			for x in range(w):
				for y in range(h):
					var dx: float = (x - half_w) / half_w
					var dy: float = (y - half_h) / half_h
					if dx * dx + dy * dy <= 1.0:
						img.set_pixel(x, y, Color(0.3, 0.15, 0.05))
			img.set_pixel(20, 24, Color(1, 1, 1))
			img.set_pixel(44, 24, Color(1, 1, 1))
			img.set_pixel(28, 40, Color(1, 1, 1))
			img.set_pixel(36, 40, Color(1, 1, 1))

		Type.CONE:
			var half_width: int = int(w * 0.5)
			for y in range(h):
				var width: int = int(w * 0.5 * (1.0 - float(y) / float(h)))
				for x in range(half_width - width, half_width + width):
					if x >= 0 && x < w:
						img.set_pixel(x, y, Color(1, 0.4, 0))
			for x in range(15, 49):
				img.set_pixel(x, 20, Color(1, 1, 1, 0.8))

	return img
