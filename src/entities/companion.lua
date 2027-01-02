-- The mount shares the rider's terrain body so they cannot separate in midair.
local Animation=require("src/animation")
local Companion={}
Companion.__index=Companion

function Companion.forLevel(level,progress)
    if level~="3.1" or not progress or not progress.unlockedFeatures.castleCompanion then return nil end
    local path="assets/sprites/enemies/Mask Dude/"
    local anim=Animation.new({
        idle={path=path.."Idle (32x32).png",frames=11,duration=0.10},
        run={path=path.."Run (32x32).png",frames=12,duration=0.08},
        jump={path=path.."Jump (32x32).png",frames=1,duration=1},
        fall={path=path.."Fall (32x32).png",frames=1,duration=1},
    })
    anim:setState("idle")
    -- Jump height scales with velocity squared under the existing gravity.
    return setmetatable({anim=anim,jumpVelocityScale=math.sqrt(1.25)},Companion)
end

function Companion:update(dt,rider)
    self.anim:setDirection(rider.direction)
    local state="idle"
    if not rider.grounded then state=rider.vy<0 and "jump" or "fall"
    elseif rider.vx~=0 then state="run" end
    self.anim:setState(state)
    self.anim:update(dt)
end

function Companion:draw(rider)
    self.anim:draw(rider.x+rider.width/2,rider.y+rider.height-20,1.25)
end

return Companion
