extends Node

# ===================== GENERADOR DE PLACEHOLDERS =====================
# Crea texturas simples en runtime para que el juego funcione sin assets

static var generated: bool = false


func _ready() -> void:
	if not generated:
		generated = true
		_generate_all_placeholders()


func _generate_all_placeholders() -> void:
	# Heart full
	_create_heart("res://assets/sprites/ui/heart_full.png", Color(1, 0.2, 0.3), true)
	
	# Heart empty
	_create_heart("res://assets/sprites/ui/heart_empty.png", Color(0.75, 0.75, 0.75), false)
	
	# Lane active
	_create_lane_indicator("res://assets/sprites/ui/lane_active.png", Color(0.2, 1, 0.3))
	
	# Lane inactive
	_create_lane_indicator("res://assets/sprites/ui/lane_inactive.png", Color(0.5, 0.5, 0.5))
	
	print("Placeholders generados en assets/sprites/ui/")


func _create_heart(path: String, color: Color, filled: bool) -> void:
	var img = Image.create(64, 64, false, Image.FORMAT_RGBA8)
	var cx = 32
	var cy = 38
	
	for x in range(64):
		for y in range(64):
			var dx1 = x - (cx - 10)
			var dy = y - cy
			var dx2 = x - (cx + 10)
			
			var d1 = sqrt(dx1*dx1 + dy*dy)
			var d2 = sqrt(dx2*dx2 + dy*dy)
			
			if d1 < 18 or d2 < 18:
				if y < cy + 10:
					img.set_pixel(x, y, color)
				elif y < 58 && abs(x - cx) < (58 - y) * 0.6:
					img.set_pixel(x, y, color)
	
	if not filled:
		var outline = Image.create(64, 64, false, Image.FORMAT_RGBA8)
		for x in range(64):
			for y in range(64):
				if img.get_pixel(x, y).a > 0:
					var is_edge = false
					for dx in [-1, 0, 1]:
						for dy in [-1, 0, 1]:
							var nx = x + dx
							var ny = y + dy
							if nx >= 0 && nx < 64 && ny >= 0 && ny < 64:
								if img.get_pixel(nx, ny).a == 0:
									is_edge = true
					if is_edge:
						outline.set_pixel(x, y, color)
		img = outline
	
	var tex = ImageTexture.create_from_image(img)
	_save_texture(tex, path)


func _create_lane_indicator(path: String, color: Color) -> void:
	var img = Image.create(64, 64, false, Image.FORMAT_RGBA8)
	
	for y in range(64):
		var width = int(20 * (1.0 - y / 64.0))
		for x in range(32 - width, 32 + width):
			if x >= 0 && x < 64:
				img.set_pixel(x, y, color)
	
	var tex = ImageTexture.create_from_image(img)
	_save_texture(tex, path)


func _save_texture(tex: ImageTexture, path: String) -> void:
	var dir = path.get_base_dir()
	DirAccess.make_dir_recursive_absolute(dir)
	
	# ResourceSaver es un singleton, no se instancia
	ResourceSaver.save(tex, path)