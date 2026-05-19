local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Red = require(ReplicatedStorage.Packages.red)

return Red.Event("Flap",
    function()
        return true
    end
)