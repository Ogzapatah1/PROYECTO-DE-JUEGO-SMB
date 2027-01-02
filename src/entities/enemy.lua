-- src/entities/enemy.lua
--
-- Shared enemy animation, gravity, and bump collision.
-- Each enemy type selects its own sprites and behavior module.

local Animation = require("src/animation")
local parasitePath = "assets/sprites/enemies/Parasite Dude/"
local function parasiteState(file, frames, duration)
    return {path=parasitePath..file..".png", frames=frames, duration=duration, frameW=48, frameH=48}
end
local enemyTypes = {
    mutated_owlet = {
        behavior = require("src.ai.mutated_owlet"),
        frontIdle = true,
        health = 7, width = 40, height = 48, drawOffsetY = 1,
        states = {
            idle={path="assets/sprites/enemies/Mutated Owlet/Idle.png",frames=4,duration=0.15,frameW=48,frameH=48},
            walk={path="assets/sprites/enemies/Mutated Owlet/Walk.png",frames=6,duration=0.12,frameW=48,frameH=48},
            run={path="assets/sprites/enemies/Mutated Owlet/Run.png",frames=6,duration=0.09,frameW=48,frameH=48},
            charge={path="assets/sprites/enemies/Mutated Owlet/Run.png",frames=6,duration=0.055,frameW=48,frameH=48},
            hit={path="assets/sprites/enemies/Mutated Owlet/Idle.png",frames=4,duration=0.15,frameW=48,frameH=48},
            death={path="assets/sprites/enemies/Mutated Owlet/Idle.png",frames=4,duration=0.15,frameW=48,frameH=48},
        },
    },
    parasite_dude = {
        behavior = require("src.ai.dude_monster"),
        health = 5, width = 40, height = 48, drawOffsetY = 1,
        states = {
            idle=parasiteState("Idle",1,1),
            walk=parasiteState("Walk",6,0.12),
            run=parasiteState("Run",6,0.08),
            -- PixelLab supplied locomotion only: hold the idle pose for hit/fade.
            hit=parasiteState("Idle",1,1),
            death=parasiteState("Idle",1,1),
        },
    },
    dude_monster = {
        behavior = require("src/ai/dude_monster"),
        prefix = "assets/sprites/enemies/3 Dude_Monster/Dude_Monster_",
    },
    owlet_monster = {
        behavior = require("src/ai/owlet_monster"),
        prefix = "assets/sprites/enemies/2 Owlet_Monster/Owlet_Monster_",
    },
    mask_dude = {
        behavior = require("src.ai.mask_dude"),
        health = 5,
        states = {
            idle={path="assets/sprites/enemies/Mask Dude/Idle (32x32).png",frames=11,duration=0.10},
            walk={path="assets/sprites/enemies/Mask Dude/Run (32x32).png",frames=12,duration=0.08},
            run={path="assets/sprites/enemies/Mask Dude/Run (32x32).png",frames=12,duration=0.06},
            jump={path="assets/sprites/enemies/Mask Dude/Jump (32x32).png",frames=1,duration=1},
            fall={path="assets/sprites/enemies/Mask Dude/Fall (32x32).png",frames=1,duration=1},
            hit={path="assets/sprites/enemies/Mask Dude/Hit (32x32).png",frames=7,duration=0.04},
            death={path="assets/sprites/enemies/Mask Dude/Hit (32x32).png",frames=7,duration=0.07},
        },
    },
}

local GRAVITY    = 700    -- px per second²
local CONTACT_INSET_X = 6 -- contact only; keep the full 32x32 terrain collider
local CONTACT_INSET_Y = 4

local Enemy = {}
Enemy.__index = Enemy

function Enemy.new(x, y, world, kind)
    local self = setmetatable({}, Enemy)
    self.kind = kind or "dude_monster"
    local definition = assert(enemyTypes[self.kind], "Unknown enemy type: " .. self.kind)
    self.behavior = definition.behavior
    self.frontIdle = definition.frontIdle

    self.x = x
    self.y = y
    self.spawnX = x -- Stable encounter identity, even after patrol/chase movement.
    self.width = definition.width or 32
    self.height = definition.height or 32
    self.drawOffsetY = definition.drawOffsetY or 0
    self.vx = 0
    self.vy = 0
    self.grounded = false
    self.world = world
    self.direction = -1
    self.behaviorState = "patrol"
    self.isEnemy = true
    self.maxHealth = definition.health or 1
    self.health, self.hitTime = self.maxHealth, 0
    self.isBoss = self.maxHealth > 1
    self.canHop = self.kind == "mask_dude"
    self.jumpCooldown = self.behavior.jumpInterval

    -- Build animation controller
    self.anim = Animation.new(definition.states or {
        idle = { path = definition.prefix .. "Idle_4.png", frames = 4, duration = 0.15 },
        walk = { path = definition.prefix .. "Walk_6.png", frames = 6, duration = 0.12 },
        run = { path = definition.prefix .. "Run_6.png", frames = 6, duration = 0.08 },
        death = { path = definition.prefix .. "Death_8.png", frames = 8, duration = 0.08 },
    })
    self.anim:setState("idle")

    -- Add to bump collision world if provided
    if self.world then
        self.world:add(self, self.x, self.y, self.width, self.height)
    end

    return self
