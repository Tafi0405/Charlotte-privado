extends Sprite2D
## Balanceo muy suave para cosas colgadas: banderines, lucecitas.

@export var grados: float = 1.2
@export var rapidez: float = 1.1


func _ready() -> void:
	var base := rotation_degrees
	var tween := create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	tween.tween_property(self, "rotation_degrees", base + grados, 1.0 / rapidez)
	tween.tween_property(self, "rotation_degrees", base - grados, 2.0 / rapidez)
	tween.tween_property(self, "rotation_degrees", base, 1.0 / rapidez)
