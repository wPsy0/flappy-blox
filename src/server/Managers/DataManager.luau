--!strict
type Profile = {
    Data: {
        MaxScore: number,
    }
}

local ServerStorage = game:GetService("ServerStorage")
local Players = game:GetService("Players")
local ProfileStore = require(ServerStorage.ServerPackages.profilestore)

local PROFILE_TEMPLATE = {
    MaxScore = 0,
}

local Store = ProfileStore.New("PlayerData", PROFILE_TEMPLATE)
local profiles = {} :: { [number]: Profile }

local DataManager = {}

local function getProfile(player: Player): Profile?
    return profiles[player.UserId]
end

function DataManager:Load(player: Player): ()
    local profile = Store:StartSessionAsync(tostring(player.UserId), {
        Cancel = function()
            return player.Parent ~= Players
        end
    })

    if not profile then
        player:Kick("Failed to load data. Please rejoin.")
        return
    end

    profile:AddUserId(player.UserId)
    profile:Reconcile()

    profile.OnSessionEnd:Connect(function()
        profiles[player.UserId] = nil
        player:Kick("Your session ended. Please rejoin.")
    end)

    if player.Parent == Players then
        profiles[player.UserId] = profile
    else
        profile:EndSession()
    end
end

function DataManager:Unload(player: Player): ()
    local profile = getProfile(player)
    if profile then
        profile:EndSession()
        profiles[player.UserId] = nil
    end
end

function DataManager:Get(player: Player, key: string): any
    local profile = getProfile(player)
    if not profile then return nil end
    return profile.Data[key]
end

function DataManager:Set(player: Player, key: string, value: any): ()
    local profile = getProfile(player)
    if not profile then return end
    profile.Data[key] = value
end

function DataManager:Update(player: Player, key: string, updater: (any) -> any): ()
    local profile = getProfile(player)
    if not profile then return end
    profile.Data[key] = updater(profile.Data[key])
end

return DataManager