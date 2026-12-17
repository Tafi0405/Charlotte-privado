extends Node
## Autoload "Sonido". Uso: Sonido.tocar("papel")

const CARPETA := "res://Sonidos/%s.wav"

var _reproductores: Array[AudioStreamPlayer] = []
var _siguiente := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 8:
		var reproductor := AudioStreamPlayer.new()
		reproductor.bus = &"SFX"
		add_child(reproductor)
		_reproductores.append(reproductor)


func tocar(nombre: String, tono: float = 1.0) -> AudioStreamPlayer:
	var reproductor := _reproductores[_siguiente]
	_siguiente = (_siguiente + 1) % _reproductores.size()
	reproductor.stream = load(CARPETA % nombre)
	reproductor.pitch_scale = tono
	reproductor.play()
	return reproductor
