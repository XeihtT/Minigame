extends Node2D

# ===================== PANTALLA FINAL =====================
# Muestra victoria/derrota, corazones restantes, botones

@onready var title_label: Label = %TitleLabel
@onready var message_label: Label = %MessageLabel
@onready var hearts_label: Label = %HeartsLabel
@onready var retry_button: Button = %RetryButton
@onready var quit_button: Button = %QuitButton


func _ready() -> void:
	retry_button.pressed.connect(_on_retry)
	quit_button.pressed.connect(_on_quit)

	# El estado (victoria o derrota) ya lo decidió Global antes de cargar esta escena
	_on_game_over(Global.last_game_won)


func _on_game_over(won: bool) -> void:
	var hearts: int = Global.get_hearts()
	var max_hearts: int = Global.get_max_hearts()

	if won:
		title_label.text = "¡LO LOGRASTE! 🎉"
		title_label.add_theme_color_override("font_color", Color.GREEN)
		message_label.text = "Llegaste a casa sano y salvo.\nLos macarrones te dieron fuerzas para el viaje."
	else:
		title_label.text = "SE ACABARON LOS CORAZONES 💔"
		title_label.add_theme_color_override("font_color", Color.RED)
		message_label.text = "Te quedaste sin energía en el camino.\n¡La próxima vez será!"

	hearts_label.text = "Corazones finales: %d / %d" % [hearts, max_hearts]

	# Animar entrada
	_show_results()


func _show_results() -> void:
	var nodes: Array[Control] = [title_label, message_label, hearts_label, retry_button, quit_button]

	for node: Control in nodes:
		node.visible = true
		node.modulate = Color(1, 1, 1, 0)
		var tween: Tween = create_tween()
		tween.tween_property(node, "modulate:a", 1.0, 0.5).set_delay(randf_range(0.0, 0.3))


func _on_retry() -> void:
	Global.reset_game()


func _on_quit() -> void:
	get_tree().quit()
