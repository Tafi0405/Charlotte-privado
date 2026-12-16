extends Control


func _ready() -> void:
	$CanvasLayer/ColorRect/PanelContainer/RichTextLabel.text = PlayerData.causa_muerte
	$CanvasLayer/ColorRect/HBoxContainer/B_volver.grab_focus()


func _on_b_volver_pressed() -> void:
	# Reintentar en el mismo lugar donde murió
	var escena := PlayerData.escena_muerte
	Transicion.cambiar(escena if escena != "" else "res://Scenes/pafu.tscn")


func _on_b_lobby_pressed() -> void:
	Transicion.cambiar("res://Menu_principal.tscn")
