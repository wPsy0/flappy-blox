--!strict
local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Config = Shared.Config
local Events = Shared.Events
local Camera = workspace.CurrentCamera
local Viewpoint = workspace.Viewpoint
local Map = workspace.Map
local Bird = Map.Bird
local Texts = Map.Text
local Assets = ReplicatedStorage.Assets
local Sprites = Assets.Sprites
local Buttons = Map.Buttons
local BirdAnimations = {
    Yellow = {
        [1] = Sprites.Bird.Yellow.UpFlap.Image,
        [2] = Sprites.Bird.Yellow.MidFlap.Image,
        [3] = Sprites.Bird.Yellow.DownFlap.Image,
        [4] = Sprites.Bird.Yellow.MidFlap.Image,
    },
    Blue = {
        [1] = Sprites.Bird.Blue.UpFlap.Image,
        [2] = Sprites.Bird.Blue.MidFlap.Image,
        [3] = Sprites.Bird.Blue.DownFlap.Image,
        [4] = Sprites.Bird.Blue.MidFlap.Image,
    },
    Red = {
        [1] = Sprites.Bird.Red.UpFlap.Image,
        [2] = Sprites.Bird.Red.MidFlap.Image,
        [3] = Sprites.Bird.Red.DownFlap.Image,
        [4] = Sprites.Bird.Red.MidFlap.Image,
    },
}
local FlapEvent = require(Events.Flap):Client()
local Score = ReplicatedStorage.Score
local MaxScore = ReplicatedStorage.MaxScore
local GameState = ReplicatedStorage.GameState
local BirdManager = require(script.Parent.BirdManager)
local SoundManager = require(script.Parent.SoundManager)
local BackgroundManager = require(script.Parent.BackgroundManager)
local GameEffectsManager = require(script.Parent.GameEffectsManager)
local InteractableManager = require(script.Parent.InteractableManager)
local PipeManager = require(script.Parent.PipeManager)
local KeybindsConf = require(Config.Keybinds)
local GlobalConf = require(Config.Global)
local PipeConf = require(Config.Pipe)
local ColorButtonLabel = Map.Buttons.ColorButton.SurfaceGui.ImageLabel
local FloorLabel = Map.Decorations.Floor.Part.SurfaceGui.ImageLabel
local BGLabel = Map.Decorations.Background.Part.SurfaceGui.ImageLabel
local PipeTemplate = Assets.Models.Pipe
local PipeContainer = workspace.Replicated
local PipeInitialCF = PipeConf.StartPoint.CFrame
local RightButton = Buttons.RightButton
local LeftButton = Buttons.LeftButton
local ColorButtonPart = Buttons.ColorButton
local SoundButtonPart = Buttons.SoundButton
local SoundButtonLabel = Buttons.SoundButton.SurfaceGui.ImageLabel
local ScorePart = Texts.Score
local ScoreLabel = ScorePart.SurfaceGui.TextLabel
local CrownPart = Texts.Crown
local CrownLabel = CrownPart.SurfaceGui.ImageLabel
local SoundButtonSprite = {
    [1] = Sprites.Speaker.On.Image,
    [2] = Sprites.Speaker.Off.Image,
}
local ColorButtonSprite = {
    [1] = Sprites.Colors.Yellow.Image,
    [2] = Sprites.Colors.Blue.Image,
    [3] = Sprites.Colors.Red.Image,
}
local ColorNames = { "Yellow", "Blue", "Red" }
local ButtonsToHide = { RightButton, LeftButton, ColorButtonPart, SoundButtonPart }
local GameManager = {
    _isMuted   = false,
    _buttonsVisible = true,
    _birdColor = 1,
}

