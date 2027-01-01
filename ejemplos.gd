extends RefCounted

const CODIGOS := {
	"Dibujar": """extends Node2D

func _ready():
	print("¡Hola, Godot!")

func _draw():
	draw_circle(Vector2(150, 120), 60, Color.ORANGE)
	draw_rect(Rect2(260, 60, 120, 120), Color.CORNFLOWER_BLUE)
""",
	"Mover con flechas": """extends Node2D

var posicion := Vector2(200, 150)
var velocidad := 250.0

func _process(delta):
	var direccion := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	posicion += direccion * velocidad * delta
	queue_redraw()

func _draw():
	draw_circle(posicion, 25, Color.PALE_GREEN)
""",
	"Física": """extends Node2D

func _ready():
	crear(StaticBody2D.new(), Vector2(300, 300), Vector2(500, 20))
	for i in 6:
		crear(RigidBody2D.new(), Vector2(260 + i * 15, 20 - i * 60), Vector2(40, 40))

func crear(cuerpo: PhysicsBody2D, pos: Vector2, tam: Vector2):
	var forma := CollisionShape2D.new()
	forma.shape = RectangleShape2D.new()
	forma.shape.size = tam
	var color := ColorRect.new()
	color.size = tam
	color.position = -tam / 2
	cuerpo.position = pos
	cuerpo.add_child(forma)
	cuerpo.add_child(color)
	add_child(cuerpo)
""",
	"Señales y temporizador": """extends Node2D

signal contado(n)
var total := 0

func _ready():
	contado.connect(func(n): print("Van ", n))
	var reloj := Timer.new()
	reloj.autostart = true
	reloj.timeout.connect(_sumar)
	add_child(reloj)

func _sumar():
	total += 1
	contado.emit(total)
"""
}
