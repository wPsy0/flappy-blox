local StartPoint   = workspace.Map.Waypoints.Start
local EndPoint     = workspace.Map.Waypoints.End
return {
    Speed         = 12,
    SpawnInterval = 1.5,
    MinHeight     = StartPoint.CFrame.Position.Y,
    MaxHeight     = StartPoint.CFrame.Position.Y + 24,
    StartPoint    = StartPoint,
    EndPoint      = EndPoint,
    HalfWidth     = 2.6,
    GapHalfHeight = 7
}