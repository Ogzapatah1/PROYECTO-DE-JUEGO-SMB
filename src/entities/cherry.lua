local Animation = require("src.animation")
local Cherry = {}
Cherry.__index = Cherry
local icon, iconQuad
function Cherry.drawIcon(x,y)
    if not icon then
        icon=love.graphics.newImage("assets/sprites/PowerUps/Cherries.png")
        iconQuad=love.graphics.newQuad(0,0,32,32,icon:getDimensions())
    end
    love.graphics.draw(icon,iconQuad,x,y)
end
function Cherry.new(x, y)
    return setmetatable({x=x,y=y,width=32,height=32,collected=false,
        anim=Animation.new({idle={path="assets/sprites/PowerUps/Cherries.png",frames=17,duration=0.07},
            collected={path="assets/sprites/PowerUps/Collected.png",frames=6,duration=0.05}})}, Cherry)
end
function Cherry:update(dt, player)
    if self.collected then
        self.remaining = self.remaining - dt
        self.finished = self.remaining <= 0
    elseif player and player.x < self.x+26 and player.x+player.width > self.x+6
        and player.y < self.y+26 and player.y+player.height > self.y+6 then
        self.collected, self.remaining = true, 0.3
        player:collectCherry()
    end
    self.anim:setState(self.collected and "collected" or "idle")
    self.anim:update(dt)
end
function Cherry:draw()
    if not self.finished then self.anim:draw(self.x+16,self.y+16) end
end
return Cherry
