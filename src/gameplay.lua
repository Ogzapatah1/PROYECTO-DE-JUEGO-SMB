-- Gameplay rules that can be checked independently of rendering.

local Gameplay = {}

local function boxesOverlap(a, b)
    return a.x < b.x + b.width and a.x + a.width > b.x
       and a.y < b.y + b.height and a.y + a.height > b.y
end

function Gameplay.outcome(player, enemies, mapW, pitY, hazards)
    if player.x >= mapW - 64 then return "finish" end
    if player.y >= pitY then return "death" end

    for _, enemy in ipairs(enemies) do
        local contactBox = enemy.getContactBox and enemy:getContactBox() or enemy
        if not enemy.dead and boxesOverlap(player, contactBox) then return "death" end
    end

    for _, hazard in ipairs(hazards or {}) do
        if hazard.touches then
            if hazard:touches(player) then return "death" end
        elseif boxesOverlap(player, hazard) then
            return "death"
        end
    end

    return nil
end

function Gameplay.loseLife(state, lives, timer, deathDelay, gameoverDelay, retriesRemaining)
    if state ~= "playing" then return state, lives, timer end

    lives = math.max(0,lives - 1)
    if lives > 0 then return "died", lives, deathDelay end
    if (retriesRemaining or 0)>0 then return "retry_wait", lives, 0 end
    return "game_over", lives, gameoverDelay
end

function Gameplay.advanceDeath(state, lives, timer, dt)
    if state ~= "died" and state ~= "game_over" then
        return state, lives, timer, false
    end

    timer = math.max(0,timer - dt)
    if timer > 0 then return state, lives, timer, false end

    if state == "game_over" then return "stage_select", lives, 0, false end
    return "playing", lives, 0, true
end

return Gameplay
