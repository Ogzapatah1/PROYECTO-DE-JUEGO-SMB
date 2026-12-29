-- Tiny pixel stars orbit above the owl; no extra sprite animation is needed.
local Stars={}
function Stars.draw(enemy)
    local g=love.graphics
    local age=3-(enemy.behaviorTime or 3)
    for i=1,3 do
        local angle=age*4+(i-1)*math.pi*2/3
        local x=math.floor(enemy.x+enemy.width/2+math.cos(angle)*19)
        local y=math.floor(enemy.y-18+math.sin(angle)*4)
        g.setColor(0.25,0.12,0.04,1)
        g.rectangle("fill",x-3,y-1,7,3);g.rectangle("fill",x-1,y-3,3,7)
        g.setColor(1,0.9,0.25,1)
        g.rectangle("fill",x-2,y,5,1);g.rectangle("fill",x,y-2,1,5)
        g.setColor(1,1,0.8,1);g.rectangle("fill",x,y,1,1)
    end
end
return Stars
