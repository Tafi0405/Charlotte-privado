extends Area2D
## Salida a otra escena. Si tiene un Marker2D hijo, Charlotte aparece
## ahí cuando vuelve desde la escena a la que lleva esta salida.

@export_file("*.tscn") var next_scene_path: String

var bloqueada: bool = false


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


## La usa el puzzle de la habitación.
func bloquear(valor: bool) -> void:
	bloqueada = valor
	if has_node("Tope"):
		$Tope/CollisionShape2D.set_deferred("disabled", not valor)
	create_tween().tween_property(self, "modulate", Color(0.45, 0.4, 0.5) if valor else Color.WHITE, 0.4)


## La puerta se sacude apenas cuando está cerrada.
func _temblar() -> void:
	var dibujo := get_node_or_null("Sprite2D") as Sprite2D
	if dibujo == null:
		return
	var tween := create_tween()
	for corrimiento in [5.0, -5.0, 3.0, -3.0, 0.0]:
		tween.tween_property(dibujo, "position:x", corrimiento, 0.045)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and bloqueada:
		Sonido.tocar("puerta_cerrada")
		_temblar()
		get_tree().call_group("puzzle", "avisar_puerta_cerrada")
	elif body.is_in_group("player") and not Transicion.en_curso:
		Sonido.tocar("puerta_abre")
		body.save_data()
		body.bloquear(true)
		PlayerData.escena_anterior = get_tree().current_scene.scene_file_path
		Transicion.cambiar(next_scene_path)