end

-- Pass through the player for movement; Gameplay.outcome applies contact death.
-- Slide against solid terrain tiles.
function Enemy.filter(item, other)
    if other.isCrusher then return "cross" end
    if other.isCrumblingPlatform then
        if item.vy >= 0 and item.y + item.height <= other.y + 0.05 then return "slide" end
        return nil
    end
    if other.isPlayer or (other.getInfo and other:getInfo()) then
        return "cross"
    end
    return "slide"
end

function Enemy:getContactBox()
    return {
        x = self.x + CONTACT_INSET_X,
        y = self.y + CONTACT_INSET_Y,
        width = self.width - CONTACT_INSET_X * 2,
        height = self.height - CONTACT_INSET_Y * 2,
    }
end

function Enemy:defeat()
    if self.dead then return end
    self.health = 0
    self.dead, self.deathRemaining, self.vx, self.vy = true, self.isBoss and 0.79 or 0.64, 0, 0
    self.deathElapsed = 0
    if self.world and self.world:hasItem(self) then self.world:remove(self) end
    self.anim:setState("death")
    if self.frontIdle then self.anim:setDirection(1) end
end

function Enemy:takeHit()
    if self.dead or self.escaping then return false end
    if self.behavior.canTakeHit and not self.behavior.canTakeHit(self) then return false end
    self.health = math.max(0,self.health-1)
    if self.escapeHealth and self.health<=self.escapeHealth then
        self.escaping=true
        self.vx,self.vy=0,0
        if self.world and self.world:hasItem(self) then self.world:remove(self) end
        return true
    end
    if self.health == 0 then self:defeat()
    elseif self.isBoss then
        self.hitTime=0.28
        self.anim:setState("hit")
        self.anim.currentAnim:gotoFrame(1)
    end
    return true
end

local function isTerrain(item)
    return not item.isPlayer and not item.isEnemy and not item.isCrusher
end

-- Ask bump whether the leading foot will still have terrain after a step.
function Enemy:hasGroundAhead(direction, distance)
    if not self.world then return true end
    local probeX = direction < 0
        and self.x - distance - 1
        or self.x + self.width + distance
    local _, count = self.world:queryRect(
        probeX, self.y + self.height + 1, 1, 2, isTerrain)
    return count > 0
end

