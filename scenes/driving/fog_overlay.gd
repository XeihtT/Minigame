extends ColorRect

# ===================== NIEBLA OVERLAY =====================
# Shader que oscurece y reduce visibilidad gradualmente

@onready var shader_material: ShaderMaterial = material as ShaderMaterial


func _ready() -> void:
	set_fog_intensity(0.0)


func set_fog_intensity(intensity: float) -> void:
	var value: float = clampf(intensity, 0.0, 1.0)
	if shader_material != null:
		shader_material.set_shader_parameter("fog_intensity", value)
		# También modular alpha del ColorRect base
		modulate = Color(1, 1, 1, value * 0.6)
