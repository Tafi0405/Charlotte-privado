extends Control
## Cinemática inicial. Para cambiar una escena alcanza con reemplazar su imagen
## en Assets/Cinematica o editar la lista "escenas" desde el editor.

const SIGUIENTE := "res://mapa_mundo.tscn"

@export var escenas: Array[Texture2D] = []
## Segundos que dura cada escena.
@export var duraciones: Array[float] = [4.5, 4.5, 4.5, 4.0, 10.0]

var _actual := -1
var _terminada := false
var _reloj: Tween = null
var _zumbido: AudioStreamPlayer = null

@onready var imagen: TextureRect = $Imagen
@onready var material_imagen: ShaderMaterial = imagen.material


func _ready() -> void:
	imagen.pivot_offset = imagen.size * 0.5
	$Ayuda.text = "%s  Seguir\nEsc  Saltear" % Ajustes.nombre_tecla("interactuar")
	create_tween().tween_property($Ayuda, "modulate:a", 0.0, 1.0).set_delay(5.0)
	_avanzar()


func _avanzar() -> void:
	if _terminada:
		return
	_actual += 1
	if _actual >= escenas.size():
		_terminar()
		return

	if _reloj != null:
		_reloj.kill()

	imagen.texture = escenas[_actual]
	imagen.modulate.a = 0.0
	imagen.scale = Vector2.ONE
	var duracion := duraciones[_actual]

	_reloj = create_tween().set_parallel()
	_reloj.tween_property(imagen, "modulate:a", 1.0, 0.5)
	_reloj.tween_property(imagen, "scale", Vector2.ONE * 1.05, duracion)

	# En la última se cierra la puerta, empieza el zumbido y todo se deforma
	if _actual == escenas.size() - 1:
		Sonido.tocar("portazo")
		_reloj.tween_callback(func(): _zumbido = Sonido.tocar("zumbido")).set_delay(duracion - 6.0)
		_reloj.tween_method(_deformar, 0.0, 1.0, 5.6).set_delay(duracion - 5.8)

	_reloj.chain().tween_callback(_avanzar)


func _deformar(valor: float) -> void:
	material_imagen.set_shader_parameter("locura", valor)


func _terminar() -> void:
	_terminada = true
	if _reloj != null:
		_reloj.kill()
	if _zumbido != null:
		_zumbido.stop()
	Transicion.cambiar(SIGUIENTE)


func _input(event: InputEvent) -> void:
	if _terminada:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_terminar()
	elif event.is_action_pressed("interactuar") or event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_avanzar()
