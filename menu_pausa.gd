extends CanvasLayer

func _ready():
	hide() # El menú empieza oculto al iniciar el juego

func _unhandled_input(event):
	# "ui_cancel" es la tecla Escape por defecto en Godot
	if event.is_action_pressed("ui_cancel") and not Transicion.en_curso:
		get_viewport().set_input_as_handled()
		toggle_pausa()

func toggle_pausa():
	# Invierte el estado actual de la pausa
	get_tree().paused = not get_tree().paused
	
	# Muestra u oculta el menú según el estado de la pausa
	visible = get_tree().paused
	if visible:
		$"Control/VBoxContainer/BotónContinuar".grab_focus()

# Conecta la señal "pressed" de tu botón Continuar a esta función
func _on_botón_continuar_pressed() -> void:
	toggle_pausa()

# Conecta la señal "pressed" de tu botón Salir a esta función
func _on_botón_salir_pressed() -> void:
	# Conservar la cordura actual al volver a entrar
	get_tree().get_first_node_in_group("player").save_data()
	Transicion.cambiar("res://Menu_principal.tscn")
