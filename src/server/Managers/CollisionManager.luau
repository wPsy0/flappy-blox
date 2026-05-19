--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Config = Shared.Config
local BirdConf = require(Config.Bird)
local PipeConf = require(Config.Pipe)
local CollisionManager = {}

local function getOverlappingPipe(activePipes: { Vector3Value }, birdX: number): Vector3Value?
    local birdL = birdX - BirdConf.HitboxRadius
    local birdR = birdX + BirdConf.HitboxRadius

    for _, pipe in activePipes do
        if not pipe then continue end
        local pipeL = pipe.Value.X - PipeConf.HalfWidth
        local pipeR = pipe.Value.X + PipeConf.HalfWidth
        if pipeR >= birdL and pipeL <= birdR then
            return pipe
        end
    end
    return nil
end

function CollisionManager:Check(activePipes: { Vector3Value }, birdX: number, birdY: number): boolean
    local pipe = getOverlappingPipe(activePipes, birdX)
    if not pipe then return false end

    local dx = math.abs(pipe.Value.X - birdX)
    local dy = math.abs(pipe.Value.Y - birdY)

    local birdR = BirdConf.HitboxRadius
    local pipeHW = PipeConf.HalfWidth
    local gapH = PipeConf.GapHalfHeight

    if dx > pipeHW + birdR then return false end
    if dy > gapH + birdR then return true  end

    if dx > pipeHW and dy > gapH then
        local cx = dx - pipeHW
        local cy = dy - gapH
        return (cx * cx + cy * cy) <= (birdR * birdR)
    end

    return false
end

return CollisionManager