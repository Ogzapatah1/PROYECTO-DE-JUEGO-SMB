-- Timed charge cycle. State belongs to each enemy, never to this module.
local Behavior = {MAX_SPEED=160, avoidsCliffs=true}
local WALK, RUN, CHARGE = 30, 80, 160
local ENGAGE, DISENGAGE, CHARGE_RANGE = 200, 170, 75
local WARNING_RANGE = 128
local CHARGE_TIME, RECOVERY_TIME = 0.45, 3
local warningFlash

function Behavior.canTakeHit(enemy)
    return enemy.behaviorState=="patrol" or enemy.behaviorState=="recovery"
end

function Behavior.spriteShader(enemy)
    if enemy.dead or not enemy.warningActive then return nil end
    -- Keep a vivid danger color throughout the warning; pale feathers made
    -- white flashes difficult to read. Pulses use the paused game timer.
    local elapsed=enemy.warningElapsed or 0
    if not warningFlash then
        warningFlash=love.graphics.newShader([[
            extern vec3 warningColor;
            vec4 effect(vec4 color, Image image, vec2 uv, vec2 screen) {
                vec4 pixel = Texel(image, uv);
                return vec4(warningColor, pixel.a * color.a);
            }
        ]])
    end
    local color=math.floor(elapsed*6)%2==0 and {1,0.18,0.02} or {1,0.65,0.05}
    warningFlash:send("warningColor",color)
    return warningFlash
end

local function enter(enemy, state, duration)
    enemy.behaviorState,enemy.behaviorTime=state,duration
end

function Behavior.update(enemy, dt, dx, leftSafe, rightSafe)
    local state=enemy.behaviorState
    if state=="charge" or state=="recovery" then
        enemy.behaviorTime=math.max(0,(enemy.behaviorTime or 0)-dt)
        if enemy.behaviorTime<=0.000001 then
            if state=="charge" then enter(enemy,"recovery",RECOVERY_TIME)
            else enter(enemy,"patrol",nil) end
        end
    else
        local distance=dx and math.abs(dx) or math.huge
        if state=="attack" and distance>DISENGAGE then state="patrol"
        elseif distance<=ENGAGE then state="attack" end
        if state=="attack" then
            if dx and dx~=0 then enemy.direction=dx>0 and 1 or -1 end
            if distance<=CHARGE_RANGE then
                enemy.chargeDirection=enemy.direction
                enter(enemy,"charge",CHARGE_TIME)
            else enemy.behaviorState=state end
        else
            local safe=enemy.direction<0 and leftSafe or enemy.direction>0 and rightSafe
            if not safe then enemy.direction=-enemy.direction end
            enemy.behaviorState="patrol"
        end
    end
    state=enemy.behaviorState
    local direction=state=="charge" and enemy.chargeDirection or enemy.direction
    local safe=direction<0 and leftSafe or direction>0 and rightSafe
    if state=="charge" and not safe then
        enter(enemy,"recovery",RECOVERY_TIME)
        state="recovery"
    end
    -- Warning is a visual cue during pursuit, never a separate stopped state.
    enemy.warningActive=state=="attack" and dx~=nil and math.abs(dx)<=WARNING_RANGE
    enemy.warningElapsed=enemy.warningActive and ((enemy.warningElapsed or 0)+dt) or 0
    local speed=state=="charge" and CHARGE or state=="attack" and RUN or state=="patrol" and WALK or 0
    return enemy.behaviorState,direction,safe and speed or 0
end

function Behavior.onWall(enemy)
    if enemy.behaviorState=="charge" then enter(enemy,"recovery",RECOVERY_TIME) end
end

function Behavior.animation(enemy)
    if enemy.behaviorState=="recovery" then return "idle",1 end
    if enemy.behaviorState=="charge" then return "charge",enemy.direction end
    if enemy.vx~=0 then return enemy.behaviorState=="attack" and "run" or "walk",enemy.direction end
    return "idle",1
end

function Behavior.draw(enemy)
    if enemy.dead then return end
    if enemy.warningActive then
        local g=love.graphics
        local x,y=math.floor(enemy.x+enemy.width/2),math.floor(enemy.y)-25
        g.setColor(0.15,0.03,0.02,1)
        g.rectangle("fill",x-2,y-1,5,9);g.rectangle("fill",x-2,y+9,5,4)
        g.setColor(1,0.3,0.02,1)
        g.rectangle("fill",x-1,y,3,7);g.rectangle("fill",x-1,y+10,3,2)
    elseif enemy.behaviorState=="recovery" then
        require("src.effects.recovery_stars").draw(enemy)
    end
end

return Behavior
