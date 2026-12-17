extends StaticBody2D
## Uno de los niños. Dice sus líneas, deja elegir cómo tratarlo,
## guarda esa decisión para el final y vuelve al mapa.

const RUTA_DIALOGOS := "res://json/dialogos.json"
const MAPA := "res://mapa_mundo.tscn"

@export var npc_id: String = "sebastien" # Identificador en el JSON
@export var caja_dialogo_scene: PackedScene = preload("res://caja_dialogo.tscn")

var _dialogo: Dictionary = {}
var _caja: CanvasLayer


func _ready() -> void:
	var datos = JSON.parse_string(FileAccess.get_file_as_string(RUTA_DIALOGOS))
	if datos is Dictionary and datos.has(npc_id):
		_dialogo = datos[npc_id]
	else:
		push_error("No hay diálogos para '%s' en %s" % [npc_id, RUTA_DIALOGOS])

	_caja = caja_dialogo_scene.instantiate()
	add_child(_caja)

	$AreaInteraccion.body_entered.connect(_on_body_entered)
	$AreaInteraccion.body_exited.connect(_on_body_exited)


func interactuar(jugador: Node) -> void:
	if _dialogo.is_empty():
		return
	jugador.bloquear(true)

	# Escape saltea las líneas, pero la decisión siempre la toma el jugador
	await _caja.mostrar_lineas(_dialogo["inicio"])
	var opciones: Array = _dialogo["opciones"]
	var elegida: int = await _caja.preguntar(
		_dialogo["inicio"].back()["texto"], opciones[0]["texto"], opciones[1]["texto"]
	)

	if elegida == 0:
		_caja.ocultar()
		jugador.bloquear(false)
		return

	var opcion: Dictionary = opciones[elegida - 1]
	PlayerData.rescatar(npc_id, opcion["resultado"])
	# Si lo escucha, la habitación deja de encerrarlos
	if opcion["resultado"] == "escuchado":
		get_tree().call_group("ambiente", "aliviar")
	await _caja.mostrar_lineas(opcion["lineas"])
	_caja.ocultar()
	Transicion.cambiar(MAPA)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.acercarse(self, "Hablar")


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.alejarse(self)
