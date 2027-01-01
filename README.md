# Consola GDScript 2D

Practica GDScript 2D en el navegador: editor, vista 2D, salida y línea de comandos.
Usa el motor Godot 4.8 exportado a web.

## Publicar

1. Crea un repositorio en GitHub y sube estos archivos (incluida la carpeta `.github`) a la rama `main`.
2. En **Settings → Pages → Source** elige **GitHub Actions**.
3. En **Actions**, ejecuta "Publicar en GitHub Pages" (o haz otro push).

La página queda en `https://TU_USUARIO.github.io/TU_REPOSITORIO/`.

En tu computador: abre `project.godot` con Godot 4.8 y pulsa F5.

## Uso

- **Ctrl+Enter** ejecuta. Haz clic en la vista 2D para usar el teclado en tu juego.
- Abajo puedes escribir `nodo.position`, `2 + 2` o `nodo.position.x = 100`.
- Tu script debe extender `Node` o una subclase. Sin `extends`, se usa `Node2D`.

## Límites

- Un bucle infinito (`while true` sin `await`) congela la pestaña: recárgala.
- No hay archivos de proyecto (imágenes, escenas, sonidos): todo se crea por código.
- `get_tree().quit()` o cambiar de escena cierra la consola.
- Pensada para computador; en el celular es incómoda.
- **Seguridad:** GDScript en web puede ejecutar JavaScript. No ejecutes código compartido
  que no entiendas, y no la publiques en un dominio que guarde datos sensibles.

## Licencia

MIT
