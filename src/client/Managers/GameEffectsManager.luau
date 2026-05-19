--!strict
local Map = workspace.Map
local Texts = Map.Text
local Bird = Map.Bird

local BirdLabel = Bird.SurfaceGui.ImageLabel
local BirdInitSize = Bird.Size
local FlashPart = Map.Decorations.Flash
local GameOverPart = Texts.GameOverMessage.Part
local GameOverLabel = GameOverPart.SurfaceGui.ImageLabel
local GameOverInitCF = GameOverPart.CFrame
local GetReadyPart = Texts.GetReadyMessage.Part
local GetReadyLabel = GetReadyPart.SurfaceGui.ImageLabel
local GetReadyInitCF = GetReadyPart.CFrame
local ColorButtonPart = Map.Buttons.ColorButton
local ColorButtonInitSize = ColorButtonPart.Size

local EffectsManager = require(script.Parent.EffectsManager)
local GameEffectsManager = {}

function GameEffectsManager:OnIdle(): ()
    EffectsManager:CancelAll()
    BirdLabel.ImageColor3 = Color3.new(1, 1, 1)
    Bird.Size = BirdInitSize
    FlashPart.Transparency = 1
    GameOverPart.CFrame = GameOverInitCF
    GameOverLabel.ImageTransparency = 1
    GetReadyPart.CFrame = GetReadyInitCF
    GetReadyLabel.ImageTransparency = 1
    EffectsManager:Blink(GetReadyLabel, "ImageTransparency")
    EffectsManager:Flash(FlashPart)
    EffectsManager:ColorHit(BirdLabel, nil, "bird")
end

function GameEffectsManager:OnPlaying(): ()
    EffectsManager:CancelAll()
    BirdLabel.ImageColor3 = Color3.new(1, 1, 1)
    GameOverLabel.ImageTransparency = 1
    GetReadyLabel.ImageTransparency = 1
end

function GameEffectsManager:OnDead(): ()
    EffectsManager:CancelAll()
    GetReadyPart.CFrame = GetReadyInitCF
    GetReadyLabel.ImageTransparency = 1
    GameOverPart.CFrame = GameOverInitCF
    EffectsManager:Flash(FlashPart)
    EffectsManager:Pop(Bird, BirdInitSize, { scale = 1.5, expandTime = 0.1, shrinkTime = 0.15 }, "bird")
    EffectsManager:ColorHit(BirdLabel, nil, "bird")
    EffectsManager:Slide(GameOverPart, GameOverInitCF * CFrame.new(0, -8, 0))
    EffectsManager:Blink(GameOverLabel, "ImageTransparency")
end

function GameEffectsManager:OnFlap(): ()
    EffectsManager:CancelGroup("bird")
    EffectsManager:Pop(Bird, BirdInitSize, nil, "bird")
end

function GameEffectsManager:OnScore(): ()
    EffectsManager:Pop(Bird, BirdInitSize, { scale = 1.1, expandTime = 0.1, shrinkTime = 0.15 }, "bird")
end

function GameEffectsManager:OnColorChanged(): ()
    EffectsManager:ColorHit(BirdLabel, nil, "bird")
    EffectsManager:Pop(Bird, BirdInitSize, { scale = 1.2, expandTime = 0.1, shrinkTime = 0.15 }, "bird")
    EffectsManager:Pop(ColorButtonPart, ColorButtonInitSize, { scale = 1.2, expandTime = 0.1, shrinkTime = 0.15 }, "colorButton")
end

return GameEffectsManager