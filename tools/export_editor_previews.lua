-- Export existing game art, not independently maintained hazard illustrations.
-- Run: lovec . --export-editor-previews
local Export = {}

function Export.run()
    local g = love.graphics
    g.setDefaultFilter("nearest", "nearest")
    local directory = love.filesystem.getSource() .. "/assets/editor/previews/"
    local function save(name, width, height, draw)
        local canvas = g.newCanvas(width, height)
        g.push("all")
        g.setCanvas(canvas); g.clear(0, 0, 0, 0); g.origin(); g.setColor(1, 1, 1, 1)
        draw()
        g.setCanvas(); g.pop()
        local png = canvas:newImageData():encode("png")
        local file = assert(io.open(directory .. name .. ".png", "wb"))
        file:write(png:getString()); file:close()
        canvas:release()
    end
    for name, path in pairs({
        player_spawn = "assets/sprites/Pink_Monster_Idle_4.png",
        dude_monster = "assets/sprites/enemies/3 Dude_Monster/Dude_Monster_Idle_4.png",
        owlet_monster = "assets/sprites/enemies/2 Owlet_Monster/Owlet_Monster_Idle_4.png",
    }) do
        local image = g.newImage(path)
        save(name, 32, 32, function()
            g.draw(image, g.newQuad(0, 0, 32, 32, image:getDimensions()), 0, 0)
        end)
    end
    local platform = require("src.obstacles.moving_platform").new(0, 0)
    save("moving_platform", 64, 16, function() platform:draw() end)
    local crumble = require("src.obstacles.crumbling_platform").new(0, 0)
    save("crumbling_platform", 64, 16, function() crumble:draw() end)
    local crusher = require("src.obstacles.falling_crusher").new(32, 0)
    save("falling_crusher", 64, 64, function() crusher:draw() end)
    local bar = require("src.obstacles.firebar").new(16, 16)
    save("fire_bar", 128, 32, function() bar:draw() end)
    local castle = setmetatable({time = 0, lava = {{x=0,y=0,width=64,height=32}}},
        {__index = require("src.castle")})
    save("lava", 64, 32, function() castle:drawLava() end)
    print("Exported 8 editor previews from the existing game artwork.")
end

return Export
