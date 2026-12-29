-- Fixed logical view; only the completed frame is enlarged for the window.
-- Keep this module safe to require from conf.lua, before graphics initializes.
local Display = { WIDTH = 512, HEIGHT = 288, SCALE = 2.5 }
local canvas

function Display.load()
    if not canvas then
        canvas = love.graphics.newCanvas(Display.WIDTH, Display.HEIGHT)
        canvas:setFilter("nearest", "nearest")
    end
end

function Display.getCanvas()
    return canvas
end

function Display.render(drawGame)
    local graphics = love.graphics
    local previousCanvas = graphics.getCanvas()
    graphics.push("all")
    graphics.setCanvas(canvas)
    graphics.origin()
    graphics.setColor(1, 1, 1, 1)
    graphics.setBlendMode("alpha")
    graphics.clear(graphics.getBackgroundColor())
    drawGame()

    graphics.setCanvas(previousCanvas)
    graphics.origin()
    graphics.setColor(1, 1, 1, 1)
    graphics.setBlendMode("alpha", "premultiplied")
    graphics.draw(canvas, 0, 0, 0, Display.SCALE, Display.SCALE)
    graphics.pop()
end

return Display
