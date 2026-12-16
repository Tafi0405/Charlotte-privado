extends Node
## Autoload "PlayerData": estado de Charlotte que se conserva entre escenas.

const RUTA_PROGRESO := "user://progreso.json"
const SALUD_MAXIMA := 100

var health: int = SALUD_MAXIMA
var toxicity: float = 0.0

var nivel_1_completado: bool = false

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


func hay_checkpoint_en(ruta_escena: String) -> bool:
	return escena_guardada != "" and escena_guardada == ruta_escena


# ==========================================
# CHECKPOINT Y MUERTE
# ==========================================

func guardar_checkpoint(jugador: Node) -> void:
	jugador.save_data()
	posicion_guardada = jugador.global_position
	escena_guardada = get_tree().current_scene.scene_file_path
	guardar_progreso()


func registrar_muerte(causa: String) -> void:
	causa_muerte = causa
	escena_muerte = get_tree().current_scene.scene_file_path
	health = SALUD_MAXIMA
	toxicity = 0.0
	guardar_progreso()


# ==========================================
# GUARDAR Y CARGAR PROGRESO
# ==========================================

func guardar_progreso() -> void:
	var archivo := FileAccess.open(RUTA_PROGRESO, FileAccess.WRITE)

	if archivo == null:
		push_error("No se pudo guardar el progreso.")
		return

	archivo.store_string(JSON.stringify({
		"nivel_1_completado": nivel_1_completado,
		"health": health,
		"toxicity": toxicity,
		"posicion_x": posicion_guardada.x,
		"posicion_y": posicion_guardada.y,
		"escena": escena_guardada,
		"paginas_en_mano": paginas_en_mano,
		"paginas_colocadas": paginas_colocadas,
	}))


func cargar_progreso() -> void:
	if not FileAccess.file_exists(RUTA_PROGRESO):
		return

	var datos = JSON.parse_string(FileAccess.get_file_as_string(RUTA_PROGRESO))

	if not datos is Dictionary:
		push_error("El archivo de progreso está dañado.")
		return

	nivel_1_completado = datos.get("nivel_1_completado", false)

	# Una partida guardada nunca puede empezar con Charlotte muerta
	health = clampi(int(datos.get("health", SALUD_MAXIMA)), 1, SALUD_MAXIMA)
	toxicity = float(datos.get("toxicity", 0.0))

	posicion_guardada = Vector2(
		float(datos.get("posicion_x", 0.0)),
		float(datos.get("posicion_y", 0.0))
	)
	escena_guardada = datos.get("escena", "")

	paginas_en_mano = datos.get("paginas_en_mano", [])
	paginas_colocadas = datos.get("paginas_colocadas", [])
