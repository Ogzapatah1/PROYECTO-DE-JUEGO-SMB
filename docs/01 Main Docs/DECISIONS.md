# DECISIONS.md — Log de decisiones técnicas

**Actualización 22 de diciembre de 2026:** decisiones #001–#020. Dos niveles, selector inicial, ventana 2×, pinchos 20×12, Fire Bars y plataformas procedurales; **603/603 comprobaciones en 19 suites** tras los ajustes posteriores al cierre. Los valores anteriores de cada entrada describen su hito original. Consultar [SESSION.md](SESSION%20HANDOFF.md) y [el resumen de sesión](../Sessions/SESSION_2026-12-22.md).

Cada vez que aparece una bifurcación técnica importante, se documenta aquí
antes de decidir. El objetivo es no elegir basado en lo primero que encontramos,
sino evaluar opciones con criterio claro.

---

## #001 — Sprites y compatibilidad con anim8

**Fecha:** Mayo 2026
**Estado:** ✅ Resuelta

**Situación:**
Los primeros sprites evaluados (Kenney aliens) usaban archivos XML para describir
frames en posiciones arbitrarias dentro del sheet. anim8 espera una grilla uniforme.

**Opciones evaluadas:**

| Opción | Pros | Contras |
|--------|------|---------|
| A) Buscar sprites en formato de tiras horizontales | Zero fricción con anim8, más simple | Requiere encontrar assets con el estilo correcto |
| B) Escribir un atlas loader custom (src/atlas.lua) | Compatible con cualquier XML atlas | Más complejidad, más código que aprender en Phase 1 |
| C) Reorganizar sheets manualmente en Aseprite | Control total | Requiere dominar Aseprite antes de tener el juego funcionando |

**Decisión:** Opción A — Se evaluaron los assets Kenney (XML atlas, 128×128px) y se
descartaron. Se adoptaron los sprites Pink Monster que usan tiras horizontales
(un archivo por animación, todos los frames en fila 1), directamente compatibles
con anim8. No se necesita atlas loader.

**Resultado:** anim8 se mantiene. Cada estado de animación es un archivo PNG separado.
La grilla anim8 siempre es fila 1, N columnas según el número de frames del archivo.

---

## #002 — Dirección de arte del juego

**Fecha:** Mayo 2026
**Estado:** ✅ Resuelta

**Situación:**
Se evaluaron dos sets de assets con estilos y formatos completamente distintos.
Había que elegir uno antes de escribir el sistema de animación.

**Opciones evaluadas:**

| Opción | Estilo | Tamaño | Formato | Problema |
|--------|--------|--------|---------|----------|
| A) Kenney Alien Characters + Ground tiles | Cartoon suave, colorido | 128×256px personaje, 128×128 tiles | XML atlas | Escala enorme, requiere atlas loader, atlas no compatible con anim8 |
| B) Pink Monster + Cave Tileset | Pixel art oscuro, cohesivo | 32×32 ambos | Tiras horizontales | Ninguno relevante |

**Criterio de decisión:**
- Consistencia visual entre personaje y mundo
- Compatibilidad directa con anim8 sin código extra
- Escala apropiada para ventana 512×288

**Decisión:** Opción B — Pink Monster + Cave Tileset.

**Resultado:**
- Personaje: 32×32px, 13 archivos de animación (ver PROGRESS.md para inventario)
- Tiles: 32×32px, sheet 320×192 (grilla 10×6 = 60 tiles)
- Ventana 512×288: 16 tiles ancho × 9 tiles alto (proporciones exactas del NES Mario)
- anim8 compatible directamente, sin atlas loader

---

## #003 — Arquitectura de animation.lua: un sheet vs múltiples archivos

**Fecha:** Mayo 2026
**Estado:** ✅ Resuelta

**Situación:**
animation.lua fue escrito asumiendo un único spritesheet con un estado por fila.
Los assets reales del Pink Monster usan un archivo PNG separado por cada estado
de animación. Hay que decidir cómo adaptar el módulo.

**Opciones evaluadas:**

| Opción | Pros | Contras |
|--------|------|---------|
| A) Mantener diseño actual (un sheet, múltiples filas) | Sin cambios en el código existente | Requeriría combinar todos los PNGs en un sheet manualmente |
| B) Reescribir para múltiples archivos (una imagen por estado) | Usa los assets tal como vienen, más simple de extender | Requiere reescribir animation.lua |

**Decisión:** Opción B — Reescribir animation.lua.
La interfaz pública (setState, update, draw) no cambia.
Solo cambia la implementación interna y la forma en que se definen los estados.

**Resultado:** ✅ Implementado en Sesión 3. `Animation.new(states)` recibe ahora una
tabla con `path`, `frames`, `duration` y carga un PNG por estado. Detalle técnico
importante descubierto al implementar: la llamada a la grilla de anim8 es
`grid("1-N", 1)` — primero van las COLUMNAS y después la FILA. Escribir
`grid(1, N)` selecciona la fila N y rompe la animación.

---

## #004 — Quién define los estados de animación y cómo anclar la física

**Fecha:** Septiembre 2026
**Estado:** ✅ Resuelta

**Situación:**
Al crear el player MVP aparecieron dos pequeñas bifurcaciones:
1. La tabla de estados de animación (idle/walk/run/jump) podía vivir en main.lua
   (como en el test harness) o dentro de player.lua.
2. El sprite se dibuja a escala 3× desde su CENTRO, pero la física usa lógica
   sin escala. El chequeo de suelo usaba medio-alto lógico (16px), lo que hacía
   que los pies del sprite quedaran hundidos en el piso 96×3−96 = 32px.

**Opciones evaluadas (estados):**

| Opción | Pros | Contras |
|--------|------|---------|
| A) Definir los estados en main.lua y pasarlos al player | main controla todo | main sabe detalles del player, se rompe el encapsulamiento |
| B) Que player.lua defina y construya su propia animación | El player es autosuficiente; los enemigos copiarán el molde | Nada importante |

**Opciones evaluadas (ancla de física):**

| Opción | Pros | Contras |
|--------|------|---------|
| A) Física en píxeles lógicos (32×32), dibujar compensando | Separa mundo real de visual | Compensación frágil, confusa |
| B) Física y chequeos usando la altura VISUAL escalada | Los pies tocan exactamente el suelo | Las velocidades se expresan en píxeles escalados |

