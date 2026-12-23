# Juego-Raul 🎮💕

Mini juego móvil, hecho con Godot 4.7.

## 🎯 Concepto

**2 minijuegos + cinemática** con **barra de vida compartida (5 corazones)**.

Flujo del juego (lo controla `scripts/global.gd`):

```
main.tscn → 🚗 Conducción → 🍝 Macarrones → 🅿️ Aparcamiento → 🏁 Game Over
             (minijuego 1)   (cinemática)    (minijuego 2)     (victoria / derrota)
```

Si te quedas sin corazones en cualquier minijuego, se salta directamente a la pantalla final en modo derrota.

### 🚗 Minijuego 1: Conducción Vuelta (3 carriles)

- Barra de tiempo (60s) → ganar si llega a 0
- Cambio carril: ← → / A D (input actions `move_left` / `move_right` de `project.godot`)
- Obstáculos (colisionan de verdad: son `Area2D`, choque = **-1♥**):

  | Tipo | Sprite | Caja de choque |
  |------|--------|----------------|
  | 🚧 `construction` | barrera ancha (×1.5) | 80×120, bloquea carril entero |
  | 🐗 `boar` | jabalí compacto (×1.2) | 60×50, esquivable |
  | 🟠 `cone` | conito (×0.8) | 30×40, más frecuentes en niebla |

- **Niebla dinámica**: cada 8-15s, dura 3-6s, reduce visión → más difícil ver obstáculos
- La velocidad de scroll sube con el tiempo (300 → ~420 px/s)
- Al terminar el tiempo → 🍝 Cinemática

### 🍝 Cinemática: Los Macarrones
- Automática: llegada → abrazo → plato de macarrones → **+2♥** (máx 5)
- Se puede avanzar antes con click / tap; los temporizadores obsoletos se ignoran
- Al acabar → 🅿️ Minijuego del aparcamiento

### 🅿️ Minijuego 2: El Aparcamiento (Ida)
- Estilo "Where's Waldo": descripción arriba → encontrar el coche correcto en un grid **2×2** (botones de 160×130)
- 3 aciertos para ganar
- Fallo: -1♥, descripción nueva, coches se rebarajan
- Si un coche no tiene sprite, se genera un rectángulo del color de su `CarData`
- Al completar los 3 aciertos → 🏁 Pantalla final

### 🏁 Pantalla final
- Muestra victoria/derrota y los corazones restantes
- Botones: **Reintentar** (reinicia vidas y vuelve al primer minijuego, la conducción) y **Salir**

---

## 🗂 Estructura

```
juego-raul/
├── project.godot              # Autoloads + input actions (move_left / move_right)
├── README.md
├── icon.svg
├── scenes/                    # (carpetas en orden de juego)
│   ├── main.tscn              # Escena principal (F5): solo arranca el flujo
│   ├── driving/               # Minijuego 1: conducción + niebla
│   │   ├── driving.tscn       # Road, ObstacleSpawner, FogLayer(1), UI(2)
│   │   ├── driving.gd
│   │   ├── player_car.tscn    # CharacterBody2D + grupo "player"
│   │   ├── player_car.gd
│   │   ├── obstacle.tscn      # Area2D (mask=1 → detecta al jugador)
│   │   ├── obstacle.gd
│   │   ├── fog_overlay.tscn   # ColorRect + ShaderMaterial
│   │   ├── fog_overlay.gd
│   │   └── fog_shader.gdshader
│   ├── cinematic/             # Cinemática: los macarrones
│   │   ├── cinematic.tscn     # Fondo en CanvasLayer(-1) + sprites + UI
│   │   └── cinematic.gd
│   ├── parking/               # Minijuego 2: aparcamiento
│   │   ├── parking.tscn       # Nodos UI dentro de un CanvasLayer "UI"
│   │   ├── parking.gd
│   │   ├── car.tscn           # Coche individual (TextureButton + signal "pressed")
│   │   └── car.gd
│   └── game_over/
│       ├── game_over.tscn     # Victoria/Derrota
│       └── game_over.gd
├── scripts/
│   ├── main.gd                # Bootstrap de main.tscn → Global.start_game()
│   ├── global.gd              # Autoload: vidas, flujo de escenas, estado
│   ├── car_database.gd        # class_name CarData + generador descripciones
│   └── placeholder_assets.gd  # Autoload: genera los PNG de UI en runtime
└── assets/
    └── sprites/
        └── ui/                # Generados en runtime (¡se sobrescriben en cada arranque!)
            ├── heart_full.png
            ├── heart_empty.png
            ├── lane_active.png
            └── lane_inactive.png
```

