# Documentación del Sistema de Tests Progresivos

Añadir `moving_platform` para validar movimiento/reversión, transporte en ambos sentidos, salto, colisión superior de una vía, paredes, plataformas superpuestas, dibujo procedural, template exportado por Tiled y reinicio tras muerte/recarga. Ver `docs/Levels/MOVING_PLATFORMS.md`.

Añadir `asset_library` para validar que 1.2 ofrece pinchos y para cargar la fixture exportada desde tilesets/templates compartidos. Regenerar la fixture con Tiled usando `--embed-tilesets --detach-templates --export-map lua src/selftest/fixtures/asset_library.tmx src/selftest/fixtures/asset_library.lua`.

Añadir `firebar,levels` para validar el obstáculo procedural y el flujo 1.1 → 1.2, configuración de Tiled, contacto, respawn, game over, repetición y render. `--level=1.2` permite probar el nivel nuevo directamente. La suite `levels` restaura 1.1 al terminar.

Añadir `display` para comprobar ventana 1024×576, canvas lógico/STI de 512×288, filtro nearest, límites de cámara originales, restauración del destino de dibujo y ampliación exacta de píxeles a bloques 2×2.

Añadir `enemy_activation` para comprobar que Owlet no se cae antes de entrar en cámara: espera fuera de pantalla durante diez segundos, se activa al acercarse el jugador y sigue moviéndose tras salir de la vista. Esta suite reproduce el fallo observado en el nivel editado por el usuario.

Owlet Monster: añadir `owlet` a `--test` para validar patrulla/persecución sin evitar huecos, física, puntos de ambos tipos de enemigo en Tiled, contacto, respawn, eliminación tras caer y render. Instrucciones en `docs/Enemies and hazards/ENEMIES.md`.

Actualización 22 diciembre 2026: añadir `spikes` a la lista de `--test` ejecuta la suite de obstáculos. Las 11 suites pasan con 315/315 comprobaciones. Los reportes se resuelven desde `love.filesystem.getSource()` y se escriben en `Tests Results/` del proyecto actual; las rutas absolutas antiguas que siguen son históricas. Ver `docs/Levels/SPIKES.md`.

## Contexto: El test original (`selftest.lua`)

### Lo que funcionó
- Capturaba errores de **carga** (load) con `pcall` y escribía el traceback a archivo
- Ejercitaba el **pipeline completo**: spawn → mover → saltar → colisionar → cámara
- Usaba `Input.force()` para simular teclas sin hardware real
- Escribía reporte PASS/FAIL a `selftest_result.txt` con exit code 0/1

### Dificultades encontradas
1. **Bloqueo al salir**: `love.event.quit()` no terminaba el proceso inmediatamente; la ventana de error de LÖVE mantenía el proceso vivo > 30s → timeout en CI
2. **Rutas de archivo frágiles**: Usaba `love.filesystem.getSaveDirectory()` (AppData/Roaming) que variaba entre ejecuciones; PowerShell no encontraba el resultado
3. **Error de carga silencioso**: STI fallaba en `lib/sti/init.lua:474` (`attempt to index field 'offset'`) porque el mapa `.lua` no incluía `tileoffset` en el tileset — el test no distinguía "error de carga" de "error en test"
4. **Test monolítico**: Un solo fallo (ej. cámara) hacía que todo el test fallara sin aislar la causa
5. **Dependencia de gráfico**: El test original intentaba dibujar; en modo headless fallaba o requería ventana visible
6. **Estado compartido**: `Input.force` + `Input.update` interferían entre fases; `world:move` mutaba el player y afectaba checks posteriores
7. **Cámara con HUMP**: Doble transformación (HUMP `attach` + STI `draw`) rompía coordenadas; el test no validaba esto

---

## Solución: Tests progresivos por capas

### Principio de diseño
> **Un test = una capa de abstracción**. Si falla, sabes exactamente qué módulo revisar.

