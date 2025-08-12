local Players = game:GetService("Players")
local PlayerPrecisionAnticheat = require(script.Parent.PlayerPrecision)

-- Damage falloff function
local function getDamage(MaxDamage, MinDamage, FallOffStart, FallOffEnd, Distance)
	if Distance <= FallOffStart then
		return MaxDamage
	elseif Distance >= FallOffEnd then
		return MinDamage
	else
		local t = (Distance - FallOffStart) / (FallOffEnd - FallOffStart)
		return MaxDamage - (MaxDamage - MinDamage) * t
	end
end

local RaycastService = {}

local debounceTable = {}

RaycastService.ShotsTable = {}

RaycastService.HittedShotsTable = {}

RaycastService.HeadshotsTable = {}

local HIT_THRESHOLD = 100
RaycastService.PlayersTriggered = {}


function RaycastService:Fire(player, weapon, weaponData, origin, direction)
	local character = player.Character
	if not character then return end
	
	local userId = player.UserId
	if not self.ShotsTable[userId] then
		self.ShotsTable[userId] = 0
		self.HittedShotsTable[userId] = 0
		self.HeadshotsTable[userId] = 0
		self.PlayersTriggered[userId] = 0
	end

	self.ShotsTable[userId] += 1
	
	local rayParams = RaycastParams.new()
	rayParams.FilterDescendantsInstances = { character }
	rayParams.FilterType = Enum.RaycastFilterType.Exclude

	local result = workspace:Raycast(origin, direction * 300, rayParams)
	if result then
		local part = result.Instance
		local distance = result.Distance
		local humanoid = part:FindFirstAncestorOfClass("Model") and part:FindFirstAncestorOfClass("Model"):FindFirstChildOfClass("Humanoid")
		if humanoid then
			debounceTable[humanoid] = true
			self.HittedShotsTable[userId] += 1
			task.delay(0.1, function()
				debounceTable[humanoid] = nil
			end)
			
			local MaxDamage = weaponData.MaxDamage
			local MinDamage = weaponData.MinDamage
			local FallOffStart = weaponData.FallOffStart
			local FallOffEnd = weaponData.FallOffEnd
			local HeadshotMultiplier = weaponData.HeadshotMultiplier or 1

			local damage = getDamage(MaxDamage, MinDamage, FallOffStart, FallOffEnd, distance)

			if part.Name == "Head" then
				self.HeadshotsTable[userId] += 1
				damage *= HeadshotMultiplier
			end
			humanoid:TakeDamage(damage)
			
			local Precision = self.ShotsTable[userId] / self.HittedShotsTable[userId]
			local HeadshotPrecision = self.HittedShotsTable[userId] / self.HeadshotsTable[userId]
			
			if self.HittedShotsTable[userId] >= HIT_THRESHOLD and Precision >= 0.95 then
				if self.PlayersTriggered[userId] > 4 then return end
				if HeadshotPrecision >= 0.98 then
					self.PlayersTriggered[userId] += 2
				else
					self.PlayersTriggered[userId] += 1
				end 	
				PlayerPrecisionAnticheat.Check(player, self.PlayersTriggered[userId])
				
				self.ShotsTable[userId] *= 0.5
				self.HittedShotsTable[userId] *= 0.5
			end
		end
	end

end


Players.PlayerRemoving:Connect(function(player)
	local userId = player.UserId
	RaycastService.ShotsTable[userId] = nil
	RaycastService.HittedShotsTable[userId] = nil
	RaycastService.HeadshotsTable[userId] = nil
	RaycastService.PlayersTriggered[userId] = nil
	debounceTable[player] = nil
end)

return RaycastService