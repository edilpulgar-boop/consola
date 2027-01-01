extends Control
## Consola para practicar GDScript 2D: editor, vista 2D y salida.

const Ejemplos := preload("res://ejemplos.gd")
const GUARDADO := "user://codigo.gd"

## Recibe prints y errores del motor. Puede llamarse desde otros hilos.
class Captura extends Logger:
	var _mutex := Mutex.new()
	var _cola: Array = []
	var desfase := 0  # líneas añadidas antes del código del usuario

	func _log_message(message: String, error: bool) -> void:
		_meter(message.strip_edges(false, true), Color.SALMON if error else Color.WHITE)

	func _log_error(_function: String, file: String, line: int, code: String,
			rationale: String, _editor_notify: bool, error_type: int,
			_script_backtraces: Array[ScriptBacktrace]) -> void:
		var texto := rationale if not rationale.is_empty() else code
		if file.begins_with("gdscript://"):
			texto = "Línea %d: %s" % [line - desfase, texto]
		var es_aviso := error_type == Logger.ERROR_TYPE_WARNING
		_meter(texto, Color.KHAKI if es_aviso else Color.SALMON)

	func _meter(texto: String, color: Color) -> void:
		_mutex.lock()
		_cola.append([texto, color])
		if _cola.size() > 500:
			_cola.pop_front()
		_mutex.unlock()

	func sacar() -> Array:
		_mutex.lock()
		var copia := _cola
		_cola = []
		_mutex.unlock()
		return copia

var _captura := Captura.new()
var _editor: CodeEdit
var _vista: SubViewportContainer
var _viewport: SubViewport
var _salida: RichTextLabel
var _entrada: LineEdit
var _nodo: Node

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_crear_interfaz()
	OS.add_logger(_captura)
	_cargar_inicial()

func _exit_tree() -> void:
	OS.remove_logger(_captura)

func _process(_delta: float) -> void:
	for linea in _captura.sacar():
		_escribir(linea[0], linea[1])

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo \
			and event.is_command_or_control_pressed() and event.keycode == KEY_ENTER:
		get_viewport().set_input_as_handled()
		ejecutar()

# --- Interfaz ---

func _crear_interfaz() -> void:
	var raiz := VBoxContainer.new()
	add_child(raiz)
	raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var barra := HBoxContainer.new()
	raiz.add_child(barra)
	_boton(barra, "▶ Ejecutar (Ctrl+Enter)", ejecutar)
	_boton(barra, "■ Detener", detener)

	var lista := OptionButton.new()
	lista.add_item("Ejemplos...")
	for nombre in Ejemplos.CODIGOS:
		lista.add_item(nombre)
	lista.item_selected.connect(func(i: int):
		if i > 0:
			detener()
			_editor.text = Ejemplos.CODIGOS[lista.get_item_text(i)]
			lista.select(0))
	barra.add_child(lista)

	_boton(barra, "Compartir", _compartir)
	_boton(barra, "Limpiar salida", func(): _salida.clear())

	var columnas := HSplitContainer.new()
	columnas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	raiz.add_child(columnas)

	_editor = CodeEdit.new()
	_editor.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_editor.gutters_draw_line_numbers = true
	_editor.indent_automatic = true
	_editor.auto_brace_completion_enabled = true
	_editor.syntax_highlighter = _resaltador()
	columnas.add_child(_editor)

	var derecha := VSplitContainer.new()
	derecha.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columnas.add_child(derecha)

	_vista = SubViewportContainer.new()
	_vista.stretch = true
	_vista.focus_mode = Control.FOCUS_ALL
	_vista.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_vista.size_flags_stretch_ratio = 2.0
	_vista.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed:
			_vista.grab_focus())
	derecha.add_child(_vista)

	_viewport = SubViewport.new()
	_viewport.physics_object_picking = true
	_viewport.process_mode = Node.PROCESS_MODE_PAUSABLE
	_vista.add_child(_viewport)

	var abajo := VBoxContainer.new()
	abajo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	derecha.add_child(abajo)

	_salida = RichTextLabel.new()
	_salida.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_salida.scroll_following = true
	_salida.selection_enabled = true
	abajo.add_child(_salida)

	_entrada = LineEdit.new()
	_entrada.placeholder_text = "> expresión o instrucción (usa 'nodo' para tu script)"
	_entrada.keep_editing_on_text_submit = true
	_entrada.text_submitted.connect(_evaluar)
	abajo.add_child(_entrada)

func _boton(padre: Node, texto: String, accion: Callable) -> void:
	var b := Button.new()
	b.text = texto
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(accion)
	padre.add_child(b)

