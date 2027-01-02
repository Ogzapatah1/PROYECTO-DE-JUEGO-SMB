# CONCEPTS.md — Conceptos acumulados

Cada concepto está escrito en palabras simples + un ejemplo del juego específicamente.
Cuando un concepto se entiende mejor con el tiempo, se expande o corrige la entrada.

Actualizado al cierre de sesión 2, 27 de diciembre de 2026. Estado actual: [README](../../README.md) y [SESSION](SESSION%20HANDOFF.md). Los ejemplos marcados como MVP son históricos.

---

## Lua

### Variables y tablas
**Qué es:** Una variable guarda un dato. Una tabla guarda muchos datos en una sola variable.
**En nuestro juego:** `player` es una tabla que guarda x, y, speed, sprite, animación — todo junto en un lugar.

### Funciones
**Qué es:** Un bloque de código con nombre que puedes ejecutar desde cualquier parte del programa.
**En nuestro juego:** `Input.isDown("jump")` es una función que pregunta si el botón de salto está presionado.

### Local vs Global
**Qué es:** `local` significa que la variable solo existe dentro del archivo o función donde fue creada. Sin `local`, existe en todo el programa (global).
**Por qué importa:** Con muchos archivos, las variables globales se pueden pisar entre sí sin querer. Usamos `local` casi siempre.

### Dot `.` vs Colon `:`
**Qué es:** Dos formas de llamar funciones.
- Punto `.` → función normal, no sabe quién la llama
- Dos puntos `:` → método, Lua pasa automáticamente `self` (el objeto que llama)
**En nuestro juego:**
- `Input.isDown("jump")` — punto, porque Input es único, no hay varias instancias
- `playerAnim:setState("walk")` — dos puntos, porque hay múltiples animaciones y cada una necesita saber que es ella misma

### Metatables y el patrón de clase
**Qué es:** Una manera de crear múltiples objetos independientes que comparten los mismos métodos pero tienen su propia data.
**En nuestro juego:** `playerAnim` y `enemyAnim` usan el mismo código de `Animation`, pero cada uno tiene su propio `currentState`. Si el jugador cambia a "walk", el enemigo no cambia.
**Cuándo se usa:** Cada vez que necesitamos más de una "instancia" de algo.

### `require()`
**Qué es:** Importa el código de otro archivo `.lua` y lo devuelve como una tabla (módulo).
**En nuestro juego:** `local Input = require("src/input")` carga todo el módulo Input.
**Importante:** Lua guarda el resultado en caché — si dos archivos hacen `require("src/input")`, el archivo solo se ejecuta una vez. Los dos reciben la misma tabla.

### Guard clauses (retorno temprano)
**Qué es:** Verificar condiciones de fallo al inicio de una función y hacer `return` inmediato. El código principal solo corre si todo está bien.
**En nuestro juego:** En `Animation:setState(name)`, si ya estamos en ese estado hacemos `return` de inmediato. Sin esto, la animación se reiniciaría al frame 1 cada frame y se vería congelada.
```lua
function Animation:setState(name)
    if self.currentState == name then return end  -- guard clause
    -- lógica real aquí
end
```

### Two-frame input (snapshot de dos frames)
**Qué es:** Guardar el estado del teclado de este frame Y del frame anterior. Comparándolos podemos detectar el momento exacto en que una tecla se presiona o se suelta.
**En nuestro juego:**
- `isDown` → tecla sostenida (caminar)
- `isPressed` → tecla recién presionada, solo un frame (saltar)
- `isReleased` → tecla recién soltada (cortar velocidad de salto)
**Por qué importa:** Sin esto, mantener X presionado haría saltar al personaje infinitamente cada frame.

---

## Love2D

### El game loop
**Qué es:** Love2D llama automáticamente tres funciones en orden, constantemente:
1. `love.load()` — se ejecuta una sola vez al inicio
2. `love.update(dt)` — se ejecuta cada frame, aquí va la lógica
3. `love.draw()` — se ejecuta cada frame después de update, aquí se dibuja
**En nuestro juego:** La física del jugador se calcula en `update`, el sprite se dibuja en `draw`.

