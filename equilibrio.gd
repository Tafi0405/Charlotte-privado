extends RigidBody2D
## Objeto que Charlotte lleva en la cabeza. Caminando se mantiene; corriendo se cae.

@export var altura_cabeza: float = 60.0
## Inclinación máxima en grados. Se cae 5 grados antes de llegar.
@export var inclinacion_maxima: float = 30.0
@export var sensibilidad_equilibrio: float = 0.05
@export var velocidad_equilibrio: float = 3.0

var jugador: CharacterBody2D = null


func _ready() -> void:
	add_to_group("objeto_equilibrio")
	freeze = true
	set_physics_process(false)


func _physics_process(delta: float) -> void:
	global_position = jugador.global_position + Vector2(0, -altura_cabeza)

	var objetivo := clampf(
		-jugador.velocity.x * sensibilidad_equilibrio,
		-inclinacion_maxima,
		inclinacion_maxima
	)
	rotation = lerp_angle(rotation, deg_to_rad(objetivo), velocidad_equilibrio * delta)

	if absf(rotation_degrees) >= inclinacion_maxima - 5.0:
		soltar()


func agarrar(personaje: CharacterBody2D) -> void:
	if jugador != null:
		return

	jugador = personaje
	jugador.objeto_equilibrio = self
	rotation = 0.0
	$CollisionShape2D.set_deferred("disabled", true)
	set_physics_process(true)


## Queda donde está, tanto si lo apoya como si se le cae.
func soltar() -> void:
	if jugador == null:
		return

	jugador.objeto_equilibrio = null
	jugador = null
	$CollisionShape2D.set_deferred("disabled", false)
	set_physics_process(false)
