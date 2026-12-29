local Runner = require("src.selftest.runner")

local function run()
    local c = Runner.checks("display")
    c:eq("window width at 2.5x", love.graphics.getWidth(), 1280)
    c:eq("window height at 2.5x", love.graphics.getHeight(), 720)
    local ok, Display = pcall(require, "src.display")
    c:truthy("logical display module loads", ok, tostring(Display))
    if not ok then return c:summary() end
    c:eq("logical width preserved", Display.WIDTH, 512)
    c:eq("logical height preserved", Display.HEIGHT, 288)
    local canvas = Display.getCanvas()
    c:eq("render canvas width", canvas:getWidth(), 512)
    c:eq("render canvas height", canvas:getHeight(), 288)
    local minFilter, magFilter = canvas:getFilter()
    c:eq("pixel scaling min filter", minFilter, "nearest")
    c:eq("pixel scaling mag filter", magFilter, "nearest")
    local map = require("src.tilemap").load("assets/maps/level_1_1.lua")
    c:eq("STI canvas keeps logical width", map.canvas:getWidth(), 512)
    c:eq("STI canvas keeps logical height", map.canvas:getHeight(), 288)

    local Camera = require("src.camera")
    local camera = Camera.new(2560, 352, 1)
    camera:update(0, 0, 0)
    c:eq("camera left limit is unchanged", camera.x, 256)
    c:eq("camera top limit is unchanged", camera.y, 144)
    local x, y = camera:worldToScreen(camera.x, camera.y)
    c:eq("camera centers at logical X", x, 256)
    c:eq("camera centers at logical Y", y, 144)
    camera:update(0, 2560, 352)
    c:eq("camera right limit is unchanged", camera.x, 2304)
    c:eq("camera bottom limit is unchanged", camera.y, 208)

    -- Capture the real draw path into an output-sized target and verify that
    -- nearest-neighbor output still matches source pixels at a fractional scale.
    -- 2.5x alternates two/three-pixel runs instead of uniform integer blocks.
    local output = love.graphics.newCanvas(1280, 720)
    love.graphics.push("all")
    local previous = love.graphics.getCanvas()
    love.graphics.setCanvas(output)
    love.graphics.clear()
    love.draw()
    c:eq("drawing restores previous canvas", love.graphics.getCanvas(), output)
    love.graphics.setCanvas(previous)
    love.graphics.pop()
    local rendered = output:newImageData()
    local logical = canvas:newImageData()
    for _, point in ipairs({ {10, 10}, {16, 30}, {100, 100}, {250, 200}, {511, 287} }) do
        local lx, ly = point[1], point[2]
        local matches = true
        for dy = 0, 2 do
            for dx = 0, 2 do
                local px = math.floor(lx * Display.SCALE) + dx
                local py = math.floor(ly * Display.SCALE) + dy
                local sx, sy = (px + 0.5) / Display.SCALE, (py + 0.5) / Display.SCALE
                local sourceX, sourceY = math.floor(sx), math.floor(sy)
                -- Exactly-on-edge samples may choose either neighbor because
                -- of GPU floating-point rounding; verify pixel interiors.
                if sx - sourceX > 0.0001 and sy - sourceY > 0.0001 then
                    local r, g, b, a = logical:getPixel(sourceX, sourceY)
                    local rr, gg, bb, aa = rendered:getPixel(px, py)
                    if math.abs(rr-r) > 0.01 or math.abs(gg-g) > 0.01
                        or math.abs(bb-b) > 0.01 or math.abs(aa-a) > 0.01 then
                        matches = false
                    end
                end
            end
        end
        c:truthy("nearest 2.5x samples at " .. lx .. "," .. ly, matches)
    end
    return c:summary()
end

return { run = run }