### dt (delta time)
**Qué es:** El tiempo en segundos que pasó desde el último frame. Varía según qué tan rápido corre el juego.
**Por qué importa:** Si movemos al jugador `speed` píxeles por frame, va más rápido en computadoras rápidas. Si multiplicamos por `dt`, va igual de rápido en todas.
**En nuestro juego:** `player.x = player.x + player.speed * dt`

### conf.lua
**Qué es:** Archivo especial que Love2D lee ANTES que main.lua. Configura la ventana, resolución, título, y qué módulos cargar.
**En nuestro juego:** Define la ventana en 512×288 (16 tiles × 9 tiles a 32px por tile) y desactiva el módulo de physics ya que usamos bump.lua.

### love.graphics.setDefaultFilter
**Qué es:** Controla cómo Love2D escala las imágenes. "nearest" mantiene cada píxel como un cuadrado nítido. Sin esto, el pixel art se ve borroso al escalarlo.
**En nuestro juego:** Se llama en love.load() con "nearest", "nearest" antes de cargar cualquier imagen.

### Integrar velocidad con dt (física de jugador)
**Qué es:** La física por frames funciona en dos pasos:
1. La velocidad cambia por fuerzas aplicadas: `vy = vy + gravedad * dt`
2. La posición cambia por la velocidad: `y = y + vy * dt`
**En nuestro juego:** En `Player:update`, el orden exacto es: leer input → saltar → aplicar gravedad → mover → colisionar con el suelo. Si inviertes el orden, el juego se siente "pegajoso" o el personaje atraviesa el piso.

### Salto variable (cortar velocidad al soltar)
**Qué es:** El alto del salto se controla cortando la velocidad vertical a la mitad en el momento que sueltas la tecla. Mantener la tecla = salto completo; soltarla temprano = brinco corto.
**Por qué importa:** Es un detalle clásico de plataformeros que se siente muchísimo en el control. Se logra con el evento `isReleased`.
**En nuestro juego:**
```lua
if Input.isReleased("jump") and self.vy < 0 then
    self.vy = self.vy * JUMP_CUT  -- JUMP_CUT = 0.5
end
```

### Ancla del sprite en el centro + colisión con altura visual (MVP histórico)
**Qué es:** Nuestros sprites se dibujan desde su CENTRO (`draw` con origen en ox, oy). Cuando escalas un sprite, su ancho y alto visuales cambian, pero la física lógica no.
**Problema:** Si el suelo chequea con la mitad lógica (16px en un sprite de 32), pero el sprite dibujado mide 96px (32×3 de escala), los pies quedan hundidos en el piso.
**Solución (MVP):** Chequear el suelo con la altura VISUAL: `halfH = (height/2) * scale`. Los pies tocan exactamente la superficie.
**Estado posterior:** Ese atajo pertenecía al MVP. Hoy la caja lógica del jugador es 32×32 y usa top-left en bump; el centro se calcula al dibujar y la ampliación final vive en `display.lua`. Ver decisiones #006 y #016.

### La animación refleja el comportamiento
**Qué es:** No eliges la animación "por si acaso": eliges el estado según lo que de verdad pasó este frame. Es la regla que mantiene el sprite honesto con el gameplay.
**En nuestro juego:**
```lua
if not grounded then setState("jump")
elseif vx ~= 0 then setState(corriendo and "run" or "walk")
else setState("idle") end
```
Primero se decide el comportamiento (física), después la animación lo refleja.

---

## Librerías externas

### anim8
**Qué es:** Librería para manejar animaciones desde sprite sheets.
**Cómo funciona:** Le dices el tamaño de cada frame (ancho × alto) y cuántos frames tiene la animación. Avanza los frames automáticamente con el tiempo.
**En nuestro juego:** Cada animación del Pink Monster es un archivo PNG separado con todos los frames en una fila horizontal. anim8 recibe el tamaño del frame (32×32) y el número de columnas.
```lua
local grid = anim8.newGrid(32, 32, image:getWidth(), image:getHeight())
local anim = anim8.newAnimation(grid("1-6", 1), 0.1)  -- 6 frames, fila 1
```