**Decisión:** Opción B en ambos casos.
- `player.lua` define `animStates` y construye su propia `Animation` en `new()`.
- El ground check usa `halfH = (height/2) * scale` (altura visual). La escala es
  una constante `SCALE` dentro de player.lua.

**Resultado:** El MVP se ve correcto (pies pegados al suelo) y el player es
autosuficiente. Al introducir bump.lua (Fase 2) se revisará: la física de bump
debería usar una caja lógica y la escala deberá volver a evaluarse.

---

## #005 — Coordenadas del mundo, ancla bump y reformat de cámara

**Fecha:** Septiembre 2026
**Estado:** ✅ Resuelta

**Situación:**
Al integrar Phase 2 (STI + bump + cámara) aparecieron tres bifurcaciones técnicas:

1. **Coordenadas del mundo**: el player MVP usaba unidades escaladas (SCALE=3)
   con la física mezclada con la escala visual. Al introducir un tilemap real,
   hay que decidir si el mundo usa píxeles-de-tile (1 tile = 32px) o píxeles escalados.

2. **Ancla de la caja de colisión en bump**: bump workIn los rectángulos con
   esquina superior izquierda (x, y, w, h), pero nosotros guardamos la posición
   del player como CENTRO del sprite. Hay que traducir entre ambos.

3. **Cámara**: HUMP camera fue elegida en Phase 1, pero STI's `map:draw(tx,ty,sx)`
   aplica su PROPIA transformación de cámara (translate + scale sobre un canvas).
   Usar HUMP camera `attach()` y también `map:draw()` causa doble transformación.

**Opciones evaluadas:**

| Opción | Pros | Contras |
|--------|------|---------|
| (1A) Mundo en píxeles-de-tile (32px), zoom solo visual | Consistente con STI/bump, mapa y player comparten espacio | Requiere mover zoom a la cámara |
| (1B) Mantener unidades escaladas del MVP | Sin cambios | Inconsistente: bumps/tiles en 32px vs player en 96px |
| (2A) Convertir centro→top-left al llamar bump, guardar como centro | APIs públicas (`player.x/y`) siguen siendo centro | Traducción en cada llamada |
| (2B) Guardar top-left directamente | Sin conversión | Rompe draw (que espera centro) y HUD |
| (3A) HUMP camera + map:draw dentro de attach | "A la lettre" del plan | Doble transformación, mapa mal dibujado |
| (3B) Cámara simple OWN (x,y,scale) + map:draw(tx,ty,sx) | Consistente con STI | HUMP queda sin usar |

**Decisión:**
- **(1) A** — Mundo en píxeles-de-tile: player.width/height = 32, gravedad/velocidad
  en px (lógicos). El zoom (3) vive SOLO en la cámara.
- **(2) A** — El player guarda `x, y` como centro; al meter al world de bump se
  convierte a top-left (`x - w/2`). `world:move` devuelve top-left, se reconvierte
  a centro.
- **(3) B** — Se descarta HUMP camera a favor de una `src/camera.lua` propia que
  calcula `x, y, scale`. STI's `map:draw(tx, ty, scale)` maneja el transform del
  mundo; el player se dibuja con el mismo transform manual (translate al centro de
  la pantalla, scale, translate -camera).

**Resultado:** MUY IMPORTANTE — STI cargaba con `encoding = "csv"` pero en mapas
`.lua` espera `data = { ... }` (tabla Lua). Eso causó el error fatal
`attempt to index field 'data' (a number value)`. Fix: `encoding = "lua"` + `data` como tabla.
El juego ahora carga: mapa + player + colisión + cámara funcionando.

---

## #006 — Estandarización de Coordenadas Top-Left en Entidades y Bump

**Fecha:** Septiembre 2026
**Estado:** ✅ Resuelta

**Situación:**
En la Sesión 4, `Player.new` registraba la caja de colisión en bump restando `x - 16, y - 16`, pero `Player:update` llamaba a `world:move(self, goalX, goalY)` pasando las coordenadas del CENTRO. bump.lua interprete `goalX, goalY` como la esquina superior izquierda (top-left). Esto causaba un desplazamiento progresivo de 16px por fotograma que corrompía la física y la detección de suelo.

**Opciones evaluadas:**

| Opción | Pros | Contras |
|--------|------|---------|
| A) Convertir explícitamente entre centro y top-left en cada llamada a `world:move` | Mantiene `self.x, self.y` como centro del sprite | Frágil, propuesto a errores de duplicación u omisión en nuevas entidades |
| B) Estandarizar `self.x, self.y` como Top-Left en toda la entidad | Consistente con bump, STI y LÖVE2D por defecto; simplifica las matemáticas | Requiere dibujar el sprite desplazado `+ width/2, + height/2` |

**Decisión:** Opción B — Estandarizar `self.x, self.y` como Top-Left en la clase `Player` y futuras entidades.
- `world:add(self, self.x, self.y, self.width, self.height)`
- `world:move(self, goalX, goalY)` usa directamente `self.x + self.vx * dt`
- `Player:draw()` pasa `self.x + self.width/2, self.y + self.height/2` a `Animation:draw`
- `camera:update()` sigue al centro `player.x + player.width/2, player.y + player.height/2`

**Resultado:** Se elimina por completo el descalce de colisión. La gravedad, caídas, aterrizajes y deslizamiento por paredes funcionan de forma determinista.

---

## #007 — Suite de Selftests Progresivos y Hot-Reload de Mapa

**Fecha:** Septiembre 2026
**Estado:** ✅ Resuelta

**Situación:**
Para verificar rápidamente la física, el mapa, la cámara y el cargador de mapas sin depender de pruebas manuales exhaustivas cada vez, se necesitaba un arnés de pruebas automatizado y una forma rápida de iterar diseños en Tiled.

**Decisión:**
1. **Dispatcher de Selftests `--test`**: Permite ejecutar tests modulares aislados (`input`, `animation`, `player`, `tilemap`, `bump`, `camera`, `full`) o combinados separando por comas.
2. **Hot-Reload (`R` key)**: En `main.lua`, presionar `R` ejecuta `loadGame()`, releyendo la exportación `.lua` de Tiled al instante sin cerrar el juego.
3. **`t.console = true`**: Habilitado en `conf.lua` para que la salida de pruebas imprima directamente en la consola de Windows (`lovec.exe`).

