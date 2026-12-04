# RaidCDCall

Avisos de defensivos para la banda en **World of Warcraft 5.4.8** (Mists of Pandaria, `Interface 50400`).

Cuando el líder o un ayudante pide un defensivo desde **ExRT > Raid Cooldowns**, RaidCDCall:

- **avisa a la banda** con un mensaje (aviso de banda si eres líder o ayudante),
- **susurra al jugador** el hechizo que tiene que tirar,
- y **le muestra en pantalla el icono del hechizo** con el aviso «¡TÍRALO YA!» a quien tenga el addon.

> **Versión 2.2.5 — versión modificada** del addon original de **[isaias4029](https://github.com/isaias4029)** (Vörn Technologies). Ver [créditos](#creditos) y [cambios](#cambios).

![RaidCDCall 2.2.5 en WoW 5.4.8](docs/captura-juego.png)

*Alerta de prueba con «Aura de devoción» («Arrastra para moverlo») y la ventana de configuración con el botón «Quitar prueba».*

## Descargas

| | Qué es | Descarga directa | Cómo se instala |
|---|---|---|---|
| **1** | **RaidCDCall 2.2.5** — el addon. Funciona solo: con él ya recibes los avisos. | [RaidCDCall-main.zip](https://github.com/supermoko/RaidCDCall/archive/refs/heads/main.zip) | [Ir a la instalación ↓](#instalar-raidcdcall) |
| **2** | **Exorsus Raid Tools (ExRT) 2567** — *adicional*, solo para el líder y los ayudantes que piden defensivos. | [ExRT-2567-WoW-5.4.8.zip](descargas/ExRT-2567-WoW-5.4.8.zip?raw=1) | [Ir a la instalación ↓](#instalar-exrt) |
| **3** | **Configuración de ExRT** — *opcional*, Raid Cooldowns ya configurado y colocado. | [Configuracion-ExRT-5.4.8.zip](descargas/Configuracion-ExRT-5.4.8.zip?raw=1) | [Ir a la instalación ↓](#instalar-configuracion) |

## Índice

- **RaidCDCall**
  - [Instalación](#instalar-raidcdcall)
  - [Cómo se usa](#como-se-usa)
  - [Comandos](#comandos)
  - [Cambios respecto al original](#cambios)
- **Instalaciones adicionales**
  - [Exorsus Raid Tools (ExRT)](#instalar-exrt)
  - [Configuración de ExRT ya hecha](#instalar-configuracion)
- [Créditos](#creditos) · [Versiones](#versiones)

---

# Parte 1 · RaidCDCall

<a id="instalar-raidcdcall"></a>
## Instalación

1. Descarga [RaidCDCall-main.zip](https://github.com/supermoko/RaidCDCall/archive/refs/heads/main.zip).
2. Ábrelo y copia la carpeta **`RaidCDCall`** (la que está dentro de `RaidCDCall-main`) en `World of Warcraft\Interface\AddOns\`.
3. Cierra el juego por completo y vuelve a abrirlo (un `/reload` no basta la primera vez).
4. Escribe `/rcc test`: debe aparecer el icono de prueba.

Con esto ya **recibes** los avisos. Solo el líder y los ayudantes que quieran **pedir** defensivos necesitan además [ExRT](#instalar-exrt).

<a id="como-se-usa"></a>
## Cómo se usa

- **Recibir un aviso:** cuando te piden un defensivo, aparece en pantalla el icono del hechizo, quién lo pide y el aviso para tirarlo.
- **Mover el icono:** pulsa **Probar alerta** (o clic derecho en el botón del minimapa, o `/rcc move`) y arrastra el icono de prueba donde quieras. La posición se guarda. **Reiniciar** (pestaña Icono) lo devuelve al centro.
- **Configuración:** `/rcc` o el botón del minimapa. Pestañas **General** (avisos, susurros, idioma), **Icono** (tamaño, segundos visible, sonido) y **Mensajes** (textos de los avisos).
- **Pedir un defensivo** (líder o ayudante, con ExRT): en ExRT > Raid Cooldowns, haz clic en la línea del jugador y el hechizo. RaidCDCall activa solo la opción «clic en línea» de ExRT.

<a id="comandos"></a>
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

<a id="cambios"></a>
## Cambios respecto al original (2.1.1 → 2.2.5)

Resumen por versión en [CHANGELOG.md](CHANGELOG.md).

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

---

# Parte 2 · Instalaciones adicionales

<a id="instalar-exrt"></a>
## Exorsus Raid Tools (ExRT) — para pedir defensivos

Solo lo necesitan **el líder y los ayudantes** que van a pedir defensivos. Para recibir los avisos no hace falta.

1. Descarga [ExRT-2567-WoW-5.4.8.zip](descargas/ExRT-2567-WoW-5.4.8.zip?raw=1) (versión 2567, compatible con WoW 5.4.8).
2. Copia la carpeta **`ExRT`** del zip en `World of Warcraft\Interface\AddOns\`, junto a `RaidCDCall`.
3. Cierra el juego por completo y vuelve a abrirlo.
4. Abre *Interfaz > AddOns > Exorsus Raid Tools > Raid cooldowns* y activa las columnas y los hechizos que quieras ver, o usa la [configuración ya hecha](#instalar-configuracion).

<a id="instalar-configuracion"></a>
## Configuración de ExRT ya hecha — opcional

Si no quieres configurar ni colocar las columnas de **Raid Cooldowns** a mano, puedes usar esta configuración. Necesita [ExRT](#instalar-exrt) instalado. Así quedará en pantalla:

![Columnas de Raid Cooldowns con la configuración incluida](docs/configuracion-exrt.png)

| Columna | Dónde aparece | Hechizos |
|---|---|---|
| **1 · Defensivos de banda** | arriba a la izquierda | Tranquilidad, Abrazo vampírico, Aura de devoción, Zona antimagia, Palabra de poder: barrera, Himno divino, Bomba de humo, Grito de reunión, Tótem Enlace de espíritu, Tótem Marea de sanación, Estandarte desmoralizador, Evitar daño |
| **3 · Ofensivos** | arriba, junto a la columna 1 | Secretos del oficio, Estandarte de calavera, Tótem Látigo de tormenta |
| **2 · Defensivos externos** | abajo a la derecha (izquierda) | Mano de sacrificio, Supresión de dolor, Espíritu protector, Corteza de hierro, Vigilancia, Capullo de vida |
| **4 · Resurrecciones en combate** | abajo a la derecha (centro) | Renacer, Reencarnación, Piedra de alma, Resucitar aliado, Agarre de Sanguinario |
| **5 · Maná y utilidad** | abajo a la derecha (derecha) | Tótem Marea de maná, Estimular, Himno de esperanza, Revivir, Tótem Caminar con el viento |

Todas las columnas tienen activado el **clic en línea**, que es lo que usa RaidCDCall para pedir el defensivo.

**Cómo instalarla**
1. Descarga [Configuracion-ExRT-5.4.8.zip](descargas/Configuracion-ExRT-5.4.8.zip?raw=1).
2. **Cierra el juego por completo.**
3. Ve a `World of Warcraft\WTF\Account\TU_CUENTA\SavedVariables\`.
4. Si ya tienes un `ExRT.lua` ahí, **haz una copia** (por ejemplo, renómbralo a `ExRT.lua.bak`): este archivo **reemplaza** toda tu configuración de ExRT.
5. Copia el `ExRT.lua` del zip en esa carpeta y abre el juego.

**A tener en cuenta**
- Las fuentes de las columnas son las de **ElvUI** y **Details**. Si no usas esos addons, cambia la fuente en *Raid cooldowns › Appearance › Font*.
- Las posiciones son las de la pantalla del autor. Con otra resolución o escala de interfaz pueden quedar algo desplazadas; se mueven desde las opciones de ExRT.
- Además de Raid Cooldowns, trae la posición de la barra de marcas, la nota y el aviso de banda lista, y el botón del minimapa. **No incluye** notas, registros de combates ni nombres de jugadores.

---

<a id="creditos"></a>
## Créditos

- **Autor original:** [isaias4029](https://github.com/isaias4029) — Vörn Technologies. Idea, diseño y todo el código base del addon (versión 2.1.1): integración con ExRT Raid Cooldowns, avisos de banda y susurros, mensajes de addon entre jugadores, alerta con icono, ventana de configuración, botón del minimapa, 4 idiomas y la marca Vörn Technologies.
- **Modificaciones (2.2.0 – 2.2.5):** [supermoko](https://github.com/supermoko).
- **Exorsus Raid Tools (ExRT):** de **ykiigor**. Aquí se incluye la versión 2567 para WoW 5.4.8 sin modificar, solo para facilitar la descarga; todo el mérito de ExRT es de su autor.

El crédito y el logo de Vörn Technologies se mantienen dentro del addon (ventana de configuración y Interfaz > AddOns).

<a id="versiones"></a>
## Versiones

- **[`main`](../../tree/main)** — versión final **2.2.5** (modificada).
- **[`version-2.2.5`](../../tree/version-2.2.5)** — la misma versión 2.2.5.
- **[`version-2.1.1-original`](../../tree/version-2.1.1-original)** — versión original **2.1.1** de isaias4029, sin modificar.
