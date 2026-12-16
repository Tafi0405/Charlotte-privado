extends Area2D

@export var healAmount: int = 10
@export var toxicAmount: int = 10


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return

	body.cambiar_cordura(healAmount)
	body.add_toxicity(toxicAmount)
	queue_free()