Carpetas de arte todavía vacías (créalas al añadir tus sprites):

```
assets/sprites/
├── cars/          # coches del minijuego 2 (aparcamiento)
├── obstacles/     # construction.png, boar.png, cone.png
└── cinematic/     # player.png, partner.png, macarrones.png
```

---

## 🚀 Cómo ejecutar

1. Abre **Godot 4.7+**
2. Importa el proyecto (`project.godot`)
3. Pulsa **F5** (Play)

`main.tscn` es la escena principal: su script (`scripts/main.gd`) llama a `Global.start_game()`, que carga el primer minijuego del flujo (la conducción).

> **F6** ejecuta una escena suelta sin que el flujo la pise: el autoload `Global` guarda el estado pero **no** cambia de escena por su cuenta.

> Al iniciar, `PlaceholderAssets` genera automáticamente:
> - `assets/sprites/ui/heart_full.png` (corazón rojo)
> - `assets/sprites/ui/heart_empty.png` (contorno de corazón gris claro)
> - `assets/sprites/ui/lane_active.png` (flecha carril verde)
> - `assets/sprites/ui/lane_inactive.png` (flecha carril gris)

---

## 🎨 Reemplazar placeholders por tu pixel art

> ⚠️ **Importante**: `scripts/placeholder_assets.gd` **reescribe** esos 4 PNG en cada arranque (los guarda con `ResourceSaver`). Si pintas encima de los archivos de `assets/sprites/ui/`, tu arte se perderá al ejecutar. Para usar el tuyo, quita esas llamadas de `_generate_all_placeholders()` (o guarda el guard `ResourceLoader.exists()`), y entonces sí coloca tus PNG en `assets/sprites/ui/`.

### UI (corazones, indicadores)
```
assets/sprites/ui/
├── heart_full.png      # 64x64, corazón lleno
├── heart_empty.png     # 64x64, corazón vacío
├── lane_active.png     # 64x64, flecha carril activo
└── lane_inactive.png   # 64x64, flecha carril inactivo
```

### Coches (Minijuego 2: aparcamiento)
```
assets/sprites/cars/
├── car_00.png  # rojo, sedan, antena
├── car_01.png  # azul, suv, llantas_deportivas
... (hasta 12+ variantes)
```
> Asigna el sprite a cada coche en `CarData.sprite` (crea un Resource `.tres` por coche o edita `scripts/car_database.gd`). Si `sprite` está vacío, se dibuja un placeholder del color del coche.

### Obstáculos (Minijuego 1: conducción)
```
assets/sprites/obstacles/
├── construction.png  # Barrera obra (ancha)
├── boar.png          # Jabalí
└── cone.png          # Conito
```
> Ahora mismo los dibuja `obstacle.gd` en runtime (`_create_obstacle_image()`); sustitúyelo por `load(...)` de tus PNG.

### Cinemática
```
assets/sprites/cinematic/
├── player.png        # Tú (AnimatedSprite2D)
├── partner.png       # Novio (AnimatedSprite2D)
└── macarrones.png    # Plato macarrones
```

---

## ⚙️ Personalizar dificultad

En `scenes/driving/driving.gd`:
```gdscript
const LANE_POSITIONS: Array = [90.0, 270.0, 450.0]      # X de cada carril
const PLAYER_Y: float = 750.0                          # Altura del coche
const GAME_DURATION: float = 60.0                      # Segundos totales
const BASE_SCROLL_SPEED: float = 300.0                 # Velocidad base
const SPAWN_RATE_RANGE: Vector2 = Vector2(0.5, 1.5)    # Obstáculos por segundo (inicio → final)
const FOG_DURATION_RANGE: Vector2 = Vector2(3.0, 6.0)  # Duración niebla
const FOG_COOLDOWN_RANGE: Vector2 = Vector2(8.0, 15.0) # Entre nieblas
```
> `SPAWN_RATE_RANGE` es por segundo y se multiplica por `delta`, así que es independiente de los FPS. Súbelo para más caos.

