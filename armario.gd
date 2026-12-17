extends Area2D

@export var sprite_cerrado: Texture2D
@export var sprite_abierto: Texture2D
## Corrige que el dibujo abierto es más ancho por la puerta.
@export var ajuste_abierto: Vector2 = Vector2(-47.5, -4)
## Hoja guardada adentro: solo se ve con el armario abierto.
@export var contenido: Area2D

var abierto := false

@onready var sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	sprite.texture = sprite_cerrado
	_mostrar_contenido()
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func interactuar(jugador: Node) -> void:
	abierto = not abierto
	sprite.texture = sprite_abierto if abierto else sprite_cerrado
	sprite.offset = ajuste_abierto if abierto else Vector2.ZERO
	_mostrar_contenido()
	jugador.cambiar_aviso(self, _texto_aviso())


func _mostrar_contenido() -> void:
	if contenido == null:
		return
	contenido.visible = abierto
	contenido.z_as_relative = false
	contenido.z_index = z_index + 1
	contenido.set_deferred("monitoring", abierto)


func _texto_aviso() -> String:
	return "Cerrar" if abierto else "Abrir"


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.acercarse(self, _texto_aviso())


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.alejarse(self)
