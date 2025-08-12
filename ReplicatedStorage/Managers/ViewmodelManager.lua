local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Viewmodels = ReplicatedStorage:WaitForChild("Viewmodels")

local RunService = game:GetService("RunService")

local LocalPlayer = game.Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local Humanoid: Humanoid = Character:WaitForChild("Humanoid")
local Camera = workspace.CurrentCamera 

local ViewmodelManager = {}
ViewmodelManager.__index = ViewmodelManager

local ViewmodelPool = {}

local function getViewmodel(Name: string)
	local viewmodel = ViewmodelPool[Name]
	if viewmodel and #viewmodel > 0 then
		return table.remove(viewmodel) -- Removes last one
	else
		local vmTemplate = Viewmodels:FindFirstChild(Name)
		if not vmTemplate then return nil end
		return vmTemplate:Clone()
	end
end

function ViewmodelManager.New(Name: string, Ammo: number, Timer: number)
	local self = setmetatable({}, ViewmodelManager)


	local vmTemplate = getViewmodel(Name)
	if vmTemplate then
		self.Model = vmTemplate
		self.Model.Parent = Camera 
		self.ammoDisplayPart = self.Model:FindFirstChild("AmmoDisplayPart")
		local ammoBGui = self.ammoDisplayPart:FindFirstChild("AmmoGui") 
		self.AmmoLabel = ammoBGui:FindFirstChild("AmmoLabel")
		self.TimeLabel = ammoBGui:FindFirstChild("TimerLabel")
		self.MuzzlePart = self.Model:WaitForChild("TracerStarter")

		self.TimeLabel.Text = tostring(Timer)
		self.AmmoLabel.Text = tostring(Ammo)
		ammoBGui.Enabled = true
		for _, obj in ipairs(vmTemplate:GetDescendants()) do
			if obj == self.ammoDisplayPart or obj.Name == "Head" or obj.Name == "AimPart" or obj.Name == "TracerStarter" then continue end
			if obj:IsA("BasePart") or obj:IsA("MeshPart") then
				obj.Transparency = 0 
			end
		end



		-- Position offset
		self.Offset = CFrame.new(0.5, -1.2, -1.5)

		-- Store the RenderStepped connection in array
		self.PositionConnection= RunService.RenderStepped:Connect(function()
			if self.Model and self.Model.PrimaryPart then
				if self.Model.PrimaryPart.Name == "Head" then
					self.Model:SetPrimaryPartCFrame(Camera.CFrame * self.Offset)
				elseif self.Model.PrimaryPart.Name == "AimPart" then
					self.Model:SetPrimaryPartCFrame(Camera.CFrame)
				end

			end
		end)
	end

	return self
end

function ViewmodelManager:Update(Ammo: number, Timer: number)
	if self.AmmoLabel then
		self.AmmoLabel.Text = tostring(Ammo)
	end
	if self.TimeLabel then
		self.TimeLabel.Text = tostring(Timer)
	end
end

local ViewmodelsPoolFolder = ReplicatedStorage:WaitForChild("ViewmodelsPool")
function ViewmodelManager:Destroy()
	if self.PositionConnection then
		self.PositionConnection:Disconnect()
		self.PositionConnection = nil
	end
	
	if self.Model then
		local model = self.Model
		for _, obj in ipairs(self.Model:GetDescendants()) do
			if obj:IsA("BasePart") or obj:IsA("MeshPart") then
				obj.Transparency = 1 
			end
		end
		task.defer(function()
			model.Parent = ViewmodelsPoolFolder
		end)
		task.defer(function()
			self.ammoDisplayPart:FindFirstChild("AmmoGui").Enabled = false
		end)


		-- Store in pool
		local name = self.Model.Name
		ViewmodelPool[name] = ViewmodelPool[name] or {}
		table.insert(ViewmodelPool[name], self.Model)

		self.Model = nil
	end
end

function ViewmodelManager:ToggleAiming(TakeAim: boolean)
	if not self.Model then return end

	local aimPart = self.Model:FindFirstChild("AimPart")
	local headPart = self.Model:FindFirstChild("Head")
	
	if not (aimPart and headPart) then
		warn("Viewmodel missing AimPart or Head")
		return
	end

	if TakeAim then
		-- Switch to AimPart
		if aimPart:IsA("BasePart") then
			self.Model.PrimaryPart = aimPart
		end
	else
		-- Switch back to Head
		if headPart:IsA("BasePart") then
			self.Model.PrimaryPart = headPart
		end
	end
end


return ViewmodelManager
