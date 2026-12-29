-- Procedural grey brickwork and lava for maps with the theme="castle" property.
-- Geometry still comes from Tiled; no replacement terrain image is needed.
local Castle = {}
Castle.__index = Castle

function Castle.new(map)
    local self=setmetatable({map=map,tiles={},lava={},time=0},Castle)
    for _,layer in ipairs(map.layers) do
        if layer.type=="tilelayer" and layer.visible~=false and layer.properties.collidable==true then
            for row,data in ipairs(layer.data) do
                for column,tile in pairs(data) do
                    if tile then
                        self.tiles[#self.tiles+1]={x=(column-1)*map.tilewidth+(layer.x or 0),
                            y=(row-1)*map.tileheight+(layer.y or 0)}
                    end
                end
            end
        elseif layer.type=="objectgroup" and layer.visible~=false then
            for _,object in ipairs(layer.objects or {}) do
                if object.name=="lava" and object.shape=="rectangle" and object.visible~=false then
                    assert(object.width>0 and object.height>0,"Castle lava rectangles need positive width and height")
                    self.lava[#self.lava+1]={x=object.x+(layer.x or 0),y=object.y+(layer.y or 0),
                        width=object.width,height=object.height,kind="lava"}
                end
            end
        end
    end
    return self
end

function Castle:update(dt) self.time=(self.time+dt)%1000 end
function Castle:reset() self.time=0 end

function Castle:drawBackground()
    love.graphics.setColor(0.035,0.025,0.045)
    love.graphics.rectangle("fill",0,0,self.map.width*32,self.map.height*32)
end

function Castle:drawGround()
    local g=love.graphics
    g.push("all")
    for _,tile in ipairs(self.tiles) do
        local x,y=tile.x,tile.y
        g.setColor(0.12,0.12,0.16);g.rectangle("fill",x,y,32,32)
        for row=0,3 do
            local offset=row%2*8
            for column=-1,1 do
                local left=math.max(0,column*16+offset)
                local right=math.min(32,column*16+offset+15)
                if right>left then
                    local shade=(row+math.floor(x/32))%3*0.025
                    g.setColor(0.48+shade,0.47+shade,0.53+shade)
                    g.rectangle("fill",x+left,y+row*8,right-left,7)
                    g.setColor(0.71,0.69,0.74)
                    g.rectangle("fill",x+left,y+row*8,right-left,1)
                    g.setColor(0.29,0.28,0.35)
                    g.rectangle("fill",x+left,y+row*8+6,right-left,1)
                end
            end
        end
    end
    g.pop()
end

function Castle:drawLava()
    local g=love.graphics
    g.push("all")
    for _,pool in ipairs(self.lava) do
        g.setColor(0.74,0.07,0.02);g.rectangle("fill",pool.x,pool.y,pool.width,pool.height)
        g.setColor(1,0.29,0.015);g.rectangle("fill",pool.x,pool.y,pool.width,math.min(9,pool.height))
        for offset=0,pool.width-1,8 do
            local phase=(math.floor(self.time*6)+math.floor(offset/8))%3
            g.setColor(1,0.80,0.18)
            g.rectangle("fill",pool.x+offset,pool.y+phase,math.min(5,pool.width-offset),2)
        end
    end
    g.pop()
end

return Castle
