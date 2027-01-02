local Runner=require("src.selftest.runner")
local Display=require("src.display")
local function state(name)
    for _,callback in ipairs({love.update,love.keypressed}) do
        for i=1,80 do
            local key,value=debug.getupvalue(callback,i)
            if not key then break end
            if key==name then return value end
        end
    end
    error("Missing state "..name)
end

local function run(args)
    local c=Runner.checks("narrative_mode")
    local function press(k)
        local reader=state("storyMode")
        if reader then reader:update(10) end
        love.keypressed(k,k,false)
    end
    local function snapshot(name)
        love.draw()
        for _,a in ipairs(args or {}) do
            if a=="--preview" then
                local png=Display.getCanvas():newImageData():encode("png")
                local f=assert(io.open(love.filesystem.getSource().."/Tests Results/vn_"..name..".png","wb"))
                f:write(png:getString())
                f:close()
            end
        end
    end
    love.load({})
    press("down");press("down")
    for _=1,3 do press("right") end
    snapshot("selector")
    press("x")
    c:eq("bottom right opens story",state("gameState"),"narrative")
    if state("gameState")~="narrative" then return c:summary() end
    local mode=state("storyMode")
    local s=mode.session
    c:eq("starts with hidden text",mode.visibleCharacters,0)
    mode:update(0.1)
    c:eq("reveals letters over time",mode.visibleCharacters,3)
    for _,key in ipairs({"space","tab","z","x","c","right","return"}) do
        mode:resetTyping()
        local index=s.lineIndex
        love.keypressed(key,key,false)
        c:eq(key.." reveals full line",mode.visibleCharacters,require("utf8").len(mode:dialogueText()))
        c:eq(key.." reveal stays on line",s.lineIndex,index)
        love.keypressed(key,key,true)
        c:eq(key.." held activation stays on line",s.lineIndex,index)
        love.keypressed(key,key,false)
        c:eq(key.." advances after reveal",s.lineIndex,index+1)
        s.lineIndex=index
        mode:resetTyping()
    end
    c:eq("guide uses question mark",s.story.portraits.Guide,"question")
    mode:update(10)
    snapshot("passage")
    local view=require("src.narrative.mode")
    local line=s:scene().lines[1]
    local short=line.text
    line.text=string.rep("This paragraph needs editing. ",22)
    c:falsy("reject overflow before drawing",pcall(view.new,s,"playing"))
    line.text=short
    local img=s:scene().image
    s:scene().image="missing"
    c:falsy("missing backdrop rejected",pcall(view.new,s,"playing"))
    s:scene().image=img
    local Panel=require("src.narrative.panel")
    local animated={"assets/story/castle/thorn_relief.png",0,0,768,511,
        frames=2,columns=2,fps=2}
    local panel=Panel.load(animated,{})
    c:eq("animation starts at first frame",Panel.frame(panel,0),1)
    c:eq("animation advances by time",Panel.frame(panel,0.5),2)
    c:eq("animation holds final frame",Panel.frame(panel,10),2)
    local invalid={"assets/story/castle/thorn_relief.png",0,0,768,511,frames=20}
    c:falsy("reject animation outside image",pcall(Panel.load,invalid,{}))
    s.story.art.testAnimation=animated
    s:scene().lines[1].image="testAnimation"
    local reader=view.new(s,"playing")
    c:eq("line can override scene art",reader.activeImage,"testAnimation")
    reader:update(0.5)
    c:eq("animation clock advances",reader.artElapsed,0.5)
    reader:resetTyping()
    reader:keypressed("space",false)
    c:eq("revealing text keeps animation clock",reader.artElapsed,0.5)
    reader:keypressed("space",false)
    c:eq("next line restores scene art",reader.activeImage,img)
    c:eq("new artwork resets clock",reader.artElapsed,0)
    s.lineIndex=1
    s:scene().lines[1].image=nil
    s.story.art.testAnimation=nil
    local Session=require("src.narrative.session")
    local Progress=require("src.narrative.progress")
    local clipSession=Session.new(s.story,Progress.new("2.4"),s.context)
    clipSession.sceneId="contact"
    local clip=view.new(clipSession,"playing")
    c:eq("countdown keeps original wound image",clip.activeImage,"wound")
    clip:update(10)
    clip:keypressed("space",false)
    c:eq("thorn comes free starts approved clip",clip.activeImage,"removal")
    c:eq("removal begins at zero",clip.artElapsed,0)
    local removal=clip.art.removal
    c:eq("approved clip contains eight frames",#removal.quads,8)
    clip:update(2.5)
    c:eq("blood sequence starts at frame six",Panel.frame(removal,clip.artElapsed),6)
    clip:draw()
    clip:update(1.5)
    c:eq("removal holds eighth frame",Panel.frame(removal,clip.artElapsed),8)
    clip:keypressed("space",false)
    c:eq("next line returns to relief image",clip.activeImage,"relief")
    local g=love.graphics
    g.push("all")
    g.setColor(0.23,0.43,0.52,1)
    local font=g.getFont()
    local canvas=g.getCanvas()
    love.draw()
    c:eq("font restored",g.getFont(),font)
    c:eq("target restored",g.getCanvas(),canvas)
    c:close("color restored",g.getColor(),0.23,0.01)
    g.pop()
    love.keypressed("x","x",true)
    c:eq("held start cannot advance",s.lineIndex,1)
    for _,key in ipairs({"a","left"}) do press(key) end
    c:eq("game keys cannot skip",s.lineIndex,1)
    local function advance()
        for _=1,18 do
            if s.phase~="line" then break end
            press("x")
        end
    end
    advance()
    c:eq("first choice waits for input",s.phase,"choice")
    snapshot("listen")
    love.keypressed("x","x",true)
    c:falsy("held confirm does not choose",s.progress.decisions.listenedToCreature)
    press("return")
    advance()
    c:eq("second choice opens",s.phase,"choice")
    snapshot("help")
    local loadFile=love.filesystem.load
    local path="src/narrative/stories/castle_encounter.lua"
    local ok,err=pcall(function()
        love.filesystem.load=function(file)
            if file==path then return nil,"castle_encounter.lua:25: missing quote" end
            return loadFile(file)
        end
        press("r")
        c:truthy("typo reported",mode.reloadError and mode.reloadError:find("missing quote"))
        c:eq("failed reload preserves choices",mode.session,s)
        love.draw()
        love.filesystem.load=function(file)
            if file~=path then return loadFile(file) end
            return function()
                local draft=assert(loadFile(file))()
                draft.scenes[draft.start].lines[1].text="A new opening."
                return draft
            end
        end
        love.keypressed("r","r",true)
        c:eq("holding R does not restart",mode.session,s)
        press("r")
        mode=state("storyMode")
        s=mode.session
        c:eq("R uses edited opening",s:scene().lines[1].text,"A new opening.")
        c:falsy("reload clears listening",s.progress.decisions.listenedToCreature)
        c:falsy("reload clears error",mode.reloadError)
    end)
    love.filesystem.load=loadFile
    c:truthy("reload handles saved text",ok,tostring(err))
    press("r")
    s=state("storyMode").session
    c:eq("disk story restored",s:scene().lines[1].text,short)
    advance();press("return");advance()
    press("space")
    advance()
    c:eq("rescue reaches end",s.phase,"finished")
    snapshot("outcome")
    press("r")
    s=state("storyMode").session
    c:eq("restart from ending clears result",s.result,nil)
    advance();press("x");advance();press("x");advance()
    press("x");love.update(0)
    c:truthy("host receives rescue result",state("previewResult").rescued)
    c:eq("returns to selector",state("gameState"),"stage_select")
    c:eq("replay highlights story",state("stageSelector").selected,12)
    press("c")
    c:eq("new preview clears last result",state("previewResult"),nil)
    c:falsy("replay begins fresh",state("storyMode").session.progress.unlockedFeatures.castleCompanion)
    press("escape")
    c:eq("escape closes preview",state("gameState"),"stage_select")
    c:eq("cancel does not resolve",state("previewResult"),nil)
    press("z")
    s=state("storyMode").session
    advance();press("x");advance();press("down");press("x");advance()
    c:eq("listening and declining finishes",s.phase,"finished")
    snapshot("decline")
    press("x")
    c:truthy("host remembers listening",state("previewResult").listened)
    c:falsy("decline keeps solo route",state("previewResult").rescued)
    press("left");press("up");press("x")
    c:eq("platforming starts after preview",state("currentStage"),7)
    local hero=state("player")
    c:eq("starting a stage clears preview decisions",state("previewResult"),nil)
    hero:collectCherry()
    local power,x,y=hero.rockPowerTime,hero.x,hero.y
    local narrator=state("narrator")
    local time=narrator.elapsed
    press("v")
    c:eq("in-level preview",state("gameState"),"narrative")
    press("x");press("r")
    c:eq("R inside level story restarts conversation",state("storyMode").session.lineIndex,1)
    c:eq("R inside story preserves player",state("player"),hero)
    love.update(2)
    c:eq("timer frozen",hero.rockPowerTime,power)
    c:eq("narration frozen",narrator.elapsed,time)
    c:eq("position frozen",hero.y,y)
    s=state("storyMode").session
    advance();press("down");press("x");advance()
    c:eq("solo outcome",s.result.rescued,false)
    snapshot("departure")
    press("x")
    c:eq("resumes gameplay",state("gameState"),"playing")
    c:eq("received destination for later integration",state("previewResult").nextLevelId,"3.1")
    c:eq("same player",state("player"),hero)
    c:eq("same x",hero.x,x)
    local keyboard=love.keyboard.isDown
    love.keyboard.isDown=function(k) return k=="x" or k=="c" end
    press("v");press("escape");love.update(1/60)
    love.keyboard.isDown=keyboard
    c:truthy("held key cannot jump on return",hero.vy>=0)
    c:eq("held key cannot throw on return",hero.throwCooldown,0)
    c:truthy("timer resumes",hero.rockPowerTime<power)
    press("tab");press("v")
    c:eq("paused game ignores preview",state("gameState"),"playing")
    press("tab")
    love.load({"--level=1.1"})
    return c:summary()
end
return {run=run}
