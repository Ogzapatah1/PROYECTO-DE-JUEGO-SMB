-- Procedural pixel art and rotating circle hazards. No image assets required.
local Firebar = {}
Firebar.__index = Firebar

local TAU = math.pi * 2
local BALL_RADIUS = 6 -- artwork is 16x16; collision is slightly more forgiving
local MASK = { "  xxxx  ", " xxxxxx ", "xxxxxxxx", "xxxxxxxx",
               "xxxxxxxx", "xxxxxxxx", " xxxxxx ", "  xxxx  " }

function Firebar.new(x, y, properties, world)
    properties = properties or {}
    local function number(name, default, low, high, integer)
        local value = properties[name] == nil and default or tonumber(properties[name])
        assert(value and value == value and value >= low and value <= high
            and (not integer or value % 1 == 0),
            ("fire_bar at (%s,%s): %s must be %s between %s and %s"):format(
                x, y, name, integer and "an integer" or "a number", low, high))
        return value
    end
    local self = setmetatable({ x = x, y = y, kind = "fire_bar" }, Firebar)
    self.length = number("length", 6, 1, 12, true)
    self.speed = number("speed", 60, 0, 360)
    self.direction = properties.direction or "clockwise"
    assert(self.direction == "clockwise" or self.direction == "counterclockwise",
        "fire_bar direction must be clockwise or counterclockwise")
    self.initialAngle = math.rad(number("angle", 0, -360, 360)) % TAU
    self.angularSpeed = math.rad(self.speed) * (self.direction == "clockwise" and 1 or -1)
    self:reset()
    self.pivot = { x = x - 16, y = y - 16, width = 32, height = 32, isFirebarPivot = true }
    if world then world:add(self.pivot, self.pivot.x, self.pivot.y, 32, 32) end
    return self
end

function Firebar:reset()
    self.angle, self.previousAngle, self.sweep = self.initialAngle, self.initialAngle, 0
end

function Firebar:update(dt)
    self.previousAngle = self.angle
    self.sweep = self.angularSpeed * dt
    self.angle = (self.angle + self.sweep) % TAU
end

function Firebar:getFireballPosition(index, angle)
    local distance = 24 + (index - 1) * 16
    angle = angle or self.angle
    return self.x + math.cos(angle) * distance, self.y + math.sin(angle) * distance
end

function Firebar:touches(player)
    -- Sample the actual swept arc as well as its endpoints, so a fast rotation
    -- cannot skip a player between frames. At most one full revolution is needed.
    local sweep = math.min(math.abs(self.sweep), TAU) * (self.sweep < 0 and -1 or 1)
    local reach = 24 + (self.length - 1) * 16
    local steps = math.max(1, math.ceil(math.abs(sweep) * reach / 4))
    for step = 0, steps do
        local angle = self.previousAngle + sweep * step / steps
        for index = 1, self.length do
            local x, y = self:getFireballPosition(index, angle)
            local nearX = math.max(player.x, math.min(x, player.x + player.width))
            local nearY = math.max(player.y, math.min(y, player.y + player.height))
            if (x - nearX)^2 + (y - nearY)^2 < BALL_RADIUS^2 then return true end
        end
    end
    return false
end

function Firebar:draw()
    local g = love.graphics
    g.push("all")
    for index = 1, self.length do
        local x, y = self:getFireballPosition(index)
        x, y = math.floor(x) - 8, math.floor(y) - 8
        for row = 1, 8 do
            for col = 1, 8 do
                if MASK[row]:sub(col, col) == "x" then
                    local distance = (col - 4.5)^2 + (row - 4.5)^2
                    if distance < 3 then g.setColor(1, 0.96, 0.55)
                    elseif distance < 9 then g.setColor(1, 0.65, 0.06)
                    elseif distance < 15 then g.setColor(0.95, 0.25, 0.02)
                    else g.setColor(0.48, 0.08, 0.04) end
                    g.rectangle("fill", x + (col - 1)*2, y + (row - 1)*2, 2, 2)
                end
            end
        end
    end
    local x, y = math.floor(self.x) - 16, math.floor(self.y) - 16
    g.setColor(0.18, 0.10, 0.15)
    g.rectangle("fill", x, y, 32, 32)
    g.setColor(0.48, 0.27, 0.18)
    g.rectangle("fill", x + 2, y + 2, 28, 28)
    g.setColor(0.75, 0.46, 0.27)
    g.rectangle("fill", x + 2, y + 2, 28, 2)
    g.rectangle("fill", x + 2, y + 4, 2, 24)
    g.setColor(0.29, 0.16, 0.14)
    g.rectangle("fill", x + 4, y + 28, 26, 2)
    g.setColor(0.20, 0.17, 0.25)
    g.rectangle("fill", x + 10, y + 10, 12, 12)
    g.setColor(0.58, 0.51, 0.62)
    g.rectangle("fill", x + 12, y + 12, 8, 8)
    g.setColor(0.28, 0.23, 0.34)
    g.rectangle("fill", x + 14, y + 14, 4, 4)
    g.pop()
end

return Firebar
