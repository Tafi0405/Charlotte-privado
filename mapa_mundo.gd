extends Control

const NIVEL_1 := "res://Scenes/pafu.tscn"
const NIVEL_2 := "res://Scenes/piso.tscn"
const NIVEL_3 := "res://Pasillo.tscn" # La casa: pasillo y habitaciones

@onready var botones: Node = $CenterContainer/puffland_mapa_mundp/Sprite2D/botones_niveles


func _ready() -> void:
	PlayerData.escena_anterior = ""
	_habilitar("TBNiv1", true)
	_habilitar("TBNiv2", PlayerData.nivel_1_completado)
	_habilitar("TBNiv3", PlayerData.nivel_1_completado)
	_habilitar("TBNiv4", false) # Todavía no existe
	botones.get_node("TBNiv1").grab_focus()


func _habilitar(nombre: String, disponible: bool) -> void:
	var boton: TextureButton = botones.get_node(nombre)
	boton.disabled = not disponible
	boton.focus_mode = Control.FOCUS_ALL if disponible else Control.FOCUS_NONE
	boton.modulate = Color.WHITE if disponible else Color(0.45, 0.45, 0.5, 0.8)


func _on_tb_niv_1_pressed() -> void:
	Transicion.cambiar(NIVEL_1)


func _on_tb_niv_2_pressed() -> void:
	Transicion.cambiar(NIVEL_2)


func _on_tb_niv_3_pressed() -> void:
	Transicion.cambiar(NIVEL_3)


func _on_tb_niv_4_pressed() -> void:
	pass


func _on_b_atras_pressed() -> void:
	Transicion.cambiar("res://Menu_principal.tscn")
