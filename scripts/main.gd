extends Node

# ===================== PUNTO DE ENTRADA =====================
# Escena principal: arranca el flujo del juego.
# El autoload Global guarda el estado (vidas, escena actual) pero no arranca nada,
# así se puede probar cada minijuego por separado con F6.

func _ready() -> void:
	# Diferido: no se puede cambiar de escena mientras el árbol se está inicializando
	Global.start_game.call_deferred()
