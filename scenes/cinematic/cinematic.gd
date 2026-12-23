extends Node2D

# ===================== CINEMÁTICA: MACARRONES =====================
# Automática: llegada → abrazo → macarrones → cura 2 corazones → siguiente

## --- Referencias UI ---
@onready var dialogue_box: PanelContainer = %DialogueBox
@onready var dialogue_label: Label = %DialogueLabel
@onready var heart_container: HBoxContainer = %HeartContainer
@onready var player_sprite: AnimatedSprite2D = %PlayerSprite
@onready var partner_sprite: AnimatedSprite2D = %PartnerSprite
@onready var macarrones_sprite: Sprite2D = %MacarronesSprite
@onready var skip_hint: Label = %SkipHint

const HEART_FULL: String = "res://assets/sprites/ui/heart_full.png"
const HEART_EMPTY: String = "res://assets/sprites/ui/heart_empty.png"
const HEART_ICON_SIZE: float = 40.0


## --- Secuencia de diálogos ---
var dialogue_steps: Array = [
	{ "text": "¡Por fin llegamos a casa!", "duration": 2.0, "action": "hug" },
	{ "text": "*Abrazo cálido*", "duration": 2.5, "action": "show_food" },
	{ "text": "Te he hecho macarrones con tomate... 🍝", "duration": 2.5, "action": "heal" },
	{ "text": "Están riquísimos, come.", "duration": 2.0, "action": "eat" },
	{ "text": "Te sientes con energía renovada. ❤️❤️", "duration": 2.0, "action": "next" },
]


var current_step: int = 0
var is_playing: bool = false


func _ready() -> void:
	Global.hearts_changed.connect(_update_hearts_ui)
	_update_hearts_ui(Global.get_hearts())
	_start_sequence()


func _input(event: InputEvent) -> void:
	if not is_playing:
		return
	if event is InputEventScreenTouch and event.pressed:
		_advance_step(current_step)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_advance_step(current_step)


func _start_sequence() -> void:
	is_playing = true
	_play_step(0)


func _play_step(index: int) -> void:
	if index >= dialogue_steps.size():
		_finish_cinematic()
		return

	current_step = index
	var step: Dictionary = dialogue_steps[index]
	dialogue_label.text = step.text

	match step.action:
		"hug": _animate_hug()
		"show_food": _show_macarrones()
		"heal": Global.heal_hearts(2)
		"eat": _animate_eat()
		"next": pass

	# El índice se pasa al callback para ignorar temporizadores obsoletos
	var timer: SceneTreeTimer = get_tree().create_timer(step.duration)
	timer.timeout.connect(_advance_step.bind(index))


func _advance_step(from_step: int) -> void:
	if not is_playing or from_step != current_step:
		return
	_play_step(current_step + 1)


func _animate_hug() -> void:
	var tween: Tween = create_tween()
	tween.tween_property(player_sprite, "position:x", 240, 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(partner_sprite, "position:x", 300, 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(player_sprite, "scale", Vector2(1.2, 1.2), 0.4).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(partner_sprite, "scale", Vector2(1.2, 1.2), 0.4).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)


func _show_macarrones() -> void:
	macarrones_sprite.visible = true
	macarrones_sprite.modulate = Color(1, 1, 1, 0)
	macarrones_sprite.scale = Vector2(0.5, 0.5)

	var tween: Tween = create_tween()
	tween.tween_property(macarrones_sprite, "modulate:a", 1.0, 0.5)
	tween.tween_property(macarrones_sprite, "scale", Vector2(1.0, 1.0), 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _animate_eat() -> void:
	for i in range(5):
		var heart: Sprite2D = Sprite2D.new()
		heart.texture = load(HEART_FULL) as Texture2D
		heart.position = macarrones_sprite.position + Vector2(randf_range(-30, 30), randf_range(-30, 30))
		heart.scale = Vector2(0.3, 0.3)
		add_child(heart)

		var tween: Tween = create_tween()
		tween.tween_property(heart, "position:y", heart.position.y - 100, 1.5)
		tween.tween_property(heart, "modulate:a", 0.0, 1.5)
		tween.finished.connect(heart.queue_free)


func _finish_cinematic() -> void:
	is_playing = false
	skip_hint.visible = false

	await get_tree().create_timer(1.0).timeout
	Global.go_to_next_scene()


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
