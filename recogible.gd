extends Sprite2D
## Objeto que se junta para resolver el puzzle de la habitación.
## Se puede poner en cualquier Sprite2D: crea solo su zona de interacción.

@export var texto_aviso: String = "Recoger"
## Nombre que se muestra al encontrarlo. Vacío: no se muestra.
@export var nombre: String = ""
## Hasta qué distancia se alcanza.
@export var radio: float = 62.0
## Corre la zona, para objetos apoyados arriba de un mueble.
@export var desvio: Vector2 = Vector2.ZERO


func _ready() -> void:
	if PlayerData.encontrados.has(_id()):
		queue_free()
		return

	var circulo := CircleShape2D.new()
	circulo.radius = radio
	var forma := CollisionShape2D.new()
	forma.shape = circulo
	var zona := Area2D.new()
	zona.add_child(forma)
	add_child(zona)
	zona.global_scale = Vector2.ONE
	zona.global_rotation = 0.0
	zona.global_position = global_position + desvio
	zona.body_entered.connect(_on_body_entered)
	zona.body_exited.connect(_on_body_exited)

	# Brillo suave para distinguirlo de la basura
	var brillo := create_tween().set_loops()
	brillo.tween_property(self, "self_modulate", Color(1.35, 1.35, 1.2), 0.8)
	brillo.tween_property(self, "self_modulate", Color.WHITE, 0.8)


func _id() -> String:
	return PlayerData.id_pieza(self)


func interactuar(jugador: Node) -> void:
	jugador.alejarse(self)
	Sonido.tocar("recoger")
	if nombre != "":
		get_tree().call_group("puzzle", "mostrar_objeto", texture, nombre)
	PlayerData.encontrar(_id())
	var tween := create_tween().set_parallel()
	tween.tween_property(self, "modulate:a", 0.0, 0.3)
	tween.tween_property(self, "scale", scale * 1.4, 0.3)
	tween.chain().tween_callback(queue_free)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and not PlayerData.encontrados.has(_id()):
		body.acercarse(self, texto_aviso)


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.alejarse(self)
