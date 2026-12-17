extends Area2D
## Hoja que se puede leer: dibujos y páginas del diario.
## Todas las escenas area_diario_* y area_dibujo_* usan este script.

@export var texto_aviso: String = "Leer"
## Si es true, verla cuenta para el puzzle de la habitación.
@export var es_pieza: bool = false

var _jugador: Node = null

@onready var dibujo_grande: TextureRect = $CanvasLayer/TextureRect


func _ready() -> void:
	dibujo_grande.visible = false
	set_process_input(false)
	_poner_sombra()

	# Ocupar toda la pantalla, sin deformar la hoja
	dibujo_grande.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 12)
	dibujo_grande.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	dibujo_grande.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

	# Oscurecer lo que queda atrás
	var fondo := ColorRect.new()
	fondo.color = Color(0, 0, 0, 0.7)
	fondo.show_behind_parent = true
	dibujo_grande.add_child(fondo)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, -12)


func interactuar(jugador: Node) -> void:
	_jugador = jugador
	_jugador.bloquear(true)
	Sonido.tocar("papel")
	dibujo_grande.visible = true
	set_process_input(true)
	if es_pieza:
		PlayerData.encontrar(PlayerData.id_pieza(self))


# Solo escucha mientras la hoja está abierta
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("interactuar") or event.is_action_pressed("ui_cancel") or event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		dibujo_grande.visible = false
		set_process_input(false)
		_jugador.bloquear(false)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.acercarse(self, texto_aviso)


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.alejarse(self)


func _poner_sombra() -> void:
	var sombra := Sprite2D.new()
	sombra.texture = $Sprite2D.texture
	sombra.modulate = Color(0, 0, 0, 0.35)
	sombra.show_behind_parent = true
	sombra.position = Vector2(5, 6) / $Sprite2D.scale
	$Sprite2D.add_child(sombra)
