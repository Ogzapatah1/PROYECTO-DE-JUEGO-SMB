-- Procedural purple/silver stage-select screen in the logical 512x288 view.
local StageSelect = {}
StageSelect.__index = StageSelect
StageSelect.COLUMNS = 4
StageSelect.ROWS = 3
StageSelect.STORY_SLOT = 12

function StageSelect.boxPosition(index)
    return 36+((index-1)%StageSelect.COLUMNS)*120,
        42+math.floor((index-1)/StageSelect.COLUMNS)*74
end

function StageSelect.isCastle(stage)
    return stage and (stage.isCastle == true or stage.name:match("%.4$") ~= nil)
end

-- Small bitmap lettering keeps title, labels and controls pixel-aligned.
local FONT = {
    Y={17,17,10,4,4,4,4},
    A={14,17,17,31,17,17,17}, C={14,17,16,16,16,17,14},
    E={31,16,16,30,16,16,31}, G={14,17,16,23,17,17,14},
    L={16,16,16,16,16,16,31}, M={17,27,21,21,17,17,17},
    O={14,17,17,17,17,17,14}, R={30,17,17,30,20,18,17},
    S={15,16,16,14,1,1,30}, T={31,4,4,4,4,4,4},
    V={17,17,17,17,17,10,4}, W={17,17,17,21,21,27,17},
    X={17,17,10,4,10,17,17}, Z={31,1,2,4,8,16,31},
    ["0"]={14,17,19,21,25,17,14}, ["1"]={4,12,4,4,4,4,14},
    ["2"]={14,17,1,2,4,8,31}, ["3"]={30,1,1,14,1,1,30},
    ["4"]={2,6,10,18,31,2,2}, ["5"]={31,16,16,30,1,1,30},
    ["6"]={14,16,16,30,17,17,14}, ["7"]={31,1,2,4,8,8,8},
    ["8"]={14,17,17,14,17,17,14}, ["9"]={14,17,17,15,1,1,14},
    ["."]={0,0,0,0,0,4,4}, ["/"]={1,1,2,4,8,16,16},
}

local function text(value, x, y, scale)
    local g = love.graphics
    x, y = math.floor(x), math.floor(y)
    for index = 1, #value do
        local glyph = FONT[value:sub(index,index)]
        if glyph then
            for row = 1, 7 do
                for col = 0, 4 do
                    if math.floor(glyph[row] / 2^(4-col)) % 2 == 1 then
                        g.rectangle("fill", x+(index-1)*6*scale+col*scale,
                            y+(row-1)*scale, scale, scale)
                    end
                end
            end
        end
    end
end

local function centered(value, y, scale)
    text(value, (512-(#value*6-1)*scale)/2, y, scale)
end

function StageSelect.new(stages)
    return setmetatable({ stages = stages, selected = 1 }, StageSelect)
end

function StageSelect:keypressed(key)
    if self.selected==StageSelect.STORY_SLOT and not self.stages[self.selected]
        and (key=="z" or key=="x" or key=="c") then return "story" end
    local col, row = (self.selected-1)%StageSelect.COLUMNS, math.floor((self.selected-1)/StageSelect.COLUMNS)
    if key == "left" then col = math.max(0, col-1)
    elseif key == "right" then col = math.min(StageSelect.COLUMNS-1, col+1)
    elseif key == "up" then row = math.max(0, row-1)
    elseif key == "down" then row = math.min(StageSelect.ROWS-1, row+1)
    elseif (key == "z" or key == "x" or key == "c") and self.stages[self.selected] then
        return self.selected
    end
    self.selected = row*StageSelect.COLUMNS+col+1
end

function StageSelect:draw()
    local g = love.graphics
    g.push("all")
    g.setColor(0.39,0.26,0.97)
    g.rectangle("fill",0,0,512,288)
    -- Layered horizontal trim echoes the reference without requiring an image.
    for _, y in ipairs({0,282}) do
        g.setColor(0.73,0.69,1)
        g.rectangle("fill",0,y,512,2)
        g.setColor(0.96,0.96,1)
        g.rectangle("fill",0,y+2,512,1)
        g.setColor(0.14,0.07,0.25)
        g.rectangle("fill",0,y+3,512,2)
    end
    for row = 0, 2 do
        local y = 42+row*74
        g.setColor(0.72,0.68,1)
        g.rectangle("fill",0,y+20,512,3)
        g.rectangle("fill",0,y+38,512,3)
        g.setColor(0.13,0.06,0.24)
        g.rectangle("fill",0,y+24,512,12)
        for _, x in ipairs({120,136,240,256,360,376}) do
            g.setColor(0.13,0.06,0.24)
            g.rectangle("fill",x,y+14,6,33)
            g.setColor(0.77,0.73,1)
            g.rectangle("fill",x+1,y+15,4,31)
            g.setColor(1,1,1)
            g.rectangle("fill",x+1,y+16,1,29)
        end
    end

    g.setColor(0,0,0)
    g.rectangle("fill",132,5,248,30)
    g.setColor(0.83,0.80,1)
    g.rectangle("fill",128,7,4,24)
    g.rectangle("fill",380,7,4,24)
    g.setColor(1,1,1)
    centered("STAGE SELECT",10,3)

    for index = 1, StageSelect.COLUMNS*StageSelect.ROWS do
        local x, y = StageSelect.boxPosition(index)
        g.setColor(0.11,0.05,0.20)
        g.rectangle("fill",x,y,80,60)
        g.setColor(0.72,0.68,1)
        g.rectangle("fill",x+2,y+2,76,56)
        g.setColor(1,1,1)
        g.rectangle("fill",x+4,y+4,72,2)
        g.rectangle("fill",x+4,y+6,2,48)
        g.setColor(0.45,0.34,0.84)
        g.rectangle("fill",x+6,y+54,68,2)
        g.rectangle("fill",x+74,y+6,2,48)
        g.setColor(0,0,0)
        g.rectangle("fill",x+8,y+8,64,44)
        -- Small metal cutouts and horizontal side bands stay outside the face.
        g.rectangle("fill",x+16,y+2,14,2)
        g.rectangle("fill",x+50,y+56,14,2)
        for _, band in ipairs({18,22,38,42}) do
            g.rectangle("fill",x+2,y+band,6,2)
            g.rectangle("fill",x+72,y+band,6,2)
        end
        if self.stages[index] then
            local label = self.stages[index].name
            if StageSelect.isCastle(self.stages[index]) then g.setColor(1,0.25,0.20)
            else g.setColor(1,1,1) end
            text(label,x+(80-(#label*6-1)*3)/2,y+19,3)
        end
        if index==StageSelect.STORY_SLOT and not self.stages[index] then
            g.setColor(1,0.82,0.43)
            text("STORY",x+11,y+23,2)
        end
        if index == self.selected then
            g.setColor(1,0.88,0.30)
            for _, corner in ipairs({{x-4,y-4,1,1},{x+82,y-4,-1,1},
                {x-4,y+62,1,-1},{x+82,y+62,-1,-1}}) do
                local cx,cy,sx,sy = unpack(corner)
                g.rectangle("fill",sx>0 and cx or cx-8,cy,10,2)
                g.rectangle("fill",cx,sy>0 and cy or cy-8,2,10)
            end
        end
    end
    g.setColor(1,1,1)
    centered("ARROWS MOVE    Z / X / C START",268,1)
    g.pop()
end

return StageSelect
