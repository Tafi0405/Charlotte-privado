extends CharacterBody2D

const DISTANCIA_INTERACCION := 150.0

@export_group("Movimiento")
@export var walk_speed: float = 350.0
@export var run_speed: float = 600.0
## Qué tan rápido llega a la velocidad máxima.
@export var aceleracion: float = 2800.0
## Qué tan rápido frena al soltar las teclas.
@export var frenado: float = 3600.0

## Mientras es true no camina ni interactúa (diálogos, hojas abiertas).
var bloqueado: bool = false

var objeto_equilibrio = null
var paginas_en_mano: Array = []

var _mirando: String = "Down"
var _muerta: bool = false

# Cosas con las que puede interactuar ahora: [nodo, texto del cartel]
var _cercanos: Array = []

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var aviso: Label = $Aviso


func _enter_tree() -> void:
	add_to_group("player")


func _ready() -> void:
	paginas_en_mano = PlayerData.paginas_en_mano.duplicate()

	# Esperar a que las puertas de la escena estén listas
	_ubicar_al_entrar.call_deferred()


# ==========================================
# APARICIÓN
# ==========================================

func _ubicar_al_entrar() -> void:
	var viene_de := PlayerData.escena_anterior
	PlayerData.escena_anterior = ""

	# 1. Si vino por una puerta, aparece al lado de esa misma puerta
	if viene_de != "":
		for salida in get_tree().get_nodes_in_group("salida"):
			if salida.lleva_a(viene_de) and salida.punto_aparicion() != null:
				teletransportar(salida.punto_aparicion().global_position)
				return

	# 2. Si no, en el último checkpoint de esta escena
	var escena := get_tree().current_scene
	if escena != null and PlayerData.hay_checkpoint_en(escena.scene_file_path):
		teletransportar(PlayerData.posicion_guardada)


func teletransportar(destino: Vector2) -> void:
	global_position = destino
	velocity = Vector2.ZERO

	# Que la cámara salte con ella en vez de cruzar todo el mapa
	var camara := get_viewport().get_camera_2d()
	if camara != null:
		camara.reset_smoothing()


# ==========================================
# MOVIMIENTO
# ==========================================

func _physics_process(delta: float) -> void:
	var direccion := Vector2.ZERO
	if not bloqueado and not _muerta:
		direccion = Input.get_vector("mover_izquierda", "mover_derecha", "mover_arriba", "mover_abajo")

	var corriendo := Input.is_action_pressed("correr")
	var velocidad_maxima := run_speed if corriendo else walk_speed
	var cambio := frenado if direccion == Vector2.ZERO else aceleracion

	velocity = velocity.move_toward(direccion * velocidad_maxima, cambio * delta)
	move_and_slide()

	_animar(direccion, corriendo)


func _animar(direccion: Vector2, corriendo: bool) -> void:
	if direccion == Vector2.ZERO:
		animated_sprite.speed_scale = 1.0
		animated_sprite.play("Idle" + _mirando)
		return

	# En diagonal exacta mantiene hacia dónde miraba, así no parpadea
	if absf(direccion.x) > absf(direccion.y) + 0.1:
		_mirando = "Right" if direccion.x > 0.0 else "Left"
	elif absf(direccion.y) > absf(direccion.x) + 0.1:
		_mirando = "Down" if direccion.y > 0.0 else "Up"
	elif not _mira_hacia(direccion):
		_mirando = "Right" if direccion.x > 0.0 else "Left"

	animated_sprite.speed_scale = 2.4 if corriendo else 1.5
	animated_sprite.play(_mirando)


func _mira_hacia(direccion: Vector2) -> bool:
	match _mirando:
		"Left": return direccion.x < 0.0
		"Right": return direccion.x > 0.0
		"Up": return direccion.y < 0.0
		_: return direccion.y > 0.0


# ==========================================
# INTERACCIÓN
# ==========================================

func _unhandled_input(event: InputEvent) -> void:
	if bloqueado or _muerta or not event.is_action_pressed("interactuar"):
		return

	get_viewport().set_input_as_handled()

	if not _cercanos.is_empty():
		# Si hay varias cosas juntas, la próxima vez le toca a otra
		var cercano: Array = _cercanos.pop_back()
		_cercanos.push_front(cercano)
		cercano[0].interactuar(self)
		_actualizar_aviso()
	elif objeto_equilibrio != null:
		objeto_equilibrio.soltar()
	elif not _usar_libro_o_pagina():
		_agarrar_objeto()


## Los objetos llaman a esto cuando Charlotte se acerca.
## El nodo tiene que tener una función interactuar(jugador).
func acercarse(nodo: Node, texto: String) -> void:
	alejarse(nodo)
	_cercanos.append([nodo, texto])
	_actualizar_aviso()


## Cambia el texto del cartel de algo que ya está cerca.
func cambiar_aviso(nodo: Node, texto: String) -> void:
	for cercano in _cercanos:
		if cercano[0] == nodo:
			cercano[1] = texto
	_actualizar_aviso()


func alejarse(nodo: Node) -> void:
	_cercanos = _cercanos.filter(func(cercano): return cercano[0] != nodo)
	_actualizar_aviso()


func bloquear(valor: bool) -> void:
	bloqueado = valor
	_actualizar_aviso()


func _actualizar_aviso() -> void:
	aviso.visible = not bloqueado and not _cercanos.is_empty()
	if not aviso.visible:
		return

	aviso.text = "%s  %s" % [Ajustes.nombre_tecla("interactuar"), _cercanos.back()[1]]

	# Mismo tamaño en pantalla sin importar el zoom de la cámara
	var escala := 1.0 / get_viewport().get_canvas_transform().get_scale().x
	aviso.reset_size()
	aviso.scale = Vector2.ONE * escala
	aviso.position = Vector2(-aviso.size.x * 0.5, -aviso.size.y) * escala + Vector2(0, -205)


func _mas_cercano(grupo: String) -> Node2D:
	var elegido: Node2D = null
	var menor := DISTANCIA_INTERACCION
	for nodo in get_tree().get_nodes_in_group(grupo):
		var distancia := global_position.distance_to(nodo.global_position)
		if distancia <= menor:
			menor = distancia
			elegido = nodo
	return elegido


func _usar_libro_o_pagina() -> bool:
	# 1. Si lleva páginas y está cerca del libro, las coloca
	if not paginas_en_mano.is_empty():
		var libro := _mas_cercano("libro")
		if libro != null and libro.colocar_paginas(self):
			return true

	# 2. Si hay una página cerca, la recoge
	var pagina := _mas_cercano("pagina")
	if pagina != null:
		pagina.recoger(self)
		return true

	return false


func _agarrar_objeto() -> void:
	var objeto := _mas_cercano("objeto_equilibrio")
	if objeto != null:
		objeto.agarrar(self)


# ==========================================
# MUERTE Y GUARDADO
# ==========================================

func morir(causa: String) -> void:
	if _muerta:
		return
	_muerta = true
	PlayerData.registrar_muerte(causa)
	Transicion.cambiar("res://GameOver.tscn")


func save_data() -> void:
	PlayerData.paginas_en_mano = paginas_en_mano.duplicate()
