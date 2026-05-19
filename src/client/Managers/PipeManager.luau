--!strict
type Targets = {
    template : Model,
    container : Instance,
    initialCF : CFrame,
}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local PipesData = ReplicatedStorage.PipesData
local Config = Shared.Config
local GlobalConf = require(Config.Global)
local PipeManager = {
    _activeVisuals = {},
}

function PipeManager:_init(targets: Targets): ()
    self._t = targets

    PipesData.ChildAdded:Connect(function(child)
        self:_onChildAdded(child)
    end)
    PipesData.ChildRemoved:Connect(function(child)
        self:_onChildRemoved(child)
    end)
    for _, child in PipesData:GetChildren() do
        self:_onChildAdded(child)
    end
end

function PipeManager:_update(dt: number): ()
    local t = self._t
    for pipeId, pipeMod in self._activeVisuals do
        local pipeValue = PipesData:FindFirstChild(pipeId)
        if not pipeValue then continue end

        local pipePos = pipeValue.Value
        local finalCF = CFrame.new(pipePos.X, pipePos.Y, t.initialCF.Z)
        pipeMod:PivotTo(pipeMod:GetPivot():Lerp(finalCF, math.clamp(dt * GlobalConf.ClientSmoothness, 0, 1)))
    end
end

function PipeManager:_onChildAdded(child: Instance): ()
    local t = self._t
    local pipeId = child.Name
    local pipePos = child.Value
    local pipeMod = t.template:Clone()
    pipeMod.Name = pipeId
    pipeMod:PivotTo(CFrame.new(pipePos.X, pipePos.Y, t.initialCF.Z))
    pipeMod.Parent = t.container
    self._activeVisuals[pipeId] = pipeMod
end

function PipeManager:_onChildRemoved(child: Instance): ()
    local pipeId = child.Name
    local pipeMod = self._activeVisuals[pipeId]
    if not pipeMod then return end
    pipeMod:Destroy()
    self._activeVisuals[pipeId] = nil
end

function PipeManager:_cleanVisuals(): ()
    for pipeId, pipeMod in self._activeVisuals do
        pipeMod:Destroy()
        self._activeVisuals[pipeId] = nil
    end
end

return PipeManager