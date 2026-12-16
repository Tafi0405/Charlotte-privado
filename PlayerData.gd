extends Node
## Autoload "PlayerData": el progreso de la partida.

signal pieza_encontrada

const RUTA_PROGRESO := "user://progreso.json"

## Cómo rescató a cada niño: {"sebastien": "escuchado" o "apurado"}
var ninos: Dictionary = {}

## Piezas de puzzles ya encontradas, por ejemplo "b_room/AreaDibujo2"
var encontrados: Array = []

var intro_vista: bool = false

# Datos del checkpoint
var posicion_guardada: Vector2 = Vector2.ZERO
var escena_guardada: String = ""

# Estado de páginas y libro
var paginas_en_mano: Array = []
var paginas_colocadas: Array = []

# Escena de la que viene Charlotte, para aparecer al lado de esa puerta
var escena_anterior: String = ""

# Datos para la pantalla de Game Over
var causa_muerte: String = ""
var escena_muerte: String = ""


func _ready() -> void:
	cargar_progreso()


func hay_partida() -> bool:
	return FileAccess.file_exists(RUTA_PROGRESO)


func nueva_partida() -> void:
	_aplicar({})
	guardar_progreso()


# ==========================================
# PUZZLES Y NIÑOS
# ==========================================

func nombre_escena(nodo: Node) -> String:
	return nodo.get_tree().current_scene.scene_file_path.get_file().get_basename()


func id_pieza(nodo: Node) -> String:
	return nombre_escena(nodo) + "/" + nodo.name


func encontrar(id: String) -> void:
	if encontrados.has(id):
		return
	encontrados.append(id)
	guardar_progreso()
	pieza_encontrada.emit()


func rescatar(nino: String, resultado: String) -> void:
	ninos[nino] = resultado
	guardar_progreso()


## Para volver a jugar un nivel ya terminado.
func reiniciar_escenas(escenas: Array) -> void:
	encontrados = encontrados.filter(func(id): return not id.get_slice("/", 0).get_slice("#", 0) in escenas)
	guardar_progreso()


# ==========================================
# CHECKPOINT Y MUERTE
# ==========================================

func hay_checkpoint_en(ruta_escena: String) -> bool:
	return escena_guardada != "" and escena_guardada == ruta_escena


func guardar_checkpoint(jugador: Node) -> void:
	jugador.save_data()
	posicion_guardada = jugador.global_position
	escena_guardada = get_tree().current_scene.scene_file_path
	guardar_progreso()


func registrar_muerte(causa: String) -> void:
	causa_muerte = causa
	escena_muerte = get_tree().current_scene.scene_file_path


# ==========================================
# GUARDAR Y CARGAR
# ==========================================

func guardar_progreso() -> void:
	var archivo := FileAccess.open(RUTA_PROGRESO, FileAccess.WRITE)

	if archivo == null:
		push_error("No se pudo guardar el progreso.")
		return

	archivo.store_string(JSON.stringify({
		"ninos": ninos,
		"encontrados": encontrados,
		"intro_vista": intro_vista,
		"posicion_x": posicion_guardada.x,
		"posicion_y": posicion_guardada.y,
		"escena": escena_guardada,
		"paginas_en_mano": paginas_en_mano,
		"paginas_colocadas": paginas_colocadas,
	}))


func cargar_progreso() -> void:
	if not hay_partida():
		return

	var datos = JSON.parse_string(FileAccess.get_file_as_string(RUTA_PROGRESO))
	if datos is Dictionary:
		_aplicar(datos)
	else:
		push_error("El archivo de progreso está dañado.")


func _aplicar(datos: Dictionary) -> void:
	ninos = datos.get("ninos", {})
	encontrados = datos.get("encontrados", [])
	intro_vista = datos.get("intro_vista", false)
	posicion_guardada = Vector2(
		float(datos.get("posicion_x", 0.0)),
		float(datos.get("posicion_y", 0.0))
	)
	escena_guardada = datos.get("escena", "")
	paginas_en_mano = datos.get("paginas_en_mano", [])
	paginas_colocadas = datos.get("paginas_colocadas", [])
	escena_anterior = ""
