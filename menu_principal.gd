extends Control


func _ready() -> void:
	$ColorRect/VBoxContainer/Bjugar.grab_focus()


func _on_bjugar_pressed() -> void:
	Transicion.cambiar("res://mapa_mundo.tscn")


func _on_b_configurar_pressed() -> void:
	Transicion.cambiar("res://opciones_menu.tscn")


func _on_bsalir_pressed() -> void:
	get_tree().quit()