En `scenes/driving/obstacle.gd` (tamaño de la caja de choque de cada obstáculo):
```gdscript
Type.CONSTRUCTION: rect.size = Vector2(80, 120)
Type.BOAR:         rect.size = Vector2(60, 50)
Type.CONE:         rect.size = Vector2(30, 40)
```

En `scenes/parking/parking.gd` / `car.gd`:
```gdscript
const CARS_TO_WIN: int = 3                    # Aciertos necesarios
const CAR_SIZE: Vector2 = Vector2(160, 130)   # Tamaño de cada coche en el grid
```

En `scripts/global.gd`:
```gdscript
const MAX_HEARTS: int = 5
const START_HEARTS: int = 5
const HEAL_AMOUNT: int = 2  # Macarrones curan
# Orden de juego: conducción → cinemática → aparcamiento
const SCENE_FLOW: Array[String] = [
    "res://scenes/driving/driving.tscn",      # Minijuego 1
    "res://scenes/cinematic/cinematic.tscn",  # Cinemática
    "res://scenes/parking/parking.tscn",      # Minijuego 2
]
```

---

## 🎮 Controles

| Acción | Teclado | Móvil |
|--------|---------|-------|
| Carril izquierda | ← / A | ⚠️ pendiente (solo teclado/eventos) |
| Carril derecha | → / D | ⚠️ pendiente (solo teclado/eventos) |
| Avanzar diálogo | Click | Tap |
| Seleccionar coche | Click | Tap |
| Reiniciar / Salir | Click | Tap |

Los dos cambios de carril son input actions definidas en `project.godot` (`move_left`, `move_right`), mapeadas a las flechas y a A/D por **physical keycode**. El resto de escenas ya aceptan tap táctil (`InputEventScreenTouch`).

---

## 🧩 Notas técnicas (para no volver a romperlo)

- **Controles dentro de `CanvasLayer`**: un `Control` cuyo padre es un `Node2D` recibe área de padre 0 y su layout colapsa en la esquina. Por eso el grid del aparcamiento, el fondo de la cinemática/pantalla final y el HUD van dentro de `CanvasLayer` (o de un `Control`).
- **Capas del minijuego de conducción**: `FogLayer = 1` (niebla encima de la carretera) y `UI = 2` (HUD por encima de la niebla). Los textos flotantes (`_create_float_label`) se añaden a la capa UI con `mouse_filter = IGNORE` para que no tapen los clicks.
- **Sub-recursos en los `.tscn`**: los bloques `[sub_resource]` deben ir **antes** de los nodos que los usan, o el `.tscn` falla al cargar (`Condition "!int_resources.has(id)"`).
- **Colisiones**: el obstáculo es `Area2D` (mask=1) y el coche del jugador está en el grupo `"player"`; por eso la detección no depende del nombre del nodo.
- **Propiedades de tema**: en escenas/scripts se usa `theme_override_font_sizes/font_size` y `theme_override_styles/*`; `font_size` o `custom_styles/*` **no** son propiedades válidas y se ignoran en silencio.
- **`class_name` nuevo = rescan**: el editor cachea las clases globales en `.godot/global_script_class_cache.cfg`. Actualmente solo está `CarData`; si añades otro `class_name`, pulsa "Scan Sources" (o reinicia el editor) antes de usarlo, o los scripts no resolverán el tipo.
- **`trait` es palabra reservada** en GDScript: no lo uses como nombre de variable.

---

## 💡 Próximos pasos sugeridos

1. **Añade tus sprites** en `assets/sprites/` (obstáculos, cinemática, coches)
2. **Textura de carretera**: `Road/Lane0-2` son `Sprite2D` sin textura, así que las líneas de carril no se ven todavía
3. **Control táctil en conducción**: añadir tap izquierda/derecha (o gestos) para móvil
4. **Crea recursos `CarData`** (`.tres`) para cada coche con sus atributos únicos
5. **Ajusta dificultad** probando en móvil
6. **Añade sonido/música** en `assets/audio/`
7. **Exporta a Android** (APK)

---

Hecho con ❤️ y Godot 4.7
