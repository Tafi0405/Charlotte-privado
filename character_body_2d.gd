extends CharacterBody2D
## Enemigo: persigue a Charlotte cuando entra en su zona.

@export var vel: float = 150.0
## Cordura que quita cada golpe. Con 0 solo persigue.
@export var danio: int = 5
## Segundos entre un golpe y otro.
@export var espera_golpe: float = 1.0
## Distancia a la que alcanza a golpear.
@export var alcance: float = 225.0

var _objetivo: Node2D = null
var _descanso: float = 0.0


func _ready() -> void:
	add_to_group("enemy")
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	# Si no persigue a nadie, no gasta procesador
	set_physics_process(false)


func _physics_process(delta: float) -> void:
	# Que no ataque mientras Charlotte habla o lee
	if _objetivo.bloqueado:
		return

	velocity = global_position.direction_to(_objetivo.global_position) * vel
	move_and_slide()

	_descanso -= delta
	if danio > 0 and _descanso <= 0.0 and global_position.distance_to(_objetivo.global_position) <= alcance:
		_descanso = espera_golpe
		_objetivo.recibir_golpe(danio, global_position)


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_objetivo = body
		set_physics_process(true)


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body == _objetivo:
		_objetivo = null
		set_physics_process(false)
