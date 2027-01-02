-- src/entities/player.lua
--
-- PURPOSE: Own EVERYTHING about the player: position, velocity, physics,
--          animation state, and how input maps to movement.
--
-- WHY THIS MATTERS:
-- main.lua should never know "how to move a player". It only knows
-- "there is a player, update it, draw it". All the details live here,
-- Enemy entities can use a similar module structure.
--
-- REQUIRE CHAIN:
--   main.lua → src/entities/player.lua → src/animation.lua → lib/anim8
--                                        → src/input.lua
--                                        → lib/bump (for collision)

local Input     = require("src/input")
local Animation = require("src/animation")
local bump      = require("lib/bump")
local Inventory = require("src.inventory")


-- ─── TUNING CONSTANTS ────────────────────────────────────────────────────────
-- Player movement and jump values live here while we tune game feel.

local GRAVITY     = 700    -- px per second² (how fast we fall)
local WALK_SPEED  = 120    -- px per second while walking
local RUN_SPEED   = 200    -- px per second while holding "run"
local JUMP_SPEED  = -340   -- px per second (negative = up)
local JUMP_CUT    = 0.5    -- velocity multiplier on early jump release
local PLATFORM_STEP_TOLERANCE = 2 -- tolerate tiny Tiled layer/point height offsets


-- ─── ANIMATION STATES ────────────────────────────────────────────────────────
-- One horizontal-strip PNG per state (see src/animation.lua). These files
-- all share the same 32×32 frame and are stored in assets/sprites/.

local animStates = {
    idle = { path = "assets/sprites/Pink_Monster_Idle_4.png",  frames = 4, duration = 0.15 },
    walk = { path = "assets/sprites/Pink_Monster_Walk_6.png",  frames = 6, duration = 0.10 },
    run  = { path = "assets/sprites/Pink_Monster_Run_6.png",   frames = 6, duration = 0.07 },
    jump = { path = "assets/sprites/Pink_Monster_Jump_8.png",  frames = 8, duration = 0.12 },
    throw = { path = "assets/sprites/Pink_Monster_Throw_4.png", frames = 4, duration = 0.08 },
}


-- ─── PLAYER CLASS ────────────────────────────────────────────────────────────
-- Same metatable pattern as Animation. Player.__index = Player lets every
-- instance call Player:update(...) etc.

local Player = {}
Player.__index = Player

local function platformTop(world, col, x, y, w, h, goalX, goalY, filter)
    local top = col.otherRect.y
    -- At a floor/platform seam bump can classify the exact corner as a side
    -- collision. One-way decks have only a top surface, never a blocking side.
    if y + h <= top + PLATFORM_STEP_TOLERANCE and goalY + h >= top
        and goalX + w > col.otherRect.x and goalX < col.otherRect.x + col.otherRect.w then
        col.normal.x, col.normal.y = 0, -1
        col.touch.y = top - h
        return bump.responses.slide(world, col, x, y, w, h, goalX, goalY, filter)
    end
    col.type = "cross"
    return bump.responses.cross(world, col, x, y, w, h, goalX, goalY, filter)
end


-- ─── PLAYER.NEW ──────────────────────────────────────────────────────────────
-- Create the player. x, y is the top-left corner of the collision box.
-- width/height is the collision box (32x32 = full tile).
-- The player is added to the bump world here.

function Player.new(x, y, world)
    local self = setmetatable({}, Player)

    self.x = x
    self.y = y
    self.vx = 0
    self.vy = 0
    self.width  = 32
    self.height = 32
    self.grounded = true
    self.world = world
    self.isPlayer = true
    self.direction = 1  -- 1 = right, -1 = left
    self:resetPowerups()

    -- Build the animation controller with all the player's states
    self.anim = Animation.new(animStates)
    self.anim:setState("idle")

    -- Register self in bump world (collision box top-left = self.x, self.y)
    world:addResponse("platform_top", platformTop)
    world:add(self, self.x, self.y, self.width, self.height)

    return self
end


-- ─── PLAYER:UPDATE ──────────────────────────────────────────────────────────
-- Runs every frame. Order matters:
--   1. read input      → decide horizontal velocity
--   2. jump input      → set upward velocity (only when grounded)
--   3. apply gravity   → velocity gets pulled down over time
--   4. move via bump   → position changes with collision resolution
--   5. pick animation  → choose the state that matches what happened

function Player:setCompanion(companion)
    local feet=self.y+self.height
    local center=self.x+self.width/2
    self.companion=companion
    self.width,self.height=companion and 40 or 32,companion and 64 or 32
    self.x,self.y=center-self.width/2,feet-self.height
    if self.world then self.world:update(self,self.x,self.y,self.width,self.height) end
end

