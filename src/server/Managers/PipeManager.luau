--!strict
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Config = Shared.Config
local PipeConf = require(Config.Pipe)
local PipeManager = {
    _activePipes = {},
    _pooledPipes = {},
    _spawnAccumulator = 0,
    _elapsed = 0,
}

local function getPipeInstance(pool: {}): Vector3Value
    if #pool > 0 then
        return table.remove(pool)
    else
        return Instance.new("Vector3Value")
    end
end

function PipeManager:Spawn(): ()
    local pipe = getPipeInstance(self._pooledPipes)
    pipe.Name = HttpService:GenerateGUID(false)
    pipe.Value = Vector3.new(
        PipeConf.StartPoint.CFrame.X,
        math.random(PipeConf.MinHeight, PipeConf.MaxHeight)
    )
    pipe.Parent = ReplicatedStorage.PipesData
    table.insert(self._activePipes, pipe)
end

function PipeManager:Despawn(index: number, pipe: Vector3Value): ()
    table.remove(self._activePipes, index)
    pipe.Parent = nil
    table.insert(self._pooledPipes, pipe)
end

function PipeManager:Reset(): ()
    for i = #self._activePipes, 1, -1 do
        self:Despawn(i, self._activePipes[i])
    end
    self._spawnAccumulator = 0
    self._elapsed = 0
end

function PipeManager:_fixedUpdate(dt: number): ()
    self._elapsed += dt

    local multiplier = math.min(1 + self._elapsed * 0.01, 2)
    local spawnInterval = PipeConf.SpawnInterval / multiplier
    local speed = PipeConf.Speed * multiplier
    local endX = PipeConf.EndPoint.CFrame.X

    self._spawnAccumulator += dt
    if self._spawnAccumulator >= spawnInterval then
        self._spawnAccumulator = 0
        self:Spawn()
    end

    for i = #self._activePipes, 1, -1 do
        local pipe = self._activePipes[i]
        pipe.Value += Vector3.new(speed * dt, 0, 0)
        if pipe.Value.X >= endX then
            self:Despawn(i, pipe)
        end
    end
end

return PipeManager