local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local WeaponData = ServerStorage.WeaponData
local WeaponModules = script.Parent.WeaponModules

local Utils = {}

function Utils.FindWeaponData(Name: string)
	local data = WeaponData:FindFirstChild(Name)
	if data then
		return data
	end
end

function Utils.FindWeaponModule(Name: string)
	local module = WeaponModules:FindFirstChild(Name)
	if module then
		return module
	end
end

function Utils.RunPlayerAndDataChecks(Player, WeaponModule, WeaponData)
	local humanoid = Player.Character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then return end
	if not WeaponData or not WeaponModule then return end
end

return Utils

