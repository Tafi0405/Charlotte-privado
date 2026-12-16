extends "res://papel.gd"
## Diario con hojas arrancadas: primero hay que juntarlas y ordenarlas.
## Una vez ordenadas se lee como cualquier otra hoja.

## Fragmentos en el orden correcto.
@export_multiline var fragmentos: Array[String] = []

var _elegidos: Array[int] = []
var _botones: Array[Button] = []

@onready var _panel: PanelContainer = $CanvasLayer/Ordenar
@onready var _titulo: Label = $CanvasLayer/Ordenar/Lista/Titulo


func _ready() -> void:
	super()
	_panel.hide()

	# Mostrarlos mezclados, nunca ya ordenados
	for i in [2, 0, 1]:
		var boton := Button.new()
		boton.custom_minimum_size = Vector2(600, 0)
		boton.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		boton.set_meta("posicion", i)
		boton.pressed.connect(_elegir.bind(boton))
		$CanvasLayer/Ordenar/Lista.add_child(boton)
		_botones.append(boton)


func interactuar(jugador: Node) -> void:
	var puzzle = get_tree().get_first_node_in_group("puzzle")

	if puzzle.hojas_ordenadas():
		super(jugador)
	elif puzzle.cantidad() < puzzle.total:
		puzzle.avisar("Al diario le arrancaron hojas. Tienen que estar por acá.")
	else:
		_jugador = jugador
		_jugador.bloquear(true)
		_reiniciar("¿En qué orden van las hojas?")
		_panel.show()
		_botones[0].grab_focus()
		set_process_input(true)


func _elegir(boton: Button) -> void:
	_elegidos.append(boton.get_meta("posicion"))
	boton.disabled = true
	boton.text = "%d.  %s" % [_elegidos.size(), fragmentos[boton.get_meta("posicion")]]

	if _elegidos.size() < fragmentos.size():
		for otro in _botones:
			if not otro.disabled:
				otro.grab_focus()
				break
		return

	if _elegidos == [0, 1, 2]:
		_panel.hide()
		PlayerData.encontrar(PlayerData.nombre_escena(self) + "#orden")
		super.interactuar(_jugador)
	else:
		_reiniciar("Así no tiene sentido. Probar otra vez.")
		_botones[0].grab_focus()


func _reiniciar(titulo: String) -> void:
	_titulo.text = titulo
	_elegidos.clear()
	for boton in _botones:
		boton.disabled = false
		boton.text = fragmentos[boton.get_meta("posicion")]


func _input(event: InputEvent) -> void:
	if not _panel.visible:
		super(event)
	elif event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_panel.hide()
		set_process_input(false)
		_jugador.bloquear(false)
