extends CharacterBody2D
## Enemigo: persigue a Charlotte cuando entra en su zona. Si la toca, muere.

@export var vel: float = 150.0
## Distancia a la que atrapa a Charlotte.
@export var alcance: float = 215.0

var _objetivo: Node2D = null


func _ready() -> void:
	add_to_group("enemy")
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	# Si no persigue a nadie, no gasta procesador
	set_physics_process(false)


func _physics_process(_delta: float) -> void:
	# Que no ataque mientras Charlotte habla o lee
	if _objetivo.bloqueado:
		return

	velocity = global_position.direction_to(_objetivo.global_position) * vel
	move_and_slide()

	if global_position.distance_to(_objetivo.global_position) <= alcance:
		_objetivo.morir("Charlotte fue atrapada.")


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_objetivo = body
		set_physics_process(true)


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body == _objetivo:
		_objetivo = null
		set_physics_process(false)
