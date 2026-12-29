-- Spike artwork, Tiled placement, and the real game death/respawn flow.
local Runner = require("src.selftest.runner")
local Tilemap = require("src.tilemap")
local Gameplay = require("src.gameplay")
local bump = require("lib.bump")

local function gameValue(name, replacement)
    for index = 1, 64 do
        local key, value = debug.getupvalue(love.update, index)
        if not key then break end
        if key == name then
            if replacement ~= nil then debug.setupvalue(love.update, index, replacement) end
            return value
        end
    end
    error("love.update has no upvalue named " .. name)
end

local function placePlayer(x, y)
    local player = gameValue("player")
    player.x, player.y, player.vx, player.vy = x, y, 0, 0
    player.world:update(player, x, y)
    return player
end

local function run()
    local c = Runner.checks("spikes")
    local tmx = love.filesystem.read("assets/maps/level_1_1.tmx")
    c:falsy("Tiled source embeds all tilesets", tmx:match("<tileset%s+[^>]-source%s*="))
    local image = love.image.newImageData(
        "assets/sprites/enemies/Obstacles/Spike/spikes-brown-32x32.png")
    c:eq("spike tile width", image:getWidth(), 32)
    c:eq("spike tile height", image:getHeight(), 32)
    local upperOpaque, lowerOpaque = 0, 0
    for y = 0, 31 do
        for x = 0, 31 do
            local _, _, _, alpha = image:getPixel(x, y)
            if alpha > 0 then
                if y < 16 then upperOpaque = upperOpaque + 1
                else lowerOpaque = lowerOpaque + 1 end
            end
        end
    end
    c:eq("transparent top half", upperOpaque, 0)
    c:truthy("visible lower-half artwork", lowerOpaque > 0)

    love.keypressed("r")
    local map = gameValue("map")
    local hazards = gameValue("hazards")
    c:truthy("level has painted spikes", #hazards > 0)
    if #hazards == 0 then return c:summary() end
    local spike = hazards[1]
    local hazardCount = #hazards
    c:eq("damage inset six pixels from tile X", spike.x % 32, 6)
    c:eq("damage begins twenty pixels down tile", spike.y % 32, 20)
    c:eq("damage width", spike.width, 20)
    c:eq("damage height", spike.height, 12)

    local world = bump.newWorld(32)
    map:bump_init(world)
    local solid = world:queryRect(spike.x, spike.y, spike.width, spike.height)
    c:eq("spikes are not solid terrain", #solid, 0)

    -- Edit loaded tile data: recognition follows the tile property,
    -- including after moving a layer, rather than special-casing sample coords.
    local layer = map.layers["obstacles"]
    local spikeTile
    for _, tile in pairs(map.tiles) do
        if tile.properties.hazard == "spike" then spikeTile = tile; break end
    end
    local previousTile = layer.data[1][1]
    layer.data[1][1] = spikeTile
    c:eq("painting another tile creates hazard", #Tilemap.getHazards(map), hazardCount + 1)
    layer.data[1][1] = previousTile
    c:eq("erasing tile removes hazard", #Tilemap.getHazards(map), hazardCount)
    layer.x, layer.y = layer.x + 8, layer.y + 4
    local moved = Tilemap.getHazards(map)[1]
    c:eq("layer offset shifts damage X", moved.x, spike.x + 8)
    c:eq("layer offset shifts damage Y", moved.y, spike.y + 4)
    layer.x, layer.y = layer.x - 8, layer.y - 4
    layer.visible = false
    c:eq("hidden layer cannot hurt", #Tilemap.getHazards(map), 0)
    layer.visible = true

    local player = { x = spike.x, y = spike.y - 32, width = 32, height = 32 }
    c:eq("touching top edge is safe", Gameplay.outcome(player, {}, 2560, 350, hazards), nil)
    player.y = player.y - 8
    c:eq("transparent upper half is safe", Gameplay.outcome(player, {}, 2560, 350, hazards), nil)
    player.y = spike.y - 31
    c:eq("overlapping spike tips is lethal", Gameplay.outcome(player, {}, 2560, 350, hazards), "death")
    player.x = spike.x + 32
    c:eq("standing beside spikes is safe", Gameplay.outcome(player, {}, 2560, 350, { spike }), nil)
    -- Overlap the artwork's outer six pixels without entering its damage box.
    local tileLeft = math.floor(spike.x / 32) * 32
    player.x = tileLeft + 6 - player.width
    c:eq("grazing left artwork edge is safe", Gameplay.outcome(player, {}, 2560, 350, { spike }), nil)
    player.x = tileLeft + 26
    c:eq("grazing right artwork edge is safe", Gameplay.outcome(player, {}, 2560, 350, { spike }), nil)
    player.x = tileLeft + 7 - player.width
    c:eq("entering left damage edge still hurts", Gameplay.outcome(player, {}, 2560, 350, { spike }), "death")
    player.x = tileLeft + 25
    c:eq("entering right damage edge still hurts", Gameplay.outcome(player, {}, 2560, 350, { spike }), "death")
    player.x = 2496
    c:eq("finish wins spike overlap", Gameplay.outcome(player, {}, 2560, 350,
        { { x = player.x, y = player.y, width = 32, height = 16 } }), "finish")

    love.load({"--level=1.1"})
    placePlayer(spike.x, spike.y - 40)
    love.update(0)
    c:eq("safe area keeps three lives", gameValue("lives"), 3)
    -- Fall onto the placed spike using actual movement, terrain, and game loop.
    local player = placePlayer(spike.x, spike.y - 40)
    player.vy = 100
    for _ = 1, 60 do
        love.update(1 / 60)
        if gameValue("gameState") ~= "playing" then break end
    end
    c:eq("landing shows death screen", gameValue("gameState"), "died")
    c:eq("landing loses exactly one life", gameValue("lives"), 2)
    love.update(0.1)
    c:eq("continued contact cannot drain lives", gameValue("lives"), 2)
    love.update(1.8) -- plus the 0.1 seconds already elapsed above
    c:eq("spike death waits two seconds", gameValue("gameState"), "died")
    love.update(0.2)
    c:eq("spike death respawns player", gameValue("gameState"), "playing")
    c:eq("respawn keeps two lives", gameValue("lives"), 2)
    local spawnX, spawnY = Tilemap.getSpawn(gameValue("map"), "player_spawn")
    c:eq("respawn X matches Tiled", gameValue("player").x, spawnX)
    c:eq("respawn Y matches Tiled", gameValue("player").y, spawnY)
    c:eq("respawn retains mapped spikes", #gameValue("hazards"), hazardCount)
    c:eq("respawn restores mapped enemies", #gameValue("enemies"),
        #Tilemap.getEnemySpawns(gameValue("map")))

    gameValue("lives", 1)
    placePlayer(spike.x, spike.y - 31)
    love.update(0)
    c:eq("last-life spike offers retry", gameValue("gameState"), "retry_wait")
    c:eq("last-life spike leaves zero lives", gameValue("lives"), 0)
    love.update(2.9)
    c:eq("spike retry waits for input", gameValue("gameState"), "retry_wait")
    love.keypressed("r")
    c:eq("retry restarts play", gameValue("gameState"), "playing")
    c:eq("retry grants three lives", gameValue("lives"), 3)

    local mapW = gameValue("map").width * 32
    gameValue("hazards", { { x = mapW - 64, y = 100, width = 32, height = 16 } })
    placePlayer(mapW - 64, 100)
    love.update(0)
    c:eq("real finish beats spike contact", gameValue("gameState"), "stage_finished")
    c:eq("stage completion keeps lives", gameValue("lives"), 3)
    love.keypressed("r")
    c:eq("reload rebuilds map hazards", #gameValue("hazards"), hazardCount)
    local ok, err = pcall(love.draw)
    c:truthy("level and spikes render", ok, tostring(err))
    return c:summary()
end

return { run = run }
