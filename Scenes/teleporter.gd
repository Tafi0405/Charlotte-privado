extends Area2D

# Coordenadas exactas a las que se envía a Charlotte
@export var destino: Vector2 = Vector2(-1809.0, -1453.0)


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.teletransportar.call_deferred(destino)
