-- Corner HUD only. The caller owns gameplay state; this module only draws it.
local Display = require("src.display")
local Hud = {}
local debugFont, livesFont

function Hud.draw(data)
    if not debugFont then
        debugFont = love.graphics.newFont(12)
        livesFont = love.graphics.newFont(12)
        debugFont:setFilter("nearest", "nearest")
        livesFont:setFilter("nearest", "nearest")
    end
    love.graphics.push("all")
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.setFont(debugFont)
    love.graphics.print("arrows=move Z=run X=jump C=throw Tab=pause R=reload", 10, 10)
    love.graphics.print(("cam (%.0f, %.0f)"):format(data.cameraX, data.cameraY), 10, 26)
    love.graphics.setFont(livesFont)
    love.graphics.printf(("stage: %s"):format(data.stageName), 10, 10, Display.WIDTH - 20, "right")
    love.graphics.printf(("lives: %d"):format(data.lives), 10, 26, Display.WIDTH - 20, "right")
    love.graphics.printf(("continues: %d"):format(data.continues), 10, 42, Display.WIDTH - 20, "right")
    if data.rockPowerTime > 0 then
        love.graphics.printf(("rocks: %ds"):format(math.ceil(data.rockPowerTime)),10,58,Display.WIDTH-20,"right")
    end
    love.graphics.pop()
end

return Hud
