-- Two wooden blocks drawn in Lua, with horizontal ping-pong motion.
local Platform = {}
Platform.__index = Platform

function Platform.new(x, y, properties, world)
    properties = properties or {}
    local function number(name, default, maximum)
        local value = properties[name] == nil and default or tonumber(properties[name])
        assert(value and value == value and value >= 0 and value <= maximum,
            "moving_platform " .. name .. " must be a number from 0 to " .. maximum)
        return value
    end
    local self = setmetatable({
        startX = x, x = x, y = y, width = 64, height = 16,
        speed = number("speed", 60, 600),
        distance = number("distance", 128, 4096),
        phase = 0, world = world, isMovingPlatform = true,
    }, Platform)
    if world then world:add(self, x, y, self.width, self.height) end
    return self
end

function Platform.filter(_, other)
    -- Never push entities from the side or trap a jumping player underneath.
    -- Terrain and solid fire-bar pivots still limit the travel path.
    if other.isPlayer or other.isEnemy or other.isMovingPlatform then return nil end
    return "slide"
end

function Platform:supports(player, jumping)
    return player and player.grounded and not jumping and player.vy >= 0
        and math.abs(player.y + player.height - self.y) < 0.05
        and player.x + player.width > self.x and player.x < self.x + self.width
end

function Platform:update(dt, player, jumping)
    local oldX = self.x
    local carrying = self:supports(player, jumping)

    if self.distance > 0 then
        self.phase = (self.phase + self.speed * dt) % (self.distance * 2)
    end
    local offset = self.phase <= self.distance and self.phase or self.distance * 2 - self.phase
    local goalX = self.startX + offset
    local actualX, actualY = goalX, self.y
    if self.world then
        actualX, actualY = self.world:move(self, goalX, self.y, Platform.filter)
    end
    if math.abs(actualX - goalX) > 0.001 and self.distance > 0 then
        -- Reverse at an obstructed route instead of accumulating a hidden
        -- target beyond the wall and sticking there until the path returns.
        local actualOffset = math.max(0, math.min(self.distance, actualX - self.startX))
        self.phase = goalX > oldX and self.distance * 2 - actualOffset or actualOffset
    end
    self.x, self.y = actualX, actualY

    if carrying and self.x ~= oldX then
        -- Collision-resolved displacement carries the rider without changing
        -- their own walking velocity or teleporting them through walls.
        player.x, player.y = player.world:move(
            player, player.x + self.x - oldX, player.y, player.filter)
    end
end

function Platform:reset()
    self.x, self.phase = self.startX, 0
    if self.world then self.world:update(self, self.x, self.y) end
end

function Platform:draw()
    local g = love.graphics
    local x, y = math.floor(self.x), math.floor(self.y)
    g.push("all")
    g.setColor(0.12, 0.05, 0.16)
    g.rectangle("fill", x, y, 64, 16)
    g.setColor(0.65, 0.34, 0.17)
    g.rectangle("fill", x+2, y+3, 60, 11)
    g.setColor(0.94, 0.70, 0.36)
    g.rectangle("fill", x+1, y+1, 62, 2)
    g.setColor(0.38, 0.17, 0.08)
    g.rectangle("fill", x+31, y+3, 2, 11)
    g.rectangle("fill", x+2, y+13, 60, 2)
    for block = 0, 1 do
        local bx = x + block * 32
        g.setColor(0.39, 0.18, 0.09)
        g.rectangle("fill", bx+10, y+5, 10, 1)
        g.rectangle("fill", bx+13, y+10, 9, 1)
        for _, nx in ipairs({ 5, 24 }) do
            g.setColor(0.16, 0.08, 0.20)
            g.rectangle("fill", bx+nx, y+7, 4, 4)
            g.setColor(0.68, 0.66, 0.78)
            g.rectangle("fill", bx+nx+1, y+8, 2, 2)
        end
    end
    g.pop()
end

return Platform