function Enemy:update(dt, playerX)
    if self.escaping then return end
    -- Small physics steps make edge checks reliable even on a slow frame.
    if self.isBoss and dt > 1/120+0.000001 then
        local remaining=dt
        while remaining>0.000001 do
            local step=math.min(remaining,1/120)
            self:update(step,playerX)
            remaining=remaining-step
        end
        return
    end
    if self.dead then
        local stripDuration=self.isBoss and 0.49 or 0.64
        self.anim:update(math.min(dt,math.max(0,stripDuration-self.deathElapsed-0.001)))
        self.deathElapsed=self.deathElapsed+dt
        self.deathRemaining = math.max(0,self.deathRemaining-dt)
        self.finished = self.deathRemaining == 0
        return
    end
    self.hitTime=math.max(0,self.hitTime-dt)
    local playerDx = playerX and playerX - self.x or nil
    local leftSafe, rightSafe = true, true
    if self.behavior.avoidsCliffs ~= false then
        local probeDistance = self.behavior.MAX_SPEED * dt
        leftSafe = self:hasGroundAhead(-1, probeDistance)
        rightSafe = self:hasGroundAhead(1, probeDistance)
        if self.canHop then
            local floorY=self.jumpFloor or (self.y+self.height)
            leftSafe=self.behavior.supported(self,self.x-probeDistance,floorY)
            rightSafe=self.behavior.supported(self,self.x+probeDistance,floorY)
        end
    end
    local speed
    if self.behavior.update then
        self.behaviorState,self.direction,speed=self.behavior.update(self,dt,playerDx,leftSafe,rightSafe)
    else
        self.behaviorState, self.direction, speed = self.behavior.decide(
            self.behaviorState, self.direction, playerDx, leftSafe, rightSafe)
    end
    self.vx = self.direction * speed

    if self.canHop then
        if self.behaviorState=="attack" then self.jumpCooldown=math.max(0,self.jumpCooldown-dt) end
        if self.grounded and not self.jumpFloor and self.behaviorState=="attack"
            and self.jumpCooldown==0 and self.hitTime==0 and self.behavior.canJump(self,self.direction) then
            self.jumpFloor=self.y+self.height
            self.jumpDirection=self.direction
            self.vy=-self.behavior.jumpSpeed
            self.grounded=false
            self.jumpCooldown=self.behavior.jumpInterval
        end
        if self.jumpFloor then
            self.direction=self.jumpDirection
            local goalX=self.x+self.direction*self.behavior.MAX_SPEED*dt
            self.vx=self.behavior.supported(self,goalX,self.jumpFloor) and self.direction*self.behavior.MAX_SPEED or 0
        end
    end

    -- Apply gravity
    self.vy = self.vy + GRAVITY * dt

    -- Collision movement via bump
    if self.world then
        local goalX = self.x + self.vx * dt
        local goalY = self.y + self.vy * dt

        local actualX, actualY, cols, len = self.world:move(self, goalX, goalY, Enemy.filter)

        self.grounded = false
        local hitWall = false
        for i = 1, len do
            if cols[i].normal.y == -1 then
                self.grounded = true
                self.vy = 0
            end
            if cols[i].normal.x ~= 0 then hitWall = true end
        end

        if hitWall then
            self.vx = 0
            if self.behavior.onWall then self.behavior.onWall(self) end
            if self.behaviorState == "patrol" then
                self.direction = -self.direction
            end
        end

        self.x = actualX
        self.y = actualY
        if self.canHop and self.grounded then self.jumpFloor=nil end
    else
        self.x = self.x + self.vx * dt
        self.y = self.y + self.vy * dt
    end

    -- Update sprite direction and animation state
    self.anim:setDirection(self.direction)
    if self.isBoss and self.hitTime>0 then
        self.anim:setState("hit")
        if self.frontIdle then self.anim:setDirection(1) end
    elseif self.behavior.animation then
        local animation,direction=self.behavior.animation(self)
        self.anim:setState(animation)
        self.anim:setDirection(direction)
    elseif self.canHop and not self.grounded then self.anim:setState(self.vy<0 and "jump" or "fall")
    elseif self.vx ~= 0 then
        self.anim:setState(self.behaviorState == "attack" and "run" or "walk")
    else
        self.anim:setState("idle")
    end

    self.anim:update(dt)
end

function Enemy:draw()
    love.graphics.push("all")
    if self.escaping then love.graphics.setColor(1,1,1,self.escapeAlpha or 1) end
    if self.isBoss and self.dead then love.graphics.setColor(1,1,1,math.min(1,self.deathRemaining/0.3)) end
    if (self.kind == "parasite_dude" or self.kind=="mutated_owlet") and not self.dead and self.hitTime > 0 then
        love.graphics.setColor(1,0.45,0.55)
    end
    local spriteShader=self.behavior.spriteShader and self.behavior.spriteShader(self)
    local previousShader=love.graphics.getShader()
    if spriteShader then love.graphics.setShader(spriteShader) end
    self.anim:draw(self.x + self.width / 2, self.y + self.height / 2 + self.drawOffsetY)
    if spriteShader then love.graphics.setShader(previousShader) end
    if self.isBoss and not self.dead and not self.escaping then
        local g=love.graphics
        local segmentWidth, gap=6,2
        local totalWidth=segmentWidth*self.maxHealth+(self.maxHealth-1)*gap
        local left=math.floor(self.x+self.width/2-totalWidth/2)
        g.setColor(0.04,0.02,0.04);g.rectangle("fill",left-2,math.floor(self.y)-11,totalWidth+4,8)
        for segment=1,self.maxHealth do
            if segment<=self.health then g.setColor(1,0.22,0.2) else g.setColor(0.25,0.14,0.16) end
            g.rectangle("fill",left+(segment-1)*(segmentWidth+gap),math.floor(self.y)-9,segmentWidth,4)
        end
    end
    if self.behavior.draw then self.behavior.draw(self) end
    love.graphics.pop()
end

return Enemy