**Resultado:** 157 checks probados al 100% PASS (0 fallos). Iteración ultra-rápida de niveles al editar en Tiled y presionar `R`.

---

## #008 — Escala del Viewport (`CAMERA_SCALE`) y Tuning de Física de Salto (`JUMP_SPEED`)

**Fecha:** Septiembre 2026
**Estado:** ✅ Resuelta

**Situación:**
1. Con `CAMERA_SCALE = 3` en una ventana de 512×288, el viewport visible era de solo 5.3×3 tiles, sintiéndose demasiado cercano e impidiendo ver el nivel por venir.
2. `JUMP_SPEED = -300` alcanzaba una altura máxima teórica de $300^2 / 1400 \approx 64.28\text{px}$ (apenas 2.0 tiles), lo que provocaba que en la física por fotogramas el jugador chocara contra el borde superior de obstáculos de 2 tiles (64px) de alto en lugar de superarlos y aterrizar sobre ellos.

**Decisión:**
1. Modificar `CAMERA_SCALE = 2` en `main.lua`. Esto amplía la visibilidad a 8×4.5 tiles por pantalla sin distorsionar la física ni el pixel art.
2. Ajustar `JUMP_SPEED = -340` en `src/entities/player.lua`. Esto incrementa la altura máxima de salto a ~82.5px (~2.58 tiles), permitiendo superar obstáculos de 2 tiles limpiamente al mantener presionada la tecla de salto.

**Resultado:** El viewport muestra un área de juego mucho más amplia y cómoda, y el jugador puede saltar y aterrizar con precisión sobre plataformas de 2 tiles de altura.

**Estado posterior:** La versión actual de `main.lua` usa `CAMERA_SCALE = 1` con un mapa de 80×11 tiles. `JUMP_SPEED = -340` sigue vigente. El valor 2x anterior queda documentado aquí como decisión histórica.

---

## #009 — Interacción entre jugador y Dude Monster

**Fecha:** Septiembre 2026
**Estado:** ✅ Resuelta

**Situación:** Ya existía un Dude Monster que se animaba, aplicaba gravedad, colisionaba con el terreno y caminaba hacia el jugador. El juego también tenía 3 vidas, muerte por foso, respawn, game over y fin de etapa. Las entidades usaban `cross`, por lo que se atravesaban sin activar la muerte.

**Opciones evaluadas:** muerte al tocarlo, derrota mediante salto u otra regla. Para esta versión se eligió muerte con cualquier contacto; derrotar al enemigo queda para una posible etapa posterior.

**Decisión:** Reducir la velocidad horizontal del Dude Monster de 60 a 45 px/s. Tras mover jugador y enemigo, comprobar el solapamiento de sus cajas de 32×32. Cualquier contacto activa el mismo sistema de muerte que el foso y resta una sola vida. Si el jugador llega al final de la etapa y toca al enemigo en el mismo frame, prevalece la finalización de la etapa.

**Resultado:** `src/gameplay.lua` centraliza la prioridad de fin de etapa, el contacto, la pérdida de vida y los temporizadores de recuperación. `main.lua` usa estas reglas y conserva el respawn existente. Las pruebas automáticas cubren estas transiciones; el ajuste fino de la sensación de juego queda para partidas completas.

