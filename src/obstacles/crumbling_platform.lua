-- A cracked stone deck that crumbles after being stood on, then reforms.
local Platform = {}
Platform.__index = Platform

function Platform.new(x, y, properties, world)
    properties = properties or {}
    local function number(name, default, low, high)
        local value = properties[name] == nil and default or tonumber(properties[name])
        assert(value and value == value and value >= low and value <= high,
            "crumbling_platform " .. name .. " must be between " .. low .. " and " .. high)
        return value
    end
    local self = setmetatable({
        x = x, y = y, width = 64, height = 16, world = world,
        crumbleDelay = number("crumble_delay", 0.65, 0.1, 10),
        respawnDelay = number("respawn_delay", 3, 0, 60),
        isCrumblingPlatform = true,
    }, Platform)
    self:reset()
    return self
end

function Platform:reset()
    self.state, self.timer, self.goneTime = "ready", 0, 0
    if self.world and not self.world:hasItem(self) then
        self.world:add(self, self.x, self.y, self.width, self.height)
    end
end

function Platform:supports(player, jumping)
    return self.state ~= "gone" and player and player.grounded and not jumping and player.vy >= 0
        and math.abs(player.y + player.height - self.y) < 0.05
        and player.x + player.width > self.x and player.x < self.x + self.width
end

function Platform:update(dt, player, jumping)
    if self.state == "ready" and self:supports(player, jumping) then
        self.state, self.timer = "cracking", self.crumbleDelay
    end
    if self.state == "cracking" then
        self.timer = self.timer - dt
        if self.timer <= 0 then
            self.state, self.goneTime = "gone", -self.timer
            if self.world and self.world:hasItem(self) then self.world:remove(self) end
            if player and self:supportsFeet(player) then player.grounded = false end
        end
    elseif self.state == "gone" then
        self.goneTime = self.goneTime + dt
    end
    if self.state == "gone" and self.respawnDelay > 0 and self.goneTime >= self.respawnDelay then
        -- Wait until the space is clear instead of reforming inside an entity.
        local occupied = false
        if self.world then
            local _, count = self.world:queryRect(self.x, self.y, self.width, self.height,
                function(item) return item.isPlayer or item.isEnemy end)
            occupied = count > 0
        end
        if not occupied then self:reset() end
    end
end

function Platform:supportsFeet(player)
    return math.abs(player.y + player.height - self.y) < 0.05
        and player.x + player.width > self.x and player.x < self.x + self.width
end

function Platform:draw()
    local g = love.graphics
    g.push("all")
    if self.state == "gone" then
        if self.goneTime < 0.4 then
            g.setColor(0.46, 0.35, 0.31, 1 - self.goneTime / 0.4)
            for n = 0, 5 do
                g.rectangle("fill", math.floor(self.x+n*11),
                    math.floor(self.y+8+self.goneTime*self.goneTime*300+n%2*4), 6, 5)
            end
        end
        g.pop(); return
    end
    local shaking = self.state == "cracking"
    local x = math.floor(self.x) + (shaking and (math.floor(self.timer*30)%2 == 0 and 1 or -1) or 0)
    local y = math.floor(self.y)
    g.setColor(0.16, 0.10, 0.19); g.rectangle("fill", x, y, 64, 16)
    g.setColor(0.55, 0.40, 0.32); g.rectangle("fill", x+2, y+3, 60, 10)
    g.setColor(0.85, 0.65, 0.43); g.rectangle("fill", x+1, y+1, 62, 3)
    g.setColor(0.32, 0.22, 0.24); g.rectangle("fill", x+2, y+13, 60, 2)
    -- Two chipped stone blocks; cracks spread as the timer runs down.
    g.setColor(0.22, 0.14, 0.20)
    g.rectangle("fill", x+31, y+4, 2, 11)
    g.rectangle("fill", x+14, y+3, 2, 5); g.rectangle("fill", x+12, y+7, 3, 2)
    g.rectangle("fill", x+47, y+5, 2, 6); g.rectangle("fill", x+49, y+9, 3, 2)
    if shaking then
        g.setColor(0.13, 0.08, 0.16)
        local progress = 1 - math.max(0, self.timer) / self.crumbleDelay
        g.rectangle("fill", x+17, y+8, 2, math.ceil(progress*7))
        g.rectangle("fill", x+39, y+3, 2, math.ceil(progress*10))
        g.rectangle("fill", x+21, y+11, math.ceil(progress*8), 2)
    end
    g.pop()
end

return Platform
