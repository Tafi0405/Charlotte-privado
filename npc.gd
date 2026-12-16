extends StaticBody2D

const RUTA_DIALOGOS := "res://json/dialogo_1.json"

@export var npc_id: String = "npc_1" # Identificador en el JSON
@export var caja_dialogo_scene: PackedScene = preload("res://caja_dialogo.tscn")

var _fases: Dictionary = {}
var _antidoto_entregado := false
var _caja: CanvasLayer


func _ready() -> void:
	var datos = JSON.parse_string(FileAccess.get_file_as_string(RUTA_DIALOGOS))
	if datos is Dictionary and datos.has(npc_id):
		_fases = datos[npc_id]
	else:
		push_error("No hay diálogos para '%s' en %s" % [npc_id, RUTA_DIALOGOS])

	_caja = caja_dialogo_scene.instantiate()
	add_child(_caja)

	$AreaInteraccion.body_entered.connect(_on_body_entered)
	$AreaInteraccion.body_exited.connect(_on_body_exited)


## Recorre las fases del JSON hasta llegar a un final o hasta que se saltee.
func interactuar(jugador: Node) -> void:
	jugador.bloquear(true)
	var fase := "fase_1"

	while _fases.has(fase):
		var datos: Dictionary = _fases[fase]

		if datos.get("es_final", false):
			_aplicar_efecto(datos.get("efecto", ""), jugador)
			await _caja.mostrar_texto(datos["texto"])
			break

		var opcion: int = await _caja.preguntar(
			datos["texto"], datos["opcion_1_texto"], datos["opcion_2_texto"]
		)
		if opcion == 0:
			break

		var clave := "opcion_%d_" % opcion
		if not await _caja.mostrar_texto(datos.get(clave + "respuesta", "Charlotte: ...")):
			break
		fase = datos[clave + "siguiente"]

	_caja.ocultar()
	jugador.bloquear(false)


func _aplicar_efecto(efecto: String, jugador: Node) -> void:
	if efecto == "antidoto" and not _antidoto_entregado:
		_antidoto_entregado = true
		jugador.add_toxicity(-50)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.acercarse(self, "Hablar")


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.alejarse(self)
