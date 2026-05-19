--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Config = Shared.Config
local GlobalConf = require(Config.Global)
local BirdConf = require(Config.Bird)

local Map = workspace.Map
local Bird = Map.Bird

local BirdLabel = Bird.SurfaceGui.ImageLabel
local BirdInitCF = CFrame.new(BirdConf.StartPosX, BirdConf.StartPosY, BirdConf.StartPosZ)

local BirdPosition = ReplicatedStorage.BirdPosition
local BirdVelocity = ReplicatedStorage.BirdVelocity
local BirdManager = {
    _animAccumulator = 0,
    _currentFrame = 1,
    _animSpeed = 0.05,
    _animations = {} :: { [number]: string },
}

function BirdManager:_init(animations: { [number]: string }): ()
    self._animations = animations
end

function BirdManager:_update(dt: number, dead: boolean): ()
    if not dead then
        self._animAccumulator += dt
        if self._animAccumulator >= self._animSpeed then
            self._animAccumulator = 0
            self._currentFrame = if self._currentFrame >= #self._animations then 1 else self._currentFrame + 1
        end
    else
        self._currentFrame = 2
    end

    BirdLabel.Image = self._animations[self._currentFrame]

    local velY  = BirdVelocity.Value
    local rotZ  = if velY > 0 then BirdConf.MaxRotZ else math.max(BirdConf.MinRotZ, velY * 2)
    local finalCF = CFrame.new(BirdInitCF.X, BirdPosition.Value, BirdInitCF.Z)
                  * CFrame.Angles(0, 0, math.rad(-rotZ))

    Bird.CFrame = Bird.CFrame:Lerp(finalCF, math.clamp(dt * GlobalConf.ClientSmoothness, 0, 1))
end

return BirdManager