### bump.lua
**Qué es:** Librería para detección de colisiones AABB (rectángulos). Maneja los casos borde difíciles como esquinas y tunneling.
**En nuestro juego:** Se usará para que el jugador colisione con los tiles del mapa. Pregunta "quiero moverme de A a B, ¿qué obstáculos encuentro?" y devuelve resultados precisos.

### STI (Simple Tiled Implementation)
**Qué es:** Librería para cargar mapas exportados desde el editor Tiled.
**En nuestro juego:** Carga el archivo `.lua` que exporta Tiled y dibuja los tiles en pantalla.

---

## Arte y assets

### Sprite strip (tira horizontal)
**Qué es:** Formato de spritesheet donde todos los frames de UNA animación están en una sola fila, de izquierda a derecha. Cada frame tiene exactamente el mismo tamaño.
**En nuestro juego:** Pink_Monster_Walk_6.png tiene 6 frames de 32×32 en una fila = imagen de 192×32px total.
**Por qué importa:** anim8 funciona perfectamente con este formato.

### Texture atlas (atlas de texturas)
**Qué es:** Formato alternativo donde muchos sprites de distintos tamaños están empaquetados en una imagen grande, con un archivo XML que describe la posición exacta de cada uno.
**En nuestro juego:** Los assets Kenney usaban este formato. Lo descartamos porque requería un loader custom y agregaba complejidad innecesaria en Phase 1.

### Quad (Love2D)
**Qué es:** La forma nativa de Love2D para recortar un rectángulo de una imagen más grande. Le dices: "de esta imagen, dame el rectángulo en x=64, y=0, ancho=32, alto=32".
**En nuestro juego:** anim8 crea Quads internamente. No necesitamos crearlos a mano con nuestros assets actuales.

### Estandarización Top-Left (x, y) en física y Bump
**Qué es:** Mantener las variables `x` e `y` de cada entidad representando la esquina superior izquierda de su caja de colisión (AABB).
**Por qué importa:** bump.lua y STI operan en coordenadas top-left. Si una entidad guardaba el centro en `x, y`, cada llamada a `world:move()` producía un desplazamiento involuntario. Estandarizar top-left simplifica bump y STI, requiriendo solo desplazar el origen `+ width/2, + height/2` al dibujar la animación.

### Hot-Reload en vivo (love.keypressed)
**Qué es:** Volver a invocar la función de carga (`loadGame()`) mediante un atajo de teclado sin cerrar la aplicación.
**En nuestro juego:** R relee el Lua del nivel actual (1.1 o 1.2), reconstruye STI/bump y restaura tres vidas. Cambiar código/configuración sí requiere relanzar el juego.

### Suite de Selftests Progresiva
**Qué es:** Un arnés de pruebas automatizado dividido en módulos. Hay 26 suites, incluida pausa; consultar [la lista actual](../../src/selftest/TESTING.md). Un resultado anterior no verifica automáticamente cambios posteriores en mapas.
**Por qué importa:** Permite validar de forma aislada cada subsistema. Si algo falla, el reporte indica exactamente qué módulo romper y por qué.

### Archivo Fuente (.tmx) vs Archivo Exportado (.lua) en Tiled
**Qué es:** El archivo editable es TMX (XML); nuestro loader consume una exportación con tablas Lua.
**Por qué importa:** Guardar solo el TMX no cambia lo que carga el juego. Exportar no añade comportamiento: las reglas de enemigos y hazards siguen en sus módulos Lua.

