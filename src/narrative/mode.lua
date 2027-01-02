-- A modal reader on the existing 512x288 logical canvas.
local Session=require("src.narrative.session")
local Progress=require("src.narrative.progress")
local Panel=require("src.narrative.panel")
local Mode={}
Mode.__index=Mode
local g=love.graphics
local utf8=require("utf8")
local commands={up="up",down="down",x="confirm",["return"]="confirm",space="confirm",
    tab="confirm",z="confirm",c="confirm",right="confirm"}

-- A short, quiet tap for dialogue. One source keeps fast reveals from stacking sound.
local tap
local function typingTap()
    if not tap then
        local sampleRate=22050
        local data=love.sound.newSoundData(330,sampleRate,16,1)
        for i=0,329 do
            local t=i/sampleRate
            data:setSample(i,math.sin(2*math.pi*520*t)*math.exp(-t*320)*0.12)
        end
        tap=love.audio.newSource(data,"static")
    end
    tap:stop()
    tap:play()
end

function Mode:resetTyping()
    self.visibleCharacters=0
    self.typingElapsed=0
end

function Mode:dialogueText()
    local s=self.session
    if s.phase=="finished" and s.story.ending then
        return s.progress.unlockedFeatures.castleCompanion and s.story.ending.rescue or s.story.ending.solo
    end
    return s:scene().lines[s.lineIndex].text
end

function Mode:update(dt)
    self.artElapsed=self.artElapsed+dt
    if self.session.phase=="choice" then return end
    local text=self:dialogueText()
    local previous=self.visibleCharacters
    self.typingElapsed=self.typingElapsed+dt*35
    self.visibleCharacters=math.min(utf8.len(text),math.floor(self.typingElapsed))
    if self.visibleCharacters>previous then
        local start=utf8.offset(text,previous+1)
        local ending=utf8.offset(text,self.visibleCharacters+1) or #text+1
        if text:sub(start,ending-1):find("%S") then typingTap() end
    end
end

function Mode:syncArtwork()
    local scene=self.session:scene()
    local id=scene.lines[self.session.lineIndex].image or scene.image
    if self.activeImage~=id then
        self.activeImage=id
        self.artElapsed=0
    end
end

