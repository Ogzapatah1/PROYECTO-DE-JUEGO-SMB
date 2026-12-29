local Runner = require("src.selftest.runner")
local Music = require("src.audio.music")

local function run()
    local c = Runner.checks("music")
    local exists, failDecode, failPlay = false, false, false
    local loads, lastPath, lastMode, latest = 0
    local backend = {
        filesystem = { getInfo = function() return exists and { type = "file" } or nil end },
        audio = { newSource = function(path, mode)
            loads, lastPath, lastMode = loads + 1, path, mode
            if failDecode then error("invalid audio fixture") end
            local source = { plays = 0, playing = false }
            function source:setLooping(value) self.looping = value end
            function source:setVolume(value) self.volume = value end
            function source:play()
                if failPlay then error("playback fixture error") end
                self.plays, self.playing = self.plays + 1, true
            end
            function source:isPlaying() return self.playing end
            function source:stop() self.playing, self.stopped = false, true end
            function source:release() self.released = true end
            latest = source
            return source
        end },
    }
    local config = { enabled = false, theme = "theme.mp3", volume = 0.4 }
    local music = Music.new(config, backend)
    c:falsy("disabled theme does not start", music:start())
    c:eq("disabled theme does not load", loads, 0)
    config.enabled = true
    c:falsy("missing theme is optional", music:start())
    c:eq("missing theme does not decode", loads, 0)
    exists, failDecode = true, true
    c:falsy("invalid audio does not crash", music:start())
    c:eq("invalid audio leaves no source", music.source, nil)
    failDecode = false
    c:truthy("valid theme starts", music:start())
    c:eq("configured path is used", lastPath, "theme.mp3")
    c:eq("long music streams", lastMode, "stream")
    c:truthy("theme loops", latest.looping)
    c:eq("configured volume is used", latest.volume, 0.4)
    local before = loads
    music:start()
    c:eq("repeat start does not load another source", loads, before)
    c:eq("repeat start does not restart song", latest.plays, 1)
    latest.playing = false
    music:start()
    c:eq("stopped source can resume playback", latest.plays, 2)
    local oldSource = latest
    music:stop()
    c:truthy("stop stops playback", oldSource.stopped)
    c:truthy("stop releases audio resources", oldSource.released)
    c:eq("stop clears stored source", music.source, nil)
    c:truthy("stop is safe twice", pcall(function() music:stop() end))
    config.volume = 2
    music:start()
    c:eq("volume is clamped high", latest.volume, 1)
    music:stop()
    config.volume = -1
    music:start()
    c:eq("volume is clamped low", latest.volume, 0)
    music:stop()
    failPlay = true
    c:falsy("playback errors are optional", music:start())
    c:truthy("failed playback releases created source", latest.released)
    c:eq("failed playback leaves no source", music.source, nil)

    failPlay = false
    config.tracks = { stage_select = "menu.mp3", level = "level.mp3", castle = "castle.mp3" }
    music:start("stage_select")
    c:eq("selector uses its configured track", lastPath, "menu.mp3")
    local menuSource = latest
    music:start("level")
    c:truthy("switch stops old track", menuSource.stopped)
    c:truthy("switch releases old track", menuSource.released)
    c:eq("level uses its configured track", lastPath, "level.mp3")
    local levelSource, count = latest, loads
    music:start("level")
    c:eq("level reload keeps same source", loads, count)
    c:eq("level reload keeps playback position", latest.plays, 1)
    music:start("castle")
    c:truthy("castle stops main theme",levelSource.stopped)
    c:eq("castle selects its own track",lastPath,"castle.mp3")
    local castleSource=latest
    count=loads
    music:start("castle")
    c:eq("castle reload reuses its source",loads,count)
    c:eq("castle reload does not restart song",latest.plays,1)
    music:start("level")
    c:truthy("ordinary level releases castle source",castleSource.released)
    c:eq("ordinary level restores main theme",lastPath,"level.mp3")
    levelSource=latest
    music:start("stage_select")
    c:truthy("return to selector stops level music", levelSource.stopped)
    c:eq("return loads selector track", lastPath, "menu.mp3")
    exists = false
    menuSource = latest
    c:falsy("missing destination track remains optional", music:start("level"))
    c:truthy("missing destination stops wrong context music", menuSource.stopped)
    c:eq("missing destination leaves no source", music.source, nil)
    music:stop()

    -- Real decoder/source integration: silent PCM WAV, streamed at zero volume.
    local fixture = "Tests Results/_selftest_music_silence.wav"
    local absoluteFixture = love.filesystem.getSource() .. "/" .. fixture
    local created = false
    local realMusic = Music.new({ enabled = true, theme = fixture, volume = 0 })
    local ok, err = pcall(function()
        local samples = string.rep("\0", 1600)
        local header = love.data.pack("string", "<c4I4c4c4I4I2I2I4I4I2I2c4I4",
            "RIFF", 36 + #samples, "WAVE", "fmt ", 16, 1, 1,
            8000, 16000, 2, 16, "data", #samples)
        assert(not love.filesystem.getInfo(fixture), "Temporary fixture already exists")
        local file = assert(io.open(absoluteFixture, "wb"))
        created = true
        file:write(header .. samples)
        file:close()
        c:truthy("real WAV streaming starts", realMusic:start())
        if realMusic.source then
            c:eq("real source is streamed", realMusic.source:getType(), "stream")
            c:truthy("real source loops", realMusic.source:isLooping())
            c:eq("real source honors silent volume", realMusic.source:getVolume(), 0)
        end
    end)
    realMusic:stop()
    if created then os.remove(absoluteFixture) end
    c:truthy("real decoder integration succeeds", ok, tostring(err))
    c:falsy("temporary fixture is removed", love.filesystem.getInfo(fixture))

    -- Decode all configured MP3s with the real LÖVE backend, silently.
    local tracks = require("src.audio.config").tracks
    for _, context in ipairs({"stage_select", "level", "castle"}) do
        local track = Music.new({ enabled = true, tracks = tracks, volume = 0 })
        c:truthy(context .. " supplied MP3 starts", track:start(context))
        if track.source then
            c:truthy(context .. " MP3 has duration", track.source:getDuration() > 0)
            c:truthy(context .. " MP3 loops", track.source:isLooping())
            if context=="castle" then
                c:close("castle uses shortened 45-second loop",track.source:getDuration(),45.01,0.1)
            end
        end
        track:stop()
    end

    -- Exercise the real callbacks with a recording music controller.
    local function value(name, replacement)
        for _, callback in ipairs({love.load, love.update, love.keypressed, love.quit}) do
            for index = 1, 64 do
                local key, current = debug.getupvalue(callback, index)
                if not key then break end
                if key == name then
                    if replacement ~= nil then debug.setupvalue(callback, index, replacement) end
                    return current
                end
            end
        end
        error("Missing main state: " .. name)
    end
    local recorded = {}
    function recorded:start(context) self.context = context end
    function recorded:stop() self.context = nil end
    local previousMusic = value("music", recorded)
    local previousTestFlag = value("runningTests", false)
    local stages=value("STAGES")
    local originalCastle=stages[4]
    local routingOK, routingError = pcall(function()
        love.load({})
        c:eq("normal launch requests selector music", recorded.context, "stage_select")
        for _, stage in ipairs({1, 2, 3, 4}) do
            if stage > 1 then love.keypressed("right") end
            love.keypressed("x")
            c:eq("selector starts chosen level " .. stage, value("currentStage"), stage)
            local context=stage==4 and "castle" or "level"
            c:eq("level start requests correct music " .. stage, recorded.context, context)
            love.keypressed("r")
            c:eq("map reload keeps appropriate music " .. stage, recorded.context, context)
            local player, map = value("player"), value("map")
            player.x, player.y, player.vx, player.vy = map.width * 32 - 64, 100, 0, 0
            player.world:update(player, player.x, player.y)
            love.update(0)
            c:eq("completion keeps appropriate music " .. stage, recorded.context, context)
            love.keypressed("s")
            c:eq("return to selector state " .. stage, value("gameState"), "stage_select")
            c:eq("return requests selector music " .. stage, recorded.context, "stage_select")
        end
        love.load({"--level=1.2"})
        c:eq("direct level launch requests main music", recorded.context, "level")
        love.load({"--level=1.4"})
        c:eq("direct castle launch requests castle music",recorded.context,"castle")
        stages[4]={name="2.4",path=originalCastle.path}
        love.load({"--level=2.4"})
        c:eq("future fourth stage automatically uses castle music",recorded.context,"castle")
        stages[4]={name="2.2",path=originalCastle.path,isCastle=true}
        love.load({"--level=2.2"})
        c:eq("explicit castle flag selects castle music",recorded.context,"castle")
        love.quit()
        c:eq("quit stops music", recorded.context, nil)
    end)
    stages[4]=originalCastle
    value("music", previousMusic)
    value("runningTests", previousTestFlag)
    love.load({"--level=1.1"})
    c:truthy("main music routing succeeds", routingOK, tostring(routingError))
    return c:summary()
end

return { run = run }
