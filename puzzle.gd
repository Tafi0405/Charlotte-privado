extends CanvasLayer
## Puzzle de una habitación: mantiene la puerta cerrada hasta juntar todas
## las piezas (y hasta ordenar las hojas, si la habitación lo pide).

@export var nombre_piezas: String = "Dibujos"
@export var total: int = 3
@export var hay_que_ordenar: bool = false
@export var puerta: Area2D

@onready var contador: Label = $Contador
@onready var mensaje: Label = $Mensaje

var _tween: Tween = null


func _ready() -> void:
	add_to_group("puzzle")
	mensaje.modulate.a = 0.0
	PlayerData.pieza_encontrada.connect(_actualizar)
	_actualizar()


func cantidad() -> int:
	var prefijo := PlayerData.nombre_escena(self) + "/"
	return PlayerData.encontrados.filter(func(id): return id.begins_with(prefijo)).size()


func resuelto() -> bool:
	return cantidad() >= total and (not hay_que_ordenar or hojas_ordenadas())


func hojas_ordenadas() -> bool:
	return PlayerData.encontrados.has(PlayerData.nombre_escena(self) + "#orden")


func _actualizar() -> void:
	contador.text = "%s  %d/%d" % [nombre_piezas, mini(cantidad(), total), total]

	var estaba_cerrada: bool = puerta.bloqueada
	puerta.bloquear(not resuelto())

	if resuelto() and estaba_cerrada:
		Sonido.tocar("puerta_abre")
		avisar("La puerta se abrió")
	elif hay_que_ordenar and cantidad() >= total and not resuelto():
		avisar("Están todas las hojas. Falta ordenarlas en el diario.")


func avisar_puerta_cerrada() -> void:
	if hay_que_ordenar and cantidad() >= total:
		avisar("La puerta no se abre. Falta ordenar las hojas del diario.")
	else:
		avisar("La puerta no se abre. %s: %d de %d" % [nombre_piezas, cantidad(), total])


## Muestra en grande el objeto que se acaba de encontrar.
func mostrar_objeto(imagen: Texture2D, nombre: String) -> void:
	$Objeto/Lista/Imagen.texture = imagen
	$Objeto/Lista/Nombre.text = nombre
	$Objeto.modulate.a = 0.0
	$Objeto.show()
	var tween := create_tween()
	tween.tween_property($Objeto, "modulate:a", 1.0, 0.25)
	tween.tween_property($Objeto, "modulate:a", 0.0, 0.5).set_delay(1.8)
	tween.tween_callback($Objeto.hide)


func avisar(texto: String) -> void:
	mensaje.text = texto
	if _tween != null:
		_tween.kill()
	mensaje.modulate.a = 1.0
	_tween = create_tween()
	_tween.tween_property(mensaje, "modulate:a", 0.0, 0.6).set_delay(2.5)