function Player:update(dt)
    self.rockPowerTime = math.max(0, self.rockPowerTime - dt)
    self.throwCooldown = math.max(0, self.throwCooldown - dt)
    -- 1. Horizontal movement
    local speed = RUN_SPEED
    if not Input.isDown("run") then speed = WALK_SPEED end

    if     Input.isDown("move_right") then self.vx =  speed
    elseif Input.isDown("move_left")  then self.vx = -speed
    else                                   self.vx = 0
    end

    -- 2. Jump — only from the ground. isPressed = the single tap frame.
    if Input.isPressed("jump") and self.grounded then
        self.vy = JUMP_SPEED * (self.companion and self.companion.jumpVelocityScale or 1)
        self.grounded = false
    end

    -- Variable jump height: releasing jump early cuts upward velocity in half,
    -- so tapping jump gives a short hop while holding it gives a full leap.
    if Input.isReleased("jump") and self.vy < 0 then
        self.vy = self.vy * JUMP_CUT
    end

    -- 3. Gravity pulls us down every frame
    self.vy = self.vy + GRAVITY * dt

    -- 4. Move via bump collision resolution.
    --    desired position = current + velocity * dt
    --    bump returns actual position after sliding against obstacles
    local goalX = self.x + self.vx * dt
    local goalY = self.y + self.vy * dt

    local actualX, actualY, cols, len = self.world:move(self, goalX, goalY, self.filter)

    -- Detect ground contact: any collision with normal.y == -1 (hit from above)
    self.grounded = false
    for i = 1, len do
        local col = cols[i]
        if col.type ~= "cross" and col.normal.y == -1 then
            self.grounded = true
            self.vy = 0
            break
        end
    end

    self.x = actualX
    self.y = actualY

    -- Guide direction for the sprite flip
    if self.vx ~= 0 then
        self.direction = self.vx < 0 and -1 or 1
        self.anim:setDirection(self.direction)
    end

    -- Throwing overlays movement/jump animation without stopping physics.
    if Input.isPressed("throw") and self.rockPowerTime > 0 and self.throwCooldown == 0 then
        self.throwElapsed, self.rockReleased, self.throwCooldown = 0, false, 0.35
        self.throwDirection = self.direction
        self.anim:setState("throw")
    end
    local shot
    if self.throwElapsed then
        self.throwElapsed = self.throwElapsed + dt
        if not self.rockReleased and self.throwElapsed >= 0.16 then
            self.rockReleased = true
            if self.rockPowerTime > 0 then
                shot = {x=self.x+(self.throwDirection==1 and 24 or -8),
                    y=self.y+(self.companion and 26 or 10),
                    direction=self.throwDirection}
            end
        end
        if self.throwElapsed >= 0.32 then self.throwElapsed=nil end
    end
    -- 5. Animation state from what actually happened this frame
    if not self.throwElapsed then self.anim:setDirection(self.direction) end
    if self.throwElapsed then
        self.anim:setState("throw")
        self.anim:setDirection(self.throwDirection)
    elseif not self.grounded then
        self.anim:setDirection(self.direction)
        self.anim:setState("jump")
    elseif self.vx ~= 0 then
        self.anim:setState(math.abs(self.vx) == RUN_SPEED and "run" or "walk")
    else
        self.anim:setState("idle")
    end

    if self.companion then
        self.companion:update(dt,self)
        if not self.throwElapsed then self.anim:setState("idle") end
    end
    self.anim:update(dt)
    return shot
end

function Player:resetPowerups(keepInventory)
    if not keepInventory then
        self.inventory = Inventory.new()
    end
    self.rockPowerTime, self.throwCooldown = 0, 0
    self.throwElapsed, self.rockReleased = nil, false
end

function Player:collectCherry()
    if self.rockPowerTime <= 0 then
        self.rockPowerTime = 30
    else self.inventory:add("cherry") end
end

function Player:activateStoredCherry()
    if not self.inventory:take("cherry") then return false end
    self.rockPowerTime = 30
    return true
end


-- ─── FILTER FUNCTION FOR BUMP ────────────────────────────────────────────────
-- Called by bump for every potential collision.
-- Return "slide" to slide along walls (standard platformer behavior).
-- Return "cross" for enemies; Gameplay.outcome checks harmful overlap after movement.

function Player.filter(item, other)
    if other.isEnemy or other.isCrusher then return "cross" end
    if other.isMovingPlatform or other.isCrumblingPlatform then
        -- One-way top: catch falling feet, but allow upward jumps and sides.
        if item.vy >= 0 and item.y + item.height <= other.y + PLATFORM_STEP_TOLERANCE then return "platform_top" end
        return nil
    end
    return "slide"
end


-- ─── PLAYER:DRAW ─────────────────────────────────────────────────────────────
-- Everything the player needs to appear. Animation handles its own scale.
-- Top-left is self.x, self.y; draw at center of collision box.

function Player:draw()
    if self.companion then self.companion:draw(self) end
    self.anim:draw(self.x + self.width / 2, self.y + (self.companion and 16 or self.height / 2))
end


-- ─── PLAYER:GETINFO ──────────────────────────────────────────────────────────
-- Debug helper: a snapshot of the player's state to print in the HUD.
-- Lets us confirm each input → physics → animation link behaves.

function Player:getInfo()
    return {
        x = self.x,
        y = self.y,
        vx = self.vx,
        vy = self.vy,
        grounded = self.grounded,
        anim = self.anim:getState(),
    }
end


return Player
