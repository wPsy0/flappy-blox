--!strict
type SoundOptions = {
    looped     : boolean?,
    volume     : number?,
    pitch      : number?,
    fadeIn     : number?,
    fadeOut    : number?,
    multiple   : boolean?,
}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Sounds = ReplicatedStorage.Assets.Sounds
local SoundManager = {}

local function getSource(soundName: string): Sound?
    return Sounds:FindFirstChild(soundName) :: Sound?
end

local function getActive(soundName: string, parent: Instance): Sound?
    local sfx = parent:FindFirstChild(soundName)
    if sfx and sfx:IsA("Sound") then
        return sfx :: Sound
    end
    return nil
end

local function spawn(soundName: string, parent: Instance, options: SoundOptions?): Sound?
    local source = getSource(soundName)
    if not source or not parent:IsDescendantOf(game) then return nil end

    local opts = options or {}
    local sfx = source:Clone() :: Sound
    sfx.Name = soundName

    if opts.looped then
        sfx.Looped = true
    end
    if opts.pitch then
        sfx.PlaybackSpeed = opts.pitch
    end

    sfx.Parent = parent
    return sfx
end

local function fadeVolume(sfx: Sound, targetVolume: number, duration: number, onComplete: (() -> ())?): ()
    local tween = TweenService:Create(
        sfx,
        TweenInfo.new(duration, Enum.EasingStyle.Linear),
        { Volume = targetVolume }
    )
    if onComplete then
        tween.Completed:Once(function()
            onComplete()
        end)
    end
    tween:Play()
end

function SoundManager:Play(soundName: string, parent: Instance, options: SoundOptions?): ()
    local opts = options or {}
    local existing = getActive(soundName, parent)

    if not opts.multiple then
        if existing then
            if existing.IsPaused then
                existing:Resume()
            end
            return
        end
    end

    local sfx = spawn(soundName, parent, opts)
    if not sfx then return end

    local targetVolume = opts.volume or sfx.Volume

    if opts.fadeIn and opts.fadeIn > 0 then
        sfx.Volume = 0
        sfx:Play()
        fadeVolume(sfx, targetVolume, opts.fadeIn)
    else
        sfx.Volume = targetVolume
        sfx:Play()
    end

    if not opts.looped then
        sfx.Ended:Once(function()
            sfx:Destroy()
        end)
    end
end

function SoundManager:Pause(soundName: string, parent: Instance): ()
    local sfx = getActive(soundName, parent)
    if sfx then
        sfx:Pause()
    end
end

function SoundManager:Stop(soundName: string, parent: Instance, fadeOut: number?): ()
    local sfx = getActive(soundName, parent)
    if not sfx then return end

    if fadeOut and fadeOut > 0 then
        fadeVolume(sfx, 0, fadeOut, function()
            sfx:Stop()
            sfx:Destroy()
        end)
    else
        sfx:Stop()
        sfx:Destroy()
    end
end

function SoundManager:StopAll(parent: Instance, fadeOut: number?): ()
    for _, child in parent:GetChildren() do
        if child:IsA("Sound") then
            local sfx = child :: Sound
            if fadeOut and fadeOut > 0 then
                fadeVolume(sfx, 0, fadeOut, function()
                    sfx:Stop()
                    sfx:Destroy()
                end)
            else
                sfx:Stop()
                sfx:Destroy()
            end
        end
    end
end

function SoundManager:Sequence(sounds: {string}, parent: Instance, options: SoundOptions?): ()
    local index = 1

    local function playNext()
        if index > #sounds or not parent:IsDescendantOf(game) then return end

        local sfx = spawn(sounds[index], parent, options)
        index += 1

        if not sfx then
            playNext()
            return
        end

        sfx:Play()
        sfx.Ended:Once(function()
            sfx:Destroy()
            playNext()
        end)
    end

    playNext()
end

function SoundManager:IsPlaying(soundName: string, parent: Instance): boolean
    local sfx = getActive(soundName, parent)
    return sfx ~= nil and sfx.IsPlaying
end

return SoundManager