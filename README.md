# RaidCDCall

Avisos de defensivos para la banda desde **ExRT > Raid Cooldowns** en **World of Warcraft 5.4.8** (Mists of Pandaria, `Interface 50400`).

Cuando el líder o un ayudante hace clic en un defensivo de la lista de Raid Cooldowns de Exorsus Raid Tools, RaidCDCall:

- **avisa a la banda** con un mensaje (aviso de banda si eres líder o ayudante),
- **susurra al jugador** el hechizo que tiene que tirar,
- y **le muestra en pantalla el icono del hechizo** con el aviso «¡TÍRALO YA!» a quien tenga el addon.

> **Versión 2.2.5 — versión modificada** del addon original de **[isaias4029](https://github.com/isaias4029)** (Vörn Technologies). Los cambios están detallados más abajo y en [CHANGELOG.md](CHANGELOG.md).

![RaidCDCall 2.2.5 en WoW 5.4.8](docs/captura-juego.png)

*Alerta de prueba con «Aura de devoción» («Arrastra para moverlo»), la ventana de configuración en la pestaña General con el botón «Quitar prueba», y a la izquierda la lista de Raid Cooldowns de ExRT.*

## Descargas

| Addon | Versión | Descarga |
|---|---|---|
| **RaidCDCall** | 2.2.5 | **Code › Download ZIP** (carpeta `RaidCDCall`) |
| **Exorsus Raid Tools (ExRT)** — compatible con WoW 5.4.8 | 2567 (`Interface 50400`) | [ExRT-2567-WoW-5.4.8.zip](descargas/ExRT-2567-WoW-5.4.8.zip?raw=1) |

ExRT solo hace falta para **pedir** defensivos (líder y ayudantes). Para **recibir** los avisos basta con RaidCDCall.

## Créditos

- **Autor original:** [isaias4029](https://github.com/isaias4029) — Vörn Technologies. Idea, diseño y todo el código base del addon (versión 2.1.1): integración con ExRT Raid Cooldowns, avisos de banda y susurros, mensajes de addon entre jugadores, alerta con icono, ventana de configuración, botón del minimapa, 4 idiomas y la marca Vörn Technologies.
- **Modificaciones (2.2.0 – 2.2.5):** [supermoko](https://github.com/supermoko).
- **Requiere (solo para pedir defensivos):** Exorsus Raid Tools (ExRT), de **ykiigor**. Aquí se incluye la versión 2567 para WoW 5.4.8 sin modificar, solo para facilitar la descarga; todo el mérito de ExRT es de su autor.

El crédito y el logo de Vörn Technologies se mantienen dentro del addon (ventana de configuración y Interfaz > AddOns).

## Instalación

1. Descarga el zip de este repositorio (**Code › Download ZIP**).
2. Copia la carpeta `RaidCDCall` en `World of Warcraft/Interface/AddOns/`.
3. Si vas a pedir defensivos, descarga también [ExRT para 5.4.8](descargas/ExRT-2567-WoW-5.4.8.zip?raw=1) y copia su carpeta `ExRT` en la misma carpeta `AddOns`. Para solo recibir los avisos basta con RaidCDCall.
4. Cierra el juego por completo y vuelve a abrirlo (un `/reload` no basta la primera vez).
5. Escribe `/rcc test`: debe aparecer el icono de prueba.

## Cómo se usa

- **Pedir un defensivo** (líder o ayudante): en ExRT > Raid Cooldowns, haz clic en la línea del jugador y el hechizo. RaidCDCall activa solo la opción «clic en línea» de ExRT.
- **Recibirlo:** a quien le toca le aparece el icono del hechizo en pantalla, con quién lo pide y el aviso para tirarlo.
- **Mover el icono:** pulsa **Probar alerta** (o clic derecho en el botón del minimapa, o `/rcc move`) y arrastra el icono de prueba donde quieras. La posición se guarda. **Reiniciar** (pestaña Icono) lo devuelve al centro.

## Comandos (`/rcc` o `/raidcdcall`)

| Comando | Qué hace |
|---|---|
| `/rcc` | Abre la configuración |
| `/rcc test` | Muestra una alerta de prueba (se puede arrastrar) |
| `/rcc test 2` · `/rcc test 3` | Muestra 2 o 3 alertas para revisar cómo se apilan |
| `/rcc move` | Pone o quita la alerta de prueba para mover el icono |
| `/rcc on` · `off` | Activa o desactiva el addon |
| `/rcc lang es\|en\|ru\|pt\|auto` | Cambia el idioma |
| `/rcc reset` | Restaura los valores por defecto |

## Cambios respecto al original (2.1.1 → 2.2.5)

### 1. Funciona sin Exorsus Raid Tools
- En el original, ExRT era **obligatorio** (`## Dependencies: ExRT`): sin él, WoW no cargaba el addon y el jugador **no veía los avisos**.
- Ahora ExRT es **opcional** (`## OptionalDeps: ExRT`). Sin ExRT **no se pueden pedir** defensivos, pero **sí se reciben** los avisos con su icono en pantalla.
- El mensaje que sale sin ExRT ya no dice «el addon no hará nada», sino que explica que se pueden recibir los avisos (en los 4 idiomas).

### 2. Nueva forma de mover el icono: «Probar alerta»
- Se quitó la casilla **«Desbloquear para mover el icono»** y la vista previa fija.
- Ahora se mueve con la **alerta de prueba**: pulsas **Probar alerta**, arrastras el icono y la posición se guarda al soltarlo.
- La prueba dura **10 segundos** y **no se consume el tiempo mientras la arrastras**. Si termina mientras la estás arrastrando, se suelta y se guarda donde quedó.
- El botón **Probar alerta** cambia a **Quitar prueba** mientras hay una prueba en pantalla.
- La alerta de prueba muestra una línea extra: **«Arrastra para moverlo»**.
- El clic derecho del botón del minimapa y `/rcc move` ahora ponen o quitan la prueba.
- El botón **Reiniciar** (antes «Reiniciar posición») pasó a la pestaña **Icono** y devuelve el icono al **centro** de la pantalla.
- La posición inicial del icono es el centro de la pantalla (antes, 150 px por encima).

### 3. Alertas apiladas en columna
- Antes las alertas se colocaban **en fila hacia la derecha** (hasta 6), y el texto de una podía taparse con la siguiente.
- Ahora se apilan **en columna hacia abajo**, y cada una deja sitio a su texto (aviso, hechizo y quién lo pide).
- Máximo **3 alertas** a la vez (antes 6). Si llega otra, se quita la más antigua. La separación mínima entre alertas es de 20 px.
- `/rcc test 2` y `/rcc test 3` muestran varias alertas de prueba para revisar la separación.

### 4. Correcciones
- **Efecto de entrada:** se hace cambiando el tamaño del icono en lugar de `SetScale`, que desplazaba la alerta de su sitio.
- **Icono del hechizo:** si el cliente no conoce el hechizo principal, se busca el icono de sus variantes por especialización o por el nombre, antes de mostrar el signo de interrogación.
- **Colocación:** durante el primer medio segundo se recoloca la alerta, porque el alto del texto no siempre está listo en el primer fotograma.
- El **ancla** del icono es invisible, va en la capa `HIGH` y solo se puede agarrar mientras hay una prueba, así no bloquea clics en la pantalla.
- Una alerta real que reemplaza a una de prueba actualiza bien el botón Probar / Quitar prueba.

### 5. Textos
- Nuevos textos en los 4 idiomas (español, inglés, ruso y portugués): «Quitar prueba», «Reiniciar», «Arrastra para moverlo», el nuevo aviso sin ExRT y la ayuda de `/rcc test [2|3]`.
- El clic derecho del minimapa ahora dice «probar y mover el icono de alerta».

## Versiones

- **[`main`](../../tree/main)** — versión final **2.2.5** (modificada).
- **[`version-2.2.5`](../../tree/version-2.2.5)** — la misma versión 2.2.5.
- **[`version-2.1.1-original`](../../tree/version-2.1.1-original)** — versión original **2.1.1** de isaias4029, sin modificar.
