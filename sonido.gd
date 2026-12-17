extends Node
## Autoload "Sonido". Uso: Sonido.tocar("papel")

## Cargados al abrir el juego, así ninguno se traba la primera vez que suena.
const SONIDOS := {
	"letra": preload("res://Sonidos/letra.wav"),
	"papel": preload("res://Sonidos/papel.wav"),
	"paso1": preload("res://Sonidos/paso1.wav"),
	"paso2": preload("res://Sonidos/paso2.wav"),
	"portazo": preload("res://Sonidos/portazo.wav"),
	"puerta_abre": preload("res://Sonidos/puerta_abre.wav"),
	"puerta_cerrada": preload("res://Sonidos/puerta_cerrada.wav"),
	"recoger": preload("res://Sonidos/recoger.wav"),
	"zumbido": preload("res://Sonidos/zumbido.wav"),
}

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
	reproductor.stream = SONIDOS[nombre]
	reproductor.pitch_scale = tono
	reproductor.play()
	return reproductor
