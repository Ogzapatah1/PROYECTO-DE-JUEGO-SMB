-- Translate visual Tiled objects into the existing gameplay anchors before STI
-- builds sprite batches. The editor pictures must not become stationary copies
-- of the actual animated enemies/hazards in the game.
local EditorObjects = {}

local definitions = {
    player_spawn = {32, 32},
    dude_monster_spawn = {32, 32},
    owlet_monster_spawn = {32, 32},
    mask_dude_spawn = {32, 32},
    parasite_dude_spawn = {48, 48},
    mutated_owlet_spawn = {48, 48},
    moving_platform = {64, 16},
    crumbling_platform = {64, 16},
    falling_crusher = {64, 64, 32, 0},
    fire_bar = {128, 32, 16, 16},
    lava = {64, 32},
    cherry = {32, 32},
}

function EditorObjects.prepare(map)
    local function visit(layers)
        for _, layer in ipairs(layers) do
            if layer.layers then visit(layer.layers) end
            for _, object in ipairs(layer.objects or {}) do
                if object.gid and object.properties and object.properties.editor_preview == true then
                    local def = assert(definitions[object.name], "Unknown visual template: " .. object.name)
                    assert((object.rotation or 0) == 0, "Visual templates must not be rotated: " .. object.name)
                    if object.name ~= "lava" then
                        assert(object.width == def[1] and object.height == def[2],
                            "Keep the original image size for " .. object.name .. "; use its behavior properties instead")
                    end
                    -- Our tilesets explicitly use Tiled's bottom-left alignment.
                    -- Convert the image top-left to the existing runtime anchor.
                    object.x = object.x + (def[3] or 0)
                    object.y = object.y - object.height + (def[4] or 0)
                    object.gid = nil
                    object.shape = object.name == "lava" and "rectangle" or "point"
                    -- Image dimensions are placement previews, not terrain colliders.
                    if object.shape == "point" then object.width, object.height = 0, 0 end
                end
            end
        end
    end
    visit(map.layers)
    return map
end

-- STI accepts table maps with root-relative images. Keep the exported map's
-- relative paths working when loading its table for preprocessing.
function EditorObjects.rebaseImages(map, directory)
    local function image(owner)
        if type(owner.image) == "string" and owner.image ~= "" then
            owner.image = directory .. owner.image
        end
    end
    for _, tileset in ipairs(map.tilesets) do
        image(tileset)
        for _, tile in ipairs(tileset.tiles or {}) do image(tile) end
    end
    local function visit(layers)
        for _, layer in ipairs(layers) do
            if layer.type == "imagelayer" then image(layer) end
            if layer.layers then visit(layer.layers) end
        end
    end
    visit(map.layers)
end

return EditorObjects
