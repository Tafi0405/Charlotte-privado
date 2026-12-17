extends Control
## Selector de niveles. Un nivel sin escena todavía no está hecho.

const NIVELES := {
	"TBNiv1": {"nino": "sebastien", "escena": "res://Pasillo.tscn", "retrato": "res://Assets/Sebastien_provisorio.png",
		"escenas": ["b_room", "b_room2", "b_room3"]},
	"TBNiv2": {"nino": "michelle", "escena": ""},
	"TBNiv3": {"nino": "damien", "escena": ""},
	"TBNiv4": {"nino": "alexander", "escena": ""},
}

var _hablando := false

@onready var botones: Node = $CenterContainer/puffland_mapa_mundp/Sprite2D/botones_niveles
@onready var _caja: CanvasLayer = preload("res://caja_dialogo.tscn").instantiate()


func _ready() -> void:
	add_child(_caja)
	PlayerData.escena_anterior = ""

	for nombre in NIVELES:
		var boton: TextureButton = botones.get_node(nombre)
		var disponible: bool = NIVELES[nombre]["escena"] != ""
		boton.disabled = not disponible
		boton.focus_mode = Control.FOCUS_ALL if disponible else Control.FOCUS_NONE
		if not disponible:
			boton.self_modulate = Color(0.35, 0.32, 0.4)
			boton.get_node("Label").modulate = Color(1, 1, 1, 0.6)
			boton.get_node("Label").text += "\n(próximamente)"
		if PlayerData.ninos.has(NIVELES[nombre]["nino"]):
			boton.get_node("Label").text += " ✓"
		if NIVELES[nombre].has("retrato"):
			_poner_silueta(boton, NIVELES[nombre])

	if not PlayerData.intro_vista:
		PlayerData.intro_vista = true
		PlayerData.guardar_progreso()
		await _hablar("despertar")
	botones.get_node("TBNiv1").grab_focus()


## Silueta negra hasta rescatarlo. Solo recupera el color si lo escuchó.
func _poner_silueta(boton: Control, nivel: Dictionary) -> void:
	var recorte := AtlasTexture.new()
	recorte.atlas = load(nivel["retrato"])
	recorte.region = Rect2(150, 180, 212, 332)
	var silueta := TextureRect.new()
	silueta.texture = recorte
	silueta.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	silueta.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	silueta.size = Vector2(28, 40)
	silueta.position = Vector2(-32, 1)
	silueta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	match PlayerData.ninos.get(nivel["nino"], ""):
		"escuchado": recorte.region.position.y += 512.0
		"apurado": silueta.modulate = Color(0.4, 0.4, 0.5)
		_: silueta.modulate = Color(0.08, 0.03, 0.1)
	boton.add_child(silueta)


func _hablar(clave: String) -> void:
	if _hablando:
		return
	_hablando = true
	var datos = JSON.parse_string(FileAccess.get_file_as_string("res://json/dialogos.json"))
	await _caja.mostrar_lineas(datos["charlotte"][clave])
	_caja.ocultar()
	_hablando = false


func _entrar(nombre: String) -> void:
	if _hablando:
		return
	var nivel: Dictionary = NIVELES[nombre]
	# Si ya lo terminó, lo juega de nuevo desde cero
	if PlayerData.ninos.has(nivel["nino"]):
		PlayerData.reiniciar_escenas(nivel["escenas"])
	Transicion.cambiar(nivel["escena"])


func _on_tb_niv_1_pressed() -> void:
	_entrar("TBNiv1")


func _on_tb_niv_2_pressed() -> void:
	_entrar("TBNiv2")


func _on_tb_niv_3_pressed() -> void:
	_entrar("TBNiv3")


func _on_tb_niv_4_pressed() -> void:
	_entrar("TBNiv4")


func _on_salida_pressed() -> void:
	# Cuando estén los 4 niveles, acá se abre el final
	_hablar("salida_cerrada")


func _on_b_atras_pressed() -> void:
	Transicion.cambiar("res://Menu_principal.tscn")
