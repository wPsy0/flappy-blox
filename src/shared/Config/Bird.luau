local StartPoint = workspace.Map.Waypoints.Start
local Bird       = workspace.Map.Bird
return {
    StartPosY    = StartPoint.CFrame.Y - 4,
    StartPosX    = Bird.CFrame.X,
    StartPosZ    = Bird.CFrame.Z,
    Gravity      = 140,
    FlapStrength = 52,
    FlapCooldown = 0.2,
    MinRotZ      = -75,
    MaxRotZ      = 30,
    MinPosY      = 22,
    MaxPosY      = 64,
    HitboxRadius = 1
}