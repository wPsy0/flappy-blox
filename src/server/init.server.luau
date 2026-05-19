local RunService = game:GetService("RunService")
local GameManager = require(script.Managers.GameManager)

local _tickRate = 32
local _timeStep = 1 / _tickRate
local _accumulator = 0

GameManager:_init()

RunService.Heartbeat:Connect(
    function(dt)
        if dt > 0.1 then
            dt = 0.1
        end

        _accumulator += dt
        while _accumulator >= _timeStep do
            _accumulator -= _timeStep
            GameManager:_fixedUpdate(_timeStep)
        end
    end
)