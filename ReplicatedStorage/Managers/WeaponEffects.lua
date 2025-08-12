local ReplicatedStorage = game:GetService("ReplicatedStorage")
--local Modules = ReplicatedStorage:WaitForChild("Modules")
--local TracersTemplates = Modules:WaitForChild("TracerTemplates")

--// TracerPool Module
local WeaponEffects = {}

function WeaponEffects.ShowTracers(TracerPosition)
	
end

function WeaponEffects.ShowMuzzleFlash(MuzzlePart)
	for _, child in ipairs(MuzzlePart:GetChildren()) do
		if child:IsA("ParticleEmitter") then
			child.Enabled = true
			child:Emit(10)
			task.delay(0.1, function()
				child.Enabled = false
			end)
		elseif child:IsA("PointLight") then
			child.Enabled = true
			task.delay(0.1, function()
				child.Enabled = false
			end)
		end
	end
end

return WeaponEffects