| Test | Capa | Dependencias | Tiempo aprox |
|------|------|--------------|--------------|
| `input` | Input puro | `src/input` | < 1s |
| `animation` | Animación | `src/animation` + `lib/anim8` | < 1s |
| `player` | Entidad (física MVP) | `input` + `animation` + `player` (mock world) | ~2s |
| `tilemap` | Carga mapa | `src/tilemap` + `lib/sti` | < 1s |
| `bump` | Colisión | `bump` + `tilemap` + `player` | ~2s |
| `camera` | Cámara | `src/camera` | < 1s |
| `full` | Integración | **todo** | ~5s |
| `enemy` | Enemigo inicial | `src/entities/enemy` + `bump` | < 1s |
| `gameplay` | Reglas de contacto y vidas | `src/gameplay` | < 1s |
| `contact` | Flujo real de juego | `main.lua` + mundo y entidades reales | < 1s |

### Qué hace cada test

#### `test_input.lua`
- `Input.load()` → seed state tables
- `Input.force(action, true/false)` + `Input.update()` simula frames
- Verifica:
  - `isDown` = true mientras se sostiene
  - `isPressed` = **solo 1 frame** en transición up→down
  - `isReleased` = **solo 1 frame** en transición down→up
  - Múltiples keys simultáneas
  - `force` al mismo valor no dispara `isPressed`

#### `test_animation.lua`
- Crea `Animation.new({ idle={...}, walk={...} })` con PNGs reales
- Verifica:
  - `setState("idle")` / `setState("walk")` cambian estado
  - **Guard clause**: `setState` repetido **no reinicia frame** (frame 3 → frame 3)
  - Estado inválido imprime warning y no cambia estado
  - `setDirection(-1/1)` flipea dirección
  - `update(dt)` avanza frames según `duration`
  - `draw(0,0)` no crashea (aunque sea headless)

#### `test_player.lua` (suelo plano, **sin bump**)
- **Mock world** que replica la colisión plana del MVP original (`GROUND_Y = 224`)
- Mock `Input` con `force`/`isDown`/`isPressed`/`isReleased`
- Verifica:
  - Gravedad aumenta `vy` cada frame
  - Caída y aterrizaje en `GROUND_Y` → `grounded = true`
  - Movimiento derecha/izquierda → `vx` correcto, anim `walk`/`run`, `direction` flip
  - `run` = más rápido que `walk`
  - Stop → `idle`
  - Salto desde suelo → `grounded=false`, `y` sube, `anim=jump`
  - **Salto variable**: soltar `jump` temprano (`isReleased`) corta `vy` a la mitad → brinco más bajo
  - Hold vs tap: hold sube más que tap

#### `test_tilemap.lua`
- Carga `assets/maps/level_1_1.lua` via `Tilemap.load()`
- Verifica:
  - Dimensiones válidas del mapa actual: 80×11 tiles, 32×32 px. El test comprueba que ancho y alto sean positivos; no fija 80×11.
  - Capas: `ground` (tilelayer, `collidable=true`) + `spawn` (objectgroup)
  - Tileset `cave`: 60 tiles, 10 columnas, imagen incrustada
  - `map.tiles` poblado (gid 1 existe)
- `getSpawn("player_spawn")` devuelve coordenadas válidas
- `getSpawns` devuelve todos los puntos con el mismo nombre en orden, ignora objetos que no son Point y devuelve una lista vacía si no hay coincidencias
  - `getBounds()` coincide con las dimensiones del mapa (actualmente 0, 0, 2560, 352)

#### `test_bump.lua`
- Crea `bump.newWorld(32)`, `map:bump_init(world)` (plugin STI)
- Verifica:
  - World creado, items ≥ 49 (tiles sólidos del mapa)
  - Cada item tiene rect 32×32
  - Player spawneado en bump → `world:getRect(player)` válido
  - Caída y aterrizaje en tiles bump → `grounded=true` y `player.y` cerca de 192 (superficie a y=224 en el mapa actual)
  - Movimiento derecha en suelo bump
  - **Choque con pared** (pilar col 17): player se detiene antes del tile
  - **Salto a plataforma** (row 6): aterriza cerca de `y = 128`
  - **Slide vertical**: mover contra pared mientras cae → desliza hacia abajo

