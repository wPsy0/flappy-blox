--!strict
type GameState = "Idle" | "Playing" | "Dead"

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Config = Shared.Config
local Events = Shared.Events

local Score = ReplicatedStorage.Score
local MaxScore = ReplicatedStorage.MaxScore
local GameState = ReplicatedStorage.GameState
local FlapEvent = require(Events.Flap):Server()

local BirdManager = require(script.Parent.BirdManager)
local PipeManager = require(script.Parent.PipeManager)
local CollisionManager = require(script.Parent.CollisionManager)
local DataManager = require(script.Parent.DataManager)
local BirdConf = require(Config.Bird)
local PipeConf = require(Config.Pipe)
local GameManager = {
    _started = false,
    _dead = false,
    _passedPipes = {},
    _player = nil :: Player?,
}

function GameManager:SetState(state: GameState): ()
    GameState.Value = state
end

function GameManager:_reset(): ()
    BirdManager:Reset()
    PipeManager:Reset()
    Score.Value = 0
    self._passedPipes = {}
    self._dead = false
    self._started = false
    self:SetState("Idle")
end

function GameManager:_init(): ()
    BirdManager:_init()
    self:SetState("Idle")

    Players.PlayerAdded:Connect(function(player)
        self._player = player
        DataManager:Load(player)
        MaxScore.Value = DataManager:Get(player, "MaxScore") or 0
        print("MaxScore loaded:", MaxScore.Value)
    end)

    Players.PlayerRemoving:Connect(function(player)
        if player == self._player then
            DataManager:Unload(player)
            self._player = nil
        end
    end)

    FlapEvent:On(function()
        if self._dead then
            self:_reset()
            return
        end
        if not self._started then
            self._started = true
            self:SetState("Playing")
        end
        if BirdManager:CanFlap() then
            BirdManager:DoFlap(BirdConf.FlapStrength)
        end
    end)
end

function GameManager:_fixedUpdate(dt: number): ()
    if not self._started then return end

    BirdManager:_fixedUpdate(dt)

    if self._dead then return end

    PipeManager:_fixedUpdate(dt)

    local birdX = BirdConf.StartPosX
    local birdY = BirdManager._birdPosition.Value

    if self:_checkPipePassed(birdX) then
        Score.Value += 1
    end

    if birdY <= BirdConf.MinPosY or birdY >= BirdConf.MaxPosY then
        self:_onDeath()
        return
    end

    if CollisionManager:Check(PipeManager._activePipes, birdX, birdY) then
        self:_onDeath()
    end
end

function GameManager:_checkPipePassed(birdX: number): boolean
    for _, pipe in PipeManager._activePipes do
        if not pipe then continue end

        local pipeId = pipe.Name
        local pipeX = pipe.Value.X

        if self._passedPipes[pipeId] == nil then
            self._passedPipes[pipeId] = false
            continue
        end

        if not self._passedPipes[pipeId] and pipeX - PipeConf.HalfWidth > birdX then
            self._passedPipes[pipeId] = true
            return true
        end
    end
    return false
end

function GameManager:_onDeath(): ()
    self._dead = true
    self:SetState("Dead")
    if Score.Value > MaxScore.Value then
        MaxScore.Value = Score.Value
        if self._player then
            DataManager:Set(self._player, "MaxScore", MaxScore.Value)
        end
    end
end

return GameManager