function Mode.new(session,returnState)
    local self=setmetatable({session=session,returnState=returnState,art={},portraits={},
        body=g.newFont(14),label=g.newFont(13),hint=g.newFont(11)},Mode)
    local cache={}
    for _,text in pairs(session.story.ending or {}) do
        local _,wrapped=self.body:getWrap(text,366)
        assert(#wrapped<=3,"Ending text too long")
    end
    for id,spec in pairs(session.story.art or {}) do self.art[id]=Panel.load(spec,cache) end
    for id,spec in pairs(session.story.portraits or {}) do
        if spec~="question" then self.portraits[id]=Panel.load(spec,cache) end
    end
    self.mystery=g.newFont(54)
    self:resetTyping()
    for id,scene in pairs(session.story.scenes) do
        assert(scene.image==false or self.art[scene.image],"Missing panel in "..id)
        for _,line in ipairs(scene.lines) do
            assert(not line.image or self.art[line.image],"Missing line panel in "..id)
            local _,wrapped=self.body:getWrap(line.text,366)
            assert(#wrapped<=3 and self.label:getWidth(line.speaker)<=205
                and not line.speaker:find("[\r\n]"),"Dialogue too long in "..id)
        end
        for _,choice in ipairs(scene.choices or {}) do
            assert(self.label:getWidth(choice.text)<=344 and not choice.text:find("[\r\n]"),
                "Choice too long in "..id)
        end
    end
    self:syncArtwork()
    return self
end

function Mode.open(context,returnState)
    -- Read the saved Lua file on entry and R, keeping the caller's encounter facts.
    local chunk=assert(love.filesystem.load("src/narrative/stories/castle_encounter.lua"))
    local story=chunk()
    local session=Session.new(story,Progress.new(context.sourceLevelId),context)
    return Mode.new(session,returnState)
end

function Mode.preview(returnState)
    local context={storyId="castle_encounter",encounterId="castle_2_4",
        sourceLevelId="2.4",bossKind="mask_dude",successfulHits=2,bossEscaped=true}
    local mode=Mode.open(context,returnState)
    mode.isPreview=true
    return mode
end

function Mode:keypressed(key,repeated)
    if repeated then return false end
    if key=="escape" then return true end
    if key=="r" then
        -- Build and validate a fresh preview before replacing the live one.
        local ok,replacement=pcall(function()
            if self.isPreview then return Mode.preview(self.returnState) end
            return Mode.open(self.session.context,self.returnState)
        end)
        if ok then return false,replacement end
        self.reloadError=tostring(replacement)
        print("[STORY] Reload failed: "..self.reloadError)
        return false
    end
    local action=commands[key]
    if action=="confirm" and self.session.phase~="choice"
        and self.visibleCharacters<utf8.len(self:dialogueText()) then
        self.visibleCharacters=utf8.len(self:dialogueText())
        self.typingElapsed=self.visibleCharacters
        return false
    end
    if action=="confirm" and self.session.phase=="finished" then return true end
    if action then
        self.session:command(action)
        self:syncArtwork()
        if action=="confirm" then self:resetTyping() end
    end
    return false
end

function Mode:takeResult()
    return self.session:takeResult()
end

-- Fit panoramic panels and square portraits without stretching them.
local function frame(x,y,w,h,color)
    g.setColor(0.08,0.045,0.1)
    g.rectangle("fill",x,y,w,h)
    g.setColor(0.74,0.50,0.28)
    g.rectangle("fill",x+2,y+2,w-4,h-4)
    g.setColor(color)
    g.rectangle("fill",x+3,y+3,w-6,h-6)
end

local ink={0.17,0.09,0.14}
local parchment={1,0.90,0.73}
local plum={0.15,0.08,0.16}
function Mode:draw()
    local s=self.session
    local scene=s:scene()
    local line=scene.lines[s.lineIndex]
    local choice=s.phase=="choice"
    local done=s.phase=="finished"
    g.push("all")
    g.setColor(0.055,0.03,0.08)
    g.rectangle("fill",0,0,512,288)
    Panel.draw(self.art[self.activeImage],0,0,512,184,self.artElapsed)
    frame(7,179,498,103,parchment)
    frame(15,170,92,94,plum)
    Panel.draw(self.portraits[line.speaker],19,174,84,86)
    if s.story.portraits[line.speaker]=="question" then
        g.setColor(1,0.85,0.53)
        g.setFont(self.mystery)
        g.printf("?",19,182,84,"center")
    end
    local speaker=choice and "Your choice" or done and
        (self.isPreview and "End of preview" or "End of encounter") or line.speaker
    local labelWidth=math.max(100,self.label:getWidth(speaker)+28)
    frame(115,168,labelWidth,25,plum)
    g.setColor(1,0.85,0.53)
    g.setFont(self.label)
    g.printf(speaker,115,172,labelWidth,"center")
    if choice then
        for i,option in ipairs(scene.choices) do
            local y=197+(i-1)*28
            local selected=i==s.selected
            g.setColor(selected and plum or {0.92,0.79,0.63})
            g.rectangle("fill",118,y,371,25,3,3)
            g.setColor(selected and parchment or ink)
            g.print((selected and ">  " or "   ")..option.text,126,y+4)
        end
    else
        g.setColor(ink)
        g.setFont(self.body)
        local text=self:dialogueText()
        -- Wrap the full line first so words keep their final positions as they appear.
        local _,rows=self.body:getWrap(text,366)
        local remaining=self.visibleCharacters
        local visible={}
        for _,row in ipairs(rows) do
            local length=utf8.len(row)
            local ending=utf8.offset(row,math.min(remaining,length)+1) or #row+1
            visible[#visible+1]=row:sub(1,ending-1)
            remaining=math.max(0,remaining-length-1)
        end
        local body=table.concat(visible,"\n")
        if self.visibleCharacters>=utf8.len(text) then body=text end
        g.printf(body,121,198,366,"left")
    end
    g.setFont(self.hint)
    g.setColor(0.49,0.32,0.27)
    g.rectangle("fill",119,255,370,1)
    g.print("Esc  Exit     R  Reload",120,260)
    local hint=choice and "Up / Down   Select     Space   Confirm" or "Space   Continue"
    if done then
        hint=self.returnState=="playing" and "Space   Resume level" or
            self.returnState=="stage_finished" and "Space   Continue" or "Space   Stage select"
    end
    g.printf(hint,181,260,307,"right")
    if self.reloadError then
        frame(7,6,498,66,plum)
        g.setColor(1,0.84,0.50)
        g.print("Reload failed. Fix castle_encounter.lua, save and press R again.",18,13)
        g.setColor(1,0.93,0.85)
        local _,rows=self.hint:getWrap(self.reloadError,474)
        for i=1,math.min(3,#rows) do g.print(rows[i],18,28+(i-1)*13) end
    end
    g.pop()
end

return Mode