#### `test_camera.lua`
- `Camera.new(640, 352, 3)` usa un mapa de prueba de 20×11 con zoom 3; es un fixture del test, distinto del mapa actual de 80×11 y la escala 1x del juego.
- Verifica:
  - Estado inicial (0,0)
  - Follow: `update(dt, 320, 176)` → cámara centra en target
  - **Clamp left/top**: target (0,0) → cámara en (85.33, 48) = medio ancho/alto pantalla / scale
  - **Clamp right/bottom**: target (640,352) → cámara en (554.67, 304)
  - Dentro de bounds: target (200,200) → cámara (200,200)
  - `worldToScreen` / `screenToWorld` inversas correctas
  - Updates repetidos son idempotentes

#### `test_full.lua` (integración end-to-end)
- Setup completo: mapa + bump + player + cámara
- Secuencia realista:
  1. Spawn → settle en suelo
  2. Walk right → run right → stop → idle
  3. Walk left
  4. Jump hold → release early (variable) → land
  5. Camera follows throughout
  6. Camera bounds en extremos
  7. `worldToScreen` produce coords válidas
  8. `map:update(dt)` no error
- Este test cubre el pipeline de movimiento/cámara; no valida la máquina de estados de vidas y fin de etapa en `main.lua`.

#### `test_enemy.lua` (Dude Monster inicial)
- Crea un enemigo con mundo `bump` y comprueba posición inicial y bandera `isEnemy`.
- Comprueba el módulo `src/ai/dude_monster.lua`: patrulla inicialmente a la izquierda a 30 px/s, gira ante un hueco, espera si no hay suelo seguro y entra en ataque al acercarse el jugador.
- El ataque a 45 px/s se detiene ante un hueco aunque el jugador se acerque desde el otro lado; se reanuda si el jugador llega al mismo lado. El enemigo retorna a patrulla al alejarse el jugador.
- Usa un mundo real `bump` para comprobar el ciclo repetido de patrulla entre bordes, huecos, paredes, animación `run` y estados independientes de varias instancias. Comprueba además que cada punto del nivel 1.1 empieza sin solaparse con terreno y que el enemigo permanece visible y aterrizado después de un segundo. La caja de terreno sigue midiendo 32×32. Son 56 checks con los cuatro puntos actuales; muerte y vidas se prueban en `test_gameplay.lua` y `test_contact.lua`.

#### `test_gameplay.lua` (reglas de juego)
- Comprueba solapamiento enemigo-jugador, ausencia de contacto cuando las cajas solo se tocan por el borde, el área de contacto reducida del enemigo y muerte por foso.
- Verifica que el fin de etapa gana si ocurre en el mismo frame que el contacto.
- Verifica pérdida única de vida, temporizadores, respawn y reinicio tras game over (27 checks).

#### `test_contact.lua` (integración con `main.lua`)
- Comprueba que cada punto `dude_monster_spawn` del mapa crea un enemigo en las coordenadas precisas de Tiled y que reaparece allí tras una muerte. El nivel debe contener al menos un punto para ejercer la prueba de contacto.
- Ejecuta `love.update` con jugador y enemigo reales colocados en contacto; comprueba una sola vida perdida, estado `died`, respawn y separación de entidades.
- Coloca ambos en la meta para comprobar la prioridad del fin de etapa.
- Comprueba contacto en la última vida, estado `game_over` y reinicio con tres vidas. La cantidad de checks cambia con el número de puntos de aparición del mapa (31 checks con los cuatro puntos actuales del `.lua`).

---

## Integración en `main.lua`

### Dispatcher `--test`
```lua
-- love . --test=input,animation,player,tilemap,bump,camera,full,enemy,gameplay,contact
-- love . --test=full        # alias --selftest
-- love .                    # juego normal
```

```lua
local function parseArgs(args)
    local req = {}
    for _, a in ipairs(args or {}) do
        local v = a:match("^%-%-test=?(.+)") or a:match("^%-%-selftest=?(.+)")
        if a == "--test" or a == "--selftest" then req[#req+1] = "full"
        elseif v and v ~= "" then req[#req+1] = v end
    end
    return req
end

function love.load(args)
    local requests = parseArgs(args)
    if #requests > 0 then
        -- 1. pcall(loadGame) → si falla carga, reporte "load" y exit 1
        -- 2. Para cada test: require("src.selftest.test_"..name).run(args)
        -- 3. love.event.quit(código peor)
    end
    loadGame()  -- modo normal
end
```

