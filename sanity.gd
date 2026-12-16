extends ProgressBar
## Barra de cordura y efecto de pantalla. Solo se actualiza cuando algo cambia.

@export var efecto: ColorRect

var _tween: Tween = null

@onready var player = get_tree().get_first_node_in_group("player")


func _ready() -> void:
	max_value = player.maxHealth
	value = player.currentHealth
	player.healthChange.connect(_on_health_change)
	player.toxicityChange.connect(_actualizar_efecto)
	_actualizar_efecto()


func _on_health_change() -> void:
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "value", player.currentHealth, 0.3)
	_actualizar_efecto()


func _actualizar_efecto() -> void:
	# La locura se empieza a notar por debajo de la mitad de la cordura
	var cordura: float = float(player.currentHealth) / player.maxHealth
	var locura := clampf(1.0 - cordura * 2.0, 0.0, 1.0)
	var toxicidad: float = player.currentToxicity / player.maxToxicity

	efecto.visible = locura > 0.0 or toxicidad > 0.0
	efecto.material.set_shader_parameter("locura", locura)
	efecto.material.set_shader_parameter("toxicidad", toxicidad)
