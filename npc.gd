extends StaticBody2D
## Uno de los niños. Dice sus líneas, deja elegir cómo tratarlo,
## guarda esa decisión para el final y vuelve al mapa.

const RUTA_DIALOGOS := "res://json/dialogos.json"
const MAPA := "res://mapa_mundo.tscn"

@export var npc_id: String = "sebastien" # Identificador en el JSON
@export var caja_dialogo_scene: PackedScene = preload("res://caja_dialogo.tscn")

## Altura a la que salen de la habitación.
@export var salida_y: float = 1230.0

## Audio opcional que dice al terminar la charla, mirando a Charlotte.
## Para sacarlo: vaciar este campo en sebastien.tscn.
@export var audio_final: AudioStream

var _dialogo: Dictionary = {}
var _caja: CanvasLayer
var _cara := "" # "Bien" cuando lo escucharon

@onready var dibujo: AnimatedSprite2D = $Dibujo


func _ready() -> void:
	var datos = JSON.parse_string(FileAccess.get_file_as_string(RUTA_DIALOGOS))
	if datos is Dictionary and datos.has(npc_id):
		_dialogo = datos[npc_id]
	else:
		push_error("No hay diálogos para '%s' en %s" % [npc_id, RUTA_DIALOGOS])

	_caja = caja_dialogo_scene.instantiate()
	add_child(_caja)

	$AreaInteraccion.body_entered.connect(_on_body_entered)
	$AreaInteraccion.body_exited.connect(_on_body_exited)


func interactuar(jugador: Node) -> void:
	if _dialogo.is_empty():
		return
	jugador.bloquear(true)

	# La última línea se muestra junto con las opciones
	var inicio: Array = _dialogo["inicio"]
	var opciones: Array = _dialogo["opciones"]
	await _caja.mostrar_lineas(inicio.slice(0, -1))
	var elegida: int = await _caja.preguntar(
		inicio.back(), opciones[0]["texto"], opciones[1]["texto"]
	)
	_caja.ocultar()

	if elegida == 0:
		jugador.bloquear(false)
		return

	var opcion: Dictionary = opciones[elegida - 1]
	PlayerData.rescatar(npc_id, opcion["resultado"])
	await _actuar(opcion["lineas"], jugador)
	await _decir_audio(jugador)
	await _salir_juntos(jugador, opcion["resultado"])
	Transicion.cambiar(MAPA)


## Recorre las líneas. Una línea con "accion" mueve a los personajes.
## Escape saltea los textos, pero no lo que hacen.
func _actuar(lineas: Array, jugador: Node) -> void:
	var saltear := false
	for linea in lineas:
		if linea.has("accion"):
			_caja.ocultar()
			await _hacer(linea["accion"], jugador)
		elif not saltear:
			saltear = not await _caja.mostrar_lineas([linea])
	_caja.ocultar()


func _hacer(accion: String, jugador: Node) -> void:
	# Se queda del lado en el que ya estaba
	var lado := 1.0 if jugador.global_position.x > global_position.x else -1.0
	match accion:
		"acercarse":
			await jugador.caminar_hasta(global_position + Vector2(115 * lado, 0))
			jugador.mirar("Left" if lado > 0.0 else "Right")
		"sentarse":
			await jugador.caminar_hasta(global_position + Vector2(115 * lado, 0))
			await _esperar(0.25)
			jugador.sentarse()
			# La habitación deja de encerrarlos
			get_tree().call_group("ambiente", "aliviar")
			await _esperar(0.7)
		"levantar_vista":
			# Alguien lo escucha: deja de mirar al piso
			dibujo.play("SentadoAtento")
			_cara = "Bien"
			await _esperar(0.5)
		"levantarse":
			jugador.levantarse()
			await _esperar(0.35)
			dibujo.play("Parado" + _cara)
			await _esperar(0.5)


## Se miran y suena el audio. E lo saltea.
func _decir_audio(jugador: Node) -> void:
	if audio_final == null:
		return
	var a_la_derecha: bool = jugador.global_position.x > global_position.x
	jugador.mirar("Left" if a_la_derecha else "Right")
	dibujo.play("Perfil" + _cara)
	dibujo.flip_h = a_la_derecha
	await _esperar(0.5)

	var voz := AudioStreamPlayer.new()
	voz.stream = audio_final
	voz.bus = &"SFX"
	add_child(voz)
	voz.play()

	# Se mueve apenas mientras habla
	var altura := dibujo.position.y
	var hablar := create_tween().set_loops()
	hablar.tween_property(dibujo, "position:y", altura - 4.0, 0.12)
	hablar.tween_property(dibujo, "position:y", altura, 0.12)

	while voz.playing or get_tree().paused:
		await get_tree().process_frame
		if Input.is_action_just_pressed("interactuar") and not get_tree().paused:
			break

	hablar.kill()
	dibujo.position.y = altura
	voz.queue_free()
	await _esperar(0.4)
	dibujo.flip_h = false


## Los dos caminan hasta la salida. Si lo escuchó van a la par;
## si lo sacó a la fuerza, ella va adelante y lo lleva apurado.
func _salir_juntos(jugador: Node, resultado: String) -> void:
	var juntos := resultado == "escuchado"
	var rapidez := 260.0 if juntos else 430.0
	var lado := 1.0 if jugador.global_position.x > global_position.x else -1.0
	var puerta := Vector2(global_position.x, salida_y)
	$CollisionShape2D.set_deferred("disabled", true)

	if not juntos:
		# Lo agarra del brazo y tira de él
		await jugador.caminar_hasta(global_position + Vector2(62 * lado, 75), rapidez)
	_caminar(puerta + Vector2(-50 * lado if juntos else 0.0, 0.0 if juntos else -75.0), rapidez)
	await jugador.caminar_hasta(puerta + Vector2(60 * lado, 0), rapidez)
	await _esperar(0.15)


func _caminar(destino: Vector2, rapidez: float) -> void:
	dibujo.speed_scale = rapidez / 260.0
	dibujo.play("Caminar" + _cara)
	var tween := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(self, "global_position", destino, global_position.distance_to(destino) / rapidez)


func _physics_process(_delta: float) -> void:
	if dibujo.animation.begins_with("Caminar"):
		z_index = 1000 + int(global_position.y + 55)


func _esperar(segundos: float) -> void:
	await get_tree().create_timer(segundos, false).timeout


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.acercarse(self, "Hablar")


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.alejarse(self)
