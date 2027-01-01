extends VBoxContainer
## Modo "Escribir código": tema, dificultad, enunciado, verificar y solución.

const Banco := preload("res://banco.gd")
const ARCHIVO := "user://progreso.cfg"
const DIFICULTADES := ["Fácil", "Medio", "Difícil", "Experto", "Maestro"]
const PLANTILLA := "extends Node\n\nfunc _ready():\n\tpass\n"

var app  # la consola (main.gd)
var _datos := ConfigFile.new()
var _tema := OptionButton.new()
var _dif := OptionButton.new()
var _enunciado := Label.new()
var _botones: Array[Button] = []
var _id := ""  # vacío = modo libre
var _ejercicio: Array = []
var _libre := ""

func _ready() -> void:
	_datos.load(ARCHIVO)
	var fila := HBoxContainer.new()
	add_child(fila)
	var titulo := Label.new()
	titulo.text = "Escribir código:"
	fila.add_child(titulo)
	for tema in Banco.TEMAS:
		_tema.add_item(tema)
	for d in DIFICULTADES:
		_dif.add_item(d)
	fila.add_child(_tema)
	fila.add_child(_dif)
	app._boton(fila, "Abrir", abrir)
	app._boton(fila, "Verificar", verificar, app.AZUL)
	app._boton(fila, "Solución", _ver_solucion)
	app._boton(fila, "Libre", libre)
	for i in [3, 4]:  # Verificar y Solución
		_botones.append(fila.get_child(i + 1))
	_enunciado.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_enunciado)
	_tema.item_selected.connect(func(_i): abrir())
	_dif.item_selected.connect(func(_i): abrir())
	_actualizar()

func _guardar_actual() -> void:
	if _id.is_empty():
		_libre = app._editor.text
	else:
		_datos.set_value("codigo", _id, app._editor.text)
		_datos.save(ARCHIVO)

func abrir() -> void:
	_guardar_actual()
	app.detener()
	var tema := _tema.get_item_text(_tema.selected)
	_ejercicio = Banco.TEMAS[tema][_dif.selected]
	_id = "%s-%d" % [tema, _dif.selected]
	app._editor.text = _datos.get_value("codigo", _id, PLANTILLA)
	app._quitar_marcas()
	app._salida.clear()
	_actualizar()

func libre() -> void:
	if _id.is_empty():
		return
	_guardar_actual()
	_id = ""
	app._editor.text = _libre
	_actualizar()

func _actualizar() -> void:
	for b in _botones:
		b.disabled = _id.is_empty()
	_enunciado.visible = not _id.is_empty()
	if not _id.is_empty():
		var hecho := "  (resuelto)" if _datos.get_value("resuelto", _id, false) else ""
		_enunciado.text = "%s%s\n%s" % [_ejercicio[0], hecho, _ejercicio[1]]

## Ejecuta un script y devuelve lo que imprimió y sus errores.
func _correr(fuente: String) -> Dictionary:
	app.detener()
	app._captura.sacar()
	app._captura.desfase = 0
	var r := {"prints": [], "errores": []}
	if not app._tiene_extends(fuente):
		fuente = "extends Node\n" + fuente
		app._captura.desfase = 1
	var script := GDScript.new()
	script.source_code = fuente
	if script.reload() == OK and script.can_instantiate():
		var nodo: Variant = script.new()
		if nodo is Node:
			app._viewport.add_child(nodo)  # aquí corre _ready()
			app._nodo = nodo
		else:
			r.errores.append("El script debe extender Node.")
	else:
		r.errores.append("El código no compiló.")
	for linea in app._captura.sacar():
		if linea[1] == Color.WHITE:
			r.prints.append(linea[0])
		elif linea[1] == Color.SALMON:
			r.errores.append(linea[0])
	app.detener()
	return r

func verificar() -> void:
	if _id.is_empty():
		return
	_guardar_actual()
	var esperado := _correr("extends Node\n" + _ejercicio[2])
	var tuyo := _correr(app._editor.text)
	app._salida.clear()
	for linea in tuyo.prints:
		app._escribir(linea)
	for linea in tuyo.errores:
		app._escribir(linea, Color.SALMON)
	if tuyo.errores.is_empty() and tuyo.prints == esperado.prints:
		app._escribir("¡Correcto!", Color.PALE_GREEN)
		_datos.set_value("resuelto", _id, true)
		_datos.save(ARCHIVO)
		_actualizar()
	else:
		app._escribir("Todavía no. La salida esperada es:\n" + "\n".join(PackedStringArray(esperado.prints)), Color.KHAKI)

func _ver_solucion() -> void:
	app._salida.clear()
	app._escribir("Solución:\nextends Node\n" + _ejercicio[2], Color.LIGHT_CYAN)
