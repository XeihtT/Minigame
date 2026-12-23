extends Node

# ===================== AUTLOAD GLOBAL =====================
# Vida compartida, flujo de escenas, datos persistentes

## --- Señales ---
signal hearts_changed(new_amount: int)
signal game_over(won: bool)


## --- Constantes ---
const MAX_HEARTS: int = 5
const START_HEARTS: int = 5
const HEAL_AMOUNT: int = 2  # Macarrones curan 2 corazones
const GAME_OVER_SCENE: String = "res://scenes/game_over/game_over.tscn"

# Orden de escenas del flujo principal (la pantalla final no está en el flujo)
const SCENE_FLOW: Array[String] = [
	"res://scenes/parking/parking.tscn",
	"res://scenes/cinematic/cinematic.tscn",
	"res://scenes/driving/driving.tscn"
]


## --- Variables de estado ---
var current_hearts: int = START_HEARTS
var current_scene_index: int = 0
var last_game_won: bool = false


## --- Inicialización ---
func _ready() -> void:
	# Asegurar que no se destruya al cambiar escenas
	process_mode = Node.PROCESS_MODE_ALWAYS


## --- API Pública ---

## Arranca el juego desde la primera escena (lo llama main.tscn)
func start_game() -> void:
	current_hearts = START_HEARTS
	current_scene_index = 0
	last_game_won = false
	hearts_changed.emit(current_hearts)
	_load_current_scene()

func get_hearts() -> int:
	return current_hearts


func get_max_hearts() -> int:
	return MAX_HEARTS


func lose_heart() -> void:
	current_hearts = maxi(0, current_hearts - 1)
	hearts_changed.emit(current_hearts)

	if current_hearts <= 0:
		_game_over(false)


func heal_hearts(amount: int = HEAL_AMOUNT) -> void:
	current_hearts = mini(MAX_HEARTS, current_hearts + amount)
	hearts_changed.emit(current_hearts)


func reset_game() -> void:
	current_hearts = START_HEARTS
	current_scene_index = 0
	last_game_won = false
	hearts_changed.emit(current_hearts)
	_load_current_scene()


func go_to_next_scene() -> void:
	current_scene_index += 1
	if current_scene_index >= SCENE_FLOW.size():
		_game_over(true)  # Ganó al terminar todo el recorrido
	else:
		_load_current_scene()


func go_to_scene(index: int) -> void:
	current_scene_index = clampi(index, 0, SCENE_FLOW.size() - 1)
	_load_current_scene()


## --- Internos ---

func _load_current_scene() -> void:
	var scene_path: String = SCENE_FLOW[current_scene_index]
	var scene: PackedScene = load(scene_path) as PackedScene
	if scene != null:
		get_tree().change_scene_to_packed(scene)
	else:
		push_error("No se pudo cargar: " + scene_path)


func _game_over(won: bool) -> void:
	last_game_won = won
	game_over.emit(won)

	var final_scene: PackedScene = load(GAME_OVER_SCENE) as PackedScene
	if final_scene != null:
		get_tree().change_scene_to_packed(final_scene)
	else:
		push_error("No se pudo cargar: " + GAME_OVER_SCENE)
