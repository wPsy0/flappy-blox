local RunService = game:GetService("RunService")
local GameManager = require(script.Managers.GameManager)

GameManager:_init()
RunService.PreRender:Connect(
    function(dt)
        GameManager:_update(dt)
    end
)