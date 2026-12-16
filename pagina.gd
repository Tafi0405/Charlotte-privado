extends Node2D
## Página del libro. Cada una necesita un nombre distinto en la escena.


func _ready() -> void:
	add_to_group("pagina")

	# Evitar que reaparezcan páginas recogidas o colocadas
	var id := obtener_id()
	if PlayerData.paginas_en_mano.has(id) or PlayerData.paginas_colocadas.has(id):
		queue_free()


func obtener_id() -> String:
	return str(owner.get_path_to(self))


func recoger(jugador: Node) -> void:
	jugador.paginas_en_mano.append(obtener_id())
	PlayerData.paginas_en_mano = jugador.paginas_en_mano.duplicate()
	PlayerData.guardar_progreso()
	queue_free()
