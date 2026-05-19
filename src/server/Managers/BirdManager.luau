--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Config = Shared.Config
local BirdConf = require(Config.Bird)

local BirdPosition = ReplicatedStorage.BirdPosition
local BirdVelocity = ReplicatedStorage.BirdVelocity
local BirdManager = {
    _birdPosition = BirdPosition,
    _birdVelocity = BirdVelocity,
    _flapCDAmount = 0,
}

function BirdManager:_init(): ()
    self._birdPosition.Value = BirdConf.StartPosY
    self._birdVelocity.Value = 0
    self._flapCDAmount = 0
end

function BirdManager:_fixedUpdate(dt: number): ()
    self._flapCDAmount = math.max(0, self._flapCDAmount - dt)

    local newVel = self._birdVelocity.Value - (BirdConf.Gravity * dt)
    local newPos = self._birdPosition.Value + (newVel * dt)

    if newPos >= BirdConf.MaxPosY then
        newPos = BirdConf.MaxPosY
        newVel = math.min(0, newVel)
    elseif newPos <= BirdConf.MinPosY then
        newPos = BirdConf.MinPosY
        newVel = 0
    end

    self._birdVelocity.Value = newVel
    self._birdPosition.Value = newPos
end

function BirdManager:CanFlap(): boolean
    return self._flapCDAmount <= 0
end

function BirdManager:DoFlap(strength: number): ()
    if not self:CanFlap() then return end
    self._birdVelocity.Value = strength
    self._flapCDAmount = BirdConf.FlapCooldown
end

function BirdManager:Reset(): ()
    self:_init()
end

return BirdManager