local function cycleBirdColor(self, direction: number): ()
    if not self._buttonsVisible then return end
    self._birdColor = ((self._birdColor - 1 + direction) % #ColorNames) + 1
    ColorButtonLabel.Image    = ColorButtonSprite[self._birdColor]
    BirdManager._animations   = BirdAnimations[ColorNames[self._birdColor]]
    GameEffectsManager:OnColorChanged()
    SoundManager:Play("Click", Bird, { multiple = true })
end

local function setButtonsVisible(self, visible: boolean): ()
    local transparency = if visible then 0 else 1
    for _, button in ButtonsToHide do
        button.SurfaceGui.ImageLabel.ImageTransparency = transparency
    end
    self._buttonsVisible = visible
end

function GameManager:_init(): ()
    Camera.FieldOfView = GlobalConf.FOV
    Camera.CameraType  = Enum.CameraType.Scriptable

    BirdManager:_init(BirdAnimations.Yellow)
    PipeManager:_init({
        template = PipeTemplate,
        container = PipeContainer,
        initialCF = PipeInitialCF,
    })
    BackgroundManager:_init({ FloorLabel, BGLabel })
    InteractableManager:_init()

    InteractableManager:Register({
        part = Buttons.SoundButton,
        onActivated = function()
            if GameState.Value == "Dead" then return end
            if not self._buttonsVisible then return end
            if SoundManager:IsPlaying("Song", Bird) then
                SoundManager:Pause("Song", Bird)
                SoundButtonLabel.Image = SoundButtonSprite[2]
                self._isMuted = true
            else
                SoundManager:Play("Song", Bird, { looped = true })
                SoundButtonLabel.Image = SoundButtonSprite[1]
                self._isMuted = false
            end
            SoundManager:Play("Click", Bird, { multiple = true })
        end,
    })

    InteractableManager:Register({
        part = Buttons.RightButton,
        onActivated = function() cycleBirdColor(self, 1) end,
    })

    InteractableManager:Register({
        part = Buttons.LeftButton,
        onActivated = function() cycleBirdColor(self, -1) end,
    })

    ContextActionService:BindAction(
        "Flap",
        function(_: string, inputState: Enum.UserInputState, _: InputObject)
            if inputState ~= Enum.UserInputState.Begin then return end
            self:_onFlap()
        end,
        false,
        table.unpack(KeybindsConf)
    )

    GameState:GetPropertyChangedSignal("Value"):Connect(function()
        self:_onStateChanged()
    end)

    Score:GetPropertyChangedSignal("Value"):Connect(function()
        self:_onScoreChanged()
    end)

    MaxScore:GetPropertyChangedSignal("Value"):Connect(function()
        if GameState.Value == "Idle" then
            ScoreLabel.Text = MaxScore.Value
        end
    end)
    ScoreLabel.Text = MaxScore.Value
    self:_onStateChanged()
end

function GameManager:_update(dt: number): ()
    local dead = GameState.Value == "Dead"
    Camera:PivotTo(Viewpoint:GetPivot())
    BirdManager:_update(dt, dead)
    PipeManager:_update(dt)
    InteractableManager:_update(dt)
    BackgroundManager:_update(dt, dead)
end

function GameManager:_onStateChanged(): ()
    local state = GameState.Value

    if state == "Idle" then
        self:_onIdle()
    elseif state == "Playing" then
        self:_onPlaying()
    elseif state == "Dead" then
        self:_onDead()
    end
end

function GameManager:_onScoreChanged(): ()
    if GameState.Value == "Playing" then
        SoundManager:Play("Point", Bird)
    end
    GameEffectsManager:OnScore()
    ScoreLabel.Text = Score.Value
end

function GameManager:_onIdle(): ()
    GameEffectsManager:OnIdle()
    PipeManager:_cleanVisuals()
    setButtonsVisible(self, true)
    ScoreLabel.Text = MaxScore.Value
    CrownLabel.ImageTransparency = 0
    if self._isMuted then return end
    SoundManager:Stop("Song", Bird)
    SoundManager:Play("Song", Bird, { looped = true, fadeIn = 0.4 })
end

function GameManager:_onPlaying(): ()
    setButtonsVisible(self, false)
    GameEffectsManager:OnPlaying()
    CrownLabel.ImageTransparency = 1
    ScoreLabel.Text = 0
end

function GameManager:_onDead(): ()
    GameEffectsManager:OnDead()
    SoundManager:Play("Hit", Bird)
    SoundManager:Play("Die", Bird)
    if self._isMuted then return end
    SoundManager:Play("VinylScratch", Bird)
    SoundManager:Stop("Song", Bird, 0.4)
end

function GameManager:_onFlap(): ()
    FlapEvent:Fire()
    if GameState.Value == "Dead" then return end
    GameEffectsManager:OnFlap()
    SoundManager:Play("Flap", Bird)
end

return GameManager