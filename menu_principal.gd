extends Control

var _confirmar_borrado := false

@onready var _continuar: Button = $ColorRect/VBoxContainer/BContinuar
@onready var _nueva: Button = $ColorRect/VBoxContainer/Bjugar


func _ready() -> void:
	_continuar.visible = PlayerData.hay_partida()
	if _continuar.visible:
		_continuar.grab_focus()
	else:
		_nueva.grab_focus()
	_nueva.focus_exited.connect(_cancelar_borrado)
	_animar_entrada()


# ==========================================
# ANIMACIONES
# ==========================================

## Todo aparece de a poco, subiendo apenas hasta su lugar.
func _animar_entrada() -> void:
	var logo: Sprite2D = $ColorRect/VBoxContainer/Sprite2D
	_aparecer(logo, "position", logo.position, 0.1)

	var espera := 0.3
	for boton in $ColorRect/VBoxContainer.get_children():
		if not boton is Button or not boton.visible:
			continue
		# Mueve solo el dibujo: el contenedor sigue acomodando los botones
		boton.offset_transform_enabled = true
		boton.offset_transform_pivot_ratio = Vector2(0.5, 0.5)
		_aparecer(boton, "offset_transform_position", Vector2.ZERO, espera)
		espera += 0.09
		boton.mouse_entered.connect(_agrandar.bind(boton, 1.03))
		boton.mouse_exited.connect(_agrandar.bind(boton, 1.0))


func _aparecer(nodo: CanvasItem, propiedad: String, lugar: Vector2, espera: float) -> void:
	nodo.set(propiedad, lugar + Vector2(0, 18))
	nodo.modulate.a = 0.0
	var tween := create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(nodo, propiedad, lugar, 0.6).set_delay(espera)
	tween.tween_property(nodo, "modulate:a", 1.0, 0.45).set_delay(espera)


func _agrandar(boton: Button, tamanio: float) -> void:
	create_tween().tween_property(boton, "offset_transform_scale", Vector2.ONE * tamanio, 0.12)


func _on_b_continuar_pressed() -> void:
	Transicion.cambiar("res://mapa_mundo.tscn")


func _on_bjugar_pressed() -> void:
	# Si ya hay una partida, pide confirmar antes de borrarla
	if PlayerData.hay_partida() and not _confirmar_borrado:
		_confirmar_borrado = true
		_nueva.text = "¿Borrar la anterior?"
		return
	PlayerData.nueva_partida()
	Transicion.cambiar("res://cinematica.tscn")


func _cancelar_borrado() -> void:
	_confirmar_borrado = false
	_nueva.text = "Nueva partida"


func _on_b_configurar_pressed() -> void:
	Transicion.cambiar("res://opciones_menu.tscn")


func _on_bsalir_pressed() -> void:
	get_tree().quit()
