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
