extends Area2D
## Salida a otra escena. Si tiene un Marker2D hijo, Charlotte aparece
## ahí cuando vuelve desde la escena a la que lleva esta salida.

@export_file("*.tscn") var next_scene_path: String


func _ready() -> void:
	add_to_group("salida")
	body_entered.connect(_on_body_entered)


func lleva_a(ruta: String) -> bool:
	return ResourceUID.ensure_path(next_scene_path) == ruta


func punto_aparicion() -> Marker2D:
	for hijo in get_children():
		if hijo is Marker2D:
			return hijo
	return null


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and not Transicion.en_curso:
		body.save_data()
		body.bloquear(true)
		PlayerData.escena_anterior = get_tree().current_scene.scene_file_path
		Transicion.cambiar(next_scene_path)
