extends RefCounted
## Ejercicios: [título, enunciado, solución], de fácil a maestro.

const TEMAS := {
	"Variables": [
		["Saludo", "Guarda tu nivel 7 en una variable y muéstralo.", "func _ready():\n\tvar nivel = 7\n\tprint(nivel)\n"],
		["Suma de oro", "Tienes 30 monedas y ganas 12. Muestra el total.", "func _ready():\n\tvar oro = 30\n\toro += 12\n\tprint(oro)\n"],
		["Texto y número", "Muestra \"Vida: 80\" usando una variable vida.", "func _ready():\n\tvar vida = 80\n\tprint(\"Vida: \" + str(vida))\n"],
		["Precio total", "Compras 4 pociones de 15. Tienes 100. Muestra el costo y lo que sobra.", "func _ready():\n\tvar costo = 4 * 15\n\tprint(costo)\n\tprint(100 - costo)\n"],
		["Tiempo", "Convierte 200 segundos a minutos y segundos y muéstralos en dos líneas.", "func _ready():\n\tvar s = 200\n\tprint(s / 60)\n\tprint(s % 60)\n"],
	],
	"Condicionales": [
		["Mayor de edad", "Con edad = 20, muestra \"Adulto\" si es 18 o más.", "func _ready():\n\tvar edad = 20\n\tif edad >= 18:\n\t\tprint(\"Adulto\")\n"],
		["Par o impar", "Con n = 7, muestra \"Par\" o \"Impar\".", "func _ready():\n\tvar n = 7\n\tprint(\"Par\" if n % 2 == 0 else \"Impar\")\n"],
		["Nota", "Con nota = 75: 90 o más \"A\", 70 o más \"B\", si no \"C\".", "func _ready():\n\tvar nota = 75\n\tif nota >= 90:\n\t\tprint(\"A\")\n\telif nota >= 70:\n\t\tprint(\"B\")\n\telse:\n\t\tprint(\"C\")\n"],
		["Puerta", "Con tiene_llave = true y nivel = 3, abre solo si hay llave y nivel 5 o más; muestra \"Abierta\" o \"Cerrada\".", "func _ready():\n\tvar tiene_llave = true\n\tvar nivel = 3\n\tif tiene_llave and nivel >= 5:\n\t\tprint(\"Abierta\")\n\telse:\n\t\tprint(\"Cerrada\")\n"],
		["Match", "Con arma = \"arco\", usa match: \"espada\" 20, \"arco\" 12, otro 1.", "func _ready():\n\tvar arma = \"arco\"\n\tmatch arma:\n\t\t\"espada\":\n\t\t\tprint(20)\n\t\t\"arco\":\n\t\t\tprint(12)\n\t\t_:\n\t\t\tprint(1)\n"],
	],
	"Bucles": [
		["Contar", "Muestra los números del 1 al 5.", "func _ready():\n\tfor i in range(1, 6):\n\t\tprint(i)\n"],
		["Suma", "Muestra la suma del 1 al 100.", "func _ready():\n\tvar total = 0\n\tfor i in range(1, 101):\n\t\ttotal += i\n\tprint(total)\n"],
		["Cuenta atrás", "Con while, muestra de 5 a 1 y luego \"Ya\".", "func _ready():\n\tvar n = 5\n\twhile n > 0:\n\t\tprint(n)\n\t\tn -= 1\n\tprint(\"Ya\")\n"],
		["Múltiplos", "Muestra los múltiplos de 3 hasta 30, saltando el 15 con continue.", "func _ready():\n\tfor i in range(3, 31, 3):\n\t\tif i == 15:\n\t\t\tcontinue\n\t\tprint(i)\n"],
		["FizzBuzz", "Del 1 al 15: \"FizzBuzz\" si es múltiplo de 15, \"Fizz\" de 3, \"Buzz\" de 5, si no el número.", "func _ready():\n\tfor i in range(1, 16):\n\t\tif i % 15 == 0:\n\t\t\tprint(\"FizzBuzz\")\n\t\telif i % 3 == 0:\n\t\t\tprint(\"Fizz\")\n\t\telif i % 5 == 0:\n\t\t\tprint(\"Buzz\")\n\t\telse:\n\t\t\tprint(i)\n"],
	],
	"Funciones": [
		["Saludar", "Crea saludar() que muestre \"Hola\" y llámala dos veces.", "func saludar():\n\tprint(\"Hola\")\n\nfunc _ready():\n\tsaludar()\n\tsaludar()\n"],
		["Doble", "Crea doble(n) que devuelva el doble. Muestra doble(21).", "func doble(n):\n\treturn n * 2\n\nfunc _ready():\n\tprint(doble(21))\n"],
		["Mayor", "Crea mayor(a, b) sin usar max(). Muestra mayor(8, 13).", "func mayor(a, b):\n\tif a > b:\n\t\treturn a\n\treturn b\n\nfunc _ready():\n\tprint(mayor(8, 13))\n"],
		["Daño", "Crea dano(base, critico = false) que duplique si es crítico. Muestra dano(10) y dano(10, true).", "func dano(base, critico = false):\n\treturn base * 2 if critico else base\n\nfunc _ready():\n\tprint(dano(10))\n\tprint(dano(10, true))\n"],
		["Factorial", "Crea una función recursiva factorial(n) y muestra factorial(6).", "func factorial(n):\n\tif n <= 1:\n\t\treturn 1\n\treturn n * factorial(n - 1)\n\nfunc _ready():\n\tprint(factorial(6))\n"],
	],
	"Arrays": [
		["Primero y último", "Con [4, 8, 15], muestra el primero y el último.", "func _ready():\n\tvar a = [4, 8, 15]\n\tprint(a[0])\n\tprint(a[-1])\n"],
		["Inventario", "Empieza con [\"pan\"], agrega \"agua\" y muestra el array y su tamaño.", "func _ready():\n\tvar inv = [\"pan\"]\n\tinv.append(\"agua\")\n\tprint(inv)\n\tprint(inv.size())\n"],
		["Promedio", "Muestra el promedio (float) de [7, 8, 10, 5].", "func _ready():\n\tvar total = 0.0\n\tvar notas = [7, 8, 10, 5]\n\tfor n in notas:\n\t\ttotal += n\n\tprint(total / notas.size())\n"],
		["Filtrar", "Con filter, muestra los pares de [1, 2, 3, 4, 5, 6].", "func _ready():\n\tprint([1, 2, 3, 4, 5, 6].filter(func(n): return n % 2 == 0))\n"],
		["Ordenar", "Ordena [9, 2, 7, 1] de mayor a menor y muéstralo.", "func _ready():\n\tvar a = [9, 2, 7, 1]\n\ta.sort()\n\ta.reverse()\n\tprint(a)\n"],
	],
	"Señales": [
		["Primera señal", "Declara la señal aviso, conéctala a una función que muestre \"Recibido\" y emítela.", "signal aviso\n\nfunc _ready():\n\taviso.connect(func(): print(\"Recibido\"))\n\taviso.emit()\n"],
		["Con dato", "Señal golpe(dano); al emitirla con 25 muestra \"Daño: 25\".", "signal golpe(dano)\n\nfunc _ready():\n\tgolpe.connect(_al_golpe)\n\tgolpe.emit(25)\n\nfunc _al_golpe(dano):\n\tprint(\"Daño: \" + str(dano))\n"],
		["Vida", "Señal herido(n) conectada a una función que reste a vida = 100 y la muestre. Emite 30 y 45.", "signal herido(n)\nvar vida = 100\n\nfunc _ready():\n\therido.connect(_restar)\n\therido.emit(30)\n\therido.emit(45)\n\nfunc _restar(n):\n\tvida -= n\n\tprint(vida)\n"],
		["Dos oyentes", "Señal fin conectada a dos funciones: una muestra \"Guardar\" y otra \"Salir\".", "signal fin\n\nfunc _ready():\n\tfin.connect(func(): print(\"Guardar\"))\n\tfin.connect(func(): print(\"Salir\"))\n\tfin.emit()\n"],
		["Botín", "Crea class Jefe con señal soltar(item) y morir(lista). Conéctala a un array mochila y muéstralo tras soltar \"Espada\" y \"Llave\".", "class Jefe:\n\tsignal soltar(item)\n\tfunc morir(lista):\n\t\tfor x in lista:\n\t\t\tsoltar.emit(x)\n\nfunc _ready():\n\tvar mochila = []\n\tvar jefe = Jefe.new()\n\tjefe.soltar.connect(func(x): mochila.append(x))\n\tjefe.morir([\"Espada\", \"Llave\"])\n\tprint(mochila)\n"],
	],
}
