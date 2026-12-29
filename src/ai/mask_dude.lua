-- Conservative hops on permanent, continuous ground. Never plan a gap jump.
local Dude = require("src.ai.dude_monster")
local Mask = {MAX_SPEED=Dude.MAX_SPEED, jumpInterval=2, jumpSpeed=230}
Mask.decide = Dude.decide

local function permanent(item)
    return not (item.isPlayer or item.isEnemy or item.isCrusher
        or item.isMovingPlatform or item.isCrumblingPlatform)
end

function Mask.supported(enemy, x, floorY)
    if not enemy.world then return false end
    for _,offset in ipairs({2,16,30}) do
        local _,count=enemy.world:queryRect(x+offset,floorY,1,2,permanent)
        if count==0 then return false end
    end
    return true
end

function Mask.canJump(enemy, direction)
    if not enemy.grounded or not enemy.world then return false end
    local floorY=enemy.y+enemy.height
    local flight=2*Mask.jumpSpeed/700
    local lastX,lastY=enemy.x,enemy.y
    for sample=0,24 do
        local time=flight*sample/24
        local x=enemy.x+direction*Mask.MAX_SPEED*time
        local y=enemy.y-Mask.jumpSpeed*time+350*time*time
        if not Mask.supported(enemy,x,floorY) then return false end
        if sample>0 then
            -- Shrink very slightly to exclude the floor touching the feet.
            local _,count=enemy.world:project(enemy,lastX,lastY,32,31.9,x,y,function(_,other)
                return permanent(other) and "touch" or nil
            end)
            if count>0 then return false end
        end
        lastX,lastY=x,y
    end
    return true
end

return Mask