### Repetición de Exportación en Tiled ("Repeat last export on save")
**Qué es:** Opción de Tiled (`Preferences -> General -> Repeat last export on save`) que automatiza la exportación.
**En nuestro juego:** Una vez fijado el destino y activada la opción en **Edit > Preferences > General**, Ctrl+S guarda el TMX y repite su exportación Lua. R recarga ese nivel. Embed tilesets y Detach templates resuelven recursos compartidos para el loader.

### Relación de Escala del Viewport (`CAMERA_SCALE`)
**Qué es:** La fórmula que determina cuántos tiles se observan simultáneamente en la ventana.
**Fórmula:** $\text{Tiles Visibles (Ancho)} = \frac{\text{Ancho Lógico (px)}}{\text{CAMERA\_SCALE} \times \text{Tile Size (px)}}$. La ventana física puede ser mayor sin alterar esta cuenta.
**En nuestro juego:** A 512×288px y tiles de 32px:
- `scale = 3` → $512 / 96 = 5.3$ tiles de ancho.
- `scale = 2` → $512 / 64 = 8.0$ tiles de ancho.
- `scale = 1.5` → $512 / 48 = 10.6$ tiles de ancho.
- `scale = 1` → $512 / 32 = 16$ tiles de ancho; este es el valor actual de `main.lua`.

### Estados del juego (`gameState`)
**Qué es:** Una variable que indica qué parte del flujo está activa: `stage_select`, `playing`, `died`, `game_over`, `stage_finished`, `no_more_stages` o `ending`.
**En nuestro juego:** Solo `playing` actualiza movimiento/hazards. Daño resta una vida; `died` espera 2 segundos y `game_over` espera 3. `stage_finished` ofrece C (siguiente), R (repetir), S (selector) y F (salir). Continuar conserva vidas; repetir restaura tres.

### Estados de comportamiento del Dude Monster
**Qué es:** Cada enemigo guarda su propio estado `patrol` o `attack`. La patrulla recorre terreno seguro; el ataque se activa al acercarse el jugador y se desactiva cuando se aleja más, evitando cambios rápidos de estado.
**En nuestro juego:** `src/ai/dude_monster.lua` decide dirección y velocidad. `src/entities/enemy.lua` consulta el suelo por delante en `bump.lua`: en patrulla gira ante huecos y en ataque espera en el borde si el jugador está al otro lado. La patrulla usa 30 px/s y animación `walk`; el ataque usa hasta 45 px/s y `run`. `enemy.lua` mantiene gravedad, colisión de terreno de 32×32 y caja de contacto de 20×24. `src/gameplay.lua` procesa el contacto y da prioridad a la meta en un mismo frame.

### Múltiples puntos de aparición en Tiled
**Qué es:** Varios objetos Point con el mismo nombre dentro del layer `spawn` permiten colocar varias instancias del mismo enemigo sin fijar sus coordenadas en el código.
**En nuestro juego:** `Tilemap.getSpawns(map, "dude_monster_spawn")` recoge cada punto del nivel 1.1; `main.lua` crea y restaura un Dude Monster por punto. Cada `(x, y)` marca la esquina superior izquierda de su caja de terreno de 32×32: la caja entera debe quedar sobre suelo y fuera de tiles sólidos al aparecer. Tras editar `level_1_1.tmx`, se exporta `level_1_1.lua` y se pulsa `R` para recargar el juego.

---

### Frame, silueta e hitbox
El canvas de una imagen, sus píxeles visibles y su zona de contacto pueden diferir. Pink tiene frames 32×32 aunque su silueta sea estrecha. El pincho tiene PNG 32×32, arte en los 16 inferiores y daño 20×12 en offset (6,20). Reducir daño permite roces tolerantes sin redibujar.

### Dibujo procedural
Crear el aspecto con operaciones de dibujo en vez de cargar un PNG. Fire Bar y plataforma de madera usan rectángulos/colores en `src/obstacles`; Tiled guarda puntos y parámetros.

### Render lógico y ampliación final
`display.lua` dibuja a un canvas 512×288 y amplía a 1280×720 (2.5×) con nearest. Los píxeles alternan entre 2 y 3 píxeles físicos; cámara, físicas e hitboxes siguen en unidades lógicas.

