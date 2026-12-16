extends Area2D

@export var sprite_cerrado: Texture2D
@export var sprite_abierto: Texture2D

var abierto := false

@onready var sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	sprite.texture = sprite_cerrado
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func interactuar(jugador: Node) -> void:
	abierto = not abierto
	sprite.texture = sprite_abierto if abierto else sprite_cerrado
	jugador.cambiar_aviso(self, _texto_aviso())


func _texto_aviso() -> String:
	return "Cerrar" if abierto else "Abrir"


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.acercarse(self, _texto_aviso())


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.alejarse(self)
