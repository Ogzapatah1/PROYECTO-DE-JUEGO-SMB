-- Construct a level from its exported map. The caller owns run state, resets,
-- enemy/pickup spawning, inventory carry, narration and music.
local Tilemap = require("src/tilemap")
local Player = require("src/entities/player")
local Camera = require("src/camera")
local Firebar = require("src.obstacles.firebar")
local MovingPlatform = require("src.obstacles.moving_platform")
local Crusher = require("src.obstacles.falling_crusher")
local CrumblingPlatform = require("src.obstacles.crumbling_platform")
local Castle = require("src.castle")
local bump = require("lib/bump")

local LevelLoader = {}

function LevelLoader.load(stage, options)
    local map = Tilemap.load(stage.path)
    local hazards = Tilemap.getHazards(map)
    local castle = map.properties.theme == "castle" and Castle.new(map) or nil
    if castle then
        for _,pool in ipairs(castle.lava) do hazards[#hazards+1]=pool end
    end

    local world = bump.newWorld(options.cellSize)
    map:bump_init(world)
    local firebars = {}
    for _, point in ipairs(Tilemap.getFirebarSpawns(map)) do
        local bar = Firebar.new(point.x, point.y, point.properties, world)
        firebars[#firebars + 1] = bar
        hazards[#hazards + 1] = bar
    end
    local movingPlatforms = {}
    for _, point in ipairs(Tilemap.getMovingPlatformSpawns(map)) do
        movingPlatforms[#movingPlatforms + 1] = MovingPlatform.new(point.x, point.y, point.properties, world)
    end
    local crushers = {}
    for _, point in ipairs(Tilemap.getCrusherSpawns(map)) do
        local crusher = Crusher.new(point.x, point.y, point.properties, world)
        crushers[#crushers + 1] = crusher
        hazards[#hazards + 1] = crusher
    end
    local crumblingPlatforms = {}
    for _, point in ipairs(Tilemap.getCrumblingPlatformSpawns(map)) do
        crumblingPlatforms[#crumblingPlatforms + 1] = CrumblingPlatform.new(point.x, point.y, point.properties, world)
    end

    local spawnX, spawnY = Tilemap.getSpawn(map, "player_spawn")
    if not spawnX then
        spawnX, spawnY = map.width * map.tilewidth / 2, map.tileheight * 4
    end
    local player = Player.new(spawnX, spawnY, world)
    local _, _, mapW, mapH = Tilemap.getBounds(map)
    local camera = Camera.new(mapW, mapH, options.cameraScale)
    camera:update(0, player.x + player.width / 2, player.y + player.height / 2)

    return {
        map = map,
        world = world,
        hazards = hazards,
        castle = castle,
        firebars = firebars,
        movingPlatforms = movingPlatforms,
        crushers = crushers,
        crumblingPlatforms = crumblingPlatforms,
        player = player,
        camera = camera,
    }
end

return LevelLoader