**Estado posterior:** La caja usada para contacto con el jugador se redujo a 20×24 dentro de la caja de terreno de 32×32; la colisión con tiles no cambió. La velocidad de 45 px/s ahora corresponde al estado de ataque; la patrulla usa 30 px/s (ver #011). La prioridad de la meta y el sistema de vidas se conservan.

---

## #010 — Múltiples apariciones de Dude Monster desde Tiled

**Fecha:** Septiembre 2026
**Estado:** ✅ Resuelta

**Situación:** El juego creaba un solo enemigo con una distancia aleatoria respecto al jugador. Eso impedía diseñar encuentros precisos en el nivel 1.1.

**Decisión:** Usar objetos Point llamados `dude_monster_spawn` en el layer `spawn` de Tiled, junto al `player_spawn` existente. `Tilemap.getSpawns` devuelve todos los puntos coincidentes; `main.lua` crea un enemigo por punto y los recrea en esas posiciones tras una muerte o recarga. Sin puntos, no se crea ningún Dude Monster. Las coordenadas indican la esquina superior izquierda de su caja de terreno de 32×32.

**Resultado:** El nivel 1.1 comienza con puntos en `(320, 256)` y `(672, 256)`. El diseñador puede duplicarlos, moverlos o quitarlos en Tiled, exportar a `.lua` y usar `R` para recargar. La geometría del `.tmx` resalvado y la exportación `.lua` se compararon antes de editar; coincidían en los 880 tiles.

**Estado posterior:** El mapa actual usa cuatro puntos, colocados sobre terreno seguro según #012. Las dos coordenadas anteriores documentan la primera implementación, no las posiciones actuales.

---

## #011 — Patrulla y ataque seguro del Dude Monster

**Fecha:** Septiembre 2026
**Estado:** ✅ Resuelta

**Situación:** Al perseguir al jugador constantemente, los Dude Monsters podían caminar hacia un foso y caer antes de encontrarlo. También se quería conservar la posibilidad de dar comportamientos distintos a enemigos futuros.

**Decisión:** Guardar `behaviorState` por instancia (`patrol` o `attack`). Las decisiones de dirección, velocidad y cambio de estado viven en `src/ai/dude_monster.lua`; `src/entities/enemy.lua` consulta el terreno por delante mediante `bump.lua` y aplica movimiento, gravedad, colisión y animación. La patrulla comienza hacia la izquierda a 30 px/s y gira antes de un hueco o al topar con una pared. El ataque comienza si el jugador está a 128 px o menos, se mueve a 45 px/s y se detiene ante un hueco. Aunque el jugador se acerque desde el otro lado, espera; vuelve a seguirlo cuando hay suelo seguro en su dirección. Al alejarse más de 176 px, retorna a patrulla. Las dos distancias evitan alternancia rápida de estado.

**Resultado:** Cada enemigo decide por separado, sin cambiar la lógica compartida de vidas ni la prioridad de fin de etapa. Los tests usan un mundo `bump` real para comprobar giro, espera en huecos, reanudación y paredes. El usuario confirmó jugando que los cuatro enemigos del nivel aparecen y funcionan con esta lógica; las distancias y velocidades todavía pueden ajustarse al diseñar encuentros.

---

## #012 — Ubicación segura de apariciones en plataformas

**Fecha:** Septiembre 2026
**Estado:** ✅ Resuelta

**Situación:** De cuatro Dude Monsters del nivel 1.1, los dos intermedios no se veían. El mapa exportado sí contenía los cuatro puntos y `main.lua` creaba los cuatro enemigos. Los puntos intermedios ubicaban parte de la caja inicial de 32×32 dentro de un tile de suelo y parte sobre un hueco. En el primer movimiento, `bump` resolvía la superposición desplazando el enemigo lateralmente al hueco; después caía por debajo del mapa. Los otros dos también aparecían dentro del suelo, pero eran empujados hacia arriba porque tenían terreno continuo debajo.

**Decisión:** Ajustar los cuatro puntos en `level_1_1.tmx` y `level_1_1.lua` para que su caja inicial esté libre y totalmente sostenida por una plataforma. Los puntos quedan en `(431.925, 256)`, `(736, 256)`, `(1728, 288)` y `(2510.77, 256)`. Mantener la semántica de Tiled: el punto indica la esquina superior izquierda de la caja, no sus pies ni su centro.

**Resultado:** Un selftest del nivel comprueba que ningún enemigo aparezca solapando terreno y que todos permanezcan dentro del mapa y aterrizados después de un segundo de actualización. Las 10 suites pasan con 277/277 checks. Ambos archivos del mapa contienen los mismos 880 tiles y los mismos puntos de aparición. El usuario confirmó en una partida que los cuatro enemigos aparecen y funcionan tras la corrección.

---

## #013 — Pinchos como tiles dañinos en Tiled

**Fecha:** 22 de diciembre de 2026
**Estado:** Implementada

**Solicitud:** Integrar el pincho elegido en la carpeta de obstáculos del usuario y permitir colocarlo en Tiled. El contacto debe restar una vida y reiniciar con el mismo flujo de los enemigos.

**Decisión:** Tileset reutilizable `spikes.tsx` con propiedad `hazard = spike`, pintado en una capa separada no sólida. Se conserva el original ampliado y se añade el PNG preparado de 32×32 junto a él. La zona de daño ocupa los 32×16 inferiores, dejando segura la mitad transparente. STI dibuja; `Tilemap.getHazards` obtiene las zonas y `Gameplay.outcome` reutiliza las reglas de muerte existentes.

**Resultado:** Un ejemplo sincronizado en el nivel 1.1, detección por propiedad en vez de GID fijo, recarga con `R`, pérdida única de vida, respawn y game over. Las 11 suites pasan: 315/315. Pendiente la prueba manual del encuentro. Guía en `SPIKES.md`.

---

## #014 — Owlet comparte física y pierde la detección de huecos

**Fecha:** 22 de diciembre de 2026
**Estado:** Implementada

**Solicitud:** Owlet Monster debe comportarse igual que Dude Monster salvo que no se detiene ante un borde y cae de las plataformas.

**Decisión:** Mantener `Enemy` como entidad compartida, con selección de sprites y módulo de comportamiento por tipo. `src/ai/owlet_monster.lua` reutiliza las decisiones de Dude permitiendo ambas direcciones sin comprobar suelo. `Enemy.new` mantiene Dude como tipo por defecto. Nuevos puntos `owlet_monster_spawn` en la misma capa `spawn`, leídos en orden junto a los de Dude.

**Resultado:** Mismas velocidades, rangos de persecución, animaciones equivalentes, colisión con terreno y contacto letal. Owlet cae por ambos bordes, puede aterrizar más abajo y se elimina si sale por debajo del mapa; reaparece con los demás enemigos tras muerte/recarga/repetición. Un ejemplo en `(896, 256)` y una suite `owlet` ejercen la integración. Ver `ENEMIES.md`.

---

## #015 — Activación de Owlet al entrar en cámara

**Fecha:** 22 de diciembre de 2026
**Estado:** Implementada

**Problema reproducido:** Los dos Owlets del mapa editado sí se creaban, pero caminaban y caían fuera de pantalla. Con el jugador quieto al inicio, ambos habían salido del mundo a los 6–7 segundos.

**Decisión:** Solo Owlet espera sin moverse en su punto hasta que su caja entra en la vista horizontal de la cámara. Actualizar la cámara antes de evaluar esa entrada y mantener la activación después del primer encuentro. Conservar el movimiento sin detección de huecos y la eliminación bajo el mapa. Restablecer la activación al recrear enemigos; Dude no cambia.

**Resultado:** La regresión `enemy_activation` falló antes de la corrección y pasó después: los dos Owlets siguen presentes tras diez segundos de espera, empiezan a moverse al entrar en cámara y continúan fuera de ella. Se preservaron los puntos y el mapa del usuario.

---

## #016 — Ventana a 2× sin ampliar el mundo visible

**Fecha:** 22 de diciembre de 2026
**Estado:** Implementada

**Solicitud:** Ventana más grande conservando la resolución y el tamaño de píxel internos, física y encuadre.

**Decisión:** Renderizar mapa, entidades, HUD y overlays a un canvas fijo de 512×288 y ampliar únicamente el fotograma final a la ventana de 1024×576 con filtro nearest. `src/display.lua` centraliza dimensiones y composición. Cámara, canvas de STI y rango de activación de Owlet usan dimensiones lógicas.

**Resultado:** Cada píxel interno ocupa exactamente 2×2 píxeles de la ventana. Suite `display` valida dimensiones, filtrado, límites de cámara, estado gráfico y píxeles renderizados. No cambian tiles, hitboxes, velocidades ni el área visible.

---

## #017 — Fire Bars por código y configuración por instancia en Tiled

**Fecha:** 22 de diciembre de 2026
**Estado:** Implementada

**Solicitud:** Obstáculo giratorio sin sprites para nivel 1.2, con longitud, velocidad y dirección ajustables en Tiled; contacto con bolas resta una vida.

**Decisión:** `src/obstacles/firebar.lua` dibuja pivote y bolas con rectángulos pixelados. Puntos `fire_bar` marcan el centro; Tiled guarda `length`, `speed`, `direction` y `angle` opcional por instancia. Lua conserva defaults y validación. El pivote es sólido e inofensivo; bolas visuales de 16×16 usan colisión circular de radio 6 y barrido angular entre frames. Reutilizar `Gameplay.outcome` y los temporizadores de vidas existentes.

**Flujo de niveles:** `STAGES` registra 1.1/1.2. Continuar conserva las vidas; recargar/repetir y game over mantienen el nivel actual y restauran tres vidas. `--level=1.2` permite pruebas directas. Respawn restablece los ángulos iniciales. El nivel 1.1 no se modifica.

**Resultado:** Nuevo nivel editable de 80×11 con cuatro encuentros de ejemplo. Exportación real con Tiled y comprobación de render. **466/466 comprobaciones pasan en 16 suites**, incluidas `firebar` y `levels`. Pendiente prueba manual del ritmo de 1.2. Instrucciones en `FIREBARS.md`.

---

## #018 — Biblioteca de assets compartida entre etapas en Tiled

**Fecha:** 22 de diciembre de 2026
**Estado:** Implementada

**Solicitud:** Poder elegir pinchos, enemigos y demás assets existentes en cualquier etapa, incluido 1.2.

**Decisión:** Proyecto `Platformer SMB.tiled-project` con carpetas de mapas, editor y sprites; templates de puntos para Dude, Owlet, Fire Bar y player spawn. Añadir a ambos niveles las capas que faltaban y el tileset de pinchos incrustado. Crear `stage_template.tmx` con el mismo esquema para futuros mapas. Resolver templates e incrustar tilesets al exportar; no duplicar comportamientos por etapa.

**Resultado:** 1.2 ofrece pinchos en su paleta y capa `obstacles`; enemigos se eligen desde templates del Project y se arrastran a `spawn`, y Fire Bars a `hazards`. Se preservaron los tiles y objetos previos. Una fixture exportada realmente por Tiled verifica los tres obstáculos/tipos y ambos enemigos en otro mapa. **488/488 comprobaciones pasan en 17 suites**. Guía en `TILED_ASSET_LIBRARY.md`.

---

## #019 — Plataforma horizontal de dos bloques con transporte del jugador

**Fecha:** 22 de diciembre de 2026
**Estado:** Implementada

**Solicitud:** Dibujar la plataforma de madera por código, moverla izquierda/derecha y transportar a Pink Monster; exponer velocidad/distancia por instancia en Tiled para cualquier nivel.

**Decisión:** `moving_platform` como Point en capa `hazards`, anclado a la esquina superior izquierda de un deck 64×16. Template común con `speed` en px/s y `distance` positiva desde el origen hacia la derecha. Movimiento triangular periódico con extremos exactos, colisión de terreno y reversión ante paredes. Colisión superior de una vía: saltar desde abajo o despegar no arrastra al jugador. Resolver el transporte mediante bump antes de su movimiento propio y elegir un único soporte por frame.

**Resultado:** Arte procedural de madera con dos bloques; transporte en ambos sentidos, caminar/saltar, paredes y plataformas superpuestas comprobados. Respawn/repetición/recarga restauran posición. Se añadió un ejemplo en `(160,224)` al nivel 1.2 ampliado, conservando su geometría y objetos anteriores. Exportación real del template y ejemplo con Tiled. **558/558 comprobaciones pasan en 18 suites**. Guía en `MOVING_PLATFORMS.md`; pendiente prueba manual del recorrido.

---

## #020 — Selector de etapa al iniciar

**Fecha:** 22 de diciembre de 2026
**Estado:** Implementada

**Solicitud:** Pantalla inicial inspirada en la referencia morada/plata, rejilla 3×3 con etiquetas blancas 1.1 y 1.2, resto negro; flechas para elegir y Z/X/C para empezar.

**Decisión:** Módulo procedural `src/stage_select.lua` con lettering bitmap y estado `stage_select`. No cargar/simular el nivel hasta confirmar una casilla disponible. Las siete vacías admiten resaltado pero no inicio. La tabla `STAGES` controla etiquetas/disponibilidad. Conservar bypass por `--level` y por modo de tests. Sembrar el estado de teclado al confirmar para que Z sostenida no provoque un salto inicial.

**Resultado:** UI verificada mediante render y navegación/inicio reales; suite `stage_select` pasa 37/37 y regresión completa 603/603 en 19 suites. El ajuste anterior de cierre a 3 segundos queda cubierto por la suite `levels`. Ver `STAGE_SELECT.md`.

---

## #021 — Crushers y plataformas que se desmoronan, reutilizables en Tiled

**Fecha:** 23 de diciembre de 2026
**Estado:** Implementada

El usuario confirmó crusher activado por proximidad y plataformas que se
desmoronan y reaparecen. Ambos usan dibujo procedural y templates compartidos
en `hazards`. El crusher avisa, cae, espera y regresa; contacto resta una vida.
La plataforma inicia su cuenta al pisarla, pierde colisión y regresa cuando el
espacio está libre. Muerte/recarga restablecen ambos.

El ancla del crusher pasó a **centro superior**, por solicitud del usuario; él
ajusta los puntos del mapa. Un riel vertical evita que un solapamiento con el
techo invierta la caída. Los decks mantienen ancla top-left y colisión superior
de una vía, corregida para esquinas y pequeños desniveles de hasta 2px.

## #022 — Cuatro etapas por mundo y castillos de consolidación

**Fecha:** 23 de diciembre de 2026
**Estado:** Implementada y 1.4 aceptado por el usuario

El selector pasó a **4 columnas × 3 filas**; 1.1–1.4 ocupan la primera fila.
Nombres terminados en `.4`, o marcados `isCastle = true`, llevan texto rojo para
señalar mayor dificultad. 1.4 combina enemigos y obstáculos previos en un
castillo inspirado en la referencia del usuario. `theme = castle` activa
brickwork procedural y lava rectangular; el template `lava.tx` permite reutilizarla.
El usuario confirmó estar contento con 1.4 al cerrar la sesión.

## #023 — Música por contexto y loop de castillo

**Fecha:** 23 de diciembre de 2026
**Estado:** Implementada

Usar Stage Selection Theme en el selector, Main Theme en niveles normales y
**Castle Theme Loop** en 1.4 y futuros castillos. La misma regla que colorea los
castillos selecciona su música. Una sola fuente en streaming, con looping;
cambiar de categoría libera la anterior, recargar/reaparecer conserva la pista.
El loop de castillo se editó del audio aportado por el usuario: 45.01s, crossfade
circular de 80ms, sin cambiar tempo/instrumentos; original preservado.

## #024 — Z correr, X saltar y Tab para pausa

**Fecha:** 23 de diciembre de 2026
**Estado:** Implementada

Z corre, X salta y su duración controla la altura. Tab alterna pausa durante
gameplay, congela mundo/temporizadores y muestra **PAUSED blanco centrado**.
La segunda pulsación continúa desde la misma posición, sin reiniciar el nivel.
Se ignoran repeticiones de Tab y otros atajos durante pausa; música continúa.
Al reanudar se absorbe el salto sostenido para evitar una acción accidental.

El cierre y el próximo objetivo del usuario —aprender animación con Pixelorama
y PixelLab antes de enemigos más complejos— están en
[SESSION_2026-12-23.md](../Sessions/SESSION_2026-12-23.md) y
[ANIMATION_LEARNING_PLAN.md](../Art/ANIMATION_LEARNING_PLAN.md).

---

## #025 — Imágenes como default para nuevas instancias de Tiled

**Fecha:** 27 de diciembre de 2026, sesión 2
**Estado:** Implementado; revisión del usuario pendiente antes de migrar

El usuario pidió ver enemigos y hazards como imágenes y probar el flujo antes
de migrar 1.1–1.4. Se agregaron templates nuevos en `visual_templates`, usando
frames existentes y previews exportados del dibujo procedural del juego. Se
preservaron los templates antiguos y los ocho archivos de niveles para evitar
alteraciones por herencia. El proyecto muestra primero los templates visuales.

El loader convierte imágenes bottom-left a los anclajes existentes antes de
crear batches de STI; así no quedan copias estáticas ni colliders extra. El
starter usa player visual; lava puede redimensionarse, los otros objetos usan
su tamaño original y propiedades de comportamiento. Fire bar es un preview
estático; sus propiedades no redibujan el editor. Compatibilidad con points
conservada. 503/503 checks en 11 suites; 73 nuevos checks visuales, export real
y render en Tiled. La migración requiere la revisión solicitada por el usuario,
no está realizada. Guía: [VISUAL_OBJECTS.md](../Enemies%20and%20hazards/VISUAL_OBJECTS.md).

## #026 — Cherry: poder temporal, inventario y proyectiles rectos

**Fecha:** 27 de diciembre de 2026, sesión 2
**Estado:** Implementado; playtest del usuario pendiente

Primera cherry activa 30s para lanzar piedras con C. Todas las cherries siguientes
se guardan en inventario, incluso después de expirar el primer poder. El usuario
aclaró que **A debe funcionar durante gameplay sin abrir inventario**, además de
funcionar en pausa. Cada activación consume una cherry y deja 30s (no suma tiempo).
Tab muestra icono/cantidad. Pausa congela timers, animaciones y proyectiles.

Piedra recta Rock2 de 16×16 a 320px/s; no gravedad/rebote, un disparo por pulsación
y cooldown de 0.35s. Release sincronizado con throw de Pink; movimiento/salto
siguen activos. Swept bump query evita atravesar paredes/enemigos; primer impacto
destruye la piedra. Un golpe derrota Dude/Owlet, reproduce death y elimina su
daño/collider. Las piedras no son colliders del mundo. Muerte/reload/nueva etapa
vacían poder e inventario; respawn restaura pickups. Inventario por item ID permite
ampliarlo en el futuro.

Nuevo template visual cherry sobre spawn y mapa separado de práctica, con launcher.
Los ocho archivos de 1.1–1.4 siguen iguales. 1126/1126 checks en 28 suites, incluidos
74 de powerups. Guía: [CHERRY_POWERUP.md](../Systems/CHERRY_POWERUP.md).

## #027 — Conservar inventario al cambiar de etapa

**Estado:** Implementado por solicitud del usuario durante sesión 2.
Cherries almacenadas se conservan al continuar o elegir etapa desde el selector
tras completar otra. También se conserva el flag de primera recogida para que
cherries posteriores se acumulen sin autoactivarse al entrar en una etapa.
El timer activo se reinicia; muerte/reload siguen vaciando inventario. Objetivo:
guardar stock de etapas anteriores para facilitar el castillo. 250/250 checks
en tres suites, con progresión comprobada por 1.1–1.4 y uso de A en castillo.

## #028 — Mask Dude como boss opcional del castillo

**Estado:** Implementado en sesión 2; playtest del usuario pendiente.
Usuario confirmó saltos cada **3 segundos** al perseguir, aterrizaje seguro,
sin saltar gaps/doble/wall jump, 32×32, 3 golpes de piedra y colocación cerca del
final de 1.4. Se reutiliza patrol/chase de Dude. Planner exige suelo permanente
continuo y espacio libre; guard de bordes y substeps de física evitan caídas
voluntarias. Hurt sin knockback/invulnerabilidad; 3 segmentos de salud. Tercer
golpe usa Hit y fade (no hay Death sheet). Boss espera a entrar en cámara.

Se agregó un único objeto visual en (3712,256) y su tileset; terreno/objetos
anteriores de castillo y niveles 1.1–1.3 preservados. Salir del nivel no depende
de matar al boss. Template nuevo `mask_dude.tx`; pause/reset/respawn cubiertos.
1209/1209 checks en 29 suites, incluidos 64 de Mask Dude. [Guía](../Enemies%20and%20hazards/MASK_DUDE.md).

## #029 — Inventario persistente, nueve vidas y retries compartidos

**Estado:** Implementado por confirmación explícita del usuario en sesión 2.
3 vidas iniciales + dos retries de 3 vidas = 9 por run, compartidos entre niveles.
Inventario genérico se conserva en muerte, respawn, retry y reload. Poder activo
termina. Cero vidas con retries: prompt `press r for retry` / `q to quit`, sin
reinicio automático. R consume uno y reinicia etapa con 3 vidas y stock intacto.
Q termina el run mediante Game Over (no cierra la aplicación).

Última derrota/Q: Game Over grande blanco, 3s sin saltar con teclas; después se
vacía inventario/mundo y vuelve al selector. Run nuevo: 3 vidas, 2 retries, vacío.
R normal/completion recarga/repite sin rellenar vidas/retries ni vaciar stock;
Continue y S/selector mantienen el presupuesto. 1355/1355 checks en 30 suites,
127 del flujo de retries y renders revisados. [Guía](../Systems/LIVES_AND_RETRIES.md).

## #030 — Cierre sesión 2, aceptación y dirección narrativa del mundo 2

**Fecha:** 27 diciembre 2026. **Estado:** decisión de dirección confirmada;
contenido del mundo 2 aún no implementado.

Usuario confirma estar contento con el monstruo final de 1.4 (Mask Dude) y todo
el comportamiento de cherry, inventario, vidas y continues. Mantenerlo como
baseline aceptado. Próxima sesión: desarrollar 2.1–2.4 y power-ups adicionales,
incluida extra vida; mecánica/cap/arte del item y nuevos encuentros se definirán.

Desde **2.2 en adelante**, aparecen enemigos más difíciles y el arte se vuelve
menos «cute» y más «ugly»: enemigos y escenarios se corrompen y endurecen como
parte de la historia. El juego comienza pareciendo un clon de SMB y cambia
después. No adelantar el punto definido a 2.1 ni presentarlo como algo ya creado.
Usuario necesitará aprender más pixel art para monstruos y escenarios futuros
más grandes; aprendizaje de apoyo, no bloqueo obligatorio del desarrollo.

Reglas finales de cherry: pickup sin poder activo → 30s inmediatamente; pickup
durante poder → inventario sin extender timer. Sin flag de primera recogida.
Validación: último full 1355/1355 antes del ajuste final, luego 225/225 afectados.
Cierre solo documental, sin nuevo test/commit/push. [Plan](../Levels/WORLD_2_AND_STORY.md),
[resumen](../Sessions/SESSION_2026-12-27.md).

_(Las nuevas decisiones se agregan abajo en orden cronológico)_

## #031 — Session 3: first mutation, PixelLab integration and finished 2.1

**Date:** December 29, 2026. **Status:** implemented; level 2.1 accepted/finished.

User chose Parasite Dude from three concepts and supplied PixelLab PNG/JSON
with six east-facing walk/run frames. Original 64px cells are preserved and
cropped/aligned losslessly into 48px runtime frames. Grounded patrol/chase,
five HP, health segments, hit tint and death fade/removal; no jumps. Collision
and editor template are deliberately larger. User edited the map and added a
second wave, then accepted the level/animations. Preserve authored layouts.
Missing Tiled export target was fixed; do not regenerate the starter over edits.

## #032 — Reusable narrator and two-wave reactions

**Date:** December 29, 2026. **Status:** implemented.

Per-level dialogue/triggers in src/narration/levels.lua reload with R.
Opening white line; visibility-delayed red/bold warnings for first and second
mutant waves. Delay 0.8s, duration 5s, text-only shake up to 1px settling in 0.7s;
dark-brown panel at 62% opacity. Stable original spawn-X filters split waves at
X2400; a chasing first-wave enemy cannot arm the second-wave line.
Start/time/position/region/visibility triggers, priorities, pause and one-time
delivery/respawn rules are reusable. See [NARRATOR.md](../Systems/NARRATOR.md).

Last full run 1473/1473 (32 suites) preceded the final second-wave addition;
latest affected run 229/229 (four suites) followed it. Separate runs.

## #033 — Session 3 story direction supersedes #030's 2.2 onset

**Date:** December 29, 2026. **Status:** user-confirmed plan; future content pending.

**2.1 is finished and starts mutation.** 1.1–1.4 establish cute-game expectations.
Next plan **2.2–2.4**: **mutated Owlet in 2.2**, **normal 2.3**, **second, more
mutated Dude final boss in castle 2.4**. This explicitly supersedes #030's
instruction not to start corruption in 2.1. The temporary normality is deliberate.

Something evil/corrupting affects the world. Player initially does not know;
narrator may hint at knowledge, later confess what they think is happening.
Player eventually explores worse-mutated regions to locate/destroy the source.
Exact source, narrator identity/motivation and confession timing remain open.

Future art, HP, attacks, sizes, layouts and boss defeat rules are unchosen.
Assistant examples (charges, restoration, clues, dialogue) are possibilities,
not implementation instructions. Extra life remains backlog. Retain free-tier
PixelLab preference; no paid subscription is authorized.
[Current story plan](../Levels/WORLD_2_AND_STORY.md), [Session 3](../Sessions/SESSION_2026-12-29.md).

## #034 — Introduce narrator in 1.1; build trust before 2.1

**Status:** user-confirmed planning follow-up to Session 3; not implemented.

**First task next session:** introduce the narrator as a conventional,
reassuring guide in **1.1**, teaching controls one action at a time when useful.
Build trust/familiarity through **1.2–1.4** using dependable help, encouragement
and increasing independence. The player then shares the initial mutation shock
in **2.1** with an established companion. Avoid premature ominous hints; later
recognition/confession remains part of the longer narrative.

Reuse existing narrator data/triggers and preserve accepted maps/mechanics.
Exact wording/timing/locations need authoring and playtests; example dialogue
from discussion is not a finalized script. Current data has only 2.1 narration.
The mutated Owlet/normal 2.3/second-mutation boss plan from #033 remains, after
the earlier narrator work. Documentation-only update; no new game tests/code.

## #035 — Understand and transform the source; possible nonlethal ending

**Status:** user-confirmed story direction; possible ending mechanics open.

The narrator first proposes finding/destroying the source of evil. Later the
characters discover it cannot simply be destroyed and consider alternatives.
The resolution now points toward **understanding and transforming the source
into something life-supporting**, rather than eliminating it. This reframes
the destruction objective in #033 as the initial belief, not the final answer.
The user connects the idea with confronting/integrating unwanted or shadow
traits, desires and behaviors; retain this as artistic metaphor, not diagnosis.

User's possible final encounter: evade attacks, notice exhaustion, observe
without attacking; the source relaxes, speaks and can transform. Exact inputs,
phases, timing, dialogue and art remain open/unimplemented. Earlier teaching
and readable feedback should make the alternative discoverable. Specific
assistant examples (defensive cycles, supportive growths, narrator apology)
are optional, not confirmed mechanics or script.

Do not assume this ultimate encounter is the 2.4 boss, change accepted combat,
or apply nonviolence to every enemy. Next-session priority remains narrator
tutorial in 1.1 and trust through 1.4, followed by the existing World 2 plan.
Documentation-only update, no fresh game tests/code. [Story](../Levels/WORLD_2_AND_STORY.md).

## #036 — Mutated Owlet charge cycle and mutation taking precedence

**Status:** user-approved behavior/progression direction; not implemented.

Mutated Owlet in 2.2 will use **walk → visible warning → committed short charge
without mid-charge turning → recovery/exhaustion**. Dodge/jump, then attack or
pass. Prototype the simple state cycle before full sprite investment; reused
walk/run and held warning/recovery poses are starting options. Exact timing,
speed, HP, dimensions, wall/cliff behavior and vulnerability remain open.
Recovery-only damage is not chosen. [Owlet plan](../Enemies%20and%20hazards/MUTATED_OWLET_PLAN.md).

Develop two tracks: standard **introduce mechanic → develop challenge → harder
test/twist → closure**, alongside mutation. Initially they coexist; mutation
gradually becomes severe/dangerous enough to take precedence, leading to hard
exploration stages and the possible non-attacking observation/transformation
ending. The transformed final creature becomes useful/life-supporting in its
world; exact aftermath and exploration systems remain open. Normal 2.3 stands.

Reading exhaustion can recur, but earlier reward for attacking recovery does
not by itself teach the final alternative: introduce clear opportunities/cues
for restraint later. The ultimate source is not automatically the 2.4 boss.
First next-session task remains narrator in 1.1/trust through 1.4. No gameplay,
art or new tests in this documentation update.

## #037 — World 1 narrator first pass before refactoring

**Status:** implemented in dialogue configuration; awaiting user playtest.

User requested the early narrator arc **before refactoring**. Added 20 calm
white captions across 1.1–1.4: arrows/X/held jump, high-cherry/C, Z, spikes;
fire-bar/platform timing; crusher/crumbling guidance and independence; castle/
lava reassurance, stored cherries/A/Tab, calm Mask Dude guidance and closure.
No early corruption hints/red shake; 2.1's three lines remain unchanged.

Greetings delay 0.25s. Jump instruction uses time because steps are beside
spawn; high cherry uses a region; other cues use map positions/visibility.
Existing queues/priorities and R/pause/respawn handling are reused. Pacing is
tunable after playtest. No refactor: main.lua, narrator.lua, enemy/player code
and maps match saved checkpoint 81bf4aa. Full **1565/1565 in 33 suites**, including
84 new tutorial checks, stderr empty; opening previews inspected. Current edits
are local/uncommitted. [Guide](../Systems/NARRATOR.md).

## #038 — User accepts edited narrator arc and shared shock; new checkpoint

**Status:** user-approved conversations, saved with HUD cleanup before refactoring.

User revised text, removed two optional lines and moved the castle closure
trigger, then confirmed conversations work: listening/trust through 1.1–1.4
and red/bold shaking text in 2.1 produce shared surprise. Preserve current
wording/pacing: 18 World 1 entries and three in 2.1. Fixed triggerc typo only.

HUD: right stage → lives → continues → active-only rocks; left controls/camera.
Removed position/velocity/grounded/animation. No refactor, narrator-engine,
enemy or map changes. Tutorial checks permit author-selected dialogue counts.

Fresh **1559/1559 in 33 suites**, stderr empty, including 78 tutorial checks.
Fewer checks follow intentional line removals. User requested a GitHub push;
snapshot tag checkpoint-narrator-accepted; old 81bf4aa checkpoint retained.
[Snapshot](../Checkpoints/CHECKPOINT_NARRATOR_ACCEPTED.md), [handoff](SESSION%20HANDOFF.md).


## #039 — Test the escaped creature's story in LÖVE · December 31, 2026

**Decision.** Keep the platformer and the visual novel in one game. Start with a
small playable encounter. Evaluate the dialogue and the cost of helping before
building more presentation features. The narrator can still speak during play.
The illustrated mode suspends movement and timers while the player decides.

**Result.** STORY and V open the same preview. A scene names a picture, lines
and an exit. A fresh decision record tracks listening and rescue. Finishing
returns one result to the caller. R reloads the Lua story for quick revisions.
The user approved the opening art. Review the branches before connecting maps.

## #040 — Reuse Mask Dude to test the castle escape

**Decision.** For the first playable loop, give the 2.4 encounter its own escape
after two successful hits. Keep 1.4's five-hit fight. All paths enter a 3.1
that Pink can finish on foot. Only pulling the thorn earns the optional ride.
This lets the player see the consequence of helping a creature they just fought.

**Status.** The preview simulates the escape. Real stages and riding are pending.
[Milestones](../Narrative%20Platformer%20Design/05_Development_Roadmap.md).

## #041 — Show the injury before explaining the mutation

The user chose black amber and darkness in the script. Follow the blood trail
through a dim passage, reveal the wound and blood near the claws, then let the
shadow reach toward Pink. Keep the creature's amber eyes readable. The user
approved the passage and chamber on December 31.
[Art notes](../Systems/VISUAL_NOVEL.md).

## #042 — Accept the rescued vehicle and two routes in 3.1

The user tested both routes and accepted them on January 2, 2027.
Only helping the creature grants the mount. Pink starts atop it in 3.1,
with a 25% higher jump. The early upper route offers 11 cherries and one enemy.
The solo lower route has three cherries and six enemies. Choices remain
in the current run, including under death and R. Existing Mask Dude sprites
serve as the vehicle art. This accepted baseline is saved under
checkpoint-level-3-1-accepted, including the complete castle story loop.
The user authorized updating docs and pushing the working version to GitHub.