local Runner = require("src.selftest.runner")
local Tilemap = require("src.tilemap")
local EditorObjects = require("src.editor_objects")

local function run()
    local c = Runner.checks("visual_objects")
    -- This fixture is the actual review map exported by Tiled with templates
    -- detached and tilesets embedded, not a handwritten approximation.
    local path = "assets/maps/visual_objects_preview.lua"
    local exported = assert(love.filesystem.load(path))()
    local rawObjects = {}
    for _, layer in ipairs(exported.layers) do
        for _, object in ipairs(layer.objects or {}) do
            if object.properties.editor_preview then
                c:truthy("Tiled exported visual GID " .. object.name, object.gid)
                c:falsy("Tiled detached template " .. object.name, object.template)
                rawObjects[object.name] = object
            end
        end
    end
    c:eq("resized lava survives actual Tiled export", rawObjects.lava.width, 128)
    local map = Tilemap.load(path)
    local x, y = Tilemap.getSpawn(map, "player_spawn")
    c:eq("visual player left edge", x, 64)
    c:eq("visual player top edge", y, 288)
    local enemies = Tilemap.getEnemySpawns(map)
    c:eq("visual and legacy enemies coexist", #enemies, 3)
    c:eq("visual Dude identified", enemies[1].kind, "dude_monster")
    c:eq("visual Dude left edge", enemies[1].x, 192)
    c:eq("visual Dude feet align with floor", enemies[1].y + 32, 320)
    c:eq("visual Owlet identified", enemies[2].kind, "owlet_monster")
    c:eq("legacy point left unchanged", enemies[3].x, 384)
    c:eq("legacy point height unchanged", enemies[3].y, 288)
    local bars = Tilemap.getFirebarSpawns(map)
    c:eq("visual fire bar pivot X", bars[1].x, 880)
    c:eq("visual fire bar pivot Y", bars[1].y, 288)
    c:eq("fire bar behavior defaults survive", bars[1].properties.length, 6)
    local moving = Tilemap.getMovingPlatformSpawns(map)[1]
    c:eq("moving deck left edge", moving.x, 448)
    c:eq("moving deck surface", moving.y, 240)
    local crumbling = Tilemap.getCrumblingPlatformSpawns(map)[1]
    c:eq("crumbling deck surface", crumbling.y, 288)
    c:eq("crumbling timing survives", crumbling.properties.crumble_delay, 0.65)
    local crusher = Tilemap.getCrusherSpawns(map)[1]
    c:eq("crusher converted to top-middle X", crusher.x, 736)
    c:eq("crusher top edge", crusher.y, 176)
    local castle = require("src.castle").new(map)
    c:eq("visual lava recognized", #castle.lava, 1)
    c:eq("lava surface matches editor", castle.lava[1].y, 320)
    c:eq("lava width matches editor", castle.lava[1].width, 128)

    for _, layer in ipairs({map.layers.spawn, map.layers.hazards}) do
        c:eq("no stationary preview batch on " .. layer.name, next(layer.batches), nil)
        for _, object in ipairs(layer.objects) do
            c:falsy("preview GID removed before STI " .. object.id, object.gid)
        end
    end
    for _, tileset in ipairs(map.tilesets) do
        c:falsy("tileset embedded " .. tileset.name, tileset.filename)
        if tileset.name:match("^preview_") then
            c:falsy("no preview terrain instance " .. tileset.name, map.tileInstances[tileset.firstgid])
        end
    end
    local world = require("lib.bump").newWorld(32)
    map:bump_init(world)
    for _, point in ipairs(enemies) do
        local enemy = require("src.entities.enemy").new(point.x, point.y, world, point.kind)
        enemy:update(0.016, 64)
        c:eq("visual enemy has original physics size", enemy.width, 32)
    end
    local bar = require("src.obstacles.firebar").new(bars[1].x, bars[1].y, bars[1].properties, world)
    local deck = require("src.obstacles.moving_platform").new(moving.x, moving.y, moving.properties, world)
    local crumble = require("src.obstacles.crumbling_platform").new(crumbling.x, crumbling.y, crumbling.properties, world)
    local stone = require("src.obstacles.falling_crusher").new(crusher.x, crusher.y, crusher.properties, world)
    c:eq("actual crusher aligns with picture", stone.x, 704)
    bar:update(0.016); deck:update(0.016); crumble:update(0.016); stone:update(0.016, {x=64,y=288,width=32,height=32})
    local canvas = love.graphics.newCanvas(1280, 352)
    love.graphics.push("all"); love.graphics.setCanvas(canvas); love.graphics.clear(); love.graphics.origin()
    map:draw(); bar:draw(); deck:draw(); crumble:draw(); stone:draw(); castle:drawLava()
    love.graphics.setCanvas(); love.graphics.pop()
    c:truthy("visual map loads, updates and renders all hazard kinds", canvas)

    -- Reject editor transforms that cannot match fixed-size gameplay physics.
    rawObjects.dude_monster_spawn.width = 64
    c:falsy("resized enemy rejected with explanation", pcall(EditorObjects.prepare, exported))
    local rotated = {layers={{objects={{name="fire_bar", gid=1, rotation=90,
        properties={editor_preview=true}, width=128, height=32, x=0, y=32}}}}}
    c:falsy("rotated preview rejected", pcall(EditorObjects.prepare, rotated))
    return c:summary()
end

return {run=run}
