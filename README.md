# Juego-Raul 🎮💕

Mini juego móvil inspirado en nuestra primera cita. Hecho con Godot 4.7.

## 🎯 Concepto

**2 minijuegos + cinemática** con **barra de vida compartida (5 corazones)**:

### 2️⃣ Minijuego: Conducción Vuelta (3 carriles)
- Barra de tiempo (60s) → ganar si llega a 0
- Cambio carril: ← → / A D
- Obstáculos:
  - 🚧 **Obra** (barrera ancha, bloquea carril entero)
  - 🐗 **Jabalí** (compacto, esquivable)
  - 🟠 **Conos** (pequeños, más frecuentes en niebla)
- **Niebla dinámica**: cada 8-15s, dura 3-6s, reduce visión → más difícil ver obstáculos
- Choque: -1♥

### 🍝 Cinemática: Los Macarrones
- Automática: llegada → abrazo → plato de macarrones → **+2♥** (máx 5)


### 1️⃣ Minijuego: El Aparcamiento (Ida)
- Estilo "Where's Waldo": descripción arriba → encontrar el coche correcto en grid 4x4
- 3 aciertos para ganar
- Fallo: -1♥, descripción nueva, coches se rebarajan

---

## 🗂 Estructura

```
juego-raul/
├── project.godot
├── scenes/
│   ├── main.tscn              # Controlador flujo
│   ├── parking/
│   │   ├── parking.tscn       # Minijuego 1
│   │   ├── parking.gd
│   │   ├── car.tscn           # Coche individual
│   │   └── car.gd
│   ├── cinematic/
│   │   ├── cinematic.tscn     # Macarrones
│   │   └── cinematic.gd
│   ├── driving/
│   │   ├── driving.tscn       # Minijuego 2
│   │   ├── driving.gd
│   │   ├── player_car.tscn
│   │   ├── player_car.gd
│   │   ├── obstacle.tscn
│   │   ├── obstacle.gd
│   │   ├── fog_overlay.tscn
│   │   ├── fog_overlay.gd
│   │   └── fog_shader.gdshader
│   └── game_over/
│       ├── game_over.tscn     # Victoria/Derrota
│       └── game_over.gd
├── scripts/
│   ├── global.gd              # Autoload: vidas, flujo, estado
│   ├── car_database.gd        # Datos coches + generador descripciones
│   └── placeholder_assets.gd  # Genera assets UI en runtime
└── assets/
    └── sprites/               # Tus pixel arts aquí
        ├── cars/
        ├── obstacles/
        ├── ui/
        └── cinematic/
```

---

## 🚀 Cómo ejecutar

1. Abre **Godot 4.7+**
2. Importa el proyecto (`project.godot`)
3. Pulsa **F5** (Play)

> Al iniciar, `PlaceholderAssets` genera automáticamente:
> - `assets/sprites/ui/heart_full.png`
> - `assets/sprites/ui/heart_empty.png`
> - `assets/sprites/ui/lane_active.png`
> - `assets/sprites/ui/lane_inactive.png`

---

## 🎨 Reemplazar placeholders por tu pixel art

### UI (corazones, indicadores)
```
assets/sprites/ui/
├── heart_full.png      # 64x64, corazón lleno
├── heart_empty.png     # 64x64, corazón vacío
├── lane_active.png     # 64x64, flecha carril activo
└── lane_inactive.png   # 64x64, flecha carril inactivo
```

### Coches (Minijuego 1)
```
assets/sprites/cars/
├── car_00.png  # rojo, sedan, antena
├── car_01.png  # azul, suv, llantas_deportivas
... (hasta 12+ variantes)
```
> Edita `scripts/car_database.gd` o crea Resource `.tres` para cada coche con sus atributos.

### Obstáculos (Minijuego 2)
```
assets/sprites/obstacles/
├── construction.png  # Barrera obra (ancha)
├── boar.png          # Jabalí
└── cone.png          # Conito
```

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
const GAME_DURATION: float = 60.0        # Segundos totales
const BASE_SCROLL_SPEED: float = 300.0   # Velocidad base
FOG_DURATION_RANGE = Vector2(3.0, 6.0)   # Duración niebla
FOG_COOLDOWN_RANGE = Vector2(8.0, 15.0)  # Entre nieblas
```

En `scenes/parking/parking.gd`:
```gdscript
const CARS_TO_WIN: int = 3  # Aciertos necesarios
```

En `scripts/global.gd`:
```gdscript
const MAX_HEARTS: int = 5
const HEAL_AMOUNT: int = 2  # Macarrones curan
```

---

## 🎮 Controles

| Acción | Teclado | Móvil |
|--------|---------|-------|
| Carril izquierda | ← / A | Tap lado izq |
| Carril derecha | → / D | Tap lado der |
| Avanzar diálogo | Click / Tap | Tap |
| Seleccionar coche | Click | Tap |

---

## 💡 Próximos pasos sugeridos

1. **Añade tus sprites** en `assets/sprites/`
2. **Crea recursos `CarData`** para cada coche con sus atributos únicos
3. **Ajusta dificultad** probando en móvil
4. **Añade sonido/música** en `assets/audio/`
5. **Pulsa F6** para exportar a Android (APK)

---

Hecho con ❤️ y Godot 4.7