func _resaltador() -> CodeHighlighter:
	var r := CodeHighlighter.new()
	r.number_color = Color.AQUAMARINE
	r.symbol_color = Color.LIGHT_STEEL_BLUE
	r.function_color = Color.SKY_BLUE
	r.member_variable_color = Color.LIGHT_CYAN
	for palabra in ["and", "as", "await", "break", "class", "class_name", "const",
			"continue", "elif", "else", "enum", "extends", "false", "for", "func",
			"if", "in", "is", "match", "not", "null", "or", "pass", "return", "self",
			"signal", "static", "super", "true", "var", "void", "while"]:
		r.add_keyword_color(palabra, Color.LIGHT_CORAL)
	r.add_color_region("#", "", Color.GRAY, true)
	r.add_color_region("\"", "\"", Color.KHAKI)
	r.add_color_region("'", "'", Color.KHAKI)
	return r

func _escribir(texto: String, color := Color.WHITE) -> void:
	_salida.push_color(color)
	_salida.add_text(texto + "\n")
	_salida.pop()

# --- Ejecución ---

func detener() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	for hijo in _viewport.get_children():
		_viewport.remove_child(hijo)
		hijo.queue_free()
	_viewport.canvas_transform = Transform2D.IDENTITY
	_nodo = null

func ejecutar() -> void:
	detener()
	_salida.clear()
	_guardar()

	var fuente := _editor.text
	_captura.desfase = 0
	if not _tiene_extends(fuente):
		fuente = "extends Node2D\n" + fuente
		_captura.desfase = 1

	var script := GDScript.new()
	script.source_code = fuente
	if script.reload() != OK or not script.can_instantiate():
		_escribir("El código no compiló.", Color.SALMON)
		return

	var objeto: Variant = script.new()
	if not objeto is Node:
		_escribir("El script debe extender Node o una subclase (p. ej. Node2D).", Color.SALMON)
		if objeto is Object and not objeto is RefCounted:
			objeto.free()
		return
	_nodo = objeto
	_viewport.add_child(_nodo)
	_vista.grab_focus()

func _tiene_extends(fuente: String) -> bool:
	for linea in fuente.split("\n"):
		if linea.begins_with("extends ") or (linea.begins_with("class_name ") and " extends " in linea):
			return true
	return false

func _evaluar(texto: String) -> void:
	if texto.strip_edges().is_empty():
		return
	_entrada.clear()
	_escribir("> " + texto, Color.GRAY)
	var nodo: Node = _nodo if is_instance_valid(_nodo) else null

	var expresion := Expression.new()
	if expresion.parse(texto, ["nodo"]) == OK:
		var valor: Variant = expresion.execute([nodo], nodo, false)
		if expresion.has_execute_failed():
			_escribir(expresion.get_error_text(), Color.SALMON)
		else:
			_escribir(str(valor), Color.PALE_GREEN)
		return

	# No es una expresión (p. ej. una asignación): se compila como instrucción.
	var script := GDScript.new()
	script.source_code = "extends RefCounted\nfunc run(nodo):\n\t" + texto
	_captura.desfase = 2
	if script.reload() == OK:
		script.new().run(nodo)

# --- Guardar y compartir ---

func _guardar() -> void:
	var archivo := FileAccess.open(GUARDADO, FileAccess.WRITE)
	if archivo:
		archivo.store_string(_editor.text)

func _cargar_inicial() -> void:
	if OS.has_feature("web"):
		var ancla := str(JavaScriptBridge.eval("location.hash"))
		if ancla.begins_with("#c="):
			_editor.text = Marshalls.base64_to_utf8(ancla.substr(3).uri_decode())
			# Nunca se ejecuta solo: el código ajeno puede ejecutar JavaScript.
			_escribir("Código compartido cargado. Léelo antes de ejecutarlo.", Color.KHAKI)
			return
	if FileAccess.file_exists(GUARDADO):
		_editor.text = FileAccess.get_file_as_string(GUARDADO)
	else:
		_editor.text = Ejemplos.CODIGOS.values()[0]

func _compartir() -> void:
	if not OS.has_feature("web"):
		DisplayServer.clipboard_set(_editor.text)
		_escribir("Código copiado.")
		return
	var ancla := "#c=" + Marshalls.utf8_to_base64(_editor.text).uri_encode()
	JavaScriptBridge.eval("history.replaceState(null, '', %s)" % JSON.stringify(ancla))
	_escribir("El enlace para compartir está en la barra de direcciones. Cópialo desde ahí.")
