--!strict
type ScrollLayer = {
    labels : {ImageLabel},
    offset : number,
}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Config = Shared.Config
local GlobalConf = require(Config.Global)
local BackgroundManager = {
    _layers = {} :: {ScrollLayer},
}

local function setupLabel(label: ImageLabel, slotX: number, parent: Instance): ()
    label.AnchorPoint = Vector2.new(0, 0)
    label.Size = UDim2.fromScale(1, 1)
    label.Position = UDim2.fromScale(slotX, 0)
    label.ScaleType = Enum.ScaleType.Stretch
    label.Parent = parent
end

local function makeLayer(source: ImageLabel): ScrollLayer
    local parent = source.Parent
    local cloneB = source:Clone()
    local cloneC = source:Clone()

    setupLabel(source, 0, parent)
    setupLabel(cloneB, 1, parent)
    setupLabel(cloneC, 2, parent)

    return {
        labels = { source, cloneB, cloneC },
        offset = 0,
    }
end

function BackgroundManager:_init(sources: {ImageLabel}): ()
    self._layers = {}
    for _, source in sources do
        table.insert(self._layers, makeLayer(source))
    end
end

function BackgroundManager:_update(dt: number, paused: boolean): ()
    if paused then
        return
    end
    for _, layer in self._layers do
        layer.offset = (layer.offset - GlobalConf.ScrollSpeed * dt) % 1
        for i, label in layer.labels do
            label.Position = UDim2.fromScale((i - 1) + layer.offset - 1, 0)
        end
    end
end

return BackgroundManager