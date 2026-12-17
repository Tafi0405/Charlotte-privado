extends CharacterBody2D

const DISTANCIA_INTERACCION := 150.0
## Altura de los pies respecto del centro de Charlotte.
const PIES := 55.0
## Para que nada quede dibujado debajo del piso.
const CAPA_BASE := 1000
## Tamaño del dibujo y ritmo de los pasos al caminar.
const ESCALA := 0.6667
const RITMO := 1.6

@export_group("Movimiento")
@export var walk_speed: float = 430.0
@export var run_speed: float = 700.0
## Qué tan rápido llega a la velocidad máxima.
@export var aceleracion: float = 3600.0
## Qué tan rápido frena al soltar las teclas.
@export var frenado: float = 4800.0

## Mientras es true no camina ni interactúa (diálogos, hojas abiertas).
var bloqueado: bool = false

var objeto_equilibrio = null
var paginas_en_mano: Array = []

var _mirando: String = "Down"
var _aire: float = 0.0
var _muerta: bool = false
var _guiada: bool = false # La está moviendo una escena, no el jugador

# Cosas con las que puede interactuar ahora: [nodo, texto del cartel]
var _cercanos: Array = []

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var aviso: Label = $Aviso
@onready var _polvareda: CPUParticles2D = $Polvareda


func _enter_tree() -> void:
	add_to_group("player")


func _ready() -> void:
	paginas_en_mano = PlayerData.paginas_en_mano.duplicate()

	# Esperar a que las puertas de la escena estén listas
	_ubicar_al_entrar.call_deferred()

	animated_sprite.frame_changed.connect(_pisar)
	_ordenar_profundidad.call_deferred()


# ==========================================
# PROFUNDIDAD
# ==========================================

## Los muebles tapan a Charlotte si ella está detrás, y al revés.
func _ordenar_profundidad() -> void:
	var escena := get_tree().current_scene
	var muebles: Array[Node2D] = []

	for cuerpo in escena.find_children("*", "StaticBody2D", true, false):
		var forma := cuerpo.get_node_or_null("CollisionShape2D") as CollisionShape2D
		var dibujo: Node2D = cuerpo if cuerpo.is_in_group("npc") else cuerpo.get_parent()
		if forma == null or dibujo == escena or dibujo.is_in_group("salida"):
			continue
		var base := (forma.global_transform * forma.shape.get_rect()).end.y
		dibujo.z_as_relative = false
		dibujo.z_index = _capa(base)
		muebles.append(dibujo)

	# Los objetos sueltos que están apoyados en un mueble van encima de él
	for objeto in escena.find_children("*", "Sprite2D", true, false):
		if objeto.z_index != 0 or objeto.get_parent() in muebles:
			continue
		for mueble in muebles:
			if (
				mueble is Sprite2D
				and objeto.get_parent() == mueble.get_parent()
				and objeto.get_index() > mueble.get_index()
				and _rect(objeto).get_area() < _rect(mueble).get_area()
				and _rect(mueble).intersects(_rect(objeto))
			):
				objeto.z_as_relative = false
				objeto.z_index = maxi(objeto.z_index, mueble.z_index + 1)


func _rect(dibujo: Sprite2D) -> Rect2:
	return dibujo.global_transform * dibujo.get_rect()


func _capa(altura: float) -> int:
	return clampi(CAPA_BASE + int(altura), 1, 3999)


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
	reset_physics_interpolation() # Que no se vea deslizar hasta ahí

	# Que la cámara salte con ella en vez de cruzar todo el mapa
	var camara := get_viewport().get_camera_2d()
	if camara != null:
		camara.reset_smoothing()


# ==========================================
# MOVIMIENTO
# ==========================================

func _physics_process(delta: float) -> void:
	if _guiada:
		z_index = _capa(global_position.y + PIES)
		return

	var direccion := Vector2.ZERO
	if not bloqueado and not _muerta:
		direccion = Input.get_vector("mover_izquierda", "mover_derecha", "mover_arriba", "mover_abajo")

	var corriendo := Input.is_action_pressed("correr")
	var velocidad_maxima := run_speed if corriendo else walk_speed
	var cambio := frenado if direccion == Vector2.ZERO else aceleracion

	velocity = velocity.move_toward(direccion * velocidad_maxima, cambio * delta)
	var antes := global_position
	move_and_slide()
	var rapidez := global_position.distance_to(antes) / delta

	_animar(direccion, rapidez)
	_respirar(delta)
	_polvareda.emitting = corriendo and rapidez > walk_speed
	z_index = _capa(global_position.y + PIES)


func _animar(direccion: Vector2, rapidez: float) -> void:
	# Si empuja una pared se queda quieta en vez de caminar en el lugar
	if direccion == Vector2.ZERO or rapidez < 40.0:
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

	# Los pasos acompañan a la velocidad real
	animated_sprite.speed_scale = clampf(rapidez / walk_speed, 0.4, 2.0) * RITMO
	animated_sprite.play(_mirando)


# ==========================================
# ESCENAS (la mueve el juego)
# ==========================================

func caminar_hasta(destino: Vector2, rapidez: float = 300.0) -> void:
	_guiada = true
	velocity = Vector2.ZERO
	var camino := destino - global_position
	if absf(camino.x) > absf(camino.y):
		_mirando = "Right" if camino.x > 0.0 else "Left"
	else:
		_mirando = "Down" if camino.y > 0.0 else "Up"
	animated_sprite.speed_scale = RITMO * rapidez / walk_speed
	animated_sprite.play(_mirando)

	var tween := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(self, "global_position", destino, maxf(camino.length() / rapidez, 0.05))
	await tween.finished
	animated_sprite.play("Idle" + _mirando)


func sentarse() -> void:
	_guiada = true
	_mirando = "Down"
	animated_sprite.play("Sentada")


func levantarse() -> void:
	mirar("Down")


func mirar(hacia: String) -> void:
	_mirando = hacia
	animated_sprite.play("Idle" + hacia)


func _pisar() -> void:
	# Los pies apoyan en los cuadros 2 y 6
	var cuadro := animated_sprite.frame
	if cuadro in [2, 6] and not animated_sprite.animation.begins_with("Idle"):
		Sonido.tocar("paso1" if cuadro == 2 else "paso2", randf_range(0.92, 1.08))


## Sube y baja apenas cuando está quieta, sin despegar los pies del piso.
func _respirar(delta: float) -> void:
	_aire += delta
	var quieta := animated_sprite.animation.begins_with("Idle")
	var estiro := 1.0 + (sin(_aire * 2.6) * 0.012 if quieta else 0.0)
	animated_sprite.scale.y = ESCALA * estiro
	animated_sprite.position.y = PIES - 127.0 * estiro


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
	var estaba := aviso.visible
	aviso.visible = not bloqueado and not _cercanos.is_empty()
	if not aviso.visible:
		return

	aviso.text = "%s  %s" % [Ajustes.nombre_tecla("interactuar"), _cercanos.back()[1]]

	# Mismo tamaño en pantalla sin importar el zoom de la cámara
	var escala := 1.0 / get_viewport().get_canvas_transform().get_scale().x
	aviso.reset_size()
	aviso.scale = Vector2.ONE * escala
	if not estaba:
		aviso.modulate.a = 0.0
		create_tween().tween_property(aviso, "modulate:a", 1.0, 0.15)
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
