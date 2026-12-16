extends CharacterBody2D

@export_group("Movimiento")
@export var velocidad := 750.0
@export var aceleracion := 6000.0

@export_group("Salto")
@export var fuerza_salto := 1200.0
@export var gravedad := 1200.0
## Gravedad extra al soltar el botón antes de tiempo: salto más corto.
@export var gravedad_salto_corto := 4800.0
## Segundos para saltar todavía después de salir de una plataforma.
@export var margen_borde := 0.1
## Segundos que se recuerda el salto si se apretó justo antes de caer al piso.
@export var margen_salto := 0.12

var _tiempo_borde := 0.0
var _tiempo_salto := 0.0


func _physics_process(delta: float) -> void:
	_tiempo_borde = margen_borde if is_on_floor() else _tiempo_borde - delta
	_tiempo_salto = margen_salto if Input.is_action_just_pressed("ui_accept") else _tiempo_salto - delta

	if not is_on_floor():
		var corto := velocity.y < 0.0 and not Input.is_action_pressed("ui_accept")
		velocity.y += (gravedad_salto_corto if corto else gravedad) * delta

	var direccion := Input.get_axis("mover_izquierda", "mover_derecha")
	velocity.x = move_toward(velocity.x, direccion * velocidad, aceleracion * delta)

	if _tiempo_salto > 0.0 and _tiempo_borde > 0.0:
		velocity.y = -fuerza_salto
		_tiempo_salto = 0.0
		_tiempo_borde = 0.0

	move_and_slide()
