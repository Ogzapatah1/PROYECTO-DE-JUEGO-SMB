-- src/tilemap.lua
--
-- PURPOSE: Load and draw Tiled maps via STI.
--          This is the bridge between the map file and the game.
--
-- REQUIRE CHAIN:
--   main.lua → src/tilemap.lua → lib/sti → lib/anim8 (indirect)
--
-- FLOW:
--   1. love.load: map = Tilemap.load("assets/maps/level_1_1.lua")
--   2. love.update(dt): map:update(dt)
--   3. love.draw(): Camera.attach(); map:draw(-camera.x, -camera.y, camera.scale); Camera.detach()

local sti = require("lib/sti")
local Display = require("src.display")
local EditorObjects = require("src.editor_objects")


local Tilemap = {}
local SPIKE_INSET_X = 6 -- forgive visual edge grazes on each side of the tile
local SPIKE_HITBOX_HEIGHT = 12


-- ─── TILEMAP.LOAD ────────────────────────────────────────────────────────────
-- Load a map file and return the STI map object.
-- Plugins are loaded here — bump plugin registers collision data.

function Tilemap.load(path)
    local data = assert(love.filesystem.load(path))()
    EditorObjects.prepare(data)
    EditorObjects.rebaseImages(data, path:match("^(.*[/\\])") or "")
    local map = sti(data, { "bump" })
    map:resize(Display.WIDTH, Display.HEIGHT)
    return map
end


-- ─── TILEMAP.GETSPAWN ────────────────────────────────────────────────────────
-- Return the player spawn point from the "spawn" object layer.
-- Tiled point objects have x,y in pixels already.

function Tilemap.getSpawn(map, objectName)
    local spawnLayer = map.layers["spawn"]
    if not spawnLayer then return nil end
    for _, obj in ipairs(spawnLayer.objects) do
        if obj.name == objectName then
            return obj.x, obj.y
        end
    end
    return nil
end

-- Return every matching point in map order. Their coordinates mark entity top-lefts.
function Tilemap.getSpawns(map, objectName)
    local points = {}
    local spawnLayer = map.layers["spawn"]
    if not spawnLayer then return points end

    for _, obj in ipairs(spawnLayer.objects) do
        if obj.name == objectName and obj.shape == "point" then
            points[#points + 1] = { x = obj.x, y = obj.y }
        end
    end

    return points
end


-- Keep the Tiled object's order, so both types use the same spawning flow.
function Tilemap.getEnemySpawns(map)
    local types = {
        dude_monster_spawn = "dude_monster",
        owlet_monster_spawn = "owlet_monster",
        mask_dude_spawn = "mask_dude",
        parasite_dude_spawn = "parasite_dude",
        mutated_owlet_spawn = "mutated_owlet",
    }
    local points = {}
    local layer = map.layers["spawn"]
    for _, object in ipairs(layer and layer.objects or {}) do
        local kind = types[object.name]
        if kind and object.shape == "point" then
            points[#points + 1] = { x = object.x, y = object.y, kind = kind }
        end
    end
    return points
end

-- Spikes are painted tiles, rendered by STI, not solid bump terrain.
-- Each 32x32 image has a transparent top half. Damage covers the central
-- 20x12 area at the bottom, leaving six safe pixels on each side.
-- Read tile properties instead of a fixed GID so new maps can reuse the tileset.
function Tilemap.getHazards(map)
    local hazards = {}
    for _, layer in ipairs(map.layers) do
        if layer.type == "tilelayer" and layer.visible ~= false then
            for y, row in ipairs(layer.data) do
                for x, tile in pairs(row) do
                    if tile.properties and tile.properties.hazard == "spike" then
                        local tileX, tileY = map:getLayerTilePosition(layer, tile, x, y)
                        hazards[#hazards + 1] = {
                            x = tileX + layer.x + SPIKE_INSET_X,
                            y = tileY + layer.y + 32 - SPIKE_HITBOX_HEIGHT,
                            width = 32 - SPIKE_INSET_X * 2,
                            height = SPIKE_HITBOX_HEIGHT,
                            kind = "spike",
                        }
                    end
                end
            end
        end
    end
    return hazards
end

-- Return the map bounds in pixels (for camera limits).
-- Point coordinates mark the pivot center; custom properties tune each bar.
function Tilemap.getFirebarSpawns(map)
    local points = {}
    for _, layer in ipairs(map.layers) do
        if layer.type == "objectgroup" and layer.visible ~= false then
            for _, object in ipairs(layer.objects or {}) do
                if object.name == "fire_bar" and object.shape == "point" and object.visible ~= false then
                    points[#points + 1] = {
                        x = object.x + (layer.x or 0),
                        y = object.y + (layer.y or 0),
                        properties = object.properties or {},
                    }
                end
            end
        end
    end
    return points
end

-- Moving-platform points mark the top-left of the 64x16 deck.
function Tilemap.getMovingPlatformSpawns(map)
    local points = {}
    for _, layer in ipairs(map.layers) do
        if layer.type == "objectgroup" and layer.visible ~= false then
            for _, object in ipairs(layer.objects or {}) do
                if object.name == "moving_platform" and object.shape == "point" and object.visible ~= false then
                    points[#points + 1] = {
                        x = object.x + (layer.x or 0),
                        y = object.y + (layer.y or 0),
                        properties = object.properties or {},
                    }
                end
            end
        end
    end
    return points
end

-- Shared Point reader for procedural hazards. Include layer placement and ignore
-- hidden objects, just as fire-bar and moving-platform placement does.
local function getPoints(map, name)
    local points = {}
    for _, layer in ipairs(map.layers) do
        if layer.type == "objectgroup" and layer.visible ~= false then
            for _, object in ipairs(layer.objects or {}) do
                if object.name == name and object.shape == "point" and object.visible ~= false then
                    points[#points + 1] = {
                        x = object.x + (layer.x or 0),
                        y = object.y + (layer.y or 0),
                        properties = object.properties or {},
                    }
                end
            end
        end
    end
    return points
end

function Tilemap.getCrusherSpawns(map)
    -- Leave coordinates as authored: Crusher.new interprets them as top-middle.
    return getPoints(map, "falling_crusher")
end

function Tilemap.getCrumblingPlatformSpawns(map)
    return getPoints(map, "crumbling_platform")
end

function Tilemap.getCherrySpawns(map)
    return getPoints(map, "cherry")
end

function Tilemap.getBounds(map)
    return 0, 0, map.width * map.tilewidth, map.height * map.tileheight
end


return Tilemap
