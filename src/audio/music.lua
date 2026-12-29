-- One streamed loop at a time. Change tracks for menus/levels without overlap.
local Music = {}
Music.__index = Music

function Music.new(config, backend)
    return setmetatable({ config = config, backend = backend or love }, Music)
end

function Music:warn(message)
    if message ~= self.lastWarning then
        print("[MUSIC] " .. message)
        self.lastWarning = message
    end
end

function Music:start(context)
    if not self.config.enabled then self:stop(); return false end
    local path = self.config.tracks and self.config.tracks[context or "level"]
        or self.config.theme
    if self.source and self.activePath == path then
        if not self.source:isPlaying() then self.source:play() end
        return true
    end
    self:stop()
    if not path then
        self:warn("No track configured for " .. tostring(context) .. ". Continuing without music.")
        return false
    end
    if not self.backend.filesystem.getInfo(path, "file") then
        self:warn("Theme not found: " .. path .. ". Continuing without music.")
        return false
    end

    -- A bad/unsupported file should not prevent playing the game.
    local source
    local ok, err = pcall(function()
        source = self.backend.audio.newSource(path, "stream")
        source:setLooping(true)
        source:setVolume(math.max(0, math.min(1, self.config.volume or 0.5)))
        source:play()
    end)
    if not ok then
        if source then source:stop(); source:release() end
        self:warn("Could not play " .. path .. ": " .. tostring(err))
        return false
    end
    self.source = source
    self.activePath = path
    self.lastWarning = nil
    return true
end

function Music:stop()
    if self.source then
        self.source:stop()
        self.source:release()
        self.source = nil
    end
    self.activePath = nil
end

return Music