### Flujo de un test
```
love.load(args)
  → parseArgs → ["input", "animation"]
  → pcall(loadGame)  -- inicializa map, world, player, camera
  → for name in requests:
       Runner.run(name, testMod.run)
         → Runner.checks(name)  -- builder de checks
         → testMod.run()        -- ejecuta checks
         → writeReport(name, lines)  -- selftest_<name>.txt
         → return 0/1
  → love.event.quit(worstCode)
```

### Archivos de salida

Todos los resultados `.txt` de los selftests se deben guardar siempre en:
`C:\Users\Admin\Desktop\AI and Programing\Proyects\LOVE2D\PROYECTO DE JUEGO SMB\Tests Results`

`src/selftest/runner.lua` escribe los reportes directamente allí; no guardarlos en la raíz del proyecto ni en la carpeta antigua `Tests`.

```
PROYECTO DE JUEGO SMB/
└── Tests Results/
    ├── selftest_input.txt
    ├── selftest_animation.txt
    ├── selftest_player.txt
    ├── selftest_tilemap.txt
    ├── selftest_bump.txt
    ├── selftest_camera.txt
    ├── selftest_full.txt
    ├── selftest_enemy.txt
    ├── selftest_gameplay.txt
    └── selftest_contact.txt
```

Cada reporte contiene líneas `[PASS]`/`[FAIL]` y un `[SUMMARY] N/N PASS`.

### Exit codes
- `0` = todos los tests pedidos pasan
- `1` = al menos uno falla (o error de carga)
- Compatible con CI: `love . --test=full && echo OK || echo FAIL`

---

## Lecciones aprendidas

1. **Aislar dependencias**: mocks para world/input cuando corresponde; `bump` real en `test_bump`, `test_full`, `test_enemy` y `test_contact`
2. **Rutas absolutas fijas** para reportes (evita AppData variable)
3. **Trace en vivo** (`progress.txt`) para diagnosticar cuelgues mid-test
4. **Guard clauses en tests**: cada check independiente, no `assert` que para todo
5. **Metatable en Camera**: el bug `attempt to call method 'update' (a nil value)` venía de `Camera.new` sin `setmetatable`
6. **Formato mapa `.lua`**: STI exige `encoding = "lua"` + `data = { ... }` + `tileoffset` en tileset
7. **`Input.force` design**: `previous = not value` para que `isPressed`/`isReleased` disparen en el frame correcto
8. **Estandarización Top-Left (x, y)**: bump.lua opera con coordenadas top-left; enviar centro del sprite a `world:move()` generaba desplazamiento por frame. Usar top-left en la entidad resolvió la física.
9. **Desempacado de `Tilemap.getBounds`**: `Tilemap.getBounds` devuelve 4 valores (`minX, minY, maxX, maxY`). Al desempacar como `local _, _, mapW, mapH` la cámara recibe el ancho/alto real del mapa.
10. **Ejecución del 29 de septiembre de 2026**: **277/277** checks en 10 módulos, con código de salida 0. `enemy` comprueba patrulla/ataque y que los cuatro puntos de aparición no solapen el terreno ni caigan fuera del mapa; `contact` valida posiciones y respawn.

---

## Próximos pasos recomendados

- [x] Añadir `test_enemy.lua` para creación, orientación, movimiento y animación iniciales
- [x] Añadir `test_gameplay.lua` y `test_contact.lua` para contacto, muerte, respawn, game over y prioridad de meta
- [ ] Añadir test `test_scene.lua` para SceneManager
- [ ] Integrar en CI (GitHub Actions: `lovec . --test=input,animation,player,tilemap,bump,camera,full,enemy,gameplay,contact`)
- [ ] Test de regresión visual: hash de frame renderizado vs baseline (opcional)
- [ ] Medir coverage con `luacov` si el proyecto crece
