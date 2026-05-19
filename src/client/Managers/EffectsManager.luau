--!strict
type PopOptions = {
    scale : number?,
    expandTime : number?,
    shrinkTime : number?,
}
type ColorHitOptions = {
    hitColor : Color3?,
    normalColor : Color3?,
    duration : number?,
}
type SlideOptions = {
    tweenInfo : TweenInfo?,
}
type ScaleOptions = {
    duration : number?,
    style : Enum.EasingStyle?,
    direction : Enum.EasingDirection?,
}

local DEFAULT_TWEEN_INFO = TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

local TweenService = game:GetService("TweenService")
local EffectsManager = {
    _activeTweens = {} :: {Tween},
    _groupTweens = {} :: { [string]: {Tween} },
}

local function cancelList(list: {Tween}): ()
    for _, tween in list do
        if tween.PlaybackState == Enum.PlaybackState.Playing then
            tween:Cancel()
        end
    end
    table.clear(list)
end

local function chain(a: Tween, b: Tween): ()
    a.Completed:Once(function(state)
        if state == Enum.PlaybackState.Completed then
            b:Play()
        end
    end)
end

function EffectsManager:_track(tween: Tween, group: string?): Tween
    if group then
        if not self._groupTweens[group] then
            self._groupTweens[group] = {}
        end
        table.insert(self._groupTweens[group], tween)
    else
        table.insert(self._activeTweens, tween)
    end
    return tween
end

function EffectsManager:CancelGroup(group: string): ()
    if self._groupTweens[group] then
        cancelList(self._groupTweens[group])
    end
end

function EffectsManager:CancelAll(): ()
    cancelList(self._activeTweens)
    for _, list in self._groupTweens do
        cancelList(list)
    end
end

-- scale pulse: expands and contracts a Part back to its base size
function EffectsManager:Pop(target: Part, baseSize: Vector3, options: PopOptions?, group: string?): ()
    local opts = options or {}
    local scale = opts.scale or 1.2
    local expandTime = opts.expandTime or 0.1
    local shrinkTime = opts.shrinkTime or 0.15
    local expandTween = self:_track(TweenService:Create(
        target,
        TweenInfo.new(expandTime, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
        { Size = baseSize * scale }
    ), group)
    local shrinkTween = self:_track(TweenService:Create(
        target,
        TweenInfo.new(shrinkTime, Enum.EasingStyle.Sine, Enum.EasingDirection.In),
        { Size = baseSize }
    ), group)

    expandTween:Play()
    chain(expandTween, shrinkTween)
end

-- transparency flash: appears instantly and fades out gradually
function EffectsManager:Flash(target: BasePart, duration: number?, group: string?): ()
    target.Transparency = 0
    self:_track(TweenService:Create(
        target,
        TweenInfo.new(duration or 0.6, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
        { Transparency = 1 }
    ), group):Play()
end

-- infinite blink of a property (Sine InOut, reversible)
function EffectsManager:Blink(target: Instance, prop: string, duration: number?, group: string?): ()
    self:_track(TweenService:Create(
        target,
        TweenInfo.new(duration or 0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
        { [prop] = 0 }
    ), group):Play()
end

-- slide a Part to a target CFrame
function EffectsManager:Slide(target: Part, goalCF: CFrame, options: SlideOptions?, group: string?): ()
    local opts = options or {}
    self:_track(TweenService:Create(
        target,
        opts.tweenInfo or DEFAULT_TWEEN_INFO,
        { CFrame = goalCF }
    ), group):Play()
end

-- color flash on an ImageLabel: hit color -> normal color
function EffectsManager:ColorHit(target: ImageLabel, options: ColorHitOptions?, group: string?): ()
    local opts = options or {}
    local hitColor = opts.hitColor or Color3.new(0, 0, 0)
    local normalColor = opts.normalColor or Color3.new(1, 1, 1)
    local duration = opts.duration or 0.1
    local info = TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)

    local hitTween = self:_track(TweenService:Create(target, info, { ImageColor3 = hitColor }), group)
    local normalTween = self:_track(TweenService:Create(target, info, { ImageColor3 = normalColor }), group)

    hitTween:Play()
    chain(hitTween, normalTween)
end

-- tween a Part to a target size
function EffectsManager:ScaleTo(target: Part, goalSize: Vector3, options: ScaleOptions?, group: string?): ()
    local opts = options or {}
    self:_track(TweenService:Create(
        target,
        TweenInfo.new(
            opts.duration or 0.15,
            opts.style or Enum.EasingStyle.Quad,
            opts.direction or Enum.EasingDirection.Out
        ),
        { Size = goalSize }
    ), group):Play()
end

return EffectsManager