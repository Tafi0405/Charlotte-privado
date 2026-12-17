extends CanvasLayer
## Clima de la habitación: sombra en los bordes que encierra a Charlotte.

@export_range(0.0, 1.0) var encierro: float = 0.3

@onready var _material: ShaderMaterial = $Sombra.material


func _ready() -> void:
	add_to_group("ambiente")
	_aplicar(encierro)
	_poner_sombras.call_deferred()


func aliviar(segundos: float = 3.0) -> void:
	create_tween().tween_method(_aplicar, encierro, 0.0, segundos)


func _aplicar(valor: float) -> void:
	_material.set_shader_parameter("encierro", valor)


## Una sombra debajo de cada mueble, para que no parezcan pegados al piso.
func _poner_sombras() -> void:
	for cuerpo in get_tree().current_scene.find_children("*", "StaticBody2D", true, false):
		var dibujo := cuerpo.get_parent() as Sprite2D
		if dibujo == null:
			dibujo = cuerpo.get_parent().get_node_or_null("Sprite2D")
		if dibujo == null or cuerpo.get_parent().is_in_group("salida"):
			continue
		var sombra := Sprite2D.new()
		sombra.texture = dibujo.texture
		sombra.modulate = Color(0, 0, 0, 0.3)
		sombra.show_behind_parent = true
		sombra.position = Vector2(14, 12) / dibujo.global_scale
		dibujo.add_child(sombra)
