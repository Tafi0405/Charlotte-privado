extends CanvasLayer
## Autoload "Transicion": cambia de escena con un fundido a negro.
## Uso: Transicion.cambiar("res://Pasillo.tscn")

const DURACION := 0.25

var en_curso := false
var _fondo := ColorRect.new()


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_fondo.color = Color.BLACK
	_fondo.modulate.a = 0.0
	_fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_fondo)


func cambiar(ruta: String) -> void:
	# Evita cambiar dos veces si se tocan dos zonas a la vez
	if en_curso:
		return
	en_curso = true

	await _fundir(1.0)
	get_tree().paused = false

	var error := get_tree().change_scene_to_file(ruta)
	if error != OK:
		push_error("No se pudo abrir la escena: " + ruta)

	# Esperar a que la escena nueva esté lista antes de mostrarla
	await get_tree().process_frame
	await get_tree().process_frame
	en_curso = false
	_fundir(0.0)


func _fundir(opacidad: float) -> void:
	var tween := create_tween()
	tween.tween_property(_fondo, "modulate:a", opacidad, DURACION)
	await tween.finished
