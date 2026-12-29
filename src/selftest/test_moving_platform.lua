local Runner = require("src.selftest.runner")

local function run(args)
    local c = Runner.checks("moving_platform")
    local loaded, Platform = pcall(require, "src.obstacles.moving_platform")
    c:truthy("moving platform module loads", loaded, tostring(Platform))
    if not loaded then return c:summary() end
    local bump = require("lib.bump")
    local Player = require("src/entities/player")
    local Input = require("src/input")
    Input.setTestMode(true)
    Input.load()
    local platform = Platform.new(100, 100, { speed = 40, distance = 100 }, bump.newWorld(32))
    c:eq("two-block width", platform.width, 64)
    c:eq("platform height", platform.height, 16)
    platform:update(2.5)
    c:close("reaches right endpoint", platform.x, 200, 0.01)
    platform:update(0.5)
    c:close("reverses toward left", platform.x, 180, 0.01)
    platform:update(10)
    c:close("large step stays on repeat path", platform.x, 180, 0.01)
    platform:reset()
    local bx = platform.world:getRect(platform)
    c:close("reset restores start", platform.x, 100, 0.01)
    c:close("reset updates collision world", bx, 100, 0.01)
    local split = Platform.new(100, 100, { speed = 40, distance = 100 }, bump.newWorld(32))
    for _ = 1, 30 do split:update(1/60) end
    platform:update(0.5)
    c:close("motion independent of frame rate", split.x, platform.x, 0.01)
    local still = Platform.new(0, 0, { distance = 0 }, bump.newWorld(32))
    still:update(10)
    c:eq("zero distance stays still", still.x, 0)
    for _, properties in ipairs({ {speed = -1}, {distance = -1}, {speed = "bad"} }) do
        c:falsy("invalid platform property rejected", pcall(Platform.new, 0, 0, properties))
    end

    local function rider(speed, distance)
        Input.load()
        local world = bump.newWorld(32)
        local p = Platform.new(100, 100, { speed = speed or 60, distance = distance or 60 }, world)
        local hero = Player.new(112, 68, world)
        return p, hero, world
    end
    local p, hero = rider()
    for _ = 1, 60 do p:update(1/60, hero, false); hero:update(1/60) end
    c:close("carries rider to right", hero.x, 172, 0.02)
    c:close("rider remains on top", hero.y, 68, 0.02)
    c:truthy("rider remains grounded", hero.grounded)
    for _ = 1, 60 do p:update(1/60, hero, false); hero:update(1/60) end
    c:close("carries rider back left", hero.x, 112, 0.02)
    c:close("round trip preserves standing height", hero.y, 68, 0.02)
    p, hero = rider(30, 300)
    Input.force("move_right", true)
    p:update(0.1, hero, false)
    hero:update(0.1)
    c:close("walking adds to carried displacement", hero.x, 127, 0.02)

    p, hero = rider()
    Input.force("jump", true)
    p:update(1/60, hero, true)
    hero:update(1/60)
    c:close("jump does not drag player horizontally", hero.x, 112, 0.02)
    c:truthy("player can jump off platform", hero.y < 68)
    c:falsy("jumping rider is airborne", hero.grounded)
    Input.update()
    for _ = 1, 10 do p:update(1/60, hero, false); hero:update(1/60) end
    c:close("airborne player is no longer carried", hero.x, 112, 0.02)

    p, hero = rider(0, 60)
    hero.y, hero.vy, hero.grounded = 30, 0, false
    hero.world:update(hero, hero.x, hero.y)
    for _ = 1, 60 do p:update(1/60, hero, false); hero:update(1/60) end
    c:close("falling player lands on top", hero.y, 68, 0.02)
    c:truthy("landing sets grounded", hero.grounded)
    hero.y, hero.vy, hero.grounded = 120, -200, false
    hero.world:update(hero, hero.x, hero.y)
    hero:update(0.1)
    c:truthy("can jump through from below", hero.y < 116)
    c:falsy("underside is not ground", hero.grounded)

    local world
    p, hero, world = rider(60, 120)
    world:add({}, 160, 0, 32, 100)
    for _ = 1, 90 do p:update(1/60, hero, false); hero:update(1/60) end
    c:truthy("carrying cannot push player through wall", hero.x + hero.width <= 160.01)
    p, hero, world = rider(60, 120)
    world:add({}, 200, 100, 32, 32)
    p:update(1)
    c:close("solid wall stops platform", p.x, 136, 0.01)
    p:update(0.1)
    c:truthy("platform reverses away from wall", p.x < 136)

    local drawOk, err = pcall(function() p:draw() end)
    c:truthy("wooden platform draws without sprite", drawOk, tostring(err))
    Input.setTestMode(false)
    Input.load()

    -- The template's exported values must work in a map unrelated to 1.2.
    local Tilemap = require("src.tilemap")
    local fixture = Tilemap.load("src/selftest/fixtures/asset_library.lua")
    local points = Tilemap.getMovingPlatformSpawns(fixture)
    c:eq("shared template exports one platform", #points, 1)
    c:eq("Tiled speed override survives export", points[1].properties.speed, 40)
    c:eq("Tiled distance override survives export", points[1].properties.distance, 96)

    local function gameValue(name)
        for index = 1, 64 do
            local key, value = debug.getupvalue(love.update, index)
            if key == name then return value end
            if not key then break end
        end
        error("Missing game state " .. name)
    end
    love.load({ "--level=1.2" })
    local platforms = gameValue("movingPlatforms")
    c:truthy("Tiled point creates level 1.2 platform", #platforms > 0)
    local sample = platforms[1]
    hero = gameValue("player")
    hero.x, hero.y, hero.vx, hero.vy, hero.grounded = sample.x + 16, sample.y - 32, 0, 0, true
    hero.world:update(hero, hero.x, hero.y)
    local startX, startPlatformX = hero.x, sample.x
    for _ = 1, 30 do love.update(1/60) end
    c:close("real game carries player with platform", hero.x-startX, sample.x-startPlatformX, 0.02)
    c:truthy("real game rider stays grounded", hero.grounded)
    c:eq("platform is harmless", gameValue("lives"), 3)
    -- Crossing/overlapping decks must not carry the same rider twice.
    sample:reset()
    hero.x, hero.y, hero.vx, hero.vy, hero.grounded = sample.x+16, sample.y-32, 0, 0, true
    hero.world:update(hero, hero.x, hero.y)
    local duplicate = Platform.new(sample.x, sample.y,
        { speed = sample.speed, distance = sample.distance }, hero.world)
    platforms[#platforms+1] = duplicate
    local beforeOverlap = hero.x
    love.update(1/60)
    c:close("overlapping platforms carry only once", hero.x-beforeOverlap, sample.speed/60, 0.02)
    hero.world:remove(duplicate)
    table.remove(platforms)
    local renderOk, renderError = pcall(love.draw)
    c:truthy("platform renders in real game", renderOk, tostring(renderError))
    for _, arg in ipairs(args or {}) do
        if arg == "--preview" then
            local png = require("src.display").getCanvas():newImageData():encode("png")
            local file = assert(io.open(love.filesystem.getSource() .. "/Tests Results/moving_platform_preview.png", "wb"))
            file:write(png:getString())
            file:close()
        end
    end
    hero.x, hero.y = 64, 450
    hero.world:update(hero, hero.x, hero.y)
    love.update(0)
    love.update(2.1)
    c:close("respawn resets platform position", sample.x, startPlatformX, 0.01)
    c:eq("respawn retains remaining lives", gameValue("lives"), 2)
    love.keypressed("r")
    c:close("reload resets platform", gameValue("movingPlatforms")[1].x, startPlatformX, 0.01)
    love.load({ "--level=1.1" })
    return c:summary()
end

return { run = run }
