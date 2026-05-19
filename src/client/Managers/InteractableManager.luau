--!strict
type ButtonState = "Idle" | "Hover" | "Pressed"
type ButtonConfig = {
    part : BasePart,
    onActivated : () -> (),
    hoverScale : number?,
    pressScale : number?,
}

type ButtonEntry = {
    config : ButtonConfig,
    baseSize : Vector3,
    state : ButtonState,
}

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

local EffectsManager = require(script.Parent.EffectsManager)
local InteractableManager = {
    _buttons = {} :: { [BasePart]: ButtonEntry },
    _hoveredPart = nil :: BasePart?,
}

local function groupOf(part: BasePart): string
    return "btn_" .. part.Name
end

local function toIdle(entry: ButtonEntry): ()
    entry.state = "Idle"
    local group = groupOf(entry.config.part)
    EffectsManager:CancelGroup(group)
    EffectsManager:ScaleTo(entry.config.part, entry.baseSize, {
        duration = 0.12,
        style = Enum.EasingStyle.Back,
        direction = Enum.EasingDirection.Out,
    }, group)
end

local function toHover(entry: ButtonEntry): ()
    entry.state = "Hover"
    local group = groupOf(entry.config.part)
    EffectsManager:CancelGroup(group)
    EffectsManager:ScaleTo(entry.config.part, entry.baseSize * (entry.config.hoverScale or 1.08), {
        duration = 0.15,
    }, group)
end

local function toPressed(entry: ButtonEntry): ()
    entry.state = "Pressed"
    local group = groupOf(entry.config.part)
    EffectsManager:CancelGroup(group)
    EffectsManager:ScaleTo(entry.config.part, entry.baseSize * (entry.config.pressScale or 0.93), {
        duration = 0.08,
    }, group)
end

function InteractableManager:Register(config: ButtonConfig): ()
    self._buttons[config.part] = {
        config = config,
        baseSize = config.part.Size,
        state = "Idle",
    }
end

function InteractableManager:Unregister(part: BasePart): ()
    local entry = self._buttons[part]
    if not entry then return end
    EffectsManager:CancelGroup(groupOf(part))
    self._buttons[part] = nil
end

function InteractableManager:_init(): ()
    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end

        local entry = self._buttons[self._hoveredPart :: BasePart]
        if not entry then return end
        toPressed(entry)
    end)

    UserInputService.InputEnded:Connect(function(input, _gameProcessed)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end

        for part, entry in self._buttons do
            if entry.state ~= "Pressed" then continue end
            if part == self._hoveredPart then
                entry.config.onActivated()
                toHover(entry)
            else
                toIdle(entry)
            end
        end
    end)
end

function InteractableManager:_update(_dt: number): ()
    local target = Mouse.Target

    for part, entry in self._buttons do
        local hovered = (target == part)

        if hovered and entry.state == "Idle" then
            self._hoveredPart = part
            toHover(entry)
        elseif not hovered and entry.state == "Hover" then
            if self._hoveredPart == part then
                self._hoveredPart = nil
            end
            toIdle(entry)
        end
    end
end

return InteractableManager