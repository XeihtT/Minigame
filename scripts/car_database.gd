extends Resource

# ===================== BASE DE DATOS DE COCHES =====================

class_name CarData

@export var car_id: String
@export var display_name: String
@export var sprite: Texture2D
@export var color: String
@export var type: String
@export var distinctive: Array[String] = []


## --- Base de datos predefinida ---
static var all_cars: Array = []


func _init(id: String = "", display: String = "", col: String = "", typ: String = "", dist: Array[String] = []) -> void:
	car_id = id
	display_name = display
	color = col
	type = typ
	distinctive = dist
	all_cars.append(self)


## --- Generador de descripciones únicas ---
func generate_description() -> String:
	var description: String = "Es un coche %s" % color

	match type:
		"sedan": description += ", tipo berlina"
		"suv": description += ", un SUV"
		"compacto": description += ", compacto"
		"deportivo": description += ", deportivo"
		"familiar": description += ", familiar"

	if distinctive.size() > 0:
		var chosen_trait: String = distinctive.pick_random()
		match chosen_trait:
			"antena": description += ", con antena larga"
			"llantas_deportivas": description += ", con llantas deportivas"
			"pegatina": description += ", con una pegatina en la luna trasera"
			"techo_solar": description += ", con techo solar"
			"abolladura": description += ", con una abolladura en la puerta"

	return description + "."


## --- Utilidades ---
static func get_random_cars(count: int, exclude: CarData = null) -> Array:
	var pool: Array = all_cars.duplicate()
	if exclude != null:
		pool.erase(exclude)
	pool.shuffle()
	return pool.slice(0, mini(count, pool.size()))


static func get_car_by_id(id: String) -> CarData:
	for car: CarData in all_cars:
		if car.car_id == id:
			return car
	return null
