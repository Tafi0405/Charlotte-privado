extends CanvasLayer
## Clima de la habitación: sombra en los bordes que encierra a Charlotte.

@export_range(0.0, 1.0) var encierro: float = 0.3

@onready var _material: ShaderMaterial = $Sombra.material


func _ready() -> void:
	add_to_group("ambiente")
	_aplicar(encierro)


func aliviar(segundos: float = 3.0) -> void:
	create_tween().tween_method(_aplicar, encierro, 0.0, segundos)


func _aplicar(valor: float) -> void:
	_material.set_shader_parameter("encierro", valor)
