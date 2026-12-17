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

## Cae el título y después los botones, uno por uno, con rebote.
func _animar_entrada() -> void:
	var logo: Sprite2D = $ColorRect/VBoxContainer/Sprite2D
	var lugar := logo.position
	logo.position.y -= 260.0
	create_tween().tween_property(logo, "position", lugar, 0.8) \
		.set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT).set_delay(0.15)

	var espera := 0.45
	# Primero el de abajo, así se van apilando sin cruzarse
	var botones := $ColorRect/VBoxContainer.get_children()
	botones.reverse()
	for boton in botones:
		if not boton is Button or not boton.visible:
			continue
		# Mueve solo el dibujo: el contenedor sigue acomodando los botones
		boton.offset_transform_enabled = true
		boton.offset_transform_pivot_ratio = Vector2(0.5, 0.5)
		boton.offset_transform_position = Vector2(0, -620)
		create_tween().tween_property(boton, "offset_transform_position", Vector2.ZERO, 0.85) \
			.set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT).set_delay(espera)
		espera += 0.14
		boton.mouse_entered.connect(_agrandar.bind(boton, 1.06))
		boton.mouse_exited.connect(_agrandar.bind(boton, 1.0))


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
