@tool
extends Sprite2D
## Resplandor suave. Sirve para lámparas, luces y pantallas.

@export var color := Color(1, 0.8, 0.45, 0.5):
	set(valor):
		color = valor
		self_modulate = valor
## Radio en píxeles del mundo.
@export var radio := 200.0:
	set(valor):
		radio = valor
		scale = Vector2.ONE * valor / 128.0
## 0 es fija. Más alto, más titila.
@export_range(0.0, 1.0) var titileo := 0.08
@export var rapidez := 3.0

var _tiempo := randf() * 10.0


func _ready() -> void:
	self_modulate = color
	scale = Vector2.ONE * radio / 128.0


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or titileo == 0.0:
		return
	_tiempo += delta * rapidez
	var onda := sin(_tiempo) * 0.6 + sin(_tiempo * 2.7) * 0.4
	self_modulate.a = color.a * (1.0 + onda * titileo)