### Configuración por instancia
Cada objeto conserva sus valores aunque comparta código. Dos Fire Bars pueden tener longitudes/direcciones distintas; dos plataformas, velocidades/distancias distintas. Editar el objeto colocado en Tiled afecta ese encuentro; editar el template cambia defaults compartidos.

### Activación de encuentros
Owlet espera hasta entrar en cámara por primera vez para no caer antes de ser visto. Después sigue activo fuera de pantalla y continúa ignorando huecos.

### Rotación y colisión circular
Para una bola a distancia `r`: `x = cx + cos(angle)*r`, `y = cy + sin(angle)*r`. La velocidad en grados/s de Tiled se convierte a radianes. Comprobar el arco barrido evita saltar sobre el jugador entre frames rápidos.

### Plataforma de una vía y transporte
Una superficie que detiene una caída desde arriba y permite subir desde abajo. `Player.filter` usa velocidad vertical y posición de los pies. El desplazamiento real del deck se suma mediante bump antes de caminar; saltar separa al jugador. Un único soporte por frame evita transporte doble.

_(Los nuevos conceptos se agregan a medida que aparecen en las sesiones)_


## Conceptos aplicados en sesión 2

**Imagen de editor frente a entidad runtime:** el template visual muestra dónde
poner el enemigo/item. Antes de renderizar, el loader convierte el anchor de la
imagen en el usado por física. La imagen no debe quedar como copia estática.

**Inventario frente a efecto activo:** tener cherries guardadas no implica tener
poder activo. Un pickup activa 30s si el timer está apagado; durante ese timer,
otro pickup suma stock. A consume stock para activar. El inventario sobrevive
muertes/retries/niveles; el timer no. El fin del run vacía el inventario tras 3s.

**Estado de vida, intento y run:** una vida termina con una muerte; un retry
repone tres vidas y consume uno de dos continues compartidos. Cambiar etapa o
recargar no repone el presupuesto. Tras nueve vidas base, Game Over → selector.

**Arte grande frente a collider:** un monstruo dibujado más grande no cambia su
física por sí solo. Frames, silueta, hitbox, ancla Tiled y espacio del escenario
necesitan un diseño conjunto. Será relevante al aprender pixel art para el giro
corrupto/menos cute desde 2.1 y los monstruos/escenarios futuros más grandes.

## Concepts applied in Session 3

**Sprite frame versus visible artwork:** PixelLab exported 64px cells, but the
visible creature occupied roughly 35×40–42px. Transparent padding could be
cropped into 48px game frames without scaling the artwork. Feet were aligned;
terrain/contact boxes were chosen separately.

**Reusable narrative trigger:** text is data with a condition, delay and
duration, rather than a special instruction hardcoded into enemy AI. A
visibility trigger follows the camera and the enemy instead of an assumed X.

**Spawn identity versus current position:** enemies can chase. Original spawn
coordinates distinguish encounter waves even after movement; current frame
bounds determine whether the creature is visible.

**Expectation and pacing:** finished 2.1 breaks expectations established by
cute World 1. A normal 2.3 between mutations is deliberate uncertainty, not
missing progression. Exact future mechanics remain design work.


## Escenas y decisiones en la novela visual · 31 de diciembre de 2026

Una escena reúne una ilustración, las frases y el camino para salir de ella.
En `castle_encounter.lua`, `chamber` permite escuchar a la criatura o seguir
de largo. Escuchar lleva a `revelation`. Allí Pink puede retirar la mano o
sacar la espina. Solo esta última acción abre la posibilidad de viajar juntos.

La partida y la conversación tienen estados distintos. Al pulsar V, el nivel
espera mientras se lee la historia. R vuelve a cargar el guion y reinicia las
decisiones de la prueba. Al salir, el nivel continúa desde donde se quedó.
[Guía de edición](../Systems/EDITING_CASTLE_ENCOUNTER.md).
