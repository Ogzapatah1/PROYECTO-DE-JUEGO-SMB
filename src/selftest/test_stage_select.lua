local Runner = require("src.selftest.runner")

local function gameValue(name)
    for _, callback in ipairs({ love.update, love.keypressed }) do
        for index = 1, 64 do
            local key, value = debug.getupvalue(callback, index)
            if key == name then return value end
            if not key then break end
        end
    end
    error("Missing game state " .. name)
end

local function run(args)
    local c = Runner.checks("stage_select")
    local loaded, StageSelect = pcall(require, "src.stage_select")
    c:truthy("stage selector module loads", loaded, tostring(StageSelect))
    if not loaded then return c:summary() end
    local stages = { { name = "1.1" }, { name = "1.2" } }
    local menu = StageSelect.new(stages)
    c:eq("selection starts at first box", menu.selected, 1)
    menu:keypressed("right")
    c:eq("right selects level 1.2", menu.selected, 2)
    c:eq("Z chooses available level", menu:keypressed("z"), 2)
    menu:keypressed("right")
    c:eq("empty box can be highlighted", menu.selected, 3)
    for _, key in ipairs({"z", "x", "c"}) do
        c:eq("empty box cannot start with " .. key, menu:keypressed(key), nil)
    end
    menu:keypressed("down")
    c:eq("down moves four cards to next row", menu.selected, 7)
    menu:keypressed("down")
    menu:keypressed("down")
    menu:keypressed("right")
    c:eq("navigation stays inside bottom-right", menu.selected, 12)
    menu:keypressed("left")
    menu:keypressed("up")
    c:eq("left and up follow four-column grid", menu.selected, 7)
    menu:keypressed("up")
    menu:keypressed("left")
    menu:keypressed("left")
    menu:keypressed("up")
    c:eq("navigation stays inside top-left", menu.selected, 1)
    for _, key in ipairs({"z", "x", "c"}) do
        c:eq("available level starts with " .. key, menu:keypressed(key), 1)
    end

    love.load({})
    c:eq("ordinary launch opens selector", gameValue("gameState"), "stage_select")
    love.update(1)
    c:eq("menu does not simulate a level", gameValue("gameState"), "stage_select")
    local drawn, err = pcall(love.draw)
    c:truthy("selector renders without a loaded level", drawn, tostring(err))
    local image = require("src.display").getCanvas():newImageData()
    c:truthy("fourth stage is a castle",StageSelect.isCastle({name="1.4"}))
    c:truthy("future fourth stage is a castle",StageSelect.isCastle({name="2.4"}))
    c:falsy("ordinary stage is not a castle",StageSelect.isCastle({name="1.3"}))
    for index = 1, 12 do
        local bx,by = StageSelect.boxPosition(index)
        local white, red, nonblack = 0, 0, 0
        for y = by+9, by+50 do
            for x = bx+9, bx+70 do
                local r,g,b = image:getPixel(x,y)
                if r>0.95 and g>0.95 and b>0.95 then white=white+1 end
                if r>0.9 and g<0.5 and b<0.5 then red=red+1 end
                if r>0.01 or g>0.01 or b>0.01 then nonblack=nonblack+1 end
            end
        end
        if index <= 3 or (index >= 5 and index <= 7) or index==9 then c:truthy("available box " .. index .. " has white label", white > 0)
        elseif index == 4 or index == 8 then
            c:truthy("castle label is red "..index,red>0)
            c:eq("castle label is not white",white,0)
        elseif index==12 then c:truthy("story card is visible",nonblack>0)
        else c:eq("unused box " .. index .. " stays black", nonblack, 0) end
    end
    for _, arg in ipairs(args or {}) do
        if arg == "--preview" then
            local png = image:encode("png")
            local file = assert(io.open(love.filesystem.getSource() .. "/Tests Results/stage_select_preview.png", "wb"))
            file:write(png:getString())
            file:close()
        end
    end
    love.keypressed("right")
    love.keypressed("x")
    c:eq("X starts chosen stage", gameValue("gameState"), "playing")
    c:eq("chosen stage is 1.2", gameValue("currentStage"), 2)
    c:eq("menu start restores three lives", gameValue("lives"), 3)
    love.load({})
    love.keypressed("right")
    love.keypressed("right")
    love.keypressed("x")
    c:eq("third card starts level 1.3", gameValue("currentStage"), 3)
    c:eq("level 1.3 starts from selector", gameValue("gameState"), "playing")
    love.load({})
    for _=1,3 do love.keypressed("right") end
    love.keypressed("x")
    c:eq("fourth card starts castle 1.4",gameValue("currentStage"),4)
    c:eq("castle starts from selector",gameValue("gameState"),"playing")
    love.load({})
    love.keypressed("right")
    love.keypressed("right")
    love.keypressed("down")
    love.keypressed("right")
    love.keypressed("c")
    c:eq("second castle starts from selector",gameValue("currentStage"),8)
    love.load({})
    love.keypressed("down")
    love.keypressed("down")
    love.keypressed("right")
    love.keypressed("c")
    c:eq("main loop rejects empty slot", gameValue("gameState"), "stage_select")
    love.load({})
    love.keypressed("right")
    love.keypressed("c")
    c:eq("C also starts chosen stage", gameValue("currentStage"), 2)

    local originalKeyboard = love.keyboard.isDown
    local ok, startError = pcall(function()
        love.keyboard.isDown = function(key) return key == "x" end
        love.load({})
        love.keypressed("x")
        c:eq("X starts first stage", gameValue("currentStage"), 1)
        love.update(1/60)
        c:truthy("held start X does not trigger jump", gameValue("player").vy >= 0)
    end)
    love.keyboard.isDown = originalKeyboard
    c:truthy("held-key start path succeeds", ok, tostring(startError))
    love.load({ "--level=1.2" })
    c:eq("direct launch still bypasses selector", gameValue("gameState"), "playing")
    c:eq("direct launch still chooses 1.2", gameValue("currentStage"), 2)
    love.load({ "--level=1.1" })
    return c:summary()
end

return { run = run }
