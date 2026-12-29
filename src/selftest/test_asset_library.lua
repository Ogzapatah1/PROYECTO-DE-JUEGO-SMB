local Runner = require("src.selftest.runner")
local Tilemap = require("src.tilemap")

local function run()
    local c = Runner.checks("asset_library")
    local level = Tilemap.load("assets/maps/level_1_2.lua")
    local spikeTile
    for _, tile in pairs(level.tiles) do
        if tile.properties.hazard == "spike" then spikeTile = tile end
    end
    c:truthy("spike palette available in level 1.2", spikeTile)
    c:truthy("spike paint layer available in level 1.2", level.layers.obstacles)
    if not spikeTile or not level.layers.obstacles then return c:summary() end

    -- This map was exported by Tiled from the shared templates and tilesets.
    local fixture = Tilemap.load("src/selftest/fixtures/asset_library.lua")
    local enemies = Tilemap.getEnemySpawns(fixture)
    c:eq("both enemy templates work in another map", #enemies, 2)
    c:eq("Dude template resolves exact spawn name", enemies[1].kind, "dude_monster")
    c:eq("Owlet template resolves exact spawn name", enemies[2].kind, "owlet_monster")
    c:eq("enemy template preserves placed X", enemies[1].x, 160)
    local spikes = Tilemap.getHazards(fixture)
    c:eq("shared spikes work in another map", #spikes, 1)
    c:eq("shared spike keeps forgiving width", spikes[1].width, 20)
    c:eq("shared spike keeps forgiving height", spikes[1].height, 12)
    local bars = Tilemap.getFirebarSpawns(fixture)
    c:eq("firebar template recognized in another map", #bars, 1)
    c:eq("instance can override template length", bars[1].properties.length, 3)
    c:eq("template supplies default speed", bars[1].properties.speed, 60)
    c:eq("template supplies default direction", bars[1].properties.direction, "clockwise")
    for _, tileset in ipairs(fixture.tilesets) do
        c:falsy("export embeds tileset " .. tileset.name, tileset.filename)
    end
    for _, object in ipairs(fixture.layers.spawn.objects) do
        c:falsy("export detaches object template", object.template)
    end
    local world = require("lib.bump").newWorld(32)
    fixture:bump_init(world)
    local Enemy = require("src.entities.enemy")
    for _, point in ipairs(enemies) do
        local enemy = Enemy.new(point.x, point.y, world, point.kind)
        c:eq("shared template creates correct enemy", enemy.kind, point.kind)
    end
    local bar = require("src.obstacles.firebar").new(bars[1].x, bars[1].y, bars[1].properties, world)
    c:eq("shared firebar creates configured length", bar.length, 3)
    local Gameplay = require("src.gameplay")
    c:eq("shared spike remains harmful", Gameplay.outcome(
        { x = spikes[1].x, y = spikes[1].y, width = 32, height = 32 }, {}, 384, 350, spikes), "death")
    return c:summary()
end

return { run = run }
