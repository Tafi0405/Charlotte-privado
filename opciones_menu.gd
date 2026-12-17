extends Control

var _accion_a_remapear: String = ""

@onready var _caja: Control = $PanelContainer/VBoxContainer
@onready var _controles: GridContainer = $PanelContainer/VBoxContainer/GridContainer
@onready var _botones: Dictionary = {
	"mover_arriba": _controles.get_node("BotonRebindArriba"),
	"mover_abajo": _controles.get_node("BotonRebindAbajo"),
	"mover_izquierda": _controles.get_node("BotonRebindIzquierda"),
	"mover_derecha": _controles.get_node("BotonRebindDerecha"),
	"interactuar": _controles.get_node("BotonRebindInteractuar"),
	"correr": _controles.get_node("BotonRebindCorrer"),
}


func _ready() -> void:
	_preparar_volumen(_caja.get_node("HSliderMusica"), "Musica")
	_preparar_volumen(_caja.get_node("HSliderSFX"), "SFX")

	_preparar_pantalla()

	for accion in _botones:
		_botones[accion].pressed.connect(_iniciar_remapeo.bind(accion))
	_actualizar_botones()

	_caja.get_node("BotonCerrar").pressed.connect(_on_cerrar_pressed)
	_caja.get_node("BotonCerrar").grab_focus()


func _preparar_pantalla() -> void:
	var completa: CheckBox = _caja.get_node("Pantalla/CheckBoxFullscreen")
	var lista: OptionButton = _caja.get_node("Pantalla/Tamanio")

	for tamanio in Ajustes.tamanios_disponibles():
		lista.add_item("%d x %d" % [tamanio.x, tamanio.y])
		lista.set_item_metadata(-1, tamanio)
		if tamanio == Ajustes.tamanio_ventana:
			lista.select(lista.item_count - 1)
	lista.item_selected.connect(func(i): Ajustes.cambiar_tamanio(lista.get_item_metadata(i)))

	completa.set_pressed_no_signal(Ajustes.pantalla_completa())
	lista.disabled = completa.button_pressed # En pantalla completa no se usa
	completa.toggled.connect(func(activada):
		lista.disabled = activada
		Ajustes.cambiar_pantalla_completa(activada))


func _preparar_volumen(slider: HSlider, bus: String) -> void:
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.01
	slider.value = Ajustes.volumen(bus)
	slider.value_changed.connect(func(valor): Ajustes.cambiar_volumen(bus, valor))


func _iniciar_remapeo(accion: String) -> void:
	_actualizar_botones()
	_accion_a_remapear = accion
	_botones[accion].text = "Tecla..."


func _input(event: InputEvent) -> void:
	if _accion_a_remapear == "" or not (event is InputEventKey and event.is_pressed()):
		return

	get_viewport().set_input_as_handled()

	# Escape cancela el cambio
	if event.physical_keycode != KEY_ESCAPE and event.keycode != KEY_ESCAPE:
		if Ajustes.accion_que_usa(event, _accion_a_remapear) != "":
			_botones[_accion_a_remapear].text = "¡En uso!"
			return
		Ajustes.asignar_tecla(_accion_a_remapear, event)
		Ajustes.guardar_tecla(_accion_a_remapear)

	_accion_a_remapear = ""
	_actualizar_botones()


func _actualizar_botones() -> void:
	for accion in _botones:
		_botones[accion].text = Ajustes.nombre_tecla(accion)


func _on_cerrar_pressed() -> void:
	# Se guarda una sola vez al salir, no en cada movimiento del volumen
	Ajustes.guardar()
	Transicion.cambiar("res://Menu_principal.tscn")
