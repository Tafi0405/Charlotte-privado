extends Node
## Autoload "Ajustes": volumen, pantalla completa y controles.
## Se carga al abrir el juego, así la configuración vale desde el menú.

const RUTA_CONFIG := "user://config.cfg"

const ACCIONES: Array[String] = [
	"mover_arriba", "mover_abajo", "mover_izquierda", "mover_derecha",
	"interactuar", "correr",
]


const TAMANIOS: Array[Vector2i] = [
	Vector2i(1024, 576), Vector2i(1280, 720), Vector2i(1366, 768),
	Vector2i(1600, 900), Vector2i(1920, 1080), Vector2i(2560, 1440),
	Vector2i(3840, 2160),
]

## Tamaño elegido para cuando no está en pantalla completa.
var tamanio_ventana := Vector2i.ZERO


func _ready() -> void:
	tamanio_ventana = _tamanio_recomendado()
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
	if not activada:
		_aplicar_tamanio()


# ==========================================
# TAMAÑO DE LA VENTANA
# ==========================================

## Solo los tamaños que entran en el monitor del jugador.
func tamanios_disponibles() -> Array[Vector2i]:
	var pantalla := DisplayServer.screen_get_size()
	var lista: Array[Vector2i] = []
	for tamanio in TAMANIOS:
		if tamanio.x <= pantalla.x and tamanio.y <= pantalla.y:
			lista.append(tamanio)
	if lista.is_empty():
		lista.append(TAMANIOS[0])
	return lista


func cambiar_tamanio(tamanio: Vector2i) -> void:
	tamanio_ventana = tamanio
	if not pantalla_completa():
		_aplicar_tamanio()


func _tamanio_recomendado() -> Vector2i:
	# El más grande que deja ver algo de escritorio alrededor
	var elegido := tamanios_disponibles()[0]
	for tamanio in tamanios_disponibles():
		if tamanio.x <= DisplayServer.screen_get_size().x * 0.85:
			elegido = tamanio
	return elegido


func _aplicar_tamanio() -> void:
	# Esperar a que el sistema termine de salir de pantalla completa
	await get_tree().process_frame
	await get_tree().process_frame
	if pantalla_completa():
		return
	DisplayServer.window_set_size(tamanio_ventana)

	# Centrada, pero sin que la barra del título quede fuera de la pantalla
	var zona := DisplayServer.screen_get_usable_rect()
	var lugar := zona.position + (zona.size - tamanio_ventana) / 2
	var barra := DisplayServer.window_get_position().y - DisplayServer.window_get_position_with_decorations().y
	DisplayServer.window_set_position(Vector2i(maxi(lugar.x, zona.position.x), maxi(lugar.y, zona.position.y + barra)))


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
	config.set_value("video", "tamanio", tamanio_ventana)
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
	var tamanio = config.get_value("video", "tamanio", tamanio_ventana)
	if tamanio in tamanios_disponibles():
		tamanio_ventana = tamanio
	cambiar_pantalla_completa(config.get_value("video", "fullscreen", true))

	for accion in ACCIONES:
		if not config.has_section_key("controles", accion):
			continue
		var tecla = config.get_value("controles", accion)
		if tecla is InputEventKey:
			asignar_tecla(accion, tecla)
