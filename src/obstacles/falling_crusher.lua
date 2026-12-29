-- A proximity-triggered stone crusher, drawn as pixel art in Lua.
local Crusher = {}
Crusher.__index = Crusher

function Crusher.new(x, y, properties, world)
    -- The Tiled Point marks the top-middle; physics/drawing use top-left.
    local left = x - 32
    properties = properties or {}
    local function number(name, default, low, high)
        local value = properties[name] == nil and default or tonumber(properties[name])
        assert(value and value == value and value >= low and value <= high,
            "falling_crusher " .. name .. " must be between " .. low .. " and " .. high)
        return value
    end
    local self = setmetatable({
        x = left, y = y, startY = y, width = 64, height = 64,
        distance = number("distance", 160, 1, 4096),
        fallSpeed = number("fall_speed", 420, 1, 1200),
        riseSpeed = number("rise_speed", 90, 1, 600),
        warningDelay = number("warning_delay", 0.35, 0.05, 5),
        holdDelay = number("hold_delay", 0.8, 0.05, 10),
        triggerRange = number("trigger_range", 32, 0, 512),
        world = world, kind = "falling_crusher", isCrusher = true,
    }, Crusher)
    if world then world:add(self, self.x, y, self.width, self.height) end
    self:reset()
    return self
end

function Crusher.filter(_, other)
    -- Only solid terrain/pivots stop its fall. It damages rather than pushes
    -- Pink Monster, and never treats a disappearing deck as a permanent floor.
    if other.isPlayer or other.isEnemy or other.isCrusher
        or other.isMovingPlatform or other.isCrumblingPlatform then return nil end
    return "slide"
end

function Crusher:reset()
    self.y, self.state, self.timer = self.startY, "idle", 0
    self.sweepTop, self.sweepBottom = self.y, self.y + self.height
    if self.world then self.world:update(self, self.x, self.y) end
end

function Crusher:moveVertically(goalY)
    -- Crushers have a fixed vertical rail. General-purpose overlap resolution
    -- can push an embedded crusher up/sideways, reversing the attack. Instead,
    -- sweep its leading edge against terrain and keep the authored X unchanged.
    local oldY = self.y
    local actualY = math.max(self.startY, math.min(self.startY + self.distance, goalY))
    if self.world and actualY ~= oldY then
        local items, count = self.world:queryRect(self.x, math.min(oldY, actualY),
            self.width, self.height + math.abs(actualY - oldY),
            function(other) return other ~= self and Crusher.filter(self, other) ~= nil end)
        for index = 1, count do
            local _, top, _, height = self.world:getRect(items[index])
            local bottom = top + height
            -- Allow a raised block to be mounted slightly into its ceiling.
            -- Ignore that mounting overlap on both legs of the same rail.
            local mountingCeiling = top < self.startY and bottom > self.startY
            if not mountingCeiling then
                if goalY > oldY and top >= oldY + self.height - 0.001 then
                    actualY = math.max(oldY, math.min(actualY, top - self.height))
                elseif goalY < oldY and bottom <= oldY + 0.001 then
                    actualY = math.min(oldY, math.max(actualY, bottom))
                end
            end
        end
        self.world:update(self, self.x, actualY)
    end
    return actualY
end

function Crusher:update(dt, player)
    self.sweepTop, self.sweepBottom = self.y, self.y + self.height
    local remaining = dt
    for _ = 1, 8 do
        if self.state == "idle" then
            if not player or player.y < self.y + self.height
                or player.x + player.width <= self.x - self.triggerRange
                or player.x >= self.x + self.width + self.triggerRange then break end
            self.state, self.timer = "warning", self.warningDelay
        elseif self.state == "warning" or self.state == "landed" then
            local used = math.min(remaining, self.timer)
            self.timer, remaining = self.timer - used, remaining - used
            if self.timer > 0 then break end
            self.state = self.state == "warning" and "falling" or "rising"
        else
            local falling = self.state == "falling"
            local target = falling and (self.startY + self.distance) or self.startY
            local speed = falling and self.fallSpeed or self.riseSpeed
            local travel = math.min(math.abs(target - self.y), speed * remaining)
            local oldY = self.y
            local goalY = oldY + (falling and travel or -travel)
            local actualY = self:moveVertically(goalY)
            self.y = actualY
            self.sweepTop = math.min(self.sweepTop, self.y)
            self.sweepBottom = math.max(self.sweepBottom, self.y + self.height)
            remaining = math.max(0, remaining - math.abs(self.y - oldY) / speed)
            local blocked = math.abs(actualY - goalY) > 0.001
            if math.abs(self.y - target) < 0.001 or blocked then
                if falling then
                    self.state, self.timer = "landed", self.holdDelay
                else
                    self.state = "idle"
                    break -- Re-arm on the next frame, never loop forever on large dt.
                end
            else break end
        end
        if remaining <= 0 then break end
    end
end

function Crusher:touches(player)
    -- Forgiving inset, plus the swept vertical path: a fast fall cannot skip
    -- over the player in a single frame, even if it immediately hits the floor.
    return player.x < self.x + self.width - 4 and player.x + player.width > self.x + 4
        and player.y < self.sweepBottom - 4 and player.y + player.height > self.sweepTop + 4
end

function Crusher:draw()
    local g = love.graphics
    local shake = self.state == "warning" and (math.floor(self.timer * 24) % 2 == 0 and 1 or -1) or 0
    local x, y = math.floor(self.x) + shake, math.floor(self.y)
    g.push("all")
    g.setColor(0.13, 0.10, 0.20); g.rectangle("fill", x, y, 64, 64)
    g.setColor(0.43, 0.39, 0.51); g.rectangle("fill", x+3, y+3, 58, 58)
    g.setColor(0.72, 0.68, 0.76)
    g.rectangle("fill", x+3, y+3, 58, 4); g.rectangle("fill", x+3, y+7, 4, 49)
    g.setColor(0.26, 0.22, 0.34)
    g.rectangle("fill", x+7, y+56, 54, 5); g.rectangle("fill", x+56, y+7, 5, 49)
    -- Chipped corners, carved brows, eyes and a gritted mouth.
    for _, offset in ipairs({0, 56}) do
        g.setColor(0.13, 0.10, 0.20); g.rectangle("fill", x+offset, y, 8, 4)
        g.rectangle("fill", x+offset, y+60, 8, 4)
    end
    g.setColor(0.20, 0.15, 0.26)
    g.rectangle("fill", x+13, y+20, 16, 5); g.rectangle("fill", x+35, y+20, 16, 5)
    g.rectangle("fill", x+17, y+25, 12, 12); g.rectangle("fill", x+35, y+25, 12, 12)
    if self.state == "idle" or self.state == "rising" then g.setColor(0.94, 0.70, 0.35)
    else g.setColor(1, 0.30, 0.15) end
    g.rectangle("fill", x+22, y+27, 5, 6); g.rectangle("fill", x+37, y+27, 5, 6)
    g.setColor(0.16, 0.12, 0.23); g.rectangle("fill", x+19, y+43, 26, 9)
    g.setColor(0.80, 0.75, 0.70)
    for tx = 21, 41, 5 do g.rectangle("fill", x+tx, y+45, 3, 5) end
    g.setColor(0.29, 0.24, 0.36)
    g.rectangle("fill", x+10, y+9, 8, 2); g.rectangle("fill", x+46, y+50, 5, 2)
    g.pop()
end

return Crusher
