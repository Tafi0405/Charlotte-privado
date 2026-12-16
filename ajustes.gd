extends Node
## Autoload "Ajustes": volumen, pantalla completa y controles.
## Se carga al abrir el juego, así la configuración vale desde el menú.

const RUTA_CONFIG := "user://config.cfg"

const ACCIONES: Array[String] = [
	"mover_arriba", "mover_abajo", "mover_izquierda", "mover_derecha",
	"interactuar", "correr",
]


func _ready() -> void:
	cargar()


func volumen(bus: String) -> float:
	return db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index(bus)))


func cambiar_volumen(bus: String, valor: float) -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(bus), linear_to_db(maxf(valor, 0.0001)))


func pantalla_completa() -> bool:
	var modo := DisplayServer.window_get_mode()
	return modo == DisplayServer.WINDOW_MODE_FULLSCREEN or modo == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN


func cambiar_pantalla_completa(activada: bool) -> void:
	DisplayServer.window_set_mode(
		DisplayServer.WINDOW_MODE_FULLSCREEN if activada else DisplayServer.WINDOW_MODE_WINDOWED
	)


# ==========================================
# CONTROLES
# ==========================================

## Devuelve la primera tecla asignada a una acción (ignora el joystick).
func tecla_de(accion: String) -> InputEventKey:
	for evento in InputMap.action_get_events(accion):
		if evento is InputEventKey:
			return evento
	return null


func nombre_tecla(accion: String) -> String:
	var tecla := tecla_de(accion)
	if tecla == null:
		return "Sin tecla"
	if tecla.physical_keycode != 0:
		return OS.get_keycode_string(tecla.physical_keycode)
	return OS.get_keycode_string(tecla.keycode)


## Cambia la tecla de una acción sin tocar los botones del joystick.
func asignar_tecla(accion: String, tecla: InputEventKey) -> void:
	for evento in InputMap.action_get_events(accion):
		if evento is InputEventKey:
			InputMap.action_erase_event(accion, evento)
	InputMap.action_add_event(accion, tecla)


## Devuelve qué acción ya usa esa tecla, o "" si está libre.
func accion_que_usa(tecla: InputEventKey, excepto: String) -> String:
	for accion in ACCIONES:
		if accion != excepto and InputMap.event_is_action(tecla, accion):
			return accion
	return ""


# ==========================================
# GUARDAR Y CARGAR
# ==========================================

func guardar() -> void:
	var config := ConfigFile.new()
	config.load(RUTA_CONFIG) # Conserva las teclas cambiadas antes

	config.set_value("audio", "musica", volumen("Musica"))
	config.set_value("audio", "sfx", volumen("SFX"))
	config.set_value("video", "fullscreen", pantalla_completa())
	config.save(RUTA_CONFIG)


func guardar_tecla(accion: String) -> void:
	var config := ConfigFile.new()
	config.load(RUTA_CONFIG)
	config.set_value("controles", accion, tecla_de(accion))
	config.save(RUTA_CONFIG)


func cargar() -> void:
	var config := ConfigFile.new()
	if config.load(RUTA_CONFIG) != OK:
		return

	cambiar_volumen("Musica", config.get_value("audio", "musica", 1.0))
	cambiar_volumen("SFX", config.get_value("audio", "sfx", 1.0))
	cambiar_pantalla_completa(config.get_value("video", "fullscreen", true))

	for accion in ACCIONES:
		if not config.has_section_key("controles", accion):
			continue
		var tecla = config.get_value("controles", accion)
		if tecla is InputEventKey:
			asignar_tecla(accion, tecla)
