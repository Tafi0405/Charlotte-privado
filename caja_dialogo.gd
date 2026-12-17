extends CanvasLayer
## Caja de diálogo.
## E o Enter: completa el texto / sigue.  1 y 2: elegir opción.  Escape: saltear.

signal _escrito
signal _respondido(opcion: int)

enum Estado { OCULTA, ESCRIBIENDO, ESPERANDO, ELIGIENDO }

## Segundos por letra.
@export var velocidad_escritura: float = 0.03

var _estado := Estado.OCULTA
var _salteado := false
var _tween: Tween = null

@onready var panel: Panel = $PanelDialogo
@onready var nombre_label: Label = $PanelDialogo/Nombre
@onready var texto_label: RichTextLabel = $PanelDialogo/TextoDialogo
@onready var continuar_label: Label = $PanelDialogo/Continuar
@onready var opciones: HBoxContainer = $PanelDialogo/OpcionesContainer
@onready var boton1: Button = $PanelDialogo/OpcionesContainer/BotonOpcion1
@onready var boton2: Button = $PanelDialogo/OpcionesContainer/BotonOpcion2


func _ready() -> void:
	ocultar()
	boton1.pressed.connect(_elegir.bind(1))
	boton2.pressed.connect(_elegir.bind(2))


## Muestra varias líneas seguidas: [{"quien": ..., "texto": ...}, ...]
## Devuelve false si el jugador las salteó con Escape.
func mostrar_lineas(lineas: Array) -> bool:
	for linea in lineas:
		nombre_label.text = linea["quien"]
		if not await mostrar_texto(linea["texto"]):
			return false
	return true


## Muestra un texto y espera a que el jugador siga. Devuelve false si lo salteó.
func mostrar_texto(texto: String) -> bool:
	await _escribir(texto)
	if not _salteado:
		_estado = Estado.ESPERANDO
		continuar_label.text = Ajustes.nombre_tecla("interactuar") + " ▸"
		continuar_label.show()
		await _respondido
	return not _salteado


## Muestra una pregunta. Devuelve 1 o 2, o 0 si la salteó.
func preguntar(linea: Dictionary, opcion1: String, opcion2: String) -> int:
	boton1.text = "1. " + opcion1
	boton2.text = "2. " + opcion2

	nombre_label.text = linea["quien"]
	await _escribir(linea["texto"])
	if _salteado:
		return 0

	_estado = Estado.ELIGIENDO
	opciones.show()
	boton1.grab_focus()
	return await _respondido


func ocultar() -> void:
	_estado = Estado.OCULTA
	panel.hide()


func _escribir(texto: String) -> void:
	_estado = Estado.ESCRIBIENDO
	_salteado = false
	panel.show()
	opciones.hide()
	continuar_label.hide()

	texto_label.text = texto
	texto_label.visible_ratio = 0.0
	_tween = create_tween()
	_tween.tween_property(texto_label, "visible_ratio", 1.0, texto.length() * velocidad_escritura)
	_tween.finished.connect(_escrito.emit)
	_sonar_letras()
	await _escrito


func _sonar_letras() -> void:
	# Cada personaje tiene un tono de voz distinto
	var tono := 0.8 + (hash(nombre_label.text) % 5) * 0.15
	while _estado == Estado.ESCRIBIENDO and is_inside_tree():
		Sonido.tocar("letra", tono * randf_range(0.95, 1.05))
		await get_tree().create_timer(0.07).timeout


func _elegir(opcion: int) -> void:
	if _estado == Estado.ELIGIENDO:
		_estado = Estado.OCULTA # Evita elegir dos veces
		_respondido.emit(opcion)


func _input(event: InputEvent) -> void:
	if _estado == Estado.OCULTA:
		return

	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_saltear()
		return

	var avanzar := event.is_action_pressed("interactuar") or event.is_action_pressed("ui_accept")

	match _estado:
		Estado.ESCRIBIENDO:
			if avanzar:
				get_viewport().set_input_as_handled()
				_tween.kill()
				texto_label.visible_ratio = 1.0
				_escrito.emit()

		Estado.ESPERANDO:
			if avanzar:
				get_viewport().set_input_as_handled()
				_respondido.emit(0)

		Estado.ELIGIENDO:
			if event is InputEventKey and event.pressed and not event.echo:
				if event.keycode in [KEY_1, KEY_KP_1]:
					get_viewport().set_input_as_handled()
					_elegir(1)
				elif event.keycode in [KEY_2, KEY_KP_2]:
					get_viewport().set_input_as_handled()
					_elegir(2)


func _saltear() -> void:
	var estaba_escribiendo := _estado == Estado.ESCRIBIENDO
	_salteado = true
	_estado = Estado.OCULTA
	_tween.kill()
	if estaba_escribiendo:
		_escrito.emit()
	else:
		_respondido.emit(0)
