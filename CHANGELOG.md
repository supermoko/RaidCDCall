# Historial de cambios

## 2.2.5 — versión final modificada (supermoko)

**Funciona sin ExRT**
- ExRT pasa de dependencia obligatoria (`Dependencies`) a opcional (`OptionalDeps`). Sin ExRT no se pueden pedir defensivos, pero sí se reciben los avisos con icono.
- Nuevo mensaje sin ExRT en los 4 idiomas.

**Mover el icono con «Probar alerta»**
- Eliminada la opción «Desbloquear para mover el icono» y la vista previa fija.
- La alerta de prueba dura 10 s, se puede arrastrar y no pierde tiempo mientras se arrastra. Muestra «Arrastra para moverlo».
- Botón Probar alerta ↔ Quitar prueba.
- Clic derecho del minimapa y `/rcc move` ponen o quitan la prueba.
- Botón «Reiniciar» en la pestaña Icono: vuelve a poner el icono en el centro. Posición inicial: centro de la pantalla.

**Alertas**
- Apiladas en columna hacia abajo, con sitio para el texto de cada una; máximo 3 a la vez y 20 px de separación.
- `/rcc test [2|3]` para ver varias alertas de prueba.
- Efecto de entrada con el tamaño en lugar de `SetScale` (ya no desplaza la alerta).
- Mejor búsqueda del icono del hechizo (variantes y nombre) antes del signo de interrogación.
- Recolocación durante el primer medio segundo, hasta que el alto del texto está listo.
- Ancla invisible en la capa `HIGH`, que solo se puede agarrar durante la prueba.

**Textos**
- Nuevos textos y ayuda actualizada en español, inglés, ruso y portugués.

## 2.1.1 — versión original (isaias4029 · Vörn Technologies)

- Versión original del addon, sin modificar. Disponible en la rama [`version-2.1.1-original`](../../tree/version-2.1.1-original).
